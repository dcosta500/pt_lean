import Law.Common

/-!
# Portaria 433-A/2026, batch 007: procedure for the dynamic management of grid-injection capacity (TRC)

Portaria 433-A/2026 regulates the procedures of DL 100/2026 (cisão, agregação, renúncia, permuta, cedência,
redução parcial, alteração de tecnologia / ponto de interligação) on capacity-reservation titles (TRC).

## Articles formalized
* art. 4 (instruction): who files, the mandatory elements a)–f), translation, the 10 + 10 day clarification round,
  and the n.º 5 conditions for forwarding to the grid operators.
* art. 5 (grid-operator assessment): the a)–g) criteria with mandatory reasoning, the n.º 2 content when
  reinforcements are needed, the n.º 3 hearing + 10-day withdrawal, the 45 / 10 / 30-day signature chain with
  caducidade, the n.º 7 90-day opinion counted from receipt.
* art. 8 (cisão): 2 or 3 titles, each >= 50 MVA when connected to the RNT, power kept (DL art. 6 n.º 1); n.º 3
  thresholds checked on the final titles when cumulated with agregação; n.º 2 extra elements.
* art. 9 / art. 11 (cisão / agregação flow): 10 / 5 / 90 / 10 days, caução conditions (DL art. 14).
* art. 13 (renúncia): 30-day decision, 100 % / 80 % refund (DL art. 15 n.ºs 2–3), 10-day refund, same modality.
* art. 15 (permuta): 10 days, forwarding 5 days after the later of window end / art. 4 n.º 5 verification, RNT
  operator opinion for RND connections, 90 / 10 days, priority of DL art. 18 n.º 3 projects, adendas.
* art. 18 (cedência / atribuição): 5 / 90 / 10 / 30 / 30 / 5 / 10-day chain, caducidade on refusal or no return,
  suspensive payment condition, unabsorbed capacity stays with the cedent, proportional costs and guarantees.
* art. 21 (redução parcial): 20 % ceiling (DL art. 33 n.º 1), storage charging <= 25 % of the reduction
  (DL art. 32 n.º 3), the n.ºs 2–3 compulsory cumulations.
* art. 23 (chapter V flow): 10 / 90 / 10 days; the forwarding only has to come after the window
  («findo o prazo de apresentação», n.º 1 b)), with no number of days; averbamento vs adenda.
* art. 24 (cumulation): no alternative requests, partial grant only if the binding opinion is not compromised and
  dependencies are respected, 10-day notice and the applicant's three options.

## Modelling choices and readings
* Art. 25 n.º 4 (read from the DB): portaria periods are business days (CPA art. 87). Procedural periods are
  therefore business-day indices (`Nat`); no holiday calendar is modelled. Only the art. 13 window comparison uses
  calendar `Date`s.
* "Simultaneamente" in art. 4 n.º 5 is read as one forwarding moment for all complete requests.
* Art. 18 n.ºs 3 and 7: proportional amounts are kept exact by cross-multiplication (no rounding in the text).
* Art. 21 n.º 2: the autonomous compensation title is taken to carry at most the reduced capacity (DL art. 34 n.º 3:
  no increase of injection capacity), giving `rnt_autonomous_compensation_needs_250`.
* Judgment inputs (technical viability, "não colocar em causa as conclusões do parecer", applicability) are `Bool`s.

## Findings
* Art. 13 n.º 2 (depends on the reading) anchors the 100 % refund window at «30 dias após a entrada
  em vigor da presente portaria», but the rule it applies, DL 100/2026 art. 15 n.º 3, says "30 dias
  após a entrada em vigor do presente decreto-lei". The DL entered into force on 2026-05-23
  (published 2026-05-22, art. 38: next day); the portaria on 2026-09-22. The DL is not in the DB:
  its text and dates come from outside it.
  - If the DL window runs from the entry into force of the DL (`refundDL`), the two windows are
    disjoint (`renuncia_windows_disjoint`), and a renúncia filed on 2026-09-23 gets 100 % under the
    portaria but 80 % under the DL (`renuncia_refund_readings_differ`).
  - If that window could only run once there were means to file, as art. 25 n.º 3 says of the
    procedural periods that depend on them («tornam-se exequíveis com a publicação da presente
    portaria»), the portaria applies the DL and the defect disappears, but for the day between
    publication (2026-09-21) and entry into force. No definition encodes that second reading.
* Art. 4 n.º 5 (depends on the reading): the complete requests «são remetidos simultaneamente, pela
  DGEG, aos operadores de rede» after the clarifications are verified, while arts. 9 n.º 2, 11 n.º 2
  and 18 n.º 1 fix the forwarding at 5 days after the DL art. 5 n.º 1 window. Art. 23 n.º 1 b) fixes
  no number of days.
  - If all requests go in one forwarding moment, one filed at the end of the window whose
    clarification round (art. 4 n.ºs 3–4, 10 + 10 days) is used fully cannot be verified before the
    5-day deadline (`clarification_round_overruns_forwarding`), so either the batch is late or it is
    not simultaneous. Art. 15 n.º 2 (permuta) solves this with «ou, quando posterior, da verificação
    a que se refere o n.º 5 do artigo 4.º» (`permuta_forwarding_always_feasible`); arts. 9, 11 and
    18 have no such words.
  - If the 5 days only bind «todos os pedidos considerados conformes e completos» (art. 9 n.º 2) by
    then, the others follow after their verification, and "simultaneamente" means to all the
    operators at the same time, the defect disappears. No definition encodes that second reading.

## Notes (not findings)
* Art. 5 n.º 4 / n.º 5: DGEG has no deadline to approve the TRC/adenda models, so the signature chain has no upper
  bound overall; the operator's parts are bounded (45 + 10 days) and the applicant's 30 days.
* Arts. 5 n.º 7, 9 n.º 3: 90 days "contado da data de receção"; arts. 18 n.º 2, 23 n.º 1 b): "contado da remessa".
* Art. 15 n.º 2 uses the DL art. 5 n.º 1 window (60 days); DL art. 18 n.º 1 has its own 60-day permuta window. Same
  length and start, so no difference.
* Art. 11 n.º 3 c) speaks of the "novo titular" of the aggregated TRC; DL art. 11 n.º 1 (outside this batch) talks of
  "TRC resultantes da cisão" in the agregação section, a DL drafting slip.
* Art. 4 n.º 1 lets non-holders (DL arts. 24–25 applicants) file, while DL art. 4 n.º 3 says procedures are "de
  iniciativa do titular do TRC"; portaria art. 2 n.º 2 says "sem prejuízo" of it. Different procedures; harmless.
* Art. 24 n.º 2 gives no deadline for the applicant's answer to the partial-grant notice.

## Left out
* Arts. 9 n.º 6 and 11 n.º 6: DGEG approves the models of the TRC and of the agreement (DL art. 13
  n.º 4); no condition of their own.
* What the opinions of arts. 9 n.º 3 and 11 n.º 3 must address (a) to c)): technical judgment; only
  their deadline is encoded.
-/

namespace Law.Acts.Portaria_433_A_2026.P007

open Law

/-! ## Constants of DL 100/2026 used here (outside the batch) -/

/-- Source: DL 100/2026 [decreto] art. 5 n.º 1 (vigor 2026-05-22). Filing window: up to 60 days from the DL's entry into force. -/
def dlFilingWindowDays : Nat := 60

/-- Source: DL 100/2026 [decreto] art. 5 n.º 2 (vigor 2026-05-22). Grid operators have 90 days for opinions. -/
def dlOpinionDays : Nat := 90

/-- Source: DL 100/2026 [decreto] art. 5 n.º 3 (vigor 2026-05-22). DGEG decides within 10 days of receiving the opinions. -/
def dlDecisionDays : Nat := 10

/-- Source: DL 100/2026 [decreto] art. 38 (vigor 2026-05-22). The DL (published 2026-05-22) is in force from the next day. -/
def dlInForce : Date := ⟨2026, 5, 23⟩

/-- Entry into force of the portaria: published 2026-09-21 (DR n.º 183/2026, Suplemento), in force the next day
(art. 27 n.º 1, outside the batch). -/
def portariaInForce : Date := ⟨2026, 9, 22⟩

/-! ## Art. 4 — instruction of the requests -/

/-- Kind of filer. -/
inductive Filer | trcHolder | agreementApplicant | other
  deriving DecidableEq, Repr

/-- Source: Portaria 433-A/2026 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Requests are filed by the TRC holder, or, for agreement requests under DL arts. 24–25, by the applicant. -/
def filerAdmissible (isAgreementRequest : Bool) : Filer → Bool
  | .trcHolder => !isAgreementRequest
  | .agreementApplicant => isAgreementRequest
  | .other => false

/-- The elements of a request. -/
structure Instruction where
  identification : Bool          -- a)
  registryCode : Bool            -- b)
  registryApplicable : Bool
  powersOfRepresentation : Bool  -- c)
  trcOrProcessId : Bool          -- d)
  typeAndLegalBasis : Bool       -- e) first part
  connectedListed : Bool         -- e) connected requests under DL art. 37
  hasConnected : Bool
  specificDocs : Bool            -- f)
  foreignDocs : Bool
  certifiedTranslation : Bool    -- n.º 2

/-- Source: Portaria 433-A/2026 [corpo] art. 4 n.ºs 1–2 (vigor 1900-01-01). Completeness: a)–f), b) and the connected-request part of e) only when applicable, certified translation of foreign documents. -/
def Instruction.complete (i : Instruction) : Bool :=
  i.identification && (!i.registryApplicable || i.registryCode) && i.powersOfRepresentation &&
  i.trcOrProcessId && i.typeAndLegalBasis && (!i.hasConnected || i.connectedListed) &&
  i.specificDocs && (!i.foreignDocs || i.certifiedTranslation)

/-- Source: Portaria 433-A/2026 [corpo] art. 4 n.º 3 (vigor 1900-01-01). DGEG may ask for clarifications within 10 days of receipt. -/
def clarificationRequestOk (receipt ask : Nat) : Prop := receipt ≤ ask ∧ ask ≤ receipt + 10

/-- Source: Portaria 433-A/2026 [corpo] art. 4 n.º 4 (vigor 1900-01-01). The applicant answers within 10 days of receiving the request. -/
def clarificationAnswerOk (askReceived answer : Nat) : Prop := askReceived ≤ answer ∧ answer ≤ askReceived + 10

/-- Source: Portaria 433-A/2026 [corpo] art. 4 n.º 5 (vigor 1900-01-01). Complete requests needing an operator opinion are forwarded only after the DL art. 5 n.º 1 window ends and after the clarifications are verified. -/
def art4ForwardingAllowed (windowEnd verification t : Nat) : Prop :=
  windowEnd ≤ t ∧ verification ≤ t

/-- Source: Portaria 433-A/2026 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Same 5-day forwarding rule
in art. 11 n.º 2 and art. 18 n.º 1: within 5 days after the window ends. -/
def fiveDayForwardingOk (windowEnd t : Nat) : Prop := windowEnd ≤ t ∧ t ≤ windowEnd + 5

/-- Finding (depends on the reading): a request filed on the last day of the window whose
clarification round is used in full (art. 4 n.ºs 3–4) is verified only after the 5-day forwarding
deadline of art. 9 n.º 2 (also arts. 11 and 18): no single forwarding moment satisfies both art. 4
n.º 5 and the 5-day rule. If the 5 days only bind the requests already complete, the defect
disappears. -/
theorem clarification_round_overruns_forwarding (windowEnd : Nat) :
    let receipt := windowEnd
    let ask := receipt + 10
    let answer := ask + 10
    clarificationRequestOk receipt ask ∧ clarificationAnswerOk ask answer ∧
    ∀ t, ¬ (art4ForwardingAllowed windowEnd answer t ∧ fiveDayForwardingOk windowEnd t) := by
  simp only [clarificationRequestOk, clarificationAnswerOk, art4ForwardingAllowed, fiveDayForwardingOk]
  refine ⟨by omega, by omega, ?_⟩
  intro t h; omega

/-! ## Art. 5 — grid-operator assessment -/

/-- Source: Portaria 433-A/2026 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Assessment criteria a)–g); the operator must state its reasoning. -/
inductive Criterion
  | securityReliability | interconnectionLocation | primarySources | technicalViability
  | extraReinforcements | networkStudies | efficientCapacityUse
  deriving DecidableEq, Repr

/-- Content of a binding opinion. -/
structure Opinion where
  reasoned : Bool
  reinforcementsNeeded : Bool
  chargesOnApplicant : Bool
  capacityBeforeAndAfter : Bool  -- n.º 2 a)
  executionTime : Bool           -- n.º 2 b)
  technicalGrounds : Bool        -- n.º 2 c)
  costEstimate : Bool            -- n.º 2 d)

/-- Source: Portaria 433-A/2026 [corpo] art. 5 n.ºs 1–2 (vigor 1900-01-01). An opinion is well formed if reasoned and, when reinforcements are needed, includes the four items a)–d). -/
def Opinion.wellFormed (o : Opinion) : Bool :=
  o.reasoned && (!o.reinforcementsNeeded ||
    (o.capacityBeforeAndAfter && o.executionTime && o.technicalGrounds && o.costEstimate))

/-- Source: Portaria 433-A/2026 [corpo] art. 5 n.º 3 (vigor 1900-01-01). A prior hearing (CPA arts. 121–122) is due when the opinion identifies reinforcements or charges on the applicant. -/
def hearingRequired (o : Opinion) : Bool := o.reinforcementsNeeded || o.chargesOnApplicant

/-- Source: Portaria 433-A/2026 [corpo] art. 5 n.º 3 (vigor 1900-01-01). During the hearing the applicant may withdraw within 10 days. -/
def withdrawalInTime (hearingNotice withdrawal : Nat) : Prop :=
  hearingNotice ≤ withdrawal ∧ withdrawal ≤ hearingNotice + 10

/-- Signature chain after a decision (art. 5 n.ºs 4–6). -/
structure SignatureChain where
  decisionNotified : Nat
  modelsProposed : Nat
  modelsApproved : Nat
  sentForSignature : Nat
  returned : Option Nat

/-- Source: Portaria 433-A/2026 [corpo] art. 5 n.ºs 4–5 (vigor 1900-01-01). Operator proposes models within 45 days of notification and sends them within 10 days of approval. -/
def SignatureChain.operatorOnTime (c : SignatureChain) : Prop :=
  c.modelsProposed ≤ c.decisionNotified + 45 ∧ c.sentForSignature ≤ c.modelsApproved + 10

/-- Source: Portaria 433-A/2026 [corpo] art. 5 n.º 6 (vigor 1900-01-01). The request lapses unless the signed documents are returned within 30 days. -/
def SignatureChain.lapses (c : SignatureChain) : Bool :=
  match c.returned with
  | none => true
  | some r => decide (r > c.sentForSignature + 30)

/-- Source: Portaria 433-A/2026 [corpo] art. 5 n.º 7 (vigor 1900-01-01). Operators assess and issue opinions within the DL art. 5 n.º 2 period (90 days) from receipt of the art. 4 n.º 5 forwarding. -/
def art5OpinionOnTime (received opinion : Nat) : Prop := opinion ≤ received + dlOpinionDays

/-! ## Art. 8 — cisão -/

/-- A cisão proposal: capacities (MVA) of the resulting titles. -/
structure Cisao where
  initial : Nat
  parts : List Nat
  rnt : Bool

/-- Source: Portaria 433-A/2026 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Two or three titles, each at least 50 MVA when connected to the RNT. -/
def Cisao.shapeOk (c : Cisao) : Bool :=
  (c.parts.length == 2 || c.parts.length == 3) && (!c.rnt || c.parts.all (· ≥ 50))

/-- Source: DL 100/2026 [decreto] art. 6 n.º 1 (vigor 2026-05-22). The cisão keeps the global power: parts add up to the initial capacity. -/
def Cisao.powerKept (c : Cisao) : Bool := c.parts.foldl (· + ·) 0 == c.initial

/-- Source: Portaria 433-A/2026 [corpo] art. 8 n.º 3 (vigor 1900-01-01). When cisão and agregação are cumulated, the thresholds are checked only on the final titles. -/
def cisaoThresholdTarget (cumulatedWithAgregacao : Bool) (cisaoParts finalTitles : List Nat) : List Nat :=
  if cumulatedWithAgregacao then finalTitles else cisaoParts

/-- Source: Portaria 433-A/2026 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Extra elements: power split per resulting TRC (MVA and points) and the holder's declaration of capacity for cedência. -/
def cisaoExtraElementsOk (powerSplit cedenciaDeclaration : Bool) : Bool := powerSplit && cedenciaDeclaration

/-- An RNT TRC below 100 MVA cannot be split (two parts of at least 50 MVA each). -/
theorem rnt_cisao_needs_100 (a b : Nat) (h : (Cisao.shapeOk ⟨a + b, [a, b], true⟩) = true) : 100 ≤ a + b := by
  simp [Cisao.shapeOk] at h
  omega

/-! ## Arts. 9, 11, 23 — flow (cisão, agregação, chapter V) -/

/-- Timestamps of one request's flow (business days). -/
structure Flow where
  receipt : Nat
  deficiencyNotice : Option Nat
  windowEnd : Nat
  forwarded : Nat
  opinion : Nat
  decision : Nat

/-- Source: Portaria 433-A/2026 [corpo] art. 9 n.ºs 1–4 (vigor 1900-01-01). Cisão: deficiency notice within 10 days, forwarding within 5 days of the window end, opinion within 90 days, decision within 10 days of the opinion. -/
def Flow.onTime (f : Flow) : Prop :=
  (∀ n, f.deficiencyNotice = some n → n ≤ f.receipt + 10) ∧
  fiveDayForwardingOk f.windowEnd f.forwarded ∧
  f.opinion ≤ f.forwarded + dlOpinionDays ∧
  f.decision ≤ f.opinion + dlDecisionDays

/-- Source: Portaria 433-A/2026 [corpo] art. 11 n.ºs 1–4 (vigor 1900-01-01). Agregação follows the same 10 / 5 / 90 / 10 day flow. -/
def agregacaoOnTime (f : Flow) : Prop := f.onTime

/-- Source: Portaria 433-A/2026 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Chapter V requests:
10-day deficiency notice, 90-day opinion from forwarding, 10-day decision. Unlike arts. 9 and 11,
the forwarding has no deadline in days: it is only due «findo o prazo de apresentação». That all the
requests go «em simultâneo» (b)) is not encoded: a `Flow` is one request. -/
def chapterVOnTime (f : Flow) : Prop :=
  (∀ n, f.deficiencyNotice = some n → n ≤ f.receipt + 10) ∧
  f.windowEnd ≤ f.forwarded ∧
  f.opinion ≤ f.forwarded + dlOpinionDays ∧
  f.decision ≤ f.opinion + dlDecisionDays

/-- Cisão and agregação: on time, a decision comes at most 105 business days after the filing window
closes. -/
theorem flow_decision_bound (f : Flow) (h : f.onTime) : f.decision ≤ f.windowEnd + 105 := by
  obtain ⟨_, ⟨_, h2⟩, h3, h4⟩ := h
  simp only [dlOpinionDays, dlDecisionDays] at *
  omega

/-- Source: Portaria 433-A/2026 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Same in art. 11 n.º 5: after a grant, the resulting TRC is issued only once the DL art. 14 n.º 1 a) caução is posted, and the agreement only once the b) caução is posted (when applicable). -/
def resultingTrcIssuable (granted cautionA : Bool) : Bool := granted && cautionA

/-- Source: Portaria 433-A/2026 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Agreement under cisão/agregação: needs the b) caução when that caução applies. -/
def resultingAgreementSignable (granted cautionBApplies cautionB : Bool) : Bool :=
  granted && (!cautionBApplies || cautionB)

/-- Source: DL 100/2026 [decreto] art. 14 n.º 1 a) (vigor 2026-05-22). The a) caução is due within 10 days of notification. -/
def cautionAInTime (notified posted : Nat) : Prop := notified ≤ posted ∧ posted ≤ notified + 10

/-- Formalization of the chapter V changes. -/
inductive ChangeKind | technology | hybridization | partialReduction | interconnectionPoint
  deriving DecidableEq, Repr

inductive Formalization | averbamento | adendaApprovedByDGEG
  deriving DecidableEq, Repr

/-- Source: Portaria 433-A/2026 [corpo] art. 23 n.º 2 (vigor 1900-01-01). Technology change and hybridization by averbamento; partial reduction and interconnection-point change by adenda approved by DGEG. -/
def formalization : ChangeKind → Formalization
  | .technology | .hybridization => .averbamento
  | .partialReduction | .interconnectionPoint => .adendaApprovedByDGEG

/-! ## Art. 13 — renúncia -/

/-- Source: Portaria 433-A/2026 [corpo] art. 13 n.º 1 (vigor 1900-01-01). DGEG decides within 30 days. -/
def renunciaDecisionOnTime (filed decided : Nat) : Prop := decided ≤ filed + 30

/-- Source: DL 100/2026 [decreto] art. 15 n.ºs 2–3 (vigor 2026-05-22). Refund share (‰ of the caução fraction): 1000 inside the 30-day window, 800 outside. -/
def refundPermille (insideWindow : Bool) : Nat := if insideWindow then 1000 else 800

/-- Source: Portaria 433-A/2026 [corpo] art. 13 n.º 2 (vigor 1900-01-01). The decision fixes the refund under DL art. 15 n.º 2 or n.º 3, depending on filing outside / inside 30 days after the portaria's entry into force (`windowEnd` is that 30th day). -/
def refundPortaria (windowEnd filed : Date) : Nat :=
  refundPermille (decide (portariaInForce ≤ filed ∧ filed ≤ windowEnd))

/-- DL 100/2026 [decreto] art. 15 n.º 3 read literally: the window runs from the DL's entry into force. -/
def refundDL (windowEnd filed : Date) : Nat :=
  refundPermille (decide (dlInForce ≤ filed ∧ filed ≤ windowEnd))

/-- Source: Portaria 433-A/2026 [corpo] art. 13 n.ºs 3–4 (vigor 1900-01-01). Refund paid within 10 days of the grant, by the same modality in which the caução was posted. -/
def refundPaymentOk (grant paid : Nat) (sameModality : Bool) : Prop :=
  grant ≤ paid ∧ paid ≤ grant + 10 ∧ sameModality = true

/-- Any 30-business-day window from the DL's entry into force ends within 120 calendar days, i.e. by 2026-09-20,
before the portaria is in force: the DL and portaria windows are disjoint. -/
theorem renuncia_windows_disjoint (dlEnd pEnd f : Date)
    (hDl : dlEnd ≤ dlInForce.addDays 120) (hInP : portariaInForce ≤ f ∧ f ≤ pEnd) :
    ¬ (dlInForce ≤ f ∧ f ≤ dlEnd) := by
  have hk : (dlInForce.addDays 120).key = 20260920 := by decide
  intro ⟨_, h2⟩
  have : f.key ≤ dlEnd.key := h2
  have : dlEnd.key ≤ (dlInForce.addDays 120).key := hDl
  have : portariaInForce.key ≤ f.key := hInP.1
  simp only [portariaInForce, Date.key] at *
  omega

/-- Finding (depends on the reading): a renúncia filed on 2026-09-23 inside the portaria's window
gets 100 % under art. 13 n.º 2 but 80 % if the window of DL art. 15 n.º 3 runs from the DL's entry
into force (whatever its exact end, within 120 calendar days). If that window could only run once
there were means to file (art. 25 n.º 3), the defect disappears. -/
theorem renuncia_refund_readings_differ (dlEnd pEnd : Date)
    (hDl : dlEnd ≤ dlInForce.addDays 120) (hP : (⟨2026, 9, 23⟩ : Date) ≤ pEnd) :
    refundPortaria pEnd ⟨2026, 9, 23⟩ = 1000 ∧ refundDL dlEnd ⟨2026, 9, 23⟩ = 800 := by
  have hInP : portariaInForce ≤ (⟨2026, 9, 23⟩ : Date) ∧ (⟨2026, 9, 23⟩ : Date) ≤ pEnd :=
    ⟨by decide, hP⟩
  have hn := renuncia_windows_disjoint dlEnd pEnd ⟨2026, 9, 23⟩ hDl hInP
  constructor
  · simp [refundPortaria, refundPermille, hInP]
  · simp [refundDL, refundPermille, hn]

/-! ## Art. 15 — permuta -/

/-- Source: Portaria 433-A/2026 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Forwarding within 5 days from the later of the window end and the art. 4 n.º 5 verification; to the competent operator and, for RND connections, also to the RNT operator. -/
def permutaForwardingOk (windowEnd verification t : Nat) : Prop :=
  max windowEnd verification ≤ t ∧ t ≤ max windowEnd verification + 5

/-- Source: Portaria 433-A/2026 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Opinions required: competent operator, plus RNT operator if connected to the RND. -/
def permutaOpinionsRequired (rnd : Bool) : Nat := if rnd then 2 else 1

/-- Source: Portaria 433-A/2026 [corpo] art. 15 n.ºs 1, 3–4 (vigor 1900-01-01). 10-day deficiency notice, 90-day opinions, 10-day decision after the (last) opinion. -/
def permutaOnTime (receipt notice forwarded lastOpinion decision : Nat) : Prop :=
  notice ≤ receipt + 10 ∧ lastOpinion ≤ forwarded + dlOpinionDays ∧ decision ≤ lastOpinion + dlDecisionDays

/-- Source: DL 100/2026 [decreto] art. 18 n.º 3 (vigor 2026-05-22). Priority to projects with prior-control title, favourable (or conditional) DIA, or favourable conformity decision. -/
def permutaPriority (priorControl favourableDIA favourableConformity : Bool) : Bool :=
  priorControl || favourableDIA || favourableConformity

/-- Source: Portaria 433-A/2026 [corpo] art. 15 n.ºs 5–6 (vigor 1900-01-01). The operator ranks priority projects (DL art. 18 n.º 3) first; permuta formalized by adendas approved by DGEG. -/
def permutaRankBefore (a b : Bool) : Bool := a && !b

/-- Under art. 15 n.º 2 a forwarding moment that respects art. 4 n.º 5 always exists. -/
theorem permuta_forwarding_always_feasible (windowEnd verification : Nat) :
    ∃ t, art4ForwardingAllowed windowEnd verification t ∧ permutaForwardingOk windowEnd verification t :=
  ⟨max windowEnd verification, by
    simp only [art4ForwardingAllowed, permutaForwardingOk]; omega⟩

/-! ## Art. 18 — cedência and atribuição -/

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.ºs 1–2, 4 (vigor 1900-01-01). Forwarding within 5 days of the window end; joint assessment within 90 days from forwarding; DGEG notifies within 10 days. -/
def cedenciaOnTime (windowEnd forwarded assessment approvalNotice : Nat) : Prop :=
  fiveDayForwardingOk windowEnd forwarded ∧ assessment ≤ forwarded + dlOpinionDays ∧
  approvalNotice ≤ assessment + 10

/-- One matched allocation request. -/
structure Match where
  mva : Nat
  proposal : Nat
  returnedSigned : Option Nat
  expresslyRefused : Bool
  paid : Option Nat

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.ºs 5–6 (vigor 1900-01-01). The agreement request lapses if the signed agreement is not returned within 30 days of the proposal, or if it is expressly refused. -/
def Match.lapses (m : Match) : Bool :=
  m.expresslyRefused ||
  match m.returnedSigned with
  | none => true
  | some r => decide (r > m.proposal + 30)

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.ºs 8–9 (vigor 1900-01-01). The agreement takes effect only if the costs are paid to the cedent within 30 days of the return of the signed agreement. -/
def Match.effective (m : Match) : Bool :=
  !m.lapses &&
  match m.returnedSigned, m.paid with
  | some r, some p => decide (r ≤ p ∧ p ≤ r + 30)
  | _, _ => false

/-- Capacity effectively ceded. -/
def effectiveCeded (ms : List Match) : Nat :=
  (ms.filter (·.effective)).foldl (fun s m => s + m.mva) 0

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.ºs 10–11 (vigor 1900-01-01). Declared capacity not effectively ceded stays with the cedent's TRC (conditions, guarantees and charges unchanged). -/
def retainedByCedent (declared : Nat) (ms : List Match) : Nat := declared - effectiveCeded ms

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.º 10 (vigor 1900-01-01). DGEG notifies the cedent within 5 days of non-payment, no applicants, or unabsorbed capacity. -/
def cedentNoticeRequired (declared : Nat) (ms : List Match) : Bool :=
  ms.any (fun m => !m.effective) || ms.isEmpty || decide (effectiveCeded ms < declared)

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.º 3 (vigor 1900-01-01). Costs borne by the cedent are charged in proportion to the ceded power; exact value of `costs * ceded / basis` scaled by `basis`. -/
def costShareScaled (costs : Cents) (ceded : Nat) : Int := costs * ceded

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.º 7 (vigor 1900-01-01). Guarantees updated in proportion to the power effectively ceded (DL art. 23): kept share scaled by the TRC power `p`. -/
def keptGuaranteeScaled (g : Cents) (p ceded : Nat) : Int := g * ((p : Int) - ceded)

/-- Source: Portaria 433-A/2026 [corpo] art. 18 n.º 7 (vigor 1900-01-01). Released share, scaled by `p`; the operator is notified within 10 days for release. -/
def releasedGuaranteeScaled (g : Cents) (ceded : Nat) : Int := g * ceded

/-- Kept plus released guarantee is the whole guarantee (scaled by the TRC power). -/
theorem guarantee_split_exact (g : Cents) (p ceded : Nat) :
    keptGuaranteeScaled g p ceded + releasedGuaranteeScaled g ceded = g * p := by
  simp only [keptGuaranteeScaled, releasedGuaranteeScaled, Int.mul_sub]
  omega

/-- A non-paying matched applicant cedes nothing: capacity stays with the cedent. -/
theorem unpaid_match_cedes_nothing (m : Match) (h : m.paid = none) : effectiveCeded [m] = 0 := by
  simp [effectiveCeded, Match.effective, h]


/-! ## Art. 21 — partial power reduction -/

/-- Source: DL 100/2026 [decreto] art. 33 n.º 1 (vigor 2026-05-22). The reduction may not exceed 20 % of the initial capacity. -/
def reductionWithinCeiling (initialMVA reductionMVA : Nat) : Bool := 5 * reductionMVA ≤ initialMVA

/-- Source: DL 100/2026 [decreto] art. 32 n.º 3 (vigor 2026-05-22). Storage charging from the grid may not exceed 25 % of the reduction. -/
def storageChargingOk (reductionMVA chargingMVA : Nat) : Bool := 4 * chargingMVA ≤ reductionMVA

/-- Compensation choice (DL art. 32 n.º 2: exactly one). -/
inductive Compensation | storage | otherTechnology
  deriving DecidableEq, Repr

/-- A partial-reduction request. -/
structure Reduction where
  initialMVA : Nat
  reductionMVA : Nat
  compensation : Compensation
  chargingMVA : Nat
  autonomousTitle : Bool
  samePoint : Bool

/-- Source: Portaria 433-A/2026 [corpo] art. 21 n.º 1 a)–d) (vigor 1900-01-01). Admissible figures: 20 % ceiling and, for storage, the 25 % charging limit. -/
def Reduction.figuresOk (r : Reduction) : Bool :=
  reductionWithinCeiling r.initialMVA r.reductionMVA &&
  (r.compensation != .storage || storageChargingOk r.reductionMVA r.chargingMVA)

/-- Companion requests that must be cumulated. -/
structure Companions where
  cisao : Bool
  pointChange : Bool

/-- Source: Portaria 433-A/2026 [corpo] art. 21 n.ºs 2–3 (vigor 1900-01-01). An autonomous compensation title requires a cumulated cisão (with the art. 8 elements); other technology at a different point additionally requires a point-change request. -/
def Reduction.requiredCompanions (r : Reduction) : Companions :=
  { cisao := r.autonomousTitle
    pointChange := r.autonomousTitle && r.compensation == .otherTechnology && !r.samePoint }

/-- With an RNT connection, an autonomous compensation title carrying at most the reduced capacity can satisfy the
50 MVA cisão threshold only if the initial TRC has at least 250 MVA. -/
theorem rnt_autonomous_compensation_needs_250 (initial reduction compTitle : Nat)
    (hCeil : reductionWithinCeiling initial reduction = true) (hComp : compTitle ≤ reduction)
    (h50 : 50 ≤ compTitle) : 250 ≤ initial := by
  simp [reductionWithinCeiling] at hCeil
  omega

/-! ## Art. 24 — cumulation of requests -/

/-- A connected request inside one application. -/
structure Connected where
  id : Nat
  alternative : Bool
  dependsOn : List Nat

/-- Source: Portaria 433-A/2026 [corpo] art. 24 n.ºs 3–4 (vigor 1900-01-01). Alternative (subsidiary or disjunctive) requests are not admitted. -/
def cumulationAdmissible (rs : List Connected) : Bool := rs.all (fun r => !r.alternative)

/-- Source: Portaria 433-A/2026 [corpo] art. 24 n.º 1 (vigor 1900-01-01). A partial grant is admissible if it does not compromise the binding opinion and respects dependencies (a granted request has its preconditions granted). -/
def partialGrantOk (rs : List Connected) (granted : List Nat) (opinionPreserved : Bool) : Bool :=
  opinionPreserved && rs.all (fun r => !granted.contains r.id || r.dependsOn.all granted.contains)

/-- Applicant's options after a partial grant. -/
inductive PartialAnswer | withdraw | amend | accept
  deriving DecidableEq, Repr

/-- Source: Portaria 433-A/2026 [corpo] art. 24 n.º 2 (vigor 1900-01-01). DGEG notifies within 10 days of the partial grant; only acceptance continues the procedure. -/
def partialGrantContinues (grant notice : Nat) : PartialAnswer → Prop
  | .accept => notice ≤ grant + 10
  | _ => False

/-- Source: Portaria 433-A/2026 [corpo] art. 24 n.º 5 (vigor 1900-01-01). Qualification of each connected request: procedure type (DL and portaria article) and connection / dependency relation. -/
def qualificationOk (typeGiven connectionGiven : Bool) : Bool := typeGiven && connectionGiven

/-- Granting a dependent request without its precondition is never an admissible partial grant. -/
theorem dependent_without_precondition_rejected (opinion : Bool) :
    partialGrantOk [⟨1, false, []⟩, ⟨2, false, [1]⟩] [2] opinion = false := by
  cases opinion <;> decide

end Law.Acts.Portaria_433_A_2026.P007
