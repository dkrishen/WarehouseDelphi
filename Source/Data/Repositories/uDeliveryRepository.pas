unit uDeliveryRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uBatchEntity, uBatchAllocationEntity;

type
  TPlaceAvailability = record
    PlaceId: Integer;
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceName: string;
    TotalCapacity: Integer;
    UsedAmount: Integer;
    function FreeCapacity: Integer;
  end;

  TPlaceAvailabilityArray = TArray<TPlaceAvailability>;

  TDeliveryRepository = class
  public
    class function GetPlacesAvailability(AWarehouseId: Integer = 0): TPlaceAvailabilityArray;
    class function CreateDeliveryTransaction(const ABatch: TBatchEntity;
      const AAllocations: TBatchAllocationEntityArray): Integer;
      class function SaveBatchWithAllocations(const ABatch: TBatchEntity;
  const AAllocations: TBatchAllocationEntityArray): Integer;
  end;

implementation

function TPlaceAvailability.FreeCapacity: Integer;
begin
  Result := TotalCapacity - UsedAmount;
  if Result < 0 then
    Result := 0;
end;

class function TDeliveryRepository.GetPlacesAvailability(AWarehouseId: Integer): TPlaceAvailabilityArray;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  List: TList<TPlaceAvailability>;
  Item: TPlaceAvailability;
begin
  List := TList<TPlaceAvailability>.Create;
  Conn := TDbManager.CreateConnection;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text :=
      'SELECT p.Id AS PlaceId, p.WarehouseId, w.Name AS WarehouseName, ' +
      '       p.Name AS PlaceName, p.Capacity AS TotalCapacity, ' +
      '       COALESCE(SUM(ba.Amount), 0) AS UsedAmount ' +
      'FROM Places p ' +
      'JOIN Warehouses w ON w.Id = p.WarehouseId ' +
      'LEFT JOIN BatchAllocations ba ON ba.PlaceId = p.Id ' +
      'WHERE (:WarehouseId = 0 OR p.WarehouseId = :WarehouseId) ' +
      'GROUP BY p.Id, p.WarehouseId, w.Name, p.Name, p.Capacity ' +
      'ORDER BY w.Id, p.Id';
    Query.ParamByName('WarehouseId').AsInteger := AWarehouseId;
    Query.Open;

    while not Query.Eof do
    begin
      Item.PlaceId := Query.FieldByName('PlaceId').AsInteger;
      Item.WarehouseId := Query.FieldByName('WarehouseId').AsInteger;
      Item.WarehouseName := Query.FieldByName('WarehouseName').AsString;
      Item.PlaceName := Query.FieldByName('PlaceName').AsString;
      Item.TotalCapacity := Query.FieldByName('TotalCapacity').AsInteger;
      Item.UsedAmount := Query.FieldByName('UsedAmount').AsInteger;
      List.Add(Item);
      Query.Next;
    end;

    Result := List.ToArray;
  finally
    Query.Free;
    Conn.Free;
    List.Free;
  end;
end;

class function TDeliveryRepository.CreateDeliveryTransaction(const ABatch: TBatchEntity;
  const AAllocations: TBatchAllocationEntityArray): Integer;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  BatchId: Integer;
  Alloc: TBatchAllocationEntity;
begin
  Conn := TDbManager.CreateConnection;
  Query := TFDQuery.Create(nil);
  try
    Conn.Connected := True;
    Conn.StartTransaction;
    try
      Query.Connection := Conn;

      Query.SQL.Text :=
        'INSERT INTO Batches (BatchNumber, GoodId, InitialAmount, CreatedAt) ' +
        'VALUES (:BatchNumber, :GoodId, :InitialAmount, :CreatedAt)';
      Query.ParamByName('BatchNumber').AsString := ABatch.BatchNumber;
      Query.ParamByName('GoodId').AsInteger := ABatch.GoodId;
      Query.ParamByName('InitialAmount').AsInteger := ABatch.InitialAmount;
      Query.ParamByName('CreatedAt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', ABatch.CreatedAt);
      Query.ExecSQL;

      BatchId := Conn.GetLastAutoGenValue('');

      Query.SQL.Text :=
        'INSERT INTO BatchAllocations (BatchId, PlaceId, Amount) ' +
        'VALUES (:BatchId, :PlaceId, :Amount)';

      for Alloc in AAllocations do
      begin
        if Alloc.Amount <= 0 then
          Continue;
        Query.ParamByName('BatchId').AsInteger := BatchId;
        Query.ParamByName('PlaceId').AsInteger := Alloc.PlaceId;
        Query.ParamByName('Amount').AsInteger := Alloc.Amount;
        Query.ExecSQL;
      end;

      Conn.Commit;
      Result := BatchId;
    except
      Conn.Rollback;
      raise;
    end;
  finally
    Query.Free;
    Conn.Free;
  end;
end;

class function TDeliveryRepository.SaveBatchWithAllocations(const ABatch: TBatchEntity;
  const AAllocations: TBatchAllocationEntityArray): Integer;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
  BatchId: Integer;
  Alloc: TBatchAllocationEntity;
begin
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;

    Query.SQL.Text :=
      'INSERT INTO Batches (BatchNumber, GoodId, InitialAmount, CreatedAt) ' +
      'VALUES (:BatchNumber, :GoodId, :InitialAmount, :CreatedAt)';
    Query.ParamByName('BatchNumber').AsString := ABatch.BatchNumber;
    Query.ParamByName('GoodId').AsInteger := ABatch.GoodId;
    Query.ParamByName('InitialAmount').AsInteger := ABatch.InitialAmount;
    Query.ParamByName('CreatedAt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', ABatch.CreatedAt);
    Query.ExecSQL;

    BatchId := Conn.GetLastAutoGenValue('');

    Query.SQL.Text :=
      'INSERT INTO BatchAllocations (BatchId, PlaceId, Amount) ' +
      'VALUES (:BatchId, :PlaceId, :Amount)';

    for Alloc in AAllocations do
    begin
      if Alloc.Amount <= 0 then
        Continue;
      Query.ParamByName('BatchId').AsInteger := BatchId;
      Query.ParamByName('PlaceId').AsInteger := Alloc.PlaceId;
      Query.ParamByName('Amount').AsInteger := Alloc.Amount;
      Query.ExecSQL;
    end;

    Result := BatchId;
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
  end;
end;

end.

