import Law.Common

/-!
# DL 86-A/2010, Regulamento (two- and three-wheel vehicles): headlamps, exterior projections, mirrors (part)

## Articles formalized
80, 81, 82 (headlamps with HS/R2 lamps: driving beam, standard headlamp, production inspections); 86, 87, 90, 91
(headlamps with other halogen lamps); 100, 102, 103 (projections of two-wheelers); 107, 109 to 119 (projections of
goods three-wheelers and quadricycles); 122, 124 (mirrors).

## Units
Lengths are `Nat`/`Int` micrometres (`mm 25 / 10` is written `um 2500`), areas square micrometres, illumination
millilux, angles minutes of arc, hardness whole shore A degrees. Everything is measured, so the statute's decimals
(2,5 mm; 0,45 lux) are exact.

## Modelling choices and readings
* The annexes are not in the DB. The limits of the tables (anexo XIX n.º 3.2, anexo XX-A n.º 3) and the test voltage
  (anexo XX-A n.º 2) are parameters; so are the positions of the points B 50L, 75R, ... on the panel.
* 80 n.º 2 a) "na isolux 90 %" is read as inside the 90 % contour (HV receives at least 90 % of the maximum), as 82 c)
  says "dentro da isolux". The literal reading (exactly on the contour) is `hvSobreIsolux`; see `isolux_leituras`.
* 82 a), 91 a): the text gives two tiers (20 % and 30 %) and not which one applies when; the tier is an input.
  The deviation is the one in the unfavourable direction, as in artigos 38 n.º 2 and 74 n.º 2.
* 91 b) prints "01 lux" for the tolerance at B 50L; it is read as 0,1 lux, as in the twin provision 82 b).
* 87 n.º 2: the panel is described by the height of the cut-off as a function of the distance to vv, positive towards
  the side of the traffic. The slope of 15º is tan 15º = 2 - √3, handled exactly by squaring (`abaixoDe15`).
* 87 n.º 4 a) prints "na metade do painel" for right-hand traffic; the general rule of n.º 2 (horizontal on the side
  opposite to the traffic) says which half it is.
* 87 n.os 5 and 8 contradict each other (below). `exigido` follows n.º 8; `exigidoLetraN5` is the letter of n.º 5.
* 87 n.º 9 (the lamp may be partly covered while being aimed) changes no requirement and is not modelled.
* 100 n.º 4 exempts the space next to a sidecar from "as especificações a seguir apresentadas", so from artigos 102 and
  103 but not from the prohibition in n.º 1.
* 102: "grupo n.º 1" and "grupo n.º 2" are defined nowhere in the articles of the DB; the group is an input.
* 107 n.º 4 applies to all the radii of artigos 109 to 120, so each of them goes through `raioOk`. Section I uses a
  different hardness limit (below 60 instead of at most 60).
* 112 n.º 2 is encoded as written: 2,5 mm, and 5 mm "se forem salientes". The "5 mm" could also be meant as a size of
  the projection, as in 114 n.º 5 and 115 n.º 3 c).
* 114 n.º 4: "cuja saliência seja inferior a 5 mm" is read with all the elements listed, not only the inset ones;
  otherwise everything that is part of the bumper would escape n.º 2, and n.º 5 presupposes the 5 mm.
* 115 n.º 3: "podem ser aceites" is encoded as the conditions under which the handle is acceptable.
* 119 n.º 1 "quer ... quer" is read as a limit with respect to both projections.

## Findings
* 87 n.º 5 / n.º 8 (`n5_contra_n8`): depends on the reading. For a headlamp approved only for the
  passing beam, n.º 5 asks for «as prescrições dos n.os 10 a 12 do presente artigo e dos n.os 1 e 2
  do artigo 88.º», and n.º 8 says that the latter «não é aplicável» to it.
  - the two numbers rule the same lamp: one requires the values of the driving beam and the other
    does not;
  - n.º 8 is the special rule for these lamps and prevails; and art. 88 n.º 1 only addresses lamps
    «concebidos para emitir um feixe de estrada e um feixe de cruzamento» and those «que apenas
    emitam um feixe de estrada», so the reference in n.º 5 asks nothing of a lamp with the passing
    beam only. No defect.
* 87 n.º 4 c): for left-hand traffic the points are "75L e 50R", on different sides of vv; the twin rule 79 n.º 4 d)
  has "75L e 50L" (`espelho_79`, `espelho_87_falha`).
* 91 c) refers to the measuring points "especificados n.º 7 do artigo 87.º", which is about
  realignment and has none (`remissao_91c_vazia`). The text does not say which provision is meant:
  c) is about the driving beam ("feixe de estrada"), whose photometric values are in artigo 88.º n.º
  2 (anexo LXXVII n.º 9), while n.os 10 to 12 of artigo 87.º concern the passing beam.
* 82 c) / f) and 91 c) / f) (`alinea_c_inutil`): depends on the reading. c) sets conditions, «para o
  feixe de estrada», for which «não se toma em consideração a marca de referência»; f) says «A marca
  de referência não é tomada em consideração».
  - f) is general: the mark is always disregarded, and c) has no use;
  - c) rules the driving beam and f) what is left, the passing beam. No defect.

## Left out
The table of 85 and the annexes; how artigos 127 and 128 test the mirrors; the content of artigo 88 beyond its use here.
-/

namespace Law.Acts.DL_86_A_2010.P002

/-- Length in micrometres. -/
abbrev um (n : Nat) : Nat := n
/-- `n` millimetres, in micrometres. -/
abbrev mm (n : Nat) : Nat := n * 1000
/-- `n` square millimetres, in square micrometres. -/
abbrev mm2 (n : Nat) : Nat := n * 1000000
/-- `n` lux, in millilux. -/
abbrev lux (n : Nat) : Nat := n * 1000

/-! ## Headlamps: common notions -/

/-- A row of a photometric table: minimum and maximum illumination (millilux), each possibly absent. -/
structure Limite where
  min : Option Nat
  max : Option Nat

/-- The value `e` respects the limits, with tolerance `tol` (millilux) on both sides. -/
def Limite.ok (l : Limite) (tol e : Nat) : Prop :=
  (∀ m, l.min = some m → m ≤ e + tol) ∧ (∀ M, l.max = some M → e ≤ M + tol)

/-! ## Art. 80 — driving beam -/

/-- Measurement of a driving beam on the panel at 25 m: `E x` is the illumination (millilux) on the line hh at the signed
distance `x` (µm) from HV, `Em` the maximum on the panel. -/
structure FeixeEstrada where
  E : Int → Nat
  Em : Nat
  /-- same aiming of the lamp as for the passing-beam measurements -/
  mesmaRegulacao : Bool
  /-- side (µm) of the smallest square that contains the useful surface of the photoreceptor -/
  ladoReceptor : Nat

/-- HV inside the contour of 90 % of the maximum. -/
def hvDentroIsolux (f : FeixeEstrada) : Prop := 9 * f.Em ≤ 10 * f.E 0
/-- HV exactly on the contour of 90 % of the maximum (literal reading of "na isolux"). -/
def hvSobreIsolux (f : FeixeEstrada) : Prop := 9 * f.Em = 10 * f.E 0

/-- Source: DL 86-A/2010 [anexo] art. 80 n.os 1 a 3 (vigor 1900-01-01). The driving beam is measured with the aiming used
for the passing beam and a receptor that fits in a 65 mm square; the maximum is 32 to 240 lux, HV is in the 90 %
isolux, and on hh there are at least 16 lux up to 1,125 m and 4 lux up to 2,25 m on each side of HV. -/
def conforme80 (f : FeixeEstrada) : Prop :=
  f.mesmaRegulacao = true ∧ f.ladoReceptor ≤ mm 65 ∧ (∀ x, f.E x ≤ f.Em) ∧
  hvDentroIsolux f ∧ lux 32 ≤ f.Em ∧ f.Em ≤ lux 240 ∧
  (∀ x : Int, x.natAbs ≤ mm 1125 → lux 16 ≤ f.E x) ∧
  (∀ x : Int, x.natAbs ≤ mm 2250 → lux 4 ≤ f.E x)

/-- A compliant beam gives at least 28,8 lux at HV itself, well above the 16 lux that alínea b) asks for around it. -/
theorem hv_minimo (f : FeixeEstrada) (h : conforme80 f) : 28800 ≤ f.E 0 := by
  obtain ⟨_, _, _, h90, hmin, _⟩ := h
  simp only [hvDentroIsolux, lux] at *
  omega

/-- The two readings of "na isolux 90 %" differ exactly when HV receives more than 90 % of the maximum; the literal
one would reject a beam whose maximum is at HV. -/
theorem isolux_leituras (f : FeixeEstrada) :
    ((hvDentroIsolux f ∧ ¬ hvSobreIsolux f) ↔ 9 * f.Em < 10 * f.E 0) ∧
    (0 < f.Em → f.E 0 = f.Em → hvDentroIsolux f ∧ ¬ hvSobreIsolux f) := by
  simp only [hvDentroIsolux, hvSobreIsolux]
  constructor
  · omega
  · intro _ h
    rw [h]
    omega

/-! ## Arts. 81 and 90 — standard headlamp -/

/-- The value produced with a standard lamp is at most 90 % of the maximum and at least 120 % of the minimum. -/
def margemPadrao (l : Limite) (e : Nat) : Prop :=
  (∀ m, l.min = some m → 120 * m ≤ 100 * e) ∧ (∀ M, l.max = some M → 100 * e ≤ 90 * M)

/-- `homologado`: meets the approval requirements of the preceding articles. `pontos`: each point or zone of the table
for the passing beam, with the value measured with a standard lamp. -/
structure CandidatoPadrao where
  homologado : Bool
  diametroEfectivo : Nat
  pontos : List (Limite × Nat)

/-- Source: DL 86-A/2010 [anexo] art. 81 (vigor 1900-01-01). Standard headlamp: approved, effective diameter of at least
160 mm, and values between 120 % of the minima and 90 % of the maxima of the table of artigo 79 n.º 8. -/
def farolPadrao81 (f : CandidatoPadrao) : Prop :=
  f.homologado = true ∧ mm 160 ≤ f.diametroEfectivo ∧ ∀ p ∈ f.pontos, margemPadrao p.1 p.2

/-- Source: DL 86-A/2010 [anexo] art. 90 (vigor 1900-01-01). Standard (reference) headlamp of subsecção IV: the same
conditions, with the table of artigo 87 n.º 10 (quadro II of anexo XX-A). -/
def farolPadrao90 (f : CandidatoPadrao) : Prop :=
  f.homologado = true ∧ mm 160 ≤ f.diametroEfectivo ∧ ∀ p ∈ f.pontos, margemPadrao p.1 p.2

/-- The margins narrow the interval, never widen it: every standard value respects the table without tolerance. -/
theorem margem_implica_limite (l : Limite) (e : Nat) (h : margemPadrao l e) : l.ok 0 e := by
  refine ⟨fun m hm => ?_, fun M hM => ?_⟩
  · have := h.1 m hm; omega
  · have := h.2 M hM; omega

/-- At a point with both limits, no lamp can be standard unless the maximum is at least 4/3 of the minimum. -/
theorem margem_exige_quatro_tercos (m M e : Nat) (h : margemPadrao ⟨some m, some M⟩ e) : 4 * m ≤ 3 * M := by
  have h1 := h.1 m rfl
  have h2 := h.2 M rfl
  omega

/-! ## Arts. 82 and 91 — inspections of production -/

/-- Where alínea a) allows a deviation. -/
inductive PontoDesvio | b50 | zonaIII
  deriving DecidableEq
/-- The two tiers of alínea a), named by their percentage. -/
inductive Escalao | vinte | trinta
  deriving DecidableEq

def Escalao.pct : Escalao → Nat
  | .vinte => 20
  | .trinta => 30

/-- Maximum deviation (millilux) of alínea a). -/
def desvioMaximo : PontoDesvio → Escalao → Nat
  | .b50, .vinte => 200
  | .b50, .trinta => 300
  | .zonaIII, .vinte => 300
  | .zonaIII, .trinta => 450

/-- The equivalences between lux and percentage fix one base per place, the same for both tiers: 1 lux at B 50L and
1,5 lux in zone III. -/
theorem desvio_base (t : Escalao) :
    desvioMaximo .b50 t * 100 = t.pct * lux 1 ∧ desvioMaximo .zonaIII t * 100 = t.pct * 1500 := by
  cases t <;> decide

/-- Position on the panel in µm: `x` along hh, `y` upwards. -/
structure Pt where
  x : Int
  y : Int

/-- `p` is inside the circle of 15 cm radius around `c`. -/
def noCirculo (c p : Pt) : Prop := (p.x - c.x) * (p.x - c.x) + (p.y - c.y) * (p.y - c.y) ≤ 150000 * 150000

/-- What the inspection of a lamp needs: limits and positions come from the annexes. -/
structure Inspeccao where
  /-- illumination on the panel (millilux) with the passing beam, for a lateral displacement of the axis in minutes -/
  E : Int → Pt → Nat
  hv : Pt
  limHV : Limite
  b50 : Pt
  limB50 : Limite
  /-- 75R (or L), 50R (or L), 25R and 25L -/
  outros : List (Pt × Limite)
  zonaIV : Pt → Bool
  limIV : Limite
  /-- height of the line 25R-25L -/
  linha25 : Int
  /-- unfavourable deviation measured at B 50L (or R) and in zone III -/
  desvio : Int → PontoDesvio → Nat
  defeitoEvidente : Bool

/-- Alínea a): deviations within the maximum of tier `t`. -/
def alineaA (i : Inspeccao) (t : Escalao) (d : Int) : Prop := ∀ p, i.desvio d p ≤ desvioMaximo p t

/-- Alínea b): HV within 0,2 lux; at least one point of each circle of 15 cm (0,1 lux of tolerance around B 50L only);
and the whole of zone IV that is not more than 22,5 cm above the line 25R-25L. -/
def alineaB (i : Inspeccao) (d : Int) : Prop :=
  i.limHV.ok 200 (i.E d i.hv) ∧
  (∃ p, noCirculo i.b50 p ∧ i.limB50.ok 100 (i.E d p)) ∧
  (∀ c ∈ i.outros, ∃ p, noCirculo c.1 p ∧ c.2.ok 0 (i.E d p)) ∧
  (∀ p, i.zonaIV p = true → p.y ≤ i.linha25 + 225000 → i.limIV.ok 0 (i.E d p))

/-- Alíneas a), b) and d): the lamp passes as aimed, or after a lateral displacement of the axis of at most 1º (60'). -/
def satisfazInspeccao (i : Inspeccao) (t : Escalao) : Prop :=
  (alineaA i t 0 ∧ alineaB i 0) ∨ ∃ d : Int, d.natAbs ≤ 60 ∧ alineaA i t d ∧ alineaB i d

/-- Driving-beam data for alínea c): `pontos` are limits and values at the specified measuring points. -/
structure EstradaC where
  ehv : Nat
  emax : Nat
  pontos : List (Limite × Nat)

/-- Alínea c): HV inside the 0,75 Emax isolux and every value at the specified points within +20 % of the maxima and
-20 % of the minima. -/
def condicaoC (e : EstradaC) : Prop :=
  3 * e.emax ≤ 4 * e.ehv ∧
  ∀ p ∈ e.pontos, (∀ m, p.1.min = some m → 80 * m ≤ 100 * p.2) ∧ (∀ M, p.1.max = some M → 100 * p.2 ≤ 120 * M)

/-- The reference mark is disregarded: by alínea c) when its condition holds, by alínea f) always (`comF`: alínea f) is
applied). -/
def marcaDesconsiderada (comF : Bool) (e : EstradaC) : Prop := comF = true ∨ condicaoC e

/-- Source: DL 86-A/2010 [anexo] art. 82 a) a f) (vigor 1900-01-01). Inspection of production: lamps with evident defects
are left out; the others must meet the deviations of a) and the values of b), possibly after a realignment of up
to 1º. c) and f), on the reference mark, are `marcaDesconsiderada`; the points of c) are those of artigo 79 n.º 8. -/
def inspeccao82 (t : Escalao) (amostra : List Inspeccao) : Prop :=
  ∀ i ∈ amostra, i.defeitoEvidente = false → satisfazInspeccao i t

/-- Source: DL 86-A/2010 [anexo] art. 91 a) a f) (vigor 1900-01-01). The same inspection for the lamps of subsecção IV;
in c) the points are said to be those of artigo 87 n.º 7 (see `pontosDoNumero`). -/
def inspeccao91 (t : Escalao) (amostra : List Inspeccao) : Prop :=
  ∀ i ∈ amostra, i.defeitoEvidente = false → satisfazInspeccao i t

/-- FINDING that depends on the reading (82 and 91, c) and f)): if f) («A marca de referência não é
tomada em consideração») is general, the mark is disregarded whether or not the conditions of c) are
met; without f), it would depend on them. No defect if c) rules the driving beam and f) the rest. -/
theorem alinea_c_inutil (e : EstradaC) :
    marcaDesconsiderada true e ∧ (marcaDesconsiderada false e ↔ condicaoC e) := by
  simp [marcaDesconsiderada]

/-! ## Art. 86 — illumination: test conditions -/

/-- A 12 V lamp used to examine a headlamp. -/
structure LampadaPadrao where
  tensaoNominal : Nat
  /-- voltage at the terminals during the test, any unit common with the table -/
  tensaoEnsaio : Nat
  /-- filament position as in the data sheet of secção IV -/
  filamentosConformes : Bool
  /-- bulb without reflection or refraction that harms the light distribution -/
  ampolaConforme : Bool
  /-- the headlamp meets the photometric requirements with this lamp -/
  cumpreFotometria : Bool

structure Exame86 where
  /-- distance of the panel in front of the lamp, µm -/
  distanciaPainel : Nat
  painelVerticalPerpendicular : Bool
  lampadas : List LampadaPadrao
  /-- n.º 1: with suitable lamps, adequate light without glare (passing beam) and good light (driving beam) -/
  concepcaoAdequada : Bool

def LampadaPadrao.valida (tensaoQuadro : Nat) (l : LampadaPadrao) : Prop :=
  l.tensaoNominal = 12 ∧ l.tensaoEnsaio = tensaoQuadro ∧ l.filamentosConformes = true ∧ l.ampolaConforme = true

/-- Source: DL 86-A/2010 [anexo] art. 86 n.os 1 a 6 (vigor 1900-01-01). The examination uses a vertical panel 25 m ahead
and 12 V standard lamps at the voltage of anexo XX-A n.º 2 (`tensaoQuadro`); the headlamp is acceptable if the
photometric requirements are met with at least one of those lamps. -/
def aceitavel86 (tensaoQuadro : Nat) (e : Exame86) : Prop :=
  e.concepcaoAdequada = true ∧ e.distanciaPainel = mm 25000 ∧ e.painelVerticalPerpendicular = true ∧
  ∃ l ∈ e.lampadas, l.valida tensaoQuadro ∧ l.cumpreFotometria = true

/-- Trying more lamps can only help: failures with other lamps do not count against the headlamp. -/
theorem mais_lampadas (tq : Nat) (e : Exame86) (ls : List LampadaPadrao) (h : aceitavel86 tq e) :
    aceitavel86 tq { e with lampadas := e.lampadas ++ ls } := by
  obtain ⟨h1, h2, h3, l, hl, hv⟩ := h
  exact ⟨h1, h2, h3, l, List.mem_append_left _ hl, hv⟩

/-! ## Art. 87 — passing beam -/

/-- Side of the panel, also used for the side of the traffic. -/
inductive Lado | direita | esquerda
  deriving DecidableEq

def Lado.oposto : Lado → Lado
  | .direita => .esquerda
  | .esquerda => .direita

/-- Aiming of the lamp: lateral displacement of the axis in minutes of arc (0 = aimed as in n.º 4) and height (µm,
relative to hh) of the horizontal part of the cut-off. -/
structure Alinhamento where
  lateral : Int
  horizontal : Int

/-- n.º 4 b): horizontal part 25 cm below hh, no lateral displacement. -/
def alinhamentoInicial : Alinhamento := ⟨0, -250000⟩

/-- The point (x, y), x ≥ 0 towards the traffic side, is not above the line HV H1 H4 (45º, then 25 cm above hh). -/
def abaixoDaQuebrada (x y : Int) : Prop := y ≤ x ∧ y ≤ 250000

/-- The point (x, y), x ≥ 0, is not above the line HV H3 at 15º: y ≤ (2 - √3)·x, that is √3·x ≤ 2x - y. -/
def abaixoDe15 (x y : Int) : Prop := 0 ≤ 2 * x - y ∧ 3 * (x * x) ≤ (2 * x - y) * (2 * x - y)

/-- Source: DL 86-A/2010 [anexo] art. 87 n.º 2 (vigor 1900-01-01). Shape of the cut-off `y`, with x positive on the side
of the traffic: a horizontal line on the opposite side; on the traffic side, wholly under the broken line
HV H1 H4 or wholly under the line HV H3 at 15º. -/
def recorteConforme (y : Int → Int) : Prop :=
  (∀ x x', x < 0 → x' < 0 → y x = y x') ∧
  ((∀ x, 0 ≤ x → abaixoDaQuebrada x (y x)) ∨ (∀ x, 0 ≤ x → abaixoDe15 x (y x)))

/-- Source: DL 86-A/2010 [anexo] art. 87 n.º 3 (vigor 1900-01-01). The forbidden combination: the cut-off goes above HV H2
(the 15º line, before it reaches 25 cm) and also above H2 H4 (the horizontal at 25 cm, after that). -/
def combinacaoProibida (y : Int → Int) : Prop :=
  (∃ x, 0 ≤ x ∧ ¬ abaixoDe15 x (y x)) ∧ (∃ x, 0 ≤ x ∧ 250000 < y x)

/-- n.º 3 adds nothing to a "ou ... ou" read as a choice for the whole cut-off: n.º 2 already excludes it. -/
theorem n3_decorre_de_n2 (y : Int → Int) (h : recorteConforme y) : ¬ combinacaoProibida y := by
  rintro ⟨⟨x, hx, h15⟩, ⟨x', hx', h25⟩⟩
  rcases h.2 with hq | hl
  · have := (hq x' hx').2
    omega
  · exact h15 (hl x hx)

/-- n.º 3 is needed against the reading in which each point may choose its line: this cut-off respects one of the two
lines at every point, and is the forbidden combination. -/
def recorteMisto (x : Int) : Int := if x = 100000 then 100000 else if x = 2000000 then 400000 else -250000

theorem ponto_a_ponto_seria_mais_largo :
    (∀ x, 0 ≤ x → abaixoDaQuebrada x (recorteMisto x) ∨ abaixoDe15 x (recorteMisto x)) ∧
    combinacaoProibida recorteMisto ∧ ¬ recorteConforme recorteMisto := by
  have hc : combinacaoProibida recorteMisto :=
    ⟨⟨100000, by decide, by simp [abaixoDe15, recorteMisto]⟩, ⟨2000000, by decide, by simp [recorteMisto]⟩⟩
  refine ⟨fun x hx => ?_, hc, fun h => n3_decorre_de_n2 _ h hc⟩
  by_cases h1 : x = 100000
  · subst h1; left; simp [abaixoDaQuebrada, recorteMisto]
  by_cases h2 : x = 2000000
  · subst h2; right; simp [abaixoDe15, recorteMisto]
  · left
    simp only [abaixoDaQuebrada, recorteMisto, h1, h2, if_false]
    omega

/-- Measuring points named by angle class and side. -/
inductive PontoLat | p75 (l : Lado) | p50 (l : Lado)
  deriving DecidableEq

def PontoLat.espelho : PontoLat → PontoLat
  | .p75 l => .p75 l.oposto
  | .p50 l => .p50 l.oposto

/-- Source: DL 86-A/2010 [anexo] art. 87 n.º 4 c), final part (vigor 1900-01-01). Points whose illumination guides the
lateral aiming when the elbow cannot be used, for each side of traffic, as printed. -/
def pontosRegulacao87 : Lado → List PontoLat
  | .direita => [.p75 .direita, .p50 .direita]
  | .esquerda => [.p75 .esquerda, .p50 .direita]

/-- The same points in the twin rule for the lamps of subsecção III (artigo 79 n.º 4 d), not part of this batch). -/
def pontosRegulacao79 : Lado → List PontoLat
  | .direita => [.p75 .direita, .p50 .direita]
  | .esquerda => [.p75 .esquerda, .p50 .esquerda]

/-- In artigo 79 the points for one side of traffic are the mirror image of those for the other. -/
theorem espelho_79 (t : Lado) : pontosRegulacao79 t.oposto = (pontosRegulacao79 t).map PontoLat.espelho := by
  cases t <;> decide

/-- FINDING (87 n.º 4 c)): "75L e 50R para a circulação pela esquerda" is not the mirror image of "75R e 50R, para a
circulação pela direita"; the two articles agree for right-hand traffic and differ for left-hand traffic. -/
theorem espelho_87_falha :
    pontosRegulacao87 .esquerda ≠ (pontosRegulacao87 .direita).map PontoLat.espelho ∧
    pontosRegulacao87 .direita = pontosRegulacao79 .direita ∧
    pontosRegulacao87 .esquerda ≠ pontosRegulacao79 .esquerda := by decide

/-- How the lamp was first aimed. -/
structure Regulacao where
  /-- approval asked only for the passing beam -/
  soCruzamento : Bool
  /-- focal axis diverging considerably from the general direction of the beam -/
  eixoDiverge : Bool
  cotoveloNitido : Bool
  cotoveloSobreVV : Bool
  /-- lateral aiming that best meets the requirements at `pontosRegulacao87` -/
  melhorNosPontos : Lado → Bool
  /-- extent of the cut-off that the test panel allows to examine on each side of vv, minutes of arc -/
  extensaoPainel : Nat

/-- Source: DL 86-A/2010 [anexo] art. 87 n.º 4 (vigor 1900-01-01). Initial aiming for traffic on side `t`: cut-off
horizontal on the opposite half, 25 cm below hh; panel wide enough for 5º on each side of vv; elbow on vv, or,
if the axis of a lamp for passing beam only diverges considerably or there is no clear elbow, lateral
aiming by the illumination at the points of `pontosRegulacao87`. `y` is the cut-off, x positive on side `t`. -/
def alinhado (t : Lado) (r : Regulacao) (y : Int → Int) : Prop :=
  (∀ x, x < 0 → y x = -250000) ∧ 300 ≤ r.extensaoPainel ∧
  (if (r.soCruzamento && r.eixoDiverge) || !r.cotoveloNitido then r.melhorNosPontos t = true
   else r.cotoveloSobreVV = true)

/-- Zones of the panel. -/
inductive Zona | I | II | III | IV

/-- Values of the passing beam on the panel: the rows of quadro II with the value measured, harmful lateral variations per
zone, and the points 1 to 8 of figure C (millilux). -/
structure MedicaoCruzamento where
  quadroII : List (Limite × Nat)
  variacaoPrejudicial : Zona → Bool
  figuraC : Nat → Nat

/-- Source: DL 86-A/2010 [anexo] art. 87 n.os 10 a 12 (vigor 1900-01-01). Photometric requirements of the passing beam:
the limits of quadro II; no harmful lateral variation in zones I to IV; at figure C, 0,1 to 0,7 lux at points 1,
2, 3 and 7 and 0,2 to 0,7 lux at points 4, 5, 6 and 8. -/
def cumpre10a12 (m : MedicaoCruzamento) : Prop :=
  (∀ p ∈ m.quadroII, p.1.ok 0 p.2) ∧ (∀ z, m.variacaoPrejudicial z = false) ∧
  (∀ n ∈ [1, 2, 3, 7], 100 ≤ m.figuraC n ∧ m.figuraC n ≤ 700) ∧
  (∀ n ∈ [4, 5, 6, 8], 200 ≤ m.figuraC n ∧ m.figuraC n ≤ 700)

/-- A headlamp under test: results for each aiming. -/
structure Farol87 where
  soCruzamento : Bool
  cruzamento : Alinhamento → MedicaoCruzamento
  /-- meets n.os 1 and 2 of artigo 88 (driving beam) -/
  cumpre88 : Alinhamento → Bool

/-- Source: DL 86-A/2010 [anexo] art. 87 n.º 8 (vigor 1900-01-01). What is required at aiming `a`: n.os 10 to 12 and, except
for lamps meant only for the passing beam, n.os 1 and 2 of artigo 88. -/
def exigido (f : Farol87) (a : Alinhamento) : Prop :=
  cumpre10a12 (f.cruzamento a) ∧ (f.soCruzamento = false → f.cumpre88 a = true)

/-- Source: DL 86-A/2010 [anexo] art. 87 n.º 5 (vigor 1900-01-01). The letter of n.º 5: even a lamp approved only for the
passing beam has to meet n.os 10 to 12 and also n.os 1 and 2 of artigo 88. -/
def exigidoLetraN5 (f : Farol87) (a : Alinhamento) : Prop :=
  cumpre10a12 (f.cruzamento a) ∧ f.cumpre88 a = true

/-- Source: DL 86-A/2010 [anexo] art. 87 n.os 6 e 7 (vigor 1900-01-01). Realignments allowed: at most 1º (44 cm on the
panel) to either side, and any vertical change that leaves the horizontal part of the cut-off not above hh. -/
def realinhamentoPermitido (a : Alinhamento) : Prop := a.lateral.natAbs ≤ 60 ∧ a.horizontal ≤ 0

/-- Source: DL 86-A/2010 [anexo] art. 87 n.os 5 a 8 (vigor 1900-01-01). The lamp passes if it meets what is required
(`req`) as initially aimed or, failing that, at some permitted realignment. -/
def aprovado (req : Farol87 → Alinhamento → Prop) (f : Farol87) : Prop :=
  req f alinhamentoInicial ∨ ∃ a, realinhamentoPermitido a ∧ req f a

/-- Source: DL 86-A/2010 [anexo] art. 87 n.os 1 a 13 (vigor 1900-01-01). Whole rule for the sides of traffic `lados` that the
lamp is designed for (both of them, each in its own position, under n.º 13): a cut-off sharp enough for aiming, of
the permitted shape, initial aiming as in n.º 4, and the values, as aimed or after a permitted realignment. -/
def conforme87 (lados : List Lado) (nitido : Lado → Bool) (r : Lado → Regulacao) (y : Lado → Int → Int)
    (f : Lado → Farol87) : Prop :=
  ∀ t ∈ lados, nitido t = true ∧ recorteConforme (y t) ∧ ¬ combinacaoProibida (y t) ∧ alinhado t (r t) (y t) ∧
    (r t).soCruzamento = (f t).soCruzamento ∧ aprovado exigido (f t)

/-- The "or else" of n.º 6 is a single search: the initial aiming is itself within the permitted realignments. -/
theorem aprovado_iff (req : Farol87 → Alinhamento → Prop) (f : Farol87) :
    aprovado req f ↔ ∃ a, realinhamentoPermitido a ∧ req f a := by
  constructor
  · rintro (h | h)
    · exact ⟨alinhamentoInicial, by simp [realinhamentoPermitido, alinhamentoInicial], h⟩
    · exact h
  · exact Or.inr

/-- FINDING that depends on the reading (87 n.º 5 / n.º 8). n.º 5: "se a homologação tiver sido
pedida apenas para o feixe de cruzamento, o farol só tem de satisfazer as prescrições dos n.os 10 a
12 ... e dos n.os 1 e 2 do artigo 88.º"; n.º 8: the latter "não é aplicável aos faróis destinados a
satisfazer os requisitos ... apenas no que se refere ao feixe de cruzamento". For every lamp with
both beams the two agree; for a lamp with the passing beam only they differ exactly when the passing
beam is right and the driving-beam requirements are not met. Such a lamp, if it never meets them,
passes under n.º 8 and fails under n.º 5. No defect if n.º 8 prevails as the special rule, or if
art. 88 asks nothing of such a lamp. -/
theorem n5_contra_n8 (f : Farol87) :
    (f.soCruzamento = false → ∀ a, (exigido f a ↔ exigidoLetraN5 f a)) ∧
    (f.soCruzamento = true → ∀ a, ((exigido f a ∧ ¬ exigidoLetraN5 f a) ↔
      (cumpre10a12 (f.cruzamento a) ∧ f.cumpre88 a = false))) ∧
    (f.soCruzamento = true → (∀ a, f.cumpre88 a = false) → cumpre10a12 (f.cruzamento alinhamentoInicial) →
      aprovado exigido f ∧ ¬ aprovado exigidoLetraN5 f) := by
  refine ⟨fun h a => by simp [exigido, exigidoLetraN5, h], fun h a => ?_, fun h hn hc => ⟨?_, ?_⟩⟩
  · simp only [exigido, exigidoLetraN5, h]
    cases f.cumpre88 a <;> simp
  · exact Or.inl ⟨hc, by simp [h]⟩
  · rintro (⟨_, h'⟩ | ⟨a, _, _, h'⟩) <;> simp [hn] at h'

/-- Measuring points with values that paragraph `n` of artigo 87 specifies: n.º 10 those of quadro II (`quadro`), n.º 12
those of figure C (`figura`), the other paragraphs none. -/
def pontosDoNumero (quadro figura : List (Limite × Nat)) (n : Nat) : List (Limite × Nat) :=
  if n = 10 then quadro else if n = 12 then figura else []

/-- FINDING (91 c)): the points are said to be "especificados n.º 7 do artigo 87.º", and n.º 7 is
about realignment. It specifies no measuring point, so in this model (`pontosDoNumero` gives none
for n.º 7) the reference read literally leaves only the position of HV in the condition. This is
the effect of the reference as printed, not the rule: art. 88 n.º 2 is another provision it may
mean, as the header says. -/
theorem remissao_91c_vazia (quadro figura : List (Limite × Nat)) (ehv emax : Nat) :
    condicaoC ⟨ehv, emax, pontosDoNumero quadro figura 7⟩ ↔ 3 * emax ≤ 4 * ehv := by
  simp [condicaoC, pontosDoNumero]

/-! ## Arts. 100, 102 and 103 — exterior projections of two-wheelers -/

/-- The two sections of chapter IV. -/
inductive Seccao | I | II
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 100 n.º 7 (vigor 1900-01-01). Two-wheelers with a structure or panels around the
rider or passengers or covering components: the authority may, after consulting the manufacturer and on an assessment
of the worst case, apply section I or II to the whole or a part; otherwise section I applies. `escolha` is
what it decided for the part in question, if anything. -/
def seccaoAplicavel (comPaineis fabricanteConsultado casoMaisDesfavoravel : Bool) (escolha : Option Seccao) : Seccao :=
  if comPaineis && fabricanteConsultado && casoMaisDesfavoravel then escolha.getD .I else .I

structure Parte2R where
  /-- sharp, cutting or projecting part that may increase the risk or gravity of injuries -/
  perigosa : Bool
  /-- other road users may come into contact with it -/
  contactavel : Bool
  /-- projection made of, or covered with, rubber or soft plastic -/
  borrachaOuPlasticoMole : Bool
  shoreA : Nat
  entreCarroLateralEMotociclo : Bool
  pedalDeCiclomotor : Bool

/-- Source: DL 86-A/2010 [anexo] art. 100 n.º 3 (vigor 1900-01-01). A projection made of or covered with rubber or soft
plastic of hardness below 60 shore A counts as complying with artigos 102 and 103. -/
def isentaPorDureza (p : Parte2R) : Prop := p.borrachaOuPlasticoMole = true ∧ p.shoreA < 60

/-- Source: DL 86-A/2010 [anexo] art. 100 n.os 1 a 6 (vigor 1900-01-01). No dangerous part; the parts that others may touch
comply with artigos 102 and 103 (`criterios`) unless soft or in the space between sidecar and motorcycle. The
pedals of a moped may miss any of this if the manufacturer tells the authority which measures ensure safety. -/
def conforme100 (p : Parte2R) (criterios : Prop) (fabricanteIndicaMedidas : Bool) : Prop :=
  (p.perigosa = false ∧
    (p.contactavel = true → p.entreCarroLateralEMotociclo = true ∨ isentaPorDureza p ∨ criterios)) ∨
  (p.pedalDeCiclomotor = true ∧ fabricanteIndicaMedidas = true)

inductive Grupo | um | dois
  deriving DecidableEq

/-- Parts covered by artigo 102; lengths in µm. `rExt` is the radius of the edges at the end of the stem. -/
inductive Forma
  | chapa (rCantos rBordos : Nat)
  | haste (diametro comprimento rExt : Nat)

/-- The minimum criteria of 102 n.º 2, before the exemptions. -/
def criterios102 : Grupo → Forma → Prop
  | .um, .chapa rc rb => um 3000 ≤ rc ∧ um 500 ≤ rb
  | .um, .haste d _ r => mm 10 ≤ d ∧ mm 2 ≤ r
  | .dois, .chapa rc rb => mm 2 ≤ rc ∧ mm 2 ≤ rb
  | .dois, .haste d c r => if d < mm 20 then 2 * c < d else mm 2 ≤ r

/-- Source: DL 86-A/2010 [anexo] art. 102 n.os 1 e 2 (vigor 1900-01-01). Plates and stems, by group: group 1, plate corners
3 mm and edges 0,5 mm, stems 10 mm thick with end edges of 2 mm; group 2, plate corners and edges 2 mm, stems
under 20 mm shorter than half their diameter, others with end edges of 2 mm. Not for the parts that artigo 103
regulates nor for the soft projections of artigo 100 n.º 3. -/
def conforme102 (p : Parte2R) (reguladaPelo103 : Bool) (g : Grupo) (f : Forma) : Prop :=
  reguladaPelo103 = true ∨ isentaPorDureza p ∨ criterios102 g f

/-- Cliff at 20 mm for stems of group 2: just below it the length is all that counts, and rounding the end does not help;
from 20 mm on the length is free and only the rounding counts. -/
theorem haste_grupo2_degrau (c r : Nat) :
    (mm 10 ≤ c → ¬ criterios102 .dois (.haste 19999 c r)) ∧
    (c < um 9999 → criterios102 .dois (.haste 19999 c 0)) ∧
    (mm 2 ≤ r → criterios102 .dois (.haste (mm 20) c r)) := by
  simp only [criterios102, mm, um]
  refine ⟨?_, ?_, ?_⟩ <;> intro h <;> simp <;> omega

/-- Neither group is the stricter one: a plate with 2 mm everywhere passes only in group 2, one with 3 mm corners and
0,5 mm edges only in group 1. -/
theorem grupos_incomparaveis :
    (criterios102 .dois (.chapa (mm 2) (mm 2)) ∧ ¬ criterios102 .um (.chapa (mm 2) (mm 2))) ∧
    (criterios102 .um (.chapa (mm 3) (um 500)) ∧ ¬ criterios102 .dois (.chapa (mm 3) (um 500))) := by
  simp only [criterios102, mm, um]
  omega

/-- Parts covered by artigo 103; lengths in µm. -/
inductive Parte103
  /-- upper edge of windscreen or fairing -/
  | paraBrisas (r : Nat) (recobertoConforme100n3 : Bool)
  /-- clutch and brake hand levers, measured in the non-operated position -/
  | alavanca (sensivelmenteEsferica : Bool) (rExtremidade rBordos : Nat)
  /-- leading edge of the front mudguard -/
  | guardaLamas (r : Nat)
  /-- cap on top of the fuel tank that the rider may hit -/
  | tampao (atingivel : Bool) (saliencia : Nat) (ligacoesNiveladasOuEsfericas outrasMedidas : Bool)
      (possivelRespeitar15 : Bool)
  | chave (castaoProtector rebativel rente : Bool)

/-- The requirements of 103, before the exemption of 100 n.º 3. -/
def requisitos103 : Parte103 → Prop
  | .paraBrisas r rec => mm 2 ≤ r ∨ rec = true
  | .alavanca esf re rb => esf = true ∧ mm 7 ≤ re ∧ mm 2 ≤ rb
  | .guardaLamas r => mm 2 ≤ r
  | .tampao ating s lig outras poss =>
      ating = true → lig = true ∧ (s ≤ mm 15 ∨ (poss = false ∧ outras = true))
  | .chave cast reb rente => cast = true ∨ reb = true ∨ rente = true

/-- Source: DL 86-A/2010 [anexo] art. 103 n.os 1 a 5 (vigor 1900-01-01). Special parts: windscreen edge 2 mm or covered;
levers with a nearly spherical end of 7 mm and edges of 2 mm; front mudguard edge 2 mm; fuel cap at most 15 mm
above the surface at its rear edge, or other measures if that cannot be met; ignition key with a protective head
unless folding or flush. Soft projections of artigo 100 n.º 3 count as complying. -/
def conforme103 (p : Parte2R) (q : Parte103) : Prop := isentaPorDureza p ∨ requisitos103 q

/-! ## Art. 107 — section II: scope and soft projections -/

/-- Lower limit chosen by the manufacturer. -/
inductive LimiteInferior | planoReferencia | linhaPlataforma
  deriving DecidableEq

/-- Height of the plane of reference (artigo 106 e)): the lower of the front-wheel centre and 50 cm above the ground. -/
def planoReferencia (centroRodaFrente : Nat) : Nat := min centroRodaFrente (mm 500)

/-- A part of the exterior surface, with the vehicle unladen and its openings closed. -/
structure ParteExterior where
  altura : Nat
  /-- can be touched, in static conditions, by a sphere of 100 mm diameter -/
  tocavelPorEsfera100 : Bool
  /-- between the vertical plane tangent to the exterior surface and the parallel one 80 mm further in -/
  nosPrimeiros80 : Bool

/-- Source: DL 86-A/2010 [anexo] art. 107 n.º 1 (vigor 1900-01-01). Parts excluded: those more than 2 m above the ground or
under the lower limit (`hPlano` or `hPlataforma`, at the manufacturer's choice), and those that a 100 mm sphere
cannot touch. If the limit is the plane of reference, the parts under it within the outer 80 mm stay in. -/
def excluida107 (esc : LimiteInferior) (hPlano hPlataforma : Nat) (p : ParteExterior) : Prop :=
  mm 2000 < p.altura ∨ p.tocavelPorEsfera100 = false ∨
  (match esc with
   | .planoReferencia => p.altura < hPlano ∧ p.nosPrimeiros80 = false
   | .linhaPlataforma => p.altura < hPlataforma)

/-- When the two limits are at the same height, the choice still matters: the plane of reference keeps in exactly the
touchable parts under it within the outer 80 mm, which the floor line leaves out. -/
theorem escolha_do_limite (h : Nat) (hh : h ≤ mm 2000) (p : ParteExterior) :
    (excluida107 .linhaPlataforma h h p ∧ ¬ excluida107 .planoReferencia h h p) ↔
      (p.altura < h ∧ p.nosPrimeiros80 = true ∧ p.tocavelPorEsfera100 = true) := by
  obtain ⟨a, t, n⟩ := p
  simp only [excluida107, mm] at *
  cases t <;> cases n <;> simp <;> omega

/-- Source: DL 86-A/2010 [anexo] art. 107 n.º 4 (vigor 1900-01-01). Radius `r` of a projection of hardness `shore` against a
minimum prescribed in artigos 109 to 120: with at most 60 shore A the radius may be smaller. -/
def raioOk (shore minimo r : Nat) : Prop := shore ≤ 60 ∨ minimo ≤ r

/-- Source: DL 86-A/2010 [anexo] art. 107 n.os 2, 3 e 5 (vigor 1900-01-01). A part within the scope: not pointed outwards so
as to hit pedestrians or riders, not sharp, cutting or projecting in a dangerous way; and, unless artigos 109 to
120 regulate its radius, a projection with less than 2,5 mm is covered by a protective element of at most 60 shore A
(`cobertura`: hardness of the covering, if any). -/
def conforme107 (atingePeoes perigosa reguladaPor109a120 : Bool) (r : Nat) (cobertura : Option Nat) : Prop :=
  atingePeoes = false ∧ perigosa = false ∧
  (reguladaPor109a120 = false → r < um 2500 → ∃ s, cobertura = some s ∧ s ≤ 60)

/-- The soft-material limits of the two sections differ at exactly 60 shore A: the projection of a three-wheeler is
exempt from the radii, the same projection on a two-wheeler is not. -/
theorem dureza_60 (p : Parte2R) (h : p.shoreA = 60) :
    ¬ isentaPorDureza p ∧ ∀ minimo r, raioOk p.shoreA minimo r := by
  simp [isentaPorDureza, raioOk, h]

/-! ## Arts. 109 to 119 — special provisions -/

/-- Ornament, badge, letter or figure; lengths in µm. -/
structure Motivo where
  shore : Nat
  raio : Nat
  saliencia : Nat
  arestasCortantesParaFora : Bool
  /-- disappears, detaches or folds under 10 daN at the most projecting point, in any direction in a plane roughly
  parallel to the mounting surface -/
  cede10daN : Bool
  /-- diameter of the flat-ended punch used; `none` when an equivalent method was used for lack of one -/
  puncao : Option Nat
  /-- projection that remains after that, and whether pointed, sharp or cutting edges remain -/
  salienciaRestante : Nat
  arestasRestantes : Bool

/-- Source: DL 86-A/2010 [anexo] art. 109 n.os 1 a 3 (vigor 1900-01-01). Radius of at least 2,5 mm, except for elements
projecting less than 5 mm without sharp outward edges; above 10 mm they must also give way under 10 daN (flat punch
of at most 50 mm), leaving at most 10 mm and no sharp edges. -/
def conforme109 (m : Motivo) : Prop :=
  ((m.saliencia < mm 5 ∧ m.arestasCortantesParaFora = false) ∨ raioOk m.shore (um 2500) m.raio) ∧
  (mm 10 < m.saliencia →
    m.cede10daN = true ∧ (∀ d, m.puncao = some d → d ≤ mm 50) ∧
    m.salienciaRestante ≤ mm 10 ∧ m.arestasRestantes = false)

/-- Headlamp visor or rim: projection beyond the exterior transparent surface and smallest radius, in one position. -/
structure Viseira where
  saliencia : Nat
  raio : Nat

def viseiraOk (shore : Nat) (v : Viseira) : Prop := v.saliencia ≤ mm 30 ∧ raioOk shore (um 2500) v.raio

/-- Source: DL 86-A/2010 [anexo] art. 110 n.os 1 a 3 (vigor 1900-01-01). Visors and rims: at most 30 mm beyond the glass and
radii of at least 2,5 mm, for retractable lamps both in use (`emUso`) and retracted (`recolhida`). Not for lamps
sunk in the bodywork, nor overhung by it, if the bodywork complies with artigo 107 n.º 2. -/
def conforme110 (shore : Nat) (embebidoOuEncimado carrocariaConforme107n2 : Bool) (emUso : Viseira)
    (recolhida : Option Viseira) : Prop :=
  (embebidoOuEncimado = true ∧ carrocariaConforme107n2 = true) ∨
  (viseiraOk shore emUso ∧ ∀ v, recolhida = some v → viseiraOk shore v)

/-- Source: DL 86-A/2010 [anexo] art. 111 (vigor 1900-01-01). Minimum radius (µm) of the elements of a grille by the distance
`d` between consecutive elements: 2,5 mm above 40 mm, 1 mm from 25 to 40 mm, 0,5 mm under 25 mm. -/
def raioMinimoGrelha (d : Nat) : Nat := if mm 40 < d then um 2500 else if mm 25 ≤ d then um 1000 else um 500

/-- Source: DL 86-A/2010 [anexo] art. 111 (vigor 1900-01-01). Grille elements, with the exemption for soft material. -/
def conforme111 (shore d r : Nat) : Prop := raioOk shore (raioMinimoGrelha d) r

/-- The three classes cover every distance and the requirement never falls as the gap widens. -/
theorem grelha_monotona (d d' : Nat) (h : d ≤ d') : raioMinimoGrelha d ≤ raioMinimoGrelha d' := by
  simp only [raioMinimoGrelha, mm, um]
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Source: DL 86-A/2010 [anexo] art. 112 n.º 1 (vigor 1900-01-01). Wiper and headlamp-cleaner shaft: covered by a
protective element of radius at least 2,5 mm and area at least 150 mm2, measured in projection on a section at most
6,5 mm from the most projecting point. -/
def veioConforme (shore : Nat) (recoberto : Bool) (r area distSeccao : Nat) : Prop :=
  recoberto = true ∧ raioOk shore (um 2500) r ∧ mm2 150 ≤ area ∧ distSeccao ≤ um 6500

/-- Source: DL 86-A/2010 [anexo] art. 112 n.º 2 (vigor 1900-01-01). Nozzles: radius of at least 2,5 mm, or 5 mm if they
project, and rounded outward edges. -/
def pulverizadorConforme (shore : Nat) (saliente arestasArredondadas : Bool) (r : Nat) : Prop :=
  raioOk shore (if saliente then mm 5 else um 2500) r ∧ arestasArredondadas = true

/-- Source: DL 86-A/2010 [anexo] art. 113 (vigor 1900-01-01). If there is a mudguard and it is the part of the vehicle
furthest in front of the cab, all its rigid outward surfaces (`raios`) have a radius of at least 5 mm. -/
def conforme113 (shore : Nat) (existe maisAFrente : Bool) (raios : List Nat) : Prop :=
  existe = true → maisAFrente = true → ∀ r ∈ raios, raioOk shore (mm 5) r

/-- Rigid outward element of a front protective device (bumper). -/
structure ElementoPC where
  shore : Nat
  raio : Nat
  saliencia : Nat
  /-- mounted on the bumper, part of it or inset in it -/
  noParaChoques : Bool
  arestasArredondadas : Bool

/-- Hook, winch or the like. `cobertura`: hardness and radius of the protective device over a winch. -/
structure Acessorio where
  guincho : Bool
  alemDoParaChoques : Bool
  emUso : Bool
  cobertura : Option (Nat × Nat)

/-- Source: DL 86-A/2010 [anexo] art. 114 n.os 2, 4 e 5 (vigor 1900-01-01). Rigid outward surfaces: radius of at least 5 mm,
except for the elements on the bumper that project less than 5 mm, whose edges only have to be rounded. Devices
fixed to the bumper and mentioned elsewhere in the section keep their own rules. -/
def elementoPCOk (e : ElementoPC) : Prop :=
  if e.noParaChoques = true ∧ e.saliencia < mm 5 then e.arestasArredondadas = true
  else raioOk e.shore (mm 5) e.raio

/-- Source: DL 86-A/2010 [anexo] art. 114 n.º 3 (vigor 1900-01-01). Accessories do not go beyond the foremost surface of the
bumper; a winch may, if covered when not in use by a suitable device of radius at least 2,5 mm. -/
def acessorioOk (a : Acessorio) : Prop :=
  a.alemDoParaChoques = false ∨
  (a.guincho = true ∧ (a.emUso = false → ∃ s r, a.cobertura = some (s, r) ∧ raioOk s (um 2500) r))

/-- Source: DL 86-A/2010 [anexo] art. 114 n.os 1 a 5 (vigor 1900-01-01). Front protective devices: ends turned in towards the
bodywork, elements and accessories as above. -/
def conforme114 (extremidadesRebatidas : Bool) (es : List ElementoPC) (as : List Acessorio) : Prop :=
  extremidadesRebatidas = true ∧ (∀ e ∈ es, elementoPCOk e) ∧ (∀ a ∈ as, acessorioOk a)

/-- Classes of 115 n.º 1: buttons; grips and the handles that lock boot and bonnet lids; everything else. -/
inductive ClasseElemento | botao | pegaOuPuxadorDeTampa | outro
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 115 n.º 1 (vigor 1900-01-01). Maximum projection of handles, hinges, buttons and grips
(µm): 30, 70 and 50 mm. -/
def salienciaMaxima115 : ClasseElemento → Nat
  | .botao => mm 30
  | .pegaOuPuxadorDeTampa => mm 70
  | .outro => mm 50

/-- Direction to which the open end of a handle points. -/
inductive Orientacao | retaguarda | baixo | outra
  deriving DecidableEq

/-- Rotary handle of a side door. -/
structure PuxadorRotativo where
  giraParaleloAPorta : Bool
  extremidade : Orientacao
  extremidadeRebatidaParaPorta : Bool
  /-- housed in a protective rim or a recess (in a) the open end, in b) the handle in closed position) -/
  alojado : Bool
  retornoIndependente : Bool
  /-- projection when the return mechanisms fail -/
  salienciaSemRetorno : Nat
  /-- radius and projection in the (widest) open position, and whether the outward angles are rounded -/
  raioAberto : Nat
  salienciaAberto : Nat
  angulosArredondados : Bool
  /-- area of the free end, and how far from the most forward point it is measured -/
  areaExtremidade : Nat
  distMedicao : Nat

/-- Source: DL 86-A/2010 [anexo] art. 115 n.º 2 (vigor 1900-01-01). a) turning parallel to the door: open end to the rear,
folded towards the door and housed; b) turning outwards: housed when closed, open end to the rear or downwards. -/
def rotativoN2 (p : PuxadorRotativo) : Prop :=
  if p.giraParaleloAPorta = true then
    p.extremidade = .retaguarda ∧ p.extremidadeRebatidaParaPorta = true ∧ p.alojado = true
  else p.alojado = true ∧ (p.extremidade = .retaguarda ∨ p.extremidade = .baixo)

/-- Source: DL 86-A/2010 [anexo] art. 115 n.º 3 (vigor 1900-01-01). Handles that do not satisfy n.º 2 b) are acceptable with an
independent return mechanism, at most 15 mm of projection if it fails, a radius of 2,5 mm when open (not needed if
the projection fully open is under 5 mm, but then with rounded angles), and at least 150 mm2 at the free end,
measured less than 6,5 mm from the most forward point. -/
def rotativoN3 (shore : Nat) (p : PuxadorRotativo) : Prop :=
  p.giraParaleloAPorta = false ∧ p.retornoIndependente = true ∧ p.salienciaSemRetorno ≤ mm 15 ∧
  (if p.salienciaAberto < mm 5 then p.angulosArredondados = true else raioOk shore (um 2500) p.raioAberto) ∧
  mm2 150 ≤ p.areaExtremidade ∧ p.distMedicao < um 6500

/-- Source: DL 86-A/2010 [anexo] art. 115 n.os 1 a 3 (vigor 1900-01-01). Maximum projection by class and radius of at least
2,5 mm; rotary handles of side doors (`rot`) also meet n.º 2 or the alternative of n.º 3. -/
def conforme115 (shore : Nat) (c : ClasseElemento) (saliencia r : Nat) (rot : Option PuxadorRotativo) : Prop :=
  saliencia ≤ salienciaMaxima115 c ∧ raioOk shore (um 2500) r ∧
  ∀ p, rot = some p → rotativoN2 p ∨ rotativoN3 shore p

/-- The alternative of n.º 3 does not help a handle that turns parallel to the door: n.º 2 a) is its only way. -/
theorem paralelo_so_n2a (shore s r : Nat) (c : ClasseElemento) (p : PuxadorRotativo)
    (hp : p.giraParaleloAPorta = true) (h : conforme115 shore c s r (some p)) :
    p.extremidade = .retaguarda ∧ p.extremidadeRebatidaParaPorta = true ∧ p.alojado = true := by
  rcases h.2.2 p rfl with h | h
  · simpa [rotativoN2, hp] using h
  · simp [rotativoN3, hp] at h

/-- Source: DL 86-A/2010 [anexo] art. 116 (vigor 1900-01-01). Side wind, rain and anti-soiling deflectors of the windows:
the edges that can point outwards (`raios`) have a radius of at least 1 mm. -/
def conforme116 (shore : Nat) (raios : List Nat) : Prop := ∀ r ∈ raios, raioOk shore (mm 1) r

/-- Source: DL 86-A/2010 [anexo] art. 117 (vigor 1900-01-01). Sheet-metal edges are allowed if covered by an element of
radius at least 2,5 mm or by a material of at most 60 shore A; `cobertura` gives hardness and radius. -/
def conforme117 (cobertura : Option (Nat × Nat)) : Prop :=
  ∃ s r, cobertura = some (s, r) ∧ (um 2500 ≤ r ∨ s ≤ 60)

/-- A part of a wheel other than the tyre, above the horizontal plane through the axle. `alem`: distance (µm, negative if
inside) beyond the vertical projection of the edge of the body panel over the wheel. -/
structure ParteRoda where
  alem : Int
  /-- protective element that covers wheel nuts and hubs -/
  elementoProtector : Bool
  shore : Nat
  raio : Nat

/-- Source: DL 86-A/2010 [anexo] art. 118 n.º 2 (vigor 1900-01-01). Running straight, no such part goes beyond the body panel,
except protective elements, if functional needs justify it, with a radius of at least 5 mm and up to 30 mm. -/
def parteRodaOk (exigenciaFuncional : Bool) (p : ParteRoda) : Prop :=
  p.alem ≤ 0 ∨
  (p.elementoProtector = true ∧ exigenciaFuncional = true ∧ raioOk p.shore (mm 5) p.raio ∧ p.alem ≤ mm 30)

/-- Source: DL 86-A/2010 [anexo] art. 118 n.os 1 a 3 (vigor 1900-01-01). No fin-shaped projection on nuts, hub caps and
protective devices; parts above the axle as in n.º 2; and if nuts or bolts stick out of the plan projection of the
outer surface of the tyre (its part above the axle), at least one protective element complying with n.º 2. -/
def conforme118 (barbatana exigenciaFuncional porcasAlemDoPneu : Bool) (partes : List ParteRoda) : Prop :=
  barbatana = false ∧ (∀ p ∈ partes, parteRodaOk exigenciaFuncional p) ∧
  (porcasAlemDoPneu = true → ∃ p ∈ partes, p.elementoProtector = true ∧ parteRodaOk exigenciaFuncional p)

inductive PontoInferior | macaco | escape
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 119 n.os 1 e 2 (vigor 1900-01-01). Jacking points and exhaust pipes project at most 10 mm
beyond the vertical projections of the floor line (`dPlataforma`) and of the intersection of the plane of reference
with the exterior surface (`dPlano`); the exhaust may project more if the edges at its end are rounded with at least
2,5 mm. -/
def conforme119 (k : PontoInferior) (shore : Nat) (dPlataforma dPlano : Int) (arredondada : Bool) (r : Nat) : Prop :=
  (dPlataforma ≤ mm 10 ∧ dPlano ≤ mm 10) ∨ (k = .escape ∧ arredondada = true ∧ raioOk shore (um 2500) r)

/-- With a rounded end the text sets no limit at all on the projection of the exhaust; a jacking point never has that
way out. -/
theorem escape_sem_limite (shore r : Nat) (a b : Int) (arr : Bool) :
    (um 2500 ≤ r → conforme119 .escape shore a b true r) ∧
    (conforme119 .macaco shore a b arr r → a ≤ mm 10 ∧ b ≤ mm 10) := by
  refine ⟨fun h => Or.inr ⟨rfl, rfl, Or.inr h⟩, ?_⟩
  rintro (h | ⟨h, _⟩)
  · exact h
  · cases h

/-! ## Arts. 122 and 124 — mirrors -/

inductive Espelho | interior | exterior
  deriving DecidableEq

/-- Source: DL 86-A/2010 [anexo] art. 122 n.º 3 (vigor 1900-01-01). Diameter (µm) of the sphere that decides which parts can be
touched: 165 mm for interior mirrors, 100 mm for exterior ones. -/
def esfera122 : Espelho → Nat
  | .interior => mm 165
  | .exterior => mm 100

/-- Source: DL 86-A/2010 [anexo] art. 122 n.os 6 e 7 (vigor 1900-01-01). Does a part have to meet the radii of n.os 2 and 3?
Exterior mirrors: only if harder than 60 shore A. Interior mirrors: parts under 50 shore A mounted on rigid supports
are out, and only those supports (`eSuporteRigido`) are subject. -/
def sujeita122 (e : Espelho) (shore : Nat) (sobreSuporteRigido eSuporteRigido : Bool) : Prop :=
  match e with
  | .exterior => 60 < shore
  | .interior => eSuporteRigido = true ∨ ¬ (shore < 50 ∧ sobreSuporteRigido = true)

/-- A part considered under n.º 3 and n.º 4. -/
structure ParteEspelho where
  shore : Nat
  sobreSuporteRigido : Bool
  eSuporteRigido : Bool
  /-- diameters of the spheres (µm) that can touch it, on a flat surface, in all positions of adjustment; includes the
  parts still attached to the support after the impact test -/
  tocavel : Nat → Bool
  raio : Nat
  /-- if it is the edge of a fixing hole or recess: its diameter or longest diagonal -/
  orificio : Option Nat
  boleado : Bool

/-- Source: DL 86-A/2010 [anexo] art. 122 n.os 3 e 4 (vigor 1900-01-01). Touchable parts have a radius c of at least 2,5 mm,
except the edges of holes or recesses under 12 mm, if blunted. -/
def parteEspelhoOk (e : Espelho) (p : ParteEspelho) : Prop :=
  sujeita122 e p.shore p.sobreSuporteRigido p.eSuporteRigido → p.tocavel (esfera122 e) = true →
    um 2500 ≤ p.raio ∨ (∃ d, p.orificio = some d ∧ d < mm 12 ∧ p.boleado = true)

/-- Edge of the reflecting surface and its housing. -/
structure BordoEspelho where
  shore : Nat
  sobreSuporteRigido : Bool
  eSuporteRigido : Bool
  /-- smallest c along the perimeter of the housing -/
  raioCaixa : Nat
  superficieUltrapassa : Bool
  /-- smallest c along the part of the perimeter beyond the housing -/
  raioUltrapassa : Nat
  /-- the surface goes back into the housing under 50 N at its most projecting point, horizontally and roughly
  parallel to the longitudinal median plane of the vehicle -/
  recolheCom50N : Bool

/-- Source: DL 86-A/2010 [anexo] art. 122 n.º 2 (vigor 1900-01-01). The reflecting surface is surrounded by a housing with c of
at least 2,5 mm all around; if it sticks out, c of at least 2,5 mm there too and it must go in under 50 N. -/
def bordoOk (e : Espelho) (b : BordoEspelho) : Prop :=
  sujeita122 e b.shore b.sobreSuporteRigido b.eSuporteRigido →
    um 2500 ≤ b.raioCaixa ∧ (b.superficieUltrapassa = true → um 2500 ≤ b.raioUltrapassa ∧ b.recolheCom50N = true)

/-- Source: DL 86-A/2010 [anexo] art. 122 n.os 1 a 7 (vigor 1900-01-01). A mirror is adjustable, its edge and parts comply as
above, and a cylinder of 50 mm radius around the axis (or one of the axes, `eixos`: smallest distance in µm from each
to the mounting surface) about which it folds on impact cuts that surface at least in part. -/
def conforme122 (e : Espelho) (regulavel : Bool) (b : BordoEspelho) (partes : List ParteEspelho) (eixos : List Nat) :
    Prop :=
  regulavel = true ∧ bordoOk e b ∧ (∀ p ∈ partes, parteEspelhoOk e p) ∧ ∃ d ∈ eixos, d ≤ mm 50

/-- Soft material: for a part on a rigid support (not the support itself), the exterior mirror is treated more leniently
exactly from 50 to 60 shore A. -/
theorem dureza_interior_exterior (shore : Nat) :
    (sujeita122 .interior shore true false ∧ ¬ sujeita122 .exterior shore true false) ↔ 50 ≤ shore ∧ shore ≤ 60 := by
  simp [sujeita122]

/-- Reflecting surface of an exterior mirror of class L; areas in µm². -/
inductive Superficie
  | circular (diametro area : Nat)
  /-- `inscrito`: diameter of the largest circle that fits on it; `cabe`: whether it fits in a rectangle a × b -/
  | naoCircular (inscrito area : Nat) (cabe : Nat → Nat → Bool)

/-- Source: DL 86-A/2010 [anexo] art. 124 n.os 1 e 2 (vigor 1900-01-01). Class L exterior mirrors: area of at least 6900 mm2;
circular ones 94 to 150 mm in diameter; others must admit an inscribed circle of 78 mm and fit in a rectangle of
120 by 200 mm. -/
def conforme124 : Superficie → Prop
  | .circular d a => mm2 6900 ≤ a ∧ mm 94 ≤ d ∧ d ≤ mm 150
  | .naoCircular i a cabe => mm2 6900 ≤ a ∧ mm 78 ≤ i ∧ cabe (mm 120) (mm 200) = true

/-- For circular mirrors the area is a redundant condition: with 94 mm of diameter it is already above 6900 mm2. The area
is π·d²/4, used here only through π ≥ 3,14. -/
theorem area_redundante_circular (d a : Nat) (ha : 314 * (d * d) ≤ 400 * a) (h1 : mm 94 ≤ d) (h2 : d ≤ mm 150) :
    conforme124 (.circular d a) := by
  have : mm 94 * mm 94 ≤ d * d := Nat.mul_le_mul h1 h1
  simp only [conforme124, mm, mm2] at *
  omega

/-- For the others it is not: a circle of 78 mm (the smallest that must be inscribed) has less than 6900 mm2, using only
π ≤ 3,15. -/
theorem area_vinculante_nao_circular (a : Nat) (ha : 400 * a ≤ 315 * (mm 78 * mm 78)) : a < mm2 6900 := by
  simp only [mm, mm2] at *
  omega

end Law.Acts.DL_86_A_2010.P002
