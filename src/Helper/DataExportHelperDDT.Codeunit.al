codeunit 80101 "Data Export Helper DDT"
{
    procedure AddToJson(var RecAsJson: JsonObject; FldRef: FieldRef)
    var
        TempDateFormula: DateFormula;
        TempRecordId: RecordId;
        TempInteger: Integer;
        TempBool: Boolean;
        TempDecimal: Decimal;
        TempBigInt: BigInteger;
        TempText: Text;
        TempGuid: Guid;
        TempDate: Date;
        TempDateTime: DateTime;
        TempTime: Time;
        TempDuration: Duration;
    begin
        case FldRef.Type of
            FldRef.Type::Integer:
                begin
                    TempInteger := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempInteger);
                end;
            FldRef.Type::Decimal:
                begin
                    TempDecimal := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempDecimal);
                end;
            FldRef.Type::BigInteger:
                begin
                    TempBigInt := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempBigInt);
                end;
            FldRef.Type::Text, FldRef.Type::Code:
                begin
                    TempText := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempText);
                end;
            FldRef.Type::Date:
                begin
                    TempDate := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempDate);
                end;
            FldRef.Type::DateFormula:
                begin
                    TempDateFormula := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), Format(TempDateFormula));
                end;
            FldRef.Type::DateTime:
                begin
                    TempDateTime := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempDateTime);
                end;
            FldRef.Type::Time:
                begin
                    TempTime := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempTime);
                end;
            FldRef.Type::RecordId:
                begin
                    TempRecordId := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), Format(TempRecordId));
                end;
            FldRef.Type::Option:
                begin
                    TempInteger := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempInteger);
                end;
            FldRef.Type::Boolean:
                begin
                    TempBool := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempBool);
                end;
            FldRef.Type::Guid:
                begin
                    TempGuid := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), Format(TempGuid));
                end;
            FldRef.Type::Duration:
                begin
                    TempDuration := FldRef.Value();
                    RecAsJson.Add(FldRef.Number.ToText(), TempDuration);
                end;
            else
                Error('Unhandled field type %1 for field %2 in table %3', FldRef.Type, FldRef.Number, FldRef.Record().Number);
        end;
    end;

    procedure GetFieldsForTable(TableId: Integer) ListFields: List of [Integer]
    var
        Fields: Record Field;
    begin
        Fields.SetRange(TableNo, TableId);
        if Fields.FindSet() then
            repeat
                if Fields.ObsoleteState = Fields.ObsoleteState::Removed then
                    continue;
                if Fields."No." >= 2000000000 then
                    continue; // skip system fields
                if Fields.Class <> Fields.Class::Normal then
                    continue; // skip non-normal fields
                if Fields.Type in [Fields.Type::Blob, Fields.Type::Binary, Fields.Type::Media, Fields.Type::MediaSet, Fields.Type::TableFilter] then
                    continue; // skip large fields
                ListFields.Add(Fields."No.");
            until Fields.Next() = 0;
        exit(ListFields);
    end;
}