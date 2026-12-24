unit uDispatchService;

interface

uses
  System.SysUtils, System.Generics.Collections, uServiceInterfaces,
  uDbConnection, uDispatchDto, uDispatchModels, uDispatchRepository,
  uDispatchValidator, uStockMovementsService, uMessages, uRepositoryInterfaces;

type
  TDispatchService = class(TInterfacedObject, IDispatchService)
  private
    FDispatchRepository: IDispatchRepository;
    FDbManager: IDbManager;
    FStockmovementsService: IStockMovementsService;
    function ParseAmount(const AAmountText: string): Integer;
  public
    function GetGoodAllocations(AGoodId: Integer; ABatchId: Integer = 0): TArray<TManualDispatchItem>;
    function GetAvailableBatchesForGood(AGoodId: Integer): TArray<TBatchFilterItem>;
    procedure DispatchFIFO(AGoodId: Integer; const AAmountText: string; ABatchId: Integer = 0);
    procedure DispatchManual(AGoodId: Integer; const AAmountText: string;
      const AManualItems: TArray<TManualDispatchItem>);
    constructor Create(const ADispatchRepository: IDispatchRepository;
      const ADbManager: IDbManager; const AStockMovementsService: IStockMovementsService);
  end;

implementation

constructor TDispatchService.Create(const ADispatchRepository: IDispatchRepository;
  const ADbManager: IDbManager; const AStockMovementsService: IStockMovementsService);
begin
  inherited Create;
  FDispatchRepository := ADispatchRepository;
  FDbManager := ADbManager;
  FStockMovementsService := AStockMovementsService;
end;

function TDispatchService.ParseAmount(const AAmountText: string): Integer;
begin
  if not TryStrToInt(AAmountText.Trim, Result) then
    raise Exception.Create(MSG_DISPATCH_AMOUNT_FORMAT);
end;

function TDispatchService.GetGoodAllocations(AGoodId: Integer;
  ABatchId: Integer): TArray<TManualDispatchItem>;
begin
  var Rows := FDispatchRepository.GetGoodAllocationsFIFO(AGoodId, ABatchId);
  SetLength(Result, Length(Rows));
  for var I := 0 to High(Rows) do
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

function TDispatchService.GetAvailableBatchesForGood(AGoodId: Integer): TArray<TBatchFilterItem>;
var
  Row: TDispatchAllocationRow;
  Seen: TDictionary<Integer, Boolean>;
  List: TList<TBatchFilterItem>;
  Item: TBatchFilterItem;
begin
  var Rows := FDispatchRepository.GetGoodAllocationsFIFO(AGoodId, 0);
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

procedure TDispatchService.DispatchFIFO(AGoodId: Integer; const AAmountText: string;
  ABatchId: Integer);
var
  TargetAmount, TotalAvailable, Remaining, ToDeduct: Integer;
  Row: TDispatchAllocationRow;
  DispatchTime: TDateTime;
begin
  TargetAmount := ParseAmount(AAmountText);
  TDispatchValidator.ValidateBaseParams(AGoodId, TargetAmount);

  var Rows := FDispatchRepository.GetGoodAllocationsFIFO(AGoodId, ABatchId);

  TotalAvailable := 0;
  for Row in Rows do
    Inc(TotalAvailable, Row.Amount);

  TDispatchValidator.ValidateTotalStock(TargetAmount, TotalAvailable);

  DispatchTime := Now;
  FDbManager.ExecuteInTransaction(
    procedure
    var
      DispatchAllocationRow: TDispatchAllocationRow;
    begin
      Remaining := TargetAmount;
      for DispatchAllocationRow in Rows do
      begin
        if Remaining <= 0 then
          Break;

        if Remaining <= DispatchAllocationRow.Amount then
          ToDeduct := Remaining
        else
          ToDeduct := DispatchAllocationRow.Amount;

        FDispatchRepository.DeductAllocation(DispatchAllocationRow.AllocationId, ToDeduct);

        FStockMovementsService.LogDispatch(
          DispatchAllocationRow.BatchId,
          AGoodId,
          DispatchAllocationRow.PlaceId,
          ToDeduct,
          DispatchTime,
          DispatchAllocationRow.BatchNumber,
          True
        );

        Dec(Remaining, ToDeduct);
      end;
    end
  );
end;

procedure TDispatchService.DispatchManual(AGoodId: Integer; const AAmountText: string;
  const AManualItems: TArray<TManualDispatchItem>);
var
  TargetAmount, SelectedSum: Integer;
  Item: TManualDispatchItem;
  ActualMap: TDictionary<Integer, TDispatchAllocationRow>;
  Row: TDispatchAllocationRow;
  DispatchTime: TDateTime;
begin
  TargetAmount := ParseAmount(AAmountText);
  TDispatchValidator.ValidateBaseParams(AGoodId, TargetAmount);

  if Length(AManualItems) = 0 then
    raise Exception.Create(MSG_DISPATCH_EMPTY_ALLOCATIONS);

  var ActualRows := FDispatchRepository.GetGoodAllocationsFIFO(AGoodId, 0);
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
    FDbManager.ExecuteInTransaction(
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

          FDispatchRepository.DeductAllocation(MItem.AllocationId, MItem.DispatchAmount);

          FStockMovementsService.LogDispatch(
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

