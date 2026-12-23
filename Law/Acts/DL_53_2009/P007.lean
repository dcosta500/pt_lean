import Law.Common
import Law.Prazos.Counting

/-!
# Regime do serviço de amador (DL 53/2009): CAN, categories, stations, licences, call signs, fees, coimas

## Articles formalized
DL 53/2009 [corpo] arts. 3 (access, CAN routes, 10-day decision, minors), 5 (categories and exam ladder, 2-year
bar), 6 (CAN validity, renewal, suspension, caducidade, 40-day return), 8 (station use, under-16 supervision),
10 (common-use station licences: 20-day decision, 10-year validity, caducidade, return), 12 (who bears the user
obligations, association exemption, antenna presumption), 13 (annual filing dates), 14 (special authorisations,
10 working days lead time), 16 (call signs, ICOA renewal and prorated fee, Azores prefixes), 19 (fees and the
age/disability reduction), 21 (offences, classes and coima frames), 22 (accessory sanctions), 24 (inimputability
under 16, 60/40 split), 28 (entry into force).

## Modelling choices and readings
* Money in cents (`Law.Common`). Periods in days are nominal (`trigger + n`, `Date.addDays`); years are counted
  with `Law.Prazos.addMonths` (corresponding day); "dias úteis" with `Law.Prazos.addC` over a calendar `Cal`.
  The CC/CPA rules moving an end that falls on a closed day are not applied.
* Facts left to judgment or to other articles (passing an exam, frequency privileges of art. 15, validity of a
  foreign document, "gravidade da infracção e culpa do agente", portaria amounts and reduction percentages)
  are `Bool`/numeric inputs.
* Minority in art. 3 n.º 4 is an input (`isMinor`): the age of majority is in civil law, not in this act.
* Art. 6 n.º 3 "até 30 dias antes do termo": inclusive (communication day + 30 ≤ expiry day).
* Art. 14 n.º 4 "antecedência mínima de 10 dias úteis" counts back from the intended start day:
  there are 10 working days from the day of the request, which counts, to the eve of the start.
* Art. 19 n.º 4 a)/b) are read by calendar year of birth: reduced before the year one turns 25, full from it;
  full up to and including the year one turns 65, reduced after it.
* Art. 16 n.º 4: proration of the ICOA fee is `fee × daysUsed / daysOfPeriod`, floored to the cent (the text does
  not say how to round).

## Findings
* `alineaD_unclassified`, `only_d_unclassified`, `alineaD_no_frame`: art. 21 n.º 1 d) has no class.
  «A utilização de uma estação sem a necessária supervisão, nos casos previstos no n.º 2 do artigo
  8.º» is a contraordenação, but it is the only alínea in force that n.ºs 2 to 4 do not classify, so
  the frames of n.ºs 5 to 7 do not reach it. Only the missing class is claimed, not that no coima
  applies: art. 24 n.º 3 refers, «subsidiariamente», to DL 433/82, whose art. 17 has limits that
  apply «Se o contrário não resultar de lei». The wording is the one of Lei 22/2026, which is not in
  the database: the omission may come only from the consolidated text.

## Notes (not findings)
* Art. 19 n.º 1 b) charges a fee for CAN issued "de acordo com os procedimentos a que se refere o n.º 12 do artigo
  6.º", but art. 6 n.º 12 is "[Revogado.]" in the DB: the alínea points nowhere (`feeDue` returns `false` for it).
* Art. 10 n.º 9 c) cites "subalínea ii) da alínea d) do n.º 2 do artigo 13.º", but art. 13 n.º 2 d) has no
  subalíneas; the station-status information is art. 13 n.º 1 d) ii). Encoded as the evident n.º 1 d) ii).
* Art. 10 n.º 10 b) requires return of a lapsed licence only if its validity has not ended, while art. 6 n.º 10
  requires return of a lapsed CAN in every case (`expiry_lapse_return_differs`).
* Art. 5 n.º 5 bars only "amadores" sanctioned in the last two years; a non-amateur sanctioned under art. 21 a)
  (use without CAN) is not barred from the category 3 exam on the literal reading (`nonAmateur_not_barred`).
* Art. 3 n.º 4 requires parental authorisation for exams and for requests of categories 1 and 2, but not for a
  request of category 3 under art. 5 n.º 2 b) (`minor_cat3_request_no_auth`).
* Art. 28: 90 days after publication (2009-03-02) is 2009-05-31 by nominal count, one day before the "1 de junho de
  2009" cut-off of arts. 3 n.º 2 c) and 5 n.º 1 b) (`entry_into_force_nominal`).
* Art. 13: the elections acta (n.º 2 d), 30 April) is due one month before the accounts acta (n.º 1 d), 31 May).

## Left out
Art. 3 n.ºs 5-6, art. 10 n.ºs 1, 3, 4, 12, art. 13 n.º 1 b), c), e), f), h) (content requirements and duties with
no decidable condition beyond the coima of art. 21), art. 16 n.º 5 (assignment per the Radio Regulations),
art. 24 n.ºs 1-3 and 6 (competence, delegation, subsidiary law, publicity).
-/

namespace Law.Acts.DL_53_2009.P007

open Law
open Law.Prazos (addMonths addC Cal)

/-! ## Art. 3 — access to the activity -/

/-- The three routes to a CAN. -/
inductive CanRoute | exam | foreignCert | formerHolder
  deriving DecidableEq, Repr

/-- Source: DL 53/2009 [corpo] art. 3 n.º 1 (vigor 2026-08-25). Operating any amateur station requires a CAN or a
valid CEPT/UIT or reciprocity document. -/
def mayOperate (hasCAN validForeignDoc : Bool) : Bool := hasCAN || validForeignDoc

/-- Source: DL 53/2009 [corpo] art. 3 n.º 2 (vigor 2026-08-25). Route conditions: a) exam passed; b) request by holder
of a CEPT/UIT certificate or reciprocity document; c) request by a former holder of a revoked or lapsed CAN granted
on or after 1 June 2009. -/
def routeOk : CanRoute → (passedExam foreignCert : Bool) → (formerCanGrant : Option Date) → Bool
  | .exam, p, _, _ => p
  | .foreignCert, _, f, _ => f
  | .formerHolder, _, _, some g => decide (Date.mk 2009 6 1 ≤ g)
  | .formerHolder, _, _, none => false

/-- Source: DL 53/2009 [corpo] art. 3 n.º 3 (vigor 2026-08-25). Decision on routes b) and c) must be communicated
within 10 days of receipt; the exam route has no such deadline. -/
def canDecisionDeadline (r : CanRoute) (receipt : Date) : Option Date :=
  match r with
  | .exam => none
  | _ => some (receipt.addDays 10)

/-- Purposes for which art. 3 n.º 4 may require parental authorisation. -/
inductive MinorPurpose | exam | requestCat1 | requestCat2 | requestCat3
  deriving DecidableEq, Repr

/-- Source: DL 53/2009 [corpo] art. 3 n.º 4 (vigor 2026-08-25). Minors need written authorisation of the holder of
parental responsibility for exams and for access to categories 1 and 2 by request (art. 5 n.º 3 b), n.º 4 b)). -/
def needsParentalAuth (isMinor : Bool) : MinorPurpose → Bool
  | .exam | .requestCat1 | .requestCat2 => isMinor
  | .requestCat3 => false

theorem minor_cat3_request_no_auth : needsParentalAuth true .requestCat3 = false ∧
    needsParentalAuth true .requestCat2 = true := ⟨rfl, rfl⟩

/-! ## Art. 5 — categories -/

/-- Categories 1, 2, 3 (this act) and A, B, C (granted before 1 June 2009). -/
inductive Category | c1 | c2 | c3 | A | B | C
  deriving DecidableEq, Repr

/-- Source: DL 53/2009 [corpo] art. 5 n.º 2 a), n.º 3 a), n.º 4 a) (vigor 2026-08-25). Who may sit each exam:
3 — non-amateurs (`none`) and category C; 2 — category 3; 1 — categories 2, A and B. -/
def examLadder : Category → Option Category → Bool
  | .c3, none => true
  | .c3, some .C => true
  | .c2, some .c3 => true
  | .c1, some .c2 | .c1, some .A | .c1, some .B => true
  | _, _ => false

/-- Source: DL 53/2009 [corpo] art. 5 n.º 5 (vigor 2026-08-25). Amateurs sanctioned for breach of this act in the two
previous years may not sit any exam (two years counted to the corresponding day). -/
def barredFromExam (isAmateur : Bool) (lastSanction : Option Date) (examDay : Date) : Bool :=
  match lastSanction with
  | some s => isAmateur && decide (examDay < addMonths s 24)
  | none => false

/-- Source: DL 53/2009 [corpo] art. 5 n.ºs 2 a), 3 a), 4 a), 5 (vigor 2026-08-25). Exam eligibility. -/
def examEligible (target : Category) (current : Option Category) (lastSanction : Option Date)
    (examDay : Date) : Bool :=
  examLadder target current && !barredFromExam current.isSome lastSanction examDay

/-- Source: DL 53/2009 [corpo] art. 5 n.º 2 b), n.º 3 b), n.º 4 b) (vigor 2026-08-25). Access by request:
category 3 only through art. 3 n.º 2 c); categories 1 and 2 through art. 3 n.º 2 b) or c). -/
def requestRouteAllowed : Category → CanRoute → Bool
  | .c3, .formerHolder => true
  | .c2, .foreignCert | .c2, .formerHolder => true
  | .c1, .foreignCert | .c1, .formerHolder => true
  | _, _ => false

/-- Only exams on categories 1, 2, 3 exist; A, B, C can never be obtained. -/
theorem legacy_closed (t : Category) (h : t = .A ∨ t = .B ∨ t = .C) (c) :
    examLadder t c = false ∧ ∀ r, requestRouteAllowed t r = false := by
  rcases h with rfl | rfl | rfl <;> refine ⟨?_, ?_⟩ <;> (try cases c) <;> (try intro r; cases r) <;> rfl

/-- A category C amateur needs three exams to reach category 1; A and B need one. -/
theorem ladder_C_to_1 : examLadder .c1 (some .C) = false ∧ examLadder .c3 (some .C) = true ∧
    examLadder .c2 (some .c3) = true ∧ examLadder .c1 (some .c2) = true ∧
    examLadder .c1 (some .A) = true ∧ examLadder .c2 (some .C) = false := by decide

theorem nonAmateur_not_barred (s e : Date) : barredFromExam false (some s) e = false := rfl

/-! ## Art. 6 — CAN -/

/-- Source: DL 53/2009 [corpo] art. 6 n.º 3 (vigor 2026-08-25). A CAN is valid for 10 years from issue. -/
def canExpiry (issue : Date) : Date := addMonths issue 120

/-- Source: DL 53/2009 [corpo] art. 6 n.º 3, n.º 7 a) (vigor 2026-08-25). An opt-out of automatic renewal is
effective only if communicated in writing up to 30 days before expiry. -/
def optOutTimely (comm expiry : Date) : Bool := decide (comm.toDays + 30 ≤ expiry.toDays)

/-- Source: DL 53/2009 [corpo] art. 6 n.º 5 (vigor 2026-08-25). Suspension at the holder's request: each period at
least 12 months, total at most 5 years per validity period. Periods in months. -/
def suspensionPlanOk (periods : List Nat) : Bool :=
  periods.all (fun p => decide (12 ≤ p)) && decide (periods.foldr (· + ·) 0 ≤ 60)

theorem suspension_at_most_five (ps : List Nat) (h : suspensionPlanOk ps = true) : ps.length ≤ 5 := by
  simp only [suspensionPlanOk, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  obtain ⟨h1, h2⟩ := h
  have : 12 * ps.length ≤ ps.foldr (· + ·) 0 := by
    clear h2
    induction ps with
    | nil => simp
    | cons a t ih =>
      simp only [List.mem_cons, forall_eq_or_imp] at h1
      simp only [List.length_cons, List.foldr_cons]
      have := ih h1.2; omega
  omega

/-- Facts that make a CAN lapse. -/
inductive CanLapse | expiryOptedOut | cessation | death
  deriving DecidableEq, Repr

/-- Source: DL 53/2009 [corpo] art. 6 n.º 7 (vigor 2026-08-25). The CAN lapses on expiry after a (timely) opt-out,
on communication of cessation, or on death. -/
def canLapsed (today expiry : Date) (optOut : Option Date) (cessationCommunicated died : Bool) : Bool :=
  (match optOut with
   | some c => optOutTimely c expiry && decide (expiry ≤ today)
   | none => false) || cessationCommunicated || died

/-- Source: DL 53/2009 [corpo] art. 6 n.º 8 (vigor 2026-08-25). After revocation at request (n.º 6) or lapse under
n.º 7 a) or c), a new CAN only through art. 3. `none` = revocation. -/
def newCanOnlyViaArt3 : Option CanLapse → Bool
  | none => true
  | some .expiryOptedOut | some .cessation => true
  | some .death => false

/-- Source: DL 53/2009 [corpo] art. 6 n.º 10 (vigor 2026-08-25). On suspension, revocation or lapse: cease at once
and return the title within 40 days of notification or of the lapsing fact (always, even on expiry). -/
def canReturnDeadline (trigger : Date) : Date := trigger.addDays 40

/-- Source: DL 53/2009 [corpo] art. 6 n.º 11 (vigor 2026-08-25). On alteration, the old title is returned within 40
days of issue of the new one. -/
def canAlteredReturnDeadline (newIssue : Date) : Date := newIssue.addDays 40

/-- Source: DL 53/2009 [corpo] art. 6 n.º 4 (vigor 2026-08-25). The CAN must be altered: a) by ANACOM on a change of
category; b) by the amateur, on change of personal data or station location. Returns who initiates. -/
def canAlterationBy (categoryChanged dataChanged : Bool) : Option String :=
  if categoryChanged then some "ANACOM" else if dataChanged then some "amador" else none

/-! ## Art. 8 — use of stations -/

/-- Source: DL 53/2009 [corpo] art. 8 n.º 1 a) (vigor 2026-08-25). Individual fixed stations: at most one principal
and one additional. -/
def fixedStationsOk (principal additional : Nat) : Bool := decide (principal ≤ 1 ∧ additional ≤ 1)

/-- Source: DL 53/2009 [corpo] art. 8 n.ºs 2-3 (vigor 2026-08-25). A holder under 16 may transmit only under the
supervision of an amateur aged 16 or more with band privileges equal or higher (`privGeq`, from art. 15). Applies
also to holders of foreign documents (n.º 3). -/
def mayTransmit (age : Nat) (supervisorAge : Option Nat) (privGeq : Bool) : Bool :=
  if age < 16 then
    match supervisorAge with
    | some a => decide (16 ≤ a) && privGeq
    | none => false
  else true

/-! ## Art. 10 — common-use station licences -/

/-- Source: DL 53/2009 [corpo] art. 10 n.º 2 (vigor 2026-08-25). Decision adopted, communicated and published within
20 days of receipt. -/
def licenceDecisionDeadline (receipt : Date) : Date := receipt.addDays 20

/-- Source: DL 53/2009 [corpo] art. 10 n.º 5 (vigor 2026-08-25). Valid 10 years, renewed automatically unless either
side communicates at least 30 days before the end. -/
def licenceExpiry (issue : Date) : Date := addMonths issue 120

/-- Source: DL 53/2009 [corpo] art. 10 n.º 5 (vigor 2026-08-25). Non-renewal notice timely (≥ 30 days before). -/
def licenceNoticeTimely (comm expiry : Date) : Bool := decide (comm.toDays + 30 ≤ expiry.toDays)

/-- Source: DL 53/2009 [corpo] art. 10 n.º 9 (vigor 2026-08-25). Lapse: a) expiry after the holder's opt-out;
b) an association failing art. 13 n.º 2 d) for two consecutive years; c) stations reported inoperative (art. 13
n.º 1 d) ii), see header) for two consecutive years. Year counts are consecutive years. -/
def licenceLapsed (expiredAfterOptOut : Bool) (isAssociation : Bool) (yearsFilingMissed yearsInoperative : Nat) :
    Bool :=
  expiredAfterOptOut || (isAssociation && decide (2 ≤ yearsFilingMissed)) || decide (2 ≤ yearsInoperative)

/-- Source: DL 53/2009 [corpo] art. 10 n.º 10 (vigor 2026-08-25). On revocation or lapse: withdraw the station; and,
only if the validity has not ended, return the document within 40 days of notification or of the lapsing fact. -/
def licenceReturnDeadline (trigger expiry : Date) : Option Date :=
  if trigger < expiry then some (trigger.addDays 40) else none

/-- Source: DL 53/2009 [corpo] art. 10 n.º 11 (vigor 2026-08-25). Old licence returned within 40 days of the new
document. -/
def licenceAlteredReturnDeadline (newIssue : Date) : Date := newIssue.addDays 40

/-- On lapse by expiry, the CAN must still be returned (art. 6 n.º 10), the licence need not (art. 10 n.º 10 b)). -/
theorem expiry_lapse_return_differs (e : Date) :
    licenceReturnDeadline e e = none ∧ canReturnDeadline e = e.addDays 40 := by
  refine ⟨?_, rfl⟩
  unfold licenceReturnDeadline
  exact if_neg (Nat.lt_irrefl _)

/-! ## Art. 12 — obligations of users -/

/-- Source: DL 53/2009 [corpo] art. 12 n.º 1 (vigor 2026-08-25). The obligations fall on the user, or on the
supervising amateur when the user is a minor under 16 (art. 8 n.º 2). `true` = supervisor bears them. -/
def obligationsOnSupervisor (userAge : Nat) : Bool := decide (userAge < 16)

/-- Source: DL 53/2009 [corpo] art. 12 n.º 1 f), n.º 2 (vigor 2026-08-25). Occupying a frequency so as to block other
amateurs is a breach, except for regular broadcasts of associations holding a common-use licence (interference,
first part of f), is never exempt). -/
def breachOfF (interferes blocksFrequency associationWithLicence : Bool) : Bool :=
  interferes || (blocksFrequency && !associationWithLicence)

/-- Source: DL 53/2009 [corpo] art. 12 n.º 3 (vigor 2026-08-25). CAN or foreign-document holders are users; actual
use of a station is presumed where there is an outdoor antenna, unless rebutted. -/
def presumedInUse (holder outdoorAntenna rebutted : Bool) : Bool := holder && outdoorAntenna && !rebutted

/-! ## Art. 13 — filing dates -/

/-- Source: DL 53/2009 [corpo] art. 13 n.º 1 d) (vigor 2026-08-25). Accounts acta and station status due by 31 May. -/
def accountsFilingDue (y : Nat) : Date := ⟨y, 5, 31⟩

/-- Source: DL 53/2009 [corpo] art. 13 n.º 2 d) (vigor 2026-08-25). Associations: elections acta and statute changes
due by 30 April. -/
def electionsFilingDue (y : Nat) : Date := ⟨y, 4, 30⟩

/-- Source: DL 53/2009 [corpo] art. 13 n.º 2 e) (vigor 2026-08-25). Change of officers or statutes: acta within 30
days of the deliberation. -/
def changeFilingDue (deliberation : Date) : Date := deliberation.addDays 30

theorem elections_before_accounts (y : Nat) : electionsFilingDue y < accountsFilingDue y := by
  show Date.key _ < Date.key _
  simp only [electionsFilingDue, accountsFilingDue, Date.key]; omega

/-! ## Art. 14 — special authorisations -/

/-- A request (with the exclusive promotional or experimental purpose of n.º 3) is admissible if
filed at least 10 working days before the intended start, counted back («relativamente à data
pretendida para o início»), unless ANACOM dispenses the period in a justified exceptional case.

Source: DL 53/2009 [corpo] art. 14 n.ºs 3-5 (vigor 2026-08-25); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def specialAuthRequestOk (C : Cal) (purposeOk dispensed : Bool) (request start : Date) : Bool :=
  purposeOk && (dispensed || decide (addC C.biz (request.toDays - 1) 10 < start.toDays))

/-- For a start on Friday 27 March 2026, a request on Sunday the 15th is too late and one on Friday
the 13th is in time. -/
example :
    specialAuthRequestOk Law.Prazos.pt true false ⟨2026, 3, 15⟩ ⟨2026, 3, 27⟩ = false ∧
    specialAuthRequestOk Law.Prazos.pt true false ⟨2026, 3, 13⟩ ⟨2026, 3, 27⟩ = true := by
  decide +kernel

/-- Source: DL 53/2009 [corpo] art. 14 n.º 2 (vigor 2026-08-25). Non-qualified individuals may use stations at events
only under supervision of an amateur of category 1, 2, A or B. -/
def eventSupervisorOk : Category → Bool
  | .c1 | .c2 | .A | .B => true
  | .c3 | .C => false

/-! ## Art. 16 — call signs -/

/-- Source: DL 53/2009 [corpo] art. 16 n.º 4 (vigor 2026-08-25). An ICOA cancellation is effective if communicated
from 30 days after assignment up to the end of its validity. -/
def icoaCancelWindow (assigned validTo comm : Date) : Bool :=
  decide (assigned.toDays + 30 ≤ comm.toDays ∧ comm.toDays ≤ validTo.toDays)

/-- Source: DL 53/2009 [corpo] art. 16 n.º 4 (vigor 2026-08-25). On cancellation, the art. 19 n.º 1 g) fee is
charged in proportion to the period used (floored to the cent). -/
def icoaProratedFee (annualFee : Cents) (daysUsed daysOfPeriod : Nat) : Cents :=
  if daysOfPeriod = 0 then 0 else annualFee * daysUsed / daysOfPeriod

theorem icoa_prorated_le (f : Cents) (u p : Nat) (hf : 0 ≤ f) (hu : u ≤ p) :
    icoaProratedFee f u p ≤ f := by
  unfold icoaProratedFee
  split
  · exact hf
  · have hp : (0 : Int) < p := by omega
    apply Int.ediv_le_of_le_mul hp
    have : f * (u : Int) ≤ f * (p : Int) := Int.mul_le_mul_of_nonneg_left (by omega) hf
    omega

/-- Source: DL 53/2009 [corpo] art. 16 n.ºs 6-7 (vigor 2026-08-25). New amateurs operating in the Azores get call
signs beginning 'CU1' to 'CU9' (digit 1-9 after "CU"). -/
def azoresPrefixOk (pfx : String) : Bool :=
  match pfx.toList with
  | ['C', 'U', d] => '1' ≤ d && d ≤ '9'
  | _ => false

example : azoresPrefixOk "CU3" = true ∧ azoresPrefixOk "CU0" = false ∧ azoresPrefixOk "CT1" = false := by decide

/-! ## Art. 19 — fees -/

/-- The fee-bearing acts of art. 19 n.º 1. -/
inductive FeeAct
  | exam | canIssueN12 | canSecondCopy | canAlteration (byCategoryChange : Bool) | ceptLicenceAlteration
  | commonLicenceIssue | commonLicenceSecondCopy | commonLicenceAlteration (byAnacomSpectrum : Bool)
  | intlCertSecondCopy | callSignAssignment | icoaUse
  deriving DecidableEq, Repr

/-- Source: DL 53/2009 [corpo] art. 19 n.ºs 1-3 (vigor 2026-08-25). Whether a fee is due. CAN alteration on a
category change (art. 6 n.º 4 a)) and licence alteration by ANACOM for spectrum reasons (art. 10 n.º 7 a)) are free;
b) points to the revoked art. 6 n.º 12 and is treated as empty; the CAN issued after a passed exam is covered by the
exam fee (n.º 2), so it is not a separate fee act here. -/
def feeDue : FeeAct → Bool
  | .canIssueN12 => false
  | .canAlteration c => !c
  | .commonLicenceAlteration a => !a
  | _ => true

/-- Source: DL 53/2009 [corpo] art. 19 n.º 4 (vigor 2026-08-25). Reduced exam fee for those under 25 (full from the
year they turn 25), over 65 (full up to the year they turn 65) or with permanent incapacity ≥ 60 %. -/
def examFeeReduced (birthYear feeYear : Nat) (incapacityPct : Nat) : Bool :=
  decide (feeYear < birthYear + 25) || decide (birthYear + 65 < feeYear) || decide (60 ≤ incapacityPct)

/-- The age-based reduction leaves a full-fee band of exactly the years one turns 25 through 65. -/
theorem full_fee_band (b y : Nat) :
    examFeeReduced b y 0 = false ↔ b + 25 ≤ y ∧ y ≤ b + 65 := by
  simp [examFeeReduced] <;> omega

/-! ## Art. 21 — offences and coimas -/

/-- The non-revoked alíneas of art. 21 n.º 1 (c and v are revoked). -/
inductive Offence
  | a | b | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t | u | x | z
  | aa | bb | cc | dd | ee | ff | gg
  deriving DecidableEq, Repr

def allOffences : List Offence :=
  [.a, .b, .d, .e, .f, .g, .h, .i, .j, .l, .m, .n, .o, .p, .q, .r, .s, .t, .u, .x, .z,
   .aa, .bb, .cc, .dd, .ee, .ff, .gg]

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 53/2009 [corpo] art. 21 n.ºs 2-4 (vigor 2026-08-25). Classification; `none` where no list names the
alínea. -/
def classOf : Offence → Option Severity
  | .h | .i | .j | .m | .dd => some .leve
  | .b | .n | .z | .cc | .gg => some .grave
  | .a | .e | .f | .g | .l | .o | .p | .q | .r | .s | .t | .u | .x | .aa | .bb | .ee | .ff => some .muitoGrave
  | .d => none

inductive Offender | individual | micro | small | medium | large
  deriving DecidableEq, Repr

/-- Source: DL 53/2009 [corpo] art. 21 n.ºs 5-7 (vigor 2026-08-25). Coima frame (min, max) in cents. -/
def frame : Severity → Offender → Cents × Cents
  | .leve, .individual => (10000, 100000)
  | .leve, .micro => (20000, 200000)
  | .leve, .small => (40000, 400000)
  | .leve, .medium => (80000, 800000)
  | .leve, .large => (200000, 2000000)
  | .grave, .individual => (25000, 250000)
  | .grave, .micro => (50000, 500000)
  | .grave, .small => (100000, 1000000)
  | .grave, .medium => (200000, 2000000)
  | .grave, .large => (500000, 5000000)
  | .muitoGrave, .individual => (50000, 500000)
  | .muitoGrave, .micro => (100000, 1000000)
  | .muitoGrave, .small => (200000, 2000000)
  | .muitoGrave, .medium => (400000, 4000000)
  | .muitoGrave, .large => (1000000, 10000000)

/-- Source: DL 53/2009 [corpo] art. 21 n.ºs 1-8 (vigor 2026-08-25). Applicable frame for an offence; attempt and
negligence halve both limits. -/
def applicableFrame (off : Offence) (who : Offender) (attemptOrNegligence : Bool) : Option (Cents × Cents) :=
  (classOf off).map fun s =>
    let (lo, hi) := frame s who
    if attemptOrNegligence then (lo / 2, hi / 2) else (lo, hi)

/-- Finding: alínea d) (unsupervised use by an under-16, art. 8 n.º 2) has no class in n.ºs 2 to
4. -/
theorem alineaD_unclassified : classOf .d = none := rfl

/-- It is the only alínea without a class. -/
theorem only_d_unclassified : allOffences.filter (fun off => (classOf off).isNone) = [.d] := by decide

/-- Without a class, the frames of n.ºs 5 to 7 do not reach alínea d). It is not claimed that no
coima applies: art. 24 n.º 3 refers to DL 433/82, whose art. 17 has supplementary limits. -/
theorem alineaD_no_frame (w : Offender) (n : Bool) : applicableFrame .d w n = none := rfl

/-- Every frame has max = 10 × min, and halving is exact. -/
theorem frame_ratio : ∀ s w, (frame s w).2 = 10 * (frame s w).1 ∧ (frame s w).1 % 2 = 0 := by
  intro s w; cases s <;> cases w <;> decide

/-- Frames grow with severity (both limits). -/
theorem frame_mono_severity : ∀ w,
    (frame .leve w).1 < (frame .grave w).1 ∧ (frame .grave w).1 < (frame .muitoGrave w).1 ∧
    (frame .leve w).2 < (frame .grave w).2 ∧ (frame .grave w).2 < (frame .muitoGrave w).2 := by
  intro w; cases w <;> decide

/-! ## Art. 22 — accessory sanctions -/

/-- Source: DL 53/2009 [corpo] art. 22 n.º 1 a) (vigor 1900-01-01). CAN suspension (≤ 2 years) available. -/
def canSuspensionAvailable : Offence → Bool
  | .b | .e | .p | .q | .s | .t | .u | .x | .bb | .ff => true
  | _ => false

/-- Source: DL 53/2009 [corpo] art. 22 n.º 1 b) (vigor 1900-01-01). Common-use licence suspension (≤ 2 years). -/
def licenceSuspensionAvailable : Offence → Bool
  | .q | .t | .u | .x | .bb | .ff => true
  | _ => false

/-- Source: DL 53/2009 [corpo] art. 22 n.º 1 c) (vigor 1900-01-01). Forfeiture of stations. -/
def forfeitureAvailable : Offence → Bool
  | .a | .f | .g | .l | .n | .o => true
  | _ => false

/-- Source: DL 53/2009 [corpo] art. 22 n.º 1 (vigor 1900-01-01). An accessory sanction requires gravity and fault to
justify it (judgment); suspensions last at most 24 months. -/
def suspensionOk (justified : Bool) (months : Nat) : Bool := justified && decide (months ≤ 24)

/-- Source: DL 53/2009 [corpo] art. 22 n.º 1 c), n.º 2 (vigor 1900-01-01). Forfeiture is avoided by requesting sealing
or dismantling within 20 working days of receipt of the decision; if forfeiture is declared, the stations are
delivered within 30 working days of receipt of that decision. Day numbers (`Date.toDays`). -/
def sealingRequestDeadline (C : Cal) (receipt : Date) : Nat := addC C.biz receipt.toDays 20
def deliveryDeadline (C : Cal) (receipt : Date) : Nat := addC C.biz receipt.toDays 30

theorem licence_susp_sub_can_susp : ∀ off ∈ allOffences,
    licenceSuspensionAvailable off = true → canSuspensionAvailable off = true := by decide

/-! ## Art. 24 — processing -/

/-- Source: DL 53/2009 [corpo] art. 24 n.º 4 (vigor 2026-08-25). Minors under 16 are not imputable. -/
def imputable (age : Nat) : Bool := decide (16 ≤ age)

/-- Source: DL 53/2009 [corpo] art. 24 n.º 5 (vigor 2026-08-25). Coima proceeds: 60 % State, 40 % ANACOM (State share
floored; ANACOM receives the rest). -/
def coimaSplit (c : Cents) : Cents × Cents := (c * 60 / 100, c - c * 60 / 100)

theorem coimaSplit_sum (c : Int) : (coimaSplit c).1 + (coimaSplit c).2 = c := by
  simp only [coimaSplit]; generalize c * 60 / 100 = a; rw [Int.add_comm]; exact Int.sub_add_cancel c a

/-- An under-16 is never liable, so art. 21 d) (whose subject is the under-16's unsupervised use) can bite only
on someone else: the supervisor or the station's responsible person. -/
theorem under16_not_imputable (a : Nat) (h : a < 16) : imputable a = false := by
  simp [imputable]; omega

/-! ## Art. 28 — entry into force -/

/-- Source: DL 53/2009 [corpo] art. 28 n.º 1 (vigor 2026-08-25). In force 90 days after publication (2009-03-02). -/
def entryIntoForce : Date := (Date.mk 2009 3 2).addDays 90

theorem entry_into_force_nominal : entryIntoForce = ⟨2009, 5, 31⟩ ∧ entryIntoForce < ⟨2009, 6, 1⟩ := by decide

end Law.Acts.DL_53_2009.P007
