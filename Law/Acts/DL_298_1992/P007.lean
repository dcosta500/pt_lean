import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# RGICSF (DL 298/1992), Título VIII, Capítulo III: sale of business, bridge institution, asset vehicle, bail-in clause

## Articles formalized
145-K (notifications and joint decision before write-down or conversion), 145-N (sale of business), 145-O (transfer to a
bridge institution), 145-P (bridge institution: formation, duration), 145-Q (its assets and funding), 145-T (asset
management vehicle), 145-X (contractual recognition of bail-in).

## Modelling choices and readings
* Periods: art. 12-A n.º 1 (vigor 2022-12-10) says «Salvo norma especial em contrário, os prazos
  estabelecidos no presente diploma são contínuos, sem prejuízo do disposto no número seguinte».
  So the 24 hours of 145-K run through weekends and holidays, and the months of 145-N and 145-O and
  the years of 145-P by calendar date. Art. 12-A n.ºs 2 and 3 interrupt only the periods «de 30 dias
  ou de um mês» for the exercise of powers of the Banco de Portugal; there are none here.
* Dates are `Law.Date`; periods in months or years end as in art. 279 c) of the Código Civil (`addMonths`, `addYears`,
  reused from `Law.Civil.GeralObrigacoes`). The 24 hours of 145-K are counted on an hour scale (`Nat`). Money is `Cents`.
* 145-K n.º 1: both groups of instruments (those that count for 138-BC and the own-funds instruments recognised on an
  individual and on a consolidated basis) are read as issued by the subsidiary; alínea a) speaks of "a filial em causa".
* Ban on transferring claims of former insiders (145-N n.º 4, 145-Q n.º 3, 145-T n.º 6): one rule, stated three times,
  hence one definition. "nos dois anos anteriores" is read as at any moment of those two years. Direct and indirect
  holdings are added. "Sem prejuízo do disposto no n.º ..." is read as letting a claim follow a contractual position
  that is transferred as a whole.
* 145-N n.º 3 b): «mediante autorização deste» has two readings. Here it goes with the return of
  rights and obligations only, because the words stand before «ou devolver a titularidade de ações».
  In the other, the return of shares needs the authorisation of the acquirer too.
* Price paid: 145-L n.º 4 a) lets the Banco de Portugal and the Fundo de Resolução deduct their expenses from it. The
  expenses recovered in this way are an input. `reversao` deducts them from what is due after the ceiling;
  `reversaoDeducaoPrevia` deducts them from the price before the ceiling. `leituras_deducao` gives the cases that differ.
* 145-P n.º 10 and 11: each extension of one year starts at the end of the period before it, and
  extends the two years counted from one transfer. A new transfer starts two new years, and the
  extensions of the earlier period are spent, even if they went further. In the other reading, the
  later of the two ends counts. No maximum number of extensions is stated, nor when an extension
  must be decided. 145-P n.º 8 mentions only the transfer of 145-O n.º 1,
  while n.º 14 mentions n.ºs 1 and 2; the letter is kept.
* 145-N n.º 12 and 145-O n.º 14: the start of the period is an input. The 24 months limit the period first fixed; no
  limit is stated for its extension. An extension counts if it was asked for and granted; a refused
  one leaves the period as it was.
* 145-T n.º 11 applies 145-R "com as devidas adaptações". Whether that includes the two-year term of 145-P n.º 10 is not
  said, so the term enters `cessacaoVeiculo` as an optional date. 145-R n.º 2 applies as well: a
  vehicle can receive from several institutions of one group (145-S n.º 2), and then it is the
  rights and obligations that enter liquidation, not the vehicle.
* 145-X n.º 9 c) and 10: whether a contract that gives rise to a claim is an "instrumento" is an input. If every contract
  is one, only claims with a security can be the object of the notification of n.º 8 (`notificacao_so_com_garantia`).
* 145-X n.º 16: the amounts of the two groups of claims are taken as not overlapping.
* 145-K n.º 1: the 24 hours run from the consultation of the resolution authority of the resolution entity, which exists
  only "quando diferente" from the Banco de Portugal. When it is the same there is no consultation and no period; the
  notification only has to come before the determination (`notificacaoAtempada`).
* 145-P n.º 3: the Fundo de Resolução's own funds are read as always part of the subscription ("com recurso aos seus
  fundos e, se for o caso, através do exercício do poder"), so a capital subscribed wholly by conversion is not regular.

## Findings
None.

## Notes (not findings)
* 145-X n.º 18 says that claims under instruments "que não incluam a cláusula prevista no n.º 3 não relevam" for own
  funds and eligible liabilities, "exceto quando for aplicável o disposto no n.º 4". To the letter this also excludes
  claims for which n.º 3 requires no clause, such as those governed by Portuguese law, which can never be within the
  exception of n.º 4 (`letra_exclui_lei_portuguesa`). `leituras_n18` gives the exact cases in which the letter and the
  reading limited to the instruments covered by n.º 3 differ. The limited reading is supported by n.º 7 b) ("créditos
  abrangidos pelo n.º 3, que não incluam a cláusula"). So this is a drafting ambiguity, not a clear error: it depends on
  reading "instrumentos ou contratos" in n.º 18 as every instrument.

## Left out
Powers to choose, with no condition: 145-N n.º 3 a) (further sales), 145-Q n.º 1 and 145-T n.º 1
(selection of what is transferred), 145-T n.º 7 a) (further transfers to vehicles).
Rules with no decidable condition: 145-N n.º 1 (commercial conditions, State aid), 145-O n.ºs 4, 10 and 11, 145-P
n.ºs 2, 12 (assessment "sempre que possível") and 13, 145-X n.ºs 5, 11 and 14 (powers to ask for opinions, information
or changes of practice). 145-X n.ºs 1 and 2 are revoked. The limits on the support by the two funds (145-AA, 145-U,
167-B) are in other articles; here the support is an input.
-/

namespace Law.Acts.DL_298_1992.P007

open Law Law.Date Law.Civil.GeralObrigacoes

/-! ## Art. 145-K — write-down or conversion in groups -/

/-- The determinations of art. 145-I n.º 2, by alínea. -/
inductive Determinacao
  | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Who may have to be notified. -/
inductive Autoridade
  /-- authority responsible for supervision on a consolidated basis. -/
  | supervisaoConsolidada
  /-- authority relevant for write-down or conversion in the Member State of the consolidating supervisor. -/
  | relevanteReducaoConversao
  /-- resolution authority of the other entities of the resolution group that subscribed the instruments. -/
  | resolucaoDasSubscritoras
  /-- supervisory authority of the subsidiary. -/
  | supervisaoFilial
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-K n.º 1 (vigor 1900-01-01). The instrument over which a power is to be used. -/
structure InstrumentoGrupo where
  /-- own-funds instrument. -/
  fundosProprios : Bool
  /-- eligible claim referred to in art. 145-I n.º 7. -/
  creditoElegivel : Bool
  /-- the issuer is a credit institution that is a subsidiary of a credit institution, of an investment firm of the
  kinds listed, or of an entity of art. 152 n.º 2 a) to c). -/
  emitenteFilial : Bool
  /-- counts for the minimum requirement of art. 138-BC. -/
  relevaPara138BC : Bool
  /-- is or was part of own funds on an individual basis. -/
  integraBaseIndividual : Bool
  /-- is or was part of own funds of the group on a consolidated basis. -/
  integraBaseConsolidada : Bool

/-- Source: DL 298/1992 [corpo] art. 145-K n.º 1 (vigor 1900-01-01). Whether the duty to notify exists: determinations
of alíneas b) to e) over one of the two groups of instruments. -/
def deveNotificar (det : Determinacao) (i : InstrumentoGrupo) : Bool :=
  det != .a && i.emitenteFilial &&
    (((i.fundosProprios || i.creditoElegivel) && i.relevaPara138BC) ||
      (i.fundosProprios && i.integraBaseIndividual && i.integraBaseConsolidada))

/-- Source: DL 298/1992 [corpo] art. 145-K n.ºs 1 e 2 (vigor 1900-01-01). Who is notified: the two authorities of n.º 1
a); those of n.º 1 b) when other entities of the resolution group subscribed, directly or indirectly, instruments with
eligible claims and the issuer is subject to a requirement under 138-BC n.º 1; and, for alínea c), those of n.º 2. -/
def notificadas (det : Determinacao) (i : InstrumentoGrupo) (subscritoPeloGrupo requisito138BCn1 : Bool) :
    List Autoridade :=
  if deveNotificar det i then
    [.supervisaoConsolidada, .relevanteReducaoConversao] ++
      (if subscritoPeloGrupo && requisito138BCn1 then [.resolucaoDasSubscritoras] else []) ++
      (if det == .c then [.supervisaoFilial] else [])
  else []

/-- Source: DL 298/1992 [corpo] art. 145-K n.º 1 (vigor 1900-01-01). Whether the notification, made at hour
`notificacao`, is in time: before the determination, and, when the resolution authority of the resolution entity is not
the Banco de Portugal, after consulting it and within 24 hours of that consultation. -/
def notificacaoAtempada (autoridadeDiferente : Bool) (consulta : Option Nat) (notificacao determinacao : Nat) : Bool :=
  decide (notificacao < determinacao) &&
    (if autoridadeDiferente then
      match consulta with
      | some c => decide (c ≤ notificacao) && decide (notificacao ≤ c + 24)
      | none => false
    else true)

/-- Source: DL 298/1992 [corpo] art. 145-K n.º 3 (vigor 1900-01-01). The Member States in which the Banco de Portugal
must consider the potential impact of the resolution: for alíneas c) to e), when the institution or its group has
cross-border activities, all those in which either is active. -/
def estadosAConsiderar (det : Determinacao) (transfronteirica : Bool) (daInstituicao doGrupo : List String) :
    List String :=
  if (det == .c || det == .d || det == .e) && transfronteirica then daInstituicao ++ doGrupo else []

/-- Source: DL 298/1992 [corpo] art. 145-K n.º 4 (vigor 1900-01-01). The authorities to be consulted before the
alternatives are assessed: those of n.º 1 a) and of n.º 2, but not those of n.º 1 b). -/
def consultadasSobreAlternativa (det : Determinacao) (i : InstrumentoGrupo) : List Autoridade :=
  notificadas det i false false

/-- Source: DL 298/1992 [corpo] art. 145-K n.ºs 4 e 5 (vigor 1900-01-01). What the assessment finds about an alternative
measure (arts. 116-C n.ºs 1 and 2, 141, a transfer of funds or capital from the parent, or another). -/
structure Alternativa where
  viavel : Bool
  /-- likely to answer the situations of art. 145-I n.º 2 "num prazo adequado". -/
  respondeEmPrazoAdequado : Bool

/-- Source: DL 298/1992 [corpo] art. 145-K n.ºs 1 and 4 to 6, with art. 145-I n.º 2 (vigor
1900-01-01). Whether the Banco de Portugal exercises the powers of art. 145-I n.º 1.
`requisito` = the situation of 145-I n.º 2 exists.

Where there is a duty to notify, it must notify and consult first, and no alternative may be both
viable and timely (n.º 4: «Na sequência do disposto nos n.os 1 e 2»). In the other cases the
requirement of 145-I n.º 2 is enough. Alínea c) always needs a joint decision (n.º 6). -/
def exercePoderes (det : Determinacao) (i : InstrumentoGrupo)
    (requisito notificou consultou decisaoConjunta : Bool) (alternativas : List Alternativa) :
    Bool :=
  requisito && (det != .c || decisaoConjunta) &&
    (!deveNotificar det i || (notificou && consultou &&
      !alternativas.any (fun x => x.viavel && x.respondeEmPrazoAdequado)))

/-- Without the duty to notify, neither a missing notification nor a viable alternative stops the
Banco de Portugal. For alínea a) there is never such a duty. -/
theorem exerce_sem_dever_de_notificar (det : Determinacao) (i : InstrumentoGrupo)
    (notificou consultou conjunta : Bool) (alternativas : List Alternativa)
    (hdever : deveNotificar det i = false) (hdet : det ≠ .c) :
    exercePoderes det i true notificou consultou conjunta alternativas = true := by
  simp [exercePoderes, hdever, hdet]

/-- Source: DL 298/1992 [corpo] art. 145-K n.º 7 (vigor 1900-01-01). Whether the Banco de Portugal, as the authority
relevant for a parent with its seat in Portugal, takes part in the joint decision on the viability of the group: there
is a subsidiary in another Member State that issues own-funds instruments which are or were part of own funds on an
individual and on a consolidated basis. "que emita" is read with the subsidiary, as the end of the paragraph does. -/
def participaDecisaoConjunta (empresaMaeEmPortugal filialNoutroEstadoMembro filialEmiteFundosProprios
    integraBaseIndividual integraBaseConsolidada : Bool) : Bool :=
  empresaMaeEmPortugal && filialNoutroEstadoMembro && filialEmiteFundosProprios && integraBaseIndividual &&
    integraBaseConsolidada

/-! ## Claims of former insiders (145-N n.º 4, 145-Q n.º 3, 145-T n.º 6) -/

/-- A stretch of time; `fim = none` means that it still lasts. -/
structure Periodo where
  inicio : Date
  fim : Option Date

/-- Some day of the period is before `d` and not more than two years before it. -/
def Periodo.nosDoisAnosAnteriores (p : Periodo) (d : Date) : Bool :=
  decide (p.inicio < d) &&
    match p.fim with
    | none => true
    | some f => decide (d ≤ f) || decide (d ≤ addYears f 2)

/-- What someone holds in the capital of the institution during a period (milli-percent: 2 % =
2000). Each entry is the total of that period, because `Credor.ligado` looks at one entry at a time:
two holdings at the same time are one entry, with the sum. -/
structure Participacao where
  periodo : Periodo
  direta : Rate
  indireta : Rate

/-- The holder of a claim on the institution under resolution. -/
structure Credor where
  participacoes : List Participacao
  /-- periods as member of the management body. -/
  mandatosAdministracao : List Periodo
  /-- shown that the holder was not, by act or omission, at the origin of the difficulties. -/
  provadoNaoOrigem : Bool
  /-- shown that the holder did not, by act or omission, contribute to making them worse. -/
  provadoNaoAgravamento : Bool

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 4 (vigor 1900-01-01). Holder of 2 % or more, or member of the management
body, in the two years before the resolution measure was applied on day `d`. -/
def Credor.ligado (c : Credor) (d : Date) : Bool :=
  c.participacoes.any (fun p => p.periodo.nosDoisAnosAnteriores d && decide (2000 ≤ p.direta + p.indireta)) ||
    c.mandatosAdministracao.any (fun p => p.nosDoisAnosAnteriores d)

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 4 (vigor 1900-01-01). Whether a claim on the institution may not be sold:
the holder is linked and has not shown both facts, and the claim is not part of a contractual position transferred as a
whole (n.º 7). -/
def alienacaoVedada (c : Credor) (d : Date) (integraCessaoIntegral : Bool) : Bool :=
  c.ligado d && !(c.provadoNaoOrigem && c.provadoNaoAgravamento) && !integraCessaoIntegral

/-- Source: DL 298/1992 [corpo] art. 145-Q n.º 3 (vigor 2020-01-01). The same ban for transfers to a bridge institution,
without prejudice to 145-O n.º 6. -/
def transferenciaInstituicaoVedada (c : Credor) (d : Date) (integraCessaoIntegral : Bool) : Bool :=
  alienacaoVedada c d integraCessaoIntegral

/-- Source: DL 298/1992 [corpo] art. 145-T n.º 6 (vigor 2020-01-01). The same ban for transfers to an asset management
vehicle, without prejudice to 145-S n.º 8. -/
def transferenciaVeiculoVedada (c : Credor) (d : Date) (integraCessaoIntegral : Bool) : Bool :=
  alienacaoVedada c d integraCessaoIntegral

/-- The ban looks only at the two years before the measure: whoever sold the holding, or left the management body, more
than two years before is free of it, whatever part they had in the difficulties. -/
theorem ligacao_antiga_livre (c : Credor) (d : Date) (x : Bool)
    (hp : ∀ p ∈ c.participacoes, ∃ f, p.periodo.fim = some f ∧ f < d ∧ addYears f 2 < d)
    (hm : ∀ p ∈ c.mandatosAdministracao, ∃ f, p.fim = some f ∧ f < d ∧ addYears f 2 < d) :
    alienacaoVedada c d x = false := by
  have key : ∀ (p : Periodo) (f : Date), p.fim = some f → f < d → addYears f 2 < d →
      p.nosDoisAnosAnteriores d = false := by
    intro p f h1 h2 h3
    have a : ¬ d ≤ f := Nat.not_le.2 h2
    have b : ¬ d ≤ addYears f 2 := Nat.not_le.2 h3
    simp [Periodo.nosDoisAnosAnteriores, h1, a, b]
  have hl : c.ligado d = false := by
    simp only [Credor.ligado, Bool.or_eq_false_iff, List.any_eq_false]
    constructor
    · intro p hp'
      obtain ⟨f, h1, h2, h3⟩ := hp p hp'
      simp [key p.periodo f h1 h2 h3]
    · intro p hp'
      obtain ⟨f, h1, h2, h3⟩ := hm p hp'
      simp [key p f h1 h2 h3]
  simp [alienacaoVedada, hl]

/-! ## Effects of the decision to sell or transfer (145-N, 145-O) -/

/-- Who holds a right or obligation. -/
inductive Titular
  | instituicaoObjetoDeResolucao
  | transmissario
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-N n.ºs 6, 8 e 9 (vigor 1900-01-01). Who holds a right or obligation after the
decision: the decision transmits by itself, whatever any contrary legal or contractual provision says and without the
consent of shareholders, contract parties or third parties. The last three arguments have no influence. -/
def titularAposAlienacao (decisao abrangido : Bool) (_disposicaoEmContrario _consentimentoAcionistas
    _consentimentoTerceiros : Bool) : Titular :=
  if decisao && abrangido then .transmissario else .instituicaoObjetoDeResolucao

/-- Source: DL 298/1992 [corpo] art. 145-O n.ºs 5, 7 e 8 (vigor 1900-01-01). The same effect for the transfer to a bridge
institution. -/
def titularAposTransferencia (decisao abrangido disposicaoEmContrario consentimentoAcionistas
    consentimentoTerceiros : Bool) : Titular :=
  titularAposAlienacao decisao abrangido disposicaoEmContrario consentimentoAcionistas consentimentoTerceiros

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 9 (vigor 1900-01-01). Whether a contract party may accelerate, resolve,
terminate, oppose renewal or change the terms: never on the ground of the decision to sell; other grounds that the
contract or the law gives are untouched. -/
def podeInvocarContraContrato (_decisaoDeAlienacao outroFundamento : Bool) : Bool := outroFundamento

/-- Source: DL 298/1992 [corpo] art. 145-O n.º 8 (vigor 1900-01-01). The same rule for the decision to transfer to a
bridge institution. -/
def podeInvocarContraContratoTransicao (decisaoDeTransferencia outroFundamento : Bool) : Bool :=
  podeInvocarContraContrato decisaoDeTransferencia outroFundamento

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 7 (vigor 1900-01-01). Whether a partial sale respects a contractual
position (financial collateral, securitisation, netting and others): each element of the position, with the liabilities
tied to the assets, goes or stays together with the others. One entry per element: `true` = transferred. -/
def respeitaCessaoIntegral (elementosTransferidos : List Bool) : Bool :=
  elementosTransferidos.all id || elementosTransferidos.all (!·)

/-- Source: DL 298/1992 [corpo] art. 145-O n.º 6 (vigor 1900-01-01). The same rule for a partial transfer to a bridge
institution. -/
def respeitaCessaoIntegralTransicao (elementosTransferidos : List Bool) : Bool :=
  respeitaCessaoIntegral elementosTransferidos

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 13 (vigor 1900-01-01). Whether shareholders and creditors who stay behind
have a right over what was sold: none, except what secção V of the chapter gives. -/
def direitoSobreAlienados (resultaDaSeccaoV : Bool) : Bool := resultaDaSeccaoV

/-- Source: DL 298/1992 [corpo] art. 145-O n.º 9 (vigor 1900-01-01). The same rule for what was transferred to the bridge
institution. -/
def direitoSobreTransferidos (resultaDaSeccaoV : Bool) : Bool := direitoSobreAlienados resultaDaSeccaoV

/-! ### Access to payment, settlement, market and guarantee systems -/

/-- An extension of the transitional period. -/
structure ProrrogacaoAcesso where
  /-- asked for by the acquirer or the bridge institution. -/
  requerida : Bool
  concedida : Bool
  meses : Nat

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 12 (vigor 1900-01-01). «prorrogável mediante
requerimento do adquirente»: an extension counts when asked for and granted. -/
def ProrrogacaoAcesso.eficaz (x : ProrrogacaoAcesso) : Bool := x.requerida && x.concedida

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 12 (vigor 1900-01-01). The period fixed by the Banco de Portugal in which
the rights are exercised although the criteria of the system are not met. -/
structure PeriodoTransitorio where
  inicio : Date
  meses : Nat
  prorrogacoes : List ProrrogacaoAcesso

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 12 (vigor 1900-01-01). The period fixed is «não
superior a 24 meses». -/
def PeriodoTransitorio.legal (p : PeriodoTransitorio) : Bool := decide (p.meses ≤ 24)

/-- Last day of the period with the extensions that count. -/
def PeriodoTransitorio.ultimoDia (p : PeriodoTransitorio) : Date :=
  addMonths p.inicio
    (p.meses + ((p.prorrogacoes.filter ProrrogacaoAcesso.eficaz).map (·.meses)).sum)

/-- A refused extension changes nothing. -/
theorem prorrogacao_recusada_nao_conta (p : PeriodoTransitorio) (x : ProrrogacaoAcesso)
    (h : x.eficaz = false) :
    ({ p with prorrogacoes := x :: p.prorrogacoes }).ultimoDia = p.ultimoDia := by
  simp [PeriodoTransitorio.ultimoDia, h]

/-- Source: DL 298/1992 [corpo] art. 145-N n.ºs 10 e 12 (vigor 1900-01-01). Whether the acquirer exercises, on `dia`, the
rights of participation in a system needed for the activity transferred: when it meets the criteria, or during a lawful
transitional period. Lack of a sufficient credit rating (`_semRating`) is no ground for refusal, so the criteria meant by
`reuneRestantesCriterios` are the others. -/
def exerceDireitosAdquirente (necessarioAtividade reuneRestantesCriterios _semRating : Bool)
    (periodo : Option PeriodoTransitorio) (dia : Date) : Bool :=
  necessarioAtividade && (reuneRestantesCriterios ||
    match periodo with
    | some p => p.legal && decide (p.inicio ≤ dia) && decide (dia ≤ p.ultimoDia)
    | none => false)

/-- Source: DL 298/1992 [corpo] art. 145-O n.ºs 12 e 14 (vigor 1900-01-01). The same rule for the bridge institution. -/
def exerceDireitosTransicao (necessarioAtividade reuneRestantesCriterios semRating : Bool)
    (periodo : Option PeriodoTransitorio) (dia : Date) : Bool :=
  exerceDireitosAdquirente necessarioAtividade reuneRestantesCriterios semRating periodo dia

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 11 (vigor 1900-01-01). A service, function or operation is included in
those rights when the institution had it at the moment when the measure was applied. -/
def servicoIncluido (exerceDireitos dispunhaNoMomentoDaMedida : Bool) : Bool :=
  exerceDireitos && dispunhaNoMomentoDaMedida

/-- Source: DL 298/1992 [corpo] art. 145-O n.º 13 (vigor 1900-01-01). The same for the bridge institution. -/
def servicoIncluidoTransicao (exerceDireitos dispunhaNoMomentoDaMedida : Bool) : Bool :=
  servicoIncluido exerceDireitos dispunhaNoMomentoDaMedida

/-! ## Art. 145-N — sale of business: remaining rules -/

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 2 (vigor 1900-01-01). Whether the assessment of the acquirer (art. 103) is
made as required: when the sale of shares gives or increases a qualifying holding, together with the decision to sell. -/
def apreciacaoParticipacaoRegular (vendaDeTitulos adquireOuAumentaQualificada apreciadaComADecisao : Bool) : Bool :=
  !(vendaDeTitulos && adquireOuAumentaQualificada) || apreciadaComADecisao

/-- What can be sold or returned. -/
inductive Objeto
  | direitosEObrigacoes
  | acoesOuTitulos
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 3 b) (vigor 1900-01-01). Whether the Banco de
Portugal may, at any time after the sale, return what was sold: rights and obligations with the
authorisation of the acquirer; shares without that condition (see the header for the other reading).
The opposition of the institution or of the former holders has no effect. -/
def devolucaoPermitida (o : Objeto) (autorizacaoAdquirente _oposicaoInstituicaoOuTitulares : Bool) : Bool :=
  match o with
  | .direitosEObrigacoes => autorizacaoAdquirente
  | .acoesOuTitulos => true

/-- To whom the proceeds or the price go. -/
inductive Beneficiario
  /-- shareholders and holders of other securities representing the capital. -/
  | acionistas
  | instituicaoObjetoDeResolucao
  | instituicaoDeTransicao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 5 (vigor 1900-01-01). Who receives the proceeds of the sale, and how much:
the shareholders when shares were sold, the institution when rights and obligations were; less the expenses recovered
under 145-L n.º 4 a). Nothing limits the amount to the value of the equity. -/
def produtoAlienacao (o : Objeto) (preco despesasRecuperadas : Cents) : Beneficiario × Cents :=
  (match o with
    | .acoesOuTitulos => .acionistas
    | .direitosEObrigacoes => .instituicaoObjetoDeResolucao,
   max 0 (preco - despesasRecuperadas))

/-- Source: DL 298/1992 [corpo] art. 145-N n.º 14 (vigor 1900-01-01). Whether a sale that is a concentration may be
carried out: also before the decision of non-opposition of the Autoridade da Concorrência; measures that the Autoridade
orders later stay possible. -/
def concentracaoRealizavel (_decisaoNaoOposicao : Bool) : Bool := true

/-! ## Art. 145-O — transfer to bridge institutions: who can be transferred -/

/-- Source: DL 298/1992 [corpo] art. 145-O n.ºs 1 a 3 (vigor 1900-01-01). Whether a transfer to a bridge institution can be
ordered: from one institution, or from several of the same group (`grupos` has the group of each institution); the
bridge institution was set up for the purpose and is authorised for the activities; the aim is a later sale. -/
def transferenciaPermitida (grupos : List Nat) (constituidaParaOEfeito autorizadaParaAsAtividades
    objetivoAlienacaoPosterior : Bool) : Bool :=
  (match grupos with
    | [] => false
    | g :: gs => gs.all (· == g)) &&
  constituidaParaOEfeito && autorizadaParaAsAtividades && objetivoAlienacaoPosterior

/-! ## Art. 145-P — the bridge institution -/

/-- Source: DL 298/1992 [corpo] art. 145-P n.ºs 1 e 6 (vigor 1900-01-01). Whether the bridge institution may start its
activity: it exists by decision of the Banco de Portugal, which approves the articles of association; commercial
registration and other formalities can follow later. -/
def podeIniciarAtividade (decisaoBdP estatutosAprovadosBdP _registoComercial : Bool) : Bool :=
  decisaoBdP && estatutosAprovadosBdP

/-- Source: DL 298/1992 [corpo] art. 145-P n.º 3 (vigor 1900-01-01). Whether the capital is subscribed as required: in
whole or in part by the Fundo de Resolução, with its own funds and, if it applies, by the power of 145-U n.º 2 a)
(conversion of eligible claims into capital of the bridge institution). -/
def capitalRegular (capital comFundosProprios porConversao : Cents) : Bool :=
  decide (0 < comFundosProprios) && decide (0 ≤ porConversao) && decide (comFundosProprios + porConversao ≤ capital)

/-- Who can release the bridge institution from prudential requirements. -/
inductive Dispensa
  /-- the Banco de Portugal may grant a temporary release. -/
  | bancoDePortugalDispensa
  /-- the Banco de Portugal may only ask the European Central Bank for it. -/
  | requeridaAoBCE
  | nenhuma
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-P n.ºs 4 e 5 (vigor 1900-01-01). Release from the prudential requirements. -/
def dispensaPrudencial (supervisorBCE necessariaAsFinalidades atividadeIniciada : Bool) : Dispensa :=
  if supervisorBCE then .requeridaAoBCE
  else if necessariaAsFinalidades && atividadeIniciada then .bancoDePortugalDispensa
  else .nenhuma

/-- Source: DL 298/1992 [corpo] art. 145-P n.ºs 7 e 8 (vigor 1900-01-01). Whether the Banco de Portugal may appoint the
members of the management and supervisory bodies: on a proposal of the general meeting, or without one at the time of
the decision to transfer of art. 145-O n.º 1. -/
def nomeacaoPermitida (propostaAssembleiaGeral aquandoDaDecisao145On1 : Bool) : Bool :=
  propostaAssembleiaGeral || aquandoDaDecisao145On1

/-- Degree of fault. -/
inductive Culpa
  | nenhuma | leve | grave | dolo
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-P n.º 9 (vigor 1900-01-01). Whether a member of the bodies or a holder of a top
management post is liable to the shareholders and creditors of the institution under resolution: damage that results
from an unlawful act or omission in office, with intent or gross fault. Other kinds of liability are not affected. -/
def responsavelPerante (ilicito noExercicioDeFuncoes dano nexo : Bool) (c : Culpa) : Bool :=
  ilicito && noExercicioDeFuncoes && dano && nexo && (c == .grave || c == .dolo)

/-- Source: DL 298/1992 [corpo] art. 145-P n.º 11 (vigor 1900-01-01). An extension of one year and its grounds. -/
structure Prorrogacao where
  /-- the transfer from which the extended period is counted. -/
  prazoDesde : Date
  /-- a) well-founded reasons of public interest, such as risks to financial stability. -/
  interessePublico : Bool
  /-- b) need to secure the continuity of essential services. -/
  servicosEssenciais : Bool
  /-- c) needed to allow or ease a merger or the sale of the rights and obligations. -/
  fusaoOuAlienacao : Bool

/-- Source: DL 298/1992 [corpo] art. 145-P n.º 11 (vigor 1900-01-01). One ground is enough. -/
def Prorrogacao.fundada (p : Prorrogacao) : Bool := p.interessePublico || p.servicosEssenciais || p.fusaoOuAlienacao

/-- The latest of the transfers to the bridge institution: `t0` is the first, `ts` the others in any order. -/
def ultimaTransferencia (t0 : Date) : List Date → Date
  | [] => t0
  | t :: ts => if ultimaTransferencia t0 ts ≤ t then t else ultimaTransferencia t0 ts

/-- `n` successive periods of one year from `d`. -/
def anosSucessivos (d : Date) : Nat → Date
  | 0 => d
  | n + 1 => addYears (anosSucessivos d n) 1

/-- Source: DL 298/1992 [corpo] art. 145-P n.ºs 10 e 11 (vigor 1900-01-01). Last day of the bridge
institution: two years from the last transfer to it of rights, obligations or shares of the
institution under resolution, plus one year for each well-founded extension of that period.

The caller must give only transfers that `novaTransferenciaPermitida` allows, each made up to the
end of the term before it. This is not checked: transfers in 2020 and in 2030 give 2032. -/
def termoInstituicao (t0 : Date) (outras : List Date) (prorrogacoes : List Prorrogacao) : Date :=
  let ultima := ultimaTransferencia t0 outras
  anosSucessivos (addYears ultima 2)
    (prorrogacoes.countP fun p => p.fundada && decide (p.prazoDesde = ultima))

/-- Extensions of the periods counted from earlier transfers are spent with the new transfer: if
the first period was extended from 2022-01-01 to 2023-01-01, a transfer of 2022-06-01 still gives
2024-06-01. -/
theorem prorrogacao_anterior_gasta (t0 : Date) (outras : List Date) (ps : List Prorrogacao)
    (h : ∀ p ∈ ps, p.prazoDesde ≠ ultimaTransferencia t0 outras) :
    termoInstituicao t0 outras ps = addYears (ultimaTransferencia t0 outras) 2 := by
  have hzero : ps.countP (fun p =>
      p.fundada && decide (p.prazoDesde = ultimaTransferencia t0 outras)) = 0 := by
    rw [List.countP_eq_zero]
    intro p hp
    simp [h p hp]
  simp only [termoInstituicao, hzero, anosSucessivos]

/-- Source: DL 298/1992 [corpo] art. 145-P n.º 14 (vigor 1900-01-01). For competition law: the decision to transfer and the
extensions are communicated to the Autoridade da Concorrência (first component) and are not a concentration (second).
Contrast `concentracaoRealizavel`, where the sale is one. -/
def concorrencia (decisaoTransferenciaOuProrrogacao : Bool) : Bool × Bool := (decisaoTransferenciaOuProrrogacao, false)

/-- `n` further transfers, each made on the day on which the bridge institution would otherwise end. -/
def transferenciasNoTermo (t0 : Date) : Nat → List Date
  | 0 => []
  | n + 1 => termoInstituicao t0 (transferenciasNoTermo t0 n) [] :: transferenciasNoTermo t0 n

theorem le_addYears_two {t : Date} (h : Valid t) : t ≤ addYears t 2 := by
  have := lt_le (addMonths_strict t (a := 0) (b := 24) (by omega))
  rwa [addMonths_zero h] at this

theorem ultima_no_termo {t0 : Date} (h : Valid t0) (n : Nat) :
    Valid (ultimaTransferencia t0 (transferenciasNoTermo t0 n)) ∧
      monthIndex (ultimaTransferencia t0 (transferenciasNoTermo t0 n)) = monthIndex t0 + 24 * n := by
  induction n with
  | zero => exact ⟨h, by simp [transferenciasNoTermo, ultimaTransferencia]⟩
  | succ n ih =>
    obtain ⟨hv, hm⟩ := ih
    have e : termoInstituicao t0 (transferenciasNoTermo t0 n) [] =
        addYears (ultimaTransferencia t0 (transferenciasNoTermo t0 n)) 2 := by
      simp [termoInstituicao, anosSucessivos]
    have hle := le_addYears_two hv
    have e2 : ultimaTransferencia t0 (transferenciasNoTermo t0 (n + 1)) =
        addYears (ultimaTransferencia t0 (transferenciasNoTermo t0 n)) 2 := by
      simp only [transferenciasNoTermo, ultimaTransferencia, e, if_pos hle]
    rw [e2]
    refine ⟨valid_addMonths hv.2.2.1 _, ?_⟩
    show monthIndex (addMonths _ 24) = _
    rw [monthIndex_addMonths, hm]; omega

/-- The "duração máxima de dois anos" is not a maximum from the creation. Art. 145-Q n.º 4 b) allows new transfers at any
time and each restarts the two years, so `n` transfers made at the end of the term give 2 (n + 1) years without any of
the extensions, or grounds, of n.º 11. -/
theorem duracao_sem_maximo {t0 : Date} (h : Valid t0) (n : Nat) :
    monthIndex (termoInstituicao t0 (transferenciasNoTermo t0 n) []) = monthIndex t0 + 24 * (n + 1) := by
  show monthIndex (addMonths _ 24) = _
  rw [monthIndex_addMonths, (ultima_no_termo h n).2]; omega

/-! ## Price and ceiling of liabilities (145-Q, 145-T) -/

/-- What is due out of a price `contrapartida`, limited to `teto` (nothing if the ceiling is negative), after deducting
the expenses recovered. -/
def reversao (contrapartida teto despesasRecuperadas : Cents) : Cents :=
  max 0 (min contrapartida (max 0 teto) - despesasRecuperadas)

/-- Other reading: the expenses are deducted from the price, and the ceiling is applied afterwards. -/
def reversaoDeducaoPrevia (contrapartida teto despesasRecuperadas : Cents) : Cents :=
  max 0 (min (contrapartida - despesasRecuperadas) (max 0 teto))

/-- The two readings differ exactly when the price is above a positive ceiling and the expenses are positive but below
the price. -/
theorem leituras_deducao (p t d : Cents) (hd : 0 ≤ d) :
    reversao p t d ≠ reversaoDeducaoPrevia p t d ↔ 0 < t ∧ t < p ∧ 0 < d ∧ d < p := by
  simp only [reversao, reversaoDeducaoPrevia, Cents] at *; omega

/-- Source: DL 298/1992 [corpo] art. 145-Q n.º 2 (vigor 2020-01-01). Who receives the price paid by the bridge institution,
and how much: a) for shares, the shareholders, up to the equity of the institution, if positive, at the time of the
transfer; b) for rights and obligations, the institution, up to the difference, if positive, between the assets and the
liabilities transferred. Values from the valuation of art. 145-H; 145-L n.º 4 is kept safe. -/
def contrapartidaTransicao (o : Objeto) (contrapartida capitaisProprios ativos passivos despesas : Cents) :
    Beneficiario × Cents :=
  match o with
  | .acoesOuTitulos => (.acionistas, reversao contrapartida capitaisProprios despesas)
  | .direitosEObrigacoes => (.instituicaoObjetoDeResolucao, reversao contrapartida (ativos - passivos) despesas)

/-- Source: DL 298/1992 [corpo] art. 145-Q n.º 7 (vigor 2020-01-01). Whether the limit is respected: liabilities and
off-balance-sheet items not above the assets transferred plus the funds from the Fundo de Resolução and from the Fundo
(de Garantia de Depósitos). -/
def limitePassivos (passivos extrapatrimoniais ativos fundoResolucao fundoGarantia : Cents) : Bool :=
  decide (passivos + extrapatrimoniais ≤ ativos + fundoResolucao + fundoGarantia)

/-- The ceiling of n.º 2 b) leaves out the off-balance-sheet items that the limit of n.º 7 counts. So support from the
funds can be indispensable while the whole price is still due to the institution under resolution: exactly when the
assets exceed the liabilities, but not the liabilities plus the off-balance-sheet items. -/
theorem apoio_e_reversao (p e a : Cents) :
    (limitePassivos p e a 0 0 = false ∧ ∃ c, 0 < (contrapartidaTransicao .direitosEObrigacoes c 0 a p 0).2) ↔
      p < a ∧ a < p + e := by
  simp only [limitePassivos, contrapartidaTransicao, reversao, Cents, decide_eq_false_iff_not] at *
  constructor
  · rintro ⟨h, c, hc⟩; omega
  · intro h; exact ⟨by omega, a - p, by omega⟩

/-- Source: DL 298/1992 [corpo] art. 145-Q n.º 5 (vigor 2020-01-01). Conditions for returning what was transferred; one is
enough. -/
structure CondicoesDevolucao where
  /-- the return is expressly foreseen in the decision to transfer. -/
  previstaNaDecisao : Bool
  /-- the conditions of transfer foreseen in the decision are not met. -/
  condicoesNaoVerificadas : Bool
  /-- what was transferred is outside the criteria (145-T n.º 8: categories) defined in the decision. -/
  foraDosCriterios : Bool

/-- Source: DL 298/1992 [corpo] art. 145-Q n.ºs 4 c) e 5 (vigor 2020-01-01). Whether the Banco de Portugal may return rights,
obligations or shares from the bridge institution; the opposition of the institution or of the holders has no effect. -/
def devolucaoDaTransicao (c : CondicoesDevolucao) (_oposicao : Bool) : Bool :=
  c.previstaNaDecisao || c.condicoesNaoVerificadas || c.foraDosCriterios

/-- Source: DL 298/1992 [corpo] art. 145-Q n.º 4 a) (vigor 2020-01-01). Whether the Banco de Portugal may move rights and
obligations from the bridge institution to an asset management vehicle set up for it: needed for the aims of 145-C
n.º 1, or to ease the end of the bridge institution. The conditions of 145-T n.º 2 (`situacaoVeiculo`) apply as well. -/
def transicaoParaVeiculo (asseguraFinalidades facilitaCessacao situacaoVeiculo : Bool) : Bool :=
  (asseguraFinalidades || facilitaCessacao) && situacaoVeiculo

/-- Source: DL 298/1992 [corpo] art. 145-Q n.º 4 b), with art. 145-P n.º 10 (vigor 2020-01-01). New
transfers to the bridge institution are possible on any day («a todo o tempo») from the first
transfer on, while the bridge institution lasts: `termo` is the last day of its term. -/
def novaTransferenciaPermitida (primeira termo dia : Date) : Bool :=
  decide (primeira ≤ dia) && decide (dia ≤ termo)

/-! ## Art. 145-T — asset management vehicle -/

/-- Source: DL 298/1992 [corpo] art. 145-T n.º 2 (vigor 2020-01-01). Whether rights and obligations may be transferred to a
vehicle: a) their sale in a liquidation would have adverse effects on the financial markets; b) needed for the good
functioning of the institution or of the bridge institution; c) needed to maximise the proceeds. One is enough. -/
def situacaoTransferenciaVeiculo (efeitosAdversosMercados bomFuncionamento maximizarReceitas : Bool) : Bool :=
  efeitosAdversosMercados || bomFuncionamento || maximizarReceitas

/-- From whom the vehicle acquired. -/
inductive Origem
  | instituicaoObjetoDeResolucao
  | instituicaoDeTransicao
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-T n.ºs 3 e 4 (vigor 2020-01-01). Who receives the price paid by the vehicle, and how
much: the one from which it acquired directly, up to the difference, if positive, between the assets and liabilities
transferred. The price fixed by the Banco de Portugal may be nominal or negative; then nothing reverts beyond it. -/
def contrapartidaVeiculo (o : Origem) (contrapartida ativos passivos despesas : Cents) : Beneficiario × Cents :=
  (match o with
    | .instituicaoObjetoDeResolucao => .instituicaoObjetoDeResolucao
    | .instituicaoDeTransicao => .instituicaoDeTransicao,
   reversao contrapartida (ativos - passivos) despesas)

/-- Source: DL 298/1992 [corpo] art. 145-T n.º 5 (vigor 2020-01-01). Whether the vehicle may pay by delivering its own debt
securities in the amount `emissao`: the limit of art. 349 of the Código das Sociedades Comerciais does not apply. -/
def pagamentoEmObrigacoes (emitidasPeloVeiculo : Bool) (_emissao _limite349CSC : Cents) : Bool := emitidasPeloVeiculo

/-- Source: DL 298/1992 [corpo] art. 145-T n.ºs 7 b) e 8 (vigor 2020-01-01). Whether the Banco de Portugal may return rights
and obligations from the vehicle; those who receive them cannot oppose it. -/
def devolucaoDoVeiculo (c : CondicoesDevolucao) (oposicao : Bool) : Bool := devolucaoDaTransicao c oposicao

/-- Source: DL 298/1992 [corpo] art. 145-T n.º 10 (vigor 2020-01-01). The limit of 145-Q n.º 7 for the vehicle. -/
def limitePassivosVeiculo (passivos extrapatrimoniais ativos fundoResolucao fundoGarantia : Cents) : Bool :=
  limitePassivos passivos extrapatrimoniais ativos fundoResolucao fundoGarantia

/-- Source: DL 298/1992 [corpo] art. 145-T n.º 11 (vigor 2020-01-01). The facts on which the vehicle ceases its activity, by
application of art. 145-R n.º 1 with adaptations. -/
structure SituacaoVeiculo where
  /-- the aims of 145-C n.º 1 are secured. -/
  finalidadesAsseguradas : Bool
  /-- a) everything transferred to the vehicle was sold to a third party. -/
  alienadaTotalidadeDireitos : Bool
  /-- b) all the shares of the vehicle were sold to a third party. -/
  alienadaTotalidadeAcoes : Bool
  /-- c) merger with another entity. -/
  fusao : Bool
  /-- 145-R n.º 8: the Fundo de Resolução still holds shares of the vehicle at the merger. -/
  fundoTitularNaFusao : Bool
  /-- d) the requirements that define the vehicle are no longer met. -/
  deixouDeCumprirRequisitos : Bool
  /-- e) last day of the term, if 145-P n.º 10 is held to apply to the vehicle. -/
  termo : Option Date
  /-- f) most of what was transferred was sold and the Banco de Portugal finds that keeping the vehicle is not
  justified. -/
  maiorParteAlienadaSemJustificacao : Bool
  /-- 145-R n.º 2: the vehicle received from more than one institution under resolution. -/
  variasInstituicoes : Bool

/-- What enters liquidation when the vehicle ceases its activity. -/
inductive Liquidacao
  | nenhuma
  | veiculo
  /-- 145-R n.º 2: the rights and obligations, and not the vehicle. -/
  | direitosEObrigacoes
  deriving DecidableEq, Repr

/-- Source: DL 298/1992 [corpo] art. 145-T n.º 11 (vigor 2020-01-01). Whether the term has run out on day `dia`. -/
def SituacaoVeiculo.prazoDecorrido (s : SituacaoVeiculo) (dia : Date) : Bool :=
  match s.termo with
  | some t => decide (t < dia)
  | none => false

/-- Source: DL 298/1992 [corpo] art. 145-T n.º 11 (vigor 2020-01-01), applying art. 145-R n.ºs 1 and
2. Whether the Banco de Portugal determines the end of the activity (first component), and what
enters liquidation (second: only alíneas e) and f)).

With several institutions the liquidation «aplica-se aos direitos e obrigações e não à instituição
de transição». n.º 2 does not say whether the vehicle goes on with the rest. -/
def cessacaoVeiculo (s : SituacaoVeiculo) (dia : Date) : Bool × Liquidacao :=
  let liquida := s.prazoDecorrido dia || s.maiorParteAlienadaSemJustificacao
  (s.finalidadesAsseguradas || s.alienadaTotalidadeDireitos || s.alienadaTotalidadeAcoes ||
    (s.fusao && !s.fundoTitularNaFusao) || s.deixouDeCumprirRequisitos || liquida,
   if !liquida then .nenhuma
   else if s.variasInstituicoes then .direitosEObrigacoes
   else .veiculo)

/-! ## Art. 145-X — contractual recognition of bail-in -/

/-- An instrument or contract of a credit institution. -/
structure Contrato where
  /-- excluded from the scope of the bail-in (145-U n.ºs 6 and 8). -/
  excluidoRecapitalizacao : Bool
  deposito : Bool
  leiPaisTerceiro : Bool
  celebrado : Date
  /-- the Banco de Portugal determined that the claim can be written down, converted or bailed in under the law of that
  third country or an agreement with it (n.º 4). -/
  sujeitavelPelaLeiEstrangeira : Bool
  /-- contains the clause of n.º 3. -/
  temClausula : Bool
  /-- n.º 9 a) and b): additional tier 1 or tier 2 instrument. -/
  fundosPropriosAT1ouT2 : Bool
  /-- n.º 10: it is a bond, another debt security, or an "instrumento" that creates or recognises a claim. -/
  instrumentoDeDivida : Bool
  garantiaReal : Bool
  /-- place in the ranking in insolvency; a higher number is paid earlier. -/
  graduacao : Nat

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 3 (vigor 1900-01-01). Whether the instrument is one in which the clause must
be included: the four cumulative conditions. "após 31 de março de 2015" excludes that day. -/
def Contrato.abrangido (c : Contrato) : Bool :=
  !c.excluidoRecapitalizacao && !c.deposito && c.leiPaisTerceiro && decide ((⟨2015, 3, 31⟩ : Date) < c.celebrado)

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 4 (vigor 1900-01-01). Whether n.º 3 is set aside because the powers already
work under the law "desse país terceiro" or an agreement with it. -/
def Contrato.afastadoN4 (c : Contrato) : Bool := c.leiPaisTerceiro && c.sujeitavelPelaLeiEstrangeira

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 7 (vigor 1900-01-01). Whether the Banco de Portugal may release the
institution from n.º 3: the minimum requirement does not exceed what 138-AS n.º 2 a) needs (absorption of the losses),
and the covered claims without the clause are not used to meet it. -/
def dispensaPossivel (requisitoMinimo absorcaoPerdas : Cents) (usaCreditosSemClausula : Bool) : Bool :=
  decide (requisitoMinimo ≤ absorcaoPerdas) && !usaCreditosSemClausula

/-- Source: DL 298/1992 [corpo] art. 145-X n.ºs 9 e 10 (vigor 1900-01-01). Whether the notification of n.º 8 is not open for the
instrument. `graduacao8A` is the rank of the claims of art. 8-A of DL 199/2006. -/
def Contrato.semNotificacao (c : Contrato) (graduacao8A : Nat) : Bool :=
  c.fundosPropriosAT1ouT2 || (c.instrumentoDeDivida && !c.garantiaReal) || decide (c.graduacao ≤ graduacao8A)

/-- Source: DL 298/1992 [corpo] art. 145-X n.ºs 8, 12, 13 e 15 (vigor 1900-01-01). The course of a notification that the clause
cannot be included. -/
structure Notificacao where
  /-- received by the Banco de Portugal. -/
  recebida : Bool
  /-- the institution concludes that n.º 3 cannot be observed, for legal or other reasons, and states them. -/
  indicaFundamentos : Bool
  indicaTipoDeContrato : Bool
  /-- the contract is in a category for which n.º 8 can be used; `true` if none was specified (n.º 15). -/
  categoriaAdmitida : Bool
  /-- n.º 13: the Banco de Portugal found the inclusion feasible and demanded it. -/
  inclusaoExigida : Bool
  /-- n.º 13: the reasonable period given for it is over. -/
  prazoRazoavelDecorrido : Bool

/-- Source: DL 298/1992 [corpo] art. 145-X n.ºs 8, 9, 12, 13 e 15 (vigor 1900-01-01). Whether n.º 3 is suspended: from the
receipt of the notification, without any decision of the Banco de Portugal, until the period to comply with a demand of
inclusion is over. -/
def suspenso (c : Contrato) (graduacao8A : Nat) (n : Notificacao) : Bool :=
  n.recebida && n.indicaFundamentos && n.indicaTipoDeContrato && n.categoriaAdmitida && !c.semNotificacao graduacao8A &&
    !(n.inclusaoExigida && n.prazoRazoavelDecorrido)

/-- Source: DL 298/1992 [corpo] art. 145-X n.ºs 3, 4, 7 e 12 (vigor 1900-01-01). Whether the institution is in breach of the duty
to include the clause. -/
def incumpreClausula (c : Contrato) (dispensada : Bool) (graduacao8A : Nat) (n : Notificacao) : Bool :=
  c.abrangido && !c.afastadoN4 && !dispensada && !suspenso c graduacao8A n && !c.temClausula

/-- If every contract with a claim is an "instrumento de dívida" (wide reading of n.º 10), the notification of n.º 8 is
left only for claims with a security. Those are outside the bail-in up to the value of the security (145-U n.ºs 6 b) and
7), so it would serve only for claims secured in part. -/
theorem notificacao_so_com_garantia (c : Contrato) (g : Nat) (n : Notificacao) (amplo : c.instrumentoDeDivida = true)
    (h : suspenso c g n = true) : c.garantiaReal = true := by
  simp only [suspenso, Contrato.semNotificacao, amplo] at h
  cases hg : c.garantiaReal <;> simp_all

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 6 (vigor 1900-01-01). Whether a claim under the law of a third country is left
out of the amount of own funds and eligible liabilities because the institution, when asked, did not show that the
decision to use the powers of art. 145-I has effect there. -/
def excluidoN6 (c : Contrato) (demonstracaoExigida demonstrou : Bool) : Bool :=
  c.leiPaisTerceiro && demonstracaoExigida && !demonstrou

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 18 (vigor 1900-01-01). Whether n.º 18 lets the claim count for own funds and
eligible liabilities, to the letter: the clause is there, or n.º 4 applies. -/
def relevaLetra (c : Contrato) : Bool := c.temClausula || c.afastadoN4

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 18 (vigor 1900-01-01). The same on the reading limited to the instruments in
which n.º 3 requires the clause. -/
def relevaLimitada (c : Contrato) : Bool := c.temClausula || c.afastadoN4 || !c.abrangido

/-- The readings of n.º 18 differ exactly for instruments without the clause, outside n.º 4, in which n.º 3 did not require
it. -/
theorem leituras_n18 (c : Contrato) :
    relevaLetra c ≠ relevaLimitada c ↔ c.temClausula = false ∧ c.afastadoN4 = false ∧ c.abrangido = false := by
  simp only [relevaLetra, relevaLimitada]
  cases c.temClausula <;> cases c.afastadoN4 <;> cases c.abrangido <;> decide

/-- It depends on the reading, and is not a finding (see the notes in the header). To the letter, a
claim that is not governed by the law of a third country never counts without the clause, although
n.º 3 never requires the clause in it and the exception of n.º 4 can never apply. It counts if n.º
18 is limited to the instruments of n.º 3 (`relevaLimitada`). -/
theorem letra_exclui_lei_portuguesa (c : Contrato) (h : c.leiPaisTerceiro = false) (hc : c.temClausula = false) :
    c.abrangido = false ∧ relevaLetra c = false ∧ relevaLimitada c = true := by
  simp [relevaLetra, relevaLimitada, Contrato.abrangido, Contrato.afastadoN4, h, hc]

/-- On both readings, a release (n.º 7) or a suspension (n.º 12) removes the breach but not the consequence of n.º 18: a
covered claim without the clause does not count. -/
theorem licito_mas_nao_releva (c : Contrato) (g : Nat) (n : Notificacao) (dispensada : Bool)
    (h : c.abrangido = true) (h4 : c.afastadoN4 = false) (hc : c.temClausula = false)
    (hl : dispensada = true ∨ suspenso c g n = true) :
    incumpreClausula c dispensada g n = false ∧ relevaLetra c = false ∧ relevaLimitada c = false := by
  rcases hl with hl | hl <;> simp [incumpreClausula, relevaLetra, relevaLimitada, h, h4, hc, hl]

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 19 (vigor 1900-01-01). Whether the Banco de Portugal can write down, convert or
bail in the claim: the lack of the clause does not prevent it. `sujeitoAosPoderes` = the claim is within those powers by
the other rules. -/
def poderesExerciveis (sujeitoAosPoderes : Bool) (_temClausula : Bool) : Bool := sujeitoAosPoderes

/-- Source: DL 298/1992 [corpo] art. 145-X n.º 16 (vigor 1900-01-01). Whether the Banco de Portugal must assess the impact on
resolvability: in a class of claims of equal rank that includes eligible claims, the claims covered by n.º 8 together with
those excluded, or reasonably likely to be excluded, from the bail-in are more than 10 % of the class. -/
def avaliaImpacto (classeIncluiElegiveis : Bool) (abrangidosN8 excluidosOuProvaveis totalDaClasse : Cents) : Bool :=
  classeIncluiElegiveis && decide (totalDaClasse < 10 * (abrangidosN8 + excluidosOuProvaveis))

/-- Source: DL 298/1992 [corpo] art. 145-X n.ºs 16 e 17 (vigor 1900-01-01). Whether arts. 138-AK and 138-AL (removal of
impediments to resolvability) are applied: the assessment of n.º 16 was due and found that the lack of the clause is a
significant impediment. -/
def aplicaRemocaoImpedimentos (classeIncluiElegiveis : Bool) (abrangidosN8 excluidosOuProvaveis totalDaClasse : Cents)
    (impedimentoSignificativo : Bool) : Bool :=
  avaliaImpacto classeIncluiElegiveis abrangidosN8 excluidosOuProvaveis totalDaClasse && impedimentoSignificativo

end Law.Acts.DL_298_1992.P007
