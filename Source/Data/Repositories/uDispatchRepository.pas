unit uDispatchRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uDispatchDto, uRepositoryInterfaces;

type
  TDispatchRepository = class(TInterfacedObject, IDispatchRepository)
  private
    FDbManager: IDbManager;
  public
    function GetGoodAllocationsFIFO(AGoodId: Integer;
      ABatchId: Integer = 0): TArray<TDispatchAllocationRow>;
    procedure DeductAllocation(AAllocationId, ADeductAmount: Integer);
    constructor Create(const ADbManager: IDbManager);
  end;

implementation

constructor TDispatchRepository.Create(const ADbManager: IDbManager);
begin
  inherited Create;
  FDbManager := ADbManager;
end;


function TDispatchRepository.GetGoodAllocationsFIFO(AGoodId: Integer;
  ABatchId: Integer): TArray<TDispatchAllocationRow>;
var
  ShouldFree: Boolean;
  Row: TDispatchAllocationRow;
begin
  var List := TList<TDispatchAllocationRow>.Create;
  var Conn := FDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT allocation.Id AS AllocationId, batch.Id AS BatchId, batch.BatchNumber,
             batch.CreatedAt AS BatchCreatedAt, batch.GoodId,
             warehouse.Id AS WarehouseId, warehouse.Name AS WarehouseName,
             place.Id AS PlaceId, place.Name AS PlaceName, allocation.Amount
      FROM BatchAllocations allocation
      JOIN Batches batch ON batch.Id = allocation.BatchId
      JOIN Places place ON place.Id = allocation.PlaceId
      JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
      WHERE batch.GoodId = :GoodId AND allocation.Amount > 0
        AND (:BatchId = 0 OR batch.Id = :BatchId)
      ORDER BY batch.CreatedAt ASC, batch.Id ASC, warehouse.Id ASC, place.Id ASC
      ''';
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

procedure TDispatchRepository.DeductAllocation(AAllocationId, ADeductAmount: Integer);
var
  ShouldFree: Boolean;
begin
  var Conn := FDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;

    Query.SQL.Text :=   '''
      UPDATE BatchAllocations
      SET Amount = Amount - :DeductAmount
      WHERE Id = :AllocationId
      ''';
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

