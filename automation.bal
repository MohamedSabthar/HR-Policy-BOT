import ballerina/ai;
import ballerina/io;
import ballerina/log;
import ballerina/time;
import ballerinax/googleapis.drive;
import ballerinax/jaeger as _;

public function main() returns error? {
    do {
        stream<drive:File> filesStream = check driveClient->getAllFiles(filterString = string `'${policyFolderId}' in parents`);
        File[] files = from var file in filesStream
            let string? name = file.name
            let string? id = file.id
            where name is string && id is string
            select {id, name};

        foreach File file in files {
            drive:File fileMeta = check driveClient->getFile(file.id, fields = "modifiedTime, trashed, kind");
            boolean? trashed = fileMeta.trashed;
            string? modifiedTime = fileMeta.modifiedTime;
            string? kind = fileMeta.kind;
            if trashed is true? || modifiedTime is () || kind !is "drive#file" {
                continue;
            }

            drive:FileContent fileContent = check driveClient->getFileContent(file.id);
            byte[] content = fileContent.content;
            time:Utc modifiedAt = check time:utcFromString(modifiedTime);
            io:println(modifiedAt);
            ai:BinaryDocument doc = {content, metadata: {fileName: file.name, modifiedAt}};
            io:println("Ingesting document: ", file.name);

            // ai:MetadataFilters filters = {filters: [{'key: "fileName", value: file.name}]};
            // ai:VectorStoreQuery query = {filters};
            // ai:VectorMatch[] 'matches = check vectorStore.query(query);
            
            // if 'matches.length() > 0 {
            //     ai:VectorMatch first = 'matches[0];
            //     io:println("first", first.chunk.metadata , "second" , modifiedAt);
            //     if first.chunk.metadata?.modifiedAt != modifiedAt {
            //         check policyKb.deleteByFilter(filters);
            //         check policyKb.ingest(doc);
            //     } else {
            //         io:println("Document Already Ingested: ", file.name);
            //         return;
            //     }
            // }

            check policyKb.ingest(doc);
            io:println("Ingested document: ", file.name);
        }
        io:println("Ingesion DONE");
    } on fail error e {
        log:printError("Error occurred", 'error = e);
        return e;
    }
}
