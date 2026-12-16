unit uStockSnapshotDto;

interface

type
  TStockSnapshotRow = record
    GoodId: Integer;
    GoodName: string;
    UnitCost: Currency;
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceId: Integer;
    PlaceName: string;
    Amount: Integer;
  end;

  TStockSnapshotRowArray = TArray<TStockSnapshotRow>;

implementation

end.

