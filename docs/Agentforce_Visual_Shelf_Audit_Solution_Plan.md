# Agentforce Visual Shelf Audit — Solution Plan
**ABC Foods India | Consumer Goods Cloud | Agentforce**

---

## Architecture Overview

```
Rep (Mobile / WhatsApp)
        │  shelf photo + store context
        ▼
┌─────────────────────────────────────────────────────┐
│           AGENTFORCE AGENT                          │
│        "ABC Foods Shelf Audit Agent"                │
│                                                     │
│  Topics:                                            │
│  ┌──────────────┐  ┌──────────────┐                │
│  │ Image Audit  │  │ Merchandising│                │
│  └──────┬───────┘  └──────┬───────┘                │
│  ┌──────────────┐  ┌──────────────┐                │
│  │ Competitor   │  │ Order Mgmt   │                │
│  │ Intelligence │  │ & Tasks      │                │
│  └──────┬───────┘  └──────┬───────┘                │
└─────────┼─────────────────┼───────────────────────┘
          │  Agent Actions  │
          ▼                 ▼
   Prompt Templates    Apex / Flows
   (Multimodal LLM)   (CG Cloud DML)
          │                 │
          ▼                 ▼
   Einstein Vision    CG Cloud Objects
   Analysis Result    Visit · Task · Order
          │
          ▼
   WhatsApp Messaging
   (Compliance Report)
```

---

## Use Cases Covered

| # | Use Case | Method |
|---|---|---|
| 1 | Visual Shelf Audit | Multimodal Prompt Template + ShelfAuditAnalysisAction |
| 2 | Merchandising Corrections | LLM recommendations from audit JSON |
| 3 | Competitor Intelligence | Detected in same image analysis pass |
| 4 | Auto-Task Generation | AuditTaskGenerationAction (Apex) |
| 5 | WhatsApp Compliance Report | Salesforce Messaging + formatted WhatsApp text |
| 6 | Proactive Ordering | Draft Order created from missing SKUs |

---

## Component Breakdown

### 1. Agentforce Agent Definition

**Agent:** `ABC_Foods_Shelf_Audit_Agent`
- **Type:** Service Agent (invocable from CG Cloud Mobile, WhatsApp channel, and Flow)
- **System Prompt grounding:** ABC Foods planogram standards, SKU catalog, competitor brand list

**Four Topics with Instructions:**

| Topic | Trigger Phrases | Responsibility |
|---|---|---|
| `Shelf Image Audit` | "audit shelf", "check compliance", photo received | Analyze image → produce compliance score |
| `Merchandising Advisor` | "where should I move", "optimize shelf" | Recommend placement changes per planogram |
| `Competitor Intelligence` | "competitor", "what brand is this" | Identify competitor SKUs + estimated facings |
| `Task and Order Management` | "create task", "restock", "order" | Generate Tasks + draft replenishment Order |

---

### 2. Prompt Templates (Einstein Generative AI)

#### PT-1: `Shelf_Image_Analysis` (Multimodal)

```
Type: Flex
Inputs: ShelfImage (File/ContentVersionId), StoreName (Text), PlanogramStandards (Text)

System: You are a Consumer Goods shelf audit AI for ABC Foods India.
        ABC Foods hero SKUs: {planogram data merged from Planogram_Standard__mdt}.
        Competitors to detect: Haldiram's, Bikaji, Lay's, Bingo!, Parle, Britannia, Kurkure.

Prompt: Analyze this shelf image for store {Input:StoreName}.
        Return ONLY a valid JSON object:
        {
          "complianceScore": 0-100,
          "shelfSharePct": 0-100,
          "heroSkuPresent": ["ABC-PS-001", ...],
          "missingSkus": ["ABC-NK-001", ...],
          "violations": ["ABC-PS-001 not at eye level — found on top shelf", ...],
          "competitorProducts": [
            {"brand":"Haldirams","product":"Aloo Bhujia 200g","estimatedFacings":4,"shelfPosition":"Eye level"}
          ]
        }

Scoring Rules:
- 100 = perfect planogram match
- -5 pts per missing facing
- -10 pts per missing hero SKU
- -15 pts per competitor at hero position
```

#### PT-2: `Merchandising_Recommendations` (Text)

```
Type: Flex
Input: Audit JSON result, Planogram rules

Prompt: Based on this compliance audit result, generate specific shelf correction
        instructions for the field rep. Format as numbered action list.
        Be specific: shelf level, product name, number of facings to add/remove.
```

#### PT-3: `WhatsApp_Compliance_Report` (Text)

```
Type: Flex
Input: Audit JSON, Store Name, Rep Name

Prompt: Format a concise WhatsApp compliance report. Include:
        ✅/⚠️/🚨 compliance status, shelf share %, top 3 issues,
        and 3 immediate actions. Use plain text, no markdown.
```

---

### 3. Agent Actions (Apex Invocable Methods)

#### Action 1: `ShelfAuditAnalysisAction`

| Property | Value |
|---|---|
| Class | `ShelfAuditAnalysisAction.cls` |
| Label | Analyze Shelf Image |
| Category | Einstein AI |

**Inputs:**
- `visitId` — CG Cloud Visit record ID
- `contentVersionId` — shelf photo ContentVersionId (auto-resolved from Visit if blank)
- `storeName` — retail store name

**Logic:**
1. Resolve ContentVersionId from Visit's attached image file
2. Load `Planogram_Standard__mdt` records for grounding context
3. Call `Shelf_Image_Analysis` Prompt Template (multimodal)
4. Parse JSON response from LLM
5. Write results to AssessmentTask custom fields
6. Build merchandising recommendations from violations + missing SKUs
7. Build WhatsApp-ready report string

**Outputs:**
- `complianceScore` (Decimal)
- `shelfSharePct` (Decimal)
- `missingSkus` (String, comma-separated)
- `competitorDataJson` (String, JSON array)
- `merchandisingRecommendations` (String, numbered list)
- `auditStatusLabel` (String: Compliant / Needs Attention / Critical)
- `whatsAppReport` (String)
- `success` (Boolean)
- `errorMessage` (String)

---

#### Action 2: `AuditTaskGenerationAction`

| Property | Value |
|---|---|
| Class | `AuditTaskGenerationAction.cls` |
| Label | Generate Audit Follow-Up Tasks and Order |
| Category | Consumer Goods |

**Inputs:**
- `visitId`
- `storeName`
- `missingSkus` (comma-separated)
- `competitorDataJson`
- `complianceScore`

**Logic:**
1. Create a `Task` for each missing SKU (High priority for hero SKUs)
2. Create a `Task` for each competitor intrusion
3. Create an URGENT `Task` if compliance < 80%
4. Create a draft `Order` + `OrderItems` for all missing SKUs
5. Link Tasks and Order to the Visit record

**Outputs:**
- `tasksCreated` (Integer)
- `taskSummary` (String, one task per line)
- `draftOrderId` (String)
- `success` (Boolean)

---

#### Action 3: `EinsteinFilePromptAction`

| Property | Value |
|---|---|
| Class | `EinsteinFilePromptAction.cls` |
| Label | Call Einstein Prompt with File |
| Category | Einstein AI |

**Inputs:**
- `contentVersionId`
- `promptTemplateName`
- `recordId` (optional, for merge-field resolution)

**Logic:**
- Generic file-to-prompt bridge
- Passes file as `Input:File` to any specified Prompt Template
- Returns raw AI response text

---

### 4. Flows

#### Flow 1: `Visual_Shelf_Audit_Orchestration` (AutoLaunched)

```
Trigger: Agent or manual invocation with visitId

Step 1: ShelfAuditAnalysisAction
        └── Inputs: visitId, contentVersionId (optional), storeName
        └── Outputs: complianceScore, missingSkus, recommendations, whatsAppReport

Step 2: Decision — Analysis Succeeded?
        ├── YES → Generate_Tasks_And_Order
        └── NO  → End (outSuccess = false, outErrorMessage set)

Step 3: AuditTaskGenerationAction
        └── Inputs: visitId, missingSkus, competitorDataJson, complianceScore
        └── Outputs: taskSummary, draftOrderId

End: All outputs available to calling Agent / Flow
```

**Flow Outputs (passed back to Agentforce Agent):**
- `outComplianceScore`
- `outShelfSharePct`
- `outWhatsAppReport`
- `outMissingSkus`
- `outRecommendations`
- `outTaskSummary`
- `outDraftOrderId`
- `outAuditStatus`

---

#### Flow 2: `WhatsApp_Shelf_Audit_Trigger` (Messaging, Inbound)

```
Trigger: Inbound WhatsApp message with image attachment

Step 1: Identify sender → match to User/Contact by phone number
Step 2: Find active Visit for today for that rep
Step 3: Save attached image as ContentVersion linked to Visit
Step 4: Call Visual_Shelf_Audit_Orchestration (subflow)
Step 5: Call WhatsApp_Compliance_Report prompt template
Step 6: Send formatted report back via WhatsApp outbound message
```

---

### 5. Data Model

#### New Custom Fields on `AssessmentTask`

| Field | API Name | Type | Purpose |
|---|---|---|---|
| Compliance Score | `ComplianceScore__c` | Number(5,1) | AI audit score 0–100 |
| Shelf Share % | `ShelfSharePct__c` | Percent(5,1) | ABC Foods % of shelf space |
| Competitor Data (JSON) | `CompetitorData__c` | Long Text (32768) | JSON array of detected competitors |
| Missing SKUs | `MissingSkus__c` | Long Text (4096) | Comma-separated missing SKU codes |
| Audit Image Id | `AuditImageId__c` | Text(18) | ContentVersionId of shelf photo |
| Merchandising Recommendations | `MerchandisingRecommendations__c` | Long Text (32768) | AI-generated numbered action list |
| Audit Status | `AuditStatus__c` | Picklist | Compliant / Needs Attention / Critical / Pending Analysis |

#### New Custom Metadata Type: `Planogram_Standard__mdt`

| Field | Type | Purpose |
|---|---|---|
| Category | Text | Product category name |
| Hero SKUs | Text | Comma-separated hero SKU codes |
| All SKUs | Text | All SKU codes in category |
| Target Shelf Share % | Number | Target % of shelf for this category |
| Min Compliance Score | Number | Threshold below which alerts trigger |
| Hero SKU Shelf Level | Text | Expected shelf position (e.g., "Level 3 (Eye Level)") |

#### Planogram Standard Records (4 Categories)

| Record | Category | Hero SKUs | Target Share | Min Score |
|---|---|---|---|---|
| Potato Snacks | Potato Snacks | ABC-PS-001, ABC-PS-002 | 40% | 90 |
| Namkeen | Namkeen | ABC-NK-001 | 40% | 90 |
| Indian Sweets | Indian Sweets | ABC-SW-001 | 40% | 90 |
| Biscuits | Biscuits | ABC-BC-001, ABC-BC-002 | 35% | 85 |

---

### 6. WhatsApp Integration

```
Salesforce Messaging for WhatsApp (Meta Business API)
  ↓
Inbound Webhook → Messaging Session created
  ↓
Bot Route → Agentforce Agent ("Shelf Audit" topic triggered)
  ↓
Agent: receives shelf photo, runs audit, sends report back
  ↓
Rep receives on WhatsApp (same thread):

  🚨 *Koramangala Store Shelf Audit*
  Compliance: 74%
  Shelf Share: 26% (target 40%)
  Missing SKUs: 2
  Competitors detected: 1
  *Actions:*
  1. Remove Bingo! from eye-level hero zone (Aisle-2-West)
  2. URGENT: Restock ABC-PS-001 Classic Wafers at eye-level
  3. Restock ABC-ES-001 Masala Puffs
  
  Draft replenishment order created. Approve in Salesforce.
```

---

## Implementation Sequence

### Phase 1 — Foundation (Week 1)
- [x] Custom Metadata Type: `Planogram_Standard__mdt` (4 fields, 4 records)
- [x] Custom fields on `AssessmentTask` (7 fields)
- [x] Apex: `EinsteinFilePromptAction` — generic file-to-prompt bridge
- [x] Apex: `ShelfAuditAnalysisAction` — core shelf audit engine
- [x] Apex: `AuditTaskGenerationAction` — tasks + order generation
- [ ] Prompt Template: `Shelf_Image_Analysis` (multimodal) — create via Setup UI

### Phase 2 — Agent Core (Week 2)
- [ ] Agentforce Agent definition: `ABC_Foods_Shelf_Audit_Agent`
- [ ] Agent Topic: Shelf Image Audit
- [ ] Agent Topic: Merchandising Advisor
- [ ] Agent Topic: Competitor Intelligence
- [ ] Agent Topic: Task and Order Management
- [ ] Flow: `Visual_Shelf_Audit_Orchestration`

### Phase 3 — Reporting & WhatsApp (Week 3)
- [ ] Prompt Template: `Merchandising_Recommendations`
- [ ] Prompt Template: `WhatsApp_Compliance_Report`
- [ ] Salesforce Messaging: WhatsApp channel setup (Meta Business API)
- [ ] Flow: `WhatsApp_Shelf_Audit_Trigger`
- [ ] Test end-to-end: WhatsApp photo → compliance report reply

### Phase 4 — Testing & Activation (Week 4)
- [ ] End-to-end UAT with field rep persona
- [ ] CG Cloud Mobile: surface Agentforce in Visit record page
- [ ] Permission sets + Agentforce user activation
- [ ] Load test with 8 stores simultaneously

---

## Key Technical Decisions

| Decision | Choice | Reason |
|---|---|---|
| Image analysis model | Einstein Multimodal LLM via Prompt Template | Native to Salesforce, no external API key needed |
| Competitor detection | Same multimodal prompt, grounded with brand list | Single LLM pass, no separate model or API |
| WhatsApp channel | Salesforce Messaging for WhatsApp (native) | Data stays in Salesforce, no middleware |
| Task creation | Apex invocable (bulk-safe DML) | Handles multiple missing SKUs in one transaction |
| Planogram standards | Custom Metadata Type (not hardcoded) | Admins can update planogram rules without code deploy |
| Order draft | CG Cloud standard `Order` object | Feeds into existing approval + fulfillment process |
| Compliance thresholds | Configurable in `Planogram_Standard__mdt` | Per-category thresholds (90% snacks, 85% biscuits) |

---

## File Inventory

```
force-app/main/default/
├── classes/
│   ├── ShelfAuditAnalysisAction.cls        ← Core audit engine
│   ├── AuditTaskGenerationAction.cls       ← Tasks + Order creation
│   └── EinsteinFilePromptAction.cls        ← Generic file-to-prompt bridge
├── objects/
│   ├── AssessmentTask/fields/
│   │   ├── ComplianceScore__c.field-meta.xml
│   │   ├── ShelfSharePct__c.field-meta.xml
│   │   ├── CompetitorData__c.field-meta.xml
│   │   ├── MissingSkus__c.field-meta.xml
│   │   ├── AuditImageId__c.field-meta.xml
│   │   ├── MerchandisingRecommendations__c.field-meta.xml
│   │   └── AuditStatus__c.field-meta.xml
│   └── Planogram_Standard__mdt/
│       ├── Planogram_Standard__mdt.object-meta.xml
│       └── fields/ (Category, HeroSkus, AllSkus, TargetShelfSharePct, MinComplianceScore, ShelfLevel)
├── customMetadata/
│   ├── Planogram_Standard.Potato_Snacks.md-meta.xml
│   ├── Planogram_Standard.Namkeen.md-meta.xml
│   ├── Planogram_Standard.Indian_Sweets.md-meta.xml
│   └── Planogram_Standard.Biscuits.md-meta.xml
└── flows/
    └── Visual_Shelf_Audit_Orchestration.flow-meta.xml

docs/
└── promptTemplates_reference/
    └── Shelf_Image_Analysis.promptTemplate-meta.xml   ← Create via Setup UI
```

---

## Prompt Template Setup (Manual — Setup UI)

Since `PromptTemplate` metadata is not deployable via CLI in this org version, create via:

**Setup → Einstein → Prompt Builder → New Prompt Template**

| Setting | Value |
|---|---|
| Template Name | Shelf Image Analysis |
| API Name | Shelf_Image_Analysis |
| Type | Flex |
| Connected Object | None (Flex type) |

**Input Variables to add:**
1. `StoreName` — Text, Required
2. `PlanogramStandards` — Text, Required
3. `ShelfImage` — File, Required

**Template Body:** *(see `docs/promptTemplates_reference/Shelf_Image_Analysis.promptTemplate-meta.xml`)*

---

*Generated: April 2026 | ABC Foods India | Agentforce Hackathon*
