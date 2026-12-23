unit uWarehouseMapper;

interface

uses
  uWarehouseEntity, uWarehouseItem;

type
  TWarehouseMapper = class
  public
    class function ToItem(const AEntity: TWarehouseEntity): TWarehouseItem;
    class function ToItemArray(const AEntities: TArray<TWarehouseEntity>; AFreeEntities: Boolean = True): TArray<TWarehouseItem>;
    class function ToEntity(const AItem: TWarehouseItem): TWarehouseEntity;
  end;

implementation

class function TWarehouseMapper.ToItem(const AEntity: TWarehouseEntity): TWarehouseItem;
begin
  Result := Default(TWarehouseItem);
  if Assigned(AEntity) then
  begin
    Result.Id := AEntity.Id;
    Result.Name := AEntity.Name;
    Result.Capacity := AEntity.Capacity;
  end;
end;

class function TWarehouseMapper.ToItemArray(const AEntities: TArray<TWarehouseEntity>; AFreeEntities: Boolean): TArray<TWarehouseItem>;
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

class function TWarehouseMapper.ToEntity(const AItem: TWarehouseItem): TWarehouseEntity;
begin
  Result := TWarehouseEntity.Create(AItem.Name, AItem.Capacity, AItem.Id);
end;

end.

