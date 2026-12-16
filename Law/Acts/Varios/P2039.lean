import Law.Common

/-!
# Varios batch 2039 — DRR 1/2024/M, DRR 21/2024/A, Despacho 18897/2009, Despacho 5988/2021,
# Despacho 8772/2026, DN 10/2001

## Articles formalized (text read from `data/dre.sqlite3`)
* `DRR 1/2024/M [decreto] art. 1` (vigor 2024-10-11): preventive measures — for two years, the listed
  acts in the delimited area need prior authorisation of the SREI (`needsAuthorisation`).
* `DRR 1/2024/M [decreto] art. 1-A` (vigor 2024-10-11): the three zones and what new construction can
  be authorised in each (`constructionAuthorisable`), and the geological study duty (n.º 1).
* `DRR 21/2024/A [decreto] art. 5`: which service commissions are maintained (`commissionMaintained`).
* `DRR 21/2024/A [decreto] art. 6`: 90-day transfer of archives from entry into force (`archiveDeadline`).
* `Despacho 18897/2009 [anexo] art. 14 / art. 16`: apostille fee = 1/10 UC; exemption for proven
  economic insufficiency (`apostilleFee`).
* `Despacho 5988/2021 [corpo] art. 6`: Parcela 1 (100 % up to 150 000 € per municipality, pro rata if
  the allocation is exceeded) and Parcela 2 (pro rata of the remaining allocation by excess spend).
* `Despacho 5988/2021 [corpo] art. 8`: 20 working days to decide, 5 working days to notify.
* `Despacho 5988/2021 [corpo] art. 10`: advance of 65 % of the approved support, max 97 500 €.
* `Despacho 5988/2021 [corpo] art. 12 c)`: keep documents three years from the Programme's closure.
* `Despacho 8772/2026 [decreto] art. 4`: structure limits (3 departments, ≤ 17 flexible units,
  ≤ 13 subunits, one multidisciplinary team).
* `Despacho 8772/2026 [decreto] art. 7`: recruitment conditions and pay of 3rd-grade intermediate
  managers.
* `DN 10/2001 [anexo] arts. 4, 6, 8, 9, 10, 11, 13`: access conditions (investment > 100 000 €,
  ≥ 5 years monitoring), the 12 % cap on unforeseen expenses, the 75 % subsidy, the 15-day reply
  and the 2006-06-30 closing date, the 90-day decision deadline (interrupted by requests), the
  30-day protocol / 15-day excuse, payment conditions (25 % / 10 %), and the promoters' deadlines
  (180 days to start, one year to report, six years no alienation).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). The UC is a parameter.
* Calendar-day periods use `Date.addDays`; how the CPA would count them (and whether it excludes
  weekends) was not read, so the counting rule is a stated modelling choice. Despacho 5988/2021
  art. 8 says "dias úteis": weekends are skipped and holidays are a parameter `hol`.
* Year periods: same day and month `n` years later, clamped to the last day of the month (modelling
  choice, no counting rule was read).
* "Durante o prazo de dois anos" (DRR 1/2024/M art. 1): the article does not say from when; the
  start date is a parameter. The act enters into force "no dia seguinte ao da sua publicação"
  (art. 4), and the DB header gives publication 2024-01-04, so `drr1EntryIntoForce = 2024-01-05`.
* DRR 21/2024/A enters into force the day after publication (art. 9); header date 2024-11-26.
* Judgment calls ("afetem a integridade", conclusions of the geological study, "benefício colectivo",
  "não lhe é imputável", "aptidão para … funções de direção", economic insufficiency under
  Lei 34/2004 art. 8.º-A) are named `Bool` inputs.
* Despacho 5988/2021 art. 6 Parcela 2 is capped at each applicant's excess spend, because art. 5 n.º 1
  (read) makes the support a "reembolso de custos elegíveis efetivamente incorridos e pagos";
  `parcela2Literal_can_exceed_excess` shows the uncapped literal pro-rata can pay more than the
  excess when the leftover allocation is larger than the total excess.
* DN 10/2001 art. 10 n.º 3 "interrompido": interruption restarts the 90 days; the restart date
  (taken as the date the requested elements are delivered) is an input.

## Theorems
* `zone1_never`, `zone2_imp_zone3`: zone 1 bars all new building; anything authorisable in zone 2 is
  authorisable in zone 3. `cover_descriptions_not_partition`: the cover-height descriptions of 1-A
  (≤ 15; "entre 15 e 30"; > 30) overlap at 15 m if "entre" is inclusive and leave 30 m out if it
  is exclusive.
* `superior1_not_maintained`: art. 5 of DRR 21/2024/A does not cover 1st-grade superior posts.
* `advance_cap_threshold`: the 97 500 € advance cap is 65 % of 150 000 € (the per-municipality
  limit): it never binds on a single-municipality Parcela 1, and always binds above it.
* `parcela1_le_spend`, `parcela1_le_limit`, `parcela2_zero_below_limit`, `support_le_spend`.
* `addBD_add`, `notification_deadline`: decision + notification fit in 25 working days from the
  submission deadline (absent suspension).
* `eligibleTotal_le`, `subsidy_le_84pct`: DN 10/2001 subsidy ≤ 84 % of the a)–d) expenses.
* `lastInstalment_min`, `investment_threshold_strict`.

## Notes (not findings)
* DRR 1/2024/M art. 1 n.º 1 e), f), h), j) are "(Revogado.)" and are not encoded. With entry into
  force on 2024-01-05, two years run to `drr1Expiry` = 2026-01-05 under the stated year rule; the
  DB snapshot (2026-12-09) is later. Whether the measures were extended (Lei 31/2014 art. 52) was not
  read.
* Despacho 18897/2009 art. 16 n.º 1 exempts "emissão ou verificação" while art. 14 n.º 1 charges
  "emissão" and "consulta ao registo"; verification is read as the consultation (same fee).
* Despacho 8772/2026 art. 7 n.º 5 "sem direto a despesas de representação": typo for "direito".
* DN 10/2001 art. 11 n.º 6 excepts n.º 7, which concerns advances and component b); read as allowing
  an advance to change the instalment profile. The whole DN 10/2001 call closed by 2006-06-30
  (art. 9 n.º 5), so the regime is spent; it is formalized because the text carries the rules.
* Despacho 5988/2021 art. 12 cites "Regulamento (UE) n.º 2012/2002 do Conselho" (a 2002 Council
  regulation is EC, as art. 9 writes it); harmless.

## Triaged
DRR 37/2020/M art. 4, DRR 20/2020/M arts. 4 and 6, DRR 21/2024/A anexo arts. 14 and 30.

## Findings
None.
-/

namespace Law.Acts.Varios.P2039

open Law

/-! ## Calendar helpers -/

/-- Same day and month `n` years later, clamped to the month's last day (modelling choice). -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Next working day after `t`: not Saturday/Sunday and not a holiday `hol` (fuel 31). -/
def nextBD (hol : Date → Bool) (t : Date) : Date :=
  go 31 (t.addDays 1)
where
  go : Nat → Date → Date
  | 0, d => d
  | n + 1, d => if d.weekday < 5 && !hol d then d else go n (d.addDays 1)

/-- `k` working days after `t`. -/
def addBD (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextBD hol (addBD hol t k)

theorem addBD_add (hol : Date → Bool) (t : Date) (a b : Nat) :
    addBD hol t (a + b) = addBD hol (addBD hol t a) b := by
  induction b with
  | zero => rfl
  | succ b ih =>
    show nextBD hol (addBD hol t (a + b)) = nextBD hol (addBD hol (addBD hol t a) b)
    rw [ih]

/-! ## DRR 1/2024/M -/

/-- Entry into force of DRR 1/2024/M: art. 4 "no dia seguinte ao da sua publicação", publication
2024-01-04 (DR header). -/
def drr1EntryIntoForce : Date := ⟨2024, 1, 5⟩

/-- Acts subject to prior authorisation (art. 1 n.º 1, non-revoked alíneas) and `other`. -/
inductive PrevAct
  | newHousingCluster      -- a)
  | buildingWorks          -- b) construção, reconstrução, ampliação, demolição
  | exploitations          -- c)
  | majorEarthworks        -- d) aterros ou escavações, alterações importantes
  | newRoadsOrLines        -- g)
  | waterWorks             -- i)
  | otherActivity          -- k) only if it affects the area's integrity (judgment)
  | other
  deriving DecidableEq, Repr

/-- Source: DRR 1/2024/M [decreto] art. 1 n.º 1 (vigor 2024-10-11). Prior SREI authorisation is
needed for the listed acts inside the delimited area during two years from `start`; k) applies only
if the activity `affectsIntegrity`. n.º 2: the authorisation does not dispense other legal
requirements (not modelled). -/
def needsAuthorisation (start day : Date) (inArea : Bool) (a : PrevAct)
    (affectsIntegrity : Bool) : Bool :=
  inArea && decide (start ≤ day) && decide (day < addYears start 2) &&
    match a with
    | .other => false
    | .otherActivity => affectsIntegrity
    | _ => true

/-- Two years after entry into force (if the period is counted from it). -/
def drr1Expiry : Date := addYears drr1EntryIntoForce 2

example : drr1Expiry = ⟨2026, 1, 5⟩ := by decide

theorem drr1_lapsed_at_snapshot (a : PrevAct) (b : Bool) :
    needsAuthorisation drr1EntryIntoForce snapshot true a b = false := by
  cases a <;> cases b <;> decide

inductive Zone | z1 | z2 | z3
  deriving DecidableEq, Repr

structure NewBuilding where
  floors : Nat
  hasBasement : Bool
  deriving Repr

/-- Source: DRR 1/2024/M [decreto] art. 1-A n.º 1, n.º 2 (vigor 2024-10-11). Zone 1: no new
construction. Zone 2: only light structures (houses and buildings up to 2 floors, no basements),
subject to the conclusions of the detailed geological-geotechnical study submitted with the project.
Zone 3: constructions with basements may be authorised, subject to the study. -/
def constructionAuthorisable (z : Zone) (b : NewBuilding) (studySubmitted studyFavourable : Bool) :
    Bool :=
  match z with
  | .z1 => false
  | .z2 => studySubmitted && studyFavourable && decide (b.floors ≤ 2) && !b.hasBasement
  | .z3 => studySubmitted && studyFavourable

theorem zone1_never (b : NewBuilding) (s f : Bool) :
    constructionAuthorisable .z1 b s f = false := rfl

theorem zone2_imp_zone3 (b : NewBuilding) (s f : Bool) :
    constructionAuthorisable .z2 b s f = true → constructionAuthorisable .z3 b s f = true := by
  cases s <;> cases f <;> simp [constructionAuthorisable]

theorem study_required (z : Zone) (b : NewBuilding) (f : Bool) :
    constructionAuthorisable z b false f = false := by cases z <;> rfl

/-- Cover-height descriptions of art. 1-A n.º 2, in metres; `inclusive` is the reading of "entre". -/
def coverZones (inclusive : Bool) (h : Nat) : List Zone :=
  (if h ≤ 15 then [Zone.z1] else []) ++
  (if (inclusive && 15 ≤ h && h ≤ 30) || (!inclusive && 15 < h && h < 30) then [Zone.z2] else []) ++
  (if 30 < h then [Zone.z3] else [])

/-- Neither reading of "entre 15 e 30" makes the three descriptions a partition. -/
theorem cover_descriptions_not_partition :
    coverZones true 15 = [Zone.z1, Zone.z2] ∧ coverZones false 30 = [] := by decide

/-! ## DRR 21/2024/A -/

inductive Grade | superior1 | superior2 | intermediate1 | intermediate2
  deriving DecidableEq, Repr

/-- Source: DRR 21/2024/A [decreto] art. 5 (vigor 1900-01-01). Commissions of SRMP managers in
2nd-grade superior and 1st/2nd-grade intermediate posts are maintained, despite restructuring,
provided the successor post is of the same level. -/
def commissionMaintained (g : Grade) (successor : Option Grade) : Bool :=
  g != .superior1 && successor == some g

theorem superior1_not_maintained (s : Option Grade) :
    commissionMaintained .superior1 s = false := rfl

/-- DRR 21/2024/A entry into force: art. 9 "no dia seguinte ao da sua publicação" (2024-11-26). -/
def drr21EntryIntoForce : Date := ⟨2024, 11, 27⟩

/-- Source: DRR 21/2024/A [decreto] art. 6 n.º 2 (vigor 1900-01-01). Archives, document collections,
software and databases are transferred within 90 days of entry into force (n.º 1: rights and
obligations pass automatically, with no formalities). -/
def archiveDeadline (entry : Date) : Date := entry.addDays 90

example : archiveDeadline drr21EntryIntoForce = ⟨2025, 2, 25⟩ := by decide +kernel

/-! ## Despacho 18897/2009 -/

/-- Source: Despacho 18897/2009 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Fee for issuing an
apostille or consulting the register: one tenth of the UC (exact, in units of 1/10 cent). -/
def apostilleBaseFeeTenths (uc : Cents) : Int := uc

/-- Source: Despacho 18897/2009 [anexo] art. 16 n.º 1 (vigor 2021-08-17). Applicants who prove
economic insufficiency (assessed under Lei 34/2004 art. 8.º-A, an input) pay nothing; otherwise
1/10 UC (in units of 1/10 cent). -/
def apostilleFee (uc : Cents) (insufficiencyProven : Bool) : Int :=
  if insufficiencyProven then 0 else apostilleBaseFeeTenths uc

theorem apostilleFee_le (uc : Int) (h : 0 ≤ uc) (b : Bool) :
    0 ≤ apostilleFee uc b ∧ apostilleFee uc b ≤ apostilleBaseFeeTenths uc := by
  cases b <;> simp [apostilleFee, apostilleBaseFeeTenths] <;> omega

/-! ## Despacho 5988/2021 -/

/-- 150 000 € per municipality. -/
def limitPerMunicipality : Cents := 15000000

/-- Source: Despacho 5988/2021 [corpo] art. 6 a) (vigor 1900-01-01). Parcela 1 before any
adjustment: 100 % of eligible spend up to 150 000 € × number of municipalities (1 for an individual
application). -/
def parcela1Cap (spend : Cents) (nMun : Nat) : Cents :=
  min spend (limitPerMunicipality * nMun)

/-- Source: Despacho 5988/2021 [corpo] art. 6 a) i), ii) (vigor 1900-01-01). If the sum of all
uncapped Parcela 1 amounts (`total1`) exceeds the global allocation `dot`, the rate is adjusted pro
rata (floor). -/
def parcela1 (spend : Cents) (nMun : Nat) (total1 dot : Cents) : Cents :=
  if total1 ≤ dot then parcela1Cap spend nMun
  else parcela1Cap spend nMun * dot / total1

/-- Excess of an applicant's spend over its Parcela 1 limit. -/
def excess (spend : Cents) (nMun : Nat) : Cents :=
  max 0 (spend - limitPerMunicipality * nMun)

/-- Literal Parcela 2: leftover allocation `left` shared in proportion to excess spend
(`totalExcess` = sum over all applicants). -/
def parcela2Literal (spend : Cents) (nMun : Nat) (left totalExcess : Cents) : Cents :=
  if totalExcess ≤ 0 then 0 else excess spend nMun * left / totalExcess

/-- Source: Despacho 5988/2021 [corpo] art. 6 b) (vigor 1900-01-01). Parcela 2: pro-rata of the
allocation left after Parcela 1, among applications with spend above the a) limit, in proportion to
the excess; capped at the excess (art. 5 n.º 1: reimbursement of costs incurred). -/
def parcela2 (spend : Cents) (nMun : Nat) (left totalExcess : Cents) : Cents :=
  min (excess spend nMun) (parcela2Literal spend nMun left totalExcess)

/-- Pro-rating by `d / t < 1` never increases a non-negative amount. -/
theorem prorata_le (c d t : Int) (h0 : 0 ≤ c) (hd : 0 ≤ d) (h : ¬ t ≤ d) : c * d / t ≤ c := by
  have ht : 0 < t := by omega
  apply Int.ediv_le_of_le_mul ht
  have := Int.mul_le_mul_of_nonneg_left (show d ≤ t by omega) h0
  omega

theorem parcela1_le_cap (s : Int) (n : Nat) (t d : Int) (hs : 0 ≤ s) (hd : 0 ≤ d) :
    parcela1 s n t d ≤ parcela1Cap s n := by
  have h0 : (0 : Int) ≤ parcela1Cap s n := by
    show (0 : Int) ≤ min s (15000000 * (n : Int)); omega
  unfold parcela1
  by_cases h : (t : Int) ≤ d
  · simp only [h, if_true]; exact Int.le_refl _
  · simp only [h, if_false]; exact prorata_le _ _ _ h0 hd h

theorem parcela1_le_spend (s : Int) (n : Nat) (t d : Int) (hs : 0 ≤ s) (hd : 0 ≤ d) :
    parcela1 s n t d ≤ s := by
  have := parcela1_le_cap s n t d hs hd
  have : (parcela1Cap s n : Int) ≤ s := by
    show min s (15000000 * (n : Int)) ≤ s; omega
  unfold Cents at *; omega

theorem parcela1_le_limit (s : Int) (n : Nat) (t d : Int) (hs : 0 ≤ s) (hd : 0 ≤ d) :
    parcela1 s n t d ≤ limitPerMunicipality * n := by
  have := parcela1_le_cap s n t d hs hd
  have : (parcela1Cap s n : Int) ≤ 15000000 * n := by
    show min s (15000000 * (n : Int)) ≤ 15000000 * n; omega
  show (parcela1 s n t d : Int) ≤ 15000000 * n
  unfold Cents at *; omega

theorem parcela2_zero_below_limit (s : Int) (n : Nat) (l te : Int)
    (h : s ≤ limitPerMunicipality * n) : parcela2 s n l te ≤ 0 := by
  have h' : s ≤ 15000000 * (n : Int) := h
  show min (max 0 (s - 15000000 * (n : Int))) (parcela2Literal s n l te) ≤ (0 : Int)
  omega

/-- Total support never exceeds spend (when Parcela 1 is not pro-rated, which is when there is any
leftover for Parcela 2). -/
theorem support_le_spend (s : Int) (n : Nat) (t d l te : Int) (htd : t ≤ d) :
    parcela1 s n t d + parcela2 s n l te ≤ s := by
  have h1 : (parcela1 s n t d : Int) = min s (15000000 * (n : Int)) := by
    unfold parcela1; simp only [htd, if_true]; rfl
  have h2 : (parcela2 s n l te : Int) ≤ max 0 (s - 15000000 * (n : Int)) := Int.min_le_left _ _
  unfold Cents at *; omega

/-- Literal Parcela 2 can exceed the excess: one applicant, 10 € over the limit, 1 000 € leftover. -/
theorem parcela2Literal_can_exceed_excess :
    parcela2Literal 15001000 1 100000 1000 = 100000 ∧ excess 15001000 1 = 1000 := by decide

/-- Source: Despacho 5988/2021 [corpo] art. 8 n.º 1, n.º 3 (vigor 1900-01-01). Decision within 20
working days of the submission deadline (suspension days added, an input), notification within 5
working days of the decision. -/
def decisionDeadline (hol : Date → Bool) (submissionDeadline : Date) (suspendedBD : Nat) : Date :=
  addBD hol submissionDeadline (20 + suspendedBD)

/-- Source: Despacho 5988/2021 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Notification within 5
working days of the date the decision is issued. -/
def notificationDeadline (hol : Date → Bool) (decisionDate : Date) : Date :=
  addBD hol decisionDate 5

theorem notification_deadline (hol : Date → Bool) (t : Date) :
    notificationDeadline hol (decisionDeadline hol t 0) = addBD hol t 25 := by
  unfold notificationDeadline decisionDeadline
  rw [← addBD_add]

/-- Source: Despacho 5988/2021 [corpo] art. 10 n.º 1 a) (vigor 1900-01-01). Advance: 65 % of the
approved support, at most 97 500 € (floor to the cent). -/
def advance (approved : Cents) : Cents := min (approved * 65 / 100) 9750000

/-- Up to 150 000 € approved (the Parcela 1 limit of one municipality) the advance is the full
65 %; above it, the 97 500 € cap applies. -/
theorem advance_cap_threshold (x : Int) :
    (x ≤ limitPerMunicipality → advance x = x * 65 / 100) ∧
    (limitPerMunicipality < x → advance x = 9750000) := by
  unfold advance limitPerMunicipality; unfold Cents at *; omega

/-- Source: Despacho 5988/2021 [corpo] art. 12 c) (vigor 1900-01-01). Documents must be kept for
three years from the Programme's closure date. -/
def keepDocumentsUntil (programmeClosure : Date) : Date := addYears programmeClosure 3

/-! ## Despacho 8772/2026 -/

structure MunicipalStructure where
  departments : Nat
  flexibleUnits : Nat   -- 2nd- and 3rd-grade units (divisions, núcleos/gabinetes)
  subunits : Nat
  multidisciplinaryTeams : Nat
  deriving Repr

/-- Source: Despacho 8772/2026 [decreto] art. 4 n.º 1, n.º 2 (vigor 1900-01-01). Mixed model: three
nuclear departments, at most 17 flexible organic units, at most 13 subunits, one permanent
multidisciplinary team. -/
def structureCompliant (s : MunicipalStructure) : Bool :=
  s.departments == 3 && decide (s.flexibleUnits ≤ 17) && decide (s.subunits ≤ 13) &&
    s.multidisciplinaryTeams == 1

structure Candidate3 where
  publicWorkerIndefinite : Bool
  adequateDegree : Bool
  competenceAndAptitude : Bool   -- judgment
  yearsInDegreePosts : Nat
  deriving Repr

/-- Source: Despacho 8772/2026 [decreto] art. 7 n.º 4 (vigor 1900-01-01). 3rd-grade intermediate
managers are recruited by competition among public workers with an indefinite bond, holding an
adequate degree, with competence and aptitude, and at least two years in degree-level posts. -/
def eligible3rdGrade (c : Candidate3) : Bool :=
  c.publicWorkerIndefinite && c.adequateDegree && c.competenceAndAptitude &&
    decide (2 ≤ c.yearsInDegreePosts)

/-- Source: Despacho 8772/2026 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Pay: the 5th position of the
técnico superior career (`tsPay` a parameter), no representation allowance. -/
def pay3rdGrade (tsPay : Nat → Cents) : Cents × Cents := (tsPay 5, 0)

/-! ## DN 10/2001 -/

structure Project where
  investment : Cents
  collectiveBenefit : Bool
  monitoringYears : Nat
  financingSecured : Bool
  procurementAndEnvCompliant : Bool
  deriving Repr

structure Promoter where
  taxAndSocialRegular : Bool
  accountsUpToDate : Bool
  scientificMeritOrAgreement : Bool
  deriving Repr

/-- Source: DN 10/2001 [anexo] art. 4 n.º 1, n.º 2 (vigor 1900-01-01). Access conditions: promoter
regularised, accounts up to date, scientific merit (or agreement); project investment above
100 000 €, collective benefit, ≥ 5 years of monitoring, financing secured, legal compliance. -/
def accessOk (p : Promoter) (j : Project) : Bool :=
  p.taxAndSocialRegular && p.accountsUpToDate && p.scientificMeritOrAgreement &&
    decide (10000000 < j.investment) && j.collectiveBenefit && decide (5 ≤ j.monitoringYears) &&
    j.financingSecured && j.procurementAndEnvCompliant

theorem investment_threshold_strict (p : Promoter) (j : Project) (h : j.investment = 10000000) :
    accessOk p j = false := by
  simp [accessOk, h]

/-- Source: DN 10/2001 [anexo] art. 6 (vigor 2003-02-20). Eligible expenses: a)–d) in full
(`base`), plus unforeseen expenses (incl. price revisions) up to 12 % of `base`. -/
def eligibleTotal (base unforeseen : Cents) : Cents :=
  base + min unforeseen (base * 12 / 100)

theorem eligibleTotal_le (b u : Int) : eligibleTotal b u ≤ b + b * 12 / 100 := by
  unfold eligibleTotal; unfold Cents at *; omega

/-- Source: DN 10/2001 [anexo] art. 8 (vigor 1900-01-01). Non-repayable subsidy of 75 % of the
eligible investment (exact, 10⁻⁵ cent). -/
def subsidy (eligible : Cents) : Int := scaled eligible 75000

theorem subsidy_le_84pct (b u : Int) :
    subsidy (eligibleTotal b u) ≤ scaled b 84000 := by
  unfold subsidy scaled eligibleTotal
  have : min u (b * 12 / 100) * 100 ≤ b * 12 := by omega
  have h2 : (b + min u (b * 12 / 100)) * 75000 * 100 ≤ b * 84000 * 100 := by
    have : (b + min u (b * 12 / 100)) * 100 ≤ b * 112 := by omega
    have := Int.mul_le_mul_of_nonneg_right this (show (0:Int) ≤ 75000 by decide)
    omega
  omega

/-- Source: DN 10/2001 [anexo] art. 9 n.º 3, n.º 4 (vigor 1900-01-01). The promoter must answer a
request within 15 days (or the period fixed, `fixed`); no answer equals withdrawal unless the
promoter shows it is not imputable to him. Returns whether the application is withdrawn. -/
def withdrawn (fixed : Option Nat) (daysElapsed : Nat) (answered notImputable : Bool) : Bool :=
  !answered && decide (fixed.getD 15 < daysElapsed) && !notImputable

/-- Source: DN 10/2001 [anexo] art. 9 n.º 5 (vigor 1900-01-01). Applications close on 2006-06-30, or an
earlier date set by the manager. -/
def closingDate (managerDate : Option Date) : Date :=
  match managerDate with
  | some d => if d < ⟨2006, 6, 30⟩ then d else ⟨2006, 6, 30⟩
  | none => ⟨2006, 6, 30⟩

/-- Source: DN 10/2001 [anexo] art. 10 n.º 3 (vigor 2003-02-20). Decision within 90 days from
submission of the complete file; each request for clarification interrupts (restarts) the period,
counted again from `lastRestart` (input). `none` when the file is incomplete. -/
def decisionDeadlineDN (submission : Date) (complete : Bool) (lastRestart : Option Date) :
    Option Date :=
  if complete then some ((lastRestart.getD submission).addDays 90) else none

/-- Source: DN 10/2001 [anexo] art. 11 n.º 1, n.º 2 (vigor 2003-02-20). Protocol within 30 days of
receiving notice of the grant; otherwise the right is lost unless, within the next 15 days, the
promoter proves the failure is not imputable to him. -/
def rightLost (daysToProtocol : Option Nat) (proofWithinDays : Option Nat) : Bool :=
  match daysToProtocol with
  | some d => if d ≤ 30 then false else !(match proofWithinDays with
      | some p => decide (p ≤ 15)
      | none => false)
  | none => !(match proofWithinDays with
      | some p => decide (p ≤ 15)
      | none => false)

/-- Source: DN 10/2001 [anexo] art. 11 n.º 3, n.º 5 (vigor 2003-02-20). First instalment only after
25 % of the eligible investment planned for the first year is realised, and with tax and social
security status regularised. -/
def firstInstalmentPayable (realised plannedYear1 : Cents) (regular : Bool) : Bool :=
  regular && decide (plannedYear1 * 25 ≤ realised * 100)

/-- Source: DN 10/2001 [anexo] art. 11 n.º 6 (vigor 2003-02-20). The last instalment of the
component a) support must be at least 10 % of that support (save n.º 7 advances, `advanceAgreed`). -/
def lastInstalmentOk (supportA lastInstalment : Cents) (advanceAgreed : Bool) : Bool :=
  advanceAgreed || decide (supportA * 10 ≤ lastInstalment * 100)

theorem lastInstalment_min (s l : Int) (h : lastInstalmentOk s l false = true) :
    s * 10 ≤ l * 100 := by
  simpa [lastInstalmentOk] using h

/-- Source: DN 10/2001 [anexo] art. 13 b), c) (vigor 1900-01-01). Execution must start within 180 days
of the protocol; the component a) report is due one year after its conclusion. -/
def startDeadline (protocol : Date) : Date := protocol.addDays 180

/-- Source: DN 10/2001 [anexo] art. 13 c), d) (vigor 1900-01-01). Report on component a) due one year
after its conclusion; annual reports on component b) for at least `5` years. -/
def reportDeadline (conclusionA : Date) : Date := addYears conclusionA 1
def minAnnualReportsB : Nat := 5

/-- Source: DN 10/2001 [anexo] art. 13 i) (vigor 1900-01-01). Subsidised equipment may not be sold
without the manager's prior authorisation within six years of acquisition. -/
def saleAllowed (acquired saleDay : Date) (authorised : Bool) : Bool :=
  authorised || decide (addYears acquired 6 ≤ saleDay)

end Law.Acts.Varios.P2039
