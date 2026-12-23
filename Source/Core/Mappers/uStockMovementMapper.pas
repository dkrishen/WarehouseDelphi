unit uStockMovementMapper;

interface

uses
  uStockMovementDto, uStockMovementItem, uStockSnapshotDto, uStockSnapshotItem;

type
  TStockMovementMapper = class
  public
    class function ToItemArray(const ARows: TArray<TStockMovementRow>): TArray<TStockMovementItem>;
    class function SnapshotRowsToItemArray(const ARows: TArray<TStockSnapshotRow>): TArray<TStockSnapshotItem>;
  end;

implementation

class function TStockMovementMapper.ToItemArray(
  const ARows: TArray<TStockMovementRow>): TArray<TStockMovementItem>;
var
  I: Integer;
begin
  SetLength(Result, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    Result[I].Id := ARows[I].Id;
    Result[I].CreatedAt := ARows[I].CreatedAt;
    Result[I].OperationType := ARows[I].OperationType;
    Result[I].BatchNumber := ARows[I].BatchNumber;
    Result[I].GoodName := ARows[I].GoodName;
    Result[I].WarehouseName := ARows[I].WarehouseName;
    Result[I].PlaceName := ARows[I].PlaceName;
    Result[I].DeltaAmount := ARows[I].DeltaAmount;
    Result[I].Note := ARows[I].Note;
  end;
end;

class function TStockMovementMapper.SnapshotRowsToItemArray(
  const ARows: TArray<TStockSnapshotRow>): TArray<TStockSnapshotItem>;
var
  I: Integer;
begin
  SetLength(Result, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    Result[I].GoodId := ARows[I].GoodId;
    Result[I].GoodName := ARows[I].GoodName;
    Result[I].UnitCost := ARows[I].UnitCost;
    Result[I].WarehouseId := ARows[I].WarehouseId;
    Result[I].WarehouseName := ARows[I].WarehouseName;
    Result[I].PlaceId := ARows[I].PlaceId;
    Result[I].PlaceName := ARows[I].PlaceName;
    Result[I].Amount := ARows[I].Amount;
  end;
end;

end.

