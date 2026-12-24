unit uGoods;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants, uDispatch,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls, uMovement,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.Dialogs, System.Generics.Defaults, uServiceInterfaces,
  uBaseFrame, uHistory, uGoodItem, uMessages, FMX.ListBox, System.Generics.Collections, uGoodLocations;

type
  TGoodsSortField = (gsfId, gsfName, gsfAmount, gsfTotalCost);

  TfGoods = class(TBaseFrame)
    pGoods: TPanel;
    gGoods: TGrid;
    colGoodId: TIntegerColumn;
    colGoodName: TStringColumn;
    colGoodCost: TCurrencyColumn;
    eName: TEdit;
    eCost: TEdit;
    bSave: TButton;
    bCancel: TButton;
    bDelete: TButton;
    pHeader: TPanel;
    bWarehouses: TButton;
    bAddGood: TButton;
    bAddDelivery: TButton;
    colGoodAmount: TIntegerColumn;
    colGoodTotalCost: TCurrencyColumn;
    cbSort: TComboBox;
    bSortDir: TButton;
    bPlaces: TButton;
    bHistory: TButton;
    bMovement: TButton;
    bDispatch: TButton;
    procedure gGoodsGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gGoodsResize(Sender: TObject);
    procedure gGoodsCellClick(const Column: TColumn; const Row: Integer);
    procedure bSaveClick(Sender: TObject);
    procedure bCancelClick(Sender: TObject);
    procedure bDeleteClick(Sender: TObject);
    procedure bWarehousesClick(Sender: TObject);
    procedure bBackClick(Sender: TObject);
    procedure bAddGoodClick(Sender: TObject);
    procedure bAddDeliveryClick(Sender: TObject);
    procedure cbSortChange(Sender: TObject);
    procedure bSortDirClick(Sender: TObject);
    procedure bPlacesClick(Sender: TObject);
    procedure bHistoryClick(Sender: TObject);
    procedure bMovementClick(Sender: TObject);
    procedure bDispatchClick(Sender: TObject);
  private
    FGoods: TArray<TGoodItem>;
    FEditingId: Integer;
    FSortField: TGoodsSortField;
    FSortAscending: Boolean;
    procedure RefreshGrid;
    procedure ResetForm;
    procedure InitSortControls;
    procedure ApplySort;
    procedure RedrawGrid;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uWarehouses, uDeliveries, uGoodsService;

procedure TfGoods.RefreshGrid;
var
  LGoodsService: IGoodsService;
begin
  LGoodsService := FServices.Goods;

  RunAsync<TArray<TGoodItem>>(
  function: TArray<TGoodItem>
  begin
    Result := LGoodsService.GetAllGoods;
  end,

  procedure(AItems: TArray<TGoodItem>)
  begin
    FGoods := AItems;
    ApplySort;
    RedrawGrid;
  end);
end;

procedure TfGoods.ResetForm;
begin
  FEditingId := 0;
  eName.Text := '';
  eCost.Text := '';
  bSave.Text := 'Add';
  pGoods.Visible := False;
  gGoodsResize(nil);
  bDelete.Enabled := False;
  bPlaces.Enabled := False;
  gGoods.Selected := -1;
end;

procedure TfGoods.OnEnter(const AParams: TValue);
begin
  InitSortControls;
  RefreshGrid;
  ResetForm;
end;

procedure TfGoods.OnResume;
begin
  RefreshGrid;
end;

procedure TfGoods.gGoodsCellClick(const Column: TColumn; const Row: Integer);
begin
  if (Row < 0) or (Row >= Length(FGoods)) then
    Exit;

  FEditingId := FGoods[Row].Id;
  eName.Text := FGoods[Row].Name;
  eCost.Text := CurrToStr(FGoods[Row].Cost);

  bSave.Text := 'Save';
  bDelete.Enabled := True;
  pGoods.Visible := True;
  bPlaces.Enabled := True;
  gGoodsResize(nil);
end;

procedure TfGoods.bSaveClick(Sender: TObject);
var
  GoodName: string;
  GoodCost: Currency;
  LEditingId: Integer;
  LCostText: string;
  LGoodsService: IGoodsService;
begin
  GoodName := Trim(eName.Text);
  if GoodName = '' then
  begin
    ShowMessage(MSG_UI_ENTER_VALID_NAME);
    eName.SetFocus;
    Exit;
  end;

  if not TryStrToCurr(StringReplace(Trim(eCost.Text), '.', FormatSettings.DecimalSeparator, [rfReplaceAll]), GoodCost) or (GoodCost < 0) then
  begin
    ShowMessage(MSG_UI_ENTER_VALID_COST);
    eCost.SetFocus;
    Exit;
  end;

  LEditingId := FEditingId;
  LCostText := eCost.Text;
  LGoodsService := FServices.Goods;

  bSave.Enabled := False;
  bDelete.Enabled := False;

  RunAsync(
    procedure
    begin
      if LEditingId = 0 then
        LGoodsService.CreateGood(GoodName, LCostText)
      else
        LGoodsService.UpdateGood(LEditingId, GoodName, LCostText);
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


procedure TfGoods.bSortDirClick(Sender: TObject);
begin
  FSortAscending := not FSortAscending;
  if FSortAscending then
    bSortDir.Text := '↑'
  else
    bSortDir.Text := '↓';

  ApplySort;
  RedrawGrid;
end;

procedure TfGoods.InitSortControls;
begin
  if cbSort.Count = 0 then
  begin
    cbSort.BeginUpdate;
    try
      cbSort.Items.Add('Sort: ID');
      cbSort.Items.Add('Sort: Name');
      cbSort.Items.Add('Sort: Amount');
      cbSort.Items.Add('Sort: Total Cost');
      cbSort.ItemIndex := 0;
    finally
      cbSort.EndUpdate;
    end;
  end;
  FSortField := gsfId;
  FSortAscending := True;
  bSortDir.Text := '↑';
end;

procedure TfGoods.ApplySort;
var
  Dir: Integer;
begin
  if Length(FGoods) <= 1 then
    Exit;

  if FSortAscending then
    Dir := 1
  else
    Dir := -1;

  TArray.Sort<TGoodItem>(FGoods, TComparer<TGoodItem>.Construct(
    function(const Left, Right: TGoodItem): Integer
    begin
      case FSortField of
        gsfName:
          Result := AnsiCompareText(Left.Name, Right.Name);
        gsfAmount:
          Result := Left.Amount - Right.Amount;
        gsfTotalCost:
          if Left.TotalCost < Right.TotalCost then
            Result := -1
          else if Left.TotalCost > Right.TotalCost then
            Result := 1
          else
            Result := 0;
      else
        Result := Left.Id - Right.Id;
      end;

      if Result = 0 then
        Result := Left.Id - Right.Id
      else
        Result := Result * Dir;
    end
  ));
end;

procedure TfGoods.bAddDeliveryClick(Sender: TObject);
var
  SelectedGoodId: Integer;
begin
  SelectedGoodId := 0;
  if (gGoods.Row >= 0) and (gGoods.Row < Length(FGoods)) then
    SelectedGoodId := FGoods[gGoods.Row].Id;

  Nav.Push(TfDeliveries, SelectedGoodId);
end;

procedure TfGoods.bAddGoodClick(Sender: TObject);
begin
  ResetForm;
  pGoods.Visible := True;
  gGoodsResize(nil);
  eName.SetFocus;
end;

procedure TfGoods.bWarehousesClick(Sender: TObject);
begin
  Nav.Push(TfWarehouses);
end;

procedure TfGoods.cbSortChange(Sender: TObject);
begin
  case cbSort.ItemIndex of
    1: FSortField := gsfName;
    2: FSortField := gsfAmount;
    3: FSortField := gsfTotalCost;
  else
    FSortField := gsfId;
  end;

  ApplySort;
  RedrawGrid;
end;

procedure TfGoods.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfGoods.bCancelClick(Sender: TObject);
begin
  ResetForm();
end;

procedure TfGoods.bDeleteClick(Sender: TObject);
var
  LEditingId: Integer;
  LGoodsService: IGoodsService;
begin
  if FEditingId = 0 then
    Exit;

  LEditingId := FEditingId;
  LGoodsService := FServices.Goods;

  bDelete.Enabled := False;
  bSave.Enabled := False;

  RunAsync(
    procedure
    begin
      LGoodsService.DeleteGood(LEditingId);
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

procedure TfGoods.bDispatchClick(Sender: TObject);
var
  SelectedGoodId: Integer;
begin
  SelectedGoodId := 0;
  if (gGoods.Row >= 0) and (gGoods.Row < Length(FGoods)) then
    SelectedGoodId := FGoods[gGoods.Row].Id;

  Nav.Push(TfDispatch, SelectedGoodId);
end;

procedure TfGoods.bHistoryClick(Sender: TObject);
begin
  Nav.Push(TfHistory);
end;

procedure TfGoods.bMovementClick(Sender: TObject);
begin
  Nav.Push(TfMovement);
end;

procedure TfGoods.bPlacesClick(Sender: TObject);
var
  Row: Integer;
begin
  Row := gGoods.Row;
  if (Row < 0) or (Row >= Length(FGoods)) then
    Exit;

  Nav.Push(TfGoodLocations, TValue.From<TGoodItem>(FGoods[Row]));
end;

procedure TfGoods.gGoodsGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FGoods)) then
    Exit;

  case ACol of
    0: Value := FGoods[ARow].Id;
    1: Value := FGoods[ARow].Name;
    2: Value := FGoods[ARow].Cost;
    3: Value := FGoods[ARow].Amount;
    4: Value := FGoods[ARow].TotalCost;
  end;
end;

procedure TfGoods.gGoodsResize(Sender: TObject);
const
  BorderReserve = 8;
var
  ScrollWidth: Single;
  AvailableWidth: Single;
begin
  if Assigned(gGoods.VScrollBar) and gGoods.VScrollBar.Visible then
    ScrollWidth := gGoods.VScrollBar.Width
  else
    ScrollWidth := 0;

  AvailableWidth := gGoods.Width
    - colGoodId.Width
    - colGoodCost.Width
    - colGoodAmount.Width
    - colGoodTotalCost.Width
    - ScrollWidth
    - BorderReserve;

  if AvailableWidth > 100 then
    colGoodName.Width := AvailableWidth
  else
    colGoodName.Width := 100;
end;

procedure TfGoods.RedrawGrid;
begin
  gGoods.BeginUpdate;
  try
    gGoods.RowCount := 0;
    gGoods.RowCount := Length(FGoods);
  finally
    gGoods.EndUpdate;
  end;
  gGoodsResize(nil);
end;
end.

