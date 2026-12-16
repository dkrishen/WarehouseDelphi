unit uStockMovementsService;

interface

uses
  System.SysUtils, uStockConstants, uStockMovementEntity, uStockMovementsRepository,
  uStockMovementItem, uStockMovementMapper, uStockMovementDto;

type
  TStockMovementsService = class
  public
    class procedure LogDelivery(ABatchId, AGoodId, APlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ABatchNumber: string);
  class function GetHistory(const AOperationTypeFilter: string = ''): TStockMovementItemArray;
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

end.

