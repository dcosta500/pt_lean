import Law.Common
import Law.Majorias.Votes
import Law.Prazos.Counting

/-!
# DL 36/2023 (CCDR, I. P.): decreto arts. 3, 4; anexo arts. 1, 5, 12, 16, 18, 21, 24, 27, 28 (batch 007)

## Articles formalized
* decreto art. 3 (integration of DRAP, DRC and IAPMEI departments: deadlines, managers stay in office),
* decreto art. 4 (restructuring: deadline counted from the statutes portaria, fate of the comissões de serviço),
* anexo art. 1 n.º 2 (60 working days for the statutes portaria),
* anexo art. 5 (when a request must go to the conferência de serviços),
* anexo art. 12 (contrato de gestão: one-month deadlines and lapse of the designation),
* anexo art. 16 (election held within 90 days of the local elections, convened at least 30 days before),
* anexo art. 18 (four-year mandates, three consecutive at most, cessation grounds, vacancies),
* anexo arts. 21 and 24 (meeting frequency and who can convene),
* anexo art. 27 (scheduling within 10 days, notice of 3 days, postponement of at most 5 days),
* anexo art. 28 (quorum and majorities of the internal and external conferências de serviços).

## Modelling choices and readings
* Working-day periods (decreto arts. 3 n.º 2, 4 n.º 3; anexo art. 1 n.º 2) are counted as `Nat` working-day offsets;
  the calendar is not modelled. Decreto art. 3 n.º 2 does not say when the 60 working days start: they are read as
  counted from the entry into force of the decree-law (the only trigger in sight).
* Anexo art. 16: days are `Nat` day numbers; "nos 90 dias seguintes" = days 1..90 after the local election day;
  "antecedência mínima de 30 dias" = convocation day + 30 <= election day.
* Month periods (anexo arts. 12 n.ºs 2-3, 18 n.º 2 b), 18 n.º 5) use `Law.Prazos.addMonths` (CC art. 279 c)).
* Anexo art. 12 n.º 3: "caducando a respetiva designação quando ultrapassado este prazo por causa imputável ao membro
  do conselho diretivo ou o prazo estabelecido no número anterior" is read as two grounds: the contract deadline
  missed by the member's fault, or the proposal deadline of n.º 2 missed (no fault requirement is attached to it).
* Anexo art. 28 n.º 3: "maioria absoluta" is read as of the members present; "o voto favorável dos representantes das
  autarquias locais" as every local-authority representative present voting in favour. N.º 2 "consenso" is a `Bool`.
* Judgment facts (grounds of art. 18 n.º 3, "impossibilidade fundamentada", "necessidade de reformular") are `Bool`s.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* Anexo art. 18 n.º 2 e) and f): depends on the reading. By e) the Government ends a mandate only on
  one of the grounds of n.º 3, «após audiência prévia do respetivo titular» and after hearing the
  conselho regional. By f) the mandate ends «Por resolução do Conselho de Ministros, sob proposta do
  membro do Governo responsável pela coesão territorial ou, no caso dos vice-presidentes a que se
  refere o n.º 5 do artigo 13.º, ouvido o presidente do conselho diretivo da CCDR, I. P., sob
  proposta dos membros do Governo de cuja superintendência e tutela dependem».
  - f) is a second cause, for every member: the elected president can be removed with no ground and
    no hearing, and the guarantees of e) and n.º 3 can be bypassed (`alinea_f_contorna_alinea_e`).
  - f) only says who proposes the resolution that e) already asks for: the grounds and the hearing
    are still needed. No defect. No theorem encodes this reading.

## Notes (not findings)
* Anexo art. 18 n.º 2 g) refers to caducity "nos termos do n.º 5 do artigo 12.º"; n.º 5 of art. 12 is about
  remuneration; caducity is in art. 12 n.º 3, which applies anyway (`caducaDesignacao`). Wrong cross-reference,
  no rule lost.
* Anexo art. 12 n.ºs 4 and 6 say the same thing twice.
* Anexo art. 18 n.º 5 regulates the vacancy of the vice-president of art. 13 n.º 3 only; a vacancy of the
  vice-president elected under art. 13 n.º 4 has no rule in this article.
* `prr_excluido_apesar_fundos_europeus`: art. 5 n.º 3 removes PRR projects although they are EU-funded (n.º 1 b)).
* `reestruturacao_ate_120_se_portaria_a_tempo`: decreto art. 4 n.º 3 is bounded only if the portaria of anexo art. 1
  n.º 2 is on time; a late portaria postpones the restructuring without limit (`reestruturacao_sem_limite`).

## Left out
* Lists of integrated services and attributions (decreto arts. 3 n.º 1, 4 n.ºs 1-2 are encoded only
  as the entity kinds that drive the deadlines), anexo art. 1 n.º 1 (legal nature), art. 16 n.ºs 3-8
  (regulation, places, litigation), art. 28 n.º 4 (oral opinions).
-/

namespace Law.Acts.DL_36_2023.P007

open Law Law.Majorias.Votes
open Law.Prazos (mesesAntes)

/-! ## Decreto art. 3 — integration -/

/-- The three kinds of services integrated in the CCDR (art. 3 n.º 1 a), b), c)). -/
inductive Integrado
  | drap   -- a) Direções Regionais de Agricultura e Pescas
  | drc    -- b) Direções Regionais da Cultura
  | iapmei -- c) departamentos de licenciamento do IAPMEI
  deriving DecidableEq, Repr

/-- Fixed end date of n.º 3. -/
def limiteN3 : Date := ⟨2024, 3, 31⟩

/-- Source: DL 36/2023 [decreto] art. 3 n.º 2 e n.º 3 (vigor 1900-01-01). Integration done on time: DRAP within 60
working days (`du` = working days since entry into force of the decree-law); DRC and IAPMEI by 31 March 2024. -/
def integracaoNoPrazo : Integrado → (du : Nat) → (data : Date) → Bool
  | .drap, du, _ => decide (du ≤ 60)
  | .drc, _, data => decide (data ≤ limiteN3)
  | .iapmei, _, data => decide (data ≤ limiteN3)

/-- Source: DL 36/2023 [decreto] art. 3 n.º 4 (vigor 1900-01-01). Directors and heads of the integrated entities stay
in office until their integration process is concluded. -/
def dirigenteEmFuncoesInt (integracaoConcluida : Bool) : Bool := !integracaoConcluida

/-! ## Anexo art. 1 n.º 2 and decreto art. 4 — statutes and restructuring -/

/-- Source: DL 36/2023 [anexo] art. 1 n.º 2 (vigor 1900-01-01). The statutes portaria is due within 60 working days
of the entry into force of the decree-law (`du` = working days elapsed). -/
def portariaEstatutosNoPrazo (du : Nat) : Bool := decide (du ≤ 60)

/-- Source: DL 36/2023 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Last working day (counted from the entry into force
of the decree-law) for concluding a restructuring: 60 working days after the statutes portaria enters into force
(`vigorPortaria`, same count). -/
def limiteReestruturacao (vigorPortaria : Nat) : Nat := vigorPortaria + 60

/-- Kind of post held in a restructured service (art. 4 n.º 4). -/
inductive Cargo
  | direcaoSuperior
  | direcaoIntermediaOuChefia
  deriving DecidableEq, Repr

/-- Source: DL 36/2023 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Whether the comissão de serviço continues: top
managers' commissions do not cease because of the restructuring; intermediate managers and heads stay until the
restructuring ends, unless a grounded decision ends them because the restructuring requires a new orientation. -/
def comissaoMantem : Cargo → (concluida decisaoFundamentada necessidadeReorientar : Bool) → Bool
  | .direcaoSuperior, _, _, _ => true
  | .direcaoIntermediaOuChefia, concluida, dec, nec => !concluida && !(dec && nec)

theorem reestruturacao_ate_120_se_portaria_a_tempo (p : Nat) (h : portariaEstatutosNoPrazo p = true) :
    limiteReestruturacao p ≤ 120 := by
  simp [portariaEstatutosNoPrazo, limiteReestruturacao] at *; omega

theorem reestruturacao_sem_limite (n : Nat) : ∃ p, limiteReestruturacao p > n :=
  ⟨n, by simp [limiteReestruturacao]⟩

/-- Integration (art. 3) and restructuring (art. 4) treat intermediate managers alike only up to the grounded
early termination, which art. 3 n.º 4 does not provide. -/
theorem integracao_sem_cessacao_antecipada :
    dirigenteEmFuncoesInt false = true ∧ comissaoMantem .direcaoIntermediaOuChefia false true true = false := by
  decide

/-! ## Anexo art. 5 — mandatory conferência de serviços -/

/-- A request for licensing, authorization or opinion. Money in cents. -/
structure Pedido where
  orgaosEnvolvidos : Nat
  investimentoInicialBruto : Cents
  fundosEuropeus : Bool
  aiaPelaCCDR : Bool
  prr : Bool
  pin : Bool

/-- Source: DL 36/2023 [anexo] art. 5 n.º 1 a) (vigor 1900-01-01). 3 000 000 euros in cents. -/
def limiarInvestimento : Cents := 300000000

/-- Source: DL 36/2023 [anexo] art. 5 n.º 1 e n.º 3 (vigor 1900-01-01). Must be decided in a conferência de serviços:
more than one organ or service, at least one of a) investment >= 3 M euros, b) EU funds, c) AIA with the CCDR as
authority; except PRR projects and PIN projects. -/
def conferenciaObrigatoria (r : Pedido) : Bool :=
  decide (r.orgaosEnvolvidos > 1) &&
  (decide (r.investimentoInicialBruto ≥ limiarInvestimento) || r.fundosEuropeus || r.aiaPelaCCDR) &&
  !(r.prr || r.pin)

theorem prr_excluido_apesar_fundos_europeus (r : Pedido) (h : r.prr = true) :
    conferenciaObrigatoria r = false := by
  simp [conferenciaObrigatoria, h]

theorem limiar_inclusivo (n : Nat) (h : n > 1) :
    conferenciaObrigatoria ⟨n, 300000000, false, false, false, false⟩ = true ∧
    conferenciaObrigatoria ⟨n, 299999999, false, false, false, false⟩ = false := by
  simp [conferenciaObrigatoria, limiarInvestimento, h]

theorem orgao_unico_nunca (r : Pedido) (h : r.orgaosEnvolvidos ≤ 1) : conferenciaObrigatoria r = false := by
  simp [conferenciaObrigatoria]; intro; omega

/-! ## Anexo art. 12 — contrato de gestão -/

/-- Source: DL 36/2023 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The board's proposal is due within one month of
the designation. -/
def limiteProposta (designacao : Date) : Date := Law.Prazos.addMonths designacao 1

/-- Source: DL 36/2023 [anexo] art. 12 n.º 3 (vigor 1900-01-01). The contract is due within one month of receipt of
the proposal. -/
def limiteContrato (rececao : Date) : Date := Law.Prazos.addMonths rececao 1

/-- Source: DL 36/2023 [anexo] art. 12 n.º 3 (vigor 1900-01-01). The member's designation lapses when the contract
deadline is missed by the member's fault, or when the proposal deadline of n.º 2 is missed. `contrato = none`: not
signed by `hoje`. -/
def caducaDesignacao (designacao rececao hoje : Date) (contrato : Option Date) (culpaMembro : Bool) : Bool :=
  let late (lim : Date) : Bool := match contrato with
    | some c => decide (lim < c)
    | none => decide (lim < hoje)
  decide (limiteProposta designacao < rececao) || (late (limiteContrato rececao) && culpaMembro)

theorem caducidade_sem_culpa_por_proposta_tardia :
    caducaDesignacao ⟨2024, 1, 10⟩ ⟨2024, 2, 11⟩ ⟨2024, 2, 12⟩ (some ⟨2024, 2, 12⟩) false = true := by decide

theorem contrato_tardio_sem_culpa_nao_caduca :
    caducaDesignacao ⟨2024, 1, 10⟩ ⟨2024, 2, 1⟩ ⟨2024, 6, 1⟩ none false = false := by decide

/-- Source: DL 36/2023 [anexo] art. 12 n.º 5 (vigor 1900-01-01). The contract may not set specific remuneration,
indemnity or severance regimes; a clause of that kind is not allowed. -/
def clausulaPermitida (regimeRemuneratorioEspecifico compensacaoCessacao contrariaLei : Bool) : Bool :=
  !(regimeRemuneratorioEspecifico || compensacaoCessacao || contrariaLei)

/-! ## Anexo art. 16 — electoral calendar -/

/-- Source: DL 36/2023 [anexo] art. 16 n.ºs 1-2 (vigor 1900-01-01). Day numbers: the election falls within the 90 days
after the local elections and is convened at least 30 days before. -/
def calendarioValido (autarquicas convocatoria eleicao : Nat) : Bool :=
  decide (autarquicas < eleicao ∧ eleicao ≤ autarquicas + 90 ∧ convocatoria + 30 ≤ eleicao)

theorem convocatoria_ate_dia_60 (a c e : Nat) (h : calendarioValido a c e = true) : c ≤ a + 60 := by
  simp [calendarioValido] at h; omega

theorem dia_60_ainda_possivel (a : Nat) : calendarioValido a (a + 60) (a + 90) = true := by
  simp [calendarioValido]

/-! ## Anexo art. 18 — mandates -/

/-- Source: DL 36/2023 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Mandate length in years. -/
def duracaoMandato : Nat := 4

/-- Source: DL 36/2023 [anexo] art. 18 n.º 1 (vigor 1900-01-01). A new mandate may start only if fewer than three
consecutive mandates have just been served, in this or any other CCDR. -/
def podeIniciarMandato (consecutivosAnteriores : Nat) : Bool := decide (consecutivosAnteriores < 3)

theorem maximo_doze_anos_seguidos (k : Nat) (h : podeIniciarMandato k = true) :
    (k + 1) * duracaoMandato ≤ 12 := by
  simp [podeIniciarMandato, duracaoMandato] at *; omega

/-- Source: DL 36/2023 [anexo] art. 18 n.º 2 b) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Renunciation or resignation needs written notice to the
minister at least three months before it takes effect. -/
def renunciaValida (comunicacao efeito : Date) : Bool :=
  decide (comunicacao ≤ mesesAntes efeito 3)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : renunciaValida ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- The grounds of art. 18 n.º 3 a) to e). -/
structure Fundamentos where
  incumprimentoOrientacoes : Bool
  violacaoResultados : Bool
  infracoesGraves : Bool
  violacaoPrincipiosGestao : Bool
  comportamentoOfensivo : Bool

def Fundamentos.algum (g : Fundamentos) : Bool :=
  g.incumprimentoOrientacoes || g.violacaoResultados || g.infracoesGraves || g.violacaoPrincipiosGestao ||
    g.comportamentoOfensivo

/-- Source: DL 36/2023 [anexo] art. 18 n.º 2 e) e n.º 3 (vigor 1900-01-01). Government deliberation ending the
mandate: needs a ground of n.º 3, prior hearing of the holder, the conselho regional heard, and a RCM. -/
def cessacaoAlineaE (g : Fundamentos) (audienciaPrevia conselhoRegionalOuvido rcm : Bool) : Bool :=
  g.algum && audienciaPrevia && conselhoRegionalOuvido && rcm

/-- Members of the conselho diretivo (anexo art. 13 n.ºs 2-5). -/
inductive Membro
  | presidente
  | vpAutarcas      -- art. 13 n.º 3
  | vpConselho      -- art. 13 n.º 4
  | vpDesignado     -- art. 13 n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 36/2023 [anexo] art. 18 n.º 2 f) (vigor 1900-01-01). RCM ending the mandate: on the proposal of the
minister for territorial cohesion, or, for the designated vice-presidents, of the sectoral ministers after hearing the
president. No ground is required (f) read as a cause of its own, see Findings). -/
def cessacaoAlineaF : Membro → (rcm propostaCoesao propostaSectorial presidenteOuvido : Bool) → Bool
  | .vpDesignado, rcm, _, ps, po => rcm && ps && po
  | _, rcm, pc, _, _ => rcm && pc

/-- Source: DL 36/2023 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The mandate ceases on any of a) to g); the
procedural grounds e) and f) are as above, the others are `Bool` inputs. -/
def mandatoCessa (m : Membro) (termo renuncia incompatibilidade extincao caducidade : Bool)
    (g : Fundamentos) (aud cr rcm pc ps po : Bool) : Bool :=
  termo || renuncia || incompatibilidade || extincao || cessacaoAlineaE g aud cr rcm ||
    cessacaoAlineaF m rcm pc ps po || caducidade

/-- Finding that depends on the reading: if f) is a cause of its own, the elected president, with no
ground of n.º 3 and no hearing, cannot be removed under e) but can be removed under f). If f) only
says who proposes the resolution of e), there is no defect. -/
theorem alinea_f_contorna_alinea_e :
    let g : Fundamentos := ⟨false, false, false, false, false⟩
    (∀ aud cr rcm, cessacaoAlineaE g aud cr rcm = false) ∧
    cessacaoAlineaF .presidente true true false false = true ∧
    mandatoCessa .presidente false false false false false g false false true true false false = true := by
  decide

/-- Source: DL 36/2023 [anexo] art. 18 n.º 5 (vigor 1900-01-01). The new vice-president of art. 13 n.º 3 is
designated within three months of the vacancy. -/
def designacaoVacaturaNoPrazo (vacatura designacao : Date) : Bool :=
  decide (designacao ≤ Law.Prazos.addMonths vacatura 3)

/-- Source: DL 36/2023 [anexo] art. 18 n.º 6 (vigor 1900-01-01). A substitute or successor serves only until the end
of the predecessor's mandate. -/
def termoNovoTitular (termoAnterior : Date) : Date := termoAnterior

/-! ## Anexo arts. 21 and 24 — meetings -/

/-- Councils of the CCDR. -/
inductive Conselho
  | regional          -- art. 21
  | intersectorial    -- art. 24
  deriving DecidableEq, Repr

/-- Source: DL 36/2023 [anexo] art. 21 (vigor 1900-01-01) (semestralmente); DL 36/2023 [anexo] art. 24 (vigor
1900-01-01) (trimestralmente). Minimum ordinary meetings per year. -/
def reunioesOrdinariasAno : Conselho → Nat
  | .regional => 2
  | .intersectorial => 4

/-- Source: DL 36/2023 [anexo] art. 21 (vigor 1900-01-01); DL 36/2023 [anexo] art. 24 (vigor 1900-01-01).
An extraordinary meeting is due when the president convenes it on own initiative, at the board's request, or at the
request of one third of the members (`pedintes` of `membros`). -/
def reuniaoExtraordinaria (iniciativaPresidente pedidoConselhoDiretivo : Bool) (pedintes membros : Nat) : Bool :=
  iniciativaPresidente || pedidoConselhoDiretivo || decide (3 * pedintes ≥ membros)

theorem um_terco_arredonda_para_cima :
    reuniaoExtraordinaria false false 10 31 = false ∧ reuniaoExtraordinaria false false 11 31 = true := by decide

/-! ## Anexo art. 27 — agenda -/

/-- Source: DL 36/2023 [anexo] art. 27 n.º 1 (vigor 1900-01-01). Scheduled for deliberation within at most 10 days
of the start of the procedure, and earlier if needed to keep the decision deadline (`prazoDecisao`, same day count). -/
def agendamentoNoPrazo (inicio agendamento prazoDecisao : Nat) : Bool :=
  decide (agendamento ≤ inicio + 10 ∧ agendamento ≤ prazoDecisao)

/-- Source: DL 36/2023 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Notice of the meeting at least three days before. -/
def convocatoriaValida (convocatoria reuniao : Nat) : Bool := decide (convocatoria + 3 ≤ reuniao)

/-- Source: DL 36/2023 [anexo] art. 27 n.º 2 (vigor 1900-01-01). A participating organ may propose a postponement of
at most 5 days, only on grounded impossibility. -/
def adiamentoAdmissivel (impossibilidadeFundamentada : Bool) (dias : Nat) : Bool :=
  impossibilidadeFundamentada && decide (dias ≤ 5)

/-- Source: DL 36/2023 [anexo] art. 27 n.º 3 (vigor 1900-01-01). The three parts of the agenda. -/
inductive ParteAgenda
  | novas        -- a) not yet considered
  | reapreciacao -- b) to be considered again
  | audiencia    -- c) prior hearing of the interested parties
  deriving DecidableEq, Repr

/-- Source: DL 36/2023 [anexo] art. 27 n.º 3 (vigor 1900-01-01). Which part an item goes into. -/
def parteDe (jaApreciada audienciaPrevia : Bool) : ParteAgenda :=
  if audienciaPrevia then .audiencia else if jaApreciada then .reapreciacao else .novas

/-! ## Anexo art. 28 — quorum and majority -/

/-- Source: DL 36/2023 [anexo] art. 28 n.º 1 (vigor 1900-01-01). Quorum: a majority of the legal number of voting
members, present physically or by telematic means. -/
def quorum (legal fisicos telematicos : Nat) : Prop := quorumCRP legal (fisicos + telematicos)

instance (l f t : Nat) : Decidable (quorum l f t) := inferInstanceAs (Decidable (2 * (f + t) > l))

/-- Source: DL 36/2023 [anexo] art. 28 n.º 2 (vigor 1900-01-01). Internal conference: consensus, or, if the CCDR
president puts it to a vote, a relative majority. -/
def aprovadaInterna (consenso votacao : Bool) (favor contra : Nat) : Bool :=
  if votacao then decide (plurality favor contra) else consenso

/-- Source: DL 36/2023 [anexo] art. 28 n.º 3 (vigor 1900-01-01). External conference: absolute majority of those
present (`absPresent`), and every local-authority representative votes in favour. -/
def aprovadaExterna (presentes favor : Nat) (autarquicosPresentes autarquicosFavor : Nat) : Bool :=
  decide (2 * favor > presentes) && decide (autarquicosFavor = autarquicosPresentes)

theorem autarquico_isolado_bloqueia (p f : Nat) :
    aprovadaExterna p f 2 1 = false := by
  simp [aprovadaExterna]

theorem quorum_telematico_conta : quorum 9 3 2 ∧ ¬ quorum 9 3 1 := by decide

/-- With the same votes, an external approval is always an internal approval by vote; not conversely. -/
theorem externa_implica_votacao_interna (p f a ap af : Nat) (h : f + a ≤ p)
    (hext : aprovadaExterna p f ap af = true) : aprovadaInterna false true f a = true := by
  simp [aprovadaExterna] at hext
  simp [aprovadaInterna, plurality]; omega

theorem votacao_interna_nao_implica_externa :
    aprovadaInterna false true 4 3 = true ∧ aprovadaExterna 10 4 0 0 = false := by decide

end Law.Acts.DL_36_2023.P007
