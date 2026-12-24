unit uDeliveryService;

interface

uses
  System.SysUtils, System.Generics.Collections,
  uBatchEntity, uBatchAllocationEntity, uDeliveryRepository,
  uDeliveryValidator, uDeliveryModels, uMessages,
  uDbConnection, uStockMovementsService, uPlaceAvailabilityDto,
  uServiceInterfaces, uRepositoryInterfaces;

type
  TDeliveryService = class(TInterfacedObject, IDeliveryService)
  private
    FDbManager: IDbManager;
    FDeliveryRepository: IDeliveryRepository;
    FStockMovementsService: IStockMovementsService;
    function ParseAmount(const AAmountText: string): Integer;
    function GenerateBatchNumber: string;
  public
    function GetAvailablePlaces(AWarehouseId: Integer = 0): TArray<TPlaceAvailabilityDto>;
    function CreateDeliveryAuto(AGoodId: Integer; const AAmountText: string;
      AWarehouseId: Integer = 0): Integer;
    function CreateDeliveryManual(AGoodId: Integer; const AAmountText: string;
      const AManualItems: TArray<TManualAllocationItem>): Integer;
    function PersistDelivery(const ABatch: TBatchEntity;
      const AAllocations: TArray<TBatchAllocationEntity>): Integer;
    constructor Create(const ADeliveryRepository: IDeliveryRepository;
      const ADbManager: IDbManager; const AStockMovementsService: IStockMovementsService);
  end;

implementation

constructor TDeliveryService.Create(const ADeliveryRepository: IDeliveryRepository;
  const ADbManager: IDbManager; const AStockMovementsService: IStockMovementsService);
begin
  inherited Create;
  FDeliveryRepository := ADeliveryRepository;
  FDbManager := ADbManager;
  FStockMovementsService := AStockMovementsService;
end;

function TDeliveryService.ParseAmount(const AAmountText: string): Integer;
begin
  if not TryStrToInt(AAmountText.Trim, Result) then
    raise Exception.Create(MSG_DELIVERY_AMOUNT_FORMAT);
end;

function TDeliveryService.GenerateBatchNumber: string;
begin
  Result := 'BATCH-' + FormatDateTime('yyyymmdd-hhnnss-zzz', Now);
end;

function TDeliveryService.GetAvailablePlaces(AWarehouseId: Integer): TArray<TPlaceAvailabilityDto>;
begin
  Result := FDeliveryRepository.GetPlacesAvailability(AWarehouseId);
end;

function TDeliveryService.CreateDeliveryAuto(AGoodId: Integer; const AAmountText: string;
  AWarehouseId: Integer): Integer;
var
  TotalAmount, Remaining, TotalFree, ToPlace: Integer;
  Place: TPlaceAvailabilityDto;
  Batch: TBatchEntity;
  AllocList: TObjectList<TBatchAllocationEntity>;
begin
  TotalAmount := ParseAmount(AAmountText);
  TDeliveryValidator.ValidateBaseParams(AGoodId, TotalAmount);

  var Places := FDeliveryRepository.GetPlacesAvailability(AWarehouseId);

  TotalFree := 0;
  for Place in Places do
    Inc(TotalFree, Place.FreeCapacity);

  TDeliveryValidator.ValidateTotalSpace(TotalAmount, TotalFree);

  Batch := TBatchEntity.Create(GenerateBatchNumber, AGoodId, TotalAmount, Now);
  AllocList := TObjectList<TBatchAllocationEntity>.Create(True);
  try
    Remaining := TotalAmount;
    for Place in Places do
    begin
      if Remaining <= 0 then
        Break;
      if Place.FreeCapacity <= 0 then
        Continue;

      if Remaining <= Place.FreeCapacity then
        ToPlace := Remaining
      else
        ToPlace := Place.FreeCapacity;

      AllocList.Add(TBatchAllocationEntity.Create(0, Place.PlaceId, ToPlace));
      Dec(Remaining, ToPlace);
    end;

    var AllocArray := AllocList.ToArray;
    Result := PersistDelivery(Batch, AllocArray);
  finally
    AllocList.Free;
    Batch.Free;
  end;
end;

function TDeliveryService.CreateDeliveryManual(AGoodId: Integer; const AAmountText: string;
  const AManualItems: TArray<TManualAllocationItem>): Integer;
var
  TotalAmount, AllocatedSum: Integer;
  Item: TManualAllocationItem;
  PlaceMap: TDictionary<Integer, TPlaceAvailabilityDto>;
  Place: TPlaceAvailabilityDto;
  Batch: TBatchEntity;
  AllocList: TObjectList<TBatchAllocationEntity>;
begin
  TotalAmount := ParseAmount(AAmountText);
  TDeliveryValidator.ValidateBaseParams(AGoodId, TotalAmount);

  if Length(AManualItems) = 0 then
    raise Exception.Create(MSG_DELIVERY_EMPTY_ALLOCATIONS);

  var Places := FDeliveryRepository.GetPlacesAvailability(0);
  PlaceMap := TDictionary<Integer, TPlaceAvailabilityDto>.Create;
  Batch := TBatchEntity.Create(GenerateBatchNumber, AGoodId, TotalAmount, Now);
  AllocList := TObjectList<TBatchAllocationEntity>.Create(True);
  try
    for Place in Places do
      PlaceMap.Add(Place.PlaceId, Place);

    AllocatedSum := 0;
    for Item in AManualItems do
    begin
      if Item.Amount <= 0 then
        Continue;

      if not PlaceMap.TryGetValue(Item.PlaceId, Place) then
        raise Exception.Create(MSG_INVALID_ENTITY_ID);

      TDeliveryValidator.ValidatePlaceSpace(Place.PlaceName, Item.Amount, Place.FreeCapacity);

      Inc(AllocatedSum, Item.Amount);
      AllocList.Add(TBatchAllocationEntity.Create(0, Item.PlaceId, Item.Amount));
    end;

    if AllocatedSum <> TotalAmount then
      raise Exception.CreateFmt(MSG_DELIVERY_ALLOC_MISMATCH, [AllocatedSum, TotalAmount]);

    var AllocArray := AllocList.ToArray;
    Result := PersistDelivery(Batch, AllocArray);
  finally
    PlaceMap.Free;
    AllocList.Free;
    Batch.Free;
  end;
end;

function TDeliveryService.PersistDelivery(const ABatch: TBatchEntity;
  const AAllocations: TArray<TBatchAllocationEntity>): Integer;
var
  NewBatchId: Integer;
begin
  NewBatchId := 0;
  FDbManager.ExecuteInTransaction(
    procedure
    var
      Alloc: TBatchAllocationEntity;
    begin
      NewBatchId := FDeliveryRepository.SaveBatchWithAllocations(ABatch, AAllocations);

      for Alloc in AAllocations do
      begin
        if Alloc.Amount > 0 then
          FStockMovementsService.LogDelivery(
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

