unit uMovement;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Forms, FMX.Controls.Presentation,
  FMX.StdCtrls, FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.ListBox,
  FMX.Dialogs, uBaseFrame, uWarehouseItem, uMovementModels, uDeliveryRepository, uMessages, uPlaceAvailabilityDto;

type
  TfMovement = class(TBaseFrame)
    pHeader: TPanel;
    bBack: TButton;
    lTitle: TLabel;
    cbSourceWarehouse: TComboBox;
    pMove: TPanel;
    lSelectedInfo: TLabel;
    lDestWarehouse: TLabel;
    cbDestWarehouse: TComboBox;
    lDestPlace: TLabel;
    cbDestPlace: TComboBox;
    lAmount: TLabel;
    eAmount: TEdit;
    bMove: TButton;
    bCancel: TButton;
    gStock: TGrid;
    colWarehouse: TStringColumn;
    colPlace: TStringColumn;
    colGood: TStringColumn;
    colBatch: TStringColumn;
    colAmount: TIntegerColumn;
    procedure bBackClick(Sender: TObject);
    procedure cbSourceWarehouseChange(Sender: TObject);
    procedure cbDestWarehouseChange(Sender: TObject);
    procedure gStockCellClick(const Column: TColumn; const Row: Integer);
    procedure gStockGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gStockResize(Sender: TObject);
    procedure bMoveClick(Sender: TObject);
    procedure bCancelClick(Sender: TObject);
  private
    FWarehouses: TArray<TWarehouseItem>;
    FStockItems: TArray<TStockAllocationItem>;
    FDestPlaces: TArray<TPlaceAvailabilityDto>;
    FSelectedAllocIndex: Integer;
    procedure LoadWarehouses;
    procedure RefreshStockGrid;
    procedure LoadDestPlaces;
    procedure ResetMovePanel;
    function GetSelectedSourceWarehouseId: Integer;
    function GetSelectedDestWarehouseId: Integer;
    function GetSelectedDestPlaceId: Integer;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uWarehousesService, uDeliveryService, uMovementService;

procedure TfMovement.LoadWarehouses;
var
  I: Integer;
begin
  FWarehouses := FServices.Warehouses.GetAllWarehouses;


  cbSourceWarehouse.BeginUpdate;
  try
    cbSourceWarehouse.Clear;
    cbSourceWarehouse.Items.Add('All Source Warehouses');
    for I := 0 to High(FWarehouses) do
      cbSourceWarehouse.Items.Add(FWarehouses[I].Name);
    cbSourceWarehouse.ItemIndex := 0;
  finally
    cbSourceWarehouse.EndUpdate;
  end;

  cbDestWarehouse.BeginUpdate;
  try
    cbDestWarehouse.Clear;
    for I := 0 to High(FWarehouses) do
      cbDestWarehouse.Items.Add(FWarehouses[I].Name);
    if cbDestWarehouse.Count > 0 then
      cbDestWarehouse.ItemIndex := 0;
  finally
    cbDestWarehouse.EndUpdate;
  end;
end;

function TfMovement.GetSelectedSourceWarehouseId: Integer;
begin
  if (cbSourceWarehouse.ItemIndex > 0) and ((cbSourceWarehouse.ItemIndex - 1) < Length(FWarehouses)) then
    Result := FWarehouses[cbSourceWarehouse.ItemIndex - 1].Id
  else
    Result := 0;
end;

function TfMovement.GetSelectedDestWarehouseId: Integer;
begin
  if (cbDestWarehouse.ItemIndex >= 0) and (cbDestWarehouse.ItemIndex < Length(FWarehouses)) then
    Result := FWarehouses[cbDestWarehouse.ItemIndex].Id
  else
    Result := 0;
end;

function TfMovement.GetSelectedDestPlaceId: Integer;
begin
  if (cbDestPlace.ItemIndex >= 0) and (cbDestPlace.ItemIndex < Length(FDestPlaces)) then
    Result := FDestPlaces[cbDestPlace.ItemIndex].PlaceId
  else
    Result := 0;
end;

procedure TfMovement.LoadDestPlaces;
var
  DestWhId, SourcePlaceId: Integer;
  AllPlaces: TArray<TPlaceAvailabilityDto>;
  Place: TPlaceAvailabilityDto;
  Filtered: TArray<TPlaceAvailabilityDto>;
  Count: Integer;
begin
  DestWhId := GetSelectedDestWarehouseId;
  if DestWhId <= 0 then
  begin
    cbDestPlace.Clear;
    SetLength(FDestPlaces, 0);
    Exit;
  end;

  SourcePlaceId := 0;
  if (FSelectedAllocIndex >= 0) and (FSelectedAllocIndex < Length(FStockItems)) then
    SourcePlaceId := FStockItems[FSelectedAllocIndex].PlaceId;

  AllPlaces := FServices.Delivery.GetAvailablePlaces(DestWhId);
  SetLength(Filtered, Length(AllPlaces));
  Count := 0;
  for Place in AllPlaces do
  begin
    if Place.PlaceId = SourcePlaceId then
      Continue;
    Filtered[Count] := Place;
    Inc(Count);
  end;
  SetLength(Filtered, Count);
  FDestPlaces := Filtered;

  cbDestPlace.BeginUpdate;
  try
    cbDestPlace.Clear;
    for Place in FDestPlaces do
      cbDestPlace.Items.Add(Format('%s (Free: %d)', [Place.PlaceName, Place.FreeCapacity]));
    if cbDestPlace.Count > 0 then
      cbDestPlace.ItemIndex := 0;
  finally
    cbDestPlace.EndUpdate;
  end;
end;

procedure TfMovement.RefreshStockGrid;
begin
  FStockItems := FServices.Movement.GetAvailableStock(GetSelectedSourceWarehouseId);
  gStock.BeginUpdate;
  try
    gStock.RowCount := 0;
    gStock.RowCount := Length(FStockItems);
  finally
    gStock.EndUpdate;
  end;
  gStockResize(nil);
end;

procedure TfMovement.ResetMovePanel;
begin
  FSelectedAllocIndex := -1;
  eAmount.Text := '';
  pMove.Visible := False;
  gStock.Selected := -1;
  gStockResize(nil);
end;

procedure TfMovement.OnEnter(const AParams: TValue);
begin
  Name := 'Movement';
  LoadWarehouses;
  RefreshStockGrid;
  ResetMovePanel;
end;

procedure TfMovement.OnResume;
begin
  RefreshStockGrid;
  ResetMovePanel;
end;

procedure TfMovement.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfMovement.cbSourceWarehouseChange(Sender: TObject);
begin
  RefreshStockGrid;
  ResetMovePanel;
end;

procedure TfMovement.cbDestWarehouseChange(Sender: TObject);
begin
  LoadDestPlaces;
end;

procedure TfMovement.gStockCellClick(const Column: TColumn; const Row: Integer);
var
  Item: TStockAllocationItem;
begin
  if (Row < 0) or (Row >= Length(FStockItems)) then
    Exit;

  FSelectedAllocIndex := Row;
  Item := FStockItems[Row];

  lSelectedInfo.Text := Format('%s (%s) — Max: %d', [Item.GoodName, Item.BatchNumber, Item.Amount]);
  eAmount.Text := IntToStr(Item.Amount);

  pMove.Visible := True;
  LoadDestPlaces;
  gStockResize(nil);
end;

procedure TfMovement.bMoveClick(Sender: TObject);
var
  SourceAllocId: Integer;
begin
  if (FSelectedAllocIndex < 0) or (FSelectedAllocIndex >= Length(FStockItems)) then
  begin
    ShowMessage(MSG_MOVEMENT_INVALID_SOURCE);
    Exit;
  end;

  SourceAllocId := FStockItems[FSelectedAllocIndex].AllocationId;

  try
    FServices.Movement.MoveGoods(SourceAllocId, GetSelectedDestPlaceId, eAmount.Text);
    ShowMessage('Goods successfully moved!');
    RefreshStockGrid;
    ResetMovePanel;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TfMovement.bCancelClick(Sender: TObject);
begin
  ResetMovePanel;
end;

procedure TfMovement.gStockGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FStockItems)) then
    Exit;

  case ACol of
    0: Value := FStockItems[ARow].WarehouseName;
    1: Value := FStockItems[ARow].PlaceName;
    2: Value := FStockItems[ARow].GoodName;
    3: Value := FStockItems[ARow].BatchNumber;
    4: Value := FStockItems[ARow].Amount;
  end;
end;

procedure TfMovement.gStockResize(Sender: TObject);
const
  BorderReserve = 10;
var
  ScrollWidth, FixedWidth, AvailableWidth: Single;
begin
  if not (Assigned(gStock) and Assigned(colWarehouse) and Assigned(colPlace) and
          Assigned(colGood) and Assigned(colBatch) and Assigned(colAmount)) then
    Exit;

  if Assigned(gStock.VScrollBar) and gStock.VScrollBar.Visible then
    ScrollWidth := gStock.VScrollBar.Width
  else
    ScrollWidth := 0;

  FixedWidth := colBatch.Width + colAmount.Width;
  AvailableWidth := gStock.Width - FixedWidth - ScrollWidth - BorderReserve;

  if AvailableWidth > 200 then
  begin
    colWarehouse.Width := AvailableWidth * 0.32;
    colPlace.Width := AvailableWidth * 0.32;
    colGood.Width := AvailableWidth * 0.36;
  end
  else
  begin
    colWarehouse.Width := 90;
    colPlace.Width := 90;
    colGood.Width := 100;
  end;
end;

end.

