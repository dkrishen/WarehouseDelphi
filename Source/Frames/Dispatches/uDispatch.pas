unit uDispatch;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Forms, FMX.Controls.Presentation,
  FMX.StdCtrls, FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.ListBox,
  FMX.Dialogs, uBaseFrame, uGoodItem, uDispatchModels, uMessages, uServiceInterfaces;

type
  TfDispatch = class(TBaseFrame)
    pHeader: TPanel;
    bBack: TButton;
    lTitle: TLabel;
    bDispatch: TButton;
    pSettings: TPanel;
    lGood: TLabel;
    cbGoods: TComboBox;
    lBatch: TLabel;
    cbBatches: TComboBox;
    lAmount: TLabel;
    eAmount: TEdit;
    cbUseFIFO: TCheckBox;
    gAllocations: TGrid;
    colBatch: TStringColumn;
    colBatchDate: TStringColumn;
    colWarehouse: TStringColumn;
    colPlace: TStringColumn;
    colAvailable: TIntegerColumn;
    colDispatchAmount: TIntegerColumn;
    lSummary: TLabel;
    procedure bBackClick(Sender: TObject);
    procedure bDispatchClick(Sender: TObject);
    procedure cbGoodsChange(Sender: TObject);
    procedure cbBatchesChange(Sender: TObject);
    procedure cbUseFIFOChange(Sender: TObject);
    procedure eAmountChangeTracking(Sender: TObject);
    procedure gAllocationsGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gAllocationsSetValue(Sender: TObject; const ACol, ARow: Integer;
      const Value: TValue);
    procedure gAllocationsResize(Sender: TObject);
  private
    FGoods: TArray<TGoodItem>;
    FBatches: TArray<TBatchFilterItem>;
    FItems: TArray<TManualDispatchItem>;
    FPreselectedGoodId: Integer;
    procedure LoadGoods;
    procedure LoadBatchesForSelectedGood;
    procedure LoadAllocationsGrid;
    procedure UpdateSummary;
    function GetSelectedGoodId: Integer;
    function GetSelectedBatchId: Integer;
  public
    procedure OnEnter(const AParams: TValue); override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uGoodsService, uDispatchService;

procedure TfDispatch.OnEnter(const AParams: TValue);
begin
  FPreselectedGoodId := 0;
  if not AParams.IsEmpty then
    FPreselectedGoodId := AParams.AsInteger;

  eAmount.Text := '';
  cbUseFIFO.IsChecked := True;
  colDispatchAmount.ReadOnly := True;

  LoadGoods;
  LoadBatchesForSelectedGood;
  LoadAllocationsGrid;
end;

procedure TfDispatch.LoadGoods;
var
  LGoodsService: IGoodsService;
begin
  LGoodsService := FServices.Goods;

  RunAsync<TArray<TGoodItem>>(
    function: TArray<TGoodItem>
    begin
      Result := LGoodsService.GetAllGoods;
    end,

    procedure(AItems: TArray<TGoodItem>)
    var
      I, TargetIdx: Integer;
    begin
      FGoods := AItems;
      cbGoods.BeginUpdate;
      try
        cbGoods.Clear;
        TargetIdx := -1;
        for I := 0 to High(FGoods) do
        begin
          cbGoods.Items.Add(Format(MSG_UI_DISPATCH_FIRMAT_CB_ITEM, [FGoods[I].Name, FGoods[I].Amount]));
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
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;

function TfDispatch.GetSelectedGoodId: Integer;
begin
  if (cbGoods.ItemIndex >= 0) and (cbGoods.ItemIndex < Length(FGoods)) then
    Result := FGoods[cbGoods.ItemIndex].Id
  else
    Result := 0;
end;

procedure TfDispatch.LoadBatchesForSelectedGood;
var
  LGoodId: Integer;
  LDispatchService: IDispatchService;
begin
  LGoodId := GetSelectedGoodId;
  LDispatchService := FServices.Dispatch;

  RunAsync<TArray<TBatchFilterItem>>(
    function: TArray<TBatchFilterItem>
    begin
      Result := LDispatchService.GetAvailableBatchesForGood(LGoodId);
    end,

    procedure(ABatches: TArray<TBatchFilterItem>)
    var
      I: Integer;
    begin
      FBatches := ABatches;

      cbBatches.BeginUpdate;
      try
        cbBatches.Clear;
        cbBatches.Items.Add(MSG_UI_DISPATCH_ALL_BUTCHES_FIFO);
        for I := 0 to High(FBatches) do
          cbBatches.Items.Add(Format('%s (%s)', [FBatches[I].BatchNumber, FBatches[I].CreatedAt]));
        cbBatches.ItemIndex := 0;
      finally
        cbBatches.EndUpdate;
      end;
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;


function TfDispatch.GetSelectedBatchId: Integer;
begin
  if (cbBatches.ItemIndex > 0) and ((cbBatches.ItemIndex - 1) < Length(FBatches)) then
    Result := FBatches[cbBatches.ItemIndex - 1].BatchId
  else
    Result := 0;
end;

procedure TfDispatch.LoadAllocationsGrid;
var
  LGoodId: Integer;
  LBatchId: Integer;
  LDispatchService: IDispatchService;
begin
  LGoodId := GetSelectedGoodId;
  LBatchId := GetSelectedBatchId;
  LDispatchService := FServices.Dispatch;

  RunAsync<TArray<TManualDispatchItem>>(
    function: TArray<TManualDispatchItem>
    begin
      Result := LDispatchService.GetGoodAllocations(LGoodId, LBatchId);
    end,
    procedure(AItems: TArray<TManualDispatchItem>)
    begin
      FItems := AItems;

      gAllocations.BeginUpdate;
      try
        gAllocations.RowCount := 0;
        gAllocations.RowCount := Length(FItems);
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


procedure TfDispatch.UpdateSummary;
var
  TotalAvailable, ManualSum, TargetAmount: Integer;
  Item: TManualDispatchItem;
begin
  if not Assigned(lSummary) then
    Exit;

  TotalAvailable := 0;
  ManualSum := 0;
  for Item in FItems do
  begin
    Inc(TotalAvailable, Item.AvailableAmount);
    Inc(ManualSum, Item.DispatchAmount);
  end;

  if not TryStrToInt(Trim(eAmount.Text), TargetAmount) then
    TargetAmount := 0;

  if cbUseFIFO.IsChecked then
    lSummary.Text := Format('Available: %d | To dispatch: %d',
      [TotalAvailable, TargetAmount])
  else
    lSummary.Text := Format(MSG_UI_DISPATCH_SUMMARY_MANUAL,
      [ManualSum, TargetAmount, TotalAvailable]);
end;

procedure TfDispatch.cbGoodsChange(Sender: TObject);
begin
  LoadBatchesForSelectedGood;
  LoadAllocationsGrid;
end;

procedure TfDispatch.cbBatchesChange(Sender: TObject);
begin
  LoadAllocationsGrid;
end;

procedure TfDispatch.cbUseFIFOChange(Sender: TObject);
var
  I: Integer;
begin
  colDispatchAmount.ReadOnly := cbUseFIFO.IsChecked;
  if cbUseFIFO.IsChecked then
  begin
    for I := 0 to High(FItems) do
      FItems[I].DispatchAmount := 0;
    gAllocations.BeginUpdate;
    try
      gAllocations.RowCount := 0;
      gAllocations.RowCount := Length(FItems);
    finally
      gAllocations.EndUpdate;
    end;
  end;
  UpdateSummary;
end;

procedure TfDispatch.eAmountChangeTracking(Sender: TObject);
begin
  UpdateSummary;
end;

procedure TfDispatch.gAllocationsGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FItems)) then
    Exit;

  case ACol of
    0: Value := FItems[ARow].BatchNumber;
    1: Value := FItems[ARow].BatchCreatedAt;
    2: Value := FItems[ARow].WarehouseName;
    3: Value := FItems[ARow].PlaceName;
    4: Value := FItems[ARow].AvailableAmount;
    5: Value := FItems[ARow].DispatchAmount;
  end;
end;

procedure TfDispatch.gAllocationsSetValue(Sender: TObject; const ACol, ARow: Integer;
  const Value: TValue);
var
  NewVal: Integer;
begin
  if cbUseFIFO.IsChecked then
    Exit;
  if (ARow < 0) or (ARow >= Length(FItems)) or (ACol <> 5) then
    Exit;

  if not TryStrToInt(Value.ToString, NewVal) or (NewVal < 0) then
    NewVal := 0;

  FItems[ARow].DispatchAmount := NewVal;
  UpdateSummary;
end;

procedure TfDispatch.gAllocationsResize(Sender: TObject);
const
  BorderReserve = 10;
var
  ScrollWidth, FixedWidth, AvailableWidth: Single;
begin
  if not (Assigned(gAllocations) and Assigned(colBatch) and Assigned(colBatchDate) and
          Assigned(colWarehouse) and Assigned(colPlace) and
          Assigned(colAvailable) and Assigned(colDispatchAmount)) then
    Exit;

  if Assigned(gAllocations.VScrollBar) and gAllocations.VScrollBar.Visible then
    ScrollWidth := gAllocations.VScrollBar.Width
  else
    ScrollWidth := 0;

  FixedWidth := colBatch.Width + colBatchDate.Width + colAvailable.Width + colDispatchAmount.Width;
  AvailableWidth := gAllocations.Width - FixedWidth - ScrollWidth - BorderReserve;

  if AvailableWidth > 160 then
  begin
    colWarehouse.Width := AvailableWidth * 0.5;
    colPlace.Width := AvailableWidth * 0.5;
  end
  else
  begin
    colWarehouse.Width := 80;
    colPlace.Width := 40;
  end;
end;

procedure TfDispatch.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfDispatch.bDispatchClick(Sender: TObject);
var
  LGoodId, LBatchId: Integer;
  LUseFIFO: Boolean;
  LAmountText: string;
  LItems: TArray<TManualDispatchItem>;
  LDispatchService: IDispatchService;
begin
  LGoodId := GetSelectedGoodId;
  LBatchId := GetSelectedBatchId;
  LUseFIFO := cbUseFIFO.IsChecked;
  LAmountText := eAmount.Text;
  LItems := Copy(FItems);
  LDispatchService := FServices.Dispatch;

  bDispatch.Enabled := False;

  RunAsync(
    procedure
    begin
      if LUseFIFO then
        LDispatchService.DispatchFIFO(LGoodId, LAmountText, LBatchId)
      else
        LDispatchService.DispatchManual(LGoodId, LAmountText, LItems);
    end,

    procedure
    begin
      bDispatch.Enabled := True;
      ShowMessage(MSG_UI_DISPATCH_CREATED);
      Nav.Pop;
    end,

    procedure(AErrorMsg: string)
    begin
      bDispatch.Enabled := True;
      ShowMessage(AErrorMsg);
    end
  );
end;


end.

