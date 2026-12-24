unit uDeliveries;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.ListBox, FMX.Dialogs, uPlaceAvailabilityDto,
  uBaseFrame, uGoodItem, uWarehouseItem, uDeliveryModels, uMessages, uServiceInterfaces;

type
  TfDeliveries = class(TBaseFrame)
    pHeader: TPanel;
    bBack: TButton;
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
    FGoods: TArray<TGoodItem>;
    FWarehouses: TArray<TWarehouseItem>;
    FAllocations: TArray<TManualAllocationItem>;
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
type
  TLookupData = record
    Goods: TArray<TGoodItem>;
    Warehouses: TArray<TWarehouseItem>;
  end;
var
  LGoodsService: IGoodsService;
  LWarehousesService: IWarehousesService;
begin
  LGoodsService := FServices.Goods;
  LWarehousesService := FServices.Warehouses;

  RunAsync<TLookupData>(
    function: TLookupData
    begin
      Result.Goods := LGoodsService.GetAllGoods;
      Result.Warehouses := LWarehousesService.GetAllWarehouses;
    end,
    procedure(AData: TLookupData)
    var
      I, TargetIdx: Integer;
    begin
      FGoods := AData.Goods;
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

      FWarehouses := AData.Warehouses;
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
    end,
    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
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
  LWarehouseId: Integer;
  LHideFull: Boolean;
  LDeliveryService: IDeliveryService;
begin
  LWarehouseId := GetSelectedWarehouseId;
  LHideFull := cbHideFull.IsChecked;
  LDeliveryService := FServices.Delivery;

  RunAsync<TArray<TManualAllocationItem>>(
    function: TArray<TManualAllocationItem>
    var
      AvailPlaces: TArray<TPlaceAvailabilityDto>;
      Allocations: TList<TManualAllocationItem>;
      Place: TPlaceAvailabilityDto;
      Item: TManualAllocationItem;
    begin
      AvailPlaces := LDeliveryService.GetAvailablePlaces(LWarehouseId);
      Allocations := TList<TManualAllocationItem>.Create;
      try
        for Place in AvailPlaces do
        begin
          if LHideFull and (Place.FreeCapacity <= 0) then
            Continue;

          Item.PlaceId := Place.PlaceId;
          Item.WarehouseName := Place.WarehouseName;
          Item.PlaceName := Place.PlaceName;
          Item.FreeCapacity := Place.FreeCapacity;
          Item.Amount := 0;
          Allocations.Add(Item);
        end;

        Result := Allocations.ToArray;
      finally
        Allocations.Free;
      end;
    end,

    procedure(AItems: TArray<TManualAllocationItem>)
    begin
      FAllocations := AItems;

      gAllocations.BeginUpdate;
      try
        gAllocations.RowCount := 0;
        gAllocations.RowCount := Length(FAllocations);
      finally
        gAllocations.EndUpdate;
      end;
      gAllocationsResize(nil);
      UpdateSummary;
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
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
    lSummary.Text := Format(MSG_UI_DELIVERY_SUMMARY_FIFO,
      [TotalFree, TargetAmount])
  else
    lSummary.Text := Format(MSG_UI_DELIVERY_SUMMARY_MANUAL,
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
  LGoodId, LWarehouseId: Integer;
  LIsAuto: Boolean;
  LAmountText: string;
  LAllocations: TArray<TManualAllocationItem>;
  LDeliveryService: IDeliveryService;
begin
  LGoodId := GetSelectedGoodId;
  LWarehouseId := GetSelectedWarehouseId;
  LIsAuto := cbAutoAllocate.IsChecked;
  LAmountText := eAmount.Text;
  LAllocations := Copy(FAllocations);
  LDeliveryService := FServices.Delivery;

  bSaveDelivery.Enabled := False;

  RunAsync(
    procedure
    begin
      if LIsAuto then
        LDeliveryService.CreateDeliveryAuto(LGoodId, LAmountText, LWarehouseId)
      else
        LDeliveryService.CreateDeliveryManual(LGoodId, LAmountText, LAllocations);
    end,

    procedure
    begin
      bSaveDelivery.Enabled := True;
      ShowMessage(MSG_UI_DELIVERY_CREATED);
      Nav.Pop;
    end,

    procedure(AErrorMsg: string)
    begin
      bSaveDelivery.Enabled := True;
      ShowMessage(AErrorMsg);
    end
  );
end;


end.

