unit uBaseFrame;

interface

uses
  System.SysUtils, System.Classes, System.Rtti,
  FMX.Types, FMX.Controls, FMX.Forms, uAppServices;

type
  TBaseFrame = class(TFrame)
  protected
    FServices: TAppServices;
  public
    procedure Init(const AServices: TAppServices); virtual;
    procedure OnEnter(const AParams: TValue); virtual;
    procedure OnResume; virtual;
  end;

  TBaseFrameClass = class of TBaseFrame;


implementation

{$R *.fmx}

procedure TBaseFrame.Init(const AServices: TAppServices);
begin
  FServices := AServices;
end;

procedure TBaseFrame.OnEnter(const AParams: TValue);
begin

end;

procedure TBaseFrame.OnResume;
begin

end;

end.
