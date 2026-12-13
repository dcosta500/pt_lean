import Law.Common

/-!
# DL 12/2020 (regime CELE) — excluded installations, reintegration, monitoring, estimates, penalties

## Articles formalized (`DL 12/2020 [decreto]`)
30, 31, 32, 33-A, 33-B, 35, 36, 41-A.

## Triage
43 (annual report of the APA to the Commission: organisational), 46 (transitional rule to 2020/2021: spent).

## Modelling choices and readings
* Emissions are whole tonnes of CO2 equivalent (`Nat`). Where the statute separates "exceto as emissões de biomassa"
  (art. 30 n.º 1 a) and n.º 2, art. 31 n.º 1 a)) the input is the figure without biomass; art. 30 n.º 1 b) and n.º 3
  compare with the annual maximum (fixed under art. 28 n.º 1, a parameter) and say nothing about biomass, so they take
  the total figure.
* Thermal power is in kW (35 MW = 35 000 kW) so that fractions of a MW are exact.
* Dates are `Law.Date`. "Dias" are counted from the day after the event (`Date.addDays`), no business-day rule is stated.
* Euro amounts are cents; the CPI update of art. 36 n.º 4 is a parameter in milli-units (1000 = no change).
* Art. 31: for grounds a) to c) the "ano da ocorrência" is the year in which the report is due or the default happens
  (31 March), so the effect on 1 January of that year precedes the occurrence (`retroactive_abc`). The emission year is the
  previous one. The five-year periods start in 2021 and 2026, generalised to `2021 + 5k`.
* Art. 33-A: estimates use lists of verified emissions of the peers (already restricted by the caller to the right
  category, CAE, or to category A low-emission installations). Means are integer means rounded down (the text gives no
  rounding). A category with no peers is treated as "not possible to classify" and falls to the CAE rule (art. 33-A n.º 3).
  The proportional adjustment (n.º 6) takes a single event and counts the start day as active and the day of a
  suspension or revocation as inactive.
* Art. 33-B n.º 2 b): the four sub-paragraphs are applied per person, as supplied flags; i) takes precedence over ii),
  and ii) over iii); iv) applies when none of them applies, or when several persons are jointly liable.

## Findings
None. Observations: `estimate30_none_for_art27n2` (art. 30 n.º 7 has no estimate for installations excluded under art. 27
n.º 2, but art. 31 n.º 1 c) still reintegrates them), `default_penalty_is_cap_times_price` (the estimate of art. 30 n.º 7
always exceeds the cap, so the art. 35 penalty on an estimate equals price times the cap).

## Left out
* Art. 30 n.º 4 and art. 32 n.º 1–2 (methodology in EU Regulation 2018/2066), art. 31 n.º 5 beyond the chapter exclusion,
  n.º 7–8 quantities of allowances (set by the Commission), art. 33-B n.º 2 c) and d) (definitions by reference to
  directives), art. 35 n.º 5–6 and art. 36 n.º 7–8 (collection and distribution), art. 41-A n.º 4 (APA procedure).
-/

namespace Law.Acts.DL_12_2020.P002

open Law

/-! ## Shared helpers -/

/-- Last day of the five-year CELE period containing year `y` (periods 2021-2025, 2026-2030, ...), for `y ≥ 2021`. -/
def periodEnd (y : Nat) : Nat := 2021 + 5 * ((y - 2021) / 5) + 4

theorem periodEnd_2025 : periodEnd 2025 = 2025 := by decide
theorem periodEnd_2026 : periodEnd 2026 = 2030 := by decide

/-- A period of `days` days after an event on `t` ends on this date (counting from the next day). -/
def deadlineAfter (t : Date) (days : Nat) : Date := t.addDays days

/-- Paid on or before the last day. -/
def inTime (event : Date) (days : Nat) (act : Date) : Bool := decide (act.toDays ≤ (deadlineAfter event days).toDays)

/-- The annual report on emissions of year `y` is due on 31 March of the next year. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Report delivered (a submission date, if any) on or before 31 March following the emission year `y`. -/
def reportOnTime (y : Nat) (submitted : Option Date) : Bool :=
  match submitted with
  | some d => decide (d ≤ reportDeadline y)
  | none => false

/-- No timely report, or one not found satisfactory by the verifier. -/
def reportDefault (y : Nat) (submitted : Option Date) (satisfactory : Bool) : Bool :=
  !(reportOnTime y submitted) || !satisfactory

/-! ## Art. 30 — monitoring of installations excluded from CELE -/

/-- On what basis an installation is excluded (art. 27, whose text is outside this batch). -/
inductive Exclusion
  /-- art. 27 n.º 1 (the 25 000 t regime with an equivalent measure, art. 28) -/
  | art27n1
  /-- art. 27 n.º 2 (the 2 500 t condition) -/
  | art27n2
  /-- art. 27 n.º 3 (hospitals) -/
  | art27n3
  deriving DecidableEq, Repr

/-- Source: DL 12/2020 [decreto] art. 30 n.º 1 a) b) (vigor 2024-12-09). An installation excluded under art. 27 n.º 1 is
monitored to see whether in a year its emissions without biomass are ≥ 25 000 t, or its total exceeds the annual maximum. -/
def art30n1Exceeds (emisNoBiomass emisTotal cap : Nat) : Bool :=
  decide (25000 ≤ emisNoBiomass) || decide (cap < emisTotal)

/-- Source: DL 12/2020 [decreto] art. 30 n.º 2 (vigor 2024-12-09). Under art. 27 n.º 2 the test is emissions without
biomass ≥ 2 500 t. -/
def art30n2Exceeds (emisNoBiomass : Nat) : Bool := decide (2500 ≤ emisNoBiomass)

/-- Source: DL 12/2020 [decreto] art. 30 n.º 3 (vigor 2024-12-09). Hospitals are monitored against the annual maximum
(strictly above). -/
def art30n3Exceeds (emisTotal cap : Nat) : Bool := decide (cap < emisTotal)

/-- Source: DL 12/2020 [decreto] art. 30 n.º 1, 2, 3 (vigor 2024-12-09). The threshold test that the monitoring measures
are meant to assess, by basis of exclusion. -/
def monitoringExceeds (b : Exclusion) (emisNoBiomass emisTotal cap : Nat) : Bool :=
  match b with
  | .art27n1 => art30n1Exceeds emisNoBiomass emisTotal cap
  | .art27n2 => art30n2Exceeds emisNoBiomass
  | .art27n3 => art30n3Exceeds emisTotal cap

/-- Source: DL 12/2020 [decreto] art. 30 n.º 5 (vigor 2024-12-09). The verified report for emission year `y` goes to the APA
by 31 March of the following year. -/
def art30n5Deadline (y : Nat) : Date := reportDeadline y

/-- Source: DL 12/2020 [decreto] art. 30 n.º 6 (vigor 2024-12-09). The report must state the installed thermal power for
installations excluded under art. 27 n.º 1 that carry out activity 1 of annex II (fuel combustion). -/
def art30n6MustStateThermalPower (b : Exclusion) (activity1Combustion : Bool) : Bool :=
  decide (b = .art27n1) && activity1Combustion

/-- Source: DL 12/2020 [decreto] art. 30 n.º 7 (vigor 2024-12-09). If an installation excluded under art. 27 n.º 1 or 3
delivers no report by 31 March, or the verifier finds it unsatisfactory, the APA estimates its emissions as twice the
maximum fixed for that year. -/
def art30n7Estimate (b : Exclusion) (y : Nat) (submitted : Option Date) (satisfactory : Bool)
    (maxForYear : Nat) : Option Nat :=
  if b ≠ .art27n2 && reportDefault y submitted satisfactory then some (2 * maxForYear) else none

/-- Source: DL 12/2020 [decreto] art. 30 n.º 8 (vigor 2024-12-09). The article stops applying when the installation ceases
every annex II activity or its capacity falls below the annex II thresholds. -/
def art30Applies (ceasedAllActivities capacityBelowAnnexII : Bool) : Bool :=
  !ceasedAllActivities && !capacityBelowAnnexII

/-- Art. 30 n.º 7 has no estimate for installations excluded under art. 27 n.º 2. -/
theorem estimate30_none_for_art27n2 (y : Nat) (s : Option Date) (sat : Bool) (m : Nat) :
    art30n7Estimate .art27n2 y s sat m = none := by
  simp [art30n7Estimate]

/-- Whenever the estimate of art. 30 n.º 7 is made it is twice the maximum, hence above the cap when the cap is positive. -/
theorem estimate30_exceeds_cap (b : Exclusion) (y : Nat) (s : Option Date) (sat : Bool) (m e : Nat)
    (h : art30n7Estimate b y s sat m = some e) (hm : 0 < m) : m < e := by
  unfold art30n7Estimate at h
  split at h
  · injection h with h; omega
  · cases h

/-- Hospitals are tested only against the cap, so with no cap breach there is no exceedance whatever the biomass. -/
theorem hospital_within_cap (e cap : Nat) (h : e ≤ cap) : art30n3Exceeds e cap = false := by
  simp [art30n3Exceeds]; omega

/-- With the 25 000 t test, the 2 500 t test is implied: an installation at 25 000 t would also pass the lower threshold. -/
theorem art27n1_threshold_above_n2 (e : Nat) (h : 25000 ≤ e) : art30n2Exceeds e = true := by
  simp [art30n2Exceeds]; omega

/-! ## Art. 31 — reintegration into CELE -/

/-- The grounds of reintegration (art. 31 n.º 1 a) to d)). -/
inductive Ground
  | a | b | c | d
  deriving DecidableEq, Repr

/-- Source: DL 12/2020 [decreto] art. 31 n.º 1 a) (vigor 1900-01-01). Reported emissions (without biomass) ≥ 25 000 t
(art. 27 n.º 1 criterion) or ≥ 2 500 t (art. 27 n.º 2 criterion); hospitals have no such criterion. -/
def ground31a (b : Exclusion) (reportedNoBiomass : Nat) : Bool :=
  match b with
  | .art27n1 => decide (25000 ≤ reportedNoBiomass)
  | .art27n2 => decide (2500 ≤ reportedNoBiomass)
  | .art27n3 => false

/-- Source: DL 12/2020 [decreto] art. 31 n.º 1 b) (vigor 1900-01-01). A reported thermal power of at least 35 MW
(35 000 kW); no thermal power reported means no such ground. -/
def ground31b (reportedThermalKW : Option Nat) : Bool :=
  match reportedThermalKW with
  | some p => decide (35000 ≤ p)
  | none => false

/-- Source: DL 12/2020 [decreto] art. 31 n.º 1 c) (vigor 1900-01-01). No annual report, or one not found satisfactory. -/
def ground31c (y : Nat) (submitted : Option Date) (satisfactory : Bool) : Bool := reportDefault y submitted satisfactory

/-- Source: DL 12/2020 [decreto] art. 31 n.º 1 d) (vigor 1900-01-01). The equivalent measure of art. 28 ceases to be in force. -/
def ground31d (equivalentMeasureEnded : Bool) : Bool := equivalentMeasureEnded

/-- Source: DL 12/2020 [decreto] art. 31 n.º 2, 3 (vigor 1900-01-01). Effective date of the reintegration: 1 January of the
year of occurrence for a), b), c); the date of occurrence for d). -/
def effectiveDate (g : Ground) (occurrence : Date) : Date :=
  match g with
  | .d => occurrence
  | _ => ⟨occurrence.y, 1, 1⟩

/-- Source: DL 12/2020 [decreto] art. 31 n.º 4 (vigor 1900-01-01). The installation stays for the rest of the five-year
period (starting 2021 or 2026, generalised) in which it was reintegrated: last year of that period. -/
def stayUntilYear (occurrence : Date) : Nat := periodEnd occurrence.y

/-- Source: DL 12/2020 [decreto] art. 31 n.º 5 (vigor 1900-01-01). After reintegration the whole decree applies except
chapter IV. -/
def chapterApplies (chapter : Nat) : Bool := decide (chapter ≠ 4)

/-- Source: DL 12/2020 [decreto] art. 31 n.º 6 (vigor 1900-01-01). The TEGEE request is due by 30 April of the year of
reintegration (grounds a, b, c), or 30 days after the occurrence (ground d). -/
def tegeeRequestDeadline (g : Ground) (occurrence : Date) : Date :=
  match g with
  | .d => deadlineAfter occurrence 30
  | _ => ⟨occurrence.y, 4, 30⟩

/-- Source: DL 12/2020 [decreto] art. 31 n.º 7, 9 (vigor 1900-01-01). Free allocation: if an application for the relevant
period had been made and assessed by the Commission, allowances are allocated from the year of reintegration (n.º 7);
otherwise only after the TEGEE is issued and the art. 18 information submitted (n.º 9). -/
def freeAllocationAllowed (applicationAssessedByCommission tegeeIssued art18InfoSubmitted : Bool) : Bool :=
  applicationAssessedByCommission || (tegeeIssued && art18InfoSubmitted)

/-- Source: DL 12/2020 [decreto] art. 31 n.º 8 (vigor 1900-01-01). Allowances allocated under n.º 7 are deducted from the
quantity to be auctioned. -/
def auctionQuantityAfter (auction allocatedUnderN7 : Nat) : Nat := auction - allocatedUnderN7

/-- For grounds a), b), c) the effect date never follows the occurrence: reintegration is retroactive to 1 January. -/
theorem retroactive_abc (g : Ground) (hg : g ≠ .d) (o : Date) (hm : 1 ≤ o.m) (hd : 1 ≤ o.d) :
    (effectiveDate g o).key ≤ o.key := by
  cases g <;> simp [effectiveDate, Date.key] at * <;> omega

/-- For ground d) the effective date is exactly the occurrence. -/
theorem effective_d (o : Date) : effectiveDate .d o = o := rfl

/-- A reintegrated installation in 2025 stays to 2025, in 2026 to 2030. -/
theorem stay_examples : stayUntilYear ⟨2025, 3, 31⟩ = 2025 ∧ stayUntilYear ⟨2026, 3, 31⟩ = 2030 := by decide

/-- The period end is never before the year itself (for years from 2021). -/
theorem periodEnd_ge (y : Nat) (h : 2021 ≤ y) : y ≤ periodEnd y := by
  unfold periodEnd; omega

/-- The period end is within four years of the year. -/
theorem periodEnd_le (y : Nat) (h : 2021 ≤ y) : periodEnd y ≤ y + 4 := by
  unfold periodEnd; omega

/-- Chapter IV is the only chapter excluded after reintegration. -/
theorem only_chapter_iv_excluded (c : Nat) : chapterApplies c = false ↔ c = 4 := by
  simp [chapterApplies]

/-! ## Art. 32 — monitoring and reporting by operators -/

/-- Source: DL 12/2020 [decreto] art. 32 n.º 3 (vigor 2024-12-09). The verified annual report for emission year `y` is due
to the APA by 31 March of the next year. -/
def art32n3Deadline (y : Nat) : Date := reportDeadline y

/-- Source: DL 12/2020 [decreto] art. 32 n.º 4 (vigor 2024-12-09). An installation that did not operate in the year is
exempt from the report and the APA estimates its emissions as zero; otherwise there is no such estimate. -/
def art32n4Estimate (operatedInYear : Bool) : Option Nat := if operatedInYear then none else some 0

/-! ## Art. 33-A — estimate by the competent authority -/

/-- Peers whose verified emissions for the year serve for the estimate (see header). -/
structure Peers where
  /-- verified emissions of the installations in the same category (art. 19 n.º 2 of Reg. 2018/2066; for category A
  only the low-emission subset); `none` when the installation cannot be classified -/
  category : Option (List Nat)
  /-- verified emissions of installations with the same main CAE -/
  caeMain : List Nat
  /-- verified emissions of installations whose secondary CAE equals the installation's main CAE -/
  caeSecondary : List Nat
  /-- verified emissions of all installations that delivered the report -/
  delivered : List Nat

/-- Maximum of a list (0 if empty). -/
def listMax (l : List Nat) : Nat := l.foldl max 0

/-- Mean rounded down; `none` for an empty list. -/
def listMean (l : List Nat) : Option Nat :=
  match l with
  | [] => none
  | _ => some (l.sum / l.length)

/-- Source: DL 12/2020 [decreto] art. 33-A n.º 1 (vigor 2024-12-09). The APA estimates when the report is not delivered by
31 March for emission year `y`, or is found unsatisfactory (and notifies the operator). -/
def estimateTriggered (y : Nat) (submitted : Option Date) (satisfactory : Bool) : Bool :=
  reportDefault y submitted satisfactory

/-- Source: DL 12/2020 [decreto] art. 33-A n.º 4 (vigor 2024-12-09). The CAE peers are those with the same main CAE or,
failing them, those whose secondary CAE matches. -/
def caePeers (p : Peers) : List Nat := if p.caeMain.isEmpty then p.caeSecondary else p.caeMain

/-- Source: DL 12/2020 [decreto] art. 33-A n.º 2, 3, 4, 5 (vigor 2024-12-09). The base estimate: the maximum verified
emissions of the same category; if the installation cannot be classified, the mean of the same CAE class; if there are no
such installations, the mean of all that delivered their report. -/
def baseEstimate (p : Peers) : Option Nat :=
  match p.category with
  | some (x :: xs) => some (listMax (x :: xs))
  | _ =>
    match listMean (caePeers p) with
    | some m => some m
    | none => listMean p.delivered

/-- Events that cut the year (art. 33-A n.º 6 a), b), c)). -/
inductive Event
  /-- start of operation on this date -/
  | start (d : Date)
  /-- suspension of activity (documented) from this date -/
  | suspension (d : Date)
  /-- revocation or lapse of the TEGEE (art. 9 n.º 1, 2) on this date -/
  | tegeeEnd (d : Date)

/-- Days of the year `y` the installation counts as active, given the event (start day active; suspension or revocation
day inactive). -/
def activeDays (y : Nat) (e : Event) : Nat :=
  match e with
  | .start d => (Date.toDays ⟨y, 12, 31⟩ + 1) - d.toDays
  | .suspension d => d.toDays - Date.toDays ⟨y, 1, 1⟩
  | .tegeeEnd d => d.toDays - Date.toDays ⟨y, 1, 1⟩

/-- Days of year `y`. -/
def yearDays (y : Nat) : Nat := if Date.isLeap y then 366 else 365

/-- Source: DL 12/2020 [decreto] art. 33-A n.º 6 (vigor 2024-12-09). The annual estimate is adjusted in proportion to the
days of the year in which the installation was active (rounded down). -/
def prorate (est active days : Nat) : Nat := est * active / days

/-- Source: DL 12/2020 [decreto] art. 33-A n.º 6 (vigor 2024-12-09). The estimate with the proportional adjustment when one
of the events occurred. -/
def finalEstimate (p : Peers) (y : Nat) (ev : Option Event) : Option Nat :=
  match baseEstimate p, ev with
  | some e, some v => some (prorate e (activeDays y v) (yearDays y))
  | r, _ => r

/-- Source: DL 12/2020 [decreto] art. 33-A n.º 7 (vigor 2024-12-09). Within 30 days of the notification the operator may
file a new estimate based on a report verified by an accredited verifier; true when both hold. -/
def newEstimateAccepted (notified filed : Date) (verifiedByAccredited : Bool) : Bool :=
  inTime notified 30 filed && verifiedByAccredited

theorem foldl_max_ge (l : List Nat) (init : Nat) : init ≤ l.foldl max init := by
  induction l generalizing init with
  | nil => simp
  | cons a t ih => exact Nat.le_trans (Nat.le_max_left init a) (ih (max init a))

theorem mem_le_foldl_max (l : List Nat) (init x : Nat) (h : x ∈ l) : x ≤ l.foldl max init := by
  induction l generalizing init with
  | nil => cases h
  | cons a t ih =>
    simp only [List.foldl_cons]
    cases List.mem_cons.mp h with
    | inl e => subst e; exact Nat.le_trans (Nat.le_max_right init x) (foldl_max_ge t _)
    | inr m => exact ih _ m

/-- The category estimate is at least the verified emissions of every peer in the category. -/
theorem category_estimate_ge (p : Peers) (l : List Nat) (hl : p.category = some l) (hne : l ≠ [])
    (x : Nat) (hx : x ∈ l) : ∃ e, baseEstimate p = some e ∧ x ≤ e := by
  obtain ⟨a, t, rfl⟩ := List.exists_cons_of_ne_nil hne
  refine ⟨listMax (a :: t), by simp [baseEstimate, hl], ?_⟩
  exact mem_le_foldl_max _ _ _ hx

/-- With no peers at all the estimate is impossible (the text gives none). -/
theorem no_peers_no_estimate (p : Peers) (h1 : p.category = none) (h2 : p.caeMain = []) (h3 : p.caeSecondary = [])
    (h4 : p.delivered = []) : baseEstimate p = none := by
  simp [baseEstimate, h1, caePeers, h2, h3, listMean, h4]

/-- The proportional adjustment never raises the estimate. -/
theorem prorate_le (est active days : Nat) (h : active ≤ days) : prorate est active days ≤ est := by
  unfold prorate
  by_cases hd : days = 0
  · subst hd; simp
  · apply Nat.div_le_of_le_mul
    calc est * active ≤ est * days := Nat.mul_le_mul_left _ h
      _ = days * est := Nat.mul_comm _ _

/-- The adjustment is monotone in the active days. -/
theorem prorate_mono (est a b days : Nat) (h : a ≤ b) : prorate est a days ≤ prorate est b days := by
  unfold prorate
  exact Nat.div_le_div_right (Nat.mul_le_mul_left _ h)

/-- The estimate of art. 33-A and the zero estimate of art. 32 n.º 4 are different rules: an installation that did not
operate in the year is dispensed from reporting, so the art. 33-A trigger is not what applies to it (it is only
meaningful when the installation operated). -/
theorem art32n4_zero (op : Bool) (e : Nat) (h : art32n4Estimate op = some e) : e = 0 ∧ op = false := by
  unfold art32n4Estimate at h
  split at h
  · cases h
  · injection h with h; exact ⟨h.symm, by simp_all⟩

/-! ## Art. 33-B — regulated entities -/

/-- Source: DL 12/2020 [decreto] art. 33-B n.º 1 (vigor 2024-12-09). Regulated entities report their 2024 historical
emissions by 30 April 2025. -/
def historicalEmissionsDeadline : Date := ⟨2025, 4, 30⟩

/-- Source: DL 12/2020 [decreto] art. 33-B n.º 1 (vigor 2024-12-09). The report is on time if delivered on or before
30 April 2025. -/
def historicalReportOnTime (delivered : Date) : Bool := decide (delivered ≤ historicalEmissionsDeadline)

/-- Facts about a person for the "entidade regulamentada" test. -/
structure Person where
  /-- final consumer of fuel (excluded) -/
  finalConsumer : Bool
  /-- takes part in the annex V activity -/
  participates : Bool
  /-- fuel passes through a tax warehouse and the person is the authorised depositary liable for the excise duty (i) -/
  authorisedDepositaryLiable : Bool
  /-- other person liable for excise duty that became chargeable (ii) -/
  otherDebtor : Bool
  /-- other person that must be registered with the Tax Authority for excise duty, including exempt persons (iii) -/
  registeredForExcise : Bool
  /-- person designated by a Member State (iv) -/
  designated : Bool
  /-- several debtors are jointly liable for the same excise duty -/
  jointDebtors : Bool

/-- Source: DL 12/2020 [decreto] art. 33-B n.º 2 b) (vigor 2024-12-09). A regulated entity is a non-final-consumer
participant in the annex V activity in category i), else ii), else iii), else (or with joint debtors) iv). -/
def isRegulatedEntity (p : Person) : Bool :=
  !p.finalConsumer && p.participates &&
    (p.authorisedDepositaryLiable
      || (p.otherDebtor)
      || (p.registeredForExcise)
      || (p.designated && (p.jointDebtors || !(p.authorisedDepositaryLiable || p.otherDebtor || p.registeredForExcise))))

/-- A final consumer is never a regulated entity. -/
theorem final_consumer_not_regulated (p : Person) (h : p.finalConsumer = true) : isRegulatedEntity p = false := by
  simp [isRegulatedEntity, h]

/-- The designation under iv) alone makes a person regulated only if no other category applies or debtors are joint. -/
theorem designated_alone (p : Person) (hp : p.participates = true) (hf : p.finalConsumer = false)
    (h1 : p.authorisedDepositaryLiable = false) (h2 : p.otherDebtor = false) (h3 : p.registeredForExcise = false)
    (hd : p.designated = true) : isRegulatedEntity p = true := by
  simp [isRegulatedEntity, hp, hf, h1, h2, h3, hd]

/-! ## Art. 35 — penalty for breaching the equivalent measure -/

/-- Source: DL 12/2020 [decreto] art. 35 n.º 1 (vigor 1900-01-01). A penalty is due when the reported (art. 30 n.º 5) or
estimated (art. 30 n.º 7) annual emissions exceed the limit fixed for the year under art. 28 n.º 1. -/
def penalty35Due (emis cap : Nat) : Bool := decide (cap < emis)

/-- Source: DL 12/2020 [decreto] art. 35 n.º 2 (vigor 1900-01-01). The penalty is the average price of the allowances sold
at auction whose proceeds go to Portugal in the year of the emissions (cents per tonne) times the tonnes above the limit. -/
def penalty35 (avgAuctionPrice : Cents) (emis cap : Nat) : Cents := avgAuctionPrice * ((emis - cap : Nat) : Int)

/-- Source: DL 12/2020 [decreto] art. 35 n.º 4 (vigor 1900-01-01). Payment is due within 90 days from the issue of the
liquidation note. -/
def art35PaymentDeadline (noteIssued : Date) : Date := deadlineAfter noteIssued 90

/-- Source: DL 12/2020 [decreto] art. 35 n.º 4, 5 (vigor 1900-01-01). Late or no payment: default interest at the legal rate
accrues and the AT collects by compulsory process. -/
def art35Overdue (noteIssued : Date) (paid : Option Date) : Bool :=
  match paid with
  | some d => !(inTime noteIssued 90 d)
  | none => true

/-- No penalty when the emissions do not exceed the limit. -/
theorem penalty35_zero_within (price : Cents) (emis cap : Nat) (h : emis ≤ cap) : penalty35 price emis cap = 0 := by
  unfold penalty35
  have : emis - cap = 0 := by omega
  simp [this]

/-- With a positive price the penalty is positive exactly when it is due. -/
theorem penalty35_pos_iff (price : Cents) (hp : 0 < price) (emis cap : Nat) :
    0 < penalty35 price emis cap ↔ penalty35Due emis cap = true := by
  unfold penalty35 penalty35Due
  simp only [decide_eq_true_eq]
  constructor
  · intro h
    by_cases hc : cap < emis
    · exact hc
    · have : emis - cap = 0 := by omega
      simp [this] at h
  · intro hc
    have : 0 < ((emis - cap : Nat) : Int) := by omega
    exact Int.mul_pos hp this

/-- The penalty grows with the emissions. -/
theorem penalty35_mono (price : Cents) (hp : 0 ≤ price) (cap a b : Nat) (h : a ≤ b) :
    penalty35 price a cap ≤ penalty35 price b cap := by
  unfold penalty35
  apply Int.mul_le_mul_of_nonneg_left _ hp
  omega

/-- On the estimate of art. 30 n.º 7 (twice the maximum, which is the cap) the penalty is the price times the cap. -/
theorem default_penalty_is_cap_times_price (price : Cents) (cap : Nat) :
    penalty35 price (2 * cap) cap = price * (cap : Int) := by
  unfold penalty35
  have : 2 * cap - cap = cap := by omega
  rw [this]

/-! ## Art. 36 — penalty for excess emissions -/

/-- Source: DL 12/2020 [decreto] art. 36 n.º 1 (vigor 2024-12-09). Allowances for the emissions of year `y` must be
returned by 30 September of the next year. -/
def surrenderDeadline (y : Nat) : Date := ⟨y + 1, 9, 30⟩

/-- Source: DL 12/2020 [decreto] art. 36 n.º 1, 4 (vigor 2024-12-09). The penalty per tonne is € 100,00 (10 000 cents),
updated by the European consumer price index (`cpi`, milli-units, 1000 = unchanged) for situations from 1 January 2013. -/
def penalty36Rate (cpi : Int) (situation : Date) : Int :=
  if 2013 ≤ situation.y then 10000 * cpi / 1000 else 10000

/-- Source: DL 12/2020 [decreto] art. 36 n.º 1 (vigor 2024-12-09). Tonnes for which allowances were not returned by the
deadline: verified (or estimated under art. 33-A n.º 1 or 7) emissions minus allowances returned. -/
def unreturned (emis returned : Nat) : Nat := emis - returned

/-- Source: DL 12/2020 [decreto] art. 36 n.º 1, 4 (vigor 2024-12-09). The penalty for emission year `y`: the indexed rate
times the tonnes not covered. -/
def penalty36 (cpi : Int) (y : Nat) (emis returned : Nat) : Cents :=
  penalty36Rate cpi (surrenderDeadline y) * ((unreturned emis returned : Nat) : Int)

/-- Source: DL 12/2020 [decreto] art. 36 n.º 2 (vigor 2024-12-09). Paying the penalty does not discharge the duty: the
allowances to be returned the following year are the next year's emissions plus the tonnes left uncovered. -/
def obligationNextYear (nextEmis uncovered : Nat) : Nat := nextEmis + uncovered

/-- Source: DL 12/2020 [decreto] art. 36 n.º 3 (vigor 2024-12-09). The operator is named on the APA's public list when it
did not return the allowances due. -/
def onPublicList (emis returned : Nat) : Bool := decide (0 < unreturned emis returned)

/-- Source: DL 12/2020 [decreto] art. 36 n.º 5, 6, 7 (vigor 2024-12-09). Payment is due 90 days after the liquidation
note is issued; later payment bears default interest and goes to compulsory collection. -/
def art36Overdue (noteIssued : Date) (paid : Option Date) : Bool :=
  match paid with
  | some d => !(inTime noteIssued 90 d)
  | none => true

/-- Nothing is due when all emissions are covered. -/
theorem penalty36_zero_covered (cpi : Int) (y emis returned : Nat) (h : emis ≤ returned) :
    penalty36 cpi y emis returned = 0 := by
  unfold penalty36 unreturned
  have : emis - returned = 0 := by omega
  simp [this]

/-- Before 2013 the rate is the nominal 100 euros regardless of the index. -/
theorem rate_pre2013 (cpi : Int) (t : Date) (h : t.y < 2013) : penalty36Rate cpi t = 10000 := by
  unfold penalty36Rate
  have : ¬ (2013 ≤ t.y) := by omega
  simp [this]

/-- With the index at 1000 (no change) the rate is the nominal one at all dates. -/
theorem rate_unindexed (t : Date) : penalty36Rate 1000 t = 10000 := by
  unfold penalty36Rate
  split <;> simp

/-- With an index at or above 1000 the indexed penalty never falls below the nominal 100 euros per tonne. -/
theorem rate_ge_nominal (cpi : Int) (h : 1000 ≤ cpi) (t : Date) : 10000 ≤ penalty36Rate cpi t := by
  unfold penalty36Rate
  split
  · omega
  · omega

/-- The penalty grows with the shortfall. -/
theorem penalty36_mono (cpi : Int) (hc : 0 ≤ cpi) (y emis a b : Nat) (h : b ≤ a) :
    penalty36 cpi y emis a ≤ penalty36 cpi y emis b := by
  unfold penalty36 unreturned
  have hr : 0 ≤ penalty36Rate cpi (surrenderDeadline y) := by
    unfold penalty36Rate
    split
    · exact Int.ediv_nonneg (Int.mul_nonneg (by omega) hc) (by omega)
    · omega
  apply Int.mul_le_mul_of_nonneg_left _ hr
  omega

/-- The next year's obligation is never smaller than the uncovered tonnes (they are not forgiven by the penalty). -/
theorem obligation_covers_shortfall (nextEmis uncovered : Nat) : uncovered ≤ obligationNextYear nextEmis uncovered := by
  unfold obligationNextYear; omega

/-! ## Art. 41-A — remaining in CELE -/

/-- Source: DL 12/2020 [decreto] art. 41-A n.º 1 (vigor 2024-12-09). An installation in CELE because of combustion units of
total nominal thermal power above 20 MW (20 000 kW) which, by changing its production process to reduce GHG emissions,
no longer reaches the threshold may remain in CELE at the operator's option. -/
def mayRemain (wasInDueToCombustion : Bool) (formerPowerKW newPowerKW : Nat) (changedProcessToReduceEmissions : Bool)
    (operatorOpts : Bool) : Bool :=
  wasInDueToCombustion && decide (20000 < formerPowerKW) && decide (newPowerKW ≤ 20000)
    && changedProcessToReduceEmissions && operatorOpts

/-- Source: DL 12/2020 [decreto] art. 41-A n.º 2, 3 (vigor 2024-12-09). It may remain until the end of the five-year period
in course and of the next one after the change of process; the operator asks the APA to remain until a chosen end year,
which cannot exceed that limit. -/
def maxRemainYear (changeYear : Nat) : Nat := periodEnd changeYear + 5

/-- Source: DL 12/2020 [decreto] art. 41-A n.º 3 (vigor 2024-12-09). The requested end year is admissible when it does not
exceed the limit of n.º 2 (and is not before the change). -/
def requestedEndAdmissible (changeYear requestedEnd : Nat) : Bool :=
  decide (changeYear ≤ requestedEnd) && decide (requestedEnd ≤ maxRemainYear changeYear)

/-- A change in 2023 can keep the installation in CELE to the end of 2030 at most (the period 2021-2025 and the next). -/
theorem remain_example : maxRemainYear 2023 = 2030 := by decide

/-- The maximum stay is between five and nine years after the change (for changes from 2021). -/
theorem maxRemain_bounds (y : Nat) (h : 2021 ≤ y) : y + 5 ≤ maxRemainYear y ∧ maxRemainYear y ≤ y + 9 := by
  unfold maxRemainYear periodEnd; omega

end Law.Acts.DL_12_2020.P002
