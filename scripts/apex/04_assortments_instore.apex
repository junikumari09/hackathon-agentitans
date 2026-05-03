// =============================================================
// Script 4: Assortment + AssortmentProduct + StoreAssortment
//           + InStoreLocation + StoreProduct + RetailStoreKpi
// ABC Foods - Consumer Goods Cloud Data Import
// Run AFTER 03_products.apex
// =============================================================

// --- Query Retail Stores ---
Map<String, Id> storeMap = new Map<String, Id>();
for (RetailStore rs : [SELECT Id, Name FROM RetailStore WHERE Name LIKE 'ABC Foods%']) {
    storeMap.put(rs.Name, rs.Id);
}
System.debug('Retail Stores found: ' + storeMap.size());

// --- Query ABC Products (exclude competitor) ---
Map<String, Id> productMap = new Map<String, Id>();
for (Product2 p : [SELECT Id, ProductCode, Name FROM Product2 WHERE ProductCode LIKE 'ABC-%']) {
    productMap.put(p.ProductCode, p.Id);
}
System.debug('ABC Products found: ' + productMap.size());

// ===========================================================
// 1. ASSORTMENT
// ===========================================================
Assortment assortment = new Assortment(
    Name        = 'ABC Foods India - Summer 2026 Assortment',
    Description = 'Core assortment for all ABC Foods India retail stores. Season: Summer 2026 (Apr-Sep). Categories: Potato Snacks, Namkeen, Indian Sweets, Biscuits, Extruded Snacks.'
);
insert assortment;
System.debug('Assortment created: ' + assortment.Id);

// ===========================================================
// 2. ASSORTMENT PRODUCTS (all 15 ABC SKUs)
// ===========================================================
List<AssortmentProduct> assortmentProducts = new List<AssortmentProduct>();
Map<String, Integer> defaultOrderQty = new Map<String, Integer>{
    'ABC-PS-001' => 48, 'ABC-PS-002' => 48, 'ABC-PS-003' => 24, 'ABC-PS-004' => 24,
    'ABC-NK-001' => 24, 'ABC-NK-002' => 24, 'ABC-NK-003' => 12, 'ABC-NK-004' => 24,
    'ABC-SW-001' => 12, 'ABC-SW-002' => 6,  'ABC-SW-003' => 12, 'ABC-SW-004' => 6,
    'ABC-BC-001' => 36, 'ABC-BC-002' => 36, 'ABC-ES-001' => 48
};
for (String skuCode : productMap.keySet()) {
    assortmentProducts.add(new AssortmentProduct(
        AssortmentId         = assortment.Id,
        ProductId            = productMap.get(skuCode),
        DefaultOrderQuantity = defaultOrderQty.containsKey(skuCode) ? defaultOrderQty.get(skuCode) : 12
    ));
}
insert assortmentProducts;
System.debug('AssortmentProducts created: ' + assortmentProducts.size());

// ===========================================================
// 3. STORE ASSORTMENTS (link assortment to all 8 stores)
// ===========================================================
List<StoreAssortment> storeAssortments = new List<StoreAssortment>();
Date startDate = Date.newInstance(2026, 4, 1);
Date endDate   = Date.newInstance(2026, 9, 30);
for (Id storeId : storeMap.values()) {
    storeAssortments.add(new StoreAssortment(
        AssortmentId = assortment.Id,
        RetailStoreId = storeId,
        StartDate    = startDate,
        EndDate      = endDate
    ));
}
insert storeAssortments;
System.debug('StoreAssortments created: ' + storeAssortments.size());

// ===========================================================
// 4. IN-STORE LOCATIONS (gondola sections per store)
// ===========================================================
List<InStoreLocation> inStoreLocations = new List<InStoreLocation>();
List<String> gondolaSections = new List<String>{'Aisle-2-West (Potato Snacks)', 'Aisle-3-East (Namkeen)', 'Perimeter-Wall-South (Indian Sweets)', 'Aisle-4-East (Biscuits & Cookies)'};
for (Id storeId : storeMap.values()) {
    for (String section : gondolaSections) {
        inStoreLocations.add(new InStoreLocation(
            Name               = section,
            RetailStoreId      = storeId,
            InStoreLocationType = 'Shelf',
            Description        = 'ABC Foods planogram section: ' + section
        ));
    }
}
insert inStoreLocations;
System.debug('InStoreLocations created: ' + inStoreLocations.size());

// Build a map: storeId -> section name -> InStoreLocation Id
Map<Id, Map<String, Id>> storeLocationMap = new Map<Id, Map<String, Id>>();
for (InStoreLocation isl : inStoreLocations) {
    if (!storeLocationMap.containsKey(isl.RetailStoreId)) {
        storeLocationMap.put(isl.RetailStoreId, new Map<String, Id>());
    }
    storeLocationMap.get(isl.RetailStoreId).put(isl.Name, isl.Id);
}

// ===========================================================
// 5. STORE PRODUCTS (key ABC SKUs at each store)
// ===========================================================
// Map SKU -> gondola section
Map<String, String> skuToSection = new Map<String, String>{
    'ABC-PS-001' => 'Aisle-2-West (Potato Snacks)',
    'ABC-PS-002' => 'Aisle-2-West (Potato Snacks)',
    'ABC-PS-003' => 'Aisle-2-West (Potato Snacks)',
    'ABC-PS-004' => 'Aisle-2-West (Potato Snacks)',
    'ABC-NK-001' => 'Aisle-3-East (Namkeen)',
    'ABC-NK-002' => 'Aisle-3-East (Namkeen)',
    'ABC-NK-003' => 'Aisle-3-East (Namkeen)',
    'ABC-NK-004' => 'Aisle-3-East (Namkeen)',
    'ABC-SW-001' => 'Perimeter-Wall-South (Indian Sweets)',
    'ABC-SW-002' => 'Perimeter-Wall-South (Indian Sweets)',
    'ABC-SW-003' => 'Perimeter-Wall-South (Indian Sweets)',
    'ABC-SW-004' => 'Perimeter-Wall-South (Indian Sweets)',
    'ABC-BC-001' => 'Aisle-4-East (Biscuits & Cookies)',
    'ABC-BC-002' => 'Aisle-4-East (Biscuits & Cookies)',
    'ABC-ES-001' => 'Aisle-2-West (Potato Snacks)'
};

List<StoreProduct> storeProducts = new List<StoreProduct>();
for (Id storeId : storeMap.values()) {
    Map<String, Id> locationMap = storeLocationMap.get(storeId);
    for (String skuCode : productMap.keySet()) {
        String section = skuToSection.get(skuCode);
        Id locationId  = (locationMap != null && section != null) ? locationMap.get(section) : null;
        storeProducts.add(new StoreProduct(
            RetailStoreId        = storeId,
            ProductId            = productMap.get(skuCode),
            InStoreLocationId    = locationId,
            StartDate            = startDate,
            EndDate              = endDate,
            DefaultOrderQuantity = defaultOrderQty.containsKey(skuCode) ? defaultOrderQty.get(skuCode) : 12
        ));
    }
}
insert storeProducts;
System.debug('StoreProducts created: ' + storeProducts.size());

// NOTE: RetailStoreKpi requires additional CGC license not enabled in this org.
// KPI targets are captured via RetailVisitKpi in script 05_visits_audits.apex instead.
System.debug('=== Script 4 Complete ===');
