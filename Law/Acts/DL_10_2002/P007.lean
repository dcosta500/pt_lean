import Law.Common

/-!
# DL 10/2002, batch 007: Metro Mondego — Metrobus concession bases and company statutes

## Articles formalized
* Base I (object): the two components (infrastructure; exploitation for 10 years from entry into service).
* Base IV (terms): infrastructure 40 years from 2004-12-07, successive extensions of up to 5 years, at most 20;
  exploitation 10 years from entry into service, one single 5-year extension; request at least 18 months and
  ministerial decision communicated at least 1 year before the term (of the concession or of the extension).
* Base VII (expropriations): the concessionaire is the expropriating entity and bears the costs; the act
  individualising the assets, with urgent declaration of public utility, is due within 45 days of the submission.
* Base XI (information duties): the quality and safety systems approved by IMT at least three months before the
  first section enters operation, and revised annually with IMT approval.
* Base XXVIII (resgate): public interest, at least 15 years (infrastructure) / 5 years (exploitation) after the
  start, at least six months' notice; takeover six months after notice; which obligations pass to the State; the
  ceiling on the indemnity (n.ºs 4–5) and its homologation (n.º 6).
* Anexo art. 7 (capital increase, accessory contributions): general-meeting resolution, pro-rata preference,
  proportional accessory contributions up to 10 × nominal value, optional expert study for contributions in kind.
* Anexo art. 8 (shareholdings): 53 % / 14 % × 3 / 2,5 % / 2,5 %; changes only by transfers with prior joint
  authorisation.
* Anexo art. 12 (general meeting): qualified resolutions need two thirds of the capital at first call and a
  majority of the capital at second call.
* Anexo art. 15 (meetings): at least yearly; on request of the board, the sole auditor or holders of ≥ 5 %.
* Anexo art. 17 n.º 2 (board, reserved matters): agreement of the majority of the members; the 10 % equity
  thresholds of a) ("igual ou superior") and f) ("superior").
* Anexo art. 20 (board resolutions): quorum of a majority of the members in office unless urgency recognised by the
  chair; majority of the votes present or represented, chair's casting vote.

## Modelling choices and readings
* Periods counted in months (Base IV n.ºs 5–6, XI, XXVIII) are month indices from the start of the relevant
  concession component; Base VII uses day indices. No calendar counting rule is applied.
* Shareholdings and votes are in tenths of a percentage point of the capital (total 1000).
* Base XXVIII n.º 1: the 15/5-year minimum is checked at the date of the notification ("mediante notificação").
* Base XXVIII n.º 4 gives only a ceiling ("não superior à soma ..."); the indemnity itself is an input. The ceiling
  can be negative when grants exceed the book value; then only a zero indemnity respects it.
* Art. 20 n.º 2: "maioria dos votos presentes ou representados" counts abstentions in the denominator; a tie is
  broken by the chair's casting vote.
* Judgment inputs (public interest, urgency, board decision on an expert study, ministerial decisions) are `Bool`s.

## Findings
None.

## Notes (not findings)
* Base I n.º 1 b) and Base IV n.º 1 b) agree on the 10-year exploitation term (`exploitation_term_agrees`).
* Shares add up to 100 % (`shares_total`). With them, no qualified resolution passes at first call without the
  State, and the State needs at least one municipality (`firstCall_needs_state_and_municipality`); at second call
  the State passes them alone (`state_alone_second_call`).
* Art. 15: REFER or CP alone (2,5 %) cannot require a meeting, together they can (`refer_cp_requisition`).
* Art. 17 n.º 2 is stricter than art. 20 n.º 2 (`reserved_stricter_than_ordinary`). Its a) uses "igual ou superior
  a 10%" and f) "superior a 10%": at exactly 10 % only a) applies (`threshold_ten_percent`); different objects, so
  harmless. Art. 17 n.º 2 c) still speaks of a "sistema de metro" (pre-Metrobus wording).
* Art. 12 n.º 1 c) and d) say "sem prejuízo do disposto no n.º 3" although n.º 3 only sets the second-call majority;
  read as a reference to the n.ºs 2–3 majorities. Harmless.
* Base IV n.º 5 "prazo de prorrogação" matters only for the infrastructure, the exploitation having one extension.
* Left out: Base I n.ºs 2–5, Base VII n.ºs 4–5, Base XI n.ºs 1–3, 8–9 and art. 17 n.º 1 (duties and competences
  with nothing to decide); art. 12 n.º 1 competences are listed only as the qualified-matter flag.
-/

namespace Law.Acts.DL_10_2002.P007

open Law

/-! ## Base I and Base IV — terms of the concession -/

/-- The two components of the concession. -/
inductive Component | infrastructure | exploitation
  deriving DecidableEq, Repr

/-- Source: DL 10/2002 [decreto] art. Base I n.º 1 b) (vigor 2022-02-05). Exploitation of the Metrobus for 10 years from entry into service. -/
def baseI_exploitationYears : Nat := 10

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 1 a) b) (vigor 2022-02-05). Initial term in years: 40 (infrastructure), 10 (exploitation). -/
def initialTermYears : Component → Nat
  | .infrastructure => 40
  | .exploitation => 10

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 1 a) (vigor 2022-02-05). The infrastructure term runs from 7 December 2004. -/
def infrastructureStart : Date := ⟨2004, 12, 7⟩

/-- Same day and month, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 1 a) b) (vigor 2022-02-05). A list of extensions (years each) is allowed: infrastructure — successive periods of 1..5 years totalling at most 20; exploitation — at most one extension, of five years. -/
def extensionsAllowed : Component → List Nat → Bool
  | .infrastructure, ext => ext.all (fun e => 1 ≤ e && e ≤ 5) && ext.foldr (· + ·) 0 ≤ 20
  | .exploitation, ext => ext.length ≤ 1 && ext.all (· == 5)

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 1 (vigor 2022-02-05). Total term in years after the given extensions. -/
def totalTermYears (c : Component) (ext : List Nat) : Nat :=
  initialTermYears c + ext.foldr (· + ·) 0

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 1 b) (vigor 2022-02-05). End of the exploitation component, from the entry into service. -/
def exploitationEnd (entryIntoService : Date) (ext : List Nat) : Date :=
  addYears entryIntoService (totalTermYears .exploitation ext)

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 1 a) (vigor 2022-02-05). End of the infrastructure component. -/
def infrastructureEnd (ext : List Nat) : Date :=
  addYears infrastructureStart (totalTermYears .infrastructure ext)

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 5 (vigor 2022-02-05). The extension request is lodged at least 18 months before the current term (month indices). -/
def requestTimely (requestMonth termEndMonth : Nat) : Bool := requestMonth + 18 ≤ termEndMonth

/-- Source: DL 10/2002 [decreto] art. Base IV n.º 6 (vigor 2022-02-05). The decision is communicated at least one year before the current term. -/
def decisionTimely (communicationMonth termEndMonth : Nat) : Bool := communicationMonth + 12 ≤ termEndMonth

/-- Source: DL 10/2002 [decreto] art. Base IV n.ºs 1, 5, 6 (vigor 2022-02-05). An extension takes effect: allowed length, timely request, joint finance/transport decision, timely communication. -/
def extensionGranted (c : Component) (previous : List Nat) (e : Nat)
    (requestMonth communicationMonth termEndMonth : Nat) (ministerialDecision : Bool) : Bool :=
  extensionsAllowed c (previous ++ [e]) && requestTimely requestMonth termEndMonth &&
    ministerialDecision && decisionTimely communicationMonth termEndMonth

theorem exploitation_term_agrees : initialTermYears .exploitation = baseI_exploitationYears := rfl

/-- Allowed extensions never push the infrastructure beyond 60 years nor the exploitation beyond 15. -/
theorem totalTerm_bounded (c : Component) (ext : List Nat) (h : extensionsAllowed c ext = true) :
    totalTermYears c ext ≤ (match c with | .infrastructure => 60 | .exploitation => 15) := by
  cases c with
  | infrastructure =>
    simp only [extensionsAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [totalTermYears, initialTermYears]; omega
  | exploitation =>
    simp only [extensionsAllowed, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true,
      beq_iff_eq] at h
    obtain ⟨hl, hall⟩ := h
    simp only [totalTermYears, initialTermYears]
    match ext, hl with
    | [], _ => simp
    | [a], _ => simp [hall a (by simp)]

/-- The infrastructure component ends at the latest on 7 December 2064. -/
theorem infrastructure_latest_end (ext : List Nat) (h : extensionsAllowed .infrastructure ext = true) :
    infrastructureEnd ext ≤ ⟨2064, 12, 7⟩ := by
  have : totalTermYears .infrastructure ext ≤ 60 := totalTerm_bounded .infrastructure ext h
  unfold infrastructureEnd addYears infrastructureStart
  show Date.key _ ≤ Date.key _
  simp only [Date.key]
  omega

/-- A request lodged at the last moment still leaves the State a six-month window to decide and communicate. -/
theorem decision_window (r E : Nat) (h : requestTimely r E = true) :
    decisionTimely (r + 6) E = true := by
  simp only [requestTimely, decisionTimely, decide_eq_true_eq] at *; omega

/-! ## Base VII — expropriations -/

/-- Source: DL 10/2002 [decreto] art. Base VII n.ºs 1-2 (vigor 2022-02-05). The concessionaire, acting for the State, is the expropriating entity and bears the costs of the processes, indemnities and private acquisitions. -/
def expropriationCostBearer : String := "concessionária"

/-- Source: DL 10/2002 [decreto] art. Base VII n.º 3 (vigor 2022-02-05). The act individualising the assets, with urgent declaration of public utility, is due within 45 days of the submission of the documents. -/
def dupDeadline (submissionDay : Nat) : Nat := submissionDay + 45

/-- Source: DL 10/2002 [decreto] art. Base VII n.º 3 (vigor 2022-02-05). The member of Government acts in time, and the declaration carries the urgent character. -/
def dupCompliant (submissionDay actDay : Nat) (urgentCharacter : Bool) : Bool :=
  submissionDay ≤ actDay && actDay ≤ dupDeadline submissionDay && urgentCharacter

/-! ## Base XI — quality and safety systems -/

/-- Source: DL 10/2002 [decreto] art. Base XI n.ºs 5-6 (vigor 2022-02-05). The quality system and the integrated safety system are approved by IMT at least three months before the first section enters operation (month indices). -/
def systemApprovalTimely (approvalMonth firstSectionMonth : Nat) : Bool :=
  approvalMonth + 3 ≤ firstSectionMonth

/-- Source: DL 10/2002 [decreto] art. Base XI n.º 7 (vigor 2022-02-05). Each system is revised by the concessionaire every year and the revision approved by IMT. -/
def revisionCompliant (monthsSinceLastRevision : Nat) (revisionApprovedByIMT : Bool) : Bool :=
  monthsSinceLastRevision ≤ 12 && revisionApprovedByIMT

/-- Source: DL 10/2002 [decreto] art. Base XI n.ºs 5-7 (vigor 2022-02-05). Both systems approved in time before the first section operates. -/
def operationMayStart (qualityApproval safetyApproval firstSectionMonth : Nat) : Bool :=
  systemApprovalTimely qualityApproval firstSectionMonth &&
    systemApprovalTimely safetyApproval firstSectionMonth

/-! ## Base XXVIII — resgate -/

/-- Source: DL 10/2002 [decreto] art. Base XXVIII n.º 1 (vigor 2022-02-05). Minimum years since the start before resgate: 15 (infrastructure), 5 (exploitation). -/
def resgateMinYears : Component → Nat
  | .infrastructure => 15
  | .exploitation => 5

/-- Source: DL 10/2002 [decreto] art. Base XXVIII n.º 1 (vigor 2022-02-05). Resgate allowed: public interest, minimum period elapsed at the notification (month index from the start), notice of at least six months by the transport minister. -/
def resgateAllowed (c : Component) (publicInterest : Bool) (notificationMonth noticeMonths : Nat) : Bool :=
  publicInterest && resgateMinYears c * 12 ≤ notificationMonth && 6 ≤ noticeMonths

/-- Source: DL 10/2002 [decreto] art. Base XXVIII n.º 2 (vigor 2022-02-05). The State takes over six months after the notification. -/
def takeoverMonth (notificationMonth : Nat) : Nat := notificationMonth + 6

/-- An obligation of the concessionaire, as seen at the resgate. -/
structure Obligation where
  beforeNotification : Bool
  authorisedByMinister : Bool
  exceedsNormalManagement : Bool

/-- Source: DL 10/2002 [decreto] art. Base XXVIII n.º 2 (vigor 2022-02-05). Obligations assumed by the State: those prior to the notification, and later ones authorised by the transport minister. -/
def stateAssumes (o : Obligation) : Bool := o.beforeNotification || o.authorisedByMinister

/-- Source: DL 10/2002 [decreto] art. Base XXVIII n.º 3 (vigor 2022-02-05). The State has recourse against the concessionaire for assumed obligations exceeding normal management. -/
def stateHasRecourse (o : Obligation) : Bool := stateAssumes o && o.exceedsNormalManagement

/-- An asset item entering the resgate indemnity base. -/
structure AssetItem where
  bookValue : Cents
  abnormallyDepreciated : Bool

/-- Source: DL 10/2002 [decreto] art. Base XXVIII n.ºs 4-5 (vigor 2022-02-05). Ceiling of the indemnity: book value (net of depreciation, last approved balance) of fixed and other assets, excluding abnormally depreciated ones, minus State/EU investment grants and assets received free of charge. -/
def indemnityCeiling (assets : List AssetItem) (grants freeTransfers : Cents) : Cents :=
  (assets.filter (fun a => !a.abnormallyDepreciated)).foldr (fun a s => a.bookValue + s) 0
    - grants - freeTransfers

/-- Source: DL 10/2002 [decreto] art. Base XXVIII n.ºs 4, 6 (vigor 2022-02-05). An indemnity is lawful if non-negative, within the ceiling and homologated by the finance minister. -/
def indemnityLawful (assets : List AssetItem) (grants freeTransfers indemnity : Cents)
    (homologated : Bool) : Bool :=
  decide (0 ≤ indemnity) && decide (indemnity ≤ indemnityCeiling assets grants freeTransfers) &&
    homologated

/-- The State always takes over at least 15 years and 6 months (infrastructure) / 5 years and 6 months
(exploitation) after the start. -/
theorem takeover_not_before (c : Component) (p : Bool) (n k : Nat) (h : resgateAllowed c p n k = true) :
    resgateMinYears c * 12 + 6 ≤ takeoverMonth n := by
  simp only [resgateAllowed, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [takeoverMonth]; omega

/-- When grants and free transfers reach the book value, only a zero indemnity is lawful. -/
theorem indemnity_zero_when_grants_cover (assets : List AssetItem) (g f i : Cents) (hom : Bool)
    (hc : indemnityCeiling assets g f ≤ 0) (h : indemnityLawful assets g f i hom = true) : i = 0 := by
  simp only [indemnityLawful, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents at *; omega

/-! ## Anexo art. 7 — capital increase and accessory contributions -/

/-- Source: DL 10/2002 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Preference entitlement of a shareholder in new shares, pro rata to the shares held (rounded down). -/
def preferenceEntitlement (newShares held totalShares : Nat) : Nat := newShares * held / totalShares

/-- Source: DL 10/2002 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Accessory contribution called: same multiple (per mille) of each holder's nominal value, at most 10 times it. -/
def accessoryContribution (nominal : Cents) (multiplePerMille : Nat) : Cents :=
  nominal * multiplePerMille / 1000

/-- Source: DL 10/2002 [anexo] art. 7 n.ºs 1, 3 (vigor 1900-01-01). A call is valid when the multiple is at most 10 and the general meeting resolved it with the statutory majority. -/
def accessoryCallValid (multiplePerMille : Nat) (resolutionPassed : Bool) : Bool :=
  multiplePerMille ≤ 10000 && resolutionPassed

/-- Source: DL 10/2002 [anexo] art. 7 n.º 4 (vigor 1900-01-01). In-kind contributions: value verified (CSC art. 28) and, if the board so decides, an independent expert study paid by the company. -/
def inKindContributionReady (valueVerified boardRequiresStudy studyDone : Bool) : Bool :=
  valueVerified && (!boardRequiresStudy || studyDone)

theorem accessory_within_cap (nominal : Cents) (m : Nat) (hn : 0 ≤ nominal)
    (h : accessoryCallValid m true = true) : accessoryContribution nominal m ≤ 10 * nominal := by
  simp only [accessoryCallValid, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [accessoryContribution]
  have h1 : nominal * (m : Int) ≤ nominal * 10000 :=
    Int.mul_le_mul_of_nonneg_left (by have := h.1; omega) hn
  generalize nominal * (m : Int) = p at *
  unfold Cents at *
  omega

/-! ## Anexo art. 8 — shareholdings -/

/-- The shareholders listed in the statutes. -/
inductive Holder | estado | coimbra | mirandaDoCorvo | lousa | refer | cp
  deriving DecidableEq, Repr

/-- Source: DL 10/2002 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Shareholdings in tenths of a percentage point: State 53 %, each municipality 14 %, REFER 2,5 %, CP 2,5 %. -/
def share : Holder → Nat
  | .estado => 530
  | .coimbra | .mirandaDoCorvo | .lousa => 140
  | .refer | .cp => 25

/-- Source: DL 10/2002 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Percentages change only by a transfer of shares to third parties previously authorised by joint order of the Finance and Equipment ministers. -/
def shareChangeValid (isTransferToThirdParty priorJointAuthorisation : Bool) : Bool :=
  isTransferToThirdParty && priorJointAuthorisation

def allHolders : List Holder := [.estado, .coimbra, .mirandaDoCorvo, .lousa, .refer, .cp]

/-- Combined capital of a set of holders (tenths of a percent). -/
def capitalOf (s : List Holder) : Nat := (s.map share).foldr (· + ·) 0

theorem shares_total : capitalOf allHolders = 1000 := by decide

/-! ## Anexo art. 12 and art. 15 — general meeting -/

/-- Source: DL 10/2002 [anexo] art. 12 n.ºs 2-3 (vigor 1900-01-01). A qualified resolution (statutes, capital, preference shares, accessory contributions, merger, division, dissolution) passes with two thirds of the capital at first call, a majority of the capital at second call (votes in tenths of a percent of 1000). -/
def qualifiedPasses (firstCall : Bool) (votesFor : Nat) : Bool :=
  if firstCall then 2000 ≤ 3 * votesFor else 1000 < 2 * votesFor

/-- Source: DL 10/2002 [anexo] art. 15 (vigor 1900-01-01). The general meeting meets at least once a year, and when the board, the sole auditor or holders of at least 5 % of the capital require it. -/
def meetingRequired (monthsSinceLastMeeting : Nat) (boardRequest auditorRequest : Bool)
    (requestingCapital : Nat) : Bool :=
  12 ≤ monthsSinceLastMeeting || boardRequest || auditorRequest || 50 ≤ requestingCapital

theorem state_alone_second_call :
    qualifiedPasses false (share .estado) = true ∧ qualifiedPasses true (share .estado) = false := by
  decide

/-- At first call a qualified resolution needs the State and at least one municipality: the State with REFER
and CP is not enough, all others together are not enough, State plus any one municipality is. -/
theorem firstCall_needs_state_and_municipality :
    qualifiedPasses true (capitalOf [.estado, .refer, .cp]) = false ∧
    qualifiedPasses true (capitalOf [.coimbra, .mirandaDoCorvo, .lousa, .refer, .cp]) = false ∧
    qualifiedPasses true (capitalOf [.estado, .lousa]) = true := by
  decide

theorem refer_cp_requisition :
    meetingRequired 0 false false (share .refer) = false ∧
    meetingRequired 0 false false (capitalOf [.refer, .cp]) = true := by
  decide

/-! ## Anexo art. 17 n.º 2 and art. 20 — board of directors -/

/-- Source: DL 10/2002 [anexo] art. 17 n.º 2 a) f) (vigor 1900-01-01). Financial thresholds of the reserved matters: a) amount ≥ 10 % of equity; f) global financial impact > 10 % of equity (last approved balance). -/
def reservedByAmount (isDisposalOrDebt : Bool) (amount equity : Int) : Bool :=
  if isDisposalOrDebt then decide (equity ≤ 10 * amount) else decide (equity < 10 * amount)

/-- Source: DL 10/2002 [anexo] art. 17 n.º 2 (vigor 1900-01-01). A reserved matter needs the agreement of the majority of the board members. -/
def reservedPasses (members votesFor : Nat) : Bool := members < 2 * votesFor

/-- Source: DL 10/2002 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Quorum: a majority of the members in office present, unless urgency recognised by the chair (then votes by correspondence or proxy). -/
def quorum (inOffice present : Nat) (urgencyRecognisedByChair : Bool) : Bool :=
  inOffice < 2 * present || urgencyRecognisedByChair

/-- Source: DL 10/2002 [anexo] art. 20 n.º 2 (vigor 1900-01-01). Ordinary resolution: majority of the votes present or represented; on a tie the chair's casting vote decides. -/
def ordinaryPasses (inOffice votesFor against abstentions : Nat) (urgency chairFor : Bool) : Bool :=
  let cast := votesFor + against + abstentions
  quorum inOffice cast urgency && (cast < 2 * votesFor || (2 * votesFor == cast && chairFor))

/-- Source: DL 10/2002 [anexo] art. 17 n.º 2, art. 20 (vigor 1900-01-01). A board resolution passes: reserved matters need the members' majority in addition to the ordinary rule. -/
def boardPasses (reserved : Bool) (inOffice votesFor against abstentions : Nat)
    (urgency chairFor : Bool) : Bool :=
  ordinaryPasses inOffice votesFor against abstentions urgency chairFor &&
    (!reserved || reservedPasses inOffice votesFor)

/-- The reserved-matter rule is strictly stronger: 7 members, 4 present, 3 for and 1 against passes an ordinary
resolution but not a reserved one. -/
theorem reserved_stricter_than_ordinary :
    boardPasses false 7 3 1 0 false false = true ∧ boardPasses true 7 3 1 0 false false = false := by
  decide

/-- At exactly 10 % of equity the a) disposal/debt threshold applies but the f) impact threshold does not. -/
theorem threshold_ten_percent (equity : Int) (h : 10 ∣ equity) :
    reservedByAmount true (equity / 10) equity = true ∧
    reservedByAmount false (equity / 10) equity = false := by
  obtain ⟨k, rfl⟩ := h
  have : 10 * k / 10 = k := Int.mul_ediv_cancel_left k (by decide)
  simp [reservedByAmount, this]

end Law.Acts.DL_10_2002.P007
