import Law.Common
import Law.Prazos.Counting

/-!
# Lei 2/2008 (ingresso nas magistraturas, formação de magistrados, CEJ), arts. 4 – 51 (selected)

## Articles formalized
* 4 (CEJ activity year 1 Sep – 31 Jul, plan by 31 Jul, report by 31 Dec), 7 (councils' report by 1 July).
* 5 (general admission requirements, incl. the three degree routes of c)).
* 10 (aviso within 30 days of the despacho; mandatory contents), 11 (15-day application window, option,
  single comparticipação, dispensation), 12 (admitted list: 15 days, 5-day reclamation, 15-day decision),
  13 (jury composition: written ≥ 3, oral exactly 5 with 2 magistrates; oral jury integrity; 10-day notice).
* 16 (written phase: tests per concurso, ≥ 3 days apart, 3 h, ≥ 10 in each to reach the oral phase),
  17 (revision request: 72 h + 72 h + 5 days; refund on favourable decision; new jury), 18 (effects of revision),
  19 (oral phase: tests, ≤ 30 min each, ≥ 10 in all to reach the psychological exam),
  21 (psychological exam: ≥ 2 h, second exam, binding coincidence, cost rule, college of 3 from a list ≥ 7),
  23 (justified absences and the 24 h request), 24 (approval and exclusion).
* 28 (habilitação by graduation, deferral once, reserve: 3-year windows, new tests, 10-day declaration),
  29 (magistracy option: 5 days, allocation by graduation, 3 days, exclusion, later change and its extra training),
  30 (5-day location preference, reserve when refusing another location), 31 (auditor status: commission of
  service, bolsa = 50 % of index 100 or base pay of origin, effects of loss, seniority discount),
  33 (reimbursement of the bolsa), 35 (dates of the two cycles, 6-month extension), 42 (intercalar stage
  ≤ 4 weeks, ≥ 2 courts), 46 (aproveitamento ≥ 10, inaptidão, exclusion), 48 (3-day preference for 2nd-cycle
  placement), 51 (non-judicial stages sum ≤ two months).

## Modelling choices and readings
* General rule, art. 116 (vigor 2025-01-31): «Salvo disposição em contrário no regulamento interno,
  à contagem dos prazos referidos nesta lei aplica-se o disposto no Código do Procedimento
  Administrativo.» The regulamento interno of the CEJ is not in the DB, so an exception in it would
  not be seen here. By DL 4/2015 [anexo] art. 87 the day of the event is not counted (b)), the
  period is suspended on Saturdays, Sundays and holidays (c)), 24 hours are one day (e)), and an end
  on a day on which the service is closed moves to the next working day (f)).
* So "no prazo de k dias a contar de t" is `noPrazo C t k x`, with day numbers and a calendar `C`.
  The 10 days before a selection method (13 n.º 8) run back from it: at least ten counted days in
  `[notice, method)`, where the day of the notice may be one of them and the day of the method not.
* 24 hours (21 n.º 5, 23 n.º 3) are the counted day after the event. For the 72 hours of 17 n.º 4,
  CPA 87 e) names only 24 and 48 hours; the two readings are in `Leitura72`. Both skip the days of
  c), because n.º 4 says «no prazo de 72 horas». In art. 17 times are hours: hour `t` is in the day
  `t / 24`.
* Art. 23 n.º 3: the request is «a justificação da falta», in 24 hours «a contar da hora fixada para
  o início da aplicação do método de selecção». Before that hour there is no absence, so a request
  made on an earlier day is read as out of time. The alternative is that the 24 hours only fix the
  end, and an early request is valid. Only days are compared, not the hour of the same day.
* The fixed dates for an act of the service (4 n.ºs 2 and 3, 7) move if the service is closed on
  them. The dates of the cycles (35) do not: they are not periods for an act, and n.º 1 has its own
  rule for 4 January.
* Not periods of art. 116: the interval between tests (16 n.º 8), in running days; the three years
  of the reserve (28 n.ºs 5 and 7), the durations of the stages (42, 51) and the five years of 33.
* Calendar-fixed dates (4, 7, 35) use `Law.Date` (lexicographic order on `key`).
* Grades ("valores", 0 – 20) are in tenths of a valor: 10 valores = `100`.
* Judgment facts ("motivos especiais e razoavelmente atendíveis", "insuficiência económica", "falta de adequação",
  "motivo imprevisível e de força maior", the jury's decision on divergent exams, the director's acceptance of
  a justification) are `Bool` inputs.
* Art. 4 n.º 3: the report on the activity year starting 1 Sep `y` is read as due 31 Dec `y + 1` (the first
  31 December after the year closes).
* Art. 16 n.º 8: "intervalo mínimo de três dias entre si" is read as a difference of ≥ 3 between test days.
* Art. 31 n.º 7: index 100 of the judicial scale is a parameter in cents; the bolsa is ⌊50 %⌋ of it.
* Art. 51 n.º 3: "dois meses" is a parameter in days (`twoMonthsDays`).
* Art. 35 n.º 2: "15 de julho subsequente ao concurso" is read as the 15 July after the start of the 1st cycle.
  Literally (first 15 July after the concurso) it would precede the start whenever the concurso date is on or
  before 15 July (`literal_end_before_start`); the intended reading is plain, so this is a note, not a finding.

## Findings
* `nonlaw_degree_eligible_via_experience` — art. 5 c) iii): depends on the reading. Unlike i)
  («Licenciatura em Direito») and ii) (master or doctorate «em área do Direito»), route iii) asks
  for a «Licenciatura obtida ao abrigo do Decreto-Lei n.º 74/2006» or equivalent degree plus five
  years of professional experience «na área forense, ou em outras áreas conexas, relevante para o
  exercício das funções de magistrado», and does not name the field of the degree.
  - Any field is enough: a graduate in any field with five years of relevant experience in an "área
    conexa" meets c), with no qualification in law.
  - "Em Direito" is implied in iii), from i) and ii) and from the experience that is relevant for a
    magistrate: a degree in another field does not count. No defect. No theorem encodes this
    reading.

## Other theorems and notes
* `august_outside_activity_year`: art. 4 n.º 1 leaves every day of August outside any CEJ activity year.
* `cycles_inside_activity_year`, `extension_leaves_activity_year`: the cycles of art. 35 (even when the start is
  deferred to 4 January) lie inside the activity years of art. 4; the 6-month extension of the 2nd cycle
  (35 n.º 4) runs past 31 July.
* `despacho_to_definitive_list_le_80`: arts. 10 – 12 chain: without tolerância de ponto, the
  definitive admitted list comes at most 80 counted days after the despacho.
* `revision_timeline_le_11_days`: art. 17: without tolerância de ponto, the revision request is due
  at most 11 counted days after the grades are published, in either reading of the 72 hours.
* `exclusion_b_iff_not_passed`: 24 n.º 2 b) is exactly the negation of the admission thresholds of 16 n.º 13
  and 19 n.º 7.
* `written_phase_span`: three judicial written tests 3 days apart span ≥ 6 days.
* `psych_outcome_coincident`, `psych_favourable_cases`, `candidate_never_pays_when_changed`: art. 21.
* `alloc_judicial_le`, `alloc_mp_le`: the art. 29 allocation never exceeds the vacancies.
* `reserve_windows_gap` (note): 28 n.º 5 counts the 3-year reserve window from the concurso, n.º 7 from the
  publication of the admitted list. Reading the n.º 5 anchor as the original aviso, a new aviso falling between the
  two ends is inside n.º 7 (joint graduation) but outside n.º 5 (dispensation). The n.º 5 anchor ("três anos
  seguintes correspondentes ao concurso") is unclear, so this is recorded as a note.
* Notes: 23 n.º 2 a) (one justified absence to the oral tests) repeats 23 n.º 1 for the oral phase. 24 n.º 1 and
  n.º 2 d) overlap if a candidate with a «favorável» parecer desists on the last day (`approved_and_desisted`);
  desistance obviously prevails.

## Left out
Purely descriptive or organisational parts: aims of the phases (16 n.º 1, 19 n.º 1), subjects of the tests (only
their number is used), 16 n.º 6, 10 – 12 (design, consultation, publication of grids), 13 n.º 6 – 7, 9
(appointments), 21 n.º 4, 11, 30 n.º 2, 6 – 8 (proportional distribution of places is not exact arithmetic),
31 n.º 1 – 3, 8, 10, 14 – 17 (applicable regimes, tax, insurance, transport), 42 n.º 2 – 5, 7 – 8, 46 n.º 1,
48 n.º 1, 51 n.º 1, 2, 5. Revoked: 5 b), 11 n.º 2 – 3, 16 n.º 3, 5, 19 n.º 5, 28 n.º 2, 51 n.º 4.
-/

namespace Law.Acts.Lei_2_2008.P013

open Law
open Law.Prazos
  (Cal Adequate D addC addC_add addC_mono_s cpaEnd cpa_transfer_idle pt roll roll_ge)

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
theorem date_lt_iff (a b : Date) : a < b ↔ a.key < b.key := Iff.rfl

/-- Source: Lei 2/2008 [decreto] art. 116 (vigor 2025-01-31); DL 4/2015 [anexo] art. 87. Day `x`
falls within `k` days counted from day `t`. -/
def noPrazo (C : Cal) (t k x : Nat) : Prop := t ≤ x ∧ x ≤ cpaEnd C false t k

instance (C : Cal) (t k x : Nat) : Decidable (noPrazo C t k x) := by
  unfold noPrazo
  infer_instance

/-- Source: Lei 2/2008 [decreto] art. 116 (vigor 2025-01-31); DL 4/2015 [anexo] art. 87 f). A fixed
date, moved to the next working day if the service is closed on it. -/
def dataTransferida (C : Cal) (d : Date) : Nat := roll C.opn d.toDays

/-- Without tolerância de ponto, a period ends on its last counted day. -/
theorem cpaEnd_sem_tolerancia (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (t k : Nat) (hk : 0 < k) : cpaEnd C false t k = addC C.biz t k := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  exact cpa_transfer_idle C ht ha t j

/-! ## Art. 4 and 7: activity year and annual information -/

/-- Source: Lei 2/2008 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Date `t` is in the CEJ activity year that
starts on 1 September `y` (it ends on 31 July `y + 1`). -/
def inActivityYear (y : Nat) (t : Date) : Prop := (⟨y, 9, 1⟩ : Date) ≤ t ∧ t ≤ ⟨y + 1, 7, 31⟩

/-- Source: Lei 2/2008 [decreto] art. 4 n.º 2 (vigor 1900-01-01) and art. 116. The plan for the
activity year starting 1 September `y` is approved in time iff approved by 31 July `y`
("imediatamente anterior"). -/
def planOnTime (C : Cal) (y : Nat) (approval : Date) : Bool :=
  decide (approval.toDays ≤ dataTransferida C ⟨y, 7, 31⟩)

/-- Source: Lei 2/2008 [decreto] art. 4 n.º 3 (vigor 1900-01-01) and art. 116. The annual report on
the activity year starting 1 September `y` is submitted to the Minister in time iff the conselho
geral has appraised it first and it is submitted by 31 December `y + 1` (reading: first 31 December
after the year closes). -/
def reportOnTime (C : Cal) (y : Nat) (conselhoGeralAppraised : Bool) (submission : Date) : Bool :=
  conselhoGeralAppraised && decide (submission.toDays ≤ dataTransferida C ⟨y + 1, 12, 31⟩)

/-- Art. 4 n.º 1: no day of August belongs to any activity year. -/
theorem august_outside_activity_year (y y' d : Nat) (hd : d ≤ 31) :
    ¬ inActivityYear y ⟨y', 8, d⟩ := by
  simp only [inActivityYear, date_le_iff, Date.key]
  omega

/-- Source: Lei 2/2008 [decreto] art. 7 and art. 116 (vigor 2025-01-31). The CSM, CSTAF and PGR's
reasoned information on the number of magistrates needed is on time in year `y` iff transmitted by 1
July `y`. -/
def needsInfoOnTime (C : Cal) (y : Nat) (sent : Date) : Bool :=
  decide (sent.toDays ≤ dataTransferida C ⟨y, 7, 1⟩)

/-! ## Art. 5: admission requirements -/

/-- Inputs for the requirements of art. 5. -/
structure Applicant where
  portuguese : Bool
  cplpCitizen : Bool                 -- citizen of a Portuguese-speaking State
  permanentResidencePT : Bool
  reciprocityRightRecognised : Bool  -- right to be a magistrate recognised by law and reciprocity
  lawDegree5y : Bool                 -- c) i): licenciatura em Direito de cinco anos (or recognised equivalent)
  bolognaDegree : Bool               -- licenciatura under DL 74/2006 (or recognised equivalent), any field
  lawMasterOrPhdCurricular : Bool    -- c) ii): curricular part of master/doctorate in law (PT or recognised)
  relevantExperienceYears : Nat      -- c) iii): effective forensic / related experience, in years
  attendingInitialTraining : Bool    -- d)
  generalPublicServiceReqs : Bool    -- e)

/-- Source: Lei 2/2008 [decreto] art. 5 a) (vigor 2025-01-31). Citizenship requirement. -/
def citizenshipOk (a : Applicant) : Bool :=
  a.portuguese || (a.cplpCitizen && a.permanentResidencePT && a.reciprocityRightRecognised)

/-- Source: Lei 2/2008 [decreto] art. 5 c) (vigor 2025-01-31). Academic requirement: one of routes i), ii), iii)
(iii: experience "de duração efetiva não inferior a cinco anos"). -/
def degreeOk (a : Applicant) : Bool :=
  a.lawDegree5y || (a.bolognaDegree && a.lawMasterOrPhdCurricular) ||
    (a.bolognaDegree && decide (5 ≤ a.relevantExperienceYears))

/-- Source: Lei 2/2008 [decreto] art. 5 (vigor 2025-01-31). General requirements for admission to the concurso
(b) is revoked). -/
def eligible (a : Applicant) : Bool :=
  citizenshipOk a && degreeOk a && !a.attendingInitialTraining && a.generalPublicServiceReqs

/-- Finding that depends on the reading (art. 5 c) iii)): if any field is enough, a Portuguese
applicant with a non-law Bologna degree, no law qualification at all, and five years of experience
in an "área conexa" is eligible. If iii) implies a degree in law, there is no defect. -/
theorem nonlaw_degree_eligible_via_experience :
    ∃ a : Applicant, eligible a = true ∧ a.lawDegree5y = false ∧ a.lawMasterOrPhdCurricular = false :=
  ⟨{ portuguese := true, cplpCitizen := false, permanentResidencePT := true, reciprocityRightRecognised := false,
     lawDegree5y := false, bolognaDegree := true, lawMasterOrPhdCurricular := false,
     relevantExperienceYears := 5, attendingInitialTraining := false, generalPublicServiceReqs := true },
   by decide, rfl, rfl⟩

/-! ## Arts. 10 – 13: opening, applications, admitted list, juries -/

/-- Source: Lei 2/2008 [decreto] art. 10 n.º 1 and art. 116 (vigor 2025-01-31). The director
publishes the aviso within 30 days of the publication of the despacho of art. 8 n.º 1. -/
def avisoOnTime (C : Cal) (despacho aviso : Nat) : Prop := noPrazo C despacho 30 aviso

/-- Mandatory contents of the aviso. -/
structure AvisoContents where
  (requisitos metodos materias sistemaClassificacao entidadePrazoForma avisoNaoAdmissao publicitacao : Bool)

/-- Source: Lei 2/2008 [decreto] art. 10 n.º 2 (vigor 2025-01-31). The aviso is complete iff it contains every
element of a) to g). -/
def avisoComplete (c : AvisoContents) : Bool :=
  c.requisitos && c.metodos && c.materias && c.sistemaClassificacao && c.entidadePrazoForma &&
    c.avisoNaoAdmissao && c.publicitacao

/-- Source: Lei 2/2008 [decreto] art. 11 n.º 1, 4 and art. 116 (vigor 2025-01-31). An application is
regular iff filed within 15 days of the aviso and it states the option of magistracy (and whether
the other one is acceptable). -/
def applicationRegular (C : Cal) (aviso filed : Nat) (optionDeclared : Bool) : Prop :=
  noPrazo C aviso 15 filed ∧ optionDeclared = true

/-- Source: Lei 2/2008 [decreto] art. 11 n.º 6 – 8 (vigor 2025-01-31). Comparticipação due: one single fee
(`fee`, fixed yearly by despacho) whether the candidate applies to the judicial concurso, the TAF concurso or
both; reduced to `partialAmount` or to 0 if the director grants partial or total dispensation. -/
def feeDue (fee : Nat) (judicial taf : Bool) (totalDispensation : Bool) (partialAmt : Option Nat) : Nat :=
  if !(judicial || taf) then 0
  else if totalDispensation then 0
  else match partialAmt with
    | some p => min p fee
    | none => fee

/-- Source: Lei 2/2008 [decreto] art. 12 n.º 2 and art. 116 (vigor 2025-01-31). The provisional list
is published within 15 days of the end of the application period. -/
def provisionalListOnTime (C : Cal) (endApplications pub : Nat) : Prop :=
  noPrazo C endApplications 15 pub

/-- Source: Lei 2/2008 [decreto] art. 12 n.º 3 and art. 116 (vigor 2025-01-31). A reclamation is on
time iff filed within 5 days of publication of the list. -/
def reclamationOnTime (C : Cal) (pub filed : Nat) : Prop := noPrazo C pub 5 filed

/-- Source: Lei 2/2008 [decreto] art. 12 n.º 4 and art. 116 (vigor 2025-01-31). The reclamations are
decided (and the definitive list published) within 15 days of the end of the reclamation period. -/
def definitiveListOnTime (C : Cal) (endReclamations defin : Nat) : Prop :=
  noPrazo C endReclamations 15 defin

/-- Arts. 10 – 12: without tolerância de ponto, the worst case from the despacho to the definitive
list is 30 + 15 + 15 + 5 + 15 = 80 counted days. -/
theorem despacho_to_definitive_list_le_80 (C : Cal) (ht : ∀ z, C.tol z = false)
    (ha : Adequate C.biz) (despacho aviso pub defin : Nat) (h10 : avisoOnTime C despacho aviso)
    (h12 : provisionalListOnTime C (cpaEnd C false aviso 15) pub)
    (h12b : definitiveListOnTime C (cpaEnd C false pub 5) defin) :
    defin ≤ cpaEnd C false despacho 80 := by
  have e := cpaEnd_sem_tolerancia C ht ha
  have hAviso := h10.2
  have hPub := h12.2
  have hDefin := h12b.2
  rw [e _ 30 (by decide)] at hAviso
  rw [e _ 15 (by decide), e _ 15 (by decide)] at hPub
  rw [e _ 15 (by decide), e _ 5 (by decide)] at hDefin
  have m1 := addC_mono_s C.biz (addC_mono_s C.biz hAviso 15) 15
  have m2 := addC_mono_s C.biz (addC_mono_s C.biz (Nat.le_trans hPub m1) 5) 15
  have soma : (80 : Nat) = 30 + 15 + 15 + 5 + 15 := rfl
  rw [e _ 80 (by decide), soma, addC_add, addC_add, addC_add, addC_add]
  exact Nat.le_trans hDefin m2

/-- Composition of a selection jury. -/
structure Jury where
  judges : Nat            -- magistrados judiciais (or TAF judges in the TAF concurso)
  prosecutors : Nat       -- magistrados do Ministério Público
  others : Nat            -- jurists / personalities of recognised merit

/-- Source: Lei 2/2008 [decreto] art. 13 n.º 3 (vigor 2025-01-31). Written-phase jury: at least three members (the
1 : 1 : 1 proportion is to be respected "na medida do possível", so it is not a validity condition). -/
def writtenJuryOk (j : Jury) : Bool := decide (3 ≤ j.judges + j.prosecutors + j.others)

/-- Source: Lei 2/2008 [decreto] art. 13 n.º 4 (vigor 2025-01-31). Oral-phase jury: five members, one judge, one
prosecutor and three personalities of recognised merit. -/
def oralJuryOk (j : Jury) : Bool := j.judges == 1 && j.prosecutors == 1 && j.others == 3

/-- Source: Lei 2/2008 [decreto] art. 13 n.º 5 (vigor 2025-01-31). A change in the oral jury during one
candidate's assessment is lawful only for an unforeseeable force-majeure reason and if at least one judge and one
prosecutor remain. -/
def oralJuryChangeOk (changed forceMajeure : Bool) (after : Jury) : Bool :=
  !changed || (forceMajeure && decide (1 ≤ after.judges) && decide (1 ≤ after.prosecutors))

/-- Source: Lei 2/2008 [decreto] art. 13 n.º 8 and art. 116 (vigor 2025-01-31). The jury's
composition is published at least 10 days before the selection method is applied: the tenth counted
day from the day of the notice, which may be the first, comes before the method. -/
def juryNoticeOnTime (C : Cal) (notice method : Nat) : Prop :=
  addC C.biz (notice - 1) 10 < method

/-- For a method on Friday 13 March 2026, a notice on Friday 27 February is in time and one on
Saturday the 28th is late; for Saturday 14 March, a notice on Monday the 2nd is in time. -/
theorem jury_notice_examples :
    juryNoticeOnTime pt (D 2026 2 27) (D 2026 3 13) ∧
      ¬ juryNoticeOnTime pt (D 2026 2 28) (D 2026 3 13) ∧
      juryNoticeOnTime pt (D 2026 3 2) (D 2026 3 14) := by
  unfold juryNoticeOnTime
  decide +kernel

/-! ## Arts. 16 – 19: written and oral phases -/

/-- The two concursos. -/
inductive Concurso | judicial | taf
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 16 n.º 2, 4 (vigor 2025-01-31). Number of written tests: three in the
judicial concurso, two in the TAF concurso. -/
def writtenTests : Concurso → Nat
  | .judicial => 3
  | .taf => 2

/-- Source: Lei 2/2008 [decreto] art. 16 n.º 9 (vigor 2025-01-31). Each written test lasts three hours (minutes). -/
def writtenTestMinutes : Nat := 180

/-- Source: Lei 2/2008 [decreto] art. 16 n.º 8 (vigor 2025-01-31). Test days (in order) respect the minimum
interval of three days between consecutive tests. -/
def spacedOk : List Nat → Prop
  | a :: b :: rest => a + 3 ≤ b ∧ spacedOk (b :: rest)
  | _ => True

/-- Art. 16 n.º 8: the three judicial written tests span at least six days. -/
theorem written_phase_span (a b c : Nat) (h : spacedOk [a, b, c]) : a + 6 ≤ c := by
  simp only [spacedOk] at h
  omega

/-- Source: Lei 2/2008 [decreto] art. 16 n.º 7 (vigor 2025-01-31). A written test whose anonymity was broken is
annulled by the jury (its grade is treated as 0). -/
def writtenGradeAfterAnonymity (grade : Nat) (anonymityBroken : Bool) : Nat :=
  if anonymityBroken then 0 else grade

/-- Source: Lei 2/2008 [decreto] art. 16 n.º 13 (vigor 2025-01-31). Admitted to the oral phase iff ≥ 10 valores
(tenths: 100) in each written test. -/
def admittedToOral (written : List Nat) : Bool := written.all (fun g => decide (100 ≤ g))

/-- Source: Lei 2/2008 [decreto] art. 16 n.º 10 (vigor 2025-01-31). Consultation of legislation, case law and
doctrine is allowed in the written tests except the cultural/social/economic essay (n.º 2 c)). -/
def consultationAllowed (essay : Bool) : Bool := !essay

/-- Source: Lei 2/2008 [decreto] art. 116 (vigor 2025-01-31); DL 4/2015 [anexo] art. 87. Last hour
of a period of `k` days from an event at hour `t`. -/
def ultimaHora (C : Cal) (t k : Nat) : Nat := cpaEnd C false (t / 24) k * 24 + 23

/-- How the 72 hours of 17 n.º 4 are counted. -/
inductive Leitura72
  /-- three days, by analogy with CPA 87 e) -/
  | tresDias
  /-- 72 hours that skip Saturdays, Sundays and holidays (CPA 87 c)) -/
  | horasUteis
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 17 n.º 4 and art. 116 (vigor 2025-01-31). Last of the 72 hours
after hour `t`. In `horasUteis`, an event on a day that does not count starts to run at the first
hour of the next one that does, and tolerância de ponto on the last day moves the end. -/
def limite72 (C : Cal) (t : Nat) : Leitura72 → Nat
  | .tresDias => ultimaHora C t 3
  | .horasUteis =>
    if C.opn (addC C.biz (t / 24) 3) && C.biz (t / 24) then addC C.biz (t / 24) 3 * 24 + t % 24
    else ultimaHora C t 3

/-- Neither reading ends after three days. -/
theorem limite72_le_tres_dias (C : Cal) (t : Nat) (l : Leitura72) :
    limite72 C t l ≤ ultimaHora C t 3 := by
  have h2 := roll_ge C.opn (addC C.biz (t / 24) 3)
  cases l <;> simp only [limite72, ultimaHora, cpaEnd, Bool.false_eq_true, ↓reduceIte] <;>
    (try split) <;> omega

/-- Source: Lei 2/2008 [decreto] art. 17 n.º 4 and art. 116 (vigor 2025-01-31). The request for a
copy of the test is on time iff made within 72 hours of the publication of the grades; it must be
satisfied within the next 72 hours. -/
def copyTimeline (C : Cal) (l : Leitura72) (publishedH requestH deliveredH : Nat) : Prop :=
  publishedH ≤ requestH ∧ requestH ≤ limite72 C publishedH l ∧
    requestH ≤ deliveredH ∧ deliveredH ≤ limite72 C requestH l

/-- Source: Lei 2/2008 [decreto] art. 17 n.º 3, 5, 7 and art. 116 (vigor 2025-01-31). A revision
request is admissible iff filed within five days of delivery of the copy and it names the defects
(otherwise rejected); then a different jury is designated. -/
def revisionAdmissible (C : Cal) (deliveredH filedH : Nat) (defectsIndicated : Bool) : Bool :=
  decide (deliveredH ≤ filedH ∧ filedH ≤ ultimaHora C deliveredH 5) && defectsIndicated

/-- Art. 17: without tolerância de ponto, the revision request is due at most 3 + 3 + 5 = 11 counted
days after the grades are published, in either reading of the 72 hours. -/
theorem revision_timeline_le_11_days (C : Cal) (ht : ∀ z, C.tol z = false) (ha : Adequate C.biz)
    (l : Leitura72) (p r d f : Nat) (hc : copyTimeline C l p r d) (defects : Bool)
    (hr : revisionAdmissible C d f defects = true) : f ≤ ultimaHora C p 11 := by
  have e := cpaEnd_sem_tolerancia C ht ha
  have hPedido := Nat.le_trans hc.2.1 (limite72_le_tres_dias C p l)
  have hEntrega := Nat.le_trans hc.2.2.2 (limite72_le_tres_dias C r l)
  simp only [revisionAdmissible, Bool.and_eq_true, decide_eq_true_eq] at hr
  have hRevisao := hr.1.2
  unfold ultimaHora at hPedido hEntrega hRevisao ⊢
  rw [e _ 3 (by decide)] at hPedido hEntrega
  rw [e _ 5 (by decide)] at hRevisao
  have soma : (11 : Nat) = 3 + 3 + 5 := rfl
  rw [e _ 11 (by decide), soma, addC_add, addC_add]
  have d1 : r / 24 ≤ addC C.biz (p / 24) 3 := by omega
  have d2 : d / 24 ≤ addC C.biz (r / 24) 3 := by omega
  have m1 := Nat.le_trans d2 (addC_mono_s C.biz d1 3)
  have m2 := addC_mono_s C.biz m1 5
  omega

/-- Source: Lei 2/2008 [decreto] art. 17 n.º 6 (vigor 2025-01-31). Net cost of a revision for the candidate: the
comparticipação, refunded if the decision is favourable. -/
def revisionNetCost (fee : Nat) (favourable : Bool) : Nat := if favourable then 0 else fee

/-- Source: Lei 2/2008 [decreto] art. 18 n.º 3 – 5 (vigor 1900-01-01). Effect of a revision request on the
oral phase: a test already revised cannot be revised again; a revision of a test graded ≥ 10 does not suspend
the oral tests; a revision of a test graded < 10 that admits the candidate to the oral phase gets a new date. -/
inductive RevisionEffect | inadmissible | noSuspension | newOralDate | none
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 18 n.º 3 – 5 (vigor 1900-01-01). See `RevisionEffect`. -/
def revisionEffect (alreadyRevised : Bool) (grade : Nat) (admittedAfterRevision : Bool) : RevisionEffect :=
  if alreadyRevised then .inadmissible
  else if 100 ≤ grade then .noSuspension
  else if admittedAfterRevision then .newOralDate
  else .none

/-- Source: Lei 2/2008 [decreto] art. 19 n.º 2 – 4 (vigor 2025-01-31). Four oral tests in either concurso, each of
at most 30 minutes. -/
def oralTests (_ : Concurso) : Nat := 4

/-- Source: Lei 2/2008 [decreto] art. 19 n.º 4 (vigor 2025-01-31). Maximum duration of each oral test (minutes). -/
def oralTestMaxMinutes : Nat := 30

/-- Source: Lei 2/2008 [decreto] art. 19 n.º 6 (vigor 2025-01-31). The oral tests are public, but a candidate who
has not yet taken them may not attend. -/
def mayAttendOral (isCandidate alreadyTested : Bool) : Bool := !isCandidate || alreadyTested

/-- Source: Lei 2/2008 [decreto] art. 19 n.º 7 (vigor 2025-01-31). Admitted to the psychological exam iff ≥ 10
valores in every oral test. -/
def admittedToPsych (oral : List Nat) : Bool := oral.all (fun g => decide (100 ≤ g))

/-! ## Art. 21: psychological exam -/

/-- Source: Lei 2/2008 [decreto] art. 21 n.º 2 (vigor 2025-01-31). Minimum duration of the assessment (minutes). -/
def psychMinMinutes : Nat := 120

/-- Source: Lei 2/2008 [decreto] art. 21 n.º 5 and art. 116 (vigor 2025-01-31). A second exam is
held iff the first parecer is «não favorável» and the jury so decides or the candidate requests it
within 24 hours (one day) of its notification. -/
def secondExamHeld (C : Cal) (firstFavourable juryDecides : Bool) (notified : Nat)
    (request : Option Nat) : Bool :=
  !firstFavourable && (juryDecides ||
    match request with
    | some d => decide (noPrazo C notified 1 d)
    | none => false)

/-- Source: Lei 2/2008 [decreto] art. 21 n.º 3, 7, 8 (vigor 2025-01-31). Final psychological result: the first
parecer if no second exam; if the two coincide, binding; if they diverge, the jury's reasoned decision. -/
def psychOutcome (first : Bool) (second : Option Bool) (juryOnDivergence : Bool) : Bool :=
  match second with
  | none => first
  | some s => if s == first then first else juryOnDivergence

/-- Source: Lei 2/2008 [decreto] art. 21 n.º 9 (vigor 2025-01-31). The candidate bears the cost of the second exam
iff it was held at their request and its result is the same as the first. -/
def candidatePaysSecond (requestedByCandidate first second : Bool) : Bool :=
  requestedByCandidate && second == first

/-- Source: Lei 2/2008 [decreto] art. 21 n.º 5, 6, 10 (vigor 2025-01-31). The second-exam college is valid iff it
has three psychologists drawn from an Ordem dos Psicólogos list of at least seven, none of whom took part in an
earlier selection exam of the candidate. -/
def collegeOk (collegeSize listSize priorParticipants : Nat) : Bool :=
  collegeSize == 3 && decide (7 ≤ listSize) && priorParticipants == 0

theorem psych_outcome_coincident (r j : Bool) : psychOutcome r (some r) j = r := by
  cases r <;> rfl

/-- Art. 21: a favourable final result comes from a favourable first parecer or from the jury's decision after a
divergent (favourable) second exam. -/
theorem psych_favourable_cases (first j : Bool) (second : Option Bool)
    (h : psychOutcome first second j = true) :
    first = true ∨ (second = some true ∧ first = false ∧ j = true) := by
  cases second with
  | none => simp [psychOutcome] at h; exact Or.inl h
  | some s => cases first <;> cases s <;> simp_all [psychOutcome]

theorem candidate_never_pays_when_changed (req a b : Bool) (h : a ≠ b) :
    candidatePaysSecond req a b = false := by
  cases req <;> cases a <;> cases b <;> simp_all [candidatePaysSecond]

/-! ## Arts. 23 – 24: absences, approval, exclusion -/

/-- Selection phases with their own allowance of one justified absence. -/
inductive Phase | written | oral | psych
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 23 and art. 116 (vigor 2025-01-31). An absence is justified
iff it is the first justified one in that phase (one per phase of knowledge tests, n.º 1; one for
the oral tests and one for the psychological exam, n.º 2), the request came within 24 hours (one
day) of the scheduled start and not on an earlier day (n.º 3), and the director accepts it. -/
def absenceJustified (C : Cal) (_ : Phase) (priorJustifiedInPhase scheduled : Nat)
    (request : Option Nat) (accepted : Bool) : Bool :=
  priorJustifiedInPhase == 0 && accepted &&
    match request with
    | some d => decide (noPrazo C scheduled 1 d)
    | none => false

/-- Exclusion inputs of art. 24 n.º 2. -/
structure ExclusionFacts where
  unjustifiedAbsence : Bool
  written : List Nat
  oral : List Nat
  psychFavourable : Option Bool    -- `none` if the exam was not reached
  desisted : Bool                  -- written desistance until the last day of the last method

/-- Source: Lei 2/2008 [decreto] art. 24 n.º 2 b) (vigor 1900-01-01). Some knowledge test of the written or oral
phase graded below 10 valores. -/
def failedSomeTest (e : ExclusionFacts) : Bool :=
  (e.written ++ e.oral).any (fun g => decide (g < 100))

/-- Source: Lei 2/2008 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Exclusion of an admitted candidate. -/
def excluded (e : ExclusionFacts) : Bool :=
  e.unjustifiedAbsence || failedSomeTest e || e.psychFavourable == some false || e.desisted

/-- Source: Lei 2/2008 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Approval: «favorável» in the psychological exam. -/
def approved (e : ExclusionFacts) : Bool := e.psychFavourable == some true

/-- 24 n.º 2 b) is exactly the failure of the thresholds of 16 n.º 13 and 19 n.º 7. -/
theorem exclusion_b_iff_not_passed (e : ExclusionFacts) :
    failedSomeTest e = !(admittedToOral e.written && admittedToPsych e.oral) := by
  simp only [failedSomeTest, admittedToOral, admittedToPsych, List.any_append]
  cases h1 : e.written.any (fun g => decide (g < 100)) <;>
  cases h2 : e.oral.any (fun g => decide (g < 100)) <;>
  cases h3 : e.written.all (fun g => decide (100 ≤ g)) <;>
  cases h4 : e.oral.all (fun g => decide (100 ≤ g)) <;>
  simp_all [List.any_eq_true, List.all_eq_true, List.any_eq_false, List.all_eq_false] <;>
  first
  | (obtain ⟨x, hx, hx'⟩ := h1; have := h3 x hx; omega)
  | (obtain ⟨x, hx, hx'⟩ := h2; have := h4 x hx; omega)
  | (obtain ⟨x, hx, hx'⟩ := h3; have := h1 x hx; omega)
  | (obtain ⟨x, hx, hx'⟩ := h4; have := h2 x hx; omega)

/-- Note: approval (n.º 1) and exclusion by desistance (n.º 2 d)) can coincide. -/
theorem approved_and_desisted :
    ∃ e : ExclusionFacts, approved e = true ∧ excluded e = true :=
  ⟨⟨false, [120, 120, 120], [120, 120, 120, 120], some true, true⟩, by decide, by decide⟩

/-! ## Arts. 28 – 30: habilitação, option, location -/

/-- Source: Lei 2/2008 [decreto] art. 28 n.º 1 (vigor 2025-01-31). An approved candidate (incl. reserve) of
graduation rank `rank` (1 = best) is habilitado for the next course iff `rank ≤ vacancies`. -/
def habilitado (approvedCand : Bool) (rank vacancies : Nat) : Bool :=
  approvedCand && decide (1 ≤ rank ∧ rank ≤ vacancies)

/-- Source: Lei 2/2008 [decreto] art. 28 n.º 4 (vigor 2025-01-31). Deferral to a later course: on request, for
special and reasonable motives, authorised by the director, and only once. -/
def deferralAllowed (requested specialMotives directorAuthorises : Bool) (priorDeferrals : Nat) : Bool :=
  requested && specialMotives && directorAuthorises && priorDeferrals == 0

/-- Date `t` is within three years after `anchor` (same day and month, three years later). -/
def within3Years (anchor t : Date) : Prop := anchor ≤ t ∧ t ≤ ⟨anchor.y + 3, anchor.m, anchor.d⟩

/-- Source: Lei 2/2008 [decreto] art. 28 n.º 5 (vigor 2025-01-31). A reserve candidate (apt, not habilitado for
lack of places) is dispensed from tests in a concurso whose aviso falls in the three years following the concurso
(anchor read as the aviso of the original concurso). -/
def reserveDispensed (originalAviso newAviso : Date) : Prop := within3Years originalAviso newAviso

/-- Source: Lei 2/2008 [decreto] art. 28 n.º 7 (vigor 2025-01-31). Reserve candidates are graduated jointly in a
concurso whose aviso falls in the three years after publication of the admitted / excluded list. -/
def reserveGraduatedJointly (listPublished newAviso : Date) : Prop := within3Years listPublished newAviso

instance (a b : Date) : Decidable (within3Years a b) := by unfold within3Years; infer_instance

/-- Note on 28 n.º 5 vs 7: with the original aviso on 1 Feb 2025 and the list published 15 Mar 2025, an aviso on
1 Mar 2028 gives joint graduation but no dispensation from tests. -/
theorem reserve_windows_gap :
    reserveGraduatedJointly ⟨2025, 3, 15⟩ ⟨2028, 3, 1⟩ ∧ ¬ reserveDispensed ⟨2025, 2, 1⟩ ⟨2028, 3, 1⟩ := by
  unfold reserveGraduatedJointly reserveDispensed; decide

/-- Source: Lei 2/2008 [decreto] art. 28 n.º 6 (vigor 2025-01-31). A reserve candidate who sits new tests: if
excluded in the latest tests (`none`), leaves the reserve and keeps no grade; if apt in both, keeps the higher. -/
def reserveAfterNewTests (old : Nat) (new : Option Nat) : Option Nat :=
  match new with
  | none => none
  | some g => some (max old g)

/-- Source: Lei 2/2008 [decreto] art. 28 n.º 8 and art. 116 (vigor 2025-01-31). Reserve candidates
declare continued interest within 10 days of the publication of the graduation list. -/
def reserveInterestOnTime (C : Cal) (listPub declared : Nat) : Prop :=
  noPrazo C listPub 10 declared

/-- Magistracies of the judicial courts. -/
inductive Mag | judicial | mp
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 29 n.º 1 and art. 116 (vigor 2025-01-31). Change of option
within five days of publication of the habilitados. -/
def optionChangeOnTime (C : Cal) (pub filed : Nat) : Prop := noPrazo C pub 5 filed

/-- Source: Lei 2/2008 [decreto] art. 29 n.º 2 – 3 (vigor 2025-01-31). Allocation of the options, in order of
graduation, against the judicial (`j`) and MP (`p`) vacancies: a candidate gets his option iff a place is left. -/
def allocate : Nat → Nat → List Mag → List (Option Mag)
  | _, _, [] => []
  | j, p, .judicial :: cs =>
      if 0 < j then some .judicial :: allocate (j - 1) p cs else none :: allocate j p cs
  | j, p, .mp :: cs =>
      if 0 < p then some .mp :: allocate j (p - 1) cs else none :: allocate j p cs

/-- Source: Lei 2/2008 [decreto] art. 29 n.º 4 – 5 and art. 116 (vigor 2025-01-31). A candidate
without a place for his option keeps a place iff within three days he asks to change and a place
exists in the other magistracy; otherwise he is excluded from the course. -/
def keepsPlaceAfterNoVacancy (C : Cal) (infoPub : Nat) (request : Option Nat)
    (otherVacancy : Bool) : Bool :=
  otherVacancy &&
    match request with
    | some t => decide (noPrazo C infoPub 3 t)
    | none => false

def countMag (m : Mag) : List (Option Mag) → Nat
  | [] => 0
  | x :: xs => (if x = some m then 1 else 0) + countMag m xs

theorem alloc_judicial_le (cs : List Mag) : ∀ j p, countMag .judicial (allocate j p cs) ≤ j := by
  induction cs with
  | nil => intro j p; simp [allocate, countMag]
  | cons c cs ih =>
    intro j p
    cases c with
    | judicial =>
      by_cases h : 0 < j
      · simp [allocate, h, countMag]; have := ih (j - 1) p; omega
      · simp [allocate, h, countMag]; have := ih j p; omega
    | mp =>
      by_cases h : 0 < p
      · simp [allocate, h, countMag]; exact ih j (p - 1)
      · simp [allocate, h, countMag]; exact ih j p

theorem alloc_mp_le (cs : List Mag) : ∀ j p, countMag .mp (allocate j p cs) ≤ p := by
  induction cs with
  | nil => intro j p; simp [allocate, countMag]
  | cons c cs ih =>
    intro j p
    cases c with
    | judicial =>
      by_cases h : 0 < j
      · simp [allocate, h, countMag]; exact ih (j - 1) p
      · simp [allocate, h, countMag]; exact ih j p
    | mp =>
      by_cases h : 0 < p
      · simp [allocate, h, countMag]; have := ih j (p - 1); omega
      · simp [allocate, h, countMag]; have := ih j p; omega

/-- Source: Lei 2/2008 [decreto] art. 29 n.º 6 (vigor 2025-01-31). A later change of magistracy: reasoned request
at the end of a cycle, a vacancy in the other magistracy and authorisation by the conselho pedagógico. -/
def laterChangeAllowed (endOfCycle reasoned vacancy councilAuthorises : Bool) : Bool :=
  endOfCycle && reasoned && vacancy && councilAuthorises

/-- Source: Lei 2/2008 [decreto] art. 29 n.º 7 (vigor 2025-01-31). Extra training after an authorised change: the
specific 1st-cycle modules always, and six months of 2nd cycle in the new magistracy if the 2nd cycle was already
completed in the other (months of extra 2nd-cycle training). -/
def extraSecondCycleMonths (completedSecondCycle : Bool) : Nat := if completedSecondCycle then 6 else 0

/-- Source: Lei 2/2008 [decreto] art. 30 n.º 3 – 5 (vigor 2025-01-31). Location for the 1st cycle: preference within
five days; a habilitado without a place in the preferred location who refuses another location goes to the
reserve. Result: `true` = attends the course, `false` = reserve. -/
def attendsFirstCycle (placeInPreferred acceptsOther : Bool) : Bool := placeInPreferred || acceptsOther

/-- Source: Lei 2/2008 [decreto] art. 30 n.º 3 and art. 116 (vigor 2025-01-31). Preference stated
within five days of the publication of the list of habilitados. -/
def locationPreferenceOnTime (C : Cal) (pub filed : Nat) : Prop := noPrazo C pub 5 filed

/-! ## Arts. 31 and 33: auditor status, bolsa, reimbursement -/

/-- Source: Lei 2/2008 [decreto] art. 31 n.º 4 – 5 (vigor 2025-01-31). Right to attend in commissão de serviço
(no authorisation of the origin service needed): public-sector workers, except magistrates with less than five
years of effective service. -/
def commissionRight (publicSectorWorker isMagistrate : Bool) (serviceYears : Nat) : Bool :=
  publicSectorWorker && !(isMagistrate && decide (serviceYears < 5))

/-- Source: Lei 2/2008 [decreto] art. 31 n.º 7, 9 (vigor 2025-01-31). Monthly bolsa (cents): 50 % of the value of
index 100 of the judicial scale; in commissão de serviço, at the auditor's option, the base pay of the permanent
position of origin (without supplements). -/
def bolsa (index100 : Nat) (inCommission optsForOrigin : Bool) (originBase : Nat) : Nat :=
  if inCommission && optsForOrigin then originBase else index100 * 50 / 100

/-- Source: Lei 2/2008 [decreto] art. 31 n.º 6 (vigor 2025-01-31). Holidays only during judicial holidays and
outside training periods. -/
def holidayAllowed (judicialHolidays trainingPeriod : Bool) : Bool := judicialHolidays && !trainingPeriod

/-- Source: Lei 2/2008 [decreto] art. 31 n.º 11 – 13 (vigor 2025-01-31). Desistance, exclusion or expulsion end the
status and the bolsa on the day after notification (of the exclusion / expulsion deliberation, or of the
director's acceptance of the desistance): day from which the bolsa is no longer due. -/
def bolsaEndsOn (notified : Nat) : Nat := notified + 1

/-- Source: Lei 2/2008 [decreto] art. 31 n.º 12 (vigor 2025-01-31). Auditors in commission returning to their post
lose the time spent in the course from the seniority of the post, unless the director deems the desistance
justified. Result: days discounted. -/
def seniorityDiscount (daysInCourse : Nat) (desistance justifiedByDirector : Bool) : Nat :=
  if desistance && justifiedByDirector then 0 else daysInCourse

/-- Source: Lei 2/2008 [decreto] art. 33 (vigor 1900-01-01). Reimbursement owed to the State: the bolsa received,
if the magistrate was exonerated at his own request, without justification, less than five years after the
appointment as magistrate in estágio. -/
def reimbursement (bolsaReceived : Nat) (ownRequest justified : Bool) (monthsSinceAppointment : Nat) : Nat :=
  if ownRequest && !justified && monthsSinceAppointment < 60 then bolsaReceived else 0

/-! ## Art. 35: cycle dates -/

/-- Source: Lei 2/2008 [decreto] art. 35 n.º 1 (vigor 2013-07-04). Admissible start of the 1st cycle when the
course year begins in year `y`: 15 September `y`, or by ministerial despacho on proposal of the director up to
4 January `y + 1` (or the next working day, given as `firstWorkingDay`). -/
def firstCycleStartOk (y : Nat) (despacho : Bool) (firstWorkingDay start : Date) : Prop :=
  start = ⟨y, 9, 15⟩ ∨ (despacho = true ∧ (⟨y, 9, 15⟩ : Date) ≤ start ∧
    (start ≤ ⟨y + 1, 1, 4⟩ ∨ start = firstWorkingDay))

/-- Source: Lei 2/2008 [decreto] art. 35 n.º 2 (vigor 2013-07-04). End of the 1st cycle: 15 July `y + 1`. -/
def firstCycleEnd (y : Nat) : Date := ⟨y + 1, 7, 15⟩

/-- Source: Lei 2/2008 [decreto] art. 35 n.º 3 – 4 (vigor 2013-07-04). 2nd cycle: from 1 September `y + 1` to
15 July `y + 2`, extendable by the conselho pedagógico by up to six months (end returned for `ext` months). -/
def secondCycleEnd (y ext : Nat) : Date :=
  if ext = 0 then ⟨y + 2, 7, 15⟩
  else if ext ≤ 5 then ⟨y + 2, 7 + ext, 15⟩ else ⟨y + 3, 1, 15⟩

def secondCycleStart (y : Nat) : Date := ⟨y + 1, 9, 1⟩

/-- Arts. 4 and 35: both cycles (1st even if deferred to 4 January) lie within CEJ activity years. -/
theorem cycles_inside_activity_year (y : Nat) (start : Date) (h : (⟨y, 9, 15⟩ : Date) ≤ start)
    (h' : start ≤ ⟨y + 1, 1, 4⟩) :
    inActivityYear y start ∧ inActivityYear y (firstCycleEnd y) ∧
    inActivityYear (y + 1) (secondCycleStart y) ∧ inActivityYear (y + 1) (secondCycleEnd y 0) := by
  simp only [inActivityYear, firstCycleEnd, secondCycleStart, secondCycleEnd, if_pos, date_le_iff, Date.key] at *
  omega

/-- Art. 35 n.º 4: any extension pushes the 2nd cycle past the end of the activity year. -/
theorem extension_leaves_activity_year (y ext : Nat) (h : 0 < ext) :
    ¬ inActivityYear (y + 1) (secondCycleEnd y ext) := by
  unfold secondCycleEnd
  by_cases h1 : ext = 0
  · omega
  · by_cases h2 : ext ≤ 5
    · simp only [h1, h2, if_false, if_true, inActivityYear, date_le_iff, Date.key]; omega
    · simp only [h1, h2, if_false, inActivityYear, date_le_iff, Date.key]; omega

/-- Note on art. 35 n.º 2 literal reading: for a concurso dated on or before 15 July of year `y`, the first
15 July after it is earlier than the first 15 September after it (the start of n.º 1). -/
theorem literal_end_before_start (y m d : Nat) (h : (⟨y, m, d⟩ : Date) ≤ ⟨y, 7, 15⟩) :
    (⟨y, m, d⟩ : Date) ≤ ⟨y, 7, 15⟩ ∧ (⟨y, 7, 15⟩ : Date) < ⟨y, 9, 15⟩ ∧ (⟨y, m, d⟩ : Date) ≤ ⟨y, 9, 15⟩ := by
  simp only [date_le_iff, date_lt_iff, Date.key] at *
  omega

/-! ## Arts. 42 – 51: training activities -/

/-- Source: Lei 2/2008 [decreto] art. 42 n.º 1, 6 (vigor 2025-01-31). The intercalar court stage of the 1st cycle
is valid iff it lasts at most four weeks (28 days, continuous or split) and covers at least two courts. -/
def intercalarStageOk (days courts : Nat) : Bool := decide (days ≤ 28 ∧ 2 ≤ courts)

/-- Source: Lei 2/2008 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Aproveitamento in the 1st cycle: weighted overall
grade ≥ 10 valores (tenths: 100). -/
def aproveitamento (overall : Nat) : Bool := decide (100 ≤ overall)

/-- Source: Lei 2/2008 [decreto] art. 46 n.º 3 – 5 (vigor 1900-01-01). Apt (otherwise excluded from the course):
aproveitamento, not declared inapt at the end for lack of aproveitamento in a subject or lack of adequacy, and not
declared inapt at the intermediate (2nd-trimester) evaluation for manifest lack of aproveitamento / adequacy. -/
def apto (overall : Nat) (subjectFailOrInadequate councilFinal : Bool)
    (manifestLackMidterm councilMidterm : Bool) : Bool :=
  aproveitamento overall && !(subjectFailOrInadequate && councilFinal) && !(manifestLackMidterm && councilMidterm)

theorem apto_imp_aproveitamento (o : Nat) (a b c d : Bool) (h : apto o a b c d = true) : 100 ≤ o := by
  simp [apto, aproveitamento] at h; exact h.1.1

/-- Source: Lei 2/2008 [decreto] art. 48 n.º 2, 4 and art. 116 (vigor 2025-01-31). Preferences for
the 2nd-cycle courts are stated within three days of the publication of the graduation lists (the
director may still place otherwise for special training needs). -/
def placementPreferenceOnTime (C : Cal) (pub filed : Nat) : Prop := noPrazo C pub 3 filed

/-- Source: Lei 2/2008 [decreto] art. 51 n.º 3 (vigor 2025-01-31). The non-judicial stages and actions of the
2nd cycle must not exceed two months in total (`twoMonthsDays`, in days). -/
def nonJudicialStagesOk (twoMonthsDays : Nat) (durations : List Nat) : Bool :=
  decide (durations.foldl (· + ·) 0 ≤ twoMonthsDays)

end Law.Acts.Lei_2_2008.P013
