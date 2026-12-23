unit uPlaceValidator;

interface

uses
  System.SysUtils, uBaseValidator, uPlaceEntity, uMessages;

type
  TPlaceValidator = class(TBaseValidator<TPlaceEntity>)
  public
    class procedure Validate(const AEntity: TPlaceEntity); override;
    class procedure ValidateCapacityLimit(ANewTotalCapacity, AWarehouseCapacity: Integer);
    class procedure ValidateCanDelete(AStoredGoodsAmount: Integer);
    class procedure ValidateCapacityNotLessThanStored(APlaceCapacity, AStoredAmount: Integer);
    class procedure ValidateNameUnique(AIsDuplicate: Boolean; const AName: string);

  end;

implementation

class procedure TPlaceValidator.Validate(const AEntity: TPlaceEntity);
begin
  if not Assigned(AEntity) then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);
  if AEntity.WarehouseId <= 0 then
    raise Exception.Create(MSG_PLACE_INVALID_WAREHOUSE_ID);
  if AEntity.Name.Trim.IsEmpty then
    raise Exception.Create(MSG_PLACE_EMPTY_NAME);
  if AEntity.Capacity <= 0 then
    raise Exception.Create(MSG_PLACE_INVALID_CAPACITY);
end;

class procedure TPlaceValidator.ValidateCapacityLimit(ANewTotalCapacity, AWarehouseCapacity: Integer);
begin
  if ANewTotalCapacity > AWarehouseCapacity then
    raise Exception.CreateFmt(MSG_PLACE_CAPACITY_EXCEEDED, [ANewTotalCapacity, AWarehouseCapacity]);
end;

class procedure TPlaceValidator.ValidateCanDelete(AStoredGoodsAmount: Integer);
begin
  if AStoredGoodsAmount > 0 then
    raise Exception.CreateFmt(MSG_PLACE_HAS_GOODS, [AStoredGoodsAmount]);
end;

class procedure TPlaceValidator.ValidateCapacityNotLessThanStored(APlaceCapacity, AStoredAmount: Integer);
begin
  if APlaceCapacity < AStoredAmount then
    raise Exception.CreateFmt(MSG_PLACE_CAPACITY_LESS_THAN_STORED, [APlaceCapacity, AStoredAmount]);
end;

class procedure TPlaceValidator.ValidateNameUnique(AIsDuplicate: Boolean; const AName: string);
begin
  if AIsDuplicate then
    raise Exception.CreateFmt(MSG_PLACE_EXISTING_NAME, [Trim(AName)]);
end;

end.

