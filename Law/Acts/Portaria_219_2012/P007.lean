import Law.Common

/-!
# Portaria n.º 219/2012 (PROMAR, safety equipment on fishing vessels) — batch 007

Articles formalized (context `anexo`): 4, 6, 7, 8 (n.º 2, 3), 10, 11, 12, 13. Nothing triaged.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Amounts computed exactly, never rounded.
* Day periods ("10 dias", "50 dias", "180 dias") are counted as calendar days with `Date.addDays`; month and year
  periods ("seis meses", "2 anos") as same day N months/years later, clamped to the month's last day. The Portaria
  does not say how periods are counted: this is a reading. An act is on time when its date is `≤` the deadline.
* Art. 10 n.º 2 "considerando-se aquele prazo interrompido": interruption is read as the 50 days starting again from
  the date the requested clarification is answered (`restart`), the usual meaning of "interrupção"; the caller gives
  the last such date, if any.
* Art. 6: lengths in centimetres. "Adequados" and "melhoria efetiva das condições de segurança" (n.º 1 c)), and
  whether the AIS meets the IMO standard / the equipment meets Portaria 980/98 characteristics, are `Bool` inputs.
  Whether equipment is "de instalação obrigatória" (n.º 2 b)) is an input: the Portaria 980/98 lists are not read here.
* Art. 8 n.º 3: closing date 2013-12-31 unless the Gestor fixes another (`Option Date`).
* Art. 12 n.º 3: the legal interest rate is a parameter; the penalty is reported as the base and the trigger only.
* "Sem prejuízo" references to DL 81/2008 (art. 5, 6, 8, 11) are not modelled; the conditions here are additional.

## Theorems
* `decider_partition`: every eligible expense has exactly one decider (art. 10 n.º 1), the cliff is at 2 500 000 €.
* `advance_le_45pct`: an advance never exceeds 45 % of eligible expense (art. 7 n.º 2 with art. 12 n.º 1).
* `min_support_at_threshold`: at the minimum investment (3 000 €) the support is at most 2 700 €.
* `short_local_only_c`: local-fleet vessels under 6 m can only use art. 6 n.º 1 c).
* `effective_ge`: an art. 13 n.º 2 extension never shortens a deadline.
* `return_after_penalty`: the art. 12 n.º 3 b) return can only be demanded strictly after the penalty trigger date.

## Findings
None.

## Left out
Art. 8 n.º 1 and 4, art. 10 n.º 3 notification content, art. 11 n.º 1 forms, art. 12 n.º 5 (budget availability is an
input), art. 13 n.º 1 a), c) to f) beyond a single compliance flag: organisational or turning on judgment.
-/

namespace Law.Acts.Portaria_219_2012.P007

open Law

/-! ## Calendar helpers -/

/-- Same day `n` months later; clamped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- An act dated `act` is on time for `deadline`. -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-! ## Art. 4 — access conditions -/

/-- Source: Portaria 219/2012 [anexo] art. 4 b) (vigor 1900-01-01). Minimum eligible investment, 3 000 € in cents. -/
def minInvestment : Cents := 300000

/-- Source: Portaria 219/2012 [anexo] art. 4 (vigor 1900-01-01). Project access conditions a) to c). -/
def accessOk (hasDescriptiveMemo : Bool) (eligibleInvestment : Cents)
    (authorizationsNeeded authorizationsIncluded : Bool) : Bool :=
  hasDescriptiveMemo && decide (minInvestment ≤ eligibleInvestment) &&
    (!authorizationsNeeded || authorizationsIncluded)

/-! ## Art. 6 — eligible expenses -/

inductive Fleet | coastal | local | other
  deriving DecidableEq, Repr

inductive Equipment
  | radioAnnex4      -- n.º 1 a) i)
  | ais              -- n.º 1 a) ii)
  | vhf              -- n.º 1 b) i)
  | epirb406         -- n.º 1 b) ii)
  | otherSafety      -- n.º 1 c)
  deriving DecidableEq, Repr

structure Vessel where
  fleet : Fleet
  lengthCm : Nat           -- comprimento fora a fora
  oceanWaters : Bool       -- opera em águas oceânicas
  existingVessel : Bool    -- «embarcação existente» (Portaria 980/98)
  licensed : Bool          -- licenciada para a pesca, à data da candidatura
  hasEquipment : Bool      -- já dispõe do equipamento candidatado

/-- Source: Portaria 219/2012 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Equipment type eligible for the vessel class;
`meetsSpec` = meets the cited technical characteristics (for AIS: IMO/SOLAS standard, required only from 15 m);
`adequateAndImproves` = n.º 1 c) judgment. -/
def typeEligible (v : Vessel) (e : Equipment) (meetsSpec adequateAndImproves : Bool) : Bool :=
  match e with
  | .radioAnnex4 => v.fleet == .coastal && v.existingVessel
  | .ais => v.fleet == .coastal && (decide (v.lengthCm < 1500) || meetsSpec)
  | .vhf | .epirb406 => v.fleet == .local && v.oceanWaters && decide (600 ≤ v.lengthCm) && meetsSpec
  | .otherSafety => adequateAndImproves

/-- Source: Portaria 219/2012 [anexo] art. 6 n.º 2 (vigor 1900-01-01). Eligible only if, at application date, the
vessel is licensed, lacks the equipment, and the equipment is not mandatory. -/
def expenseEligible (v : Vessel) (e : Equipment) (meetsSpec adequateAndImproves mandatory : Bool) : Bool :=
  typeEligible v e meetsSpec adequateAndImproves && v.licensed && !v.hasEquipment && !mandatory

/-- Local-fleet vessels under 6 m get nothing from n.º 1 b); only n.º 1 c) remains open to them. -/
theorem short_local_only_c (v : Vessel) (e : Equipment) (s a : Bool)
    (hf : v.fleet = .local) (hl : v.lengthCm < 600) (h : typeEligible v e s a = true) :
    e = .otherSafety := by
  cases e <;> simp_all [typeEligible] <;> omega

/-! ## Art. 7 — rate -/

/-- Source: Portaria 219/2012 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Maximum support rate, 90 % in milli-percent. -/
def maxRate : Rate := 90000

/-- Source: Portaria 219/2012 [anexo] art. 7 (vigor 1900-01-01). Non-repayable grant within 90 % of eligible expense
(compared exactly: `support * 100000 ≤ expense * rate`). -/
def supportOk (eligibleExpense support : Cents) : Bool :=
  decide (0 ≤ support) && decide (support * 100000 ≤ scaled eligibleExpense maxRate)

theorem min_support_at_threshold (s : Cents) (h : supportOk minInvestment s = true) : s ≤ 270000 := by
  simp [supportOk, scaled, maxRate, minInvestment] at h
  unfold Cents at *; omega

/-! ## Art. 8 — applications -/

/-- Source: Portaria 219/2012 [anexo] art. 8 n.º 2 (vigor 2014-05-23). Reply deadline (10 days unless another is
fixed) from the request; file archived when no reply by then. -/
def archived (requestDate : Date) (fixedDays : Option Nat) (reply : Option Date) : Bool :=
  let dl := requestDate.addDays (fixedDays.getD 10)
  match reply with
  | none => true
  | some r => !onTime dl r

/-- Source: Portaria 219/2012 [anexo] art. 8 n.º 3 (vigor 2014-05-23). Applications close on 2013-12-31 unless the
Gestor fixes another date. -/
def closingDate (gestorDate : Option Date) : Date := gestorDate.getD ⟨2013, 12, 31⟩

/-- Source: Portaria 219/2012 [anexo] art. 8 n.º 3 (vigor 2014-05-23). An application dated `d` is in time. -/
def applicationInTime (gestorDate : Option Date) (d : Date) : Bool := onTime (closingDate gestorDate) d

/-! ## Art. 10 — decision and contract -/

inductive Decider | gestor | minister
  deriving DecidableEq, Repr

/-- Source: Portaria 219/2012 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Gestor below 2 500 000 € of eligible expense,
the minister for the fisheries sector otherwise. -/
def decider (eligibleExpense : Cents) : Decider :=
  if eligibleExpense < 250000000 then .gestor else .minister

theorem decider_partition (x : Cents) :
    (decider x = .gestor ↔ x < 250000000) ∧ (decider x = .minister ↔ 250000000 ≤ x) := by
  unfold decider Cents at *
  by_cases h : x < 250000000
  · simp [h]
  · simp [h]; omega

/-- Source: Portaria 219/2012 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Decision deadline: 50 days from entry, the
count restarting from the last answer to a request for clarification (interruption), if any. -/
def decisionDeadline (entry : Date) (restart : Option Date) : Date :=
  (restart.getD entry).addDays 50

/-- Source: Portaria 219/2012 [anexo] art. 10 n.º 3 (vigor 1900-01-01). IFAP notifies the grant decision within 10
days of becoming aware of it. -/
def ifapNoticeDeadline (known : Date) : Date := known.addDays 10

/-- Source: Portaria 219/2012 [anexo] art. 10 n.º 4 (vigor 1900-01-01). IFAP signs and returns the contract within 10
days of receiving it signed by the promoter. -/
def ifapSignDeadline (received : Date) : Date := received.addDays 10

/-! ## Art. 11 — payment -/

/-- Source: Portaria 219/2012 [anexo] art. 11 n.º 2 (vigor 1900-01-01). First installment only after 10 % of the
eligible investment is realized. -/
def firstInstallmentAllowed (eligibleInvestment realized : Cents) : Bool :=
  decide (eligibleInvestment * 10 ≤ realized * 100)

/-- Source: Portaria 219/2012 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Support due pro rata to realized investment
(exact, in units of 1/eligibleInvestment cent: `support * realized`). -/
def proRata (support realized : Cents) : Int := support * realized

/-- Source: Portaria 219/2012 [anexo] art. 11 n.º 3 (vigor 1900-01-01). The last installment is at least 10 % of the
support. -/
def lastInstallmentOk (support last : Cents) : Bool := decide (support * 10 ≤ last * 100)

/-! ## Art. 12 — advances -/

/-- Source: Portaria 219/2012 [anexo] art. 12 n.º 1 (vigor 2013-12-31). Advance up to 50 % of support, requested
after receiving the contract signed by IFAP; n.º 4 guarantees unless public entity; n.º 5 budget availability. -/
def advanceOk (support advance : Cents) (contractReceived publicEntity guarantee fundsAvailable : Bool) : Bool :=
  contractReceived && decide (0 ≤ advance) && decide (advance * 2 ≤ support) &&
    (publicEntity || guarantee) && fundsAvailable

theorem advance_le_45pct (exp support adv : Cents) (a b c d : Bool)
    (hs : supportOk exp support = true) (ha : advanceOk support adv a b c d = true) :
    adv * 100 ≤ exp * 45 := by
  simp [supportOk, advanceOk, scaled, maxRate] at hs ha
  unfold Cents at *; omega

/-- Source: Portaria 219/2012 [anexo] art. 12 n.º 2 (vigor 2013-12-31). Six months from the advance to show 50 % of
eligible investment realized. -/
def advanceProofDeadline (granted : Date) : Date := addMonths granted 6

/-- Source: Portaria 219/2012 [anexo] art. 12 n.º 2 (vigor 2013-12-31). 50 % of eligible investment proven. -/
def advanceProofMet (eligibleInvestment provenBy : Cents) : Bool :=
  decide (eligibleInvestment ≤ provenBy * 2)

inductive AdvanceSanction | none | penaltyInterest | penaltyAndReturnDemandable
  deriving DecidableEq, Repr

/-- Source: Portaria 219/2012 [anexo] art. 12 n.º 3 (vigor 2013-12-31). Default: legal-rate interest penalty on the
advance after the n.º 2 deadline; return (plus interest) demandable once 30 more days pass still in default. -/
def advanceSanction (granted today : Date) (metByDeadline stillInDefault : Bool) : AdvanceSanction :=
  let dl := advanceProofDeadline granted
  if metByDeadline || decide (today ≤ dl) then .none
  else if stillInDefault && decide (dl.addDays 30 < today) then .penaltyAndReturnDemandable
  else .penaltyInterest

theorem return_after_penalty (g t : Date) (s : Bool)
    (h : advanceSanction g t false s = .penaltyAndReturnDemandable) : advanceProofDeadline g < t := by
  unfold advanceSanction at h
  by_cases h1 : t ≤ advanceProofDeadline g
  · simp [h1] at h
  · show (advanceProofDeadline g).key < t.key
    have : ¬ (advanceProofDeadline g).key ≥ t.key := h1
    omega

/-- Source: Portaria 219/2012 [anexo] art. 12 n.º 6 (vigor 2013-12-31). Advance plus art. 11 payments never exceed
the total public aid granted. -/
def cumulativeOk (aidGranted advance paid : Cents) : Bool := decide (advance + paid ≤ aidGranted)

/-! ## Art. 13 — obligations -/

/-- Source: Portaria 219/2012 [anexo] art. 13 n.º 1 b) (vigor 1900-01-01). Start execution within 180 days and finish
within 2 years of receiving the contract signed by IFAP. -/
def startDeadline (contractReceived : Date) : Date := contractReceived.addDays 180

/-- Source: Portaria 219/2012 [anexo] art. 13 n.º 1 b) (vigor 1900-01-01). Completion deadline, 2 years. -/
def endDeadline (contractReceived : Date) : Date := addMonths contractReceived 24

/-- Source: Portaria 219/2012 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Extension of the n.º 1 b) deadlines may be
accepted only if justified and for reasons not attributable to the promoter; `extended` is the granted date. -/
def effectiveDeadline (base : Date) (extended : Option Date) (justified notAttributable : Bool) : Date :=
  match extended with
  | some e => if justified && notAttributable && decide (base < e) then e else base
  | none => base

/-- Source: Portaria 219/2012 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Execution timing obligation met, with
`otherObligations` standing for a), c) to f). -/
def obligationsMet (received start finish : Date) (extStart extEnd : Option Date)
    (justified notAttributable otherObligations : Bool) : Bool :=
  onTime (effectiveDeadline (startDeadline received) extStart justified notAttributable) start &&
  onTime (effectiveDeadline (endDeadline received) extEnd justified notAttributable) finish &&
  otherObligations

/-- An extension never shortens a deadline. -/
theorem effective_ge (b : Date) (e : Option Date) (j n : Bool) : b ≤ effectiveDeadline b e j n := by
  unfold effectiveDeadline
  cases e with
  | none => exact Nat.le_refl _
  | some x =>
    simp only
    split
    · rename_i h; simp at h; exact Nat.le_of_lt h.2
    · exact Nat.le_refl _

end Law.Acts.Portaria_219_2012.P007
