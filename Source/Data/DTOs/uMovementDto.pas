unit uMovementDto;

interface

type
  TStockAllocationRow = record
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

implementation

end.

