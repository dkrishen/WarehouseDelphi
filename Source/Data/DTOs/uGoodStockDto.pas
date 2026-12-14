unit uGoodStockDto;

interface

type
  TGoodStockRow = record
    Id: Integer;
    Name: string;
    Cost: Currency;
    TotalAmount: Integer;
  end;

  TGoodStockRowArray = TArray<TGoodStockRow>;

implementation

end.

