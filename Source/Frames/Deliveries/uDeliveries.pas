unit uDeliveries;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.ListBox, FMX.Dialogs,
  uBaseFrame, uGoodItem, uWarehouseItem, uDeliveryModels, uMessages;

type
  TfDeliveries = class(TBaseFrame)
    pHeader: TPanel;
    bBack: TButton;
    lTitle: TLabel;
    bSaveDelivery: TButton;
    pSettings: TPanel;
    lGood: TLabel;
    cbGoods: TComboBox;
    lAmount: TLabel;
    eAmount: TEdit;
    lWarehouse: TLabel;
    cbWarehouses: TComboBox;
    cbAutoAllocate: TCheckBox;
    lSummary: TLabel;
    gAllocations: TGrid;
    colWarehouse: TStringColumn;
    colPlace: TStringColumn;
    colFreeSpace: TIntegerColumn;
    colAllocateAmount: TIntegerColumn;
    cbHideFull: TCheckBox;
    procedure bBackClick(Sender: TObject);
    procedure bSaveDeliveryClick(Sender: TObject);
    procedure cbWarehousesChange(Sender: TObject);
    procedure cbAutoAllocateChange(Sender: TObject);
    procedure eAmountChangeTracking(Sender: TObject);
    procedure gAllocationsGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gAllocationsSetValue(Sender: TObject; const ACol, ARow: Integer;
      const Value: TValue);
    procedure gAllocationsResize(Sender: TObject);
    procedure cbHideFullChange(Sender: TObject);
  private
    FGoods: TGoodItemArray;
    FWarehouses: TWarehouseItemArray;
    FAllocations: TManualAllocationArray;
    FPreselectedGoodId: Integer;
    procedure LoadLookups;
    procedure LoadPlacesGrid;
    procedure UpdateSummary;
    function GetSelectedGoodId: Integer;
    function GetSelectedWarehouseId: Integer;
  public
    procedure OnEnter(const AParams: TValue); override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uGoodsService, uWarehousesService, uDeliveryService, uDeliveryRepository, System.Generics.Collections;

procedure TfDeliveries.OnEnter(const AParams: TValue);
begin
  FPreselectedGoodId := 0;
  if not AParams.IsEmpty then
    FPreselectedGoodId := AParams.AsInteger;

  eAmount.Text := '';
  cbHideFull.IsChecked := True;
  cbAutoAllocate.IsChecked := True;

  LoadLookups;
  LoadPlacesGrid;
  UpdateSummary;
end;

procedure TfDeliveries.LoadLookups;
var
  I, TargetIdx: Integer;
begin
  FGoods := TGoodsService.GetAllGoods;
  cbGoods.BeginUpdate;
  try
    cbGoods.Clear;
    TargetIdx := -1;
    for I := 0 to High(FGoods) do
    begin
      cbGoods.Items.Add(Format('%s (ID: %d)', [FGoods[I].Name, FGoods[I].Id]));
      if FGoods[I].Id = FPreselectedGoodId then
        TargetIdx := I;
    end;

    if TargetIdx >= 0 then
      cbGoods.ItemIndex := TargetIdx
    else if cbGoods.Count > 0 then
      cbGoods.ItemIndex := 0;
  finally
    cbGoods.EndUpdate;
  end;

  FWarehouses := TWarehousesService.GetAllWarehouses;
  cbWarehouses.BeginUpdate;
  try
    cbWarehouses.Clear;
    cbWarehouses.Items.Add('All Warehouses');
    for I := 0 to High(FWarehouses) do
      cbWarehouses.Items.Add(Format('%s (Cap: %d)', [FWarehouses[I].Name, FWarehouses[I].Capacity]));
    cbWarehouses.ItemIndex := 0;
  finally
    cbWarehouses.EndUpdate;
  end;
end;

function TfDeliveries.GetSelectedGoodId: Integer;
begin
  if (cbGoods.ItemIndex >= 0) and (cbGoods.ItemIndex < Length(FGoods)) then
    Result := FGoods[cbGoods.ItemIndex].Id
  else
    Result := 0;
end;

function TfDeliveries.GetSelectedWarehouseId: Integer;
begin
  if (cbWarehouses.ItemIndex > 0) and ((cbWarehouses.ItemIndex - 1) < Length(FWarehouses)) then
    Result := FWarehouses[cbWarehouses.ItemIndex - 1].Id
  else
    Result := 0;
end;

procedure TfDeliveries.LoadPlacesGrid;
var
  AvailPlaces: TPlaceAvailabilityArray;
  P: TPlaceAvailability;
  List: TList<TManualAllocationItem>;
  Item: TManualAllocationItem;
begin
  AvailPlaces := TDeliveryService.GetAvailablePlaces(GetSelectedWarehouseId);
  List := TList<TManualAllocationItem>.Create;
  try
    for P in AvailPlaces do
    begin
      if cbHideFull.IsChecked and (P.FreeCapacity <= 0) then
        Continue;

      Item.PlaceId := P.PlaceId;
      Item.WarehouseName := P.WarehouseName;
      Item.PlaceName := P.PlaceName;
      Item.FreeCapacity := P.FreeCapacity;
      Item.Amount := 0;
      List.Add(Item);
    end;

    FAllocations := List.ToArray;
  finally
    List.Free;
  end;

  gAllocations.BeginUpdate;
  try
    gAllocations.RowCount := 0;
    gAllocations.RowCount := Length(FAllocations);
  finally
    gAllocations.EndUpdate;
  end;
  gAllocationsResize(nil);
  UpdateSummary;
end;

procedure TfDeliveries.UpdateSummary;
var
  TotalFree, ManualSum, TargetAmount: Integer;
  Item: TManualAllocationItem;
begin
  TotalFree := 0;
  ManualSum := 0;
  for Item in FAllocations do
  begin
    Inc(TotalFree, Item.FreeCapacity);
    Inc(ManualSum, Item.Amount);
  end;

  if not TryStrToInt(Trim(eAmount.Text), TargetAmount) then
    TargetAmount := 0;

  if cbAutoAllocate.IsChecked then
    lSummary.Text := Format('Total free capacity: %d | Required: %d',
      [TotalFree, TargetAmount])
  else
    lSummary.Text := Format('Allocated: %d / %d (Free capacity: %d)',
      [ManualSum, TargetAmount, TotalFree]);
end;

procedure TfDeliveries.cbWarehousesChange(Sender: TObject);
begin
  LoadPlacesGrid;
end;

procedure TfDeliveries.cbAutoAllocateChange(Sender: TObject);
var
  I: Integer;
begin
  colAllocateAmount.ReadOnly := cbAutoAllocate.IsChecked;
  if cbAutoAllocate.IsChecked then
  begin
    for I := 0 to High(FAllocations) do
      FAllocations[I].Amount := 0;
    gAllocations.Repaint;
  end;
  UpdateSummary;
end;

procedure TfDeliveries.cbHideFullChange(Sender: TObject);
begin
  LoadPlacesGrid;
end;

procedure TfDeliveries.eAmountChangeTracking(Sender: TObject);
begin
  UpdateSummary;
end;

procedure TfDeliveries.gAllocationsGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FAllocations)) then
    Exit;

  case ACol of
    0: Value := FAllocations[ARow].WarehouseName;
    1: Value := FAllocations[ARow].PlaceName;
    2: Value := FAllocations[ARow].FreeCapacity;
    3: Value := FAllocations[ARow].Amount;
  end;
end;

procedure TfDeliveries.gAllocationsSetValue(Sender: TObject; const ACol, ARow: Integer;
  const Value: TValue);
var
  NewVal: Integer;
begin
  if cbAutoAllocate.IsChecked then
    Exit;
  if (ARow < 0) or (ARow >= Length(FAllocations)) or (ACol <> 3) then
    Exit;

  if not TryStrToInt(Value.ToString, NewVal) or (NewVal < 0) then
    NewVal := 0;

  FAllocations[ARow].Amount := NewVal;
  UpdateSummary;
end;

procedure TfDeliveries.gAllocationsResize(Sender: TObject);
const
  BorderReserve = 8;
var
  ScrollWidth, AvailableWidth: Single;
begin
  if Assigned(gAllocations.VScrollBar) and gAllocations.VScrollBar.Visible then
    ScrollWidth := gAllocations.VScrollBar.Width
  else
    ScrollWidth := 0;

  AvailableWidth := gAllocations.Width - colFreeSpace.Width - colAllocateAmount.Width - ScrollWidth - BorderReserve;
  if AvailableWidth > 200 then
  begin
    colWarehouse.Width := AvailableWidth * 0.6;
    colPlace.Width := AvailableWidth * 0.4;
  end
  else
  begin
    colWarehouse.Width := 100;
    colPlace.Width := 100;
  end;
end;

procedure TfDeliveries.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfDeliveries.bSaveDeliveryClick(Sender: TObject);
var
  GoodId, WarehouseId: Integer;
begin
  GoodId := GetSelectedGoodId;
  WarehouseId := GetSelectedWarehouseId;

  try
    if cbAutoAllocate.IsChecked then
      TDeliveryService.CreateDeliveryAuto(GoodId, eAmount.Text, WarehouseId)
    else
      TDeliveryService.CreateDeliveryManual(GoodId, eAmount.Text, FAllocations);

    ShowMessage('Delivery successfully created!');
    Nav.Pop;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

end.

