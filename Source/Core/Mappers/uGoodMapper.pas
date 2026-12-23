unit uGoodMapper;

interface

uses
  uGoodEntity, uGoodItem, uGoodStockDto, uGoodLocationDto, uGoodLocationItem;

type
  TGoodMapper = class
  public
    class function ToItem(const AEntity: TGoodEntity): TGoodItem;
    class function ToItemArray(const AEntities: TArray<TGoodEntity>; AFreeEntities: Boolean = True): TArray<TGoodItem>;
    class function ToEntity(const AItem: TGoodItem): TGoodEntity;
    class function StockRowsToItemArray(const ARows: TArray<TGoodStockRow>): TArray<TGoodItem>;
    class function LocationRowsToItemArray(const ARows: TArray<TGoodLocationRow>): TArray<TGoodLocationItem>;
  end;

implementation

class function TGoodMapper.ToItem(const AEntity: TGoodEntity): TGoodItem;
begin
  Result := Default(TGoodItem);
  if Assigned(AEntity) then
  begin
    Result.Id := AEntity.Id;
    Result.Name := AEntity.Name;
    Result.Cost := AEntity.Cost;
  end;
end;

class function TGoodMapper.ToItemArray(const AEntities: TArray<TGoodEntity>; AFreeEntities: Boolean): TArray<TGoodItem>;
var
  I: Integer;
begin
  try
    SetLength(Result, Length(AEntities));
    for I := 0 to High(AEntities) do
      Result[I] := ToItem(AEntities[I]);
  finally
    if AFreeEntities then
      for I := 0 to High(AEntities) do
        AEntities[I].Free;
  end;
end;

class function TGoodMapper.ToEntity(const AItem: TGoodItem): TGoodEntity;
begin
  Result := TGoodEntity.Create(AItem.Name, AItem.Cost, AItem.Id);
end;

class function TGoodMapper.StockRowsToItemArray(const ARows: TArray<TGoodStockRow>): TArray<TGoodItem>;
var
  I: Integer;
begin
  SetLength(Result, Length(ARows));
  for I := 0 to High(ARows) do
    Result[I] := TGoodItem.Create(ARows[I].Name, ARows[I].Cost, ARows[I].TotalAmount, ARows[I].Id);
end;

class function TGoodMapper.LocationRowsToItemArray(const ARows: TArray<TGoodLocationRow>): TArray<TGoodLocationItem>;
var
  I: Integer;
begin
  SetLength(Result, Length(ARows));
  for I := 0 to High(ARows) do
  begin
    Result[I].WarehouseId := ARows[I].WarehouseId;
    Result[I].WarehouseName := ARows[I].WarehouseName;
    Result[I].PlaceId := ARows[I].PlaceId;
    Result[I].PlaceName := ARows[I].PlaceName;
    Result[I].BatchId := ARows[I].BatchId;
    Result[I].Amount := ARows[I].Amount;
  end;
end;

end.

