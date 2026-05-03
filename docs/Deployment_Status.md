# ABC Foods — Agentforce Shelf Audit: Deployment Status
**Org:** `orgfarm-ca7496ab26.my.salesforce.com`
**Alias:** `cgcloud`
**API Version:** 66.0
**Last Updated:** April 2026

---

## Overall Status

| Layer | Component | Status |
|---|---|---|
| Data | Accounts, RetailStores, Products, Assortments, Visits | ✅ Deployed |
| Data | AssessmentTasks, InStoreLocations, StoreProducts | ✅ Deployed |
| Data | WorkTypes, AssessmentTaskDefinitions, IndicatorDefinitions | ✅ Deployed |
| Schema | AssessmentTask custom fields (7) | ✅ Deployed |
| Schema | Planogram_Standard__mdt (object + 6 fields) | ✅ Deployed |
| Metadata | Planogram_Standard__mdt records (4 categories) | ✅ Deployed |
| Apex | ShelfAuditAnalysisAction | ✅ Active |
| Apex | AuditTaskGenerationAction | ✅ Active |
| Apex | EinsteinFilePromptAction | ✅ Active |
| Flow | Visual_Shelf_Audit_Orchestration | ⚠️ Partial (see notes) |
| Prompt Template | Shelf_Image_Analysis (multimodal) | 🔲 Manual setup required |
| Agent | ABC_Foods_Shelf_Audit_Agent | 🔲 Not yet created |
| WhatsApp | Messaging channel + inbound flow | 🔲 Not yet created |

---

## Scripts Deployed (Apex Anonymous — Data Import)

| Script | Contents | Status |
|---|---|---|
| `01_accounts_regions.apex` | Parent Account, 4 Regions, 8 Store Accounts, 7 Competitor Accounts | ✅ |
| `02_retail_stores.apex` | 8 RetailStore records with coordinates and rep details | ✅ |
| `03_products.apex` | 15 ABC Foods SKUs + 11 Competitor SKUs | ✅ |
| `03b_pricebook_entries.apex` | 26 PricebookEntry records for Standard Pricebook (15 ABC + 11 Competitor) | 🔲 |
| `04_assortments_instore.apex` | 1 Assortment, 15 AssortmentProducts, 8 StoreAssortments, 32 InStoreLocations, 120 StoreProducts | ✅ |
| `05_visits_audits.apex` | 5 Visits, 5 AssessmentTasks with planogram audit data | ✅ |
| `06_mobile_app_setup.apex` | 4 WorkTypes, 5 AssessmentTaskDefinitions, 7 IndicatorDefinitions, 9 TaskIndDefinitions | ✅ |

---

## Schema — Custom Fields on AssessmentTask

| Field Label | API Name | Type | Purpose |
|---|---|---|---|
| Compliance Score | `ComplianceScore__c` | Number(5,1) | AI audit score 0–100 |
| Shelf Share % | `ShelfSharePct__c` | Percent(5,1) | ABC Foods % of shelf space |
| Competitor Data (JSON) | `CompetitorData__c` | Long Text Area | JSON array of detected competitor products |
| Missing SKUs | `MissingSkus__c` | Long Text Area | Comma-separated missing SKU codes |
| Audit Image Id | `AuditImageId__c` | Text(18) | ContentVersionId of shelf photo |
| Merchandising Recommendations | `MerchandisingRecommendations__c` | Long Text Area | AI-generated numbered action list |
| Audit Status | `AuditStatus__c` | Picklist | Compliant / Needs Attention / Critical / Pending Analysis |

---

## Schema — Planogram_Standard__mdt (Custom Metadata Type)

### Fields

| Field | API Name | Type |
|---|---|---|
| Category | `Category__c` | Text(100) |
| Hero SKUs | `HeroSkus__c` | Text(255) |
| All SKUs | `AllSkus__c` | Text(255) |
| Target Shelf Share % | `TargetShelfSharePct__c` | Number(5,0) |
| Min Compliance Score | `MinComplianceScore__c` | Number(5,0) |
| Hero SKU Shelf Level | `ShelfLevel__c` | Text(50) |

### Records

| Label | Category | Hero SKUs | All SKUs | Target Share | Min Score | Shelf Level |
|---|---|---|---|---|---|---|
| Potato Snacks | Potato Snacks | ABC-PS-001, ABC-PS-002 | ABC-PS-001–004, ABC-ES-001 | 40% | 90 | Level 3 (Eye Level) |
| Namkeen | Namkeen | ABC-NK-001 | ABC-NK-001–004 | 40% | 90 | Level 3 (Eye Level) |
| Indian Sweets | Indian Sweets | ABC-SW-001 | ABC-SW-001–004 | 40% | 90 | Level 3 (Eye Level) |
| Biscuits | Biscuits | ABC-BC-001, ABC-BC-002 | ABC-BC-001–002 | 35% | 85 | Level 2 (Reach Level) |

> Deployed via Apex Metadata API (`Metadata.Operations.enqueueDeployment`) since the org's external SOAP Metadata API returns `UNKNOWN_EXCEPTION` for CMT records.

---

## Apex Classes

### 1. `ShelfAuditAnalysisAction`

**ID:** `01pak00000OEXnvAAH` | **Status:** Active

**Purpose:** Core shelf audit engine. Takes a Visit ID (or ContentVersionId), loads planogram standards from `Planogram_Standard__mdt`, calls the `Shelf_Image_Analysis` Einstein Prompt Template (multimodal), parses the JSON response, writes results to AssessmentTask custom fields, and returns a WhatsApp-ready report.

**InvocableMethod:** `Analyze Shelf Image`

| Input | Type | Required | Description |
|---|---|---|---|
| `visitId` | String | No | CG Cloud Visit record ID |
| `contentVersionId` | String | No | ContentVersionId of shelf photo (auto-resolved from Visit if blank) |
| `storeName` | String | No | Retail store name for context |

| Output | Type | Description |
|---|---|---|
| `complianceScore` | Decimal | 0–100 planogram compliance score |
| `shelfSharePct` | Decimal | Estimated ABC Foods shelf share % |
| `missingSkus` | String | Comma-separated missing SKU codes |
| `competitorDataJson` | String | JSON array of detected competitors |
| `merchandisingRecommendations` | String | Numbered action list |
| `auditStatusLabel` | String | Compliant / Needs Attention / Critical |
| `whatsAppReport` | String | WhatsApp-formatted compliance message |
| `contentVersionId` | String | ContentVersionId used |
| `success` | Boolean | — |
| `errorMessage` | String | — |

---

### 2. `AuditTaskGenerationAction`

**ID:** `01pak00000OEXntAAH` | **Status:** Active

**Purpose:** Creates follow-up Tasks and a draft replenishment Order from audit results. Creates a Task per missing SKU (High priority for hero SKUs), a Task per competitor intrusion, an URGENT reset Task if score < 80%, and a draft Order with OrderItems for all missing SKUs.

**InvocableMethod:** `Generate Audit Follow-Up Tasks and Order`

| Input | Type | Description |
|---|---|---|
| `visitId` | String | CG Cloud Visit record ID |
| `storeName` | String | Store name |
| `missingSkus` | String | Comma-separated missing SKU codes |
| `competitorDataJson` | String | JSON from audit |
| `complianceScore` | Decimal | Score from audit |

| Output | Type | Description |
|---|---|---|
| `tasksCreated` | Integer | Number of Tasks created |
| `taskSummary` | String | One task subject per line |
| `draftOrderId` | String | Id of created draft Order |
| `success` | Boolean | — |
| `errorMessage` | String | — |

---

### 3. `EinsteinFilePromptAction`

**ID:** `01pak00000OEXnuAAH` | **Status:** Active

**Purpose:** Generic file-to-prompt bridge. Takes any ContentVersionId and Prompt Template API name, passes the file as `Input:File`, returns the AI response text. Used by flows and agent topics that need to call a prompt template with an attached file.

**InvocableMethod:** `Call Einstein Prompt with File`

| Input | Type | Description |
|---|---|---|
| `contentVersionId` | String | ContentVersionId of file |
| `promptTemplateName` | String | Prompt Template developer name |
| `recordId` | String | Source record ID (optional) |

| Output | Type | Description |
|---|---|---|
| `aiResponse` | String | AI-generated text |
| `success` | Boolean | — |
| `errorMessage` | String | — |

---

## Flow

### `Visual_Shelf_Audit_Orchestration` (AutoLaunched)

**Status:** Deployed (SOAP "Finalizing" error is a known org transport issue — flow exists in org)

```
Start
  └─► Analyze_Shelf_Image (ShelfAuditAnalysisAction)
           │
           ▼
      Audit_Success_Decision
           ├── Success ──► Generate_Tasks_And_Order (AuditTaskGenerationAction)
           │                        │
           │                        ▼
           │                   Mark_Complete
           │
           └── Failed ──► [Flow ends, outSuccess = false]
```

**Inputs:** `visitId`, `storeName`, `contentVersionId`

**Outputs:** `outComplianceScore`, `outShelfSharePct`, `outWhatsAppReport`, `outMissingSkus`, `outRecommendations`, `outTaskSummary`, `outDraftOrderId`, `outAuditStatus`, `outSuccess`, `outErrorMessage`

---

## Prompt Template — Manual Setup Required

The `PromptTemplate` metadata type is not deployable via the CLI version in this org. Create manually in Setup.

**Path:** Setup → Einstein → Prompt Builder → New Prompt Template

| Setting | Value |
|---|---|
| Template Name | Shelf Image Analysis |
| API Name | `Shelf_Image_Analysis` |
| Type | Flex |

### Input Variables

| Name | Type | Required |
|---|---|---|
| `StoreName` | Text | Yes |
| `PlanogramStandards` | Text | Yes |
| `ShelfImage` | File | Yes |

### Template Body

```
You are an expert shelf audit AI for ABC Foods India, a leading packaged snacks and sweets company.

## Context
Store: {{{Input:StoreName}}}

## Planogram Standards
{{{Input:PlanogramStandards}}}

## Task
Analyze the attached shelf image carefully. Return ONLY a valid JSON object (no markdown fences, no explanation outside the JSON).

Inspect the image for:
1. ABC Foods products — identify by packaging color, logo, product name. Map to SKU codes.
2. Planogram compliance — hero SKUs at eye level? Correct facings? No gaps?
3. Missing SKUs — which ABC Foods products from the standards are absent?
4. Competitor products — identify Haldirams, Bikaji, Lays, Bingo!, Kurkure, Parle, Britannia.
5. Shelf share — estimate ABC Foods % of visible shelf space.

## Response Format (strict JSON only)
{
  "complianceScore": 0-100,
  "shelfSharePct": 0-100,
  "heroSkuPresent": ["ABC-PS-001", "..."],
  "missingSkus": ["ABC-NK-001", "..."],
  "violations": [
    "ABC-PS-001 not at eye level — found on top shelf"
  ],
  "competitorProducts": [
    {
      "brand": "Haldirams",
      "product": "Aloo Bhujia 200g",
      "estimatedFacings": 4,
      "shelfPosition": "Eye level, Namkeen aisle"
    }
  ]
}

Scoring rules:
- 100 = perfect planogram match
- Deduct 5 pts per missing facing
- Deduct 10 pts per missing hero SKU
- Deduct 15 pts per competitor at hero position
- If image is unclear, return complianceScore: 0 and explain in violations.
```

---

## CG Cloud Mobile App Configuration

| Object | Records Created | Details |
|---|---|---|
| WorkType | 4 | Store Audit (1h), Merchandising (2h), New Store Onboarding (4h), Competitor Intelligence (1h) |
| AssessmentTaskDefinition | 5 | Planogram Check, Inventory Check, Promotion Check, In-Store Survey, Place Order |
| AssessmentIndicatorDefinition | 7 | Facing Count, Share of Shelf %, OOS Flag, Competitor Intrusion Count, Compliance Score %, Stock Qty, Promo Compliance Flag |
| AssessmentTaskIndDefinition | 9 | Links task definitions to their applicable KPI indicators |

---

## Data Loaded

### Stores (8 RetailStore records)

| Store | City | Tier | Region | Sales Rep |
|---|---|---|---|---|
| Andheri West, Mumbai | Mumbai | A (Flagship) | West India | Rohan Desai |
| Bandra, Mumbai | Mumbai | B | West India | Pooja Nair |
| Connaught Place, New Delhi | Delhi | A (Flagship) | North India | Neha Kapoor |
| Lajpat Nagar, New Delhi | Delhi | B | North India | Vikram Singh |
| Koramangala, Bengaluru | Bengaluru | A (Flagship) | South India | Lakshmi Prasad |
| T. Nagar, Chennai | Chennai | B | South India | Arun Balaji |
| Park Street, Kolkata | Kolkata | B | East India | Suman Ghosh |
| CG Road, Ahmedabad | Ahmedabad | B | West India | Chirag Patel |

### Products (26 total)

| Category | ABC Foods SKUs | Competitor SKUs |
|---|---|---|
| Potato Snacks | ABC-PS-001–004 | CMP-PS-001–003 (Lay's, Bingo!) |
| Extruded Snacks | ABC-ES-001 | CMP-ES-001 (Kurkure) |
| Namkeen | ABC-NK-001–004 | CMP-NK-001–004 (Haldiram's, Bikaji) |
| Indian Sweets | ABC-SW-001–004 | CMP-SW-001 (Haldiram's) |
| Biscuits | ABC-BC-001–002 | CMP-BC-001, CMP-BC-003 (Parle, Britannia) |

### Visits & Audits (5 completed visits)

| Store | Date | Aisle | Compliance | Key Issue |
|---|---|---|---|---|
| Andheri West | Apr 7 | Potato Snacks | 93% | ABC-ES-001 gap (2 of 4 facings) |
| Andheri West | Apr 7 | Namkeen | 97.5% | Minor top-shelf gap |
| CG Road Ahmedabad | Apr 3 | Namkeen | 58% | Haldiram's at hero position, ABC-NK-001 near OOS |
| Connaught Place Delhi | Apr 8 | Indian Sweets | 99% | Benchmark — shared with North India region |
| Koramangala Bengaluru | Apr 9 | Potato Snacks | 74% | Bingo! displacing ABC-PS-001 at eye-level |

---

## Known Issues & Notes

| Issue | Impact | Workaround |
|---|---|---|
| `UNKNOWN_EXCEPTION` on SOAP Metadata API deploys | Cannot deploy CMT records or object fields via CLI | Used Apex Metadata API (`Metadata.Operations.enqueueDeployment`) for CMT records; Tooling API verified fields exist |
| `MetadataTransferError: Missing message metadata.transfer:Finalizing` | Flow/class deploys appear to fail but components ARE created in org | Verified via Tooling API query after each "failed" deploy |
| `PromptTemplate` not in CLI registry | Cannot deploy prompt templates via `sf project deploy` | Create manually via Setup → Prompt Builder |
| `RetailStoreKpi` / `RetailVisitKpi` require CGC Intelligence add-on | Cannot insert KPI records | Compliance data stored in `AssessmentTask.Description` and custom fields instead |

---

## Next Steps

### Immediate (to complete shelf audit demo)
1. **Create Prompt Template** — Setup → Einstein → Prompt Builder → `Shelf_Image_Analysis` (body above)
2. **Test end-to-end** — attach a shelf photo to a Visit, run `ShelfAuditAnalysisAction` via Flow
3. **Complete Merchandising Advisor** — dedicated `MerchandisingAdvisorAction` + `Merchandising_Recommendations` prompt template

### Phase 2 (Agent)
4. **Create Agentforce Agent** — `ABC_Foods_Shelf_Audit_Agent` with 4 topics
5. **Configure Agent Topics** — Shelf Image Audit, Merchandising Advisor, Competitor Intelligence, Task & Order Management
6. **Link Flow to Agent Action** — expose `Visual_Shelf_Audit_Orchestration` as agent-callable action

### Phase 3 (WhatsApp)
7. **Setup Salesforce Messaging** — WhatsApp channel via Meta Business API
8. **Build** `WhatsApp_Shelf_Audit_Trigger` flow — inbound photo → audit → reply
9. **Test WhatsApp round-trip** — rep sends shelf photo, receives compliance report in same thread

---

## File Structure

```
hackathon/
├── scripts/apex/
│   ├── 01_accounts_regions.apex
│   ├── 02_retail_stores.apex
│   ├── 03_products.apex
│   ├── 04_assortments_instore.apex
│   ├── 05_visits_audits.apex
│   └── 06_mobile_app_setup.apex
├── force-app/main/default/
│   ├── classes/
│   │   ├── ShelfAuditAnalysisAction.cls          ← Core audit engine
│   │   ├── AuditTaskGenerationAction.cls          ← Tasks + Order creation
│   │   └── EinsteinFilePromptAction.cls           ← Generic file-to-prompt
│   ├── objects/
│   │   ├── AssessmentTask/fields/                 ← 7 custom fields
│   │   └── Planogram_Standard__mdt/               ← CMT object + 6 fields
│   ├── customMetadata/
│   │   ├── Planogram_Standard.Potato_Snacks.md-meta.xml
│   │   ├── Planogram_Standard.Namkeen.md-meta.xml
│   │   ├── Planogram_Standard.Indian_Sweets.md-meta.xml
│   │   └── Planogram_Standard.Biscuits.md-meta.xml
│   └── flows/
│       └── Visual_Shelf_Audit_Orchestration.flow-meta.xml
└── docs/
    ├── Agentforce_Visual_Shelf_Audit_Solution_Plan.md
    ├── Deployment_Status.md                       ← this file
    └── promptTemplates_reference/
        └── Shelf_Image_Analysis.promptTemplate-meta.xml
```

---

*ABC Foods India | Agentforce Hackathon | April 2026*
