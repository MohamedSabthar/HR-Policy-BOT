import ballerina/http;

listener http:Listener httpDefaultListener = http:getDefaultListener();

service / on httpDefaultListener {
    resource function post query(@http:Payload Request request) returns json|http:InternalServerError|error {
        return aiAgent.run(request.query);
    }
}
