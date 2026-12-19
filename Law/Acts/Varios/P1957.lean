import Law.Common

/-!
# Varios batch 1957: INH housing loans, imitation-food products, prison staff, footwear labelling, REPE review,
# Youth Consultative Council, lighthouse and buoyage tax, environmental IRC deduction, tourist trains

All text read from `data/dre.sqlite3` with `tools/batches.py show` / `tools/show_article.py`.

## Articles formalized
* DL 110/85 art. 6: change of use of a financed dwelling needs prior INH agreement; from then on interest at
  the DL 220/83 rate (parameter) and repayment within at most 2 years (n.º 2 applies arts. 13, 14, 16 DL 220/83,
  kept as a flag).
* DL 62/88 art. 6: non-conforming products made or imported before entry into force may be sold for 18 months.
* DL 150/90 art. 5: mandatory seizure; interdiction only as accessory, cumulative with the art. 3 coima, for
  breach of art. 2.
* DL 46/96 art. 4 (external recruitment only after mobility fails; contracts ≤ 3 years with renewals; summary
  selection a)–d); entry into the quadro after ≥ 1 year with favourable evaluation, by concurso), art. 6 (sunset
  31-12-2000).
* DL 26/96 art. 4 (80 % rule, two main materials otherwise, labelling on at least one shoe of the pair), art. 7
  (breach of art. 3 = grave economic contraordenação; RJCE grave frame read from DL 9/2021), art. 9 (transitional
  exemption until 23-09-1997).
* DL 161/96 art. 13: REPE review within 5 years of its entry into force (parameter).
* DL 5-A/96 art. 1 (CCJ composition: 32 fixed seats + one per youth organisation of a party in the AR; age
  ≤ 30 for the hh) members), art. 3 (quarterly ordinary plenary; telematic participation only when the
  convocation says so).
* DL 12/97 arts. 4, 5, 7, 9, 10: lighthouse-and-buoyage tax: 12-month validity and its start, foreign vessels
  (per visit, once per voyage for recreational craft, national rate after six months), 7-day grace then 100 %
  surcharge, revenue split 30/60/10, 90-day transitional delay of the surcharge.
* DL 477/99 arts. 1, 3, 4: IRC deduction of 8 % of relevant environmental investment net of non-repayable state
  grants, capped at 25 % of the collecta and 10 000 contos, 3-year carry-forward; access conditions; group regime.
* DL 249/2000 art. 6 (rotating amber light at ≥ 1500 mm, S2 panel), art. 7 (equipment; alarm controls
  ≤ 1200 mm), art. 15 (special authorisation, one year, three documents), art. 17 (coima frames).

## Modelling choices and readings
* Dates are `Law.Date`; "N meses / anos" are computed by a local `addMonths` (same day number, clamped to the
  last day of the target month). A period of N months starting on `s` covers `s ≤ d < addMonths s N`.
* Entry-into-force dates not given in the batch text (DL 62/88, DL 161/96, DL 12/97) are parameters.
* Escudo amounts (DL 477/99) are kept in escudos: 10 000 contos = 10 000 000 escudos. Money in DL 249/2000 and
  the RJCE frame in cents. Percentages exact (`100·x ≤ 80·total` etc.); no rounding is introduced.
* DL 26/96 art. 4 shares are integer percent of area (corte, forro) or volume (sola), accessories of n.º 4
  already excluded by the caller. "Os dois principais materiais" = the two largest shares (ties broken by list
  order).
* DL 12/97 art. 7 n.º 2: the surcharge applies when neither proof nor payment occurs within 7 days of detection;
  "agravamento de 100 %" doubles the amount due.
* DL 477/99: the carry-forward applies "nas mesmas condições", read as the same 25 % / 10 000 contos caps in each
  later year. Art. 4 group regime: global 25 % of the consolidated collecta, per-company 25 % of IRC rate ×
  company matéria colectável (parameter); the art. 1 10 000 contos cap is kept per company (art. 4 opens with
  "a dedução a que se refere o artigo 1.º").
* DL 249/2000 art. 17 a): the frame is per passenger, so it is multiplied by the number of passengers.

## Theorems
* `share80_unique`: when shares sum to 100, at most one material reaches 80 % (so the art. 4 n.º 2 label names
  exactly one material or n.º 3 applies).
* `revenue_split_total`: 30 + 60 + 10 % exhausts the revenue (up to integer rounding of the shares).
* `surcharge_doubles`, `no_surcharge_within_grace`, `transitional_blocks_surcharge`.
* `renewal_contiguous`: a renewed document starts the day after the old one expires and the periods do not overlap.
* `deduction_le_caps`, `deduction_mono_investment`, `deduction_cap_binds`.
* `ccj_size`, `coima_passenger_exceeds_authorisation`: from 26 passengers the minimum per-passenger coima exceeds
  the minimum for running without any authorisation.
* `rjceGrave_nonempty`.

## Findings
None.

## Notes (not findings)
* DL 26/96 art. 4 n.º 2 says "forro e palmilha de acabamento (parte inferior)" while n.º 1 says "(parte
  interior)": a slip with no effect.
* DL 12/97 art. 5 n.º 3 applies the national rate to stays "superior a seis meses" while n.º 4 a) starts validity
  when the vessel "perfizer seis meses": a one-day mismatch with no practical effect.
* DL 46/96 art. 6 limits the diploma to 31-12-2000, so art. 4 is spent; it is formalized together with the sunset.
* DL 62/88 art. 6 and DL 26/96 art. 9 are spent transitional rules (18 months; 23-09-1997).
* RJCE grave frame: read from the DB fragment `DL 9/2021 [decreto] art. 167`, which in the DB carries the RJCE
  text ("Artigo 18.º Montante das coimas"); only the grave tier is used here.
* DL 249/2000 art. 17 n.º 2 (Código da Estrada art. 27 n.º 3 b)) is kept as a pointer; that frame is not read.
* Left out as organisational: DL 150/90 art. 7 (competences); triaged.
-/

namespace Law.Acts.Varios.P1957
open Law

/-! ## Date helper -/

/-- Same day number `k` months later, clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `d` lies in the period of `k` months starting on `s`. -/
def inPeriod (s : Date) (k : Nat) (d : Date) : Bool := decide (s ≤ d) && decide (d < addMonths s k)

/-! ## DL 110/85 art. 6 — change of use of financed dwellings -/

/-- Source: DL 110/1985 [corpo] art. 6 n.º 1 (vigor 1900-01-01). A change of use of a financed dwelling to a
purpose other than that of art. 1 is lawful only with prior INH agreement. -/
def changeOfUseLawful (priorINHAgreement : Bool) : Bool := priorINHAgreement

/-- Source: DL 110/1985 [corpo] art. 6 n.º 1 (vigor 1900-01-01). After the agreed change of use, interest is due
at the DL 220/83 loan rate (parameter, from the agreement date) and the debt must be repaid within at most 2
years of the agreement. -/
structure ChangeOfUseTerms where
  agreement : Date
  interestRate : Rate          -- the DL 220/83 rate, outside the text
  repaymentEnd : Date

/-- Source: DL 110/1985 [corpo] art. 6 n.º 1 e 2 (vigor 1900-01-01). Terms are lawful when the rate is the DL 220/83
rate, repayment ends no later than 2 years after the agreement, and arts. 13, 14 and 16 DL 220/83 are applied
(n.º 2, flag). -/
def changeOfUseTermsLawful (c : ChangeOfUseTerms) (rate220_83 : Rate) (arts220Applied : Bool) : Bool :=
  decide (c.interestRate = rate220_83) && decide (c.repaymentEnd ≤ addMonths c.agreement 24) && arts220Applied

/-! ## DL 62/88 art. 6 — transitional marketing -/

/-- Source: DL 62/1988 [corpo] art. 6 (vigor 1900-01-01). A non-conforming product may still be marketed on date
`d` iff it was made or imported before entry into force and `d` is within 18 months of entry into force. -/
def mayMarket62_88 (entryIntoForce madeOrImported d : Date) (conforms : Bool) : Bool :=
  conforms || (decide (madeOrImported < entryIntoForce) && inPeriod entryIntoForce 18 d)

/-! ## DL 150/90 art. 5 — imitation-food products -/

/-- Source: DL 150/1990 [corpo] art. 5 n.º 1 (vigor 2021-07-28). Covered products must be seized and withdrawn
immediately (RJCE procedure). -/
def mustSeize (coveredProduct : Bool) : Bool := coveredProduct

/-- Source: DL 150/1990 [corpo] art. 5 n.º 2 (vigor 2021-07-28). Interdiction of the profession or activity is only
an accessory sanction: it requires a breach of art. 2 and is cumulative with the art. 3 coima. -/
def interdictionAllowed (breachArt2 coimaApplied : Bool) : Bool := breachArt2 && coimaApplied

/-! ## DL 46/96 arts. 4 and 6 — prison staff -/

/-- Source: DL 46/1996 [corpo] art. 6 (vigor 1998-11-07). The diploma is in force until 31 December 2000. -/
def inForce46_96 (d : Date) : Bool := decide (d ≤ ⟨2000, 12, 31⟩)

/-- Summary-selection steps of n.º 5 a)–d). -/
structure SummarySelection where
  advertFull : Bool        -- a) advert with contract type, service, post, category, requirements, pay
  fitSelection : Bool      -- b) selection mechanisms ensuring fitness
  juryByMinister : Bool    -- c) jury designated by the Minister of Justice
  minutesWithGrounds : Bool -- d) minutes with grounds and criteria

/-- Source: DL 46/1996 [corpo] art. 4 n.º 4, 5 e 6 (vigor 1900-01-01). External recruitment (staff outside the
civil service) for new or enlarged prisons (DGSP, or IRS under n.º 6) is lawful iff mobility and the regional
advert (n.os 2, 3) did not fill the posts, the qualification requirements are met, the contract (with renewals)
does not exceed 3 years, all summary-selection steps took place, and the diploma is in force (art. 6). -/
def externalRecruitmentLawful (mobilityFailed qualified : Bool) (contractMonthsWithRenewals : Nat)
    (s : SummarySelection) (d : Date) : Bool :=
  mobilityFailed && qualified && decide (contractMonthsWithRenewals ≤ 36) &&
    s.advertFull && s.fitSelection && s.juryByMinister && s.minutesWithGrounds && inForce46_96 d

/-- Source: DL 46/1996 [corpo] art. 4 n.º 7 (vigor 1900-01-01). Staff hired under n.os 4–6 may enter the quadro only
by concurso and after at least one year of service with favourable performance evaluation. -/
def mayEnterQuadro (monthsOfService : Nat) (favourableEvaluation byConcurso : Bool) : Bool :=
  decide (12 ≤ monthsOfService) && favourableEvaluation && byConcurso

/-! ## DL 26/96 — footwear labelling -/

/-- Shares (integer percent) of the materials of one component. -/
abbrev Shares := List (String × Nat)

/-- Largest share (first in case of ties). -/
def top : Shares → Option (String × Nat)
  | [] => none
  | x :: xs => match top xs with
    | none => some x
    | some y => if y.2 > x.2 then some y else some x

/-- Source: DL 26/1996 [decreto] art. 4 n.º 2 e 3 (vigor 1900-01-01). Materials to declare for one component:
the material reaching ≥ 80 % (area for corte and forro, volume for sola); otherwise the two main materials. -/
def materialsToDeclare (s : Shares) : List String :=
  match s.find? (fun p => decide (80 ≤ p.2)) with
  | some p => [p.1]
  | none =>
    match top s with
    | none => []
    | some a =>
      let rest := s.erase a
      match top rest with
      | none => [a.1]
      | some b => [a.1, b.1]

/-- Source: DL 26/1996 [decreto] art. 4 n.º 1, 5, 7 e 8 (vigor 1900-01-01). A pair is correctly labelled iff the
three components (corte, forro/palmilha, sola) are informed, in Portuguese (pictograms or text), on at least one
shoe of the pair, and the label is visible, accessible, fixed and not misleading. -/
def pairLabelled (corte forro sola inPortuguese : Bool) (shoesLabelled : Nat)
    (visibleFixed notMisleading : Bool) : Bool :=
  corte && forro && sola && inPortuguese && decide (1 ≤ shoesLabelled) && visibleFixed && notMisleading

/-- Sum of shares. -/
def total (s : Shares) : Nat := (s.map (·.2)).foldr (· + ·) 0

theorem total_cons (x : String × Nat) (s : Shares) : total (x :: s) = x.2 + total s := rfl

/-- Two distinct entries of a list sum to at most the list total. -/
theorem two_le_total : ∀ (s : Shares) (i j : Nat) (hi : i < s.length) (hj : j < s.length), i ≠ j →
    s[i].2 + s[j].2 ≤ total s := by
  intro s
  induction s with
  | nil => intro i j hi; simp at hi
  | cons x xs ih =>
    intro i j hi hj hij
    rw [total_cons]
    have elem_le : ∀ (l : Shares) (k : Nat) (hk : k < l.length), l[k].2 ≤ total l := by
      intro l
      induction l with
      | nil => intro k hk; simp at hk
      | cons y ys ih2 =>
        intro k hk
        rw [total_cons]
        cases k with
        | zero => simp
        | succ k =>
          have := ih2 k (by simp at hk; omega)
          simp; omega
    cases i with
    | zero =>
      cases j with
      | zero => exact absurd rfl hij
      | succ j =>
        have := elem_le xs j (by simp at hj; omega)
        simp; omega
    | succ i =>
      cases j with
      | zero =>
        have := elem_le xs i (by simp at hi; omega)
        simp; omega
      | succ j =>
        have := ih i j (by simp at hi; omega) (by simp at hj; omega) (by omega)
        simp; omega

/-- With shares summing to 100, no two different entries can both reach 80 %: the n.º 2 material is unique. -/
theorem share80_unique (s : Shares) (h : total s = 100) (i j : Nat) (hi : i < s.length) (hj : j < s.length)
    (h1 : 80 ≤ s[i].2) (h2 : 80 ≤ s[j].2) : i = j := by
  apply Classical.byContradiction
  intro hne
  have := two_le_total s i j hi hj hne
  omega

example : materialsToDeclare [("couro", 85), ("têxtil", 15)] = ["couro"] := by decide
example : materialsToDeclare [("couro", 50), ("têxtil", 30), ("borracha", 20)] = ["couro", "têxtil"] := by decide

/-- RJCE company-size classes. -/
inductive Size | singular | micro | pequena | media | grande
  deriving DecidableEq, Repr

/-- Source: DL 9/2021 [decreto] art. 167 (vigor 2021-01-29), as printed in the DB (RJCE art. 18 b), grave).
Grave frame in cents: singular 650–1 500 €, micro 1 700–3 000 €, pequena 4 000–8 000 €, média 8 000–16 000 €,
grande 12 000–24 000 €. -/
def rjceGrave : Size → Nat × Nat
  | .singular => (65000, 150000)
  | .micro => (170000, 300000)
  | .pequena => (400000, 800000)
  | .media => (800000, 1600000)
  | .grande => (1200000, 2400000)

theorem rjceGrave_nonempty : ∀ s : Size, (rjceGrave s).1 < (rjceGrave s).2 := by
  intro s; cases s <;> decide

/-- Source: DL 26/1996 [decreto] art. 7 n.º 1 e 3 (vigor 2021-07-28). Breaching art. 3 (placing unlabelled footwear
on the market) is a grave economic contraordenação; attempt and negligence are punishable; a coima is lawful iff
within the RJCE grave frame for the offender's size. -/
def coima26Lawful (breachArt3 : Bool) (s : Size) (amount : Nat) : Bool :=
  breachArt3 && decide ((rjceGrave s).1 ≤ amount) && decide (amount ≤ (rjceGrave s).2)

/-- Source: DL 26/1996 [decreto] art. 9 (vigor 1900-01-01). Goods in stock, invoiced or delivered to the retailer
at entry into force are exempt until 23 September 1997. -/
def applies26_96 (stockAtEntry : Bool) (d : Date) : Bool := !stockAtEntry || decide (⟨1997, 9, 23⟩ < d)

/-! ## DL 161/96 art. 13 — REPE review -/

/-- Source: DL 161/1996 [corpo] art. 13 (vigor 1900-01-01). The REPE must be reviewed within five years of its entry
into force (parameter). -/
def repeReviewTimely (entryIntoForce review : Date) : Bool :=
  decide (entryIntoForce ≤ review) && decide (review ≤ addMonths entryIntoForce 60)

/-! ## DL 5-A/96 — Conselho Consultivo da Juventude -/

/-- Source: DL 5-A/1996 [corpo] art. 1 n.º 1 (vigor 2023-10-18). Number of members besides the president:
a) 3, b) 3, c)–f) 4, g) one per party youth organisation with seats in the AR, h)–l) 4, m)–n) 2, p)–s) 4, u) 1,
z) 1, aa)–gg) 7, hh) 3 (o, t, v, x revoked). -/
def ccjMembers (partyYouthOrgs : Nat) : Nat :=
  3 + 3 + 4 + partyYouthOrgs + 4 + 2 + 4 + 1 + 1 + 7 + 3

theorem ccj_size (n : Nat) : ccjMembers n = 32 + n := by unfold ccjMembers; omega

/-- Source: DL 5-A/1996 [corpo] art. 1 n.º 1 hh) (vigor 2023-10-18). A hh) member must be at most 30 at designation,
be indicated by the Government member and be elected by the CCJ by simple majority. -/
def hhEligible (ageAtDesignation votesFor votesAgainst : Nat) (indicatedByGovernment : Bool) : Bool :=
  decide (ageAtDesignation ≤ 30) && indicatedByGovernment && decide (votesAgainst < votesFor)

/-- Source: DL 5-A/1996 [corpo] art. 3 n.º 1 e 4 (vigor 2023-10-18). Ordinary plenaries every three months (next
ordinary no later than three months after the previous); telematic participation only when the convocation says so. -/
def nextOrdinaryDue (previous : Date) : Date := addMonths previous 3

/-- Source: DL 5-A/1996 [corpo] art. 3 n.º 4 (vigor 2023-10-18). Telematic participation in a plenary is allowed
only if expressly stated in the convocation. -/
def telematicAllowed (statedInConvocation : Bool) : Bool := statedInConvocation

/-! ## DL 12/97 — taxa de farolagem e balizagem -/

/-- Source: DL 12/1997 [decreto] art. 4 n.º 2 (vigor 1999-12-14). The proof of payment is valid for 12 months from
its start, whatever change of registration occurs meanwhile. -/
def proofValid (start d : Date) : Bool := inPeriod start 12 d

/-- How the validity starts (art. 4 n.º 4). -/
inductive StartCase
  | newVessel (firstCertificate : Date)   -- a)
  | renewal (previousStart : Date)        -- b)
  | transitional                          -- c), art. 10 n.º 2

/-- Source: DL 12/1997 [decreto] art. 4 n.º 4 (vigor 1999-12-14). Start of validity: a) date of the first
seaworthiness certificate; b) the day after the expiry of the previous proof (= the anniversary of its start);
c) art. 10 n.º 2: the entry-into-force date (parameter). -/
def validityStart (entryIntoForce : Date) : StartCase → Date
  | .newVessel c => c
  | .renewal p => addMonths p 12
  | .transitional => entryIntoForce

theorem renewal_contiguous (e p d : Date) :
    proofValid p d = true → proofValid (validityStart e (.renewal p)) d = false := by
  simp only [proofValid, inPeriod, validityStart, Bool.and_eq_true, decide_eq_true_eq, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  intro ⟨_, h1⟩
  left
  show ¬ (addMonths p 12).key ≤ d.key
  have : d.key < (addMonths p 12).key := h1
  omega

/-- Tax regime of a vessel (arts. 4 n.os 1, 3, 5 and 5). -/
inductive Regime
  | annual           -- national vessels, and foreign vessels staying > 6 months (5 n.º 3)
  | perVisit         -- foreign vessels (5 n.º 1), and MAR-registered vessels (4 n.º 5)
  | oncePerVoyage    -- foreign recreational craft visiting several ports on one voyage (5 n.º 2)
  deriving DecidableEq, Repr

/-- Source: DL 12/1997 [decreto] art. 5 n.º 1, 2 e 3 (vigor 1999-12-14) and art. 4 n.º 1, 3 e 5. Regime of the
tax: annual for national vessels and for foreign ones staying over six months; otherwise per visit (charged at
maritime clearance), once per voyage at the first port for foreign recreational craft; MAR vessels follow art. 5. -/
def regime (foreign marRegistered recreational : Bool) (monthsInTerritory : Nat) : Regime :=
  if (foreign || marRegistered) && monthsInTerritory > 6 then .annual
  else if foreign || marRegistered then
    (if recreational then .oncePerVoyage else .perVisit)
  else .annual

/-- Source: DL 12/1997 [decreto] art. 5 n.º 4 (vigor 1999-12-14). Start of validity for a foreign vessel staying
over six months: a) the day it completes six months, if not completed at entry into force; b) otherwise art. 10
(the entry-into-force date). -/
def foreignAnnualStart (arrival entryIntoForce : Date) : Date :=
  let six := addMonths arrival 6
  if entryIntoForce < six then six else entryIntoForce

/-- Source: DL 12/1997 [decreto] art. 7 n.º 2 (vigor 1999-12-14) and art. 10 n.º 1. Amount due: if no proof or
payment within 7 days of detecting the missing proof, the tax is surcharged by 100 % (and administrative acts are
withheld until regularisation); for national vessels and foreign ones staying > 6 months the surcharge applies only
from 90 days after entry into force. -/
def amountDue (tax : Cents) (entryIntoForce detection settled : Date) (annualRegime : Bool) : Cents :=
  let late := decide (Date.addDays detection 7 < settled)
  let active := !annualRegime || decide (Date.addDays entryIntoForce 90 ≤ detection)
  if late && active then 2 * tax else tax

/-- Source: DL 12/1997 [decreto] art. 7 n.º 2 (vigor 1999-12-14). Administrative acts concerning the vessel are
withheld while, after the 7-day grace, the situation is not regularised. -/
def actsWithheld (detection today : Date) (regularised : Bool) : Bool :=
  !regularised && decide (Date.addDays detection 7 < today)

theorem no_surcharge_within_grace (tax : Cents) (e det s : Date) (ann : Bool)
    (h : ¬ Date.addDays det 7 < s) : amountDue tax e det s ann = tax := by
  simp [amountDue, h]

theorem surcharge_doubles (tax : Cents) (e det s : Date)
    (h : Date.addDays det 7 < s) : amountDue tax e det s false = 2 * tax := by
  simp [amountDue, h]

theorem transitional_blocks_surcharge (tax : Cents) (e det s : Date)
    (h : det < Date.addDays e 90) : amountDue tax e det s true = tax := by
  have : ¬ Date.addDays e 90 ≤ det := fun h' => absurd h (Nat.not_lt.mpr h')
  simp [amountDue, this]

/-- Source: DL 12/1997 [decreto] art. 9 (vigor 1999-12-14). Revenue shares, in percent: State 30, SAM 60,
collecting entity 10. -/
def revenueShares : Nat × Nat × Nat := (30, 60, 10)

theorem revenue_split_total : revenueShares.1 + revenueShares.2.1 + revenueShares.2.2 = 100 := rfl

/-! ## DL 477/99 — environmental investment IRC deduction -/

/-- Source: DL 477/1999 [decreto] art. 1 n.º 1 (vigor 1900-01-01). Annual deduction (escudos): 8 % of the relevant
investment net of non-repayable State grants, capped at 25 % of the collecta (art. 71 n.º 1 a) CIRC) and at
10 000 contos. -/
def deduction (investment grant collecta : Nat) : Nat :=
  min (8 * (investment - grant) / 100) (min (25 * collecta / 100) 10000000)

theorem deduction_le_caps (i g c : Nat) :
    deduction i g c ≤ 25 * c / 100 ∧ deduction i g c ≤ 10000000 := by
  unfold deduction; omega

theorem deduction_mono_investment (i i' g c : Nat) (h : i ≤ i') :
    deduction i g c ≤ deduction i' g c := by
  unfold deduction
  have : 8 * (i - g) / 100 ≤ 8 * (i' - g) / 100 := Nat.div_le_div_right (by omega)
  omega

/-- The 10 000 contos cap binds: 200 000 contos invested, collecta 100 000 contos → deduction 10 000 contos. -/
theorem deduction_cap_binds : deduction 200000000 0 100000000 = 10000000 := by decide

/-- Source: DL 477/1999 [decreto] art. 1 n.º 1, 3 e 4 (vigor 1900-01-01). Eligibility of the investment: IRC
resident with principal commercial/industrial/agricultural activity, or non-resident with a permanent
establishment carrying on polluting activities; made in a tax period starting 1999–2001 (the annual period
starting in that year on a change of period); for an exploitation already existing on 31-12-1998. -/
def investmentEligible (residentPrincipalActivity nonResidentPEPolluting : Bool) (periodStartYear : Nat)
    (exploitationStart : Date) : Bool :=
  (residentPrincipalActivity || nonResidentPEPolluting) &&
    decide (1999 ≤ periodStartYear) && decide (periodStartYear ≤ 2001) &&
    decide (exploitationStart ≤ ⟨1998, 12, 31⟩)

/-- Source: DL 477/1999 [decreto] art. 1 n.º 2 (vigor 1900-01-01). Unused deduction may be carried to the three
following exercises: usable in year `y` for an investment of year `y0` iff `y0 ≤ y ≤ y0 + 3`. -/
def carryUsable (y0 y : Nat) : Bool := decide (y0 ≤ y) && decide (y ≤ y0 + 3)

/-- Source: DL 477/1999 [decreto] art. 3 n.º 1 e 2 (vigor 1900-01-01). Cumulative access conditions: a) taxable
profit not by indirect methods; b) assets kept ≥ 3 years (a transfer by merger, division or asset contribution
under arts. 62 ff. CIRC does not break it); c) no tax or social-security debts unless secured; d) no conviction
for an environmental offence committed in the benefit period or the 3 following years. -/
def accessConditions (indirectMethods : Bool) (yearsKept : Nat) (transferByReorganisation : Bool)
    (debtsUnsecured envConviction : Bool) : Bool :=
  !indirectMethods && (decide (3 ≤ yearsKept) || transferByReorganisation) && !debtsUnsecured && !envConviction

/-- Source: DL 477/1999 [decreto] art. 4 a), b) e c) (vigor 1900-01-01). Group regime: each company's deduction is
8 % of its own relevant investment, capped at 25 % of the IRC rate applied to its own matéria colectable after
intra-group eliminations (`companyTax`); the group total is capped at 25 % of the consolidated collecta. -/
def groupDeduction (companies : List (Nat × Nat × Nat)) (consolidatedCollecta : Nat) : Nat :=
  let perCompany := companies.map fun (inv, grant, companyTax) =>
    min (8 * (inv - grant) / 100) (min (25 * companyTax / 100) 10000000)
  min (perCompany.foldr (· + ·) 0) (25 * consolidatedCollecta / 100)

theorem groupDeduction_le (cs : List (Nat × Nat × Nat)) (c : Nat) :
    groupDeduction cs c ≤ 25 * c / 100 := by
  unfold groupDeduction; exact Nat.min_le_right _ _

/-! ## DL 249/2000 — tourist trains -/

/-- Source: DL 249/2000 [corpo] art. 6 n.º 1 e 2 (vigor 1900-01-01). Lighting complies iff it meets the car rules,
the tractor has a rotating amber light visible from front and rear at ≥ 1500 mm, and the rear carries an S2
panel. -/
def lightingOk (carRules amberRotating visibleFrontRear : Bool) (heightMm : Nat) (s2Panel : Bool) : Bool :=
  carRules && amberRotating && visibleFrontRear && decide (1500 ≤ heightMm) && s2Panel

/-- Source: DL 249/2000 [corpo] art. 7 n.º 1 a 4 (vigor 1900-01-01). Equipment: tractor with two lateral mirrors,
horn and speedometer; trailer doors with safety, replaceable on the right side by at least two chains; passenger
alarm whose controls are contrasting, evenly distributed and no higher than 1200 mm. -/
def equipmentOk (mirrors : Nat) (horn speedometer : Bool)
    (leftDoorsSafe rightDoorsSafe : Bool) (rightChains : Nat)
    (alarm contrasting uniform : Bool) (controlHeightMm : Nat) : Bool :=
  decide (2 ≤ mirrors) && horn && speedometer && leftDoorsSafe && (rightDoorsSafe || decide (2 ≤ rightChains)) &&
    alarm && contrasting && uniform && decide (controlHeightMm ≤ 1200)

/-- Source: DL 249/2000 [corpo] art. 15 n.º 1 e 2 (vigor 1900-01-01). Running on public roads requires a DGV special
authorisation valid one year from issue; the request needs the municipal authorisation, inspection approval and
insurance certificate. -/
def mayCirculate (issued d : Date) (municipal inspection insurance : Bool) : Bool :=
  municipal && inspection && insurance && inPeriod issued 12 d

/-- Infractions of art. 17 n.º 1. -/
inductive Infraction
  | passengerArt8n3 (passengers : Nat)  -- a), per passenger
  | noAuthorisation                     -- b)
  | unauthorisedRoute                   -- c)
  | art13cd                             -- d)

/-- Source: DL 249/2000 [corpo] art. 17 n.º 1 e 3 (vigor 1900-01-01). Coima frames in cents (negligence always
punished): a) 50–250 € per passenger; b) 1250–3750 €; c) and d) 500–2500 €. -/
def coimaFrame : Infraction → Nat × Nat
  | .passengerArt8n3 n => (5000 * n, 25000 * n)
  | .noAuthorisation => (125000, 375000)
  | .unauthorisedRoute => (50000, 250000)
  | .art13cd => (50000, 250000)

theorem coima_passenger_exceeds_authorisation (n : Nat) (h : 26 ≤ n) :
    (coimaFrame .noAuthorisation).1 < (coimaFrame (.passengerArt8n3 n)).1 := by
  simp [coimaFrame]; omega

end Law.Acts.Varios.P1957
