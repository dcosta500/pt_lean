import Law.Common
import Law.Prazos.Counting

/-!
# Lei 2/2008 (ingresso nas magistraturas, formação de magistrados e CEJ), batch 014

## Articles formalized
* Art. 52 (avaliação do 2.º ciclo): number of evaluation meetings (n.º 5), 0–20 scale of the final note (n.º 6).
* Art. 54 (classificação do 2.º ciclo): aproveitamento at ≥ 10 valores (n.º 2), non-aptitude deliberations
  (n.ºs 3, 4), exclusion (n.º 5).
* Art. 55 (classificação final e graduação): 40 % / 60 % weighting (n.º 1) and the tie-break chain (n.º 2).
* Art. 56 (preferência por local de estágio): five-day period from publication of the art. 55 n.º 3 list (n.º 2).
* Art. 61 (penas), art. 63 (suspensão preventiva até 15 dias), art. 66 (five-year bar after expulsion; communication
  of penalties c) and d) to the employer of a public worker).
* Art. 70 (fase de estágio): 12 months, start on 1 September or 15 days after the list when the 2.º ciclo was
  extended, extension of at most six months on justified ground.
* Art. 77 (formação contínua): 15 September / 30 September dates and the CEJ's 30-day notice.
* Art. 80 (docentes): eligibility, three-year term renewable once (save exceptional cases), appointment regime.
* Art. 84 n.º 3, art. 86 n.ºs 3–4, art. 94 n.ºs 1–3, art. 95 n.ºs 1, 4, 5, 7: three-year renewable terms, consent of the
  formador, eligibility of the director and of the directors-adjuntos, pay parity.
* Art. 100 (deliberações): quorum of a majority of the legal number, majority vote with casting vote of the president.

## Modelling choices and readings
* Classifications are natural numbers in hundredths of a valor (`unit = 100`); the DB text does not fix a precision.
* Art. 55 n.º 1: the final classification is kept exact as `4·c1 + 6·c2` (tenths of the input unit). The text does not
  say whether it is rounded. `rankedBefore` encodes n.º 2 literally (final, 2.º ciclo, 1.º ciclo, concurso, age).
* Art. 54: "falta de adequação" (n.º 3) and "manifesta falta de aproveitamento ou de adequação" (n.º 4) are judgments and
  enter as `Bool` facts that the conselho pedagógico deliberated on; the classification is the 2.º ciclo final note of
  art. 52 n.º 6.
* Art. 52 n.º 5: "prorrogado por período igual ou superior a três meses" is measured in whole months of extension.
* Art. 70 n.º 1: "1 de setembro subsequente à aprovação" is read strictly: approval on or after 1 September of a year
  moves the start to the next year. Months are added keeping the day of month (or the last day).
* Art. 66 n.º 1: the bar runs while the concurso date is before the fifth anniversary of the decision.
* General rule, art. 116 (vigor 2025-01-31): «Salvo disposição em contrário no regulamento interno,
  à contagem dos prazos referidos nesta lei aplica-se o disposto no Código do Procedimento
  Administrativo.» The regulamento interno of the CEJ is not in the DB, so an exception in it would
  not be seen here. By DL 4/2015 [anexo] art. 87 the day of the event is not counted (b)), the
  period is suspended on Saturdays, Sundays and holidays (c)), and an end on a day on which the
  service is closed moves to the next working day (f)).
* So the periods of arts. 56 n.º 2 (5 days), 70 n.º 2 (15) and 77 n.º 4 (30) are days of the CPA,
  and the dates of 77 n.ºs 1 and 2 (15 and 30 September) move if the service is closed on them. Art.
  70 n.º 2 sets no act, but its 15 days are a period of the act, counted by the same rule.
* The suspensions (61, 63), the bar of 66, the 12 months and the extension of the stage (70 n.ºs 1
  and 6) and the terms of office are durations: consecutive days, months or years, whose end is not
  moved and may be a Sunday or a holiday.
* Art. 100: "maioria" is read as more votes in favour than against among those voting; on a tie the president's vote
  decides. "Maioria do número legal" is strict: `2·present > legal`.

## Notes (not findings)
* `c1_tiebreak_dead_exact`: with the exact weighted final, two auditors with the same final and the same 2.º ciclo note
  necessarily have the same 1.º ciclo note, so the third tie-break of art. 55 n.º 2 never operates; it only bites if
  the final classification is rounded (`c1_tiebreak_live_rounded`). Harmless redundancy.
* `ranking_residual_tie`: two auditors equal on all five criteria (same birth date) are not ordered by art. 55 n.º 2.
* Art. 54 n.º 1 in the DB repeats its tail with different cross-references ("n.os 2 a 4 do artigo 52.º" and
  "n.os 2 e 3 do artigo 52.º e n.os 1 e 2 do artigo anterior"): a consolidation artefact; nothing computed depends on it.
* `docente_cap_vs_others`: only docentes (art. 80 n.º 2) have a renewal cap; directors, directors-adjuntos,
  coordinators and formadores are renewable without limit.

## Findings
None.

## Left out
Art. 52 n.ºs 1–4, 7 (evaluation model and who reports); art. 55 n.º 3 and art. 56 n.º 1 (publication, no period);
art. 70 n.ºs 3–5, 8 (individual plan, content of actions, transfer for "motivo justificado"); art. 84 n.ºs 1, 2, 4
(territorial organisation); art. 86 n.ºs 1, 2 (designation criteria, judgment); art. 94 n.ºs 4, 5 (list of powers);
art. 95 n.ºs 2, 8 (portfolios, substitution). Art. 115 is triaged (spent transitional rule).
-/

namespace Law.Acts.Lei_2_2008.P014

open Law
open Law.Prazos (Cal cpaEnd roll pt)

/-! ### Calendar helpers -/

/-- Add `k` months keeping the day of month, or the last day of the target month if it does not exist. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.y * 12 + (t.m - 1) + k
  let y := n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `k` years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ### Art. 52 — evaluation of the 2.º ciclo -/

/-- Hundredths of a valor. -/
def unit : Nat := 100

/-- Source: Lei 2/2008 [decreto] art. 52 n.º 5 (vigor 2013-07-04). Number of evaluation meetings: one interim and one
final, or two interim and one final when the 2.º ciclo of that auditor is extended by three months or more. -/
def meetings (extensionMonths : Nat) : Nat :=
  if extensionMonths ≥ 3 then 3 else 2

/-- Source: Lei 2/2008 [decreto] art. 52 n.º 5 (vigor 2013-07-04). Of those meetings, how many are interim. -/
def interimMeetings (extensionMonths : Nat) : Nat := meetings extensionMonths - 1

/-- Source: Lei 2/2008 [decreto] art. 52 n.º 6 (vigor 2013-07-04). The final report's quantitative note lies on the
0–20 scale. -/
def validFinalNote (c : Nat) : Bool := c ≤ 20 * unit

/-- Source: Lei 2/2008 [decreto] art. 35 n.º 4 (vigor 2013-07-04). The 2.º ciclo may be extended up to six months. -/
def validExtension (extensionMonths : Nat) : Bool := extensionMonths ≤ 6

/-- Within the extensions art. 35 n.º 4 allows, there are always two or three meetings. -/
theorem meetings_two_or_three (e : Nat) : meetings e = 2 ∨ meetings e = 3 := by
  unfold meetings; split <;> simp

/-- The step from two to three meetings is exactly at three months of extension. -/
theorem meetings_cliff : meetings 2 = 2 ∧ meetings 3 = 3 := by decide

/-! ### Art. 54 — aptitude at the end of the 2.º ciclo -/

/-- Facts on which the conselho pedagógico deliberates. -/
structure AptitudeFacts where
  /-- final note of the 2.º ciclo (art. 52 n.º 6), hundredths of a valor -/
  note : Nat
  /-- n.º 3: deliberation that, despite ≥ 10 valores, the auditor reveals lack of adequacy -/
  lackOfAdequacy : Bool
  /-- n.º 4: deliberation, on the director's proposal and based on interim evaluations, of manifest lack of
  aproveitamento or adequacy -/
  manifestLackInterim : Bool

/-- Source: Lei 2/2008 [decreto] art. 54 n.º 2 (vigor 2013-07-04). Aproveitamento at 10 valores or more. -/
def aproveitamento (note : Nat) : Bool := note ≥ 10 * unit

/-- Source: Lei 2/2008 [decreto] art. 54 n.ºs 1–4 (vigor 2013-07-04). Aptitude: aproveitamento and no non-aptitude
deliberation under n.º 3 or n.º 4. -/
def apto (f : AptitudeFacts) : Bool :=
  aproveitamento f.note && !f.lackOfAdequacy && !f.manifestLackInterim

/-- Source: Lei 2/2008 [decreto] art. 54 n.º 5 (vigor 2013-07-04). Those found not apt are excluded from the course. -/
def excluded (f : AptitudeFacts) : Bool := !apto f

theorem below_ten_excluded (f : AptitudeFacts) (h : f.note < 10 * unit) : excluded f = true := by
  simp [excluded, apto, aproveitamento]; omega

theorem apto_iff (f : AptitudeFacts) :
    apto f = true ↔ (f.note ≥ 1000 ∧ f.lackOfAdequacy = false ∧ f.manifestLackInterim = false) := by
  simp [apto, aproveitamento, unit, and_assoc]

/-! ### Art. 55 — final classification and ranking -/

/-- An auditor's data for ranking (classifications in hundredths of a valor). -/
structure Auditor where
  c1 : Nat
  c2 : Nat
  concurso : Nat
  birth : Date
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 55 n.º 1 (vigor 2025-01-31). Final classification = 40 % of the 1.º ciclo +
60 % of the 2.º ciclo, kept exact in tenths of the input unit. -/
def finalTimes10 (a : Auditor) : Nat := 4 * a.c1 + 6 * a.c2

/-- Source: Lei 2/2008 [decreto] art. 55 n.º 2 (vigor 2025-01-31). `a` is graduated before `b`: higher final; on a tie,
successively higher 2.º ciclo, higher 1.º ciclo, higher concurso note, and the older (earlier birth date). -/
def rankedBefore (a b : Auditor) : Bool :=
  if finalTimes10 a ≠ finalTimes10 b then finalTimes10 a > finalTimes10 b
  else if a.c2 ≠ b.c2 then a.c2 > b.c2
  else if a.c1 ≠ b.c1 then a.c1 > b.c1
  else if a.concurso ≠ b.concurso then a.concurso > b.concurso
  else decide (a.birth < b.birth)

/-- Reading with a final classification rounded half up to the input unit. -/
def finalRounded (a : Auditor) : Nat := (finalTimes10 a + 5) / 10

/-- With the exact final, equal final and equal 2.º ciclo force equal 1.º ciclo: the third tie-break is dead. -/
theorem c1_tiebreak_dead_exact (a b : Auditor)
    (hf : finalTimes10 a = finalTimes10 b) (h2 : a.c2 = b.c2) : a.c1 = b.c1 := by
  simp [finalTimes10] at hf; omega

/-- With equal finals, a higher 2.º ciclo means a lower 1.º ciclo: the second tie-break favours the 2.º ciclo. -/
theorem tie_c2_higher_c1_lower (a b : Auditor)
    (hf : finalTimes10 a = finalTimes10 b) (h2 : a.c2 > b.c2) : a.c1 < b.c1 := by
  simp [finalTimes10] at hf; omega

/-- If the final is rounded, the third tie-break can operate. -/
theorem c1_tiebreak_live_rounded :
    ∃ a b : Auditor, finalRounded a = finalRounded b ∧ a.c2 = b.c2 ∧ a.c1 ≠ b.c1 :=
  ⟨⟨1, 0, 0, ⟨1990, 1, 1⟩⟩, ⟨0, 0, 0, ⟨1990, 1, 1⟩⟩, by decide⟩

/-- Two auditors with identical data (birth date included) are ordered by neither side: art. 55 n.º 2 leaves the tie open. -/
theorem ranking_residual_tie (a b : Auditor) (h : a = b) :
    rankedBefore a b = false ∧ rankedBefore b a = false := by
  subst h; simp [rankedBefore]; exact Nat.lt_irrefl _

/-- `rankedBefore` is asymmetric. -/
theorem rankedBefore_asymm (a b : Auditor) (h : rankedBefore a b = true) : rankedBefore b a = false := by
  unfold rankedBefore at *
  by_cases h1 : finalTimes10 a = finalTimes10 b
  · by_cases h2 : a.c2 = b.c2
    · by_cases h3 : a.c1 = b.c1
      · by_cases h4 : a.concurso = b.concurso
        · simp [h1, h2, h3, h4] at h ⊢
          show ¬ (b.birth.key < a.birth.key)
          have : a.birth.key < b.birth.key := h
          omega
        · simp [h1, h2, h3, h4, Ne.symm h4] at h ⊢; omega
      · simp [h1, h2, h3, Ne.symm h3] at h ⊢; omega
    · simp [h1, h2, Ne.symm h2] at h ⊢; omega
  · simp [h1, Ne.symm h1] at h ⊢; omega

/-! ### Art. 56 — preference for the stage location -/

/-- Source: Lei 2/2008 [decreto] art. 56 n.º 2 and art. 116 (vigor 2025-01-31). Last day to
indicate, in decreasing order of preference, the courts for the stage: five days from publication of
the list of art. 55 n.º 3. -/
def preferenceDeadline (C : Cal) (listPublished : Date) : Nat :=
  cpaEnd C false listPublished.toDays 5

/-- Source: Lei 2/2008 [decreto] art. 56 n.º 2 and art. 116 (vigor 2025-01-31). Request is
timely: filed from the publication of the list of art. 55 n.º 3 (the classification and ranking of
the auditores) to the deadline. The request ranks the courts, by preference. -/
def preferenceTimely (C : Cal) (listPublished filed : Date) : Bool :=
  decide (listPublished.toDays ≤ filed.toDays) &&
    decide (filed.toDays ≤ preferenceDeadline C listPublished)

/-! ### Arts. 61, 63, 66 — discipline -/

/-- Source: Lei 2/2008 [decreto] art. 61 (vigor 1900-01-01). Penalties applicable to auditores de justiça, in
increasing severity; suspension carries its length in days. -/
inductive Penalty where
  | advertencia
  | repreensaoRegistada
  | suspensao (days : Nat)
  | expulsao
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 61 c) (vigor 1900-01-01). Suspension of activities up to one month, counted from
its start date. -/
def validPenalty (start : Date) : Penalty → Bool
  | .suspensao d => decide (Date.addDays start d ≤ addMonths start 1)
  | _ => true

/-- Source: Lei 2/2008 [decreto] art. 63 (vigor 1900-01-01). The director may suspend preventively, up to 15 days, an
auditor under disciplinary procedure whose attendance is gravely disruptive of discipline. -/
def preventiveSuspensionAllowed (underProcedure graveDisruption : Bool) (days : Nat) : Bool :=
  underProcedure && graveDisruption && days ≤ 15

/-- Source: Lei 2/2008 [decreto] art. 66 n.º 1 (vigor 2025-01-31). After expulsion, admission to the concurso de
ingresso is barred for five years from the date of the decision. -/
def barredFromConcurso (expulsionDecision : Option Date) (concursoDate : Date) : Bool :=
  match expulsionDecision with
  | none => false
  | some d => decide (concursoDate < addYears d 5)

/-- Source: Lei 2/2008 [decreto] art. 66 n.º 2 (vigor 2025-01-31). The CEJ informs the hierarchical superior of an
offender who works for the State, a public institute or a public business entity of penalties c) and d) of art. 61. -/
def mustCommunicate (publicWorker : Bool) : Penalty → Bool
  | .suspensao _ => publicWorker
  | .expulsao => publicWorker
  | _ => false

example : barredFromConcurso (some ⟨2020, 3, 10⟩) ⟨2025, 3, 9⟩ = true := by decide
example : barredFromConcurso (some ⟨2020, 3, 10⟩) ⟨2025, 3, 10⟩ = false := by decide

/-- On a non-leap February start, a 28-day suspension is the most penalty c) allows. -/
example : validPenalty ⟨2027, 2, 1⟩ (.suspensao 28) = true ∧ validPenalty ⟨2027, 2, 1⟩ (.suspensao 29) = false := by
  decide

/-! ### Art. 70 — the stage -/

/-- Source: Lei 2/2008 [decreto] art. 70 n.ºs 1–2 (vigor 1900-01-01) and art. 116. Start of the
stage: 1 September following the approval in the course; when the 2.º ciclo was extended (art. 35),
15 days after publication of the graduation list. -/
def stageStart (C : Cal) (approval : Date) (cicloExtended : Bool) (listPublished : Date) : Date :=
  if cicloExtended then Date.ofDays (cpaEnd C false listPublished.toDays 15)
  else if approval < ⟨approval.y, 9, 1⟩ then ⟨approval.y, 9, 1⟩ else ⟨approval.y + 1, 9, 1⟩

/-- Source: Lei 2/2008 [decreto] art. 70 n.º 6 (vigor 1900-01-01). The Conselho Superior may extend the stage, after
hearing the conselho pedagógico, by at most six months, on justified ground. -/
def extensionAllowed (justifiedGround heardPedagogico : Bool) (months : Nat) : Bool :=
  months == 0 || (justifiedGround && heardPedagogico && months ≤ 6)

/-- Source: Lei 2/2008 [decreto] art. 70 n.ºs 1, 6 (vigor 1900-01-01). End of the stage: 12 months plus any extension. -/
def stageEnd (start : Date) (extensionMonths : Nat) : Date := addMonths start (12 + extensionMonths)

/-- A lawful extension keeps the stage at 18 months at most. -/
theorem stage_length_le_18 (j h : Bool) (m : Nat) (hm : extensionAllowed j h m = true) : 12 + m ≤ 18 := by
  simp [extensionAllowed] at hm; omega

example : preferenceDeadline pt ⟨2026, 7, 20⟩ <
    (stageStart pt ⟨2026, 7, 20⟩ true ⟨2026, 7, 20⟩).toDays := by
  decide +kernel

/-! ### Art. 77 — continuing training -/

/-- Source: Lei 2/2008 [decreto] art. 77 n.º 1 (vigor 1900-01-01) and art. 116. The plan is
disclosed to all magistrates by 15 September. -/
def planOnTime (C : Cal) (year : Nat) (disclosed : Date) : Bool :=
  decide (disclosed.toDays ≤ roll C.opn (Date.toDays ⟨year, 9, 15⟩))

/-- Source: Lei 2/2008 [decreto] art. 77 n.º 2 (vigor 1900-01-01) and art. 116. Requests for
authorisation to the Conselhos Superiores by 30 September. -/
def requestOnTime (C : Cal) (year : Nat) (filed : Date) : Bool :=
  decide (filed.toDays ≤ roll C.opn (Date.toDays ⟨year, 9, 30⟩))

/-- Source: Lei 2/2008 [decreto] art. 77 n.º 4 (vigor 1900-01-01) and art. 116. The CEJ informs
those authorised within the 30 days following the Conselho Superior's communication (n.º 3). -/
def cejNoticeDeadline (C : Cal) (communication : Date) : Nat :=
  cpaEnd C false communication.toDays 30

/-! ### Terms of office (arts. 80, 84, 86, 94, 95) -/

/-- Source: Lei 2/2008 [decreto] art. 80 n.º 2 (vigor 1900-01-01). Docentes serve three-year terms, renewable once,
save exceptionally to keep particularly relevant activities going. -/
def docenteRenewalAllowed (renewalsSoFar : Nat) (exceptional : Bool) : Bool := exceptional || renewalsSoFar < 1

/-- Source: Lei 2/2008 [decreto] art. 84 n.º 3 (vigor 2025-01-31); art. 94 n.º 1 (vigor 1900-01-01); art. 95 n.º 4
(vigor 2025-01-31). Coordinators, the director and directors-adjuntos: three-year terms, renewable without limit. -/
def openRenewalAllowed (_renewalsSoFar : Nat) : Bool := true

/-- Source: Lei 2/2008 [decreto] art. 86 n.ºs 3–4 (vigor 2025-01-31). Formadores: three-year terms renewable by equal
periods; designation and each renewal need the magistrate's agreement. -/
def formadorRenewalAllowed (_renewalsSoFar : Nat) (agrees : Bool) : Bool := agrees

/-- Term length in years for all the posts above. Source: Lei 2/2008 [decreto] art. 80 n.º 2 (vigor 1900-01-01). -/
def termYears : Nat := 3

/-- Longest tenure in years with a renewal rule, if `renewalsSoFar` renewals have been granted. -/
def tenure (renewals : Nat) : Nat := termYears * (renewals + 1)

/-- Without the exception, a docente serves at most 6 years. -/
theorem docente_max_six (r : Nat) (h : docenteRenewalAllowed r false = true) : tenure (r + 1) ≤ 6 := by
  simp [docenteRenewalAllowed] at h; simp [tenure, termYears]; omega

/-- Only the docente regime caps renewals: a second renewal is refused to a docente but open to the others. -/
theorem docente_cap_vs_others :
    docenteRenewalAllowed 1 false = false ∧ openRenewalAllowed 1 = true ∧ formadorRenewalAllowed 1 true = true := by
  decide

/-- Origins from which staff can be drawn. -/
inductive Origin where
  | magistradoJudicial | magistradoMP | professorUniversitario | advogado | outraPersonalidade
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Docentes: magistrates, university teachers,
lawyers and other personalities of recognised merit. -/
def docenteEligible (o : Origin) (recognisedMerit : Bool) : Bool :=
  match o with
  | .outraPersonalidade => recognisedMerit
  | _ => true

/-- Source: Lei 2/2008 [decreto] art. 94 n.º 1 (vigor 1900-01-01). Director: magistrates, university professors or
lawyers. -/
def directorEligible : Origin → Bool
  | .outraPersonalidade => false
  | _ => true

/-- Source: Lei 2/2008 [decreto] art. 95 n.º 5 (vigor 2025-01-31). Directors-adjuntos: judicial and Ministério Público
magistrates. -/
def adjuntoEligible : Origin → Bool
  | .magistradoJudicial => true
  | .magistradoMP => true
  | _ => false

theorem adjunto_eligible_director (o : Origin) (h : adjuntoEligible o = true) : directorEligible o = true := by
  cases o <;> simp_all [adjuntoEligible, directorEligible]

/-- Regime of a docente. -/
inductive Regime where | fullTime | partTime
  deriving DecidableEq, Repr

/-- How a docente is placed. -/
inductive Placement where | comissaoServico | acumulacao
  deriving DecidableEq, Repr

/-- Source: Lei 2/2008 [decreto] art. 80 n.ºs 3–5 (vigor 1900-01-01). Full-time docentes: comissão de serviço;
part-time docentes who are magistrates or public-sector workers in effective functions: acumulação; other part-time
docentes: comissão de serviço. -/
def placement (r : Regime) (publicSectorInFunctions : Bool) : Placement :=
  match r with
  | .fullTime => .comissaoServico
  | .partTime => if publicSectorInFunctions then .acumulacao else .comissaoServico

/-- Source: Lei 2/2008 [decreto] art. 80 n.º 6 (vigor 1900-01-01). Appointing a magistrate requires prior authorisation
of the respective Conselho Superior. -/
def docenteAppointmentAllowed (isMagistrate csAuthorised : Bool) : Bool := !isMagistrate || csAuthorised

/-- Source: Lei 2/2008 [decreto] art. 80 n.º 7 (vigor 1900-01-01); art. 94 n.º 2 (vigor 1900-01-01); art. 95 n.º 6
(vigor 2025-01-31). The comissão de serviço of the director, of the directors-adjuntos and of a full-time docente from
the public sector does not open a vacancy in the post of origin. -/
def opensVacancyAtOrigin (post : Nat) (fullTimePublicDocente : Bool) : Bool :=
  -- post: 0 = director, 1 = director-adjunto, 2 = docente
  match post with
  | 0 => false
  | 1 => false
  | _ => !fullTimePublicDocente

/-- Source: Lei 2/2008 [decreto] art. 95 n.º 1 (vigor 2025-01-31). Number of directors-adjuntos. -/
def numAdjuntos : Nat := 4

/-- Source: Lei 2/2008 [decreto] art. 94 n.º 3 (vigor 1900-01-01). The director is paid as a judge of the Supremo
Tribunal de Justiça (pay given as a parameter). -/
def directorPay (stjPay : Cents) : Cents := stjPay

/-- Source: Lei 2/2008 [decreto] art. 95 n.º 7 (vigor 2025-01-31). A director-adjunto is paid as a Relação judge, or,
at his option, at the pay of the post of origin. -/
def adjuntoPay (relacaoPay originPay : Cents) (optsForOrigin : Bool) : Cents :=
  if optsForOrigin then originPay else relacaoPay

/-- Choosing well, an adjunto never earns less than either alternative. -/
theorem adjunto_best_option (r o : Cents) :
    adjuntoPay r o (decide (o > r)) ≥ r ∧ adjuntoPay r o (decide (o > r)) ≥ o := by
  unfold adjuntoPay
  by_cases h : o > r
  · simp [h]; exact Int.le_of_lt h
  · simp [h]; exact Int.not_lt.mp h

/-! ### Art. 100 — deliberations -/

/-- Source: Lei 2/2008 [decreto] art. 100 n.º 1 (vigor 2013-07-04). Quorum: majority of the legal number of members
of the conselho geral, pedagógico or de disciplina. -/
def quorate (legal present : Nat) : Bool := 2 * present > legal

/-- Source: Lei 2/2008 [decreto] art. 100 n.ºs 1–2 (vigor 2013-07-04). A quorate deliberation passes by majority, the
president's vote deciding a tie. -/
def passes (legal present inFavour against : Nat) (presidentInFavour : Bool) : Bool :=
  quorate legal present &&
    (inFavour > against || (inFavour == against && presidentInFavour))

/-- Smallest quorum. -/
theorem quorum_min (legal present : Nat) : quorate legal present = true ↔ present ≥ legal / 2 + 1 := by
  simp [quorate]; omega

/-- With the casting vote, a quorate body never deadlocks: either the proposal or its negation carries
(reading the negation as the same vote with sides swapped and the president on the other side). -/
theorem no_deadlock (legal present f a : Nat) (p : Bool) (hq : quorate legal present = true) :
    passes legal present f a p = true ∨ passes legal present a f (!p) = true := by
  simp [passes, hq]
  by_cases h1 : f > a
  · omega
  · by_cases h2 : a > f
    · omega
    · cases p <;> simp <;> omega

end Law.Acts.Lei_2_2008.P014
