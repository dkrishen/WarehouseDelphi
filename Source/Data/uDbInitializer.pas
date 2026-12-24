unit uDbInitializer;

interface

uses
  System.SysUtils, System.IOUtils, FireDAC.Comp.Client, uDbConnection;

type
  TDbInitializer = class
  private
    FDbManager: IDbManager;
    procedure EnsureTablesExist;
  public
    procedure Initialize;
    constructor Create (const ADbManager: IDbManager);
  end;

implementation

constructor TDbInitializer.Create(const ADbManager: IDbManager);
begin
  inherited Create;
  FDbManager := ADbManager;
end;

procedure TDbInitializer.Initialize;
begin
  var Dir := TPath.GetDirectoryName(FDbManager.DatabasePath);
  if (Dir <> '') and not TDirectory.Exists(Dir) then
    TDirectory.CreateDirectory(Dir);

  EnsureTablesExist;
end;

procedure TDbInitializer.EnsureTablesExist;
begin
  var Conn := FDbManager.CreateConnection;
  try
    Conn.Connected := True;
    Conn.ExecSQL('''
      CREATE TABLE IF NOT EXISTS Goods (
        Id INTEGER PRIMARY KEY AUTOINCREMENT,
        Name TEXT NOT NULL,
        Cost REAL NOT NULL DEFAULT 0,
        IsDeleted INTEGER NOT NULL DEFAULT 0
      );
      ''');

    Conn.ExecSQL('''
      CREATE TABLE IF NOT EXISTS Warehouses (
        Id INTEGER PRIMARY KEY AUTOINCREMENT,
        Name TEXT NOT NULL,
        Capacity INTEGER NOT NULL DEFAULT 0,
        IsDeleted INTEGER NOT NULL DEFAULT 0
      );
      ''');

    Conn.ExecSQL('''
      CREATE TABLE IF NOT EXISTS Places (
        Id INTEGER PRIMARY KEY AUTOINCREMENT,
        WarehouseId INTEGER NOT NULL,
        Name TEXT NOT NULL,
        Capacity INTEGER NOT NULL DEFAULT 0,
        IsDeleted INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (WarehouseId) REFERENCES Warehouses(Id) ON DELETE CASCADE
      );
      ''');

    Conn.ExecSQL('''
      CREATE TABLE IF NOT EXISTS Batches (
        Id INTEGER PRIMARY KEY AUTOINCREMENT,
        BatchNumber TEXT NOT NULL,
        GoodId INTEGER NOT NULL,
        InitialAmount INTEGER NOT NULL,
        CreatedAt TEXT NOT NULL,
        FOREIGN KEY (GoodId) REFERENCES Goods(Id) ON DELETE RESTRICT
      );
      ''');

    Conn.ExecSQL('''
      CREATE TABLE IF NOT EXISTS BatchAllocations (
        Id INTEGER PRIMARY KEY AUTOINCREMENT,
        BatchId INTEGER NOT NULL,
        PlaceId INTEGER NOT NULL,
        Amount INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (BatchId) REFERENCES Batches(Id) ON DELETE CASCADE,
        FOREIGN KEY (PlaceId) REFERENCES Places(Id) ON DELETE RESTRICT
      );
      ''');

    Conn.ExecSQL('''
      CREATE TABLE IF NOT EXISTS StockMovements (
        Id INTEGER PRIMARY KEY AUTOINCREMENT,
        OperationType TEXT NOT NULL,
        BatchId INTEGER NOT NULL,
        GoodId INTEGER NOT NULL,
        PlaceId INTEGER NOT NULL,
        DeltaAmount INTEGER NOT NULL,
        CreatedAt TEXT NOT NULL,
        Note TEXT NULL,
        FOREIGN KEY (BatchId) REFERENCES Batches(Id) ON DELETE RESTRICT,
        FOREIGN KEY (GoodId) REFERENCES Goods(Id) ON DELETE RESTRICT,
        FOREIGN KEY (PlaceId) REFERENCES Places(Id) ON DELETE RESTRICT
      );
      ''');

    Conn.ExecSQL('''
      CREATE INDEX IF NOT EXISTS IDX_StockMovements_CreatedAt
      ON StockMovements (CreatedAt);
      ''');

  finally
    Conn.Free;
  end;
end;

end.

