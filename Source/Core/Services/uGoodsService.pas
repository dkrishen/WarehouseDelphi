unit uGoodsService;

interface

uses
  System.SysUtils, uGoodItem, uGoodEntity, uGoodMapper, uGoodsRepository, uMessages,
  uGoodValidator, uGoodStockDto, uGoodLocationDto, uGoodLocationItem, uServiceInterfaces, uRepositoryInterfaces;

type
  TGoodsService = class(TInterfacedObject, IGoodsService)
  private
    FGoodsRepository: IGoodsRepository;
  public
    function GetAllGoods: TArray<TGoodItem>;
    function GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
    function CreateGood(const AName, ACostText: string): Integer;
    procedure UpdateGood(AId: Integer; const AName, ACostText: string);
    procedure DeleteGood(AId: Integer);
    function GetGoodLocations(AGoodId: Integer; AGroupByBatches: Boolean): TArray<TGoodLocationItem>;
    constructor Create(const AGoodsRepository: IGoodsRepository);
  end;

implementation

constructor TGoodsService.Create(const AGoodsRepository: IGoodsRepository);
begin
  inherited Create;
  FGoodsRepository := AGoodsRepository;
end;

function ParseCost(const ACostText: string): Currency;
begin
  var Normalized := ACostText.Trim.Replace('.', FormatSettings.DecimalSeparator)
                              .Replace(',', FormatSettings.DecimalSeparator);
  if not TryStrToCurr(Normalized, Result) then
    raise Exception.Create(MSG_GOOD_INVALID_COST);
end;

function TGoodsService.GetAllGoods: TArray<TGoodItem>;
begin
  var Rows := FGoodsRepository.GetAllWithStock;
  Result := TGoodMapper.StockRowsToItemArray(Rows);
end;

function TGoodsService.GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
var
  Entity: TGoodEntity;
begin
  AItem := Default(TGoodItem);
  Result := FGoodsRepository.GetById(AId, Entity);
  if Result then
  begin
    try
      AItem := TGoodMapper.ToItem(Entity);
    finally
      Entity.Free;
    end;
  end;
end;

function TGoodsService.CreateGood(const AName, ACostText: string): Integer;
var
  Entity: TGoodEntity;
begin
  Entity := TGoodEntity.Create(AName, ParseCost(ACostText));
  try
    TGoodValidator.Validate(Entity);
    TGoodValidator.ValidateNameUnique(
      FGoodsRepository.ExistsByName(Entity.Name),
      Entity.Name
    );
    Result := FGoodsRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

procedure TGoodsService.UpdateGood(AId: Integer; const AName, ACostText: string);
begin
  var Entity := TGoodEntity.Create(AName, ParseCost(ACostText), AId);
  try
    TGoodValidator.ValidateForUpdate(Entity);
    TGoodValidator.ValidateNameUnique(
      FGoodsRepository.ExistsByName(Entity.Name, Entity.Id),
      Entity.Name
    );
    FGoodsRepository.Update(Entity);
  finally
    Entity.Free;
  end;
end;

procedure TGoodsService.DeleteGood(AId: Integer);
begin
  TGoodValidator.ValidateId(AId);
  FGoodsRepository.Delete(AId);
end;

function TGoodsService.GetGoodLocations(AGoodId: Integer;
  AGroupByBatches: Boolean): TArray<TGoodLocationItem>;
begin
  TGoodValidator.ValidateId(AGoodId);
  var Rows := FGoodsRepository.GetLocationsByGoodId(AGoodId, AGroupByBatches);
  Result := TGoodMapper.LocationRowsToItemArray(Rows);
end;
end.

