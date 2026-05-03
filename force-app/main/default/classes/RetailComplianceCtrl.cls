public without sharing class RetailComplianceCtrl {

    // ── Server-side rendered properties ─────────────────────────────────────
    public String companyName    { get; private set; }
    public String userInitials   { get; private set; }
    public String userName       { get; private set; }
    public String selectedStoreId { get; set; }
    public List<SelectOption> storeOptions { get; private set; }

    public RetailComplianceCtrl() {
        List<Account> parentAccs = [
            SELECT Name FROM Account
            WHERE Name LIKE 'ABC Foods%'
            AND (NOT Name LIKE '%-%')
            ORDER BY CreatedDate ASC LIMIT 1
        ];
        if (!parentAccs.isEmpty()) {
            companyName = parentAccs[0].Name;
        } else {
            List<Account> anyAcc = [SELECT Name FROM Account
                WHERE Name LIKE 'ABC Foods%' ORDER BY CreatedDate ASC LIMIT 1];
            companyName = !anyAcc.isEmpty() ? anyAcc[0].Name.split('-')[0].trim() : 'ABC Foods';
        }

        User u = [SELECT FirstName, LastName, Name FROM User
                  WHERE Id = :UserInfo.getUserId() LIMIT 1];
        String f = (u.FirstName != null && u.FirstName.length() > 0) ? u.FirstName.substring(0,1) : '';
        String l = (u.LastName  != null && u.LastName.length()  > 0) ? u.LastName.substring(0,1)  : '';
        userInitials = (f + l).toUpperCase();
        userName     = u.Name;

        storeOptions = new List<SelectOption>();
        storeOptions.add(new SelectOption('', '— Select a Store —'));
        for (RetailStore rs : [
                SELECT Id, Name, City, Priority, StoreType
                FROM RetailStore ORDER BY Priority DESC NULLS LAST, Name LIMIT 50]) {
            String label = rs.Name + (rs.City != null ? ' (' + rs.City + ')' : '');
            storeOptions.add(new SelectOption(rs.Id, label));
        }
        selectedStoreId = '';
    }

    // ── Store data: visits + shelf locations + KPIs ──────────────────────────
    @RemoteAction
    public static String getStoreData(String storeId) {
        if (String.isBlank(storeId)) {
            return JSON.serialize(new Map<String, Object>{
                'visits'=>new List<Object>(),'locations'=>new List<Object>(),
                'kpis'=>new List<Object>(),'complianceScore'=>0
            });
        }

        // Visits
        List<Object> visits = new List<Object>();
        for (Visit v : [SELECT Id, Name, Status, PlannedVisitStartTime, VisitPriority
                FROM Visit WHERE RetailStoreId = :storeId
                ORDER BY PlannedVisitStartTime DESC NULLS LAST LIMIT 10]) {
            visits.add(new Map<String, Object>{
                'id'       => v.Id,
                'name'     => v.Name,
                'status'   => v.Status        != null ? v.Status        : '',
                'priority' => v.VisitPriority  != null ? v.VisitPriority  : '',
                'planned'  => v.PlannedVisitStartTime != null
                              ? v.PlannedVisitStartTime.format('d MMM yyyy') : ''
            });
        }

        // Shelf locations
        List<Object> locations = new List<Object>();
        for (InStoreLocation loc : [SELECT Id, Name, InStoreLocationType
                FROM InStoreLocation WHERE RetailStoreId = :storeId
                ORDER BY Name LIMIT 20]) {
            locations.add(new Map<String, Object>{
                'id'   => loc.Id,
                'name' => loc.Name,
                'type' => loc.InStoreLocationType != null ? loc.InStoreLocationType : ''
            });
        }

        // KPIs + ABC products
        List<RetailStoreKpi> rskList = [
            SELECT Id, KpiType, ProductId, Product.Name, Product.ProductCode,
                   Product.Description, TargetDecimalValue, TargetIntegerValue,
                   InStoreLocationCategory
            FROM RetailStoreKpi
            ORDER BY KpiType NULLS LAST, ProductId LIMIT 30
        ];

        List<Object> kpis = new List<Object>();
        Integer compliantCount = 0;
        for (RetailStoreKpi k : rskList) {
            String cat = '', size = '', mrp = '', planFacings = '';
            if (k.Product != null && k.Product.Description != null) {
                for (String part : k.Product.Description.split('\\|')) {
                    part = part.trim();
                    if      (part.startsWith('Category:'))          cat         = part.substringAfter('Category:').trim();
                    else if (part.startsWith('Size:'))              size        = part.substringAfter('Size:').trim();
                    else if (part.startsWith('MRP:'))               mrp         = part.substringAfter('MRP:').trim();
                    else if (part.startsWith('Planogram Facings:')) planFacings = part.substringAfter('Planogram Facings:').trim();
                }
            }
            Boolean hasTarget = (k.TargetIntegerValue != null && k.TargetIntegerValue > 0)
                             || (k.TargetDecimalValue  != null && k.TargetDecimalValue  > 0);
            if (hasTarget) compliantCount++;
            String statusLabel = hasTarget ? 'ok' : 'missing';
            if (k.KpiType == 'Inventory' && k.TargetIntegerValue != null && k.TargetIntegerValue < 10)
                statusLabel = 'low';

            kpis.add(new Map<String, Object>{
                'id'          => k.Id,
                'productId'   => k.ProductId != null ? k.ProductId : '',
                'kpiType'     => k.KpiType      != null ? k.KpiType      : 'Percentage',
                'productName' => k.Product      != null ? k.Product.Name : 'Unknown Product',
                'productCode' => k.Product      != null ? k.Product.ProductCode : '',
                'category'    => cat, 'size' => size, 'mrp' => mrp,
                'planFacings' => planFacings,
                'targetInt'   => k.TargetIntegerValue,
                'targetDec'   => k.TargetDecimalValue,
                'locationCat' => k.InStoreLocationCategory != null ? k.InStoreLocationCategory : '',
                'status'      => statusLabel
            });
        }

        Integer complianceScore = rskList.isEmpty() ? 75
            : Integer.valueOf(Math.round(Decimal.valueOf(compliantCount * 100) / rskList.size()));

        // Competitor products
        List<Object> competitors = new List<Object>();
        for (Product2 cp : [
                SELECT Id, Name, ProductCode, Description
                FROM Product2
                WHERE ProductCode LIKE 'CMP-%'
                ORDER BY Name LIMIT 20]) {
            String brand = '', category = '', cmpMrp = '', threat = '', competesWith = '', priceIdx = '';
            if (cp.Description != null) {
                for (String part : cp.Description.split('\\|')) {
                    part = part.trim();
                    if      (part.startsWith('Brand:'))            brand       = part.substringAfter('Brand:').trim();
                    else if (part.startsWith('Category:'))         category    = part.substringAfter('Category:').trim();
                    else if (part.startsWith('MRP:'))              cmpMrp      = part.substringAfter('MRP:').trim();
                    else if (part.startsWith('Threat:'))           threat      = part.substringAfter('Threat:').trim();
                    else if (part.startsWith('Competes with:'))    competesWith= part.substringAfter('Competes with:').trim();
                    else if (part.startsWith('Price Index vs ABC:'))priceIdx   = part.substringAfter('Price Index vs ABC:').trim();
                }
            }
            competitors.add(new Map<String, Object>{
                'id'          => cp.Id,
                'name'        => cp.Name,
                'productCode' => cp.ProductCode,
                'brand'       => brand,
                'category'    => category,
                'mrp'         => cmpMrp,
                'threat'      => threat,
                'competesWith'=> competesWith,
                'priceIdx'    => priceIdx
            });
        }

        return JSON.serialize(new Map<String, Object>{
            'visits' => visits, 'locations' => locations,
            'kpis' => kpis, 'complianceScore' => complianceScore,
            'competitors' => competitors
        });
    }

    // ── Visit data: tasks + visit KPIs ──────────────────────────────────────
    @RemoteAction
    public static String getVisitData(String visitId) {
        List<Object> tasks = new List<Object>();
        for (Task t : [SELECT Id, Subject, Status, Priority, ActivityDate
                FROM Task WHERE WhatId = :visitId
                ORDER BY Priority, ActivityDate NULLS LAST LIMIT 50]) {
            tasks.add(new Map<String, Object>{
                'id'      => t.Id, 'subject'  => t.Subject,
                'status'  => t.Status, 'priority' => t.Priority,
                'dueDate' => t.ActivityDate != null ? String.valueOf(t.ActivityDate) : '',
                'done'    => t.Status == 'Completed'
            });
        }
        List<Object> visitKpis = new List<Object>();
        for (RetailVisitKpi vk : [
                SELECT Id, ProductId, Product.Name, Product.ProductCode,
                       Type, ActualIntegerValue, TargetIntegerValue,
                       ActualDecimalValue, TargetDecimalValue
                FROM RetailVisitKpi WHERE VisitId = :visitId LIMIT 20]) {
            Boolean compliant = false;
            if (vk.TargetIntegerValue != null && vk.ActualIntegerValue != null)
                compliant = vk.ActualIntegerValue >= vk.TargetIntegerValue;
            else if (vk.TargetDecimalValue != null && vk.ActualDecimalValue != null)
                compliant = vk.ActualDecimalValue >= vk.TargetDecimalValue;
            visitKpis.add(new Map<String, Object>{
                'id'          => vk.Id,
                'productName' => vk.Product != null ? vk.Product.Name        : '',
                'productCode' => vk.Product != null ? vk.Product.ProductCode : '',
                'type'        => vk.Type != null ? vk.Type : '',
                'actualInt'   => vk.ActualIntegerValue, 'targetInt' => vk.TargetIntegerValue,
                'actualDec'   => vk.ActualDecimalValue, 'targetDec' => vk.TargetDecimalValue,
                'compliant'   => compliant
            });
        }
        return JSON.serialize(new Map<String, Object>{
            'tasks' => tasks, 'visitKpis' => visitKpis
        });
    }

    // ── Auto-generate tasks from audit findings ──────────────────────────────
    @RemoteAction
    public static String autoGenerateTasks(String visitId, String findingsJson) {
        List<Object> created = new List<Object>();
        try {
            List<Object> findings = (List<Object>) JSON.deserializeUntyped(findingsJson);
            List<Task> toInsert  = new List<Task>();
            for (Object f : findings) {
                Map<String, Object> fm = (Map<String, Object>) f;
                String subject  = (String) fm.get('subject');
                String priority = (String) fm.get('priority');
                if (String.isNotBlank(subject)) {
                    toInsert.add(new Task(
                        Subject      = subject,
                        Priority     = priority != null ? priority : 'High',
                        Status       = 'Not Started',
                        WhatId       = visitId,
                        ActivityDate = Date.today()
                    ));
                }
            }
            if (!toInsert.isEmpty()) insert toInsert;
            for (Task t : toInsert) {
                created.add(new Map<String, Object>{
                    'id' => t.Id, 'subject' => t.Subject,
                    'priority' => t.Priority, 'status' => 'Not Started', 'done' => false
                });
            }
            return JSON.serialize(new Map<String, Object>{ 'success' => true, 'tasks' => created });
        } catch (Exception e) {
            return JSON.serialize(new Map<String, Object>{ 'success' => false, 'error' => e.getMessage() });
        }
    }

    // ── Create single Task ───────────────────────────────────────────────────
    @RemoteAction
    public static String createTask(String subject, String priority, String visitId) {
        try {
            Task t = new Task(Subject=subject, Priority=priority, Status='Not Started',
                              WhatId=visitId, ActivityDate=Date.today());
            insert t;
            return JSON.serialize(new Map<String, Object>{
                'success'=>true,'id'=>t.Id,'subject'=>subject,
                'priority'=>priority,'status'=>'Not Started','done'=>false
            });
        } catch (Exception e) {
            return JSON.serialize(new Map<String, Object>{ 'success'=>false,'error'=>e.getMessage() });
        }
    }

    // ── Complete Task ────────────────────────────────────────────────────────
    @RemoteAction
    public static String completeTask(String taskId) {
        try {
            update new Task(Id=taskId, Status='Completed');
            return JSON.serialize(new Map<String, Object>{ 'success'=>true });
        } catch (Exception e) {
            return JSON.serialize(new Map<String, Object>{ 'success'=>false,'error'=>e.getMessage() });
        }
    }

    // ── Proactive replenishment order (creates Order + OrderItems) ───────────
    @RemoteAction
    public static String createReplenishmentOrder(String storeId, String itemsJson) {
        try {
            // Get Account linked to the store
            RetailStore rs = [SELECT Id, Name, AccountId FROM RetailStore WHERE Id = :storeId LIMIT 1];

            // Get a standard Pricebook
            Pricebook2 pb = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];

            Order ord = new Order(
                AccountId        = rs.AccountId,
                Status           = 'Draft',
                EffectiveDate    = Date.today(),
                Pricebook2Id     = pb.Id,
                Description      = 'Auto-generated replenishment — ' + rs.Name + ' — ' + Date.today()
            );
            insert ord;

            List<Object> items = (List<Object>) JSON.deserializeUntyped(itemsJson);
            List<OrderItem> lineItems = new List<OrderItem>();

            // Get PricebookEntries for requested products
            Set<Id> prodIds = new Set<Id>();
            for (Object itm : items) {
                Map<String, Object> im = (Map<String, Object>) itm;
                prodIds.add((Id)(String) im.get('productId'));
            }
            Map<Id, PricebookEntry> pbeMap = new Map<Id, PricebookEntry>();
            for (PricebookEntry pbe : [SELECT Id, Product2Id, UnitPrice
                    FROM PricebookEntry
                    WHERE Pricebook2Id = :pb.Id AND Product2Id IN :prodIds AND IsActive = true]) {
                pbeMap.put(pbe.Product2Id, pbe);
            }

            for (Object itm : items) {
                Map<String, Object> im = (Map<String, Object>) itm;
                Id prodId = (Id)(String) im.get('productId');
                Integer qty = im.get('qty') != null ? Integer.valueOf(String.valueOf(im.get('qty'))) : 12;
                PricebookEntry pbe = pbeMap.get(prodId);
                if (pbe != null) {
                    lineItems.add(new OrderItem(
                        OrderId         = ord.Id,
                        Product2Id      = prodId,
                        PricebookEntryId= pbe.Id,
                        Quantity        = qty,
                        UnitPrice       = pbe.UnitPrice
                    ));
                }
            }
            if (!lineItems.isEmpty()) insert lineItems;

            return JSON.serialize(new Map<String, Object>{
                'success'   => true,
                'orderId'   => ord.Id,
                'itemCount' => lineItems.size()
            });
        } catch (Exception e) {
            return JSON.serialize(new Map<String, Object>{ 'success'=>false, 'error'=>e.getMessage() });
        }
    }
}