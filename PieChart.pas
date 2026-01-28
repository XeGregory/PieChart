unit PieChart;

interface

uses
  Winapi.Windows, System.Classes, System.SysUtils, Vcl.Graphics,
  Vcl.ExtCtrls, Vcl.Controls, System.Math, Vcl.Forms;

type
  // TSeries représente un segment du diagramme circulaire.
  // Chaque segment possède une valeur numérique, une couleur et un libellé (texte description, tronqué à 30 caractères si nécessaire).
  TSeries = record
    Value: Double;      // Valeur numérique du segment (utilisée pour déterminer la part du cercle)
    Color: TColor;      // Couleur du segment
    LabelText: string;  // Libellé associé au segment (max 30 caractères)
  end;

  // TChartDimensions regroupe toutes les dimensions calculées nécessaires pour le dessin du diagramme
  // (marges, taille disponible, dimensions du diagramme, légende, etc.)
  TChartDimensions = record
    Margin: Integer;          // Marge extérieure calculée
    TitleMargin: Integer;     // Espacement entre la marge et le titre
    LegendBoxSize: Integer;   // Taille (largeur/hauteur) de la boîte qui représente la couleur d'un segment dans la légende
    LegendSpacing: Integer;   // Espacement entre les boîtes de légende
    TopOffset: Integer;       // Espace occupé en haut (marge + titre)
    AvailWidth: Integer;      // Largeur disponible pour le dessin
    AvailHeight: Integer;     // Hauteur disponible pour le dessin
    LegendWidth: Integer;     // Largeur consacrée à la légende
    LegendTotalHeight: Integer; // Hauteur totale de la légende (pour centrer verticalement)
    ChartSize: Integer;       // Taille (diamètre) du diagramme circulaire
    GroupWidth: Integer;      // Largeur totale du groupe (diagramme + légende)
    GroupHeight: Integer;     // Hauteur totale du groupe
    GroupX: Integer;          // Position X du groupe centré dans l'image
    GroupY: Integer;          // Position Y du groupe centré dans l'image
    DiagramX: Integer;        // Position X du diagramme dans le groupe
    DiagramY: Integer;        // Position Y du diagramme dans le groupe
    CenterX: Integer;         // Coordonnée X du centre du diagramme
    CenterY: Integer;         // Coordonnée Y du centre du diagramme
    Radius: Integer;          // Rayon du diagramme (la moitié du diamètre)
  end;

  { TPieChart dessine un diagramme circulaire sur un TImage.
    La classe gère :
      - Le dessin du diagramme (ou donut) en fonction des segments ajoutés.
      - L'affichage du titre en haut et d'une description en bas.
      - L'affichage d'une légende sur le côté si la propriété ShowLegend est activée.
      - Une bordure autour de l'image.
    L'animation et le redimensionnement sont gérés par un unique timer (FTimer).
    Si le TImage est trop petit (inférieur à MIN_IMAGE_WIDTH ou MIN_IMAGE_HEIGHT),
    une exception est levée pour éviter des erreurs de rendu. }
  TPieChart = class
  private
    FSeries: array of TSeries;   // Liste dynamique des segments
    FImage: TImage;              // Composant TImage où le diagramme est dessiné
    FTitle: string;              // Titre affiché en haut
    FIsDonut: Boolean;           // Indique si le diagramme doit s'afficher en mode "donut"
    FAnimationEnabled: Boolean;  // Indique si l'animation est activée
    FAnimationProgress: Single;  // Progrès de l'animation (variant de 0 à 1)
    FAnimationSpeed: Single;     // Vitesse de l'animation (facteur multiplicateur)
    FTimer: TTimer;              // Timer unique pour gérer animation et redimensionnement
    FNeedsRedraw: Boolean;       // Flag indiquant qu'un redessin est requis (ex : redimensionnement)
    FTitleFont: TFont;           // Police utilisée pour le titre et la description
    FLegendFont: TFont;          // Police utilisée pour la légende
    FLegendMargin: Integer;      // Marge entre le diagramme et la légende
    FBorderEnabled: Boolean;     // Indique si une bordure doit être affichée autour de l'image
    FBorderColor: TColor;        // Couleur de cette bordure
    FBorderWidth: Integer;       // Épaisseur de la bordure (en pixels)
    FDescription: string;        // Texte de description affiché en bas de l'image
    FShowLegend: Boolean;        // Propriété contrôle l'affichage de la légende (True = affichée, False = masquée)
    FExceptionRaised: Boolean;   // Flag pour éviter la répétition de la levée d'exception si l'image est trop petite
    // Constantes minimales pour les dimensions du TImage (évite les erreurs d'étendue)
    const
      MIN_IMAGE_WIDTH = 50;
      MIN_IMAGE_HEIGHT = 50;
    // Méthodes internes
    procedure TimerEvent(Sender: TObject);
    procedure ImageResize(Sender: TObject);
    procedure SetIsDonut(const Value: Boolean);
    procedure DrawChart;
    procedure CalcDimensions(out D: TChartDimensions);
    function GetTotal: Double;
    // Fonction d'interpolation "ease‑out" fixe.
    function Easing(X: Single): Single;
  public
    constructor Create(AImage: TImage);
    destructor Destroy; override;
    // Ajoute un segment au diagramme (le libellé sera tronqué à 30 caractères si nécessaire)
    procedure AddSegment(Value: Double; Color: TColor; const ALabelText: string);
    // Efface tous les segments du diagramme.
    procedure Clear;
    // Lance le dessin (déclenche l'animation si activée)
    procedure Draw;
    // Propriétés publiques
    property Title: string read FTitle write FTitle;
    property IsDonut: Boolean read FIsDonut write SetIsDonut;
    property Animated: Boolean read FAnimationEnabled write FAnimationEnabled;
    property AnimationSpeed: Single read FAnimationSpeed write FAnimationSpeed;
    property TitleFont: TFont read FTitleFont;
    property LegendFont: TFont read FLegendFont;
    property LegendMargin: Integer read FLegendMargin write FLegendMargin;
    property BorderEnabled: Boolean read FBorderEnabled write FBorderEnabled;
    property BorderColor: TColor read FBorderColor write FBorderColor;
    property BorderWidth: Integer read FBorderWidth write FBorderWidth;
    property Description: string read FDescription write FDescription;
    // La propriété ShowLegend permet de contrôler l'affichage de la légende ;
    // si True, le diagramme affiche une légende à côté du graphique,
    // sinon la légende est masquée.
    property ShowLegend: Boolean read FShowLegend write FShowLegend;
  end;

implementation

uses
  GDIPOBJ, GDIPAPI;

const
  // Définition des constantes pour le calcul des espacements et dimensions en fonction du DPI.
  cMarginFactor        = 10;    // Facteur de marge extérieure
  cTitleMarginFactor   = 5;     // Facteur d'espacement entre la marge et le titre
  cLegendBoxSizeFactor = 15;    // Facteur de taille de la boîte de légende
  cLegendSpacingFactor = 5;     // Facteur d'espacement entre les boîtes de légende
  cPieChartScale       = 0.8;   // Facteur de réduction appliqué au diagramme pour s'adapter à l'espace disponible
  cBaseDelta           = 0.05;  // Incrément de progression pour l'animation
  cSleepTime           = 30;    // Intervalle d'actualisation du timer (en milliséc.)
  cLegendTextPadding   = 5;     // Espacement entre la boîte de légende et le texte

type
  TControlAccess = class(TControl);

{----------------------------------------------------------------------}
{ Fonction ColorToGPColor }
{----------------------------------------------------------------------}
// Convertit un TColor en TGPColor utilisé par GDI+ pour permettre le dessin.
function ColorToGPColor(AColor: TColor): TGPColor;
var
  rgb: Cardinal;
  r, g, b: Byte;
begin
  rgb := ColorToRGB(AColor);
  r := rgb and $FF;
  g := (rgb shr 8) and $FF;
  b := (rgb shr 16) and $FF;
  Result := TGPColor($FF000000 or (r shl 16) or (g shl 8) or b);
end;

{----------------------------------------------------------------------}
{ Méthode Create }
{----------------------------------------------------------------------}
constructor TPieChart.Create(AImage: TImage);
begin
  if AImage = nil then
    raise Exception.Create('L''image ne doit pas être nil.');
  FImage := AImage;
  FTitle := '';
  SetLength(FSeries, 0);
  FIsDonut := False;
  FAnimationProgress := 1;   // Animation terminée par défaut
  FAnimationEnabled := True;
  FAnimationSpeed := 1.0;
  FExceptionRaised := False;
  FNeedsRedraw := False;

  // Création des polices utilisées.
  FTitleFont := TFont.Create;
  FTitleFont.Name := 'Arial';
  FTitleFont.Size := 12;
  FTitleFont.Color := clBlack;

  FLegendFont := TFont.Create;
  FLegendFont.Name := 'Arial';
  FLegendFont.Size := 10;
  FLegendFont.Color := clBlack;
  FLegendMargin := 10;

  // Configuration des propriétés de la bordure et de la description.
  FBorderEnabled := True;
  FBorderColor := clBlack;
  FBorderWidth := 1;
  FDescription := '';
  FShowLegend := True;

  // Création du timer unique pour l'animation et le redimensionnement.
  // Ce timer est créé avec l'objet TImage comme propriétaire pour la gestion de la mémoire.
  FTimer := TTimer.Create(FImage);
  FTimer.Enabled := False;
  FTimer.Interval := cSleepTime;
  FTimer.OnTimer := TimerEvent;

  // Association de l'événement OnResize du TImage.
  // Lorsque l'image est redimensionnée, ImageResize est appelée.
  TControlAccess(FImage).OnResize := ImageResize;
end;

{----------------------------------------------------------------------}
{ Méthode Destroy }
{----------------------------------------------------------------------}
destructor TPieChart.Destroy;
begin
  FTimer.Free;
  FTitleFont.Free;
  FLegendFont.Free;
  inherited;
end;

{----------------------------------------------------------------------}
{ Méthode AddSegment }
{----------------------------------------------------------------------}
// Ajoute un segment au diagramme. La valeur doit être > 0, et le libellé est tronqué si nécessaire.
procedure TPieChart.AddSegment(Value: Double; Color: TColor; const ALabelText: string);
var
  Index: Integer;
begin
  if Value <= 0 then
    raise Exception.Create('La valeur doit être supérieure à zéro.');
  Index := Length(FSeries);
  SetLength(FSeries, Index + 1);
  FSeries[Index].Value := Value;
  FSeries[Index].Color := Color;
  if Length(ALabelText) > 30 then
    FSeries[Index].LabelText := Copy(ALabelText, 1, 30)
  else
    FSeries[Index].LabelText := ALabelText;
end;

{----------------------------------------------------------------------}
{ Méthode Clear }
{----------------------------------------------------------------------}
// Supprime tous les segments du diagramme.
procedure TPieChart.Clear;
begin
  SetLength(FSeries, 0);
end;

{----------------------------------------------------------------------}
{ Setter de la propriété IsDonut }
{----------------------------------------------------------------------}
// Modifie le mode "donut" et redessine le diagramme si nécessaire.
procedure TPieChart.SetIsDonut(const Value: Boolean);
begin
  if FIsDonut <> Value then
  begin
    FIsDonut := Value;
    Draw;
  end;
end;

{----------------------------------------------------------------------}
{ Méthode ImageResize }
{----------------------------------------------------------------------}
// Cette méthode est appelée lorsque le TImage est redimensionné.
// On signale qu'un redessin est nécessaire et on active le timer unique.
procedure TPieChart.ImageResize(Sender: TObject);
begin
  FNeedsRedraw := True;
  FTimer.Enabled := True;
end;

{----------------------------------------------------------------------}
{ Méthode TimerEvent }
{----------------------------------------------------------------------}
// Cette méthode est appelée périodiquement par FTimer et traite à la fois
// l'animation et le redimensionnement. Elle incrémente la progression de l'animation,
// vérifie si un redessin est nécessaire et, le cas échéant, appelle DrawChart.
procedure TPieChart.TimerEvent(Sender: TObject);
var
  Delta: Single;
begin
  // Vérification des dimensions minimales du TImage.
  if (FImage.Width < MIN_IMAGE_WIDTH) or (FImage.Height < MIN_IMAGE_HEIGHT) then
  begin
    if not FExceptionRaised then
    begin
      FExceptionRaised := True;
      raise Exception.Create('L''image est trop petite pour afficher le diagramme.');
    end;
    Exit;
  end
  else
    FExceptionRaised := False;

  // Mise à jour de l'animation si elle est activée et pas encore terminée.
  if FAnimationEnabled and (FAnimationProgress < 1) then
  begin
    Delta := cBaseDelta * FAnimationSpeed;
    FAnimationProgress := FAnimationProgress + Delta;
    if FAnimationProgress > 1 then
      FAnimationProgress := 1;
    FNeedsRedraw := True;
  end;

  // Si un redessin est requis (redimensionnement ou animation en cours), dessine le diagramme.
  if FNeedsRedraw then
  begin
    DrawChart;
    FNeedsRedraw := False;
  end;

  // Si l'animation est terminée et aucun redessin n'est demandé, désactive le timer.
  if (not FAnimationEnabled or (FAnimationProgress = 1)) and (not FNeedsRedraw) then
    FTimer.Enabled := False;
end;

{----------------------------------------------------------------------}
{ Méthode Easing }
{----------------------------------------------------------------------}
// Fonction d'interpolation "ease‑out" : la progression débute rapidement et ralentit à la fin.
// La formule utilisée est : 1 - (1 - X)^3
function TPieChart.Easing(X: Single): Single;
begin
  Result := 1 - Power(1 - X, 3);
end;

{----------------------------------------------------------------------}
{ Méthode GetTotal }
{----------------------------------------------------------------------}
// Calcule et renvoie la somme totale des valeurs de tous les segments.
function TPieChart.GetTotal: Double;
var
  I: Integer;
begin
  Result := 0;
  for I := Low(FSeries) to High(FSeries) do
    Result := Result + FSeries[I].Value;
end;

{----------------------------------------------------------------------}
{ Méthode CalcDimensions }
{----------------------------------------------------------------------}
// Calcule toutes les dimensions nécessaires pour dessiner le diagramme,
// en prenant en compte les marges, le titre, la légende et l'espace disponible dans le TImage.
procedure TPieChart.CalcDimensions(out D: TChartDimensions);
var
  ScaleFactor: Single;
  TitleHeight: Integer;
  I: Integer;
  s: string;
begin
  // Facteur d'échelle basé sur le DPI (points par pouce).
  ScaleFactor := FImage.CurrentPPI / 96;
  D.Margin := Round(cMarginFactor * ScaleFactor);
  D.TitleMargin := Round(cTitleMarginFactor * ScaleFactor);
  D.LegendBoxSize := Round(cLegendBoxSizeFactor * ScaleFactor);
  D.LegendSpacing := Round(cLegendSpacingFactor * ScaleFactor);

  // Calcul de l'espace nécessaire pour le titre.
  if FTitle <> '' then
  begin
    FImage.Canvas.Font.Assign(FTitleFont);
    TitleHeight := FImage.Canvas.TextHeight(FTitle);
    D.TopOffset := D.Margin + TitleHeight + D.TitleMargin;
  end
  else
    D.TopOffset := D.Margin;

  // Calcul de l'espace disponible pour le dessin après les marges.
  D.AvailWidth := FImage.Width - (2 * D.Margin);
  D.AvailHeight := FImage.Height - D.TopOffset - D.Margin;

  // Si la légende est affichée, calcule la largeur et hauteur totales de la légende.
  if FShowLegend then
  begin
    D.LegendWidth := D.LegendBoxSize + cLegendTextPadding;
    FImage.Canvas.Font.Assign(FLegendFont);
    for I := Low(FSeries) to High(FSeries) do
    begin
      s := FloatToStr(FSeries[I].Value);
      if FImage.Canvas.TextWidth(s) + D.LegendBoxSize + cLegendTextPadding > D.LegendWidth then
        D.LegendWidth := FImage.Canvas.TextWidth(s) + D.LegendBoxSize + cLegendTextPadding;
    end;
    D.LegendTotalHeight := (Length(FSeries) * D.LegendBoxSize) +
      ((Length(FSeries) - 1) * D.LegendSpacing);
  end
  else
  begin
    D.LegendWidth := 0;
    D.LegendTotalHeight := 0;
  end;

  // Calcul de la taille du diagramme en fonction de l'espace disponible.
  if (D.AvailWidth - D.LegendWidth - D.LegendSpacing) > 0 then
    D.ChartSize := Round(Min(D.AvailHeight, D.AvailWidth - D.LegendWidth - D.LegendSpacing) * cPieChartScale)
  else
    D.ChartSize := 0;

  // Calcul de la taille totale du groupe (diagramme + légende) pour le centrage.
  if FShowLegend then
  begin
    D.GroupWidth := D.ChartSize + (D.LegendSpacing * 2) + D.LegendWidth;
    D.GroupHeight := Max(D.ChartSize, D.LegendTotalHeight);
  end
  else
  begin
    D.GroupWidth := D.ChartSize;
    D.GroupHeight := D.ChartSize;
  end;

  // Calcul des positions pour centrer le groupe dans l'image.
  D.GroupX := D.Margin + ((D.AvailWidth - D.GroupWidth) div 2);
  D.GroupY := D.TopOffset + ((D.AvailHeight - D.GroupHeight) div 2);

  // Positionnement du diagramme au sein du groupe.
  D.DiagramX := D.GroupX;
  if FShowLegend then
    D.DiagramY := D.GroupY + ((D.GroupHeight - D.ChartSize) div 2)
  else
    D.DiagramY := D.GroupY;

  // Calcul du centre et du rayon du diagramme.
  D.CenterX := D.DiagramX + (D.ChartSize div 2);
  D.CenterY := D.DiagramY + (D.ChartSize div 2);
  D.Radius := D.ChartSize div 2;
end;

{----------------------------------------------------------------------}
{ Méthode DrawChart }
{----------------------------------------------------------------------}
// Cette méthode effectue le dessin complet du diagramme sur un bitmap,
// puis affecte ce bitmap à FImage.Picture.Bitmap pour l'affichage.
// Le dessin inclut le titre, le diagramme (ou donut), la légende et la description.
procedure TPieChart.DrawChart;
var
  I: Integer;
  Total, SegmentAngle, StartAngle, CurrentSweep, RemainingAngle: Double;
  Bmp: TBitmap;
  Canvas: TCanvas;
  D: TChartDimensions;
  EffectiveProgress: Double;
  GPGraphics: TGPGraphics;
  GPRect: TGPRectF;
  TitleWidth, TitleX: Integer;
  s: string;
  LegendMarginScaled: Integer;
  DescWidth, DescX, DescY: Integer;
begin
  // Vérifie que FImage respecte les dimensions minimales requises.
  if (FImage.Width < MIN_IMAGE_WIDTH) or (FImage.Height < MIN_IMAGE_HEIGHT) then
    raise Exception.Create('L''image est trop petite pour afficher le diagramme.');

  Total := GetTotal;
  if Total = 0 then
    raise Exception.Create('La somme des valeurs est nulle, impossible de dessiner le diagramme.');

  // Calcul des dimensions d'affichage.
  CalcDimensions(D);
  if (D.AvailWidth <= 0) or (D.AvailHeight <= 0) or (D.ChartSize <= 0) then Exit;
  if FShowLegend and ((D.AvailWidth - D.LegendWidth - D.LegendSpacing) <= 0) then Exit;

  LegendMarginScaled := Round(FLegendMargin * (FImage.CurrentPPI / 96));

  // Création d'un bitmap temporaire pour le dessin.
  Bmp := TBitmap.Create;
  try
    Bmp.PixelFormat := pf32Bit;
    Bmp.SetSize(FImage.Width, FImage.Height);
    Canvas := Bmp.Canvas;

    // Remplit le fond avec la couleur blanche.
    Canvas.Brush.Color := clWhite;
    Canvas.FillRect(Rect(0, 0, FImage.Width, FImage.Height));

    // Affiche le titre centré en haut.
    if FTitle <> '' then
    begin
      Canvas.Font.Assign(FTitleFont);
      TitleWidth := Canvas.TextWidth(FTitle);
      TitleX := (FImage.Width - TitleWidth) div 2;
      Canvas.TextOut(TitleX, D.Margin, FTitle);
    end;

    // Création d'un objet GDI+ pour dessiner le diagramme.
    GPGraphics := TGPGraphics.Create(Bmp.Canvas.Handle);
    try
      GPGraphics.SetSmoothingMode(SmoothingModeAntiAlias);
      // Définition du rectangle englobant le diagramme.
      GPRect.X := D.CenterX - D.Radius;
      GPRect.Y := D.CenterY - D.Radius;
      GPRect.Width := D.Radius * 2;
      GPRect.Height := D.Radius * 2;

      // Applique l'interpolation "ease‑out" à la progression.
      EffectiveProgress := Easing(FAnimationProgress);
      RemainingAngle := 360 * EffectiveProgress;
      StartAngle := 0;
      // Dessin de chaque segment du diagramme.
      for I := Low(FSeries) to High(FSeries) do
      begin
        SegmentAngle := (FSeries[I].Value / Total) * 360;
        if RemainingAngle >= SegmentAngle then
          CurrentSweep := SegmentAngle
        else if RemainingAngle > 0 then
          CurrentSweep := RemainingAngle
        else
          CurrentSweep := 0;
        if CurrentSweep > 0 then
        begin
          var Brush: TGPSolidBrush := TGPSolidBrush.Create(ColorToGPColor(FSeries[I].Color));
          var Pen: TGPPen := TGPPen.Create(ColorToGPColor(clBlack), 1);
          try
            GPGraphics.FillPie(Brush, GPRect, StartAngle, CurrentSweep);
            GPGraphics.DrawPie(Pen, GPRect, StartAngle, CurrentSweep);
          finally
            Brush.Free;
            Pen.Free;
          end;
        end;
        StartAngle := StartAngle + SegmentAngle;
        RemainingAngle := RemainingAngle - SegmentAngle;
        if RemainingAngle <= 0 then Break;
      end;

      // Si le mode donut est activé et l'animation terminée, dessine un trou central.
      if FIsDonut and (FAnimationProgress = 1) then
      begin
        var HoleRadius: Integer := D.Radius div 2;
        GPRect.X := D.CenterX - HoleRadius;
        GPRect.Y := D.CenterY - HoleRadius;
        GPRect.Width := HoleRadius * 2;
        GPRect.Height := HoleRadius * 2;
        var Brush: TGPSolidBrush := TGPSolidBrush.Create(ColorToGPColor(clWhite));
        try
          GPGraphics.FillEllipse(Brush, GPRect);
        finally
          Brush.Free;
        end;
        var Pen: TGPPen := TGPPen.Create(ColorToGPColor(clBlack), 1);
        try
          GPGraphics.DrawEllipse(Pen, GPRect);
        finally
          Pen.Free;
        end;
      end;
    finally
      GPGraphics.Free;
    end;

    // Dessin de la légende si elle doit être affichée.
    if FShowLegend then
    begin
      Canvas.Font.Assign(FLegendFont);
      var LegendX: Integer := D.DiagramX + D.ChartSize + LegendMarginScaled;
      var LegendY: Integer := D.GroupY + ((D.GroupHeight - D.LegendTotalHeight) div 2);
      for I := Low(FSeries) to High(FSeries) do
      begin
        Canvas.Brush.Color := FSeries[I].Color;
        Canvas.FillRect(Rect(LegendX, LegendY, LegendX + D.LegendBoxSize, LegendY + D.LegendBoxSize));
        Canvas.Pen.Color := clBlack;
        Canvas.Rectangle(LegendX, LegendY, LegendX + D.LegendBoxSize, LegendY + D.LegendBoxSize);
        Canvas.Brush.Style := bsClear;
        if FSeries[I].LabelText <> '' then
          s := FSeries[I].LabelText
        else
          s := FloatToStr(FSeries[I].Value);
        Canvas.TextOut(LegendX + D.LegendBoxSize + cLegendTextPadding,
          LegendY + ((D.LegendBoxSize - Canvas.TextHeight(s)) div 2), s);
        Canvas.Brush.Style := bsSolid;
        LegendY := LegendY + D.LegendBoxSize + D.LegendSpacing;
      end;
    end;

    // Affichage de la description en bas, centrée horizontalement.
    if FDescription <> '' then
    begin
      Canvas.Font.Assign(FTitleFont);
      DescWidth := Canvas.TextWidth(FDescription);
      DescX := (Bmp.Width - DescWidth) div 2;
      DescY := Bmp.Height - Canvas.TextHeight(FDescription) - D.Margin;
      Canvas.TextOut(DescX, DescY, FDescription);
    end;

    // Dessine une bordure autour de l'image si activée.
    if FBorderEnabled then
    begin
      Canvas.Pen.Color := FBorderColor;
      Canvas.Pen.Width := FBorderWidth;
      Canvas.Brush.Style := bsClear;
      Canvas.Rectangle(0, 0, Bmp.Width, Bmp.Height);
    end;

    // Affecte le bitmap dessiné au TImage pour l'affichage final.
    FImage.Picture.Bitmap := Bmp;
  except
    Bmp.Free;
    raise;
  end;
end;

{----------------------------------------------------------------------}
{ Méthode Draw }
{----------------------------------------------------------------------}
// La méthode Draw lance le processus de rendu.
// Si l'animation est activée, on réinitialise la progression et on active le timer unique.
// Sinon, on fixe la progression à 1 et on appelle DrawChart directement.
procedure TPieChart.Draw;
begin
  if Length(FSeries) = 0 then Exit; // Si aucun segment n'est défini, ne rien faire.
  if FAnimationEnabled then
  begin
    FAnimationProgress := 0;
    FTimer.Enabled := True; // Active le timer pour gérer l'animation
  end
  else
  begin
    FAnimationProgress := 1;
    FTimer.Enabled := True; // Active brièvement le timer pour le redessin
    DrawChart;
  end;
end;

end.

