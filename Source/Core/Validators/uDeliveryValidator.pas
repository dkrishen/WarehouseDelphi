unit uDeliveryValidator;

interface

uses
  System.SysUtils, uMessages;

type
  TDeliveryValidator = class
  public
    class procedure ValidateBaseParams(AGoodId, AAmount: Integer);
    class procedure ValidateTotalSpace(ARequiredAmount, ATotalFreeSpace: Integer);
    class procedure ValidatePlaceSpace(const APlaceName: string; ARequestedAmount, AFreeSpace: Integer);
  end;

implementation

class procedure TDeliveryValidator.ValidateBaseParams(AGoodId, AAmount: Integer);
begin
  if AGoodId <= 0 then
    raise Exception.Create(MSG_DELIVERY_INVALID_GOOD);
  if AAmount <= 0 then
    raise Exception.Create(MSG_DELIVERY_INVALID_AMOUNT);
end;

class procedure TDeliveryValidator.ValidateTotalSpace(ARequiredAmount, ATotalFreeSpace: Integer);
begin
  if ATotalFreeSpace < ARequiredAmount then
    raise Exception.CreateFmt(MSG_DELIVERY_NOT_ENOUGH_SPACE, [ARequiredAmount, ATotalFreeSpace]);
end;

class procedure TDeliveryValidator.ValidatePlaceSpace(const APlaceName: string;
  ARequestedAmount, AFreeSpace: Integer);
begin
  if ARequestedAmount > AFreeSpace then
    raise Exception.CreateFmt(MSG_DELIVERY_PLACE_OVERFLOW, [APlaceName, ARequestedAmount, AFreeSpace]);
end;

end.

