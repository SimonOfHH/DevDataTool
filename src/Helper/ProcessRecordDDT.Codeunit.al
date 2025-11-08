codeunit 80102 "Process Record DDT"
{
    TableNo = "Data Table DDT";
    trigger OnRun()
    var
        RecRef: RecordRef;
        Instream: InStream;
        JsonRecord: JsonObject;
        JsonTOken: JsonToken;
        JsonValue: JsonValue;
        FldKeys: List of [Text];
        FldKey: Text;
        FldId: Integer;
    begin
        Rec.CalcFields(Content);
        Rec.Content.CreateInStream(Instream);
        JsonRecord.ReadFrom(Instream);

        RecRef.Open(Rec.RecordId.TableNo());
        FldKeys := JsonRecord.Keys();
        foreach FldKey in FldKeys do begin
            if FldKey = 'TableId' then
                continue;
            Evaluate(FldId, FldKey);
            JsonRecord.Get(FldKey, JsonTOken);
            JsonValue := JsonTOken.AsValue();
            CustomTypeHelper.AssignFldvalue(RecRef, FldId, JsonValue);
        end;
        if not RecRef.Insert(false) then
            RecRef.Modify(false);
    end;

    var
        CustomTypeHelper: Codeunit "Custom Type Helper DDT";
}