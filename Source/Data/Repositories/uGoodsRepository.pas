unit uGoodsRepository;

interface

uses
  System.SysUtils, FireDAC.Comp.Client, FireDAC.Stan.Param, Data.DB,
  uBaseRepository, uGoodEntity, uMessages;

type
  TGoodsRepository = class(TBaseRepository<TGoodEntity>)
  protected
    class function GetTableName: string; override;
    class function GetSelectColumns: string; override;
    class function MapRowToEntity(AQuery: TFDQuery): TGoodEntity; override;
  public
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

end.

