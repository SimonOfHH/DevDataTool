codeunit 80104 "Custom Type Helper DDT"
{
    procedure FileAsJsonObject(Files: List of [FileUpload]): List of [JsonObject]
    var
        DataCompression: Codeunit "Data Compression";
        TempBlobZip: Codeunit "Temp Blob";
        JsonObjects: List of [JsonObject];
        JsonObject, EmptyJsonObject : JsonObject;
        EntryList: List of [Text];
        ListEntry: Text;
        FirstFile: FileUpload;
        ZipOutstream: OutStream;
        ZipInstream, FileInstream : InStream;
    begin
        FirstFile := Files.Get(1);
        if FirstFile.FileName.EndsWith('.zip') then begin
            ZipOutstream := TempBlobZip.CreateOutStream();
            FirstFile.CreateInStream(ZipInstream);
            DataCompression.OpenZipArchive(ZipInstream, false);
            DataCompression.GetEntryList(EntryList);
            foreach ListEntry in EntryList do begin
                DataCompression.ExtractEntry(ListEntry, ZipOutstream);
                FileInstream := TempBlobZip.CreateInStream();
                JsonObject.ReadFrom(FileInstream);
                JsonObjects.Add(JsonObject);
                JsonObject := EmptyJsonObject.Clone().AsObject();
            end;
        end else begin
            FirstFile.CreateInStream(FileInstream);
            JsonObject.ReadFrom(FileInstream);
            JsonObjects.Add(JsonObject);
        end;
        exit(JsonObjects);
    end;

    procedure AssignFldvalue(var RecRef: RecordRef; FldId: Integer; JsonValue: JsonValue)
    var
        TempDateFormula: DateFormula;
        TempRecordId: RecordId;
        TempDateTime: DateTime;
        TempGuid: Guid;
    begin
        case RecRef.Field(FldId).Type of
            RecRef.Field(FldId).Type::Integer:
                RecRef.Field(FldId).Value := JsonValue.AsInteger();
            RecRef.Field(FldId).Type::Text:
                RecRef.Field(FldId).Value := JsonValue.AsText();
            RecRef.Field(FldId).Type::Boolean:
                begin
                    if JsonValue.AsText().ToLower() in ['true', 'yes', 'ja'] then
                        RecRef.Field(FldId).Value := true;
                    if JsonValue.AsText().ToLower() in ['false', 'no', 'nein'] then
                        RecRef.Field(FldId).Value := false
                end;
            RecRef.Field(FldId).Type::Decimal:
                RecRef.Field(FldId).Value := JsonValue.AsDecimal();
            RecRef.Field(FldId).Type::BigInteger:
                RecRef.Field(FldId).Value := JsonValue.AsBigInteger();
            RecRef.Field(FldId).Type::Code:
                RecRef.Field(FldId).Value := JsonValue.AsText();
            RecRef.Field(FldId).Type::Date:
                RecRef.Field(FldId).Value := JsonValue.AsDate();
            RecRef.Field(FldId).Type::DateFormula:
                if Evaluate(TempDateFormula, JsonValue.AsText()) then
                    RecRef.Field(FldId).Value := TempDateFormula;
            RecRef.Field(FldId).Type::DateTime:
                if Evaluate(TempDateTime, JsonValue.AsText()) then
                    RecRef.Field(FldId).Value := TempDateTime;
            RecRef.Field(FldId).Type::Duration:
                RecRef.Field(FldId).Value := JsonValue.AsDuration();
            RecRef.Field(FldId).Type::Guid:
                if Evaluate(TempGuid, JsonValue.AsText()) then
                    RecRef.Field(FldId).Value := TempGuid;
            RecRef.Field(FldId).Type::Option:
                RecRef.Field(FldId).Value := JsonValue.AsInteger();
            RecRef.Field(FldId).Type::RecordId:
                if Evaluate(TempRecordId, JsonValue.AsText()) then
                    RecRef.Field(FldId).Value := TempRecordId;
            RecRef.Field(FldId).Type::Time:
                RecRef.Field(FldId).Value := JsonValue.AsTime();
            else
        // other types are not supported yet
        // Shall we raise an error here?
        end;
    end;

    procedure ValueIsEmpty(ValueAsVariant: Variant): Boolean
    var
        TempDateFormula, EmptyDateFormula : DateFormula;
        TempRecordId, EmptyRecordId : RecordId;
        TempInteger: Integer;
        TempDecimal: Decimal;
        TempBigInt: BigInteger;
        TempText: Text;
        TempDate: Date;
        TempDateTime: DateTime;
        TempTime: Time;
    begin
        if ValueAsVariant.IsInteger() then begin
            TempInteger := ValueAsVariant;
            exit(TempInteger = 0);
        end;
        if ValueAsVariant.IsDecimal() then begin
            TempDecimal := ValueAsVariant;
            exit(TempDecimal = 0);
        end;
        if ValueAsVariant.IsBigInteger() then begin
            TempBigInt := ValueAsVariant;
            exit(TempBigInt = 0);
        end;
        if ValueAsVariant.IsText() or ValueAsVariant.IsCode() then begin
            TempText := ValueAsVariant;
            exit(TempText = '');
        end;
        if ValueAsVariant.IsDate() then begin
            TempDate := ValueAsVariant;
            exit(TempDate = 0D);
        end;
        if ValueAsVariant.IsDateTime() then begin
            TempDateTime := ValueAsVariant;
            exit(TempDateTime = 0DT);
        end;
        if ValueAsVariant.IsTime() then begin
            TempTime := ValueAsVariant;
            exit(TempTime = 0T);
        end;
        if ValueAsVariant.IsDateFormula() then begin
            TempDateFormula := ValueAsVariant;
            exit(TempDateFormula = EmptyDateFormula);
        end;
        if ValueAsVariant.IsOption() then begin
            TempInteger := ValueAsVariant;
            exit(TempInteger = 0);
        end;
        if ValueAsVariant.IsRecordId() then begin
            TempRecordId := ValueAsVariant;
            exit(TempRecordId = EmptyRecordId);
        end;
    end;
}