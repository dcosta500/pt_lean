import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 45-A/2024 (Orçamento do Estado para 2025), batch 041: arts. 185 to 279

## Articles formalized
art. 185 (accessible student housing: action plan within two years, adapted units at least equal to demand),
192 (indirect social support: 40 € a month per occupied bed of a grant holder plus 1 € per meal, increase only with
shared services; charges up to the Lei 71/2017 limits), 193 (travel support 40 € a month, at most 400 € a year;
2025 access for students on compulsory curricular internships), 195 (2025-2026 minimum tuition fee 495 €),
202 (Carta Desportiva Nacional by the end of 2025; the national plan only after it), 203 (working group in 2025,
report by end of September 2025), 204 (Casa do Passal: 1 590 319 € reimbursement to Carregal do Sal),
208 (health contracts-programme: triennium, SPMS advance capped at 25 % / 25 %, TdC prior review otherwise),
211 (paediatric care: 250 € / 80 € a day per child), 216 and 226 (studies in 2025, 18 months),
217 (hybrid insulin pumps: 100 % up to the INFARMED maximum price, eligible cases, community pharmacy),
218 (generics: unit market share of at least 55 %), 220 (eye screening, priority to users over 60 or at risk),
229 (Beja hospital: 2025 tenders, 11 800 000 €), 234 (technical commission by 2025-03-31, work done by 2025-07-31),
240 (acquisition of local holdings: conditions, six-month dissolution, debt-limit consequences),
258 (AML transport authority: 43 131 581 €, per-municipality table, sequential deduction FEF → IRS → IVA → derrama →
IMI → IMT, monthly twelfths by day 15), 260 (asbestos: 100 / 80 / 70 % non-repayable, 30-day decision, rest repayable,
2025 extension to fire stations), 261 (Fundo Ambiental transfer capped at 32 000 000 €), 265 (obsolescence programme:
created in Q1 2025, results by Q1 2026), 270 (marine protected areas: at least 30 % by 2030), 274 (Figueira da Foz
bypass project: 100 000 €), 279 (Choupal / Vale de Canas: 200 000 € to ICNF).

Triaged: none.

## Modelling choices and readings
* Money is `Cents`, rates are milli-percent (`Law.Rate`); percentages kept exact (`Law.scaled`, 10⁻⁵ cent).
* Judgment facts ("número suficiente", "critérios clínicos", technical studies proving the benefit, "se for essa a
  indicação") are `Bool` inputs. Values from other acts (Lei 71/2017 charge limits, INFARMED maximum price, the Lei
  73/2013 art. 52 debt limit) are parameters.
* Art. 185 n.º 2 and art. 216 n.º 1 / art. 226 n.º 2: the start of the "dois anos" / "18 meses" is not stated: parameter.
  Calendar months / years are added to the start date without day clamping (`addMonths`); a start on day 29–31 may give
  a non-existent end date, which only shifts the deadline into the next month's first days.
* Art. 192 n.º 1: "garantindo ... 40 € por cada cama ... e de 1 € por refeição" read as a guaranteed amount; "podendo
  ser majorado" only with shared services, so without sharing the amount is exactly the base.
* Art. 193 n.º 1: 40 € for each month with the housing supplement, capped at 400 € a year (`apoioDeslocacao`).
* Art. 208 n.º 1 says "envolvendo encargos para um triénio", n.º 2 and n.º 6 "até um triénio". Read literally n.º 1
  fixes the triennium; read as the 2022 text (Lei 12/2022 art. 205 n.º 1: "podendo envolver encargos até um triénio")
  it is a ceiling. The two readings differ exactly for durations below three years (`art208_leituras_diferem`). Kept as a
  note: n.º 4 and n.º 6 use a ceiling and nothing turns on it.
* Art. 258 n.º 3–4: one ordered list of six sources; a)–c) by DGAL in twelfths of the annual allocation, d)–f) by AT
  "até esgotar o valor mensal necessário". Modelled by a sequential deduction of the monthly need over the six monthly
  amounts (`deducaoSequencial`), which takes exactly min(need, available) (`deducaoSequencial_total`).
* Art. 258 n.º 7: a 15th that is a Sunday or a holiday passes to the next working day
  (Código Civil, art. 279 e), `passaFim`).
  The other fixed dates of the module are still nominal.
* Art. 260 n.º 3: the 30 days belong to an administrative procedure: working days (Código
  do Procedimento Administrativo, art. 87, `cpaEnd`). The other reading: consecutive days.

## Findings
None.

## Notes (not findings)
* Art. 258 n.º 5: the 18 municipal shares add up exactly to the n.º 2 total (`aml_tabela_soma`). Compared with Lei
  12/2022 art. 222 (31 225 005 €, five sources ending with IMI), the 2025 total is 11 906 576 € higher
  (`aml_aumento_2022_2025`) and IMT is added as a sixth source.
* Art. 260 n.º 2 adds sealing or confinement works ("trabalhos de selagem ou confinamento") to the 2022 text (Lei 12/2022
  art. 230 n.º 2); the 2025 eligibility strictly contains the 2022 one (`amianto_2025_contem_2022`,
  `amianto_2025_mais_amplo`). Percentages and the 30-day deadline are unchanged.
* Art. 261 n.º 2: same 32 000 000 € ceiling as Lei 12/2022 art. 231 n.º 2 (`fundoAmbiental_teto_igual_2022`); the 2025
  text drops "durante o ano de 2022"-style year words. Art. 240 likewise drops the "durante o ano de 2022" of Lei 12/2022
  art. 220 n.º 1.
* Art. 193 n.º 1: the 400 € annual cap is reached at exactly 10 months; months 11 and 12 add nothing
  (`apoioDeslocacao_teto_10_meses`).
* Art. 234: the commission has at most 122 days between its constitution deadline and its conclusion deadline
  (`comissao_dias`).
* Art. 202, 203, 204, 229, 265, 274, 279 are one-year mandates and amounts; only the date / bound is encoded.

## Left out
Art. 185 n.º 1 content of the plan; art. 192 n.º 3 and 208 n.º 3 (contract and publication formalities); art. 193 n.º 3
(revision "de forma a cobrir a subida dos preços": judgment); art. 202 n.º 1 a)–f) objectives; art. 203 n.º 2
composition; art. 217 n.º 3, 5; art. 240 n.º 3 study contents (folded into one input), n.º 7 communication; art. 258
n.º 1, 6; art. 260 n.º 1, 7–9 procedure; art. 270 n.º 1, 2, 3 b) (mandates without a measure).
-/

namespace Law.Acts.Lei_45_A_2024.P041

open Law
open Law.Prazos (calendario cpaEnd passaFim)

/-- Add `k` calendar months to a date (no day clamping). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := (t.m - 1) + k
  ⟨t.y + total / 12, total % 12 + 1, t.d⟩

/-! ## Art. 185 -/

/-- Source: Lei 45-A/2024 [decreto] art. 185 n.º 2 (vigor 1900-01-01). Deadline for the institution's action plan:
at most two years from its start (start not stated: parameter). -/
def acessibilidadePrazoPlano (inicio : Date) : Date := addMonths inicio 24

/-- Source: Lei 45-A/2024 [decreto] art. 185 n.º 2 (vigor 1900-01-01). The action plan complies iff drawn up by the
deadline and it ensures adapted units in a number that meets demand. -/
def acessibilidadePlanoConforme (inicio elaboracao : Date) (unidadesAdaptadas procura : Nat) : Bool :=
  decide (elaboracao ≤ acessibilidadePrazoPlano inicio) && decide (procura ≤ unidadesAdaptadas)

/-! ## Art. 192 -/

/-- Source: Lei 45-A/2024 [decreto] art. 192 n.º 1 (vigor 1900-01-01). Guaranteed monthly funding: 40 € per bed occupied
by a grant-holding student in residence plus 1 € per meal. -/
def acaoSocialBase (camasOcupadasBolseiros refeicoes : Nat) : Cents :=
  4000 * camasOcupadasBolseiros + 100 * refeicoes

/-- Source: Lei 45-A/2024 [decreto] art. 192 n.º 1 (vigor 1900-01-01). The funding is the base, and may exceed it only
where services are shared between higher-education institutions. -/
def acaoSocialConforme (camas refeicoes : Nat) (partilhaServicos : Bool) (financiamento : Cents) : Bool :=
  if partilhaServicos then decide (acaoSocialBase camas refeicoes ≤ financiamento)
  else decide (financiamento = acaoSocialBase camas refeicoes)

/-- Source: Lei 45-A/2024 [decreto] art. 192 n.º 2 (vigor 1900-01-01). Meals and housing may still be charged, up to
the Lei 71/2017 limits (parameter), regardless of the funding. -/
def acaoSocialCobrancaConforme (cobranca limiteLei71_2017 : Cents) : Bool :=
  decide (0 ≤ cobranca ∧ cobranca ≤ limiteLei71_2017)

/-! ## Art. 193 -/

/-- Source: Lei 45-A/2024 [decreto] art. 193 n.º 1 (vigor 1900-01-01). Displaced grant holders receiving the RABEES
housing supplement get 40 € for each month with that supplement, at most 400 € a year. -/
def apoioDeslocacao (deslocadoBolseiro comComplementoAlojamento : Bool) (mesesComComplemento : Nat) : Cents :=
  if deslocadoBolseiro && comComplementoAlojamento then min (4000 * (mesesComComplemento : Int)) 40000 else 0

/-- The annual cap is reached at exactly 10 months: before that each month adds 40 €, after it nothing. -/
theorem apoioDeslocacao_teto_10_meses (m : Nat) :
    (m ≤ 10 → apoioDeslocacao true true m = 4000 * m) ∧ (10 ≤ m → apoioDeslocacao true true m = 40000) := by
  simp only [apoioDeslocacao, Bool.and_self, if_true, Int.min_def]
  constructor <;> intro h <;> split <;> unfold Cents at * <;> omega

/-- Source: Lei 45-A/2024 [decreto] art. 193 n.º 2 (vigor 1900-01-01). In 2025, displaced students (RABEES art. 18) on
compulsory curricular internships required to complete the cycle have access to the housing and travel supplements. -/
def estagioAcessoComplementos (ano : Nat) (estagioCurricularObrigatorio deslocado : Bool) : Bool :=
  ano == 2025 && estagioCurricularObrigatorio && deslocado

/-! ## Art. 195 -/

/-- Source: Lei 45-A/2024 [decreto] art. 195 (vigor 1900-01-01). Minimum tuition fee for degree-granting cycles in the
2025-2026 school year: 495 €. -/
def propinaMinima : Cents := 49500

/-- Source: Lei 45-A/2024 [decreto] art. 195 (vigor 1900-01-01). In 2025-2026, a degree-cycle fee complies iff it is at
least the minimum; other years / cycles are not governed here (`none`). -/
def propinaConforme (anoLetivoInicio : Nat) (cicloGrau : Bool) (propina : Cents) : Option Bool :=
  if anoLetivoInicio = 2025 && cicloGrau then some (decide (propinaMinima ≤ propina)) else none

/-! ## Art. 202 -/

/-- Source: Lei 45-A/2024 [decreto] art. 202 n.º 1 (vigor 1900-01-01). The Carta Desportiva Nacional is created by the
end of 2025. -/
def cartaDesportivaNoPrazo (criacao : Date) : Bool := decide (criacao ≤ ⟨2025, 12, 31⟩)

/-- Source: Lei 45-A/2024 [decreto] art. 202 n.º 2 (vigor 1900-01-01). The national sports development plan is created
only after the Carta is in place, and carries a budget and short, medium and long-term objectives. -/
def planoDesportivoConforme (cartaConcretizada comDotacao comObjetivosPrazos : Bool) : Bool :=
  cartaConcretizada && comDotacao && comObjetivosPrazos

/-! ## Art. 203 -/

/-- Source: Lei 45-A/2024 [decreto] art. 203 n.º 1, n.º 3 (vigor 1900-01-01). The working group is set up in 2025 and
reports to the Ministry of Culture by the end of September 2025. -/
def grupoArquivoConforme (constituicao relatorio : Date) : Bool :=
  constituicao.y == 2025 && decide (relatorio ≤ ⟨2025, 9, 30⟩)

/-! ## Art. 204 -/

/-- Source: Lei 45-A/2024 [decreto] art. 204 n.º 2 (vigor 1900-01-01). Reimbursement transferred to the Município de
Carregal do Sal for the Casa do Passal project: 1 590 319 €. -/
def casaPassalReembolso : Cents := 159031900

/-- Source: Lei 45-A/2024 [decreto] art. 204 n.º 1, n.º 4 (vigor 1900-01-01). The needs assessment and the technical
support for national-museum status take place during 2025. -/
def casaPassalAtoNoAno (d : Date) : Bool := d.y == 2025

/-! ## Art. 208 -/

/-- Source: Lei 45-A/2024 [decreto] art. 208 n.º 1 (vigor 1900-01-01). Literal reading: SNS contracts-programme involve
charges "para um triénio" (exactly three years). -/
def contratoSNSDuracaoLiteral (anos : Nat) : Bool := anos == 3

/-- Source: Lei 45-A/2024 [decreto] art. 208 n.º 2, n.º 4, n.º 6 (vigor 1900-01-01). Regional SRS, SPMS and RNCCI / RNCP
contracts: charges up to one triennium. -/
def contratoDuracaoAteTrienio (anos : Nat) : Bool := decide (anos ≤ 3)

/-- The two readings of the triennium differ exactly on durations below three years. -/
theorem art208_leituras_diferem (a : Nat) :
    contratoSNSDuracaoLiteral a ≠ contratoDuracaoAteTrienio a ↔ a < 3 := by
  simp only [contratoSNSDuracaoLiteral, contratoDuracaoAteTrienio]
  by_cases h : a = 3
  · subst h; decide
  · by_cases h2 : a < 3
    · have : (a == 3) = false := by simp [h]
      simp [this, h2]; omega
    · have : (a == 3) = false := by simp [h]
      simp [this]; omega

/-- Source: Lei 45-A/2024 [decreto] art. 208 n.º 5 (vigor 1900-01-01). SPMS advance before approval: at most 25 % of the
last approved year and at most 25 % of the budgeted amount (10⁻⁵ cent). -/
def spmsAdiantamentoMaximo (ultimoAno orcamentado : Cents) : Int :=
  min (scaled ultimoAno 25000) (scaled orcamentado 25000)

/-- Source: Lei 45-A/2024 [decreto] art. 208 n.º 5 (vigor 1900-01-01). The advance is spread over the first three months
of the year in monthly twelfths. -/
def spmsAdiantamentoMesValido (mes : Nat) : Bool := decide (1 ≤ mes ∧ mes ≤ 3)

/-- Three monthly twelfths of a value are exactly 25 % of it, so the cap and the schedule fit. -/
theorem tres_duodecimos_eq_25pct (v : Cents) : 12 * scaled v 25000 = 3 * (v * 100000) := by
  unfold scaled; omega

/-- Source: Lei 45-A/2024 [decreto] art. 208 n.º 7 (vigor 1900-01-01). Outside n.º 1 to 6, contracts of
SNS health units are subject to prior review by the Tribunal de Contas. -/
def contratoSaudeFiscalizacaoPrevia (abrangidoN1aN6 unidadeSNS : Bool) : Bool := !abrangidoN1aN6 && unidadeSNS

/-! ## Art. 211 -/

/-- Source: Lei 45-A/2024 [decreto] art. 211 (vigor 1900-01-01). 2025 daily value per child in paediatric RNCCI care:
250 € in-patient, 80 € out-patient. -/
def paliativosDiaria (internamento : Bool) : Cents := if internamento then 25000 else 8000

/-- Source: Lei 45-A/2024 [decreto] art. 211 (vigor 1900-01-01). Amount for a number of child-days. -/
def paliativosMontante (internamento : Bool) (diasCrianca : Nat) : Cents :=
  paliativosDiaria internamento * diasCrianca

/-! ## Art. 216 and 226 -/

/-- Source: Lei 45-A/2024 [decreto] art. 216 n.º 1 (vigor 1900-01-01). The menopause / andropause study is carried out
within 18 months (start not stated: parameter). -/
def estudoMenopausaPrazo (inicio : Date) : Date := addMonths inicio 18

/-- Source: Lei 45-A/2024 [decreto] art. 226 n.º 2 (vigor 1900-01-01). The study on health professionals' mental health
lasts 18 months. -/
def estudoSaudeMentalFim (inicio : Date) : Date := addMonths inicio 18

/-- Source: Lei 45-A/2024 [decreto] art. 216 n.º 1, art. 226 n.º 1 (vigor 1900-01-01). Both studies are launched in
2025 and finish within their period. -/
def estudoConforme (inicio conclusao : Date) : Bool :=
  inicio.y == 2025 && decide (conclusao ≤ addMonths inicio 18)

/-! ## Art. 217 -/

/-- Source: Lei 45-A/2024 [decreto] art. 217 n.º 1, n.º 2 (vigor 1900-01-01). Eligible: prescription by a specialist of
a diabetes treatment centre, and replacement of a non-hybrid pump, or a child/young person with type 1 diabetes, or an
adult meeting the clinical criteria. -/
def perfusaoElegivel (prescricaoEspecialistaCentro substituicaoNaoHibrido criancaJovemTipo1
    adultoCriteriosClinicos : Bool) : Bool :=
  prescricaoEspecialistaCentro && (substituicaoNaoHibrido || criancaJovemTipo1 || adultoCriteriosClinicos)

/-- Source: Lei 45-A/2024 [decreto] art. 217 n.º 1 (vigor 1900-01-01). SNS reimbursement: 100 % of the price, limited
to the INFARMED maximum price. -/
def perfusaoComparticipacao (elegivel : Bool) (preco precoMaximo : Cents) : Cents :=
  if elegivel then min preco precoMaximo else 0

/-- Source: Lei 45-A/2024 [decreto] art. 217 n.º 4 (vigor 1900-01-01). Dispensed in a community pharmacy. -/
def perfusaoDispensaConforme (farmaciaComunitaria : Bool) : Bool := farmaciaComunitaria

/-- An eligible user pays nothing iff the price does not exceed the INFARMED maximum. -/
theorem perfusao_utente_zero_iff (p pm : Cents) :
    p - perfusaoComparticipacao true p pm = 0 ↔ p ≤ pm := by
  simp only [perfusaoComparticipacao, if_true, Int.min_def]; split <;> unfold Cents at * <;> omega

/-! ## Art. 218 -/

/-- Source: Lei 45-A/2024 [decreto] art. 218 (vigor 1900-01-01). 2025 target: generics reach at least 55 % of the
out-patient market in units. -/
def genericosMetaAtingida (unidadesGenericos unidadesTotal : Nat) : Bool :=
  decide (55 * unidadesTotal ≤ 100 * unidadesGenericos)

/-! ## Art. 220 -/

/-- Source: Lei 45-A/2024 [decreto] art. 220 (vigor 1900-01-01). In 2025 primary care screens users for glaucoma and other
eye diseases, especially those aged over 60 or in higher-risk groups. -/
def rastreioOcularPrioritario (idade : Nat) (grupoRisco : Bool) : Bool := decide (60 < idade) || grupoRisco

/-! ## Art. 229 -/

/-- Source: Lei 45-A/2024 [decreto] art. 229 n.º 2 (vigor 1900-01-01). Financing for the new building of the Hospital
José Joaquim Fernandes: 11 800 000 €; tenders opened and concluded during 2025. -/
def hospitalBejaConforme (abertura conclusao : Date) (financiamento : Cents) : Bool :=
  abertura.y == 2025 && conclusao.y == 2025 && decide (abertura ≤ conclusao) && financiamento == 1180000000

/-! ## Art. 234 -/

/-- Source: Lei 45-A/2024 [decreto] art. 234 n.º 1 (vigor 1900-01-01). Commission set up by 2025-03-31. -/
def comissaoConstituicaoLimite : Date := ⟨2025, 3, 31⟩

/-- Source: Lei 45-A/2024 [decreto] art. 234 n.º 2 (vigor 1900-01-01). Commission concludes by 2025-07-31. -/
def comissaoConclusaoLimite : Date := ⟨2025, 7, 31⟩

/-- Source: Lei 45-A/2024 [decreto] art. 234 n.º 1, n.º 2 (vigor 1900-01-01). Both deadlines met. -/
def comissaoConforme (constituicao conclusao : Date) : Bool :=
  decide (constituicao ≤ comissaoConstituicaoLimite) && decide (conclusao ≤ comissaoConclusaoLimite)

/-- At most 122 days separate the two deadlines. -/
theorem comissao_dias : comissaoConclusaoLimite.toDays - comissaoConstituicaoLimite.toDays = 122 := by decide

/-! ## Art. 240 -/

/-- Source: Lei 45-A/2024 [decreto] art. 240 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). A municipality may acquire all the
holdings, outside Lei 50/2012 art. 32, iff the purpose is exclusively internalisation and technical studies (covering
the n.º 3 criteria) prove the economic-financial and social benefit. -/
def aquisicaoParticipacoesPermitida (totalidade finalidadeInternalizacao estudosComprovamBeneficio : Bool) : Bool :=
  totalidade && finalidadeInternalizacao && estudosComprovamBeneficio

/-- Source: Lei 45-A/2024 [decreto] art. 240 n.º 6 (vigor 1900-01-01). Dissolution resolution due within six months of
the formal completion of the acquisition. -/
def dissolucaoPrazo (concretizacao : Date) : Date := addMonths concretizacao 6

/-- Source: Lei 45-A/2024 [decreto] art. 240 n.º 4, n.º 5, n.º 8 (vigor 1900-01-01). The debt limit of Lei 73/2013 art.
52 n.º 1 does not bar taking on the company's debt or loans for the acquisition; if it is exceeded the municipality must
comply with art. 52 n.º 3 a). -/
def obrigadoArt52n3a (dividaTotal limite : Cents) : Bool := decide (limite < dividaTotal)

/-- Source: Lei 45-A/2024 [decreto] art. 240 n.º 7 (vigor 1900-01-01). The acquisition is subject to prior review by the
Tribunal de Contas. -/
def aquisicaoFiscalizacaoPrevia : Bool := true

/-! ## Art. 258 -/

/-- Source: Lei 45-A/2024 [decreto] art. 258 n.º 2 (vigor 1900-01-01). Total transfers to the AML: 43 131 581 €. -/
def amlTotal2025 : Cents := 4313158100

/-- The 18 AML municipalities. -/
inductive MunicipioAML
  | alcochete | almada | amadora | barreiro | cascais | lisboa | loures | mafra | moita | montijo
  | odivelas | oeiras | palmela | seixal | sesimbra | setubal | sintra | vilaFrancaXira
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 258 n.º 5 (vigor 1900-01-01). Per-municipality share (cents). -/
def amlQuota : MunicipioAML → Cents
  | .alcochete => 51061300 | .almada => 299135600 | .amadora => 223498700 | .barreiro => 49466000
  | .cascais => 154296000 | .lisboa => 486895700 | .loures => 391704000 | .mafra => 205195700
  | .moita => 93922900 | .montijo => 134470000 | .odivelas => 194834200 | .oeiras => 286877000
  | .palmela => 165657700 | .seixal => 270232800 | .sesimbra => 124430300 | .setubal => 272876100
  | .sintra => 624126300 | .vilaFrancaXira => 284477800

def amlMunicipios : List MunicipioAML :=
  [.alcochete, .almada, .amadora, .barreiro, .cascais, .lisboa, .loures, .mafra, .moita, .montijo,
   .odivelas, .oeiras, .palmela, .seixal, .sesimbra, .setubal, .sintra, .vilaFrancaXira]

/-- The table adds up exactly to the n.º 2 total. -/
theorem aml_tabela_soma : (amlMunicipios.map amlQuota).foldr (· + ·) 0 = amlTotal2025 := by decide

/-- Source: Lei 12/2022 [corpo] art. 222 n.º 2 (vigor 1900-01-01). 2022 total transfers to the AML: 31 225 005 €. -/
def amlTotal2022 : Cents := 3122500500

theorem aml_aumento_2022_2025 : amlTotal2025 - amlTotal2022 = 1190657600 := by decide

def total : List Int → Int
  | [] => 0
  | x :: xs => x + total xs

/-- Source: Lei 45-A/2024 [decreto] art. 258 n.º 3, n.º 4 (vigor 1900-01-01). Deduction of a municipality's monthly need
from its sources in legal order, until the need is exhausted. Returns the deduction per source. -/
def deducaoSequencial : Int → List Int → List Int
  | _, [] => []
  | need, s :: rest => min need s :: deducaoSequencial (need - min need s) rest

theorem total_nonneg (l : List Int) (h : ∀ s ∈ l, 0 ≤ s) : 0 ≤ total l := by
  induction l with
  | nil => simp [total]
  | cons x xs ih =>
    simp only [total]
    have hx := h x (List.mem_cons_self ..)
    have := ih (fun s hs => h s (List.mem_cons_of_mem _ hs))
    omega

/-- The sequential deduction takes exactly min(need, available). -/
theorem deducaoSequencial_total (srcs : List Int) :
    ∀ need, 0 ≤ need → (∀ s ∈ srcs, 0 ≤ s) → total (deducaoSequencial need srcs) = min need (total srcs) := by
  induction srcs with
  | nil => intro need hn _; simp [deducaoSequencial, total]; omega
  | cons s rest ih =>
    intro need hn hs
    have h0 := hs s (List.mem_cons_self ..)
    have hr : ∀ x ∈ rest, 0 ≤ x := fun x hx => hs x (List.mem_cons_of_mem _ hx)
    have ht := total_nonneg rest hr
    simp only [deducaoSequencial, total]
    rw [ih (need - min need s) (by omega) hr]
    omega

/-- Source: Lei 45-A/2024 [decreto] art. 258 n.º 3, n.º 4 (vigor 1900-01-01). The six monthly sources of a municipality
in legal order: FEF, IRS share, IVA share (twelfths of the annual allocation, by DGAL), IRC derrama, IMI, IMT (by AT). -/
def fontesAML (fef irs iva derrama imi imt : Cents) : List Int := [fef, irs, iva, derrama, imi, imt]

/-- Source: Lei 45-A/2024 [decreto] art. 258 n.º 7 (vigor 1900-01-01). Paid monthly in twelfths (12 × instalment =
amount) by day 15 of month `mes` of 2025. -/
def amlDuodecimoConforme (montante prestacao : Cents) (mes : Nat) (pagamento : Date) : Bool :=
  decide (12 * prestacao = montante) && decide (pagamento ≤ passaFim ⟨2025, mes, 15⟩)

/-- 15 June 2025 is a Sunday. -/
example : [⟨2025, 6, 16⟩, ⟨2025, 6, 17⟩].map (amlDuodecimoConforme 1200 100 6) = [true, false] := by
  decide +kernel

/-! ## Art. 260 -/

/-- Asbestos removal priority (RCM 97/2017 classification, an input). -/
inductive Prioridade | p1 | p2 | p3
  deriving DecidableEq, Repr

/-- Source: Lei 45-A/2024 [decreto] art. 260 n.º 5 (vigor 1900-01-01). Maximum non-repayable share: 100 / 80 / 70 %. -/
def amiantoFundoPerdidoMax : Prioridade → Rate
  | .p1 => 100000 | .p2 => 80000 | .p3 => 70000

/-- Source: Lei 45-A/2024 [decreto] art. 260 n.º 5, n.º 6 (vigor 1900-01-01). A split of the contribution into
non-repayable and repayable parts complies iff the non-repayable part is within the cap and the rest is repayable. -/
def amiantoRepartoConforme (p : Prioridade) (comparticipacao fundoPerdido reembolsavel : Cents) : Bool :=
  decide (0 ≤ fundoPerdido) && decide (fundoPerdido * 100000 ≤ scaled comparticipacao (amiantoFundoPerdidoMax p))
    && decide (fundoPerdido + reembolsavel = comparticipacao)

/-- Source: Lei 45-A/2024 [decreto] art. 260 n.º 3 (vigor 1900-01-01). Decision notified within 30 days of the
application. -/
def amiantoPrazoDecisao (apresentacao : Date) : Date :=
  Date.ofDays (cpaEnd calendario false apresentacao.toDays 30)

/-- Submitted on 2 June 2025, a Monday: the 30th working day is 16 July. -/
example : amiantoPrazoDecisao ⟨2025, 6, 2⟩ = ⟨2025, 7, 16⟩ := by decide +kernel

/-- Source: Lei 45-A/2024 [decreto] art. 260 n.º 2, n.º 10 (vigor 1900-01-01). Eligible: the managing public entity of
a covered building (or, in 2025, a fire-station building owned by or lent to the fire-brigade entity), currently occupied,
for removal or, where so indicated, sealing / confinement. -/
def amiantoElegivel2025 (imovelAbrangido quartelBombeiros2025 ocupado remocao selagemIndicada : Bool) : Bool :=
  (imovelAbrangido || quartelBombeiros2025) && ocupado && (remocao || selagemIndicada)

/-- Source: Lei 12/2022 [corpo] art. 230 n.º 2 (vigor 1900-01-01). 2022 eligibility: covered building, currently
occupied, intervention for asbestos removal. -/
def amiantoElegivel2022 (imovelAbrangido ocupado remocao : Bool) : Bool := imovelAbrangido && ocupado && remocao

theorem amianto_2025_contem_2022 (i o r q s : Bool) (h : amiantoElegivel2022 i o r = true) :
    amiantoElegivel2025 i q o r s = true := by
  cases i <;> cases o <;> cases r <;> simp_all [amiantoElegivel2022, amiantoElegivel2025]

/-- A sealing-only intervention is eligible in 2025 but not in 2022. -/
theorem amianto_2025_mais_amplo :
    amiantoElegivel2025 true false true false true = true ∧ amiantoElegivel2022 true true false = false := by decide

/-! ## Art. 261 -/

/-- Source: Lei 45-A/2024 [decreto] art. 261 n.º 2 (vigor 1900-01-01). Transfer to the Fundo Ambiental of the heating /
road diesel harmonisation revenue: at most 32 000 000 €. -/
def fundoAmbientalTeto : Cents := 3200000000

/-- Source: Lei 45-A/2024 [decreto] art. 261 n.º 2 (vigor 1900-01-01). The transfer is the revenue collected, up to the
ceiling. -/
def fundoAmbientalTransferencia (cobrancas : Cents) : Cents := min cobrancas fundoAmbientalTeto

/-- Source: Lei 12/2022 [corpo] art. 231 n.º 2 (vigor 1900-01-01). 2022 ceiling: 32 000 000 €. -/
def fundoAmbientalTeto2022 : Cents := 3200000000

theorem fundoAmbiental_teto_igual_2022 : fundoAmbientalTeto = fundoAmbientalTeto2022 := rfl

/-! ## Art. 265 -/

/-- Source: Lei 45-A/2024 [decreto] art. 265 (vigor 1900-01-01). Programme created in Q1 2025, results presented by the
end of Q1 2026. -/
def obsolescenciaConforme (criacao apresentacao : Date) : Bool :=
  decide (⟨2025, 1, 1⟩ ≤ criacao) && decide (criacao ≤ ⟨2025, 3, 31⟩) && decide (apresentacao ≤ ⟨2026, 3, 31⟩)

/-! ## Art. 270 -/

/-- Source: Lei 45-A/2024 [decreto] art. 270 n.º 3 a) (vigor 1900-01-01). Target: at least 30 % of territorial waters
under protection by 2030 (share in milli-percent). -/
def areasMarinhasMetaAtingida (ano : Nat) (percentagemProtegida : Rate) : Bool :=
  decide (ano ≤ 2030) && decide (30000 ≤ percentagemProtegida)

/-! ## Art. 274 and 279 -/

/-- Source: Lei 45-A/2024 [decreto] art. 274 (vigor 1900-01-01). 2025 Fundo Ambiental financing for the Figueira da Foz
bypass project: 100 000 €. -/
def bypassFigueiraFinanciamento : Cents := 10000000

/-- Source: Lei 45-A/2024 [decreto] art. 279 n.º 1, n.º 2 (vigor 1900-01-01). Allocation transferred to ICNF for the 2025
Choupal and Vale de Canas plan: 200 000 €. -/
def matasCoimbraDotacao : Cents := 20000000

end Law.Acts.Lei_45_A_2024.P041
