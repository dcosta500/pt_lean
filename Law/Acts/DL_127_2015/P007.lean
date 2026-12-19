import Law.Common
import Law.Prazos.Counting

/-!
# DL 127/2015 (Centros de Formação de Associação de Escolas, CFAE): organs, director, training plan, trainers

## Articles formalized
12 (comissão pedagógica: presidency, substitute elected by simple majority), 13 (conselho de diretores: ordinary
meeting once per quarter, extraordinary meeting on call or on request of a majority), 18 (director: four-year mandate,
deliberation at least 60 days before its end, at most three consecutive reconductions, at most four consecutive
mandates), 19 (selection: eligibility, publication, 30/40/30 weighting, incumbent excluded from the regulation, new
procedure within 10 working days), 23 (training plan: one to three years, approval by 30 July, exceptions), 24
(dissemination by 15 September, required contents), 25 (internal trainers: three school years for former bolseiros,
preparation hours capped by contact hours), 27 (training certified by the comissão pedagógica counts up to one fifth of
the compulsory hours of the step, no carry-over), 29 (training consultant: eligibility, pay capped at 6 × IAS a year),
31 (five regional networks, representative elected by simple majority), 32 (new internal regulations within 90 days).

## Modelling choices and readings
* "Maioria simples" is read as more votes for than against (`simpleMajority`). Art. 18 n.º 4 says "maioria simples dos
  membros do conselho de diretores"; we read it the same way (votes of the members), not as an absolute majority of all
  members. Art. 13 n.º 2 "a requerimento da maioria dos seus elementos" is an absolute majority of the members.
* Art. 18: mandate end = start + 48 months (`Law.Prazos.addMonths`); "até 60 dias antes do termo" is read as a
  deliberation on a day at least 60 calendar days before the end day. Reconductions (n.º 4) and consecutive mandates
  (n.º 5) are counted together: with the first mandate, three reconductions give exactly four mandates
  (`reconducao_consistente_com_mandatos`). n.º 5 also caps a further mandate won through a new procedimento concursal,
  which n.º 4 alone does not cover (`concurso_tambem_limitado`). For the first mandate, art. 34 n.º 3 (read from the
  DB: the mandate existing on entry into force counts as the first) is not encoded here.
* Art. 19 n.º 5: each criterion is scored on a common scale chosen by the electoral regulation (n.º 6); the weighted
  score is kept exact in percentage points times the scale (`weightedScore`). n.º 8: the 10 working days are counted
  from the day the procedure is found to have no valid candidacy (the text gives no trigger; it is an input), with the
  calendar of `Law.Prazos.Counting` (`addC` on business days, start day excluded).
* Art. 23 n.º 4: "até ao dia 30 de julho do ano escolar imediatamente anterior ao início da sua vigência": a school year
  holds a single 30 July, so the deadline is 30 July of the calendar year in which the previous school year ends; that
  year is an input (the school calendar is not in this act).
* Art. 27 n.º 2: one fifth of H hours is exactly 12·H minutes, so the cap is computed in minutes without rounding.
* Art. 29 n.º 4: IAS is a parameter (cents); pay is allowed only "no quadro dos fundos disponíveis" (a `Bool`).
* Art. 32 is a one-off deadline from the entry into force of the act (2015); the entry date is an input, since the
  entry-into-force article is not in the DB text read. The rule is spent but formalized as written.
* Facts left to judgment (reconhecido mérito, pertinência, "quando a situação o exija", fundamentação) are `Bool` inputs.

## Notes (not findings)
* Art. 12 n.º 4: the vice-president is elected among the members of the conselho de diretores, which by art. 13 n.º 1
  includes the CFAE director himself; electing the director as his own substitute would be pointless but harmless.
* Art. 19 n.º 6 gives the regulation to the conselho de diretores, which the director presides (art. 13 n.º 1); n.º 7
  removes the incumbent from that task. Consistent, encoded in `mayDraftRegulation`.
* Art. 19 n.º 6 calls the procedimento concursal regulation "regulamento eleitoral": wording only.
* Art. 23 n.º 4 (approval by 30 July) precedes art. 24 n.º 1 (dissemination by 15 September) by 47 days in the same
  calendar year (`aprovacao_antes_divulgacao`).

## Findings
None.

## Left out
Art. 12 n.ºs 1, 2, 5, 6, art. 25 n.ºs 3, 4, 7, art. 29 n.ºs 2, 3, 5 and art. 31 n.º 4 (functions, composition and
matters left to the internal regulation, with nothing to decide); art. 23 n.ºs 6 to 8 (European funding, beneficiary,
protocols); art. 25 n.º 8 (reference to DL 22/2014, art. 16 n.ºs 4 and 5, not read).
-/

namespace Law.Acts.DL_127_2015.P007

open Law
open Law.Prazos (addMonths addC Cal)

/-! ## Votes -/

/-- Source: DL 127/2015 [corpo] art. 12 n.º 4 (vigor 1900-01-01). "Maioria simples": more votes for than against. -/
def simpleMajority (yes no : Nat) : Bool := decide (no < yes)

/-! ## Art. 12 — comissão pedagógica -/

inductive Presider | diretor | vicePresidente
  deriving DecidableEq, Repr

/-- Source: DL 127/2015 [corpo] art. 12 n.ºs 3-4 (vigor 1900-01-01). The CFAE director presides; in his absence or
impediment, the vice-president does. -/
def presider (directorAbsentOrImpeded : Bool) : Presider :=
  if directorAbsentOrImpeded then .vicePresidente else .diretor

/-- Source: DL 127/2015 [corpo] art. 12 n.º 4 (vigor 1900-01-01). A candidate is elected vice-president if he is a
member of the conselho de diretores and obtains a simple majority of its members' votes. -/
def viceElected (memberOfConselho : Bool) (yes no : Nat) : Bool :=
  memberOfConselho && simpleMajority yes no

/-! ## Art. 13 — conselho de diretores -/

/-- Source: DL 127/2015 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Members: the directors of the associated schools
plus the CFAE director, who presides. -/
def conselhoSize (associatedSchools : Nat) : Nat := associatedSchools + 1

/-- Source: DL 127/2015 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Ordinary meetings: once per quarter; a year of
meeting counts is compliant if every quarter had at least one ordinary meeting. -/
def ordinaryMeetingsOk (q1 q2 q3 q4 : Nat) : Bool := 1 ≤ q1 && 1 ≤ q2 && 1 ≤ q3 && 1 ≤ q4

/-- Source: DL 127/2015 [corpo] art. 13 n.º 2 (vigor 1900-01-01). An extraordinary meeting is convened by the
president, on his own call or at the request of the majority (absolute) of the members. -/
def extraordinaryDue (associatedSchools : Nat) (presidentCalls : Bool) (requesters : Nat) : Bool :=
  presidentCalls || decide (conselhoSize associatedSchools < 2 * requesters)

/-- A request by more than half of the members forces the meeting whatever the president wants. -/
theorem requisicao_obriga (n r : Nat) (h : n + 1 < 2 * r) (p : Bool) : extraordinaryDue n p r = true := by
  simp [extraordinaryDue, conselhoSize, h]

/-! ## Art. 18 — director's mandate -/

/-- Source: DL 127/2015 [corpo] art. 18 n.º 1 (vigor 2023-10-24). The director is exempt from teaching; he may teach
only on his own initiative and in the subject for which he is professionally qualified. -/
def directorTeaches (ownInitiative qualifiedInSubject : Bool) : Bool := ownInitiative && qualifiedInSubject

/-- Source: DL 127/2015 [corpo] art. 18 n.º 2 (vigor 2023-10-24). The mandate lasts four years (48 months). -/
def mandateEnd (start : Date) : Date := addMonths start 48

/-- Source: DL 127/2015 [corpo] art. 18 n.º 3 (vigor 2023-10-24). The conselho de diretores deliberates on
reconduction or on opening a procedimento concursal up to 60 days before the end of the mandate. -/
def deliberationTimely (start decision : Date) : Bool :=
  decide (decision.toDays + 60 ≤ (mandateEnd start).toDays)

/-- Source: DL 127/2015 [corpo] art. 18 n.ºs 4-5 (vigor 2023-10-24). Reconduction: by simple majority, at most three
consecutive reconductions, and the resulting run of consecutive mandates may not exceed four. `consecutiveMandates`
counts the mandates already served in the run, including the current one. -/
def reconductionAllowed (priorReconductions consecutiveMandates yes no : Nat) : Bool :=
  decide (priorReconductions < 3) && decide (consecutiveMandates + 1 ≤ 4) && simpleMajority yes no

/-- Source: DL 127/2015 [corpo] art. 18 n.º 5 (vigor 2023-10-24). A director, however chosen (reconduction or a new
procedure), may start a new consecutive mandate only if the run stays within four mandates. -/
def mayStartConsecutiveMandate (consecutiveMandates : Nat) : Bool := decide (consecutiveMandates + 1 ≤ 4)

/-- When every mandate after the first came from reconduction (reconductions = mandates − 1), the cap of three
reconductions (n.º 4) and the cap of four mandates (n.º 5) coincide. -/
theorem reconducao_consistente_com_mandatos (k y n : Nat) :
    reconductionAllowed k (k + 1) y n = (decide (k < 3) && simpleMajority y n) := by
  unfold reconductionAllowed
  by_cases h : k < 3
  · simp [h, show k + 1 + 1 ≤ 4 by omega]
  · simp [h]

/-- n.º 5 bites where n.º 4 does not: a director in his fourth consecutive mandate, won by competition with no
reconduction, cannot be reconducted although he has no prior reconduction. -/
theorem concurso_tambem_limitado :
    reconductionAllowed 0 4 10 0 = false ∧ mayStartConsecutiveMandate 4 = false := by decide

/-! ## Art. 19 — selection of the director -/

/-- Source: DL 127/2015 [corpo] art. 19 n.º 2 (vigor 1900-01-01). The notice must be published simultaneously in the
premises of all associated schools, on the websites of the CFAE and of all associated schools, and in the DR 2.ª série
with an announcement in a national newspaper referring to it. -/
def noticeValid (allPremises cfaeWebsite allSchoolWebsites dr2 nationalPress simultaneous : Bool) : Bool :=
  allPremises && cfaeWebsite && allSchoolWebsites && dr2 && nationalPress && simultaneous

/-- Source: DL 127/2015 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Eligible: career teachers at the 4.º escalão or
above, with at least four years of pedagogical coordination or supervision and experience in teacher training. -/
def eligible (inCareer : Bool) (escalao coordYears : Nat) (trainingExperience : Bool) : Bool :=
  inCareer && decide (4 ≤ escalao) && decide (4 ≤ coordYears) && trainingExperience

/-- Source: DL 127/2015 [corpo] art. 19 n.º 4 (vigor 1900-01-01). Preference factor: doctorate, master's degree or
specialised training in management of training, pedagogical supervision, training of trainers, school administration
and management. -/
def preferential (doctor master specialisedTraining : Bool) : Bool := doctor || master || specialisedTraining

/-- Source: DL 127/2015 [corpo] art. 19 n.º 5 (vigor 1900-01-01). Weighted score (percent × scale): action project
30 %, curriculum vitae 40 %, interview 30 %. -/
def weightedScore (project cv interview : Nat) : Nat := 30 * project + 40 * cv + 30 * interview

/-- The weights add up to 100 %: equal marks on the three criteria give that mark. -/
theorem pesos_somam_100 (s : Nat) : weightedScore s s s = 100 * s := by
  unfold weightedScore; omega

/-- The CV weighs more than project or interview: one point on the CV outweighs one point on either other criterion. -/
theorem cv_pesa_mais (p c i : Nat) :
    weightedScore p (c + 1) i > weightedScore (p + 1) c i ∧ weightedScore p (c + 1) i > weightedScore p c (i + 1) := by
  unfold weightedScore; omega

/-- Source: DL 127/2015 [corpo] art. 19 n.ºs 6-7 (vigor 1900-01-01). The regulation is drawn up by the conselho de
diretores, without the director in office. -/
def mayDraftRegulation (memberOfConselho isIncumbentDirector : Bool) : Bool :=
  memberOfConselho && !isIncumbentDirector

/-- Source: DL 127/2015 [corpo] art. 19 n.º 8 (vigor 1900-01-01). With no candidacy, or only null ones, a new
procedure is opened within at most 10 working days (from `s`, the day this is established, start day excluded). -/
def reopenDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 10

/-- Source: DL 127/2015 [corpo] art. 19 n.º 8 (vigor 1900-01-01). Whether the new procedure (opened on day `d`, with
the publication of n.º 2) complies; it is required only when there was no valid candidacy. -/
def reopenTimely (C : Cal) (noCandidates allNull : Bool) (s d : Nat) : Bool :=
  !(noCandidates || allNull) || decide (s < d ∧ d ≤ reopenDeadline C s)

/-! ## Art. 23 — training plan -/

/-- Source: DL 127/2015 [corpo] art. 23 n.º 1 (vigor 1900-01-01). The plan is annual or multi-annual, up to three
years. -/
def planDurationOk (years : Nat) : Bool := decide (1 ≤ years ∧ years ≤ 3)

/-- Source: DL 127/2015 [corpo] art. 23 n.º 4 (vigor 1900-01-01). Approval deadline: 30 July of the school year before
the start of the plan; `prevSchoolYearEnd` is the calendar year in which that school year ends. -/
def approvalDeadline (prevSchoolYearEnd : Nat) : Date := ⟨prevSchoolYearEnd, 7, 30⟩

/-- Source: DL 127/2015 [corpo] art. 23 n.º 4 (vigor 1900-01-01). An item enters the plan validly if approved by the
deadline or, later, if it is a short-duration action considered pertinent. -/
def itemInclusionOk (prevSchoolYearEnd : Nat) (approval : Date) (shortDuration pertinent : Bool) : Bool :=
  decide (approval ≤ approvalDeadline prevSchoolYearEnd) || (shortDuration && pertinent)

/-- Source: DL 127/2015 [corpo] art. 23 n.º 5 (vigor 1900-01-01). Amendment of the plan: exceptional, when the situation
demands it, by decision of the conselho de diretores, reasoned and recorded in the minutes. -/
def amendmentOk (situationDemands byConselho reasoned minuted : Bool) : Bool :=
  situationDemands && byConselho && reasoned && minuted

/-! ## Art. 24 — dissemination -/

/-- Source: DL 127/2015 [corpo] art. 24 n.º 1 (vigor 1900-01-01). The plan is disseminated at the start of the school
year and by 15 September; `y` is the calendar year in which the school year starts. -/
def disseminationDeadline (y : Nat) : Date := ⟨y, 9, 15⟩

/-- Source: DL 127/2015 [corpo] art. 24 n.º 2 (vigor 1900-01-01). The announcement of each action states duration,
accreditation, attendance, assessment of trainees, place and calendar, and the trainer. -/
def announcementComplete (duration accreditation attendance assessment placeCalendar trainer : Bool) : Bool :=
  duration && accreditation && attendance && assessment && placeCalendar && trainer

/-- With the plan starting in the school year that begins in calendar year `y`, approval (art. 23 n.º 4) closes 47 days
before dissemination (art. 24 n.º 1). -/
theorem aprovacao_antes_divulgacao (y : Nat) :
    (approvalDeadline y).toDays + 47 = (disseminationDeadline y).toDays := by
  simp [approvalDeadline, disseminationDeadline, Date.toDays]

/-! ## Art. 25 — internal trainers -/

/-- Source: DL 127/2015 [corpo] art. 25 n.º 1 (vigor 1900-01-01). Members of the pool: CCPFC-certified teachers of the
staff of the associated schools, and other certified technicians of those schools. -/
def inPool (teacherOnStaff technicianOfSchool certified : Bool) : Bool :=
  certified && (teacherOnStaff || technicianOfSchool)

/-- Source: DL 127/2015 [corpo] art. 25 n.º 2 (vigor 1900-01-01). A teacher who held the equiparação a bolseiro stays in
the pool for at least three school years after the grant ends. -/
def formerBolseiroMayLeave (schoolYearsSinceGrant : Nat) : Bool := decide (3 ≤ schoolYearsSinceGrant)

/-- Source: DL 127/2015 [corpo] art. 25 n.º 6 (vigor 1900-01-01). Preparation hours granted to the trainer of an action
are capped by its contact (presencial) hours. -/
def prepHoursOk (prep contact : Nat) : Bool := decide (prep ≤ contact)

/-! ## Art. 27 — training certified by the comissão pedagógica -/

/-- Source: DL 127/2015 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Minutes of CP-certified training counted in a step:
at most one fifth of the compulsory training hours of that step (1/5 of H hours = 12·H minutes). -/
def countedMinutes (cpMinutes compulsoryHours : Nat) : Nat := min cpMinutes (12 * compulsoryHours)

/-- Source: DL 127/2015 [corpo] art. 27 n.º 2 (vigor 1900-01-01). "Não podendo transitar para outro escalão": what is
not counted in the step is lost, nothing passes to the next step. -/
def carriedToNextStep (_cpMinutes _compulsoryHours : Nat) : Nat := 0

/-- The counted share is exactly one fifth of the compulsory time at most, and the excess is lost. -/
theorem quinto_maximo (m h : Nat) :
    5 * countedMinutes m h ≤ 60 * h ∧
    countedMinutes m h + (m - countedMinutes m h) = m ∧ carriedToNextStep m h = 0 := by
  unfold countedMinutes carriedToNextStep; omega

/-! ## Art. 29 — training consultant -/

/-- Source: DL 127/2015 [corpo] art. 29 n.º 1 (vigor 1900-01-01). Designated by the comissão pedagógica among teachers
of recognised merit, holding a master's or doctorate in education, qualified by the CCPFC. -/
def consultantEligible (decidedByCP teacher recognisedMerit mastersOrDoctorateEducation ccpfcQualified : Bool) : Bool :=
  decidedByCP && teacher && recognisedMerit && mastersOrDoctorateEducation && ccpfcQualified

/-- Source: DL 127/2015 [corpo] art. 29 n.º 4 (vigor 1900-01-01). Pay is optional, within the funds available to the
CFAE, and may not exceed six times the IAS per year. -/
def consultantPayOk (ias annualPay : Cents) (fundsAvailable : Bool) : Bool :=
  annualPay == 0 || (fundsAvailable && decide (0 < annualPay ∧ annualPay ≤ 6 * ias))

theorem pagamento_maximo (ias p : Cents) (f : Bool) (h : consultantPayOk ias p f = true) : p ≤ 6 * ias ∨ p = 0 := by
  unfold consultantPayOk at h
  by_cases hp : p = 0
  · exact Or.inr hp
  · left
    simp [hp] at h
    exact h.2.2

/-! ## Art. 31 — regional networks -/

/-- Source: DL 127/2015 [corpo] art. 31 n.ºs 1-2 (vigor 1900-01-01). Five regional networks, one per Direção de
Serviços Regional de Educação. -/
inductive Rede | norte | centro | lisboaValeTejo | alentejo | algarve
  deriving DecidableEq, Repr

def redes : List Rede := [.norte, .centro, .lisboaValeTejo, .alentejo, .algarve]

theorem cinco_redes : redes.length = 5 ∧ ∀ r : Rede, r ∈ redes := by
  refine ⟨rfl, ?_⟩; intro r; cases r <;> decide

/-- Source: DL 127/2015 [corpo] art. 31 n.º 3 (vigor 1900-01-01). The representative is a CFAE director of the network,
elected by simple majority at a general meeting of its directors expressly convened for that purpose. -/
def representativeElected (directorInNetwork meetingExpresslyConvened : Bool) (yes no : Nat) : Bool :=
  directorInNetwork && meetingExpresslyConvened && simpleMajority yes no

/-! ## Art. 32 — new internal regulations -/

/-- Source: DL 127/2015 [corpo] art. 32 (vigor 1900-01-01). New internal regulations are approved within at most 90 days
of the entry into force of the act (start day excluded). -/
def regulationDeadline (entry : Date) : Date := entry.addDays 90

def regulationTimely (entry approval : Date) : Bool :=
  decide (approval.toDays ≤ (regulationDeadline entry).toDays)

end Law.Acts.DL_127_2015.P007
