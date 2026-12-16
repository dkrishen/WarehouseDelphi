unit uStockSnapshotItem;

interface

type
  TStockSnapshotItem = record
    GoodId: Integer;
    GoodName: string;
    UnitCost: Currency;
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceId: Integer;
    PlaceName: string;
    Amount: Integer;
    function TotalCost: Currency;
  end;

  TStockSnapshotItemArray = TArray<TStockSnapshotItem>;

implementation

function TStockSnapshotItem.TotalCost: Currency;
begin
  Result := UnitCost * Amount;
end;

end.

