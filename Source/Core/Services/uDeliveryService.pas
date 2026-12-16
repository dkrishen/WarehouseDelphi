unit uDeliveryService;

interface

uses
  System.SysUtils, System.Generics.Collections,
  uBatchEntity, uBatchAllocationEntity, uDeliveryRepository,
  uDeliveryValidator, uDeliveryModels, uMessages,
  uDbConnection, uStockMovementsService;

type
  TDeliveryService = class
  private
    class function ParseAmount(const AAmountText: string): Integer;
    class function GenerateBatchNumber: string;
  public
    class function GetAvailablePlaces(AWarehouseId: Integer = 0): TPlaceAvailabilityArray;
    class function CreateDeliveryAuto(AGoodId: Integer; const AAmountText: string;
      AWarehouseId: Integer = 0): Integer;
    class function CreateDeliveryManual(AGoodId: Integer; const AAmountText: string;
      const AManualItems: TManualAllocationArray): Integer;
    class function PersistDelivery(const ABatch: TBatchEntity;
      const AAllocations: TBatchAllocationEntityArray): Integer;
  end;

implementation

class function TDeliveryService.ParseAmount(const AAmountText: string): Integer;
begin
  if not TryStrToInt(AAmountText.Trim, Result) then
    raise Exception.Create(MSG_DELIVERY_AMOUNT_FORMAT);
end;

class function TDeliveryService.GenerateBatchNumber: string;
begin
  Result := 'BATCH-' + FormatDateTime('yyyymmdd-hhnnss-zzz', Now);
end;

class function TDeliveryService.GetAvailablePlaces(AWarehouseId: Integer): TPlaceAvailabilityArray;
begin
  Result := TDeliveryRepository.GetPlacesAvailability(AWarehouseId);
end;

class function TDeliveryService.CreateDeliveryAuto(AGoodId: Integer; const AAmountText: string;
  AWarehouseId: Integer): Integer;
var
  TotalAmount, Remaining, TotalFree, ToPlace: Integer;
  Places: TPlaceAvailabilityArray;
  P: TPlaceAvailability;
  Batch: TBatchEntity;
  AllocList: TObjectList<TBatchAllocationEntity>;
  AllocArray: TBatchAllocationEntityArray;
begin
  TotalAmount := ParseAmount(AAmountText);
  TDeliveryValidator.ValidateBaseParams(AGoodId, TotalAmount);

  Places := TDeliveryRepository.GetPlacesAvailability(AWarehouseId);

  TotalFree := 0;
  for P in Places do
    Inc(TotalFree, P.FreeCapacity);

  TDeliveryValidator.ValidateTotalSpace(TotalAmount, TotalFree);

  Batch := TBatchEntity.Create(GenerateBatchNumber, AGoodId, TotalAmount, Now);
  AllocList := TObjectList<TBatchAllocationEntity>.Create(True);
  try
    Remaining := TotalAmount;
    for P in Places do
    begin
      if Remaining <= 0 then
        Break;
      if P.FreeCapacity <= 0 then
        Continue;

      if Remaining <= P.FreeCapacity then
        ToPlace := Remaining
      else
        ToPlace := P.FreeCapacity;

      AllocList.Add(TBatchAllocationEntity.Create(0, P.PlaceId, ToPlace));
      Dec(Remaining, ToPlace);
    end;

    AllocArray := AllocList.ToArray;
    Result := PersistDelivery(Batch, AllocArray);
  finally
    AllocList.Free;
    Batch.Free;
  end;
end;

class function TDeliveryService.CreateDeliveryManual(AGoodId: Integer; const AAmountText: string;
  const AManualItems: TManualAllocationArray): Integer;
var
  TotalAmount, AllocatedSum: Integer;
  Item: TManualAllocationItem;
  Places: TPlaceAvailabilityArray;
  PlaceMap: TDictionary<Integer, TPlaceAvailability>;
  P: TPlaceAvailability;
  Batch: TBatchEntity;
  AllocList: TObjectList<TBatchAllocationEntity>;
  AllocArray: TBatchAllocationEntityArray;
begin
  TotalAmount := ParseAmount(AAmountText);
  TDeliveryValidator.ValidateBaseParams(AGoodId, TotalAmount);

  if Length(AManualItems) = 0 then
    raise Exception.Create(MSG_DELIVERY_EMPTY_ALLOCATIONS);

  Places := TDeliveryRepository.GetPlacesAvailability(0);
  PlaceMap := TDictionary<Integer, TPlaceAvailability>.Create;
  Batch := TBatchEntity.Create(GenerateBatchNumber, AGoodId, TotalAmount, Now);
  AllocList := TObjectList<TBatchAllocationEntity>.Create(True);
  try
    for P in Places do
      PlaceMap.Add(P.PlaceId, P);

    AllocatedSum := 0;
    for Item in AManualItems do
    begin
      if Item.Amount <= 0 then
        Continue;

      if not PlaceMap.TryGetValue(Item.PlaceId, P) then
        raise Exception.Create(MSG_INVALID_ENTITY_ID);

      TDeliveryValidator.ValidatePlaceSpace(P.PlaceName, Item.Amount, P.FreeCapacity);

      Inc(AllocatedSum, Item.Amount);
      AllocList.Add(TBatchAllocationEntity.Create(0, Item.PlaceId, Item.Amount));
    end;

    if AllocatedSum <> TotalAmount then
      raise Exception.CreateFmt(MSG_DELIVERY_ALLOC_MISMATCH, [AllocatedSum, TotalAmount]);

    AllocArray := AllocList.ToArray;
    Result := PersistDelivery(Batch, AllocArray);
  finally
    PlaceMap.Free;
    AllocList.Free;
    Batch.Free;
  end;
end;

class function TDeliveryService.PersistDelivery(const ABatch: TBatchEntity;
  const AAllocations: TBatchAllocationEntityArray): Integer;
var
  NewBatchId: Integer;
begin
  NewBatchId := 0;
  TDbManager.ExecuteInTransaction(
    procedure
    var
      Alloc: TBatchAllocationEntity;
    begin
      NewBatchId := TDeliveryRepository.SaveBatchWithAllocations(ABatch, AAllocations);

      for Alloc in AAllocations do
      begin
        if Alloc.Amount > 0 then
          TStockMovementsService.LogDelivery(
            NewBatchId,
            ABatch.GoodId,
            Alloc.PlaceId,
            Alloc.Amount,
            ABatch.CreatedAt,
            ABatch.BatchNumber
          );
      end;
    end
  );
  Result := NewBatchId;
end;

end.

