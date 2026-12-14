unit uBatchEntity;

interface

uses
  System.SysUtils, uBaseEntity;

type
  TBatchEntity = class(TBaseEntity)
  private
    FBatchNumber: string;
    FGoodId: Integer;
    FInitialAmount: Integer;
    FCreatedAt: TDateTime;
  public
    constructor Create(const ABatchNumber: string; AGoodId, AInitialAmount: Integer;
      ACreatedAt: TDateTime; AId: Integer = 0); reintroduce; overload;
    property BatchNumber: string read FBatchNumber write FBatchNumber;
    property GoodId: Integer read FGoodId write FGoodId;
    property InitialAmount: Integer read FInitialAmount write FInitialAmount;
    property CreatedAt: TDateTime read FCreatedAt write FCreatedAt;
  end;

  TBatchEntityArray = TArray<TBatchEntity>;

implementation

constructor TBatchEntity.Create(const ABatchNumber: string; AGoodId, AInitialAmount: Integer;
  ACreatedAt: TDateTime; AId: Integer);
begin
  inherited Create;
  Id := AId;
  FBatchNumber := ABatchNumber.Trim;
  FGoodId := AGoodId;
  FInitialAmount := AInitialAmount;
  FCreatedAt := ACreatedAt;
end;

end.

