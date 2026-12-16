unit uDispatchRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uDispatchDto;

type
  TDispatchRepository = class
  public
    class function GetGoodAllocationsFIFO(AGoodId: Integer;
      ABatchId: Integer = 0): TDispatchAllocationRowArray;
    class procedure DeductAllocation(AAllocationId, ADeductAmount: Integer);
  end;

implementation

class function TDispatchRepository.GetGoodAllocationsFIFO(AGoodId: Integer;
  ABatchId: Integer): TDispatchAllocationRowArray;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
  List: TList<TDispatchAllocationRow>;
  Row: TDispatchAllocationRow;
begin
  List := TList<TDispatchAllocationRow>.Create;
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text :=
      'SELECT ba.Id AS AllocationId, b.Id AS BatchId, b.BatchNumber, ' +
      '       b.CreatedAt AS BatchCreatedAt, b.GoodId, ' +
      '       w.Id AS WarehouseId, w.Name AS WarehouseName, ' +
      '       p.Id AS PlaceId, p.Name AS PlaceName, ba.Amount ' +
      'FROM BatchAllocations ba ' +
      'JOIN Batches b ON b.Id = ba.BatchId ' +
      'JOIN Places p ON p.Id = ba.PlaceId ' +
      'JOIN Warehouses w ON w.Id = p.WarehouseId ' +
      'WHERE b.GoodId = :GoodId AND ba.Amount > 0 ' +
      '  AND (:BatchId = 0 OR b.Id = :BatchId) ' +
      'ORDER BY b.CreatedAt ASC, b.Id ASC, w.Id ASC, p.Id ASC';
    Query.ParamByName('GoodId').AsInteger := AGoodId;
    Query.ParamByName('BatchId').AsInteger := ABatchId;
    Query.Open;

    while not Query.Eof do
    begin
      Row.AllocationId := Query.FieldByName('AllocationId').AsInteger;
      Row.BatchId := Query.FieldByName('BatchId').AsInteger;
      Row.BatchNumber := Query.FieldByName('BatchNumber').AsString;
      Row.BatchCreatedAt := Query.FieldByName('BatchCreatedAt').AsString;
      Row.GoodId := Query.FieldByName('GoodId').AsInteger;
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

class procedure TDispatchRepository.DeductAllocation(AAllocationId, ADeductAmount: Integer);
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
begin
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;

    Query.SQL.Text :=
      'UPDATE BatchAllocations ' +
      'SET Amount = Amount - :DeductAmount ' +
      'WHERE Id = :AllocationId';
    Query.ParamByName('DeductAmount').AsInteger := ADeductAmount;
    Query.ParamByName('AllocationId').AsInteger := AAllocationId;
    Query.ExecSQL;

    Query.SQL.Text :=
      'DELETE FROM BatchAllocations WHERE Id = :AllocationId AND Amount <= 0';
    Query.ParamByName('AllocationId').AsInteger := AAllocationId;
    Query.ExecSQL;
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
  end;
end;

end.

