unit uPlacesRepository;

interface

uses
  System.SysUtils, FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB,
  uSoftDeleteRepository, uDbConnection, uPlaceEntity, uMessages;

type
  TPlacesRepository = class(TSoftDeleteRepository<TPlaceEntity>)
  protected
    class function GetTableName: string; override;
    class function GetSelectColumns: string; override;
    class function MapRowToEntity(AQuery: TFDQuery): TPlaceEntity; override;
  public
    class function GetByWarehouseId(AWarehouseId: Integer): TArray<TPlaceEntity>;
    class function GetTotalCapacityByWarehouse(AWarehouseId: Integer; AExcludePlaceId: Integer = 0): Integer;
    class function Add(const AEntity: TPlaceEntity): Integer;
    class function GetStoredGoodsAmount(APlaceId: Integer): Integer;
    class procedure Update(const AEntity: TPlaceEntity);
    class procedure DeleteByWarehouseId(AWarehouseId: Integer);
  end;

implementation

class function TPlacesRepository.GetTableName: string;
begin
  Result := 'Places';
end;

class function TPlacesRepository.GetSelectColumns: string;
begin
  Result := 'Id, WarehouseId, Name, Capacity';
end;

class function TPlacesRepository.MapRowToEntity(AQuery: TFDQuery): TPlaceEntity;
begin
  Result := TPlaceEntity.Create;
  Result.Id := AQuery.FieldByName('Id').AsInteger;
  Result.WarehouseId := AQuery.FieldByName('WarehouseId').AsInteger;
  Result.Name := AQuery.FieldByName('Name').AsString;
  Result.Capacity := AQuery.FieldByName('Capacity').AsInteger;
end;

class function TPlacesRepository.GetByWarehouseId(AWarehouseId: Integer): TArray<TPlaceEntity>;
begin
  var SQL := Format('SELECT %s FROM %s WHERE WarehouseId = :WarehouseId AND IsDeleted = 0 ORDER BY Id',
    [GetSelectColumns, GetTableName]);
  Result := ExecuteQueryList(SQL,
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('WarehouseId').AsInteger := AWarehouseId;
    end
  );
end;

class function TPlacesRepository.GetTotalCapacityByWarehouse(AWarehouseId: Integer;
  AExcludePlaceId: Integer): Integer;
begin
  var Conn := TDbManager.CreateConnection;
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT COALESCE(SUM(Capacity), 0) AS TotalCap
      FROM Places
      WHERE WarehouseId = :WarehouseId AND IsDeleted = 0 AND Id <> :ExcludeId
      ''';
    Query.ParamByName('WarehouseId').AsInteger := AWarehouseId;
    Query.ParamByName('ExcludeId').AsInteger := AExcludePlaceId;
    Query.Open;

    Result := Query.FieldByName('TotalCap').AsInteger;
  finally
    Query.Free;
    Conn.Free;
  end;
end;

class function TPlacesRepository.Add(const AEntity: TPlaceEntity): Integer;
begin
  Result := ExecuteInsert(
    'INSERT INTO Places (WarehouseId, Name, Capacity) VALUES (:WarehouseId, :Name, :Capacity)',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('WarehouseId').AsInteger := AEntity.WarehouseId;
      Params.ParamByName('Name').AsString := AEntity.Name.Trim;
      Params.ParamByName('Capacity').AsInteger := AEntity.Capacity;
    end
  );
end;

class procedure TPlacesRepository.Update(const AEntity: TPlaceEntity);
begin
  if AEntity.Id <= 0 then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);

  ExecuteCommand(
    'UPDATE Places SET Name = :Name, Capacity = :Capacity WHERE Id = :Id',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Id').AsInteger := AEntity.Id;
      Params.ParamByName('Name').AsString := AEntity.Name.Trim;
      Params.ParamByName('Capacity').AsInteger := AEntity.Capacity;
    end
  );
end;

class function TPlacesRepository.GetStoredGoodsAmount(APlaceId: Integer): Integer;
begin
  var Conn := TDbManager.CreateConnection;
  var Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := '''
      SELECT COALESCE(SUM(Amount), 0) AS StoredAmount
      FROM BatchAllocations
      WHERE PlaceId = :PlaceId AND Amount > 0
      ''';
    Query.ParamByName('PlaceId').AsInteger := APlaceId;
    Query.Open;

    Result := Query.FieldByName('StoredAmount').AsInteger;
  finally
    Query.Free;
    Conn.Free;
  end;
end;

class procedure TPlacesRepository.DeleteByWarehouseId(AWarehouseId: Integer);
var
  SQL: string;
begin
  if AWarehouseId <= 0 then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);

  SQL := '''
    UPDATE Places
    SET IsDeleted = 1, Name = Name || ' [Deleted]'
    WHERE WarehouseId = :WarehouseId AND IsDeleted = 0
    ''';

  ExecuteCommand(SQL,
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('WarehouseId').AsInteger := AWarehouseId;
    end
  );
end;


end.

