unit uDispatchModels;

interface

type
  TBatchFilterItem = record
    BatchId: Integer;
    BatchNumber: string;
    CreatedAt: string;
  end;

  TBatchFilterArray = TArray<TBatchFilterItem>;

  TManualDispatchItem = record
    AllocationId: Integer;
    BatchId: Integer;
    BatchNumber: string;
    BatchCreatedAt: string;
    WarehouseName: string;
    PlaceId: Integer;
    PlaceName: string;
    AvailableAmount: Integer;
    DispatchAmount: Integer;
  end;

  TManualDispatchArray = TArray<TManualDispatchItem>;

implementation

end.

