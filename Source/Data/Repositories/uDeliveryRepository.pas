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
  Item: TPlaceAvailability;
begin
  var List := TList<TPlaceAvailability>.Create;
  var Conn := TDbManager.CreateConnection;
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT place.Id AS PlaceId, place.WarehouseId, warehouse.Name AS WarehouseName,
             place.Name AS PlaceName, place.Capacity AS TotalCapacity,
             COALESCE(SUM(allocation.Amount), 0) AS UsedAmount
      FROM Places place
      JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
      LEFT JOIN BatchAllocations allocation ON allocation.PlaceId = place.Id
      WHERE (:WarehouseId = 0 OR place.WarehouseId = :WarehouseId)
      GROUP BY place.Id, place.WarehouseId, warehouse.Name, place.Name, place.Capacity
      ORDER BY warehouse.Id, place.Id
      ''';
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
  Alloc: TBatchAllocationEntity;
begin
  var Conn := TDbManager.CreateConnection;
  var Query := TFDQuery.Create(nil);
  try
    Conn.Connected := True;
    Conn.StartTransaction;
    try
      Query.Connection := Conn;

      Query.SQL.Text := '''
        INSERT INTO Batches (BatchNumber, GoodId, InitialAmount, CreatedAt)
        VALUES (:BatchNumber, :GoodId, :InitialAmount, :CreatedAt)
        ''';
      Query.ParamByName('BatchNumber').AsString := ABatch.BatchNumber;
      Query.ParamByName('GoodId').AsInteger := ABatch.GoodId;
      Query.ParamByName('InitialAmount').AsInteger := ABatch.InitialAmount;
      Query.ParamByName('CreatedAt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss', ABatch.CreatedAt);
      Query.ExecSQL;

      var BatchId := Conn.GetLastAutoGenValue('');

      Query.SQL.Text := '''
        INSERT INTO BatchAllocations (BatchId, PlaceId, Amount)
        VALUES (:BatchId, :PlaceId, :Amount)
        ''';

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
  ShouldFree: Boolean;
  Alloc: TBatchAllocationEntity;
begin
  var Conn := TDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;

    Query.SQL.Text := '''
      INSERT INTO Batches (BatchNumber, GoodId, InitialAmount, CreatedAt)
      VALUES (:BatchNumber, :GoodId, :InitialAmount, :CreatedAt)
      ''';
    Query.ParamByName('BatchNumber').AsString := ABatch.BatchNumber;
    Query.ParamByName('GoodId').AsInteger := ABatch.GoodId;
    Query.ParamByName('InitialAmount').AsInteger := ABatch.InitialAmount;
    Query.ParamByName('CreatedAt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', ABatch.CreatedAt);
    Query.ExecSQL;

    var BatchId := Conn.GetLastAutoGenValue('');

    Query.SQL.Text := '''
      INSERT INTO BatchAllocations (BatchId, PlaceId, Amount)
      VALUES (:BatchId, :PlaceId, :Amount)
      ''';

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

