unit uGoodItem;

interface

uses
  System.SysUtils;

type
  TGoodItem = record
    Id: Integer;
    Name: string;
    Cost: Currency;
    Amount: Integer;
    class function Create(const AName: string; ACost: Currency;
      AAmount: Integer = 0; AId: Integer = 0): TGoodItem; static;
    function TotalCost: Currency;
  end;

  TGoodItemArray = TArray<TGoodItem>;

implementation

class function TGoodItem.Create(const AName: string; ACost: Currency;
  AAmount: Integer; AId: Integer): TGoodItem;
begin
  Result.Id := AId;
  Result.Name := AName.Trim;
  Result.Cost := ACost;
  Result.Amount := AAmount;
end;

function TGoodItem.TotalCost: Currency;
begin
  Result := Cost * Amount;
end;

end.

