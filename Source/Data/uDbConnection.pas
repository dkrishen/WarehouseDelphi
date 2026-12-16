unit uDbConnection;

interface

uses
  System.SysUtils, FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Stan.Async,
  FireDAC.DApt, FireDAC.Phys, FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteDef,
  FireDAC.Stan.ExprFuncs, FireDAC.FMXUI.Wait;

type
  TDbManager = class
  private
    class var FDatabasePath: string;
    class threadvar FActiveTransactionConn: TFDConnection;
  public
    class procedure Configure(const ADatabasePath: string);
    class function CreateConnection(out AShouldFree: Boolean): TFDConnection; overload;
    class function CreateConnection: TFDConnection; overload;
    class procedure ExecuteInTransaction(const AAction: TProc);
    class property DatabasePath: string read FDatabasePath;
  end;

implementation

class procedure TDbManager.Configure(const ADatabasePath: string);
begin
  FDatabasePath := ADatabasePath;
end;

class function TDbManager.CreateConnection: TFDConnection;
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

class function TDbManager.CreateConnection(out AShouldFree: Boolean): TFDConnection;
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

class procedure TDbManager.ExecuteInTransaction(const AAction: TProc);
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

