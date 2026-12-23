unit uMovementMapper;

interface

uses
  uMovementDto, uMovementModels;

type
  TMovementMapper = class
  public
    class function ToItem(const ARow: TStockAllocationRow): TStockAllocationItem;
    class function ToItemArray(const ARows: TArray<TStockAllocationRow>): TArray<TStockAllocationItem>;
  end;

implementation

class function TMovementMapper.ToItem(const ARow: TStockAllocationRow): TStockAllocationItem;
begin
  Result.AllocationId := ARow.AllocationId;
  Result.BatchId := ARow.BatchId;
  Result.BatchNumber := ARow.BatchNumber;
  Result.GoodId := ARow.GoodId;
  Result.GoodName := ARow.GoodName;
  Result.WarehouseId := ARow.WarehouseId;
  Result.WarehouseName := ARow.WarehouseName;
  Result.PlaceId := ARow.PlaceId;
  Result.PlaceName := ARow.PlaceName;
  Result.Amount := ARow.Amount;
end;

class function TMovementMapper.ToItemArray(
  const ARows: TArray<TStockAllocationRow>): TArray<TStockAllocationItem>;
var
  I: Integer;
begin
  SetLength(Result, Length(ARows));
  for I := 0 to High(ARows) do
    Result[I] := ToItem(ARows[I]);
end;

end.

