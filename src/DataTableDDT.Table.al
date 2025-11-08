table 80100 "Data Table DDT"
{
    DataClassification = CustomerContent;
    TableType = Temporary;

    fields
    {
        field(1; RecordId; RecordId)
        { }
        field(2; Content; Blob) // will hold the rec as JSON
        { }
        field(100; Processed; Boolean)
        { }
    }

    keys
    {
        key(Key1; RecordId)
        {
            Clustered = true;
        }
    }
    procedure GetTotalRecordsCount() MyCount: Integer
    var
        SavedFilterRec: Record "Data Table DDT";
    begin
        SavedFilterRec.CopyFilters(Rec);
        Rec.Reset();
        MyCount := Rec.Count();
        Rec.CopyFilters(SavedFilterRec);
    end;

    procedure GetProcessedRecordsCount() Count: Integer
    var
        SavedFilterRec: Record "Data Table DDT";
    begin
        SavedFilterRec.CopyFilters(Rec);
        Rec.Reset();
        SetRange(Processed, true);
        Count := Rec.Count();
        Rec.SetRange(Processed); // clear filter
        Rec.CopyFilters(SavedFilterRec);
    end;
}