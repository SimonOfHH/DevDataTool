codeunit 80105 "Data Export DDT"
{
    var
        DataExportHelper: Codeunit "Data Export Helper DDT";
        CustomTypeHelper: Codeunit "Custom Type Helper DDT";

    procedure ExportTablesToBuffer(IdRangeFilter: Text; var DataBuffer: Record "Data Table DDT")
    var
        AllObj: Record AllObj;
    begin
        DataBuffer.Reset();
        DataBuffer.DeleteAll();
        OnProcessEvent('Preparing buffer.');
        if IdRangeFilter <> '' then
            AllObj.SetFilter("Object ID", IdRangeFilter);
        AllObj.SetRange("Object Type", AllObj."Object Type"::TableData);
        if AllObj.FindSet() then
            repeat
                if AllObj."Object ID" >= 2000000000 then
                    continue; // skip system tables
                if ExportTableToBuffer(AllObj."Object ID", DataBuffer) then
                    ;
            until AllObj.Next() = 0;
    end;

    procedure ExportBufferToJsonObject(var DataBuffer: Record "Data Table DDT"; MaxChunkSize: Integer): List of [JsonObject]
    var
        Output: List of [JsonObject];
        JsonRecord, CurrOutput, EmptyObject : JsonObject;
        Instream: InStream;
        Counter, CurrOutputIdx : Integer;
    begin
        OnProcessEvent('Exporting buffer to JSON.');
        if not DataBuffer.FindSet() then
            exit;

        repeat
            Counter += 1;
            DataBuffer.CalcFields(Content);
            DataBuffer.Content.CreateInStream(Instream);
            Instream.ResetPosition();
            JsonRecord.ReadFrom(Instream);
            // there might be the case of a combined primary key with a timestamp in it; the recordid does not include
            // miliseconds, so we might get an error, because a record with the same recordid is already in the JsonObject
            // we don't care about the missing record then, but just skip it
            if TryAddToJson(CurrOutput, DataBuffer.RecordId, JsonRecord) then
                ;
            if (Counter mod 1000) = 0 then
                if ShouldCreateChunk(CurrOutput, MaxChunkSize) then begin
                    OnProcessEvent('Exporting buffer to JSON (chunked).');
                    Output.Add(CurrOutput);
                    CurrOutputIdx += 1;
                    CurrOutput := EmptyObject.Clone().AsObject();
                end;
        until DataBuffer.Next() = 0;
        if (CurrOutputIdx = 0) or ShouldCreateChunk(CurrOutput, 3) then // add last chunk if not added yet, 3 is an arbitrary small size
            Output.Add(CurrOutput);
        exit(Output);
    end;

    local procedure ShouldCreateChunk(Output: JsonObject; MaxChunkSize: Integer): Boolean
    var
        JsonAsText: Text;
    begin
        if MaxChunkSize <= 0 then
            exit(false);
        Output.WriteTo(JsonAsText);
        if StrLen(JsonAsText) > MaxChunkSize then
            exit(true);
        exit(false);
    end;

    [TryFunction]
    local procedure TryAddToJson(var Output: JsonObject; RecId: RecordId; RecAsJson: JsonObject)
    begin
        Output.Add(Format(RecId), RecAsJson);
    end;

    procedure DownloadJsonObject(JsonObjects: List of [JsonObject])
    var
        TempBlob, TempBlobZip : Codeunit "Temp Blob";
        DataCompression: Codeunit "Data Compression";
        OutStream, OutStreamZip : OutStream;
        Instream, InstreamZip : InStream;
        JsonObject: JsonObject;
        NoOfChunks: Integer;
        BaseFilename, ToFilename : Text;
        FilenameLbl: Label 'ExportedData_%1_%2_%3', Comment = 'Filename for exported data with company name (%1) and timestamp (%2) and chunk number (%3)';
    begin
        OnProcessEvent('Downloading JSON file.');
        DataCompression.CreateZipArchive();
        BaseFilename := StrSubstNo(FilenameLbl, CompanyName(), Format(CurrentDateTime(), 0, 9), '');
        foreach JsonObject in JsonObjects do begin
            NoOfChunks += 1;
            OutStream := TempBlob.CreateOutStream();
            JsonObject.WriteTo(OutStream);
            Instream := TempBlob.CreateInStream();
            ToFilename := BaseFilename + Format(NoOfChunks) + '.json';
            DataCompression.AddEntry(Instream, ToFilename);
        end;
        OutStreamZip := TempBlobZip.CreateOutStream();
        DataCompression.SaveZipArchive(OutStreamZip);
        InstreamZip := TempBlobZip.CreateInStream();
        ToFilename := BaseFilename + 'Base.zip';
        DownloadFromStream(InstreamZip, '', '', '', ToFilename);
    end;

    [TryFunction] // some tables, like 5340, can't be read (so called "CRM" tables); these throw an error on RecRef.Open
    local procedure ExportTableToBuffer(TableID: Integer; var DataBuffer: Record "Data Table DDT")
    var
        RecRef: RecordRef;
        Fields: List of [Integer];
        OutStream: OutStream;
        RecAsJson: JsonObject;
    begin
        RecRef.Open(TableID);
        if not RecRef.WritePermission then
            exit; // we don't need to export tables without we can't write to
        if not RecRef.FindSet() then
            exit;
        OnProcessExportTable(RecRef.Number, RecRef.Name());
        Fields := DataExportHelper.GetFieldsForTable(TableID);
        repeat
            RecAsJson := RecordToJson(RecRef, Fields);
            DataBuffer.Init();
            DataBuffer.RecordId := RecRef.RecordId();
            DataBuffer.Insert();
            DataBuffer.Content.CreateOutStream(OutStream);
            RecAsJson.WriteTo(OutStream);
            DataBuffer.Modify();
        until RecRef.Next() = 0;
    end;

    local procedure RecordToJson(RecRef: RecordRef; Fields: List of [Integer]) RecAsJson: JsonObject
    var
        FldRef: FieldRef;
        CurrFld: Integer;
    begin
        RecAsJson.Add('TableId', RecRef.Number);
        foreach CurrFld in Fields do begin
            FldRef := RecRef.Field(CurrFld);
            if SkipField(FldRef) then
                continue;
            DataExportHelper.AddToJson(RecAsJson, FldRef);
        end;
    end;

    local procedure SkipField(FldRef: FieldRef): Boolean
    begin
        if FldRef.Class <> FldRef.Class::Normal then
            exit(true);
        if CustomTypeHelper.ValueIsEmpty(FldRef.Value()) then
            exit(true);
        exit(false);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnProcessEvent(EventText: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnProcessExportTable(TableID: Integer; TableName: Text)
    begin
    end;
}