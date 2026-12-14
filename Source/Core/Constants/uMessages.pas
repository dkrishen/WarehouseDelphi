unit uMessages;

interface

resourcestring
  MSG_DB_INIT_ERROR       = 'Database initialization error: %s';
  MSG_INVALID_ENTITY_ID = 'Invalid entity identifier.';

  MSG_GOOD_EMPTY_NAME     = 'Good name cannot be empty.';
  MSG_GOOD_NEGATIVE_COST  = 'Good cost must be greater than zero.';
  MSG_GOOD_INVALID_COST   = 'Incorrect cost format. Please enter a valid number.';
  MSG_GOOD_INVALID_ID     = 'Invalid good identifier.';

  MSG_UI_ENTER_VALID_NAME = 'Enter a valid Name';
  MSG_UI_ENTER_VALID_COST = 'Enter a valid Cost';

  MSG_WAREHOUSE_EMPTY_NAME        = 'Warehouse name cannot be empty.';
  MSG_WAREHOUSE_INVALID_CAPACITY  = 'Warehouse capacity must be greater than zero.';
  MSG_WAREHOUSE_CAPACITY_FORMAT   = 'Incorrect capacity format. Please enter an integer.';

  MSG_UI_ENTER_VALID_CAPACITY     = 'Enter a valid Capacity';

  MSG_PLACE_EMPTY_NAME            = 'Place name cannot be empty.';
  MSG_PLACE_INVALID_CAPACITY      = 'Place capacity must be greater than zero.';
  MSG_PLACE_CAPACITY_FORMAT       = 'Incorrect capacity format. Please enter an integer.';
  MSG_PLACE_INVALID_WAREHOUSE_ID  = 'Invalid warehouse identifier.';
  MSG_PLACE_CAPACITY_EXCEEDED     = 'Total places capacity (%d) cannot exceed warehouse capacity (%d).';

  MSG_UI_SELECT_WAREHOUSE_FIRST   = 'Please select a warehouse first.';

implementation

end.

