unit uPlacesService;

interface

uses
  System.SysUtils, uPlaceItem, uPlaceEntity, uPlaceMapper,
  uPlacesRepository, uPlaceValidator, uWarehousesRepository, uWarehouseEntity, uMessages;

type
  TPlacesService = class
  private
    class procedure CheckWarehouseCapacityLimit(AWarehouseId, ANewPlaceCapacity, AExcludePlaceId: Integer);
  public
    class function GetPlacesByWarehouse(AWarehouseId: Integer): TArray<TPlaceItem>;
    class function GetUsedCapacity(AWarehouseId: Integer): Integer;
    class function CreatePlace(AWarehouseId: Integer; const AName, ACapacityText: string): Integer;
    class procedure UpdatePlace(AId, AWarehouseId: Integer; const AName, ACapacityText: string);
    class procedure DeletePlace(AId: Integer);
  end;

implementation

function ParseCapacity(const ACapacityText: string): Integer;
begin
  if not TryStrToInt(ACapacityText.Trim, Result) then
    raise Exception.Create(MSG_PLACE_CAPACITY_FORMAT);
end;

class procedure TPlacesService.CheckWarehouseCapacityLimit(AWarehouseId, ANewPlaceCapacity,
  AExcludePlaceId: Integer);
var
  Warehouse: TWarehouseEntity;
  OtherPlacesSum: Integer;
begin
  if not TWarehousesRepository.GetById(AWarehouseId, Warehouse) then
    raise Exception.Create(MSG_PLACE_INVALID_WAREHOUSE_ID);

  try
    OtherPlacesSum := TPlacesRepository.GetTotalCapacityByWarehouse(AWarehouseId, AExcludePlaceId);
    TPlaceValidator.ValidateCapacityLimit(OtherPlacesSum + ANewPlaceCapacity, Warehouse.Capacity);
  finally
    Warehouse.Free;
  end;
end;

class function TPlacesService.GetPlacesByWarehouse(AWarehouseId: Integer): TArray<TPlaceItem>;
var
  Entities: TArray<TPlaceEntity>;
begin
  TPlaceValidator.ValidateId(AWarehouseId);
  Entities := TPlacesRepository.GetByWarehouseId(AWarehouseId);
  Result := TPlaceMapper.ToItemArray(Entities, True);
end;

class function TPlacesService.GetUsedCapacity(AWarehouseId: Integer): Integer;
begin
  Result := TPlacesRepository.GetTotalCapacityByWarehouse(AWarehouseId, 0);
end;

class function TPlacesService.CreatePlace(AWarehouseId: Integer; const AName, ACapacityText: string): Integer;
var
  Item: TPlaceItem;
  Entity: TPlaceEntity;
begin
  Item := TPlaceItem.Create(AWarehouseId, AName, ParseCapacity(ACapacityText));
  Entity := TPlaceMapper.ToEntity(Item);
  try
    TPlaceValidator.Validate(Entity);
    CheckWarehouseCapacityLimit(AWarehouseId, Entity.Capacity, 0);
    TPlaceValidator.ValidateNameUnique(
      TPlacesRepository.ExistsByName(Entity.Name),
      Entity.Name
    );
    Result := TPlacesRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

class procedure TPlacesService.UpdatePlace(AId, AWarehouseId: Integer; const AName, ACapacityText: string);
var
  Item: TPlaceItem;
  Entity: TPlaceEntity;
  StoredAmount: Integer;
begin
  Item := TPlaceItem.Create(AWarehouseId, AName, ParseCapacity(ACapacityText), AId);
  Entity := TPlaceMapper.ToEntity(Item);
  try
    TPlaceValidator.ValidateForUpdate(Entity);
    TPlaceValidator.ValidateNameUnique(
      TPlacesRepository.ExistsByName(Entity.Name),
      Entity.Name
    );
    StoredAmount := TPlacesRepository.GetStoredGoodsAmount(AId);
    TPlaceValidator.ValidateCapacityNotLessThanStored(Entity.Capacity, StoredAmount);

    CheckWarehouseCapacityLimit(AWarehouseId, Entity.Capacity, AId);

    TPlacesRepository.Update(Entity);
  finally
    Entity.Free;
  end;
end;

class procedure TPlacesService.DeletePlace(AId: Integer);
var
  StoredAmount: Integer;
begin
  TPlaceValidator.ValidateId(AId);

  StoredAmount := TPlacesRepository.GetStoredGoodsAmount(AId);
  TPlaceValidator.ValidateCanDelete(StoredAmount);

  TPlacesRepository.Delete(AId);
end;

end.

