import Law.Common

/-!
# DL 132/2025 — Agência para a Investigação e Inovação (AI², E. P. E.), batch 007

Decreto-Lei n.º 132/2025 (DR I 2025-12-24): creates AI², E. P. E. by merging FCT, I. P. and transforming
ANI, S. A.; the annex holds its statutes.

## Articles formalized
* [decreto] 7 (internal regulation: author, homologation by three ministers, 180 days from 2026-01-01),
  15 (nominative list: who submits, approval, notification and publication within 40 days of entry into force),
  17 (mobility competence before/after AI² exists; destination of FCT workers in special situations),
  20 (first five-year contract-programme to be signed by 2027-01-01).
* [anexo] 3 (contract-programme: mandatory contents, 5-year duration, signed ≥ 6 months ahead; mission letter
  must cover n.º 3 a) and c)), 5 (statutory capital € 5 176 376,50, 100 % State; changes by joint despacho),
  9 (board mandate 5 years, renewable once; holdover; vacancy filled for the rest of the mandate),
  13 (board meetings: periodicity, convening, quorum, proxies, majority, casting vote, definitive absence),
  17 (fiscal único: ROC/SROC, 3 years renewable once, mandatory substitute, holdover).

## Modelling choices and readings
* Dates (read from the DB in this session): publication 2025-12-24, so entry into force 2025-12-25 and general
  effects 2026-01-01 ([decreto] art. 23 n.º 1); art. 15 and art. 17 n.º 1 take effect at entry into force
  (art. 23 n.º 2). Local defs carry their own Source line.
* Periods in days are counted as calendar days, the start day excluded (`Date.addDays`); a working-day reading
  (CPA) would push the art. 7 / art. 15 dates later — not encoded. "Até um ano após 1 de janeiro de 2026"
  is read as ending on 2027-01-01.
* Art. 17 n.º 1 "até à criação da AI2": AI² is read as created on 2026-01-01, the general effects date
  (art. 2 has no own date); `aiCreation` is the parameter that can be changed.
* Anexo art. 13 n.º 1 "pelo menos quinzenalmente": a fixed ordinary period of at most 15 days.
  n.º 3 "presença da maioria dos seus membros": main reading counts physically present members only
  (`quorumPresent`); the alternative counting represented members (`quorumWithProxies`) is shown to differ.
  Board size 5 is taken from anexo art. 8 n.º 1 (local def). n.º 5 "maioria dos votos expressos": for > against,
  abstentions not counted; n.º 6 casting vote read as deciding a tie in the direction the president voted.
* Anexo art. 9 n.º 1 / art. 17 n.º 2 "renovável uma única vez": at most two consecutive mandates.
  Whether a partial mandate served after a vacancy (art. 9 n.º 3) counts as one is not said: input `priorMandates`.
* Facts left to judgment or to acts (despachos, "justificada") are Bool inputs.

## Findings
None.

## Notes (not findings)
* Art. 20 vs anexo art. 3 n.º 5: the first contract may be signed up to 2027-01-01, i.e. inside its own
  period if that period starts on 2026-01-01; n.º 5 speaks of "o próximo contrato-programa", so it governs later
  contracts and art. 20 is the special transitional rule (`art20_allows_signature_inside_period`).
* Anexo art. 13: proxies are not limited per representative. Under the alternative quorum reading one member
  holding two proxies would make the board "function" alone (`quorum_readings_differ`); under the main reading
  three members must be present. With abstentions a single favourable vote can carry a resolution
  (`single_vote_can_carry`).
* Anexo art. 9 n.º 2 / art. 17 n.º 5: holdover has no time limit, so actual tenure can exceed 10 / 6 years.
* Art. 3 n.º 3 b) says "unidade de promoção da inovação" while a) says "unidade de promoção da investigação":
  drafting slip, no effect on the checklist.

## Left out
Art. 7 n.º 2 (contents of the regulation), art. 15 n.º 2 references to Lei 35/2014 art. 4 and Lei 12-A/2008
art. 109, art. 17 references to arts. 13.º ff. and Lei 25/2017 (content not modelled), anexo art. 3 n.ºs 1, 2, 7
(autonomy), anexo art. 17 n.ºs 1 and 3 (function; remuneration set in the despacho).
-/

namespace Law.Acts.DL_132_2025.P007

open Law

/-! ## Common: dates, ministers -/

/-- Source: DL 132/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Entry into force: day after publication (2025-12-24). -/
def entryIntoForce : Date := ⟨2025, 12, 25⟩

/-- Source: DL 132/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). General date of production of effects. -/
def effectsDate : Date := ⟨2026, 1, 1⟩

/-- The three governmental areas whose members act jointly in this act. -/
inductive Minister where
  | finance
  | economy
  | scienceInnovation
  deriving DecidableEq, Repr

/-- A joint act signed by all three members of the Government (finance, economy, science and innovation). -/
def allThree (signed : Minister → Bool) : Bool :=
  signed .finance && signed .economy && signed .scienceInnovation

/-- Add `k` calendar months, clamping the day to the month end. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar months (valid dates, `k` < 12·year), clamping the day to the month end. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## [decreto] art. 7 — internal regulation -/

/-- Source: DL 132/2025 [decreto] art. 7 n.º 1 (vigor 1900-01-01). 180 days from the effects date (2026-01-01). -/
def regulationDeadline : Date := Date.addDays effectsDate 180

/-- Source: DL 132/2025 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Regulation drawn up by the board, submitted for
homologation by the three ministers, within 180 days of the effects date. -/
def regulationCompliant (draftedByBoard : Bool) (homologatedBy : Minister → Bool) (submitted : Date) : Bool :=
  draftedByBoard && allThree homologatedBy && decide (submitted ≤ regulationDeadline)

theorem regulation_deadline_is_june_30 : regulationDeadline = ⟨2026, 6, 30⟩ := by decide +kernel

/-! ## [decreto] art. 15 — nominative list -/

/-- Source: DL 132/2025 [decreto] art. 15 n.º 2 (vigor 1900-01-01). At most 40 days from entry into force. -/
def listDeadline : Date := Date.addDays entryIntoForce 40

/-- Source: DL 132/2025 [decreto] art. 15 n.ºs 1-2 (vigor 1900-01-01). The list is submitted jointly by the FCT
council president and the ANI board president, approved by despacho of the three ministers, notified to every worker
and made public, both no later than 40 days after entry into force. -/
def listCompliant (submittedByFCT submittedByANI : Bool) (approvedBy : Minister → Bool)
    (allNotified : Bool) (lastNotification published : Date) : Bool :=
  submittedByFCT && submittedByANI && allThree approvedBy && allNotified &&
    decide (lastNotification ≤ listDeadline) && decide (published ≤ listDeadline)

theorem list_deadline_is_feb_3 : listDeadline = ⟨2026, 2, 3⟩ := by decide +kernel

/-- The list may still be published after AI² starts producing effects (2026-01-01). -/
theorem list_deadline_after_effects : effectsDate < listDeadline := by decide +kernel

/-! ## [decreto] art. 17 — workers -/

/-- Source: DL 132/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Read as the date AI² exists (general effects). -/
def aiCreation : Date := effectsDate

/-- Who authorises mobility during the fusion. -/
inductive MobilityAuthority where
  | fctTopOrgan
  | ai2Board
  deriving DecidableEq, Repr

/-- Source: DL 132/2025 [decreto] art. 17 n.º 1 (vigor 2026-05-27). Mobility is authorised by FCT's top organ until
AI² is created, by AI²'s board from then on. -/
def mobilityAuthority (d : Date) : MobilityAuthority :=
  if d < aiCreation then .fctTopOrgan else .ai2Board

/-- Special situations of workers dealt with in art. 17 n.ºs 2-8. -/
inductive Situation where
  /-- FCT worker still in mobility elsewhere at the despacho declaring the fusion concluded (n.º 2). -/
  | outboundMobilityAtConclusion
  /-- FCT worker in a managerial commission, a Government office or public-interest assignment elsewhere (n.º 3). -/
  | outboundCommissionOfficeOrAssignment
  /-- Worker of another body in mobility or public-interest assignment at FCT at the start of the fusion (n.º 4). -/
  | inboundMobilityOrAssignment
  /-- FCT worker elsewhere in a trial period or commission that fails / ends (n.ºs 5-6). -/
  | failedTrialOrEndedCommission
  /-- FCT worker on unpaid leave at the start of the fusion (n.ºs 7-8). -/
  | unpaidLeave
  deriving DecidableEq, Repr

/-- Where the worker ends up. -/
inductive Destination where
  | ai2
  | hostService          -- the body where the worker exercises functions
  | unchangedSituation   -- current mobility / assignment kept
  | remainsOnLeave
  deriving DecidableEq, Repr

structure Outcome where
  destination : Destination
  /-- keeps category, remuneration position and level held at origin / at the effects date -/
  keepsCategory : Bool
  /-- keeps the transitory functions until they end -/
  keepsTransitoryFunctions : Bool
  /-- arts. 13.º ff. (reassignment procedure) apply -/
  reassignmentRulesApply : Bool
  deriving DecidableEq, Repr

/-- Source: DL 132/2025 [decreto] art. 17 n.ºs 2-8 (vigor 2026-05-27). Destination of workers in special
situations: n.º 2 integrated in the host service keeping category; n.º 3 integrated in AI² keeping transitory
functions; n.º 4 arts. 13 ff. apply without changing the mobility; n.ºs 5-6 integrated in AI² in the category held
at the effects date; n.ºs 7-8 remain on leave (Lei 25/2017 annex art. 8 n.º 1 disapplied), arts. 13-18 apply. -/
def outcome : Situation → Outcome
  | .outboundMobilityAtConclusion => ⟨.hostService, true, false, false⟩
  | .outboundCommissionOfficeOrAssignment => ⟨.ai2, false, true, false⟩
  | .inboundMobilityOrAssignment => ⟨.unchangedSituation, false, false, true⟩
  | .failedTrialOrEndedCommission => ⟨.ai2, true, false, false⟩
  | .unpaidLeave => ⟨.remainsOnLeave, false, false, true⟩

/-- Of the FCT workers serving elsewhere, only those still in mobility when the fusion is declared concluded are
integrated outside AI². -/
theorem only_outbound_mobility_goes_to_host (s : Situation) :
    (outcome s).destination = .hostService ↔ s = .outboundMobilityAtConclusion := by
  cases s <;> decide

theorem mobility_authority_switch :
    mobilityAuthority entryIntoForce = .fctTopOrgan ∧ mobilityAuthority effectsDate = .ai2Board := by decide

/-! ## [anexo] art. 3 and [decreto] art. 20 — contract-programme -/

/-- Source: DL 132/2025 [anexo] art. 3 n.º 4 (vigor 1900-01-01). The contract-programme lasts five years. -/
def contractYears : Nat := 5

/-- Source: DL 132/2025 [anexo] art. 3 n.º 4 (vigor 1900-01-01). End (exclusive) of a period starting at `s`. -/
def periodEnd (s : Date) : Date := addMonths s (12 * contractYears)

/-- Source: DL 132/2025 [anexo] art. 3 n.º 5 (vigor 1900-01-01). Latest signature date of a contract whose period
starts at `nextStart`: at least six months before. -/
def latestSignature (nextStart : Date) : Date := subMonths nextStart 6

/-- Source: DL 132/2025 [anexo] art. 3 n.º 5 (vigor 1900-01-01). Timeliness of a (non-first) contract-programme. -/
def signedInTime (signed nextStart : Date) : Bool := decide (signed ≤ latestSignature nextStart)

/-- Source: DL 132/2025 [anexo] art. 3 n.ºs 3 and 6 (vigor 1900-01-01). Mandatory contents of the contract
(a: areas, domains, promotion unit and goals; b: budget and its distribution; c: accountability mechanisms and
periodicity; d: performance indicators and metrics) and of the mission letter (a and c). -/
structure Contents where
  areasAndGoals : Bool
  budgetDistribution : Bool
  accountability : Bool
  indicators : Bool

def contractComplete (c : Contents) : Bool :=
  c.areasAndGoals && c.budgetDistribution && c.accountability && c.indicators

def missionLetterComplete (c : Contents) : Bool := c.areasAndGoals && c.accountability

/-- Source: DL 132/2025 [decreto] art. 20 (vigor 1900-01-01). The first five-year contract must be signed by one
year after 2026-01-01. -/
def firstContractDeadline : Date := ⟨2027, 1, 1⟩

def firstContractInTime (signed : Date) : Bool := decide (signed ≤ firstContractDeadline)

/-- Every complete contract also satisfies the mission-letter content rule. -/
theorem contract_complete_covers_letter (c : Contents) :
    contractComplete c = true → missionLetterComplete c = true := by
  cases c with
  | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> decide

/-- If the first period started on 2026-01-01, art. 20 allows signing on 2026-12-31, inside that period, which
the n.º 5 timing would not allow for a later contract. -/
theorem art20_allows_signature_inside_period :
    firstContractInTime ⟨2026, 12, 31⟩ = true ∧ signedInTime ⟨2026, 12, 31⟩ ⟨2026, 1, 1⟩ = false := by decide

/-- For a second period starting on 2031-01-01 (if the first ran 2026-2030), the second contract is due by
2030-07-01. -/
theorem second_contract_deadline :
    periodEnd ⟨2026, 1, 1⟩ = ⟨2031, 1, 1⟩ ∧ latestSignature ⟨2031, 1, 1⟩ = ⟨2030, 7, 1⟩ := by decide

/-! ## [anexo] art. 5 — statutory capital -/

/-- Source: DL 132/2025 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Statutory capital € 5 176 376,50, in cents. -/
def statutoryCapital : Cents := 517637650

/-- Source: DL 132/2025 [anexo] art. 5 n.º 1 (vigor 1900-01-01). Share held by the State (100 %, milli-percent). -/
def stateShare : Rate := 100000

/-- Source: DL 132/2025 [anexo] art. 5 n.º 2 (vigor 1900-01-01). The capital may be raised or reduced only by
despacho of the three ministers. -/
def capitalChangeValid (signedBy : Minister → Bool) : Bool := allThree signedBy

/-- The State holds the whole capital. -/
theorem state_holds_all : scaled statutoryCapital stateShare / 100000 = statutoryCapital := by decide

/-! ## [anexo] art. 9 — board mandate -/

/-- Source: DL 132/2025 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Board mandate length in years. -/
def boardMandateYears : Nat := 5

/-- Source: DL 132/2025 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Renewable once: a member who has served
`priorMandates` consecutive mandates may be (re)appointed only if fewer than two. -/
def boardMayBeAppointed (priorMandates : Nat) : Bool := priorMandates < 2

/-- Source: DL 132/2025 [anexo] art. 9 n.º 2 (vigor 1900-01-01). A member stays in office after the mandate until a
new appointment, unless the board is dissolved or the member is dismissed or resigns. -/
def boardInOffice (d mandateEnd : Date) (newAppointed dissolved dismissed resigned : Bool) : Bool :=
  !(dissolved || dismissed || resigned) && (decide (d < mandateEnd) || !newAppointed)

/-- Source: DL 132/2025 [anexo] art. 9 n.º 3 (vigor 1900-01-01). A substitute after a vacancy serves until the end of
the sitting members' mandate (not a fresh five years). -/
def substituteMandateEnd (sittingMandateEnd _substituteAppointed : Date) : Date := sittingMandateEnd

/-- At most ten years by mandates (two of five), holdover excluded. -/
theorem board_max_by_mandates :
    ∀ n, boardMayBeAppointed n = true → (n + 1) * boardMandateYears ≤ 10 := by
  intro n h; simp [boardMayBeAppointed] at h; unfold boardMandateYears; omega

/-- Holdover has no time limit: with no new appointment, a member is in office on any later date. -/
theorem holdover_unbounded (d e : Date) : boardInOffice d e false false false false = true := by
  simp [boardInOffice]

/-! ## [anexo] art. 13 — board functioning -/

/-- Source: DL 132/2025 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Board: president, two vice-presidents, two
executive members. -/
def boardSize : Nat := 5

/-- Source: DL 132/2025 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Ordinary meetings at least fortnightly. -/
def ordinaryPeriodValid (periodDays : Nat) : Bool := periodDays ≤ 15

/-- Source: DL 132/2025 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Extraordinary meeting convened by the president
or by two administrators. -/
def extraordinaryValid (byPresident : Bool) (convokingAdmins : Nat) : Bool :=
  byPresident || decide (2 ≤ convokingAdmins)

/-- Source: DL 132/2025 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Main reading: a majority of members present. -/
def quorumPresent (present : Nat) : Bool := decide (boardSize < 2 * present)

/-- Source: DL 132/2025 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Alternative reading: represented members count. -/
def quorumWithProxies (present represented : Nat) : Bool := decide (boardSize < 2 * (present + represented))

/-- Source: DL 132/2025 [anexo] art. 13 n.º 4 (vigor 1900-01-01). A proxy is valid if given to another
administrator by letter to the president and the instrument has not been used before. -/
def proxyValid (toAdministrator letterToPresident : Bool) (timesUsedBefore : Nat) : Bool :=
  toAdministrator && letterToPresident && timesUsedBefore == 0

/-- Source: DL 132/2025 [anexo] art. 13 n.ºs 5-6 (vigor 1900-01-01). Majority of votes expressed by members present
or represented; a tie is decided by the president's casting vote (`presidentFor`: `some true` for, `some false`
against, `none` abstained/absent). -/
def resolutionPasses (votesFor votesAgainst : Nat) (presidentFor : Option Bool) : Bool :=
  decide (votesAgainst < votesFor) || (votesFor == votesAgainst && presidentFor == some true)

/-- Source: DL 132/2025 [anexo] art. 13 n.º 7 (vigor 1900-01-01). Within one year, two consecutive or four
interpolated unjustified absences allow (not oblige) the board to declare definitive absence. `absences` lists the
member's meetings in the year, `true` = unjustified absence. -/
def twoConsecutive : List Bool → Bool
  | a :: b :: rest => (a && b) || twoConsecutive (b :: rest)
  | _ => false

def mayDeclareDefinitiveAbsence (absences : List Bool) : Bool :=
  twoConsecutive absences || decide (4 ≤ (absences.filter id).length)

/-- The quorum is three members. -/
theorem quorum_is_three (p : Nat) : quorumPresent p = true ↔ 3 ≤ p := by
  simp [quorumPresent, boardSize]; omega

/-- The two quorum readings part when proxies are counted: one member present with two proxies. -/
theorem quorum_readings_differ : quorumWithProxies 1 2 = true ∧ quorumPresent 1 = false := by decide

/-- With abstentions, one favourable vote and none against carries a resolution. -/
theorem single_vote_can_carry : resolutionPasses 1 0 none = true := by decide

/-- The casting vote decides only ties; it never overturns a majority against. -/
theorem casting_vote_only_on_ties (f a : Nat) (p : Option Bool) (h : f < a) :
    resolutionPasses f a p = false := by
  simp [resolutionPasses]; omega

/-- Three scattered unjustified absences are not enough. -/
theorem three_scattered_not_enough :
    mayDeclareDefinitiveAbsence [true, false, true, false, true] = false := by decide

/-! ## [anexo] art. 17 — fiscal único -/

/-- Source: DL 132/2025 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Mandate length in years. -/
def auditorMandateYears : Nat := 3

/-- Kind of auditor. -/
inductive AuditorKind where
  | roc
  | sroc
  | other
  deriving DecidableEq, Repr

def isStatutoryAuditor : AuditorKind → Bool
  | .roc | .sroc => true
  | .other => false

/-- Source: DL 132/2025 [anexo] art. 17 n.ºs 2 and 4 (vigor 1900-01-01). Appointment valid: joint despacho of the
three ministers, holder and substitute both ROC or SROC, and at most one renewal (fewer than two prior
consecutive mandates). -/
def auditorAppointmentValid (signedBy : Minister → Bool) (holder : AuditorKind)
    (substitute : Option AuditorKind) (priorMandates : Nat) : Bool :=
  allThree signedBy && isStatutoryAuditor holder &&
    (match substitute with
     | some k => isStatutoryAuditor k
     | none => false) &&
    decide (priorMandates < 2)

/-- Source: DL 132/2025 [anexo] art. 17 n.º 5 (vigor 1900-01-01). After the mandate ends the auditor stays until
the successor takes office. -/
def auditorInOffice (d mandateEnd : Date) (successorTookOffice : Bool) : Bool :=
  decide (d < mandateEnd) || !successorTookOffice

/-- Without a substitute no appointment is valid. -/
theorem substitute_mandatory (s : Minister → Bool) (h : AuditorKind) (n : Nat) :
    auditorAppointmentValid s h none n = false := by
  simp [auditorAppointmentValid]

/-- At most six years by mandates. -/
theorem auditor_max_by_mandates (s : Minister → Bool) (h : AuditorKind) (k : Option AuditorKind) (n : Nat) :
    auditorAppointmentValid s h k n = true → (n + 1) * auditorMandateYears ≤ 6 := by
  intro hv
  simp [auditorAppointmentValid] at hv
  unfold auditorMandateYears; omega

end Law.Acts.DL_132_2025.P007
