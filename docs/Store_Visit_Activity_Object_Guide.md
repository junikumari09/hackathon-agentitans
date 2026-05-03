# Store Visit Activity Object Guide

## Overview
The **ABC_Store_Visit_Activity__c** object is a comprehensive activity tracking system designed for retail store visits. It captures three main categories of information:
1. **SDD (Store Data Details)** - Store conditions and operational questions
2. **Planogram Check** - Shelf compliance and product placement verification
3. **Inventory Tracking** - Stock levels and product availability

## Object Structure

### Main Object
- **API Name**: `ABC_Store_Visit_Activity__c`
- **Label**: Store Visit Activity
- **Plural Label**: Store Visit Activities
- **Record Name**: Auto-number (SVA-{0000})

## Field Categories

### General Information Fields
| Field Name | API Name | Type | Description |
|------------|----------|------|-------------|
| Activity Number | Name | Auto Number | Unique identifier (SVA-{0000}) |
| Store | Store__c | Lookup(ABC_Store__c) | Related store location |
| Visit Date | Visit_Date__c | DateTime | Date and time of visit |
| Visit Status | Visit_Status__c | Picklist | Status: Scheduled, In Progress, Completed, Cancelled |
| Completed By | Completed_By__c | Lookup(User) | User who completed the activity |
| Overall Score | Overall_Score__c | Formula | Calculated composite score (0-100) |

### SDD (Store Data Details) Fields
These fields capture qualitative store observations:

| Field Name | API Name | Type | Values |
|------------|----------|------|--------|
| SDD: Store Cleanliness | SDD_Store_Cleanliness__c | Picklist | Excellent, Good, Average, Poor |
| SDD: Store Layout | SDD_Store_Layout__c | Picklist | Optimal, Good, Needs Improvement |
| SDD: Customer Traffic | SDD_Customer_Traffic__c | Picklist | High, Medium, Low |
| SDD: Staff Availability | SDD_Staff_Availability__c | Picklist | Sufficient, Adequate, Understaffed |
| SDD: Store Manager Present | SDD_Store_Manager_Present__c | Checkbox | Yes/No |
| SDD: Additional Notes | SDD_Notes__c | Long Text Area | Free-form notes (32,768 chars) |

### Planogram Check Fields
These fields track shelf compliance and product placement:

| Field Name | API Name | Type | Description |
|------------|----------|------|-------------|
| Planogram: Check Status | Planogram_Check_Status__c | Picklist | Not Started, In Progress, Completed, Failed |
| Planogram: Compliance Score | Planogram_Compliance_Score__c | Percent | 0-100% compliance score |
| Planogram: Shelf Share % | Planogram_Shelf_Share_Pct__c | Percent | Company's shelf space percentage |
| Planogram: Product Placement | Planogram_Product_Placement__c | Picklist | Compliant, Partially Compliant, Non-Compliant |
| Planogram: Missing SKUs | Planogram_Missing_SKUs__c | Long Text Area | List of missing product SKUs |
| Planogram: Recommendations | Planogram_Recommendations__c | Long Text Area | AI/manual recommendations |

### Inventory Tracking Fields
These fields monitor stock levels and availability:

| Field Name | API Name | Type | Description |
|------------|----------|------|-------------|
| Inventory: Check Status | Inventory_Check_Status__c | Picklist | Not Started, In Progress, Completed |
| Inventory: Overall Stock Level | Inventory_Stock_Level__c | Picklist | Well Stocked, Adequate, Low Stock, Critical |
| Inventory: Total SKUs Counted | Inventory_Total_SKUs_Counted__c | Number | Count of SKUs inventoried |
| Inventory: Out of Stock Count | Inventory_Out_of_Stock_Count__c | Number | Count of OOS items |
| Inventory: Low Stock Count | Inventory_Low_Stock_Count__c | Number | Count of low stock items |
| Inventory: Out of Stock SKUs | Inventory_Out_of_Stock_SKUs__c | Long Text Area | List of OOS product codes |
| Inventory: Recommendations | Inventory_Recommendations__c | Long Text Area | Restocking recommendations |

## Overall Score Formula

The Overall Score is automatically calculated using a weighted formula:

```
Overall Score = 
  (Planogram Compliance Score × 40%) +
  (SDD Cleanliness Score × 30%) +
  (Inventory Stock Level Score × 30%)

Where:
- Planogram Compliance Score: 0-100% (direct value)
- SDD Cleanliness Score: Excellent=25, Good=20, Average=15, Poor=10
- Inventory Stock Level Score: Well Stocked=25, Adequate=20, Low Stock=10, Critical=5
```

## Page Layout

The record detail page is organized into logical sections:

1. **Information** - General visit details and status
2. **SDD - Store Data Details** - Store observation questions
3. **SDD Notes** - Additional observations
4. **Planogram Check** - Shelf compliance metrics
5. **Planogram Recommendations** - Merchandising guidance
6. **Inventory Tracking** - Stock level details
7. **Inventory Recommendations** - Restocking advice
8. **System Information** - Audit fields

## List Views

Four pre-configured list views are available:

1. **All Store Visit Activities** - Complete list of all records
2. **Completed Visits** - Filtered to show only completed visits
3. **In Progress Visits** - Active visits currently being conducted
4. **Low Compliance Visits** - Visits with planogram compliance < 80%

## Integration Points

### Existing Objects
- **ABC_Store__c** - Parent store location
- **User** - Visit completion tracking

### Potential Integrations
This object can be integrated with:
- **Visit** object for Consumer Goods Cloud alignment
- **AssessmentTask** for detailed shelf audit workflows
- **Task** object for follow-up actions
- **Order** object for automated restocking

## Use Cases

### 1. Field Rep Visit Documentation
Field representatives can document store visits comprehensively, capturing:
- Store conditions (cleanliness, layout, staffing)
- Planogram compliance
- Inventory status

### 2. Compliance Monitoring
Management can track:
- Planogram compliance trends across stores
- Stores requiring intervention (Low Compliance view)
- Overall visit completion rates

### 3. Inventory Management
Track stock issues across the retail network:
- Out-of-stock patterns
- Low stock alerts
- Inventory recommendations for restocking

### 4. Performance Scoring
The Overall Score provides a single metric combining:
- Merchandising execution (40% weight)
- Store operations (30% weight)
- Inventory health (30% weight)

## Best Practices

### Data Entry
1. **Complete all three sections** - SDD, Planogram Check, and Inventory for accurate Overall Score calculation
2. **Use consistent date/time format** - Ensure Visit Date reflects actual visit timing
3. **Document missing SKUs clearly** - Use comma-separated SKU codes for easy parsing
4. **Provide actionable recommendations** - Be specific in Planogram and Inventory recommendations

### Reporting
1. Monitor the **Low Compliance Visits** view weekly
2. Track completion rates via **In Progress Visits** view
3. Use Overall Score trends to identify top/bottom performing stores

### Workflow Integration
This object can be used in automated workflows:
- Trigger Tasks when compliance scores fall below thresholds
- Send alerts for critical inventory situations
- Auto-create Orders for out-of-stock SKUs
- Feed data into Einstein Analytics dashboards

## Deployment Instructions

### Prerequisites
- Salesforce org with custom object creation rights
- ABC_Store__c object must exist in the org

### Deployment Steps
1. Deploy the custom object and all fields
2. Deploy the page layout
3. Deploy the custom tab
4. Deploy list views
5. Assign appropriate permissions via Permission Sets
6. Test with sample records

### Files Included
```
force-app/main/default/
├── objects/ABC_Store_Visit_Activity__c/
│   ├── ABC_Store_Visit_Activity__c.object-meta.xml
│   ├── fields/ (24 field metadata files)
│   └── listViews/ (4 list view files)
├── layouts/
│   └── ABC_Store_Visit_Activity__c-Store Visit Activity Layout.layout-meta.xml
└── tabs/
    └── ABC_Store_Visit_Activity__c.tab-meta.xml
```

## Quick Start Guide

### Creating a New Visit Activity Record
1. Navigate to **Store Visit Activities** tab
2. Click **New**
3. Fill in required fields:
   - Visit Date (required)
   - Visit Status (required, default: Scheduled)
4. Select the related Store
5. Complete SDD questions during the visit
6. Record Planogram compliance data
7. Document inventory findings
8. Review the auto-calculated Overall Score
9. Save the record

### Sample Use Case
**Scenario**: Field rep visits Mumbai store and finds low compliance

**Record Entry**:
- Store: ABC Foods - Andheri West, Mumbai
- Visit Date: Today's date
- Visit Status: Completed
- SDD Store Cleanliness: Good
- SDD Customer Traffic: High
- Planogram Compliance Score: 74%
- Planogram Product Placement: Partially Compliant
- Inventory Stock Level: Low Stock
- Missing SKUs: ABC-PS-001, ABC-NK-003

**Result**: Overall Score automatically calculates to ~57 points, triggering appearance in Low Compliance Visits view

## Related Documentation
- [Agentforce Visual Shelf Audit Solution Plan](Agentforce_Visual_Shelf_Audit_Solution_Plan.md)
- [Deployment Status](Deployment_Status.md)

---
*Created: April 28, 2026 | ABC Foods India | Agentforce Hackathon Project*
