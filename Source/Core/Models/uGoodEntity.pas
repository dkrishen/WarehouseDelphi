unit uGoodEntity;

interface

uses
  System.SysUtils;

type
  TGoodEntity = record
    Id: Integer;
    Name: string;
    Cost: Currency;
    class function Create(const AName: string; ACost: Currency; AId: Integer = 0): TGoodEntity; static;
    procedure Validate;
  end;

  TGoodEntityArray = TArray<TGoodEntity>;

implementation

class function TGoodEntity.Create(const AName: string; ACost: Currency; AId: Integer): TGoodEntity;
begin
  Result.Id := AId;
  Result.Name := AName.Trim;
  Result.Cost := ACost;
end;

procedure TGoodEntity.Validate;
begin
  if Name.Trim.IsEmpty then
    raise Exception.Create('The product name cannot be empty');
  if Cost < 0 then
    raise Exception.Create('The cost of the product must be greater than zero');
end;

end.

