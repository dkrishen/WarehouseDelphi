unit uMovementValidator;

interface

uses
  System.SysUtils, uMessages;

type
  TMovementValidator = class
  public
    class procedure ValidateMoveParams(ASourceAllocationId, ASourcePlaceId, ADestPlaceId,
      AMoveAmount, AAvailableInSource, ADestFreeCapacity: Integer; const ADestPlaceName: string);
  end;

implementation

class procedure TMovementValidator.ValidateMoveParams(ASourceAllocationId, ASourcePlaceId,
  ADestPlaceId, AMoveAmount, AAvailableInSource, ADestFreeCapacity: Integer;
  const ADestPlaceName: string);
begin
  if ASourceAllocationId <= 0 then
    raise Exception.Create(MSG_MOVEMENT_INVALID_SOURCE);
  if ADestPlaceId <= 0 then
    raise Exception.Create(MSG_MOVEMENT_INVALID_DEST);
  if ASourcePlaceId = ADestPlaceId then
    raise Exception.Create(MSG_MOVEMENT_SAME_PLACE);
  if AMoveAmount <= 0 then
    raise Exception.Create(MSG_MOVEMENT_INVALID_AMOUNT);
  if AMoveAmount > AAvailableInSource then
    raise Exception.CreateFmt(MSG_MOVEMENT_EXCEEDS_AVAILABLE, [AMoveAmount, AAvailableInSource]);
  if AMoveAmount > ADestFreeCapacity then
    raise Exception.CreateFmt(MSG_MOVEMENT_DEST_OVERFLOW, [ADestPlaceName, AMoveAmount, ADestFreeCapacity]);
end;

end.

