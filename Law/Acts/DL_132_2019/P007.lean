import Law.Common

/-!
# DL 132/2019 (special careers of the Tax and Customs Authority, AT), batch 007

## Articles formalized
art. 6 (specific training course: attendance + approval, minimum 12 months, held during the probation period,
two components, final grade = weighted average), 7 (probation = course duration; exclusion below 9,5 in the test
mean or in the final grade; integration within the number of posts and profile adequacy), 8 (five-year stay duty
after probation, indemnity, also for unjustified abandonment during probation), 14 (right to hold and carry
class B, B1, E weapons: conditions, declaration, training, licence B for retirees after four years, automatic
suspension), 16 (placement in a vacant post of another staff map: request or service convenience, consent outside
the municipality; temporary placement with a one-year cap and allowances when by convenience), 27 (recruitment of
tax/customs heads: careers, 6 / 4 years, head course, three years of previous head functions for level I, the
three-year AT-functions and five-year disciplinary bars, the n.º 8 bridge through level II), 28 (selection
formula AC/EP with caps, AvPerm 1 or 5 points, tie-breakers, directors' unfavourable opinion), 29 (three-year
commission, automatic renewal unless cessation is communicated 30 working days before, mandatory competition at
six years), 30 (suspension of the commission, four-year cap), 31 (cessation grounds, 60 working days notice, dismissal
grounds and prior hearing, five-year bar, pay on change of service level), 33 (substitution: absence over 60 days
or vacancy, six-year limit, full pay), 38 (subsisting careers: 90-day competition, pay positioning of n.º 4,
n.º 7 option, no knowledge test), 48 (regulations within 240 days of publication; old regulations meanwhile).

Triaged: none.

## Modelling choices and readings
* Grades are in tenths of a valor (9,5 valores = `95`). Periods are in completed months, years or (working) days
  as the article states them; "dias úteis" are taken as an input count, the calendar of working days is not modelled.
* Art. 6 n.º 4 gives no weights (left to the portaria of n.º 5): the weights `wT`, `wP` are parameters and the
  weighted average is compared exactly (`95 * (wT + wP) ≤ wT * nT + wP * nP`), without rounding.
* Art. 7 n.º 3: an empty list of tests is not excluded by the test-mean bar (the statute presupposes tests).
* Art. 8: "nos termos do artigo 78.º da LTFP" — the indemnity amount is outside this batch and not modelled; only
  when the duty arises is encoded.
* Art. 16 n.º 3: the worker's consent required by n.º 1 for placements outside the municipality is not repeated in
  n.º 3; we read n.º 3 literally (temporary placement by convenience: reasoned, at most one year, with allowances,
  no consent). `temporaria_sem_anuencia` shows the contrast. Not a finding: a temporary, compensated move.
* Art. 27 n.º 6 "não tenham desempenhado efetivamente funções na AT" in the previous three years is a Boolean input
  (whether "not at all" or "not throughout" is left to the reader).
* Art. 28 n.º 4 formula "(AC*55 %)+(EP*45 %) /100" with "AC = ((Ant*25 %)+...)/100" mixes "%" and "/100".
  Three readings: (N) "%" is notation and /100 normalises: score = 0,55·W + 0,45·EP with W = Σ weight·factor;
  (L) literal operator precedence with "%" = 1/100: (0,55·W + 0,45·EP)/100, a positive multiple of N, hence the
  same ranking; (B) /100 applied to the whole sum on top of "%": (0,55·W/100 + 0,45·EP)/100, where AC weighs a
  hundred times less. We adopt N (= L); `leituras_N_B_ordenam_diferente` shows B would rank differently.
  Note only: the literal reading coincides with the natural one. Factor scales (Ad, EP) are not fixed by the text;
  they are taken as given numbers.
* Art. 28 n.º 6 a) (tie-break by holding the head course) can never decide between candidates admissible under
  art. 27, which all hold that course (`desempate_a_inerte`). Dead but harmless clause (a "situação equiparada"
  could matter only outside art. 27): note.
* Art. 28 n.º 5 c) "nos últimos 10 anos ... relevando apenas o período máximo de 10 anos": the cap is redundant.
* Art. 27 n.º 4 "chefe de delegação de delegação aduaneira" is a drafting slip (read: chefe de delegação aduaneira).
* Art. 27 n.º 1/3 vs n.º 5: a candidate admissible to a level-I head post may lack the three years of previous head
  functions needed to exercise it (`n1_admite_sem_exercicio`); n.º 8 supplies the route (level II commission ending at
  three years, `n8_supre_n5`). Not a finding.
* Art. 31 n.º 5: assuming the higher level pays at least as much, the pay rule equals the maximum of old and new
  pay (`remuneracao_mudanca_nivel_max`).
* Art. 38 n.º 4 a) and b) overlap for a graduate whose current pay is below the first position; b) (third position)
  is read as the special rule (`n4_leituras_diferem` shows the cost of the other reading). "inferior" is read as
  "inferior to the pay of that position". The entry-into-force date (start of the 90-day period of n.º 3) is a
  parameter. Art. 38 n.º 8 cites "alínea a) do artigo 36.º da LTFP" while n.º 3 cites "alínea a) do n.º 2"
  (text difference only, noted).
* Art. 48: publication date 2019-08-30 (DB header); 240 days counted with `Date.addDays` gives 2020-04-26.

## Findings
None.

## Left out
Art. 6 n.º 5 and art. 16 n.º 2 (regulation by portaria / despacho), art. 28 n.º 1–2 (jury composition), art. 14
n.º 1 references to Lei 5/2006 (not read), the indemnity amount of LTFP art. 78.º, the pay tables of annexes V–VI.
-/

namespace Law.Acts.DL_132_2019.P007
open Law

/-! ## Art. 6 and 7: training course and probation -/

/-- Source: DL 132/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Minimum duration of the specific course, in months. -/
def cursoDuracaoMinimaMeses : Nat := 12

/-- A trainee in the specific training course (art. 6). Grades in tenths of a valor. -/
structure Formando where
  mesesCurso : Nat
  frequentou : Bool
  /-- test results of the theoretical / simulated-practice component (art. 6 n.º 4 a)) -/
  testes : List Nat
  /-- grade of the theoretical / simulated component -/
  notaTeorica : Nat
  /-- grade of the on-the-job practical component (art. 6 n.º 4 b)) -/
  notaPratica : Nat
  deriving Repr

/-- Source: DL 132/2019 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Final grade ≥ `limiar` (tenths), weighted average
of the two components with portaria weights `wT`, `wP`, compared exactly. -/
def finalAtinge (wT wP limiar : Nat) (f : Formando) : Bool :=
  decide (limiar * (wT + wP) ≤ wT * f.notaTeorica + wP * f.notaPratica)

/-- Source: DL 132/2019 [decreto] art. 7 n.º 3 (vigor 1900-01-01). Excluded from probation: arithmetic mean of the
tests below 9,5 or final grade below 9,5. -/
def excluido (wT wP : Nat) (f : Formando) : Bool :=
  decide (f.testes.sum < 95 * f.testes.length) || !finalAtinge wT wP 95 f

/-- Source: DL 132/2019 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Entry into the two special careers requires
attending and passing the common specific course of at least 12 months.
Source: DL 132/2019 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Passing the course means probation concluded with
success. -/
def aprovadoCurso (wT wP : Nat) (f : Formando) : Bool :=
  f.frequentou && decide (cursoDuracaoMinimaMeses ≤ f.mesesCurso) && !excluido wT wP f

/-- Source: DL 132/2019 [decreto] art. 7 n.º 1 (vigor 1900-01-01). The probation period lasts as long as the course.
Source: DL 132/2019 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The course is attended during the probation period. -/
def periodoExperimentalMeses (f : Formando) : Nat := f.mesesCurso

/-- Source: DL 132/2019 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Integration by AT: passed, profile adequate to the
published selection criteria, and within the number of posts (`ordem` is the 1-based rank among such trainees). -/
def integrado (wT wP : Nat) (f : Formando) (perfilAdequado : Bool) (ordem postos : Nat) : Bool :=
  aprovadoCurso wT wP f && perfilAdequado && decide (1 ≤ ordem ∧ ordem ≤ postos)

/-- Any approved trainee served a probation of at least 12 months. -/
theorem periodo_experimental_minimo (wT wP : Nat) (f : Formando) (h : aprovadoCurso wT wP f = true) :
    12 ≤ periodoExperimentalMeses f := by
  simp [aprovadoCurso, cursoDuracaoMinimaMeses] at h
  exact h.1.2

/-- The test-mean bar of art. 7 n.º 3 is not implied by the final-grade bar: with equal weights a trainee with a
test mean of 9,0 and a final grade of 10,0 is excluded only by the test bar. -/
theorem barra_testes_autonoma :
    let f : Formando := ⟨12, true, [90], 90, 110⟩
    finalAtinge 1 1 95 f = true ∧ excluido 1 1 f = true := by decide

/-! ## Art. 8: duty to stay -/

/-- How a worker leaves AT (art. 8). -/
inductive Saida where
  /-- abandonment or withdrawal during probation; `justificada` = with justification -/
  | duranteExperimental (justificada : Bool)
  /-- departure after probation, `meses` completed months after its conclusion -/
  | aposExperimental (meses : Nat)
  deriving Repr

/-- Source: DL 132/2019 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Five years (60 months) of stay after probation,
on pain of indemnifying AT.
Source: DL 132/2019 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Same for unjustified abandonment during probation. -/
def deveIndemnizar : Saida → Bool
  | .duranteExperimental j => !j
  | .aposExperimental m => decide (m < 5 * 12)

/-! ## Art. 14: weapons -/

inductive ClasseArma where
  | B | B1 | E | outra
  deriving DecidableEq, Repr

/-- Situation of a worker regarding art. 14. -/
structure SituacaoArma where
  carreiraEspecial : Bool          -- one of the two special careers
  ativoEfetividade : Bool          -- active and in effective functions at AT
  funcoesQualificadas : Bool       -- surveillance, criminal investigation, inspection, or other duly justified
  declaracaoDirigente : Bool       -- n.º 2 declaration on the immediate superior's confirmation
  formacaoCertificada : Bool       -- n.º 3 training and certification
  suspensaoServico : Bool          -- n.º 5
  medidaDesarmamento : Bool        -- n.º 5 judicial disarmament / interdiction
  motivoSaude : Bool               -- n.º 5 health grounds
  deriving Repr

/-- Source: DL 132/2019 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Classes covered: B, B1 and E. -/
def classeAbrangida : ClasseArma → Bool
  | .outra => false
  | _ => true

/-- Source: DL 132/2019 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Right to hold, use and carry, licence-free.
Source: DL 132/2019 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Need attested by the head of AT's declaration.
Source: DL 132/2019 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Subject to training and certification.
Source: DL 132/2019 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Automatically suspended on service suspension,
disarmament measure or health grounds. -/
def direitoArma (s : SituacaoArma) (c : ClasseArma) : Bool :=
  classeAbrangida c && s.carreiraEspecial && s.ativoEfetividade && s.funcoesQualificadas &&
    s.declaracaoDirigente && s.formacaoCertificada &&
    !(s.suspensaoServico || s.medidaDesarmamento || s.motivoSaude)

/-- Source: DL 132/2019 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Retired workers of the two careers who enjoyed the
right for at least four years fall under the licence-B rules. -/
def regrasLicencaBAposentado (carreiraEspecial aposentado : Bool) (anosComDireito : Nat) : Bool :=
  carreiraEspecial && aposentado && decide (4 ≤ anosComDireito)

/-! ## Art. 16: placement in another unit -/

inductive Iniciativa where
  | requerimento | conveniencia
  deriving DecidableEq, Repr

/-- Source: DL 132/2019 [decreto] art. 16 n.º 1 (vigor 1900-01-01). Placement on request, or by service convenience
with the worker's consent when outside the municipality of the professional domicile.
Source: DL 132/2019 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Requires a vacant post of the career / office at
the destination unit. -/
def colocacaoPermitida (i : Iniciativa) (postoVago foraConcelho anuencia : Bool) : Bool :=
  postoVago && match i with
    | .requerimento => true
    | .conveniencia => !foraConcelho || anuencia

/-- Source: DL 132/2019 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Temporary placement in vacant posts: at the
worker's request, or by duly reasoned service convenience for at most one year (12 months). -/
def temporariaPermitida (i : Iniciativa) (postoVago fundamentada : Bool) (meses : Nat) : Bool :=
  postoVago && match i with
    | .requerimento => true
    | .conveniencia => fundamentada && decide (meses ≤ 12)

/-- Source: DL 132/2019 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Allowances (ajudas de custo) are due when the
temporary placement is by service convenience. -/
def ajudasCusto (i : Iniciativa) : Bool := i == .conveniencia

/-- Contrast n.º 1 / n.º 3: outside the municipality and without consent, a permanent placement by convenience is
barred, a temporary one (≤ 1 year, reasoned) is not. -/
theorem temporaria_sem_anuencia :
    colocacaoPermitida .conveniencia true true false = false ∧
    temporariaPermitida .conveniencia true true 12 = true := by decide

/-! ## Art. 27 and 28: recruitment and selection of tax and customs heads -/

inductive Carreira where
  | gestaoInspecao      -- gestão e inspeção tributária e aduaneira
  | inspecaoAuditoria   -- inspeção e auditoria tributária e aduaneira
  | outra
  deriving DecidableEq, Repr

inductive Cargo where
  | chefeFinancasI | chefeFinancasII | adjuntoFinancasI | adjuntoFinancasII
  | chefeDelegacaoI | chefeDelegacaoII
  deriving DecidableEq, Repr

/-- Source: DL 132/2019 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Chefe de finanças level I: either special career.
Source: DL 132/2019 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Level II and deputies: either special career.
Source: DL 132/2019 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Customs delegation level I: inspection-audit only.
Source: DL 132/2019 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Customs delegation level II: inspection-audit only. -/
def carreiraAdmitida : Cargo → Carreira → Bool
  | .chefeDelegacaoI, .inspecaoAuditoria | .chefeDelegacaoII, .inspecaoAuditoria => true
  | .chefeDelegacaoI, _ | .chefeDelegacaoII, _ => false
  | _, .outra => false
  | _, _ => true

/-- Source: DL 132/2019 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Six years for chefe de finanças level I.
Source: DL 132/2019 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Four years for level II and the deputies.
Source: DL 132/2019 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Six years for customs delegation level I.
Source: DL 132/2019 [decreto] art. 27 n.º 4 (vigor 1900-01-01). Four years for customs delegation level II. -/
def anosMinimosCarreira : Cargo → Nat
  | .chefeFinancasI => 6
  | .chefeDelegacaoI => 6
  | _ => 4

/-- Source: DL 132/2019 [decreto] art. 27 n.º 5 (vigor 1900-01-01). The level-I posts subject to previous head
experience (chefe de finanças, chefe de delegação aduaneira). -/
def exigeExperienciaPrevia : Cargo → Bool
  | .chefeFinancasI | .chefeDelegacaoI => true
  | _ => false

structure Candidato where
  carreira : Carreira
  anosCarreira : Nat
  cursoChefia : Bool
  /-- years of previous tax (resp. customs) head functions (art. 27 n.º 5) -/
  anosChefiaPrevia : Nat
  /-- effectively performed functions at AT in the three years before the application deadline (n.º 6) -/
  funcoesAT3anos : Bool
  /-- disciplinary sanction above written reprimand in the five years before the deadline (n.º 7) -/
  sancaoGrave5anos : Bool
  /-- years of head functions in the last 10 years (art. 28 n.º 5 c)) -/
  anosChefiaUltimos10 : Nat
  /-- average service rating of the last four years (art. 28 n.º 5 b)) -/
  ad : Nat
  /-- professional interview result -/
  ep : Nat
  /-- integrated with approval a permanent-evaluation procedure (art. 28 n.º 5 d)) -/
  avaliacaoPermanente : Bool
  antiguidadeDG : Nat
  idade : Nat
  deriving Repr

/-- Source: DL 132/2019 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Career, years and head course requirements (n.º 1–4).
Source: DL 132/2019 [decreto] art. 27 n.º 6 (vigor 1900-01-01). Bar: no effective AT functions in the last three years.
Source: DL 132/2019 [decreto] art. 27 n.º 7 (vigor 1900-01-01). Bar: sanction above written reprimand in five years. -/
def podeSerDesignado (k : Cargo) (c : Candidato) : Bool :=
  carreiraAdmitida k c.carreira && decide (anosMinimosCarreira k ≤ c.anosCarreira) && c.cursoChefia &&
    c.funcoesAT3anos && !c.sancaoGrave5anos

/-- Source: DL 132/2019 [decreto] art. 27 n.º 5 (vigor 1900-01-01). Exercising a level-I chefe de finanças / chefe
de delegação post requires at least three years of previous head functions. -/
def podeExercer (k : Cargo) (c : Candidato) : Bool :=
  podeSerDesignado k c && (!exigeExperienciaPrevia k || decide (3 ≤ c.anosChefiaPrevia))

/-- Source: DL 132/2019 [decreto] art. 27 n.º 8 (vigor 1900-01-01). A worker meeting n.º 1 or n.º 3 who takes a level-II
head post to obtain the n.º 5 requirement sees that commission end on completing three years in it. -/
def comissaoN8Termina (paraObterRequisito : Bool) (anosNoNivelII : Nat) : Bool :=
  paraObterRequisito && decide (3 ≤ anosNoNivelII)

/-- n.º 1 admits to the level-I competition someone who may not exercise the post (n.º 5). -/
theorem n1_admite_sem_exercicio :
    let c : Candidato := ⟨.gestaoInspecao, 6, true, 0, true, false, 0, 0, 0, false, 0, 0⟩
    podeSerDesignado .chefeFinancasI c = true ∧ podeExercer .chefeFinancasI c = false := by decide

/-- The n.º 8 route closes the gap: after the level-II commission ends, the n.º 5 requirement holds. -/
theorem n8_supre_n5 (k : Cargo) (c : Candidato) (anos : Nat) (h : podeSerDesignado k c = true)
    (ht : comissaoN8Termina true anos = true) :
    podeExercer k { c with anosChefiaPrevia := c.anosChefiaPrevia + anos } = true := by
  simp [comissaoN8Termina] at ht
  simp [podeExercer, podeSerDesignado] at h ⊢
  refine ⟨h, ?_⟩
  cases exigeExperienciaPrevia k <;> simp <;> omega

/-- Source: DL 132/2019 [decreto] art. 28 n.º 5 (vigor 1900-01-01). Ant and Fc in completed years capped at 10;
AvPerm 5 points with approval in a permanent evaluation, 1 point otherwise. Weighted sum W of AC, in hundredths. -/
def ac100 (c : Candidato) : Nat :=
  25 * min c.anosCarreira 10 + 25 * c.ad + 35 * min c.anosChefiaUltimos10 10 +
    15 * (if c.avaliacaoPermanente then 5 else 1)

/-- Source: DL 132/2019 [decreto] art. 28 n.º 4 (vigor 1900-01-01). Ranking score 0,55·AC + 0,45·EP, scaled by 10⁴
(reading N, equal up to a positive factor to the literal reading). -/
def pontuacao (c : Candidato) : Nat := 55 * ac100 c + 4500 * c.ep

/-- Reading B of art. 28 n.º 4 (/100 applied to the whole sum on top of "%"), scaled by 10⁸. -/
def pontuacaoB (c : Candidato) : Nat := 55 * ac100 c + 450000 * c.ep

/-- Source: DL 132/2019 [decreto] art. 28 n.º 6 (vigor 1900-01-01). Tie-breakers in order: head course, career
seniority, AT seniority, younger candidate. `true` when `a` ranks strictly before `b`. -/
def precede (a b : Candidato) : Bool :=
  if pontuacao a ≠ pontuacao b then pontuacao a > pontuacao b
  else if a.cursoChefia ≠ b.cursoChefia then a.cursoChefia
  else if a.anosCarreira ≠ b.anosCarreira then a.anosCarreira > b.anosCarreira
  else if a.antiguidadeDG ≠ b.antiguidadeDG then a.antiguidadeDG > b.antiguidadeDG
  else a.idade < b.idade

/-- Source: DL 132/2019 [decreto] art. 28 n.º 7 (vigor 1900-01-01). After ranking, a director's reasoned unfavourable
opinion blocks designation only if the AT board decides so. -/
def designavel (dentroDasVagas parecerDesfavoravel conselhoAcolhe : Bool) : Bool :=
  dentroDasVagas && !(parecerDesfavoravel && conselhoAcolhe)

/-- Seniority above 10 years adds nothing to the score. -/
theorem antiguidade_teto (c : Candidato) (h : 10 ≤ c.anosCarreira) :
    pontuacao c = pontuacao { c with anosCarreira := 10 } := by
  simp [pontuacao, ac100, Nat.min_eq_right h]

/-- Approval in permanent evaluation (+4 AvPerm points) is worth less than two years of head experience. -/
theorem avperm_vale_menos_que_dois_anos_chefia (c : Candidato) (h : c.anosChefiaUltimos10 + 2 ≤ 10) :
    pontuacao { c with avaliacaoPermanente := true, anosChefiaUltimos10 := c.anosChefiaUltimos10 } <
    pontuacao { c with avaliacaoPermanente := false, anosChefiaUltimos10 := c.anosChefiaUltimos10 + 2 } := by
  simp [pontuacao, ac100]
  omega

/-- Readings N and B of the formula rank two candidates in opposite orders. -/
theorem leituras_N_B_ordenam_diferente :
    let a : Candidato := ⟨.gestaoInspecao, 10, true, 0, true, false, 10, 20, 10, true, 0, 0⟩
    let b : Candidato := ⟨.gestaoInspecao, 4, true, 0, true, false, 0, 0, 11, false, 0, 0⟩
    pontuacao a > pontuacao b ∧ pontuacaoB a < pontuacaoB b := by decide

/-- Tie-breaker a) never decides between candidates admissible under art. 27 (all hold the head course). -/
theorem desempate_a_inerte (k₁ k₂ : Cargo) (a b : Candidato)
    (ha : podeSerDesignado k₁ a = true) (hb : podeSerDesignado k₂ b = true) :
    a.cursoChefia = b.cursoChefia := by
  simp [podeSerDesignado] at ha hb
  rw [ha.1.1.2, hb.1.1.2]

/-! ## Art. 29–31 and 33: commission of service -/

/-- Source: DL 132/2019 [decreto] art. 29 n.º 1 (vigor 1900-01-01). The three-year commission is renewed for three more
years unless its cessation, grounded on an art. 31 motive, is communicated at least 30 working days before term. -/
def prorrogada (comunicada : Bool) (diasUteisAntesDoTermo : Nat) (fundamentoArt31 : Bool) : Bool :=
  !(comunicada && decide (30 ≤ diasUteisAntesDoTermo) && fundamentoArt31)

/-- Source: DL 132/2019 [decreto] art. 29 n.º 2 (vigor 1900-01-01). At the end of six years in the same place the
competition must be opened; the holder stays in current management.
Source: DL 132/2019 [decreto] art. 33 n.º 4 (vigor 1900-01-01). The six-year limit also applies to substitution. -/
def concursoObrigatorio (anosMesmoLocal : Nat) : Bool := decide (6 ≤ anosMesmoLocal)

/-- Source: DL 132/2019 [decreto] art. 29 n.º 3 (vigor 1900-01-01). The outgoing holder may apply. -/
def titularPodeCandidatar (_anosMesmoLocal : Nat) : Bool := true

/-- Source: DL 132/2019 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Years of commission reached without competition:
three, plus three when renewed. -/
def anosSemConcurso (renovada : Bool) : Nat := if renovada then 6 else 3

/-- Tenure in the same place without competition never passes the six-year trigger. -/
theorem tenure_max (r : Bool) : anosSemConcurso r ≤ 6 ∧ (concursoObrigatorio (anosSemConcurso r) = r) := by
  cases r <;> decide

/-- Source: DL 132/2019 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Suspension on substitution designation for an AT
management post or other head functions.
Source: DL 132/2019 [decreto] art. 30 n.º 2 (vigor 1900-01-01). At most four years (48 months). -/
def suspensaoAdmissivel (designadoSubstituicao : Bool) (mesesSuspensao : Nat) : Bool :=
  designadoSubstituicao && decide (mesesSuspensao ≤ 48)

/-- Grounds for cessation (art. 31). -/
inductive Cessacao where
  | outraComissao (acumulacaoPermitida : Bool)          -- n.º 1 a)
  | mudancaNivel                                          -- n.º 1 b)
  | extincaoReorganizacao (mantidaExpressamente : Bool)   -- n.º 1 c)
  | requerimento (diasUteisAntecedencia : Nat)            -- n.º 1 d)
  | objetivosNaoRealizados (injustificada : Bool) (audiencia : Bool)  -- n.º 2 a)
  | capacidadeNaoComprovada (audiencia : Bool)                         -- n.º 2 b)
  | sancaoSuperiorRepreensao                                           -- n.º 2 c)
  deriving Repr

/-- Source: DL 132/2019 [decreto] art. 31 n.º 1 (vigor 1900-01-01). Automatic grounds, with their exceptions; request
with at least 60 working days' notice.
Source: DL 132/2019 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Dismissal by reasoned despacho on a) b) c).
Source: DL 132/2019 [decreto] art. 31 n.º 3 (vigor 1900-01-01). a) and b) require prior hearing of the worker. -/
def cessacaoValida : Cessacao → Bool
  | .outraComissao acum => !acum
  | .mudancaNivel => true
  | .extincaoReorganizacao mantida => !mantida
  | .requerimento d => decide (60 ≤ d)
  | .objetivosNaoRealizados inj aud => inj && aud
  | .capacidadeNaoComprovada aud => aud
  | .sancaoSuperiorRepreensao => true

/-- Source: DL 132/2019 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Grounds of n.º 2 bar new head applications. -/
def fundamentoN2 : Cessacao → Bool
  | .objetivosNaoRealizados .. | .capacidadeNaoComprovada .. | .sancaoSuperiorRepreensao => true
  | _ => false

/-- Source: DL 132/2019 [decreto] art. 31 n.º 4 (vigor 1900-01-01). After an n.º 2 cessation the worker may apply to
head functions only after five years from it. -/
def podeCandidatarAposCessacao (c : Cessacao) (anosDesdeCessacao : Nat) : Bool :=
  !fundamentoN2 c || decide (5 ≤ anosDesdeCessacao)

/-- Source: DL 132/2019 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Change of service level: current management with
the new level's pay when upgraded (a)), keeping the previous pay when downgraded (b)). -/
def remuneracaoMudancaNivel (subida : Bool) (anterior novoNivel : Cents) : Cents :=
  if subida then novoNivel else anterior

/-- If a higher level pays at least as much, the n.º 5 rule is the maximum of the two pays. -/
theorem remuneracao_mudanca_nivel_max (subida : Bool) (anterior novo : Cents)
    (hmon : subida = true ↔ anterior ≤ novo) :
    remuneracaoMudancaNivel subida anterior novo = max anterior novo := by
  unfold Cents at *
  cases subida <;> simp [remuneracaoMudancaNivel] at hmon ⊢ <;> omega

/-- Source: DL 132/2019 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Substitution allowed on absence or impediment
expected to last more than 60 days, or on vacancy. -/
def substituicaoAdmissivel (ausenciaPrevistaDias : Nat) (vacatura : Bool) : Bool :=
  vacatura || decide (60 < ausenciaPrevistaDias)

/-- Source: DL 132/2019 [decreto] art. 33 n.º 6 (vigor 1900-01-01). The substitute receives the full pay of the
substituted function. -/
def remuneracaoSubstituto (remuneracaoFuncao : Cents) : Cents := remuneracaoFuncao

/-- Source: DL 132/2019 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Substitution time counts as service time in the
career of origin, or in the function if later designated to it. -/
def tempoServicoContado (anosCarreira anosSubstituicao : Nat) : Nat := anosCarreira + anosSubstituicao

/-! ## Art. 38: subsisting careers -/

/-- Source: DL 132/2019 [decreto] art. 38 n.º 1 (vigor 2025-04-02). Subsisting careers still in force (a) and b)
revoked): c) to f). -/
inductive CarreiraSubsistente where
  | tecnicoAdjuntoGAT | verificadorAuxiliar | secretarioAduaneiro | analistaAuxiliarLaboratorio
  deriving DecidableEq, Repr

/-- Source: DL 132/2019 [decreto] art. 38 n.º 3 (vigor 2025-04-02). Competition opened within 90 days of entry into
force (date a parameter), open to all c)–f) workers, degree requirement waived. -/
def prazoConcursoN3 (entradaEmVigor : Date) : Date := entradaEmVigor.addDays 90

/-- Where a candidate is placed in the new career's pay table (art. 38 n.º 4). -/
inductive Posicao where
  | posicao (n : Nat)
  /-- position corresponding to the current pay (possibly a newly created one, n.º 6) -/
  | correspondente
  deriving DecidableEq, Repr

/-- Source: DL 132/2019 [decreto] art. 38 n.º 4 (vigor 2025-04-02). Positioning: third position for graduates paid
below it (b)), first position for those paid below it (a)), otherwise the position matching current pay (c)).
`p1`, `p3` are the pay of the first and third positions (annexes V–VI). -/
def posicionar (p1 p3 remAtual : Cents) (licenciado : Bool) : Posicao :=
  if licenciado && decide (remAtual < p3) then .posicao 3
  else if remAtual < p1 then .posicao 1
  else .correspondente

/-- Reading where a) prevails over b) for graduates paid below the first position. -/
def posicionarAPrevalece (p1 p3 remAtual : Cents) (licenciado : Bool) : Posicao :=
  if remAtual < p1 then .posicao 1
  else if licenciado && decide (remAtual < p3) then .posicao 3
  else .correspondente

/-- The two readings differ exactly for graduates paid below the first position (when p1 ≤ p3). -/
theorem n4_leituras_diferem (p1 p3 r : Cents) (lic : Bool) (h13 : p1 ≤ p3) :
    posicionar p1 p3 r lic ≠ posicionarAPrevalece p1 p3 r lic ↔ (lic = true ∧ r < p1) := by
  unfold Cents at *
  unfold posicionar posicionarAPrevalece
  cases lic <;> by_cases h1 : r < p1 <;> by_cases h3 : r < p3 <;> simp [h1, h3] <;> omega

/-- Source: DL 132/2019 [decreto] art. 38 n.º 7 (vigor 2025-04-02). A worker who is or may be in a promotion
competition in the subsisting career must opt for one route. -/
def deveOptar (emConcursoPromocao : Bool) : Bool := emConcursoPromocao

/-- Source: DL 132/2019 [decreto] art. 38 n.º 2 (vigor 2025-04-02). Supplements kept while in the subsisting career. -/
def mantemSuplementos (integradoSubsistente : Bool) : Bool := integradoSubsistente

/-- Source: DL 132/2019 [decreto] art. 38 n.º 10 (vigor 2025-04-02). No knowledge test in these competitions. -/
def provaConhecimentos : Bool := false

/-! ## Art. 48: complementary legislation -/

/-- Publication date of DL 132/2019 (DR n.º 166/2019, Série I, 2019-08-30). -/
def publicacao : Date := ⟨2019, 8, 30⟩

/-- Source: DL 132/2019 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Regulations due within 240 days of publication. -/
def prazoRegulamentacao : Date := publicacao.addDays 240

/-- Source: DL 132/2019 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Until approval, the current regulation stays in
force, with adaptations, where not contrary to the decree-law. -/
def regulamentoAntigoAplicavel (novoAprovado contrariaDL : Bool) : Bool := !novoAprovado && !contrariaDL

theorem prazoRegulamentacao_eq : prazoRegulamentacao = ⟨2020, 4, 26⟩ := by decide +kernel

end Law.Acts.DL_132_2019.P007
