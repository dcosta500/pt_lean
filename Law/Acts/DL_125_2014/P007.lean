import Law.Common
import Law.Prazos.Counting

/-!
# DL 125/2014 (Estatutos da Autoridade da Concorrência): transition, board, fiscal único, staff, revenue, independence

## Articles formalized
Decreto: art. 3 (option of public-law workers, 90 days), art. 4 (regulations within 90 dias úteis).
Anexo (estatutos): art. 7 (public consultation ≥ 30 days), 14 (staggered mandates, blackout window, gender
representation), 15 (six-year mandate, causes of cessation, holdover, dismissal, 45-day vacancy), 16 (pay caps),
17 (exclusivity, impediments, two-year cooling-off and 50 % compensation, clawback), 20 (majority of those present,
no abstentions), 21 (delegation by unanimity or 4/5), 26 (fiscal único: four-year mandate, holdover, 25 % pay),
28 (30-day opinions), 30 (staff: recruitment principles, exclusivity, part-time teaching, impediments),
35 (5,5–7 % levy on sectoral regulators, default 6,25 %, transfer calendar, 80/20 split of coimas),
40 (approvals, 60-day tacit approval, prior authorisation), 41 (30-day extraordinary appeal),
42 (1.º trimestre presentation, 30 April remittance).
Outside the batch, read from the DB: decreto art. 6 (entry into force) and anexo art. 13 (composition).

## Modelling choices and readings
* Days are `Date.toDays` numbers; periods in days are nominal (deadline = trigger + n, start day excluded). The
  statute does not say which counting regime applies; `Law.Prazos` regimes are not applied, except that art. 4's
  "dias úteis" uses `addC` with a calendar parameter. Years are `addMonths` of 12·n months.
* Money in cents, rates in milli-percent; percentages of salaries are kept exact with `scaled` (10⁻⁵ cent); the
  statute never says how to round, nor how to round the equal parts of the art. 35 n.º 6 transfers.
* Judgement facts (urgency, idoneidade, "motivo justificado", impartiality risk, benefits vs. disadvantages) are
  `Bool` inputs.
* Art. 14 n.º 5 is modelled in months on the ends of the mandates; "pelo menos seis meses" = pairwise gap ≥ 6.
* Art. 14 n.º 7: "vogais" read as excluding the vice-presidente, which art. 13 names separately. Then the allowed
  composition presidente + vice-presidente + one vogal (`composicao_um_vogal_valida`) can never meet the 33 % rule
  (`genero_um_vogal_impossivel`); the rule thus silently forbids that composition. Kept as a note, not a finding:
  the Government can always choose a compliant composition, and if the vice-presidente counts as a vogal the
  problem disappears (`genero_dois_vogais_possivel`).
* Art. 20 n.º 3: no casting vote; with an even number present a tie approves nothing (`empate_possivel`).
  Members represented under n.º 4 are counted among those present (reading).
* Art. 21 n.º 2: "unanimidade ou maioria de 4/5" read as of the members of the board; art. 13 allows 1, 3 or 5
  members (`tamanhos_composicao`), and only the one-member board is uncovered, where delegation "em um ou mais
  dos seus membros" is idle. Revocation by simple majority is strictly easier (`revogacao_mais_facil`).
* Art. 40 n.º 5–6: "decorridos 60 dias" read as tacit approval from day receipt + 61; n.ºs 5 and 6 state the same
  rule for different documents (`tacita_uniforme`).
* Art. 35 n.º 4: a portaria applies to year Y only if published in Y − 1 by 31 July; otherwise n.º 5 (midpoint).

## Notes (not findings)
* Art. 14 n.º 6: the DB text is garbled after "salvo se" ("… e a urgência da designação ou proposta de designação de
  que não tenha ainda resultado designação dependem de confirmação"); read as: under the exception, a proposal not
  yet turned into a designation needs the new Government's confirmation (`precisaConfirmacao`).
* Art. 15 n.º 3 a) speaks of "termo da comissão de serviço", which board members do not hold: drafting slip.
* Decreto art. 4 n.º 2 cites the annex numbering of 2014 (art. 19 n.º 1 m) for fees, now n); art. 30 n.ºs 7, 10, 13),
  which no longer match the consolidated annex; the rule is spent (deadline in 2015) and the slip changes nothing.
* Anexo art. 30 n.º 13 excludes cessation situations from "o número anterior" (n.º 12, internal regulations), and
  n.º 14 extends "n.os 7 e 11" (teaching authorisation, case-by-case risk test) to service providers: both read
  like references left behind by a renumbering. The DB holds a single version, so the intended targets cannot be
  checked; formalized literally (n.º 14 gives providers the risk test without the impediments of n.º 10).
* Art. 3: nothing says what happens if a worker does not opt within 90 days; n.º 1 (situation maintained) is taken
  as the default. Under n.º 4 the option changes only the bond, not the discipline (`disciplina_independente`).
* Art. 16: the number of yearly payments of the vencimento is not stated (the abono is paid 12 times).

## Findings
None.

## Left out
Art. 28 n.º 1 and n.º 3 (list of competences and powers of the fiscal único), art. 30 n.ºs 1, 4, 8, 9, 12, 15, 16
(organisational), art. 40 n.ºs 1–2 (independence, no decidable condition), art. 42 n.ºs 3–4 (hearings on request).
-/

namespace Law.Acts.DL_125_2014.P007

open Law
open Law.Prazos (addC addMonths)

/-! ## Entry into force (outside the batch) and art. 3 -/

/-- Source: DL 125/2014 [decreto] art. 6 (vigor 1900-01-01). Entry into force: first day of the month after
publication (DR of 2014-08-18), i.e. 2014-09-01 (the exception for art. 5 n.º 2 is not used here). -/
def entradaEmVigor : Date := ⟨2014, 9, 1⟩

structure Trabalhador where
  /-- in office at the AdC on the date of entry into force -/
  emFuncoes : Bool
  /-- holds a public-employment bond (relação jurídica de emprego público) -/
  vinculoPublico : Bool
  /-- in office under comissão de serviço on that date -/
  comissaoServico : Bool
  deriving DecidableEq, Repr

inductive Opcao | manterVinculo | contratoIndividual
  deriving DecidableEq, Repr

/-- Source: DL 125/2014 [decreto] art. 3 n.º 2, n.º 5 (vigor 1900-01-01). Who must opt: public-bond workers in office,
except those under comissão de serviço (they keep it until its term). -/
def deveOptar (w : Trabalhador) : Bool := w.emFuncoes && w.vinculoPublico && !w.comissaoServico

/-- Source: DL 125/2014 [decreto] art. 3 n.º 2 (vigor 1900-01-01). The option is timely up to 90 days after entry
into force (`eiv` as a day number). -/
def opcaoTempestiva (eiv dia : Nat) : Bool := decide (eiv ≤ dia ∧ dia ≤ eiv + 90)

/-- Last day of the option, with the entry into force of art. 6. -/
theorem ultimoDiaOpcao : Date.ofDays (entradaEmVigor.toDays + 90) = ⟨2014, 11, 30⟩ := by decide +kernel

inductive Disciplina | situacaoMantida | contratoIndividual | comissaoAteTermo
  deriving DecidableEq, Repr

/-- Source: DL 125/2014 [decreto] art. 3 n.ºs 1, 4, 5 (vigor 1900-01-01). Regime governing the development and
discipline of the contract: comissão kept to its term (n.º 5); either option leads to the regime of the other AdC
workers, the individual employment contract (n.º 2 and n.º 4); no option keeps the situation (n.º 1). -/
def disciplina (w : Trabalhador) (op : Option Opcao) : Disciplina :=
  if w.emFuncoes && w.vinculoPublico && w.comissaoServico then .comissaoAteTermo
  else if deveOptar w then
    match op with
    | some _ => .contratoIndividual
    | none => .situacaoMantida
  else .situacaoMantida

/-- Source: DL 125/2014 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Pay of a worker who moved to the employment
contract: until the internal career and pay regulations enter into force, the pay held at the moment of the option. -/
def remuneracao (op : Opcao) (regulamentosEmVigor : Bool) (atual novo : Cents) : Cents :=
  if op = .contratoIndividual && !regulamentosEmVigor then atual else novo

/-- Under n.º 4 the option changes the bond, not the discipline of the contract. -/
theorem disciplina_independente (w : Trabalhador) (h : deveOptar w = true) :
    disciplina w (some .manterVinculo) = disciplina w (some .contratoIndividual) := by
  cases w with
  | mk a b c => cases a <;> cases b <;> cases c <;> simp_all [deveOptar, disciplina]

/-! ## Art. 4 of the decreto -/

/-- Source: DL 125/2014 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Regulations a)–d) must be approved within 90 dias
úteis after entry into force (`util` = calendar of business days, a parameter). -/
def prazoRegulamentacao (util : Nat → Bool) (eiv : Nat) : Nat := addC util eiv 90

/-- Source: DL 125/2014 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Earlier AdC acts stay in force insofar as they do
not contradict the statutes. -/
def atoAnteriorEmVigor (contrariaEstatutos : Bool) : Bool := !contrariaEstatutos

/-- 90 business days are never fewer than 90 calendar days, whatever the calendar. -/
theorem prazoRegulamentacao_ge (util : Nat → Bool) (eiv : Nat) : eiv + 90 ≤ prazoRegulamentacao util eiv :=
  Law.Prazos.addC_ge util eiv 90

/-! ## Anexo art. 7 — public consultation -/

structure ProjetoRegulamento where
  eficaciaExterna : Bool
  diasConsulta : Nat
  urgenciaFundamentada : Bool
  publicadoDR : Bool
  disponivelSite : Bool

/-- Source: DL 125/2014 [anexo] art. 7 n.ºs 1, 3, 5 (vigor 1900-01-01). A regulation with external effect needs a
public consultation of at least 30 days (shorter only on reasoned urgency) and publication in the DR and on the site. -/
def procedimentoRegular (p : ProjetoRegulamento) : Bool :=
  !p.eficaciaExterna ||
    ((decide (30 ≤ p.diasConsulta) || p.urgenciaFundamentada) && p.publicadoDR && p.disponivelSite)

/-! ## Anexo arts. 13–15 — board composition, designation and mandate -/

/-- Source: DL 125/2014 [anexo] art. 13 (vigor 1900-01-01). Presidente, up to three vogais, optional
vice-presidente, odd number of members. -/
def composicaoValida (vogais : Nat) (vice : Bool) : Bool :=
  decide (vogais ≤ 3) && (1 + vogais + (if vice then 1 else 0)) % 2 == 1

def tamanho (vogais : Nat) (vice : Bool) : Nat := 1 + vogais + (if vice then 1 else 0)

theorem tamanhos_composicao (v : Nat) (b : Bool) (h : composicaoValida v b = true) :
    tamanho v b = 1 ∨ tamanho v b = 3 ∨ tamanho v b = 5 := by
  cases b <;> simp [composicaoValida, tamanho] at h ⊢ <;> omega

/-- Source: DL 125/2014 [anexo] art. 14 n.º 5 (vigor 2022-09-16). Ends of simultaneous mandates (in months from the
designation) pairwise at least six months apart. -/
def mandatosDesfasados (fins : List Nat) : Prop :=
  fins.Pairwise (fun a b => a + 6 ≤ b ∨ b + 6 ≤ a)

/-- Source: DL 125/2014 [anexo] art. 15 n.º 1 (vigor 2022-09-16). Mandate of six years (72 months), not renewable. -/
def mandatoMeses : Nat := 72

/-- Five members designated at once: one of them gets a mandate of at most four years. -/
theorem cinco_simultaneos (a b c d e : Nat) (h : mandatosDesfasados [a, b, c, d, e])
    (ha : a ≤ mandatoMeses) (hb : b ≤ mandatoMeses) (hc : c ≤ mandatoMeses) (hd : d ≤ mandatoMeses)
    (he : e ≤ mandatoMeses) : a ≤ 48 ∨ b ≤ 48 ∨ c ≤ 48 ∨ d ≤ 48 ∨ e ≤ 48 := by
  simp [mandatosDesfasados, mandatoMeses] at *
  omega

/-- Source: DL 125/2014 [anexo] art. 14 n.º 6 (vigor 2022-09-16). No designation or proposal between the calling
of elections / dismissal of the Government and the investiture of the new one, unless vacancy and urgency. -/
def designacaoPermitida (naJanela vacatura urgencia : Bool) : Bool := !naJanela || (vacatura && urgencia)

/-- Source: DL 125/2014 [anexo] art. 14 n.º 6 (vigor 2022-09-16). Under the exception, a proposal not yet turned
into a designation depends on confirmation by the new Government (garbled text, see header). -/
def precisaConfirmacao (naJanela jaDesignado : Bool) : Bool := naJanela && !jaDesignado

/-- Source: DL 125/2014 [anexo] art. 14 n.º 7 (vigor 2022-09-16). Vogais: at least 33 % of each gender;
presidente: alternation of gender. -/
def generoVogaisOk (homens mulheres : Nat) : Bool :=
  decide (33 * (homens + mulheres) ≤ 100 * homens ∧ 33 * (homens + mulheres) ≤ 100 * mulheres)

def alternanciaPresidente (anteriorMulher novoMulher : Bool) : Bool := anteriorMulher != novoMulher

theorem composicao_um_vogal_valida : composicaoValida 1 true = true := by decide

theorem genero_um_vogal_impossivel (h m : Nat) (hv : h + m = 1) : generoVogaisOk h m = false := by
  simp [generoVogaisOk]; omega

theorem genero_dois_vogais_possivel : generoVogaisOk 1 1 = true := by decide

/-- With two or three vogais the 33 % rule means: at least one of each gender. -/
theorem genero_dois_tres (h m : Nat) (hv : h + m = 2 ∨ h + m = 3) :
    generoVogaisOk h m = true ↔ (1 ≤ h ∧ 1 ≤ m) := by
  simp [generoVogaisOk]; omega

inductive Cessacao
  | decursoPrazo | morteIncapacidade | renuncia | incompatibilidade | condenacao | prisao
  | dissolucaoDestituicao | extincao | falsasDeclaracoes
  deriving DecidableEq, Repr

/-- Source: DL 125/2014 [anexo] art. 15 n.º 1 (vigor 2022-09-16). End of a full mandate. -/
def fimMandato (inicio : Date) : Date := addMonths inicio mandatoMeses

/-- Source: DL 125/2014 [anexo] art. 15 n.º 2 (vigor 2022-09-16). A former member may be appointed again only six
years after the end of the previous mandate. -/
def podeSerReconduzido (cessacao novo : Date) : Bool := decide (addMonths cessacao 72 ≤ novo)

/-- Source: DL 125/2014 [anexo] art. 15 n.º 6 (vigor 2022-09-16). Holdover until replacement only on expiry and
renúncia. -/
def mantemFuncoes : Cessacao → Bool
  | .decursoPrazo | .renuncia => true
  | _ => false

structure Destituicao where
  resolucaoCM : Bool
  faltaGrave : Bool
  inqueritoIndependente : Bool
  audicaoComissao : Bool

/-- Source: DL 125/2014 [anexo] art. 15 n.ºs 4, 5 (vigor 2022-09-16). Dissolution or dismissal only by resolution of
the Council of Ministers on a justified motive: serious fault established in an inquiry by a body independent of the
Government, preceded by a hearing of the parliamentary committee. -/
def destituicaoValida (d : Destituicao) : Bool :=
  d.resolucaoCM && d.faltaGrave && d.inqueritoIndependente && d.audicaoComissao

/-- Source: DL 125/2014 [anexo] art. 15 n.º 7 (vigor 2022-09-16). A vacancy is filled within 45 days. -/
def vagaPreenchidaATempo (verificacao preenchimento : Nat) : Bool := decide (preenchimento ≤ verificacao + 45)

/-! ## Anexo art. 16 — pay -/

/-- Source: DL 125/2014 [anexo] art. 16 n.º 2 (vigor 2022-09-16). Monthly salary ≤ 130 % of the top level of the
single pay table (`topoTRU`, a parameter). -/
def vencimentoOk (topoTRU venc : Cents) : Bool := decide (100 * venc ≤ 130 * topoTRU)

/-- Source: DL 125/2014 [anexo] art. 16 n.º 1 (vigor 2022-09-16). Representation allowance, paid 12 times a year,
≤ 40 % of the monthly salary. -/
def abonoOk (venc abono : Cents) : Bool := decide (100 * abono ≤ 40 * venc)

/-- Source: DL 125/2014 [anexo] art. 16 n.º 4 (vigor 2022-09-16). Pay fixed by the comissão de vencimentos: no
retroactive effect, no change during the mandate except transversal changes for all public entities. -/
def alteracaoPermitida (retroativa duranteMandato transversal : Bool) : Bool :=
  transversal || (!retroativa && !duranteMandato)

/-- The allowance is at most 52 % of the top TRU level. -/
theorem abono_le_topo (t v a : Cents) (h1 : vencimentoOk t v = true) (h2 : abonoOk v a = true) :
    10000 * a ≤ 5200 * t := by
  simp only [vencimentoOk, abonoOk, decide_eq_true_eq] at h1 h2
  unfold Cents at *
  omega

/-! ## Anexo art. 17 and art. 30 — exclusivity and impediments -/

inductive Atividade
  | orgaoPolitico | outraFuncao | docenciaInvestigacao (remunerada : Bool)
  | vinculoEmpresa | participacaoEmpresa | vinculoEntidadeConflituante | relacaoCliente
  deriving DecidableEq, Repr

/-- Source: DL 125/2014 [anexo] art. 17 n.º 1 (vigor 2022-09-16). Board members: exclusivity; only unpaid teaching
or research, and client relations with undertakings. -/
def permitidaMembro : Atividade → Bool
  | .docenciaInvestigacao r => !r
  | .relacaoCliente => true
  | _ => false

/-- Source: DL 125/2014 [anexo] art. 30 n.ºs 6, 7 (vigor 2022-09-16). Staff and managers: exclusivity; part-time
teaching or research, paid or not, if authorised by the board; client relations allowed. -/
def permitidaTrabalhador (tempoParcial autorizado : Bool) : Atividade → Bool
  | .docenciaInvestigacao _ => tempoParcial && autorizado
  | .relacaoCliente => true
  | _ => false

/-- Paid teaching: open to authorised staff, never to board members; unpaid teaching needs authorisation only for
staff. -/
theorem docencia_assimetria :
    permitidaMembro (.docenciaInvestigacao true) = false ∧
    permitidaTrabalhador true true (.docenciaInvestigacao true) = true ∧
    permitidaMembro (.docenciaInvestigacao false) = true ∧
    permitidaTrabalhador true false (.docenciaInvestigacao false) = false := by decide

structure Processo where
  /-- the person was involved in the competition case -/
  envolvido : Bool
  /-- months since the last work or professional commitment with the undertaking concerned, if any -/
  mesesDesdeVinculo : Option Nat
  /-- the person or a listed relative holds an interest in the targeted undertaking -/
  interesseFamiliar : Bool
  /-- that interest may compromise impartiality (case-by-case, art. 17 n.º 3 / art. 30 n.º 11) -/
  comprometeImparcialidade : Bool

/-- Source: DL 125/2014 [anexo] art. 17 n.º 2 (vigor 2022-09-16). Impediment of a board member: involvement,
link with the undertaking in the previous two years, or a family interest that may compromise impartiality.
Source: DL 125/2014 [anexo] art. 30 n.º 10 (vigor 2022-09-16). The same three impediments for staff and managers. -/
def impedido (p : Processo) : Bool :=
  p.envolvido ||
    (match p.mesesDesdeVinculo with | some m => decide (m < 24) | none => false) ||
    (p.interesseFamiliar && p.comprometeImparcialidade)

/-- Source: DL 125/2014 [anexo] art. 30 n.º 14 (vigor 2022-09-16). Literal reading: service providers with possible
conflicts get n.º 7 (authorised teaching) and n.º 11 (case-by-case risk test), not the impediments of n.º 10. -/
def numerosAplicaveisPrestadores : List Nat := [7, 11]

structure Recrutamento where
  publicitadoSiteEBEP : Bool
  igualdade : Bool
  metodosObjetivos : Bool
  fundamentado : Bool

/-- Source: DL 125/2014 [anexo] art. 30 n.º 5 (vigor 2022-09-16). Recruitment and designation of managers by a
competition-type procedure respecting all four principles. -/
def recrutamentoRegular (r : Recrutamento) : Bool :=
  r.publicitadoSiteEBEP && r.igualdade && r.metodosObjetivos && r.fundamentado

/-- Source: DL 125/2014 [anexo] art. 30 n.º 13 (vigor 2022-09-16). The three excluded cessation situations (literal
reading: excluded from n.º 12, see header). -/
inductive CessacaoExcluida | caducidadeTermo | regressoLugarOrigem | iniciativaAdCSemJustaCausa
  deriving DecidableEq, Repr

/-- Source: DL 125/2014 [anexo] art. 30 n.º 3 (vigor 2022-09-16). General social security unless the person opts
for another scheme covering them. -/
def regimeGeralSS (optouOutro : Bool) : Bool := !optouOutro

/-- Source: DL 125/2014 [anexo] art. 17 n.ºs 4, 5 (vigor 2022-09-16). Monthly compensation in month `mes` (0-based)
after cessation, exact in 10⁻⁵ cent: 50 % of the last monthly salary for 24 months, only if the mandate ended by
expiry, not while holding other paid work, not if the member opts for a pension. -/
def compensacaoMensal (vencFinal : Cents) (c : Cessacao) (mes : Nat) (outraRemunerada optaPensao : Bool) : Int :=
  if decide (mes < 24) && c == .decursoPrazo && !outraRemunerada && !optaPensao then scaled vencFinal 50000 else 0

/-- Renúncia keeps the member in office until replacement but forfeits the compensation. -/
theorem renuncia_sem_compensacao (v : Cents) (m : Nat) (o p : Bool) :
    mantemFuncoes .renuncia = true ∧ compensacaoMensal v .renuncia m o p = 0 := by
  simp [mantemFuncoes, compensacaoMensal]

theorem compensacao_le_metade (v : Cents) (hv : 0 ≤ v) (c : Cessacao) (m : Nat) (o p : Bool) :
    0 ≤ compensacaoMensal v c m o p ∧ 2 * compensacaoMensal v c m o p ≤ scaled v 100000 := by
  unfold Cents at *
  unfold compensacaoMensal scaled
  split <;> constructor <;> omega

/-- Source: DL 125/2014 [anexo] art. 17 n.º 6 (vigor 2022-09-16). On breach of n.º 2 or n.º 4: return of all net pay
received in office and of all net compensations, times the CPI coefficient (`coef`, milli-percent, a parameter). -/
def devolucao (incumpriu : Bool) (remLiquidas compLiquidas : Cents) (coef : Rate) : Int :=
  if incumpriu then scaled (remLiquidas + compLiquidas) coef else 0

/-- With a non-negative CPI the return is at least everything received. -/
theorem devolucao_ge (r c : Cents) (k : Rate) (h0 : 0 ≤ r + c) (hk : 100000 ≤ k) :
    scaled (r + c) 100000 ≤ devolucao true r c k := by
  unfold devolucao scaled
  simp only [if_true]
  exact Int.mul_le_mul_of_nonneg_left hk h0

/-! ## Anexo arts. 20–21 — deliberations and delegation -/

/-- Source: DL 125/2014 [anexo] art. 20 n.º 3 (vigor 1900-01-01). Majority of the votes of those present, no
abstentions: every present member votes for or against. -/
def aprovada (favor contra : Nat) : Bool := decide (favor > contra)

/-- An even number present can tie, and then nothing is approved (no casting vote). -/
theorem empate_possivel (k : Nat) : aprovada k k = false := by simp [aprovada]

/-- Source: DL 125/2014 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Votes needed to delegate: unanimity of a
three-member board, 4/5 of a five-member board; no rule for other sizes. -/
def votosDelegacao : Nat → Option Nat
  | 3 => some 3
  | 5 => some 4
  | _ => none

def delegacaoAprovada (membros favor : Nat) : Bool :=
  match votosDelegacao membros with
  | some k => decide (k ≤ favor)
  | none => false

/-- Source: DL 125/2014 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Revocation of a delegation by simple majority. -/
def revogacaoAprovada (favor contra : Nat) : Bool := aprovada favor contra

/-- On a full five-member board, 3–2 revokes a delegation that 3–2 could not have granted. -/
theorem revogacao_mais_facil : revogacaoAprovada 3 2 = true ∧ delegacaoAprovada 5 3 = false := by decide

/-- Every composition allowed by art. 13 other than the lone presidente has a delegation threshold. -/
theorem delegacao_cobre_composicoes (v : Nat) (b : Bool) (h : composicaoValida v b = true)
    (h1 : tamanho v b ≠ 1) : (votosDelegacao (tamanho v b)).isSome = true := by
  rcases tamanhos_composicao v b h with e | e | e
  · exact absurd e h1
  · rw [e]; rfl
  · rw [e]; rfl

/-! ## Anexo arts. 26, 28 — fiscal único -/

/-- Source: DL 125/2014 [anexo] art. 26 n.ºs 1, 2 (vigor 1900-01-01). A ROC or SROC, chosen among CMVM-registered
auditors or, when that is not adequate, from the OROC list. -/
def fiscalElegivel (rocOuSroc registadoCMVM cmvmAdequado inscritoOROC : Bool) : Bool :=
  rocOuSroc && (registadoCMVM || (!cmvmAdequado && inscritoOROC))

/-- Source: DL 125/2014 [anexo] art. 26 n.ºs 3, 4 (vigor 1900-01-01). Four-year mandate, not renewable; new
appointment only four years after the end of the previous one. -/
def fiscalPodeSerReconduzido (cessacao novo : Date) : Bool := decide (addMonths cessacao 48 ≤ novo)

/-- Source: DL 125/2014 [anexo] art. 26 n.º 6 (vigor 1900-01-01). The fiscal único stays in office on any cessation,
until replacement or a dispatch ending functions. -/
def fiscalMantemFuncoes (_c : Cessacao) (substituidoOuDespacho : Bool) : Bool := !substituidoOuDespacho

/-- The fiscal único's holdover is wider than the board's (art. 15 n.º 6). -/
theorem holdover_fiscal_mais_amplo :
    fiscalMantemFuncoes .condenacao false = true ∧ mantemFuncoes .condenacao = false := by decide

/-- Source: DL 125/2014 [anexo] art. 26 n.º 7 (vigor 1900-01-01). Monthly salary, 12 times a year, 25 % of the
presidente's monthly salary (exact, 10⁻⁵ cent). -/
def vencimentoFiscal (vencPresidente : Cents) : Int := scaled vencPresidente 25000

/-- With the cap of art. 16 n.º 2, the fiscal único earns at most 32,5 % of the top TRU level. -/
theorem fiscal_le_topo (t v : Cents) (h : vencimentoOk t v = true) :
    vencimentoFiscal v ≤ scaled t 32500 := by
  simp only [vencimentoOk, vencimentoFiscal, scaled, decide_eq_true_eq] at *
  unfold Cents Rate at *
  omega

/-- Source: DL 125/2014 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Opinions of the fiscal único within 30 days of
receipt of the documents, save imperative urgency (then no fixed period). -/
def prazoParecer (rececao : Nat) (urgenciaImperiosa : Bool) : Option Nat :=
  if urgenciaImperiosa then none else some (rececao + 30)

/-! ## Anexo art. 35 — revenue -/

/-- Source: DL 125/2014 [anexo] art. 35 n.º 3 (vigor 2022-09-16). Single rate between 5,5 % and 7 %. -/
def taxaMin : Rate := 5500
def taxaMax : Rate := 7000

/-- Source: DL 125/2014 [anexo] art. 35 n.º 5 (vigor 2022-09-16). Without a timely portaria: the midpoint of the
interval. -/
def taxaSupletiva : Rate := (taxaMin + taxaMax) / 2

theorem taxaSupletiva_exata : 2 * taxaSupletiva = taxaMin + taxaMax ∧ taxaSupletiva = 6250 := by decide

/-- Source: DL 125/2014 [anexo] art. 35 n.ºs 4, 5 (vigor 2022-09-16). Rate for year `ano`: the portaria if published
in `ano − 1` by 31 July, else the midpoint. -/
def taxaAplicavel (portaria : Option (Date × Rate)) (ano : Nat) : Rate :=
  match portaria with
  | some (d, t) => if d.y = ano - 1 ∧ d ≤ ⟨ano - 1, 7, 31⟩ then t else taxaSupletiva
  | none => taxaSupletiva

theorem taxaAplicavel_no_intervalo (p : Option (Date × Rate)) (ano : Nat)
    (h : ∀ d t, p = some (d, t) → taxaMin ≤ t ∧ t ≤ taxaMax) :
    taxaMin ≤ taxaAplicavel p ano ∧ taxaAplicavel p ano ≤ taxaMax := by
  unfold taxaAplicavel
  match p, h with
  | none, _ => simp [taxaSupletiva, taxaMin, taxaMax]
  | some (d, t), h =>
    simp only
    split
    · exact h d t rfl
    · simp [taxaSupletiva, taxaMin, taxaMax]

inductive Regulador | asf | cmvm | anacom | amt | anac | impic | ersar | erse | ers
  deriving DecidableEq, Repr

def Regulador.todos : List Regulador := [.asf, .cmvm, .anacom, .amt, .anac, .impic, .ersar, .erse, .ers]

structure ReceitasProprias where
  total : Cents
  coimas : Cents
  multasContratuais : Cents
  aplicacoesNaoInerentes : Cents
  alienacaoOneracao : Cents
  herancasDoacoes : Cents
  subsidios : Cents

/-- Source: DL 125/2014 [anexo] art. 35 n.º 3 (vigor 2022-09-16). Base: own revenue collected in the last closed
year, minus the excluded items a)–f). -/
def baseIncidencia (r : ReceitasProprias) : Cents :=
  r.total - (r.coimas + r.multasContratuais + r.aplicacoesNaoInerentes + r.alienacaoOneracao +
    r.herancasDoacoes + r.subsidios)

/-- Source: DL 125/2014 [anexo] art. 35 n.ºs 1, 3 (vigor 2022-09-16). Contribution of a sectoral regulator, exact
in 10⁻⁵ cent. -/
def prestacao (taxa : Rate) (r : ReceitasProprias) : Int := scaled (baseIncidencia r) taxa

/-- Source: DL 125/2014 [anexo] art. 35 n.º 6 (vigor 2022-09-16). Transfer deadlines (month, day), in equal parts. -/
def calendarioTransferencias : Regulador → List (Nat × Nat)
  | .asf => [(2, 15), (8, 15)]
  | .cmvm | .amt | .erse => [(1, 15), (4, 15), (7, 15), (10, 15)]
  | .anacom | .impic | .ersar => (List.range 12).map (fun m => (m + 1, 15))
  | .anac => [(6, 15), (9, 15)]
  | .ers => [(7, 31)]

/-- Every regulator of n.º 2 has a calendar, and the number of parts always divides 12. -/
theorem partes_dividem_12 :
    Regulador.todos.all (fun r => (calendarioTransferencias r).length ∣ 12 &&
      (calendarioTransferencias r).length > 0) = true := by decide

/-- By 31 July, the ERS has paid everything, the ANAC and the ASF half. -/
theorem pago_ate_julho :
    ((calendarioTransferencias .ers).filter (fun p => p.1 ≤ 7)).length = 1 ∧
    ((calendarioTransferencias .anac).filter (fun p => p.1 ≤ 7)).length = 1 ∧
    ((calendarioTransferencias .asf).filter (fun p => p.1 ≤ 7)).length = 1 := by decide

/-- Source: DL 125/2014 [anexo] art. 35 n.º 8 (vigor 2022-09-16). Coimas: 80 % to the State, 20 % to the Fundo para a
Promoção dos Direitos dos Consumidores (exact, 10⁻⁵ cent). -/
def coimaEstado (c : Cents) : Int := scaled c 80000
def coimaFundo (c : Cents) : Int := scaled c 20000

theorem coimas_repartidas (c : Cents) : coimaEstado c + coimaFundo c = scaled c 100000 := by
  simp [coimaEstado, coimaFundo, scaled]; omega

/-! ## Anexo arts. 40–42 — independence and accountability -/

inductive Documento | orcamento | planoPlurianual | relatorioContas
  deriving DecidableEq, Repr

/-- Source: DL 125/2014 [anexo] art. 40 n.ºs 3, 5, 6 (vigor 2022-09-16). Approval by the Finance and Economy
ministers is tacit once 60 days have passed after receipt without an express decision. -/
def aprovacaoTacita (_doc : Documento) (rececao hoje : Nat) (decisaoExpressa : Bool) : Bool :=
  !decisaoExpressa && decide (rececao + 60 < hoje)

theorem tacita_uniforme (r h : Nat) (e : Bool) :
    aprovacaoTacita .orcamento r h e = aprovacaoTacita .relatorioContas r h e ∧
    aprovacaoTacita .planoPlurianual r h e = aprovacaoTacita .relatorioContas r h e := ⟨rfl, rfl⟩

/-- Source: DL 125/2014 [anexo] art. 40 n.º 4 (vigor 2022-09-16). Refusal only on illegality or harm to the AdC's
aims or the public interest. -/
def recusaFundamentada (ilegalidade prejuizo : Bool) : Bool := ilegalidade || prejuizo

/-- Source: DL 125/2014 [anexo] art. 40 n.º 7 (vigor 2022-09-16). Acceptance of gifts/legacies and acquisition or
sale of real estate are legally ineffective without prior authorisation. -/
def atoEficaz (autorizacaoPrevia : Bool) : Bool := autorizacaoPrevia

/-- Source: DL 125/2014 [anexo] art. 41 n.º 2 (vigor 1900-01-01). Extraordinary appeal to the Economy minister within
30 days of notification of the prohibition; filing suspends the period for judicial challenge. -/
def recursoTempestivo (notificacao interposicao : Nat) : Bool :=
  decide (notificacao ≤ interposicao ∧ interposicao ≤ notificacao + 30)

/-- Source: DL 125/2014 [anexo] art. 41 n.ºs 1, 3, 4 (vigor 1900-01-01). Authorisation of a prohibited concentration:
appeal by the notifying parties, decision of the Council of Ministers on the minister's proposal, strategic benefits
outweighing the harm to competition, with conditions attached and full publication. -/
def autorizacaoExcecional (pelosNotificantes tempestivo decisaoCM beneficiosSuperam comCondicoes publicada : Bool) :
    Bool :=
  pelosNotificantes && tempestivo && decisaoCM && beneficiosSuperam && comCondicoes && publicada

/-- Source: DL 125/2014 [anexo] art. 42 n.º 1 (vigor 2022-09-16). Plans presented to the parliamentary committee in
the first quarter of the year. -/
def apresentacaoTempestiva (ano : Nat) (d : Date) : Bool := d.y == ano && decide (1 ≤ d.m ∧ d.m ≤ 3)

/-- Source: DL 125/2014 [anexo] art. 42 n.º 2 (vigor 2022-09-16). Report and accounts, approved and with the fiscal
único's opinion, sent to the Government and the Assembleia by 30 April. -/
def remessaTempestiva (ano : Nat) (d : Date) : Bool := d.y == ano && decide (d ≤ ⟨ano, 4, 30⟩)

/-- If the fiscal único uses his full 30 days (art. 28 n.º 2) and the report must go out with his opinion by
30 April (art. 42 n.º 2), the board must hand him the documents by 31 March, every year. -/
theorem entrega_ao_fiscal (y r : Nat)
    (h : ∃ e, prazoParecer r false = some e ∧ e ≤ Date.toDays ⟨y, 4, 30⟩) :
    r ≤ Date.toDays ⟨y, 3, 31⟩ := by
  have hd : Date.toDays ⟨y, 4, 30⟩ = Date.toDays ⟨y, 3, 31⟩ + 30 := by
    simp [Date.toDays]
  obtain ⟨e, he, hle⟩ := h
  simp [prazoParecer] at he
  omega

end Law.Acts.DL_125_2014.P007
