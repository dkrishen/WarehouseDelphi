unit uBatchAllocationEntity;

interface

uses
  uBaseEntity;

type
  TBatchAllocationEntity = class(TBaseEntity)
  private
    FBatchId: Integer;
    FPlaceId: Integer;
    FAmount: Integer;
  public
    constructor Create(ABatchId, APlaceId, AAmount: Integer; AId: Integer = 0); reintroduce; overload;
    property BatchId: Integer read FBatchId write FBatchId;
    property PlaceId: Integer read FPlaceId write FPlaceId;
    property Amount: Integer read FAmount write FAmount;
  end;

  TBatchAllocationEntityArray = TArray<TBatchAllocationEntity>;

implementation

constructor TBatchAllocationEntity.Create(ABatchId, APlaceId, AAmount, AId: Integer);
begin
  inherited Create;
  Id := AId;
  FBatchId := ABatchId;
  FPlaceId := APlaceId;
  FAmount := AAmount;
end;

end.

