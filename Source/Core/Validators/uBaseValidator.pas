unit uBaseValidator;

interface

uses
  System.SysUtils, uBaseEntity, uMessages;

type
  TBaseValidator<T: TBaseEntity> = class
  public
    class procedure ValidateId(AId: Integer);
    class procedure Validate(const AEntity: T); virtual; abstract;
    class procedure ValidateForUpdate(const AEntity: T); virtual;
  end;

implementation

class procedure TBaseValidator<T>.ValidateId(AId: Integer);
begin
  if AId <= 0 then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);
end;

class procedure TBaseValidator<T>.ValidateForUpdate(const AEntity: T);
begin
  if not Assigned(AEntity) then
    raise Exception.Create(MSG_INVALID_ENTITY_ID);
  ValidateId(AEntity.Id);
  Validate(AEntity);
end;

end.

