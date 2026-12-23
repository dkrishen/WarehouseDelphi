unit uGoodsService;

interface

uses
  System.SysUtils, uGoodItem, uGoodEntity, uGoodMapper, uGoodsRepository, uMessages,
  uGoodValidator, uGoodStockDto, uGoodLocationDto, uGoodLocationItem;

type
  TGoodsService = class
  public
    class function GetAllGoods: TArray<TGoodItem>;
    class function GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
    class function CreateGood(const AName, ACostText: string): Integer;
    class procedure UpdateGood(AId: Integer; const AName, ACostText: string);
    class procedure DeleteGood(AId: Integer);
    class function GetGoodLocations(AGoodId: Integer; AGroupByBatches: Boolean): TArray<TGoodLocationItem>;
  end;

implementation

function ParseCost(const ACostText: string): Currency;
begin
  var Normalized := ACostText.Trim.Replace('.', FormatSettings.DecimalSeparator)
                              .Replace(',', FormatSettings.DecimalSeparator);
  if not TryStrToCurr(Normalized, Result) then
    raise Exception.Create(MSG_GOOD_INVALID_COST);
end;

class function TGoodsService.GetAllGoods: TArray<TGoodItem>;
begin
  var Rows := TGoodsRepository.GetAllWithStock;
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
  Entity: TGoodEntity;
begin
  Entity := TGoodEntity.Create(AName, ParseCost(ACostText));
  try
    TGoodValidator.Validate(Entity);
    TGoodValidator.ValidateNameUnique(
      TGoodsRepository.ExistsByName(Entity.Name),
      Entity.Name
    );
    Result := TGoodsRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

class procedure TGoodsService.UpdateGood(AId: Integer; const AName, ACostText: string);
begin
  var Entity := TGoodEntity.Create(AName, ParseCost(ACostText), AId);
  try
    TGoodValidator.ValidateForUpdate(Entity);
    TGoodValidator.ValidateNameUnique(
      TGoodsRepository.ExistsByName(Entity.Name),
      Entity.Name
    );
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
  AGroupByBatches: Boolean): TArray<TGoodLocationItem>;
begin
  TGoodValidator.ValidateId(AGoodId);
  var Rows := TGoodsRepository.GetLocationsByGoodId(AGoodId, AGroupByBatches);
  Result := TGoodMapper.LocationRowsToItemArray(Rows);
end;
end.

