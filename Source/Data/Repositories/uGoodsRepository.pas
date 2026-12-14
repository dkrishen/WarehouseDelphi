unit uGoodsRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uGoodEntity;

type
  TGoodsRepository = class
  private
    class procedure ExecuteCommand(const ASQL: string; const ASetParams: TProc<TFDParams>);
    class function MapRowToEntity(AQuery: TFDQuery): TGoodEntity;
  public
    class function GetAll: TGoodEntityArray;
    class function GetById(AId: Integer; out AEntity: TGoodEntity): Boolean;
    class function Add(const AEntity: TGoodEntity): Integer;
    class procedure Update(const AEntity: TGoodEntity);
    class procedure Delete(AId: Integer);
  end;

implementation

class procedure TGoodsRepository.ExecuteCommand(const ASQL: string;
  const ASetParams: TProc<TFDParams>);
var
  Conn: TFDConnection;
  Query: TFDQuery;
begin
  Conn := TDbManager.CreateConnection;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := ASQL;
    if Assigned(ASetParams) then
      ASetParams(Query.Params);
    Query.ExecSQL;
  finally
    Query.Free;
    Conn.Free;
  end;
end;

class function TGoodsRepository.MapRowToEntity(AQuery: TFDQuery): TGoodEntity;
begin
  Result.Id := AQuery.FieldByName('Id').AsInteger;
  Result.Name := AQuery.FieldByName('Name').AsString;
  Result.Cost := AQuery.FieldByName('Cost').AsCurrency;
end;

class function TGoodsRepository.GetAll: TGoodEntityArray;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  List: TList<TGoodEntity>;
begin
  List := TList<TGoodEntity>.Create;
  Conn := TDbManager.CreateConnection;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := 'SELECT Id, Name, Cost FROM Goods ORDER BY Id';
    Query.Open;

    while not Query.Eof do
    begin
      List.Add(MapRowToEntity(Query));
      Query.Next;
    end;

    Result := List.ToArray;
  finally
    Query.Free;
    Conn.Free;
    List.Free;
  end;
end;

class function TGoodsRepository.GetById(AId: Integer; out AEntity: TGoodEntity): Boolean;
var
  Conn: TFDConnection;
  Query: TFDQuery;
begin
  Conn := TDbManager.CreateConnection;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text := 'SELECT Id, Name, Cost FROM Goods WHERE Id = :Id';
    Query.ParamByName('Id').AsInteger := AId;
    Query.Open;

    Result := not Query.IsEmpty;
    if Result then
      AEntity := MapRowToEntity(Query);
  finally
    Query.Free;
    Conn.Free;
  end;
end;

class function TGoodsRepository.Add(const AEntity: TGoodEntity): Integer;
var
  Conn: TFDConnection;
  Query: TFDQuery;
begin
  AEntity.Validate;

  Conn := TDbManager.CreateConnection;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text :=
      'INSERT INTO Goods (Name, Cost) VALUES (:Name, :Cost); ' +
      'SELECT last_insert_rowid() AS NewId;';
    Query.ParamByName('Name').AsString := AEntity.Name.Trim;
    Query.ParamByName('Cost').AsCurrency := AEntity.Cost;
    Query.Open;

    Result := Query.FieldByName('NewId').AsInteger;
  finally
    Query.Free;
    Conn.Free;
  end;
end;

class procedure TGoodsRepository.Update(const AEntity: TGoodEntity);
begin
  if AEntity.Id <= 0 then
    raise Exception.Create('Incorrect product identifier');
  AEntity.Validate;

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

class procedure TGoodsRepository.Delete(AId: Integer);
begin
  if AId <= 0 then
    raise Exception.Create('Incorrect product identifier');

  ExecuteCommand(
    'DELETE FROM Goods WHERE Id = :Id',
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Id').AsInteger := AId;
    end
  );
end;

end.

