unit uBaseFrame;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, 
  FMX.Types, FMX.Graphics, FMX.Controls, FMX.Forms, FMX.Dialogs, FMX.StdCtrls, System.Rtti;

type
  TBaseFrame = class(TFrame)

  public
    Name: string;
    procedure OnEnter(const AParams: TValue); virtual;
    procedure OnResume; virtual;
  end;

    TBaseFrameClass = class of TBaseFrame;


implementation

{$R *.fmx}

procedure TBaseFrame.OnEnter(const AParams: TValue);
begin

end;

procedure TBaseFrame.OnResume;
begin

end;

end.
