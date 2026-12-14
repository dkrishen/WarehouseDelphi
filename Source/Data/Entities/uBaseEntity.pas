unit uBaseEntity;

interface

type
  TBaseEntity = class
  private
    FId: Integer;
  public
    constructor Create; virtual;
    property Id: Integer read FId write FId;
  end;

implementation

constructor TBaseEntity.Create;
begin
  inherited Create;
  FId := 0;
end;

end.
