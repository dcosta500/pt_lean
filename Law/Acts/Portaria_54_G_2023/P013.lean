import Law.Common
import Law.Prazos.Auxiliares

/-!
# Portaria 54-G/2023 (Intervenção Setorial da Apicultura, PEPAC 2023-2027), part 13

## Articles formalized
[decreto] 6 (general obligations: 5-year document retention, 5-year non-alienation from payment, no double funding),
10 (eligibility for technical assistance: technician at >= 40 % affectation with qualification, >= 200 hives),
11 (eligible technician expense: annual pay times affectation rate, capped by the anexo II affectation and by
€ 40 013,38 per full-time technician; excluded items), 12 (specific obligations: 8 h / 50 % demonstration actions,
90 % beekeeper visits, 50 % establishment and UPP visits, report; unions: two 4 h trainings), 13 (80 % → 90 %),
18 (70 % → 90 % of anexo III unit costs), 21 (Vespa velutina beneficiaries; beekeepers need >= 750 hives),
25 (Vespa velutina support: 70 % → 90 % capped at € 10 000, 100 % capped at € 10 000; beekeepers € 2 000),
27 (transhumance beneficiaries; self-providers excluded), 31 (50 % → 90 %; € 10 000 / € 5 000 caps),
37 (quality analyses: OP 50 % cap € 5 000; associations 40 % cap € 4 000), 42 (€ 10 per queen, at most half the hives,
cap € 4 000), 47 (research projects: >= 90 % realization; < 50 % excludes next year), 54 (quality improvement: three
quotes above € 5 000 and lowest chosen; >= 90 % realization; < 50 % excludes next year), 55 (OP 50 %, associations
40 %, cap € 40 000), 57 (application window 15 Jan - 15 Feb before the apicultural year; 5 working days to pass to the
EA), 58 (10 working-day opinion; <= 5 working-day clarification under pain of rejection, suspending the period),
59 (5 working-day notices; silence on a partial reduction = acceptance), 60 (budget management: priority interventions,
proportional rate increase up to 90 %, reallocation order, proportional reduction), 61 (two amendment requests per
year with deadlines and conditions, <= 20 % total reduction, 7 working-day opinion), 62 (execution window 1 Aug - 31 Jul),
63 (at most 3 interim + 1 final payment request by 7 August; Vespa velutina 50 % communications; research 5 + 10
working days), 66 (non-payment for breach; 20 % reduction below 80 % execution; 5 % / 30 % deviation bands),
68 (15 June reporting deadlines).
Triaged: none.

## Modelling choices and readings
* Money in cents, rates in milli-percent. Percentages of money are floored to the cent (the text does not round).
* "Ano apícola" Y runs 1 Aug (Y-1) - 31 Jul Y (art. 3 n.º 1, defined locally with its own Source line).
* Support levels "de X %, podendo ir até ao limite máximo de 90 %" are modelled as: the rate actually applied is the
  art. 60 adjusted rate clamped to [X %, 90 %] (`taxaAplicada`); the euro caps are applied after the rate.
* Working-day deadlines use an input calendar `isWorkingDay`; the trigger day is excluded, the last day included.
* Art. 11: the € 40 013,38 cap is "relativo a um técnico a tempo completo"; it is read as prorated by the affectation
  rate (the same rate that scales the pay under n.º 3). The anexo II maximum affectation per hive count is
  "ver documento original" in the DB, so it is an input (`afetMaxAnexoII`).
* Art. 18: the anexo III unit amounts are "[...]" in the DB; their total for the application is an input.
* Art. 42: "metade das colmeias" with an odd hive count is floored (whole queens).
* Art. 25: the two € 10 000 caps of n.º 2 a) and b) are read as separate (each "por beneficiário" in its alínea).
* Art. 66 n.º 4: the deviation is (presented − established) / established; the text does not say the base.
  b) "redução na ajuda apurada de valor igual à diferença" is read as paying established − (presented − established).
* Art. 6 c) "cinco anos após o final de cada ano": read as civil years; documents of year Y kept to 31 Dec (Y+5).
* Judgement facts (qualification of the technician, "boa ordem", conformity with the Manual) are `Bool` inputs.

## Notes (not findings)
* Art. 25 n.º 3 cites "alínea a) do artigo 23.º"; art. 23 only has alíneas inside n.º 1. The meaning (n.º 1 a)) is
  clear, and art. 23 n.º 2 independently bars n.º 1 b) expenses for beekeepers.
* Art. 60 n.º 6 a)-f) lists exactly the six non-priority interventions of art. 2 (`ordem60_cobre_nao_prioritarias`);
  d) writes «Análise da qualidade do mel» where art. 2 e) reads «Análises de qualidade do mel», a naming slip.
* Art. 42: the € 4 000 cap binds from 400 queens (800 hives) on (`apoio42_cap`).
* Art. 25 n.º 2 b) grants 100 %, above the 90 % ceiling of art. 60 n.º 3; that ceiling applies to the priority
  interventions only, and Vespa velutina is non-priority (art. 60 n.º 2), so there is no clash.
* Art. 63 carries vigor 2021-03-29 in the DB, earlier than the portaria (2023-02-27): a DB artefact.
* Art. 57 n.º 3 and 62 are derogated for the 2023 (and, for 57, 2024) apicultural years by art. 71; the ordinary rule
  is modelled, with an `excecao71` flag on 57.

## Findings
* Art. 54 n.º 1 c) with art. 66 n.ºs 1 and 2 (depends on the reading): the beneficiary must «Ter uma
  taxa de realização de, pelo menos, 90 % do total da despesa aprovada na candidatura»; art. 66
  n.º 1 says «O incumprimento de qualquer obrigação prevista na presente portaria determina o não
  pagamento do apoio»; n.º 2 only cuts 20 % «Quando o grau de execução financeira de uma intervenção
  for inferior a 80 %», and nothing from 80 % up. No number orders n.ºs 1 and 2. The comparison
  takes the realization rate as the financial execution degree of n.º 3 (equal when the support rate
  is fixed).
  - If n.º 1 also covers this quantitative obligation, the two give opposite outcomes for the
    «Melhoria da qualidade» intervention on every execution above 0 % and below 90 %: at 85 % n.º 2
    pays in full and n.º 1 pays nothing; at 75 % n.º 2 pays 80 % and n.º 1 nothing
    (`execucao54_conflito`, `execucao54_conflito_abaixo80`), and n.º 2 never applies to it
    (`reducao66_morta_para54`).
  - If n.º 2 is the special rule for under-execution and displaces n.º 1, `apoioAposExecucao66`
    alone decides and the defect disappears. So it does if the two rates measure different things.

## Left out
Art. 6 a), b), d) (procedural duties: reporting form, single bank account, submitting to controls), art. 11 n.º 2
composition of the pay (an input), art. 12 n.º 1 d) / art. 47 n.º 1 a)-c) / art. 61 n.º 3 form duties, the DGADR
decision itself (art. 59 n.º 4), art. 60 n.º 1 and n.º 8 (procedural), the EU regulations cited.
-/

namespace Law.Acts.Portaria_54_G_2023.P013

open Law
open Law.Prazos (dentroDeDiasUteis porData)

/-! ## Helpers -/

/-- `r` milli-percent of `x` cents, floored to the cent. -/
def pct (x : Cents) (r : Rate) : Cents := x * r / 100000

/-- `b` is not before the trigger `a`, nor after the last of the `k` working days that follow it. -/
def withinWd (isWorkingDay : Date → Bool) (a b : Date) (k : Nat) : Bool :=
  decide (a ≤ b) && dentroDeDiasUteis (porData isWorkingDay) a k b

/-- The periods of 5, 7 and 10 working days used below end here on a Friday, and Saturday is late.
-/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (withinWd util ⟨2026, 1, 9⟩ · 5) = [true, false] ∧
    [⟨2026, 1, 16⟩, ⟨2026, 1, 17⟩].map (withinWd util ⟨2026, 1, 7⟩ · 7) = [true, false] ∧
    [⟨2026, 1, 23⟩, ⟨2026, 1, 24⟩].map (withinWd util ⟨2026, 1, 9⟩ · 10) = [true, false] := by
  decide +kernel

/-- Source: Portaria 54-G/2023 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Apicultural year Y: 1 August of Y-1 to
31 July of Y. -/
def anoApicolaInicio (Y : Nat) : Date := ⟨Y - 1, 8, 1⟩
def anoApicolaFim (Y : Nat) : Date := ⟨Y, 7, 31⟩

/-- Support-level clamp: the rate after the art. 60 adjustment, kept within [base, max]. -/
def taxaAplicada (base maxR ajustada : Rate) : Rate := max base (min maxR ajustada)

theorem taxaAplicada_bounds (base maxR a : Rate) (h : base ≤ maxR) :
    base ≤ taxaAplicada base maxR a ∧ taxaAplicada base maxR a ≤ maxR := by
  unfold taxaAplicada; unfold Rate at *; omega

/-- Percentage of `x` cents with an optional euro cap; monotone in the base. -/
def capped (v cap : Cents) : Cents := min v cap

/-! ## Art. 6 — general obligations -/

/-- Source: Portaria 54-G/2023 [decreto] art. 6 c) (vigor 1900-01-01). Supporting documents of civil year `y` must
be kept until 31 December of `y + 5`, unless a special law sets another period (`prazoEspecial`, in years). -/
def fimConservacao (y : Nat) (prazoEspecial : Option Nat := none) : Date :=
  ⟨y + prazoEspecial.getD 5, 12, 31⟩

/-- Source: Portaria 54-G/2023 [decreto] art. 6 g) (vigor 1900-01-01). Supported equipment may not be sold and must
stay functional for five years from its payment: a disposal on `t` breaches g) iff it is before payment + 5 years. -/
def violaInalienabilidade (pagamento t : Date) : Bool :=
  decide (t < { pagamento with y := pagamento.y + 5 })

/-- Source: Portaria 54-G/2023 [decreto] art. 6 e) (vigor 1900-01-01). Applying for other public support for the same
expenses is a breach; f) all beekeepers of the approved application must stay during execution, save approved
amendments. -/
def cumpreObrigacoes6 (outroApoioMesmaDespesa : Bool) (apicultoresSaidosSemAlteracao : Nat)
    (documentosConservados intervencoesExecutadas : Bool) : Bool :=
  !outroApoioMesmaDespesa && apicultoresSaidosSemAlteracao == 0 && documentosConservados && intervencoesExecutadas

/-! ## Art. 10 and 11 — technical assistance -/

/-- Source: Portaria 54-G/2023 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Eligibility: a contracted technician at
>= 40 % of full time (a), qualified as required by n.º 2 (input), and >= 200 SNIRA hives in the application (b). -/
def elegivel10 (afetacaoTecnico : Rate) (tecnicoQualificadoN2 : Bool) (colmeiasSNIRA : Nat) : Bool :=
  decide (afetacaoTecnico ≥ 40000) && tecnicoQualificadoN2 && decide (colmeiasSNIRA ≥ 200)

/-- Source: Portaria 54-G/2023 [decreto] art. 11 n.º 5 (vigor 2024-12-21). Annual cap for a full-time technician:
€ 40 013,38. -/
def capTecnicoTempoCompleto : Cents := 4001338

/-- Source: Portaria 54-G/2023 [decreto] art. 11 n.º 3 (vigor 2024-12-21). Eligible expense for one technician: the
annual pay (base + mandatory charges + regular items, n.º 2) times the affectation rate, the rate limited by the
anexo II maximum for the hive count (n.º 1 and 4), and capped by n.º 5 prorated to the affectation. -/
def despesaTecnico (remuneracaoAnual : Cents) (afetacao afetMaxAnexoII : Rate) : Cents :=
  let a := min afetacao (min afetMaxAnexoII 100000)
  min (pct remuneracaoAnual a) (pct capTecnicoTempoCompleto a)

/-- Source: Portaria 54-G/2023 [decreto] art. 11 n.º 6 (vigor 2024-12-21). Ineligible items: bonuses, fines,
coimas, financial sanctions, interest, non-mandatory charges, termination compensation, FCT contributions. -/
inductive ItemDespesa11 where
  | remuneracao | encargoObrigatorio | prestacaoRegular
  | premio | multa | coima | sancao | juros | encargoNaoObrigatorio | compensacaoCaducidade
  | indemnizacaoCessacao | fct
  deriving DecidableEq, Repr

def itemElegivel11 : ItemDespesa11 → Bool
  | .remuneracao | .encargoObrigatorio | .prestacaoRegular => true
  | _ => false

theorem despesaTecnico_le_cap (r : Int) (a m : Int) (ha : 0 ≤ a) (hm : 0 ≤ m) :
    despesaTecnico r a m ≤ capTecnicoTempoCompleto := by
  have h1 : 0 ≤ min a (min m 100000) := by omega
  have h2 : min a (min m 100000) ≤ 100000 := by omega
  have h3 : 4001338 * min a (min m 100000) / 100000 ≤ 4001338 := by
    apply Int.ediv_le_of_le_mul (by decide)
    have := Int.mul_le_mul_of_nonneg_left h2 (show (0:Int) ≤ 4001338 by decide)
    omega
  show min (pct r (min a (min m 100000))) (pct 4001338 (min a (min m 100000))) ≤ 4001338
  unfold pct
  exact Int.le_trans (Int.min_le_right _ _) h3

/-! ## Art. 12 — specific obligations of technical assistance -/

/-- Source: Portaria 54-G/2023 [decreto] art. 12 n.º 1 (vigor 1900-01-01). OP, associations and cooperatives: a)
demonstration actions >= 8 h in total with participation >= 50 % of the beekeepers; b) a technician visit to at least
one apiary of >= 90 % of the beekeepers; c) yearly visits to >= 50 % of extraction/processing establishments and
>= 50 % of UPP existing at the opening of the call; d) annual report with the last payment request. -/
def cumpre12n1 (horasDemonstracao apicultores participantes visitados estab estabVisitados upp uppVisitadas : Nat)
    (relatorioEntregue : Bool) : Bool :=
  decide (horasDemonstracao ≥ 8) && decide (2 * participantes ≥ apicultores)
  && decide (10 * visitados ≥ 9 * apicultores)
  && decide (2 * estabVisitados ≥ estab) && decide (2 * uppVisitadas ≥ upp) && relatorioEntregue

/-- Source: Portaria 54-G/2023 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Unions and federations: at least two
training actions for the technicians, each of at least 4 hours (a), and the training-needs report (b). -/
def cumpre12n2 (duracoesFormacoes : List Nat) (relatorioNecessidades : Bool) : Bool :=
  decide ((duracoesFormacoes.filter (· ≥ 4)).length ≥ 2) && relatorioNecessidades

/-! ## Support levels -/

/-- Source: Portaria 54-G/2023 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Technical assistance: reimbursement of
80 % of eligible expense, up to 90 % after the budget adjustment. -/
def apoio13 (despesa : Cents) (taxaAjustada : Rate) : Cents :=
  pct despesa (taxaAplicada 80000 90000 taxaAjustada)

/-- Source: Portaria 54-G/2023 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Varroa control: unit costs per hive;
70 % of the anexo III amounts (input total), up to 90 % under art. 60. -/
def apoio18 (montanteAnexoIII : Cents) (taxaAjustada : Rate) : Cents :=
  pct montanteAnexoIII (taxaAplicada 70000 90000 taxaAjustada)

/-- Beneficiary types used by arts. 21, 27, 37, 55. -/
inductive Benef where
  | op | assocCoop | apicultor | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 54-G/2023 [decreto] art. 21 (vigor 2026-03-06). Vespa velutina beneficiaries: OP (a),
associations and cooperatives (b), or a member beekeeper with a beekeeper number and >= 750 declared hives (c). -/
def elegivel21 (b : Benef) (membro numeroApicultor : Bool) (colmeias : Nat) : Bool :=
  match b with
  | .op | .assocCoop => true
  | .apicultor => membro && numeroApicultor && decide (colmeias ≥ 750)
  | .outro => false

/-- Source: Portaria 54-G/2023 [decreto] art. 25 n.º 2 (vigor 2026-03-06). Vespa velutina support. OP/associations:
art. 23 n.º 1 a) material at 70 % (→ 90 %) capped at € 10 000, plus n.º 1 b) sentinel equipment at 100 % capped at
€ 10 000; n.º 3: beekeepers, a) material only at 70 % (→ 90 %) capped at € 2 000. -/
def apoio25 (b : Benef) (despA despB : Cents) (taxaAjustada : Rate) : Cents :=
  let r := taxaAplicada 70000 90000 taxaAjustada
  match b with
  | .op | .assocCoop => capped (pct despA r) 1000000 + capped despB 1000000
  | .apicultor => capped (pct despA r) 200000
  | .outro => 0

theorem apoio25_max (b : Benef) (a d : Cents) (t : Rate) :
    apoio25 b a d t ≤ 2000000 ∧ (b = .apicultor → apoio25 b a d t ≤ 200000) := by
  cases b <;> simp only [apoio25, capped] <;> unfold Cents at * <;> constructor <;> intros <;> first | omega | simp_all

/-- Source: Portaria 54-G/2023 [decreto] art. 27 (vigor 2026-03-06). Transhumance beneficiaries as in art. 21
(n.º 1), excluding any entity that itself provides the hive-transport service (n.º 2). -/
def elegivel27 (b : Benef) (membro numeroApicultor : Bool) (colmeias : Nat) (prestaTransporte : Bool) : Bool :=
  !prestaTransporte &&
  match b with
  | .op | .assocCoop => true
  | .apicultor => membro && numeroApicultor && decide (colmeias ≥ 750)
  | .outro => false

/-- Source: Portaria 54-G/2023 [decreto] art. 31 (vigor 2025-08-07). Transhumance: 50 % (→ 90 %) of eligible
expense, capped at € 10 000 for OP/associations (n.º 3 a) and € 5 000 for beekeepers (n.º 3 b). -/
def apoio31 (b : Benef) (despesa : Cents) (taxaAjustada : Rate) : Cents :=
  let v := pct despesa (taxaAplicada 50000 90000 taxaAjustada)
  match b with
  | .op | .assocCoop => capped v 1000000
  | .apicultor => capped v 500000
  | .outro => 0

/-- Source: Portaria 54-G/2023 [decreto] art. 37 (vigor 1900-01-01). Quality analyses: OP 50 % (→ 90 %) capped at
€ 5 000 (n.º 2); associations and cooperatives 40 % (→ 90 %) capped at € 4 000 (n.º 3). -/
def apoio37 (b : Benef) (despesa : Cents) (taxaAjustada : Rate) : Cents :=
  match b with
  | .op => capped (pct despesa (taxaAplicada 50000 90000 taxaAjustada)) 500000
  | .assocCoop => capped (pct despesa (taxaAplicada 40000 90000 taxaAjustada)) 400000
  | _ => 0

/-- Source: Portaria 54-G/2023 [decreto] art. 42 (vigor 2026-03-06). Queens: € 10 per queen (n.º 1), at most half
the hives of the application, and at most € 4 000 per beneficiary (n.º 2). -/
def apoio42 (rainhas colmeias : Nat) : Cents :=
  ((min (min rainhas (colmeias / 2) * 1000) 400000 : Nat) : Int)

theorem apoio42_cap (q c : Nat) : apoio42 q c = 400000 ↔ q ≥ 400 ∧ c ≥ 800 := by
  unfold apoio42
  have : ((min (min q (c / 2) * 1000) 400000 : Nat) : Int) = 400000 ↔
      min (min q (c / 2) * 1000) 400000 = 400000 := by omega
  rw [this, Nat.min_def, Nat.min_def]
  split <;> split <;> omega

/-- Source: Portaria 54-G/2023 [decreto] art. 55 (vigor 2025-08-07). Quality improvement: OP 50 % (→ 90 %), and
associations/cooperatives 40 % (→ 90 %), both capped at € 40 000. -/
def apoio55 (b : Benef) (despesa : Cents) (taxaAjustada : Rate) : Cents :=
  match b with
  | .op => capped (pct despesa (taxaAplicada 50000 90000 taxaAjustada)) 4000000
  | .assocCoop => capped (pct despesa (taxaAplicada 40000 90000 taxaAjustada)) 4000000
  | _ => 0

/-- At the base rate an OP and an association with the same expense get different support (50 % vs 40 %) until
both reach the 90 % ceiling, where they coincide. -/
theorem apoio55_ceiling_equal (d : Cents) : apoio55 .op d 90000 = apoio55 .assocCoop d 90000 := by
  have h1 : taxaAplicada 50000 90000 90000 = 90000 := by decide
  have h2 : taxaAplicada 40000 90000 90000 = 90000 := by decide
  simp only [apoio55, h1, h2]

/-! ## Art. 47 and 54 — realization rates -/

/-- Outcome of a realization rate under arts. 47 / 54: obligation met, breached, or breached with exclusion from the
next year's call. -/
inductive Realizacao where
  | cumpre | incumpre | incumpreExcluido
  deriving DecidableEq, Repr

/-- Source: Portaria 54-G/2023 [decreto] art. 47 (vigor 1900-01-01). Research projects: realization of >= 90 % of
the planned actions (n.º 1 d); below 50 % the beneficiary may not apply next year (n.º 2). -/
def realizacao47 (taxa : Rate) : Realizacao :=
  if taxa ≥ 90000 then .cumpre else if taxa < 50000 then .incumpreExcluido else .incumpre

/-- Source: Portaria 54-G/2023 [decreto] art. 54 n.º 1 c) e n.º 2 (vigor 1900-01-01). Quality improvement:
realization of >= 90 % of the approved expense; below 50 % exclusion from next year's call. -/
def realizacao54 (taxa : Rate) : Realizacao :=
  if taxa ≥ 90000 then .cumpre else if taxa < 50000 then .incumpreExcluido else .incumpre

/-- Source: Portaria 54-G/2023 [decreto] art. 54 n.º 1 a) e b) (vigor 1900-01-01). Above € 5 000 of investment at
least three quotes, the lowest chosen, and the expense executed with that supplier. -/
def cumpreOrcamentos54 (investimento : Cents) (orcamentos : List Cents) (escolhido executadoCom : Cents) : Bool :=
  if investimento > 500000 then
    decide (orcamentos.length ≥ 3) && orcamentos.contains escolhido
      && orcamentos.all (escolhido ≤ ·) && escolhido == executadoCom
  else true

/-! ## Art. 57-59 — application procedure -/

/-- Source: Portaria 54-G/2023 [decreto] art. 57 n.º 3 (vigor 1900-01-01). Applications for apicultural year Y are
filed from 15 January to 15 February before the year starts (so in Y-1), unless art. 71 derogates (`excecao71`). -/
def dentroJanela57 (Y : Nat) (t : Date) (excecao71 : Bool := false) : Bool :=
  !excecao71 && decide (Date.mk (Y - 1) 1 15 ≤ t) && decide (t ≤ Date.mk (Y - 1) 2 15)

theorem janela57_antes_ano (Y : Nat) (t : Date) (h : dentroJanela57 Y t = true) : t < anoApicolaInicio Y := by
  simp only [dentroJanela57, Bool.and_eq_true, decide_eq_true_eq] at h
  have h2 : t.key ≤ (Date.mk (Y - 1) 2 15).key := h.2
  show t.key < (anoApicolaInicio Y).key
  simp only [Date.key, anoApicolaInicio] at h2 ⊢
  omega

/-- Source: Portaria 54-G/2023 [decreto] art. 57 n.º 4 (vigor 1900-01-01). DGADR passes admitted applications to the
EA within 5 working days after the end of the window. -/
def disponibilizacaoTempestiva57 (cal : Date → Bool) (fimJanela t : Date) : Bool := withinWd cal fimJanela t 5

/-- Source: Portaria 54-G/2023 [decreto] art. 58 n.º 1 e n.º 3 (vigor 1900-01-01). The EA opinion is due within 10
working days from availability; the working days of a clarification notice (at most 5) suspend the period. -/
def parecerTempestivo58 (cal : Date → Bool) (disponibilizacao parecer : Date) (wdSuspensos : Nat) : Bool :=
  withinWd cal disponibilizacao parecer (10 + min wdSuspensos 5)

/-- Available on Friday, 9 January 2026: the opinion is due by Friday the 23rd, or by Friday the
30th with five suspended working days. The Saturdays are late. -/
example :
    let util := fun t : Date => decide (t.weekday < 5)
    [23, 24].map (fun d => parecerTempestivo58 util ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩ 0) = [true, false] ∧
    [30, 31].map (fun d => parecerTempestivo58 util ⟨2026, 1, 9⟩ ⟨2026, 1, d⟩ 5) =
      [true, false] := by decide +kernel

/-- Source: Portaria 54-G/2023 [decreto] art. 58 n.º 3 (vigor 1900-01-01). The applicant must reply within the period
fixed in the notice (at most 5 working days), under pain of rejection. Returns `true` if the application survives. -/
def candidaturaSubsiste58 (cal : Date → Bool) (notificacao : Date) (prazoFixado : Nat) (resposta : Option Date) :
    Bool :=
  match resposta with
  | none => false
  | some r => withinWd cal notificacao r (min prazoFixado 5)

/-- Source: Portaria 54-G/2023 [decreto] art. 59 n.º 3 (vigor 1900-01-01). After a notice of partial reduction the
applicant has 5 working days; without a reply in time the reduction is deemed accepted. -/
def reducaoAceite59 (cal : Date → Bool) (notificacao : Date) (pronuncia : Option Date) : Bool :=
  match pronuncia with
  | none => true
  | some p => !withinWd cal notificacao p 5

/-- Source: Portaria 54-G/2023 [decreto] art. 59 n.º 1 (vigor 1900-01-01). Notice of intended non-approval within 5
working days of receiving the EA's unfavourable opinion. -/
def audienciaTempestiva59 (cal : Date → Bool) (rececao notificacao : Date) : Bool := withinWd cal rececao notificacao 5

/-! ## Art. 60 — budget management -/

/-- The eight interventions of art. 2. -/
inductive Intervencao where
  | assistenciaTecnica | varroose | vespaVelutina | transumancia | analises | rainhas | investigacao | melhoria
  deriving DecidableEq, Repr

/-- Source: Portaria 54-G/2023 [decreto] art. 60 n.º 2 (vigor 1900-01-01). Priority interventions: technical
assistance and varroa control; all others are non-priority. -/
def prioritaria : Intervencao → Bool
  | .assistenciaTecnica | .varroose => true
  | _ => false

/-- Source: Portaria 54-G/2023 [decreto] art. 60 n.º 5 e n.º 6 (vigor 1900-01-01). Reallocation order: non-priority
surplus goes first to varroa control (n.º 5); once priorities are satisfied, deficits of non-priority interventions
are served in the order a)-f) of n.º 6. -/
def ordemPrioritarias60 : List Intervencao := [.varroose, .assistenciaTecnica]
def ordemNaoPrioritarias60 : List Intervencao :=
  [.rainhas, .vespaVelutina, .melhoria, .analises, .transumancia, .investigacao]

theorem ordem60_cobre_nao_prioritarias (i : Intervencao) :
    (prioritaria i = false ↔ i ∈ ordemNaoPrioritarias60) := by
  cases i <;> decide

/-- Source: Portaria 54-G/2023 [decreto] art. 60 n.º 3 (vigor 1900-01-01). When eligible support for the priority
interventions is below their budget, the rate rises proportionally (rate × budget / demand), up to 90 %. -/
def taxaAumentada60 (taxaBase : Rate) (orcamento procura : Cents) : Rate :=
  if procura < orcamento ∧ 0 < procura then min 90000 (taxaBase * orcamento / procura) else taxaBase

/-- Source: Portaria 54-G/2023 [decreto] art. 60 n.º 7 (vigor 1900-01-01). If the global budget is exceeded, each
intervention's support is reduced proportionally (amount × budget / total). -/
def reducaoProporcional60 (montante orcamentoGlobal total : Cents) : Cents :=
  if total > orcamentoGlobal ∧ 0 < total then montante * orcamentoGlobal / total else montante

theorem taxaAumentada60_le (b : Rate) (o p : Cents) (hb : b ≤ 90000) : taxaAumentada60 b o p ≤ 90000 := by
  unfold taxaAumentada60; split <;> unfold Rate at * <;> omega

/-! ## Art. 61 — amendment requests -/

/-- Kind of amendment request (art. 61 n.º 1). -/
inductive PedidoAlteracao where
  | novosApicultoresVarroose | restantes
  deriving DecidableEq, Repr

/-- Source: Portaria 54-G/2023 [decreto] art. 61 n.º 1 (vigor 2026-03-06). Deadline for apicultural year Y: a) new
beekeepers for varroa control by 30 November (in Y-1, the year starts 1 August Y-1); b) the rest by 20 May of Y. -/
def prazo61 (Y : Nat) : PedidoAlteracao → Date
  | .novosApicultoresVarroose => ⟨Y - 1, 11, 30⟩
  | .restantes => ⟨Y, 5, 20⟩

/-- Source: Portaria 54-G/2023 [decreto] art. 61 n.º 2, n.º 5 e n.º 6 (vigor 2026-03-06). Admissibility: one request
of each kind per year, filed by the deadline; a) before execution and not covering expense already claimed (waived
for varroa control, n.º 6); b) no pending control notice; c) no increase of approved aid; d) for B.2.2 the stock
declaration made; n.º 5: all requests together reduce the approved amount by at most 20 %. -/
def admissivel61 (Y : Nat) (k : PedidoAlteracao) (submissao : Date) (pedidosMesmoTipoAnteriores : Nat)
    (antesExecucaoSemDespesaPedida semNotificacaoControlo : Bool) (aprovadoInicial novoMontante : Cents)
    (eB22 declaracaoExistencias : Bool) (intervencaoVarroose : Bool) : Bool :=
  pedidosMesmoTipoAnteriores == 0 && decide (submissao ≤ prazo61 Y k)
  && (intervencaoVarroose || antesExecucaoSemDespesaPedida) && semNotificacaoControlo
  && decide (novoMontante ≤ aprovadoInicial) && (!eB22 || declaracaoExistencias)
  && decide (5 * (aprovadoInicial - novoMontante) ≤ aprovadoInicial)

/-- Source: Portaria 54-G/2023 [decreto] art. 61 n.º 4 (vigor 2026-03-06). The EA returns its opinion within 7
working days. -/
def parecerTempestivo61 (cal : Date → Bool) (remessa parecer : Date) : Bool := withinWd cal remessa parecer 7

/-- Both the varroa deadline (30 Nov Y-1) and the general one (20 May Y) fall inside apicultural year Y. -/
theorem prazo61_dentro_ano (Y : Nat) (hY : 1 ≤ Y) (k : PedidoAlteracao) :
    anoApicolaInicio Y ≤ prazo61 Y k ∧ prazo61 Y k ≤ anoApicolaFim Y := by
  cases k <;> constructor <;> show Date.key _ ≤ Date.key _ <;>
    simp only [Date.key, anoApicolaInicio, anoApicolaFim, prazo61] <;> omega

/-! ## Art. 62 and 63 — execution and payment -/

/-- Source: Portaria 54-G/2023 [decreto] art. 62 (vigor 1900-01-01). Execution runs from 1 August to 31 July of the
apicultural year (save art. 71 n.º 1 c) for 2023). -/
def execucaoNoPrazo62 (Y : Nat) (t : Date) : Bool :=
  decide (anoApicolaInicio Y ≤ t) && decide (t ≤ anoApicolaFim Y)

/-- Source: Portaria 54-G/2023 [decreto] art. 63 n.º 4 (vigor 2021-03-29). Per year at most three interim payment
requests and one final, the last by 7 August following the apicultural year of execution. -/
def pedidosPagamentoValidos63 (Y : Nat) (intermedios : List Date) (final : Option Date) : Bool :=
  decide (intermedios.length ≤ 3) && (intermedios ++ final.toList).all (fun t => decide (t ≤ Date.mk Y 8 7))

/-- Source: Portaria 54-G/2023 [decreto] art. 63 n.º 7 (vigor 2021-03-29). Vespa velutina payment requests carry at
least 50 % of the art. 24 b) communications. -/
def comunicacoesSuficientes63 (previstas apresentadas : Nat) : Bool := decide (2 * apresentadas ≥ previstas)

/-- Source: Portaria 54-G/2023 [decreto] art. 63 n.º 8 (vigor 2021-03-29). Research payment requests: IFAP sends to
the EA within 5 working days of receipt; the EA's opinion within 10 working days. -/
def tramitacao63n8 (cal : Date → Bool) (rececao remessa parecer : Date) : Bool :=
  withinWd cal rececao remessa 5 && withinWd cal remessa parecer 10

/-! ## Art. 66 — reductions and exclusions -/

/-- Source: Portaria 54-G/2023 [decreto] art. 66 n.º 2 e n.º 3 (vigor 2024-12-21). Financial execution degree =
payment request / approved support; below 80 % the support is cut by 20 %. -/
def apoioAposExecucao66 (aprovado pedido : Cents) : Cents :=
  if 100 * pedido < 80 * aprovado then pct pedido 80000 else pedido

/-- Source: Portaria 54-G/2023 [decreto] art. 66 n.º 1 (vigor 2024-12-21). Breach of any obligation: no payment of
the support of that intervention. -/
def apoio66 (aprovado pedido : Cents) (incumprimento : Bool) : Cents :=
  if incumprimento then 0 else apoioAposExecucao66 aprovado pedido

/-- Source: Portaria 54-G/2023 [decreto] art. 66 n.º 4 (vigor 2024-12-21). Deviation between aid presented and aid
established: < 5 % pays the established aid; 5 %-30 % inclusive reduces it by the difference; > 30 % pays nothing. -/
def pagamentoDesvio66 (apresentada apurada : Cents) : Cents :=
  let dif := apresentada - apurada
  if 100 * dif < 5 * apurada then apurada
  else if 100 * dif ≤ 30 * apurada then apurada - dif
  else 0

/-- Cliff at 30 %: a deviation of exactly 30 % still pays 70 % of the established aid; one cent more pays nothing. -/
theorem desvio66_cliff : pagamentoDesvio66 13000 10000 = 7000 ∧ pagamentoDesvio66 13001 10000 = 0 := by decide

/-- Cliff at 80 % execution: 79,99 % of € 1 000 approved yields € 639,92, 80 % yields € 800. -/
theorem execucao66_cliff : apoioAposExecucao66 100000 79990 = 63992 ∧ apoioAposExecucao66 100000 80000 = 80000 := by
  decide

/-- Finding (art. 54 n.º 1 c) × art. 66 n.º 1-2; depends on the reading): with execution at 85 % of
the approved amount (support rate fixed, so the realization of approved expense is also 85 %), 66
n.º 2 pays the request in full while the 54 c) breach, through 66 n.º 1, pays nothing. If n.º 2 is
the special rule for under-execution, the defect disappears. -/
theorem execucao54_conflito :
    realizacao54 85000 = .incumpre ∧ apoioAposExecucao66 100000 85000 = 85000 ∧
    apoio66 100000 85000 (realizacao54 85000 != .cumpre) = 0 := by decide

/-- At 75 %: 66 n.º 2 pays 80 % of the request, 66 n.º 1 nothing. -/
theorem execucao54_conflito_abaixo80 :
    apoioAposExecucao66 100000 75000 = 60000 ∧ apoio66 100000 75000 (realizacao54 75000 != .cumpre) = 0 := by
  decide

/-- For the quality-improvement intervention, whenever 66 n.º 2 would bite (execution below 80 %),
54 c) is already breached; if 66 n.º 1 applies to that breach, it removes the whole support and the
20 % reduction never applies. -/
theorem reducao66_morta_para54 (aprovado pedido : Int) (hp : 0 < aprovado)
    (h : 100 * pedido < 80 * aprovado) :
    realizacao54 (pedido * 100000 / aprovado) ≠ .cumpre := by
  unfold realizacao54
  have : pedido * 100000 / aprovado < 90000 := by
    apply Int.ediv_lt_of_lt_mul hp
    omega
  simp only [show ¬ (pedido * 100000 / aprovado ≥ 90000) by omega, if_false]
  split <;> decide

/-! ## Art. 68 — performance indicators -/

/-- Source: Portaria 54-G/2023 [decreto] art. 68 (vigor 2024-12-21). Reporting by 15 June: yearly by DGADR to GPP
(n.º 1); every two years by the beneficiaries on prices and costs of the previous civil year (n.º 2) and on
production and yield of the two previous civil years (n.º 3). `anoReporte` says if `y` is a reporting year (the text
does not fix the parity). Returns the civil years covered for n.º 3. -/
def prazo68 (y : Nat) : Date := ⟨y, 6, 15⟩
def comunicacaoTempestiva68 (y : Nat) (t : Date) : Bool := decide (t ≤ prazo68 y)
def anosCobertos68n3 (y : Nat) : List Nat := [y - 2, y - 1]
def anoCoberto68n2 (y : Nat) : Nat := y - 1

end Law.Acts.Portaria_54_G_2023.P013
