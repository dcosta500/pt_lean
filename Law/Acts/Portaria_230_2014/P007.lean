import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 230/2014 (PDR 2020, operations 3.2.1 and 3.3.1), batch 007

## Articles formalized
* [decreto] art. 5: beneficiary eligibility (n.º 1 a)–g)), the extra conditions for 3.3.1 (pre-project financial
  autonomy ≥ 20 %, shareholder loans into equity), recent certified data (n.º 3), start-up exemption with own capital
  ≥ 25 % (n.º 4), and the later moments at which c) (n.º 5) and f), g) (n.º 6) may be proven.
* [decreto] art. 6: operation eligibility: 3.2.1 eligible cost > 25 000 €; 3.3.1 product, dimension i)–iii)
  (> 200 000 €, ≤ 4 000 000 € total in i)), value added; common conditions n.º 3 b)–f); disapplication of the VAL
  criterion by the announcement (n.ºs 4 and 5).
* [decreto] art. 7: irrigation projects (river-basin plan, meters, 5 % water saving for improvements, water-use licence
  for a net increase of irrigated area).
* [decreto] art. 11: beneficiary obligations, with the five-year periods of g) and h), the post-project financial autonomy
  of n.º 3, the proof of start of l) and its extension (n.º 4).
* [decreto] art. 12: non-refundable grant, eligible-investment caps 500 000 € (3.2.1) and 1 000 000 € (3.3.1).
* [decreto] art. 15: deadlines of 45 / 60 / 5 working days, documents not delivered as ground for non-approval,
  homologation above 25 000 000 €.
* [decreto] art. 16: 30 working days to submit the acceptance term, lapse unless excused.
* [decreto] art. 17: 6 / 24 months to start / conclude, shorter in "Next Generation" announcements.
* [decreto] art. 19: advance ≤ 50 % of approved public expense against a 100 % guarantee; last instalment ≥ 20 %;
  at most six requests; simplified costs; accepted payment means; conditions for the last payment.

## Modelling choices and readings
* Money in `Cents`, percentages in milli-percent (`Rate`); "X % of Y" is compared exactly as `x * 100000` vs `rate * y`.
* Working-day periods use `Law.Prazos.addC` over a holiday calendar `Cal` (days are `Date.toDays` numbers), so every
  theorem holds for every calendar. Month periods use `Law.Prazos.addMonths` (CC 279 c)).
* Art. 5: each deferrable condition carries the first moment it is met (`Moment`: application < acceptance < first
  payment request); n.º 5 moves c) to the first payment request, n.º 6 moves f) and g) to acceptance for applicants
  with no prior activity. Financial autonomy is an input `Rate` (its formula is not in the article); n.º 3 is the flag
  `afBasisValid` (previous year, or more recent certified accounts).
* Art. 5 n.º 2 b) (shareholder-loans commitment) is required literally even when n.º 4 exempts the applicant from a);
  n.º 4 only disapplies a).
* Art. 6 n.º 3 d): the article measures viability "através do VAL" without a threshold: `viableByVAL` is a judgment
  input. "Quando aplicável" in c) is folded into `externalFinancingSecured`.
* Art. 6 n.º 2 b) i) puts the lower bound on eligible investment and the upper bound on total investment ("de
  investimento total"): both inputs are kept.
* Art. 12: "a subvenção está limitada ao valor de investimento máximo elegível" is read as capping the eligible base on
  which the support level applies. The support levels (art. 12 n.º 5, Anexo III) are "ver documento original" in the DB:
  the rate is a parameter.
* Art. 16 does not say from when the 30 working days run: the start day is a parameter.
* Art. 19 n.º 5: "montante da última prestação ... 20 % da despesa total elegível" is read (B, used) as the eligible
  expense claimed in the last request. Reading A (the payment amount itself) can never be met when the support level is
  below 20 % (`lastInstalment_readingA_unreachable`); Anexo III is missing from the DB, so whether this bites is unknown.

## Findings
none.

## Notes (not findings)
* `keepActivity_branch_idle`: art. 11 n.º 1 g) extends the five years "até à data da conclusão da operação, se esta
  ultrapassar os cinco anos", but art. 17 makes conclusion due within 24 months of acceptance; the branch matters only
  if that period is extended.
* `dimension_floor` / `dimension_no_ceiling`: every 3.3.1 dimension needs > 200 000 €; only i) has a ceiling, so on-farm
  or producer-group projects are unbounded, while the grant base saturates at 1 000 000 € (`grant_saturates`).
* `parecer_before_decision`, `communication_latest`: the 45-day opinion always precedes the 60-day decision, and the
  candidate learns the decision at the latest 65 working days after the closing date.
* Art. 15 vigor is 1900-01-01 in the DB (unamended text) while the rest of the batch is the 2021 version.

## Left out
* Pure duties without a decidable parameter (art. 11 n.º 1 a)–d), i)–k): `Bool` inputs only via `obligationsMet`.
* Art. 12 n.ºs 1–2 (forms of support, OTE publication) and art. 16 n.º 1 (IFAP procedure) are descriptive.
-/

namespace Law.Acts.Portaria_230_2014.P007

open Law Law.Prazos

/-- The two operations of the portaria: 3.2.1 (farm investment) and 3.3.1 (processing and marketing). -/
inductive Op | farm | agrifood
  deriving DecidableEq, Repr

/-! ## Art. 5 — beneficiary eligibility -/

/-- Moments at which an art. 5 condition may be proven, in procedural order. -/
inductive Moment | application | acceptance | firstPaymentRequest
  deriving DecidableEq, Repr

def Moment.rank : Moment → Nat
  | .application => 0
  | .acceptance => 1
  | .firstPaymentRequest => 2

/-- Condition first met at `w` (`none` = never) satisfies a deadline moment. -/
def metBy (w : Option Moment) (deadline : Moment) : Bool :=
  match w with
  | none => false
  | some m => decide (m.rank ≤ deadline.rank)

inductive Accounts | organised | simplified
  deriving DecidableEq, Repr

structure Applicant where
  legallyConstituted : Bool
  legalConditions : Bool
  taxRegularBy : Option Moment
  feaderFeagaRegularOrGuarantee : Bool
  noFundsConviction : Bool
  accountsBy : Option Moment
  accounts : Accounts
  holderAndRegisteredBy : Option Moment
  noPriorActivity : Bool
  afPre : Rate
  afBasisValid : Bool
  ownCapital : Cents
  totalEligible : Cents
  shareholderLoansCommitment : Bool

/-- Source: Portaria 230/2014 [decreto] art. 5 n.º 1 f) (vigor 2021-04-23). Organised accounts, or simplified for 3.2.1. -/
def accountsOk (op : Op) : Accounts → Bool
  | .organised => true
  | .simplified => op == .farm

/-- Source: Portaria 230/2014 [decreto] art. 5 n.º 6 (vigor 2021-04-23). f) and g) may wait until acceptance when there was no activity. -/
def fgDeadline (a : Applicant) : Moment :=
  if a.noPriorActivity then .acceptance else .application

/-- Source: Portaria 230/2014 [decreto] art. 5 n.º 1 a)-g), n.º 5 (vigor 2021-04-23). General beneficiary conditions; c) may be met by the first payment request. -/
def art5General (op : Op) (a : Applicant) : Bool :=
  a.legallyConstituted && a.legalConditions && metBy a.taxRegularBy .firstPaymentRequest &&
  a.feaderFeagaRegularOrGuarantee && a.noFundsConviction &&
  metBy a.accountsBy (fgDeadline a) && accountsOk op a.accounts &&
  (op != .farm || metBy a.holderAndRegisteredBy (fgDeadline a))

/-- Source: Portaria 230/2014 [decreto] art. 5 n.º 4 (vigor 2021-04-23). No prior activity and own capital ≥ 25 % of the total eligible cost. -/
def startupExempt (a : Applicant) : Bool :=
  a.noPriorActivity && decide (25000 * a.totalEligible ≤ a.ownCapital * 100000)

/-- Source: Portaria 230/2014 [decreto] art. 5 n.º 2 a), n.º 3 (vigor 2021-04-23). Pre-project financial autonomy ≥ 20 % on a valid basis. -/
def afPreOk (a : Applicant) : Bool := a.afBasisValid && decide (20000 ≤ a.afPre)

/-- Source: Portaria 230/2014 [decreto] art. 5 n.º 2 (vigor 2021-04-23). Extra 3.3.1 conditions: a) unless exempt, and b). -/
def art5Agrifood (a : Applicant) : Bool :=
  (startupExempt a || afPreOk a) && a.shareholderLoansCommitment

/-- Source: Portaria 230/2014 [decreto] art. 5 (vigor 2021-04-23). Beneficiary eligible for operation `op`. -/
def beneficiaryEligible (op : Op) (a : Applicant) : Bool :=
  art5General op a && (op != .agrifood || art5Agrifood a)

/-- A start-up with financial autonomy below 20 % is still eligible for 3.3.1 exactly when it funds ≥ 25 % itself. -/
theorem startup_low_af (a : Applicant) (h0 : a.noPriorActivity = true) (hb : a.afPre < 20000) :
    art5Agrifood a = (decide (25000 * a.totalEligible ≤ a.ownCapital * 100000) && a.shareholderLoansCommitment) := by
  have : decide (20000 ≤ a.afPre) = false := by simp; omega
  simp [art5Agrifood, startupExempt, afPreOk, h0, this]

/-! ## Art. 6 — operation eligibility -/

structure Project where
  objA : Bool
  objB : Bool
  objC : Bool
  eligibleCost : Cents
  totalInvestment : Cents
  agriProductToAgriProduct : Bool
  onFarmOwnRawMaterial : Bool
  recognisedProducerGroup : Bool
  addsValue : Bool
  startsAfterApplication : Bool
  externalFinancingSecured : Bool
  viableByVAL : Bool
  coherent : Bool
  legalCompliance : Bool
  announcementWaivesVAL : Bool
  onlyListedComponents : Bool
  nextGeneration : Bool

/-- Source: Portaria 230/2014 [decreto] art. 6 n.º 4, n.º 5 (vigor 2021-04-23). The VAL criterion applies unless the announcement waives it for projects only of the listed components or for Next Generation support. -/
def valApplies (p : Project) : Bool :=
  !(p.announcementWaivesVAL && (p.onlyListedComponents || p.nextGeneration))

/-- Source: Portaria 230/2014 [decreto] art. 6 n.º 3 b)-f) (vigor 2021-04-23). Common conditions (a) revoked). -/
def commonConditions (p : Project) : Bool :=
  p.startsAfterApplication && p.externalFinancingSecured && (!valApplies p || p.viableByVAL) &&
  p.coherent && p.legalCompliance

/-- Source: Portaria 230/2014 [decreto] art. 6 n.º 2 b) (vigor 2021-04-23). Dimensions i)-iii): > 200 000 € eligible and (total ≤ 4 000 000 €, or on-farm raw material, or recognised producer group). -/
def dimensionOk (p : Project) : Bool :=
  decide (20000000 < p.eligibleCost) &&
  (decide (p.totalInvestment ≤ 400000000) || p.onFarmOwnRawMaterial || p.recognisedProducerGroup)

/-- Source: Portaria 230/2014 [decreto] art. 6 n.º 1, n.º 2, n.º 3 (vigor 2021-04-23). Operation eligibility. -/
def operationEligible : Op → Project → Bool
  | .farm, p => (p.objA || p.objC) && decide (2500000 < p.eligibleCost) && commonConditions p
  | .agrifood, p => (p.objB || p.objC) && p.agriProductToAgriProduct && dimensionOk p && p.addsValue &&
      commonConditions p

theorem dimension_floor (p : Project) (h : dimensionOk p = true) : 20000000 < p.eligibleCost := by
  simp only [dimensionOk, Bool.and_eq_true, decide_eq_true_eq] at h; exact h.1

/-- Only dimension i) has a ceiling: on-farm or producer-group projects of any size qualify. -/
theorem dimension_no_ceiling (p : Project) (h : 20000000 < p.eligibleCost)
    (hg : p.onFarmOwnRawMaterial = true ∨ p.recognisedProducerGroup = true) : dimensionOk p = true := by
  rcases hg with hg | hg <;> simp [dimensionOk, hg, h]

/-! ## Art. 7 — irrigation -/

structure Irrigation where
  basinPlanNotified : Bool
  meters : Bool
  improvement : Bool
  waterSaving : Rate
  netAreaIncrease : Bool
  waterUseLicence : Bool

/-- Source: Portaria 230/2014 [decreto] art. 7 n.º 1, n.º 2, n.º 3 (vigor 2021-04-23). Irrigation project eligible under 3.2.1: art. 6 plus plan, meters, ≥ 5 % saving for improvements, licence for net area increase. -/
def irrigationEligible (p : Project) (i : Irrigation) : Bool :=
  operationEligible .farm p && i.basinPlanNotified && i.meters &&
  (!i.improvement || decide (5000 ≤ i.waterSaving)) && (!i.netAreaIncrease || i.waterUseLicence)

/-! ## Art. 11 — obligations -/

/-- Source: Portaria 230/2014 [decreto] art. 11 n.º 1 g) (vigor 2021-04-23). Keep activity five years from acceptance, or until conclusion if later. -/
def keepActivityUntil (acceptance conclusion : Date) : Date :=
  if addMonths acceptance 60 < conclusion then conclusion else addMonths acceptance 60

/-- Source: Portaria 230/2014 [decreto] art. 11 n.º 1 h) (vigor 2021-04-23). Leasing or selling co-financed assets within five years of the last payment without prior authorisation is a breach. -/
def disposalBreach (disposal lastPayment : Date) (authorised : Bool) : Bool :=
  decide (disposal < addMonths lastPayment 60) && !authorised

/-- Source: Portaria 230/2014 [decreto] art. 11 n.º 1 l), n.º 4 (vigor 2021-04-23). Start proven by a non-advance payment request within the (possibly extended) deadline, except operations entirely under simplified costs. -/
def startProven (deadline : Nat) (extension : Option Nat) (fullySimplified : Bool)
    (firstNonAdvanceRequest : Option Nat) : Bool :=
  fullySimplified ||
  match firstNonAdvanceRequest with
  | none => false
  | some d => decide (d ≤ max deadline (extension.getD deadline))

/-- Source: Portaria 230/2014 [decreto] art. 11 n.º 1 e), f), n.º 2, n.º 3 (vigor 2021-04-23). Checks at a payment request: tax/social security regular, accounts kept, 3.2.1 parcel register kept, 3.3.1 post-project autonomy ≥ 20 % at the last payment; `otherDuties` folds a)-d), i)-k). -/
def obligationsMet (op : Op) (taxRegular accountsKept parcelRegister isLastPayment otherDuties : Bool)
    (afPost : Rate) : Bool :=
  taxRegular && accountsKept && otherDuties &&
  (op != .farm || parcelRegister) &&
  (op != .agrifood || !isLastPayment || decide (20000 ≤ afPost))

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> simp

theorem addMonths_24_lt_60 (t : Date) : addMonths t 24 < addMonths t 60 := by
  show (addMonths t 24).key < (addMonths t 60).key
  have h1 := daysInMonth_le (t.y + (t.m - 1 + 24) / 12) ((t.m - 1 + 24) % 12 + 1)
  simp only [addMonths, Date.key]
  have e1 : (t.m - 1 + 60) / 12 = (t.m - 1 + 24) / 12 + 3 := by omega
  have e2 : (t.m - 1 + 60) % 12 = (t.m - 1 + 24) % 12 := by omega
  rw [e1, e2]
  have := Nat.min_le_right t.d (Date.daysInMonth (t.y + (t.m - 1 + 24) / 12) ((t.m - 1 + 24) % 12 + 1))
  omega

/-- Note: if the operation concludes within the 24 months of art. 17, art. 11 g)'s "conclusion" branch is idle. -/
theorem keepActivity_branch_idle (acc concl : Date) (h : concl ≤ addMonths acc 24) :
    keepActivityUntil acc concl = addMonths acc 60 := by
  have := addMonths_24_lt_60 acc
  unfold keepActivityUntil
  have : ¬ (addMonths acc 60 < concl) := by
    show ¬ ((addMonths acc 60).key < concl.key)
    have h' : concl.key ≤ (addMonths acc 24).key := h
    have : (addMonths acc 24).key < (addMonths acc 60).key := this
    omega
  simp [this]

/-! ## Art. 12 — level and limits -/

/-- Source: Portaria 230/2014 [decreto] art. 12 n.º 3, n.º 4 (vigor 2021-04-23). Maximum eligible investment per application: 500 000 € (3.2.1), 1 000 000 € (3.3.1). -/
def investmentCap : Op → Cents
  | .farm => 50000000
  | .agrifood => 100000000

/-- Source: Portaria 230/2014 [decreto] art. 12 n.º 1, n.º 3, n.º 4, n.º 5 (vigor 2021-04-23). Non-refundable grant = Anexo III level (parameter) × capped eligible investment, in 10⁻⁵ cent. -/
def grant (op : Op) (eligible : Cents) (level : Rate) : Int :=
  scaled (min eligible (investmentCap op)) level

theorem grant_saturates (op : Op) (e : Cents) (level : Rate) (h : investmentCap op ≤ e) :
    grant op e level = scaled (investmentCap op) level := by
  simp [grant, Int.min_eq_right h]

theorem grant_mono (op : Op) (e e' : Cents) (level : Rate) (hl : 0 ≤ level) (h : e ≤ e') :
    grant op e level ≤ grant op e' level := by
  unfold grant scaled
  unfold Cents Rate at *
  exact Int.mul_le_mul_of_nonneg_right (by omega) hl

/-! ## Art. 15 — analysis and decision -/

/-- Source: Portaria 230/2014 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Opinion within 45 working days of the closing date. -/
def opinionDeadline (C : Cal) (closing : Nat) : Nat := addC C.biz closing 45

/-- Source: Portaria 230/2014 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Decision within 60 working days of the closing date. -/
def decisionDeadline (C : Cal) (closing : Nat) : Nat := addC C.biz closing 60

/-- Source: Portaria 230/2014 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Communication within 5 working days of the decision. -/
def communicationDeadline (C : Cal) (decision : Nat) : Nat := addC C.biz decision 5

/-- Source: Portaria 230/2014 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Requested documents not delivered (or no reply) ground non-approval. -/
def nonApprovalGround (requested delivered : Bool) : Bool := requested && !delivered

/-- Source: Portaria 230/2014 [decreto] art. 15 n.º 7 (vigor 1900-01-01). Approval of operations with total eligible cost above 25 000 000 € needs CIC homologation. -/
def needsHomologation (eligibleCost : Cents) : Bool := decide (2500000000 < eligibleCost)

theorem parecer_before_decision (C : Cal) (s : Nat) : opinionDeadline C s < decisionDeadline C s :=
  addC_strict C.biz s (by decide)

theorem communication_latest (C : Cal) (s : Nat) :
    communicationDeadline C (decisionDeadline C s) = addC C.biz s 65 := by
  unfold communicationDeadline decisionDeadline
  rw [← addC_add]

/-! ## Art. 16 — acceptance term -/

/-- Source: Portaria 230/2014 [decreto] art. 16 n.º 2 (vigor 2021-04-23). The approval lapses if the acceptance term is not submitted within 30 working days, unless a justified reason not imputable to the beneficiary is accepted. -/
def approvalLapses (C : Cal) (start : Nat) (submitted : Option Nat)
    (justified notImputable accepted : Bool) : Bool :=
  let late := match submitted with
    | none => true
    | some d => decide (addC C.biz start 30 < d)
  late && !(justified && notImputable && accepted)

/-! ## Art. 17 — execution periods -/

/-- Source: Portaria 230/2014 [decreto] art. 17 (vigor 2021-04-23). Months to start execution: 6, or a shorter period fixed by a Next Generation announcement. -/
def startMonths (nextGen : Bool) (announced : Option Nat) : Nat :=
  if nextGen then min 6 (announced.getD 6) else 6

/-- Source: Portaria 230/2014 [decreto] art. 17 (vigor 2021-04-23). Months to conclude: 24, or shorter under a Next Generation announcement. -/
def concludeMonths (nextGen : Bool) (announced : Option Nat) : Nat :=
  if nextGen then min 24 (announced.getD 24) else 24

/-- Source: Portaria 230/2014 [decreto] art. 17 (vigor 2021-04-23). Deadlines counted from the authenticated submission of the acceptance term. -/
def executionDeadlines (acceptance : Date) (nextGen : Bool) (annStart annEnd : Option Nat) : Date × Date :=
  (addMonths acceptance (startMonths nextGen annStart), addMonths acceptance (concludeMonths nextGen annEnd))

theorem announcement_only_shortens (ng : Bool) (a b : Option Nat) :
    startMonths ng a ≤ 6 ∧ concludeMonths ng b ≤ 24 := by
  unfold startMonths concludeMonths; cases ng <;> simp <;> omega

/-! ## Art. 19 — payment requests -/

inductive PayMeans | transfer | debit | cheque | other
  deriving DecidableEq, Repr

/-- Source: Portaria 230/2014 [decreto] art. 19 n.º 3 (vigor 2018-11-27). Only transfer, debit or cheque backed by bank statement. -/
def meansAccepted (m : PayMeans) (bankStatement : Bool) : Bool :=
  (m == .transfer || m == .debit || m == .cheque) && bankStatement

/-- Source: Portaria 230/2014 [decreto] art. 19 n.º 4 (vigor 2018-11-27). Advance ≤ 50 % of approved public expense, guarantee of 100 % of the advance. -/
def advanceOk (advance publicApproved guarantee : Cents) : Bool :=
  decide (advance * 2 ≤ publicApproved) && decide (advance ≤ guarantee)

/-- Source: Portaria 230/2014 [decreto] art. 19 n.º 5 (vigor 2018-11-27). Reading B: the last request covers ≥ 20 % of the total eligible expense. -/
def lastInstalmentOk (lastAmount totalEligible : Cents) : Bool :=
  decide (totalEligible ≤ lastAmount * 5)

/-- Source: Portaria 230/2014 [decreto] art. 19 n.º 6, n.º 7 (vigor 2018-11-27). Number of non-advance requests: ≤ 6, or a single one after execution for simplified costs. -/
def requestCountOk (simplified : Bool) (n : Nat) : Bool :=
  if simplified then n == 1 else decide (n ≤ 6)

/-- Source: Portaria 230/2014 [decreto] art. 19 n.º 2, n.º 3, n.º 5, n.º 7 (vigor 2018-11-27). Means and last-instalment rules apply only outside simplified costs. -/
def requestOk (simplified : Bool) (m : PayMeans) (bankStatement isLast : Bool) (lastAmount totalEligible : Cents) : Bool :=
  simplified || (meansAccepted m bankStatement && (!isLast || lastInstalmentOk lastAmount totalEligible))

inductive Establishment | industrialLicensing | commercial | other
  deriving DecidableEq, Repr

/-- Source: Portaria 230/2014 [decreto] art. 19 n.º 8, n.º 9 (vigor 2018-11-27). Conditions for the last payment: updated exploration title for livestock installations (3.2.1); licence by establishment type (3.3.1). -/
def lastPaymentAllowed (op : Op) (livestock explorationTitle : Bool) (e : Establishment)
    (industrialLicence useLicence sanitaryLicence : Bool) : Bool :=
  match op with
  | .farm => !livestock || explorationTitle
  | .agrifood =>
    match e with
    | .industrialLicensing => industrialLicence
    | .commercial => useLicence || sanitaryLicence
    | .other => useLicence

/-- Reading A of art. 19 n.º 5 (payment ≥ 20 % of total eligible expense) cannot be met when the payment is a share
`level` < 20 % of the eligible expense. -/
theorem lastInstalment_readingA_unreachable (pay elig : Cents) (level : Rate)
    (he : 0 < elig) (hl : level < 20000) (hp : pay * 100000 ≤ level * elig) :
    lastInstalmentOk pay elig = false := by
  unfold Cents Rate at *
  have : level * elig < 20000 * elig := Int.mul_lt_mul_of_pos_right hl he
  simp [lastInstalmentOk]; omega

end Law.Acts.Portaria_230_2014.P007
