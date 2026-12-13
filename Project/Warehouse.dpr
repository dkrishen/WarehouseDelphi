program Warehouse;

uses
  System.StartUpCopy,
  FMX.Forms,
  uMain in '..\Source\Forms\Main\uMain.pas' {fMain},
  uNavigation in '..\Source\Core\Services\uNavigation.pas',
  uBaseFrame in '..\Source\Frames\Base\uBaseFrame.pas' {BaseFrame: TFrame},
  uGoods in '..\Source\Frames\Goods\uGoods.pas' {fGoods: TFrame},
  uWarehouses in '..\Source\Frames\Warehouses\uWarehouses.pas' {fWarehouses: TFrame},
  uGoodsModel in '..\Source\Core\Models\uGoodsModel.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfMain, fMain);
  Application.Run;
end.
