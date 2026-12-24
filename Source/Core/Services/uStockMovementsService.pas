unit uStockMovementsService;

interface

uses
  System.SysUtils, uStockConstants, uStockMovementEntity, uStockMovementsRepository,
  uStockMovementItem, uStockMovementMapper, uStockMovementDto, uStockSnapshotItem, uStockSnapshotDto,
  uServiceInterfaces, uRepositoryInterfaces;

type
  TStockMovementsService = class(TInterfacedObject, IStockMovementsService)
  private
  FStockMovementsRepository: IStockMovementsRepository;
  public
    procedure LogDelivery(ABatchId, AGoodId, APlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ABatchNumber: string);
    procedure LogMovement(ABatchId, AGoodId, ASourcePlaceId, ADestPlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ASourcePlaceInfo, ADestPlaceInfo: string);
    procedure LogDispatch(ABatchId, AGoodId, APlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ABatchNumber: string; AIsFifo: Boolean);
    function GetHistory(const AOperationTypeFilter: string = ''): TArray<TStockMovementItem>;
    function GetStockSnapshotAt(ATargetDateTime: TDateTime;
      AGroupByGoodOnly: Boolean): TArray<TStockSnapshotItem>;
    constructor Create(const AStockMovementsRepository: IStockMovementsRepository);
  end;

implementation

constructor TStockMovementsService.Create(const AStockMovementsRepository: IStockMovementsRepository);
begin
  inherited Create;
  FStockMovementsRepository := AStockMovementsRepository;
end;

procedure TStockMovementsService.LogDelivery(ABatchId, AGoodId, APlaceId, AAmount: Integer;
  ATimestamp: TDateTime; const ABatchNumber: string);
var
  Entity: TStockMovementEntity;
begin
  if AAmount <= 0 then
    Exit;

  Entity := TStockMovementEntity.Create(
    OP_TYPE_DELIVERY,
    ABatchId,
    AGoodId,
    APlaceId,
    AAmount,
    ATimestamp,
    'Delivery ' + ABatchNumber
  );
  try
    FStockMovementsRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

function TStockMovementsService.GetHistory(
  const AOperationTypeFilter: string = ''): TArray<TStockMovementItem>;
begin
  var Rows := FStockMovementsRepository.GetHistory(AOperationTypeFilter);
  Result := TStockMovementMapper.ToItemArray(Rows);
end;

procedure TStockMovementsService.LogMovement(ABatchId, AGoodId,
  ASourcePlaceId, ADestPlaceId, AAmount: Integer; ATimestamp: TDateTime;
  const ASourcePlaceInfo, ADestPlaceInfo: string);
var
  OutEntity, InEntity: TStockMovementEntity;
begin
  if AAmount <= 0 then
    Exit;

  OutEntity := TStockMovementEntity.Create(
    OP_TYPE_MOVEMENT,
    ABatchId,
    AGoodId,
    ASourcePlaceId,
    -AAmount,
    ATimestamp,
    'Moved to ' + ADestPlaceInfo
  );
  try
    FStockMovementsRepository.Add(OutEntity);
  finally
    OutEntity.Free;
  end;

  InEntity := TStockMovementEntity.Create(
    OP_TYPE_MOVEMENT,
    ABatchId,
    AGoodId,
    ADestPlaceId,
    AAmount,
    ATimestamp,
    'Moved from ' + ASourcePlaceInfo
  );
  try
    FStockMovementsRepository.Add(InEntity);
  finally
    InEntity.Free;
  end;
end;

procedure TStockMovementsService.LogDispatch(ABatchId, AGoodId, APlaceId, AAmount: Integer;
  ATimestamp: TDateTime; const ABatchNumber: string; AIsFifo: Boolean);
var
  Entity: TStockMovementEntity;
  ModeText: string;
begin
  if AAmount <= 0 then
    Exit;

  if AIsFifo then
    ModeText := 'Dispatch (FIFO) ' + ABatchNumber
  else
    ModeText := 'Dispatch (Manual) ' + ABatchNumber;

  Entity := TStockMovementEntity.Create(
    OP_TYPE_DISPATCH,
    ABatchId,
    AGoodId,
    APlaceId,
    -AAmount,
    ATimestamp,
    ModeText
  );
  try
    FStockMovementsRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

function TStockMovementsService.GetStockSnapshotAt(
  ATargetDateTime: TDateTime; AGroupByGoodOnly: Boolean): TArray<TStockSnapshotItem>;
begin
  var Rows := FStockMovementsRepository.GetStockSnapshotAt(ATargetDateTime, AGroupByGoodOnly);
  Result := TStockMovementMapper.SnapshotRowsToItemArray(Rows);
end;

end.

