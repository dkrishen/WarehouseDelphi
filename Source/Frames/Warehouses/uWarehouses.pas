unit uWarehouses;

interface

uses
  System.SysUtils, System.Rtti, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  uBaseFrame, FMX.Controls.Presentation;

type
  TfWarehouses = class(TBaseFrame)
    Te: TLabel;
    Panel1: TPanel;
    bBack: TButton;
    procedure bBackClick(Sender: TObject);
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

var
  fWarehouses: TfWarehouses;

implementation

{$R *.fmx}

uses uNavigation;

procedure TfWarehouses.bBackClick(Sender: TObject);
begin
  Nav.Pop();
end;

procedure TfWarehouses.OnEnter(const AParams: TValue);
begin
  // load data
end;

procedure TfWarehouses.OnResume;
begin

end;

end.
