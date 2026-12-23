unit uPlaceMapper;

interface

uses
  uPlaceEntity, uPlaceItem;

type
  TPlaceMapper = class
  public
    class function ToItem(const AEntity: TPlaceEntity): TPlaceItem;
    class function ToItemArray(const AEntities: TArray<TPlaceEntity>; AFreeEntities: Boolean = True): TArray<TPlaceItem>;
    class function ToEntity(const AItem: TPlaceItem): TPlaceEntity;
  end;

implementation

class function TPlaceMapper.ToItem(const AEntity: TPlaceEntity): TPlaceItem;
begin
  Result := Default(TPlaceItem);
  if Assigned(AEntity) then
  begin
    Result.Id := AEntity.Id;
    Result.WarehouseId := AEntity.WarehouseId;
    Result.Name := AEntity.Name;
    Result.Capacity := AEntity.Capacity;
  end;
end;

class function TPlaceMapper.ToItemArray(const AEntities: TArray<TPlaceEntity>; AFreeEntities: Boolean): TArray<TPlaceItem>;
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

class function TPlaceMapper.ToEntity(const AItem: TPlaceItem): TPlaceEntity;
begin
  Result := TPlaceEntity.Create(AItem.WarehouseId, AItem.Name, AItem.Capacity, AItem.Id);
end;

end.

