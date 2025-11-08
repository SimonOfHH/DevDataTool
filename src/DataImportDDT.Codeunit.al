codeunit 80106 "Data Import DDT"
{
    var
        Iteration: Integer;

    procedure JsonSourceToBuffer(JsonObjects: List of [JsonObject]; var DataBuffer: Record "Data Table DDT")
    var
        JsonObject, RecordAsObject : JsonObject;
        JsonKeys: List of [Text];
        JsonKey: Text;
    begin
        OnProcessEvent('Importing JSON data to buffer.');
        foreach JsonObject in JsonObjects do begin
            JsonKeys := JsonObject.Keys();
            foreach JsonKey in JsonKeys do begin
                // Process each record
                RecordAsObject := JsonObject.GetObject(JsonKey);
                JsonObjectToTempRecord(DataBuffer, JsonKey, RecordAsObject);
            end;
        end;
    end;

    procedure ProcessBuffer(var DataBuffer: Record "Data Table DDT")
    var
        ProcessedRecords: Integer;
        Done: Boolean;
    begin
        OnProcessEvent('Applying data to tables.');
        Done := false;
        ProcessedRecords := 0;
        Iteration := 0;
        if not DataBuffer.FindSet() then
            exit;
        while not Done do begin
            Iteration += 1;
            OnProcessIteration(Iteration, DataBuffer.GetTotalRecordsCount(), DataBuffer.GetProcessedRecordsCount());
            ProcessIteration(DataBuffer);
            if DataBuffer.GetProcessedRecordsCount() = DataBuffer.GetTotalRecordsCount() then
                Done := true;
            if (Iteration > 1) and (ProcessedRecords = DataBuffer.GetProcessedRecordsCount()) then
                Done := true; // no progress in this iteration, exit to avoid infinite loop
            ProcessedRecords := DataBuffer.GetProcessedRecordsCount();
        end;
    end;

    procedure ProcessIteration(var DataBuffer: Record "Data Table DDT")
    var
        ProcessRecord: Codeunit "Process Record DDT";
    begin
        DataBuffer.SetRange(Processed, false);
        if not DataBuffer.FindSet() then
            exit;
        DataBuffer.SetRange(Processed); // clear filter to avoid issues in the loop
        repeat
            if DataBuffer.Processed then
                continue;
            OnProcessBufferRecord(DataBuffer);
            if ProcessRecord.Run(DataBuffer) then begin
                DataBuffer.Processed := true;
                DataBuffer.Modify();
            end;
        until DataBuffer.Next() = 0;
    end;

    local procedure JsonObjectToTempRecord(var DataBuffer: Record "Data Table DDT"; JsonKey: Text; RecordAsObject: JsonObject)
    var
        TempRecordId: RecordId;
        Outstream: OutStream;
    begin
        Evaluate(TempRecordId, JsonKey);
        DataBuffer.Init();
        DataBuffer.Validate(RecordId, TempRecordId);
        DataBuffer.Insert();

        DataBuffer.Content.CreateOutStream(Outstream);
        RecordAsObject.WriteTo(Outstream);
        DataBuffer.Modify();
    end;

    procedure GetIterations(): Integer
    begin
        exit(Iteration);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnProcessEvent(EventText: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnProcessIteration(Iteration: Integer; TotalCount: Integer; ProcessedCount: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnProcessBufferRecord(var CurrDataBuffer: Record "Data Table DDT")
    begin
    end;
}