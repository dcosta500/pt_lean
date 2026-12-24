import Law.Common
import Law.Prazos.Counting

/-!
# DL 394-A/1998 (Metro do Porto concession; shareholders' agreement; company statutes), batch 007

## Articles formalized
* [decreto] art. 9: entry into force 15 days after publication (DR of 1998-12-15), i.e. 1998-12-30.
* [anexo] Base IV: 50-year term from that entry into force, at most two successive 10-year prorogations, the
  request ≥ 18 months and the communication ≥ 1 year before the current term.
* [anexo] Base XI: the 45-day deadline for the act individualising the property (with urgent DUP), counted from the
  concessionaire's submission; the State's option to bear the costs (n.º 2) as a `Bool`.
* [anexo] Base XI-A: 30-day prior notification of catenary servitudes; the 30-day reply deadline of the finance and
  registry offices; publication by IMT as the fallback notice; the three cases giving right to indemnity (n.º 4);
  the ban on harmful works without the concessionaire's authorisation (n.º 3).
* [anexo] Base XIII: conversion of shareholder contributions into capital when they reach 10× the contributor's
  capital (n.º 1); authorisation of multiannual-budget revisions once the cumulative increase exceeds 5 % (n.º 6).
* [anexo] Base XVI: annual accounts by 31 March of the following year (n.º 4); quality and safety systems delivered
  ≥ 3 months before new sections enter operation (n.ºs 5-6).
* [anexo] Base XXIV: fines from 200 000 € to 20 000 000 € (n.º 1), 20-day written defence (n.º 3), 15 working days
  to challenge (n.º 4), no suspensive effect (n.º 5), CPI update of the limits each 1 January (n.º 6).
* [anexo] Base XXVII: buy-back (resgate) windows and notices (n.ºs 1-2) and the indemnity ceiling (n.ºs 5-6).
* [anexo2] arts. 1, 2, 3, 5, 9, 11: the 1998 capital increase and share transfers, the resulting 60/5/25/10 split,
  the 80 % approval of the economic study and the voluntary contribution cap (4×), the State's veto list with its
  5 % thresholds, the 8-working-day information request, and the 90-day adhesion deadline.
* [anexo3] arts. 9, 12, 16, 17, 22, 24, 26: 60/40 shareholding and the authorisation of transfers, mandates, the
  30-day convocation notice, the 5 % right to have the general meeting convened, board quorum and casting vote,
  composition of the conselho fiscal, and the 10 % allocation to the legal reserve.

## Modelling choices and readings
* Dates are `Law.Date`; day periods are compared through `Date.toDays`; months and years use the Civil Code month
  arithmetic `Law.Prazos.addMonths` (corresponding day, or last day of the month). Periods in months
  "before" a date are counted back from it (`Law.Prazos.mesesAntes`). Working days use
  `Law.Prazos.addC` over a caller-supplied calendar `Cal` (weekends and holidays excluded); a
  notice in working days ([anexo2] 9 n.º 2) counts back from the act, and the day of the notice
  counts. Plain "dias" are read as calendar days.
* Base XXIV n.º 4 sends the challenge to «o tribunal ou instância competente»: `challengeDeadline`
  is the end of the 15 working days. If the instance is a court of the State, an end in the judicial
  holidays also passes them (Código Civil, arts. 279 e) and 296).
* Money in cents (`Cents`); percentages as `Rate` (milli-percent) or as exact cross-multiplication.
* Judgments ("segundo a sua gravidade", "fundado receio", "urgência", "anormalmente depreciados") are `Bool` inputs.
* Base XXVII n.º 2 is read as replacing n.º 1 once the concession is prorogued (`resgateAllowed`); the cumulative
  reading is `resgateAllowedCumulative`; `resgate_readings_differ` gives the case where they differ.
* Base XXVII n.º 5 is a ceiling only ("não superior"); the ceiling can be negative when grants exceed asset values
  (`indemnityCeiling` is an `Int`); the statute does not say what then happens.
* anexo2 art. 1 does not give the holdings before the increase; `art1_art2_consistent_iff` proves the post-transfer
  split of art. 2 holds exactly when they were AMP 160 000, CP 30 000, ML 10 000 shares (of 200 000).

## Findings
None.

## Notes (not findings)
* [anexo3] art. 12 in the DB still reads «fiscal único» with a four-year mandate, while art. 24 (vigor 2008-10-02)
  has a «conselho fiscal» elected «por um período de três anos» (`art12_db_vs_art24`). This is a DB artefact:
  DL 192/2008 [decreto] art. 2 (read in this session) rewrote art. 12 as «o conselho fiscal» with «a duração de três
  anos», which agrees with art. 24 (`art12_dl192_agrees_art24`). Not reported as a finding.
* anexo2 art. 5: a) uses «igual ou superior a 5 %» of the situação líquida, c) «superior a 5 %» of the capitais
  próprios; at exactly 5 % the first needs the State's agreement and the second does not (`art5_threshold_gap`).
* anexo2 art. 3 n.º 2: with the art. 2 split, every coalition reaching 80 % contains both AMP and STCP
  (`art3_80pct_needs_AMP_and_STCP`); the clause binds «AMP, CP e ML» (65 %), so it relies on their successors.
* anexo3 art. 9: the transfers exempt from authorisation (n.º 3) all stay within the State block or the AMP block,
  so they never change the 60/40 split of n.º 1 (`exempt_transfer_keeps_blocks`).
* Base XIII n.º 6: the 5 % threshold is cumulative, so splitting a revision does not avoid authorisation
  (`revisions_split_no_escape`).
* Base XX (initial operating period until the end of March 2009) is triaged as superseded.

## Left out
Competences and duties without a decidable condition: Base XI n.ºs 1, 4, 5; Base XIII n.ºs 2-5, 7; Base XVI n.ºs 1-3,
7-10; Base XXIV n.ºs 2, 7; Base XXVII n.ºs 3-4, 7; anexo2 art. 1 n.º 2, art. 3 n.ºs 1 a)-d) contents, 3 c), 7, 9;
anexo3 art. 12 n.ºs 3-4, art. 16 n.º 1, art. 26 b)-c) (allocation decided by the general meeting).
-/

namespace Law.Acts.DL_394_A_1998.P007

open Law Law.Prazos

/-- Day number of a date. -/
abbrev dn (t : Date) : Nat := t.toDays

/-- Calendar-day deadline `k` days after `t`. -/
def addD (t : Date) (k : Nat) : Date := Date.addDays t k

/-- Years in Civil Code month arithmetic. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## [decreto] art. 9 — entry into force -/

/-- Publication of DL 394-A/98 (DR n.º 288/1998, 1.º suplemento, série I-A, 1998-12-15). -/
def publication : Date := ⟨1998, 12, 15⟩

/-- Source: DL 394-A/1998 [decreto] art. 9 (vigor 1900-01-01). «entra em vigor 15 dias após a sua publicação». -/
def entryIntoForce : Date := addD publication 15

theorem entryIntoForce_eq : entryIntoForce = ⟨1998, 12, 30⟩ := by decide +kernel

/-! ## [anexo] Base IV — term of the concession -/

/-- Source: DL 394-A/1998 [anexo] Base IV n.º 1 (vigor 1900-01-01). Initial term: 50 years from the entry into force. -/
def initialYears : Nat := 50

/-- Source: DL 394-A/1998 [anexo] Base IV n.º 2 (vigor 1900-01-01). At most two successive prorogations of
at most 10 years each. -/
def maxProrogations : Nat := 2
def prorogationYears : Nat := 10

/-- Term of the concession after `k` prorogations of 10 years (`k ≤ 2`). -/
def concessionEnd (k : Nat) : Date := addYears entryIntoForce (initialYears + prorogationYears * min k maxProrogations)

/-- Source: DL 394-A/1998 [anexo] Base IV n.ºs 2-3 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. A further prorogation (the `k+1`-th, `k` already granted)
is lawful iff `k < 2`, its length is at most 10 years, the request was made at least 18 months and
the decision communicated at least one year before the current term. -/
def prorogationValid (k years : Nat) (request communication : Date) : Bool :=
  decide (k < maxProrogations) && decide (years ≤ prorogationYears) &&
  decide (dn request ≤ dn (mesesAntes (concessionEnd k) 18)) &&
  decide (dn communication ≤ dn (mesesAntes (concessionEnd k) 12))

theorem concessionEnd_initial : concessionEnd 0 = ⟨2048, 12, 30⟩ := by decide
theorem concessionEnd_max (k : Nat) : concessionEnd k = concessionEnd (min k 2) := by
  unfold concessionEnd maxProrogations; rw [Nat.min_assoc, Nat.min_self]
theorem concessionEnd_two : concessionEnd 2 = ⟨2068, 12, 30⟩ := by decide

/-- No third prorogation, whatever the dates. -/
theorem no_third_prorogation (y : Nat) (r c : Date) : prorogationValid 2 y r c = false := by
  simp [prorogationValid, maxProrogations]

/-! ## [anexo] Base XI — expropriations -/

/-- Source: DL 394-A/1998 [anexo] Base XI n.º 3 (vigor 2021-07-31). The member of Government must issue the act
individualising the property, with a declaration of public utility of urgent character, within 45 days of the
concessionaire's submission of the required documentation. -/
def dupDeadline (submission : Date) : Date := addD submission 45

def dupActCompliant (submission act : Date) (containsUrgentDUP : Bool) : Bool :=
  containsUrgentDUP && decide (dn act ≤ dn (dupDeadline submission))

/-- Source: DL 394-A/1998 [anexo] Base XI n.º 2 (vigor 2021-07-31). The State «pode» bear the expropriation costs:
a discretionary choice, not a duty. -/
def stateBearsCosts (stateDecides : Bool) : Bool := stateDecides

/-! ## [anexo] Base XI-A — catenary servitudes -/

/-- Source: DL 394-A/1998 [anexo] Base XI-A n.º 5 (vigor 2021-07-31). The written notification must be sent at least
30 days before the servitude is imposed. -/
def notificationTimely (sent imposition : Date) : Bool := decide (dn (addD sent 30) ≤ dn imposition)

/-- Source: DL 394-A/1998 [anexo] Base XI-A n.º 6 (vigor 2021-07-31). Finance and land-registry offices must give
the owners' identification within at most 30 days of the request. -/
def registryReplyDeadline (request : Date) : Date := addD request 30

/-- Source: DL 394-A/1998 [anexo] Base XI-A n.ºs 1, 6-7 (vigor 2021-07-31). Owners are notified personally when
identified; when they cannot be identified after the n.º 6 diligences (including no reply within the deadline),
publication by IMT in the 2.ª série of the DR suffices. -/
inductive NoticeMode | personal | publicationIMT | none
  deriving DecidableEq, Repr

def noticeMode (ownerIdentified diligencesDone : Bool) : NoticeMode :=
  if ownerIdentified then .personal else if diligencesDone then .publicationIMT else .none

/-- Source: DL 394-A/1998 [anexo] Base XI-A n.º 4 (vigor 2021-07-31). Indemnity is due when the servitude makes the
current use unviable, or (unused plot) makes any use unviable, or annuls the plot's value completely. -/
def indemnityDue (inUse currentUseUnviable anyUseUnviable valueAnnulled : Bool) : Bool :=
  (inUse && currentUseUnviable) || (!inUse && anyUseUnviable) || valueAnnulled

/-- Source: DL 394-A/1998 [anexo] Base XI-A n.º 3 (vigor 2021-07-31). Owners may not do works that may damage the
catenary installations without prior authorisation of the concessionaire. -/
def worksAllowed (mayDamage authorised : Bool) : Bool := !mayDamage || authorised

/-! ## [anexo] Base XIII — financing -/

/-- Source: DL 394-A/1998 [anexo] Base XIII n.º 1 (vigor 2021-07-31). Shareholder contributions (supplies, ancillary
capital contributions) may be converted into capital when their value, even accumulated, is ≥ 10× the capital held
by the contributing shareholder. -/
def conversionAllowed (accumulatedContributions capitalHeld : Cents) : Bool :=
  decide (accumulatedContributions ≥ 10 * capitalHeld)

/-- Source: DL 394-A/1998 [anexo] Base XIII n.º 6 (vigor 2021-07-31). A revision of the multiannual budget needs
authorisation of the finance and sector ministers when the cumulative increase in expenditure exceeds 5 % of the
initial global value. `prior` is the cumulative increase before this revision. -/
def revisionNeedsAuthorisation (initial prior increase : Nat) : Bool :=
  decide (100 * (prior + increase) > 5 * initial)

/-- Authorisation flags for a sequence of revisions. -/
def revisionFlags (initial : Nat) : Nat → List Nat → List Bool
  | _, [] => []
  | acc, x :: xs => revisionNeedsAuthorisation initial acc x :: revisionFlags initial (acc + x) xs

/-- Splitting does not help: if the revisions together exceed 5 %, at least one needs authorisation. -/
theorem revisions_split_no_escape (initial : Nat) (xs : List Nat) (acc : Nat)
    (h0 : 100 * acc ≤ 5 * initial) (h : 100 * (acc + xs.sum) > 5 * initial) :
    true ∈ revisionFlags initial acc xs := by
  induction xs generalizing acc with
  | nil => simp at h; omega
  | cons x xs ih =>
    simp only [revisionFlags, List.mem_cons]
    by_cases hx : 100 * (acc + x) > 5 * initial
    · left; simp [revisionNeedsAuthorisation, hx]
    · right; apply ih <;> simp [List.sum_cons] at * <;> omega

/-! ## [anexo] Base XVI — information duties -/

/-- Source: DL 394-A/1998 [anexo] Base XVI n.º 4 (vigor 2008-10-02). Management report, accounts, legal certification
and opinion of the supervisory board of year `y` are due by 31 March of `y + 1`. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

def accountsTimely (y : Nat) (sent : Date) : Bool := decide (dn sent ≤ dn (accountsDeadline y))

/-- Source: DL 394-A/1998 [anexo] Base XVI n.ºs 5-6 (vigor 2008-10-02); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. The quality system and the integrated safety system are
delivered to IMT at least three months before new sections enter operation. -/
def systemsTimely (delivered opening : Date) : Bool :=
  decide (dn delivered ≤ dn (mesesAntes opening 3))

/-- Delivered on 30 November for an opening on 28 February: the last day was 28 November. -/
example : systemsTimely ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## [anexo] Base XXIV — fines -/

/-- Source: DL 394-A/1998 [anexo] Base XXIV n.º 1 (vigor 2008-10-02). Fines from 200 000 € to 20 000 000 € (cents),
graded by gravity. -/
def fineMin : Cents := 20000000
def fineMax : Cents := 2000000000

/-- Source: DL 394-A/1998 [anexo] Base XXIV n.º 6 (vigor 2008-10-02). Limits updated each 1 January by the CPI:
`idxNow / idxBase` is the cumulative CPI ratio (exact, multiplied before dividing). -/
def updatedLimit (base : Cents) (idxBase idxNow : Nat) : Cents := base * idxNow / idxBase

def fineLawful (amount : Cents) (idxBase idxNow : Nat) : Bool :=
  decide (updatedLimit fineMin idxBase idxNow ≤ amount) && decide (amount ≤ updatedLimit fineMax idxBase idxNow)

/-- The frame stays non-empty after any CPI update. -/
theorem updated_frame_nonempty (b n : Nat) (hb : 0 < b) :
    updatedLimit fineMin b n ≤ updatedLimit fineMax b n := by
  unfold updatedLimit fineMin fineMax
  apply Int.ediv_le_ediv (by omega)
  have : (0 : Int) ≤ n := by omega
  have := Int.mul_le_mul_of_nonneg_right (show (20000000 : Int) ≤ 2000000000 by decide) this
  exact this

/-- Source: DL 394-A/1998 [anexo] Base XXIV n.º 3 (vigor 2008-10-02). Written defence within 20 days of the
notification of the draft decision. -/
def defenceDeadline (notified : Date) : Date := addD notified 20

/-- Source: DL 394-A/1998 [anexo] Base XXIV n.ºs 4-5 (vigor 2008-10-02). Challenge within 15 working days of the
notification of the final decision (day number); the challenge does not suspend payment. -/
def challengeDeadline (C : Cal) (notified : Date) : Nat := addC C.biz (dn notified) 15

def paymentSuspended (_challenged : Bool) : Bool := false

/-! ## [anexo] Base XXVII — buy-back (resgate) -/

/-- Source: DL 394-A/1998 [anexo] Base XXVII n.ºs 1-2 (vigor 2008-10-02). Without prorogation: in the last 15 years,
not before one year after the notice. With prorogation (Base IV n.º 2): in the last three years, not before six
months after the notice. Reading: n.º 2 replaces n.º 1 for a prorogued concession. -/
def resgateAllowed (prorogations : Nat) (notice t : Date) : Bool :=
  let e := concessionEnd prorogations
  if prorogations = 0 then
    decide (dn e ≤ dn (addYears t 15)) && decide (dn t < dn e) && decide (dn (addYears notice 1) ≤ dn t)
  else
    decide (dn e ≤ dn (addYears t 3)) && decide (dn t < dn e) && decide (dn (addMonths notice 6) ≤ dn t)

/-- Alternative reading: n.º 1 still applies after prorogation, n.º 2 adds a second window. -/
def resgateAllowedCumulative (prorogations : Nat) (notice t : Date) : Bool :=
  let e := concessionEnd prorogations
  resgateAllowed prorogations notice t ||
    (decide (dn e ≤ dn (addYears t 15)) && decide (dn t < dn e) && decide (dn (addYears notice 1) ≤ dn t))

/-- The readings differ: concession prorogued once (term 2058-12-30), notice 2049-01-01, resgate 2050-06-01 (within
the last 15 years, not within the last three). -/
theorem resgate_readings_differ :
    resgateAllowed 1 ⟨2049, 1, 1⟩ ⟨2050, 6, 1⟩ = false ∧
    resgateAllowedCumulative 1 ⟨2049, 1, 1⟩ ⟨2050, 6, 1⟩ = true := by decide

/-- An asset in the ceiling computation. -/
structure Asset where
  bookValue : Cents
  abnormallyDepreciated : Bool

/-- Source: DL 394-A/1998 [anexo] Base XXVII n.ºs 5-6 (vigor 2008-10-02). Ceiling of the buy-back indemnity: net book
value of fixed assets and other assets financed by the concessionaire and allocated to the concession (last approved
balance sheet), excluding abnormally depreciated or deteriorated ones, less State/EU investment grants and assets
transferred free of charge. -/
def indemnityCeiling (assets : List Asset) (grants freeAssets : Cents) : Cents :=
  ((assets.filter (fun a => !a.abnormallyDepreciated)).map (·.bookValue)).sum - grants - freeAssets

def indemnityLawful (assets : List Asset) (grants freeAssets amount : Cents) : Bool :=
  decide (amount ≤ indemnityCeiling assets grants freeAssets)

/-- The ceiling can be negative (grants above asset value): «não superior» then excludes any positive payment. -/
theorem ceiling_can_be_negative : indemnityCeiling [⟨100, false⟩] 200 0 < 0 := by decide

/-! ## [anexo2] art. 1 — capital increase and transfers (shareholders' agreement) -/

/-- Shares of 1000$00 (one conto each). -/
structure Holdings where
  amp : Nat
  cp : Nat
  ml : Nat
  stcp : Nat
  estado : Nat
  deriving DecidableEq, Repr

def Holdings.total (h : Holdings) : Nat := h.amp + h.cp + h.ml + h.stcp + h.estado

/-- Source: DL 394-A/1998 [anexo2] art. 1 n.º 1 a) (vigor 1900-01-01). Increase from 200 000 to 1 000 000 contos by
800 000 new shares: 300 000 CP, 60 000 State, 440 000 AMP. -/
def subscribe (h : Holdings) : Holdings :=
  { h with cp := h.cp + 300000, estado := h.estado + 60000, amp := h.amp + 440000 }

theorem new_shares_total : 300000 + 60000 + 440000 = 1000000 - 200000 := by decide

/-- Source: DL 394-A/1998 [anexo2] art. 1 n.º 3 (vigor 1900-01-01). After the increase: CP → STCP 250 000, CP → State
30 000, ML → State 10 000 (ML leaves the company). -/
def transfers (h : Holdings) : Holdings :=
  { h with cp := h.cp - 280000, stcp := h.stcp + 250000, estado := h.estado + 40000, ml := h.ml - 10000 }

/-- Source: DL 394-A/1998 [anexo2] art. 1 n.ºs 4-5 (vigor 1900-01-01). Registration of the increase within 30 days of
publication of the bases; transfers within 15 days after registration; AMP pays in cash within three years of the
agreement date. -/
def registrationDeadline : Date := addD publication 30
def transferDeadline (registration : Date) : Date := addD registration 15
def ampPaymentDeadline (agreement : Date) : Date := addYears agreement 3

theorem registrationDeadline_eq : registrationDeadline = ⟨1999, 1, 14⟩ := by decide +kernel

/-! ## [anexo2] art. 2 — resulting split and transfers -/

/-- Source: DL 394-A/1998 [anexo2] art. 2 n.º 1 (vigor 1900-01-01). After the increase: AMP 60 %, CP 5 %, STCP 25 %,
State 10 % (of 1 000 000 shares). -/
def art2Split (h : Holdings) : Prop :=
  h.amp = 600000 ∧ h.cp = 50000 ∧ h.stcp = 250000 ∧ h.estado = 100000 ∧ h.ml = 0

/-- Art. 1 and art. 2 are consistent exactly when the 200 000 original shares were AMP 160 000, CP 30 000, ML 10 000
(no STCP or State before). -/
theorem art1_art2_consistent_iff (a c m : Nat) (hcap : a + c + m = 200000) :
    art2Split (transfers (subscribe ⟨a, c, m, 0, 0⟩)) ↔ (a = 160000 ∧ c = 30000 ∧ m = 10000) := by
  simp only [art2Split, transfers, subscribe]
  constructor
  · intro h; omega
  · rintro ⟨rfl, rfl, rfl⟩; decide

theorem art1_art2_total : (transfers (subscribe ⟨160000, 30000, 10000, 0, 0⟩)).total = 1000000 := by decide

inductive Party | amp | cp | ml | stcp | estado | municipality
  deriving DecidableEq, Repr

/-- Source: DL 394-A/1998 [anexo2] art. 2 n.ºs 2-4 (vigor 1900-01-01). STCP, State and CP transfer freely among
themselves; AMP may distribute shares to the municipalities, effective towards the other shareholders only if the
municipality subscribed the art. 11 declaration or adheres to the agreement. -/
def agreementTransferEffective (src dst : Party) (municipalityAdhered : Bool) : Bool :=
  match src, dst with
  | .stcp, .estado | .stcp, .cp | .estado, .stcp | .estado, .cp | .cp, .stcp | .cp, .estado => true
  | .amp, .municipality => municipalityAdhered
  | _, _ => false

/-! ## [anexo2] art. 3 — economic study and ancillary contributions -/

/-- Source: DL 394-A/1998 [anexo2] art. 3 n.ºs 1-2 (vigor 2001-09-27). Study by 31 March 1999; approval by the general
meeting by 31 May 1999 with votes representing at least 80 % of the share capital. -/
def studyDeadline : Date := ⟨1999, 3, 31⟩
def approvalDeadline : Date := ⟨1999, 5, 31⟩

def studyApproved (votesFor capital : Nat) (approvedOn : Date) : Bool :=
  decide (100 * votesFor ≥ 80 * capital) && decide (dn approvedOn ≤ dn approvalDeadline)

/-- Votes (in %) of a coalition of the four shareholders of art. 2. -/
def coalitionPct (amp cp stcp estado : Bool) : Nat :=
  (if amp then 60 else 0) + (if cp then 5 else 0) + (if stcp then 25 else 0) + (if estado then 10 else 0)

theorem art3_80pct_needs_AMP_and_STCP :
    ∀ amp cp stcp estado : Bool, studyApproved (coalitionPct amp cp stcp estado) 100 approvalDeadline = true →
      amp = true ∧ stcp = true := by decide

/-- Source: DL 394-A/1998 [anexo2] art. 3 n.º 6 (vigor 2001-09-27). Extra cash contributions when actual costs exceed
the study: proportional to the participation (`sharesHeld / totalShares`). -/
def extraCall (amount sharesHeld totalShares : Nat) : Nat := amount * sharesHeld / totalShares

/-- Source: DL 394-A/1998 [anexo2] art. 3 n.ºs 3 b), 8 (vigor 2001-09-27). Any shareholder may contribute without a
call up to four times the value of its participation; municipal contributions enter before the works start. -/
def voluntaryContributionAllowed (participationValue contributed : Cents) : Bool :=
  decide (contributed ≤ 4 * participationValue)

def municipalEntryTimely (entry worksStart : Date) : Bool := decide (dn entry < dn worksStart)

/-! ## [anexo2] art. 5 — matters needing the State's agreement -/

inductive BoardMatter
  | disposalOrDebt (amount netPosition : Cents)        -- a)
  | participationOrConsortium                          -- b)
  | commitment (impact equity : Cents)                 -- c)
  | executiveCommittee                                 -- d)

/-- Source: DL 394-A/1998 [anexo2] art. 5 (vigor 2001-09-27). a) ≥ 5 % of the net position; b) always; c) > 5 % of
equity; d) always. -/
def needsStateAgreement : BoardMatter → Bool
  | .disposalOrDebt a np => decide (100 * a ≥ 5 * np)
  | .participationOrConsortium => true
  | .commitment i eq => decide (100 * i > 5 * eq)
  | .executiveCommittee => true

theorem art5_threshold_gap :
    needsStateAgreement (.disposalOrDebt 5 100) = true ∧ needsStateAgreement (.commitment 5 100) = false := by decide

/-! ## [anexo2] art. 9 — shareholders' information -/

/-- The written reasoned request comes at least 8 working days before the exercise of the right,
counted back from it: «com a antecedência de oito dias úteis».

Source: DL 394-A/1998 [anexo2] art. 9 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 b)
(vigor 1900-01-01), counted back. -/
def infoRequestTimely (C : Cal) (request exercise : Date) : Bool :=
  decide (addC C.biz (dn request - 1) 8 < dn exercise)

/-- For Wednesday 25 March 2026, a request on Sunday the 15th is too late and one on Friday the
13th is in time. -/
example : infoRequestTimely pt ⟨2026, 3, 15⟩ ⟨2026, 3, 25⟩ = false ∧
    infoRequestTimely pt ⟨2026, 3, 13⟩ ⟨2026, 3, 25⟩ = true := by decide +kernel

def refusalLawful (manifestLackOfReasons foundedFearOfHarm : Bool) : Bool := manifestLackOfReasons || foundedFearOfHarm

/-! ## [anexo2] art. 11 — adhesion of the municipalities -/

/-- Source: DL 394-A/1998 [anexo2] art. 11 (vigor 1900-01-01). AMP obtains the municipalities' adhesion within 90 days
of signature of the agreement. -/
def adhesionDeadline (signature : Date) : Date := addD signature 90

/-! ## [anexo3] art. 9 — shareholding structure -/

/-- Source: DL 394-A/1998 [anexo3] art. 9 n.º 1 (vigor 2017-01-01). State (directly or through STCP and CP) 60 %,
AMP (with the municipalities) 40 %. -/
def statePct : Nat := 60
def ampPct : Nat := 40
theorem split_total : statePct + ampPct = 100 := rfl

/-- The two blocks of n.º 1. -/
def stateBlock : Party → Bool
  | .estado | .stcp | .cp => true
  | _ => false

/-- Transfers exempt from authorisation (n.º 3). `dstIsMunicipalityOfSystem` qualifies a municipal transferee. -/
def exemptTransfer (src dst : Party) : Bool :=
  match src, dst with
  | .estado, .stcp | .estado, .cp | .stcp, .estado | .stcp, .cp | .cp, .estado | .cp, .stcp => true
  | .amp, .municipality => true
  | .municipality, .municipality => true
  | _, _ => false

/-- Source: DL 394-A/1998 [anexo3] art. 9 n.ºs 2-3 (vigor 2017-01-01). A transfer changing the split is valid if
exempt under n.º 3, or if made between shareholders or to public-law / wholly public-capital entities with prior
authorisation of the finance and sector ministers; otherwise null. -/
def statutesTransferValid (src dst : Party) (dstPublic authorised : Bool) : Bool :=
  exemptTransfer src dst || (dstPublic && authorised)

theorem exempt_transfer_keeps_blocks (s d : Party) (h : exemptTransfer s d = true) :
    stateBlock s = stateBlock d := by
  cases s <;> cases d <;> simp_all [exemptTransfer, stateBlock]

/-! ## [anexo3] art. 12 and art. 24 — organs and mandates -/

/-- Source: DL 394-A/1998 [anexo3] art. 12 n.º 2 (vigor 1900-01-01). Four-year mandates (general-meeting board, board
of directors, fiscal único), renewable one or more times (DB text). -/
def mandateYearsDB : Nat := 4

/-- Source: DL 192/2008 [decreto] art. 2 (vigor 2008-10-01). New wording of statutes art. 12 n.º 2: «tem a duração de
três anos», organs include the conselho fiscal. -/
def mandateYearsDL192 : Nat := 3

/-- Source: DL 394-A/1998 [anexo3] art. 24 n.ºs 1-5 (vigor 2008-10-02). Conselho fiscal elected for three years:
president, two effective members, one substitute; one effective member and the substitute are statutory auditors
(ROC); the State names the president and the substitute, AMP one effective member, the other effective member (ROC)
by consensus. -/
def fiscalBoardYears : Nat := 3

inductive Nominator | estado | amp | consensus
  deriving DecidableEq, Repr

structure Member where
  roc : Bool
  by_ : Nominator

structure FiscalBoard where
  president : Member
  effAMP : Member
  effOther : Member
  substitute : Member

def FiscalBoard.valid (b : FiscalBoard) : Bool :=
  b.president.by_ == .estado && b.substitute.by_ == .estado && b.effAMP.by_ == .amp &&
  b.effOther.by_ == .consensus && b.effOther.roc && b.substitute.roc

theorem art12_db_vs_art24 : mandateYearsDB ≠ fiscalBoardYears := by decide
theorem art12_dl192_agrees_art24 : mandateYearsDL192 = fiscalBoardYears := rfl

/-! ## [anexo3] arts. 16, 17 — general meeting -/

/-- Source: DL 394-A/1998 [anexo3] art. 16 n.º 2 (vigor 1900-01-01). Convocation by registered letter or publication
at least 30 days before the meeting. -/
def convocationTimely (sent meeting : Date) : Bool := decide (dn (addD sent 30) ≤ dn meeting)

/-- Source: DL 394-A/1998 [anexo3] art. 17 (vigor 2008-10-02). The general meeting meets at least once a year and
whenever convened by the chair of the board of directors or of the conselho fiscal, or at the request of shareholders
holding at least 5 % of the capital (`Rate` milli-percent). -/
def meetingRequired (boardChairCalls fiscalChairCalls : Bool) (requestersShare : Rate) : Bool :=
  boardChairCalls || fiscalChairCalls || decide (requestersShare ≥ 5000)

/-! ## [anexo3] art. 22 — board deliberations -/

/-- Source: DL 394-A/1998 [anexo3] art. 22 n.ºs 1-2 (vigor 2008-10-02). Quorum: majority of members in office, unless
urgency recognised by the president (votes by correspondence/proxy). Decision by majority of votes present or
represented, the president having a casting vote. -/
def quorum (present inOffice : Nat) (urgency : Bool) : Bool := decide (2 * present > inOffice) || urgency

def boardDecides (present inOffice yes no : Nat) (urgency presidentYes : Bool) : Bool :=
  quorum present inOffice urgency && (decide (yes > no) || (decide (yes = no) && presidentYes))

/-- A tie is never a deadlock: the outcome is the president's vote. -/
theorem tie_follows_president (p o v : Nat) (pr : Bool) (hq : quorum p o false = true) :
    boardDecides p o v v false pr = pr := by
  cases pr <;> simp_all [boardDecides]

/-! ## [anexo3] art. 26 — application of profits -/

/-- Source: DL 394-A/1998 [anexo3] art. 26 a)-c) (vigor 2008-10-02). At least 10 % of net profit to the legal reserve
until it reaches the required minimum (`shortfall`); the rest for workers'/directors' participation and other uses
decided by the general meeting. -/
def legalReserveMinimum (profit shortfall : Nat) : Nat := min (profit / 10) shortfall

def allocationLawful (profit shortfall toReserve : Nat) : Bool :=
  decide (legalReserveMinimum profit shortfall ≤ toReserve) && decide (toReserve ≤ profit)

theorem reserve_le_tenth (p s : Nat) : legalReserveMinimum p s ≤ p / 10 := Nat.min_le_left _ _

end Law.Acts.DL_394_A_1998.P007
