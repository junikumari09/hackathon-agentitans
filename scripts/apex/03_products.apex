// =============================================================
// Script 3: Product2 records - ABC Foods SKUs + Competitor SKUs
// ABC Foods - Consumer Goods Cloud Data Import
// =============================================================

List<Product2> products = new List<Product2>{

    // ---- POTATO SNACKS ----
    new Product2(
        Name                    = 'ABC Foods Classic Salted Wafers',
        ProductCode             = 'ABC-PS-001',
        StockKeepingUnit        = 'ABC-PS-001',
        Family                  = 'None',
        UniversalProductCode    = '8901234560001',
        IsActive                = true,
        Description             = 'Category: Potato Snacks | Sub-Category: Wafers | Size: 45g | MRP: 20 | Shelf Life: 180 days | Planogram Facings: 6'
    ),
    new Product2(
        Name                    = 'ABC Foods Masala Wafers',
        ProductCode             = 'ABC-PS-002',
        StockKeepingUnit        = 'ABC-PS-002',
        Family                  = 'None',
        UniversalProductCode    = '8901234560002',
        IsActive                = true,
        Description             = 'Category: Potato Snacks | Sub-Category: Wafers | Size: 45g | MRP: 20 | Shelf Life: 180 days | Planogram Facings: 6'
    ),
    new Product2(
        Name                    = 'ABC Foods Cream & Onion Chips',
        ProductCode             = 'ABC-PS-003',
        StockKeepingUnit        = 'ABC-PS-003',
        Family                  = 'None',
        UniversalProductCode    = '8901234560003',
        IsActive                = true,
        Description             = 'Category: Potato Snacks | Sub-Category: Chips | Size: 45g | MRP: 20 | Shelf Life: 180 days | Planogram Facings: 5'
    ),
    new Product2(
        Name                    = 'ABC Foods Potato Sticks - Peri Peri',
        ProductCode             = 'ABC-PS-004',
        StockKeepingUnit        = 'ABC-PS-004',
        Family                  = 'None',
        UniversalProductCode    = '8901234560004',
        IsActive                = true,
        Description             = 'Category: Potato Snacks | Sub-Category: Sticks | Size: 40g | MRP: 20 | Shelf Life: 180 days | Planogram Facings: 4'
    ),

    // ---- NAMKEEN ----
    new Product2(
        Name                    = 'ABC Foods Aloo Bhujia',
        ProductCode             = 'ABC-NK-001',
        StockKeepingUnit        = 'ABC-NK-001',
        Family                  = 'None',
        UniversalProductCode    = '8901234561001',
        IsActive                = true,
        Description             = 'Category: Namkeen | Sub-Category: Bhujia | Size: 200g | MRP: 60 | Shelf Life: 270 days | Planogram Facings: 6 (Hero SKU)'
    ),
    new Product2(
        Name                    = 'ABC Foods Moong Dal Namkeen',
        ProductCode             = 'ABC-NK-002',
        StockKeepingUnit        = 'ABC-NK-002',
        Family                  = 'None',
        UniversalProductCode    = '8901234561002',
        IsActive                = true,
        Description             = 'Category: Namkeen | Sub-Category: Chana Dal | Size: 200g | MRP: 70 | Shelf Life: 240 days | Planogram Facings: 3'
    ),
    new Product2(
        Name                    = 'ABC Foods Khatta Meetha Mix',
        ProductCode             = 'ABC-NK-003',
        StockKeepingUnit        = 'ABC-NK-003',
        Family                  = 'None',
        UniversalProductCode    = '8901234561003',
        IsActive                = true,
        Description             = 'Category: Namkeen | Sub-Category: Mixture | Size: 400g | MRP: 110 | Shelf Life: 270 days | Planogram Facings: 5'
    ),
    new Product2(
        Name                    = 'ABC Foods Thin Sev',
        ProductCode             = 'ABC-NK-004',
        StockKeepingUnit        = 'ABC-NK-004',
        Family                  = 'None',
        UniversalProductCode    = '8901234561004',
        IsActive                = true,
        Description             = 'Category: Namkeen | Sub-Category: Sev | Size: 150g | MRP: 40 | Shelf Life: 180 days | Planogram Facings: 3'
    ),

    // ---- INDIAN SWEETS ----
    new Product2(
        Name                    = 'ABC Foods Soan Papdi - Rose',
        ProductCode             = 'ABC-SW-001',
        StockKeepingUnit        = 'ABC-SW-001',
        Family                  = 'None',
        UniversalProductCode    = '8901234562001',
        IsActive                = true,
        Description             = 'Category: Indian Sweets | Sub-Category: Soan Papdi | Size: 250g | MRP: 120 | Shelf Life: 180 days | Hero SKU'
    ),
    new Product2(
        Name                    = 'ABC Foods Gulab Jamun - Tin',
        ProductCode             = 'ABC-SW-002',
        StockKeepingUnit        = 'ABC-SW-002',
        Family                  = 'None',
        UniversalProductCode    = '8901234562002',
        IsActive                = true,
        Description             = 'Category: Indian Sweets | Sub-Category: Gulab Jamun | Size: 1kg | MRP: 340 | Shelf Life: 365 days'
    ),
    new Product2(
        Name                    = 'ABC Foods Besan Laddoo',
        ProductCode             = 'ABC-SW-003',
        StockKeepingUnit        = 'ABC-SW-003',
        Family                  = 'None',
        UniversalProductCode    = '8901234562003',
        IsActive                = true,
        Description             = 'Category: Indian Sweets | Sub-Category: Laddoo | Size: 500g | MRP: 220 | Shelf Life: 90 days'
    ),
    new Product2(
        Name                    = 'ABC Foods Kaju Katli Gift Box',
        ProductCode             = 'ABC-SW-004',
        StockKeepingUnit        = 'ABC-SW-004',
        Family                  = 'None',
        UniversalProductCode    = '8901234562004',
        IsActive                = true,
        Description             = 'Category: Indian Sweets | Sub-Category: Kaju Katli | Size: 400g | MRP: 480 | Shelf Life: 60 days | Festive Season'
    ),

    // ---- BISCUITS & COOKIES ----
    new Product2(
        Name                    = 'ABC Foods Butter Cream Biscuits',
        ProductCode             = 'ABC-BC-001',
        StockKeepingUnit        = 'ABC-BC-001',
        Family                  = 'None',
        UniversalProductCode    = '8901234563001',
        IsActive                = true,
        Description             = 'Category: Biscuits & Cookies | Sub-Category: Cream Biscuits | Size: 120g | MRP: 30 | Shelf Life: 180 days | Planogram Facings: 4'
    ),
    new Product2(
        Name                    = 'ABC Foods Glucose Biscuits',
        ProductCode             = 'ABC-BC-002',
        StockKeepingUnit        = 'ABC-BC-002',
        Family                  = 'None',
        UniversalProductCode    = '8901234563002',
        IsActive                = true,
        Description             = 'Category: Biscuits & Cookies | Sub-Category: Glucose Biscuits | Size: 200g | MRP: 25 | Shelf Life: 180 days | Planogram Facings: 5'
    ),

    // ---- EXTRUDED SNACKS ----
    new Product2(
        Name                    = 'ABC Foods Masala Puffs',
        ProductCode             = 'ABC-ES-001',
        StockKeepingUnit        = 'ABC-ES-001',
        Family                  = 'None',
        UniversalProductCode    = '8901234564001',
        IsActive                = true,
        Description             = 'Category: Extruded Snacks | Sub-Category: Corn Puffs | Size: 40g | MRP: 20 | Shelf Life: 180 days | Planogram Facings: 4'
    ),

    // ===== COMPETITOR PRODUCTS =====

    // Haldiram's
    new Product2(
        Name                    = 'Haldirams Aloo Bhujia 200g',
        ProductCode             = 'CMP-NK-001',
        StockKeepingUnit        = 'CMP-NK-001',
        Family                  = 'None',
        UniversalProductCode    = '8906003000101',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Haldirams | Category: Namkeen-Bhujia | MRP: 70 | Competes with: ABC-NK-001 | Price Index vs ABC: 1.17 | Threat: Critical'
    ),
    new Product2(
        Name                    = 'Haldirams Moong Dal 200g',
        ProductCode             = 'CMP-NK-002',
        StockKeepingUnit        = 'CMP-NK-002',
        Family                  = 'None',
        UniversalProductCode    = '8906003000102',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Haldirams | Category: Namkeen-Chana Dal | MRP: 80 | Competes with: ABC-NK-002 | Price Index vs ABC: 1.14 | Threat: High'
    ),
    new Product2(
        Name                    = 'Haldirams Soan Papdi 250g',
        ProductCode             = 'CMP-SW-001',
        StockKeepingUnit        = 'CMP-SW-001',
        Family                  = 'None',
        UniversalProductCode    = '8906003001001',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Haldirams | Category: Sweets-Soan Papdi | MRP: 140 | Competes with: ABC-SW-001 | Price Index vs ABC: 1.17 | Threat: Critical'
    ),

    // Bikaji
    new Product2(
        Name                    = 'Bikaji Khatta Meetha 400g',
        ProductCode             = 'CMP-NK-003',
        StockKeepingUnit        = 'CMP-NK-003',
        Family                  = 'None',
        UniversalProductCode    = '8906009000301',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Bikaji | Category: Namkeen-Mixture | MRP: 100 | Competes with: ABC-NK-003 | Price Index vs ABC: 0.91 | Threat: High'
    ),
    new Product2(
        Name                    = 'Bikaji Aloo Bhujia 200g',
        ProductCode             = 'CMP-NK-004',
        StockKeepingUnit        = 'CMP-NK-004',
        Family                  = 'None',
        UniversalProductCode    = '8906009000101',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Bikaji | Category: Namkeen-Bhujia | MRP: 55 | Competes with: ABC-NK-001 | Price Index vs ABC: 0.92 | Threat: High'
    ),

    // Lay's
    new Product2(
        Name                    = 'Lays Classic Salted 45g',
        ProductCode             = 'CMP-PS-001',
        StockKeepingUnit        = 'CMP-PS-001',
        Family                  = 'None',
        UniversalProductCode    = '8901011000101',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Lays PepsiCo | Category: Potato Snacks-Wafers | MRP: 20 | Competes with: ABC-PS-001 | Price Index vs ABC: 1.00 | Threat: Critical'
    ),
    new Product2(
        Name                    = 'Lays Magic Masala 45g',
        ProductCode             = 'CMP-PS-002',
        StockKeepingUnit        = 'CMP-PS-002',
        Family                  = 'None',
        UniversalProductCode    = '8901011000102',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Lays PepsiCo | Category: Potato Snacks-Wafers | MRP: 20 | Competes with: ABC-PS-002 | Price Index vs ABC: 1.00 | Threat: Critical'
    ),

    // Bingo!
    new Product2(
        Name                    = 'Bingo Mad Angles Achaari Masti 52g',
        ProductCode             = 'CMP-PS-003',
        StockKeepingUnit        = 'CMP-PS-003',
        Family                  = 'None',
        UniversalProductCode    = '8901101000301',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Bingo ITC | Category: Potato Snacks-Chips | MRP: 20 | Competes with: ABC-PS-003 | Price Index vs ABC: 1.00 | Threat: Critical'
    ),

    // Kurkure
    new Product2(
        Name                    = 'Kurkure Masala Munch 40g',
        ProductCode             = 'CMP-ES-001',
        StockKeepingUnit        = 'CMP-ES-001',
        Family                  = 'None',
        UniversalProductCode    = '8901011001001',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Kurkure PepsiCo | Category: Extruded Snacks | MRP: 20 | Competes with: ABC-ES-001 | Price Index vs ABC: 1.00 | Threat: High'
    ),

    // Parle
    new Product2(
        Name                    = 'Parle-G Glucose Biscuits 200g',
        ProductCode             = 'CMP-BC-001',
        StockKeepingUnit        = 'CMP-BC-001',
        Family                  = 'None',
        UniversalProductCode    = '8901719000201',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Parle Products | Category: Biscuits-Glucose | MRP: 20 | Competes with: ABC-BC-002 | Price Index vs ABC: 0.80 | Threat: Critical'
    ),

    // Britannia
    new Product2(
        Name                    = 'Britannia Good Day Butter Cookies 120g',
        ProductCode             = 'CMP-BC-003',
        StockKeepingUnit        = 'CMP-BC-003',
        Family                  = 'None',
        UniversalProductCode    = '8901063000201',
        IsActive                = true,
        Description             = 'COMPETITOR | Brand: Britannia Industries | Category: Biscuits-Cream Biscuits | MRP: 35 | Competes with: ABC-BC-001 | Price Index vs ABC: 1.17 | Threat: High'
    )
};

insert products;

Integer abcCount = 0;
Integer cmpCount = 0;
for (Product2 p : products) {
    if (p.ProductCode.startsWith('ABC')) abcCount++;
    else cmpCount++;
}
System.debug('ABC Foods Products created: ' + abcCount);
System.debug('Competitor Products created: ' + cmpCount);
System.debug('Total Products created: ' + products.size());
System.debug('=== Script 3 Complete ===');
