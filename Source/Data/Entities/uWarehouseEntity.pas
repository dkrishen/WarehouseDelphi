unit uWarehouseEntity;

interface

uses
  System.SysUtils, uSoftDeletableEntity;

type
  TWarehouseEntity = class(TSoftDeletableEntity)
  private
    FName: string;
    FCapacity: Integer;
  public
    constructor Create(const AName: string; ACapacity: Integer; AId: Integer = 0); reintroduce; overload;
    property Name: string read FName write FName;
    property Capacity: Integer read FCapacity write FCapacity;
  end;

  TWarehouseEntityArray = TArray<TWarehouseEntity>;

implementation

constructor TWarehouseEntity.Create(const AName: string; ACapacity: Integer; AId: Integer);
begin
  inherited Create;
  Id := AId;
  FName := AName.Trim;
  FCapacity := ACapacity;
end;

end.

