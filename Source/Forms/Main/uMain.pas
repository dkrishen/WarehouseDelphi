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
    bGoods: TButton;
    bBack: TButton;
    bWarehouses: TButton;
    lCurrentFrame: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure bGoodsClick(Sender: TObject);
    procedure bBackClick(Sender: TObject);
    procedure bWarehousesClick(Sender: TObject);
  public
  end;

var
  fMain: TfMain;

implementation

{$R *.fmx}

uses
  uNavigation, uGoods, uWarehouses;

procedure TfMain.FormCreate(Sender: TObject);
begin
  Nav := TNavigationManager.Create(lContent);
  Nav.OnChange := procedure
    begin
      bBack.Visible := Nav.CanGoBack;
    end;

  Nav.SetRoot(TfGoods);
  lCurrentFrame.Text := Nav.CurrentFrame.Name;
end;

procedure TfMain.bGoodsClick(Sender: TObject);
begin
  Nav.SetRoot(TfGoods);
  lCurrentFrame.Text := Nav.CurrentFrame.Name;
end;

procedure TfMain.bWarehousesClick(Sender: TObject);
begin
  Nav.Push(TfWarehouses);
  lCurrentFrame.Text := Nav.CurrentFrame.Name;
end;

procedure TfMain.bBackClick(Sender: TObject);
begin
  Nav.Pop;
  lCurrentFrame.Text := Nav.CurrentFrame.Name;
end;

procedure TfMain.FormDestroy(Sender: TObject);
begin
  FreeAndNil(Nav);
end;

end.
