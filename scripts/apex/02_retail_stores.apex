// =============================================================
// Script 2: RetailStore records
// ABC Foods - Consumer Goods Cloud Data Import
// Run AFTER 01_accounts_regions.apex
// =============================================================

// --- Query Accounts and Regions created in Script 1 ---
Map<String, Id> accountMap = new Map<String, Id>();
for (Account a : [SELECT Id, AccountNumber FROM Account WHERE AccountNumber LIKE 'STR-%']) {
    accountMap.put(a.AccountNumber, a.Id);
}

Map<String, Id> regionMap = new Map<String, Id>();
for (RetailLocationGroup r : [SELECT Id, Name FROM RetailLocationGroup WHERE Name IN ('West India','North India','South India','East India')]) {
    regionMap.put(r.Name, r.Id);
}

System.debug('Accounts found: ' + accountMap.size());
System.debug('Regions found: ' + regionMap.size());

// --- Create RetailStore records ---
List<RetailStore> stores = new List<RetailStore>{
    new RetailStore(
        Name                           = 'ABC Foods - Andheri West, Mumbai',
        AccountId                      = accountMap.get('STR-001'),
        RetailLocationGroupId          = regionMap.get('West India'),
        StoreType                      = 'Flagship Store',
        Priority                       = 'High',
        RecommendedVisitFrequency      = 1,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = '14, Lokhandwala Market, Andheri West',
        City                           = 'Mumbai',
        State                          = 'Maharashtra',
        PostalCode                     = '400053',
        Country                        = 'India',
        Latitude                       = 19.1362,
        Longitude                      = 72.8267,
        Description                    = 'Tier A | 7800 sqft | 110 shelving units | 8 checkout lanes | Sales Rep: Rohan Desai'
    ),
    new RetailStore(
        Name                           = 'ABC Foods - Bandra, Mumbai',
        AccountId                      = accountMap.get('STR-002'),
        RetailLocationGroupId          = regionMap.get('West India'),
        StoreType                      = 'Regular Store',
        Priority                       = 'Medium',
        RecommendedVisitFrequency      = 2,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = '27, Hill Road, Bandra West',
        City                           = 'Mumbai',
        State                          = 'Maharashtra',
        PostalCode                     = '400050',
        Country                        = 'India',
        Latitude                       = 19.0596,
        Longitude                      = 72.8295,
        Description                    = 'Tier B | 4800 sqft | 68 shelving units | 5 checkout lanes | Sales Rep: Pooja Nair'
    ),
    new RetailStore(
        Name                           = 'ABC Foods - Connaught Place, New Delhi',
        AccountId                      = accountMap.get('STR-003'),
        RetailLocationGroupId          = regionMap.get('North India'),
        StoreType                      = 'Flagship Store',
        Priority                       = 'High',
        RecommendedVisitFrequency      = 1,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = 'Block B, Connaught Place',
        City                           = 'New Delhi',
        State                          = 'Delhi',
        PostalCode                     = '110001',
        Country                        = 'India',
        Latitude                       = 28.6315,
        Longitude                      = 77.2167,
        Description                    = 'Tier A | 9200 sqft | 130 shelving units | 10 checkout lanes | Sales Rep: Neha Kapoor'
    ),
    new RetailStore(
        Name                           = 'ABC Foods - Lajpat Nagar, New Delhi',
        AccountId                      = accountMap.get('STR-004'),
        RetailLocationGroupId          = regionMap.get('North India'),
        StoreType                      = 'Regular Store',
        Priority                       = 'Medium',
        RecommendedVisitFrequency      = 2,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = 'Central Market, Lajpat Nagar II',
        City                           = 'New Delhi',
        State                          = 'Delhi',
        PostalCode                     = '110024',
        Country                        = 'India',
        Latitude                       = 28.5700,
        Longitude                      = 77.2400,
        Description                    = 'Tier B | 5200 sqft | 72 shelving units | 5 checkout lanes | Sales Rep: Vikram Singh'
    ),
    new RetailStore(
        Name                           = 'ABC Foods - Koramangala, Bengaluru',
        AccountId                      = accountMap.get('STR-005'),
        RetailLocationGroupId          = regionMap.get('South India'),
        StoreType                      = 'Flagship Store',
        Priority                       = 'High',
        RecommendedVisitFrequency      = 1,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = '80 Feet Road, 4th Block, Koramangala',
        City                           = 'Bengaluru',
        State                          = 'Karnataka',
        PostalCode                     = '560034',
        Country                        = 'India',
        Latitude                       = 12.9352,
        Longitude                      = 77.6245,
        Description                    = 'Tier A | 8800 sqft | 125 shelving units | 9 checkout lanes | Sales Rep: Lakshmi Prasad'
    ),
    new RetailStore(
        Name                           = 'ABC Foods - T. Nagar, Chennai',
        AccountId                      = accountMap.get('STR-006'),
        RetailLocationGroupId          = regionMap.get('South India'),
        StoreType                      = 'Regular Store',
        Priority                       = 'Medium',
        RecommendedVisitFrequency      = 2,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = '23, Usman Road, T. Nagar',
        City                           = 'Chennai',
        State                          = 'Tamil Nadu',
        PostalCode                     = '600017',
        Country                        = 'India',
        Latitude                       = 13.0418,
        Longitude                      = 80.2341,
        Description                    = 'Tier B | 5600 sqft | 80 shelving units | 6 checkout lanes | Sales Rep: Arun Balaji'
    ),
    new RetailStore(
        Name                           = 'ABC Foods - Park Street, Kolkata',
        AccountId                      = accountMap.get('STR-007'),
        RetailLocationGroupId          = regionMap.get('East India'),
        StoreType                      = 'Regular Store',
        Priority                       = 'Medium',
        RecommendedVisitFrequency      = 2,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = '45 Park Street',
        City                           = 'Kolkata',
        State                          = 'West Bengal',
        PostalCode                     = '700016',
        Country                        = 'India',
        Latitude                       = 22.5513,
        Longitude                      = 88.3526,
        Description                    = 'Tier B | 5000 sqft | 70 shelving units | 5 checkout lanes | Sales Rep: Suman Ghosh'
    ),
    new RetailStore(
        Name                           = 'ABC Foods - CG Road, Ahmedabad',
        AccountId                      = accountMap.get('STR-008'),
        RetailLocationGroupId          = regionMap.get('West India'),
        StoreType                      = 'Regular Store',
        Priority                       = 'Medium',
        RecommendedVisitFrequency      = 2,
        RecommendedVisitFrequencyType  = 'Week',
        Street                         = 'CG Road, Navrangpura',
        City                           = 'Ahmedabad',
        State                          = 'Gujarat',
        PostalCode                     = '380009',
        Country                        = 'India',
        Latitude                       = 23.0392,
        Longitude                      = 72.5607,
        Description                    = 'Tier B | 4900 sqft | 66 shelving units | 5 checkout lanes | Sales Rep: Chirag Patel'
    )
};
insert stores;
System.debug('RetailStores created: ' + stores.size());
System.debug('=== Script 2 Complete ===');
