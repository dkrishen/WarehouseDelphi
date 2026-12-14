unit uPlaceItem;

interface

uses
  System.SysUtils;

type
  TPlaceItem = record
    Id: Integer;
    WarehouseId: Integer;
    Name: string;
    Capacity: Integer;
    class function Create(AWarehouseId: Integer; const AName: string;
      ACapacity: Integer; AId: Integer = 0): TPlaceItem; static;
  end;

  TPlaceItemArray = TArray<TPlaceItem>;

implementation

class function TPlaceItem.Create(AWarehouseId: Integer; const AName: string;
  ACapacity: Integer; AId: Integer): TPlaceItem;
begin
  Result.Id := AId;
  Result.WarehouseId := AWarehouseId;
  Result.Name := AName.Trim;
  Result.Capacity := ACapacity;
end;

end.

