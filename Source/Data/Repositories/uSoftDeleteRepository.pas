unit uSoftDeleteRepository;

interface

uses
  System.SysUtils, System.Generics.Collections, FireDAC.Comp.Client,
  FireDAC.Stan.Param, Data.DB, uDbConnection, uSoftDeletableEntity, uMessages, uBaseRepository;

type
  TSoftDeleteRepository<T: TSoftDeletableEntity> = class(TBaseRepository<T>)
  public
    class procedure Delete(AId: Integer); override;
    class function GetAll: TArray<T>; override;
    class function ExistsByName(const AName: string; AExcludeId: Integer = 0): Boolean;
  end;

implementation

class procedure TSoftDeleteRepository<T>.Delete(AId: Integer);
var
  SQL: string;
begin
  if AId <= 0 then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);

  SQL := Format(
    'UPDATE %s SET IsDeleted = 1, Name = Name || '' [Deleted]'' ' +
    'WHERE Id = :Id AND IsDeleted = 0',
    [GetTableName]
  );

  ExecuteCommand(SQL,
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Id').AsInteger := AId;
    end
  );
end;

class function TSoftDeleteRepository<T>.GetAll: TArray<T>;
var
  SQL: string;
begin
  SQL := Format('SELECT %s FROM %s WHERE IsDeleted = 0 ORDER BY Id', [GetSelectColumns, GetTableName]);
  Result := ExecuteQueryList(SQL, nil);
end;

class function TSoftDeleteRepository<T>.ExistsByName(const AName: string; AExcludeId: Integer = 0): Boolean;
var
  SQL: string;
begin

  SQL := Format('''
    SELECT 1 FROM %s
    WHERE LOWER(TRIM(Name)) = LOWER(TRIM(:Name))
          AND IsDeleted = 0
          AND Id <> :ExcludeId
    LIMIT 1
    ''', [GetTableName]);

  Result := ExecuteScalar<Integer>(SQL,
    procedure(Params: TFDParams)
    begin
      Params.ParamByName('Name').AsString := AName;
      Params.ParamByName('ExcludeId').AsInteger := AExcludeId;
    end
  ) = 1;
end;

end.

