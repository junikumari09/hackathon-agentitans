// =============================================================
// Script 6: CG Cloud Mobile App Setup
//           WorkType + AssessmentTaskDefinition
//           + AssessmentIndicatorDefinition + AssessmentTaskIndDefinition
// ABC Foods - Consumer Goods Cloud Mobile Configuration
// Run AFTER 05_visits_audits.apex
// =============================================================

// ===========================================================
// 1. WORK TYPES (Visit type templates for field reps)
// ===========================================================
List<WorkType> workTypes = new List<WorkType>{
    new WorkType(
        Name                    = 'Store Audit Visit',
        EstimatedDuration       = 1.0,
        DurationType            = 'Hours',
        Description             = 'Full store audit: planogram compliance check, inventory verification, competitor activity monitoring.',
        ShouldAutoCreateSvcAppt = false
    ),
    new WorkType(
        Name                    = 'Merchandising Visit',
        EstimatedDuration       = 2.0,
        DurationType            = 'Hours',
        Description             = 'In-store merchandising: shelf restocking, planogram reset, promotional display setup.',
        ShouldAutoCreateSvcAppt = false
    ),
    new WorkType(
        Name                    = 'New Store Onboarding',
        EstimatedDuration       = 4.0,
        DurationType            = 'Hours',
        Description             = 'First-time store setup: assortment agreement, planogram installation, rep briefing.',
        ShouldAutoCreateSvcAppt = false
    ),
    new WorkType(
        Name                    = 'Competitor Intelligence Visit',
        EstimatedDuration       = 1.0,
        DurationType            = 'Hours',
        Description             = 'Quick store drop: capture competitor shelf activity, pricing, and promotions.',
        ShouldAutoCreateSvcAppt = false
    )
};
insert workTypes;
System.debug('WorkTypes created: ' + workTypes.size());

// Build map for reference
Map<String, Id> workTypeMap = new Map<String, Id>();
for (WorkType wt : workTypes) {
    workTypeMap.put(wt.Name, wt.Id);
}

// ===========================================================
// 2. ASSESSMENT TASK DEFINITIONS (Task templates for mobile)
// ===========================================================
List<AssessmentTaskDefinition> taskDefs = new List<AssessmentTaskDefinition>{
    new AssessmentTaskDefinition(
        Name        = 'Planogram Compliance Check',
        TaskType    = 'PlanogramCheck',
        Description = 'Verify product facings, shelf positioning, and hero SKU placement against approved planogram. Capture compliance score and note competitor intrusions.'
    ),
    new AssessmentTaskDefinition(
        Name        = 'Inventory & Stock Check',
        TaskType    = 'InventoryCheck',
        Description = 'Check stock levels for all ABC Foods SKUs. Flag out-of-stock and near-OOS situations. Raise emergency restock if core SKUs are unavailable.'
    ),
    new AssessmentTaskDefinition(
        Name        = 'Promotion Display Audit',
        TaskType    = 'PromotionCheck',
        Description = 'Verify active promotions are correctly displayed: pricing stickers, offer banners, combo packs, seasonal displays (Diwali, Holi, Summer).'
    ),
    new AssessmentTaskDefinition(
        Name        = 'In-Store Survey',
        TaskType    = 'ConductInStoreSurveys',
        Description = 'Conduct store manager survey on satisfaction, order frequency, competitor activity, and product feedback. Collect Net Promoter Score.'
    ),
    new AssessmentTaskDefinition(
        Name        = 'Place Replenishment Order',
        TaskType    = 'PlaceOrder',
        Description = 'Review stock levels and place replenishment order for flagging SKUs. Confirm delivery timeline with store manager.'
    )
};
insert taskDefs;
System.debug('AssessmentTaskDefinitions created: ' + taskDefs.size());

// Build map for reference
Map<String, Id> taskDefMap = new Map<String, Id>();
for (AssessmentTaskDefinition atd : taskDefs) {
    taskDefMap.put(atd.Name, atd.Id);
}

// ===========================================================
// 3. ASSESSMENT INDICATOR DEFINITIONS (KPI metric types)
// ===========================================================
List<AssessmentIndicatorDefinition> indicatorDefs = new List<AssessmentIndicatorDefinition>{
    new AssessmentIndicatorDefinition(
        Name        = 'Facing Count',
        DataType    = 'Number',
        Description = 'Number of product facings on shelf. Target vs Actual. Hero SKUs require minimum 6 facings.'
    ),
    new AssessmentIndicatorDefinition(
        Name        = 'Share of Shelf (%)',
        DataType    = 'Percentage',
        Description = 'Percentage of shelf space occupied by ABC Foods products. Target: 40% minimum per category aisle.'
    ),
    new AssessmentIndicatorDefinition(
        Name        = 'Out of Stock Flag',
        DataType    = 'Boolean',
        Description = 'Indicates whether a SKU is out of stock. True = OOS, False = In Stock. Triggers emergency restock workflow.'
    ),
    new AssessmentIndicatorDefinition(
        Name        = 'Competitor Intrusion Count',
        DataType    = 'Number',
        Description = 'Number of competitor facings observed in ABC Foods planogram positions. Drives competitive displacement alerts.'
    ),
    new AssessmentIndicatorDefinition(
        Name        = 'Planogram Compliance Score (%)',
        DataType    = 'Percentage',
        Description = 'Overall planogram compliance percentage for the store visit. Target: 95%+. Below 80% triggers corrective action.'
    ),
    new AssessmentIndicatorDefinition(
        Name        = 'Stock Quantity',
        DataType    = 'Number',
        Description = 'Physical stock count for a SKU. Used to calculate days of supply and trigger reorder.'
    ),
    new AssessmentIndicatorDefinition(
        Name        = 'Promotion Compliance Flag',
        DataType    = 'Boolean',
        Description = 'Indicates if active promotion is correctly displayed in-store. True = Compliant, False = Non-compliant.'
    )
};
insert indicatorDefs;
System.debug('AssessmentIndicatorDefinitions created: ' + indicatorDefs.size());

// Build map for reference
Map<String, Id> indicatorMap = new Map<String, Id>();
for (AssessmentIndicatorDefinition aid : indicatorDefs) {
    indicatorMap.put(aid.Name, aid.Id);
}

// ===========================================================
// 4. ASSESSMENT TASK INDICATOR DEFINITIONS
//    (Link task templates to their KPI indicators)
// ===========================================================
List<AssessmentTaskIndDefinition> taskIndDefs = new List<AssessmentTaskIndDefinition>();

// Planogram Compliance Check -> Facing Count, Share of Shelf, Competitor Intrusion, Compliance Score
Id planogramTaskId = taskDefMap.get('Planogram Compliance Check');
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = planogramTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Facing Count'),
    DisplayOrder                 = 1
));
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = planogramTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Share of Shelf (%)'),
    DisplayOrder                 = 2
));
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = planogramTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Competitor Intrusion Count'),
    DisplayOrder                 = 3
));
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = planogramTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Planogram Compliance Score (%)'),
    DisplayOrder                 = 4
));

// Inventory & Stock Check -> Out of Stock Flag, Stock Quantity, Facing Count
Id inventoryTaskId = taskDefMap.get('Inventory & Stock Check');
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = inventoryTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Out of Stock Flag'),
    DisplayOrder                 = 1
));
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = inventoryTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Stock Quantity'),
    DisplayOrder                 = 2
));
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = inventoryTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Facing Count'),
    DisplayOrder                 = 3
));

// Promotion Display Audit -> Promotion Compliance Flag, Share of Shelf
Id promoTaskId = taskDefMap.get('Promotion Display Audit');
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = promoTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Promotion Compliance Flag'),
    DisplayOrder                 = 1
));
taskIndDefs.add(new AssessmentTaskIndDefinition(
    AssessmentTaskDefinitionId   = promoTaskId,
    AssessmentIndDefinitionId    = indicatorMap.get('Share of Shelf (%)'),
    DisplayOrder                 = 2
));

insert taskIndDefs;
System.debug('AssessmentTaskIndDefinitions created: ' + taskIndDefs.size());

System.debug('=== Script 6 Complete: CG Cloud Mobile App Setup Done ===');
System.debug('WorkTypes: ' + workTypes.size());
System.debug('AssessmentTaskDefinitions: ' + taskDefs.size());
System.debug('AssessmentIndicatorDefinitions: ' + indicatorDefs.size());
System.debug('AssessmentTaskIndDefinitions: ' + taskIndDefs.size());
