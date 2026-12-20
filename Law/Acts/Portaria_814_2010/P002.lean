import Law.Common

/-!
# Portaria n.º 814/2010 (PRODER regulations), articles 14, 16, 18 to 25: batch 002

Each of these articles amends one PRODER application regulation: art. 14 (action 1.6.1, "Desenvolvimento do Regadio"),
16 (1.6.3, "Sustentabilidade dos Regadios Públicos"), 18 (2.3.2, "Ordenamento e Recuperação de Povoamentos"),
19 (2.3.1, "Minimização de Riscos"), 20 (2.3.3, "Valorização Ambiental dos Espaços Florestais"), 21 (measure 1.2,
"Redimensionamento e Cooperação Empresarial"), 22 (1.4.1, "Apoio aos Regimes de Qualidade"), 23 (1.4.2, "Informação e
Promoção de Produtos de Qualidade"), 24 (4.3.1, "Serviços de Aconselhamento Agrícola"), 25 (1.1.2, "Investimentos de
Pequena Dimensão"). "Article n of the regulation" below always means the regulation amended, never this Portaria.

## Formalized (all of ctx `corpo`)
All ten articles. The same wording recurs in many of them, so the common rules are encoded once and the `Source:` line
lists every article that carries the rule:
* pre-application expenses (`despesaAnteriorElegivel`), opening periods announced 10 days ahead (`aberturaValida`),
  notices (`avisoValido`), publication of changed selection criteria (`alteracaoCriteriosDivulgada`), accounting system
  (`contabilidadeConforme`), re-admission of applications left out for lack of budget (`readmissaoValida`),
  missing documents (`faltaFundamentaNaoAprovacao`), electronic payment request (`dataApresentacao`), advance and
  guarantee of 110 % (`adiantamentoValido`), payment analysis (`AnalisePagamento`, `prazoRelatorioUteis`),
  control (`sujeitoAControlo`, `prazoAudiencia`), the 5 000 EUR minimum (`custoMinimoElegivel`).
* article-specific rules: forest-fire and forest-plan conditions (art. 18), fuel-management network conditions and the
  40 % road cap (art. 19), landscape definition and free access (art. 20), financial autonomy and the REFI date (art. 21),
  product-count bands and the OC/GPP reporting dates (art. 22), partnership footnote (art. 23), three-year operations
  (art. 24), 50 % in disadvantaged areas and market-value cap (art. 25), VAT (arts. 18 to 20), ceilings per
  beneficiary (arts. 18 to 20).

## Modelling choices and readings
* Money is `Cents`; 5 000 EUR = `500000`, 500 000 EUR = `50000000`, 1 000 000 EUR = `100000000`. Ratios are kept exact
  (cross-multiplied), never rounded, because the text gives no rounding.
* "dias úteis" are a count of working days elapsed, supplied by the caller (no business calendar is in the text);
  "dias seguidos" are a plain count of calendar days. "24 meses" and "12 meses" are calendar months; a day that does not
  exist in the target month is moved back to its last day (`addMonths`).
* "dois órgãos de comunicação social" is read as at least two (`2 ≤`).
* "após a data de encerramento" (art. 7 n.º 3 and parallels) is strict: an expense on the closing date itself is not
  covered. An extension by the notice (n.º 4) replaces only the date test; the requirement that the operation is not
  concluded before approval is kept.
* The unchanged alíneas written "..." are not in the DB text: they are `Bool` inputs named `outros...` or are simply
  not encoded. Matters of judgment (`quando se justifique`, viability measured by the VAL) are `Bool` inputs.
* Accounting (`contabilidadeConforme`): "organizada ou simplificada de acordo com o legalmente exigido" is read as: the
  beneficiary has a system, and it is at least the kind the law requires (organised satisfies a simplified requirement).
* REFI date (art. 21, art. 7 n.º 1 g)): the three dates are matched in order to the three modalities.
* Annex IV of the regulation 2.3.3 caps support "por beneficiário, no que respeita às subacções n.os 2.3.3.2 e 2.3.3.3":
  read as one cap for both together (`tetoConjunto`); the reading per subacção (`tetoPorSubaccao`) is also given.

## Findings
* `teto_conjunto_mais_estrito`, `leituras_do_teto_diferem`: depends on the reading. Annex IV n.º 2
  (art. 20) sets «O limite máximo de apoio por beneficiário, no que respeita às subacções n.os
  2.3.3.2 e 2.3.3.3» at 1 000 000 EUR, whereas the 2.3.2 and 2.3.1 annexes say «por subacção e por
  beneficiário».
  - the ceiling is for each subacção, as in those annexes: the words «por subacção» are missing
    here, and the letter allows the stricter joint ceiling (600 000 EUR under each subacção passes
    one and not the other);
  - it is one ceiling for the two subacções together, as the different wording suggests. No defect.
* `iva_regras_sobrepoem`: depends on the reading. Arts. 18, 19 and 20 make the VAT «totalmente
  elegível, quando resulte da aplicação do artigo 9.º do CIVA», and not eligible «Ao abrigo dos
  artigos 2.º e 53.º do CIVA». The portaria does not say whether the two can meet in one entity, and
  the CIVA is not in the database.
  - one entity can be under both regimes: its VAT is fully eligible and not eligible;
  - the regimes of the CIVA exclude each other: the two rules never meet. No defect.

## Observations (not findings)
* `iva_publica_nunca`: the VAT of a public entity is never eligible. It is a clear rule, not a
  defect: «entidades públicas independentemente do regime do IVA».
* `reforco_caucao_exata`: withdrawn as a finding. A guarantee of exactly 110 % exists in whole cents
  only for advances that are a multiple of 10 cents, but that is the arithmetic of any percentage:
  the guarantee «correspondente a 110 % do montante do adiantamento» is rounded, and one rounded up
  to the cent covers it.
* Art. 24, regulation article 25 n.º 1: withdrawn as a finding. The DB text ends in mid-sentence
  («critérios de elegibilidade»); it is a cut of the database and says nothing about the law. Only
  the part present is encoded.

## Left out
Tables and annexes "(ver documento original)" (annex VI, X of 2.3.2; II, IV of 2.3.1; III, V of 2.3.3; I, II of
1.4.1; II of 1.4.2): unit amounts and support rates are missing from the DB. Definitions in regulation 2.3.1 article 4
u) and v) (road and secondary fuel-management networks) are descriptive and not decidable. Purely editorial lines
("Anterior n.º 4", "(Revogada.)") change numbering or delete a rule and encode nothing.
-/

namespace Law.Acts.Portaria_814_2010.P002

open Law

/-! ## Common building blocks -/

/-- Calendar-month addition; a day missing in the target month moves back to its last day. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Submission modality, chosen by the manager ("consoante decisão do gestor"). -/
inductive Modalidade where
  | concurso
  | periodoDefinido
  | periodoContinuo
  deriving DecidableEq, Repr

/-! ### Pre-application expenses -/

/-- An expense incurred before the support application. -/
structure DespesaAnterior where
  /-- date the expense was incurred -/
  data : Date
  /-- closing date of the last tender or last application period the application belongs to -/
  encerramentoUltimo : Date
  /-- the operation was already concluded before the application was approved -/
  concluidaAntesAprovacao : Bool
  /-- date from which the notice (aviso) extends the eligibility period, if it does -/
  alargadaDesde : Option Date
  /-- the extension stays within the programme's temporal eligibility limits -/
  dentroLimitesPrograma : Bool

/-- Source: Portaria 814/2010 [corpo] art. 14, 16, 18, 19, 20, 21, 23, 24, 25 (vigor 1900-01-01). An expense before the
application is eligible if made after the closing date of the last tender or period and the operation is not concluded
before approval; exceptionally the notice may extend the period, within the programme's limits. -/
def despesaAnteriorElegivel (d : DespesaAnterior) : Bool :=
  !d.concluidaAntesAprovacao &&
    (decide (d.encerramentoUltimo < d.data) ||
      match d.alargadaDesde with
      | some e => d.dentroLimitesPrograma && decide (e ≤ d.data)
      | none => false)

/-! ### Opening periods and notices -/

/-- Announcement of an opening period. -/
structure Abertura where
  modalidade : Modalidade
  divulgadaPelaAutoridadeGestao : Bool
  /-- calendar days between the announcement and the start of the submission period -/
  diasAntecedencia : Nat

/-- Source: Portaria 814/2010 [corpo] art. 14, 16, 18, 19, 20, 21, 23, 24, 25 (vigor 1900-01-01). Applications are
submitted as tender, defined period or continuous period; the opening periods are announced by the managing authority
at least 10 consecutive days before the submission period starts. -/
def aberturaValida (a : Abertura) : Bool :=
  a.divulgadaPelaAutoridadeGestao && decide (10 ≤ a.diasAntecedencia)

/-- A notice of opening of a tender or announcement of an application period. -/
structure Aviso where
  aprovadoPeloGestor : Bool
  ouvidaComissaoGestao : Bool
  /-- indicates the selection criteria, factors and formulas, by objectives and priority -/
  indicaCriteriosSelecao : Bool
  /-- indicates the other items required by the unchanged alíneas (not in the DB text) -/
  indicaOutrosElementos : Bool
  divulgadoEmProder : Bool
  orgaosComunicacaoSocial : Nat

/-- Source: Portaria 814/2010 [corpo] art. 14, 16, 18, 19, 20, 21, 23, 24, 25 (vigor 1900-01-01). A notice is approved by
the manager after hearing the management committee, states the required items (the selection criteria where the
regulation lists them: `exigeCriterios`), is published on www.proder.pt and in two media. -/
def avisoValido (exigeCriterios : Bool) (a : Aviso) : Bool :=
  a.aprovadoPeloGestor && a.ouvidaComissaoGestao && (!exigeCriterios || a.indicaCriteriosSelecao) &&
    a.indicaOutrosElementos && a.divulgadoEmProder && decide (2 ≤ a.orgaosComunicacaoSocial)

/-- Source: Portaria 814/2010 [corpo] art. 14, 16, 18, 19, 20, 21, 23, 24, 25 (vigor 1900-01-01). A change of the
selection criteria approved under the legal procedure is published on www.proder.pt. -/
def alteracaoCriteriosDivulgada (aprovadaProcedimentoLegal divulgadaEmProder : Bool) : Bool :=
  !aprovadaProcedimentoLegal || divulgadaEmProder

/-! ### Accounting -/

/-- The accounting regime the law requires of a beneficiary. -/
inductive Regime where
  | simplificada
  | organizada
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 14, 16, 21, 24, 25 (vigor 1900-01-01). The beneficiary has an organised or
simplified accounting system, as legally required: it has one, and of at least the required kind. -/
def contabilidadeConforme (exigido : Regime) (tem : Option Regime) : Bool :=
  match tem with
  | none => false
  | some r => match exigido, r with
    | .organizada, .simplificada => false
    | _, _ => true

/-! ### Re-admission of applications -/

/-- A ranked support application. -/
structure Pedido where
  parecerFavoravel : Bool
  naoAprovadoPorInsuficienciaOrcamental : Bool
  /-- position in the ranking (1 is best) -/
  hierarquia : Nat
  /-- the manager decided to approve it later -/
  aprovadoPosteriormente : Bool

/-- Eligible for re-admission: favourable opinion, left out only for lack of budget. -/
def readmissivel (p : Pedido) : Bool := p.parecerFavoravel && p.naoAprovadoPorInsuficienciaOrcamental

/-- Source: Portaria 814/2010 [corpo] art. 18, 19, 20, 21, 23, 24, 25 (vigor 1900-01-01). Applications with a favourable
opinion not approved for lack of budget may, by the manager's decision and if budget becomes available, be approved
later, following the ranking obtained in the tender or period. Only if budget is available; approved ones are
re-admissible and none ranked worse is approved ahead of a better one that was not. -/
def readmissaoValida (orcamentoDisponivel : Bool) (ps : List Pedido) : Bool :=
  ps.all fun p => !p.aprovadoPosteriormente || (orcamentoDisponivel && readmissivel p) &&
    ps.all fun q => !(readmissivel q) || q.aprovadoPosteriormente || p.hierarquia ≤ q.hierarquia

/-! ### Missing documents -/

/-- Source: Portaria 814/2010 [corpo] art. 16, 21, 23, 24 (vigor 1900-01-01). When justified, the competent body
requests documents or further elements; failure to deliver them, or no reply, is a ground for not approving. -/
def faltaFundamentaNaoAprovacao (seJustifica solicitado entregue respondeu : Bool) : Bool :=
  seJustifica && solicitado && (!entregue || !respondeu)

/-! ### Payment requests -/

/-- A payment request. -/
structure PedidoPagamento where
  viaFormularioIFAP : Bool
  confirmadoEletronicamente : Bool
  dataEnvio : Date

/-- Source: Portaria 814/2010 [corpo] art. 14, 16, 21 (vigor 1900-01-01). A payment request is made through the
electronic form on the IFAP site and is subject to electronic confirmation; the date of sending is the date of
presentation. `none`: not validly presented. -/
def dataApresentacao (p : PedidoPagamento) : Option Date :=
  if p.viaFormularioIFAP && p.confirmadoEletronicamente then some p.dataEnvio else none

/-- How an expense was paid. -/
inductive MeioPagamento where
  | transferenciaBancaria
  | debitoEmConta
  | cheque
  | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 16, 21 (vigor 1900-01-01). Only expenses paid by bank transfer, direct debit
or cheque, proven by the bank statement showing the payment, are accepted. -/
def despesaAceite (m : MeioPagamento) (extratoBancario : Bool) : Bool :=
  m != .outro && extratoBancario

/-- Source: Portaria 814/2010 [corpo] art. 16, 21, 23 (vigor 1900-01-01). When the financing contract provides for it,
an advance may be requested on the investment value against a guarantee of 110 % of the advance (exact: `g * 100 = 110 * a`,
in cents). -/
def adiantamentoValido (previstoNoContrato : Bool) (adiantamento caucao : Cents) : Bool :=
  previstoNoContrato && decide (caucao * 100 = adiantamento * 110)

/-- Source: Portaria 814/2010 [corpo] art. 23, 24 (vigor 1900-01-01). The payment request covers expenses actually
incurred and paid, with the proofs delivered to the technical secretariat within 5 working days of the presentation. -/
def comprovativosNoPrazo (realizadas pagas : Bool) (diasUteisAteEntrega : Nat) : Bool :=
  realizadas && pagas && decide (diasUteisAteEntrega ≤ 5)

/-- The report that analyses a payment request. -/
structure AnalisePagamento where
  /-- working days from the presentation of the request to the report -/
  diasUteis : Nat
  apurouDespesaElegivel : Bool
  apurouMontanteAPagar : Bool
  validouDespesaDoPedido : Bool
  comunicouValidacaoAoIFAP : Bool

/-- Source: Portaria 814/2010 [corpo] art. 16, 23, 24 (vigor 1900-01-01). The technical secretariat analyses payment
requests and issues the report within 30 working days of presentation; the report fixes the eligible expense, the
amount to pay and the validation of the expense, and the validation is communicated to IFAP, I. P. -/
def prazoRelatorioUteis (a : AnalisePagamento) : Bool :=
  decide (a.diasUteis ≤ 30) && a.apurouDespesaElegivel && a.apurouMontanteAPagar && a.validouDespesaDoPedido &&
    a.comunicouValidacaoAoIFAP

/-! ### Control -/

/-- Source: Portaria 814/2010 [corpo] art. 16, 21, 23 (vigor 1900-01-01). The operation is subject to control from the
date of the financing contract and until 24 months after the final payment (`none`: not yet paid). -/
def sujeitoAControlo (contrato : Date) (pagamentoFinal : Option Date) (d : Date) : Bool :=
  decide (contrato ≤ d) &&
    match pagamentoFinal with
    | none => true
    | some p => decide (d ≤ addMonths p 24)

/-- Source: Portaria 814/2010 [corpo] art. 16, 21, 23 (vigor 1900-01-01). Controls may be unannounced; the beneficiary
is notified to comment on the visit report within 10 working days. -/
def prazoAudiencia (notificado : Bool) (diasUteis : Nat) : Bool :=
  notificado && decide (diasUteis ≤ 10)

/-! ### Minimum cost and VAT -/

/-- Source: Portaria 814/2010 [corpo] art. 18, 19, 20 (vigor 1900-01-01). The total eligible cost of the proposed
investments, found in the analysis of the application, is at least 5 000 EUR (500 000 cents). -/
def custoMinimoElegivel (custoTotalElegivel : Cents) : Bool := decide (500000 ≤ custoTotalElegivel)

/-- Situation of the beneficiary for VAT purposes. -/
structure SituacaoIVA where
  entidadePublica : Bool
  isencaoArt9CIVA : Bool
  abrigoArt2CIVA : Bool
  abrigoArt53CIVA : Bool
  certidaoFinancas : Bool

/-- Source: Portaria 814/2010 [corpo] art. 18, 19, 20 (vigor 1900-01-01). VAT is fully eligible under the exemption
regime resulting from article 9 of the CIVA, shown by a certificate of the tax office, except for public entities. -/
def ivaTotalmenteElegivel (s : SituacaoIVA) : Bool :=
  s.isencaoArt9CIVA && s.certidaoFinancas && !s.entidadePublica

/-- Source: Portaria 814/2010 [corpo] art. 18, 19, 20 (vigor 1900-01-01). VAT is not eligible under articles 2 and 53
of the CIVA, nor for public entities whatever their VAT regime. -/
def ivaNaoElegivel (s : SituacaoIVA) : Bool :=
  s.abrigoArt2CIVA || s.abrigoArt53CIVA || s.entidadePublica

/-! ## Article-specific rules -/

/-! ### Art. 18: regulation of action 2.3.2 -/

/-- Kind of operation under action 2.3.2. -/
inductive TipoOperacao232 where
  | estabilizacaoEmergenciaPosIncendio
  | reabilitacaoHabitatsClassificados
  | florestacaoTerrasAgricolas
  | florestacaoTerrasAgricolasAbandonadas
  | florestacaoTerrasNaoAgricolas
  | sistemasAgroFlorestais
  | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 18 (vigor 1900-01-01). Conditions of article 10 n.º 1 of the regulation
d), f), g): forest management plan of at least 5 ha (50 000 m²) unless post-fire emergency stabilisation or
rehabilitation of classified habitats; post-fire stabilisation must follow the post-fire assessment report and be
carried out within 12 months of the fire; total eligible cost of at least 5 000 EUR. -/
def condicoes232 (t : TipoOperacao232) (temPGF : Bool) (areaPGFm2 : Nat) (identificadaEmRelatorio : Bool)
    (incendio realizacao : Date) (custo : Cents) (outrasCondicoes : Bool) : Bool :=
  outrasCondicoes &&
  (match t with
    | .estabilizacaoEmergenciaPosIncendio | .reabilitacaoHabitatsClassificados => true
    | _ => temPGF && decide (50000 ≤ areaPGFm2)) &&
  (match t with
    | .estabilizacaoEmergenciaPosIncendio => identificadaEmRelatorio && decide (realizacao ≤ addMonths incendio 12)
    | _ => true) &&
  custoMinimoElegivel custo

/-- Source: Portaria 814/2010 [corpo] art. 18 (vigor 1900-01-01). Article 13 n.º 1 h) of the regulation: registration of
the holding in the parcel identification system (SIP) is required for afforestation of agricultural land, of abandoned
agricultural land and installation of agro-forestry systems. -/
def registoSIPExigidoCumprido (t : TipoOperacao232) (registado : Bool) : Bool :=
  match t with
  | .florestacaoTerrasAgricolas | .florestacaoTerrasAgricolasAbandonadas | .sistemasAgroFlorestais => registado
  | _ => true

/-- Source: Portaria 814/2010 [corpo] art. 18 (vigor 1900-01-01). Article 14 n.º 4 and 5 of the regulation: support for
afforestation of agricultural and non-agricultural land may take the form of a flat-rate aid at the values of the
ministerial order; the loss-of-income premium is not paid on plots paid under the Single Payment Scheme. -/
def ajudaForfetariaPermitida (t : TipoOperacao232) : Bool :=
  t == .florestacaoTerrasAgricolas || t == .florestacaoTerrasNaoAgricolas

/-- Source: Portaria 814/2010 [corpo] art. 18 (vigor 1900-01-01). Loss-of-income premium: not awarded to plots that are
paid under the Single Payment Scheme. -/
def premioPerdaRendimentoAtribuivel (parcelaNoRPU : Bool) : Bool := !parcelaNoRPU

/-- Categories of eligible expense listed in annex III 1.1 of the regulation. -/
inductive DespesaAnexoIII where
  | tratamentoEncostas
  | tratamentoLinhasAgua
  | tratamentoCaminhos
  | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 18 (vigor 1900-01-01). Annex III 1.1 of the regulation: hillside treatment and
protection, treatment of watercourses and of paths are eligible expenses (alínea d) is revoked); `outraListada` is
the verdict of the alíneas written "[...]". -/
def despesaAnexoIIIElegivel (d : DespesaAnexoIII) (outraListada : Bool) : Bool :=
  match d with
  | .outra => outraListada
  | _ => true

/-- Source: Portaria 814/2010 [corpo] art. 18 (vigor 1900-01-01). Annex IX n.º 1 of the regulation: the maximum
investment support per subacção and per beneficiary is 1 000 000 EUR (100 000 000 cents). -/
def tetoSubaccao232 (apoioNaSubaccao : Cents) : Bool := decide (apoioNaSubaccao ≤ 100000000)

/-! ### Art. 19: regulation of action 2.3.1 -/

/-- Source: Portaria 814/2010 [corpo] art. 19, 20 (vigor 1900-01-01). "Entidades participadas pelo Estado" are among the
eligible beneficiaries (article 7 n.º 1 i) of the regulation 2.3.1; article 7 i) of 2.3.3); the others are
`listadaNasOutrasAlineas`. -/
def beneficiarioElegivel (participadaPeloEstado listadaNasOutrasAlineas : Bool) : Bool :=
  participadaPeloEstado || listadaNasOutrasAlineas

/-- Source: Portaria 814/2010 [corpo] art. 19 (vigor 1900-01-01). Article 5 a) iv) of the regulation: installation and
maintenance of plots of the secondary fuel-management network that are associated with stretches of the fundamental
road network giving access to the primary network are supported. -/
def parcelaRedeSecundariaApoiada (naRedeSecundaria troçoRVFassociado troçoDeAcessoAPrimaria : Bool) : Bool :=
  naRedeSecundaria && troçoRVFassociado && troçoDeAcessoAPrimaria

/-- Kind of investment under action 2.3.1. -/
inductive Investimento231 where
  | redePrimaria
  | redeSecundaria
  | pontosAgua
  | mosaicoParcelas
  | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 19 (vigor 1900-01-01). Article 9 n.º 1 f) and n.º 2 a), b) of the regulation:
total eligible cost of at least 5 000 EUR; primary and secondary networks and water points must be in the municipal or
district forest-fire defence plans; mosaics of plots must be in those plans or in the ZIF planning instruments. -/
def condicoes231 (i : Investimento231) (custo : Cents) (nosPlanosDFCI nosInstrumentosZIF : Bool) : Bool :=
  custoMinimoElegivel custo &&
    match i with
    | .redePrimaria | .redeSecundaria | .pontosAgua => nosPlanosDFCI
    | .mosaicoParcelas => nosPlanosDFCI || nosInstrumentosZIF
    | .outro => true

/-- Source: Portaria 814/2010 [corpo] art. 19 (vigor 1900-01-01). Annex I 1.1 f) of the regulation: building and
maintaining the forest road inside plots of the primary network is eligible only as a complementary expense, up to 40 %
of the total cost of the other eligible expenses. -/
def viaFlorestalElegivel (naRedePrimaria : Bool) (custoVia custoRestantes : Cents) : Bool :=
  naRedePrimaria && decide (custoVia * 100 ≤ custoRestantes * 40)

/-- Eligible activities of annex I 1.2 of the regulation 2.3.1. -/
inductive Atividade where
  | reducaoDensidades
  | desramacoesEPodas
  | praticasAgricolasSilvoPastoris
  | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 19 (vigor 1900-01-01). Annex I 1.2 d), e), f) of the regulation: density
reduction, pruning and branch removal, and agricultural and silvo-pastoral practices are eligible activities. -/
def atividadeListada (a : Atividade) (outraListada : Bool) : Bool :=
  match a with
  | .outra => outraListada
  | _ => true

/-- Source: Portaria 814/2010 [corpo] art. 19 (vigor 1900-01-01). Annex III of the regulation: the maximum support per
subacção and per beneficiary is 500 000 EUR (50 000 000 cents). -/
def tetoSubaccao231 (apoio : Cents) : Bool := decide (apoio ≤ 50000000)

/-! ### Art. 20: regulation of action 2.3.3 -/

/-- Source: Portaria 814/2010 [corpo] art. 20 (vigor 1900-01-01). Article 4 m) of the regulation: "paisagens notáveis"
are forest spaces in homogeneous sub-regions of the regional forest plans whose first function is recreation, framing
and landscape aesthetics, or forest spaces in cultural landscapes that are world heritage, and all classified
landscapes. -/
def paisagemNotavel (espacoFlorestal primeiraFuncaoRecreioEstetica emPaisagemCulturalPatrimonioMundial
    paisagemClassificada : Bool) : Bool :=
  paisagemClassificada ||
    (espacoFlorestal && (primeiraFuncaoRecreioEstetica || emPaisagemCulturalPatrimonioMundial))

/-- Source: Portaria 814/2010 [corpo] art. 20 (vigor 1900-01-01). Article 9 n.º 1 e), g) of the regulation: for
subacção 2.3.3.2 the area must have a forest management plan of at least 5 ha (50 000 m²); total eligible cost of at
least 5 000 EUR. -/
def condicoes233 (subaccao2332 : Bool) (temPGF : Bool) (areaPGFm2 : Nat) (custo : Cents) : Bool :=
  (!subaccao2332 || (temPGF && decide (50000 ≤ areaPGFm2))) && custoMinimoElegivel custo

/-- Source: Portaria 814/2010 [corpo] art. 20 (vigor 1900-01-01). Article 12 i) of the regulation: the beneficiary must
allow free access of all users to the supported areas and equipment for recreation. -/
def cumpreAcessoGratuito (permiteATodos cobraAUtentes : Bool) : Bool := permiteATodos && !cobraAUtentes

/-- Source: Portaria 814/2010 [corpo] art. 20 (vigor 1900-01-01). Annex IV n.º 2 of the regulation, read as one ceiling:
the maximum support per beneficiary for subacções 2.3.3.2 and 2.3.3.3 together is 1 000 000 EUR. -/
def tetoConjunto (apoio2332 apoio2333 : Cents) : Bool := decide (apoio2332 + apoio2333 ≤ 100000000)

/-- Alternative reading of annex IV n.º 2: the ceiling of 1 000 000 EUR applies to each of the two subacções. -/
def tetoPorSubaccao (apoio2332 apoio2333 : Cents) : Bool :=
  decide (apoio2332 ≤ 100000000) && decide (apoio2333 ≤ 100000000)

/-! ### Art. 21: regulation of measure 1.2 -/

/-- Balance-sheet items on which the financial-autonomy indicator is built. -/
structure Balanco where
  capitalProprio : Int
  capitalPermanente : Int
  ativo : Int
  imobilizado : Int

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 6 n.º 3 of the regulation: for component A
applications the indicator is based on the sum of equity, permanent capital, assets and fixed assets of the companies
in the concentration or merger. -/
def somaBalancos (bs : List Balanco) : Balanco :=
  bs.foldl (fun a b => ⟨a.capitalProprio + b.capitalProprio, a.capitalPermanente + b.capitalPermanente,
    a.ativo + b.ativo, a.imobilizado + b.imobilizado⟩) ⟨0, 0, 0, 0⟩

/-- Moment at which the indicator is measured. -/
inductive Momento where
  | preProjeto
  | posProjeto
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 6 n.º 1 h) of the regulation: financial
autonomy (AF, in milli-percent) of at least 20 % before and 25 % after the project. The pre-project indicator uses the
financial year before the year of the application. -/
def autonomiaFinanceiraOk (m : Momento) (af : Rate) : Bool :=
  match m with
  | .preProjeto => decide (20000 ≤ af)
  | .posProjeto => decide (25000 ≤ af)

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 6 n.º 1 h) of the regulation: the financial
year on which the pre-project indicator is based is the one before the application year. -/
def exercicioPreProjeto (anoPedido : Nat) : Nat := anoPedido - 1

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 6 n.º 1 i), n.º 2 of the regulation: partner
loans that help reach the indicator are turned into equity before the contract is signed (pre-project) or before the
last payment (post-project); more recent information may prove the indicator if dated before the application and
supported by balance sheets certified by a statutory auditor. -/
def suprimentosIntegrados (m : Momento) (antesDoContrato antesDoUltimoPagamento : Bool) : Bool :=
  match m with
  | .preProjeto => antesDoContrato
  | .posProjeto => antesDoUltimoPagamento

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 6 n.º 2 of the regulation: the indicator may be
shown by more recent information, dated before the application, with balance sheets and results certified by a statutory
auditor. -/
def informacaoMaisRecenteAceite (dataInformacao dataPedido : Date) (certificadaPorROC : Bool) : Bool :=
  decide (dataInformacao < dataPedido) && certificadaPorROC

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 6 n.º 4 of the regulation: in a merger by
concentration or split-merger the autonomy test does not apply to beneficiaries with no activity up to the application,
provided they bear at least 25 % of the total investment cost with equity (exact: `own * 100 ≥ 25 * total`). -/
def dispensaAutonomia (fusaoOuCisaoFusao semAtividade : Bool) (capitaisProprios custoTotal : Cents) : Bool :=
  fusaoOuCisaoFusao && semAtividade && decide (25 * custoTotal ≤ capitaisProprios * 100)

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 7 n.º 1 g) of the regulation: the reference
rate for updating the VAL is the ECB REFI rate in force at the opening date of the tender, the start of the period or the
date of the application, according to the modality. -/
def dataReferenciaREFI (m : Modalidade) (abertura inicioPeriodo apresentacao : Date) : Date :=
  match m with
  | .concurso => abertura
  | .periodoDefinido => inicioPeriodo
  | .periodoContinuo => apresentacao

/-- Source: Portaria 814/2010 [corpo] art. 21 (vigor 1900-01-01). Article 15 n.º 4, 5 of the regulation: the technical
secretariat assesses the uniform application of the criteria (territorial cohesion, budget of the notice); the decision
by the manager after hearing the committee is communicated by the DRAP within 35 working days of receiving the opinion. -/
def decisaoComunicadaNoPrazo (ouvidaComissao uniformidadeAvaliada : Bool) (diasUteis : Nat) : Bool :=
  ouvidaComissao && uniformidadeAvaliada && decide (diasUteis ≤ 35)

/-! ### Art. 22: regulation of action 1.4.1 -/

/-- Source: Portaria 814/2010 [corpo] art. 22 (vigor 1900-01-01). Article 4 of the regulation: natural or legal persons,
public or private, who carry on agricultural activity may benefit from the support. -/
def beneficiarioQualidade (exerceAtividadeAgricola : Bool) : Bool := exerceAtividadeAgricola

/-- Band by number of certified products in article 10 n.º 1 b), c) of the regulation. -/
inductive Faixa where
  | tresOuMais
  | umADois
  deriving DecidableEq, Repr

/-- Source: Portaria 814/2010 [corpo] art. 22 (vigor 1900-01-01). Article 10 n.º 1 b), c) of the regulation: three or more
certified products, or one to two certified products (`none`: no certified product). -/
def faixaProdutos (n : Nat) : Option Faixa :=
  if 3 ≤ n then some .tresOuMais else if 1 ≤ n then some .umADois else none

/-- Source: Portaria 814/2010 [corpo] art. 22 (vigor 1900-01-01). Article 11 n.º 3 of the regulation: the OC send the
information to the GPP by 30 January of the year after the one to which the payment request refers. -/
def prazoOC (anoPedido : Nat) : Date := ⟨anoPedido + 1, 1, 30⟩

/-- Source: Portaria 814/2010 [corpo] art. 22 (vigor 1900-01-01). Article 11 n.º 3 of the regulation: the GPP sends it, once
validated, to IFAP, I. P. by the following 15 March. -/
def prazoGPP (anoPedido : Nat) : Date := ⟨anoPedido + 1, 3, 15⟩

/-- Source: Portaria 814/2010 [corpo] art. 22 (vigor 1900-01-01). Article 11 n.º 3 of the regulation: both transmissions
are on time and the GPP forwards only after it has received the OC information. -/
def cadeiaInformacaoNoPrazo (anoPedido : Nat) (enviadoOC enviadoGPP : Date) : Bool :=
  decide (enviadoOC ≤ prazoOC anoPedido) && decide (enviadoOC ≤ enviadoGPP) &&
    decide (enviadoGPP ≤ prazoGPP anoPedido)

/-! ### Art. 23: regulation of action 1.4.2 -/

/-- Source: Portaria 814/2010 [corpo] art. 23 (vigor 1900-01-01). Annex II note (a) of the regulation: the rate applies to
applications submitted in partnership covering at least three products. -/
def parceriaTresProdutos (emParceria : Bool) (produtos : Nat) : Bool := emParceria && decide (3 ≤ produtos)

/-! ### Art. 24: regulation of action 4.3.1 -/

/-- Source: Portaria 814/2010 [corpo] art. 24 (vigor 1900-01-01). Article 8 n.º 1 of the regulation: operations under
subacção 4.3.1.1 last three years (36 months) and start after the date of recognition as an advisory service provider. -/
def operacaoAconselhamentoElegivel (inicio reconhecimento : Date) (duracaoMeses : Nat) (outrasCondicoes : Bool) : Bool :=
  outrasCondicoes && decide (reconhecimento < inicio) && decide (duracaoMeses = 36)

/-- Source: Portaria 814/2010 [corpo] art. 24 (vigor 1900-01-01). Articles 14 n.º 4, 25 n.º 4 of the regulation: the
manager, after hearing the committee, decides and the technical secretariat communicates it within 15 working days of
receiving the opinion. -/
def decisaoAconselhamentoNoPrazo (ouvidaComissao : Bool) (diasUteis : Nat) : Bool :=
  ouvidaComissao && decide (diasUteis ≤ 15)

/-- Source: Portaria 814/2010 [corpo] art. 24 (vigor 1900-01-01). Article 25 n.º 1 and 14 n.º 1 of the regulation: the
technical secretariat issues an opinion on the applications, appraising the eligibility criteria (and, article 14, the
factors, the total eligible cost and the ranking by overall score). -/
def parecerCompleto (apreciouElegibilidade aplicouFatores apurouCustoElegivel hierarquizou : Bool) : Bool :=
  apreciouElegibilidade && aplicouFatores && apurouCustoElegivel && hierarquizou

/-! ### Art. 16, 18, 19: ranking and proposal -/

/-- Source: Portaria 814/2010 [corpo] art. 16, 24 (vigor 1900-01-01). The ranking of applications follows the score of
the overall value of the operation: scores do not increase down the ranking. -/
def hierarquizadoPorPontuacao (pontuacoes : List Int) : Bool :=
  match pontuacoes with
  | [] => true
  | _ :: [] => true
  | a :: b :: rest => decide (b ≤ a) && hierarquizadoPorPontuacao (b :: rest)

/-- Source: Portaria 814/2010 [corpo] art. 16 (vigor 1900-01-01). Article 14 n.º 5 of the regulation: the manager,
having heard the committee, prepares the decision proposal and sends it to the Minister of Agriculture, Rural
Development and Fisheries. -/
def propostaDecisaoValida (elaboradaPeloGestor ouvidaComissao enviadaAoMinistro : Bool) : Bool :=
  elaboradaPeloGestor && ouvidaComissao && enviadaAoMinistro

/-! ### Art. 25: regulation of action 1.1.2 -/

/-- Source: Portaria 814/2010 [corpo] art. 25 (vigor 1900-01-01). Article 10 n.º 2 a) of the regulation: 50 % when the
holding is in a disadvantaged zone (milli-percent: 50000); `none` where the other alíneas (not in the DB text) apply. -/
def taxaZonaDesfavorecida (zonaDesfavorecida : Bool) : Option Rate :=
  if zonaDesfavorecida then some 50000 else none

/-- Source: Portaria 814/2010 [corpo] art. 25 (vigor 1900-01-01). Annex I n.º 1 of the regulation: eligible expenses on
equipment, machinery (not vehicles), small constructions, land improvements and small multi-year plantations count at
market value, so the eligible amount is the lower of cost and market value. -/
def despesaEquipamentoElegivel (eViatura : Bool) (custo valorMercado : Cents) : Cents :=
  if eViatura then 0 else min custo valorMercado

/-! ## Theorems -/

/-- On the closing date itself, without an extension, a pre-application expense is not eligible. -/
theorem despesa_no_encerramento_nao_elegivel (d : DespesaAnterior) (h : d.data = d.encerramentoUltimo)
    (hx : d.alargadaDesde = none) : despesaAnteriorElegivel d = false := by
  cases d with
  | mk data enc conc ext lim =>
    simp only at h hx
    subst h hx
    have hn : ¬ (⟨data.y, data.m, data.d⟩ : Date) < data := fun h => Nat.lt_irrefl _ h
    cases data
    simp [despesaAnteriorElegivel, hn]

/-- An expense of an operation concluded before approval is never eligible, whatever the extension. -/
theorem despesa_operacao_concluida_nunca (d : DespesaAnterior) (h : d.concluidaAntesAprovacao = true) :
    despesaAnteriorElegivel d = false := by
  simp [despesaAnteriorElegivel, h]

/-- The extension by the notice can only add eligible expenses (when it stays within the programme). -/
theorem alargamento_so_acrescenta (d : DespesaAnterior) (h : despesaAnteriorElegivel {d with alargadaDesde := none} = true) :
    despesaAnteriorElegivel d = true := by
  cases d with
  | mk data enc conc ext lim =>
    cases ext <;> simp_all [despesaAnteriorElegivel]

/-- Cliff of the notice period: 9 days is too short, 10 is enough. -/
theorem abertura_dez_dias (m : Modalidade) :
    aberturaValida ⟨m, true, 9⟩ = false ∧ aberturaValida ⟨m, true, 10⟩ = true := by
  simp [aberturaValida]

/-- The 5 000 EUR minimum is a cliff: one cent less fails, and the test is monotone. -/
theorem custo_minimo_cliff : custoMinimoElegivel 499999 = false ∧ custoMinimoElegivel 500000 = true := by
  decide

theorem custo_minimo_monotono (a b : Int) (h : a ≤ b) (ha : custoMinimoElegivel a = true) :
    custoMinimoElegivel b = true := by
  unfold custoMinimoElegivel at *
  simp only [decide_eq_true_eq] at *
  exact Int.le_trans ha h

/-- The guarantee of 110 % always exceeds the advance (when positive). -/
theorem caucao_excede_adiantamento (c a : Int) (h : adiantamentoValido true a c = true) (ha : 0 < a) : a < c := by
  simp only [adiantamentoValido, Bool.true_and, decide_eq_true_eq] at h
  have h' : c * 100 = a * 110 := h
  omega

/-- Not a finding: the guarantee of exactly 110 % exists in whole cents only for advances that are
multiples of 10 cents, as with any percentage; in the others it is rounded. -/
theorem reforco_caucao_exata (a : Int) (h : ∃ c : Int, adiantamentoValido true a c = true) : a % 10 = 0 := by
  obtain ⟨c, hc⟩ := h
  simp only [adiantamentoValido, Bool.true_and, decide_eq_true_eq] at hc
  have h' : c * 100 = a * 110 := hc
  omega

/-- The forest road cannot stand alone: with no other eligible expense nothing is eligible for the road. -/
theorem via_nao_isolada (naRede : Bool) (v : Int) (hv : 0 < v) :
    viaFlorestalElegivel naRede v 0 = false := by
  simp only [viaFlorestalElegivel, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right
  intro h
  have h' : v * 100 ≤ 0 * 40 := h
  omega

/-- The 40 % cap is exact: 40 on 100 passes, 41 on 100 does not. -/
theorem via_teto_40 : viaFlorestalElegivel true 40 100 = true ∧ viaFlorestalElegivel true 41 100 = false := by
  decide

/-- Not a finding but a clear rule: public entities never get VAT as eligible under the
full-eligibility rule, and always fall in the non-eligible rule. -/
theorem iva_publica_nunca (s : SituacaoIVA) (h : s.entidadePublica = true) :
    ivaTotalmenteElegivel s = false ∧ ivaNaoElegivel s = true := by
  simp [ivaTotalmenteElegivel, ivaNaoElegivel, h]

/-- Finding that depends on the reading: if one private entity can be under article 9 and article 53
of the CIVA, with a certificate, its VAT is fully eligible and not eligible. No defect if those
regimes exclude each other. -/
theorem iva_regras_sobrepoem :
    ∃ s : SituacaoIVA, ivaTotalmenteElegivel s = true ∧ ivaNaoElegivel s = true :=
  ⟨⟨false, true, false, true, true⟩, by decide, by decide⟩

/-- Without a certificate VAT is never fully eligible. -/
theorem iva_sem_certidao (s : SituacaoIVA) (h : s.certidaoFinancas = false) : ivaTotalmenteElegivel s = false := by
  simp [ivaTotalmenteElegivel, h]

/-- The combined ceiling implies the per-subacção one: the combined reading is the stricter. -/
theorem teto_conjunto_mais_estrito (a b : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) (h : tetoConjunto a b = true) :
    tetoPorSubaccao a b = true := by
  simp only [tetoConjunto, tetoPorSubaccao, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  have h' : a + b ≤ 100000000 := h
  constructor
  · show a ≤ 100000000
    omega
  · show b ≤ 100000000
    omega

/-- Finding that depends on the reading: the two readings of the annex IV ceiling differ, for
example with 600 000 EUR under each subacção. No defect if the ceiling is one for the two subacções
together. -/
theorem leituras_do_teto_diferem :
    tetoPorSubaccao 60000000 60000000 = true ∧ tetoConjunto 60000000 60000000 = false := by
  decide

/-- Financial autonomy: a company at 22 % passes before the project and fails after it (cliff between 20 % and 25 %). -/
theorem autonomia_pre_pos : autonomiaFinanceiraOk .preProjeto 22000 = true ∧
    autonomiaFinanceiraOk .posProjeto 22000 = false := by decide

/-- The post-project requirement is stricter than the pre-project one. -/
theorem autonomia_pos_implica_pre (af : Int) (h : autonomiaFinanceiraOk .posProjeto af = true) :
    autonomiaFinanceiraOk .preProjeto af = true := by
  simp only [autonomiaFinanceiraOk, decide_eq_true_eq] at h ⊢
  have h' : 25000 ≤ af := h
  show 20000 ≤ af
  omega

/-- The product bands cover every positive number of certified products, without overlap. -/
theorem faixas_completas (n : Nat) (h : 1 ≤ n) : ∃ f, faixaProdutos n = some f := by
  unfold faixaProdutos
  split <;> (try split) <;> simp_all <;> omega

/-- The GPP deadline falls after the OC deadline, for every year. -/
theorem prazo_oc_antes_gpp (y : Nat) : prazoOC y < prazoGPP y := by
  show (prazoOC y).key < (prazoGPP y).key
  show (y + 1) * 10000 + 1 * 100 + 30 < (y + 1) * 10000 + 3 * 100 + 15
  omega

/-- A control window of 24 months after a final payment of 2020-02-29 ends on 2022-02-28 (day moved back). -/
theorem controlo_fim_bissexto : addMonths ⟨2020, 2, 29⟩ 24 = ⟨2022, 2, 28⟩ := by decide

/-- Control continues until the end of the 24 months and stops the next day. -/
theorem controlo_termina : sujeitoAControlo ⟨2019, 1, 1⟩ (some ⟨2020, 6, 15⟩) ⟨2022, 6, 15⟩ = true ∧
    sujeitoAControlo ⟨2019, 1, 1⟩ (some ⟨2020, 6, 15⟩) ⟨2022, 6, 16⟩ = false := by decide

/-- A post-fire stabilisation done 12 months after the fire is on time; one day later is not. -/
theorem prazo_pos_incendio :
    condicoes232 .estabilizacaoEmergenciaPosIncendio false 0 true ⟨2024, 7, 10⟩ ⟨2025, 7, 10⟩ 500000 true = true ∧
    condicoes232 .estabilizacaoEmergenciaPosIncendio false 0 true ⟨2024, 7, 10⟩ ⟨2025, 7, 11⟩ 500000 true = false := by
  decide

/-- An afforestation operation without a forest plan of at least 5 ha fails, while post-fire stabilisation does not need one. -/
theorem pgf_excecao :
    condicoes232 .florestacaoTerrasNaoAgricolas true 49999 false ⟨2024, 1, 1⟩ ⟨2024, 1, 1⟩ 500000 true = false ∧
    condicoes232 .reabilitacaoHabitatsClassificados false 0 false ⟨2024, 1, 1⟩ ⟨2024, 1, 1⟩ 500000 true = true := by
  decide

/-- Re-admission needs budget: with none, no approved-later application is valid. -/
theorem readmissao_sem_orcamento (p : Pedido) (h : p.aprovadoPosteriormente = true) :
    readmissaoValida false [p] = false := by
  simp [readmissaoValida, h]

/-- A better-ranked re-admissible application cannot be skipped in favour of a worse one. -/
theorem readmissao_respeita_ordem :
    readmissaoValida true [⟨true, true, 1, false⟩, ⟨true, true, 2, true⟩] = false ∧
    readmissaoValida true [⟨true, true, 1, true⟩, ⟨true, true, 2, false⟩] = true := by
  decide

/-- The ranking test accepts ties and rejects an increase. -/
theorem hierarquia_exemplos : hierarquizadoPorPontuacao [9, 7, 7, 3] = true ∧
    hierarquizadoPorPontuacao [9, 7, 8] = false := by decide

/-- Accounting: organised accounting satisfies a simplified requirement but not the other way round. -/
theorem contabilidade_ordem : contabilidadeConforme .simplificada (some .organizada) = true ∧
    contabilidadeConforme .organizada (some .simplificada) = false ∧
    contabilidadeConforme .simplificada none = false := by decide

end Law.Acts.Portaria_814_2010.P002
