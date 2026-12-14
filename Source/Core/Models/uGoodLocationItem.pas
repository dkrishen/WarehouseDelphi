unit uGoodLocationItem;

interface

type
  TGoodLocationItem = record
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceId: Integer;
    PlaceName: string;
    BatchId: Integer;
    Amount: Integer;
  end;

  TGoodLocationItemArray = TArray<TGoodLocationItem>;

implementation

end.

