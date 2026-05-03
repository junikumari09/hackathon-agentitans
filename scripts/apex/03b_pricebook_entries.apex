// =============================================================
// Script 3b: PricebookEntry records - Standard Pricebook
// ABC Foods - Consumer Goods Cloud Data Import
// =============================================================

// Get Standard Pricebook
Id standardPricebookId = [
  SELECT Id
  FROM Pricebook2
  WHERE IsStandard = TRUE
  LIMIT 1
]
.Id;

// Get all Product2 records
Map<String, Product2> productMap = new Map<String, Product2>();
for (Product2 p : [SELECT Id, ProductCode FROM Product2]) {
  productMap.put(p.ProductCode, p);
}

// Create PricebookEntry records with pricing from product master data
List<PricebookEntry> pricebookEntries = new List<PricebookEntry>();

// ---- ABC FOODS PRODUCTS ----

// Potato Snacks
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-PS-001').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-PS-002').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-PS-003').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-PS-004').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Namkeen
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-NK-001').Id,
    UnitPrice = 60.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-NK-002').Id,
    UnitPrice = 70.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-NK-003').Id,
    UnitPrice = 110.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-NK-004').Id,
    UnitPrice = 40.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Indian Sweets
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-SW-001').Id,
    UnitPrice = 120.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-SW-002').Id,
    UnitPrice = 340.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-SW-003').Id,
    UnitPrice = 220.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-SW-004').Id,
    UnitPrice = 480.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Biscuits & Cookies
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-BC-001').Id,
    UnitPrice = 30.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-BC-002').Id,
    UnitPrice = 25.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Extruded Snacks
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('ABC-ES-001').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// ---- COMPETITOR PRODUCTS ----

// Haldiram's
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-NK-001').Id,
    UnitPrice = 70.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-NK-002').Id,
    UnitPrice = 80.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-SW-001').Id,
    UnitPrice = 140.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Bikaji
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-NK-003').Id,
    UnitPrice = 100.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-NK-004').Id,
    UnitPrice = 55.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Lay's
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-PS-001').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-PS-002').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Bingo!
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-PS-003').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Kurkure
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-ES-001').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Parle
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-BC-001').Id,
    UnitPrice = 20.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Britannia
pricebookEntries.add(
  new PricebookEntry(
    Pricebook2Id = standardPricebookId,
    Product2Id = productMap.get('CMP-BC-003').Id,
    UnitPrice = 35.00,
    IsActive = true,
    UseStandardPrice = false
  )
);

// Insert all pricebook entries
insert pricebookEntries;

System.debug('=== Pricebook Entries Created ===');
System.debug('Total PricebookEntries created: ' + pricebookEntries.size());
System.debug('Standard Pricebook ID: ' + standardPricebookId);

// Verify created entries
Integer abcPbeCount = 0;
Integer cmpPbeCount = 0;
for (PricebookEntry pbe : [
  SELECT Id, Product2.ProductCode
  FROM PricebookEntry
  WHERE Pricebook2Id = :standardPricebookId
]) {
  if (pbe.Product2.ProductCode.startsWith('ABC'))
    abcPbeCount++;
  else if (pbe.Product2.ProductCode.startsWith('CMP'))
    cmpPbeCount++;
}
System.debug('ABC Foods Price Book Entries: ' + abcPbeCount);
System.debug('Competitor Price Book Entries: ' + cmpPbeCount);
System.debug('=== Script 3b Complete ===');
