import Law.Common

/-!
# Portaria 134-A/2022: PRR support for new RNCCI / RNCP responses (anexo), articles 8 to 37 (batch 007)

## Articles formalized
* 8: the three eligible project types (infrastructure works; EAD of mental-health RNCCI; ECCI), and the
  energy-efficiency tier (20 % above DL 101-D/2020) required of new builds.
* 13 n.º 3 l): the application period fixed by the aviso may not exceed 40 working days from publication.
* 14 n.º 4: the period to supply missing documents, fixed in the aviso, is at least three working days.
* 16 n.ºs 2 and 4: odd-sized commission chaired by an ARS member; answers to extra requests within at most
  three working days, under penalty of exclusion.
* 18 n.ºs 3 and 4: five working days to sign the contract, else the procedure ends for that project and the ARS
  may turn to the next-ranked project; assignment of the contract only with grounds and ARS consent.
* 19 n.º 1 e), f) and n.º 2: minimum allocation periods (20 years for art. 8 a), 8 years for 8 b), c)), ban on
  alienation within the period, encumbrance in favour of a credit institution with prior authorisation.
* 22: grounds for unilateral resolution, prior notice to comply (unless impossible), repayment with legal-rate
  interest and the two-year ban on State financial support.
* 24, 32, 36: project requirements of chapters II, III and IV (minimum 10 places per EAD, 20 per ECCI).
* 25, 33, 37: 100 % of the eligible value, with per-bed / per-place ceilings (art. 25, plus the ACSS uplift of up
  to 15 %) or a flat ceiling of 100 000 € (arts. 33 and 37).
* 28 b) and e): the counted increase in beds / places is capped at the aviso's maximum; a longer allocation
  commitment is valued only when it exceeds the art. 19 minimum for the project type.

## Modelling choices and readings
* Working-day periods are counted by the caller (elapsed working days as `Nat`); no calendar is imposed.
* Year periods (19 n.º 1 e), 22 n.º 2) end on the same day and month `n` years later (`addYears`); a 29 February
  start gives an invalid end date that still sorts correctly between 28 February and 1 March.
* Judgment facts ("motivos devidamente fundamentados", "cumprimento desadequado", "prazo razoável", whether the
  ACSS decides the uplift, whether compliance became impossible) are `Bool` inputs.
* 25 n.º 4 "serão majorados até 15 %, mediante decisão da ACSS": the uplift is an amount chosen by the ACSS,
  admissible only when the beneficiary shows the contractual value is insufficient, and at most 15 % of the
  ceiling of n.º 2. Amounts in cents; the 15 % test is exact (`extra * 100000 ≤ cap * 15000`).
* 22 n.º 2: the legal interest rate is a parameter (milli-percent, applied once to the amount received; the
  statute does not give the accrual period here), so the repayment is exact in units of 10⁻⁵ cent.
* 22 n.º 2 "nos dois anos seguintes": the ban runs from the resolution date (inclusive) to the same date two years
  later (exclusive).
* 28 a), c), d) are weighed by the commission without a formula; only b) and e) are encoded.
* Arts. 13 (other than n.º 3 l)), 14 n.ºs 1-3, 5, 16 n.ºs 1, 3, 5-9 and 18 n.ºs 1-2 are procedure / content
  lists with no decidable condition and are left as prose.

## Notes (not findings)
* 14 n.º 4 sets a floor of three working days for missing documents, while 16 n.º 4 sets a ceiling of three
  working days for the commission's extra requests: the only common value is 3 (`docs_periods_meet_at_three`).
* 22 n.º 3 says "Antes da prática do ato previsto no número anterior, com fundamento no disposto em qualquer das
  alíneas do n.º 1": the act grounded on n.º 1 is the resolution itself (n.º 2 states its effects); read as prior
  notice before resolution. A notice "para cumprir" fits n.º 1 d) (false information) poorly; the exception
  "salvo quando o cumprimento se tenha tornado impossível" covers it.
* 19 n.º 1 e) i) bars alienation "sem prejuízo do disposto no n.º 2", but n.º 2 only allows encumbrance, not
  alienation (`alienation_never_within_period`).
* The flat ceilings of arts. 33 and 37 are the same 100 000 €, but the minimum team sizes differ (10 / 20 places),
  so at the minimum size the ceiling per place is 10 000 € for an EAD and 5 000 € for an ECCI, against 25 000 €
  per mental-health place built under art. 25 n.º 2 d) (`ead_cap_per_place`, `ecci_cap_per_place`).
* Art. 8 a) and art. 24 n.º 1 b) agree: the 20 % energy tier binds only new builds (`art8_art24_energy_agree`);
  arts. 32 e) / 36 d) only require compliance with DL 101-D/2020 "quando aplicável".

## Findings
None.
-/

namespace Law.Acts.Portaria_134_A_2022.P007

open Law

/-! ## Art. 8: project types -/

/-- Kind of works in an art. 8 a) infrastructure project. -/
inductive WorksKind | newBuild | expansion | remodel
  deriving DecidableEq, Repr

/-- Source: Portaria 134-A/2022 [anexo] art. 8 (vigor 1900-01-01). The three eligible project types: a)
infrastructure works for new RNCCI / RNCP responses, b) EAD of mental-health RNCCI, c) ECCI of the RNCCI. -/
inductive ProjectType | infra (k : WorksKind) | ead | ecci
  deriving DecidableEq, Repr

/-- Source: Portaria 134-A/2022 [anexo] art. 8 a) (vigor 1900-01-01). An infrastructure project qualifies only
if, being a new build, it meets the tier 20 % more demanding than DL 101-D/2020; b) and c) carry no such tier. -/
def art8Qualifies (t : ProjectType) (energyTier20 : Bool) : Bool :=
  match t with
  | .infra .newBuild => energyTier20
  | _ => true

/-! ## Arts. 13, 14, 16: periods and commission -/

/-- Source: Portaria 134-A/2022 [anexo] art. 13 n.º 3 l) (vigor 1900-01-01). The application period fixed in the
aviso (working days from publication) may not exceed 40 working days. -/
def art13PeriodValid (workingDays : Nat) : Bool := workingDays ≤ 40

/-- Source: Portaria 134-A/2022 [anexo] art. 13 n.º 3 l) (vigor 1900-01-01). An application submitted `t` working
days after publication is in time iff within the aviso's period, itself valid under l). -/
def art13Timely (avisoPeriod t : Nat) : Bool := art13PeriodValid avisoPeriod && t ≤ avisoPeriod

/-- Source: Portaria 134-A/2022 [anexo] art. 14 n.º 4 (vigor 1900-01-01). The period fixed in the aviso to supply
missing documents is at least three working days. -/
def art14CurePeriodValid (workingDays : Nat) : Bool := 3 ≤ workingDays

/-- Source: Portaria 134-A/2022 [anexo] art. 16 n.º 2 (vigor 2023-06-07). The commission has an odd number of
members and is chaired by an ARS member (`nArs` ARS members, `nIss` ISS members). -/
def art16CommissionValid (nArs nIss : Nat) (chairFromArs : Bool) : Bool :=
  (nArs + nIss) % 2 == 1 && 1 ≤ nArs && chairFromArs

/-- Source: Portaria 134-A/2022 [anexo] art. 16 n.º 4 (vigor 2023-06-07). An application is excluded when the
candidate does not answer the commission's extra request within three working days (`none` = no answer). -/
def art16Excluded (answeredAfter : Option Nat) : Bool :=
  match answeredAfter with
  | none => true
  | some d => 3 < d

/-! ## Art. 18: contract -/

/-- Outcome for a selected project once the contract is sent. -/
inductive ContractOutcome | signed | procedureEnded
  deriving DecidableEq, Repr

/-- Source: Portaria 134-A/2022 [anexo] art. 18 n.º 3 (vigor 1900-01-01). Not signing within five working days of
receipt ends the procedure for the project (`none` = never signed). -/
def art18Outcome (signedAfter : Option Nat) : ContractOutcome :=
  match signedAfter with
  | some d => if d ≤ 5 then .signed else .procedureEnded
  | none => .procedureEnded

/-- Source: Portaria 134-A/2022 [anexo] art. 18 n.º 3 (vigor 1900-01-01). The ARS may then select the project
ranked immediately next (an option, not a duty). -/
def art18MaySelectNext (signedAfter : Option Nat) (nextRankedExists : Bool) : Bool :=
  art18Outcome signedAfter == .procedureEnded && nextRankedExists

/-- Source: Portaria 134-A/2022 [anexo] art. 18 n.º 4 (vigor 1900-01-01). Assignment of the contractual position
only for duly grounded reasons and after ARS consent. -/
def art18AssignmentAllowed (dulyGrounded arsConsent : Bool) : Bool := dulyGrounded && arsConsent

/-! ## Art. 19: allocation periods -/

/-- Same day and month `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := { t with y := t.y + n }

/-- Source: Portaria 134-A/2022 [anexo] art. 19 n.º 1 e) i), ii) (vigor 1900-01-01). Minimum years of permanent,
exclusive allocation: 20 for art. 8 a) projects, 8 for art. 8 b) and c). -/
def art19MinYears : ProjectType → Nat
  | .infra _ => 20
  | .ead => 8
  | .ecci => 8

/-- Source: Portaria 134-A/2022 [anexo] art. 19 n.º 1 e), f) (vigor 1900-01-01). On date `d`, the project (and
the goods acquired with the support) is still bound to its purpose, counted from the date the responses became
available. -/
def art19Bound (t : ProjectType) (available d : Date) : Prop :=
  available ≤ d ∧ d < addYears available (art19MinYears t)

instance (t : ProjectType) (a d : Date) : Decidable (art19Bound t a d) := by
  unfold art19Bound; infer_instance

/-- Source: Portaria 134-A/2022 [anexo] art. 19 n.º 1 e) i) (vigor 1900-01-01). Buildings of art. 8 a) projects
may not be alienated before the 20-year period has run. -/
def art19MayAlienate (t : ProjectType) (available d : Date) : Bool :=
  match t with
  | .infra _ => decide (addYears available 20 ≤ d)
  | _ => true

/-- Source: Portaria 134-A/2022 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Encumbrance of the supported
infrastructure in favour of a credit institution needs prior authorisation of the ARS board. -/
def art19MayEncumber (inFavourOfCreditInstitution priorBoardAuthorisation : Bool) : Bool :=
  inFavourOfCreditInstitution && priorBoardAuthorisation

/-! ## Art. 22: resolution -/

/-- Source: Portaria 134-A/2022 [anexo] art. 22 n.º 1 a)-e) (vigor 1900-01-01). Grounds for unilateral
resolution. -/
structure ResolutionGrounds where
  projectNotOrBadlyPerformed : Bool
  contractOrLegalTaxBreach : Bool
  fundsMisused : Bool
  infoRefusedOrFalse : Bool
  deficienciesNotCured : Bool

/-- Source: Portaria 134-A/2022 [anexo] art. 22 n.º 1 (vigor 1900-01-01). At least one ground applies. -/
def ResolutionGrounds.any (g : ResolutionGrounds) : Bool :=
  g.projectNotOrBadlyPerformed || g.contractOrLegalTaxBreach || g.fundsMisused || g.infoRefusedOrFalse ||
    g.deficienciesNotCured

/-- Source: Portaria 134-A/2022 [anexo] art. 22 n.ºs 1, 3 (vigor 1900-01-01). The ARS may resolve when a ground
applies and the beneficiary was notified to comply within a reasonable period without doing so, unless compliance
had become impossible. -/
def art22MayResolve (g : ResolutionGrounds) (notifiedReasonablePeriodLapsed complied impossible : Bool) : Bool :=
  g.any && (impossible || (notifiedReasonablePeriodLapsed && !complied))

/-- Source: Portaria 134-A/2022 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Amount to repay on resolution: amounts
received plus interest at the legal rate (`legalRate` milli-percent), in units of 10⁻⁵ cent. -/
def art22Repayment (received : Cents) (legalRate : Rate) : Int :=
  received * 100000 + scaled received legalRate

/-- Source: Portaria 134-A/2022 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Barred from any State financial support
on date `d` during the two years following the resolution. -/
def art22Barred (resolution d : Date) : Prop :=
  resolution ≤ d ∧ d < addYears resolution 2

/-! ## Arts. 24, 32, 36: project requirements -/

/-- Source: Portaria 134-A/2022 [anexo] art. 24 n.ºs 1-3 (vigor 1900-01-01). Chapter II project: prior municipal
information on feasibility, the 20 % energy tier for new builds, any differentiated aviso requirements, and no
prior authorisation to contract with the RNCCI / RNCP by the end of the application period. -/
def art24Eligible (k : WorksKind) (municipalPriorInfo energyTier20 avisoRequirements
    authorisedBeforeDeadline : Bool) : Bool :=
  municipalPriorInfo && (k != .newBuild || energyTier20) && avisoRequirements && !authorisedBeforeDeadline

/-- Source: Portaria 134-A/2022 [anexo] art. 32 n.ºs 1, 2, 4 (vigor 1900-01-01). Chapter III (EAD) project: the
checklist of n.º 1 a)-g), a single EAD with at least 10 places, not already operating nor authorised to contract
by the end of the application period. -/
def art32Eligible (checklist : Bool) (singleTeam : Bool) (places : Nat) (alreadyOperating authorised : Bool) :
    Bool :=
  checklist && singleTeam && 10 ≤ places && !alreadyOperating && !authorised

/-- Source: Portaria 134-A/2022 [anexo] art. 36 n.ºs 1, 2, 4 (vigor 1900-01-01). Chapter IV (ECCI) project: the
checklist of n.º 1 a)-f), a single ECCI with at least 20 places, not already operating nor authorised to contract
by the end of the application period. -/
def art36Eligible (checklist : Bool) (singleTeam : Bool) (places : Nat) (alreadyOperating authorised : Bool) :
    Bool :=
  checklist && singleTeam && 20 ≤ places && !alreadyOperating && !authorised

/-! ## Arts. 25, 33, 37: financing -/

/-- New beds / places created by a chapter II project, by art. 25 n.º 2 line. -/
structure NewUnits where
  generalBeds : Nat
  palliativeBeds : Nat
  dayPlaces : Nat
  mentalHealthPlaces : Nat

/-- Source: Portaria 134-A/2022 [anexo] art. 25 n.º 2 a)-d) (vigor 2024-12-07). Ceiling in cents: 42 000 € per
general-network bed, 42 000 € per lower-complexity palliative bed, 20 000 € per day-unit place, 25 000 € per
mental-health place. -/
def art25Cap (u : NewUnits) : Cents :=
  4200000 * u.generalBeds + 4200000 * u.palliativeBeds + 2000000 * u.dayPlaces + 2500000 * u.mentalHealthPlaces

/-- Source: Portaria 134-A/2022 [anexo] art. 25 n.º 4 (vigor 2024-12-07). The ACSS uplift `extra` is admissible
only on an ACSS decision, when the beneficiary shows the contractual value is insufficient, and up to 15 % of the
ceiling. -/
def art25UpliftValid (cap extra : Cents) (acssDecision insufficiencyShown : Bool) : Bool :=
  extra == 0 || (acssDecision && insufficiencyShown && 0 ≤ extra && extra * 100000 ≤ cap * 15000)

/-- Source: Portaria 134-A/2022 [anexo] art. 25 n.ºs 2, 3 (vigor 2024-12-07). Support: 100 % of the global
eligible value, up to the ceiling plus any uplift. -/
def art25Support (eligible : Cents) (u : NewUnits) (extra : Cents) : Cents :=
  min eligible (art25Cap u + extra)

/-- Source: Portaria 134-A/2022 [anexo] art. 33 n.º 2 (vigor 1900-01-01). EAD support: 100 % of the eligible value
up to 100 000 €. -/
def art33Support (eligible : Cents) : Cents := min eligible 10000000

/-- Source: Portaria 134-A/2022 [anexo] art. 37 n.º 2 (vigor 1900-01-01). ECCI support: 100 % of the eligible value
up to 100 000 €. -/
def art37Support (eligible : Cents) : Cents := min eligible 10000000

/-! ## Art. 28: appraisal criteria b) and e) -/

/-- Source: Portaria 134-A/2022 [anexo] art. 28 b) (vigor 1900-01-01). The increase in beds / places counts only
up to the maximum capacity set in the aviso. -/
def art28CountedIncrease (increase maxCapacity : Nat) : Nat := min increase maxCapacity

/-- Source: Portaria 134-A/2022 [anexo] art. 28 e) (vigor 1900-01-01). A commitment to allocate the project for
`years` is valued only if longer than the art. 19 n.º 1 e) minimum for its type. -/
def art28CommitmentValued (t : ProjectType) (years : Nat) : Bool := art19MinYears t < years

/-! ## Theorems -/

/-- Art. 8 a) and art. 24 n.º 1 b) impose the 20 % energy tier on exactly the same projects (new builds). -/
theorem art8_art24_energy_agree (k : WorksKind) (tier : Bool) :
    art8Qualifies (.infra k) tier = (k != .newBuild || tier) := by
  cases k <;> cases tier <;> rfl

/-- An application never stays open past 40 working days, whatever the aviso says. -/
theorem art13_never_after_40 (p t : Nat) (h : art13Timely p t = true) : t ≤ 40 := by
  simp [art13Timely, art13PeriodValid] at h; omega

/-- The floor of 14 n.º 4 and the ceiling of 16 n.º 4 meet only at three working days. -/
theorem docs_periods_meet_at_three (d : Nat) :
    (art14CurePeriodValid d = true ∧ art16Excluded (some d) = false) ↔ d = 3 := by
  simp [art14CurePeriodValid, art16Excluded]; omega

/-- With ISS members, the odd-size rule forbids equal ARS / ISS representation. -/
theorem art16_no_parity (n : Nat) (c : Bool) : art16CommissionValid n n c = false := by
  simp [art16CommissionValid]; omega

/-- Signing on the sixth working day is too late: the cliff of art. 18 n.º 3. -/
theorem art18_cliff : art18Outcome (some 5) = .signed ∧ art18Outcome (some 6) = .procedureEnded := by
  decide

/-- Art. 8 a) projects are bound longer than b) / c) projects (20 vs 8 years). -/
theorem art19_infra_longest (k : WorksKind) (t : ProjectType) : art19MinYears t ≤ art19MinYears (.infra k) := by
  cases t <;> simp [art19MinYears]

/-- Within the binding period an art. 8 a) building can never be alienated; n.º 2 only adds encumbrance. -/
theorem alienation_never_within_period (k : WorksKind) (a d : Date) (h : art19Bound (.infra k) a d) :
    art19MayAlienate (.infra k) a d = false := by
  obtain ⟨_, h1⟩ := h
  simp only [art19MayAlienate, decide_eq_false_iff_not]
  intro h'
  change (addYears a 20).key ≤ d.key at h'
  change d.key < (addYears a (art19MinYears (.infra k))).key at h1
  simp only [art19MinYears] at h1
  omega

/-- Resolution always needs a ground of n.º 1, even when compliance is impossible. -/
theorem art22_needs_ground (g : ResolutionGrounds) (n c i : Bool) (h : art22MayResolve g n c i = true) :
    g.any = true := by
  simp [art22MayResolve] at h; exact h.1

/-- Support never exceeds the eligible value nor 115 % of the art. 25 n.º 2 ceiling. -/
theorem art25_support_bounds (e : Cents) (u : NewUnits) (x : Cents) (a s : Bool)
    (hx : art25UpliftValid (art25Cap u) x a s = true) :
    art25Support e u x ≤ e ∧ art25Support e u x * 100 ≤ art25Cap u * 115 := by
  simp only [art25UpliftValid, Bool.or_eq_true, beq_iff_eq, Bool.and_eq_true, decide_eq_true_eq] at hx
  simp only [art25Support, art25Cap, Cents] at *
  omega

/-- At the minimum EAD size of art. 32 n.º 2, the art. 33 ceiling is at most 10 000 € per place. -/
theorem ead_cap_per_place (e : Cents) (places : Nat) (h : 10 ≤ places) :
    art33Support e ≤ 1000000 * (places : Int) := by
  simp only [art33Support, Cents] at *
  omega

/-- At the minimum ECCI size of art. 36 n.º 2, the art. 37 ceiling is at most 5 000 € per place. -/
theorem ecci_cap_per_place (e : Cents) (places : Nat) (h : 20 ≤ places) :
    art37Support e ≤ 500000 * (places : Int) := by
  simp only [art37Support, Cents] at *
  omega

/-- A commitment of 9 to 20 years is valued under art. 28 e) for EAD / ECCI projects but not for art. 8 a) ones. -/
theorem art28_commitment_type_dependent (y : Nat) (h1 : 9 ≤ y) (h2 : y ≤ 20) (k : WorksKind) :
    art28CommitmentValued .ead y = true ∧ art28CommitmentValued (.infra k) y = false := by
  simp [art28CommitmentValued, art19MinYears]; omega

end Law.Acts.Portaria_134_A_2022.P007
