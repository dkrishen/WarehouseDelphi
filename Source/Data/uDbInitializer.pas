unit uDbInitializer;

interface

uses
  System.SysUtils, System.IOUtils, FireDAC.Comp.Client, uDbConnection;

type
  TDbInitializer = class
  private
    class procedure EnsureTablesExist;
  public
    class procedure Initialize;
  end;

implementation

class procedure TDbInitializer.Initialize;
var
  Dir: string;
begin
  Dir := TPath.GetDirectoryName(TDbManager.DatabasePath);
  if (Dir <> '') and not TDirectory.Exists(Dir) then
    TDirectory.CreateDirectory(Dir);

  EnsureTablesExist;
end;

class procedure TDbInitializer.EnsureTablesExist;
var
  Conn: TFDConnection;
begin
  Conn := TDbManager.CreateConnection;
  try
    Conn.Connected := True;
    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS Goods (' +
      '  Id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      '  Name TEXT NOT NULL, ' +
      '  Cost REAL NOT NULL DEFAULT 0' +
      ');'
    );

    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS Warehouses (' +
      '  Id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      '  Name TEXT NOT NULL, ' +
      '  Capacity INTEGER NOT NULL DEFAULT 0' +
      ');'
    );

    Conn.ExecSQL(
      'CREATE TABLE IF NOT EXISTS Places (' +
      '  Id INTEGER PRIMARY KEY AUTOINCREMENT, ' +
      '  WarehouseId INTEGER NOT NULL, ' +
      '  Name TEXT NOT NULL, ' +
      '  Capacity INTEGER NOT NULL DEFAULT 0, ' +
      '  FOREIGN KEY (WarehouseId) REFERENCES Warehouses(Id) ON DELETE CASCADE' +
      ');'
    );
  finally
    Conn.Free;
  end;
end;

end.

