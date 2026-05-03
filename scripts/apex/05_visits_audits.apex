// =============================================================
// Script 5: Visit + AssessmentTask + RetailVisitKpi
//           (Field Rep Visits & Shelf Compliance Audits)
// ABC Foods - Consumer Goods Cloud Data Import
// Run AFTER 04_assortments_instore.apex
// =============================================================

// --- Query Retail Stores ---
Map<String, Id> storeMap = new Map<String, Id>();
Map<String, Id> storeAccountMap = new Map<String, Id>();
for (RetailStore rs : [SELECT Id, Name, AccountId FROM RetailStore WHERE Name LIKE 'ABC Foods%']) {
    storeMap.put(rs.Name, rs.Id);
    storeAccountMap.put(rs.Name, rs.AccountId);
}

// --- Query ABC Products ---
Map<String, Id> productMap = new Map<String, Id>();
for (Product2 p : [SELECT Id, ProductCode FROM Product2 WHERE ProductCode LIKE 'ABC-%']) {
    productMap.put(p.ProductCode, p.Id);
}

// --- Query InStoreLocations ---
Map<Id, Map<String, Id>> storeLocMap = new Map<Id, Map<String, Id>>();
for (InStoreLocation isl : [SELECT Id, Name, RetailStoreId FROM InStoreLocation WHERE RetailStoreId IN :storeMap.values()]) {
    if (!storeLocMap.containsKey(isl.RetailStoreId)) {
        storeLocMap.put(isl.RetailStoreId, new Map<String, Id>());
    }
    storeLocMap.get(isl.RetailStoreId).put(isl.Name, isl.Id);
}

Id currentUserId = UserInfo.getUserId();

// ===========================================================
// 1. VISITS
// ===========================================================
List<String> storeNames = new List<String>{
    'ABC Foods - Andheri West, Mumbai',
    'ABC Foods - Andheri West, Mumbai',
    'ABC Foods - CG Road, Ahmedabad',
    'ABC Foods - Connaught Place, New Delhi',
    'ABC Foods - Koramangala, Bengaluru'
};
List<Datetime> visitDates = new List<Datetime>{
    Datetime.newInstance(2026, 4, 7,  11, 0, 0),
    Datetime.newInstance(2026, 4, 7,  11, 0, 0),
    Datetime.newInstance(2026, 4, 3,  10, 0, 0),
    Datetime.newInstance(2026, 4, 8,  10, 0, 0),
    Datetime.newInstance(2026, 4, 9,  12, 0, 0)
};
List<String> visitPriorities = new List<String>{'High','High','High','High','High'};
List<String> visitStatuses   = new List<String>{'Completed','Completed','Completed','Completed','Completed'};

List<Visit> visits = new List<Visit>();
for (Integer i = 0; i < storeNames.size(); i++) {
    Id storeId    = storeMap.get(storeNames[i]);
    Id accountId  = storeAccountMap.get(storeNames[i]);
    if (storeId != null) {
        visits.add(new Visit(
            PlaceId                = storeId,
            AccountId              = accountId,
            Status                 = visitStatuses[i],
            VisitPriority          = visitPriorities[i],
            VisitorId              = currentUserId,
            PlannedVisitStartTime  = visitDates[i]
        ));
    }
}
insert visits;
System.debug('Visits created: ' + visits.size());

// ===========================================================
// 2. ASSESSMENT TASKS (Planogram Check per visit)
// ===========================================================
List<String> taskCategories = new List<String>{
    'Potato Snacks Aisle', 'Namkeen Aisle',
    'Namkeen Aisle', 'Indian Sweets Section', 'Potato Snacks Aisle'
};
List<String> taskDescriptions = new List<String>{
    'PLG-PS-001: Eye-level hero SKU check for Wafers & Masala Puffs. Minor gap on ABC-ES-001 (2 of 4 facings). Lay\'s found at upper shelf.',
    'PLG-NK-001: Full compliance 97.5%. Minor top-shelf gap on ABC-NK-004. No competitor intrusions.',
    'PLG-NK-001: CRITICAL - Haldiram\'s occupying hero position. ABC-NK-001 near OOS. Emergency restock raised.',
    'PLG-SW-001: 99% compliance. Benchmark execution - shared with North India region.',
    'PLG-PS-001: Bingo! displacing ABC-PS-001 at eye-level hero zone. Compliance 74%. Competitor removed during visit.'
};
List<Double> complianceScores = new List<Double>{93.0, 97.5, 58.0, 99.0, 74.0};

List<AssessmentTask> assessmentTasks = new List<AssessmentTask>();
for (Integer i = 0; i < visits.size(); i++) {
    assessmentTasks.add(new AssessmentTask(
        Name                     = 'Planogram Audit - ' + taskCategories[i],
        ParentId                 = visits[i].Id,
        TaskType                 = 'PlanogramCheck',
        Status                   = 'Completed',
        Description              = taskDescriptions[i],
        SequenceNumber           = i + 1
    ));
}
insert assessmentTasks;
System.debug('AssessmentTasks created: ' + assessmentTasks.size());
// NOTE: RetailVisitKpi requires CGC Intelligence add-on not enabled in this org.
// Compliance data is captured in AssessmentTask.Description above.
System.debug('=== Script 5 Complete ===');
/*
// ===========================================================
// 3. RETAIL VISIT KPIs (Compliance scores per visit)
// ===========================================================
List<RetailVisitKpi> visitKpis = new List<RetailVisitKpi>();

// Visit 0 - Andheri: Potato Snacks Planogram audit
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[0].Id,
    VisitId            = visits[0].Id,
    Type               = 'Facing',
    ProductId          = productMap.get('ABC-PS-001'),
    TargetIntegerValue = 6,
    ActualIntegerValue = 6,
    DisplayOrder       = 1
));
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[0].Id,
    VisitId            = visits[0].Id,
    Type               = 'Facing',
    ProductId          = productMap.get('ABC-ES-001'),
    TargetIntegerValue = 4,
    ActualIntegerValue = 2,
    DisplayOrder       = 2
));
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[0].Id,
    VisitId            = visits[0].Id,
    Type               = 'ShareOfShelf',
    TargetDecimalValue = 40.0,
    ActualDecimalValue = 38.5,
    DisplayOrder       = 3
));

// Visit 1 - Andheri: Namkeen aisle (excellent)
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[1].Id,
    VisitId            = visits[1].Id,
    Type               = 'Facing',
    ProductId          = productMap.get('ABC-NK-001'),
    TargetIntegerValue = 6,
    ActualIntegerValue = 6,
    DisplayOrder       = 1
));
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[1].Id,
    VisitId            = visits[1].Id,
    Type               = 'ShareOfShelf',
    TargetDecimalValue = 40.0,
    ActualDecimalValue = 42.0,
    DisplayOrder       = 2
));

// Visit 2 - Ahmedabad: Critical non-compliance
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[2].Id,
    VisitId            = visits[2].Id,
    Type               = 'Facing',
    ProductId          = productMap.get('ABC-NK-001'),
    TargetIntegerValue = 6,
    ActualIntegerValue = 1,
    DisplayOrder       = 1
));
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[2].Id,
    VisitId            = visits[2].Id,
    Type               = 'OutOfStock',
    ProductId          = productMap.get('ABC-NK-004'),
    TargetIntegerValue = 0,
    ActualIntegerValue = 1,
    DisplayOrder       = 2
));
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[2].Id,
    VisitId            = visits[2].Id,
    Type               = 'ShareOfShelf',
    TargetDecimalValue = 40.0,
    ActualDecimalValue = 22.0,
    DisplayOrder       = 3
));

// Visit 3 - Connaught Place: Perfect sweets execution
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[3].Id,
    VisitId            = visits[3].Id,
    Type               = 'Facing',
    ProductId          = productMap.get('ABC-SW-001'),
    TargetIntegerValue = 5,
    ActualIntegerValue = 5,
    DisplayOrder       = 1
));
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[3].Id,
    VisitId            = visits[3].Id,
    Type               = 'ShareOfShelf',
    TargetDecimalValue = 40.0,
    ActualDecimalValue = 44.8,
    DisplayOrder       = 2
));

// Visit 4 - Bengaluru: Competitor takeover
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[4].Id,
    VisitId            = visits[4].Id,
    Type               = 'Facing',
    ProductId          = productMap.get('ABC-PS-001'),
    TargetIntegerValue = 6,
    ActualIntegerValue = 2,
    DisplayOrder       = 1
));
visitKpis.add(new RetailVisitKpi(
    AssessmentTaskId   = assessmentTasks[4].Id,
    VisitId            = visits[4].Id,
    Type               = 'ShareOfShelf',
    TargetDecimalValue = 40.0,
    ActualDecimalValue = 26.0,
    DisplayOrder       = 2
));

insert visitKpis;
System.debug('RetailVisitKpis created: ' + visitKpis.size());
*/
