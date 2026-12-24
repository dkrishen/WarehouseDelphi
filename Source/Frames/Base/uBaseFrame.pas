unit uBaseFrame;

interface

uses
  System.SysUtils, System.Classes, System.Rtti, System.Threading, System.SyncObjs,
  FMX.Types, FMX.Controls, FMX.Forms, uAppServices;

type
  IAliveToken = interface
    ['{7B4C9E12-3D8A-4F1E-9C6B-2A5D8E0F1B3C}']
    function IsAlive: Boolean;
    procedure Kill;
  end;

  TAliveToken = class(TInterfacedObject, IAliveToken)
  private
    FAlive: Integer;
  public
    constructor Create;
    function IsAlive: Boolean;
    procedure Kill;
  end;

  TBaseFrame = class(TFrame)
  private
    FToken: IAliveToken;
  protected
    FServices: TAppServices;
    procedure RunAsync<T>(const AWork: TFunc<T>; const AOnSuccess: TProc<T>;
      const AOnError: TProc<string> = nil); overload;
    procedure RunAsync(const AWork: TProc; const AOnSuccess: TProc = nil;
      const AOnError: TProc<string> = nil); overload;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Init(const AServices: TAppServices); virtual;
    procedure OnEnter(const AParams: TValue); virtual;
    procedure OnResume; virtual;
  end;

  TBaseFrameClass = class of TBaseFrame;

implementation

{$R *.fmx}

{ TAliveToken }

constructor TAliveToken.Create;
begin
  inherited;
  FAlive := 1;
end;

function TAliveToken.IsAlive: Boolean;
begin
  Result := TInterlocked.CompareExchange(FAlive, 0, 0) = 1;
end;

procedure TAliveToken.Kill;
begin
  TInterlocked.Exchange(FAlive, 0);
end;

{ TBaseFrame }

constructor TBaseFrame.Create(AOwner: TComponent);
begin
  inherited;
  FToken := TAliveToken.Create;
end;

destructor TBaseFrame.Destroy;
begin
  if Assigned(FToken) then
    FToken.Kill;
  inherited;
end;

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

procedure TBaseFrame.RunAsync<T>(const AWork: TFunc<T>; const AOnSuccess: TProc<T>;
  const AOnError: TProc<string>);
var
  LToken: IAliveToken;
begin
  LToken := FToken;

  TTask.Run(
    procedure
    var
      LResult: T;
      LErrorMsg: string;
      LHasError: Boolean;
    begin
      if not LToken.IsAlive then
        Exit;

      LHasError := False;
      try
        LResult := AWork();
      except
        on E: Exception do
        begin
          LHasError := True;
          LErrorMsg := E.Message;
        end;
      end;

      if not LToken.IsAlive then
        Exit;

      TThread.Queue(nil,
        procedure
        begin
          if not LToken.IsAlive then
            Exit;

          if LHasError then
          begin
            if Assigned(AOnError) then
              AOnError(LErrorMsg);
          end
          else if Assigned(AOnSuccess) then
            AOnSuccess(LResult);
        end);
    end);
end;

procedure TBaseFrame.RunAsync(const AWork: TProc; const AOnSuccess: TProc;
  const AOnError: TProc<string>);
begin
  RunAsync<Boolean>(
    function: Boolean
    begin
      AWork();
      Result := True;
    end,
    procedure(ADummy: Boolean)
    begin
      if Assigned(AOnSuccess) then
        AOnSuccess();
    end,
    AOnError);
end;

end.

