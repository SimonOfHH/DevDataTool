codeunit 80100 "Dev. Data Tool"
{
    var
        DataBuffer: Record "Data Table DDT";
        DataExport: Codeunit "Data Export DDT";
        DataImport: Codeunit "Data Import DDT";
        CustomTypeHelper: Codeunit "Custom Type Helper DDT";
        DialogHandler: Codeunit "Dialog Handler DDT";
        JsonOutputs: List of [JsonObject];

    procedure StartExport(ShowDialog: Boolean; IdRangeFilter: Text; MaxChunkSize: Integer)
    var
    begin
        DialogHandler.OpenDialog(ShowDialog, 'Exporting\#################################################1#\#####################2#');
        DialogHandler.UpdateDialog('Clearing existing data.', '');
        DataBuffer.DeleteAll();

        DataExport.ExportTablesToBuffer(IdRangeFilter, DataBuffer);
        JsonOutputs := DataExport.ExportBufferToJsonObject(DataBuffer, MaxChunkSize);
        DataExport.DownloadJsonObject(JsonOutputs);
        DialogHandler.CloseDialog();
        Message('Data export completed. Exported %1 records.', DataBuffer.GetTotalRecordsCount());
    end;

    procedure StartImport(ShowDialog: Boolean; Files: List of [FileUpload])
        JsonObjects: List of [JsonObject];
    begin
        DialogHandler.OpenDialog(ShowDialog, '#################################################1# \Iteration ####2#\Processed #########3# of ########4#\Processing #\#####################5#');
        DialogHandler.UpdateDialog('Clearing existing data.', '');
        DataBuffer.DeleteAll();

        DialogHandler.UpdateDialog('Importing data from file.', '');
        JsonObjects := CustomTypeHelper.FileAsJsonObject(Files);
        DataImport.JsonSourceToBuffer(JsonObjects, DataBuffer);
        DataImport.ProcessBuffer(DataBuffer);
        DialogHandler.CloseDialog();
        Message('Data import completed. Imported %1 records and processed %2 records.', DataBuffer.GetTotalRecordsCount(), DataBuffer.GetProcessedRecordsCount());
    end;

    procedure DataExportedCount(): Integer
    begin
        exit(DataBuffer.GetTotalRecordsCount());
    end;

    procedure DataImportedCount(): Integer
    begin
        exit(DataBuffer.GetProcessedRecordsCount());
    end;

    procedure GetIterations(): Integer
    begin
        exit(DataImport.GetIterations());
    end;

    procedure GetProcessDuration(): Duration
    begin
        exit(DialogHandler.GetProcessDuration());
    end;

    #region Event Subscribers
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Data Export DDT", OnProcessEvent, '', false, false)]
    local procedure UpdateDataExportDialog_OnProcessEvent(EventText: Text)
    begin
        DialogHandler.UpdateDialog(EventText, '<clear>');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Data Export DDT", OnProcessExportTable, '', false, false)]
    local procedure UpdateDataExportDialog_OnProcessExportTable(TableName: Text; TableID: Integer)
    var
        TableIdNameLbl: Label '(ID: %1) %2', Comment = '%1 = Table ID, %2 = Table Name';
    begin
        DialogHandler.UpdateDialog('', StrSubstNo(TableIdNameLbl, TableID, TableName));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Data Import DDT", OnProcessEvent, '', false, false)]
    local procedure UpdateDataImportDialog_OnProcessEvent(EventText: Text)
    begin
        DialogHandler.UpdateDialog(EventText, '');
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Data Import DDT", OnProcessIteration, '', false, false)]
    local procedure UpdateDataImportDialog_OnProcessIteration(Iteration: Integer; TotalCount: Integer; ProcessedCount: Integer)
    begin
        DialogHandler.UpdateDialog(Iteration, ProcessedCount, TotalCount);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Data Import DDT", OnProcessBufferRecord, '', false, false)]
    local procedure UpdateDataImportDialog_OnProcessBufferRecord(var CurrDataBuffer: Record "Data Table DDT")
    var
        PlaceholderLbl: Label 'ID: %1', Comment = '%1 = Record ID';
    begin
        DialogHandler.UpdateDialog(StrSubstNo(PlaceholderLbl, CurrDataBuffer.RecordId));
    end;
    #endregion
}