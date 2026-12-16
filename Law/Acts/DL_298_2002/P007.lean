import Law.Common

/-!
# Hospital Garcia de Orta, S. A. (DL 298/2002): capital, debt ceilings, transition of staff, governing bodies

## Articles formalized
DL 298/2002 [decreto] art. 7 (initial capital; evaluation by the end of 2003), art. 11 (accounts to the ministers at
least two weeks before the general assembly; monthly budget reports), art. 12 (debt: hard ceiling 30 % of capital,
general-assembly authorization above 10 %), art. 13 (first general assembly within five days of entry into force or
under art. 54 CSC), art. 15 (transfer of public staff; one-year written, individual, irrevocable option for the
individual labour contract), art. 16 (special corps; rights during and after unpaid leave; three-year comissão de
serviço; monthly CGA remittance), art. 20 (first regulamento interno within 90 days of the board's election);
[anexo] (Estatutos) art. 4 (4988 shares of 10 000 €, one vote per 100 shares, eligible holders, pre-emption within
15 working days), art. 7 (general-assembly competences: the 2 % and 30 % thresholds of f) and g)), art. 8 (mesa of
two, three-year renewable mandate, holdover), art. 9 (yearly meeting, 30-day convocation by registered letter with
agenda), art. 10 (board of at most five, three-year mandate tied to the president's, dismissal and the 12-month
indemnity cap), art. 11 (board competences: the 2 % and 10 % ceilings of g) and h)), art. 12 (weekly meetings,
quorum, one proxy per meeting, casting vote, conflict of interest), art. 17 (fiscal único: ROC, substitute,
three-year mandate renewable once, holdover), art. 18 (monthly examination, prior opinions on > 2 % and on debt),
art. 19 (conselho consultivo: composition of 7 or 8, quarterly meetings, extraordinary at the request of four,
unpaid three-year mandate).

## Modelling choices and readings
* Entry into force: [decreto] art. 21 (outside the batch, read from the DB) — "no dia seguinte ao da sua publicação";
  publication date 2002-12-11 is the DR header of the act in the DB. Day periods are counted nominally
  (start + n calendar days, via `Date.toDays`); the act gives no counting rule. The one-year period of art. 15 n.º 2
  is counted to the same calendar day of the next year (`optionDeadline`), a reading.
* Money in `Cents`, percentages in milli-percent (`Rate`), compared exactly with `scaled`. The capital social is a
  parameter in the threshold rules, because art. 7 n.º 3 lets it change after the 2003 evaluation.
* Debt: "não pode ser superior a 30 %" (≤ 30 % allowed), "superior a 10 % carece de autorização" (> 10 % needs the
  assembly), board "com o limite de 10 %" (≤ 10 %). Both bodies need the fiscal único's prior opinion
  (anexo 7 g), 11 h), 18 f)).
* Immovables/investments: board when the value "não exceda 2 %" (11 g), immovables only); assembly with prior
  opinion when "superior a 2 %" (7 f), 18 e)). Investments ≤ 2 % fall to the board's residual power 11 d).
* Pre-emption (anexo 4 n.º 7): working days are an input count (holidays are not in this act).
* Dismissal indemnity (anexo 10 n.º 6): monthly remuneration × min(remaining months, 12) minus what was earned in
  that period, floored at zero (the text does not say the deduction can produce a debt of the administrator).
* Board decisions (anexo 12): quorum is a strict majority of the members; the president's vote decides a tie.

## Notes (not findings)
* [decreto] art. 13 vs [anexo] art. 9 n.º 2: a convened assembly needs 30 days' notice, so no convened assembly can
  meet the five-day deadline (`convened_first_assembly_impossible`). Art. 13 itself names the art. 54 CSC route as
  the alternative, which the State as sole shareholder can use; so this is a note, not a finding.
* [anexo] art. 4 n.º 5: 4988 shares give 49 votes; 88 shares carry no vote (`total_votes`). A holder of fewer than
  100 shares has no vote (`small_holder_no_vote`) and, by art. 6 n.º 1 (read from the DB: assembly "constituída
  pelos accionistas com direito a voto"), no seat in the assembly. A design choice, not an error.
* The debt bands of decreto art. 12, anexo 7 g) and anexo 11 h) partition [0, 30 %] with no gap or overlap
  (`debt_competence_partition`); likewise the 2 % band for immovables (`immovable_competence_partition`).
* Capital of decreto art. 7 n.º 1 equals anexo 4 n.º 1 and 4988 × 10 000 € (`capital_consistent`).
* Art. 7 n.º 3, art. 13, art. 15 n.º 2 and art. 20 are spent transitional deadlines (2003); formalized since each
  has a trigger.

## Findings
None.

## Left out
Decreto art. 7 n.º 2 (accounting of the transferred assets as reserves), art. 15 n.os 1, 4, 5 and art. 16 n.os 6,
8 beyond the eligibility flags (status preserved, no decidable condition), the remaining alíneas of anexo arts. 7,
11 and 18 (lists of powers), anexo art. 19 n.º 1 and n.º 4 (role of the council).
-/

namespace Law.Acts.DL_298_2002.P007

open Law

/-! ## Entry into force and the transitional deadlines -/

/-- Publication date of DL 298/2002 (DR n.º 286/2002, Série I-A de 2002-12-11, as given in the DB header). -/
def publication : Date := ⟨2002, 12, 11⟩

/-- Source: DL 298/2002 [decreto] art. 21 (vigor 1900-01-01). Entry into force on the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

example : entryIntoForce = ⟨2002, 12, 12⟩ := by decide +kernel

/-- `d` lies in the period of `k` calendar days counted from `start` (inclusive). -/
def withinDays (start : Date) (k : Nat) (d : Date) : Prop :=
  start.toDays ≤ d.toDays ∧ d.toDays ≤ start.toDays + k

instance (s : Date) (k : Nat) (d : Date) : Decidable (withinDays s k d) := by
  unfold withinDays; infer_instance

/-- Source: DL 298/2002 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Initial capital social: 49 880 000 €, fully
subscribed and paid up by the State. -/
def initialCapital : Cents := 4988000000

/-- Source: DL 298/2002 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The asset evaluation (reported to the
transformation date) must be done "até ao final de 2003". -/
def evaluationDeadline : Date := ⟨2003, 12, 31⟩

/-- Source: DL 298/2002 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The capital after the evaluation: changed to the
amount the evaluation requires, with registration as the only formality; until then the initial capital stands. -/
def capitalAfterEvaluation (evaluatedOn : Option Date) (requiredCapital : Cents) : Cents :=
  match evaluatedOn with
  | some _ => requiredCapital
  | none => initialCapital

/-- Source: DL 298/2002 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The evaluation duty is met when done by the end
of 2003. -/
def evaluationOnTime (evaluatedOn : Option Date) : Bool :=
  match evaluatedOn with
  | some d => decide (d ≤ evaluationDeadline)
  | none => false

/-! ## Financial control (decreto art. 11) -/

/-- Source: DL 298/2002 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The management report, the accounts and the
other accountability documents reach the Ministers of Finance and Health at least two weeks (14 days) before the
general assembly. -/
def accountsSubmittedOnTime (submittedOn assemblyOn : Date) : Prop :=
  submittedOn.toDays + 14 ≤ assemblyOn.toDays

/-- Source: DL 298/2002 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Monthly information on budget execution:
compliant when every month of the period was reported. -/
def monthlyBudgetReportsOk (monthsElapsed : Nat) (reported : Nat → Bool) : Bool :=
  (List.range monthsElapsed).all reported

/-! ## Debt (decreto art. 12; anexo art. 7 g), art. 11 h), art. 18 f)) -/

/-- Source: DL 298/2002 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Hard ceiling: debt "não pode ser superior a
30 %" of the capital social. -/
def debtCeiling : Rate := 30000

/-- Source: DL 298/2002 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Debt above 10 % of the capital social needs
the general assembly's authorization. -/
def assemblyThreshold : Rate := 10000

/-- `debt` (cents) compared with `r` milli-percent of `capital`, exactly: `debt ≤ r % · capital`. -/
def atMostShare (debt capital : Cents) (r : Rate) : Prop := debt * 100000 ≤ scaled capital r

instance (d c : Cents) (r : Rate) : Decidable (atMostShare d c r) := by unfold atMostShare; infer_instance

/-- Who may authorize a given level of debt. -/
inductive DebtAuthority | board | assembly | forbidden
  deriving DecidableEq, Repr

/-- Source: DL 298/2002 [decreto] art. 12 n.º 1 (vigor 1900-01-01); DL 298/2002 [anexo] art. 11 n.º 1 h)
(vigor 1900-01-01); DL 298/2002 [anexo] art. 7 n.º 2 g) (vigor 1900-01-01). Board up to 10 % of the capital,
general assembly above 10 % and up to 30 %, nobody above 30 %. -/
def debtAuthority (debt capital : Cents) : DebtAuthority :=
  if atMostShare debt capital assemblyThreshold then .board
  else if atMostShare debt capital debtCeiling then .assembly
  else .forbidden

/-- Source: DL 298/2002 [anexo] art. 18 n.º 2 f) (vigor 1900-01-01); DL 298/2002 [decreto] art. 12 n.º 2
(vigor 1900-01-01). A debt resolution is valid when the competent body takes it, after the fiscal único's prior
opinion, and the level is not forbidden. -/
def debtResolutionValid (debt capital : Cents) (by_ : DebtAuthority) (fiscalOpinionFirst : Bool) : Bool :=
  fiscalOpinionFirst && by_ != .forbidden &&
    (debtAuthority debt capital == by_ ||
      -- the assembly, holding the wider power, may also decide a level within the board's limit
      (by_ == .assembly && debtAuthority debt capital == .board))

/-- The three bands partition all debt levels: each level has exactly one band, the board band is ≤ 10 %, the
assembly band is (10 %, 30 %] and anything above 30 % is forbidden. -/
theorem debt_competence_partition (debt capital : Cents) (hc : 0 ≤ capital) :
    (debtAuthority debt capital = .board ↔ debt * 100000 ≤ capital * 10000) ∧
    (debtAuthority debt capital = .assembly ↔
        capital * 10000 < debt * 100000 ∧ debt * 100000 ≤ capital * 30000) ∧
    (debtAuthority debt capital = .forbidden ↔ capital * 30000 < debt * 100000) := by
  unfold debtAuthority atMostShare scaled assemblyThreshold debtCeiling
  unfold Cents Rate at *
  by_cases h1 : debt * 100000 ≤ capital * 10000 <;> by_cases h2 : debt * 100000 ≤ capital * 30000 <;>
    simp [h1, h2] <;> omega

/-- With a positive capital, a debt the board may take never exceeds the hard ceiling. -/
theorem board_band_within_ceiling (debt capital : Cents) (hc : 0 ≤ capital)
    (h : debtAuthority debt capital = .board) : atMostShare debt capital debtCeiling := by
  have h1 : debt * 100000 ≤ capital * 10000 := (debt_competence_partition debt capital hc).1.mp h
  unfold atMostShare scaled debtCeiling
  unfold Cents Rate at *
  omega

/-! ## Immovables and investments (anexo art. 7 f), art. 11 g), art. 18 e)) -/

/-- Source: DL 298/2002 [anexo] art. 7 n.º 2 f) (vigor 1900-01-01); DL 298/2002 [anexo] art. 11 n.º 1 g)
(vigor 1900-01-01). The 2 % of capital social line between board and general assembly. -/
def immovableThreshold : Rate := 2000

/-- Source: DL 298/2002 [anexo] art. 11 n.º 1 g) (vigor 1900-01-01). The board alone may acquire, sell or encumber
an immovable whose value does not exceed 2 % of the capital social. -/
def boardMayDealImmovable (value capital : Cents) : Bool :=
  decide (atMostShare value capital immovableThreshold)

/-- Source: DL 298/2002 [anexo] art. 7 n.º 2 f) (vigor 1900-01-01); DL 298/2002 [anexo] art. 18 n.º 2 e)
(vigor 1900-01-01). Above 2 % of the capital social, the acquisition, sale or encumbrance of immovables, and
investments, need the general assembly's authorization after the fiscal único's prior opinion. -/
def needsAssemblyWithFiscalOpinion (value capital : Cents) : Bool :=
  decide (capital * immovableThreshold < value * 100000)

/-- Source: DL 298/2002 [anexo] art. 7 n.º 2 c) (vigor 1900-01-01); DL 298/2002 [anexo] art. 11 n.º 1 e)
(vigor 1900-01-01). Participations in other companies, bonds and similar securities always need the general
assembly's approval, whatever the value. -/
def participationDealValid (assemblyApproved : Bool) : Bool := assemblyApproved

/-- For immovables, exactly one of the two bodies is competent at every value. -/
theorem immovable_competence_partition (value capital : Cents) :
    boardMayDealImmovable value capital = !needsAssemblyWithFiscalOpinion value capital := by
  unfold boardMayDealImmovable needsAssemblyWithFiscalOpinion atMostShare scaled immovableThreshold
  unfold Cents Rate at *
  by_cases h : value * 100000 ≤ capital * 2000 <;> simp [h] <;> omega

/-! ## First general assembly (decreto art. 13) and convocation (anexo art. 9) -/

/-- Source: DL 298/2002 [decreto] art. 13 (vigor 1900-01-01). The first general assembly meets within five days of
entry into force, or else under art. 54 of the Código das Sociedades Comerciais. -/
def firstAssemblyOk (heldOn : Date) (underCSC54 : Bool) : Prop :=
  withinDays entryIntoForce 5 heldOn ∨ underCSC54 = true

/-- Source: DL 298/2002 [anexo] art. 9 n.º 2 (vigor 1900-01-01). A convened general assembly: registered letter,
agenda stated, at least 30 days between convocation and meeting. -/
def convocationValid (convokedOn meetingOn : Date) (registeredLetter agendaStated : Bool) : Prop :=
  registeredLetter = true ∧ agendaStated = true ∧ convokedOn.toDays + 30 ≤ meetingOn.toDays

/-- Source: DL 298/2002 [anexo] art. 9 n.º 1 (vigor 1900-01-01). The general assembly meets at least once a year:
the duty for a given year is met when a meeting was held in it. -/
def yearlyAssemblyOk (year : Nat) (meetings : List Date) : Bool :=
  meetings.any (fun d => d.y == year)

/-- A convened first assembly (convocation no earlier than entry into force, 30 days' notice) cannot fall within
the five-day period of art. 13: only the art. 54 CSC route meets that deadline. -/
theorem convened_first_assembly_impossible (convokedOn meetingOn : Date) (rl ag : Bool)
    (hv : convocationValid convokedOn meetingOn rl ag) (hd : entryIntoForce.toDays ≤ convokedOn.toDays) :
    ¬ withinDays entryIntoForce 5 meetingOn := by
  unfold convocationValid at hv; unfold withinDays; omega

/-! ## Staff (decreto art. 15, art. 16) -/

/-- Source: DL 298/2002 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Last day of the one-year option period counted
from entry into force (same calendar day of the next year, a reading). -/
def optionDeadline : Date := ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩

/-- An option for the individual labour contract. -/
structure LabourOption where
  hasPublicEmployment : Bool   -- n.º 1: public employment relationship, working at the Hospital Garcia de Orta
  declaredOn : Date
  written : Bool
  individual : Bool
  addressedToBoardPresident : Bool

/-- Source: DL 298/2002 [decreto] art. 15 n.º 2 (vigor 1900-01-01); DL 298/2002 [decreto] art. 15 n.º 3
(vigor 1900-01-01). The option is valid when made by transferred public staff, within one year of entry into force,
by a written and individual declaration to the board president (it is then irrevocable). -/
def optionValid (o : LabourOption) : Bool :=
  o.hasPublicEmployment && decide (entryIntoForce ≤ o.declaredOn) && decide (o.declaredOn ≤ optionDeadline) &&
    o.written && o.individual && o.addressedToBoardPresident

/-- Resulting status of a transferred public servant. -/
inductive StaffStatus | publicStatusKept | labourContract
  deriving DecidableEq, Repr

/-- Source: DL 298/2002 [decreto] art. 15 n.º 2 (vigor 1900-01-01); DL 298/2002 [decreto] art. 15 n.º 4
(vigor 1900-01-01). Signing the labour contract after a valid option ends the public tie (exoneration); otherwise the
servant stays in the frozen staff plan, with promotion through competitions limited to the Hospital's staff. -/
def staffStatus (option : Option LabourOption) (contractSigned : Bool) : StaffStatus :=
  match option with
  | some o => if optionValid o && contractSigned then .labourContract else .publicStatusKept
  | none => .publicStatusKept

/-- Without a valid option nobody leaves the public regime. -/
theorem no_option_keeps_status (s : Bool) : staffStatus none s = .publicStatusKept := rfl

/-- Source: DL 298/2002 [decreto] art. 16 n.º 1 (vigor 1900-01-01); DL 298/2002 [decreto] art. 16 n.º 2
(vigor 1900-01-01). Staff of SNS special corps may be hired under arts. 21 and 22 of their statutes, unless their
legal-functional situation is incompatible (judgment input). -/
def specialCorpsHireable (inSNSSpecialCorps compatible : Bool) : Bool := inSNSSpecialCorps && compatible

/-- Source: DL 298/2002 [decreto] art. 16 n.º 3 b) (vigor 1900-01-01). Basis of contributions for a hired
special-corps servant who opts for the public social-protection regime: CGA on the remuneration of the original post,
ADSE on the remuneration actually earned. Returns (CGA basis, ADSE basis). -/
def contributionBases (originPay actualPay : Cents) : Cents × Cents := (originPay, actualPay)

/-- Placement at the end of the unpaid leave. -/
inductive Placement | ownService | otherServiceSubRegion | otherServiceRegion
  deriving DecidableEq, Repr

/-- Source: DL 298/2002 [decreto] art. 16 n.º 4 (vigor 1900-01-01). Order of placement after the leave: the original
service (for funcionários, if need be in a post to be extinguished; for agentes, when the service needs staff), else a
service of the same health sub-region, else of the same region. -/
def placementAfterLeave (originAvailable subRegionAvailable : Bool) : Placement :=
  if originAvailable then .ownService
  else if subRegionAvailable then .otherServiceSubRegion
  else .otherServiceRegion

/-- Source: DL 298/2002 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Comissão de serviço of State, local-authority,
institute or public-company staff for specific functions: at most three years (36 months). -/
def comissaoValid (eligibleOrigin : Bool) (months : Nat) : Bool := eligibleOrigin && months ≤ 36

/-- Source: DL 298/2002 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Monthly CGA remittance: equal to the
contributions deducted from the staff of art. 15 n.º 1 and of those who opted under art. 16 n.º 3 b), sent together
with those contributions. -/
def cgaRemittance (deductedArt15 deductedOpted : Cents) : Cents := deductedArt15 + deductedOpted

/-! ## Regulamento interno (decreto art. 20) -/

/-- Source: DL 298/2002 [decreto] art. 20 (vigor 1900-01-01). The first regulamento interno goes to the general
assembly within 90 days of the election of the board. -/
def regInternoOnTime (boardElectedOn submittedOn : Date) : Prop :=
  withinDays boardElectedOn 90 submittedOn

/-! ## Shares (anexo art. 4) -/

/-- Source: DL 298/2002 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Number of shares. -/
def shareCount : Nat := 4988

/-- Source: DL 298/2002 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Nominal value of each share: 10 000 €. -/
def shareNominal : Cents := 1000000

/-- Source: DL 298/2002 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Initial capital in the Estatutos: 49 880 000 €. -/
def statutesCapital : Cents := 4988000000

theorem capital_consistent :
    initialCapital = statutesCapital ∧ statutesCapital = (shareCount : Int) * shareNominal := by decide

/-- Who may hold shares. -/
inductive Holder | state | publicCapitalCompany | other
  deriving DecidableEq, Repr

/-- Source: DL 298/2002 [anexo] art. 4 n.º 4 (vigor 1900-01-01). Shares belong only to the State and to companies of
exclusively public capital. -/
def mayHold : Holder → Bool
  | .state | .publicCapitalCompany => true
  | .other => false

/-- Source: DL 298/2002 [anexo] art. 4 n.º 5 (vigor 1900-01-01). One vote for each 100 shares. -/
def votes (shares : Nat) : Nat := shares / 100

theorem total_votes : votes shareCount = 49 ∧ shareCount - 100 * votes shareCount = 88 := by decide

theorem small_holder_no_vote (s : Nat) (h : s < 100) : votes s = 0 := by
  unfold votes; omega

/-- Source: DL 298/2002 [anexo] art. 4 n.º 6 (vigor 1900-01-01). Pre-emption: each shareholder may take a share of
the offered block proportional to its holding, at nominal value. Returns (shares, price). Shares rounded down. -/
def preemptionEntitlement (holding totalOthers offered : Nat) : Nat × Cents :=
  let n := if totalOthers = 0 then 0 else offered * holding / totalOthers
  (n, (n : Int) * shareNominal)

/-- Source: DL 298/2002 [anexo] art. 4 n.º 7 (vigor 1900-01-01); DL 298/2002 [anexo] art. 4 n.º 8
(vigor 1900-01-01). After notice by registered letter with acknowledgment of receipt, pre-emption is exercised within
15 working days; if it is not, the seller may transfer freely, but only to an eligible holder (n.º 4). -/
def mayTransferFreely (properNotice : Bool) (workingDaysElapsed : Nat) (preemptionExercised : Bool)
    (buyer : Holder) : Bool :=
  properNotice && workingDaysElapsed > 15 && !preemptionExercised && mayHold buyer

theorem free_transfer_never_to_private (n : Bool) (w : Nat) (e : Bool) :
    mayTransferFreely n w e .other = false := by
  unfold mayTransferFreely mayHold; simp

/-! ## Mesa of the general assembly, board, fiscal único (anexo arts. 8, 10, 12, 17) -/

/-- Source: DL 298/2002 [anexo] art. 8 n.º 1 (vigor 1900-01-01); DL 298/2002 [anexo] art. 8 n.º 2
(vigor 1900-01-01). Mesa: a president and a secretary, elected for three years, renewable without limit, holding
office until the successors take office. -/
def mesaValid (members termYears : Nat) : Bool := members == 2 && termYears == 3

/-- Source: DL 298/2002 [anexo] art. 8 n.º 2 (vigor 1900-01-01); DL 298/2002 [anexo] art. 10 n.º 4
(vigor 1900-01-01); DL 298/2002 [anexo] art. 17 n.º 4 (vigor 1900-01-01). Holdover: the outgoing member stays in
office until the successor takes office. -/
def inOffice (termEnded successorTookOffice : Bool) : Bool := !termEnded || !successorTookOffice

/-- Source: DL 298/2002 [anexo] art. 10 n.º 1 (vigor 1900-01-01); DL 298/2002 [anexo] art. 10 n.º 2
(vigor 1900-01-01). Board of at most five members, including ex officio the members of the technical direction. -/
def boardCompositionValid (members technicalDirection : Nat) : Bool :=
  members ≤ 5 && technicalDirection ≤ members

/-- Source: DL 298/2002 [anexo] art. 10 n.º 4 (vigor 1900-01-01). An administrator's mandate ends three years after
the start, or earlier with the end of the president's mandate (dates as day numbers). -/
def mandateEnd (startDay presidentEndDay : Nat) : Nat := min (startDay + 3 * 365) presidentEndDay

/-- Source: DL 298/2002 [anexo] art. 10 n.º 5 (vigor 1900-01-01). Just cause is presumed when the dismissal rests on
breach of law or regulation, or serious breach of management duties (including contratos-programa). -/
def justCausePresumed (breachOfLaw seriousBreachOfDuties : Bool) : Bool := breachOfLaw || seriousBreachOfDuties

/-- Source: DL 298/2002 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Dismissal without just cause: remaining periodic
remuneration to the end of the mandate, capped at 12 months, minus the remuneration earned in that period from
subordinate work or management functions (floored at zero, a reading). -/
def dismissalIndemnity (justCause : Bool) (monthlyPay : Cents) (remainingMonths : Nat) (earnedElsewhere : Cents) :
    Cents :=
  if justCause then 0 else max 0 (monthlyPay * (min remainingMonths 12 : Nat) - earnedElsewhere)

/-- The indemnity never exceeds twelve months of remuneration, however long the mandate still had to run. -/
theorem indemnity_capped (jc : Bool) (p : Cents) (m : Nat) (e : Cents) (hp : 0 ≤ p) (he : 0 ≤ e) :
    dismissalIndemnity jc p m e ≤ 12 * p := by
  unfold dismissalIndemnity
  have hm : ((min m 12 : Nat) : Int) ≤ 12 := by
    have : min m 12 ≤ 12 := Nat.min_le_right m 12
    exact_mod_cast this
  have h0 : (0 : Int) ≤ ((min m 12 : Nat) : Int) := Int.natCast_nonneg _
  have : p * ((min m 12 : Nat) : Int) ≤ p * 12 := Int.mul_le_mul_of_nonneg_left hm hp
  have he' : (0 : Int) ≤ e := he
  generalize p * ((min m 12 : Nat) : Int) = x at *
  unfold Cents at *
  split <;> omega

/-- Source: DL 298/2002 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Quorum: a majority of the board members present. -/
def quorum (members present : Nat) : Bool := 2 * present > members

/-- Source: DL 298/2002 [anexo] art. 12 n.º 3 (vigor 1900-01-01). At most one administrator represented per
meeting. -/
def representationOk (representedAdministrators : Nat) : Bool := representedAdministrators ≤ 1

/-- Source: DL 298/2002 [anexo] art. 12 n.º 5 (vigor 1900-01-01); DL 298/2002 [anexo] art. 10 n.º 1
(vigor 1900-01-01). A motion passes with more votes for than against; on a tie the president's vote decides. -/
def boardPasses (members present votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  quorum members present && (votesFor > votesAgainst || (votesFor == votesAgainst && presidentFor))

/-- Source: DL 298/2002 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Weekly meetings; extraordinary when convened by the
president at the request of two administrators or of the fiscal único. -/
def extraordinaryMeetingRequestOk (requestingAdministrators : Nat) (byFiscal : Bool) : Bool :=
  requestingAdministrators ≥ 2 || byFiscal

/-- Source: DL 298/2002 [anexo] art. 12 n.º 4 (vigor 1900-01-01); DL 298/2002 [anexo] art. 12 n.º 6
(vigor 1900-01-01). An absent member may vote by letter to the president only on resolutions the president deems
urgent; a member with a conflict of interest takes no part. -/
def mayVote (present urgentAndByLetter conflict : Bool) : Bool :=
  !conflict && (present || urgentAndByLetter)

/-- Source: DL 298/2002 [anexo] art. 17 n.º 1 (vigor 1900-01-01); DL 298/2002 [anexo] art. 17 n.º 2
(vigor 1900-01-01); DL 298/2002 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Fiscal único and its substitute are ROC
or ROC firms; three-year mandate renewable only once. -/
def fiscalValid (isROC substituteIsROC : Bool) (consecutiveMandates : Nat) : Bool :=
  isROC && substituteIsROC && 1 ≤ consecutiveMandates && consecutiveMandates ≤ 2

/-- Maximum consecutive service of a fiscal único: six years. -/
theorem fiscal_max_six_years (r s : Bool) (n : Nat) (h : fiscalValid r s n = true) : 3 * n ≤ 6 := by
  unfold fiscalValid at h; simp at h; omega

/-- Source: DL 298/2002 [anexo] art. 18 n.º 2 a) (vigor 1900-01-01). The fiscal único examines the books at least
once a month. -/
def bookExaminationOk (monthsElapsed : Nat) (examinedInMonth : Nat → Bool) : Bool :=
  (List.range monthsElapsed).all examinedInMonth

/-! ## Conselho consultivo (anexo art. 19) -/

/-- Source: DL 298/2002 [anexo] art. 19 n.º 2 (vigor 1900-01-01). Composition: president, municipal assembly, ARS
LVT, users, workers, volunteers (only where there are volunteers), and two health professionals co-opted. -/
def consultiveSize (hasVolunteers : Bool) : Nat := 5 + (if hasVolunteers then 1 else 0) + 2

/-- Source: DL 298/2002 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Extraordinary meeting: convened by the president
on his own initiative or at the request of at least four members, always with the agenda. -/
def extraordinaryConsultiveOk (presidentInitiative : Bool) (requesting : Nat) (agendaGiven : Bool) : Bool :=
  agendaGiven && (presidentInitiative || requesting ≥ 4)

/-- Source: DL 298/2002 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Ordinary meetings each quarter: the duty for a
year is met when each of its four quarters had a meeting. -/
def quarterlyMeetingsOk (meetingInQuarter : Fin 4 → Bool) : Bool :=
  meetingInQuarter 0 && meetingInQuarter 1 && meetingInQuarter 2 && meetingInQuarter 3

/-- Source: DL 298/2002 [anexo] art. 19 n.º 5 (vigor 1900-01-01). Mandate: unpaid, three years; a member replaced
mid-term is succeeded only to complete the running mandate. Returns (remuneration, year the mandate ends). -/
def consultiveMandate (startYear : Nat) (replacingRunningMandateEndingIn : Option Nat) : Cents × Nat :=
  (0, replacingRunningMandateEndingIn.getD (startYear + 3))

/-- Four requesting members are a majority of a 7-member council but only half of an 8-member one. -/
theorem four_requesters_share :
    2 * 4 > consultiveSize false ∧ 2 * 4 = consultiveSize true := by decide

end Law.Acts.DL_298_2002.P007
