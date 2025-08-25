import ballerina/ai;
import ballerina/io;
import ballerina/lang.regexp;
import ballerina/log;
import ballerinax/googleapis.drive;

type File record {|
    string id;
    string name;
|};

public function main() returns error? {
    do {
        
        stream<drive:File> filesStream = check driveClient->getAllFiles();
        File[] files = from var file in filesStream
            let string? name = file.name
            let string? id = file.id
            where name is string && regexp:find(re `policy`, name) !is () && id is string
            select {id, name};

        foreach File file in files {
            drive:FileContent fileContent = check driveClient->getFileContent(file.id);
            byte[] content = fileContent.content;
            ai:BinaryDocument doc = {content, metadata: {fileName: file.name}};
            io:println("Ingesting document: ", file.name);
            check policyKb.ingest(doc);
            io:println("Ingested document: ", file.name);
        }

        io:println("Ingesion DONE");
    } on fail error e {
        log:printError("Error occurred", 'error = e);
        return e;
    }
}
