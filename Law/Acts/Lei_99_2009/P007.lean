import Law.Common
import Law.Prazos.Counting

/-!
# Lei 99/2009 (regime of administrative offences in the communications sector), batch 007

## Articles formalized
1 (scope), 8 (compulsory pecuniary sanction), 9 (reincidence), 11 (accessory sanctions), 12 (forfeiture),
15 (warning), 21 (summary procedure), 22 (reply to the accusation), 23 (voluntary payment), 25 (adjournment of
witnesses), 29 (interim measures), 31 (suspension of the sanction), 32 (judicial review), 34 (update of the coimas),
35 (costs), 37 (application of the coima values), 38 (entry into force).

## Modelling choices and readings
* Money in cents. Frames of art. 7 n.ºs 2–4 and the halving of art. 4 are re-stated locally (read from the DB).
  Art. 9 raises limits "em um terço": to stay exact, comparisons are made on `3 * fine` against `4 * limit`, and the
  voluntary payment of art. 23 is returned in thirds of a cent (`voluntaryAmount3`); rounding is not in the text.
* Days are serial numbers (`Day`); "n dias úteis" periods are given as counts of business days (no calendar).
  Periods in years/months use `Law.Prazos.addMonths`.
* Art. 8 n.º 5: "variáveis ... no sentido crescente" is read as a non-decreasing daily schedule; the 30-day maximum and
  the € 3 000 000 total apply to the schedule as a whole.
* Art. 9 n.º 2 exception: "superiores aos daquela" is read against the unraised limits of the current offence
  (`exceptionApplies`); the raised-limits reading is `exceptionAppliesRaised`. Both lead to the finding below.
* Art. 21 n.º 5: "a recusa ou silêncio do arguido neste prazo" makes silence within the 5 days end the procedure, so
  acceptance must be expressed (`responded5`) within 5 days; payment / acceptance of the admoestação may then follow
  up to day 20 after notification.
* Art. 23 n.º 2: "tendo em conta o agravamento a título de reincidência, nos termos previstos no artigo 9.º" is read as
  the raised minimum (4/3); whether the floor "não ... inferior ao valor da coima aplicada pela infracção anterior"
  also applies is left open (`voluntaryFloor3` gives that reading; `voluntary_readings_differ`).
* Art. 25 n.º 3: "com cinco dias de antecedência" = communication day + 5 ≤ act day; "até ao 3.º dia posterior" =
  communication day ≤ act day + 3. The proofs of n.º 4 are a separate duty; the text attaches the "sob pena de não
  justificação" sanction only to n.º 3, so they are not a condition of justification here.
* Art. 35 n.º 3: "metade de 0,5 UC" = UC/4 for the first 50 sheets (or fraction, so any process with at least one
  sheet), plus UC/10 per further 25 sheets or fraction; integer division of the UC in cents (exact for a UC multiple
  of 20 cents). The UC is a parameter.
* Art. 38: "30 dias após a data da sua publicação" (publication 2009-09-04, from the DB header) counted as 30 calendar
  days after the publication day.

## Notes (not findings)
* Art. 8: `cap_total_never_binding`: 30 days × € 100 000 = € 3 000 000, so the total ceiling of n.º 5 never binds
  given the daily maximum of n.º 4 and the 30-day maximum. Redundant, harmless.
* Art. 1 n.º 3 is an open list ("designadamente"); it does not decide the scope by itself.
* Art. 37 depends on a classifying act outside the batch; its date is a parameter.

## Findings
* `recidivist_floor_above_ceiling` (and `..._raised` for the other reading of the exception),
  `floor_le_ceiling_same_culpability`: depends on the reading. By art. 9 n.º 2 the coima of a repeat
  offender cannot be «inferior ao valor da coima aplicada pela infracção anterior, excepto se os
  limites mínimo e máximo da coima aplicável pela prática da infracção anterior forem superiores aos
  daquela». The exception needs both limits to be higher.
  - the floor binds even above the maximum: after a negligent light offence by a large company
    (frame € 500 – € 50 000), an intentional one of the same type, when the company is medium-sized
    (frame € 500 – € 20 000, raised to € 666,67 – € 26 666,67), has no lawful coima if the first
    exceeded € 26 666,67: the minima are equal, so the exception does not apply, and the floor is
    above the raised maximum. With the same culpability the frames of art. 7 are monotone and this
    cannot happen;
  - the floor applies within the raised frame, whose maximum always limits the coima: the maximum is
    lawful. No defect.
  Both take the size of the company at each accusation (art. 7 n.ºs 8–9).

## Left out
The criteria of art. 8 n.º 4 and art. 31 n.º 1 (judgment inputs only); the content of the costs encargos of
art. 35 n.º 6; the IPC series of art. 34.
-/

namespace Law.Acts.Lei_99_2009.P007

open Law Law.Prazos

abbrev Day := Nat

/-! ## Local re-statement of art. 4 and 7 -/

inductive Gravidade where
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Dimensao where
  | singular | micro | pequena | media | grande
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 99/2009 [corpo] art. 7 n.ºs 2–4 (vigor 2022-11-14): coima frames by gravity and size, in cents. -/
def frame7 : Gravidade → Dimensao → Frame
  | .leve, .singular => ⟨5000, 250000⟩
  | .leve, .micro => ⟨10000, 500000⟩
  | .leve, .pequena => ⟨25000, 1000000⟩
  | .leve, .media => ⟨50000, 2000000⟩
  | .leve, .grande => ⟨100000, 10000000⟩
  | .grave, .singular => ⟨10000, 750000⟩
  | .grave, .micro => ⟨20000, 1000000⟩
  | .grave, .pequena => ⟨50000, 2500000⟩
  | .grave, .media => ⟨100000, 5000000⟩
  | .grave, .grande => ⟨250000, 100000000⟩
  | .muitoGrave, .singular => ⟨25000, 2000000⟩
  | .muitoGrave, .micro => ⟨50000, 5000000⟩
  | .muitoGrave, .pequena => ⟨125000, 15000000⟩
  | .muitoGrave, .media => ⟨250000, 45000000⟩
  | .muitoGrave, .grande => ⟨500000, 500000000⟩

/-- Source: Lei 99/2009 [corpo] art. 4 (vigor 1900-01-01): negligence and attempt halve both limits
("reduzidos a metade"); exact, the frames are whole euros. -/
def frame (g : Gravidade) (d : Dimensao) (negligentOrAttempt : Bool) : Frame :=
  let f := frame7 g d
  if negligentOrAttempt then ⟨f.lo / 2, f.hi / 2⟩ else f

/-! ## Art. 1 — scope -/

/-- Source: Lei 99/2009 [corpo] art. 1 n.º 2 (vigor 2026-03-29): a fact is a contra-ordenação of the communications
sector iff it is unlawful and censurable, fits a legal type for breach of communications-sector rules, is punished
with a coima, and its processing and punishment belong to ANACOM. n.º 3 lists matters only by way of example. -/
def isSectorOffence (unlawful censurable fitsCommsType coimaProvided anacomCompetent : Bool) : Bool :=
  unlawful && censurable && fitsCommsType && coimaProvided && anacomCompetent

/-! ## Art. 8 — compulsory pecuniary sanction -/

/-- Source: Lei 99/2009 [corpo] art. 8 n.ºs 4–5 (vigor 1900-01-01): daily amount between € 2000 and € 100 000. -/
def dailyMin : Cents := 200000
def dailyMax : Cents := 10000000
/-- Source: Lei 99/2009 [corpo] art. 8 n.º 5 (vigor 1900-01-01): total ceiling € 3 000 000 and at most 30 days. -/
def totalMax : Cents := 300000000
def maxDays : Nat := 30

def nondecreasing : List Cents → Bool
  | a :: b :: t => decide (a ≤ b) && nondecreasing (b :: t)
  | _ => true

/-- Source: Lei 99/2009 [corpo] art. 8 n.ºs 1–5 (vigor 1900-01-01): an injunction with a compulsory sanction is
possible only for an omission whose performance is still possible; the schedule of daily amounts (one per day of
non-compliance after the deadline) is lawful iff each amount is in [€ 2000, € 100 000], it only rises, it covers at
most 30 days and sums to at most € 3 000 000. -/
def validSchedule (omissionStillPossible : Bool) (s : List Cents) : Bool :=
  omissionStillPossible && s.all (fun x => decide (dailyMin ≤ x ∧ x ≤ dailyMax)) && nondecreasing s
    && decide (s.length ≤ maxDays) && decide (s.foldr (· + ·) 0 ≤ totalMax)

theorem sum_le_len_mul (s : List Cents) (h : s.all (fun x => decide (dailyMin ≤ x ∧ x ≤ dailyMax)) = true) :
    s.foldr (· + ·) 0 ≤ s.length * dailyMax := by
  induction s with
  | nil => simp
  | cons a t ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih h.2
    simp only [List.foldr_cons, List.length_cons]
    have ha := h.1.2
    unfold Cents at *
    rw [Int.natCast_add, Int.add_mul]; simp; omega

/-- Note: the € 3 000 000 total of n.º 5 never binds once the daily cap and the 30 days hold. -/
theorem cap_total_never_binding (s : List Cents)
    (h1 : s.all (fun x => decide (dailyMin ≤ x ∧ x ≤ dailyMax)) = true) (h2 : s.length ≤ maxDays) :
    s.foldr (· + ·) 0 ≤ totalMax := by
  have := sum_le_len_mul s h1
  simp only [maxDays] at h2
  simp only [totalMax, dailyMax] at *
  unfold Cents at *
  have : (s.length : Int) ≤ 30 := by omega
  omega

/-! ## Art. 9 — reincidence; art. 15 n.º 7 and art. 23 n.º 8 -/

inductive PriorOutcome where
  | conviction | voluntaryPayment | warning | sumarissimoDefinitive
  deriving DecidableEq, Repr

/-- Source: Lei 99/2009 [corpo] art. 23 n.º 8 (vigor 2022-11-14): voluntary payment "equivale a condenação" for
art. 9 n.º 1; art. 15 n.º 7 (vigor 2022-11-14): the warning "não constitui uma decisão condenatória"; art. 21 n.º 6
(vigor 2022-11-14): the definitive summary decision counts "como decisão condenatória". -/
def countsAsConviction : PriorOutcome → Bool
  | .conviction => true
  | .voluntaryPayment => true
  | .warning => false
  | .sumarissimoDefinitive => true

/-- Source: Lei 99/2009 [corpo] art. 9 n.º 1 (vigor 1900-01-01): reincident = new offence committed after a final
conviction for an offence of the same type, with no more than the prescription period of the first offence between
the two offences. -/
def isRecidivist (sameType : Bool) (prior : PriorOutcome) (priorFinalDay firstOffenceDay newOffenceDay : Day)
    (prescriptionFirst : Nat) : Bool :=
  sameType && countsAsConviction prior && decide (priorFinalDay ≤ newOffenceDay)
    && decide (newOffenceDay ≤ firstOffenceDay + prescriptionFirst)

/-- Exception of art. 9 n.º 2, read against the current offence's unraised limits. -/
def exceptionApplies (prev cur : Frame) : Bool := decide (cur.lo < prev.lo ∧ cur.hi < prev.hi)

/-- The other reading: against the raised limits (4/3), compared exactly. -/
def exceptionAppliesRaised (prev cur : Frame) : Bool := decide (4 * cur.lo < 3 * prev.lo ∧ 4 * cur.hi < 3 * prev.hi)

/-- Source: Lei 99/2009 [corpo] art. 9 n.º 2 (vigor 1900-01-01): a reincident's coima lies in the frame raised by
one third, and is not below the previous coima unless the previous frame's limits are both higher. -/
def admissibleRecidivist (exc : Frame → Frame → Bool) (cur prev : Frame) (prevFine fine : Cents) : Bool :=
  decide (4 * cur.lo ≤ 3 * fine ∧ 3 * fine ≤ 4 * cur.hi) && (exc prev cur || decide (prevFine ≤ fine))

/-- Finding that depends on the reading: if the floor of art. 9 n.º 2 binds even above the maximum,
there is no admissible coima. First: negligent light offence by a large company, coima € 40 000;
now: intentional light offence by a medium company. No defect if the raised maximum always limits
the coima. -/
theorem recidivist_floor_above_ceiling (fine : Cents) :
    let prev := frame .leve .grande true
    let cur := frame .leve .media false
    prev.lo ≤ 4000000 ∧ 4000000 ≤ prev.hi ∧ admissibleRecidivist exceptionApplies cur prev 4000000 fine = false := by
  simp only [frame, frame7, admissibleRecidivist, exceptionApplies]
  refine ⟨by decide, by decide, ?_⟩
  unfold Cents at *; simp; omega

/-- Finding that depends on the reading, with the exception of art. 9 n.º 2 read against the
raised limits: the same case (previous coima € 40 000) has no admissible coima either, if the floor
binds even above the maximum. No defect if the raised maximum always limits the coima. -/
theorem recidivist_floor_above_ceiling_raised (fine : Cents) :
    admissibleRecidivist exceptionAppliesRaised (frame .leve .media false) (frame .leve .grande true)
      4000000 fine = false := by
  simp only [frame, frame7, admissibleRecidivist, exceptionAppliesRaised]
  unfold Cents at *; simp; omega

def Dimensao.rank : Dimensao → Nat
  | .singular => 0 | .micro => 1 | .pequena => 2 | .media => 3 | .grande => 4

/-- With the same culpability (both intentional), the floor never exceeds the raised ceiling. -/
theorem floor_le_ceiling_same_culpability (g : Gravidade) (d d' : Dimensao) (prevFine : Cents)
    (hp : prevFine ≤ (frame7 g d).hi) (hx : exceptionApplies (frame7 g d) (frame7 g d') = false) :
    3 * prevFine ≤ 4 * (frame7 g d').hi := by
  cases g <;> cases d <;> cases d' <;> simp [frame7, exceptionApplies] at hp hx ⊢ <;> (unfold Cents at *; omega)

/-- Source: Lei 99/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01) and art. 11 n.º 1 b)–d) (vigor 2022-11-14): maximum
duration in months of the accessory sanctions b), c), d): two years, doubled for a reincident. -/
def accessoryMaxMonths (recidivist : Bool) : Nat := if recidivist then 48 else 24

/-! ## Art. 11 — accessory sanctions -/

inductive Accessory where
  | forfeiture | interdiction | noTenders | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: Lei 99/2009 [corpo] art. 11 n.ºs 1–2 (vigor 2022-11-14): an accessory sanction requires provision in the
sectoral act and gravity/culpability that justify it; b), c), d) only for grave or very grave offences and for at
most two years (doubled under art. 9 n.º 3). -/
def accessoryAllowed (a : Accessory) (g : Gravidade) (providedInAct justified recidivist : Bool) (months : Nat) :
    Bool :=
  providedInAct && justified &&
    match a with
    | .forfeiture => true
    | _ => g != .leve && decide (months ≤ accessoryMaxMonths recidivist)

theorem no_bcd_for_leve (a : Accessory) (h : a ≠ .forfeiture) (p j r : Bool) (m : Nat) :
    accessoryAllowed a .leve p j r m = false := by
  cases a <;> simp_all [accessoryAllowed]

/-! ## Art. 12 — forfeiture -/

/-- Source: Lei 99/2009 [corpo] art. 12 n.º 1 (vigor 2022-11-14): forfeiture may be declared even without
proceedings or coima, and even of third parties' goods, when a) grave danger / serious risk of use for a crime or
offence, or b) non-conformity with essential EMC, radio, health and safety requirements. -/
def forfeitureMayBeDeclared (graveDanger nonConforming : Bool) : Bool := graveDanger || nonConforming

/-- Source: Lei 99/2009 [corpo] art. 12 n.º 2 (vigor 2022-11-14): seized goods are deemed forfeited when, after
notification of those concerned, they are not claimed within 60 days. -/
def deemedForfeited (seized notified : Bool) (notificationDay : Day) (claimDay : Option Day) (today : Day) : Bool :=
  seized && notified && decide (notificationDay + 60 < today) &&
    match claimDay with
    | none => true
    | some c => decide (notificationDay + 60 < c)

/-! ## Art. 15 — warning -/

inductive WarningResult where
  | archived | proceedings | notEligible
  deriving DecidableEq, Repr

/-- Source: Lei 99/2009 [corpo] art. 15 n.ºs 1, 2, 5 (vigor 2022-11-14): a warning is possible only for a remediable
irregularity without significant harm; if remedied, the case is archived; failure to comply with the recommended
measures leads to proceedings. -/
def warningResult (remediable significantHarm warned remedied : Bool) : WarningResult :=
  if !(remediable && !significantHarm) || !warned then .notEligible
  else if remedied then .archived else .proceedings

/-! ## Art. 21 — summary procedure -/

/-- Source: Lei 99/2009 [corpo] art. 21 n.º 1 (vigor 2022-11-14): the summary coima cannot exceed three times the
abstract minimum. -/
def sumarissimoFineOk (f : Frame) (fine : Cents) : Bool := decide (0 ≤ fine ∧ fine ≤ 3 * f.lo)

/-- Source: Lei 99/2009 [corpo] art. 21 n.ºs 4–6 (vigor 2022-11-14): the decision becomes definitive iff the
arguido did not refuse and was not silent in the 5 days, asked for no further diligence, complied with any
n.º 2 order, and paid / accepted within 20 days of notification; otherwise the proceedings continue. -/
def sumarissimoDefinitive (refused responded5 diligence ordered complied : Bool) (payOrAcceptDay : Option Nat) :
    Bool :=
  !refused && responded5 && !diligence && (!ordered || complied) &&
    match payOrAcceptDay with
    | none => false
    | some d => decide (d ≤ 20)

theorem definitive_needs_payment_by_20 (r p di o c : Bool) (d : Option Nat)
    (h : sumarissimoDefinitive r p di o c d = true) : ∃ k, d = some k ∧ k ≤ 20 := by
  cases d with
  | none => simp [sumarissimoDefinitive] at h
  | some k => simp [sumarissimoDefinitive] at h; exact ⟨k, rfl, h.2⟩

/-! ## Art. 22 — reply to the accusation -/

/-- Source: Lei 99/2009 [corpo] art. 22 (vigor 1900-01-01): reply period fixed between 10 and 20 business days;
at most three witnesses per offence. -/
def replyPeriodOk (businessDays : Nat) : Bool := decide (10 ≤ businessDays ∧ businessDays ≤ 20)
def witnessesOk (offences witnesses : Nat) : Bool := decide (witnesses ≤ 3 * offences)

/-! ## Art. 23 — voluntary payment -/

/-- Source: Lei 99/2009 [corpo] art. 23 n.ºs 1, 5 (vigor 2022-11-14): voluntary payment for light offences and for
grave offences committed with negligence, conditional on regularisation where possible. -/
def voluntaryEligible (g : Gravidade) (negligent regularisable regularised : Bool) : Bool :=
  (g == .leve || (g == .grave && negligent)) && (!regularisable || regularised)

/-- Source: Lei 99/2009 [corpo] art. 23 n.ºs 2, 4 (vigor 2022-11-14): paid at the minimum, raised by one third for
a reincident (art. 9); if the warning's measures were disregarded, at the minimum of the intentional degree.
Result in thirds of a cent. -/
def voluntaryAmount3 (g : Gravidade) (d : Dimensao) (negligent recidivist disregardedWarning : Bool) : Int :=
  let lo := (frame g d (negligent && !disregardedWarning)).lo
  if recidivist then 4 * lo else 3 * lo

/-- Reading where the art. 9 n.º 2 floor (previous coima) also applies. -/
def voluntaryFloor3 (g : Gravidade) (d : Dimensao) (negligent disregardedWarning : Bool) (prevFine : Cents) : Int :=
  max (voluntaryAmount3 g d negligent true disregardedWarning) (3 * prevFine)

theorem voluntary_readings_differ :
    voluntaryAmount3 .leve .singular false true false < voluntaryFloor3 .leve .singular false false 100000 := by
  decide

/-- Disregarding the warning doubles the voluntary amount of a negligent offence. -/
theorem disregard_doubles (g : Gravidade) (d : Dimensao) (r : Bool) :
    voluntaryAmount3 g d true r true = 2 * voluntaryAmount3 g d true r false := by
  cases g <;> cases d <;> cases r <;> decide

/-- Source: Lei 99/2009 [corpo] art. 23 n.ºs 3, 6 (vigor 2022-11-14): late payment up to the final decision also owes
costs; payment archives the case unless an accessory sanction applies. -/
def latePaymentOwesCosts (paidInReplyPeriod : Bool) : Bool := !paidInReplyPeriod
def archivedAfterPayment (accessoryApplicable : Bool) : Bool := !accessoryApplicable

/-! ## Art. 25 — adjournment of witnesses -/

/-- Source: Lei 99/2009 [corpo] art. 25 n.ºs 2–3 (vigor 1900-01-01): a failure is justified if caused by a fact not
imputable to the absent person that prevents attendance, communicated with the reason five days in advance if
foreseeable, or by the 3rd day after the act if unforeseeable. -/
def absenceJustified (notImputable foreseeable : Bool) (commDay actDay : Day) : Bool :=
  notImputable && (if foreseeable then decide (commDay + 5 ≤ actDay) else decide (commDay ≤ actDay + 3))

/-- Source: Lei 99/2009 [corpo] art. 25 n.º 1 (vigor 1900-01-01): adjournment only once, for a justified absence at
the first hearing. -/
def mayAdjourn (justified : Bool) (previousAdjournments : Nat) : Bool := justified && previousAdjournments == 0

/-! ## Art. 29 — interim measures -/

def minKey (a b : Date) : Date := if a.key ≤ b.key then a else b

/-- Source: Lei 99/2009 [corpo] art. 29 n.ºs 2–3 (vigor 1900-01-01): the measure lasts until the earliest of: its
fixed term (at most one year), revocation, a final decision without b)/d) accessory sanctions, or the start of such
sanctions. -/
def measureEnd (start fixedEnd : Date) (others : List Date) : Date :=
  others.foldl minKey (minKey fixedEnd (addMonths start 12))

theorem minKey_le_right (a b : Date) : (minKey a b).key ≤ b.key := by
  unfold minKey; split <;> omega

theorem foldl_minKey_le (l : List Date) (x : Date) : (l.foldl minKey x).key ≤ x.key := by
  induction l generalizing x with
  | nil => simp
  | cons a t ih =>
    simp only [List.foldl_cons]
    have h1 := ih (minKey x a)
    have h2 : (minKey x a).key ≤ x.key := by unfold minKey; split <;> omega
    omega

theorem measure_within_year (s f : Date) (o : List Date) :
    (measureEnd s f o).key ≤ (addMonths s 12).key :=
  Nat.le_trans (foldl_minKey_le o _) (minKey_le_right _ _)

/-- Source: Lei 99/2009 [corpo] art. 29 n.º 4 (vigor 1900-01-01): a total preventive suspension is credited in full
on a later interdiction / inhibition of the same activities in the same proceedings (days remaining). -/
def remainingSanctionDays (totalSuspension sameActivities : Bool) (sanctionDays suspensionDays : Nat) : Nat :=
  if totalSuspension && sameActivities then sanctionDays - suspensionDays else sanctionDays

/-! ## Art. 31 — suspension of the sanction -/

/-- Source: Lei 99/2009 [corpo] art. 31 n.º 3 (vigor 1900-01-01): suspension between two and five years. -/
def suspensionYearsOk (years : Nat) : Bool := decide (2 ≤ years ∧ years ≤ 5)

/-- Source: Lei 99/2009 [corpo] art. 31 n.ºs 3, 5 (vigor 1900-01-01): the suspension runs from the end of the period
for judicial review; at its end the conviction lapses if no sector offence was committed and no obligation breached,
otherwise the sanctions are executed. Returns (end date, conviction lapses). -/
def suspensionOutcome (reviewPeriodEnd : Date) (years : Nat) (newSectorOffence breachedObligations : Bool) :
    Date × Bool :=
  (addMonths reviewPeriodEnd (12 * years), !newSectorOffence && !breachedObligations)

/-! ## Art. 32 — judicial review -/

inductive Effect where
  | suspensive | devolutive
  deriving DecidableEq, Repr

/-- Source: Lei 99/2009 [corpo] art. 32 n.ºs 4–5 (vigor 2022-11-14): review of decisions imposing coimas or accessory
sanctions or concerning judicial secrecy has suspensive effect; all others (incl. compulsory pecuniary sanctions)
only devolutive. -/
def reviewEffect (imposesCoima imposesAccessory secrecy : Bool) : Effect :=
  if imposesCoima || imposesAccessory || secrecy then .suspensive else .devolutive

/-- Source: Lei 99/2009 [corpo] art. 32 n.º 1 (vigor 2022-11-14): ANACOM sends the file to the Ministério Público
within 20 business days. -/
def remittanceInTime (businessDaysUsed : Nat) : Bool := decide (businessDaysUsed ≤ 20)

/-- Source: Lei 99/2009 [corpo] art. 32 n.º 7 (vigor 2022-11-14): the MP's withdrawal requires ANACOM's agreement;
n.ºs 9–10: TCRS decisions go to the Relação de Lisboa, which decides in last instance. -/
def withdrawalEffective (anacomAgrees : Bool) : Bool := anacomAgrees

/-! ## Art. 34 — update of the coimas -/

/-- Source: Lei 99/2009 [corpo] art. 34 (vigor 1900-01-01): update every three years from January 2012. -/
def isUpdateYear (y : Nat) : Bool := decide (2012 ≤ y ∧ (y - 2012) % 3 = 0)

/-- Source: Lei 99/2009 [corpo] art. 34 (vigor 1900-01-01): the amount is raised by the IPC (excl. housing, mainland)
increase of the three preceding years, `ipc3` in milli-percent; result in 10⁻⁵ cent. -/
def updatedAmount (x : Cents) (ipc3 : Rate) : Int := scaled x (100000 + ipc3)

example : isUpdateYear 2024 = true ∧ isUpdateYear 2026 = false ∧ isUpdateYear 2027 = true := by decide

/-! ## Art. 35 — costs -/

/-- Source: Lei 99/2009 [corpo] art. 35 n.ºs 3–5 (vigor 2022-11-14): reimbursement for a process (or copies) of
`sheets` sheets: UC/4 for the first 50 sheets or fraction, UC/10 per further 25 sheets or fraction; doubled for
the n.º 4 infrastructure processes. `uc` in cents. -/
def reimbursement (uc : Cents) (sheets : Nat) (doubled : Bool) : Cents :=
  let extra : Nat := (sheets - 50 + 24) / 25
  let base := uc / 4 + (extra : Int) * (uc / 10)
  if doubled then 2 * base else base

theorem reimbursement_mono (uc : Cents) (hu : 0 ≤ uc) (s s' : Nat) (h : s ≤ s') (b : Bool) :
    reimbursement uc s b ≤ reimbursement uc s' b := by
  have hd : 0 ≤ uc / 10 := Int.ediv_nonneg hu (by decide)
  have he : (s - 50 + 24) / 25 ≤ (s' - 50 + 24) / 25 := Nat.div_le_div_right (by omega)
  have : (((s - 50 + 24) / 25 : Nat) : Int) * (uc / 10) ≤ (((s' - 50 + 24) / 25 : Nat) : Int) * (uc / 10) :=
    Int.mul_le_mul_of_nonneg_right (by exact_mod_cast he) hd
  unfold reimbursement; cases b <;> simp only [Bool.false_eq_true, if_false, if_true] <;> (unfold Cents at *; omega)

/-- Source: Lei 99/2009 [corpo] art. 35 n.º 7 (vigor 2022-11-14): costs are borne by the arguido only if an
admoestação, a coima or an accessory sanction is applied. -/
def costsBorneByArguido (admoestacao coima accessory : Bool) : Bool := admoestacao || coima || accessory

/-- Source: Lei 99/2009 [corpo] art. 35 n.ºs 9–10 (vigor 2022-11-14): review of the costs decision within 20 business
days of notification; failing review, payment within the following 10 business days. Returns the last business day
(as a count from notification) for paying when no review is filed. -/
def costsPaymentDeadline : Nat := 20 + 10

/-! ## Art. 37 and 38 — application in time -/

/-- Source: Lei 99/2009 [corpo] art. 37 (vigor 1900-01-01): the coima provisions apply only from the entry into force
of the act classifying the offences of the sectoral law and adapting their values to art. 7 n.ºs 1–5. -/
def coimaRulesApply (classifyingActInForce : Option Date) (offenceDate : Date) : Bool :=
  match classifyingActInForce with
  | none => false
  | some t => decide (t ≤ offenceDate)

/-- Source: Lei 99/2009 [corpo] art. 38 (vigor 1900-01-01): in force 30 days after publication (DR 2009-09-04). -/
def entryIntoForce : Date := Date.addDays ⟨2009, 9, 4⟩ 30

example : entryIntoForce = ⟨2009, 10, 4⟩ := by decide

end Law.Acts.Lei_99_2009.P007
