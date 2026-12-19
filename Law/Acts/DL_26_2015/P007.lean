import Law.Common
import Law.Prazos.Counting
import Law.Insolvencia.CIRE

/-!
# DL 26/2015 (SIREVE, republished DL 178/2012 in the anexo; transitional rule in the decreto), batch 007

## Articles formalized
* decreto art. 8 (transitional rule: platform within 4 months, requirement of art. 2.º-A n.º 1 of DL 178/2012
  binding only after implementation, CSC amendments only for later issues).
* anexo art. 2 (eligibility: three financial indicators over the last 3 — or 2 — complete exercises, positive
  evaluation per indicator and global evaluation; notion of empresa), art. 3 (contents of the request: creditors
  with ≥ ⅓ of the debts, IES, balancete ≤ 3 months old, 5-year projections), art. 6 (despacho in 15 days:
  refusal / invitation / acceptance, 10 days to complete, 12 days to decide), art. 8 (10 days to answer IAPMEI),
  art. 9 (mandatory participation of Fazenda Pública and Segurança Social, debt included in the plan, new debts),
  art. 11 (stay of actions, its cessation per creditor, 2-year survival of guarantees, 60 days for the
  position), art. 12 (approval majorities, sharing of costs), art. 14 (resolution after 30 days, cessation
  after 90 days), art. 15 (3 months + one extension of 1 month), art. 17 (2-year bar on a new request),
  art. 18 (obstacles; pending insolvency; PER), art. 19 (> ⅔ written approval to ask for homologation),
  art. 20 (hearing periods ≤ 10 days, continuous periods, transfer of an end on a non-business day).

## Modelling choices and readings
* Days are `Date.toDays` numbers. Art. 20 n.º 2: periods are continuous and are not suspended in judicial
  holidays; n.º 3: an end on Saturday, Sunday or holiday moves to the next business day (`endOf`, using
  `Law.Prazos.roll` and the calendar's `biz`). The day of the triggering event is excluded (CC 279 b), applied by
  default; art. 20 says nothing about it). Month periods use CC 279 c) (`Law.Prazos.addMonths`).
* Art. 2: a ratio a/b is compared sign-aware; a zero denominator makes the ratio undefined and the indicator
  *not* positive (reading). The combinations of n.º 3 b) are indicators × exercises (9 or 6), so "pelo menos
  50 %" is 5 of 9 or 3 of 6. Fewer than two complete exercises: not eligible (the text gives no rule).
* Art. 6: refusal grounds (a)) take precedence over the invitation (b)); after the documents are supplied, n.º 4
  allows only refusal or acceptance.
* Art. 9: "dívida … apurada e existente até à data de aceitação" (n.º 4) against "novas dívidas … que se vençam
  após aceitação" (n.º 6) is read by the date the debt arose (new = arose after acceptance and falls due after it);
  read by due date alone, a pre-existing debt falling due after acceptance would be in both.
* Art. 12 n.º 2 a): «mais de metade dos votos emitidos corresponda a créditos não subordinados» is read
  literally (the non-subordinated share of the votes *cast*, for or against). The alternative (favourable
  non-subordinated votes exceed half of the votes cast) is `aFavourable`. b) «mais de metade destes votos» refers to
  the favourable votes. Tallies reuse `Law.Insolvencia.CIRE.Tally` (`present` is unused).
* Art. 15 n.º 2: "prorrogado … por um período de um mês" is read as one month added to the end of the three months;
  this differs from "four months from acceptance" at month ends (`extension_readings_differ`).
* Art. 17: "pelo prazo de dois anos a contar da data do despacho de aceitação" = 24 months from acceptance.
* decreto art. 8 n.ºs 2 and 4: "após" is read strictly (the day of implementation / entry into force is excluded).
  The entry-into-force date of DL 26/2015 is a parameter.

## Findings
* anexo art. 17 «não cumpram as obrigações decorrentes de acordo celebrado … ficam impedidas, pelo prazo de dois
  anos a contar da data do despacho de aceitação»: the bar runs from acceptance, not from the breach, so a breach of
  the agreement occurring two years or more after acceptance carries no bar at all (`breach_after_two_years_no_bar`).
  Depends on reading the period literally from acceptance.
* anexo art. 11 n.º 3 «instauradas ou a instaurar contra a empresa»: the stay of n.º 2 covers the company and its
  guarantors, but its cessation for a creditor who opts out (or for FP/SS declaring unavailability) only covers
  actions against the company; actions against the guarantors stay barred until extinction, so the guarantor is
  better protected than the debtor (`guarantor_stay_survives_optout`). Depends on the literal scope of n.º 3.
* anexo art. 12 n.º 2 a) «mais de metade dos votos emitidos corresponda a créditos não subordinados»: read
  literally, the plan can be approved although most non-subordinated votes cast are against it (subordinated
  votes carry it), which b) («destes votos») does not allow (`a_literal_overrides_ns_majority`). Depends on the
  literal reading; under `aFavourable` it cannot happen (`aFavourable_ns_majority`).

## Notes (not findings)
* Art. 2: with two exercises n.º 3 a) implies n.º 3 b) (`two_years_b_redundant`); with three they are independent
  (`three_years_independent`). A debt-free company (no interest in any exercise) never meets indicator 2 under the
  zero-denominator reading and is excluded by n.º 3 a) (`no_interest_ineligible`); with no financial debt and a
  negative EBITDA indicator 3 is positive (`i3_no_debt_negative_ebitda`).
* Art. 19's ⅔ threshold implies art. 12 b)'s first limb (`art19_implies_12b_first_limb`).
* decreto art. 8 n.º 2 ties the requirement to the implementation, not to its publication under n.º 3; if the
  platform is late, the requirement stays non-binding past the 4-month deadline (`late_platform_gap`).

## Left out
Contents left to judgment (art. 3 n.º 2 a), b), d), e), g), i) as one flag; art. 3 n.º 6 dispensation;
art. 6 n.ºs 5–6, art. 8 n.º 1 and n.º 2 b), art. 11 n.ºs 1, 4, 5, 7, 8 (ranking stated, not modelled),
art. 12 n.ºs 1, 3, 4, art. 14 n.ºs 3–4, art. 18 n.ºs 4–5, art. 19 n.ºs 1, 3; art. 9 n.º 5 "limite … legalmente
previsto" (outside the text). Art. 6 n.º 1 a) ii) and art. 9 n.º 2 are revoked in the DB text.
-/

namespace Law.Acts.DL_26_2015.P007

open Law Law.Prazos

/-! ## Periods (art. 20) -/

/-- Source: DL 26/2015 [anexo] art. 20 n.º 3 (vigor 1900-01-01). An end on Saturday, Sunday or holiday moves to the
first business day after (`C.biz`); per n.º 2 judicial holidays (`C.fer`) play no role. -/
def endOf (C : Cal) (e : Nat) : Nat := roll C.biz e

/-- Source: DL 26/2015 [anexo] art. 20 n.º 2 (vigor 1900-01-01). A period of `n` days from day `s`, continuous
(Saturdays, Sundays, holidays and judicial holidays included), with the transfer of n.º 3. -/
def dayDeadline (C : Cal) (s n : Nat) : Nat := endOf C (s + n)

/-- Source: DL 26/2015 [anexo] art. 20 n.º 2 (vigor 1900-01-01). A period of `k` months (CC 279 c)), continuous,
with the transfer of n.º 3. -/
def monthDeadline (C : Cal) (s : Date) (k : Nat) : Nat := endOf C (Law.Prazos.addMonths s k).toDays

/-- Source: DL 26/2015 [anexo] art. 20 n.º 1 (vigor 1900-01-01). A period fixed by IAPMEI for hearing the company,
interested parties or other entities is lawful only if it is at most 10 days. -/
def hearingPeriodOk (n : Nat) : Bool := n ≤ 10

theorem dayDeadline_ge (C : Cal) (s n : Nat) : s + n ≤ dayDeadline C s n := roll_ge _ _

/-- Longer periods never end earlier (the transfer of n.º 3 keeps the order). -/
theorem dayDeadline_mono (C : Cal) (s : Nat) {n n' : Nat} (h : n ≤ n') :
    dayDeadline C s n ≤ dayDeadline C s n' := roll_mono _ (by omega)

/-! ## decreto art. 8 — transitional rule -/

/-- Source: DL 26/2015 [decreto] art. 8 n.º 1 (vigor 1900-01-01). IAPMEI must complete the platform of art. 2.º-A of
DL 178/2012 within at most four months after the entry into force of DL 26/2015 (`entry` is a parameter). -/
def platformDeadline (entry : Date) : Date := Law.Prazos.addMonths entry 4

/-- Source: DL 26/2015 [decreto] art. 8 n.º 2 (vigor 1900-01-01). The requirement of art. 2.º-A n.º 1 of DL 178/2012
is mandatory only after the implementation (`implementation = none`: not yet implemented). -/
def art2ARequirementBinding (implementation : Option Date) (d : Date) : Bool :=
  match implementation with
  | none => false
  | some i => decide (i < d)

/-- Source: DL 26/2015 [decreto] art. 8 n.º 4 (vigor 1900-01-01). The CSC amendments apply only to issues of
non-voting preference shares, redeemable preference shares and bonds made after the entry into force. -/
def cscAmendmentsApply (entry issue : Date) : Bool := decide (entry < issue)

/-- If the platform is implemented late, the requirement is still not binding on any day between the 4-month
deadline and the implementation (n.º 2 follows the fact, not the deadline of n.º 1). -/
theorem late_platform_gap (entry i d : Date) (h1 : platformDeadline entry < d) (h2 : d ≤ i) :
    art2ARequirementBinding (some i) d = false ∧ platformDeadline entry < d := by
  refine ⟨?_, h1⟩
  simp only [art2ARequirementBinding, decide_eq_false_iff_not]
  show ¬ (i.key < d.key)
  have : d.key ≤ i.key := h2
  omega

/-! ## anexo art. 2 — eligibility -/

/-- Accounting data of one complete exercise (cents). -/
structure Exercise where
  equity : Int      -- capitais próprios
  assets : Int      -- ativo líquido total
  ebitda : Int      -- resultados antes de depreciações, gastos de financiamento e impostos
  interest : Int    -- juros e gastos similares
  finDebt : Int     -- dívida financeira
  deriving DecidableEq, Repr

/-- `a / b > p / q` (with `q > 0`), sign-aware; undefined (false) when `b = 0`. -/
def ratioGt (a b p q : Int) : Bool :=
  if b > 0 then decide (q * a > p * b) else if b < 0 then decide (q * a < p * b) else false

/-- Source: DL 26/2015 [anexo] art. 2 n.º 2 a) (vigor 1900-01-01). Indicator 1: equity / total net assets > 5 %. -/
def ind1 (e : Exercise) : Bool := ratioGt e.equity e.assets 5 100

/-- Source: DL 26/2015 [anexo] art. 2 n.º 2 b) (vigor 1900-01-01). Indicator 2: EBITDA / interest > 1,3. -/
def ind2 (e : Exercise) : Bool := ratioGt e.ebitda e.interest 13 10

/-- Source: DL 26/2015 [anexo] art. 2 n.º 2 c) (vigor 1900-01-01). Indicator 3: financial debt / EBITDA ≥ 0 and
< 10 (undefined when EBITDA = 0). -/
def ind3 (e : Exercise) : Bool :=
  if e.ebitda > 0 then decide (0 ≤ e.finDebt ∧ e.finDebt < 10 * e.ebitda)
  else if e.ebitda < 0 then decide (e.finDebt ≤ 0 ∧ e.finDebt > 10 * e.ebitda)
  else false

/-- The three evaluations of one exercise. -/
structure Eval where
  i1 : Bool
  i2 : Bool
  i3 : Bool
  deriving DecidableEq, Repr

def Eval.ofExercise (e : Exercise) : Eval := ⟨ind1 e, ind2 e, ind3 e⟩
def Eval.count (v : Eval) : Nat := v.i1.toNat + v.i2.toNat + v.i3.toNat

def positives : List Eval → Nat
  | [] => 0
  | v :: vs => v.count + positives vs

/-- Source: DL 26/2015 [anexo] art. 2 n.º 3 a) (vigor 1900-01-01). Each indicator positive in at least one of the
exercises considered. -/
def eachSomewhere (vs : List Eval) : Bool := vs.any (·.i1) && vs.any (·.i2) && vs.any (·.i3)

/-- Source: DL 26/2015 [anexo] art. 2 n.º 3 b) (vigor 1900-01-01). At least 50 % positive evaluations over all
combinations (3 indicators × number of exercises). -/
def halfPositive (vs : List Eval) : Bool := decide (3 * vs.length ≤ 2 * positives vs)

/-- Source: DL 26/2015 [anexo] art. 2 n.º 3 (vigor 1900-01-01). Global positive evaluation: a) and b) cumulatively. -/
def globalPositive (vs : List Eval) : Bool := eachSomewhere vs && halfPositive vs

/-- Source: DL 26/2015 [anexo] art. 2 n.ºs 1 and 4 (vigor 1900-01-01). Exercises considered: the last three complete
ones, or two when the company has only two complete exercises (`none`: fewer, no rule). -/
def exercisesUsed (complete : Nat) : Option Nat :=
  if 3 ≤ complete then some 3 else if complete = 2 then some 2 else none

inductive Kind | sociedadeComercial | empresarioIndividual | outra
  deriving DecidableEq, Repr

/-- Source: DL 26/2015 [anexo] art. 2 n.º 5 (vigor 1900-01-01). Empresa: only commercial companies and sole traders
with organised accounts. -/
def isEmpresa (k : Kind) (organisedAccounts : Bool) : Bool :=
  match k with
  | .sociedadeComercial => true
  | .empresarioIndividual => organisedAccounts
  | .outra => false

/-- Source: DL 26/2015 [anexo] art. 2 n.ºs 1-5 (vigor 1900-01-01). SIREVE eligibility: an empresa in a difficult
economic situation or imminent insolvency (CIRE; judgment input) with a global positive evaluation over the last
`exercisesUsed` complete exercises (`last`, most recent first, at least that many). -/
def eligible (k : Kind) (organisedAccounts difficultOrImminent : Bool) (complete : Nat)
    (last : List Exercise) : Bool :=
  isEmpresa k organisedAccounts && difficultOrImminent &&
    match exercisesUsed complete with
    | none => false
    | some n => decide (n ≤ last.length) && globalPositive ((last.take n).map Eval.ofExercise)

/-- With two exercises, n.º 3 a) already gives 3 of 6 positive evaluations, so b) never bites. -/
theorem two_years_b_redundant (x y : Eval) (h : eachSomewhere [x, y] = true) :
    halfPositive [x, y] = true := by
  rcases x with ⟨a, b, c⟩; rcases y with ⟨d, e, f⟩
  revert h; cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> decide

/-- With three exercises a) and b) are independent: each indicator positive once (3 of 9) fails b); five positives
with indicator 3 never positive fail a). -/
theorem three_years_independent :
    let one : List Eval := [⟨true, false, false⟩, ⟨false, true, false⟩, ⟨false, false, true⟩]
    let five : List Eval := [⟨true, true, false⟩, ⟨true, true, false⟩, ⟨true, false, false⟩]
    eachSomewhere one = true ∧ halfPositive one = false ∧
      eachSomewhere five = false ∧ halfPositive five = true := by decide

/-- A company with no interest expense in any exercise never has indicator 2 positive, hence fails n.º 3 a)
(zero-denominator reading). -/
theorem no_interest_ineligible (es : List Exercise) (h : ∀ e ∈ es, e.interest = 0) :
    globalPositive (es.map Eval.ofExercise) = false := by
  have h2 : (es.map Eval.ofExercise).any (·.i2) = false := by
    simp only [List.any_eq_false, List.mem_map]
    rintro _ ⟨e, he, rfl⟩
    simp [Eval.ofExercise, ind2, ratioGt, h e he]
  simp [globalPositive, eachSomewhere, h2]

/-- With no financial debt and a negative EBITDA, indicator 3 is positive (0 / negative = 0 ∈ [0, 10)). -/
theorem i3_no_debt_negative_ebitda (e : Exercise) (h1 : e.finDebt = 0) (h2 : e.ebitda < 0) :
    ind3 e = true := by
  simp only [ind3, h1]
  rw [if_neg (by omega), if_pos h2]; simp; omega

/-! ## anexo art. 3 — the request -/

structure Request where
  otherElements : Bool          -- a), b), d), e), g), i) present (contents left to judgment)
  identifiedCreditorDebt : Nat  -- debts owed to the creditors identified under c)
  totalDebt : Nat               -- total debts per the accounts
  iesCopies : Nat               -- exercises for which a copy of the IES is attached
  iesDue : Nat                  -- of the exercises required, those whose IES deadline has passed (n.º 5)
  balanceteDate : Date
  filingDate : Date
  projectionYears : Nat         -- years covered by the forecast statements (n.º 4)
  copiesAndFee : Bool           -- n.º 3: digital copies and proof of payment of the fee
  deriving Repr

/-- Source: DL 26/2015 [anexo] art. 3 n.º 2 c) (vigor 1900-01-01). The creditors identified represent at least one
third of the total debts. -/
def creditorShareOk (r : Request) : Bool := decide (r.totalDebt ≤ 3 * r.identifiedCreditorDebt)

/-- Source: DL 26/2015 [anexo] art. 3 n.º 2 f) and n.º 5 (vigor 1900-01-01). IES of the last three exercises (two for
companies under art. 2 n.º 4), but only those whose legal deadline has already passed. -/
def iesOk (r : Request) (onlyTwoExercises : Bool) : Bool :=
  decide (min (if onlyTwoExercises then 2 else 3) r.iesDue ≤ r.iesCopies)

/-- Source: DL 26/2015 [anexo] art. 3 n.º 2 h) (vigor 1900-01-01). The balancete is not older than three months at
the filing date. -/
def balanceteOk (r : Request) : Bool :=
  decide (r.balanceteDate ≤ r.filingDate) && decide (r.filingDate ≤ Law.Prazos.addMonths r.balanceteDate 3)

/-- Source: DL 26/2015 [anexo] art. 3 n.º 4 (vigor 1900-01-01). Forecast statements for at least five years. -/
def projectionOk (r : Request) : Bool := decide (5 ≤ r.projectionYears)

/-- Source: DL 26/2015 [anexo] art. 3 n.ºs 2-3 (vigor 1900-01-01). All elements of n.ºs 2 and 3 present. -/
def requestComplete (r : Request) (onlyTwoExercises : Bool) : Bool :=
  r.otherElements && creditorShareOk r && iesOk r onlyTwoExercises && balanceteOk r && projectionOk r &&
    r.copiesAndFee

/-! ## anexo art. 6 — the first despacho -/

inductive Despacho | recusa | convite | aceitacao
  deriving DecidableEq, Repr

structure Grounds where
  meetsArt2 : Bool           -- a) i)
  notEffective : Bool        -- a) iii) (judgment)
  notImprovable : Bool       -- a) iv)
  art18Obstacle : Bool       -- a) v)
  elementsComplete : Bool    -- b), from `requestComplete`
  viabilityGroundsOk : Bool  -- b) (judgment)
  deriving DecidableEq, Repr

/-- Source: DL 26/2015 [anexo] art. 6 n.º 1 a)-c) (vigor 1900-01-01). Refusal on any ground of a); otherwise an
invitation if an element of art. 3 n.ºs 2-3 or adequate viability grounds is missing; otherwise acceptance. -/
def despacho (g : Grounds) : Despacho :=
  if !g.meetsArt2 || g.notEffective || g.notImprovable || g.art18Obstacle then .recusa
  else if !g.elementsComplete || !g.viabilityGroundsOk then .convite
  else .aceitacao

/-- Source: DL 26/2015 [anexo] art. 6 n.º 1 (vigor 1900-01-01). The first despacho is due 15 days after filing. -/
def firstDespachoDue (C : Cal) (filing : Nat) : Nat := dayDeadline C filing 15

/-- Source: DL 26/2015 [anexo] art. 6 n.ºs 3-4 (vigor 1900-01-01). After an invitation the company has 10 days to
supply what is missing, failing which the request is refused; if supplied, IAPMEI decides within 12 days, only
refusing or accepting. Returns the outcome and the day by which IAPMEI must decide (`none`: refusal for
non-supply). -/
def afterInvitation (C : Cal) (invite : Nat) (supplied : Option Nat) (g : Grounds) :
    Despacho × Option Nat :=
  match supplied with
  | some s =>
    if s ≤ dayDeadline C invite 10 then
      ((if despacho g = .aceitacao then .aceitacao else .recusa), some (dayDeadline C s 12))
    else (.recusa, none)
  | none => (.recusa, none)

theorem afterInvitation_no_second_invite (C : Cal) (i : Nat) (s : Option Nat) (g : Grounds) :
    (afterInvitation C i s g).1 ≠ .convite := by
  unfold afterInvitation; split
  · split
    · split <;> simp
    · simp
  · simp

/-! ## anexo art. 8 -/

/-- Source: DL 26/2015 [anexo] art. 8 n.º 2 a) (vigor 1900-01-01). Clarifications or information requested by IAPMEI
must be given within 10 days of the request. -/
def infoDue (C : Cal) (requested : Nat) : Nat := dayDeadline C requested 10

/-! ## anexo art. 9 -/

/-- Source: DL 26/2015 [anexo] art. 9 n.º 1 (vigor 1900-01-01). When listed in the request, the participation of the
Fazenda Pública / Segurança Social is mandatory, unless it states (reasoned) its unavailability for an agreement. -/
def stateParticipationMandatory (listed declaredUnavailable : Bool) : Bool := listed && !declaredUnavailable

/-- Source: DL 26/2015 [anexo] art. 9 n.º 4 (vigor 1900-01-01). A tax / social security debt (principal, interest,
coimas) is included in the payment plan if it exists by the date of acceptance. -/
def inPaymentPlan (arose acceptance : Date) : Bool := decide (arose ≤ acceptance)

/-- Source: DL 26/2015 [anexo] art. 9 n.º 6 (vigor 1900-01-01). Failure to pay on time a new debt falling due after
acceptance lets that entity end its participation. -/
def mayEndParticipation (arose due acceptance : Date) (paidOnTime : Bool) : Bool :=
  decide (acceptance < arose) && decide (acceptance < due) && !paidOnTime

/-- Under the date-of-arising reading, a debt in the plan never triggers n.º 6. -/
theorem plan_debt_not_new (arose due acc : Date) (p : Bool) (h : inPaymentPlan arose acc = true) :
    mayEndParticipation arose due acc p = false := by
  simp only [inPaymentPlan, decide_eq_true_eq] at h
  have h' : arose.key ≤ acc.key := h
  simp only [mayEndParticipation, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  left; left; show ¬ (acc.key < arose.key); omega

/-! ## anexo art. 11 — stay of actions -/

inductive Defendant | empresa | garante
  deriving DecidableEq, Repr

/-- Source: DL 26/2015 [anexo] art. 11 n.ºs 2-3 (vigor 1900-01-01). Actions for payment by a creditor are barred
(new) or suspended (pending) from the acceptance until the extinction of the procedure. For actions against the
company the effect ceases from the day the creditor opts out (`optOut`: FP/SS reasoned unavailability, n.º 3 a);
other creditors' communication of non-participation, n.º 3 b)). Against guarantors only for the guaranteed
operations (`guaranteed`). -/
def stayed (acceptance extinction : Nat) (optOut : Option Nat) (dfd : Defendant) (guaranteed : Bool)
    (d : Nat) : Bool :=
  decide (acceptance ≤ d) && decide (d < extinction) &&
    match dfd with
    | .garante => guaranteed
    | .empresa => match optOut with
      | none => true
      | some o => decide (d < o)

/-- FINDING: after a creditor opts out, it may sue the company but its actions against the guarantor remain barred
until extinction. -/
theorem guarantor_stay_survives_optout (acc ext o d : Nat) (h1 : acc ≤ d) (h2 : d < ext) (h3 : o ≤ d) :
    stayed acc ext (some o) .empresa true d = false ∧ stayed acc ext (some o) .garante true d = true := by
  simp [stayed]; omega

/-- Source: DL 26/2015 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Guarantees agreed during the process to finance the
debtor survive if insolvency is declared, or a new restructuring process is started by the debtor, within two years
after the process ends. -/
def guaranteeSurvives (processEnd event : Date) : Bool :=
  decide (processEnd ≤ event) && decide (event ≤ Law.Prazos.addMonths processEnd 24)

/-- Source: DL 26/2015 [anexo] art. 11 n.º 9 (vigor 1900-01-01). Participants state their position on the proposal
within 60 days after notification of acceptance. -/
def positionDue (C : Cal) (notification : Nat) : Nat := dayDeadline C notification 60

/-! ## anexo art. 12 — approval -/

abbrev Tally := Law.Insolvencia.CIRE.Tally

/-- Source: DL 26/2015 [anexo] art. 12 n.º 2 a) (vigor 1900-01-01), literal reading. Voted by creditors holding at
least ⅓ of the debts, more than ⅔ of the votes cast in favour, and more than half of the votes cast correspond to
non-subordinated credits; abstentions not counted. -/
def aLiteral (t : Tally) : Prop :=
  t.total ≤ 3 * t.cast ∧ 3 * t.yes > 2 * t.cast ∧ 2 * (t.yesNS + t.noNS) > t.cast

/-- Source: DL 26/2015 [anexo] art. 12 n.º 2 a) (vigor 1900-01-01), alternative reading: the favourable
non-subordinated votes exceed half of the votes cast. -/
def aFavourable (t : Tally) : Prop :=
  t.total ≤ 3 * t.cast ∧ 3 * t.yes > 2 * t.cast ∧ 2 * t.yesNS > t.cast

/-- Source: DL 26/2015 [anexo] art. 12 n.º 2 b) (vigor 1900-01-01). Favourable votes of creditors holding more than
half of all debts, more than half of these votes from non-subordinated credits. -/
def bApproved (t : Tally) : Prop := 2 * t.yes > t.total ∧ 2 * t.yesNS > t.yes

instance (t : Tally) : Decidable (aLiteral t) := by unfold aLiteral; infer_instance
instance (t : Tally) : Decidable (aFavourable t) := by unfold aFavourable; infer_instance
instance (t : Tally) : Decidable (bApproved t) := by unfold bApproved; infer_instance

/-- Source: DL 26/2015 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Plan approved under a) or b) (`literal` selects the
reading of a)). -/
def approved (literal : Bool) (t : Tally) : Prop :=
  (if literal then aLiteral t else aFavourable t) ∨ bApproved t

/-- FINDING: under the literal a), 33 of 51 non-subordinated votes cast are against, yet the plan passes (votes:
18 NS for, 33 NS against, 49 subordinated for; debts 110, of which 60 non-subordinated). Neither b) nor the
alternative reading of a) approves it. -/
theorem a_literal_overrides_ns_majority :
    let t : Tally := ⟨110, 60, 100, 18, 33, 49, 0⟩
    t.WF ∧ aLiteral t ∧ t.noNS > t.yesNS ∧ ¬ aFavourable t ∧ ¬ bApproved t := by
  intro t; unfold Law.Insolvencia.CIRE.Tally.WF aLiteral aFavourable bApproved; decide

/-- Under the alternative reading, a majority of the non-subordinated votes cast is always in favour. -/
theorem aFavourable_ns_majority (t : Tally) (h : aFavourable t) : t.yesNS > t.noNS := by
  obtain ⟨-, -, h3⟩ := h
  simp only [Law.Insolvencia.CIRE.Tally.cast, Law.Insolvencia.CIRE.Tally.yes,
    Law.Insolvencia.CIRE.Tally.no] at h3
  omega

/-- Source: DL 26/2015 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Costs of pending actions: as the agreement provides
(creditor's share in milli-percent); failing that, in equal parts. Returns (creditor, company) in 10⁻⁵ cent. -/
def costSplit (costs : Cents) (creditorShare : Option Rate) : Int × Int :=
  let r := creditorShare.getD 50000
  (scaled costs r, scaled costs (100000 - r))

theorem costSplit_default (c : Cents) : (costSplit c none).1 = (costSplit c none).2 := by
  simp [costSplit, scaled]

/-! ## anexo art. 14 — resolution / cessation -/

/-- Source: DL 26/2015 [anexo] art. 14 n.º 1 (vigor 1900-01-01). A subscribing creditor may individually resolve the
agreement on definitive breach, or when the company, notified, has not complied within 30 days (`cured`: day of
compliance, if any). -/
def mayResolve (C : Cal) (definitiveBreach : Bool) (notified cured : Option Nat) (d : Nat) : Bool :=
  definitiveBreach ||
    match notified with
    | none => false
    | some n =>
      let e := dayDeadline C n 30
      decide (e < d) && match cured with
        | none => true
        | some c => decide (e < c)

/-- Source: DL 26/2015 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The agreement ceases for the Fazenda Pública /
Segurança Social if a new debt to it is not regularised within 90 days of its due date. -/
def ceasesForState (C : Cal) (due : Nat) (regularised : Option Nat) (d : Nat) : Bool :=
  let e := dayDeadline C due 90
  decide (e < d) && match regularised with
    | none => true
    | some r => decide (e < r)

/-! ## anexo art. 15 — duration -/

/-- Source: DL 26/2015 [anexo] art. 15 n.º 2 (vigor 1900-01-01). One extension only, on a reasoned request of the
company or a participating creditor and a favourable opinion of IAPMEI. -/
def extensionGranted (alreadyExtended reasonedRequest favourableOpinion : Bool) : Bool :=
  !alreadyExtended && reasonedRequest && favourableOpinion

/-- Source: DL 26/2015 [anexo] art. 15 n.ºs 1-2 (vigor 1900-01-01). End of the procedure: three months from
acceptance, plus one month if extended (the month added to the end of the three months). -/
def procedureEnd (C : Cal) (acceptance : Date) (extended : Bool) : Nat :=
  let e3 := Law.Prazos.addMonths acceptance 3
  endOf C (if extended then Law.Prazos.addMonths e3 1 else e3).toDays

/-- "3 months + 1 month" and "4 months" differ at month ends: from 30 Nov 2026, 28 Mar 2027 against 30 Mar 2027. -/
theorem extension_readings_differ :
    Law.Prazos.addMonths (Law.Prazos.addMonths ⟨2026, 11, 30⟩ 3) 1 = ⟨2027, 3, 28⟩ ∧
      Law.Prazos.addMonths ⟨2026, 11, 30⟩ 4 = ⟨2027, 3, 30⟩ := by decide

/-! ## anexo art. 17 — new request -/

/-- Source: DL 26/2015 [anexo] art. 17 (vigor 1900-01-01). A company that obtained no agreement, breached an agreement,
or asked for the extinction may not file a new request for two years from the date of the despacho of acceptance. -/
def newRequestBarred (trigger : Bool) (acceptance request : Date) : Bool :=
  trigger && decide (request.key < (Law.Prazos.addMonths acceptance 24).key)

/-- FINDING: a breach occurring two years or more after acceptance leads to no bar at all. -/
theorem breach_after_two_years_no_bar (acc breach req : Date)
    (h1 : (Law.Prazos.addMonths acc 24).key ≤ breach.key) (h2 : breach.key ≤ req.key) :
    newRequestBarred true acc req = false := by
  simp only [newRequestBarred, Bool.true_and, decide_eq_false_iff_not]; omega

/-! ## anexo art. 18 — insolvency and PER -/

structure Status where
  selfFiled : Bool              -- a) apresentação à insolvência
  declaredInsolvent : Bool      -- b)
  perPending : Bool             -- c)
  perFailedEnd : Option Date    -- d) PER concluded without approval or with breach of the plan (CIRE 17-G)
  deriving Repr

/-- Source: DL 26/2015 [anexo] art. 18 n.ºs 1-2 (vigor 1900-01-01). Obstacles to SIREVE; a pending insolvency process
not started by the company (n.º 2) is not one. -/
def obstacle (s : Status) (request : Date) : Bool :=
  s.selfFiled || s.declaredInsolvent || s.perPending ||
    match s.perFailedEnd with
    | none => false
    | some e => decide (e ≤ request) && decide (request.key < (Law.Prazos.addMonths e 24).key)

/-- Source: DL 26/2015 [anexo] art. 18 n.º 3 (vigor 1900-01-01). In a pending insolvency process where insolvency
has not been declared, the judge may suspend the proceedings at the company's request on presentation of the
acceptance. -/
def suspensionAvailable (pendingInsolvency declared accepted : Bool) : Bool :=
  pendingInsolvency && !declared && accepted

/-- Source: DL 26/2015 [anexo] art. 18 n.ºs 6-7 (vigor 1900-01-01). Recourse to the PER during SIREVE is allowed and
extinguishes the SIREVE procedure. -/
def sireveExtinguishedByPer (perStartedDuring : Bool) : Bool := perStartedDuring

/-- SIREVE then PER is allowed (it ends SIREVE); PER then SIREVE is blocked while the PER is pending. -/
theorem per_sireve_asymmetry (s : Status) (r : Date) (h : s.perPending = true) :
    obstacle s r = true ∧ sireveExtinguishedByPer true = true := by
  simp [obstacle, h, sireveExtinguishedByPer]

/-! ## anexo art. 19 -/

/-- Source: DL 26/2015 [anexo] art. 19 n.º 2 (vigor 1900-01-01). The company may submit the proposal to the
insolvency judge for homologation if it matches CIRE art. 252 n.º 2 (input) and was approved in writing by creditors
holding more than ⅔ of the credits it listed. -/
def mayAskHomologation (matches252 : Bool) (writtenApproval totalListed : Nat) : Bool :=
  matches252 && decide (2 * totalListed < 3 * writtenApproval)

/-- Art. 19's threshold implies the first limb of art. 12 n.º 2 b) on the same base. -/
theorem art19_implies_12b_first_limb (m : Bool) (w total : Nat) (h : mayAskHomologation m w total = true) :
    total < 2 * w := by
  simp [mayAskHomologation] at h; omega

end Law.Acts.DL_26_2015.P007
