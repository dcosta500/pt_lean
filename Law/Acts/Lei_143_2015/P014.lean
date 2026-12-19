import Law.Common

/-!
# Lei 143/2015 (Regime Jurídico do Processo de Adoção, anexo): final phase, deadlines, post-adoption, international adoption

## Articles formalized (source: `Lei 143/2015 [anexo]`, text in `data/dre.sqlite3`)
* art. 51 (provisional curatorship: who requests it and when the Ministério Público must step in),
* art. 52 (when the adoption may be requested; mandatory reassessment after three months; no notification of the
  biological parents),
* art. 53 (contents of the initial application; 15-day deadline, extendable once, for the report),
* art. 59 (default 10-day deadline, 2-day deadline, three-month overrun reporting),
* art. 60 (post-adoption follow-up: trigger, age limit 18, extension to 21),
* art. 68 (accreditation / authorisation of mediators; criminal frame of n.º 3),
* art. 70 (30-day decision; mandatory content; notification and publication),
* art. 79 (international adoption into Portugal: 5-day communication, pre-adoption vs post-adoption follow-up),
* art. 84 (channel and 10-day assessment of a foreign candidacy),
* art. 87 (minimum 30-day stay in Portugal when the host country has no pre-adoption period),
* art. 90 (automatic effect vs recognition of a foreign adoption decision; appeal).

## Modelling choices and readings
* Periods are counted as whole days (or months) elapsed since the trigger; "decorridos N dias" holds once `N ≤ elapsed`;
  a deadline "no prazo de N dias" is met when the act happens at `elapsed ≤ N`. Calendar counting rules are not applied.
* Facts left to judgment ("caso devidamente justificado", "período suficiente", "manifestamente incompatível com os
  princípios da ordem pública internacional", authenticity, adoptability, etc.) are `Bool` inputs.
* Art. 52 n.º 2 refers to the report period of art. 50; the 30 days of art. 50 n.º 4 and the six-month pre-adoption cap
  of art. 50 n.º 1 are defined locally with their own `Source:` lines. Art. 52 n.º 3 does not say from when the
  "prazo de três meses" runs; it is read as running from the moment the adoption became requestable under n.º 2.
* Art. 52 n.º 4 exception ("sem prejuízo do disposto no n.º 1 do artigo 55.º") is an opaque `Bool` input; art. 55 was not
  read in this batch.
* Art. 60 n.º 2: follow-up is available while the adoptee is under 18; for ages 18-20 only if the adoptee asked for
  continuation before reaching majority. Age is in whole years.
* Art. 68 n.º 3: only the maxima are in the text (prison up to two years, fine up to 240 days); minima are not modelled.
* Art. 79 n.º 2: the pre-adoption duration is that of art. 50 n.ºs 1 and 2 (at most six months) unless a different
  duration was agreed with the country of origin. Art. 79 cites only n.ºs 1 and 2 of art. 50, not the three-month
  extension of art. 50 n.º 5; the agreement clause makes this harmless (note, not a finding).
* Art. 90: n.º 4 (ordem pública) is placed in the recognition branch (n.ºs 2-3). Read literally, decisions with automatic
  effect under n.º 1 are not screened by n.º 4 in this article (`automatic_ignores_ordemPublica`). This is a reading of
  the article's structure; any screen in the Hague Convention itself is outside the DB and is not claimed here.

## Findings
None.

## Left out
Art. 51 n.º 5 (curator has the tutor's rights and duties: a reference to the tutorship regime), art. 53 n.º 1's
substantive requirements (art. 1974.º CC, not read), art. 60 n.ºs 3-4 and art. 79 n.ºs 4-6, art. 87 n.ºs 1-3 and 5
(competence and judgment-based protective measures), art. 90 n.ºs 8-9 (registration and secrecy duties).
-/

namespace Law.Acts.Lei_143_2015.P014

/-! ## Local constants from art. 50 (outside the batch) -/

/-- Source: Lei 143/2015 [anexo] art. 50 n.º 4 (vigor 1900-01-01). Days to draw up the pre-adoption report. -/
def prazoRelatorioPreAdocao : Nat := 30

/-- Source: Lei 143/2015 [anexo] art. 50 n.º 1 (vigor 1900-01-01). Pre-adoption period "não superior a seis meses". -/
def maxPreAdocaoMeses : Nat := 6

/-! ## Art. 51 — Provisional curatorship -/

/-- Source: Lei 143/2015 [anexo] art. 51 n.º 1 (vigor 1900-01-01). The SS body / authorised institution must ask for the
transfer of the provisional curatorship to the candidate as soon as the candidate is identified. -/
def deveSolicitarTransferencia (candidatoIdentificado : Bool) : Bool := candidatoIdentificado

/-- Source: Lei 143/2015 [anexo] art. 51 n.ºs 2-3 (vigor 1900-01-01). The Ministério Público must request the
provisional curatorship when 30 days have elapsed since the administrative confidence decision and the adopter has not
requested it. -/
def mpDeveRequererCuradoria (diasDesdeConfianca : Nat) (adotanteRequereu : Bool) : Bool :=
  !adotanteRequereu && 30 ≤ diasDesdeConfianca

/-- Who files the curatorship request. -/
inductive Requerente | adotante | ministerioPublico deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 51 n.º 4 (vigor 1900-01-01). In the cases of n.ºs 2 and 3 (adopter or MP after
administrative confidence) the curatorship incident is joined to the judicial adoption case. -/
def apensadoAoProcessoAdocao (_r : Requerente) : Bool := true

theorem mp_never_before_30 (d : Nat) (b : Bool) (h : d < 30) : mpDeveRequererCuradoria d b = false := by
  unfold mpDeveRequererCuradoria; cases b <;> simp <;> omega

theorem mp_never_if_adopter_requested (d : Nat) : mpDeveRequererCuradoria d true = false := by
  simp [mpDeveRequererCuradoria]

/-! ## Art. 52 — Procedural initiative -/

/-- Source: Lei 143/2015 [anexo] art. 52 n.º 2 (vigor 1900-01-01). The adoption may be requested only after the
notification of the report (art. 50 n.º 6) or once the report period (art. 50 n.º 4, 30 days) has elapsed. -/
def adocaoRequerivel (relatorioNotificado : Bool) (diasDesdeInicioRelatorio : Nat) : Bool :=
  relatorioNotificado || prazoRelatorioPreAdocao ≤ diasDesdeInicioRelatorio

/-- Source: Lei 143/2015 [anexo] art. 52 n.º 3 (vigor 1900-01-01). If the adoption is not requested within three months
(read from the moment it became requestable), the SS body must reassess the situation. -/
def reapreciacaoObrigatoria (mesesDesdeRequerivel : Nat) (adocaoRequerida : Bool) : Bool :=
  !adocaoRequerida && 3 ≤ mesesDesdeRequerivel

/-- Source: Lei 143/2015 [anexo] art. 52 n.º 4 (vigor 1900-01-01). Biological parents are not notified, save the case of
art. 55 n.º 1 (opaque input). -/
def paisBiologicosNotificados (casoArt55n1 : Bool) : Bool := casoArt55n1

theorem requerivel_after_30 (n : Bool) (d : Nat) (h : 30 ≤ d) : adocaoRequerivel n d = true := by
  unfold adocaoRequerivel prazoRelatorioPreAdocao; cases n <;> simp <;> omega

/-! ## Art. 53 — Initial application and report -/

/-- Evidence offered with the initial application (art. 53 n.º 2). -/
structure Requerimento where
  alegaRequisitosGerais : Bool      -- n.º 1: facts for art. 1974.º n.º 1 CC and other conditions
  certidaoNascimentoAdotando : Bool
  certidaoNascimentoAdotante : Bool
  certificadoPressupostoArt34 : Bool
  relatorioArt50n4 : Bool
  deriving Repr

/-- Source: Lei 143/2015 [anexo] art. 53 n.ºs 1-2 (vigor 1900-01-01). The application alleges the general requirements and
offers the birth certificates and the art. 34 certificate; the report may be missing (n.º 3 then applies). -/
def requerimentoCompleto (r : Requerimento) : Bool :=
  r.alegaRequisitosGerais && r.certidaoNascimentoAdotando && r.certidaoNascimentoAdotante && r.certificadoPressupostoArt34

/-- Source: Lei 143/2015 [anexo] art. 53 n.º 3 (vigor 1900-01-01). If the report is missing, the court asks for it; it must
be sent within 15 days, extendable by an equal period in a duly justified case. Result: deadline in days, `none` when
the court need not ask. -/
def prazoRemessaRelatorio (r : Requerimento) (prorrogacaoJustificada : Bool) : Option Nat :=
  if r.relatorioArt50n4 then none else some (if prorrogacaoJustificada then 30 else 15)

theorem prazoRemessa_le_30 (r : Requerimento) (j : Bool) (n : Nat) (h : prazoRemessaRelatorio r j = some n) :
    n ≤ 30 := by
  unfold prazoRemessaRelatorio at h; split at h
  · cases h
  · cases j <;> simp at h <;> omega

/-! ## Art. 59 — Deadlines and overruns -/

/-- Kind of procedural act for art. 59. -/
inductive TipoAto | meroExpediente | urgente | comum | especial (dias : Nat) deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 59 n.ºs 1-2 (vigor 1900-01-01). Deadline in days: 2 for mere-expedient or urgent
orders, the special deadline where one exists, otherwise 10. -/
def prazoAto : TipoAto → Nat
  | .meroExpediente => 2
  | .urgente => 2
  | .especial d => d
  | .comum => 10

/-- Source: Lei 143/2015 [anexo] art. 59 n.º 3 (vigor 1900-01-01). Three months after the end of the deadline for an act of
the judge, not yet done, the judge must record the concrete reason. -/
def juizDeveConsignarRazao (mesesAposTermo : Nat) (praticado : Bool) : Bool :=
  !praticado && 3 ≤ mesesAposTermo

/-- Source: Lei 143/2015 [anexo] art. 59 n.º 4 (vigor 1900-01-01). The registry's monthly report to the court president
lists every judge's act whose deadline was overrun by three months, even if since performed. -/
def incluidoNoReporteMensal (mesesDeAtrasoAtingidos : Nat) (_praticado : Bool) : Bool :=
  3 ≤ mesesDeAtrasoAtingidos

/-- Source: Lei 143/2015 [anexo] art. 59 n.º 4 (vigor 1900-01-01). The president forwards the file to the disciplinary
body within 10 days of receipt. -/
def presidenteRemeteEmPrazo (diasDesdeRececao : Nat) : Bool := diasDesdeRececao ≤ 10

/-- The judge's duty to give reasons ends once the act is done, but the case stays in the monthly report. -/
theorem reporte_survives_performance (m : Nat) (h : 3 ≤ m) :
    juizDeveConsignarRazao m true = false ∧ incluidoNoReporteMensal m true = true := by
  simp [juizDeveConsignarRazao, incluidoNoReporteMensal]; omega

/-! ## Art. 60 — Post-adoption follow-up -/

/-- Source: Lei 143/2015 [anexo] art. 60 n.ºs 1-2 (vigor 1900-01-01). Follow-up is available after the adoption judgment
becomes final, on express request, until 18, or until 21 if the adoptee asked for continuation before majority. -/
def acompanhamentoPosAdocao (transitoEmJulgado solicitado : Bool) (idade : Nat)
    (pediuContinuidadeAntesDos18 : Bool) : Bool :=
  transitoEmJulgado && solicitado && (idade < 18 || (pediuContinuidadeAntesDos18 && idade < 21))

theorem posAdocao_never_from_21 (t s p : Bool) (a : Nat) (h : 21 ≤ a) :
    acompanhamentoPosAdocao t s a p = false := by
  unfold acompanhamentoPosAdocao
  have h1 : decide (a < 18) = false := by simp; omega
  have h2 : decide (a < 21) = false := by simp; omega
  simp [h1, h2]

theorem posAdocao_adult_needs_prior_request (t s : Bool) (a : Nat) (h : 18 ≤ a) :
    acompanhamentoPosAdocao t s a false = false := by
  unfold acompanhamentoPosAdocao
  have h1 : decide (a < 18) = false := by simp; omega
  simp [h1]

/-! ## Art. 68 — Accreditation and authorisation of mediators -/

/-- Seat of a mediating entity. -/
inductive Sede | portugal | estrangeiro deriving DecidableEq, Repr

/-- Title the Autoridade Central grants. -/
inductive Titulo | acreditacao | autorizacao deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 68 n.ºs 1-2 (vigor 1900-01-01). Entities seated in Portugal need accreditation;
foreign entities (accredited at home) need authorisation, both from the Autoridade Central. -/
def tituloExigido : Sede → Titulo
  | .portugal => .acreditacao
  | .estrangeiro => .autorizacao

/-- Source: Lei 143/2015 [anexo] art. 68 n.º 2 (vigor 1900-01-01). A foreign entity may be authorised only if duly
accredited in its own country. -/
def estrangeiraAutorizavel (acreditadaNoPaisSede : Bool) : Bool := acreditadaNoPaisSede

/-- Criminal frame (maxima only). -/
structure MolduraPenal where
  prisaoMaxAnos : Nat
  multaMaxDias : Nat
  deriving Repr

/-- Source: Lei 143/2015 [anexo] art. 68 n.º 3 (vigor 1900-01-01). Unauthorised mediation is a crime punishable with
prison up to two years or a fine up to 240 days; `none` when the activity is accredited/authorised. -/
def crimeMediacaoNaoAutorizada (habilitada : Bool) : Option MolduraPenal :=
  if habilitada then none else some ⟨2, 240⟩

/-! ## Art. 70 — Accreditation decision -/

/-- An accreditation decision. -/
structure DecisaoAcreditacao where
  diasDesdeInstrucao : Nat
  fundamentada : Bool
  paisesMencionados : List String
  prazoVigenciaMencionado : Bool
  deferida : Bool
  notificada : Bool
  publicadaDR : Bool
  deriving Repr

/-- Source: Lei 143/2015 [anexo] art. 70 n.ºs 1-3 (vigor 1900-01-01). The decision is reasoned and given within 30 days,
names the countries and the validity period (when granted), is notified, and is published in the DR if granted. -/
def decisaoConforme (d : DecisaoAcreditacao) : Bool :=
  d.diasDesdeInstrucao ≤ 30 && d.fundamentada && d.notificada &&
  (!d.deferida || (!d.paisesMencionados.isEmpty && d.prazoVigenciaMencionado && d.publicadaDR))

/-! ## Art. 79 — Follow-up of a child entering Portugal -/

/-- Source: Lei 143/2015 [anexo] art. 79 n.º 1 (vigor 1900-01-01). The SS body tells the Autoridade Central within 5 days
of the child's entry. -/
def comunicacaoEntradaEmPrazo (diasDesdeEntrada : Nat) : Bool := diasDesdeEntrada ≤ 5

/-- Follow-up regime for a child adopted internationally into Portugal. -/
inductive Regime | preAdocao (maxMeses : Nat) | posAdocao deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 79 n.ºs 2-3 (vigor 1900-01-01). Not yet adopted in the country of origin: a
pre-adoption period with the duration of art. 50 n.º 1 (six months at most) unless another was agreed with that country;
already adopted: post-adoption follow-up as required by the country of origin. -/
def regimeAcompanhamento (adocaoDecretadaNaOrigem : Bool) (duracaoAcordada : Option Nat) : Regime :=
  if adocaoDecretadaNaOrigem then .posAdocao else .preAdocao (duracaoAcordada.getD maxPreAdocaoMeses)

theorem preAdocao_default_cap (r : Regime) (h : regimeAcompanhamento false none = r) :
    r = .preAdocao 6 := by
  rw [← h]; rfl

/-! ## Art. 84 — Foreign candidacy -/

/-- Who may transmit the candidacy. -/
inductive Transmissor | autoridadeCompetente | entidadeMediadoraAutorizada | outro deriving DecidableEq, Repr

/-- Outcome of the assessment. -/
inductive Apreciacao | aceite | rejeitada | convite deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 84 n.º 1 (vigor 1900-01-01). The candidacy reaches the Autoridade Central only from
the competent authority of the candidate's country or an authorised mediator. -/
def canalValido : Transmissor → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 143/2015 [anexo] art. 84 n.º 2 (vigor 1900-01-01). The Autoridade Central decides within 10 days of
receipt. -/
def apreciacaoEmPrazo (diasDesdeRececao : Nat) : Bool := diasDesdeRececao ≤ 10

/-- Source: Lei 143/2015 [anexo] art. 84 n.º 4 (vigor 1900-01-01). Accepted candidacies are entered in the list of foreign
resident candidates. -/
def inscritaNaLista : Apreciacao → Bool
  | .aceite => true
  | _ => false

/-! ## Art. 87 — Stay in Portugal -/

/-- Source: Lei 143/2015 [anexo] art. 87 n.º 4 (vigor 1900-01-01). If the host country's law has no pre-adoption period,
the candidate stays in Portugal long enough to assess the bond (judgment input), and never less than 30 days. -/
def permanenciaConforme (paisPreveePreAdocao : Bool) (diasEmPortugal : Nat) (suficiente : Bool) : Bool :=
  paisPreveePreAdocao || (suficiente && 30 ≤ diasEmPortugal)

theorem permanencia_lt_30_fails (d : Nat) (s : Bool) (h : d < 30) : permanenciaConforme false d s = false := by
  unfold permanenciaConforme; cases s <;> simp <;> omega

/-! ## Art. 90 — Foreign adoption decisions -/

/-- Facts about a foreign adoption decision. -/
structure DecisaoEstrangeira where
  certificadaConvencao : Bool
  acordoBilateralDispensaRevisao : Bool
  autenticaIntelegivelDefinitiva : Bool    -- n.º 3 a)
  adotabilidadeComprovada : Bool          -- n.º 3 b)
  intervencaoAutoridades : Bool           -- n.º 3 c)
  idoneidadeCertificada : Bool            -- n.º 3 d)
  manifestamenteContraOrdemPublica : Bool -- n.º 4
  deriving Repr

/-- Source: Lei 143/2015 [anexo] art. 90 n.º 1 (vigor 1900-01-01). Automatic effect in Portugal. -/
def eficaciaAutomatica (d : DecisaoEstrangeira) : Bool :=
  d.certificadaConvencao || d.acordoBilateralDispensaRevisao

/-- Source: Lei 143/2015 [anexo] art. 90 n.ºs 2-4 (vigor 1900-01-01). Other decisions are recognised by the Autoridade
Central iff requirements a)-d) hold and the result is not manifestly contrary to Portuguese international public policy. -/
def reconhecida (d : DecisaoEstrangeira) : Bool :=
  d.autenticaIntelegivelDefinitiva && d.adotabilidadeComprovada && d.intervencaoAutoridades &&
  d.idoneidadeCertificada && !d.manifestamenteContraOrdemPublica

/-- Source: Lei 143/2015 [anexo] art. 90 n.ºs 1-2 (vigor 1900-01-01). Effect in Portugal. -/
def eficazEmPortugal (d : DecisaoEstrangeira) : Bool := eficaciaAutomatica d || reconhecida d

/-- Who appeals. -/
inductive Recorrente | interessado | ministerioPublico deriving DecidableEq, Repr

/-- Source: Lei 143/2015 [anexo] art. 90 n.ºs 6-7 (vigor 1900-01-01). Interested parties may appeal (to the Relação de
Lisboa, within 30 days) only a refusal; the Ministério Público may appeal a recognition or a refusal (art. 90 states no
deadline for n.º 7, so none is applied here). -/
def recursoAdmissivel (quem : Recorrente) (foiRecusa : Bool) (diasDesdeNotificacao : Nat) : Bool :=
  match quem with
  | .interessado => foiRecusa && diasDesdeNotificacao ≤ 30
  | .ministerioPublico => true

theorem ordemPublica_blocks_recognition (d : DecisaoEstrangeira) (h : d.manifestamenteContraOrdemPublica = true) :
    reconhecida d = false := by simp [reconhecida, h]

/-- Literal structure: n.º 4 sits in the recognition branch, so a Convention-certified decision is effective under
art. 90 even if manifestly contrary to public policy (reading, see header). -/
theorem automatic_ignores_ordemPublica (d : DecisaoEstrangeira) (h : d.certificadaConvencao = true) :
    eficazEmPortugal d = true := by simp [eficazEmPortugal, eficaciaAutomatica, h]

end Law.Acts.Lei_143_2015.P014
