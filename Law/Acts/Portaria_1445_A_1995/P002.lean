import Law.Common

/-!
# Portaria 1445-A/95 (Regulamento de Uniformes da Armada), part 2: shirt, jackets, skirts, insignia, field items

## Articles formalized
Capítulo II, Secção I (uniforms, female and general): 120 (white shirt 2-F-G), 126 (blue jacket 1-F), 134 (white jacket
1-F), 157 (blue skirt 2-F), 159 (blue skirt 3-F).
Capítulo II, Secção II (insignia): 174 (medical and pharmacy classes), 180 and 181 (cadets), 184 and 185 (sergeants),
188 (ratings), 196 (war-zone badge).
Capítulo IV: 209 (camouflage cap), 218 (exercise trousers), 220 (zuarte trousers), 225 (canotões), 226 (capote de abafo),
272 (gold-and-blue cords).
Capítulo V and VI: 282 (miniatures bar), 284 (sashes), 300 (revision of the Regulamento).

## Modelling choices and readings
* All lengths are in millimetres (`Mm := Nat`): 0,035 m is `35`. A garment is a record of measured features and the
  `conforms*` predicate says whether it meets the article. Dimension written as a single figure is an exact value; a range
  "de 0,140 m a 0,160 m" is a closed band; "cerca de" and "aproximada" give a nominal value with a tolerance that the
  statute does not state, so `tol` is a parameter.
* Colours, fabrics and cut that are only described in words are `Bool` inputs ("is of white cotton-polyester poplin").
  Shapes in figures are not modelled.
* "Destina-se a ser utilizado por ..." is read as the intended wearers (`intendedFor*`), not a prohibition on others.
  "Oficiais" includes officers-general, except where 174 n.º 4 separates them.
* Insignia are tables from rank to the number and orientation of galões / divisas. Where a paragraph says "análogo" to
  another paragraph, the table is written out again and compared with theorems.
* 188 n.º 1 d): the single divisa of the segundo-marinheiro is read as vertex up, like the first-marinheiro's.
* 184 n.º 3 a): for subsargento and segundo-subsargento the text says only "na extremidade superior das divisas", with no
  distance; encoded as `unspecified`.
* 196: "por cada seis meses" is read as each completed period of six months.
* 300: "de três em três anos" is counted from the date of the last revision.
* Arts. 120, 126, 134, 157, 159, 209, 218, 220, 225, 226: the shapes and cut in the text (collar type, pleats, "levemente
  cintado") are not modelled; only numbers, counts, materials and wearers are.

## Findings
* `casaco_azul_estrelas_conflito`: depends on the reading. Art. 181 n.º 1 lists the badges to use
  «no dólman azul, casaco azul e na jaqueta azul e jaqueta azul do padrão F»: anchors (a)) and the
  stars of the year of study (b)); art. 180 n.º 1 also gives stars to the casaco azul. Art. 181
  n.º 2 says that the badges «a usar no jaquetão e casaco azul resumem-se aos descritos na alínea a)
  do número anterior», without stars. No provision says which number prevails.
  - «casaco azul» is the same garment in the two numbers (art. 181 n.º 5 also puts the stars «nas
    mangas dos casacos azuis e jaqueta azul» of female cadets, and art. 126 n.º 4 gives the casaco
    azul to «cadetes do sexo feminino»): n.º 1 gives it stars and n.º 2 withholds them;
  - the casaco azul of n.º 2 is a different one, worn like the jaquetão, or n.º 2 is the special
    rule. No defect.

## Left out
Figures, shapes and colours of buttons and fabrics other than as flags; the width of the miniatures (Regulamento da
Medalha Militar); the 187 and 183 divisa definitions, which belong to other articles.
-/

namespace Law.Acts.Portaria_1445_A_1995.P002

/-- Length in millimetres. -/
abbrev Mm := Nat

/-- `x` lies in the closed band `[lo, hi]`. -/
abbrev inBand (lo hi x : Nat) : Prop := lo ≤ x ∧ x ≤ hi

/-- `x` is within `tol` of `nominal`; used for "cerca de" and "aproximada" (the statute gives no tolerance). -/
abbrev near (tol nominal x : Nat) : Prop := nominal ≤ x + tol ∧ x ≤ nominal + tol

/-- Ranks and categories of military personnel named in the articles of this batch. -/
inductive Posto where
  | oficialGeneral | oficial | aspirante | cadete
  | sargentoMor | sargentoChefe | sargentoAjudante | primeiroSargento | segundoSargento
  | subsargento | segundoSubsargento
  | cabo | primeiroMarinheiro | segundoMarinheiro
  | primeiroGrumete | segundoGrumete | segundoGrumeteRecruta | segundoGrumeteAluno | segundoGrumeteInstruendo
  deriving DecidableEq, Repr

namespace Posto
/-- Oficial (generals included). -/
def isOficial : Posto → Bool
  | oficialGeneral | oficial => true
  | _ => false
/-- Sargento ranks, from sargento-mor to segundo-subsargento. -/
def isSargento : Posto → Bool
  | sargentoMor | sargentoChefe | sargentoAjudante | primeiroSargento | segundoSargento
  | subsargento | segundoSubsargento => true
  | _ => false
/-- Praça ranks, from cabo to the grumete variants. -/
def isPraca : Posto → Bool
  | cabo | primeiroMarinheiro | segundoMarinheiro | primeiroGrumete | segundoGrumete
  | segundoGrumeteRecruta | segundoGrumeteAluno | segundoGrumeteInstruendo => true
  | _ => false
end Posto

/-! ## Article 120: camisa branca 2-F-G -/

/-- Measured features of a camisa branca 2-F-G. -/
structure Camisa120 where
  popelinaBranca : Bool
  sleeveEndAboveElbow : Nat
  sleeveFoldHeight : Nat
  frontPleats : Nat
  backPleats : Nat
  pleatDepth : Nat
  shoulderButtons : Nat
  frontButtons : Nat
  collarBackHeight : Nat
  collarPointHeight : Nat
  platinaWidth : Nat
  carcelaWidth : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 120 n.os 1 a 5 (vigor 1900-01-01). Shirt conforms: material, sleeve end
about 25 mm above the elbow, 35 mm fold, one pleat each side front and back of 120 mm, 2 + 6 buttons, collar 35/65, platinas
40, carcela 30. -/
def conforms120 (tol : Nat) (c : Camisa120) : Prop :=
  c.popelinaBranca = true ∧ near tol 25 c.sleeveEndAboveElbow ∧ c.sleeveFoldHeight = 35 ∧
  c.frontPleats = 2 ∧ c.backPleats = 2 ∧ c.pleatDepth = 120 ∧
  c.shoulderButtons = 2 ∧ c.frontButtons = 6 ∧
  c.collarBackHeight = 35 ∧ c.collarPointHeight = 65 ∧ c.platinaWidth = 40 ∧ c.carcelaWidth = 30

instance (tol : Nat) (c : Camisa120) : Decidable (conforms120 tol c) := by unfold conforms120; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 120 n.º 3 (vigor 1900-01-01). Total number of buttons required: eight. -/
def totalButtons120 : Nat := 2 + 6

/-- Source: Portaria 1445-A/1995 [decreto] art. 120 n.º 6 (vigor 1900-01-01). Intended use: during pregnancy. -/
def intendedFor120 (pregnant : Bool) : Bool := pregnant

/-! ## Article 126: casaco azul 1-F -/

/-- Measured features of a casaco azul 1-F. -/
structure Casaco126 where
  woolBlueLinedAlpaca : Bool
  pocketHeightFromHem : Nat
  buttonsPerRow : Nat
  rows : Nat
  bandWidth : Nat
  lowRowGap : Nat
  lowestButtonToHem : Nat
  consecutiveGaps : List Nat
  flapHeight : Nat
  backSeams : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 126 n.os 1 a 3 (vigor 1900-01-01). Jacket conforms: pockets 195 mm above
the hem, two rows of four buttons (eight), bands 130, gap between lowest buttons 100 to 120, lowest button about 240 from the
hem, consecutive buttons of a row 70 to 90 apart, flaps 60, three back seams. -/
def conforms126 (tol : Nat) (c : Casaco126) : Prop :=
  c.woolBlueLinedAlpaca = true ∧ c.pocketHeightFromHem = 195 ∧ c.buttonsPerRow = 4 ∧ c.rows = 2 ∧
  c.bandWidth = 130 ∧ inBand 100 120 c.lowRowGap ∧ near tol 240 c.lowestButtonToHem ∧
  (∀ g ∈ c.consecutiveGaps, inBand 70 90 g) ∧ c.consecutiveGaps.length = 3 ∧
  c.flapHeight = 60 ∧ c.backSeams = 3

instance (tol : Nat) (c : Casaco126) : Decidable (conforms126 tol c) := by unfold conforms126; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 126 n.º 2 (vigor 1900-01-01). Buttons in front: eight, in two rows of four;
only the three lower ones of the left side are fastened. -/
def buttonsFastened126 : Nat := 3

/-- Source: Portaria 1445-A/1995 [decreto] art. 126 n.º 4 (vigor 1900-01-01). Intended wearers: female officers, aspirantes
and cadets. -/
def intendedFor126 (p : Posto) (female : Bool) : Bool :=
  female && (p.isOficial || p == .aspirante || p == .cadete)

/-- Height of the top button of a row above the hem, from the lowest button and the three gaps. -/
def topButtonHeight (lowest g1 g2 g3 : Nat) : Nat := lowest + g1 + g2 + g3

/-- With the gaps allowed by 126 n.º 3 b) (70 to 90 each) the top button of a row is 210 to 270 mm above the lowest one. -/
theorem topButton126_bounds (tol lowest g1 g2 g3 : Nat) (hl : near tol 240 lowest)
    (h1 : inBand 70 90 g1) (h2 : inBand 70 90 g2) (h3 : inBand 70 90 g3) :
    450 ≤ topButtonHeight lowest g1 g2 g3 + tol ∧ topButtonHeight lowest g1 g2 g3 ≤ 510 + tol := by
  simp only [topButtonHeight, near, inBand] at *
  omega

/-! ## Article 134: casaco branco 1-F -/

/-- Measured features of a casaco branco 1-F. -/
structure Casaco134 where
  poliesterAlgodaoBranco : Bool
  buttons : Nat
  pocketWidth : Nat
  pocketHeight : Nat
  cuffHeight : Nat
  collarBandWidth : Nat
  collarBackHeight : Nat
  lowestButtonToHem : Nat
  consecutiveGaps : List Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 134 n.os 1 e 3 (vigor 1900-01-01). Jacket conforms: material, four buttons,
pockets 140-160 by 180-200, cuff 75, collar band 70-80 and back 35-45, lowest button about 240 from the hem, gaps 60-80. -/
def conforms134 (tol : Nat) (c : Casaco134) : Prop :=
  c.poliesterAlgodaoBranco = true ∧ c.buttons = 4 ∧
  inBand 140 160 c.pocketWidth ∧ inBand 180 200 c.pocketHeight ∧ c.cuffHeight = 75 ∧
  inBand 70 80 c.collarBandWidth ∧ inBand 35 45 c.collarBackHeight ∧
  near tol 240 c.lowestButtonToHem ∧ (∀ g ∈ c.consecutiveGaps, inBand 60 80 g) ∧ c.consecutiveGaps.length = 3

instance (tol : Nat) (c : Casaco134) : Decidable (conforms134 tol c) := by unfold conforms134; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 134 n.º 4 (vigor 1900-01-01). Intended wearers: female officers, aspirantes,
cadets, sargentos-mores, sargentos-chefes and sargentos-ajudantes. -/
def intendedFor134 (p : Posto) (female : Bool) : Bool :=
  female && (p.isOficial || p == .aspirante || p == .cadete ||
    p == .sargentoMor || p == .sargentoChefe || p == .sargentoAjudante)

/-- Source: Portaria 1445-A/1995 [decreto] art. 134 n.º 3 d) (vigor 1900-01-01). The top button is 180 to 240 mm above the
lowest one (three gaps of 60 to 80). -/
theorem topButton134_bounds (tol lowest g1 g2 g3 : Nat) (hl : near tol 240 lowest)
    (h1 : inBand 60 80 g1) (h2 : inBand 60 80 g2) (h3 : inBand 60 80 g3) :
    420 ≤ topButtonHeight lowest g1 g2 g3 + tol ∧ topButtonHeight lowest g1 g2 g3 ≤ 480 + tol := by
  simp only [topButtonHeight, near, inBand] at *; omega

/-! ## Article 157: saia azul 2-F -/

/-- Measured features of a saia azul 2-F. -/
structure Saia157 where
  fazendaLaAzul : Bool
  hemWidth : Nat
  flapTopWidth : Nat
  flapBottomWidth : Nat
  flapStitchDepth : Nat
  hemFold : Nat
  zipLength : Nat
  dartLength : Nat
  darts : Nat
  waistbandHeight : Nat
  beltLoops : Nat
  taffetaLined : Bool

/-- Source: Portaria 1445-A/1995 [decreto] art. 157 n.os 1 a 5 (vigor 1900-01-01). Skirt conforms: lower width 1200,
flaps 65 and 140 stitched down to 150 mm from the waistband, hem 40 mm from the edge, zip 200, two darts of 120, waistband 40
with four belt loops, fully lined in black taffeta. -/
def conforms157 (c : Saia157) : Prop :=
  c.fazendaLaAzul = true ∧ c.hemWidth = 1200 ∧ c.flapTopWidth = 65 ∧ c.flapBottomWidth = 140 ∧
  c.flapStitchDepth = 150 ∧ c.hemFold = 40 ∧ c.zipLength = 200 ∧ c.dartLength = 120 ∧ c.darts = 2 ∧
  c.waistbandHeight = 40 ∧ c.beltLoops = 4 ∧ c.taffetaLined = true

instance (c : Saia157) : Decidable (conforms157 c) := by unfold conforms157; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 157 n.º 5 (vigor 1900-01-01). Intended wearers: all female military. -/
def intendedFor157 (female : Bool) : Bool := female

/-! ## Article 159: saia azul 3-F -/

/-- Measured features of a saia azul 3-F. -/
structure Saia159 where
  poliesterLaAzul : Bool
  waistLoops : Nat
  waistbandHeight : Nat
  alpacaLined : Bool

/-- Source: Portaria 1445-A/1995 [decreto] art. 159 n.os 1 a 3 (vigor 1900-01-01). Skirt conforms: blue polyester-wool,
seven loops on the waistband, waistband 40 mm, lined in black alpaca. -/
def conforms159 (c : Saia159) : Prop :=
  c.poliesterLaAzul = true ∧ c.waistLoops = 7 ∧ c.waistbandHeight = 40 ∧ c.alpacaLined = true

instance (c : Saia159) : Decidable (conforms159 c) := by unfold conforms159; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 159 n.º 4 (vigor 1900-01-01). Intended wearers: all female military. -/
def intendedFor159 (female : Bool) : Bool := female

/-! ## Article 174: medical and pharmacy classes -/

/-- Classes with their own insignia. -/
inductive Classe where
  | medicoNaval | farmaceuticoNaval | outra
  deriving DecidableEq, Repr

inductive Cor where
  | carmesim | verde
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 174 n.º 2 (vigor 1900-01-01). Designating colour: crimson for naval
doctors, green for naval pharmacists. -/
def corDesignativa : Classe → Option Cor
  | .medicoNaval => some .carmesim
  | .farmaceuticoNaval => some .verde
  | .outra => none

/-- Source: Portaria 1445-A/1995 [decreto] art. 174 n.os 3 e 4 (vigor 1900-01-01). The velvet strip under the galões applies
to officers and aspirantes of a class with a colour, never to officers-general. -/
def veludoApplies (p : Posto) (c : Classe) : Prop :=
  (p = .oficial ∨ p = .aspirante) ∧ (corDesignativa c).isSome = true

instance (p : Posto) (c : Classe) : Decidable (veludoApplies p c) := by unfold veludoApplies; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 174 n.º 3 (vigor 1900-01-01). The strip exceeds the lower galão by 5 mm,
forming a vivo. -/
def veludoExcess : Nat := 5

/-- Officers-general never carry the velvet strip (n.º 4). -/
theorem veludo_not_general (c : Classe) : ¬ veludoApplies .oficialGeneral c := by
  unfold veludoApplies; intro h; cases h.1 <;> contradiction

/-! ## Articles 180 and 181: cadets -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 180 n.º 2 (vigor 1900-01-01). Each star or bar represents a school year
completed or being attended: the number shown equals the year of the course. -/
def starsOrBars (year : Nat) : Nat := year

/-- Source: Portaria 1445-A/1995 [decreto] art. 181 n.º 1 b) (vigor 1900-01-01). A cadet-student shows from one to four
stars, according to the year of the course; none outside 1 to 4. -/
def starsShown (year : Nat) : Option Nat :=
  if 1 ≤ year ∧ year ≤ 4 then some (starsOrBars year) else none

/-- Source: Portaria 1445-A/1995 [decreto] art. 181 n.º 1 b) and n.º 5 b) (vigor 1900-01-01). Distance of the n-th star
(counted from 1) along the diagonal from its reference point: first star 80 mm (men) or 155 mm (women), then 20 mm
intervals. -/
def starOffset (female : Bool) (n : Nat) : Nat :=
  (if female then 155 else 80) + 20 * (n - 1)

/-- The women's stars are 75 mm further from the reference point than the men's, for every star. -/
theorem starOffset_female_diff (n : Nat) : starOffset true n = starOffset false n + 75 := by
  simp only [starOffset]; simp; omega

/-- Source: Portaria 1445-A/1995 [decreto] art. 181 n.º 1 a) e n.º 5 a) (vigor 1900-01-01). Two anchors on the collar
leaf with bases 10 mm above the openings of the collar corners (women's jaqueta azul F: top 10 mm from the shoulder
seams), and a third in the middle of the right sleeve between shoulder and elbow (`2 * pos = distance`). -/
def anchorOnSleeveMiddle (shoulderToElbow pos : Nat) : Prop := 2 * pos = shoulderToElbow

instance (a b : Nat) : Decidable (anchorOnSleeveMiddle a b) := by unfold anchorOnSleeveMiddle; infer_instance

/-- Garments of 181 n.os 1 and 2 on which cadets' sleeve insignia are described. -/
inductive Garment181 where
  | dolmanAzul | casacoAzul | jaquetaAzul | jaquetaAzulF | jaqueta | jaquetao
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 181 n.º 1 (vigor 1900-01-01). Garments with anchors and stars: dólman
azul, casaco azul, jaqueta azul and jaqueta azul F. -/
def garmentsN1 : List Garment181 := [.dolmanAzul, .casacoAzul, .jaquetaAzul, .jaquetaAzulF]

/-- Source: Portaria 1445-A/1995 [decreto] art. 181 n.º 2 (vigor 1900-01-01). Garments with the anchors only: jaquetão and
casaco azul. -/
def garmentsN2 : List Garment181 := [.jaquetao, .casacoAzul]

/-- Stars on the sleeve of a garment according to n.º 1 (true) or n.º 2 (false). -/
def starsByN1 (g : Garment181) : Bool := g ∈ garmentsN1
def starsByN2 (g : Garment181) : Bool := !(g ∈ garmentsN2)

/-- Finding that depends on the reading: if «casaco azul» is the same garment in both numbers, n.º 1
gives it stars and n.º 2 withholds them. No defect if they are different garments, or if n.º 2 is
the special rule. -/
theorem casaco_azul_estrelas_conflito :
    garmentsN1.contains .casacoAzul = true ∧ garmentsN2.contains .casacoAzul = true ∧
    starsByN1 .casacoAzul = true ∧ starsByN2 .casacoAzul = false := by decide

/-- Source: Portaria 1445-A/1995 [decreto] art. 181 n.os 3 e 4 (vigor 1900-01-01). Insignia on platinas and passadeiras:
students of the licentiate courses show an anchor and one to four bars by year; cadets in normal effective service show an
anchor. Distance of the bar group from the opposite edge: 15 mm on platinas, 5 mm on passadeiras; bars 3 mm apart;
passadeira 90 by 60 mm. Women's are identical (n.º 4). Returns (anchor, bars). -/
def platinaInsignia (student : Bool) (year : Nat) : Option (Bool × Nat) :=
  if student then (if 1 ≤ year ∧ year ≤ 4 then some (true, year) else none) else some (true, 0)

/-- Bars' distance from the platina or passadeira edge. -/
def barEdgeDistance (platina : Bool) : Nat := if platina then 15 else 5

/-! ## Article 184: sergeants' rank insignia on sleeves -/

/-- Contents of a sergeant's rank badge: galões over a disc, shield, or divisas by orientation. -/
structure SargBadge where
  galoes : Nat
  disc : Bool
  escudo : Bool
  divisasUp : Nat
  divisasDown : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 184 n.º 1 (vigor 1900-01-01). Sleeve badges: sargento-mor disc over two
galões, chefe disc over one, ajudante shield on an upright ellipse, primeiro-sargento four divisas up (plus one down with all
promotion conditions), segundo-sargento three up, subsargento three down, segundo-subsargento two down. -/
def sargBadge184 (p : Posto) (allConditions : Bool) : Option SargBadge :=
  match p with
  | .sargentoMor => some ⟨2, true, false, 0, 0⟩
  | .sargentoChefe => some ⟨1, true, false, 0, 0⟩
  | .sargentoAjudante => some ⟨0, false, true, 0, 0⟩
  | .primeiroSargento => some ⟨0, false, false, 4, if allConditions then 1 else 0⟩
  | .segundoSargento => some ⟨0, false, false, 3, 0⟩
  | .subsargento => some ⟨0, false, false, 0, 3⟩
  | .segundoSubsargento => some ⟨0, false, false, 0, 2⟩
  | _ => none

/-- Source: Portaria 1445-A/1995 [decreto] art. 184 n.º 1 a) c) d) (vigor 1900-01-01). Dimensions: galões 2 mm apart and
20 mm beyond the disc on each side; ellipse 75 by 55 mm; divisas 4 mm apart; backing cloth shows 2 mm all round. -/
def galaoGap : Nat := 2
def galaoOverhang : Nat := 20
def ellipseMajor : Nat := 75
def ellipseMinor : Nat := 55
def divisaGap184 : Nat := 4
def vivo184 : Nat := 2

/-- Where a badge sits on the sleeve (art. 184 n.º 3). -/
inductive PostoPlacement where
  | fromLowerEdge (d : Nat)
  | vertexFromPregado (d : Nat)
  | unspecified
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 184 n.º 3 a) (vigor 1900-01-01). Rank badge: sargento-mor, chefe and
ajudante 150 mm from the lower edge; primeiro and segundo-sargento upper vertex 100 mm from the pregado; subsargentos at
the upper end of the divisas without a distance. -/
def postoPlacement184 : Posto → Option PostoPlacement
  | .sargentoMor | .sargentoChefe | .sargentoAjudante => some (.fromLowerEdge 150)
  | .primeiroSargento | .segundoSargento => some (.vertexFromPregado 100)
  | .subsargento | .segundoSubsargento => some .unspecified
  | _ => none

/-- Where the class badge sits relative to the pregado or to the divisas. -/
inductive ClassPlacement where
  | fromPregado (d : Nat)
  | belowDivisas (d : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 184 n.º 3 b) (vigor 1900-01-01). Class badge: sargento-mor, chefe and
ajudante 140 mm from the pregado; primeiro and segundo-sargento on their ellipse 16 mm below the lower vertex of the divisas;
primeiro-sargento with all conditions, subsargento and segundo-subsargento 8 mm. -/
def classPlacement184 (p : Posto) (allConditions : Bool) : Option ClassPlacement :=
  match p with
  | .sargentoMor | .sargentoChefe | .sargentoAjudante => some (.fromPregado 140)
  | .primeiroSargento => some (.belowDivisas (if allConditions then 8 else 16))
  | .segundoSargento => some (.belowDivisas 16)
  | .subsargento | .segundoSubsargento => some (.belowDivisas 8)
  | _ => none

/-- Source: Portaria 1445-A/1995 [decreto] art. 184 n.º 2 (vigor 1900-01-01). White jackets of the taifa class carry the
badges of sargento-ajudante, primeiro and segundo-sargento on white cloth with a 2 mm vivo; the divisas of the last two
are 2 mm apart (instead of 4), on a smaller scale. -/
def divisaGapTaifa (p : Posto) : Option Mm :=
  match p with
  | .primeiroSargento | .segundoSargento => some 2
  | _ => none

/-! ## Article 185: sergeants' badges on passadeiras -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 185 n.º 1 (vigor 1900-01-01). Passadeira badges, written out
independently: same counts as the sleeve badges (a-c analogous to 184, d first-sargento four divisas, e plus one down, f
three, g three down, h two down). -/
def sargBadge185 (p : Posto) (allConditions : Bool) : Option SargBadge :=
  match p with
  | .sargentoMor => some ⟨2, true, false, 0, 0⟩
  | .sargentoChefe => some ⟨1, true, false, 0, 0⟩
  | .sargentoAjudante => some ⟨0, false, true, 0, 0⟩
  | .primeiroSargento => some ⟨0, false, false, 4, if allConditions then 1 else 0⟩
  | .segundoSargento => some ⟨0, false, false, 3, 0⟩
  | .subsargento => some ⟨0, false, false, 0, 3⟩
  | .segundoSubsargento => some ⟨0, false, false, 0, 2⟩
  | _ => none

/-- The passadeira badges coincide with the sleeve badges for every rank and condition. -/
theorem sargBadge185_eq_184 (p : Posto) (b : Bool) : sargBadge185 p b = sargBadge184 p b := by
  cases p <;> rfl

/-- Source: Portaria 1445-A/1995 [decreto] art. 185 n.º 2 (vigor 1900-01-01). Distance of the rank badge from the lower
edge of the passadeira: sargento-mor and chefe 15 mm; ajudante 18; primeiro and segundo-sargento 20; primeiro-sargento with
all conditions 5 (the single downward vertex); subsargento and segundo-subsargento 20 (nearest vertex). -/
def postoOffset185 (p : Posto) (allConditions : Bool) : Option Mm :=
  match p with
  | .sargentoMor | .sargentoChefe => some 15
  | .sargentoAjudante => some 18
  | .primeiroSargento => some (if allConditions then 5 else 20)
  | .segundoSargento | .subsargento | .segundoSubsargento => some 20
  | _ => none

/-- Source: Portaria 1445-A/1995 [decreto] art. 185 n.º 2 (vigor 1900-01-01). A sergeant's passadeira is 115 to 142 mm long
and 60 mm wide. -/
def passadeiraSargOk (length width : Nat) : Prop := inBand 115 142 length ∧ width = 60

instance (a b : Nat) : Decidable (passadeiraSargOk a b) := by unfold passadeiraSargOk; infer_instance

/-- Every rank with a badge has an offset on the passadeira and a position on the sleeve, and none without. -/
theorem sarg_tables_total (p : Posto) (b : Bool) :
    (sargBadge184 p b).isSome = p.isSargento ∧ (postoOffset185 p b).isSome = p.isSargento ∧
    (classPlacement184 p b).isSome = p.isSargento := by
  cases p <;> simp [sargBadge184, postoOffset185, classPlacement184, Posto.isSargento]

/-! ## Article 188: ratings' rank insignia -/

/-- Kinds of divisa referred to by letter in art. 187 (a, b, c). -/
inductive Divisa where
  | a | b | c
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 188 n.º 1 a) a d) (vigor 1900-01-01). Divisas as (kind, vertex up): cabo
two of kind a up; cabo with all promotion conditions adds one of kind b down; primeiro-marinheiro one of kind a up;
segundo-marinheiro one of kind c (vertex taken up). Grumetes have no rank badge (e-i). -/
def divisas188 (p : Posto) (allConditions : Bool) : Option (List (Divisa × Bool)) :=
  match p with
  | .cabo => some ([(.a, true), (.a, true)] ++ (if allConditions then [(.b, false)] else []))
  | .primeiroMarinheiro => some [(.a, true)]
  | .segundoMarinheiro => some [(.c, true)]
  | .primeiroGrumete | .segundoGrumete | .segundoGrumeteRecruta | .segundoGrumeteAluno
  | .segundoGrumeteInstruendo => some []
  | _ => none

/-- Source: Portaria 1445-A/1995 [decreto] art. 188 n.º 1 a) (vigor 1900-01-01). The cabo's divisas are 4 mm apart on cloth
that shows 2 mm all round; the cloth is blue wool if the divisas are red, white polyester-cotton if blue. -/
def backingCloth188 (redDivisas : Bool) : String :=
  if redDivisas then "lã azul" else "poliéster-algodão branco"

def divisaGap188 : Nat := 4
def vivo188 : Nat := 2

/-- Source: Portaria 1445-A/1995 [decreto] art. 188 n.º 2 (vigor 1900-01-01). On the white jackets of the despenseiros the
cabo's two upward divisas are 2 mm apart. -/
def divisaGapDespenseiro : Nat := 2

/-- Source: Portaria 1445-A/1995 [decreto] art. 188 n.º 3 (vigor 1900-01-01). Rank badge of a cabo or marinheiro: upper
vertex 100 mm from the pregado. Class badge: ellipse 16 mm below the lower vertex of the divisas (cabo, marinheiro), 8 mm
for a cabo with all conditions, and 14 mm from the pregado for grumetes. -/
def classDistance188 (p : Posto) (allConditions : Bool) : Option ClassPlacement :=
  match p with
  | .cabo => some (.belowDivisas (if allConditions then 8 else 16))
  | .primeiroMarinheiro | .segundoMarinheiro => some (.belowDivisas 16)
  | .primeiroGrumete | .segundoGrumete | .segundoGrumeteRecruta | .segundoGrumeteAluno
  | .segundoGrumeteInstruendo => some (.fromPregado 14)
  | _ => none

/-- Source: Portaria 1445-A/1995 [decreto] art. 188 n.º 3 a) (vigor 1900-01-01). Vertex of cabo and marinheiro badges. -/
def postoVertexFromPregado188 : Nat := 100

/-- What a trainee in an entry course wears (n.º 4). -/
inductive CourseBadge where
  | keepsPreviousRank
  | classBadge
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 188 n.º 4 (vigor 1900-01-01). Students of an entry course who were already
Navy ratings keep the badges they had until they join the new class; those coming straight from civil life use the class
badge. -/
def courseBadge (alreadyNavyRating : Bool) : CourseBadge :=
  if alreadyNavyRating then .keepsPreviousRank else .classBadge

/-- Primeiro-grumete shows no rank badge but the class badge on both sleeves; the other grumetes on the left sleeve only
(n.º 1 e, f, i). Number of sleeves carrying the class badge. -/
def classBadgeSleeves188 (p : Posto) : Option Nat :=
  match p with
  | .primeiroGrumete => some 2
  | .segundoGrumete | .segundoGrumeteInstruendo => some 1
  | .segundoGrumeteRecruta | .segundoGrumeteAluno => some 0
  | _ => none

/-! ## Article 196: war-zone badge -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 196 n.º 1 (vigor 1900-01-01). One badge per completed six months of
presence in a war zone. -/
def warZoneBadges (months : Nat) : Nat := months / 6

/-- Source: Portaria 1445-A/1995 [decreto] art. 196 n.º 1 (vigor 1900-01-01). Dimensions: gold ribbon section 5 mm long and
5 mm wide, tilted 30 degrees forward from the horizontal; several are grouped 2 mm apart. -/
def ribbonLength : Nat := 5
def ribbonWidth : Nat := 5
def ribbonTiltDegrees : Nat := 30
def badgeGroupGap : Nat := 2

/-- Fixing of the badge (n.os 2 e 3): sewn ribbon on blue uniforms, gilt metal pinned with springs on the white ones. -/
inductive Fixing where
  | sewnRibbon | metalPinned
  deriving DecidableEq, Repr

/-- Uniforms of 196. -/
inductive Uniform196 where
  | sobrecasaca | jaquetaAzul | jaquetao | dolmanAzul | blusaAzul
  | jaquetaBranca1 | dolmanBranco | blusaBranca | other
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 196 n.os 2 e 3 (vigor 1900-01-01). Blue uniforms (sobrecasaca, jaqueta
azul, jaquetões, dólman azul, blusa azul and female equivalents) take the sewn ribbon; jaqueta branca 1, dólmanes brancos,
blusa branca and female equivalents take the metal badge; other uniforms are not covered. -/
def fixing196 : Uniform196 → Option Fixing
  | .sobrecasaca | .jaquetaAzul | .jaquetao | .dolmanAzul | .blusaAzul => some .sewnRibbon
  | .jaquetaBranca1 | .dolmanBranco | .blusaBranca => some .metalPinned
  | .other => none

/-- Where on the sleeve the badge goes (n.os 4 e 5). -/
inductive Placement196 where
  | midwayToNearest
  | belowMarksmanBadge
  | below100FromPregado
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 196 n.os 4 e 5 (vigor 1900-01-01). On the sleeve, in height, of sergeants'
jaquetões and ratings' blusas (except the primeiro-grumete's and the segundo-grumete's without class), the badge is midway
between the pregado and the nearest badge, or below the marksman badge if one coexists; on other uniforms it is 100 mm below
the pregado. `inHeightGarment` is true for those jaquetões and blusas. -/
def placement196 (inHeightGarment coexistsMarksman : Bool) : Placement196 :=
  if inHeightGarment then (if coexistsMarksman then .belowMarksmanBadge else .midwayToNearest)
  else .below100FromPregado

/-- Midway between the pregado and a badge at distance `nearest` (exact doubled arithmetic). -/
def isMidway (nearest pos : Nat) : Prop := 2 * pos = nearest

instance (a b : Nat) : Decidable (isMidway a b) := by unfold isMidway; infer_instance

/-- Six months is the threshold: 5 months give no badge, 12 give two, and the number never decreases with time. -/
theorem warZoneBadges_mono {a b : Nat} (h : a ≤ b) : warZoneBadges a ≤ warZoneBadges b := by
  unfold warZoneBadges; omega

theorem warZoneBadges_threshold : warZoneBadges 5 = 0 ∧ warZoneBadges 6 = 1 ∧ warZoneBadges 12 = 2 := by decide

/-! ## Article 209: boné camuflado -/

/-- Measured features of a boné camuflado. -/
structure Bone209 where
  camouflageCotton : Bool
  sidePieces : Nat
  topPieces : Nat
  sideHeightFront : Nat
  sideHeightMiddle : Nat
  sideHeightBack : Nat
  topMaxWidth : Nat
  stripWidth : Nat
  elastics : Nat
  visorProjection : Nat
  napeDropMin : Nat
  napeDropMax : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 209 n.os 1 a 3 (vigor 1900-01-01). Cap conforms: camouflage cotton; crown of
two side pieces (heights 50, 110, 50) and one top (max width 80); 20 mm lining strip with two elastics; visor 70 mm
forward; nape flap with two points dropping 100 to 110 mm. -/
def conforms209 (c : Bone209) : Prop :=
  c.camouflageCotton = true ∧ c.sidePieces = 2 ∧ c.topPieces = 1 ∧
  c.sideHeightFront = 50 ∧ c.sideHeightMiddle = 110 ∧ c.sideHeightBack = 50 ∧ c.topMaxWidth = 80 ∧
  c.stripWidth = 20 ∧ c.elastics = 2 ∧ c.visorProjection = 70 ∧ c.napeDropMin = 100 ∧ c.napeDropMax = 110

instance (c : Bone209) : Decidable (conforms209 c) := by unfold conforms209; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 209 n.º 4 (vigor 1900-01-01). Intended wearers: personnel serving in
fuzileiro units, "em princípio". -/
def intendedFor209 (servesInFuzileiros : Bool) : Bool := servesInFuzileiros

/-! ## Article 218: calças de exercício -/

/-- Measured features of calças de exercício. -/
structure Calcas218 where
  greenCotton : Bool
  flyButtons : Nat
  flyPlacket : Nat
  pockets : Nat
  waistbandHeight : Nat
  doubleLoops : Nat
  legOpening : Nat
  pocketBelowWaist : Nat
  flapHeight : Nat
  flapButtonsPerPocket : Nat
  pocketHeight : Nat
  pocketWidth : Nat
  loopBeltPart : Nat
  loopUpperLength : Nat
  loopUpperWidth : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 218 n.os 1 a 3 (vigor 1900-01-01). Trousers conform: green cotton, five
fly buttons on a 40 mm placket, two pockets, waistband 50 mm with seven double loops, leg opening 250 to 280, pockets about
240 mm below the waist and 220 by 200 with 75 mm flaps closed by two buttons, each loop 50 mm for the belt and 100 by 40
for the combat belt. -/
def conforms218 (tol : Nat) (c : Calcas218) : Prop :=
  c.greenCotton = true ∧ c.flyButtons = 5 ∧ c.flyPlacket = 40 ∧ c.pockets = 2 ∧ c.waistbandHeight = 50 ∧
  c.doubleLoops = 7 ∧ inBand 250 280 c.legOpening ∧ near tol 240 c.pocketBelowWaist ∧
  c.flapHeight = 75 ∧ c.flapButtonsPerPocket = 2 ∧ c.pocketHeight = 220 ∧ c.pocketWidth = 200 ∧
  c.loopBeltPart = 50 ∧ c.loopUpperLength = 100 ∧ c.loopUpperWidth = 40

instance (tol : Nat) (c : Calcas218) : Decidable (conforms218 tol c) := by unfold conforms218; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 218 n.º 4 (vigor 1900-01-01). Intended wearers: personnel serving in
fuzileiro units, "em princípio". -/
def intendedFor218 (servesInFuzileiros : Bool) : Bool := servesInFuzileiros

/-! ## Article 220: calças de zuarte -/

/-- Measured features of calças de zuarte. -/
structure Calcas220 where
  zuarteAzul : Bool
  flyButtons : Nat
  flyPlacket : Nat
  pocketWidth : Nat
  pocketHeight : Nat
  pocketTopToWaist : Nat
  beltLoops : Nat
  waistbandHeight : Nat
  legOpening : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 220 n.º 1 (vigor 1900-01-01). Trousers conform: blue zuarte, six fly buttons on
a 40 mm placket, outer pockets 150 by 250 opening up to about 60 mm from the waistband, seven loops, waistband 40, leg
opening 250 to 280. -/
def conforms220 (tol : Nat) (c : Calcas220) : Prop :=
  c.zuarteAzul = true ∧ c.flyButtons = 6 ∧ c.flyPlacket = 40 ∧ c.pocketWidth = 150 ∧ c.pocketHeight = 250 ∧
  near tol 60 c.pocketTopToWaist ∧ c.beltLoops = 7 ∧ c.waistbandHeight = 40 ∧ inBand 250 280 c.legOpening

instance (tol : Nat) (c : Calcas220) : Decidable (conforms220 tol c) := by unfold conforms220; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 220 n.º 2 (vigor 1900-01-01). Intended wearers: sargentos and ratings. -/
def intendedFor220 (p : Posto) : Bool := p.isSargento || p.isPraca

/-- Both pairs of trousers (218 and 220) allow the same leg opening, 250 to 280 mm. -/
theorem legOpening_218_220 (tol : Nat) (a : Calcas218) (b : Calcas220) (ha : conforms218 tol a) (hb : conforms220 tol b) :
    a.legOpening ≤ 280 ∧ 250 ≤ b.legOpening ∧ inBand 250 280 a.legOpening ∧ inBand 250 280 b.legOpening := by
  simp only [conforms218, inBand] at ha; simp only [conforms220, inBand] at hb; omega

/-! ## Article 225: canotões -/

/-- Measured features of a pair of canotões. -/
structure Canotao225 where
  goldPercent : Nat
  strandsFolded : Nat
  doubleFoldsAtOneEnd : Nat
  strandsPerDoubleFold : Nat
  strandsInQuadFold : Nat
  length : Nat
  width : Nat
  metalButtonPattern7 : Bool

/-- Source: Portaria 1445-A/1995 [decreto] art. 225 n.os 1 e 2 (vigor 1900-01-01). Canotão conforms: 90% gold, the braid
folded in four (two double folds at one end, one four-strand fold at the other), 120 mm by 25 mm, with a metal button of
pattern 7 on the four-strand fold. -/
def conforms225 (c : Canotao225) : Prop :=
  c.goldPercent = 90 ∧ c.strandsFolded = 4 ∧ c.doubleFoldsAtOneEnd = 2 ∧ c.strandsPerDoubleFold = 2 ∧
  c.strandsInQuadFold = 4 ∧ c.length = 120 ∧ c.width = 25 ∧ c.metalButtonPattern7 = true

instance (c : Canotao225) : Decidable (conforms225 c) := by unfold conforms225; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 225 n.º 4 (vigor 1900-01-01). Intended wearers: officers and aspirantes who
are not in the permanent staff (quadros permanentes), and cadets. -/
def intendedFor225 (p : Posto) (permanentStaff : Bool) : Bool :=
  ((p.isOficial || p == .aspirante) && !permanentStaff) || p == .cadete

/-! ## Article 226: capote de abafo -/

/-- Measured features of a capote de abafo. -/
structure Capote226 where
  doubleBlueWoolFlannel : Bool
  polyamidePercent : Nat
  pockets : Nat
  pocketHeight : Nat
  pocketWidth : Nat
  flapHeight : Nat
  neckButtons : Nat
  toggles : Nat
  cuffButtons : Nat
  cuffLoops : Nat

/-- Source: Portaria 1445-A/1995 [decreto] art. 226 n.os 1 a 6 (vigor 1900-01-01). Capote conforms: double blue flannel with at
most 5% polyamide, two pockets of 200 by 200 with 60 mm flaps, four black buttons of pattern 4 at the neck, three wooden
toggles, and on each cuff one loop and two buttons of pattern 3. -/
def conforms226 (c : Capote226) : Prop :=
  c.doubleBlueWoolFlannel = true ∧ c.polyamidePercent ≤ 5 ∧ c.pockets = 2 ∧ c.pocketHeight = 200 ∧
  c.pocketWidth = 200 ∧ c.flapHeight = 60 ∧ c.neckButtons = 4 ∧ c.toggles = 3 ∧ c.cuffButtons = 2 ∧ c.cuffLoops = 1

instance (c : Capote226) : Decidable (conforms226 c) := by unfold conforms226; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 226 n.º 7 (vigor 1900-01-01). Intended wearers: all military. -/
def intendedFor226 (_p : Posto) : Bool := true

/-! ## Article 272: cordões -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 272 n.º 1 (vigor 1900-01-01). Gold and blue cords for these functions are
made of 60% gold thread and 40% blue silk. -/
def goldPercent272 : Nat := 60
def silkPercent272 : Nat := 40

/-- Functions that give the right to a cord. -/
inductive Funcao272 where
  | ajudanteMinistroDefesa | ajudanteSecretarioEstadoDefesa | ajudanteCEMGFA | ajudanteCEMA
  | oficialEstadoMaiorMarinhaOuForcasNavais
  | ajudanteOficialGeneral | ajudanteOutraEntidade
  deriving DecidableEq, Repr

inductive Ombro where
  | direito | esquerdo
  deriving DecidableEq, Repr

/-- Source: Portaria 1445-A/1995 [decreto] art. 272 n.º 2 (vigor 1900-01-01). Right shoulder: adjutants of the Minister, the
Secretaries of State of Defence, the CEMGFA and the CEMA, and officers of staffs of Navy commands or naval forces. Left
shoulder: adjutants of general officers and other entities entitled to them. -/
def ombro272 : Funcao272 → Ombro
  | .ajudanteMinistroDefesa | .ajudanteSecretarioEstadoDefesa | .ajudanteCEMGFA | .ajudanteCEMA
  | .oficialEstadoMaiorMarinhaOuForcasNavais => .direito
  | .ajudanteOficialGeneral | .ajudanteOutraEntidade => .esquerdo

/-- Source: Portaria 1445-A/1995 [decreto] art. 272 n.º 1 (vigor 1900-01-01). Only officers and aspirantes holding one of the
functions wear the cord. -/
def wearsCordao272 (p : Posto) (holdsFunction : Bool) : Bool :=
  (p.isOficial || p == .aspirante) && holdsFunction

/-- Shoulders on which someone holding several functions would wear a cord: the text gives one shoulder per function and
nothing for a holder of functions on both sides. -/
def shoulders272 (fs : List Funcao272) : List Ombro := (fs.map ombro272).eraseDups

/-- A person holding a right-hand and a left-hand function has two shoulders assigned; the article does not say what happens
then. -/
theorem two_shoulders_possible :
    shoulders272 [.ajudanteCEMA, .ajudanteOficialGeneral] = [.direito, .esquerdo] := by decide

/-! ## Article 282: miniatures -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 282 n.os 1 e 2 (vigor 1900-01-01). The bar is gilt metal, 5 mm wide and at
most 12 mm long; miniatures overlap sideways when they do not fit. -/
def barWidth282 : Nat := 5
def barMaxLength282 : Nat := 12

/-- The bar is within the limit. -/
def barOk282 (length : Nat) : Prop := length ≤ barMaxLength282

instance (n : Nat) : Decidable (barOk282 n) := by unfold barOk282; infer_instance

/-- Source: Portaria 1445-A/1995 [decreto] art. 282 n.os 2 e 3 (vigor 1900-01-01). Overlapping is needed exactly when the
sum of the miniature widths (from the Regulamento da Medalha Militar) exceeds the bar length. -/
def overlapNeeded (widths : List Nat) : Prop := widths.foldl (· + ·) 0 > barMaxLength282

instance (w : List Nat) : Decidable (overlapNeeded w) := by unfold overlapNeeded; infer_instance

/-! ## Article 284: bandas -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 284 (vigor 1900-01-01). Sashes are worn crosswise from right to left, across
the chest, with the end of the upper arm of the cross 0,10 m below the waist. -/
def bandaCrossBelowWaist : Nat := 100

/-- Source: Portaria 1445-A/1995 [decreto] art. 284 (vigor 1900-01-01). The sash is correctly placed if the cross end is 100
mm below the waist. -/
def bandaOk284 (below : Nat) : Prop := below = bandaCrossBelowWaist

instance (n : Nat) : Decidable (bandaOk284 n) := by unfold bandaOk284; infer_instance

/-! ## Article 300: revision of the Regulamento -/

/-- Source: Portaria 1445-A/1995 [decreto] art. 300 (vigor 1900-01-01). The Comissão Permanente de Uniformes, after hearing
the DA, proposes amendments every three years, or sooner when considered convenient: the proposal is due when three years
have passed since the last revision or when the Commission considers it convenient. -/
def revisionDue (lastRevision today : Law.Date) (convenient : Bool) : Prop :=
  convenient = true ∨ ⟨lastRevision.y + 3, lastRevision.m, lastRevision.d⟩ ≤ today

instance (a b : Law.Date) (c : Bool) : Decidable (revisionDue a b c) := by unfold revisionDue; infer_instance

/-- Being convenient makes the proposal due at any date, even the day after the last revision. -/
theorem revisionDue_of_convenient (a b : Law.Date) : revisionDue a b true := Or.inl rfl

/-- Without convenience, nothing is due before the third anniversary. -/
theorem not_due_before_three_years (a b : Law.Date) (h : b < ⟨a.y + 3, a.m, a.d⟩) : ¬ revisionDue a b false := by
  unfold revisionDue
  intro hh
  rcases hh with hh | hh
  · exact Bool.noConfusion hh
  · exact absurd (Nat.lt_of_lt_of_le h hh) (Nat.lt_irrefl _)

end Law.Acts.Portaria_1445_A_1995.P002
