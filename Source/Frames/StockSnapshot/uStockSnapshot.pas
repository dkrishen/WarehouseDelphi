unit uStockSnapshot;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, System.DateUtils, FMX.Types, FMX.Controls, FMX.Forms, uServiceInterfaces,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Grid.Style, FMX.ScrollBox,
  FMX.Grid, FMX.DateTimeCtrls, FMX.Dialogs,
  uBaseFrame, uStockSnapshotItem;

type
  TfStockSnapshot = class(TBaseFrame)
    pHeader: TPanel;
    bBack: TButton;
    lTitle: TLabel;
    pFilters: TPanel;
    lDate: TLabel;
    deDate: TDateEdit;
    lTime: TLabel;
    teTime: TTimeEdit;
    bApply: TButton;
    cbGroupByGoods: TCheckBox;
    gSnapshot: TGrid;
    colGood: TStringColumn;
    colWarehouse: TStringColumn;
    colPlace: TStringColumn;
    colAmount: TIntegerColumn;
    colUnitCost: TCurrencyColumn;
    colTotalCost: TCurrencyColumn;
    procedure bBackClick(Sender: TObject);
    procedure bApplyClick(Sender: TObject);
    procedure cbGroupByGoodsChange(Sender: TObject);
    procedure gSnapshotGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gSnapshotResize(Sender: TObject);
  private
    FItems: TArray<TStockSnapshotItem>;
    function GetSelectedDateTime: TDateTime;
    procedure TryApplyInitialDateTime(const ADateTimeStr: string);
    procedure RefreshGrid;
  public
    procedure OnEnter(const AParams: TValue); override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uStockMovementsService;

function TfStockSnapshot.GetSelectedDateTime: TDateTime;
begin
  Result := DateOf(deDate.Date) + TimeOf(teTime.Time);
end;

procedure TfStockSnapshot.TryApplyInitialDateTime(const ADateTimeStr: string);
var
  FS: TFormatSettings;
  ParsedDT: TDateTime;
  CleanStr: string;
begin
  deDate.Date := Date;
  teTime.Time := Time;

  if ADateTimeStr.Trim.IsEmpty then
    Exit;

  CleanStr := Copy(ADateTimeStr.Trim, 1, 19);
  FS := TFormatSettings.Create;
  FS.DateSeparator := '-';
  FS.TimeSeparator := ':';
  FS.ShortDateFormat := 'yyyy-mm-dd';
  FS.LongTimeFormat := 'hh:nn:ss';

  if TryStrToDateTime(CleanStr, ParsedDT, FS) then
  begin
    deDate.Date := DateOf(ParsedDT);
    teTime.Time := TimeOf(ParsedDT);
  end;
end;

procedure TfStockSnapshot.RefreshGrid;
var
  LGroupByGoods: Boolean;
  LTargetDT: TDateTime;
  LStockMovementsService: IStockMovementsService;
begin
  LGroupByGoods := cbGroupByGoods.IsChecked;
  colWarehouse.Visible := not LGroupByGoods;
  colPlace.Visible := not LGroupByGoods;

  LTargetDT := GetSelectedDateTime;
  LStockMovementsService := FServices.StockMovements;

  RunAsync<TArray<TStockSnapshotItem>>(
    function: TArray<TStockSnapshotItem>
    begin
      Result := LStockMovementsService.GetStockSnapshotAt(LTargetDT, LGroupByGoods);
    end,

    procedure(AItems: TArray<TStockSnapshotItem>)
    begin
      FItems := AItems;

      gSnapshot.BeginUpdate;
      try
        gSnapshot.RowCount := 0;
        gSnapshot.RowCount := Length(FItems);
      finally
        gSnapshot.EndUpdate;
      end;
      gSnapshotResize(nil);
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;


procedure TfStockSnapshot.OnEnter(const AParams: TValue);
var
  InitialStr: string;
begin
  InitialStr := '';
  if not AParams.IsEmpty then
    InitialStr := AParams.AsString;

  TryApplyInitialDateTime(InitialStr);
  cbGroupByGoods.IsChecked := False;
  RefreshGrid;
end;

procedure TfStockSnapshot.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfStockSnapshot.bApplyClick(Sender: TObject);
begin
  RefreshGrid;
end;

procedure TfStockSnapshot.cbGroupByGoodsChange(Sender: TObject);
begin
  RefreshGrid;
end;

procedure TfStockSnapshot.gSnapshotGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FItems)) then
    Exit;

  case ACol of
    0: Value := FItems[ARow].GoodName;
    1: Value := FItems[ARow].WarehouseName;
    2: Value := FItems[ARow].PlaceName;
    3: Value := FItems[ARow].Amount;
    4: Value := FItems[ARow].UnitCost;
    5: Value := FItems[ARow].TotalCost;
  end;
end;

procedure TfStockSnapshot.gSnapshotResize(Sender: TObject);
const
  BorderReserve = 10;
var
  ScrollWidth, FixedWidth, AvailableWidth: Single;
begin
  if not (Assigned(gSnapshot) and Assigned(colGood) and Assigned(colWarehouse) and
          Assigned(colPlace) and Assigned(colAmount) and
          Assigned(colUnitCost) and Assigned(colTotalCost)) then
    Exit;

  if Assigned(gSnapshot.VScrollBar) and gSnapshot.VScrollBar.Visible then
    ScrollWidth := gSnapshot.VScrollBar.Width
  else
    ScrollWidth := 0;

  FixedWidth := colAmount.Width + colUnitCost.Width + colTotalCost.Width;
  AvailableWidth := gSnapshot.Width - FixedWidth - ScrollWidth - BorderReserve;

  if colWarehouse.Visible and colPlace.Visible then
  begin
    if AvailableWidth > 240 then
    begin
      colGood.Width := AvailableWidth * 0.40;
      colWarehouse.Width := AvailableWidth * 0.30;
      colPlace.Width := AvailableWidth * 0.30;
    end
    else
    begin
      colGood.Width := 100;
      colWarehouse.Width := 80;
      colPlace.Width := 80;
    end;
  end
  else
  begin
    if AvailableWidth > 120 then
      colGood.Width := AvailableWidth
    else
      colGood.Width := 120;
  end;
end;

end.

