import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 10/2008 (acesso ao direito: participação dos profissionais forenses), batch 007

## Articles formalized
* 4 (escalas de prevenção): permanence on site only on a DGAJ request made at least one month before the
  escala, contact of the strictly necessary number, arrival within one hour of contact, several diligences.
* 6 (tacit grant): when the patrono request applies, and the two business-day period of the segurança social.
* 8-A (islands of the Regiões Autónomas): when the IGFIJ advances travel costs; economy airfare plus one hotel
  night, prolonged when the stay exceeds 24 hours.
* 8-C: 30-day period to send the receipts; failure means deduction from the compensation.
* 15 (exit from the system): restitution within 30 days of sums received for pending processes, except on
  integral substitution in a lot.
* 21 (filling of lots): successive filling, priority (larger lots, then lots, then other modalities, then the
  OA ranking), counting of escalas (only with displacement, double above six hours).
* 25 (compensation for processes): 30 % advance on the 1.ª instância value, remainder at the end, +2 UR for
  early resolution, 1 UR when the claim proves groundless, cost borne by the arguido.
* 28 (payment): IGFEJ deadline (end of the month after confirmation), early-payment thresholds (20
  interventions, or 2 years and 7; 7 per 6 months in complex actions).
* 32 (comissão de acompanhamento): composition 4 + 4 + 1.
* 34: review due 18 months after the system starts operating.
* 35 (transitional): which regime governs a request or a nomination.

## Modelling choices and readings
* Times in minutes, dates as `Date`, money in integer cents; the unidade de referência (UR) and the values of the
  Portaria 1386/2004 table are parameters (they are not in this batch). Percentages use `Rate` (milli-percent),
  divisions floor.
* 4 n.º 2: "com, pelo menos, um mês de antecedência" is counted back from the escala
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* 6: "dois dias úteis" are counted with `Law.Prazos.addC` over a business-day calendar parameter; the start is the
  day the interessado asks the segurança social.
* 8-C n.º 1 and 15 n.º 1: the 30 days are read as continuous calendar days (`Date.addDays`); 15 n.º 1 does not
  say what starts the period, read as the exit from the system.
* 8-A n.º 3: the prolonged lodging time ("estritamente necessário") is a judgment input (nights).
* 21 n.º 3: the priority is lexicographic (lot vs. not lot, then lot size), the OA ranking (n.º 2) only breaks
  ties. n.º 8 is encoded by making the count independent of a later nomination (`count_ignores_nomination`).
* 25 n.º 3: the remainder (b) is the specific compensation minus the advance paid under (a).
* 35 n.º 1: "após a sua entrada em vigor" is read strictly (requests from 2008-01-02, art. 37 n.º 1 date
  2008-01-01).

## Notes (not findings)
* 25 n.º 1 points to the values of Portaria 1386/2004, while art. 36 of this Portaria (read from the DB, flagged
  revoked there) revoked that Portaria; the remission is taken as a live parameter.
* 25 n.º 7 vs n.º 3 a): when the claim proves groundless only 1 UR is due, yet the 30 % advance has already been
  paid at the attribution of the lot; `advance_can_exceed_groundless` shows the advance exceeds 1 UR as soon as
  30 % of the value exceeds the UR. Restitution is not addressed in these articles (it may be by others), so it
  is not reported as a finding.
* 8-C n.º 2: the deduction can exceed the compensation (`deduction_can_go_negative`); the text is silent.
* 32 n.º 5 (first report by 2009-09-01) and 35 n.º 2-3 are spent transitional dates; encoded only as data.

## Findings
None.

## Left out
Purely organisational parts: OA lists (4 n.º 1), OA power to set substitution terms (15 n.º 3), publication of
filling information (21 n.º 9), electronic payment and the IGFEJ web page (28 n.º 5-8), the commission's
competences (32 n.º 3-4, 6), OA participation in the review (34 n.º 2).
-/

namespace Law.Acts.Portaria_10_2008.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Article 4 — escalas de prevenção -/

/-- Source: Portaria 10/2008 [decreto] art. 4 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Effective permanence on site is required only if the DGAJ
asked the OA at least one month before the escala date. -/
def permanenceRequired (dgajRequested : Bool) (requestDate escalaDate : Date) : Bool :=
  dgajRequested && decide (requestDate ≤ mesesAntes escalaDate 1)

/-- Request of 31 January for an escala of 28 February: the last day was 28 January. -/
example : permanenceRequired true ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: Portaria 10/2008 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The entities contact directly only the
number strictly necessary for the beneficiaries involved. -/
def contactsLawful (contacted strictlyNeeded : Nat) : Bool := contacted ≤ strictlyNeeded

/-- Source: Portaria 10/2008 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Arrival at the diligence within one hour
(60 minutes) of the contact. -/
def arrivalDeadline (contactMin : Nat) : Nat := contactMin + 60

def arrivedInTime (contactMin arrivalMin : Nat) : Bool := arrivalMin ≤ arrivalDeadline contactMin

/-- Source: Portaria 10/2008 [decreto] art. 4 n.º 5 (vigor 1900-01-01). A lawyer on escala may be contacted for
more than one diligence, even in different processes: no cap on the number of diligences. -/
def mayBeContactedFor (_diligences : Nat) : Bool := true

theorem no_permanence_without_request (r e : Date) : permanenceRequired false r e = false := rfl

/-! ## Article 6 — nomination after tacit grant -/

/-- Source: Portaria 10/2008 [decreto] art. 6 (vigor 1900-01-01). The route through the segurança social applies
when protection was granted tacitly (Lei 34/2004 art. 25 n.º 2), a patrono is asked and no action is pending. -/
def art6Applies (tacitGrant patronoRequest actionPending : Bool) : Bool :=
  tacitGrant && patronoRequest && !actionPending

/-- Source: Portaria 10/2008 [decreto] art. 6 (vigor 1900-01-01). The segurança social must ask the OA for the
nomination within two business days of the interessado's request (day numbers, `biz` = business day). -/
def ssDeadline (biz : Nat → Bool) (requestDay : Nat) : Nat := Law.Prazos.addC biz requestDay 2

theorem ssDeadline_after (biz : Nat → Bool) (s : Nat) : s + 2 ≤ ssDeadline biz s :=
  Law.Prazos.addC_ge biz s 2

/-! ## Article 8-A — travel in the Regiões Autónomas -/

/-- Source: Portaria 10/2008 [decreto] art. 8-A n.º 1 (vigor 2010-09-01). The IGFIJ advances the travel costs
when travel to another island is indispensable and there is no professional of the system on that island. -/
def travelAdvanced (indispensable otherIsland noLocalProfessional : Bool) : Bool :=
  indispensable && otherIsland && noLocalProfessional

/-- Source: Portaria 10/2008 [decreto] art. 8-A n.º 2-3 (vigor 2010-09-01). Nights of lodging: none if not
needed, one night, or the strictly necessary nights (judgment input, at least one) if the stay exceeds 24 h. -/
def lodgingNights (needed : Bool) (stayHours necessaryNights : Nat) : Nat :=
  if !needed then 0 else if stayHours > 24 then max 1 necessaryNights else 1

/-- Source: Portaria 10/2008 [decreto] art. 8-A n.º 1-3 (vigor 2010-09-01). Inherent cost: economy inter-island
airfare plus nights at a 3-star hotel rate (both parameters); zero if the conditions of n.º 1 fail. -/
def travelCost (indispensable otherIsland noLocal needed : Bool) (stayHours necessaryNights : Nat)
    (airfare hotelNight : Cents) : Cents :=
  if travelAdvanced indispensable otherIsland noLocal then
    airfare + hotelNight * (lodgingNights needed stayHours necessaryNights : Int)
  else 0

theorem lodging_long_stay_ge_one (s k : Nat) (h : s > 24) : 1 ≤ lodgingNights true s k := by
  simp [lodgingNights, h]; omega

/-! ## Article 8-C — receipts -/

/-- Source: Portaria 10/2008 [decreto] art. 8-C n.º 1 (vigor 2010-09-01). Receipts must reach the IGFIJ within
30 days of the expense. -/
def receiptsDeadline (expense : Date) : Date := expense.addDays 30

/-- Source: Portaria 10/2008 [decreto] art. 8-C n.º 2 (vigor 2010-09-01). If the receipts were not sent in time,
the amount advanced is deducted from the compensation. -/
def netCompensation (compensation advanced : Cents) (sentInTime : Bool) : Cents :=
  if sentInTime then compensation else compensation - advanced

theorem deduction_can_go_negative : netCompensation 1000 5000 false < 0 := by decide

/-! ## Article 15 — exit from the system -/

/-- Source: Portaria 10/2008 [decreto] art. 15 n.º 1-2 (vigor 2025-08-02). A professional leaving the system for
any reason before the final judgment / end of a diligence returns, for each pending matter, the sums received,
unless he is integrally substituted in his lot (18 n.º 2) by another participant. -/
def mustRestitute (pendingAtExit integralLotSubstitution : Bool) : Bool :=
  pendingAtExit && !integralLotSubstitution

/-- Source: Portaria 10/2008 [decreto] art. 15 n.º 1 (vigor 2025-08-02). Amount to return: sums received for each
matter still pending at exit (list of (pending, received)), zero under the n.º 2 exception. -/
def restitution (integralLotSubstitution : Bool) (matters : List (Bool × Cents)) : Cents :=
  if integralLotSubstitution then 0
  else (matters.filter (·.1)).foldl (fun acc m => acc + m.2) 0

/-- Source: Portaria 10/2008 [decreto] art. 15 n.º 1 (vigor 2025-08-02). Restitution within 30 days (read from the
exit). -/
def restitutionDeadline (exit : Date) : Date := exit.addDays 30

theorem substitution_frees (ms : List (Bool × Cents)) : restitution true ms = 0 := rfl

/-! ## Article 21 — filling of lots -/

/-- Modality chosen by a professional: a lot of a given size, or the modalities of 18 n.º 1 b) and d). -/
inductive Modality where
  | lot (size : Nat)
  | other
  deriving DecidableEq, Repr

/-- Priority key: lots before others, larger lots before smaller. -/
def Modality.key : Modality → Nat
  | .lot s => s + 1
  | .other => 0

/-- Source: Portaria 10/2008 [decreto] art. 21 n.º 2-3 (vigor 2010-09-01). `a` precedes `b` in filling: larger
lots first, lots before 18 n.º 1 b)/d) modalities; the OA ranking (lower = better) only breaks ties. -/
def precedes (a b : Modality) (rankA rankB : Nat) : Bool :=
  a.key > b.key || (a.key == b.key && rankA < rankB)

/-- Source: Portaria 10/2008 [decreto] art. 21 n.º 1 (vigor 2010-09-01). Successive filling: `n` assignments go
into the lots of a circunscrição in order, the next one only after the previous is full. -/
def fill : List Nat → Nat → List Nat
  | [], _ => []
  | c :: cs, n => min c n :: fill cs (n - c)

/-- A filling is successive if no lot has content while an earlier one is not full. -/
def successive : List Nat → List Nat → Prop
  | c :: cs, f :: g :: fs => (0 < g → f = c) ∧ successive cs (g :: fs)
  | _, _ => True

theorem fill_successive : ∀ (caps : List Nat) (n : Nat), successive caps (fill caps n)
  | [], _ => by simp [successive]
  | [_], _ => by simp [fill, successive]
  | c :: d :: cs, n => by
    have ih := fill_successive (d :: cs) (n - c)
    simp only [fill] at ih ⊢
    refine ⟨?_, ih⟩
    intro h; omega

/-- Source: Portaria 10/2008 [decreto] art. 21 n.º 6-8 (vigor 2010-09-01). Units an escala counts for the lot:
0 without effective displacement, 2 if the stay exceeded six hours (360 min), else 1; a nomination for the
remaining diligences (3 n.º 5) does not prevent counting. -/
def escalaUnits (displaced : Bool) (stayMin : Nat) (_nominatedForRest : Bool) : Nat :=
  if !displaced then 0 else if stayMin > 360 then 2 else 1

theorem count_ignores_nomination (d : Bool) (m : Nat) : escalaUnits d m true = escalaUnits d m false := rfl

theorem lot_beats_other (s ra rb : Nat) : precedes (.lot s) .other ra rb = true := by
  simp [precedes, Modality.key]

/-! ## Article 25 — compensation for processes -/

/-- Source: Portaria 10/2008 [decreto] art. 25 n.º 3 a), c) (vigor 2026-12-06). Advance at attribution of the lot
(or entry of a new process): 30 % of the 1.ª instância value. -/
def advance (firstInstanceValue : Cents) : Cents := scaled firstInstanceValue 30000 / 100000

/-- Source: Portaria 10/2008 [decreto] art. 25 n.º 3 b) (vigor 2026-12-06). Remainder of the specific
compensation, paid at final judgment or constitution of mandatário. -/
def remainder (specificValue firstInstanceValue : Cents) : Cents :=
  specificValue - advance firstInstanceValue

/-- Source: Portaria 10/2008 [decreto] art. 25 n.º 4 (vigor 2026-12-06). Two UR added if the dispute is resolved
before the trial hearing and, in criminal proceedings, there was an accusation. -/
def earlyResolutionBonus (ur : Cents) (beforeTrial criminal accused : Bool) : Cents :=
  if beforeTrial && (!criminal || accused) then 2 * ur else 0

/-- Source: Portaria 10/2008 [decreto] art. 25 n.º 7, 10 (vigor 2026-12-06). When the request aimed at bringing
an action and the claim proved groundless (or the arguido said he would appoint a lawyer, n.º 10), only one UR
is due to the patrono. -/
def groundlessDue (ur : Cents) : Cents := ur

/-- Source: Portaria 10/2008 [decreto] art. 25 n.º 9 (vigor 2026-12-06). If the nomination under 3 n.º 1-2 results
from the absence of the constituted mandatário, the arguido bears the isolated-diligence amount, as costs. -/
def borneByArguido (mandatarioAbsent : Bool) (isolatedDiligenceAmount : Cents) : Cents :=
  if mandatarioAbsent then isolatedDiligenceAmount else 0

theorem tranches_sum (v f : Cents) : advance f + remainder v f = v := by
  show advance f + (v - advance f) = v
  rw [Int.add_comm]; exact Int.sub_add_cancel v (advance f)

theorem advance_can_exceed_groundless : advance 1000000 > groundlessDue 10200 := by decide

theorem bonus_needs_accusation (ur : Cents) : earlyResolutionBonus ur true true false = 0 := rfl

/-! ## Article 28 — payment -/

/-- Source: Portaria 10/2008 [decreto] art. 28 n.º 1 (vigor 2026-12-06). The IGFEJ pays by the end of the month
following that of the confirmation in the system (or of the sending of the document). -/
def paymentDeadline (confirmed : Date) : Date :=
  let y := if confirmed.m = 12 then confirmed.y + 1 else confirmed.y
  let m := if confirmed.m = 12 then 1 else confirmed.m + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: Portaria 10/2008 [decreto] art. 28 n.º 3 (vigor 2026-12-06). The professional may request the art. 5
n.º 1 compensation with at least 20 interventions in the process, or two years after nomination and at least 7. -/
def mayRequestPayment (interventions : Nat) (twoYearsElapsed : Bool) : Bool :=
  interventions ≥ 20 || (twoYearsElapsed && interventions ≥ 7)

/-- Source: Portaria 10/2008 [decreto] art. 28 n.º 4 (vigor 2026-12-06). In actions of judicially recognised
special complexity, per 6-month period with at least 7 interventions. -/
def mayRequestComplex (recognised : Bool) (interventionsInPeriod : Nat) : Bool :=
  recognised && interventionsInPeriod ≥ 7

theorem request_mono (i j : Nat) (t : Bool) (h : i ≤ j) (hi : mayRequestPayment i t = true) :
    mayRequestPayment j t = true := by
  cases t <;> simp [mayRequestPayment] at * <;> omega

theorem deadline_dec (d : Nat) : paymentDeadline ⟨2026, 12, d⟩ = ⟨2027, 1, 31⟩ := rfl

/-! ## Article 32 — comissão de acompanhamento -/

/-- Source: Portaria 10/2008 [decreto] art. 32 n.º 2 (vigor 2010-09-01). Composition: 4 designated by the justice
minister, 4 by the OA, 1 by the social-security minister. -/
def justiceMembers : Nat := 4
def oaMembers : Nat := 4
def ssMembers : Nat := 1
def commissionSize : Nat := justiceMembers + oaMembers + ssMembers

/-- The government designates a majority of the commission; the OA alone does not. -/
theorem government_majority :
    2 * (justiceMembers + ssMembers) > commissionSize ∧ 2 * oaMembers < commissionSize := by decide

/-! ## Article 34 — review -/

/-- Source: Portaria 10/2008 [decreto] art. 34 n.º 1 (vigor 1900-01-01). The system is reviewed 18 months after it
starts operating (start date a parameter). -/
def reviewDue (start : Date) : Date := Law.Prazos.addMonths start 18

/-! ## Article 35 — transitional law -/

/-- Source: Portaria 10/2008 [decreto] art. 37 n.º 1 (vigor 2008-03-01). Entry into force: 1 January 2008. -/
def entryIntoForce : Date := ⟨2008, 1, 1⟩

/-- Source: Portaria 10/2008 [decreto] art. 35 n.º 1 (vigor 2008-03-01). The Portaria applies to requests to the OA
for patrono, defensor or consulta made after its entry into force. -/
def appliesToRequest (requestDate : Date) : Bool := decide (entryIntoForce < requestDate)

/-- Source: Portaria 10/2008 [decreto] art. 35 n.º 2 (vigor 2008-03-01). Until 31 August 2008 the old selection,
participation, fee and expense rules stay in force. -/
def oldSelectionRules (d : Date) : Bool := decide (d ≤ (⟨2008, 8, 31⟩ : Date))

/-- Source: Portaria 10/2008 [decreto] art. 35 n.º 3 (vigor 2008-03-01). Nominations made before 1 January 2008 for
escalas after that date follow the previous regime. -/
def escalaOldRegime (nominated escala : Date) : Bool :=
  decide (nominated < entryIntoForce) && decide (entryIntoForce < escala)

end Law.Acts.Portaria_10_2008.P007
