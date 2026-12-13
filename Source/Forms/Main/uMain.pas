unit uMain;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.StdCtrls, FMX.Controls.Presentation;

type
  TfMain = class(TForm)
    lContent: TLayout;
    pNavigation: TPanel;
    bBack: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure bBackClick(Sender: TObject);
  public
  end;

var
  fMain: TfMain;

implementation

{$R *.fmx}

uses
  uNavigation;

procedure TfMain.FormCreate(Sender: TObject);
begin
  Nav := TNavigationManager.Create(lContent);
  Nav.OnChange := procedure
    begin
      bBack.Visible := Nav.CanGoBack;
    end;

end;

procedure TfMain.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfMain.FormDestroy(Sender: TObject);
begin
  FreeAndNil(Nav);
end;

end.
