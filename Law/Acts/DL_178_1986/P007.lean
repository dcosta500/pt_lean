import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 178/86 (contrato de agência) — batch 007

## Articles formalized
Context `corpo`: 9 (non-compete), 22 n.º 2 (ratification by silence), 28 (denúncia notice
periods), 29 (compensation for missing notice), 31 (resolution declaration), 33 (indemnização de clientela:
requirements and time limits), 34 (cap of the indemnização de clientela), 37 (application in time), 39 (entry into
force). Triaged: none (empty triage file `results/triage/DL_178_1986_007.jsonl`).

## Modelling choices and readings
* Periods "no prazo de N dias/meses/anos a contar de X" end on `addDays X N` / `addMonths X N` / `addYears X N`
  (same day N months/years later, clamped to the last day of a shorter month); the last day counts. The act does not
  say how periods are counted: this is a reading.
* Art. 33 n.º 4: the end of the period to sue passes from a Sunday, a holiday or the judicial
  holidays (Código Civil, arts. 279 e) and 296). The year to tell the principal is not a period to
  go to court, and passes only from a Sunday or holiday. The other periods of the module are
  nominal. The other reading: the application may be filed during the judicial holidays, so they are
  not equated to Sundays.
* Art. 28 n.º 1: the contract's age is measured on the day the notice is communicated, in completed years since the
  start; under n.º 4 (contract converted by art. 27 n.º 2) the start is the original start of the fixed-term contract.
  Al. b) «se o contrato já tiver iniciado o 2.º ano de vigência», read literally, holds for every contract aged one year
  or more, which would leave al. c) («nos restantes casos») empty. We encode the reading that b) covers only the second
  year (`noticeMonths`); `noticeMonthsLiteral` is the literal one and `notice_readings_differ` shows they differ
  exactly for contracts aged two years or more. Since al. c) would otherwise be dead, the residual clause itself
  resolves the reading: this is recorded as a note, not a finding.
* Art. 28 n.º 2: the earliest lawful end is the last day of the month in which `addMonths notice k` falls.
* Art. 28 n.º 3: `stipulationValid` — both stipulated periods are at least the statutory one and, if either is longer,
  the principal's is not shorter than the agent's. `principal_ge_agent` shows that in every valid stipulation the
  principal's period is at least the agent's.
* Art. 29 n.º 2: "tempo em falta" is given as whole months plus days, days prorated on 30-day months; the result is
  truncated to the cent (the statute does not round). The reference period is the preceding 12 months or, for a contract
  younger than one year, its months in force (input, assumed ≥ 1).
* Art. 31: the DB text lacks a verb («A resolução através de declaração escrita…», presumably "é feita"); read as a
  requirement that the declaration be written, state its reasons and be made within one month of knowledge. Whether a
  ground of art. 30 exists is a Bool input.
* Art. 33 a) to c) and «razões imputáveis ao agente» are judgment calls (Bool inputs).
* Art. 34: «fixada em termos equitativos» is an input; only the cap is computed: average annual remuneration over the
  last 60 months, or over the months in force if fewer (`clientelaCap`), truncated to the cent.
* Art. 39: «30 dias após a sua publicação» = `addDays 1986-07-03 30`; art. 37 n.º 2/3: 60 days after that. These
  transitional periods expired in 1986 (`writingDeadline_value`).
* Art. 22 n.º 1 only refers to Código Civil art. 268 n.º 1 (not read, not modelled); n.º 2 is encoded.

## Findings
None.

## Left out
Art. 9 n.º 1 form is encoded as a Bool; art. 33 n.º 2 (heirs) is encoded as who may claim; art. 37 n.º 1 "more
favourable" comparison is a Bool input.
-/

namespace Law.Acts.DL_178_1986.P007

open Law
open Law.Prazos (ateFimEmJuizo passaFim)

/-! ## Calendar helpers -/

/-- Same day `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := (t.m - 1) + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same day `n` years later, clamped to the last day of the month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Last day of the month of `t`. -/
def endOfMonth (t : Date) : Date := ⟨t.y, t.m, Date.daysInMonth t.y t.m⟩

/-- Completed years between `start` and `at` (assumes `start ≤ at`). -/
def completedYears (start at_ : Date) : Nat :=
  if at_.m * 100 + at_.d < start.m * 100 + start.d then at_.y - start.y - 1 else at_.y - start.y

/-! ## Art. 9 — non-compete -/

/-- Source: DL 178/1986 [corpo] art. 9 n.º 1 e n.º 2 (vigor 1900-01-01). A post-contract non-compete is lawful only if
agreed in writing, for at most two years (24 months), and limited to the zone or clientele entrusted to the agent. -/
def nonCompeteValid (written : Bool) (months : Nat) (limitedToZoneOrClients : Bool) : Bool :=
  written && months ≤ 24 && limitedToZoneOrClients

/-! ## Art. 22 — representation without powers -/

/-- Source: DL 178/1986 [corpo] art. 22 n.º 2 (vigor 1993-04-18). The deal concluded by an agent without powers is
deemed ratified if, towards a third party in good faith, the principal does not object within five days of learning of
the deal and its essential content. `objection` is the date of the objection, if any. -/
def ratifiedBySilence (thirdPartyGoodFaith : Bool) (knowledge : Date) (objection : Option Date) : Bool :=
  thirdPartyGoodFaith &&
    match objection with
    | none => true
    | some o => decide (Date.addDays knowledge 5 < o)

/-- An objection on the fifth day after knowledge still prevents ratification. -/
theorem objection_on_day5_blocks (gf : Bool) (k : Date) :
    ratifiedBySilence gf k (some (Date.addDays k 5)) = false := by
  simp only [ratifiedBySilence]
  show (gf && decide ((Date.addDays k 5).key < (Date.addDays k 5).key)) = false
  simp

/-! ## Art. 27 n.º 2 (needed by art. 28 n.º 4) -/

/-- Source: DL 178/1986 [corpo] art. 27 n.º 2 (vigor 1993-04-18). A fixed-term contract still performed after its term
becomes a contract of indefinite duration. -/
def isIndefinite (fixedTerm : Bool) (performedAfterTerm : Bool) : Bool :=
  !fixedTerm || performedAfterTerm

/-! ## Art. 28 — denúncia -/

/-- Source: DL 178/1986 [corpo] art. 28 n.º 1 a) a c) (vigor 1993-04-18). Minimum notice in months by completed years of
the contract: under one year 1 month; in the second year 2 months; otherwise 3 months (reading: b) = second year). -/
def noticeMonths (years : Nat) : Nat :=
  if years < 1 then 1 else if years < 2 then 2 else 3

/-- Literal reading of art. 28 n.º 1 b): "já tiver iniciado o 2.º ano" holds for every contract aged ≥ 1 year. -/
def noticeMonthsLiteral (years : Nat) : Nat :=
  if years < 1 then 1 else 2

/-- The two readings differ exactly for contracts aged two years or more (literal reading makes al. c) dead). -/
theorem notice_readings_differ (y : Nat) : noticeMonths y ≠ noticeMonthsLiteral y ↔ 2 ≤ y := by
  unfold noticeMonths noticeMonthsLiteral
  by_cases h1 : y < 1 <;> by_cases h2 : y < 2 <;> simp [h1, h2] <;> omega

/-- Source: DL 178/1986 [corpo] art. 28 n.º 4 (vigor 1993-04-18). For a contract converted under art. 27 n.º 2 the
contract's age counts from the original start (time before the term expired included). -/
def contractAge (originalStart conversionDate noticeDate : Date) (converted : Bool) : Nat :=
  completedYears (if converted then originalStart else conversionDate) noticeDate

/-- Source: DL 178/1986 [corpo] art. 28 n.º 2 (vigor 1993-04-18). Earliest lawful end of the contract: `k` months after
the notice and, unless otherwise agreed, on the last day of a month. -/
def earliestEnd (notice : Date) (k : Nat) (contraryAgreement : Bool) : Date :=
  if contraryAgreement then addMonths notice k else endOfMonth (addMonths notice k)

/-- Source: DL 178/1986 [corpo] art. 28 n.º 1 e n.º 2 (vigor 1993-04-18). A denúncia is lawful only for contracts of
indefinite duration, communicated in writing, with at least the required notice (`k` months, statutory or a longer
stipulated one) and, absent contrary agreement, ending on the last day of a month. -/
def denunciaLawful (indefinite written contraryAgreement : Bool) (notice endDate : Date) (k : Nat) : Bool :=
  indefinite && written && decide (earliestEnd notice k contraryAgreement ≤ endDate) &&
    (contraryAgreement || decide (endDate.d = Date.daysInMonth endDate.y endDate.m))

/-- Source: DL 178/1986 [corpo] art. 28 n.º 3 (vigor 1993-04-18). Stipulated notice periods (months) for principal and
agent: each at least the statutory one; if longer periods are stipulated, the principal's is not shorter than the
agent's. -/
def stipulationValid (statutory principal agent : Nat) : Bool :=
  statutory ≤ principal && statutory ≤ agent &&
    (!(statutory < principal || statutory < agent) || agent ≤ principal)

/-- In every valid stipulation the principal's notice is at least the agent's. -/
theorem principal_ge_agent (s p a : Nat) (h : stipulationValid s p a = true) : a ≤ p := by
  simp [stipulationValid] at h
  omega

/-- The end-of-month rule never shortens the notice: the earliest end is on or after `addMonths notice k`. -/
theorem earliestEnd_ge (n : Date) (k : Nat) (c : Bool) : addMonths n k ≤ earliestEnd n k c := by
  show (addMonths n k).key ≤ (earliestEnd n k c).key
  cases c <;> simp only [earliestEnd, endOfMonth, addMonths, Date.key] <;> simp <;> omega

/-! ## Art. 29 — missing notice -/

/-- Source: DL 178/1986 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Reference period in months: the preceding year
(12) or, for a contract younger than one year, its months in force. -/
def refMonths (monthsInForce : Nat) : Nat := if monthsInForce < 12 then monthsInForce else 12

/-- Source: DL 178/1986 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Average monthly remuneration times the missing time
(`missMonths` months plus `missDays` days on 30-day months); `refTotal` is the remuneration received in the reference
period. Truncated to the cent. -/
def missingNoticeFormula (refTotal : Cents) (monthsInForce missMonths missDays : Nat) : Cents :=
  refTotal * (30 * (missMonths : Int) + missDays) / (30 * (refMonths monthsInForce : Int))

inductive Party | principal | agent
  deriving DecidableEq, Repr

/-- Source: DL 178/1986 [corpo] art. 29 n.º 1 e n.º 2 (vigor 1900-01-01). The party who terminates without the notice
owes the other the damages caused; only an agent as creditor may elect the formula of n.º 2 instead. `creditor` is the
party owed. -/
def missingNoticeCompensation (creditor : Party) (damages : Cents) (agentElectsFormula : Bool)
    (refTotal : Cents) (monthsInForce missMonths missDays : Nat) : Cents :=
  if creditor = .agent && agentElectsFormula then
    missingNoticeFormula refTotal monthsInForce missMonths missDays
  else damages

/-- For a contract of at least one year, twelve missing months are worth exactly the preceding year's remuneration. -/
theorem formula_twelve_months (t : Cents) (m : Nat) (hm : 12 ≤ m) :
    missingNoticeFormula t m 12 0 = t := by
  have : refMonths m = 12 := by unfold refMonths; split <;> omega
  simp only [missingNoticeFormula, this]
  push_cast
  have h : ∀ x : Int, x * 360 / 360 = x := by intro x; omega
  exact h t

/-! ## Art. 31 — resolution -/

/-- Source: DL 178/1986 [corpo] art. 31 (vigor 1900-01-01). A resolution (on a ground of art. 30, `groundExists`) is
valid if made by written declaration stating its reasons within one month of knowledge of the facts. -/
def resolutionValid (groundExists written statesReasons : Bool) (knowledge declaration : Date) : Bool :=
  groundExists && written && statesReasons && decide (declaration ≤ addMonths knowledge 1)

/-! ## Art. 33 — indemnização de clientela -/

/-- Source: DL 178/1986 [corpo] art. 33 n.º 1 e n.º 3 (vigor 1993-04-18). Entitlement: the three cumulative requirements
a) to c) and neither cessation for reasons attributable to the agent nor assignment of the position to a third party. -/
def clientelaDue (newClientsOrVolume principalBenefits noFurtherCommission : Bool)
    (imputableToAgent assignedPosition : Bool) : Bool :=
  newClientsOrVolume && principalBenefits && noFurtherCommission && !imputableToAgent && !assignedPosition

/-- Source: DL 178/1986 [corpo] art. 33 n.º 2 (vigor 1993-04-18). Who may claim: the agent, or the heirs if the agent
died. -/
def mayClaim (claimantIsAgent claimantIsHeir agentDead : Bool) : Bool :=
  (claimantIsAgent && !agentDead) || (claimantIsHeir && agentDead)

/-- The right subsists only if the intention to claim is communicated to the principal within one
year of cessation and the action is brought within the following year (counted from the
communication). Source: DL 178/1986 [corpo] art. 33 n.º 4 (vigor 1993-04-18). -/
def clientelaTimely (cessation communication action : Date) : Bool :=
  decide (communication ≤ passaFim (addYears cessation 1)) &&
    ateFimEmJuizo (addYears communication 1) action

/-- The year to sue ends on 5 August 2025, in the judicial holidays: the last day is 1 September.
The year to tell the principal ends on Sunday, 3 August 2025: the last day is Monday. -/
example : [⟨2025, 9, 1⟩, ⟨2025, 9, 2⟩].map (clientelaTimely ⟨2024, 7, 1⟩ ⟨2024, 8, 5⟩) =
      [true, false] ∧
    [⟨2025, 8, 4⟩, ⟨2025, 8, 5⟩].map (clientelaTimely ⟨2024, 8, 3⟩ · ⟨2025, 10, 1⟩) =
      [true, false] := by decide +kernel

/-! ## Art. 34 — cap of the indemnização de clientela -/

/-- Source: DL 178/1986 [corpo] art. 34 (vigor 1993-04-18). Cap: average annual remuneration over the last five years
(60 months) or over the months in force if fewer; `total` is the remuneration received in that period. -/
def clientelaCap (total : Cents) (monthsInForce : Nat) : Cents :=
  total * 12 / (min 60 monthsInForce : Nat)

/-- Source: DL 178/1986 [corpo] art. 34 (vigor 1993-04-18). The equitable amount, capped. -/
def clientelaAmount (equitable total : Cents) (monthsInForce : Nat) : Cents :=
  min equitable (clientelaCap total monthsInForce)

/-- For a contract of five years or more the cap is one fifth of the last five years' remuneration. -/
theorem cap_long_contract (t : Cents) (m : Nat) (hm : 60 ≤ m) : clientelaCap t m = t / 5 := by
  have : min 60 m = 60 := by omega
  simp only [clientelaCap, this]
  push_cast
  have h : ∀ x : Int, x * 12 / 60 = x / 5 := by intro x; omega
  exact h t

/-! ## Art. 37 and 39 — application in time, entry into force -/

/-- Original publication date (DR n.º 150/1986, Série I, 1986-07-03, as shown in the DB). -/
def publication : Date := ⟨1986, 7, 3⟩

/-- Source: DL 178/1986 [corpo] art. 39 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 30

/-- Source: DL 178/1986 [corpo] art. 37 n.º 2 e n.º 3 (vigor 1900-01-01). Deadline (60 days after entry into force) to
put earlier agreements in writing where now required, and for the agent's art. 21 information duty. -/
def writingDeadline : Date := Date.addDays entryIntoForce 60

/-- The transitional deadlines: in force 1986-08-02, writing deadline 1986-10-01 (long spent). -/
theorem writingDeadline_value :
    entryIntoForce = ⟨1986, 8, 2⟩ ∧ writingDeadline = ⟨1986, 10, 1⟩ := by
  decide +kernel

/-- Source: DL 178/1986 [corpo] art. 37 n.º 1 (vigor 1900-01-01). The diploma governs contracts in course at its entry
into force, unless a legal or contractual provision is in concreto more favourable to the agent. -/
def diplomaGoverns (inCourseOrLater : Bool) (moreFavourableToAgent : Bool) : Bool :=
  inCourseOrLater && !moreFavourableToAgent

end Law.Acts.DL_178_1986.P007
