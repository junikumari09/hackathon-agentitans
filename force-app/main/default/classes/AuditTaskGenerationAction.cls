/**
 * AuditTaskGenerationAction
 *
 * Creates follow-up Tasks and a draft replenishment Order from
 * the output of ShelfAuditAnalysisAction.
 *
 * Called by: Agentforce "Task and Order Management" topic
 *            Visual_Shelf_Audit_Orchestration flow
 */
public with sharing class AuditTaskGenerationAction {

    @InvocableMethod(
        label       = 'Generate Audit Follow-Up Tasks and Order'
        description = 'Creates follow-up Tasks for missing SKUs / competitor intrusions and a draft replenishment Order from shelf audit results.'
        category    = 'Consumer Goods'
    )
    public static List<Result> execute(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request req : requests) {
            results.add(processOne(req));
        }
        return results;
    }

    private static Result processOne(Request req) {
        Result res = new Result();
        try {
            // ── 1. Resolve store and user context ───────────────────────────
            Id currentUserId = UserInfo.getUserId();
            Id storeId       = null;
            String storeName = req.storeName;

            if (String.isNotBlank(req.visitId)) {
                List<Visit> visits = [
                    SELECT PlaceId, Account.Name
                    FROM   Visit
                    WHERE  Id = :req.visitId
                    LIMIT  1
                ];
                if (!visits.isEmpty()) {
                    storeId   = visits[0].PlaceId;
                    if (String.isBlank(storeName)) storeName = visits[0].Account?.Name;
                }
            }

            // ── 2. Create follow-up Tasks ────────────────────────────────────
            List<Task> tasks = new List<Task>();
            Date dueDate = Date.today().addDays(1);

            // Tasks for missing SKUs
            if (String.isNotBlank(req.missingSkus)) {
                for (String sku : req.missingSkus.split(',')) {
                    sku = sku.trim();
                    if (String.isBlank(sku)) continue;

                    // Look up product name
                    String skuLabel = sku;
                    List<Product2> prods = [SELECT Name FROM Product2 WHERE ProductCode = :sku LIMIT 1];
                    if (!prods.isEmpty()) skuLabel = prods[0].Name + ' (' + sku + ')';

                    Boolean isHero = sku == 'ABC-PS-001' || sku == 'ABC-NK-001' || sku == 'ABC-SW-001';
                    tasks.add(new Task(
                        Subject         = (isHero ? 'URGENT: Restock ' : 'Restock ') + skuLabel,
                        Description     = 'Missing SKU detected during shelf audit at ' + storeName
                                        + '. Compliance action required. Hero SKU: ' + isHero,
                        Priority        = isHero ? 'High' : 'Normal',
                        Status          = 'Not Started',
                        ActivityDate    = dueDate,
                        OwnerId         = currentUserId,
                        WhatId          = String.isNotBlank(req.visitId) ? (Id) req.visitId : null
                    ));
                }
            }

            // Tasks for competitor intrusions
            if (String.isNotBlank(req.competitorDataJson)) {
                List<Object> competitors = (List<Object>) JSON.deserializeUntyped(req.competitorDataJson);
                for (Object o : competitors) {
                    Map<String, Object> comp = (Map<String, Object>) o;
                    String brand   = String.valueOf(comp.get('brand'));
                    String product = String.valueOf(comp.get('product'));
                    Object facings = comp.get('estimatedFacings');
                    tasks.add(new Task(
                        Subject         = 'Remove competitor: ' + brand + ' from ABC Foods zone',
                        Description     = 'Competitor product "' + product + '" (' + facings
                                        + ' facings) detected in ABC Foods planogram position at '
                                        + storeName + '. Negotiate removal with store manager.',
                        Priority        = 'High',
                        Status          = 'Not Started',
                        ActivityDate    = dueDate,
                        OwnerId         = currentUserId,
                        WhatId          = String.isNotBlank(req.visitId) ? (Id) req.visitId : null
                    ));
                }
            }

            // Critical score task
            if (req.complianceScore != null && req.complianceScore < 80) {
                tasks.add(new Task(
                    Subject         = 'URGENT: Planogram reset required — ' + storeName,
                    Description     = 'Compliance score ' + req.complianceScore
                                    + '% is below 80% threshold. Full planogram reset needed within 24 hours.',
                    Priority        = 'High',
                    Status          = 'Not Started',
                    ActivityDate    = dueDate,
                    OwnerId         = currentUserId,
                    WhatId          = String.isNotBlank(req.visitId) ? (Id) req.visitId : null
                ));
            }

            if (!tasks.isEmpty()) insert tasks;

            // ── 3. Create draft replenishment Order for missing SKUs ─────────
            Id orderId = null;
            if (String.isNotBlank(req.missingSkus) && storeId != null) {
                orderId = createReplenishmentOrder(storeId, storeName, req.missingSkus, req.visitId);
            }

            // ── 4. Build result ──────────────────────────────────────────────
            res.success        = true;
            res.tasksCreated   = tasks.size();
            res.draftOrderId   = orderId;
            List<String> taskSummary = new List<String>();
            for (Task t : tasks) taskSummary.add(t.Subject);
            res.taskSummary    = String.join(taskSummary, '\n');

        } catch (Exception e) {
            res.success      = false;
            res.errorMessage = e.getTypeName() + ': ' + e.getMessage();
        }
        return res;
    }

    // ── Draft Order Creation ─────────────────────────────────────────────────

    private static Id createReplenishmentOrder(Id storeId, String storeName,
                                                String missingSkusStr, String visitId) {
        // Find Account linked to the RetailStore
        List<RetailStore> stores = [SELECT AccountId FROM RetailStore WHERE Id = :storeId LIMIT 1];
        if (stores.isEmpty() || stores[0].AccountId == null) return null;
        Id accountId = stores[0].AccountId;

        // Get pricebook
        Id pricebookId = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;

        Order ord = new Order(
            AccountId     = accountId,
            Status        = 'Draft',
            EffectiveDate = Date.today(),
            Pricebook2Id  = pricebookId,
            Description   = 'Auto-generated replenishment order from shelf audit'
                          + (String.isNotBlank(visitId) ? ' (Visit: ' + visitId + ')' : '')
                          + '. Store: ' + storeName
        );
        insert ord;

        // Order items — one per missing SKU
        List<OrderItem> items = new List<OrderItem>();
        for (String sku : missingSkusStr.split(',')) {
            sku = sku.trim();
            if (String.isBlank(sku)) continue;

            List<PricebookEntry> pbes = [
                SELECT Id, UnitPrice, Product2Id
                FROM   PricebookEntry
                WHERE  Pricebook2Id = :pricebookId
                AND    Product2.ProductCode = :sku
                AND    IsActive = true
                LIMIT  1
            ];
            if (pbes.isEmpty()) continue;

            // Get default order quantity from Planogram metadata / product description
            Integer qty = getDefaultQty(sku);

            items.add(new OrderItem(
                OrderId          = ord.Id,
                Product2Id       = pbes[0].Product2Id,
                PricebookEntryId = pbes[0].Id,
                Quantity         = qty,
                UnitPrice        = pbes[0].UnitPrice,
                Description      = 'Replenishment — ' + sku + ' missing from shelf audit'
            ));
        }
        if (!items.isEmpty()) insert items;

        return ord.Id;
    }

    private static Integer getDefaultQty(String sku) {
        Map<String, Integer> defaults = new Map<String, Integer>{
            'ABC-PS-001' => 48, 'ABC-PS-002' => 48, 'ABC-PS-003' => 24, 'ABC-PS-004' => 24,
            'ABC-NK-001' => 24, 'ABC-NK-002' => 24, 'ABC-NK-003' => 12, 'ABC-NK-004' => 24,
            'ABC-SW-001' => 12, 'ABC-SW-002' => 6,  'ABC-SW-003' => 12, 'ABC-SW-004' => 6,
            'ABC-BC-001' => 36, 'ABC-BC-002' => 36, 'ABC-ES-001' => 48
        };
        return defaults.containsKey(sku) ? defaults.get(sku) : 12;
    }

    // ─── Invocable I/O ───────────────────────────────────────────────────────

    public class Request {
        @InvocableVariable(label='Visit Id' required=false)
        public String visitId;

        @InvocableVariable(label='Store Name' required=false)
        public String storeName;

        @InvocableVariable(label='Missing SKUs (comma-separated)' required=false)
        public String missingSkus;

        @InvocableVariable(label='Competitor Data JSON' required=false)
        public String competitorDataJson;

        @InvocableVariable(label='Compliance Score' required=false)
        public Double complianceScore;
    }

    public class Result {
        @InvocableVariable(label='Success')
        public Boolean success;

        @InvocableVariable(label='Tasks Created (count)')
        public Integer tasksCreated;

        @InvocableVariable(label='Task Summary (one per line)')
        public String taskSummary;

        @InvocableVariable(label='Draft Order Id')
        public String draftOrderId;

        @InvocableVariable(label='Error Message')
        public String errorMessage;
    }
}