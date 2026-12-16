import Law.Common

/-!
# RCM 73/96, anexo (caderno de encargos of the 1996 public tender for 65 % of Banco de Fomento e Exterior)

## Articles formalized
* art. 1: the indivisible lot (52 000 000 shares of 1000$00, 65 % of the capital) and the implied capital.
* art. 4: who may bid (n.º 1), the 51 % lead (n.º 2), one bid per entity (n.ºs 3-5), "same entity" (n.º 6).
* art. 5: the size ceilings of n.º 2 (3000 / 240 / 120 milhões de contos), group cross-application (n.º 4),
  1995 consolidated / escudo counter-value (n.º 3), Banco de Portugal declaration (n.º 5), idoneidade (n.º 6).
* art. 6 n.º 6: three-member jury, majority, no abstention.
* art. 8: free leaflet / confidential documentation window, 50 000 000$00 deposit, refund and forfeiture.
* art. 10: which documents each kind of bidder must file (n.º 1), and the "three last exercises" count (al. e)).
* art. 11: 500 000 000$00 provisional caução, forfeiture on revocation, release deadlines.
* arts. 13-15: 45-day filing term, clarification thirds and 15-day extension, opening act on the next working day.
* arts. 17-18: liminary exclusion / conditional admission / definitive admission, 3 working days to complete.
* arts. 19-20: appeal within 5 working days, tacit rejection after 10.
* arts. 23, 26, 33: jury report (20 working days), delivery to the exchange (2), confirmation (2).
* art. 28: exclusion at the opening of offers, ranking by decreasing price.
* art. 29: the 10 % revision window, the 20$00 minimum increment, invalid revisions, end of revision.
* art. 30: who acquires, and the fallback when the winner does not pay.
* arts. 31-32: payment within 10 working days, foreign-investment extension, proof of payment.
* art. 37: five-year lock on 80 % of the Banco Borges & Irmão branches.

## Modelling choices and readings
* Money is in escudos (`Escudos := Int`); the contos ceilings of art. 5 are kept in contos (`Contos`).
* Working-day terms: time is an index into the sequence of working days (`WDay := Nat`, the statute gives no calendar);
  "nos k dias úteis subsequentes a t" means the act is due on a day `d` with `t < d ≤ t + k`.
* Art. 13: calendar days counted from publication (1996-05-21, the DR date shown in the DB), act day not counted.
  Art. 14's thirds of the 45-day term are days 1-15 and 16-30.
* Art. 15 n.º 1 "1.º dia útil seguinte": the working-day index after the one holding the filing deadline.
* Judgments of the jury or of the exchange ("considere indiciadora", "perturbadora", "essencial", "pertinente",
  "idóneos", "condicionadora") are `Bool` inputs.
* Art. 4 n.º 6 "relações de simples participação ou relações de participação recíproca de valor superior a 50 %": read
  with "superior a 50 %" qualifying both relations (`sameEntity`); the reading where any simple participation suffices is
  `sameEntityWide`; `sameEntity_readings_differ`.
* Art. 5 n.º 4: read as additional to the ceiling of the entity's own kind (credit institution in an insurance group must
  meet both a) and b)), not as a replacement.
* Art. 29 n.º 1-2: the difference is measured on total offers; since the lot is fixed this equals measuring per share.
  A revision equal to the current maximum is valid (it does not "alter" the maximum, n.º 5) and is what produces the tie
  of n.º 9 b).
* Art. 31 n.º 2/4: n.º 2 "prorrogado" and n.º 4 "nos três dias úteis subsequentes à decisão" are read with n.º 4 governing
  (`paymentDeadline`). If the decision came before the 7th working day this "extension" would end before the ordinary
  10-day term (`foreign_extension_can_shorten`). In practice a foreign-investment decision cannot come that fast, so this is
  a note, not a finding.
* Art. 32 says "nos três dias subsequentes" without "úteis", unlike every other term in the chapter; encoded as calendar
  days (`proofOfPaymentDue`). Note only.
* Art. 37 "em relação a 80 % dos balcões": the number of locked branches is read as rounded up (`lockedBranches`); the
  floor reading (`lockedBranchesFloor`) differs whenever the branch count is not a multiple of 5
  (`lockedBranches_readings_differ`).

## Findings
None.

## Left out
Purely organisational content: art. 1 n.º 3 (aims), art. 4 n.ºs 7-8, art. 6 n.ºs 1-5, 7-8, art. 8 n.º 4, art. 10 n.ºs 2-4
and the descriptive alíneas c), g), j), o), q), r), art. 13 n.º 2, art. 14 n.º 3, art. 15 n.ºs 2-7, art. 17 n.ºs 1-2, 5, 7-8,
art. 18 n.ºs 2, 4, art. 19 n.ºs 3-4, art. 20 n.º 1, art. 23 n.ºs 1-3, art. 26 n.º 2, art. 28 n.ºs 1-4, 8, art. 29 n.º 8,
art. 33 n.ºs 2-3. The base price (art. 7) is a parameter: it lies outside this batch.
-/

namespace Law.Acts.RCM_73_1996.P007

open Law

abbrev Escudos := Int
abbrev Contos := Nat
abbrev WDay := Nat

/-- "within the k working days following t": due on some `d` with `t < d ≤ t + k`. -/
def withinWD (t k d : WDay) : Bool := t < d && d ≤ t + k

/-! ## Art. 1 — the lot -/

/-- Source: RCM 73/1996 [anexo] art. 1 n.º 1 (vigor 1900-01-01). Size of the indivisible lot, in shares. -/
def lotShares : Nat := 52000000

/-- Source: RCM 73/1996 [anexo] art. 1 n.º 1 (vigor 1900-01-01). Nominal value per share, 1000$00. -/
def nominalPerShare : Escudos := 1000

/-- Source: RCM 73/1996 [anexo] art. 1 n.º 2 (vigor 1900-01-01). The lot is 65 % of the capital (percent). -/
def lotPercent : Nat := 65

/-- Total shares of the bank implied by art. 1 n.ºs 1-2 (52 000 000 = 65 %). -/
def capitalShares : Nat := 80000000

theorem lot_is_65_percent : lotShares * 100 = lotPercent * capitalShares := by decide

/-- Nominal value of the lot: 52 000 000 000$00. -/
theorem lot_nominal : (lotShares : Int) * nominalPerShare = 52000000000 := by decide

/-! ## Art. 4 — bidders -/

inductive Kind | creditInstitution | insurer | other
  deriving DecidableEq, Repr

def Kind.qualified : Kind → Bool
  | .creditInstitution | .insurer => true
  | .other => false

structure Member where
  id : Nat
  kind : Kind
  /-- shares of the bank this member proposes to acquire -/
  shares : Nat

structure Bidder where
  isGroup : Bool
  members : List Member
  /-- the leader (for a group); for an individual bidder, its single member -/
  leader : Member

/-- Source: RCM 73/1996 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Open to credit institutions and insurers, and to
groups led by one of them. -/
def eligibleBidder (b : Bidder) : Bool :=
  if b.isGroup then b.leader.kind.qualified && b.members.any (fun m => m.id == b.leader.id)
  else b.leader.kind.qualified && b.members.length == 1

/-- Shares equal to 51 % of the capital. -/
def shares51 : Nat := capitalShares * 51 / 100

/-- Source: RCM 73/1996 [anexo] art. 4 n.º 2 (vigor 1900-01-01). At least 51 % of the capital must be bid for by one
credit institution or insurer. -/
def lead51 (b : Bidder) : Bool :=
  b.members.any (fun m => m.kind.qualified && decide (shares51 ≤ m.shares))

/-- An individual bidder acquires the whole indivisible lot, so art. 4 n.º 2 holds automatically for it. -/
theorem individual_meets_lead51 (m : Member) (hk : m.kind.qualified = true) (hs : m.shares = lotShares) :
    lead51 ⟨false, [m], m⟩ = true := by
  simp [lead51, hk, hs, shares51, capitalShares, lotShares]

/-- 51 % of the capital is 40 800 000 shares, i.e. more than three quarters of the lot. -/
theorem shares51_value : shares51 = 40800000 ∧ 4 * shares51 > 3 * lotShares := by decide

/-- Source: RCM 73/1996 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Each bidder files one proposal; with n.ºs 4-5 no
entity may appear in more than one bidder (two groups, or a group and an individual bid). `same` is the identification
of art. 4 n.º 6. -/
def oneBidPerEntity (same : Nat → Nat → Bool) (bs : List Bidder) : Bool :=
  let ids := bs.flatMap (fun b => b.members.map (·.id))
  ids.all (fun e => (bs.filter (fun b => b.members.any (fun m => same e m.id))).length ≤ 1)

/-- Source: RCM 73/1996 [anexo] art. 4 n.º 4 (vigor 1900-01-01). No entity in more than one group. -/
def notInTwoGroups (same : Nat → Nat → Bool) (bs : List Bidder) (e : Nat) : Bool :=
  (bs.filter (fun b => b.isGroup && b.members.any (fun m => same e m.id))).length ≤ 1

/-- Source: RCM 73/1996 [anexo] art. 4 n.º 5 (vigor 1900-01-01). No entity both in a group and bidding alone. -/
def notGroupAndAlone (same : Nat → Nat → Bool) (bs : List Bidder) (e : Nat) : Bool :=
  !((bs.any (fun b => b.isGroup && b.members.any (fun m => same e m.id))) &&
    (bs.any (fun b => !b.isGroup && b.members.any (fun m => same e m.id))))

structure Link where
  /-- percentage of the capital of one company held by the other (simple participation), or the higher
  reciprocal holding -/
  holdingPct : Nat
  /-- whether a simple-participation or reciprocal-participation relation exists at all -/
  related : Bool
  /-- both controlled by the same shareholder -/
  sameController : Bool

/-- Source: RCM 73/1996 [anexo] art. 4 n.º 6 (vigor 1900-01-01). Same entity: a participation relation above 50 % of the
capital of one of them, or common control ("superior a 50 %" read as qualifying both relations). -/
def sameEntity (l : Link) : Bool := (l.related && decide (50 < l.holdingPct)) || l.sameController

/-- Wider reading: any simple participation relation suffices; only reciprocal ones need > 50 %. -/
def sameEntityWide (l : Link) (simple : Bool) : Bool :=
  (l.related && (simple || decide (50 < l.holdingPct))) || l.sameController

theorem sameEntity_readings_differ :
    sameEntity ⟨20, true, false⟩ = false ∧ sameEntityWide ⟨20, true, false⟩ true = true := by decide

/-! ## Art. 5 — requirements -/

structure Size where
  netAssets : Contos      -- activo líquido (credit institutions)
  ownFunds : Contos       -- fundos próprios (credit institutions)
  equity : Contos         -- capital próprio (insurers)

def million : Nat := 1000000

/-- Source: RCM 73/1996 [anexo] art. 5 n.º 2 a) (vigor 1900-01-01). Credit institutions: net assets ≤ 3000 milhões
de contos and own funds ≤ 240 milhões de contos. -/
def creditCeilingsOk (s : Size) : Bool :=
  decide (s.netAssets ≤ 3000 * million) && decide (s.ownFunds ≤ 240 * million)

/-- Source: RCM 73/1996 [anexo] art. 5 n.º 2 b) (vigor 1900-01-01). Insurers: equity ≤ 120 milhões de contos. -/
def insurerCeilingOk (s : Size) : Bool := decide (s.equity ≤ 120 * million)

/-- Source: RCM 73/1996 [anexo] art. 5 n.º 3 b) (vigor 1900-01-01). Foreign figures: escudo counter-value at
1995-12-31 (`rate` = contos per unit of foreign currency, times 1000, a parameter). -/
def toContos (foreignAmount rateMilli : Nat) : Contos := foreignAmount * rateMilli / 1000

/-- Source: RCM 73/1996 [anexo] art. 5 n.º 4 (vigor 1900-01-01). With n.ºs 2-3 (1995 consolidated group figures): a
credit institution in a group with insurance activity must also meet b), an insurer in a group with banking activity
must also meet a). -/
def sizeOk (k : Kind) (groupHasOther : Bool) (s : Size) : Bool :=
  match k with
  | .creditInstitution => creditCeilingsOk s && (!groupHasOther || insurerCeilingOk s)
  | .insurer => insurerCeilingOk s && (!groupHasOther || creditCeilingsOk s)
  | .other => false

/-- Source: RCM 73/1996 [anexo] art. 5 n.º 5 (vigor 1900-01-01). A Banco de Portugal non-objection declaration is
needed by the n.º 1 entities (acquiring 51 %) and by group members acquiring at least 10 % of the capital. -/
def needsBdPDeclaration (inGroup : Bool) (shares : Nat) (isLead51 : Bool) : Bool :=
  isLead51 || (inGroup && decide (capitalShares * 10 ≤ shares * 100))

/-- Source: RCM 73/1996 [anexo] art. 5 n.º 6 (vigor 1900-01-01). With n.ºs 1-5: requirements for a qualified entity
acquiring 51 % (management experience / capacity and idoneidade are judgments). -/
def requirementsMet (k : Kind) (groupHasOther : Bool) (s : Size) (capacity idoneo bdp : Bool) : Bool :=
  sizeOk k groupHasOther s && capacity && idoneo && bdp

/-- The ceilings are a cliff: one conto above 120 milhões disqualifies an insurer. -/
theorem insurer_cliff (s : Size) (h : s.equity = 120 * million + 1) : sizeOk .insurer false s = false := by
  simp [sizeOk, insurerCeilingOk, h]

/-- n.º 4 bites: a credit institution within its own ceilings is excluded if its group's equity exceeds b). -/
theorem cross_ceiling_bites :
    sizeOk .creditInstitution false ⟨1, 1, 200 * million⟩ = true ∧
    sizeOk .creditInstitution true ⟨1, 1, 200 * million⟩ = false := by decide

/-! ## Art. 6 n.º 6 — jury vote -/

/-- Source: RCM 73/1996 [anexo] art. 6 n.º 6 (vigor 1900-01-01). Three members (n.º 1), majority, no abstention. -/
def juryApproves (v1 v2 v3 : Bool) : Bool :=
  decide (2 ≤ [v1, v2, v3].countP id)

/-- With three members and no abstention there is never a deadlock: exactly one side has a majority. -/
theorem jury_no_deadlock (v1 v2 v3 : Bool) :
    juryApproves v1 v2 v3 = !juryApproves (!v1) (!v2) (!v3) := by
  cases v1 <;> cases v2 <;> cases v3 <;> decide

/-! ## Arts. 13-15 — filing term -/

/-- Source: RCM 73/1996 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Proposals are due by 17h of the 45th day after
publication. -/
def filingDay : Nat := 45

def publication : Date := ⟨1996, 5, 21⟩

def filingDeadline : Date := publication.addDays filingDay

theorem filingDeadline_date : filingDeadline = ⟨1996, 7, 5⟩ := by decide +kernel

/-- Source: RCM 73/1996 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Timely filing: day ≤ 45, and on day 45 by 17h. -/
def filedInTime (day hour : Nat) : Bool := day < filingDay || (day == filingDay && hour < 17)

/-- Source: RCM 73/1996 [anexo] art. 8 n.ºs 1-2 (vigor 1900-01-01). Leaflet and confidential documentation are
available from publication until five days before the end of the filing term. -/
def documentationAvailable (day : Nat) : Bool := decide (day ≤ filingDay - 5)

/-- Source: RCM 73/1996 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Deposit for the confidential documentation,
50 000 000$00. -/
def docDeposit : Escudos := 50000000

inductive ProposalFate | none | excludedLiminar | excludedConditional | admitted
  deriving DecidableEq, Repr

/-- Source: RCM 73/1996 [anexo] art. 8 n.º 3 (vigor 1900-01-01). The deposit is lost by those who file no proposal or
whose proposal is excluded under art. 17 n.º 3 or art. 18 n.º 3; otherwise it is refunded (n.º 2) within three working
days of formal admission. -/
def depositRefunded : ProposalFate → Bool
  | .admitted => true
  | _ => false

/-- Source: RCM 73/1996 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Refund due within three working days of admission. -/
def depositRefundInTime (admission refund : WDay) : Bool := withinWD admission 3 refund

/-- Source: RCM 73/1996 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Clarification requests in the first third of the
45-day term, answers in the second third. -/
def requestWindow (day : Nat) : Bool := 1 ≤ day && day ≤ filingDay / 3
def answerWindow (day : Nat) : Bool := filingDay / 3 < day && day ≤ 2 * filingDay / 3

/-- Source: RCM 73/1996 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Extension of the filing term (≤ 15 days) only if the
jury did not answer in time, the interested party asks, and the jury finds the doubt pertinent. -/
def extensionAllowed (requestedInWindow answeredInWindow asked pertinent : Bool) (days : Nat) : Bool :=
  requestedInWindow && !answeredInWindow && asked && pertinent && decide (days ≤ 15)

theorem windows_value : (∀ d, requestWindow d = true ↔ 1 ≤ d ∧ d ≤ 15) ∧
    (∀ d, answerWindow d = true ↔ 15 < d ∧ d ≤ 30) := by
  constructor <;> intro d <;> simp [requestWindow, answerWindow, filingDay]

/-- The longest possible filing term is 60 days after publication. -/
theorem extended_term_max (r a k p : Bool) (days : Nat) (h : extensionAllowed r a k p days = true) :
    filingDay + days ≤ 60 := by
  simp [extensionAllowed, filingDay] at *; omega

/-- Source: RCM 73/1996 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Public opening act at 10h on the first working day
after the filing deadline (index of the working day holding the deadline, plus one). -/
def openingAct (deadlineWD : WDay) : WDay := deadlineWD + 1

/-! ## Art. 10 — documents -/

structure Profile where
  isGroup : Bool          -- bidder is a group
  collective : Bool       -- legal person
  natural : Bool          -- natural person
  soleTrader : Bool       -- natural person who is an empresário em nome individual
  lead51 : Bool           -- entity of art. 4 n.º 2
  needsBdP : Bool         -- entity of art. 5 n.º 5
  inBankGroup : Bool      -- credit institution / insurer in a group with banking activity

inductive Doc | a | b | d | e | f | g | h | i | j | l | m | n | o | p
  deriving DecidableEq, Repr

/-- Source: RCM 73/1996 [anexo] art. 10 n.º 1 (vigor 1996-05-30). Which documents an entity must file. -/
def requires (p : Profile) : Doc → Bool
  | .a => p.needsBdP
  | .b => p.lead51
  | .d => p.collective
  | .e => p.collective
  | .f => p.lead51
  | .g => p.inBankGroup
  | .h => p.natural
  | .i => p.soleTrader || p.collective
  | .j => p.natural || p.collective
  | .l | .m | .n => p.isGroup
  | .o => true
  | .p => p.collective

/-- Source: RCM 73/1996 [anexo] art. 10 n.º 1 e) (vigor 1996-05-30). Accounts of the last three closed exercises, or
of all closed exercises if the company was formed less than three years ago. -/
def exercisesRequired (closedSinceFormation : Nat) : Nat := min 3 closedSinceFormation

/-! ## Art. 11 — provisional caução -/

/-- Source: RCM 73/1996 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Provisional caução of 500 000 000$00. -/
def provisionalCaucao : Escudos := 500000000

theorem caucao_ten_times_deposit : provisionalCaucao = 10 * docDeposit := by decide

inductive CaucaoCase | revoked | selected | excluded | passedOver
  deriving DecidableEq, Repr

/-- Source: RCM 73/1996 [anexo] art. 11 n.ºs 2-4 (vigor 1900-01-01). Forfeited on revocation; otherwise released within
five working days after: the art. 25 caução (selected), the art. 15 act (excluded), the art. 24 resolution (passed over).
`none` = forfeited. -/
def caucaoReleaseBy (c : CaucaoCase) (t25 t15 t24 : WDay) : Option WDay :=
  match c with
  | .revoked => none
  | .selected => some (t25 + 5)
  | .excluded => some (t15 + 5)
  | .passedOver => some (t24 + 5)

/-! ## Arts. 17-18 — admission -/

structure Defects where
  lateOrWrongPlace : Bool
  breachesArt4 : Bool          -- art. 4 n.ºs 1-5
  revealsPrice : Bool          -- judgment of the jury
  organisationPerturbs : Bool  -- art. 12 breach the jury finds disturbing
  conditioningClause : Bool    -- judgment of the jury
  missingDocs : Bool
  missingElements : Bool

inductive Admission | excluded | conditional | admitted
  deriving DecidableEq, Repr

/-- Source: RCM 73/1996 [anexo] art. 17 n.ºs 3-4 (vigor 1900-01-01). Liminary exclusion grounds prevail; otherwise a
proposal missing documents or elements is admitted conditionally. -/
def formalAdmission (x : Defects) : Admission :=
  if x.lateOrWrongPlace || x.breachesArt4 || x.revealsPrice || x.organisationPerturbs || x.conditioningClause then
    .excluded
  else if x.missingDocs || x.missingElements then .conditional
  else .admitted

/-- Source: RCM 73/1996 [anexo] art. 17 n.º 6 (vigor 1900-01-01). Up to three working days to complete. -/
def completionDeadline (act : WDay) : WDay := act + 3

/-- Source: RCM 73/1996 [anexo] art. 18 n.º 1 (vigor 1900-01-01). The act resumes at 11h on the first working day after
the completion deadline. -/
def resumedAct (completionDue : WDay) : WDay := completionDue + 1

/-- Source: RCM 73/1996 [anexo] art. 18 n.º 3 (vigor 1900-01-01). A conditionally admitted proposal is excluded if the
documents come late or elsewhere, an omission persists that the jury finds essential, or the new papers reveal the
price or carry a conditioning clause; otherwise it is admitted. -/
def definitiveAdmission (deliveredDay : WDay) (act : WDay) (inPlace omissionPersists essential revealsPrice
    conditioning : Bool) : Bool :=
  !(!(inPlace && decide (deliveredDay ≤ completionDeadline act)) || (omissionPersists && essential) ||
    revealsPrice || conditioning)

theorem conditional_needs_no_exclusion_ground (x : Defects) (h : formalAdmission x = .conditional) :
    x.lateOrWrongPlace = false ∧ x.breachesArt4 = false := by
  unfold formalAdmission at h
  cases h1 : x.lateOrWrongPlace <;> cases h2 : x.breachesArt4 <;> simp_all

/-! ## Arts. 19-20, 23, 26, 33 — terms -/

/-- Source: RCM 73/1996 [anexo] art. 19 n.ºs 1-2 (vigor 1900-01-01). Only decisions on art. 15 n.º 5 reclamations are
appealable, within five working days of notification (or of delivery of the minutes' certificate). -/
def appealInTime (onReclamation : Bool) (start filed : WDay) : Bool := onReclamation && withinWD start 5 filed

/-- Source: RCM 73/1996 [anexo] art. 20 n.º 2 (vigor 1900-01-01). The appeal is deemed rejected if no decision is
notified within ten working days of filing. -/
def appealTacitlyRejected (filed : WDay) (notified : Option WDay) : WDay → Bool
  | today => match notified with
    | some n => decide (filed + 10 < n) && decide (filed + 10 < today)
    | none => decide (filed + 10 < today)

/-- Source: RCM 73/1996 [anexo] art. 23 n.º 4 (vigor 1900-01-01). Jury report sent within 20 working days of the end
of the art. 15 act. -/
def reportInTime (act15End sent : WDay) : Bool := withinWD act15End 20 sent

/-- Source: RCM 73/1996 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Sealed offers delivered to the exchange within two
working days after the deadline for proof of the art. 25 caução. -/
def offersDeliveredInTime (caucaoProofDue delivered : WDay) : Bool := withinWD caucaoProofDue 2 delivered

/-- Source: RCM 73/1996 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Jury informs the Council of Ministers within two
working days of receiving proof of payment. -/
def confirmationInTime (proofReceived informed : WDay) : Bool := withinWD proofReceived 2 informed

/-! ## Art. 28 — opening of offers -/

/-- Source: RCM 73/1996 [anexo] art. 28 n.º 5 (vigor 1900-01-01). Exclusion at the opening of offers: price below the
art. 7 base price, a format breach the exchange finds disturbing, or a conditioning clause. -/
def excludedAtOpening (basePrice price : Escudos) (formatBreachDisturbs conditioning : Bool) : Bool :=
  decide (price < basePrice) || formatBreachDisturbs || conditioning

/-- Source: RCM 73/1996 [anexo] art. 28 n.ºs 6-7 (vigor 1900-01-01). The list is ranked by decreasing price (ties
ordered by lot, so any order among equal prices is acceptable). -/
def validRanking : List Escudos → Bool
  | a :: b :: rest => decide (b ≤ a) && validRanking (b :: rest)
  | _ => true

/-! ## Art. 29 — revision of offers -/

/-- Source: RCM 73/1996 [anexo] art. 29 n.ºs 1-2 (vigor 1900-01-01). Revision is open iff the gap between the 1st and
2nd offers is at most 10 % of the 1st offer; otherwise the highest offer wins. -/
def revisionOpen (first second : Escudos) : Bool := decide ((first - second) * 100 ≤ 10 * first)

/-- Source: RCM 73/1996 [anexo] art. 29 n.º 5 (vigor 1900-01-01). Minimum increment, 20$00 per share. -/
def minIncrement : Escudos := 20

/-- Source: RCM 73/1996 [anexo] art. 29 n.ºs 5-6 (vigor 1900-01-01). A revised per-share price is valid iff it equals
the current maximum or exceeds it by at least 20$00; anything else is "inexistente". -/
def revisionValid (currentMax bid : Escudos) : Bool :=
  bid == currentMax || decide (currentMax + minIncrement ≤ bid)

/-- Source: RCM 73/1996 [anexo] art. 29 n.º 7 (vigor 1900-01-01). After an invalid or missing revision the bidder keeps
its previous price and drops out of further revision. -/
def afterRevision (previous currentMax : Escudos) (bid : Option Escudos) : Escudos × Bool :=
  match bid with
  | some b => if revisionValid currentMax b then (b, true) else (previous, false)
  | none => (previous, false)

/-- Source: RCM 73/1996 [anexo] art. 29 n.º 9 (vigor 1900-01-01). Revision ends when no remaining bidder matches or
beats the maximum (a), or a full round brings no higher offer after a round that ended in a tie (b, then a draw). -/
def revisionEnds (anyMatchOrBeat anyHigherThisRound previousRoundTie : Bool) : Bool :=
  !anyMatchOrBeat || (!anyHigherThisRound && previousRoundTie)

/-- n.ºs 1-2 partition the cases. -/
theorem revision_partition (f s : Escudos) :
    revisionOpen f s = true ↔ ¬ ((f - s) * 100 > 10 * f) := by
  simp [revisionOpen]

/-- Cliff: at a 10 % gap revision is open, one escudo more closes it (offers on a 1000-escudo scale). -/
theorem revision_cliff : revisionOpen 1000 900 = true ∧ revisionOpen 1000 899 = false := by decide

/-- The valid revisions leave a dead band of 19$00 above the current maximum. -/
theorem revision_dead_band (m b : Escudos) (h1 : m < b) (h2 : b < m + 20) : revisionValid m b = false := by
  unfold Escudos at *; simp only [revisionValid, minIncrement, Bool.or_eq_false_iff, beq_eq_false_iff_ne, decide_eq_false_iff_not]
  exact ⟨fun h => by subst h; exact Int.lt_irrefl _ h1, Int.not_le.mpr h2⟩

/-! ## Art. 30 — acquirer -/

/-- Source: RCM 73/1996 [anexo] art. 30 n.ºs 1 and 3 (vigor 1900-01-01). The sale goes to the first of the final
ranking (highest price; ties by the art. 28 list or the art. 29 n.º 9 b) draw); each winner that fails to pay for
reasons attributable to it is replaced by the next. -/
def acquirer {α : Type} (finalRanking : List α) (defaults : Nat) : Option α := finalRanking[defaults]?

/-! ## Arts. 31-32 — payment -/

/-- Source: RCM 73/1996 [anexo] art. 31 n.ºs 1-2, 4 (vigor 1900-01-01). Payment within ten working days of the
determination; if a prior foreign-investment declaration is required, within three working days of its decision (or
tacit approval). -/
def paymentDeadline (determination : WDay) (foreignDecl : Option WDay) : WDay :=
  match foreignDecl with
  | some decision => decision + 3
  | none => determination + 10

/-- Source: RCM 73/1996 [anexo] art. 31 n.º 3 (vigor 1900-01-01). Proof that the declaration was filed, within three
working days of the determination. -/
def foreignProofInTime (determination proof : WDay) : Bool := withinWD determination 3 proof

/-- Source: RCM 73/1996 [anexo] art. 31 n.º 5 (vigor 1900-01-01). The Treasury pays on to PARTEST, IPE and CTT within
five working days of the payment. -/
def onwardPaymentInTime (paid onward : WDay) : Bool := withinWD paid 5 onward

/-- Source: RCM 73/1996 [anexo] art. 32 (vigor 1900-01-01). Proof of payment before the jury within three (calendar)
days after payment. -/
def proofOfPaymentDue (paid : Date) : Date := paid.addDays 3

theorem foreign_extension_can_shorten (t d : WDay) (h : d < t + 7) :
    paymentDeadline t (some d) < paymentDeadline t none := by
  simp [paymentDeadline]; omega

/-! ## Art. 37 — Banco Borges & Irmão branches -/

/-- Source: RCM 73/1996 [anexo] art. 37 (vigor 1900-01-01). For five years from publication of the resolution naming the
winner, no transaction over 80 % of the branches existing at that date (rounded up). -/
def lockedBranches (n : Nat) : Nat := (80 * n + 99) / 100

def lockedBranchesFloor (n : Nat) : Nat := 80 * n / 100

/-- Source: RCM 73/1996 [anexo] art. 37 (vigor 1900-01-01). Whether a transaction on day `t` falls in the lock period. -/
def inLockPeriod (pub t : Date) : Bool := decide (pub ≤ t) && decide (t < ⟨pub.y + 5, pub.m, pub.d⟩)

theorem lockedBranches_readings_differ : lockedBranches 101 = 81 ∧ lockedBranchesFloor 101 = 80 := by decide

end Law.Acts.RCM_73_1996.P007
