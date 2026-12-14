unit uGoodsRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uBaseRepository, uGoodEntity, uMessages, uGoodStockDto;

type
  TGoodsRepository = class(TBaseRepository<TGoodEntity>)
  protected
    class function GetTableName: string; override;
    class function GetSelectColumns: string; override;
    class function MapRowToEntity(AQuery: TFDQuery): TGoodEntity; override;
  public
    class function GetAllWithStock: TGoodStockRowArray;
    class function Add(const AEntity: TGoodEntity): Integer;
    class procedure Update(const AEntity: TGoodEntity);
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

class function TGoodsRepository.GetAllWithStock: TGoodStockRowArray;
var
  Conn: TFDConnection;
  Query: TFDQuery;
  List: TList<TGoodStockRow>;
  Row: TGoodStockRow;
begin
  List := TList<TGoodStockRow>.Create;
  Conn := TDbManager.CreateConnection;
  Query := TFDQuery.Create(nil);
  try
    Query.Connection := Conn;
    Query.SQL.Text :=
      'SELECT g.Id, g.Name, g.Cost, ' +
      '       COALESCE(SUM(ba.Amount), 0) AS TotalAmount ' +
      'FROM Goods g ' +
      'LEFT JOIN Batches b ON b.GoodId = g.Id ' +
      'LEFT JOIN BatchAllocations ba ON ba.BatchId = b.Id ' +
      'GROUP BY g.Id, g.Name, g.Cost ' +
      'ORDER BY g.Id';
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

end.

end.

