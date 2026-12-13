unit uGoodsModel;

interface

uses
  System.SysUtils;

type
  TGoodItem = record
    Id: Integer;
    Name: string;
    Cost: Currency;
  end;

  TGoodsArray = TArray<TGoodItem>;

  TGoodsRepository = class
  public
    class function GetTestGoods: TGoodsArray;
  end;

implementation

class function TGoodsRepository.GetTestGoods: TGoodsArray;
begin
  SetLength(Result, 3);

  Result[0].Id := 1;
  Result[0].Name := 'laptop';
  Result[0].Cost := 2450.00;

  Result[1].Id := 2;
  Result[1].Name := 'mouse';
  Result[1].Cost := 85.50;

  Result[2].Id := 3;
  Result[2].Name := 'monitor';
  Result[2].Cost := 920.00;
end;

end.

