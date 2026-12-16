unit uMovementService;

interface

uses
  System.SysUtils, uDbConnection, uMovementDto, uMovementModels, uMovementMapper,
  uMovementRepository, uMovementValidator, uDeliveryRepository,
  uStockMovementsService, uMessages;

type
  TMovementService = class
  private
    class function ParseAmount(const AAmountText: string): Integer;
  public
    class function GetAvailableStock(AWarehouseId: Integer = 0): TStockAllocationItemArray;
    class procedure MoveGoods(ASourceAllocationId, ADestPlaceId: Integer; const AMoveAmountText: string);
  end;

implementation

class function TMovementService.ParseAmount(const AAmountText: string): Integer;
begin
  if not TryStrToInt(AAmountText.Trim, Result) then
    raise Exception.Create(MSG_MOVEMENT_AMOUNT_FORMAT);
end;

class function TMovementService.GetAvailableStock(AWarehouseId: Integer): TStockAllocationItemArray;
var
  Rows: TStockAllocationRowArray;
begin
  Rows := TMovementRepository.GetAvailableAllocations(AWarehouseId);
  Result := TMovementMapper.ToItemArray(Rows);
end;

class procedure TMovementService.MoveGoods(ASourceAllocationId, ADestPlaceId: Integer;
  const AMoveAmountText: string);
var
  MoveAmount: Integer;
  SourceAlloc: TStockAllocationRow;
  AllPlaces: TPlaceAvailabilityArray;
  P, DestPlace: TPlaceAvailability;
  DestFound: Boolean;
  MoveTime: TDateTime;
  SourceInfo, DestInfo: string;
begin
  MoveAmount := ParseAmount(AMoveAmountText);

  if not TMovementRepository.GetAllocationById(ASourceAllocationId, SourceAlloc) then
    raise Exception.Create(MSG_MOVEMENT_INVALID_SOURCE);

  AllPlaces := TDeliveryRepository.GetPlacesAvailability(0);
  DestFound := False;
  for P in AllPlaces do
    if P.PlaceId = ADestPlaceId then
    begin
      DestPlace := P;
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

  TDbManager.ExecuteInTransaction(
    procedure
    begin
      TMovementRepository.MoveAllocation(
        ASourceAllocationId,
        SourceAlloc.BatchId,
        ADestPlaceId,
        MoveAmount
      );

      TStockMovementsService.LogMovement(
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

