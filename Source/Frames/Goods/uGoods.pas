unit uGoods;

interface

uses uBaseFrame, System.Rtti, System.Classes, FMX.Types, FMX.Controls,
  FMX.Controls.Presentation, FMX.StdCtrls;

type
  TfGoods = class(TBaseFrame)
    lGoods: TLabel;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

procedure TfGoods.OnEnter(const AParams: TValue);
begin
  // load data
end;

procedure TfGoods.OnResume;
begin

end;

end.
