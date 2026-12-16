unit uDispatchService;

interface

uses
  System.SysUtils, System.Generics.Collections,
  uDbConnection, uDispatchDto, uDispatchModels, uDispatchRepository,
  uDispatchValidator, uStockMovementsService, uMessages;

type
  TDispatchService = class
  private
    class function ParseAmount(const AAmountText: string): Integer;
  public
    class function GetGoodAllocations(AGoodId: Integer; ABatchId: Integer = 0): TManualDispatchArray;
    class function GetAvailableBatchesForGood(AGoodId: Integer): TBatchFilterArray;
    class procedure DispatchFIFO(AGoodId: Integer; const AAmountText: string; ABatchId: Integer = 0);
    class procedure DispatchManual(AGoodId: Integer; const AAmountText: string;
      const AManualItems: TManualDispatchArray);
  end;

implementation

class function TDispatchService.ParseAmount(const AAmountText: string): Integer;
begin
  if not TryStrToInt(AAmountText.Trim, Result) then
    raise Exception.Create(MSG_DISPATCH_AMOUNT_FORMAT);
end;

class function TDispatchService.GetGoodAllocations(AGoodId: Integer;
  ABatchId: Integer): TManualDispatchArray;
var
  Rows: TDispatchAllocationRowArray;
  I: Integer;
begin
  Rows := TDispatchRepository.GetGoodAllocationsFIFO(AGoodId, ABatchId);
  SetLength(Result, Length(Rows));
  for I := 0 to High(Rows) do
  begin
    Result[I].AllocationId := Rows[I].AllocationId;
    Result[I].BatchId := Rows[I].BatchId;
    Result[I].BatchNumber := Rows[I].BatchNumber;
    Result[I].BatchCreatedAt := Rows[I].BatchCreatedAt;
    Result[I].WarehouseName := Rows[I].WarehouseName;
    Result[I].PlaceId := Rows[I].PlaceId;
    Result[I].PlaceName := Rows[I].PlaceName;
    Result[I].AvailableAmount := Rows[I].Amount;
    Result[I].DispatchAmount := 0;
  end;
end;

class function TDispatchService.GetAvailableBatchesForGood(AGoodId: Integer): TBatchFilterArray;
var
  Rows: TDispatchAllocationRowArray;
  Row: TDispatchAllocationRow;
  Seen: TDictionary<Integer, Boolean>;
  List: TList<TBatchFilterItem>;
  Item: TBatchFilterItem;
begin
  Rows := TDispatchRepository.GetGoodAllocationsFIFO(AGoodId, 0);
  Seen := TDictionary<Integer, Boolean>.Create;
  List := TList<TBatchFilterItem>.Create;
  try
    for Row in Rows do
      if not Seen.ContainsKey(Row.BatchId) then
      begin
        Seen.Add(Row.BatchId, True);
        Item.BatchId := Row.BatchId;
        Item.BatchNumber := Row.BatchNumber;
        Item.CreatedAt := Row.BatchCreatedAt;
        List.Add(Item);
      end;

    Result := List.ToArray;
  finally
    Seen.Free;
    List.Free;
  end;
end;

class procedure TDispatchService.DispatchFIFO(AGoodId: Integer; const AAmountText: string;
  ABatchId: Integer);
var
  TargetAmount, TotalAvailable, Remaining, ToDeduct: Integer;
  Rows: TDispatchAllocationRowArray;
  Row: TDispatchAllocationRow;
  DispatchTime: TDateTime;
begin
  TargetAmount := ParseAmount(AAmountText);
  TDispatchValidator.ValidateBaseParams(AGoodId, TargetAmount);

  Rows := TDispatchRepository.GetGoodAllocationsFIFO(AGoodId, ABatchId);

  TotalAvailable := 0;
  for Row in Rows do
    Inc(TotalAvailable, Row.Amount);

  TDispatchValidator.ValidateTotalStock(TargetAmount, TotalAvailable);

  DispatchTime := Now;
  TDbManager.ExecuteInTransaction(
    procedure
    var
      R: TDispatchAllocationRow;
    begin
      Remaining := TargetAmount;
      for R in Rows do
      begin
        if Remaining <= 0 then
          Break;

        if Remaining <= R.Amount then
          ToDeduct := Remaining
        else
          ToDeduct := R.Amount;

        TDispatchRepository.DeductAllocation(R.AllocationId, ToDeduct);

        TStockMovementsService.LogDispatch(
          R.BatchId,
          AGoodId,
          R.PlaceId,
          ToDeduct,
          DispatchTime,
          R.BatchNumber,
          True
        );

        Dec(Remaining, ToDeduct);
      end;
    end
  );
end;

class procedure TDispatchService.DispatchManual(AGoodId: Integer; const AAmountText: string;
  const AManualItems: TManualDispatchArray);
var
  TargetAmount, SelectedSum: Integer;
  Item: TManualDispatchItem;
  ActualRows: TDispatchAllocationRowArray;
  ActualMap: TDictionary<Integer, TDispatchAllocationRow>;
  Row: TDispatchAllocationRow;
  DispatchTime: TDateTime;
begin
  TargetAmount := ParseAmount(AAmountText);
  TDispatchValidator.ValidateBaseParams(AGoodId, TargetAmount);

  if Length(AManualItems) = 0 then
    raise Exception.Create(MSG_DISPATCH_EMPTY_ALLOCATIONS);

  ActualRows := TDispatchRepository.GetGoodAllocationsFIFO(AGoodId, 0);
  ActualMap := TDictionary<Integer, TDispatchAllocationRow>.Create;
  try
    for Row in ActualRows do
      ActualMap.Add(Row.AllocationId, Row);

    SelectedSum := 0;
    for Item in AManualItems do
    begin
      if Item.DispatchAmount <= 0 then
        Continue;

      if not ActualMap.TryGetValue(Item.AllocationId, Row) then
        raise Exception.Create(MSG_INVALID_ENTITY_ID);

      TDispatchValidator.ValidateAllocationStock(
        Row.WarehouseName,
        Row.PlaceName,
        Row.BatchNumber,
        Item.DispatchAmount,
        Row.Amount
      );

      Inc(SelectedSum, Item.DispatchAmount);
    end;

    if SelectedSum <> TargetAmount then
      raise Exception.CreateFmt(MSG_DISPATCH_ALLOC_MISMATCH, [SelectedSum, TargetAmount]);

    DispatchTime := Now;
    TDbManager.ExecuteInTransaction(
      procedure
      var
        MItem: TManualDispatchItem;
        ActualRow: TDispatchAllocationRow;
      begin
        for MItem in AManualItems do
        begin
          if MItem.DispatchAmount <= 0 then
            Continue;

          ActualRow := ActualMap[MItem.AllocationId];

          TDispatchRepository.DeductAllocation(MItem.AllocationId, MItem.DispatchAmount);

          TStockMovementsService.LogDispatch(
            ActualRow.BatchId,
            AGoodId,
            ActualRow.PlaceId,
            MItem.DispatchAmount,
            DispatchTime,
            ActualRow.BatchNumber,
            False
          );
        end;
      end
    );
  finally
    ActualMap.Free;
  end;
end;

end.

