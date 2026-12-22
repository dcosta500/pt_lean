import Law.Common

/-!
# Decreto-Lei n.º 21/2025 (Estatuto da Carreira Diplomática) — batch 013

## Articles formalized
All `decreto`: 4, 9, 10 (n.º 1 i), 14, 15, 20, 21, 22, 23, 25, 30, 31, 33, 34,
35, 39, 42, 44, 47, 48, 49, 51.
Triaged (organisational): 6, 27.

## Modelling choices and readings
* Durations of service are inputs in whole **months** (`Nat`); "anos" in the text = 12 months.
  "Por mais de 10 anos" (art. 22) is strict (> 120 months); "não inferior a" / "mínimo" / "pelo menos"
  are `≥`.
* Periods in days are calendar days through `Law.Date.toDays` (the trigger day is not counted). Art. 25
  says "de forma contínua", arts. 39 and 51 say "dias contínuos"; art. 15 does not say, and is read the
  same way. "Cinco dias úteis" (art. 51 n.º 4) takes the elapsed number of working days as an input.
* Year/month periods (art. 34 n.º 3, art. 39 n.º 7) compare `Date.key`s of the same day `n` months later
  (a 29 February / 31st that does not exist in the target month makes the deadline the previous valid day).
* Art. 4 n.ºs 2–3: the designation is computed from **completed years** in the category (months / 12).
  Read with exact time, n.º 3 leaves a gap: between 5 and 6 years ("Entre três e cinco anos" vs "seis ou
  mais") a secretary falls in no class (`secretario_gap_exact_reading`); with completed years every
  secretary falls in exactly one class, and the two readings agree wherever the exact reading answers
  (`completed_years_agrees`). Note, not a finding: completed years is the usual
  counting. Seniority in the category runs from acceptance (art. 35 n.º 2).
* Art. 9: voting members are the secretary-general, the 7 directors of n.º 2, the 2 diplomats of n.º 3
  and the 8 elected members of n.º 4 (18). Invited persons (n.º 9) and the secretary/adviser (n.º 10)
  have no vote. N.º 11 "maioria simples": more votes for than against, unless the Council itself fixed
  another rule (an optional input). The annual meeting chaired by the minister (n.º 8, inserted by
  DL 93/2026 art. 2, read from the DB) has no decidable content.
* Art. 10 n.º 1 i) and art. 47 n.º 3: the classification is due when five years have passed since the
  last one or conditions changed (a judgment input); the Council's proposal is due by 31 August.
* Art. 14 n.º 5: functions outside the MNE perimeter suspend the count; the two years are counted on the
  months not suspended.
* Art. 23 n.º 2 ("não podem beneficiar cumulativamente ... para além dos limites temporais ali fixados")
  has two readings: (A) each item keeps its own cap, so n.º 2 adds nothing; (B) the items b)–d) together
  cannot exceed the largest cap fixed (6 years). They differ (`art23_readings_differ`). Note only: the
  text does not settle it and neither reading contradicts another rule.
* Art. 30 n.º 1 a) normal pension age and art. 31 n.º 1 b) age limit of art. 50 (= maximum age for public
  functions, read from the DB) are parameters.
* Art. 33 n.º 5: the update keeps exact cents with integer division (the statute does not round).
* Art. 34: 20 % / 25 % in milli-percent (`Law.Rate`); bonified time is exact in units of 10⁻⁵ month.
* Art. 48 n.º 1: the transfer window is the year in which the diplomat completes the minimum..maximum
  stay; the extension of n.º 2 adds one year to the maximum (never for class D).

## Theorems
* `exOfficio_majority`: the 10 ex-officio members alone outvote the 8 elected members (art. 9).
* `forced_disponibilidade_ends_promotion_*`: once art. 30 n.º 1 b)/c) applies, art. 21 / art. 20 can no
  longer apply (both exclude diplomats in disponibilidade): the 20/25-year clocks are cliffs.
* `promotion_window_conselheiro`: a conselheiro is eligible for promotion only between 5 and 20 years.
* `art23_readings_differ`.
* `bonus_never_above_25`, `war_prevails_in_class_C` (art. 34 n.º 2).
* `excecao42_so_primeiros_secretarios`: the exception of art. 42 n.º 3 (≥ 6 years) reaches only
  primeiros-secretários in the sense of art. 4 n.º 3 a).
* `conselheiro_any_mission_as_encarregado`: art. 39 n.º 4 allows a conselheiro with 5 years to head any
  mission (as encarregado de negócios), so the class C/D limit of n.º 3 restricts only the title.
* `chefe_missao_max_90_days`, `cap_8_years_binds`, `classD_no_extension`,
  `ordinary_presentation_same_year` (art. 51 n.ºs 5–7: even at the latest, presentation falls in the
  same year, consistent with art. 48 n.º 1 "no decurso do ano").

## Findings
* Art. 48 n.º 4 (wrong reference): «O requerimento para a prorrogação a pedido do interessado
  prevista no número anterior» is due «até 31 de agosto do ano precedente». The «número anterior»,
  n.º 3, provides only for shortening the periods («podem ser encurtados»); the extension «a
  pedido do interessado» is in n.º 2, which n.º 4 should cite. Only the reference is claimed, not
  that the request has no deadline: n.º 2 is the only rule with such an extension and n.º 4 names
  it in the same words, so the 31 August deadline applies to it. `art48_n4_readings_differ` shows
  what the reference, taken to the letter, would change. The wording is that of DL 93/2026, which
  is not in the DB, so it was not checked whether a rectification corrects it.

## Left out
* Judgment-only content: aptness of the profile (art. 15), merit (arts. 20–22), criteria of art. 47
  n.º 2, reclassification "tida em conta" (art. 47 n.º 4), the special regime of art. 47 n.º 5, who
  confers posse (art. 27, triaged).
-/

namespace Law.Acts.DL_21_2025.P013
open Law

/-! ## Helpers -/

/-- Completed months from `a` to `b` (0 if `b` is before `a`). -/
def monthsBetween (a b : Date) : Nat :=
  (b.y * 12 + b.m) - (a.y * 12 + a.m) - (if b.d < a.d then 1 else 0)

/-- Sort key of the same day `n` months after `t` (used to compare deadlines in months). -/
def keyPlusMonths (t : Date) (n : Nat) : Nat :=
  let idx := t.y * 12 + (t.m - 1) + n
  (idx / 12) * 10000 + (idx % 12 + 1) * 100 + t.d

/-- Act `act` is within `k` calendar days after `trigger`. -/
def withinDays (trigger act : Date) (k : Nat) : Bool := act.toDays ≤ trigger.toDays + k

/-! ## Art. 4 — categories -/

/-- Source: DL 21/2025 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The five categories of the diplomatic career. -/
inductive Categoria | embaixador | ministro | conselheiro | secretario | adido
  deriving DecidableEq, Repr

/-- Hierarchical rank (embaixador highest), following the order of art. 4 n.º 1. -/
def Categoria.rank : Categoria → Nat
  | .embaixador => 5 | .ministro => 4 | .conselheiro => 3 | .secretario => 2 | .adido => 1

inductive ClasseMinistro | primeira | segunda
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Ministro de 1.ª classe with ≥ 3 completed years in the category, else 2.ª. -/
def classeMinistro (mesesCategoria : Nat) : ClasseMinistro :=
  if 3 ≤ mesesCategoria / 12 then .primeira else .segunda

inductive DesigSecretario | primeiro | segundo | terceiro
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Designation of secretários by completed years: ≥ 6 primeiro, 3–5 segundo, < 3 terceiro. -/
def desigSecretario (mesesCategoria : Nat) : DesigSecretario :=
  if 6 ≤ mesesCategoria / 12 then .primeiro
  else if 3 ≤ mesesCategoria / 12 ∧ mesesCategoria / 12 ≤ 5 then .segundo else .terceiro

/-- Source: DL 21/2025 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Same rule read on exact time (months): "entre três e cinco anos" = 36..60 months. -/
def desigSecretarioExact (meses : Nat) : Option DesigSecretario :=
  if 72 ≤ meses then some .primeiro
  else if 36 ≤ meses ∧ meses ≤ 60 then some .segundo
  else if meses < 36 then some .terceiro
  else none

theorem secretario_gap_exact_reading : desigSecretarioExact 66 = none := by decide

theorem completed_years_agrees (m : Nat) (d : DesigSecretario) (h : desigSecretarioExact m = some d) :
    desigSecretario m = d := by
  unfold desigSecretarioExact at h; unfold desigSecretario
  by_cases h1 : 72 ≤ m
  · simp only [h1, if_true, Option.some.injEq] at h; subst h
    have : 6 ≤ m / 12 := by omega
    simp [this]
  · by_cases h2 : 36 ≤ m ∧ m ≤ 60
    · simp only [h1, h2, if_false, if_true, and_self, Option.some.injEq] at h; subst h
      have : ¬ 6 ≤ m / 12 := by omega
      have h3 : 3 ≤ m / 12 ∧ m / 12 ≤ 5 := by omega
      simp [this, h3]
    · by_cases h3 : m < 36
      · simp only [h1, h2, h3, if_false, if_true, Option.some.injEq] at h; subst h
        have : ¬ 6 ≤ m / 12 := by omega
        have h4 : ¬ (3 ≤ m / 12 ∧ m / 12 ≤ 5) := by omega
        simp [this, h4]
      · simp [h1, h2, h3] at h

/-! ## Art. 9 — Conselho Diplomático -/

/-- Source: DL 21/2025 [decreto] art. 9 n.º 2 (vigor 2026-05-05). Secretary-general (president) plus the directors of the 7 services a)–g). -/
def inerenciaN2 : Nat := 1 + 7

/-- Source: DL 21/2025 [decreto] art. 9 n.º 3 (vigor 2026-05-05). The AICEP and Camões diplomats. -/
def inerenciaN3 : Nat := 2

def exOfficio : Nat := inerenciaN2 + inerenciaN3

/-- Source: DL 21/2025 [decreto] art. 9 n.º 4 (vigor 2026-05-05). Elected representatives per category. -/
def eleitosPor : Categoria → Nat
  | .embaixador => 1 | .ministro => 2 | .conselheiro => 2 | .secretario => 2 | .adido => 1

def eleitos : Nat :=
  eleitosPor .embaixador + eleitosPor .ministro + eleitosPor .conselheiro + eleitosPor .secretario
    + eleitosPor .adido

/-- Voting members (invited persons and the secretary/adviser of n.ºs 9–10 do not vote). -/
def votantes : Nat := exOfficio + eleitos

theorem votantes_eq : votantes = 18 := by decide
theorem exOfficio_majority : eleitos < exOfficio ∧ 2 * exOfficio > votantes := by decide

/-- Source: DL 21/2025 [decreto] art. 9 n.º 6 (vigor 2026-05-05). Only diplomats posted in internal services or MNE bodies may sit. -/
def podeIntegrar (colocadoServicosInternosOuOrganismoMNE : Bool) : Bool :=
  colocadoServicosInternosOuOrganismoMNE

inductive CargoSubstituto | direcaoSuperior2 | direcaoIntermedia1 | outro
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 9 n.º 7 (vigor 2026-05-05). An ex-officio member is replaced only by a diplomat who is the legal substitute and holds a 2.º-grau superior or 1.º-grau intermediate post. -/
def substitutoValido (diplomata substitutoLegal : Bool) (cargo : CargoSubstituto) : Bool :=
  diplomata && substitutoLegal && (cargo == .direcaoSuperior2 || cargo == .direcaoIntermedia1)

/-- Source: DL 21/2025 [decreto] art. 9 n.º 11 (vigor 2026-05-05). Simple majority (for > against) by nominal vote, unless the Council fixed another rule. -/
def deliberacaoAprovada (outraRegra : Option (Nat → Nat → Bool)) (favor contra : Nat) : Bool :=
  match outraRegra with
  | some r => r favor contra
  | none => contra < favor

/-! ## Art. 47 / art. 10 n.º 1 i) — classification of external services -/

/-- Source: DL 21/2025 [decreto] art. 47 n.º 1 (vigor 1900-01-01). The four classes of external services. -/
inductive Classe | A | B | C | D
  deriving DecidableEq, Repr, BEq

/-- Source: DL 21/2025 [decreto] art. 47 n.º 3 (vigor 1900-01-01). The classification must be updated every five years or when conditions change. -/
def reclassificacaoDevida (anoUltima ano : Nat) (alteracaoCondicoes : Bool) : Bool :=
  alteracaoCondicoes || anoUltima + 5 ≤ ano

/-- Source: DL 21/2025 [decreto] art. 10 n.º 1 i) (vigor 1900-01-01). The Council's classification proposal for year `ano` is due by 31 August of that year. -/
def propostaClassificacaoTempestiva (ano : Nat) (d : Date) : Bool :=
  d.y == ano && decide (d ≤ ⟨ano, 8, 31⟩)

/-! ## Arts. 14–15 — experimental period, confirmation, exoneration -/

/-- Source: DL 21/2025 [decreto] art. 14 n.º 1 (vigor 1900-01-01). An approved candidate ranked `posicao` (1-based) is appointed adido iff within the vacancies. -/
def nomeadoAdido (aprovado : Bool) (posicao vagas : Nat) : Bool :=
  aprovado && 1 ≤ posicao && posicao ≤ vagas

/-- Source: DL 21/2025 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Content of the period: course, ≥ 2 MNE services, missions abroad of at most 60 days in total. -/
def periodoExperimentalConforme (curso : Bool) (servicosMNE diasEmMissoes : Nat) : Bool :=
  curso && 2 ≤ servicosMNE && diasEmMissoes ≤ 60

/-- Source: DL 21/2025 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Two years, counted net of the months suspended under n.º 5 (art. 14 n.º 5). -/
def periodoExperimentalConcluido (mesesDecorridos mesesSuspensos : Nat) : Bool :=
  24 ≤ mesesDecorridos - mesesSuspensos

/-- Source: DL 21/2025 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Council's opinion within 30 days of the end of the period. -/
def parecerTempestivo (fimPeriodo parecer : Date) : Bool := withinDays fimPeriodo parecer 30

/-- Source: DL 21/2025 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Minister's homologation within 10 days of the Council's proposal. -/
def homologacaoTempestiva (proposta homologacao : Date) : Bool := withinDays proposta homologacao 10

/-- Source: DL 21/2025 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Grounds for immediate exoneration: failing the course or a profile judged not apt. -/
def fundamentoExoneracao (aprovadoCurso perfilAptoSegundoCD : Bool) : Bool :=
  !aprovadoCurso || !perfilAptoSegundoCD

inductive EfeitoExoneracao | cessacaoSemIndemnizacao | regressoSituacaoOrigem
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Exoneration ends the link without compensation, or returns a prior public employee to the origin. -/
def efeitoExoneracao (titularRJEPAnterior : Bool) : EfeitoExoneracao :=
  if titularRJEPAnterior then .regressoSituacaoOrigem else .cessacaoSemIndemnizacao

/-! ## Art. 23 — time equated to external service -/

/-- Inputs in months for art. 23 n.º 1 a)–d). -/
structure TempoEquiparavel where
  missaoExtraordinaria : Nat
  seae : Nat
  organismosInternacionais : Nat
  gabinetes : Nat

/-- Source: DL 21/2025 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Reading A: a) uncapped, b) ≤ 6 years, c) ≤ 4 years, d) ≤ 2 years, each separately. -/
def equiparadoA (t : TempoEquiparavel) : Nat :=
  t.missaoExtraordinaria + min t.seae 72 + min t.organismosInternacionais 48 + min t.gabinetes 24

/-- Source: DL 21/2025 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Reading B: b)–d) together never beyond the largest limit fixed (6 years). -/
def equiparadoB (t : TempoEquiparavel) : Nat :=
  t.missaoExtraordinaria +
    min (min t.seae 72 + min t.organismosInternacionais 48 + min t.gabinetes 24) 72

theorem art23_readings_differ :
    equiparadoA ⟨0, 72, 48, 0⟩ = 120 ∧ equiparadoB ⟨0, 72, 48, 0⟩ = 72 := by decide

theorem art23_B_le_A (t : TempoEquiparavel) : equiparadoB t ≤ equiparadoA t := by
  unfold equiparadoA equiparadoB; omega

/-! ## Arts. 20–22 — access to the upper categories -/

/-- A diplomat's situation for promotion purposes (durations in months). -/
structure Candidato where
  categoria : Categoria
  disponibilidade : Bool
  mesesServicoCarreira : Nat
  mesesNaCategoria : Nat
  /-- external service actually served, plus time equated under art. 23 -/
  mesesExterno : Nat
  serviuClasseCouD_ouSEAE : Bool
  formacaoLideranca : Bool
  mesesDirecaoSuperiorOuChefeMissao : Nat

/-- Source: DL 21/2025 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Secretários not in disponibilidade with ≥ 12 years of service in the career and ≥ 6 years abroad. -/
def elegivelConselheiro (c : Candidato) : Bool :=
  c.categoria == .secretario && !c.disponibilidade && 144 ≤ c.mesesServicoCarreira && 72 ≤ c.mesesExterno

/-- Source: DL 21/2025 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The competition opens in the second semester. -/
def aberturaConselheiroValida (d : Date) (vagasFixadas vagasExistentes : Nat) : Bool :=
  7 ≤ d.m && vagasFixadas ≤ vagasExistentes

/-- Source: DL 21/2025 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Odd-sized jury presided by the Instituto Diplomático director or an embaixador/ministro. -/
def juriValido (membros : Nat) (presidenteDirigeID : Bool) (categoriaPresidente : Categoria) : Bool :=
  membros % 2 == 1 &&
    (presidenteDirigeID || categoriaPresidente == .embaixador || categoriaPresidente == .ministro)

/-- Source: DL 21/2025 [decreto] art. 20 n.º 7 (vigor 1900-01-01). Ranking: higher score first; ties broken by greater seniority in the category. Also art. 21 n.º 7. -/
def precede (scoreA antigA scoreB antigB : Nat) : Bool :=
  scoreB < scoreA || (scoreA == scoreB && antigB < antigA)

/-- Source: DL 21/2025 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Conselheiros not in disponibilidade who on 31 December of the previous year have 5 years in the category, 8 years abroad, served in class C/D or SEAE, and the leadership training. -/
def elegivelMinistro (c : Candidato) : Bool :=
  c.categoria == .conselheiro && !c.disponibilidade && 60 ≤ c.mesesNaCategoria && 96 ≤ c.mesesExterno &&
    c.serviuClasseCouD_ouSEAE && c.formacaoLideranca

/-- Source: DL 21/2025 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The promotion procedure runs in the first semester, for the vacancies opened in the previous year. -/
def procedimentoMinistroValido (d : Date) (vagas vagasAbertasAnoAnterior : Nat) : Bool :=
  d.m ≤ 6 && vagas == vagasAbertasAnoAnterior

/-- Source: DL 21/2025 [decreto] art. 22 n.ºs 1–2 (vigor 1900-01-01). Ministros with 4 years in the category, more than 10 years abroad and 2 years as director/head of mission; only if a vacancy exists. -/
def elegivelEmbaixador (c : Candidato) (existeVaga : Bool) : Bool :=
  c.categoria == .ministro && 48 ≤ c.mesesNaCategoria && 120 < c.mesesExterno &&
    24 ≤ c.mesesDirecaoSuperiorOuChefeMissao && existeVaga

/-! ## Art. 25 — acceptance -/

/-- Source: DL 21/2025 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Acceptance within 20 continuous days of publication, unless justo impedimento. -/
def aceitacaoTempestiva (publicacao aceitacao : Date) (justoImpedimento : Bool) : Bool :=
  justoImpedimento || withinDays publicacao aceitacao 20

/-! ## Arts. 30–31 — disponibilidade -/

structure SituacaoDisp where
  categoria : Categoria
  idade : Nat
  mesesNaCategoria : Nat
  mesesServico : Nat
  secretarioGeral : Bool

/-- Source: DL 21/2025 [decreto] art. 30 n.ºs 1 a)–c) e 2 (vigor 1900-01-01). Automatic transition: normal pension age (not the embaixador serving as SG), 20 years as conselheiro, or 25 years as secretário without promotion. -/
def transitaAutomaticamente (idadeNormalPensao : Nat) (s : SituacaoDisp) : Bool :=
  let a := idadeNormalPensao ≤ s.idade && !(s.categoria == .embaixador && s.secretarioGeral)
  a || (s.categoria == .conselheiro && 240 ≤ s.mesesNaCategoria)
    || (s.categoria == .secretario && 300 ≤ s.mesesNaCategoria)

/-- Source: DL 21/2025 [decreto] art. 30 n.ºs 1 d) e 3 (vigor 1900-01-01). On request, more than 20 years of service, ministerial despacho, and fewer than 20 diplomats already in that situation. -/
def transitaARequerimento (s : SituacaoDisp) (despacho : Bool) (jaNessaSituacao : Nat) : Bool :=
  240 < s.mesesServico && despacho && jaNessaSituacao < 20

/-- Source: DL 21/2025 [decreto] art. 30 n.ºs 1 e) e 4 (vigor 1900-01-01). Spouse-accompaniment licence; return possible at any time, effective on presentation at the new post. -/
def transitaLicencaConjuge (licencaConcedida conjugeDiplomataNoExterior : Bool) : Bool :=
  licencaConcedida && conjugeDiplomataNoExterior

theorem cap_30_d (s : SituacaoDisp) (b : Bool) : transitaARequerimento s b 20 = false := by
  simp [transitaARequerimento]

/-- Once disponibilidade applies, promotion to ministro (art. 21 n.º 2) is excluded. -/
theorem forced_disponibilidade_ends_promotion_conselheiro (c : Candidato) (h : c.disponibilidade = true) :
    elegivelMinistro c = false := by
  simp [elegivelMinistro, h]

theorem forced_disponibilidade_ends_promotion_secretario (c : Candidato) (h : c.disponibilidade = true) :
    elegivelConselheiro c = false := by
  simp [elegivelConselheiro, h]

/-- A conselheiro who stays in the category is eligible only with 5 ≤ years < 20 (arts. 21 and 30 b)). -/
theorem promotion_window_conselheiro (c : Candidato) (age normal : Nat) (sg : Bool)
    (hdisp : c.disponibilidade =
      transitaAutomaticamente normal ⟨c.categoria, age, c.mesesNaCategoria, c.mesesServicoCarreira, sg⟩)
    (h : elegivelMinistro c = true) : 60 ≤ c.mesesNaCategoria ∧ c.mesesNaCategoria < 240 := by
  simp only [elegivelMinistro, Bool.and_eq_true, beq_iff_eq, Bool.not_eq_true', decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨hc, hd⟩, h60⟩, _⟩, _⟩, _⟩ := h
  refine ⟨h60, ?_⟩
  rw [hd] at hdisp
  simp only [transitaAutomaticamente, hc] at hdisp
  by_cases h240 : 240 ≤ c.mesesNaCategoria
  · simp [h240] at hdisp
  · omega

inductive FuncaoDisp | servicosMNE | pessoalEspecializado | missaoExtraordinaria
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 31 n.ºs 1–3 (vigor 1900-01-01). Functions open to diplomats in disponibilidade and their conditions: b) consent, age below the art. 50 limit and ministerial despacho; c) despacho of the secretary-general. -/
def podeExercerEmDisp (f : FuncaoDisp) (consentimento : Bool) (idade limiteIdade : Nat)
    (despachoMinistro despachoSG : Bool) : Bool :=
  match f with
  | .servicosMNE => true
  | .pessoalEspecializado => consentimento && idade < limiteIdade && despachoMinistro
  | .missaoExtraordinaria => despachoSG

/-! ## Arts. 33–34 — jubilation and bonuses -/

/-- Source: DL 21/2025 [decreto] art. 33 n.ºs 2 e 6 (vigor 1900-01-01). Jubilado: embaixador or ministro meeting retirement requirements, ≥ 30 years of effective career service, non-disciplinary exit, no renunciation. -/
def jubilado (cat : Categoria) (requisitosAposentacao : Bool) (mesesServicoCarreira : Nat)
    (motivoDisciplinar renuncia : Bool) : Bool :=
  (cat == .embaixador || cat == .ministro) && requisitosAposentacao && 360 ≤ mesesServicoCarreira &&
    !motivoDisciplinar && !renuncia

/-- Source: DL 21/2025 [decreto] art. 33 n.º 5 (vigor 1900-01-01). A jubilado's pension rises by the same percentage as active pay of the corresponding category and step. -/
def pensaoAtualizada (pensao : Cents) (aumento : Rate) : Cents := pensao + pensao * aumento / 100000

/-- Source: DL 21/2025 [decreto] art. 34 n.ºs 1–2 (vigor 1900-01-01). Bonus: 25 % in class D or war/crisis country, else 20 % in class C, else none; not cumulative. -/
def bonificacao (c : Classe) (guerraOuCrise : Bool) : Rate :=
  if c == .D || guerraOuCrise then 25000 else if c == .C then 20000 else 0

/-- Source: DL 21/2025 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Bonified time (in 10⁻⁵ month), only on request. -/
def tempoBonificado (meses : Nat) (c : Classe) (guerraOuCrise requerido : Bool) : Int :=
  (meses : Int) * (100000 + if requerido then bonificacao c guerraOuCrise else 0)

/-- Source: DL 21/2025 [decreto] art. 34 n.º 3 (vigor 1900-01-01). Request within one year of the end of the external commission. -/
def requerimentoBonificacaoTempestivo (fimComissao requerimento : Date) : Bool :=
  requerimento.key ≤ keyPlusMonths fimComissao 12

theorem bonus_never_above_25 (c : Classe) (g : Bool) : 0 ≤ bonificacao c g ∧ bonificacao c g ≤ 25000 := by
  cases c <;> cases g <;> decide

theorem war_prevails_in_class_C : bonificacao .C true = 25000 := by decide

/-! ## Art. 35 — seniority -/

/-- Source: DL 21/2025 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Seniority in the category, in completed months, from acceptance. -/
def antiguidadeCategoria (aceitacao hoje : Date) : Nat := monthsBetween aceitacao hoje

/-- Source: DL 21/2025 [decreto] art. 35 n.º 3 (vigor 1900-01-01). Time in disponibilidade counts for career seniority only with art. 31 n.º 1 functions or another legal provision. -/
def contaAntiguidadeCarreira (emDisponibilidade exerceFuncoesArt31 outraLei : Bool) : Bool :=
  !emDisponibilidade || exerceFuncoesArt31 || outraLei

/-- Source: DL 21/2025 [decreto] art. 35 n.º 4 (vigor 1900-01-01). The list for year `ano` is published by the end of the first quarter of the next year. -/
def listaAntiguidadeTempestiva (ano : Nat) (publicacao : Date) : Bool :=
  decide (publicacao ≤ ⟨ano + 1, 3, 31⟩)

/-! ## Arts. 39, 42, 44 — heads of mission and posts -/

inductive ModoChefia | chefeMissao | encarregadoCartasGabinete
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 39 n.ºs 1, 3 e 4 (vigor 1900-01-01). Embaixadores and ministros head missions; a conselheiro with ≥ 5 years may, exceptionally, head a class C/D mission or any mission as encarregado de negócios. -/
def podeChefiarMissao (cat : Categoria) (mesesNaCategoria : Nat) (classe : Classe) (modo : ModoChefia)
    (excecional : Bool) : Bool :=
  match cat with
  | .embaixador | .ministro => true
  | .conselheiro =>
    excecional && 60 ≤ mesesNaCategoria &&
      (match modo with
       | .chefeMissao => classe == .C || classe == .D
       | .encarregadoCartasGabinete => true)
  | _ => false

theorem conselheiro_any_mission_as_encarregado (m : Nat) (c : Classe) (h : 60 ≤ m) :
    podeChefiarMissao .conselheiro m c .encarregadoCartasGabinete true = true := by
  simp [podeChefiarMissao, h]

/-- Source: DL 21/2025 [decreto] art. 39 n.º 7 (vigor 1900-01-01). Mission report within six months of the start of functions. -/
def relatorioMissaoTempestivo (inicio relatorio : Date) : Bool :=
  relatorio.key ≤ keyPlusMonths inicio 6

/-- Source: DL 21/2025 [decreto] art. 39 n.ºs 8–9 (vigor 1900-01-01). Start within 60 continuous days of the decree's publication, extendable by the SG up to 30 days. -/
def inicioChefiaTempestivo (publicacao inicio : Date) (prorrogacao : Nat) : Bool :=
  prorrogacao ≤ 30 && withinDays publicacao inicio (60 + prorrogacao)

theorem chefe_missao_max_90_days (p i : Date) (k : Nat) (h : inicioChefiaTempestivo p i k = true) :
    i.toDays ≤ p.toDays + 90 := by
  simp only [inicioChefiaTempestivo, withinDays, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-- Source: DL 21/2025 [decreto] art. 42 n.ºs 2–4 (vigor 1900-01-01). Consul-general: conselheiro or above; exceptionally a secretário with ≥ 6 years on Council proposal, not for posts equated to heads of mission (art. 40). -/
def podeSerConsulGeral (cat : Categoria) (mesesNaCategoria : Nat) (propostaCDExcecional
    equiparadoChefiaMissao : Bool) : Bool :=
  3 ≤ cat.rank ||
    (cat == .secretario && 72 ≤ mesesNaCategoria && propostaCDExcecional && !equiparadoChefiaMissao)

/-- Source: DL 21/2025 [decreto] art. 42 n.º 5 (vigor 1900-01-01). Deputy consul-general: a conselheiro or a secretário. -/
def podeSerConsulGeralAdjunto (cat : Categoria) : Bool := cat == .conselheiro || cat == .secretario

theorem excecao42_so_primeiros_secretarios (m : Nat) (p e : Bool)
    (h : podeSerConsulGeral .secretario m p e = true) : desigSecretario m = .primeiro := by
  simp only [podeSerConsulGeral, Categoria.rank] at h
  have : 72 ≤ m := by
    simp only [Bool.or_eq_true, decide_eq_true_eq, Bool.and_eq_true, beq_self_eq_true, true_and] at h
    omega
  have h6 : 6 ≤ m / 12 := by omega
  simp [desigSecretario, h6]

/-- Source: DL 21/2025 [decreto] art. 44 n.º 1 (vigor 1900-01-01). List of head-of-mission posts that may fall vacant next year, due by 31 December. -/
def listaChefiasTempestiva (ano : Nat) (d : Date) : Bool := decide (d ≤ ⟨ano, 12, 31⟩)

/-- Source: DL 21/2025 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Appointees take office by 1 September of the year of appointment, save justified exceptions. -/
def assuncaoChefiaTempestiva (anoNomeacao : Nat) (assuncao : Date) (excecaoFundamentada : Bool) : Bool :=
  excecaoFundamentada || decide (assuncao ≤ ⟨anoNomeacao, 9, 1⟩)

/-! ## Arts. 48–49 — length of stay -/

/-- Source: DL 21/2025 [decreto] art. 48 n.º 1 (vigor 2026-05-05). Minimum and maximum years before transfer, by class. -/
def janelaTransferencia : Classe → Nat × Nat
  | .A | .B => (3, 4)
  | .C => (2, 3)
  | .D => (2, 2)

/-- Source: DL 21/2025 [decreto] art. 48 n.ºs 2 e 6 (vigor 2026-05-05). Maximum stay in years after a one-year extension (not for class D); heads of mission are outside the rule (`none`). -/
def maximoPermanencia (c : Classe) (prorrogado chefeMissao : Bool) : Option Nat :=
  if chefeMissao then none
  else some ((janelaTransferencia c).2 + if prorrogado && c != .D then 1 else 0)

/-- Source: DL 21/2025 [decreto] art. 48 n.º 5 (vigor 2026-05-05). No more than eight uninterrupted years abroad (heads of mission excepted, n.º 6). -/
def permanenciaExternaPermitida (mesesIninterruptos : Nat) (chefeMissao : Bool) : Bool :=
  chefeMissao || mesesIninterruptos ≤ 96

theorem classD_no_extension : maximoPermanencia .D true false = some 2 := by decide

theorem cap_8_years_binds :
    maximoPermanencia .A true false = some 5 ∧ 2 * 5 * 12 > 96 := by decide

inductive Pedido48 | prorrogacaoN2 | encurtamentoN3
  deriving DecidableEq, Repr

inductive Leitura48 | literal | remissaoParaN2
  deriving DecidableEq, Repr

/-- Source: DL 21/2025 [decreto] art. 48 n.º 4 (vigor 2026-05-05). The request must reach the SG
by 31 August of the preceding year. Letter of the reference: n.º 3 has no "prorrogação", so no
request is caught; corrected reference: it is the n.º 2 extension. -/
def pedido48Tempestivo (l : Leitura48) (p : Pedido48) (anoTransferencia : Nat) (d : Date) : Bool :=
  let sujeito := match l, p with
    | .remissaoParaN2, .prorrogacaoN2 => true
    | _, _ => false
  !sujeito || decide (d ≤ ⟨anoTransferencia - 1, 8, 31⟩)

/-- An extension request of 15 November is late once the reference is corrected to n.º 2; to the
letter, the deadline would catch no request. It shows that the reference is wrong, not that the
request has no deadline. -/
theorem art48_n4_readings_differ :
    pedido48Tempestivo .literal .prorrogacaoN2 2028 ⟨2027, 11, 15⟩ = true ∧
    pedido48Tempestivo .remissaoParaN2 .prorrogacaoN2 2028 ⟨2027, 11, 15⟩ = false := by decide

structure SituacaoInterna where
  exOuNomeadoChefeMissao : Bool
  anteriorClasseD : Bool
  direcaoSuperior : Bool
  disponibilidade : Bool
  /-- months of extension granted by the SG on request (n.º 1) -/
  prorrogacaoSG : Nat
  /-- number of 12-month extensions by the minister (n.º 2) -/
  prorrogacoesMinistro : Nat
  dirigenteAssociacaoSemAnuencia : Bool

/-- Source: DL 21/2025 [decreto] art. 49 n.ºs 1, 3 e 4 (vigor 1900-01-01). Minimum stay in internal services, in months: 3 years; 2 after a class D post; none for former or appointed heads of mission. -/
def minimoInterno (s : SituacaoInterna) : Nat :=
  if s.exOuNomeadoChefeMissao then 0 else if s.anteriorClasseD then 24 else 36

/-- Source: DL 21/2025 [decreto] art. 49 n.ºs 1, 2 e 5 (vigor 1900-01-01). Maximum stay in months: 4 years + SG extension (≤ 12 months) + 12 months per ministerial extension; none for senior directors or diplomats in disponibilidade. -/
def maximoInterno (s : SituacaoInterna) : Option Nat :=
  if s.direcaoSuperior || s.disponibilidade then none
  else some (48 + min s.prorrogacaoSG 12 + 12 * s.prorrogacoesMinistro)

/-- Source: DL 21/2025 [decreto] art. 49 n.º 6 (vigor 1900-01-01). May be posted abroad after the minimum, except board members of diplomats' associations without their consent. -/
def podeSerColocadoNoExterior (s : SituacaoInterna) (mesesInternos : Nat) : Bool :=
  minimoInterno s ≤ mesesInternos && !s.dirigenteAssociacaoSemAnuencia

/-! ## Art. 51 — ordinary placement -/

/-- Source: DL 21/2025 [decreto] art. 51 n.º 1 (vigor 1900-01-01). List of vacancies for next year published by 15 October. -/
def listaVagasTempestiva (ano : Nat) (d : Date) : Bool := decide (d ≤ ⟨ano, 10, 15⟩)

/-- Source: DL 21/2025 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Vacancies arising between 15 and 31 October are added to the list. -/
def vagaAcrescentada (ano : Nat) (ocorrencia : Date) : Bool :=
  decide (⟨ano, 10, 15⟩ ≤ ocorrencia) && decide (ocorrencia ≤ ⟨ano, 10, 31⟩)

/-- Source: DL 21/2025 [decreto] art. 51 n.º 1 d) (vigor 1900-01-01). In condition for transfer when the internal stay counted at 31 August of the next year reaches the minimum (art. 49). -/
def emCondicoesTransferencia (ano : Nat) (inicioInternos : Date) (s : SituacaoInterna) : Bool :=
  minimoInterno s ≤ monthsBetween inicioInternos ⟨ano + 1, 8, 31⟩

/-- Source: DL 21/2025 [decreto] art. 51 n.º 3 (vigor 1900-01-01). Application by 31 October for five posts of the category, including three of different classes. -/
def candidaturaValida (ano : Nat) (d : Date) (classes : List Classe) : Bool :=
  decide (d ≤ ⟨ano, 10, 31⟩) && classes.length == 5 && 3 ≤ classes.eraseDups.length

/-- Source: DL 21/2025 [decreto] art. 51 n.º 4 (vigor 1900-01-01). Provisional proposal by 15 November; homologation within five working days. -/
def propostaProvisoriaTempestiva (ano : Nat) (d : Date) (diasUteisAteHomologacao : Nat) : Bool :=
  decide (d ≤ ⟨ano, 11, 15⟩) && diasUteisAteHomologacao ≤ 5

/-- Source: DL 21/2025 [decreto] art. 51 n.º 5 (vigor 1900-01-01). Placements published by 30 June of the following year. -/
def publicacaoColocacoesTempestiva (ano : Nat) (d : Date) : Bool := decide (d ≤ ⟨ano + 1, 6, 30⟩)

/-- Source: DL 21/2025 [decreto] art. 51 n.ºs 6–7 (vigor 1900-01-01). Presentation within 60 continuous days of publication, extendable by up to 60 days. -/
def apresentacaoTempestiva (publicacao apresentacao : Date) (prorrogacao : Nat) : Bool :=
  prorrogacao ≤ 60 && withinDays publicacao apresentacao (60 + prorrogacao)

/-- Source: DL 21/2025 [decreto] art. 51 n.ºs 8–9 (vigor 1900-01-01). 15 days of leave for moving, which may be split. -/
def dispensaValida (diasGozados : List Nat) : Bool := diasGozados.foldl (· + ·) 0 ≤ 15

theorem candidatura_exemplo :
    candidaturaValida 2027 ⟨2027, 10, 30⟩ [.A, .A, .B, .C, .C] = true ∧
    candidaturaValida 2027 ⟨2027, 10, 30⟩ [.A, .A, .B, .B, .A] = false := by decide

/-- Latest publication (30 June) plus the maximum 120 days still lands in the same year. -/
theorem ordinary_presentation_same_year :
    Date.addDays ⟨2028, 6, 30⟩ 120 = ⟨2028, 10, 28⟩ ∧ Date.addDays ⟨2027, 6, 30⟩ 120 = ⟨2027, 10, 28⟩ := by
  decide

end Law.Acts.DL_21_2025.P013
