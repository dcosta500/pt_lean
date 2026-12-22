import Law.Common

/-!
# Decreto-Lei 227/2012 (PARI and PERSI: credit-default prevention and regularisation), batch 007

## Articles formalized
art. 2 (scope), 11 (PARI: 10-day cap on the first contact), 11-A (client's 10 days to supply information), 11-B
(proposals within 15 days, exemption for non-cooperation), 11-C and 20 (individual files kept 5 years), 13 (notice
within 15 days of the due date), 14 (integration in PERSI: day 31-60 window, early triggers, 5-day notice), 15
(assessment, 10 days for the client, 30-day outcome), 16 (negotiation deadlines), 18 (bank's restrictions during and
after PERSI), 21 (guarantor), 22 (mediation keeps the art. 18 guarantees), 33 (reporting to the Banco de Portugal),
35 n.º 2 (minimum 10-day reply period set by the DGC), 36 (sanctioned provisions, coima frame, negligence),
39 (transitional integration).

## Modelling choices and readings
* Periods counted from an event use day numbers (`Nat`). "No prazo máximo de N dias após X" is
  read as `act ≤ X + N`. "Entre o 31.º dia e o 60.º dia subsequentes à data de vencimento" is
  `due + 31 ≤ i ≤ due + 60`.
* Art. 14: n.º 2 applies "sem prejuízo" of n.º 1, so the latest admissible integration day is the earliest of the
  applicable triggers (`latestIntegrationDay`).
* Art. 15 n.º 4: the assessment outcome (capacity or not) is an input; the statute's judgment calls ("adequadas",
  "motivo atendível") are `Bool` inputs.
* Art. 18 n.º 4 bars "os atos previstos nos números anteriores" for 15 days after the extinction notice. Read
  literally this covers the acts n.º 2 *permits* during PERSI (precautionary procedures, securitisation, assignment to
  another credit institution). Both readings are modelled (`n4Literal`); see Findings.
* Art. 17 (extinction grounds, 91.º day) is outside the batch; the pieces needed are defined locally with their own
  `Source:` lines. The RGICSF art. 210 and RJSPME art. 150 n.º 1 coima frames are likewise read from the DB and local.
* Art. 22 n.º 2: the guarantees run "durante os 30 dias subsequentes ao envio do processo", read as
  `sent ≤ t ≤ sent + 30`, cut short by an n.º 4 communication. Between the n.º 1 request and the sending of the
  process the text says the client "mantém" the guarantees; no deadline for the sending is given, so this interval is
  not modelled further.

## Notes (not findings)
* Art. 2 n.º 1 b) is revoked; the DB numbers the second paragraph "22" (artefact for n.º 2), which only preserves the
  over-indebtedness support regime (reference).
* Art. 11-A n.º 3 has no "salvo motivo atendível" escape, unlike art. 15 n.º 3; both give the client 10 days.
* Art. 36 n.º 1 sanctions "n.os 2 e 3 do artigo 17.º", although n.º 2 only grants the bank a power; harmless.
  Client duties (11-A n.º 3, 15 n.º 3, 16 n.º 3) are not sanctioned, nor are art. 22 n.º 4 or art. 39 n.º 2
  (`client_duties_not_sanctioned`).
* Art. 33 n.º 1 and art. 39 are transitional and spent (entry into force 1 January 2013, art. 40); kept for the dates.

## Findings
* Art. 18 n.º 4: depends on the reading. For 15 days after the extinction notice the bank «está
  impedida de praticar os atos previstos nos números anteriores». This only holds «no caso de
  contratos previstos na alínea a) do n.º 1 do artigo 2.º» (credit for real estate, DL 74-A/2017)
  and when the ground of the extinction is «a alínea c) do n.º 1 ou as alíneas c), f) e g) do n.º 2»
  of art. 17: the 91st day, no financial capacity, or a proposal or its changes refused
  (`barredAt`).
  - Those acts include the ones of n.º 2: precautionary procedures, securitisation and assignment to
    another credit institution, allowed during PERSI, are barred after it
    (`precautionary_allowed_during_persi_barred_after`), and the regime after the extinction is
    stricter than the one that it extends.
  - Those acts are the ones that n.º 1 bars, with what n.º 2 allows («a instituição de crédito
    pode») still allowed: the regime only goes on for 15 days. No defect
    (`barredAfterExtinction false`).
  The two readings differ only on the acts of n.º 2 (`readings_differ_only_on_n2_acts`).

## Left out
Art. 2, second paragraph (over-indebtedness regime); art. 11 n.os 1, 2 a)-d), f)-i), 3, 4 (contents
of the plan, competence of the Banco de Portugal); art. 11-A n.os 1-2 and art. 15 n.os 1-2 (duty to
assess the client); art. 11-B n.os 2 and 5 and art. 15 n.os 5, 7 and 8 (list of possible solutions,
information duties of other acts, follow-up); art. 11-C n.º 1 and art. 20 n.º 1 (contents of the
files); art. 14 n.os 3 and 5 (other contracts in arrears, notice of the Banco de Portugal); art. 18
n.º 3 (duties of the assignee); art. 21 n.º 3 (information to the guarantor); art. 22 n.º 6
(reference); art. 33 n.º 3 (quantitative reporting); art. 35 n.º 1 (evaluation by the Banco de
Portugal); art. 36 n.º 3 (special attenuation follows the general regime); art. 37 is triaged
(organisational).
-/

namespace Law.Acts.DL_227_2012.P007

open Law

/-! ## Art. 2: scope -/

/-- A credit contract with a bank customer, described by the regimes it falls under. -/
structure CreditContract where
  housingDL74A2017 : Bool
  consumerDL133_2009 : Bool
  consumerDL359_91 : Bool
  overdraftRepayableWithinOneMonth : Bool

/-- Source: DL 227/2012 [corpo] art. 2 n.º 1 (vigor 2021-08-07). The decree applies to housing credit under DL 74-A/2017 (a), consumer credit under DL 133/2009 (c) or DL 359/91 (d), and overdrafts repayable within one month (e); b) is revoked. -/
def inScope (c : CreditContract) : Bool :=
  c.housingDL74A2017 || c.consumerDL133_2009 || c.consumerDL359_91 || c.overdraftRepayableWithinOneMonth

/-! ## Art. 11: PARI -/

/-- Source: DL 227/2012 [corpo] art. 11 n.º 2 e) (vigor 2021-08-07). The PARI must fix the period for the first contact after an indication of risk is detected or reported, and it may not exceed 10 days. -/
def pariFirstContactPeriodValid (periodDays : Nat) : Bool := periodDays ≤ 10

/-- Source: DL 227/2012 [corpo] art. 11 n.º 2 e) (vigor 2021-08-07). The first contact is in time if made within the plan's period after the detection (b) or the report by the client (c). -/
def pariFirstContactInTime (detection contact periodDays : Nat) : Bool :=
  pariFirstContactPeriodValid periodDays && contact ≤ detection + periodDays

theorem pari_first_contact_within_10_days (det c p : Nat)
    (h : pariFirstContactInTime det c p = true) :
    c ≤ det + 10 := by
  simp only [pariFirstContactInTime, pariFirstContactPeriodValid, Bool.and_eq_true, decide_eq_true_eq] at h; omega

/-! ## Art. 11-A and 11-B: assessment and proposals under PARI -/

/-- Source: DL 227/2012 [corpo] art. 11-A n.º 3 (vigor 2021-08-07). The client supplies the information and documents requested within 10 days (no "motivo atendível" escape here). -/
def pariClientInfoInTime (request delivery : Nat) : Bool := delivery ≤ request + 10

/-- Source: DL 227/2012 [corpo] art. 11-B n.os 1 e 4 (vigor 2021-08-07). The bank must present proposals when there is a risk of default and the client has financial capacity, unless the client did not cooperate. -/
def pariMustPresentProposals (riskOfDefault hasCapacity clientCooperated : Bool) : Bool :=
  riskOfDefault && hasCapacity && clientCooperated

/-- Source: DL 227/2012 [corpo] art. 11-B n.os 1 e 3 (vigor 2021-08-07). Proposals, on a durable medium, within 15 days after the client supplied the elements of art. 11-A n.º 3. -/
def pariProposalsInTime (elementsSupplied proposalDay : Nat) (durableMedium : Bool) : Bool :=
  durableMedium && proposalDay ≤ elementsSupplied + 15

/-- If the client answered on the last day allowed, the bank's proposals are due at the latest 25 days after its request. -/
theorem pari_request_to_proposal_at_most_25 (req sup prop : Nat)
    (h1 : pariClientInfoInTime req sup = true) (h2 : pariProposalsInTime sup prop true = true) :
    prop ≤ req + 25 := by
  simp only [pariClientInfoInTime, pariProposalsInTime, Bool.and_eq_true, decide_eq_true_eq] at h1 h2; omega

/-! ## Art. 11-C and 20: individual files -/

/-- Source: DL 227/2012 [corpo] art. 11-C n.º 2 (vigor 2021-08-07). PARI individual files are kept for the five years after the end of the PARI procedures. -/
def pariFileRetentionEnd (procEnd : Date) : Date := { procEnd with y := procEnd.y + 5 }

/-- Source: DL 227/2012 [corpo] art. 20 n.º 2 (vigor 2021-08-07). PERSI individual files are kept for the five years after the end of the PERSI procedures. -/
def persiFileRetentionEnd (procEnd : Date) : Date := { procEnd with y := procEnd.y + 5 }

/-- Source: DL 227/2012 [corpo] art. 20 n.º 2 (vigor 2021-08-07). The bank must still keep the file on `today`. -/
def mustStillKeepFile (procEnd today : Date) : Bool := decide (today ≤ persiFileRetentionEnd procEnd)

/-! ## Art. 13 and 14: preliminary contact and integration in PERSI -/

/-- Source: DL 227/2012 [corpo] art. 13 (vigor 1900-01-01). Within 15 days after the due date of the overdue obligation, the bank informs the client of the delay and amounts due. -/
def preliminaryContactInTime (due contact : Nat) : Bool := contact ≤ due + 15

/-- Source: DL 227/2012 [corpo] art. 14 n.º 1 (vigor 2021-08-07). If the default persists, the client is integrated in PERSI between the 31st and 60th day after the due date. -/
def inRegularWindow (due integration : Nat) : Bool :=
  due + 31 ≤ integration && integration ≤ due + 60

/-- Source: DL 227/2012 [corpo] art. 14 n.os 1 e 2 (vigor 2021-08-07). Latest admissible integration day: on the due day if the client had warned of the risk (2 b); on receipt of a durable request made while in arrears (2 a); otherwise day 60. The earliest applicable trigger governs. -/
def latestIntegrationDay (due : Nat) (warnedOfRisk : Bool) (requestReceipt : Option Nat) : Nat :=
  let base := if warnedOfRisk then due else due + 60
  match requestReceipt with
  | some r => min base r
  | none => base

/-- Source: DL 227/2012 [corpo] art. 14 n.os 1 e 2 (vigor 2021-08-07). The integration day respects art. 14. -/
def integrationInTime (due : Nat) (warnedOfRisk : Bool) (requestReceipt : Option Nat)
    (integration : Nat) : Bool :=
  integration ≤ latestIntegrationDay due warnedOfRisk requestReceipt

/-- Source: DL 227/2012 [corpo] art. 14 n.º 4 (vigor 2021-08-07). The client is told of the integration, on a durable medium, within 5 days after the triggering event. -/
def integrationNoticeInTime (event notice : Nat) (durableMedium : Bool) : Bool :=
  durableMedium && notice ≤ event + 5

theorem latest_integration_le_day60 (due : Nat) (w : Bool) (r : Option Nat) :
    latestIntegrationDay due w r ≤ due + 60 := by
  cases w <;> cases r <;> simp [latestIntegrationDay] <;> omega

/-- A client who warned of the risk must be integrated 31 days before the regular window even opens. -/
theorem warned_client_before_window (due : Nat) (r : Option Nat) :
    latestIntegrationDay due true r + 31 ≤ due + 31 := by
  cases r <;> simp only [latestIntegrationDay, Nat.min_def, if_true] <;> (try split) <;> omega

/-! ## Art. 15 and 16: assessment, proposals and negotiation -/

/-- Source: DL 227/2012 [corpo] art. 15 n.º 3 (vigor 2021-08-07). Save for a justified reason, the client supplies the requested information within 10 days. -/
def persiClientInfoInTime (request delivery : Nat) (justifiedReason : Bool) : Bool :=
  justifiedReason || delivery ≤ request + 10

inductive Outcome | noCapacity | hasCapacity deriving DecidableEq, Repr
inductive Action | communicateResult | presentProposals deriving DecidableEq, Repr

/-- Source: DL 227/2012 [corpo] art. 15 n.º 4 (vigor 2021-08-07). No capacity to resume or regularise: communicate the result (a); capacity: present regularisation proposals (b). -/
def requiredAction : Outcome → Action
  | .noCapacity => .communicateResult
  | .hasCapacity => .presentProposals

/-- Source: DL 227/2012 [corpo] art. 15 n.os 4 e 6 (vigor 2021-08-07). Within 30 days of integration, on a durable medium, the bank takes the action required by the outcome, mentioning the extrajudicial support network. -/
def assessmentCompliant (integration actionDay : Nat) (o : Outcome) (a : Action)
    (durableMedium mentionsNetwork : Bool) : Bool :=
  actionDay ≤ integration + 30 && decide (a = requiredAction o) && durableMedium && mentionsNetwork

/-- Source: DL 227/2012 [corpo] art. 16 n.º 1 (vigor 2021-08-07). After a refusal, a new proposal is due when the bank considers other suitable alternatives exist. -/
def newProposalDue (clientRefused otherAlternatives : Bool) : Bool := clientRefused && otherAlternatives

/-- Source: DL 227/2012 [corpo] art. 16 n.º 2 (vigor 2021-08-07). The bank answers a client's counter-proposal within 15 days, on a durable medium. -/
def bankReplyInTime (counterReceived reply : Nat) (durableMedium : Bool) : Bool :=
  durableMedium && reply ≤ counterReceived + 15

/-- Source: DL 227/2012 [corpo] art. 16 n.º 3 (vigor 2021-08-07). The client answers a proposal within 15 days after receiving it. -/
def clientReplyInTime (proposalReceived reply : Nat) : Bool := reply ≤ proposalReceived + 15

/-- Source: DL 227/2012 [corpo] art. 17 n.º 1 c) (vigor 1900-01-01). Without written extension, PERSI ends on the 91st day after integration. -/
def automaticExtinctionDay (integration : Nat) : Nat := integration + 91

/-- One full round (proposal, counter-proposal, bank answer) at the statutory limits ends by day 60, leaving at least 31 days before automatic extinction (receipt taken as same day as sending). -/
theorem one_round_fits (i p c b : Nat)
    (hp : assessmentCompliant i p .hasCapacity .presentProposals true true = true)
    (hc : clientReplyInTime p c = true) (hb : bankReplyInTime c b true = true) :
    b + 31 ≤ automaticExtinctionDay i := by
  simp only [assessmentCompliant, requiredAction, clientReplyInTime, bankReplyInTime, automaticExtinctionDay,
    Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Art. 18: guarantees of the client -/

/-- Source: DL 227/2012 [corpo] art. 17 n.os 1 e 2 (vigor 1900-01-01). Grounds of extinction of PERSI. -/
inductive Ground
  | n1a_payment | n1b_agreement | n1c_day91 | n1d_insolvency
  | n2a_seizure | n2b_provisionalAdmin | n2c_noCapacity | n2d_noCooperation
  | n2e_actsAgainstBank | n2f_clientRefused | n2g_bankRefusedChanges
  deriving DecidableEq, Repr

/-- Source: DL 227/2012 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Extinction grounds that trigger the 15-day post-extinction protection: art. 17 n.º 1 c) and n.º 2 c), f), g). -/
def postExtinctionGround : Ground → Bool
  | .n1c_day91 | .n2c_noCapacity | .n2f_clientRefused | .n2g_bankRefusedChanges => true
  | _ => false

/-- Acts of the bank relevant to art. 18. -/
inductive BankAct
  | resolveContract | lawsuit | assignCredit | transferPosition
  | precautionary | assignForSecuritisation | assignToCreditInstitution | transferToCreditInstitution
  deriving DecidableEq, Repr

/-- Source: DL 227/2012 [corpo] art. 18 n.os 1 e 2 (vigor 1900-01-01). Barred while PERSI is pending: resolution, lawsuits, assignment, transfer of position (n.º 1); except precautionary procedures, securitisation, and assignment or transfer to another credit institution (n.º 2). -/
def barredDuringPersi : BankAct → Bool
  | .resolveContract | .lawsuit | .assignCredit | .transferPosition => true
  | _ => false

/-- Source: DL 227/2012 [corpo] art. 18 n.º 4 (vigor 1900-01-01). Acts barred during the 15-day post-extinction window: literally every act of n.os 1 and 2; purposively only those barred by n.º 1. -/
def barredAfterExtinction (n4Literal : Bool) (a : BankAct) : Bool :=
  n4Literal || barredDuringPersi a

/-- Source: DL 227/2012 [corpo] art. 18 n.os 1 e 4 (vigor 1900-01-01). Whether `a` is barred on day `t`: during PERSI (integration to effective extinction), or within 15 days of the extinction notice for housing contracts (art. 2 n.º 1 a)) ended on a qualifying ground. -/
def barredAt (n4Literal : Bool) (a : BankAct) (t integration effectiveEnd notice : Nat)
    (housing : Bool) (g : Ground) : Bool :=
  (integration ≤ t && t < effectiveEnd && barredDuringPersi a) ||
  (housing && postExtinctionGround g && notice ≤ t && t < notice + 15 && barredAfterExtinction n4Literal a)

/-- Finding that depends on the reading: if n.º 4 includes the acts of n.º 2, precautionary
procedures, allowed during PERSI, are barred after it. There is no defect if it only covers the acts
that n.º 1 bars. -/
theorem precautionary_allowed_during_persi_barred_after :
    barredAt true .precautionary 10 0 50 50 true .n1c_day91 = false ∧
    barredAt true .precautionary 55 0 50 50 true .n1c_day91 = true := by decide

/-- The two readings of art. 18 n.º 4 differ exactly on the acts n.º 2 permits. -/
theorem readings_differ_only_on_n2_acts (a : BankAct) :
    barredAfterExtinction true a ≠ barredAfterExtinction false a ↔ barredDuringPersi a = false := by
  cases a <;> decide

/-! ## Art. 21: guarantor -/

/-- Source: DL 227/2012 [corpo] art. 21 n.º 1 (vigor 1900-01-01). The guarantor is told of the delay and amounts due within 15 days after the due date. -/
def guarantorNoticeInTime (due notice : Nat) : Bool := notice ≤ due + 15

/-- Source: DL 227/2012 [corpo] art. 21 n.º 2 (vigor 1900-01-01). A guarantor called to pay may request PERSI on a durable medium within 10 days of the call; PERSI then starts on receipt of the request. -/
def guarantorPersiStart (call requestReceipt : Nat) (durableMedium : Bool) : Option Nat :=
  if durableMedium && requestReceipt ≤ call + 10 then some requestReceipt else none

/-- Source: DL 227/2012 [corpo] art. 21 n.º 4 (vigor 1900-01-01). Art. 14 n.º 4 applies to the guarantor's PERSI: notice within 5 days of its start. -/
def guarantorIntegrationNoticeInTime (call requestReceipt notice : Nat) : Bool :=
  match guarantorPersiStart call requestReceipt true with
  | some s => integrationNoticeInTime s notice true
  | none => true

/-! ## Art. 22: mediation -/

/-- Source: DL 227/2012 [corpo] art. 22 n.os 1 e 5 (vigor 1900-01-01). Without agreement, a client (or guarantor who started PERSI) asking the Credit Mediator within 5 days of the extinction notice keeps the art. 18 guarantees if PERSI ended on art. 17 n.º 1 c) or n.º 2 c), f), g), it concerned an art. 2 n.º 1 a) contract, and he borrows from more than one credit institution. -/
def mediationKeepsGuarantees (agreement : Bool) (notice request : Nat) (g : Ground)
    (housing multipleLenders : Bool) : Bool :=
  !agreement && request ≤ notice + 5 && postExtinctionGround g && housing && multipleLenders

/-- Source: DL 227/2012 [corpo] art. 22 n.os 2 a 4 (vigor 1900-01-01). The guarantees apply for the 30 days after the process is sent to the banks, until the bank's communication to the Mediator of a loss ground (insolvency, seizure, provisional administrator, enforcement proceedings). -/
def mediationGuaranteesActive (t sent : Nat) (lossCommunication : Option Nat) : Bool :=
  sent ≤ t && t ≤ sent + 30 &&
  (match lossCommunication with
   | some c => t < c
   | none => true)

/-- The mediation grounds coincide with the art. 18 n.º 4 grounds, and a timely mediation request always falls inside the 15-day window. -/
theorem mediation_request_inside_window (ag : Bool) (n r : Nat) (g : Ground) (h m : Bool)
    (hk : mediationKeepsGuarantees ag n r g h m = true) :
    r < n + 15 ∧ postExtinctionGround g = true := by
  simp only [mediationKeepsGuarantees, Bool.and_eq_true, decide_eq_true_eq] at hk
  obtain ⟨⟨⟨⟨_, h1⟩, h2⟩, _⟩, _⟩ := hk
  exact ⟨by omega, h2⟩

/-! ## Art. 33, 35, 39: reporting, evaluation, transition -/

/-- Source: DL 227/2012 [corpo] art. 40 (vigor 1900-01-01). Entry into force: 1 January 2013. -/
def entryIntoForce : Date := ⟨2013, 1, 1⟩

/-- Source: DL 227/2012 [corpo] art. 33 n.º 1 (vigor 2021-08-07). Deadline to send the PARI and PERSI documents to the Banco de Portugal: 30 days from entry into force (spent). -/
def initialFilingDeadline : Date := entryIntoForce.addDays 30

example : initialFilingDeadline = ⟨2013, 1, 31⟩ := by decide +kernel

/-- Source: DL 227/2012 [corpo] art. 33 n.º 2 (vigor 2021-08-07). Changes to those documents are notified at least 15 days before they apply. -/
def changeNoticeInTime (notice application : Nat) : Bool := notice + 15 ≤ application

/-- Source: DL 227/2012 [corpo] art. 35 n.º 2 (vigor 1900-01-01). The period the DGC fixes for network entities to answer cannot be less than 10 days. -/
def dgcPeriodValid (days : Nat) : Bool := 10 ≤ days

/-- Source: DL 227/2012 [corpo] art. 39 n.º 1 (vigor 1900-01-01). Clients in arrears at entry into force, on a contract still in force, are integrated automatically if the obligation fell due more than 30 days before. -/
def transitionalAutoIntegration (daysOverdue : Nat) : Bool := daysOverdue > 30

/-- Source: DL 227/2012 [corpo] art. 39 n.º 3 (vigor 1900-01-01). Clients in arrears for less than 31 days are integrated under art. 14 n.º 1. -/
def transitionalRegularIntegration (daysOverdue : Nat) : Bool := daysOverdue < 31

/-- Source: DL 227/2012 [corpo] art. 39 n.º 2 (vigor 1900-01-01). Automatically integrated clients are informed within the 15 days after entry into force. -/
def transitionalNoticeDeadline : Date := entryIntoForce.addDays 15

/-- Art. 39 n.os 1 and 3 partition every arrears length with no gap or overlap. -/
theorem transition_partition (d : Nat) :
    transitionalAutoIntegration d ≠ transitionalRegularIntegration d := by
  unfold transitionalAutoIntegration transitionalRegularIntegration
  by_cases h : d > 30
  · have : ¬ d < 31 := by omega
    simp [h, this]
  · have : d < 31 := by omega
    simp [h, this]

/-! ## Art. 36: sanctions -/

/-- Source: DL 227/2012 [corpo] art. 36 n.º 1 (vigor 2021-08-07). Provisions whose breach is a contraordenação (article label, paragraph; paragraph 0 = whole article). -/
def isSanctioned : String → Nat → Bool
  | "7", n => n == 1
  | "8", _ | "9", _ | "10", _ | "11", _ => true
  | "11-A", n => n == 1 || n == 2
  | "11-B", n => n == 1 || n == 3 || n == 5
  | "11-C", _ | "13", _ => true
  | "14", n => 1 ≤ n && n ≤ 4
  | "15", n => n == 1 || n == 2 || n == 4 || n == 6 || n == 7 || n == 8
  | "16", n => n == 1 || n == 2
  | "17", n => n == 2 || n == 3
  | "18", _ | "19", _ | "20", _ | "21", _ | "33", _ => true
  | _, _ => false

theorem client_duties_not_sanctioned :
    isSanctioned "11-A" 3 = false ∧ isSanctioned "15" 3 = false ∧ isSanctioned "16" 3 = false ∧
    isSanctioned "22" 4 = false ∧ isSanctioned "39" 2 = false := by decide

/-- Source: DL 298/1992 [corpo] art. 210 (vigor 2022-12-10). Serious infringement: EUR 3 000 to 1 500 000 (legal person) or EUR 1 000 to 500 000 (natural person), in cents. Same frame in DL 91/2018 [anexo] art. 150 n.º 1 (vigor 2025-12-24). -/
def coimaFrame (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (300000, 150000000) else (100000, 50000000)

/-- Source: DL 227/2012 [corpo] art. 36 n.os 1 e 2 (vigor 2021-08-07). Applicable frame; for negligence the maximum is halved. -/
def applicableFrame (legalPerson negligent : Bool) : Cents × Cents :=
  let (lo, hi) := coimaFrame legalPerson
  if negligent then (lo, hi / 2) else (lo, hi)

theorem negligent_legal_person_max : applicableFrame true true = (300000, 75000000) := by decide

/-- The halved maximum still exceeds the minimum in both frames. -/
theorem negligent_frame_nonempty (lp : Bool) :
    (applicableFrame lp true).1 < (applicableFrame lp true).2 := by
  cases lp <;> decide

end Law.Acts.DL_227_2012.P007
