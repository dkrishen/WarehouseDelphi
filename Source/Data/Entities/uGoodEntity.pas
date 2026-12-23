unit uGoodEntity;

interface

uses
  System.SysUtils, uSoftDeletableEntity;

type
  TGoodEntity = class(TSoftDeletableEntity)
  private
    FName: string;
    FCost: Currency;
  public
    constructor Create(const AName: string; ACost: Currency; AId: Integer = 0); reintroduce; overload;
    property Name: string read FName write FName;
    property Cost: Currency read FCost write FCost;
  end;

  TGoodEntityArray = TArray<TGoodEntity>;

implementation

constructor TGoodEntity.Create(const AName: string; ACost: Currency; AId: Integer);
begin
  inherited Create;
  Id := AId;
  FName := AName.Trim;
  FCost := ACost;
end;

end.
