unit uMovementRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uMovementDto, uMessages, uRepositoryInterfaces;

type
  TMovementRepository = class(TInterfacedObject, IMovementRepository)
  private
    FDbManager: IDbManager;
  public
    function GetAvailableAllocations(AWarehouseId: Integer = 0): TArray<TStockAllocationRow>;
    function GetAllocationById(AAllocationId: Integer; out ARow: TStockAllocationRow): Boolean;
    procedure MoveAllocation(ASourceAllocationId, ABatchId, ADestPlaceId, AMoveAmount: Integer);
    constructor Create(const ADbManager: IDbManager);
  end;

implementation

constructor TMovementRepository.Create(const ADbManager: IDbManager);
begin
  inherited Create;
  FDbManager := ADbManager;
end;

function TMovementRepository.GetAvailableAllocations(
  AWarehouseId: Integer): TArray<TStockAllocationRow>;
var
  ShouldFree: Boolean;
  Row: TStockAllocationRow;
begin
  var List := TList<TStockAllocationRow>.Create;
  var Conn := FDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT allocation.Id AS AllocationId, batch.Id AS BatchId, batch.BatchNumber,
             good.Id AS GoodId, good.Name AS GoodName,
             warehouse.Id AS WarehouseId, warehouse.Name AS WarehouseName,
             place.Id AS PlaceId, place.Name AS PlaceName, allocation.Amount
      FROM BatchAllocations allocation
      JOIN Batches batch ON batch.Id = allocation.BatchId
      JOIN Goods good ON good.Id = batch.GoodId
      JOIN Places place ON place.Id = allocation.PlaceId
      JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
      WHERE allocation.Amount > 0 AND (:WarehouseId = 0 OR warehouse.Id = :WarehouseId)
      ORDER BY warehouse.Name, place.Name, good.Name, batch.Id
      ''';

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

function TMovementRepository.GetAllocationById(AAllocationId: Integer;
  out ARow: TStockAllocationRow): Boolean;
var
  ShouldFree: Boolean;
begin
  ARow := Default(TStockAllocationRow);
  var Conn := FDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT allocation.Id AS AllocationId, batch.Id AS BatchId, batch.BatchNumber,
             good.Id AS GoodId, good.Name AS GoodName,
             warehouse.Id AS WarehouseId, warehouse.Name AS WarehouseName,
             place.Id AS PlaceId, place.Name AS PlaceName, allocation.Amount
      FROM BatchAllocations allocation
      JOIN Batches batch ON batch.Id = allocation.BatchId
      JOIN Goods good ON good.Id = batch.GoodId
      JOIN Places place ON place.Id = allocation.PlaceId
      JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
      WHERE allocation.Id = :AllocationId
      ''';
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

procedure TMovementRepository.MoveAllocation(ASourceAllocationId, ABatchId,
  ADestPlaceId, AMoveAmount: Integer);
var
  ShouldFree: Boolean;
begin
  var Conn := FDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;

    Query.SQL.Text := '''
      UPDATE BatchAllocations
      SET Amount = Amount - :MoveAmount
      WHERE Id = :SourceId
      ''';
    Query.ParamByName('MoveAmount').AsInteger := AMoveAmount;
    Query.ParamByName('SourceId').AsInteger := ASourceAllocationId;
    Query.ExecSQL;

    Query.SQL.Text := 'DELETE FROM BatchAllocations WHERE Id = :SourceId AND Amount <= 0';
    Query.ParamByName('SourceId').AsInteger := ASourceAllocationId;
    Query.ExecSQL;

    Query.SQL.Text := '''
      SELECT Id FROM BatchAllocations
      WHERE BatchId = :BatchId AND PlaceId = :DestPlaceId
      ''';
    Query.ParamByName('BatchId').AsInteger := ABatchId;
    Query.ParamByName('DestPlaceId').AsInteger := ADestPlaceId;
    Query.Open;

    if not Query.IsEmpty then
    begin
      var ExistingDestAllocId := Query.FieldByName('Id').AsInteger;
      Query.Close;

      Query.SQL.Text := '''
        UPDATE BatchAllocations
        SET Amount = Amount + :MoveAmount
        WHERE Id = :DestAllocId
        ''';
      Query.ParamByName('MoveAmount').AsInteger := AMoveAmount;
      Query.ParamByName('DestAllocId').AsInteger := ExistingDestAllocId;
      Query.ExecSQL;
    end
    else
    begin
      Query.Close;

      Query.SQL.Text := '''
        INSERT INTO BatchAllocations (BatchId, PlaceId, Amount)
        VALUES (:BatchId, :DestPlaceId, :MoveAmount)
        ''';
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

