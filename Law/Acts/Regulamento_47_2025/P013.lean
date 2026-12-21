import Law.Common
import Law.Prazos.Counting

/-!
# Regulamento n.º 47/2025 (Município da Moita, arrendamento apoiado) — batch 013

## Articles formalized (context `decreto`)
3 (definitions: household, dependent, disabled, capitation table, RML, RMC, taxa de esforço, typology table,
sub/over-occupation), 8 (impediments), 12 (allocation and tie-break), 13 (one candidature, 12 months),
14 (liminar appreciation, 10 working days to correct), 16 (exclusion grounds and bars on re-application),
18 (ranking list deadlines), 19 (dynamic list, exclusion, 30 working days to allocate a vacant dwelling),
20 (validity one year), 21 (quarterly update, 60-day window), 22 (renewal), 24 (contract), 25 (withdrawal,
refusal, two-year bar), 26 (ten years, renewed), 27 (rent floor and ceiling, maximum rent when income
documents are missing, 30 working days' notice), 28 (due dates, 20 % indemnity, certidão de dívida),
29 (payment plan), 30 (annual update), 31 (revision), 32 (use of the dwelling).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Common`). The IAS, the rent given by the Lei 81/2014 formula,
  the maximum renda condicionada, the update coefficient and the capitation factor of Annex I to Lei 81/2014
  are parameters (Annex I is "ver documento original" in the DB, so it cannot be compared with the
  Regulamento's own table in art. 3 h)). `rmcLocal` uses the art. 3 h) table instead.
* Days are day numbers (`Date.toDays`). "N dias úteis" counted from an event end on the N-th business day
  after it (`Law.Prazos.cpaEnd pt false`, national holidays only; the Moita municipal holiday and
  tolerâncias de ponto are not modelled). Plain "N dias" (art. 31 n.º 5 and n.º 7) are calendar days.
  Months and years use `Law.Prazos.addMonths` (same day, clamped).
* "Nos últimos N anos/meses anteriores a r" is `ev < r < ev + N` (`withinBefore`).
* Art. 3 s): T0 and T6 have no capacity in the table; they are written with capacity 0, and typologies
  are ordered by bedrooms, then capacity. Sub- and over-occupation (u, v) are measured against this table.
* Art. 3 l): "divisão da renda mensal prestações relativas a hipoteca pelo RMC" (a word is missing) is read
  as (rent + mortgage instalments) / RMC × 100.
* Art. 12 n.º 2: the tie-break is lexicographic over the score then a) to e) (`ranksBefore`).
* Art. 22 n.º 5 says "no prazo previsto no n.º 1"; the deadline is in n.º 3 and is used. Art. 21 n.º 2 b)
  points to "n.º 2 do artigo 1.º" (art. 1 has no numbered paragraphs); the updating duty is that of
  art. 20 n.º 2. Art. 31 n.º 2 cites "Lei n.º 81/2014, de 19 de novembro" (the act is of 19 December).
  None of these changes a rule.
* Art. 27 n.º 3/4: the floor (1 % of the IAS) is applied after the ceiling, so the floor wins if the
  ceiling is lower (`rendaApoiada`); the text does not order them.
* Art. 31 n.º 9: "1,25 vezes a diferença" per month since the change, rounded down to the cent.
* Judgments ("motivo atendível", "justo impedimento", "devidamente justificado", decisions of the Presidente
  or Câmara, art. 29 n.º 1 of Lei 81/2014) are `Bool` inputs.

## Findings
* Art. 16 n.º 5 excepts «a exclusão motivada por factos constantes da alínea e), do n.º 1 do
  presente artigo», but n.º 1 has only a) to c): the reference is wrong. The two-year bar still
  applies to fraud: n.º 5 itself cites art. 29 of Lei 81/2014, whose n.º 1 a) bars «por um período
  de dois anos» whoever makes culpably false declarations, the ground of al. c); art. 8 n.º 2 bars
  for two years too. `art16_literal_vs_intended` shows only what the wrong reference changes in this
  model: in its example the bar ends, with "alínea e)", two years after the fraudulent act (art. 8
  n.º 2) and, with al. c), two years after the exclusion. The bar of Lei 81/2014, which does not say
  when its two years start, is not modelled.
* `art21_gap` (depends on the reading): art. 21 n.º 1 says that the list «é objeto de atualização
  trimestral», and n.º 2 a) adds the candidates admitted «dentro dos 60 (sessenta) dias posteriores
  à data da publicitação da primeira listagem ou da sua última atualização». If "trimestral" is
  every three months and a) is the only way into the list, a candidate admitted between day 61 and
  the next update falls in no window. If the 60 days are only the cut-off for preparing the next
  update, and whoever is admitted later enters in the following one, the defect disappears. No
  paragraph says what happens to them; art. 19 n.º 1 keeps a separate «listagem nominativa e
  dinâmica», without saying how a candidate passes from it to the art. 21 list.
* `art31_increase_before_notice` (depends on the reading): art. 31 n.º 8 a) makes an increased rent
  due «No segundo mês subsequente ao da data da receção», while art. 27 n.º 12 requires notice «com
  antecedência de 30 (trinta) dias úteis» (and art. 30 n.º 3 a minimum of 30 working days for
  updates). If each rule sets by itself the date of the same increase, and "no segundo mês" is the
  normal due date of that month (art. 28 n.º 2), the dates conflict: a letter sent on 24 January
  2025 and received on 31 January makes the increase due on 3 March, before the 30 working days end
  on 7 March. If both periods must be met, so that the Município has to send the letter earlier, or
  if art. 31 prevails as the special rule, the defect disappears. No article states a priority.

## Observations (not findings)
* `rmc_can_be_negative`, `capitation_concave`, `typology_*` (table consistent: monotone, no gaps, minimum
  typology holds exactly the household for 2 to 9 people), `tie_survives_same_day` (two candidates equal on
  every criterion and entering on the same day stay tied), `art29_small_debt_no_plan` (a debt with
  indemnity under 20 € cannot be put on a plan), `art31_decrease_later_than_increase`, `art20_22_lapse`
  (art. 20 counts validity from submission, art. 22 opens renewal one year after admission: between the
  two dates the candidature has lapsed and cannot be renewed).

## Left out
Art. 3 a), i), m) to r), t), w), x) (definitions with no decidable content beyond the inputs used here),
art. 13 n.º 1 to 4, art. 18 n.º 5 and 6, art. 19 n.º 2 and 3, art. 21 n.º 3, 5 and 6, art. 24 n.º 1, 5, 6
(form and place of acts), art. 27 n.º 6 to 9 (evidentiary presumptions, left as the input `rendaFormula`).
-/

namespace Law.Acts.Regulamento_47_2025.P013
open Law Law.Prazos

/-! ## Helpers -/

/-- End of a period of `n` working days counted from `s` (start day excluded). -/
def diasUteis (s : Date) (n : Nat) : Nat := cpaEnd pt false s.toDays n

/-- `ev` lies in the `months` months before `r`. -/
def withinBefore (ev r : Date) (months : Nat) : Bool :=
  decide (ev < r) && decide (r < addMonths ev months)

/-- First business day of the month of `t`, as a day number. -/
def firstBizOfMonth (t : Date) : Nat := firstFrom pt.biz W (Date.toDays ⟨t.y, t.m, 1⟩)

/-! ## Art. 3 — Conceitos -/

/-- Relationship of a person to the tenant (art. 3 n.º 1 b) i) to vi)). -/
inductive Kin where
  | spouseOrPartner (yearsOfUnion : Nat) (married : Bool)
  | relative (adult : Bool) (degree : Nat)
  | adopterOrGuardian
  | adoptedOrWardOrPlaced
  | authorizedByMunicipality

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 b) (vigor 1900-01-01). Household member: lives in economia comum and is a spouse or partner of more than 2 years, an adult relative up to the 3rd degree, a minor relative of any degree, adopter/guardian, adopted/ward/placed child, or authorised by the Município. -/
def inHousehold (economiaComum : Bool) : Kin → Bool
  | .spouseOrPartner y married => economiaComum && (married || decide (2 < y))
  | .relative adult deg => economiaComum && (!adult || decide (deg ≤ 3))
  | .adopterOrGuardian => economiaComum
  | .adoptedOrWardOrPlaced => economiaComum
  | .authorizedByMunicipality => economiaComum

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 c), n.º 2, n.º 3 (vigor 1900-01-01). Dependent: a minor, or under 26 with net monthly income not above the IAS; counts only if listed in the IRS declaration, or, failing one (not due or negative certificate), in the social-security declaration. -/
def isDependent (minor : Bool) (age : Nat) (netMonthly ias : Cents)
    (irsDeclarationExists inIRS inSocialSecurityDecl : Bool) : Bool :=
  (minor || (decide (age < 26) && decide (netMonthly ≤ ias))) &&
    (if irsDeclarationExists then inIRS else inSocialSecurityDecl)

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 d) (vigor 1900-01-01). Disabled: proven incapacity of 60 % or more. -/
def isDisabled (incapacityPct : Nat) : Bool := decide (60 ≤ incapacityPct)

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 h) (vigor 1900-01-01). Capitation factor by household size, milli-percent: 1 → 0 %, 2 → 5 %, 3 → 9 %, 4 → 12 %, 5 → 14 %, 6 or more → 15 %. -/
def capitationFactor : Nat → Rate
  | 0 | 1 => 0
  | 2 => 5000
  | 3 => 9000
  | 4 => 12000
  | 5 => 14000
  | _ => 15000

/-- Income data of one household member. -/
structure MemberIncome where
  globalIncome : Cents
  netTax : Cents
  filedDeclaration : Bool
  /-- total annual income under art. 3 DL 70/2010 -/
  totalAnnualIncome : Cents
  /-- months covered (12 or more: a full year) -/
  months : Nat

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 j) i) ii) (vigor 1900-01-01). Annual net income of one member: global income minus net tax, or total annual income when the net tax is zero or no declaration was due; partial years are annualised. -/
def annualNetIncome (m : MemberIncome) : Cents :=
  let base := if m.filedDeclaration && m.netTax != 0 then m.globalIncome - m.netTax else m.totalAnnualIncome
  if m.months == 0 || 12 ≤ m.months then base else base * 12 / m.months

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 j) (vigor 1900-01-01). RML: one twelfth of the sum of the members' annual net incomes. -/
def rml (ms : List MemberIncome) : Cents := (ms.map annualNetIncome).foldl (· + ·) 0 / 12

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 k) i) ii) iii) (vigor 1900-01-01). Dependent deduction in % of the IAS: 10 for the first, 15 for the second, 20 for each further one. -/
def dependentPct : Nat → Nat
  | 0 => 0
  | 1 => 10
  | n + 2 => 25 + 20 * n

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 k) (vigor 1900-01-01). Total deduction in milli-percent of the IAS: dependents, 10 % per disabled person (cumulative with dependent), 10 % per member aged 65+, 20 % if single-parent, plus the capitation factor. -/
def deductionMilli (nDep nDis n65 : Nat) (singleParent : Bool) (capFactor : Rate) : Int :=
  1000 * ((dependentPct nDep + 10 * nDis + 10 * n65 + (if singleParent then 20 else 0) : Nat) : Int) + capFactor

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 k) (vigor 1900-01-01). RMC: RML minus the deductions (capitation factor of Annex I to Lei 81/2014 given as input), rounded down to the cent. -/
def rmc (rmlV ias : Cents) (nDep nDis n65 : Nat) (singleParent : Bool) (capAnnexI : Rate) : Cents :=
  rmlV - ias * deductionMilli nDep nDis n65 singleParent capAnnexI / 100000

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 h) k) vii) (vigor 1900-01-01). RMC using the Regulamento's own capitation table for a household of `size`. -/
def rmcLocal (rmlV ias : Cents) (size nDep nDis n65 : Nat) (singleParent : Bool) : Cents :=
  rmc rmlV ias nDep nDis n65 singleParent (capitationFactor size)

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 l) (vigor 1900-01-01). Taxa de esforço in milli-percent: (rent + mortgage instalments) / RMC × 100; undefined (none) for RMC ≤ 0. -/
def taxaEsforco (rent mortgage rmcV : Cents) : Option Rate :=
  if rmcV ≤ 0 then none else some ((rent + mortgage) * 100000 / rmcV)

/-- A typology: number of bedrooms and accommodation capacity (0 = not stated in the table). -/
structure Tip where
  bedrooms : Nat
  capacity : Nat
  deriving DecidableEq, Repr

/-- Typologies ordered by bedrooms, then capacity. -/
def Tip.le (a b : Tip) : Bool :=
  decide (a.bedrooms < b.bedrooms) || (decide (a.bedrooms = b.bedrooms) && decide (a.capacity ≤ b.capacity))

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 s) (vigor 1900-01-01). Minimum typology by household size: T0, T1/2, T2/3, T2/4, T3/5, T3/6, T4/7, T4/8, T5/9 (9 or more). -/
def minTip : Nat → Tip
  | 0 | 1 => ⟨0, 0⟩
  | 2 => ⟨1, 2⟩
  | 3 => ⟨2, 3⟩
  | 4 => ⟨2, 4⟩
  | 5 => ⟨3, 5⟩
  | 6 => ⟨3, 6⟩
  | 7 => ⟨4, 7⟩
  | 8 => ⟨4, 8⟩
  | _ => ⟨5, 9⟩

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 s) (vigor 1900-01-01). Maximum typology by household size: T1/2, T2/4, T3/6, T3/6, T4/8, T4/8, T5/9, T5/9, T6 (9 or more). -/
def maxTip : Nat → Tip
  | 0 | 1 => ⟨1, 2⟩
  | 2 => ⟨2, 4⟩
  | 3 => ⟨3, 6⟩
  | 4 => ⟨3, 6⟩
  | 5 => ⟨4, 8⟩
  | 6 => ⟨4, 8⟩
  | 7 => ⟨5, 9⟩
  | 8 => ⟨5, 9⟩
  | _ => ⟨6, 0⟩

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 s) (vigor 1900-01-01). The typology is adequate to a household of `size` if it lies between the minimum and maximum of the table. -/
def adequate (size : Nat) (t : Tip) : Bool := (minTip size).le t && t.le (maxTip size)

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 v) (vigor 1900-01-01). Over-occupation: below the adequate (minimum) typology. -/
def sobreocupacao (size : Nat) (t : Tip) : Bool := !(minTip size).le t

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 u) (vigor 1900-01-01). Under-occupation: above the adequate (maximum) typology. -/
def subocupacao (size : Nat) (t : Tip) : Bool := !t.le (maxTip size)

/-- Source: Regulamento 47/2025 [decreto] art. 3 n.º 1 g) (vigor 1900-01-01). Single-parent household: one ascending relative (or collateral up to the 2nd degree, or equivalent) living with the holders of the child benefit. -/
def monoparental (singleAdult kinWithinSecondDegreeOrEquiv livesWithAbonoHolders : Bool) : Bool :=
  singleAdult && kinWithinSecondDegreeOrEquiv && livesWithAbonoHolders

theorem capitation_mono (n : Nat) : capitationFactor n ≤ capitationFactor (n + 1) := by
  match n with
  | 0 | 1 | 2 | 3 | 4 | 5 => decide
  | n + 6 => simp [capitationFactor]

/-- Each extra member adds less than the previous one (5, 4, 3, 2, 1 points, then 0). -/
theorem capitation_concave :
    ∀ n, n < 8 → capitationFactor (n + 2) - capitationFactor (n + 1) ≥
      capitationFactor (n + 3) - capitationFactor (n + 2) := by decide

/-- Nothing in alínea k) floors the RMC at zero. -/
theorem rmc_can_be_negative : rmcLocal 0 50000 2 1 0 0 false < 0 := by decide

/-- A disabled dependent gets both deductions (k) iv)): 20 % of the IAS. -/
theorem disabled_dependent_cumulates : deductionMilli 1 1 0 false 0 = 20000 := by decide

theorem typology_min_le_max : ∀ n, n < 12 → (minTip n).le (maxTip n) = true := by decide

theorem typology_monotone : ∀ n, n < 12 →
    (minTip n).le (minTip (n + 1)) = true ∧ (maxTip n).le (maxTip (n + 1)) = true := by decide

/-- No gaps: the minimum for `n+1` people never exceeds the maximum for `n`. -/
theorem typology_no_gaps : ∀ n, n < 12 → (minTip (n + 1)).le (maxTip n) = true := by decide

/-- The minimum typology houses exactly the household, for 2 to 9 people. -/
theorem typology_min_exact : ∀ n, 2 ≤ n → n ≤ 9 → (minTip n).capacity = n := by
  intro n h1 h2
  match n, h1, h2 with
  | 2, _, _ | 3, _, _ | 4, _, _ | 5, _, _ | 6, _, _ | 7, _, _ | 8, _, _ | 9, _, _ => rfl

/-- The table is a partition: adequate, over- and under-occupied exclude each other. -/
theorem occupation_exclusive (n : Nat) (t : Tip) :
    adequate n t = true → sobreocupacao n t = false ∧ subocupacao n t = false := by
  simp [adequate, sobreocupacao, subocupacao]

/-! ## Art. 8 — Impedimentos -/

/-- Facts relevant to the impediments. -/
structure ImpedimentFacts where
  /-- holds a dwelling in Moita or a neighbouring concelho (owner, usufructuary, tenant, other title) -/
  holdsDwellingNearby : Bool
  dwellingAdequate : Bool
  thirdPartyPermanentResidence : Bool
  /-- n.º 5: inadequacy, third-party residence or partial holding invoked/proved -/
  art8n5Invoked : Bool
  presidentGrantsAccess : Bool
  publicHousingSupport : Bool
  /-- exceptions of art. 14 Lei 81/2014 with art. 5 n.º 1 a) -/
  art8bException : Bool
  /-- art. 29 n.º 1 Lei 81/2014 situation -/
  lei81art29n1 : Bool
  /-- date of a sanctionable act of n.º 2 a) or b) (fraud, cession), if any -/
  sanctionDate : Option Date
  otherImpedimentByCamara : Bool
  /-- n.º 4: cessation of a) / b) proved by the contract date -/
  cessationProvedByContract : Bool

/-- Source: Regulamento 47/2025 [decreto] art. 8 n.º 1 a) n.º 5 (vigor 1900-01-01). Impediment a): holding an adequate dwelling nearby that is not the permanent residence of entitled third parties; if n.º 5 is invoked, the Presidente's decision governs. -/
def impA (f : ImpedimentFacts) : Bool :=
  if f.art8n5Invoked then !f.presidentGrantsAccess
  else f.holdsDwellingNearby && f.dwellingAdequate && !f.thirdPartyPermanentResidence

/-- Source: Regulamento 47/2025 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Sanction impediment: a fraud or cession act in the two years before the opening of the procedure or the application. -/
def impSanction (f : ImpedimentFacts) (ref : Date) : Bool :=
  match f.sanctionDate with
  | none => false
  | some e => withinBefore e ref 24

/-- Source: Regulamento 47/2025 [decreto] art. 8 n.º 1, 2, 3, 4 (vigor 1900-01-01). Impeded from taking or keeping the tenancy: a) or b) (unless cessation proved by the contract date, n.º 4), c), the two-year sanction, or another impediment set by the Câmara. -/
def impedido (f : ImpedimentFacts) (ref : Date) : Bool :=
  (((impA f) || (f.publicHousingSupport && !f.art8bException)) && !f.cessationProvedByContract)
    || f.lei81art29n1 || impSanction f ref || f.otherImpedimentByCamara

/-- Source: Regulamento 47/2025 [decreto] art. 8 n.º 6 (vigor 1900-01-01). The tenant reports an impediment within 30 working days of its occurrence. -/
def impedimentReportInTime (occurrence report : Date) : Bool :=
  decide (report.toDays ≤ diasUteis occurrence 30)

/-- Cessation under n.º 4 cures a) and b) but not c), the sanction or the Câmara impediment. -/
theorem art8_cessation_scope (f : ImpedimentFacts) (ref : Date) (h : f.cessationProvedByContract = true) :
    impedido f ref = (f.lei81art29n1 || impSanction f ref || f.otherImpedimentByCamara) := by
  simp [impedido, h]

/-! ## Art. 12 — Atribuição; tie-break -/

/-- Lexicographic "strictly greater" on lists of keys. -/
def lexGT : List Int → List Int → Bool
  | x :: xs, y :: ys => decide (x > y) || (decide (x = y) && lexGT xs ys)
  | _, _ => false

/-- A candidate as seen by art. 12. -/
structure Candidate where
  score : Int
  perCapitaIncome : Cents
  n65 : Nat
  nDisabledOrChronic : Nat
  singleParent : Bool
  entry : Date

/-- Source: Regulamento 47/2025 [decreto] art. 12 n.º 1 n.º 2 a) to e) (vigor 1900-01-01). Ranking key: higher score, then lower per-capita income, more members aged 65+, more disabled or chronically ill, single-parent first, earlier entry date. -/
def rankKey (c : Candidate) : List Int :=
  [c.score, -c.perCapitaIncome, c.n65, c.nDisabledOrChronic, if c.singleParent then 1 else 0,
   -(c.entry.key : Int)]

/-- Source: Regulamento 47/2025 [decreto] art. 12 n.º 1 n.º 2 (vigor 1900-01-01). `a` is allocated before `b`. -/
def ranksBefore (a b : Candidate) : Bool := lexGT (rankKey a) (rankKey b)

theorem lexGT_asymm : ∀ a b : List Int, lexGT a b = true → lexGT b a = false
  | [], _, h => by simp [lexGT] at h
  | _ :: _, [], h => by simp [lexGT] at h
  | x :: xs, y :: ys, h => by
    simp only [lexGT, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [lexGT, Bool.or_eq_false_iff, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    rcases h with h | ⟨rfl, h⟩
    · exact ⟨by omega, Or.inl (by omega)⟩
    · exact ⟨by omega, Or.inr (lexGT_asymm xs ys h)⟩

theorem lexGT_total : ∀ a b : List Int, a.length = b.length →
    lexGT a b = true ∨ lexGT b a = true ∨ a = b
  | [], [], _ => Or.inr (Or.inr rfl)
  | x :: xs, y :: ys, h => by
    have hl : xs.length = ys.length := by simpa using h
    simp only [lexGT, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, List.cons.injEq]
    rcases Int.lt_trichotomy x y with hxy | rfl | hxy
    · exact Or.inr (Or.inl (Or.inl hxy))
    · rcases lexGT_total xs ys hl with h1 | h1 | h1
      · exact Or.inl (Or.inr ⟨rfl, h1⟩)
      · exact Or.inr (Or.inl (Or.inr ⟨rfl, h1⟩))
      · exact Or.inr (Or.inr ⟨rfl, h1⟩)
    · exact Or.inl (Or.inl hxy)
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h

/-- The tie-break never puts both candidates first. -/
theorem ranks_asymm (a b : Candidate) (h : ranksBefore a b = true) : ranksBefore b a = false :=
  lexGT_asymm _ _ h

/-- The tie-break decides every case except candidates equal on all criteria. -/
theorem ranks_total (a b : Candidate) :
    ranksBefore a b = true ∨ ranksBefore b a = true ∨ rankKey a = rankKey b :=
  lexGT_total _ _ (by simp [rankKey])

/-- Two candidates equal on a) to d) who entered on the same day stay tied: e) is a date, not a time. -/
theorem tie_survives_same_day (a : Candidate) :
    ranksBefore a { a with entry := ⟨a.entry.y, a.entry.m, a.entry.d⟩ } = false := by
  cases a with
  | mk s p n d sp e =>
    cases e
    simp only [ranksBefore, rankKey]
    exact lexGT_asymm_self _
where
  lexGT_asymm_self : ∀ l : List Int, lexGT l l = false
    | [] => rfl
    | x :: xs => by simp [lexGT, lexGT_asymm_self xs]

/-! ## Art. 13 and 20 — Candidature and validity -/

/-- Source: Regulamento 47/2025 [decreto] art. 13 n.º 5 (vigor 1900-01-01). One candidature per household. -/
def mayFileCandidature (existingCandidatures : Nat) : Bool := existingCandidatures == 0

/-- Source: Regulamento 47/2025 [decreto] art. 13 n.º 5 (vigor 1900-01-01). A candidature is valid for 12 months; re-evaluation may be asked within that period after substantial changes. -/
def reevaluationAllowed (submitted asked : Date) (substantialChange : Bool) : Bool :=
  substantialChange && decide (submitted ≤ asked) && decide (asked < addMonths submitted 12)

/-- Source: Regulamento 47/2025 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Admitted candidatures and their classification are valid for one year from submission or last alteration. -/
def candidatureValid (submittedOrAltered d : Date) : Bool :=
  decide (submittedOrAltered ≤ d) && decide (d < addMonths submittedOrAltered 12)

/-- Source: Regulamento 47/2025 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Changes within validity (residence, household, income) must be reported; the new date restarts validity. -/
def validityAnchor (submitted : Date) (lastReportedChange : Option Date) : Date :=
  lastReportedChange.getD submitted

/-! ## Art. 14 — Apreciação liminar -/

/-- Source: Regulamento 47/2025 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Liminar appreciation within 30 working days of receipt. -/
def liminarDeadline (receipt : Date) : Nat := diasUteis receipt 30

/-- Source: Regulamento 47/2025 [decreto] art. 14 n.º 2 n.º 3 (vigor 1900-01-01). Correction period: 10 working days from notification, extended by `extension` working days when a justified request is granted. -/
def correctionDeadline (notified : Date) (justifiedExtension : Bool) (extension : Nat) : Nat :=
  diasUteis notified (10 + if justifiedExtension then extension else 0)

/-- Source: Regulamento 47/2025 [decreto] art. 14 n.º 2 n.º 5 (vigor 1900-01-01). Liminar rejection: false declarations or forged documents, or the deficiency not cured by the deadline. -/
def liminarRejection (falseOrForged deficient cured : Bool) : Bool :=
  falseOrForged || (deficient && !cured)

/-! ## Art. 16 — Exclusão -/

/-- Exclusion grounds of art. 16 n.º 1. -/
inductive Ground16 where
  /-- a) unjustified refusal of rehousing in Moita in the last 12 months -/
  | refusedRehousing
  /-- b) withdrawal -/
  | withdrew
  /-- c) culpably false or wrong declarations, or wilful omission -/
  | falseDeclarations
  deriving DecidableEq

/-- Source: Regulamento 47/2025 [decreto] art. 16 n.º 1 a) b) c) (vigor 1900-01-01). Ground for exclusion of an accepted candidature, judged on `d`. -/
def excluded16 (refusalDate : Option Date) (refusalUnjustified withdrew falseDecl : Bool) (d : Date) : Bool :=
  (match refusalDate with
   | none => false
   | some r => refusalUnjustified && withinBefore r d 12) || withdrew || falseDecl

/-- Source: Regulamento 47/2025 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Notice of intended exclusion within 30 working days of the appreciation. -/
def exclusionNoticeDeadline (appreciation : Date) : Nat := diasUteis appreciation 30

/-- Source: Regulamento 47/2025 [decreto] art. 16 n.º 4 n.º 5 (vigor 1900-01-01). Bar on a new
candidature in months, by the letter of art. 16 alone: one year, except "alínea e)" of n.º 1, which
does not exist. The two-year bar of Lei 81/2014 art. 29 n.º 1 a) applies apart from it. -/
def bar16Literal (_ : Ground16) : Nat := 12

/-- Source: Regulamento 47/2025 [decreto] art. 16 n.º 4 n.º 5 (vigor 1900-01-01). Same, reading "alínea e)" as al. c) (the ground matching art. 8 n.º 2): two years for false declarations. -/
def bar16Intended : Ground16 → Nat
  | .falseDeclarations => 24
  | _ => 12

/-- A new candidature on `d` after exclusion on `excl` for ground `g`, given the fraud date
(art. 8 n.º 2 still applies), under a given bar. -/
def mayReapply (bar : Ground16 → Nat) (g : Ground16) (excl : Date) (fraud : Option Date) (d : Date) : Bool :=
  decide (addMonths excl (bar g) ≤ d) &&
    !(match fraud with | none => false | some e => withinBefore e d 24)

/-- Finding (art. 16 n.º 5): the reference to "alínea e)" is wrong, since n.º 1 ends at c). In this
model the literal and the corrected reference differ on a new candidature of 1 April 2027, after
fraud on 3 March 2025 and exclusion on 2 June 2025. The two-year bar of Lei 81/2014 art. 29 n.º 1 a)
applies in both and is not modelled. -/
theorem art16_literal_vs_intended :
    mayReapply bar16Literal .falseDeclarations ⟨2025, 6, 2⟩ (some ⟨2025, 3, 3⟩) ⟨2027, 4, 1⟩ = true ∧
    mayReapply bar16Intended .falseDeclarations ⟨2025, 6, 2⟩ (some ⟨2025, 3, 3⟩) ⟨2027, 4, 1⟩ = false := by
  decide

/-! ## Art. 18 and 19 — Lists -/

/-- Source: Regulamento 47/2025 [decreto] art. 18 n.º 3 (vigor 1900-01-01). Classification and entry in the list within 30 working days of receipt of the request or of the missing documents. -/
def listingDeadline (receiptOrDocs : Date) : Nat := diasUteis receiptOrDocs 30

/-- Source: Regulamento 47/2025 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Candidates have 10 working days from notification of the list to comment. -/
def listCommentDeadline (notified : Date) : Nat := diasUteis notified 10

/-- Source: Regulamento 47/2025 [decreto] art. 19 n.º 5 n.º 7 (vigor 1900-01-01). An admitted candidature may be excluded at any time for an art. 8 impediment or for false declarations, wilful omission or fraud (after prior hearing). -/
def excluded19 (impediment fraudOrFalse priorHearingHeld : Bool) : Bool :=
  (impediment || fraudOrFalse) && priorHearingHeld

/-- Source: Regulamento 47/2025 [decreto] art. 19 n.º 8 (vigor 1900-01-01). A vacant habitable dwelling is allocated, where possible, within 30 working days of becoming available. -/
def vacantAllocatedInTime (available allocated : Date) (possible : Bool) : Bool :=
  !possible || decide (allocated.toDays ≤ diasUteis available 30)

/-! ## Art. 21 — Listagem trimestral -/

/-- Source: Regulamento 47/2025 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The next quarterly update is three months after the previous publication. -/
def nextUpdate (pub : Date) : Date := addMonths pub 3

/-- Source: Regulamento 47/2025 [decreto] art. 21 n.º 2 a) (vigor 1900-01-01). A candidate admitted on `adm` is added at the update following publication `pub` if admitted within the 60 days after it. -/
def addedAtUpdate (pub adm : Date) : Bool :=
  decide (pub.toDays ≤ adm.toDays) && decide (adm.toDays ≤ pub.toDays + 60)

/-- Source: Regulamento 47/2025 [decreto] art. 21 n.º 4 (vigor 1900-01-01). 10 working days to comment on each updated list. -/
def updateCommentDeadline (published : Date) : Nat := diasUteis published 10

/-- Finding (depends on the reading): if art. 21 n.º 2 a) is the only way into the list, a candidate
admitted on 14 March 2025, after a publication on 2 January 2025, is outside that window and before
the next update (2 April 2025), so in no window. There is no defect if later admissions enter in the
following update. -/
theorem art21_gap :
    addedAtUpdate ⟨2025, 1, 2⟩ ⟨2025, 3, 14⟩ = false ∧
    (⟨2025, 3, 14⟩ : Date) < nextUpdate ⟨2025, 1, 2⟩ ∧
    addedAtUpdate (nextUpdate ⟨2025, 1, 2⟩) ⟨2025, 3, 14⟩ = false := by
  decide

/-! ## Art. 22 — Renovação -/

/-- Source: Regulamento 47/2025 [decreto] art. 22 n.º 1 n.º 3 (vigor 1900-01-01). Renewal may be filed once one year has passed from admission (or alteration) and no later than 30 working days after. -/
def renewalWindow (admittedOrAltered d : Date) (circumstancesPersist : Bool) : Bool :=
  let opens := addMonths admittedOrAltered 12
  circumstancesPersist && decide (opens ≤ d) && decide (d.toDays ≤ diasUteis opens 30)

/-- Source: Regulamento 47/2025 [decreto] art. 22 n.º 5 (vigor 1900-01-01). Without timely renewal the candidature is excluded and a new one is barred for one year from the date renewal was due. -/
def newCandidatureAllowedAfterLapse (admittedOrAltered d : Date) : Bool :=
  decide (addMonths (addMonths admittedOrAltered 12) 12 ≤ d)

/-- Observation: art. 20 counts validity from submission, art. 22 opens renewal one year after
admission. Submitted 2 January 2025, admitted 3 March 2025: on 2 February 2026 the candidature has
lapsed and renewal is not yet open. -/
theorem art20_22_lapse :
    candidatureValid ⟨2025, 1, 2⟩ ⟨2026, 2, 2⟩ = false ∧
    renewalWindow ⟨2025, 3, 3⟩ ⟨2026, 2, 2⟩ true = false := by
  refine ⟨by decide, ?_⟩
  simp [renewalWindow]
  decide

/-! ## Art. 24 — Contrato -/

/-- Source: Regulamento 47/2025 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Married or de facto partners are both holders of the contract. -/
def contractHolders (marriedOrUnion : Bool) : Nat := if marriedOrUnion then 2 else 1

/-- Mandatory contents of the contract (art. 24 n.º 4 a) to l)). -/
structure ContractContents where
  legalRegime : Bool
  landlordAndRepresentative : Bool
  tenantsAndHousehold : Bool
  dwelling : Bool
  term : Bool
  initialRentAndUpdate : Bool
  paymentTimePlaceForm : Bool
  /-- h) periodicity of income declarations, in months -/
  declarationPeriodMonths : Nat
  unsupportedRentReference : Bool
  regulationAcknowledged : Bool
  date : Bool
  occupationDeadline : Bool

/-- Source: Regulamento 47/2025 [decreto] art. 24 n.º 4 a) to l) (vigor 1900-01-01). The contract contains every listed element, with income declarations at most every two years. -/
def contractComplete (c : ContractContents) : Bool :=
  c.legalRegime && c.landlordAndRepresentative && c.tenantsAndHousehold && c.dwelling && c.term &&
  c.initialRentAndUpdate && c.paymentTimePlaceForm && decide (c.declarationPeriodMonths ≤ 24) &&
  c.unsupportedRentReference && c.regulationAcknowledged && c.date && c.occupationDeadline

/-- Source: Regulamento 47/2025 [decreto] art. 24 n.º 3 (vigor 1900-01-01). The contract may be signed only if all access conditions hold on that date. -/
def maySign (accessConditionsOnSigningDate : Bool) : Bool := accessConditionsOnSigningDate

/-- Source: Regulamento 47/2025 [decreto] art. 24 n.º 7 (vigor 1900-01-01). Documents requested before the contract are due within 15 working days of notification. -/
def preContractDocsDeadline (notified : Date) : Nat := diasUteis notified 15

/-! ## Art. 25 — Desistência / exclusão -/

/-- Facts for art. 25. -/
structure WithdrawalFacts where
  refusedOrDidNotOccupy : Bool
  justImpedimentOccupy : Bool
  refusedAllAvailable : Bool
  /-- n.º 2 and 3: inadequacy for accessibility or health, proved by medical certificate and inspection -/
  refusalGroundedInadequacy : Bool
  absentForSigning : Bool
  justImpedimentSigning : Bool
  docsNotSubmitted : Bool
  fraudAfterHomologation : Bool

/-- Source: Regulamento 47/2025 [decreto] art. 25 n.º 1 a) to e) n.º 2 n.º 3 (vigor 1900-01-01). The candidate is deemed to have withdrawn. -/
def deemedWithdrawn (f : WithdrawalFacts) : Bool :=
  (f.refusedOrDidNotOccupy && !f.justImpedimentOccupy) ||
  (f.refusedAllAvailable && !f.refusalGroundedInadequacy) ||
  (f.absentForSigning && !f.justImpedimentSigning) ||
  f.docsNotSubmitted || f.fraudAfterHomologation

/-- Source: Regulamento 47/2025 [decreto] art. 25 n.º 4 (vigor 1900-01-01). After an unfounded refusal a new candidature is possible two years after the refusal. -/
def mayReapplyAfterRefusal (refusal d : Date) : Bool := decide (addMonths refusal 24 ≤ d)

/-! ## Art. 26 — Prazo -/

/-- Source: Regulamento 47/2025 [decreto] art. 26 (vigor 1900-01-01). Duration in months: ten years unless the law sets another, renewed automatically for equal periods; end of the `k`-th renewal. -/
def contractEnd (start : Date) (lawDurationMonths : Option Nat) (renewals : Nat) : Date :=
  addMonths start (lawDurationMonths.getD 120 * (renewals + 1))

/-! ## Art. 27 — Valor da renda -/

/-- Source: Regulamento 47/2025 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Minimum rent: 1 % of the IAS, rounded down to the cent. -/
def rendaMinima (ias : Cents) : Cents := ias / 100

/-- Source: Regulamento 47/2025 [decreto] art. 27 n.º 2 n.º 3 n.º 4 (vigor 1900-01-01). Supported rent: the Lei 81/2014 formula capped at the maximum renda condicionada and floored at 1 % of the IAS. -/
def rendaApoiada (rendaFormula maxCondicionada ias : Cents) : Cents :=
  max (rendaMinima ias) (min rendaFormula maxCondicionada)

/-- Source: Regulamento 47/2025 [decreto] art. 27 n.º 10 n.º 11 (vigor 1900-01-01). Rent charged: the maximum real rent of the contract while updated income declarations of the whole household are missing or incomplete after written notice, otherwise the supported rent. -/
def rendaCobrada (apoiada maxReal : Cents) (declarationsMissingAfterNotice : Bool) : Cents :=
  if declarationsMissingAfterNotice then maxReal else apoiada

/-- Source: Regulamento 47/2025 [decreto] art. 27 n.º 5 (vigor 1900-01-01). A period granted to tenants for documents must be at least 30 working days. -/
def docsPeriodOk (grantedWorkingDays : Nat) : Bool := decide (30 ≤ grantedWorkingDays)

/-- Source: Regulamento 47/2025 [decreto] art. 27 n.º 12 (vigor 1900-01-01). A change of rent may apply only from 30 working days after the written communication. -/
def changeNoticeEnds (communicated : Date) : Nat := diasUteis communicated 30

theorem rendaApoiada_bounds (f m ias : Cents) (h : rendaMinima ias ≤ m) :
    rendaMinima ias ≤ rendaApoiada f m ias ∧ rendaApoiada f m ias ≤ m := by
  unfold rendaApoiada; unfold Cents at *; omega

/-! ## Art. 28 — Vencimento -/

/-- Source: Regulamento 47/2025 [decreto] art. 28 n.º 1 n.º 2 (vigor 1900-01-01). Due date of a rent: the contract date for the first one, otherwise the first business day of the month it refers to. -/
def rentDue (contract : Date) (month : Date) (isFirst : Bool) : Nat :=
  if isFirst then contract.toDays else firstBizOfMonth month

/-- Source: Regulamento 47/2025 [decreto] art. 28 n.º 2 (vigor 1900-01-01). Payment deadline: the eighth business day of the month of the due date. -/
def payBy (month : Date) : Nat := addC pt.biz (firstBizOfMonth month) 7

/-- Source: Regulamento 47/2025 [decreto] art. 28 n.º 5 n.º 6 (vigor 1900-01-01). Late-payment regime applies unless the non-payment results from an income change communicated within two months of the due date. -/
def lateRegimeApplies (dueDate : Date) (incomeChange : Bool) (communicated : Option Date) : Bool :=
  !(incomeChange && match communicated with
    | none => false
    | some c => decide (c ≤ addMonths dueDate 2))

/-- Source: Regulamento 47/2025 [decreto] art. 28 n.º 5 a) (vigor 1900-01-01). Moratory indemnity: 20 % of what is owed, unless the contract is terminated for non-payment; rounded down to the cent. -/
def indemnity (owed : Cents) (resolvedForNonPayment applies : Bool) : Cents :=
  if applies && !resolvedForNonPayment then owed * 20 / 100 else 0

/-- Source: Regulamento 47/2025 [decreto] art. 28 n.º 5 b) c) (vigor 1900-01-01). A certidão de dívida for tax enforcement is issued when the delay exceeds three months and the prior notice (at most 10 working days) has run without payment. -/
def certidaoDivida (oldestDue today : Date) (noticeDeadlinePassedUnpaid applies : Bool) : Bool :=
  applies && decide (addMonths oldestDue 3 < today) && noticeDeadlinePassedUnpaid

/-- Source: Regulamento 47/2025 [decreto] art. 28 n.º 5 c) (vigor 1900-01-01). The payment period given in the prior notice is at most 10 working days. -/
def certidaoNoticeOk (grantedWorkingDays : Nat) : Bool := decide (grantedWorkingDays ≤ 10)

/-- There are always at least eight calendar days between the due date and the payment deadline. -/
theorem payBy_after_due (month : Date) : firstBizOfMonth month + 7 ≤ payBy month :=
  addC_ge _ _ _

/-! ## Art. 29 — Plano de pagamento -/

/-- Source: Regulamento 47/2025 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Amount of the plan: arrears plus the 20 % indemnity (rounded down to the cent). -/
def planTotal (arrears : Cents) : Cents := arrears + arrears * 20 / 100

/-- Source: Regulamento 47/2025 [decreto] art. 29 n.º 2 n.º 3 (vigor 1900-01-01). A valid plan: 1 to 72 monthly instalments, each at least 20 €, adding up to the total. -/
def validPlan (arrears : Cents) (inst : List Cents) : Bool :=
  decide (1 ≤ inst.length) && decide (inst.length ≤ 72) && inst.all (fun x => decide (2000 ≤ x)) &&
    decide (inst.foldr (· + ·) 0 = planTotal arrears)

/-- Source: Regulamento 47/2025 [decreto] art. 29 n.º 5 n.º 6 (vigor 1900-01-01). Grounds for termination: refusing the plan, or missing an instalment without justification unless everything owed is paid. -/
def planTermination (refusedPlan missedInstalment justified paidAll : Bool) : Bool :=
  refusedPlan || (missedInstalment && !justified && !paidAll)

/-- Source: Regulamento 47/2025 [decreto] art. 29 n.º 7 n.º 8 (vigor 1900-01-01). After a missed instalment the tenant is given at most 10 working days; unpaid at the end, a certidão de dívida is issued. -/
def planCertidao (grantedWorkingDays : Nat) (paidInTime : Bool) : Bool :=
  decide (grantedWorkingDays ≤ 10) && !paidInTime

theorem foldr_ge_of_all (l : List Cents) (h : l.all (fun x => decide (2000 ≤ x)) = true) (hl : 1 ≤ l.length) :
    2000 ≤ l.foldr (· + ·) 0 := by
  unfold Cents at *
  induction l with
  | nil => simp at hl
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.foldr_cons]
    cases xs with
    | nil => simp; omega
    | cons y ys =>
      have := ih h.2 (by simp)
      omega

/-- Observation: when arrears plus indemnity are under 20 €, no plan satisfies n.º 3. -/
theorem art29_small_debt_no_plan (arrears : Cents) (h : planTotal arrears < 2000) (inst : List Cents) :
    validPlan arrears inst = false := by
  apply Bool.eq_false_iff.mpr
  intro hc
  unfold validPlan at hc
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hc
  have := foldr_ge_of_all inst hc.1.2 hc.1.1.1
  unfold Cents at *
  omega

/-! ## Art. 30 — Atualização anual -/

/-- Source: Regulamento 47/2025 [decreto] art. 30 n.º 1 n.º 2 (vigor 1900-01-01). An update may be required one year after the contract, then one year after the previous update. -/
def updateDue (contract : Date) (lastUpdate : Option Date) (d : Date) : Bool :=
  decide (addMonths (lastUpdate.getD contract) 12 ≤ d)

/-- Source: Regulamento 47/2025 [decreto] art. 30 n.º 1 (vigor 1900-01-01), art. 31 n.º 10. Updated rent: rent × coefficient (per 100 000), with no increase while the dwelling is in bad or very bad state not attributable to the tenant. -/
def updatedRent (rent : Cents) (coefPer100k : Int) (badConditionNotTenant : Bool) : Cents :=
  let r := rent * coefPer100k / 100000
  if badConditionNotTenant then min rent r else r

/-- Source: Regulamento 47/2025 [decreto] art. 30 n.º 3 n.º 4 (vigor 1900-01-01). The update is communicated at least 30 working days in advance; amounts not updated for the Município's fault are not recovered. -/
def updateRecoverable (municipalityAtFault : Bool) : Bool := !municipalityAtFault

/-! ## Art. 31 — Revisão -/

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 1 n.º 3 (vigor 1900-01-01). Grounds for revision, at the request of the tenant or at any time by the Município: change in household or income, or a member newly reaching 60 % incapacity or age 65. -/
def revisionGround (householdOrIncomeChange newIncapacity60 newAge65 : Bool) : Bool :=
  householdOrIncomeChange || newIncapacity60 || newAge65

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Ordinary reassessment every two years. -/
def nextReassessment (last : Date) : Date := addMonths last 24

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 5 n.º 6 (vigor 1900-01-01). Missing documents (30 days from notification) or false declarations make the full real rent payable at once. -/
def rentAfterRevisionRequest (current realRent : Cents) (notified : Date) (delivered : Option Date)
    (falseDecl : Bool) : Cents :=
  let late := match delivered with
    | none => true
    | some d => decide (notified.addDays 30 < d)
  if late || falseDecl then realRent else current

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 7 (vigor 1900-01-01). The tenant communicates a change of household or income within 30 days. -/
def tenantCommunicationInTime (occurrence comm : Date) : Bool := decide (comm ≤ occurrence.addDays 30)

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 8 a) (vigor 1900-01-01). A higher rent is due in the second month after the month of receipt (on that month's due date, art. 28 n.º 2). -/
def increaseEffective (receipt : Date) : Nat := firstBizOfMonth (addMonths ⟨receipt.y, receipt.m, 1⟩ 2)

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 8 b) (vigor 1900-01-01). A lower rent applies after 30 working days. -/
def decreaseEffective (receipt : Date) : Nat := diasUteis receipt 30

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 9 (vigor 1900-01-01). Late communication with a resulting increase: the Município may claim 1.25 × the monthly difference for each month since the change (rounded down to the cent). -/
def lateSurcharge (paid due : Cents) (months : Nat) (communicatedLate : Bool) : Cents :=
  if communicatedLate && paid < due then 5 * (due - paid) * months / 4 else 0

/-- Source: Regulamento 47/2025 [decreto] art. 31 n.º 11 n.º 12 (vigor 1900-01-01). A revision asked by the tenant lasts while its cause persists; the end of the cause is reported within 10 working days. -/
def causeEndReportedInTime (causeEnded report : Date) : Bool := decide (report.toDays ≤ diasUteis causeEnded 10)

/-- Finding (depends on the reading): a letter sent 24 January 2025 and received 31 January 2025
makes the increase due on 3 March 2025 (art. 31 n.º 8 a)), before the 30 working days of notice of
art. 27 n.º 12 end. There is no defect if both periods must be met or if art. 31 prevails. -/
theorem art31_increase_before_notice :
    increaseEffective ⟨2025, 1, 31⟩ < changeNoticeEnds ⟨2025, 1, 24⟩ := by decide +kernel

/-- Observation: a decrease received the same day takes effect later than an increase would. -/
theorem art31_decrease_later_than_increase :
    increaseEffective ⟨2025, 1, 31⟩ < decreaseEffective ⟨2025, 1, 31⟩ := by decide +kernel

theorem updatedRent_no_increase (rent : Cents) (c : Int) :
    updatedRent rent c true ≤ rent := by
  unfold updatedRent; unfold Cents at *; simp only [if_true]; omega

/-! ## Art. 32 — Utilização -/

/-- Source: Regulamento 47/2025 [decreto] art. 32 n.º 2 n.º 3 (vigor 1900-01-01). The dwelling's typology must be adequate to the household by the art. 3 s) table. -/
def adequateToHousehold (size : Nat) (t : Tip) : Bool := adequate size t

/-- Use facts for art. 32. -/
structure UseFacts where
  cessionOrStrangerCohabitation : Bool
  authorizedByCamara : Bool
  commercialOrIndustrial : Bool
  liberalOrCraftWork : Bool
  priorAuthorization : Bool

/-- Source: Regulamento 47/2025 [decreto] art. 32 n.º 5 n.º 6 n.º 7 (vigor 1900-01-01). Ground for termination: unauthorised cession or cohabitation, commercial/industrial use, or unauthorised liberal or craft work. -/
def useBreach (u : UseFacts) : Bool :=
  (u.cessionOrStrangerCohabitation && !u.authorizedByCamara) || u.commercialOrIndustrial ||
  (u.liberalOrCraftWork && !u.priorAuthorization)

/-- Source: Regulamento 47/2025 [decreto] art. 32 n.º 8 (vigor 1900-01-01). When a member (even the tenant) leaves for good, the others keep the tenancy if the change is reported within 10 working days. -/
def othersKeepTenancy (departure report : Date) : Bool := decide (report.toDays ≤ diasUteis departure 10)

end Law.Acts.Regulamento_47_2025.P013
