unit uServiceInterfaces;

interface

uses
  System.Generics.Collections, System.Rtti, System.SysUtils,
  uWarehouseEntity, uGoodStockDto, uGoodEntity, uGoodLocationDto, uPlaceEntity, uPlaceAvailabilityDto,
  uBatchEntity, uBatchAllocationEntity, uStockMovementEntity, uStockMovementDto, uStockSnapshotDto,
  uMovementDto, uDispatchDto, uDbConnection, uGoodItem, uWarehouseItem, uPlaceItem, uDeliveryModels,
  uGoodLocationItem, uStockMovementItem, uStockSnapshotItem, uMovementModels, uDispatchModels;

type

  IGoodsService = interface
  ['{365891EA-11A9-450C-97D3-C14F8A04BB7D}']
    function GetAllGoods: TArray<TGoodItem>;
    function GetGoodById(AId: Integer; out AItem: TGoodItem): Boolean;
    function CreateGood(const AName, ACostText: string): Integer;
    procedure UpdateGood(AId: Integer; const AName, ACostText: string);
    procedure DeleteGood(AId: Integer);
    function GetGoodLocations(AGoodId: Integer; AGroupByBatches: Boolean): TArray<TGoodLocationItem>;
  end;

  IWarehousesService = interface
  ['{ABEC177B-A7B3-4621-AF17-0F6D3C1FE3A0}']
    function GetAllWarehouses: TArray<TWarehouseItem>;
    function GetWarehouseById(AId: Integer; out AItem: TWarehouseItem): Boolean;
    function CreateWarehouse(const AName, ACapacityText: string): Integer;
    procedure UpdateWarehouse(AId: Integer; const AName, ACapacityText: string);
    procedure DeleteWarehouse(AId: Integer);
  end;

  IPlacesService = interface
  ['{030858F3-2686-41FA-91E8-2D20890759BA}']
    function GetPlacesByWarehouse(AWarehouseId: Integer): TArray<TPlaceItem>;
    function GetUsedCapacity(AWarehouseId: Integer): Integer;
    function CreatePlace(AWarehouseId: Integer; const AName, ACapacityText: string): Integer;
    procedure UpdatePlace(AId, AWarehouseId: Integer; const AName, ACapacityText: string);
    procedure DeletePlace(AId: Integer);
  end;

  IDeliveryService = interface
  ['{7D909BE3-D268-44BD-9456-32B1C6E8EE4C}']
    function GetAvailablePlaces(AWarehouseId: Integer = 0): TArray<TPlaceAvailabilityDto>;
    function CreateDeliveryAuto(AGoodId: Integer; const AAmountText: string;
      AWarehouseId: Integer = 0): Integer;
    function CreateDeliveryManual(AGoodId: Integer; const AAmountText: string;
      const AManualItems: TArray<TManualAllocationItem>): Integer;
    function PersistDelivery(const ABatch: TBatchEntity;
      const AAllocations: TArray<TBatchAllocationEntity>): Integer;
  end;

  IStockMovementsService = interface
  ['{C094640E-36DD-4EBA-BF23-D7C984957E4E}']
    procedure LogDelivery(ABatchId, AGoodId, APlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ABatchNumber: string);
    procedure LogMovement(ABatchId, AGoodId, ASourcePlaceId, ADestPlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ASourcePlaceInfo, ADestPlaceInfo: string);
    procedure LogDispatch(ABatchId, AGoodId, APlaceId, AAmount: Integer;
      ATimestamp: TDateTime; const ABatchNumber: string; AIsFifo: Boolean);
    function GetHistory(const AOperationTypeFilter: string = ''): TArray<TStockMovementItem>;
    function GetStockSnapshotAt(ATargetDateTime: TDateTime;
      AGroupByGoodOnly: Boolean): TArray<TStockSnapshotItem>;
  end;

  IMovementService = interface
  ['{51546F61-F1D9-45FD-8449-0BC88F9E044E}']
    function GetAvailableStock(AWarehouseId: Integer = 0): TArray<TStockAllocationItem>;
    procedure MoveGoods(ASourceAllocationId, ADestPlaceId: Integer; const AMoveAmountText: string);
  end;

  IDispatchService = interface
  ['{CDE92DA1-8AC8-4AE6-B554-65971756AC84}']
    function GetGoodAllocations(AGoodId: Integer; ABatchId: Integer = 0): TArray<TManualDispatchItem>;
    function GetAvailableBatchesForGood(AGoodId: Integer): TArray<TBatchFilterItem>;
    procedure DispatchFIFO(AGoodId: Integer; const AAmountText: string; ABatchId: Integer = 0);
    procedure DispatchManual(AGoodId: Integer; const AAmountText: string;
    const AManualItems: TArray<TManualDispatchItem>);
  end;

implementation

end.
