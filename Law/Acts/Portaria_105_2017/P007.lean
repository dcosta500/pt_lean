import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 105/2017 (SI2E, Sistema de Incentivos ao Empreendedorismo e ao Emprego): definitions, operation types,
# eligibility, eligible expenses, incentive rates and limits, decision procedure, obligations

## Articles formalized
2 (definitions: net job creation, under-represented gender, qualified workers), 6 (operation types),
8 (eligibility of beneficiaries, three-year bar after conviction), 9 (eligibility of operations: cost bands,
investment period, type c) regime), 10 (eligible FEDER and FSE expenses, eligible date window),
13 (FEDER rate and bonuses, FSE months and IAS cap, conversion bonus), 16 (60 business-day decision period,
suspension once, 10-day reply), 19 (obligations: holding periods and job maintenance).

## Modelling choices and readings
* Money in cents (`Cents`), rates in milli-percent (`Rate`, 40 % = 40000). Months are counted with
  `Law.Prazos.addMonths` (corresponding day, or last day of the month); "três anos" is 36 months.
* Business days (art. 16) are counted with `Law.Prazos.addC` on a calendar `Cal`; the start day is excluded.
* 2 b): "média mensal" of each year is compared by cross-multiplication, so nothing is rounded.
* 2 g): "não se verifique uma representatividade de 33,3 %" is read as a share strictly below 33,3 %.
* 6: "há menos de cinco anos" / "há mais de cinco anos" are read against the fifth anniversary of the creation;
  a firm applying exactly on that day is in neither a) nor b) (`tipologia6_aniversario`). This is a one-day
  boundary of the text, kept as a note, not a finding.
* 9 n.º 2 b): the 6-month extension needs a justified case; force majeure allows an extension of any length
  (`prorrogacaoForcaMaior` is an input bound). n.º 3: the aviso may only lower the CIM/AM ceiling; a ceiling at or
  below 100 000 € leaves the CIM/AM band empty (`cimam_vazio`). n.º 4 c): "observando o limite máximo" is read as
  the 235 000 € ceiling of n.º 2 a) ii).
* 10 n.º 3: "após a data da candidatura" is strictly after; the end is the maximum period of 9 n.º 2 b).
* 13 n.º 2: the bonus (up to 20 points, set by the aviso) is granted only if one of the factors i) or ii) holds.
  13 n.º 3: months are kept in half-months. iii) "género sub-representado ou ... qualificados" is one situation, so
  there are at most three. "Majorações de 3 meses, para as Intervenções GAL, e 2,5 meses com um máximo de 6 meses,
  para as restantes situações": main reading A, the 6-month cap qualifies only "as restantes situações";
  reading B applies it to GAL too. They differ only for GAL with all three situations (18 vs 15 months,
  `leituras13_gal`). Fixed-term contracts under 12 months get no FSE support.
* 13 n.º 4: bonus = min(2 × base monthly pay, 5 × IAS), only on conversion of a fixed-term job.
* 16 n.º 6: the period is suspended only by the first request; the suspension is read to last until the reply or
  the end of the 10 business days of n.º 7, whichever comes first, so the decision is due at most 70 business days
  after the closing of the aviso (`decisao16_max`).
* 19 f): permanent contracts 24 months from the start of the contract; fixed-term, for the contract's duration.

## Findings
None.

## Left out
13 n.º 1 (rates of art. 5.º of the Regulamento approved by Portaria 97-A/2015, another act); 8 n.º 3 and 16 n.º 1
(procedures of DL 159/2014, another act, kept as a `Bool` input in 8 n.º 3); the purely definitional
paragraphs of art. 2 (a, c–f, h–l, n) and the list of expense kinds in 10 n.º 1 (an `Bool` input).
-/

namespace Law.Acts.Portaria_105_2017.P007

open Law Law.Prazos

/-! ## Art. 2 — definitions -/

/-- Source: Portaria 105/2017 [decreto] art. 2 b) (vigor 2020-11-19). Net job creation: the monthly average of the
reference year exceeds that of the pre-project year (cross-multiplied, lists of monthly headcounts). -/
def criacaoLiquida (ref pre : List Nat) : Bool :=
  decide (ref.sum * pre.length > pre.sum * ref.length)

/-- Source: Portaria 105/2017 [decreto] art. 2 g) (vigor 2020-11-19). Under-represented gender: its share in the
profession is below 33,3 % (33300 milli-percent). -/
def generoSubRepresentado (genero total : Nat) : Bool :=
  decide (genero * 100000 < total * 33300)

/-- Source: Portaria 105/2017 [decreto] art. 2 m) (vigor 2020-11-19). Qualified worker: QNQ level 6 or above. -/
def trabalhadorQualificado (nivelQNQ : Nat) : Bool := decide (6 ≤ nivelQNQ)

/-- With two genders, at most one is under-represented (both below a third is impossible). -/
theorem subRepresentado_unico (a b : Nat) (h : 0 < a + b) :
    ¬ (generoSubRepresentado a (a + b) = true ∧ generoSubRepresentado b (a + b) = true) := by
  simp [generoSubRepresentado]; intro h1; omega

/-! ## Art. 6 — operation types -/

theorem date_lt_irrefl (x : Date) : ¬ x < x := Nat.lt_irrefl x.key

inductive Tipologia | a | b | c
  deriving DecidableEq, Repr

/-- Source: Portaria 105/2017 [decreto] art. 6 a)–c) (vigor 2020-11-19). Whether an operation fits a type:
a) creation, or expansion/modernization of a micro or small firm created less than five years ago;
b) expansion/modernization of one created more than five years ago; c) local production stimulus. -/
def tipologia6 (microOuPequena criacaoEmpresa expansao producaoLocal : Bool) (criada candidatura : Date) :
    Tipologia → Bool
  | .a => microOuPequena && (criacaoEmpresa || (expansao && decide (candidatura < addMonths criada 60)))
  | .b => microOuPequena && expansao && decide (addMonths criada 60 < candidatura)
  | .c => microOuPequena && producaoLocal

/-- On the fifth anniversary, an expansion that is not creation nor local production fits no type. -/
theorem tipologia6_aniversario (criada : Date) (t : Tipologia) :
    tipologia6 true false true false criada (addMonths criada 60) t = false := by
  cases t <;> simp [tipologia6, date_lt_irrefl]

/-! ## Art. 8 — eligibility of beneficiaries -/

inductive Dimensao | micro | pequena | media | grande
  deriving DecidableEq, Repr

structure Beneficiario where
  constituido : Bool
  situacaoTributariaRegular : Bool      -- verified up to the signature of the termo de aceitação
  podeExercerNoTerritorio : Bool
  meiosAsseguradosAteAprovacao : Bool
  reposicoesRegularizadas : Bool
  candidaturaDuplicadaPendenteOuAprovada : Bool
  desistenciaApresentada : Bool
  participacaoMais50EmIncumpridora : Bool
  salariosEmAtraso : Bool
  dimensao : Dimensao
  certificacaoIAPMEI : Bool
  operacaoSI2EMesmoFundoNaoEncerrada : Bool

/-- Source: Portaria 105/2017 [decreto] art. 8 n.º 1 a)–j) (vigor 1900-01-01). All ten conditions; f) is lifted by a
withdrawal; i) needs a micro or small firm certified by IAPMEI. -/
def elegivel8 (b : Beneficiario) : Bool :=
  b.constituido && b.situacaoTributariaRegular && b.podeExercerNoTerritorio && b.meiosAsseguradosAteAprovacao &&
  b.reposicoesRegularizadas &&
  (!b.candidaturaDuplicadaPendenteOuAprovada || b.desistenciaApresentada) &&
  !b.participacaoMais50EmIncumpridora && !b.salariosEmAtraso &&
  (b.dimensao == .micro || b.dimensao == .pequena) && b.certificacaoIAPMEI &&
  !b.operacaoSI2EMesmoFundoNaoEncerrada

/-- Medium and large firms are never eligible. -/
theorem elegivel8_so_micro_pequena (b : Beneficiario) (h : elegivel8 b = true) :
    b.dimensao = .micro ∨ b.dimensao = .pequena := by
  cases hd : b.dimensao <;> simp_all [elegivel8]

/-- Source: Portaria 105/2017 [decreto] art. 8 n.º 2 (vigor 1900-01-01). End of the bar after a conviction for facts
involving FEEI funds: three years from the trânsito em julgado, or the longer period resulting from the penalty. -/
def fimImpedimento (transito : Date) (fimPena : Option Date) : Date :=
  let base := addMonths transito 36
  match fimPena with
  | some p => if base < p then p else base
  | none => base

/-- Source: Portaria 105/2017 [decreto] art. 8 n.ºs 2–3 (vigor 1900-01-01). Access to public funding on day `d`:
barred before the end of the n.º 2 period; after an accusation or criminal report (n.º 3), only as DL 159/2014
art. 14 allows (`art14Permite`, an input). -/
def acessoFinanciamento (d : Date) (condenacao : Option (Date × Option Date)) (acusado art14Permite : Bool) : Bool :=
  (match condenacao with
   | some (t, p) => decide (fimImpedimento t p ≤ d)
   | none => true) &&
  (!acusado || art14Permite)

/-- The bar never ends before three years. -/
theorem impedimento_min_tres_anos (t : Date) (p : Option Date) :
    addMonths t 36 ≤ fimImpedimento t p := by
  unfold fimImpedimento
  cases p with
  | none => exact Nat.le_refl _
  | some q =>
    simp only
    split
    · next h => exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-! ## Art. 9 — eligibility of operations -/

inductive Intervencao | gal | cimam
  deriving DecidableEq, Repr

/-- 100 000 € and 235 000 €, in cents. Source: Portaria 105/2017 [decreto] art. 9 n.º 2 a) (vigor 2021-06-30). -/
def limiteGAL : Cents := 10000000
def limiteCIMAM : Cents := 23500000

/-- Source: Portaria 105/2017 [decreto] art. 9 n.º 2 a), n.º 3, n.º 4 c) (vigor 2021-06-30). Eligible cost band:
up to 100 000 € (GAL), above 100 000 € and up to 235 000 € (CIM/AM, ceiling lowerable by the aviso, n.º 3);
for type c) a justified aviso limit applies, within the 235 000 € maximum (n.º 4 c)). -/
def custoElegivel9 (t : Tipologia) (i : Intervencao) (avisoLimite : Option Cents) (custo : Cents) : Bool :=
  let tecto (x : Cents) : Cents := match avisoLimite with | some l => min l x | none => x
  match t, avisoLimite with
  | .c, some l => decide (0 < custo ∧ custo ≤ min l limiteCIMAM)
  | _, _ =>
    match i with
    | .gal => decide (0 < custo ∧ custo ≤ limiteGAL)
    | .cimam => decide (limiteGAL < custo ∧ custo ≤ tecto limiteCIMAM)

/-- Without aviso limits, GAL and CIM/AM bands are disjoint and together cover every cost in (0, 235 000 €]. -/
theorem bandas_particao (t : Tipologia) (custo : Int) (h0 : 0 < custo) (h1 : custo ≤ 23500000) :
    custoElegivel9 t .gal none custo = !custoElegivel9 t .cimam none custo := by
  cases t <;> simp only [custoElegivel9, limiteGAL, limiteCIMAM] <;>
    by_cases h : custo ≤ 10000000 <;> simp [h, h0, h1] <;> (simp only [Cents] at *) <;> omega

/-- n.º 3: an aviso ceiling at or below 100 000 € leaves no eligible CIM/AM cost (types a, b). -/
theorem cimam_vazio (t : Tipologia) (ht : t ≠ .c) (l custo : Int) (hl : l ≤ 10000000) :
    custoElegivel9 t .cimam (some l) custo = false := by
  cases t
  all_goals first
    | exact absurd rfl ht
    | (simp only [custoElegivel9, limiteGAL, limiteCIMAM]; simp only [decide_eq_false_iff_not]; simp only [Cents] at *; omega)

/-- Source: Portaria 105/2017 [decreto] art. 9 n.º 2 b) (vigor 2021-06-30). Last day of the investment period:
18 months from the first expense or first job; +6 months in justified cases; force majeure allows `extraFM`
further months. -/
def fimInvestimento (inicio : Date) (justificado : Bool) (extraFM : Nat) : Date :=
  addMonths inicio (18 + (if justificado then 6 else 0) + extraFM)

structure Operacao where
  tipologia : Tipologia
  intervencao : Intervencao
  enquadrada : Bool          -- n.º 1 a)
  instrucaoCompleta : Bool   -- n.º 1 b)
  conformeLegal : Bool       -- n.º 1 c)
  projetoInovador : Bool     -- n.º 1 d)
  criaEmpregoLiquido : Bool  -- n.º 1 e), art. 2 b)
  mantemPostos : Bool        -- n.º 4 b), art. 2 n)
  custo : Cents
  avisoLimite : Option Cents
  dentroPeriodo : Bool       -- n.º 2 b)
  financiamentoAssegurado : Bool -- n.º 2 c)
  viavel : Bool              -- n.º 2 d)

/-- Source: Portaria 105/2017 [decreto] art. 9 n.ºs 1, 2 and 4 (vigor 2021-06-30). General criteria a)–d); e) net
job creation, replaced for type c) by keeping the jobs (n.º 4); specific FEDER criteria a)–d) of n.º 2. -/
def elegivel9 (o : Operacao) : Bool :=
  o.enquadrada && o.instrucaoCompleta && o.conformeLegal && o.projetoInovador &&
  (if o.tipologia = .c then o.mantemPostos else o.criaEmpregoLiquido) &&
  custoElegivel9 o.tipologia o.intervencao o.avisoLimite o.custo &&
  o.dentroPeriodo && o.financiamentoAssegurado && o.viavel

/-- Type c) never needs net job creation. -/
theorem tipoC_sem_criacao (o : Operacao) (h : o.tipologia = .c) :
    elegivel9 o = elegivel9 { o with criaEmpregoLiquido := false } := by
  simp [elegivel9, h]

/-! ## Art. 10 — eligible expenses -/

inductive SituacaoFSE | proprioEmprego | desempregado | jovem
  deriving DecidableEq, Repr

/-- Source: Portaria 105/2017 [decreto] art. 10 n.º 2 (vigor 2020-11-19). Whether a created job is an FSE situation:
self-employment; unemployed registered with IEFP for more than 6 months; young person up to 30 seeking a first job,
registered as unemployed for at least 2 months. -/
def situacaoFSE (s : SituacaoFSE) (inscricao contratacao : Date) (idade : Nat) (primeiroEmprego : Bool) : Bool :=
  match s with
  | .proprioEmprego => true
  | .desempregado => decide (addMonths inscricao 6 < contratacao)
  | .jovem => decide (idade ≤ 30) && primeiroEmprego && decide (addMonths inscricao 2 ≤ contratacao)

/-- Source: Portaria 105/2017 [decreto] art. 10 n.ºs 1 and 3 (vigor 2020-11-19). An expense of an eligible kind
(`tipoElegivel`, list of n.º 1) is eligible if made after the application date and within the maximum period. -/
def despesaElegivel (tipoElegivel : Bool) (candidatura despesa fimPeriodo : Date) : Bool :=
  tipoElegivel && decide (candidatura < despesa) && decide (despesa ≤ fimPeriodo)

/-- An expense made on the application day is never eligible. -/
theorem despesa_dia_candidatura (k : Bool) (c f : Date) : despesaElegivel k c c f = false := by
  simp [despesaElegivel, date_lt_irrefl]

/-! ## Art. 13 — rates and limits -/

/-- Source: Portaria 105/2017 [decreto] art. 13 n.º 2 (vigor 1900-01-01). FEDER incentive rate: base 40 % (low
density or natural calamity) or 30 %; plus the aviso bonus, up to 20 points, only if a factor of b) applies. -/
def taxaFEDER (baixaDensidade fatorMajoracao : Bool) (majoracaoAviso : Rate) : Rate :=
  (if baixaDensidade then 40000 else 30000) +
  (if fatorMajoracao then max 0 (min majoracaoAviso 20000) else 0)

/-- FEDER incentive in cents (truncated). -/
def incentivoFEDER (custo : Cents) (bd f : Bool) (m : Rate) : Cents := custo * taxaFEDER bd f m / 100000

/-- The rate lies between 30 % and 60 %; outside low-density territories it never exceeds 50 %. -/
theorem taxaFEDER_bounds (bd f : Bool) (m : Int) :
    30000 ≤ taxaFEDER bd f m ∧ taxaFEDER bd f m ≤ 60000 ∧ (bd = false → taxaFEDER bd f m ≤ 50000) := by
  unfold taxaFEDER; cases bd <;> cases f <;> simp <;> (simp only [Rate] at *) <;> omega

inductive Contrato | semTermo | proprioEmprego | aTermo (meses : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 105/2017 [decreto] art. 13 n.º 3 a) (vigor 1900-01-01). Base period in half-months: 9 months
for permanent contracts or self-employment, 3 months for fixed-term contracts of at least 12 months, none otherwise. -/
def periodoBase2 : Contrato → Nat
  | .semTermo => 18
  | .proprioEmprego => 18
  | .aTermo m => if 12 ≤ m then 6 else 0

/-- Source: Portaria 105/2017 [decreto] art. 13 n.º 3 b) (vigor 1900-01-01). Bonus in half-months for `k` of the
situations i)–iii): reading A, 3 months each for GAL, 2,5 months each capped at 6 months otherwise. -/
def majoracao2A (i : Intervencao) (k : Nat) : Nat :=
  match i with
  | .gal => 6 * k
  | .cimam => min (5 * k) 12

/-- Reading B: the 6-month cap also applies to GAL. -/
def majoracao2B (i : Intervencao) (k : Nat) : Nat := min (majoracao2A i k) 12

/-- Number of situations i)–iii) present (iii) is a single situation). -/
def nSituacoes (baixaDensidade criacaoTipoA subRepOuQualificado : Bool) : Nat :=
  (if baixaDensidade then 1 else 0) + (if criacaoTipoA then 1 else 0) + (if subRepOuQualificado then 1 else 0)

/-- Source: Portaria 105/2017 [decreto] art. 13 n.º 3 (vigor 1900-01-01). FSE support (reading A): full pay up to
one IAS per month, for base + bonus half-months; none for a fixed-term contract under 12 months. -/
def apoioFSE (c : Contrato) (i : Intervencao) (k : Nat) (remuneracao ias : Cents) : Cents :=
  if periodoBase2 c = 0 then 0
  else ((periodoBase2 c + majoracao2A i (min k 3) : Nat) : Int) * min remuneracao ias / 2

/-- The two readings of the 6-month cap differ only for GAL with all three situations: 18 vs 15 months total. -/
theorem leituras13_gal :
    (∀ i k, k ≤ 3 → (majoracao2A i k ≠ majoracao2B i k ↔ i = .gal ∧ k = 3)) ∧
    periodoBase2 .semTermo + majoracao2A .gal 3 = 36 ∧ periodoBase2 .semTermo + majoracao2B .gal 3 = 30 := by
  refine ⟨?_, by decide, by decide⟩
  intro i k hk
  cases i <;> simp [majoracao2B, majoracao2A] <;> omega

/-- Outside GAL the third situation adds only 1 month (cap at 6). -/
theorem cimam_terceira_situacao : majoracao2A .cimam 2 = 10 ∧ majoracao2A .cimam 3 = 12 := by decide

/-- Source: Portaria 105/2017 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Bonus on conversion of a fixed-term into a
permanent contract: twice the base monthly pay, up to five times the IAS. -/
def majoracaoConversao (aTermo convertido : Bool) (retribuicaoBase ias : Cents) : Cents :=
  if aTermo && convertido then min (2 * retribuicaoBase) (5 * ias) else 0

/-- The IAS cap binds exactly when the base pay exceeds 2,5 IAS. -/
theorem conversao_tecto (r ias : Int) :
    majoracaoConversao true true r ias = 5 * ias ↔ 5 * ias ≤ 2 * r := by
  simp [majoracaoConversao]; simp only [Cents] at *; omega

/-! ## Art. 16 — decision period -/

/-- Source: Portaria 105/2017 [decreto] art. 16 n.ºs 6–7 (vigor 1900-01-01). Business days of suspension: only the
first request counts; it lasts until the reply (`diasResposta` business days) or the end of the 10 days. -/
def suspensao16 (pedidos : List Nat) : Nat :=
  match pedidos with
  | [] => 0
  | r :: _ => min r 10

/-- Source: Portaria 105/2017 [decreto] art. 16 n.ºs 5–6 (vigor 1900-01-01). Decision due 60 business days after the
closing of the aviso (day number `fecho`), plus the business days of suspension. -/
def prazoDecisao16 (C : Cal) (fecho : Nat) (pedidos : List Nat) : Nat :=
  addC C.biz fecho (60 + suspensao16 pedidos)

/-- Source: Portaria 105/2017 [decreto] art. 16 n.º 7 (vigor 1900-01-01). Without a reply in 10 business days the
analysis goes on with what is available; rejection is possible only if the missing elements are decisive. -/
def podeIndeferirPorFalta (respondeu elementosDeterminantes : Bool) : Bool :=
  !respondeu && elementosDeterminantes

/-- Whatever the requests, the decision is due at most 70 business days after the closing. -/
theorem decisao16_max (C : Cal) (fecho : Nat) (ps : List Nat) :
    addC C.biz fecho 60 ≤ prazoDecisao16 C fecho ps ∧ prazoDecisao16 C fecho ps ≤ addC C.biz fecho 70 := by
  constructor
  · exact addC_mono_k _ _ (by omega)
  · apply addC_mono_k
    cases ps with
    | nil => simp [suspensao16]
    | cons r _ => simp only [suspensao16]; omega

/-- A second request never extends the period. -/
theorem segundo_pedido (C : Cal) (fecho r s : Nat) (ps : List Nat) :
    prazoDecisao16 C fecho (r :: s :: ps) = prazoDecisao16 C fecho [r] := rfl

/-! ## Art. 19 — obligations -/

/-- Source: Portaria 105/2017 [decreto] art. 19 c) (vigor 2020-11-19). Assets may not be diverted, leased, sold or
encumbered without prior authorization until three years after the conclusion of the project. -/
def onusSemAutorizacaoProibido (conclusao d : Date) (autorizado : Bool) : Bool :=
  !autorizado && decide (d ≤ addMonths conclusao 36)

/-- Source: Portaria 105/2017 [decreto] art. 19 f) (vigor 2020-11-19). Last day of the job-maintenance duty: 24 months
from the start of a permanent contract; the contract's duration for a fixed-term one. -/
def fimManutencaoPostos (inicio : Date) : Contrato → Date
  | .aTermo m => addMonths inicio m
  | _ => addMonths inicio 24

/-- Source: Portaria 105/2017 [decreto] art. 19 g) (vigor 2020-11-19). The investment stays assigned to the activity
and location until three years after the final payment request. -/
def fimAfetacaoInvestimento (pedidoFinal : Date) : Date := addMonths pedidoFinal 36

/-- Source: Portaria 105/2017 [decreto] art. 19 h) (vigor 2020-11-19). FSE job support: physical and financial data
with every reimbursement request, at least every two months (`intervalos` between submissions, in months). -/
def reporteFSEcumprido (intervalos : List Nat) : Bool := intervalos.all (· ≤ 2)

/-- Source: Portaria 105/2017 [decreto] art. 19 i) (vigor 2020-11-19), with art. 2 n). Type c): jobs kept from the
application to the conclusion of the operation. -/
def manutencaoTipoC (submissao conclusao d : Date) : Bool :=
  decide (submissao ≤ d) && decide (d ≤ conclusao)

end Law.Acts.Portaria_105_2017.P007
