unit uGoodValidator;

interface

uses
  System.SysUtils, uBaseValidator, uGoodEntity, uMessages;

type
  TGoodValidator = class(TBaseValidator<TGoodEntity>)
  public
    class procedure Validate(const AEntity: TGoodEntity); override;
    class procedure ValidateNameUnique(AIsDuplicate: Boolean; const AName: string);
  end;

implementation

class procedure TGoodValidator.Validate(const AEntity: TGoodEntity);
begin
  if not Assigned(AEntity) then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);
  if AEntity.Name.Trim.IsEmpty then
    raise Exception.Create(MSG_GOOD_EMPTY_NAME);
  if AEntity.Cost < 0 then
    raise Exception.Create(MSG_GOOD_NEGATIVE_COST);
end;

class procedure TGoodValidator.ValidateNameUnique(AIsDuplicate: Boolean; const AName: string);
begin
  if AIsDuplicate then
    raise Exception.CreateFmt(MSG_GOOD_EXISTING_NAME, [Trim(AName)]);
end;

end.

