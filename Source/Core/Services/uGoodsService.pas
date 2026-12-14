unit uGoodsService;

interface

uses
  System.SysUtils, uGoodItem, uGoodEntity, uGoodMapper, uGoodsRepository, uMessages,
  uGoodValidator, uGoodStockDto, uGoodLocationDto, uGoodLocationItem;

type
  TGoodsService = class
  public
    class function GetAllGoods: TGoodItemArray;
    class function GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
    class function CreateGood(const AName, ACostText: string): Integer;
    class procedure UpdateGood(AId: Integer; const AName, ACostText: string);
    class procedure DeleteGood(AId: Integer);
    class function GetGoodLocations(AGoodId: Integer; AGroupByBatches: Boolean): TGoodLocationItemArray;
  end;

implementation

function ParseCost(const ACostText: string): Currency;
var
  Normalized: string;
begin
  Normalized := ACostText.Trim.Replace('.', FormatSettings.DecimalSeparator)
                              .Replace(',', FormatSettings.DecimalSeparator);
  if not TryStrToCurr(Normalized, Result) then
    raise Exception.Create(MSG_GOOD_INVALID_COST);
end;

class function TGoodsService.GetAllGoods: TGoodItemArray;
var
  Rows: TGoodStockRowArray;
begin
  Rows := TGoodsRepository.GetAllWithStock;
  Result := TGoodMapper.StockRowsToItemArray(Rows);
end;

class function TGoodsService.GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
var
  Entity: TGoodEntity;
begin
  AItem := Default(TGoodItem);
  Result := TGoodsRepository.GetById(AId, Entity);
  if Result then
  begin
    try
      AItem := TGoodMapper.ToItem(Entity);
    finally
      Entity.Free;
    end;
  end;
end;

class function TGoodsService.CreateGood(const AName, ACostText: string): Integer;
var
  Item: TGoodItem;
  Entity: TGoodEntity;
begin
  Item := TGoodItem.Create(AName, ParseCost(ACostText));
  Entity := TGoodMapper.ToEntity(Item);
  try
    TGoodValidator.Validate(Entity);
    Result := TGoodsRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

class procedure TGoodsService.UpdateGood(AId: Integer; const AName, ACostText: string);
var
  Item: TGoodItem;
  Entity: TGoodEntity;
begin
  Item := TGoodItem.Create(AName, ParseCost(ACostText), AId);
  Entity := TGoodMapper.ToEntity(Item);
  try
    TGoodValidator.ValidateForUpdate(Entity);
    TGoodsRepository.Update(Entity);
  finally
    Entity.Free;
  end;
end;

class procedure TGoodsService.DeleteGood(AId: Integer);
begin
  TGoodValidator.ValidateId(AId);
  TGoodsRepository.Delete(AId);
end;

class function TGoodsService.GetGoodLocations(AGoodId: Integer;
  AGroupByBatches: Boolean): TGoodLocationItemArray;
var
  Rows: TGoodLocationRowArray;
begin
  TGoodValidator.ValidateId(AGoodId);
  Rows := TGoodsRepository.GetLocationsByGoodId(AGoodId, AGroupByBatches);
  Result := TGoodMapper.LocationRowsToItemArray(Rows);
end;
end.

