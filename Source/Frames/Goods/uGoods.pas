unit uGoods;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.Dialogs,
  uBaseFrame, uGoodItem, uMessages;

type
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
  private
    FGoods: TGoodItemArray;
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
  uNavigation, uWarehouses, uDeliveries, uGoodsService;

procedure TfGoods.RefreshGrid;
begin
  FGoods := TGoodsService.GetAllGoods;
  gGoods.BeginUpdate;
  try
    gGoods.RowCount := 0;
    gGoods.RowCount := Length(FGoods);
  finally
    gGoods.EndUpdate;
  end;
  gGoodsResize(nil);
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
  gGoods.Selected := -1;
end;

procedure TfGoods.OnEnter(const AParams: TValue);
begin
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
  gGoodsResize(nil);
end;

procedure TfGoods.bSaveClick(Sender: TObject);
var
  GoodName: string;
  GoodCost: Currency;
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

  try
    if FEditingId = 0 then
      TGoodsService.CreateGood(GoodName, eCost.Text)
    else
      TGoodsService.UpdateGood(FEditingId, GoodName, eCost.Text);

    RefreshGrid;
    ResetForm;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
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

procedure TfGoods.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfGoods.bCancelClick(Sender: TObject);
begin
  ResetForm();
end;

procedure TfGoods.bDeleteClick(Sender: TObject);
begin
  if FEditingId = 0 then
    Exit;

  try
    TGoodsService.DeleteGood(FEditingId);
    RefreshGrid;
    ResetForm;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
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
  BorderReserve = 6;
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

end.

