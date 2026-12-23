unit uWarehouseValidator;

interface

uses
  System.SysUtils, uBaseValidator, uWarehouseEntity, uMessages;

type
  TWarehouseValidator = class(TBaseValidator<TWarehouseEntity>)
  public
    class procedure Validate(const AEntity: TWarehouseEntity); override;
    class procedure ValidateCapacityNotLessThanPlaces(AWarehouseCapacity, AUsedPlacesCapacity: Integer);
    class procedure ValidateCanDelete(AStoredGoodsAmount: Integer);
    class procedure ValidateNameUnique(AIsDuplicate: Boolean; const AName: string);
  end;

implementation

class procedure TWarehouseValidator.Validate(const AEntity: TWarehouseEntity);
begin
  if not Assigned(AEntity) then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);
  if AEntity.Name.Trim.IsEmpty then
    raise Exception.Create(MSG_WAREHOUSE_EMPTY_NAME);
  if AEntity.Capacity <= 0 then
    raise Exception.Create(MSG_WAREHOUSE_INVALID_CAPACITY);
end;

class procedure TWarehouseValidator.ValidateCapacityNotLessThanPlaces(
  AWarehouseCapacity, AUsedPlacesCapacity: Integer);
begin
  if AWarehouseCapacity < AUsedPlacesCapacity then
    raise Exception.CreateFmt(MSG_WAREHOUSE_CAPACITY_LESS_THAN_PLACES,
      [AWarehouseCapacity, AUsedPlacesCapacity]);
end;

class procedure TWarehouseValidator.ValidateCanDelete(AStoredGoodsAmount: Integer);
begin
  if AStoredGoodsAmount > 0 then
    raise Exception.CreateFmt(MSG_WAREHOUSE_HAS_GOODS, [AStoredGoodsAmount]);
end;

class procedure TWarehouseValidator.ValidateNameUnique(AIsDuplicate: Boolean; const AName: string);
begin
  if AIsDuplicate then
    raise Exception.CreateFmt(MSG_WAREHOUSE_EXISTING_NAME, [Trim(AName)]);
end;

end.

