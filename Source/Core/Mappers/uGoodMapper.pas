unit uGoodMapper;

interface

uses
  uGoodEntity, uGoodItem;

type
  TGoodMapper = class
  public
    class function ToItem(const AEntity: TGoodEntity): TGoodItem;
    class function ToItemArray(const AEntities: TGoodEntityArray; AFreeEntities: Boolean = True): TGoodItemArray;
    class function ToEntity(const AItem: TGoodItem): TGoodEntity;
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

class function TGoodMapper.ToItemArray(const AEntities: TGoodEntityArray; AFreeEntities: Boolean): TGoodItemArray;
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

end.

