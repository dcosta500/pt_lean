import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1979: industrial workplace hygiene (DL 243/86), forestry commission, Espinho / Póvoa casino
# concessions, bank deposits, a music conservatory, display-screen workstations, condominium savings accounts, navy
# embarkation supplement, a prison clinic, business formality centres, local-authority publicity

## Validity
DL 192/2015 art. 17 n.º 1 b) revoked DL 54-A/1999, except points 2.9, 3.3 and 8.3.1 of its
accounting plan, which are not formalized here. For the local administration the effect was put
off from 2018-01-01 (art. 18 n.º 1) to 2020-01-01 (DL 33/2018 art. 79 n.º 1, DL 84/2019 art. 86
n.º 1). The DB still prints art. 4 as in force. For that article this module formalizes the text
before the revocation.

## Articles formalized
* DL 243/1986 [anexo] art. 10 (ventilation: ≥ 30 m³/h per worker, may be raised to 50), 11 (temperature 18–22 °C,
  25 °C in certain climatic conditions; humidity 50–70 %), 14 (glazed surface ≥ 1/3 of the floor, up to 1/2 when the
  inspector requires it), 38 (sanitary fixtures per 25 men / 15 women or fraction; compartment dimensions), 44
  (refectory area table; no meals at workstations).
* DL 128/1988 art. 7 (CAF installed within 30 days after publication, 1988-04-20).
* DL 274/1988 art. 2 (minimum share capital, fully paid up at signature; ≥ 60 % registered shares; 30-day
  communication of transfers on pain of losing social rights; ≥ 60 % Portuguese ownership).
* DL 430/1991 art. 2 (special-regime deposits: 30 days' prior notice to the Banco de Portugal), 3 (non-transferable
  registered title; actual/360 interest).
* DL 352/1993 art. 12 (two-year installation regime), 15 (transition of curricula), 17 (regulations within 60 days).
* DL 349/1993 art. 10 (existing workstations adapted by 1996-12-31).
* DL 269/1994 art. 4 (one-year renewable term), 6 (early withdrawal / misuse), 7 (loan right after three years,
  ceiling), 9 (coima 99,76 € to 1 246,99 €).
* DL 169/1994 art. 2 (embarkation supplement percentages), 4 (day of change of situation, > 6 hours), 7 (no
  cumulation; advance ≤ 30 days).
* DL 194/1994 [decreto] art. 4 and 9 (councils of 3 and 7 members, simple majority with the president's casting vote;
  president's pay 60 % of index 100).
* DL 78-A/1998 art. 4 (RNPC answer by the 5th working day; documents at the conservatória within 5 working days).
* DL 54-A/1999 art. 4 (publicity within 30 days of approval of the listed documents).

## Modelling choices and readings
* Units: temperatures in tenths of a degree, lengths in centimetres, areas in hundredths of m² (`Nat`), money in
  cents (`Cents`), percentages in milli-percent (`Rate`), DL 274/1988 capital in contos (as in the text).
* Day counts ("30 dias", "60 dias") are calendar days from the trigger day excluded, on `Date.toDays` numbers or via
  `Date.addDays`; working days (DL 78-A/1998) use `Law.Prazos.addC` with a caller-supplied working-day predicate.
* Statutory judgment ("sempre que as condições ambientais o exijam", "determinadas condições climatéricas", "se a
  entidade fiscalizadora o reconhecer necessário", "valor das obras … segundo avaliação") is a `Bool` input.
* DL 243/1986 art. 38 n.º 2 b)–d): «por piso ou por cada 25 homens ou fracção» is read as one per floor *and* one per
  25 men or fraction, i.e. the larger count (`toiletsMen`); the alternative "whichever is smaller" reading is
  `toiletsMenMin`, and `art38_readings_differ` shows they differ (1 floor, 60 men: 3 vs 1).
* DL 243/1986 art. 44 n.º 2: the last row («De 300 pessoas ou mais, 255 m2 mais 0,40 m2 por pessoa acima de 499») is
  encoded both literally (rows 4 and 5 overlap for 300–499: `refRow4`, `refRow5`) and with the evident reading "500 or
  more" (`refectoryArea`). See the findings.
* DL 169/1994 art. 2 n.º 1 b): «42 % do valor referido na alínea anterior» is read as 42 % of the daily allowance
  named in a) (`suppPort`); the alternative "42 % of the 30 % amount" is `suppAzoresAlt` (12,6 %). The index table of
  n.º 2 is «(ver documento original)» in the DB, so the index is a parameter. The n.º 3 increase (+10 %) applies only
  to the n.º 2 amounts («calculados nos termos do número anterior»). Rounding up (n.º 4) is to a caller-supplied unit.
* DL 194/1994: simple majority = more votes for than against; on a tie the president's vote decides.
* DL 274/1988 art. 2 n.º 4: a Portuguese legal person counts as Portuguese if at least 60 % of its own capital is
  Portuguese-owned; foreign exceptions under international conventions are a `Bool` input.

## Findings
1. DL 243/1986 [anexo] art. 44 n.º 2: the refectory area drops from 267 m² for 499 persons («92 m2 mais 0,50 m2 por
   pessoa acima de 149») to 255,40 m² for 500 persons («255 m2 mais 0,40 m2 por pessoa acima de 499»): the minimum
   area is not monotone in the number of users, so a canteen for 500 may be smaller than one for 499 (and stays
   below the 499 figure up to 528 persons). `refectory_drop_499_500`, `refectory_below_until_528`. Depends on
   reading the last row as starting at 500 (the only reading consistent with «acima de 499»).
2. Same paragraph, read literally: rows «De 150 a 499 pessoas» and «De 300 pessoas ou mais» overlap for 300–499
   persons and give different areas everywhere in that range except 475 (e.g. 300 persons: 167,50 m² vs 255 m²).
   `literal_rows_overlap`, `literal_rows_differ`. Depends on taking «300» literally.

## Notes (not findings)
* DL 169/1994 art. 2 n.º 4 (vigor 2026-01-01) still rounds «para a dezena de escudos», a unit no longer in use.
* DL 169/1994 art. 2 n.º 1 b) readings (42 % vs 12,6 %): `art2_readings_differ`; the wording ties back to «valor da
  ajuda de custo diária» of a), so the 42 % reading is taken.
* DL 194/1994: with all three (art. 4) or all seven (art. 9) members voting there can be no tie, so the casting vote
  only matters with abstentions or absences (`casting_vote_idle_full_odd`).
* DL 274/1988 art. 2 n.º 4 lets ultimate Portuguese ownership fall to 36 % (60 % of 60 %): `indirect_portuguese_36`.
  This is the text's own design, not an error.
* DL 352/1993 art. 15: a student whose old-plan cycle does not end by 1995-1996 has no plan (old extinct, new only
  from the first year); the text does not say what happens. Art. 17 does not say from when the 60 days run
  (publication or entry into force): a parameter.
* DL 430/1991 art. 3 n.º 4: actual/360 yields 365/360 of the nominal rate over a full year (`act360_full_year`).

## Left out
General hygiene duties without a measure (DL 243/1986 art. 10 n.º 1–3, 5, 7; art. 11 n.º 1 c)–d), 2, 3; art. 14 n.º 2,
5–8; art. 38 n.º 1, 3 d); art. 44 n.º 3–6, 8 only as Booleans), DL 128/1988 art. 7 n.º 1, 3, DL 352/1993 art. 12 n.º 2
(the regime that follows is in another act), DL 78-A/1998 art. 4 n.º 2–4, 6 (competences), DL 269/1994 art. 4 n.º 2
(portaria limits), DL 194/1994 composition details beyond member counts.
-/

namespace Law.Acts.Varios.P1979

open Law

/-! ## DL 243/1986 — hygiene of industrial establishments -/

/-- Source: DL 243/1986 [anexo] art. 10 n.º 6 b) (vigor 1900-01-01). Minimum average fresh-air flow, m³ per hour:
«pelo menos, 30 m3 por hora e por trabalhador». -/
def airMin (workers : Nat) : Nat := 30 * workers

/-- Source: DL 243/1986 [anexo] art. 10 n.º 6 b) (vigor 1900-01-01). Highest flow that may be required: «poderá ser
aumentado até 50 m3 sempre que as condições ambientais o exijam»; otherwise the minimum. -/
def airMaxRequirable (workers : Nat) (conditionsDemand : Bool) : Nat :=
  if conditionsDemand then 50 * workers else airMin workers

/-- Source: DL 243/1986 [anexo] art. 10 n.º 2 a 6 (vigor 1900-01-01). Ventilation complies: flow at least the
minimum and the required level, local extraction for posts releasing harmful products (n.º 3), isolation of posts
using them (n.º 4), forced renewal in blind rooms or when natural ventilation is insufficient (n.º 5), no harmful
substances admitted (n.º 6 a)), silent devices (n.º 6 c)). `required` is the flow the inspector demands, capped by
`airMaxRequirable`. -/
def ventilationOK (workers flow required : Nat) (conditionsDemand releasesHarmful hasExtraction usesHarmful
    isolated blindOrInsufficient hasForced admitsHarmful silent : Bool) : Bool :=
  decide (airMin workers ≤ flow) &&
  decide (min required (airMaxRequirable workers conditionsDemand) ≤ flow) &&
  (!releasesHarmful || hasExtraction) && (!usesHarmful || isolated) &&
  (!blindOrInsufficient || hasForced) && !admitsHarmful && silent

theorem air_raise_ratio (w : Nat) (c : Bool) : 3 * airMaxRequirable w c ≤ 5 * airMin w := by
  cases c <;> simp [airMaxRequirable, airMin] <;> omega

/-- Source: DL 243/1986 [anexo] art. 11 n.º 1 a) b) (vigor 1900-01-01). Temperature (tenths of °C) between 18 and
22 °C, up to 25 °C «em determinadas condições climatéricas»; humidity between 50 % and 70 %. -/
def climateOK (tempTenths humidityPct : Nat) (specialClimate : Bool) : Bool :=
  decide (180 ≤ tempTenths) && decide (tempTenths ≤ (if specialClimate then 250 else 220)) &&
  decide (50 ≤ humidityPct) && decide (humidityPct ≤ 70)

theorem climate_exception_widens (t h : Nat) : climateOK t h false = true → climateOK t h true = true := by
  simp [climateOK]; omega

/-- Source: DL 243/1986 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Transparent surface of openings at least one third
of the floor area to light, «nalguns casos poderá atingir um meio» when the inspector deems it necessary. -/
def glazingOK (glass floor : Nat) (inspectorRequiresHalf : Bool) : Bool :=
  if inspectorRequiresHalf then decide (floor ≤ 2 * glass) else decide (floor ≤ 3 * glass)

/-- Source: DL 243/1986 [anexo] art. 14 n.º 1 e 4 (vigor 1900-01-01). Complementary artificial light is due when
natural light is insufficient; local light when the task requires it and the inspector recognises it. -/
def lightingOK (naturalSufficient hasArtificial taskNeedsLocal inspectorRecognises hasLocal : Bool) : Bool :=
  (naturalSufficient || hasArtificial) && (!(taskNeedsLocal && inspectorRecognises) || hasLocal)

theorem half_implies_third (g f : Nat) : glazingOK g f true = true → glazingOK g f false = true := by
  simp [glazingOK]; omega

/-- Ceiling division. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: DL 243/1986 [anexo] art. 38 n.º 2 b) (vigor 1900-01-01). Toilets for men: one «por piso ou por cada 25
homens ou fracção trabalhando simultaneamente», read as the larger of the two counts. -/
def toiletsMen (floors men : Nat) : Nat := max floors (ceilDiv men 25)

/-- Alternative reading of art. 38 n.º 2 b): the smaller of the two counts. -/
def toiletsMenMin (floors men : Nat) : Nat := min floors (ceilDiv men 25)

/-- Source: DL 243/1986 [anexo] art. 38 n.º 2 c) (vigor 1900-01-01). Urinals «na proporção da alínea anterior». -/
def urinals (floors men : Nat) : Nat := toiletsMen floors men

/-- Source: DL 243/1986 [anexo] art. 38 n.º 2 d) (vigor 1900-01-01). Seated toilets for women: one per floor or per
15 women or fraction (same reading as b)). -/
def toiletsWomen (floors women : Nat) : Nat := max floors (ceilDiv women 15)

/-- Measured features of a sanitary installation (lengths in cm). -/
structure Sanitary where
  wallTiling : Nat      -- height of impermeable wall covering
  cubicleW : Nat
  cubicleL : Nat
  grouped : Bool
  partitionH : Nat
  partitionGap : Nat    -- height of the partitions' lower edge above the floor
  urinalsGrouped : Bool
  urinalSpacing : Nat
  washbasins : Nat
  menToilets : Nat
  urinalsN : Nat
  womenToilets : Nat
  deriving Repr

/-- Source: DL 243/1986 [anexo] art. 38 n.º 1 f), 2 e 3 a) a c) (vigor 1900-01-01). Fixture counts and dimensions:
walls covered to ≥ 1,5 m; cubicles ≥ 0,8 m × 1,3 m; grouped partitions ≥ 1,8 m high with the lower edge ≤ 0,2 m above
the floor; grouped urinals ≥ 0,6 m apart; at least one fixed washbasin. -/
def sanitaryOK (floors men women : Nat) (s : Sanitary) : Bool :=
  decide (150 ≤ s.wallTiling) && decide (80 ≤ s.cubicleW) && decide (130 ≤ s.cubicleL) &&
  (!s.grouped || (decide (180 ≤ s.partitionH) && decide (s.partitionGap ≤ 20))) &&
  (!s.urinalsGrouped || decide (60 ≤ s.urinalSpacing)) && decide (1 ≤ s.washbasins) &&
  decide (toiletsMen floors men ≤ s.menToilets) && decide (urinals floors men ≤ s.urinalsN) &&
  decide (toiletsWomen floors women ≤ s.womenToilets)

theorem art38_readings_differ : toiletsMen 1 60 = 3 ∧ toiletsMenMin 1 60 = 1 := by decide

theorem toilets_fraction_cliff : toiletsMen 1 25 = 1 ∧ toiletsMen 1 26 = 2 := by decide

/-- Source: DL 243/1986 [anexo] art. 44 n.º 2 (vigor 1900-01-01). Minimum refectory area for `n` simultaneous users,
last row read as "500 or more": ≤ 25: 18,5 m²; 26–74: 18,5 + 0,65/person above 25; 75–149: 50 + 0,55/person above
74; 150–499: 92 + 0,50/person above 149; ≥ 500: 255 + 0,40/person above 499. -/
def refectoryArea (n : Nat) : Nat :=
  if n ≤ 25 then 1850
  else if n ≤ 74 then 1850 + 65 * (n - 25)
  else if n ≤ 149 then 5000 + 55 * (n - 74)
  else if n ≤ 499 then 9200 + 50 * (n - 149)
  else 25500 + 40 * (n - 499)

/-- Source: DL 243/1986 [anexo] art. 44 n.º 2 (vigor 1900-01-01). Literal row «De 150 a 499 pessoas, 92 m2 mais
0,50 m2 por pessoa acima de 149»: `none` outside its range. -/
def refRow4 (n : Nat) : Option Nat := if 150 ≤ n ∧ n ≤ 499 then some (9200 + 50 * (n - 149)) else none

/-- Source: DL 243/1986 [anexo] art. 44 n.º 2 (vigor 1900-01-01). Literal row «De 300 pessoas ou mais, 255 m2 mais
0,40 m2 por pessoa acima de 499». -/
def refRow5 (n : Nat) : Option Nat := if 300 ≤ n then some (25500 + 40 * (n - 499)) else none

/-- Source: DL 243/1986 [anexo] art. 44 n.º 1, 2, 7 e 8 (vigor 1900-01-01). A refectory complies: if meals are
provided, an exclusive room with heating means not communicating with work or sanitary areas, area at least the
table value; no meals at workstations; no entry in work clothes for workers handling irritant / toxic products. -/
def refectoryOK (mealsProvided exclusiveRoom heating communicates : Bool) (users : Nat) (area : Nat)
    (mealsAtWorkstation enterInWorkClothesHandlingToxic : Bool) : Bool :=
  (!mealsProvided || (exclusiveRoom && heating && !communicates && decide (refectoryArea users ≤ area))) &&
  !mealsAtWorkstation && !enterInWorkClothesHandlingToxic

/-- Finding 1: 499 users need 267 m², 500 users only 255,40 m². -/
theorem refectory_drop_499_500 : refectoryArea 499 = 26700 ∧ refectoryArea 500 = 25540 ∧
    refectoryArea 500 < refectoryArea 499 := by decide

theorem refectory_below_until_528 :
    ∀ n, 500 ≤ n → n ≤ 528 → refectoryArea n < refectoryArea 499 := by
  intro n h1 h2
  have h : refectoryArea 499 = 26700 := by decide
  rw [h]; unfold refectoryArea
  have a : ¬ n ≤ 25 := by omega
  have b : ¬ n ≤ 74 := by omega
  have c : ¬ n ≤ 149 := by omega
  have d : ¬ n ≤ 499 := by omega
  simp only [a, b, c, d, if_false]; omega

/-- Apart from the 499/500 cliff the table is monotone. -/
theorem refectory_mono_except_cliff :
    ∀ n, n ≠ 499 → refectoryArea n ≤ refectoryArea (n + 1) := by
  intro n h; unfold refectoryArea
  repeat' split
  all_goals omega

/-- Finding 2: under the literal text both rows apply from 300 to 499. -/
theorem literal_rows_overlap : ∀ n, 300 ≤ n → n ≤ 499 → (refRow4 n).isSome ∧ (refRow5 n).isSome := by
  intro n h1 h2; simp [refRow4, refRow5]; omega

theorem literal_rows_differ : refRow4 300 = some 16750 ∧ refRow5 300 = some 25500 ∧
    (∀ n, 300 ≤ n → n ≤ 499 → (refRow4 n = refRow5 n ↔ n = 475)) := by
  refine ⟨by decide, by decide, ?_⟩
  intro n h1 h2
  unfold refRow4 refRow5
  rw [if_pos ⟨by omega, h2⟩, if_pos h1, Option.some.injEq]; omega

/-! ## DL 128/1988 -/

/-- Publication of DL 128/88 (DR n.º 92/1988, 1988-04-20). -/
def pub128 : Date := ⟨1988, 4, 20⟩

/-- Source: DL 128/1988 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The CAF must be installed «no prazo de 30 dias após a
publicação»: timely iff installed no later than the 30th day after publication. -/
def cafInstalledTimely (installed : Date) : Bool := decide (installed.toDays ≤ pub128.toDays + 30)

theorem caf_deadline : pub128.addDays 30 = ⟨1988, 5, 20⟩ := by decide +kernel

/-! ## DL 274/1988 — Espinho and Póvoa de Varzim gaming concessions -/

inductive Zone274 | espinho | povoa
  deriving DecidableEq, Repr

/-- Source: DL 274/1988 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Minimum share capital, in contos: 2 000 000 for
Espinho, 1 500 000 for Póvoa de Varzim. -/
def minCapital : Zone274 → Nat
  | .espinho => 2000000
  | .povoa => 1500000

/-- A shareholder of the concessionaire. -/
structure Holder where
  stake : Nat               -- capital held, contos
  portugueseNatural : Bool  -- Portuguese individual
  legalPersonPtShare : Option Nat -- if a Portuguese legal person: % of its own capital held by Portuguese
  deriving Repr

/-- Source: DL 274/1988 [corpo] art. 2 n.º 4 (vigor 1900-01-01). A holder counts as Portuguese: a Portuguese, or a
Portuguese legal person «em que igual percentagem do respectivo capital pertença a portugueses» (≥ 60 %). -/
def countsPortuguese (h : Holder) : Bool :=
  h.portugueseNatural || match h.legalPersonPtShare with
    | some p => decide (60 ≤ p)
    | none => false

def ptStake (hs : List Holder) : Nat := (hs.filter countsPortuguese).foldr (fun h a => h.stake + a) 0

/-- Source: DL 274/1988 [corpo] art. 2 n.º 1, 2 e 4 (vigor 1900-01-01). Capital requirements at signature: capital
≥ the zone minimum and fully paid up; registered shares ≥ 60 % of capital; Portuguese holders ≥ 60 % of capital,
unless an international convention provides otherwise. -/
def capitalOK (z : Zone274) (capital paidUp registered : Nat) (hs : List Holder) (conventionException : Bool) : Bool :=
  decide (minCapital z ≤ capital) && decide (paidUp = capital) && decide (60 * capital ≤ 100 * registered) &&
  (conventionException || decide (60 * capital ≤ 100 * ptStake hs))

/-- Source: DL 274/1988 [corpo] art. 2 n.º 3 (vigor 1900-01-01). A new owner who does not communicate the transfer
within 30 days of it «não poderem exercer quaisquer dos seus direitos sociais» (day numbers). -/
def socialRightsExercisable (transferDay : Nat) (communicatedDay : Option Nat) : Bool :=
  match communicatedDay with
  | some c => decide (c ≤ transferDay + 30)
  | none => false

/-- A concessionaire 60 % held by a legal person that is itself 60 % Portuguese passes, with 36 % ultimate Portuguese
ownership. -/
theorem indirect_portuguese_36 :
    capitalOK .espinho 2000000 2000000 2000000
      [⟨1200000, false, some 60⟩, ⟨800000, false, none⟩] false = true := by rfl

/-! ## DL 430/1991 — bank deposits -/

/-- Source: DL 430/1991 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Special-regime deposits may be created freely, but
their characteristics must be notified to the Banco de Portugal «com uma antecedência mínima de 30 dias». -/
def specialDepositNoticeOK (noticeDay creationDay : Nat) : Bool := decide (noticeDay + 30 ≤ creationDay)

/-- Source: DL 430/1991 [corpo] art. 3 n.º 4 (vigor 2008-06-28). Interest under the actual/360 convention: principal ×
annual rate × actual days / 360 (cents × milli-percent, exact numerator over 360 × 100 000). -/
def interestAct360Num (principal : Cents) (rate : Rate) (days : Nat) : Int := principal * rate * days

def interestAct360Den : Int := 360 * 100000

/-- Source: DL 430/1991 [corpo] art. 3 n.º 1 e 2 (vigor 2008-06-28). For term deposits (art. 1 n.º 1 c) and d)) a
registered title is issued; it cannot be transferred inter vivos except to the issuing institution on early
mobilisation, where that is admitted. -/
def titleTransferOK (toIssuer earlyMobilisation mobilisationAdmitted : Bool) : Bool :=
  toIssuer && earlyMobilisation && mobilisationAdmitted

theorem act360_full_year (p : Cents) (r : Rate) :
    interestAct360Num p r 365 * 360 = (p * r * 360) * 365 := by
  exact Int.mul_right_comm _ _ _

/-! ## DL 352/1993 — music conservatory -/

/-- Source: DL 352/1993 [corpo] art. 12 n.º 1 e 2 (vigor 1900-01-01). The Conservatory is under the installation regime
for two years from entry into force (`eif`, day number; years of 365 days are not assumed: the end is a caller date);
afterwards the general management regime applies. -/
def underInstallation (eif twoYearsLater day : Nat) : Bool := decide (eif ≤ day) && decide (day < twoYearsLater)

/-- Which curricular plan a student follows. -/
inductive Plan | new | old | none
  deriving DecidableEq, Repr

/-- Source: DL 352/1993 [corpo] art. 15 n.º 1 e 2 (vigor 1900-01-01). School years named by their first calendar year
(1993 = 1993-1994). New plans start in the first year of each cycle from 1993-1994; old plans are extinguished
gradually, at the latest at the end of 1995-1996. -/
def planFor (cycleStart schoolYear : Nat) : Plan :=
  if 1993 ≤ cycleStart then .new
  else if schoolYear ≤ 1995 then .old
  else .none

theorem stranded_student : planFor 1992 1996 = .none := by decide

/-- Source: DL 352/1993 [corpo] art. 17 (vigor 1900-01-01). Regulations approved «no prazo de 60 dias»; the start day
(publication or entry into force) is a parameter. -/
def regsTimely (start approved : Nat) : Bool := decide (approved ≤ start + 60)

/-! ## DL 349/1993 -/

/-- Source: DL 349/1993 [corpo] art. 10 (vigor 1900-01-01). Workstations existing when the diploma entered into force
must be adapted to the portaria's minimum requirements by 31 December 1996; new ones must comply from the start. -/
def workstationCompliant (existingAtEif adapted : Bool) (today : Date) : Bool :=
  adapted || (existingAtEif && decide (today ≤ (⟨1996, 12, 31⟩ : Date)))

/-! ## DL 269/1994 — condominium savings accounts -/

/-- Source: DL 269/1994 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Term of a conta poupança-condomínio: at least one
year, renewable for equal periods: the `k`-th term (k ≥ 1) ends `k` contractual terms after opening. -/
def termOK (termDays : Nat) (oneYearDays : Nat) : Bool := decide (oneYearDays ≤ termDays)

/-- Outcome of an early withdrawal or misuse. -/
structure Withdrawal where
  interestAnnulled : Int   -- interest credited that is annulled (rate difference)
  taxBenefitsLost : Bool
  accountContinues : Bool
  deriving Repr

/-- Source: DL 269/1994 [corpo] art. 6 n.º 1 a 3 (vigor 1900-01-01). If the balance is used for a purpose other than
the reserve fund for works, or funds are withdrawn before the end of the first term, the rules for > 1 year term
deposits apply: the interest corresponding to the rate difference and the tax benefits are annulled; the account may
continue if the remainder (without credited interest) exceeds the bank's minimum; a full transfer to another such
account at another bank keeps all benefits. -/
def withdrawalEffect (misuse withdrewBeforeFirstTerm fullTransfer : Bool)
    (interestAtAccountRate interestAtTermRate : Int) (remainderNoInterest bankMinimum : Int) : Withdrawal :=
  if fullTransfer && !misuse then ⟨0, false, true⟩
  else if misuse || withdrewBeforeFirstTerm then
    ⟨interestAtAccountRate - interestAtTermRate, true, decide (bankMinimum < remainderNoInterest)⟩
  else ⟨0, false, true⟩

/-- Source: DL 269/1994 [corpo] art. 7 n.º 1 e 2 (vigor 1900-01-01). Accounts open more than three years give a right
to a loan; its amount (fixed by the contract rules) cannot exceed the bank's valuation of the works minus the balance
at the date of the loan. Returns the ceiling, or `none` if there is no right. -/
def loanCeiling (accountAgeDays threeYearsDays : Nat) (worksValuation balance : Cents) : Option Cents :=
  if threeYearsDays < accountAgeDays then some (max 0 (worksValuation - balance)) else none

theorem loan_plus_balance_le_works (a t : Nat) (w b c : Cents) (h : loanCeiling a t w b = some c) (hb : b ≤ w) :
    c + b ≤ w := by
  unfold loanCeiling at h
  split at h
  · simp only [Option.some.injEq] at h; rw [← h, Int.max_def]; simp only [Cents] at *; split <;> omega
  · simp at h

/-- Source: DL 269/1994 [corpo] art. 9 n.º 1 (vigor 2002-01-01). Abusive use of the account: coima from 99,76 € to
1 246,99 €, unless the Penal Code (abuso de confiança) applies. -/
def coima269Lawful (penalCodeApplies : Bool) (amount : Cents) : Bool :=
  !penalCodeApplies && decide (9976 ≤ amount) && decide (amount ≤ 124699)

/-! ## DL 169/1994 — navy embarkation supplement -/

inductive ShipSituation
  | portContinent | portLisbon | portIslands | portForeign
  | atSea (missionDay : Nat)  -- navigating or anchored outside ports
  deriving DecidableEq, Repr

/-- Percentages in milli-percent. -/
def pct (x : Cents) (r : Rate) : Int := x * r

/-- Source: DL 169/1994 [corpo] art. 2 n.º 1, 5 e 6 (vigor 2026-01-01). Supplement in port (exact, in units of
10⁻⁵ cent): continent 30 % of the national daily allowance for the post (not for ships serving only ports, rivers or
rias of the continent, n.º 5); Azores / Madeira 42 % of the same allowance; foreign ports 40 % of the allowance for
missions abroad; the port of Lisbon (the Tejo estuary inside the Bugio–São Julião line) is excluded. -/
def suppPort (s : ShipSituation) (allowNat allowAbroad : Cents) (portServiceOnly : Bool) : Int :=
  match s with
  | .portContinent => if portServiceOnly then 0 else pct allowNat 30000
  | .portLisbon => 0
  | .portIslands => pct allowNat 42000
  | .portForeign => pct allowAbroad 40000
  | .atSea _ => 0

/-- Alternative reading of n.º 1 b): 42 % of the 30 % amount of a). -/
def suppAzoresAlt (allowNat : Cents) : Int := allowNat * 30000 * 42000 / 100000

theorem art2_readings_differ : suppPort .portIslands 10000 0 false = 420000000 ∧
    suppAzoresAlt 10000 = 126000000 := by decide

/-- Source: DL 169/1994 [corpo] art. 2 n.º 2 e 3 (vigor 2026-01-01). At sea: index (table, missing in the DB) × the
value of index 100, which is 60 % of the 'Outros oficiais' national allowance in the first 21 days of the mission and
72 % from the 22nd day; +10 % on tankers and submarines. Exact numerator over 100 (index) × 100 000 (rate) × 100
(increase). -/
def suppSeaNum (missionDay index : Nat) (allowOfficers : Cents) (tankerOrSub : Bool) : Int :=
  let r : Rate := if missionDay ≤ 21 then 60000 else 72000
  pct allowOfficers r * index * (if tankerOrSub then 110 else 100)

theorem sea_step_day22 (i : Nat) (a : Cents) (t : Bool) (ha : 0 < a) (hi : 0 < i) :
    suppSeaNum 21 i a t < suppSeaNum 22 i a t := by
  unfold Cents at *
  have h1 : a * 60000 < a * 72000 := by omega
  have hi' : (0:Int) < (i:Int) := by omega
  have h2 := Int.mul_lt_mul_of_pos_right h1 hi'
  cases t
  · show a * 60000 * (i:Int) * 100 < a * 72000 * (i:Int) * 100
    exact Int.mul_lt_mul_of_pos_right h2 (by decide)
  · show a * 60000 * (i:Int) * 110 < a * 72000 * (i:Int) * 110
    exact Int.mul_lt_mul_of_pos_right h2 (by decide)

/-- Source: DL 169/1994 [corpo] art. 2 n.º 4 (vigor 2026-01-01). Values rounded up («por excesso») to the unit `u`
(the text says the ten-escudo unit). -/
def roundUp (x u : Nat) : Nat := if u = 0 then x else (x + u - 1) / u * u

/-- Source: DL 169/1994 [corpo] art. 4 (vigor 1900-01-01). On a day of change of situation the higher value is paid
if the ship stays more than six hours in the situation carrying it; otherwise the lower one. -/
def changeDayValue (high low : Int) (hoursInHigh : Nat) : Int := if 6 < hoursInHigh then high else low

theorem six_hours_not_enough (h l : Int) : changeDayValue h l 6 = l := rfl

/-- Source: DL 169/1994 [corpo] art. 7 (vigor 1900-01-01). Not cumulable with any other travel allowance; advance
payment up to the value of 30 days. -/
def suppPaymentOK (otherAllowance : Bool) (advance dailyValue : Int) : Bool :=
  !otherAllowance && decide (advance ≤ 30 * dailyValue)

/-! ## DL 194/1994 — Santa Cruz do Bispo prison clinic -/

/-- Source: DL 194/1994 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Simple majority with the president's casting vote. -/
def passesCasting (forV against : Nat) (presidentFor : Bool) : Bool :=
  decide (against < forV) || (decide (forV = against) && presidentFor)

/-- Source: DL 194/1994 [decreto] art. 4 n.º 1 e 3 (vigor 1900-01-01). Conselho directivo: three members (prison
director presiding, clinical director, chief nurse); a valid vote has `forV + against ≤ 3`. -/
def directivoDecides (forV against : Nat) (presidentFor : Bool) : Bool :=
  decide (forV + against ≤ 3) && passesCasting forV against presidentFor

/-- Source: DL 194/1994 [decreto] art. 9 n.º 1, 3 e 4 (vigor 1900-01-01). Conselho clínico: seven voting members
(clinical director, head of service, chief nurse, four technicians); invited participants have no vote. -/
def clinicoDecides (forV against : Nat) (presidentFor : Bool) : Bool :=
  decide (forV + against ≤ 7) && passesCasting forV against presidentFor

/-- Source: DL 194/1994 [decreto] art. 4 n.º 4 (vigor 1900-01-01). President's monthly pay: 60 % of index 100 of the
general public-service scale (exact numerator, units of 10⁻⁵ cent). -/
def presidentPay (index100 : Cents) : Int := pct index100 60000

/-- With every member of an odd-sized council voting, there is never a tie, so the casting vote is idle. -/
theorem casting_vote_idle_full_odd (f a : Nat) (p : Bool) (h : f + a = 3 ∨ f + a = 7) :
    passesCasting f a p = passesCasting f a (!p) := by
  have : f ≠ a := by omega
  cases p <;> simp [passesCasting, this]

/-! ## DL 78-A/1998 — business formality centres -/

/-- Source: DL 78-A/1998 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The RNPC communicates its decision «até ao 5.º dia
útil seguinte» to the request (day numbers; `wd` = working-day predicate). -/
def rnpcTimely (wd : Nat → Bool) (requestDay answerDay : Nat) : Bool :=
  decide (answerDay ≤ Law.Prazos.addC wd requestDay 5)

/-- Source: DL 78-A/1998 [corpo] art. 4 n.º 5 (vigor 1900-01-01). The GARC's documents must reach the competent
conservatória «no prazo máximo de cinco dias úteis a contar da data do envio da respectiva requisição». -/
def garcDocsTimely (wd : Nat → Bool) (requisitionDay arrivalDay : Nat) : Bool :=
  decide (arrivalDay ≤ Law.Prazos.addC wd requisitionDay 5)

theorem rnpc_at_least_five (wd : Nat → Bool) (r : Nat) : rnpcTimely wd r (r + 5) = true := by
  simp [rnpcTimely]; exact Law.Prazos.addC_ge wd r 5

/-! ## DL 54-A/1999 — POCAL -/

inductive Doc54 | ppi | orcamento | fluxos | balanco | demonstracao | relatorio
  deriving DecidableEq, Repr

/-- Source: DL 54-A/1999 [corpo] art. 4 (vigor 1900-01-01). Documents to publish: all six, except the balance sheet
and the income statement only «quando aplicável». -/
def mustPublish (applicable : Bool) : Doc54 → Bool
  | .balanco | .demonstracao => applicable
  | _ => true

/-- Source: DL 54-A/1999 [corpo] art. 4 (vigor 1900-01-01). Publicity «até 30 dias após a apreciação e aprovação pelo
órgão deliberativo» (day numbers). -/
def publicityTimely (approvalDay publishedDay : Nat) : Bool :=
  decide (approvalDay ≤ publishedDay) && decide (publishedDay ≤ approvalDay + 30)

end Law.Acts.Varios.P1979
