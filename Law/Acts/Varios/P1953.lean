import Law.Common

/-!
# Varios batch 1953: Portaria 1085-A/2004, 311-C/2005, 265/2012, 122/2014, 96/2014, 102/2014, 74/2014

## Articles formalized
* Portaria 1085-A/2004 [decreto] 14: income documents of a legal-person / EIRL / trader applicant for legal aid
  (12 months of VAT returns, accounts of the last 3 closed years or of all years since incorporation, trial balance
  only for companies).
* Portaria 311-C/2005 [anexo] 10: authorisation of special warning devices (application elements, digital
  submission, term ≤ 3 years, renewal ≤ 3 years).
* Portaria 265/2012 [decreto] 4, 5, 9, 11: school autonomy contracts — curricular-time floors (75 % of the national
  minimum, full minimum for Portuguese and Mathematics, 45 min/week), approvals; contract duration (≥ 3 school
  years as a rule; priority schools 1 year renewable twice); follow-up committee and its majority; renewal
  (≥ 1 school year, express agreement, positive evaluation).
* Portaria 122/2014 [corpo] 3, 4, 5: SNAC fees — exemptions (children up to 6, nature tourism, conservation
  contracts), reductions by category and fee kind with rounding up, exclusions; 50 % advance within 5 working
  days, refund on withdrawal at least 2 days before.
* Portaria 96/2014 [corpo] 3, 4, 7: RENTEV registration — 10-working-day notice of defects, 10 working days to
  correct (else lapse), 10 working days to inform of conclusion, effect on receipt, 5-year validity and 60-day notice.
* Portaria 102/2014 [corpo] 1, 3, 4, 5, 6, 7, 8: mandatory private security (≥ 3000 fixed venues without
  permanent seats, ≥ 1000 improvised venues), security system components (CCTV ≥ 15 000), plan 30 working days
  before, 24-hour and 6-hour communications, minimum number of stewards, entry into force.
* Portaria 74/2014 [decreto] 4, 7, 8, 9, 12: small quantities supplied directly (eggs, fishery products,
  pectinids, game), sampling-reduction request (30-day decision), raw milk exemption (150 l/day, 2 hours) and
  pooled sampling (< 80 l/day), retail-to-retail supply (10 % of annual sales, 800 kg/week for butchers and fishmongers).

## Triaged
None.

## Modelling choices and readings
* Working-day periods are counts of working days (`Nat`) supplied by the caller; the calendar of holidays is not
  modelled. Hours are `Nat` hour counts before the start of the show.
* Portaria 1085-A/2004 art. 14: «em causa relativa ao exercício do comércio» qualifies the individual trader only
  (legal persons and EIRL are always covered).
* Portaria 311-C/2005 art. 10 n.º 3: terms are in months, «três anos» = 36 months.
* Portaria 265/2012 art. 4: loads are total minutes in the school year; n.º 9 gives the number of weeks.
  Art. 5 n.º 3 «em regra» leaves unnamed exceptions: a `Bool` input.
* Portaria 122/2014 art. 4: «reduzidas … 40 %» = the fee is lowered by 40 %. «arredondamento … para a casa decimal
  imediatamente superior» = rounded up to the next 10 cents. Because the categories overlap and the text has no
  cumulation rule, the function returns the list of applicable reductions. Art. 3 n.º 1 b) «até aos seis anos» =
  age ≤ 6 in completed years.
* Portaria 96/2014 art. 7: the text does not say from when the 5 years run; the start is an input. «cinco anos»
  keeps month and day.
* Portaria 102/2014 art. 7 n.º 1 e): «por cada 1000 espetadores que excedam» read as complete thousands (floor);
  the ceiling reading is also defined and compared (`stewards_readings_differ`).
* Portaria 74/2014: quantities in grams and millilitres.

## Findings
* Portaria 122/2014 art. 4 n.º 1 d): the fees «são reduzidas nos seguintes termos e percentagens»,
  but d), «Atividades recreativas que configurem atividades de educação ambiental», carries no
  percentage, unlike a) to c) (`envEducation_reduction_unspecified`). The reduction can still be
  applied: the deliberação of art. 2 n.º 2, which sets «em concreto» the amounts of the fees, can
  fix its value.

## Notes (not findings)
* Portaria 122/2014 art. 4 n.º 1 a): a school seated in the area that has an ICNF agreement falls both under i)
  (40 %/80 % on rooms) and iii) (60 % on rooms), with no rule choosing (`school_with_agreement_two_rates`). Lex
  specialis (i), agreement-specific) is the likely resolution.
* Portaria 265/2012: priority contracts (art. 5 n.º 4) last at most 3 years in all, equal to the general minimum
  duration of n.º 3 (`priority_total_max_eq_general_min`). For Portuguese and Mathematics art. 4 n.º 6 b) makes
  a) redundant (`ptmat_floor_implies_general`).
* Portaria 311-C/2005 art. 10 n.º 3: the «prazo igual» renewal option is subsumed by the 3-year ceiling
  (`renewal_equal_term_ok`).
* Portaria 102/2014: an improvised venue with exactly 1000 spectators must use private security (art. 1 n.º 2 b))
  but the steward table starts above 1000 (art. 7 n.º 1 a)); it falls under n.º 3–4 (assessment, at least 2)
  (`improvised_1000_gap`). Art. 4 n.º 2 h) uses capacity («lotação») while art. 3 n.º 1 d) uses expected
  spectators for the same 15 000 threshold. At 15 000 rows d) and e) agree (30).
* Portaria 74/2014 art. 8 n.º 4 excludes «o disposto no número anterior» (the 30-day decision deadline) for
  establishments under corrective measures; it may have meant the reduction itself (n.º 1). Read literally only
  the deadline is lifted; modelled literally. The annex tables (quadros 1–3) are not part of this batch.
  Art. 4 n.º 1 c): 30 kg/day over 7 days exceeds the 150 kg/week cap, which therefore binds (`fish_weekly_binds`).

## Left out
* Portaria 311-C/2005 anexo art. 10 n.º 1 (procedures fixed by despacho).
* Portaria 265/2012 art. 4 n.os 1–4 and 8 (aims, domains and proposals of autonomy; publicity of the
  decisions on the curriculum), art. 5 n.os 1–2 (what the contract is; negotiation), art. 9 n.º 2
  (tasks of the committee).
* Portaria 96/2014 art. 3 n.º 1 (who checks the documents), art. 4 n.º 1 (duty to inform of the
  conclusion), art. 7 n.º 3 (form of the renewal).
* Portaria 102/2014 art. 1 n.º 1 (object), art. 3 n.os 3–4 (plan with the authorisation of the IGAC;
  speciality of the guards in other shows), art. 4 n.º 2 a)–g) (contents of the plan), art. 5 c)–e)
  (responsibility for the security of the venue, naming of the contact point, conditions of access),
  art. 6 b)–d) (supervision and compliance duties), art. 7 n.º 2 (the numbers are minimums).
* Portaria 74/2014 art. 4 n.os 2–3 (first-sale rules and registration document), art. 8 n.os 1–2
  (reduction by the tables of anexo I, on request), art. 9 n.º 3 (corrective measures), art. 12 n.º
  2 (Regulation 178/2002).
-/

namespace Law.Acts.Varios.P1953

open Law

/-- Add `k` years keeping month and day. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Portaria 1085-A/2004 art. 14 -/

/-- Kind of legal-aid applicant covered by art. 14. -/
inductive ApplicantKind
  | legalPerson
  | eirl
  | individualTrader
  deriving DecidableEq, Repr

/-- Source: Portaria 1085-A/2004 [decreto] art. 14 (vigor 1900-01-01). Art. 14 applies to legal persons, EIRL, and
individual traders in a cause about their trade. -/
def art14Applies (k : ApplicantKind) (tradeCause : Bool) : Bool :=
  match k with
  | .legalPerson | .eirl => true
  | .individualTrader => tradeCause

/-- Documents required under art. 14. -/
structure IncomeDocs where
  /-- a) last IRC/IRS return (or a tax-office certificate if none). -/
  lastReturnOrCertificate : Bool
  /-- b) months of VAT returns. -/
  vatMonths : Nat
  /-- c) number of closed financial years whose accounts are required. -/
  accountsYears : Nat
  /-- d) trial balance of the last quarter. -/
  trialBalance : Bool
  deriving Repr

/-- Source: Portaria 1085-A/2004 [decreto] art. 14 a) a d) (vigor 1900-01-01). Required income documents, given the
number of closed years since incorporation and whether the applicant is a company. -/
def requiredIncomeDocs (closedYearsSinceIncorporation : Nat) (isCompany : Bool) : IncomeDocs :=
  { lastReturnOrCertificate := true
    vatMonths := 12
    accountsYears := if closedYearsSinceIncorporation < 3 then closedYearsSinceIncorporation else 3
    trialBalance := isCompany }

theorem accounts_at_most_three (n : Nat) (c : Bool) : (requiredIncomeDocs n c).accountsYears ≤ 3 := by
  simp only [requiredIncomeDocs]; split <;> omega

/-! ## Portaria 311-C/2005 art. 10 -/

/-- Source: Portaria 311-C/2005 [anexo] art. 10 n.º 2 (vigor 2027-02-18). The application is complete: request to
the ANSR president with identity, grounds, period and plate (a), copy of the vehicle document and proofs (b),
submitted digitally (c). -/
def warningDeviceApplicationOk (identity grounds period plate vehicleDoc proofs digital : Bool) : Bool :=
  identity && grounds && period && plate && vehicleDoc && proofs && digital

/-- Source: Portaria 311-C/2005 [anexo] art. 10 n.º 3 (vigor 2027-02-18). Term of an authorisation, in months from
issue: at most three years. -/
def authorisationTermOk (months : Nat) : Bool := months ≤ 36

/-- Source: Portaria 311-C/2005 [anexo] art. 10 n.º 3 (vigor 2027-02-18). Renewal term, in months from renewal:
equal to the previous term, or a different one, never above three years. -/
def renewalTermOk (previousMonths renewalMonths : Nat) : Bool :=
  (renewalMonths == previousMonths || renewalMonths != previousMonths) && renewalMonths ≤ 36

theorem renewal_equal_term_ok (p : Nat) (h : authorisationTermOk p = true) : renewalTermOk p p = true := by
  simp [authorisationTermOk, renewalTermOk] at *; omega

theorem renewal_never_above_three_years (p r : Nat) (h : renewalTermOk p r = true) : r ≤ 36 := by
  simp [renewalTermOk] at h; omega

/-! ## Portaria 265/2012 art. 4, 5, 9, 11 -/

/-- A subject's curricular time in a school year. -/
structure SubjectLoad where
  /-- Total minutes allocated by the school. -/
  allocated : Nat
  /-- Minimum total minutes in the national curricular matrix. -/
  nationalMin : Nat
  /-- Portuguese or Mathematics. -/
  ptOrMat : Bool
  deriving Repr

/-- Source: Portaria 265/2012 [decreto] art. 4 n.º 6 a) a c) e n.º 9 (vigor 2014-02-25). A subject's allocation
respects the floors: ≥ 75 % of the national minimum; for Portuguese and Mathematics ≥ the national minimum;
≥ 45 minutes per week over the `weeks` of the school calendar. -/
def subjectLoadOk (s : SubjectLoad) (weeks : Nat) : Bool :=
  decide (4 * s.allocated ≥ 3 * s.nationalMin) &&
  (!s.ptOrMat || decide (s.allocated ≥ s.nationalMin)) &&
  decide (s.allocated ≥ 45 * weeks)

/-- Source: Portaria 265/2012 [decreto] art. 4 n.º 5 a 7 (vigor 2014-02-25). A flexible curriculum plan of a school
with an autonomy contract is valid: total weekly load at least the national total, every subject within the floors,
favourable opinion of the pedagogical council and approval of the general council. -/
def flexiblePlanOk (subjects : List SubjectLoad) (weeks totalAllocated nationalTotal : Nat)
    (pedagogicalOpinion generalCouncilApproval : Bool) : Bool :=
  decide (totalAllocated ≥ nationalTotal) && subjects.all (subjectLoadOk · weeks) &&
  pedagogicalOpinion && generalCouncilApproval

theorem ptmat_floor_implies_general (a m : Nat) (h : a ≥ m) : 4 * a ≥ 3 * m := by omega

/-- Source: Portaria 265/2012 [decreto] art. 5 n.º 3 e 4 (vigor 1900-01-01). Initial duration in school years:
1 year for priority schools; otherwise at least 3, save an exception admitted by «em regra». -/
def contractDurationOk (priority : Bool) (years : Nat) (otherException : Bool) : Bool :=
  if priority then years == 1 else (decide (3 ≤ years) || otherException)

/-- Source: Portaria 265/2012 [decreto] art. 5 n.º 4 (vigor 1900-01-01). A renewal of a priority contract: express
declaration of both parties, same 1-year period, at most two renewals (`priorRenewals` already made). -/
def priorityRenewalOk (bothDeclare : Bool) (priorRenewals years : Nat) : Bool :=
  bothDeclare && years == 1 && decide (priorRenewals < 2)

/-- Source: Portaria 265/2012 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Maximum total length of a priority
contract: 1 year plus two 1-year renewals. -/
def priorityTotalMax : Nat := 1 + 2 * 1

/-- Source: Portaria 265/2012 [decreto] art. 5 n.º 5 (vigor 1900-01-01). The contract is in force only after
ministerial homologation. -/
def contractInForce (homologated : Bool) : Bool := homologated

theorem priority_total_max_eq_general_min : priorityTotalMax = 3 := rfl

theorem priority_third_renewal_refused (b : Bool) : priorityRenewalOk b 2 1 = false := by
  simp [priorityRenewalOk]

/-- Source: Portaria 265/2012 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Committee size: school, DGAE, DGE, parents'
association, municipal education council, plus one per other contracting entity. -/
def committeeSize (otherEntities : Nat) : Nat := 5 + otherEntities

/-- Source: Portaria 265/2012 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Internal rules approved by a majority of
the committee's members (not of those present). -/
def committeeRulesApproved (otherEntities votesFor : Nat) : Bool :=
  decide (2 * votesFor > committeeSize otherEntities)

theorem committee_basic_majority_three : committeeRulesApproved 0 3 = true ∧ committeeRulesApproved 0 2 = false := by
  decide

/-- Source: Portaria 265/2012 [decreto] art. 11 n.º 1 e 2 (vigor 1900-01-01). Renewal: express agreement of both
parties, period of at least one school year, and positive evaluation of the project objectives (a), of the plans and
commitments when they exist (b), and of results and dropout (c). -/
def contractRenewalOk (agreement : Bool) (years : Nat) (evalA : Bool) (planCommitmentsExist evalB : Bool)
    (evalC : Bool) : Bool :=
  agreement && decide (1 ≤ years) && evalA && (!planCommitmentsExist || evalB) && evalC

/-! ## Portaria 122/2014 art. 3, 4, 5 -/

/-- Kind of SNAC fee (art. 2 n.º 1, and the Dorna daily fee of art. 4 n.º 1 c)). -/
inductive FeeKind
  | access          -- access to visiting structures
  | guidedVisit     -- guided visiting activities
  | rooms           -- auditoriums and rooms
  | dornaDaily      -- daily fee of the Dorna reception centre
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 122/2014 [corpo] art. 3 n.º 1 e 2 (vigor 1900-01-01). Exemption: nature-tourism operators doing
such activities (a), children up to six for access and visits (b), entities doing conservation under art. 35 DL
142/2008 contracts (c); in every case only with prior proof. -/
def feeExempt (natureTourism : Bool) (age : Option Nat) (fee : FeeKind) (conservationContract proofShown : Bool) :
    Bool :=
  proofShown &&
  (natureTourism ||
   (match age with
    | some a => decide (a ≤ 6) && (fee == .access || fee == .guidedVisit)
    | none => false) ||
   conservationContract)

/-- Result of one reduction category. -/
inductive Reduction
  | pct (p : Nat)
  | unspecified
  deriving DecidableEq, Repr

/-- Profile of the payer for the reductions of art. 4. -/
structure Payer where
  legalPerson : Bool
  seatedInArea : Bool
  icnfAgreement : Bool
  forProfit : Bool
  school : Bool
  publicService : Bool
  residentInArea : Bool
  student : Bool
  age : Nat
  largeFamily : Bool
  dornaProjectGroup : Bool
  envEducationActivity : Bool
  deriving Repr

/-- Source: Portaria 122/2014 [corpo] art. 4 n.º 1 (vigor 1900-01-01). All reduction categories that apply to a
payer for a fee kind (the text has no cumulation or priority rule). -/
def reductions (p : Payer) (f : FeeKind) : List Reduction :=
  let lp := p.legalPerson && p.seatedInArea
  let np := !p.legalPerson && !p.residentInArea
  (if lp && p.icnfAgreement && f == .rooms then [.pct (if p.forProfit then 40 else 80)] else []) ++
  (if lp && !p.icnfAgreement && (f == .access || f == .rooms) then [.pct 60] else []) ++
  (if lp && p.school && (f == .access || f == .guidedVisit || f == .rooms) then [.pct 60] else []) ++
  (if lp && p.publicService && !p.school && f == .rooms then [.pct 30] else []) ++
  (if np && p.student && f == .access then [.pct 50] else []) ++
  (if np && decide (65 ≤ p.age) && f == .access then [.pct 30] else []) ++
  (if np && p.largeFamily && f == .access then [.pct 50] else []) ++
  (if p.dornaProjectGroup && f == .dornaDaily then [.pct 20] else []) ++
  (if p.envEducationActivity then [.unspecified] else [])

/-- Source: Portaria 122/2014 [corpo] art. 4 n.º 2 e 3 (vigor 1900-01-01). Reductions are excluded for the Marim
monthly card and for CISGAP access by organised school groups up to 30 people, and need prior proof. -/
def reductionAllowed (marimMonthlyCard : Bool) (cisgapSchoolGroupSize : Option Nat) (proofShown : Bool) : Bool :=
  proofShown && !marimMonthlyCard &&
  (match cisgapSchoolGroupSize with
   | some n => !decide (n ≤ 30)
   | none => true)

/-- Source: Portaria 122/2014 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Fee in cents after a `p` % reduction,
rounded up to the next 10 cents. -/
def reducedFee (fee p : Nat) : Nat := (fee * (100 - p) + 999) / 1000 * 10

theorem reducedFee_ge_exact (fee p : Nat) : fee * (100 - p) ≤ reducedFee fee p * 100 := by
  simp only [reducedFee]; omega

theorem reducedFee_example : reducedFee 333 40 = 200 := by decide

/-- A school seated in the area, non-profit, with an ICNF agreement. -/
def schoolWithAgreement : Payer :=
  { legalPerson := true, seatedInArea := true, icnfAgreement := true, forProfit := false, school := true,
    publicService := false, residentInArea := true, student := false, age := 0, largeFamily := false,
    dornaProjectGroup := false, envEducationActivity := false }

theorem school_with_agreement_two_rates :
    reductions schoolWithAgreement .rooms = [.pct 80, .pct 60] := by decide

/-- Finding: n.º 1 d) gives a reduction with no percentage. The deliberação of art. 2 n.º 2 can fix
the value. -/
theorem envEducation_reduction_unspecified (p : Payer) (f : FeeKind) (h : p.envEducationActivity = true) :
    Reduction.unspecified ∈ reductions p f := by
  simp [reductions, h]

/-- Source: Portaria 122/2014 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Advance for rubrics b) to d): 50 % of the fee
(cents, rounded down), the remainder before the event. -/
def advance (fee : Nat) : Nat := fee * 50 / 100

/-- Source: Portaria 122/2014 [corpo] art. 5 n.º 1 e 2 (vigor 1900-01-01). Payment schedule respected: for rubrics
b) to d) the advance within 5 working days of the reservation and the rest before the start; otherwise the whole fee
before access. -/
def paymentOk (rubricBtoD : Bool) (workingDaysToAdvance : Nat) (advancePaid fullPaidBeforeStart : Bool) : Bool :=
  if rubricBtoD then advancePaid && decide (workingDaysToAdvance ≤ 5) && fullPaidBeforeStart
  else fullPaidBeforeStart

/-- Source: Portaria 122/2014 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Refund on withdrawal at least 2 days before the
event, on request, of the amounts paid in advance for rubrics b) to d), less reservation expenses. -/
def refund (rubricBtoD requested : Bool) (daysBefore paid expenses : Nat) : Nat :=
  if rubricBtoD && requested && decide (2 ≤ daysBefore) then paid - expenses else 0

theorem advance_plus_rest (fee : Nat) : advance fee + (fee - advance fee) = fee := by
  simp only [advance]; omega

theorem no_refund_day_before (b r : Bool) (p e : Nat) : refund b r 1 p e = 0 := by
  simp [refund]

/-! ## Portaria 96/2014 art. 3, 4, 7 -/

/-- Outcome of the RENTEV validation. -/
inductive RegistrationState
  | concluded
  | lapsed
  | pending
  deriving DecidableEq, Repr

/-- Source: Portaria 96/2014 [corpo] art. 3 n.º 2 (vigor 1900-01-01). The ACES/ULS must notify defects within 10
working days of the presentation. -/
def defectNoticeTimely (workingDaysFromPresentation : Nat) : Bool := workingDaysFromPresentation ≤ 10

/-- Source: Portaria 96/2014 [corpo] art. 3 n.º 3 e 4 (vigor 1900-01-01). After a defect notice, the grantor has 10
working days to correct (signed in person, or notarised and sent by registered mail with acknowledgement); if not,
the registration lapses. -/
def afterDefectNotice (corrected : Bool) (workingDaysToCorrect : Nat) (formOk : Bool) : RegistrationState :=
  if corrected && formOk && decide (workingDaysToCorrect ≤ 10) then .pending else .lapsed

/-- Source: Portaria 96/2014 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The conclusion notice must be sent within 10
working days of the corrections, or of the presentation when none were requested. -/
def conclusionNoticeTimely (workingDaysFromTrigger : Nat) : Bool := workingDaysFromTrigger ≤ 10

/-- Source: Portaria 96/2014 [corpo] art. 4 n.º 3 (vigor 1900-01-01). The registration has effect only from receipt
of the conclusion notice. -/
def registrationEffective (noticeReceipt : Option Date) (today : Date) : Bool :=
  match noticeReceipt with
  | some r => decide (r ≤ today)
  | none => false

/-- Source: Portaria 96/2014 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Registration valid for five years. -/
def registrationExpiry (start : Date) : Date := addYears start 5

/-- Source: Portaria 96/2014 [corpo] art. 7 n.º 2 (vigor 1900-01-01). The expiry notice is sent at least 60 days
before the expiry date. -/
def expiryNoticeTimely (start notice : Date) : Bool :=
  decide (notice.toDays + 60 ≤ (registrationExpiry start).toDays)

theorem late_correction_lapses (f : Bool) (n : Nat) (h : 10 < n) : afterDefectNotice true n f = .lapsed := by
  simp [afterDefectNotice]; omega

/-! ## Portaria 102/2014 art. 1, 3 to 8 -/

/-- Kind of venue. -/
inductive Venue
  | fixedArtisticNoPermanentSeats
  | improvised
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2014 [corpo] art. 1 n.º 2 (vigor 2021-01-17). Private security is mandatory: fixed artistic
venues without permanent seats with ≥ 3000 expected spectators; improvised venues with ≥ 1000. -/
def privateSecurityMandatory (v : Venue) (expected : Nat) : Bool :=
  match v with
  | .fixedArtisticNoPermanentSeats => decide (3000 ≤ expected)
  | .improvised => decide (1000 ≤ expected)
  | .other => false

/-- Components of the mandatory security system. -/
structure SecuritySystem where
  plan : Bool
  coordinator : Bool
  stewards : Bool
  cctv : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 102/2014 [corpo] art. 3 n.º 1 e 2 (vigor 2021-01-17). Required components: plan (a, not when
fixed seats of an authorised fixed venue are removed), coordinator (b), stewards (c), CCTV with ≥ 15 000 expected
spectators (d). -/
def requiredSystem (seatsRemoved : Bool) (expected : Nat) : SecuritySystem :=
  { plan := !seatsRemoved, coordinator := true, stewards := true, cctv := decide (15000 ≤ expected) }

/-- Source: Portaria 102/2014 [corpo] art. 4 n.º 1 e art. 5 a) (vigor 2021-01-17). The plan is submitted at least
30 working days before the event. -/
def planTimely (workingDaysBefore : Nat) : Bool := 30 ≤ workingDaysBefore

/-- Source: Portaria 102/2014 [corpo] art. 4 n.º 2 h) (vigor 2021-01-17). The plan defines an operations centre when
capacity is ≥ 15 000. -/
def operationsCentreRequired (capacity : Nat) : Bool := 15000 ≤ capacity

/-- Source: Portaria 102/2014 [corpo] art. 5 b) (vigor 1900-01-01). Tickets/estimate communicated to the security
force at least 24 hours before the start. -/
def ticketInfoTimely (hoursBefore : Nat) : Bool := 24 ≤ hoursBefore

/-- Source: Portaria 102/2014 [corpo] art. 6 a) e e) (vigor 2021-01-17). Card numbers of coordinator and stewards
communicated at least 6 hours before; any change before they start work. -/
def staffDesignationTimely (hoursBefore : Nat) (changed changeNotifiedBeforeStart : Bool) : Bool :=
  decide (6 ≤ hoursBefore) && (!changed || changeNotifiedBeforeStart)

/-- Source: Portaria 102/2014 [corpo] art. 7 n.º 1 (vigor 2021-01-17). Row values of the steward table (floor
reading of e)); meaningful above 1000 spectators. -/
def stewardsRow (n : Nat) : Nat :=
  if 15000 ≤ n then 30 + 2 * ((n - 15000) / 1000)
  else if 10000 < n then 30
  else if 5000 < n then 20
  else if 3000 < n then 12
  else 6

/-- Source: Portaria 102/2014 [corpo] art. 7 n.º 1 (vigor 2021-01-17). Minimum stewards from the table; `none` at
or below 1000 spectators, which the table does not cover. -/
def stewardsTable (n : Nat) : Option Nat :=
  if 1000 < n then some (stewardsRow n) else none

/-- Source: Portaria 102/2014 [corpo] art. 7 n.º 1 e) (vigor 2021-01-17). Ceiling reading of e): every started
thousand above 15 000 counts. -/
def stewardsTableCeil (n : Nat) : Option Nat :=
  if 15000 ≤ n then some (30 + 2 * ((n - 15000 + 999) / 1000)) else stewardsTable n

/-- Source: Portaria 102/2014 [corpo] art. 7 n.º 1, 3 e 4 (vigor 2021-01-17). Minimum stewards: the table; outside
it, if the assessment with the security force finds them needed, at least 2; otherwise none. -/
def minStewards (n : Nat) (assessedNeeded : Bool) : Nat :=
  match stewardsTable n with
  | some k => k
  | none => if assessedNeeded then 2 else 0

theorem stewards_readings_differ : stewardsTable 15500 = some 30 ∧ stewardsTableCeil 15500 = some 32 := by decide

theorem stewards_rows_agree_at_15000 : stewardsTable 15000 = some 30 := by decide

theorem stewards_monotone (n m : Nat) (h : n ≤ m) : stewardsRow n ≤ stewardsRow m := by
  simp only [stewardsRow]
  repeat' split
  all_goals omega

theorem improvised_1000_gap :
    privateSecurityMandatory .improvised 1000 = true ∧ stewardsTable 1000 = none ∧ minStewards 1000 true = 2 := by
  decide

/-- Publication date of Portaria 102/2014 (DR n.º 93/2014, 2014-05-15, header shown by the DB). -/
def p102_2014_publication : Date := ⟨2014, 5, 15⟩

/-- Source: Portaria 102/2014 [corpo] art. 8 (vigor 1900-01-01). Entry into force 15 days after publication. -/
def p102_2014_inForce : Date := Date.addDays p102_2014_publication 15

theorem p102_2014_inForce_date : p102_2014_inForce = ⟨2014, 5, 30⟩ := by decide +kernel

/-! ## Portaria 74/2014 art. 4, 7, 8, 9, 12 -/

/-- Kind of primary product (art. 4). -/
inductive PrimaryProduct
  | eggs
  | fishery
  | pectinids
  | liveBivalves
  deriving DecidableEq, Repr

/-- Source: Portaria 74/2014 [decreto] art. 4 n.º 1 e 4 (vigor 2026-08-13). Direct supply is a small quantity: eggs
≤ 350/week (units); fishery products ≤ 30 kg/day and ≤ 150 kg/week (grams); pectinids ≤ 100 kg/week (grams) from
unclassified ocean areas or zone A; live bivalves never. -/
def smallQuantity (p : PrimaryProduct) (perDay perWeek : Nat) (zoneOk : Bool) : Bool :=
  match p with
  | .eggs => decide (perWeek ≤ 350)
  | .fishery => decide (perDay ≤ 30000) && decide (perWeek ≤ 150000)
  | .pectinids => decide (perWeek ≤ 100000) && zoneOk
  | .liveBivalves => false

theorem fish_weekly_binds : smallQuantity .fishery 30000 (7 * 30000) true = false := by decide

/-- Game species (art. 7). -/
inductive Game
  | rabbit
  | hare
  | partridge
  | pheasant
  | woodpigeon
  | mallard
  deriving DecidableEq, Repr

/-- Source: Portaria 74/2014 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Daily maximum a hunter may supply directly;
partridge and pheasant from training grounds up to 30; wood pigeon and mallard per the hunting calendar (input). -/
def gameDailyMax (g : Game) (fromTrainingGround : Bool) (calendarLimit : Nat) : Nat :=
  match g with
  | .rabbit => 2
  | .hare => 1
  | .partridge | .pheasant => if fromTrainingGround then 30 else 3
  | .woodpigeon | .mallard => calendarLimit

/-- Source: Portaria 74/2014 [decreto] art. 7 n.º 1 a 4 (vigor 1900-01-01). Direct game supply is lawful: within the
daily maximum, only evisceration, within 24 hours of the hunt, with the DGAV accompanying document. -/
def gameSupplyOk (g : Game) (fromTrainingGround : Bool) (calendarLimit count : Nat) (onlyEvisceration : Bool)
    (hoursAfterHunt : Nat) (document : Bool) : Bool :=
  decide (count ≤ gameDailyMax g fromTrainingGround calendarLimit) && onlyEvisceration &&
  decide (hoursAfterHunt ≤ 24) && document

/-- Source: Portaria 74/2014 [decreto] art. 8 n.º 3 e 4 (vigor 1900-01-01). Last day for the DGAV decision on a
sample-reduction request (30 days); `none` when the establishment is under pending corrective measures (n.º 4,
read literally: the deadline does not apply). -/
def reductionDecisionDeadline (request : Date) (pendingCorrection : Bool) : Option Date :=
  if pendingCorrection then none else some (Date.addDays request 30)

/-- Source: Portaria 74/2014 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Exemption from the plate count at 30 °C for
traditional products from non-cow raw milk: ≤ 150 l/day (ml), same safety system, processed within 2 hours of
milking or the next day with refrigeration. -/
def rawMilkExempt (mlPerDay : Nat) (sameSystem : Bool) (minutesAfterMilking : Nat) (nextDay refrigeration : Bool) :
    Bool :=
  decide (mlPerDay ≤ 150000) && sameSystem &&
  (decide (minutesAfterMilking ≤ 120) || (nextDay && refrigeration))

/-- Source: Portaria 74/2014 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Pooled tank sampling allowed when every
producer makes less than 80 l/day (ml) and the group is defined and kept as a unit. -/
def pooledSamplingAllowed (producersMlPerDay : List Nat) (groupDefined : Bool) : Bool :=
  producersMlPerDay.all (· < 80000) && groupDefined

/-- Source: Portaria 74/2014 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Retail-to-retail/restaurant supply is
lawful: same or neighbouring municipality, ≤ 10 % of annual sales, ≤ 800 kg/week (grams) for butchers and
fishmongers, and unless to catering, no prior preparation and the health/identification mark kept. -/
def retailSupplyOk (localArea : Bool) (suppliedYear soldYear : Nat) (butcherOrFish : Bool) (weekGrams : Nat)
    (toCatering noPreparation markKept : Bool) : Bool :=
  localArea && decide (10 * suppliedYear ≤ soldYear) &&
  (!butcherOrFish || decide (weekGrams ≤ 800000)) &&
  (toCatering || (noPreparation && markKept))

end Law.Acts.Varios.P1953
