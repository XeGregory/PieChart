unit UPieChart;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.Samples.Spin;

type
  TFormPicChart = class(TForm)
    FontDialog: TFontDialog;
    BoxOptions: TGroupBox;
    BoxViewPieChart: TGroupBox;
    ViewPieChart: TImage;
    OptBorderEnabled: TCheckBox;
    OptDonut: TCheckBox;
    OptAnimated: TCheckBox;
    LabTitle: TLabel;
    OptTitle: TEdit;
    LabDescription: TLabel;
    OptDescription: TEdit;
    FontTitle: TButton;
    LabAnimationSpeed: TLabel;
    OptAnimationSpeed: TSpinEdit;
    LabLegendMargin: TLabel;
    OptLegendMargin: TSpinEdit;
    FontLegendre: TButton;
    RefrechDraw: TButton;
    OptShowLegend: TCheckBox;

    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure RefrechDrawClick(Sender: TObject);
    procedure FontTitleClick(Sender: TObject);
    procedure FontLegendreClick(Sender: TObject);

  private
    { Déclarations privées }
  public
    { Déclarations publiques }
  end;

var
  FormPicChart: TFormPicChart;

implementation

uses PieChart;

{$R *.dfm}

var
  FPieChart: TPieChart;

procedure TFormPicChart.FormCreate(Sender: TObject);
begin
  with OptLegendMargin do
  begin
    Increment := 1;
    MaxValue := 100;
    MinValue := 10;
    Value := 10;
  end;

  with OptAnimationSpeed do
  begin
    Increment := 10;
    MaxValue := 300;
    MinValue := 10;
    Value := 30;
  end;

  // Crée le composant TPieChart en fournissant l'image
  FPieChart := TPieChart.Create(ViewPieChart);
  FPieChart.Animated := True;
  FPieChart.IsDonut := True;
  FPieChart.ShowLegend := True;

  FPieChart.Title := 'Dessiner un diagramme circulaire';
  FPieChart.Description := 'Embarcadero Delphi';
  // Ajout de quelques segments avec leurs valeurs, couleurs et libellés
  FPieChart.AddSegment(2, 15921906, 'Segment 1');
  FPieChart.AddSegment(3, 14277081, 'Segment 2');
  FPieChart.AddSegment(4, 12566463, 'Segment 3');
  FPieChart.AddSegment(5, 16576979, 'Segment 4');
  FPieChart.AddSegment(6, 16644068, 'Segment 5');
  FPieChart.AddSegment(7, 16576979, 'Segment 6');
  FPieChart.AddSegment(10, 16377517, 'Segment 7');
  FPieChart.AddSegment(10, 16242297, 'Segment 8');
  FPieChart.AddSegment(10, 15645730, 'Segment 9');
  FPieChart.AddSegment(12, 12554509, 'Segment 10');
  FPieChart.AddSegment(15, 11109133, 'Segment 11');
  FPieChart.AddSegment(16, 8347912, 'Segment 12');

  FPieChart.Draw;
end;

procedure TFormPicChart.FormDestroy(Sender: TObject);
begin
  FPieChart.Free;
end;

procedure TFormPicChart.FontTitleClick(Sender: TObject);
begin
  if Assigned(FPieChart) then
  begin
    if FontDialog.Execute() then
    begin
      FPieChart.TitleFont.Assign(FontDialog.Font);
      FPieChart.Draw;
    end;
  end;
end;

procedure TFormPicChart.FontLegendreClick(Sender: TObject);
begin
  if Assigned(FPieChart) then
  begin
    if FontDialog.Execute() then
    begin
      FPieChart.LegendFont.Assign(FontDialog.Font);
      FPieChart.Draw;
    end;
  end;
end;

procedure TFormPicChart.RefrechDrawClick(Sender: TObject);
begin
  if Assigned(FPieChart) then
  begin
    FPieChart.Title := OptTitle.Text;
    FPieChart.Description := OptDescription.Text;
    FPieChart.BorderEnabled := OptBorderEnabled.Checked;
    FPieChart.IsDonut := OptDonut.Checked;
    FPieChart.AnimationSpeed := OptAnimationSpeed.Value / 100.0;
    FPieChart.Animated := OptAnimated.Checked;
    FPieChart.LegendMargin := OptLegendMargin.Value;
    FPieChart.ShowLegend := OptShowLegend.Checked;
    FPieChart.Draw;
  end;
end;

end.
