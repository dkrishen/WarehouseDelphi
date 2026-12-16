unit uDispatchValidator;

interface

uses
  System.SysUtils, uMessages;

type
  TDispatchValidator = class
  public
    class procedure ValidateBaseParams(AGoodId, AAmount: Integer);
    class procedure ValidateTotalStock(ARequestedAmount, ATotalAvailable: Integer);
    class procedure ValidateAllocationStock(const AWarehouseName, APlaceName, ABatchNumber: string;
      ARequestedAmount, AAvailableAmount: Integer);
  end;

implementation

class procedure TDispatchValidator.ValidateBaseParams(AGoodId, AAmount: Integer);
begin
  if AGoodId <= 0 then
    raise Exception.Create(MSG_DISPATCH_INVALID_GOOD);
  if AAmount <= 0 then
    raise Exception.Create(MSG_DISPATCH_INVALID_AMOUNT);
end;

class procedure TDispatchValidator.ValidateTotalStock(ARequestedAmount, ATotalAvailable: Integer);
begin
  if ATotalAvailable < ARequestedAmount then
    raise Exception.CreateFmt(MSG_DISPATCH_NOT_ENOUGH_STOCK, [ARequestedAmount, ATotalAvailable]);
end;

class procedure TDispatchValidator.ValidateAllocationStock(const AWarehouseName, APlaceName,
  ABatchNumber: string; ARequestedAmount, AAvailableAmount: Integer);
begin
  if ARequestedAmount > AAvailableAmount then
    raise Exception.CreateFmt(MSG_DISPATCH_PLACE_EXCEEDED,
      [ARequestedAmount, AWarehouseName, APlaceName, ABatchNumber, AAvailableAmount]);
end;

end.

