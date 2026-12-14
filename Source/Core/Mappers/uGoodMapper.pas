unit uGoodMapper;

interface

uses
  uGoodEntity, uGoodItem;

type
  TGoodMapper = class
  public
    class function ToItem(const AEntity: TGoodEntity): TGoodItem;
    class function ToItemArray(const AEntities: TGoodEntityArray): TGoodItemArray;
    class function ToEntity(const AItem: TGoodItem): TGoodEntity;
  end;

implementation

class function TGoodMapper.ToItem(const AEntity: TGoodEntity): TGoodItem;
begin
  Result.Id := AEntity.Id;
  Result.Name := AEntity.Name;
  Result.Cost := AEntity.Cost;
end;

class function TGoodMapper.ToItemArray(const AEntities: TGoodEntityArray): TGoodItemArray;
var
  I: Integer;
begin
  SetLength(Result, Length(AEntities));
  for I := 0 to High(AEntities) do
    Result[I] := ToItem(AEntities[I]);
end;

class function TGoodMapper.ToEntity(const AItem: TGoodItem): TGoodEntity;
begin
  Result.Id := AItem.Id;
  Result.Name := AItem.Name;
  Result.Cost := AItem.Cost;
end;

end.

