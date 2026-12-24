unit uMovementService;

interface

uses
  System.SysUtils, uDbConnection, uMovementDto, uMovementModels, uMovementMapper,
  uMovementRepository, uMovementValidator, uDeliveryRepository, uServiceInterfaces,
  uStockMovementsService, uMessages, uPlaceAvailabilityDto, uRepositoryInterfaces;

type
  TMovementService = class(TInterfacedObject, IMovementService)
  private
    FMovementRepository: IMovementRepository;
    FDbManager: IDbManager;
    FStockmovementsService: IStockMovementsService;
    FDeliveryRepository: IDeliveryRepository;
    function ParseAmount(const AAmountText: string): Integer;
  public
    function GetAvailableStock(AWarehouseId: Integer = 0): TArray<TStockAllocationItem>;
    procedure MoveGoods(ASourceAllocationId, ADestPlaceId: Integer; const AMoveAmountText: string);
    constructor Create(const AMovementRepository: IMovementRepository; const ADeliveryRepository: IDeliveryRepository;
      const ADbManager: IDbManager; const AStockMovementsService: IStockMovementsService);
  end;

implementation

constructor TMovementService.Create(const AMovementRepository: IMovementRepository; const ADeliveryRepository: IDeliveryRepository;
  const ADbManager: IDbManager; const AStockMovementsService: IStockMovementsService);
begin
  inherited Create;
  FMovementRepository := AMovementRepository;
  FDeliveryRepository := ADeliveryRepository;
  FDbManager := ADbManager;
  FStockMovementsService := AStockMovementsService;
end;

function TMovementService.ParseAmount(const AAmountText: string): Integer;
begin
  if not TryStrToInt(AAmountText.Trim, Result) then
    raise Exception.Create(MSG_MOVEMENT_AMOUNT_FORMAT);
end;

function TMovementService.GetAvailableStock(AWarehouseId: Integer): TArray<TStockAllocationItem>;
begin
  var Rows := FMovementRepository.GetAvailableAllocations(AWarehouseId);
  Result := TMovementMapper.ToItemArray(Rows);
end;

procedure TMovementService.MoveGoods(ASourceAllocationId, ADestPlaceId: Integer;
  const AMoveAmountText: string);
var
  MoveAmount: Integer;
  SourceAlloc: TStockAllocationRow;
  AllPlaces: TArray<TPlaceAvailabilityDto>;
  Place, DestPlace: TPlaceAvailabilityDto;
  DestFound: Boolean;
  MoveTime: TDateTime;
  SourceInfo, DestInfo: string;
begin
  MoveAmount := ParseAmount(AMoveAmountText);

  if not FMovementRepository.GetAllocationById(ASourceAllocationId, SourceAlloc) then
    raise Exception.Create(MSG_MOVEMENT_INVALID_SOURCE);

  AllPlaces := FDeliveryRepository.GetPlacesAvailability(0);
  DestFound := False;
  for Place in AllPlaces do
    if Place.PlaceId = ADestPlaceId then
    begin
      DestPlace := Place;
      DestFound := True;
      Break;
    end;

  if not DestFound then
    raise Exception.Create(MSG_MOVEMENT_INVALID_DEST);

  TMovementValidator.ValidateMoveParams(
    ASourceAllocationId,
    SourceAlloc.PlaceId,
    ADestPlaceId,
    MoveAmount,
    SourceAlloc.Amount,
    DestPlace.FreeCapacity,
    DestPlace.PlaceName
  );

  MoveTime := Now;
  SourceInfo := Format('%s / %s', [SourceAlloc.WarehouseName, SourceAlloc.PlaceName]);
  DestInfo := Format('%s / %s', [DestPlace.WarehouseName, DestPlace.PlaceName]);

  FDbManager.ExecuteInTransaction(
    procedure
    begin
      FMovementRepository.MoveAllocation(
        ASourceAllocationId,
        SourceAlloc.BatchId,
        ADestPlaceId,
        MoveAmount
      );

      FStockMovementsService.LogMovement(
        SourceAlloc.BatchId,
        SourceAlloc.GoodId,
        SourceAlloc.PlaceId,
        ADestPlaceId,
        MoveAmount,
        MoveTime,
        SourceInfo,
        DestInfo
      );
    end
  );
end;

end.

