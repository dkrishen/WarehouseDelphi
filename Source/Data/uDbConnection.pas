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
  public
    class procedure Configure(const ADatabasePath: string);
    class function CreateConnection: TFDConnection;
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

end.
