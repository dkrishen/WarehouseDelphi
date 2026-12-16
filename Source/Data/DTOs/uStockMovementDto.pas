unit uStockMovementDto;

interface

type
  TStockMovementRow = record
    Id: Integer;
    CreatedAt: string;
    OperationType: string;
    BatchNumber: string;
    GoodName: string;
    WarehouseName: string;
    PlaceName: string;
    DeltaAmount: Integer;
    Note: string;
  end;

  TStockMovementRowArray = TArray<TStockMovementRow>;

implementation

end.

