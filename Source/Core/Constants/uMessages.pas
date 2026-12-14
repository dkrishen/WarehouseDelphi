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

implementation

end.

