unit uWarehouses;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.Dialogs, uServiceInterfaces,
  uBaseFrame, uWarehouseItem, uMessages;

type
  TfWarehouses = class(TBaseFrame)
    pWarehouses: TPanel;
    gWarehouses: TGrid;
    colWarehouseId: TIntegerColumn;
    colWarehouseName: TStringColumn;
    colWarehouseCapacity: TIntegerColumn;
    eName: TEdit;
    eCapacity: TEdit;
    bSave: TButton;
    bCancel: TButton;
    bDelete: TButton;
    pHeader: TPanel;
    bBack: TButton;
    bAdd: TButton;
    lName: TLabel;
    lCapacity: TLabel;
    bPlaces: TButton;
    procedure gWarehousesGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gWarehousesResize(Sender: TObject);
    procedure gWarehousesCellClick(const Column: TColumn; const Row: Integer);
    procedure bSaveClick(Sender: TObject);
    procedure bCancelClick(Sender: TObject);
    procedure bDeleteClick(Sender: TObject);
    procedure bBackClick(Sender: TObject);
    procedure bAddClick(Sender: TObject);
    procedure bPlacesClick(Sender: TObject);
  private
    FWarehouses: TArray<TWarehouseItem>;
    FEditingId: Integer;
    procedure RefreshGrid;
    procedure ResetForm;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uWarehousesService, uPlaces;
procedure TfWarehouses.RefreshGrid;
var
  LWarehousesService: IWarehousesService;
begin
  LWarehousesService := FServices.Warehouses;

  RunAsync<TArray<TWarehouseItem>>(
    function: TArray<TWarehouseItem>
    begin
      Result := LWarehousesService.GetAllWarehouses;
    end,

    procedure(AWarehouses: TArray<TWarehouseItem>)
    begin
      FWarehouses := AWarehouses;

      gWarehouses.BeginUpdate;
      try
        gWarehouses.RowCount := 0;
        gWarehouses.RowCount := Length(FWarehouses);
      finally
        gWarehouses.EndUpdate;
      end;
      gWarehousesResize(nil);
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;

procedure TfWarehouses.ResetForm;
begin
  FEditingId := 0;
  eName.Text := '';
  eCapacity.Text := '';
  bSave.Text := 'Add';
  pWarehouses.Visible := False;
  gWarehousesResize(nil);
  bDelete.Enabled := False;
  bPlaces.Enabled := False;
  gWarehouses.Selected := -1;
end;

procedure TfWarehouses.OnEnter(const AParams: TValue);
begin
  RefreshGrid;
  ResetForm;
end;

procedure TfWarehouses.OnResume;
begin
  RefreshGrid;
end;

procedure TfWarehouses.gWarehousesCellClick(const Column: TColumn; const Row: Integer);
begin
  if (Row < 0) or (Row >= Length(FWarehouses)) then
    Exit;

  FEditingId := FWarehouses[Row].Id;
  eName.Text := FWarehouses[Row].Name;
  eCapacity.Text := IntToStr(FWarehouses[Row].Capacity);

  bSave.Text := 'Save';
  bDelete.Enabled := True;
  pWarehouses.Visible := True;
  bPlaces.Enabled := True;
  gWarehousesResize(nil);
end;

procedure TfWarehouses.bSaveClick(Sender: TObject);
var
  WarehouseName: string;
  WarehouseCapacity: Integer;
  LEditingId: Integer;
  LCapacityText: string;
  LWarehousesService: IWarehousesService;
begin
  WarehouseName := Trim(eName.Text);
  if WarehouseName = '' then
  begin
    ShowMessage(MSG_UI_ENTER_VALID_NAME);
    eName.SetFocus;
    Exit;
  end;

  if not TryStrToInt(Trim(eCapacity.Text), WarehouseCapacity) or (WarehouseCapacity <= 0) then
  begin
    ShowMessage(MSG_UI_ENTER_VALID_CAPACITY);
    eCapacity.SetFocus;
    Exit;
  end;

  LEditingId := FEditingId;
  LCapacityText := eCapacity.Text;
  LWarehousesService := FServices.Warehouses;

  bSave.Enabled := False;
  bDelete.Enabled := False;

  RunAsync(
    procedure
    begin
      if LEditingId = 0 then
        LWarehousesService.CreateWarehouse(WarehouseName, LCapacityText)
      else
        LWarehousesService.UpdateWarehouse(LEditingId, WarehouseName, LCapacityText);
    end,

    procedure
    begin
      bSave.Enabled := True;
      RefreshGrid;
      ResetForm;
    end,

    procedure(AErrorMsg: string)
    begin
      bSave.Enabled := True;
      bDelete.Enabled := (FEditingId <> 0);
      ShowMessage(AErrorMsg);
    end
  );
end;

procedure TfWarehouses.bAddClick(Sender: TObject);
begin
  ResetForm;
  pWarehouses.Visible := True;
  gWarehousesResize(nil);
  eName.SetFocus;
end;

procedure TfWarehouses.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfWarehouses.bCancelClick(Sender: TObject);
begin
  ResetForm;
end;

procedure TfWarehouses.bDeleteClick(Sender: TObject);
var
  LEditingId: Integer;
  LWarehousesService: IWarehousesService;
begin
  if FEditingId = 0 then
    Exit;

  LEditingId := FEditingId;
  LWarehousesService := FServices.Warehouses;

  bDelete.Enabled := False;
  bSave.Enabled := False;

  RunAsync(
    procedure
    begin
      LWarehousesService.DeleteWarehouse(LEditingId);
    end,

    procedure
    begin
      bSave.Enabled := True;
      RefreshGrid;
      ResetForm;
    end,

    procedure(AErrorMsg: string)
    begin
      bSave.Enabled := True;
      bDelete.Enabled := (FEditingId <> 0);
      ShowMessage(AErrorMsg);
    end
  );
end;

procedure TfWarehouses.bPlacesClick(Sender: TObject);
var
  Row: Integer;
begin
  Row := gWarehouses.Row;
  if (Row < 0) or (Row >= Length(FWarehouses)) then
  begin
    ShowMessage(MSG_UI_SELECT_WAREHOUSE_FIRST);
    Exit;
  end;

  Nav.Push(TfPlaces, TValue.From<TWarehouseItem>(FWarehouses[Row]));
end;

procedure TfWarehouses.gWarehousesGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FWarehouses)) then
    Exit;

  case ACol of
    0: Value := FWarehouses[ARow].Id;
    1: Value := FWarehouses[ARow].Name;
    2: Value := FWarehouses[ARow].Capacity;
  end;
end;

procedure TfWarehouses.gWarehousesResize(Sender: TObject);
const
  BorderReserve = 6;
var
  ScrollWidth: Single;
  AvailableWidth: Single;
begin
  if Assigned(gWarehouses.VScrollBar) and gWarehouses.VScrollBar.Visible then
    ScrollWidth := gWarehouses.VScrollBar.Width
  else
    ScrollWidth := 0;

  AvailableWidth := gWarehouses.Width - colWarehouseId.Width - colWarehouseCapacity.Width - ScrollWidth - BorderReserve;

  if AvailableWidth > 100 then
    colWarehouseName.Width := AvailableWidth
  else
    colWarehouseName.Width := 100;
end;

end.

