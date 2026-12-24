unit uDbConnection;

interface

uses
  System.SysUtils, FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Stan.Async,
  FireDAC.DApt, FireDAC.Phys, FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteDef,
  FireDAC.Stan.ExprFuncs, FireDAC.FMXUI.Wait;

type
  IDbManager = interface
    ['{D5A77BFB-FF0D-4FA3-A1B7-C60D520064D6}']
    procedure Configure(const ADatabasePath: string);
    function CreateConnection(out AShouldFree: Boolean): TFDConnection; overload;
    function CreateConnection: TFDConnection; overload;
    procedure ExecuteInTransaction(const AAction: TProc);
    function GetDatabasePath: string;
    property DatabasePath: string read GetDatabasePath;
  end;

  TDbManager = class(TInterfacedObject, IDbManager)
  private
    FDatabasePath: string;
    class threadvar FActiveTransactionConn: TFDConnection;
    function GetDatabasePath: string;
  public
    procedure Configure(const ADatabasePath: string);
    function CreateConnection(out AShouldFree: Boolean): TFDConnection; overload;
    function CreateConnection: TFDConnection; overload;
    procedure ExecuteInTransaction(const AAction: TProc);
    property DatabasePath: string read GetDatabasePath;
  end;

implementation

function TDbManager.GetDatabasePath: string;
begin
  Result := FDatabasePath;
end;

procedure TDbManager.Configure(const ADatabasePath: string);
begin
  FDatabasePath := ADatabasePath;
end;


function TDbManager.CreateConnection: TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  try
    Result.DriverName := 'SQLite';
    Result.LoginPrompt := False;
    Result.Params.Values['Database'] := FDatabasePath;
    Result.Params.Values['OpenMode'] := 'CreateUTF8';
    Result.Params.Values['ForeignKeys'] := 'On';
  except
    Result.Free;
    raise;
  end;
end;

function TDbManager.CreateConnection(out AShouldFree: Boolean): TFDConnection;
begin
  if Assigned(FActiveTransactionConn) then
  begin
    Result := FActiveTransactionConn;
    AShouldFree := False;
  end
  else
  begin
    Result := CreateConnection;
    AShouldFree := True;
  end;
end;

procedure TDbManager.ExecuteInTransaction(const AAction: TProc);
var
  Conn: TFDConnection;
begin
  if Assigned(FActiveTransactionConn) then
  begin
    AAction();
    Exit;
  end;

  Conn := CreateConnection;
  try
    Conn.Connected := True;
    Conn.StartTransaction;
    FActiveTransactionConn := Conn;
    try
      AAction();
      Conn.Commit;
    except
      Conn.Rollback;
      raise;
    end;
  finally
    FActiveTransactionConn := nil;
    Conn.Free;
  end;
end;

end.

