import Law.Common

/-!
# DLR 24/2011/A, batch 007: Azores port classes, abandoned vessels, merger into Portos dos Açores, S. A., and its statutes

## Articles formalized
* [decreto] art. 5 (port classes): the physical thresholds of classes A (-7,00 ZH, quay ≥ 400 m) and B (-4,00 ZH,
  quay ≥ 160 m), the functional classes C, D, E, the n.º 2 exception for the porto da Casa (Corvo), and the n.º 3
  exceptional access of non-fishing vessels to class D ports.
* [decreto] art. 10 (abandoned vessels): abandonment after more than 90 days inoperative without a parking request,
  the prohibition, who is responsible, removal 90 days after notification, costs charged to owner/armador.
* [decreto] art. 14 (merger): the one-month effect date (n.º 4), retroactive accounting/tax effects to 2011-01-01
  (n.º 6), the one-month creditor-opposition period (n.º 7) and the deposit obligation (n.º 8).
* [decreto] art. 17 n.º 3: communication signed by two board members within 90 days of entry into force.
* [decreto] art. 19: appointment of the Region's representative by the 10th business day after entry into force.
* [anexo] art. 9 (general meeting): meeting deadlines (31 March, 30 November), 3-year term of the mesa, 30-day
  registered-letter convocation with agenda, 51 % quorum for elections, sole-shareholder written-resolution shortcut.
* [anexo] art. 11 (board): three members, 3-year renewable term with holdover, the annual cap of 12 attendance fees.
* [anexo] art. 15 (board functioning): quorum (majority of members), majority of votes cast with casting vote.
* [anexo] art. 18: documents to the Government at least 30 days before the general meeting.
* [anexo] art. 20: at least 10 % of positive results to the legal reserve until it reaches the legal amount.

## Modelling choices and readings
* Art. 5: "cota mínima de - 7,00 ZH" is read as a charted depth of at least 7,00 m below hydrographic zero; depths
  are in centimetres, quay lengths in metres (`Nat`). Port functions are `Bool` inputs (the statute's own terms).
* Art. 10: day counts are `Nat`. "por um período superior a 90 dias" is strict (> 90); "Decorridos 90 dias após
  notificação" is ≥ 90 days elapsed. Day indices are measured from the start of inoperability.
* Art. 14 n.ºs 4 and 7, anexo 9 n.º 1: "um mês" is computed as the same day of the next month, clamped to the
  month's length (`addOneMonth`). The entry-into-force date is a parameter (not stated in the batch text).
* Art. 19: business days are left to an input (`businessDayOrdinal`: which business day after entry into force).
* Anexo 9 n.º 4: "pelo menos, 51 % do capital social", compared exactly as `100 * present ≥ 51 * capital`.
* Anexo 15: votes cast = for + against; a tie is broken by the chair (or substitute) present.
* Anexo 20 a): reading "um mínimo de 10 % … até atingir o montante legalmente exigido" as: the required transfer is
  the lesser of 10 % of the result and the shortfall of the reserve. The legal amount is a parameter.

## Findings
None.

## Notes (not findings)
* Art. 5: the class A physical thresholds imply class B's (`classA_physical_implies_classB`); the porto da Casa is in
  class B whatever its depth or quay (`casa_always_B`), as n.º 2 expressly allows.
* Art. 10: a vessel cannot lawfully be removed before day 181 of inoperability (`earliest_removal`).
* Art. 14: the n.º 4 effect date and the n.º 7 opposition deadline coincide (`effect_eq_opposition_deadline`); n.º 8
  lets registration proceed against a timely opposition, against a deposit.
* Anexo 11 n.º 4 with anexo 15 n.º 1: the 12 ordinary monthly meetings already exhaust the fee cap, so any
  extraordinary meeting is unpaid (`extraordinary_meeting_unpaid`).
* Anexo 15: with three members a quorate meeting never deadlocks once a vote is cast (`board_always_decides`).
* Anexo 9 n.º 3 (30-day notice) and anexo 18 (documents 30 days before) align: both must be done by the same day.
  Anexo 9 n.º 5 and art. 18 n.º 6 of the decree repeat the sole-shareholder rule; art. 19 relies on it.
* Left out: art. 5 n.º 4 and art. 17 n.ºs 1–2 (organisational), art. 14 n.ºs 1–3, 5 (no decidable condition beyond
  what is encoded), anexo 11 n.º 3 (allocation of ports to directorates, organisational).
-/

namespace Law.Acts.DLR_24_2011_A.P007

open Law

/-! ## [decreto] art. 5 — port classes -/

/-- Facts about a port relevant to art. 5. Depth in cm below hydrographic zero, quay length in m. -/
structure Port where
  isCasaCorvo : Bool
  entreposto : Bool        -- funções de entreposto comercial
  commercial : Bool        -- funções comerciais, suportando a actividade económica da ilha
  mixed : Bool             -- pequeno comércio, transporte de passageiros e apoio às pescas
  fishingOnly : Bool       -- exclusivamente destinado ao apoio às pescas
  depthCm : Nat
  quayM : Nat

/-- Source: DLR 24/2011/A [decreto] art. 5 n.º 1 a) (vigor 1900-01-01). Class A: entrepôt, depth ≥ 7,00 m, quay ≥ 400 m. -/
def qualifiesA (p : Port) : Bool := p.entreposto && 700 ≤ p.depthCm && 400 ≤ p.quayM

/-- Source: DLR 24/2011/A [decreto] art. 5 n.º 1 b) (vigor 1900-01-01). Class B physical thresholds: depth ≥ 4,00 m, quay ≥ 160 m. -/
def classBPhysical (p : Port) : Bool := 400 ≤ p.depthCm && 160 ≤ p.quayM

/-- Source: DLR 24/2011/A [decreto] art. 5 n.º 2 (vigor 1900-01-01). Class B: commercial with the b) thresholds, or the porto da Casa (Corvo) by exception. -/
def qualifiesB (p : Port) : Bool := (p.commercial && classBPhysical p) || p.isCasaCorvo

/-- Source: DLR 24/2011/A [decreto] art. 5 n.º 1 c) (vigor 1900-01-01). Classes C–E are functional: C mixed, D fishing only, E none of the specific functions. -/
def qualifiesCDE (p : Port) : Option Char :=
  if p.mixed then some 'C'
  else if p.fishingOnly then some 'D'
  else if !(p.entreposto || p.commercial) then some 'E'
  else none

/-- Source: DLR 24/2011/A [decreto] art. 5 n.º 3 (vigor 1900-01-01). Non-fishing vessels may use a class D port only exceptionally and with due grounds (on the terms of the portaria). -/
def nonFishingAccessD (isFishingCommercial exceptional dulyGrounded withinPortaria : Bool) : Bool :=
  isFishingCommercial || (exceptional && dulyGrounded && withinPortaria)

theorem classA_physical_implies_classB (p : Port) (h : qualifiesA p = true) : classBPhysical p = true := by
  simp [qualifiesA, classBPhysical] at *
  omega

theorem casa_always_B (p : Port) (h : p.isCasaCorvo = true) : qualifiesB p = true := by
  simp [qualifiesB, h]

/-! ## [decreto] art. 10 — abandoned vessels -/

/-- Source: DLR 24/2011/A [decreto] art. 10 n.º 2 (vigor 1900-01-01). Abandoned: inoperative in port for more than 90 days with no parking-authorisation request. -/
def isAbandoned (daysInoperative : Nat) (parkingRequested : Bool) : Bool :=
  90 < daysInoperative && !parkingRequested

/-- Source: DLR 24/2011/A [decreto] art. 10 n.º 1 (vigor 1900-01-01). Two prohibitions: (abandonment itself, keeping an abandoned vessel in port after the port authority's removal notice to owner/armador). -/
def violations (abandoned notifiedToRemove stillPresent : Bool) : Bool × Bool :=
  (abandoned, abandoned && notifiedToRemove && stillPresent)

/-- Parties responsible for the abandonment. -/
inductive Party | owner | armador | mestre | other deriving DecidableEq

/-- Source: DLR 24/2011/A [decreto] art. 10 n.º 3 (vigor 1900-01-01). Owner, armador and master are responsible. -/
def responsible : Party → Bool
  | .owner | .armador | .mestre => true
  | .other => false

/-- Source: DLR 24/2011/A [decreto] art. 10 n.º 5 (vigor 1900-01-01). Removal costs are charged to owner or armador (not the master). -/
def bearsCosts : Party → Bool
  | .owner | .armador => true
  | _ => false

/-- Source: DLR 24/2011/A [decreto] art. 10 n.º 4 (vigor 1900-01-01). Removal/dismantling allowed once the vessel was abandoned when notified and 90 days have elapsed since notification. Day indices from start of inoperability. -/
def mayRemove (notifDay today : Nat) (parkingRequested : Bool) : Bool :=
  isAbandoned notifDay parkingRequested && notifDay + 90 ≤ today

theorem earliest_removal (n t : Nat) (r : Bool) (h : mayRemove n t r = true) : 181 ≤ t := by
  simp [mayRemove, isAbandoned] at h
  omega

theorem master_not_charged : responsible .mestre = true ∧ bearsCosts .mestre = false := by decide

/-! ## [decreto] art. 14 — merger -/

/-- Same day of the following month, clamped to that month's length. -/
def addOneMonth (t : Date) : Date :=
  let (y, m) := if t.m = 12 then (t.y + 1, 1) else (t.y, t.m + 1)
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DLR 24/2011/A [decreto] art. 14 n.º 4 (vigor 1900-01-01). The CSC art. 112 a) effect is produced one month after entry into force. -/
def mergerEffectDate (entry : Date) : Date := addOneMonth entry

/-- Source: DLR 24/2011/A [decreto] art. 14 n.º 6 (vigor 1900-01-01). Accounting and tax effects of the extinction are reported to 1 January 2011. -/
def accountingEffectDate : Date := ⟨2011, 1, 1⟩

/-- Source: DLR 24/2011/A [decreto] art. 14 n.º 7 (vigor 1900-01-01). Creditors may oppose within one month of entry into force. -/
def oppositionTimely (entry filed : Date) : Bool := decide (filed ≤ addOneMonth entry)

/-- Source: DLR 24/2011/A [decreto] art. 14 n.º 8 (vigor 1900-01-01). A timely opposition does not block definitive registration but obliges Portos dos Açores to deposit the amount claimed. Returns (registration blocked, deposit owed in cents). -/
def oppositionEffect (entry filed : Date) (claimed : Cents) : Bool × Cents :=
  (false, if oppositionTimely entry filed then claimed else 0)

theorem effect_eq_opposition_deadline (entry : Date) :
    mergerEffectDate entry = addOneMonth entry := rfl

theorem registration_never_blocked (e f : Date) (c : Cents) : (oppositionEffect e f c).1 = false := rfl

/-! ## [decreto] art. 17 n.º 3 and art. 19 -/

/-- Source: DLR 24/2011/A [decreto] art. 17 n.º 3 (vigor 1900-01-01). Communication to the services is valid if signed by two board members within the 90 days after entry into force. -/
def communicationValid (boardSigners daysAfterEntry : Nat) : Bool :=
  2 ≤ boardSigners && daysAfterEntry ≤ 90

/-- Source: DLR 24/2011/A [decreto] art. 19 (vigor 1900-01-01). The representative is appointed (and records the election) by the 10th business day after entry into force. -/
def appointmentTimely (businessDayOrdinal : Nat) : Bool := businessDayOrdinal ≤ 10

/-! ## [anexo] art. 9 — general meeting -/

/-- Source: DLR 24/2011/A [anexo] art. 9 n.º 1 (vigor 1900-01-01). Accounts meeting by 31 March; plan/budget meeting by 30 November of each year. -/
def meetingsTimely (year : Nat) (accounts plan : Date) : Bool :=
  decide (accounts ≤ ⟨year, 3, 31⟩) && decide (plan ≤ ⟨year, 11, 30⟩) && accounts.y == year && plan.y == year

/-- Source: DLR 24/2011/A [anexo] art. 9 n.º 2 (vigor 1900-01-01). The mesa (president and secretary) serves three years. -/
def mesaTermYears : Nat := 3

/-- Source: DLR 24/2011/A [anexo] art. 9 n.º 3 (vigor 1900-01-01). Convocation at least 30 days ahead, by registered letter, with the agenda stated. -/
def convocationValid (noticeDay meetingDay : Nat) (registeredLetter agendaStated : Bool) : Bool :=
  noticeDay + 30 ≤ meetingDay && registeredLetter && agendaStated

/-- Source: DLR 24/2011/A [anexo] art. 9 n.º 4 (vigor 1900-01-01). Election meetings need shares of at least 51 % of capital present or represented. -/
def electionQuorum (presentCapital totalCapital : Nat) : Bool := 51 * totalCapital ≤ 100 * presentCapital

/-- Source: DLR 24/2011/A [anexo] art. 9 n.º 5 (vigor 1900-01-01). While the Region holds all shares, a written entry by its representative in the minute book suffices; otherwise a duly convened quorate meeting. -/
def resolutionValid (regionHoldsAll entryByRepresentative convened quorate : Bool) : Bool :=
  (regionHoldsAll && entryByRepresentative) || (convened && quorate)

/-! ## [anexo] art. 11 and 15 — board -/

/-- Source: DLR 24/2011/A [anexo] art. 11 n.º 1 (vigor 1900-01-01). The board has three members. -/
def boardSize : Nat := 3

/-- Source: DLR 24/2011/A [anexo] art. 11 n.º 2 (vigor 1900-01-01). Three-year renewable term; members stay in office until replaced. -/
def inOffice (yearsSinceElection : Nat) (replacementDesignated : Bool) : Bool :=
  yearsSinceElection < 3 || !replacementDesignated

/-- Source: DLR 24/2011/A [anexo] art. 11 n.º 4 (vigor 1900-01-01). Attendance fees are paid up to an annual limit of 12 meetings. -/
def paidAttendanceFees (meetingsAttended : Nat) : Nat := min meetingsAttended 12

/-- Source: DLR 24/2011/A [anexo] art. 15 n.º 1 (vigor 1900-01-01). Ordinary meetings: once a month. -/
def ordinaryMeetingsPerYear : Nat := 12

/-- Source: DLR 24/2011/A [anexo] art. 15 n.º 2 (vigor 1900-01-01). Quorum: a majority of the members present. -/
def boardQuorum (present : Nat) : Bool := boardSize < 2 * present

/-- Source: DLR 24/2011/A [anexo] art. 15 n.º 3 (vigor 1900-01-01). Majority of votes cast; on a tie the chair (or substitute) decides. `none` = no valid deliberation (no quorum or no vote cast). -/
def boardDecision (present votesFor votesAgainst : Nat) (chairVotesFor : Bool) : Option Bool :=
  if !boardQuorum present || votesFor + votesAgainst = 0 then none
  else if votesFor > votesAgainst then some true
  else if votesAgainst > votesFor then some false
  else some chairVotesFor

theorem board_always_decides (p f a : Nat) (c : Bool) (hq : boardQuorum p = true) (hv : 0 < f + a) :
    (boardDecision p f a c).isSome := by
  unfold boardDecision
  simp only [hq, Bool.not_true, Bool.false_or]
  split <;> (try split) <;> (try split) <;> simp_all <;> omega

theorem extraordinary_meeting_unpaid (extra : Nat) :
    paidAttendanceFees (ordinaryMeetingsPerYear + extra) = paidAttendanceFees ordinaryMeetingsPerYear := by
  simp [paidAttendanceFees, ordinaryMeetingsPerYear]

/-! ## [anexo] art. 18 and 20 -/

/-- Source: DLR 24/2011/A [anexo] art. 18 (vigor 1900-01-01). Accounts, plans/budget and other information sent to the Government at least 30 days before the general meeting. -/
def infoTimely (sentDay meetingDay : Nat) : Bool := sentDay + 30 ≤ meetingDay

/-- Source: DLR 24/2011/A [anexo] art. 20 a) (vigor 1900-01-01). Minimum transfer to the legal reserve: 10 % of positive results, capped by the reserve's shortfall (cents, exact: compared ×10). -/
def reserveTransferValid (result reserve legalAmount transfer : Cents) : Bool :=
  if result ≤ 0 then true
  else decide (result ≤ 10 * transfer) || decide (legalAmount - reserve ≤ transfer)

theorem notice_and_info_same_deadline (n m : Nat) :
    convocationValid n m true true = infoTimely n m := by
  simp [convocationValid, infoTimely]

theorem full_reserve_no_transfer (r res legal : Cents) (h : legal ≤ res) :
    reserveTransferValid r res legal 0 = true := by
  unfold reserveTransferValid
  split
  · rfl
  · unfold Cents at *
    simp only [decide_eq_true_eq, Bool.or_eq_true]
    right; omega

end Law.Acts.DLR_24_2011_A.P007
