import Law.Common

/-!
# Portaria 1445-A/95 (Regulamento de Uniformes da Armada), part 7: garments, headgear, swords and belts

## Articles formalized
Capítulo II, Secção I, Subsecção I: 12 (boné de bivaque), 21 (camisa azul 2 and 2-F), 23 (camisola de algodão), 25 (casacão),
30 (espada), 32 (fiador de espada 2), 37 (luvas brancas de pelica; the DB text of art. 37 also contains Art. 38 to 51, of which
38, 39, 40, 41, 44, 47, 48 are encoded and cited as "art. 37").
Subsecção II: 55 (boné de pala 1), 61 (boné de praça), 63, 65, 66 (calças azuis 1, 3, 4), 77 (colarinho de alcaxa), 80 (corpete),
81 (dólman azul), 82 (dólman branco 1), 90-A (jaqueta branca 2), 91 (jaquetão 1), 102 (sobrecasaca), 103 (sobretudo).
Subsecção III: 110, 112, 113 (calças 2-F, 3-F, 3-F-G), 117 (camisa 2-F-G).

## Modelling choices and readings
* Lengths are in millimetres (`Mm := Nat`): 0,035 m is `35`. A garment is a record of its measured features and
  `conforms*` says whether it meets the article. A single figure is an exact value; "de 0,140 m a 0,160 m" is a closed band;
  "cerca de" and "aproximada" give a nominal value with a tolerance the statute does not state, so `tol` is a parameter.
* Fabrics, colours and cut described only in words are `Bool` inputs; shapes in the figures are not modelled.
* "Destina-se a ser utilizado por ..." is read as the intended wearers (`intendedFor*`), not a prohibition on others.
  "Oficiais" includes officers-general unless the article says otherwise.
* Art. 25 n.º 5 "praças, excepto as da classe dos músicos e por praças no SEN": read as the union (praças who are not
  musicians) or (praças in SEN). Art. 103 n.º 4 "sargentos e praças da classe dos músicos": read as all sargentos plus musician
  praças; the other reading (musician sargentos and praças only) is `intendedFor103'` and `reading103_differ` gives a case.
* Art. 91 n.º 4: only non-QP are required to have the shoulder loops; for QP the text is silent (`none`).
* Art. 41 n.º 2 and art. 103 n.º 3 g) have a misprint each: the numbers as printed give an empty
  band (see Findings).
* Art. 49 (towel 0,120 by 0,060 m), 42, 43, 45, 46 and 50 (materials and colours only) are not encoded; 47 and 48 are encoded.

## Findings
* Art. 41 n.º 2 (printed in the DB inside art. 37) has a misprint: «de comprimento 0,070 m a 0,0142
  m». The second number is below the first; 0,142 m is probably meant, the upper limit that art. 185
  n.º 2 gives for the passadeiras of the sargentos («com 0,115 m a 0,142 m de comprimento»). Only
  the misprint is claimed: `passadeira41_length_band_empty` shows what the printed number would
  give, not an effect of the rule.
* Art. 103 n.º 3 g) has a misprint: «Abertura, com carcela atrás com a altura de 0,400 m a 0,0500
  m». The second number is below the first, and the other ranges of n.º 3 go from the smaller to the
  larger; 0,500 m is probably meant, but nothing in the DB confirms it. Only the misprint is
  claimed: `carcela103_band_empty` shows what the printed number would give, not an effect of the
  rule.

## Left out
Figures, shapes, buttons' appearance beyond pattern numbers; the articles referred to (20, 31, 35) are not in this batch; arts.
42, 43, 45, 46, 49, 50 and 51 of the embedded text.
-/

namespace Law.Acts.Portaria_1445_A_1995.P007

/-- Length in millimetres. -/
abbrev Mm := Nat

/-- `x` lies in the closed band `[lo, hi]`. -/
abbrev inBand (lo hi x : Nat) : Prop := lo ≤ x ∧ x ≤ hi

/-- `x` is within `tol` of `nominal`; used for "cerca de" and "aproximada" (the statute gives no tolerance). -/
abbrev near (tol nominal x : Nat) : Prop := nominal ≤ x + tol ∧ x ≤ nominal + tol

/-- Rank groups needed by the articles of this batch. -/
inductive Rank where
  | oficialGeneral | oficialSuperior | oficialOutro | aspirante | cadete
  | sargentoMor | sargentoChefe | sargentoAjudante | primeiroSargento | segundoSargento | outroSargento
  | praca
  deriving DecidableEq, Repr

/-- A person for whom the intended-wearer clauses are evaluated. -/
structure Wearer where
  rank : Rank
  qp : Bool := false
  musician : Bool := false
  sen : Bool := false
  female : Bool := false
  pregnant : Bool := false
  escolaNaval : Bool := false
  lastYear : Bool := false
  taifa : Bool := false

namespace Wearer
/-- Any officer, generals included. -/
def isOficial (w : Wearer) : Bool :=
  w.rank == .oficialGeneral || w.rank == .oficialSuperior || w.rank == .oficialOutro
/-- Any sargento rank. -/
def isSargento (w : Wearer) : Bool :=
  w.rank == .sargentoMor || w.rank == .sargentoChefe || w.rank == .sargentoAjudante ||
  w.rank == .primeiroSargento || w.rank == .segundoSargento || w.rank == .outroSargento
/-- Sargento-mor, sargento-chefe or sargento-ajudante. -/
def isSargentoSuperior (w : Wearer) : Bool :=
  w.rank == .sargentoMor || w.rank == .sargentoChefe || w.rank == .sargentoAjudante
/-- Praça. -/
def isPraca (w : Wearer) : Bool := w.rank == .praca
/-- Officers, aspirantes and cadets. -/
def isOfAspCad (w : Wearer) : Bool := w.isOficial || w.rank == .aspirante || w.rank == .cadete
/-- Officers, aspirantes, cadets and the three top sargento ranks. -/
def isOfAspCadSup (w : Wearer) : Bool := w.isOfAspCad || w.isSargentoSuperior
end Wearer

/-! ## Article 12: boné de bivaque -/

/-- Measured features of a boné de bivaque. -/
structure Bone12 where
  poliesterLaAzul : Bool
  sidePieces : Nat
  sideFront : Mm
  sideMiddle : Mm
  sideBack : Mm
  topWidth : Mm
  flaps : Nat
  flapFront : Mm
  flapMiddle : Mm
  flapBack : Mm
  anchorHeight : Mm
  anchorAngleDeg : Nat
  anchorGoldEmbroidered : Bool
  carneiraWidth : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 12 n.os 1 a 5 (vigor 1900-01-01). Boné de bivaque conforms: blue
polyester-wool; two side pieces 100/130/90 high (front/middle/back); top piece 95 wide; two flaps 50/80/65 high turned up;
gold anchor 25 high at 45 degrees; carneira lining 40 wide. -/
def conforms12 (b : Bone12) : Prop :=
  b.poliesterLaAzul = true ∧ b.sidePieces = 2 ∧ b.sideFront = 100 ∧ b.sideMiddle = 130 ∧ b.sideBack = 90 ∧
  b.topWidth = 95 ∧ b.flaps = 2 ∧ b.flapFront = 50 ∧ b.flapMiddle = 80 ∧ b.flapBack = 65 ∧
  b.anchorHeight = 25 ∧ b.anchorAngleDeg = 45 ∧ b.anchorGoldEmbroidered = true ∧ b.carneiraWidth = 40

instance (b : Bone12) : Decidable (conforms12 b) := by unfold conforms12; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 12 n.º 6 (vigor 1900-01-01). Intended wearers: officers, aspirantes, cadets,
sargentos-mores, sargentos-chefes and sargentos-ajudantes. -/
def intendedFor12 (w : Wearer) : Bool := w.isOfAspCadSup

/-! ## Article 21: camisa azul 2 and 2-F -/

/-- Measured features of a camisa azul 2 / 2-F. -/
structure Camisa21 where
  sleeveEndAboveElbow : Mm
  foldHeight : Mm
  openCollarNoTie : Bool
  buttonsRightToLeft : Bool
  backDarts : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Padrão 2 shirt: short sleeves ending about 25 mm
above the elbow with a 35 mm fold, collar worn open without tie. -/
def conforms21 (tol : Nat) (c : Camisa21) : Prop :=
  near tol 25 c.sleeveEndAboveElbow ∧ c.foldHeight = 35 ∧ c.openCollarNoTie = true

instance (tol : Nat) (c : Camisa21) : Decidable (conforms21 tol c) := by unfold conforms21; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Padrão 2-F shirt: as padrão 2 but buttoning right to
left and with two back darts. -/
def conforms21F (tol : Nat) (c : Camisa21) : Prop :=
  conforms21 tol c ∧ c.buttonsRightToLeft = true ∧ c.backDarts = 2

instance (tol : Nat) (c : Camisa21) : Decidable (conforms21F tol c) := by unfold conforms21F; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 21 n.º 3 (vigor 1900-01-01). Intended wearers: all military personnel. -/
def intendedFor21 (_ : Wearer) : Bool := true

/-! ## Article 23: camisola de algodão -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Camisola conforms: white cotton knit T-shirt, quarter
sleeves, round neck, both edged with more elastic cotton knit. -/
def conforms23 (whiteCottonKnit quarterSleeves roundNeck elasticEdging : Bool) : Prop :=
  whiteCottonKnit = true ∧ quarterSleeves = true ∧ roundNeck = true ∧ elasticEdging = true

instance (a b c d : Bool) : Decidable (conforms23 a b c d) := by unfold conforms23; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Intended wearers: all military personnel. -/
def intendedFor23 (_ : Wearer) : Bool := true

/-! ## Article 25: casacão -/

/-- Measured features of a casacão. -/
structure Casacao25 where
  doubleBlueWoolFlannel : Bool
  waterRepellent : Bool
  polyamidePercent : Nat
  buttonsTotal : Nat
  buttonsFastened : Nat
  collarBackHeight : Mm
  bandWidth : Mm
  rowGap : Mm
  lowestButtonToHem : Mm
  pocketHeight : Mm
  pocketWidth : Mm
  pocketSlit : Mm
  pocketSlantDeg : Nat
  sideOpeningHeight : Mm
  lengthAboveKnee : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 25 n.os 1 a 4 (vigor 1900-01-01). Casacão conforms: water-repellent blue wool
flannel with at most 5% polyamide; nine buttons of which five fasten; collar 70 behind; bands 120 to 140; gap between rows 110
to 170; lowest buttons at least 170 from the hem; pockets 150 by 250, slit 170 slanted 20 degrees; side openings 150; length
about 200 above the knees. -/
def conforms25 (tol : Nat) (c : Casacao25) : Prop :=
  c.doubleBlueWoolFlannel = true ∧ c.waterRepellent = true ∧ c.polyamidePercent ≤ 5 ∧
  c.buttonsTotal = 9 ∧ c.buttonsFastened = 5 ∧ c.collarBackHeight = 70 ∧ inBand 120 140 c.bandWidth ∧
  inBand 110 170 c.rowGap ∧ 170 ≤ c.lowestButtonToHem ∧ c.pocketHeight = 150 ∧ c.pocketWidth = 250 ∧
  c.pocketSlit = 170 ∧ c.pocketSlantDeg = 20 ∧ c.sideOpeningHeight = 150 ∧ near tol 200 c.lengthAboveKnee

instance (tol : Nat) (c : Casacao25) : Decidable (conforms25 tol c) := by unfold conforms25; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 25 n.º 5 (vigor 1900-01-01). Intended wearers: praças other than musicians, and
praças in serviço efectivo normal (read as a union). -/
def intendedFor25 (w : Wearer) : Bool := w.isPraca && (!w.musician || w.sen)

/-- Source: Portaria 1445-A/1995 [decreto] art. 25 n.º 5 (vigor 1900-01-01). Narrower reading: praças who are not musicians (SEN
adds nothing). -/
def intendedFor25' (w : Wearer) : Bool := w.isPraca && !w.musician

/-- The two readings of art. 25 n.º 5 differ exactly for musician praças in SEN. -/
theorem reading25_differ (w : Wearer) (h : w.rank = .praca) :
    intendedFor25 w ≠ intendedFor25' w ↔ w.musician = true ∧ w.sen = true := by
  simp [intendedFor25, intendedFor25', Wearer.isPraca, h]
  cases w.musician <;> cases w.sen <;> simp

/-! ## Article 30: espada -/

/-- Measured features of a espada. -/
structure Espada30 where
  bladeLength : Mm
  anchorHeight : Mm
  ellipseMajor : Mm
  ellipseMinor : Mm
  fittings : Nat
  topFitting : Mm
  midFitting : Mm
  lowFitting : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 30 n.os 1 a 4 (vigor 1900-01-01). Espada conforms: blade 750 to 800; anchor 30 in
an ellipse 40 by 30; three scabbard fittings 100/90/170 high. -/
def conforms30 (e : Espada30) : Prop :=
  inBand 750 800 e.bladeLength ∧ e.anchorHeight = 30 ∧ e.ellipseMajor = 40 ∧ e.ellipseMinor = 30 ∧
  e.fittings = 3 ∧ e.topFitting = 100 ∧ e.midFitting = 90 ∧ e.lowFitting = 170

instance (e : Espada30) : Decidable (conforms30 e) := by unfold conforms30; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 30 n.º 5 (vigor 1900-01-01). Intended wearers: officers of the quadros permanentes. -/
def intendedFor30 (w : Wearer) : Bool := w.isOficial && w.qp

/-! ## Article 32: fiador de espada 2 -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Fiador padrão 2 differs from the padrão 1 (art. 31,
not in this batch) in: cord 60% gold thread woven with 40% blue silk thread; mesh cover of blue silk on the running pine and the
top of the tassel; bright smooth canutilho fringe. This encodes those differences only. -/
def conforms32 (goldPct silkPct : Nat) (meshCover canutilhoFringe : Bool) : Prop :=
  goldPct = 60 ∧ silkPct = 40 ∧ meshCover = true ∧ canutilhoFringe = true

instance (g s : Nat) (a b : Bool) : Decidable (conforms32 g s a b) := by unfold conforms32; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Intended wearers: field officers (oficiais
superiores). -/
def intendedFor32 (w : Wearer) : Bool := w.rank == .oficialSuperior

/-! ## Article 37 (and Art. 38 to 48 of its text): gloves, socks, panamá, shoulder tubes, boards, belts -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 n.º 1 (vigor 1900-01-01). White pelica gloves padrão 2: white pelica, buttons
of padrão 3. -/
def conformsLuvasBrancas (whitePelica : Bool) (buttonPattern : Nat) : Prop :=
  whitePelica = true ∧ buttonPattern = 3

instance (a : Bool) (n : Nat) : Decidable (conformsLuvasBrancas a n) := by unfold conformsLuvasBrancas; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Intended wearers of the white gloves: officers,
aspirantes and cadets. -/
def intendedForLuvasBrancas (w : Wearer) : Bool := w.isOfAspCad

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 38.º n.os 1 e 2 of its text) (vigor 1900-01-01). Brown gloves padrão 2:
brown leather and brown buttons. -/
def conformsLuvasCastanhas (brownLeather brownButtons : Bool) : Prop :=
  brownLeather = true ∧ brownButtons = true

instance (a b : Bool) : Decidable (conformsLuvasCastanhas a b) := by unfold conformsLuvasCastanhas; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 38.º n.º 2 of its text) (vigor 1900-01-01). Intended wearers of the brown
gloves: officers, aspirantes, cadets and sargentos. -/
def intendedForLuvasCastanhas (w : Wearer) : Bool := w.isOfAspCad || w.isSargento

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 39.º of its text) (vigor 1900-01-01). Gym socks: white cotton, ribbed,
leg 300 high, cuff 70 high, reinforced heels; for all military personnel. -/
def conformsMeiasGinastica (whiteRibbedCotton reinforcedHeels : Bool) (leg cuff : Mm) : Prop :=
  whiteRibbedCotton = true ∧ reinforcedHeels = true ∧ leg = 300 ∧ cuff = 70

instance (a b : Bool) (c d : Mm) : Decidable (conformsMeiasGinastica a b c d) := by
  unfold conformsMeiasGinastica; infer_instance

/-- Measured features of a panamá. -/
structure Panama40 where
  whitePolyesterCotton : Bool
  gomos : Nat
  brimHeight : Mm
  perimeterDifference : Mm
  unstitchedBand : Mm
  stitchSpacing : Mm
  liningHeight : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 40.º n.os 1 a 5 of its text) (vigor 1900-01-01). Panamá conforms: white
polyester-cotton, six gores, brim 70 high with perimeters differing by 40, 10 unstitched band at the larger edge, stitching
2 apart, lining 25 high. -/
def conformsPanama40 (p : Panama40) : Prop :=
  p.whitePolyesterCotton = true ∧ p.gomos = 6 ∧ p.brimHeight = 70 ∧ p.perimeterDifference = 40 ∧
  p.unstitchedBand = 10 ∧ p.stitchSpacing = 2 ∧ p.liningHeight = 25

instance (p : Panama40) : Decidable (conformsPanama40 p) := by unfold conformsPanama40; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 40.º n.º 6 of its text) (vigor 1900-01-01). Intended wearers of the
panamá: praças other than musicians. -/
def intendedForPanama40 (w : Wearer) : Bool := w.isPraca && !w.musician

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 41.º n.º 2 of its text) (vigor 1900-01-01). Shoulder tube (passadeira)
dimensions: width 55 to 60 mm; length "0,070 m a 0,0142 m", i.e. 70 mm to 14,2 mm. The length is given in tenths of mm
(`lenTenths`) so that 14,2 mm is representable. -/
def passadeira41Dims (width : Mm) (lenTenths : Nat) : Prop :=
  inBand 55 60 width ∧ inBand 700 142 lenTenths

instance (w : Mm) (l : Nat) : Decidable (passadeira41Dims w l) := by unfold passadeira41Dims; infer_instance

/-- Why «0,070 m a 0,0142 m» (art. 41 n.º 2) is a misprint: with the printed number no passadeira
would conform. It is not claimed that none does; 0,142 m is probably meant. -/
theorem passadeira41_length_band_empty (w : Mm) (l : Nat) : ¬ passadeira41Dims w l := by
  simp only [passadeira41Dims, inBand]; omega

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 44.º n.os 1 a 4 of its text) (vigor 1900-01-01). Platinas: initial
rectangle 135 by 60, two cut triangles with equal sides 18, button of padrão 7 15 from the neck side. -/
def conformsPlatina44 (len wid cut buttonDist buttonPattern : Nat) : Prop :=
  len = 135 ∧ wid = 60 ∧ cut = 18 ∧ buttonDist = 15 ∧ buttonPattern = 7

instance (a b c d e : Nat) : Decidable (conformsPlatina44 a b c d e) := by unfold conformsPlatina44; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 44.º n.º 5 of its text) (vigor 1900-01-01). Intended wearers of the
platinas: officers, aspirantes, cadets and the three top sargento ranks. -/
def intendedForPlatina44 (w : Wearer) : Bool := w.isOfAspCadSup

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 47.º n.º 5 of its text) (vigor 1900-01-01). Talim n.º 1: belt at most
1000 long, 50 wide, edging 10; emblem 50 across with anchor 35; francaletes at most 600 long (posterior and lateral), 25 wide,
edging 5; fittings and buckles 18 by 35; swivel hooks 60 by 35. Lengths given as maxima are `≤`. -/
def conformsTalim47 (beltLen beltWid edging emblem anchor fLenP fLenL fWid fEdging fitH fitW bucH bucW gatoH gatoW : Mm) : Prop :=
  beltLen ≤ 1000 ∧ beltWid = 50 ∧ edging = 10 ∧ emblem = 50 ∧ anchor = 35 ∧ fLenP ≤ 600 ∧ fLenL ≤ 600 ∧
  fWid = 25 ∧ fEdging = 5 ∧ fitH = 18 ∧ fitW = 35 ∧ bucH = 18 ∧ bucW = 35 ∧ gatoH = 60 ∧ gatoW = 35

instance (a b c d e f g h i j k l m n o : Mm) : Decidable (conformsTalim47 a b c d e f g h i j k l m n o) := by
  unfold conformsTalim47; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 48.º n.os 2 e 3 of its text) (vigor 1900-01-01). Talim n.º 2: belt at
most 1000 long and 45 wide; emblem 50 with anchor 35; francaletes 75 (posterior) and 40 (lateral) long, diameter 5; fittings 30
by 25; hooks 58 by 20. -/
def conformsTalim48 (beltLen beltWid emblem anchor fPost fLat fDiam fitH fitW gatoH gatoW : Mm) : Prop :=
  beltLen ≤ 1000 ∧ beltWid = 45 ∧ emblem = 50 ∧ anchor = 35 ∧ fPost = 75 ∧ fLat = 40 ∧ fDiam = 5 ∧
  fitH = 30 ∧ fitW = 25 ∧ gatoH = 58 ∧ gatoW = 20

instance (a b c d e f g h i j k : Mm) : Decidable (conformsTalim48 a b c d e f g h i j k) := by
  unfold conformsTalim48; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 37 (Art. 47.º n.º 6 and Art. 48.º n.º 3 of its text) (vigor 1900-01-01). Intended
wearers of both talins: officers of the quadros permanentes. -/
def intendedForTalim (w : Wearer) : Bool := w.isOficial && w.qp

/-! ## Article 55: boné de pala 1 -/

/-- Measured features of a boné de pala. -/
structure Bone55 where
  copaExcess : Mm
  copaExcessFront : Mm
  quartosHeight : Mm
  quartos : Nat
  cintaHeight : Mm
  vivoFromEdge : Mm
  emblemSide : Mm
  anchorHeight : Mm
  ellipseHeight : Mm
  ellipseWidth : Mm
  sphereDiameter : Mm
  galaoWidth : Mm
  cordDiameter : Mm
  buttonPattern : Nat
  peakAngleDeg : Nat
  peakProjection : Mm
  peakEdging : Mm
  leafWidth : Mm
  outerLeaves : Nat
  innerLeaves : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 55 n.os 2 a 7 (vigor 1900-01-01). Boné de pala conforms: crown radius 35 more
than the band (50 to 55 at the front); four quartos 50 high; band 40 high with a blue vivo 8 from the lower edge; emblem 70 by
70, anchor 30, ellipse 35 by 25, armillary sphere 20, braid 30 wide; cords 40 in diameter; two buttons padrão 7; peak
inclined 30 degrees and projecting at most 65, edging 5; oak leaves 16 wide, ten outer and six inner. -/
def conforms55 (b : Bone55) : Prop :=
  b.copaExcess = 35 ∧ inBand 50 55 b.copaExcessFront ∧ b.quartosHeight = 50 ∧ b.quartos = 4 ∧
  b.cintaHeight = 40 ∧ b.vivoFromEdge = 8 ∧ b.emblemSide = 70 ∧ b.anchorHeight = 30 ∧ b.ellipseHeight = 35 ∧
  b.ellipseWidth = 25 ∧ b.sphereDiameter = 20 ∧ b.galaoWidth = 30 ∧ b.cordDiameter = 40 ∧ b.buttonPattern = 7 ∧
  b.peakAngleDeg = 30 ∧ b.peakProjection ≤ 65 ∧ b.peakEdging = 5 ∧ b.leafWidth = 16 ∧ b.outerLeaves = 10 ∧
  b.innerLeaves = 6

instance (b : Bone55) : Decidable (conforms55 b) := by unfold conforms55; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 55 n.º 8 (vigor 1900-01-01). Intended wearers: general officers. -/
def intendedFor55 (w : Wearer) : Bool := w.rank == .oficialGeneral

/-! ## Article 61: boné de praça -/

/-- Measured features of a boné de praça. -/
structure Bone61 where
  whitePlastic : Bool
  carneiraHeight : Mm
  copaExcess : Mm
  quartosHeight : Mm
  ventilatorOffset : Mm
  cintaHeight : Mm
  cintaUpper : Mm
  cintaLower : Mm
  vivoFromBase : Mm
  francaleteWidth : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 61 n.os 1 a 5 (vigor 1900-01-01). Boné de praça conforms: white plastic, carneira
40 high, crown radius 30 more than the band, quartos 45 high with ventilators 25 from both seams, band 40 high made of a 25
plastic part and a 15 wool part with vivo 10 from the base, francalete 20 wide. -/
def conforms61 (b : Bone61) : Prop :=
  b.whitePlastic = true ∧ b.carneiraHeight = 40 ∧ b.copaExcess = 30 ∧ b.quartosHeight = 45 ∧ b.ventilatorOffset = 25 ∧
  b.cintaHeight = 40 ∧ b.cintaUpper = 25 ∧ b.cintaLower = 15 ∧ b.vivoFromBase = 10 ∧ b.francaleteWidth = 20

instance (b : Bone61) : Decidable (conforms61 b) := by unfold conforms61; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 61 n.º 6 (vigor 1900-01-01). Intended wearers: praças other than musicians. -/
def intendedFor61 (w : Wearer) : Bool := w.isPraca && !w.musician

/-! ## Articles 63, 65, 66: calças azuis 1, 3, 4 -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 63 n.º 1 (vigor 1900-01-01). Calças padrão 1: blue wool elasticotine, waistband at
least 50 high without belt loops, leg hem 230 to 280 wide. -/
def conforms63 (blueWool : Bool) (loops waistband hem : Nat) : Prop :=
  blueWool = true ∧ loops = 0 ∧ 50 ≤ waistband ∧ inBand 230 280 hem

instance (a : Bool) (b c d : Nat) : Decidable (conforms63 a b c d) := by unfold conforms63; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 63 n.º 2 (vigor 1900-01-01). Intended wearers: QP officers, aspirantes who are
Escola Naval students, and cadets in the last year of its licenciatura courses. -/
def intendedFor63 (w : Wearer) : Bool :=
  (w.isOficial && w.qp) || (w.rank == .aspirante && w.escolaNaval) ||
  (w.rank == .cadete && w.escolaNaval && w.lastYear)

/-- Source: Portaria 1445-A/1995 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Calças padrão 3: front pocket slanted 30 degrees; back
pocket opening 150 with flap 60 in the middle and 50 at the ends, button of padrão 4; waistband 40 with seven belt loops; hem 230
to 280. -/
def conforms65 (slantDeg backOpening flapMid flapEnd buttonPattern loops waistband hem : Nat) : Prop :=
  slantDeg = 30 ∧ backOpening = 150 ∧ flapMid = 60 ∧ flapEnd = 50 ∧ buttonPattern = 4 ∧ loops = 7 ∧
  waistband = 40 ∧ inBand 230 280 hem

instance (a b c d e f g h : Nat) : Decidable (conforms65 a b c d e f g h) := by unfold conforms65; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Intended wearers: all male military personnel. -/
def intendedFor65 (w : Wearer) : Bool := !w.female

/-- Source: Portaria 1445-A/1995 [decreto] art. 66 n.º 1 (vigor 1900-01-01). Calças padrão 4: blue twilled wool flannel with at
most 5% polyamide; four buttonholes and three buttons of padrão 4; right pocket 150 by 190; waistband 60 with seven loops;
bell-bottom legs with inner hem 35 and hem width 300 to 320. -/
def conforms66 (polyamidePercent buttonholes buttons pocketW pocketL loops waistband innerHem hem : Nat) : Prop :=
  polyamidePercent ≤ 5 ∧ buttonholes = 4 ∧ buttons = 3 ∧ pocketW = 150 ∧ pocketL = 190 ∧ loops = 7 ∧
  waistband = 60 ∧ innerHem = 35 ∧ inBand 300 320 hem

instance (a b c d e f g h i : Nat) : Decidable (conforms66 a b c d e f g h i) := by unfold conforms66; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 66 n.º 2 (vigor 1900-01-01). Intended wearers: praças other than musicians. -/
def intendedFor66 (w : Wearer) : Bool := w.isPraca && !w.musician

/-! ## Article 77: colarinho de alcaxa -/

/-- Measured dimensions of a colarinho de alcaxa. -/
structure Alcaxa77 where
  cabecaoWidth : Mm
  cabecaoHeight : Mm
  bandTopWidth : Mm
  bandLength : Mm
  decoteWidth : Mm
  decoteHeight : Mm
  ribbonWidth : Mm
  ribbonGap : Mm
  ribbonToEdge : Mm
  stripWidth : Mm
  stripHeight : Mm
  tapeWidth : Mm
  tapeLength : Mm
  blackButtonPattern : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 77 n.os 4 e 5 (vigor 1900-01-01). Colarinho de alcaxa conforms: cabeção 360 by 230;
bands 40 wide at the top edge and 450 long; neckline 140 by 350; trimming ribbons 5 wide, 3 apart, 15 from the nearest edge;
fixing strip 140 by 450 and tapes 30 by 450; fixed with two buttons of padrão 4. -/
def conforms77 (a : Alcaxa77) : Prop :=
  a.cabecaoWidth = 360 ∧ a.cabecaoHeight = 230 ∧ a.bandTopWidth = 40 ∧ a.bandLength = 450 ∧
  a.decoteWidth = 140 ∧ a.decoteHeight = 350 ∧ a.ribbonWidth = 5 ∧ a.ribbonGap = 3 ∧ a.ribbonToEdge = 15 ∧
  a.stripWidth = 140 ∧ a.stripHeight = 450 ∧ a.tapeWidth = 30 ∧ a.tapeLength = 450 ∧ a.blackButtonPattern = 4

instance (a : Alcaxa77) : Decidable (conforms77 a) := by unfold conforms77; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 77 n.º 6 (vigor 1900-01-01). Intended wearers: praças other than musicians. -/
def intendedFor77 (w : Wearer) : Bool := w.isPraca && !w.musician

/-! ## Article 80: corpete -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 80 n.os 1 e 2 (vigor 1900-01-01). Corpete conforms: white polyester-cotton twill;
black button of padrão 5 at the left shoulder over a 13 blue edging; short sleeves covering the arm up to 25 above the elbow;
two white buttons of padrão 4 on the pocket flaps. -/
def conforms80 (tol : Nat) (whiteTwill : Bool) (shoulderPattern edging sleeveAboveElbow flapButtonPattern : Nat)
    (flapButtonsWhite : Bool) : Prop :=
  whiteTwill = true ∧ shoulderPattern = 5 ∧ edging = 13 ∧ near tol 25 sleeveAboveElbow ∧
  flapButtonPattern = 4 ∧ flapButtonsWhite = true

instance (t : Nat) (a : Bool) (b c d e : Nat) (f : Bool) : Decidable (conforms80 t a b c d e f) := by
  unfold conforms80; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 80 n.º 3 (vigor 1900-01-01). Intended wearers: praças other than musicians. -/
def intendedFor80 (w : Wearer) : Bool := w.isPraca && !w.musician

/-! ## Article 81: dólman azul -/

/-- Measured features of a dólman azul. -/
structure Dolman81 where
  metalButtons : Nat
  frontMetal : Nat
  cuffMetal : Nat
  backMetal : Nat
  massButtons : Nat
  fastenedButtons : Nat
  bandWidth : Mm
  rowGapLow : Mm
  lowestToHem : Mm
  consecutiveGap : Mm
  cuffHeight : Mm
  sutacheLength : Mm
  sutacheGap : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 81 n.os 2 e 3 (vigor 1900-01-01). Dólman azul conforms: 18 metal buttons of padrão 6
(10 in front, 6 on the cuffs, 2 on the back) and 2 or 3 black mass buttons of padrão 4; four lower right front buttons fastened;
bands 100 to 120; gap between the lowest buttons 120 to 140, these 180 to 200 from the hem, consecutive gap 90 to 100; cuffs
75; sutache loops 40 long, 45 apart. -/
def conforms81 (d : Dolman81) : Prop :=
  d.metalButtons = 18 ∧ d.frontMetal = 10 ∧ d.cuffMetal = 6 ∧ d.backMetal = 2 ∧ inBand 2 3 d.massButtons ∧
  d.fastenedButtons = 4 ∧ inBand 100 120 d.bandWidth ∧ inBand 120 140 d.rowGapLow ∧ inBand 180 200 d.lowestToHem ∧
  inBand 90 100 d.consecutiveGap ∧ d.cuffHeight = 75 ∧ d.sutacheLength = 40 ∧ d.sutacheGap = 45

instance (d : Dolman81) : Decidable (conforms81 d) := by unfold conforms81; infer_instance

/-- In art. 81 n.º 2 the 18 metal buttons are exactly the ten frontal, six cuff and two back buttons. -/
theorem dolman81_buttons_add_up (d : Dolman81) (h : conforms81 d) :
    d.frontMetal + d.cuffMetal + d.backMetal = d.metalButtons := by
  obtain ⟨h1, h2, h3, h4, _⟩ := h; omega

/-- Source: Portaria 1445-A/1995 [decreto] art. 81 n.º 4 (vigor 1900-01-01). Intended wearers: aspirantes who are Escola Naval
students and cadets of its licenciatura courses. -/
def intendedFor81 (w : Wearer) : Bool := (w.rank == .aspirante || w.rank == .cadete) && w.escolaNaval

/-! ## Article 82: dólman branco 1 -/

/-- Measured features of a dólman branco 1. -/
structure Dolman82 where
  whitePolyesterCotton : Bool
  pockets : Nat
  flaps : Nat
  collarHeight : Mm
  metalButtons : Nat
  buttonPattern : Nat
  topButtonToCollar : Mm
  lowestButtonToHem : Mm
  cuffHeight : Mm
  chestFlap : Mm
  sideFlap : Mm
  chestPocketHeight : Mm
  chestPocketWidth : Mm
  sidePocketHeight : Mm
  sidePocketWidth : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 82 n.os 1 a 3 (vigor 1900-01-01). Dólman branco conforms: white polyester-cotton;
four flaps over four pockets; collar 30 to 60; six detachable metal buttons of padrão 6, the top one 25 from the collar and the
lowest about 240 from the hem; cuffs 75; flaps 45 (chest) and 60 (sides); pockets 140 by 120 (chest) and 200 by 160 (sides). -/
def conforms82 (tol : Nat) (d : Dolman82) : Prop :=
  d.whitePolyesterCotton = true ∧ d.pockets = 4 ∧ d.flaps = 4 ∧ inBand 30 60 d.collarHeight ∧ d.metalButtons = 6 ∧
  d.buttonPattern = 6 ∧ d.topButtonToCollar = 25 ∧ near tol 240 d.lowestButtonToHem ∧ d.cuffHeight = 75 ∧
  d.chestFlap = 45 ∧ d.sideFlap = 60 ∧ d.chestPocketHeight = 140 ∧ d.chestPocketWidth = 120 ∧
  d.sidePocketHeight = 200 ∧ d.sidePocketWidth = 160

instance (tol : Nat) (d : Dolman82) : Decidable (conforms82 tol d) := by unfold conforms82; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 82 n.º 4 (vigor 1900-01-01). Intended wearers: officers, aspirantes, cadets and
the three top sargento ranks. -/
def intendedFor82 (w : Wearer) : Bool := w.isOfAspCadSup

/-! ## Article 90-A: jaqueta branca 2 -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 90-A n.os 2 e 4 (vigor 2004-11-30). Jaqueta branca padrão 2: eight detachable metal
buttons (padrão 7 for the sargento-ajudante, padrão 9 for the others), plus two on each sleeve; collar 30 to 60; top button 30
from the collar; cuffs 75. `buttonPattern` is the pattern of the buttons actually fitted. -/
def conforms90A (isSargentoAjudante : Bool) (frontButtons sleeveButtons buttonPattern collar topToCollar cuff : Nat) : Prop :=
  frontButtons = 8 ∧ sleeveButtons = 2 ∧ buttonPattern = (if isSargentoAjudante then 7 else 9) ∧
  inBand 30 60 collar ∧ topToCollar = 30 ∧ cuff = 75

instance (b : Bool) (a c d e f g : Nat) : Decidable (conforms90A b a c d e f g) := by unfold conforms90A; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 90-A n.º 5 (vigor 2004-11-30). Intended wearers: the sargento-ajudante,
primeiro-sargento and segundo-sargento of the classe da taifa. -/
def intendedFor90A (w : Wearer) : Bool :=
  w.taifa && (w.rank == .sargentoAjudante || w.rank == .primeiroSargento || w.rank == .segundoSargento)

/-! ## Article 91: jaquetão 1 -/

/-- Measured features of a jaquetão 1. -/
structure Jaquetao91 where
  buttons : Nat
  fastened : Nat
  bandWidth : Mm
  rowGapLow : Mm
  lowestToHem : Mm
  consecutiveGap : Mm
  flapHeight : Mm
  pocketWidth : Mm
  backOpening : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 91 n.os 2 e 3 (vigor 1900-01-01). Jaquetão conforms: eight metal buttons of padrão
6 in two rows of four, the three lower right ones fastened; bands 100 to 120; gap between the lowest buttons 120 to 140, these
about 240 from the hem; consecutive gap 75 to 95; flaps 50; pockets 130 to 150; back openings 200. -/
def conforms91 (tol : Nat) (j : Jaquetao91) : Prop :=
  j.buttons = 8 ∧ j.fastened = 3 ∧ inBand 100 120 j.bandWidth ∧ inBand 120 140 j.rowGapLow ∧
  near tol 240 j.lowestToHem ∧ inBand 75 95 j.consecutiveGap ∧ j.flapHeight = 50 ∧ inBand 130 150 j.pocketWidth ∧
  j.backOpening = 200

instance (tol : Nat) (j : Jaquetao91) : Decidable (conforms91 tol j) := by unfold conforms91; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 91 n.º 4 (vigor 1900-01-01). Number of small fixed shoulder loops per shoulder
required for those not in the quadros permanentes: two; the text says nothing for QP (`none`). -/
def shoulderLoops91 (qp : Bool) : Option Nat := if qp then none else some 2

/-- Source: Portaria 1445-A/1995 [decreto] art. 91 n.º 5 (vigor 1900-01-01). Intended wearers: all officers and cadets in SEN. -/
def intendedFor91 (w : Wearer) : Bool := w.isOficial || (w.rank == .cadete && w.sen)

/-! ## Article 102: sobrecasaca -/

/-- Measured features of a sobrecasaca. -/
structure Sobrecasaca102 where
  metal6 : Nat
  metal7 : Nat
  frontMetal6 : Nat
  backMetal6 : Nat
  sleeveMetal7 : Nat
  fastened : Nat
  shoulderLoopLength : Mm
  shoulderLoopWidth : Mm
  bandWidth : Mm
  flapBelowKnee : Mm
  rowGapLow : Mm
  consecutiveGap : Mm
  stripButtonToEnd : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 102 n.os 3 e 4 (vigor 1900-01-01). Sobrecasaca conforms: 14 buttons of padrão 6 (10
in front, 4 on the back) and 4 of padrão 7 (on the sleeves), four fastened; bands 100 to 120; flaps 30 to 50 below the knee level;
gap between lowest buttons 120 to 140; consecutive gap 50 to 60; strap buttons 40 from the strap end; shoulder loops 85 by 28. -/
def conforms102 (s : Sobrecasaca102) : Prop :=
  s.metal6 = 14 ∧ s.metal7 = 4 ∧ s.frontMetal6 = 10 ∧ s.backMetal6 = 4 ∧ s.sleeveMetal7 = 4 ∧ s.fastened = 4 ∧
  s.shoulderLoopLength = 85 ∧ s.shoulderLoopWidth = 28 ∧ inBand 100 120 s.bandWidth ∧ inBand 30 50 s.flapBelowKnee ∧
  inBand 120 140 s.rowGapLow ∧ inBand 50 60 s.consecutiveGap ∧ s.stripButtonToEnd = 40

instance (s : Sobrecasaca102) : Decidable (conforms102 s) := by unfold conforms102; infer_instance

/-- In art. 102 n.º 3 the 18 buttons are 14 of padrão 6 plus 4 of padrão 7, and the 14 split into 10 frontal and 4 on the back. -/
theorem sobrecasaca102_buttons (s : Sobrecasaca102) (h : conforms102 s) :
    s.metal6 + s.metal7 = 18 ∧ s.frontMetal6 + s.backMetal6 = s.metal6 := by
  obtain ⟨h1, h2, h3, h4, _⟩ := h; omega

/-- Source: Portaria 1445-A/1995 [decreto] art. 102 n.º 5 (vigor 1900-01-01). Intended wearers: officers of the quadros
permanentes. -/
def intendedFor102 (w : Wearer) : Bool := w.isOficial && w.qp

/-! ## Article 103: sobretudo -/

/-- Measured features of a sobretudo. -/
structure Sobretudo103 where
  massButtons : Nat
  pattern1 : Nat
  pattern4 : Nat
  fastened : Nat
  bandWidth : Mm
  platinaWidth : Mm
  rowGap : Mm
  consecutiveGap : Mm
  swordOpening : Mm
  flapHeight : Mm
  pocketHeight : Mm
  pocketWidth : Mm
  carcelaHeightTenths : Nat
  belowKnee : Mm

/-- Source: Portaria 1445-A/1995 [decreto] art. 103 n.os 2 e 3 (vigor 1900-01-01). Sobretudo conforms: 15 black buttons (10 of
padrão 1, 5 of padrão 4), four fastened; bands 120 to 140; platinas 40; gap between rows 150 to 170; consecutive gap 130 to 150;
sword opening 70; flaps 60; pockets 200 by 160; back opening "0,400 m a 0,0500 m" (`carcelaHeightTenths` is in tenths
of mm: the band as printed is 4000 to 500, empty); length 40 to 60 below
the knees. -/
def conforms103 (s : Sobretudo103) : Prop :=
  s.massButtons = 15 ∧ s.pattern1 = 10 ∧ s.pattern4 = 5 ∧ s.fastened = 4 ∧ inBand 120 140 s.bandWidth ∧
  s.platinaWidth = 40 ∧ inBand 150 170 s.rowGap ∧ inBand 130 150 s.consecutiveGap ∧ s.swordOpening = 70 ∧
  s.flapHeight = 60 ∧ s.pocketHeight = 200 ∧ s.pocketWidth = 160 ∧ inBand 4000 500 s.carcelaHeightTenths ∧
  inBand 40 60 s.belowKnee

instance (s : Sobretudo103) : Decidable (conforms103 s) := by unfold conforms103; infer_instance

/-- Art. 103 n.º 3 g) has a misprint: in «0,400 m a 0,0500 m» the second number is below the
first; 0,500 m is probably meant. The theorem takes the band as printed. -/
theorem carcela103_band_empty (s : Sobretudo103) : ¬ conforms103 s := by
  simp only [conforms103, inBand]; omega

/-- The two kinds of buttons in art. 103 n.º 2: 10 of padrão 1 plus 5 of padrão 4 make the 15. -/
theorem sobretudo103_buttons (s : Sobretudo103) (h : s.pattern1 = 10 ∧ s.pattern4 = 5) :
    s.pattern1 + s.pattern4 = 15 := by omega

/-- Source: Portaria 1445-A/1995 [decreto] art. 103 n.º 4 (vigor 1900-01-01). Intended wearers: QP officers, aspirantes of the
Escola Naval, cadets of its licenciatura courses, and sargentos and praças of the classe dos músicos (read as all sargentos plus
musician praças). -/
def intendedFor103 (w : Wearer) : Bool :=
  (w.isOficial && w.qp) || (w.rank == .aspirante && w.escolaNaval) || (w.rank == .cadete && w.escolaNaval) ||
  w.isSargento || (w.isPraca && w.musician)

/-- Source: Portaria 1445-A/1995 [decreto] art. 103 n.º 4 (vigor 1900-01-01). Alternative reading: the musicians' class qualifies
both sargentos and praças (only musician sargentos and praças). -/
def intendedFor103' (w : Wearer) : Bool :=
  (w.isOficial && w.qp) || (w.rank == .aspirante && w.escolaNaval) || (w.rank == .cadete && w.escolaNaval) ||
  ((w.isSargento || w.isPraca) && w.musician)

/-- The readings of art. 103 n.º 4 differ for a sargento who is not a musician. -/
theorem reading103_differ :
    ∃ w : Wearer, intendedFor103 w = true ∧ intendedFor103' w = false :=
  ⟨{ rank := .primeiroSargento }, by decide, by decide⟩

/-! ## Articles 110, 112, 113: calças femininas -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 110 n.os 2 a 6 (vigor 1900-01-01). Calças 2-F: fly zip 180; front pleat 40 deep;
two slanted pockets 160 long with 5 piping and depth 270; two back darts of 75; back pocket 95 long with depth 15; waistband
35 high with five loops 13 by 60; padrão 4 button; hem width 230 to 280. -/
def conforms110 (zip pleat pocketLen piping pocketDepth darts dartLen backPocket backDepth waist loops loopW loopL pattern hem : Nat) :
    Prop :=
  zip = 180 ∧ pleat = 40 ∧ pocketLen = 160 ∧ piping = 5 ∧ pocketDepth = 270 ∧ darts = 2 ∧ dartLen = 75 ∧
  backPocket = 95 ∧ backDepth = 15 ∧ waist = 35 ∧ loops = 5 ∧ loopW = 13 ∧ loopL = 60 ∧ pattern = 4 ∧ inBand 230 280 hem

instance (a b c d e f g h i j k l m n o : Nat) : Decidable (conforms110 a b c d e f g h i j k l m n o) := by
  unfold conforms110; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 110 n.º 7 (vigor 1900-01-01). Intended wearers: all female military personnel. -/
def intendedFor110 (w : Wearer) : Bool := w.female

/-- Source: Portaria 1445-A/1995 [decreto] art. 112 n.os 1 a 3 (vigor 1900-01-01). Calças 3-F: seven loops; two back darts and two
pleats each side in front; zip under a 20 wide fly; slant of the pocket about 30 degrees; waistband 40 with a padrão 4 button;
hem width 230 to 280. -/
def conforms112 (tol : Nat) (loops darts pleatsEachSide carcela slantDeg waist pattern hem : Nat) : Prop :=
  loops = 7 ∧ darts = 2 ∧ pleatsEachSide = 2 ∧ carcela = 20 ∧ near tol 30 slantDeg ∧ waist = 40 ∧ pattern = 4 ∧
  inBand 230 280 hem

instance (t a b c d e f g h : Nat) : Decidable (conforms112 t a b c d e f g h) := by unfold conforms112; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 112 n.º 4 (vigor 1900-01-01). Intended wearers: all female military personnel. -/
def intendedFor112 (w : Wearer) : Bool := w.female

/-- Source: Portaria 1445-A/1995 [decreto] art. 113 n.os 1 a 3 (vigor 1900-01-01). Calças 3-F-G (maternity): four back darts (two
each side), eight front pleats (four each side), padrão 4 white button, waistband 40 high, hem width 230 to 280. -/
def conforms113 (backDarts frontPleats pattern waist hem : Nat) : Prop :=
  backDarts = 4 ∧ frontPleats = 8 ∧ pattern = 4 ∧ waist = 40 ∧ inBand 230 280 hem

instance (a b c d e : Nat) : Decidable (conforms113 a b c d e) := by unfold conforms113; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 113 n.º 4 (vigor 1900-01-01). Intended use: during pregnancy. -/
def intendedFor113 (w : Wearer) : Bool := w.pregnant

/-! ## Article 117: camisa azul 2-F-G -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 117 n.os 1 a 5 (vigor 1900-01-01). Camisa 2-F-G conforms: blue polyester poplin;
sleeves ending about 25 above the elbow with a 35 fold; a pleat each side at the front and back, 120 deep; eight buttons of padrão
5 (two on the shoulders, six in front); collar 35 behind and 65 at the points; platinas 40; carcela 30. -/
def conforms117 (tol : Nat) (poplin : Bool) (sleeveAbove fold pleatDepth shoulderButtons frontButtons pattern collarBack collarPoint
    platina carcela : Nat) : Prop :=
  poplin = true ∧ near tol 25 sleeveAbove ∧ fold = 35 ∧ pleatDepth = 120 ∧ shoulderButtons = 2 ∧ frontButtons = 6 ∧
  pattern = 5 ∧ collarBack = 35 ∧ collarPoint = 65 ∧ platina = 40 ∧ carcela = 30

instance (t : Nat) (p : Bool) (a b c d e f g h i j : Nat) : Decidable (conforms117 t p a b c d e f g h i j) := by
  unfold conforms117; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 117 n.º 6 (vigor 1900-01-01). Intended use: during pregnancy. -/
def intendedFor117 (w : Wearer) : Bool := w.pregnant

end Law.Acts.Portaria_1445_A_1995.P007
