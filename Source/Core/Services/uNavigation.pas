unit uNavigation;

interface

uses
  System.SysUtils, System.Generics.Collections, System.Rtti,
  FMX.Types, FMX.Controls, uAppServices, uBaseFrame;

type
  TNavigationManager = class
  private
    FServices: TAppServices;
    FContainer: TControl;
    FStack: TObjectStack<TBaseFrame>;
    FOnChange: TProc;
    function GetCurrentFrame: TBaseFrame;
    function GetCanGoBack: Boolean;
  public
    constructor Create(AContainer: TControl; const AServices: TAppServices);
    destructor Destroy; override;

    procedure Push(AFrameClass: TBaseFrameClass; const AParams: TValue); overload;
    procedure Push(AFrameClass: TBaseFrameClass); overload;
    procedure Pop;
    procedure SetRoot(AFrameClass: TBaseFrameClass);

    property CurrentFrame: TBaseFrame read GetCurrentFrame;
    property CanGoBack: Boolean read GetCanGoBack;
    property OnChange: TProc read FOnChange write FOnChange;
  end;

var
  Nav: TNavigationManager = nil;

implementation

constructor TNavigationManager.Create(AContainer: TControl; const AServices: TAppServices);
begin
  inherited Create;
  FServices := AServices;
  FContainer := AContainer;
  FStack := TObjectStack<TBaseFrame>.Create(True);
end;

destructor TNavigationManager.Destroy;
begin
  while FStack.Count > 0 do
  begin
    FStack.Peek.Parent := nil;
    FStack.Pop;
  end;
  FStack.Free;
  inherited;
end;

function TNavigationManager.GetCurrentFrame: TBaseFrame;
begin
  if FStack.Count > 0 then
    Result := FStack.Peek
  else
    Result := nil;
end;

function TNavigationManager.GetCanGoBack: Boolean;
begin
  Result := FStack.Count > 1;
end;

procedure TNavigationManager.Push(AFrameClass: TBaseFrameClass);
begin
  Push(AFrameClass, TValue.Empty);
end;

procedure TNavigationManager.Push(AFrameClass: TBaseFrameClass; const AParams: TValue);
var
  NewFrame: TBaseFrame;
begin
  if FStack.Count > 0 then
    FStack.Peek.Visible := False;

  NewFrame := AFrameClass.Create(nil);
  NewFrame.Name := '';
  NewFrame.Parent := FContainer;
  NewFrame.Align := TAlignLayout.Client;

  NewFrame.Init(FServices);
  FStack.Push(NewFrame);
  NewFrame.OnEnter(AParams);

  if Assigned(FOnChange) then
    FOnChange();
end;

procedure TNavigationManager.Pop;
begin
  if not CanGoBack then
    Exit;

  FStack.Pop;
  FStack.Peek.Visible := True;
  FStack.Peek.OnResume;

  if Assigned(FOnChange) then
    FOnChange();
end;

procedure TNavigationManager.SetRoot(AFrameClass: TBaseFrameClass);
begin
  FStack.Clear;
  Push(AFrameClass, TValue.Empty);
end;

initialization

finalization
  FreeAndNil(Nav);

end.
