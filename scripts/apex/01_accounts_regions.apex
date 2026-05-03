// =============================================================
// Script 1: Accounts (Parent + Stores + Competitor Brands)
//           + RetailLocationGroups (Regions)
// ABC Foods - Consumer Goods Cloud Data Import
// =============================================================

// --- 1. Parent Account: ABC Foods ---
Account parentAccount = new Account(
    Name        = 'ABC Foods India',
    Type        = 'Customer',
    Industry    = 'Consumer Goods',
    Phone       = '+91-22-4455-0000',
    BillingStreet      = 'Registered Office, Andheri East',
    BillingCity        = 'Mumbai',
    BillingState       = 'Maharashtra',
    BillingPostalCode  = '400069',
    BillingCountry     = 'India',
    Description = 'India\'s Leading Packaged Snacks & Sweets Company'
);
insert parentAccount;
System.debug('Parent Account Id: ' + parentAccount.Id);

// --- 2. Retail Location Groups (Regions) ---
List<RetailLocationGroup> regions = new List<RetailLocationGroup>{
    new RetailLocationGroup(Name='West India',  Description='Region Manager: Suresh Mehta'),
    new RetailLocationGroup(Name='North India', Description='Region Manager: Priya Sharma'),
    new RetailLocationGroup(Name='South India', Description='Region Manager: Anand Krishnan'),
    new RetailLocationGroup(Name='East India',  Description='Region Manager: Debashish Roy')
};
insert regions;
System.debug('Regions created: ' + regions.size());

// --- 3. Store-level Accounts (1 per physical store) ---
List<Account> storeAccounts = new List<Account>{
    new Account(
        Name='ABC Foods - Andheri West, Mumbai', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-001', Phone='+91-22-4455-0101',
        BillingStreet='14, Lokhandwala Market, Andheri West',
        BillingCity='Mumbai', BillingState='Maharashtra',
        BillingPostalCode='400053', BillingCountry='India',
        Rating='Hot', Description='Store Tier: A | Store Type: Flagship | Manager: Rekha Joshi'
    ),
    new Account(
        Name='ABC Foods - Bandra, Mumbai', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-002', Phone='+91-22-4455-0202',
        BillingStreet='27, Hill Road, Bandra West',
        BillingCity='Mumbai', BillingState='Maharashtra',
        BillingPostalCode='400050', BillingCountry='India',
        Rating='Warm', Description='Store Tier: B | Store Type: Standard | Manager: Nilesh Patil'
    ),
    new Account(
        Name='ABC Foods - Connaught Place, New Delhi', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-003', Phone='+91-11-4455-0303',
        BillingStreet='Block B, Connaught Place',
        BillingCity='New Delhi', BillingState='Delhi',
        BillingPostalCode='110001', BillingCountry='India',
        Rating='Hot', Description='Store Tier: A | Store Type: Flagship | Manager: Amit Gupta'
    ),
    new Account(
        Name='ABC Foods - Lajpat Nagar, New Delhi', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-004', Phone='+91-11-4455-0404',
        BillingStreet='Central Market, Lajpat Nagar II',
        BillingCity='New Delhi', BillingState='Delhi',
        BillingPostalCode='110024', BillingCountry='India',
        Rating='Warm', Description='Store Tier: B | Store Type: Standard | Manager: Sunita Yadav'
    ),
    new Account(
        Name='ABC Foods - Koramangala, Bengaluru', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-005', Phone='+91-80-4455-0505',
        BillingStreet='80 Feet Road, 4th Block, Koramangala',
        BillingCity='Bengaluru', BillingState='Karnataka',
        BillingPostalCode='560034', BillingCountry='India',
        Rating='Hot', Description='Store Tier: A | Store Type: Flagship | Manager: Kavitha Reddy'
    ),
    new Account(
        Name='ABC Foods - T. Nagar, Chennai', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-006', Phone='+91-44-4455-0606',
        BillingStreet='23, Usman Road, T. Nagar',
        BillingCity='Chennai', BillingState='Tamil Nadu',
        BillingPostalCode='600017', BillingCountry='India',
        Rating='Warm', Description='Store Tier: B | Store Type: Standard | Manager: Venkatesh Iyer'
    ),
    new Account(
        Name='ABC Foods - Park Street, Kolkata', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-007', Phone='+91-33-4455-0707',
        BillingStreet='45 Park Street',
        BillingCity='Kolkata', BillingState='West Bengal',
        BillingPostalCode='700016', BillingCountry='India',
        Rating='Warm', Description='Store Tier: B | Store Type: Standard | Manager: Subhajit Das'
    ),
    new Account(
        Name='ABC Foods - CG Road, Ahmedabad', ParentId=parentAccount.Id,
        Type='Customer', AccountNumber='STR-008', Phone='+91-79-4455-0808',
        BillingStreet='CG Road, Navrangpura',
        BillingCity='Ahmedabad', BillingState='Gujarat',
        BillingPostalCode='380009', BillingCountry='India',
        Rating='Warm', Description='Store Tier: B | Store Type: Standard | Manager: Hetal Shah'
    )
};
insert storeAccounts;
System.debug('Store Accounts created: ' + storeAccounts.size());

// --- 4. Competitor Brand Accounts ---
List<Account> competitorAccounts = new List<Account>{
    new Account(
        Name='Haldirams', Type='Competitor', Industry='Consumer Goods',
        BillingCity='Nagpur', BillingState='Maharashtra', BillingCountry='India',
        Description='Market leader in Namkeen and Traditional Sweets. Threat Level: Critical. Est. Market Share: 28.4%'
    ),
    new Account(
        Name='Bikaji Foods International', Type='Competitor', Industry='Consumer Goods',
        BillingCity='Bikaner', BillingState='Rajasthan', BillingCountry='India',
        Description='Strong in North & West India. Bhujia & Mixture specialist. Threat Level: High. Est. Market Share: 14.7%'
    ),
    new Account(
        Name='Lays (PepsiCo India)', Type='Competitor', Industry='Consumer Goods',
        BillingCity='Gurugram', BillingState='Haryana', BillingCountry='India',
        Description='Largest wafer/chips brand in India. Massive trade spend. Threat Level: Critical. Est. Market Share: 22.1%'
    ),
    new Account(
        Name='Bingo! (ITC Limited)', Type='Competitor', Industry='Consumer Goods',
        BillingCity='Bengaluru', BillingState='Karnataka', BillingCountry='India',
        Description='Fastest-growing snack brand. Aggressive shelf-space buying. Threat Level: Critical. Est. Market Share: 16.3%'
    ),
    new Account(
        Name='Parle Products', Type='Competitor', Industry='Consumer Goods',
        BillingCity='Mumbai', BillingState='Maharashtra', BillingCountry='India',
        Description='Dominant in Biscuits. Parle-G is world\'s largest selling biscuit. Threat Level: Critical. Est. Market Share: 32.5%'
    ),
    new Account(
        Name='Britannia Industries', Type='Competitor', Industry='Consumer Goods',
        BillingCity='Bengaluru', BillingState='Karnataka', BillingCountry='India',
        Description='Premium biscuit portfolio. Good Day, NutriChoice, Bourbon. Threat Level: High. Est. Market Share: 26.8%'
    ),
    new Account(
        Name='Kurkure (PepsiCo India)', Type='Competitor', Industry='Consumer Goods',
        BillingCity='Gurugram', BillingState='Haryana', BillingCountry='India',
        Description='Market leader in Extruded Snacks. Deep rural penetration. Threat Level: High. Est. Market Share: 19.6%'
    )
};
insert competitorAccounts;
System.debug('Competitor Brand Accounts created: ' + competitorAccounts.size());
System.debug('=== Script 1 Complete ===');
