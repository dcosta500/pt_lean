import Law.Common
import Law.Penal.Frames

/-!
# Lei 104/2009 (State advance of compensation to victims of violent crime and domestic violence),
# arts. 4, 6, 7, 11, 14, 17, 19, 20

## Articles formalized (text from `data/dre.sqlite3`)
* art. 4 (vigor 1900-01-01): ceilings of the advance — 340 UC per victim (death or serious injury),
  300 UC each / 900 UC in total when several victims of the same fact, annuity 40 UC per victim /
  120 UC in total, 150 UC for property damage in the cases of art. 2 n.º 3, halving of the ceiling
  under n.º 8, deduction of other sources (n.ºs 4–5), lost-income base (n.º 7).
* art. 6 (vigor 2015-09-06): domestic-violence advance — monthly ≤ RMMG for 6 months, extendable
  by an equal period; single payment only exceptionally.
* art. 7 (vigor 1900-01-01): composition of the Comissão (president + even number 2–4 of members,
  ≤ 2 full-time members besides the president), incompatibility (n.º 5), and the n.º 4 c) cases
  reserved to the Comissão itself.
* art. 11 (vigor 1900-01-01): one-year limitation period, minors, extension when a criminal case
  exists, relief by the president.
* art. 14 (vigor 1900-01-01): instruction ≤ 1 month, who decides, provisional payment, notice to
  the court.
* art. 17 (vigor 1900-01-01): false information — prison up to 3 years or fine; reimbursement.
* arts. 19–20 (vigor 1900-01-01): cross-border cases inside the EU — 10-day acknowledgement /
  transmission deadlines and the conditions under which the Comissão acts.

## Modelling choices
* Money in cents; UC and RMMG are parameters (`uc`, `rmmg`). Art. 4 ceilings are kept in
  **half-UC** units (plain `Nat`, value = 2 × UC) so that the n.º 8 halving is exact (340/300/40/120/150 are all even).
* "Equidade", "lesão grave", "circunstâncias excepcionais", "evidente carência económica",
  "razões que justificadamente tenham obstado" are `Bool` inputs. Art. 4 n.ºs 4–5 "é tomada em
  consideração" is read as deduction of what was received from other sources; for private life /
  personal-accident insurance only the part that equity requires (`insuranceCounted`, bounded by
  the insurance received) is deducted.
* Art. 4 n.º 8 halves "o limite máximo" of the advance; read as halving the per-victim ceiling of
  the requester concerned, the aggregate ceiling per fact being unchanged.
* Year / month periods (arts. 11, 14) are calendar: same day of the next year (a 29 February start
  thus ends on 28 February by date order) and same day of the next month clamped to the month's
  last day. Day periods (arts. 19, 20) are counted as consecutive days (`Date.addDays`); the
  statute's counting rule is not modelled.
* Art. 11 n.º 3: the president "pode prorrogar" the deadlines, which then "expiram após decorrido um
  ano sobre a decisão que lhe põe termo". Two readings are formalized: literal replacement
  (`deadline11Literal`) and replacement only when it extends (`deadline11`, default). They differ
  exactly when the criminal case ends more than one year before the ordinary deadline (e.g. a
  minor), `art11_readings_differ`; since a "prorrogação" by definition extends and n.º 4 relief is
  available anyway, this is a note, not a finding.
* Art. 17: the prison frame is "até três anos" (days, Penal.Frames convention 1 year = 360 days)
  with the alternative fine of CP art. 47 n.º 1 "em regra" (10–360 days).

## Theorems (notes, no findings)
* `lumpCap_single_vs_multi`: a single victim may get 340 UC, but as soon as a second victim of the
  same fact exists each one is capped at 300 UC — the per-victim ceiling drops by 40 UC.
  `lumpTotal_mono`: the total ceiling per fact nevertheless never decreases with more victims
  (340, 600, 900, 900, …); `aggregate_binds_iff`: the 900 UC aggregate binds iff ≥ 4 victims.
* `annuity_no_single_premium`: no such single-victim premium for annuities (40 UC either way).
* `halved_cap_le`: the n.º 8 halved ceiling is at most 170 UC.
* `dv_total_le`: the art. 6 advance never exceeds 12 × RMMG.
* `commission_size_odd`: every valid composition has 3 or 5 members (odd, so no tied vote).
* `minor_deadline_later`, `art11_readings_differ`, `deadline11_ge_ordinary`.
* `attempt_needs_express_mention`: with a 3-year maximum, the attempt would not be punishable under
  CP art. 23 n.º 1; art. 17 n.º 1 reaches it only because it names "tentar obter" as an offence.

## Left out
* Art. 4 n.º 9 and art. 6 n.º 4 (social, educational and therapeutic support by protocol), art. 7
  n.ºs 4 a), b), d)–g) and 6 (competences and annual report contents), art. 14 n.º 6 (permanent
  service), art. 19 n.º 2 and art. 20 n.º 2 a), c)–f) (cooperation powers/duties without a
  decidable condition): organisational.
-/

namespace Law.Acts.Lei_104_2009.P007
open Law

/-! ## Art. 4 — ceilings of the advance (violent crimes) -/

/-- Source: Lei 104/2009 [corpo] art. 4 n.ºs 1–2 (vigor 1900-01-01). Per-victim ceiling of a lump-sum
advance, in half-UC: 340 UC for a single victim of death or serious injury, 300 UC each when several
persons are killed or injured by the same fact. -/
def lumpPerVictimCap (victims : Nat) : Nat :=
  if victims ≤ 1 then 2 * 340 else 2 * 300

/-- Source: Lei 104/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Aggregate ceiling per fact for
several victims: 900 UC (half-UC units). -/
def lumpAggregateCap : Nat := 2 * 900

/-- Total lump-sum ceiling per fact as a function of the number of victims (half-UC). -/
def lumpTotalCap (victims : Nat) : Nat :=
  if victims ≤ 1 then lumpPerVictimCap victims * victims
  else min (lumpPerVictimCap victims * victims) lumpAggregateCap

/-- Source: Lei 104/2009 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Annuity ceiling: 40 UC per victim,
120 UC in total when several victims of the same fact (half-UC). -/
def annuityPerVictimCap : Nat := 2 * 40
/-- Source: Lei 104/2009 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Annuity aggregate ceiling. -/
def annuityAggregateCap : Nat := 2 * 120

/-- Source: Lei 104/2009 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Advance for damage to property of
considerable value, only in the cases of art. 2 n.º 3 (author unknown or not chargeable): ≤ 150 UC. -/
def propertyCap (art2n3Case : Bool) : Option Nat :=
  if art2n3Case then some (2 * 150) else none

/-- Source: Lei 104/2009 [corpo] art. 4 n.º 8 (vigor 1900-01-01). The ceiling is halved when no
indemnity was granted for a reason imputable only to the requester (e.g. no civil claim, or
withdrawn), unless exceptional, duly reasoned circumstances advise otherwise. -/
def halvingApplies (noIndemnityGranted solelyImputableToRequester exceptional : Bool) : Bool :=
  noIndemnityGranted && solelyImputableToRequester && !exceptional

/-- Apply the n.º 8 halving to a ceiling in half-UC. -/
def applyHalving (halve : Bool) (cap : Nat) : Nat := if halve then cap / 2 else cap

inductive Form | lump | annuity deriving DecidableEq, Repr

/-- Source: Lei 104/2009 [corpo] art. 4 n.ºs 1–3, 8 (vigor 1900-01-01). Effective per-victim ceiling
(half-UC) by form of payment, number of victims of the fact and n.º 8 halving. -/
def perVictimCap (f : Form) (victims : Nat) (halve : Bool) : Nat :=
  applyHalving halve (match f with
    | .lump => lumpPerVictimCap victims
    | .annuity => annuityPerVictimCap)

/-- Ceiling in cents for a UC value. -/
def toCents (uc : Cents) (h : Nat) : Cents := uc * (h : Int) / 2

/-- Source: Lei 104/2009 [corpo] art. 4 n.ºs 4–5 (vigor 1900-01-01). The advance fixed in equity, after
deducting amounts received from other sources (offender, social security, …) and the part of private
life / personal-accident insurance that equity requires to count, capped by the ceiling. -/
def advance (equitable otherSources insuranceCounted cap : Cents) : Cents :=
  min cap (max 0 (equitable - otherSources - insuranceCounted))

/-- Source: Lei 104/2009 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Insurance is counted only as far as
equity requires: never more than what was received. -/
def insuranceCountOk (insuranceReceived insuranceCounted : Cents) : Prop :=
  0 ≤ insuranceCounted ∧ insuranceCounted ≤ insuranceReceived

/-- Source: Lei 104/2009 [corpo] art. 4 n.º 7 (vigor 1900-01-01). Lost-income reference: the victim's
(or, on death, the requester's) tax returns of the three years before the facts; failing those, an
income not above the RMMG. `fromReturns` is the reference derived from the returns, if any. -/
def lostIncomeBase (fromReturns : Option Cents) (claimed rmmg : Cents) : Cents :=
  match fromReturns with
  | some r => r
  | none => min claimed rmmg

theorem lumpCap_single_vs_multi :
    lumpPerVictimCap 1 = 2 * 340 ∧ ∀ n, 2 ≤ n → lumpPerVictimCap n + 2 * 40 = lumpPerVictimCap 1 := by
  refine ⟨rfl, fun n h => ?_⟩
  unfold lumpPerVictimCap; rw [if_neg (by omega)]; decide

theorem lumpTotal_mono (n : Nat) : lumpTotalCap n ≤ lumpTotalCap (n + 1) := by
  unfold lumpTotalCap lumpPerVictimCap lumpAggregateCap
  by_cases h0 : n = 0
  · subst h0; decide
  by_cases h1 : n = 1
  · subst h1; decide
  rw [if_neg (show ¬ n ≤ 1 by omega), if_neg (show ¬ n + 1 ≤ 1 by omega),
    if_neg (show ¬ n ≤ 1 by omega), if_neg (show ¬ n + 1 ≤ 1 by omega)]
  omega

theorem aggregate_binds_iff (n : Nat) (h : 2 ≤ n) :
    lumpTotalCap n < lumpPerVictimCap n * n ↔ 4 ≤ n := by
  unfold lumpTotalCap lumpPerVictimCap lumpAggregateCap
  rw [if_neg (show ¬ n ≤ 1 by omega), if_neg (show ¬ n ≤ 1 by omega)]
  omega

theorem annuity_no_single_premium (n : Nat) (h : Bool) :
    perVictimCap .annuity n h = perVictimCap .annuity 1 h := rfl

theorem halved_cap_le (f : Form) (n : Nat) : perVictimCap f n true ≤ 2 * 170 := by
  cases f
  · unfold perVictimCap applyHalving lumpPerVictimCap
    by_cases h : n ≤ 1
    · rw [if_pos h]; decide
    · rw [if_neg h]; decide
  · show annuityPerVictimCap / 2 ≤ 2 * 170; decide

theorem advance_le_cap (e o i cap : Cents) (hc : 0 ≤ cap) :
    0 ≤ advance e o i cap ∧ advance e o i cap ≤ cap := by
  unfold advance; simp only [Cents] at *; omega

/-! ## Art. 6 — domestic violence -/

/-- Source: Lei 104/2009 [corpo] art. 6 n.ºs 2–3 (vigor 2015-09-06). Plan of a domestic-violence
advance: a monthly amount ≤ RMMG for at most 6 months, or 12 if extended by an equal period; a single
payment only exceptionally (special need and lack of means of subsistence, duly reasoned). -/
structure DVPlan where
  monthly : Cents
  months : Nat
  extended : Bool
  singlePayment : Bool
  exceptionalNeed : Bool

/-- Source: Lei 104/2009 [corpo] art. 6 n.º 2 (vigor 2015-09-06). Maximum number of months. -/
def dvMaxMonths (extended : Bool) : Nat := if extended then 12 else 6

/-- Source: Lei 104/2009 [corpo] art. 6 n.ºs 2–3 (vigor 2015-09-06). Admissibility of a plan. -/
def dvPlanOk (rmmg : Cents) (p : DVPlan) : Prop :=
  0 ≤ p.monthly ∧ p.monthly ≤ rmmg ∧ p.months ≤ dvMaxMonths p.extended ∧
  (p.singlePayment = true → p.exceptionalNeed = true)

/-- Total amount of the plan (a single payment pays the same total at once). -/
def dvTotal (p : DVPlan) : Cents := p.monthly * (p.months : Int)

theorem dv_total_le (rmmg : Cents) (p : DVPlan) (h : dvPlanOk rmmg p) : dvTotal p ≤ 12 * rmmg := by
  obtain ⟨h0, h1, h2, -⟩ := h
  have hr : (0 : Int) ≤ rmmg := Int.le_trans h0 h1
  unfold dvTotal
  have hm : (p.months : Int) ≤ 12 := by
    unfold dvMaxMonths at h2; split at h2 <;> omega
  have : p.monthly * (p.months : Int) ≤ rmmg * (p.months : Int) :=
    Int.mul_le_mul_of_nonneg_right h1 (by omega)
  have : rmmg * (p.months : Int) ≤ rmmg * 12 :=
    Int.mul_le_mul_of_nonneg_left hm hr
  simp only [Cents] at *
  omega

/-! ## Art. 7 — the Comissão -/

/-- Source: Lei 104/2009 [corpo] art. 7 n.ºs 2–3 (vigor 1900-01-01). Composition: a president plus an
even number of members, at least 2 and at most 4; besides the president at most two full-time members. -/
structure Composition where
  members : Nat         -- excluding the president
  fullTimeMembers : Nat -- excluding the president

/-- Source: Lei 104/2009 [corpo] art. 7 n.ºs 2–3 (vigor 1900-01-01). Validity of a composition. -/
def compositionOk (c : Composition) : Prop :=
  c.members % 2 = 0 ∧ 2 ≤ c.members ∧ c.members ≤ 4 ∧
  c.fullTimeMembers ≤ 2 ∧ c.fullTimeMembers ≤ c.members

/-- Source: Lei 104/2009 [corpo] art. 7 n.º 5 (vigor 1900-01-01). A person who intervened in any
proceedings on the fact giving rise to the claim cannot be a member (for that claim). -/
def memberEligible (intervenedInProceedings : Bool) : Bool := !intervenedInProceedings

theorem commission_size_odd (c : Composition) (h : compositionOk c) :
    c.members + 1 = 3 ∨ c.members + 1 = 5 := by
  unfold compositionOk at h; omega

/-! ## Art. 14 (with art. 7 n.º 4 c)) — decision of the claim -/

inductive Decider | commission | instructingMember deriving DecidableEq, Repr

/-- Source: Lei 104/2009 [corpo] art. 7 n.º 4 c) (vigor 1900-01-01). The Comissão decides itself when
the case is novel relative to earlier decisions or has a specificity advising a deliberation contrary to
its guidelines or standard amounts. -/
def reservedToCommission (novel specificityContrary : Bool) : Bool := novel || specificityContrary

/-- Source: Lei 104/2009 [corpo] art. 14 n.ºs 2–3 (vigor 1900-01-01). Who decides once instruction is
concluded: the president or the member in charge, or the Comissão on their proposal in the
art. 7 n.º 4 c) cases. -/
def decider (novel specificityContrary : Bool) : Decider :=
  if reservedToCommission novel specificityContrary then .commission else .instructingMember

/-- Same day of the next month, clamped to the last day of that month. -/
def addOneMonth (t : Date) : Date :=
  let y := if t.m = 12 then t.y + 1 else t.y
  let m := if t.m = 12 then 1 else t.m + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 104/2009 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Instruction is concluded within at
most one month. -/
def instructionTimely (start concluded : Date) : Bool := decide (concluded ≤ addOneMonth start)

/-- Source: Lei 104/2009 [corpo] art. 14 n.º 5 (vigor 1900-01-01). Before instruction is concluded,
the member in charge may grant an immediate provision on account of the advance, in situations of evident
economic need of the requester. -/
def provisionAllowed (instructionConcluded evidentNeed : Bool) : Bool :=
  !instructionConcluded && evidentNeed

/-- Source: Lei 104/2009 [corpo] art. 14 n.º 8 (vigor 1900-01-01). Only a decision granting the advance
is communicated (electronically) to the court of the criminal case. -/
def notifyCourt (granted : Bool) : Bool := granted

example : instructionTimely ⟨2025, 1, 31⟩ ⟨2025, 2, 28⟩ = true := by decide
example : instructionTimely ⟨2025, 1, 31⟩ ⟨2025, 3, 1⟩ = false := by decide

/-! ## Art. 11 — limitation periods -/

/-- Same day and month of the next year. -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Facts of a claim relevant to art. 11. -/
structure Claim11 where
  factDate : Date
  /-- date of majority or emancipation, if the victim was a minor at the date of the fact -/
  minorUntil : Option Date
  /-- a criminal case was instituted and the president extended the deadline -/
  extendedByPresident : Bool
  /-- date of the decision ending the criminal case (`none`: still pending) -/
  caseEnd : Option Date
  filing : Date
  /-- n.º 4: the president relieved the lapse for justified reasons alleged by the requester -/
  relief : Bool

/-- Source: Lei 104/2009 [corpo] art. 11 n.ºs 1–2 (vigor 1900-01-01). Ordinary deadline: one year from
the fact; for a minor at the date of the fact, one year after majority or emancipation. -/
def ordinaryDeadline (c : Claim11) : Date :=
  match c.minorUntil with
  | some d => oneYearAfter d
  | none => oneYearAfter c.factDate

/-- Later of two dates. -/
def maxDate (a b : Date) : Date := if a ≤ b then b else a

/-- Source: Lei 104/2009 [corpo] art. 11 n.ºs 1–4 (vigor 1900-01-01). Timeliness, reading n.º 3 as an
extension (the new end replaces the ordinary one only if later). `none` = no expiry yet (criminal case
pending after an extension). -/
def deadline11 (c : Claim11) : Option Date :=
  if c.extendedByPresident then (c.caseEnd.map fun e => maxDate (ordinaryDeadline c) (oneYearAfter e))
  else some (ordinaryDeadline c)

/-- Source: Lei 104/2009 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Literal reading: once extended,
the deadline expires one year after the decision ending the criminal case, whatever the ordinary one. -/
def deadline11Literal (c : Claim11) : Option Date :=
  if c.extendedByPresident then c.caseEnd.map oneYearAfter else some (ordinaryDeadline c)

/-- Source: Lei 104/2009 [corpo] art. 11 n.ºs 1, 4 (vigor 1900-01-01). The claim is admissible if
filed by the deadline (under caducidade), or the president relieved the lapse. -/
def timely (c : Claim11) : Bool :=
  c.relief || match deadline11 c with
    | none => true
    | some d => decide (c.filing ≤ d)

theorem minor_deadline_later (c : Claim11) (d : Date) (hm : c.minorUntil = some d)
    (hlt : c.factDate ≤ d) : oneYearAfter c.factDate ≤ ordinaryDeadline c := by
  simp only [ordinaryDeadline, hm]
  show (oneYearAfter c.factDate).key ≤ (oneYearAfter d).key
  have : c.factDate.key ≤ d.key := hlt
  unfold oneYearAfter Date.key at *; simp only at *; omega

theorem deadline11_ge_ordinary (c : Claim11) (d : Date) (h : deadline11 c = some d) :
    ordinaryDeadline c ≤ d := by
  unfold deadline11 at h
  split at h
  · cases he : c.caseEnd with
    | none => simp [he] at h
    | some e =>
      simp [he] at h; subst h
      unfold maxDate; split
      · assumption
      · show (ordinaryDeadline c).key ≤ (ordinaryDeadline c).key; omega
  · simp at h; subst h; show (ordinaryDeadline c).key ≤ (ordinaryDeadline c).key; omega

/-- A victim aged 10 at the fact (2020), case closed in 2021, majority in 2028: the literal reading of
n.º 3 would end the period in 2022 instead of 2029. -/
def exMinor : Claim11 :=
  { factDate := ⟨2020, 5, 1⟩, minorUntil := some ⟨2028, 6, 1⟩, extendedByPresident := true,
    caseEnd := some ⟨2021, 3, 1⟩, filing := ⟨2025, 1, 1⟩, relief := false }

theorem art11_readings_differ :
    deadline11Literal exMinor = some ⟨2022, 3, 1⟩ ∧ deadline11 exMinor = some ⟨2029, 6, 1⟩ ∧
    timely exMinor = true ∧
    (match deadline11Literal exMinor with | some d => decide (exMinor.filing ≤ d) | none => true) = false := by
  decide

/-! ## Art. 17 — false information -/

/-- Source: Lei 104/2009 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Obtaining, or attempting to obtain,
compensation on information known to be false or inaccurate: prison up to three years (days,
1 year = 360) or fine. -/
def falseInfoPrisonMax : Nat := 3 * Penal.Frames.year

/-- Source: Lei 104/2009 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Penalty imposed. -/
inductive Penalty17 | prison (days : Nat) | fine (days daily : Nat)

/-- Source: Lei 104/2009 [corpo] art. 17 n.º 1 (vigor 1900-01-01). A penalty within the frame (prison
within CP art. 41 minimum and 3 years; fine within CP art. 47 "em regra"). Offence covers both obtaining
and attempting to obtain (`knewFalse` required). -/
def penaltyOk (knewFalse : Bool) : Penalty17 → Prop
  | .prison d => knewFalse = true ∧ Penal.Frames.prisonMin ≤ d ∧ d ≤ falseInfoPrisonMax
  | .fine d daily => knewFalse = true ∧ Penal.Frames.fineOk d daily

/-- Source: Lei 104/2009 [corpo] art. 17 n.º 2 (vigor 1900-01-01). If the information of art. 10
n.º 3 d) was false, the Comissão must demand reimbursement of any amount paid (under art. 16),
independently of the criminal penalty. -/
def mustDemandReimbursement (art10n3dFalse : Bool) (paid : Cents) : Bool :=
  art10n3dFalse && decide (0 < paid)

theorem attempt_needs_express_mention : ¬ Penal.Frames.attemptPunishable falseInfoPrisonMax := by
  unfold Penal.Frames.attemptPunishable falseInfoPrisonMax; omega

/-! ## Arts. 19–20 — cross-border cases in the EU -/

/-- Source: Lei 104/2009 [corpo] art. 19 n.º 1 (vigor 1900-01-01). The Comissão handles a claim
transmitted by another Member State when the case falls under art. 2 n.º 1 or art. 5 n.º 1, the
requester resides habitually in another EU Member State and filed there a claim payable by Portugal. -/
def art19Applies (art2n1OrArt5n1 residesOtherMS filedThere : Bool) : Bool :=
  art2n1OrArt5n1 && residesOtherMS && filedThere

/-- Source: Lei 104/2009 [corpo] art. 19 n.º 1 b) (vigor 1900-01-01). Acknowledgement of receipt to the
requester and the foreign authority within 10 days. -/
def ackTimely (received ack : Date) : Bool := decide (ack ≤ Date.addDays received 10)

/-- Source: Lei 104/2009 [corpo] art. 20 n.º 1 (vigor 1900-01-01). A claim against another Member State
for a crime committed in its territory may be lodged with the Comissão if the requester habitually resides
in Portugal. -/
def art20Applies (crimeInOtherMS residesInPortugal : Bool) : Bool :=
  crimeInOtherMS && residesInPortugal

/-- Source: Lei 104/2009 [corpo] art. 20 n.º 2 b) (vigor 1900-01-01). Transmission of the application
and documents to the competent foreign authority within 10 days. -/
def transmitTimely (lodged sent : Date) : Bool := decide (sent ≤ Date.addDays lodged 10)

example : ackTimely ⟨2025, 12, 25⟩ ⟨2026, 1, 4⟩ = true := by decide
example : ackTimely ⟨2025, 12, 25⟩ ⟨2026, 1, 5⟩ = false := by decide

end Law.Acts.Lei_104_2009.P007
