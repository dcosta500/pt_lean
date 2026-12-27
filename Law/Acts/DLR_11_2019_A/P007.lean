import Law.Common
import Law.Prazos.Counting

/-!
# DLR 11/2019/A — Azores "Casa Renovada, Casa Habitada" housing-rehabilitation support, batch 007

## Articles formalized ([decreto])
5 (definitions: Rmb = annual income / 14, disability ≥ 60 %, taxa de esforço), 10 (contract within 90 days),
12 (access requirements: owner / co-owner / usufructuary tracks, n.º 4 assimilation, income ceiling of Tabela I),
13 (building eligibility, ≥ 30 years), 15 (VLRMB formula, repayment capped by taxa de esforço),
16 (majorações: age 18–35 / 37, a) and c) not cumulative), 17 (obligations, 6 / 12-month works deadlines),
18 (sanctions, 5-year and permanent bars, double / +50 % refund), 19 (10-year ónus, release price double / +50 %),
21 (30 % restitution after the ónus), 24 (rental-track eligibility, ≤ 120-month payback),
25 (12-month use of the support, ≤ 120-month repayment in rent-sized instalments, conservation costs added),
27 (rental-track obligations, 90-day start, rent ≤ renda condicionada), 28 (rental-track sanctions).

## Data taken from outside the batch (read from the DB in this session)
* Tabela I of the [anexo] (coefficients per household size) — `tabelaICoef`.
* Art. 26 n.º 1–2 (ónus in chapter III lasts as long as the reimbursement; arts. 19–20 apply with adaptations) —
  used only to justify reading art. 28 n.º 2 c) against the reimbursement term.
* Tabela II (limits of the support classes) is "ver documento original" in the DB: the class is an input.

## Modelling choices and readings
* «Há mais de cinco anos» (art. 12 n.º 2 a)) is read from date to date (DL 47344/1966 [anexo]
  art. 279 c)): from the day after the one on which the five years end. It is measured on `today`.
* Money in integer cents; IAS, the arrendamento-apoiado effort-rate limit and every "valor a definir em diploma
  regulamentar" are parameters. Tabela I coefficients are kept in hundredths (2,98 = 298), so the VLRMB is
  compared exactly in units of 1/100 cent.
* Rmb (art. 5 v)) = annual income / 14; we compare `annual ≤ 14 × ceiling` to avoid rounding.
* Except art. 12 n.º 2 a), elapsed periods are Nat inputs (days or months, as the article states
  them), counted from the trigger the article names.
* Boundaries the text leaves open: art. 19 n.º 3 "antes do decurso de 50 %" / "após o decurso de 50 %" and
  art. 18 n.º 1 h) "nos primeiros cinco anos" / "após os cinco anos" do not say which side the exact midpoint
  falls on; we put the midpoint in the cheaper (+50 %) branch. Same for art. 28 n.º 4.
* Art. 16 n.º 1 b): both members 18–35, or one of them up to 37 (and at least 18) with the other 18–35.
* "+50 %" and "+10 %" are computed with floor division to the cent (the statute does not round).

## Findings
Both depend on the reading.
* `nonResidence_after_onus_costs_more_than_sale` — art. 18 n.º 1 h) ii) applies when the house stops
  being a permanent home «após os cinco anos», and no article says until when that duty lasts. If it
  outlives the ten-year ónus (art. 19 n.º 1), keeping the house but not living in it in year 15
  costs 150 % of the support, while selling it costs 30 % (art. 21 n.º 1). If it ends with the ónus,
  nothing is due for not living there after ten years, and the defect disappears.
  `nonResidenceRefund` encodes the first reading.
* `conservation_can_exceed_repayment_cap` — art. 25 n.º 3 adds conservation works to the
  «investimento inicial» while n.º 2 fixes both the instalment (= renda condicionada) and the
  maximum term (120 months). If that term also binds the works, an operation eligible under art. 24
  n.º 2 b) can end up with a balance that cannot be repaid within it, and the act says nothing about
  the rest. If the 120 months bind only the initial investment, the works can be repaid after them
  and no balance is left without a rule. `repayableWithinTerm` encodes the first reading.

## Notes (not findings)
* Art. 12 n.º 5 e) and art. 15 n.º 4 state the same formula (`vlrmb`): the income ceiling for access equals the
  VLRMB; Tabela II classes cannot be checked.
* Art. 12 n.º 6 speaks of the "áreas" and "loteamento" of the buildings "referidos na alínea c)" (urban
  buildings), wording that fits al. d) (rustic land); the cap is a regulatory value either way.
* Art. 17 n.º 1 i) is excluded from the 5-year bar of art. 18 n.º 3, but by art. 17 n.º 3 its omission counts as
  false declarations and triggers the permanent bar of art. 18 n.º 4 (`omission_i_permanent_bar`).
* Art. 28 n.º 2 says "para além do previsto no n.º 4", but n.º 4 is about unilateral termination of the lease;
  chapter III has no permanent bar for false declarations, only the 5-year bar of n.º 5
  (`false_declaration_bar_chapters_differ`). Read literally the reference adds nothing.
* Art. 27 n.º 1 c) cites the preference pact of art. 21 n.º 2 (chapter II); art. 26 n.º 2 extends the chapter II
  ónus rules to chapter III, so the reference works with adaptations.
* Art. 5: definitions other than v), p), bb) are classificatory and have nothing to compute.

## Left out
Art. 29 is triaged: duty of the Government to regulate within 90 days, with no trigger and no
consequence stated.
-/

namespace Law.Acts.DLR_11_2019_A.P007

open Law

/-! ## Art. 5 — definitions -/

/-- Source: DLR 11/2019/A [decreto] art. 5 v) (vigor 1900-01-01). Rmb: household gross income of the previous calendar year divided by 14 (exact test `annual ≤ 14·x`). -/
def rmbAtMost (annualIncome x : Cents) : Bool := decide (annualIncome ≤ 14 * x)

/-- Source: DLR 11/2019/A [decreto] art. 5 p) (vigor 1900-01-01). Pessoa com deficiência: proven permanent incapacity ≥ 60 %. -/
def isPessoaComDeficiencia (incapacityPct : Nat) (proven : Bool) : Bool :=
  proven && decide (60 ≤ incapacityPct)

/-- Source: DLR 11/2019/A [decreto] art. 5 bb) (vigor 1900-01-01). Taxa de esforço ≤ limit (milli-percent): (bank loans for the house + charges under this act) / Rmb, with Rmb = annual/14. -/
def taxaEsforcoWithin (loanCharges supportCharges annualIncome : Cents) (limit : Rate) : Bool :=
  decide ((loanCharges + supportCharges) * 14 * 100000 ≤ limit * annualIncome)

/-! ## Art. 10 — contract -/

/-- Source: DLR 11/2019/A [decreto] art. 10 (vigor 1900-01-01). The support contract must be formalized within 90 days of the communication of approval. -/
def contractInTime (daysSinceApprovalNotice : Nat) : Bool := daysSinceApprovalNotice ≤ 90

/-! ## Tabela I and VLRMB -/

/-- Source: DLR 11/2019/A [anexo] art. Anexo (vigor 1900-01-01). Tabela I: correction coefficient (hundredths) by household size; 7 or more = 0,84. -/
def tabelaICoef : Nat → Nat
  | 0 => 0
  | 1 => 298
  | 2 => 218
  | 3 => 164
  | 4 => 129
  | 5 => 107
  | 6 => 91
  | _ => 84

/-- Source: DLR 11/2019/A [decreto] art. 15 n.º 4 (vigor 1900-01-01). VLRMB = n.º elementos × coeficiente (Tabela I) × IAS, in units of 1/100 cent. -/
def vlrmbHundredths (n : Nat) (ias : Cents) : Int := (n : Int) * (tabelaICoef n : Int) * ias

/-- Source: DLR 11/2019/A [decreto] art. 12 n.º 5 e) (vigor 1900-01-01). Income ceiling for access: Rmb ≤ Tabela I coefficient × IAS × household size (exact, Rmb = annual/14). -/
def incomeWithinCeiling (annualIncome : Cents) (n : Nat) (ias : Cents) : Bool :=
  decide (annualIncome * 100 ≤ 14 * vlrmbHundredths n ias)

/-- The household multiple n × coefficient (hundredths) strictly increases with household size. -/
theorem vlrmb_multiple_increasing :
    ∀ n, n < 30 → 1 ≤ n → n * tabelaICoef n < (n + 1) * tabelaICoef (n + 1) := by decide

theorem vlrmb_multiple_increasing_large (n : Nat) (h : 7 ≤ n) :
    n * tabelaICoef n < (n + 1) * tabelaICoef (n + 1) := by
  have h1 : tabelaICoef n = 84 := by
    match n, h with
    | k + 7, _ => simp [tabelaICoef]
  have h2 : tabelaICoef (n + 1) = 84 := by
    match n, h with
    | k + 7, _ => simp [tabelaICoef]
  rw [h1, h2]; omega

/-! ## Art. 12 — access requirements (chapter II) -/

/-- How the applicant holds the house (art. 12 n.º 1–2). -/
inductive Tenure | owner | coOwner | usufruct
  deriving DecidableEq, Repr

structure Applicant where
  tenure : Tenure
  /-- months the house has been the household's habitação própria permanente (n.º 1) -/
  monthsPermanentHome : Nat
  /-- applicant resides permanently in the house (n.º 2 opening) -/
  residesPermanently : Bool
  householdResidesSince : Date -- n.º 2 a): a member lives there without a break since this day
  today : Date
  /-- usufruct / use / habitation title: proven, months since constitution, lifelong (n.º 2 b)) -/
  titleProven : Bool
  monthsSinceTitle : Nat
  titleLifelong : Bool
  /-- all co-owners belong to the household (n.º 4) -/
  allCoOwnersInHousehold : Bool
  /-- income falls in the lowest support class of Tabela II (missing from the DB) (n.º 3 a)) -/
  lowestClass : Bool
  /-- authorization of the other co-owners / of the owner joined (n.º 3 b), c)) -/
  authorizationJoined : Bool
  /-- n.º 5 a) -/
  taxAndSocialSecurityRegular : Bool
  /-- n.º 5 b): household already supported by a regional own-housing support, and whether a cumulable
      exceptional regime covers it -/
  previouslySupported : Bool
  exceptionalCumulable : Bool
  /-- n.º 5 c): owns another urban building not covered by exceptions i)–iv) -/
  otherUrbanNotExcepted : Bool
  /-- n.º 5 d): rustic area, cap (regulatory), and whether the land can be subdivided -/
  rusticArea : Nat
  rusticCap : Nat
  rusticLoteavel : Bool
  /-- n.º 5 e) -/
  annualIncome : Cents
  householdSize : Nat
  ias : Cents
  /-- n.º 6 and n.º 7 (regulatory caps) -/
  n6AreaWithinCap : Bool
  movableAssets : Cents
  movableCap : Cents
  /-- n.º 8 -/
  suppliedEvidence : Bool

/-- Source: DLR 11/2019/A [decreto] art. 12 n.º 4 (vigor 1900-01-01). Co-owners whose consortes all belong to the household are treated as owners. -/
def effectiveTenure (a : Applicant) : Tenure :=
  if a.tenure = .coOwner ∧ a.allCoOwnersInHousehold then .owner else a.tenure

/-- Source: DLR 11/2019/A [decreto] art. 12 n.º 1 (vigor 1900-01-01). Owner track: house is the permanent home for at least one year. Source: DLR 11/2019/A [decreto] art. 12 n.º 2 (vigor 1900-01-01). Co-owners: a household member lived there > 5 years; usufructuaries etc.: proven lifelong title ≥ 5 years; both residing permanently. Source: DLR 11/2019/A [decreto] art. 12 n.º 3 (vigor 1900-01-01). Those tracks also need the lowest class and the authorization. -/
def tenureOk (a : Applicant) : Bool :=
  match effectiveTenure a with
  | .owner => decide (12 ≤ a.monthsPermanentHome)
  | .coOwner => a.residesPermanently
      && decide (Law.Prazos.addMonths a.householdResidesSince 60 < a.today)
      && a.lowestClass && a.authorizationJoined
  | .usufruct => a.residesPermanently && a.titleProven && decide (60 ≤ a.monthsSinceTitle)
      && a.titleLifelong && a.lowestClass && a.authorizationJoined

/-- Source: DLR 11/2019/A [decreto] art. 12 n.º 5 (vigor 1900-01-01). Cumulative requirements a)–e), plus n.º 6–8 (regulatory caps, evidence on pain of exclusion). -/
def eligible12 (a : Applicant) : Bool :=
  tenureOk a && a.taxAndSocialSecurityRegular
    && (!a.previouslySupported || a.exceptionalCumulable)
    && !a.otherUrbanNotExcepted
    && (a.rusticLoteavel || decide (a.rusticArea ≤ a.rusticCap))
    && incomeWithinCeiling a.annualIncome a.householdSize a.ias
    && a.n6AreaWithinCap && decide (a.movableAssets ≤ a.movableCap) && a.suppliedEvidence

/-- n.º 4 matters: with identical facts (2 years of residence, not in the lowest class, no authorization),
a co-owner whose consortes are all in the household passes the tenure test, an ordinary co-owner fails. -/
theorem n4_assimilation_matters (a : Applicant) (hc : a.tenure = .coOwner)
    (hm : a.monthsPermanentHome = 24) (hl : a.lowestClass = false) :
    tenureOk { a with allCoOwnersInHousehold := true } = true ∧
    tenureOk { a with allCoOwnersInHousehold := false } = false := by
  simp [tenureOk, effectiveTenure, hc, hm, hl]

/-- There since 10 January 2020: more than five years from 11 January 2025 on. -/
example (a : Applicant) :
    let b := { a with
      tenure := .coOwner, allCoOwnersInHousehold := false, residesPermanently := true,
      lowestClass := true, authorizationJoined := true, householdResidesSince := ⟨2020, 1, 10⟩ }
    tenureOk { b with today := ⟨2025, 1, 10⟩ } = false ∧
      tenureOk { b with today := ⟨2025, 1, 11⟩ } = true := by
  simp [tenureOk, effectiveTenure]
  decide

/-! ## Art. 13 — eligible buildings (chapter II) -/

/-- Source: DLR 11/2019/A [decreto] art. 13 (vigor 1900-01-01). At decision date: legally existing, completed ≥ 30 years ago, exclusive permanent home after works, no prior public rehabilitation support, no seizure, not in a risk zone. -/
def building13Eligible (legallyExisting : Bool) (yearsSinceCompletion : Nat) (exclusivePermanentHome
    priorPublicSupport seized riskZone : Bool) : Bool :=
  legallyExisting && decide (30 ≤ yearsSinceCompletion) && exclusivePermanentHome
    && !priorPublicSupport && !seized && !riskZone

/-! ## Art. 15 — financial support -/

/-- Source: DLR 11/2019/A [decreto] art. 15 n.º 2 (vigor 1900-01-01). Monthly repayment allowed only if, with the proven housing loans (n.º 3), the taxa de esforço stays within the arrendamento-apoiado limit. -/
def repaymentAllowed (monthlyRepayment loanCharges annualIncome : Cents) (limit : Rate) : Bool :=
  taxaEsforcoWithin loanCharges monthlyRepayment annualIncome limit

/-- Source: DLR 11/2019/A [decreto] art. 15 n.º 5 (vigor 1900-01-01). Support class = Tabela II applied to the VLRMB; Tabela II is missing ("ver documento original"), so it is a parameter. -/
def supportClass (tabelaII : Cents → Int → Nat) (annualIncome : Cents) (n : Nat) (ias : Cents) : Nat :=
  tabelaII annualIncome (vlrmbHundredths n ias)

/-- Art. 12 n.º 5 e) and art. 15 n.º 4 use the same quantity: the access ceiling is the VLRMB itself. -/
theorem ceiling_is_vlrmb (y : Cents) (n : Nat) (ias : Cents) :
    incomeWithinCeiling y n ias = decide (y * 100 ≤ 14 * vlrmbHundredths n ias) := rfl

/-! ## Art. 16 — majorações -/

/-- Source: DLR 11/2019/A [decreto] art. 16 n.º 1 b) (vigor 1900-01-01). Young household: single person 18–35; couple both 18–35, or one up to 37 with the other 18–35. -/
def youngHousehold : List Nat → Bool
  | [a] => decide (18 ≤ a ∧ a ≤ 35)
  | [a, b] => decide (18 ≤ a ∧ 18 ≤ b ∧ ((a ≤ 35 ∧ b ≤ 35) ∨ (a ≤ 37 ∧ b ≤ 35) ∨ (a ≤ 35 ∧ b ≤ 37)))
  | _ => false

/-- Grounds of art. 16 n.º 1. -/
structure MajoracaoGrounds where
  /-- a) disabled persons, elderly, or ≥ 3 descendants/dependants -/
  a : Bool
  /-- b) young household (`youngHousehold`) -/
  b : Bool
  /-- c) informal carers -/
  c : Bool
  /-- d) single-parent household -/
  d : Bool
  /-- e) house on Santa Maria, Graciosa, São Jorge, Flores or Corvo -/
  e : Bool

/-- Island list of art. 16 n.º 1 e). -/
inductive Island | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr

/-- Source: DLR 11/2019/A [decreto] art. 16 n.º 1 e) (vigor 1900-01-01). Islands entitled to the territorial majoração. -/
def islandMajoracao (i : Island) : Bool :=
  i = .santaMaria || i = .graciosa || i = .saoJorge || i = .flores || i = .corvo

/-- Source: DLR 11/2019/A [decreto] art. 16 n.º 1 a) (vigor 1900-01-01). Ground a): disabled member, elderly member, or 3+ descendants or dependants. -/
def groundA (disabled elderly : Bool) (descendantsOrDependants : Nat) : Bool :=
  disabled || elderly || decide (3 ≤ descendantsOrDependants)

/-- Source: DLR 11/2019/A [decreto] art. 16 n.º 3 (vigor 1900-01-01). Majorações of a) and c) are not cumulative: total = sum of applicable amounts (fixed by regulation, n.º 2), counting only the larger of a)/c). -/
def majoracaoTotal (g : MajoracaoGrounds) (va vb vc vd ve : Cents) : Cents :=
  (if g.a && g.c then max va vc else (if g.a then va else 0) + (if g.c then vc else 0))
    + (if g.b then vb else 0) + (if g.d then vd else 0) + (if g.e then ve else 0)

theorem young_couple_36_36_excluded : youngHousehold [36, 36] = false := by decide
theorem young_couple_37_35_included : youngHousehold [37, 35] = true := by decide
theorem young_single_36_excluded : youngHousehold [36] = false := by decide

/-- With a) and c) both present the total never reaches the sum va + vc (for positive amounts). -/
theorem a_c_not_cumulative (g : MajoracaoGrounds) (va vb vc vd ve : Cents) (ha : g.a = true)
    (hc : g.c = true) (pa : 0 < va) (pc : 0 < vc) :
    majoracaoTotal g va vb vc vd ve <
      va + vc + (if g.b then vb else 0) + (if g.d then vd else 0) + (if g.e then ve else 0) := by
  simp only [majoracaoTotal, ha, hc, Bool.and_self, if_true]
  unfold Cents at *
  have : max va vc < va + vc := by
    rw [Int.max_def]; split <;> omega
  omega

/-! ## Arts. 17–18 — obligations and sanctions (chapter II) -/

/-- Obligations of art. 17 n.º 1 a)–i). -/
inductive Obl17 | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

/-- Source: DLR 11/2019/A [decreto] art. 17 n.º 1 b) (vigor 1900-01-01). Works must start within 6 months of notice of approval, unless prevented for reasons not attributable to the promoter. -/
def startInTime (monthsSinceApproval : Nat) (started notAttributable : Bool) : Bool :=
  notAttributable || (started && decide (monthsSinceApproval ≤ 6))

/-- Source: DLR 11/2019/A [decreto] art. 17 n.º 1 c) (vigor 1900-01-01). Works must be completed within 12 months of their start, unless prevented for reasons not attributable to the promoter. -/
def completeInTime (monthsSinceStart : Nat) (completed notAttributable : Bool) : Bool :=
  notAttributable || (completed && decide (monthsSinceStart ≤ 12))

/-- Consequences named by art. 18. -/
inductive Consequence18
  | suspendSupport          -- a)
  | rightPrescribed         -- b)
  | ceaseAndRefundAll       -- c)
  | ceaseAndRefundUnexecuted -- d) (unless technically justified)
  | loseRightAndReturn      -- e)
  | suspendAndRefund110     -- f)
  | insuranceSanction       -- g)
  | falseDeclaration        -- art. 17 n.º 3: omission of i) = false declarations
  deriving DecidableEq, Repr

/-- Source: DLR 11/2019/A [decreto] art. 18 n.º 1 (vigor 1900-01-01). Consequence of breaching each obligation of art. 17 n.º 1, none in case of justo impedimento or force majeure; d) is excused when technically justified. Source: DLR 11/2019/A [decreto] art. 17 n.º 3 (vigor 1900-01-01). Omitting the communication of i) equals false declarations. -/
def consequence18 (o : Obl17) (justoImpedimento technicallyJustified : Bool) : Option Consequence18 :=
  if justoImpedimento then none else
  match o with
  | .a => some .suspendSupport
  | .b => some .rightPrescribed
  | .c => some .ceaseAndRefundAll
  | .d => if technicallyJustified then none else some .ceaseAndRefundUnexecuted
  | .e => some .loseRightAndReturn
  | .f | .g => some .suspendAndRefund110
  | .h => some .insuranceSanction
  | .i => some .falseDeclaration

/-- Source: DLR 11/2019/A [decreto] art. 18 n.º 1 f) ii) (vigor 1900-01-01). Refund of advanced amounts in the measure of the breach, plus 10 %. -/
def refundPlus10 (breachedAdvance : Cents) : Cents := breachedAdvance + breachedAdvance / 10

/-- Source: DLR 11/2019/A [decreto] art. 18 n.º 1 h) (vigor 1900-01-01). Non-use as permanent home (art. 13 b)): double the support not yet repaid within the first five years, +50 % afterwards (no end date). -/
def nonResidenceRefund (support : Cents) (monthsSinceSupport : Nat) : Cents :=
  if monthsSinceSupport < 60 then 2 * support else support + support / 2

/-- Bar on new housing-support applications, in years, or permanent. -/
inductive Bar | noBar | years (n : Nat) | permanent
  deriving DecidableEq, Repr

/-- Source: DLR 11/2019/A [decreto] art. 18 n.º 3 (vigor 1900-01-01). Breach of any art. 17 obligation except n.º 1 i) bars applications for 5 years. Source: DLR 11/2019/A [decreto] art. 18 n.º 4 (vigor 1900-01-01). False declarations bar them permanently. -/
def bar18 (o : Obl17) (justoImpedimento : Bool) : Bar :=
  match consequence18 o justoImpedimento false with
  | some .falseDeclaration => .permanent
  | some _ => .years 5
  | none => .noBar

/-- Excluding i) from the 5-year bar does not soften it: via art. 17 n.º 3 the bar becomes permanent. -/
theorem omission_i_permanent_bar : bar18 .i false = .permanent := rfl

/-- Source: DLR 11/2019/A [decreto] art. 18 n.º 2 (vigor 1900-01-01). Culpable false declarations: exclusion at instruction, extinction of the right between decision and payment, refund as in n.º 1 h) after payment. -/
inductive Phase | instruction | decided | paid
  deriving DecidableEq, Repr

inductive FalseDeclOutcome | excluded | rightExtinguished | refund (amount : Cents)
  deriving DecidableEq, Repr

/-- Source: DLR 11/2019/A [decreto] art. 18 n.º 2 (vigor 1900-01-01). Outcome of culpable false declarations by phase. -/
def falseDecl18 (p : Phase) (support : Cents) (monthsSinceSupport : Nat) : FalseDeclOutcome :=
  match p with
  | .instruction => .excluded
  | .decided => .rightExtinguished
  | .paid => .refund (nonResidenceRefund support monthsSinceSupport)

/-! ## Arts. 19 and 21 — ónus de inalienabilidade -/

/-- Source: DLR 11/2019/A [decreto] art. 19 n.º 1 (vigor 1900-01-01). Ónus of 10 years (120 months) from completion of works. -/
def onusMonths19 : Nat := 120

/-- Source: DLR 11/2019/A [decreto] art. 19 n.º 3 (vigor 1900-01-01). Price of lifting the ónus to sell before its term: double the unrepaid support before 50 % of the term, +50 % after; the ónus term is a parameter (art. 26 n.º 2 adaptation). -/
def releasePrice (onusTerm : Nat) (support : Cents) (monthsSinceStart : Nat) : Cents :=
  if 2 * monthsSinceStart < onusTerm then 2 * support else support + support / 2

/-- Source: DLR 11/2019/A [decreto] art. 21 n.º 1 (vigor 1900-01-01). Sale after the ónus: restitution of 30 % of the non-reimbursable support (as updated by portaria). Source: DLR 11/2019/A [decreto] art. 19 n.º 1 (vigor 1900-01-01). Before 120 months the release price of art. 19 n.º 3 applies. -/
def saleCost (support : Cents) (updatedNonReimbursable : Cents) (monthsSinceCompletion : Nat) : Cents :=
  if monthsSinceCompletion < onusMonths19 then releasePrice onusMonths19 support monthsSinceCompletion
  else updatedNonReimbursable * 30 / 100

/-- Art. 18 n.º 1 h) and art. 19 n.º 3 agree inside the ten-year ónus (same 5-year switch). -/
theorem refund_schedules_agree (s : Cents) (t : Nat) (h : t < 120) :
    nonResidenceRefund s t = releasePrice onusMonths19 s t := by
  simp only [nonResidenceRefund, releasePrice, onusMonths19]
  by_cases h1 : t < 60
  · rw [if_pos h1, if_pos (by omega)]
  · rw [if_neg h1, if_neg (by omega)]

/-- Cliff at the end of the ónus: selling one month earlier costs 150 % instead of 30 %. -/
theorem sale_cliff_at_120 (s : Cents) (hs : 0 < s) :
    saleCost s s 119 = s + s / 2 ∧ saleCost s s 120 = s * 30 / 100 ∧ saleCost s s 120 < saleCost s s 119 := by
  refine ⟨rfl, rfl, ?_⟩
  show s * 30 / 100 < s + s / 2
  unfold Cents at *
  omega

/-- FINDING (depends on the reading): if the duty to live in the house outlives the ónus, after ten
years not living in it costs 150 % while selling it costs 30 % (same base). If the duty ends with
the ónus, nothing is due and there is no such gap. -/
theorem nonResidence_after_onus_costs_more_than_sale (s : Cents) (t : Nat) (hs : 0 < s) (ht : 120 ≤ t) :
    saleCost s s t < nonResidenceRefund s t := by
  have h1 : ¬ t < 120 := by omega
  have h2 : ¬ t < 60 := by omega
  simp only [saleCost, nonResidenceRefund, onusMonths19, h1, h2, if_false]
  unfold Cents at *
  omega

/-! ## Arts. 24–25 — rental track (chapter III) -/

/-- Months needed to repay `investment` with instalments equal to the monthly renda condicionada (art. 25 n.º 2 b)). -/
def paybackMonths (investment renda : Nat) : Nat := (investment + renda - 1) / renda

/-- Source: DLR 11/2019/A [decreto] art. 24 n.º 1 (vigor 1900-01-01). Building conditions at decision date: no prior public support, leased under renda condicionada/apoiada, no seizure, not in a risk zone. Source: DLR 11/2019/A [decreto] art. 24 n.º 2 (vigor 1900-01-01). Ineligible if the Region has no interest in leasing or the payback period exceeds 120 months. -/
def eligible24 (priorPublicSupport leasedConditioned seized riskZone regionInterested : Bool)
    (investment renda : Nat) : Bool :=
  !priorPublicSupport && leasedConditioned && !seized && !riskZone && regionInterested
    && decide (0 < renda) && decide (paybackMonths investment renda ≤ 120)

theorem payback_le_iff (inv r : Nat) (hr : 0 < r) : paybackMonths inv r ≤ 120 ↔ inv ≤ 120 * r := by
  unfold paybackMonths
  constructor
  · intro h
    have := Nat.lt_mul_div_succ (inv + r - 1) hr
    have h2 : r * ((inv + r - 1) / r) ≤ r * 120 := Nat.mul_le_mul_left r h
    have h3 := Nat.div_mul_le_self (inv + r - 1) r
    rw [Nat.mul_comm] at h2
    have h4 := Nat.div_add_mod (inv + r - 1) r
    have h5 := Nat.mod_lt (inv + r - 1) hr
    rw [Nat.mul_comm] at h4
    have : r * ((inv + r - 1) / r) = (inv + r - 1) / r * r := Nat.mul_comm _ _
    omega
  · intro h
    apply (Nat.div_le_iff_le_mul_add_pred hr).2
    rw [Nat.mul_comm]
    omega

/-- Source: DLR 11/2019/A [decreto] art. 25 n.º 1 b) (vigor 1900-01-01). The support may be used for 12 months from the first instalment, extendable on grounds accepted by the department. -/
def useWithinPeriod (monthsSinceFirstInstalment : Nat) (extensionAccepted : Bool) : Bool :=
  extensionAccepted || decide (monthsSinceFirstInstalment ≤ 12)

/-- Source: DLR 11/2019/A [decreto] art. 25 n.º 2 (vigor 1900-01-01). Repayment term set by the lease, ≤ 120 months from the start of use under renda condicionada, in monthly instalments equal to that rent. Source: DLR 11/2019/A [decreto] art. 25 n.º 3 (vigor 1900-01-01). Conservation works paid by the Region are added to the initial investment. -/
def repayableWithinTerm (investment conservation renda contractTerm : Nat) : Bool :=
  decide (contractTerm ≤ 120) && decide (investment + conservation ≤ contractTerm * renda)

/-- FINDING (depends on the reading): if the 120 months also bind the conservation costs added by
art. 25 n.º 3, an operation that passes the payback test of art. 24 n.º 2 b) can owe more than 120
rent-sized instalments can pay, with no rule for the rest. If they bind only the initial investment,
the works can be repaid after them. -/
theorem conservation_can_exceed_repayment_cap :
    eligible24 false true false false true 120000 1000 = true ∧
    ∀ term, repayableWithinTerm 120000 1 1000 term = false := by
  refine ⟨by decide, fun term => ?_⟩
  simp only [repayableWithinTerm, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  by_cases h : term ≤ 120
  · right; have : term * 1000 ≤ 120000 := by omega
    omega
  · left; exact h

/-! ## Arts. 27–28 — rental-track obligations and sanctions -/

/-- Source: DLR 11/2019/A [decreto] art. 27 n.º 1 a) (vigor 1900-01-01). Works must start within 90 days of signing the support contract. -/
def rentalStartInTime (daysSinceSignature : Nat) (started : Bool) : Bool :=
  started && decide (daysSinceSignature ≤ 90)

/-- Source: DLR 11/2019/A [decreto] art. 27 n.º 1 h) (vigor 1900-01-01). Lease to the Region up to the art. 25 n.º 2 a) term, rent not above the renda condicionada. -/
def rentOk (rent rendaCondicionada : Cents) (leaseMonths : Nat) : Bool :=
  decide (rent ≤ rendaCondicionada) && decide (leaseMonths ≤ 120)

/-- Obligations of art. 27 n.º 1 a)–h). -/
inductive Obl27 | a | b | c | d | e | f | g | h
  deriving DecidableEq, Repr

inductive Consequence28
  | rightPrescribed | ceaseAndRefundAll | suspendSupport | loseRightAndReturn | suspendAndRefund110
  | falseDeclaration | none
  deriving DecidableEq, Repr

/-- Source: DLR 11/2019/A [decreto] art. 28 n.º 1 (vigor 1900-01-01). Consequences of breaching art. 27 n.º 1 a)–f) (none for justo impedimento / force majeure). Source: DLR 11/2019/A [decreto] art. 27 n.º 2 (vigor 1900-01-01). Omitting the g) communication equals false declarations. -/
def consequence28 (o : Obl27) (justoImpedimento : Bool) : Consequence28 :=
  if justoImpedimento then .none else
  match o with
  | .a => .rightPrescribed
  | .b => .ceaseAndRefundAll
  | .c => .suspendSupport
  | .d => .loseRightAndReturn
  | .e | .f => .suspendAndRefund110
  | .g => .falseDeclaration
  | .h => .none

/-- Source: DLR 11/2019/A [decreto] art. 28 n.º 4 (vigor 1900-01-01). Unilateral termination of the lease by the promoter before the term: double the unrepaid support before 50 % of the term, +50 % after. Source: DLR 11/2019/A [decreto] art. 28 n.º 2 c) (vigor 1900-01-01). The same art. 19 n.º 3 schedule applies to false declarations after payment. -/
def terminationRefund (term : Nat) (support : Cents) (monthsElapsed : Nat) : Cents :=
  releasePrice term support monthsElapsed

/-- Source: DLR 11/2019/A [decreto] art. 28 n.º 3 (vigor 1900-01-01). Unjustified no-show at the lease signing = withdrawal and full refund of the support. -/
def noShowRefund (justified : Bool) (support : Cents) : Cents := if justified then 0 else support

/-- Source: DLR 11/2019/A [decreto] art. 28 n.º 5 (vigor 1900-01-01). Any sanction of art. 28 bars the promoter from housing-support programmes for 5 years. -/
def bar28 (sanctioned : Bool) : Bar := if sanctioned then .years 5 else .noBar

/-- Note: false declarations bar a chapter II applicant permanently (art. 18 n.º 4), a chapter III promoter for
5 years only (art. 28 n.º 5). -/
theorem false_declaration_bar_chapters_differ :
    bar18 .i false = .permanent ∧ bar28 (consequence28 .g false ≠ .none) = .years 5 := by decide

end Law.Acts.DLR_11_2019_A.P007
