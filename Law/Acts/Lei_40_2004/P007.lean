import Law.Common
import Law.Prazos.Counting

/-!
# Estatuto do Bolseiro de Investigação (Lei 40/2004): scope, duration, exclusivity, approval, rights, social
# security, consultative panel, sanctions

## Articles formalized
Lei 40/2004 [decreto] art. 2 (transitional: 60-day adaptation of regulations, renewal equated to a new award);
[anexo] art. 2 (grants covered; conditions for a post-doctoral grant contract), 3 (maximum durations, renewals,
no second post-doctoral contract with the same host), 5 (exclusive dedication and compatible income, teaching-hour
caps, index-167 pay), 7 (FCT approval of grant regulations, 20 working days, tacit approval), 9 (rights: 22 working
days of rest, suspensions and their cap, prior public employment), 10 (voluntary social insurance: six-month
threshold, retroactivity, split of contributions), 16 (consultative panel: three members, representative
organisations of at least 200 fellows), 18 (sanctions: one-to-two-year ban, restitution).

## Triaged
[anexo] art. 16-A (provedor do bolseiro: designation, functions, no decision power): organisational.

## Modelling choices and readings
* Durations are in months; dates use `Law.Date` and `Law.Prazos.addMonths` (CC 279 c)).
* Art. 2 n.º 1 b) "obtido há menos de três anos": the contract date is strictly before the degree date + 36 months.
* Art. 3 n.º 2: the cap applies to the total duration including renewals (n.º 3 "sem prejuízo dos limites
  máximos"). Grant types outside master's, doctorate and post-doc fall in "demais situações" (12 months).
* Art. 3 n.º 4 is read as barring any later post-doctoral (art. 2 n.º 1 b)) contract between the same host and
  fellow; a renewal of the running contract is not a new contract.
* Art. 5 n.º 3 h): weekly hours of each week ≤ 4 and the semester total ≤ 3 × weeks (average); i): the year total
  ≤ 6 × weeks (average) and ≤ 150. Consent, prior authorisation and "sem prejuízo da exequibilidade" are `Bool`
  inputs. n.º 5: pay = index-167 salary × assigned hours / full-time hours (the salary and the full-time schedule are
  parameters; the statute does not say how to round, we truncate).
* Art. 7 n.º 2: 20 working days counted under the CPA (`cpaEnd`, procedure before FCT, an administrative body).
  n.º 4 "depende sempre" makes the budget declaration a condition of tacit approval too.
* Art. 9 n.º 7: the cap "totalidade dos períodos de suspensão ≤ duração do contrato, salvo nos casos da alínea g)".
  Reading A (main): illness periods are left out of the sum; reading B: any suspension that includes illness is
  uncapped. `suspensao_leituras` gives the cases where they differ. Note, not a finding.
* Art. 10 n.º 6 "desde que o requerimento seja efectuado no período mínimo de duração da mesma": read as a request
  made within the first six months of the grant. The base of the first escalão (CRC art. 180) and the contribution
  rate are parameters.
* Art. 18 n.º 4/5: thesis restitution applies to degree grants (a post-doctoral grant leads to no thesis); n.º 4 is
  read as the contract ending at its term and n.º 5 as the case of withdrawal (reading B). `desistencia_cedo_sem_restituicao`
  shows that, on this reading, a fellow who withdraws before half of the term without a thesis owes nothing under n.º 4/5,
  while one who completes the grant without a thesis does. Under reading A (n.º 4 covers every cessation) the
  half-term condition of n.º 5 has no effect. This looks like a policy choice, so it is a note, not a finding.

## Notes (not findings)
* Art. 2 n.º 2 c) (project ≤ 3 years) follows from d) (accumulated ≤ 3 years including this contract) whenever the
  project runs for the whole contract; and d) implies the post-doc cap of art. 3 n.º 2 (`posdoc_d_implica_cap`).
* Art. 5 n.º 3 i): the 150-hour yearly ceiling is stricter than the 6-hour average for every school year longer than
  25 weeks (`docencia_basica_teto150_vincula`); h): a constant 4 hours a week is never allowed (`docencia_superior_4h_constante`).
* Art. 5 n.º 7 (no change to duration or value of the grant) needs no encoding: the grant value is not a function of
  the activities here.
* Art. 7 n.º 6 begins "entidade de acolhimento" without article (DB text); harmless.
* Decreto art. 2: the 60-day adaptation period ran from the entry into force of the 2004 law (a parameter here) and
  is long spent; n.º 2 (renewal = new award) still decides which regime applies to old grants.

## Findings
None.

## Left out
Art. 7 n.ºs 1, 3, 5–9 (competence, criteria, documents, evaluation, appeal) beyond the revocation flag; art. 9 n.º 1
a)–e), i), l), n.º 8 (rights with nothing to compute); art. 10 n.ºs 2–3, 7 (eventualities covered, FCT certificate);
art. 16 n.ºs 1–4, 6–7 (functions of the panel); art. 18 n.º 6 (competence).
-/

namespace Law.Acts.Lei_40_2004.P007

open Law Law.Prazos

/-! ## Decreto art. 2 — transitional regime -/

/-- Source: Lei 40/2004 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Last day (day number) for existing grant
regulations to adapt to the Estatuto: 60 days from `start` (entry into force, a parameter). -/
def adaptacaoFim (start : Nat) : Nat := start + 60

/-- Phase of a grant when the Estatuto enters into force. -/
inductive Fase | nova | emAtribuicao | emCurso | renovacao
  deriving DecidableEq, Repr

/-- Source: Lei 40/2004 [decreto] art. 2 n.ºs 1–2 (vigor 1900-01-01). The Estatuto applies in full to a grant
unless it was already being awarded or running (rights and expectations safeguarded); a renewal is equated to a
new award (n.º 2), without prejudice to acquired rights. -/
def aplicaEstatutoPleno : Fase → Bool
  | .nova => true
  | .renovacao => true
  | .emAtribuicao => false
  | .emCurso => false

/-! ## Anexo art. 2 — scope and post-doctoral contracts -/

/-- Source: Lei 40/2004 [anexo] art. 2 n.º 1 b) (vigor 2019-08-29). Doctorate obtained less than three years
before the contract. -/
def doutoramentoRecente (grau contrato : Date) : Bool := decide (contrato < addMonths grau 36)

/-- Facts of a proposed post-doctoral grant contract. -/
structure PosDoc where
  grau : Date                     -- date of the doctorate
  contrato : Date                 -- date of the contract
  acolhimentoDistinto : Bool      -- n.º 2 a): host ≠ entity where the PhD research was done
  exigeExperienciaPosDoc : Bool   -- n.º 2 b)
  prazoProjeto : Nat              -- n.º 2 c): months of the research activities
  acumuladoAnterior : Nat         -- n.º 2 d): months already spent as post-doc fellow
  duracao : Nat                   -- months of this contract
  contratoAnteriorMesmoAcolhimento : Bool  -- art. 3 n.º 4: an earlier art. 2 n.º 1 b) contract with this host ended

/-- Source: Lei 40/2004 [anexo] art. 2 n.º 1 b), n.º 2 a)–d) (vigor 2019-08-29). A post-doctoral grant contract
may be concluded only when all conditions hold (also checks art. 3 n.º 4, see `posDocPermitido`). -/
def posDocCondicoesArt2 (p : PosDoc) : Bool :=
  doutoramentoRecente p.grau p.contrato && p.acolhimentoDistinto && !p.exigeExperienciaPosDoc &&
  decide (p.prazoProjeto ≤ 36) && decide (p.acumuladoAnterior + p.duracao ≤ 36)

/-! ## Anexo art. 3 — duration -/

inductive Tipo | mestrado | doutoramento | posDoutoramento | outra
  deriving DecidableEq, Repr

/-- Source: Lei 40/2004 [anexo] art. 3 n.º 2 (vigor 2019-08-29). Maximum duration in months: 2 years master's,
4 years doctorate, 3 years post-doc, 1 year otherwise. -/
def duracaoMax : Tipo → Nat
  | .mestrado => 24
  | .doutoramento => 48
  | .posDoutoramento => 36
  | .outra => 12

/-- Source: Lei 40/2004 [anexo] art. 3 n.ºs 2–3 (vigor 2019-08-29). A renewal is lawful only if the regulation
allows it and the total (initial + renewals) stays within the cap. -/
def renovacaoPermitida (t : Tipo) (regPermite : Bool) (inicial renovacoes : Nat) : Bool :=
  regPermite && decide (inicial + renovacoes ≤ duracaoMax t)

/-- Source: Lei 40/2004 [anexo] art. 3 n.º 4 (vigor 2019-08-29), with art. 2 n.º 2 and art. 3 n.º 2. Full test
for a new post-doctoral contract: art. 2 conditions, art. 3 cap, and no earlier such contract with the same host. -/
def posDocPermitido (p : PosDoc) : Bool :=
  posDocCondicoesArt2 p && decide (p.duracao ≤ duracaoMax .posDoutoramento) && !p.contratoAnteriorMesmoAcolhimento

/-- Art. 2 n.º 2 d) already implies the post-doc cap of art. 3 n.º 2. -/
theorem posdoc_d_implica_cap (p : PosDoc) (h : posDocCondicoesArt2 p = true) :
    p.duracao ≤ duracaoMax .posDoutoramento := by
  simp [posDocCondicoesArt2] at h
  simp [duracaoMax]; omega

/-- A fellow who has already accumulated 36 months as post-doc can never get another post-doc contract. -/
theorem posdoc_esgotado (p : PosDoc) (h : 36 ≤ p.acumuladoAnterior) (hd : 0 < p.duracao) :
    posDocPermitido p = false := by
  simp [posDocPermitido, posDocCondicoesArt2]
  intros; omega

/-! ## Anexo art. 5 — exclusive dedication -/

/-- Income sources considered by art. 5. -/
inductive Rendimento
  | direitosAutor | conferencias | ajudasCusto | orgaosInstituicao
  | orgaoConsultivoExterno (anuenciaPrevia : Bool)
  | juriExterno | juriComissaoAvaliacao
  | docenciaSuperior (ok : Bool)      -- result of `docenciaSuperiorOk`
  | docenciaBasica (ok : Bool)        -- result of `docenciaBasicaOk`
  | atividadeExterna (relacionadaOuNaoPermanente semPrejuizo : Bool)  -- n.º 6
  | outraProfissao
  deriving Repr

/-- Source: Lei 40/2004 [anexo] art. 5 n.ºs 2, 3 a)–i), 6 (vigor 2024-10-02). Whether receiving the income is
compatible with exclusive dedication. -/
def compativel : Rendimento → Bool
  | .direitosAutor | .conferencias | .ajudasCusto | .orgaosInstituicao => true
  | .orgaoConsultivoExterno a => a
  | .juriExterno | .juriComissaoAvaliacao => true
  | .docenciaSuperior ok => ok
  | .docenciaBasica ok => ok
  | .atividadeExterna r s => r && s
  | .outraProfissao => false

/-- Source: Lei 40/2004 [anexo] art. 5 n.º 3 h) (vigor 2024-10-02). Teaching in higher education: consent,
prior authorisation by the host, feasibility of the work plan, at most 4 hours each week, average at most 3 hours
a week over the semester, no exclusive responsibility for a course. `horas` lists the hours of each week. -/
def docenciaSuperiorOk (consente autorizado exequivel responsavelExclusivo : Bool) (horas : List Nat) : Bool :=
  consente && autorizado && exequivel && !responsavelExclusivo &&
  horas.all (· ≤ 4) && decide (horas.sum ≤ 3 * horas.length)

/-- Source: Lei 40/2004 [anexo] art. 5 n.º 3 i) (vigor 2024-10-02). Teaching in basic/secondary schools: consent,
prior authorisation, feasibility, average at most 6 hours a week and at most 150 hours in the school year
(`total` hours over `semanas` weeks). -/
def docenciaBasicaOk (consente autorizado exequivel : Bool) (total semanas : Nat) : Bool :=
  consente && autorizado && exequivel && decide (total ≤ 6 * semanas) && decide (total ≤ 150)

/-- Source: Lei 40/2004 [anexo] art. 5 n.º 5 (vigor 2024-10-02). Pay for school teaching: index-167 salary
(parameter) in proportion to the assigned schedule (truncated). -/
def remuneracaoDocenciaBasica (salario167 : Cents) (horasAtribuidas horarioCompleto : Nat) : Cents :=
  salario167 * horasAtribuidas / horarioCompleto

/-- For a school year longer than 25 weeks, the 150-hour ceiling is stricter than the 6-hour average:
teaching exactly 6 hours a week is refused. -/
theorem docencia_basica_teto150_vincula (s : Nat) (h : 25 < s) :
    docenciaBasicaOk true true true (6 * s) s = false := by
  simp [docenciaBasicaOk]; omega

/-- A constant 4 hours a week in a semester (≥ 1 week) breaks the 3-hour average of h). -/
theorem docencia_superior_4h_constante (n : Nat) (h : 0 < n) :
    docenciaSuperiorOk true true true false (List.replicate n 4) = false := by
  have hs : ∀ m : Nat, (List.replicate m 4).sum = 4 * m := by
    intro m; induction m with
    | zero => simp
    | succ k ih => simp [List.replicate_succ, ih]; omega
  simp [docenciaSuperiorOk, hs]; omega

/-! ## Anexo art. 7 — approval of grant regulations -/

/-- Source: Lei 40/2004 [anexo] art. 7 n.º 2 (vigor 2012-08-28). Last day for FCT to decide: 20 working days
after submission `s`, counted under the CPA. -/
def prazoFCT (s : Nat) : Nat := cpaEnd pt false s 20

inductive Decisao | aprova | recusa
  deriving DecidableEq, Repr

/-- Source: Lei 40/2004 [anexo] art. 7 n.ºs 2, 4, 8 (vigor 2012-08-28). The regulation stands approved if the
funder declared budget cover (n.º 4) and FCT approved within the period or kept silent until it ended (tacit
approval, n.º 2), and the approval was not revoked for manifest discrepancy (n.º 8). `decisao` is FCT's decision
with its day. -/
def regulamentoAprovado (s : Nat) (cabimento revogada : Bool) (decisao : Option (Decisao × Nat)) : Bool :=
  cabimento && !revogada &&
  match decisao with
  | none => true
  | some (d, dia) => if dia ≤ prazoFCT s then d == .aprova else true

/-- Without the budget declaration there is no approval, express or tacit. -/
theorem sem_cabimento_sem_aprovacao (s : Nat) (r : Bool) (d : Option (Decisao × Nat)) :
    regulamentoAprovado s false r d = false := by simp [regulamentoAprovado]

/-! ## Anexo art. 9 — rights -/

/-- Source: Lei 40/2004 [anexo] art. 9 n.º 1 h) (vigor 2024-10-02). Rest period: at most 22 working days per
calendar year. -/
def descansoOk (diasUteis : Nat) : Bool := decide (diasUteis ≤ 22)

/-- Source: Lei 40/2004 [anexo] art. 9 n.º 7 (vigor 2024-10-02), reading A. Total suspension (parenthood f) and
illness g)) may not exceed the contract duration; illness periods are left out of the sum. Months. -/
def suspensaoOkA (parentalidade doenca duracao : Nat) : Bool :=
  let _ := doenca
  decide (parentalidade ≤ duracao)

/-- Source: Lei 40/2004 [anexo] art. 9 n.º 7 (vigor 2024-10-02), reading B: once the suspensions include an
illness period, the cap does not apply at all. -/
def suspensaoOkB (parentalidade doenca duracao : Nat) : Bool :=
  decide (0 < doenca) || decide (parentalidade + doenca ≤ duracao)

/-- The readings differ exactly when there is illness and parenthood alone exceeds the duration. -/
theorem suspensao_leituras (p d n : Nat) :
    suspensaoOkA p d n ≠ suspensaoOkB p d n ↔ (0 < d ∧ n < p) := by
  simp [suspensaoOkA, suspensaoOkB]
  constructor
  · intro h; by_cases hp : p ≤ n <;> simp_all <;> omega
  · rintro ⟨h1, h2⟩; simp [h1]; omega

/-- Prior public employment of the fellow. -/
inductive VinculoPublico | ctfpIndeterminado | ctfpTermo | nomeacao | nenhum
  deriving DecidableEq, Repr

inductive Efeito | suspensaoContrato | licencaSemVencimento | nada
  deriving DecidableEq, Repr

/-- Source: Lei 40/2004 [anexo] art. 9 n.ºs 3–5 (vigor 2024-10-02). Mandatory effect of the grant on a prior
public-employment relationship: suspension of the CTFP (indefinite or fixed-term) or unpaid leave (nomeação). -/
def efeitoVinculo : VinculoPublico → Efeito
  | .ctfpIndeterminado | .ctfpTermo => .suspensaoContrato
  | .nomeacao => .licencaSemVencimento
  | .nenhum => .nada

/-- Source: Lei 40/2004 [anexo] art. 9 n.º 2 (vigor 2024-10-02). Time as fellow counts as effective service
for those holding a labour bond. -/
def contaTempoServico (temVinculoLaboral : Bool) (mesesBolsa : Nat) : Nat :=
  if temVinculoLaboral then mesesBolsa else 0

/-! ## Anexo art. 10 — voluntary social insurance -/

/-- Source: Lei 40/2004 [anexo] art. 10 n.ºs 1, 6, 8 (vigor 2024-10-02). The special SSV regime is open to a
fellow not covered by another regime, for grants of six months or more, regardless of nationality or residence
(n.º 8, so nationality is not an input). -/
def ssvElegivel (outroRegime : Bool) (duracaoMeses : Nat) : Bool :=
  !outroRegime && decide (6 ≤ duracaoMeses)

/-- Source: Lei 40/2004 [anexo] art. 10 n.º 6 (vigor 2024-10-02). Coverage goes back to the start of the grant
when the request is made within the first six months (`mesRequerimento` counted from the start). -/
def ssvRetroativo (duracaoMeses mesRequerimento : Nat) : Bool :=
  decide (6 ≤ duracaoMeses) && decide (mesRequerimento < 6)

/-- Source: Lei 40/2004 [anexo] art. 10 n.º 4 (vigor 2024-10-02). Funder's share: contributions on the first
escalão (CRC art. 180, base a parameter); rate in milli-percent. -/
def encargoFinanciador (base1 : Cents) (taxa : Rate) : Int := scaled base1 taxa

/-- Source: Lei 40/2004 [anexo] art. 10 n.º 4 (vigor 2024-10-02). Fellow's share: the extra contributions from
opting for a base above the first escalão. -/
def encargoBolseiro (base1 baseEscolhida : Cents) (taxa : Rate) : Int :=
  scaled (max baseEscolhida base1 - base1) taxa

/-- The two shares make up the contribution on the chosen base (when it is at least the first escalão), and the
funder's share does not depend on the fellow's choice. -/
theorem ssv_partilha (b1 b t : Int) (h : b1 ≤ b) :
    encargoFinanciador b1 t + encargoBolseiro b1 b t = scaled b t := by
  unfold encargoFinanciador encargoBolseiro scaled
  rw [Int.max_eq_left h, ← Int.add_mul]; congr 1; omega

/-! ## Anexo art. 16 — consultative panel -/

/-- Source: Lei 40/2004 [anexo] art. 16 n.º 5 (vigor 2012-08-28). An organisation is representative of fellows
when it represents at least 200 of them. -/
def organizacaoRepresentativa (bolseiros : Nat) : Bool := decide (200 ≤ bolseiros)

/-- Source: Lei 40/2004 [anexo] art. 16 n.º 5 (vigor 2012-08-28). Valid composition: three members of recognised
merit, one of them coming from a representative organisation (list: members' merit flag and the size of the
organisation they come from, 0 if none). -/
def painelValido (membros : List (Bool × Nat)) : Bool :=
  membros.length == 3 && membros.all (·.1) && membros.any (fun m => organizacaoRepresentativa m.2)

/-! ## Anexo art. 18 — sanctions -/

/-- Source: Lei 40/2004 [anexo] art. 18 n.º 1 (vigor 2019-08-29). Repeated and serious breach by the host: ban
on receiving new fellows for one to two years (months, the length within the frame is a judgment). -/
def proibicaoValida (incumprimentoReiteradoGrave : Bool) (meses : Nat) : Bool :=
  incumprimentoReiteradoGrave && decide (12 ≤ meses) && decide (meses ≤ 24)

/-- How the grant contract ended. -/
inductive Cessacao | termo | desistencia
  deriving DecidableEq, Repr

/-- Facts for restitution. -/
structure CasoRestituicao where
  incumprimentoReiteradoGrave : Bool   -- n.º 2 (by the fellow)
  bolsaGrau : Bool                     -- grant aimed at a degree (thesis)
  cessacao : Cessacao
  decorridoMeses : Nat                 -- time elapsed when the contract ended
  duracaoMeses : Nat                   -- planned duration
  teseEntregueMeses : Option Nat       -- months after cessation when the thesis was delivered
  motivoPonderoso : Bool               -- n.º 4 "motivos ponderosos devidamente justificados"

/-- Thesis not delivered within three years (36 months) after cessation. -/
def semTese (c : CasoRestituicao) : Bool :=
  match c.teseEntregueMeses with
  | none => true
  | some m => decide (36 < m)

/-- Source: Lei 40/2004 [anexo] art. 18 n.ºs 2, 4, 5 (vigor 2019-08-29), reading B. The funder may demand
restitution for repeated and serious breach (n.º 2); or, in a degree grant, absent weighty reasons, if no thesis
is delivered within three years after the contract ends at its term (n.º 4) or after withdrawal once half of the
duration has elapsed (n.º 5). -/
def restituicaoB (c : CasoRestituicao) : Bool :=
  c.incumprimentoReiteradoGrave ||
  (c.bolsaGrau && !c.motivoPonderoso && semTese c &&
    match c.cessacao with
    | .termo => true
    | .desistencia => decide (c.duracaoMeses ≤ 2 * c.decorridoMeses))

/-- Source: Lei 40/2004 [anexo] art. 18 n.ºs 2, 4 (vigor 2019-08-29), reading A: n.º 4 covers every cessation,
withdrawal included, so n.º 5 adds nothing. -/
def restituicaoA (c : CasoRestituicao) : Bool :=
  c.incumprimentoReiteradoGrave || (c.bolsaGrau && !c.motivoPonderoso && semTese c)

/-- Reading B: withdrawing before half of the duration, without any thesis, escapes restitution under n.ºs 4–5,
while completing the same grant without a thesis does not. -/
theorem desistencia_cedo_sem_restituicao (c : CasoRestituicao) (hg : c.incumprimentoReiteradoGrave = false)
    (hd : c.cessacao = .desistencia) (hm : 2 * c.decorridoMeses < c.duracaoMeses) :
    restituicaoB c = false ∧ restituicaoB { c with cessacao := .termo } = (c.bolsaGrau && !c.motivoPonderoso && semTese c) := by
  constructor
  · simp [restituicaoB, hg, hd]; intros; omega
  · simp [restituicaoB, hg, semTese]

/-- The two readings differ only for early withdrawal. -/
theorem restituicao_leituras (c : CasoRestituicao) (h : restituicaoA c ≠ restituicaoB c) :
    c.cessacao = .desistencia ∧ 2 * c.decorridoMeses < c.duracaoMeses := by
  unfold restituicaoA restituicaoB at h
  cases hc : c.cessacao <;> rw [hc] at h
  · simp at h
  · refine ⟨rfl, ?_⟩
    apply Classical.byContradiction; intro hn
    have : c.duracaoMeses ≤ 2 * c.decorridoMeses := by omega
    simp [this] at h

end Law.Acts.Lei_40_2004.P007
