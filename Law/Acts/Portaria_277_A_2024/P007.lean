import Law.Common

/-!
# Portaria 277-A/2024 (support after the September 2024 fires), batch 007

## Articles formalized
* [decreto] art. 2: the economic-recovery grant (budget 20 M€ adjustable both ways, grant cap 5 M€, 85 % for SMEs,
  85 % up to 300 000 € and 25 % above for non-SMEs, capped by the damage cost, insurance/compensations deducted).
* Anexo I (Linha de Apoio à Tesouraria): art. 2 (budget 10 M€, adjustable both ways), 5 (interest-free repayable loan,
  cap min(25 % of 2023 turnover, 300 000 €), annualisation for firms constituted in 2024), 6 (eligibility a) to j),
  proof of extra cash need, Lista II turnover-drop route and its amount, n.os 6/7 drop computation), 8 (7 years,
  24-month capital grace, equal quarterly instalments), 9 (documents to submit, ENI substitution), 10 (15 working days
  of analysis, 5 working days for complements, silence = withdrawal), 11 (lapse of the approval after 10 working days),
  13 (revocation grounds, repayment within 60 working days).
* Anexo II (Linha Regenerar Territórios 2024): art. 2 (budget 2 M€, can only be reinforced), 7 (project eligibility,
  ≤ 24 months, start within 6 months of approval), 8 (eligible expenses; studies ≤ 10 % of the total), 10 (deadline
  31-12-2024, 30 consecutive days of analysis, 10 working days for clarifications), 11 (20 working days to accept),
  12 (85 %, cap 400 000 € per project, deductions, no cumulation), 13 (payment requests: ≤ 8, interim ≤ 90 %,
  ≤ 4 advances of 10 %–30 %, 3 months to justify an advance, final claim within 90 consecutive days), 14 (obligations,
  final report within 30 days), 15 (revocation grounds incl. the 5-year assignment rule, repayment in 60 working days).

Triaged: none.

## Modelling choices and readings
* Money in `Cents`; percentages computed exactly in units of 10⁻⁵ cent (`Law.scaled`, 1 % = 1000). Thresholds are
  compared by cross-multiplying; no rounding is imposed where the text sets none.
* Working days are given as counts (the holiday calendar is outside the text). Consecutive days use `Date.addDays`;
  months use a local `addMonths` that clamps the day to the end of the target month.
* Judgement calls (capacity to service the debt, "motivo justificado", "situações devidamente justificadas",
  imputability, the damage cost "calculados de acordo com o anexo ao Decreto-Lei n.º 4/2023") are inputs.
* [decreto] art. 2 n.º 7: insurance and other compensations are deducted from the eligible expenses for both the
  intensity (n.º 5) and the damage ceiling (n.º 6); the damage cost itself is taken as an input (DL 4/2023 not read).
* Anexo I art. 5 n.º 3: "extrapolação para o ano inteiro" is read as annualising the balancete period (6 months to
  30 June, 8 months to 31 August); the alternative reading (annualise over the months of activity) is
  `capByActivityMonths`. Under the primary reading the cap stays exact (×50000 / ×37500 in milli-percent units).
* Anexo I art. 6 n.º 6: the monthly drop is the 2023 same-month turnover minus the month's turnover, floored at 0;
  n.º 7 (firms started after 1-10-2023) compares with the mean of the three best months since start (mean floored to
  the cent, the text sets no rounding).
* Anexo I art. 6 n.º 1 a) "data anterior a 31 de agosto" strict; d) "após 1 de janeiro de 2024" strict.
* Anexo II art. 8 n.º 1 a): "10 % do valor total das despesas elegíveis" read as 10 % of the total including the
  studies themselves (9·a ≤ others); the excluding reading (10·a ≤ others) is `studiesOkExcl`.
* Anexo II art. 13 n.º 3: the 10 %–30 % bounds are read per advance; advances are a form of the interim payments and
  count in the 90 % of n.º 2.
* Anexo I art. 13 n.º 2 / Anexo II art. 15 n.º 2: the interest period is not fixed by the text; the interest amount
  is an input.

## Findings
* Anexo I art. 5 n.º 3 vs art. 9 n.º 2 a): the two articles are one day apart. Art. 5 uses the
  31 August balancete «para empresas que tenham constituído atividade após 1 de julho de 2024»;
  art. 9 asks for it when the firm started «após 31 de dezembro de 2023 ou 30 de junho de 2024,
  respetivamente». For a firm starting on 1 July 2024 (eligible under art. 6 n.º 1 a)), art. 5
  points to the balancete at 30 June, a date before it existed, and art. 9 to the one at 31 August
  (`balancete_disagree_1july`, `art5_balancete_before_start`). They agree on every other start date
  (`balancete_agree_otherwise`). The loan cap of that firm is not zero for this reason: art. 9 has
  it hand in the balancete at 31 August, and a balancete of a date before the firm existed has
  nothing to annualise. `cap_zero_1july` only illustrates the result of using it.

## Notes (not findings)
* [decreto] art. 2: non-SMEs never get more than SMEs (`nonPme_le_pme`); the two coincide up to 300 000 € of net
  eligible expenses (`pme_eq_upto300k`).
* Anexo II art. 12 n.º 3 deducts compensations from the eligible expenses «identificadas no artigo 7.º»; eligible
  expenses are listed in art. 8 (art. 7 lists project conditions). Wrong cross-reference, intent clear; the deduction
  is applied to the art. 8 expenses. The 400 000 € cap binds from 470 588,24 € of net expenses (`cap12_binds`).
* Anexo I art. 10 n.º 3: the 5-working-day reply period runs inside the 15-day analysis period; a request made after
  working day 10 cannot be answered in full before the analysis deadline (`late_request_overruns`).
* Anexo II art. 13 n.º 3: four advances at the 30 % maximum (120 %) breach the 90 % of n.º 2 (`four_max_advances_breach`).
* Anexo II art. 2 (budget "reforçada") can only rise; Anexo I art. 2 and the decreto ("ajustada") can also fall
  (`dotacaoII_never_below_base`, `dotacaoI_can_fall`).
* Anexo I art. 8: 84 − 24 = 60 months of repayment, i.e. 20 quarterly instalments (`instalments_eq_20`).

## Left out
* Anexo I art. 6 n.º 5 b) (monthly or single payment): no effect on the amount.
* The content of Listas I/II and of DL 4/2023 art. 11 ([decreto] art. 2 n.º 9): inputs.
* Competence, procedure and legal basis: [decreto] art. 2 n.os 2, 4 and 10; Anexo I art. 9 n.º 1,
  art. 10 n.º 2 and art. 11 n.º 1; Anexo II art. 11 n.º 1.
* How conditions are proved and requests filed: Anexo I art. 6 n.º 2; Anexo II art. 10 n.º 2 and
  art. 13 n.os 4 and 6.
-/

namespace Law.Acts.Portaria_277_A_2024.P007
open Law

/-- Cents to units of 10⁻⁵ cent (the unit of `Law.scaled`). -/
def toScaled (c : Cents) : Int := c * 100000

def maxI (a b : Int) : Int := if a ≤ b then b else a
def minI (a b : Int) : Int := if a ≤ b then a else b

/-- Add calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, Nat.min t.d (Date.daysInMonth y m)⟩

/-! ## Budgets -/

/-- Source: Portaria 277-A/2024 [decreto] art. 2 n.º 1 (vigor 2024-12-05). Budget of the recovery grant system:
20 000 000 €, adjustable (up or down) by joint despacho of finance and territorial cohesion. -/
def dotacaoDecreto (despacho : Option Cents) : Cents := despacho.getD 2000000000

/-- Source: Portaria 277-A/2024 [anexo] art. 2 (vigor 1900-01-01). Budget of the Linha de Apoio à Tesouraria:
10 000 000 €, adjustable (up or down) by despacho for supervening needs (n.º 2). -/
def dotacaoI (despacho : Option Cents) : Cents := despacho.getD 1000000000

/-- Source: Portaria 277-A/2024 [anexo2] art. 2 (vigor 1900-01-01). Budget of the Linha Regenerar Territórios 2024:
2 000 000 €; n.º 2 allows only a reinforcement, so a despacho can never take it below the base. -/
def dotacaoII (despacho : Option Cents) : Cents := maxI 200000000 (despacho.getD 200000000)

/-- Grants of a line fit its (possibly adjusted) budget. -/
def withinBudget (dotacao : Cents) (granted : List Cents) : Bool := granted.foldl (· + ·) 0 ≤ dotacao

theorem dotacaoII_never_below_base (d : Option Cents) : 200000000 ≤ dotacaoII d := by
  unfold dotacaoII maxI; (repeat' split) <;> (unfold Cents at *; omega)

theorem dotacaoI_can_fall : dotacaoI (some 500000000) < dotacaoI none := by decide

/-! ## [decreto] art. 2 — recovery grant -/

structure Grant2 where
  eligible : Cents        -- sum of eligible expenses (n.º 5)
  compensations : Cents   -- insurance, donations, compensations received (n.º 7)
  damageCost : Cents      -- damage cost per the annex of DL 4/2023 (n.º 6), an input
  pme : Bool

/-- Source: Portaria 277-A/2024 [decreto] art. 2 n.º 7 (vigor 2024-12-05). Eligible expenses net of insurance and other
compensations, for the purposes of n.os 5 and 6. -/
def netEligible (g : Grant2) : Cents := maxI 0 (g.eligible - g.compensations)

/-- Source: Portaria 277-A/2024 [decreto] art. 2 n.º 5 (vigor 2024-12-05). Intensity: 85 % for SMEs; for non-SMEs
85 % on the part up to 300 000 € and 25 % on the excess. Units of 10⁻⁵ cent. -/
def intensity2 (pme : Bool) (net : Cents) : Int :=
  if pme then scaled net 85000
  else scaled (minI net 30000000) 85000 + scaled (maxI 0 (net - 30000000)) 25000

/-- Source: Portaria 277-A/2024 [decreto] art. 2 n.º 3 (vigor 2024-12-05). Non-repayable grant, at most 5 000 000 €;
also capped by the damage cost (n.º 6). Units of 10⁻⁵ cent. -/
def grant2 (g : Grant2) : Int :=
  minI (intensity2 g.pme (netEligible g)) (minI (toScaled (maxI 0 g.damageCost)) (toScaled 500000000))

/-- Source: Portaria 277-A/2024 [decreto] art. 2 n.º 8 (vigor 2024-12-05). Beneficiaries: affected firms meeting the
access, eligibility and selection criteria of DL 4/2023 (input), whatever their legal form; n.º 9 obligations of
DL 4/2023 art. 11 (input). -/
def beneficiary2 (affected meetsDL4Criteria : Bool) : Bool := affected && meetsDL4Criteria

theorem nonPme_le_pme (n : Cents) : intensity2 false n ≤ intensity2 true n := by
  unfold intensity2 scaled minI maxI
  simp only [Bool.false_eq_true, ↓reduceIte]
  (repeat' split) <;> (unfold Cents at *; omega)

theorem pme_eq_upto300k (n : Cents) (h : n ≤ 30000000) : intensity2 false n = intensity2 true n := by
  unfold intensity2 scaled minI maxI
  simp only [Bool.false_eq_true, ↓reduceIte]
  (repeat' split) <;> (unfold Cents at *; omega)

theorem grant2_le_cap (g : Grant2) : grant2 g ≤ toScaled 500000000 := by
  unfold grant2 minI toScaled; (repeat' split) <;> (unfold Cents at *; omega)

/-! ## Anexo I art. 5 — loan cap -/

/-- Source: Portaria 277-A/2024 [anexo] art. 5 n.º 2 (vigor 1900-01-01). Interest-free repayable loan (n.º 1); per
firm at most 25 % of the 2023 turnover, absolute maximum 300 000 €. Units of 10⁻⁵ cent. -/
def loanCapFromVN (vnScaled25 : Int) : Int := minI vnScaled25 (toScaled 30000000)

/-- The 30 June / 31 August 2024 balancete dates. -/
def jun30 : Date := ⟨2024, 6, 30⟩
def aug31 : Date := ⟨2024, 8, 31⟩

/-- Source: Portaria 277-A/2024 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Balancete used by firms constituted in 2024:
31 August if activity started after 1 July 2024, otherwise 30 June. -/
def balanceteDate5 (start : Date) : Date := if (⟨2024, 7, 1⟩ : Date) < start then aug31 else jun30

/-- Source: Portaria 277-A/2024 [anexo] art. 5 n.º 3 (vigor 1900-01-01). Loan cap (10⁻⁵ cent): 2023 turnover for older
firms; for firms constituted in 2024, the balancete turnover annualised over its period (×12/6 or ×12/8), then 25 %. -/
def loanCap5 (start : Date) (vn2023 vnBalancete : Cents) : Int :=
  if start.y = 2024 then
    if balanceteDate5 start = aug31 then loanCapFromVN (vnBalancete * 37500)
    else loanCapFromVN (vnBalancete * 50000)
  else loanCapFromVN (scaled vn2023 25000)

/-- Alternative reading of art. 5 n.º 3: annualise over the months of activity (floored). -/
def capByActivityMonths (months : Nat) (vnBalancete : Cents) : Int :=
  if months = 0 then 0 else loanCapFromVN (vnBalancete * 12 * 25000 / months)

/-- Source: Portaria 277-A/2024 [anexo] art. 9 n.º 2 a) (vigor 1900-01-01). Turnover document required: IES 2023
(`none`), or the balancete at 30 June 2024 if activity started after 31-12-2023, or at 31 August if after 30-06-2024. -/
def balanceteDate9 (start : Date) : Option Date :=
  if jun30 < start then some aug31
  else if (⟨2023, 12, 31⟩ : Date) < start then some jun30
  else none

/-- Finding: for a start on 1 July 2024 art. 5 points to the balancete at 30 June and art. 9 to the
one at 31 August. -/
theorem balancete_disagree_1july :
    balanceteDate5 ⟨2024, 7, 1⟩ = jun30 ∧ balanceteDate9 ⟨2024, 7, 1⟩ = some aug31 := by decide

/-- The two articles agree on every other 2024 start date. -/
theorem balancete_agree_otherwise : ∀ m, m < 13 → ∀ d, d < 32 → (m, d) ≠ (7, 1) →
    Date.valid ⟨2024, m, d⟩ = true →
    balanceteDate9 ⟨2024, m, d⟩ = some (balanceteDate5 ⟨2024, m, d⟩) := by decide +kernel

theorem art5_balancete_before_start : balanceteDate5 ⟨2024, 7, 1⟩ < ⟨2024, 7, 1⟩ := by decide

/-- Illustration, not an effect of the finding: a balancete with no turnover would give a zero cap.
The firm that started on 1 July hands in the one at 31 August (art. 9 n.º 2 a)). -/
theorem cap_zero_1july (vn2023 : Cents) : loanCap5 ⟨2024, 7, 1⟩ vn2023 0 = 0 := rfl

theorem loanCap_le_300k (s : Date) (a b : Cents) : loanCap5 s a b ≤ toScaled 30000000 := by
  unfold loanCap5 loanCapFromVN minI toScaled
  (repeat' split) <;> (unfold Cents at *; omega)

/-- The two readings of n.º 3 differ: a firm started in May with 20 000 € at 30 June. -/
theorem readings5_differ :
    loanCap5 ⟨2024, 5, 1⟩ 0 2000000 ≠ capByActivityMonths 2 2000000 := by decide

/-! ## Anexo I art. 6 — eligibility and the turnover-drop route -/

structure Applicant6 where
  start : Date
  listedTurnover : Cents        -- turnover from Lista I/II activities
  totalTurnover : Cents
  registeredIfApplicable : Bool -- SICAE registration, if applicable
  licensed : Bool               -- c)
  equityPos2023 : Bool          -- d)
  equityPosAtApplication : Bool -- d)
  eniNoAccounts : Bool          -- d) exception
  regularized : Bool            -- e) at contract date
  arrearsFromFires : Bool       -- e) exception
  undeclaredLabourSanction2y : Bool -- f)
  illegalDismissal2y : Bool     -- g)
  insolvency : Bool             -- h)
  debtServiceCapacity : Bool    -- i) (judgement of the Entidade Gestora)
  ccdrDamageDeclaration : Bool  -- n.º 3 a)
  accountantDropEvidence : Bool -- n.º 3 b)
  caeInListaII : Bool           -- n.º 4

/-- Source: Portaria 277-A/2024 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Extra cash need proven by the CCDR
declaration, or by certified evidence of a turnover drop, the latter only for Lista II CAEs (n.º 4). -/
def extraCashNeed (a : Applicant6) : Bool :=
  a.ccdrDamageDeclaration || (a.accountantDropEvidence && a.caeInListaII)

/-- Source: Portaria 277-A/2024 [anexo] art. 6 n.º 1 (vigor 1900-01-01). Access conditions a) to j). -/
def eligible6 (a : Applicant6) : Bool :=
  decide (a.start < aug31) &&                                             -- a)
  decide (a.totalTurnover * 50 ≤ a.listedTurnover * 100) && a.registeredIfApplicable && -- b)
  a.licensed &&                                                           -- c)
  (a.equityPos2023 || a.equityPosAtApplication || decide ((⟨2024, 1, 1⟩ : Date) < a.start)
    || a.eniNoAccounts) &&                                                -- d)
  (a.regularized || a.arrearsFromFires) &&                                -- e)
  !a.undeclaredLabourSanction2y && !a.illegalDismissal2y && !a.insolvency && -- f) g) h)
  a.debtServiceCapacity &&                                                -- i)
  extraCashNeed a                                                         -- j)

/-- Source: Portaria 277-A/2024 [anexo] art. 6 n.º 6 (vigor 1900-01-01). Monthly drop: same month of 2023 minus the
month's turnover, floored at zero. -/
def monthlyDrop (ref cur : Cents) : Cents := maxI 0 (ref - cur)

/-- Sum of the three largest entries. -/
def top3Sum (xs : List Cents) : Cents :=
  let s := xs.mergeSort (fun a b => decide (b ≤ a))
  (s.take 3).foldl (· + ·) 0

/-- Source: Portaria 277-A/2024 [anexo] art. 6 n.º 7 (vigor 1900-01-01). For firms started after 1-10-2023 the
reference is the mean of the three best months since start (floored to the cent); otherwise the 2023 same month. -/
def reference6 (start : Date) (sameMonth2023 : Cents) (history : List Cents) : Cents :=
  if (⟨2023, 10, 1⟩ : Date) < start then top3Sum history / 3 else sameMonth2023

/-- Source: Portaria 277-A/2024 [anexo] art. 6 n.º 5 (vigor 1900-01-01). Lista II route: support = turnover drop over
September–December 2024 (pairs: 2023 same month, 2024 month), capped by art. 5 n.º 2. Units of 10⁻⁵ cent. -/
def dropSupport (a : Applicant6) (cap5 : Int) (history : List Cents) (months : List (Cents × Cents)) : Int :=
  if a.accountantDropEvidence && a.caeInListaII then
    minI (toScaled ((months.take 4).foldl (fun acc p => acc + monthlyDrop (reference6 a.start p.1 history) p.2) 0)) cap5
  else 0

theorem dropSupport_le_cap (a : Applicant6) (c : Int) (h : 0 ≤ c) (hs : List Cents) (ms : List (Cents × Cents)) :
    dropSupport a c hs ms ≤ c := by
  unfold dropSupport minI; (repeat' split) <;> (unfold Cents at *; omega)

theorem listaI_no_drop_route (a : Applicant6) (h : a.caeInListaII = false) :
    extraCashNeed a = a.ccdrDamageDeclaration := by
  simp [extraCashNeed, h]

/-! ## Anexo I art. 8 — loan term -/

/-- Source: Portaria 277-A/2024 [anexo] art. 8 (vigor 1900-01-01). 7-year term from the contract, 24 months of capital
grace, equal quarterly instalments: number of instalments. -/
def instalments8 : Nat := (7 * 12 - 24) / 3

theorem instalments_eq_20 : instalments8 = 20 := by decide

/-- Source: Portaria 277-A/2024 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Equal instalment (interest-free, art. 5
n.º 1), defined when the principal splits evenly; `none` otherwise (the text sets no rounding). -/
def instalment8 (principal : Cents) : Option Cents :=
  if principal % 20 = 0 then some (principal / 20) else none

/-- Source: Portaria 277-A/2024 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Final maturity: contract date + 84 months;
first capital instalment due no earlier than contract + 24 months. -/
def maturity8 (contract : Date) : Date := addMonths contract 84

/-! ## Anexo I art. 9 — documents -/

structure Docs9 where
  form : Bool
  turnoverDoc : Bool       -- a) IES 2023 or the balancete of `balanceteDate9`
  equityStatement : Bool   -- b) "quando for aplicável": met or not applicable
  debtServiceTable : Bool  -- c)
  taxConsultAuth : Bool    -- d)
  ibanProof : Bool         -- e)
  personalGuarantee : Bool -- f)
  eniNoAccounts : Bool
  eniDoc : Bool            -- n.º 3: IRS annex B 2023, or (started 2024) sworn turnover to 31-08-2024

/-- Source: Portaria 277-A/2024 [anexo] art. 9 (vigor 1900-01-01). Complete application: form plus a) to f); ENI
without organised accounts replace a) and b) with the n.º 3 document. Applications are continuous (n.º 1). -/
def complete9 (d : Docs9) : Bool :=
  d.form && d.debtServiceTable && d.taxConsultAuth && d.ibanProof && d.personalGuarantee &&
  (if d.eniNoAccounts then d.eniDoc else d.turnoverDoc && d.equityStatement)

/-! ## Anexo I art. 10 and 11 — analysis and acceptance -/

/-- Source: Portaria 277-A/2024 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Analysis within 15 working days. -/
def analysisOnTime10 (workingDaysUsed : Nat) : Bool := workingDaysUsed ≤ 15

/-- Source: Portaria 277-A/2024 [anexo] art. 10 n.os 3 e 4 (vigor 1900-01-01). Complements due within 5 working days
of notification; no reply in time means the application is withdrawn. -/
def withdrawn10 (repliedOnWorkingDay : Option Nat) : Bool :=
  match repliedOnWorkingDay with
  | none => true
  | some k => decide (5 < k)

/-- n.º 3 puts the complement period inside the analysis period: a request after working day 10 overruns it. -/
theorem late_request_overruns (k : Nat) (h : 10 < k) : ¬ analysisOnTime10 (k + 5) := by
  simp [analysisOnTime10]; omega

/-- Source: Portaria 277-A/2024 [anexo] art. 11 n.º 3 (vigor 1900-01-01). The approval lapses if the acceptance term
is not signed within 10 working days of notification, unless a justified reason, not imputable to the beneficiary,
is accepted by the Entidade Gestora. -/
def lapses11 (signedOnWorkingDay : Option Nat) (justified notImputable accepted : Bool) : Bool :=
  let late := match signedOnWorkingDay with
    | none => true
    | some k => decide (10 < k)
  late && !(justified && notImputable && accepted)

/-! ## Anexo I art. 13 — revocation -/

/-- Source: Portaria 277-A/2024 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Revocable when, imputable to the
beneficiary, there is a) breach of contractual objectives/obligations, b) breach of legal obligations, or
c) false information or tampered data. -/
def revocable13 (imputable breachContract breachLegal falseInfo : Bool) : Bool :=
  imputable && (breachContract || breachLegal || falseInfo)

/-- Source: Portaria 277-A/2024 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Repayment on revocation: amount received
plus interest at the acceptance-term rate (amount an input), due within 60 working days of notification. -/
def repayment13 (received interest : Cents) : Cents := received + interest

/-- Source: Portaria 277-A/2024 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Repayment on time. -/
def repaidOnTime13 (workingDays : Nat) : Bool := workingDays ≤ 60

/-! ## Anexo II art. 7 — project eligibility -/

structure Project7 where
  ccdrDeclaration : Bool       -- a)
  approval : Date
  start : Date
  finish : Date
  justified : Bool             -- b) "situações devidamente justificadas"
  insuranceActivatedOrNone : Bool -- c)
  integratedGovernance : Bool  -- d)

/-- Source: Portaria 277-A/2024 [anexo2] art. 7 b) (vigor 1900-01-01). The right to support lapses if the project
starts more than 6 months after approval, save justified cases. -/
def lapsesStart7 (p : Project7) : Bool := decide (addMonths p.approval 6 < p.start) && !p.justified

/-- Source: Portaria 277-A/2024 [anexo2] art. 7 (vigor 1900-01-01). Project eligibility: a) CCDR damage declaration,
b) duration ≤ 24 months and timely start, c) insurance activated where held, d) integrated governance model. -/
def eligible7 (p : Project7) : Bool :=
  p.ccdrDeclaration && decide (p.finish ≤ addMonths p.start 24) && !lapsesStart7 p &&
  p.insuranceActivatedOrNone && p.integratedGovernance

/-! ## Anexo II art. 8 — eligible expenses -/

/-- Source: Portaria 277-A/2024 [anexo2] art. 8 n.º 1 a) (vigor 1900-01-01). Studies, projects, technical assistance
and external supervision count up to 10 % of total eligible expenses (total including them): 9·a ≤ others. -/
def studiesOk (studies others : Cents) : Bool := 9 * studies ≤ others

/-- Alternative reading: 10 % of the other eligible expenses. -/
def studiesOkExcl (studies others : Cents) : Bool := 10 * studies ≤ others

/-- Source: Portaria 277-A/2024 [anexo2] art. 8 n.º 2 (vigor 1900-01-01). Territorial promotion under g) must be
carried out by the competent regional tourism bodies. -/
def promotionOk8 (isTerritorialPromotion byRegionalTourism : Bool) : Bool :=
  !isTerritorialPromotion || byRegionalTourism

theorem studies_readings_differ : studiesOk 100 900 = true ∧ studiesOkExcl 100 900 = false := by decide

/-! ## Anexo II art. 10 and 11 — applications, analysis, acceptance -/

/-- Source: Portaria 277-A/2024 [anexo2] art. 10 n.º 1 (vigor 1900-01-01). Applications until 31-12-2024. -/
def onTime10II (submitted : Date) : Bool := decide (submitted ≤ ⟨2024, 12, 31⟩)

/-- Source: Portaria 277-A/2024 [anexo2] art. 10 n.º 3 (vigor 1900-01-01). Turismo de Portugal decides within 30
consecutive days of submission. -/
def analysisDeadline10II (submitted : Date) : Date := submitted.addDays 30

/-- Source: Portaria 277-A/2024 [anexo2] art. 10 n.º 4 (vigor 1900-01-01). Clarifications due within 10 working days;
no reply means withdrawal. -/
def withdrawn10II (repliedOnWorkingDay : Option Nat) : Bool :=
  match repliedOnWorkingDay with
  | none => true
  | some k => decide (10 < k)

/-- Source: Portaria 277-A/2024 [anexo2] art. 11 n.º 3 (vigor 1900-01-01). The right lapses if the acceptance term is
not accepted within 20 working days of notification for reasons imputable to the beneficiary. -/
def lapses11II (acceptedOnWorkingDay : Option Nat) (imputable : Bool) : Bool :=
  imputable && match acceptedOnWorkingDay with
    | none => true
    | some k => decide (20 < k)

theorem analysis_deadline_last_day : analysisDeadline10II ⟨2024, 12, 31⟩ = ⟨2025, 1, 30⟩ := by decide

/-! ## Anexo II art. 12 — support -/

/-- Source: Portaria 277-A/2024 [anexo2] art. 12 (vigor 1900-01-01). Non-repayable, at most 85 % of eligible expenses
net of insurance/compensations (n.º 3), at most 400 000 € per project (n.º 2), none if cumulated with support of
identical nature and purpose (n.º 4). Units of 10⁻⁵ cent. -/
def support12 (eligible compensations : Cents) (cumulated : Bool) : Int :=
  if cumulated then 0
  else minI (scaled (maxI 0 (eligible - compensations)) 85000) (toScaled 40000000)

theorem cap12_binds (e : Cents) (h : 47058824 ≤ e) : support12 e 0 false = toScaled 40000000 := by
  unfold support12 scaled minI maxI toScaled; simp only [Bool.false_eq_true, ↓reduceIte, Int.sub_zero]; (repeat' split) <;> (unfold Cents at *; omega)

theorem cap12_not_below (e : Cents) (h0 : 0 ≤ e) (h : e ≤ 47058823) : support12 e 0 false < toScaled 40000000 := by
  unfold support12 scaled minI maxI toScaled; simp only [Bool.false_eq_true, ↓reduceIte, Int.sub_zero]; (repeat' split) <;> (unfold Cents at *; omega)

/-! ## Anexo II art. 13 — payments -/

inductive PayKind | advance | interim | final
  deriving DecidableEq, Repr

/-- Source: Portaria 277-A/2024 [anexo2] art. 13 n.os 1 a 3 (vigor 1900-01-01). Payment plan for incentive `inc`:
at most 8 requests including the final one; non-final payments total at most 90 %; at most 4 advances, each between
10 % and 30 % of the incentive. -/
def planOk13 (inc : Cents) (plan : List (PayKind × Cents)) : Bool :=
  let nonFinal := (plan.filter (fun p => p.1 != PayKind.final)).foldl (fun a p => a + p.2) 0
  let adv := plan.filter (fun p => p.1 == PayKind.advance)
  decide (plan.length ≤ 8) && decide (nonFinal * 100 ≤ inc * 90) && decide (adv.length ≤ 4) &&
  adv.all (fun p => decide (inc * 10 ≤ p.2 * 100) && decide (p.2 * 100 ≤ inc * 30))

/-- Source: Portaria 277-A/2024 [anexo2] art. 13 n.º 3 (vigor 1900-01-01). An advance must be justified by a
certified expense map within 3 months of its payment; otherwise no further payment may be made (b)). -/
def furtherPaymentsBlocked13 (advancePaid : Date) (mapSubmitted : Option Date) : Date → Bool :=
  fun today => match mapSubmitted with
    | some d => decide (addMonths advancePaid 3 < d) && decide (addMonths advancePaid 3 < today)
    | none => decide (addMonths advancePaid 3 < today)

/-- Source: Portaria 277-A/2024 [anexo2] art. 13 n.º 5 (vigor 1900-01-01). Final payment request within 90
consecutive days of project completion. -/
def finalClaimDeadline13 (completion : Date) : Date := completion.addDays 90

theorem four_max_advances_breach :
    planOk13 100 [(.advance, 30), (.advance, 30), (.advance, 30), (.advance, 30)] = false := by decide

theorem three_max_advances_ok :
    planOk13 100 [(.advance, 30), (.advance, 30), (.advance, 30), (.final, 10)] = true := by decide

/-! ## Anexo II art. 14 and 15 — obligations and revocation -/

/-- Source: Portaria 277-A/2024 [anexo2] art. 14 h) (vigor 1900-01-01). Final execution report within 30 days of the
completion of the investment ("dias", read as consecutive days). -/
def reportDeadline14 (completion : Date) : Date := completion.addDays 30

/-- Source: Portaria 277-A/2024 [anexo2] art. 14 (vigor 1900-01-01). Obligations a) to g) (inputs) and the h) report
on time. -/
def obligationsMet14 (aToG : List Bool) (completion : Date) (report : Option Date) : Bool :=
  aToG.all id && match report with
    | some r => decide (r ≤ reportDeadline14 completion)
    | none => false

/-- Source: Portaria 277-A/2024 [anexo2] art. 15 n.º 1 (vigor 1900-01-01). Revocable when, imputable to the
beneficiary: a) the object is diverted from its function without prior authorisation before five years have elapsed
(from `periodStart`, which the text does not fix), b) objectives or legal/contractual obligations unmet, c) false
information or tampered data. -/
def revocable15 (imputable : Bool) (periodStart : Date) (diversion : Option Date) (authorised : Bool)
    (breach falseInfo : Bool) : Bool :=
  let a := match diversion with
    | some d => decide (d < addMonths periodStart 60) && !authorised
    | none => false
  imputable && (a || breach || falseInfo)

/-- Source: Portaria 277-A/2024 [anexo2] art. 15 n.º 2 (vigor 1900-01-01). Repayment of the support received plus
interest at the acceptance-term rate (amount an input), due within 60 working days of notification. -/
def repayment15 (received interest : Cents) : Cents := received + interest

/-- Source: Portaria 277-A/2024 [anexo2] art. 15 n.º 2 (vigor 1900-01-01). Repayment within 60 working days. -/
def repaidOnTime15 (workingDays : Nat) : Bool := workingDays ≤ 60

end Law.Acts.Portaria_277_A_2024.P007
