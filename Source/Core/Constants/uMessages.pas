unit uMessages;

interface

resourcestring
  MSG_DB_INIT_ERROR       = 'Database initialization error: %s';
  MSG_INVALID_ENTITY_ID   = 'Invalid entity identifier.';

  MSG_GOOD_EMPTY_NAME     = 'Good name cannot be empty.';
  MSG_GOOD_EXISTING_NAME  = 'A Good with the name "%s" already exists';
  MSG_GOOD_NEGATIVE_COST  = 'Good cost must be greater than zero.';
  MSG_GOOD_INVALID_COST   = 'Incorrect cost format. Please enter a valid number.';
  MSG_GOOD_INVALID_ID     = 'Invalid good identifier.';

  MSG_UI_ENTER_VALID_CAPACITY     = 'Enter a valid Capacity';
  MSG_UI_ENTER_VALID_NAME         = 'Enter a valid Name';
  MSG_UI_ENTER_VALID_COST         = 'Enter a valid Cost';

  MSG_WAREHOUSE_EMPTY_NAME        = 'Warehouse name cannot be empty.';
  MSG_WAREHOUSE_INVALID_CAPACITY  = 'Warehouse capacity must be greater than zero.';
  MSG_WAREHOUSE_CAPACITY_FORMAT   = 'Incorrect capacity format. Please enter an integer.';
  MSG_WAREHOUSE_HAS_GOODS =
    'Cannot delete warehouse because it contains %d item(s). Please move or remove all goods first.';
  MSG_WAREHOUSE_CAPACITY_LESS_THAN_PLACES =
    'Warehouse capacity (%d) cannot be less than total capacity of its places (%d). Please reduce or delete excess places first.';
  MSG_WAREHOUSE_EXISTING_NAME     = 'A warehouse with the name "%s" already exists';
  MSG_UI_SELECT_WAREHOUSE_FIRST   = 'Please select a warehouse first.';
  MSG_UI_WAREHOUSE_ALL            = 'All Source Warehouses';

  MSG_PLACE_EMPTY_NAME            = 'Place name cannot be empty.';
  MSG_PLACE_EXISTING_NAME         = 'A Place with the name "%s" already exists';
  MSG_PLACE_INVALID_CAPACITY      = 'Place capacity must be greater than zero.';
  MSG_PLACE_CAPACITY_FORMAT       = 'Incorrect capacity format. Please enter an integer.';
  MSG_PLACE_INVALID_WAREHOUSE_ID  = 'Invalid warehouse identifier.';
  MSG_PLACE_CAPACITY_EXCEEDED     = 'Total places capacity (%d) cannot exceed warehouse capacity (%d).';
  MSG_PLACE_HAS_GOODS =
    'Cannot delete place because it contains %d item(s). Please move or remove all goods first.';
  MSG_PLACE_CAPACITY_LESS_THAN_STORED =
    'Place capacity (%d) cannot be less than currently stored goods amount (%d). Please move or remove excess goods first.';

  MSG_DELIVERY_INVALID_GOOD       = 'Please select a valid good.';
  MSG_DELIVERY_INVALID_AMOUNT     = 'Delivery amount must be greater than zero.';
  MSG_DELIVERY_AMOUNT_FORMAT      = 'Incorrect amount format. Please enter an integer.';
  MSG_DELIVERY_EMPTY_ALLOCATIONS  = 'Please specify places for delivery or enable auto-allocation.';
  MSG_DELIVERY_ALLOC_MISMATCH     = 'Total allocated amount (%d) does not match delivery amount (%d).';
  MSG_DELIVERY_NOT_ENOUGH_SPACE   = 'Not enough free capacity. Required: %d, available: %d.';
  MSG_DELIVERY_PLACE_OVERFLOW     = 'Place "%s" does not have enough free capacity (requested: %d, free: %d).';

  MSG_UI_DELIVERY_CREATED         = 'Delivery successfully created';
  MSG_UI_DELIVERY_SUMMARY_FIFO    = 'Total free capacity: %d | Required: %d';
  MSG_UI_DELIVERY_SUMMARY_MANUAL  = 'Allocated: %d / %d (Free capacity: %d)';

  MSG_MOVEMENT_INVALID_SOURCE     = 'Please select a valid stock item to move.';
  MSG_MOVEMENT_INVALID_DEST       = 'Please select a destination place.';
  MSG_MOVEMENT_SAME_PLACE         = 'Source and destination places must be different.';
  MSG_MOVEMENT_INVALID_AMOUNT     = 'Move amount must be greater than zero.';
  MSG_MOVEMENT_AMOUNT_FORMAT      = 'Incorrect move amount format. Please enter an integer.';
  MSG_MOVEMENT_EXCEEDS_AVAILABLE  = 'Cannot move %d item(s): only %d available in the selected batch/place.';
  MSG_MOVEMENT_DEST_OVERFLOW      = 'Destination place "%s" does not have enough free capacity (requested: %d, free: %d).';

  MSG_UI_MOVEMENT_CREATE          = 'Goods successfully moved';

  MSG_DISPATCH_INVALID_GOOD       = 'Please select a valid good to dispatch.';
  MSG_DISPATCH_INVALID_AMOUNT     = 'Dispatch amount must be greater than zero.';
  MSG_DISPATCH_AMOUNT_FORMAT      = 'Incorrect dispatch amount format. Please enter an integer.';
  MSG_DISPATCH_NOT_ENOUGH_STOCK   = 'Not enough stock available. Requested: %d, available: %d.';
  MSG_DISPATCH_EMPTY_ALLOCATIONS  = 'Please specify amounts to dispatch or enable FIFO mode.';
  MSG_DISPATCH_ALLOC_MISMATCH     = 'Total selected amount (%d) does not match dispatch amount (%d).';
  MSG_DISPATCH_PLACE_EXCEEDED     = 'Cannot dispatch %d item(s) from "%s / %s" (Batch %s): only %d available.';

  MSG_UI_DISPATCH_FIRMAT_CB_ITEM  = '%s (In stock: %d)';
  MSG_UI_DISPATCH_ALL_BUTCHES_FIFO= 'All Batches (FIFO order)';
  MSG_UI_DISPATCH_CREATED         = 'Goods successfully dispatched';
  MSG_UI_DISPATCH_SUMMARY_FIFO    = 'Available: %d | To dispatch: %d';
  MSG_UI_DISPATCH_SUMMARY_MANUAL  = 'Selected: %d / %d (Available: %d)';
  implementation

end.

