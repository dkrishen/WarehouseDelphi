unit uCompositionRoot;

interface

uses
  System.SysUtils,
  uDbConnection,
  uDbInitializer,
  uRepositoryInterfaces,
  uServiceInterfaces,
  uGoodsRepository,
  uWarehousesRepository,
  uPlacesRepository,
  uDeliveryRepository,
  uMovementRepository,
  uDispatchRepository,
  uStockMovementsRepository,
  uGoodsService,
  uWarehousesService,
  uPlacesService,
  uDeliveryService,
  uMovementService,
  uDispatchService,
  uStockMovementsService,
  uAppServices;

type
  TCompositionRoot = class
  private
    FDbManager: IDbManager;
    FServices: TAppServices;
  public
    constructor Create(const ADbPath: string);
    destructor Destroy; override;
    procedure InitializeDatabase;

    property Services: TAppServices read FServices;
  end;

var
  CompositionRoot: TCompositionRoot = nil;

implementation

constructor TCompositionRoot.Create(const ADbPath: string);
var
  GoodsRepo: IGoodsRepository;
  WarehousesRepo: IWarehousesRepository;
  PlacesRepo: IPlacesRepository;
  DeliveryRepo: IDeliveryRepository;
  MovementRepo: IMovementRepository;
  DispatchRepo: IDispatchRepository;
  StockMovementsRepo: IStockMovementsRepository;
begin
  inherited Create;

  FDbManager := TDbManager.Create;
  FDbManager.Configure(ADbPath);

  GoodsRepo := TGoodsRepository.Create(FDbManager);
  WarehousesRepo := TWarehousesRepository.Create(FDbManager);
  PlacesRepo := TPlacesRepository.Create(FDbManager);
  DeliveryRepo := TDeliveryRepository.Create(FDbManager);
  MovementRepo := TMovementRepository.Create(FDbManager);
  DispatchRepo := TDispatchRepository.Create(FDbManager);
  StockMovementsRepo := TStockMovementsRepository.Create(FDbManager);

  FServices.Goods := TGoodsService.Create(GoodsRepo);
  FServices.Warehouses := TWarehousesService.Create(WarehousesRepo, PlacesRepo);
  FServices.Places := TPlacesService.Create(WarehousesRepo, PlacesRepo);
  FServices.StockMovements := TStockMovementsService.Create(StockMovementsRepo);
  FServices.Delivery := TDeliveryService.Create(DeliveryRepo, FDbManager, FServices.StockMovements);
  FServices.Movement := TMovementService.Create(MovementRepo, DeliveryRepo, FDbManager, FServices.StockMovements);
  FServices.Dispatch := TDispatchService.Create(DispatchRepo, FDbManager, FServices.StockMovements);
end;

procedure TCompositionRoot.InitializeDatabase;
var
  Initializer: TDbInitializer;
begin
  Initializer := TDbInitializer.Create(FDbManager);
  try
    Initializer.Initialize;
  finally
    Initializer.Free;
  end;
end;

destructor TCompositionRoot.Destroy;
begin
  FServices := Default(TAppServices);
  FDbManager := nil;
  inherited;
end;

end.
