import Law.Common
import Law.Prazos.Counting

/-!
# DL 109/2008 — slot coordination at Portuguese airports, batch 007

Decree: art. 5.º-B (special inquiry against the gestor responsável), 6 (slot allocation, refusal for repeated
intentional breach), 9 (contra-ordenações), 11.º-A to 11.º-D (slot-allocation fee: formula, procedure, collection,
exemptions). Annex (statutes of the Comité Nacional de Coordenação, CNC): art. 8, 14, 17, 20, 21, 22, 23, 25, 27,
28, 36, 37.

## Articles formalized
Decree art. 5-B, 6, 9, 11-A, 11-B, 11-C, 11-D; annex art. 8, 14, 17, 20, 21, 22, 23, 25, 27, 28, 36, 37.
Triaged: decree art. 10 (competence / publicity / pointers to DL 10/2004).

## Modelling choices and readings
* Judgment calls ("gravidade reduzida", "reiterada e intencional", "motivo justificativo", force majeure facts,
  ANAC/MNE confirmations) are `Bool` inputs.
* Periods in years are counted as calendar anniversaries (`plusYears`; 29 February not normalised).
* Hours (art. 9 n.º 2 b), n.º 7; art. 11-D c)) are plain integer hour counts relative to the operation.
* Art. 9 n.º 1 h): the return deadline is 31 January (summer planning) or 31 August (winter planning) of the
  planning year, which is an input. These are dates for an act, so one that falls on a Sunday or a
  holiday moves like the end of a period (see art. 11-E below).
* Art. 11-A: money in cents, 50 % = 50 000 milli-percent. The per-slot fee is kept exact as a pair (total
  numerator, slot count) only in the revenue theorems; `feePerSlot` floors.
* Annex art. 23: the 40 % cap applies to the 600-vote airline quota (cap 240 votes). The redistribution method is
  not stated; we encode the constraints an allocation must meet (`ValidAirlineAllocation`), not an algorithm.
* Annex art. 28 / 36 / 37 "dois terços dos membros": read as head count of CNC members (the weighted 1000-vote
  scale of art. 23 n.º 1 governs ordinary deliberations "nos termos dos presentes estatutos"); noted only.
* Periods in days: «Os prazos constantes do presente decreto-lei são contínuos, não se suspendendo
  aos sábados, domingos e feriados» (art. 11-E). The article does not say what happens to an end on
  a closed day, so the Código Civil applies (art. 296): it moves from a Sunday or a holiday to the
  first working day (art. 279 e)), a Saturday counts as one, and the 15 days of art. 5-B n.º 7 are
  two weeks (d)); counted to the letter, they end one day later (`actEnd`, national calendar).
  Other reading, for the periods of ANAC: CPA art. 87 f), under which an end on a Saturday moves
  too.

## Notes (not findings)
* Art. 9 n.º 4 opens "Para efeitos do disposto nas alíneas e) do n.º 1 e b) do n.º 2", but the alínea of n.º 1
  that invokes "os motivos previstos no n.º 4" is h); n.º 5 and n.º 6 point to "alínea d) do n.º 1" where the
  alínea using "razões operacionais" / "força maior" is g); n.º 7 points to "n.os 4 e 5" for force majeure and
  operational reasons, which are defined in n.os 5 and 6. Every alínea carries its own "salvo" clause, so the
  exceptions still apply where intended; the stray references add nothing to e) / d) (which have no exception).
  Drafting slips (renumbering after 2020 amendment), not findings. We encode the exceptions per the alíneas.
* Art. 9 n.º 4 b) uses "prática ou tecnicamente impossível", n.º 5 "prática e tecnicamente impossível" for the
  same kind of interruption: `motiveB_strictly_broader` shows the two tests part (practical-only impossibility).
  They govern different offences (non-return vs. off-slot operation), so there is no direct conflict.
* Annex art. 20 n.º 2: an extraordinary assembly requested by members needs ≥ 2/3 of members requesting and
  ≥ 3/4 of them present, so at least half of all members are present (`extraordinary_member_request_half`);
  the art. 22 first-call quorum (2/3) can still fail, and second call has no quorum.
* Annex art. 25 gives a 7-member executive committee; with all 7 voting yes/no a tie is impossible, so the casting
  vote of art. 27 n.º 2 only matters with abstentions or absences (`exec_full_vote_no_tie`).
* Art. 10 n.º 1 still names "INAC, I. P." while the rest of the decree says ANAC (same body, renamed): note.

## Findings
1. Art. 11-A n.º 2 sets the fee at "(TCn/Fhn) * 50 %" and c) then says "50 % do valor da taxa é pago pelos
   operadores aeroportuários ... e 50 % é pago pelos operadores aéreos". If the 50 % of c) is applied to the fee
   already halved by the formula, each forecast slot yields TCn/Fhn × 50 % in total and the fee recovers only half
   of the eligible costs (`fee_readings_differ`, `fee_split_reading_recovers_half`); if the formula's 50 % *is*
   each party's share, the fee recovers TCn (`fee_per_party_reading_recovers_costs`). The text does not decide.
2. Annex art. 23 n.º 1 a): 600 votes to airline members, "o limite por operador ... não pode exceder 40 % dos votos
   desta quota, sendo, nesse caso, os votos redistribuídos pelos restantes". With one or two voting airline members
   (n.º 2 removes those under 52 movements) no allocation can respect the cap and distribute 600 votes
   (`no_valid_allocation_le_two`); the 1000-vote total of n.º 1 then cannot be reached and the text gives no
   fallback. Depends on reading the cap as binding after redistribution.

## Left out
Content of Regulation (CEE) 95/93 and (CE) 1008/2008, DL 10/2004 procedure and coima amounts (art. 9 only
classifies), the CPPT enforcement mechanics of art. 11-C n.º 4-6, the computation of TCn components (cost of capital,
adjustments), quarterly meeting cadence of art. 27 n.º 1 beyond a predicate.
-/

namespace Law.Acts.DL_109_2008.P007
open Law
open Law.Prazos (ccEnd ccOpen pt roll)

/-- Same day and month, `k` years later (calendar anniversary). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Decree art. 5-B — special inquiry against the gestor responsável -/

/-- Facts of a special inquiry (all judgment calls are inputs). -/
structure Inquiry where
  /-- n.º 8: the person is the gestor responsável or a formally designated substitute. -/
  managerOrDesignatedSubstitute : Bool
  /-- n.º 1: ANAC learned, by any means, of a breach of the art. 5-A duties. -/
  breachKnown : Bool
  /-- n.º 2: the manager was heard beforehand on the imputed facts. -/
  heard : Bool
  /-- facts established after the inquiry -/
  breachEstablished : Bool
  /-- n.º 4: reduced gravity of the infraction and of the fault (judgment). -/
  reducedGravityAndFault : Bool
  /-- n.º 4: ANAC chooses to admonish ("pode"). -/
  anacAdmonishes : Bool
  admonitionAccepted : Bool
  requiredBehaviourAdopted : Bool

/-- Source: DL 109/2008 [decreto] art. 5-B n.º 1 (vigor 2018-11-24). ANAC must open the inquiry once it knows of a
breach; n.º 8 extends this to formally designated substitutes. -/
def mustOpenInquiry (q : Inquiry) : Bool := q.managerOrDesignatedSubstitute && q.breachKnown

/-- Source: DL 109/2008 [decreto] art. 5-B n.º 3 (vigor 2018-11-24). Precautionary immediate suspension: needed for
the inquiry or for continuity of aviation-security operations, by reasoned decision. -/
def suspensionAllowed (neededForInquiry neededForContinuity reasoned : Bool) : Bool :=
  (neededForInquiry || neededForContinuity) && reasoned

/-- Possible results of the inquiry. -/
inductive Outcome
  | noSanction
  | admonition
  | proceedsToLossOfOffice
  deriving DecidableEq, Repr

/-- Source: DL 109/2008 [decreto] art. 5-B n.º 2, n.º 4, n.º 5 (vigor 2018-11-24). No decision without prior hearing
(`none`); admonition only for reduced gravity and fault, and if refused or not complied with the process proceeds
toward loss of office. -/
def inquiryOutcome (q : Inquiry) : Option Outcome :=
  if !q.heard then none
  else if !q.breachEstablished then some .noSanction
  else if q.reducedGravityAndFault && q.anacAdmonishes then
    if q.admonitionAccepted && q.requiredBehaviourAdopted then some .admonition
    else some .proceedsToLossOfOffice
  else some .proceedsToLossOfOffice

/-- Last day of a period of `n` days for an act, counted from `trigger`: an end on a Sunday or a
holiday moves to the first working day.

Source: DL 109/2008 [decreto] art. 11-E (vigor 2018-11-24).

Source: DL 47344/1966 [anexo] arts. 279 and 296 (vigor 1900-01-01). -/
def actEnd (trigger : Date) (n : Nat) : Date := Date.ofDays (ccEnd pt trigger.toDays n)

/-- Source: DL 109/2008 [decreto] art. 5-B n.º 7 (vigor 2018-11-24). After loss of office, the coordinator must name a
new manager within at most 15 days (service continues through the substitutes). -/
def newManagerDeadline (lossDecided : Date) : Date := actEnd lossDecided 15

/-- Source: DL 109/2008 [decreto] art. 5-B n.º 7 (vigor 2018-11-24). Appointment on time. -/
def appointmentOnTime (lossDecided appointed : Date) : Bool :=
  decide (appointed ≤ newManagerDeadline lossDecided)

/-- Loss decided on Monday, 2 March 2026: two weeks, until Monday, the 16th. -/
example :
    appointmentOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ = true ∧
    appointmentOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, 17⟩ = false := by
  decide +kernel

theorem no_decision_without_hearing (q : Inquiry) (h : q.heard = false) : inquiryOutcome q = none := by
  simp [inquiryOutcome, h]

/-- An admonition is never the outcome when it was refused or not complied with. -/
theorem refused_admonition_escalates (q : Inquiry) (hh : q.heard = true)
    (hr : q.admonitionAccepted = false ∨ q.requiredBehaviourAdopted = false) :
    inquiryOutcome q ≠ some .admonition := by
  unfold inquiryOutcome
  rcases hr with h | h <;> simp [hh, h] <;> split <;> simp_all

/-- Without reduced gravity and fault, an established breach always proceeds toward loss of office. -/
theorem serious_breach_loss (q : Inquiry) (hh : q.heard = true) (he : q.breachEstablished = true)
    (hg : q.reducedGravityAndFault = false) : inquiryOutcome q = some .proceedsToLossOfOffice := by
  simp [inquiryOutcome, hh, he, hg]

/-! ## Decree art. 6 — slot allocation; refusal for repeated intentional breaches -/

/-- Source: DL 109/2008 [decreto] art. 6 n.º 1 (vigor 2020-03-04). Access to a coordinated airport only with an
allocated slot, save the exceptions of Reg. 95/93 (input). -/
def accessAllowed (hasSlot regulationException : Bool) : Bool := hasSlot || regulationException

/-- A final contra-ordenação conviction. -/
structure Conviction where
  /-- date it became final ("transitada em julgado") -/
  finalOn : Date
  /-- its object is exactly the intentional breach of slot allocation/use rules -/
  intentionalSlotBreach : Bool

/-- Source: DL 109/2008 [decreto] art. 6 n.º 7 (vigor 2020-03-04). Convictions that count: final, within the last
five years, with exactly that object. -/
def qualifying (today : Date) (cs : List Conviction) : Nat :=
  (cs.filter fun c => c.intentionalSlotBreach && decide (plusYears c.finalOn 5 ≥ today)
    && decide (c.finalOn ≤ today)).length

/-- Source: DL 109/2008 [decreto] art. 6 n.º 6, n.º 7 (vigor 2020-03-04). The coordinator may refuse slots / demand
their return only for repeated intentional disrespect, proven by at least three qualifying convictions. -/
def refusalAllowed (repeatedIntentional : Bool) (today : Date) (cs : List Conviction) : Bool :=
  repeatedIntentional && decide (3 ≤ qualifying today cs)

theorem refusal_needs_three (r : Bool) (today : Date) (cs : List Conviction) (h : cs.length ≤ 2) :
    refusalAllowed r today cs = false := by
  have : qualifying today cs ≤ cs.length := List.length_filter_le _ _
  simp [refusalAllowed]; intro _; omega

/-! ## Decree art. 9 — contra-ordenações -/

inductive Severity
  | veryGrave
  | grave
  | light
  deriving DecidableEq, Repr

/-- Interruption of air services by measures aimed at them (art. 9 n.º 4 b), n.º 5). -/
structure Interruption where
  dueToMeasuresAgainstServices : Bool
  practicallyImpossible : Bool
  technicallyImpossible : Bool

/-- Source: DL 109/2008 [decreto] art. 9 n.º 4 b) (vigor 2020-03-04). Practical OR technical impossibility. -/
def motiveB (i : Interruption) : Bool :=
  i.dueToMeasuresAgainstServices && (i.practicallyImpossible || i.technicallyImpossible)

/-- Source: DL 109/2008 [decreto] art. 9 n.º 5 (vigor 2020-03-04). Operational reasons: practical AND technical
impossibility. -/
def operationalReason (i : Interruption) : Bool :=
  i.dueToMeasuresAgainstServices && i.practicallyImpossible && i.technicallyImpossible

/-- Facts for the n.º 4 motives. -/
structure Motives where
  /-- a): unforeseeable, unavoidable circumstances outside the operator's control … -/
  unforeseeableUnavoidable : Bool
  /-- … that grounded the aircraft type (i), closed the airport/airspace (ii), or seriously disrupted operations (iii) -/
  aircraftGrounded : Bool
  airportClosed : Bool
  seriousDisruption : Bool
  interruption : Interruption
  /-- c): serious financial difficulties leading to an ANAC temporary licence -/
  temporaryLicence : Bool
  /-- d): court actions on art. 9 Reg. 95/93 for PSO routes, suspending them -/
  psoCourtSuspension : Bool

/-- Source: DL 109/2008 [decreto] art. 9 n.º 4 (vigor 2020-03-04). Excusing motives for non-return of slots. -/
def excusingMotive (m : Motives) : Bool :=
  (m.unforeseeableUnavoidable && (m.aircraftGrounded || m.airportClosed || m.seriousDisruption))
  || motiveB m.interruption || m.temporaryLicence || m.psoCourtSuspension

/-- Source: DL 109/2008 [decreto] art. 9 n.º 6 (vigor 2020-03-04). Force majeure: urgent aircraft situation
(weather, technical failure, flight safety), unforeseen time change from abnormal ATC disruption, from delays not
attributable to airport or operator, or from weather. -/
def forceMajeure (urgentAircraft atcDisruption delayNotAttributable weather : Bool) : Bool :=
  urgentAircraft || atcDisruption || delayNotAttributable || weather

inductive Season
  | summer
  | winter
  deriving DecidableEq, Repr

/-- Last day to return unused series slots: 31 January for summer planning, 31 August for winter
planning, moved off a Sunday or a holiday.

Source: DL 109/2008 [decreto] art. 9 n.º 1 h) (vigor 2020-03-04); DL 47344/1966 [anexo] arts. 279 e)
and 296 (vigor 1900-01-01). -/
def seriesReturnDeadline (planningYear : Nat) (season : Season) : Date :=
  let nominal : Date := match season with
    | .summer => ⟨planningYear, 1, 31⟩
    | .winter => ⟨planningYear, 8, 31⟩
  Date.ofDays (roll (ccOpen pt) nominal.toDays)

/-- Conduct relevant to art. 9. -/
inductive Conduct
  /-- n.º 1 a)-e): coordinator / information duties (a: not independent; b: functional; c: accounting;
  d: refusal of information; e: non-communication) -/
  | coordinatorDuty
  /-- n.º 1 f) -/
  | operationWithoutSlot
  /-- n.º 1 g) -/
  | operationWrongDate (fm operational : Bool)
  /-- n.º 1 h): unused series slots; `returnedOn = none` means never returned -/
  | seriesNotUsed (season : Season) (planningYear : Nat) (returnedOn : Option Date) (motive : Bool)
  /-- n.º 2 b): `hoursBefore = none` means not returned -/
  | slotNotOperated (hoursBefore : Option Int) (fm motive : Bool)
  /-- n.º 2 c) -/
  | operationRightDateWrongTime (fm operational : Bool)
  /-- n.º 2 d) -/
  | transferBreachingReg (breach : Bool)
  /-- n.º 3 -/
  | lateInformation

/-- Source: DL 109/2008 [decreto] art. 9 n.º 1, n.º 2, n.º 3 (vigor 2020-03-04). Classification (`none` = no
contra-ordenação under this article). -/
def classify : Conduct → Option Severity
  | .coordinatorDuty => some .veryGrave
  | .operationWithoutSlot => some .veryGrave
  | .operationWrongDate fm op => if fm || op then none else some .veryGrave
  | .seriesNotUsed s y r mot =>
      if mot then none
      else match r with
        | some d => if d ≤ seriesReturnDeadline y s then none else some .veryGrave
        | none => some .veryGrave
  | .slotNotOperated h fm mot =>
      if fm || mot then none
      else match h with
        | some k => if 12 ≤ k then none else some .grave
        | none => some .grave
  | .operationRightDateWrongTime fm op => if fm || op then none else some .grave
  | .transferBreachingReg b => if b then some .grave else none
  | .lateInformation => some .light

/-- 31 January 2027 is a Sunday: slots returned on Monday 1 February are in time. -/
example :
    classify (.seriesNotUsed .summer 2027 (some ⟨2027, 2, 1⟩) false) = none ∧
    classify (.seriesNotUsed .summer 2027 (some ⟨2027, 2, 2⟩) false) = some .veryGrave := by
  decide +kernel

/-- Source: DL 109/2008 [decreto] art. 9 n.º 7 (vigor 2020-03-04). The operator relying on force majeure or
operational reasons must notify the coordinator, with proof, within 72 hours. -/
def justificationOnTime (hoursAfterEvent : Nat) : Bool := hoursAfterEvent ≤ 72

/-- Every operational reason is also an n.º 4 b) motive. -/
theorem operational_implies_motiveB (i : Interruption) (h : operationalReason i = true) :
    motiveB i = true := by
  cases i; simp_all [operationalReason, motiveB]

/-- The n.º 4 b) test is strictly broader than n.º 5: practical-only impossibility. -/
theorem motiveB_strictly_broader :
    motiveB ⟨true, true, false⟩ = true ∧ operationalReason ⟨true, true, false⟩ = false := by decide

/-- Returning a slot 12 hours ahead avoids the grave offence; 11 hours does not. -/
theorem twelve_hour_cliff :
    classify (.slotNotOperated (some 12) false false) = none ∧
    classify (.slotNotOperated (some 11) false false) = some .grave := by decide

/-- A wrong date (n.º 1 g)) is very grave, the right date at the wrong time (n.º 2 c)) only grave. -/
theorem wrong_date_worse :
    classify (.operationWrongDate false false) = some .veryGrave ∧
    classify (.operationRightDateWrongTime false false) = some .grave := by decide

/-! ## Decree art. 11-A to 11-D — slot-allocation fee -/

/-- Source: DL 109/2008 [decreto] art. 11-A n.º 2 (vigor 2018-11-24). Fee per slot = (TCn / Fhn) × 50 %
(cents, floored; 50 % = 50 000 milli-percent). -/
def feePerSlot (tc : Cents) (fh : Nat) : Cents := tc * 50000 / (100000 * (fh : Int))

/-- Source: DL 109/2008 [decreto] art. 11-A n.º 1, n.º 2 c) (vigor 2018-11-24). Revenue under the reading that
each party (airport operator, airline) pays the fee for each used slot. -/
def revenuePerParty (fee : Cents) (usedSlots : Nat) : Cents := 2 * fee * usedSlots

/-- Source: DL 109/2008 [decreto] art. 11-A n.º 2 c) (vigor 2018-11-24). Revenue under the literal reading that the
fee itself is split 50 / 50 between airport operator and airline (each pays half of it per slot). -/
def revenueSplit (fee : Cents) (usedSlots : Nat) : Cents := fee * usedSlots

private theorem fee_exact (fh : Nat) (k : Int) (hfh : 0 < fh) : feePerSlot (2 * fh * k) fh = k := by
  have hne : (100000 * (fh : Int)) ≠ 0 := by omega
  unfold feePerSlot
  have : (2 * (fh : Int) * k) * 50000 = (100000 * (fh : Int)) * k := by
    rw [show (100000 : Int) = 2 * 50000 from rfl]; ac_rfl
  rw [this, Int.mul_ediv_cancel_left _ hne]

/-- When costs are a multiple of 2·Fhn, the per-party reading recovers exactly TCn if all forecast slots are used. -/
theorem fee_per_party_reading_recovers_costs (fh : Nat) (k : Int) (hfh : 0 < fh) :
    revenuePerParty (feePerSlot (2 * fh * k) fh) fh = 2 * fh * k := by
  have := fee_exact fh k hfh
  rw [this]; unfold revenuePerParty; ac_rfl

/-- Under the split reading, full use of the forecast slots yields only half the eligible costs. -/
theorem fee_split_reading_recovers_half (fh : Nat) (k : Int) (hfh : 0 < fh) :
    2 * revenueSplit (feePerSlot (2 * fh * k) fh) fh = 2 * fh * k := by
  have := fee_exact fh k hfh
  rw [this]; unfold revenueSplit; ac_rfl

/-- Concrete gap: 1 000 000 € of costs over 100 000 slots. -/
theorem fee_readings_differ :
    revenuePerParty (feePerSlot 100000000 100000) 100000 = 100000000 ∧
    revenueSplit (feePerSlot 100000000 100000) 100000 = 50000000 := by decide

/-- Source: DL 109/2008 [decreto] art. 11-B n.º 2 (vigor 2018-11-24). Consultation of operators and airport
managers lasts 30 days. -/
def consultationEnd (start : Date) : Date := actEnd start 30

/-- Source: DL 109/2008 [decreto] art. 11-B n.º 3 (vigor 2018-11-24). CNC opinion: 30 days,
silence counts as a favourable opinion. `reply = none` = no opinion issued. On the last day the
CNC can still issue it, so silence counts from the next day. -/
def cncOpinionFavourable (reply : Option Bool) (requested today : Date) : Option Bool :=
  match reply with
  | some b => some b
  | none => if actEnd requested 30 < today then some true else none

/-- Source: DL 109/2008 [decreto] art. 11-B n.º 1, n.º 4 (vigor 2018-11-24). ANAC fixes the amount on a proposal
instructed with the consultation and the mandatory CNC opinion, deciding within 30 days of accepting the complete
file. -/
def anacDecisionDeadline (completeFileAccepted : Date) : Date := actEnd completeFileAccepted 30

/-- Source: DL 109/2008 [decreto] art. 11-B n.º 1 (vigor 2018-11-24). The proposal is ready for decision. -/
def proposalInstructed (consultationDone : Bool) (opinion : Option Bool) : Bool :=
  consultationDone && opinion.isSome

/-- Source: DL 109/2008 [decreto] art. 11-B n.º 6 (vigor 2018-11-24). Amounts collected above actual eligible
costs in a year are carried into later tariff adjustments. -/
def excessToCarry (collected actualCosts : Cents) : Cents := max 0 (collected - actualCosts)

theorem silence_is_favourable (requested today : Date) (h : actEnd requested 30 < today) :
    cncOpinionFavourable none requested today = some true := by
  simp [cncOpinionFavourable, h]

/-- Requested on 2 March 2026, the opinion can be issued until 1 April. Requested on 1 May, the 30
days end on Sunday, the 31st, and pass to 1 June, as do the consultation and the decision. -/
example :
    cncOpinionFavourable none ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ = none ∧
    cncOpinionFavourable none ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ = some true ∧
    cncOpinionFavourable none ⟨2026, 5, 1⟩ ⟨2026, 6, 1⟩ = none ∧
    consultationEnd ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ ∧
    anacDecisionDeadline ⟨2026, 5, 1⟩ = ⟨2026, 6, 1⟩ := by
  decide +kernel

/-- Source: DL 109/2008 [decreto] art. 11-C n.º 2 (vigor 2018-11-24). The payment period fixed by the coordinator
may not be shorter than 20 days from invoice issuance. -/
def paymentPeriodValid (days : Nat) : Bool := 20 ≤ days

/-- Source: DL 109/2008 [decreto] art. 11-C n.º 2, n.º 3, n.º 4 (vigor 2018-11-24). Payment after the deadline
incurs default interest and triggers coercive collection in tax enforcement. -/
def inDefault (invoice : Date) (periodDays : Nat) (paidOn : Option Date) (today : Date) : Bool :=
  let due := actEnd invoice (max 20 periodDays)
  match paidOn with
  | some p => decide (due < p)
  | none => decide (due < today)

/-- Invoice of 2 March 2026: the 20 days end on Sunday, the 22nd, and payment on Monday is in
time. -/
example :
    inDefault ⟨2026, 3, 2⟩ 20 (some ⟨2026, 3, 23⟩) ⟨2026, 4, 1⟩ = false ∧
    inDefault ⟨2026, 3, 2⟩ 20 (some ⟨2026, 3, 24⟩) ⟨2026, 4, 1⟩ = true := by
  decide +kernel

/-- Purpose and documentation of an operation (art. 11-D). -/
structure Operation where
  /-- a): exclusive transport of heads of State/Government or Government members on official trip -/
  officialVIP : Bool
  statusInFlightPlan : Bool
  /-- a): reciprocity agreement, confirmed by MNE -/
  reciprocityConfirmed : Bool
  /-- b): military aircraft on unpaid official military mission or special agreement, confirmed -/
  militaryConfirmed : Bool
  /-- c): SAR, rescue, medical emergency, internal security, civil protection, humanitarian mission -/
  emergencyMission : Bool
  declaredEmergency : Bool
  /-- hours after the flight at which the mission document was presented (`none` = never; ≤ 0 = before) -/
  docHoursAfter : Option Int
  /-- d): forced return for technical defects, weather or other proven force majeure, no other aerodrome used -/
  forcedReturnProven : Bool
  usedOtherAerodrome : Bool

/-- Source: DL 109/2008 [decreto] art. 11-D (vigor 2018-11-24). Exemption from the slot-allocation fee. -/
def feeExempt (o : Operation) : Bool :=
  (o.officialVIP && o.statusInFlightPlan) || o.reciprocityConfirmed
  || o.militaryConfirmed
  || (o.emergencyMission &&
      match o.docHoursAfter with
      | some h => decide (h ≤ (if o.declaredEmergency then 24 else 0))
      | none => false)
  || (o.forcedReturnProven && !o.usedOtherAerodrome)

/-! ## Annex (CNC statutes) -/

/-- Source: DL 109/2008 [anexo] art. 8 n.º 2 (vigor 2018-11-24). An airline is a regular user (member under n.º 1 h))
if on 31 January of the current year it held at least one slot series for the current winter or next summer season. -/
def regularUser (seriesCurrentWinterAt31Jan seriesNextSummerAt31Jan : Nat) : Bool :=
  1 ≤ seriesCurrentWinterAt31Jan || 1 ≤ seriesNextSummerAt31Jan

/-- Categories of CNC members. -/
inductive Member
  | ana | aptta | iaca | iata | nav | rena
  | airline (regular : Bool)
  /-- rank by third-party ground-handling traffic over the last two years (0 = largest) -/
  | groundHandler (rank : Nat)
  /-- rank by assisted private flights (0 = largest) -/
  | privateOperator (rank : Nat)

/-- Source: DL 109/2008 [anexo] art. 8 n.º 1 (vigor 2018-11-24). Membership: the six named bodies (b) revoked),
regular airlines, the two largest ground handlers and the two largest private-flight operators. -/
def isMember : Member → Bool
  | .airline r => r
  | .groundHandler k => k < 2
  | .privateOperator k => k < 2
  | _ => true

/-- Source: DL 109/2008 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Office terms last three years. -/
def termEnd (start : Date) : Date := plusYears start 3

/-- Source: DL 109/2008 [anexo] art. 14 n.º 2 (vigor 1900-01-01). No member may be elected to more than one office. -/
def electionsValid (officesPerMember : List Nat) : Bool := officesPerMember.all (· ≤ 1)

/-- Source: DL 109/2008 [anexo] art. 17 n.º 3, n.º 4, n.º 6 (vigor 2018-11-24). A proxy is valid if given to another
member who represents no one else yet, by signed written declaration to the chair, and never in electoral
assemblies. -/
def proxyValid (proxyIsMember electoral : Bool) (alreadyRepresented : Nat) (signedDeclaration : Bool) : Bool :=
  proxyIsMember && !electoral && alreadyRepresented == 0 && signedDeclaration

/-- Source: DL 109/2008 [anexo] art. 17 n.º 5 (vigor 2018-11-24). Proxy declarations are kept five years. -/
def keepDeclarationUntil (filed : Date) : Date := plusYears filed 5

/-- Source: DL 109/2008 [anexo] art. 17 n.º 1, n.º 7 (vigor 2018-11-24). Voting seats: members in full rights;
coordinator, ANAC and Turismo de Portugal observers sit without vote. -/
def mayVote (isMemberInFullRights isObserver : Bool) : Bool := isMemberInFullRights && !isObserver

/-- Source: DL 109/2008 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Ordinary sessions: in the first quarter; every
third year in the second half as electoral assembly. -/
def ordinarySessionDate (d : Date) (electoralYear : Bool) : Bool :=
  (1 ≤ d.m && d.m ≤ 3) || (electoralYear && 7 ≤ d.m && d.m ≤ 12)

/-- Who calls an extraordinary assembly (art. 20 n.º 2). -/
inductive ExtraInitiative
  | chair
  | executiveCommittee
  | members (requesters : Nat)

/-- Source: DL 109/2008 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Extraordinary assembly: chair or executive
committee, or at least 2/3 of members in full rights, then meeting only with ≥ 3/4 of requesters present. -/
def extraordinaryMayMeet (membersInFullRights requestersPresent : Nat) : ExtraInitiative → Bool
  | .chair => true
  | .executiveCommittee => true
  | .members r => decide (2 * membersInFullRights ≤ 3 * r) && decide (3 * r ≤ 4 * requestersPresent)
      && decide (requestersPresent ≤ r)

/-- A member-requested extraordinary assembly always has at least half the members present. -/
theorem extraordinary_member_request_half (m r p : Nat)
    (h : extraordinaryMayMeet m p (.members r) = true) : m ≤ 2 * p := by
  simp [extraordinaryMayMeet] at h; omega

/-- Source: DL 109/2008 [anexo] art. 21 n.º 2, n.º 3 (vigor 1900-01-01). Notice: at least 15 days, or 8 in
justified exceptional situations. -/
def noticeValid (daysNotice : Nat) (exceptionalJustified : Bool) : Bool :=
  if exceptionalJustified then 8 ≤ daysNotice else 15 ≤ daysNotice

/-- Source: DL 109/2008 [anexo] art. 22 n.º 1, n.º 2 (vigor 1900-01-01). Quorum: 2/3 of members present or
represented on first call; any number on second call (which may be set one hour later, n.º 3). -/
def quorum (members presentOrRepresented : Nat) (secondCall : Bool) : Bool :=
  secondCall || decide (2 * members ≤ 3 * presentOrRepresented)

/-- Source: DL 109/2008 [anexo] art. 23 n.º 1 (vigor 2018-11-24). Vote quotas out of 1000: airlines 600,
RENA + APTTA 100 (50 each), the two ground handlers 150, NAV 25, ANA 125 (f) revoked). -/
def quotaAirlines : Nat := 600
def quotaRenaAptta : Nat := 100
def quotaGroundHandlers : Nat := 150
def quotaNav : Nat := 25
def quotaAna : Nat := 125

/-- Source: DL 109/2008 [anexo] art. 23 n.º 1 a) (vigor 2018-11-24). Cap per airline (or group): 40 % of the
600-vote quota. -/
def airlineCap : Nat := quotaAirlines * 40 / 100

/-- Source: DL 109/2008 [anexo] art. 23 n.º 2 (vigor 2018-11-24). Airline members with fewer than 52 movements a
year have no vote. -/
def airlineVotes (movementsPerYear : Nat) : Bool := 52 ≤ movementsPerYear

/-- Source: DL 109/2008 [anexo] art. 23 n.º 1 a), n.º 2 (vigor 2018-11-24). A valid allocation of the airline
quota among voting airlines: each within the cap, all 600 votes distributed. -/
def ValidAirlineAllocation (votes : List Nat) : Prop :=
  (∀ v ∈ votes, v ≤ airlineCap) ∧ votes.sum = quotaAirlines

/-- Source: DL 109/2008 [anexo] art. 23 n.º 1 (vigor 2018-11-24). Majority of votes of members present and
represented. -/
def agResolutionPasses (votesFor votesPresentAndRepresented : Nat) : Bool :=
  votesPresentAndRepresented < 2 * votesFor

/-- Source: DL 109/2008 [anexo] art. 23 n.º 1 b) (vigor 2018-11-24). RENA and APTTA split 100 votes equally. -/
def renaVotes : Nat := quotaRenaAptta / 2

theorem quotas_total : quotaAirlines + quotaRenaAptta + quotaGroundHandlers + quotaNav + quotaAna = 1000 := by
  decide

theorem airline_cap_240 : airlineCap = 240 := by decide

private theorem sum_le_cap (l : List Nat) (h : ∀ v ∈ l, v ≤ airlineCap) : l.sum ≤ airlineCap * l.length := by
  induction l with
  | nil => simp
  | cons a t ih =>
    simp only [List.sum_cons, List.length_cons]
    have ha := h a (by simp)
    have := ih (fun v hv => h v (by simp [hv]))
    rw [Nat.mul_succ]; omega

/-- Finding: with one or two voting airlines the 40 % cap and the 600-vote quota are incompatible. -/
theorem no_valid_allocation_le_two (votes : List Nat) (h : votes.length ≤ 2) :
    ¬ ValidAirlineAllocation votes := by
  intro ⟨hcap, hsum⟩
  have := sum_le_cap votes hcap
  simp only [airlineCap, quotaAirlines] at *
  have : 600 * 40 / 100 * votes.length ≤ 480 := by
    show 240 * votes.length ≤ 480; omega
  omega

/-- With three airlines the cap can be met (200 each). -/
theorem three_airlines_suffice : ValidAirlineAllocation [200, 200, 200] := by
  refine ⟨?_, by decide⟩; intro v hv; simp at hv; simp [airlineCap, quotaAirlines]; omega

/-- Source: DL 109/2008 [anexo] art. 25 (vigor 2018-11-24). Executive committee: ANA, NAV, the three airlines with
most slots over the last three years, the two largest private-flight operators ((b) revoked). -/
def execCommitteeSize : Nat := 1 + 1 + 3 + 2

/-- Source: DL 109/2008 [anexo] art. 27 n.º 2, n.º 3 (vigor 1900-01-01). One vote per member, simple majority, the
chair's casting vote breaks ties. -/
def execResolutionPasses (yes no : Nat) (chairVotesYes : Bool) : Bool :=
  no < yes || (yes == no && chairVotesYes)

/-- Source: DL 109/2008 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Ordinary meetings every three months;
extraordinary ones called by the chair for a justified reason. -/
def execMeetingDue (monthsSinceLast : Nat) : Bool := 3 ≤ monthsSinceLast

theorem exec_size : execCommitteeSize = 7 := by decide

/-- With the full committee voting yes or no, there is never a tie: the casting vote needs abstentions. -/
theorem exec_full_vote_no_tie (yes no : Nat) (h : yes + no = execCommitteeSize) : yes ≠ no := by
  simp [execCommitteeSize] at h; omega

/-- Source: DL 109/2008 [anexo] art. 28 (vigor 1900-01-01); DL 109/2008 [anexo] art. 36 (vigor 1900-01-01);
DL 109/2008 [anexo] art. 37 n.º 3 (vigor 1900-01-01). Early dismissal of the executive committee, extinction of local
performance committees, and statute amendments: two thirds of the members of the general assembly (head count). -/
def twoThirdsOfMembers (members inFavour : Nat) : Bool := 2 * members ≤ 3 * inFavour

/-- Source: DL 109/2008 [anexo] art. 28 (vigor 1900-01-01). Early end of the executive committee requires its
activity to be judged ineffective or contrary to the statutes, plus the 2/3 resolution. -/
def execDismissed (ineffectiveOrContrary : Bool) (members inFavour : Nat) : Bool :=
  ineffectiveOrContrary && twoThirdsOfMembers members inFavour

/-- Source: DL 109/2008 [anexo] art. 36 (vigor 1900-01-01). Extinction of a local performance committee. -/
def localCommitteeExtinct (ineffectiveOrContrary : Bool) (members inFavour : Nat) : Bool :=
  ineffectiveOrContrary && twoThirdsOfMembers members inFavour

/-- Source: DL 109/2008 [anexo] art. 37 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). A statute amendment is approved when
proposals were circulated at least 15 days before the assembly and 2/3 of the members approve; it then goes to
INAC for the minister. -/
def amendmentApproved (daysCirculatedBefore members inFavour : Nat) : Bool :=
  15 ≤ daysCirculatedBefore && twoThirdsOfMembers members inFavour

/-- On second call (art. 22 n.º 2) an assembly can sit with fewer members than a 2/3 amendment needs in favour:
the amendment then fails even if every present member approves. -/
theorem amendment_fails_thin_second_call :
    quorum 30 5 true = true ∧ amendmentApproved 15 30 5 = false := by decide

end Law.Acts.DL_109_2008.P007
