import Law.Common

/-!
# Lei n.º 53/2015 (regime jurídico das sociedades de profissionais) — batch 007

Articles formalized (all `corpo`): 14, 20, 27, 28, 29, 30, 31, 33, 34, 35, 37, 38, 40, 42, 52-B, 52-D, 53,
54, 58.
Triaged: none.

## Modelling choices and readings
* Periods in days are calendar days counted with `Law.Date.toDays`: an act is on time when
  `act.toDays ≤ trigger.toDays + k` (the trigger day is not counted, the last day is). Whether the CPA
  working-day rule applies is not said; this is a reading. Art. 27 n.ºs 5–6 say "dias úteis"
  explicitly, so the number of working days elapsed is an input (holidays are outside the text).
* Periods in months / years use a local `addMonths` (same day `n` months later, clamped to month end).
* Percentages use `Law.Rate` in milli-percent (10 % = 10000, 100 % = 100000).
* External cross-references are inputs, not restated: "a legislação referida no n.º 3 do artigo 4.º"
  (whether it permits own shares, art. 14 n.º 1), "cumpra o disposto no n.º 2 do artigo 8.º" (a `Bool`
  input on the transferee/heir), "a importância apurada nos termos do n.º 2 do artigo 12.º" (a `Cents`
  parameter), art. 52-F (a `Bool` exception), art. 36 n.º 1 a) (just cause of exclusion, an input).
* Art. 35 n.º 4 ("só se torna efetiva no fim do ano social ... mas nunca antes de decorridos três meses"):
  read as the later of the end of the social year and communication + 3 months
  (`exonerationEffective`). The other possible reading (postpone to the end of the *next* social year)
  is not encoded.
* Art. 37 n.º 2 ("no período subsequente, até dois anos, direito a metade"): two readings —
  (A) a subsequent period of up to two years, i.e. half from month 6 to month 30; (B) up to two years
  of impossibility in total, i.e. half from month 6 to month 24. Reading A is the default
  (`industryShareA`): it meets n.º 3 exactly (amortization possible once 30 months are exceeded,
  `readingA_half_ends_when_amortization_opens`). Under reading B there is a six-month window
  (months 24–30) where the partner gets no industry profit and the company may not yet amortize
  (`readingB_gap`). This is an ambiguity, recorded here, not a finding.
* Art. 31 n.º 4: the company's objection to the projected price must come within 30 days of the
  notification of n.º 1 (its own refusal); afterwards the value goes to the arbitral commission
  (n.º 5). The amortization value adds the art. 12 n.º 2 amount (n.º 8) but an acquisition does not.
* Art. 40 n.º 2 / 42 n.º 2: three quarters of the votes cast that belong to professional partners
  (`4 * for ≥ 3 * cast`), no capital quorum. Art. 40 says so expressly ("seja qual for a percentagem de
  capital profissional"); art. 42 does not repeat the phrase — encoded identically (`merger_split_same_rule`).
* Art. 52-B n.º 1: "maioria" = strictly more than half of the members of the management body.
* Art. 54: only the maxima are in the text (2 years' prison or 240 day-fine); minima come from the
  Código Penal and are not modelled.
* Art. 58: published 2015-06-11 (DR header); in force 30 days after publication = 2015-07-11
  (`entryIntoForce_value`).

## Notes (not findings)
* Art. 33 n.º 4 refers to n.ºs 5 to 8 of art. 31, art. 34 n.º 6 to n.ºs 5 to 7 plus its own n.º 7
  (art. 12 n.º 2 amount); the effect is the same addition. Art. 34 n.º 7 adds the art. 12 amount to
  "o valor determinado" whether the outcome is amortization or acquisition, art. 31 n.º 8 only to
  amortization; encoded as written.
* Art. 29 n.º 6 frees a transfer to a non-partner only "nos termos do artigo seguinte", so art. 30
  consent is still needed (`cessionToNonPartnerAllowed`).

## Theorems (no findings)
`ownShares_cap_monotone`, `oldName_after_20y_free`, `art27_noCapital_votes_only`,
`tacitApproval_extended_later`, `exonerationEffective_not_before`, `readingA_half_ends_when_amortization_opens`,
`readingB_gap`, `health_vs_suspension_first6`, `merger_split_same_rule`, `threeQuarters_unanimous`,
`proRata_two_partners_bounded`, `entryIntoForce_value`.
-/

namespace Law.Acts.Lei_53_2015.P007

open Law

/-- Same day `n` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.m - 1 + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Act within `k` calendar days after the trigger (trigger day excluded, last day included). -/
def withinDays (trigger act : Date) (k : Nat) : Bool := act.toDays ≤ trigger.toDays + k

/-- Act no later than the date `n` months after the trigger. -/
def withinMonths (trigger act : Date) (n : Nat) : Bool := act.key ≤ (addMonths trigger n).key

/-! ## Art. 14 — own shares -/

/-- Source: Lei 53/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). The company may hold own shares only if the
    legislation of art. 4 n.º 3 permits and only up to 10 % of the capital (inclusive). -/
def ownSharesCap : Rate := 10000

/-- Source: Lei 53/2015 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Acquisition of own shares allowed: permitted by
    the company-law regime and own shares ≤ 10 % of total capital. -/
def ownSharesAcquisitionAllowed (permittedByCompanyLaw : Bool) (ownAfter totalCapital : Cents) : Bool :=
  permittedByCompanyLaw && decide (ownAfter * 100000 ≤ ownSharesCap * totalCapital)

/-- Source: Lei 53/2015 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Own shares may be held for at most one year:
    by then they must be sold or amortized. True when the holding is still lawful on `today`. -/
def ownSharesHoldingLawful (acquired today : Date) (disposedOrAmortized : Bool) : Bool :=
  disposedOrAmortized || today.key ≤ (addMonths acquired 12).key

/-- Source: Lei 53/2015 [corpo] art. 14 n.º 3 (vigor 1900-01-01). An own share of professional capital may only
    be transferred to a professional partner. -/
def ownProfessionalShareTransferAllowed (transfereeIsProfessionalPartner : Bool) : Bool :=
  transfereeIsProfessionalPartner

/-- Lowering the holding never breaks the 10 % cap. -/
theorem ownShares_cap_monotone (p : Bool) (a b c : Cents) (h : a ≤ b)
    (hb : ownSharesAcquisitionAllowed p b c = true) : ownSharesAcquisitionAllowed p a c = true := by
  unfold ownSharesAcquisitionAllowed ownSharesCap at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  refine ⟨hb.1, ?_⟩
  have := hb.2
  unfold Cents at *
  omega

/-! ## Art. 20 — firm name -/

/-- Source: Lei 53/2015 [corpo] art. 20 n.ºs 2–3 (vigor 1900-01-01). A former partner's name may stay in the firm
    with written authorisation (partner or heirs), or without it once it has figured there for more than 20 years. -/
def formerPartnerNameAllowed (writtenAuthorisation : Bool) (nameSince today : Date) : Bool :=
  writtenAuthorisation || decide ((addMonths nameSince (20 * 12)).key < today.key)

/-- Source: Lei 53/2015 [corpo] art. 20 n.ºs 4–5 (vigor 1900-01-01). The firm must include the professional title
    of the professional partners followed by «sociedade de profissionais»/«SP» immediately before the legal-form
    mention; «SP» is reserved to companies formed under this law. -/
def firmNameValid (isProfessionalCompany includesTitle includesSP spBeforeLegalForm : Bool) : Bool :=
  if isProfessionalCompany then includesTitle && includesSP && spBeforeLegalForm else !includesSP

theorem oldName_after_20y_free (s t : Date) (h : (addMonths s 240).key < t.key) :
    formerPartnerNameAllowed false s t = true := by
  simp [formerPartnerNameAllowed, h]

/-! ## Art. 27 — registration of organisations from other Member States -/

/-- Data on a foreign (EU/EEA) professional organisation. -/
structure ForeignOrg where
  equivalentProfessionals : Bool     -- n.º 1 / n.º 3 equivalence judgement (input)
  managerIsProfessional : Bool
  hasShareCapital : Bool
  /-- voting capital held by the professionals, or by organisations themselves majority-held by them -/
  votingCapitalProfessional : Nat
  votingCapitalTotal : Nat
  votingRightsProfessional : Nat
  votingRightsTotal : Nat
  permanentRepresentationUnderCommercialLaw : Bool

/-- Source: Lei 53/2015 [corpo] art. 27 n.ºs 1–2 (vigor 1900-01-01). Eligibility of the Portuguese permanent
    representation: equivalent professionals, professional manager, voting capital majority-held by professionals;
    without share capital, majority of voting rights instead. -/
def foreignOrgEligible (o : ForeignOrg) : Bool :=
  o.equivalentProfessionals && o.managerIsProfessional && o.permanentRepresentationUnderCommercialLaw &&
  (if o.hasShareCapital then decide (2 * o.votingCapitalProfessional > o.votingCapitalTotal)
   else decide (2 * o.votingRightsProfessional > o.votingRightsTotal))

/-- Source: Lei 53/2015 [corpo] art. 27 n.ºs 5–6 (vigor 1900-01-01). Deadline for the professional association:
    20 working days, 40 if clarification/improvement or information from another Member State was requested. -/
def registrationDeadline (clarificationOrInfoRequested : Bool) : Nat :=
  if clarificationOrInfoRequested then 40 else 20

/-- Source: Lei 53/2015 [corpo] art. 27 n.º 5 (vigor 1900-01-01). Tacit approval: the deadline (working days) has
    run out without a decision within it; the organisation is then registered for all legal purposes. -/
def tacitlyApproved (clarification : Bool) (workingDaysElapsed : Nat) (decisionOnWorkingDay : Option Nat) : Bool :=
  let lim := registrationDeadline clarification
  decide (workingDaysElapsed > lim) &&
  (match decisionOnWorkingDay with
   | none => true
   | some d => decide (d > lim))

/-- Without share capital only voting rights count (n.º 2). -/
theorem art27_noCapital_votes_only (o : ForeignOrg) (h : o.hasShareCapital = false) (c t : Nat) :
    foreignOrgEligible { o with votingCapitalProfessional := c, votingCapitalTotal := t } =
    foreignOrgEligible o := by
  simp [foreignOrgEligible, h]

/-- A request for clarification moves tacit approval later: approval under the 40-day rule implies it under 20. -/
theorem tacitApproval_extended_later (n : Nat) (d : Option Nat) (h : tacitlyApproved true n d = true) :
    tacitlyApproved false n d = true := by
  unfold tacitlyApproved registrationDeadline at *
  cases d <;> simp_all <;> omega

/-! ## Art. 28 — general meeting -/

/-- The acts listed in art. 28 n.º 2 a)–p). -/
inductive ReservedAct
  | consentTransferNonPartner | amortization | ownSharesDealing | extinguishIndustryShare
  | admitExcludePartner | appointRemoveManagers | realEstateOrEstablishment | approveAccounts
  | distributeProfits | suitsAgainstPartnersOrOfficers | consortiaGroupings | extendDuration
  | dissolution | mergerSplit | transformToGeneralRegime | amendContract
  deriving DecidableEq, Repr

inductive Organ | generalMeeting | management deriving DecidableEq, Repr

/-- Source: Lei 53/2015 [corpo] art. 28 n.ºs 1–2 (vigor 1900-01-01). Competent organ: the reserved acts of n.º 2
    always need a partners' resolution ("em qualquer caso"); other matters go to the meeting when not within the
    management's legal or statutory powers. -/
def competentOrgan (reserved : Option ReservedAct) (withinManagementPowers : Bool) : Organ :=
  match reserved with
  | some _ => .generalMeeting
  | none => if withinManagementPowers then .management else .generalMeeting

/-- Source: Lei 53/2015 [corpo] art. 28 n.º 2 h) (vigor 1900-01-01). Report and accounts must be deposited with the
    professional association within the 60 days after their approval. -/
def accountsDepositOnTime (approved deposited : Date) : Bool := withinDays approved deposited 60

/-! ## Arts. 29–31 — transfers of professional capital -/

/-- Source: Lei 53/2015 [corpo] art. 29 n.ºs 3, 6 (vigor 1900-01-01). Other professional partners must declare
    within 15 days of receiving the notice whether they exercise preference; if none answers in time the share may
    be transferred to a partner (or to a non-partner, subject to art. 30). -/
def preferenceAnswerOnTime (received answered : Date) : Bool := withinDays received answered 15

/-- Source: Lei 53/2015 [corpo] art. 29 n.º 5 (vigor 1900-01-01). Several exercising partners: pro rata to their
    holdings on the date of exercise, unless the contract says otherwise (floor division). -/
def preferenceAllocation (offered holding totalHoldingsOfExercisers : Nat) : Nat :=
  if totalHoldingsOfExercisers = 0 then 0 else offered * holding / totalHoldingsOfExercisers

/-- Source: Lei 53/2015 [corpo] art. 30 n.ºs 1, 3, 5 (vigor 1900-01-01). Transfer to a non-partner: the transferee
    must meet art. 8 n.º 2 and the company must consent; it has 45 days to answer, silence makes the transfer free. -/
def cessionToNonPartnerAllowed (meetsArt8n2 : Bool) (received today : Date) (answer : Option (Date × Bool)) :
    Bool :=
  meetsArt8n2 &&
  match answer with
  | some (d, consents) => if withinDays received d 45 then consents else
      decide (received.toDays + 45 < today.toDays)
  | none => decide (received.toDays + 45 < today.toDays)

/-- Source: Lei 53/2015 [corpo] art. 31 n.ºs 1–2 (vigor 1900-01-01). A refusal carries an amortization/acquisition
    proposal; it lapses (refusal stands) unless the partner accepts within 30 days. -/
def refusalProposalAccepted (notified : Date) (accepted : Option Date) : Bool :=
  match accepted with
  | some a => withinDays notified a 30
  | none => false

/-- Source: Lei 53/2015 [corpo] art. 31 n.ºs 4–5 (vigor 1900-01-01). The value offered may not be below the
    projected price unless the company objected within 30 days of the n.º 1 notification; then the arbitral
    commission (three professionals) fixes it. `none` = arbitration. -/
def refusalValueFloor (projectedPrice : Cents) (notified : Date) (objection : Option Date) : Option Cents :=
  match objection with
  | some o => if withinDays notified o 30 then none else some projectedPrice
  | none => some projectedPrice

/-- Source: Lei 53/2015 [corpo] art. 31 n.º 8 (vigor 1900-01-01). The amortization value is increased by the amount
    under art. 12 n.º 2 (an acquisition is not). -/
def refusalFinalValue (isAmortization : Bool) (baseValue art12n2Amount : Cents) : Cents :=
  if isAmortization then baseValue + art12n2Amount else baseValue

theorem proRata_two_partners_bounded (o a b : Nat) :
    preferenceAllocation o a (a + b) + preferenceAllocation o b (a + b) ≤ o := by
  unfold preferenceAllocation
  split
  · omega
  · rename_i h
    have hp : 0 < a + b := by omega
    have h1 := Nat.div_mul_le_self (o * a) (a + b)
    have h2 := Nat.div_mul_le_self (o * b) (a + b)
    have h3 : (o * a / (a + b) + o * b / (a + b)) * (a + b) ≤ o * (a + b) := by
      rw [Nat.add_mul, Nat.mul_add o a b]; omega
    exact Nat.le_of_mul_le_mul_right h3 hp

/-! ## Arts. 33–34 — non-voluntary transfer, extinction -/

/-- Source: Lei 53/2015 [corpo] art. 33 n.ºs 1–3 (vigor 1900-01-01). Non-voluntary inter vivos transfer: to someone
    not meeting art. 8 n.º 2 it has no effect and the company must amortize/acquire; otherwise it may, and the
    amortization resolution must be taken within 60 days of knowledge. -/
inductive NonVoluntaryOutcome | ineffectiveMustAmortize | mayAmortize | amortizationOutOfTime | transferStands
  deriving DecidableEq, Repr

/-- Source: Lei 53/2015 [corpo] art. 33 n.ºs 1–3 (vigor 1900-01-01). Outcome of a non-voluntary transfer. -/
def nonVoluntaryTransfer (acquirerMeetsArt8n2 : Bool) (knowledge : Date) (resolution : Option Date) :
    NonVoluntaryOutcome :=
  if !acquirerMeetsArt8n2 then .ineffectiveMustAmortize else
  match resolution with
  | some r => if withinDays knowledge r 60 then .mayAmortize else .amortizationOutOfTime
  | none => .transferStands

/-- Source: Lei 53/2015 [corpo] art. 34 n.ºs 2, 8, 9 (vigor 1900-01-01). On death (also interdiction/inabilitation,
    and cancellation of a required registration other than by expulsion or definitive ban) the company must, within
    30 days, acquire, amortize or have the share acquired. -/
def deathHandledOnTime (event handled : Date) : Bool := withinDays event handled 30

/-- Source: Lei 53/2015 [corpo] art. 34 n.º 9 (vigor 1900-01-01). Cancellation of registration triggers the death
    rules only if not due to expulsion/definitive ban and registration is required for the activity. -/
def cancellationTriggersDeathRules (byExpulsionOrDefinitiveBan registrationRequired : Bool) : Bool :=
  !byExpulsionOrDefinitiveBan && registrationRequired

/-- How the value is fixed under art. 34 n.ºs 4–6. -/
inductive ValueMethod | contractOrLawCriteria | agreementWithHeirs | arbitralCommission deriving DecidableEq, Repr

/-- Source: Lei 53/2015 [corpo] art. 34 n.ºs 4–7 (vigor 1900-01-01). Cascade: contract/legislation criteria, else
    agreement with the heirs, else the art. 31 commission; the result is increased by the art. 12 n.º 2 amount. -/
def deathValueMethod (criteriaExist agreementReached : Bool) : ValueMethod :=
  if criteriaExist then .contractOrLawCriteria
  else if agreementReached then .agreementWithHeirs else .arbitralCommission

/-- Source: Lei 53/2015 [corpo] art. 34 n.º 7 (vigor 1900-01-01). Final value = determined value + art. 12 n.º 2. -/
def deathFinalValue (determined art12n2Amount : Cents) : Cents := determined + art12n2Amount

/-- Source: Lei 53/2015 [corpo] art. 34 n.º 10 (vigor 1900-01-01). Amortization without capital reduction: the other
    partners' shares increase proportionally (new nominal of a remaining share, floor). -/
def proportionalIncrease (share remainingTotal capital : Nat) : Nat :=
  if remainingTotal = 0 then share else share * capital / remainingTotal

/-! ## Art. 35 — exoneration -/

/-- Source: Lei 53/2015 [corpo] art. 35 n.º 2 (vigor 1900-01-01). Grounds: voted against admission of new
    professional partners or extension of duration; just cause to exclude another partner (art. 36 n.º 1 a)) that
    the company does not act on. Other grounds ("designadamente") are an input. -/
def exonerationGround (votedAgainstNewPartners votedAgainstExtension exclusionCauseIgnored other : Bool) : Bool :=
  votedAgainstNewPartners || votedAgainstExtension || exclusionCauseIgnored || other

/-- Source: Lei 53/2015 [corpo] art. 35 n.º 4 (vigor 1900-01-01). Effective at the end of the social year of the
    communication, never before three months after it (reading: the later of the two dates). -/
def exonerationEffective (communication socialYearEnd : Date) : Date :=
  if (addMonths communication 3).key ≤ socialYearEnd.key then socialYearEnd else addMonths communication 3

/-- Source: Lei 53/2015 [corpo] art. 35 n.ºs 5–6 (vigor 1900-01-01). If the meeting rejects the ground only a court
    may authorise it; otherwise the company must amortize/acquire by the effective date. -/
def exonerationProceeds (meetingAccepts courtAuthorises : Bool) : Bool := meetingAccepts || courtAuthorises

theorem exonerationEffective_not_before (c e : Date) :
    e.key ≤ (exonerationEffective c e).key ∧ (addMonths c 3).key ≤ (exonerationEffective c e).key := by
  unfold exonerationEffective
  split <;> omega

/-! ## Arts. 37–38 — health impossibility, suspension -/

/-- Source: Lei 53/2015 [corpo] art. 37 n.ºs 1–2 (vigor 1900-01-01). Share of industry profits (per mille) after
    `m` whole months of impossibility, reading A (half for a subsequent period of up to two years: months 6–30);
    capital results are always kept; a more favourable contract clause prevails. -/
def industryShareA (contractMoreFavourable : Option Nat) (m : Nat) : Nat :=
  let legal := if m < 6 then 1000 else if m < 30 then 500 else 0
  match contractMoreFavourable with
  | some c => max c legal
  | none => legal

/-- Source: Lei 53/2015 [corpo] art. 37 n.º 2 (vigor 1900-01-01). Reading B: half only until two years of
    impossibility in total (months 6–24). -/
def industryShareB (m : Nat) : Nat := if m < 6 then 1000 else if m < 24 then 500 else 0

/-- Source: Lei 53/2015 [corpo] art. 37 n.º 3 (vigor 1900-01-01). The company may amortize/acquire the capital share
    (extinguishing the industry share) once the impossibility exceeds 30 months or a longer contractual period. -/
def healthAmortizationAllowed (contractPeriod : Option Nat) (m : Nat) : Bool :=
  decide (m > max 30 (contractPeriod.getD 30))

/-- Source: Lei 53/2015 [corpo] art. 38 (vigor 1900-01-01). Suspension of the required registration: capital results
    kept, half the industry profits only during the first six months, nothing afterwards. -/
def industryShareSuspended (m : Nat) : Nat := if m < 6 then 500 else 0

theorem readingA_half_ends_when_amortization_opens (m : Nat) :
    (industryShareA none m = 0) ↔ healthAmortizationAllowed none m = true ∨ m = 30 := by
  unfold industryShareA healthAmortizationAllowed
  simp
  constructor
  · intro h; split at h <;> (try split at h) <;> omega
  · intro h; split <;> (try split) <;> omega

theorem readingB_gap (m : Nat) (h1 : 24 ≤ m) (h2 : m ≤ 30) :
    industryShareB m = 0 ∧ industryShareA none m = 500 ∨ m = 30 ∧ industryShareB m = 0 ∧
      healthAmortizationAllowed none m = false := by
  unfold industryShareB industryShareA healthAmortizationAllowed
  by_cases h : m = 30
  · subst h; right; decide
  · left; simp; constructor <;> (split <;> (try split) <;> omega)

/-- During the first six months a sick partner keeps all industry profits, a suspended one only half. -/
theorem health_vs_suspension_first6 (m : Nat) (h : m < 6) :
    industryShareA none m = 1000 ∧ industryShareSuspended m = 500 := by
  simp [industryShareA, industryShareSuspended, h]

/-! ## Arts. 40, 42 — merger and split -/

/-- Source: Lei 53/2015 [corpo] art. 40 n.º 2 (vigor 2024-03-19). Merger plan approved by three quarters of the votes
    cast belonging to professional partners, whatever the professional capital represented. -/
def mergerApproved (votesFor votesCast : Nat) : Bool := decide (4 * votesFor ≥ 3 * votesCast) && decide (votesCast > 0)

/-- Source: Lei 53/2015 [corpo] art. 42 n.º 2 (vigor 1900-01-01). Split plan approved by three quarters of the votes
    cast belonging to professional partners (each participating company in a split-merger). -/
def splitApproved (votesFor votesCast : Nat) : Bool := decide (4 * votesFor ≥ 3 * votesCast) && decide (votesCast > 0)

theorem merger_split_same_rule : mergerApproved = splitApproved := rfl

theorem threeQuarters_unanimous (n : Nat) (h : 0 < n) : mergerApproved n n = true := by
  simp [mergerApproved]; omega

/-! ## Arts. 52-B, 52-D — multidisciplinary companies -/

/-- Source: Lei 53/2015 [corpo] art. 52-B n.ºs 1–2 (vigor 2024-03-19). Partners are the majority of the management
    body; at least one partner of each regulated profession in the object (unless art. 52-F applies). -/
def multidisciplinaryCompositionOk (partnersOnBoard boardSize : Nat) (everyProfessionRepresented art52F : Bool) :
    Bool :=
  decide (2 * partnersOnBoard > boardSize) && (everyProfessionRepresented || art52F)

/-- Source: Lei 53/2015 [corpo] art. 52-D n.ºs 2–3 (vigor 2024-03-19). Once composition requirements fail, the organs
    have six months to cure; afterwards the administrative dissolution procedure of DL 76-A/2006 applies. -/
def dissolutionProcedureApplies (irregularSince today : Date) (cured : Bool) : Bool :=
  !cured && decide ((addMonths irregularSince 6).key < today.key)

/-! ## Arts. 53, 54, 58 -/

/-- Source: Lei 53/2015 [corpo] art. 53 (vigor 1900-01-01). Pre-existing companies must adopt the new rules within
    180 days of the entry into force of the law adapting their association's statute to Lei 2/2013; otherwise they
    become general-regime companies and their registration is cancelled automatically. -/
def becomesGeneralRegime (adaptingLawInForce today : Date) (adopted : Bool) : Bool :=
  !adopted && decide (adaptingLawInForce.toDays + 180 < today.toDays)

/-- Source: Lei 53/2015 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Usurpation of functions (false appearance of a
    professional company): prison up to 2 years (24 months) or fine up to 240 days. -/
inductive Penalty | prisonMonths (n : Nat) | fineDays (n : Nat) deriving DecidableEq, Repr

/-- Source: Lei 53/2015 [corpo] art. 54 n.º 1 (vigor 1900-01-01). Penalty within the statutory maxima. -/
def usurpationPenaltyWithinFrame : Penalty → Bool
  | .prisonMonths n => decide (n ≤ 24)
  | .fineDays n => decide (n ≤ 240)

/-- Publication date (DR n.º 112/2015, Série I, 2015-06-11). -/
def publication : Date := ⟨2015, 6, 11⟩

/-- Source: Lei 53/2015 [corpo] art. 58 (vigor 1900-01-01). In force 30 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 30

theorem entryIntoForce_value : entryIntoForce = ⟨2015, 7, 11⟩ := by decide +kernel

end Law.Acts.Lei_53_2015.P007
