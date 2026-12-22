import Law.Common

/-!
# DRR 20/2023/A — Azores young-entrepreneur investment support measure, batch 007

## Articles formalized ([decreto] arts. 2, 4, 6, 7, 9, 10, 11, 12, 14, 16)
* art. 2 — project scope: investment bounds (total ≥ 15 000 €, eligible ≤ 350 000 €), company created
  less than two years ago, CAE areas (n.º 1 c), restricted accommodation typologies (n.º 2), the
  tourism-animation route of n.º 3, applied research for division 72 (n.º 4), no primary
  agricultural production (n.º 5), location in the Azores (n.º 6).
* art. 4 — beneficiaries: young-majority capital with one young partner holding more than all
  non-young partners together; young entrepreneur = 18–40 at submission, own full-time job (only
  when not exclusively young-owned), exclusive representation.
* art. 6 — operation eligibility: study (judgment input), execution period of at most two years,
  minimum equity 10 % by formula a) or b), balance-sheet rule of n.º 5–6.
* art. 7 — eligible expenses with their caps (n.º 1), caps fixed at approval (n.º 2), relocation
  netting (n.º 3).
* art. 9 — selection threshold 3,00 points and the technical/management capacity bar.
* art. 10 — incentive rate: base 45/50/55 %, +5 % majorações, prize of anexo II (defined locally,
  with its own `Source:` line), capped at the ESB ceiling 60 % (medium) / 70 % (small).
* art. 11 — new decision on changes; calendar update up to six months, with prize penalty.
* art. 12 — five-year allocation from final payment, encumbrance only with authorisation (and for
  bank finance only when shared), start within 90 working days, extendable.
* art. 14 — opinions within 10 working days of the request.
* art. 16 — initial advance 10 % of the approved total; proof of payment within 30 working days.

## Modelling choices and readings
* Money in cents, rates in milli-percent, scores in hundredths of a point. Working days are given
  as counts (`Nat`) of working days elapsed: no holiday calendar is modelled.
* CAE codes are 5-digit subclasses; division = first 2 digits, group = 3, class = 4.
* Art. 6 n.º 1 b): the deadline is read as the earlier of notification + 2 years and the Açores
  2030 expense end date (the text joins them with "ou").
* Art. 10 n.º 1: São Miguel is in a), but its concelhos Nordeste, Vila Franca do Campo and
  Povoação are in b); the specific rule b) is applied to them.
* Art. 10 n.º 5: micro-enterprises are treated as small enterprises.
* Art. 2 n.º 3 projects are read as satisfying the area condition n.º 1 c) by another route; the
  other conditions of n.º 1 still apply.

## Theorems
* `art2_n3_route_implies_n1c` and `art2_excluded_subclass_in_scope_if_n3_additional`: see the
  finding.
* `art4_dominant_young_implies_majority`: the one-young-dominant clause implies the young majority,
  so "detido maioritariamente por jovens" adds nothing (note).
* `art6_formula_a_mediant`: formula a) lies between the pre-project ratio and formula b), so a
  strong pre-project balance sheet lets a project with Cpp/Ip < 10 % pass.
* `art7_tourism_transport_ceiling_higher`, `art7_j_cap_switch`.
* `art10_medium_prize_lost`, `art10_small_prize_room`, `art10_rate_le_cap`.
* `art11_max_total_execution`: 24 + 6 = 30 months at most.

## Findings
* Art. 2 n.º 1 c) iv) and n.º 3 (`art2_excluded_subclass_in_scope_if_n3_additional`): depends on
  the reading. Iv) admits the «Atividades de animação turística incluídas no
  Decreto-Lei n.º 108/2009», with no exception and no prior opinion. By n.º 3 «Podem também ser
  objeto de apoio» projects in the same activities, «à exceção das subclasses 93212, 93291 e
  93292», with a binding prior opinion of the tourism department. If n.º 3 is an additional route,
  as «também» suggests, every n.º 3 project already meets n.º 1 c) iv), an excluded subclass
  without the opinion still passes through iv), and the exception and the opinion have no effect.
  If n.º 3 is the special rule for tourism animation and qualifies iv), as n.º 2 does for
  accommodation and n.º 4 for division 72, both have effect and there is no conflict; but n.os 2
  and 4 name the subalínea they restrict and n.º 3 does not. No other rule of the act says how the
  two relate.

## Notes (not findings)
* art. 7 j) (marketing and communication plan: 10 %, max 25 000 €) and m) ("planos de marketing",
  1,5 %) overlap with different caps; i) and k) both cover "Custos relacionados com patentes e
  marcas" without caps (harmless).
* art. 16 n.º 1 cites "Decreto Legislativo n.º 20/2023/A" (missing "Regional"); harmless slip.
* art. 4 n.º 2 c) "em exclusivo" with several young partners is read as the young partners jointly.
* The percentage caps of art. 7 are on the eligible investment, itself the sum of eligible
  expenses; the eligible investment is taken as an input.
* Art. 11 n.º 2's prize penalty matches anexo II 1 a): Gcp = X1/X2 < 1 when execution runs past the
  agreed term, losing that 5 % component.

## Left out
The references to DLR 20/2023/A arts. 7, 14, 15 and DL 20-A/2023 art. 28 (not read).
-/

namespace Law.Acts.DRR_20_2023_A.P007

open Law

/-! ## Art. 2 — scope -/

/-- CAE division, group and class of a 5-digit subclass. -/
def division (s : Nat) : Nat := s / 1000
def group (s : Nat) : Nat := s / 100
def cls (s : Nat) : Nat := s / 10

/-- Accommodation typologies relevant to art. 2 n.º 2. -/
inductive Lodging | turismoEspacoRural | turismoHabitacao | campismoCaravanismo | other
  deriving DecidableEq, Repr

/-- Source: DRR 20/2023/A [decreto] art. 2 n.º 1 c) i) (vigor 2025-06-28). Industry: divisions 10–33 except 12, 19 and groups 222, 241. -/
def isIndustry (s : Nat) : Bool :=
  10 ≤ division s && division s ≤ 33 && division s != 12 && division s != 19 &&
  group s != 222 && group s != 241

/-- Source: DRR 20/2023/A [decreto] art. 2 n.º 1 c) v) (vigor 2025-06-28). Services: listed divisions (90 without class 9031), groups, classes and subclasses. -/
def isServices (s : Nat) : Bool :=
  ([58, 62, 71, 72, 74, 75, 95].contains (division s)) ||
  (division s == 90 && cls s != 9031) ||
  ([592, 813].contains (group s)) ||
  ([5912, 7311, 8552, 8621, 8622].contains (cls s)) ||
  ([59110, 63100, 63910, 85510, 86230, 86940, 86912, 86930, 86950, 86961, 86962, 86993].contains s)

/-- Facts about a project relevant to art. 2. -/
structure Project where
  totalInvestment : Cents
  eligibleInvestment : Cents
  companyCreated : Date
  submission : Date
  cae : Nat
  /-- activity is tourism animation within DL 108/2009 (judgment/registration input) -/
  tourismAnimation : Bool
  lodging : Lodging
  /-- contributes to differentiation, innovation or qualification of supply (n.º 2) -/
  lodgingQualifies : Bool
  /-- binding prior opinion of the regional tourism department is favourable -/
  tourismOpinion : Bool
  /-- contributes to development and consolidation of regional tourism supply (n.º 3) -/
  tourismContributes : Bool
  appliedResearch : Bool
  primaryAgriculture : Bool
  inAzores : Bool

/-- Less than two years between creation and the reference date (Feb-29 edge ignored). -/
def lessThanTwoYears (created ref : Date) : Bool :=
  decide (ref < ⟨created.y + 2, created.m, created.d⟩)

/-- Source: DRR 20/2023/A [decreto] art. 2 n.º 1 a) (vigor 2025-06-28). Total ≥ 15 000 € and eligible ≤ 350 000 €. -/
def investmentBoundsOk (p : Project) : Bool :=
  decide (p.totalInvestment ≥ 1500000) && decide (p.eligibleInvestment ≤ 35000000)

/-- Source: DRR 20/2023/A [decreto] art. 2 n.º 1 c) (vigor 2025-06-28). Area condition, with n.º 2 restricting ii) and n.º 4 restricting division 72. -/
def areaN1c (p : Project) : Bool :=
  isIndustry p.cae ||
  (division p.cae == 55 &&
    (p.lodging == .turismoEspacoRural || p.lodging == .turismoHabitacao ||
     p.lodging == .campismoCaravanismo) && p.lodgingQualifies && p.tourismOpinion) ||
  division p.cae == 56 ||
  p.tourismAnimation ||
  (isServices p.cae && (division p.cae != 72 || p.appliedResearch))

/-- Source: DRR 20/2023/A [decreto] art. 2 n.º 3 (vigor 2025-06-28). Tourism animation route: excluded subclasses 93212, 93291, 93292; contribution and binding opinion required. -/
def areaN3 (p : Project) : Bool :=
  p.tourismAnimation && !([93212, 93291, 93292].contains p.cae) &&
  p.tourismContributes && p.tourismOpinion

/-- Source: DRR 20/2023/A [decreto] art. 2 n.º 1 (vigor 2025-06-28). Cumulative scope conditions (area via n.º 1 c) or n.º 3), n.º 5 and n.º 6. -/
def inScope (p : Project) : Bool :=
  investmentBoundsOk p && lessThanTwoYears p.companyCreated p.submission &&
  (areaN1c p || areaN3 p) && !p.primaryAgriculture && p.inAzores

/-- Every n.º 3 project already satisfies n.º 1 c) (subalínea iv). -/
theorem art2_n3_route_implies_n1c (p : Project) (h : areaN3 p = true) : areaN1c p = true := by
  unfold areaN3 at h; unfold areaN1c
  cases hp : p.tourismAnimation <;> simp_all

/-- With n.º 3 read as an additional route, a tourism-animation project in the excluded subclass
93212, without the binding opinion, fails n.º 3 and is still in scope through n.º 1 c) iv). If
n.º 3 qualifies iv), it is out. -/
theorem art2_excluded_subclass_in_scope_if_n3_additional :
    ∃ p : Project, p.cae = 93212 ∧ p.tourismOpinion = false ∧ areaN3 p = false ∧ inScope p = true :=
  ⟨{ totalInvestment := 2000000, eligibleInvestment := 2000000,
     companyCreated := ⟨2025, 1, 1⟩, submission := ⟨2025, 6, 1⟩, cae := 93212,
     tourismAnimation := true, lodging := .other, lodgingQualifies := false,
     tourismOpinion := false, tourismContributes := false, appliedResearch := false,
     primaryAgriculture := false, inAzores := true }, rfl, rfl, by decide, by decide⟩

/-! ## Art. 4 — beneficiaries -/

/-- A partner: is a young entrepreneur, and share of capital (any unit). -/
structure Partner where
  young : Bool
  share : Nat

def youngSum : List Partner → Nat
  | [] => 0
  | p :: ps => (if p.young then p.share else 0) + youngSum ps

def nonYoungSum : List Partner → Nat
  | [] => 0
  | p :: ps => (if p.young then 0 else p.share) + nonYoungSum ps

/-- Source: DRR 20/2023/A [decreto] art. 4 n.º 1 (vigor 2025-06-28). Capital mostly held by young entrepreneurs, one of whom holds more than all non-young partners together. -/
def capitalOk (ps : List Partner) : Bool :=
  decide (youngSum ps > nonYoungSum ps) &&
  ps.any (fun p => p.young && decide (p.share > nonYoungSum ps))

/-- Age in completed years at `ref`. -/
def age (birth ref : Date) : Nat :=
  ref.y - birth.y - (if ref.m < birth.m || (ref.m == birth.m && ref.d < birth.d) then 1 else 0)

/-- Source: DRR 20/2023/A [decreto] art. 4 n.º 2 (vigor 2025-06-28). Young entrepreneur: 18–40 at submission, own job and management commitment (full time unless the firm is exclusively young-owned), exclusive representation. -/
def youngEntrepreneur (birth submission : Date) (ownJobAndCommitment fullTime
    exclusivelyYoungOwned exclusiveRepresentation : Bool) : Bool :=
  decide (18 ≤ age birth submission) && decide (age birth submission ≤ 40) &&
  ownJobAndCommitment && (exclusivelyYoungOwned || fullTime) && exclusiveRepresentation

theorem share_le_youngSum (ps : List Partner) (p : Partner) (hm : p ∈ ps) (hy : p.young = true) :
    p.share ≤ youngSum ps := by
  induction ps with
  | nil => cases hm
  | cons q qs ih =>
    simp only [youngSum]
    cases hm with
    | head => simp [hy]
    | tail _ h => have := ih h; split <;> omega

/-- The dominant-young clause alone implies the young majority. -/
theorem art4_dominant_young_implies_majority (ps : List Partner)
    (h : ps.any (fun p => p.young && decide (p.share > nonYoungSum ps)) = true) :
    youngSum ps > nonYoungSum ps := by
  rw [List.any_eq_true] at h
  obtain ⟨p, hm, hp⟩ := h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hp
  have := share_le_youngSum ps p hm hp.1
  omega

/-! ## Art. 6 — operation eligibility -/

/-- Source: DRR 20/2023/A [decreto] art. 6 n.º 1 b) (vigor 2025-06-28). Execution deadline: notification + 2 years, or the Açores 2030 expense end date if earlier. -/
def executionDeadline (notification programmeEnd : Date) : Date :=
  let twoY : Date := ⟨notification.y + 2, notification.m, notification.d⟩
  if programmeEnd < twoY then programmeEnd else twoY

/-- Source: DRR 20/2023/A [decreto] art. 6 n.º 2 (vigor 2025-06-28). Minimum equity ratio 10 % (milli-percent). -/
def minEquity : Rate := 10000

/-- Source: DRR 20/2023/A [decreto] art. 6 n.º 3 a) (vigor 2025-06-28). Formula a) ≥ 10 %: (Cpe+Cpp)/(ALe+Ip) ≥ 10 %, cross-multiplied. -/
def formulaAOk (cpe cpp ale ip : Cents) : Bool :=
  decide (ale + ip > 0) && decide ((cpe + cpp) * 100000 ≥ minEquity * (ale + ip))

/-- Source: DRR 20/2023/A [decreto] art. 6 n.º 3 b) (vigor 2025-06-28). Formula b) ≥ 10 %: Cpp/Ip ≥ 10 %. -/
def formulaBOk (cpp ip : Cents) : Bool :=
  decide (ip > 0) && decide (cpp * 100000 ≥ minEquity * ip)

/-- Source: DRR 20/2023/A [decreto] art. 6 n.º 1 (vigor 2025-06-28). Operation eligible: study, execution within deadline, equity by one of the formulas (n.º 3–4), indicators of interim accounts kept until acceptance (n.º 5–6). -/
def operationEligible (studyOk : Bool) (executionEnd notification programmeEnd : Date)
    (cpe cpp ale ip : Cents) (usesInterimBalance interimCertified indicatorsMaintained : Bool) : Bool :=
  studyOk && decide (executionEnd ≤ executionDeadline notification programmeEnd) &&
  (formulaAOk cpe cpp ale ip || formulaBOk cpp ip) &&
  (!usesInterimBalance || (interimCertified && indicatorsMaintained))

/-- Formula a) passes whenever the pre-project ratio and formula b) both pass, and can pass with
    formula b) failing (pre-project equity carries the project). -/
theorem art6_formula_a_mediant (cpe cpp ale ip : Int) (ha : ale > 0) (hi : ip > 0)
    (h1 : cpe * 10 ≥ ale) (h2 : cpp * 10 ≥ ip) : formulaAOk cpe cpp ale ip = true := by
  unfold formulaAOk minEquity
  simp only [Bool.and_eq_true, decide_eq_true_eq, Cents, Rate] at *
  constructor <;> omega

example : formulaBOk 0 1000000 = false ∧ formulaAOk 5000000 0 10000000 1000000 = true := by decide

/-! ## Art. 7 — eligible expenses -/

/-- Cap of `amount` at `r` milli-percent of the eligible investment (exact, rounded down). -/
def capPct (amount elig : Cents) (r : Rate) : Cents := min amount (elig * r / 100000)

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 a) (vigor 2025-06-28). Traditional construction: up to 60 % of eligible investment. -/
def capConstruction (amount elig : Cents) : Cents := capPct amount elig 60000

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 d) (vigor 2025-06-28). Transport equipment (goods light/heavy, non-fossil, essential, not rent-without-driver): max 200 000 €. -/
def capTransport (amount : Cents) (nonFossil essential notRental : Bool) : Cents :=
  if nonFossil && essential && notRental then min amount 20000000 else 0

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 e) (vigor 2025-06-28). Tourism-animation firms: 40 000 € per light vehicle, absolute 250 000 €. -/
def capTourismTransport (lights : List Cents) (others : Cents) (nonFossil essential notRental : Bool) : Cents :=
  if nonFossil && essential && notRental then
    min ((lights.map (fun v => min v 4000000)).foldr (· + ·) 0 + others) 25000000
  else 0

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 h) (vigor 2025-06-28). Software and licences: max 200 000 €. -/
def capSoftware (amount : Cents) : Cents := min amount 20000000

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 j) (vigor 2025-06-28). Marketing and communication plan: 10 % of eligible, max 25 000 €. -/
def capMarketingPlan (amount elig : Cents) : Cents := min (capPct amount elig 10000) 2500000

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 l) (vigor 2025-06-28). Web presence: 10 % of eligible. -/
def capWeb (amount elig : Cents) : Cents := capPct amount elig 10000

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 m) (vigor 2025-06-28). Application, studies, audits, marketing plans: 1,5 %. -/
def capApplication (amount elig : Cents) : Cents := capPct amount elig 1500

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 n) (vigor 2025-06-28). Architecture and engineering projects: 3 %. -/
def capArchitecture (amount elig : Cents) : Cents := capPct amount elig 3000

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 o) (vigor 2025-06-28). DNSH studies: max 5 000 €. -/
def capDnsh (amount : Cents) : Cents := min amount 500000

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 1 p) (vigor 2025-06-28). Payment-claim preparation: 1,5 %. -/
def capPaymentClaims (amount elig : Cents) : Cents := capPct amount elig 1500

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 2 (vigor 2025-06-28). Percentage caps are computed on the eligible investment at approval and frozen as absolute values. -/
def frozenCap (eligAtApproval : Cents) (r : Rate) : Cents := eligAtApproval * r / 100000

/-- Source: DRR 20/2023/A [decreto] art. 7 n.º 3 (vigor 2025-06-28). Relocation within the Azores: eligible = investment − residual value of old premises. -/
def relocationEligible (investment residual : Cents) : Cents := max 0 (investment - residual)

theorem art7_tourism_transport_ceiling_higher :
    capTourismTransport [] 30000000 true true true > capTransport 30000000 true true true := by decide

/-- j): the 10 % cap binds up to 250 000 € eligible, the 25 000 € cap above (reachable since
    art. 2 allows eligible up to 350 000 €). -/
theorem art7_j_cap_switch (a e : Int) (ha : a ≥ 0) (he : e ≥ 0) :
    (e ≤ 25000000 → capMarketingPlan a e = min a (e * 10000 / 100000)) ∧
    (e ≥ 25000000 → capMarketingPlan a e = min a 2500000) := by
  simp only [capMarketingPlan, capPct, Cents, Rate] at *
  simp only [Int.min_def]
  constructor <;> intro h <;> (repeat' split) <;> omega

/-! ## Art. 9 — selection -/

/-- Source: DRR 20/2023/A [decreto] art. 9 n.º 2 (vigor 2025-06-28). Only projects with final score ≥ 3,00 (hundredths); n.º 4: inadequate technical/management capacity makes it ineligible. -/
def selectable (scoreHundredths : Nat) (adequateCapacity : Bool) : Bool :=
  decide (scoreHundredths ≥ 300) && adequateCapacity

/-! ## Art. 10 — incentive -/

inductive Island | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr

inductive Size | small | medium
  deriving DecidableEq, Repr

/-- Source: DRR 20/2023/A [decreto] art. 10 n.º 1 (vigor 2025-06-28). Base rate: 45 % São Miguel/Terceira; 50 % Faial, Pico and Nordeste/Vila Franca do Campo/Povoação; 55 % Santa Maria, Graciosa, São Jorge, Flores, Corvo. -/
def baseRate (i : Island) (eastSaoMiguelConcelho : Bool) : Rate :=
  match i with
  | .saoMiguel => if eastSaoMiguelConcelho then 50000 else 45000
  | .terceira => 45000
  | .faial | .pico => 50000
  | _ => 55000

/-- Source: DRR 20/2023/A [decreto] art. 10 n.º 2 (vigor 2025-06-28). +5 % incubated (installing outside) or scientific/technological system; +5 % capital 100 % young. -/
def majoracoes (incubatedOrSct fullyYoung : Bool) : Rate :=
  (if incubatedOrSct then 5000 else 0) + (if fullyYoung then 5000 else 0)

/-- Source: DRR 20/2023/A [anexo2] art. Anexo II n.º 1 (vigor 2025-06-28). Prize: 5 % if Gcp = X1/X2 ≥ 1; 3/4/5 % for MP ≥ 3,50/4,00/4,50; 5 % qualified employment; 5 % sustainable construction. -/
def prize (x1 x2 : Nat) (mpHundredths : Nat) (qualifiedEmployment sustainableConstruction : Bool) : Rate :=
  (if x2 > 0 ∧ x1 ≥ x2 then 5000 else 0) +
  (if mpHundredths ≥ 450 then 5000 else if mpHundredths ≥ 400 then 4000
   else if mpHundredths ≥ 350 then 3000 else 0) +
  (if qualifiedEmployment then 5000 else 0) + (if sustainableConstruction then 5000 else 0)

/-- Source: DRR 20/2023/A [decreto] art. 10 n.º 5 (vigor 2025-06-28). ESB ceiling: 60 % medium, 70 % small. -/
def esbCap : Size → Rate
  | .medium => 60000
  | .small => 70000

/-- Source: DRR 20/2023/A [decreto] art. 10 n.º 3 (vigor 2025-06-28). Final rate: base + majorações + prize at closure, capped by n.º 5. -/
def finalRate (s : Size) (i : Island) (east incub young : Bool) (pr : Rate) : Rate :=
  min (baseRate i east + majoracoes incub young + pr) (esbCap s)

theorem art10_rate_le_cap (s : Size) (i : Island) (e a b : Bool) (pr : Rate) :
    finalRate s i e a b pr ≤ esbCap s := by
  unfold finalRate; exact Int.min_le_right _ _

/-- A medium firm on a 55 % island with both majorações is already above the cap: any prize is lost. -/
theorem art10_medium_prize_lost (pr : Int) (h : pr ≥ 0) :
    finalRate .medium .flores false true true pr = 60000 := by
  simp only [finalRate, baseRate, majoracoes, esbCap, Rate, ite_true]
  omega

/-- A small firm in the same position keeps at most 5 points of a prize worth up to 20. -/
theorem art10_small_prize_room :
    prize 12 12 450 true true = 20000 ∧ finalRate .small .flores false true true 20000 = 70000 ∧
    finalRate .small .flores false true true 5000 = 70000 := by decide

/-! ## Art. 11 — changes -/

/-- Source: DRR 20/2023/A [decreto] art. 11 n.º 1 (vigor 1900-01-01). Changes to eligible cost or annualised support/co-financing rate require a new decision. -/
def needsNewDecision (eligibleCostChanged supportOrRateChanged : Bool) : Bool :=
  eligibleCostChanged || supportOrRateChanged

/-- Source: DRR 20/2023/A [decreto] art. 11 n.º 2 (vigor 1900-01-01). Calendar update allowed if justified, up to six months; returns (allowed, prize penalised). -/
def calendarUpdate (justified : Bool) (months : Nat) : Bool × Bool :=
  (justified && decide (months ≤ 6), decide (months > 0))

/-- Art. 6 n.º 1 b) (24 months) plus the art. 11 n.º 2 update gives at most 30 months. -/
theorem art11_max_total_execution (m : Nat) (h : (calendarUpdate true m).1 = true) : 24 + m ≤ 30 := by
  simp only [calendarUpdate, Bool.and_eq_true, decide_eq_true_eq] at h; omega

/-! ## Art. 12 — obligations -/

/-- Source: DRR 20/2023/A [decreto] art. 12 n.º 1 a) (vigor 2025-04-15). Allocation to activity and location until five years after final balance payment. -/
def allocationEnd (finalPayment : Date) : Date := ⟨finalPayment.y + 5, finalPayment.m, finalPayment.d⟩

/-- Source: DRR 20/2023/A [decreto] art. 12 n.º 2 (vigor 2025-04-15). Encumbrance needs authorisation; for bank finance, only when shared with the public funders. -/
def encumbranceAllowed (authorised forBankFinance sharedWithFunders : Bool) : Bool :=
  authorised && (!forBankFinance || sharedWithFunders)

/-- Source: DRR 20/2023/A [decreto] art. 12 n.º 1 c) (vigor 2025-04-15). Start within 90 working days of the operation start date; n.º 3: extension by the managing authority on justified request. -/
def startOnTime (workingDaysElapsed : Nat) (extensionGranted : Bool) (extendedLimit : Nat) : Bool :=
  decide (workingDaysElapsed ≤ 90) || (extensionGranted && decide (workingDaysElapsed ≤ extendedLimit))

/-! ## Art. 14 — opinions -/

/-- Source: DRR 20/2023/A [decreto] art. 14 n.º 2 (vigor 1900-01-01). Opinions requested when necessary (n.º 1) are issued within 10 working days of the request. -/
def opinionOnTime (workingDaysSinceRequest : Nat) : Bool := decide (workingDaysSinceRequest ≤ 10)

/-! ## Art. 16 — payment -/

/-- Source: DRR 20/2023/A [decreto] art. 16 n.º 2 (vigor 1900-01-01). Initial advance: 10 % of the approved total (exact, rounded down). -/
def initialAdvance (approved : Cents) : Cents := approved * 10 / 100

/-- Source: DRR 20/2023/A [decreto] art. 16 n.º 3 (vigor 1900-01-01). Invoice advance: proof of full payment within 30 working days of the advance payment. -/
def proofOnTime (workingDaysSinceAdvance : Nat) : Bool := decide (workingDaysSinceAdvance ≤ 30)

end Law.Acts.DRR_20_2023_A.P007
