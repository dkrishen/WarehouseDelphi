unit uBaseRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uBaseEntity, uMessages, System.Rtti;

type
  TBaseRepository<T: TBaseEntity> = class
  protected
    class function GetTableName: string; virtual; abstract;
    class function GetSelectColumns: string; virtual; abstract;
    class function MapRowToEntity(AQuery: TFDQuery): T; virtual; abstract;

    class procedure ExecuteCommand(const ASQL: string; const ASetParams: TProc<TFDParams>);
    class function ExecuteInsert(const ASQL: string; const ASetParams: TProc<TFDParams>): Integer;
    class function ExecuteQueryList(const ASQL: string; const ASetParams: TProc<TFDParams>): TArray<T>;
    class function ExecuteScalar<T>(const ASQL: string; AParamBinder: TProc<TFDParams> = nil): T;
  public
    class function GetAll: TArray<T>; virtual;
    class function GetById(AId: Integer; out AEntity: T): Boolean; virtual;
    class procedure Delete(AId: Integer); virtual;
  end;

implementation

class procedure TBaseRepository<T>.ExecuteCommand(const ASQL: string;
  const ASetParams: TProc<TFDParams>);
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
begin
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := ASQL;
    if Assigned(ASetParams) then
      ASetParams(Query.Params);
    Query.ExecSQL;
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
  end;
end;

class function TBaseRepository<T>.ExecuteInsert(const ASQL: string;
  const ASetParams: TProc<TFDParams>): Integer;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
begin
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := ASQL;
    if Assigned(ASetParams) then
      ASetParams(Query.Params);
    Query.ExecSQL;

    Result := Conn.GetLastAutoGenValue('');
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
  end;
end;

class function TBaseRepository<T>.ExecuteScalar<T>(const ASQL: string; AParamBinder: TProc<TFDParams>): T;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  RawValue: Variant;
  ShouldFree: Boolean;
begin
  Result := Default(T);

  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := ASQL;

    if Assigned(AParamBinder) then
      AParamBinder(Query.Params);

    Query.Open;
    if not Query.IsEmpty and not Query.Fields[0].IsNull then
    begin
      RawValue := Query.Fields[0].Value;
      Result := TValue.FromVariant(RawValue).AsType<T>;
    end;
  finally
    Query.Free;
    Conn.Free;
  end;
end;

class function TBaseRepository<T>.ExecuteQueryList(const ASQL: string;
  const ASetParams: TProc<TFDParams>): TArray<T>;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  List: TObjectList<T>;
  Item: T;
  ShouldFree: Boolean;
begin
  List := TObjectList<T>.Create(False);
  Conn := TDbManager.CreateConnection(ShouldFree);
  Query := TFDQuery.Create(nil);
  try
    try
      Query.Connection := Conn;
      Query.SQL.Text := ASQL;
      if Assigned(ASetParams) then
        ASetParams(Query.Params);
      Query.Open;

      while not Query.Eof do
      begin
        List.Add(MapRowToEntity(Query));
        Query.Next;
      end;

      Result := List.ToArray;
    except
      for Item in List do
        Item.Free;
      raise;
    end;
  finally
    Query.Free;
    if ShouldFree then
      Conn.Free;
    List.Free;
  end;
end;

class function TBaseRepository<T>.GetAll: TArray<T>;
var
  SQL: string;
begin
  SQL := Format('SELECT %s FROM %s ORDER BY Id', [GetSelectColumns, GetTableName]);
  Result := ExecuteQueryList(SQL, nil);
end;

class function TBaseRepository<T>.GetById(AId: Integer; out AEntity: T): Boolean;
var
  SQL: string;
  Items: TArray<T>;
begin
  AEntity := nil;
  SQL := Format('SELECT %s FROM %s WHERE Id = :Id', [GetSelectColumns, GetTableName]);
  Items := ExecuteQueryList(SQL,
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Id').AsInteger := AId;
    end
  );

  Result := Length(Items) > 0;
  if Result then
    AEntity := Items[0];
end;

class procedure TBaseRepository<T>.Delete(AId: Integer);
var
  SQL: string;
begin
  if AId <= 0 then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);

  SQL := Format('DELETE FROM %s WHERE Id = :Id', [GetTableName]);
  ExecuteCommand(SQL,
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Id').AsInteger := AId;
    end
  );
end;

end.

