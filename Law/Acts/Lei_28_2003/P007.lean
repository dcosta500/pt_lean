import Law.Common

/-!
# Lei de Organização e Funcionamento dos Serviços da Assembleia da República (Lei 28/2003)

## Articles formalized
Decree art. 3 (180-day deadline and interim regime); annex arts. 15 (Conselho de Administração: the EUR 12 500
threshold for its opinion, its raising and its automatic update), 16 (meetings, extraordinary convocation, executive
committee), 17 (weighted voting, casting vote, quorum, second meeting), 25 (adjuntos and secretariat of the
Secretário-Geral, pay of the adjuntos), 40 (traineeship contracts), 41 (appointment of directors and heads of division,
three-year commission, quota), 43-A (coordinators: appointment, pay, terms, 10 % ceiling), 46 (staff of the
parliamentary groups: minimum staff, annual budget ceiling, change of the staff map, transitional supplement),
49 (budget calendar), 54 (authority to authorise expenditure), 59 (management account deadline and approval order),
64 (integration of group staff as supranumerários), 65 (pension review window and retroactivity).

## Modelling choices and readings
* Money is `Cents`; the SMN (art. 46), the remuneration of the Secretário-Geral and the representation expenses of a
  subdirector-geral (art. 25), and the spending limits "fixados na lei" (art. 54) are parameters.
* Days are day numbers (`Date.toDays`) or `Date`s. The start of the 180 days of decree art. 3 n.º 1 is not stated:
  it is a parameter.
* Art. 46 n.º 4: the ceiling is computed in hundredths of "14 SMN" (`tetoUnidades`) so that 2,25 and 1,8 stay exact;
  the euro value is `tetoUnidades n * 14 * smn / 100` (rounded down to the cent).
* Art. 46 n.º 1 a) "Com dois Deputados, inclusive" is read as exactly two (a group needs at least two members; one
  deputy is n.º 9). The ceiling of n.º 4 is likewise undefined below two deputies (returns 0).
* Art. 46 n.º 1 e) "por cada conjunto de 25 Deputados ou resto superior a 10": the text does not say whether the 25s
  are counted on all the group's deputies or on those above 30. Both readings are encoded; `staffE_leituras_divergem`
  gives a case where they differ (31 deputies). Not a finding: the text only sets minima ("pelo menos").
* Art. 46 n.º 4: the ceiling rises at every deputy (`teto_estritamente_crescente`) but jumps at the 15/16 boundary by
  18 units of 14 SMN against 6 for an ordinary step (`salto_15_16`) and at 2/3 by 27 (`salto_2_3`); these are steps of
  the scale, not inconsistencies.
* Art. 17: "por maioria" is read as more weighted votes for than against among the deputies present; on a tie the
  president's vote decides. The quorum of n.º 2 counts deputies present; the second meeting of n.º 3 needs urgency and
  that the deputies present represent (by group weight) more than half of the deputies in office. Shown:
  `segunda_reuniao_um_membro` — at the second meeting one deputy of a group with an absolute majority suffices.
* Art. 16 n.º 4: the "quatro maiores grupos parlamentares" are given as a ranked list (ties are not resolved by the
  text).
* Art. 54: the article gives no competent body above the limit of the Conselho de Ministros (`acima_limite_cm_sem_orgao`);
  this is a note, the matter may be governed elsewhere (not read). Every amount up to it has one
  (`ate_limite_cm_ha_orgao`).
* Art. 64: n.º 1 c) lists the qualifications as a requirement, while n.º 5 lets integration proceed in the entry
  category for which the person is qualified. Read together: c) decides the category, not the right.
* Art. 65 n.º 1 (art. 37 n.º 3 applies to the supplementary remuneration of Lei 32/77) is not encoded: it only
  extends another provision, not read here.
* Art. 65 n.º 2: "90 dias após a publicação" counted in calendar days from the DR of 2003-07-30 (date shown in the DB
  heading of the act), excluding the day of publication.
* Art. 41 n.º 3 / 43-A n.º 4: three-year commissions end on the same day three years later (a 29 February start is not
  adjusted).

## Findings
None.

## Left out
The lists of competences with no condition (15 n.º 1 a)–i), l), m)), the cross-references to arts. 23, 27, 31, 37, 10
and 19 (not read), the contents of the traineeship regulation (40 n.º 2), the general law on ending or renewing
commissions (41 n.º 4), and 59 n.º 3 (split accounts on a change of legislature, which turns on art. 19 n.º 2).
-/

namespace Law.Acts.Lei_28_2003.P007

open Law

/-! ## Decree art. 3 — deadline and interim regime -/

/-- Which rules on organic units and the staff establishment apply. -/
inductive Regime | anterior | novo
  deriving DecidableEq, Repr

/-- Source: Lei 28/2003 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Last day (day number) to approve the resolution of
art. 27 n.º 2 and the new staff establishment: 180 days after the (unstated) start day `inicio`. -/
def prazoResolucoes (inicio : Nat) : Nat := inicio + 180

/-- Source: Lei 28/2003 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Until both resolutions are in force the previous
rules on organic units and the current staff establishment stay in force; missing the 180 days changes nothing. -/
def regimeAplicavel (resolucaoOrganicaEmVigor resolucaoQuadroEmVigor : Bool) : Regime :=
  if resolucaoOrganicaEmVigor && resolucaoQuadroEmVigor then .novo else .anterior

/-! ## Art. 15 — opinion threshold of the Conselho de Administração -/

/-- Source: Lei 28/2003 [anexo] art. 15 n.º 1 j) (vigor 1900-01-01). Original threshold: EUR 12 500. -/
def limiarBase : Cents := 1250000

/-- Source: Lei 28/2003 [anexo] art. 15 n.º 3 (vigor 1900-01-01). The threshold in force: the value of j) or of n.º 2,
automatically altered "quando e na medida" the public-procurement values are; `fatorAtualizacao` is that change in
milli-percent of the original (100000 = unchanged), a parameter. -/
def limiarAtualizado (valor : Cents) (fatorAtualizacao : Rate) : Cents := valor * fatorAtualizacao / 100000

/-- Source: Lei 28/2003 [anexo] art. 15 n.º 2 (vigor 1900-01-01). At the start of a legislative session the Conselho may
fix, in specific cases, a value higher than that of j); a value not higher is not a valid fixing. -/
def fixacaoValida (inicioSessao : Bool) (valorFixado base : Cents) : Bool :=
  inicioSessao && decide (valorFixado > base)

/-- Source: Lei 28/2003 [anexo] art. 15 n.º 1 j) (vigor 1900-01-01). The Conselho must give an opinion on works, studies
and leasing or acquisition of goods and services whose charges are "superiores a" the threshold. -/
def exigeParecer (encargo limiar : Cents) : Bool := decide (encargo > limiar)

/-- How an act of urgent management may proceed under 15 n.º 2. -/
inductive ViaUrgente | parecerPrevio | anuenciaComRatificacao
  deriving DecidableEq, Repr

/-- Source: Lei 28/2003 [anexo] art. 15 n.º 2 (vigor 1900-01-01). When necessary (e.g. during recesses) the Conselho
may consent to urgent management acts and authorise the expenditure before examining them, subject to later
ratification. -/
def viaUrgente (necessario anuencia : Bool) : ViaUrgente :=
  if necessario && anuencia then .anuenciaComRatificacao else .parecerPrevio

theorem limiar_exato_sem_parecer : exigeParecer limiarBase limiarBase = false := by decide

/-! ## Art. 16 — meetings and executive committee -/

/-- Source: Lei 28/2003 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Ordinary meetings: at least one per month. -/
def reunioesOrdinariasSuficientes (reunioesNoMes : Nat) : Bool := decide (1 ≤ reunioesNoMes)

/-- Source: Lei 28/2003 [anexo] art. 16 n.º 2 (vigor 1900-01-01). A valid extraordinary convocation: by the president,
on his initiative or at the request of one third of the members, with at least 24 hours' notice and the agenda. -/
def convocacaoExtraordinariaValida (iniciativaPresidente : Bool) (requerentes membros : Nat)
    (antecedenciaHoras : Nat) (ordemDoDia : Bool) : Bool :=
  (iniciativaPresidente || decide (3 * requerentes ≥ membros)) && decide (24 ≤ antecedenciaHoras) && ordemDoDia

/-- Source: Lei 28/2003 [anexo] art. 16 n.º 1 (vigor 1900-01-01). The president is the deputy representing the largest
group (or his substitute). -/
def presidenteValido (grupoDoPresidente maiorGrupo : Nat) : Bool := grupoDoPresidente == maiorGrupo

/-- Source: Lei 28/2003 [anexo] art. 16 n.ºs 3 e 4 (vigor 1900-01-01). An executive committee (drawn from the members)
must include the representatives of the four largest groups (`ranking`: groups by decreasing size) and the
Secretário-Geral. -/
def comissaoExecutivaValida (ranking gruposNaComissao : List Nat) (incluiSG todosMembros : Bool) : Bool :=
  todosMembros && incluiSG && (ranking.take 4).all (gruposNaComissao.contains ·)

/-! ## Art. 17 — voting -/

/-- A deputy member present at a meeting: the size of his group and his vote (`none` = abstention). -/
structure Presente where
  pesoGrupo : Nat
  voto : Option Bool
  deriving Repr

def pesoA (ps : List Presente) (v : Bool) : Nat :=
  (ps.filter (fun p => p.voto == some v)).foldl (fun s p => s + p.pesoGrupo) 0

def pesoTotal (ps : List Presente) : Nat := ps.foldl (fun s p => s + p.pesoGrupo) 0

/-- Source: Lei 28/2003 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Each deputy has as many votes as his group; majority
of weighted votes; on a tie the president's vote decides. -/
def aprovada (ps : List Presente) (votoPresidente : Bool) : Bool :=
  let a := pesoA ps true
  let c := pesoA ps false
  decide (a > c) || (a == c && votoPresidente)

/-- Source: Lei 28/2003 [anexo] art. 17 n.ºs 2 e 3 (vigor 1900-01-01). Quorum: three deputies present; failing that, at
a new meeting called for the purpose and with urgency, the deputies present must represent the absolute majority of
deputies in office. -/
def quorum (ps : List Presente) (segundaReuniao urgencia : Bool) (deputadosEmFuncoes : Nat) : Bool :=
  decide (3 ≤ ps.length) || (segundaReuniao && urgencia && decide (2 * pesoTotal ps > deputadosEmFuncoes))

theorem segunda_reuniao_um_membro (g total : Nat) (h : 2 * g > total) :
    quorum [⟨g, some true⟩] true true total = true := by
  simp [quorum, pesoTotal, List.foldl]; omega

/-- A deputy whose group alone has more weight than all the others present carries any vote. -/
theorem peso_dominante_decide (g : Nat) (outros : List Presente) (hO : ∀ p ∈ outros, p.voto = some false)
    (h : g > pesoTotal outros) (vp : Bool) : aprovada (⟨g, some true⟩ :: outros) vp = true := by
  have hf : outros.filter (fun p => p.voto == some true) = [] := by
    rw [List.filter_eq_nil_iff]; intro p hp; simp [hO p hp]
  have hc : outros.filter (fun p => p.voto == some false) = outros := by
    rw [List.filter_eq_self]; intro p hp; simp [hO p hp]
  simp [aprovada, pesoA, List.filter, hf, hc]
  simp [pesoTotal] at h
  omega

/-! ## Art. 25 — adjuntos of the Secretário-Geral -/

/-- Source: Lei 28/2003 [anexo] art. 25 n.º 1 (vigor 2025-04-08). Up to three adjuntos and a secretariat of up to three
secretaries. -/
def apoioSGValido (adjuntos secretarios : Nat) : Bool := decide (adjuntos ≤ 3) && decide (secretarios ≤ 3)

/-- Source: Lei 28/2003 [anexo] art. 25 n.º 3 (vigor 2025-04-08). Pay of an adjunto: 85 % of the Secretário-Geral's
remuneration plus the representation expenses of a subdirector-geral. -/
def retribuicaoAdjunto (remuneracaoSG despesasRepSubdirector : Cents) : Cents :=
  remuneracaoSG * 85000 / 100000 + despesasRepSubdirector

/-! ## Art. 40 — traineeships -/

/-- Source: Lei 28/2003 [anexo] art. 40 n.ºs 1 e 3 (vigor 2025-04-08). A traineeship contract authorised by the
Secretário-Geral: recent graduate, at most six months, not renewable (and creating no legal bond). -/
def contratoEstagioValido (recemLicenciado autorizadoSG : Bool) (meses : Nat) (renovacao : Bool) : Bool :=
  recemLicenciado && autorizadoSG && decide (meses ≤ 6) && !renovacao

/-! ## Art. 41 — directors and heads of division -/

/-- Source: Lei 28/2003 [anexo] art. 41 n.ºs 1 e 2 (vigor 1900-01-01). Appointment by the President after a favourable
opinion of the Conselho: a graduate meeting the legal requirements, or exceptionally a non-graduate official of the AR
staff of recognised professional competence. -/
def nomeacaoDirigenteValida (parecerFavoravelCA requisitosLegais licenciado excecional quadroAR competencia : Bool) :
    Bool :=
  parecerFavoravelCA && requisitosLegais && (licenciado || (excecional && quadroAR && competencia))

/-- Source: Lei 28/2003 [anexo] art. 41 n.º 3 (vigor 1900-01-01). Commission of service of three years. -/
def fimComissaoDirigente (inicio : Date) : Date := { inicio with y := inicio.y + 3 }

/-- Source: Lei 28/2003 [anexo] art. 41 n.º 5 (vigor 1900-01-01). The preference for AR officials is met when the
posts held by them reach the minimum quota fixed by the Conselho. -/
def quotaCumprida (lugaresFuncionariosAR quotaMinima : Nat) : Bool := decide (quotaMinima ≤ lugaresFuncionariosAR)

/-! ## Art. 43-A — coordinators -/

inductive TipoCoordenacao | equipaPermanente | projeto (anos : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 28/2003 [anexo] art. 43-A n.ºs 1 e 2 (vigor 2025-04-08). Appointment on a justified proposal of a
director to the Secretário-Geral, after a favourable opinion of the Conselho, and within the 10 % ceiling of n.º 7
(`coordenadoresAposNomeacao` counts the new one). -/
def nomeacaoCoordenadorValida (propostaJustificada parecerFavoravelCA : Bool)
    (coordenadoresAposNomeacao postosTrabalho : Nat) : Bool :=
  propostaJustificada && parecerFavoravelCA && decide (10 * coordenadoresAposNomeacao ≤ postosTrabalho)

/-- Source: Lei 28/2003 [anexo] art. 43-A n.º 3 (vigor 2025-04-08). Pay at the remuneration position immediately above
the one held in the category. -/
def posicaoCoordenador (posicaoAtual : Nat) : Nat := posicaoAtual + 1

/-- Source: Lei 28/2003 [anexo] art. 43-A n.ºs 4 e 5 (vigor 2025-04-08). End of the commission: three years for a
permanent team; the project's period (set in the appointment order) for a project. -/
def fimCoordenacao (inicio : Date) : TipoCoordenacao → Date
  | .equipaPermanente => { inicio with y := inicio.y + 3 }
  | .projeto anos => { inicio with y := inicio.y + anos }

/-! ## Art. 46 — staff of the parliamentary groups -/

structure Pessoal where
  chefe : Nat
  adjuntos : Nat
  secretarios : Nat
  auxiliares : Nat
  deriving DecidableEq, Repr

/-- Extra sets of (adjunto, secretário, auxiliar) for `m` deputies: one per 25, plus one for a remainder above 10. -/
def conjuntos (m : Nat) : Nat := m / 25 + (if m % 25 > 10 then 1 else 0)

/-- How the 25s of n.º 1 e) are counted. -/
inductive LeituraE | totalDeputados | acimaDe30
  deriving DecidableEq, Repr

/-- Source: Lei 28/2003 [anexo] art. 46 n.º 1 (vigor 2021-05-11). Minimum staff of a group's office by number of
deputies (`none` below two: not a group). -/
def pessoalMinimo (l : LeituraE) (n : Nat) : Option Pessoal :=
  if n < 2 then none
  else if n = 2 then some ⟨0, 1, 1, 1⟩
  else if n ≤ 8 then some ⟨1, 1, 1, 2⟩
  else if n ≤ 20 then some ⟨1, 2, 2, 3⟩
  else if n ≤ 30 then some ⟨1, 3, 3, 3⟩
  else
    let k := match l with | .totalDeputados => conjuntos n | .acimaDe30 => conjuntos (n - 30)
    some ⟨1, 3 + k, 3 + k, 3 + k⟩

theorem staffE_leituras_divergem :
    pessoalMinimo .totalDeputados 31 = some ⟨1, 4, 4, 4⟩ ∧ pessoalMinimo .acimaDe30 31 = some ⟨1, 3, 3, 3⟩ := by
  decide

/-- Source: Lei 28/2003 [anexo] art. 46 n.º 4 (vigor 2021-05-11). Annual ceiling of a group's staff expenditure, in
hundredths of "14 SMN". -/
def tetoUnidades (n : Nat) : Nat :=
  if n < 2 then 0
  else if n = 2 then 2400 + 600 * 2
  else if n ≤ 15 then 4500 + 600 * n
  else 6000 + 600 * 15 + 300 * (min n 40 - 15) + 225 * (min n 80 - min n 40) + 180 * (n - min n 80)

/-- Source: Lei 28/2003 [anexo] art. 46 n.º 9 (vigor 2021-05-11). Ceilings for a single representative of a party
(14 x 14 SMN) and an independent deputy (5 x 14 SMN), in hundredths of "14 SMN". -/
def tetoUnidadesIsolado (representanteUnico : Bool) : Nat := if representanteUnico then 1400 else 500

/-- Source: Lei 28/2003 [anexo] art. 46 n.º 4 (vigor 2021-05-11). The ceiling in cents for a monthly SMN `smn`. -/
def tetoAnual (smn : Cents) (unidades : Nat) : Cents := (unidades : Int) * 14 * smn / 100

theorem teto_estritamente_crescente (n : Nat) (h : 2 ≤ n) : tetoUnidades n < tetoUnidades (n + 1) := by
  unfold tetoUnidades
  repeat' split
  all_goals omega

theorem salto_2_3 : tetoUnidades 3 - tetoUnidades 2 = 2700 := by decide
theorem salto_15_16 : tetoUnidades 16 - tetoUnidades 15 = 1800 ∧ tetoUnidades 15 - tetoUnidades 14 = 600 := by decide

/-- A group of two always has a higher ceiling than a single representative of a party. -/
theorem grupo_dois_acima_unico : tetoUnidadesIsolado true < tetoUnidades 2 := by decide

/-- Source: Lei 28/2003 [anexo] art. 46 n.º 5 (vigor 2021-05-11). The staff map may be changed if the overall
expenditure does not increase. -/
def alteracaoMapaValida (despesaAtual despesaNova : Cents) : Bool := decide (despesaNova ≤ despesaAtual)

/-- Source: Lei 28/2003 [anexo] art. 46 n.º 10 (vigor 2021-05-11). Supplement for staff serving when the law entered into
force: the difference between the overall pay then received and the pay fixed under n.º 2, if this is lower. -/
def suplementoTransitorio (remuneracaoAnterior remuneracaoFixada : Cents) : Cents :=
  if remuneracaoFixada < remuneracaoAnterior then remuneracaoAnterior - remuneracaoFixada else 0

/-! ## Art. 49 — budget calendar -/

/-- Source: Lei 28/2003 [anexo] art. 49 n.º 1 (vigor 1900-01-01). The Conselho fixes the guidelines up to 15 days before
the State Budget bill is presented to the Assembleia (day numbers). -/
def orientacoesTempestivas (diaOrientacoes diaApresentacaoOE : Nat) : Bool :=
  decide (diaOrientacoes + 15 ≤ diaApresentacaoOE)

/-- Source: Lei 28/2003 [anexo] art. 49 n.º 2 (vigor 1900-01-01). The AR budget is approved by the Plenário before the
State Budget. -/
def aprovacaoOrcamentoAROrdenada (diaAprovacaoAR diaAprovacaoOE : Nat) : Bool := decide (diaAprovacaoAR < diaAprovacaoOE)

/-! ## Art. 54 — authorising expenditure -/

inductive Orgao
  | secretarioGeral
  | presidenteOuvidoCA
  | presidenteParecerFavoravelCA
  deriving DecidableEq, Repr

/-- Limits "fixados na lei": for the top organs of bodies with administrative and financial autonomy, for the Prime
Minister and for the Council of Ministers. -/
structure Limites where
  aaf : Cents
  pm : Cents
  cm : Cents

/-- Source: Lei 28/2003 [anexo] art. 54 n.ºs 1 a 3 (vigor 1900-01-01). The organs competent to authorise an expense. -/
def competentes (l : Limites) (v : Cents) : List Orgao :=
  (if v ≤ l.aaf then [.secretarioGeral] else []) ++
  (if v ≤ l.pm then [.presidenteOuvidoCA] else []) ++
  (if l.pm < v ∧ v ≤ l.cm then [.presidenteParecerFavoravelCA] else [])

/-- Source: Lei 28/2003 [anexo] art. 54 n.º 4 (vigor 1900-01-01). Multi-year (or other-year) charges additionally require
the favourable opinion of the Conselho; authorisation still follows n.ºs 1 to 3. -/
def autorizacaoValida (l : Limites) (v : Cents) (orgao : Orgao) (plurianual parecerFavoravelCA : Bool) : Bool :=
  (competentes l v).contains orgao && (!plurianual || parecerFavoravelCA)

theorem acima_limite_cm_sem_orgao (l : Limites) (v : Cents) (h1 : l.aaf ≤ l.cm) (h2 : l.pm ≤ l.cm) (hv : v > l.cm) :
    competentes l v = [] := by
  unfold competentes
  unfold Cents at *
  rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]; rfl

theorem ate_limite_cm_ha_orgao (l : Limites) (v : Cents) (hv : v ≤ l.cm) :
    competentes l v ≠ [] := by
  unfold competentes
  unfold Cents at *
  by_cases a : v ≤ l.pm
  · simp [a]
  · have a' : ¬ ((v : Int) ≤ (l.pm : Int)) := a
    have : l.pm < v ∧ v ≤ l.cm := ⟨Int.not_le.mp a', hv⟩
    simp [this]

/-! ## Art. 59 — management account -/

/-- Source: Lei 28/2003 [anexo] art. 59 n.º 1 (vigor 1900-01-01). Report and management account due by 31 March of the
year following the one they concern. -/
def prazoContaGerencia (ano : Nat) : Date := ⟨ano + 1, 3, 31⟩

/-- Source: Lei 28/2003 [anexo] art. 59 n.ºs 1 e 2 (vigor 1900-01-01). Valid course: drawn up on time; approved by the
Plenário after the Tribunal de Contas' opinion has been presented (day numbers). -/
def contaGerenciaRegular (ano : Nat) (elaboracao : Date) (diaParecerTC diaAprovacao : Nat) : Bool :=
  decide (elaboracao ≤ prazoContaGerencia ano) && decide (diaParecerTC < diaAprovacao)

/-! ## Art. 64 — integration of group staff -/

inductive Integracao
  | semDireito
  | inicioCarreiraFuncoes
  | entradaCarreiraHabilitacoes
  deriving DecidableEq, Repr

/-- Source: Lei 28/2003 [anexo] art. 64 (vigor 1900-01-01). Staff dispensed because the group lost deputies, serving
continuously since the 1st session of the VI legislature, with no permanent public or private post, who apply to the
President within 30 days of the conditions being met, with the group's (or party's) consent: integrated at the start of
the career matching their functions if qualified (n.ºs 1 c) and 4), otherwise in the entry category of a career for
which they are qualified (n.º 5). -/
def integracao (dispensadoPorReducao continuoDesdeVI semEmpregoPermanente habilitado aquiescencia : Bool)
    (diaPressupostos diaRequerimento : Nat) : Integracao :=
  if dispensadoPorReducao && continuoDesdeVI && semEmpregoPermanente && aquiescencia &&
      decide (diaPressupostos ≤ diaRequerimento) && decide (diaRequerimento ≤ diaPressupostos + 30) then
    if habilitado then .inicioCarreiraFuncoes else .entradaCarreiraHabilitacoes
  else .semDireito

/-! ## Art. 65 — interpretative rule -/

/-- Publication of Lei 28/2003 (DR n.º 174/2003, 2003-07-30). -/
def publicacao : Date := ⟨2003, 7, 30⟩

/-- Source: Lei 28/2003 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Last day to ask the CGA for the pension review:
90 days after publication. -/
def prazoRevisaoPensao : Date := publicacao.addDays 90

/-- Source: Lei 28/2003 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Retired AR officials who paid contributions on the
supplementary remuneration and apply in time have the pension revised with effect from 1986-12-31. -/
def efeitoRevisao (descontou : Bool) (pedido : Date) : Option Date :=
  if descontou && decide (publicacao < pedido) && decide (pedido ≤ prazoRevisaoPensao) then some ⟨1986, 12, 31⟩
  else none

theorem prazoRevisaoPensao_valor : prazoRevisaoPensao = ⟨2003, 10, 28⟩ := by decide +kernel

end Law.Acts.Lei_28_2003.P007
