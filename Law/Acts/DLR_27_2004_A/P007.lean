import Law.Common
import Law.Coimas.Frames

/-!
# DLR 27/2004/A (Azores): archaeological heritage, articles 11, 12, 15, 23, 24, 28, 29, 30, 32, 35

## Articles formalized
* 11: emergency archaeological works: the request 48 hours before the start; the other documents may come after
  the start, within the agreed period; acceptance turns on two judgment facts.
* 12: final report and deposit of finds for category C and D works (art. 5 c) and d)): 12 months after the end
  of fieldwork, extendable for urban archaeology up to two years.
* 15: suspension grounds (a) or (b); mandatory cancellation unless the holder shows within 15 working days that
  the ground does not exist or was overcome.
* 23: chance finds during works: immediate suspension and communication, suspension until continuation is
  authorised, decision 10 days from receipt of the auto, embargo when works are not suspended or continue.
* 24: chance finds: communication within 48 hours, forwarding within 24 (or at most 48) hours, notice to the
  entities with jurisdiction within 24 hours, loss of the finder's rights unless "motivo justificado".
* 28: reward: half the financial value (n.º 1); for a coherent archaeological context, caps by level (n.º 4).
* 29: financial valuation 30 days after the technical evaluation, extendable "até noventa dias"; communication
  to the finder within 15 days.
* 30: arbitral commission: request within 10 days of notification, department's arbitrator within 10 more
  days, three members, chair by agreement or else the rules of Lei 63/2011.
* 32: proposal of the plano de pormenor de salvaguarda within three years of the park's creation; the three
  eligibility conditions for a visitable park.
* 35: coima frames per offence and type of offender, doubled limits for recidivism; compared with the RGCO
  default frame (DL 433/1982 art. 17, imported from `Law.Coimas.Frames`).

## Modelling choices and readings
* These also refuse an act dated before the event that starts the period: `decisionTimely`,
  `findReportedOnTime`, `forwardedOnTime`, `jurisdictionNoticeOnTime`, `valueCommunicatedOnTime`,
  `arbitrationRequestTimely`, `deptArbitratorTimely` and `planProposalTimely`.
* Time is a `Nat` count in the unit the article uses (hours, days, working days, months). The act does not say
  how its "dias" are counted; no counting rule (calendar vs working days) is imposed here.
* 11 n.º 1: "no prazo de quarenta e oito horas antes do início" is read as "at least 48 hours before".
* 12: the 12-month and 2-year limits are counted in whole months after the end of fieldwork; an urban extension
  granted to `m` months is clamped to [12, 24].
* 28 n.º 2/4: the article does not say whether the context reward is still "metade do valor" with a cap
  (reading A, `contextRewardHalfCapped`) or any amount up to the cap (reading B, `contextRewardAdmissible`).
  The heading of n.º 4 says "entre os seguintes limites" but only upper limits are given; the lower limit is 0.
  `cap_derogates_half` shows the cap binds exactly when the value exceeds twice the cap.
* 29 n.º 2: "o prazo pode ser prorrogado até noventa dias" is read as a total of 90 days (A) or 30 + 90 (B);
  `valuation_readings_differ`.
* 35: amounts in cents (`Nat`, as in `Law.Coimas.Frames`). n.º 2 doubles both limits. Art. 35 does not provide
  for negligence; under RGCO art. 8 n.º 1 ("Só é punível o facto praticado com dolo ou, nos casos especialmente
  previstos na lei, com negligência") negligence is then punishable only if another provision says so, so the halving of RGCO art. 17 n.º 4 is not modelled
  (halving would otherwise fall below the minimum in a) legal, c) natural and c) legal).
* 35 d): a single frame "(euro) 3000 a (euro) 30 000 ... conforme seja praticada por pessoa singular ou coletiva,
  respetivamente" is read literally: the same frame for both.

## Findings
* Art. 35 n.º 1 d) punishes the breach of art. 33 n.º 1 with a single frame, «De (euro) 3000 a
  (euro) 30 000 [...] conforme seja praticada por pessoa singular ou coletiva, respetivamente».
  «Respetivamente» asks for two frames, as in the other four alíneas, and in no reading is there a
  second term. Only this defect of the wording is claimed. That a legal person would pay less for
  the absolute prohibitions of art. 33 n.º 1 than for the conditional ones of n.º 2 is not: it holds
  only if the single frame is also that of legal persons (`legal_person_order_33_if_single_frame`;
  for natural persons, `natural_person_order_33`).

## Notes (not findings)
* 24 n.º 4 excuses late communication for the loss of rights ("Salvo motivo justificado"), while art. 35 b)
  punishes any violation of 24 n.º 1; the general rules on culpa govern the coima, so this is not a conflict.
* Several legal-person maxima in art. 35 exceed the RGCO default (44 891,81 euro) and several natural-person
  maxima exceed 3 740,98 euro (`exceeds_rgco_defaults`); RGCO art. 17 applies only "Se o contrário não resultar
  de lei", so this is permitted.
* 23 n.º 3 sets a 10-day decision period but no effect of silence; n.º 2 keeps works suspended until authorised
  (`silence_does_not_authorise`).

## Left out
Organisational parts: who evaluates (11 n.º 2, 23 n.º 4), the arbitrators' qualifications (30 n.º 2), the
definition and objectives of parks and their creation by decreto regulamentar regional (32 n.º 1-3, 5), the
classification procedure in 28 n.º 3 (only its three levels are used).
-/

namespace Law.Acts.DLR_27_2004_A.P007

open Law
open Law.Coimas (rgcoMaxNat rgcoMaxLeg)

/-! ## Article 11 -/

/-- Source: DLR 27/2004/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). The emergency-works request is on time if
filed at least 48 hours before the start of the works (hours). -/
def emergencyRequestTimely (requestHour startHour : Nat) : Bool := requestHour + 48 ≤ startHour

/-- Source: DLR 27/2004/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). The request is acceptable if the regional
directorate finds an emergency and acceptable conditions for the works (judgment inputs). -/
def emergencyRequestAccepted (emergencyExists conditionsAcceptable : Bool) : Bool :=
  emergencyExists && conditionsAcceptable

/-- Kind of document in an emergency-works file. -/
inductive DocKind | request | accompanying
  deriving DecidableEq, Repr

/-- Source: DLR 27/2004/A [corpo] art. 11 n.º 1 e 3 (vigor 1900-01-01). Timeliness of a document: the request
itself at least 48 hours before the start; any other document before the start or, after it, within the period
agreed with the technical team (`agreedLimit`). -/
def docTimely (k : DocKind) (submitted start agreedLimit : Nat) : Bool :=
  match k with
  | .request => emergencyRequestTimely submitted start
  | .accompanying => submitted ≤ start || submitted ≤ agreedLimit

/-- Only the request is bound to precede the start: an accompanying document filed after the start within the
agreed period is on time, the request never is. -/
theorem only_request_must_precede (s t a : Nat) (h : s < t) (ha : t ≤ a) :
    docTimely .accompanying t s a = true ∧ docTimely .request t s a = false := by
  simp [docTimely, emergencyRequestTimely]; omega

/-! ## Article 12 -/

/-- Categories of archaeological works (art. 5 a)-d)). -/
inductive Category | A | B | C | D
  deriving DecidableEq, Repr

/-- Source: DLR 27/2004/A [corpo] art. 12 n.º 1 e 2 (vigor 1900-01-01). Maximum months after the end of
fieldwork for the final report and deposit of finds: only for categories C and D (art. 5 c) and d)); 12 months,
or for urban archaeology the extension granted (`extendedTo`), clamped to [12, 24]. `none`: article not
applicable. -/
def reportLimitMonths (c : Category) (urban : Bool) (extendedTo : Option Nat) : Option Nat :=
  match c with
  | .C | .D =>
    match urban, extendedTo with
    | true, some m => some (min (max m 12) 24)
    | _, _ => some 12
  | _ => none

/-- Source: DLR 27/2004/A [corpo] art. 12 n.º 1 e 2 (vigor 1900-01-01). Delivery `monthsAfter` months after the
end of fieldwork is on time. -/
def reportTimely (c : Category) (urban : Bool) (extendedTo : Option Nat) (monthsAfter : Nat) : Bool :=
  match reportLimitMonths c urban extendedTo with
  | some l => monthsAfter ≤ l
  | none => true

/-- The limit is between 12 and 24 months, and non-urban works never get more than 12. -/
theorem report_limit_bounds (c : Category) (u : Bool) (e : Option Nat) (l : Nat)
    (h : reportLimitMonths c u e = some l) : 12 ≤ l ∧ l ≤ 24 ∧ (u = false → l = 12) := by
  cases c <;> cases u <;> cases e <;> simp [reportLimitMonths] at h <;> subst h <;> simp <;> omega

/-! ## Article 15 -/

/-- Source: DLR 27/2004/A [corpo] art. 15 n.º 1 a) e b) (vigor 1900-01-01). Suspension is possible if works
breach the act, the authorisation or technical rules (a), or need special means the holder lacks (b). -/
def maySuspend (breach needsSpecialMeans : Bool) : Bool := breach || needsSpecialMeans

/-- Source: DLR 27/2004/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). The authorisation is cancelled if, once
suspended, the holder does not show within 15 working days that the ground does not exist or was overcome
(`shownOnWorkingDay`: working day of the showing, counted from suspension). -/
def cancelled (suspended : Bool) (shownOnWorkingDay : Option Nat) : Bool :=
  suspended && match shownOnWorkingDay with
    | some d => decide (15 < d)
    | none => true

/-- Cliff: a showing on working day 15 saves the authorisation, on day 16 it is cancelled; without suspension
there is never cancellation. -/
theorem cancel_cliff (w : Option Nat) :
    cancelled true (some 15) = false ∧ cancelled true (some 16) = true ∧ cancelled false w = false := by
  simp [cancelled]

/-! ## Article 23 -/

/-- Source: DLR 27/2004/A [corpo] art. 23 n.º 1 e 2 (vigor 2018-05-17). Works may go on only if no
archaeological goods were found or continuation was authorised. -/
def mayContinue (found authorised : Bool) : Bool := !found || authorised

/-- Source: DLR 27/2004/A [corpo] art. 23 n.º 3 (vigor 2018-05-17). The decision on continuation is due within
10 days of receipt of the auto de achado. -/
def decisionTimely (receiptDay decisionDay : Nat) : Bool :=
  decide (receiptDay ≤ decisionDay ∧ decisionDay ≤ receiptDay + 10)

/-- Source: DLR 27/2004/A [corpo] art. 23 n.º 5 (vigor 2018-05-17). The department may order an administrative
embargo when, after a find, works were not suspended or continued without authorisation. -/
def embargoAvailable (found suspended continued authorised : Bool) : Bool :=
  found && (!suspended || (continued && !authorised))

/-- The 10-day period has no tacit effect: a late (or absent) decision never authorises continuation. -/
theorem silence_does_not_authorise (r d : Nat) (_h : decisionTimely r d = false) :
    mayContinue true false = false := rfl

/-- Continuing after a find without authorisation always opens the embargo. -/
theorem unauthorised_continuation_embargo (s : Bool) :
    embargoAvailable true s true false = true := by cases s <;> rfl

/-! ## Article 24 -/

/-- Source: DLR 27/2004/A [corpo] art. 24 n.º 1 (vigor 1900-01-01). The finder communicates within 48 hours of the
find (hours). -/
def findReportedOnTime (findHour reportHour : Nat) : Bool :=
  decide (findHour ≤ reportHour ∧ reportHour ≤ findHour + 48)

/-- Source: DLR 27/2004/A [corpo] art. 24 n.º 2 (vigor 1900-01-01). A police, maritime or customs authority
forwards the auto within 24 hours, or within 48 hours where immediate communication is not possible. -/
def forwardedOnTime (receivedHour forwardHour : Nat) (immediatePossible : Bool) : Bool :=
  decide (receivedHour ≤ forwardHour ∧
    forwardHour ≤ receivedHour + (if immediatePossible then 24 else 48))

/-- Source: DLR 27/2004/A [corpo] art. 24 n.º 3 (vigor 1900-01-01). When the find is reported directly to the
department, it informs the entities with jurisdiction within 24 hours. -/
def jurisdictionNoticeOnTime (receivedHour noticeHour : Nat) : Bool :=
  decide (receivedHour ≤ noticeHour ∧ noticeHour ≤ receivedHour + 24)

/-- Source: DLR 27/2004/A [corpo] art. 24 n.º 4 (vigor 1900-01-01). The finder keeps the finder's rights if
the find was reported within 48 hours, or the failure has a "motivo justificado" (judgment input). -/
def finderKeepsRights (findHour : Nat) (reportHour : Option Nat) (justified : Bool) : Bool :=
  justified || match reportHour with
    | some r => findReportedOnTime findHour r
    | none => false

/-- Worst case for a find reported via an authority that cannot communicate at once: 96 hours from the find to
the department. -/
theorem authority_path_max (f r w : Nat) (h1 : findReportedOnTime f r = true)
    (h2 : forwardedOnTime r w false = true) : w ≤ f + 96 := by
  simp [findReportedOnTime, forwardedOnTime] at h1 h2; omega

/-! ## Article 28 -/

/-- Levels of a coherent archaeological context (n.º 3). -/
inductive Level | l1 | l2 | l3
  deriving DecidableEq, Repr

/-- Source: DLR 27/2004/A [corpo] art. 28 n.º 1 (vigor 1900-01-01). Reward for a chance find: half of the value
from the financial valuation (cents, floored). -/
def rewardHalf (value : Nat) : Nat := value / 2

/-- Source: DLR 27/2004/A [corpo] art. 28 n.º 4 (vigor 1900-01-01). Reward caps for a coherent context, in cents:
level 1 up to 25 000 euro, level 2 up to 15 000, level 3 up to 5 000. -/
def contextCap : Level → Nat
  | .l1 => 2500000
  | .l2 => 1500000
  | .l3 => 500000

/-- Source: DLR 27/2004/A [corpo] art. 28 n.º 2 e 4 (vigor 1900-01-01). Reading B: any reward up to the cap. -/
def contextRewardAdmissible (l : Level) (r : Nat) : Bool := r ≤ contextCap l

/-- Source: DLR 27/2004/A [corpo] art. 28 n.º 1, 2 e 4 (vigor 1900-01-01). Reading A: half the heritage value,
capped by level. -/
def contextRewardHalfCapped (l : Level) (value : Nat) : Nat := min (rewardHalf value) (contextCap l)

/-- The caps are strictly ordered by relevance. -/
theorem caps_ordered : contextCap .l3 < contextCap .l2 ∧ contextCap .l2 < contextCap .l1 := by decide

/-- Under reading A the cap displaces n.º 1's "metade" exactly when the value exceeds twice the cap (up to the
floor of the halving). -/
theorem cap_derogates_half (l : Level) (v : Nat) :
    contextRewardHalfCapped l v < rewardHalf v ↔ 2 * contextCap l + 1 < v := by
  unfold contextRewardHalfCapped rewardHalf
  cases l <;> simp [contextCap] <;> omega

/-- Reading A always satisfies reading B. -/
theorem readingA_admissible (l : Level) (v : Nat) :
    contextRewardAdmissible l (contextRewardHalfCapped l v) = true := by
  simp [contextRewardAdmissible, contextRewardHalfCapped, Nat.min_le_right]

/-! ## Article 29 -/

/-- Source: DLR 27/2004/A [corpo] art. 29 n.º 1 e 2 (vigor 1900-01-01). Reading A: days after the technical
evaluation for the financial valuation: 30, or in total up to 90 in case of special difficulty. -/
def valuationLimitA (special : Bool) : Nat := if special then 90 else 30

/-- Source: DLR 27/2004/A [corpo] art. 29 n.º 1 e 2 (vigor 1900-01-01). Reading B: the extension adds up to 90
days to the 30. -/
def valuationLimitB (special : Bool) : Nat := if special then 30 + 90 else 30

/-- Source: DLR 27/2004/A [corpo] art. 29 n.º 3 (vigor 1900-01-01). The value is communicated to the finder
within 15 days of the financial valuation. -/
def valueCommunicatedOnTime (valuationDay commDay : Nat) : Bool :=
  decide (valuationDay ≤ commDay ∧ commDay ≤ valuationDay + 15)

/-- The readings differ by 30 days, and only in the special-difficulty case. -/
theorem valuation_readings_differ (s : Bool) :
    valuationLimitB s = valuationLimitA s + (if s then 30 else 0) := by cases s <;> rfl

/-- Latest communication of the value after the technical evaluation under reading A: 105 days. -/
theorem latest_communication_A (t v c : Nat) (hv : v ≤ t + valuationLimitA true)
    (hc : valueCommunicatedOnTime v c = true) : c ≤ t + 105 := by
  simp [valuationLimitA, valueCommunicatedOnTime] at hv hc; omega

/-! ## Article 30 -/

/-- Source: DLR 27/2004/A [corpo] art. 30 n.º 1 (vigor 1900-01-01). The finder's request for an arbitral
commission is due within 10 days of notification of the valuation. -/
def arbitrationRequestTimely (notifDay requestDay : Nat) : Bool :=
  decide (notifDay ≤ requestDay ∧ requestDay ≤ notifDay + 10)

/-- Source: DLR 27/2004/A [corpo] art. 30 n.º 3 (vigor 1900-01-01). The department names its arbitrator within
10 days of the request (the finder names theirs in the request). -/
def deptArbitratorTimely (requestDay namingDay : Nat) : Bool :=
  decide (requestDay ≤ namingDay ∧ namingDay ≤ requestDay + 10)

/-- How the chair of the commission is chosen. -/
inductive ChairChoice | byAgreement | lei63_2011
  deriving DecidableEq, Repr

/-- Source: DLR 27/2004/A [corpo] art. 30 n.º 2 e 4 (vigor 1900-01-01). Three members: one per party and a chair
chosen by agreement of the two arbitrators, or failing agreement under the rules of Lei 63/2011. -/
def chairChoice (agreed : Bool) : ChairChoice := if agreed then .byAgreement else .lei63_2011

/-- Source: DLR 27/2004/A [corpo] art. 30 n.º 2 (vigor 1900-01-01). Number of members of the commission. -/
def commissionSize : Nat := 3

/-- Both party arbitrators are in place at the latest 20 days after notification. -/
theorem arbitrators_by_day_20 (n r k : Nat) (h1 : arbitrationRequestTimely n r = true)
    (h2 : deptArbitratorTimely r k = true) : k ≤ n + 20 := by
  simp [arbitrationRequestTimely, deptArbitratorTimely] at h1 h2; omega

/-! ## Article 32 -/

/-- Source: DLR 27/2004/A [corpo] art. 32 n.º 4 (vigor 2018-05-17). The plano de pormenor de salvaguarda is
proposed within three years of the creation of the park (same day and month, three years later). -/
def planProposalTimely (created proposed : Date) : Bool :=
  decide (created ≤ proposed) && decide (proposed ≤ ⟨created.y + 3, created.m, created.d⟩)

/-- Source: DLR 27/2004/A [corpo] art. 32 n.º 6 a)-c) (vigor 2018-05-17). Eligibility of a visitable park: relative
archaeological value, low sensitivity to visits and good geophysical conditions (judgment inputs, cumulative). -/
def visitableEligible (relativeValue lowSensitivity safeConditions : Bool) : Bool :=
  relativeValue && lowSensitivity && safeConditions

/-! ## Article 35 -/

/-- Offences punished in art. 35 n.º 1. -/
inductive Offence
  | art26n3        -- a) alienation, alteration or export during technical evaluation
  | art24n1        -- b) failure to report a chance find
  | art4n2_art23n1 -- c) prospection without authorisation; no suspension/communication of a find
  | art33n1        -- d) absolutely prohibited activities in a park
  | art33n2        -- e) conditionally prohibited activities without authorisation
  deriving DecidableEq, Repr

/-- Type of offender. -/
inductive Person | natural | legal
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DLR 27/2004/A [corpo] art. 35 n.º 1 a)-e) (vigor 2018-05-17). Coima frame per offence and offender
(cents); d) has one frame for both. -/
def frame35 : Offence → Person → Frame
  | .art26n3, .natural => ⟨200000, 400000⟩
  | .art26n3, .legal => ⟨2500000, 4500000⟩
  | .art24n1, .natural => ⟨200000, 500000⟩
  | .art24n1, .legal => ⟨800000, 5000000⟩
  | .art4n2_art23n1, .natural => ⟨300000, 500000⟩
  | .art4n2_art23n1, .legal => ⟨3000000, 5000000⟩
  | .art33n1, _ => ⟨300000, 3000000⟩
  | .art33n2, .natural => ⟨50000, 150000⟩
  | .art33n2, .legal => ⟨500000, 5000000⟩

/-- Source: DLR 27/2004/A [corpo] art. 35 n.º 2 (vigor 2018-05-17). Recidivism doubles both limits. -/
def frameApplicable (o : Offence) (p : Person) (recidivist : Bool) : Frame :=
  let f := frame35 o p
  if recidivist then ⟨2 * f.lo, 2 * f.hi⟩ else f

/-- Every frame is well formed, also when doubled. -/
theorem frames_wellformed (o : Offence) (p : Person) (r : Bool) :
    (frameApplicable o p r).lo ≤ (frameApplicable o p r).hi := by
  cases o <;> cases p <;> cases r <;> decide

/-- With the single frame of art. 35 n.º 1 d) applied to legal persons too, as `frame35` does, it is
below the frame of art. 33 n.º 2 at both ends. The finding is only the missing second frame that
«respetivamente» asks for, not this order. -/
theorem legal_person_order_33_if_single_frame :
    (frame35 .art33n1 .legal).lo < (frame35 .art33n2 .legal).lo ∧
    (frame35 .art33n1 .legal).hi < (frame35 .art33n2 .legal).hi := by decide

/-- For natural persons, whose frame art. 35 n.º 1 d) does give, the absolute prohibition is the
graver one. -/
theorem natural_person_order_33 :
    (frame35 .art33n2 .natural).lo < (frame35 .art33n1 .natural).lo ∧
    (frame35 .art33n2 .natural).hi < (frame35 .art33n1 .natural).hi := by decide

/-- Every legal-person maximum except d) exceeds the RGCO default (44 891,81 euro), and every natural-person
maximum except e) exceeds 3 740,98 euro; permitted by "Se o contrário não resultar de lei". -/
theorem exceeds_rgco_defaults :
    (∀ o, o ≠ .art33n1 → rgcoMaxLeg < (frame35 o .legal).hi) ∧
    (frame35 .art33n1 .legal).hi < rgcoMaxLeg ∧
    (∀ o, o ≠ .art33n2 → rgcoMaxNat < (frame35 o .natural).hi) ∧
    (frame35 .art33n2 .natural).hi < rgcoMaxNat := by
  refine ⟨?_, by decide, ?_, by decide⟩ <;> intro o <;> cases o <;> decide

end Law.Acts.DLR_27_2004_A.P007
