unit uGoodsService;

interface

uses
  System.SysUtils, uGoodItem, uGoodEntity, uGoodMapper, uGoodsRepository;

type
  TGoodsService = class
  public
    class function GetAllGoods: TGoodItemArray;
    class function GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
    class function CreateGood(const AName, ACostText: string): Integer;
    class procedure UpdateGood(AId: Integer; const AName, ACostText: string);
    class procedure DeleteGood(AId: Integer);
  end;

implementation

function ParseCost(const ACostText: string): Currency;
var
  Normalized: string;
begin
  Normalized := ACostText.Trim.Replace('.', FormatSettings.DecimalSeparator)
                              .Replace(',', FormatSettings.DecimalSeparator);
  if not TryStrToCurr(Normalized, Result) then
    raise Exception.Create('Incorrect cost format.');
end;

class function TGoodsService.GetAllGoods: TGoodItemArray;
var
  Entities: TGoodEntityArray;
begin
  Entities := TGoodsRepository.GetAll;
  Result := TGoodMapper.ToItemArray(Entities);
end;

class function TGoodsService.GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
var
  Entity: TGoodEntity;
begin
  Result := TGoodsRepository.GetById(AId, Entity);
  if Result then
    AItem := TGoodMapper.ToItem(Entity);
end;

class function TGoodsService.CreateGood(const AName, ACostText: string): Integer;
var
  Item: TGoodItem;
  Entity: TGoodEntity;
begin
  Item := TGoodItem.Create(AName, ParseCost(ACostText));
  Entity := TGoodMapper.ToEntity(Item);
  Result := TGoodsRepository.Add(Entity);
end;

class procedure TGoodsService.UpdateGood(AId: Integer; const AName, ACostText: string);
var
  Item: TGoodItem;
  Entity: TGoodEntity;
begin
  Item := TGoodItem.Create(AName, ParseCost(ACostText), AId);
  Entity := TGoodMapper.ToEntity(Item);
  TGoodsRepository.Update(Entity);
end;

class procedure TGoodsService.DeleteGood(AId: Integer);
begin
  TGoodsRepository.Delete(AId);
end;

end.

