import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 167/2017 (Regulamento de atribuição de habitações sociais dos SSGNR), anexo arts. 7–13, 17

## Articles formalized
* 7 (formalização da inscrição): form plus the documents of n.º 3 a)–i); i) only when a member has incapacity
  ≥ 60 %; d) and g) certificates "com menos de três meses"; dispensation of documents already valid in the
  individual file (n.º 5); exclusion when missing (n.º 4); choice of dwellings (n.º 2).
* 8 (confirmação e presunções): duty to report changes within 10 working days (n.º 3); automatic exclusion for
  false declarations (n.º 4).
* 9 (avaliação): descending order of the anexo II score, sequential tie-break a)–e) (`ranksBefore`).
* 10 (listas): hearing period of 10 working days from posting, decision within 15 working days after it
  (`decision_is_25_working_days`), substitution by the next candidate (n.º 4), loss of validity (n.º 6).
* 11 (contrato): 2 years plus automatic one-year renewals, at most 5 years in total; access conditions at signing.
* 12 (renda): rounding up to the whole euro (n.º 3), annual update by a coefficient (n.º 4), 30-day reporting
  duty with effect on the 1st of the following month (n.º 5), due day 21 or the previous working day (n.º 6),
  payment methods (n.ºs 7–8), first rent at signing (n.º 9), late interest at the legal rate (n.º 10).
* 13 (transmissão por morte): eligibility (n.ºs 1–2), 30-working-day request (n.º 3), provisional rent within
  60 days, due from the month after the death (n.º 4), IRS note within 30 days (n.º 5), settlement and its due
  date (n.ºs 6–7).
* 17 (resolução): grounds a)–j) of n.º 1, content and form of the notification (n.º 3), vacating exigible 90 days
  after receipt (n.º 4).

## Modelling choices and readings
* Values from other acts or annexes are inputs: the anexo II score, the art. 21 Lei 81/2014 rent formula value,
  the update coefficient, the legal interest rate, the art. 6 conditions and the art. 15 b) rules.
* "dias úteis" use `Law.Prazos.addC (Cal.biz C)` (Mon–Fri, not a holiday of calendar `C`); plain "dias" are
  counted continuously from the day after the trigger (day numbers are `Date.toDays`); the transfer of an end
  falling on a closed day is not modelled. Months use `Law.Prazos.addMonths` (CC 279 c)).
* 7 n.º 2 "dentro da mesma localidade" is read as: all dwellings chosen by one candidate lie in one locality.
* 9 n.º 3 b)–d) give counts without saying in which direction they favour; read as "more ranks first";
  e) as "single-parent ranks first". `tiebreak_total`: two candidates with different profiles are always
  ordered, so a tie survives only between identical profiles, for which the Regulamento gives no final criterion
  (a gap in practice only, noted not claimed).
* 12 n.º 4: the coefficient is a factor in milli-percent (100000 = 1); the updated rent is kept exact
  (units of 10⁻⁵ cent), since the article gives no rounding for updates. 12 n.º 5: "dia 1 do mês seguinte" is read
  as the month following the communication.
* 12 n.º 10: interest accrues from the day after the due day; the amount is kept as the exact numerator
  `rent × rate × days` (divide by 365 · 100000 for cents), the legal rate being an input.
* 13 n.º 6 says the balance is due "consoante o valor definitivo seja superior ou inferior ao acerto" — a drafting
  slip for "às rendas provisórias"; read as the sign of Σ(definitive − provisional) (`settlement`).
  n.º 4 makes the provisional rent due from the month after the death, while n.º 6 settles "desde a morte";
  the months are an input list, so either span can be given.
* 17 n.º 1 h) joins "não efetuar as comunicações" and "não prestar as informações solicitadas" with "e";
  `groundH` carries the conjunctive (literal) and disjunctive readings; `groundH_readings_differ`.
  Noted, not claimed: the disjunctive reading is the natural one and the literal one narrows only this ground.
* 17 n.º 1 c) (5-year cap) matches art. 11 n.º 2: `art11_within_art17_cap`. 17 e) (arrears > 30 days) always
  follows the start of interest under 12 n.º 10: `resolution_arrears_implies_interest`.

## Findings
None.

## Left out
Organisational parts: confirmation of data with other entities (8 n.º 1), requests for originals and
clarifications (7 n.º 6, 8 n.º 2), publication and homologation of lists and the competent organs (10 n.ºs 1, 3, 5;
17 n.º 2), the content of the contract by reference to art. 18 Lei 81/2014 (11 n.º 1) and addenda (11 n.º 4).
-/

namespace Law.Acts.Portaria_167_2017.P007

open Law Law.Prazos

/-! ## Article 7 -/

/-- Source: Portaria 167/2017 [anexo] art. 7 n.º 3 (vigor 1900-01-01). The documents a)–i) to accompany the form. -/
inductive Doc
  | idCopy | payslips | irsReturn | taxStatus | addressHistory | noImpediment | propertyList
  | householdDecl | disabilityCert
  deriving DecidableEq, Repr

def allDocs : List Doc :=
  [.idCopy, .payslips, .irsReturn, .taxStatus, .addressHistory, .noImpediment, .propertyList,
   .householdDecl, .disabilityCert]

/-- Source: Portaria 167/2017 [anexo] art. 7 n.º 3 i) (vigor 1900-01-01). The medical certificate is required only
when some household member has a general incapacity of 60 % or more. -/
def docRequired (incapacities : List Nat) : Doc → Bool
  | .disabilityCert => incapacities.any (fun p => decide (60 ≤ p))
  | _ => true

/-- Source: Portaria 167/2017 [anexo] art. 7 n.º 3 d), g) (vigor 1900-01-01). A certificate issued "há menos de
três meses" before the submission date. -/
def underThreeMonths (issued submitted : Date) : Bool := decide (submitted < addMonths issued 3)

structure Application where
  formDelivered : Bool
  delivered : Doc → Bool
  /-- n.º 5: already in the individual file and still valid. -/
  inFileValid : Doc → Bool
  /-- n.º 3 d): online access to the tax situation granted. -/
  taxOnlineAccess : Bool
  taxCertIssued : Option Date
  propertyCertIssued : Option Date
  submitted : Date
  incapacities : List Nat

def recentCert (a : Application) : Option Date → Bool
  | some d => underThreeMonths d a.submitted
  | none => false

/-- Source: Portaria 167/2017 [anexo] art. 7 n.º 3 d), g), n.º 5 (vigor 1900-01-01). A document is satisfied when
delivered (for d) as online access or a recent certificate, for g) a recent certificate) or already valid in the
individual file. -/
def docOk (a : Application) : Doc → Bool
  | .taxStatus => (a.delivered .taxStatus && (a.taxOnlineAccess || recentCert a a.taxCertIssued))
      || a.inFileValid .taxStatus
  | .propertyList => (a.delivered .propertyList && recentCert a a.propertyCertIssued)
      || a.inFileValid .propertyList
  | d => a.delivered d || a.inFileValid d

/-- Source: Portaria 167/2017 [anexo] art. 7 n.ºs 1, 3, 4, 5 (vigor 1900-01-01). The inscription is admissible iff
the form is delivered and every required document is satisfied; otherwise the candidate is excluded (n.º 4). -/
def admissibleDocs (a : Application) : Bool :=
  a.formDelivered && allDocs.all (fun d => !docRequired a.incapacities d || docOk a d)

structure Dwelling where
  typology : Nat
  locality : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 167/2017 [anexo] art. 7 n.º 2 (vigor 1900-01-01). A candidate may apply to any set of dwellings
of the same concurso, all of a typology adequate to the household and all in one locality. -/
def allowedChoice (adequate : Nat → Bool) : List Dwelling → Bool
  | [] => true
  | d :: ds => adequate d.typology && ds.all (fun e => adequate e.typology && e.locality == d.locality)

/-- n.º 5: a document already valid in the file never needs to be delivered. -/
theorem inFile_dispenses (a : Application) (d : Doc) (h : a.inFileValid d = true) : docOk a d = true := by
  cases d <;> simp [docOk, h]

/-! ## Article 8 -/

/-- Source: Portaria 167/2017 [anexo] art. 8 n.º 3 (vigor 1900-01-01). Last day to report a supervening change of
residence, household, income or place of service: 10 working days after the change. -/
def changeReportDeadline (C : Cal) (change : Nat) : Nat := addC C.biz change 10

def changeReportedInTime (C : Cal) (change reported : Nat) : Bool :=
  decide (reported ≤ changeReportDeadline C change)

/-- Source: Portaria 167/2017 [anexo] art. 8 n.º 4 and art. 9 n.º 1 (vigor 1900-01-01). Only applications meeting
every admissibility condition (art. 7 and the art. 6 conditions, an input) and without false declarations
(automatic exclusion) are scored. -/
def evaluated (a : Application) (otherConditions falseDeclarations : Bool) : Bool :=
  admissibleDocs a && otherConditions && !falseDeclarations

theorem false_declaration_excludes (a : Application) (o : Bool) : evaluated a o true = false := by
  simp [evaluated]

/-! ## Article 9 -/

structure Candidate where
  /-- Score from the anexo II matrix (input). -/
  score : Nat
  incomePerCapita : Cents
  disabled : Nat
  minors : Nat
  seniors65 : Nat
  singleParent : Bool
  deriving DecidableEq, Repr

/-- Source: Portaria 167/2017 [anexo] art. 9 n.ºs 2–3 (vigor 1900-01-01). `a` ranks before `b`: higher score; on a
tie, lower per-capita income, then more disabled members, more minors, more members aged 65 or over, then
single-parent household. -/
def ranksBefore (a b : Candidate) : Bool :=
  if a.score ≠ b.score then decide (a.score > b.score)
  else if a.incomePerCapita ≠ b.incomePerCapita then decide (a.incomePerCapita < b.incomePerCapita)
  else if a.disabled ≠ b.disabled then decide (a.disabled > b.disabled)
  else if a.minors ≠ b.minors then decide (a.minors > b.minors)
  else if a.seniors65 ≠ b.seniors65 then decide (a.seniors65 > b.seniors65)
  else a.singleParent && !b.singleParent

theorem ranksBefore_asymm (a b : Candidate) (h : ranksBefore a b = true) : ranksBefore b a = false := by
  unfold ranksBefore at *
  unfold Cents at *
  split at h <;> split <;> (try simp_all <;> omega) <;> split at h <;> split <;> (try simp_all <;> omega) <;>
  split at h <;> split <;> (try simp_all <;> omega) <;> split at h <;> split <;> (try simp_all <;> omega) <;>
  split at h <;> split <;> (try simp_all <;> omega) <;>
  (cases ha : a.singleParent <;> cases hb : b.singleParent <;> simp_all)

/-- Different profiles are always ordered one way or the other: the tie-break leaves a tie only between
identical profiles. -/
theorem tiebreak_total (a b : Candidate) (h : a ≠ b) : ranksBefore a b = true ∨ ranksBefore b a = true := by
  rcases a with ⟨s, i, d, m, o, p⟩
  rcases b with ⟨s', i', d', m', o', p'⟩
  unfold ranksBefore
  unfold Cents at *
  simp only [ne_eq, Candidate.mk.injEq] at *
  by_cases h1 : s = s'
  · subst h1
    by_cases h2 : i = i'
    · subst h2
      by_cases h3 : d = d'
      · subst h3
        by_cases h4 : m = m'
        · subst h4
          by_cases h5 : o = o'
          · subst h5; cases p <;> cases p' <;> simp_all
          · simp [h5, Ne.symm h5]; omega
        · simp [h4, Ne.symm h4]; omega
      · simp [h3, Ne.symm h3]; omega
    · simp [h2, Ne.symm h2]; omega
  · simp [h1, Ne.symm h1]; omega

/-! ## Article 10 -/

/-- Source: Portaria 167/2017 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Last day of the written hearing: 10 working
days from the posting of the provisional list on the Portal do Beneficiário. -/
def hearingEnd (C : Cal) (posted : Nat) : Nat := addC C.biz posted 10

/-- Source: Portaria 167/2017 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Deadline for the decision on the complaints:
15 working days after the end of the hearing period. -/
def complaintsDecisionDeadline (C : Cal) (posted : Nat) : Nat := addC C.biz (hearingEnd C posted) 15

theorem decision_is_25_working_days (C : Cal) (posted : Nat) :
    complaintsDecisionDeadline C posted = addC C.biz posted 25 := by
  unfold complaintsDecisionDeadline hearingEnd
  rw [← addC_add]

/-- Source: Portaria 167/2017 [anexo] art. 10 n.º 4 (vigor 1900-01-01). The dwelling goes to the first candidate of
the list who has not been excluded and has not withdrawn. -/
def allocate {α : Type} (ranked : List α) (out : α → Bool) : Option α := ranked.find? (fun c => !out c)

theorem allocate_skips {α : Type} (c : α) (rest : List α) (out : α → Bool) (h : out c = true) :
    allocate (c :: rest) out = allocate rest out := by
  simp [allocate, List.find?, h]

/-- Source: Portaria 167/2017 [anexo] art. 10 n.º 6 (vigor 1900-01-01). The definitive list is valid until a new
concurso is opened. -/
def listValid (newConcursoOpened : Bool) : Bool := !newConcursoOpened

/-! ## Article 11 -/

/-- Source: Portaria 167/2017 [anexo] art. 11 n.º 2 (vigor 2024-01-24). Initial term (2 years), renewal period
(1 year), maximum total (5 years). -/
def initialYears : Nat := 2
def renewalYears : Nat := 1
def maxTotalYears : Nat := 5

/-- Source: Portaria 167/2017 [anexo] art. 11 n.º 2 (vigor 2024-01-24). After `k` renewals, a further automatic
renewal takes place only if the total stays within 5 years. -/
def renewalAllowed (k : Nat) : Bool := decide (initialYears + (k + 1) * renewalYears ≤ maxTotalYears)

/-- Source: Portaria 167/2017 [anexo] art. 11 n.º 2 (vigor 2024-01-24). End of the term after `k` renewals, counted
from signing. -/
def termEnd (signed : Date) (k : Nat) : Date := addMonths signed (12 * (initialYears + k * renewalYears))

/-- Source: Portaria 167/2017 [anexo] art. 11 n.º 3 (vigor 2024-01-24). The contract may be signed only if the
candidate meets every access condition at that date. -/
def maySign (meetsAccessConditionsAtSigning : Bool) : Bool := meetsAccessConditionsAtSigning

theorem renewal_iff (k : Nat) : renewalAllowed k = true ↔ k < 3 := by
  simp [renewalAllowed, initialYears, renewalYears, maxTotalYears]; omega

/-! ## Article 12 -/

/-- Source: Portaria 167/2017 [anexo] art. 12 n.ºs 2–3 (vigor 1900-01-01). The rent given by the art. 21 Lei
81/2014 formula (input) is rounded up to the next whole euro when not a whole euro amount. -/
def ceilEuro (c : Cents) : Cents := -((-c) / 100) * 100

theorem ceilEuro_bounds (c : Cents) : c ≤ ceilEuro c ∧ ceilEuro c < c + 100 ∧ ceilEuro c % 100 = 0 := by
  unfold ceilEuro Cents at *; omega

theorem ceilEuro_whole (c : Cents) (h : c % 100 = 0) : ceilEuro c = c := by
  unfold ceilEuro Cents at *; omega

/-- Source: Portaria 167/2017 [anexo] art. 12 n.º 4 (vigor 1900-01-01). Annual update by the renda condicionada
coefficient (factor in milli-percent, 100000 = 1); exact, in units of 10⁻⁵ cent. -/
def updatedRent (rent : Cents) (coefficient : Rate) : Int := scaled rent coefficient

/-- First day of the month following `t`. -/
def firstOfNextMonth (t : Date) : Date := addMonths ⟨t.y, t.m, 1⟩ 1

/-- Source: Portaria 167/2017 [anexo] art. 12 n.º 5 (vigor 1900-01-01). The tenant must report a change of
household or income within 30 days; the revised rent applies from the 1st of the month following the
communication. -/
def rentChangeReportDeadline (change : Nat) : Nat := change + 30
def revisedRentEffective (communicated : Date) : Date := firstOfNextMonth communicated

/-- The last day on or before `d` satisfying `c` (search of at most `f` days back). -/
def lastOnOrBefore (c : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d
  | f + 1, d => if c d then d else lastOnOrBefore c f (d - 1)

/-- Source: Portaria 167/2017 [anexo] art. 12 n.º 6 (vigor 1900-01-01). Payment by salary deduction until day 21 of
the month, or the previous working day when the 21st is not a working day. -/
def rentDueDay (C : Cal) (y m : Nat) : Nat := lastOnOrBefore C.biz W (Date.toDays ⟨y, m, 21⟩)

theorem rentDueDay_le (C : Cal) (y m : Nat) : rentDueDay C y m ≤ Date.toDays ⟨y, m, 21⟩ := by
  unfold rentDueDay
  generalize Date.toDays ⟨y, m, 21⟩ = d
  generalize W = f
  induction f generalizing d with
  | zero => simp [lastOnOrBefore]
  | succ f ih =>
    simp only [lastOnOrBefore]
    split
    · omega
    · have := ih (d - 1); omega

/-- Source: Portaria 167/2017 [anexo] art. 12 n.ºs 6–8 (vigor 1900-01-01). Payment methods: salary deduction; direct
debit (to be authorized) when deduction is impossible; another method only on request authorized by the SSGNR. -/
inductive Method | payroll | debit | other
  deriving DecidableEq, Repr

def methodAllowed (deductionPossible otherAuthorized : Bool) : Method → Bool
  | .payroll => deductionPossible
  | .debit => !deductionPossible
  | .other => otherAuthorized

/-- Source: Portaria 167/2017 [anexo] art. 12 n.º 9 (vigor 1900-01-01). The first rent is paid on signing. -/
def firstRentDue (signing : Date) : Date := signing

/-- Source: Portaria 167/2017 [anexo] art. 12 n.º 10 (vigor 1900-01-01). After the n.º 6 due day, late interest at
the legal rate (input) accrues; exact numerator `rent × rate × days late` (divide by 365 · 100000 for cents). -/
def daysLate (due paid : Nat) : Nat := paid - due
def interestApplies (due paid : Nat) : Bool := decide (due < paid)
def lateInterestNum (rent : Cents) (legalRate : Rate) (due paid : Nat) : Int :=
  scaled rent legalRate * (daysLate due paid : Int)

/-! ## Article 13 -/

/-- Source: Portaria 167/2017 [anexo] art. 13 n.ºs 1–2 (vigor 2024-01-24). On the tenant's death the right passes
only to a beneficiário titular of the SSGNR who has no house of his own or rented. -/
def transferEligible (isTitular ownsOrRentsHouse : Bool) : Bool := isTitular && !ownsOrRentsHouse

/-- Source: Portaria 167/2017 [anexo] art. 13 n.º 3 (vigor 2024-01-24). Written request (and rent revision) within
30 working days of the death. -/
def transferRequestDeadline (C : Cal) (death : Nat) : Nat := addC C.biz death 30

/-- Source: Portaria 167/2017 [anexo] art. 13 n.º 4 (vigor 2024-01-24). The SSGNR fix the provisional rent within
60 days of the request; it is due from the month after the death. -/
def provisionalRentDeadline (request : Nat) : Nat := request + 60
def provisionalRentFrom (death : Date) : Date := firstOfNextMonth death

/-- Source: Portaria 167/2017 [anexo] art. 13 n.º 5 (vigor 2024-01-24). The IRS assessment note is due within 30
days of its availability from the Autoridade Tributária. -/
def irsNoteDeadline (available : Nat) : Nat := available + 30

/-- Source: Portaria 167/2017 [anexo] art. 13 n.º 6 (vigor 2024-01-24). Balance over the months since the death:
Σ (definitive − provisional paid); positive is owed to the SSGNR, negative is refunded to the tenant. -/
def settlement (definitive : Cents) (provisionalPaid : List Cents) : Int :=
  (provisionalPaid.map (fun p => definitive - p)).foldr (· + ·) 0

/-- Source: Portaria 167/2017 [anexo] art. 13 n.º 7 (vigor 2024-01-24). The balance is due by the end of the month
following the start of the definitive rent. -/
def settlementDue (definitiveStart : Date) : Date :=
  let n := addMonths ⟨definitiveStart.y, definitiveStart.m, 1⟩ 1
  ⟨n.y, n.m, Date.daysInMonth n.y n.m⟩

/-- With a constant provisional rent the balance is the monthly difference times the number of months. -/
theorem settlement_const (d p : Cents) (k : Nat) :
    settlement d (List.replicate k p) = (k : Int) * (d - p) := by
  unfold Cents at *
  induction k with
  | zero => simp [settlement]
  | succ k ih =>
    simp only [settlement, List.replicate_succ, List.map_cons, List.foldr_cons] at *
    rw [ih]; push_cast; simp only [Int.add_mul, Int.one_mul]; omega

/-! ## Article 17 -/

/-- Source: Portaria 167/2017 [anexo] art. 17 n.º 1 c) (vigor 2024-01-24). The contract term may not exceed five
years in total. -/
def maxYears17 : Nat := 5

structure TenancyFacts where
  /-- a) n.ºs 1–2 of art. 6 not met. -/
  art6Fails : Bool
  /-- b) majority or emancipation of the titular beneficiary (art. 37 n.º 3 b) of the SSGNR statute). -/
  majorityOrEmancipation : Bool
  /-- c) end of the contract term. -/
  termReached : Bool
  /-- d) repeated and serious breach of the art. 15 b) rules. -/
  repeatedGraveBreach : Bool
  /-- e) days of arrears in paying rent. -/
  arrearsDays : Nat
  /-- f) opposition to urgent or conservation works. -/
  opposedWorks : Bool
  /-- g) start of the non-use of the dwelling by the tenant. -/
  nonUseSince : Option Date
  /-- h) communications required by the Regulamento not made. -/
  communicationsMissing : Bool
  /-- h) days since notification of an information request still unanswered. -/
  infoRequestPendingDays : Option Nat
  /-- i) works not permitted by the Regulamento. -/
  forbiddenWorks : Bool
  /-- j) stay of a non-member of the household since, and whether authorized by the SSGNR. -/
  outsiderSince : Option Date
  outsiderAuthorized : Bool
  today : Date

/-- Source: Portaria 167/2017 [anexo] art. 17 n.º 1 h) (vigor 2024-01-24). Not making the communications "e" not
giving requested information within 30 days of notification: `conjunctive` is the literal reading. -/
def groundH (conjunctive : Bool) (f : TenancyFacts) : Bool :=
  let info := match f.infoRequestPendingDays with
    | some k => decide (30 < k)
    | none => false
  if conjunctive then f.communicationsMissing && info else f.communicationsMissing || info

/-- Source: Portaria 167/2017 [anexo] art. 17 n.º 1 a)–j) (vigor 2024-01-24). Some ground for resolving the
contract exists: e) arrears over 30 days, g) non-use over six months, j) unauthorized outsider over one month. -/
def resolutionGround (conjunctiveH : Bool) (f : TenancyFacts) : Bool :=
  f.art6Fails || f.majorityOrEmancipation || f.termReached || f.repeatedGraveBreach
  || decide (30 < f.arrearsDays) || f.opposedWorks
  || (match f.nonUseSince with | some s => decide (addMonths s 6 < f.today) | none => false)
  || groundH conjunctiveH f || f.forbiddenWorks
  || (match f.outsiderSince with
      | some s => decide (addMonths s 1 < f.today) && !f.outsiderAuthorized
      | none => false)

/-- Source: Portaria 167/2017 [anexo] art. 17 n.º 3 (vigor 2024-01-24). The notification is by registered letter with
acknowledgment of receipt or in person, and mentions at least the duty to vacate, the period and the consequences. -/
def notificationValid (registeredOrInPerson mentionsDuty mentionsPeriod mentionsConsequences : Bool) : Bool :=
  registeredOrInPerson && mentionsDuty && mentionsPeriod && mentionsConsequences

/-- Source: Portaria 167/2017 [anexo] art. 17 n.º 4 (vigor 2024-01-24). Vacating becomes exigible 90 days after
receipt of the notification. -/
def vacatingExigible (received now : Nat) : Bool := decide (received + 90 ≤ now)

/-- 17 h): the literal ("e") and disjunctive readings differ exactly when only one failure occurs. -/
theorem groundH_readings_differ :
    ∃ f : TenancyFacts, groundH true f = false ∧ groundH false f = true :=
  ⟨⟨false, false, false, false, 0, false, none, true, none, false, none, false, ⟨2025, 1, 1⟩⟩, rfl, rfl⟩

theorem groundH_conj_le_disj (f : TenancyFacts) (h : groundH true f = true) : groundH false f = true := by
  unfold groundH at *; simp only [if_true, Bool.and_eq_true] at h; simp [h.1]

/-- Art. 11 n.º 2 never produces a contract longer than the 17 n.º 1 c) cap. -/
theorem art11_within_art17_cap (k : Nat) (hk : k = 0 ∨ renewalAllowed (k - 1) = true) :
    initialYears + k * renewalYears ≤ maxYears17 := by
  rcases hk with h | h
  · subst h; decide
  · rw [renewal_iff] at h; simp [initialYears, renewalYears, maxYears17]; omega

/-- 17 e) (arrears over 30 days) is reached only after late interest of 12 n.º 10 has started. -/
theorem resolution_arrears_implies_interest (due paid : Nat) (h : 30 < daysLate due paid) :
    interestApplies due paid = true := by
  simp [daysLate, interestApplies] at *; omega

end Law.Acts.Portaria_167_2017.P007
