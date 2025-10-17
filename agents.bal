import ballerina/ai;

final ai:Agent aiAgent = check new (
    systemPrompt = {role: "Math tutor", instructions: string `Answer the questions using the provided tool`},
    model = aiWso2modelprovider, tools = [sumTool, divTool, policyTool]
);

# Provides sum of two integers.
@ai:AgentTool
@display {label: "", iconPath: ""}
isolated function sumTool(int first, int second) returns int {
    int result = sum(first, second);
    return result;
}

# Devides first number by the second number
@ai:AgentTool
@display {label: "", iconPath: ""}
isolated function divTool(int first, int second) returns int|error {
    int result = div(first, second);
    return result;
}

# Answers policy related questions
@ai:AgentTool
@display {label: "", iconPath: ""}
isolated function policyTool(string query) returns string|error {
    return policy(query);
}
