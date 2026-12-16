import Law.Common
import Law.Prazos.Counting

/-!
# DL 40/2014 (sanctions regime for EMIR / OFVM; annex: central counterparties), batch 007

## Articles formalized
* decreto 10: the omitted duty survives the fine; failure to obey an injunction within the fixed period is
  punished as a muito grave contraordenação.
* decreto 11: five-year prescription of the procedure (from the practice) and of fines / accessory sanctions
  (from the day the decision becomes final).
* decreto 12: destination of the fines by imposing authority (BdP, CMVM, ISP; ISP fines split in equal parts).
* decreto 13: joint liability of the legal person for fines of the natural persons of art. 8 n.º 1 e);
  individual subsidiary liability of directors who could have opposed the infraction and did not.
* decreto 14: coima frames (grave, muito grave, the art. 7 n.º 1 a) iv) frame) and the raising of the maximum
  to the largest of triple benefit, double benefit (art. 7 n.º 2 cases), 10 % of turnover (legal persons).
* decreto 15: accessory sanctions (interdiction / inhibition up to three years from the final decision,
  publication), with the officer condition of b).
* decreto 16: suspension of the sanction: two to five years from the final decision, extinction, revocation,
  costs never suspended.
* decreto 17: public disclosure of decisions: five-year window, timing per número, measures of n.º 4 (non
  publication only for n.os 1 and 2), mandatory anonymisation of n.º 5, no search-engine indexing.
* decreto 25: entry into force 30 days from publication (2014-03-18).
* anexo 4 n.º 2: holdings not counted in qualifying holdings (one-year resale, 5 % market maker, custodian).
* anexo 5: communication within 15 days. anexo 8: disclosure of holders of more than 2 % until the fifth day
  before the general meeting. anexo 10: 15-day communication, 30-day opposition period, no start of functions
  before it elapses. anexo 11 n.º 4: 15 days. anexo 15: CMVM regulation within 90 days.

## Modelling choices and readings
* Money in cents (`Cents`), 10 % as `Rate` 10000 (milli-percent), 5 % / 2 % likewise. Days are day numbers
  (`Date.toDays`); a period of `k` days from day `s` ends on `s + k`. Year periods use `Law.Prazos.addMonths`
  (12·n months). Transfer of an end falling on a holiday, and suspension / interruption of prescription (RGCO),
  are not modelled.
* 14 n.º 4 "elevado ao maior dos seguintes valores, sempre que determináveis": the raised maximum is the largest
  of the base maximum and the determinable values (`Option`); the base maximum is never lowered.
* 14 n.º 3 is read as a special frame displacing n.º 2 for the art. 7 n.º 1 a) iv) offence (a `Bool` input).
* 16 n.º 6 a) ("finalidades … não podem … ser alcançadas") and similar judgments are `Bool` inputs.
* 17 n.º 4 grounds ("afetar gravemente os mercados", etc.) and the c) insufficiency judgment are `Bool` inputs.
* anexo 10 n.º 5 "antes de decorrido o prazo": functions may start on the day after the 30th day.
* decreto 25: "30 dias a contar da data da sua publicação" read as publication day + 30 (2014-04-17).

## Findings
None.

## Notes (not findings)
* 14 n.º 4 b) is never decisive: since a) (triple of the benefit) applies to every offence, including those of
  art. 7 n.º 2, and the maximum is raised to the *largest* value, the double of b) can never exceed a):
  `double_benefit_never_decisive`. Presumably b) was meant as a lower cap for art. 7 n.º 2, but read literally it
  is a dead clause that changes nothing.
* 14 n.º 3 differs from n.º 2 only for legal persons: for natural persons both frames are 5 000 to 5 000 000 EUR
  (`n3_singular_same_as_n2`).
* anexo 10: when the intention of designation is communicated beforehand (n.º 2), the 30 days may elapse before
  the designation, so functions can start at once (`intent_route_allows_immediate_start`).
* decreto 12 c): the equal split of ISP fines is exact to the cent only for even amounts; we give the odd cent to
  the FAT (the text says nothing on rounding).

## Left out
anexo 4 n.os 1, 3-5 (cross-references to the CVM, regulation-making, opinions), anexo 10 n.os 4, 6, 7 (notice of
opposition, validity of acts, supervening loss of requirements with a CMVM-fixed period), anexo 11 n.os 1-3 (content
of the code of conduct): they carry no computable rule.
-/

namespace Law.Acts.DL_40_2014.P007

open Law

/-! ## Art. 10 — omitted duty and injunction -/

/-- Source: DL 40/2014 [decreto] art. 10 n.º 1 (vigor 1900-01-01). After the fine is paid the infractor must
still perform the omitted duty iff the offence consists of an omission and performance is still possible. -/
def dutyStillOwed (offenceIsOmission performanceStillPossible : Bool) (finePaid : Bool) : Bool :=
  let _ := finePaid
  offenceIsOmission && performanceStillPossible

/-- Severity classes of the contraordenações. -/
inductive Severity | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 40/2014 [decreto] art. 10 n.os 2-3 (vigor 1900-01-01). An injunction to perform the omitted duty
with a deadline day; if the duty is not performed by the deadline (`performedOn = none` or later), the infractor
incurs the sanction of the muito grave contraordenações. -/
def injunctionBreachSeverity (deadline : Nat) (performedOn : Option Nat) : Option Severity :=
  match performedOn with
  | some d => if d ≤ deadline then none else some .muitoGrave
  | none => some .muitoGrave

theorem fine_does_not_discharge (o p a b : Bool) : dutyStillOwed o p a = dutyStillOwed o p b := rfl

/-! ## Art. 11 — prescription -/

/-- Source: DL 40/2014 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Last day of the five-year prescription period
of the procedure, counted from the date of practice. -/
def procedurePrescriptionEnd (practice : Date) : Date := Prazos.addMonths practice 60

/-- Source: DL 40/2014 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Last day of the five-year prescription of
fines and accessory sanctions, counted from the day the administrative decision becomes final or the judicial
decision becomes res judicata. -/
def sanctionPrescriptionEnd (finalDecision : Date) : Date := Prazos.addMonths finalDecision 60

/-- Prescribed on `today` iff the period has fully run (no suspension / interruption modelled). -/
def prescribed (endDay today : Date) : Bool := decide (endDay < today)

example : procedurePrescriptionEnd ⟨2020, 2, 29⟩ = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 12 — destination of the fines -/

inductive Authority | bancoDePortugal | cmvm | isp
  deriving DecidableEq, Repr

/-- Shares of the proceeds (cents): FGD, SII, FGA, FAT. -/
structure Destination where
  fgd : Cents
  sii : Cents
  fga : Cents
  fat : Cents
  deriving DecidableEq, Repr

/-- Source: DL 40/2014 [decreto] art. 12 a), b), c) (vigor 1900-01-01). Proceeds go to the Fundo de Garantia de
Depósitos (BdP fines), the Sistema de Indemnização aos Investidores (CMVM fines), or in equal parts to the Fundo
de Garantia Automóvel and the Fundo de Acidentes de Trabalho (ISP fines), whatever the stage at which the
decision becomes final. Odd cent to the FAT (not in the text). -/
def destination (a : Authority) (amount : Cents) : Destination :=
  match a with
  | .bancoDePortugal => ⟨amount, 0, 0, 0⟩
  | .cmvm => ⟨0, amount, 0, 0⟩
  | .isp => ⟨0, 0, amount / 2, amount - amount / 2⟩

theorem destination_total (a : Authority) (x : Int) :
    let d := destination a x; d.fgd + d.sii + d.fga + d.fat = x := by
  intro d; cases a <;> simp only [d, destination] <;> (try unfold Cents at *) <;> omega

theorem isp_split_equal_within_cent (x : Int) :
    let d := destination .isp x; d.fga ≤ d.fat ∧ d.fat ≤ d.fga + 1 := by
  intro d; simp only [d, destination]; unfold Cents at *; omega

/-! ## Art. 13 — liability for payment -/

/-- Source: DL 40/2014 [decreto] art. 13 n.º 1 (vigor 2025-01-11). The legal person answers jointly
(solidariamente) for fines and costs of a convicted natural person of art. 8 n.º 1 e) (member of its bodies,
manager, director, head, or representative). -/
def legalPersonJointlyLiable (convictedIsArt8_1e : Bool) : Bool := convictedIsArt8_1e

/-- Source: DL 40/2014 [decreto] art. 13 n.º 2 (vigor 2025-01-11). A member of the management body answers
individually and subsidiarily for the legal person's fine and costs iff he could have opposed the infraction
and did not; dissolution or liquidation of the legal person at the date of conviction is irrelevant. -/
def directorSubsidiarilyLiable (couldOppose opposed : Bool) (dissolvedOrInLiquidation : Bool) : Bool :=
  let _ := dissolvedOrInLiquidation
  couldOppose && !opposed

/-! ## Art. 14 — coimas -/

inductive Person | coletiva | singular
  deriving DecidableEq, Repr

/-- Euro to cents. -/
def eur (x : Int) : Cents := x * 100

/-- Source: DL 40/2014 [decreto] art. 14 n.os 1, 2, 3 (vigor 2025-01-11). Base frame (min, max) in cents:
grave 2 500-2 500 000 (coletiva) / 1 500-1 500 000 (singular); muito grave 10 000-10 000 000 / 5 000-5 000 000;
the muito grave offence of art. 7 n.º 1 a) iv) 15 000-15 000 000 / 5 000-5 000 000. -/
def baseFrame (s : Severity) (p : Person) (art7_1_a_iv : Bool) : Cents × Cents :=
  match s, p, art7_1_a_iv with
  | .grave, .coletiva, _ => (eur 2500, eur 2500000)
  | .grave, .singular, _ => (eur 1500, eur 1500000)
  | .muitoGrave, .coletiva, false => (eur 10000, eur 10000000)
  | .muitoGrave, .singular, false => (eur 5000, eur 5000000)
  | .muitoGrave, .coletiva, true => (eur 15000, eur 15000000)
  | .muitoGrave, .singular, true => (eur 5000, eur 5000000)

def optMax (a : Int) : Option Int → Int
  | some b => max a b
  | none => a

/-- Source: DL 40/2014 [decreto] art. 14 n.º 4 a), b), c) (vigor 2025-01-11). The maximum is raised to the
largest of: triple the economic benefit (incl. avoided losses); for art. 7 n.º 2 offences, double the benefit;
for legal persons, 10 % of turnover per the last approved individual (or consolidated) accounts. Only
determinable values (`some`) count. -/
def raisedMax (base : Cents) (p : Person) (art7_2 : Bool) (benefit turnover : Option Cents) : Cents :=
  let m1 := optMax base (benefit.map (3 * ·))
  let m2 := if art7_2 then optMax m1 (benefit.map (2 * ·)) else m1
  match p with
  | .coletiva => optMax m2 (turnover.map (fun t => t * 10000 / 100000))
  | .singular => m2

/-- The applicable frame of art. 14. -/
def frame (s : Severity) (p : Person) (art7_1_a_iv art7_2 : Bool) (benefit turnover : Option Cents) :
    Cents × Cents :=
  let b := baseFrame s p art7_1_a_iv
  (b.1, raisedMax b.2 p art7_2 benefit turnover)

theorem base_min_lt_max (s : Severity) (p : Person) (iv : Bool) :
    (baseFrame s p iv).1 < (baseFrame s p iv).2 := by
  cases s <;> cases p <;> cases iv <;> decide

theorem raised_ge_base (base : Int) (p : Person) (r : Bool) (b t : Option Int) :
    base ≤ raisedMax base p r b t := by
  cases b <;> cases t <;> cases p <;> cases r <;>
    simp only [raisedMax, optMax, Option.map, if_true, if_false, Bool.false_eq_true] <;>
    (try unfold Cents at *) <;> omega

/-- 14 n.º 4 b) never changes the result: triple benefit always dominates double benefit. -/
theorem double_benefit_never_decisive (base : Int) (p : Person) (b : Int) (hb : 0 ≤ b) (t : Option Int) :
    raisedMax base p true (some b) t = raisedMax base p false (some b) t := by
  cases t <;> cases p <;>
    simp only [raisedMax, optMax, Option.map, if_true, if_false, Bool.false_eq_true] <;>
    (try unfold Cents at *) <;> omega

theorem n3_singular_same_as_n2 : baseFrame .muitoGrave .singular true = baseFrame .muitoGrave .singular false :=
  rfl

theorem muito_grave_dominates_grave (p : Person) (iv : Bool) :
    (baseFrame .grave p false).1 < (baseFrame .muitoGrave p iv).1 ∧
    (baseFrame .grave p false).2 < (baseFrame .muitoGrave p iv).2 := by
  cases p <;> cases iv <;> decide

/-! ## Art. 15 — accessory sanctions -/

inductive Accessory
  | interdiction (years : Nat)
  | inhibition (years : Nat)
  | publication

/-- Source: DL 40/2014 [decreto] art. 15 a), b), c) (vigor 2018-08-01). Accessory sanction admissible jointly
with a fine for an offence of arts. 6 or 7: interdiction of the activity or inhibition from office for up to
three years from the final decision (inhibition only if the infractor is a member of the bodies, holds a
management/direction post or represents the legal person), or publication at the infractor's expense. Gravity
and fault (`justified`) are a judgment input. -/
def accessoryAdmissible (a : Accessory) (offenceArt6or7 justified isOfficer : Bool) : Bool :=
  offenceArt6or7 && justified &&
  match a with
  | .interdiction y => decide (y ≤ 3)
  | .inhibition y => decide (y ≤ 3) && isOfficer
  | .publication => true

/-- Source: DL 40/2014 [decreto] art. 15 a), b) (vigor 2018-08-01). End of interdiction / inhibition of
`years` years counted from the final decision. -/
def accessoryEnd (finalDecision : Date) (years : Nat) : Date := Prazos.addMonths finalDecision (12 * years)

/-! ## Art. 16 — suspension of the sanction -/

/-- Source: DL 40/2014 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Suspension period between two and five
years. -/
def validSuspensionYears (y : Nat) : Bool := decide (2 ≤ y ∧ y ≤ 5)

/-- Source: DL 40/2014 [decreto] art. 16 n.º 3 (vigor 1900-01-01). End of suspension, counted from the day the
decision becomes final / res judicata. -/
def suspensionEnd (finalDecision : Date) (y : Nat) : Date := Prazos.addMonths finalDecision (12 * y)

inductive SuspensionOutcome | running | revoked | extinguished
  deriving DecidableEq, Repr

/-- Source: DL 40/2014 [decreto] art. 16 n.os 5-6 (vigor 1900-01-01). During the period the suspension is
revoked if its aims prove unattainable (a), conditions are breached (b) or a new contraordenação of this
decree-law is committed (c); once the period elapses without (b) or (c) the sanction is extinguished. -/
def suspensionOutcome (periodElapsed aimsUnattainable breachedConditions newOffence : Bool) :
    SuspensionOutcome :=
  if aimsUnattainable || breachedConditions || newOffence then .revoked
  else if periodElapsed then .extinguished else .running

/-- Source: DL 40/2014 [decreto] art. 16 n.os 1, 4 (vigor 1900-01-01). Amount payable now: the unsuspended part
of the fine plus the costs, which are never suspended. -/
def payableNow (fine costs suspendedPart : Cents) : Cents := (fine - min suspendedPart fine) + costs

theorem costs_never_suspended (f c s : Int) : c ≤ payableNow f c s := by
  simp [payableNow]; omega

theorem new_offence_always_revokes (e a b : Bool) : suspensionOutcome e a b true = .revoked := by
  simp [suspensionOutcome]

/-! ## Art. 17 — disclosure of decisions -/

/-- Which número governs the disclosure: n.º 1 (EMIR arts. 4, 5, 7-11), n.º 2 (OFVM arts. 4, 15), n.º 3
(art. 7 n.º 2 offences). -/
inductive DiscCase | n1 | n2 | n3
  deriving DecidableEq, Repr

/-- Source: DL 40/2014 [decreto] art. 17 n.os 1, 2 (vigor 2025-01-11). Last day of the five-year disclosure
window after publication (also for n.º 2, by reference to n.º 1), regardless of judicial challenge. -/
def disclosureEnd (publication : Date) : Date := Prazos.addMonths publication 60

/-- Source: DL 40/2014 [decreto] art. 17 n.os 2, 3 (vigor 2025-01-11). Earliest disclosure day: n.º 2 immediately
after the agent is informed; n.º 3 after the challenge period has run (`challengeEnd`); n.º 1 does not fix one
(taken as the day the agent is informed). -/
def disclosureStart (c : DiscCase) (informed challengeEnd : Nat) : Nat :=
  match c with
  | .n3 => challengeEnd + 1
  | _ => informed

inductive Measure | defer | anonymise | notPublish
  deriving DecidableEq, Repr

/-- Source: DL 40/2014 [decreto] art. 17 n.º 4 a), b), c) (vigor 2025-01-11). If disclosure may seriously affect
markets, compromise an investigation or cause disproportionate harm (`ground`), the authority may defer or
anonymise; non-publication only in the n.º 1 and n.º 2 cases and only if a)/b) are insufficient. -/
def measureAllowed (c : DiscCase) (ground abInsufficient : Bool) : Measure → Bool
  | .defer => ground
  | .anonymise => ground
  | .notPublish => ground && abInsufficient && c != .n3

/-- Source: DL 40/2014 [decreto] art. 17 n.º 5 (vigor 2025-01-11). n.º 3 disclosure is mandatorily anonymised for
natural persons when a prior proportionality assessment shows publication of personal data is
disproportionate. -/
def mandatoryAnonymisation (c : DiscCase) (p : Person) (disproportionate : Bool) : Bool :=
  c == .n3 && p == .singular && disproportionate

/-- Source: DL 40/2014 [decreto] art. 17 n.º 7 (vigor 2025-01-11). Disclosed decisions may not be indexed by
search engines. -/
def indexingAllowed : Bool := false

theorem n3_never_unpublished (g i : Bool) : measureAllowed .n3 g i .notPublish = false := by
  cases g <;> cases i <;> rfl

/-! ## Art. 25 — entry into force -/

/-- Source: DL 40/2014 [decreto] art. 25 (vigor 1900-01-01). Entry into force 30 days from publication
(Diário da República of 2014-03-18). -/
def entryIntoForce : Date := Date.addDays ⟨2014, 3, 18⟩ 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2014, 4, 17⟩ := by decide

/-! ## Anexo — central counterparties -/

/-- Holding types of anexo art. 4 n.º 2. -/
inductive Holding
  /-- a) underwriting / placement with guarantee: acquisition day, resale day, whether the votes were used. -/
  | underwriting (acquired : Date) (ceded : Option Date) (votesUsed : Bool)
  /-- b) shares traded exclusively for clearing. -/
  | clearingOnly
  /-- c) market maker: share of voting rights (milli-percent), intervention / influence on price. -/
  | marketMaker (share : Rate) (intervenes : Bool)
  /-- d) custodian acting as such, having shown it votes only on written / electronic instructions. -/
  | custodian (instructionsOnlyShown : Bool)
  | other

/-- Source: DL 40/2014 [anexo] art. 4 n.º 2 a), b), c), d) (vigor 1900-01-01). Holdings not counted in the
computation of qualifying holdings in a central counterparty. -/
def excludedFromQualifying : Holding → Bool
  | .underwriting acq ceded used =>
      !used && match ceded with
        | some c => decide (c ≤ Prazos.addMonths acq 12)
        | none => false
  | .clearingOnly => true
  | .marketMaker share intervenes => decide (5000 ≤ share) && !intervenes
  | .custodian shown => shown
  | .other => false

/-- Source: DL 40/2014 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Participants communicate the acts of acquisition,
increase, disposal or reduction of a qualifying holding to the CMVM and the CCP within 15 days. -/
def holdingActCommunicationDeadline (actDay : Nat) : Nat := actDay + 15

/-- Source: DL 40/2014 [anexo] art. 8 b) (vigor 1900-01-01). Shareholders to list: holders of more than 2 % of
voting capital or of total capital (milli-percent). -/
def listedShareholder (votingShare totalShare : Rate) : Bool := decide (2000 < votingShare ∨ 2000 < totalShare)

/-- Source: DL 40/2014 [anexo] art. 8 b) (vigor 1900-01-01). Latest disclosure day of the list: the fifth day
before the general meeting. -/
def shareholderListDeadline (meetingDay : Nat) : Nat := meetingDay - 5

/-- Source: DL 40/2014 [anexo] art. 10 n.º 1 (vigor 1900-01-01). The CCP communicates a designation of members of
the management / supervisory bodies to the CMVM within 15 days. -/
def designationCommunicationDeadline (designationDay : Nat) : Nat := designationDay + 15

/-- Source: DL 40/2014 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Last day for the CMVM's opposition: 30 days
after receiving the communication of the designation or intended designation. -/
def oppositionDeadline (receivedDay : Nat) : Nat := receivedDay + 30

/-- Source: DL 40/2014 [anexo] art. 10 n.os 2, 3, 5 (vigor 1900-01-01). A member may start functions on `day`
only if designated, the communication (of designation or prior intention) was received, the opposition
period has elapsed, and the CMVM did not oppose. -/
def mayStartFunctions (designationDay day : Nat) (received : Option Nat) (opposed : Bool) : Bool :=
  match received with
  | none => false
  | some r => decide (designationDay ≤ day) && decide (oppositionDeadline r < day) && !opposed

theorem no_communication_no_start (d x : Nat) (o : Bool) : mayStartFunctions d x none o = false := rfl

/-- Communicated on or after designation: functions start at the earliest 31 days after designation. -/
theorem post_designation_wait (d r x : Nat) (hr : d ≤ r) (h : mayStartFunctions d x (some r) false = true) :
    d + 31 ≤ x := by
  simp [mayStartFunctions, oppositionDeadline] at h; omega

theorem intent_route_allows_immediate_start (d : Nat) :
    mayStartFunctions (d + 31) (d + 31) (some d) false = true := by
  simp [mayStartFunctions, oppositionDeadline]

/-- Source: DL 40/2014 [anexo] art. 11 n.º 4 (vigor 1900-01-01). The code of conduct and its amendments are
communicated to the CMVM within 15 days of approval. -/
def codeCommunicationDeadline (approvalDay : Nat) : Nat := approvalDay + 15

/-- Source: DL 40/2014 [anexo] art. 15 (vigor 1900-01-01). The CMVM regulates the listed matters within 90 days;
the start day is not stated (input, e.g. entry into force). -/
def cmvmRegulationDeadline (startDay : Nat) : Nat := startDay + 90

end Law.Acts.DL_40_2014.P007
