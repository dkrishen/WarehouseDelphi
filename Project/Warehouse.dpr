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
  uGoodEntity in '..\Source\Core\Models\uGoodEntity.pas',
  uDbConnection in '..\Source\Data\uDbConnection.pas',
  uDbInitializer in '..\Source\Data\uDbInitializer.pas',
  uGoodsRepository in '..\Source\Data\Repositories\uGoodsRepository.pas',
  uGoodItem in '..\Source\Core\Models\uGoodItem.pas',
  uGoodMapper in '..\Source\Core\Mappers\uGoodMapper.pas',
  uGoodsService in '..\Source\Core\Services\uGoodsService.pas';

{$R *.res}

var
  DbPath: string;
begin
  Application.Initialize;

  try
    {$IF DEFINED(MSWINDOWS) or DEFINED(MACOS)}
      DbPath := TPath.Combine(ExtractFilePath(ParamStr(0)), 'warehouse.db');
    {$ELSE}
      DbPath := TPath.Combine(TPath.GetDocumentsPath, 'warehouse.db');
    {$ENDIF}

    TDbManager.Configure(DbPath);
    TDbInitializer.Initialize;
  except
    on E: Exception do
    begin
      ShowMessage('Database initialization error: ' + E.Message);
      Halt(1);
    end;
  end;

  Application.CreateForm(TfMain, fMain);
  Application.Run;
end.
