import Law.Common
import Law.Prazos.Counting

/-!
# Decreto-Lei n.º 137/2014 (Portugal 2020 governance), batch 001

## Validity
The act is not revoked, and DL 5/2023 art. 73 a) makes it subsidiary to the rules of Portugal 2030.
But DL 5/2023 replaces the bodies of arts. 10, 19, 31 and 33, and the DB does not mark it in those
articles:
* DL 5/2023 art. 72 n.º 1, since 2023-01-26 (art. 74): "A CIC Portugal 2030 assume as competências
  da comissão interministerial de coordenação do Acordo de Parceria - CIC Portugal 2020."
* DL 5/2023 art. 72 n.os 2 and 3: the managing authorities of the mainland programmes, of the PDR
  2020, of the PRORURAL+ and of the PRODERAM 2020 are extinguished "nas condições previstas nos
  números seguintes", and the authorities of Portugal 2030 and of the PEPAC take over their powers,
  as they do those of the Mar 2020. For the mainland the date is not 2023-01-26: a despacho fixes it
  for each authority (n.os 4 and 5). Those of the autonomous regions follow the terms "a estabelecer
  pelos competentes membros dos respetivos governos regionais" (n.º 12). None of these acts is in
  the articles read here.

## Formalized (ctx `corpo`)
arts. 2 (f, p), 10 (n.º 2 p), 19, 20, 31 (n.º 1 m), 33 (n.º 1 b), 48, 56 (b), 58 (a), 65, 66, 68, 71, 80.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Rate`). Periods in dias úteis are `Nat` counts
  already made: they always end on a dia útil. The periods in months of arts. 48, 56 b), 58 a) and
  80 n.º 3 run between dates (Código Civil art. 279 c)); `planoAberturaValido`, `planoPDRValido` and
  `planoMarValido` take the number of months the plan covers.
* Arts. 56 b), 58 a) and 80 n.º 3 set a term for an act, so an end on a Sunday or holiday moves to
  the next open day (Código Civil art. 279 e)); an act before the start of the period is in time.
  The Código Civil is chosen because its art. 296 covers every period fixed by law «na falta de
  disposição especial em contrário». The other reading takes the CPA, which art. 84 d) makes
  subsidiary: an end on a Saturday would move too (DL 4/2015, art. 87 f)).
* The 6 % of arts. 2 p), 65 n.º 10 and 66 n.º 9 are rounded down to the cent (the act does not say
  how).
* Art. 2 f) "financiamento público" = custo total elegível aprovado minus contribuição privada minus own revenue of
  the project (the text says "deduzido do montante da contribuição privada ... e das receitas próprias dos projetos,
  quando existam"); it is truncated at zero. Art. 2 p) gives the 6 % performance reserve (rate 6000).
* Art. 10 n.º 2 p): "superior a 25 milhões de euros" is strict (> 2 500 000 000 cents).
* Art. 19 n.º 4: a contrary vote of the president/gestor makes the deliberation adoptable only in a new meeting held
  within 60 dias úteis, if the new vote approves it; the days and the result are inputs. n.º 11 b):
  the deemed concordance applies to a mandatory non-binding parecer not issued in time and "salvo
  disposição legal expressa em contrário" is an input.
* Art. 20 n.º 2 b): the contract deadline may exceed the general-regime deadline by at most 20 %
  (`contract * 100 ≤ regime * 120`). n.º 3: dismissal ground arises on breach of b) or c); the exception "salvo se,
  mediante decisão fundamentada, forem mantidos" is an input.
* Art. 48: the framework agreement lasts four years, up to the corresponding day. That is a
  duration, so its end does not move to an open day; the pre-qualification procedure is a list of
  Bool conditions.
* Art. 68 n.º 7: the limit is read as a cap on the total transferable to the Conta PO (availability may be raised up
  to certified-but-unreimbursed expenditure plus one average month of financial programming), or any higher value in
  exceptional situations.
* Art. 71 n.º 3: the cap is a percentage of the programmed amount, with floor division in cents (the statute does not
  say how to round); it covers FSE (85 %), FEDER and FC (95 %) only. n.º 7: the suspended amount during a phased
  repayment plan is the debt times the share of the plan still unpaid (floor division).
* Art. 80 n.º 3: "nos três meses seguintes à data da assinatura" ends on the corresponding day of
  the third month, and is read as setting only that end: publicity before the signature is
  accepted. In the other reading the window starts at the signature, and earlier publicity does
  not count.

## Findings
None claimed.

## Left out
Statements of competence, composition, purpose or procedure without a decidable condition: arts. 2
(other definitions), 10 (other competences), 19 n.os 1 to 3, 8 to 10 and 11 a), 20 n.os 1 and 2 a)
and d), 31, 33, 56 and 58 (other competences), 48 n.º 2, 65 n.os 1, 2, 5 to 7 and 11, 66 n.os 1 to
6 and 8, 68 n.os 1 to 4 and 8, 71 n.os 1, 2, 5 and 6, and 80 n.º 2. Arts. 31 n.º 2 and 33 n.º 2
(opening of candidaturas outside the plan) repeat for the PDR 2020 and the Mar 2020 the rule of
art. 19 n.º 6 (`aberturaForaDoPlanoPermitida`).
-/

namespace Law.Acts.DL_137_2014.P001

open Law (Cents Rate Date)
open Law.Prazos (Cal pt ccOpen roll addMonths)

/-! ## Art. 2 — Definições -/

/-- Source: DL 137/2014 [corpo] art. 2 f) (vigor 1900-01-01). Financiamento público = approved eligible cost minus
private contribution minus project own revenue (truncated at zero). -/
def financiamentoPublico (custoTotalElegivel contribuicaoPrivada receitasProprias : Cents) : Cents :=
  max 0 (custoTotalElegivel - contribuicaoPrivada - receitasProprias)

/-- Source: DL 137/2014 [corpo] art. 2 p) (vigor 1900-01-01). Reserva de desempenho rate: 6 % of the resources, in
milli-percent. -/
def reservaDesempenhoRate : Rate := (6000 : Int)

/-- Source: DL 137/2014 [corpo] art. 2 p) (vigor 1900-01-01). Amount of the performance reserve out of the resources
of the funds (cents). -/
def reservaDesempenho (recursos : Cents) : Cents := recursos * reservaDesempenhoRate / 100000

/-! ## Art. 10 — CIC Portugal 2020 -/

/-- Source: DL 137/2014 [corpo] art. 10 n.º 2 p) (vigor 2019-08-30). Approval decisions of an autoridade de gestão are
homologated by the CIC when the total eligible cost exceeds 25 million euros, except decisions of the PO and PDR of the
autonomous regions. Only alínea p): by alínea d) the CIC may subject other types of operation to
homologation, so `false` does not mean that none is needed. -/
def needsCICHomologation (custoTotalElegivel : Cents) (regiaoAutonoma : Bool) : Bool :=
  decide (custoTotalElegivel > 2500000000) && !regiaoAutonoma

/-! ## Art. 19 — Autoridades de gestão -/

/-- Source: DL 137/2014 [corpo] art. 19 n.º 4 (vigor 2026-02-18). The vote in the new meeting. -/
structure NovaVotacao where
  /-- dias úteis from the first meeting to the new one -/
  diasUteis : Nat
  /-- the new vote approves the deliberation -/
  aprovada : Bool

/-- Source: DL 137/2014 [corpo] art. 19 n.º 4 (vigor 2026-02-18). If the president or gestor votes
against the majority, the deliberation is adopted only by a vote in a new meeting held within 60
dias úteis. `votoContrario` and `aprovada` are of the first meeting, `nova` is the new one, if
held. -/
def deliberacaoAdotada (votoContrario aprovada : Bool) (nova : Option NovaVotacao) : Bool :=
  if votoContrario then
    match nova with
    | some n => decide (n.diasUteis ≤ 60) && n.aprovada
    | none => false
  else aprovada

/-- Source: DL 137/2014 [corpo] art. 19 n.º 5 (vigor 2026-02-18). The plano de abertura de candidaturas covers a period
never shorter than 12 months. -/
def planoAberturaValido (meses : Nat) : Bool := decide (12 ≤ meses)

/-- Source: DL 137/2014 [corpo] art. 19 n.º 5 e 6 (vigor 2026-02-18). Opening of candidaturas outside the plan is
allowed only in the exceptional situations of n.º 6 (catástrofe, calamidade, ocorrências extremas, facto excecional e
imprevisível, não imputável às entidades de gestão, atendível). -/
def aberturaForaDoPlanoPermitida (situacaoExcecionalAtendivel : Bool) : Bool := situacaoExcecionalAtendivel

/-- Source: DL 137/2014 [corpo] art. 19 n.º 7 (vigor 2026-02-18). No administrative appeal lies from acts of the
autoridade de gestão. -/
def recursoAdministrativoAdmitido : Bool := false

/-- Source: DL 137/2014 [corpo] art. 19 n.º 11 b) (vigor 2026-02-18). The gestor de procedimento declares concordance
when a mandatory non-binding parecer is not issued within the legal deadline, unless the law expressly provides
otherwise. -/
def concordanciaPresumida (parecerObrigatorioNaoVinculativo prazoDecorrido parecerEmitido disposicaoContraria : Bool) :
    Bool :=
  parecerObrigatorioNaoVinculativo && prazoDecorrido && !parecerEmitido && !disposicaoContraria

/-- Source: DL 137/2014 [corpo] art. 19 n.º 11 c) (vigor 2026-02-18). For a missing mandatory binding parecer, the
gestor interpela the competent organ within 10 dias úteis after the deadline, fixing a new deadline of at most 20 dias
úteis. -/
def interpelacaoValida (diasAposPrazo novoPrazo : Nat) : Bool :=
  decide (diasAposPrazo ≤ 10) && decide (novoPrazo ≤ 20)

/-! ## Art. 20 — Contratos de desempenho -/

/-- Source: DL 137/2014 [corpo] art. 20 n.º 2 b) (vigor 1900-01-01). The maximum deadlines in the performance contract
may not exceed those of the general regime by more than 20 % (annually). -/
def prazoContratualAdmissivel (prazoRegime prazoContrato : Nat) : Bool :=
  decide (prazoContrato * 100 ≤ prazoRegime * 120)

/-- Source: DL 137/2014 [corpo] art. 20 n.º 3 (vigor 1900-01-01). Breach of n.º 2 b) or c) is ground for immediate
dismissal of the comissão diretiva members, unless, by reasoned decision, they are kept. -/
def exoneracaoImediata (incumpriuPrazos incumpriuTaxaErro mantidosPorDecisaoFundamentada : Bool) : Bool :=
  (incumpriuPrazos || incumpriuTaxaErro) && !mantidosPorDecisaoFundamentada

/-! ## Arts. 31 e 33 — Planos de abertura (PDR e Mar 2020) -/

/-- Source: DL 137/2014 [corpo] art. 31 n.º 1 m) (vigor 1900-01-01). The PDR plano de abertura de candidaturas covers
not less than 12 months. -/
def planoPDRValido (meses : Nat) : Bool := decide (12 ≤ meses)

/-- Source: DL 137/2014 [corpo] art. 33 n.º 1 b) (vigor 1900-01-01). The Mar 2020 plano de abertura de candidaturas
covers never less than 12 months. -/
def planoMarValido (meses : Nat) : Bool := decide (12 ≤ meses)

/-! ## Art. 48 — Auditoria externa -/

/-- Source: DL 137/2014 [corpo] art. 48 n.º 1 (vigor 1900-01-01). The framework agreement with auditors is concluded
after a concurso limitado por prévia qualificação, published in the JOUE, run by the autoridade de auditoria. -/
def acordoQuadroRegular (concursoLimitadoPrevQualif publicadoJOUE porAutoridadeAuditoria : Bool) : Bool :=
  concursoLimitadoPrevQualif && publicadoJOUE && porAutoridadeAuditoria

/-- Source: DL 137/2014 [corpo] art. 48 n.º 1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01). The framework agreement is valid for four years. -/
def acordoQuadroVigente (celebracao dia : Date) : Bool :=
  decide (celebracao ≤ dia ∧ dia ≤ addMonths celebracao 48)

/-- An agreement of 2015-01-10 is valid up to 2019-01-10. -/
theorem acordo_quadro_fronteira :
    acordoQuadroVigente ⟨2015, 1, 10⟩ ⟨2019, 1, 10⟩ = true ∧
    acordoQuadroVigente ⟨2015, 1, 10⟩ ⟨2019, 1, 11⟩ = false ∧
    acordoQuadroVigente ⟨2015, 1, 10⟩ ⟨2019, 2, 5⟩ = false := by
  decide

/-! ## Art. 56 e 58 — Comissões de acompanhamento -/

/-- Source: DL 47344/1966 [anexo] art. 279 c) and e) (vigor 1900-01-01). Last day for an act due
within `k` months of the date `t`. -/
def fimMeses (C : Cal) (t : Date) (k : Nat) : Nat := roll (ccOpen C) (addMonths t k).toDays

/-- Source: DL 137/2014 [corpo] art. 56 b) (vigor 1900-01-01). The FEADER comissão de acompanhamento
issues its parecer on the selection criteria within four months of the approval decision of the
programme. -/
def pareceCriteriosFEADEROportuno (C : Cal) (aprovacao parecer : Date) : Bool :=
  decide (parecer.toDays ≤ fimMeses C aprovacao 4)

/-- Source: DL 137/2014 [corpo] art. 58 a) (vigor 1900-01-01). The Mar 2020 comissão approves the
selection criteria within six months of the approval of the programme. -/
def criteriosMarAprovadosOportunamente (C : Cal) (aprovacao criterios : Date) : Bool :=
  decide (criterios.toDays ≤ fimMeses C aprovacao 6)

/-- From 2014-12-15, the four months end on Wednesday 2015-04-15 and the six on Monday 2015-06-15.
From 2014-12-10, the six end on a holiday (10 June) and move to the 11th. -/
theorem criterios_fronteira :
    pareceCriteriosFEADEROportuno pt ⟨2014, 12, 15⟩ ⟨2015, 4, 15⟩ = true ∧
    pareceCriteriosFEADEROportuno pt ⟨2014, 12, 15⟩ ⟨2015, 4, 16⟩ = false ∧
    criteriosMarAprovadosOportunamente pt ⟨2014, 12, 15⟩ ⟨2015, 6, 16⟩ = false ∧
    criteriosMarAprovadosOportunamente pt ⟨2014, 12, 10⟩ ⟨2015, 6, 11⟩ = true ∧
    criteriosMarAprovadosOportunamente pt ⟨2014, 12, 10⟩ ⟨2015, 6, 12⟩ = false := by
  decide +kernel

/-! ## Art. 65 — Pactos para o desenvolvimento e coesão territorial -/

/-- Source: DL 137/2014 [corpo] art. 65 n.º 3 (vigor 1900-01-01). The proposal of a pacto includes the five elements a)
to e). -/
structure ConteudoPacto where
  territorio : Bool
  diagnostico : Bool
  estrategia : Bool
  programaAcao : Bool
  modeloGovernacao : Bool

/-- Source: DL 137/2014 [corpo] art. 65 n.º 3 (vigor 1900-01-01). The proposal is complete when every element is
present. -/
def ConteudoPacto.completo (c : ConteudoPacto) : Bool :=
  c.territorio && c.diagnostico && c.estrategia && c.programaAcao && c.modeloGovernacao

/-- Source: DL 137/2014 [corpo] art. 65 n.º 4 (vigor 1900-01-01). The pacto must itemize at least 75 % of the
investments to be made (amounts in cents). -/
def pactoDiscriminaSuficiente (discriminado total : Cents) : Bool := decide (discriminado * 100 ≥ 75 * total)

/-- Source: DL 137/2014 [corpo] art. 65 n.º 8 (vigor 1900-01-01). Approval of operations and validation of expenses
cannot be delegated within a pacto. -/
inductive Competencia | aprovarOperacoes | validarDespesas | outra
  deriving DecidableEq, Repr

/-- Source: DL 137/2014 [corpo] art. 65 n.º 8 (vigor 1900-01-01). Delegability of a competence within a pacto. -/
def delegavelNoPacto : Competencia → Bool
  | .aprovarOperacoes | .validarDespesas => false
  | .outra => true

/-- Source: DL 137/2014 [corpo] art. 65 n.º 9 (vigor 1900-01-01). Municipal operations in a territory with an approved
pacto access funding exclusively through the pacto, for the typologies it covers. -/
def acessoSoPeloPacto (entidadeMunicipal territorioComPacto tipologiaAbrangida : Bool) : Bool :=
  entidadeMunicipal && territorioComPacto && tipologiaAbrangida

/-- Source: DL 137/2014 [corpo] art. 65 n.º 10 (vigor 1900-01-01). On failure of the 2019 performance evaluation
(reference 31 December 2018), 6 % of the amounts initially allocated to the ITI are reallocated to better-performing ITI.
-/
def reafetacaoITI (verbaInicial : Cents) (incumpriu : Bool) : Cents :=
  if incumpriu then verbaInicial * 6000 / 100000 else 0

/-! ## Art. 66 — DLBC -/

/-- Source: DL 137/2014 [corpo] art. 66 n.º 7 (vigor 1900-01-01). The EDL document includes, mandatorily, the five
elements a) to e). -/
def edlCompleta (territorio diagnostico estrategia programa governacao : Bool) : Bool :=
  territorio && diagnostico && estrategia && programa && governacao

/-- Source: DL 137/2014 [corpo] art. 66 n.º 9 (vigor 1900-01-01). On failure of the 2019 performance evaluation
(reference 31 December 2018), 6 % of the amounts initially allocated are reallocated. -/
def reafetacaoDLBC (verbaInicial : Cents) (incumpriu : Bool) : Cents :=
  if incumpriu then verbaInicial * 6000 / 100000 else 0

/-! ## Art. 68 — Circuitos financeiros -/

/-- Source: DL 137/2014 [corpo] art. 68 n.º 5 e 6 (vigor 1900-01-01). Ordinarily the Agência
transfers to the Conta PO no more than the treasury availability, i.e. the European contributions
received for the PO. `montante` is the total: what was already transferred to the Conta PO plus the
new transfer. -/
def transferenciaOrdinariaAdmissivel (montante contribuicoesRecebidas : Cents) : Bool :=
  decide (montante ≤ contribuicoesRecebidas)

/-- Source: DL 137/2014 [corpo] art. 68 n.º 7 (vigor 1900-01-01). Ceiling for exceeding the availability: expenditure
already presented to the Commission in certification (even if unreimbursed) plus one average month of financial
programming. -/
def limiteExcesso (despesaCertificada mesMedioProgramacao : Cents) : Cents := despesaCertificada + mesMedioProgramacao

/-- Source: DL 137/2014 [corpo] art. 68 n.º 7 (vigor 1900-01-01). A transfer above the availability is allowed when
justified by the autoridade de gestão, decided by the Agência, funds suffice in the Contas Fundo, and the total is within
the ceiling, or exceptionally above it (metas financeiras, risk to reimbursements). -/
def transferenciaExcedentariaAdmissivel (montante despesaCertificada mesMedio : Cents)
    (justificada decidida fundosSuficientes situacaoExcecional : Bool) : Bool :=
  justificada && decidida && fundosSuficientes &&
    (decide (montante ≤ limiteExcesso despesaCertificada mesMedio) || situacaoExcecional)

/-! ## Art. 71 — Pagamentos aos beneficiários -/

/-- Funds of the cohesion policy with a payment ceiling under art. 71 n.º 3. -/
inductive Fundo | fse | feder | fc
  deriving DecidableEq, Repr

/-- Source: DL 137/2014 [corpo] art. 71 n.º 3 (vigor 2019-08-30). Ceiling of adiantamentos and reembolsos as a
percentage of the programmed amount: 85 % FSE, 95 % FEDER and FC (milli-percent). -/
def tetoRate : Fundo → Rate
  | .fse => (85000 : Int)
  | .feder | .fc => (95000 : Int)

/-- Source: DL 137/2014 [corpo] art. 71 n.º 3 (vigor 2019-08-30). Maximum of adiantamentos plus reembolsos to date. -/
def tetoPagamentos (f : Fundo) (montanteProgramado : Cents) : Cents := montanteProgramado * tetoRate f / 100000

/-- Source: DL 137/2014 [corpo] art. 71 n.º 3 (vigor 2019-08-30). Balance withheld until the final report (15 % FSE,
5 % FEDER and FC). -/
def saldoRetido (f : Fundo) (montanteProgramado : Cents) : Cents := montanteProgramado - tetoPagamentos f montanteProgramado

/-- Source: DL 137/2014 [corpo] art. 71 n.º 3 (vigor 2019-08-30). Payments to date are admissible if within the
ceiling; the balance may be requested after the final report and confirmation of execution. -/
def pagamentoAdmissivel (f : Fundo) (programado jaPago novo : Cents) (relatorioFinalEExecucaoConfirmada : Bool) : Bool :=
  decide (jaPago + novo ≤ tetoPagamentos f programado) ||
    (relatorioFinalEExecucaoConfirmada && decide (jaPago + novo ≤ programado))

/-- Source: DL 137/2014 [corpo] art. 71 n.º 4 (vigor 2019-08-30). The Agência must execute the payment request of an
autoridade de gestão within six dias úteis if all conditions a) to f) hold. -/
structure CondicoesPagamento where
  disponibilidadeTesouraria : Bool
  informacaoSuficiente : Bool
  situacaoContributivaRegular : Bool
  semSuspensao : Bool
  planosReembolsoCumpridos : Bool
  regularidadeDespesa : Bool

/-- Source: DL 137/2014 [corpo] art. 71 n.º 4 (vigor 2019-08-30). All six conditions hold. -/
def CondicoesPagamento.todas (c : CondicoesPagamento) : Bool :=
  c.disponibilidadeTesouraria && c.informacaoSuficiente && c.situacaoContributivaRegular && c.semSuspensao &&
    c.planosReembolsoCumpridos && c.regularidadeDespesa

/-- Source: DL 137/2014 [corpo] art. 71 n.º 4 (vigor 2019-08-30). The payment request is satisfied within six dias
úteis when the conditions hold. -/
def pagamentoExecutadoNoPrazo (c : CondicoesPagamento) (diasUteis : Nat) : Bool :=
  !c.todas || decide (diasUteis ≤ 6)

/-- Source: DL 137/2014 [corpo] art. 71 n.º 7 (vigor 2019-08-30). During recovery, payments to the debtor beneficiary
are suspended for the debt amount; with an approved phased plan, the suspended amount falls in exact proportion to
compliance with the plan (floor division). -/
def montanteSuspenso (divida : Cents) (planoTotal planoCumprido : Nat) (temPlano : Bool) : Cents :=
  if temPlano ∧ 0 < planoTotal then divida * (planoTotal - planoCumprido : Nat) / planoTotal else divida

/-! ## Art. 80 — Publicidade -/

/-- Source: DL 137/2014 [corpo] art. 80 n.º 1 (vigor 1900-01-01). Every approved operation, except technical
assistance, is published in one of the two local or regional papers of greatest circulation (alternating) and in a
national paper. -/
def publicitacaoCompleta (assistenciaTecnica jornalLocal jornalNacional : Bool) : Bool :=
  assistenciaTecnica || (jornalLocal && jornalNacional)

/-- Source: DL 137/2014 [corpo] art. 80 n.º 3 (vigor 1900-01-01). The autoridade de gestão ensures
the publicity within three months of the signature of the termo de aceitação or of the contract.
`publicacao` is `none` while there is none; one before the signature counts (see the header). -/
def publicitacaoNoPrazo (C : Cal) (assistenciaTecnica : Bool) (assinatura : Date)
    (publicacao : Option Date) : Bool :=
  assistenciaTecnica || publicacao.any (fun p => decide (p.toDays ≤ fimMeses C assinatura 3))

/-- Signed on 2026-01-15: in time up to Wednesday 2026-04-15, and not on 2026-05-10. -/
theorem publicitacao_fronteira :
    publicitacaoNoPrazo pt false ⟨2026, 1, 15⟩ (some ⟨2026, 4, 15⟩) = true ∧
    publicitacaoNoPrazo pt false ⟨2026, 1, 15⟩ (some ⟨2026, 4, 16⟩) = false ∧
    publicitacaoNoPrazo pt false ⟨2026, 1, 15⟩ (some ⟨2026, 5, 10⟩) = false ∧
    publicitacaoNoPrazo pt false ⟨2026, 1, 15⟩ none = false := by
  decide +kernel

/-! ## Theorems -/

/-- The 6 % of art. 65 n.º 10 and art. 66 n.º 9 equals the performance reserve of art. 2 p). -/
theorem reafetacao_eq_reserva (v : Cents) :
    reafetacaoITI v true = reservaDesempenho v ∧ reafetacaoDLBC v true = reservaDesempenho v := by
  simp [reafetacaoITI, reafetacaoDLBC, reservaDesempenho, reservaDesempenhoRate]

/-- The balance withheld is 15 % for FSE and 5 % for the other funds, as the text states. -/
theorem saldo_retido_percent (p : Int) (h : p % 100 = 0) :
    saldoRetido .fse p = p * 15 / 100 ∧ saldoRetido .feder p = p * 5 / 100 := by
  have a : ∀ q : Int, q % 100 = 0 → q - q * 85000 / 100000 = q * 15 / 100 := by intro q hq; omega
  have b : ∀ q : Int, q % 100 = 0 → q - q * 95000 / 100000 = q * 5 / 100 := by intro q hq; omega
  exact ⟨a p h, b p h⟩

/-- Payments never exceed the programmed amount through the ordinary ceiling. -/
theorem teto_le_programado (f : Fundo) (p : Cents) (h : 0 ≤ p) : tetoPagamentos f p ≤ p := by
  have a : ∀ q : Int, 0 ≤ q → q * 85000 / 100000 ≤ q := by intro q hq; omega
  have b : ∀ q : Int, 0 ≤ q → q * 95000 / 100000 ≤ q := by intro q hq; omega
  cases f
  · exact a p h
  · exact b p h
  · exact b p h

/-- The suspended amount never exceeds the debt. -/
theorem suspenso_le_divida (d : Cents) (t c : Nat) (b : Bool) (hd : 0 ≤ d) : montanteSuspenso d t c b ≤ d := by
  unfold montanteSuspenso
  split
  · rename_i h
    have h0 : 0 < (t : Int) := by exact_mod_cast h.2
    have : d * ((t - c : Nat) : Int) ≤ d * t := by
      apply Int.mul_le_mul_of_nonneg_left _ hd
      exact_mod_cast Nat.sub_le t c
    rw [Int.ediv_le_iff_le_mul h0]
    exact Int.lt_of_le_of_lt this (by omega)
  · exact Int.le_refl d

/-- With a plan fully complied with, nothing remains suspended. -/
theorem suspenso_plano_cumprido (d : Cents) (t : Nat) (h : 0 < t) : montanteSuspenso d t t true = 0 := by
  simp [montanteSuspenso, h]

/-- A deliberation after a contrary vote is never adopted in the first meeting. -/
theorem voto_contrario_exige_nova_reuniao (v : Bool) :
    deliberacaoAdotada true v none = false := rfl

/-- After a contrary vote, a proposal rejected in the new meeting is not adopted, even with a
majority in the first one. -/
theorem nova_reuniao_tem_de_aprovar (v : Bool) (d : Nat) :
    deliberacaoAdotada true v (some ⟨d, false⟩) = false := by
  simp [deliberacaoAdotada]

example : deliberacaoAdotada true true (some ⟨10, false⟩) = false ∧
    deliberacaoAdotada true true (some ⟨10, true⟩) = true ∧
    deliberacaoAdotada true true (some ⟨61, true⟩) = false := by decide

/-- A deadline of 120 % of the regime is admissible, 121 % is not (art. 20 n.º 2 b)). -/
theorem prazo_120 : prazoContratualAdmissivel 100 120 = true ∧ prazoContratualAdmissivel 100 121 = false := by decide

/-- An interpelation always leaves at most 10 + 20 dias úteis to get the missing binding parecer. -/
theorem interpelacao_limites (a b : Nat) (h : interpelacaoValida a b = true) : a + b ≤ 30 := by
  simp [interpelacaoValida] at h
  omega

end Law.Acts.DL_137_2014.P001
