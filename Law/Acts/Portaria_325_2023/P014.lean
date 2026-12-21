import Law.Common

/-!
# Portaria 325/2023 (Regulamento específico da área temática Demografia, Qualificações e Inclusão), part 14

## Articles formalized
Anexo: 87 (eligible modular-training actions and modalities), 94 (recipients of the TeSP typology), 105 (recipients of
the CEF courses: type 2, type 3, under-15 exception, CEFJAM), 118-C and 118-I (adult recipients, age at the start of
training), 130 and 151 (at least 20 % social-investor co-financing), 215 n.º 2 (definition of "reingresso": six months
of contributions, consecutive or not), 230-M, 230-VV, 230-WW (age bands of recipients), 230-UU (three cumulative actions,
2-6 month internship, internship at least 30 % of total duration), 236, 246, 246-M (grounds for changing the approval
decision, express decision vs mere communication), 243 (requirements of reception hubs and mediators: 150 recipients,
storage temperatures), 273 (transitional retroactive eligibility from 2021-01-01, aviso deadlines).
Triaged: 92 (scope and objectives, organisational).

## Modelling choices and readings
* Ages are whole years (`Nat`). For 118-C and 118-I the age is taken "à data do início da formação" (`ageAt`, from the
  birth date and the start date). Elsewhere the statute does not say when age is measured: it is an input.
* 94: "aprovados nas provas … maiores de 23 anos e nas que respeitem as condições de acesso e ingresso" is read as one
  route (approved in the M23 tests and meeting the access conditions); "pelos Programas Regionais Norte, Centro,
  Alentejo e Algarve" qualifies the financed actions, so a course financed by any other programme has no eligible
  recipients under this article.
* 105: schooling is the highest grade completed (`Nat`). "completaram o 6.º ano … ou frequentaram, com ou sem
  aproveitamento, o 7.º ano … ou … frequentaram, sem aproveitamento, o 8.º ano" is read as the band "6th or 7th grade
  completed" (`tipo2`), and "8.º ano … ou frequência, sem aprovação, do 9.º ano" as "8th grade completed" (`tipo3`).
  Read literally ("completaram o 6.º ano" = at least 6th grade) type 2 would absorb type 3
  (`tipo2_literal_abrange_tipo3`); the band reading makes them disjoint and gapless (`tipo2_tipo3_disjuntos`,
  `banda_6_a_8_coberta`). n.º 3 (under 15, Despacho Conjunto 453/2004) is an input. CEFJAM (n.º 4): 6th grade
  completed (read as "at least").
* 130 / 151: the social-investor share is compared exactly, `investors * 100 ≥ 20 * needs` (no rounding).
* 215 n.º 2: one `Bool` per month (contributions for professional activity in that month); the count must reach 6.
  Gaps do not matter (`reingresso_ignora_intervalos`). The proof requirement is a `Bool` input.
* 230-UU: durations are in any common unit with `unitsPerMonth` units per month; the 2-6 month band is inclusive.
  With the 30 % floor, the whole set of actions can never exceed 20 months (`duracao_total_max_20_meses`).
* 236 / 246 / 246-M: whether the change touches an element of DL 20-A/2023 art. 25 n.º 7 is an input; such changes
  always need a new decision (DL 20-A/2023 art. 25 n.º 8, defined locally). In 246 and 246-M the n.º 2 list applies
  "nos casos previstos no número anterior", i.e. within a financial reprogramming (flag `reprogFinanceira`).
* 243: storage locations are given as a temperature interval `[lo, hi]` in °C. "temperatura de menos 18 graus" is read
  as at most −18 °C. n.º 3: a mediator that collects goods at the hub must meet 1 c) and 1 d) even when distribution
  is simultaneous (`mediador_levantamento_exige_armazenagem`).
* 273: the aviso date is its opening/publication date. Art. 22 n.º 1 (60 working days before the application) is the
  default start; its start date is an input computed by the caller (art. 22 defined locally). Public bodies of
  art. 22 n.º 2 have no start limit ("sem prejuízo do n.º 2 do artigo 22.º").

## Notes (not findings)
* 246-M n.º 2: the DB text puts the "mera comunicação" sentence before "Nos casos previstos no número anterior,
  carecem de decisão expressa …" and its list; the list is read as the express-decision list (as in 246 n.º 2), the
  sentence as the residual rule (as in 246 n.º 3).
* 236 n.º 2 c) / 246 n.º 2 b): postponing the start by up to 60 working days needs no express decision under the
  Portaria, but a change of the start date (art. 25 n.º 7 e) of DL 20-A/2023) already needs a new decision under
  art. 25 n.º 8; the DL prevails and the 60-day threshold only matters where the start date of the activities is not
  the start date of the operation. Not a finding.
* 230-M: "designadamente" makes the list illustrative; the vulnerability judgement is a `Bool` input, NEET aged 15-29
  is a sufficient case. 230-VV is narrower in age (18-29): a NEET aged 15-17 fits 230-M only (`neet_15_17_so_230M`).
* Art. 230-WW: the DB epigraph path says "Artigo 230.º-WWW"; the label used is the DB label 230-WW.

## Findings
* 273 n.º 2 vs n.º 4 (depends on the reading): n.º 2 applies the 2021-01-01 retroactive eligibility
  to applications under avisos «já abertos ou a publicar até 31 de dezembro de 2025», while n.º 4
  lifts the art. 22 n.º 1 start limit (60 working days) only for «candidaturas submetidas até ao
  limite dos prazos estabelecidos nos n.os 2 e 3». An application submitted in 2026 under an aviso
  opened in 2025 is inside n.º 2 but outside n.º 4. If n.º 1 does not by itself displace art. 22 n.º
  1 (`despesaPreviaElegivelA`, the reading that gives n.º 4 a purpose), a 2025 expense outside the
  60-working-day window is ineligible despite n.os 1 and 2. If n.º 1 displaces it by itself
  (`despesaPreviaElegivelB`), or if n.º 4 covers every application under the avisos of n.º 2
  whatever the date of submission (not encoded), the expense is eligible and the defect disappears.
  `retroacao_leituras_diferem` shows only that A and B differ.

## Left out
The content of the cited instruments (CNQ, DL 74/2006, DL 27/2021, Despacho Conjunto 453/2004, DL 88/2006 art. 7,
Portaria 86/2022 art. 3, Portaria 203-B/2024/1 art. 8, LPCJP art. 63-A) is reduced to `Bool` inputs. Objectives
(87 n.º 2 platform adequacy, 215 n.ºs 1 and 3, 130 n.º 3) are judgements or inputs. Working-day counting for
the 60-day postponement and for art. 22 n.º 1 is done by the caller.
-/

namespace Law.Acts.Portaria_325_2023.P014

open Law

/-! ## Age helper -/

/-- Completed years of age on date `d` for someone born on `birth`. -/
def ageAt (birth d : Date) : Nat :=
  d.y - birth.y - (if d.m * 100 + d.d < birth.m * 100 + birth.d then 1 else 0)

/-! ## Art. 87 — eligible actions -/

inductive Modalidade87 | presencial | eLearning | bLearning
  deriving DecidableEq, Repr

structure Acao87 where
  /-- a) modular training path -/
  modular : Bool
  /-- a) based on UC and UFCD in the CNQ -/
  ucUfcdCnq : Bool
  /-- b) practical training in a work context (FPCT) -/
  fpct : Bool
  /-- b) the FPCT complements the modular path or the unemployed person's prior competences -/
  fpctComplementa : Bool
  modalidade : Modalidade87
  /-- n.º 2: the platform verifies attendance, hours taught and training volumes -/
  plataformaVerifica : Bool

/-- Source: Portaria 325/2023 [anexo] art. 87 n.os 1 e 2 (vigor 1900-01-01). Eligible action: modular path on
UC/UFCD of the CNQ, or complementary FPCT; classroom, or distance learning on a verifying platform. -/
def acao87Elegivel (a : Acao87) : Bool :=
  ((a.modular && a.ucUfcdCnq) || (a.fpct && a.fpctComplementa)) &&
  (match a.modalidade with
   | .presencial => true
   | .eLearning | .bLearning => a.plataformaVerifica)

/-! ## Art. 94 — TeSP recipients -/

inductive Programa94 | norte | centro | alentejo | algarve | outro
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 94 (vigor 1900-01-01). Recipient of a TeSP action financed by the Norte,
Centro, Alentejo or Algarve regional programme: secondary education (or equivalent), or approval in the over-23 tests
meeting the access conditions. -/
def destinatario94 (prog : Programa94) (secundario aprovadoM23 cumpreAcesso : Bool) : Bool :=
  prog != .outro && (secundario || (aprovadoM23 && cumpreAcesso))

/-! ## Art. 105 — CEF recipients -/

/-- Source: Portaria 325/2023 [anexo] art. 105 n.º 1 (vigor 2025-07-16). Type 2 course (band reading): aged 15 or
more, highest grade completed 6 or 7. -/
def tipo2 (idade grau : Nat) : Bool := 15 ≤ idade && (grau == 6 || grau == 7)

/-- Source: Portaria 325/2023 [anexo] art. 105 n.º 2 (vigor 2025-07-16). Type 3 course: aged 15 or more, 8th grade
completed (9th attended without approval included). -/
def tipo3 (idade grau : Nat) : Bool := 15 ≤ idade && grau == 8

/-- Source: Portaria 325/2023 [anexo] art. 105 n.º 1 (vigor 2025-07-16). Literal reading of type 2: "completaram o
6.º ano" as at least 6th grade. -/
def tipo2Literal (idade grau : Nat) : Bool := 15 ≤ idade && 6 ≤ grau

inductive CursoCEF | tipo2 | tipo3 | cefjam
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 105 n.os 1 a 4 (vigor 2025-07-16). Eligibility for a CEF course; under-15
youths are admitted only in the circumstances of Despacho Conjunto 453/2004 art. 1 n.º 2 (input); CEFJAM needs the
6th grade completed. -/
def destinatario105 (c : CursoCEF) (idade grau : Nat) (excecaoDespacho453 : Bool) : Bool :=
  match c with
  | .tipo2 => tipo2 idade grau || (idade < 15 && excecaoDespacho453)
  | .tipo3 => tipo3 idade grau || (idade < 15 && excecaoDespacho453)
  | .cefjam => 6 ≤ grau

theorem tipo2_tipo3_disjuntos (i g : Nat) : ¬ (tipo2 i g = true ∧ tipo3 i g = true) := by
  simp [tipo2, tipo3]; omega

theorem banda_6_a_8_coberta (i g : Nat) (hi : 15 ≤ i) (h1 : 6 ≤ g) (h2 : g ≤ 8) :
    tipo2 i g = true ∨ tipo3 i g = true := by
  simp [tipo2, tipo3]; omega

theorem tipo2_literal_abrange_tipo3 (i g : Nat) (h : tipo3 i g = true) : tipo2Literal i g = true := by
  simp [tipo3, tipo2Literal] at *; omega

/-! ## Arts. 118-C and 118-I — adult recipients -/

/-- Source: Portaria 325/2023 [anexo] art. 118-C n.os 1 e 2 (vigor 2024-04-18). Adults aged 18 at the start of
training meeting DL 88/2006 art. 7 n.º 1; exceptionally, minors in compulsory schooling with DGEstE authorisation under
art. 7 n.º 3. -/
def destinatario118C (nasc inicio : Date) (cumpreArt7n1 escolaridadeObrigatoria autorizacaoDGEstE cumpreArt7n3 : Bool) :
    Bool :=
  (18 ≤ ageAt nasc inicio && cumpreArt7n1) ||
  (ageAt nasc inicio < 18 && escolaridadeObrigatoria && autorizacaoDGEstE && cumpreArt7n3)

/-- Source: Portaria 325/2023 [anexo] art. 118-I n.os 1 e 2 (vigor 2024-04-18). Adults aged 18 at the start of
training without adequate qualification for social insertion (priority: without basic or secondary education), or
persons meeting Portaria 86/2022 art. 3 n.os 2 to 4. -/
def destinatario118I (nasc inicio : Date) (semQualificacaoAdequada cumprePortaria86art3 : Bool) : Bool :=
  (18 ≤ ageAt nasc inicio && semQualificacaoAdequada) || cumprePortaria86art3

/-- Source: Portaria 325/2023 [anexo] art. 118-I n.º 1 (vigor 2024-04-18). Priority rank (lower first): without basic
education 0, without secondary 1, other 2. -/
def prioridade118I (semBasico semSecundario : Bool) : Nat :=
  if semBasico then 0 else if semSecundario then 1 else 2

/-- The day before the 18th birthday the adult route of 118-C is closed. -/
theorem vespera_18_anos :
    destinatario118C ⟨2008, 3, 10⟩ ⟨2026, 3, 9⟩ true false false false = false ∧
    destinatario118C ⟨2008, 3, 10⟩ ⟨2026, 3, 10⟩ true false false false = true := by decide

/-! ## Arts. 130 and 151 — social investors -/

/-- Source: Portaria 325/2023 [anexo] art. 130 n.os 1 e 2 (vigor 1900-01-01). IIES action with social investors
contributing at least 20 % of the operation's financing needs (exact comparison). -/
def acao130Elegivel (investidores necessidades : Cents) (iies elevadoImpacto : Bool) : Bool :=
  iies && elevadoImpacto && decide (investidores * 100 ≥ 20 * necessidades)

/-- Source: Portaria 325/2023 [anexo] art. 151 n.os 1 e 2 (vigor 1900-01-01). Ecosystem project financed at least
20 % by social investors (exact comparison). -/
def acao151Elegivel (investidores financiamento : Cents) (dinamizaEcossistema : Bool) : Bool :=
  dinamizaEcossistema && decide (investidores * 100 ≥ 20 * financiamento)

/-- The 20 % floor of 130 and 151 is the same: a fifth of the base. -/
theorem quinto_do_financiamento (inv base : Cents) :
    acao130Elegivel inv base true true = acao151Elegivel inv base true := by
  simp [acao130Elegivel, acao151Elegivel]

/-! ## Art. 215 n.º 2 — reingresso -/

/-- Source: Portaria 325/2023 [anexo] art. 215 n.º 2 (vigor 1900-01-01). Re-entry into the labour market: social
security contributions for professional activity in at least six months, consecutive or interpolated, proven by the
trainee. -/
def reingresso (meses : List Bool) (comprovativo : Bool) : Bool :=
  comprovativo && decide (6 ≤ (meses.filter id).length)

theorem reingresso_ignora_intervalos (l m : List Bool) (c : Bool) :
    reingresso (l ++ false :: m) c = reingresso (l ++ m) c := by
  simp [reingresso, List.filter_append]

/-! ## Arts. 230-M, 230-VV, 230-WW — age-banded recipients -/

/-- Source: Portaria 325/2023 [anexo] art. 230-M (vigor 2024-04-18). Potentially vulnerable groups (judgement input);
NEET aged 15 to 29, low personal and social skills, or persons deprived of liberty under their regulation, are
listed cases. -/
def destinatario230M (vulneravel neet baixasCompetencias privacaoLiberdade : Bool) (idade : Nat) : Bool :=
  vulneravel || (neet && 15 ≤ idade && idade ≤ 29) || baixasCompetencias || privacaoLiberdade

/-- Source: Portaria 325/2023 [anexo] art. 230-VV (vigor 2025-07-16). Disadvantaged young people aged 18 to 29
registered with the Public Employment Service (NEET included). -/
def destinatario230VV (desfavorecido inscritoSPE : Bool) (idade : Nat) : Bool :=
  desfavorecido && inscritoSPE && 18 ≤ idade && idade ≤ 29

theorem neet_15_17_so_230M (i : Nat) (h1 : 15 ≤ i) (h2 : i ≤ 17) (d s : Bool) :
    destinatario230M false true false false i = true ∧ destinatario230VV d s i = false := by
  simp [destinatario230M, destinatario230VV]; omega

/-- Source: Portaria 325/2023 [anexo] art. 230-WW (vigor 2026-10-20). SPPCJP professionals, or mature young people
either a) under an autonomy-of-life protection measure aged 16 to 24, or b) whose placement measure ceased and who
request its resumption under LPCJP art. 63-A n.º 1, aged 18 to 24. -/
def destinatario230WW (profissionalSPPCJP maturidade medidaAutonomia colocacaoCessadaRetoma : Bool) (idade : Nat) :
    Bool :=
  profissionalSPPCJP ||
  (maturidade && ((medidaAutonomia && 16 ≤ idade && idade ≤ 24) ||
                  (colocacaoCessadaRetoma && 18 ≤ idade && idade ≤ 24)))

/-! ## Art. 230-UU — mobility actions -/

structure Mobilidade where
  formacaoPreparatoria : Bool
  apoioPosRegresso : Bool
  /-- durations in a common unit -/
  durPreparacao : Nat
  durEstagio : Nat
  durApoio : Nat

def Mobilidade.total (m : Mobilidade) : Nat := m.durPreparacao + m.durEstagio + m.durApoio

/-- Source: Portaria 325/2023 [anexo] art. 230-UU n.os 1 e 2 (vigor 2025-07-16). The three actions are cumulative;
the internship lasts two to six months and is at least 30 % of the total duration. -/
def mobilidadeElegivel (unitsPerMonth : Nat) (m : Mobilidade) : Bool :=
  m.formacaoPreparatoria && m.apoioPosRegresso &&
  decide (2 * unitsPerMonth ≤ m.durEstagio) && decide (m.durEstagio ≤ 6 * unitsPerMonth) &&
  decide (30 * m.total ≤ 100 * m.durEstagio)

theorem duracao_total_max_20_meses (u : Nat) (m : Mobilidade) (h : mobilidadeElegivel u m = true) :
    m.total ≤ 20 * u := by
  simp [mobilidadeElegivel] at h; omega

/-! ## Arts. 236, 246, 246-M — changes to the approval decision -/

structure Alteracao where
  /-- touches an element of DL 20-A/2023 art. 25 n.º 7 -/
  tocaArt25n7 : Bool
  reprogFisica : Bool
  aumentaFinanciamento : Bool
  substituiObjeto : Bool
  reprogFinanceira : Bool
  reforcoFinanceiro : Bool
  alteraGeneros : Bool
  alteraBeneficiarios : Bool
  alteraAcompanhamento : Bool
  /-- postponement of the start of activities, in working days (0 if none) -/
  adiamentoDiasUteis : Nat

/-- Source: DL 20-A/2023 [corpo] art. 25 n.º 8 (vigor 1900-01-01). Changes to the elements of the approval decision
listed in n.º 7 are subject to a new decision of the managing authority. -/
def novaDecisaoDL (a : Alteracao) : Bool := a.tocaArt25n7

/-- Source: Portaria 325/2023 [anexo] art. 236 n.º 1 (vigor 1900-01-01). Admissible grounds: DL 20-A/2023 art. 25
n.º 8, physical reprogramming without more financing nor substitution of the object, or financial reinforcement. -/
def alteracao236Admissivel (a : Alteracao) : Bool :=
  novaDecisaoDL a || (a.reprogFisica && !a.aumentaFinanciamento && !a.substituiObjeto) ||
  (a.reprogFinanceira && a.reforcoFinanceiro)

/-- Source: Portaria 325/2023 [anexo] art. 236 n.os 2 e 3 (vigor 1900-01-01). Express decision: type of goods,
financial reinforcement, postponement over 60 working days (plus n.º 7 elements); otherwise mere communication. -/
def decisaoExpressa236 (a : Alteracao) : Bool :=
  novaDecisaoDL a || a.alteraGeneros || a.reforcoFinanceiro || decide (60 < a.adiamentoDiasUteis)

/-- Source: Portaria 325/2023 [anexo] art. 246 n.º 1 (vigor 1900-01-01). Admissible grounds: DL 20-A/2023 art. 25
n.º 8, or (exceptionally) financial reprogramming. -/
def alteracao246Admissivel (a : Alteracao) : Bool := novaDecisaoDL a || a.reprogFinanceira

/-- Source: Portaria 325/2023 [anexo] art. 246 n.os 2 e 3 (vigor 1900-01-01). Within a financial reprogramming,
express decision for beneficiaries, postponement over 60 working days, follow-up actions, type of goods, financial
reinforcement (plus n.º 7 elements); otherwise mere communication. -/
def decisaoExpressa246 (a : Alteracao) : Bool :=
  novaDecisaoDL a ||
  (a.reprogFinanceira && (a.alteraBeneficiarios || decide (60 < a.adiamentoDiasUteis) ||
    a.alteraAcompanhamento || a.alteraGeneros || a.reforcoFinanceiro))

/-- Source: Portaria 325/2023 [anexo] art. 246-M n.os 1 e 2 (vigor 2024-04-18). As art. 246 without the type-of-goods
item. -/
def decisaoExpressa246M (a : Alteracao) : Bool :=
  novaDecisaoDL a ||
  (a.reprogFinanceira && (a.alteraBeneficiarios || decide (60 < a.adiamentoDiasUteis) ||
    a.alteraAcompanhamento || a.reforcoFinanceiro))

/-- Postponing by exactly 60 working days is mere communication under 236 (absent n.º 7 elements); 61 is not. -/
theorem adiamento_60_vs_61 (a : Alteracao) (h7 : a.tocaArt25n7 = false) (hg : a.alteraGeneros = false)
    (hr : a.reforcoFinanceiro = false) :
    decisaoExpressa236 { a with adiamentoDiasUteis := 60 } = false ∧
    decisaoExpressa236 { a with adiamentoDiasUteis := 61 } = true := by
  simp [decisaoExpressa236, novaDecisaoDL, h7, hg, hr]

/-! ## Art. 243 — reception hubs and mediators -/

/-- A storage location's temperature interval in °C. -/
structure Armazem where
  secoFrescoArejadoSemSol : Bool
  frioLo : Int
  frioHi : Int
  congHi : Int

/-- Source: Portaria 325/2023 [anexo] art. 243 n.º 1 c) e n.º 2 c) (vigor 1900-01-01). Dry goods in a dry, cool,
ventilated place away from sun; chilled between 3 and 8 °C; frozen at −18 °C (read as at most −18). -/
def armazemConforme (s : Armazem) : Bool :=
  s.secoFrescoArejadoSemSol && decide (3 ≤ s.frioLo) && decide (s.frioHi ≤ 8) && decide (s.congHi ≤ -18)

structure PoloRececao where
  destinatarios : Nat
  capArmazenar : Bool
  armazem : Armazem
  capTransporte : Bool
  capPlano : Bool
  responsavel : Bool

/-- Source: Portaria 325/2023 [anexo] art. 243 n.º 1 (vigor 1900-01-01). Requirements of a reception hub from the
date of application: at least 150 final recipients, storage capacity, conforming storage, transport, distribution
plan capacity, a responsible manager. -/
def poloConforme (p : PoloRececao) : Bool :=
  decide (150 ≤ p.destinatarios) && p.capArmazenar && armazemConforme p.armazem && p.capTransporte &&
  p.capPlano && p.responsavel

structure Mediador where
  acompanhamentoSocial : Bool
  capPlano : Bool
  distribuicaoSimultanea : Bool
  armazem : Armazem
  /-- n.º 3: collects goods at the hub itself -/
  levantaNoPolo : Bool
  capTransporte : Bool
  previstoNoProtocolo : Bool

/-- Source: Portaria 325/2023 [anexo] art. 243 n.os 2 e 3 (vigor 1900-01-01). Mediator requirements: social
follow-up, distribution capacity, conforming storage unless distribution is simultaneous with delivery; when it
collects at the hub, conforming storage, transport capacity and a clause in the partnership protocol. -/
def mediadorConforme (m : Mediador) : Bool :=
  m.acompanhamentoSocial && m.capPlano &&
  (m.distribuicaoSimultanea || armazemConforme m.armazem) &&
  (!m.levantaNoPolo || (armazemConforme m.armazem && m.capTransporte && m.previstoNoProtocolo))

theorem mediador_levantamento_exige_armazenagem (m : Mediador) (hl : m.levantaNoPolo = true)
    (h : mediadorConforme m = true) : armazemConforme m.armazem = true := by
  simp [mediadorConforme, hl] at h; simp [h]

/-! ## Art. 273 — transitional retroactive eligibility -/

inductive Tipologia273 | rsamt | aprenderMaisAgora | outra
  deriving DecidableEq, Repr

/-- Source: Portaria 325/2023 [anexo] art. 273 n.º 1 (vigor 2026-02-21). Earliest date of pre-application expenses. -/
def inicioRetroativo : Date := ⟨2021, 1, 1⟩

/-- Source: Portaria 325/2023 [anexo] art. 273 n.os 2 e 3 (vigor 2026-02-21). Deadline: 2025-12-31, or 2026-04-30 for
«Reforço do Sistema de Ajustamento do Mercado de Trabalho» and «Aprender mais Agora». -/
def limite273 : Tipologia273 → Date
  | .rsamt | .aprenderMaisAgora => ⟨2026, 4, 30⟩
  | .outra => ⟨2025, 12, 31⟩

structure Candidatura273 where
  tipologia : Tipologia273
  /-- opening or publication date of the aviso -/
  aviso : Date
  submissao : Date
  avisoFixaPeriodo : Bool
  /-- start of the period fixed by the aviso -/
  avisoInicio : Date
  /-- public body of DL 20-A/2023 art. 13 n.º 2 (art. 22 n.º 2) -/
  organismoPublico : Bool
  /-- 60 working days before submission (art. 22 n.º 1), computed by the caller -/
  inicioArt22 : Date

/-- Source: Portaria 325/2023 [anexo] art. 22 n.os 1 e 2 (vigor 2026-02-21). Default start of eligibility: 60 working
days before the application, except for the public bodies of n.º 2 (no start limit). -/
def inicioOk22 (c : Candidatura273) (despesa : Date) : Bool :=
  c.organismoPublico || decide (c.inicioArt22 ≤ despesa)

/-- Source: Portaria 325/2023 [anexo] art. 273 n.os 1 a 3 (vigor 2026-02-21). The retroactive rule covers avisos
opened or published up to the deadline. -/
def regime273 (c : Candidatura273) : Bool := decide (c.aviso ≤ limite273 c.tipologia)

/-- Source: Portaria 325/2023 [anexo] art. 273 n.º 4 (vigor 2026-02-21). Applications submitted by the deadline are
free of the art. 22 n.º 1 start limit when the aviso fixes the period. -/
def isento22n1 (c : Candidatura273) : Bool :=
  decide (c.submissao ≤ limite273 c.tipologia) && c.avisoFixaPeriodo

/-- Source: Portaria 325/2023 [anexo] art. 273 n.os 1, 2, 3 e 4 (vigor 2026-02-21). Reading A (literal, gives n.º 4 a
purpose): a pre-application expense, actually made and paid, escapes art. 22 n.º 1 only through n.º 4; then it must
fall on or after 2021-01-01 and the aviso's start. -/
def despesaPreviaElegivelA (c : Candidatura273) (despesa : Date) (pagaEfetiva : Bool) : Bool :=
  pagaEfetiva && decide (despesa < c.submissao) &&
  (inicioOk22 c despesa ||
   (regime273 c && isento22n1 c && decide (inicioRetroativo ≤ despesa) && decide (c.avisoInicio ≤ despesa)))

/-- Source: Portaria 325/2023 [anexo] art. 273 n.os 1 e 2 (vigor 2026-02-21). Reading B: n.º 1 by itself displaces
art. 22 n.º 1 for every application under a covered aviso. -/
def despesaPreviaElegivelB (c : Candidatura273) (despesa : Date) (pagaEfetiva : Bool) : Bool :=
  pagaEfetiva && decide (despesa < c.submissao) &&
  (inicioOk22 c despesa || (regime273 c && decide (inicioRetroativo ≤ despesa)))

/-- Finding (depends on the reading). Aviso opened 2025-12-01, application submitted 2026-01-15 (so
outside n.º 4), expense on 2025-03-01 (before the art. 22 window starting 2025-10-15): eligible
under reading B, not under reading A. -/
theorem retroacao_leituras_diferem :
    let c : Candidatura273 :=
      { tipologia := .outra, aviso := ⟨2025, 12, 1⟩, submissao := ⟨2026, 1, 15⟩, avisoFixaPeriodo := true,
        avisoInicio := ⟨2021, 1, 1⟩, organismoPublico := false, inicioArt22 := ⟨2025, 10, 15⟩ }
    regime273 c = true ∧ isento22n1 c = false ∧
    despesaPreviaElegivelB c ⟨2025, 3, 1⟩ true = true ∧
    despesaPreviaElegivelA c ⟨2025, 3, 1⟩ true = false := by
  decide +kernel

/-- Under both readings, nothing before 2021-01-01 escapes art. 22 n.º 1 through art. 273. -/
theorem antes_2021_so_por_art22 (c : Candidatura273) (d : Date) (hd : d < inicioRetroativo) :
    despesaPreviaElegivelA c d true = despesaPreviaElegivelB c d true := by
  have : decide (inicioRetroativo ≤ d) = false := by
    have h' : d.key < inicioRetroativo.key := hd
    apply decide_eq_false
    show ¬ inicioRetroativo.key ≤ d.key
    omega
  simp [despesaPreviaElegivelA, despesaPreviaElegivelB, this]

end Law.Acts.Portaria_325_2023.P014
