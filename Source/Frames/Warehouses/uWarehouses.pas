unit uWarehouses;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, 
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls,
  uBaseFrame, FMX.Controls.Presentation;

type
  TfWarehouses = class(TBaseFrame)
    Te: TLabel;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fWarehouses: TfWarehouses;

implementation

{$R *.fmx}

end.
