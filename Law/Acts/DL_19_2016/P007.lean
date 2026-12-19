import Law.Common

/-!
# DL 19/2016 (carreira especial de técnico de emergência pré-hospitalar, TEPH) — recruitment, pay, probation,
# certification, coordinators, transition, impediments, overtime

## Articles formalized (`DL 19/2016 [decreto]`)
5, 6, 12, 14, 15, 16, 16-B, 16-C, 16-D, 18, 19, 19-A.

## Triage
None.

## Modelling choices and readings
* Years of experience are whole years (`Nat`); "avaliação que consubstancie desempenho positivo" and
  "competência técnica e aptidão" are supplied `Bool` inputs.
* Day periods are on day numbers (`Nat`, e.g. `Date.toDays`), counting from the day after the event. Art. 16-B n.º 3
  counts "dias úteis": the input is the number of working days the procedure was published (no calendar is modelled).
* Art. 16 (portaria within 120 days of entry into force) and art. 18 n.º 4 (training within 18 months): the start date
  is a parameter. Art. 18 n.º 4 says "no prazo máximo de 18 meses" without saying from when; the start is an input.
* Art. 15 n.º 3 applies art. 19 "com as necessárias adaptações" to a non-revalidation imputable to the worker; we read it
  as triggering the reassignment of other compatible functions of art. 19 n.º 2 (the medical-board condition of
  n.º 3 does not fit and is not applied).
* Art. 19 n.º 1: eligible when the declaration is made on or after the 55th birthday (`⟨y+55, m, d⟩`; a 29 February
  birthday falls between 28 February and 1 March by `Date.key`, i.e. it is reached on 1 March in a non-leap year).
* Art. 19-A: the legal overtime ceiling (outside this act) is a parameter. N.º 2 only says that authorisation of the
  finance and public-administration members "deve ser solicitada" above 250 h; we read it as a further required
  authorisation. Remuneration is due for all overtime actually worked, authorised or not (n.º 1 last clause).
* Art. 12 n.º 3–4: whether supplements cumulate (e.g. a coordinator who is also responsável de turno) is not stated;
  the model gives the supplement of each function separately.

## Theorems (observations, no findings)
* `principal_needs_16_years`, `coordGeral_needs_24_years`, `coordOperacional_needs_16_years`: minimum in-category
  experience chains of arts. 5 and 16-B.
* `commission_max_ten_years`: art. 16-B n.º 5, five years renewable once.
* `renewal_window_at_least_30`: art. 16-C, the head of service always has at least 30 days between the latest notice
  and the latest decision.
* `tacit_deferral_before_effect`: art. 16-D n.º 1 d), a request filed 60 days ahead is tacitly granted (30 days) before
  the requested date.
* `exemption_not_before_55`: art. 19 n.º 1.

## Notes
* Art. 16-B n.º 6 speaks of the "coordenador regional", while n.º 1, 2 and 5 and arts. 12, 16-C, 16-D speak of the
  "coordenador operacional"; read as a drafting slip for "coordenador operacional" (no rule changes).
* Art. 16-B n.º 1 and 2 say "das categorias de TEPH principal/avançado" (plural for a single category): drafting only.

## Left out
* Art. 5 n.º 1 and art. 12 n.º 1–2 (references to the LTFP and to annex II, not in this batch), art. 16-B n.º 3 content
  of the notice and n.º 4 (curricular evaluation, judgment), art. 18 n.º 2 remuneration repositioning (by reference
  to Lei 12-A/2008 and the LTFP) and n.º 6 (content of the list), art. 18 n.º 1 requirements of art. 17 (input).
-/

namespace Law.Acts.DL_19_2016.P007

open Law

/-! ## Art. 5 — recruitment to TEPH avançado and TEPH principal -/

/-- Categories of the TEPH career. -/
inductive Category
  | teph
  | avancado
  | principal
  deriving DecidableEq, Repr

/-- A candidate in a concurso: current category, years of effective service in it, positive evaluation. -/
structure Candidate where
  category : Category
  yearsInCategory : Nat
  positiveEvaluation : Bool

/-- Source: DL 19/2016 [decreto] art. 5 n.º 2 (vigor 2025-04-03). Eligible for avançado: a TEPH with at least eight years
of effective service in the category and a positive evaluation (by procedimento concursal). -/
def eligibleAvancado (c : Candidate) : Bool :=
  c.category == .teph && 8 ≤ c.yearsInCategory && c.positiveEvaluation

/-- Source: DL 19/2016 [decreto] art. 5 n.º 3 (vigor 2025-04-03). Eligible for principal: a TEPH avançado with at least
eight years of effective service in the category and a positive evaluation (by procedimento concursal). -/
def eligiblePrincipal (c : Candidate) : Bool :=
  c.category == .avancado && 8 ≤ c.yearsInCategory && c.positiveEvaluation

/-- A career path: years spent as TEPH, then as avançado, then as principal. -/
structure Path where
  yearsTeph : Nat
  yearsAvancado : Nat
  yearsPrincipal : Nat

/-- Reaching principal requires both promotions to have been eligible (arts. 5 n.º 2 and 3). -/
def reachedPrincipal (p : Path) (eval1 eval2 : Bool) : Bool :=
  eligibleAvancado ⟨.teph, p.yearsTeph, eval1⟩ && eligiblePrincipal ⟨.avancado, p.yearsAvancado, eval2⟩

theorem principal_needs_16_years (p : Path) (e1 e2 : Bool) (h : reachedPrincipal p e1 e2 = true) :
    16 ≤ p.yearsTeph + p.yearsAvancado := by
  simp [reachedPrincipal, eligibleAvancado, eligiblePrincipal] at h
  omega

/-! ## Art. 6 — specific training -/

/-- A training course offered as the training of art. 4 n.º 2 d). -/
structure Training where
  fullTimeMonths : Nat
  modular : Bool
  homologatedByHealthMinister : Bool
  proposedByINEM : Bool
  priorOpinionOrdemMedicos : Bool

/-- Source: DL 19/2016 [decreto] art. 6 (vigor 1900-01-01). The training meets the requirements: at least six months full
time, modular, defined and homologated by the health minister on INEM proposal after the Ordem dos Médicos' opinion. -/
def trainingValid (t : Training) : Bool :=
  6 ≤ t.fullTimeMonths && t.modular && t.homologatedByHealthMinister && t.proposedByINEM && t.priorOpinionOrdemMedicos

/-! ## Art. 12 — supplements -/

/-- Functions carrying a monthly supplement. -/
inductive Function
  | coordenadorGeral
  | coordenadorOperacional
  | responsavelTurno
  deriving DecidableEq, Repr

/-- Source: DL 19/2016 [decreto] art. 12 n.º 3 e 4 (vigor 2025-04-03). Monthly supplement in cents: € 250 coordenador
geral, € 200 coordenador operacional, € 100 responsável de turno. -/
def monthlySupplement : Function → Cents
  | .coordenadorGeral => 25000
  | .coordenadorOperacional => 20000
  | .responsavelTurno => 10000

theorem supplement_order :
    monthlySupplement .responsavelTurno < monthlySupplement .coordenadorOperacional ∧
    monthlySupplement .coordenadorOperacional < monthlySupplement .coordenadorGeral := by decide

/-! ## Art. 14 — probation -/

/-- Source: DL 19/2016 [decreto] art. 14 n.º 1 (vigor 2025-04-03). Probation for entry into the TEPH career: 12 months. -/
def probationMonths : Nat := 12

/-- Source: DL 19/2016 [decreto] art. 14 n.º 2 (vigor 2025-04-03). Pay position after probation: the second position of
the career table if probation ended successfully (`none` while in probation or if it failed: position unchanged). -/
def positionAfterProbation (monthsServed : Nat) (successful : Bool) : Option Nat :=
  if probationMonths ≤ monthsServed && successful then some 2 else none

/-! ## Art. 15 — training certification -/

/-- Source: DL 19/2016 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The INEM certification is valid five years from issue. -/
def certificationExpiry (issued : Date) : Date := ⟨issued.y + 5, issued.m, issued.d⟩

/-- Source: DL 19/2016 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Certification in force on day `t`. -/
def certificationValid (issued t : Date) : Bool := decide (issued ≤ t) && decide (t < certificationExpiry issued)

/-- Source: DL 19/2016 [decreto] art. 15 n.º 1 e 2 (vigor 1900-01-01). Revalidation: at least 125 hours of in-service
training given or homologated by INEM during the five years, plus any training INEM considers necessary. -/
def revalidates (hoursInServiceTraining : Nat) (inemRequiredTrainingDone : Bool) : Bool :=
  125 ≤ hoursInServiceTraining && inemRequiredTrainingDone

/-- Source: DL 19/2016 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Non-revalidation imputable to the worker triggers,
with adaptations, art. 19 (assignment of other compatible functions). -/
def art19AppliesOnNonRevalidation (hours : Nat) (inemDone imputableToWorker : Bool) : Bool :=
  !revalidates hours inemDone && imputableToWorker

/-! ## Art. 16 — performance evaluation -/

/-- Source: DL 19/2016 [decreto] art. 16 (vigor 2025-04-03). The SIADAP-adapted evaluation portaria is due within 120 days
of the decree's entry into force (day numbers). -/
def portariaOnTime (entryIntoForce published : Nat) : Bool := published ≤ entryIntoForce + 120

/-! ## Art. 16-B — coordinators -/

/-- Source: DL 19/2016 [decreto] art. 16-B n.º 1 (vigor 2025-04-03). Eligible for coordenador geral: TEPH principal, with
technical competence and aptitude for coordination, and at least eight years of experience as TEPH principal. -/
def eligibleCoordGeral (c : Candidate) (competentAndApt : Bool) : Bool :=
  c.category == .principal && competentAndApt && 8 ≤ c.yearsInCategory

/-- Source: DL 19/2016 [decreto] art. 16-B n.º 2 (vigor 2025-04-03). Eligible for coordenador operacional: TEPH avançado,
with technical competence and aptitude for coordination, and at least eight years of experience as TEPH avançado. -/
def eligibleCoordOperacional (c : Candidate) (competentAndApt : Bool) : Bool :=
  c.category == .avancado && competentAndApt && 8 ≤ c.yearsInCategory

theorem coordGeral_needs_24_years (p : Path) (e1 e2 apt : Bool) (h1 : reachedPrincipal p e1 e2 = true)
    (h2 : eligibleCoordGeral ⟨.principal, p.yearsPrincipal, true⟩ apt = true) :
    24 ≤ p.yearsTeph + p.yearsAvancado + p.yearsPrincipal := by
  have := principal_needs_16_years p e1 e2 h1
  simp [eligibleCoordGeral] at h2
  omega

theorem coordOperacional_needs_16_years (p : Path) (e1 apt : Bool)
    (h1 : eligibleAvancado ⟨.teph, p.yearsTeph, e1⟩ = true)
    (h2 : eligibleCoordOperacional ⟨.avancado, p.yearsAvancado, true⟩ apt = true) :
    16 ≤ p.yearsTeph + p.yearsAvancado := by
  simp [eligibleAvancado, eligibleCoordOperacional] at h1 h2
  omega

/-- Source: DL 19/2016 [decreto] art. 16-B n.º 3 (vigor 2025-04-03). The concurso is published by e-mail and on the INEM
sharepoint for 10 working days. -/
def publicationOk (byEmail onSharepoint : Bool) (workingDays : Nat) : Bool :=
  byEmail && onSharepoint && 10 ≤ workingDays

/-- Source: DL 19/2016 [decreto] art. 16-B n.º 5 (vigor 2025-04-03). Commission of service of five years, renewable for an
equal period at most once: total years for a number of renewals, `none` if more than one renewal. -/
def commissionYears (renewals : Nat) : Option Nat :=
  if renewals ≤ 1 then some (5 * (renewals + 1)) else none

theorem commission_max_ten_years (r y : Nat) (h : commissionYears r = some y) : y ≤ 10 := by
  unfold commissionYears at h
  split at h
  · cases h; omega
  · cases h

/-! ## Art. 16-C — renewal of the commission -/

/-- Source: DL 19/2016 [decreto] art. 16-C n.º 1 (vigor 2025-04-03). The coordinator notifies the end of the commission at
least 90 days before its term (day numbers). -/
def noticeOnTime (term notice : Nat) : Bool := notice + 90 ≤ term

/-- Source: DL 19/2016 [decreto] art. 16-C n.º 2 e 3 (vigor 2025-04-03). Renewal requires a timely notice with a report of
results, a favourable evaluation by the head of service, a written decision at least 60 days before the term, and the
art. 16-B n.º 5 single-renewal limit. -/
def renewalValid (term notice decision : Nat) (reportAttached favourable : Bool) (previousRenewals : Nat) : Bool :=
  noticeOnTime term notice && reportAttached && favourable && decision + 60 ≤ term && previousRenewals == 0

theorem renewal_window_at_least_30 (term notice : Nat) (h : notice + 90 = term) :
    ∃ decision, decision + 60 = term ∧ notice + 30 = decision := ⟨term - 60, by omega, by omega⟩

/-- Source: DL 19/2016 [decreto] art. 16-C n.º 4 (vigor 2025-04-03). After non-renewal the functions are held in
substitution until a new coordinator is designated, for at most 90 days after the term. -/
def substitutionLawful (term day : Nat) (newDesignated : Bool) : Bool :=
  !newDesignated && term ≤ day && day ≤ term + 90

/-! ## Art. 16-D — termination of the commission -/

/-- Grounds for a reasoned termination order (art. 16-D n.º 1 b)). -/
inductive DispatchGround
  | objectivesNotMet
  | informationFailure
  | capacityNotProven
  | newOrientation
  deriving DecidableEq, Repr

/-- Causes of termination. -/
inductive Cause
  /-- a) taking office followed by exercise of another post. -/
  | otherPost
  /-- b) reasoned order on one of the grounds; `heard` = coordinator heard beforehand (n.º 2). -/
  | dispatch (g : DispatchGround) (heard : Bool)
  /-- c) disciplinary procedure ending in a sanction above written reprimand (supplied flag). -/
  | disciplinary (aboveWrittenReprimand : Bool)
  /-- d) request: day filed, day the termination is requested to take effect, day of refusal if any. -/
  | request (filed effect : Nat) (refused : Option Nat)

/-- Source: DL 19/2016 [decreto] art. 16-D n.º 1 d) (vigor 2025-04-03). A request is tacitly granted unless refused within
30 days of its filing. -/
def requestGranted (filed : Nat) (refused : Option Nat) : Bool :=
  match refused with
  | some r => decide (filed + 30 < r)
  | none => true

/-- Source: DL 19/2016 [decreto] art. 16-D n.º 1 e 2 (vigor 2025-04-03). The commission ceases for the given cause. -/
def ceases : Cause → Bool
  | .otherPost => true
  | .dispatch _ heard => heard
  | .disciplinary above => above
  | .request filed effect refused => decide (filed + 60 ≤ effect) && requestGranted filed refused

theorem tacit_deferral_before_effect (filed effect : Nat) (h : filed + 60 ≤ effect) :
    filed + 30 < effect ∧ ceases (.request filed effect none) = true := by
  simp [ceases, requestGranted]; omega

/-! ## Art. 18 — transition into the TEPH career -/

/-- Careers of origin covered by the transition. -/
inductive OriginCareer
  | tecnicoAmbulanciaEmergencia
  | tecnicoOperadorTelecomunicacoes
  /-- operators who moved to assistente técnico under DL 121/2008 -/
  | assistenteTecnicoExOperador
  | auxiliarTelecomunicacoesEmergencia
  | other
  deriving DecidableEq, Repr

/-- Source: DL 19/2016 [decreto] art. 18 n.º 1 e 2 (vigor 2018-01-01). Transition to the TEPH category: INEM staff in a
covered career, under an open-ended public employment contract, holding the requirements of art. 17 (supplied flag). -/
def transitions (inemStaff : Bool) (c : OriginCareer) (openEndedContract art17Requirements : Bool) :
    Option Category :=
  if inemStaff && c != .other && openEndedContract && art17Requirements then some .teph else none

/-- Source: DL 19/2016 [decreto] art. 18 n.º 4 (vigor 2018-01-01). Where approval in a course is required for transition,
INEM must provide it within at most 18 months (start month index is an input). -/
def trainingProvidedInTime (startMonth providedMonth : Nat) : Bool := providedMonth ≤ startMonth + 18

/-- Source: DL 19/2016 [decreto] art. 18 n.º 5 (vigor 2018-01-01). The transition takes effect on the date the nominative
list is posted. -/
def transitionEffective (posted : Date) : Date := posted

/-- Source: DL 19/2016 [decreto] art. 18 n.º 7 (vigor 2018-01-01). Performance points earned before the transition count
in the TEPH career for changes of pay position. -/
def pointsForPayChange (pointsBefore pointsAfter : Nat) : Nat := pointsBefore + pointsAfter

/-! ## Art. 19 — professional impediments -/

/-- Source: DL 19/2016 [decreto] art. 19 n.º 1 (vigor 1900-01-01). A TEPH who has turned 55 and declares it is exempted
from mobile units; the exemption takes effect 30 days after the declaration (`none` if not eligible). -/
def mobileExemptionEffective (birth declaration : Date) : Option Date :=
  if decide (⟨birth.y + 55, birth.m, birth.d⟩ ≤ declaration) then some (declaration.addDays 30) else none

/-- Source: DL 19/2016 [decreto] art. 19 n.º 2 e 3 (vigor 1900-01-01). After occupational disease, work accident or other
temporary or permanent impediment to annex I duties, other compatible functions are assigned, conditional on a medical
board opinion following a specialist's opinion recommending «trabalhos melhorados». -/
def reassignmentDue (unableForAnnexI medicalBoard specialistRecommends : Bool) : Bool :=
  unableForAnnexI && medicalBoard && specialistRecommends

theorem exemption_not_before_55 (b d e : Date) (h : mobileExemptionEffective b d = some e) :
    (⟨b.y + 55, b.m, b.d⟩ : Date) ≤ d := by
  unfold mobileExemptionEffective at h
  split at h
  · next hd => exact of_decide_eq_true hd
  · cases h

/-! ## Art. 19-A — special overtime regime -/

/-- Authorisations relevant to overtime above the legal ceiling. -/
structure OvertimeAuth where
  exceptionalCircumstances : Bool
  healthMinister : Bool
  financeAndPublicAdmin : Bool

/-- Source: DL 19/2016 [decreto] art. 19-A n.º 1 e 2 (vigor 2025-04-03). Annual overtime `hours` is lawful if within the
legal ceiling; above it, in exceptional circumstances with the health minister's authorisation; above 250 hours,
also with the finance and public-administration members' authorisation. -/
def overtimeLawful (legalCeiling hours : Nat) (a : OvertimeAuth) : Bool :=
  hours ≤ legalCeiling ||
    (a.exceptionalCircumstances && a.healthMinister && (hours ≤ 250 || a.financeAndPublicAdmin))

/-- Source: DL 19/2016 [decreto] art. 19-A n.º 1 (vigor 2025-04-03). Overtime pay is due on the hours actually worked. -/
def overtimeHoursPaid (hoursWorked : Nat) : Nat := hoursWorked

end Law.Acts.DL_19_2016.P007
