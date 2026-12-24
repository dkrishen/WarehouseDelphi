unit uRepositoryInterfaces;

interface

uses
  System.Generics.Collections,
  uWarehouseEntity, uGoodStockDto, uGoodEntity, uGoodLocationDto, uPlaceEntity, uPlaceAvailabilityDto,
  uBatchEntity, uBatchAllocationEntity, uStockMovementEntity, uStockMovementDto, uStockSnapshotDto,
  uMovementDto, uDispatchDto, uDbConnection;

type
  IBaseRepository<T> = interface
  ['{DC6392B0-F0C7-40BD-A49B-4A8385FA9651}']
    function GetAll: TArray<T>;
    function GetById(AId: Integer; out AEntity: T): Boolean;
    procedure Delete(AId: Integer);
  end;

  ISoftDeleteRepository<T> = interface(IBaseRepository<T>)
  ['{8045D1AF-5971-41A0-BC1D-88969D884B74}']
    function ExistsByName(const AName: string; AExcludeId: Integer = 0): Boolean;
  end;

  IGoodsRepository = interface(ISoftDeleteRepository<TGoodEntity>)
    ['{DCA02C22-BEC0-4C02-B4D2-25E1D41317C9}']
    function GetAllWithStock: TArray<TGoodStockRow>;
    function Add(const AEntity: TGoodEntity): Integer;
    procedure Update(const AEntity: TGoodEntity);
    function GetLocationsByGoodId(AGoodId: Integer; AGroupByBatches: Boolean): TArray<TGoodLocationRow>;
  end;

  IWarehousesRepository = interface(ISoftDeleteRepository<TWarehouseEntity>)
  ['{4355289B-7BFE-41E6-B4EA-7378C99482E4}']
    function Add(const AEntity: TWarehouseEntity): Integer;
    procedure Update(const AEntity: TWarehouseEntity);
    function GetStoredGoodsAmount(AWarehouseId: Integer): Integer;
  end;

  IPlacesRepository = interface(ISoftDeleteRepository<TPlaceEntity>)
  ['{83B141C5-F9FB-491A-AB56-8C06D25832CF}']
    function GetByWarehouseId(AWarehouseId: Integer): TArray<TPlaceEntity>;
    function GetTotalCapacityByWarehouse(AWarehouseId: Integer; AExcludePlaceId: Integer = 0): Integer;
    function Add(const AEntity: TPlaceEntity): Integer;
    function GetStoredGoodsAmount(APlaceId: Integer): Integer;
    procedure Update(const AEntity: TPlaceEntity);
    procedure DeleteByWarehouseId(AWarehouseId: Integer);
  end;

  IDeliveryRepository = interface
  ['{0C2DEBB2-1A9F-41C1-A0AB-B544F0EB06A5}']
    function GetPlacesAvailability(AWarehouseId: Integer = 0): TArray<TPlaceAvailabilityDto>;
    function CreateDeliveryTransaction(const ABatch: TBatchEntity;
      const AAllocations: TArray<TBatchAllocationEntity>): Integer;
    function SaveBatchWithAllocations(const ABatch: TBatchEntity;
      const AAllocations: TArray<TBatchAllocationEntity>): Integer;
  end;

  IStockMovementsRepository = interface(IBaseRepository<TStockMovementEntity>)
    ['{E8342EB7-F005-4107-AEAC-23878E43F1D6}']
    function Add(const AEntity: TStockMovementEntity): Integer;
    function GetHistory(const AOperationTypeFilter: string): TArray<TStockMovementRow>;
    function GetStockSnapshotAt(ATargetDateTime: TDateTime;
      AGroupByGoodOnly: Boolean): TArray<TStockSnapshotRow>;
  end;

  IMovementRepository = interface
  ['{9658D219-8903-4A92-A2A2-65078DCBA945}']
    function GetAvailableAllocations(AWarehouseId: Integer = 0): TArray<TStockAllocationRow>;
    function GetAllocationById(AAllocationId: Integer; out ARow: TStockAllocationRow): Boolean;
    procedure MoveAllocation(ASourceAllocationId, ABatchId, ADestPlaceId, AMoveAmount: Integer);
  end;

  IDispatchRepository = interface
  ['{BA636CD5-2B15-44C8-B0BB-6CE918E74639}']
    function GetGoodAllocationsFIFO(AGoodId: Integer;
      ABatchId: Integer = 0): TArray<TDispatchAllocationRow>;
    procedure DeductAllocation(AAllocationId, ADeductAmount: Integer);
  end;

implementation

end.
