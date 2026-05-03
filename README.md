<p align="center">
  <img src="https://img.shields.io/badge/Salesforce-00A1E0?style=for-the-badge&logo=salesforce&logoColor=white" alt="Salesforce"/>
  <img src="https://img.shields.io/badge/Agentforce-6B4FBB?style=for-the-badge&logo=salesforce&logoColor=white" alt="Agentforce"/>
  <img src="https://img.shields.io/badge/Consumer%20Goods%20Cloud-FF6B35?style=for-the-badge&logo=salesforce&logoColor=white" alt="Consumer Goods Cloud"/>
  <img src="https://img.shields.io/badge/WhatsApp-25D366?style=for-the-badge&logo=whatsapp&logoColor=white" alt="WhatsApp"/>
</p>

<h1 align="center">🛒 Visual Shelf Audit Agent</h1>
<h3 align="center">AI-Powered Retail Compliance for ABC Foods India</h3>

<p align="center">
  <strong>An Agentforce-powered solution that uses multimodal AI to analyze shelf photos, detect compliance issues, identify competitors, and automate field rep tasks — all via WhatsApp or mobile app.</strong>
</p>

---

## 🎯 Problem Statement

Field representatives for consumer goods companies spend significant time manually auditing retail shelves:
- Counting product facings
- Checking planogram compliance
- Documenting competitor presence
- Creating follow-up tasks
- Reporting compliance scores

**This solution automates the entire workflow with AI.**

---

## ✨ Features

| Feature | Description |
|---------|-------------|
| 📸 **Visual Shelf Audit** | Upload a shelf photo → Get instant compliance score via multimodal AI |
| 📊 **Planogram Compliance** | Automatic detection of missing SKUs and placement violations |
| 🔍 **Competitor Intelligence** | Identifies competitor products and estimated shelf share |
| ✅ **Auto-Task Generation** | Creates prioritized tasks for restocking and corrections |
| 📦 **Draft Order Creation** | Automatically generates replenishment orders for missing SKUs |
| 💬 **WhatsApp Integration** | Complete audit workflow via WhatsApp — photo in, report out |
| 📱 **Mobile-First** | Works with Consumer Goods Cloud mobile app |

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     FIELD REP                                   │
│              (Mobile App / WhatsApp)                            │
│                      📸 Shelf Photo                             │
└─────────────────────────┬───────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────────┐
│                  AGENTFORCE AGENT                               │
│            "ABC Foods Shelf Audit Agent"                        │
│                                                                 │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐ │
│  │  Shelf Image    │  │  Merchandising  │  │   Competitor    │ │
│  │     Audit       │  │    Advisor      │  │  Intelligence   │ │
│  └────────┬────────┘  └────────┬────────┘  └────────┬────────┘ │
│           │                    │                    │          │
│  ┌────────┴────────────────────┴────────────────────┴────────┐ │
│  │              Task & Order Management                      │ │
│  └───────────────────────────┬───────────────────────────────┘ │
└──────────────────────────────┼──────────────────────────────────┘
                               │
              ┌────────────────┼────────────────┐
              ▼                ▼                ▼
      ┌──────────────┐  ┌──────────────┐  ┌──────────────┐
      │   Einstein   │  │  Apex/Flows  │  │  CG Cloud    │
      │  Multimodal  │  │   Actions    │  │   Objects    │
      │     LLM      │  │              │  │              │
      └──────────────┘  └──────────────┘  └──────────────┘
```

---

## 📦 Use Cases

### 1️⃣ Visual Shelf Audit
```
Rep uploads photo → AI analyzes → Returns compliance score (0-100)
```

### 2️⃣ Merchandising Corrections
```
AI detects violations → Generates specific shelf correction instructions
```

### 3️⃣ Competitor Intelligence
```
Same photo → Identifies competitor brands + estimated facings
```

### 4️⃣ Auto-Task Generation
```
Missing SKUs → Creates prioritized tasks for field rep
```

### 5️⃣ WhatsApp Compliance Report
```
Photo via WhatsApp → Instant formatted compliance report reply
```

### 6️⃣ Proactive Ordering
```
Missing SKUs detected → Draft replenishment order created automatically
```

---

## 🚀 Quick Start

### Prerequisites

- Salesforce org with Consumer Goods Cloud
- Agentforce license
- Einstein Generative AI enabled
- Salesforce CLI (`sf`)

### Installation

```bash
# Clone the repository
git clone https://github.com/junikumari09/hackathon-agentitans.git
cd hackathon-agentitans

# Authorize your org
sf org login web -a MyOrg

# Deploy to your org
sf project deploy start --target-org MyOrg

# Assign permission sets
sf org assign permset --name ABC_Shelf_Audit_User --target-org MyOrg
```

### Setup Prompt Templates (Manual Step)

Navigate to **Setup → Einstein → Prompt Builder** and create:

| Template | Type | Purpose |
|----------|------|---------|
| `Shelf_Image_Analysis` | Flex (Multimodal) | Core image analysis |
| `Merchandising_Recommendations` | Flex | Action recommendations |
| `WhatsApp_Compliance_Report` | Flex | WhatsApp-formatted report |

---

## 📁 Project Structure

```
hackathon-agentitans/
├── 📂 force-app/main/default/
│   ├── 📂 classes/
│   │   ├── ShelfAuditAnalysisAction.cls      # Core audit engine
│   │   ├── AuditTaskGenerationAction.cls     # Tasks + Order creation
│   │   └── EinsteinFilePromptAction.cls      # File-to-prompt bridge
│   ├── 📂 objects/
│   │   ├── ABC_Store_Visit_Activity__c/      # Store visit tracking
│   │   └── Planogram_Standard__mdt/          # Planogram configurations
│   ├── 📂 flows/                             # Automation flows
│   ├── 📂 layouts/                           # Page layouts
│   └── 📂 tabs/                              # Custom tabs
├── 📂 data/                                  # Sample data
│   ├── competitor/                           # Competitor product data
│   ├── planogram/                            # Planogram layouts
│   └── sfa/                                  # Sales force automation data
├── 📂 docs/                                  # Documentation
├── 📂 scripts/apex/                          # Data setup scripts
└── 📂 manifest/                              # Package manifest
```

---

## 🔧 Components

### Apex Classes

| Class | Purpose |
|-------|---------|
| `ShelfAuditAnalysisAction` | Invocable action for multimodal shelf analysis |
| `AuditTaskGenerationAction` | Creates tasks and draft orders from audit results |
| `EinsteinFilePromptAction` | Generic bridge for file-based prompt templates |

### Custom Objects

| Object | Purpose |
|--------|---------|
| `ABC_Store_Visit_Activity__c` | Tracks store visits with audit data |
| `Planogram_Standard__mdt` | Configurable planogram rules (no code deploy) |

### Key Fields

- **Compliance Score** — AI-generated score 0-100
- **Shelf Share %** — Percentage of shelf space
- **Missing SKUs** — Products that need restocking
- **Competitor Data** — JSON array of detected competitors
- **Audit Status** — Compliant / Needs Attention / Critical

---

## 💬 WhatsApp Integration

Field reps can complete audits entirely via WhatsApp:

```
📱 Rep sends shelf photo via WhatsApp
        ↓
🤖 Agent analyzes image
        ↓
📊 Rep receives formatted report:

🚨 *Koramangala Store Shelf Audit*
━━━━━━━━━━━━━━━━━━━━━
Compliance: 74%
Shelf Share: 26% (target 40%)
Missing SKUs: 2
Competitors: 1 detected

*Actions:*
1. Remove Bingo! from eye-level hero zone
2. URGENT: Restock ABC-PS-001 Classic Wafers
3. Restock ABC-ES-001 Masala Puffs

✅ Draft order created. Approve in Salesforce.
```

---

## 📈 Scoring Rules

| Violation | Point Deduction |
|-----------|-----------------|
| Missing facing | -5 pts |
| Missing hero SKU | -10 pts |
| Competitor at hero position | -15 pts |

**Status Thresholds:**
- 🟢 **Compliant**: 90-100
- 🟡 **Needs Attention**: 80-89
- 🔴 **Critical**: Below 80

---

## 🛠️ Configuration

### Planogram Standards (Custom Metadata)

Configure via **Setup → Custom Metadata Types → Planogram Standard**:

| Category | Hero SKUs | Target Share | Min Score |
|----------|-----------|--------------|-----------|
| Potato Snacks | ABC-PS-001, ABC-PS-002 | 40% | 90 |
| Namkeen | ABC-NK-001 | 40% | 90 |
| Indian Sweets | ABC-SW-001 | 40% | 90 |
| Biscuits | ABC-BC-001, ABC-BC-002 | 35% | 85 |

---

## 👥 Team Agent Titans

Built for the **Agentforce Hackathon 2026** 🏆

---

## 📚 Documentation

- [Solution Plan](docs/Agentforce_Visual_Shelf_Audit_Solution_Plan.md)
- [Store Visit Activity Guide](docs/Store_Visit_Activity_Object_Guide.md)
- [Deployment Status](docs/Deployment_Status.md)

---

## 📄 License

This project is licensed under the MIT License.

---

<p align="center">
  <strong>Built with ❤️ using Salesforce Agentforce</strong>
</p>