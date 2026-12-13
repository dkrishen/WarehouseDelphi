unit uGoods;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Edit, FMX.Dialogs,
  uBaseFrame, uGoodsModel;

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
    procedure gGoodsGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gGoodsResize(Sender: TObject);
    procedure gGoodsCellClick(const Column: TColumn; const Row: Integer);
    procedure bSaveClick(Sender: TObject);
    procedure bCancelClick(Sender: TObject);
    procedure bDeleteClick(Sender: TObject);
  private
    FGoods: TGoodsArray;
    FEditingId: Integer;
    procedure RefreshGrid;
    procedure ResetForm;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

procedure TfGoods.RefreshGrid;
begin
  FGoods := TGoodsRepository.GetAll;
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
  bCancel.Visible := False;
  bDelete.Enabled := False;
  gGoods.Selected := -1;
end;

procedure TfGoods.OnEnter(const AParams: TValue);
begin
  Name := 'Goods';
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
  bCancel.Visible := True;
  bDelete.Enabled := True;
end;

procedure TfGoods.bSaveClick(Sender: TObject);
var
  GoodName: string;
  GoodCost: Currency;
begin
  GoodName := Trim(eName.Text);
  if GoodName = '' then
  begin
    ShowMessage('Enter a valid Name');
    eName.SetFocus;
    Exit;
  end;

  if not TryStrToCurr(StringReplace(Trim(eCost.Text), '.', FormatSettings.DecimalSeparator, [rfReplaceAll]), GoodCost) or (GoodCost < 0) then
  begin
    ShowMessage('Enter a valid Cost');
    eCost.SetFocus;
    Exit;
  end;

  if FEditingId = 0 then
    TGoodsRepository.Add(GoodName, GoodCost)
  else
    TGoodsRepository.Update(FEditingId, GoodName, GoodCost);

  RefreshGrid;
  ResetForm;
end;

procedure TfGoods.bCancelClick(Sender: TObject);
begin
  ResetForm();
end;

procedure TfGoods.bDeleteClick(Sender: TObject);
begin
  if FEditingId = 0 then
    Exit;

  TGoodsRepository.Delete(FEditingId);
  RefreshGrid;
  ResetForm;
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
  end;
end;

procedure TfGoods.gGoodsResize(Sender: TObject);
const
  BorderReserve = 4;
var
  ScrollWidth: Single;
  AvailableWidth: Single;
begin
  if Assigned(gGoods.VScrollBar) and gGoods.VScrollBar.Visible then
    ScrollWidth := gGoods.VScrollBar.Width
  else
    ScrollWidth := 0;

  AvailableWidth := gGoods.Width - colGoodId.Width - colGoodCost.Width - ScrollWidth - BorderReserve;

  if AvailableWidth > 100 then
    colGoodName.Width := AvailableWidth
  else
    colGoodName.Width := 100;
end;

end.

