/**
 * ShelfAuditAnalysisAction
 *
 * Invocable Apex called by the Agentforce "Shelf Audit" agent topic and
 * the Visual_Shelf_Audit_Orchestration flow.
 *
 * Steps:
 *   1. Resolve ContentVersionId from the Visit's attached file (if not supplied).
 *   2. Load Planogram_Standard__mdt for context grounding.
 *   3. Call the Shelf_Image_Analysis Prompt Template (multimodal).
 *   4. Parse the JSON response.
 *   5. Write results back to AssessmentTask custom fields.
 *   6. Return structured output to the caller (Agent / Flow).
 */
public with sharing class ShelfAuditAnalysisAction {

    // ─── Public API ─────────────────────────────────────────────────────────

    @InvocableMethod(
        label       = 'Analyze Shelf Image'
        description = 'Analyzes a shelf photo via Einstein multimodal LLM and returns planogram compliance, missing SKUs, competitor detections, and merchandising recommendations.'
        category    = 'Einstein AI'
    )
    public static List<Result> execute(List<Request> requests) {
        List<Result> results = new List<Result>();
        for (Request req : requests) {
            results.add(analyzeOne(req));
        }
        return results;
    }

    // ─── Core Logic ─────────────────────────────────────────────────────────

    private static Result analyzeOne(Request req) {
        Result res = new Result();
        try {
            // 1. Resolve ContentVersionId
            String cvId = req.contentVersionId;
            if (String.isBlank(cvId) && String.isNotBlank(req.visitId)) {
                cvId = resolveContentVersionId(req.visitId);
            }
            if (String.isBlank(cvId)) {
                res.success      = false;
                res.errorMessage = 'No shelf image found. Please attach a photo to the Visit before running the audit.';
                return res;
            }

            // 2. Load planogram grounding text
            String planogramContext = buildPlanogramContext();

            // 3. Call Shelf_Image_Analysis prompt template
            ConnectApi.EinsteinPromptTemplateGenerationsInput ptInput =
                new ConnectApi.EinsteinPromptTemplateGenerationsInput();
            ptInput.isPreview = false;

            Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();

            ConnectApi.WrappedValue fileVal = new ConnectApi.WrappedValue();
            fileVal.value = new Map<String, Object>{ 'id' => cvId };
            inputParams.put('Input:ShelfImage', fileVal);

            ConnectApi.WrappedValue storeVal = new ConnectApi.WrappedValue();
            storeVal.value = String.isNotBlank(req.storeName) ? req.storeName : 'ABC Foods Store';
            inputParams.put('Input:StoreName', storeVal);

            ConnectApi.WrappedValue planVal = new ConnectApi.WrappedValue();
            planVal.value = planogramContext;
            inputParams.put('Input:PlanogramStandards', planVal);

            ptInput.inputParams = inputParams;

            ConnectApi.EinsteinLlmAdditionalConfigInput cfg = new ConnectApi.EinsteinLlmAdditionalConfigInput();
            cfg.applicationName = 'PromptTemplateGenerationsInvocable';
            ptInput.additionalConfig = cfg;

            ConnectApi.EinsteinPromptTemplateGenerationsRepresentation response =
                ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                    'Shelf_Image_Analysis', ptInput
                );

            String rawJson = response.generations[0].text;

            // 4. Parse JSON response
            AuditResult audit = parseAuditJson(rawJson);

            // 5. Persist to AssessmentTask (if visitId supplied)
            if (String.isNotBlank(req.visitId)) {
                persistToAssessmentTask(req.visitId, cvId, audit);
            }

            // 6. Generate merchandising recommendations
            String recommendations = buildRecommendations(audit);

            // 7. Populate result
            res.success                    = true;
            res.complianceScore            = audit.complianceScore;
            res.shelfSharePct              = audit.shelfSharePct;
            res.missingSkus                = String.join(audit.missingSkus, ', ');
            res.competitorDataJson         = JSON.serialize(audit.competitorProducts);
            res.merchandisingRecommendations = recommendations;
            res.auditStatusLabel           = classifyStatus(audit.complianceScore);
            res.whatsAppReport             = buildWhatsAppReport(req.storeName, audit, recommendations);
            res.contentVersionId           = cvId;

        } catch (Exception e) {
            res.success      = false;
            res.errorMessage = e.getTypeName() + ': ' + e.getMessage();
        }
        return res;
    }

    // ─── Helpers ────────────────────────────────────────────────────────────

    private static String resolveContentVersionId(String visitId) {
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId
            FROM   ContentDocumentLink
            WHERE  LinkedEntityId = :visitId
            ORDER BY SystemModstamp DESC
            LIMIT  1
        ];
        if (links.isEmpty()) return null;

        List<ContentVersion> cvs = [
            SELECT Id
            FROM   ContentVersion
            WHERE  ContentDocumentId = :links[0].ContentDocumentId
            AND    IsLatest = true
            AND    FileType IN ('JPG','JPEG','PNG','GIF','WEBP')
            LIMIT  1
        ];
        return cvs.isEmpty() ? null : cvs[0].Id;
    }

    private static String buildPlanogramContext() {
        List<Planogram_Standard__mdt> standards = [
            SELECT Label, Category__c, HeroSkus__c, AllSkus__c,
                   TargetShelfSharePct__c, MinComplianceScore__c, ShelfLevel__c
            FROM   Planogram_Standard__mdt
        ];
        String ctx = 'ABC Foods Planogram Standards:\n';
        for (Planogram_Standard__mdt s : standards) {
            ctx += '- ' + s.Category__c + ': Hero SKUs=' + s.HeroSkus__c
                + ', All SKUs=' + s.AllSkus__c
                + ', Target shelf share=' + s.TargetShelfSharePct__c + '%'
                + ', Hero at ' + s.ShelfLevel__c + '\n';
        }
        ctx += '\nCompetitor brands to detect: Haldirams, Bikaji, Lays, Bingo, Kurkure, Parle, Britannia.';
        return ctx;
    }

    private static AuditResult parseAuditJson(String rawJson) {
        // Strip markdown code fences if LLM wraps response
        String cleaned = rawJson.trim();
        if (cleaned.startsWith('```')) {
            cleaned = cleaned.substringAfter('\n').substringBeforeLast('```').trim();
        }
        Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(cleaned);

        AuditResult audit    = new AuditResult();
        audit.complianceScore = toDouble(parsed.get('complianceScore'));
        audit.shelfSharePct   = toDouble(parsed.get('shelfSharePct'));

        audit.missingSkus = new List<String>();
        if (parsed.get('missingSkus') instanceof List<Object>) {
            for (Object o : (List<Object>) parsed.get('missingSkus')) {
                audit.missingSkus.add(String.valueOf(o));
            }
        }

        audit.heroSkuPresent = new List<String>();
        if (parsed.get('heroSkuPresent') instanceof List<Object>) {
            for (Object o : (List<Object>) parsed.get('heroSkuPresent')) {
                audit.heroSkuPresent.add(String.valueOf(o));
            }
        }

        audit.violations = new List<String>();
        if (parsed.get('violations') instanceof List<Object>) {
            for (Object o : (List<Object>) parsed.get('violations')) {
                audit.violations.add(String.valueOf(o));
            }
        }

        audit.competitorProducts = new List<Map<String, Object>>();
        if (parsed.get('competitorProducts') instanceof List<Object>) {
            for (Object o : (List<Object>) parsed.get('competitorProducts')) {
                audit.competitorProducts.add((Map<String, Object>) o);
            }
        }

        return audit;
    }

    private static void persistToAssessmentTask(String visitId, String cvId, AuditResult audit) {
        List<AssessmentTask> tasks = [
            SELECT Id, ComplianceScore__c, ShelfSharePct__c,
                   CompetitorData__c, MissingSkus__c, AuditImageId__c,
                   AuditStatus__c, MerchandisingRecommendations__c
            FROM   AssessmentTask
            WHERE  ParentId = :visitId
            AND    TaskType = 'PlanogramCheck'
            ORDER BY CreatedDate DESC
            LIMIT  1
        ];

        AssessmentTask task;
        if (!tasks.isEmpty()) {
            task = tasks[0];
        } else {
            // Create one if none exists
            task = new AssessmentTask(
                Name           = 'Shelf Audit — AI Analysis',
                ParentId       = visitId,
                TaskType       = 'PlanogramCheck',
                Status         = 'Completed',
                SequenceNumber = 99
            );
        }

        task.ComplianceScore__c   = audit.complianceScore;
        task.ShelfSharePct__c     = audit.shelfSharePct;
        task.MissingSkus__c       = String.join(audit.missingSkus, ', ');
        task.CompetitorData__c    = JSON.serialize(audit.competitorProducts);
        task.AuditImageId__c      = cvId;
        task.AuditStatus__c       = classifyStatus(audit.complianceScore);

        upsert task;
    }

    private static String buildRecommendations(AuditResult audit) {
        List<String> recs = new List<String>();
        Integer idx = 1;

        // Violations → direct corrections
        for (String v : audit.violations) {
            recs.add(idx++ + '. ' + v);
        }

        // Missing hero SKUs
        for (String sku : audit.missingSkus) {
            if (sku.contains('ABC-PS-001') || sku.contains('ABC-NK-001') || sku.contains('ABC-SW-001')) {
                recs.add(idx++ + '. URGENT: Restock hero SKU ' + sku + ' at eye-level (Level 3).');
            } else {
                recs.add(idx++ + '. Restock ' + sku + ' — check back-room inventory first.');
            }
        }

        // Competitor intrusions
        for (Map<String, Object> comp : audit.competitorProducts) {
            String brand    = String.valueOf(comp.get('brand'));
            String product  = String.valueOf(comp.get('product'));
            Object facings  = comp.get('estimatedFacings');
            recs.add(idx++ + '. Remove ' + brand + ' "' + product
                + '" (' + facings + ' facings) from ABC Foods planogram zone.');
        }

        // Low shelf share
        if (audit.shelfSharePct < 35) {
            recs.add(idx++ + '. Shelf share critically low (' + audit.shelfSharePct
                + '%). Negotiate 2 additional facings with store manager.');
        }

        return recs.isEmpty()
            ? 'Shelf fully compliant. No corrective actions required.'
            : String.join(recs, '\n');
    }

    private static String buildWhatsAppReport(String storeName, AuditResult audit, String recs) {
        String statusIcon = audit.complianceScore >= 95 ? '✅'
                          : audit.complianceScore >= 80 ? '⚠️'
                          : '🚨';
        String top3 = '';
        List<String> lines = recs.split('\n');
        for (Integer i = 0; i < Math.min(3, lines.size()); i++) {
            top3 += '\n  ' + lines[i];
        }
        return statusIcon + ' *' + (storeName != null ? storeName : 'Store') + ' Shelf Audit*\n'
             + 'Compliance: ' + audit.complianceScore + '%\n'
             + 'Shelf Share: ' + audit.shelfSharePct + '% (target 40%)\n'
             + 'Missing SKUs: ' + audit.missingSkus.size() + '\n'
             + 'Competitors detected: ' + audit.competitorProducts.size() + '\n'
             + '*Actions:*' + top3;
    }

    private static String classifyStatus(Double score) {
        if (score == null)  return 'Pending Analysis';
        if (score >= 95)    return 'Compliant';
        if (score >= 80)    return 'Needs Attention';
        return 'Critical';
    }

    private static Double toDouble(Object o) {
        if (o == null) return 0.0;
        return Double.valueOf(String.valueOf(o));
    }

    // ─── Inner Classes ───────────────────────────────────────────────────────

    private class AuditResult {
        Double complianceScore;
        Double shelfSharePct;
        List<String> missingSkus;
        List<String> heroSkuPresent;
        List<String> violations;
        List<Map<String, Object>> competitorProducts;
    }

    // ─── Invocable I/O ───────────────────────────────────────────────────────

    public class Request {
        @InvocableVariable(label='Visit Id' description='CG Cloud Visit record ID' required=false)
        public String visitId;

        @InvocableVariable(label='Content Version Id' description='ContentVersionId of the shelf photo (if already resolved)' required=false)
        public String contentVersionId;

        @InvocableVariable(label='Store Name' description='Retail store name for report context' required=false)
        public String storeName;
    }

    public class Result {
        @InvocableVariable(label='Success')
        public Boolean success;

        @InvocableVariable(label='Compliance Score (0-100)')
        public Double complianceScore;

        @InvocableVariable(label='Shelf Share %')
        public Double shelfSharePct;

        @InvocableVariable(label='Missing SKUs (comma-separated)')
        public String missingSkus;

        @InvocableVariable(label='Competitor Data JSON')
        public String competitorDataJson;

        @InvocableVariable(label='Merchandising Recommendations')
        public String merchandisingRecommendations;

        @InvocableVariable(label='Audit Status (Compliant / Needs Attention / Critical)')
        public String auditStatusLabel;

        @InvocableVariable(label='WhatsApp Report Text')
        public String whatsAppReport;

        @InvocableVariable(label='Content Version Id Used')
        public String contentVersionId;

        @InvocableVariable(label='Error Message')
        public String errorMessage;
    }
}