unit uPlaceAvailabilityDto;

interface

type
  TPlaceAvailabilityDto = record
    PlaceId: Integer;
    WarehouseId: Integer;
    WarehouseName: string;
    PlaceName: string;
    TotalCapacity: Integer;
    UsedAmount: Integer;
    function FreeCapacity: Integer;
  end;
implementation

function TPlaceAvailabilityDto.FreeCapacity: Integer;
begin
  Result := TotalCapacity - UsedAmount;
  if Result < 0 then
    Result := 0;
end;

end.

