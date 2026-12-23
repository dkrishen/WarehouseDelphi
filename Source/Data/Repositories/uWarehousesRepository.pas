unit uWarehousesRepository;

interface

uses
  System.SysUtils, FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB,
  uSoftDeleteRepository, uWarehouseEntity, uMessages, uDbConnection ;

type
  TWarehousesRepository = class(TSoftDeleteRepository<TWarehouseEntity>)
  protected
    class function GetTableName: string; override;
    class function GetSelectColumns: string; override;
    class function MapRowToEntity(AQuery: TFDQuery): TWarehouseEntity; override;
  public
    class function Add(const AEntity: TWarehouseEntity): Integer;
    class procedure Update(const AEntity: TWarehouseEntity);
    class function GetStoredGoodsAmount(AWarehouseId: Integer): Integer;
  end;

implementation

class function TWarehousesRepository.GetTableName: string;
begin
  Result := 'Warehouses';
end;

class function TWarehousesRepository.GetSelectColumns: string;
begin
  Result := 'Id, Name, Capacity';
end;

class function TWarehousesRepository.MapRowToEntity(AQuery: TFDQuery): TWarehouseEntity;
begin
  Result := TWarehouseEntity.Create;
  Result.Id := AQuery.FieldByName('Id').AsInteger;
  Result.Name := AQuery.FieldByName('Name').AsString;
  Result.Capacity := AQuery.FieldByName('Capacity').AsInteger;
end;

class function TWarehousesRepository.Add(const AEntity: TWarehouseEntity): Integer;
begin
  Result := ExecuteInsert(
    'INSERT INTO Warehouses (Name, Capacity) VALUES (:Name, :Capacity)',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Name').AsString := AEntity.Name.Trim;
      Params.ParamByName('Capacity').AsInteger := AEntity.Capacity;
    end
  );
end;

class procedure TWarehousesRepository.Update(const AEntity: TWarehouseEntity);
begin
  if AEntity.Id <= 0 then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);

  ExecuteCommand(
    'UPDATE Warehouses SET Name = :Name, Capacity = :Capacity WHERE Id = :Id',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Id').AsInteger := AEntity.Id;
      Params.ParamByName('Name').AsString := AEntity.Name.Trim;
      Params.ParamByName('Capacity').AsInteger := AEntity.Capacity;
    end
  );
end;

class function TWarehousesRepository.GetStoredGoodsAmount(AWarehouseId: Integer): Integer;
begin
  var Conn := TDbManager.CreateConnection;
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT COALESCE(SUM(allocation.Amount), 0) AS StoredAmount
      FROM BatchAllocations allocation
      JOIN Places place ON place.Id = allocation.PlaceId
      WHERE place.WarehouseId = :WarehouseId AND allocation.Amount > 0
      ''';
    Query.ParamByName('WarehouseId').AsInteger := AWarehouseId;
    Query.Open;

    Result := Query.FieldByName('StoredAmount').AsInteger;
  finally
    Query.Free;
    Conn.Free;
  end;
end;


end.

