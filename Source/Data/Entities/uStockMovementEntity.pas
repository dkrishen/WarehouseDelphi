unit uStockMovementEntity;

interface

uses
  System.SysUtils, uBaseEntity;

type
  TStockMovementEntity = class(TBaseEntity)
  private
    FOperationType: string;
    FBatchId: Integer;
    FGoodId: Integer;
    FPlaceId: Integer;
    FDeltaAmount: Integer;
    FCreatedAt: TDateTime;
    FNote: string;
  public
    constructor Create(const AOperationType: string; ABatchId, AGoodId, APlaceId, ADeltaAmount: Integer;
      ACreatedAt: TDateTime; const ANote: string = ''; AId: Integer = 0); reintroduce; overload;

    property OperationType: string read FOperationType write FOperationType;
    property BatchId: Integer read FBatchId write FBatchId;
    property GoodId: Integer read FGoodId write FGoodId;
    property PlaceId: Integer read FPlaceId write FPlaceId;
    property DeltaAmount: Integer read FDeltaAmount write FDeltaAmount;
    property CreatedAt: TDateTime read FCreatedAt write FCreatedAt;
    property Note: string read FNote write FNote;
  end;

  TStockMovementEntityArray = TArray<TStockMovementEntity>;

implementation

constructor TStockMovementEntity.Create(const AOperationType: string;
  ABatchId, AGoodId, APlaceId, ADeltaAmount: Integer;
  ACreatedAt: TDateTime; const ANote: string; AId: Integer);
begin
  inherited Create;
  Id := AId;
  FOperationType := AOperationType;
  FBatchId := ABatchId;
  FGoodId := AGoodId;
  FPlaceId := APlaceId;
  FDeltaAmount := ADeltaAmount;
  FCreatedAt := ACreatedAt;
  FNote := ANote;
end;

end.

