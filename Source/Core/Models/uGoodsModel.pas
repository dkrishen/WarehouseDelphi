unit uGoodsModel;

interface

uses
  System.SysUtils, System.Generics.Collections;

type
  TGoodItem = record
    Id: Integer;
    Name: string;
    Cost: Currency;
  end;

  TGoodsArray = TArray<TGoodItem>;

  TGoodsRepository = class
  private
    class var FItems: TList<TGoodItem>;
    class var FNextId: Integer;
    class constructor Create;
    class destructor Destroy;
  public
    class function GetAll: TGoodsArray;
    class procedure Add(const AName: string; ACost: Currency);
    class procedure Update(AId: Integer; const AName: string; ACost: Currency);
    class procedure Delete(AId: Integer);
  end;

implementation

class constructor TGoodsRepository.Create;
begin
  FItems := TList<TGoodItem>.Create;
  FNextId := 1;

  Add('laptop', 2450.00);
  Add('mouse', 85.50);
  Add('monitor', 920.00);
end;

class destructor TGoodsRepository.Destroy;
begin
  FItems.Free;
  inherited;
end;

class function TGoodsRepository.GetAll: TGoodsArray;
begin
  Result := FItems.ToArray;
end;

class procedure TGoodsRepository.Add(const AName: string; ACost: Currency);
var
  Item: TGoodItem;
begin
  Item.Id := FNextId;
  Inc(FNextId);
  Item.Name := AName;
  Item.Cost := ACost;
  FItems.Add(Item);
end;

class procedure TGoodsRepository.Update(AId: Integer; const AName: string; ACost: Currency);
var
  I: Integer;
  Item: TGoodItem;
begin
  for I := 0 to FItems.Count - 1 do
  begin
    if FItems[I].Id = AId then
    begin
      Item := FItems[I];
      Item.Name := AName;
      Item.Cost := ACost;
      FItems[I] := Item;
      Exit;
    end;
  end;
end;

class procedure TGoodsRepository.Delete(AId: Integer);
var
  I: Integer;
begin
  for I := 0 to FItems.Count - 1 do
  begin
    if FItems[I].Id = AId then
    begin
      FItems.Delete(I);
      Exit;
    end;
  end;
end;

end.

