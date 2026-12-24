unit uGoodLocations;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  System.Rtti, FMX.Types, FMX.Controls, FMX.Controls.Presentation, FMX.StdCtrls,
  FMX.Grid.Style, FMX.ScrollBox, FMX.Grid, FMX.Dialogs, uServiceInterfaces,
  uBaseFrame, uGoodItem, uGoodLocationItem;

type
  TfGoodLocations = class(TBaseFrame)
    pHeader: TPanel;
    bBack: TButton;
    lGoodInfo: TLabel;
    cbGroupByBatches: TCheckBox;
    gLocations: TGrid;
    colWarehouseName: TStringColumn;
    colPlaceName: TStringColumn;
    colBatchId: TIntegerColumn;
    colAmount: TIntegerColumn;
    procedure bBackClick(Sender: TObject);
    procedure cbGroupByBatchesChange(Sender: TObject);
    procedure gLocationsGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
    procedure gLocationsResize(Sender: TObject);
  private
    FGood: TGoodItem;
    FLocations: TArray<TGoodLocationItem>;
    procedure RefreshGrid;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

uses
  uNavigation, uGoodsService;
procedure TfGoodLocations.RefreshGrid;
var
  LIsGrouped: Boolean;
  LGoodId: Integer;
  LGoodsService: IGoodsService;
begin
  LIsGrouped := cbGroupByBatches.IsChecked;
  colBatchId.Visible := not LIsGrouped;

  LGoodId := FGood.Id;
  LGoodsService := FServices.Goods;

  RunAsync<TArray<TGoodLocationItem>>(
    function: TArray<TGoodLocationItem>
    begin
      Result := LGoodsService.GetGoodLocations(LGoodId, LIsGrouped);
    end,

    procedure(AItems: TArray<TGoodLocationItem>)
    var
      TotalStored: Integer;
      Item: TGoodLocationItem;
    begin
      FLocations := AItems;

      TotalStored := 0;
      for Item in FLocations do
        Inc(TotalStored, Item.Amount);

      lGoodInfo.Text := Format('%s (ID: %d) — Total stored: %d',
        [FGood.Name, FGood.Id, TotalStored]);

      gLocations.BeginUpdate;
      try
        gLocations.RowCount := 0;
        gLocations.RowCount := Length(FLocations);
      finally
        gLocations.EndUpdate;
      end;
      gLocationsResize(nil);
    end,

    procedure(AErrorMsg: string)
    begin
      ShowMessage(AErrorMsg);
    end
  );
end;


procedure TfGoodLocations.OnEnter(const AParams: TValue);
begin
  if not AParams.IsEmpty then
    FGood := AParams.AsType<TGoodItem>;

  cbGroupByBatches.IsChecked := True;
  RefreshGrid;
end;

procedure TfGoodLocations.OnResume;
begin
  RefreshGrid;
end;

procedure TfGoodLocations.bBackClick(Sender: TObject);
begin
  Nav.Pop;
end;

procedure TfGoodLocations.cbGroupByBatchesChange(Sender: TObject);
begin
  RefreshGrid;
end;

procedure TfGoodLocations.gLocationsGetValue(Sender: TObject; const ACol, ARow: Integer;
  var Value: TValue);
begin
  if (ARow < 0) or (ARow >= Length(FLocations)) then
    Exit;

  case ACol of
    0: Value := FLocations[ARow].WarehouseName;
    1: Value := FLocations[ARow].PlaceName;
    2: Value := FLocations[ARow].BatchId;
    3: Value := FLocations[ARow].Amount;
  end;
end;

procedure TfGoodLocations.gLocationsResize(Sender: TObject);
const
  BorderReserve = 4;
var
  ScrollWidth, FixedColsWidth, AvailableWidth: Single;
begin
  if Assigned(gLocations.VScrollBar) and gLocations.VScrollBar.Visible then
    ScrollWidth := gLocations.VScrollBar.Width
  else
    ScrollWidth := 0;

  FixedColsWidth := colAmount.Width;
  if colBatchId.Visible then
    FixedColsWidth := FixedColsWidth + colBatchId.Width;

  AvailableWidth := gLocations.Width - FixedColsWidth - ScrollWidth - BorderReserve;
  if AvailableWidth > 200 then
  begin
    colWarehouseName.Width := AvailableWidth * 0.5;
    colPlaceName.Width := AvailableWidth * 0.5;
  end
  else
  begin
    colWarehouseName.Width := 100;
    colPlaceName.Width := 100;
  end;
end;

end.

