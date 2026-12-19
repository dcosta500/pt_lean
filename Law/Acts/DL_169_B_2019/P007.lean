import Law.Common

/-!
# DL 169-B/2019 (orgânica do XXII Governo; regras de procedimento legislativo do Governo), batch 007

## Articles formalized
* decreto art. 52 n.ºs 1 and 3: transposition of EU acts: information within eight days of the JOUE publication;
  draft sent for agenda at least six months before the end of the transposition period.
* decreto art. 55 n.ºs 1-3: prior legislative impact assessment (AIL): which projects, 5-day period from the
  request of the SEPCM's office, exceptional extension; reports sent to the AR only on its request.
* decreto art. 63: pareceres: request by the date of submission, rejection if no request is attached,
  8 / 3 (urgent) days, extension, fallback to circulation, late parecer of the four listed ministers up to the
  start of the Council of Ministers meeting, n.º 6 start-shift for art. 60 n.º 1 / art. 62 n.º 1 pareceres.
* decreto art. 65: circulation of at least 10 consecutive days, extension, urgency (prolong, shorten, dispense).
* decreto art. 69: reunião de Secretárias/os de Estado: quorum and consensus-or-vote.
* decreto art. 74: Conselho de Ministros: quorum, consensus-or-vote, voters, casting vote of the Primeiro-Ministro,
  written deliberation.
* decreto art. 77 n.º 2-3: signature within three days, possibly at the approving meeting.
* anexo art. 12: when an amended act must be republished.
* anexo art. 23: numerals in words or in digits.

## Modelling choices and readings
* Periods other than art. 65 ("consecutivos") and art. 52 n.º 3 (months) are counted as plain day indices
  (`Nat`): the act does not say whether they are calendar or working days; art. 52 n.º 1 uses calendar days.
* Art. 52 n.º 3 "seis meses relativamente ao final do prazo": counting forward from the submission
  (`timelyForward`) and backward from the end (`timelyBackward`) give different answers at month ends, because
  month arithmetic clamps the day; `art52_readings_differ` (31 Aug 2020 vs end 28 Feb 2021). Generic, a note.
* Art. 69 and 74 say when a vote is held but not what majority wins it. We read "maioria simples dos votos"
  for both; the casting vote exists only in the Conselho de Ministros (art. 74 n.º 3), so a tied vote fails in
  the reunião de Secretárias/os de Estado (`rse_tie_fails`, `cm_tie_pm_decides`).
* Art. 74 n.º 3 gives a vote to secretaries of state "nas condições previstas no n.º 2 do artigo 2.º", but
  art. 2 in the DB has no numbered paragraphs (only the list a)-s) of 19 ministers). The qualifying secretaries
  of state are therefore an input count. Dangling reference in the DB text: a note, not a finding.
* Art. 74 n.º 4: a written deliberation needs the PM and every minister; voting secretaries of state are not
  required (the count of qualifying secretaries does not enter `writtenDeliberationValid`).
* Anexo art. 12 a) "mais de três alterações": `amendments` counts the amendments to the act in force, including
  the one being made. b) "mais de 20 %" is strict: `5 · amendedArticles > totalArticles`.
* Anexo art. 23 n.º 1 says both "recorrer-se ao uso de algarismos" and "por extenso até ao número nove"; read as
  words for 0-9 and digits from 10, with the n.º 2 exceptions always in digits.
* Note: the act itself writes "5 dias" (art. 55 n.º 2) where anexo art. 23 n.º 1 asks for words
  (`art55_numeral_slip`); a harmless drafting slip, not a finding.

## Findings
None.

## Left out
* Art. 52 n.º 2 (automated notification mechanisms) and art. 77 n.ºs 1 and 4 (who introduces amendments, sending
  to the AR): organisational, no decidable condition.
* Art. 84 is triaged (transitional budget rules for 2019/2020).
-/

namespace Law.Acts.DL_169_B_2019.P007

open Law

/-! ## Month arithmetic (for art. 52 n.º 3) -/

/-- Add `k` months, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` months, clamping the day to the length of the target month. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 52 — transposition of EU acts -/

/-- Source: DL 169-B/2019 [decreto] art. 52 n.º 1 (vigor 1900-01-01). The MENE informs the competent ministers and the SEPCM of the transposition period within eight days of the JOUE publication. -/
def informTimely (joPublication informDate : Date) : Bool :=
  decide (informDate ≤ joPublication.addDays 8)

/-- Source: DL 169-B/2019 [decreto] art. 52 n.º 3 (vigor 1900-01-01). Draft sent for agenda at least six months before the end of the transposition period, counting forward from the submission. -/
def timelyForward (submission transpositionEnd : Date) : Bool :=
  decide (addMonths submission 6 ≤ transpositionEnd)

/-- Source: DL 169-B/2019 [decreto] art. 52 n.º 3 (vigor 1900-01-01). Same rule, counting the six months backward from the end of the transposition period. -/
def timelyBackward (submission transpositionEnd : Date) : Bool :=
  decide (submission ≤ subMonths transpositionEnd 6)

/-- The two month-counting readings of art. 52 n.º 3 differ at month ends. -/
theorem art52_readings_differ :
    timelyForward ⟨2020, 8, 31⟩ ⟨2021, 2, 28⟩ = true ∧
    timelyBackward ⟨2020, 8, 31⟩ ⟨2021, 2, 28⟩ = false := by decide

/-! ## Art. 55 — prior legislative impact assessment -/

/-- Source: DL 169-B/2019 [decreto] art. 55 n.º 1 (vigor 1900-01-01). Every draft normative act of the Government is subject to prior impact assessment. -/
def ailRequired (isGovernmentNormativeDraft : Bool) : Bool := isGovernmentNormativeDraft

/-- Source: DL 169-B/2019 [decreto] art. 55 n.º 2 (vigor 1900-01-01). The UTAIL assessment period ends 5 days after the request of the SEPCM's office, plus any exceptional extension granted by the SEPCM. -/
def ailTermEnd (requestDay extension : Nat) : Nat := requestDay + 5 + extension

/-- Source: DL 169-B/2019 [decreto] art. 55 n.º 2 (vigor 1900-01-01). The assessment is on time iff delivered by the end of the (possibly extended) period. -/
def ailTimely (requestDay extension deliveryDay : Nat) : Bool :=
  decide (deliveryDay ≤ ailTermEnd requestDay extension)

/-- Source: DL 169-B/2019 [decreto] art. 55 n.º 3 (vigor 1900-01-01). AIL reports on draft government bills may be sent to the AR, only on request of the AR. -/
def ailReportMaySendToAR (isDraftBill arRequested : Bool) : Bool := isDraftBill && arRequested

/-! ## Art. 63 — pareceres -/

/-- Source: DL 169-B/2019 [decreto] art. 63 n.ºs 1-2 (vigor 1900-01-01). A project needing a parecer is accepted only if the request for the parecer, made by the submission date, is attached; otherwise it is rejected and returned to the ministerial office. -/
def projectAccepted (parecerRequired requestAttached : Bool) (requestDay submissionDay : Nat) : Bool :=
  !parecerRequired || (requestAttached && decide (requestDay ≤ submissionDay))

/-- Source: DL 169-B/2019 [decreto] art. 63 n.º 3 (vigor 1900-01-01). Base period: eight days, or three in case of urgency. -/
def parecerPeriod (urgent : Bool) : Nat := if urgent then 3 else 8

/-- Source: DL 169-B/2019 [decreto] art. 63 n.ºs 3 and 6 (vigor 1900-01-01). Last day for the parecer: counted from the proponent's request, or — for the pareceres of art. 60 n.º 1 and art. 62 n.º 1 — from the end of the art. 55 n.º 2 period; plus any exceptional SEPCM extension. -/
def parecerDeadline (requestDay : Nat) (urgent : Bool) (extension : Nat)
    (dependsOnAIL : Bool) (ailEnd : Nat) : Nat :=
  (if dependsOnAIL then ailEnd else requestDay) + parecerPeriod urgent + extension

/-- Source: DL 169-B/2019 [decreto] art. 63 n.º 4 (vigor 1900-01-01). If the parecer is not issued within the period, the proponent may send the project for circulation and agenda. -/
def maySendWithoutParecer (deadline today : Nat) (issued : Bool) : Bool :=
  !issued && decide (deadline < today)

/-- The ministers named in art. 63 n.º 5. -/
inductive Minister
  | negociosEstrangeiros | presidencia | financas | modernizacao | other
  deriving DecidableEq, Repr

/-- Source: DL 169-B/2019 [decreto] art. 63 n.º 5 (vigor 1900-01-01). Once the project went to circulation without the parecer, the parecer of the MENE, MEP, MEF or MMEAP may still be given until the start of the Council of Ministers meeting. -/
def lateParecerAdmissible (m : Minister) (sentWithoutParecer : Bool) (day cmStart : Nat) : Bool :=
  sentWithoutParecer && m != .other && decide (day ≤ cmStart)

/-- Source: DL 169-B/2019 [decreto] art. 63 n.º 7 (vigor 1900-01-01). A missing final AIL report does not bar the MEP or MMEAP parecer within the n.º 6 period: admissibility ignores whether the report was issued. -/
def ailDependentParecerAdmissible (m : Minister) (_ailReportIssued : Bool) (day deadline : Nat) : Bool :=
  (m == .presidencia || m == .modernizacao) && decide (day ≤ deadline)

/-- With requests on the same day and no extensions, an AIL-dependent parecer is due 13 days (8 urgent) after
the request, against 8 (3) for the others: n.º 6 adds exactly the five days of art. 55 n.º 2. -/
theorem ail_shift_five_days (r : Nat) (urgent : Bool) :
    parecerDeadline r urgent 0 true (ailTermEnd r 0) = parecerDeadline r urgent 0 false 0 + 5 := by
  cases urgent <;> simp [parecerDeadline, ailTermEnd, parecerPeriod] <;> omega

/-- The proponent can never bypass the parecer before the (possibly extended) period has run. -/
theorem no_bypass_before_deadline (r ext ail today : Nat) (u dep : Bool)
    (h : today ≤ parecerDeadline r u ext dep ail) :
    maySendWithoutParecer (parecerDeadline r u ext dep ail) today false = false := by
  simp [maySendWithoutParecer]; omega

/-! ## Art. 65 — circulation -/

/-- Urgency decisions of the MEP (or her delegate) under art. 65 n.º 2. -/
inductive CirculationDecision
  | none
  | prolonged (extraDays : Nat)
  | shortened (days : Nat)
  | dispensed
  deriving DecidableEq, Repr

/-- Source: DL 169-B/2019 [decreto] art. 65 n.ºs 1-2 (vigor 1900-01-01). Minimum circulation in consecutive days: 10 plus any SEPCM extension; an urgency decision (only valid in a case of exceptional urgency) may prolong, shorten or dispense it. -/
def minCirculationDays (sepcmExtension : Nat) (exceptionalUrgency : Bool) (d : CirculationDecision) : Nat :=
  match (if exceptionalUrgency then d else .none) with
  | .none => 10 + sepcmExtension
  | .prolonged e => 10 + sepcmExtension + e
  | .shortened k => min k (10 + sepcmExtension)
  | .dispensed => 0

/-- Outside exceptional urgency circulation lasts at least 10 consecutive days, whatever is decided. -/
theorem circulation_floor (ext : Nat) (d : CirculationDecision) :
    10 ≤ minCirculationDays ext false d := by
  simp [minCirculationDays]

/-! ## Arts. 69 and 74 — deliberations -/

/-- Source: DL 169-B/2019 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Also art. 74 n.º 1. Quorum: a majority of the members with a right to vote is present. -/
def quorate (votingMembers present : Nat) : Bool := decide (votingMembers < 2 * present)

/-- How a deliberation is taken: by consensus unless the chair opts for a vote. -/
inductive Mode | consensus | vote
  deriving DecidableEq, Repr

/-- Source: DL 169-B/2019 [decreto] art. 69 n.º 2 (vigor 1900-01-01). Also art. 74 n.º 2. Consensus, unless the MEP (resp. the PM) opts for a vote. -/
def mode (chairOptsForVote : Bool) : Mode := if chairOptsForVote then .vote else .consensus

/-- Source: DL 169-B/2019 [decreto] art. 69 n.ºs 1-2 (vigor 1900-01-01). Reunião de Secretárias/os de Estado: valid if quorate; by consensus, or, if the MEP calls a vote, by simple majority of the votes (no casting vote). -/
def rseApproves (votingMembers present : Nat) (chairOptsForVote consensus : Bool)
    (inFavour against : Nat) : Bool :=
  quorate votingMembers present &&
    match mode chairOptsForVote with
    | .consensus => consensus
    | .vote => decide (against < inFavour)

/-- Source: DL 169-B/2019 [decreto] art. 2 (vigor 1900-01-01). Number of ministers listed in a) to s). -/
def ministersListed : Nat := 19

/-- Source: DL 169-B/2019 [decreto] art. 74 n.º 3 (vigor 1900-01-01). Members with a vote: the PM, the ministers and the qualifying secretaries of state (input: art. 2 n.º 2 is absent from the DB). -/
def cmVotingMembers (ministers qualifyingSecretaries : Nat) : Nat := 1 + ministers + qualifyingSecretaries

/-- Source: DL 169-B/2019 [decreto] art. 74 n.ºs 1-3 (vigor 1900-01-01). Conselho de Ministros: valid if quorate; by consensus or, if the PM calls a vote, simple majority with the PM's casting vote on a tie. -/
def cmApproves (votingMembers present : Nat) (pmOptsForVote consensus : Bool)
    (inFavour against : Nat) (pmInFavour : Bool) : Bool :=
  quorate votingMembers present &&
    match mode pmOptsForVote with
    | .consensus => consensus
    | .vote => decide (against < inFavour) || (inFavour == against && pmInFavour)

/-- Source: DL 169-B/2019 [decreto] art. 74 n.º 4 (vigor 1900-01-01). Written deliberation over the Government network: only in urgency or exceptional public interest, expressed by the PM and by every minister. -/
def writtenDeliberationValid (urgencyOrPublicInterest pmExpressed : Bool)
    (ministersExpressed ministers : Nat) : Bool :=
  urgencyOrPublicInterest && pmExpressed && ministersExpressed == ministers

/-- With the 19 ministers of art. 2 and no voting secretaries of state, 11 present members make a quorum and
10 do not. -/
theorem cm_quorum_19 :
    quorate (cmVotingMembers ministersListed 0) 11 = true ∧
    quorate (cmVotingMembers ministersListed 0) 10 = false := by decide

/-- In the Conselho de Ministros a tied vote is decided by the PM. -/
theorem cm_tie_pm_decides (n p k : Nat) (hq : quorate n p = true) :
    cmApproves n p true false k k true = true ∧ cmApproves n p true false k k false = false := by
  simp [cmApproves, mode, hq]

/-- In the reunião de Secretárias/os de Estado (no casting vote) a tied vote always fails. -/
theorem rse_tie_fails (n p k : Nat) : rseApproves n p true false k k = false := by
  simp [rseApproves, mode]

/-! ## Art. 77 — signature -/

/-- Source: DL 169-B/2019 [decreto] art. 77 n.ºs 2-3 (vigor 1900-01-01). Approved diplomas are signed by the competent ministers within three days (of approval), possibly at the approving meeting itself. -/
def signatureTimely (approvalDay signDay : Nat) : Bool :=
  decide (approvalDay ≤ signDay ∧ signDay ≤ approvalDay + 3)

/-! ## Anexo art. 12 — republication -/

/-- Facts relevant to republication. -/
structure RepublicationFacts where
  /-- amendments to the act in force, including the present one -/
  amendments : Nat
  isCode : Bool
  /-- articles amended cumulatively since the original or the last republished version -/
  amendedArticles : Nat
  totalArticles : Nat
  substantialChange : Bool
  sepcmDetermines : Bool

/-- Source: DL 169-B/2019 [anexo] art. 12 n.º 1 a)-d) (vigor 1900-01-01). Integral republication is due when: more than three amendments (not for codes); more than 20 % of the articles amended; substantial change of the regime; or the SEPCM so determines. -/
def mustRepublish (f : RepublicationFacts) : Bool :=
  (decide (3 < f.amendments) && !f.isCode) ||
  decide (f.totalArticles < 5 * f.amendedArticles) ||
  f.substantialChange || f.sepcmDetermines

/-- The code exception covers only a): a code amended in more than 20 % of its articles is still republished. -/
theorem code_exception_partial (n a t : Nat) (h : t < 5 * a) :
    mustRepublish ⟨n, true, a, t, false, false⟩ = true := by
  simp [mustRepublish, h]

/-- Exactly 20 % of the articles does not trigger b). -/
theorem exactly_twenty_percent :
    mustRepublish ⟨1, false, 20, 100, false, false⟩ = false ∧
    mustRepublish ⟨1, false, 21, 100, false, false⟩ = true := by decide

/-! ## Anexo art. 23 — numerals -/

/-- Contexts of anexo art. 23 n.º 2 in which digits are always used. -/
inductive NumeralContext
  | plain | money | percentOrPermille | dateDayAndYear | normReference
  deriving DecidableEq, Repr

/-- Source: DL 169-B/2019 [anexo] art. 23 n.ºs 1-2 (vigor 1900-01-01). A cardinal is written in words iff it is at most nine and not in a context of n.º 2 a)-d). -/
def cardinalInWords (n : Nat) (ctx : NumeralContext) : Bool :=
  ctx == .plain && decide (n ≤ 9)

/-- Source: DL 169-B/2019 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Ordinals are written in words, except in a reference to a norm. -/
def ordinalInWords (ctx : NumeralContext) : Bool := ctx != .normReference

/-- Art. 55 n.º 2 of the act writes "5 dias" in digits although anexo art. 23 n.º 1 asks for words
(a harmless slip; "10 dias" in art. 65 n.º 1 conforms). -/
theorem art55_numeral_slip : cardinalInWords 5 .plain = true ∧ cardinalInWords 10 .plain = false := by
  decide

end Law.Acts.DL_169_B_2019.P007
