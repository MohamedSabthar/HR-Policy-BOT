import ballerina/ai;
import ballerina/io;
import ballerina/log;
import ballerina/time;
import ballerinax/googleapis.drive;

type File record {|
    string id;
    string name;
|};

public function main() returns error? {
    do {
        string policyFolderId = "1dq5Y3scFLAOUUqtjqs_JOb-9kFTv_CLY";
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
            ai:BinaryDocument doc = {content, metadata: {fileName: file.name, modifiedAt: check time:utcFromString(modifiedTime)}};
            io:println("Ingesting document: ", file.name);

            // TOOD: before ingesting data get the chunk from knowledgebase using just with metadata filtering with filename.
            // (without providing a target embedding vector)
            // then; check the metadata modifiedAt time and compare it with current files modifietAt time
            // if there is a difference, delete all the chunks which has the same filename metadata property
            // and ingest the newly updated document, Otherwise skip ingesting the document back again

            check policyKb.ingest(doc);
            io:println("Ingested document: ", file.name);
        }

        io:println("Ingesion DONE");
    } on fail error e {
        log:printError("Error occurred", 'error = e);
        return e;
    }
}
