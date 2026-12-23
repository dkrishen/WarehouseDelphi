unit uSoftDeletableEntity;

interface

uses
  uBaseEntity;

  type
  TSoftDeletableEntity = class(tBaseEntity)
  private
    FIsDeleted: Boolean;
  public
    constructor Create; override;
    property IsDeleted: Boolean read FIsDeleted write FIsDeleted;
  end;

implementation

constructor TSoftDeletableEntity.Create;
begin
  inherited Create;
  FIsDeleted := false;
end;

end.
