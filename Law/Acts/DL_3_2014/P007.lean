import Law.Common

/-!
# DL 3/2014 (Estatuto do Pessoal do Corpo da Guarda Prisional) — batch 007

## Articles formalized (all 19; nothing is triaged)
* decreto art. 5: exceptional recruitment to comissário prisional (who is a necessary candidate, waiver of the
  course of art. 35, the 90-day deadline to open the procedure).
* decreto art. 6: exceptional recruitment to chefe principal (who keeps the posts, the 180-day deadline).
* anexo art. 15: strike — mandatory minimum services, who heads the staff on duty, immediate presentation in habeas
  corpus / release cases and the 24-hour presentation of self-reporting or wanted persons.
* anexo art. 17: uniform — annual contribution (PSP amount as a parameter), third-party damage, full initial issue,
  the two-year wait before the annual contribution.
* anexo art. 23: fitness — tests, temporary removal (≤ 30 days, reasoned order), what happens at the end.
* anexo art. 31: ingress — course + experimental period, course length ≥ 6 months, course inside the experimental
  period except for guarda, return to the former post on failure.
* anexo arts. 33, 34, 35, 37: admission requirements for chefe, chefe principal, comissário prisional, guarda principal.
* anexo art. 36: requirements for guarda (ages 18–35 on two different reference dates, minimum heights, etc.).
* anexo art. 38: definitive appointment, regime during the course, experimental period of 6 months / 1 year.
* anexo art. 41: days off to settle in after mobility (5 / 10 consecutive days, > 90 km), taken just before reporting.
* anexo art. 55: island supplement, 15 % of base pay.
* anexo art. 63: shift work — definition, ≤ 6 consecutive working days, night period 22h00–07h00, the 2-hour test for
  the shift supplement.
* anexo art. 64: mobility compensation on promotion (30 / 60 / 30 days of ajudas de custo, baggage up to 4 m³,
  exclusion during the experimental period and first placement).
* anexo arts. 2, 8, 9 — these are the articles of **Anexo II** of the Estatuto (training rules); the DB files them under
  ctx `anexo` with the same labels as arts. 2, 8, 9 of the Estatuto itself: annual training plan (30 November,
  15 December), initial training (9 months, practice ≥ 3 months), continuous training (annual shooting + ≥ 12 h).

## Modelling choices and readings
* Entry into force (decreto art. 9, outside the batch, read from the DB): "1.º dia do mês seguinte ao da sua
  publicação"; publication 2014-01-09 (DB header), hence 2014-02-01. "No prazo de N dias a contar da data da entrada em
  vigor" is read as calendar days, the last day being `addDays vigor N` (the day of entry not counted).
* Performance ratings: "menção qualitativa de 'Suficiente' nos últimos cinco anos" is read as *at least* Suficiente in
  each of the last five years (a literal "exactly Suficiente" would exclude better-rated workers). Ratings are given as
  two Bools per year (`atLeastSuficiente`, `muitoBom`), the rating scale itself is not in the batch text.
* anexo art. 36 b): age ≥ 18 on the candidature deadline; "não exceder 35 anos" read as age ≤ 35 (completed years) on
  31 December of the year the procedure is opened. c): "Ter 1,60 m ou 1,65 m" read as minimum heights (in cm).
  a): nationality is required unless dispensed (dispensation is an input). e)–h) are judgment inputs.
* anexo art. 17 n.º 4: "decorridos dois anos" — the contribution is due from the same calendar day two years later
  (a 29 February issue date gives 1 March under the date-key comparison).
* anexo art. 41 / 64: "localidade que diste mais de 90 km" is strict (> 90). The kind of move is an input:
  same-region/continent move with a distance, move between islands of the same region, or continent↔region /
  region↔region. art. 41 n.º 1 treats moves between islands as an alternative to the 90 km test; art. 64 n.º 3 applies
  to moves between islands without a distance test; both still require an effective change of residence.
  The art. 41 days are an upper bound ("até").
* anexo art. 63 n.º 6: a shift is a start minute in [0, 1440) and a length ≤ 1440 minutes; the night windows are
  [00h00, 07h00) of the first day, [22h00, 07h00) across midnight and [22h00, …) of the second day. A shift is
  "totalmente coincidente" if all of it is in the night windows; "parcialmente" if ≥ 120 minutes are.
* anexo art. 15: the minimum services are a list; a minimum-services plan is lawful only if it covers all of them.
* Anexo II art. 9: the obligatory matters are listed in Anexo II artigo 7.º (outside the batch); they are a predicate
  parameter here.

## Findings
* Course length against experimental period (anexo art. 31 n.os 3 and 4, art. 38 n.º 3, Anexo II
  art. 8 n.º 1 a)): depends on the reading. For every category other than guarda the ingress
  course «decorre durante o período experimental», which is «de seis meses». Anexo II art. 8 says
  of the «formação inicial» that «A duração do curso é de nove meses». If it is the ingress course
  of every category (it speaks of the «respetiva categoria e carreira»), nine months do not fit in
  six (`nine_months_do_not_fit_non_guarda`). If it is only the ingress of guardas, whose period is
  one year, it fits and there is no conflict (`initial_training_fits_guarda`); anexo art. 10 n.º 2
  supports this, with its «formação inicial de guardas, para ingresso na carreira de guarda
  prisional». In both readings, the course of the other categories, which cannot last less than
  six months (art. 31 n.º 3), must last exactly six (`course_inside_period_forces_six`): a
  consequence, not a conflict.

## Notes (not findings)
* anexo art. 23 n.º 4 refers to "exames e testes referidos no número anterior", but n.º 3 is revoked; the tests are
  those of n.º 2, and they are read as such (a stale cross-reference after the revocation).
* anexo art. 35 n.º 2 b)/c): a chefe principal needs at least Suficiente in all of the last five years, while a chefe
  needs Muito Bom in three of five and nothing about the other two; so a chefe can qualify with two years below
  Suficiente, while a chefe principal with four Muito Bom and one year below Suficiente cannot
  (`art35_chefe_vs_chefe_principal`). A policy choice, not an inconsistency.
* decreto arts. 5 and 6 are spent transitional rules (deadlines 2014-05-02 and 2014-07-31 on the reading above); they are
  still formalized.

## Left out
Art. 15 n.º 1 (bare reference to the constitutional right), art. 17 n.º 2 right of recourse,
art. 31 n.º 2 and art. 23 n.º 2 (delegations to portaria / "lei própria"), Anexo II art. 2 n.º 2,
3, 5 (content of the form and of the plans), Anexo II art. 8 n.º 2–4 (evaluation, regulations,
list of subjects) beyond a Bool.
-/

namespace Law.Acts.DL_3_2014.P007

open Law

/-! ## Categories and dates -/

/-- The categories of the two careers of the CGP (as named in arts. 33–38). -/
inductive Category
  | guarda | guardaPrincipal | chefe | chefePrincipal | comissario
  deriving DecidableEq, Repr

/-- Source: DL 3/2014 [decreto] art. 9 (vigor 1900-01-01). Entry into force: the first day of the month after
publication (publication 2014-01-09, DB header), i.e. 2014-02-01. -/
def publication : Date := ⟨2014, 1, 9⟩

/-- Source: DL 3/2014 [decreto] art. 9 (vigor 1900-01-01). First day of the month following publication. -/
def firstOfNextMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

def entryIntoForce : Date := firstOfNextMonth publication

theorem entryIntoForce_eq : entryIntoForce = ⟨2014, 2, 1⟩ := by decide

/-! ## Decreto art. 5 — exceptional recruitment to comissário prisional -/

/-- A worker of the CGP for the transitional rules of decreto arts. 5 and 6. -/
structure TransitionWorker where
  /-- Transited under art. 3 n.º 1 b) (chefe → chefe principal). -/
  transitedB : Bool
  /-- Transited under art. 3 n.º 1 c) (subchefe principal / subchefe → chefe). -/
  transitedC : Bool
  /-- Fills a comissário post (art. 42 n.º 2 of the Estatuto) under internal inter-category mobility. -/
  fillsComissarioPost : Bool
  /-- On the date of entry into force, heads the surveillance and security services of a prison. -/
  headsSecurityAtEntry : Bool
  deriving Repr

/-- Source: DL 3/2014 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Necessary candidate ("opositor necessário") to the
first procedure for comissário prisional. -/
def art5NecessaryCandidate (w : TransitionWorker) : Bool := w.transitedB && w.fillsComissarioPost

/-- Source: DL 3/2014 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Admission to comissário prisional in that
procedure: the specific course of artigo 35.º of the Estatuto is waived for the art. 5 n.º 1 workers. -/
def art5CourseRequired (w : TransitionWorker) : Bool := !art5NecessaryCandidate w

/-- Source: DL 3/2014 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Last day to open the procedure: 90 days from entry
into force. -/
def art5Deadline : Date := entryIntoForce.addDays 90

/-- Source: DL 3/2014 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The procedure was opened in time. -/
def art5OpenedInTime (opened : Date) : Bool := decide (entryIntoForce ≤ opened) && decide (opened ≤ art5Deadline)

theorem art5Deadline_eq : art5Deadline = ⟨2014, 5, 2⟩ := by decide +kernel

/-! ## Decreto art. 6 — exceptional recruitment to chefe principal -/

/-- Source: DL 3/2014 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Keeps the heading functions (and the post, in
inter-category mobility, by order of the director-general). -/
def art6KeepsFunctions (w : TransitionWorker) : Bool := w.transitedC && w.headsSecurityAtEntry

/-- Source: DL 3/2014 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The same workers are necessary candidates to the first
procedure for chefe principal. -/
def art6NecessaryCandidate (w : TransitionWorker) : Bool := art6KeepsFunctions w

/-- Source: DL 3/2014 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Last day to open that procedure: 180 days from entry
into force. -/
def art6Deadline : Date := entryIntoForce.addDays 180

theorem art6Deadline_eq : art6Deadline = ⟨2014, 7, 31⟩ := by decide +kernel

/-- A worker cannot be a necessary candidate under both art. 5 and art. 6 if the two transitions are exclusive. -/
theorem art5_art6_disjoint (w : TransitionWorker) (h : ¬ (w.transitedB = true ∧ w.transitedC = true)) :
    ¬ (art5NecessaryCandidate w = true ∧ art6NecessaryCandidate w = true) := by
  cases hb : w.transitedB <;> cases hc : w.transitedC <;>
    simp_all [art5NecessaryCandidate, art6NecessaryCandidate, art6KeepsFunctions]

/-! ## Anexo art. 15 — strike -/

/-- The minimum services named in art. 15 n.º 2–4. -/
inductive MinService
  | inmateSurveillance | facilitySecurity | commandOfStaffOnDuty
  | habeasCorpusPresentation | releasePresentation | presentation24h
  | food | hygiene | medicalCare | medication
  deriving DecidableEq, Repr

/-- Source: DL 3/2014 [anexo] art. 15 n.º 2, 3, 4 (vigor 1900-01-01). The services that must always be assured
during a strike. -/
def mandatoryMinServices : List MinService :=
  [.inmateSurveillance, .facilitySecurity, .commandOfStaffOnDuty,
   .habeasCorpusPresentation, .releasePresentation, .presentation24h,
   .food, .hygiene, .medicalCare, .medication]

/-- Source: DL 3/2014 [anexo] art. 15 n.º 2, 3, 4 (vigor 1900-01-01). A minimum-services plan is lawful only if it
covers every mandatory service. -/
def minServicesLawful (plan : List MinService) : Bool := mandatoryMinServices.all (· ∈ plan)

inductive StrikeCommander | comissario | legalSubstitute
  deriving DecidableEq, Repr

/-- Source: DL 3/2014 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Who heads the staff on duty during the strike: the
comissário prisional, or in his absence or impediment his legal substitute. -/
def strikeCommander (comissarioAvailable : Bool) : StrikeCommander :=
  if comissarioAvailable then .comissario else .legalSubstitute

/-- Source: DL 3/2014 [anexo] art. 15 n.º 3 (vigor 1900-01-01). A person who reports to a prison declaring to have
committed a crime, or against whom there is an arrest warrant, is presented to the judicial authority within 24 h. -/
def presentation24hInTime (hoursElapsed : Nat) : Bool := hoursElapsed ≤ 24

/-- Source: DL 3/2014 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Habeas corpus or possible release: presentation is
immediate and within the legal deadline set for it (an input). -/
def habeasPresentationInTime (hoursElapsed legalDeadlineHours : Nat) : Bool := hoursElapsed ≤ legalDeadlineHours

theorem minServices_strike_cannot_drop (s : MinService) (plan : List MinService)
    (h : minServicesLawful plan = true) : s ∈ plan := by
  unfold minServicesLawful at h
  rw [List.all_eq_true] at h
  have := h s (by cases s <;> simp [mandatoryMinServices])
  simpa using this

/-! ## Anexo art. 17 — uniform -/

/-- Same calendar day `k` years later. -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DL 3/2014 [anexo] art. 17 n.º 1, 4 (vigor 1900-01-01). Annual uniform contribution of a worker in service:
the PSP amount (a parameter), due only once two years have passed since the full initial issue of n.º 3. -/
def annualUniformContribution (inService : Bool) (pspAmount : Cents) (initialIssue today : Date) : Cents :=
  if inService && decide (plusYears initialIssue 2 ≤ today) then pspAmount else 0

/-- Source: DL 3/2014 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Uniform damaged in service through the fault of a
third party: borne by the DGRSP (with right of recourse). -/
def damagedUniformBorneByDGRSP (damagedInService thirdPartyFault : Bool) : Bool := damagedInService && thirdPartyFault

/-- Source: DL 3/2014 [anexo] art. 17 n.º 3 (vigor 1900-01-01). On entry into the CGP careers: a full uniform issue. -/
def fullIssueOnEntry (enteringCareer : Bool) : Bool := enteringCareer

theorem uniform_nothing_first_two_years (pspAmount : Cents) (t : Date) (k : Nat) (hk : k < 2) :
    annualUniformContribution true pspAmount t (plusYears t k) = 0 := by
  have : ¬ (plusYears t 2 ≤ plusYears t k) := by
    show ¬ ((plusYears t 2).key ≤ (plusYears t k).key)
    simp only [plusYears, Date.key]
    have : (t.y + k) * 10000 < (t.y + 2) * 10000 := by omega
    omega
  simp [annualUniformContribution, this]

/-! ## Anexo art. 23 — physical and psychological fitness -/

inductive RemovalEnd | resumeFunctions | medicalBoard
  deriving DecidableEq, Repr

/-- Source: DL 3/2014 [anexo] art. 23 n.º 4, 6 (vigor 2017-04-01). A temporary removal from functions is lawful when
the test results indicate a need for clinical support, it is ordered by reasoned order of the director-general, and it
lasts at most 30 days. -/
def removalLawful (testsIndicateClinicalNeed reasonedOrder : Bool) (days : Nat) : Bool :=
  testsIndicateClinicalNeed && reasonedOrder && days ≤ 30

/-- Source: DL 3/2014 [anexo] art. 23 n.º 6 (vigor 2017-04-01). At the end of the removal the worker, by order of the
director-general, resumes functions or is sent to a medical board (the choice is the input). -/
def removalOutcome (sendToBoard : Bool) : RemovalEnd :=
  if sendToBoard then .medicalBoard else .resumeFunctions

/-- Source: DL 3/2014 [anexo] art. 23 n.º 5 (vigor 2017-04-01). Base pay during the removal: unchanged (other
functions compatible with the category are assigned; the duty of attendance stays). -/
def basePayDuringRemoval (basePay : Cents) : Cents := basePay

/-! ## Anexo art. 31 and 38 — ingress, experimental period -/

/-- Source: DL 3/2014 [anexo] art. 38 n.º 3 (vigor 1900-01-01). Experimental period before definitive appointment, in
months: one year for guarda, six months for every other category. -/
def experimentalMonths : Category → Nat
  | .guarda => 12
  | _ => 6

inductive CourseRegime | comissaoServico | nomeacaoTransitoria
  deriving DecidableEq, Repr

/-- Source: DL 3/2014 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Regime during the ingress course: comissão de serviço
if the trainee already holds an indefinite public employment relationship, else transitional appointment. -/
def courseRegime (holdsIndefinitePublicEmployment : Bool) : CourseRegime :=
  if holdsIndefinitePublicEmployment then .comissaoServico else .nomeacaoTransitoria

/-- Source: DL 3/2014 [anexo] art. 38 n.º 1, 3 (vigor 1900-01-01). Definitive appointment: only after the experimental
period has been completed with success. -/
def definitiveAppointment (c : Category) (monthsServed : Nat) (success : Bool) : Bool :=
  success && decide (experimentalMonths c ≤ monthsServed)

/-- Source: DL 3/2014 [anexo] art. 31 n.º 1 (vigor 1900-01-01). Ingress into a career/category: approval in the
specific course where required, and successful completion of the experimental period. -/
def ingressGranted (courseRequired courseApproved experimentalSuccess : Bool) : Bool :=
  (!courseRequired || courseApproved) && experimentalSuccess

/-- Source: DL 3/2014 [anexo] art. 31 n.º 3 (vigor 1900-01-01). Ingress courses have a theoretical and a practical
component and last at least six months. -/
def courseLawful (hasTheory hasPractice : Bool) (months : Nat) : Bool := hasTheory && hasPractice && 6 ≤ months

/-- Source: DL 3/2014 [anexo] art. 31 n.º 4 (vigor 1900-01-01). The course runs during the experimental period, except
for ingress into guarda; read as: it must fit within that period. -/
def courseFitsTiming (c : Category) (months : Nat) : Bool :=
  c == .guarda || months ≤ experimentalMonths c

/-- Source: DL 3/2014 [anexo] art. 31 n.º 5 (vigor 1900-01-01). A CGP worker appointed elsewhere in the public
administration who fails that experimental period returns to the former CGP status and post. -/
def returnsToCGPPost (wasCGPWorker failedExperimental : Bool) : Bool := wasCGPWorker && failedExperimental

/-- With art. 38 n.º 3: outside guarda, a lawful course that runs inside the experimental period
lasts exactly six months. A consequence, not a conflict. -/
theorem course_inside_period_forces_six (c : Category) (hc : c ≠ .guarda) (m : Nat) :
    (courseLawful true true m = true ∧ courseFitsTiming c m = true) ↔ m = 6 := by
  cases c <;> simp_all [courseLawful, courseFitsTiming, experimentalMonths] <;> omega

/-! ## Anexo II art. 8 — initial training -/

/-- Source: DL 3/2014 [anexo] art. 8 n.º 1 a) (vigor 1900-01-01) (Anexo II). Initial training course: nine months. -/
def initialTrainingMonths : Nat := 9

/-- Source: DL 3/2014 [anexo] art. 8 n.º 1 a), b), n.º 2 (vigor 1900-01-01) (Anexo II). An initial-training course is
lawful if it lasts nine months, the practical part lasts at least three, trainees are lodged, and it is evaluated and
classified. -/
def initialTrainingLawful (totalMonths practiceMonths : Nat) (lodging evaluated : Bool) : Bool :=
  totalMonths == initialTrainingMonths && 3 ≤ practiceMonths && practiceMonths ≤ totalMonths && lodging && evaluated

theorem initial_training_theory_at_most_six (t p : Nat) (l e : Bool)
    (h : initialTrainingLawful t p l e = true) : t - p ≤ 6 := by
  simp [initialTrainingLawful, initialTrainingMonths] at h
  omega

/-- Nine months do not fit in the six-month experimental period of a category other than guarda
(art. 31 n.º 4, art. 38 n.º 3). A conflict only if Anexo II art. 8 covers those categories; if it
is only the training of guardas, there is none. -/
theorem nine_months_do_not_fit_non_guarda (c : Category) (hc : c ≠ .guarda) :
    courseFitsTiming c initialTrainingMonths = false := by
  cases c <;> simp_all [courseFitsTiming, experimentalMonths, initialTrainingMonths]

/-- For guarda the nine months satisfy art. 31 n.º 3 and the timing rule. -/
theorem initial_training_fits_guarda :
    courseLawful true true initialTrainingMonths = true ∧ courseFitsTiming .guarda initialTrainingMonths = true := by
  decide

/-! ## Anexo arts. 33–37 — recruitment requirements -/

/-- A year's performance evaluation. -/
structure YearRating where
  atLeastSuficiente : Bool
  muitoBom : Bool
  deriving Repr

/-- At least Suficiente in each of the last five years (the list holds the last five ratings). -/
def suficienteLastFive (r : List YearRating) : Bool := r.length == 5 && r.all (·.atLeastSuficiente)

/-- Muito Bom in at least three of the last five years. -/
def muitoBomThreeOfFive (r : List YearRating) : Bool := r.length == 5 && 3 ≤ (r.filter (·.muitoBom)).length

/-- Source: DL 3/2014 [anexo] art. 33 n.º 1, 2 (vigor 1900-01-01). Admission to the procedure (for the course) for
chefe: member of the guarda career, ≥ 5 years of effective service in that career, at least Suficiente in the last
five years. -/
def chefeAdmissible (inGuardaCareer : Bool) (yearsInGuardaCareer : Nat) (r : List YearRating) : Bool :=
  inGuardaCareer && 5 ≤ yearsInGuardaCareer && suficienteLastFive r

/-- Source: DL 3/2014 [anexo] art. 34 n.º 1, 2 (vigor 1900-01-01). Admission for chefe principal: in the category chefe,
≥ 5 years of effective service in that category, at least Suficiente in the last five years. -/
def chefePrincipalAdmissible (c : Category) (yearsAsChefe : Nat) (r : List YearRating) : Bool :=
  c == .chefe && 5 ≤ yearsAsChefe && suficienteLastFive r

/-- Source: DL 3/2014 [anexo] art. 35 n.º 1, 2, 3 (vigor 1900-01-01). Admission (for the course) for comissário
prisional: chefe principal or chefe, ≥ 5 years in the chefe career, the rating test of the own category (b for chefe
principal, c for chefe), and the adequate degree defined in the staff maps (an input). -/
def comissarioAdmissible (c : Category) (yearsInChefeCareer : Nat) (r : List YearRating) (adequateDegree : Bool) :
    Bool :=
  let ratingOk := match c with
    | .chefePrincipal => suficienteLastFive r
    | .chefe => muitoBomThreeOfFive r
    | _ => false
  (c == .chefePrincipal || c == .chefe) && 5 ≤ yearsInChefeCareer && ratingOk && adequateDegree

/-- Source: DL 3/2014 [anexo] art. 37 n.º 1, 2 (vigor 1900-01-01). Admission for guarda principal: in the category
guarda, ≥ 5 years in the guarda career, at least Suficiente in the last five years. -/
def guardaPrincipalAdmissible (c : Category) (yearsInGuardaCareer : Nat) (r : List YearRating) : Bool :=
  c == .guarda && 5 ≤ yearsInGuardaCareer && suficienteLastFive r

/-- Note: a chefe may qualify with two years below Suficiente, a chefe principal with four Muito Bom and one weak year
may not. -/
theorem art35_chefe_vs_chefe_principal :
    let mb : YearRating := ⟨true, true⟩
    let weak : YearRating := ⟨false, false⟩
    comissarioAdmissible .chefe 5 [mb, mb, mb, weak, weak] true = true ∧
    comissarioAdmissible .chefePrincipal 5 [mb, mb, mb, mb, weak] true = false := by
  decide

/-- Completed years of age on date `d` for a person born on `b`. -/
def ageOn (b d : Date) : Nat :=
  d.y - b.y - (if d.m < b.m ∨ (d.m = b.m ∧ d.d < b.d) then 1 else 0)

inductive Sex | female | male
  deriving DecidableEq, Repr

/-- Inputs for the guarda requirements of art. 36. -/
structure GuardaCandidate where
  birth : Date
  sex : Sex
  heightCm : Nat
  portuguese : Bool
  nationalityDispensed : Bool
  secondaryEducation12 : Bool
  noCriminalRecord : Bool
  notBarred : Bool
  physicallyAndPsychologicallyFit : Bool
  vaccinationsDone : Bool
  deriving Repr

/-- Source: DL 3/2014 [anexo] art. 36 c) (vigor 2026-03-14). Minimum height: 1,60 m (female), 1,65 m (male). -/
def minHeightCm : Sex → Nat
  | .female => 160
  | .male => 165

/-- Source: DL 3/2014 [anexo] art. 36 a)–h) (vigor 2026-03-14). Requirements for recruitment to guarda (in addition
to the procedure and the specific course): `deadline` is the end of the candidature period, `openYear` the year the
procedure is opened. -/
def guardaEligible (p : GuardaCandidate) (deadline : Date) (openYear : Nat) : Bool :=
  (p.portuguese || p.nationalityDispensed)
  && 18 ≤ ageOn p.birth deadline
  && ageOn p.birth ⟨openYear, 12, 31⟩ ≤ 35
  && minHeightCm p.sex ≤ p.heightCm
  && p.secondaryEducation12 && p.noCriminalRecord && p.notBarred
  && p.physicallyAndPsychologicallyFit && p.vaccinationsDone

/-- The upper age limit, measured at the end of the opening year, means an eligible candidate is born no earlier than
`openYear - 35` (a 35th birthday on 31 December still qualifies, a 36th one does not; for a birth date with month ≤ 12 and day ≤ 31). -/
theorem guarda_birth_year_bound (p : GuardaCandidate) (deadline : Date) (y : Nat)
    (h : guardaEligible p deadline y = true) (hm : p.birth.m ≤ 12) (hd : p.birth.d ≤ 31) : y - 35 ≤ p.birth.y := by
  have h3 : ageOn p.birth ⟨y, 12, 31⟩ ≤ 35 := by
    simp only [guardaEligible, Bool.and_eq_true, decide_eq_true_eq] at h
    exact h.1.1.1.1.1.1.2
  unfold ageOn at h3
  split at h3 <;> simp_all <;> omega

/-! ## Anexo art. 41 and 64 — mobility -/

/-- The kind of move. -/
inductive Move
  /-- Move within the continent or within one island, with the distance in km. -/
  | local (km : Nat)
  /-- Between islands of the same autonomous region. -/
  | interIslandSameRegion
  /-- Continent → region, between regions, or region → continent. -/
  | continentRegion
  deriving DecidableEq, Repr

/-- Source: DL 3/2014 [anexo] art. 41 n.º 1, 2 (vigor 1900-01-01). Maximum consecutive days off to settle in after a
placement by internal mobility with an effective change of residence: 5 (> 90 km, or between islands of the same
region), 10 (continent↔region or between regions); otherwise none. -/
def settlingDaysMax (mv : Move) (changedResidence : Bool) : Nat :=
  if !changedResidence then 0 else
  match mv with
  | .local km => if 90 < km then 5 else 0
  | .interIslandSameRegion => 5
  | .continentRegion => 10

/-- Source: DL 3/2014 [anexo] art. 41 n.º 3 (vigor 1900-01-01). The days are taken in the period immediately before
the reporting date: the days off are the `n` days ending the day before reporting. -/
def settlingPeriodStart (reporting : Date) (n : Nat) : Nat := reporting.toDays - n

/-- Source: DL 3/2014 [anexo] art. 41 n.º 3 (vigor 1900-01-01). A requested day `d` (as a day number) is a lawful
settling day if it lies in the `n` days immediately before reporting, `n` within the maximum. -/
def settlingDayLawful (mv : Move) (changedResidence : Bool) (reporting : Date) (n d : Nat) : Bool :=
  n ≤ settlingDaysMax mv changedResidence && settlingPeriodStart reporting n ≤ d && d < reporting.toDays

/-- Mobility compensation entitlement. -/
structure MobilityComp where
  perDiemDays : Nat
  familyTransport : Bool
  baggageM3Max : Nat
  deriving DecidableEq, Repr

def noComp : MobilityComp := ⟨0, false, 0⟩

/-- Source: DL 3/2014 [anexo] art. 64 n.º 1, 2, 3, 4 (vigor 1900-01-01). Compensation for a placement on designation in
a higher category with an effective change of residence: > 90 km → 30 days of per diem + family transport;
continent↔region or between regions → 60 days + transport incl. baggage up to 4 m³; between islands of the same
region → the n.º 2 regime with 30 days. Nothing during the ingress experimental period or on first placement. -/
def mobilityCompensation (mv : Move) (changedResidence experimentalOrFirstPlacement : Bool) : MobilityComp :=
  if experimentalOrFirstPlacement || !changedResidence then noComp else
  match mv with
  | .local km => if 90 < km then ⟨30, true, 0⟩ else noComp
  | .continentRegion => ⟨60, true, 4⟩
  | .interIslandSameRegion => ⟨30, true, 4⟩

/-- Exactly 90 km gives nothing under either article; 91 km gives both. -/
theorem mobility_90km_cliff :
    settlingDaysMax (.local 90) true = 0 ∧ mobilityCompensation (.local 90) true false = noComp ∧
    settlingDaysMax (.local 91) true = 5 ∧ (mobilityCompensation (.local 91) true false).perDiemDays = 30 := by
  decide

/-- Both articles grant something in exactly the same moves (when art. 64's exclusion does not apply). -/
theorem art41_art64_same_trigger (mv : Move) (r : Bool) :
    (0 < settlingDaysMax mv r) ↔ (0 < (mobilityCompensation mv r false).perDiemDays) := by
  cases r <;> cases mv <;> simp [settlingDaysMax, mobilityCompensation, noComp] <;> split <;> simp

/-! ## Anexo art. 55 — island supplement -/

/-- Source: DL 3/2014 [anexo] art. 55 (vigor 2025-04-01). Supplement rate: 15 % (milli-percent). -/
def fixationRate : Rate := 15000

/-- Source: DL 3/2014 [anexo] art. 55 (vigor 2025-04-01). Supplement for service in a prison in the Azores or Madeira,
whatever the worker's origin or residence: 15 % of base pay, in units of 10⁻⁵ cent (exact, no rounding). -/
def fixationSupplement (prisonInAutonomousRegion : Bool) (basePay : Cents) : Int :=
  if prisonInAutonomousRegion then scaled basePay fixationRate else 0

/-! ## Anexo art. 63 — shifts -/

/-- Source: DL 3/2014 [anexo] art. 63 n.º 1 (vigor 1900-01-01). Shift work: at least two successive daily periods, each
no shorter than the average daily working time (minutes). -/
def isShiftWork (periods : List Nat) (avgDaily : Nat) : Bool :=
  2 ≤ periods.length && periods.all (avgDaily ≤ ·)

/-- Source: DL 3/2014 [anexo] art. 63 n.º 3 (vigor 1900-01-01). Each shift is within the maximum normal working period
(a parameter, minutes). -/
def shiftWithinMax (len maxNormal : Nat) : Bool := len ≤ maxNormal

/-- Longest run of consecutive `true` days. -/
def maxRun : List Bool → Nat → Nat → Nat
  | [], cur, best => max cur best
  | true :: t, cur, best => maxRun t (cur + 1) best
  | false :: t, cur, best => maxRun t 0 (max cur best)

/-- Source: DL 3/2014 [anexo] art. 63 n.º 4 (vigor 1900-01-01). In shifts, no more than six consecutive working days
(the schedule is a list of days, `true` = worked). -/
def consecutiveDaysOk (schedule : List Bool) : Bool := maxRun schedule 0 0 ≤ 6

/-- Overlap in minutes of [s, e) with [a, b). -/
def overlap (s e a b : Nat) : Nat := min e b - max s a

/-- Source: DL 3/2014 [anexo] art. 63 n.º 6 a) (vigor 1900-01-01). Minutes of a shift starting at minute `s` of day one
and lasting `len` minutes that fall in the night period 22h00–07h00. -/
def nightMinutes (s len : Nat) : Nat :=
  let e := s + len
  overlap s e 0 420 + overlap s e 1320 1860 + overlap s e 2760 3300

/-- Source: DL 3/2014 [anexo] art. 63 n.º 5, 6 (vigor 1900-01-01). Right to the shift supplement: on an approved
schedule, and one of the shifts totally or partially (≥ 2 hours) in the night period. -/
def shiftSupplementDue (onApprovedSchedule : Bool) (shifts : List (Nat × Nat)) : Bool :=
  onApprovedSchedule &&
    shifts.any (fun (s, len) => 0 < len && (nightMinutes s len == len || 120 ≤ nightMinutes s len))

/-- 20h00–24h00 has exactly 2 night hours (qualifies); 20h30–23h30 has 1h30 (does not). -/
theorem shift_two_hour_test :
    shiftSupplementDue true [(1200, 240)] = true ∧ shiftSupplementDue true [(1230, 180)] = false := by
  decide

theorem seven_days_too_many : consecutiveDaysOk (List.replicate 7 true) = false ∧
    consecutiveDaysOk [true, true, true, true, true, true, false, true] = true := by decide

/-! ## Anexo II arts. 2 and 9 — training plan, continuous training -/

/-- Source: DL 3/2014 [anexo] art. 2 n.º 1 (vigor 1900-01-01) (Anexo II). Every organic unit sends the training-needs
form by 30 November of each year. -/
def formOnTime (y : Nat) (sent : Date) : Bool := sent.y == y && decide (sent ≤ (⟨y, 11, 30⟩ : Date))

/-- Source: DL 3/2014 [anexo] art. 2 n.º 4 (vigor 1900-01-01) (Anexo II). The annual training plan for year `y + 1` is
approved by 15 December of year `y`, after the opinion of the security service. -/
def pafOnTime (y : Nat) (approved : Date) (securityOpinionGiven : Bool) : Bool :=
  securityOpinionGiven && approved.y == y && decide (approved ≤ (⟨y, 12, 15⟩ : Date))

/-- Source: DL 3/2014 [anexo] art. 2 n.º 6 (vigor 1900-01-01) (Anexo II). On a clash, PAF training prevails over
training promoted by the organic units. -/
def trainingPrevails (isPAF otherIsPAF : Bool) : Bool := isPAF && !otherIsPAF

/-- Source: DL 3/2014 [anexo] art. 9 n.º 2 (vigor 1900-01-01) (Anexo II). Yearly continuous training owed: practical
shooting training, and at least 12 hours in one of the obligatory matters (a predicate parameter). -/
def continuousTrainingMet {M : Type} (isObligatory : M → Bool) (shootingDone : Bool) (hours : List (M × Nat)) : Bool :=
  shootingDone && hours.any (fun (m, h) => isObligatory m && 12 ≤ h)

/-- Twelve hours spread over two matters do not suffice: the 12 hours are in one matter. -/
theorem continuous_training_one_matter :
    continuousTrainingMet (fun (_ : Nat) => true) true [(0, 6), (1, 6)] = false ∧
    continuousTrainingMet (fun (_ : Nat) => true) true [(0, 12)] = true := by decide

end Law.Acts.DL_3_2014.P007
