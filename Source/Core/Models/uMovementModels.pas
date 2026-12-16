unit uMovementModels;

interface

type
  TStockAllocationItem = record
    AllocationId: Integer;
    BatchId: Integer;
    BatchNumber: string;
    GoodId: Integer;
    GoodName: string;
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceId: Integer;
    PlaceName: string;
    Amount: Integer;
  end;

  TStockAllocationItemArray = TArray<TStockAllocationItem>;

implementation

end.

