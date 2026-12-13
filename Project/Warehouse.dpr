program Warehouse;

uses
  System.StartUpCopy,
  FMX.Forms,
  uMain in '..\Source\Forms\Main\uMain.pas' {fMain};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfMain, fMain);
  Application.Run;
end.
