import Law.Common
import Law.Prazos.Counting
import Law.Publico.Contratos

/-!
# Código dos Contratos Públicos (annex to DL 18/2008), batch 004: arts. 218 to 275

Articles formalized: 218, 219-A, 219-B, 219-C, 219-E, 219-I, 219-J (design and ideas contests), 240, 241-A, 241-B,
241-D (dynamic purchasing systems), 245, 249 (qualification systems), 250-D (reserved contracts), 256, 256-A, 257, 266
(framework agreements and supply contracts), 266-B, 266-C (sale of movables), 270, 273, 274 (administrative
challenges), 275 (subsidised contracts). Nothing in the batch was triaged.

## Modelling choices and readings
* Money is in cents (`Nat`, or `Int` where a difference may be negative). Days are day numbers (`Date.toDays`).
* Periods are counted with `Law.Prazos.cpaEnd`: arts. 470 n.º 1 and 267 n.º 2 send to CPA art. 87 (start day excluded,
  weekends and holidays suspended, end moved to a day on which the service is open) and exclude CPA art. 88. Art. 470
  n.º 3 makes the periods for submitting "propostas", "candidaturas" and "soluções" continuous (flag `true`). Every
  result holds for any calendar `C`, except where a hypothesis on `C` is stated.
* A function of type `Option Nat` giving a closing day returns `none` when the period set is below the legal minimum.
* 219-B n.º 5: the "documentos que materializam os trabalhos de conceção" are not named in art. 470 n.º 3. Both
  readings (continuous by analogy with "propostas"/"candidaturas", or suspended under art. 470 n.º 1) are kept as a flag.
* 219-C: whether the simplified contest (n.º 4) escapes the JOUE notice of n.º 2 is kept as a flag.
* 219-E: "um terço" is read as "at least one third", "dois suplentes" as "at least two".
* 219-J n.º 5: the ceiling is read as the design-contest threshold of the entity (art. 474 n.º 3 b)/c)). The text
  says "os limiares estabelecidos nos n.os 2 e 3", which lists several amounts without saying which applies.
* 249 n.º 1: six months is not "mais de seis meses" (CPA 87 d)), so whether weekends are suspended is kept as a flag.
* 250-D n.º 2 d): a contract made on day `d` is within "os últimos três anos" until the corresponding day three years on.
* 266-B n.º 3: the number of days of publicity is an input; the text does not say how they are counted.
* 274 n.º 2: where a hearing was due but nobody was notified, the text fixes no starting point; the function is `none`.

## Findings
* `participada_contorna_rotacao` (250-D n.º 5): an organisation that itself won a reserved contract from the same entity
  within the last three years is deemed to meet n.º 2 d) if one entity holding any share in it meets n.º 2.
* `n6_sem_aplicacao`, `sem_demonstracao_acima` (256-A): n.º 6 governs "os casos previstos na alínea c)", which is
  revoked, so it never applies; above 139 000 € n.º 1 grants an exception that n.º 3 gives no way to demonstrate.
  N.º 5 likewise still refers to "a declaração" of the revoked subalínea i).

## Left out
Content of notices, programmes and model forms (incl. 240 n.ºs 1 c) and 2, 245 n.ºs 3 and 6), portaria powers, competence
and responsibility rules (241-A n.º 5, 266-B n.º 2, 275 n.º 2), standards of conduct (219-A n.º 4, 219-B n.º 3, 241-B
n.º 4), the award of prizes in 219-I n.º 2, 219-J n.ºs 2, 4 and 7, and the definition of social enterprise (250-D n.º 7).
-/

namespace Law.Acts.DL_18_2008.P004
open Law Law.Prazos Law.Publico.Contratos

/-- Last day of a period in days, or `none` if the period set is shorter than the legal minimum. -/
def fimSeLicito (C : Cal) (continuo : Bool) (minimo inicio n : Nat) : Option Nat :=
  if n < minimo then none else some (cpaEnd C continuo inicio n)

/-- `fim` is no later than `meses` months after `inicio`. -/
def ateMeses (meses : Nat) (inicio fim : Date) : Bool := decide (fim ≤ addMonths inicio meses)

/-! ## Competitive dialogue -/

/-- Source: DL 18/2008 [anexo] art. 218 (vigor 2021-06-20). Competitive dialogue: closing day for proposals when the
entity sets `n` days from the day the invitation was sent; unlawful below 30 days. Continuous days (art. 470 n.º 3). -/
def propostasDialogo (C : Cal) (envioConvite n : Nat) : Option Nat := fimSeLicito C true 30 envioConvite n

/-! ## Design contests -/

inductive Modalidade
  | publico      -- concurso público
  | limitado     -- concurso limitado por prévia qualificação
  | simplificado -- concurso de conceção simplificado
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 219-A n.º 2 (vigor 2018-01-01). Buying by ajuste direto under art. 27 n.º 1 g) the
plans or projects that develop design works requires a prior design contest. -/
def ajusteDiretoConcecaoLicito (aoAbrigo27g desenvolveTrabalhosConcecao concursoPrevio : Bool) : Bool :=
  !(aoAbrigo27g && desenvolveTrabalhosConcecao) || concursoPrevio

/-- Source: DL 18/2008 [anexo] art. 219-A n.ºs 3 and 5 (vigor 2018-01-01). Is the form of contest available? The public
contest always; the restricted one when the nature of the works requires prior assessment of technical capacity; the
simplified one when prizes plus any later ajuste direto payments total at most 75 000 €. -/
def modalidadeLicita (exigeCapacidadeTecnica : Bool) (premios ajusteDireto : Nat) : Modalidade → Bool
  | .publico => true
  | .limitado => exigeCapacidadeTecnica
  | .simplificado => decide (premios + ajusteDireto ≤ 7500000)

/-- Source: DL 18/2008 [anexo] art. 219-B n.º 5 (vigor 2018-01-01). Minimum days for submitting the design works: 30 in
the public and restricted contests, 15 in the simplified one. -/
def minimoTrabalhos : Modalidade → Nat
  | .simplificado => 15
  | _ => 30

/-- Source: DL 18/2008 [anexo] art. 219-B n.º 5 (vigor 2018-01-01). Closing day for the design works when `n` days are
set, counted from `inicio` (the article does not say what starts the period). `continuo`: reading under which art. 470
n.º 3 covers these documents. -/
def fimTrabalhos (C : Cal) (continuo : Bool) (m : Modalidade) (inicio n : Nat) : Option Nat :=
  fimSeLicito C continuo (minimoTrabalhos m) inicio n

/-- Source: DL 18/2008 [anexo] art. 219-B n.º 1 (vigor 2018-01-01). Number of separate applications a competitor with `k`
design works must file; `none` if the terms of reference forbid several works and there is more than one. -/
def candidaturasAutonomas (proibeVarios : Bool) (k : Nat) : Option Nat :=
  if proibeVarios && decide (1 < k) then none else some k

/-- How an element of the application is delivered (219-B n.º 4). -/
inductive Entrega
  | plataforma
  | correioRegistado
  | presencial
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 219-B n.º 4 (vigor 2018-01-01). Is the application excluded for the way an element
was delivered? Post or hand delivery must be allowed by the entity and received by the closing day, with day and hour of
receipt recorded; anonymity must be kept in every case. -/
def excluidaPelaEntrega (e : Entrega) (admitida registada anonima : Bool) (rececao fim : Nat) : Bool :=
  !(anonima && decide (rececao ≤ fim) && (e == .plataforma || (admitida && registada)))

/-- Source: DL 18/2008 [anexo] art. 219-B n.º 2 (vigor 2018-01-01). In every form of contest the authors' identity may be
known and revealed only after the report of art. 219-I n.º 1 has been drawn up (`relatorio`: its day, if any). -/
def identidadeRevelavel (relatorio : Option Nat) (hoje : Nat) : Bool :=
  match relatorio with
  | none => false
  | some r => decide (r ≤ hoje)

/-- The two readings of 219-B n.º 5 are at least ten days apart for the minimum 30-day period, whenever the thirtieth
continuous day is one on which the service is open. -/
theorem trabalhos_leituras (C : Cal) (s : Nat) (h : C.opn (s + 30) = true) :
    cpaEnd C true s 30 + 10 ≤ cpaEnd C false s 30 := by
  have h1 := cpa_weekend_floor C s 30 (by decide)
  have h2 : cpaEnd C true s 30 = s + 30 := by simp [cpaEnd, roll_self _ _ h]
  omega

/-- Source: DL 18/2008 [anexo] art. 219-C n.º 2 (vigor 2026-10-01). Is a JOUE notice required? Yes, unless the entity
expressly states that it will not contract by ajuste direto under art. 27 n.º 1 g) AND the prize expenditure is below the
threshold of art. 474 n.º 3 b) (State) or c) (others). -/
def anuncioJOUE (e : Entidade) (declaraNaoContratar : Bool) (premios : Nat) : Bool :=
  !(declaraNaoContratar && decide (premios < euThr (.bens e)))

structure Publicidade where
  diarioRepublica : Bool
  joue : Bool
  sitioInternet : Bool
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 219-C n.ºs 1, 2 and 4 (vigor 2026-10-01). Minimum publicity by form of contest. The
simplified contest goes at least on the entity's website; `n4Afasta` is the reading under which n.º 4 also displaces the
JOUE notice of n.º 2 (it is read as displacing n.º 1 in any case). -/
def publicidade (n4Afasta : Bool) (e : Entidade) (m : Modalidade) (declaraNaoContratar : Bool) (premios : Nat) :
    Publicidade :=
  match m with
  | .simplificado => ⟨false, !n4Afasta && anuncioJOUE e declaraNaoContratar premios, true⟩
  | _ => ⟨true, anuncioJOUE e declaraNaoContratar premios, false⟩

/-- Source: DL 18/2008 [anexo] art. 219-C n.º 3 (vigor 2026-10-01). Last day to send the "Resultado" notice to the EU
Publications Office: 30 days after the selection decision, only if the contest notice was published in the JOUE. -/
def fimAnuncioResultado (C : Cal) (publicadoJOUE : Bool) (decisao : Nat) : Option Nat :=
  if publicadoJOUE then some (cpaEnd C false decisao 30) else none

/-- For a simplified contest within its 75 000 € ceiling the prize test of n.º 2 b) is always met, so under the reading
that n.º 2 still applies the JOUE notice depends only on whether the entity declares it will not contract, however small
the contract. -/
theorem simplificado_joue (e : Entidade) (x decl : Bool) (p a : Nat)
    (h : modalidadeLicita x p a .simplificado = true) :
    (publicidade false e .simplificado decl p).joue = !decl := by
  have h' : p + a ≤ 7500000 := by simpa [modalidadeLicita] using h
  have : p < euThr (.bens e) := by cases e <;> simp only [euThr] <;> omega
  simp [publicidade, anuncioJOUE, this]

/-- Source: DL 18/2008 [anexo] art. 219-E n.ºs 1 and 2 (vigor 2018-01-01). Is the jury validly composed? Odd number of at
least three full members and two substitutes, or a single member in a simplified contest. If the terms of reference
require specific professional qualifications, at least a third of the members (or the single juror) must hold them. -/
def juriValido (m : Modalidade) (efetivos suplentes habilitados : Nat) (exigeHabilitacoes : Bool) : Bool :=
  ((decide (efetivos % 2 = 1) && decide (3 ≤ efetivos) && decide (2 ≤ suplentes))
    || (m == .simplificado && efetivos == 1))
  && decide (habilitados ≤ efetivos)
  && (!exigeHabilitacoes || decide (efetivos ≤ 3 * habilitados))

/-- Source: DL 18/2008 [anexo] art. 219-E n.º 3 (vigor 2018-01-01). May a jury decision on ranking, or on exclusion for not
following the description in art. 219-D n.º 1 b), still be altered? Never by the contracting entity, which is bound by it;
by the jury only while the competitors' identity is unknown. -/
def deliberacaoAlteravel (pelaEntidade identidadeConhecida : Bool) : Bool := !pelaEntidade && !identidadeConhecida

/-- Source: DL 18/2008 [anexo] art. 219-I n.ºs 5 and 6 (vigor 2018-01-01). Does the selection of a competitor lapse? Only
where specific qualifications are required: proof is due within five days of notification of the selection decision. -/
def selecaoCaduca (C : Cal) (exigeHabilitacoes : Bool) (notificacao : Nat) (entregaDocumentos : Option Nat) : Bool :=
  exigeHabilitacoes &&
    match entregaDocumentos with
    | none => true
    | some d => decide (cpaEnd C false notificacao 5 < d)

/-- Source: DL 18/2008 [anexo] art. 219-I n.ºs 1 and 6 (vigor 2018-01-01). Final selection: the first `k` works of the
jury's binding ranking (`k` fixed in the terms of reference), each lapsed selection passing to the next ranked work. -/
def selecionados {κ : Type} (C : Cal) (exigeHabilitacoes : Bool) (k : Nat) (notificacao : κ → Nat)
    (entrega : κ → Option Nat) (ordenacao : List κ) : List κ :=
  (ordenacao.filter fun c => !selecaoCaduca C exigeHabilitacoes (notificacao c) (entrega c)).take k

/-- Source: DL 18/2008 [anexo] art. 219-I n.º 3 (vigor 2018-01-01). Must this person be notified of the selection decision?
All competitors, and in the restricted contest those excluded as well. -/
def notificarSelecao (m : Modalidade) (excluido : Bool) : Bool := !excluido || m == .limitado

/-- Source: DL 18/2008 [anexo] art. 219-J n.º 3 (vigor 2018-01-01). Ideas contest: closing day for proposals, at least 60
days from publication of the notice. Continuous days (art. 470 n.º 3). -/
def propostasIdeias (C : Cal) (publicacao n : Nat) : Option Nat := fimSeLicito C true 60 publicacao n

/-- Source: DL 18/2008 [anexo] art. 219-J n.º 5 (vigor 2018-01-01). Is the prize lawful? It must be reasonable and not
exceed the art. 474 threshold (read as that for design contests of the entity). -/
def premioIdeiasLicito (e : Entidade) (razoavel : Bool) (premio : Nat) : Bool :=
  razoavel && decide (premio ≤ euThr (.bens e))

/-- Source: DL 18/2008 [anexo] art. 219-J n.º 6 (vigor 2018-01-01). The chosen idea's intellectual property passes to the
entity once the competitor has accepted and the prize has been paid. -/
def direitosTransferidos (escolhida aceite premioPago : Bool) : Bool := escolhida && aceite && premioPago

/-- Source: DL 18/2008 [anexo] art. 219-J n.º 8 (vigor 2018-01-01). May the winner develop the project further by ajuste
direto? Only if the notice provided for it and the winner meets the notice's technical and financial requirements. -/
def desenvolvimentoPorAjusteDireto (vencedor previstoNoAnuncio capacidadeDemonstrada : Bool) : Bool :=
  vencedor && previstoNoAnuncio && capacidadeDemonstrada

/-- An ideas prize of exactly the threshold is lawful (not above it), yet is the only lawful amount that calls for a JOUE
notice from an entity that will not contract (219-C asks for "inferior", 219-J n.º 5 for "não exceder"). -/
theorem premio_no_limiar (e : Entidade) (p : Nat) (h : premioIdeiasLicito e true p = true) :
    anuncioJOUE e true p = true ↔ p = euThr (.bens e) := by
  simp [premioIdeiasLicito, anuncioJOUE] at *; omega

/-! ## Dynamic purchasing systems -/

/-- Source: DL 18/2008 [anexo] art. 240 n.º 1 a) (vigor 2018-01-01). Lawful duration of a dynamic purchasing system: up to
four years, longer only in duly reasoned exceptional cases. -/
def duracaoSADLicita (inicio fim : Date) (excecionalFundamentado : Bool) : Bool :=
  ateMeses 48 inicio fim || excecionalFundamentado

/-- Source: DL 18/2008 [anexo] art. 240 n.º 1 b) (vigor 2018-01-01). Is the programme's clause on the initial period for
applications in order? If the date of the first invitation is foreseeable, a period of at least 30 days must be set. -/
def prazoInicialSADLicito (dataConvitePrevisivel : Bool) (prazo : Option Nat) : Bool :=
  match prazo with
  | none => !dataConvitePrevisivel
  | some n => !dataConvitePrevisivel || decide (30 ≤ n)

/-- Source: DL 18/2008 [anexo] art. 240 n.º 3 (vigor 2018-01-01). Are the procedure documents properly available? In full,
free and directly on the platform, on every day until the system closes. -/
def pecasDisponiveis (integral gratuitaDireta : Bool) (ultimoDiaDisponivel encerramento : Nat) : Bool :=
  integral && gratuitaDireta && decide (encerramento ≤ ultimoDiaDisponivel)

/-- Source: DL 18/2008 [anexo] art. 241-A n.ºs 1 and 2 (vigor 2018-01-01). Is the candidate admitted? Every candidate who
meets the minimum requirements while the system lasts, including one who applies after the initial period, provided the
application then follows the programme's rules. -/
def admitidoSAD (cumpreRequisitos respeitaPrograma : Bool) (candidatura fimPrazoInicial fimSistema : Nat) : Bool :=
  cumpreRequisitos && decide (candidatura ≤ fimSistema) &&
    (decide (candidatura ≤ fimPrazoInicial) || respeitaPrograma)

/-- Source: DL 18/2008 [anexo] art. 241-A n.ºs 3 and 4 (vigor 2018-01-01). May a late application be analysed in `n` days?
Up to 10; up to 15 if further documents must be examined or the application is manifestly complex; longer still if the
entity extends and sends no invitation under the system during that time. -/
def analiseTempestiva (documentacaoAdicional manifestaComplexidade prorrogadoN4 convitesEntretanto : Bool) (n : Nat) :
    Bool :=
  decide (n ≤ 10) || ((documentacaoAdicional || manifestaComplexidade) && decide (n ≤ 15))
    || (prorrogadoN4 && !convitesEntretanto)

/-- Source: DL 18/2008 [anexo] art. 241-B n.ºs 1 and 2 (vigor 2018-01-01). Must this candidate be invited? Those qualified
on the day of the decision to contract; if the system is split into lots, only those qualified for the lot concerned. -/
def aConvidar (qualificadoNaDecisao sistemaEmLotes qualificadoNoLote : Bool) : Bool :=
  qualificadoNaDecisao && (!sistemaEmLotes || qualificadoNoLote)

structure ConviteSAD where
  identificaSistema : Bool
  prazo : Nat
  criterioAdjudicacao : Bool
  indicaCaucao : Bool

/-- Source: DL 18/2008 [anexo] art. 241-B n.º 3 (vigor 2018-01-01). Is the invitation complete and lawful? It names the
system, gives at least 10 days for proposals, states the award criterion and, if a caução is required, its amount and
form. -/
def conviteSADLicito (caucaoExigivel : Bool) (v : ConviteSAD) : Bool :=
  v.identificaSistema && decide (10 ≤ v.prazo) && v.criterioAdjudicacao && (!caucaoExigivel || v.indicaCaucao)

/-- Source: DL 18/2008 [anexo] art. 241-D (vigor 2018-01-01). Last day for an admitted candidate to hand in an updated
DEUCP: five days from the request, which may be made at any time while the system lasts, but only if the DEUCP was
submitted when the system was set up. -/
def fimAtualizacaoDEUCP (C : Cal) (admitido sistemaVigente deucpNaInstituicao : Bool) (pedido : Nat) : Option Nat :=
  if admitido && sistemaVigente && deucpNaInstituicao then some (cpaEnd C false pedido 5) else none

/-! ## Qualification systems -/

inductive ProcedimentoQualificacao | limitadoPreviaQualificacao | negociacao | outro
  deriving DecidableEq, Repr
inductive ContratoQualificacao | empreitada | locacaoOuAquisicaoMoveis | servicos | outro
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 245 n.º 1 (vigor 2026-10-01). May a qualification system be set up? Only by an art. 7
n.º 1 entity, for contracts directly and mainly about water, energy, transport or postal activities, for restricted
contests or negotiation procedures, and for works, lease or purchase of movables, or services. -/
def podeInstituirQualificacao (entidadeArt7 diretaPrincipalmenteSetores : Bool) (p : ProcedimentoQualificacao)
    (c : ContratoQualificacao) : Bool :=
  entidadeArt7 && diretaPrincipalmenteSetores && p != .outro && c != .outro

/-- Source: DL 18/2008 [anexo] art. 245 n.ºs 2, 4 and 5 (vigor 2026-10-01). Number of times the Diário da República and JOUE
notices are published for a system lasting `meses` months: once, plus once for each further year begun if the system lasts
more than three years. -/
def publicacoesQualificacao (meses : Nat) : Nat := if 36 < meses then 1 + (meses - 1) / 12 else 1

/-- Cliff at three years: up to 36 months one publication suffices, one month more requires at least four. -/
theorem publicacoes_salto (m : Nat) :
    (m ≤ 36 → publicacoesQualificacao m = 1) ∧ (37 ≤ m → 4 ≤ publicacoesQualificacao m) := by
  unfold publicacoesQualificacao; constructor <;> intro h <;> split <;> omega

/-- End of a period of six months from `t`. `suspende`: reading under which its days are counted without weekends and
holidays, since six months is not "mais de seis meses" (CPA 87 c), d)). -/
def fimSeisMeses (C : Cal) (suspende : Bool) (t : Date) : Nat :=
  cpaEnd C (!suspende) t.toDays ((addMonths t 6).toDays - t.toDays)

inductive EstadoPedido | deferido | indeferido | pendente
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 249 n.º 1 (vigor 1900-01-01). Status on day `hoje` of a request for qualification filed
on `apresentacao`: a decision counts if taken within six months; after that silence amounts to approval. -/
def estadoPedido (C : Cal) (suspende : Bool) (apresentacao : Date) (decisao : Option (Nat × Bool)) (hoje : Nat) :
    EstadoPedido :=
  let fim := fimSeisMeses C suspende apresentacao
  match decisao with
  | some (dia, favoravel) =>
    if dia ≤ fim ∧ dia ≤ hoje then (if favoravel then .deferido else .indeferido)
    else if fim < hoje then .deferido else .pendente
  | none => if fim < hoje then .deferido else .pendente

/-- Source: DL 18/2008 [anexo] art. 249 n.º 2 (vigor 1900-01-01). A refusal must give reasons based on the applicable rules
and criteria and be communicated. -/
def indeferimentoRegular (fundamentadoNasRegras comunicado : Bool) : Bool := fundamentadoNasRegras && comunicado

/-- Source: DL 18/2008 [anexo] art. 249 n.º 3 (vigor 1900-01-01). A qualification may be revoked only for later
non-compliance with the applicable rules or criteria, even if it results from their being updated. -/
def podeRevogarQualificacao (incumpreRegras superveniente : Bool) : Bool := incumpreRegras && superveniente

/-- The two ways of counting the six months always give different days: with suspension, tacit approval comes later for
every filing date and every calendar. -/
theorem seis_meses_leituras (C : Cal) (t : Date) (hv : t.valid = true) (hy : 1 ≤ t.y) :
    fimSeisMeses C false t < fimSeisMeses C true t := by
  obtain ⟨h1, h2⟩ := six_months_span t hv hy
  unfold fimSeisMeses
  exact cpa_cliff C _ _ _ (by omega) (by unfold W; omega)

/-! ## Reserved contracts (annex X services) -/

structure Organizacao where
  missaoServicoPublico : Bool        -- n.º 2 a)
  reinvesteLucros : Bool             -- n.º 2 b), incl. distribution on participatory grounds
  participacao : Bool                -- n.º 2 c): workers' capital or participatory management
  contratosAnteriores : List Date    -- dates of earlier art. 250-D contracts with the same entity

/-- Source: DL 18/2008 [anexo] art. 250-D n.º 2 d) (vigor 2021-06-20). On day `hoje`, has the organisation made no contract
under this article with the same entity in the last three years? -/
def semContratoRecente (o : Organizacao) (hoje : Date) : Bool :=
  o.contratosAnteriores.all fun d => decide (hoje < d) || decide (addMonths d 36 ≤ hoje)

/-- Source: DL 18/2008 [anexo] art. 250-D n.º 2 (vigor 2021-06-20). The four cumulative requirements a) to d). -/
def requisitosProprios (o : Organizacao) (hoje : Date) : Bool :=
  o.missaoServicoPublico && o.reinvesteLucros && o.participacao && semContratoRecente o hoje

/-- Source: DL 18/2008 [anexo] art. 250-D n.º 5 (vigor 2021-06-20). Requirements deemed met through the entities that set up
or hold a share in the organisation: some of them, alone or together, meet a), b) and c), and none of those relied on has
a recent contract. -/
def requisitosPorParticipantes (participantes : List Organizacao) (hoje : Date) : Bool :=
  let q := participantes.filter fun p => semContratoRecente p hoje
  q.any (·.missaoServicoPublico) && q.any (·.reinvesteLucros) && q.any (·.participacao)

/-- Source: DL 18/2008 [anexo] art. 250-D n.ºs 1, 2, 5 and 6 (vigor 2021-06-20). May the organisation take part in a
procedure reserved under this article? The services must be health, social, education or cultural services listed in annex
X; n.º 2 must be met directly or through n.º 5. Social enterprises (n.ºs 6-7) face the same test. -/
def podeParticiparReservado (servicoAnexoX : Bool) (o : Organizacao) (participantes : List Organizacao) (hoje : Date) :
    Bool :=
  servicoAnexoX && (requisitosProprios o hoje || requisitosPorParticipantes participantes hoje)

/-- Source: DL 18/2008 [anexo] art. 250-D n.ºs 3 and 4 (vigor 2021-06-20). A reserved contract may last at most three years
and the notice must refer to the article. -/
def contratoReservadoLicito (inicio fim : Date) (anuncioRefereArtigo : Bool) : Bool :=
  ateMeses 36 inicio fim && anuncioRefereArtigo

/-- FINDING (250-D n.º 5). Whatever contracts an organisation already holds from the same entity, it may take part again if
a single entity holding a share in it meets n.º 2 itself. N.º 5 deems "os requisitos previstos no n.º 2" met, d) included,
and sets no minimum holding. -/
theorem participada_contorna_rotacao (o p : Organizacao) (outros : List Organizacao) (hoje : Date)
    (hp : requisitosProprios p hoje = true) :
    podeParticiparReservado true o (p :: outros) hoje = true := by
  simp [requisitosProprios] at hp
  simp [podeParticiparReservado, requisitosPorParticipantes, hp]

/-- The bar of n.º 2 d) runs from the making of the contract, not its end. An organisation with one earlier contract of
lawful length, starting on the day it was made, meets d) on the expiry day only if the contract lasted the full three
years: after a longest-possible contract there is no waiting time, after a shorter one there is. -/
theorem rotacao_no_termo (o : Organizacao) (d fim : Date) (ho : o.contratosAnteriores = [d]) (hi : d ≤ fim)
    (hl : ateMeses 36 d fim = true) :
    semContratoRecente o fim = true ↔ fim.key = (addMonths d 36).key := by
  have hi' : d.key ≤ fim.key := hi
  have hl' : fim.key ≤ (addMonths d 36).key := by simpa [ateMeses] using hl
  have h1 : (fim < d) ↔ fim.key < d.key := Iff.rfl
  have h2 : (addMonths d 36 ≤ fim) ↔ (addMonths d 36).key ≤ fim.key := Iff.rfl
  simp only [semContratoRecente, ho, List.all_cons, List.all_nil, Bool.and_true, Bool.or_eq_true, decide_eq_true_eq,
    h1, h2]
  omega

/-! ## Framework agreements -/

/-- Source: DL 18/2008 [anexo] art. 256 n.ºs 1 to 3 (vigor 2018-01-01). Lawful term of a framework agreement, `fim` including
all express or tacit extensions: up to four years; longer only if the caderno de encargos fixes it, it is necessary or
convenient given the nature of the performances or conditions of execution, it is reasoned, and it does not abuse or
distort competition (art. 252 n.º 2). -/
def vigenciaAcordoQuadroLicita (inicio fim : Date)
    (fixadaNoCaderno necessariaOuConveniente fundamentada respeitaConcorrencia : Bool) : Bool :=
  ateMeses 48 inicio fim ||
    (fixadaNoCaderno && necessariaOuConveniente && fundamentada && respeitaConcorrencia)

/-- Source: DL 18/2008 [anexo] art. 256 n.º 4 (vigor 2018-01-01). May a call-off procedure or contract go ahead on day
`hoje`? Once the framework agreement has ended, only if the procedure had begun or the contract had been made before. -/
def prossegueAposExtincao (extincao : Option Nat) (inicioProcedimentoOuContrato hoje : Nat) : Bool :=
  match extincao with
  | none => true
  | some x => decide (hoje ≤ x) || decide (inicioProcedimentoOuContrato ≤ x)

/-- Form of framework agreement: art. 252 n.º 1 a) (all aspects settled) or b) (some left open). -/
inductive ModalidadeAQ | a | b
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 256-A n.º 2 (vigor 2026-10-01). Unit price of the framework agreement to be compared:
under form a) the price of the last purchase made under it; under form b) the lowest price suppliers quoted in call-off
procedures. `none` if there is no such price yet. -/
def precoAQ (m : ModalidadeAQ) (ultimaAquisicao : Option Nat) (precosIndicados : List Nat) : Option Nat :=
  match m with
  | .a => ultimaAquisicao
  | .b => precosIndicados.min?

/-- How the better price may be shown (256-A n.º 3). Alínea c) is revoked. -/
inductive Demonstracao
  | faturaProForma   -- a): pro-forma invoice or equivalent, plus a declaration of equal features and quality
  | atributos        -- b) ii): document with a simplified version of the proposal's attributes
  | alineaC          -- c) [Revogada]
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 256-A n.º 3 (vigor 2026-10-01). Means of showing the better price, by contract price: a)
up to 5000 €; b) up to the amount of art. 474 n.º 3 b) (139 000 €, the State figure, whatever the entity); c) revoked. -/
def demonstracaoAdmissivel (preco : Nat) : Demonstracao → Bool
  | .faturaProForma => decide (preco ≤ 500000)
  | .atributos => decide (preco ≤ euThr (.bens .estado))
  | .alineaC => false

/-- Source: DL 18/2008 [anexo] art. 256-A n.ºs 1, 3 and 8 (vigor 2026-10-01). Is the entity released from the framework
agreement for this purchase? It must cover movables or services, the framework unit price must be at least 10 % above the
price shown for an object of equal features and quality, the showing must use a means n.º 3 admits, and the invited entity
may not be a party to the framework agreement. Unit prices and contract price in cents. -/
def excecaoVinculacao (movelOuServico mesmasCaracteristicas convidadaCocontratante : Bool) (aq : Option Nat)
    (precoUnitario precoContratual : Nat) (d : Demonstracao) : Bool :=
  movelOuServico && mesmasCaracteristicas && !convidadaCocontratante && demonstracaoAdmissivel precoContratual d &&
    match aq with
    | none => false
    | some q => decide (11 * precoUnitario ≤ 10 * q)

inductive Seguimento
  | adjudicacaoSobreFatura       -- n.º 4
  | documentosValemComoProposta  -- n.º 5
  | procedimentoParteII          -- n.º 6
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 256-A n.ºs 4 to 6 (vigor 2026-10-01). What follows once n.º 1 is shown: award directly on
the invoice; documents treated as a proposal; or, for alínea c), the ordinary Part II procedure, with the invited entity
bound to bid no more than the price declared. -/
def seguimento : Demonstracao → Seguimento
  | .faturaProForma => .adjudicacaoSobreFatura
  | .atributos => .documentosValemComoProposta
  | .alineaC => .procedimentoParteII

/-- Source: DL 18/2008 [anexo] art. 256-A n.º 7 (vigor 2026-10-01). Form b) only: does the showing end the call-off without
award (with the notice of art. 79 n.º 2)? The decision to contract must be taken together with the one to send the
invitation to the outside entity. -/
def semAdjudicacaoNoAQ (m : ModalidadeAQ) (decisoesSimultaneas demonstrado : Bool) : Bool :=
  m == .b && decisoesSimultaneas && demonstrado

/-- FINDING (256-A n.º 6). N.º 6 applies to "os casos previstos na alínea c)", which is revoked: no admissible showing ever
leads to the procedure it prescribes. -/
theorem n6_sem_aplicacao (preco : Nat) (d : Demonstracao) (h : demonstracaoAdmissivel preco d = true) :
    seguimento d ≠ .procedimentoParteII := by
  cases d <;> simp_all [demonstracaoAdmissivel, seguimento]

/-- FINDING (256-A n.º 3). For a contract above 139 000 € no means of showing the better price is left, so the exception of
n.º 1, which states no value limit, can never be used, however large the saving. -/
theorem sem_demonstracao_acima (mv cc co : Bool) (aq : Option Nat) (p preco : Nat) (d : Demonstracao)
    (h : 13900000 < preco) : excecaoVinculacao mv cc co aq p preco d = false := by
  have : demonstracaoAdmissivel preco d = false := by
    cases d <;> simp [demonstracaoAdmissivel, euThr] <;> omega
  simp [excecaoVinculacao, this]

/-- Source: DL 18/2008 [anexo] art. 257 n.ºs 1 and 4 (vigor 2018-01-01). Which contracting entities may call off under the
framework agreement? Its parties, and entities joining later if the programme or invitation allowed joining and identified
them sufficiently, for example by general categories or area. -/
def entidadePodeContratar (parte adere adesaoPrevista identificadaSuficientemente : Bool) : Bool :=
  parte || (adere && adesaoPrevista && identificadaSuficientemente)

/-- Source: DL 18/2008 [anexo] art. 257 n.ºs 1 and 9 (vigor 2018-01-01). May this supplier be awarded a call-off contract? It
must be a party, and is suspended while its qualification documents are not updated in the electronic system, if any. -/
def cocontratantePodeContratar (parte sistemaEletronico documentosAtualizados : Bool) : Bool :=
  parte && (!sistemaEletronico || documentosAtualizados)

/-- Source: DL 18/2008 [anexo] art. 257 n.º 8 (vigor 2018-01-01). Must the awarded party file qualification documents? Not
where the electronic system of n.º 7 is available, whose use is then compulsory. -/
def habilitacaoExigida (sistemaEletronico : Bool) : Bool := !sistemaEletronico

/-- Source: DL 18/2008 [anexo] art. 257 n.ºs 2 and 3 (vigor 2018-01-01). May a call-off contract depart from the framework
terms? Never substantially. Goods or services may be updated if the caderno de encargos says so, the type of performance
and aims of the specifications are kept, and technological innovation justifies it. -/
def alteracaoPermitida (substancial atualizaCaracteristicas previstoNoCaderno mantemTipoEObjetivos inovacao : Bool) :
    Bool :=
  !substancial && (!atualizaCaracteristicas || (previstoNoCaderno && mantemTipoEObjetivos && inovacao))

/-- Source: DL 18/2008 [anexo] art. 257 n.ºs 5 and 6 (vigor 2018-01-01). May electronic catalogues be used, and may an object
combining different types of performance be defined? Only if the framework agreement expressly provides for catalogues and
their rules; a combination also needs every item to be in the catalogue. -/
def catalogoPermitido (possibilidadeERegrasPrevistas combinaPrestacoes disponiveisNoCatalogo : Bool) : Bool :=
  possibilidadeERegrasPrevistas && (!combinaPrestacoes || disponiveisNoCatalogo)

/-- Source: DL 18/2008 [anexo] art. 257 n.º 10 (vigor 2018-01-01). Minimum number of entities invited to a consulta prévia:
three (art. 114 n.º 1), but under a framework agreement whatever number its caderno de encargos yields (art. 259 n.º 2). -/
def minimoConvidados (aoAbrigoAcordoQuadro : Bool) (segundoCaderno : Nat) : Nat :=
  if aoAbrigoAcordoQuadro then segundoCaderno else 3

/-- Source: DL 18/2008 [anexo] art. 266 (vigor 1900-01-01). Public supply contracts (framework agreements of central
purchasing bodies, art. 261 c)) may last at most four years. Read as a specific rule, so the exception of art. 256 n.º 2
is not brought in by art. 264, which refers to the framework rules only for what is not specifically regulated. -/
def vigenciaAprovisionamentoLicita (inicio fim : Date) : Bool := ateMeses 48 inicio fim

/-! ## Disposal of movables -/

/-- Source: DL 18/2008 [anexo] art. 266-B n.ºs 1, 3 and 5 (vigor 2018-01-01). May the sale of a surplus item be started? The
service must not need it, it must have been advertised on the public contracts portal for at least five days, and no other
entity may have shown interest. -/
def podePromoverAlienacao (servicoCarece : Bool) (diasNoPortal : Nat) (manifestacaoDeInteresse : Bool) : Bool :=
  !servicoCarece && decide (5 ≤ diasNoPortal) && !manifestacaoDeInteresse

/-- Source: DL 18/2008 [anexo] art. 266-B n.º 4 (vigor 2018-01-01). Must the culture services be told? Yes for works of art,
objects of historical interest, collectors' items, antiques and the like, unless they are classified cultural heritage
(art. 266-A n.º 3 b)), which is outside this regime. -/
def comunicarCultura (arteHistoriaColecaoAntiguidade patrimonioCultural : Bool) : Bool :=
  arteHistoriaColecaoAntiguidade && !patrimonioCultural

/-- Who acquires the goods (266-C n.ºs 3 a) and 5). -/
inductive Adquirente
  | entidadeArt2n1       -- contracting entity of art. 2 n.º 1
  | outraAdjudicante     -- any other contracting entity
  | ipss                 -- instituição particular de solidariedade social
  | utilidadePublicaAdm  -- pessoa coletiva de utilidade pública administrativa
  | outro
  deriving DecidableEq, Repr

def Adquirente.adjudicante : Adquirente → Bool
  | .entidadeArt2n1 | .outraAdjudicante => true
  | _ => false

/-- Source: DL 18/2008 [anexo] art. 266-C n.ºs 1 to 3 (vigor 2018-01-01). May the goods be sold by direct negotiation instead
of public auction? After valuation, if the buyer is a contracting entity, the goods are worth less than 30 000 €, or ajuste
direto would be open on material grounds (such as imperative urgency or a deserted auction). Value in cents. -/
def negociacaoDiretaLicita (avaliado : Bool) (a : Adquirente) (valor : Nat) (fundamentoMaterial : Bool) : Bool :=
  avaliado && (a.adjudicante || decide (valor < 3000000) || fundamentoMaterial)

/-- Source: DL 18/2008 [anexo] art. 266-C n.ºs 4 and 5 (vigor 2018-01-01). May the goods be given away? For reasoned public
interest; services of the direct or indirect State administration also need a favourable opinion of the Direção-Geral do
Tesouro e Finanças, unless the recipient is an art. 2 n.º 1 entity, an IPSS or a body of administrative public utility. -/
def alienacaoGratuitaLicita (interessePublicoFundamentado estadoDiretaOuIndireta parecerFavoravel : Bool)
    (a : Adquirente) : Bool :=
  interessePublicoFundamentado &&
    (!estadoDiretaOuIndireta || parecerFavoravel ||
      a == .entidadeArt2n1 || a == .ipss || a == .utilidadePublicaAdm)

/-- Source: DL 18/2008 [anexo] art. 266-C n.º 6 (vigor 2018-01-01). Sale proceeds of entities of the direct State
administration, absent other legal provision, in quarter-cents: (share kept by the selling service, share handed to the
Treasury). The service keeps 25 % of the proceeds; the rest goes to the Treasury after deducting the costs of sale. -/
def repartirProduto (produto encargos : Int) : Int × Int := (produto, 3 * produto - 4 * encargos)

/-- The service's 25 % is taken on the gross proceeds, so costs fall only on the Treasury: its share is nil or negative once
costs reach 75 % of the proceeds, while the service still keeps its quarter. -/
theorem encargos_so_no_estado (produto encargos : Int) :
    (repartirProduto produto encargos).1 = produto ∧
    ((repartirProduto produto encargos).2 ≤ 0 ↔ 75 * produto ≤ 100 * encargos) := by
  simp only [repartirProduto, true_and]; omega

/-! ## Administrative challenges -/

/-- Source: DL 18/2008 [anexo] art. 270 (vigor 1900-01-01). Last day to challenge a decision in the formation of a public
contract: five days from its notification; but, "sem prejuízo" of arts. 138 n.º 3 and 177 n.º 3, three days from
publication of the list for someone left off the list of competitors or candidates. CPA 87 counting, no dilação
(art. 267 n.º 2). `inicio` is the day of notification or of publication of the list. -/
def fimImpugnacao (C : Cal) (omissaoDaLista : Bool) (inicio : Nat) : Nat :=
  cpaEnd C false inicio (if omissaoDaLista then 3 else 5)

/-- The decision challenged (273). -/
inductive Objeto
  | qualificacao
  | adjudicacao
  | rejeicao (impugnada : Objeto)  -- rejection of an earlier challenge to `impugnada`
  | outra
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 273 (vigor 1900-01-01). Must the other candidates or competitors be heard? Yes when the
challenge is to the qualification decision, the award, or the rejection of a challenge to either. -/
def audienciaDevida : Objeto → Bool
  | .qualificacao | .adjudicacao => true
  | .rejeicao .qualificacao | .rejeicao .adjudicacao => true
  | _ => false

/-- Source: DL 18/2008 [anexo] art. 273 (vigor 1900-01-01). Last day for the competent body to notify them: two days after the
challenge is filed. -/
def fimNotificacaoContrainteressados (C : Cal) (apresentacao : Nat) : Nat := cpaEnd C false apresentacao 2

/-- Source: DL 18/2008 [anexo] art. 273 (vigor 1900-01-01). Last day for them to comment: five days from notification. -/
def fimAudiencia (C : Cal) (notificacao : Nat) : Nat := cpaEnd C false notificacao 5

/-- Source: DL 18/2008 [anexo] art. 274 n.ºs 1 and 2 (vigor 1900-01-01). Last day to decide the challenge: five days from
filing or, where a hearing is due, from the end of the hearing period. `notificacao`: day the (last) counterparty was
notified; if a hearing was due and nobody was notified the text gives no date (`none`). -/
def fimDecisao (C : Cal) (o : Objeto) (apresentacao : Nat) (notificacao : Option Nat) : Option Nat :=
  if audienciaDevida o then notificacao.map fun n => cpaEnd C false (fimAudiencia C n) 5
  else some (cpaEnd C false apresentacao 5)

inductive EstadoImpugnacao | decidida | rejeitadaPorSilencio | pendente
  deriving DecidableEq, Repr

/-- Source: DL 18/2008 [anexo] art. 274 n.º 1 (vigor 1900-01-01). Status of the challenge on day `hoje`: silence past the last
day to decide amounts to rejection. -/
def estadoImpugnacao (fim decisao : Option Nat) (hoje : Nat) : EstadoImpugnacao :=
  let silencio := match fim with
    | none => false
    | some f => decide (f < hoje) && (match decisao with | none => true | some d => decide (f < d))
  if silencio then .rejeitadaPorSilencio
  else match decisao with
    | some d => if d ≤ hoje then .decidida else .pendente
    | none => .pendente

/-- If the counterparties are notified in time, a challenge with a hearing is decided or tacitly rejected within twelve
business days of filing (2 + 5 + 5), on any calendar without tolerância de ponto. -/
theorem decisao_doze_dias (C : Cal) (hT : ∀ z, C.tol z = false) (hA : Adequate C.biz) (o : Objeto)
    (ho : audienciaDevida o = true) (s n f : Nat) (hn : n ≤ fimNotificacaoContrainteressados C s)
    (hf : fimDecisao C o s (some n) = some f) : f ≤ addC C.biz s 12 := by
  simp only [fimDecisao, ho, ↓reduceIte, Option.map_some, Option.some.injEq, fimAudiencia] at hf
  rw [cpa_transfer_idle C hT hA _ 4, cpa_transfer_idle C hT hA _ 4] at hf
  rw [fimNotificacaoContrainteressados, cpa_transfer_idle C hT hA _ 1] at hn
  rw [← hf, ← addC_add, show 12 = 2 + (5 + 5) from rfl, addC_add C.biz s 2 (5 + 5)]
  exact addC_mono_s _ hn _

/-- If the body notifies them late, the last day to decide (and so the tacit rejection) moves with the notification: it is
never less than ten days after it. -/
theorem decisao_segue_notificacao (C : Cal) (o : Objeto) (ho : audienciaDevida o = true) (s n f : Nat)
    (hf : fimDecisao C o s (some n) = some f) : n + 10 ≤ f := by
  simp only [fimDecisao, ho, ↓reduceIte, Option.map_some, Option.some.injEq, fimAudiencia] at hf
  have h1 := cpa_ge_cont C n 5
  have h2 := cpa_ge_cont C (cpaEnd C false n 5) 5
  omega

/-! ## Subsidised contracts -/

/-- A contract made by an entity outside arts. 2 and 7. Amounts in cents. -/
structure ContratoSubsidiado where
  preco : Nat
  /-- Direct subsidy from contracting entities. -/
  subsidio : Nat
  /-- Part of the subsidy subject to repayment. -/
  reembolsavel : Nat

/-- Source: DL 18/2008 [anexo] art. 275 n.º 1 a) (vigor 2026-10-01). Works contract caught: directly subsidised for more than
50 % of its price, price at or above 5 404 000 €, and an annex XI construction activity or a hospital, sports, leisure,
school, university or administrative building. -/
def empreitadaSubsidiada (c : ContratoSubsidiado) (atividadeAnexoXI obraTipificada : Bool) : Bool :=
  decide (c.preco < 2 * c.subsidio) && decide (euThr .obras ≤ c.preco) && (atividadeAnexoXI || obraTipificada)

/-- Source: DL 18/2008 [anexo] art. 275 n.º 1 b) (vigor 2026-10-01). Services contract caught: directly subsidised for more
than 50 % of its price, price at or above 216 000 €, and associated with a works contract within alínea a). -/
def servicosSubsidiados (c : ContratoSubsidiado) (associadoAEmpreitadaDaAlineaA : Bool) : Bool :=
  decide (c.preco < 2 * c.subsidio) && decide (euThr (.bens .outra) ≤ c.preco) && associadoAEmpreitadaDaAlineaA

/-- Source: DL 18/2008 [anexo] art. 275 n.º 3 (vigor 2026-10-01). Exception: financed by subsidies of which at least 85 % is
subject to repayment. -/
def excecaoReembolso (c : ContratoSubsidiado) : Bool := decide (85 * c.subsidio ≤ 100 * c.reembolsavel)

/-- Source: DL 18/2008 [anexo] art. 275 n.ºs 1 and 3 (vigor 2026-10-01). Does Part II of the Code apply to a subsidised works
contract made by an entity outside arts. 2 and 7? -/
def parteIIAplicaEmpreitada (c : ContratoSubsidiado) (atividadeAnexoXI obraTipificada : Bool) : Bool :=
  empreitadaSubsidiada c atividadeAnexoXI obraTipificada && !excecaoReembolso c

/-- Source: DL 18/2008 [anexo] art. 275 n.ºs 1 and 3 (vigor 2026-10-01). Does Part II apply to a subsidised services contract
made by an entity outside arts. 2 and 7? -/
def parteIIAplicaServicos (c : ContratoSubsidiado) (associadoAEmpreitadaDaAlineaA : Bool) : Bool :=
  servicosSubsidiados c associadoAEmpreitadaDaAlineaA && !excecaoReembolso c

/-- The test looks at the repayable share of the subsidy, not at the aid left once it is repaid. At the same 10 000 000 €
price, a works contract fully subsidised and 85 % repayable (1 500 000 € kept) is outside Part II, while one subsidised at
51 % and 84 % repayable (816 000 € kept) is inside. -/
theorem menos_ajuda_mais_regras :
    let a : ContratoSubsidiado := ⟨1000000000, 1000000000, 850000000⟩
    let b : ContratoSubsidiado := ⟨1000000000, 510000000, 428400000⟩
    b.subsidio - b.reembolsavel < a.subsidio - a.reembolsavel ∧
    parteIIAplicaEmpreitada a true false = false ∧ parteIIAplicaEmpreitada b true false = true := by
  decide

end Law.Acts.DL_18_2008.P004
