unit uDeliveryModels;

interface

type
  TManualAllocationItem = record
    PlaceId: Integer;
    PlaceName: string;
    WarehouseName: string;
    FreeCapacity: Integer;
    Amount: Integer;
  end;

  TManualAllocationArray = TArray<TManualAllocationItem>;

implementation

end.

