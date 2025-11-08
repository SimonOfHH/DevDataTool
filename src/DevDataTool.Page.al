page 80100 "Dev. Data Tool"
{
    Caption = 'Development Data Tool';
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(ShowDialog; ShowDialog)
                {
                    ApplicationArea = All;
                    Caption = 'Show Dialog';
                    ToolTip = 'Specifies whether to show a progress dialog during data import/export operations.';
                }
                field(IdRangeFilter; IdRangeFilter)
                {
                    ApplicationArea = All;
                    Caption = 'ID Range Filter';
                    ToolTip = 'Specifies a range of Record IDs to filter the data import/export operations. Use format "1..100" to include IDs from 1 to 100.';
                }
                field(ChunkSize; ChunkSize)
                {
                    ApplicationArea = All;
                    Caption = 'Chunk Size (Bytes)';
                    ToolTip = 'Specifies the maximum size of each data chunk during export operations. Adjust this value based on your system capabilities.';
                }
            }
            group(Statistics)
            {
                Caption = 'Statistics';
                field(TotalRecordsExported; DevDataTool.DataExportedCount())
                {
                    ApplicationArea = All;
                    Caption = 'Total Records Exported';
                    Editable = false;
                    ToolTip = 'Displays the total number of records exported during the last export operation.';
                }
                field(TotalRecordsImported; DevDataTool.DataImportedCount())
                {
                    ApplicationArea = All;
                    Caption = 'Total Records Imported';
                    Editable = false;
                    ToolTip = 'Displays the total number of records imported during the last import operation.';
                }
                field(TotalIterations; DevDataTool.GetIterations())
                {
                    ApplicationArea = All;
                    Caption = 'Total Iterations';
                    Editable = false;
                    ToolTip = 'Displays the total number of iterations taken during the last import operation.';
                }
                field(ProcessDuration; DevDataTool.GetProcessDuration())
                {
                    ApplicationArea = All;
                    Caption = 'Process Duration';
                    Editable = false;
                    ToolTip = 'Displays the duration of the last import/export process.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(StartExport)
            {
                Caption = 'Start Export';
                ApplicationArea = All;
                ToolTip = 'Starts the export process for development data.';
                Image = Export;
                trigger OnAction()
                begin
                    DevDataTool.StartExport(ShowDialog, IdRangeFilter, ChunkSize);
                    CurrPage.Update();
                end;
            }
            fileuploadaction(StartImport)
            {
                Caption = 'Start Import';
                ApplicationArea = All;
                ToolTip = 'Starts the import process for development data.';
                Image = Import;
                trigger OnAction(Files: List of [FileUpload])
                begin
                    if Files.Count > 1 then
                        Error('Please select only one file for import.');
                    DevDataTool.StartImport(ShowDialog, Files);
                    CurrPage.Update();
                end;
            }
        }
        area(Promoted)
        {
            actionref(StartExport_Ref; StartExport) { }
            actionref(StartImport_Ref; StartImport) { }
        }
    }

    var
        DevDataTool: Codeunit "Dev. Data Tool";
        ShowDialog: Boolean;
        IdRangeFilter: Text;
        ChunkSize: Integer;

    trigger OnOpenPage()
    begin
        ShowDialog := true;
        IdRangeFilter := '1..100';
        ChunkSize := 50000000; // 50 MB
    end;
}