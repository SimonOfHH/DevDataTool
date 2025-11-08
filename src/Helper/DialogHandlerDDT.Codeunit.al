codeunit 80107 "Dialog Handler DDT"
{
    SingleInstance = true;

    var
        InfoWin: Dialog;
        DialogOpen: Boolean;
        StartTime, EndTime : DateTime;
        ProcessDuration: Duration;

    procedure OpenDialog(ShowDialog: Boolean; DialogText: Text)
    begin
        StartTime := CurrentDateTime();
        if ShowDialog then begin
            InfoWin.Open(DialogText);
            DialogOpen := true;
        end;
    end;

    procedure UpdateDialog(EventText: Text; TableName: Text)
    begin
        if not DialogOpen then
            exit;
        if EventText <> '' then
            InfoWin.Update(1, EventText);
        if TableName <> '' then begin
            if TableName = '<clear>' then
                TableName := '';
            InfoWin.Update(2, TableName);
        end;
    end;

    procedure UpdateDialog(UpdateVariable2: Integer; UpdateVariable3: Integer; UpdateVariable4: Integer)
    begin
        if not DialogOpen then
            exit;
        InfoWin.Update(2, UpdateVariable2);
        InfoWin.Update(3, UpdateVariable3);
        InfoWin.Update(4, UpdateVariable4);
    end;

    procedure UpdateDialog(UpdateVariable5: Text)
    begin
        if not DialogOpen then
            exit;
        InfoWin.Update(5, UpdateVariable5);
    end;

    procedure CloseDialog()
    begin
        EndTime := CurrentDateTime();
        if DialogOpen then begin
            InfoWin.Close();
            DialogOpen := false;
        end;
    end;

    procedure GetProcessDuration(): Duration
    begin
        if (EndTime = 0DT) or (StartTime = 0DT) then
            exit(ProcessDuration);
        ProcessDuration := EndTime - StartTime;
        exit(ProcessDuration);
    end;
}