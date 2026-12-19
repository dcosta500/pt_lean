import Law.Common

/-!
# Varios batch 2064: bullfighting sanctions (DL 196/2000), sweeteners transition (DL 98/2000),
# Sydney 2000 commemorative coin (DL 113/2000), Polis companies of Tomar, Silves, Portalegre and Chaves
# (DL 77/2002, DL 72/2002, DL 71/2002, DL 70/2002), new fishing vessels (DL 155/2003), ASAE mobility
# (DL 237/2005), agricultural works under the 3rd QCA (DL 130/2006), polytechnic schools (DL 114/2006)

## Articles formalized
* DL 196/2000 arts. 6, 7, 8 (accessory sanctions: at most two years) and art. 12 (coimas: 60 % State, 40 % the
  entity that drew up the auto de notícia).
* DL 98/2000 art. 3 (products produced and labelled under the old law before entry into force may be sold if placed
  on the market up to six months after entry into force).
* DL 113/2000 art. 1 (face value, diameters, weight and alloy tolerances of the coin) and art. 4 (up to 10 000 BNC and
  5 000 proof pieces, within the issue limit of art. 3, read from the DB: 203 000 000$00).
* DL 77/2002, DL 72/2002, DL 71/2002, DL 70/2002, each arts. 3, 6, 8 (identical texts, one set of definitions with the
  company's capital and publication date as data): capital paid 10 % at constitution and 90 % in six equal
  half-yearly instalments; who may join on a capital increase; at least 51 % in public hands, transfers breaching it
  null; documents to the Ministers and the mayor at least 30 days before the annual general meeting; quarterly
  reports; first general meeting by the 30th working day after publication.
* DL 155/2003 art. 2 (definition of a new fishing vessel built on or after 2003-01-01).
* DL 237/2005 art. 35 (geographic mobility, temporary placement without consent) and art. 36 (entitlements on such a
  placement).
* DL 130/2006 art. único (exemption from the public works regime below 5 278 000 € ex-VAT).
* DL 114/2006 art. 1 (extension of the installation regime of listed schools to 2007-12-31 / 2008-12-31).

## Modelling choices and readings
* Durations of "dois anos" / "um ano" are in months (24 / 12). Month arithmetic `addMonths` clamps the day to the
  end of the target month.
* DL 196/2000 art. 12: shares are exact (`scaled`, units of 10⁻⁵ cent); the statute states no rounding.
* DL 98/2000 art. 3: the entry into force is a parameter (the act's text in the DB has no entry-into-force article).
  "até seis meses após" is inclusive of the day six calendar months later. Once lawfully placed on the market, the
  article sets no end date for sale (`no_sell_by_date`).
* DL 113/2000 art. 1: weight in mg, lengths in hundredths of mm, alloy shares in milli-percent. Tolerances "mais ou
  menos 1,5 %" / "0,5 %" on alloy shares are read as percentage points (absolute); the weight tolerance 3,5 % is
  relative to 9,8 g (343 mg). No tolerance is stated for the diameters, so they are nominal values.
  Art. 4: "Dentro do limite estabelecido no artigo anterior" is read as the face value of all pieces (circulation +
  BNC + proof) not exceeding the art. 3 limit.
* Polis companies: "seis prestações iguais e com periodicidade semestral" is read as instalment k (1..6) due k·6
  months after constitution. Capital increase entrants (n.º 3) are classified by a `Bool` per category. n.º 4: the
  51 % is compared as `100 * public ≥ 51 * total` after the transfer. Art. 6 n.º 1: "pelo menos 30 dias de
  antecedência" means sending on or before the meeting day minus 30. Art. 8: working days are weekdays that are not
  holidays; holidays are a parameter.
* DL 155/2003 art. 2 c): the three milestones are read as events occurring on or after 2003-01-01 (`newVessel`).
  A literal state reading of «a quilha esteja assente» (the keel is in a laid state on or after that date) would make
  every contract-less hull new whatever its age (`state_reading_makes_old_hull_new`); recorded as a note, the event
  reading being the evident one. b): "três ou mais anos após esta data" = delivered on or after 2006-01-01.
  iii): threshold = min(50 t, 1 % of the estimated structural mass), in kg.
* DL 237/2005 art. 35 n.º 3: the facts (reasoned dispatch, choice of the most junior by rotation, exceptional nature
  of the extension) are `Bool` inputs. Art. 36: the daily allowance and the residence / travel subsidies defined
  elsewhere are parameters; only the 30-day fixed subsidy and the 5-day absence cap are computed here.
* DL 130/2006: "inferior a" is strict; at exactly 5 278 000 € the regime applies (`threshold_is_strict`).
* DL 114/2006 n.º 4: passing to the statutory regime ends the extended period early (`Bool` input).

## Findings
None.

## Notes (not findings)
* DL 113/2000 art. 1 n.º 2: the outer ring alloy gives a tolerance of ±0,5 % for aluminium but no nominal aluminium
  share; the aluminium nominal is therefore a parameter (`ringConforms`).
* DL 113/2000 art. 4: BNC and proof pieces together reach at most 3 000 000$00 face value, well inside the art. 3 limit
  (`collector_pieces_fit_limit`).
* The 10 % plus six equal instalments schedule divides every Polis capital exactly in cents (`instalments_exact`).
* DL 98/2000 art. 3, the Polis art. 8 and DL 114/2006 art. 1 are spent transitional rules; formalized as stated.
* DL 155/2003 art. 2: a hull whose keel was laid in 2002 without a contract is not new, but one under a 2002 contract
  delivered in 2006 is (`contract_vs_no_contract`); this is a policy choice, not an inconsistency.

## Left out
DL 237/2005 art. 36: the content of the residence and travel subsidies and of the absence rule of the decree-law it
cites (not read). Polis art. 6 n.º 1 c) (documents the board deems adequate: judgment).
-/

namespace Law.Acts.Varios.P2064

open Law

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 196/2000 -/

/-- The three temporary accessory sanctions of DL 196/2000. -/
inductive AccessorySanction
  | interdicaoArtista      -- art. 6
  | interdicaoFornecimento -- art. 7
  | encerramentoRecinto    -- art. 8
  deriving DecidableEq, Repr

/-- Source: DL 196/2000 [corpo] arts. 6, 7, 8 (vigor 1900-01-01). Maximum duration, in months, of the temporary
interdiction of a bullfighting artist, of the supply of animals, and of the closure of the arena: two years each. -/
def maxSanctionMonths : AccessorySanction → Nat
  | .interdicaoArtista => 24
  | .interdicaoFornecimento => 24
  | .encerramentoRecinto => 24

/-- A sanction decreed for `months` months is within the legal frame. -/
def sanctionLawful (s : AccessorySanction) (months : Nat) : Bool := months ≤ maxSanctionMonths s

theorem sanction_cap_uniform (s : AccessorySanction) (m : Nat) : sanctionLawful s m = decide (m ≤ 24) := by
  cases s <;> rfl

/-- Source: DL 196/2000 [corpo] art. 12 (vigor 1900-01-01). Share of a coima going to the State (60 %), exact. -/
def coimaToState (c : Cents) : Int := scaled c 60000

/-- Source: DL 196/2000 [corpo] art. 12 (vigor 1900-01-01). Share of a coima going to the entity that drew up the
auto de notícia (40 %), exact. -/
def coimaToReportingEntity (c : Cents) : Int := scaled c 40000

/-- The two shares exhaust the coima (100 % = 100000 milli-percent). -/
theorem coima_fully_distributed (c : Cents) :
    coimaToState c + coimaToReportingEntity c = scaled c 100000 := by
  unfold coimaToState coimaToReportingEntity scaled; omega

/-! ## DL 98/2000 -/

/-- Source: DL 98/2000 [decreto] art. 3 (vigor 1900-01-01). A product may still be sold if it was produced and
labelled before entry into force according to the previous legislation, and placed on the market no later than six
months after entry into force. -/
def mayBeSold (entry produced labelled placedOnMarket : Date) (labelledUnderOldLaw : Bool) : Bool :=
  labelledUnderOldLaw && decide (produced < entry) && decide (labelled < entry) &&
    decide (placedOnMarket ≤ addMonths entry 6)

/-- The sale date plays no role: a product lawfully placed on the market may be sold at any later time. -/
theorem no_sell_by_date (e p l m : Date) (b : Bool) (h : mayBeSold e p l m b = true) :
    b = true ∧ m ≤ addMonths e 6 := by
  unfold mayBeSold at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact ⟨h.1.1.1, h.2⟩

/-! ## DL 113/2000 -/

/-- Source: DL 113/2000 [corpo] art. 1 n.º 1 (vigor 1900-01-01). Face value of the coin, in escudos. -/
def faceValueEsc : Nat := 200

/-- Source: DL 113/2000 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Nominal weight 9,8 g (in mg) and its tolerance of
plus or minus 3,5 % (in milli-percent). -/
def nominalWeightMg : Nat := 9800
def weightTolerance : Nat := 3500

/-- Source: DL 113/2000 [corpo] art. 1 n.º 2 (vigor 1900-01-01). The weight conforms when it lies within 9,8 g plus
or minus 3,5 %. -/
def weightConforms (mg : Nat) : Bool :=
  decide (mg * 100000 + nominalWeightMg * weightTolerance ≥ nominalWeightMg * 100000) &&
  decide (mg * 100000 ≤ nominalWeightMg * 100000 + nominalWeightMg * weightTolerance)

/-- The weight window is exactly 9 457 mg to 10 143 mg. -/
theorem weight_window (mg : Nat) : weightConforms mg = true ↔ 9457 ≤ mg ∧ mg ≤ 10143 := by
  unfold weightConforms nominalWeightMg weightTolerance
  simp only [Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Source: DL 113/2000 [corpo] art. 1 n.º 2 (vigor 1900-01-01). Outer diameter 28 mm and core diameter 19,3 mm, in
hundredths of a millimetre (no tolerance stated). -/
def outerDiameter : Nat := 2800
def coreDiameter : Nat := 1930

/-- `x` is within `nominal ± tol` (all in milli-percent points). -/
def within (x nominal tol : Int) : Bool := decide (nominal - tol ≤ x) && decide (x ≤ nominal + tol)

/-- Source: DL 113/2000 [corpo] art. 1 n.º 2 (vigor 1900-01-01). The cupronickel core: 75 % copper and 25 % nickel,
tolerance plus or minus 1,5 % (read as percentage points). -/
def coreConforms (copper nickel : Rate) : Bool :=
  within copper 75000 1500 && within nickel 25000 1500

/-- Source: DL 113/2000 [corpo] art. 1 n.º 2 (vigor 1900-01-01). The outer ring of copper, aluminium and 5 % nickel:
nickel within plus or minus 0,5 %, aluminium within plus or minus 0,5 % of a nominal share the text does not give. -/
def ringConforms (aluminiumNominal aluminium nickel : Rate) : Bool :=
  within nickel 5000 500 && within aluminium aluminiumNominal 500

/-- In a pure two-metal core, the copper tolerance and the nickel tolerance say the same thing. -/
theorem core_tolerances_agree (cu ni : Rate) (h : cu + ni = 100000) :
    within cu 75000 1500 = within ni 25000 1500 := by
  unfold Rate at *
  unfold within
  rw [Bool.and_comm]
  congr 1 <;> rw [decide_eq_decide] <;> omega

/-- Source: DL 113/2000 [corpo] art. 3 (vigor 1900-01-01). Issue limit of the coin: 203 000 000$00 (read for art. 4). -/
def issueLimitEsc : Nat := 203000000

/-- Source: DL 113/2000 [corpo] art. 4 (vigor 1900-01-01). Up to 10 000 BNC and up to 5 000 proof pieces, all within
the issue limit (face value of all pieces, circulation included). -/
def mintingLawful (circulation bnc proof : Nat) : Bool :=
  decide (bnc ≤ 10000) && decide (proof ≤ 5000) &&
    decide ((circulation + bnc + proof) * faceValueEsc ≤ issueLimitEsc)

/-- The collector pieces alone use at most 3 000 000$00 of the limit, and the limit allows 1 015 000 pieces. -/
theorem collector_pieces_fit_limit :
    mintingLawful (1015000 - 15000) 10000 5000 = true ∧ mintingLawful (1015000 - 15000 + 1) 10000 5000 = false := by
  decide

/-! ## Polis companies (DL 77/2002, DL 72/2002, DL 71/2002, DL 70/2002) -/

/-- The four Polis companies of this batch. -/
inductive Polis
  | tomar | silves | portalegre | chaves
  deriving DecidableEq, Repr

/-- Source: DL 77/2002 [decreto] art. 3 n.º 1 (vigor 1900-01-01); DL 72/2002 [decreto] art. 3 n.º 1
(vigor 1900-01-01); DL 71/2002 [decreto] art. 3 n.º 1 (vigor 1900-01-01); DL 70/2002 [decreto] art. 3 n.º 1
(vigor 1900-01-01). Share capital, in cents (TomarPolis 2 432 000 €, SilvesPolis 1 247 000 €, PortalegrePolis
2 245 000 €, ChavesPolis 1 870 000 €). -/
def capital : Polis → Cents
  | .tomar => 243200000
  | .silves => 124700000
  | .portalegre => 224500000
  | .chaves => 187000000

/-- Source: DL 77/2002 [decreto] art. 3 n.º 2 (vigor 1900-01-01); DL 72/2002 [decreto] art. 3 n.º 2
(vigor 1900-01-01); DL 71/2002 [decreto] art. 3 n.º 2 (vigor 1900-01-01); DL 70/2002 [decreto] art. 3 n.º 2
(vigor 1900-01-01). Amount subscribed at constitution: 10 % of the capital. -/
def atConstitution (c : Cents) : Cents := c * 10 / 100

/-- Source: DL 77/2002 [decreto] art. 3 n.º 2 (vigor 1900-01-01); DL 72/2002 [decreto] art. 3 n.º 2
(vigor 1900-01-01); DL 71/2002 [decreto] art. 3 n.º 2 (vigor 1900-01-01); DL 70/2002 [decreto] art. 3 n.º 2
(vigor 1900-01-01). Each of the six equal instalments of the remaining 90 % (15 % of the capital) and its due date,
k·6 months after constitution (k = 1..6). -/
def instalment (c : Cents) : Cents := c * 90 / 100 / 6
def instalmentDue (constitution : Date) (k : Nat) : Date := addMonths constitution (6 * k)

/-- For every capital that is a whole number of euros, 10 % plus six instalments pay it exactly. -/
theorem instalments_exact (c : Cents) (h : c % 100 = 0) :
    atConstitution c + 6 * instalment c = c := by
  unfold Cents at *
  unfold atConstitution instalment; omega

/-- The last instalment falls three years after constitution. -/
theorem last_instalment_three_years (t : Date) : instalmentDue t 6 = addMonths t 36 := rfl

/-- Source: DL 77/2002 [decreto] art. 3 n.º 3 (vigor 1900-01-01); DL 72/2002 [decreto] art. 3 n.º 3
(vigor 1900-01-01); DL 71/2002 [decreto] art. 3 n.º 3 (vigor 1900-01-01); DL 70/2002 [decreto] art. 3 n.º 3
(vigor 1900-01-01). Who may enter the capital by a capital increase: public legal persons, and companies wholly or
mainly held by the State or by other territorial public legal persons. -/
def mayJoinOnIncrease (publicLegalPerson heldMainlyByStateOrTerritorialPublic : Bool) : Bool :=
  publicLegalPerson || heldMainlyByStateOrTerritorialPublic

/-- Source: DL 77/2002 [decreto] art. 3 n.º 4 (vigor 1900-01-01); DL 72/2002 [decreto] art. 3 n.º 4
(vigor 1900-01-01); DL 71/2002 [decreto] art. 3 n.º 4 (vigor 1900-01-01); DL 70/2002 [decreto] art. 3 n.º 4
(vigor 1900-01-01). Public entities must hold shares representing at least 51 % of the capital. -/
def publicMajority (publicShares totalShares : Nat) : Bool := decide (100 * publicShares ≥ 51 * totalShares)

/-- Source: DL 77/2002 [decreto] art. 3 n.º 4 (vigor 1900-01-01); DL 72/2002 [decreto] art. 3 n.º 4
(vigor 1900-01-01); DL 71/2002 [decreto] art. 3 n.º 4 (vigor 1900-01-01); DL 70/2002 [decreto] art. 3 n.º 4
(vigor 1900-01-01). A transfer of `n` shares from a public to a private holder is valid only if the 51 % public
holding survives it; otherwise it is null. Transfers between public entities, or towards one, never breach it. -/
def transferValid (publicShares totalShares n : Nat) (fromPublic toPublic : Bool) : Bool :=
  if fromPublic && !toPublic then publicMajority (publicShares - n) totalShares else true

/-- With exactly 51 % public, no share at all may pass from public to private hands. -/
theorem at_threshold_no_privatisation (n : Nat) (hn : 0 < n) :
    transferValid 51 100 n true false = false := by
  simp only [transferValid, Bool.and_true, Bool.not_false, ite_true, publicMajority]
  simp only [decide_eq_false_iff_not]; omega

/-- Source: DL 77/2002 [decreto] art. 6 n.º 1 (vigor 1900-01-01); DL 72/2002 [decreto] art. 6 n.º 1
(vigor 1900-01-01); DL 71/2002 [decreto] art. 6 n.º 1 (vigor 1900-01-01); DL 70/2002 [decreto] art. 6 n.º 1
(vigor 1900-01-01). The plan, budget, management report and audited accounts must reach the two Ministers and the
mayor at least 30 days before the annual general meeting. -/
def documentsTimely (sent agm : Date) : Bool := decide (sent.toDays + 30 ≤ agm.toDays)

/-- Source: DL 77/2002 [decreto] art. 6 n.º 2 (vigor 1900-01-01); DL 72/2002 [decreto] art. 6 n.º 2
(vigor 1900-01-01); DL 71/2002 [decreto] art. 6 n.º 2 (vigor 1900-01-01); DL 70/2002 [decreto] art. 6 n.º 2
(vigor 1900-01-01). Quarterly summary report: the duty is met when one report has been sent for each elapsed
quarter. -/
def quarterlyReportsMet (quartersElapsed reportsSent : Nat) : Bool := decide (quartersElapsed ≤ reportsSent)

/-- Working day: Monday to Friday and not a holiday. -/
def isWorkingDay (holiday : Date → Bool) (t : Date) : Bool := decide (Date.weekday t < 5) && !holiday t

/-- Day number of the `n`-th working day strictly after day number `day` (bounded search). -/
def nthWorkingDayAux (holiday : Date → Bool) : Nat → Nat → Nat → Nat
  | 0, day, _ => day
  | _, day, 0 => day
  | fuel + 1, day, n + 1 =>
    if isWorkingDay holiday (Date.ofDays (day + 1)) then
      (if n = 0 then day + 1 else nthWorkingDayAux holiday fuel (day + 1) n)
    else nthWorkingDayAux holiday fuel (day + 1) (n + 1)

/-- The `n`-th working day after `start` (the search covers 7·n + 400 days, ample for any real calendar). -/
def nthWorkingDayAfter (holiday : Date → Bool) (start : Date) (n : Nat) : Date :=
  Date.ofDays (nthWorkingDayAux holiday (7 * n + 400) start.toDays n)

/-- Source: DL 77/2002 [decreto] art. 8 (vigor 1900-01-01) (published 2002-03-26); DL 72/2002 [decreto] art. 8
(vigor 1900-01-01), DL 71/2002 [decreto] art. 8 (vigor 1900-01-01), DL 70/2002 [decreto] art. 8 (vigor 1900-01-01)
(published 2002-03-25). Publication date of each decree-law; the first general meeting must take place by the 30th
working day after it. -/
def publication : Polis → Date
  | .tomar => ⟨2002, 3, 26⟩
  | _ => ⟨2002, 3, 25⟩

def firstMeetingTimely (holiday : Date → Bool) (p : Polis) (meeting : Date) : Bool :=
  decide (publication p < meeting) && decide (meeting ≤ nthWorkingDayAfter holiday (publication p) 30)

/-- Counting weekends only (holidays left as a parameter, here none), the deadline is 2002-05-06 for the three acts
published on 2002-03-25 and 2002-05-07 for TomarPolis; any holiday can only push it later. -/
theorem first_meeting_deadline_weekends_only :
    nthWorkingDayAfter (fun _ => false) (publication .silves) 30 = ⟨2002, 5, 6⟩ ∧
    nthWorkingDayAfter (fun _ => false) (publication .tomar) 30 = ⟨2002, 5, 7⟩ := by
  decide +kernel

/-! ## DL 155/2003 -/

/-- Facts about a fishing vessel. Dates are `none` when the event did not happen. -/
structure Vessel where
  /-- Date of the construction or major-conversion contract. -/
  contract : Option Date
  delivery : Option Date
  keelLaid : Option Date
  /-- Start of a construction phase identifiable with this specific vessel. -/
  identifiablePhase : Option Date
  /-- Date at which the assembled structure first reached `assemblyThreshold`. -/
  assemblyStage : Option Date
  deriving Repr

def ref2003 : Date := ⟨2003, 1, 1⟩

/-- Source: DL 155/2003 [decreto] art. 2 c) iii) (vigor 1900-01-01). Assembly threshold in kg: 50 t or 1 % of the
estimated mass of all structural material, whichever is less. -/
def assemblyThreshold (estimatedKg : Nat) : Nat := min 50000 (estimatedKg / 100)

def onOrAfter2003 : Option Date → Bool
  | some d => decide (ref2003 ≤ d)
  | none => false

/-- Source: DL 155/2003 [decreto] art. 2 (vigor 1900-01-01). New fishing vessel built on or after 2003-01-01:
a) contract on or after that date; b) contract before it and delivery three or more years after it; c) with no
contract, keel laid, identifiable construction started, or assembly threshold reached on or after that date. -/
def newVessel (v : Vessel) : Bool :=
  match v.contract with
  | some c =>
    decide (ref2003 ≤ c) ||
      (match v.delivery with
       | some d => decide (⟨2006, 1, 1⟩ ≤ d)
       | none => false)
  | none => onOrAfter2003 v.keelLaid || onOrAfter2003 v.identifiablePhase || onOrAfter2003 v.assemblyStage

/-- The 50 t cap bites from an estimated structural mass of 5 000 t up. -/
theorem threshold_cap (m : Nat) : assemblyThreshold m = 50000 ↔ 5000000 ≤ m := by
  unfold assemblyThreshold; omega

/-- A contract-less hull with keel laid in 2002 is not new; a 2002 contract with delivery in 2006 is. -/
theorem contract_vs_no_contract :
    newVessel ⟨none, some ⟨2006, 1, 2⟩, some ⟨2002, 6, 1⟩, some ⟨2002, 6, 1⟩, some ⟨2002, 7, 1⟩⟩ = false ∧
    newVessel ⟨some ⟨2002, 6, 1⟩, some ⟨2006, 1, 2⟩, some ⟨2002, 6, 1⟩, some ⟨2002, 6, 1⟩, some ⟨2002, 7, 1⟩⟩ = true := by
  decide

/-- Literal state reading of c) i): the keel "is laid" at some moment on or after 2003-01-01, i.e. it was laid at
any time up to then or later. -/
def newVesselStateReading (v : Vessel) : Bool :=
  match v.contract with
  | some _ => newVessel v
  | none => v.keelLaid.isSome || newVessel v

/-- Under the state reading a contract-less hull laid in 1980 would be new. -/
theorem state_reading_makes_old_hull_new :
    let v : Vessel := ⟨none, some ⟨1981, 1, 1⟩, some ⟨1980, 1, 1⟩, some ⟨1980, 1, 1⟩, some ⟨1980, 2, 1⟩⟩
    newVessel v = false ∧ newVesselStateReading v = true := by
  decide

/-! ## DL 237/2005 -/

/-- Source: DL 237/2005 [decreto] art. 35 n.º 1, n.º 2 (vigor 1900-01-01). Move to another locality: any staff member
at their request or after promotion; inspection staff also temporarily without consent for service convenience. -/
def mobilityAllowed (inspectionCareer atOwnRequest afterPromotion serviceConvenienceTemporary : Bool) : Bool :=
  atOwnRequest || afterPromotion || (inspectionCareer && serviceConvenienceTemporary)

/-- A temporary placement without consent. -/
structure Placement where
  reasonedDispatchOfPresident : Bool
  /-- Within the regional directorate's area, or to a district bordering it. -/
  withinAreaOrBorderingDistrict : Bool
  /-- Chosen among the most junior in the category, by priority and rotation. -/
  juniorByRotation : Bool
  months : Nat
  /-- Extension by dispatch of the minister for the economy, on the president's proposal, exceptionally. -/
  exceptionalMinisterialExtension : Bool

/-- Source: DL 237/2005 [decreto] art. 35 n.º 3 (vigor 1900-01-01). Requirements of a temporary placement: reasoned
dispatch, area limit, choice of the most junior by rotation, at most one year, extendable once by one more year. -/
def placementLawful (p : Placement) : Bool :=
  p.reasonedDispatchOfPresident && p.withinAreaOrBorderingDistrict && p.juniorByRotation &&
    (decide (p.months ≤ 12) || (p.exceptionalMinisterialExtension && decide (p.months ≤ 24)))

/-- No placement may ever exceed two years. -/
theorem placement_at_most_two_years (p : Placement) (h : placementLawful p = true) : p.months ≤ 24 := by
  unfold placementLawful at h
  simp only [Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  omega

/-- Source: DL 237/2005 [decreto] art. 36 (vigor 1900-01-01). Fixed subsidy on a placement for service convenience:
30 days of the daily travel allowance the staff member would be entitled to. -/
def fixedSubsidy (dailyAllowance : Cents) : Cents := 30 * dailyAllowance

/-- Source: DL 237/2005 [decreto] art. 36 (vigor 1900-01-01). Entitlement holds for inspection staff placed for
service convenience in another locality; the justified absence is capped at 5 days. -/
def entitledArt36 (inspectionCareer placedForServiceConvenience : Bool) : Bool :=
  inspectionCareer && placedForServiceConvenience

def absenceWithinCap (days : Nat) : Bool := decide (days ≤ 5)

/-! ## DL 130/2006 -/

/-- Source: DL 130/2006 [corpo] art. único (vigor 1900-01-01). Works contracts of private entities and of baldios
managers for 3rd QCA agricultural and rural development projects escape the public works regime when the estimated
value without VAT is below 5 278 000 €. -/
def exemptFromPublicWorksRegime (privateOrBaldios qca3AgriProject : Bool) (valueExVat : Cents) : Bool :=
  privateOrBaldios && qca3AgriProject && decide (valueExVat < 527800000)

theorem threshold_is_strict :
    exemptFromPublicWorksRegime true true 527800000 = false ∧
    exemptFromPublicWorksRegime true true 527799999 = true := by decide

/-! ## DL 114/2006 -/

/-- The schools and the institute listed in DL 114/2006 art. 1. -/
inductive School
  | estgMirandela | esaaCasteloBranco | estgFelgueiras | eseigPorto | estBarreiro | essSetubal
  | estAbrantes | estgLamego | esadCaldas | ipca
  deriving DecidableEq, Repr

/-- Source: DL 114/2006 [corpo] art. 1 (vigor 1900-01-01). End of the extended installation period: 2007-12-31 for the
schools of n.º 1 and for the IPCA (n.º 3), 2008-12-31 for the ESAD of Caldas da Rainha (n.º 2). -/
def extendedUntil : School → Date
  | .esadCaldas => ⟨2008, 12, 31⟩
  | _ => ⟨2007, 12, 31⟩

/-- Source: DL 114/2006 [corpo] art. 1 n.º 4 (vigor 1900-01-01). Still under the installation regime on day `d`:
within the extension and not yet passed to the statutory regime. -/
def inInstallationRegime (s : School) (d : Date) (passedToStatutoryRegime : Bool) : Bool :=
  !passedToStatutoryRegime && decide (d ≤ extendedUntil s)

/-- Only the ESAD of Caldas da Rainha may be in the regime during 2008. -/
theorem only_caldas_in_2008 (s : School) (d : Date) (hd : ⟨2008, 1, 1⟩ ≤ d)
    (h : inInstallationRegime s d false = true) : s = .esadCaldas := by
  cases s
  case esadCaldas => rfl
  all_goals
    simp only [inInstallationRegime, extendedUntil, Bool.not_false, Bool.true_and, decide_eq_true_eq] at h
    have h1 : d.key ≤ (⟨2007, 12, 31⟩ : Date).key := h
    have h2 : (⟨2008, 1, 1⟩ : Date).key ≤ d.key := hd
    simp only [Date.key] at h1 h2
    omega

end Law.Acts.Varios.P2064
