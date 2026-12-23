import Law.Common
import Law.Idades.Ages
import Law.Processo.Penal

/-!
# Varios batch 1781 — CP art. 9, CPP art. 1, Lei 23-A/2022 art. 11

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 48/1995 [corpo] art. 9` (Código Penal, "Disposições especiais para jovens", vigor 1900-01-01):
  the age band "maiores de 16 anos e menores de 21" to which special legislation applies
  (`cp9Band`), reusing the three readings of "maior de" from `Law.Idades.Ages`. The content of the
  special legislation itself is outside the article.
* `DL 78/1987 [corpo] art. 1 n.º 1` (CPP, vigor 2023-02-15): the decidable definitions —
  f) "alteração substancial dos factos" (`substantial`), i) terrorismo, j) criminalidade violenta,
  l) especialmente violenta, m) altamente organizada (`Imputation`, `violenta`, `especViolenta`,
  `altamenteOrganizada`, `terrorismo`). a)–e), g), h) are definitional/organisational (who is a
  judicial authority, police, suspect, social report) with nothing to compute; they are noted, not
  encoded.
* `Lei 23-A/2022 [decreto] art. 11` (vigor 1900-01-01): transitional regime for (mixed) financial
  holding companies — n.º 1 two-month deadline from the law's entry into force for those existing on
  2019-06-27; n.º 2 consequence of not applying; n.º 3 BdP supervision during that period; n.º 4
  third-country groups with ≥ 40 000 000 000 € assets on 2019-06-27 must have one (or two, under
  RGICSF art. 132.º-D n.º 2) EU intermediate parent undertakings by 2023-12-30.

## Modelling choices
* Prison maxima in months (as in `Law.Processo.Penal`); "igual ou superior" is `≤`.
* Art. 1 f) compares the old and new imputation: a different crime, or a higher maximum of any
  applicable sanction (prison or fine), is substantial. "Crime diverso" is a named `Bool` input
  (legal identity of crimes is a judgment).
* Lei 23-A/2022 entry into force: art. 17 n.º 1 "no dia seguinte ao da sua publicação"; publication
  date 2022-12-09 (DR n.º 236/2022, 3.º Suplemento, from the DB header). The two months are counted
  by CC art. 279 c) (corresponding day, else last day of the month), from 2022-12-10, giving
  2023-02-10 (`deadlineN1_value`). That day is a Friday, not a Sunday or a holiday, so art. 279 e)
  does not move it. For n.º 3 the same two months are how long the powers last.
* The law has no rule on periods for its own arts. 11 and 17, and so arts. 279 and 296 of the Código
  Civil apply. The art. 12-A «os prazos estabelecidos no presente diploma são contínuos» is in the
  annex, which republishes the RGICSF (DL 298/92): it is about the periods of the RGICSF. It would
  change nothing here, as the two months are counted without suspension either way.
* Asset amounts in cents.

## Theorems
* `cp9_R1_band`: under the "completed years" reading CP art. 9 covers exactly ages 16–20;
  `cp9_disjoint_inimputable`: under any of the readings it never overlaps CP art. 19 (< 16).
  (The disagreement of the R2/R3 readings with DL 401/82 is already proved in `Law.Idades.Ages`.)
* `especViolenta_imp_violenta`, `violenta_gap`: l) ⊂ j); conducts with maximum in [5, 8) years are
  violent but not especially violent. `violenta_agrees`, `especViolenta_agrees`: these definitions
  coincide with `Law.Processo.Penal.violenta/especViolenta`.
* `substantial_of_diverse_lighter`: a change to a *different* crime is substantial even when every
  maximum goes down; `substantial_same_iff`: for the same crime, substantial ⇔ some maximum rises.
* `n4_threshold_inclusive`: the 40 000 M€ threshold is inclusive; `n1_deadline_before_n4`.

## Notes (not findings)
* Art. 11 n.º 3 limits the BdP's consolidated-supervision powers to "durante o prazo referido nesse
  número" (the two months); what happens after that is left to the RGICSF approval regime
  (art. 35.º-B / 35.º-H), not read here — no claim made.

## Findings
None.

## Left out
The content of the special legislation of CP art. 9, and CPP art. 1 n.º 1 a) to e), g) and h)
(definitions with nothing to compute).
-/

namespace Law.Acts.Varios.P1781

open Law

/-! ## CP art. 9 -/

/-- Source: DL 48/1995 [corpo] art. 9 (vigor 1900-01-01). "Aos maiores de 16 anos e menores de 21
são aplicáveis normas fixadas em legislação especial": the age band, under a reading `older` of
"maior de". -/
def cp9Band (older : Nat → Law.Idades.Ages.Age → Prop) (a : Law.Idades.Ages.Age) : Prop :=
  older 16 a ∧ a.y < 21

theorem cp9_R1_band (a : Law.Idades.Ages.Age) :
    cp9Band Law.Idades.Ages.completed a ↔ 16 ≤ a.y ∧ a.y ≤ 20 := by
  unfold cp9Band Law.Idades.Ages.completed; omega

/-- Under every reading (R1, R2, R3) the band is disjoint from CP art. 19 inimputability. -/
theorem cp9_disjoint_inimputable (a : Law.Idades.Ages.Age) :
    (cp9Band Law.Idades.Ages.completed a ∨ cp9Band Law.Idades.Ages.olderR2 a ∨
      cp9Band Law.Idades.Ages.olderR3 a) → ¬ Law.Idades.Ages.inimputableAge a.y := by
  unfold cp9Band Law.Idades.Ages.completed Law.Idades.Ages.olderR2 Law.Idades.Ages.olderR3
    Law.Idades.Ages.inimputableAge
  omega

/-! ## CPP art. 1 n.º 1 -/

/-- An imputation: the crime charged and the facts relevant to art. 1 n.º 1 i), j), l), m), f). -/
structure Imputation where
  /-- maximum prison sentence, months -/
  maxPrisonM : Nat
  /-- maximum fine, days (0 if none) -/
  maxFineD : Nat := 0
  /-- intentional conduct against life, physical integrity, personal liberty, sexual liberty and
  self-determination, or public authority (j)) -/
  dolosoAgainstProtected : Bool := false
  /-- terrorist offences, group / activity related offences, terrorism financing (i)) -/
  terrorOffence : Bool := false
  /-- one of the crimes listed in m) (associação criminosa, tráfico de órgãos/pessoas/armas/
  estupefacientes, corrupção, tráfico de influência, participação económica em negócio,
  branqueamento) -/
  listM : Bool := false
  deriving Repr

/-- Source: DL 78/1987 [corpo] art. 1 n.º 1 i) (vigor 2023-02-15). 'Terrorismo'. -/
def terrorismo (i : Imputation) : Bool := i.terrorOffence

/-- Source: DL 78/1987 [corpo] art. 1 n.º 1 j) (vigor 2023-02-15). 'Criminalidade violenta': directed
intentionally against the listed interests and punishable with prison of maximum ≥ 5 years. -/
def violenta (i : Imputation) : Bool := i.dolosoAgainstProtected && decide (60 ≤ i.maxPrisonM)

/-- Source: DL 78/1987 [corpo] art. 1 n.º 1 l) (vigor 2023-02-15). 'Criminalidade especialmente
violenta': the conducts of j) with maximum ≥ 8 years. -/
def especViolenta (i : Imputation) : Bool := i.dolosoAgainstProtected && decide (96 ≤ i.maxPrisonM)

/-- Source: DL 78/1987 [corpo] art. 1 n.º 1 m) (vigor 2023-02-15). 'Criminalidade altamente
organizada': one of the listed crimes (no penalty threshold). -/
def altamenteOrganizada (i : Imputation) : Bool := i.listM

/-- Source: DL 78/1987 [corpo] art. 1 n.º 1 f) (vigor 2023-02-15). 'Alteração substancial dos factos':
imputation of a different crime (`diverse`, a judgment) or aggravation of the maximum limits of the
applicable sanctions. -/
def substantial (diverse : Bool) (old new : Imputation) : Bool :=
  diverse || decide (old.maxPrisonM < new.maxPrisonM) || decide (old.maxFineD < new.maxFineD)

theorem especViolenta_imp_violenta (i : Imputation) :
    especViolenta i = true → violenta i = true := by
  unfold especViolenta violenta
  cases i.dolosoAgainstProtected <;> simp <;> omega

theorem violenta_gap (i : Imputation) :
    (violenta i = true ∧ especViolenta i = false) ↔
      (i.dolosoAgainstProtected = true ∧ 60 ≤ i.maxPrisonM ∧ i.maxPrisonM < 96) := by
  unfold especViolenta violenta
  cases i.dolosoAgainstProtected <;> simp <;> omega

/-- Translation to the `Imput` record of `Law.Processo.Penal` (coercive-measures module). -/
def toImput (i : Imputation) : Law.Processo.Penal.Imput :=
  { maxM := i.maxPrisonM, violentKind := i.dolosoAgainstProtected,
    terror := i.terrorOffence, altOrg := i.listM }

theorem violenta_agrees (i : Imputation) : violenta i = Law.Processo.Penal.violenta (toImput i) := rfl
theorem especViolenta_agrees (i : Imputation) :
    especViolenta i = Law.Processo.Penal.especViolenta (toImput i) := rfl

/-- A change to a different crime is substantial even if every maximum is lowered. -/
theorem substantial_of_diverse_lighter (old new : Imputation)
    (_h1 : new.maxPrisonM ≤ old.maxPrisonM) (_h2 : new.maxFineD ≤ old.maxFineD) :
    substantial true old new = true := by
  simp [substantial]

/-- For the same crime, substantial iff some maximum is aggravated. -/
theorem substantial_same_iff (old new : Imputation) :
    substantial false old new = true ↔
      (old.maxPrisonM < new.maxPrisonM ∨ old.maxFineD < new.maxFineD) := by
  simp [substantial]

/-! ## Lei 23-A/2022 art. 11 -/

/-- Month addition per CC art. 279 c): same day of the month `k` months later, or the last day of
that month if it has no corresponding day.
Source: DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01). "termina às 24 horas do dia que
corresponda … mas, se no último mês não existir dia correspondente, o prazo finda no último dia
desse mês" -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 23-A/2022 [decreto] art. 17 n.º 1 (vigor 1900-01-01). "entra em vigor no dia
seguinte ao da sua publicação"; publication 2022-12-09 (DR n.º 236/2022, 3.º Suplemento). -/
def entryIntoForce : Date := Date.addDays ⟨2022, 12, 9⟩ 1

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Reference date for existing
companies: "existentes a 27 de junho de 2019". -/
def refDate : Date := ⟨2019, 6, 27⟩

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Last day to request approval
under RGICSF art. 35.º-B: "no prazo de dois meses a contar da entrada em vigor da presente lei". -/
def deadlineN1 : Date := addMonths entryIntoForce 2

theorem deadlineN1_value : deadlineN1 = ⟨2023, 2, 10⟩ := by decide +kernel

/-- The facts about a parent (mixed) financial holding company relevant to art. 11 n.ºs 1–3. -/
structure Holding where
  /-- existed on 2019-06-27 -/
  existedAtRef : Bool
  /-- date approval was requested, if any -/
  requested : Option Date

/-- What the transitional rule yields for a holding company. -/
inductive Outcome
  | notCovered            -- not existing on 2019-06-27: art. 11 does not apply
  | timely                -- applied within the deadline
  | bdpMeasures35H        -- n.º 2: BdP adopts the measures of RGICSF art. 35.º-H
  deriving DecidableEq, Repr

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.ºs 1–2 (vigor 1900-01-01). Duty to request approval
within the deadline; failing that, "o Banco de Portugal adota as medidas previstas no artigo 35.º-H
do RGICSF". -/
def outcome (h : Holding) : Outcome :=
  if !h.existedAtRef then .notCovered
  else match h.requested with
    | some d => if d ≤ deadlineN1 then .timely else .bdpMeasures35H
    | none => .bdpMeasures35H

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 3 (vigor 1900-01-01). The BdP exercises all
consolidated-supervision powers over the n.º 1 companies "durante o prazo referido nesse número":
from entry into force to the n.º 1 deadline, inclusive. -/
def bdpConsolidatedPowers (h : Holding) (today : Date) : Bool :=
  h.existedAtRef && decide (entryIntoForce ≤ today) && decide (today ≤ deadlineN1)

/-- A third-country group for art. 11 n.º 4. -/
structure ThirdCountryGroup where
  /-- operates in the EU through more than one institution -/
  institutionsInEU : Nat
  /-- total assets on 2019-06-27, cents -/
  assetsAtRef : Cents
  /-- RGICSF art. 132.º-D n.º 2 applies -/
  art132Dn2 : Bool

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Threshold "igual ou superior a
40 000 000 000 (euro)" in cents. -/
def n4Threshold : Cents := 4000000000000

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Deadline "até 30 de dezembro
de 2023". -/
def n4Deadline : Date := ⟨2023, 12, 30⟩

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Whether the group is covered. -/
def n4Covered (g : ThirdCountryGroup) : Bool :=
  decide (1 < g.institutionsInEU) && decide (n4Threshold ≤ g.assetsAtRef)

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Number of EU intermediate parent
undertakings that suffice: one, or two if RGICSF art. 132.º-D n.º 2 applies. -/
def n4IntermediateParents (g : ThirdCountryGroup) : Nat := if g.art132Dn2 then 2 else 1

/-- Source: Lei 23-A/2022 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Compliance: a covered group
must have the required intermediate parent(s) by 2023-12-30. `setUp` is the date they existed. -/
def n4Compliant (g : ThirdCountryGroup) (setUp : Option Date) : Bool :=
  !n4Covered g ||
    match setUp with
    | some d => decide (d ≤ n4Deadline)
    | none => false

theorem n4_threshold_inclusive (g : ThirdCountryGroup) (h : 1 < g.institutionsInEU)
    (ha : g.assetsAtRef = 4000000000000) : n4Covered g = true := by
  simp [n4Covered, n4Threshold, ha, h]

theorem n4_single_institution_exempt (g : ThirdCountryGroup) (h : g.institutionsInEU ≤ 1) :
    n4Compliant g none = true := by
  simp [n4Compliant, n4Covered]; omega

theorem n1_deadline_before_n4 : deadlineN1 < n4Deadline := by decide +kernel

end Law.Acts.Varios.P1781
