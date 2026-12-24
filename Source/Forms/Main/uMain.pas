unit uMain;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  uNavigation;

type
  TfMain = class(TForm)
    lContent: TLayout;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  end;

var
  fMain: TfMain;

implementation

{$R *.fmx}

uses
  uCompositionRoot, uGoods;

procedure TfMain.FormCreate(Sender: TObject);
begin
  Nav := TNavigationManager.Create(lContent, CompositionRoot.Services);
  Nav.SetRoot(TfGoods);
end;

procedure TfMain.FormDestroy(Sender: TObject);
begin
  FreeAndNil(Nav);
end;

end.

