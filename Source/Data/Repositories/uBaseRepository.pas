unit uBaseRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uBaseEntity, uMessages, System.Rtti;

type
  TBaseRepository<T: TBaseEntity> = class(TInterfacedObject)
  protected
    FDbManager: IDbManager;

    function GetTableName: string; virtual; abstract;
    function GetSelectColumns: string; virtual; abstract;
    function MapRowToEntity(AQuery: TFDQuery): T; virtual; abstract;

    procedure ExecuteCommand(const ASQL: string; const ASetParams: TProc<TFDParams>);
    function ExecuteInsert(const ASQL: string; const ASetParams: TProc<TFDParams>): Integer;
    function ExecuteQueryList(const ASQL: string; const ASetParams: TProc<TFDParams>): TArray<T>;
    function ExecuteScalar<TResult>(const ASQL: string; AParamBinder: TProc<TFDParams> = nil): TResult;
  public
    constructor Create(const ADbManager: IDbManager);

    function GetAll: TArray<T>; virtual;
    function GetById(AId: Integer; out AEntity: T): Boolean; virtual;
    procedure Delete(AId: Integer); virtual;
  end;

implementation

constructor TBaseRepository<T>.Create(const ADbManager: IDbManager);
begin
  inherited Create;
  FDbManager := ADbManager;
end;

procedure TBaseRepository<T>.ExecuteCommand(const ASQL: string;
  const ASetParams: TProc<TFDParams>);
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
begin
  Conn := FDbManager.CreateConnection(ShouldFree);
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

function TBaseRepository<T>.ExecuteInsert(const ASQL: string;
  const ASetParams: TProc<TFDParams>): Integer;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  ShouldFree: Boolean;
begin
  Conn := FDbManager.CreateConnection(ShouldFree);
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

function TBaseRepository<T>.ExecuteScalar<TResult>(const ASQL: string; AParamBinder: TProc<TFDParams>): TResult;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  RawValue: Variant;
  ShouldFree: Boolean;
begin
  Result := Default(TResult);

  Conn := FDbManager.CreateConnection(ShouldFree);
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
      Result := TValue.FromVariant(RawValue).AsType<TResult>;
    end;
  finally
    Query.Free;
    Conn.Free;
  end;
end;

function TBaseRepository<T>.ExecuteQueryList(const ASQL: string;
  const ASetParams: TProc<TFDParams>): TArray<T>;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  List: TObjectList<T>;
  Item: T;
  ShouldFree: Boolean;
begin
  List := TObjectList<T>.Create(False);
  Conn := FDbManager.CreateConnection(ShouldFree);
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

function TBaseRepository<T>.GetAll: TArray<T>;
var
  SQL: string;
begin
  SQL := Format('SELECT %s FROM %s ORDER BY Id', [GetSelectColumns, GetTableName]);
  Result := ExecuteQueryList(SQL, nil);
end;

function TBaseRepository<T>.GetById(AId: Integer; out AEntity: T): Boolean;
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

procedure TBaseRepository<T>.Delete(AId: Integer);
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

