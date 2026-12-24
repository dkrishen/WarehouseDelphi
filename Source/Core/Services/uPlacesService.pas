unit uPlacesService;

interface

uses
  System.SysUtils, uPlaceItem, uPlaceEntity, uPlaceMapper,
  uPlacesRepository, uPlaceValidator, uWarehousesRepository, uWarehouseEntity, uMessages,
  uServiceInterfaces, uRepositoryInterfaces;

type
  TPlacesService = class(TInterfacedObject, IPlacesService)
  private
    FWarehousesRepository: IWarehousesRepository;
    FPlacesRepository: IPlacesRepository;
    procedure CheckWarehouseCapacityLimit(AWarehouseId, ANewPlaceCapacity, AExcludePlaceId: Integer);
  public
    function GetPlacesByWarehouse(AWarehouseId: Integer): TArray<TPlaceItem>;
    function GetUsedCapacity(AWarehouseId: Integer): Integer;
    function CreatePlace(AWarehouseId: Integer; const AName, ACapacityText: string): Integer;
    procedure UpdatePlace(AId, AWarehouseId: Integer; const AName, ACapacityText: string);
    procedure DeletePlace(AId: Integer);
    constructor Create(const AWarehousesRepository: IWarehousesRepository;
      const APlacesRepository: IPlacesRepository);
  end;

implementation

constructor TPlacesService.Create(const AWarehousesRepository: IWarehousesRepository;
  const APlacesRepository: IPlacesRepository);
begin
  inherited Create;
  FWarehousesRepository := AWarehousesRepository;
  FPlacesRepository := APlacesRepository;
end;

function ParseCapacity(const ACapacityText: string): Integer;
begin
  if not TryStrToInt(ACapacityText.Trim, Result) then
    raise Exception.Create(MSG_PLACE_CAPACITY_FORMAT);
end;

procedure TPlacesService.CheckWarehouseCapacityLimit(AWarehouseId, ANewPlaceCapacity,
  AExcludePlaceId: Integer);
var
  Warehouse: TWarehouseEntity;
  OtherPlacesSum: Integer;
begin
  if not FWarehousesRepository.GetById(AWarehouseId, Warehouse) then
    raise Exception.Create(MSG_PLACE_INVALID_WAREHOUSE_ID);

  try
    OtherPlacesSum := FPlacesRepository.GetTotalCapacityByWarehouse(AWarehouseId, AExcludePlaceId);
    TPlaceValidator.ValidateCapacityLimit(OtherPlacesSum + ANewPlaceCapacity, Warehouse.Capacity);
  finally
    Warehouse.Free;
  end;
end;

function TPlacesService.GetPlacesByWarehouse(AWarehouseId: Integer): TArray<TPlaceItem>;
var
  Entities: TArray<TPlaceEntity>;
begin
  TPlaceValidator.ValidateId(AWarehouseId);
  Entities := FPlacesRepository.GetByWarehouseId(AWarehouseId);
  Result := TPlaceMapper.ToItemArray(Entities, True);
end;

function TPlacesService.GetUsedCapacity(AWarehouseId: Integer): Integer;
begin
  Result := FPlacesRepository.GetTotalCapacityByWarehouse(AWarehouseId, 0);
end;

function TPlacesService.CreatePlace(AWarehouseId: Integer; const AName, ACapacityText: string): Integer;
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
      FPlacesRepository.ExistsByName(Entity.Name),
      Entity.Name
    );
    Result := FPlacesRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

procedure TPlacesService.UpdatePlace(AId, AWarehouseId: Integer; const AName, ACapacityText: string);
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
      FPlacesRepository.ExistsByName(Entity.Name, Entity.Id),
      Entity.Name
    );
    StoredAmount := FPlacesRepository.GetStoredGoodsAmount(AId);
    TPlaceValidator.ValidateCapacityNotLessThanStored(Entity.Capacity, StoredAmount);

    CheckWarehouseCapacityLimit(AWarehouseId, Entity.Capacity, AId);

    FPlacesRepository.Update(Entity);
  finally
    Entity.Free;
  end;
end;

procedure TPlacesService.DeletePlace(AId: Integer);
var
  StoredAmount: Integer;
begin
  TPlaceValidator.ValidateId(AId);

  StoredAmount := FPlacesRepository.GetStoredGoodsAmount(AId);
  TPlaceValidator.ValidateCanDelete(StoredAmount);

  FPlacesRepository.Delete(AId);
end;

end.

