import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1877: Portaria 293/2018 (CMTVDE training), Portaria 70/2021 (CACI), Portaria 83/2021 (cannabis),
# Portaria 38-A/2023 (social places for patients with clinical discharge)

## Articles formalized
* Portaria 293/2018 arts. 3 (initial course: 50 h, ≤ 50 % at distance, trainers with 5 years of category B licence,
  80 % attendance per module, 30-question test passed with 27, view / complaint / repeat deadlines, annulment for
  devices), 4 (continuous course: 8 h, ≤ 50 % at distance, 100 % attendance, substitution by the taxi course),
  5 (distance learning: answers within 2 working days), 6 (prior communication 5 working days ahead),
  10 (administrative sanctions: provision → sanction map, accumulation rule, 1-year cap).
* Portaria 70/2021 arts. 5 (CACI recipients), 6 (capacity), 14 (external activities: consent, ≤ 20 h/week on
  average), 19 (monetary compensation between 10 % and 50 % IAS), 22 (minimum staff per functional unit),
  28 (internal regulation, changes communicated 30 days ahead), 34 (adequacy plan: 6 months, 24 months).
* Portaria 83/2021 arts. 3 (industrial cultivation request: by 31 July and 20 days before sowing, THC ≤ 0,3 %,
  invoices kept 1 year), 3-A (outdoor sowing only, ≥ 0,5 ha, ≥ 30 kg/ha, no transport of flowering tops, no reuse
  of leftover seed, destinies of packages of refused requests, proof kept 3 years), 7 (security systems, images kept
  30 days, intrusion grade ≥ 3), 8 (opinions: SICAD 30 days binding, others 10 days), 10 (inspection request within
  6 months, at most two extensions; industrial licence; PSP inspection), 11 (DGAV decides within 10 days),
  13 (90 days to adopt the security measures).
* Portaria 38-A/2023 arts. 5 (order of placement: social sector → intermediate unit → private sector; 2 working
  days to answer; transport by the hospital), 5-B (intermediate units: ERPI staff for 20, proportional above 20;
  decision in 15 days), 6 (financing, 40 % reservation payment for 6 months, loss on refusal, medicines),
  8 (stay at most 6 + 6 months), 9 (quarterly report by day 10 of the following month).

## Modelling choices and readings
* "dias úteis" are counted with `Law.Prazos.addC C.biz` on a calendar `C` (start day excluded). Deadlines for an
  administrative body inside a procedure stated in plain "dias" (Portaria 83/2021 arts. 8, 11 n.º 3; Portaria
  38-A/2023 art. 5-B n.º 6) are read under CPA art. 87 (`Law.Prazos.cpaEnd`, business days). Other plain "dias"
  (Portaria 83/2021 arts. 3 n.º 2 a), 13; Portaria 70/2021 art. 28 n.º 3) are calendar days; months via `addMonths`.
* Portaria 293/2018 art. 6 "antecedência mínima de 5 dias úteis": at least 5 full working days strictly between
  the sending and the start of the course.
* Portaria 293/2018 art. 10: provisions are (article, número), número 0 standing for a whole article. N.º 2
  "acumulação de duas das sanções ... previstas nas alíneas a) e b)" read as any two sanctions of type a) or b).
  The art. 3 n.º 6 duty (cited in alínea c)) is IMT's; kept as written.
* Portaria 70/2021 art. 22 n.º 2 e), f): "Três ... correspondendo um profissional a cada dez pessoas" read as
  max(3, ⌈n/10⌉); n.º 3 raises the ratio to ⌈n/6⌉. N.º 3 measures the share over "o CACI", n.º 4 speaks of "30
  pessoas que constituem a capacidade do CACI" although art. 6 sets 30 per unit with up to two units: staff is
  computed per unit with the CACI-wide high-dependency flag as input (note, not a finding).
* Portaria 70/2021 art. 19: the computed amount (hours, complexity) is an input; the article only bounds it.
* Portaria 83/2021 art. 10: n.º 1 allows at most two extensions of six months; n.º 6 lets INFARMED extend "em casos
  devidamente justificados" with no cap. Reading A (n.º 6 is the procedure for the n.º 1 extensions) caps the
  period at 18 months; reading B (separate power) has no cap (`inspection_readings_differ`). Since n.º 1 itself
  already requires justification and authorisation, n.º 6 is read as redundant (note). N.º 7 refers to the
  diligences of "n.os 1 e 3", n.º 3 being an exception; the PSP inspection is still required before the decision by
  n.º 4, so the reference changes nothing (note).
* Portaria 38-A/2023 art. 8 n.º 2 "no limite, no mês imediatamente anterior ao termo": the solution must be
  determined no later than one month before the maximum term.

## Findings
* `prior_communication_unsanctioned`: depends on the reading. Portaria 293/2018 art. 10 n.º 1 says
  that «O incumprimento do disposto na presente portaria determina a aplicação, pelo conselho
  diretivo do IMT, I. P., às entidades formadoras certificadas, de alguma ou algumas das seguintes
  sanções administrativas», and alíneas a)–c) each list the provisions they sanction. None lists
  art. 6 (prior communication to IMT, «com a antecedência mínima de 5 dias úteis») or art. 7 n.º 2
  (training entities may not be TVDE operators). Lei 45/2018 art. 25, read from the DB, does not
  list these duties either.
  - If the alíneas are exhaustive, breach of these two duties has no administrative sanction.
  - If the opening words of n.º 1 cover any breach of the portaria, IMT can apply one of the
    sanctions listed. No defect. No theorem encodes this reading.

## Notes (not findings)
* Portaria 38-A/2023 art. 6 n.º 3 (text from Portaria 20/2026, in force 2026-01-21) gives three months «a contar da
  entrada em vigor da presente portaria» to opt for the art. 5-B regimes; the portaria entered into force on its
  signature, 2023-02-01 (art. 10, Assinatura), so read literally the window closed on 2023-05-01, before art. 5-B
  existed (`conversion_window_closed`). Harmless: art. 5-B n.º 4 allows the same requests with no deadline.
* Portaria 70/2021 art. 34 (as amended by Portaria 296/2026, in force 2026-07-14) still counts six months from the
  entry into force of «a presente Portaria» (2021-03-29: first working day after publication on 2021-03-26); the DB
  notes record earlier extensions by Portaria 92-A/2023 and 78/2024. The start is kept as a parameter.
* Portaria 83/2021 art. 13: in force 2021-04-16 (art. 14), so the 90-day period ended on 2021-07-15
  (`transitional_deadline_2021`): spent, formalized for completeness.
* Portaria 293/2018 art. 3 n.º 5 / n.º 8 match Lei 45/2018 art. 10 n.ºs 7–8 (80 % per module, 27 of 30).

## Left out
* Document lists (Portaria 83/2021 art. 3 n.º 1, art. 7 n.º 2 details) are `Bool` inputs; Portaria 70/2021 art. 28
  n.º 1 contents are one `Bool`; art. 6 n.º 6, art. 14 n.ºs 1, 3, 5–6, art. 22 n.º 6 are qualitative.
* Portaria 38-A/2023 amounts depend on the Compromisso de Cooperação (parameter); art. 7 deductions are an input.
-/

namespace Law.Acts.Varios.P1877

open Law Law.Date Law.Prazos

/-- Day of a business-day count: the `k`-th working day of calendar `C` after date `t` (excluded). -/
def addWorkingDays (C : Cal) (t : Date) (k : Nat) : Nat := addC C.biz t.toDays k

/-! ## Portaria 293/2018 -/

/-- Source: Portaria 293/2018 [decreto] art. 3 n.ºs 1–4 (vigor 2024-12-20). An initial CMTVDE course (hours, hours at
distance) is compliant iff it lasts at least 50 h with both components, covers modules 1 to 6 of annex I, has at
most 50 % at distance, and every practical trainer has held a category B licence for at least five years. -/
def cursoInicialConforme (horas horasDistancia : Nat) (temTeorica temPratica modulos1a6 : Bool)
    (anosCartaFormadoresPratica : List Nat) : Bool :=
  decide (50 ≤ horas) && temTeorica && temPratica && modulos1a6 && decide (2 * horasDistancia ≤ horas) &&
  anosCartaFormadoresPratica.all (5 ≤ ·)

/-- Source: Portaria 293/2018 [decreto] art. 3 n.º 5 (vigor 2024-12-20). Completion certificate only if the trainee
attended at least 80 % of the hours of every module (pairs: hours attended, hours of the module). -/
def certificadoConclusao (presencas : List (Nat × Nat)) : Bool :=
  presencas.all (fun p => decide (100 * p.1 ≥ 80 * p.2))

/-- Source: Portaria 293/2018 [decreto] art. 3 n.ºs 6–8, 10 (vigor 2024-12-20). Final IMT test of 30 questions: only
certificate holders sit it; passed with at least 27 correct answers; annulled if a device was used. -/
def aprovadoAvaliacao (temCertificado usouDispositivo : Bool) (certas : Nat) : Bool :=
  temCertificado && !usouDispositivo && decide (27 ≤ certas) && decide (certas ≤ 30)

/-- Source: Portaria 293/2018 [decreto] art. 3 n.º 9 (vigor 2024-12-20). From knowledge of the result: wrong questions
may be viewed within 2 working days and a complaint filed within 10 working days (day numbers). -/
def prazosReclamacao (C : Cal) (conhecimento : Date) : Nat × Nat :=
  (addWorkingDays C conhecimento 2, addWorkingDays C conhecimento 10)

/-- Source: Portaria 293/2018 [decreto] art. 3 n.º 11 (vigor 2024-12-20). A failed trainee may repeat the test once,
if requested within 10 working days of the failure. -/
def podeRepetir (C : Cal) (reprovacao pedido : Date) (repeticoesAnteriores : Nat) : Bool :=
  repeticoesAnteriores == 0 && decide (pedido.toDays ≤ addWorkingDays C reprovacao 10)

/-- 27 of 30 is a 90 % pass mark. -/
theorem pass_mark_90 : ∀ c : Fin 31, aprovadoAvaliacao true false c.val = true ↔ 10 * c.val ≥ 9 * 30 := by decide

/-- Per-module attendance: 95 % of the total hours can still fail (one module at 75 %). -/
theorem aggregate_attendance_not_enough :
    certificadoConclusao [(10, 10), (10, 10), (10, 10), (3, 4)] = false ∧ 100 * (33 : Nat) ≥ 95 * 34 := by decide

/-- On a 50-hour course at most 25 hours may be at distance. -/
theorem distance_cap_50h : cursoInicialConforme 50 25 true true true [] = true ∧
    cursoInicialConforme 50 26 true true true [] = false := by decide

/-- Source: Portaria 293/2018 [decreto] art. 4 (vigor 2024-12-20). Continuous course for renewal: 8 hours, at most
50 % at distance, approval only with 100 % attendance; the taxi-driver continuous course substitutes it. -/
def formacaoContinuaAprovada (cursoTaxi : Bool) (horas horasDistancia horasFrequentadas : Nat) : Bool :=
  cursoTaxi || (horas == 8 && decide (2 * horasDistancia ≤ horas) && decide (horasFrequentadas ≥ horas))

/-- Source: Portaria 293/2018 [decreto] art. 5 (vigor 1900-01-01). A training entity using distance learning must
give each trainee distinct access, have questions answered by the module trainer within 2 working days, and run
formative assessment in every module. -/
def formacaoDistanciaConforme (C : Cal) (acessoDiferenciado avaliacaoFormativa : Bool)
    (perguntasRespostas : List (Date × Date)) : Bool :=
  acessoDiferenciado && avaliacaoFormativa &&
  perguntasRespostas.all (fun qr => decide (qr.2.toDays ≤ addWorkingDays C qr.1 2))

/-- Source: Portaria 293/2018 [decreto] art. 6 (vigor 2024-12-20). The communication to IMT (identification, schedule,
place, trainers, trainees, vehicles) must be sent at least 5 working days before the start of each course. -/
def comunicacaoPreviaTempestiva (C : Cal) (completa : Bool) (envio inicio : Date) : Bool :=
  completa && decide (addWorkingDays C envio 5 < inicio.toDays)

inductive Sancao | advertencia | naoReconhecimento | suspensao
  deriving DecidableEq, Repr

/-- Source: Portaria 293/2018 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Sanction attached to the breach of a provision
(article, número; número 0 = whole article): a) written warning, b) non-recognition of the course / certificate,
c) suspension. `none`: no alínea lists the provision. -/
def sancaoPara : Nat → Nat → Option Sancao
  | 2, n => if 4 ≤ n ∧ n ≤ 9 then some .advertencia
            else if n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 10 then some .naoReconhecimento else none
  | 5, _ => some .advertencia
  | 3, n => if 1 ≤ n ∧ n ≤ 4 then some .naoReconhecimento
            else if n = 5 ∨ n = 6 then some .suspensao else none
  | 4, n => if 1 ≤ n ∧ n ≤ 3 then some .naoReconhecimento else if n = 4 then some .suspensao else none
  | 8, n => if n = 2 then some .naoReconhecimento else none
  | _, _ => none

/-- Source: Portaria 293/2018 [decreto] art. 10 n.ºs 1 c), 2 (vigor 1900-01-01). Two sanctions of type a) or b) lead
to suspension; any suspension lasts at most one year (months). -/
def suspensaoPorAcumulacao (anteriores : List Sancao) : Bool :=
  (anteriores.filter (fun s => s == .advertencia || s == .naoReconhecimento)).length ≥ 2

def suspensaoValida (meses : Nat) : Bool := decide (meses ≤ 12)

/-- Finding that depends on the reading: if the alíneas of art. 10 n.º 1 are exhaustive, the
prior-communication duty (art. 6) and the ban on acting as TVDE operator (art. 7 n.º 2) carry no
sanction, while the art. 5 distance-learning duties (same addressee) do. If the opening words of n.º
1 cover any breach, there is no defect. -/
theorem prior_communication_unsanctioned :
    sancaoPara 6 0 = none ∧ sancaoPara 7 2 = none ∧ sancaoPara 5 0 = some .advertencia := by decide

/-! ## Portaria 70/2021 (CACI) -/

/-- Source: Portaria 70/2021 [decreto] art. 5 (vigor 2026-07-14). CACI recipients: persons with disability, aged 18 or
more, who cannot (temporarily or permanently) continue school/training or work, or need structured support for
social participation, transition or socio-professional inclusion. -/
def destinatarioCACI (deficiencia : Bool) (idade : Nat) (naoPodePercursoOuTrabalho precisaApoio : Bool) : Bool :=
  deficiencia && decide (18 ≤ idade) && (naoPodePercursoOuTrabalho || precisaApoio)

/-- Source: Portaria 70/2021 [decreto] art. 6 n.ºs 2, 4, 7 (vigor 2026-07-14). Maximum permanent occupation of a
functional unit: 30, plus up to 3 exceptional places authorised by ISS. -/
def capacidadeUnidade (vagasExcecionais : Nat) (autorizadoISS : Bool) : Nat :=
  30 + (if autorizadoISS then min vagasExcecionais 3 else 0)

/-- Source: Portaria 70/2021 [decreto] art. 6 n.ºs 1, 2, 4, 5, 7, 8 (vigor 2026-07-14). A CACI (list of units: persons
present simultaneously, persons followed in external activities, exceptional places, ISS authorisation) respects
the limits: at most two units, permanent occupation within capacity, at most 15 additional external persons per
unit; ISS may dispense the unit and capacity limits for CACI already operating (n.º 8). -/
def capacidadeRespeitada (dispensaISS : Bool) (unidades : List (Nat × Nat × Nat × Bool)) : Bool :=
  dispensaISS ||
  (decide (unidades.length ≤ 2) &&
   unidades.all (fun u => decide (u.1 ≤ capacidadeUnidade u.2.2.1 u.2.2.2) && decide (u.2.1 ≤ 15)))

/-- Without dispensation a CACI never follows more than 2 × (30 + 3 + 15) = 96 persons. -/
theorem caci_max_96 (us : List (Nat × Nat × Nat × Bool)) (h : capacidadeRespeitada false us = true) :
    (us.map (fun u => u.1 + u.2.1)).foldl (· + ·) 0 ≤ 96 := by
  simp only [capacidadeRespeitada, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true] at h
  obtain ⟨hl, ha⟩ := h
  have hb : ∀ u ∈ us, u.1 + u.2.1 ≤ 48 := by
    intro u hu
    have := ha u hu
    simp only [capacidadeUnidade] at this
    obtain ⟨h1, h2⟩ := this
    split at h1 <;> omega
  match us, hl, hb with
  | [], _, _ => decide
  | [a], _, hb => simp at hb ⊢; omega
  | [a, b], _, hb => simp at hb ⊢; omega
  | _ :: _ :: _ :: _, hl, _ => simp at hl

/-- Source: Portaria 70/2021 [decreto] art. 14 n.ºs 2, 4 (vigor 2026-07-14). External activities require free,
informed and current consent and are part-time: on average at most 20 hours per week (list of weekly hours). -/
def atividadesExternasConformes (consentimento : Bool) (horasSemanais : List Nat) : Bool :=
  consentimento && decide (horasSemanais.foldl (· + ·) 0 ≤ 20 * horasSemanais.length)

/-- Source: Portaria 70/2021 [decreto] art. 19 n.º 1 (vigor 2026-07-14). Monetary compensation for activities d) and
e) of art. 8 n.º 2 in external entities: between 10 % and 50 % of the IAS (cents). -/
def compensacaoValida (atividadeDouE emEntidadeExterna : Bool) (ias c : Cents) : Bool :=
  atividadeDouE && emEntidadeExterna && decide (ias * 10 ≤ c * 100) && decide (c * 100 ≤ ias * 50)

/-- Source: Portaria 70/2021 [decreto] art. 19 n.º 3 (vigor 2026-07-14). The compensation cumulates with social
security benefits, has no deductions and is not counted in the income for the family contribution. -/
def rendimentoComparticipacaoFamiliar (outrosRendimentos _compensacao : Cents) : Cents := outrosRendimentos

/-- Minimum staff of a functional unit. -/
structure Quadro where
  tecnicoSuperiorSocial : Nat
  psicologoTempoParcial : Nat
  tecnicosReabilitacao : Nat
  auxiliar : Nat
  monitores : Nat
  ajudantesAcaoDireta : Nat
  cozinheiro : Nat
  ajudanteCozinha : Nat
  deriving DecidableEq, Repr

/-- ⌈a / b⌉ on naturals. -/
def ceilDiv (a b : Nat) : Nat := (a + b - 1) / b

/-- Source: Portaria 70/2021 [decreto] art. 22 n.ºs 2–5 (vigor 2026-07-14). Minimum staff of a unit with `n` persons,
`ext` persons followed in the community beyond capacity: monitors and direct-action aides at 1 per 10 (minimum 3),
1 per 6 when more than 20 % are highly dependent; one more rehabilitation technician when 5 to 15 persons are
followed outside; cook and kitchen aide dispensed if meals are contracted out or supplied by a coupled response. -/
def quadroMinimo (n ext : Nat) (dependentesElevados refeicoesExternas : Bool) : Quadro :=
  let racio := if dependentesElevados then 6 else 10
  let r := max 3 (ceilDiv n racio)
  { tecnicoSuperiorSocial := 1, psicologoTempoParcial := 1,
    tecnicosReabilitacao := 2 + (if 5 ≤ ext ∧ ext ≤ 15 then 1 else 0),
    auxiliar := 1, monitores := r, ajudantesAcaoDireta := r,
    cozinheiro := if refeicoesExternas then 0 else 1, ajudanteCozinha := if refeicoesExternas then 0 else 1 }

/-- Source: Portaria 70/2021 [decreto] art. 22 n.º 3 (vigor 2026-07-14). "Mais de 20 %" of the persons highly
dependent (counts). -/
def dependenciaElevada (dependentes total : Nat) : Bool := decide (5 * dependentes > total)

/-- The full unit needs 3 monitors; with high dependency 5; with the 3 exceptional places of art. 6 n.º 7, 4.
Only 1 to 4 external persons trigger no reinforcement. -/
theorem staff_cases :
    (quadroMinimo 30 0 false false).monitores = 3 ∧ (quadroMinimo 30 0 true false).monitores = 5 ∧
    (quadroMinimo 33 0 false false).monitores = 4 ∧
    (quadroMinimo 30 4 false false).tecnicosReabilitacao = 2 ∧
    (quadroMinimo 30 5 false false).tecnicosReabilitacao = 3 ∧ dependenciaElevada 6 30 = false ∧
    dependenciaElevada 7 30 = true := by decide

/-- Staff never falls below the n.º 2 minimum of three monitors. -/
theorem monitores_ge_3 (n e : Nat) (d k : Bool) : 3 ≤ (quadroMinimo n e d k).monitores :=
  Nat.le_max_left _ _

/-- Source: Portaria 70/2021 [decreto] art. 28 n.ºs 1–3 (vigor 2026-07-14). The internal regulation must exist and
be handed over at contract; any change must be communicated to the person, the legal representative and ISS at
least 30 days before it enters into force. -/
def alteracaoRegulamentoTempestiva (comunicacao vigor : Date) : Bool :=
  decide (comunicacao.toDays + 30 ≤ vigor.toDays)

/-- Source: Portaria 70/2021 [decreto] art. 34 (vigor 2026-07-14). ISS proposes the national adequacy plan within six
months of entry into force; implementation must end at most 24 months after its approval. -/
def prazosPlanoAdequacao (entradaVigor aprovacao : Date) : Date × Date :=
  (addMonths entradaVigor 6, addMonths aprovacao 24)

/-! ## Portaria 83/2021 (cannabis) -/

/-- Source: Portaria 83/2021 [decreto] art. 3 n.º 2 a) (vigor 2023-03-04). Industrial cultivation: the request reaches
DGAV by 31 July of the cultivation year and at least 20 days before the planned sowing. -/
def pedidoIndustrialTempestivo (anoCultivo : Nat) (pedido sementeira : Date) : Bool :=
  decide (pedido ≤ ⟨anoCultivo, 7, 31⟩) && decide (pedido.toDays + 20 ≤ sementeira.toDays)

/-- Source: Portaria 83/2021 [decreto] art. 3 n.º 2 c)–e) (vigor 2023-03-04). Only varieties in the Common Catalogue
with THC ≤ 0,3 % (milli-percent), with an official THC declaration, from certified properly packed seed. -/
def variedadeAdmitida (noCatalogo declaracaoTHC sementeCertificada : Bool) (thc : Rate) : Bool :=
  noCatalogo && declaracaoTHC && sementeCertificada && decide (thc ≤ 300)

/-- Source: Portaria 83/2021 [decreto] art. 3 n.º 2 f) (vigor 2023-03-04). Seed invoices and official labels are kept
for at least one year (from the sowing). -/
def conservarFaturasAte (sementeira : Date) : Date := addMonths sementeira 12

/-- Source: Portaria 83/2021 [decreto] art. 3-A n.º 1 (vigor 2022-01-06). Industrial cultivation only outdoors, by
sowing, no transplant, no phase under cover; total area ≥ 0,5 ha (m²); seed density ≥ 30 kg/ha (grams). -/
def cultivoIndustrialConforme (arLivre transplante estufa : Bool) (areaM2 sementeG : Nat) : Bool :=
  arLivre && !transplante && !estufa && decide (5000 ≤ areaM2) && decide (30 * areaM2 ≤ sementeG * 10)

/-- 0,5 ha needs at least 15 kg of seed. -/
theorem min_seed_half_ha : cultivoIndustrialConforme true false false 5000 15000 = true ∧
    cultivoIndustrialConforme true false false 5000 14999 = false := by decide

/-- Source: Portaria 83/2021 [decreto] art. 3-A n.ºs 2–3 (vigor 2022-01-06). No transport of flowering tops outside
the holding; leftover seed from an opened package cannot be used in the following year. -/
def usoSementeSobranteAdmitido (embalagemAberta : Bool) (anoAquisicao anoUso : Nat) : Bool :=
  !(embalagemAberta && decide (anoAquisicao < anoUso))

def transporteSumidadesAdmitido (paraForaDaExploracao : Bool) : Bool := !paraForaDaExploracao

inductive DestinoEmbalagem | manter | devolver | destruir | alimentacao
  deriving DecidableEq, Repr

/-- Source: Portaria 83/2021 [decreto] art. 3-A n.º 4 (vigor 2022-01-06). Packages tied to a refused request keep their
seal; if the refusal was not about the packages they may be kept (and reused in another request); otherwise they may
be returned, destroyed, or used as food/feed only if untreated with plant-protection products. -/
def destinoAdmitido (fechoOriginal motivoEmbalagens tratadas : Bool) : DestinoEmbalagem → Bool
  | .manter => fechoOriginal && !motivoEmbalagens
  | .devolver | .destruir => fechoOriginal && motivoEmbalagens
  | .alimentacao => fechoOriginal && motivoEmbalagens && !tratadas

/-- Source: Portaria 83/2021 [decreto] art. 3-A n.º 4 b) (vigor 2022-01-06). Proof of the destiny kept at least three
years. -/
def conservarProvaDestinoAte (destino : Date) : Date := addMonths destino 36

inductive AtividadeCanabis | cultivo | fabrico | armazenamento | distribuicaoGrosso | investigacao
  deriving DecidableEq, Repr

/-- Source: Portaria 83/2021 [decreto] art. 7 n.ºs 2, 3, 5, 6 (vigor 1900-01-01). Security of premises: for
cultivation, manufacture, storage and wholesale, restricted access, perimeter CCTV keeping images 30 days, intrusion
detection of grade ≥ 3, connection to a control centre, and a permanent guard if the centre is the operator's own;
research premises follow the pharmacy regime (input). -/
def segurancaConforme (a : AtividadeCanabis) (acessoRestrito cctv : Bool) (diasImagens grauIntrusao : Nat)
    (ligadoCentral centralPropria vigilantePermanente regimeFarmacia : Bool) : Bool :=
  match a with
  | .investigacao => regimeFarmacia
  | _ => acessoRestrito && cctv && diasImagens == 30 && decide (3 ≤ grauIntrusao) && ligadoCentral &&
         (!centralPropria || vigilantePermanente)

inductive Decisao | indeferir | prosseguir
  deriving DecidableEq, Repr

/-- Source: Portaria 83/2021 [decreto] art. 8 n.ºs 1–3 (vigor 1900-01-01). Opinion deadlines (CPA count from the
request): SICAD 30 days, GPP/DGAV/IAPMEI/PJ 10 days (day numbers). -/
def prazosPareceres (C : Cal) (pedido : Date) : Nat × Nat :=
  (cpaEnd C false pedido.toDays 30, cpaEnd C false pedido.toDays 10)

/-- Source: Portaria 83/2021 [decreto] art. 8 n.ºs 2–3 (vigor 1900-01-01). Without a favourable SICAD opinion INFARMED
must refuse; the other opinions are not binding. -/
def decisaoPareceres (sicadFavoravel : Bool) (_outrosFavoraveis : List Bool) : Decisao :=
  if sicadFavoravel then .prosseguir else .indeferir

theorem sicad_binding (o : List Bool) : decisaoPareceres false o = .indeferir ∧
    decisaoPareceres true o = .prosseguir := ⟨rfl, rfl⟩

/-- Source: Portaria 83/2021 [decreto] art. 10 n.º 1 (vigor 2022-01-06). Inspection must be requested within six months
of the aptness notice, extendable (justified and authorised) at most twice by equal periods (reading A). -/
def prazoVistoriaA (notificacao : Date) (prorrogacoes : Nat) : Date :=
  addMonths notificacao (6 * (1 + min prorrogacoes 2))

/-- Source: Portaria 83/2021 [decreto] art. 10 n.º 6 (vigor 2022-01-06). Reading B: INFARMED may extend further in
justified cases, without a cap on the number of extensions. -/
def prazoVistoriaB (notificacao : Date) (prorrogacoes : Nat) : Date :=
  addMonths notificacao (6 * (1 + prorrogacoes))

theorem inspection_readings_differ :
    prazoVistoriaA ⟨2025, 1, 15⟩ 3 = ⟨2026, 7, 15⟩ ∧ prazoVistoriaB ⟨2025, 1, 15⟩ 3 = ⟨2027, 1, 15⟩ := by decide

/-- Source: Portaria 83/2021 [decreto] art. 10 n.ºs 2–4, 7 (vigor 2022-01-06). Authorisation is issued when the
premises comply; for manufacture an industrial licence is required unless only primary processing (cutting, drying)
is done; for art. 7 n.º 2 activities the PSP inspection must have taken place and be positive. -/
def autorizacaoEmitida (instalacoesConformes fabrico soProcessamentoPrimario licencaIndustrial
    atividadeArt7n2 inspecaoPSPConforme : Bool) : Bool :=
  instalacoesConformes && (!fabrico || soProcessamentoPrimario || licencaIndustrial) &&
  (!atividadeArt7n2 || inspecaoPSPConforme)

/-- Source: Portaria 83/2021 [decreto] art. 11 n.ºs 3–4 (vigor 1900-01-01). DGAV decides industrial cultivation
notifications within 10 days (CPA count) and informs IFAP of grants and refusals. -/
def prazoDecisaoDGAV (C : Cal) (notificacao : Date) : Nat := cpaEnd C false notificacao.toDays 10

/-- Source: Portaria 83/2021 [decreto] art. 13 (vigor 1900-01-01). Holders of authorisations under DL 176/2006 and
DL 15/93 adopt the security measures within 90 days of entry into force. -/
def prazoTransitorioSeguranca (entradaVigor : Date) : Date := entradaVigor.addDays 90

/-- Source: Portaria 83/2021 [decreto] art. 14 (vigor 1900-01-01). In force the day after publication (2021-04-15). -/
def entradaVigor83 : Date := ⟨2021, 4, 16⟩

theorem transitional_deadline_2021 : prazoTransitorioSeguranca entradaVigor83 = ⟨2021, 7, 15⟩ := by decide +kernel

/-! ## Portaria 38-A/2023 -/

inductive Colocacao | respostaSocialPermanente | unidadeIntermedia | setorPrivado | aguarda
  deriving DecidableEq, Repr

/-- Source: Portaria 38-A/2023 [corpo] art. 5 n.ºs 4–5 (vigor 2026-01-21). Placement order: a permanent place in the
most adequate response contracted with the social sector; failing that, an intermediate unit or bed (transitory);
private-sector places only when social places are exhausted and no intermediate place exists. -/
def colocacao (vagaSocial vagaIntermedia vagaPrivada : Bool) : Colocacao :=
  if vagaSocial then .respostaSocialPermanente
  else if vagaIntermedia then .unidadeIntermedia
  else if vagaPrivada then .setorPrivado
  else .aguarda

theorem private_only_last (i p : Bool) :
    colocacao true i p = .respostaSocialPermanente ∧
    (colocacao false i p = .setorPrivado → i = false ∧ p = true) := by
  cases i <;> cases p <;> simp [colocacao]

/-- Source: Portaria 38-A/2023 [corpo] art. 5 n.ºs 7–8 (vigor 2026-01-21). The receiving institution answers the ISS
referral within two working days of receiving all the information (day number); initial transport by the referring
SNS hospital. -/
def prazoRespostaReferenciacao (C : Cal) (partilha : Date) : Nat := addWorkingDays C partilha 2

/-- Source: Portaria 38-A/2023 [corpo] art. 5-B n.º 3 b)–c) (vigor 2026-01-21). Staff of an intermediate unit: the ERPI
staff for 20 residents (`base20`, per category), proportionally adjusted above 20 (rounded up). -/
def quadroUnidadeIntermedia (base20 utentes : Nat) : Nat :=
  if utentes ≤ 20 then base20 else ceilDiv (base20 * utentes) 20

theorem staff_proportional_mono (b u : Nat) : b ≤ quadroUnidadeIntermedia b u := by
  unfold quadroUnidadeIntermedia ceilDiv
  split
  · omega
  · have h : b * 20 ≤ b * u := Nat.mul_le_mul_left b (by omega)
    apply (Nat.le_div_iff_mul_le (by decide)).2
    omega

/-- Source: Portaria 38-A/2023 [corpo] art. 5-B n.ºs 3, 6 (vigor 2026-01-21). Operation requires ISS prior
authorisation, all requirements met cumulatively; ISS decides within 15 days of receipt (CPA count, day number). -/
def prazoDecisaoISS (C : Cal) (rececao : Date) : Nat := cpaEnd C false rececao.toDays 15

def unidadeIntermediaPodeFuncionar (areasAnexo quadroERPI autorizacaoISS : Bool) : Bool :=
  areasAnexo && quadroERPI && autorizacaoISS

/-- Source: Portaria 38-A/2023 [corpo] art. 6 n.ºs 4–5 (vigor 2026-01-21). Converted social-sector places, even unused,
stay reserved and are paid at 40 % of the comparticipação for six months (month index from conversion); an
institution that refuses admission while having a place loses it. -/
def pagamentoReserva (valor : Cents) (mesDesdeConversao : Nat) (ocupada recusouAcolhimento : Bool) : Cents :=
  if ocupada || recusouAcolhimento || 6 ≤ mesDesdeConversao then 0 else valor * 40000 / 100000

/-- Source: Portaria 38-A/2023 [corpo] art. 6 n.º 3 (vigor 2026-01-21). Window to opt for the art. 5-B regimes: three
months from the entry into force of the portaria. -/
def janelaAfetacao (entradaVigor : Date) : Date := addMonths entradaVigor 3

/-- Source: Portaria 38-A/2023 [corpo] art. 10 (vigor 1900-01-01). In force on signature: 1 February 2023
(Assinatura). -/
def entradaVigor38A : Date := ⟨2023, 2, 1⟩

/-- Note: read literally, the n.º 3 window closed before art. 5-B (in force 2026-01-21) existed. -/
theorem conversion_window_closed :
    janelaAfetacao entradaVigor38A = ⟨2023, 5, 1⟩ ∧ janelaAfetacao entradaVigor38A < ⟨2026, 1, 21⟩ := by decide +kernel

inductive PagadorMedicamentos | pessoaOuFamilia | hospitalSNS
  deriving DecidableEq, Repr

/-- Source: Portaria 38-A/2023 [corpo] art. 6 n.º 8 (vigor 2026-01-21). Medicines are paid by the person or family,
or by the referring SNS hospital when there is no significant family support or sufficient income. -/
def pagadorMedicamentos (suporteFamiliar rendimentoSuficiente : Bool) : PagadorMedicamentos :=
  if !suporteFamiliar || !rendimentoSuficiente then .hospitalSNS else .pessoaOuFamilia

/-- Source: Portaria 38-A/2023 [corpo] art. 6 n.ºs 1, 9 a)–b) (vigor 2026-01-21). Monthly social-security payment
for an intermediate place: ERPI average real cost plus the Compromisso majoração, minus the family contribution
(art. 7, input); additional SNS care is billed separately. -/
def comparticipacaoIntermedia (custoMedioERPI majoracao comparticipacaoFamiliar : Cents) : Cents :=
  custoMedioERPI + majoracao - comparticipacaoFamiliar

/-- Source: Portaria 38-A/2023 [corpo] art. 8 (vigor 2026-01-21). Stay in an intermediate unit: at most six months,
renewable once for six more in exceptional cases; ISS must determine the permanent solution at the latest in the
month before the maximum term. -/
def duracaoMaxima (renovacaoExcecional : Bool) : Nat := if renovacaoExcecional then 12 else 6

def termoPermanencia (entrada : Date) (renovacaoExcecional : Bool) : Date :=
  addMonths entrada (duracaoMaxima renovacaoExcecional)

def determinarSolucaoAte (entrada : Date) (renovacaoExcecional : Bool) : Date :=
  addMonths entrada (duracaoMaxima renovacaoExcecional - 1)

/-- Source: Portaria 38-A/2023 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The quarterly execution report (quarter 1–4 of
year `y`) is due by day 10 of the month after the quarter. -/
def prazoRelatorioTrimestral (y q : Nat) : Date :=
  if q ≥ 4 then ⟨y + 1, 1, 10⟩ else ⟨y, 3 * q + 1, 10⟩

theorem q4_report_next_year : prazoRelatorioTrimestral 2026 4 = ⟨2027, 1, 10⟩ ∧
    prazoRelatorioTrimestral 2026 1 = ⟨2026, 4, 10⟩ := by decide

end Law.Acts.Varios.P1877
