import Law.Common

/-!
# RCM 71/93, caderno de encargos of the 1993 public tender for the sale of AGA - Álcool e Géneros Alimentares, S. A.

## Articles formalized
* art. 2: who may bid, one proposal per bidder, one group per entity, no group + individual (n.ºs 1-4), "same entity"
  (n.º 5), joint and several liability of group members (n.º 7).
* art. 5: three-member jury, majority, no abstention (n.ºs 1, 7), recorded dissent (n.º 8).
* art. 6: base price 1500$00 per share (n.º 1); a pronto or 50 % + up to four equal semestral instalments with interest
  at a 180-day rate proposed by the bidder (n.ºs 2-3); prepayment (n.º 4); acceleration on default (n.º 5).
* art. 7: free documents window, 5 000 000$00 deposit for the confidential documentation, refund and forfeiture, visits.
* art. 9: which documents each kind of bidder must file, the 10 % thresholds and the "three last exercises" count.
* art. 10: 150 000 000$00 provisional caução, forfeiture, release for the winner and for the losers.
* arts. 12-14: filing by 13 h of the 45th day, clarification thirds and the 15-day extension, opening at 14 h.
* art. 18: the 5 % revision window, the 10 000 000$00 minimum increment, invalid revisions, end of revision.
* arts. 20-22, 24-25: report (10 working days), notification (5 days, postponed until the cisão is registered),
  payment (10 working days, foreign-investment extension), homologation (20 days), contract (5 working days),
  forfeiture and the fallback buyer.

## Modelling choices and readings
* Money in escudos (`Escudos := Int`). Rates in milli-percent (`Law.Rate`, 100 % = 100000).
* Working-day terms use an index into the sequence of working days (`WDay`); calendar-day terms use a day index (`CDay`);
  the statute gives no calendar. "nos k dias úteis seguintes a t" = due on `d` with `t < d ≤ t + k`.
* The lot (200 000 shares, art. 1 n.º 2) is read from outside the batch and defined locally with its source.
* Art. 2 n.º 5 "relações de simples participação ou de participações recíprocas de valor superior a 50 %": read with
  "superior a 50 %" qualifying both relations (`sameEntity`); `sameEntityWide` is the reading where any simple
  participation suffices; `sameEntity_readings_differ`.
* Art. 5: with three members, yes/no votes only, a majority always exists (`jury_always_decides`).
* Art. 6 n.º 2 b): interest of each instalment = outstanding balance × the 180-day rate (one semester per instalment).
  Equal instalments are computed by integer division; the rounding residue (< n escudos) is not allocated by the text.
* Arts. 22 n.º 2 and 24 n.º 1 say "primeira prestação" for what art. 6 n.º 2 b) calls the 50 % paid in the 10 working
  days after notification; art. 6 n.º 3 uses "primeira prestação" for the first semestral instalment, due 6 months after
  the contract, which itself presupposes homologation. Read literally, arts. 24-25 would be circular; the 10-day term of
  art. 22 n.º 2 matches art. 6 n.º 2 b), so "primeira prestação" there is read as the 50 % down payment. Note only.
* Art. 13: the thirds are of the 45-day term fixed in art. 12 (days 1-15 and 16-30).
* Art. 22 n.ºs 3/5: as in RCM 73/96, n.º 5 (3 working days after the decision) governs; if the decision came very early
  the "extension" would end before the ordinary 10-day term (`foreign_extension_can_shorten`). Note only.
* Art. 17 (outside the batch, read in the DB) ranks offers by price only, so the payment modality and the rate proposed
  under art. 6 n.º 2 b) do not affect ranking. Note only.
* Judgments ("julgar conveniente", "pertinente", "imputável") are `Bool` inputs.

## Findings
* Art. 18 n.º 5 (`shortRaise_stands_literally`): depends on the reading. N.º 5 asks for «um
  acréscimo mínimo de 10000000$00» and, unlike n.º 6 («considerando-se como inexistentes se tal
  acontecer»), does not say what happens to a shorter raise:
  - it stands as the new offer: then the rule has a defect, as n.º 5 asks for a minimum that has
    no effect;
  - it does not change the top bid, and the bidder cannot revise again, because n.º 8 covers the
    «casos previstos nos n.os 5, 6 e 7». The later RCM 73/1996 art. 29 n.º 5 says so for the same
    rule: «considerando-se como inexistente se tal não acontecer». No defect.
  `literal_bars_valid_raiser` is not a finding: n.º 8 cannot bar a bidder who raises validly,
  because n.os 1, 3 and 10 a) provide for successive rounds. The act is of 1993 and is spent.
* `successor_caucao_released_first`: depends on the reading. Art. 10 n.º 2 says that the winner,
  «bem como o que lhe suceder nos termos do n.º 3 do artigo 25.º, perderá a favor da Direcção-Geral
  do Tesouro a caução provisória». By n.º 4, within 5 working days of the art. 21 n.º 2
  notification, «serão liberadas as cauções provisórias prestadas pelos concorrentes preteridos»,
  and the art. 25 n.º 3 succession (failure to sign the contract) can only come later.
  - If «preteridos» are all the losing bidders, the successor's caução is already released when it
    succeeds, and the forfeiture of n.º 2 has nothing left to bite on.
  - If «preteridos» leaves out whoever can still succeed the winner (art. 21 n.º 4 uses other words,
    «os restantes concorrentes»), that caução stays until the contract. No defect. No theorem
    encodes this reading.

## Left out
Organisational content: art. 2 n.º 6 (definition of "concorrente"), art. 5 n.ºs 2-6, art. 7 n.º 4 (secrecy),
art. 9 n.ºs 3-4, art. 12 n.º 2 (receipt contents), art. 13 n.º 3 (publication of answers), art. 14 n.º 2, art. 18 n.º 9,
art. 20 n.º 2, art. 21 n.º 1, art. 24 n.ºs 2-3, art. 25 n.º 2.
-/

namespace Law.Acts.RCM_71_1993.P007

open Law

abbrev Escudos := Int
abbrev WDay := Nat
abbrev CDay := Nat

/-- "within the k working days following t": due on some `d` with `t < d ≤ t + k`. -/
def withinWD (t k d : WDay) : Bool := t < d && d ≤ t + k

/-! ## Lot (outside the batch) -/

/-- Source: RCM 71/1993 [decreto] art. 1 n.º 2 (vigor 1900-01-01). The lot: 200 000 shares (whole capital of AGA). -/
def lotShares : Nat := 200000

/-! ## Art. 2 — bidders -/

structure Bidder where
  id : Nat
  /-- entity ids composing the bidder (one for an individual bidder) -/
  members : List Nat
  isGroup : Bool
  /-- number of proposals filed -/
  proposals : Nat

/-- Relations between two entities relevant to art. 2 n.º 5 (percent of the capital of one of them). -/
structure Link where
  simplePct : Nat
  reciprocalPct : Nat
  sameControllingShareholder : Bool

/-- Source: RCM 71/1993 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Two entities count as one when a simple or
reciprocal participation exceeds 50 % of the capital of one of them, or when the same shareholder dominates both. -/
def sameEntity (l : Link) : Bool :=
  l.simplePct > 50 || l.reciprocalPct > 50 || l.sameControllingShareholder

/-- Alternative reading of art. 2 n.º 5: any simple participation suffices; "superior a 50 %" qualifies only the
reciprocal one. -/
def sameEntityWide (l : Link) : Bool :=
  l.simplePct > 0 || l.reciprocalPct > 50 || l.sameControllingShareholder

theorem sameEntity_readings_differ :
    sameEntity ⟨10, 0, false⟩ = false ∧ sameEntityWide ⟨10, 0, false⟩ = true := by decide

theorem sameEntity_implies_wide (l : Link) : sameEntity l = true → sameEntityWide l = true := by
  unfold sameEntity sameEntityWide
  intro h
  cases h1 : decide (l.simplePct > 50) <;> cases h2 : decide (l.simplePct > 0) <;>
    simp_all <;> omega

/-- Source: RCM 71/1993 [decreto] art. 2 n.ºs 1-4 (vigor 1900-01-01). Entries are admissible when each bidder files one
proposal (n.º 2), an individual bidder has one entity (n.º 1), and no entity (up to the art. 2 n.º 5 equivalence `same`)
belongs to two bidders, which covers both two groups (n.º 3) and a group plus an individual bid (n.º 4). -/
def entriesAdmissible (same : Nat → Nat → Bool) (bs : List Bidder) : Bool :=
  bs.all (fun b => b.proposals == 1 && (b.isGroup || b.members.length == 1)) &&
  bs.all (fun b => bs.all (fun c => b.id == c.id ||
    b.members.all (fun e => c.members.all (fun f => !(e == f || same e f)))))

/-- Source: RCM 71/1993 [decreto] art. 2 n.º 7 (vigor 1900-01-01). Group members are jointly and severally liable:
each may be required to pay the whole obligation. -/
def memberLiability (_member : Nat) (obligation : Escudos) : Escudos := obligation

/-! ## Art. 5 — jury -/

/-- Source: RCM 71/1993 [decreto] art. 5 n.ºs 1 e 7 (vigor 1900-01-01). Three members, majority, no abstention:
`votes` are the three yes/no votes. -/
def juryApproves (v1 v2 v3 : Bool) : Bool :=
  ([v1, v2, v3].filter id).length ≥ 2

/-- Source: RCM 71/1993 [decreto] art. 5 n.º 8 (vigor 1900-01-01). The minutes must mention any dissenting vote. -/
def minutesMustRecordDissent (v1 v2 v3 : Bool) : Bool :=
  let r := juryApproves v1 v2 v3
  v1 != r || v2 != r || v3 != r

/-- With no abstention, the motion or its negation always has a majority. -/
theorem jury_always_decides (a b c : Bool) :
    juryApproves a b c = true ∨ juryApproves (!a) (!b) (!c) = true := by
  cases a <;> cases b <;> cases c <;> decide

/-! ## Art. 6 — price and payment -/

/-- Source: RCM 71/1993 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Base price: 1500$00 per share. -/
def basePricePerShare : Escudos := 1500

/-- Base value of the whole lot: 300 000 000$00. -/
theorem base_total : basePricePerShare * (lotShares : Int) = 300000000 := by decide

inductive Modality | aPronto | instalments (n : Nat) (rate : Rate)
  deriving DecidableEq, Repr

/-- Source: RCM 71/1993 [decreto] art. 6 n.º 2 b) (vigor 1900-01-01). At most four semestral instalments (at least one). -/
def Modality.valid : Modality → Bool
  | .aPronto => true
  | .instalments n r => 1 ≤ n && n ≤ 4 && r ≥ 0

/-- Source: RCM 71/1993 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Amount due within 10 working days of the art. 21
n.º 2 notification: the whole price a pronto, 50 % otherwise. -/
def downPayment (price : Escudos) : Modality → Escudos
  | .aPronto => price
  | .instalments _ _ => price / 2

/-- Source: RCM 71/1993 [decreto] art. 6 n.º 2 b) (vigor 1900-01-01). Principal of each of the `n` equal instalments. -/
def instalmentPrincipal (price : Escudos) (n : Nat) : Escudos := (price - price / 2) / n

/-- Outstanding principal before instalment `k` (1-based). -/
def outstandingBefore (price : Escudos) (n k : Nat) : Escudos :=
  (price - price / 2) - instalmentPrincipal price n * (k - 1)

/-- Source: RCM 71/1993 [decreto] art. 6 n.ºs 2 b) e 3 (vigor 1900-01-01). Interest added to instalment `k`: the
outstanding balance at the 180-day rate proposed by the bidder (rate in milli-percent). -/
def instalmentInterest (price : Escudos) (n k : Nat) (rate : Rate) : Escudos :=
  outstandingBefore price n k * rate / 100000

/-- Source: RCM 71/1993 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Instalment `k` (with its interest) falls due
6·k months after the contract of art. 25. -/
def instalmentDueMonthsAfterContract (k : Nat) : Nat := 6 * k

/-- Source: RCM 71/1993 [decreto] art. 6 n.º 4 (vigor 1900-01-01). The term is in the debtor's favour: paying an
instalment on or before its due date is always allowed. -/
def paymentTimely (paidMonth dueMonth : Nat) : Bool := paidMonth ≤ dueMonth

/-- Source: RCM 71/1993 [decreto] art. 6 n.º 5 (vigor 1900-01-01). Month at which instalment `k` falls due when
instalment `j` was missed: all later instalments become immediately due at `j`'s date. -/
def dueAfterDefault (missed : Option Nat) (k : Nat) : Nat :=
  match missed with
  | some j => if j < k then instalmentDueMonthsAfterContract j else instalmentDueMonthsAfterContract k
  | none => instalmentDueMonthsAfterContract k

theorem default_never_postpones (m : Option Nat) (k : Nat) :
    dueAfterDefault m k ≤ instalmentDueMonthsAfterContract k := by
  unfold dueAfterDefault instalmentDueMonthsAfterContract
  cases m with
  | none => simp
  | some j => by_cases h : j < k <;> simp [h] <;> omega

/-- The principal paid in instalments never exceeds the remaining 50 %, and falls short by less than `n` escudos. -/
theorem instalments_cover (price : Escudos) (n : Nat) (hn : 1 ≤ n) :
    instalmentPrincipal price n * n ≤ price - price / 2 ∧
    price - price / 2 - instalmentPrincipal price n * n < n := by
  unfold instalmentPrincipal
  simp only [Escudos] at *
  have hn' : (0 : Int) < n := by omega
  constructor
  · exact Int.ediv_mul_le _ (by omega)
  · have := Int.emod_add_ediv (price - price / 2) n
    have := Int.emod_lt_of_pos (price - price / 2) hn'
    have := Int.emod_nonneg (price - price / 2) (by omega : (n : Int) ≠ 0)
    rw [Int.mul_comm]; omega

/-! ## Art. 7 — documents and deposit -/

/-- Source: RCM 71/1993 [decreto] art. 7 n.ºs 1-2 (vigor 1993-12-27). Documents (free) and the confidential
documentation may be obtained after publication and until 5 working days before the filing deadline `fd`. -/
def documentsWindow (pub fd t : WDay) : Bool := pub < t && t + 5 ≤ fd

/-- Source: RCM 71/1993 [decreto] art. 7 n.º 2 (vigor 1993-12-27). Non-remunerated deposit for the confidential
documentation: 5 000 000$00. -/
def confidentialDeposit : Escudos := 5000000

/-- Why a depositor's tender ended (art. 7 n.º 3). -/
inductive DepositorFate | noProposal | excluded16_3 | excluded17_2 | otherwise
  deriving DecidableEq, Repr

/-- Source: RCM 71/1993 [decreto] art. 7 n.ºs 2-3 (vigor 1993-12-27). Amount refunded within 5 working days after the
end of the public act; forfeited to the Direcção-Geral do Tesouro by non-bidders and bidders excluded under art. 16
n.º 3 or art. 17 n.º 2. -/
def depositRefund : DepositorFate → Escudos
  | .otherwise => confidentialDeposit
  | _ => 0

/-- Source: RCM 71/1993 [decreto] art. 7 n.º 2 (vigor 1993-12-27). Refund term: 5 working days after the public act. -/
def depositRefundTimely (endOfAct refundDay : WDay) : Bool := withinWD endOfAct 5 refundDay

/-- Source: RCM 71/1993 [decreto] art. 7 n.º 5 (vigor 1993-12-27). Visits: any working day, 10-13 h and 15-18 h
(`minute` = minutes since midnight). -/
def visitAllowed (workingDay : Bool) (minute : Nat) : Bool :=
  workingDay && ((600 ≤ minute && minute ≤ 780) || (900 ≤ minute && minute ≤ 1080))

/-! ## Art. 9 — documents -/

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

inductive Doc
  | questionnaire | incomeAndAssets | registry | accounts | members10 | taxSSClearance | holdings10
  | sharesPerMember | groupMandate | acceptance | participationDeclaration | provisionalCaucao
  deriving DecidableEq, Repr

/-- Source: RCM 71/1993 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Documents required from an entity (individual
bidder or group member, "ainda que integrando um agrupamento"); the group-level items e), f) are added for groups. -/
def requiredDocs (p : Person) (inGroup : Bool) : List Doc :=
  [.questionnaire, .holdings10, .acceptance, .provisionalCaucao] ++
  (match p with
   | .singular => [.incomeAndAssets]
   | .colectiva => [.registry, .accounts, .members10, .taxSSClearance, .participationDeclaration]) ++
  (if inGroup then [.sharesPerMember, .groupMandate] else [])

/-- Source: RCM 71/1993 [decreto] art. 9 n.º 1 c) iii) e d) (vigor 1900-01-01). Shareholders / holdings to disclose:
participations of 10 % or more. -/
def mustDisclose (pct : Nat) : Bool := pct ≥ 10

/-- Source: RCM 71/1993 [decreto] art. 9 n.º 1 c) ii) (vigor 1900-01-01). Exercises of accounts to file: the last three,
or all closed since constitution if fewer. -/
def accountsExercises (closedSinceConstitution : Nat) : Nat := min 3 closedSinceConstitution

/-- Source: RCM 71/1993 [decreto] art. 9 n.ºs 2-3 (vigor 1900-01-01). An individual bidder may act through a mandatary
only if it filed the optional notarised mandate. -/
def mandataryMayAct (isGroup filedMandate : Bool) : Bool := !isGroup && filedMandate

/-! ## Art. 10 — provisional caução -/

/-- Source: RCM 71/1993 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Provisional caução: 150 000 000$00. -/
def provisionalCaucao : Escudos := 150000000

/-- The provisional caução is half the base value of the lot. -/
theorem caucao_half_base : provisionalCaucao * 2 = basePricePerShare * (lotShares : Int) := by decide

/-- Source: RCM 71/1993 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The winner (or its art. 25 n.º 3 successor) forfeits
the provisional caução if, paying in instalments, it does not post the definitive caução, or, paying a pronto, it does
not pay in the term of art. 22. -/
def forfeitsProvisional (m : Modality) (definitivePosted paidInTime : Bool) : Bool :=
  match m with
  | .aPronto => !paidInTime
  | .instalments _ _ => !definitivePosted

/-- Source: RCM 71/1993 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Release for the winner: on posting the definitive
caução, or on full payment a pronto. -/
def releasedForWinner (m : Modality) (definitivePosted paidInFull : Bool) : Bool :=
  match m with
  | .aPronto => paidInFull
  | .instalments _ _ => definitivePosted

/-- Source: RCM 71/1993 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Losing bidders' cauções are released within the
5 working days after the art. 21 n.º 2 notification `n`. -/
def loserReleaseTimely (n releaseDay : WDay) : Bool := withinWD n 5 releaseDay

/-! ## Arts. 12-14 — filing, clarifications, opening -/

/-- Source: RCM 71/1993 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Filing term: 45 days after publication of the notice
in the DR, 3.ª série. -/
def filingDays : Nat := 45

/-- Source: RCM 71/1993 [decreto] art. 12 n.º 1 (vigor 1900-01-01) and art. 13 n.º 2. A proposal is on time if received
by 13:00 of the last day (day 45 after publication, plus any extension). -/
def filedOnTime (pub : Date) (ext : Nat) (day : Date) (minute : Nat) : Bool :=
  let last := pub.addDays (filingDays + ext)
  decide (day < last) || (day == last && minute ≤ 13 * 60)

/-- Source: RCM 71/1993 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Requests in the first third (days 1-15), answers
in the second third (days 16-30) of the filing term. -/
def requestInTime (dayOfTerm : Nat) : Bool := 1 ≤ dayOfTerm && dayOfTerm ≤ filingDays / 3

def answerInTime (dayOfTerm : Nat) : Bool := filingDays / 3 < dayOfTerm && dayOfTerm ≤ 2 * (filingDays / 3)

/-- Source: RCM 71/1993 [decreto] art. 13 n.º 2 (vigor 1900-01-01). An extension of at most 15 days, only if the jury
did not answer in time, the interested party requests it, and the jury finds the doubt pertinent. -/
def extensionAllowed (answered requested pertinent : Bool) (ext : Nat) : Bool :=
  ext == 0 || (!answered && requested && pertinent && ext ≤ 15)

theorem filing_never_beyond_60 (a r p : Bool) (ext : Nat) (h : extensionAllowed a r p ext = true) :
    filingDays + ext ≤ 60 := by
  unfold extensionAllowed at h; unfold filingDays
  cases a <;> cases r <;> cases p <;> simp at h <;> omega

/-- Source: RCM 71/1993 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The public opening is at 14:00 of the last day of
the filing term (minutes since midnight). -/
def openingMinute : Nat := 14 * 60

/-- The opening follows the close of filing on the same day (14 h after 13 h). -/
theorem opening_after_filing_closes (pub : Date) (ext : Nat) :
    filedOnTime pub ext (pub.addDays (filingDays + ext)) openingMinute = false := by
  unfold filedOnTime openingMinute
  have h : ¬ (pub.addDays (filingDays + ext) < pub.addDays (filingDays + ext)) := Nat.lt_irrefl _
  simp [h]

/-! ## Art. 18 — revision of offers -/

/-- Source: RCM 71/1993 [decreto] art. 18 n.ºs 1-2 (vigor 1993-12-27). Revision is open iff the gap between the 1st and
2nd offers is at most 5 % of the 1st offer; otherwise the highest offer wins. -/
def revisionOpen (first second : Escudos) : Bool := (first - second) * 100 ≤ 5 * first

/-- Source: RCM 71/1993 [decreto] art. 18 n.º 5 (vigor 1993-12-27). Minimum increment over the current maximum:
10 000 000$00. -/
def minIncrement : Escudos := 10000000

/-- How a revision bid relates to the rules of art. 18 n.ºs 5-7. -/
inductive Revision
  | noOffer            -- n.º 7: no new proposal
  | belowOrChanged     -- n.º 6: below the current maximum or altering payment terms: inexistent
  | matches            -- equals the current maximum (does not alter it)
  | raises             -- raises the maximum by at least the minimum increment
  | shortRaise         -- raises the maximum by less than the minimum increment
  deriving DecidableEq, Repr

/-- Source: RCM 71/1993 [decreto] art. 18 n.ºs 5-7 (vigor 1993-12-27). Classifies a revision bid. -/
def classify (curMax : Escudos) (sameTerms : Bool) : Option Escudos → Revision
  | none => .noOffer
  | some r =>
    if !sameTerms || r < curMax then .belowOrChanged
    else if r == curMax then .matches
    else if r ≥ curMax + minIncrement then .raises
    else .shortRaise

/-- Source: RCM 71/1993 [decreto] art. 18 n.ºs 6-7 (vigor 1993-12-27). Literal reading: only the n.º 6 cases and the
absence of an offer keep the previous value; n.º 5 states no consequence, so a short raise stands. -/
def effectiveLiteral (prev : Escudos) (bid : Option Escudos) : Revision → Escudos
  | .noOffer | .belowOrChanged => prev
  | _ => bid.getD prev

/-- Intended reading (as RCM 73/96 art. 29 n.º 5 spells out): a short raise is also inexistent. -/
def effectiveIntended (prev : Escudos) (bid : Option Escudos) : Revision → Escudos
  | .noOffer | .belowOrChanged | .shortRaise => prev
  | _ => bid.getD prev

/-- Source: RCM 71/1993 [decreto] art. 18 n.º 8 (vigor 1993-12-27). Literal reading: "em qualquer dos casos previstos
nos n.os 5, 6 e 7" the bidder may not revise again; the case of n.º 5 is any offer that alters the maximum. -/
def barredLiteral : Revision → Bool
  | .matches => false
  | _ => true

/-- Intended reading of art. 18 n.º 8: only a defective revision (short raise, n.º 6) or no offer (n.º 7) bars. -/
def barredIntended : Revision → Bool
  | .noOffer | .belowOrChanged | .shortRaise => true
  | _ => false

/-- Finding that depends on the reading: n.º 5 does not say what happens to a raise of 1$00 over the
maximum. It may stand as the new offer, which is the reading with the defect, or leave the previous
one valid, with no defect. -/
theorem shortRaise_stands_literally (m prev : Int) :
    classify m true (some (m + 1)) = .shortRaise ∧
    effectiveLiteral prev (some (m + 1)) .shortRaise = m + 1 ∧
    effectiveIntended prev (some (m + 1)) .shortRaise = prev := by
  refine ⟨?_, rfl, rfl⟩
  unfold classify minIncrement
  simp only [Escudos] at *
  have h1 : ¬ (m + 1 < m) := by omega
  have h2 : ¬ (m + 1 = m) := by omega
  have h3 : ¬ (m + 1 ≥ m + 10000000) := by omega
  simp [h1, h2, h3]

/-- Not a finding: by the letter alone, n.º 8 would bar a bidder who validly raised the maximum, but
that contradicts the successive rounds of n.os 1, 3 and 10 a). -/
theorem literal_bars_valid_raiser (m : Int) :
    classify m true (some (m + minIncrement)) = .raises ∧
    barredLiteral .raises = true ∧ barredIntended .raises = false := by
  refine ⟨?_, rfl, rfl⟩
  unfold classify minIncrement
  simp only [Escudos] at *
  have h1 : ¬ (m + 10000000 < m) := by omega
  have h2 : ¬ (m + 10000000 = m) := by omega
  simp [h1, h2]

/-- Source: RCM 71/1993 [decreto] art. 18 n.º 10 a) (vigor 1993-12-27). Revision ends when, in a complete round, no
bidder still involved offers at least the current maximum. -/
def revisionEnds (curMax : Escudos) (round : List (Option Escudos)) : Bool :=
  round.all (fun b => match b with | some r => r < curMax | none => true)

/-! ## Arts. 20-22, 24-25 — report, award, payment, homologation, contract -/

/-- Source: RCM 71/1993 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Jury report within 10 working days of the end of
the public act. -/
def reportTimely (endOfAct reportDay : WDay) : Bool := reportDay ≤ endOfAct + 10

/-- Source: RCM 71/1993 [decreto] art. 21 n.ºs 2-4 (vigor 1900-01-01). Notification of the winner (and of the others)
within 5 days of the joint order; if the AGA cisão is not yet registered, the 5 days run from registration. -/
def notificationDue (orderDay : CDay) (registrationDay : CDay) : CDay :=
  max orderDay registrationDay + 5

/-- Source: RCM 71/1993 [decreto] art. 22 n.º 2 (vigor 1900-01-01). Full price (a pronto) or the 50 % down payment within
the 10 working days after notification `n`. -/
def paymentTimely22 (n payDay : WDay) : Bool := withinWD n 10 payDay

/-- Source: RCM 71/1993 [decreto] art. 22 n.ºs 3-5 (vigor 1900-01-01). With a foreign-investment declaration (proved
within 3 working days of notification), payment is due within 3 working days after the decision (or tacit approval);
otherwise within 10 working days of notification. -/
def paymentDeadline (n : WDay) (foreignDecl : Option WDay) : WDay :=
  match foreignDecl with
  | some decision => decision + 3
  | none => n + 10

/-- Source: RCM 71/1993 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Proof of the foreign-investment declaration
within 3 working days of notification. -/
def foreignProofTimely (n proofDay : WDay) : Bool := withinWD n 3 proofDay

theorem foreign_extension_can_shorten :
    paymentDeadline 0 (some 1) < paymentDeadline 0 none := by decide

/-- Source: RCM 71/1993 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Homologation is due within 20 days once the full
price or down payment is paid and, when required (instalments, art. 23), the definitive caução is posted. -/
def homologationDue (m : Modality) (paidDay : CDay) (definitiveDay : Option CDay) : Option CDay :=
  match m with
  | .aPronto => some (paidDay + 20)
  | .instalments _ _ => definitiveDay.map (fun d => max paidDay d + 20)

/-- Source: RCM 71/1993 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Contract within 5 working days of the notification
of homologation `nh`. -/
def contractDue (nh : WDay) : WDay := nh + 5

/-- Source: RCM 71/1993 [decreto] art. 25 n.º 3 (vigor 1900-01-01). If the contract fails by the awardee's fault it
loses the price paid and/or the definitive caução. -/
def awardeeLoss (imputable : Bool) (paid definitive : Escudos) : Escudos :=
  if imputable then paid + definitive else 0

/-- Source: RCM 71/1993 [decreto] art. 25 n.º 3 a)-c) (vigor 1900-01-01). The sale then goes to the next bidder in the
final ranking (descending price; ties ordered by the art. 17 n.º 4 or art. 18 n.º 10 b) draw). -/
def fallbackBuyer (imputable : Bool) (ranking : List (Nat × Escudos)) : Option Nat :=
  if imputable then (ranking.drop 1).head?.map (·.1) else none

/-- Finding that depends on the reading (art. 10 n.ºs 2-4 with arts. 22, 24, 25): if «preteridos»
are all the losing bidders, the provisional caução of the future art. 25 n.º 3 successor is released
before the contract failure that would make it the successor can occur. If the word leaves out
whoever can still succeed, there is no defect. -/
theorem successor_caucao_released_first (n release pay homol nh failDay : WDay)
    (hrel : loserReleaseTimely n release = true) (hpay : paymentTimely22 n pay = true)
    (hh : pay ≤ homol) (hn : homol ≤ nh) (hfail : contractDue nh < failDay) :
    release < failDay := by
  unfold loserReleaseTimely paymentTimely22 withinWD at *
  unfold contractDue at hfail
  simp only [WDay, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

end Law.Acts.RCM_71_1993.P007
