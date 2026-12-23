unit uPlaceEntity;

interface

uses
  System.SysUtils, uSoftDeletableEntity;

type
  TPlaceEntity = class(TSoftDeletableEntity)
  private
    FWarehouseId: Integer;
    FName: string;
    FCapacity: Integer;
  public
    constructor Create(AWarehouseId: Integer; const AName: string;
      ACapacity: Integer; AId: Integer = 0); reintroduce; overload;
    property WarehouseId: Integer read FWarehouseId write FWarehouseId;
    property Name: string read FName write FName;
    property Capacity: Integer read FCapacity write FCapacity;
  end;

  TPlaceEntityArray = TArray<TPlaceEntity>;

implementation

constructor TPlaceEntity.Create(AWarehouseId: Integer; const AName: string;
  ACapacity: Integer; AId: Integer);
begin
  inherited Create;
  Id := AId;
  FWarehouseId := AWarehouseId;
  FName := AName.Trim;
  FCapacity := ACapacity;
end;

end.

