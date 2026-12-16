unit uStockMovementItem;

interface

uses
  System.SysUtils;

type
  TStockMovementItem = record
    Id: Integer;
    CreatedAt: string;
    OperationType: string;
    BatchNumber: string;
    GoodName: string;
    WarehouseName: string;
    PlaceName: string;
    DeltaAmount: Integer;
    Note: string;
    function FormattedDelta: string;
  end;

  TStockMovementItemArray = TArray<TStockMovementItem>;

implementation

function TStockMovementItem.FormattedDelta: string;
begin
  if DeltaAmount > 0 then
    Result := '+' + IntToStr(DeltaAmount)
  else
    Result := IntToStr(DeltaAmount);
end;

end.

