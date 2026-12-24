unit uPlaces;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.Dialogs, uServiceInterfaces,
  uBaseFrame, uWarehouseItem, uPlaceItem, uMessages;

type
  TfPlaces = class(TBaseFrame)
    pPlaces: TPanel;
    gPlaces: TGrid;
    colPlaceId: TIntegerColumn;
    colPlaceName: TStringColumn;
    colPlaceCapacity: TIntegerColumn;
    lName: TLabel;
    eName: TEdit;
    lCapacity: TLabel;
    eCapacity: TEdit;
    bSave: TButton;
    bCancel: TButton;
    bDelete: TButton;
    pHeader: TPanel;
    bBack: TButton;
    bAdd: TButton;
    lWarehouseInfo: TLabel;
    procedure gPlacesGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gPlacesResize(Sender: TObject);
    procedure gPlacesCellClick(const Column: TColumn; const Row: Integer);
    procedure bSaveClick(Sender: TObject);
    procedure bCancelClick(Sender: TObject);
    procedure bDeleteClick(Sender: TObject);
    procedure bBackClick(Sender: TObject);
    procedure bAddClick(Sender: TObject);
  private
    FWarehouse: TWarehouseItem;
    FPlaces: TArray<TPlaceItem>;
    FEditingId: Integer;
    procedure RefreshGrid;
    procedure UpdateHeaderInfo;
    procedure ResetForm;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uPlacesService;

procedure TfPlaces.UpdateHeaderInfo;
var
  LWarehouseId: Integer;
  LWarehouseName: string;
  LWarehouseCapacity: Integer;
  LPlacesService: IPlacesService;
begin
  LWarehouseId := FWarehouse.Id;
  LWarehouseName := FWarehouse.Name;
  LWarehouseCapacity := FWarehouse.Capacity;
  LPlacesService := FServices.Places;

  RunAsync<Integer>(
    function: Integer
    begin
      Result := LPlacesService.GetUsedCapacity(LWarehouseId);
    end,

    procedure(AUsedCap: Integer)
    begin
      lWarehouseInfo.Text := Format('%s (Capacity: %d / %d)',
        [LWarehouseName, AUsedCap, LWarehouseCapacity]);
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;

procedure TfPlaces.RefreshGrid;
var
  LWarehouseId: Integer;
  LPlacesService: IPlacesService;
begin
  LWarehouseId := FWarehouse.Id;
  LPlacesService := FServices.Places;

  RunAsync<TArray<TPlaceItem>>(
    function: TArray<TPlaceItem>
    begin
      Result := LPlacesService.GetPlacesByWarehouse(LWarehouseId);
    end,

    procedure(AItems: TArray<TPlaceItem>)
    begin
      FPlaces := AItems;

      gPlaces.BeginUpdate;
      try
        gPlaces.RowCount := 0;
        gPlaces.RowCount := Length(FPlaces);
      finally
        gPlaces.EndUpdate;
      end;
      gPlacesResize(nil);
      UpdateHeaderInfo;
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;

procedure TfPlaces.ResetForm;
begin
  FEditingId := 0;
  eName.Text := '';
  eCapacity.Text := '';
  bSave.Text := 'Add';
  pPlaces.Visible := False;
  gPlacesResize(nil);
  bDelete.Enabled := False;
  gPlaces.Selected := -1;
end;

procedure TfPlaces.OnEnter(const AParams: TValue);
begin
  if not AParams.IsEmpty then
    FWarehouse := AParams.AsType<TWarehouseItem>;

  RefreshGrid;
  ResetForm;
end;

procedure TfPlaces.OnResume;
begin
  RefreshGrid;
end;

procedure TfPlaces.gPlacesCellClick(const Column: TColumn; const Row: Integer);
begin
  if (Row < 0) or (Row >= Length(FPlaces)) then
    Exit;

  FEditingId := FPlaces[Row].Id;
  eName.Text := FPlaces[Row].Name;
  eCapacity.Text := IntToStr(FPlaces[Row].Capacity);

  bSave.Text := 'Save';
  bDelete.Enabled := True;
  pPlaces.Visible := True;
  gPlacesResize(nil);
end;
procedure TfPlaces.bSaveClick(Sender: TObject);
var
  PlaceName: string;
  PlaceCapacity: Integer;
  LEditingId: Integer;
  LWarehouseId: Integer;
  LCapacityText: string;
  LPlacesService: IPlacesService;
begin
  PlaceName := Trim(eName.Text);
  if PlaceName = '' then
  begin
    ShowMessage(MSG_UI_ENTER_VALID_NAME);
    eName.SetFocus;
    Exit;
  end;

  if not TryStrToInt(Trim(eCapacity.Text), PlaceCapacity) or (PlaceCapacity <= 0) then
  begin
    ShowMessage(MSG_UI_ENTER_VALID_CAPACITY);
    eCapacity.SetFocus;
    Exit;
  end;

  LEditingId := FEditingId;
  LWarehouseId := FWarehouse.Id;
  LCapacityText := eCapacity.Text;
  LPlacesService := FServices.Places;

  bSave.Enabled := False;
  bDelete.Enabled := False;

  RunAsync(
    procedure
    begin
      if LEditingId = 0 then
        LPlacesService.CreatePlace(LWarehouseId, PlaceName, LCapacityText)
      else
        LPlacesService.UpdatePlace(LEditingId, LWarehouseId, PlaceName, LCapacityText);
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


procedure TfPlaces.bAddClick(Sender: TObject);
begin
  ResetForm;
  pPlaces.Visible := True;
  gPlacesResize(nil);
  eName.SetFocus;
end;

procedure TfPlaces.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfPlaces.bCancelClick(Sender: TObject);
begin
  ResetForm;
end;

procedure TfPlaces.bDeleteClick(Sender: TObject);
var
  LEditingId: Integer;
  LPlacesService: IPlacesService;
begin
  if FEditingId = 0 then
    Exit;

  LEditingId := FEditingId;
  LPlacesService := FServices.Places;

  bDelete.Enabled := False;
  bSave.Enabled := False;

  RunAsync(
    procedure
    begin
      LPlacesService.DeletePlace(LEditingId);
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

procedure TfPlaces.gPlacesGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FPlaces)) then
    Exit;

  case ACol of
    0: Value := FPlaces[ARow].Id;
    1: Value := FPlaces[ARow].Name;
    2: Value := FPlaces[ARow].Capacity;
  end;
end;

procedure TfPlaces.gPlacesResize(Sender: TObject);
const
  BorderReserve = 6;
var
  ScrollWidth: Single;
  AvailableWidth: Single;
begin
  if Assigned(gPlaces.VScrollBar) and gPlaces.VScrollBar.Visible then
    ScrollWidth := gPlaces.VScrollBar.Width
  else
    ScrollWidth := 0;

  AvailableWidth := gPlaces.Width - colPlaceId.Width - colPlaceCapacity.Width - ScrollWidth - BorderReserve;

  if AvailableWidth > 100 then
    colPlaceName.Width := AvailableWidth
  else
    colPlaceName.Width := 100;
end;

end.

