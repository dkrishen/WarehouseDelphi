unit uGoods;

interface

uses uBaseFrame, System.Rtti, System.Classes, FMX.Types, FMX.Controls,
  FMX.Controls.Presentation, FMX.StdCtrls, FMX.Grid.Style, FMX.ScrollBox,
  FMX.Grid, uGoodsModel;

type
  TfGoods = class(TBaseFrame)
    Panel1: TPanel;
    gGoods: TGrid;
    colGoodId: TIntegerColumn;
    colGoodName: TStringColumn;
    colGoodCost: TCurrencyColumn;
    procedure gGoodsGetValue(Sender: TObject; const ACol, ARow: Integer;
      var Value: TValue);
  private
  FGoods: TGoodsArray;
  public
    procedure OnEnter(const AParams: TValue); override;
    procedure OnResume; override;
  end;

implementation

{$R *.fmx}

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

procedure TfGoods.OnEnter(const AParams: TValue);
begin
  Name := 'Goods';
  FGoods := TGoodsRepository.GetTestGoods;
  gGoods.RowCount := Length(FGoods);
end;

procedure TfGoods.OnResume;
begin

end;

end.
