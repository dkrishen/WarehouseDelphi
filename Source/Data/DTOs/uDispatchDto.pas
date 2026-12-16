unit uDispatchDto;

interface

type
  TDispatchAllocationRow = record
    AllocationId: Integer;
    BatchId: Integer;
    BatchNumber: string;
    BatchCreatedAt: string;
    GoodId: Integer;
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceId: Integer;
    PlaceName: string;
    Amount: Integer;
  end;

  TDispatchAllocationRowArray = TArray<TDispatchAllocationRow>;

implementation

end.

