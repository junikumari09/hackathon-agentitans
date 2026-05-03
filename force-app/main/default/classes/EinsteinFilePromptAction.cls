/**
 * EinsteinFilePromptAction
 *
 * Invocable Apex action called by the "Get File and Call Prompt" Flow.
 * Receives a ContentVersionId (resolved by the Flow via ContentDocumentLink)
 * and a Prompt Template API name, then calls ConnectApi.EinsteinLLM to
 * generate a response using the file as grounding context.
 */
public with sharing class EinsteinFilePromptAction {

    @InvocableMethod(
        label       = 'Call Einstein Prompt with File'
        description = 'Passes a ContentVersion file to an Einstein Prompt Template and returns the AI-generated response.'
        category    = 'Einstein AI'
    )
    public static List<Result> execute(List<Request> requests) {
        List<Result> results = new List<Result>();

        for (Request req : requests) {
            Result res = new Result();
            try {
                // Build prompt template input
                ConnectApi.EinsteinPromptTemplateGenerationsInput ptInput =
                    new ConnectApi.EinsteinPromptTemplateGenerationsInput();
                ptInput.isPreview = false;

                Map<String, ConnectApi.WrappedValue> inputParams = new Map<String, ConnectApi.WrappedValue>();

                // File grounding — pass the ContentVersionId under the template's
                // file input variable (Input:File). Rename the key to match your
                // Prompt Template input variable name if different.
                ConnectApi.WrappedValue fileVal = new ConnectApi.WrappedValue();
                fileVal.value = new Map<String, Object>{ 'id' => req.contentVersionId };
                inputParams.put('Input:File', fileVal);

                // Optional: pass the source record ID so the template can
                // reference record fields via merge fields (Input:RecordId).
                if (String.isNotBlank(req.recordId)) {
                    ConnectApi.WrappedValue recordVal = new ConnectApi.WrappedValue();
                    recordVal.value = new Map<String, Object>{ 'id' => req.recordId };
                    inputParams.put('Input:RecordId', recordVal);
                }

                ptInput.inputParams = inputParams;

                ConnectApi.EinsteinLlmAdditionalConfigInput cfg =
                    new ConnectApi.EinsteinLlmAdditionalConfigInput();
                cfg.applicationName = 'PromptTemplateGenerationsInvocable';
                ptInput.additionalConfig = cfg;

                // Invoke the Einstein Prompt Template
                ConnectApi.EinsteinPromptTemplateGenerationsRepresentation response =
                    ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                        req.promptTemplateName,
                        ptInput
                    );

                res.success      = true;
                res.aiResponse   = response.generations[0].text;

            } catch (Exception e) {
                res.success      = false;
                res.errorMessage = e.getTypeName() + ': ' + e.getMessage();
            }
            results.add(res);
        }

        return results;
    }

    // ─── Input ───────────────────────────────────────────────────────────────

    public class Request {
        @InvocableVariable(
            label       = 'Content Version Id'
            description = 'Id of the ContentVersion record (latest file version) resolved by the Flow'
            required    = true
        )
        public String contentVersionId;

        @InvocableVariable(
            label       = 'Prompt Template API Name'
            description = 'Developer name of the Einstein Prompt Template to invoke (e.g. Shelf_Audit_Analysis)'
            required    = true
        )
        public String promptTemplateName;

        @InvocableVariable(
            label       = 'Record Id'
            description = 'Source record ID — passed as Input:RecordId to the template for merge-field resolution'
            required    = false
        )
        public String recordId;
    }

    // ─── Output ──────────────────────────────────────────────────────────────

    public class Result {
        @InvocableVariable(label = 'Success')
        public Boolean success;

        @InvocableVariable(label = 'AI Response Text')
        public String aiResponse;

        @InvocableVariable(label = 'Error Message')
        public String errorMessage;
    }
}