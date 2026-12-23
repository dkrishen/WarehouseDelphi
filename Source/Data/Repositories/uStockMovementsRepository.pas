unit uStockMovementsRepository;

interface

uses
  System.SysUtils, FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB, uDbConnection,
  uBaseRepository, uStockMovementEntity, uStockMovementDto, System.Generics.Collections, uStockSnapshotDto;

type
  TStockMovementsRepository = class(TBaseRepository<TStockMovementEntity>)
  protected
    class function GetTableName: string; override;
    class function GetSelectColumns: string; override;
    class function MapRowToEntity(AQuery: TFDQuery): TStockMovementEntity; override;
  public
    class function Add(const AEntity: TStockMovementEntity): Integer;
    class function GetHistory(const AOperationTypeFilter: string): TArray<TStockMovementRow>;
    class function GetStockSnapshotAt(ATargetDateTime: TDateTime;
      AGroupByGoodOnly: Boolean): TArray<TStockSnapshotRow>;
  end;

implementation

class function TStockMovementsRepository.GetTableName: string;
begin
  Result := 'StockMovements';
end;

class function TStockMovementsRepository.GetSelectColumns: string;
begin
  Result := 'Id, OperationType, BatchId, GoodId, PlaceId, DeltaAmount, CreatedAt, Note';
end;

class function TStockMovementsRepository.MapRowToEntity(AQuery: TFDQuery): TStockMovementEntity;
begin
  Result := TStockMovementEntity.Create;
  Result.Id := AQuery.FieldByName('Id').AsInteger;
  Result.OperationType := AQuery.FieldByName('OperationType').AsString;
  Result.BatchId := AQuery.FieldByName('BatchId').AsInteger;
  Result.GoodId := AQuery.FieldByName('GoodId').AsInteger;
  Result.PlaceId := AQuery.FieldByName('PlaceId').AsInteger;
  Result.DeltaAmount := AQuery.FieldByName('DeltaAmount').AsInteger;
  Result.CreatedAt := StrToDateTime(AQuery.FieldByName('CreatedAt').AsString);
  Result.Note := AQuery.FieldByName('Note').AsString;
end;

class function TStockMovementsRepository.Add(const AEntity: TStockMovementEntity): Integer;
begin
  Result := ExecuteInsert('''
    INSERT INTO StockMovements
      (OperationType, BatchId, GoodId, PlaceId, DeltaAmount, CreatedAt, Note)
    VALUES
      (:OperationType, :BatchId, :GoodId, :PlaceId, :DeltaAmount, :CreatedAt, :Note)
    ''',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('OperationType').AsString := AEntity.OperationType;
      Params.ParamByName('BatchId').AsInteger := AEntity.BatchId;
      Params.ParamByName('GoodId').AsInteger := AEntity.GoodId;
      Params.ParamByName('PlaceId').AsInteger := AEntity.PlaceId;
      Params.ParamByName('DeltaAmount').AsInteger := AEntity.DeltaAmount;
      Params.ParamByName('CreatedAt').AsString := FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', AEntity.CreatedAt);

      if AEntity.Note.IsEmpty then
        Params.ParamByName('Note').Clear
      else
        Params.ParamByName('Note').AsString := AEntity.Note;
    end
  );
end;

class function TStockMovementsRepository.GetHistory(
  const AOperationTypeFilter: string): TArray<TStockMovementRow>;
var
  ShouldFree: Boolean;
  Row: TStockMovementRow;
begin
  var List := TList<TStockMovementRow>.Create;
  var Conn := TDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT movement.Id, movement.CreatedAt, movement.OperationType,
             batch.BatchNumber, good.Name AS GoodName,
             warehouse.Name AS WarehouseName, place.Name AS PlaceName,
             movement.DeltaAmount, COALESCE(movement.Note, '') AS Note
      FROM StockMovements movement
      JOIN Batches batch ON batch.Id = movement.BatchId
      JOIN Goods good ON good.Id = movement.GoodId
      JOIN Places place ON place.Id = movement.PlaceId
      JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
      WHERE (:OpType = '' OR movement.OperationType = :OpType)
      ORDER BY movement.CreatedAt DESC, movement.Id DESC
      ''';
    Query.ParamByName('OpType').AsString := AOperationTypeFilter.Trim;
    Query.Open;

    while not Query.Eof do
    begin
      Row.Id := Query.FieldByName('Id').AsInteger;
      Row.CreatedAt := Query.FieldByName('CreatedAt').AsString;
      Row.OperationType := Query.FieldByName('OperationType').AsString;
      Row.BatchNumber := Query.FieldByName('BatchNumber').AsString;
      Row.GoodName := Query.FieldByName('GoodName').AsString;
      Row.WarehouseName := Query.FieldByName('WarehouseName').AsString;
      Row.PlaceName := Query.FieldByName('PlaceName').AsString;
      Row.DeltaAmount := Query.FieldByName('DeltaAmount').AsInteger;
      Row.Note := Query.FieldByName('Note').AsString;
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

class function TStockMovementsRepository.GetStockSnapshotAt(
  ATargetDateTime: TDateTime; AGroupByGoodOnly: Boolean): TArray<TStockSnapshotRow>;
var
  ShouldFree: Boolean;
  Row: TStockSnapshotRow;
begin
  var List := TList<TStockSnapshotRow>.Create;
  var Conn := TDbManager.CreateConnection(ShouldFree);
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    var TargetDateTime := FormatDateTime('yyyy-mm-dd hh:nn:ss', ATargetDateTime);

    if AGroupByGoodOnly then
    begin
      Query.SQL.Text := '''
        SELECT good.Id AS GoodId, good.Name AS GoodName, good.Cost AS UnitCost,
               SUM(movement.DeltaAmount) AS Amount
        FROM StockMovements movement
        INNER JOIN Goods good ON good.Id = movement.GoodId
        WHERE datetime(movement.CreatedAt) <= datetime(:TargetDateTime)
        GROUP BY good.Id, good.Name, good.Cost
        HAVING SUM(movement.DeltaAmount) > 0
        ORDER BY good.Name
        ''';
    end
    else
    begin
      Query.SQL.Text := '''
        SELECT good.Id AS GoodId, good.Name AS GoodName, good.Cost AS UnitCost,
               warehouse.Id AS WarehouseId, warehouse.Name AS WarehouseName,
               place.Id AS PlaceId, place.Name AS PlaceName,
               SUM(movement.DeltaAmount) AS Amount
        FROM StockMovements movement
        INNER JOIN Goods good ON good.Id = movement.GoodId
        INNER JOIN Places place ON place.Id = movement.PlaceId
        INNER JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
        WHERE datetime(movement.CreatedAt) <= datetime(:TargetDateTime)
        GROUP BY good.Id, good.Name, good.Cost, warehouse.Id, warehouse.Name, place.Id, place.Name
        HAVING SUM(movement.DeltaAmount) > 0
        ORDER BY warehouse.Name, place.Name, good.Name
        ''';
    end;

    Query.ParamByName('TargetDateTime').AsString := TargetDateTime;
    Query.Open;

    while not Query.Eof do
    begin
      Row := Default(TStockSnapshotRow);
      Row.GoodId := Query.FieldByName('GoodId').AsInteger;
      Row.GoodName := Query.FieldByName('GoodName').AsString;
      Row.UnitCost := Query.FieldByName('UnitCost').AsCurrency;
      Row.Amount := Query.FieldByName('Amount').AsInteger;

      if not AGroupByGoodOnly then
      begin
        Row.WarehouseId := Query.FieldByName('WarehouseId').AsInteger;
        Row.WarehouseName := Query.FieldByName('WarehouseName').AsString;
        Row.PlaceId := Query.FieldByName('PlaceId').AsInteger;
        Row.PlaceName := Query.FieldByName('PlaceName').AsString;
      end;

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

end.

