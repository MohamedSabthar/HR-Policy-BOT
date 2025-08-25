import ballerina/ai;
import ballerina/http;

listener http:Listener httpDefaultListener = http:getDefaultListener();

service / on httpDefaultListener {
    resource function post query(@http:Payload Request request) returns json|http:InternalServerError|error {
        do {
            ai:QueryMatch[] 'match = check policyKb.retrieve(request.query);
            ai:ChatUserMessage userMsg = ai:augmentUserQuery('match, request.query);
            string response = check aiWso2modelprovider->generate(check userMsg.content.ensureType());
            return response;
        } on fail error err {
            // handle error
            return error("unhandled error", err);
        }
    }
}
