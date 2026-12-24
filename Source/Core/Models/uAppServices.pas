unit uAppServices;

interface

uses
  uServiceInterfaces;

type
  TAppServices = record
    Goods: IGoodsService;
    Warehouses: IWarehousesService;
    Places: IPlacesService;
    Delivery: IDeliveryService;
    Movement: IMovementService;
    Dispatch: IDispatchService;
    StockMovements: IStockMovementsService;
  end;

implementation

end.

