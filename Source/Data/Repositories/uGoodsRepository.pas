unit uGoodsRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client, uGoodLocationDto,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uSoftDeleteRepository, uGoodEntity, uMessages, uGoodStockDto;

type


  TGoodsRepository = class(TSoftDeleteRepository<TGoodEntity>)
  protected
    class function GetTableName: string; override;
    class function GetSelectColumns: string; override;
    class function MapRowToEntity(AQuery: TFDQuery): TGoodEntity; override;
  public
    class function GetAllWithStock: TArray<TGoodStockRow>;
    class function Add(const AEntity: TGoodEntity): Integer;
    class procedure Update(const AEntity: TGoodEntity);
    class function GetLocationsByGoodId(AGoodId: Integer; AGroupByBatches: Boolean): TArray<TGoodLocationRow>;
  end;

implementation

class function TGoodsRepository.GetTableName: string;
begin
  Result := 'Goods';
end;

class function TGoodsRepository.GetSelectColumns: string;
begin
  Result := 'Id, Name, Cost';
end;

class function TGoodsRepository.MapRowToEntity(AQuery: TFDQuery): TGoodEntity;
begin
  Result := TGoodEntity.Create;
  Result.Id := AQuery.FieldByName('Id').AsInteger;
  Result.Name := AQuery.FieldByName('Name').AsString;
  Result.Cost := AQuery.FieldByName('Cost').AsCurrency;
end;

class function TGoodsRepository.Add(const AEntity: TGoodEntity): Integer;
begin
  Result := ExecuteInsert(
    'INSERT INTO Goods (Name, Cost) VALUES (:Name, :Cost)',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Name').AsString := AEntity.Name.Trim;
      Params.ParamByName('Cost').AsCurrency := AEntity.Cost;
    end
  );
end;

class procedure TGoodsRepository.Update(const AEntity: TGoodEntity);
begin
  if AEntity.Id <= 0 then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);

  ExecuteCommand(
    'UPDATE Goods SET Name = :Name, Cost = :Cost WHERE Id = :Id',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Id').AsInteger := AEntity.Id;
      Params.ParamByName('Name').AsString := AEntity.Name.Trim;
      Params.ParamByName('Cost').AsCurrency := AEntity.Cost;
    end
  );
end;

class function TGoodsRepository.GetAllWithStock: TArray<TGoodStockRow>;
var
  Row: TGoodStockRow;
begin
  var List := TList<TGoodStockRow>.Create;
  var Conn := TDbManager.CreateConnection;
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT good.Id, good.Name, good.Cost,
             COALESCE(SUM(allocation.Amount), 0) AS TotalAmount
      FROM Goods good
      LEFT JOIN Batches batch ON batch.GoodId = good.Id
      LEFT JOIN BatchAllocations allocation ON allocation.BatchId = batch.Id
      WHERE good.IsDeleted = 0
      GROUP BY good.Id, good.Name, good.Cost
      ORDER BY good.Id
      ''';
    Query.Open;

    while not Query.Eof do
    begin
      Row.Id := Query.FieldByName('Id').AsInteger;
      Row.Name := Query.FieldByName('Name').AsString;
      Row.Cost := Query.FieldByName('Cost').AsCurrency;
      Row.TotalAmount := Query.FieldByName('TotalAmount').AsInteger;
      List.Add(Row);
      Query.Next;
    end;

    Result := List.ToArray;
  finally
    Query.Free;
    Conn.Free;
    List.Free;
  end;
end;

class function TGoodsRepository.GetLocationsByGoodId(AGoodId: Integer;
  AGroupByBatches: Boolean): TArray<TGoodLocationRow>;
var
  Row: TGoodLocationRow;
begin
  var List := TList<TGoodLocationRow>.Create;
  var Conn := TDbManager.CreateConnection;
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    if AGroupByBatches then
    begin
    Query.SQL.Text := '''
      SELECT warehouse.Id AS WarehouseId, warehouse.Name AS WarehouseName,
             place.Id AS PlaceId, place.Name AS PlaceName,
             0 AS BatchId, SUM(allocation.Amount) AS TotalAmount
      FROM BatchAllocations allocation
      JOIN Batches batch ON batch.Id = allocation.BatchId
      JOIN Places place ON place.Id = allocation.PlaceId
      JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
      WHERE batch.GoodId = :GoodId AND allocation.Amount > 0
      GROUP BY warehouse.Id, warehouse.Name, place.Id, place.Name
      ORDER BY warehouse.Name, place.Name
      ''';
    end
    else
    begin
      Query.SQL.Text := '''
        SELECT warehouse.Id AS WarehouseId, warehouse.Name AS WarehouseName,
               place.Id AS PlaceId, place.Name AS PlaceName,
               batch.Id AS BatchId, allocation.Amount AS TotalAmount
        FROM BatchAllocations allocation
        JOIN Batches batch ON batch.Id = allocation.BatchId
        JOIN Places place ON place.Id = allocation.PlaceId
        JOIN Warehouses warehouse ON warehouse.Id = place.WarehouseId
        WHERE batch.GoodId = :GoodId AND allocation.Amount > 0
        ORDER BY warehouse.Name, place.Name, batch.Id
        ''';
    end;

    Query.ParamByName('GoodId').AsInteger := AGoodId;
    Query.Open;

    while not Query.Eof do
    begin
      Row.WarehouseId := Query.FieldByName('WarehouseId').AsInteger;
      Row.WarehouseName := Query.FieldByName('WarehouseName').AsString;
      Row.PlaceId := Query.FieldByName('PlaceId').AsInteger;
      Row.PlaceName := Query.FieldByName('PlaceName').AsString;
      Row.BatchId := Query.FieldByName('BatchId').AsInteger;
      Row.Amount := Query.FieldByName('TotalAmount').AsInteger;
      List.Add(Row);
      Query.Next;
    end;

    Result := List.ToArray;
  finally
    Query.Free;
    Conn.Free;
    List.Free;
  end;
end;

end.
