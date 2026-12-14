unit uGoodLocationDto;

interface

type
  TGoodLocationRow = record
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceId: Integer;
    PlaceName: string;
    BatchId: Integer;
    Amount: Integer;
  end;

  TGoodLocationRowArray = TArray<TGoodLocationRow>;

implementation

end.

