import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 23/2007 (entry, stay, exit and removal of foreigners) — batch 002

## Formalized
Arts. 52 (general conditions for visas, grounds of refusal), 53 (prior opinions of AIMA and UCFE, deadlines, silence),
54 (temporary-stay visa), 55 (transfer of workers), 56-A (refusal of seasonal-work visas), 56-C (procedure and
deadlines), 56-D (rights, housing and rent), 56-G (statistics deadline), 57 (research / high-qualification stay), 61
(residence visa for teaching, high qualification or culture), 65 (issue of the visa after family reunification), 70
(cancellation of visas), 76 (permanent residence), 79 (renewal in special cases), 81 (application and refusal), 86
(register of residents), 88 (residence for subordinate work), 93 (trainees), 96 (procedure, deadlines, title
mentions), 97-C (statistics deadline), 99 (family members), 109 (victims of trafficking), 111 (reflection period), 116
(long-term residents of another Member State).

## Modelling choices
* Periods in days are continuous calendar days added to a start `Date` (`Law.Date.addDays`); periods in months and years
  end on the corresponding day (`Law.Prazos.addMonths`, CC 279 c)). None of these articles says "dias úteis". The
  starting day of the count is not said to be excluded or included; the result is the date on which the period runs out.
* Facts the text leaves to judgment or to another instrument (means of subsistence defined by portaria, danger to
  public order, "razões atendíveis", "proporcional", whether the general conditions of art. 77 or art. 89 are met) are
  named `Bool` inputs.
* "Minor" is a `Bool` input (art. 99 n.º 5 itself fixes the age of 18 for the unaccompanied minor, which is encoded).
* Articles cite bodies that no longer exist (SEF in arts. 65 and 97-C); the text is followed and nothing is said of who
  succeeds them.

## Readings
* Art. 52 n.º 1: the conditions a) to g) are necessary; the "sem prejuízo" clause is a flag (`regimeEspecial`) that
  dispenses with n.º 1 only. The refusals of n.ºs 3, 4 and 10 are applied whatever the special regime. N.º 2 is kept
  apart from the flag.
* Art. 52 n.º 2: the exception for seasonal work applies to short-stay visas and to temporary-stay visas for the same
  purpose, as written; it does not apply to the job-search visa.
* Art. 52 n.º 3 is read on the maximum abstract penalty (in months) of the crime of which the applicant was convicted,
  here or abroad; it is stated for residence and temporary-stay visas only.
* Art. 52 n.º 10 and 11: the "disposto no n.º 1 do artigo 144.º" is a `Bool` (a removal measure with the ban of art. 144
  applies); the period of n.º 11 is the entry ban of art. 144 n.º 1 (five years), which may reach 7 years for a serious
  threat.
* Art. 53 n.º 1 b) applies to any kind of visa. N.º 6 is read as: urgent and justified, and the request is for a
  residence visa for independent work, or for a temporary-stay visa of any purpose.
* Art. 53 n.º 5 and art. 81 n.º 3 b) (same words): `leitura` says whether the first limb ("pena de prisão superior a 1 ano,
  ainda que esta não tenha sido cumprida") also covers suspended sentences; the second limb ("mais de uma condenação em
  idêntica pena, ainda que a sua execução tenha sido suspensa") is read as the same penalty, prison of more than a year.
* Art. 53 n.º 9: the days are counted from the request for the opinion. An opinion issued after the deadline is read as
  absent, hence favourable.
* Art. 54 n.º 1: a stay "inferior a um ano"; the end of the stay is the date on which the stay ends. Purpose f) says
  "duração igual ou inferior a um ano": `especialPrevalece` chooses whether f) is an exception to the head.
* Art. 56-C n.º 6 "sem prejuízo do disposto no número anterior": the days during which the analysis is suspended (n.º 5)
  are added to the period.
* Art. 93 n.º 2: validity is 24 months for a long internship; otherwise the duration of the programme plus 3 months if
  it is shorter than 6 months, and 6 months in the other cases. What a "long" internship is is a `Bool` input (the
  article does not say).
* Art. 96 n.º 5: the shorter 60 days apply to the higher-education student and to the researcher admitted by a
  recognised host (the words "admitido em entidade de acolhimento" are read as qualifying the researcher only).
* Art. 109 n.º 3: the authorization may be granted before the end of the reflection period if b) is met clearly; a) and c)
  are still required.
* Art. 111 n.º 2: three events can start the period; the earliest that has occurred is used.

## Findings
* `um_ano_exato_divergem`, `leituras_54_so_divergem_em_um_ano`: art. 54 n.º 1 opens with a stay "por período inferior a
  um ano" but alínea f) admits stays "de duração igual ou inferior a um ano". A stay of exactly one year for study is
  within f) and outside the head. Depends on reading f) as not being an exception to the head (the text does not say
  so); if f) prevails as the specific rule, there is no conflict.

## Other results
* `n5_suspensa_redundante`: if the first limb of art. 53 n.º 5 (and art. 81 n.º 3 b)) already includes suspended
  sentences, the second limb adds nothing; it only has a content if the first covers effective sentences only
  (`n5_leituras_divergem`). Not a finding: both readings are coherent.
* `recusa_n3_nao_cobre`: art. 52 n.º 3 refuses residence and temporary-stay visas only, so a short-stay applicant with a
  conviction for a crime punishable with more than a year is not refused by it.
* `sazonal_dispensa_titulo`: no return ticket for a seasonal short-stay visa.
* `parecer_tardio_ignorado`, `silencio_favoravel`: silence after 7 or 20 days is favourable.
* `validade93_curta_pode_nao_cobrir`: under the reading used, a non-long internship of 8 months gets 6 months of residence.

## Left out
Art. 52 n.º 7 (what is taken into account for means of subsistence, after an individual examination), n.º 9
(competence of the director-general), n.º 8 only as a mapping. Art. 53 n.º 3, 4, 8, 10, 12 (competence and
communication between bodies). Art. 56-C n.º 1 to 4 (where the request is filed, documents, information). Art. 56-D n.º 1
and 2 (rights; equal treatment). Art. 56-G n.º 1 and art. 97-C n.º 1 (content of the statistics). Art. 65 n.º 1, 4, 5,
6 (communications, automatic numbers, opinion). Art. 70 n.º 5 to 7 (competence). Art. 76 n.º 3 only as a flag. Art. 81
n.º 6, 7 (revoked). Art. 88 n.º 2, 3, 6 (revoked) and n.º 4 (communications). Art. 93 n.º 3 (revoked). Art. 96 n.º 1 to 3
and 6 (place of application, information, notification).
-/

namespace Law.Acts.Lei_23_2007.P002

open Law Law.Date Law.Prazos

/-- Kinds of visa dealt with in arts. 52 and 53. -/
inductive TipoVisto | residencia | estadaTemporaria | curtaDuracao | procuraTrabalho
  deriving DecidableEq

/-- Last day of a period of `dias` calendar days that starts on `inicio`. -/
def fimPrazoDias (inicio : Date) (dias : Nat) : Date := addDays inicio dias

/-! ## Art. 52 — general conditions -/

structure Requerente52 where
  tipo : TipoVisto
  /-- "Sem prejuízo das condições especiais ... regime especial": a special regime applies. -/
  regimeEspecial : Bool
  /-- A removal measure was applied and the entry and stay ban that follows is still running (a). -/
  afastadoEmInterdicao : Bool
  /-- Listed for return with an entry ban in the SIS by any Member State or Schengen State (b). -/
  indicadoSISRegresso : Bool
  /-- Listed for refusal of entry (art. 33) in the SII UCFE, or for return (c). -/
  indicadoSIIOuRegresso : Bool
  /-- Has the means of subsistence defined by portaria (d). -/
  meiosSubsistencia : Bool
  documentoViagemValido : Bool
  seguroViagem : Bool
  menor : Bool
  /-- Accompanied during the stay by whoever has parental responsibility or is the accompanying adult's guardian (g). -/
  acompanhado : Bool
  autorizacaoParental : Bool
  /-- Has a transport ticket that ensures return (n.º 2). -/
  tituloTransporte : Bool
  /-- The visa is for seasonal work (n.º 2). -/
  trabalhoSazonal : Bool
  /-- Maximum penalty, in months, of the crime of which the applicant was convicted, if any (n.º 3). -/
  penaMaximaMeses : Option Nat
  /-- Danger or threat to public order, national security or defence, or public health (n.º 4). -/
  perigoOuAmeaca : Bool
  /-- Entered or stayed in national territory illegally (n.º 10). -/
  entradaOuPermanenciaIlegal : Bool
  /-- The condition of art. 144 n.º 1 (removal measure with entry ban) is met (n.º 10). -/
  disposto144 : Bool

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 1 a) to g) (vigor 2026-09-11). The conditions a) to g) that a third-country
national must meet to be granted a residence, temporary-stay, short-stay or job-search visa. A minor must have parental
authorization when not accompanied. -/
def condicoes52n1 (p : Requerente52) : Bool :=
  !p.afastadoEmInterdicao && !p.indicadoSISRegresso && !p.indicadoSIIOuRegresso && p.meiosSubsistencia &&
  p.documentoViagemValido && p.seguroViagem && (!(p.menor && !p.acompanhado) || p.autorizacaoParental)

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 2 (vigor 2026-09-11). A transport ticket ensuring return is required for
temporary-stay, job-search and short-stay visas, except short-stay visas for seasonal work and temporary-stay visas
for the same purpose. -/
def exigeTituloTransporte52 (p : Requerente52) : Bool :=
  (p.tipo == .estadaTemporaria || p.tipo == .procuraTrabalho || p.tipo == .curtaDuracao) &&
  !(p.trabalhoSazonal && (p.tipo == .curtaDuracao || p.tipo == .estadaTemporaria))

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 2 (vigor 2026-09-11). The transport-ticket requirement is met. -/
def condicao52n2 (p : Requerente52) : Bool := !exigeTituloTransporte52 p || p.tituloTransporte

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 3 (vigor 2026-09-11). A residence or temporary-stay visa is refused to
someone convicted of a crime punishable in Portugal with deprivation of liberty of more than one year, even if the
sentence was not served or was suspended. -/
def recusa52n3 (p : Requerente52) : Bool :=
  (p.tipo == .residencia || p.tipo == .estadaTemporaria) &&
  (match p.penaMaximaMeses with | some m => decide (12 < m) | none => false)

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 4 (vigor 2026-09-11). A visa of any kind is refused to a danger or threat to
public order, national security or defence, or public health. -/
def recusa52n4 (p : Requerente52) : Bool := p.perigoOuAmeaca

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 10 (vigor 2026-09-11). A residence, job-search or temporary-stay visa is
refused to someone who entered or stayed illegally and meets the condition of art. 144 n.º 1. -/
def recusa52n10 (p : Requerente52) : Bool :=
  (p.tipo == .residencia || p.tipo == .procuraTrabalho || p.tipo == .estadaTemporaria) &&
  p.entradaOuPermanenciaIlegal && p.disposto144

/-- Source: Lei 23/2007 [corpo] art. 52 n.ºs 1 to 4 and 10 (vigor 2026-09-11). A visa can be granted: no ground of
refusal (n.ºs 3, 4, 10), the ticket requirement of n.º 2 is met, and the conditions of n.º 1 are met or a special regime
applies. -/
def concedivel52 (p : Requerente52) : Bool :=
  !(recusa52n3 p || recusa52n4 p || recusa52n10 p) && condicao52n2 p && (p.regimeEspecial || condicoes52n1 p)

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 5 (vigor 2026-09-11). When the refusal is based on b) or c) of n.º 1, the
applicant must be told that he can ask for correction of wrong data. -/
def deveInformarRetificacao52 (recusadoPorB recusadoPorC : Bool) : Bool := recusadoPorB || recusadoPorC

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 6 (vigor 2026-09-11). When the applicant is listed by another State party or
associated State, that State must be consulted beforehand (Regulation (EU) 2018/1861 art. 27 or 2018/1860 art. 9). -/
def consultaPreviaEstado52 (indicadoPorOutroEstado : Bool) : Bool := indicadoPorOutroEstado

/-- Categories of the mentions of art. 52 n.º 8 and art. 96 n.º 7. -/
inductive Categoria | investigador | estudanteSuperior | estudanteSecundario | estagiario | voluntario
  deriving DecidableEq

inductive Mencao | investigador | estudanteSuperior | estudanteSecundario | estagiario | voluntario
  | mobilidadeInvestigador
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 8 (vigor 2026-09-11). The mention in the "observações" of the visa sticker:
one of «investigador», «estudante de ensino superior», «estudante do ensino secundário», «estagiário», «voluntário». -/
def mencaoVinheta52 : Categoria → Mencao
  | .investigador => .investigador
  | .estudanteSuperior => .estudanteSuperior
  | .estudanteSecundario => .estudanteSecundario
  | .estagiario => .estagiario
  | .voluntario => .voluntario

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 11 (vigor 2026-09-11). The ban of art. 144 n.º 1 used for the refusal of n.º 10
is up to five years, and up to 7 years when there is a serious threat to public order, public security or national
security. -/
def maxInterdicaoAnos52 (ameacaGrave : Bool) : Nat := if ameacaGrave then 7 else 5

/-- Source: Lei 23/2007 [corpo] art. 52 n.º 11 (vigor 2026-09-11). The period is within the limit. -/
def interdicaoAdmissivel52 (anos : Nat) (ameacaGrave : Bool) : Bool := decide (anos ≤ maxInterdicaoAnos52 ameacaGrave)

/-- A visa application without any obstacle, as base for the examples. -/
def requerenteBase (t : TipoVisto) : Requerente52 :=
  { tipo := t, regimeEspecial := false, afastadoEmInterdicao := false, indicadoSISRegresso := false,
    indicadoSIIOuRegresso := false, meiosSubsistencia := true, documentoViagemValido := true, seguroViagem := true,
    menor := false, acompanhado := true, autorizacaoParental := false, tituloTransporte := true,
    trabalhoSazonal := false, penaMaximaMeses := none, perigoOuAmeaca := false,
    entradaOuPermanenciaIlegal := false, disposto144 := false }

/-- A refusal ground makes the visa not grantable, special regime or not. -/
theorem recusa_impede_concessao (p : Requerente52)
    (h : recusa52n3 p = true ∨ recusa52n4 p = true ∨ recusa52n10 p = true) : concedivel52 p = false := by
  unfold concedivel52
  rcases h with h | h | h <;> simp [h]

/-- Art. 52 n.º 3 does not reach short-stay or job-search visas: a short-stay applicant convicted of a crime with a
maximum penalty of 60 months is not refused by it, and the visa is grantable. -/
theorem recusa_n3_nao_cobre :
    recusa52n3 { requerenteBase .curtaDuracao with penaMaximaMeses := some 60 } = false ∧
    concedivel52 { requerenteBase .curtaDuracao with penaMaximaMeses := some 60 } = true := by decide

/-- The same conviction does refuse a residence visa. -/
theorem recusa_n3_residencia :
    concedivel52 { requerenteBase .residencia with penaMaximaMeses := some 13 } = false := by decide

/-- The limit of "mais de um ano" is a cliff at 13 months. -/
theorem recusa_n3_limite :
    recusa52n3 { requerenteBase .residencia with penaMaximaMeses := some 12 } = false ∧
    recusa52n3 { requerenteBase .residencia with penaMaximaMeses := some 13 } = true := by decide

/-- A seasonal short-stay or temporary-stay visa needs no return ticket; the job-search visa always does. -/
theorem sazonal_dispensa_titulo (p : Requerente52) (h : p.trabalhoSazonal = true)
    (ht : p.tipo = .curtaDuracao ∨ p.tipo = .estadaTemporaria) : exigeTituloTransporte52 p = false := by
  unfold exigeTituloTransporte52
  rcases ht with ht | ht <;> simp [h, ht]

theorem procura_trabalho_exige_titulo (p : Requerente52) (h : p.tipo = .procuraTrabalho) (hs : p.trabalhoSazonal = false) :
    exigeTituloTransporte52 p = true := by
  unfold exigeTituloTransporte52; simp [h, hs]

/-- An unaccompanied minor without authorization fails n.º 1 g); an accompanied one needs none. -/
theorem menor_sozinho_sem_autorizacao :
    condicoes52n1 { requerenteBase .curtaDuracao with menor := true, acompanhado := false } = false ∧
    condicoes52n1 { requerenteBase .curtaDuracao with menor := true, acompanhado := true } = true := by decide

/-- The ban period that may justify the refusal never goes beyond 7 years. -/
theorem interdicao_nunca_acima_de_7 (a : Nat) (g : Bool) : interdicaoAdmissivel52 a g = true → a ≤ 7 := by
  unfold interdicaoAdmissivel52 maxInterdicaoAnos52
  cases g <;> simp <;> omega

/-! ## Art. 53 — prior opinions -/

/-- Which of the two bodies must give a prior opinion. -/
structure Pareceres where
  aima : Bool
  ucfe : Bool
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 53 n.ºs 1, 2 and 11 (vigor 2023-10-29). Prior mandatory opinion: AIMA and UCFE for
residence and temporary-stay visas and for visas ordered for reasons of national interest, internal security or prevention
of illegal immigration; UCFE alone for the job-search visa; none for a residence visa for higher education when the
applicant is admitted to an institution in Portugal, unless the reasons of n.º 1 b) exist. -/
def pareceresExigidos53 (t : TipoVisto) (razoesN1b ensinoSuperiorAdmitido : Bool) : Pareceres :=
  if t == .residencia && ensinoSuperiorAdmitido && !razoesN1b then ⟨false, false⟩
  else
    let aima := t == .residencia || t == .estadaTemporaria || razoesN1b
    ⟨aima, aima || t == .procuraTrabalho⟩

/-- Source: Lei 23/2007 [corpo] art. 53 n.º 6 (vigor 2023-10-29). In urgent and duly justified cases the prior consultation
may be waived for residence visas for independent work and for temporary-stay visas. -/
def consultaDispensavel53 (t : TipoVisto) (urgenteJustificado atividadeIndependente : Bool) : Bool :=
  urgenteJustificado && ((t == .residencia && atividadeIndependente) || t == .estadaTemporaria)

/-- Source: Lei 23/2007 [corpo] art. 53 n.º 7 (vigor 2023-10-29). The Serviço de Informações de Segurança must be
consulted when the visa is ordered for reasons of national security or under the mechanisms of the common European
security policy. -/
def consultaSIS53 (razoesSegurancaNacional mecanismosPoliticaEuropeia : Bool) : Bool :=
  razoesSegurancaNacional || mecanismosPoliticaEuropeia

/-- A conviction in Portugal by final judgment: the length of the prison sentence in months and whether its execution was
suspended. -/
structure Condenacao where
  meses : Nat
  suspensa : Bool

/-- Source: Lei 23/2007 [corpo] art. 53 n.º 5 (vigor 2023-10-29). UCFE must give a negative opinion when the applicant was
convicted in Portugal by final judgment to prison of more than 1 year, even if not served, or suffered more than one
conviction to the same penalty, even if suspended. `suspensaConta`: the first limb includes suspended sentences. -/
def negativoUCFE53n5 (suspensaConta : Bool) (cs : List Condenacao) : Bool :=
  cs.any (fun c => decide (12 < c.meses) && (suspensaConta || !c.suspensa)) ||
  decide (2 ≤ (cs.filter (fun c => decide (12 < c.meses))).length)

/-- Source: Lei 23/2007 [corpo] art. 53 n.º 9 (vigor 2023-10-29). Deadline of the opinions: 7 days for short-stay visas,
20 days for the others. -/
def prazoParecer53 (t : TipoVisto) : Nat := if t == .curtaDuracao then 7 else 20

/-- Source: Lei 23/2007 [corpo] art. 53 n.º 9 (vigor 2023-10-29). The effective sense of an opinion: given the day (from the
request) on which it was issued and whether it is favourable, a late or absent opinion is favourable. -/
def parecerFavoravel53 (t : TipoVisto) : Option (Nat × Bool) → Bool
  | some (dia, fav) => if dia ≤ prazoParecer53 t then fav else true
  | none => true

/-- Source: Lei 23/2007 [corpo] art. 53 n.º 9 (vigor 2023-10-29). The visa is blocked by a binding negative opinion of one
of the bodies whose opinion is required. -/
def vistoBloqueado53 (t : TipoVisto) (exig : Pareceres) (aima ucfe : Option (Nat × Bool)) : Bool :=
  (exig.aima && !parecerFavoravel53 t aima) || (exig.ucfe && !parecerFavoravel53 t ucfe)

theorem silencio_favoravel (t : TipoVisto) : parecerFavoravel53 t none = true := rfl

theorem parecer_tardio_ignorado (t : TipoVisto) (dia : Nat) (h : prazoParecer53 t < dia) (fav : Bool) :
    parecerFavoravel53 t (some (dia, fav)) = true := by
  unfold parecerFavoravel53; simp [Nat.not_le.mpr h]

theorem parecer_curta_duracao_mais_curto : prazoParecer53 .curtaDuracao < prazoParecer53 .residencia := by decide

/-- With no opinion required nothing blocks, whatever was issued. -/
theorem sem_parecer_exigido_nao_bloqueia (t : TipoVisto) (a u : Option (Nat × Bool)) :
    vistoBloqueado53 t ⟨false, false⟩ a u = false := by simp [vistoBloqueado53]

/-- The higher-education exemption does not cover reasons of national interest (n.º 11 "sem prejuízo da alínea b)"). -/
theorem n11_nao_cobre_razoes (t : TipoVisto) :
    pareceresExigidos53 t true true ≠ ⟨false, false⟩ := by
  cases t <;> simp [pareceresExigidos53]

theorem n11_dispensa :
    pareceresExigidos53 .residencia false true = ⟨false, false⟩ := by decide

/-- If suspended sentences are counted by the first limb, the second limb of n.º 5 adds nothing. -/
theorem n5_suspensa_redundante (cs : List Condenacao)
    (h : 2 ≤ (cs.filter (fun c => decide (12 < c.meses))).length) :
    cs.any (fun c => decide (12 < c.meses) && (true || !c.suspensa)) = true := by
  induction cs with
  | nil => simp at h
  | cons c t ih =>
    by_cases hc : 12 < c.meses
    · simp [hc]
    · simp only [List.filter_cons, hc, decide_false, Bool.false_eq_true, if_false] at h
      simp only [List.any_cons, hc, decide_false, Bool.false_and, Bool.false_or]
      exact ih h

/-- If only effective sentences count in the first limb, two suspended sentences of 2 years are caught by the second limb
alone, and one is not. -/
theorem n5_leituras_divergem :
    negativoUCFE53n5 false [⟨24, true⟩, ⟨24, true⟩] = true ∧
    negativoUCFE53n5 false [⟨24, true⟩] = false ∧
    negativoUCFE53n5 true [⟨24, true⟩] = true := by decide

/-! ## Art. 54 — temporary-stay visa -/

inductive Finalidade54
  | tratamentoMedico | transferenciaOMC | independente | investigacaoDocenciaAltaQualificacao | desportivaAmadora
  | excecionalMaisDeTresMeses | acompanharTratamento | acompanharVistoEstada | trabalhoRemoto | sazonalMais90Dias
  | cursoEnsinoOuFormacao
  deriving DecidableEq

structure Estada54 where
  finalidade : Finalidade54
  inicio : Date
  fim : Date
  /-- The condition of the purpose itself is met (recognised health establishment, certification by the federation and
  responsibility of the club, illness of the relative, relative's visa not for seasonal work, nationality of a WTO State). -/
  condicaoDaFinalidade : Bool
  /-- Case "excecional" duly reasoned (f). -/
  excecionalFundamentado : Bool
  /-- For purpose i): the employment link or provision of services is shown (n.º 4). -/
  vinculoDemonstrado : Bool

/-- Source: Lei 23/2007 [corpo] art. 54 n.º 1 (vigor 2022-08-26). The stay must be shorter than one year; purpose f)
speaks of "igual ou inferior a um ano". `especialPrevalece`: f) is read as an exception to the head. -/
def duracaoOk54 (especialPrevalece : Bool) (e : Estada54) : Bool :=
  if especialPrevalece && e.finalidade == .excecionalMaisDeTresMeses then decide (e.fim ≤ addMonths e.inicio 12)
  else decide (e.fim < addMonths e.inicio 12)

/-- Source: Lei 23/2007 [corpo] art. 54 n.º 1 and n.º 4 (vigor 2022-08-26). The purpose is one of a) to k), with the
extra requirements of the text: f) more than three months and exceptional, duly reasoned case; j) more than 90 days;
i) shown employment link or provision of services (n.º 4). -/
def finalidadeOk54 (e : Estada54) : Bool :=
  match e.finalidade with
  | .excecionalMaisDeTresMeses =>
      e.condicaoDaFinalidade && e.excecionalFundamentado && decide (addMonths e.inicio 3 < e.fim)
  | .sazonalMais90Dias => e.condicaoDaFinalidade && decide (addDays e.inicio 90 < e.fim)
  | .trabalhoRemoto => e.condicaoDaFinalidade && e.vinculoDemonstrado
  | _ => e.condicaoDaFinalidade

/-- Source: Lei 23/2007 [corpo] art. 54 n.º 1 (vigor 2022-08-26). The temporary-stay visa may be granted for the stay. -/
def admissivel54 (especialPrevalece : Bool) (e : Estada54) : Bool :=
  finalidadeOk54 e && duracaoOk54 especialPrevalece e

/-- Source: Lei 23/2007 [corpo] art. 54 n.º 2 (vigor 2022-08-26). Unless a special provision says otherwise the visa is valid
for the duration of the stay (until `fim`) and for multiple entries. -/
def validadeVisto54 (e : Estada54) : Date := e.fim

def multiplasEntradas54 (disposicaoEspecialRestringe : Bool) : Bool := !disposicaoEspecialRestringe

/-- Source: Lei 23/2007 [corpo] art. 54 n.º 3 (vigor 2022-08-26). The decision on the request is due within 30 days from the
filing of the complete request ("instrução"). -/
def limiteDecisao54 (instrucao : Date) : Date := fimPrazoDias instrucao 30

def decisaoEmPrazo54 (instrucao decisao : Date) : Bool := decide (decisao ≤ limiteDecisao54 instrucao)

/-- A stay of exactly one year for study, which is the case where the head and f) differ. -/
def estudoUmAno : Estada54 :=
  { finalidade := .excecionalMaisDeTresMeses, inicio := ⟨2025, 1, 1⟩, fim := ⟨2026, 1, 1⟩,
    condicaoDaFinalidade := true, excecionalFundamentado := true, vinculoDemonstrado := false }

/-- Finding: a one-year stay for study is admissible under f) and not under the head. -/
theorem um_ano_exato_divergem :
    admissivel54 true estudoUmAno = true ∧ admissivel54 false estudoUmAno = false := by decide

/-- The two readings of art. 54 n.º 1 differ only for purpose f) and only when the stay lasts exactly one year. -/
theorem leituras_54_so_divergem_em_um_ano (e : Estada54) :
    (duracaoOk54 true e = true ∧ duracaoOk54 false e = false) →
      e.finalidade = .excecionalMaisDeTresMeses ∧ (addMonths e.inicio 12).key = e.fim.key := by
  intro ⟨h1, h2⟩
  unfold duracaoOk54 at h1 h2
  by_cases hf : e.finalidade = .excecionalMaisDeTresMeses
  · refine ⟨hf, ?_⟩
    simp [hf] at h1 h2
    have a : e.fim.key ≤ (addMonths e.inicio 12).key := h1
    have b : ¬ e.fim.key < (addMonths e.inicio 12).key := h2
    omega
  · simp [hf] at h1 h2
    simp_all

/-- In the cases other than f) the readings coincide. -/
theorem leituras_54_iguais_fora_de_f (e : Estada54) (h : e.finalidade ≠ .excecionalMaisDeTresMeses) :
    duracaoOk54 true e = duracaoOk54 false e := by
  unfold duracaoOk54
  have : (e.finalidade == .excecionalMaisDeTresMeses) = false := by simpa using h
  simp [this]

/-! ## Art. 55 — transfer of workers -/

/-- Categories of art. 55 b). -/
inductive Categoria55 | quadroSuperior | conhecimentosEspecificos | formacao

structure Transferencia55 where
  /-- National of a State party to the WTO. -/
  nacionalEstadoOMC : Bool
  /-- Between establishments of one company or group (a). -/
  mesmaEmpresaOuGrupo : Bool
  /-- The Portuguese establishment provides services equivalent to those of the one of origin (a). -/
  servicosEquivalentes : Bool
  /-- Partner or employee of the establishment in another WTO State, for how many months (b). -/
  mesesVinculo : Nat
  /-- The category of b) i) to iii), if any. -/
  categoria : Option Categoria55

/-- Source: Lei 23/2007 [corpo] art. 55 (vigor 1900-01-01). The temporary-stay visa for the transfer of WTO nationals
depends on: transfer within a company or group with equivalent services; at least one year (12 months) of link to the
establishment abroad; and one of the three categories. -/
def condicoes55 (t : Transferencia55) : Bool :=
  t.nacionalEstadoOMC && t.mesmaEmpresaOuGrupo && t.servicosEquivalentes && decide (12 ≤ t.mesesVinculo) &&
  t.categoria.isSome

/-! ## Art. 56-A — refusal of the seasonal-work visa -/

structure Sazonal56A where
  /-- The conditions of the previous article (art. 56 n.º 1) are met. -/
  condicoesDeConcessao : Bool
  documentosFraudulentos : Bool
  /-- A sanction was applied to the employer under arts. 56-F, 185-A or 198-A. -/
  sancaoAoEmpregador : Bool
  /-- The applicant did not comply with obligations of an earlier admission as seasonal worker. -/
  incumpriuAdmissaoAnterior : Bool
  /-- Date on which the employer abolished a permanent post to create the vacancy, if it did. -/
  supressaoPostoPermanente : Option Date
  dataPedido : Date
  /-- The employer has no economic activity, or its company is dissolved or insolvent. -/
  empregadorInativoOuInsolvente : Bool

/-- Source: Lei 23/2007 [corpo] art. 56-A n.º 1 e) (vigor 2017-11-26). The employer abolished a permanent post during the 12
months immediately before the request. -/
def supressaoNos12Meses56A (p : Sazonal56A) : Bool :=
  match p.supressaoPostoPermanente with
  | some s => decide (s ≤ p.dataPedido) && decide (p.dataPedido ≤ addMonths s 12)
  | none => false

/-- Source: Lei 23/2007 [corpo] art. 56-A n.º 1 a) to f) (vigor 2017-11-26). The request for a seasonal-work temporary-stay
visa is refused if any of the six grounds is met. N.º 2 (proportionality, circumstances of the case) is a limit on the
decision and not modelled. -/
def indeferido56A (p : Sazonal56A) : Bool :=
  !p.condicoesDeConcessao || p.documentosFraudulentos || p.sancaoAoEmpregador || p.incumpriuAdmissaoAnterior ||
  supressaoNos12Meses56A p || p.empregadorInativoOuInsolvente

/-- The refusal is exactly the absence of all six conditions. -/
theorem indeferido56A_iff (p : Sazonal56A) :
    indeferido56A p = false ↔ (p.condicoesDeConcessao = true ∧ p.documentosFraudulentos = false ∧
      p.sancaoAoEmpregador = false ∧ p.incumpriuAdmissaoAnterior = false ∧ supressaoNos12Meses56A p = false ∧
      p.empregadorInativoOuInsolvente = false) := by
  unfold indeferido56A
  cases p.condicoesDeConcessao <;> cases p.documentosFraudulentos <;> cases p.sancaoAoEmpregador <;>
    cases p.incumpriuAdmissaoAnterior <;> cases supressaoNos12Meses56A p <;> cases p.empregadorInativoOuInsolvente <;>
    simp

/-- A request with no ground of refusal except possibly e). -/
def sazonalBase (s : Option Date) (d : Date) : Sazonal56A :=
  ⟨true, false, false, false, s, d, false⟩

/-- Boundary of e): a post abolished 12 months to the day before is still caught, one day earlier is not. -/
theorem supressao_limite :
    supressaoNos12Meses56A (sazonalBase (some ⟨2025, 3, 10⟩) ⟨2026, 3, 10⟩) = true ∧
    supressaoNos12Meses56A (sazonalBase (some ⟨2025, 3, 10⟩) ⟨2026, 3, 11⟩) = false := by decide

/-! ## Art. 56-C — procedure -/

/-- Source: Lei 23/2007 [corpo] art. 56-C n.º 5 (vigor 2017-11-26). The additional information or documents must be supplied
within 10 days of the request; while it is pending the analysis is suspended. -/
def suprimentoEmPrazo56C (dias : Nat) : Bool := decide (dias ≤ 10)

/-- Source: Lei 23/2007 [corpo] art. 56-C n.º 7 (vigor 2017-11-26). Simplified procedure for someone admitted for seasonal
work at least once in the last five years who complied with the law on entry and stay. -/
def procedimentoSimplificado56C (ultimaAdmissao : Option Date) (pedido : Date) (cumpriu : Bool) : Bool :=
  match ultimaAdmissao with
  | some d => decide (d ≤ pedido) && decide (pedido ≤ addMonths d 60) && cumpriu
  | none => false

/-- Source: Lei 23/2007 [corpo] art. 56-C n.ºs 6 and 7 (vigor 2017-11-26). The decision period: 30 days from the filing; for
the simplified procedure, priority and at most 15 days. -/
def prazoDecisao56C (simplificado : Bool) : Nat := if simplificado then 15 else 30

/-- Source: Lei 23/2007 [corpo] art. 56-C n.º 6 (vigor 2017-11-26). Last day of the decision, counting from the filing and
adding the days of suspension of n.º 5. -/
def limiteDecisao56C (pedido : Date) (simplificado : Bool) (diasSuspensao : Nat) : Date :=
  fimPrazoDias pedido (prazoDecisao56C simplificado + diasSuspensao)

/-- Content of the written notification of a refusal. -/
structure Notificacao where
  escrita : Bool
  fundamentos : Bool
  direitoImpugnacao : Bool
  tribunalCompetente : Bool
  prazoImpugnacao : Bool

/-- Source: Lei 23/2007 [corpo] art. 56-C n.º 8 (vigor 2017-11-26). Refusal of a short-stay or seasonal temporary-stay visa, or
of the extension of stay: written, with grounds, right to judicial challenge, competent court and time limit. -/
def notificacao56Cn8 (n : Notificacao) : Bool :=
  n.escrita && n.fundamentos && n.direitoImpugnacao && n.tribunalCompetente && n.prazoImpugnacao

/-- Source: Lei 23/2007 [corpo] art. 56-C n.º 9 (vigor 2017-11-26). Cancellation under art. 56-B: written, with grounds, right
to judicial challenge and time limit (the court is not mentioned). -/
def notificacao56Cn9 (n : Notificacao) : Bool :=
  n.escrita && n.fundamentos && n.direitoImpugnacao && n.prazoImpugnacao

theorem notificacao_n8_basta_para_n9 (n : Notificacao) : notificacao56Cn8 n = true → notificacao56Cn9 n = true := by
  unfold notificacao56Cn8 notificacao56Cn9
  simp only [Bool.and_eq_true]
  intro ⟨⟨⟨⟨a, b⟩, c⟩, _⟩, e⟩
  exact ⟨⟨⟨a, b⟩, c⟩, e⟩

theorem simplificado_mais_curto : prazoDecisao56C true < prazoDecisao56C false := by decide

/-- Thirty days from 31 January 2025 end on 2 March 2025. -/
example : limiteDecisao56C ⟨2025, 1, 31⟩ false 0 = ⟨2025, 3, 2⟩ := by decide

/-! ## Art. 56-D — rent for housing -/

/-- Source: Lei 23/2007 [corpo] art. 56-D n.º 3 (vigor 2022-08-26). Housing supplied to the seasonal worker, for payment or
free, must meet the health and safety rules and be the object of a written contract or contract clauses stating the
conditions. -/
def alojamentoRegular56D (normasSalubridadeSeguranca contratoEscritoOuClausulas : Bool) : Bool :=
  normasSalubridadeSeguranca && contratoEscritoOuClausulas

/-- Source: Lei 23/2007 [corpo] art. 56-D n.º 4 (vigor 2022-08-26). The rent charged by the employer may not be deducted
automatically from the pay, may not exceed 20 % of it, and must be proportional to pay and housing conditions
(`proporcional` is a judgment). Amounts in cents. -/
def rendaAdmissivel56D (renda remuneracao : Cents) (deduzidaAutomaticamente proporcional : Bool) : Bool :=
  proporcional && !deduzidaAutomaticamente && decide (0 ≤ renda) && decide (100 * renda ≤ 20 * remuneracao)

/-- With no pay no rent can be charged. -/
theorem sem_remuneracao_sem_renda (renda : Int) (d p : Bool) :
    rendaAdmissivel56D renda 0 d p = true → renda ≤ 0 := by
  unfold rendaAdmissivel56D
  intro h
  simp at h
  have h2 : (100 : Int) * renda ≤ 0 := by simpa using h.2
  omega

/-- The cap is exactly one fifth: a rent of 20 % is admissible, one cent more is not (pay of 1 000 €, in cents). -/
theorem renda_limite :
    rendaAdmissivel56D 20000 100000 false true = true ∧ rendaAdmissivel56D 20001 100000 false true = false := by decide

/-! ## Arts. 56-G and 97-C — statistics -/

/-- Source: Lei 23/2007 [corpo] art. 56-G n.º 2 (vigor 2023-10-29). The statistics on seasonal-worker visas, for a calendar
year, are sent to the Commission within six months from the end of that year. -/
def limiteTransmissao56G (ano : Nat) : Date := addMonths ⟨ano, 12, 31⟩ 6

/-- Source: Lei 23/2007 [corpo] art. 97-C n.º 2 (vigor 2017-11-26). The statistics on residence permits under the section, for
a calendar year, are sent to the Commission within six months from the end of that year. -/
def limiteTransmissao97C (ano : Nat) : Date := addMonths ⟨ano, 12, 31⟩ 6

/-- The deadline is 30 June of the following year, for every year. -/
theorem limite_transmissao_30_junho (ano : Nat) :
    limiteTransmissao56G ano = ⟨ano + 1, 6, 30⟩ ∧ limiteTransmissao97C ano = ⟨ano + 1, 6, 30⟩ := by
  constructor <;> simp [limiteTransmissao56G, limiteTransmissao97C, addMonths, Date.daysInMonth]

/-! ## Art. 57 — temporary stay for research or high qualification -/

structure Pedido57 where
  inicio : Date
  fim : Date
  /-- Admitted to collaborate in a research centre recognised by the ministry (a). -/
  admitidoCentroReconhecido : Bool
  /-- Promise or contract of work, proposal or contract for services, or research grant (a). -/
  instrumentoDoCentro : Bool
  /-- Promise or contract of work, written proposal or contract for services for teaching in higher education or highly
  qualified activity (b). -/
  ofertaDocenteOuAltaQualificacao : Bool

/-- Source: Lei 23/2007 [corpo] art. 57 (vigor 1900-01-01). The temporary-stay visa for research, higher-education teaching or
a highly qualified activity, for less than one year, if a) admitted to a recognised research centre with one of the
instruments, or b) has an offer for teaching or highly qualified activity in Portugal. -/
def condicoes57 (p : Pedido57) : Bool :=
  decide (p.fim < addMonths p.inicio 12) &&
  ((p.admitidoCentroReconhecido && p.instrumentoDoCentro) || p.ofertaDocenteOuAltaQualificacao)

/-! ## Art. 61 — residence visa for teaching, high qualification or culture -/

structure Pedido61 where
  /-- The activity is teaching in an educational or training institution, a highly qualified activity or a cultural one. -/
  atividadeAbrangida : Bool
  /-- The conditions of art. 52 are met. -/
  condicoesArt52 : Bool
  contratoOuPromessaOuPrestacao : Bool
  cartaConviteEnsino : Bool
  termoResponsabilidadeEmpresaCertificada : Bool
  cartaConviteAtividadeCulturalReconhecida : Bool
  cartaConviteCentroInvestigacao : Bool

/-- Source: Lei 23/2007 [corpo] art. 61 n.º 1 (vigor 2023-10-29). The residence visa is granted if the conditions of art. 52 are met
and the applicant has one of: a) contract, promise or service contract; b) invitation from an educational or training
institution; c) statement of responsibility of a certified company; d) invitation of a cultural body; e) invitation of a
research centre. -/
def concedido61 (p : Pedido61) : Bool :=
  p.atividadeAbrangida && p.condicoesArt52 &&
  (p.contratoOuPromessaOuPrestacao || p.cartaConviteEnsino || p.termoResponsabilidadeEmpresaCertificada ||
   p.cartaConviteAtividadeCulturalReconhecida || p.cartaConviteCentroInvestigacao)

/-- Source: Lei 23/2007 [corpo] art. 61 n.º 3 (vigor 2023-10-29). The decision on the visa is due within 30 days. -/
def limiteDecisao61 (pedido : Date) : Date := fimPrazoDias pedido 30

/-- Source: Lei 23/2007 [corpo] art. 61 n.º 4 (vigor 2023-10-29). The regime of art. 59 does not apply to nationals covered by
art. 61. -/
def aplicaArt59 (abrangidoArt61 : Bool) : Bool := !abrangidoArt61

/-! ## Art. 65 — visa after family reunification -/

/-- Source: Lei 23/2007 [corpo] art. 65 n.º 3 (vigor 2023-10-29). The residence visa is issued within 10 days after the request is
filed at the consular post. -/
def limiteEmissao65 (pedidoNoPosto : Date) : Date := fimPrazoDias pedidoNoPosto 10

/-- Source: Lei 23/2007 [corpo] art. 65 n.º 2 (vigor 2023-10-29). The consular post may not ask for documents already in
the file sent by AIMA; it only checks the identity of the family members. -/
def postoPodePedirDocumento65 (jaConstaDoProcesso : Bool) : Bool := !jaConstaDoProcesso

/-! ## Art. 70 — cancellation of visas -/

structure Situacao70 where
  naoSatisfazCondicoes : Bool
  /-- Issued on false declarations, fraud, or reasons different from those of entry. -/
  falsasDeclaracoesOuFraude : Bool
  medidaAfastamento : Bool
  indicadoRecusaSII : Bool
  indicadoSISRegressoOuRecusa : Bool
  /-- Danger or serious threat through involvement in terrorism. -/
  perigoTerrorismo : Bool
  /-- Days outside the country during the validity of the visa. -/
  diasAusencia : Nat
  ausenciaComRazoesAtendiveis : Bool
  /-- It is a residence or temporary-stay visa. -/
  vistoResidenciaOuEstada : Bool

/-- Source: Lei 23/2007 [corpo] art. 70 n.º 1 and n.º 3 (vigor 2023-10-29). A visa (and an extension of stay, n.º 3) may be
cancelled when its holder does not meet the conditions of the grant, when it was obtained by false declarations, fraud or
other reasons, when he is subject to a removal measure or listed in SII UCFE or SIS, or when he is a danger linked to
terrorism. -/
def podeCancelar70n1 (s : Situacao70) : Bool :=
  s.naoSatisfazCondicoes || s.falsasDeclaracoesOuFraude || s.medidaAfastamento || s.indicadoRecusaSII ||
  s.indicadoSISRegressoOuRecusa || s.perigoTerrorismo

/-- Source: Lei 23/2007 [corpo] art. 70 n.º 2 (vigor 2023-10-29). Residence and temporary-stay visas may also be cancelled
when the holder is away from the country for 60 days during the validity without reasons the authority accepts. -/
def podeCancelar70n2 (s : Situacao70) : Bool :=
  s.vistoResidenciaOuEstada && decide (60 ≤ s.diasAusencia) && !s.ausenciaComRazoesAtendiveis

/-- Source: Lei 23/2007 [corpo] art. 70 n.º 4 (vigor 2023-10-29). The residence visa is cancelled (not "may be") when the
application for a residence permit is refused. -/
def deveCancelar70n4 (vistoResidencia autorizacaoIndeferida : Bool) : Bool := vistoResidencia && autorizacaoIndeferida

/-- Source: Lei 23/2007 [corpo] art. 70 n.ºs 1 and 2 (vigor 2023-10-29). The visa may be cancelled under n.º 1 or n.º 2. -/
def podeCancelar70 (s : Situacao70) : Bool := podeCancelar70n1 s || podeCancelar70n2 s

/-- The absence ground is a cliff at 60 days. -/
theorem ausencia_limite (s : Situacao70) (h1 : s.vistoResidenciaOuEstada = true) (h2 : s.ausenciaComRazoesAtendiveis = false) :
    podeCancelar70n2 s = true ↔ 60 ≤ s.diasAusencia := by
  unfold podeCancelar70n2; simp [h1, h2]

/-- Absence is not a ground for a visa that is neither residence nor temporary stay. -/
theorem ausencia_so_residencia_estada (s : Situacao70) (h : s.vistoResidenciaOuEstada = false) :
    podeCancelar70n2 s = false := by
  unfold podeCancelar70n2; simp [h]

/-! ## Art. 76 — permanent residence -/

/-- Source: Lei 23/2007 [corpo] art. 76 n.ºs 1 and 2 (vigor 2023-10-29). A permanent residence permit has no limit of validity;
the title is valid for five years from issue (or renewal). -/
def validadeTitulo76 (emissao : Date) : Date := addMonths emissao 60

/-- Source: Lei 23/2007 [corpo] art. 76 n.º 2 (vigor 2023-10-29). The title must be renewed every five years, or whenever the
identification data on it change. -/
def renovacaoDevida76 (emissao hoje : Date) (alteracaoIdentificacao : Bool) : Bool :=
  alteracaoIdentificacao || decide (validadeTitulo76 emissao ≤ hoje)

/-- Source: Lei 23/2007 [corpo] art. 76 n.º 3 (vigor 2023-10-29). The renewal requires no document already in the electronic
workflow of AIMA. -/
def documentoExigidoNaRenovacao76 (jaNoFluxoEletronico : Bool) : Bool := !jaNoFluxoEletronico

/-! ## Art. 79 — renewal in special cases -/

/-- Source: Lei 23/2007 [corpo] art. 79 n.º 1 (vigor 1900-01-01). The residence permit of a foreigner serving a prison sentence
can be renewed only if his expulsion has not been decreed. -/
def renovavelEmCumprimentoDePena79 (expulsaoDecretada : Bool) : Bool := !expulsaoDecretada

/-- Source: Lei 23/2007 [corpo] art. 79 n.º 2 (vigor 1900-01-01). No administrative offence procedure for a lapsed permit if the
renewal is requested up to 30 days after release. -/
def semContraordenacao79 (libertacao pedido : Date) : Bool := decide (pedido ≤ fimPrazoDias libertacao 30)

/-! ## Art. 81 — application and refusal -/

inductive Quem81 | interessado | representanteLegal | empregador | outro
  deriving DecidableEq

/-- Source: Lei 23/2007 [corpo] art. 81 n.º 1 (vigor 2026-09-11). The application for a residence permit may be made by the
person concerned, the legal representative or the employer. -/
def legitimoRequerente81 : Quem81 → Bool
  | .outro => false
  | _ => true

/-- Source: Lei 23/2007 [corpo] art. 81 n.º 2 (vigor 2026-09-11). The request may include the minors in the applicant's care. -/
def extensivoAMenor81 (menor aCargo : Bool) : Bool := menor && aCargo

/-- Source: Lei 23/2007 [corpo] art. 81 n.º 3 (vigor 2026-09-11). The application for a permit or a renewal is refused when a) there is
an SIS entry banning entry and stay; b) the applicant was convicted in Portugal (final judgment, prison of more than 1 year
even if not served, or more than one conviction to the same penalty even if suspended); c) the UCFE information under
art. 82 n.º 2 b) finds reasons of internal security, public order or prevention of illegal immigration. `leitura` as in
art. 53 n.º 5. -/
def indeferido81n3 (leitura : Bool) (sisProibicao : Bool) (cs : List Condenacao) (ucfeRazoes : Bool) : Bool :=
  sisProibicao || negativoUCFE53n5 leitura cs || ucfeRazoes

/-- Source: Lei 23/2007 [corpo] art. 81 n.º 4 (vigor 2026-09-11). While the application is pending, for a reason not attributable to
the applicant, the holder of a residence visa may work. -/
def podeTrabalharEmPendencia81 (titularVistoResidencia causaImputavelAoRequerente : Bool) : Bool :=
  titularVistoResidencia && !causaImputavelAoRequerente

/-- Source: Lei 23/2007 [corpo] art. 81 n.º 5 (vigor 2026-09-11). An applicant for a residence permit may ask at the same time for
family reunification. -/
def reagrupamentoSimultaneo81 : Bool := true

/-- The refusal under n.º 3 b) is the same rule as the negative opinion of art. 53 n.º 5. -/
theorem indeferido81_condenacao (l : Bool) (cs : List Condenacao) :
    indeferido81n3 l false cs false = negativoUCFE53n5 l cs := by
  simp [indeferido81n3]

/-! ## Art. 86 — register of residents -/

/-- Source: Lei 23/2007 [corpo] art. 86 (vigor 2023-10-29). Residents must report a change of marital status or address to AIMA
within 60 days of the change. -/
def limiteComunicacao86 (ocorrencia : Date) : Date := fimPrazoDias ocorrencia 60

def comunicacaoEmPrazo86 (ocorrencia comunicacao : Date) : Bool := decide (comunicacao ≤ limiteComunicacao86 ocorrencia)

/-! ## Art. 88 — residence for subordinate work -/

/-- Source: Lei 23/2007 [corpo] art. 88 n.º 1 (vigor 2026-09-11). Besides the general requirements of art. 77, a residence permit
for subordinate work is granted only to those with an employment contract made according to law and registered with social
security. -/
def concedida88n1 (requisitosGerais77 contratoValido inscritoSegurancaSocial : Bool) : Bool :=
  requisitosGerais77 && contratoValido && inscritoSegurancaSocial

/-- Source: Lei 23/2007 [corpo] art. 88 n.º 5 (vigor 2026-09-11). The holder of a permit for subordinate work may do independent
work, by replacing the residence title; art. 89 applies with the necessary changes. -/
def podeExercerIndependente88 (substituiuTitulo requisitosArt89 : Bool) : Bool := substituiuTitulo && requisitosArt89

/-- Source: Lei 23/2007 [corpo] art. 88 n.º 7 (vigor 2026-09-11). After the employment relation is formed within the 180 days
(120 plus a 60-day extension) of art. 57-A n.º 1 c), a residence permit may be asked on the date scheduled in the visa if the
general conditions of art. 77 are met. -/
def podeRequerer88n7 (inicioVisto relacaoFormalizada : Date) (condicoesGerais77 : Bool) : Bool :=
  decide (relacaoFormalizada ≤ fimPrazoDias inicioVisto 180) && condicoesGerais77

/-- Source: Lei 23/2007 [corpo] art. 88 n.º 8 (vigor 2026-09-11). The holder may change employer by notice to AIMA; no new title
is issued. -/
def mudancaEmpregadorValida88 (comunicouAIMA : Bool) : Bool := comunicouAIMA

/-! ## Art. 93 — trainees -/

/-- Source: Lei 23/2007 [corpo] art. 93 n.º 1 (vigor 2026-09-11). A trainee with a residence visa under art. 62 who meets the general
conditions of art. 77 gets a residence permit if covered by the national health service or health insurance and meets art.
62 n.º 7. -/
def concedida93 (vistoArt62 condicoesGerais77 coberturaSaude cumpreArt62n7 : Bool) : Bool :=
  vistoArt62 && condicoesGerais77 && coberturaSaude && cumpreArt62n7

/-- Source: Lei 23/2007 [corpo] art. 93 n.º 2 (vigor 2026-09-11). Validity in months: two years for a long internship; otherwise
the duration of the programme plus three months if the programme is shorter than six months, and six months in the other
cases. -/
def validadeMeses93 (longa : Bool) (duracaoProgramaMeses : Nat) : Nat :=
  if longa then 24 else if duracaoProgramaMeses < 6 then duracaoProgramaMeses + 3 else 6

/-- Source: Lei 23/2007 [corpo] art. 93 n.º 2 (vigor 2026-09-11). A permit for a long internship may be renewed once, for the rest
of the programme (months beyond the first 24). -/
def renovacaoMeses93 (longa jaRenovada : Bool) (duracaoProgramaMeses : Nat) : Option Nat :=
  if longa && !jaRenovada then some (duracaoProgramaMeses - 24) else none

/-- Under the reading used, a non-long internship of 8 months gets a permit of 6 months. -/
theorem validade93_curta_pode_nao_cobrir : validadeMeses93 false 8 < 8 := by decide

theorem validade93_longa_renovacao_unica (d : Nat) : renovacaoMeses93 true true d = none := rfl

/-! ## Art. 96 — procedure -/

/-- Source: Lei 23/2007 [corpo] art. 96 n.º 4 (vigor 2026-09-11). Missing information or documents must be supplied within 10 days;
meanwhile the analysis is suspended. -/
def suprimentoEmPrazo96 (dias : Nat) : Bool := decide (dias ≤ 10)

/-- Source: Lei 23/2007 [corpo] art. 96 n.º 5 (vigor 2026-09-11). The decision is due in at most 90 days from the application, or 60 days
for a higher-education student or a researcher admitted by a recognised host. -/
def prazoDecisao96 (estudanteSuperior investigadorAdmitidoEntidadeReconhecida : Bool) : Nat :=
  if estudanteSuperior || investigadorAdmitidoEntidadeReconhecida then 60 else 90

/-- Source: Lei 23/2007 [corpo] art. 96 n.º 5 (vigor 2026-09-11). Last day for the decision, adding the days of suspension of n.º 4. -/
def limiteDecisao96 (pedido : Date) (estudanteSuperior investigador : Bool) (diasSuspensao : Nat) : Date :=
  fimPrazoDias pedido (prazoDecisao96 estudanteSuperior investigador + diasSuspensao)

/-- Source: Lei 23/2007 [corpo] art. 96 n.ºs 7 and 8 (vigor 2026-09-11). The mention on the residence title: the category of the
holder; for a researcher under an EU or multilateral programme with mobility measures, «mobilidade-investigador». -/
def mencaoTitulo96 (c : Categoria) (programaComMobilidade : Bool) : Mencao :=
  match c with
  | .investigador => if programaComMobilidade then .mobilidadeInvestigador else .investigador
  | .estudanteSuperior => .estudanteSuperior
  | .estudanteSecundario => .estudanteSecundario
  | .estagiario => .estagiario
  | .voluntario => .voluntario

theorem decisao96_estudante_mais_curta : prazoDecisao96 true false < prazoDecisao96 false false := by decide

/-! ## Art. 99 — family members -/

inductive Vinculo99
  | conjuge | filhoMenorOuIncapaz | menorAdotado | filhoMaiorEstudaEmPortugal | filhoMaiorEstudaTitularArt90A
  | ascendente1Grau | irmaoMenorSobTutela
  deriving DecidableEq

structure Familiar99 where
  vinculo : Vinculo99
  /-- Dependent on the couple or on one spouse (or on the resident, for ascendants). -/
  aCargo : Bool
  solteiro : Bool
  /-- Adoption or guardianship decision of the country of origin recognised by Portugal, and, for adoption, the law of that
  country gives the adoptee the same rights and duties as natural children. -/
  decisaoReconhecida : Bool

/-- Source: Lei 23/2007 [corpo] art. 99 n.º 1 (vigor 2025-10-23). Who is a member of the resident's family: a) spouse; b) minor or
incapable children dependent on the couple or one spouse; c) adopted minors (decision recognised); d) unmarried adult children
dependent and studying in Portugal; e) the same, studying anywhere, when the resident holds a permit under art. 90-A; f)
first-degree ascendants dependent; g) minor siblings under guardianship (decision recognised). -/
def membroFamilia99n1 (f : Familiar99) (titularArt90A : Bool) : Bool :=
  match f.vinculo with
  | .conjuge => true
  | .filhoMenorOuIncapaz => f.aCargo
  | .menorAdotado => f.decisaoReconhecida
  | .filhoMaiorEstudaEmPortugal => f.aCargo && f.solteiro
  | .filhoMaiorEstudaTitularArt90A => f.aCargo && f.solteiro && titularArt90A
  | .ascendente1Grau => f.aCargo
  | .irmaoMenorSobTutela => f.decisaoReconhecida

/-- Source: Lei 23/2007 [corpo] art. 99 n.º 3 (vigor 2025-10-23). For the holder of a permit for study, unpaid professional
internship or volunteering, only those in a) to c) of n.º 1 count (spouse, minor or incapable children, adopted minors). -/
def membroFamilia99n3 (f : Familiar99) (titularArt90A : Bool) : Bool :=
  membroFamilia99n1 f titularArt90A &&
  (f.vinculo == .conjuge || f.vinculo == .filhoMenorOuIncapaz || f.vinculo == .menorAdotado)

/-- Source: Lei 23/2007 [corpo] art. 99 n.º 5 (vigor 2025-10-23). An unaccompanied minor is a third-country national or stateless
person under 18 who entered the territory unaccompanied and not in the care of a responsible adult by law or custom, or who
was abandoned after entry. -/
def menorNaoAcompanhado99 (idadeAnos : Nat) (entrouSemAcompanhamento semAdultoResponsavel abandonadoAposEntrada : Bool) : Bool :=
  decide (idadeAnos < 18) && ((entrouSemAcompanhamento && semAdultoResponsavel) || abandonadoAposEntrada)

/-- Source: Lei 23/2007 [corpo] art. 99 n.º 2 (vigor 2025-10-23). For the reunification of an unaccompanied refugee minor, the
family also includes first-degree direct ascendants and, if there are none or they cannot be located, the legal guardian or
any other relative. -/
def membroFamiliaRefugiadoMenor99 (ascendente1GrauDireto : Bool) (semAscendentesOuNaoLocalizaveis tutorOuFamiliar : Bool) : Bool :=
  ascendente1GrauDireto || (semAscendentesOuNaoLocalizaveis && tutorOuFamiliar)

/-- Source: Lei 23/2007 [corpo] art. 99 n.º 4 (vigor 2025-10-23). Reunification with a child (minor or incapable) of only one of the
spouses depends on the other parent's authorization, or a decision of the competent authority entrusting the child to the
applicant. -/
def reagrupamentoFilhoDeUmDosConjuges99 (apenasFilhoDeUm autorizacaoOutroProgenitor decisaoConfiaFilho : Bool) : Bool :=
  !apenasFilhoDeUm || autorizacaoOutroProgenitor || decisaoConfiaFilho

/-- Source: Lei 23/2007 [corpo] art. 99 n.º 6 (vigor 2025-10-23). Reunification of a spouse or equivalent requires a valid marriage
or de facto union recognised under Portuguese law, and that both the applicant and the spouse be at least 18 at the date of
the request. -/
def reagrupamentoConjuge99 (uniaoValidaReconhecida : Bool) (idadeRequerente idadeConjuge : Nat) : Bool :=
  uniaoValidaReconhecida && decide (18 ≤ idadeRequerente) && decide (18 ≤ idadeConjuge)

/-- The family of n.º 3 is always within that of n.º 1. -/
theorem familia_n3_subconjunto (f : Familiar99) (t : Bool) : membroFamilia99n3 f t = true → membroFamilia99n1 f t = true := by
  unfold membroFamilia99n3
  simp only [Bool.and_eq_true]
  exact fun h => h.1

/-- Adult children, ascendants and siblings are never family of a student, trainee or volunteer. -/
theorem familia_n3_exclui (f : Familiar99) (t : Bool)
    (h : f.vinculo = .filhoMaiorEstudaEmPortugal ∨ f.vinculo = .filhoMaiorEstudaTitularArt90A ∨
         f.vinculo = .ascendente1Grau ∨ f.vinculo = .irmaoMenorSobTutela) :
    membroFamilia99n3 f t = false := by
  unfold membroFamilia99n3
  rcases h with h | h | h | h <;> simp [h]

/-- A spouse of 17 years is refused whatever the other conditions. -/
theorem conjuge_menor_de_18 (u : Bool) (a : Nat) : reagrupamentoConjuge99 u a 17 = false := by
  simp [reagrupamentoConjuge99]

/-! ## Art. 109 — victims of trafficking and of smuggling of migrants -/

structure Caso109 where
  /-- Is or was the victim of offences linked to trafficking in persons or aiding illegal immigration. -/
  vitima : Bool
  /-- Identified as victim of trafficking under special legislation. -/
  identificadaVitimaTrafico : Bool
  /-- The reflection period of art. 111 has ended. -/
  reflexaoTerminou : Bool
  /-- a) Prolonging the stay is needed, given the interest of the investigation and proceedings. -/
  necessarioProrrogar : Bool
  /-- b) Clear will to cooperate with the authorities. -/
  vontadeClaraColaborar : Bool
  /-- c) Cut the relations with the presumed perpetrators. -/
  rompeuRelacoes : Bool

/-- Source: Lei 23/2007 [corpo] art. 109 n.ºs 1 to 4 (vigor 2012-10-08). A residence permit is granted to the victim (even if he
entered illegally or does not meet the usual conditions): after the reflection period, if a), b) and c) hold (n.º 2);
before its end, if b) is clearly met (n.º 3; a) and c) are still required, see the header); for the victim identified as victim of
trafficking, after the period, without a) and b) (n.º 4). -/
def concedivel109 (c : Caso109) (criterioBInequivoco : Bool) : Bool :=
  c.vitima &&
  ((c.reflexaoTerminou && c.necessarioProrrogar && c.vontadeClaraColaborar && c.rompeuRelacoes) ||
   (!c.reflexaoTerminou && criterioBInequivoco && c.necessarioProrrogar && c.vontadeClaraColaborar && c.rompeuRelacoes) ||
   (c.identificadaVitimaTrafico && c.reflexaoTerminou && c.rompeuRelacoes))

/-- Source: Lei 23/2007 [corpo] art. 109 n.º 5 (vigor 2012-10-08). The permit is valid for one year (12 months) and is renewable for
equal periods if the conditions of n.º 2 are still met or, for a victim of trafficking, the need for protection remains. -/
def validadeMeses109 : Nat := 12

def renovavel109 (condicoesN2Mantem identificadaVitimaTrafico necessidadeProtecao : Bool) : Bool :=
  condicoesN2Mantem || (identificadaVitimaTrafico && necessidadeProtecao)

/-- The victim of trafficking needs no cooperation: after the reflection period only the break with the perpetrators counts. -/
theorem trafico_dispensa_colaboracao :
    concedivel109 { vitima := true, identificadaVitimaTrafico := true, reflexaoTerminou := true,
                    necessarioProrrogar := false, vontadeClaraColaborar := false, rompeuRelacoes := true } false = true := by
  decide

/-- Before the end of the period nothing is granted without the clear will to cooperate. -/
theorem antes_do_prazo_exige_colaboracao (c : Caso109) (h : c.reflexaoTerminou = false) (h2 : c.vontadeClaraColaborar = false) :
    concedivel109 c true = false := by
  unfold concedivel109
  simp [h, h2]

/-! ## Art. 111 — reflection period -/

/-- Source: Lei 23/2007 [corpo] art. 111 n.º 2 (vigor 2023-10-29). The reflection period lasts at least 30 and at most 60 days. -/
def duracaoReflexaoValida111 (dias : Nat) : Bool := decide (30 ≤ dias ∧ dias ≤ 60)

/-- Source: Lei 23/2007 [corpo] art. 111 n.º 2 (vigor 2023-10-29). The period counts from the moment the authorities ask for
the person's cooperation, the person declares the will to cooperate, or the person is flagged as victim of trafficking (day
numbers); the earliest that occurred is used. -/
def inicioReflexao111 (pedidoColaboracao manifestacaoVontade sinalizacao : Option Nat) : Option Nat :=
  [pedidoColaboracao, manifestacaoVontade, sinalizacao].foldl
    (fun acc o => match acc, o with
      | some a, some b => some (min a b)
      | none, o => o
      | acc, none => acc) none

/-- Source: Lei 23/2007 [corpo] art. 111 n.º 3 (vigor 2023-10-29). During the period no removal measure can be executed against the
person, who is entitled to the treatment of art. 112. `inicio` and `duracao` in days. -/
def emReflexao111 (inicio duracao hoje : Nat) : Bool := decide (inicio ≤ hoje) && decide (hoje ≤ inicio + duracao)

def podeExecutarAfastamento111 (inicio duracao hoje : Nat) : Bool := !emReflexao111 inicio duracao hoje

/-- Source: Lei 23/2007 [corpo] art. 111 n.º 4 (vigor 2023-10-29). The reflection period gives no right of residence under the
section. -/
def direitoResidenciaPeloPrazo111 : Bool := false

theorem reflexao_protege (i d h : Nat) (hi : i ≤ h) (hh : h ≤ i + d) : podeExecutarAfastamento111 i d h = false := by
  simp [podeExecutarAfastamento111, emReflexao111, hi, hh]

theorem reflexao_inicio_mais_cedo :
    inicioReflexao111 (some 10) (some 5) (some 8) = some 5 ∧ inicioReflexao111 none none (some 8) = some 8 ∧
    inicioReflexao111 none none none = none := by decide

/-! ## Art. 116 — long-term residents of another Member State -/

structure Residente116 where
  /-- Holds the long-term resident status in another Member State. -/
  ltrOutroEstado : Bool
  inicioPermanencia : Date
  fimPermanencia : Date
  subordinada : Bool
  independente : Bool
  estudoOuFormacao : Bool
  motivoAtendivel : Bool
  /-- Posted worker of a service provider in cross-border provision (n.º 2 a)). -/
  trabalhadorDestacado : Bool
  /-- Cross-border service provider (n.º 2 b)). -/
  prestadorTransfronteirico : Bool
  meiosSubsistencia : Bool
  alojamento : Bool
  /-- n.º 6: the conditions of art. 88 n.º 1 are met (for a)). -/
  condicoesArt88n1 : Bool
  /-- n.º 7: the conditions of art. 89 n.º 1 are met (for b)). -/
  condicoesArt89n1 : Bool
  /-- n.º 8: enrolment in recognised higher education, or admission to recognised vocational training. -/
  matriculaOuAdmissao : Bool

/-- Source: Lei 23/2007 [corpo] art. 116 n.º 1 and n.º 2 (vigor 2012-10-08). The long-term resident of another Member State who
stays more than three months has a right of residence if he does subordinate or independent work, studies or trains, or has a
reason worth considering; posted workers and cross-border service providers are excluded. -/
def direitoResidencia116 (r : Residente116) : Bool :=
  r.ltrOutroEstado && decide (addMonths r.inicioPermanencia 3 < r.fimPermanencia) &&
  (r.subordinada || r.independente || r.estudoOuFormacao || r.motivoAtendivel) &&
  !(r.trabalhadorDestacado || r.prestadorTransfronteirico)

/-- Source: Lei 23/2007 [corpo] art. 116 n.ºs 4, 6, 7 and 8 (vigor 2012-10-08). The residence permit is granted to those with the right
of residence if they have means of subsistence and housing; and, according to the ground, the conditions of art. 88 n.º 1 (work for
others), art. 89 n.º 1 (independent work), or enrolment or admission (study or training). -/
def autorizacao116 (r : Residente116) : Bool :=
  direitoResidencia116 r && r.meiosSubsistencia && r.alojamento &&
  (!r.subordinada || r.condicoesArt88n1) && (!r.independente || r.condicoesArt89n1) &&
  (!r.estudoOuFormacao || r.matriculaOuAdmissao)

/-- Source: Lei 23/2007 [corpo] art. 116 n.º 3 (vigor 2012-10-08). The article does not affect the application of the Community
social-security law to third-country nationals. -/
def seguraSocialComunitariaAplicavel116 : Bool := true

/-- Posted workers are never covered, whatever else holds. -/
theorem destacado_sem_direito (r : Residente116) (h : r.trabalhadorDestacado = true) : direitoResidencia116 r = false := by
  unfold direitoResidencia116; simp [h]

/-- The permit needs the right of residence. -/
theorem autorizacao_exige_direito (r : Residente116) : autorizacao116 r = true → direitoResidencia116 r = true := by
  unfold autorizacao116
  simp only [Bool.and_eq_true]
  intro h
  exact h.1.1.1.1.1

end Law.Acts.Lei_23_2007.P002
