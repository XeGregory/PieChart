program PPieChart;

uses
  Vcl.Forms,
  UPieChart in 'UPieChart.pas' {FormPicChart},
  PieChart in 'PieChart.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormPicChart, FormPicChart);
  Application.Run;
end.
