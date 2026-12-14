unit uGoodItem;

interface

uses
  System.SysUtils;

type
  TGoodItem = record
    Id: Integer;
    Name: string;
    Cost: Currency;
    class function Create(const AName: string; ACost: Currency; AId: Integer = 0): TGoodItem; static;
    function FormattedCost: string;
  end;

  TGoodItemArray = TArray<TGoodItem>;

implementation

class function TGoodItem.Create(const AName: string; ACost: Currency; AId: Integer): TGoodItem;
begin
  Result.Id := AId;
  Result.Name := AName.Trim;
  Result.Cost := ACost;
end;

function TGoodItem.FormattedCost: string;
begin
  Result := FormatFloat('#,##0.00', Cost);
end;

end.

