import Law.Common

/-!
# Varios — batch 1899

Articles formalized:
* Lei 14/2008 [corpo] art. 17 (CIG register of discrimination decisions; 10-day answer deadline).
* Lei 8/2009 [corpo] arts. 4, 8, 18, 27 (municipal youth councils: composition and seat count, the
  15-day deadline for the mandatory opinion and the effect of silence, plenary meetings and the one-third
  quorum for extraordinary meetings, transitional 6-month / 30-day deadlines).
* Portaria 854/2010 [anexo] arts. 2, 5 (local competition: admission tests, exam grade ≥ 95; who may apply).
* Portaria 251/2010 [corpo] arts. 2, 3, 7 (sardine: weekend closures by zone, 10 % by-catch, the
  alternative 48-hour closure and 7-day notice; annual landing split 98,5 % / 1,5 % and daily caps for
  non-OP vessels; size bound and meeting frequency of the monitoring commission).
* Portaria 214/2011 [decreto] arts. 3, 5, 6 (trainer eligibility; 10-hour unit structure of initial and
  continuous pedagogical training).
* Portaria 224-A/2015 [decreto] arts. 3, 6, 7 (caps on student contributions; payment instalments
  30/20/30/20; data-export deadlines 20 days before each instalment and 31 January).
* Portaria 145/2017 [corpo] arts. 6, 9, 11, 13 (e-GAR requirement and exemptions, 15/20-day exemption
  procedure, 30-day completion and 15-day regularisation for producer and recipient, 5-year retention).

Triaged: Lei 14/2008 art. 22, Portaria 224-A/2015 arts. 4 and 8, Portaria 246/2016 art. 16.

## Modelling choices and readings
* Day deadlines are compared on an "elapsed days" input supplied by the caller; the counting rule
  (calendar or working days) is not stated in these articles and is not decided here.
* Lei 8/2009 art. 8 n.º 5: the organs may deliberate once the opinion is received or the 15-day period
  has run out (`elapsed > 15`).
* Lei 8/2009 art. 18 n.º 2 "pelo menos um terço": `3 * requerentes ≥ membrosComVoto`.
* Lei 8/2009 art. 27: the law's entry-into-force date is a parameter (not stated in the article);
  "seis meses" is added with a month-end clamp.
* Portaria 251/2010 art. 2: time is hours since Saturday 00:00 of the week (0 ≤ t < 168), so Monday
  00:00 = 48 and Monday 24:00 = 72. The zone (north of 39º55'4''N, between, south of 37º26'5''N) is an
  input enum. By-catch is allowed when sardine ≤ 10 % of all species landed (`10 * sardinha ≤ total`).
* Portaria 251/2010 art. 3 n.º 4: length in centimetres, caps in kg (3 t = 3000 kg).
* Portaria 214/2011 art. 3: the certificate (n.º 1) and the qualification level (n.ºs 3–4) are read
  cumulatively; n.º 5 opens an alternative route only with IEFP authorisation. Experience in months
  (5 years = 60 months). Judgment facts ("casos devidamente fundamentados", "especial qualificação ...
  não disponível ou pouco frequente", "natureza mais operativa") are `Bool` inputs.
* Portaria 224-A/2015 art. 3: caps returned in hundredths of a cent (`F * 100`, `F * 120`) to keep the
  "acrescida até 20 %" exact.
* Portaria 224-A/2015 art. 6 n.º 8: instalment dates for school year starting in September of `y`:
  30 Sep y, 30 Nov y, 28 Feb y+1, 31 May y+1.
* Portaria 145/2017 art. 6 n.º 5: the 20-day notification period is read as running from the
  request (the start is not stated); art. 13: the five years run from a caller-given start date
  (the start is not stated).

## Theorems
* `fed_maioria_estrita` (Lei 8/2009 art. 4 g): exactly half does not qualify).
* `um_terco_suficiente`, `reunioes_ordinarias_uma_sem_destino` (Lei 8/2009 art. 18).
* `janelas_padrao_cumprem_n4` (the three default closures each satisfy the n.º 4 envelope),
  `janela_alternativa_inicio_max`.
* `reparticao_soma_total`, `limite_diario_cliff` (Portaria 251/2010 art. 3).
* `formador_sem_superior_exige_5anos`.
* `referencia_inicial_em_unidades`.
* `individual_dobro_grupo`, `supletivo_basico_maior`.
* `prestacoes_somam_100`, `prazos_dados_2026`.
* `comunicacao_nao_antes_dia_47`, `prazos_produtor_destinatario_iguais`.

## Findings
None.

## Notes (not findings)
* Lei 8/2009 art. 18 n.º 1: of the four ordinary meetings, the text assigns two to the plan and budget
  and one to the report and accounts; the fourth has no stated purpose (harmless).
* Lei 8/2009 art. 18 n.º 2 does not say whether the president counts among "membros com direito de voto";
  the total is an input.
* Portaria 214/2011 art. 3 n.º 4 compares with the trainees' exit level ("nível igual ao nível de saída
  dos formandos") while n.º 5 b) compares with the level of the training action; kept as separate inputs.
* Portaria 224-A/2015 art. 8 n.º 1 disapplies "o prazo previsto no n.º 2 do artigo 4.º", but the current
  art. 4 n.º 2 (intercalary competitions) states no deadline; the reference is spent anyway (2015-2016).
* Portaria 251/2010 art. 7 n.º 2 c) names two union structures for "um elemento"; whether that is one
  seat in total or one each is not settled, so the seat count takes it as an input.
* Portaria 145/2017 art. 11 n.º 1 lists a) to c) joined by "ou" and then d); d) is read as a separate,
  cumulative duty (completion within 30 days).
-/

namespace Law.Acts.Varios.P1899

open Law

/-! ## Lei 14/2008 — art. 17 -/

/-- Source: Lei 14/2008 [corpo] art. 17 n.º 3 (vigor 1900-01-01). A decision CIG reports to a requesting
entity: a final (transitada em julgado) decision about the entity concerned, requested by an entity
competent for coimas or a court, during a proceeding on discrimination under this law. -/
def decisaoInformavel (requerenteCompetente emProcesso transitada sobreEntidade : Bool) : Bool :=
  requerenteCompetente && emProcesso && transitada && sobreEntidade

/-- Source: Lei 14/2008 [corpo] art. 17 n.º 4 (vigor 1900-01-01). CIG must provide the information within
10 days of the request. -/
def prazoInformacaoCIG : Nat := 10

/-- Source: Lei 14/2008 [corpo] art. 17 n.º 4 (vigor 1900-01-01). Answer given on time. -/
def informacaoTempestiva (diasDesdePedido : Nat) : Bool := diasDesdePedido ≤ prazoInformacaoCIG

/-! ## Lei 8/2009 — arts. 4, 8, 18, 27 -/

/-- Inputs to the composition of a municipal youth council. -/
structure ComposicaoCMJ where
  partidosAM : Nat          -- parties / citizen groups represented in the assembleia municipal
  assocJuvenisRNAJ : Nat    -- youth associations seated in the municipality, registered in RNAJ
  aeBasicoSec : Nat         -- student associations (basic/secondary) seated in the municipality
  aeSuperior : Nat          -- student associations (higher education) seated in the municipality
  federacoesElegiveis : Nat -- federations satisfying g) (see `federacaoElegivel`)
  juventudesPartidarias : Nat -- party youth organisations represented in municipal organs or the AR
  assocNacionais : Nat      -- national youth / equiparadas associations (i)

/-- Source: Lei 8/2009 [corpo] art. 4 g) (vigor 2012-02-11). A student federation registered in RNAJ
sits if its scope is confined to the concelho or the municipality's student associations hold more than
50 % of its members. -/
def federacaoElegivel (inscritaRNAJ ambitoConcelho : Bool) (associadosMunicipio associadosTotal : Nat) :
    Bool :=
  inscritaRNAJ && (ambitoConcelho || decide (2 * associadosMunicipio > associadosTotal))

/-- Source: Lei 8/2009 [corpo] art. 4 (vigor 2012-02-11). Number of members: the mayor (a), one per
party/group in the AM (b), the representative in the regional youth council (c), and one per entity in
d)–i). -/
def membrosCMJ (c : ComposicaoCMJ) : Nat :=
  1 + c.partidosAM + 1 + c.assocJuvenisRNAJ + c.aeBasicoSec + c.aeSuperior + c.federacoesElegiveis +
    c.juventudesPartidarias + c.assocNacionais

/-- Exactly half of the members from the municipality does not satisfy "mais de 50 %". -/
theorem fed_maioria_estrita (n : Nat) :
    federacaoElegivel true false n (2 * n) = false := by
  simp [federacaoElegivel]

/-- Source: Lei 8/2009 [corpo] art. 8 n.º 4 (vigor 2012-02-11). The council's opinion is due within
15 days of the request made under n.º 3. -/
def prazoParecerCMJ : Nat := 15

/-- Source: Lei 8/2009 [corpo] art. 8 n.ºs 4-5 (vigor 2012-02-11). The competent organ may consider and
approve once the opinion is in, or once the 15-day period has run without it (silence does not block). -/
def podeDeliberar (parecerRecebido : Bool) (diasDesdeSolicitacao : Nat) : Bool :=
  parecerRecebido || decide (diasDesdeSolicitacao > prazoParecerCMJ)

/-- Source: Lei 8/2009 [corpo] art. 8 n.º 1 (vigor 2012-02-11). Before approving the plan/budget
proposals (art. 7 n.º 1 a)-b)), the câmara must have met the council in the preparation phase. -/
def preparacaoRegular (reuniaoPreparatoriaRealizada : Bool) : Bool := reuniaoPreparatoriaRealizada

/-- Source: Lei 8/2009 [corpo] art. 18 n.º 1 (vigor 2012-02-11). Ordinary plenary meetings per year, and
how many have an assigned purpose (2 plan/budget + 1 report/accounts). -/
def reunioesOrdinariasAno : Nat := 4
def reunioesOrdinariasComDestino : Nat := 2 + 1

/-- Source: Lei 8/2009 [corpo] art. 18 n.º 2 (vigor 2012-02-11). An extraordinary meeting is due on the
president's initiative or on request of at least one third of the voting members. -/
def reuniaoExtraordinaria (iniciativaPresidente : Bool) (requerentes membrosComVoto : Nat) : Bool :=
  iniciativaPresidente || decide (3 * requerentes ≥ membrosComVoto)

/-- Source: Lei 8/2009 [corpo] art. 18 n.º 5 (vigor 2012-02-11). The mesa: the president plus two
secretaries elected by the plenary at the start of each mandate. -/
def membrosMesa : Nat := 1 + 2

theorem um_terco_suficiente (k : Nat) : reuniaoExtraordinaria false k (3 * k) = true := by
  simp [reuniaoExtraordinaria]

theorem reunioes_ordinarias_uma_sem_destino :
    reunioesOrdinariasAno - reunioesOrdinariasComDestino = 1 := by decide

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 8/2009 [corpo] art. 27 n.ºs 1-2 (vigor 1900-01-01). Existing councils must adapt, and
municipalities without one must institute it, within six months of the law's entry into force. -/
def limiteAdaptacaoInstituicao (entradaEmVigor : Date) : Date := addMonths entradaEmVigor 6

/-- Source: Lei 8/2009 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Represented entities designate their
representatives within 30 days after the council's institution or adaptation. -/
def designacaoTempestiva (diasDesdeInstituicaoOuAdaptacao : Nat) : Bool :=
  diasDesdeInstituicaoOuAdaptacao ≤ 30

/-! ## Portaria 854/2010 — arts. 2, 5 -/

inductive Regime | geral | especial
  deriving DecidableEq, Repr

/-- Source: Portaria 854/2010 [anexo] art. 2 n.ºs 1-2 (vigor 2022-06-08). Capacity assessment: general
regime needs a national exam in one of the listed subjects with grade ≥ 95 and the local specific test;
special regimes, special competitions, international students and transfers need only the specific test.
`melhorExameListado` is the best national-exam grade among the listed subjects (0–200 scale). -/
def capacidadeAprovada (r : Regime) (melhorExameListado : Nat) (provaEspecificaAprovada : Bool) : Bool :=
  match r with
  | .geral => decide (melhorExameListado ≥ 95) && provaEspecificaAprovada
  | .especial => provaEspecificaAprovada

/-- Source: Portaria 854/2010 [anexo] art. 5 n.ºs 1-3 (vigor 2022-06-08). Who may apply: holders of
secondary, higher, CET, TeSP or over-23 exams (n.º 1); former higher-education enrolment (n.º 2);
conditionally, those who may obtain an n.º 1 qualification by the end of the previous school year (n.º 3). -/
def podeCandidatar (secundario superior cet tesp m23 jaMatriculadoSuperior obtemAteFimAnoAnterior : Bool) :
    Bool :=
  secundario || superior || cet || tesp || m23 || jaMatriculadoSuperior || obtemAteFimAnoAnterior

/-! ## Portaria 251/2010 — arts. 2, 3, 7 -/

inductive Zona | norte | centro | sul
  deriving DecidableEq, Repr

/-- Source: Portaria 251/2010 [corpo] art. 2 n.º 1 (vigor 2011-11-15). Start of the default weekend
closure, in hours after Saturday 00:00: north 0 h, between parallels 12 h, south 18 h; each ends at the
same hour on Monday (48 h later). -/
def inicioJanela : Zona → Nat
  | .norte => 0
  | .centro => 12
  | .sul => 18

/-- Source: Portaria 251/2010 [corpo] art. 2 n.º 1 (vigor 2011-11-15). Hour `t` (since Saturday 00:00)
falls in the closure starting at `inicio`, which lasts 48 hours. -/
def emInterdicao (inicio t : Nat) : Bool := decide (inicio ≤ t ∧ t < inicio + 48)

/-- Source: Portaria 251/2010 [corpo] art. 2 n.ºs 1-3 (vigor 2011-11-15). Catching, keeping on board,
landing, transport, storage, display or first sale of sardine (n.º 2) is lawful outside the closure, or
inside it as by-catch up to 10 % of all species landed. -/
def capturaPermitida (inicio t sardinhaKg totalKg : Nat) : Bool :=
  !emInterdicao inicio t || decide (10 * sardinhaKg ≤ totalKg)

/-- Source: Portaria 251/2010 [corpo] art. 2 n.º 4 (vigor 2011-11-15). An altered closure is valid if
it is 48 consecutive hours between Saturday 00:00 and Monday 24:00 (hour 72). -/
def janelaAlternativaValida (inicio : Nat) : Bool := decide (inicio + 48 ≤ 72)

/-- Source: Portaria 251/2010 [corpo] art. 2 n.º 5 (vigor 2011-11-15). The altered closure must be fixed
at least seven days before it starts. -/
def antecedenciaValida (diasAntesDoInicio : Nat) : Bool := diasAntesDoInicio ≥ 7

theorem janelas_padrao_cumprem_n4 (z : Zona) : janelaAlternativaValida (inicioJanela z) = true := by
  cases z <;> decide

theorem janela_alternativa_inicio_max (i : Nat) : janelaAlternativaValida i = true ↔ i ≤ 24 := by
  simp [janelaAlternativaValida]

/-- Source: Portaria 251/2010 [corpo] art. 3 n.º 3 (vigor 2016-03-02). Split of the annual maximum
landing: 98,5 % to the OP-member group, 1,5 % to the non-OP group (milli-percent). -/
def quotaOP : Rate := 98500
def quotaNaoOP : Rate := 1500

/-- Source: Portaria 251/2010 [corpo] art. 3 n.º 3 (vigor 2016-03-02). Share of the annual maximum `m`
(kg) for each group, exact in units of 10⁻⁵ kg. -/
def parteGrupo (m : Int) (membroOP : Bool) : Int := m * (if membroOP then quotaOP else quotaNaoOP)

theorem reparticao_soma_total (m : Int) : parteGrupo m true + parteGrupo m false = m * 100000 := by
  simp [parteGrupo, quotaOP, quotaNaoOP]; omega

/-- Source: Portaria 251/2010 [corpo] art. 3 n.º 4 (vigor 2016-03-02). Daily landing cap (kg) for a
vessel whose owner is not an OP member: 3 t above 12 m overall length, 1,5 t at or below 12 m. OP
members have no daily cap under n.º 4 (`none`); port caps under n.º 5 are set by despacho. -/
def limiteDiarioKg (membroOP : Bool) (comprimentoCm : Nat) : Option Nat :=
  if membroOP then none else if comprimentoCm > 1200 then some 3000 else some 1500

theorem limite_diario_cliff :
    limiteDiarioKg false 1200 = some 1500 ∧ limiteDiarioKg false 1201 = some 3000 := by decide

/-- Source: Portaria 251/2010 [corpo] art. 7 n.ºs 1-2 (vigor 2016-03-02). Maximum size of the monitoring
commission: up to two elements for each of the six entities of n.º 1, plus one per non-ANOPCERCO OP,
one for the purse-seine associations, the union seat(s) and one for PONG-Pesca. -/
def maxMembrosComissao (opsNaoAssociadas lugaresSindicais : Nat) : Nat :=
  2 * 6 + opsNaoAssociadas + 1 + lugaresSindicais + 1

/-- Source: Portaria 251/2010 [corpo] art. 7 n.º 4 (vigor 2016-03-02). The commission meets at least
once per semester. -/
def reunioesSuficientes (reunioesNoSemestre : Nat) : Bool := reunioesNoSemestre ≥ 1

/-! ## Portaria 214/2011 — arts. 3, 5, 6 -/

/-- Source: Portaria 214/2011 [decreto] art. 3 n.º 2 (vigor 1900-01-01). The certificate is obtained
through a certified training entity by one of: initial course with success, RVCC of pedagogical
competences, or IEFP recognition of a higher-level diploma. -/
def certificadoObtido (entidadeCertificada cursoInicial rvcc reconhecimentoIEFP : Bool) : Bool :=
  entidadeCertificada && (cursoInicial || rvcc || reconhecimentoIEFP)

/-- Source: Portaria 214/2011 [decreto] art. 3 n.ºs 3-4 (vigor 1900-01-01). Qualification requirement:
higher level, or, in operative modules, a level equal to the trainees' exit level with ≥ 5 years
(60 months) of proven experience. -/
def qualificacaoSuficiente (nivelSuperior moduloOperativo nivelIgualSaida : Bool) (experienciaMeses : Nat) :
    Bool :=
  nivelSuperior || (moduloOperativo && nivelIgualSaida && decide (experienciaMeses ≥ 60))

/-- Source: Portaria 214/2011 [decreto] art. 3 n.ºs 1, 3-5 (vigor 1900-01-01). May act as trainer: with
certificate and qualification, or exceptionally with IEFP authorisation in a duly reasoned case for
a) a person without certificate but with rare special academic/professional qualification, or b) a person
below the action's level but with rare special professional qualification. -/
def podeSerFormador (certificado nivelSuperior moduloOperativo nivelIgualSaida : Bool) (experienciaMeses : Nat)
    (autorizacaoIEFP casoFundamentado qualifEspecialRara qualifProfEspecialRara abaixoNivelAcao : Bool) :
    Bool :=
  (certificado && qualificacaoSuficiente nivelSuperior moduloOperativo nivelIgualSaida experienciaMeses) ||
  (autorizacaoIEFP && casoFundamentado &&
    ((!certificado && qualifEspecialRara) || (abaixoNivelAcao && qualifProfEspecialRara)))

theorem formador_sem_superior_exige_5anos (m : Nat) (h : m < 60) (op ig : Bool) :
    podeSerFormador true false op ig m false false false false false = false := by
  simp [podeSerFormador, qualificacaoSuficiente]; intro _ _; omega

/-- Source: Portaria 214/2011 [decreto] art. 5 n.ºs 1-2 (vigor 1900-01-01). Initial pedagogical training
has a reference duration of 90 hours and is organised in units of 10 hours or multiples. -/
def duracaoReferenciaInicial : Nat := 90
def unidadeValida (horas : Nat) : Bool := horas > 0 && horas % 10 == 0

theorem referencia_inicial_em_unidades :
    unidadeValida duracaoReferenciaInicial = true ∧ duracaoReferenciaInicial / 10 = 9 := by decide

/-- Source: Portaria 214/2011 [decreto] art. 6 n.ºs 2-3 (vigor 1900-01-01). Continuous training units are
10 hours or multiples; seminars, technical meetings, workshops and similar may be shorter. -/
def unidadeContinuaValida (seminarioOuAfim : Bool) (horas : Nat) : Bool :=
  seminarioOuAfim || unidadeValida horas

/-! ## Portaria 224-A/2015 — arts. 3, 6, 7 -/

inductive Curso
  | basicoSecArticuladoIntegrado  -- n.º 1, under a patronage contract
  | iniciacaoDanca
  | iniciacaoMusicaGrupo34        -- Instrument taught to groups of 3 or 4
  | iniciacaoMusicaGrupo12        -- Instrument taught to 1 or 2 students
  | supletivoMusicaBasico
  | supletivoMusicaSecundario
  deriving DecidableEq, Repr

/-- Source: Portaria 224-A/2015 [decreto] art. 3 n.ºs 1-3 (vigor 1900-01-01). Maximum student
contribution, in hundredths of a cent, given the public funding `f` (cents): none for contract courses,
the funding for dance and group music initiation, double for 1–2-student instrument, the funding for
supplementary music, plus up to 20 % in basic education. -/
def comparticipacaoMax100 (c : Curso) (f : Cents) : Int :=
  match c with
  | .basicoSecArticuladoIntegrado => 0
  | .iniciacaoDanca => f * 100
  | .iniciacaoMusicaGrupo34 => f * 100
  | .iniciacaoMusicaGrupo12 => 2 * f * 100
  | .supletivoMusicaBasico => f * 120
  | .supletivoMusicaSecundario => f * 100

theorem individual_dobro_grupo (f : Cents) :
    comparticipacaoMax100 .iniciacaoMusicaGrupo12 f = 2 * comparticipacaoMax100 .iniciacaoMusicaGrupo34 f := by
  simp [comparticipacaoMax100]; omega

theorem supletivo_basico_maior (f : Cents) (h : 0 < f) :
    comparticipacaoMax100 .supletivoMusicaSecundario f < comparticipacaoMax100 .supletivoMusicaBasico f := by
  unfold Cents at *; simp only [comparticipacaoMax100]; omega

/-- Source: Portaria 224-A/2015 [decreto] art. 6 n.º 8 (vigor 2026-08-05). Instalments of the yearly
support for the school year starting in `y`: (date, share in %): 30 % by 30 Sep, 20 % by 30 Nov,
30 % by 28 Feb, 20 % by 31 May. -/
def prestacoes (y : Nat) : List (Date × Nat) :=
  [(⟨y, 9, 30⟩, 30), (⟨y, 11, 30⟩, 20), (⟨y + 1, 2, 28⟩, 30), (⟨y + 1, 5, 31⟩, 20)]

theorem prestacoes_somam_100 (y : Nat) : ((prestacoes y).map Prod.snd).foldl (· + ·) 0 = 100 := by
  simp [prestacoes]

/-- Source: Portaria 224-A/2015 [decreto] art. 6 n.ºs 3-5 (vigor 2026-08-05). A freed financed place may
pass to another student of any year only if it stays within the contract term and value. -/
def vagaReutilizavel (dentroDoPrazo dentroDoValor : Bool) : Bool := dentroDoPrazo && dentroDoValor

/-- Source: Portaria 224-A/2015 [decreto] art. 7 n.º 1 (vigor 2022-07-16). Data must be updated and
exported up to 20 days before each instalment date of art. 6 n.º 8, under penalty of payment suspension. -/
def limiteAtualizacao (dataPrestacao : Date) : Date := Date.ofDays (dataPrestacao.toDays - 20)

/-- Source: Portaria 224-A/2015 [decreto] art. 7 n.ºs 1-2 (vigor 2022-07-16). Payment is suspended if the
update for an instalment is late; the per-discipline distribution is due by 31 January of each year. -/
def pagamentoSuspenso (dataPrestacao dataExportacao : Date) : Bool :=
  decide (limiteAtualizacao dataPrestacao < dataExportacao)
def limiteDistribuicao (ano : Nat) : Date := ⟨ano, 1, 31⟩

theorem prazos_dados_2026 :
    (prestacoes 2026).map (fun p => limiteAtualizacao p.1) =
      [⟨2026, 9, 10⟩, ⟨2026, 11, 10⟩, ⟨2027, 2, 8⟩, ⟨2027, 5, 11⟩] := by decide

/-! ## Portaria 145/2017 — arts. 6, 9, 11, 13 -/

inductive ExcecaoEGAR
  | urbanosMunicipais      -- a)
  | assistenciaEstrada     -- c)
  | saudeDomicilio         -- d)
  | distribuidorComFatura  -- e)
  | rapParaPontoRetoma     -- f)
  | entrePontosRetoma      -- g)
  | produtorParaArmazem    -- h) (not construction and demolition waste)
  | emergenciaMedica       -- i)
  deriving DecidableEq, Repr

/-- Source: Portaria 145/2017 [corpo] art. 6 n.ºs 1-3 (vigor 2019-01-19). Waste transport needs an e-GAR
unless it falls in an exception of n.º 2 (whose conditions the caller certifies via `excecao`), the
purpose is ensured by other legislation (n.º 3 a)), or APA authorised it (n.º 3 b)). -/
def exigeEGAR (excecao : Option ExcecaoEGAR) (outraLegislacao autorizacaoAPA : Bool) : Bool :=
  excecao.isNone && !outraLegislacao && !autorizacaoAPA

/-- Source: Portaria 145/2017 [corpo] art. 6 n.ºs 4-5 (vigor 2019-01-19). An entity consulted by APA that
has not answered within 15 days is taken as favourable. -/
def parecerEntidade (resposta : Option Bool) (diasDesdeConsulta : Nat) : Option Bool :=
  match resposta with
  | some r => some r
  | none => if diasDesdeConsulta > 15 then some true else none

/-- Source: Portaria 145/2017 [corpo] art. 6 n.º 5 (vigor 2019-01-19). APA notifies the decision within
20 days (read here from the request). -/
def decisaoAPATempestiva (diasDesdeRequerimento : Nat) : Bool := diasDesdeRequerimento ≤ 20

inductive EstadoEGAR | conforme | emAtraso | notificado | comunicadoFiscalizacao
  deriving DecidableEq, Repr

/-- Source: Portaria 145/2017 [corpo] art. 9 n.ºs 2 b), 5 (vigor 2019-01-19). Producer/holder status: the
e-GAR must be completed within 30 days after reception; once late, APA notifies and the producer has 15
days to regularise, after which the case is reported to inspection. `diasDesdeNotificacao` is `none`
while APA has not notified. -/
def estadoProdutor (concluida : Bool) (diasDesdeRececao : Nat) (diasDesdeNotificacao : Option Nat) :
    EstadoEGAR :=
  if concluida || diasDesdeRececao ≤ 30 then .conforme
  else match diasDesdeNotificacao with
    | none => .emAtraso
    | some k => if k ≤ 15 then .notificado else .comunicadoFiscalizacao

/-- Source: Portaria 145/2017 [corpo] art. 9 n.ºs 1, 3-4 (vigor 2019-01-19). Transport may start when the
e-GAR was issued beforehand and, if a carrier/recipient issued it, the producer confirmed it on the
platform beforehand or, if prevented, signed it on paper at transport. -/
def transportePodeIniciar (emitidaAntes emitidaPorTerceiro confirmadaPlataforma impedido assinadaPapel : Bool) :
    Bool :=
  emitidaAntes && (!emitidaPorTerceiro || confirmadaPlataforma || (impedido && assinadaPapel))

/-- Source: Portaria 145/2017 [corpo] art. 11 n.ºs 1 d), 2 (vigor 2019-01-19). Recipient status: same
30-day completion and 15-day regularisation scheme as the producer. -/
def estadoDestinatario (concluida : Bool) (diasDesdeRececao : Nat) (diasDesdeNotificacao : Option Nat) :
    EstadoEGAR :=
  if concluida || diasDesdeRececao ≤ 30 then .conforme
  else match diasDesdeNotificacao with
    | none => .emAtraso
    | some k => if k ≤ 15 then .notificado else .comunicadoFiscalizacao

/-- Source: Portaria 145/2017 [corpo] art. 11 n.º 3 (vigor 2019-01-19). In the paper-signature case of
art. 9 n.º 4 the recipient keeps the paper e-GAR until the producer confirms on the platform. -/
def destinatarioGuardaPapel (assinaturaPapel produtorConfirmou : Bool) : Bool :=
  assinaturaPapel && !produtorConfirmou

theorem prazos_produtor_destinatario_iguais : estadoProdutor = estadoDestinatario := rfl

/-- Reporting to inspection needs the notice (sent at the earliest on day 31) plus more than 15 days. -/
theorem comunicacao_nao_antes_dia_47 (c : Bool) (d n k : Nat) (hn : 31 ≤ n) (hk : d = n + k)
    (h : estadoProdutor c d (some k) = .comunicadoFiscalizacao) : 47 ≤ d := by
  unfold estadoProdutor at h
  by_cases h1 : (c || decide (d ≤ 30)) = true
  · simp [h1] at h
  · simp only [h1] at h
    by_cases h2 : k ≤ 15
    · simp [h2] at h
    · omega

/-- Source: Portaria 145/2017 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Producer/holder, carrier and
recipient keep e-GARs (paper or electronic) for five years from `inicio`. -/
def fimConservacao (inicio : Date) : Date := ⟨inicio.y + 5, inicio.m, inicio.d⟩
def deveConservar (inicio hoje : Date) : Bool := decide (hoje < fimConservacao inicio)

end Law.Acts.Varios.P1899
