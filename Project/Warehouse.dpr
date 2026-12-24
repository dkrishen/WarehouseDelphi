program Warehouse;

uses
  System.StartUpCopy,
  System.SysUtils,
  System.IOUtils,
  FMX.Forms,
  FMX.Dialogs,
  uMain in '..\Source\Forms\Main\uMain.pas' {fMain},
  uNavigation in '..\Source\Core\Services\uNavigation.pas',
  uBaseFrame in '..\Source\Frames\Base\uBaseFrame.pas' {BaseFrame: TFrame},
  uGoods in '..\Source\Frames\Goods\uGoods.pas' {fGoods: TFrame},
  uWarehouses in '..\Source\Frames\Warehouses\uWarehouses.pas' {fWarehouses: TFrame},
  uDbConnection in '..\Source\Data\uDbConnection.pas',
  uDbInitializer in '..\Source\Data\uDbInitializer.pas',
  uGoodsRepository in '..\Source\Data\Repositories\uGoodsRepository.pas',
  uGoodItem in '..\Source\Core\Models\uGoodItem.pas',
  uGoodMapper in '..\Source\Core\Mappers\uGoodMapper.pas',
  uGoodsService in '..\Source\Core\Services\uGoodsService.pas',
  uMessages in '..\Source\Core\Constants\uMessages.pas',
  uGoodEntity in '..\Source\Data\Entities\uGoodEntity.pas',
  uBaseEntity in '..\Source\Data\Entities\uBaseEntity.pas',
  uBaseRepository in '..\Source\Data\Repositories\uBaseRepository.pas',
  uBaseValidator in '..\Source\Core\Validators\uBaseValidator.pas',
  uGoodValidator in '..\Source\Core\Validators\uGoodValidator.pas',
  uWarehouseEntity in '..\Source\Data\Entities\uWarehouseEntity.pas',
  uWarehousesRepository in '..\Source\Data\Repositories\uWarehousesRepository.pas',
  uWarehouseItem in '..\Source\Core\Models\uWarehouseItem.pas',
  uWarehouseMapper in '..\Source\Core\Mappers\uWarehouseMapper.pas',
  uWarehouseValidator in '..\Source\Core\Validators\uWarehouseValidator.pas',
  uWarehousesService in '..\Source\Core\Services\uWarehousesService.pas',
  uPlaceEntity in '..\Source\Data\Entities\uPlaceEntity.pas',
  uPlacesRepository in '..\Source\Data\Repositories\uPlacesRepository.pas',
  uPlaceItem in '..\Source\Core\Models\uPlaceItem.pas',
  uPlaceMapper in '..\Source\Core\Mappers\uPlaceMapper.pas',
  uPlaceValidator in '..\Source\Core\Validators\uPlaceValidator.pas',
  uPlacesService in '..\Source\Core\Services\uPlacesService.pas',
  uPlaces in '..\Source\Frames\Places\uPlaces.pas' {fPlaces: TFrame},
  uBatchEntity in '..\Source\Data\Entities\uBatchEntity.pas',
  uBatchAllocationEntity in '..\Source\Data\Entities\uBatchAllocationEntity.pas',
  uDeliveryRepository in '..\Source\Data\Repositories\uDeliveryRepository.pas',
  uDeliveryModels in '..\Source\Core\Models\uDeliveryModels.pas',
  uDeliveryValidator in '..\Source\Core\Validators\uDeliveryValidator.pas',
  uDeliveryService in '..\Source\Core\Services\uDeliveryService.pas',
  uDeliveries in '..\Source\Frames\Deliveries\uDeliveries.pas' {fDeliveries: TFrame},
  uGoodStockDto in '..\Source\Data\DTOs\uGoodStockDto.pas',
  uGoodLocationDto in '..\Source\Data\DTOs\uGoodLocationDto.pas',
  uGoodLocationItem in '..\Source\Core\Models\uGoodLocationItem.pas',
  uGoodLocations in '..\Source\Frames\GoodLocations\uGoodLocations.pas' {fGoodLocations: TFrame},
  uStockConstants in '..\Source\Core\Constants\uStockConstants.pas',
  uStockMovementEntity in '..\Source\Data\Entities\uStockMovementEntity.pas',
  uStockMovementsRepository in '..\Source\Data\Repositories\uStockMovementsRepository.pas',
  uStockMovementsService in '..\Source\Core\Services\uStockMovementsService.pas',
  uStockMovementDto in '..\Source\Data\DTOs\uStockMovementDto.pas',
  uStockMovementItem in '..\Source\Core\Models\uStockMovementItem.pas',
  uStockMovementMapper in '..\Source\Core\Mappers\uStockMovementMapper.pas',
  uHistory in '..\Source\Frames\History\uHistory.pas' {fHistory: TFrame},
  uMovementDto in '..\Source\Data\DTOs\uMovementDto.pas',
  uMovementRepository in '..\Source\Data\Repositories\uMovementRepository.pas',
  uMovementModels in '..\Source\Core\Models\uMovementModels.pas',
  uMovementMapper in '..\Source\Core\Mappers\uMovementMapper.pas',
  uMovementValidator in '..\Source\Core\Validators\uMovementValidator.pas',
  uMovementService in '..\Source\Core\Services\uMovementService.pas',
  uMovement in '..\Source\Frames\Movement\uMovement.pas' {fMovement: TFrame},
  uDispatchDto in '..\Source\Data\DTOs\uDispatchDto.pas',
  uDispatchRepository in '..\Source\Data\Repositories\uDispatchRepository.pas',
  uDispatchModels in '..\Source\Core\Models\uDispatchModels.pas',
  uDispatchValidator in '..\Source\Core\Validators\uDispatchValidator.pas',
  uDispatchService in '..\Source\Core\Services\uDispatchService.pas',
  uDispatch in '..\Source\Frames\Dispatches\uDispatch.pas' {fDispatch: TFrame},
  uStockSnapshotDto in '..\Source\Data\DTOs\uStockSnapshotDto.pas',
  uStockSnapshotItem in '..\Source\Core\Models\uStockSnapshotItem.pas',
  uStockSnapshot in '..\Source\Frames\StockSnapshot\uStockSnapshot.pas' {fStockSnapshot: TFrame},
  uSoftDeletableEntity in '..\Source\Data\Entities\uSoftDeletableEntity.pas',
  uSoftDeleteRepository in '..\Source\Data\Repositories\uSoftDeleteRepository.pas',
  uCompositionRoot in '..\Source\Core\uCompositionRoot.pas',
  uRepositoryInterfaces in '..\Source\Data\Repositories\uRepositoryInterfaces.pas',
  TPlaceAvailabilityDto in '..\Source\Data\DTOs\TPlaceAvailabilityDto.pas',
  uPlaceAvailabilityDto in '..\Source\Data\DTOs\uPlaceAvailabilityDto.pas',
  uServiceInterfaces in '..\Source\Core\Services\uServiceInterfaces.pas',
  uAppServices in '..\Source\Core\Models\uAppServices.pas';

{$R *.res}

var
  DbPath: string;
begin
  {$IFDEF DEBUG}
  ReportMemoryLeaksOnShutdown := True;
  {$ENDIF}

  Application.Initialize;

  {$IF DEFINED(MSWINDOWS) or DEFINED(MACOS)}
    DbPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'warehouse.db');
  {$ELSE}
    DbPath := TPath.Combine(TPath.GetDocumentsPath, 'warehouse.db');
  {$ENDIF}

  CompositionRoot := TCompositionRoot.Create(DbPath);
  try
    try
      CompositionRoot.InitializeDatabase;
    except
      on E: Exception do
      begin
        ShowMessage(Format(MSG_DB_INIT_ERROR, [E.Message]));
        Exit;
      end;
    end;

    Application.CreateForm(TfMain, fMain);
    Application.Run;
  finally
    FreeAndNil(CompositionRoot);
  end;
end.
