import Law.Common

/-!
# Varios, batch 1866 — military decorations (DL 316/2002), life-insurance beneficiary information
# (DL 384/2007), tourism schools (DL 226-A/2008), VAT refunds to non-established taxable persons
# (DL 186/2009), payment terms for agricultural and food products (DL 118/2010)

## Articles formalized
* DL 316/2002 [anexo] art. 16 (silver medal for distinguished services: a)/b) worthiness, c) three individual
  distinguished louvores in an order of a unit headed by a general officer; n.º 2 three-year exclusion),
  art. 29–31 (gold / silver / copper exemplary-conduct medals: 30 / 15 / 6 years), art. 48 (repeatable medals,
  six-month minimum for commemorative medals, one decoration per commission with campaign preference, new
  bar, exclusions from the recognition medal), art. 73 (pension of 10 % of a captain's base pay, economic
  insufficiency test, extinction, non-cumulation, transmission).
* DL 384/2007 [corpo] art. 2 (scope and exclusions), art. 5 (30-day information duties, one-year no-contact and
  one-year-after-term triggers), art. 13 (90-day transitional deadlines), art. 16 (entry into force 180 days after
  publication; art. 15 the day after).
* DL 226-A/2008 [corpo] art. 3 (types i/ii, reassessment at most every three years), art. 11-D (chairs,
  ordinary meeting once a semester, extraordinary meeting on the chair's initiative or at the request of 2/3).
* DL 186/2009 [decreto] art. 8 n.º 2 (DL 408/87 still applies to refund requests filed by 31 Dec 2009);
  [anexo] art. 3 (15-day forwarding), art. 8 (refund periods, 50 € / 400 € minima, 30 September deadline),
  art. 10 (information requests and one-month deadlines), art. 11 (4 / 6 / 8-month decision deadlines and the
  two-month rule of n.º 4), art. 14 (payment within 10 working days, EU bank account, transfer costs),
  art. 19 (non-EU applicants: documents, reciprocity, one-year certificate, one-month return, art. 8 minima).
* DL 118/2010 [corpo] art. 3-A (30 / 60-day payment caps by product type, buyer sector and turnover bands;
  start of the period; summary-of-invoices periods ≤ 20 / 50 days), art. 4 (delivery note, invoice contents,
  partial error, three-year retention), art. 5 (late-payment surcharge of 2 points; floor at the statutory rate),
  art. 10 (entry into force 90 days after publication).

Triaged: DL 226-A/2008 art. 2 (organisational).

## Modelling choices and readings
* Months are added keeping the day of month and clamping to the last day of the target month (`addMonths`);
  years are 12 months. Day periods are calendar days unless the text says "úteis"; working days are
  Monday–Friday minus a holiday predicate (input). Publication dates come from the DB header of each act.
* Money in cents, rates in milli-percent (`Law.Common`). Turnovers in whole euros.
* DL 316/2002 art. 16 n.º 2: the text does not say which louvor of a close pair is "not counted". Reading A
  drops only a louvor that has an earlier one (same service, same unit) less than three years older; reading B
  drops every louvor of such a pair. They differ (`silver_louvor_readings_differ`). Note, not a finding.
  "pode ser concedida" makes the medal discretionary: the functions give eligibility only.
* DL 316/2002 art. 29–31: the record is summarised by total effective years, whether any penalty was ever
  imposed, whether any was custodial, and effective years since the last penalty.
* DL 316/2002 art. 73: the pension is kept exact (`scaled`, units of 10⁻⁵ cent); captain's base pay and the
  minimum wage are parameters. Per-capita test cross-multiplied (2 × income < SMN × members).
* DL 384/2007 art. 13 n.º 2 "a partir da data da sua entrada em vigor" is read as the entry into force of the
  decree-law (art. 16 n.º 1). Art. 5 n.º 3 states no deadline of its own; only its trigger is encoded.
* DL 186/2009 art. 8 n.º 1 "deve reportar-se ao ano civil imediatamente anterior": reading `wholeYear` (the whole
  previous year) vs `withinYear` (any period inside it). Under `wholeYear`, a 3–11 month period of the previous
  year ending in December (or any non-January-start period) fits no paragraph (`art8_wholeYear_gap`); under
  `withinYear`, n.º 3 is subsumed by n.º 1 (`art8_n3_subsumed_within`). Note, not a finding.
* DL 186/2009 art. 11: n.º 2 (six months) and n.º 4 (two months from the reply or from the end of the one-month
  reply period, capped at eight months, "Não obstante o disposto no n.º 2") govern the same case. Reading A
  (n.º 4 displaces n.º 2) vs reading B (the later of the two, capped at eight months). Under reading A an early
  request answered at once leaves a deadline shorter than the four months of n.º 1
  (`art11_readingA_shorter_than_base`). Treated as a note (the text itself says n.º 4 prevails).
* DL 186/2009 art. 19 n.º 3: a certificate is taken as valid up to and including the same day one year later.
* DL 118/2010 art. 3-A: "entre X e Y" is read inclusively; boundary suppliers fall in two adjacent bands, which
  always give the same cap. The length of a summary-of-invoices period counts both end days. If the agreed
  summary period is too long, the general start (later of delivery and invoice) applies.
* DL 118/2010 art. 5 n.º 2: an agreed rate below the statutory rate is replaced by the statutory rate.

## Notes (not findings)
* DL 316/2002 art. 73 n.º 2: the per-capita branch can only matter for households of at least four people
  (`per_capita_branch_needs_four`); adding a member never removes eligibility (`insufficiency_mono_members`).
* DL 316/2002 art. 29: one non-custodial penalty bars the gold medal for ever, while it only delays silver and
  copper (`gold_needs_clean_record`, `silver_after_noncustodial`); a custodial penalty bars all three.
* DL 384/2007 art. 5 n.º 2: if the year of failed contact is counted from the last communication, the 30-day
  deadline "após a última comunicação" ends before the one-year condition is met (`noContact_deadline_before_trigger`).
  Read sensibly, the last communication is the last failed attempt; note only.
* DL 384/2007 art. 2 n.º 2 a) and c) exclude short and credit-linked *insurance* contracts only, so a one-month
  capitalisation operation stays in scope (`short_capitalisation_in_scope`).
* DL 186/2009 art. 8: 400 € is excluded for current-year requests ("superior") while 50 € is included for
  previous-year ones ("não inferior").

## Findings
None.

## Left out
The regimes cited by reference (art. 19 n.º 1 of DL 316/2002, the blood-price pension rules, art. 8 and 15 of
DL 384/2007, art. 118 RJCS, the Código Comercial art. 102 rate, Recommendation 2003/361/CE), the data
interconnection protocol (DL 384/2007 art. 5 n.º 7–9), and the revocations in DL 186/2009 [decreto] art. 8 n.º 1.
-/

namespace Law.Acts.Varios.P1866

open Law

/-! ### Shared helpers -/

/-- `k` months after `t`, same day of month clamped to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let i := t.m - 1 + k
  let y := t.y + i / 12
  let m := i % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

def dmin (a b : Date) : Date := if a ≤ b then a else b
def dmax (a b : Date) : Date := if a ≤ b then b else a

/-- Monday–Friday and not a holiday. -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := t.weekday < 5 && !hol t

/-- First working day strictly after `t` (bounded search of 30 days). -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t.addDays 1
  | fuel + 1 =>
    let u := t.addDays 1
    if isWorkingDay hol u then u else nextWorkingDay hol u fuel

/-- `k` working days after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => addWorkingDays hol (nextWorkingDay hol t 30) k

/-! ## DL 316/2002 — military decorations -/

/-- A louvor (commendation) relevant to art. 16 n.º 1 c). -/
structure Louvor where
  unit : Nat               -- unit, establishment or body where the service was rendered
  service : Nat            -- identical services share a code
  date : Date
  individual : Bool
  expresslyDistinct : Bool
  generalOfficerOrder : Bool  -- in the order of a unit/establishment/body headed by a general officer
  qualifyingService : Bool    -- one of the services of art. 19 n.º 1 or art. 16 n.º 1 a)/b)
  deriving DecidableEq, Repr

def Louvor.eligible (l : Louvor) : Bool :=
  l.individual && l.expresslyDistinct && l.generalOfficerOrder && l.qualifyingService

def sameService (a b : Louvor) : Bool := a.unit == b.unit && a.service == b.service

/-- `b` is at or after `a` and less than three years later. -/
def within3y (a b : Date) : Bool := decide (a ≤ b) && decide (b < addYears a 3)

/-- Source: DL 316/2002 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Reading A: a louvor is not counted when an
earlier eligible louvor for an identical service in the same unit is less than three years older. -/
def countLouvoresA (ls : List Louvor) : Nat :=
  (ls.filter fun l => l.eligible &&
    !(ls.any fun e => e.eligible && sameService e l && decide (e.date < l.date) && within3y e.date l.date)).length

/-- Source: DL 316/2002 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Reading B: every louvor of a pair for an
identical service in the same unit dated less than three years apart is not counted. -/
def countLouvoresB (ls : List Louvor) : Nat :=
  (ls.filter fun l => l.eligible &&
    !(ls.any fun e => e != l && e.eligible && sameService e l &&
      (within3y e.date l.date || within3y l.date e.date))).length

inductive LouvorReading | A | B
  deriving DecidableEq, Repr

/-- Source: DL 316/2002 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Eligibility for the silver medal of
distinguished services: a) or b) (judgment, inputs) or c) three counted individual distinguished louvores. -/
def silverDistinguishedEligible (rd : LouvorReading) (aNotableAct bExceptionalCommission : Bool)
    (ls : List Louvor) : Bool :=
  aNotableAct || bExceptionalCommission ||
    decide (3 ≤ (match rd with | .A => countLouvoresA ls | .B => countLouvoresB ls))

def lv (u s : Nat) (d : Date) : Louvor := ⟨u, s, d, true, true, true, true⟩

/-- Four louvores, the first two for the same service in the same unit one year apart: reading A counts three
(medal reachable under c)), reading B two (not reachable). -/
theorem silver_louvor_readings_differ :
    let ls := [lv 1 1 ⟨2010, 1, 1⟩, lv 1 1 ⟨2011, 1, 1⟩, lv 2 1 ⟨2012, 1, 1⟩, lv 3 2 ⟨2013, 1, 1⟩]
    countLouvoresA ls = 3 ∧ countLouvoresB ls = 2 ∧
    silverDistinguishedEligible .A false false ls = true ∧
    silverDistinguishedEligible .B false false ls = false := by
  decide +kernel

/-- Conduct record for the exemplary-conduct medals. -/
structure ConductRecord where
  effectiveYears : Nat
  penalised : Bool              -- any disciplinary or criminal penalty ever imposed
  anyCustodial : Bool           -- some penalty deprived of liberty
  yearsSinceLastPenalty : Nat   -- effective service since the last penalty
  deriving Repr

/-- Source: DL 316/2002 [anexo] art. 29 (vigor 1900-01-01). Gold medal: 30 years of effective service without
any disciplinary or criminal penalty. -/
def goldConduct (r : ConductRecord) : Bool := decide (30 ≤ r.effectiveYears) && !r.penalised

/-- `n` years without penalty, or, after non-custodial penalties only, `n` years without a new one. -/
def exemplaryAfter (n : Nat) (r : ConductRecord) : Bool :=
  decide (n ≤ r.effectiveYears) &&
    (!r.penalised || (!r.anyCustodial && decide (n ≤ r.yearsSinceLastPenalty)))

/-- Source: DL 316/2002 [anexo] art. 30 (vigor 1900-01-01). Silver medal: 15 years, clean or 15 years after a
non-custodial penalty. -/
def silverConduct (r : ConductRecord) : Bool := exemplaryAfter 15 r

/-- Source: DL 316/2002 [anexo] art. 31 (vigor 1900-01-01). Copper medal: six years, clean or six years after a
non-custodial penalty. -/
def copperConduct (r : ConductRecord) : Bool := exemplaryAfter 6 r

theorem gold_imp_silver_imp_copper (r : ConductRecord) :
    (goldConduct r = true → silverConduct r = true) ∧
    (silverConduct r = true → copperConduct r = true) := by
  cases r with
  | mk e p c y =>
    simp only [goldConduct, silverConduct, copperConduct, exemplaryAfter, Bool.and_eq_true,
      Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq]
    constructor
    · intro ⟨h1, h2⟩; exact ⟨by omega, Or.inl h2⟩
    · intro ⟨h1, h2⟩
      refine ⟨by omega, ?_⟩
      rcases h2 with h | ⟨h, h'⟩
      · exact Or.inl h
      · exact Or.inr ⟨h, by omega⟩

/-- Any penalty bars the gold medal whatever the length of service. -/
theorem gold_needs_clean_record (r : ConductRecord) (h : r.penalised = true) : goldConduct r = false := by
  simp [goldConduct, h]

/-- A non-custodial penalty followed by 15 years without a new one still gives the silver medal. -/
theorem silver_after_noncustodial (r : ConductRecord) (hc : r.anyCustodial = false)
    (hy : 15 ≤ r.yearsSinceLastPenalty) (he : 15 ≤ r.effectiveYears) : silverConduct r = true := by
  simp [silverConduct, exemplaryAfter, hc, hy, he]

/-- A custodial penalty bars silver and copper. -/
theorem custodial_bars_conduct_medals (r : ConductRecord) (hp : r.penalised = true)
    (hc : r.anyCustodial = true) : silverConduct r = false ∧ copperConduct r = false := by
  simp [silverConduct, copperConduct, exemplaryAfter, hp, hc]

inductive Medal
  | featsInCampaign | woundedInCampaign | recognition
  | campaignsCommemorative | specialCommissionsCommemorative | other
  deriving DecidableEq, Repr

/-- Source: DL 316/2002 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Medals that may be awarded more than once. -/
def repeatable : Medal → Bool
  | .featsInCampaign | .woundedInCampaign | .recognition => true
  | _ => false

structure Participation where
  start : Date
  finish : Date
  wholeDuration : Bool                 -- took part for the whole operation/commission
  operationShorterThanSixMonths : Bool
  stoppedByServiceAccidentOrIllness : Bool
  deriving Repr

inductive Award | entitled | discretionary | none
  deriving DecidableEq, Repr

/-- Source: DL 316/2002 [anexo] art. 48 n.º 2 (vigor 1900-01-01). Commemorative medals: at least six months, or
the whole duration if shorter; a shorter period may be accepted after an accident or illness in service. -/
def commemorativeAward (p : Participation) : Award :=
  if addMonths p.start 6 ≤ p.finish || (p.wholeDuration && p.operationShorterThanSixMonths) then .entitled
  else if p.stoppedByServiceAccidentOrIllness then .discretionary
  else .none

/-- Source: DL 316/2002 [anexo] art. 48 n.º 3 (vigor 1900-01-01). One commission gives one decoration, the
campaigns medal being preferred. -/
def decorationForCommission (campaignOk specialOk : Bool) : Option Medal :=
  if campaignOk then some .campaignsCommemorative
  else if specialOk then some .specialCommissionsCommemorative else none

/-- Source: DL 316/2002 [anexo] art. 48 n.º 4 (vigor 1900-01-01). A new bar per commission for those already
holding a commemorative medal, if the n.º 2 conditions are met. -/
def newBar (alreadyDecorated : Bool) (p : Participation) : Bool :=
  alreadyDecorated && commemorativeAward p == .entitled

structure RecognitionBars where
  expulsionAccessory : Bool
  prisonMonths : Nat
  crimeAgainstPeaceStateSovereigntyRuleOfLaw : Bool
  separationFromService : Bool
  informationToEnemy : Bool
  deriving Repr

/-- Source: DL 316/2002 [anexo] art. 48 n.º 5 (vigor 1900-01-01). The recognition medal is not granted in any
of cases a)–e) (prison "superior a três anos" = more than 36 months). -/
def recognitionBarred (b : RecognitionBars) : Bool :=
  b.expulsionAccessory || decide (36 < b.prisonMonths) || b.crimeAgainstPeaceStateSovereigntyRuleOfLaw ||
    b.separationFromService || b.informationToEnemy

/-- Source: DL 316/2002 [anexo] art. 73 n.º 2 (vigor 1900-01-01). Economic insufficiency: household gross
monthly income ≤ 1,5 × minimum wage, or, if higher, per-capita income below half the minimum wage. -/
def insufficiency (smn income : Cents) (members : Nat) : Bool :=
  decide (2 * income ≤ 3 * smn) || decide (2 * income < smn * (members : Int))

/-- Source: DL 316/2002 [anexo] art. 73 n.º 1 (vigor 1900-01-01). Pension of 10 % of a captain's base pay
(exact, units of 10⁻⁵ cent). -/
def pensionScaled (captainBase : Cents) : Int := scaled captainBase 10000

/-- Source: DL 316/2002 [anexo] art. 73 n.º 1, n.º 4 (vigor 1900-01-01). Entitlement: holder of the military
valour medal or the war cross, application made, economic insufficiency, and the right to wear the decoration
not lost. -/
def pensionEntitled (valourOrWarCross requested stillWearsDecoration : Bool) (smn income : Cents)
    (members : Nat) : Bool :=
  valourOrWarCross && requested && insufficiency smn income members && stillWearsDecoration

/-- Source: DL 316/2002 [anexo] art. 73 n.º 5 (vigor 1900-01-01). Not cumulable with another decoration or
exceptional-services pension: the beneficiary receives the one chosen. -/
def decorationPensionPaid (thisPension otherPension : Int) (choosesThis : Bool) : Int :=
  if otherPension = 0 then thisPension else if choosesThis then thisPension else otherPension

inductive Survivor | spouse | minorChild | incapableChild | adultCapableChild | other
  deriving DecidableEq, Repr

/-- Source: DL 316/2002 [anexo] art. 73 n.º 6 (vigor 1900-01-01). Transmission to the surviving spouse and minor
or incapable children. -/
def pensionTransmissible : Survivor → Bool
  | .spouse | .minorChild | .incapableChild => true
  | _ => false

/-- The per-capita branch can only add eligibility for households of four or more. -/
theorem per_capita_branch_needs_four (smn income : Cents) (members : Nat) (hs : 0 ≤ smn)
    (h1 : ¬ 2 * income ≤ 3 * smn) (h2 : 2 * income < smn * (members : Int)) : 4 ≤ members := by
  unfold Cents at *
  apply Classical.byContradiction
  intro hm
  have hm' : (members : Int) ≤ 3 := by omega
  have := Int.mul_le_mul_of_nonneg_left hm' hs
  omega

/-- A larger household never loses eligibility. -/
theorem insufficiency_mono_members (smn income : Cents) (m m' : Nat) (hs : 0 ≤ smn) (hm : m ≤ m')
    (h : insufficiency smn income m = true) : insufficiency smn income m' = true := by
  unfold Cents at *
  simp only [insufficiency, Bool.or_eq_true, decide_eq_true_eq] at *
  rcases h with h | h
  · exact Or.inl h
  · right
    have hc : (m : Int) ≤ (m' : Int) := by omega
    exact Int.lt_of_lt_of_le h (Int.mul_le_mul_of_nonneg_left hc hs)

/-! ## DL 384/2007 — information to life-insurance beneficiaries -/

inductive Product | life | personalAccident | capitalisation
  deriving DecidableEq, Repr

structure Contract where
  product : Product
  deathBeneficiary : Bool
  start : Date
  finish : Option Date            -- none: no fixed term
  inFreeResolutionPeriod : Bool
  creditLinkedFullIdentity : Bool -- insured capital always equals debt, lender sole beneficiary
  deriving Repr

def Contract.isInsurance (c : Contract) : Bool := c.product != .capitalisation

/-- Source: DL 384/2007 [corpo] art. 2 (vigor 2013-08-07). In scope: life, personal-accident or capitalisation
with death beneficiaries, except a) insurance for ≤ 2 months, b) during free resolution, c) credit-linked
insurance with full identity of capital and debt. -/
def inScope384 (c : Contract) : Bool :=
  let shortTerm := match c.finish with
    | some f => decide (f ≤ addMonths c.start 2)
    | none => false
  c.deathBeneficiary && !(c.isInsurance && shortTerm) && !c.inFreeResolutionPeriod &&
    !(c.isInsurance && c.creditLinkedFullIdentity)

theorem short_capitalisation_in_scope :
    inScope384 ⟨.capitalisation, true, ⟨2025, 1, 1⟩, some ⟨2025, 2, 1⟩, false, false⟩ = true ∧
    inScope384 ⟨.life, true, ⟨2025, 1, 1⟩, some ⟨2025, 2, 1⟩, false, false⟩ = false := by
  decide +kernel

/-- Source: DL 384/2007 [corpo] art. 5 n.º 1 (vigor 2026-05-02). Written notice to the beneficiary within 30 days
of the insurer learning of the death. -/
def deathNoticeDeadline (knowledge : Date) : Date := knowledge.addDays 30

/-- Source: DL 384/2007 [corpo] art. 5 n.º 2 (vigor 2026-05-02). After one continuous year of proven
impossibility of contact, the insurer informs the beneficiary within 30 days of the last communication,
provided one of them expressly authorised it. Returns the deadline when the duty arises. -/
def noContactNoticeDeadline (oneYearNoContact authorised : Bool) (lastCommunication : Date) : Option Date :=
  if oneYearNoContact && authorised then some (lastCommunication.addDays 30) else none

/-- Source: DL 384/2007 [corpo] art. 5 n.º 3, n.º 4 (vigor 2026-05-02). The same duty arises one year after the
term when redemption or reimbursement is not claimed, except on denúncia or renúncia. -/
def unclaimedAfterTermDuty (term today : Date) (claimed denunciationOrWaiver : Bool) : Bool :=
  !denunciationOrWaiver && !claimed && decide (addYears term 1 ≤ today)

/-- If the year of failed contact is counted from the last communication, the 30-day deadline has passed
before the one-year condition is met. -/
theorem noContact_deadline_before_trigger :
    let last : Date := ⟨2025, 3, 1⟩
    noContactNoticeDeadline true true last = some ⟨2025, 3, 31⟩ ∧ (⟨2025, 3, 31⟩ : Date) < addYears last 1 := by
  decide +kernel

/-- Source: DL 384/2007 [corpo] art. 16 (vigor 1900-01-01). Publication date and entry into force: 180 days after
publication (n.º 1); art. 15 the day after publication (n.º 2). -/
def publication384 : Date := ⟨2007, 11, 19⟩
def entryIntoForce384 : Date := publication384.addDays 180
def art15EntryIntoForce384 : Date := publication384.addDays 1

theorem entry384_dates : entryIntoForce384 = ⟨2008, 5, 17⟩ ∧ art15EntryIntoForce384 = ⟨2007, 11, 20⟩ := by
  decide +kernel

/-- Source: DL 384/2007 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Insurers comply with art. 8 within 90 days of
the publication of the regulatory norm (date is an input). -/
def art8ComplianceDeadline (normPublication : Date) : Date := normPublication.addDays 90

/-- Source: DL 384/2007 [corpo] art. 13 n.º 2 (vigor 1900-01-01). For contracts in force, written consent
(art. 5 n.º 2) is requested within 90 days of the decree-law's entry into force. -/
def consentRequestDeadline : Date := entryIntoForce384.addDays 90

theorem consent_deadline_date : consentRequestDeadline = ⟨2008, 8, 15⟩ := by decide +kernel

/-! ## DL 226-A/2008 — tourism schools -/

inductive SchoolType | typeI | typeII
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2008 [corpo] art. 3 n.º 2, n.º 4 (vigor 2019-08-15). Schools are classified type i or ii;
the classification requirements are reassessed at most every three years. -/
def reassessmentDue (lastAssessment : Date) : Date := addYears lastAssessment 3

def reassessmentOverdue (lastAssessment today : Date) : Bool := decide (reassessmentDue lastAssessment < today)

inductive Commission | national | regional
  deriving DecidableEq, Repr

inductive Chair | turismoRepresentative | schoolDirector
  deriving DecidableEq, Repr

/-- Source: DL 226-A/2008 [corpo] art. 11-D (vigor 2019-08-15). Chairs (n.º 1, 2); extraordinary meetings when
convened by the chair on its own initiative or at the request of at least two thirds of the members (n.º 3). -/
def commissionChair : Commission → Chair
  | .national => .turismoRepresentative
  | .regional => .schoolDirector

def extraordinaryMeetingDue (chairInitiative : Bool) (requesting members : Nat) : Bool :=
  chairInitiative || decide (2 * members ≤ 3 * requesting)

/-- Source: DL 226-A/2008 [corpo] art. 11-D n.º 3 (vigor 2019-08-15). One ordinary meeting per semester. -/
def ordinaryMeetingsCompliant (ordinaryInSemester : Nat) : Bool := ordinaryInSemester == 1

/-! ## DL 186/2009 — VAT refunds to taxable persons not established in Portugal -/

/-- Source: DL 186/2009 [decreto] art. 8 n.º 2 (vigor 1900-01-01). DL 408/87, though revoked, still governs
refund requests filed by 31 December 2009. -/
def oldRegimeApplies (filed : Date) : Bool := decide (filed ≤ ⟨2009, 12, 31⟩)

/-- Source: DL 186/2009 [anexo] art. 3 (vigor 1900-01-01). The request is forwarded to the Member State of refund
within 15 days of receipt, once the NIF and normal-regime status are verified; otherwise not forwarded. -/
def forwardingDeadline (validNif normalRegime : Bool) (received : Date) : Option Date :=
  if validNif && normalRegime then some (received.addDays 15) else none

/-- A refund period: months `firstMonth..lastMonth` of `year`. -/
structure RefundPeriod where
  year : Nat
  firstMonth : Nat
  lastMonth : Nat
  deriving DecidableEq, Repr

def RefundPeriod.months (p : RefundPeriod) : Nat := p.lastMonth + 1 - p.firstMonth
def RefundPeriod.valid (p : RefundPeriod) : Bool :=
  decide (1 ≤ p.firstMonth) && decide (p.firstMonth ≤ p.lastMonth) && decide (p.lastMonth ≤ 12)

inductive Art8Reading | wholeYear | withinYear
  deriving DecidableEq, Repr

/-- Source: DL 186/2009 [anexo] art. 8 n.º 1 (vigor 2018-01-01). Previous calendar year, amount ≥ 50 €. -/
def art8n1 (rd : Art8Reading) (filed : Date) (p : RefundPeriod) (amount : Cents) : Bool :=
  decide (p.year + 1 = filed.y) && decide (5000 ≤ amount) &&
    (match rd with
     | .wholeYear => p.firstMonth == 1 && p.lastMonth == 12
     | .withinYear => true)

/-- Source: DL 186/2009 [anexo] art. 8 n.º 2 (vigor 2018-01-01). Current calendar year, at least three
consecutive months, amount > 400 €. -/
def art8n2 (filed : Date) (p : RefundPeriod) (amount : Cents) : Bool :=
  decide (p.year = filed.y) && decide (3 ≤ p.months) && decide (40000 < amount)

/-- Source: DL 186/2009 [anexo] art. 8 n.º 3 (vigor 2018-01-01). Under three months, ending 31 December of the
previous year, amount ≥ 50 €. -/
def art8n3 (filed : Date) (p : RefundPeriod) (amount : Cents) : Bool :=
  decide (p.year + 1 = filed.y) && p.lastMonth == 12 && decide (p.months < 3) && decide (5000 ≤ amount)

/-- Source: DL 186/2009 [anexo] art. 8 n.º 5 (vigor 2018-01-01). Filing deadline: 30 September of the year after
the tax became chargeable (the period's year). -/
def art8Deadline (p : RefundPeriod) : Date := ⟨p.year + 1, 9, 30⟩

def art8Admissible (rd : Art8Reading) (filed : Date) (p : RefundPeriod) (amount : Cents) : Bool :=
  p.valid && (art8n1 rd filed p amount || art8n2 filed p amount || art8n3 filed p amount) &&
    decide (filed ≤ art8Deadline p)

/-- Under the whole-year reading, July–December of the previous year fits no paragraph; under the
within-year reading it is admissible. -/
theorem art8_wholeYear_gap :
    art8Admissible .wholeYear ⟨2025, 3, 1⟩ ⟨2024, 7, 12⟩ 100000 = false ∧
    art8Admissible .withinYear ⟨2025, 3, 1⟩ ⟨2024, 7, 12⟩ 100000 = true := by
  decide +kernel

/-- Under the within-year reading, n.º 3 adds nothing to n.º 1. -/
theorem art8_n3_subsumed_within (filed : Date) (p : RefundPeriod) (amount : Cents)
    (h : art8n3 filed p amount = true) : art8n1 .withinYear filed p amount = true := by
  simp only [art8n3, art8n1, Bool.and_eq_true, decide_eq_true_eq] at *
  exact ⟨⟨h.1.1.1, h.2⟩, trivial⟩

/-- 400 € exactly is enough for a previous-year request but not for a current-year one. -/
theorem art8_400_boundary :
    art8Admissible .wholeYear ⟨2025, 3, 1⟩ ⟨2024, 1, 12⟩ 40000 = true ∧
    art8Admissible .wholeYear ⟨2025, 9, 1⟩ ⟨2025, 1, 6⟩ 40000 = false := by
  decide +kernel

/-- Source: DL 186/2009 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Additional information may be requested only
within the four-month decision period of art. 11 n.º 1. -/
def infoRequestTimely (received request : Date) : Bool := decide (request ≤ addMonths received 4)

/-- Source: DL 186/2009 [anexo] art. 10 n.º 5, n.º 6 (vigor 1900-01-01). Information is due within one month of
the addressee receiving the request; originals are returned within one month of their receipt. -/
def infoReplyDeadline (requestReceived : Date) : Date := addMonths requestReceived 1
def originalsReturnDeadline (originalsReceived : Date) : Date := addMonths originalsReceived 1

inductive InfoStage | noRequest | additional | further
  deriving DecidableEq, Repr

inductive Art11Reading | n4Displaces | laterOfBoth
  deriving DecidableEq, Repr

/-- Source: DL 186/2009 [anexo] art. 11 (vigor 1900-01-01). Decision deadline: 4 months (n.º 1), 6 months with
additional information (n.º 2), 8 months with further information (n.º 3); n.º 4: two months from the reply
(or from the end of the art. 10 n.º 5 period without reply), never beyond 8 months. -/
def decisionDeadline (rd : Art11Reading) (stage : InfoStage) (received requestReceived : Date)
    (reply : Option Date) : Date :=
  let anchor := reply.getD (infoReplyDeadline requestReceived)
  let n4 := dmin (addMonths anchor 2) (addMonths received 8)
  match stage with
  | .noRequest => addMonths received 4
  | .further => addMonths received 8
  | .additional =>
    match rd with
    | .n4Displaces => n4
    | .laterOfBoth => dmin (dmax (addMonths received 6) (addMonths anchor 2)) (addMonths received 8)

/-- Under reading A an early request answered at once shortens the deadline below the four months of n.º 1;
under reading B it is six months. -/
theorem art11_readingA_shorter_than_base :
    let r : Date := ⟨2025, 1, 1⟩
    decisionDeadline .n4Displaces .additional r ⟨2025, 1, 3⟩ (some ⟨2025, 1, 5⟩) = ⟨2025, 3, 5⟩ ∧
    (⟨2025, 3, 5⟩ : Date) < addMonths r 4 ∧
    decisionDeadline .laterOfBoth .additional r ⟨2025, 1, 3⟩ (some ⟨2025, 1, 5⟩) = ⟨2025, 7, 1⟩ := by
  decide +kernel

/-- Source: DL 186/2009 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Payment within 10 working days of the end of
the applicable art. 11 decision period. -/
def paymentDeadline (hol : Date → Bool) (decisionPeriodEnd : Date) : Date :=
  addWorkingDays hol decisionPeriodEnd 10

/-- Source: DL 186/2009 [anexo] art. 14 n.º 2, n.º 3 (vigor 1900-01-01). Payment only to an account at a credit
institution in a Member State; transfer costs are deducted from the amount paid. -/
def amountTransferred (bankInMemberState : Bool) (refund transferCosts : Cents) : Option Cents :=
  if bankInMemberState then some (refund - transferCosts) else none

structure NonEuRequest where
  filed : Date
  originalsOrElectronicList : Bool  -- n.º 1 a), or n.º 5 electronic list
  certificate : Bool                -- n.º 1 b) certificate of liability to turnover tax
  certificateIssued : Date
  reciprocalRightShown : Bool
  reciprocityAgreement : Bool
  deriving Repr

/-- Source: DL 186/2009 [anexo] art. 19 (vigor 2018-01-01). Request of an applicant established outside the EU:
documents (n.º 1, 5), recognition waived under a reciprocity agreement (n.º 2), certificate valid one year from
issue (n.º 3), art. 8 periods, deadline and minima (n.º 1, 7). -/
def nonEuAdmissible (rd : Art8Reading) (r : NonEuRequest) (p : RefundPeriod) (amount : Cents) : Bool :=
  r.originalsOrElectronicList && r.certificate && (r.reciprocalRightShown || r.reciprocityAgreement) &&
    decide (r.filed ≤ addYears r.certificateIssued 1) && art8Admissible rd r.filed p amount

/-- Source: DL 186/2009 [anexo] art. 19 n.º 4 (vigor 2018-01-01). Stamped invoices are returned within one month. -/
def stampedInvoicesReturnDeadline (received : Date) : Date := addMonths received 1

/-! ## DL 118/2010 — payment terms for agricultural and food products -/

def bandA (s b : Nat) : Bool := decide (s ≤ 2000000) && decide (2000000 < b)
def bandB (s b : Nat) : Bool := decide (2000000 ≤ s ∧ s ≤ 10000000) && decide (10000000 < b)
def bandC (s b : Nat) : Bool := decide (10000000 ≤ s ∧ s ≤ 50000000) && decide (50000000 < b)
def bandD (s b : Nat) : Bool := decide (50000000 ≤ s ∧ s ≤ 150000000) && decide (150000000 < b)
def bandE (s b : Nat) : Bool := decide (150000000 ≤ s ∧ s ≤ 350000000) && decide (350000000 < b)

/-- Source: DL 118/2010 [corpo] art. 3-A n.º 1, n.º 3, n.º 4 (vigor 2021-11-01). Maximum payment term in days
(none: not covered). Perishables: 30 days in bands a)–e). Non-perishables: 30 days in bands a)–b) unless the
buyer is in restaurants and drinks; 60 days for such buyers in a)–b) and for any buyer in c)–e). Supplier and
buyer annual turnover in euros. -/
def maxPaymentDays (perishable horeca : Bool) (s b : Nat) : Option Nat :=
  if perishable then
    (if bandA s b || bandB s b || bandC s b || bandD s b || bandE s b then some 30 else none)
  else if !horeca && (bandA s b || bandB s b) then some 30
  else if (horeca && (bandA s b || bandB s b)) || bandC s b || bandD s b || bandE s b then some 60
  else none

/-- Source: DL 118/2010 [corpo] art. 3-A n.º 5 (vigor 2021-11-01). Start of the period: the later of delivery
and invoice, or the end of an agreed summary-of-invoices period not exceeding 20 days (30-day cases) or 50 days
(60-day case). -/
def termStart (capDays : Nat) (delivery invoice : Date) (summary : Option (Date × Date)) : Date :=
  let general := dmax delivery invoice
  match summary with
  | some (a, e) =>
    let maxLen := if capDays = 60 then 50 else 20
    if e.toDays + 1 - a.toDays ≤ maxLen then e else general
  | none => general

/-- Source: DL 118/2010 [corpo] art. 3-A (vigor 2021-11-01). Prohibited practice: paying later than the cap
counted from the start of the period. -/
def latePaymentProhibited (perishable horeca : Bool) (s b : Nat) (delivery invoice : Date)
    (summary : Option (Date × Date)) (paid : Date) : Bool :=
  match maxPaymentDays perishable horeca s b with
  | some n => decide ((termStart n delivery invoice summary).addDays n < paid)
  | none => false

/-- Wherever non-perishables are covered, perishables are covered with a cap that is no longer. -/
theorem perishable_cap_le (horeca : Bool) (s b n : Nat) (h : maxPaymentDays false horeca s b = some n) :
    maxPaymentDays true horeca s b = some 30 ∧ 30 ≤ n := by
  cases horeca <;>
  simp only [maxPaymentDays, bandA, bandB, bandC, bandD, bandE, Bool.not_false, Bool.not_true,
    Bool.true_and, Bool.false_and, Bool.false_or, Bool.or_eq_true,
    Bool.and_eq_true, decide_eq_true_eq, if_true, if_false, Bool.false_eq_true] at h ⊢ <;>
  split at h <;> (try split at h) <;> simp_all <;> omega

/-- Source: DL 118/2010 [corpo] art. 4 n.º 1, n.º 2 (vigor 2021-11-01). Delivery note signed by both parties with
the receipt date and the regime mention; invoice stating the due date and the regime, covering only covered
products. -/
def deliveryNoteCompliant (signedSupplier signedBuyer receiptDate regimeMention : Bool) : Bool :=
  signedSupplier && signedBuyer && receiptDate && regimeMention

def invoiceCompliant (dueDateAndRegime onlyCoveredProducts : Bool) : Bool :=
  dueDateAndRegime && onlyCoveredProducts

/-- Source: DL 118/2010 [corpo] art. 4 n.º 3 (vigor 2021-11-01). An alleged material error affects only its own
portion; payment is deemed demanded for the rest. -/
def amountDemandedDespiteError (invoiceTotal erroneousPortion : Cents) : Cents := invoiceTotal - erroneousPortion

/-- Source: DL 118/2010 [corpo] art. 4 n.º 4 (vigor 2021-11-01). Delivery notes and invoices are kept for three
years. -/
def keepRecordsUntil (issued : Date) : Date := addYears issued 3

/-- Source: DL 118/2010 [corpo] art. 5 n.º 1, n.º 2 (vigor 2021-11-01). Late-payment rate: the statutory
(art. 102 Código Comercial) or agreed rate plus 2 points; an agreed rate below the statutory one is not
allowed (replaced by it). Rates in milli-percent. -/
def latePaymentRate (statutory : Rate) (agreed : Option Rate) : Rate :=
  (match agreed with
   | some a => max a statutory
   | none => statutory) + 2000

theorem late_rate_floor (statutory : Rate) (agreed : Option Rate) :
    statutory + 2000 ≤ latePaymentRate statutory agreed := by
  cases agreed <;> simp [latePaymentRate] <;> omega

/-- Source: DL 118/2010 [corpo] art. 10 (vigor 1900-01-01). Entry into force 90 days after publication
(2010-10-25). -/
def publication118 : Date := ⟨2010, 10, 25⟩
def entryIntoForce118 : Date := publication118.addDays 90

theorem entry118_date : entryIntoForce118 = ⟨2011, 1, 23⟩ := by decide +kernel

end Law.Acts.Varios.P1866
