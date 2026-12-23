unit uWarehousesService;

interface

uses
  System.SysUtils, uWarehouseItem, uWarehouseEntity, uWarehouseMapper,
  uWarehousesRepository, uPlacesRepository, uWarehouseValidator, uMessages;

type
  TWarehousesService = class
  public
    class function GetAllWarehouses: TArray<TWarehouseItem>;
    class function GetWarehouseById(AId: Integer; out AItem: TWarehouseItem): Boolean;
    class function CreateWarehouse(const AName, ACapacityText: string): Integer;
    class procedure UpdateWarehouse(AId: Integer; const AName, ACapacityText: string);
    class procedure DeleteWarehouse(AId: Integer);
  end;

implementation

function ParseCapacity(const ACapacityText: string): Integer;
begin
  if not TryStrToInt(ACapacityText.Trim, Result) then
    raise Exception.Create(MSG_WAREHOUSE_CAPACITY_FORMAT);
end;

class function TWarehousesService.GetAllWarehouses: TArray<TWarehouseItem>;
var
  Entities: TArray<TWarehouseEntity>;
begin
  Entities := TWarehousesRepository.GetAll;
  Result := TWarehouseMapper.ToItemArray(Entities, True);
end;

class function TWarehousesService.GetWarehouseById(AId: Integer; out AItem: TWarehouseItem): Boolean;
var
  Entity: TWarehouseEntity;
begin
  AItem := Default(TWarehouseItem);
  Result := TWarehousesRepository.GetById(AId, Entity);
  if Result then
  begin
    try
      AItem := TWarehouseMapper.ToItem(Entity);
    finally
      Entity.Free;
    end;
  end;
end;

class function TWarehousesService.CreateWarehouse(const AName, ACapacityText: string): Integer;
var
  Item: TWarehouseItem;
  Entity: TWarehouseEntity;
begin
  Item := TWarehouseItem.Create(AName, ParseCapacity(ACapacityText));
  Entity := TWarehouseMapper.ToEntity(Item);
  try
    TWarehouseValidator.Validate(Entity);
    TWarehouseValidator.ValidateNameUnique(
      TWarehousesRepository.ExistsByName(Entity.Name),
      Entity.Name
    );

    Result := TWarehousesRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

class procedure TWarehousesService.UpdateWarehouse(AId: Integer; const AName, ACapacityText: string);
var
  Item: TWarehouseItem;
  Entity: TWarehouseEntity;
  UsedPlacesCapacity: Integer;
begin
  Item := TWarehouseItem.Create(AName, ParseCapacity(ACapacityText), AId);
  Entity := TWarehouseMapper.ToEntity(Item);
  try
    TWarehouseValidator.ValidateForUpdate(Entity);
    TWarehouseValidator.ValidateNameUnique(
      TWarehousesRepository.ExistsByName(Entity.Name, AId),
      Entity.Name
    );

    UsedPlacesCapacity := TPlacesRepository.GetTotalCapacityByWarehouse(AId);
    TWarehouseValidator.ValidateCapacityNotLessThanPlaces(Entity.Capacity, UsedPlacesCapacity);

    TWarehousesRepository.Update(Entity);
  finally
    Entity.Free;
  end;
end;

class procedure TWarehousesService.DeleteWarehouse(AId: Integer);
var
  StoredAmount: Integer;
begin
  TWarehouseValidator.ValidateId(AId);

  StoredAmount := TWarehousesRepository.GetStoredGoodsAmount(AId);
  TWarehouseValidator.ValidateCanDelete(StoredAmount);

  TPlacesRepository.DeleteByWarehouseId(AId);
  TWarehousesRepository.Delete(AId);
end;

end.

