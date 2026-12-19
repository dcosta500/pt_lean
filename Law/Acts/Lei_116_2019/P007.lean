import Law.Common

/-!
# Lei 116/2019 — inclusive education (republished DL 54/2018), batch 007

Articles formalized:
* decreto art. 3 — 30-day period, from publication (2019-09-13), to regulate the amendments.
* anexo art. 2 — the definitions that carry a decidable rule: significant vs non-significant curricular
  adaptations (b, c) and when the plano individual de transição is conceived (i).
* anexo art. 20 — identification of the need for measures: who may initiate (n.º 1), the director's 3
  business-day period (n.º 4), the team's 10 business-day return when only universal measures (n.º 5),
  and the onward return to the class teacher (n.º 6).
* anexo art. 21 — RTP: 30 business-day ceiling (n.º 7), PEI attached iff significant adaptations (n.º 6),
  interim evaluation for multi-year measures (n.º 5), implementation needs parental agreement (n.º 9),
  coordinator (n.º 10).
* anexo art. 22 — parental approval within 5 business days (n.º 1), homologation by the director after
  agreement (n.º 4) within 10 business days (n.º 5).
* anexo art. 25 — PIT whenever there is a PEI (n.º 1), starting three years before the age limit (n.º 3),
  signatures (n.º 4).
* anexo art. 31 — transition of students under the extinct currículo específico individual (n.os 1, 2, 4, 6).
* anexo art. 32 n.º 2, art. 33 n.os 5–8, art. 35, art. 37 — implementation deadlines and evaluation cycle.

Modelling choices and readings:
* Business-day periods are counted on an abstract ordinal of business days (`BDay`): a period of `n`
  business days "a contar do dia útil seguinte" to day `p` ends on day `p + n`. The school calendar
  (which days are business days) is outside the text.
* Calendar-day periods ("30 dias") end `n` days after the trigger (`Date.addDays`); the trigger day is
  excluded. Whether an end date falling on a weekend moves is not stated here and is not modelled
  (note: the art. 3 deadline, 2019-10-13, is a Sunday).
* Art. 22 n.º 5 gives the director 10 business days without saying from when; read as from the submission
  for homologation after parental agreement (n.º 4). Under that reading the longest regular path from
  presentation to mobilization is 30 + 5 + 10 = 45 business days (`max_path_to_mobilization`).
* "Consoante o caso" (art. 21 n.º 10) is not resolved by the text: the coordinator is whichever of the three
  roles the student has, taken as input.
* Ages / dates for the PIT are measured in months on an abstract scale; the age limit of compulsory
  schooling is a parameter (not stated in this batch).
* The entry into force of the annexed decree-law is a parameter (`entradaVigor`); it is not given here.

Notes (not findings):
* Art. 2 i) ties the PIT to students "com adaptações significativas", art. 25 n.º 1 to every student with a
  PEI. Since a PEI is attached exactly when significant adaptations are proposed (art. 21 n.º 6), the two
  coincide for PEIs made under this regime (`pit_triggers_agree`). Legacy PEIs (art. 31) are re-made via
  a new RTP, so no gap results.
* Art. 31 n.º 4 (PIT for those reaching the age limit within three years of entry into force) covers
  exactly the students whose art. 25 n.º 3 window had already opened at that date
  (`transitional_pit_iff_window_open`), a consistent transitional rule.
* Art. 22: no consequence is given if parents stay silent past the 5 business days; under art. 21 n.º 9
  the measures then simply cannot be implemented (`no_agreement_no_mobilization`).
* Art. 33 n.º 8 sets a 90-day period without a trigger; read from entry into force.
* Art. 37 n.º 2: until the portaria is published the previous legislation stays in force.
* Outside this batch (not formalized): anexo art. 24 n.º 1 refers the PEI to "n.º 6 do artigo 22.º",
  whereas the PEI is provided for in art. 21 n.º 6 (a cross-reference slip; changes no rule here).

Left out: purely organisational or descriptive paragraphs (art. 20 n.os 2–3, 7; art. 21 n.os 1–4, 8;
art. 22 n.os 2, 6; art. 25 n.º 2; art. 31 n.os 3, 5; art. 32 n.os 1, 3; art. 33 n.os 1–4) and the purely
descriptive definitions of art. 2. Triaged: none.

Findings: none.
-/

namespace Law.Acts.Lei_116_2019.P007
open Law

/-! ## Decreto art. 3 — regulation of the amendments -/

/-- Source: Lei 116/2019 [decreto] art. 3 (vigor 1900-01-01). Publication date of the Lei (DR n.º 176/2019,
Série I de 2019-09-13), the trigger of the regulation period. -/
def publicacao : Date := ⟨2019, 9, 13⟩

/-- Source: Lei 116/2019 [decreto] art. 3 (vigor 1900-01-01). The Government must regulate the amendments
to DL 54/2018 within 30 days after publication. -/
def prazoRegulamentacao : Date := publicacao.addDays 30

/-- Source: Lei 116/2019 [decreto] art. 3 (vigor 1900-01-01). Regulation is timely iff made by the end of
the 30-day period. -/
def regulamentacaoTempestiva (d : Date) : Bool := decide (d ≤ prazoRegulamentacao)

theorem prazoRegulamentacao_eq : prazoRegulamentacao = ⟨2019, 10, 13⟩ := by decide +kernel

/-- The end date of the art. 3 period falls on a Sunday (weekday 6). -/
theorem prazoRegulamentacao_sunday : prazoRegulamentacao.weekday = 6 := by decide +kernel

/-! ## Anexo art. 2 — definitions with a decidable content -/

inductive Adaptacao | naoSignificativa | significativa
  deriving DecidableEq, Repr

/-- Source: Lei 116/2019 [anexo] art. 2 b) c) (vigor 1900-01-01). A curricular adaptation is significant
iff it has impact on (compromises) the learnings in the curricular documents, requiring substitute
learnings; otherwise it is non-significant. The impact is a judgment input. -/
def classificaAdaptacao (impactaAprendizagens : Bool) : Adaptacao :=
  if impactaAprendizagens then .significativa else .naoSignificativa

/-- Source: Lei 116/2019 [anexo] art. 2 i) (vigor 1900-01-01). The PIT is conceived, three years before the
age limit of compulsory schooling, for each youth attending school with significant adaptations.
Ages in months; `idadeLimite` is a parameter. -/
def pitDefinicao (idadeLimite idade : Nat) (adaptacoesSignificativas : Bool) : Bool :=
  adaptacoesSignificativas && decide (idadeLimite - 36 ≤ idade)

/-! ## Anexo art. 20 — identification process -/

/-- Ordinal of a business day in the school calendar. -/
abbrev BDay := Nat

inductive Iniciador | pais | intervencaoPrecoce | docente | outroTecnico | outro
  deriving DecidableEq, Repr

/-- Source: Lei 116/2019 [anexo] art. 20 n.º 1 (vigor 1900-01-01). Who may initiate the identification:
parents/guardians, early-intervention services, teachers, or other technicians/services working with
the child. -/
def podeIniciar : Iniciador → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 116/2019 [anexo] art. 20 n.º 4 (vigor 1900-01-01). Last business day for the director to ask
the multidisciplinary team for an RTP: 3 business days counted from the business day after presentation. -/
def prazoDiretorPedido (apresentacao : BDay) : BDay := apresentacao + 3

/-- Source: Lei 116/2019 [anexo] art. 20 n.º 5 (vigor 1900-01-01). When the team concludes that only universal
measures apply, it returns the process to the director within 10 business days counted from the
business day after its deliberation. -/
def prazoDevolucaoUniversais (deliberacao : BDay) : BDay := deliberacao + 10

inductive Destino | relatorioTecnicoPedagogico | devolucaoProfessor
  deriving DecidableEq, Repr

/-- Source: Lei 116/2019 [anexo] art. 20 n.º 5 n.º 6 (vigor 1900-01-01). If the team concludes that only
universal measures are needed, the process goes back (via the director) to the class teacher / class
director for communication to the parents; otherwise the team draws up the RTP (art. 21). -/
def destinoProcesso (apenasUniversais : Bool) : Destino :=
  if apenasUniversais then .devolucaoProfessor else .relatorioTecnicoPedagogico

/-! ## Anexo art. 21 — technical-pedagogical report (RTP) -/

/-- Source: Lei 116/2019 [anexo] art. 21 n.º 7 (vigor 1900-01-01). The RTP must be concluded at the latest
30 business days after the presentation to the director under art. 20 n.º 2. -/
def prazoRTP (apresentacao : BDay) : BDay := apresentacao + 30

/-- Source: Lei 116/2019 [anexo] art. 21 n.º 6 (vigor 1900-01-01). A PEI accompanies (is part of) the RTP
whenever significant curricular adaptations are proposed. -/
def peiObrigatorio (adaptacoes : List Adaptacao) : Bool := adaptacoes.contains .significativa

/-- Source: Lei 116/2019 [anexo] art. 21 n.º 5 (vigor 1900-01-01). A multi-year RTP must define interim
evaluation moments; a single-year RTP need not. -/
def rtpPlurianualValido (plurianual : Bool) (momentosIntercalares : Nat) : Bool :=
  !plurianual || decide (0 < momentosIntercalares)

inductive Papel | educadorInfancia | professorTitular | diretorTurma
  deriving DecidableEq, Repr

/-- Source: Lei 116/2019 [anexo] art. 21 n.º 10 (vigor 1900-01-01). The coordinator of implementation is the
educador de infância, professor titular de turma or diretor de turma "consoante o caso": the role the
student's group/class has (input). -/
def coordenador (papelDaTurma : Papel) : Papel := papelDaTurma

/-! ## Anexo art. 22 — approval and homologation -/

/-- Source: Lei 116/2019 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Parents approve the RTP within 5 business
days after its conclusion. -/
def prazoAprovacaoPais (conclusao : BDay) : BDay := conclusao + 5

/-- Source: Lei 116/2019 [anexo] art. 22 n.º 5 (vigor 1900-01-01). The director has 10 business days to
homologate and mobilize the measures; read as counted from the submission after parental agreement. -/
def prazoHomologacao (submissao : BDay) : BDay := submissao + 10

/-- State of an RTP after the parents' and director's steps. -/
structure EstadoRTP where
  concordanciaPais : Bool
  /-- n.º 3: reasons of disagreement annexed by the parents. -/
  fundamentosDiscordanciaAnexos : Bool
  homologadoDiretor : Bool
  ouvidoConselhoPedagogico : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 116/2019 [anexo] art. 22 n.º 4 (vigor 1900-01-01). Submission for homologation only after
parental agreement; homologation requires hearing the conselho pedagógico. -/
def homologacaoRegular (e : EstadoRTP) : Bool :=
  !e.homologadoDiretor || (e.concordanciaPais && e.ouvidoConselhoPedagogico)

/-- Source: Lei 116/2019 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Parents who disagree must annex their
reasons to the RTP. -/
def discordanciaFundamentada (e : EstadoRTP) : Bool :=
  e.concordanciaPais || e.fundamentosDiscordanciaAnexos

/-- Source: Lei 116/2019 [anexo] art. 21 n.º 9 (vigor 1900-01-01). Measures in the RTP may be mobilized only
with parental agreement and (art. 22 n.º 4–5) after homologation by the director. -/
def podeMobilizar (e : EstadoRTP) : Bool :=
  e.concordanciaPais && e.homologadoDiretor && e.ouvidoConselhoPedagogico

theorem no_agreement_no_mobilization (e : EstadoRTP) (h : e.concordanciaPais = false) :
    podeMobilizar e = false := by
  simp [podeMobilizar, h]

/-- With every step taken at the last permitted business day, the director's request (art. 20 n.º 4) still
leaves the team at least 27 business days of the 30-day RTP ceiling. -/
theorem team_window_after_request (p : BDay) : prazoRTP p - prazoDiretorPedido p = 27 := by
  unfold prazoRTP prazoDiretorPedido BDay; omega

/-- Longest regular path from presentation to mobilization: RTP ceiling (30) + parental approval (5)
+ homologation (10) = 45 business days. -/
theorem max_path_to_mobilization (p c s h : BDay)
    (hc : c ≤ prazoRTP p) (hs : s ≤ prazoAprovacaoPais c) (hh : h ≤ prazoHomologacao s) :
    h ≤ p + 45 := by
  unfold prazoRTP prazoAprovacaoPais prazoHomologacao BDay at *; omega

/-! ## Anexo art. 25 — plano individual de transição (PIT) -/

/-- Source: Lei 116/2019 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Every student with a PEI must have it
complemented by a PIT. -/
def pitObrigatorio (temPEI : Bool) : Bool := temPEI

/-- Source: Lei 116/2019 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Implementation of the PIT starts three
years (36 months) before the age limit of compulsory schooling (months, parameter). -/
def inicioPIT (idadeLimite : Nat) : Nat := idadeLimite - 36

/-- Source: Lei 116/2019 [anexo] art. 25 n.º 4 (vigor 1900-01-01). The PIT must be dated and signed by all
participating professionals and by the parents, and by the student whenever possible. -/
def pitAssinadoRegular (profissionaisTodos pais alunoPossivel alunoAssinou : Bool) : Bool :=
  profissionaisTodos && pais && (!alunoPossivel || alunoAssinou)

/-- Art. 2 i) and art. 25 n.º 1 agree for PEIs made under this regime: by art. 21 n.º 6 a PEI exists
exactly when significant adaptations are proposed, so both define the same PIT population (within the
art. 25 n.º 3 age window). -/
theorem pit_triggers_agree (idadeLimite idade : Nat) (adaptacoes : List Adaptacao) :
    pitDefinicao idadeLimite idade (peiObrigatorio adaptacoes)
      = (pitObrigatorio (peiObrigatorio adaptacoes) && decide (inicioPIT idadeLimite ≤ idade)) := by
  simp [pitDefinicao, pitObrigatorio, inicioPIT]

/-! ## Anexo art. 31 — transition from the extinct currículo específico individual (CEI) -/

/-- Source: Lei 116/2019 [anexo] art. 31 n.º 1 n.º 2 (vigor 1900-01-01). A student under the CEI at entry
into force must have the PEI reassessed and a new RTP drawn up; a new PEI is required whenever the RTP
contemplates significant adaptations. Returns (RTP required, PEI required). -/
def transicaoCEI (abrangidoCEI : Bool) (adaptacoes : List Adaptacao) : Bool × Bool :=
  (abrangidoCEI, abrangidoCEI && peiObrigatorio adaptacoes)

/-- Source: Lei 116/2019 [anexo] art. 31 n.º 4 (vigor 1900-01-01). A transitional PIT is drawn up for students
who reach the age limit within the three years following entry into force. Time in months: `idadeEntrada`
is the student's age at entry into force. -/
def pitTransitorio (idadeLimite idadeEntrada : Nat) : Bool :=
  decide (idadeEntrada < idadeLimite) && decide (idadeLimite ≤ idadeEntrada + 36)

/-- Source: Lei 116/2019 [anexo] art. 31 n.º 6 (vigor 1900-01-01). The RTP and PEI of n.os 1–2 must be ready
before the start of the school year in which the decree-law takes effect (day ordinals). -/
def transicaoTempestiva (elaboracao inicioAnoLetivo : Nat) : Bool := decide (elaboracao < inicioAnoLetivo)

/-- Art. 31 n.º 4 picks out exactly the (still in-school) students whose art. 25 n.º 3 PIT window had
already opened at entry into force. -/
theorem transitional_pit_iff_window_open (L a : Nat) :
    pitTransitorio L a = (decide (a < L) && decide (inicioPIT L ≤ a)) := by
  simp only [pitTransitorio, inicioPIT]
  by_cases h1 : a < L <;> by_cases h2 : L ≤ a + 36 <;> by_cases h3 : L - 36 ≤ a <;> simp_all <;> omega

/-! ## Anexo arts. 32, 33, 35, 37 — implementation deadlines -/

/-- Source: Lei 116/2019 [anexo] art. 32 n.º 2 (vigor 1900-01-01). The inclusive-practice support manual is
drawn up and made available within 30 days after entry into force. -/
def prazoManual (entradaVigor : Date) : Date := entradaVigor.addDays 30

/-- Source: Lei 116/2019 [anexo] art. 35 (vigor 1900-01-01). The multidisciplinary teams start operating
within 30 days of entry into force. -/
def prazoEquipas (entradaVigor : Date) : Date := entradaVigor.addDays 30

/-- Source: Lei 116/2019 [anexo] art. 33 n.º 8 (vigor 1900-01-01). Portaria on statistical indicators
within 90 days (trigger not stated; read as entry into force). -/
def prazoPortariaIndicadores (entradaVigor : Date) : Date := entradaVigor.addDays 90

/-- Source: Lei 116/2019 [anexo] art. 33 n.º 7 (vigor 1900-01-01). The Ministry evaluates implementation
within two years after entry into force (years after entry). -/
def prazoAvaliacaoInicial : Nat := 2

/-- Source: Lei 116/2019 [anexo] art. 33 n.º 6 (vigor 1900-01-01). Every five years the Government member
promotes an evaluation: year `k` after entry is a quinquennial evaluation year iff `k` is a positive
multiple of 5. -/
def anoAvaliacaoQuinquenal (k : Nat) : Bool := decide (0 < k) && k % 5 == 0

/-- Source: Lei 116/2019 [anexo] art. 33 n.º 5 (vigor 1900-01-01). The meta-analysis report on the IGEC
evaluation is presented every year. -/
def anoRelatorioMetaAnalise (_k : Nat) : Bool := true

/-- The two-year evaluation (n.º 7) always precedes the first quinquennial one (n.º 6). -/
theorem initial_evaluation_before_quinquennial (k : Nat) (h : anoAvaliacaoQuinquenal k = true) :
    prazoAvaliacaoInicial < k := by
  show 2 < k
  simp [anoAvaliacaoQuinquenal] at h
  omega

inductive RegimeEducacaoEspecial | legislacaoAnterior | portaria
  deriving DecidableEq, Repr

/-- Source: Lei 116/2019 [anexo] art. 37 n.º 1 n.º 2 (vigor 1900-01-01). Access, attendance and funding of
special-education establishments are set by portaria (due within 30 days); until it is published the
previous legislation stays in force. -/
def regimeEducacaoEspecial (portariaPublicada : Bool) : RegimeEducacaoEspecial :=
  if portariaPublicada then .portaria else .legislacaoAnterior

/-- Source: Lei 116/2019 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Deadline of the special-education
portaria: 30 days (from entry into force). -/
def prazoPortariaEducacaoEspecial (entradaVigor : Date) : Date := entradaVigor.addDays 30

end Law.Acts.Lei_116_2019.P007
