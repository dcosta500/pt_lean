import Law.Common

/-!
# Decreto-Lei n.º 95/2006 (distance marketing of consumer financial services) — batch 007

Articles formalized (context `corpo`): 4, 20, 22, 24, 31, 32, 33, 35, 36, 44. Nothing triaged.
Read in support (DB, this session): DL 95/2006 art. 43; DL 433/1982 (RGCO) art. 17 and 29.

## Modelling choices and readings
* Periods in days: the last day of an `n`-day period starting on `t` is `t.addDays n` (the start day is not
  counted). The statute does not say how days are counted; this is a reading.
* Art. 4 n.º 3 "período superior a um ano entre as operações": the gap is measured from the immediately preceding
  operation; "more than a year" = strictly after the same month/day one year later (key comparison).
* Art. 20 n.º 3 (life insurance at a distance) displaces the "later of" start of n.º 2: the period runs from the
  date the policyholder is informed of the conclusion, whatever the date of receipt of the terms (reading:
  lex specialis). Pension-fund adhesion keeps the n.º 2 start with the 30-day period.
* Art. 22 c) "duração inferior a um mês": end date strictly before the same day of the next month (key comparison,
  so an end of January start compares against a nonexistent "31 February" and the month is the calendar month).
  Art. 22 a), f), g) turn on facts and other acts (market fluctuation, resolution of the credit contract under
  DL 143/2001 / DL 275/93): Bool inputs.
* Art. 24 n.º 4 (insurance / pension-fund "direito de renúncia" not prejudiced): a Bool input that displaces the
  n.º 2-3 restitution deadlines.
* Art. 31 n.º 2: "especialmente atenuada" is defined outside this act; the attenuated frame is a parameter.
  N.º 3 halves both limits (exact in cents for the art. 35 amounts). N.º 4: the legal person's frame follows the
  individual agent's attenuation.
* Art. 33 n.º 2 "um ou três anos ... nos termos do regime geral": RGCO art. 29 n.º 1 — three years if the coima
  exceeds the RGCO art. 17 n.º 1 maximum (3 740,98 €), else one year (both defined locally with Source lines).
* Art. 35: one frame per kind of person, money in cents; the list a) to i) is an enumeration of conducts.
* Art. 44: "30 dias após a data da sua publicação" = publication date (DR 2006-05-29, from the act header) plus 30.

## Notes (not findings)
* Art. 31 n.º 3 halving makes the negligent frame of a legal person (1 250 € – 750 000 €) identical to the
  intentional frame of a natural person (theorem `negligent_collective_eq_intentional_singular`).
* Every art. 35 frame contains coimas on both sides of the RGCO 3 740,98 € line, so both art. 33 n.º 2 sanction
  prescription periods are reachable for each kind of person, intentional or negligent (`both_periods_reachable`).
* Art. 24: the provider's 30 days run from receipt of the notice, the consumer's from its sending, so with the same
  notice the provider's deadline is never the earlier one (plain consequence of the definitions; no theorem).

## Findings
None.

## Left out
Art. 33 n.º 1 says "nos termos do regime geral" but itself fixes five years; only the five years are encoded.
Art. 36 d) (publication) has no number; encoded only as an available sanction.
-/

namespace Law.Acts.DL_95_2006.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later (key comparison only; may be a nonexistent day). -/
def shiftYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Same day in the next calendar month (key comparison only; may be a nonexistent day). -/
def nextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, t.d⟩ else ⟨t.y, t.m + 1, t.d⟩

/-- Later of two dates. -/
def later (a b : Date) : Date := if a ≤ b then b else a

/-! ## Art. 4 — continuing-execution contracts -/

/-- Structure of a distance financial-service contract for art. 4. -/
inductive Structure
  | initialAgreementPlusOperations   -- n.º 1
  | operationsOnly                   -- n.º 2
  deriving DecidableEq, Repr

/-- Source: DL 95/2006 [corpo] art. 4 n.º 1 (vigor 1900-01-01). With an initial agreement, the decree-law applies
only to that agreement, not to the later operations. -/
def decreeAppliesToOperation (s : Structure) : Bool :=
  match s with
  | .initialAgreementPlusOperations => false
  | .operationsOnly => true

/-- Source: DL 95/2006 [corpo] art. 4 n.º 2 e 3 (vigor 1900-01-01). Without an initial agreement, arts. 13 to 18
apply to the first operation (`prev = none`) and to the first operation after a gap of more than one year since the
preceding operation `prev`. -/
def arts13to18Apply (s : Structure) (prev : Option Date) (op : Date) : Bool :=
  match s with
  | .initialAgreementPlusOperations => false
  | .operationsOnly =>
    match prev with
    | none => true
    | some p => decide (shiftYears p 1 < op)

theorem first_operation_covered (op : Date) : arts13to18Apply .operationsOnly none op = true := rfl

/-- An operation exactly one year after the preceding one is not "after a period of more than one year". -/
theorem exactly_one_year_not_covered (p : Date) :
    arts13to18Apply .operationsOnly (some p) (shiftYears p 1) = false := by
  simp only [arts13to18Apply, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

/-! ## Art. 20 — period for free resolution -/

/-- Kind of contract for art. 20 n.º 1. -/
inductive ContractKind
  | lifeInsurance
  | pensionFundAdhesion   -- adesão individual a fundos de pensões abertos
  | other
  deriving DecidableEq, Repr

/-- Source: DL 95/2006 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Period: 14 days; 30 for life insurance and
individual adhesion to open pension funds. -/
def resolutionPeriodDays : ContractKind → Nat
  | .lifeInsurance => 30
  | .pensionFundAdhesion => 30
  | .other => 14

/-- Source: DL 95/2006 [corpo] art. 20 n.º 2 e 3 (vigor 1900-01-01). Start of the period: the later of the
conclusion of the contract and the consumer's receipt of the terms and information (art. 11 n.º 3); for life
insurance, the date the policyholder is informed of the conclusion. -/
def resolutionStart (k : ContractKind) (concluded termsReceived informedOfConclusion : Date) : Date :=
  match k with
  | .lifeInsurance => informedOfConclusion
  | _ => later concluded termsReceived

/-- Source: DL 95/2006 [corpo] art. 20 (vigor 1900-01-01). Last day to exercise the right of free resolution. -/
def resolutionDeadline (k : ContractKind) (concluded termsReceived informed : Date) : Date :=
  (resolutionStart k concluded termsReceived informed).addDays (resolutionPeriodDays k)

/-- Source: DL 95/2006 [corpo] art. 20 (vigor 1900-01-01). Resolution exercised on `act` is in time. -/
def resolutionInTime (k : ContractKind) (concluded termsReceived informed act : Date) : Bool :=
  decide (act ≤ resolutionDeadline k concluded termsReceived informed)

/-- Outside life insurance, late delivery of the terms postpones the start: the start is never before conclusion
nor before receipt. -/
theorem start_not_before_receipt (k : ContractKind) (hk : k ≠ .lifeInsurance) (c r i : Date) :
    c ≤ resolutionStart k c r i ∧ r ≤ resolutionStart k c r i := by
  have key : c ≤ later c r ∧ r ≤ later c r := by
    unfold later
    by_cases h : c ≤ r
    · rw [if_pos h]; exact ⟨h, Nat.le_refl _⟩
    · rw [if_neg h]
      exact ⟨Nat.le_refl _, Nat.le_of_lt (Nat.lt_of_not_le h)⟩
  cases k with
  | lifeInsurance => exact absurd rfl hk
  | pensionFundAdhesion => exact key
  | other => exact key

theorem period_at_least_14 (k : ContractKind) : 14 ≤ resolutionPeriodDays k := by
  cases k <;> decide

/-! ## Art. 22 — exceptions -/

/-- Facts relevant to the art. 22 exceptions. -/
structure ExceptionFacts where
  /-- a) price depends on market fluctuations outside the provider's control, possibly within the period -/
  marketPriceDependent : Bool
  /-- b) travel or baggage insurance -/
  travelOrBaggageInsurance : Bool
  /-- c) insurance: start and end of cover, if it is an insurance contract -/
  insuranceTerm : Option (Date × Date)
  /-- d) credit for acquisition, construction, conservation or improvement of immovable property -/
  creditForImmovable : Bool
  /-- e) credit secured by a real right over immovable property -/
  creditSecuredOnImmovable : Bool
  /-- f) linked credit for goods/services, resolved under DL 143/2001 art. 8 n.º 3 -/
  linkedCreditResolvedDL143 : Bool
  /-- g) linked timeshare credit, resolved under DL 275/93 art. 16 n.º 6 and 49 n.º 2 -/
  linkedTimeshareCreditResolved : Bool

/-- Source: DL 95/2006 [corpo] art. 22 c) (vigor 1900-01-01). Short-term insurance: duration under one month. -/
def shortTermInsurance (start finish : Date) : Bool := decide (finish < nextMonth start)

/-- Source: DL 95/2006 [corpo] art. 22 (vigor 1900-01-01). Some exception a) to g) excludes the right of free
resolution. -/
def excepted (f : ExceptionFacts) : Bool :=
  f.marketPriceDependent || f.travelOrBaggageInsurance ||
  (match f.insuranceTerm with
   | some (s, e) => shortTermInsurance s e
   | none => false) ||
  f.creditForImmovable || f.creditSecuredOnImmovable ||
  f.linkedCreditResolvedDL143 || f.linkedTimeshareCreditResolved

/-- Source: DL 95/2006 [corpo] art. 22 (vigor 1900-01-01). The right of free resolution exists unless excepted. -/
def freeResolutionAvailable (f : ExceptionFacts) : Bool := !excepted f

/-- A one-month insurance (same day next month) is not short-term under c): "inferior a um mês" is strict. -/
theorem one_month_insurance_not_short (s : Date) : shortTermInsurance s (nextMonth s) = false := by
  simp only [shortTermInsurance, decide_eq_false_iff_not]
  exact Nat.lt_irrefl _

/-! ## Art. 24 — effects of free resolution -/

/-- Source: DL 95/2006 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Provider restitutes sums received within 30 days
of receiving the notice; `none` when the insurance / pension-fund renunciation regime governs (n.º 4). -/
def providerRestitutionDeadline (renunciationRegime : Bool) (noticeReceived : Date) : Option Date :=
  if renunciationRegime then none else some (noticeReceived.addDays 30)

/-- Source: DL 95/2006 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Consumer restitutes sums or goods within 30 days
of sending the notice; `none` when the renunciation regime governs (n.º 4). -/
def consumerRestitutionDeadline (renunciationRegime : Bool) (noticeSent : Date) : Option Date :=
  if renunciationRegime then none else some (noticeSent.addDays 30)

/-- Source: DL 95/2006 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Resolution extinguishes the contract's obligations
retroactively: the effective extinction date is the conclusion date. -/
def extinctionEffectiveFrom (concluded : Date) : Date := concluded

/-! ## Art. 35 — coima frames, art. 31 — attempt and negligence -/

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

inductive Person
  | collective
  | singular
  deriving DecidableEq, Repr

/-- Source: DL 95/2006 [corpo] art. 35 (vigor 2009-11-01). 2 500 € – 1 500 000 € (legal person); 1 250 € –
750 000 € (natural person). -/
def baseFrame : Person → Frame
  | .collective => ⟨250000, 150000000⟩
  | .singular => ⟨125000, 75000000⟩

/-- Conducts a) to i) of art. 35 (j) revoked). -/
inductive Conduct
  | unsolicitedServices | unsolicitedCommunications | defectiveInformation | specificInformationDuties
  | obstructingResolution | lateRestitution | chargingOnResolution | mediaProviderDisobedience
  | injunctionNonCompliance
  deriving DecidableEq, Repr

/-- Source: DL 95/2006 [corpo] art. 35 (vigor 2009-11-01). Every listed conduct is punished with the same frame. -/
def frameFor (_c : Conduct) (p : Person) : Frame := baseFrame p

/-- Culpability form for art. 31. -/
inductive Culpa
  | intentionalConsummated
  | negligent
  | attempt
  deriving DecidableEq, Repr

/-- Source: DL 95/2006 [corpo] art. 31 n.º 1 a 3 (vigor 1900-01-01). Attempt and negligence are always punishable;
attempt: the consummated frame specially attenuated (`attenuate`, defined outside the act); negligence: both limits
halved. -/
def frameWithCulpa (attenuate : Frame → Frame) (f : Frame) : Culpa → Frame
  | .intentionalConsummated => f
  | .negligent => ⟨f.min / 2, f.max / 2⟩
  | .attempt => attenuate f

/-- Source: DL 95/2006 [corpo] art. 31 n.º 4 (vigor 1900-01-01). The individual agent's attenuation is communicated
to the legal person: its frame uses the individual agent's culpability form. -/
def collectiveFrame (attenuate : Frame → Frame) (c : Conduct) (agentCulpa : Culpa) : Frame :=
  frameWithCulpa attenuate (frameFor c .collective) agentCulpa

/-- Halving is exact on the art. 35 frames (no rounding). -/
theorem halving_exact (p : Person) :
    (baseFrame p).min % 2 = 0 ∧ (baseFrame p).max % 2 = 0 := by
  cases p <;> decide

theorem negligent_collective_eq_intentional_singular (att : Frame → Frame) (c : Conduct) :
    collectiveFrame att c .negligent = frameFor c .singular := by
  cases c <;> rfl

/-! ## Art. 32 — performance of the omitted duty -/

/-- Source: DL 95/2006 [corpo] art. 32 n.º 1 (vigor 1900-01-01). After an omission offence, the duty is still owed
when performance is still possible, whether or not the sanction was applied or the coima paid. -/
def omittedDutyStillOwed (omissionOffence stillPossible _coimaPaid : Bool) : Bool :=
  omissionOffence && stillPossible

/-- Source: DL 95/2006 [corpo] art. 32 n.º 2 (vigor 1900-01-01) and art. 35 i) (vigor 2009-11-01). An injunction to
perform may be imposed; failing to comply with it is itself the art. 35 i) offence. -/
def injunctionBreachIsOffence (injunctionImposed complied : Bool) : Option Conduct :=
  if injunctionImposed && !complied then some .injunctionNonCompliance else none

theorem paying_does_not_discharge (o p : Bool) :
    omittedDutyStillOwed o p true = omittedDutyStillOwed o p false := rfl

/-! ## Art. 33 — limitation -/

/-- Source: DL 95/2006 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Proceedings prescribe in five years. -/
def proceedingsLimitationYears : Nat := 5

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 (vigor 2002-01-01). General maximum coima for natural persons,
3 740,98 €. -/
def rgcoGeneralMaxSingular : Cents := 374098

/-- Source: DL 433/1982 [corpo] art. 29 n.º 1 (vigor 1995-10-01). Coimas prescribe in three years if above the
art. 17 n.º 1 maximum, else one year. -/
def rgcoSanctionLimitationYears (coima : Cents) : Nat :=
  if coima > rgcoGeneralMaxSingular then 3 else 1

/-- Source: DL 95/2006 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Sanctions prescribe in one or three years from the
final administrative decision or the judgment becoming res judicata, per the RGCO. -/
def sanctionLimitationEnd (coima : Cents) (finalOn : Date) : Date :=
  shiftYears finalOn (rgcoSanctionLimitationYears coima)

/-- Every art. 35 frame, intentional or negligent, contains coimas prescribing in one year and in three years. -/
theorem both_periods_reachable (att : Frame → Frame) (p : Person) (cu : Culpa)
    (hcu : cu ≠ .attempt) :
    let f := frameWithCulpa att (baseFrame p) cu
    (f.min ≤ rgcoGeneralMaxSingular ∧ rgcoSanctionLimitationYears f.min = 1) ∧
    (rgcoGeneralMaxSingular < f.max ∧ rgcoSanctionLimitationYears f.max = 3) := by
  cases p <;> cases cu <;> first | exact absurd rfl hcu | (simp only [frameWithCulpa]; decide)

/-! ## Art. 36 — accessory sanctions -/

inductive Accessory
  | forfeiture        -- a)
  | professionBan     -- b)
  | officeBan         -- c)
  | publication       -- d)
  deriving DecidableEq, Repr

/-- Source: DL 95/2006 [corpo] art. 36 (vigor 1900-01-01). Maximum duration in years (b, c: up to three years);
`none` for sanctions without a duration. -/
def accessoryMaxYears : Accessory → Option Nat
  | .professionBan => some 3
  | .officeBan => some 3
  | _ => none

/-- Source: DL 95/2006 [corpo] art. 36 (vigor 1900-01-01). An accessory sanction is lawful only together with a
coima for an art. 35 offence and within its maximum duration; gravity and culpability are judgment inputs. -/
def accessoryLawful (withCoima justifiedByGravityAndCulpa : Bool) (a : Accessory) (years : Nat) : Bool :=
  withCoima && justifiedByGravityAndCulpa &&
  (match accessoryMaxYears a with
   | some m => decide (years ≤ m)
   | none => true)

/-! ## Art. 44 — entry into force (and art. 43) -/

/-- Publication date, DR n.º 103/2006, Série I-A, 2006-05-29 (act header). -/
def publication : Date := ⟨2006, 5, 29⟩

/-- Source: DL 95/2006 [corpo] art. 44 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_value : entryIntoForce = ⟨2006, 6, 28⟩ := by decide +kernel

/-- Source: DL 95/2006 [corpo] art. 43 (vigor 1900-01-01). Not applicable to contracts concluded before entry into
force. -/
def appliesInTime (concluded : Date) : Bool := decide (entryIntoForce ≤ concluded)

end Law.Acts.DL_95_2006.P007
