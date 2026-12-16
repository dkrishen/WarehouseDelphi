unit uStockMovementMapper;

interface

uses
  uStockMovementDto, uStockMovementItem;

type
  TStockMovementMapper = class
  public
    class function ToItemArray(const ARows: TStockMovementRowArray): TStockMovementItemArray;
  end;

implementation

class function TStockMovementMapper.ToItemArray(
  const ARows: TStockMovementRowArray): TStockMovementItemArray;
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

end.

