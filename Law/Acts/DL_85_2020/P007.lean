import Law.Common

/-!
# DL 85/2020 (railway safety): definitions (art. 3), single safety certificate (art. 10), derogations for
  entities in charge of maintenance (art. 15), supervision (art. 17), decision principles (art. 18), annual
  report (art. 19), administrative offences (art. 21) and allocation of fines (art. 23)

## Articles formalized
* decreto 3 b), i), y): «acidente grave» (≥ 1 death, ≥ 5 serious injuries, or serious damage), «danos graves»
  (estimated cost ≥ 2 000 000 €), «metropolitano ligeiro» (crash class C-III/C-IV, max. 800 kN).
* decreto 10: access only with a certificate (n.º 1), where to file (n.º 4-5, 18), completeness check in one month
  (n.º 12, 21), decision in four months (n.º 8), Agency/IMT disagreement and arbitration (n.º 15-17), review
  request one month / two months (n.º 26), validity at most five years (n.º 29), notice of issue within two weeks
  (n.º 36), renewal request at least six months before expiry (n.º 39).
* decreto 15: the four derogation cases, the five-year cap of n.º 1 d), and the two moments of grant (n.º 2).
* decreto 17: two months' notice of new operations (n.º 3), five working days to report changes (n.º 4), route for
  limitation/revocation (n.º 6, 9, 17), temporary measures lasting more than three months (n.º 17), review of a
  decision on an infrastructure safety authorisation (n.º 21).
* decreto 18 n.º 2: decision within four months of complete information.
* decreto 19 n.º 1: annual report on the previous year sent by 30 September.
* decreto 21: three classes of offence and their coima frames; halving for attempt and negligence (n.º 6).
* decreto 23: 40 % / 60 % split of the proceeds of fines.

## Modelling choices and readings
* "N meses" are calendar months with the day clamped to the end of the month (`addMonths` / `subMonths`);
  "duas semanas" = 14 calendar days; "dias úteis" skip Saturdays, Sundays and a caller-supplied holiday list.
  A deadline is met when the act is done on or before the end date.
* Facts left to judgment (serious damage "manifest impact", the IMT finding that conditions are no longer met,
  agreement between Agency and IMT, "risco de segurança grave") are `Bool` inputs.
* Money in cents, rates in milli-percent (`Law.Common`). The coima frames are in euros in the text, all even, so
  the halving of n.º 6 is exact.
* Art. 10 n.º 39 and art. 17 n.º 3 are read as: the act (renewal request, notice) must be done on or before the
  date six (two) months before the reference date.

## Findings
None.

## Notes (not findings)
* Art. 21 n.º 1 b) punishes transport "sem certificado de segurança, nos termos do disposto nos n.os 1 e 27 do
  artigo 10.º"; n.º 27 is about appeal against a refusal by the Agency, not about the certificate. The citation of
  n.º 1 alone carries the rule, so the slip changes nothing.
* Art. 10 n.º 10 «alínea b).do n.º 6» is a DB/punctuation artefact.
* Frames overlap: grave (50 000-250 000 €) and muito grave (100 000-500 000 €) share 100 000-250 000 €
  (`grave_muitoGrave_overlap`); a negligent muito grave offence has exactly the frame bounds 50 000-250 000 € of a
  wilful grave one (`negligent_muitoGrave_eq_grave`). Leve and grave are disjoint even after halving
  (`leve_below_grave`).
* Asymmetry: an infrastructure manager who fails to report changes within 10 working days (art. 12 n.º 6) commits
  a muito grave offence (art. 21 n.º 1 d)), while a railway undertaking's failure to report changes within five
  working days (art. 17 n.º 4) is not listed in art. 21 at all, and its failure to give two months' notice
  (art. 17 n.º 3) is only leve. A policy choice, possibly caught by the general clause n.º 1 h)
  ("incumprimento do quadro regulamentar de segurança"), whose reach is a matter of reading.
* Renewal timing is coherent: a request filed on the last allowed day (six months before expiry) leaves room for
  the one-month completeness check plus the four-month decision before expiry (`renewal_fits_before_expiry`),
  unless additional information is requested ("prazo razoável", unbounded).
* Art. 18 n.º 2 and art. 10 n.º 8 fix the same four-month decision period (`decision_deadlines_agree`).

## Left out
Art. 3 definitions without a decidable condition; art. 10 n.º 2-3, 6-7, 9, 11, 13-14, 19-20, 22, 24-25, 27-28,
30-35, 37-38 (content of the file, procedure, remedies); art. 15 n.º 3; art. 17 n.º 1-2, 5, 7-8, 10-16, 18-20,
22-34 (supervision tasks and cooperation); art. 18 n.º 1, 3-7; art. 19 n.º 2 (contents of the report).
-/

open Law

namespace Law.Acts.DL_85_2020.P007

/-! ## Calendar helpers -/

/-- Add `n` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `n` calendar months, clamping the day to the last day of the target month. -/
def subMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Working day: Monday to Friday and not in the caller's holiday list. -/
def isWorkingDay (holidays : List Date) (t : Date) : Bool :=
  t.weekday < 5 && !(decide (t ∈ holidays))

/-- First working day on or after `t` (with fuel; a year of fuel is ample). -/
def nextWorkingDay (holidays : List Date) : Nat → Date → Date
  | 0, t => t
  | fuel + 1, t => if isWorkingDay holidays t then t else nextWorkingDay holidays fuel (t.addDays 1)

/-- The `n`-th working day after `t`. -/
def addWorkingDays (holidays : List Date) (t : Date) : Nat → Date
  | 0 => t
  | n + 1 => nextWorkingDay holidays 366 ((addWorkingDays holidays t n).addDays 1)

/-! ## Art. 3 — definitions -/

/-- Source: DL 85/2020 [decreto] art. 3 i) (vigor 2026-02-06). «Danos graves»: cost estimated by the
investigating body of at least 2 000 000 €. -/
def seriousDamageThreshold : Cents := 200000000

/-- Source: DL 85/2020 [decreto] art. 3 i) (vigor 2026-02-06). Damage is serious when the immediately estimable
cost reaches 2 000 000 €. -/
def isSeriousDamage (estimatedCost : Cents) : Bool := decide (seriousDamageThreshold ≤ estimatedCost)

/-- Inputs of an accident for art. 3 b). -/
structure Accident where
  collisionOrDerailment : Bool
  deaths : Nat
  seriousInjuries : Nat
  /-- estimated cost of damage to rolling stock, infrastructure or environment -/
  damageCost : Cents
  /-- "impacto manifesto na regulamentação de segurança ferroviária ou na gestão da segurança" (judgment) -/
  manifestSafetyImpact : Bool

/-- Source: DL 85/2020 [decreto] art. 3 b) (vigor 2026-02-06). The qualifying consequences: at least one death,
or five or more serious injuries, or serious damage (art. 3 i)). -/
def seriousConsequences (a : Accident) : Bool :=
  decide (1 ≤ a.deaths) || decide (5 ≤ a.seriousInjuries) || isSeriousDamage a.damageCost

/-- Source: DL 85/2020 [decreto] art. 3 b) (vigor 2026-02-06). «Acidente grave»: a collision or derailment with
the qualifying consequences, or any other accident with the same consequences and a manifest impact on safety
regulation or management. -/
def isSeriousAccident (a : Accident) : Bool :=
  seriousConsequences a && (a.collisionOrDerailment || a.manifestSafetyImpact)

/-- Crashworthiness classes of EN 15227 relevant to art. 3 y). -/
inductive CrashClass | CI | CII | CIII | CIV
  deriving DecidableEq, Repr

/-- Source: DL 85/2020 [decreto] art. 3 y) (vigor 2026-02-06). «Metropolitano ligeiro»: crash class C-III or C-IV
and maximum vehicle strength (longitudinal compressive force at the coupling) of 800 kN. -/
def isLightRail (c : CrashClass) (maxStrengthKN : Nat) : Bool :=
  (c == .CIII || c == .CIV) && decide (maxStrengthKN ≤ 800)

/-- Five serious injuries suffice but four do not (no death, no serious damage): a cliff at 5. -/
theorem serious_accident_injury_cliff (cost : Cents) (h : cost < seriousDamageThreshold) :
    isSeriousAccident ⟨true, 0, 5, cost, false⟩ = true ∧
    isSeriousAccident ⟨true, 0, 4, cost, false⟩ = false := by
  unfold isSeriousAccident seriousConsequences isSeriousDamage
  unfold seriousDamageThreshold at *
  simp only [Cents] at *
  constructor
  · simp
  · simp; omega

/-- A non-collision, non-derailment accident is serious only with a manifest safety impact, however grave. -/
theorem other_accident_needs_impact (d i : Nat) (c : Cents) :
    isSeriousAccident ⟨false, d, i, c, false⟩ = false := by
  simp [isSeriousAccident]

/-- Seriousness is monotone in the consequences. -/
theorem serious_monotone (a : Accident) (d i : Nat) (c : Cents)
    (hd : a.deaths ≤ d) (hi : a.seriousInjuries ≤ i) (hc : a.damageCost ≤ c)
    (h : isSeriousAccident a = true) :
    isSeriousAccident { a with deaths := d, seriousInjuries := i, damageCost := c } = true := by
  obtain ⟨col, d0, i0, c0, imp⟩ := a
  simp only at hd hi hc
  simp only [isSeriousAccident, seriousConsequences, isSeriousDamage, seriousDamageThreshold,
    Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h ⊢
  refine ⟨?_, h.2⟩
  rcases h.1 with (h1 | h1) | h1
  · exact Or.inl (Or.inl (by omega))
  · exact Or.inl (Or.inr (by omega))
  · exact Or.inr (by simp only [Cents] at *; omega)

/-! ## Art. 10 — single safety certificate -/

/-- Source: DL 85/2020 [decreto] art. 10 n.º 1 (vigor 2026-02-06). Access to the railway infrastructure only for
holders of a single safety certificate issued by the Agency or the IMT. -/
def mayAccessInfrastructure (holdsCertificate : Bool) : Bool := holdsCertificate

/-- Bodies that may receive the application. -/
inductive Body | Agency | IMT
  deriving DecidableEq, Repr

/-- Source: DL 85/2020 [decreto] art. 10 n.º 4, 5 e 18 (vigor 2026-02-06). An operational area covering more than
one Member State: application only to the Agency; national territory only: Agency or IMT. -/
def mayFileWith (multiState : Bool) (b : Body) : Bool :=
  match b with
  | .Agency => true
  | .IMT => !multiState

/-- Source: DL 85/2020 [decreto] art. 10 n.º 12 e 21 (vigor 2026-02-06). Within one month of receipt the
responsible body says the file is complete or asks for the missing information. -/
def completenessDeadline (received : Date) : Date := addMonths received 1

/-- Source: DL 85/2020 [decreto] art. 10 n.º 8 (vigor 2026-02-06). The IMT decides within at most four months of
receiving all required and any additional information. -/
def certDecisionDeadline (allInfoReceived : Date) : Date := addMonths allInfoReceived 4

/-- Outcome of an Agency/IMT disagreement on a negative IMT assessment. -/
inductive DisagreementOutcome | agreedAssessment | agencyFinalDecision | arbitration
  deriving DecidableEq, Repr

/-- Source: DL 85/2020 [decreto] art. 10 n.º 15 e 16 (vigor 2026-02-06). If no mutually acceptable assessment is
reached within one month of the Agency's notice of disagreement, the Agency decides, unless the IMT has referred the
case to the board of appeal. -/
def disagreementOutcome (agencyNotice : Date) (agreedOn : Option Date) (imtReferred : Bool) :
    DisagreementOutcome :=
  match agreedOn with
  | some d => if d ≤ addMonths agencyNotice 1 then .agreedAssessment
              else if imtReferred then .arbitration else .agencyFinalDecision
  | none => if imtReferred then .arbitration else .agencyFinalDecision

/-- Source: DL 85/2020 [decreto] art. 10 n.º 17 (vigor 2026-02-06). The board of appeal decides within one month of
the IMT's appeal. -/
def appealBoardDeadline (appealFiled : Date) : Date := addMonths appealFiled 1

/-- Source: DL 85/2020 [decreto] art. 10 n.º 26 (vigor 2026-02-06). Review request within one month of receiving
the decision. -/
def reviewRequestOnTime (decisionReceived filed : Date) : Bool := filed ≤ addMonths decisionReceived 1

/-- Source: DL 85/2020 [decreto] art. 10 n.º 26 (vigor 2026-02-06). The body confirms or alters its decision
within two months of receiving the review request. -/
def reviewDecisionDeadline (requestReceived : Date) : Date := addMonths requestReceived 2

/-- Source: DL 85/2020 [decreto] art. 10 n.º 29 (vigor 2026-02-06). A certificate is valid for at most five years;
the stated expiry must not exceed issue + 60 months. -/
def certValidityLawful (issued expiry : Date) : Bool := expiry ≤ addMonths issued 60

/-- Source: DL 85/2020 [decreto] art. 10 n.º 36 (vigor 2026-02-06). The issuing body informs the other competent
bodies within two weeks of issue. -/
def issueNoticeDeadline (issued : Date) : Date := issued.addDays 14

/-- Source: DL 85/2020 [decreto] art. 10 n.º 39 (vigor 2026-02-06). The renewal request is submitted at least six
months before the expiry of the current certificate. -/
def renewalRequestOnTime (expiry filed : Date) : Bool := filed ≤ subMonths expiry 6

/-- Months counted as an absolute index: a request filed at least six months before expiry leaves room for the
one-month completeness check and the four-month decision (when no additional information is requested). -/
theorem renewal_fits_before_expiry (filedM expiryM : Nat) (h : filedM + 6 ≤ expiryM) :
    filedM + 1 + 4 < expiryM := by omega

example : renewalRequestOnTime ⟨2027, 8, 31⟩ ⟨2027, 2, 28⟩ = true := by decide
example : renewalRequestOnTime ⟨2027, 8, 31⟩ ⟨2027, 3, 1⟩ = false := by decide

/-! ## Art. 15 — derogations for entities in charge of maintenance -/

/-- The four cases of art. 15 n.º 1. -/
inductive DerogationCase
  /-- a) vehicles registered in a third country and maintained under its law -/
  | thirdCountryRegistered
  /-- b) vehicles on networks of different gauge covered by international agreements -/
  | differentGaugeAgreement
  /-- c) wagons/coaches shared with third countries of different gauge -/
  | sharedDifferentGauge
  /-- d) vehicles on art. 2 n.º 3 networks, military equipment, special transport with ad hoc authorisation -/
  | adHocAuthorised
  deriving DecidableEq, Repr

/-- Source: DL 85/2020 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Maximum duration of a derogation in months:
five years for case d), no cap stated for a)-c). -/
def derogationMaxMonths : DerogationCase → Option Nat
  | .adHocAuthorised => some 60
  | _ => none

/-- Moments at which a derogation may be granted (art. 15 n.º 2). -/
inductive GrantMoment | vehicleRegistration | certificateOrAuthorisationIssue | other
  deriving DecidableEq, Repr

/-- Source: DL 85/2020 [decreto] art. 15 n.º 1 e 2 (vigor 1900-01-01). A derogation is lawful when it falls in one
of the cases, is granted at vehicle registration or at issue of a single safety certificate / safety authorisation,
and (case d)) lasts at most five years. -/
def derogationLawful (c : DerogationCase) (m : GrantMoment) (durationMonths : Nat) : Bool :=
  m != .other &&
  match derogationMaxMonths c with
  | some cap => decide (durationMonths ≤ cap)
  | none => true

/-! ## Art. 17 — supervision -/

/-- Source: DL 85/2020 [decreto] art. 17 n.º 3 (vigor 2026-02-06). The railway undertaking informs the IMT at least
two months before starting new transport operations. -/
def newOperationsNoticeOnTime (start notified : Date) : Bool := notified ≤ subMonths start 2

/-- Source: DL 85/2020 [decreto] art. 17 n.º 4 (vigor 2026-02-06). Changes to that information are reported within
five working days. -/
def changeReportDeadline (holidays : List Date) (change : Date) : Date := addWorkingDays holidays change 5

/-- Who acts when the holder no longer meets the certification conditions. -/
inductive RevocationRoute | imtRequestsAgency | imtMayActItself | none
  deriving DecidableEq, Repr

/-- Source: DL 85/2020 [decreto] art. 17 n.º 6 e 9 (vigor 2026-02-06). If the IMT finds the conditions are no
longer met, it requests the Agency to limit or revoke; where the IMT itself issued the certificate under art. 10
n.º 18, it may limit or revoke it itself. -/
def revocationRoute (conditionsNoLongerMet issuedByIMTUnder18 : Bool) : RevocationRoute :=
  if !conditionsNoLongerMet then .none
  else if issuedByIMTUnder18 then .imtMayActItself else .imtRequestsAgency

/-- Source: DL 85/2020 [decreto] art. 17 n.º 11 e 17 (vigor 2026-02-06). A temporary safety measure (taken on a
serious safety risk) that has lasted more than three months obliges the IMT to ask the Agency to limit or revoke
the certificate. -/
def mustRequestLimitation (seriousRisk : Bool) (measureStart today : Date) : Bool :=
  seriousRisk && decide (addMonths measureStart 3 < today)

/-- Source: DL 85/2020 [decreto] art. 17 n.º 21 (vigor 2026-02-06). Review of an IMT decision on an infrastructure
safety authorisation: request within one month, IMT decision within two months of the request. -/
def authReviewOnTime (decisionReceived filed : Date) : Bool := filed ≤ addMonths decisionReceived 1

/-- Source: DL 85/2020 [decreto] art. 17 n.º 21 (vigor 2026-02-06). IMT decision on the review within two months of
receiving the request. -/
def authReviewDecisionDeadline (requestReceived : Date) : Date := addMonths requestReceived 2

/-- A change on Friday 2026-12-11 must be reported by Friday 2026-12-18 (no holidays). -/
example : changeReportDeadline [] ⟨2026, 12, 11⟩ = ⟨2026, 12, 18⟩ := by decide +kernel

/-! ## Art. 18 — decision principles -/

/-- Source: DL 85/2020 [decreto] art. 18 n.º 2 (vigor 2026-02-06). All decisions within four months after the
applicant has supplied all relevant information. -/
def generalDecisionDeadline (allInfo : Date) : Date := addMonths allInfo 4

/-- Art. 18 n.º 2 and art. 10 n.º 8 fix the same deadline for every date. -/
theorem decision_deadlines_agree (t : Date) : generalDecisionDeadline t = certDecisionDeadline t := rfl

/-! ## Art. 19 — annual report -/

/-- Source: DL 85/2020 [decreto] art. 19 n.º 1 (vigor 1900-01-01). The report on year `y - 1` is sent to the Agency
by 30 September of year `y`. -/
def annualReportOnTime (reportYear : Nat) (sent : Date) : Bool := sent ≤ ⟨reportYear + 1, 9, 30⟩

/-! ## Art. 21 — administrative offences -/

/-- Offence classes of art. 21. -/
inductive OffenceClass | muitoGrave | grave | leve
  deriving DecidableEq, Repr

/-- The offences listed in art. 21. -/
inductive Offence
  | breachArt9            -- n.º 1 a)
  | noSafetyCertificate   -- n.º 1 b)
  | noSafetyAuthorisation -- n.º 1 c)
  | managerNoChangeReport -- n.º 1 d) (art. 12 n.º 6)
  | trainingBodies        -- n.º 1 e)
  | ermDuties             -- n.º 1 f)
  | ermNotCertified       -- n.º 1 g)
  | safetyFramework       -- n.º 1 h)
  | bindingInstructions   -- n.º 1 i)
  | obstructInspection    -- n.º 1 j)
  | lateCertRenewal       -- n.º 3 a) (art. 10 n.º 39)
  | lateAuthRenewal       -- n.º 3 b) (art. 12 n.º 16)
  | noNewOperationsNotice -- n.º 5 (art. 17 n.º 3)
  deriving DecidableEq, Repr

/-- Source: DL 85/2020 [decreto] art. 21 n.º 1, 3 e 5 (vigor 2026-02-06). Classification of each offence. -/
def classify : Offence → OffenceClass
  | .lateCertRenewal | .lateAuthRenewal => .grave
  | .noNewOperationsNotice => .leve
  | _ => .muitoGrave

/-- Source: DL 85/2020 [decreto] art. 21 n.º 2, 4 e 5 (vigor 2026-02-06). Coima frame (min, max) in cents:
muito grave 100 000-500 000 €, grave 50 000-250 000 €, leve 1 000-5 000 €. -/
def baseFrame : OffenceClass → Cents × Cents
  | .muitoGrave => (10000000, 50000000)
  | .grave => (5000000, 25000000)
  | .leve => (100000, 500000)

/-- Source: DL 85/2020 [decreto] art. 21 n.º 6 (vigor 2026-02-06). Attempt and negligence are punishable, with both
limits halved. -/
def coimaFrame (c : OffenceClass) (attemptOrNegligence : Bool) : Cents × Cents :=
  let f := baseFrame c
  if attemptOrNegligence then (f.1 / 2, f.2 / 2) else f

/-- Whether a coima lies in the applicable frame. -/
def coimaLawful (o : Offence) (attemptOrNegligence : Bool) (amount : Cents) : Bool :=
  let f := coimaFrame (classify o) attemptOrNegligence
  decide (f.1 ≤ amount) && decide (amount ≤ f.2)

/-- Grave and muito grave frames overlap on 100 000-250 000 €. -/
theorem grave_muitoGrave_overlap (x : Cents) (h1 : 10000000 ≤ x) (h2 : x ≤ 25000000) :
    coimaLawful .lateCertRenewal false x = true ∧ coimaLawful .noSafetyCertificate false x = true := by
  simp only [coimaLawful, coimaFrame, classify, baseFrame, Bool.and_eq_true, decide_eq_true_eq,
    Bool.false_eq_true, if_false]
  simp only [Cents] at *
  omega

/-- A negligent muito grave offence has exactly the frame of a wilful grave offence. -/
theorem negligent_muitoGrave_eq_grave : coimaFrame .muitoGrave true = coimaFrame .grave false := by decide

/-- Leve stays below grave even comparing wilful leve with negligent grave. -/
theorem leve_below_grave (n1 n2 : Bool) : (coimaFrame .leve n1).2 < (coimaFrame .grave n2).1 := by
  cases n1 <;> cases n2 <;> decide

/-- Every frame is non-empty (min ≤ max), with or without halving. -/
theorem frames_nonempty (c : OffenceClass) (n : Bool) : (coimaFrame c n).1 ≤ (coimaFrame c n).2 := by
  cases c <;> cases n <;> decide

/-! ## Art. 23 — proceeds of fines -/

/-- Source: DL 85/2020 [decreto] art. 23 a) (vigor 1900-01-01). 40 % to the body that applies the fine. -/
def shareApplyingBody : Rate := 40000

/-- Source: DL 85/2020 [decreto] art. 23 b) (vigor 1900-01-01). 60 % to the State. -/
def shareState : Rate := 60000

/-- The two shares exhaust the proceeds exactly, for every amount. -/
theorem shares_exhaust (x : Cents) :
    scaled x shareApplyingBody + scaled x shareState = scaled x 100000 := by
  unfold scaled shareApplyingBody shareState
  simp only [Cents, Rate] at *
  omega

end Law.Acts.DL_85_2020.P007
