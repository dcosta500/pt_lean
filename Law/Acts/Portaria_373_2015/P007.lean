import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 373/2015 (training schools and courses of nadador-salvador profissional): certification of the EFNSP,
# admission, examinations, validity of certificates and cards, transitional rules

## Articles formalized
6 (90-day period for the Manual de Certificação), 10 (initial application: elements, designation, 30 business days
to complete or liminary rejection), 11 (90 business days to validate; at most 180 days from validation to the
inspection), 12 (inspections: three technicians, 60 days to correct, refusal), 14 (tacit approval after 180 days),
18 (revocation with a 120-day cure period), 19 (caducidade), 23 (technical director: 3 years, 15-day notice),
24 (training department head), 28 (minimum facilities), 31 (admission requirements), 32 (admission tests),
34 (maintenance of the formador certification), 36 (attendance, 15 % absence ground), 37 and 38 (examinations: 75 %
per test, repetition in 10 business days, new course after a second failure), 41 (30 business days to decide
complaints), 42 (provisional licence of 6 months), 44 (request 30 days before a course), 46 (transition from
DL 118/2008 certificates), 51 (card valid 3 years), 55 (transitional rules).

## Modelling choices and readings
* Days are `Date.toDays` numbers. "Dias úteis" are counted with `Law.Prazos.addC` on the business days of a calendar
  `C : Cal` (start day excluded). The portaria does not say how plain "dias" are counted, so those periods take a
  `DayKind` input (`cal`: consecutive days; `biz`: business days); "dias consecutivos" (18 n.º 2) is always `cal`.
  Months and years use `Law.Prazos.addMonths` ("um ano" = 12, "três anos" = 36 months).
* Entry into force: art. 56 "no dia seguinte à sua publicação"; the batch header gives publication on 2015-10-20
  (DR n.º 205/2015), so 2015-10-21.
* 12 n.ºs 5–6: an applicant who does not request the new inspection within the 60 days is read as keeping the
  divergences, so the application is refused.
* 18: n.º 2 is read as applying inside n.º 1 ("sem prejuízo dos números seguintes"): only a breach that compromises
  the activity decisively leads to revocation, and a first, curable breach only after the 120-day cure fails.
* 31 n.º 1 a): "maior de idade" is having completed 18 years (CC art. 122, read from the DB).
* 34 n.º 2: "o comprovativo do mínimo das três formações anteriormente enumeradas" has two readings: at least three
  attendances of any of the kinds of n.º 1 (A, main) or at least one of each of the three kinds (B). A is weaker
  (`formador34_readings_differ`). Kept as a note.
* 36 n.º 3 b) gives a ground for exclusion; the decision is the technical director's (`decisaoDiretor` input).
* 28 n.º 2 a): area in hundredths of m²; pool sizes in cm.

## Findings
* `tacit14_before_inspection11`: depends on the reading. By art. 11 the ISN «dispõe de 90 dias úteis
  para validar o requerimento e agendar a vistoria» (n.º 1), and from there to the inspection «não
  pode resultar período de tempo superior a 180 dias» (n.º 2). By art. 14 n.º 2 the application
  «considera-se tacitamente deferido caso a decisão não for proferida no prazo de 180 dias», counted
  from its delivery with proof of the fee (n.º 3).
  - If the periods of art. 11 can be used in full while the one of art. 14 keeps running, the last
    inspection day falls after the tacit approval, for every calendar and either counting of plain
    "dias": an EFNSP can be certified without inspection although the ISN kept every deadline of
    art. 11. This needs all the periods to be used up and none suspended; the portaria provides for
    no suspension.
  - If the periods of art. 11 are only maxima, and the ISN must inspect in time to decide within the
    180 days, or if that period is suspended during the corrections asked of the applicant (art. 12
    n.º 5), the articles fit together. No defect. No theorem encodes this reading.
* `caducidade19_overrides_cure18`: depends on the reading. Art. 19 n.º 1 c) makes «O incumprimento
  dos requisitos do referencial de certificação» a cause of caducidade, with no qualification. Art.
  18 sends the same breach to revocation only «quando comprometa de forma determinante a prossecução
  da atividade» (n.º 1) and, for a first curable breach, only after a failed cure of 120 days (n.ºs
  2 and 4).
  - If c) is applied to the letter, it reaches any breach: those that art. 18 protects (not
    decisive, or cured in time) still make the certification lapse.
  - If c) supposes the definitive breach, not corrected under art. 18, the two articles fit
    together. No defect. No theorem encodes this reading.

## Notes (not findings)
* 12 n.º 7 and 14 n.º 1 have identical text (redundant).
* 46 n.º 2 repeats the hours of 31 n.º 2 b) and also requires the coordinator course with aproveitamento, so it adds
  nothing beyond the normal route, except that the transitional waiver of 55 n.º 3 is not mentioned for it.
* 55 n.ºs 1 and 3 are spent: their windows ended on 2016-10-21 and 2018-10-21 (`art55_spent`).
* 6 n.º 2: the 90 days run "após ouvida a CTSA"; the period binds the ISN director only.

## Left out
6 n.ºs 1 and 3, 10 n.ºs 1, 4, 7, 8, 11, 12 n.ºs 1, 3–4, 23 n.º 3, 24 n.ºs 1, 4, 28 n.ºs 1, 3 and the material list of
n.º 4, 34 n.º 3, 36 n.ºs 2, 5, 37 n.ºs 1–2, 5–6, 38 n.º 1, 41 n.º 1, 42 n.º 1 (competences, lists and procedure with
nothing to decide).
-/

namespace Law.Acts.Portaria_373_2015.P007

open Law Law.Prazos

/-- How plain "dias" are counted (the portaria does not say). -/
inductive DayKind | cal | biz
  deriving DecidableEq, Repr

/-- End day of a period of `n` days of kind `k` started on day `s` (start day excluded). -/
def dEnd (C : Cal) : DayKind → Nat → Nat → Nat
  | .cal, s, n => s + n
  | .biz, s, n => addC C.biz s n

theorem dEnd_ge (C : Cal) (k : DayKind) (s n : Nat) : s + n ≤ dEnd C k s n := by
  cases k
  · exact Nat.le_refl _
  · exact addC_ge _ _ _

/-- Source: Portaria 373/2015 [corpo] art. 56 (vigor 1900-01-01). Entry into force: the day after publication
(published 2015-10-20). -/
def entradaEmVigor : Date := ⟨2015, 10, 21⟩

/-! ## Art. 6 — Manual de Certificação -/

/-- Source: Portaria 373/2015 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Last day for the ISN director's despacho
defining the Manual de Certificação: 90 days after the CTSA is heard. -/
def manualPrazo (C : Cal) (k : DayKind) (ctsaOuvida : Nat) : Nat := dEnd C k ctsaOuvida 90

/-! ## Art. 10 — initial application -/

/-- Elements accompanying the application (10 n.º 2). -/
structure Requerimento where
  identificacao : Bool          -- a) incl. officers of a legal person
  cursosEPlanos : Bool          -- b)
  corpoFormadores : Bool        -- c)
  localizacao : Bool            -- d)
  instalacoesProprias : Bool    -- pools / track belong to the EFNSP
  comprovativoCedencia : Bool   -- e)
  regulamentoInterno : Bool     -- f)
  pessoaColetiva : Bool
  certidaoEscritura : Bool      -- n.º 5
  designacao : String           -- n.º 6

/-- The mandatory prefix of the designation (10 n.º 6). -/
def prefixoEFNSP : String := "Escola de Formação de Nadador-salvador Profissional"

/-- Source: Portaria 373/2015 [corpo] art. 10 n.ºs 2, 5, 6 (vigor 1900-01-01). The application is complete:
elements a)–f) (e) only when pools or track are ceded or used under protocol), the deed for a legal person, and a
designation starting with «Escola de Formação de Nadador-salvador Profissional». -/
def requerimentoCompleto (r : Requerimento) : Bool :=
  r.identificacao && r.cursosEPlanos && r.corpoFormadores && r.localizacao &&
  (r.instalacoesProprias || r.comprovativoCedencia) && r.regulamentoInterno &&
  (!r.pessoaColetiva || r.certidaoEscritura) && prefixoEFNSP.isPrefixOf r.designacao

/-- Source: Portaria 373/2015 [corpo] art. 10 n.º 3 (vigor 1900-01-01). The track requirement is met by an athletics
track or another flat, measurable place fit for running. -/
def pistaEquivalente (pista localPlanoMensuravelCorrida : Bool) : Bool := pista || localPlanoMensuravelCorrida

/-- Source: Portaria 373/2015 [corpo] art. 10 n.ºs 9–10 (vigor 1900-01-01). After notification of an incomplete
application, the applicant has at most 30 business days to complete it; otherwise liminary rejection.
`completado = some d` is the day it was completed. -/
def rejeicaoLiminar (C : Cal) (notificacao : Nat) (completado : Option Nat) : Bool :=
  match completado with
  | none => true
  | some d => decide (addC C.biz notificacao 30 < d)

/-! ## Arts. 11, 12, 14 — validation, inspection, decision -/

/-- Source: Portaria 373/2015 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Last day to validate the application and
schedule the inspection: 90 business days after receipt. -/
def validacaoPrazo (C : Cal) (rececao : Nat) : Nat := addC C.biz rececao 90

/-- Source: Portaria 373/2015 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Last day for the inspection: 180 days after
validation. -/
def vistoriaPrazo (C : Cal) (k : DayKind) (validacao : Nat) : Nat := dEnd C k validacao 180

/-- Source: Portaria 373/2015 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The inspection team: three ISN technicians,
all competent in rescue and bather assistance. -/
def equipaVistoriaValida (competentes : List Bool) : Bool :=
  competentes.length == 3 && competentes.all id

/-- Source: Portaria 373/2015 [corpo] art. 12 n.ºs 5–6 (vigor 1900-01-01). After an inspection finding
divergences, the applicant has 60 days to correct and must request a new inspection within them; the application
is refused if no request comes in time or the divergences remain. -/
def indeferimento12 (C : Cal) (k : DayKind) (notificacao : Nat) (pedidoNovaVistoria : Option Nat)
    (divergenciasMantidas : Bool) : Bool :=
  match pedidoNovaVistoria with
  | none => true
  | some d => decide (dEnd C k notificacao 60 < d) || divergenciasMantidas

/-- Source: Portaria 373/2015 [corpo] art. 14 n.ºs 2–3 (vigor 1900-01-01). The application is tacitly approved if
no decision comes within 180 days from its delivery with proof of payment of the fee. Returns whether tacit
approval occurred by day `hoje`. -/
def deferimentoTacito (C : Cal) (k : DayKind) (entregaComTaxa : Nat) (decisao : Option Nat) (hoje : Nat) : Bool :=
  let fim := dEnd C k entregaComTaxa 180
  decide (fim < hoje) && match decisao with
    | none => true
    | some d => decide (fim < d)

/-- Finding that depends on the reading: if the periods of art. 11 can be used in full (90 business
days to validate, then 180 days) while the 180 days of art. 14 keep running, the last inspection day
is strictly after the tacit approval, for every calendar and either counting of plain "dias". If the
periods of art. 11 are only maxima, or the one of art. 14 is suspended during corrections, there is
no defect. -/
theorem tacit14_before_inspection11 (C : Cal) (k : DayKind) (s : Nat) :
    dEnd C k s 180 < vistoriaPrazo C k (validacaoPrazo C s) := by
  unfold vistoriaPrazo validacaoPrazo
  cases k
  · have := addC_ge C.biz s 90
    simp only [dEnd]; omega
  · simp only [dEnd]
    rw [← addC_add]
    exact addC_strict _ _ (by decide)

/-- Concretely, with no suspension: if the ISN holds the inspection on the last day art. 11 allows
and has not decided before, the application was already tacitly approved on that day. -/
theorem tacit14_at_inspection (C : Cal) (k : DayKind) (s : Nat) :
    deferimentoTacito C k s none (vistoriaPrazo C k (validacaoPrazo C s)) = true := by
  have := tacit14_before_inspection11 C k s
  simp [deferimentoTacito, this]

/-! ## Arts. 18, 19 — revocation and caducidade -/

/-- Facts about a breach by an EFNSP. -/
structure Incumprimento where
  referencial : Bool          -- breach of the referencial requirements
  dever : Bool                -- breach of a duty of the EFNSP
  comprometeDeterminante : Bool
  repeteAuditoriaAnterior : Bool
  regularizavel : Bool
  regularizadaNoPrazo : Bool  -- verified by vistoria within the 120 days (n.º 3)

/-- Source: Portaria 373/2015 [corpo] art. 18 n.º 2 (vigor 1900-01-01). A first, curable breach gets a cure period:
120 consecutive days. -/
def prazoRegularizacao (inicio : Nat) : Nat := inicio + 120

/-- Source: Portaria 373/2015 [corpo] art. 18 n.ºs 1, 2, 4 (vigor 1900-01-01). Revocation: a breach of the
referencial or of a duty that compromises the activity decisively; when it does not repeat an irregularity of a
previous audit and can be cured, only if not cured within the 120 days. -/
def revogacao18 (i : Incumprimento) : Bool :=
  (i.referencial || i.dever) && i.comprometeDeterminante &&
    (if !i.repeteAuditoriaAnterior && i.regularizavel then !i.regularizadaNoPrazo else true)

/-- Source: Portaria 373/2015 [corpo] art. 19 n.º 1 (vigor 1900-01-01). Caducidade: a) extinction without
transfer of the title; b) no training activity in two consecutive years (`semAtividade y` for the years of the
certification); c) breach of the referencial requirements. -/
def caducidade19 (extintaSemTransmissao : Bool) (atividade : Nat → Bool) (anos : List Nat)
    (incumprimentoReferencial : Bool) : Bool :=
  extintaSemTransmissao || anos.any (fun y => !atividade y && !atividade (y + 1)) || incumprimentoReferencial

/-- A cured first breach is never revoked under art. 18. -/
theorem revogacao18_cured (i : Incumprimento) (h1 : i.repeteAuditoriaAnterior = false)
    (h2 : i.regularizavel = true) (h3 : i.regularizadaNoPrazo = true) : revogacao18 i = false := by
  simp [revogacao18, h1, h2, h3]

/-- Finding that depends on the reading: if 19 n.º 1 c) is applied to the letter, every breach of
the referencial makes the certification lapse, including those that art. 18 does not allow to be
revoked (not decisive, or cured within the 120 days). If c) supposes a breach not corrected under
art. 18, there is no defect. -/
theorem caducidade19_overrides_cure18 (i : Incumprimento) (h : i.referencial = true)
    (atv : Nat → Bool) (anos : List Nat) :
    caducidade19 false atv anos i.referencial = true := by
  simp [caducidade19, h]

theorem caducidade19_overrides_cure18_witness :
    let i : Incumprimento := ⟨true, false, true, false, true, true⟩
    revogacao18 i = false ∧ caducidade19 false (fun _ => true) [] i.referencial = true := by
  decide

/-! ## Arts. 23, 24 — technical director and training department -/

/-- Source: Portaria 373/2015 [corpo] art. 23 n.º 4 (vigor 1900-01-01). The technical director holds the
nadador-salvador formador qualification with at least 3 years in that category. -/
def diretorTecnicoQualificado (formador : Bool) (anosComoFormador : Nat) : Bool :=
  formador && decide (3 ≤ anosComoFormador)

/-- Source: Portaria 373/2015 [corpo] art. 23 n.º 5 (vigor 1900-01-01). A change of technical director is notified to
the ISN within 15 days from the new director's start. -/
def comunicacaoDiretorNoPrazo (C : Cal) (k : DayKind) (inicioFuncoes comunicacao : Nat) : Bool :=
  decide (comunicacao ≤ dEnd C k inicioFuncoes 15)

/-- Source: Portaria 373/2015 [corpo] art. 24 n.ºs 2–3 (vigor 1900-01-01). The training department is headed by a
formador with at least 3 years in the category; in an EFNSP that is a natural person, by the technical director
(art. 23 n.º 2: the designated member of the direction). -/
def chefeDepartamentoValido (pessoaSingular chefeEDiretorTecnico formador : Bool) (anosComoFormador : Nat) : Bool :=
  (!pessoaSingular || chefeEDiretorTecnico) && formador && decide (3 ≤ anosComoFormador)

/-! ## Art. 28 — facilities -/

/-- Minimum facilities (28 n.º 2); areas in hundredths of m², lengths in cm. -/
structure Instalacoes where
  areaSalaCentiM2 : Nat
  formandos : Nat
  piscinaComprimentoCm : Nat
  piscinaLarguraCm : Nat
  piscinaProfundidadeCm : Nat
  pistaOuEquivalente : Bool
  acessoPraia : Bool
  transportesPraiaPorCurso : Nat

/-- Source: Portaria 373/2015 [corpo] art. 28 n.º 2 a), d) (vigor 1900-01-01). Theory room of 2 m² per trainee;
pool of at least 25 m × 12,5 m and 2 m deep; measurable track or equivalent; beach access or transport at least
3 times per course. -/
def instalacoesMinimas (i : Instalacoes) : Bool :=
  decide (200 * i.formandos ≤ i.areaSalaCentiM2) &&
  decide (2500 ≤ i.piscinaComprimentoCm) && decide (1250 ≤ i.piscinaLarguraCm) &&
  decide (200 ≤ i.piscinaProfundidadeCm) && i.pistaOuEquivalente &&
  (i.acessoPraia || decide (3 ≤ i.transportesPraiaPorCurso))

/-- The maximum class size is the room area divided by 2 m². -/
theorem instalacoes_capacidade (i : Instalacoes) (h : instalacoesMinimas i = true) :
    i.formandos ≤ i.areaSalaCentiM2 / 200 := by
  simp [instalacoesMinimas] at h
  exact (Nat.le_div_iff_mul_le (by decide)).2 (by omega)

/-! ## Arts. 31, 55 n.º 3 — admission -/

/-- Source: DL 47344/1966 [anexo] art. 122 (vigor 1978-04-01). Minor: not yet completed 18 years. -/
def maiorDeIdade (anosCompletos : Nat) : Bool := decide (18 ≤ anosCompletos)

/-- Source: Portaria 373/2015 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Admission to the nadador-salvador course:
of age on the day of the admission tests, medical certificate, compulsory schooling, documents on professional
activity, Portuguese and English. -/
def admissaoNS (idadeNaProva : Nat) (atestado escolaridade documentos linguas : Bool) : Bool :=
  maiorDeIdade idadeNaProva && atestado && escolaridade && documentos && linguas

/-- Source: Portaria 373/2015 [corpo] art. 55 n.º 3 (vigor 1900-01-01). For three years after entry into force the
hours of 31 n.ºs 2 b) and 3 b) count regardless of where they were worked. -/
def periodoTransitorio (d : Date) : Bool := decide (d < addMonths entradaEmVigor 36)

/-- Source: Portaria 373/2015 [corpo] art. 31 n.º 2 (vigor 1900-01-01), with art. 55 n.º 3. Admission to the
coordinator course: nadador-salvador course, 2000 hours as nadador-salvador, 1000 of them on a sea beach (beach
condition waived during the transitional period). -/
def admissaoCoordenador (d : Date) (cursoNS : Bool) (horas horasPraia : Nat) : Bool :=
  cursoNS && decide (2000 ≤ horas) && (periodoTransitorio d || decide (1000 ≤ horasPraia))

/-- Source: Portaria 373/2015 [corpo] art. 31 n.º 3 (vigor 1900-01-01), with art. 55 n.º 3. Admission to the
formador course: coordinator course, 3500 hours as coordinator, 1500 of them on a sea beach (beach condition
waived during the transitional period). -/
def admissaoFormador (d : Date) (cursoCoord : Bool) (horasCoord horasPraia : Nat) : Bool :=
  cursoCoord && decide (3500 ≤ horasCoord) && (periodoTransitorio d || decide (1500 ≤ horasPraia))

/-- Source: Portaria 373/2015 [corpo] art. 31 n.ºs 4–7 (vigor 1900-01-01). Admission to an additional module: valid
nadador-salvador certification and the licence for the craft (nautical licence of at least "marinheiro" for jet skis
and small boats; driving licence of the class for 4x4 vehicles and quads). -/
def admissaoModulo (certificacaoValida cartaAdequada : Bool) : Bool := certificacaoValida && cartaAdequada

/-- The transitional waiver only widens admission. -/
theorem transitorio_mono (d d' : Date) (c : Bool) (h p : Nat) (ht : periodoTransitorio d = false)
    (hA : admissaoCoordenador d c h p = true) : admissaoCoordenador d' c h p = true := by
  simp only [admissaoCoordenador, ht, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at hA ⊢
  exact ⟨⟨hA.1.1, hA.1.2⟩, by simp [hA.2]⟩

/-! ## Art. 32 — admission tests -/

/-- Results of the admission tests (times in seconds, depth in cm). -/
structure ProvasAdmissao where
  livres100s : Nat
  subaquaticaS : Nat
  dorsal25Feito : Bool
  objetosApanhados : Nat
  profundidadeCm : Nat
  corrida2400s : Nat

/-- Source: Portaria 373/2015 [corpo] art. 32 (vigor 1900-01-01). Admission exam: 100 m free (not backstroke) in at
most 1 min 50 s; at least 20 s underwater; 25 m backstroke legs only; two objects from at least 2 m; 2400 m in at
most 14 min. -/
def aprovadoAdmissao (p : ProvasAdmissao) : Bool :=
  decide (p.livres100s ≤ 110) && decide (20 ≤ p.subaquaticaS) && p.dorsal25Feito &&
  decide (2 ≤ p.objetosApanhados) && decide (200 ≤ p.profundidadeCm) && decide (p.corrida2400s ≤ 840)

/-! ## Art. 34 — maintenance of the formador certification -/

/-- Kinds of training of 34 n.º 1. -/
inductive Formacao | isn | natacao | condicaoFisica
  deriving DecidableEq, Repr

/-- Source: Portaria 373/2015 [corpo] art. 34 n.ºs 1–2 (vigor 1900-01-01). Renewal of the formador certification,
reading A: requested before the end of validity, with proof of at least three trainings of the kinds of n.º 1
attended during the 5 years. -/
def renovacaoFormadorA (pedido fimValidade : Nat) (fs : List Formacao) : Bool :=
  decide (pedido < fimValidade) && decide (3 ≤ fs.length)

/-- Source: Portaria 373/2015 [corpo] art. 34 n.ºs 1–2 (vigor 1900-01-01). Reading B: one training of each kind. -/
def renovacaoFormadorB (pedido fimValidade : Nat) (fs : List Formacao) : Bool :=
  decide (pedido < fimValidade) && fs.contains .isn && fs.contains .natacao && fs.contains .condicaoFisica

/-- The readings differ: three ISN seminars satisfy reading A but not reading B. -/
theorem formador34_readings_differ :
    renovacaoFormadorA 0 1 [.isn, .isn, .isn] = true ∧ renovacaoFormadorB 0 1 [.isn, .isn, .isn] = false := by
  decide

/-! ## Art. 36 — attendance -/

/-- Source: Portaria 373/2015 [corpo] art. 36 n.º 3 b) (vigor 1900-01-01). Ground for exclusion: absences equal to or
above 15 % of the hours of the module or UFCD. -/
def faltasExcessivas (faltasHoras cargaHoras : Nat) : Bool := decide (15 * cargaHoras ≤ 100 * faltasHoras)

/-- Source: Portaria 373/2015 [corpo] art. 36 n.º 3 (vigor 1900-01-01). Exclusion by decision of the technical
director, on a serious act with dolo or mera culpa or on excessive absences. -/
def exclusao36 (atoGraveCulposo : Bool) (faltasHoras cargaHoras : Nat) (decisaoDiretor : Bool) : Bool :=
  decisaoDiretor && (atoGraveCulposo || faltasExcessivas faltasHoras cargaHoras)

/-- Source: Portaria 373/2015 [corpo] art. 36 n.º 1 (vigor 1900-01-01). Attendance is compulsory unless the trainee
holds the UFCD equivalence. -/
def presencaObrigatoria (equivalenciaUFCD : Bool) : Bool := !equivalenciaUFCD

/-! ## Arts. 37, 38 — examinations -/

/-- Source: Portaria 373/2015 [corpo] art. 38 n.º 2 (vigor 1900-01-01), with art. 37 n.º 7. Habilitado: at least
75 % in every test (scores on 0–100), all tests eliminatory. -/
def habilitadoExame (provas : List Nat) : Bool := provas.all (fun p => decide (75 ≤ p))

/-- Source: Portaria 373/2015 [corpo] art. 37 n.ºs 3–4 (vigor 1900-01-01). Qualified to work only after the
specific aptitude exam with "habilitado"; passing all modules does not suffice. -/
def podeExercer (aproveitamentoModulos : Bool) (provas : List Nat) : Bool :=
  aproveitamentoModulos && habilitadoExame provas

theorem modulos_nao_bastam : podeExercer true [74] = false := by decide

/-- Source: Portaria 373/2015 [corpo] art. 38 n.ºs 3, 5, 7 (vigor 1900-01-01). A failed candidate may request a
repeat within 10 business days of the failure; the ISN director decides (input `aceite`). -/
def repeticaoAdmissivel (C : Cal) (reprovacao pedido : Nat) (aceite : Bool) : Bool :=
  decide (pedido ≤ addC C.biz reprovacao 10) && aceite

/-- Source: Portaria 373/2015 [corpo] art. 38 n.ºs 4, 6 (vigor 1900-01-01). After a second consecutive failure the
candidate must attend a new course. -/
def novoCursoObrigatorio (reprovacoesConsecutivas : Nat) : Bool := decide (2 ≤ reprovacoesConsecutivas)

/-! ## Arts. 41, 42, 44 -/

/-- Source: Portaria 373/2015 [corpo] art. 41 n.º 2 (vigor 1900-01-01). The ISN director decides a complaint within
30 business days of receipt. -/
def reclamacaoPrazo (C : Cal) (rececao : Nat) : Nat := addC C.biz rececao 30

/-- Source: Portaria 373/2015 [corpo] art. 42 n.º 2 (vigor 1900-01-01). The provisional licence is valid for
6 months from issue, until the card is issued. -/
def licencaProvisoriaValida (emissao d : Date) (cartaoEmitido : Bool) : Bool :=
  !cartaoEmitido && decide (emissao ≤ d) && decide (d < addMonths emissao 6)

/-- Source: Portaria 373/2015 [corpo] art. 44 n.º 2 (vigor 1900-01-01). The authorisation request for a training
action is submitted at least 30 days before its planned start. -/
def pedidoAutorizacaoTempestivo (C : Cal) (k : DayKind) (pedido inicio : Nat) : Bool :=
  decide (dEnd C k pedido 30 ≤ inicio)

/-! ## Art. 46 — transition from DL 118/2008 -/

/-- Categories. -/
inductive Categoria | ns | coordenador | formador
  deriving DecidableEq, Repr

/-- Source: Portaria 373/2015 [corpo] art. 46 n.ºs 1, 3 (vigor 1900-01-01). Holders of DL 118/2008 certificates
move automatically to nadador-salvador profissional / formador. -/
def transicaoAutomatica (c : Categoria) : Option Categoria :=
  match c with
  | .ns => some .ns
  | .formador => some .formador
  | .coordenador => none

/-- Source: Portaria 373/2015 [corpo] art. 46 n.º 2 (vigor 1900-01-01). Equivalence to coordinator for a DL 118/2008
nadador-salvador: proof of 2000 hours, 1000 on a sea beach, and the coordinator course with aproveitamento. -/
def equivalenciaCoordenador (certificado118 : Bool) (horas horasPraia : Nat) (cursoCoordAprov : Bool) : Bool :=
  certificado118 && decide (2000 ≤ horas) && decide (1000 ≤ horasPraia) && cursoCoordAprov

/-! ## Arts. 51, 55 -/

/-- Source: Portaria 373/2015 [corpo] art. 51 (vigor 1900-01-01). The professional card is valid for 3 years. -/
def cartaoValido (emissao d : Date) : Bool := decide (emissao ≤ d) && decide (d < addMonths emissao 36)

/-- Source: Portaria 373/2015 [corpo] art. 55 n.º 1 (vigor 1900-01-01). An accredited entity with accreditation
running at publication has one year from entry into force to adapt. -/
def adaptacaoPrazo : Date := addMonths entradaEmVigor 12

/-- Source: Portaria 373/2015 [corpo] art. 55 n.º 2 (vigor 1900-01-01). The old card stays valid until its own
expiry. -/
def cartaoAntigoValido (validadeAntiga d : Date) : Bool := decide (d ≤ validadeAntiga)

/-- Both transitional windows of art. 55 ended before the DB snapshot. -/
theorem art55_spent :
    adaptacaoPrazo = ⟨2016, 10, 21⟩ ∧ addMonths entradaEmVigor 36 = ⟨2018, 10, 21⟩ ∧
    periodoTransitorio snapshot = false := by
  decide

end Law.Acts.Portaria_373_2015.P007
