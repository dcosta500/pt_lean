import Law.Common

/-!
# DL 94/2015 (sistema multimunicipal de abastecimento e saneamento de Lisboa e Vale do Tejo / gestão
# delegada na EPAL) — arts. 7, 9, 11, 15, 16, 18, 23, 24, 25, 27, 31, 33, 34, 36

## Formalized
* art. 7: initial capital (n.º 1), the 51 % A+C voting floor (n.º 2), holder eligibility for A and C
  shares (n.ºs 3–4), nullity of violating transfers (n.º 5), A↔B conversion by two thirds of the votes
  cast (n.º 6), the dividend waterfall by concession phase (n.ºs 8–10, 14), carry-forward of shortfalls
  (n.º 11), the per-company cap on legacy remuneration (n.º 12), proportional distribution (n.º 13).
* art. 9: 30-year term and caducity on 31 December of the 30th year (n.ºs 1–2); exclusivity and its
  exceptions (n.ºs 3–6).
* art. 11: matters reserved to the sociedade (n.º 7, with the 50 000 € / 500 000 € / 250 000 €
  thresholds of g), h), i)); reimbursement of EPAL's costs (n.º 10).
* art. 15: concession phases (transition n.º 12, convergence = 1st quinquennium n.º 1, results-based
  remuneration from the 3rd quinquennium n.º 8); the remuneration margin OT10 + 3 p.p. on paid A+B capital
  and legal reserve (n.º 7); revision kinds (n.º 9); n.ºs 4–9 lapse with the regulamentos (n.º 13).
* art. 16: desvios de recuperação de gastos (n.º 1), deficit / surplus (n.º 2), capitalisation rate
  (n.º 3), recovery deadline end of the 5th quinquennium (n.º 4).
* art. 18: regulamento requirements (convergence ≤ 5 years, deferred recovery in 1 or exceptionally 2
  regulatory periods) and when the art. 15 tariffs give way to regulamento tariffs (n.º 2).
* art. 23: unforeseen investment > 50 000 € needs prior authorisation unless force majeure (n.ºs 1–3);
  the conselho consultivo opinion for expansion investments (n.º 7).
* art. 24: majority of members present (n.º 2); extraordinary meeting on call of the president or ≥ 1/3
  of the users (n.º 4); the two 30-day deadlines of n.º 6.
* art. 25: inventory dates (n.º 1 a)–c)) and technical report by 30 June of the last year (n.º 2).
* art. 27: caução up to two years before the end.
* art. 31: rights of the transmissária (n.ºs 3, 5) and the 120-day / 60-day notice mechanism (n.º 4).
* art. 33: uniform-tariff formula (n.º 3), fixing deadline 31 October (n.º 4), uniformity component
  (n.º 6), 30-day extraordinary revision (n.º 8).
* art. 34: quarterly compensation, its beneficiary and amount (n.ºs 2–5), information deadline (n.º 7).
* art. 36: quarterly transfer of the component by the last business day of the following month (n.º 6),
  information by day 15 from the 2nd quarter (n.º 7), extension after the period (n.º 9).

## Modelling choices
* Money in cents (`Cents`), rates in milli-percent (`Rate`); tariffs are integers in a fixed unit per m³
  chosen by the caller (the statute gives no rounding, so the uniform tariff is kept exact as
  `U * (vE + vL) = tE * vE + tL * vL`).
* The concession start (date the contract produces effects) is a parameter `start`. Following art. 15
  n.º 12 (transition = start to 31 December of that year, then convergence = 1st quinquennium, art. 15
  n.º 1) quinquennium k covers calendar years `start.y + 5(k−1) + 1 … start.y + 5k`.
* Art. 9 n.º 2 "último dia do ano civil correspondente ao trigésimo ano da concessão" has two readings:
  R1 the calendar year in which the 30th concession year begins (`start.y + 29`), R2 the calendar year in
  which the 30-year term of n.º 1 ends (`start.y + 30`, or `start.y + 29` when the start is 1 January).
  `endReadings_differ`: they differ exactly when the start is not 1 January. `r2_six_quinquennia` /
  `r1_sixth_short`: only R2 makes the term transition + six full quinquennia. `concessionEnd` uses R2;
  every deadline below is stated for an arbitrary end year. Note only: n.º 1 expressly yields to n.º 2.
* Art. 7 n.º 10: b) is "salvaguardado o disposto na alínea seguinte", so the AG-deliberated dividend b)
  is served after the legacy recovery c) (order a, c, b). n.ºs 8 and 9 are served in the order given.
  Allocation is a priority fill (`fill`).
* Art. 34 n.º 3: the compensation is read as (higher regime tariff − uniform tariff) × volume billed and
  collected in the quarter by the higher-tariff entity, payable to that entity (n.º 2).
* Judgment inputs (force majeure, "razões ponderosas", "tal se justifique", the regulator's
  demonstration) are `Bool` fields.
* Dates: DL 94/2015 enters into force on 30 June 2015 (art. 45, read from the DB). Business days for
  art. 36 n.º 6 are a caller-supplied predicate on `Date.toDays` numbers.

## Theorems / notes (no findings)
* `initialCapital_meets_floor`; `conversion_may_breach_floor`: n.º 6's own conditions (holder request,
  two thirds) do not guarantee the n.º 2 floor, so `conversionValid` also requires it ("sempre").
* `fill_sum`, `fill_le`, `fill_full`: the waterfall never pays more than the result, pays every
  claim in full when the result suffices; `legacy_capped`: n.º 12 cap.
* `art11g_eq_art23`: the reserved-matter threshold of art. 11 g) coincides with the art. 23 n.º 1
  authorisation threshold.
* `art16_rate_eq_art15`: the art. 16 n.º 3 capitalisation spread equals the art. 15 n.º 7 spread.
* `art31_reply_before_end`, `art31_window_nonempty`: the 60-day reply always ends ≥ 60 days before the
  end; the notice window is never empty.
* `uniform_between`, `component_pos_iff`: the uniform tariff lies between the two regime tariffs; the
  uniformity component exists exactly when the LVT tariff exceeds the EPAL tariff and LVT bills volume.
* Notes (drafting slips that change nothing / harmless): art. 16 n.º 1 b) cites "n.º 3 do artigo
  anterior" for the 2nd quinquennium (art. 15 n.º 3 is about end-user tariffs; the period is unambiguous);
  art. 23 n.º 4 cites art. 15 n.º 1 for the projetos tarifários (they are in n.º 4); art. 33 n.º 5 sends
  the annual update of the uniform tariff to art. 15 n.º 4 (quinquennial approval) rather than n.º 5 (annual
  HICP update), while art. 36 n.º 5 cites n.º 5 correctly — the duty of annual update stays in art. 33
  n.º 5 itself, only its index is left implicit. Art. 23 n.º 1 cites the same subalínea of base XXIII twice
  (once per decree-law).
* Left out: the annex II–V tariff tables (not in this batch); art. 9 n.º 7, art. 11 n.ºs 1–6, 8–9, 11–13,
  art. 15 n.ºs 2–6, 10–11, art. 16 n.º 5, art. 18 n.º 3, art. 23 n.ºs 4–6, 8, art. 24 n.ºs 1, 3, 5,
  art. 25 n.º 3, art. 31 n.ºs 1–2, art. 33 n.ºs 1–2, art. 36 n.ºs 1–5, 8 (references, competence or
  duties without a decidable condition).
-/

namespace Law.Acts.DL_94_2015.P013

open Law

/-- Source: DL 94/2015 [decreto] art. 45 (vigor 1900-01-01). Entry into force: 30 June 2015. -/
def entryIntoForce : Date := ⟨2015, 6, 30⟩

/-- Same month and day, `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Same month and day, `k` years earlier. -/
def subYears (t : Date) (k : Nat) : Date := ⟨t.y - k, t.m, t.d⟩

/-! ## Art. 7 — shares and dividends -/

/-- Source: DL 94/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Initial number of category A shares (1,00 € each). -/
def initialA : Nat := 163207560
/-- Source: DL 94/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Initial number of category B shares (1,00 € each). -/
def initialB : Nat := 4600000
/-- Source: DL 94/2015 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Nominal value per share, in cents. -/
def nominalCents : Nat := 100

/-- Voting share capital by category (numbers of 1 € shares). -/
structure Capital where
  a : Nat
  b : Nat
  c : Nat
  deriving Repr, DecidableEq

def initialCapital : Capital := ⟨initialA, initialB, 0⟩

/-- Source: DL 94/2015 [decreto] art. 7 n.º 2 (vigor 1900-01-01). A and C shares together are always at least 51 % of the voting capital. -/
def meetsPublicFloor (k : Capital) : Bool := 100 * (k.a + k.c) ≥ 51 * (k.a + k.b + k.c)

theorem initialCapital_cents : (initialA + initialB) * nominalCents = 16780756000 := by decide

theorem initialCapital_meets_floor : meetsPublicFloor initialCapital = true := by decide

/-- Kinds of potential holders relevant to n.ºs 3–4. -/
structure Holder where
  /-- ente público in the sense of Lei 71/88 art. 1 n.º 2 e) -/
  entePublico : Bool
  /-- municipality using the system -/
  municipioUtilizador : Bool
  /-- intermunicipal entity in which user municipalities participate -/
  intermunicipalComUtilizadores : Bool
  /-- AdP - Águas de Portugal, SGPS, S. A. -/
  adp : Bool
  /-- company of exclusively public capital majority-held by such companies -/
  publicSubsidiary : Bool
  /-- municipality with a partnership contract whose systems the sociedade manages -/
  municipioParceria : Bool

/-- Source: DL 94/2015 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Who may hold category A shares. -/
def mayHoldA (h : Holder) : Bool :=
  h.entePublico || h.municipioUtilizador || h.intermunicipalComUtilizadores

/-- Source: DL 94/2015 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Who may hold category C shares. -/
def mayHoldC (h : Holder) : Bool := h.adp || h.publicSubsidiary || h.municipioParceria

inductive Cat | A | B | C
  deriving DecidableEq, Repr

def mayHold : Cat → Holder → Bool
  | .A, h => mayHoldA h
  | .B, _ => true
  | .C, h => mayHoldC h

/-- Source: DL 94/2015 [decreto] art. 7 n.º 5 (vigor 1900-01-01). A transfer of shares is valid (not null) only if
the acquirer may hold that category and the capital after the transfer keeps the n.º 2 floor. -/
def transferValid (cat : Cat) (acquirer : Holder) (after : Capital) : Bool :=
  mayHold cat acquirer && meetsPublicFloor after

/-- Votes in the general meeting. -/
structure Vote where
  favour : Nat
  cast : Nat

/-- Source: DL 94/2015 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Two thirds of the votes cast. -/
def twoThirdsCast (v : Vote) : Bool := 3 * v.favour ≥ 2 * v.cast

/-- Source: DL 94/2015 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Conversion of `n` shares A→B (`toB = true`) or
B→A: holder's request, prior AG deliberation by two thirds of the votes cast, n.º 3 eligibility for B→A,
and (n.º 2, "sempre") the floor after conversion. -/
def conversionValid (k : Capital) (toB : Bool) (n : Nat) (holder : Holder) (requested : Bool)
    (v : Vote) : Bool :=
  let after : Capital := if toB then ⟨k.a - n, k.b + n, k.c⟩ else ⟨k.a + n, k.b - n, k.c⟩
  requested && twoThirdsCast v && (toB || mayHoldA holder) &&
    (if toB then decide (n ≤ k.a) else decide (n ≤ k.b)) && meetsPublicFloor after

/-- Converting 100 000 000 A shares of the initial capital to B satisfies every condition n.º 6 states
itself but breaks the n.º 2 floor. -/
theorem conversion_may_breach_floor :
    let k := initialCapital
    let after : Capital := ⟨k.a - 100000000, k.b + 100000000, k.c⟩
    twoThirdsCast ⟨2, 3⟩ = true ∧ meetsPublicFloor after = false := by decide

/-- Priority fill: serve each claim in order out of `r`. -/
def fill : Nat → List Nat → List Nat
  | _, [] => []
  | r, d :: ds => min r d :: fill (r - min r d) ds

theorem fill_sum (r : Nat) (ds : List Nat) : (fill r ds).sum = min r ds.sum := by
  induction ds generalizing r with
  | nil => simp [fill]
  | cons d ds ih => simp only [fill, List.sum_cons, ih]; omega

theorem fill_le (r : Nat) (ds : List Nat) : (fill r ds).sum ≤ r := by
  rw [fill_sum]; exact Nat.min_le_left _ _

theorem fill_full (r : Nat) (ds : List Nat) (h : ds.sum ≤ r) : fill r ds = ds := by
  induction ds generalizing r with
  | nil => rfl
  | cons d ds ih =>
    simp only [List.sum_cons] at h
    simp only [fill]
    rw [Nat.min_eq_right (by omega), ih (r - d) (by omega)]

/-- Source: DL 94/2015 [decreto] art. 7 n.º 12 (vigor 1900-01-01). Legacy right capped, per extinct company, at the
unpaid capitalised remuneration still owed (`capRemaining`). -/
def legacyClaim (due capRemaining : Nat) : Nat := min due capRemaining

/-- Claims for one year, all in cents. `shortfall*` are the n.º 11 carry-forwards from earlier years. -/
structure DividendYear where
  /-- net result from the system available for A and B dividends -/
  result : Nat
  /-- contractual remuneration of equity for the year (n.º 8 a)) -/
  currentRemuneration : Nat
  /-- remuneration since 2015-06-30 not yet distributed (n.º 8 b), n.º 10 a)) -/
  arrears : Nat
  /-- legacy amount due this year to former shareholders of under-remunerated extinct companies -/
  legacyDue : Nat
  /-- n.º 12 cap still available -/
  legacyCap : Nat
  /-- carried-forward shortfalls (n.º 11) -/
  shortfallCurrent : Nat := 0
  shortfallLegacy : Nat := 0

/-- Source: DL 94/2015 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Up to the end of the 2nd quinquennium: a) the year's
contractual remuneration, b) the arrears since entry into force. -/
def waterfallP12Main (y : DividendYear) : List Nat :=
  fill y.result [y.currentRemuneration + y.shortfallCurrent, y.arrears]

/-- Source: DL 94/2015 [decreto] art. 7 n.º 9 (vigor 1900-01-01). Then, out of the remainder and within n.º 12, the
legacy dividends. Returns `[a, b, legacy]`. -/
def waterfallP12 (y : DividendYear) : List Nat :=
  let main := waterfallP12Main y
  main ++ fill (y.result - main.sum) [legacyClaim (y.legacyDue + y.shortfallLegacy) y.legacyCap]

/-- Source: DL 94/2015 [decreto] art. 7 n.º 10 (vigor 1900-01-01). 3rd–5th quinquennium: a) arrears, c) legacy
recovery (safeguarded against b)), b) the rest of the year's result as the AG deliberates (`agDividend`). -/
def waterfallP345 (y : DividendYear) (agDividend : Nat) : List Nat :=
  fill y.result [y.arrears, legacyClaim (y.legacyDue + y.shortfallLegacy) y.legacyCap, agDividend]

/-- Source: DL 94/2015 [decreto] art. 7 n.º 14 (vigor 1900-01-01). After the 5th quinquennium: the year's result as
the AG deliberates. -/
def waterfallAfter (y : DividendYear) (agDividend : Nat) : List Nat := fill y.result [agDividend]

/-- Source: DL 94/2015 [decreto] art. 7 n.º 11 (vigor 1900-01-01). Shortfall carried to the following years. -/
def shortfall (claimed paid : Nat) : Nat := claimed - paid

/-- Source: DL 94/2015 [decreto] art. 7 n.º 13 (vigor 1900-01-01). Each shareholder receives the legacy amount of an
extinct company in proportion to its stake in that company (exact: `pay * totalStake = amount * stake`). -/
def proportional (amount stake totalStake pay : Nat) : Prop := pay * totalStake = amount * stake

theorem legacy_capped (y : DividendYear) (ag : Nat) :
    ∀ x ∈ (waterfallP345 y ag).drop 1 |>.take 1, x ≤ y.legacyCap := by
  intro x hx
  simp only [waterfallP345, fill, legacyClaim, List.drop, List.take, List.mem_cons,
    List.not_mem_nil, or_false] at hx
  subst hx; omega

/-! ## Art. 9 — term and exclusivity -/

/-- Source: DL 94/2015 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Concession term: 30 years from the contract's effects. -/
def termYears : Nat := 30

/-- Source: DL 94/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Reading R1: caducity on 31 December of the calendar
year in which the 30th concession year begins. -/
def concessionEndR1 (start : Date) : Date := ⟨start.y + termYears - 1, 12, 31⟩

/-- Source: DL 94/2015 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Reading R2 (default): caducity on 31 December of
the calendar year in which the 30-year term of n.º 1 ends. -/
def concessionEnd (start : Date) : Date :=
  if start.m = 1 ∧ start.d = 1 then ⟨start.y + termYears - 1, 12, 31⟩ else ⟨start.y + termYears, 12, 31⟩

theorem endReadings_differ (start : Date) :
    concessionEnd start ≠ concessionEndR1 start ↔ ¬ (start.m = 1 ∧ start.d = 1) := by
  unfold concessionEnd concessionEndR1
  by_cases h : start.m = 1 ∧ start.d = 1
  · simp [h]
  · simp only [h, if_false, not_false_eq_true, iff_true]
    intro heq
    injection heq with h1
    simp only [termYears] at h1; omega

/-- Source: DL 94/2015 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Another entity may carry on a concessioned activity
in the system's area only under the exceptions of n.ºs 4–6 or the contract. -/
structure ThirdPartyActivity where
  inSystemArea : Bool
  concessionedActivity : Bool
  /-- right recognised in the extinct concession / supply contracts (n.º 4) -/
  priorContractRight : Bool
  /-- small alternative system existing under the extinct concessions on technical/economic grounds (n.º 5) -/
  preexistingAlternative : Bool
  /-- concedente ordered its deactivation once the grounds ceased (n.º 5) -/
  deactivationOrdered : Bool
  /-- authorised by the concedente on weighty technical and/or economic grounds (n.º 6) -/
  authorisedByConcedente : Bool
  /-- those grounds still subsist (n.º 6) -/
  groundsSubsist : Bool
  /-- small, delimited area (n.ºs 5–6) -/
  smallDelimitedArea : Bool
  contractException : Bool

/-- Source: DL 94/2015 [decreto] art. 9 n.ºs 3–6 (vigor 1900-01-01). Whether the third-party activity is permitted
despite the exclusive. -/
def thirdPartyPermitted (t : ThirdPartyActivity) : Bool :=
  !(t.inSystemArea && t.concessionedActivity) || t.priorContractRight || t.contractException ||
  (t.preexistingAlternative && t.smallDelimitedArea && !t.deactivationOrdered) ||
  (t.authorisedByConcedente && t.smallDelimitedArea && t.groundsSubsist)

/-! ## Art. 15 — concession phases (needed by arts. 7, 9, 16, 25) -/

/-- Source: DL 94/2015 [decreto] art. 15 n.ºs 1 e 12 (vigor 1900-01-01). Quinquennium of calendar year `y`
(0 = transition period: from the start to 31 December of that year). -/
def quinquennium (start : Date) (y : Nat) : Nat :=
  if y ≤ start.y then 0 else (y - start.y - 1) / 5 + 1

/-- Number of calendar years of quinquennium `k` inside the concession ending in year `endY`. -/
def quinquenniumYears (start : Date) (endY k : Nat) : Nat :=
  (((List.range (endY - start.y)).map (· + start.y + 1)).filter
    (fun y => quinquennium start y == k)).length

theorem r2_six_quinquennia :
    let s : Date := ⟨2015, 6, 30⟩
    quinquennium s (concessionEnd s).y = 6 ∧ quinquenniumYears s (concessionEnd s).y 6 = 5 := by
  decide +kernel

theorem r1_sixth_short :
    let s : Date := ⟨2015, 6, 30⟩
    quinquennium s (concessionEndR1 s).y = 6 ∧ quinquenniumYears s (concessionEndR1 s).y 6 = 4 := by
  decide +kernel

/-- Concession phase for dividends / remuneration. -/
inductive Phase | transition | p12 | p345 | after
  deriving DecidableEq, Repr

/-- Source: DL 94/2015 [decreto] art. 7 n.ºs 8, 10 e 14 (vigor 1900-01-01). Phase of calendar year `y` for the
dividend waterfall (the transition year counts with the first two quinquennia). -/
def phase (start : Date) (y : Nat) : Phase :=
  let q := quinquennium start y
  if q ≤ 2 then .p12 else if q ≤ 5 then .p345 else .after

/-- Source: DL 94/2015 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Convergence period = 1st quinquennium; after it,
tariffs and rules of the regulamentos tarifários apply. -/
def inConvergence (start : Date) (y : Nat) : Bool := quinquennium start y == 1

/-- Source: DL 94/2015 [decreto] art. 15 n.º 8 (vigor 1900-01-01). From the 3rd quinquennium the sociedade is
remunerated according to results. -/
def resultsBasedRemuneration (start : Date) (y : Nat) : Bool := quinquennium start y ≥ 3

/-- Source: DL 94/2015 [decreto] art. 15 n.º 7 (vigor 1900-01-01). Spread over the OT 10-year average: 3 p.p. -/
def remunerationSpread : Rate := 3000

/-- Source: DL 94/2015 [decreto] art. 15 n.º 7 (vigor 1900-01-01). Annual equity margin: (paid A+B capital + legal
reserve) × (average daily OT 10-year yield of the year + 3 p.p.), exact in 10⁻⁵ cent. -/
def remunerationMargin (paidCapitalAB legalReserve : Cents) (otAverage : Rate) : Int :=
  scaled (paidCapitalAB + legalReserve) (otAverage + remunerationSpread)

/-- Source: DL 94/2015 [decreto] art. 15 n.º 9 (vigor 1900-01-01). Tariff revisions besides the annual update. -/
inductive Revision | ordinaryQuinquennial | extraordinary
  deriving DecidableEq, Repr

/-- Source: DL 94/2015 [decreto] art. 15 n.º 13 (vigor 1900-01-01). Rules of n.ºs 4–9 cease once the regulamentos
tarifários are in force (n.ºs 2–3 and the uniformity regime are kept). -/
def rule15Applies (n : Nat) (regulamentosInForce : Bool) : Bool :=
  if 4 ≤ n ∧ n ≤ 9 then !regulamentosInForce else true

/-! ## Art. 16 — desvios de recuperação de gastos -/

/-- Source: DL 94/2015 [decreto] art. 16 n.º 1 (vigor 2017-04-03). Desvio = net result from the system − amount the
sociedade is entitled to (positive: surplus; negative: deficit, n.º 2). -/
def desvio (netResult entitled : Cents) : Cents := netResult - entitled

/-- Source: DL 94/2015 [decreto] art. 16 n.ºs 1 b) e 3 (vigor 2017-04-03). Annual desvios are recorded only up to the
end of the 2nd quinquennium. -/
def desvioRecorded (start : Date) (y : Nat) : Bool := quinquennium start y ≤ 2

/-- Source: DL 94/2015 [decreto] art. 16 n.º 3 (vigor 2017-04-03). Capitalisation of the unpaid shareholder
remuneration: OT 10-year rate + 3 p.p. -/
def desvioCapitalisationRate (ot : Rate) : Rate := ot + 3000

theorem art16_rate_eq_art15 (ot : Rate) : desvioCapitalisationRate ot = ot + remunerationSpread := rfl

/-- Source: DL 94/2015 [decreto] art. 16 n.º 4 (vigor 2017-04-03). Desvios must be recovered / reflected in tariffs
by the end of the 5th quinquennium. -/
def recoveryInTime (start : Date) (recoveryYear : Nat) : Bool := quinquennium start recoveryYear ≤ 5

/-! ## Art. 18 — regulamentos tarifários -/

/-- Source: DL 94/2015 [decreto] art. 18 n.º 1 b) (vigor 1900-01-01). Convergence period of the regulamentos:
only where justified, at most five years. -/
def regConvergenceOk (justified : Bool) (years : Nat) : Bool := years == 0 || (justified && years ≤ 5)

/-- Source: DL 94/2015 [decreto] art. 18 n.º 1 c) (vigor 1900-01-01). Deferred allowed revenue of regulatory period
`p` is recovered in period `p+1`, or exceptionally in `p+1` and `p+2`. -/
def recoveryPeriodOk (p q : Nat) (exceptional : Bool) : Bool :=
  q == p + 1 || (exceptional && q == p + 2)

/-- Source: DL 94/2015 [decreto] art. 18 n.º 2 (vigor 1900-01-01). The art. 15 n.ºs 2–3 tariffs keep applying under
the regulamentos unless the regulator demonstrates, with the concedente's approval, that regulamento tariffs
are more favourable to users and financial soundness and sustainability are safeguarded. -/
def regulamentoTariffsApply (moreFavourable soundness sustainability concedenteApproves : Bool) : Bool :=
  moreFavourable && soundness && sustainability && concedenteApproves

/-! ## Art. 11 — matters reserved to the sociedade; art. 23 — unforeseen investments -/

/-- Source: DL 94/2015 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Threshold of an investment "não previsto": 50 000 €. -/
def unforeseenThreshold : Cents := 5000000

/-- Source: DL 94/2015 [decreto] art. 11 n.º 7 g) (vigor 1900-01-01). Reserved: unforeseen investment above 50 000 €. -/
def reservedInvestmentThreshold : Cents := 5000000
/-- Source: DL 94/2015 [decreto] art. 11 n.º 7 h) (vigor 1900-01-01). Reserved: infrastructure projects above 500 000 €. -/
def reservedProjectThreshold : Cents := 50000000
/-- Source: DL 94/2015 [decreto] art. 11 n.º 7 i) (vigor 1900-01-01). Reserved: sale of assets of net value above 250 000 €. -/
def reservedSaleThreshold : Cents := 25000000

/-- A management matter. -/
inductive Matter
  | investment (value : Cents) (inTariffProject : Bool)
  | infrastructureProject (budget : Cents)
  | assetSale (netValue : Cents)
  /-- one of n.º 7 a)–f), j)–v): always reserved -/
  | listedReserved
  | ordinary

/-- Source: DL 94/2015 [decreto] art. 11 n.º 7 (vigor 1900-01-01). Matters excluded from EPAL's delegated management. -/
def reservedToSociedade : Matter → Bool
  | .investment v inProj => !inProj && decide (v > reservedInvestmentThreshold)
  | .infrastructureProject b => decide (b > reservedProjectThreshold)
  | .assetSale v => decide (v > reservedSaleThreshold)
  | .listedReserved => true
  | .ordinary => false

/-- Source: DL 94/2015 [decreto] art. 11 n.º 10 (vigor 1900-01-01). The sociedade reimburses EPAL the costs actually
incurred in managing the system. -/
def reimbursement (costsIncurred : Cents) : Cents := costsIncurred

/-- An investment proposal. -/
structure Investment where
  value : Cents
  inTariffProject : Bool
  forceMajeure : Bool
  expansion : Bool := false

/-- Source: DL 94/2015 [decreto] art. 23 n.ºs 1–2 (vigor 1900-01-01). Prior concedente authorisation: investment not in
the current quinquennial tariff project, above 50 000 €, and not due to force majeure. -/
def needsAuthorisation (i : Investment) : Bool :=
  !i.inTariffProject && decide (i.value > unforeseenThreshold) && !i.forceMajeure

/-- Source: DL 94/2015 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Investments made under n.ºs 1–2 without prior
authorisation (force majeure) must still be communicated immediately. -/
def immediateCommunication (i : Investment) : Bool :=
  !i.inTariffProject && decide (i.value > unforeseenThreshold) && i.forceMajeure

/-- Source: DL 94/2015 [decreto] art. 23 n.º 7 (vigor 1900-01-01). Expansion investments meeting n.º 1 need a prior
conselho consultivo opinion before submission to the concedente. -/
def needsCouncilOpinion (i : Investment) : Bool :=
  i.expansion && !i.inTariffProject && decide (i.value > unforeseenThreshold)

theorem art11g_eq_art23 (i : Investment) (h : i.forceMajeure = false) :
    reservedToSociedade (.investment i.value i.inTariffProject) = needsAuthorisation i := by
  simp only [reservedToSociedade, needsAuthorisation, h, reservedInvestmentThreshold,
    unforeseenThreshold, Bool.not_false, Bool.and_true]

/-! ## Art. 24 — conselho consultivo -/

/-- Source: DL 94/2015 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Opinions approved by majority of members present. -/
def opinionApproved (favour present : Nat) : Bool := 2 * favour > present

/-- Source: DL 94/2015 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Ordinary meetings every quarter (months between). -/
def ordinaryMeetingIntervalMonths : Nat := 3

/-- Source: DL 94/2015 [decreto] art. 24 n.º 4 (vigor 1900-01-01). Extraordinary meeting validly called by the board
chair or by at least one third of the system's users. -/
def extraordinaryCalled (byChair : Bool) (requestingUsers users : Nat) : Bool :=
  byChair || (requestingUsers > 0 && 3 * requestingUsers ≥ users)

/-- Source: DL 94/2015 [decreto] art. 24 n.º 6 (vigor 1900-01-01). The sociedade sends the proposed regulation to the
municipalities 30 days after entry into force. -/
def proposalDue : Date := entryIntoForce.addDays 30

/-- Source: DL 94/2015 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Municipalities' opinion within 30 days of receipt. -/
def municipalOpinionDue (received : Date) : Date := received.addDays 30

theorem proposalDue_date : proposalDue = ⟨2015, 7, 30⟩ := by decide +kernel

/-! ## Arts. 25, 27, 31 — deadlines around the term -/

/-- Source: DL 94/2015 [decreto] art. 25 n.º 1 a) (vigor 1900-01-01). Inventory five years after entry into force. -/
def inventoryA : Date := addYears entryIntoForce 5

/-- Source: DL 94/2015 [decreto] art. 25 n.º 1 b) (vigor 1900-01-01). Inventory in the calendar year after the one in
which the initial investment is completed. -/
def inventoryBYear (completionYear : Nat) : Nat := completionYear + 1

/-- Source: DL 94/2015 [decreto] art. 25 n.º 1 c) (vigor 1900-01-01). Inventory three years before the term. -/
def inventoryC (endD : Date) : Date := subYears endD 3

/-- Source: DL 94/2015 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Technical report by 30 June of the last year. -/
def technicalReportDue (endD : Date) : Date := ⟨endD.y, 6, 30⟩

/-- Source: DL 94/2015 [decreto] art. 27 (vigor 1900-01-01). Caução of the bases XXVII given up to two years before
the term. -/
def caucaoDue (endD : Date) : Date := subYears endD 2

theorem inventoryA_date : inventoryA = ⟨2020, 6, 30⟩ := rfl

/-- Source: DL 94/2015 [decreto] art. 31 n.º 4 (vigor 1900-01-01). The notice to the transmissária is given in the
last year of the contract and at the latest 120 days before its term (day numbers). -/
def noticeInWindow (endD : Date) (notice : Nat) : Bool :=
  decide ((⟨endD.y, 1, 1⟩ : Date).toDays ≤ notice) && decide (notice + 120 ≤ endD.toDays)

/-- Source: DL 94/2015 [decreto] art. 31 n.º 4 (vigor 1900-01-01). The transmissária exercises its right of refusal
within 60 days of the notice. -/
def replyDeadline (notice : Nat) : Nat := notice + 60

/-- Source: DL 94/2015 [decreto] art. 31 n.º 3 (vigor 1900-01-01). The transmissária may refuse any legal relation
except labour relations. -/
def mayRefuse (labour : Bool) : Bool := !labour

/-- Source: DL 94/2015 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Staff taken over: within the staff plan of the
last approved tariff project. -/
def staffTakenOver (staff quadro : Nat) : Nat := min staff quadro

theorem art31_reply_before_end (endD : Date) (n : Nat) (h : noticeInWindow endD n = true) :
    replyDeadline n + 60 ≤ endD.toDays := by
  simp [noticeInWindow] at h; unfold replyDeadline; omega

theorem art31_window_nonempty (y : Nat) (hy : 1 ≤ y) :
    noticeInWindow ⟨y, 12, 31⟩ (Date.toDays ⟨y, 1, 1⟩) = true := by
  simp [noticeInWindow, Date.toDays]; omega

/-! ## Art. 33 — uniform tariff -/

/-- Inputs of the art. 33 n.º 3 formula for year i. -/
structure UniformInputs where
  tEpal : Int
  vEpal : Nat
  tLvt : Int
  vLvt : Nat

/-- Source: DL 94/2015 [decreto] art. 33 n.º 3 (vigor 2015-06-30). `U` is the uniform tariff for year i:
U × (V_EPAL + V_LVT) = T_EPAL × V_EPAL + T_LVT × V_LVT (volume-weighted mean, kept exact). -/
def isUniformTariff (x : UniformInputs) (U : Int) : Prop :=
  U * ((x.vEpal : Int) + x.vLvt) = x.tEpal * x.vEpal + x.tLvt * x.vLvt

theorem uniform_between (x : UniformInputs) (U : Int) (h : isUniformTariff x U) (hle : x.tEpal ≤ x.tLvt) :
    x.tEpal * ((x.vEpal : Int) + x.vLvt) ≤ U * ((x.vEpal : Int) + x.vLvt) ∧
    U * ((x.vEpal : Int) + x.vLvt) ≤ x.tLvt * ((x.vEpal : Int) + x.vLvt) := by
  rw [h]
  have h1 : x.tEpal * (x.vLvt : Int) ≤ x.tLvt * x.vLvt :=
    Int.mul_le_mul_of_nonneg_right hle (Int.natCast_nonneg _)
  have h2 : x.tEpal * (x.vEpal : Int) ≤ x.tLvt * x.vEpal :=
    Int.mul_le_mul_of_nonneg_right hle (Int.natCast_nonneg _)
  rw [Int.mul_add, Int.mul_add]
  constructor <;> omega

/-- Source: DL 94/2015 [decreto] art. 33 n.º 6 (vigor 2015-06-30). Uniformity component added to EPAL's
single-component services: positive part of uniform tariff − EPAL regime tariff. -/
def uniformityComponent (U tEpal : Int) : Int := if U > tEpal then U - tEpal else 0

theorem component_pos_iff (x : UniformInputs) (U : Int) (h : isUniformTariff x U)
    (hv : 0 < (x.vEpal : Int) + x.vLvt) :
    0 < uniformityComponent U x.tEpal ↔ x.tEpal < x.tLvt ∧ 0 < x.vLvt := by
  have key : (U - x.tEpal) * ((x.vEpal : Int) + x.vLvt) = (x.tLvt - x.tEpal) * x.vLvt := by
    rw [Int.sub_mul, h, Int.mul_add, Int.sub_mul]; omega
  unfold uniformityComponent
  constructor
  · intro hc
    have hU : x.tEpal < U := by
      by_cases hh : U > x.tEpal
      · exact hh
      · simp [hh] at hc
    have : 0 < (x.tLvt - x.tEpal) * (x.vLvt : Int) := by
      rw [← key]; exact Int.mul_pos (by omega) hv
    rcases Int.lt_or_le x.tEpal x.tLvt with h1 | h1
    · refine ⟨h1, ?_⟩
      rcases Nat.eq_zero_or_pos x.vLvt with h0 | h0
      · simp [h0] at this
      · exact h0
    · have : (x.tLvt - x.tEpal) * (x.vLvt : Int) ≤ 0 :=
        Int.mul_nonpos_of_nonpos_of_nonneg (by omega) (Int.natCast_nonneg _)
      omega
  · rintro ⟨h1, h2⟩
    have hp : 0 < (U - x.tEpal) * ((x.vEpal : Int) + x.vLvt) := by
      rw [key]; exact Int.mul_pos (by omega) (by exact_mod_cast h2)
    have hU : 0 < U - x.tEpal := by
      rcases Int.lt_or_le 0 (U - x.tEpal) with h3 | h3
      · exact h3
      · have : (U - x.tEpal) * ((x.vEpal : Int) + x.vLvt) ≤ 0 :=
          Int.mul_nonpos_of_nonpos_of_nonneg h3 (by omega)
        omega
    simp only [show U > x.tEpal by omega, if_true]; omega

/-- Source: DL 94/2015 [decreto] art. 33 n.º 4 (vigor 2015-06-30). The uniform tariff is fixed by 31 October of the
year before the first year of the quinquennium. -/
def uniformFixingDue (firstYear : Nat) : Date := ⟨firstYear - 1, 10, 31⟩

/-- Source: DL 94/2015 [decreto] art. 33 n.º 8 (vigor 2015-06-30). After an extraordinary tariff revision, the uniform
tariff and component are revised within 30 days. -/
def uniformRevisionDue (revision : Date) : Date := revision.addDays 30

/-! ## Art. 34 — compensation -/

/-- Who receives the compensation. -/
inductive Entity | sociedade | epal
  deriving DecidableEq, Repr

/-- Source: DL 94/2015 [decreto] art. 34 n.ºs 2–3 (vigor 2015-06-30). Quarterly compensation for the uniform tariff
`U`: revenue of the entity whose regime tariff exceeds `U`, equal to (its regime tariff − U) × the volume it
billed and collected in the quarter. `none` when neither tariff exceeds `U`. -/
def tariffCompensation (U tSociedade tEpal : Int) (volSociedade volEpal : Nat) : Option (Entity × Int) :=
  if tSociedade > U then some (.sociedade, (tSociedade - U) * volSociedade)
  else if tEpal > U then some (.epal, (tEpal - U) * volEpal)
  else none

/-- Source: DL 94/2015 [decreto] art. 34 n.ºs 4–5 (vigor 2015-06-30). Compensation for the uniformity component:
revenue of the sociedade, component × volume billed and collected in the quarter for EPAL's single-component
services. -/
def componentCompensation (component : Int) (vol : Nat) : Entity × Int := (.sociedade, component * vol)

/-- Source: DL 94/2015 [decreto] art. 34 n.º 7 (vigor 2015-06-30). Billing information due by day 15 of the first
month of each quarter (quarter `q` = 1..4 of year `y`). -/
def compensationInfoDue (y q : Nat) : Date := ⟨y, 3 * (q - 1) + 1, 15⟩

/-- Source: DL 94/2015 [decreto] art. 34 n.º 6 (vigor 2015-06-30). Correction in the quarter after the revision. -/
def correctionQuarter (y q : Nat) : Nat × Nat := if q ≥ 4 then (y + 1, 1) else (y, q + 1)

/-! ## Art. 36 — uniformity during the convergence period -/

/-- Last day ≤ `e` satisfying `biz`, scanning back at most `fuel` days. -/
def lastFrom (biz : Nat → Bool) : Nat → Nat → Nat
  | 0, e => e
  | f + 1, e => if biz e then e else lastFrom biz f (e - 1)

/-- Source: DL 94/2015 [decreto] art. 36 n.º 6 (vigor 2015-06-30). The component collected by EPAL in quarter `q` of
year `y` is transferred to the sociedade by the last business day of the month after the quarter (day number). -/
def transferDue (biz : Nat → Bool) (y q : Nat) : Nat :=
  let (y', m') := if q ≥ 4 then (y + 1, 1) else (y, 3 * q + 1)
  lastFrom biz 10 (Date.toDays ⟨y', m', Date.daysInMonth y' m'⟩)

/-- Source: DL 94/2015 [decreto] art. 36 n.º 6 (vigor 2015-06-30). Amount transferred: component × volume billed and
collected in the quarter. -/
def componentTransfer (component : Int) (volCollected : Nat) : Int := component * volCollected

/-- Source: DL 94/2015 [decreto] art. 36 n.º 7 (vigor 2015-06-30). EPAL sends billing information by day 15 of the
first month of each quarter, from the 2nd quarter of the convergence period on. `k` = quarter index within the
convergence period (1-based). -/
def convergenceInfoRequired (k : Nat) : Bool := k ≥ 2

/-- Source: DL 94/2015 [decreto] art. 36 n.º 9 (vigor 2015-06-30). After the convergence period, transfers continue
for volumes billed during it and collected afterwards. -/
def transferOwedAfterPeriod (billedInPeriod collectedAfter : Bool) : Bool := billedInPeriod && collectedAfter

/-- With only weekends as non-business days, the Q2 2025 transfer is due on Thu 31 July 2025. -/
example : transferDue (fun n => decide ((n + 2) % 7 < 5)) 2025 2 = Date.toDays ⟨2025, 7, 31⟩ := by decide

/-- Q4 2025 → last weekday of January 2026: Sat 31 → Fri 30 January 2026. -/
example : transferDue (fun n => decide ((n + 2) % 7 < 5)) 2025 4 = Date.toDays ⟨2026, 1, 30⟩ := by decide

end Law.Acts.DL_94_2015.P013
