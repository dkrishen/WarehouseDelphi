unit uMain;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.StdCtrls, FMX.Controls.Presentation;

type
  TfMain = class(TForm)
    lContent: TLayout;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  public
  end;

var
  fMain: TfMain;

implementation

{$R *.fmx}

uses
  uNavigation, uGoods;

procedure TfMain.FormCreate(Sender: TObject);
begin
  Nav := TNavigationManager.Create(lContent);
  Nav.SetRoot(TfGoods);
end;

procedure TfMain.FormDestroy(Sender: TObject);
begin
  FreeAndNil(Nav);
end;

end.
