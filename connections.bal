import ballerina/ai;
import ballerinax/ai.devant;
import ballerinax/googleapis.drive;

final drive:Client driveClient = check new ({
    auth: {
        refreshUrl: refreshUrl,
        refreshToken: refreshToken,
        clientId: clientId,
        clientSecret: clientSecret
    }
});

final devant:Chunker chunker = check new devant:Chunker(devantServiceUrl, devantAccessToken);
final ai:InMemoryVectorStore vectorStore = check new ();
final ai:Wso2EmbeddingProvider embeddingModel = check ai:getDefaultEmbeddingProvider();
final ai:VectorKnowledgeBase policyKb = new (vectorStore, embeddingModel, chunker);
final ai:Wso2ModelProvider aiWso2modelprovider = check ai:getDefaultModelProvider();
