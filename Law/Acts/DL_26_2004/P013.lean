import Law.Common
import Law.Prazos.Auxiliares

/-!
# Estatuto do Notariado (DL 26/2004): substitution, impediments, fees, traineeship, licences, cessation,
# Conselho do Notariado, disciplinary limitation and sanctions

## Articles formalized
9 (substitution of the notary), 13 (impediments), 17 (fee table), 27 (traineeship length and its halving),
28 (acts and pay of trainees), 28-A (suspension and extension of the traineeship), 32 (examination jury),
33 (title and graduation), 35 (licences), 37 (installation and taking office), 40-A (establishment of EU
professionals), 40-E (associations from other Member States), 42 (exoneration), 43 (age limit), 51 (deposit of
books), 54 (meetings of the Conselho do Notariado), 64 (limitation of disciplinary proceedings), 67 n.º 4
(proceedings against office-holders of the Ordem), 70 (sanctions, limits, competence, effects), 71 (decidable
attenuating and aggravating circumstances), 74 (suspended execution), 75 (public hearing, two-thirds majority,
dues), 78 (payment of fines), 79 (communication and publicity).

## Modelling choices and readings
* Money in cents (`Cents`).
* Periods in days to do an act are working days (`Law.Prazos.fimDiasUteis`, CPA art. 87 c)): the
  Estatuto has no counting rule of its own, the disciplinary procedure takes the LTFP subsidiarily
  (art. 69 n.º 1), whose periods «contam-se nos termos do Código do Procedimento Administrativo»
  (Lei 35/2014 [decreto] art. 3), and the rest is administrative procedure. The other reading is
  consecutive days (`Law.Prazos.fimDoPrazo`, Código Civil art. 279 e)), with «15 dias» read as two
  weeks (art. 279 d)).
* The advance notices of arts. 42 and 43 n.º 2 are counted in consecutive days, and do not move
  from a Sunday or holiday. Art. 9 n.º 3 b) says «30 dias seguidos» itself.
* «Mais de» or «superior a» some months or years (arts. 13, 28-A n.º 2, 71 n.º 2 a), 75 n.º 4)
  compares two dates (`addMonths`): the whole last day is not yet «mais». A period that keeps
  something valid, running or barred (arts. 17 n.º 2, 33 n.º 3, 35 n.º 3, 71 n.º 3 c), 74)
  includes its last day (Código Civil art. 279 c)). A length fixed or asked for in months (arts.
  27, 28-A n.º 4, 70 n.º 1 d), 74 n.º 1, 75 n.º 1) is a number, and art. 64 counts whole months.
* Art. 71 n.º 2 a) «seguidos ou interpolados»: the days of interruption push the end of the five
  years.
* Ages use `addMonths`: born on 29 February, a notary is 70 on 28 February of a common year.
* The alçada of the Relação (art. 70 n.º 1 c), 71 n.º 3 f)) and the RMMG (art. 28 n.º 4) are parameters: their
  values are set outside this act.
* Facts left to judgment (serious prejudice, "motivo atendível"-style appraisals, "infrações muito graves",
  moderation in fees, the evaluation of the trainee) are named `Bool` inputs.
* Art. 9 n.º 1 / n.º 2: "Quando não seja possível a substituição nos termos do número anterior" is the input
  `substitutoProprioPossivel` (a notary designated by the absent one has consented). An unjustified absence of
  30 days or less is still a temporary absence and falls under n.º 1 when it may seriously harm users.
* Art. 13 n.º 2: "pessoa em situação análoga há mais de dois anos" is measured from the day the
  situation began to the day of the act. The notary acting himself as attorney is not among the
  cases of n.º 2 (only relatives are in c)); it is left to n.º 1.
* Art. 27 n.º 3 and n.º 4: the halving does not cumulate (`reducao_nao_cumula`). Phase lengths are fixed by
  regulation, so they are an input; halving uses integer division.
* Art. 27 n.º 1 counts the 12 months "da data de inscrição no estágio", while art. 28-A n.º 2 lets the traineeship
  be suspended for more than a year; the suspension is read as stopping the clock (`duracaoComProrrogacao`
  counts months of traineeship actually run). With the single extension of 28-A n.º 4, a halved traineeship
  reaches the ordinary 12 months (`reduzido_prorrogado_igual_normal`); this is a note, not a finding.
* Art. 51 n.º 2: ties between licences of the same date are not resolved by the text; `maisAntiga` keeps the
  first in the list. When there is no other notary in the municipality, n.º 1 still lets the Conselho choose
  "outro ou outros notários"; only failing that does n.º 6 send the books to the Ordem.
* Art. 64: n.º 9 "prazo normal de prescrição acrescido de metade" is applied to the longer criminal period of
  n.º 2 when there is one; the suspension counted is capped at 18 months (n.º 11).
* Art. 67 n.º 4 "maioria absoluta" is taken over the votes cast; the base is not stated.
* Art. 70 n.º 12: «reverte a favor do Estado, […] ou a favor do fundo de compensação […], nas
  proporções de 80 % e 20 %, respetivamente» is read as: fine of the Conselho → all to the State;
  fine of the Ordem → 80 % to the State, 20 % to the fund.
* Art. 70 n.º 4 cites art. 83 n.º 10 and art. 75 n.º 2 cites art. 83 n.º 11 for the same case; both were read:
  n.º 10 defines the case (duties owed only to the Ordem) and n.º 11 grants the power, so the two citations agree.
* Art. 75 n.º 4 allows suspension for unpaid dues although art. 70 n.º 8 ties suspension to grave infractions
  harming persons or property; read as a special rule, not a conflict.
* Art. 79: a suspension whose execution is suspended (art. 74) gets no edital (n.º 2 requires "suspensão
  efetiva") and n.º 5 lets the decision order publicity only for sanctions a) to c), so it is never published,
  though it is still annotated in the lists (n.º 4) (`suspensao_suspensa_sem_publicidade`). Read as deliberate.

## Findings
None.

## Left out
Art. 9 n.ºs 4, 5 and 7 (posting, the pool of notaries, costs borne by the substituted notary), art. 13 n.º 1
(duty of equidistance, judgment), art. 27 n.º 2 (content of the phases), art. 28 n.º 6, art. 33 n.º 2 (weighting of
the graduation is not stated), art. 51 n.ºs 4 and 5, art. 64 n.º 6, art. 67 n.ºs 1 to 3, art. 70 n.ºs 5 to 9, 11,
13, 16 to 18 (descriptive or judgment), art. 71 n.ºs 1, 2 b) to i), 3 a), b), e), art. 79 n.ºs 3, 6, 7.
-/

namespace Law.Acts.DL_26_2004.P013

open Law
open Law.Prazos (addMonths fimDiasUteis)

/-! ## Art. 9 — substitution -/

/-- Source: DL 26/2004 [decreto] art. 9 n.º 1 e n.º 3 (vigor 1900-01-01). The events that call for a substitute. -/
inductive Ocorrencia
  /-- n.º 1: temporary absence or impediment. -/
  | ausenciaTemporaria (prejuizoSerio : Bool)
  /-- n.º 3 a): suspension of notarial activity. -/
  | suspensao
  /-- n.º 3 b): unjustified absence, with its length in consecutive days. -/
  | ausenciaInjustificada (diasSeguidos : Nat) (prejuizoSerio : Bool)
  /-- n.º 3 c): definitive cessation. -/
  | cessacao
  deriving DecidableEq, Repr

inductive Designante | proprioNotario | direcaoOrdem
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 9 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Who designates the substitute, if
anyone: the notary himself (n.º 1, with consent of the substitute), else the direção of the Ordem (n.º 2); the
direção always in the cases of n.º 3. -/
def designante (o : Ocorrencia) (substitutoProprioPossivel : Bool) : Option Designante :=
  let n1 (p : Bool) : Option Designante :=
    if !p then none else if substitutoProprioPossivel then some .proprioNotario else some .direcaoOrdem
  match o with
  | .ausenciaTemporaria p => n1 p
  | .suspensao => some .direcaoOrdem
  | .ausenciaInjustificada d p => if d > 30 then some .direcaoOrdem else n1 p
  | .cessacao => some .direcaoOrdem

/-- Source: DL 26/2004 [decreto] art. 9 n.º 6 (vigor 1900-01-01). The substitution lasts until the impediment,
absence or suspension ends, or a licence for the office is awarded by competition. -/
def substituicaoVigora (motivoCessou licencaAtribuidaPorConcurso : Bool) : Bool :=
  !motivoCessou && !licencaAtribuidaPorConcurso

/-- An unjustified absence that harms no one seriously calls for a substitute only from the 31st day. -/
theorem ausencia_injustificada_cliff (b : Bool) :
    designante (.ausenciaInjustificada 30 false) b = none ∧
    designante (.ausenciaInjustificada 31 false) b = some .direcaoOrdem := by
  cases b <;> decide

/-- In the cases of n.º 3 the notary never picks his own substitute. -/
theorem n3_nunca_proprio (d : Nat) (p b : Bool) (h : d > 30) :
    designante (.ausenciaInjustificada d p) b = some .direcaoOrdem := by
  simp [designante, h]

/-! ## Art. 13 — impediments -/

/-- Source: DL 26/2004 [decreto] art. 13 n.º 2 (vigor 1900-01-01). The person whose interest or intervention is
tested, relative to the notary. -/
inductive Pessoa
  | proprio
  | conjuge
  /-- "pessoa em situação análoga", since the day the situation began. -/
  | uniaoFacto (desde : Date)
  /-- relative or relative by marriage in the direct line (any degree). -/
  | linhaRecta
  /-- relative or relative by marriage in the collateral line, with its degree. -/
  | colateral (grau : Nat)
  | outra
  deriving DecidableEq, Repr

inductive Papel | interessado | procuradorOuRepresentante
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 13 n.º 2 b), c) (vigor 1900-01-01). The circle of close persons. -/
def proximo (dataDoAto : Date) : Pessoa → Bool
  | .conjuge => true
  | .uniaoFacto desde => decide (addMonths desde 24 < dataDoAto)
  | .linhaRecta => true
  | .colateral g => g ≤ 2
  | _ => false

/-- Source: DL 26/2004 [decreto] art. 13 n.º 2 a), b), c) (vigor 1900-01-01). The notary may not perform the act. -/
def impedido (dataDoAto : Date) (p : Pessoa) : Papel → Bool
  | .interessado => p == .proprio || proximo dataDoAto p
  | .procuradorOuRepresentante => proximo dataDoAto p

/-- First cousins (4th collateral degree) and nephews (3rd) do not impede; siblings (2nd) do. -/
theorem colateral_limite (dia : Date) (r : Papel) :
    impedido dia (.colateral 2) r = true ∧ impedido dia (.colateral 3) r = false ∧
    impedido dia (.colateral 4) r = false := by
  cases r <;> exact ⟨rfl, rfl, rfl⟩

/-- A partner of exactly two years does not impede; one day more does. -/
theorem uniao_cliff (r : Papel) :
    impedido ⟨2026, 3, 10⟩ (.uniaoFacto ⟨2024, 3, 10⟩) r = false ∧
    impedido ⟨2026, 3, 11⟩ (.uniaoFacto ⟨2024, 3, 10⟩) r = true := by
  cases r <;> decide +kernel

/-! ## Art. 17 — fees -/

/-- Source: DL 26/2004 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The three kinds of amount the table may fix. -/
inductive Montante
  | fixo (v : Cents)
  | variavel (minimo maximo : Cents)
  | livre

/-- Source: DL 26/2004 [decreto] art. 17 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). A charged fee is lawful when it fits
the table and, for variable or free amounts, the notary acted with moderation (judgment input). -/
def honorarioLicito (m : Montante) (x : Cents) (moderacao : Bool) : Bool :=
  match m with
  | .fixo v => x == v
  | .variavel a b => decide (a ≤ x) && decide (x ≤ b) && moderacao
  | .livre => moderacao

/-- Source: DL 26/2004 [decreto] art. 17 n.º 2 (vigor 1900-01-01). On `hoje` the table is within
the two years of its last revision, the last day included. -/
def revisaoEmDia (ultimaRevisao hoje : Date) : Bool := decide (hoje ≤ addMonths ultimaRevisao 24)

example : [10, 11, 30].map (fun d => revisaoEmDia ⟨2024, 3, 10⟩ ⟨2026, 3, d⟩) =
    [true, false, false] := by
  decide +kernel

/-! ## Art. 27, 28, 28-A — traineeship -/

/-- Source: DL 26/2004 [decreto] art. 27 n.º 3, n.º 4 (vigor 2024-03-01). Backgrounds relevant to the halving. -/
inductive Qualificacao
  | doutorDireito
  | magistrado (classificacaoNaoInferiorBom : Bool)
  | conservador (avaliacaoNaoInferiorAdequado : Bool)
  | advogado (anosInscricao : Nat)
  | colaboradorDelegado (anosCompetenciasDelegadas : Nat)
  | ajudanteEscriturario (avaliacaoNaoInferiorAdequado : Bool)
  | outra

/-- Source: DL 26/2004 [decreto] art. 27 n.º 3 a) a e), n.º 4 (vigor 2024-03-01). Whether one background halves. -/
def reduz : Qualificacao → Bool
  | .doutorDireito => true
  | .magistrado b => b
  | .conservador b => b
  | .advogado a => a ≥ 5
  | .colaboradorDelegado a => a ≥ 1
  | .ajudanteEscriturario b => b
  | .outra => false

/-- Source: DL 26/2004 [decreto] art. 27 n.º 1, n.º 3, n.º 4 (vigor 2024-03-01). Maximum traineeship in months. -/
def duracaoMaxEstagio (qs : List Qualificacao) : Nat := if qs.any reduz then 6 else 12

/-- Source: DL 26/2004 [decreto] art. 27 n.º 3, n.º 4 (vigor 2024-03-01). Length of a phase, halved likewise
(the base length is set by regulation). -/
def duracaoFase (base : Nat) (qs : List Qualificacao) : Nat := if qs.any reduz then base / 2 else base

/-- Source: DL 26/2004 [decreto] art. 27 n.º 1 (vigor 2024-03-01). The patrono needs five years of notarial work. -/
def patronoIdoneo (anosExercicio : Nat) : Bool := anosExercicio ≥ 5

/-- Several grounds never halve twice. -/
theorem reducao_nao_cumula (qs : List Qualificacao) : duracaoMaxEstagio qs ≥ 6 := by
  unfold duracaoMaxEstagio; split <;> omega

/-- A lawyer with four years of enrolment gets no reduction; with five, he does. -/
theorem advogado_cliff :
    duracaoMaxEstagio [.advogado 4] = 12 ∧ duracaoMaxEstagio [.advogado 5] = 6 := by decide

inductive Fase | inicial | complementar
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 28 n.º 1, n.º 2 (vigor 2024-03-01). A trainee may perform a notarial act only
in the complementary phase, if authorised by the patrono and not among the acts barred by art. 8 n.º 2 (input). -/
def estagiarioPodePraticar (f : Fase) (autorizadoPatrono vedadoArt8n2 : Bool) : Bool :=
  match f with
  | .inicial => false
  | .complementar => autorizadoPatrono && !vedadoArt8n2

/-- Source: DL 26/2004 [decreto] art. 28 n.º 4, n.º 5 (vigor 2024-03-01). Pay is sufficient when it is at least the
RMMG plus 25 %; work is presumed unless the presumption is rebutted. -/
def remuneracaoSuficiente (rmmg r : Cents) (presuncaoIlidida : Bool) : Bool :=
  presuncaoIlidida || decide (4 * r ≥ 5 * rmmg)

theorem rmmg_nao_basta (rmmg : Int) (h : 0 < rmmg) : remuneracaoSuficiente rmmg rmmg false = false := by
  simp [remuneracaoSuficiente]; omega

inductive Retoma | mesmaFase | reiniciaFase
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 28-A n.º 2 (vigor 2015-10-15). After a suspension longer
than a year the phase starts again; `inicio` and `fim` are the days it began and ended. -/
def retoma (inicio fim : Date) : Retoma :=
  if addMonths inicio 12 < fim then .reiniciaFase else .mesmaFase

example : [10, 30].map (fun d => retoma ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩) =
    [.mesmaFase, .reiniciaFase] := by
  decide +kernel

/-- Source: DL 26/2004 [decreto] art. 28-A n.º 3, n.º 4 (vigor 2015-10-15). An extension may be granted once, for at
most six months, on a justified request with the patrono's opinion, if the direção grants it. -/
def prorrogacaoAdmissivel (jaProrrogado : Bool) (meses : Nat) (justificada parecerPatrono deferida : Bool) : Bool :=
  !jaProrrogado && decide (meses ≤ 6) && justificada && parecerPatrono && deferida

/-- Source: DL 26/2004 [decreto] art. 27 n.º 1 (vigor 2024-03-01); DL 26/2004 [decreto] art. 28-A n.º 4 (vigor 2015-10-15).
Upper bound on months of traineeship actually run, with the extension. -/
def duracaoComProrrogacao (qs : List Qualificacao) (mesesProrrogacao : Nat) : Nat :=
  duracaoMaxEstagio qs + min mesesProrrogacao 6

theorem estagio_teto (qs : List Qualificacao) (p : Nat) : duracaoComProrrogacao qs p ≤ 18 := by
  unfold duracaoComProrrogacao duracaoMaxEstagio; split <;> omega

theorem reduzido_prorrogado_igual_normal :
    duracaoComProrrogacao [.doutorDireito] 6 = duracaoMaxEstagio [] := by decide

/-! ## Art. 32, 33 — jury, title, graduation -/

/-- Source: DL 26/2004 [decreto] art. 32 n.º 2 (vigor 2024-03-01). Composition of the examination jury. -/
structure Juri where
  designadoConselhoSupervisor : Bool
  anosExercicioPresidenteNotario : Nat
  membroDesignadoGoverno : Bool
  personalidadeMeritoDireito : Bool
  personalidadeMembroOrdem : Bool

/-- Source: DL 26/2004 [decreto] art. 32 n.º 2 a), b), c) (vigor 2024-03-01). The jury is lawfully composed. -/
def juriConforme (j : Juri) : Bool :=
  j.designadoConselhoSupervisor && decide (j.anosExercicioPresidenteNotario ≥ 5) && j.membroDesignadoGoverno &&
    j.personalidadeMeritoDireito && !j.personalidadeMembroOrdem

/-- Source: DL 26/2004 [decreto] art. 33 n.º 1, n.º 3 (vigor 2024-03-01). The title needs a pass
in the final exam; the graduation is valid for two years, to the end of the last day, unless
extended by reasoned decision of the direção. -/
def graduacaoEficaz (aprovadoExame : Bool) (graduacao hoje : Date) (prorrogada : Bool) : Bool :=
  aprovadoExame && (decide (hoje ≤ addMonths graduacao 24) || prorrogada)

example : [10, 11].map (fun d => graduacaoEficaz true ⟨2024, 3, 10⟩ ⟨2026, 3, d⟩ false) =
    [true, false] := by
  decide +kernel

/-! ## Art. 35, 37 — licences -/

/-- Source: DL 26/2004 [decreto] art. 35 n.º 3 (vigor 2015-10-15). A licence holder is barred
from applying for a new one during the first two years of practice under it, the last day
included; `inicioExercicio` is the day that practice began. -/
def podeCandidatar (titularLicenca : Bool) (inicioExercicio hoje : Date) : Bool :=
  !titularLicenca || decide (addMonths inicioExercicio 24 < hoje)

example : [10, 11].map (fun d => podeCandidatar true ⟨2024, 3, 10⟩ ⟨2026, 3, d⟩) =
    [false, true] := by
  decide +kernel

/-- Source: DL 26/2004 [decreto] art. 35 n.º 2 (vigor 2015-10-15). At most one licence per notary. -/
def numeroLicencasValido (n : Nat) : Bool := n ≤ 1

/-- Source: DL 26/2004 [decreto] art. 37 n.º 1, n.º 2 (vigor 2024-03-01). Last day to install the
office: 90 working days from the award; `prorrogacao` is the number of days the Conselho adds,
counted with them. -/
def limiteInstalacao (atribuicao : Date) (prorrogacao : Nat) : Date :=
  fimDiasUteis atribuicao (90 + prorrogacao)

/-- Source: DL 26/2004 [decreto] art. 37 n.º 3 (vigor 2024-03-01). Taking office within 15 working
days of the installation. -/
def posseTempestiva (instalacao posse : Date) : Bool :=
  decide (instalacao ≤ posse) && decide (posse ≤ fimDiasUteis instalacao 15)

/-- An award of 2 March 2026: install by 10 July; installed that day, office by 31 July, which is
the 105th working day after the award. -/
example : limiteInstalacao ⟨2026, 3, 2⟩ 0 = ⟨2026, 7, 10⟩ ∧
    fimDiasUteis ⟨2026, 7, 10⟩ 15 = fimDiasUteis ⟨2026, 3, 2⟩ 105 ∧
    [⟨2026, 7, 31⟩, ⟨2026, 8, 3⟩].map (posseTempestiva ⟨2026, 7, 10⟩) = [true, false] := by
  decide +kernel

/-- Installed on 2 March 2026, office may be taken up to 23 March. -/
example : [23, 24].map (fun d => posseTempestiva ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

/-! ## Art. 40-A, 40-E — EU professionals -/

/-- Source: DL 26/2004 [decreto] art. 40-A n.º 1, n.º 2, n.º 3 (vigor 2024-03-01). Right of establishment: a title
required in another Member State, issued by a competent authority, of at least three years' post-secondary level
(n.ºs 1 and 2); or two years' full-time practice in the last ten in a Member State that does not regulate the
activity, with a title equivalent to art. 25 d) (input) issued by a competent authority (n.º 3). -/
def podeEstabelecer (tituloExigidoNoutroEstado emitidoAutoridadeCompetente : Bool) (anosPosSecundario : Nat)
    (estadoNaoRegulamenta : Bool) (anosTempoInteiroUltimos10 : Nat) (tituloEquivalenteArt25d : Bool) : Bool :=
  (tituloExigidoNoutroEstado && emitidoAutoridadeCompetente && decide (anosPosSecundario ≥ 3)) ||
  (estadoNaoRegulamenta && decide (anosTempoInteiroUltimos10 ≥ 2) && tituloEquivalenteArt25d &&
    emitidoAutoridadeCompetente)

/-- Source: DL 26/2004 [decreto] art. 40-E n.º 1, n.º 2 (vigor 1900-01-01). A permanent representation is treated as a
notaries' company when its manager is a professional and the voting capital (counting qualifying associations) is
mostly held by professionals; without share capital, the majority of voting rights is tested instead.
`capital = some (qualificado, total)`, `votos = (qualificados, total)`. -/
def equiparadaSociedade (gerenteProfissional : Bool) (capital : Option (Nat × Nat)) (votos : Nat × Nat) : Bool :=
  gerenteProfissional &&
    match capital with
    | some (q, t) => decide (2 * q > t)
    | none => decide (2 * votos.1 > votos.2)

theorem metade_nao_basta : equiparadaSociedade true (some (50, 100)) (100, 100) = false := by decide

/-! ## Art. 42, 43 — exoneration and age limit -/

/-- Source: DL 26/2004 [decreto] art. 42 n.º 1, n.º 2 (vigor 2024-03-01). Request to the Conselho and notice to the
Ordem, each at least 90 days before the intended date. -/
def exoneracaoRegular (requerimento avisoOrdem dataPretendida : Nat) : Bool :=
  decide (requerimento + 90 ≤ dataPretendida) && decide (avisoOrdem + 90 ≤ dataPretendida)

/-- Source: DL 26/2004 [decreto] art. 43 n.º 1 (vigor 2015-10-15). The day the notary reaches 70. -/
def dataLimiteIdade (nascimento : Date) : Date := addMonths nascimento (12 * 70)

/-- Source: DL 26/2004 [decreto] art. 43 n.º 1 (vigor 2015-10-15). May still practise on day `hoje`. -/
def podeExercer (nascimento hoje : Date) : Bool := decide (hoje < dataLimiteIdade nascimento)

/-- Source: DL 26/2004 [decreto] art. 43 n.º 2 (vigor 2015-10-15). Notice to the Ordem at least 90 days before. -/
def avisoIdadeTempestivo (nascimento aviso : Date) : Bool :=
  decide (aviso.toDays + 90 ≤ (dataLimiteIdade nascimento).toDays)

example : podeExercer ⟨1956, 5, 10⟩ ⟨2026, 5, 9⟩ = true ∧
    podeExercer ⟨1956, 5, 10⟩ ⟨2026, 5, 10⟩ = false ∧
    dataLimiteIdade ⟨1956, 2, 29⟩ = ⟨2026, 2, 28⟩ := by
  decide +kernel

/-! ## Art. 51 — deposit of books -/

structure NotarioCand where
  id : Nat
  mesmoMunicipio : Bool
  dataLicenca : Nat

/-- Oldest licence in a list (first one on ties). -/
def maisAntiga : List NotarioCand → Option NotarioCand
  | [] => none
  | n :: ns =>
    match maisAntiga ns with
    | none => some n
    | some m => if n.dataLicenca ≤ m.dataLicenca then some n else some m

inductive Destino | notario (id : Nat) | outroDesignadoConselho | ordem
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 51 n.º 1, n.º 2, n.º 6 (vigor 2015-10-15). Depositary of the books of an
extinct office: the other notary of the municipality, or the holder of the oldest licence there; failing one, a
notary the Conselho designates (n.º 1); failing that, the Ordem (n.º 6). -/
def depositario (cands : List NotarioCand) (conselhoDesignaOutro : Bool) : Destino :=
  match maisAntiga (cands.filter (·.mesmoMunicipio)) with
  | some n => .notario n.id
  | none => if conselhoDesignaOutro then .outroDesignadoConselho else .ordem

/-- Source: DL 26/2004 [decreto] art. 51 n.º 3 (vigor 2015-10-15). Transfer within 10 working days
of the notification. -/
def transferenciaTempestiva (notificacao transferencia : Date) : Bool :=
  decide (transferencia ≤ fimDiasUteis notificacao 10)

example : [16, 17].map (fun d => transferenciaTempestiva ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) =
    [true, false] := by
  decide +kernel

theorem maisAntiga_spec : ∀ (l : List NotarioCand) (n : NotarioCand),
    maisAntiga l = some n → n ∈ l ∧ ∀ m ∈ l, n.dataLicenca ≤ m.dataLicenca
  | [], n, h => by simp [maisAntiga] at h
  | x :: xs, n, h => by
    simp only [maisAntiga] at h
    cases hr : maisAntiga xs with
    | none =>
      rw [hr] at h
      cases xs with
      | nil => simp at h; subst h; simp
      | cons y ys =>
        simp only [maisAntiga] at hr
        split at hr
        · simp at hr
        · split at hr <;> simp at hr
    | some m =>
      rw [hr] at h
      have ih := maisAntiga_spec xs m hr
      by_cases hle : x.dataLicenca ≤ m.dataLicenca
      · simp only [hle, if_true, Option.some.injEq] at h; subst h
        refine ⟨by simp, fun k hk => ?_⟩
        simp at hk
        rcases hk with rfl | hk
        · omega
        · have := ih.2 k hk; omega
      · simp only [hle, if_false, Option.some.injEq] at h; subst h
        refine ⟨by simp [ih.1], fun k hk => ?_⟩
        simp at hk
        rcases hk with rfl | hk
        · omega
        · exact ih.2 k hk

/-- The depositary chosen under n.º 2 is in the municipality and holds the oldest licence there. -/
theorem depositario_mais_antigo (cands : List NotarioCand) (b : Bool) (n : NotarioCand)
    (h : maisAntiga (cands.filter (·.mesmoMunicipio)) = some n) :
    depositario cands b = .notario n.id ∧ n.mesmoMunicipio = true ∧
    ∀ m ∈ cands, m.mesmoMunicipio = true → n.dataLicenca ≤ m.dataLicenca := by
  have s := maisAntiga_spec _ _ h
  refine ⟨by simp [depositario, h], ?_, fun m hm hmm => s.2 m (by simp [hm, hmm])⟩
  have := s.1; simp at this; exact this.2

/-! ## Art. 54 — Conselho do Notariado -/

/-- Source: DL 26/2004 [decreto] art. 54 (vigor 2024-03-01). Besides the monthly ordinary meeting, an extraordinary
one is held when the president or a majority of members considers it convenient. -/
def reuniaoExtraordinaria (presidente : Bool) (membrosQuePedem membros : Nat) : Bool :=
  presidente || decide (2 * membrosQuePedem > membros)

/-! ## Art. 64 — limitation of disciplinary proceedings (months) -/

/-- Source: DL 26/2004 [decreto] art. 64 n.º 1, n.º 2 (vigor 2015-10-15). Normal period: three years, or the longer
criminal limitation period when the facts are also a crime. -/
def prazoNormal (prazoCriminal : Option Nat) : Nat :=
  match prazoCriminal with
  | some c => max 36 c
  | none => 36

inductive TipoInfracao | instantanea | continuada | permanente
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 64 n.º 3, n.º 4 (vigor 2015-10-15). When the period starts. -/
def inicioPrazo : TipoInfracao → (pratica ultimoAto cessacaoConsumacao : Nat) → Nat
  | .instantanea, p, _, _ => p
  | .continuada, _, u, _ => u
  | .permanente, _, _, c => c

/-- Source: DL 26/2004 [decreto] art. 64 n.º 10, n.º 11 (vigor 2015-10-15). Suspension counted, capped at 18 months. -/
def suspensaoContada (s : Nat) : Nat := min s 18

/-- Source: DL 26/2004 [decreto] art. 64 n.º 1, n.º 7, n.º 8, n.º 12 (vigor 2015-10-15). Ordinary limitation: the
period, run anew after each interruption (notification of the opening or of the charge), has elapsed net of
suspension. -/
def prescritoOrdinario (prazo desdeUltimoMarco suspensao : Nat) : Bool :=
  decide (desdeUltimoMarco ≥ prazo + suspensaoContada suspensao)

/-- Source: DL 26/2004 [decreto] art. 64 n.º 9 (vigor 2015-10-15). Absolute limit: normal period plus half, from the
start, net of suspension. -/
def prescritoAbsoluto (prazo desdeInicio suspensao : Nat) : Bool :=
  decide (2 * desdeInicio ≥ 3 * prazo + 2 * suspensaoContada suspensao)

/-- Source: DL 26/2004 [decreto] art. 64 n.º 5 (vigor 2015-10-15). One year from knowledge (or participation) without
opening the proceedings. -/
def prescritoInercia (mesesDesdeConhecimento : Nat) (processoInstaurado : Bool) : Bool :=
  !processoInstaurado && decide (mesesDesdeConhecimento ≥ 12)

/-- Source: DL 26/2004 [decreto] art. 64 n.º 1, n.º 5, n.º 9 (vigor 2015-10-15). Any of the three grounds. -/
def prescrito (prazo desdeUltimoMarco desdeInicio suspensao mesesDesdeConhecimento : Nat)
    (processoInstaurado : Bool) : Bool :=
  prescritoOrdinario prazo desdeUltimoMarco suspensao || prescritoAbsoluto prazo desdeInicio suspensao ||
    prescritoInercia mesesDesdeConhecimento processoInstaurado

/-- A purely disciplinary infraction is always time-barred six years after the start, whatever the interruptions
and suspensions. -/
theorem teto_seis_anos (u s k : Nat) (b : Bool) (t : Nat) (ht : t ≥ 72) :
    prescrito (prazoNormal none) u t s k b = true := by
  simp [prescrito, prescritoAbsoluto, prazoNormal, suspensaoContada]; omega

/-- Interruptions can keep the ordinary period from running, but not the absolute one. -/
theorem absoluto_supera_interrupcoes :
    prescritoOrdinario 36 30 0 = false ∧ prescritoAbsoluto 36 54 0 = true := by decide

/-! ## Art. 67 n.º 4 — proceedings against office-holders -/

inductive Instaurador
  | assembleiaGeral (aFavor votantes : Nat)
  | conselhoNotariado
  | outroOrgaoOrdem

/-- Source: DL 26/2004 [decreto] art. 67 n.º 4 (vigor 2024-03-01). Against the bastonário or a sitting member of the
supervisory or disciplinary council, only the general assembly (absolute majority) or the Conselho do Notariado
may open proceedings. -/
def instauracaoContraTitularValida : Instaurador → Bool
  | .assembleiaGeral f v => decide (2 * f > v)
  | .conselhoNotariado => true
  | .outroOrgaoOrdem => false

/-! ## Art. 70 — sanctions -/

/-- Source: DL 26/2004 [decreto] art. 70 n.º 1 (vigor 2024-03-01). The sanctions, a) to e). -/
inductive Sancao
  | advertencia
  | repreensao
  | multa (valor : Cents)
  | suspensao (meses : Nat)
  | interdicao
  deriving DecidableEq, Repr

/-- Order of the alíneas (a) = 0 … e) = 4). -/
def Sancao.grau : Sancao → Nat
  | .advertencia => 0 | .repreensao => 1 | .multa _ => 2 | .suspensao _ => 3 | .interdicao => 4

/-- Source: DL 26/2004 [decreto] art. 70 n.º 1 c), d) (vigor 2024-03-01). Fine up to the alçada of the Relação
(three times for legal persons); suspension up to five years. -/
def sancaoNosLimites (alcadaRelacao : Cents) (pessoaColetiva : Bool) : Sancao → Bool
  | .multa v => decide (0 < v) && decide (v ≤ (if pessoaColetiva then 3 * alcadaRelacao else alcadaRelacao))
  | .suspensao m => decide (0 < m) && decide (m ≤ 60)
  | _ => true

inductive Orgao | conselhoNotariado | ordem
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 70 n.º 2, n.º 3, n.º 4 (vigor 2024-03-01). Competence: a) to c) both bodies,
d) and e) the Conselho only, unless the case is one of art. 83 n.º 10 (duties owed only to the Ordem), where the
Ordem decides alone. -/
def competente (o : Orgao) (s : Sancao) (casoArt83n10 : Bool) : Bool :=
  if casoArt83n10 then o == .ordem else (decide (s.grau ≤ 2) || o == .conselhoNotariado)

/-- Source: DL 26/2004 [decreto] art. 70 n.º 10 (vigor 2024-03-01). A sanction above repreensão removes the notary
from any office in the Ordem. -/
def determinaDestituicao (exerceCargo : Bool) (s : Sancao) : Bool := exerceCargo && decide (s.grau > 1)

/-- Source: DL 26/2004 [decreto] art. 70 n.º 12 (vigor 2024-03-01). Percent of the fine going to the State and to the
compensation fund. -/
def destinoMulta : Orgao → Nat × Nat
  | .conselhoNotariado => (100, 0)
  | .ordem => (80, 20)

inductive EfeitoInscricao | nenhum | suspensa | cancelada
  deriving DecidableEq, Repr

/-- Source: DL 26/2004 [decreto] art. 70 n.º 14, n.º 15 (vigor 2024-03-01). Effect on enrolment in the Ordem. -/
def efeitoInscricao : Sancao → EfeitoInscricao
  | .interdicao => .cancelada
  | .suspensao _ => .suspensa
  | _ => .nenhum

theorem destinoMulta_total (o : Orgao) : (destinoMulta o).1 + (destinoMulta o).2 = 100 := by
  cases o <;> rfl

/-! ## Art. 71 — decidable circumstances -/

/-- Source: DL 26/2004 [decreto] art. 71 n.º 2 a) (vigor 1900-01-01). More than five years of
practice without sanction on `referencia`, from `inicio`, not counting `diasInterrompidos`. -/
def atenuanteAntiguidade (inicio referencia : Date) (diasInterrompidos : Nat) : Bool :=
  decide ((addMonths inicio 60).addDays diasInterrompidos < referencia)

example : [10, 11, 30].map (fun d => atenuanteAntiguidade ⟨2021, 3, 10⟩ ⟨2026, 3, d⟩ 0) =
    [false, true, true] ∧
    atenuanteAntiguidade ⟨2021, 3, 10⟩ ⟨2026, 3, 30⟩ 20 = false := by
  decide +kernel

/-- Source: DL 26/2004 [decreto] art. 71 n.º 3 c) (vigor 1900-01-01). Recidivism: new infraction
before five years have passed since the previous conviction became final, the last day
included. -/
def reincidencia (condenacaoDefinitiva pratica : Date) : Bool :=
  decide (condenacaoDefinitiva ≤ pratica) &&
    decide (pratica ≤ addMonths condenacaoDefinitiva 60)

example : [10, 11].map (fun d => reincidencia ⟨2021, 3, 10⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    reincidencia ⟨2024, 2, 29⟩ ⟨2029, 2, 28⟩ = true ∧
    reincidencia ⟨2024, 2, 29⟩ ⟨2029, 3, 1⟩ = false := by
  decide +kernel

/-- Source: DL 26/2004 [decreto] art. 71 n.º 3 d) (vigor 1900-01-01). Accumulation: the new infraction is committed
before the previous one was punished. -/
def acumulacao (punicaoAnterior pratica : Date) : Bool := decide (pratica < punicaoAnterior)

/-- Source: DL 26/2004 [decreto] art. 71 n.º 3 f) (vigor 1900-01-01). Damage of considerable value: above half the
alçada of the Relação. -/
def prejuizoConsideravel (alcadaRelacao prejuizo : Cents) : Bool := decide (2 * prejuizo > alcadaRelacao)

/-- Taking the final conviction as the moment of punishment, recidivism and accumulation never overlap. -/
theorem reincidencia_acumulacao_disjuntas (d p : Date) :
    ¬ (reincidencia d p = true ∧ acumulacao d p = true) := by
  simp only [reincidencia, acumulacao, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨⟨h1, _⟩, h2⟩
  exact absurd (Nat.lt_of_lt_of_le h2 h1) (Nat.lt_irrefl _)

/-! ## Art. 74, 75 — suspended execution, aggravated procedure -/

/-- Source: DL 26/2004 [decreto] art. 74 n.º 1, n.º 2 (vigor 1900-01-01). Execution may be suspended for 1 to 5 years
for any sanction below interdição; the suspension ends on a final conviction in new proceedings. -/
def suspensaoExecucaoValida (s : Sancao) (mesesPeriodo : Nat) : Bool :=
  decide (s.grau < 4) && decide (12 ≤ mesesPeriodo) && decide (mesesPeriodo ≤ 60)

/-- Source: DL 26/2004 [decreto] art. 74 n.º 1, n.º 2 (vigor 1900-01-01). On `hoje` the suspended
execution that began on `inicio` is still running, the last day of the period included. -/
def execucaoSuspensaVigente (inicio hoje : Date) (mesesPeriodo : Nat)
    (novaCondenacaoFinal : Bool) : Bool :=
  decide (hoje ≤ addMonths inicio mesesPeriodo) && !novaCondenacaoFinal

example : [10, 11].map (fun d => execucaoSuspensaVigente ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ 12 false) =
    [true, false] := by
  decide +kernel

/-- Source: DL 26/2004 [decreto] art. 75 n.º 1, n.º 2 (vigor 2024-03-01). Sanctions needing a public hearing and,
when the Ordem decides, two-thirds of the members of the body. -/
def sancaoAgravada : Sancao → Bool
  | .suspensao m => m > 24
  | .interdicao => true
  | _ => false

/-- Source: DL 26/2004 [decreto] art. 75 n.º 1, n.º 2, n.º 3 (vigor 2024-03-01); DL 26/2004 [decreto] art. 70 n.º 3,
n.º 4 (vigor 2024-03-01). Whether a decision imposing `s` is procedurally valid. -/
def decisaoValida (o : Orgao) (s : Sancao) (casoArt83n10 audienciaPublica muitoGrave origemQuotas : Bool)
    (aFavor membros : Nat) : Bool :=
  competente o s casoArt83n10 &&
  (!sancaoAgravada s || audienciaPublica) &&
  (!(sancaoAgravada s && o == .ordem) || decide (3 * aFavor ≥ 2 * membros)) &&
  (s != .interdicao || (muitoGrave && !origemQuotas))

/-- Source: DL 26/2004 [decreto] art. 75 n.º 4 (vigor 2024-03-01). Dues unpaid since
`inicioIncumprimento` may lead to suspension on `hoje` when culpable and lasting more than 12
months; `pagou` is voluntary payment made by `hoje`, which ends the sanction. -/
def suspensaoPorQuotas (culposo : Bool) (inicioIncumprimento hoje : Date) (pagou : Bool) : Bool :=
  culposo && decide (addMonths inicioIncumprimento 12 < hoje) && !pagou

example : [10, 30].map (fun d => suspensaoPorQuotas true ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ false) =
    [false, true] := by
  decide +kernel

theorem agravada_cliff : sancaoAgravada (.suspensao 24) = false ∧ sancaoAgravada (.suspensao 25) = true := by
  decide

/-- Unpaid dues can never ground an interdição. -/
theorem quotas_sem_interdicao (o : Orgao) (c a m : Bool) (f n : Nat) :
    decisaoValida o .interdicao c a m true f n = false := by
  cases o <;> cases c <;> cases a <;> cases m <;> simp [decisaoValida, competente, sancaoAgravada]

/-! ## Art. 78 — payment of fines -/

/-- Source: DL 26/2004 [decreto] art. 78 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Enrolment is
suspended on `hoje`, by decision of the competent body, when the fine is unpaid 30 working days
after the sanction takes effect, until payment is proven (`pagamentoComprovado`: by `hoje`). -/
def inscricaoSuspensaPorMulta (inicioEfeitos hoje : Date)
    (pagamentoComprovado decisaoOrgao : Bool) : Bool :=
  !pagamentoComprovado && decide (fimDiasUteis inicioEfeitos 30 < hoje) && decisaoOrgao

example : [14, 15].map (fun d =>
    inscricaoSuspensaPorMulta ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩ false true) = [false, true] := by
  decide +kernel

/-! ## Art. 79 — communication and publicity -/

/-- Source: DL 26/2004 [decreto] art. 79 n.º 1 (vigor 1900-01-01). Sanctions b) to e) are communicated to the
professional company. -/
def comunicadaSociedade (s : Sancao) : Bool := s.grau ≥ 1

/-- Source: DL 26/2004 [decreto] art. 79 n.º 2, n.º 5 (vigor 1900-01-01). Publicity: mandatory edital for effective
suspension and interdição; for a) to c), only when the decision orders it. -/
def publicitada (s : Sancao) (execucaoSuspensa decisaoDetermina : Bool) : Bool :=
  match s with
  | .suspensao _ => !execucaoSuspensa
  | .interdicao => true
  | _ => decisaoDetermina

/-- Source: DL 26/2004 [decreto] art. 79 n.º 4 (vigor 1900-01-01). Annotation in the permanent lists. -/
def anotadaListas (s : Sancao) (suspensaoPreventiva : Bool) : Bool :=
  suspensaoPreventiva || decide (s.grau ≥ 3)

/-- A suspension whose execution is suspended is annotated but never published. -/
theorem suspensao_suspensa_sem_publicidade (m : Nat) (d p : Bool) :
    publicitada (.suspensao m) true d = false ∧ anotadaListas (.suspensao m) p = true := by
  simp [publicitada, anotadaListas, Sancao.grau]

end Law.Acts.DL_26_2004.P013
