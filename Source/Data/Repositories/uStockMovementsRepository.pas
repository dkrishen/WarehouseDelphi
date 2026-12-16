unit uStockMovementsRepository;

interface

uses
  System.SysUtils, FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB, uDbConnection,
  uBaseRepository, uStockMovementEntity, uStockMovementDto, System.Generics.Collections;

type
  TStockMovementsRepository = class(TBaseRepository<TStockMovementEntity>)
  protected
    class function GetTableName: string; override;
    class function GetSelectColumns: string; override;
    class function MapRowToEntity(AQuery: TFDQuery): TStockMovementEntity; override;
  public
    class function Add(const AEntity: TStockMovementEntity): Integer;
    class function GetHistory(const AOperationTypeFilter: string): TStockMovementRowArray;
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
  Result := ExecuteInsert(
    'INSERT INTO StockMovements ' +
    '  (OperationType, BatchId, GoodId, PlaceId, DeltaAmount, CreatedAt, Note) ' +
    'VALUES ' +
    '  (:OperationType, :BatchId, :GoodId, :PlaceId, :DeltaAmount, :CreatedAt, :Note)',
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
  const AOperationTypeFilter: string): TStockMovementRowArray;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
  List: TList<TStockMovementRow>;
  Row: TStockMovementRow;
begin
  List := TList<TStockMovementRow>.Create;
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text :=
      'SELECT sm.Id, sm.CreatedAt, sm.OperationType, ' +
      '       b.BatchNumber, g.Name AS GoodName, ' +
      '       w.Name AS WarehouseName, p.Name AS PlaceName, ' +
      '       sm.DeltaAmount, COALESCE(sm.Note, '''') AS Note ' +
      'FROM StockMovements sm ' +
      'JOIN Batches b ON b.Id = sm.BatchId ' +
      'JOIN Goods g ON g.Id = sm.GoodId ' +
      'JOIN Places p ON p.Id = sm.PlaceId ' +
      'JOIN Warehouses w ON w.Id = p.WarehouseId ' +
      'WHERE (:OpType = '''' OR sm.OperationType = :OpType) ' +
      'ORDER BY sm.CreatedAt DESC, sm.Id DESC';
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


end.

