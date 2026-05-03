// =============================================================
// Script 7: RetailVisitKpi — one per AssessmentIndicatorDefinition
//           per Visit, linked via AssessmentIndDefinitionId
// ABC Foods - Consumer Goods Cloud Data Import
// Run AFTER 06_mobile_app_setup.apex
// =============================================================

// --- Query AssessmentIndicatorDefinitions ---
Map<String, Id> indMap = new Map<String, Id>();
for (AssessmentIndicatorDefinition aid : [SELECT Id, Name FROM AssessmentIndicatorDefinition]) {
    indMap.put(aid.Name, aid.Id);
}
System.debug('AssessmentIndicatorDefinitions found: ' + indMap.keySet());

// --- Query AssessmentTasks keyed by ParentId (Visit Id) ---
Map<Id, AssessmentTask> visitToTask = new Map<Id, AssessmentTask>();
for (AssessmentTask at : [SELECT Id, ParentId FROM AssessmentTask WHERE TaskType = 'PlanogramCheck']) {
    visitToTask.put(at.ParentId, at);
}

// --- Query Visits (ordered to match audit scenarios) ---
List<Visit> visits = [
    SELECT Id, PlaceId, Place.Name, PlannedVisitStartTime
    FROM   Visit
    ORDER BY PlannedVisitStartTime
];
System.debug('Visits found: ' + visits.size());

// --- Query Products ---
Map<String, Id> productMap = new Map<String, Id>();
for (Product2 p : [SELECT Id, ProductCode FROM Product2 WHERE ProductCode LIKE 'ABC-%']) {
    productMap.put(p.ProductCode, p.Id);
}

// ===========================================================
// KPI RECORDS — 8 indicators × 5 visits = 40 records
//
// Indicators mapped to RetailVisitKpi.Type:
//   Facing Count              → Facing       (IntegerValue)
//   Share of Shelf (%)        → ShareOfShelf (DecimalValue)
//   Out of Stock Flag         → OutOfStock   (BooleanValue)
//   Competitor Intrusion Count→ Inventory    (IntegerValue, reused)
//   Planogram Compliance Score→ Revenue      (DecimalValue, reused)
//   Stock Quantity            → Inventory    (IntegerValue)
//   Promotion Compliance Flag → OutOfStock   (BooleanValue, reused)
//
// Each visit scenario from script 05 audit data
// ===========================================================

List<RetailVisitKpi> kpis = new List<RetailVisitKpi>();

// Helper closure not available in Apex — inline visit loop
for (Integer vi = 0; vi < visits.size(); vi++) {
    Visit v = visits[vi];
    AssessmentTask at = visitToTask.get(v.Id);
    if (at == null) continue;
    Id taskId = at.Id;
    Id visitId = v.Id;

    // ── Per-visit KPI values ───────────────────────────────────────────────
    // vi=0 Andheri West Potato Snacks: 93% compliance, 38.5% share, 1 competitor
    // vi=1 Andheri West Namkeen:       97.5% compliance, 42% share, 0 competitors
    // vi=2 CG Road Ahmedabad Namkeen:  58% compliance, 22% share, 5 competitors  CRITICAL
    // vi=3 Connaught Place Sweets:     99% compliance, 44.8% share, 0 competitors
    // vi=4 Koramangala Potato Snacks:  74% compliance, 26% share, 4 competitors

    List<Double> complianceScores  = new List<Double>{93.0, 97.5, 58.0, 99.0, 74.0};
    List<Double> shareOfShelf      = new List<Double>{38.5, 42.0, 22.0, 44.8, 26.0};
    List<Double> competitorCounts  = new List<Double>{1.0,  0.0,  5.0,  0.0,  4.0};
    List<String> heroSkus          = new List<String>{'ABC-PS-001','ABC-NK-001','ABC-NK-001','ABC-SW-001','ABC-PS-001'};
    List<Double> heroTarget        = new List<Double>{6.0, 6.0, 6.0, 5.0, 6.0};
    List<Double> heroActual        = new List<Double>{6.0, 6.0, 1.0, 5.0, 2.0};
    List<Double> stockTarget       = new List<Double>{48.0, 24.0, 24.0, 12.0, 48.0};
    List<Double> stockActual       = new List<Double>{44.0, 26.0,  3.0, 14.0, 18.0};
    List<String> oosFlags          = new List<String>{'false','false','true','false','false'};
    List<String> promoFlags        = new List<String>{'true', 'true', 'false','true', 'false'};

    Id heroProductId = productMap.get(heroSkus[vi]);
    Integer dispOrder = 0;

    // 1. Planogram Compliance Score → Type=Revenue (decimal reuse)
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId         = taskId,
        VisitId                  = visitId,
        AssessmentIndDefinitionId = indMap.get('Planogram Compliance Score (%)'),
        Type                     = 'Revenue',
        TargetDecimalValue       = 95.0,
        ActualDecimalValue       = complianceScores[vi],
        DisplayOrder             = ++dispOrder
    ));

    // 2. Share of Shelf → Type=ShareOfShelf
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId         = taskId,
        VisitId                  = visitId,
        AssessmentIndDefinitionId = indMap.get('Share of Shelf (%)'),
        Type                     = 'ShareOfShelf',
        TargetDecimalValue       = 40.0,
        ActualDecimalValue       = shareOfShelf[vi],
        DisplayOrder             = ++dispOrder
    ));

    // 3. Facing Count (hero SKU) → Type=Facing
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId         = taskId,
        VisitId                  = visitId,
        AssessmentIndDefinitionId = indMap.get('Facing Count'),
        ProductId                = heroProductId,
        Type                     = 'Facing',
        TargetIntegerValue       = heroTarget[vi].intValue(),
        ActualIntegerValue       = heroActual[vi].intValue(),
        DisplayOrder             = ++dispOrder
    ));

    // 4. Out of Stock Flag → Type=OutOfStock
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId          = taskId,
        VisitId                   = visitId,
        AssessmentIndDefinitionId = indMap.get('Out of Stock Flag'),
        ProductId                 = heroProductId,
        Type                      = 'OutOfStock',
        ActualStringValue         = oosFlags[vi],
        DisplayOrder              = ++dispOrder
    ));

    // 5. Competitor Intrusion Count → Type=Inventory (integer reuse)
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId          = taskId,
        VisitId                   = visitId,
        AssessmentIndDefinitionId = indMap.get('Competitor Intrusion Count'),
        Type                      = 'Inventory',
        TargetIntegerValue        = 0,
        ActualIntegerValue        = competitorCounts[vi].intValue(),
        DisplayOrder              = ++dispOrder
    ));

    // 6. Stock Quantity → Type=Inventory
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId          = taskId,
        VisitId                   = visitId,
        AssessmentIndDefinitionId = indMap.get('Stock Quantity'),
        ProductId                 = heroProductId,
        Type                      = 'Inventory',
        TargetIntegerValue        = stockTarget[vi].intValue(),
        ActualIntegerValue        = stockActual[vi].intValue(),
        DisplayOrder              = ++dispOrder
    ));

    // 7. Promotion Compliance Flag → Type=OutOfStock (boolean reuse)
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId          = taskId,
        VisitId                   = visitId,
        AssessmentIndDefinitionId = indMap.get('Promotion Compliance Flag'),
        Type                      = 'OutOfStock',
        ActualStringValue         = promoFlags[vi],
        DisplayOrder              = ++dispOrder
    ));

    // 8. Price (MRP of hero SKU for price-index tracking) → Type=Price
    kpis.add(new RetailVisitKpi(
        AssessmentTaskId          = taskId,
        VisitId                   = visitId,
        AssessmentIndDefinitionId = indMap.get('Share of Shelf (%)'), // closest available
        ProductId                 = heroProductId,
        Type                      = 'Price',
        TargetDecimalValue        = 20.0,
        ActualDecimalValue        = 20.0,
        DisplayOrder              = ++dispOrder
    ));
}

System.debug('KPI records prepared: ' + kpis.size());
insert kpis;
System.debug('RetailVisitKpi records inserted: ' + kpis.size());

// --- Verification ---
System.debug('=== KPI Summary by Visit ===');
for (Visit v : [SELECT Id, Place.Name FROM Visit ORDER BY PlannedVisitStartTime]) {
    List<RetailVisitKpi> vKpis = [
        SELECT Type, ActualDecimalValue, ActualIntegerValue, ActualBooleanValue,
               AssessmentIndDefinition.Name, Product.Name
        FROM   RetailVisitKpi
        WHERE  VisitId = :v.Id
        ORDER BY DisplayOrder
    ];
    System.debug('--- ' + v.Place.Name + ' (' + vKpis.size() + ' KPIs) ---');
    for (RetailVisitKpi k : vKpis) {
        String val = k.ActualDecimalValue != null  ? String.valueOf(k.ActualDecimalValue)
                   : k.ActualIntegerValue != null  ? String.valueOf(k.ActualIntegerValue)
                   : k.ActualBooleanValue != null  ? String.valueOf(k.ActualBooleanValue)
                   : 'null';
        System.debug('  ' + k.AssessmentIndDefinition.Name + ' → ' + val
            + (k.Product != null ? ' [' + k.Product.Name + ']' : ''));
    }
}
System.debug('=== Script 7 Complete ===');
