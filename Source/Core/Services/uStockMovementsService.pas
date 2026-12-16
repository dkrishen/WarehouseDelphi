unit uStockMovementsService;

interface

uses
  System.SysUtils, uStockConstants, uStockMovementEntity, uStockMovementsRepository,
  uStockMovementItem, uStockMovementMapper, uStockMovementDto, uStockSnapshotItem, uStockSnapshotDto;

type
  TStockMovementsService = class
  public
    class procedure LogDelivery(ABatchId, AGoodId, APlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ABatchNumber: string);
    class procedure LogMovement(ABatchId, AGoodId, ASourcePlaceId, ADestPlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ASourcePlaceInfo, ADestPlaceInfo: string);
    class procedure LogDispatch(ABatchId, AGoodId, APlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ABatchNumber: string; AIsFifo: Boolean);
    class function GetHistory(const AOperationTypeFilter: string = ''): TStockMovementItemArray;
    class function GetStockSnapshotAt(ATargetDateTime: TDateTime;
      AGroupByGoodOnly: Boolean): TStockSnapshotItemArray;
  end;

implementation

class procedure TStockMovementsService.LogDelivery(ABatchId, AGoodId, APlaceId, AAmount: Integer;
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
    TStockMovementsRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

class function TStockMovementsService.GetHistory(
  const AOperationTypeFilter: string = ''): TStockMovementItemArray;
var
  Rows: TStockMovementRowArray;
begin
  Rows := TStockMovementsRepository.GetHistory(AOperationTypeFilter);
  Result := TStockMovementMapper.ToItemArray(Rows);
end;

class procedure TStockMovementsService.LogMovement(ABatchId, AGoodId,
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
    TStockMovementsRepository.Add(OutEntity);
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
    TStockMovementsRepository.Add(InEntity);
  finally
    InEntity.Free;
  end;
end;

class procedure TStockMovementsService.LogDispatch(ABatchId, AGoodId, APlaceId, AAmount: Integer;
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
    TStockMovementsRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

class function TStockMovementsService.GetStockSnapshotAt(
  ATargetDateTime: TDateTime; AGroupByGoodOnly: Boolean): TStockSnapshotItemArray;
var
  Rows: TStockSnapshotRowArray;
begin
  Rows := TStockMovementsRepository.GetStockSnapshotAt(ATargetDateTime, AGroupByGoodOnly);
  Result := TStockMovementMapper.SnapshotRowsToItemArray(Rows);
end;

end.

