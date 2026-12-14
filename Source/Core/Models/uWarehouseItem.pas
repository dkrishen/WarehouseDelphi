unit uWarehouseItem;

interface

uses
  System.SysUtils;

type
  TWarehouseItem = record
    Id: Integer;
    Name: string;
    Capacity: Integer;
    class function Create(const AName: string; ACapacity: Integer; AId: Integer = 0): TWarehouseItem; static;
  end;

  TWarehouseItemArray = TArray<TWarehouseItem>;

implementation

class function TWarehouseItem.Create(const AName: string; ACapacity: Integer; AId: Integer): TWarehouseItem;
begin
  Result.Id := AId;
  Result.Name := AName.Trim;
  Result.Capacity := ACapacity;
end;

end.

