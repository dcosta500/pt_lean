import Law.Common

/-!
# DL 63/2017 (marine equipment, Directive 2014/90/EU): articles 11-14, 18, 22, 28, 38

## Articles formalized
* 11 (electronic tag): n.º 2 periods of three years (complement) and five years (replacement) counted from the
  adoption of the technical criteria; n.º 1 general permission.
* 12 (manufacturers): n.º 1 b) declaration and «roda do leme» mark only after a conformity assessment showing
  compliance; c) retention of technical documentation for at least 10 years after affixing the mark and never less
  than the expected life cycle; i) and j) triggers of corrective action and of informing the authority.
* 13 (authorised representatives): when a representative is required (n.º 1), tasks covered by default (n.º 2),
  tasks that can never be mandated (n.º 3), retention period (n.º 2 a)).
* 14 (other economic operators): n.º 4 when an importer or distributor is treated as a manufacturer;
  n.º 5 retention of supplier/customer data.
* 18 (notifying authority): n.º 5/7 trigger for restricting, suspending or withdrawing a notification;
  n.º 6 two-week standstill before a notified body may start.
* 22 (application for notification): n.º 1-2 channel (Balcão do Empreendedor; other legal means only when the
  platforms are unavailable); n.º 3 five-day deadline for the IPQ request to IPAC.
* 28 (national risk procedure): n.º 3 and 8 escalation to provisional measures; n.º 12 a provisional measure is
  deemed justified when no objection is raised within four months.
* 38 (distribution of fines): 60/10/5/20/5 %.

## Modelling choices and readings
* Judgment facts («motivos suficientes para crer», «se necessário», «possa ser afetado», severity of a breach) are
  `Bool` inputs. The "expected life cycle" is a parameter in whole years.
* Retention periods are in whole years from the date the mark was affixed; `retentionYears = max 10 lifecycle`.
  Articles 12 n.º 1 c), 13 n.º 2 a) and 14 n.º 5 use the same formula (`retention_uniform`).
* 11 n.º 2: «no prazo de três ou cinco anos após a data de adoção» is read as the earliest date from which the
  complement/replacement is allowed (reading "from"). n.º 1 grants the same permission without any period;
  `n1_n2_differ` shows the two paragraphs disagree on replacement before the five years elapse. This is the
  Directive's own drafting (art. 11 of 2014/90/EU is not in the DB, so not compared) and n.º 2 may be read as
  a deadline instead; noted, not a finding.
* Days are calendar day numbers (`Nat`); the statute does not say whether the five days of 22 n.º 3 are working
  days, so the count is calendar days (the CPA counting rules are not encoded).
* 18 n.º 6: «nas duas semanas seguintes à notificação» is the 14 days after the notification day; the body may
  start from the 15th day if no objection was raised on days 1-14.
* 28 n.º 12: four months are added month-wise; a day that does not exist in the target month is moved to the last
  day of that month (the statute does not say).
* 38: shares in milli-percent; the exact split is kept without rounding (the statute does not round).

## Findings
None.

## Left out
The content of the obligations in 12 n.º 1 a), d)-h), k), l) and n.º 2, 14 n.º 1-3, 18 n.º 1-4 and 8, 28 n.º 1-2,
4-7, 9-11, 13 (duties without a decidable condition beyond those encoded); 11 n.º 3 (EU competence).
-/

namespace Law.Acts.DL_63_2017.P007

open Law

/-! ## Article 11: electronic tag -/

/-- What an electronic tag does relative to the «roda do leme» mark. -/
inductive TagUse | complement | replace
  deriving DecidableEq, Repr

/-- Source: DL 63/2017 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Years after adoption of the technical criteria
from which the tag may complement (3) or replace (5) the wheel mark. -/
def tagYears : TagUse → Nat
  | .complement => 3
  | .replace => 5

/-- Source: DL 63/2017 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Reading "from": the use is allowed on date `t`
once the period counted from the adoption date `adoption` of the technical criteria has elapsed; `none` = criteria
not yet adopted. -/
def tagAllowedN2 (adoption : Option Date) (u : TagUse) (t : Date) : Bool :=
  match adoption with
  | none => false
  | some a => decide (({ a with y := a.y + tagYears u } : Date) ≤ t)

/-- Source: DL 63/2017 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Manufacturers may use an appropriate and
reliable electronic tag instead of or in addition to the mark, with no period. -/
def tagAllowedN1 (appropriateReliable : Bool) (_u : TagUse) : Bool := appropriateReliable

/-- Under n.º 2, replacement is never allowed earlier than complement. -/
theorem replace_implies_complement (a : Option Date) (t : Date) :
    tagAllowedN2 a .replace t = true → tagAllowedN2 a .complement t = true := by
  cases a with
  | none => simp [tagAllowedN2]
  | some a =>
    simp only [tagAllowedN2, tagYears, decide_eq_true_eq]
    show _ ≤ t.key → _ ≤ t.key
    simp only [Date.key]; omega

/-- n.º 1 and n.º 2 (reading "from") disagree: with criteria adopted on 2020-01-01, replacement on 2022-01-01
is allowed by n.º 1 but not yet by n.º 2. -/
theorem n1_n2_differ :
    tagAllowedN1 true .replace = true ∧
    tagAllowedN2 (some ⟨2020, 1, 1⟩) .replace ⟨2022, 1, 1⟩ = false := by
  decide

/-! ## Retention periods (arts. 12, 13, 14) -/

/-- Source: DL 63/2017 [decreto] art. 12 n.º 1 c) (vigor 1900-01-01). Technical documentation and EU declaration
kept at least 10 years after affixing the mark and never less than the expected life cycle (years). -/
def retentionYears (lifecycle : Nat) : Nat := max 10 lifecycle

/-- Source: DL 63/2017 [decreto] art. 13 n.º 2 a) (vigor 1900-01-01). The representative keeps the documentation
available for the same period: 10 years after affixing, never less than the life cycle. -/
def representativeRetentionYears (lifecycle : Nat) : Nat := max 10 lifecycle

/-- Source: DL 63/2017 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Economic operators keep supplier/customer data
for at least 10 years after affixing, never less than the life cycle. -/
def operatorRetentionYears (lifecycle : Nat) : Nat := max 10 lifecycle

/-- Source: DL 63/2017 [decreto] art. 12 n.º 1 c) (vigor 1900-01-01). Retention is complied with on date `t` when
the documents are kept until at least `t`, or `t` is past the end of the retention period. -/
def mayDiscard (affixed : Date) (lifecycle : Nat) (t : Date) : Bool :=
  decide (({ affixed with y := affixed.y + retentionYears lifecycle } : Date) ≤ t)

/-- The three retention rules coincide. -/
theorem retention_uniform (l : Nat) :
    representativeRetentionYears l = retentionYears l ∧ operatorRetentionYears l = retentionYears l :=
  ⟨rfl, rfl⟩

/-- The period is at least 10 years and at least the life cycle, and equals the life cycle beyond 10 years. -/
theorem retention_bounds (l : Nat) :
    10 ≤ retentionYears l ∧ l ≤ retentionYears l ∧ (10 ≤ l → retentionYears l = l) := by
  unfold retentionYears; refine ⟨?_, ?_, ?_⟩ <;> omega

/-- Documents may never be discarded before 10 years from affixing. -/
theorem no_discard_before_ten (a : Date) (l : Nat) (t : Date) (h : t.y < a.y + 10)
    (hm : t.m ≤ 12) (hd : t.d ≤ 31) : mayDiscard a l t = false := by
  simp only [mayDiscard, decide_eq_false_iff_not]
  show ¬ (_ ≤ t.key)
  simp only [Date.key, retentionYears]
  omega

/-! ## Article 12: manufacturers -/

/-- Source: DL 63/2017 [decreto] art. 12 n.º 1 b) (vigor 1900-01-01). The EU declaration is drawn up and the mark
affixed only when the conformity assessment demonstrates that the equipment meets the requirements. -/
def mayAffixWheelMark (techDocDrawn assessmentDone demonstratesCompliance : Bool) : Bool :=
  techDocDrawn && assessmentDone && demonstratesCompliance

/-- Source: DL 63/2017 [decreto] art. 12 n.º 1 e) (vigor 1900-01-01). A new conformity assessment is required
when necessary as provided in annex II (judgment input). -/
def newAssessmentRequired (necessaryUnderAnnexII : Bool) : Bool := necessaryUnderAnnexII

/-- Source: DL 63/2017 [decreto] art. 12 n.º 1 i) (vigor 1900-01-01). Immediate corrective measures are due when
the manufacturer affixed the mark and considers, or has reason to believe, that the product does not comply. -/
def correctiveActionDue (affixedMark considersNonCompliant reasonToBelieve : Bool) : Bool :=
  affixedMark && (considersNonCompliant || reasonToBelieve)

/-- Source: DL 63/2017 [decreto] art. 12 n.º 1 j) (vigor 1900-01-01). The authority must be informed immediately
whenever the product presents a risk. -/
def mustInformAuthority (presentsRisk : Bool) : Bool := presentsRisk

/-- Source: DL 63/2017 [decreto] art. 12 n.º 1 f) (vigor 1900-01-01). Where the identification goes: on the
product, or on the packaging / accompanying document if size or nature of the product do not allow it. -/
def identificationOnProduct (sizeOrNatureAllows : Bool) : Bool := sizeOrNatureAllows

/-- No mark without a demonstrated compliance. -/
theorem no_mark_without_compliance (a b : Bool) : mayAffixWheelMark a b false = false := by
  cases a <;> cases b <;> rfl

/-! ## Article 13: authorised representatives -/

/-- Source: DL 63/2017 [decreto] art. 13 n.º 1 (vigor 1900-01-01). A written mandate to an EU representative is
required when the manufacturer is not established in the territory of at least one Member State. -/
def representativeRequired (establishedInSomeMemberState : Bool) : Bool := !establishedInSomeMemberState

inductive RepTask
  | keepDocumentation | provideInformation | cooperate
  | conformityResponsibility | drawTechnicalDocumentation | other
  deriving DecidableEq, Repr

/-- Source: DL 63/2017 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Tasks the mandate always authorises. -/
def coveredByDefault : RepTask → Bool
  | .keepDocumentation | .provideInformation | .cooperate => true
  | _ => false

/-- Source: DL 63/2017 [decreto] art. 13 n.º 3 (vigor 1900-01-01). Obligations that are not part of the mandate. -/
def excludedFromMandate : RepTask → Bool
  | .conformityResponsibility | .drawTechnicalDocumentation => true
  | _ => false

/-- Source: DL 63/2017 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The representative may perform a task when it
is covered by default, or written into the mandate and not excluded by n.º 3. -/
def representativeMay (t : RepTask) (inMandate : Bool) : Bool :=
  coveredByDefault t || (inMandate && !excludedFromMandate t)

/-- The excluded obligations can never be performed by the representative, whatever the mandate says, and the
default tasks always can. -/
theorem excluded_never (t : RepTask) (m : Bool) :
    (excludedFromMandate t = true → representativeMay t m = false) ∧
    (coveredByDefault t = true → representativeMay t m = true) := by
  cases t <;> cases m <;> decide

/-! ## Article 14: importers and distributors -/

/-- Source: DL 63/2017 [decreto] art. 14 n.º 4 (vigor 1900-01-01). An importer or distributor is treated as a
manufacturer (and bound by art. 12) when it places equipment on the market or on board a national ship under its own
name or trade mark, or modifies equipment already on the market so that compliance may be affected. -/
def treatedAsManufacturer (placesOnMarketOrNationalShip underOwnName modifiesAffectingCompliance : Bool) : Bool :=
  (placesOnMarketOrNationalShip && underOwnName) || modifiesAffectingCompliance

/-- Merely distributing under the manufacturer's name without modification never triggers art. 12. -/
theorem plain_distribution_not_manufacturer (p : Bool) :
    treatedAsManufacturer p false false = false := by cases p <;> rfl

/-! ## Article 18: notifying authority -/

/-- Source: DL 63/2017 [decreto] art. 18 n.º 5 (vigor 1900-01-01). The IPQ restricts, suspends or withdraws the
notification when the body no longer meets art. 20 or fails its art. 24 obligations (also n.º 7, on IPAC's
information); which of the three depends on the gravity (judgment). -/
def notificationActionDue (meetsArt20 fulfilsArt24 : Bool) : Bool := !meetsArt20 || !fulfilsArt24

/-- Source: DL 63/2017 [decreto] art. 18 n.º 6 (vigor 1900-01-01). Standstill: two weeks (14 days). -/
def standstillDays : Nat := 14

/-- Source: DL 63/2017 [decreto] art. 18 n.º 6 (vigor 1900-01-01). A body may start the notified activities on day
`t` when the two weeks after notification day `n` have elapsed with no objection (by the Commission or a Member
State) raised within them; `objection` is the day of the first objection, if any. -/
def mayStartActivities (n : Nat) (objection : Option Nat) (t : Nat) : Bool :=
  decide (n + standstillDays < t) &&
  match objection with
  | none => true
  | some o => !(decide (n < o) && decide (o ≤ n + standstillDays))

/-- Never before the 15th day after notification. -/
theorem no_start_within_two_weeks (n t : Nat) (obj : Option Nat) (h : t ≤ n + 14) :
    mayStartActivities n obj t = false := by
  simp [mayStartActivities, standstillDays]; omega

/-- An objection after the two weeks does not block the start. -/
theorem late_objection_harmless (n o t : Nat) (ho : n + 14 < o) :
    mayStartActivities n (some o) t = mayStartActivities n none t := by
  simp [mayStartActivities, standstillDays]; omega

/-! ## Article 22: application for notification -/

inductive Channel | balcaoEmpreendedor | otherLegalMeans
  deriving DecidableEq, Repr

/-- Source: DL 63/2017 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Applications go through the Balcão do
Empreendedor form (n.º 1); another legal means only when the platforms are unavailable. -/
def channelAllowed (platformsUnavailable : Bool) : Channel → Bool
  | .balcaoEmpreendedor => true
  | .otherLegalMeans => platformsUnavailable

/-- Source: DL 63/2017 [decreto] art. 22 n.º 3 (vigor 1900-01-01). The IPQ asks IPAC for the accreditation
certificate within five days of the submission of the form (calendar days, see header). -/
def ipqRequestTimely (submission request : Nat) : Bool :=
  decide (submission ≤ request) && decide (request ≤ submission + 5)

/-! ## Article 28: national risk procedure -/

/-- Source: DL 63/2017 [decreto] art. 28 n.º 8 (vigor 1900-01-01). Provisional measures (prohibit, restrict,
withdraw, recall) are due when the operator fails to take corrective measures within the period fixed under n.º 3,
or otherwise breaches its obligations under this decree-law. -/
def provisionalMeasuresDue (nonCompliant correctedInTime otherBreach : Bool) : Bool :=
  (nonCompliant && !correctedInTime) || otherBreach

/-- Add `k` months; a missing day goes to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 63/2017 [decreto] art. 28 n.º 12 (vigor 1900-01-01). A provisional measure is deemed justified on
date `t` when four months from receipt of the n.º 8 information have run without objection by Member States or the
Commission; `objection` is the date of the first objection, if any. -/
def deemedJustified (receipt : Date) (objection : Option Date) (t : Date) : Bool :=
  let e := addMonths receipt 4
  decide (e < t) &&
  match objection with
  | none => true
  | some o => decide (e < o)

/-- An objection inside the four months prevents the presumption for good. -/
theorem timely_objection_blocks (r o t : Date) (h : o ≤ addMonths r 4) :
    deemedJustified r (some o) t = false := by
  simp only [deemedJustified, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right; intro h'; exact absurd (Nat.lt_of_lt_of_le h' h) (Nat.lt_irrefl _)

/-- Example: receipt on 31 October 2023 gives an end on 29 February 2024 (clamped). -/
theorem four_months_clamped : addMonths ⟨2023, 10, 31⟩ 4 = ⟨2024, 2, 29⟩ := by decide

/-! ## Article 38: distribution of fines -/

inductive Beneficiary | estado | fundoAzul | autuante | instrutora | ipq
  deriving DecidableEq, Repr

/-- Source: DL 63/2017 [decreto] art. 38 (vigor 1900-01-01). Share of the fines (milli-percent): 60 % State,
10 % Fundo Azul, 5 % the entity that issues the auto, 20 % the entity that investigates and decides, 5 % IPQ. -/
def fineShare : Beneficiary → Rate
  | .estado => 60000
  | .fundoAzul => 10000
  | .autuante => 5000
  | .instrutora => 20000
  | .ipq => 5000

/-- Source: DL 63/2017 [decreto] art. 38 (vigor 1900-01-01). Amount going to each beneficiary, exact, in units
of 10⁻⁵ cent. -/
def fineAmount (fine : Cents) (b : Beneficiary) : Int := scaled fine (fineShare b)

/-- The shares add up to exactly 100 %, so the whole product is distributed. -/
theorem shares_total (fine : Cents) :
    fineAmount fine .estado + fineAmount fine .fundoAzul + fineAmount fine .autuante +
      fineAmount fine .instrutora + fineAmount fine .ipq = scaled fine 100000 := by
  simp only [fineAmount, scaled, fineShare]; omega

end Law.Acts.DL_63_2017.P007
