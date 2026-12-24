unit uWarehousesService;

interface

uses
  System.SysUtils, uWarehouseItem, uWarehouseEntity, uWarehouseMapper,
  uWarehousesRepository, uPlacesRepository, uWarehouseValidator, uMessages,
  uServiceInterfaces, uRepositoryInterfaces;

type
  TWarehousesService = class(TInterfacedObject, IWarehousesService)
  private
    FWarehousesRepository: IWarehousesRepository;
    FPlacesRepository: IPlacesRepository;
  public
    function GetAllWarehouses: TArray<TWarehouseItem>;
    function GetWarehouseById(AId: Integer; out AItem: TWarehouseItem): Boolean;
    function CreateWarehouse(const AName, ACapacityText: string): Integer;
    procedure UpdateWarehouse(AId: Integer; const AName, ACapacityText: string);
    procedure DeleteWarehouse(AId: Integer);
    constructor Create(const AWarehousesRepository: IWarehousesRepository;
      const APlacesRepository: IPlacesRepository);
  end;

implementation

constructor TWarehousesService.Create(const AWarehousesRepository: IWarehousesRepository;
  const APlacesRepository: IPlacesRepository);
begin
  inherited Create;
  FWarehousesRepository := AWarehousesRepository;
  FPlacesRepository := APlacesRepository;
end;

function ParseCapacity(const ACapacityText: string): Integer;
begin
  if not TryStrToInt(ACapacityText.Trim, Result) then
    raise Exception.Create(MSG_WAREHOUSE_CAPACITY_FORMAT);
end;

function TWarehousesService.GetAllWarehouses: TArray<TWarehouseItem>;
var
  Entities: TArray<TWarehouseEntity>;
begin
  Entities := FWarehousesRepository.GetAll;
  Result := TWarehouseMapper.ToItemArray(Entities, True);
end;

function TWarehousesService.GetWarehouseById(AId: Integer; out AItem: TWarehouseItem): Boolean;
var
  Entity: TWarehouseEntity;
begin
  AItem := Default(TWarehouseItem);
  Result := FWarehousesRepository.GetById(AId, Entity);
  if Result then
  begin
    try
      AItem := TWarehouseMapper.ToItem(Entity);
    finally
      Entity.Free;
    end;
  end;
end;

function TWarehousesService.CreateWarehouse(const AName, ACapacityText: string): Integer;
var
  Item: TWarehouseItem;
  Entity: TWarehouseEntity;
begin
  Item := TWarehouseItem.Create(AName, ParseCapacity(ACapacityText));
  Entity := TWarehouseMapper.ToEntity(Item);
  try
    TWarehouseValidator.Validate(Entity);
    TWarehouseValidator.ValidateNameUnique(
      FWarehousesRepository.ExistsByName(Entity.Name),
      Entity.Name
    );

    Result := FWarehousesRepository.Add(Entity);
  finally
    Entity.Free;
  end;
end;

procedure TWarehousesService.UpdateWarehouse(AId: Integer; const AName, ACapacityText: string);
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
      FWarehousesRepository.ExistsByName(Entity.Name, AId),
      Entity.Name
    );

    UsedPlacesCapacity := FPlacesRepository.GetTotalCapacityByWarehouse(AId);
    TWarehouseValidator.ValidateCapacityNotLessThanPlaces(Entity.Capacity, UsedPlacesCapacity);

    FWarehousesRepository.Update(Entity);
  finally
    Entity.Free;
  end;
end;

procedure TWarehousesService.DeleteWarehouse(AId: Integer);
var
  StoredAmount: Integer;
begin
  TWarehouseValidator.ValidateId(AId);

  StoredAmount := FWarehousesRepository.GetStoredGoodsAmount(AId);
  TWarehouseValidator.ValidateCanDelete(StoredAmount);

  FPlacesRepository.DeleteByWarehouseId(AId);
  FWarehousesRepository.Delete(AId);
end;

end.

