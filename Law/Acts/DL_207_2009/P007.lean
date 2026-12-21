import Law.Common

/-!
# DL 207/2009 — transitional regime of the polytechnic teaching career (ECPDESP), batch 007

DL 207/2009 amends and republishes the Estatuto da Carreira do Pessoal Docente do Ensino Superior Politécnico.
This batch covers the transitional articles of the decree (Capítulos III–IV).

## Articles formalized (all, [decreto])
5 (transition of career coordenadores / adjuntos: definitive vs provisional appointment, experimental period,
30-day option), 6 (transition of equiparados: fixed term, 6-year renewal window, doctorate / seniority routes,
renewal regime for doctoral candidates, provas públicas after 15 years, 60-minute lesson),
7 (transition of assistentes: fixed term, renewals, exclusive dedication, doctorate / seniority routes),
8 (3-year exceptional access to coordenador competitions, 3-year experimental period),
8-A (renewal regime without doctoral enrolment for > 10 / > 5 years, one extra 2-year renewal, provas),
9-B (continuity of service, deemed enrolment on 15 Nov 2009, equivalent programmes),
10 (first performance evaluation, 6-month deadline for regulations, method by year),
14 (5-year competition plan, 2-year minimum number of career competitions).

## Modelling choices and readings
* Entry into force: art. 18 ("no dia seguinte ao da sua publicação") with publication 2009-08-31 (DR header
  in the DB), so `entryIntoForce = 2009-09-01`. Every "contado a partir da entrada em vigor" period starts there.
* Years / months counted as calendar anniversaries (`addYears`, `addMonths`, no day clamping — immaterial for
  the dates used here). "há mais de N anos" = the N-th anniversary of the start of service is strictly before the
  reference date; "ter completado N anos" = the anniversary is on or before it. "Pelo menos" (art. 8) is ≥.
* "Actuais" (arts. 6–8-A): the reference date at which seniority is measured is an input (`ref`).
* Seniority counts only service in tempo integral / dedicação exclusiva; continuity (art. 9-B a)) is checked
  separately by `continuousChain` and the start of the chain is the input `start`.
* Art. 5 n.º 4 b) (elapsed provisional time counts) is applied also when the docente opts under n.º 6 for the
  Estatuto duration; the text attaches n.º 4 to n.º 3 and does not say otherwise for the option.
* Art. 6 n.º 9 / 8-A n.º 5 "no prazo de um ano a partir da publicação da presente lei": the text in the DB has
  vigor 2010-05-14, the day after the publication of Lei 7/2010 (2010-05-13, DB acts row). We read "presente lei"
  as that Lei and keep the publication date an input (`lawPublication`).
* Art. 6 n.º 10 b) "lição de 60 minutos" read as exactly 60 minutes.
* Art. 6 n.º 7 b) / 7 n.º 8 b): "maioria dos membros em efectividade de funções" = absolute majority of the
  eligible members (2·votes > members); notice "até 90 dias antes do termo" = communication + 90 days ≤ end.
* Art. 8 n.º 1: the 3-year window is counted from entry into force (the text gives no start); input `windowStart`.
* Judgment calls ("fase adiantada", "motivo não imputável", órgão decisions, external validation) are Bool inputs.
* Values from the Estatuto or other acts (provisional-appointment length, Estatuto experimental periods) are inputs.

## Findings
* Arts. 6 n.os 3/4/6 and 7 n.os 6/7: depends on the reading. The thresholds are «há mais de 10 anos»
  and «ainda não tenham completado 10 anos de serviço docente nesse regime».
  - The ten years are complete on the 10th anniversary, and «mais de» asks for one day more: a
    doctor whose anniversary is the reference date meets neither, and stays on the fixed-term
    contract of n.º 1 / n.º 2, while one day less or one day more gives an indefinite contract
    (`art6_ten_year_gap`, `art6_not_monotone`, `art7_ten_year_gap`). If the service is counted in
    completed years, the gap is the whole 11th year (`art6Years_gap_iff`).
  - The ten years end only «às 24 horas» of the anniversary (Código Civil art. 279 c)): on that day
    they are not yet complete, n.º 6 (art. 7 n.º 7) applies, and from the next day the service is
    «há mais de 10 anos». No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 5 n.º 4 c) sends adjuntos at the end of the experimental period to "n.º 1 do artigo 10.º-A" of the
  Estatuto, which (as read from the DB annex) is the tenure rule for coordenadores and has no rule about the end of
  an experimental period; n.º 6 of the same article correctly refers to art. 10.º-B n.º 1 for adjuntos. The
  adjunto is in any case under the Estatuto, so 10.º-B governs; slip noted only.
* Art. 6 n.º 11 says "nos termos do artigo anterior" for the provas of n.º 9–10 (means "número"); art. 8-A n.º 5
  refers to "n.os 8 a 10 do artigo 6.º" for the provas, which are in n.os 9 to 11. With "devidas adaptações", no
  rule is changed.
* Art. 8-A n.º 4 (> 5 years, n.os 1 and 2 apply) subsumes n.º 1 (> 10 years): `art8A_n1_subsumed`.
* Art. 6 n.º 7: initial 2-year renewal + two mandatory 2-year renewals = 6 years, the length of the transitional
  period of n.º 2 (`renewals_fill_transition`); art. 8-A n.º 2 adds at most 2 more (`art8A_max_years`).
* Art. 8-A n.º 5 names "assistentes, professores-adjuntos e professores-coordenadores" (not equiparados); encoded
  as written.

## Left out
Art. 5 n.º 1 retained protection regimes and n.º 5 (Lei 12-A/2008 arts. 88–89), art. 7 n.º 3 c)–d) and n.º 5 b)
(content of the old Estatuto), art. 10 n.º 3 (content of Lei 12-A/2008 art. 113), art. 14 n.º 2 and n.º 4
(consideration duties of institutions and of A3ES).
-/

namespace Law.Acts.DL_207_2009.P007

open Law

/-! ## Dates -/

def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Publication of DL 207/2009 (DR n.º 168/2009, Série I, 2009-08-31), as given in the DB header. -/
def publication : Date := ⟨2009, 8, 31⟩

/-- Source: DL 207/2009 [decreto] art. 18 (vigor 1900-01-01). Entry into force on the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

theorem entryIntoForce_eq : entryIntoForce = ⟨2009, 9, 1⟩ := by decide +kernel

/-- "há mais de `n` anos": the `n`-th anniversary of `start` is strictly before `ref`. -/
def moreThanYears (start ref : Date) (n : Nat) : Bool := decide (addYears start n < ref)

/-- "ter completado `n` anos": the `n`-th anniversary of `start` is on or before `ref`. -/
def completedYears (start ref : Date) (n : Nat) : Bool := decide (addYears start n ≤ ref)

/-- "pelo menos `n` anos" (art. 8). -/
def atLeastYears (start ref : Date) (n : Nat) : Bool := completedYears start ref n

/-! ## Categories and outcomes -/

inductive Category
  | coordenador
  | adjunto
  | assistente
  deriving DecidableEq, Repr

/-- The contract a docente transits to. Experimental periods in years. -/
inductive Outcome
  | fixedTerm
  | indefinite (c : Category)
  | indefiniteTenure (c : Category)
  | indefiniteExperimental (c : Category) (years : Nat)
  deriving DecidableEq, Repr

def Outcome.isIndefinite : Outcome → Bool
  | .fixedTerm => false
  | _ => true

/-! ## Art. 5 — career coordenadores and adjuntos -/

inductive Appointment
  | definitive
  | provisional
  deriving DecidableEq, Repr

/-- Result of the art. 5 transition. `experimentalRemaining` in months (none = no experimental period). -/
structure Art5Result where
  indefinite : Bool
  keepsDefinitiveAppointmentRegimes : Bool
  tenure : Bool
  experimentalRemaining : Option Nat
  deriving DecidableEq, Repr

/-- Source: DL 207/2009 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Deadline for the n.º 6 option: 30 days after entry into force. -/
def art5OptionDeadline : Date := entryIntoForce.addDays 30

theorem art5OptionDeadline_eq : art5OptionDeadline = ⟨2009, 10, 1⟩ := by decide +kernel

/-- Source: DL 207/2009 [decreto] art. 5 n.º 6 (vigor 1900-01-01). The option counts only if communicated to the órgão máximo by the n.º 7 deadline. -/
def art5OptionValid (opted : Bool) (communicated : Date) : Bool :=
  opted && decide (communicated ≤ art5OptionDeadline)

/-- Source: DL 207/2009 [decreto] art. 5 n.º 1-4 (vigor 1900-01-01). Transition of career professors:
definitive appointment → indefinite contract keeping the nomeação definitiva regimes, tenure for coordenadores
(n.º 2); provisional → indefinite in experimental period lasting the provisional period (n.º 4 a), elapsed time
counted (n.º 4 b), or the Estatuto duration if validly opted for (n.º 6). -/
def art5Transition (c : Category) (a : Appointment)
    (provisionalMonths elapsedMonths estatutoMonths : Nat) (opted : Bool) (communicated : Date) : Art5Result :=
  match a with
  | .definitive =>
    { indefinite := true, keepsDefinitiveAppointmentRegimes := true,
      tenure := c == .coordenador, experimentalRemaining := none }
  | .provisional =>
    let dur := if art5OptionValid opted communicated then estatutoMonths else provisionalMonths
    { indefinite := true, keepsDefinitiveAppointmentRegimes := false,
      tenure := false, experimentalRemaining := some (dur - elapsedMonths) }

/-- Every art. 5 transition yields an indefinite contract; tenure only for definitive coordenadores. -/
theorem art5_always_indefinite (c a p e s o d) : (art5Transition c a p e s o d).indefinite = true := by
  cases a <;> rfl

theorem art5_tenure_iff (c a p e s o d) :
    (art5Transition c a p e s o d).tenure = true ↔ c = .coordenador ∧ a = .definitive := by
  cases a <;> cases c <;> simp [art5Transition]

/-! ## Art. 9-B — continuity and enrolment -/

/-- Source: DL 207/2009 [decreto] art. 9-B a) (vigor 2010-05-14). Two consecutive contracts are continuous if the interruption does not exceed three months (change of institution irrelevant). -/
def continuousGap (prevEnd nextStart : Date) : Bool := decide (nextStart ≤ addMonths prevEnd 3)

/-- Source: DL 207/2009 [decreto] art. 9-B a) (vigor 2010-05-14). A chain of contracts (start, end), in order, counts as continuous service. -/
def continuousChain : List (Date × Date) → Bool
  | [] => true
  | [_] => true
  | a :: b :: rest => continuousGap a.2 b.1 && continuousChain (b :: rest)

/-- Reference date for doctoral enrolment (arts. 6 n.º 7, 7 n.º 8, 8-A n.º 1, 9-B b)). -/
def enrolmentDate : Date := ⟨2009, 11, 15⟩

/-- Source: DL 207/2009 [decreto] art. 9-B b) (vigor 2010-05-14). Deemed enrolled on 15 Nov 2009: actually enrolled by then, or candidature approved by then (inclusive) with enrolment later for a reason not imputable to the docente. -/
def deemedEnrolled (enrolled approved : Option Date) (lateNotImputable : Bool) : Bool :=
  (match enrolled with | some d => decide (d ≤ enrolmentDate) | none => false) ||
  (match approved with | some d => decide (d ≤ enrolmentDate) && lateNotImputable | none => false)

/-- Source: DL 207/2009 [decreto] art. 9-B c) (vigor 2010-05-14). Programmes equivalent to an externally validated doctoral programme: pre-DL 74/2006 doctorates, or cycles with validation pending. -/
def validatedProgramme (externallyValidated preDL74_2006 validationPending : Bool) : Bool :=
  externallyValidated || preDL74_2006 || validationPending

theorem deemedEnrolled_inclusive :
    deemedEnrolled none (some ⟨2009, 11, 15⟩) true = true ∧
    deemedEnrolled none (some ⟨2009, 11, 16⟩) true = false := by decide +kernel

/-! ## Art. 6 — equiparados -/

/-- Source: DL 207/2009 [decreto] art. 6 n.º 1, 3-6 (vigor 2010-05-14). Transition of equiparados (`c` = the
category they are equiparados to). Doctors in tempo integral / dedicação exclusiva: coordenador > 10 years →
indefinite with tenure (n.º 3); adjunto > 10 years → indefinite (n.º 4); assistente > 3 years → adjunto with
5-year experimental period (n.º 5); coordenador / adjunto not yet 10 years → same category with 5-year
experimental period (n.º 6). Otherwise fixed-term contract (n.º 1). -/
def art6Transition (c : Category) (doctor fullTime : Bool) (start ref : Date) : Outcome :=
  if doctor && fullTime then
    match c with
    | .coordenador =>
      if moreThanYears start ref 10 then .indefiniteTenure .coordenador
      else if !completedYears start ref 10 then .indefiniteExperimental .coordenador 5
      else .fixedTerm
    | .adjunto =>
      if moreThanYears start ref 10 then .indefinite .adjunto
      else if !completedYears start ref 10 then .indefiniteExperimental .adjunto 5
      else .fixedTerm
    | .assistente =>
      if moreThanYears start ref 3 then .indefiniteExperimental .adjunto 5 else .fixedTerm
  else .fixedTerm

theorem lt_irrefl_date (d : Date) : ¬ (d < d) := Nat.lt_irrefl d.key
theorem le_refl_date (d : Date) : d ≤ d := Nat.le_refl d.key

/-- Finding that depends on the reading: if the ten years are complete on the anniversary itself, a
doctor equiparado a coordenador / adjunto whose 10th anniversary is the reference date is under
neither n.º 3/4 nor n.º 6 and stays on the fixed-term contract. If they end only at the end of that
day, n.º 6 applies and there is no defect. -/
theorem art6_ten_year_gap (s : Date) (c : Category) (hc : c ≠ .assistente) :
    art6Transition c true true s (addYears s 10) = .fixedTerm := by
  have h1 : moreThanYears s (addYears s 10) 10 = false := by
    simp [moreThanYears, lt_irrefl_date]
  have h2 : completedYears s (addYears s 10) 10 = true := by
    simp [completedYears, le_refl_date]
  cases c <;> simp [art6Transition, h1, h2] at *

/-- Under the same reading, the art. 6 outcome is not monotone in seniority (concrete witness, start
1999-09-01). -/
theorem art6_not_monotone :
    (art6Transition .adjunto true true ⟨1999, 9, 1⟩ ⟨2009, 8, 31⟩).isIndefinite = true ∧
    (art6Transition .adjunto true true ⟨1999, 9, 1⟩ ⟨2009, 9, 1⟩).isIndefinite = false ∧
    (art6Transition .adjunto true true ⟨1999, 9, 1⟩ ⟨2009, 9, 2⟩).isIndefinite = true := by decide +kernel

/-- Whole-years reading of art. 6 (seniority `n` = completed years of full-time service). -/
def art6TransitionYears (c : Category) (doctor fullTime : Bool) (n : Nat) : Outcome :=
  if doctor && fullTime then
    match c with
    | .coordenador =>
      if n > 10 then .indefiniteTenure .coordenador
      else if n < 10 then .indefiniteExperimental .coordenador 5 else .fixedTerm
    | .adjunto =>
      if n > 10 then .indefinite .adjunto
      else if n < 10 then .indefiniteExperimental .adjunto 5 else .fixedTerm
    | .assistente => if n > 3 then .indefiniteExperimental .adjunto 5 else .fixedTerm
  else .fixedTerm

/-- Under the whole-years reading the gap is exactly the 11th year (n = 10 completed years). -/
theorem art6Years_gap_iff (n : Nat) :
    art6TransitionYears .adjunto true true n = .fixedTerm ↔ n = 10 := by
  unfold art6TransitionYears
  by_cases h1 : n > 10
  · simp [h1]; omega
  · by_cases h2 : n < 10
    · simp [h1, h2]; omega
    · simp [h1, h2]; omega

/-- Source: DL 207/2009 [decreto] art. 6 n.º 2 (vigor 2010-05-14). End of the six-year transitional period for renewals under the old Estatuto (also art. 7 n.º 4). -/
def transitionEnd : Date := addYears entryIntoForce 6

/-- Source: DL 207/2009 [decreto] art. 6 n.º 2 (vigor 2010-05-14). An n.º 1 contract may still be renewed under the old Estatuto if the renewal takes place before the end of the transitional period. -/
def art6RenewalAllowed (renewalDate : Date) : Bool := decide (renewalDate < transitionEnd)

theorem transitionEnd_eq : transitionEnd = ⟨2015, 9, 1⟩ := by decide +kernel

/-- Source: DL 207/2009 [decreto] art. 6 n.º 7 (vigor 2010-05-14). Eligibility for the doctoral-candidate
renewal regime: n.º 1 docente, deemed enrolled on 15 Nov 2009 in a validated programme (art. 9-B b)-c)), with
more than five continuous years of full-time service (art. 9-B a)). Same conditions in art. 7 n.º 8. -/
def candidateRenewalEligible (enrolled validated continuous : Bool) (start ref : Date) : Bool :=
  enrolled && validated && continuous && moreThanYears start ref 5

/-- Source: DL 207/2009 [decreto] art. 6 n.º 7 b) (vigor 2010-05-14). A cessation decision is valid if the
órgão máximo decides on a reasoned proposal approved by an absolute majority of the eligible members (higher or
equal category, not in experimental period), communicated at least 90 days before the end of the contract. -/
def cessationValid (organDecides : Bool) (votesFor eligibleMembers : Nat) (communicated contractEnd : Date) : Bool :=
  organDecides && decide (2 * votesFor > eligibleMembers) && decide (communicated.addDays 90 ≤ contractEnd)

/-- Source: DL 207/2009 [decreto] art. 6 n.º 7 (vigor 2010-05-14). Renewal number `k` (0 = initial):
the initial renewal (a)) always, for 2 years; the next two (b)) are mandatory, for 2 years each, unless a valid
cessation. Returns the renewal length in years (0 = no renewal under n.º 7). Same scheme in art. 7 n.º 8. -/
def candidateRenewalYears (k : Nat) (cessation : Bool) : Nat :=
  if k = 0 then 2 else if k ≤ 2 then (if cessation then 0 else 2) else 0

/-- Maximum years obtainable by successive n.º 7 renewals. -/
def maxCandidateRenewalYears : Nat :=
  candidateRenewalYears 0 false + candidateRenewalYears 1 false + candidateRenewalYears 2 false

/-- The renewal scheme of n.º 7 exactly fills the six-year transitional period of n.º 2. -/
theorem renewals_fill_transition :
    maxCandidateRenewalYears = 6 ∧ addYears entryIntoForce maxCandidateRenewalYears = transitionEnd := by
  decide +kernel

theorem candidateRenewal_bounded (k : Nat) (c : Bool) : candidateRenewalYears k c ≤ 2 := by
  unfold candidateRenewalYears; split <;> (try split) <;> (try split) <;> omega

theorem cessation_requires_absolute_majority (o v m c e) :
    cessationValid o v m c e = true → 2 * v > m := by
  simp [cessationValid]; intro _ h _; exact h

/-- Source: DL 207/2009 [decreto] art. 6 n.º 8 (vigor 2010-05-14). After obtaining the doctorate within the
n.º 7 contracts: indefinite with 5-year experimental period as coordenador (for equiparados a coordenador) or
adjunto (otherwise). Also art. 7 n.º 9 (assistentes → adjunto) and art. 8-A n.º 3. -/
def postDoctorateTransition (c : Category) (doctorateWithinContracts : Bool) : Outcome :=
  if doctorateWithinContracts then
    match c with
    | .coordenador => .indefiniteExperimental .coordenador 5
    | _ => .indefiniteExperimental .adjunto 5
  else .fixedTerm

/-- Source: DL 207/2009 [decreto] art. 6 n.º 9 (vigor 2010-05-14). Right to request provas públicas: more than
15 years of full-time service, request within one year of the publication of "a presente lei". -/
def provasRequestAdmissible (fullTime : Bool) (start ref lawPublication request : Date) : Bool :=
  fullTime && moreThanYears start ref 15 && decide (request ≤ addYears lawPublication 1)

/-- Source: DL 207/2009 [decreto] art. 6 n.º 10 (vigor 2010-05-14). The provas consist of the discussion of the
CV and a 60-minute lesson on a theme of the candidate's choice within the area(s) taught. -/
def provasWellFormed (cvDiscussed : Bool) (lessonMinutes : Nat) (themeInArea : Bool) : Bool :=
  cvDiscussed && lessonMinutes == 60 && themeInArea

/-- Source: DL 207/2009 [decreto] art. 6 n.º 9 (vigor 2010-05-14). On approval in admissible provas: indefinite contract in the same category; otherwise unchanged (fixed term). -/
def provasOutcome (c : Category) (admissible wellFormed approved : Bool) : Outcome :=
  if admissible && wellFormed && approved then .indefinite c else .fixedTerm

/-! ## Art. 7 — assistentes -/

/-- Source: DL 207/2009 [decreto] art. 7 n.º 2, 6, 7 (vigor 2010-05-14). Assistentes with a contract in force:
doctor, full-time > 10 years → indefinite as adjunto (n.º 6); > 3 years and not yet 10 → adjunto with 5-year
experimental period (n.º 7); otherwise fixed-term contract (n.º 2). -/
def art7Transition (doctor fullTime : Bool) (start ref : Date) : Outcome :=
  if doctor && fullTime then
    if moreThanYears start ref 10 then .indefinite .adjunto
    else if moreThanYears start ref 3 && !completedYears start ref 10 then .indefiniteExperimental .adjunto 5
    else .fixedTerm
  else .fixedTerm

/-- Source: DL 207/2009 [decreto] art. 7 n.º 3 a)-b) (vigor 2010-05-14). The new fixed-term contract keeps the duration of the previous CAP, with elapsed time counted: remaining months. -/
def art7RemainingMonths (capMonths elapsedMonths : Nat) : Nat := capMonths - elapsedMonths

/-- Source: DL 207/2009 [decreto] art. 7 n.º 4 (vigor 2010-05-14). Renewal under the old Estatuto allowed until the end of the six-year transitional period. -/
def art7RenewalAllowed (renewalDate : Date) : Bool := decide (renewalDate < transitionEnd)

/-- Source: DL 207/2009 [decreto] art. 7 n.º 5 a) (vigor 2010-05-14). Right to exclusive dedication until the end of the contract, if the other legal requirements are met. -/
def art7ExclusiveDedication (otherRequirements : Bool) (today contractEnd : Date) : Bool :=
  otherRequirements && decide (today ≤ contractEnd)

/-- Source: DL 207/2009 [decreto] art. 7 n.º 1 (vigor 2010-05-14). The assistente category survives while it has holders who transited into it. -/
def assistenteCategorySubsists (holders : Nat) : Bool := holders > 0

/-- The same finding, which depends on the same reading, in art. 7 n.os 6-7. -/
theorem art7_ten_year_gap (s : Date) : art7Transition true true s (addYears s 10) = .fixedTerm := by
  have h1 : moreThanYears s (addYears s 10) 10 = false := by
    simp [moreThanYears, lt_irrefl_date]
  have h2 : completedYears s (addYears s 10) 10 = true := by
    simp [completedYears, le_refl_date]
  simp [art7Transition, h1, h2]

/-- Doctor assistentes with at most 3 years stay on fixed term (n.º 7 has a lower bound, art. 6 n.º 6 does not). -/
theorem art7_three_year_floor :
    art7Transition true true ⟨2006, 9, 1⟩ ⟨2009, 9, 1⟩ = .fixedTerm ∧
    art6Transition .adjunto true true ⟨2006, 9, 1⟩ ⟨2009, 9, 1⟩ = .indefiniteExperimental .adjunto 5 := by
  decide +kernel

/-! ## Art. 8 — exceptional access to coordenador competitions -/

inductive Art8Applicant
  | equiparadoCoordenador
  | careerAdjunto
  deriving DecidableEq, Repr

/-- Source: DL 207/2009 [decreto] art. 8 n.º 1 b)-c) (vigor 2010-05-14). During the 3-year window, an equiparado
a coordenador (5 continuous years as equiparado adjunto / coordenador, full-time) or a career adjunto (5
continuous years in the category), holding a doctorate, may apply notwithstanding Estatuto art. 19. -/
def art8Eligible (who : Art8Applicant) (doctor continuous fullTime : Bool)
    (windowStart serviceStart competitionOpening : Date) : Bool :=
  doctor && continuous && decide (competitionOpening < addYears windowStart 3) &&
  atLeastYears serviceStart competitionOpening 5 &&
  (match who with | .equiparadoCoordenador => fullTime | .careerAdjunto => true)

/-- Source: DL 207/2009 [decreto] art. 8 n.º 2 (vigor 2010-05-14). Coordenadores recruited under n.º 1: indefinite contract with a 3-year experimental period. -/
def art8Contract : Outcome := .indefiniteExperimental .coordenador 3

/-- With `windowStart = entryIntoForce`, the last admissible competition opening is 2012-08-31. -/
theorem art8_window_edge :
    art8Eligible .careerAdjunto true true true entryIntoForce ⟨2007, 1, 1⟩ ⟨2012, 8, 31⟩ = true ∧
    art8Eligible .careerAdjunto true true true entryIntoForce ⟨2007, 1, 1⟩ ⟨2012, 9, 1⟩ = false := by
  decide +kernel

/-! ## Art. 8-A — exceptional regime without doctoral enrolment -/

/-- Source: DL 207/2009 [decreto] art. 8-A n.º 1, 4 (vigor 2010-05-14). Assistentes, equiparados a assistente,
adjunto or coordenador with more than 10 (n.º 1) or more than 5 (n.º 4) years of full-time service get the art. 6
n.º 7 renewal regime even if not enrolled on 15 Nov 2009. -/
def art8AEligibleN1 (fullTime : Bool) (start ref : Date) : Bool := fullTime && moreThanYears start ref 10

/-- Source: DL 207/2009 [decreto] art. 8-A n.º 4 (vigor 2010-05-14). The > 5 years extension of n.os 1 and 2. -/
def art8AEligibleN4 (fullTime : Bool) (start ref : Date) : Bool := fullTime && moreThanYears start ref 5

theorem art8A_n1_subsumed (f : Bool) (s r : Date) :
    art8AEligibleN1 f s r = true → art8AEligibleN4 f s r = true := by
  simp only [art8AEligibleN1, art8AEligibleN4, moreThanYears, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨hf, h⟩
  refine ⟨hf, ?_⟩
  show (addYears s 5).key < r.key
  have : (addYears s 10).key < r.key := h
  simp only [addYears, Date.key] at *
  omega

/-- Source: DL 207/2009 [decreto] art. 8-A n.º 2 (vigor 2010-05-14). After the maximum six-year period, one
extra 2-year renewal if, at that date, the docente is at an advanced stage of a validated doctorate. -/
def art8AExtraRenewalYears (eligible advancedStage validated : Bool) : Nat :=
  if eligible && advancedStage && validated then 2 else 0

theorem art8A_max_years (e a v : Bool) :
    maxCandidateRenewalYears + art8AExtraRenewalYears e a v ≤ 8 := by
  cases e <;> cases a <;> cases v <;> decide

/-- Source: DL 207/2009 [decreto] art. 8-A n.º 5 (vigor 2010-05-14). Provas públicas for assistentes,
professores-adjuntos and professores-coordenadores with more than 15 years full-time, within one year. -/
def art8AProvasAdmissible (fullTime : Bool) (start ref lawPublication request : Date) : Bool :=
  provasRequestAdmissible fullTime start ref lawPublication request

/-! ## Art. 10 — performance evaluation -/

/-- Source: DL 207/2009 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Institutional evaluation regulations must be approved within six months of entry into force. -/
def art10RegulationDeadline : Date := addMonths entryIntoForce 6

theorem art10RegulationDeadline_eq : art10RegulationDeadline = ⟨2010, 3, 1⟩ := by decide +kernel

inductive EvalMethod
  | lei12A2008Art113
  | curricularWeighting
  | institutionalRegulation
  deriving DecidableEq, Repr

/-- Source: DL 207/2009 [decreto] art. 10 n.º 1, 3, 4 (vigor 1900-01-01). Method for the performance of year
`y`: 2004–2007 under Lei 12-A/2008 art. 113 (n.º 3), 2008–2009 by curricular weighting (n.º 4), later years under
the institutional regulations (n.º 1). -/
def evalMethod (y : Nat) : EvalMethod :=
  if 2004 ≤ y ∧ y ≤ 2007 then .lei12A2008Art113
  else if y = 2008 ∨ y = 2009 then .curricularWeighting
  else .institutionalRegulation

/-- Source: DL 207/2009 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The first evaluation process starts as soon as the regulations enter into force. -/
def firstEvaluationMayStart (regulationsInForce : Option Date) (today : Date) : Bool :=
  match regulationsInForce with
  | some d => decide (d ≤ today)
  | none => false

/-! ## Art. 14 — competitions -/

/-- Source: DL 207/2009 [decreto] art. 14 n.º 1 (vigor 2010-05-14). Deadline (≤ 5 years) to reach the art. 30 Estatuto target through competitions. -/
def art14TargetDeadline : Date := addYears entryIntoForce 5

/-- Source: DL 207/2009 [decreto] art. 14 n.º 3 (vigor 2010-05-14). Within two years of entry into force, each
institution must open career competitions in number not lower than its assistentes and full-time equiparados
holding a doctorate at that date. -/
def art14MinimumMet (competitionsOpenedByDeadline doctorAssistentes doctorEquiparadosFullTime : Nat) : Bool :=
  competitionsOpenedByDeadline ≥ doctorAssistentes + doctorEquiparadosFullTime

/-- Source: DL 207/2009 [decreto] art. 14 n.º 3 (vigor 2010-05-14). End of the two-year window. -/
def art14MinimumDeadline : Date := addYears entryIntoForce 2

theorem art14_deadlines :
    art14MinimumDeadline = ⟨2011, 9, 1⟩ ∧ art14TargetDeadline = ⟨2014, 9, 1⟩ := by decide +kernel

end Law.Acts.DL_207_2009.P007
