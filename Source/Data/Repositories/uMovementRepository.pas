unit uMovementRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uMovementDto, uMessages;

type
  TMovementRepository = class
  public
    class function GetAvailableAllocations(AWarehouseId: Integer = 0): TStockAllocationRowArray;
    class function GetAllocationById(AAllocationId: Integer; out ARow: TStockAllocationRow): Boolean;
    class procedure MoveAllocation(ASourceAllocationId, ABatchId, ADestPlaceId, AMoveAmount: Integer);
  end;

implementation

class function TMovementRepository.GetAvailableAllocations(
  AWarehouseId: Integer): TStockAllocationRowArray;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
  List: TList<TStockAllocationRow>;
  Row: TStockAllocationRow;
begin
  List := TList<TStockAllocationRow>.Create;
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text :=
      'SELECT ba.Id AS AllocationId, b.Id AS BatchId, b.BatchNumber, ' +
      '       g.Id AS GoodId, g.Name AS GoodName, ' +
      '       w.Id AS WarehouseId, w.Name AS WarehouseName, ' +
      '       p.Id AS PlaceId, p.Name AS PlaceName, ba.Amount ' +
      'FROM BatchAllocations ba ' +
      'JOIN Batches b ON b.Id = ba.BatchId ' +
      'JOIN Goods g ON g.Id = b.GoodId ' +
      'JOIN Places p ON p.Id = ba.PlaceId ' +
      'JOIN Warehouses w ON w.Id = p.WarehouseId ' +
      'WHERE ba.Amount > 0 AND (:WarehouseId = 0 OR w.Id = :WarehouseId) ' +
      'ORDER BY w.Name, p.Name, g.Name, b.Id';
    Query.ParamByName('WarehouseId').AsInteger := AWarehouseId;
    Query.Open;

    while not Query.Eof do
    begin
      Row.AllocationId := Query.FieldByName('AllocationId').AsInteger;
      Row.BatchId := Query.FieldByName('BatchId').AsInteger;
      Row.BatchNumber := Query.FieldByName('BatchNumber').AsString;
      Row.GoodId := Query.FieldByName('GoodId').AsInteger;
      Row.GoodName := Query.FieldByName('GoodName').AsString;
      Row.WarehouseId := Query.FieldByName('WarehouseId').AsInteger;
      Row.WarehouseName := Query.FieldByName('WarehouseName').AsString;
      Row.PlaceId := Query.FieldByName('PlaceId').AsInteger;
      Row.PlaceName := Query.FieldByName('PlaceName').AsString;
      Row.Amount := Query.FieldByName('Amount').AsInteger;
      List.Add(Row);
      Query.Next;
    end;

    Result := List.ToArray;
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
    List.Free;
  end;
end;

class function TMovementRepository.GetAllocationById(AAllocationId: Integer;
  out ARow: TStockAllocationRow): Boolean;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
begin
  ARow := Default(TStockAllocationRow);
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text :=
      'SELECT ba.Id AS AllocationId, b.Id AS BatchId, b.BatchNumber, ' +
      '       g.Id AS GoodId, g.Name AS GoodName, ' +
      '       w.Id AS WarehouseId, w.Name AS WarehouseName, ' +
      '       p.Id AS PlaceId, p.Name AS PlaceName, ba.Amount ' +
      'FROM BatchAllocations ba ' +
      'JOIN Batches b ON b.Id = ba.BatchId ' +
      'JOIN Goods g ON g.Id = b.GoodId ' +
      'JOIN Places p ON p.Id = ba.PlaceId ' +
      'JOIN Warehouses w ON w.Id = p.WarehouseId ' +
      'WHERE ba.Id = :AllocationId';
    Query.ParamByName('AllocationId').AsInteger := AAllocationId;
    Query.Open;

    Result := not Query.IsEmpty;
    if Result then
    begin
      ARow.AllocationId := Query.FieldByName('AllocationId').AsInteger;
      ARow.BatchId := Query.FieldByName('BatchId').AsInteger;
      ARow.BatchNumber := Query.FieldByName('BatchNumber').AsString;
      ARow.GoodId := Query.FieldByName('GoodId').AsInteger;
      ARow.GoodName := Query.FieldByName('GoodName').AsString;
      ARow.WarehouseId := Query.FieldByName('WarehouseId').AsInteger;
      ARow.WarehouseName := Query.FieldByName('WarehouseName').AsString;
      ARow.PlaceId := Query.FieldByName('PlaceId').AsInteger;
      ARow.PlaceName := Query.FieldByName('PlaceName').AsString;
      ARow.Amount := Query.FieldByName('Amount').AsInteger;
    end;
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
  end;
end;

class procedure TMovementRepository.MoveAllocation(ASourceAllocationId, ABatchId,
  ADestPlaceId, AMoveAmount: Integer);
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
  ExistingDestAllocId: Integer;
begin
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;

    Query.SQL.Text :=
      'UPDATE BatchAllocations ' +
      'SET Amount = Amount - :MoveAmount ' +
      'WHERE Id = :SourceId';
    Query.ParamByName('MoveAmount').AsInteger := AMoveAmount;
    Query.ParamByName('SourceId').AsInteger := ASourceAllocationId;
    Query.ExecSQL;

    Query.SQL.Text := 'DELETE FROM BatchAllocations WHERE Id = :SourceId AND Amount <= 0';
    Query.ParamByName('SourceId').AsInteger := ASourceAllocationId;
    Query.ExecSQL;

    Query.SQL.Text :=
      'SELECT Id FROM BatchAllocations ' +
      'WHERE BatchId = :BatchId AND PlaceId = :DestPlaceId';
    Query.ParamByName('BatchId').AsInteger := ABatchId;
    Query.ParamByName('DestPlaceId').AsInteger := ADestPlaceId;
    Query.Open;

    if not Query.IsEmpty then
    begin
      ExistingDestAllocId := Query.FieldByName('Id').AsInteger;
      Query.Close;

      Query.SQL.Text :=
        'UPDATE BatchAllocations ' +
        'SET Amount = Amount + :MoveAmount ' +
        'WHERE Id = :DestAllocId';
      Query.ParamByName('MoveAmount').AsInteger := AMoveAmount;
      Query.ParamByName('DestAllocId').AsInteger := ExistingDestAllocId;
      Query.ExecSQL;
    end
    else
    begin
      Query.Close;

      Query.SQL.Text :=
        'INSERT INTO BatchAllocations (BatchId, PlaceId, Amount) ' +
        'VALUES (:BatchId, :DestPlaceId, :MoveAmount)';
      Query.ParamByName('BatchId').AsInteger := ABatchId;
      Query.ParamByName('DestPlaceId').AsInteger := ADestPlaceId;
      Query.ParamByName('MoveAmount').AsInteger := AMoveAmount;
      Query.ExecSQL;
    end;
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
  end;
end;

end.

