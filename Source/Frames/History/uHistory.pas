unit uHistory;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.ListBox, FMX.Dialogs, uServiceInterfaces,
  uBaseFrame, uStockMovementItem, uStockConstants;

type
  TfHistory = class(TBaseFrame)
    pHeader: TPanel;
    bBack: TButton;
    lTitle: TLabel;
    cbOperationFilter: TComboBox;
    gHistory: TGrid;
    colDate: TStringColumn;
    colType: TStringColumn;
    colGood: TStringColumn;
    colBatch: TStringColumn;
    colWarehouse: TStringColumn;
    colPlace: TStringColumn;
    colDelta: TStringColumn;
    colNote: TStringColumn;
    bSnapshot: TButton;
    procedure bBackClick(Sender: TObject);
    procedure cbOperationFilterChange(Sender: TObject);
    procedure gHistoryGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gHistoryResize(Sender: TObject);
    procedure bSnapshotClick(Sender: TObject);
  private
    FItems: TArray<TStockMovementItem>;
    procedure InitFilter;
    function GetSelectedOperationFilter: string;
    procedure RefreshGrid;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uStockMovementsService, uStockSnapshot;

procedure TfHistory.InitFilter;
begin
  if cbOperationFilter.Count = 0 then
  begin
    cbOperationFilter.BeginUpdate;
    try
      cbOperationFilter.Items.Add('All Operations');
      cbOperationFilter.Items.Add(OP_TYPE_DELIVERY);
      cbOperationFilter.Items.Add(OP_TYPE_MOVEMENT);
      cbOperationFilter.Items.Add(OP_TYPE_DISPATCH);
      cbOperationFilter.ItemIndex := 0;
    finally
      cbOperationFilter.EndUpdate;
    end;
  end;
end;

function TfHistory.GetSelectedOperationFilter: string;
begin
  case cbOperationFilter.ItemIndex of
    1: Result := OP_TYPE_DELIVERY;
    2: Result := OP_TYPE_MOVEMENT;
    3: Result := OP_TYPE_DISPATCH;
  else
    Result := '';
  end;
end;

procedure TfHistory.RefreshGrid;
var
  LFilter: string;
  LStockMovementsService: IStockMovementsService;
begin
  LFilter := GetSelectedOperationFilter;
  LStockMovementsService := FServices.StockMovements;

  RunAsync<TArray<TStockMovementItem>>(
    function: TArray<TStockMovementItem>
    begin
      Result := LStockMovementsService.GetHistory(LFilter);
    end,

    procedure(AItems: TArray<TStockMovementItem>)
    begin
      FItems := AItems;

      gHistory.BeginUpdate;
      try
        gHistory.RowCount := 0;
        gHistory.RowCount := Length(FItems);
      finally
        gHistory.EndUpdate;
      end;
      gHistoryResize(nil);
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;


procedure TfHistory.OnEnter(const AParams: TValue);
begin
  InitFilter;
  RefreshGrid;
end;

procedure TfHistory.OnResume;
begin
  RefreshGrid;
end;

procedure TfHistory.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfHistory.bSnapshotClick(Sender: TObject);
var
  SelectedDateStr: string;
begin
  SelectedDateStr := '';
  if (gHistory.Row >= 0) and (gHistory.Row < Length(FItems)) then
    SelectedDateStr := FItems[gHistory.Row].CreatedAt;

  Nav.Push(TfStockSnapshot, SelectedDateStr);
end;


procedure TfHistory.cbOperationFilterChange(Sender: TObject);
begin
  RefreshGrid;
end;

procedure TfHistory.gHistoryGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FItems)) then
    Exit;

  case ACol of
    0: Value := FItems[ARow].CreatedAt;
    1: Value := FItems[ARow].OperationType;
    2: Value := FItems[ARow].GoodName;
    3: Value := FItems[ARow].BatchNumber;
    4: Value := FItems[ARow].WarehouseName;
    5: Value := FItems[ARow].PlaceName;
    6: Value := FItems[ARow].FormattedDelta;
    7: Value := FItems[ARow].Note;
  end;
end;

procedure TfHistory.gHistoryResize(Sender: TObject);
const
  BorderReserve = 12;
var
  ScrollWidth, FixedWidth, AvailableWidth: Single;
begin
  if Assigned(gHistory.VScrollBar) and gHistory.VScrollBar.Visible then
    ScrollWidth := gHistory.VScrollBar.Width
  else
    ScrollWidth := 0;

  FixedWidth := colDate.Width + colType.Width + colBatch.Width + colDelta.Width;
  AvailableWidth := gHistory.Width - FixedWidth - ScrollWidth - BorderReserve;

  if AvailableWidth > 240 then
  begin
    colGood.Width := AvailableWidth * 0.30;
    colWarehouse.Width := AvailableWidth * 0.25;
    colPlace.Width := AvailableWidth * 0.25;
    colNote.Width := AvailableWidth * 0.20;
  end
  else
  begin
    colGood.Width := 80;
    colWarehouse.Width := 80;
    colPlace.Width := 50;
    colNote.Width := 100;
  end;
end;

end.

