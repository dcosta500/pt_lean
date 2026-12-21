import Law.Common

/-!
# Portaria 57-A/2015 (RECI), batch 028: innovation/entrepreneurship and SME qualification incentives; Part III expenses

## Articles formalized
* Part II, Title II, Section I (inovação empresarial e empreendedorismo): art. 21 (tipologia), art. 22 (regime
  contratual), art. 26 (elegibilidade dos projetos), art. 29 (elegibilidade dos beneficiários), art. 30 (natureza e
  limite), art. 30-B (incentivo reembolsável), art. 31 (taxas), art. 32 (despesas elegíveis), art. 35 (obrigações),
  art. 36 (prazos de decisão), art. 37 (prorrogação), art. 38 (redução).
* Section II (qualificação e internacionalização das PME): art. 48 (beneficiários), art. 49 (limites), art. 50 (taxas).
* Part III (modernização da Administração Pública): art. 89 (despesas elegíveis), art. 90 (despesas não elegíveis).
* Art. 92 is triaged (result indicators; the targets are left to the avisos).

## Modelling choices and readings
* Money is `Cents`, rates milli-percent (`Law.Common`). Percentage tests cross-multiply exactly (`geqPct`/`leqPct`);
  amounts produced by a rate stay in units of 10^-5 cent (`Law.scaled`): the text prescribes no rounding.
* Judgments ("devidamente justificados", "interesse especial", "condições de mercado", flags fixed in avisos or by
  ministerial despacho) are `Bool` inputs. "Dias úteis" are naturals counted by the caller.
* Art. 26 n.º 2 c) "exceder em, pelo menos, 200 % o valor contabilístico": two readings (costs ≥ 200 % of the book
  value, or costs ≥ book value + 200 %, i.e. 300 %). Both are encoded; the default `diversificacaoOk` takes the first
  (the usual reading of the GBER wording it copies); `leituras_200_diferem` gives the cases where they part.
* Art. 26 n.º 6 g) "pelo menos duas das entidades acreditadas ... quando as houver": at least `min 2 available`.
* Art. 29 n.º 1 c), n.º 2 c), art. 21 n.º 5, art. 48 n.º 3 d): year/month windows are computed with `addMonths`.
* Art. 30-B n.º 2 d): "primeiro dia do sétimo mês após a data" is read as the first day of the month 7 months after the
  month of the date; "o prazo de reembolso inicia-se" is read as the start of the total term of b) (grace period
  included). Semiannual instalments are due every 6 months after the grace period.
* Art. 31: majoração ii) and iv) are restricted to PME (and ii) to investment below 15 M€) as the text says; v) is
  5 p.p., or 10 p.p. for female or young initiative. n.º 2 splits the n.º 1 amount 50/50 (the reimbursable half is the
  floor of the half, in 10^-5 cent). n.º 3: the ESB check needs the gross-grant-equivalent of the package, which the
  regional aid map (outside the DB) determines; it is an input, and the excess is cut from the non-reimbursable part.
  A PME choosing "Capitalização PME" (iv) waives the reimbursable half of n.º 2; this is read as consistent (it simply
  receives the non-reimbursable half), not as a conflict with n.º 2.
* Art. 36 n.º 1 c): the suspension is "o período referido no n.º 2 do artigo 10.º", 10 working days (read from art. 10).
* Art. 37/38: original limits are those of art. 26 n.º 1 g) (24 months) and n.º 6 c) (12 months, vales). Months of the
  extension are numbered from 1; the bands of art. 38 ("até ao final do primeiro, segundo ...") are read as applying to
  the expenses realised within each quarter of the extension (the literal cumulative reading overlaps).
* Art. 50 e), f) cap the FSE contribution, not the incentive rate; they are a separate function.

## Findings
* Art. 32 n.º 1 e) (depends on the reading) makes eligible the «Aquisição de serviços de execução de
  cadastro predial do prédio ou prédios em que incide a operação ou o projeto», but no article of
  the section names a rate for it: art. 31 n.º 1 covers the expenses «nas alíneas a), b) e c) do
  n.º 1 e nos n.os 4 a 6 do artigo 32.º», n.º 5 covers training (d)) and n.º 6 the vale. Art. 2-A
  n.º 1 leaves the maximum rate to the specific provisions of each type of investment.
  - If the enumerations of art. 31 are exhaustive (it has no residual rate), an e) expense is
    eligible but yields no incentive (`cadastro_sem_taxa`).
  - If e) follows the rate of the other investment expenses of n.º 1, the defect disappears; by its
    letter, the list of art. 31 n.º 1 does not include e). No definition encodes that second
    reading.

## Notes (not findings)
* Art. 31 n.º 1 and n.º 3 both cap the rate at 75 % (redundant). Majorations can reach 85 % for a micro/small firm
  (`taxa31_teto_vincula`). The 75 % cap guarantees the 25 % own contribution of art. 26 n.º 1 c) (`contribuicao_propria_25`).
* Art. 31 has a deliberate cliff at 15 M€ of eligible investment: the base rate of a PME drops from 45/35 to 15 p.p.
  (`cliff_15_milhoes`).
* Training rates of art. 31 n.º 5 and art. 50 n.º 1 c) coincide; the 70 % cap binds only for micro/small firms training
  disadvantaged workers (`formacao_teto_so_micro_pequena`).
* Art. 35 n.º 1 a) is "(Revogada)" in the DB text but its sub-items i) to iii) are still printed; they are encoded as
  they stand (likely a consolidation artefact).
* Art. 32 n.º 2 d) and art. 35 n.º 2 fix the same 5/3-year retention (`retencao_coincide`).
* An entrepreneurship project needs a PME under two years (art. 21 n.º 5); the vale needs a firm under three years
  (art. 29 n.º 2 c)).

## Left out
Art. 26 n.º 3 (Commission approval, a flag only), n.º 7 (thresholds set in avisos), n.º 8 c) (suspension of aid
requests); art. 30 n.º 2 (substitution of the bank loan, aviso-dependent); art. 32 n.º 4-5, 10-11 beyond flags; art. 89
n.º 4, 5, 8 (simplified costs, leasing rules of DL 159/2014, aviso restrictions); art. 92 (triaged).
-/

namespace Law.Acts.Portaria_57_A_2015.P028

open Law

/-! ## Helpers -/

/-- `n` months after `d`; the last day of the month when `d.d` does not exist there. -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- First day of the month `n` months after the month of `d`. -/
def primeiroDiaMes (d : Date) (n : Nat) : Date := addMonths ⟨d.y, d.m, 1⟩ n

def leD (a b : Date) : Bool := decide (a ≤ b)
def ltD (a b : Date) : Bool := decide (a < b)
def minD (a b : Date) : Date := if a ≤ b then a else b

/-- `a ≥ r % of b`, exact. -/
def geqPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 ≥ b * r)
/-- `a ≤ r % of b`, exact. -/
def leqPct (a b : Cents) (r : Rate) : Bool := decide (a * 100000 ≤ b * r)

/-- Company size (micro and small are treated alike everywhere in this batch, but kept apart). -/
inductive Dimensao | micro | pequena | media | naoPME
  deriving DecidableEq, Repr

def Dimensao.pme : Dimensao → Bool
  | .naoPME => false
  | _ => true

/-- Fifteen million euros, in cents. -/
def quinzeMilhoes : Cents := 1500000000

/-! ## Art. 21: project typologies -/

inductive Area21
  | inovacaoNaoPME | inovacaoPME | empreendedorismo | valeEmpreendedorismo
  deriving DecidableEq, Repr

/-- The initial-investment purposes of n.º 4 a) i) to iv). -/
inductive Finalidade | novoEstabelecimento | aumentoCapacidade | diversificacao | alteracaoFundamental
  deriving DecidableEq, Repr

structure Projeto21 where
  area : Area21
  dimensao : Dimensao
  /-- n.º 1 a)/b), n.º 3 a)/b): the project falls in one of the listed typologies -/
  tipologiaListada : Bool
  /-- n.º 1: integrated in national/international productive innovation activities -/
  ambitoNacionalInternacional : Bool
  lisboaOuAlgarve : Bool
  /-- n.º 2: in favour of a new activity (Reg. 651/2014 definition) -/
  novaAtividade : Bool
  inovador : Bool
  transacionavelInternacionalizavel : Bool
  elevadaIncorporacaoNacional : Bool
  finalidade : Option Finalidade
  meraExpansaoOuModernizacao : Bool
  /-- n.º 5 -/
  dataCriacao : Date
  dataReferencia : Date
  setorElegivel5 : Bool
  /-- n.º 8 -/
  consultoriaArranque : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 21 n.º 1, n.º 2, n.º 3, n.º 4, n.º 5, n.º 6, n.º 8 (vigor 2015-06-20). Whether a
project fits a typology: innovation Não PME needs national/international scope and, in Lisboa or Algarve, a new
activity; both innovation areas need an innovative, tradable, high-national-content initial investment for one of the
four purposes and never a mere expansion/modernisation; entrepreneurship needs a PME under two years, an eligible sector
and a new establishment; the vale finances consultancy for the start-up. -/
def tipologiaOk (p : Projeto21) : Bool :=
  let inv4 := p.inovador && p.transacionavelInternacionalizavel && p.elevadaIncorporacaoNacional
    && p.finalidade.isSome && !p.meraExpansaoOuModernizacao
  match p.area with
  | .inovacaoNaoPME =>
      p.tipologiaListada && p.ambitoNacionalInternacional && (!p.lisboaOuAlgarve || p.novaAtividade) && inv4
  | .inovacaoPME => p.dimensao.pme && p.tipologiaListada && inv4
  | .empreendedorismo =>
      p.dimensao.pme && ltD p.dataReferencia (addMonths p.dataCriacao 24) && p.setorElegivel5
      && p.inovador && p.transacionavelInternacionalizavel && p.elevadaIncorporacaoNacional
      && p.finalidade == some .novoEstabelecimento
  | .valeEmpreendedorismo => p.consultoriaArranque

/-- Source: Portaria 57-A/2015 [anexo] art. 21 n.º 9 (vigor 2015-06-20). A training component may be attached to every
typology except the vale empreendedorismo. -/
def admiteFormacao (a : Area21) : Bool := a != .valeEmpreendedorismo

/-- In Lisboa/Algarve a Não PME expansion of an existing activity never fits, whatever else holds. -/
theorem lisboa_algarve_so_nova_atividade (p : Projeto21) (h1 : p.area = .inovacaoNaoPME)
    (h2 : p.lisboaOuAlgarve = true) (h3 : p.novaAtividade = false) : tipologiaOk p = false := by
  simp [tipologiaOk, h1, h2, h3]

/-! ## Art. 22: regime contratual -/

/-- Source: Portaria 57-A/2015 [anexo] art. 22 n.º 1, n.º 2, n.º 4 (vigor 1900-01-01). Regime contratual: projects of special
interest (eligible cost ≥ 25 M€ and special interest), of strategic interest (joint despacho, any cost), or highly
mobile entrepreneurship projects recognised as strategic by joint despacho; they must also meet the eligibility and
selection criteria and obtain the authority's pre-commitment. -/
def regimeContratual (custoTotalElegivel : Cents) (especialInteresse despachoConjunto empreendedorismoMovel
    cumpreCriterios preVinculacao : Bool) : Bool :=
  ((decide (custoTotalElegivel ≥ 2500000000) && especialInteresse) || despachoConjunto
    || (empreendedorismoMovel && despachoConjunto))
  && cumpreCriterios && preVinculacao

/-- Source: Portaria 57-A/2015 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Different rules may apply in the regime contratual when
a more favourable EU-funded investment incentive regime exists in another member state, subject to state-aid and
programme eligibility rules. -/
def regrasDiferentes22 (regimeMaisFavoravel auxiliosEstado elegibilidadePO : Bool) : Bool :=
  regimeMaisFavoravel && auxiliosEstado && elegibilidadePO

/-! ## Art. 26: project eligibility -/

structure Projeto26 where
  dataCandidaturaOuPedidoAuxilio : Date
  dataInicioTrabalhos : Date
  analiseEstrategica : Bool
  viabilidade : Bool
  fontesAsseguradas : Bool
  custosElegiveis : Cents
  /-- own or third-party resources free of any state financing -/
  recursosSemFinanciamentoEstatal : Cents
  efeitoIncentivo : Bool
  turismo : Bool
  arquiteturaAprovadaOuComunicacaoPrevia : Bool
  alinhadoEstrategiaTurismo : Bool
  duracaoMeses : Nat
  duracaoJustificada : Bool
  temFormacao : Bool
  formacaoConforme : Bool
  dataComunicacaoDecisao : Date
  dataInicioExecucao : Date
  habitacaoPeriodica : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 1 (vigor 2018-12-11). Criteria a) to j) (all areas except the vale):
application or aid request before the start of works; strategic analysis; viability and financing with at least
25 % of eligible costs from resources free of state financing; incentive effect; tourism licensing and alignment;
at most 24 months unless justified; coherent training; execution starts within six months of the decision; no
timeshare tourism. -/
def criterios26n1 (p : Projeto26) : Bool :=
  ltD p.dataCandidaturaOuPedidoAuxilio p.dataInicioTrabalhos
  && p.analiseEstrategica
  && p.viabilidade && p.fontesAsseguradas && geqPct p.recursosSemFinanciamentoEstatal p.custosElegiveis 25000
  && p.efeitoIncentivo
  && (!p.turismo || (p.arquiteturaAprovadaOuComunicacaoPrevia && p.alinhadoEstrategiaTurismo))
  && (decide (p.duracaoMeses ≤ 24) || p.duracaoJustificada)
  && (!p.temFormacao || p.formacaoConforme)
  && leD p.dataInicioExecucao (addMonths p.dataComunicacaoDecisao 6)
  && !p.habitacaoPeriodica

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 2 b) (vigor 2018-12-11). Fundamental change of the production process:
eligible costs must exceed the depreciation of the assets of the activity over the three preceding fiscal years. -/
def alteracaoFundamentalOk (custos amortizacao3Anos : Cents) : Bool := decide (custos > amortizacao3Anos)

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 2 c) (vigor 2018-12-11). Diversification: eligible costs at least 200 % of the
book value of the reused assets (reading "≥ 200 % of"). -/
def diversificacaoOk (custos valorContabilistico : Cents) : Bool := geqPct custos valorContabilistico 200000

/-- The other reading of n.º 2 c): costs exceed the book value by at least 200 % of it (≥ 300 %). -/
def diversificacaoOkExcede (custos valorContabilistico : Cents) : Bool := geqPct custos valorContabilistico 300000

/-- The two readings differ exactly when costs lie in [200 %, 300 %) of the book value. -/
theorem leituras_200_diferem (c v : Cents) :
    (diversificacaoOk c v = true ∧ diversificacaoOkExcede c v = false) ↔
      (c * 100000 ≥ v * 200000 ∧ c * 100000 < v * 300000) := by
  simp [diversificacaoOk, diversificacaoOkExcede, geqPct]

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 2 d) (vigor 2018-12-11). Capacity increase (art. 21 n.º 4 a) ii)): at least
20 % of the installed capacity of the pre-project year. -/
def aumentoCapacidadeOk (aumento capacidadeInstalada : Int) : Bool := geqPct aumento capacidadeInstalada 20000

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 2, n.º 4 (vigor 2018-12-11). Extra criteria for the innovation areas, by
purpose: cost-benefit analysis in the regime contratual; the purpose tests b) to d); for Não PME the smart
specialisation domains and no substantial job loss elsewhere in the EU. -/
def criterios26n2n4 (naoPME regimeContratual analiseCustoBeneficio : Bool) (f : Finalidade)
    (custos amortizacao3Anos valorContabilistico : Cents) (aumento capacidade : Int)
    (dominiosPrioritarios semPerdaEmpregoUE : Bool) : Bool :=
  (!regimeContratual || analiseCustoBeneficio)
  && (match f with
      | .alteracaoFundamental => alteracaoFundamentalOk custos amortizacao3Anos
      | .diversificacao => diversificacaoOk custos valorContabilistico
      | .aumentoCapacidade => aumentoCapacidadeOk aumento capacidade
      | .novoEstabelecimento => true)
  && (!naoPME || (dominiosPrioritarios && semPerdaEmpregoUE))

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 5 (vigor 2018-12-11). A project in a new economic activity must show, at its
completion, turnover associated with that activity. -/
def novaAtividadeOk (novaAtividade : Bool) (volumeNegociosAtividade : Cents) : Bool :=
  !novaAtividade || decide (volumeNegociosAtividade > 0)

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 6 (vigor 2018-12-11). Vale empreendedorismo: application before contracting the
provider; financing; at most 12 months unless justified; not an ongoing project of the accredited entity; clear problem;
incremental, non-recurring activity; purchase from an accredited entity after consulting at least two accredited
entities in the domain, when there are that many. -/
def criteriosVale26 (candidatura contratacao : Date) (fontes : Bool) (duracaoMeses : Nat) (justificado naoEmCurso
    problemaClaro incremental acreditada : Bool) (acreditadasNoDominio consultadas : Nat) : Bool :=
  ltD candidatura contratacao && fontes && (decide (duracaoMeses ≤ 12) || justificado) && naoEmCurso
  && problemaClaro && incremental && acreditada && decide (consultadas ≥ min 2 acreditadasNoDominio)

/-- Source: Portaria 57-A/2015 [anexo] art. 26 n.º 8 b) (vigor 2018-12-11). An aid request is usable only in the call immediately
following its submission and only by the company that submitted it; never for the vale (a). -/
def pedidoAuxilioUtilizavel (vale mesmaEmpresa concursoImediatamenteSeguinte : Bool) : Bool :=
  !vale && mesmaEmpresa && concursoImediatamenteSeguinte

/-! ## Art. 29: beneficiary eligibility -/

/-- Source: Portaria 57-A/2015 [anexo] art. 29 n.º 1, n.º 3 (vigor 2020-11-06). Beneficiaries other than the vale: balanced
financial situation; previous projects for the same establishment completed (except regime contratual or aviso
exemption); no closure of the same or a similar activity in the EEA in the two years before the application, and no
concrete plan to close it within two years after the project's completion. -/
def beneficiario29n1 (equilibrada concluiuAnteriores regimeContratualOuExcecao : Bool) (candidatura conclusaoPrevista : Date)
    (encerramento encerramentoPlaneado : Option Date) : Bool :=
  equilibrada && (concluiuAnteriores || regimeContratualOuExcecao)
  && (match encerramento with
      | none => true
      | some e => !(leD e candidatura && leD candidatura (addMonths e 24)))
  && (match encerramentoPlaneado with
      | none => true
      | some e => !leD e (addMonths conclusaoPrevista 24))

/-- Source: Portaria 57-A/2015 [anexo] art. 29 n.º 2, n.º 3 (vigor 2020-11-06). Vale empreendedorismo: positive net worth, no
approved project under art. 21 n.º 3 or n.º 5, firm created less than three years before the application. -/
def beneficiarioVale29 (situacaoLiquida : Cents) (temProjetoN3ouN5 : Bool) (criacao candidatura : Date) : Bool :=
  decide (situacaoLiquida > 0) && !temProjetoN3ouN5 && ltD candidatura (addMonths criacao 36)

/-! ## Art. 30, 30-B: nature of the incentive and reimbursement plan -/

/-- Source: Portaria 57-A/2015 [anexo] art. 30 n.º 1, n.º 3, n.º 6 (vigor 2018-12-11). The reimbursable component is available
(hybrid format) except for Não PME, for projects of at least 15 M€ of eligible investment and for the vale (grant only). -/
def podeTerReembolsavel (d : Dimensao) (investimentoElegivel : Cents) (vale : Bool) : Bool :=
  d.pme && decide (investimentoElegivel < quinzeMilhoes) && !vale

/-- Source: Portaria 57-A/2015 [anexo] art. 30 n.º 6 (vigor 2018-12-11), art. 31 n.º 6 (vigor 2022-04-09). Vale
empreendedorismo: grant of at most 75 % of the eligible expenses, capped at 15 000 euros per project (10^-5 cent). -/
def incentivoValeEmpreendedorismo (despesas : Cents) : Int := min (scaled despesas 75000) (1500000 * 100000)

/-- The 15 000 € cap binds exactly above 20 000 € of eligible expenses. -/
theorem vale_teto_vincula (d : Cents) :
    incentivoValeEmpreendedorismo d = scaled d 75000 ↔ d ≤ 2000000 := by
  unfold incentivoValeEmpreendedorismo scaled
  unfold Cents at *
  rw [Int.min_def]; split <;> constructor <;> intro <;> omega

/-- Source: Portaria 57-A/2015 [anexo] art. 30 n.º 7 (vigor 2018-12-11). Training expenses (art. 32 n.º 1 d)) are always
non-reimbursable. -/
def formacaoNaoReembolsavel : Bool := true

/-- Reimbursement term structure: grace years and repayment years. -/
structure PlanoReembolso where
  carenciaAnos : Nat
  reembolsoAnos : Nat
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 30-B n.º 1, n.º 2 a), b) (vigor 2018-12-11). Interest-free, charge-free plan of
8 years (2 grace + 6 repayment); 10 years (3 + 7) for new hotels and tourist complexes. -/
def plano30B (novoHotelOuConjuntoTuristico : Bool) : PlanoReembolso :=
  if novoHotelOuConjuntoTuristico then ⟨3, 7⟩ else ⟨2, 6⟩

/-- Source: Portaria 57-A/2015 [anexo] art. 30-B n.º 2 d) (vigor 2018-12-11). The term starts on the first day of the month after
the first payment, or on the first day of the seventh month after the acceptance/contract, whichever comes first. -/
def inicioPrazo30B (primeiroPagamento aceitacao : Date) : Date :=
  minD (primeiroDiaMes primeiroPagamento 1) (primeiroDiaMes aceitacao 7)

/-- Source: Portaria 57-A/2015 [anexo] art. 30-B n.º 2 c) (vigor 2018-12-11). Semiannual equal instalments after the grace
period: number of instalments and due date of instalment `k` (from 1). -/
def numPrestacoes (p : PlanoReembolso) : Nat := 2 * p.reembolsoAnos

def vencimento (p : PlanoReembolso) (inicio : Date) (k : Nat) : Date :=
  addMonths inicio (12 * p.carenciaAnos + 6 * k)

/-- Source: Portaria 57-A/2015 [anexo] art. 30-B n.º 2 e) (vigor 2018-12-11). The grace period may be extended (or repayment
suspended) only for companies hit by natural disasters. -/
def carenciaAlargavel (calamidadeNatural : Bool) : Bool := calamidadeNatural

/-- The last semiannual instalment falls exactly at the end of the total term (8 or 10 years): b) and c) agree. -/
theorem ultima_prestacao_no_termo (hotel : Bool) (inicio : Date) :
    vencimento (plano30B hotel) inicio (numPrestacoes (plano30B hotel))
      = addMonths inicio (if hotel then 120 else 96) := by
  cases hotel <;> rfl

/-! ## Art. 31: financing rates -/

structure Projeto31 where
  dimensao : Dimensao
  investimentoElegivel : Cents
  baixaDensidadeOuCalamidade : Bool
  prioridadeSetorial : Bool
  empregoQualificadoNovaUnidade : Bool
  /-- waives the reimbursable component and brings additional equity (as set in the aviso) -/
  capitalizacao : Bool
  empreendedorismo : Bool
  iniciativaFemininaOuJovem : Bool

/-- Source: Portaria 57-A/2015 [anexo] art. 31 n.º 1 a) (vigor 2022-04-09). Base rate: 15 p.p. for investments of at least
15 M€ or Não PME; otherwise 35 p.p. for medium and 45 p.p. for micro and small firms. -/
def taxaBase31 (p : Projeto31) : Rate :=
  if p.investimentoElegivel ≥ quinzeMilhoes || p.dimensao = .naoPME then 15000
  else if p.dimensao = .media then 35000 else 45000

/-- Source: Portaria 57-A/2015 [anexo] art. 31 n.º 1 b) (vigor 2022-04-09). Majorations: low density / disasters 10; sectoral
priorities 10 (PME, investment below 15 M€); qualified jobs in new units 5; PME capitalisation 5; entrepreneurship 5,
or 10 for female or young initiative. -/
def majoracoes31 (p : Projeto31) : Rate :=
  (if p.baixaDensidadeOuCalamidade then 10000 else 0)
  + (if p.prioridadeSetorial && p.dimensao.pme && decide (p.investimentoElegivel < quinzeMilhoes) then 10000 else 0)
  + (if p.empregoQualificadoNovaUnidade then 5000 else 0)
  + (if p.capitalizacao && p.dimensao.pme then 5000 else 0)
  + (if p.empreendedorismo then (if p.iniciativaFemininaOuJovem then 10000 else 5000) else 0)

/-- Source: Portaria 57-A/2015 [anexo] art. 31 n.º 1, n.º 3 (vigor 2022-04-09). Rate for the expenses of art. 32 n.º 1 a), b),
c) and n.ºs 4 to 6: base plus majorations, at most 75 %. -/
def taxa31 (p : Projeto31) : Rate := min 75000 (taxaBase31 p + majoracoes31 p)

/-- Source: Portaria 57-A/2015 [anexo] art. 31 n.º 2 (vigor 2022-04-09). PME with investment below 15 M€: the n.º 1 amount is
split into equal non-reimbursable and reimbursable halves; otherwise all non-reimbursable. Returns
(non-reimbursable, reimbursable) in 10^-5 cent. -/
def componentes31 (p : Projeto31) (despesas : Cents) : Int × Int :=
  let total := scaled despesas (taxa31 p)
  if p.dimensao.pme && decide (p.investimentoElegivel < quinzeMilhoes) then (total - total / 2, total / 2)
  else (total, 0)

/-- Source: Portaria 57-A/2015 [anexo] art. 31 n.º 3 (vigor 2022-04-09). The ESB ceiling of the regional aid map (input): any
excess `esb - esbMax` is cut from the non-reimbursable component. -/
def ajusteESB (naoReembolsavel esb esbMax : Int) : Int :=
  naoReembolsavel - min naoReembolsavel (max 0 (esb - esbMax))

/-- Source: Portaria 57-A/2015 [anexo] art. 31 n.º 4 (vigor 2022-04-09). De minimis aid: projects in the parts of the Algarve
and the Lisbon metropolitan area outside the 2022-2027 regional aid map, and, for Não PME, the incentives on art. 32
n.º 1 c) expenses. -/
def deMinimis31 (foraMapaLisboaAlgarve : Bool) (d : Dimensao) (despesaAlineaC : Bool) : Bool :=
  foraMapaLisboaAlgarve || (d = .naoPME && despesaAlineaC)

/-- Source: Portaria 57-A/2015 [anexo] art. 31 n.º 5 (vigor 2022-04-09), art. 50 n.º 1 c) (vigor 2016-08-03). Training rate:
50 % base, +10 p.p. for disabled or disadvantaged workers, +10 p.p. medium / +20 p.p. micro and small firms; at most 70 %. -/
def taxaFormacao (d : Dimensao) (desfavorecidos : Bool) : Rate :=
  min 70000 (50000 + (if desfavorecidos then 10000 else 0)
    + (match d with | .media => 10000 | .micro | .pequena => 20000 | .naoPME => 0))

/-- The 75 % ceiling binds: a micro firm with every majoration would reach 85 %. -/
theorem taxa31_teto_vincula :
    let p : Projeto31 := ⟨.micro, 100000000, true, true, true, true, true, true⟩
    taxaBase31 p + majoracoes31 p = 85000 ∧ taxa31 p = 75000 := by
  decide

/-- The 75 % cap leaves the beneficiary at least 25 % of the eligible costs (art. 26 n.º 1 c)). -/
theorem contribuicao_propria_25 (p : Projeto31) (d : Cents) (h : 0 ≤ d) :
    d * 100000 - scaled d (taxa31 p) ≥ d * 25000 := by
  have ht : taxa31 p ≤ 75000 := Int.min_le_left _ _
  unfold scaled
  have : d * taxa31 p ≤ d * 75000 := Int.mul_le_mul_of_nonneg_left ht h
  unfold Cents Rate at *
  omega

/-- Cliff: one more cent of eligible investment at 15 M€ drops a micro firm's base from 45 to 15 p.p.; the incentive
falls by more than 4.4 M€. -/
theorem cliff_15_milhoes :
    let p (i : Cents) : Projeto31 := ⟨.micro, i, false, false, false, false, false, false⟩
    scaled (quinzeMilhoes - 1) (taxa31 (p (quinzeMilhoes - 1)))
      - scaled quinzeMilhoes (taxa31 (p quinzeMilhoes)) > 440000000 * 100000 := by
  decide

/-- The two halves of n.º 2 add up to the n.º 1 amount. -/
theorem componentes_somam (p : Projeto31) (d : Cents) :
    (componentes31 p d).1 + (componentes31 p d).2 = scaled d (taxa31 p) := by
  unfold componentes31
  split <;> dsimp only <;> omega

/-- The training cap of 70 % binds only for micro/small firms training disadvantaged workers. -/
theorem formacao_teto_so_micro_pequena (d : Dimensao) (b : Bool) :
    (50000 + (if b then 10000 else 0)
      + (match d with | .media => 10000 | .micro | .pequena => 20000 | .naoPME => 0) > (70000 : Int))
    ↔ (b = true ∧ (d = .micro ∨ d = .pequena)) := by
  cases d <;> cases b <;> decide

/-! ## Art. 32: eligible expenses -/

/-- Items of n.º 1 (a: tangible, b: intangible, c: other investment, d: training, e: cadastre services) and the
alternatives of n.ºs 4 to 6. -/
inductive Item32 | a | b | c | d | e | construcao4 | materialCirculante5 | custosSalariais6
  deriving DecidableEq, Repr

/-- Rate of art. 31 applicable to an item, if any: n.º 1 for a), b), c) and n.ºs 4 to 6; n.º 5 for training d). -/
def taxaAplicavel (p : Projeto31) (desfavorecidos : Bool) : Item32 → Option Rate
  | .a | .b | .c | .construcao4 | .materialCirculante5 | .custosSalariais6 => some (taxa31 p)
  | .d => some (taxaFormacao p.dimensao desfavorecidos)
  | .e => none

/-- Finding (depends on the reading): an art. 32 n.º 1 e) cadastre expense is eligible but has no
rate in art. 31. If it follows the rate of the other investment expenses of n.º 1, the defect
disappears. -/
theorem cadastro_sem_taxa (p : Projeto31) (b : Bool) :
    taxaAplicavel p b .e = none ∧ ∀ i, i ≠ Item32.e → (taxaAplicavel p b i).isSome = true := by
  refine ⟨rfl, ?_⟩
  intro i hi; cases i <;> simp_all [taxaAplicavel]

/-- Source: Portaria 57-A/2015 [anexo] art. 32 n.º 1 c) (vigor 2018-12-11). Other investment expenses are eligible up to 20 % (35 %
for entrepreneurship projects) of the project's total eligible expenses. -/
def outrasDespesasOk (outras totalElegivel : Cents) (empreendedorismo : Bool) : Bool :=
  leqPct outras totalElegivel (if empreendedorismo then 35000 else 20000)

/-- Source: Portaria 57-A/2015 [anexo] art. 32 n.º 1 c) i) (vigor 2018-12-11). TOC/ROC validation costs: eligible up to
5 000 euros. -/
def elegivelTocRoc (pedido : Cents) : Cents := min pedido 500000

/-- Source: Portaria 57-A/2015 [anexo] art. 32 n.º 2 (vigor 2018-12-11). Cumulative conditions on n.º 1 expenses: exclusive use
in the establishment; market conditions with a capable supplier (and, for b) and c), an unrelated third party); not from
a privileged tax regime; for a) and b), depreciable, on the balance sheet and kept for 5 years (Não PME) / 3 years (PME)
after completion. -/
def condicoes32n2 (item : Item32) (d : Dimensao) (exclusivo mercadoCapaz naoRelacionado paraisoFiscal
    amortizavelNoAtivo : Bool) (mesesMantido : Nat) : Bool :=
  exclusivo && mercadoCapaz
  && (!(item == .b || item == .c) || naoRelacionado)
  && !paraisoFiscal
  && (!(item == .a || item == .b) || (amortizavelNoAtivo && decide (mesesMantido ≥ (if d.pme then 36 else 60))))

/-- Source: Portaria 57-A/2015 [anexo] art. 32 n.º 3 (vigor 2018-12-11). Innovation Não PME: intangible assets eligible only up to
50 % of the total eligible investment costs. -/
def incorporeosOk (naoPMEInovacao : Bool) (incorporeos totalElegivel : Cents) : Bool :=
  !naoPMEInovacao || leqPct incorporeos totalElegivel 50000

/-- Source: Portaria 57-A/2015 [anexo] art. 32 n.º 4, n.º 5, n.º 6 (vigor 2018-12-11). Construction (tourism and industry,
justified, unrelated third parties), rolling stock (tourism, justified) and, instead of a) and b), estimated two-year wage
costs of net highly-qualified job creation when the aviso provides for it or in the regime contratual. -/
def itemAlternativoOk : Item32 → (setorTurismoOuIndustria turismo justificado naoRelacionado previstoAvisoOuRC : Bool) → Bool
  | .construcao4, ti, _, j, nr, _ => ti && j && nr
  | .materialCirculante5, _, t, j, _, _ => t && j
  | .custosSalariais6, _, _, _, _, av => av
  | _, _, _, _, _, _ => true

/-- Source: Portaria 57-A/2015 [anexo] art. 32 n.º 7, n.º 8 (vigor 2018-12-11). Vale empreendedorismo: entrepreneurship
consultancy (business plans, start-up services), exclusively attributable to the establishment, bought at market
conditions from unrelated third parties that are accredited entities. -/
def despesaValeOk (consultoriaEmpreendedorismo exclusivo mercadoNaoRelacionado acreditada : Bool) : Bool :=
  consultoriaEmpreendedorismo && exclusivo && mercadoNaoRelacionado && acreditada

/-- Source: Portaria 57-A/2015 [anexo] art. 32 n.º 9 (vigor 2018-12-11). Real costs proven by paid invoices or equivalent; only
training expenses (n.º 1 d)) may use simplified costs. -/
def justificacao32 (item : Item32) (faturaPaga custosSimplificados : Bool) : Bool :=
  faturaPaga || (custosSimplificados && item == .d)

/-! ## Art. 35: obligations -/

/-- Source: Portaria 57-A/2015 [anexo] art. 35 n.º 1 a) ii) (vigor 2018-12-11). Public dissemination actions must be notified at
least 10 working days in advance. -/
def antecedenciaOk (diasUteis : Nat) : Bool := decide (diasUteis ≥ 10)

/-- Source: Portaria 57-A/2015 [anexo] art. 35 n.º 2 (vigor 2018-12-11). The supported investment and its location must be kept for
5 years (innovation Não PME) or 3 years (innovation PME and entrepreneurship) after completion: months. -/
def mesesManutencao35 (d : Dimensao) : Nat := if d.pme then 36 else 60

/-- Source: Portaria 57-A/2015 [anexo] art. 35 n.º 3 (vigor 2018-12-11). Innovation Não PME: no relocation outside the EU for ten
years after the final payment. `true` when a relocation on `data` breaches the obligation. -/
def deslocalizacaoViola (naoPME : Bool) (pagamentoFinal data : Date) : Bool :=
  naoPME && leD data (addMonths pagamentoFinal 120)

/-- Source: Portaria 57-A/2015 [anexo] art. 35 n.º 4 (vigor 2018-12-11). Jobs created under art. 32 n.º 6 are kept 5 years (3 for
PME) from hiring, and the total headcount may not fall during the incentive contract. -/
def postosOk (d : Dimensao) (contratacao hoje : Date) (postoOcupado : Bool) (vigenciaContrato : Bool)
    (efetivoInicial efetivoAtual : Nat) : Bool :=
  (!leD hoje (addMonths contratacao (if d.pme then 36 else 60)) || postoOcupado)
  && (!vigenciaContrato || decide (efetivoAtual ≥ efetivoInicial))

/-- Art. 32 n.º 2 d) and art. 35 n.º 2 impose the same retention period. -/
theorem retencao_coincide (d : Dimensao) : mesesManutencao35 d = (if d.pme then 36 else 60) := rfl

/-! ## Art. 36: decision deadlines -/

/-- Source: Portaria 57-A/2015 [anexo] art. 10 n.º 2 (vigor 2018-12-11). Clarifications requested from the applicant are due
within 10 working days (otherwise the application is withdrawn): the suspension period referred to in art. 36. -/
def prazoEsclarecimentos : Nat := 10

def diasEfetivos (decorridos pedidos : Nat) : Nat := decorridos - pedidos * prazoEsclarecimentos

/-- Source: Portaria 57-A/2015 [anexo] art. 36 n.º 1 (vigor 1900-01-01). Decision within 20 working days of the closing date
(vale) or 60 working days of the pre-commitment approval (regime contratual), each clarification request suspending the
deadline for the period of art. 10 n.º 2. -/
def decisaoEmPrazo36 (vale : Bool) (decorridos pedidos : Nat) : Bool :=
  decide (diasEfetivos decorridos pedidos ≤ (if vale then 20 else 60))

/-- Source: Portaria 57-A/2015 [anexo] art. 36 n.º 2, n.º 3 (vigor 1900-01-01). The pre-commitment request is decided within 60
working days of the application (no suspension provided). -/
def preVinculacaoEmPrazo (decorridos : Nat) : Bool := decide (decorridos ≤ 60)

/-! ## Arts. 37, 38: extension and reduction -/

inductive Prorrogacao | semReducao | comReducao | inadmissivel
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Justified extensions: up to the limit of art. 26 n.º 1 g)
(24 months) or n.º 6 c) (12 months, vales) without reduction; beyond it up to 12 months (6 for vales) with reduction. -/
def prorrogacao37 (vale : Bool) (duracaoTotal : Nat) (justificado : Bool) : Prorrogacao :=
  let limite := if vale then 12 else 24
  if !justificado then .inadmissivel
  else if duracaoTotal ≤ limite then .semReducao
  else if duracaoTotal ≤ limite + (if vale then 6 else 12) then .comReducao
  else .inadmissivel

/-- Source: Portaria 57-A/2015 [anexo] art. 37 n.º 2 (vigor 1900-01-01). The authority may waive the reduction for force majeure
causing an irrecoverable delay, proven within 30 days. -/
def dispensaReducao (forcaMaior : Bool) (diasAteComprovar : Nat) (decisaoAutoridade : Bool) : Bool :=
  forcaMaior && decide (diasAteComprovar ≤ 30) && decisaoAutoridade

/-- Source: Portaria 57-A/2015 [anexo] art. 38 a), b) (vigor 1900-01-01). Reduction of the expenses realised in month `k` (from 1)
of the extension: 5/10/15/20 % per quarter (innovation, entrepreneurship), 5/10 % (vale). -/
def reducao38 (vale : Bool) (k : Nat) : Option Rate :=
  match (k + 2) / 3 with
  | 1 => some 5000
  | 2 => some 10000
  | 3 => if vale then none else some 15000
  | 4 => if vale then none else some 20000
  | _ => none

/-- The reduction table covers exactly the months that art. 37 n.º 1 b) admits. -/
theorem reducao_cobre_prorrogacao (vale : Bool) :
    ∀ k, k < 20 → 1 ≤ k →
      ((reducao38 vale k).isSome = true ↔
        prorrogacao37 vale ((if vale then 12 else 24) + k) true = .comReducao) := by
  cases vale <;> decide

/-! ## Art. 48: Section II beneficiaries -/

inductive Area48 | qualificacao | internacionalizacao | valeInternacionalizacao | valeInovacao
  deriving DecidableEq, Repr

structure Beneficiario48 where
  area : Area48
  promotorConjunto : Bool
  pme : Bool
  equilibrada : Bool
  concluiuAnteriores : Bool
  situacaoLiquida : Cents
  temProjetoMesmaTipologia : Bool
  temProjetoQualificacaoPME : Bool
  iniciouInternacionalizacao : Bool
  ultimaExportacao : Option Date
  candidatura : Date

/-- Source: Portaria 57-A/2015 [anexo] art. 48 n.º 1, n.º 2, n.º 3, n.º 5 (vigor 1900-01-01). PME status (except promoters of
joint projects); for qualification/internationalisation a balanced financial situation and completed earlier projects
of the same typology (not for joint projects); for the vales positive net worth, no approved project of the same
typology, no qualification-PME project (vale inovação), and for the vale internacionalização not having started
internationalisation or no exports in the 12 months before the application. -/
def beneficiario48 (b : Beneficiario48) : Bool :=
  (b.pme || b.promotorConjunto)
  && (match b.area with
      | .qualificacao | .internacionalizacao => b.equilibrada && (b.concluiuAnteriores || b.promotorConjunto)
      | .valeInovacao => decide (b.situacaoLiquida > 0) && !b.temProjetoMesmaTipologia && !b.temProjetoQualificacaoPME
      | .valeInternacionalizacao =>
          decide (b.situacaoLiquida > 0) && !b.temProjetoMesmaTipologia
          && (!b.iniciouInternacionalizacao
              || match b.ultimaExportacao with
                 | none => true
                 | some e => ltD (addMonths e 12) b.candidatura))

/-- Source: Portaria 57-A/2015 [anexo] art. 48 n.º 4 (vigor 1900-01-01). In joint projects the promoter undertakes to check that
each beneficiary company meets the criteria, except n.º 2 b) and n.º 3. -/
def promotorVerifica (b : Beneficiario48) : Bool := b.pme && b.equilibrada

/-! ## Art. 49, 50: Section II limits and rates -/

inductive Modalidade49 | individual | conjunto | vale
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 49 n.º 1 to n.º 4 (vigor 2021-03-31). Grant ceilings: 500 000 € for individual
projects; an average of 180 000 € per beneficiary company in joint projects (not applicable when FSE-financed); 15 000 €
per vale project. `incentivo` in cents. -/
def limite49Ok (m : Modalidade49) (incentivo : Cents) (nEmpresas : Nat) (fse : Bool) : Bool :=
  match m with
  | .individual => decide (incentivo ≤ 50000000)
  | .conjunto => fse || decide (incentivo ≤ 18000000 * (nEmpresas : Int))
  | .vale => decide (incentivo ≤ 1500000)

inductive Despesa50 | geral | conjuntoPME | promotorConjunto | formacao | rhAltamenteQualificados
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 50 n.º 1 a) to d), n.º 2 (vigor 2016-08-03). Maximum rate by expense: 45 % in general;
50 % for PME in joint projects; 85 % for the promoter's expenses in joint projects; training per n.º 1 c); 50 % base for
highly qualified hires; 75 % for the vales. -/
def taxa50 (vale : Bool) (e : Despesa50) (d : Dimensao) (desfavorecidos : Bool) : Rate :=
  if vale then 75000 else
  match e with
  | .geral => 45000
  | .conjuntoPME => 50000
  | .promotorConjunto => 85000
  | .formacao => taxaFormacao d desfavorecidos
  | .rhAltamenteQualificados => 50000

/-- Source: Portaria 57-A/2015 [anexo] art. 50 n.º 1 e), f) (vigor 2016-08-03). Training-action projects: FSE contribution
capped at 83 % (medium) / 86 % (micro, small) of eligible expenses excluding the pay of trainees in working hours, or 90 %
under de minimis in exceptional aviso cases. -/
def limiteFSEFormacaoAcao (d : Dimensao) (deMinimis : Bool) : Rate :=
  if deMinimis then 90000 else if d = .media then 83000 else 86000

/-- Source: Portaria 57-A/2015 [anexo] art. 49 n.º 3 (vigor 2021-03-31), art. 50 n.º 2 (vigor 2016-08-03). Vales internationalisation
and innovation: grant of at most 75 % of eligible expenses and 15 000 € (10^-5 cent). -/
def incentivoVale49 (despesas : Cents) : Int := min (scaled despesas 75000) (1500000 * 100000)

/-! ## Art. 89, 90: Part III eligible and non-eligible expenses -/

inductive Item89 | a | b | c | d | e | f | g | h | i | j | k | formacao
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 89 n.º 1, n.º 2, n.º 3 (vigor 2018-12-11). Items a) to k) directly related to an
operation of art. 83 n.º 1 or 2 (a: necessity shown unequivocally; f: justified as necessary); j) and k) only in
operations of art. 83 n.º 1 c); training only in operations of art. 83 n.º 3. -/
def elegivel89 (item : Item89) (diretamenteRelacionada tipologia83n1ou2 tipologia83n1c tipologia83n3
    necessidadeDemonstrada : Bool) : Bool :=
  match item with
  | .formacao => tipologia83n3
  | .j | .k => diretamenteRelacionada && tipologia83n1ou2 && tipologia83n1c
  | .a | .f => diretamenteRelacionada && tipologia83n1ou2 && necessidadeDemonstrada
  | _ => diretamenteRelacionada && tipologia83n1ou2

/-- Source: Portaria 57-A/2015 [anexo] art. 89 n.º 7 (vigor 2018-12-11). Expenses outside the PO area: national beneficiaries
(only they lead co-promotions), typology of art. 83 other than n.º 1 c), effective benefits in Norte, Centro and Alentejo;
only 67 % of the eligible expenses count (10^-5 cent; 0 when the conditions fail). -/
def financiavelForaArea (despesas : Cents) (ambitoNacional liderNacional tipologiaNao83n1c beneficiosRegioes : Bool) : Int :=
  if ambitoNacional && liderNacional && tipologiaNao83n1c && beneficiosRegioes then scaled despesas 67000 else 0

inductive Item90 | terrenos | imoveis | construcao | trespasses | usados | manutencao | jaCofinanciado
  | coimas | encargosFinanceiros | honorariosJuridicos | ivaRecuperavel | comissaoPercentual | numerario
  deriving DecidableEq, Repr

/-- Source: Portaria 57-A/2015 [anexo] art. 90 (vigor 1900-01-01). Expenses that are never eligible; a cash payment is eligible
only when cash is the most frequent means for that kind of expense and the unit amount is below 250 euros. -/
def naoElegivel90 (item : Item90) (numerarioMaisFrequente : Bool) (valorUnitario : Cents) : Bool :=
  match item with
  | .numerario => !(numerarioMaisFrequente && decide (valorUnitario < 25000))
  | _ => true

/-- A 250 € cash payment is never eligible. -/
theorem numerario_250 (b : Bool) : naoElegivel90 .numerario b 25000 = true := by
  cases b <;> decide

end Law.Acts.Portaria_57_A_2015.P028
