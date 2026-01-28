object FormPicChart: TFormPicChart
  Left = 0
  Top = 0
  BorderIcons = [biSystemMenu]
  Caption = 'PieChart v3'
  ClientHeight = 465
  ClientWidth = 707
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poDesktopCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object BoxOptions: TGroupBox
    AlignWithMargins = True
    Left = 536
    Top = 3
    Width = 168
    Height = 459
    Align = alRight
    Caption = ' Options '
    TabOrder = 0
    object LabAnimationSpeed: TLabel
      AlignWithMargins = True
      Left = 5
      Top = 197
      Width = 158
      Height = 15
      Align = alTop
      Caption = 'Vitesse d'#39'animation'
      ExplicitWidth = 103
    end
    object LabTitle: TLabel
      AlignWithMargins = True
      Left = 5
      Top = 20
      Width = 158
      Height = 15
      Align = alTop
      Caption = 'Titre'
      ExplicitWidth = 24
    end
    object LabLegendMargin: TLabel
      AlignWithMargins = True
      Left = 5
      Top = 271
      Width = 158
      Height = 15
      Align = alTop
      Caption = 'Marge L'#233'gende'
      ExplicitWidth = 82
    end
    object LabDescription: TLabel
      AlignWithMargins = True
      Left = 5
      Top = 70
      Width = 158
      Height = 15
      Align = alTop
      Caption = 'Description'
      ExplicitWidth = 60
    end
    object OptDonut: TCheckBox
      AlignWithMargins = True
      Left = 5
      Top = 174
      Width = 158
      Height = 17
      Align = alTop
      Caption = 'Donut'
      Checked = True
      State = cbChecked
      TabOrder = 0
    end
    object OptAnimated: TCheckBox
      AlignWithMargins = True
      Left = 5
      Top = 248
      Width = 158
      Height = 17
      Align = alTop
      Caption = 'Animation'
      Checked = True
      State = cbChecked
      TabOrder = 1
    end
    object OptAnimationSpeed: TSpinEdit
      AlignWithMargins = True
      Left = 5
      Top = 218
      Width = 158
      Height = 24
      Align = alTop
      AutoSelect = False
      MaxValue = 1000
      MinValue = 100
      TabOrder = 2
      Value = 100
    end
    object OptTitle: TEdit
      AlignWithMargins = True
      Left = 5
      Top = 41
      Width = 158
      Height = 23
      Align = alTop
      TabOrder = 3
      Text = 'Dessiner un diagramme circulaire'
    end
    object RefrechDraw: TButton
      AlignWithMargins = True
      Left = 5
      Top = 429
      Width = 158
      Height = 25
      Align = alBottom
      Caption = 'Actualiser'
      TabOrder = 4
      OnClick = RefrechDrawClick
    end
    object FontTitle: TButton
      AlignWithMargins = True
      Left = 5
      Top = 120
      Width = 158
      Height = 25
      Align = alTop
      Caption = 'Font Titre && Description'
      TabOrder = 5
      OnClick = FontTitleClick
    end
    object OptLegendMargin: TSpinEdit
      AlignWithMargins = True
      Left = 5
      Top = 292
      Width = 158
      Height = 24
      Align = alTop
      MaxValue = 0
      MinValue = 0
      TabOrder = 6
      Value = 0
    end
    object OptBorderEnabled: TCheckBox
      AlignWithMargins = True
      Left = 5
      Top = 151
      Width = 158
      Height = 17
      Align = alTop
      Caption = 'Bordure'
      Checked = True
      State = cbChecked
      TabOrder = 7
    end
    object FontLegendre: TButton
      AlignWithMargins = True
      Left = 5
      Top = 322
      Width = 158
      Height = 25
      Align = alTop
      Caption = 'Font L'#233'gende'
      TabOrder = 8
      OnClick = FontLegendreClick
    end
    object OptDescription: TEdit
      AlignWithMargins = True
      Left = 5
      Top = 91
      Width = 158
      Height = 23
      Align = alTop
      TabOrder = 9
      Text = 'Embarcadero Delphi'
    end
    object OptShowLegend: TCheckBox
      AlignWithMargins = True
      Left = 5
      Top = 353
      Width = 158
      Height = 17
      Align = alTop
      Caption = 'Afficher la l'#233'gendre'
      Checked = True
      State = cbChecked
      TabOrder = 10
      ExplicitLeft = 7
      ExplicitTop = 377
    end
  end
  object BoxViewPieChart: TGroupBox
    AlignWithMargins = True
    Left = 3
    Top = 3
    Width = 527
    Height = 459
    Align = alClient
    Caption = ' Diagramme '
    TabOrder = 1
    object ViewPieChart: TImage
      AlignWithMargins = True
      Left = 5
      Top = 20
      Width = 517
      Height = 434
      Align = alClient
      ExplicitLeft = 64
      ExplicitTop = -56
      ExplicitWidth = 273
      ExplicitHeight = 297
    end
  end
  object FontDialog: TFontDialog
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -18
    Font.Name = 'Segoe UI'
    Font.Style = []
    Options = []
    Left = 467
    Top = 43
  end
end
