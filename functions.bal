import ballerina/ai;

# sum description
# + return - provides the sum of two numbers
isolated function sum(int first, int second) returns int {
    return first + second;
}

isolated function div(int first, int second) returns int {
    return first / second;
}

isolated function policy(string query) returns string|error {
    do {
        ai:QueryMatch[]
            'match = check policyKb.retrieve(query);
        ai:ChatUserMessage userMsg = ai:augmentUserQuery('match, query);
        string response = check aiWso2modelprovider->generate(check userMsg.content.ensureType());
        return response;
    } on fail error err {
        // handle error
        return error("unhandled error", err);
    }
}
