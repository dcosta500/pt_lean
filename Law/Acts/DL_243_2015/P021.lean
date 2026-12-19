import Law.Common

/-!
# DL 243/2015 (Estatuto profissional do pessoal com funções policiais da PSP), batch 021

## Articles formalized
art. 112 (pre-retirement: request + declaration of availability, conditions a) to c), transition at the end of the
second month after the request, in or out of effective service), 115 (age limits 62 / 60), 116 (retirement without
pension reduction, a) to d)), 118 (what counts as effective service time), 121 (15 hours of yearly training; service
periods after CFOP / CFA / other courses; indemnity on early exoneration), 122 (CFOP candidacy at 35, quota of up to
30 %), 129 (periodic evaluations at most yearly; extraordinary evaluation on transfer after six months), 133 (pay in
pre-retirement out of effective service), 134 n.os 2 to 4, 6, 7 (TRU levels of the directors; first and second pay
positions), 135 (mandatory change of pay position: three positive evaluations and 12 points; points per mention;
effect on 1 January), 140 (mobility compensation: 30 / 60 days of ajudas de custo, 50 km, 4 m³, exclusions, pro-rata
reimbursement), 146 n.º 3 (40 % food reinforcement), 148 (one third of the promotion vacancies; transitional promotion to
comissário until 2019 with at most 45 vacancies; old minimum times kept until the first promotion), 154 (fixed component
of the service and risk supplement: 300 / 350 / 400 €), 154-A n.os 2, 3 (patrol supplement), 162 (moderate service:
180 / 365 days).

Triaged (see `results/triage/DL_243_2015_021.jsonl`): 137 (reference-only), 150, 151, 155, 156, 164 (superseded: their
own text limits them to years that have passed).

## Modelling choices and readings
* Money in `Cents`, rates in milli-percent. Judgments (JSS opinions, despachos, "conveniência de serviço") are `Bool`s.
* Ages are computed from the birth date (`idadeEm`); a 29 February birthday reaches the next age on 1 March in
  common years (not stated by the statute).
* Art. 112 n.º 1 a) "atinjam o limite de idade" is read with the art. 115 limit of the officer's category (age ≥
  limit). N.º 2 "no fim do segundo mês a seguir à data de apresentação" is the last day of the month two months after
  the month of submission (`dataTransicaoPreAposentacao`).
* Art. 133: "36.ª parte da remuneração base mensal, multiplicada pela expressão em anos do número de meses" is read with
  fractional years (months / 12), capped at 36, so pay = base × min(months, 432) / 432 floored to the cent
  (`remuneracaoPreApFora`). Reading with completed years only (`remuneracaoPreApForaAnosCompletos`) gives less in
  between (`leituras133_diferem`). The rounding is not stated.
* Art. 116 n.º 2 a) "limite de idade fixado na lei" is the general retirement age, a parameter.
* Art. 118: a period counts when its kind counts for the effect in question, it was paid (n.º 3 a)), and it was not a
  prison term / suspensive sanction unless the decision was annulled or declared null (n.º 3 b)). The courses of n.º 2
  count only for pre-retirement and retirement.
* Art. 121 n.º 11 c): the one-to-three-year period fixed by despacho is an input; a despacho outside 1..3 or an officer
  not working in the area gives no period (`none`).
* Art. 122 "que completem 35 anos até 31 de dezembro do ano do concurso": literally "who reach 35 by 31 December", i.e.
  age ≥ 35 at that date (`elegivelCFOP`). Read as an upper limit ("not older than 35") it gives the opposite set; they
  share only the age 35 (`leituras122`). Not a finding: the DB text alone does not settle the intent.
* Art. 129 n.º 3 lists grounds "designadamente": `fundamentoExtraordinariaListado` gives only the two listed ones.
* Art. 135 n.º 2: an evaluation is its rank from the top (0 = menção máxima), whether it is positive, and whether it is
  the lowest level; the lowest level gives −2 whatever its rank; a third-rank non-positive or a lower non-lowest mention
  gives 0 (the text gives no points for it).
* Art. 140: n.º 3 (between islands of the same region) and n.º 2 are read as requiring the n.º 1 conditions (> 50 km,
  qualifying placement, effective change of residence). N.º 7 reimbursement is proportional to the unserved part of
  the fixed period, floored to the cent.
* Art. 148 n.º 1 "um terço das vagas" floored when not a whole number (rounding not stated). N.º 2: entry into force
  2015-12-01 (art. 167: first day of the second month after publication on 2015-10-19). N.º 5 keeps the old (lower)
  minimum times where the new ones are higher, i.e. the applicable minimum is the smaller one, until the first
  promotion under this decree (n.º 6).
* Art. 154-A n.º 3: the IPC update is applied yearly from 2028 on the previous year's value, floored to the cent; the
  IPC is a parameter.

## Notes (not findings)
* Art. 115 / 116 n.º 2 c): for every category except superintendente-chefe the pre-retirement age limit (60) is also the
  age from which retirement without reduction may be requested (`limite60_permite_aposentacao`).
* Art. 112 n.º 1 b) needs 36 years of service, which is exactly the art. 133 cap: such officers always get the full base
  pay out of effective service (`preApB_remuneracao_integral`).
* Art. 140 n.º 3 gives the same 30 days as n.º 1; its only extra effect is the 4 m³ baggage (`entreIlhas_igual_continente`).
* Art. 135: three positive evaluations are not always enough (three of the third rank give 6 points) and 12 points are
  not enough with only two evaluations (`dois_maximos_insuficientes`); only third-rank mentions need six
  (`terceiras_precisam_seis`).

## Findings
None.

## Left out
Art. 112 n.º 5 (priority rules by despacho); art. 116 n.º 1; art. 121 n.os 1, 3 to 10 (descriptive / appointment
modes); art. 134 n.os 1, 5 (annexes II and III not in the text); art. 137 (triaged); art. 146 n.os 1, 2 (special
legislation, automatic update); art. 148 n.º 3; art. 154 n.º 1 (revoked); art. 154-A n.º 1 (keeps DL 299/2009
supplements); art. 162 n.os 1, 2, 5 (content of the compatible work).
-/

namespace Law.Acts.DL_243_2015.P021

open Law

/-- Completed years of age on day `t` for someone born on `nasc`. -/
def idadeEm (nasc t : Date) : Nat :=
  if nasc.m < t.m || (nasc.m == t.m && nasc.d ≤ t.d) then t.y - nasc.y else t.y - nasc.y - 1

/-! ## Arts. 112 and 115: pre-retirement -/

inductive CategoriaPSP | superintendenteChefe | outra
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 115 (vigor 1900-01-01). Maximum age for passing to pre-retirement: 62 for superintendente-chefe, 60 for the other categories and careers. -/
def limiteIdadePreAposentacao : CategoriaPSP → Nat
  | .superintendenteChefe => 62
  | .outra => 60

structure PedidoPreAposentacao where
  requerimento : Bool
  declaraDisponibilidade : Bool
  categoria : CategoriaPSP
  idade : Nat
  anosServico : Nat
  /-- JSS: permanent partial incapacity for the functions of the category -/
  incapacidadeParcialPermanenteJSS : Bool
  /-- but capacity for other functions -/
  capacidadeOutrasFuncoes : Bool

/-- Source: DL 243/2015 [decreto] art. 112 n.º 1 (vigor 1900-01-01). Transition to pre-retirement: request and declaration of availability, plus a) age limit of art. 115, b) 55 years of age and 36 of service, or c) JSS partial permanent incapacity with capacity for other functions. -/
def transitaPreAposentacao (p : PedidoPreAposentacao) : Bool :=
  p.requerimento && p.declaraDisponibilidade &&
    (decide (p.idade ≥ limiteIdadePreAposentacao p.categoria) ||
     (decide (p.idade ≥ 55) && decide (p.anosServico ≥ 36)) ||
     (p.incapacidadeParcialPermanenteJSS && p.capacidadeOutrasFuncoes))

/-- Source: DL 243/2015 [decreto] art. 112 n.º 2 (vigor 1900-01-01). Transition date: the end of the second month after the month in which the request and declaration were submitted. -/
def dataTransicaoPreAposentacao (apresentacao : Date) : Date :=
  let m := apresentacao.m + 2
  if m > 12 then ⟨apresentacao.y + 1, m - 12, Date.daysInMonth (apresentacao.y + 1) (m - 12)⟩
  else ⟨apresentacao.y, m, Date.daysInMonth apresentacao.y m⟩

inductive SituacaoPreAp | foraEfetividade | naEfetividade
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 112 n.º 3 (vigor 1900-01-01). Pre-retirement is out of effective service, unless n.º 4 applies. Source: DL 243/2015 [decreto] art. 112 n.º 4 (vigor 1900-01-01). In effective service when the officer's request is granted by the director nacional, or by reasoned despacho for service needs. -/
def situacaoPreAp (pedidoEfetividadeDeferidoDN despachoConveniencia : Bool) : SituacaoPreAp :=
  if pedidoEfetividadeDeferidoDN || despachoConveniencia then .naEfetividade else .foraEfetividade

example : dataTransicaoPreAposentacao ⟨2024, 11, 15⟩ = ⟨2025, 1, 31⟩ := by decide
example : dataTransicaoPreAposentacao ⟨2024, 12, 2⟩ = ⟨2025, 2, 28⟩ := by decide

/-- Condition b) is reachable before the age limit of any category: a 55-year-old with 36 years of service transits whatever the category, while without b) or c) a superintendente-chefe aged 60 or 61 cannot. -/
theorem condicaoB_antes_do_limite (c : CategoriaPSP) :
    transitaPreAposentacao ⟨true, true, c, 55, 36, false, false⟩ = true ∧
    transitaPreAposentacao ⟨true, true, .superintendenteChefe, 61, 35, false, false⟩ = false ∧
    transitaPreAposentacao ⟨true, true, .outra, 60, 0, false, false⟩ = true := by
  cases c <;> decide

/-- Without request and declaration nobody transits, even past the age limit (n.º 1 opening words). -/
theorem sem_requerimento_nao_transita (p : PedidoPreAposentacao) (h : p.requerimento = false) :
    transitaPreAposentacao p = false := by
  simp [transitaPreAposentacao, h]

/-! ## Art. 116: retirement -/

structure SituacaoAposentacao where
  ativoOuPreAp : Bool
  idade : Nat
  /-- general retirement age fixed by law (parameter) -/
  limiteIdadeLei : Nat
  /-- months in pre-retirement, consecutive or not -/
  mesesPreAp : Nat
  requer : Bool
  incapazTodoServicoJSS : Bool
  homologadoDN : Bool
  confirmadoJuntaMedica : Bool
  anosServico : Nat

/-- Source: DL 243/2015 [decreto] art. 116 n.º 2 (vigor 1900-01-01). Retirement without pension reduction for an active or pre-retired officer: a) legal age limit, b) five years in pre-retirement, c) request after 60, d) JSS total incapacity, homologated and confirmed, with at least five years of service. -/
def aposentacaoSemReducao (s : SituacaoAposentacao) : Bool :=
  s.ativoOuPreAp &&
    (decide (s.idade ≥ s.limiteIdadeLei) || decide (s.mesesPreAp ≥ 60) ||
     (s.requer && decide (s.idade ≥ 60)) ||
     (s.incapazTodoServicoJSS && s.homologadoDN && s.confirmadoJuntaMedica && decide (s.anosServico ≥ 5)))

/-- For every category but superintendente-chefe, an officer at the art. 115 pre-retirement limit may instead request retirement without reduction (art. 116 n.º 2 c)). -/
theorem limite60_permite_aposentacao (s : SituacaoAposentacao) (ha : s.ativoOuPreAp = true)
    (hr : s.requer = true) (h : s.idade ≥ limiteIdadePreAposentacao .outra) :
    aposentacaoSemReducao s = true := by
  simp [limiteIdadePreAposentacao] at h
  simp [aposentacaoSemReducao, ha, hr, h]

/-- Total incapacity with less than five years of service gives no right under d); the other routes are unaffected. -/
theorem incapacidade_exige_cinco_anos :
    aposentacaoSemReducao ⟨true, 40, 66, 0, false, true, true, true, 4⟩ = false ∧
    aposentacaoSemReducao ⟨true, 40, 66, 0, false, true, true, true, 5⟩ = true := by decide

/-! ## Art. 118: effective service time -/

inductive TipoPeriodo
  | ativo | equiparada | preApEfetividade | cursoISCPSI | cursoEPP | outro
  deriving DecidableEq, Repr

inductive EfeitoContagem | geral | preApOuAposentacao
  deriving DecidableEq, Repr

structure Periodo where
  tipo : TipoPeriodo
  remunerado : Bool
  prisaoOuSancaoAfastamento : Bool
  decisaoAnuladaOuNula : Bool

/-- Source: DL 243/2015 [decreto] art. 118 (vigor 1900-01-01). Whether a period counts as effective service: active service or equivalent (incl. pre-retirement in effective service); the ISCPSI and EPP entry courses only for pre-retirement and retirement; never unpaid periods, nor prison or removing sanctions unless annulled or null. -/
def contaTempoEfetivo (e : EfeitoContagem) (p : Periodo) : Bool :=
  let tipoConta := match p.tipo with
    | .ativo | .equiparada | .preApEfetividade => true
    | .cursoISCPSI | .cursoEPP => e == .preApOuAposentacao
    | .outro => false
  tipoConta && p.remunerado && !(p.prisaoOuSancaoAfastamento && !p.decisaoAnuladaOuNula)

/-- The entry courses count for pre-retirement but not for the general count. -/
theorem curso_so_para_preAp :
    contaTempoEfetivo .preApOuAposentacao ⟨.cursoEPP, true, false, false⟩ = true ∧
    contaTempoEfetivo .geral ⟨.cursoEPP, true, false, false⟩ = false := by decide

/-! ## Art. 121: training -/

/-- Source: DL 243/2015 [decreto] art. 121 n.º 2 (vigor 1900-01-01). Yearly minimum of 15 hours of police (or recognised) training. -/
def cumpreFormacaoAnual (horas : Nat) : Bool := decide (horas ≥ 15)

inductive AcaoFormacao
  | cfop | cfa
  /-- other promotion or specialisation course: years fixed by despacho, officer works in that area -/
  | promocaoOuEspecializacao (anosDespacho : Nat) (exerceNaArea : Bool)
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 121 n.º 11 (vigor 1900-01-01). Years of compulsory service after the course: 10 after CFOP, 5 after CFA, 1 to 3 (despacho) after other promotion/specialisation courses when working in that area. -/
def periodoObrigatorioAnos : AcaoFormacao → Option Nat
  | .cfop => some 10
  | .cfa => some 5
  | .promocaoOuEspecializacao a e => if e && decide (1 ≤ a) && decide (a ≤ 3) then some a else none
  | .outra => none

/-- Source: DL 243/2015 [decreto] art. 121 n.º 12 (vigor 1900-01-01). An officer who requests exoneration before the n.º 11 period has run must first indemnify the PSP for the training costs. -/
def deveIndemnizarFormacao (acao : AcaoFormacao) (mesesServicoAposConclusao : Nat) (requerExoneracao : Bool) : Bool :=
  requerExoneracao &&
    match periodoObrigatorioAnos acao with
    | some a => decide (mesesServicoAposConclusao < 12 * a)
    | none => false

/-- The CFOP binds twice as long as the CFA: after 9 years an exonerating CFOP graduate pays, a CFA graduate does not. -/
theorem cfop_vs_cfa :
    deveIndemnizarFormacao .cfop 108 true = true ∧ deveIndemnizarFormacao .cfa 108 true = false := by decide

/-! ## Art. 122: CFOP candidacy -/

/-- Source: DL 243/2015 [decreto] art. 122 (vigor 1900-01-01). Literal reading: officers who reach 35 by 31 December of the year of the competition may apply to the CFOP. -/
def elegivelCFOP (nasc : Date) (anoConcurso : Nat) : Bool :=
  decide (idadeEm nasc ⟨anoConcurso, 12, 31⟩ ≥ 35)

/-- Alternative reading of art. 122 as an upper age limit (not older than 35 on 31 December). -/
def elegivelCFOPLimiteMaximo (nasc : Date) (anoConcurso : Nat) : Bool :=
  decide (idadeEm nasc ⟨anoConcurso, 12, 31⟩ ≤ 35)

/-- Source: DL 243/2015 [decreto] art. 122 (vigor 1900-01-01). The yearly despacho may reserve for these candidates a quota of up to 30 % of the vacancies. -/
def quotaCFOPValida (vagas reservadas : Nat) : Bool := decide (reservadas * 100 ≤ 30 * vagas)

/-- The two readings of art. 122 agree only on candidates aged exactly 35 on 31 December. -/
theorem leituras122 :
    elegivelCFOP ⟨1990, 6, 1⟩ 2025 = true ∧ elegivelCFOPLimiteMaximo ⟨1990, 6, 1⟩ 2025 = true ∧
    elegivelCFOP ⟨1985, 6, 1⟩ 2025 = true ∧ elegivelCFOPLimiteMaximo ⟨1985, 6, 1⟩ 2025 = false ∧
    elegivelCFOP ⟨1995, 6, 1⟩ 2025 = false ∧ elegivelCFOPLimiteMaximo ⟨1995, 6, 1⟩ 2025 = true := by decide

/-! ## Art. 129: evaluation periodicity -/

/-- Source: DL 243/2015 [decreto] art. 129 n.º 2 (vigor 1900-01-01). Periodic evaluations cover at most one year (12 months). -/
def periodicaValida (mesesAbrangidos : Nat) : Bool := decide (mesesAbrangidos ≤ 12)

/-- Source: DL 243/2015 [decreto] art. 129 n.º 3 (vigor 1900-01-01). Listed grounds for an extraordinary evaluation: transfer at least six months after the last evaluation, or a superior's order. -/
def fundamentoExtraordinariaListado (transferido : Bool) (mesesDesdeUltima : Nat) (determinadoSuperiormente : Bool) : Bool :=
  (transferido && decide (mesesDesdeUltima ≥ 6)) || determinadoSuperiormente

/-! ## Art. 133: pay in pre-retirement out of effective service -/

/-- Source: DL 243/2015 [decreto] art. 133 (vigor 1900-01-01). 1/36 of the monthly base pay times the service counted in years (months / 12), at most 36: base × min(months, 432) / 432, floored. -/
def remuneracaoPreApFora (base : Cents) (meses : Nat) : Cents :=
  base * ((min meses 432 : Nat) : Int) / 432

/-- Alternative reading of art. 133 counting only completed years. -/
def remuneracaoPreApForaAnosCompletos (base : Cents) (meses : Nat) : Cents :=
  base * ((min (meses / 12) 36 : Nat) : Int) / 36

theorem remuneracaoPreApFora_integral (base : Cents) (meses : Nat) (h : meses ≥ 432) :
    remuneracaoPreApFora base meses = base := by
  unfold remuneracaoPreApFora
  rw [Nat.min_eq_right h]
  exact Int.mul_ediv_cancel base (by decide)

/-- Pay out of effective service never exceeds the base pay. -/
theorem remuneracaoPreApFora_le_base (base : Cents) (hb : 0 ≤ base) (meses : Nat) :
    remuneracaoPreApFora base meses ≤ base := by
  unfold remuneracaoPreApFora
  have hk : ((min meses 432 : Nat) : Int) ≤ 432 := by have := Nat.min_le_right meses 432; omega
  have h1 : base * ((min meses 432 : Nat) : Int) ≤ base * 432 := Int.mul_le_mul_of_nonneg_left hk hb
  have h2 := Int.ediv_le_ediv (by decide : (0 : Int) < 432) h1
  rwa [Int.mul_ediv_cancel base (by decide)] at h2

/-- More service never lowers the pay. -/
theorem remuneracaoPreApFora_monotona (base : Cents) (hb : 0 ≤ base) (m₁ m₂ : Nat) (h : m₁ ≤ m₂) :
    remuneracaoPreApFora base m₁ ≤ remuneracaoPreApFora base m₂ := by
  unfold remuneracaoPreApFora
  have hk : ((min m₁ 432 : Nat) : Int) ≤ ((min m₂ 432 : Nat) : Int) := by
    have : min m₁ 432 ≤ min m₂ 432 := by omega
    omega
  exact Int.ediv_le_ediv (by decide) (Int.mul_le_mul_of_nonneg_left hk hb)

/-- Art. 112 n.º 1 b) requires 36 years of service, the art. 133 cap: those officers always get the full base. -/
theorem preApB_remuneracao_integral (base : Cents) (anos : Nat) (h : anos ≥ 36) :
    remuneracaoPreApFora base (12 * anos) = base :=
  remuneracaoPreApFora_integral base _ (by omega)

/-- The two readings of art. 133 differ: 30 years and 6 months on a 1 800 € base. -/
theorem leituras133_diferem :
    remuneracaoPreApFora 180000 366 = 152500 ∧ remuneracaoPreApForaAnosCompletos 180000 366 = 150000 := by decide

/-! ## Art. 134: pay levels -/

inductive CargoDirecaoPSP | diretorNacional | adjuntoOperacoesSeguranca | outroAdjunto | inspetorNacional
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 134 n.os 2 a 4 (vigor 1900-01-01). TRU level of the base pay of the PSP directors: 86, 74, 68, 68. -/
def nivelTRU : CargoDirecaoPSP → Nat
  | .diretorNacional => 86
  | .adjuntoOperacoesSeguranca => 74
  | .outroAdjunto => 68
  | .inspetorNacional => 68

/-- Source: DL 243/2015 [decreto] art. 134 n.os 6 e 7 (vigor 1900-01-01). Pay position of a subcomissário or agente after definitive appointment: first position during the one-year probation, then automatically the second (later changes come from art. 135). -/
def posicaoInicial (mesesDesdeNomeacaoDefinitiva : Nat) : Nat :=
  if mesesDesdeNomeacaoDefinitiva < 12 then 1 else 2

/-! ## Art. 135: change of pay position -/

structure Avaliacao where
  /-- 0 = menção máxima, 1 = the one immediately below, … -/
  nivel : Nat
  positiva : Bool
  maisBaixa : Bool
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 135 n.º 2 (vigor 1900-01-01). Points per evaluation: 6 for the top mention, 4 for the next, 2 for the next if positive, −2 for the lowest level. -/
def pontos (a : Avaliacao) : Int :=
  if a.maisBaixa then -2 else
  match a.nivel with
  | 0 => 6
  | 1 => 4
  | 2 => if a.positiva then 2 else 0
  | _ => 0

def totalPontos : List Avaliacao → Int
  | [] => 0
  | a :: r => pontos a + totalPontos r

def numPositivas : List Avaliacao → Nat
  | [] => 0
  | a :: r => (if a.positiva then 1 else 0) + numPositivas r

/-- Source: DL 243/2015 [decreto] art. 135 n.º 1 (vigor 1900-01-01). Mandatory change of pay position: at least three positive evaluations and at least 12 points, both in the current position. -/
def alteracaoObrigatoria (avs : List Avaliacao) : Bool :=
  decide (numPositivas avs ≥ 3) && decide (totalPontos avs ≥ 12)

/-- Source: DL 243/2015 [decreto] art. 135 n.º 3 (vigor 1900-01-01). The change takes effect on 1 January of its year, unless it results from promotion or entry. -/
def dataEfeitoAlteracao (data : Date) (promocaoOuIngresso : Bool) : Date :=
  if promocaoOuIngresso then data else ⟨data.y, 1, 1⟩

def maxima : Avaliacao := ⟨0, true, false⟩
def segunda : Avaliacao := ⟨1, true, false⟩
def terceira : Avaliacao := ⟨2, true, false⟩
def minima : Avaliacao := ⟨3, false, true⟩

/-- 12 points from two top mentions are not enough: three positive evaluations are needed. -/
theorem dois_maximos_insuficientes :
    totalPontos [maxima, maxima] = 12 ∧ alteracaoObrigatoria [maxima, maxima] = false ∧
    alteracaoObrigatoria [maxima, maxima, minima, maxima] = true := by decide

theorem terceiras_pontos (n : Nat) :
    totalPontos (List.replicate n terceira) = 2 * n ∧ numPositivas (List.replicate n terceira) = n := by
  induction n with
  | zero => simp [totalPontos, numPositivas]
  | succ k ih =>
    simp only [List.replicate_succ, totalPontos, numPositivas]
    refine ⟨?_, ?_⟩
    · rw [ih.1]; simp [pontos, terceira]; omega
    · rw [ih.2]; simp [terceira]; omega

/-- With only third-rank (lowest positive) mentions, six evaluations are needed; three positive are not enough. -/
theorem terceiras_precisam_seis (n : Nat) :
    alteracaoObrigatoria (List.replicate n terceira) = decide (n ≥ 6) := by
  have h := terceiras_pontos n
  unfold alteracaoObrigatoria
  rw [h.1, h.2]
  by_cases hn : n ≥ 6
  · have : (2 * (n : Int)) ≥ 12 := by omega
    simp [hn, this]; omega
  · have : ¬ (2 * (n : Int)) ≥ 12 := by omega
    simp [hn, this]

/-! ## Art. 140: mobility compensation -/

inductive Trajeto | continente | continenteRegiao | entreRegioes | entreIlhasMesmaRegiao
  deriving DecidableEq, Repr

structure Colocacao where
  /-- promotion, invitation, service convenience or comissão de serviço -/
  modoQualificado : Bool
  distanciaKm : Nat
  mudouResidencia : Bool
  trajeto : Trajeto
  periodoExperimentalOuPrimeiraColocacao : Bool
  alunoCursoIngresso : Bool

/-- Source: DL 243/2015 [decreto] art. 140 n.os 1, 4 e 5 (vigor 1900-01-01). Entitlement: qualifying placement more than 50 km from the usual residence with an effective change of residence; not in probation or first placement, nor for students of the entry courses. -/
def temDireitoCompensacao (c : Colocacao) : Bool :=
  c.modoQualificado && decide (c.distanciaKm > 50) && c.mudouResidencia &&
    !c.periodoExperimentalOuPrimeiraColocacao && !c.alunoCursoIngresso

/-- Source: DL 243/2015 [decreto] art. 140 n.os 1 a 3 (vigor 1900-01-01). Days of ajudas de custo: 30 on the mainland, 60 between the mainland and the regions or between regions, 30 between islands of the same region. -/
def diasAjudasCusto (c : Colocacao) : Nat :=
  if temDireitoCompensacao c then
    match c.trajeto with
    | .continente => 30
    | .continenteRegiao | .entreRegioes => 60
    | .entreIlhasMesmaRegiao => 30
  else 0

/-- Source: DL 243/2015 [decreto] art. 140 n.os 2 e 3 (vigor 1900-01-01). Baggage limit (m³) covered with the transport expenses, outside the mainland-only case. -/
def limiteBagagemM3 (c : Colocacao) : Option Nat :=
  if temDireitoCompensacao c && c.trajeto != .continente then some 4 else none

/-- Source: DL 243/2015 [decreto] art. 140 n.º 7 (vigor 1900-01-01). On early end of the placement at the officer's initiative, reimbursement proportional to the unserved part of the fixed period, floored. -/
def reposicao (compensacao : Cents) (prazoDias cumpridoDias : Nat) (iniciativaInteressado : Bool) : Cents :=
  if iniciativaInteressado && decide (cumpridoDias < prazoDias) then
    compensacao * ((prazoDias - cumpridoDias : Nat) : Int) / (prazoDias : Int)
  else 0

/-- N.º 3 gives the same days as the mainland case; it differs only by the baggage allowance. -/
theorem entreIlhas_igual_continente (c : Colocacao) :
    diasAjudasCusto { c with trajeto := .entreIlhasMesmaRegiao } = diasAjudasCusto { c with trajeto := .continente } ∧
    limiteBagagemM3 { c with trajeto := .continente } = none := by
  simp [diasAjudasCusto, limiteBagagemM3, temDireitoCompensacao]

/-- Exactly 50 km gives nothing; 51 km does. -/
theorem cinquenta_km :
    diasAjudasCusto ⟨true, 50, true, .continente, false, false⟩ = 0 ∧
    diasAjudasCusto ⟨true, 51, true, .continente, false, false⟩ = 30 := by decide

/-! ## Art. 146 n.º 3: food reinforcement -/

/-- Source: DL 243/2015 [decreto] art. 146 n.º 3 (vigor 1900-01-01). During UEP specialisation courses: in-kind reinforcement worth 40 % of the daily food allowance (exact, units of 10⁻⁵ cent). -/
def reforcoAlimentar (cursoEspecializacaoUEP : Bool) (abonoDiario : Cents) : Int :=
  if cursoEspecializacaoUEP then scaled abonoDiario 40000 else 0

/-! ## Art. 148: safeguard regimes -/

/-- Source: DL 243/2015 [decreto] art. 167 (vigor 1900-01-01). Entry into force: first day of the second month after publication (2015-10-19). -/
def entradaEmVigor : Date := ⟨2015, 12, 1⟩

/-- Source: DL 243/2015 [decreto] art. 148 n.º 1 (vigor 1900-01-01). One third of the vacancies in promotion competitions to comissário and subintendente is reserved for officers without the ISCPSI CFOP (floored). -/
def vagasReservadasSemCFOP (vagas : Nat) : Nat := vagas / 3

/-- Source: DL 243/2015 [decreto] art. 148 n.º 2 (vigor 1900-01-01). Transitional promotion to comissário by seniority, until 2019: subcomissários without CFOP with more than 12 years in the category at entry into force. -/
def regimeTransitorioComissario (semCFOP : Bool) (anosCategoriaNaEntradaEmVigor : Nat) (ano : Nat) : Bool :=
  semCFOP && decide (anosCategoriaNaEntradaEmVigor > 12) && decide (ano ≤ 2019)

/-- Source: DL 243/2015 [decreto] art. 148 n.º 2 b) (vigor 1900-01-01). Yearly vacancies of the transitional regime are limited to 45. -/
def vagasTransitoriasValidas (vagas : Nat) : Bool := decide (vagas ≤ 45)

/-- Source: DL 243/2015 [decreto] art. 148 n.º 4 (vigor 1900-01-01). Officers who met the DL 299/2009 minimum service time at entry into force are recognised the access condition. Source: DL 243/2015 [decreto] art. 148 n.os 5 e 6 (vigor 1900-01-01). Where the new minimum seniority is higher, the old one stays until the officer's first promotion under this decree. -/
def tempoMinimoAplicavel (novo antigo : Nat) (promovidoNaVigencia : Bool) : Nat :=
  if promovidoNaVigencia then novo else min novo antigo

def cumpreTempoMinimo (servico novo antigo : Nat) (cumpriaAntigoNaEntradaEmVigor promovidoNaVigencia : Bool) : Bool :=
  (cumpriaAntigoNaEntradaEmVigor && !promovidoNaVigencia) ||
    decide (servico ≥ tempoMinimoAplicavel novo antigo promovidoNaVigencia)

/-! ## Arts. 154 and 154-A: supplements -/

/-- Source: DL 243/2015 [decreto] art. 154 n.º 2 (vigor 2026-01-01). Fixed component of the service and risk supplement: 300 € from 2024-07-01, 350 € from 2025-01-01, 400 € from 2026-01-01 (earlier values not in this article). -/
def componenteFixaSuplementoRisco (t : Date) : Option Cents :=
  if (⟨2026, 1, 1⟩ : Date) ≤ t then some 40000
  else if (⟨2025, 1, 1⟩ : Date) ≤ t then some 35000
  else if (⟨2024, 7, 1⟩ : Date) ≤ t then some 30000
  else none

theorem componenteFixa_monotona (t₁ t₂ : Date) (h : t₁ ≤ t₂) (v₁ v₂ : Cents)
    (h₁ : componenteFixaSuplementoRisco t₁ = some v₁) (h₂ : componenteFixaSuplementoRisco t₂ = some v₂) :
    v₁ ≤ v₂ := by
  show (v₁ : Int) ≤ v₂
  have hk : t₁.key ≤ t₂.key := h
  unfold componenteFixaSuplementoRisco at h₁ h₂
  have e : ∀ a b : Date, (a ≤ b) = (a.key ≤ b.key) := fun _ _ => rfl
  simp only [e, Date.key] at h₁ h₂ hk
  by_cases a1 : 20260101 ≤ t₁.y * 10000 + t₁.m * 100 + t₁.d <;>
  by_cases a2 : 20250101 ≤ t₁.y * 10000 + t₁.m * 100 + t₁.d <;>
  by_cases a3 : 20240701 ≤ t₁.y * 10000 + t₁.m * 100 + t₁.d <;>
  by_cases b1 : 20260101 ≤ t₂.y * 10000 + t₂.m * 100 + t₂.d <;>
  by_cases b2 : 20250101 ≤ t₂.y * 10000 + t₂.m * 100 + t₂.d <;>
  by_cases b3 : 20240701 ≤ t₂.y * 10000 + t₂.m * 100 + t₂.d <;>
  simp [a1, a2, a3, b1, b2, b3] at h₁ h₂ <;> subst h₁ <;> subst h₂ <;> first | decide | omega

inductive CarreiraPatrulha | chefe | agente
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 154-A n.º 3 (vigor 2026-01-01). Yearly IPC update from 2028: `k` updates applied in 2028, 2029, … on the previous value, floored. -/
def atualizarIPC (ipc : Nat → Rate) (v : Cents) : Nat → Cents
  | 0 => v
  | k + 1 => let p := atualizarIPC ipc v k; p * (100000 + ipc (2028 + k)) / 100000

/-- Source: DL 243/2015 [decreto] art. 154-A n.º 2 (vigor 2026-01-01). Monthly patrol supplement: in 2026 chefes 90,03 €, agentes 84,13 €; from 2027 chefes 115,03 €, agentes 109,13 €; then updated by the IPC from 2028 (n.º 3). -/
def suplementoPatrulha (ipc : Nat → Rate) (c : CarreiraPatrulha) (ano : Nat) : Option Cents :=
  if ano < 2026 then none
  else if ano = 2026 then some (match c with | .chefe => 9003 | .agente => 8413)
  else some (atualizarIPC ipc (match c with | .chefe => 11503 | .agente => 10913) (ano - 2027))

/-- In 2026 and 2027 the chefe/agente gap is 5,90 € and the 2027 rise is 25 € for both careers. -/
theorem patrulha_gap (ipc : Nat → Rate) :
    suplementoPatrulha ipc .chefe 2026 = some 9003 ∧ suplementoPatrulha ipc .agente 2026 = some 8413 ∧
    suplementoPatrulha ipc .chefe 2027 = some 11503 ∧ suplementoPatrulha ipc .agente 2027 = some 10913 ∧
    (11503 - 9003 : Int) = 10913 - 8413 ∧ (9003 - 8413 : Int) = 11503 - 10913 := by
  simp [suplementoPatrulha, atualizarIPC]

/-! ## Art. 162: moderate service -/

inductive JuntaCompetente | juntaLocal | jss
  deriving DecidableEq, Repr

/-- Source: DL 243/2015 [decreto] art. 162 n.os 3 e 4 (vigor 1900-01-01). Health board competent for moderate service: the local boards up to 180 days, the JSS above 180 and up to 365 days (none beyond, save later reassessment). -/
def juntaServicosModerados (dias : Nat) : Option JuntaCompetente :=
  if dias ≤ 180 then some .juntaLocal
  else if dias ≤ 365 then some .jss
  else none

/-- The two competences do not overlap and leave no gap up to 365 days. -/
theorem servicosModerados_particao (d : Nat) (h : 1 ≤ d ∧ d ≤ 365) :
    (juntaServicosModerados d = some .juntaLocal ↔ d ≤ 180) ∧
    (juntaServicosModerados d = some .jss ↔ 180 < d) := by
  unfold juntaServicosModerados
  by_cases h1 : d ≤ 180
  · simp [h1] <;> omega
  · have h2 : d ≤ 365 := h.2
    simp [h1, h2] <;> omega

end Law.Acts.DL_243_2015.P021
