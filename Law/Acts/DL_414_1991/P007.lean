import Law.Common

/-!
# DL n.º 414/91 (career of the técnicos superiores de saúde) — batch 007

## Formalized
* Art. 6: the specialty internship (2–4 years, per-branch duration as parameter; n.º 2), the recruitment
  requirement (degree of the branch; n.º 4), the contract form (n.º 7), the 35-hour week with at least 6 hours of
  urgency where justified and existing (n.º 8), the pay option of trainees in comissão de serviço (n.º 9), the
  automatic renewal after publication of the results, until appointment and at most two years from the 1st of the
  following month (n.º 10), and how the renewal period counts (n.º 11).
* Art. 7: eligibility for assistente principal (3 years), assessor (4 years Bom) and assessor superior (3 years Bom).
* Art. 8: step change after three years in the step below (n.º 1); placement on promotion (n.º 2).
* Art. 27: eligibility for chefe de divisão and director de serviços.
* Art. 29: modalities and weekly hours (n.ºs 1, 4), urgency cap of 12 hours (n.º 3), conditions of the horário
  acrescido (n.º 5), dispensation from urgency (n.º 7).
* Art. 30 n.º 1: the 25 % supplement of the horário acrescido.
* Art. 31: grounds of cessation (n.º 1, with the six-month notice of c)), suspension during training (n.º 2),
  supplement due only with effective work, save maternity and holidays (n.º 3).
* Art. 33: pay = index × value of index 100 / 100 (the value and the indices of the mapa anexo are parameters).
* Art. 34: the transition table of n.º 1, the access route of n.º 2, the nutrition transition of n.º 3 and the start
  of the progression time of n.º 4.

## Modelling choices
* Years of service are whole years (`Nat`); dates use `Law.Date`. Months are added without clamping the day: a day
  that does not exist in the target month (31 February) is compared by key and so sits between the last day of that
  month and the 1st of the next.
* Art. 6 n.º 10: the renewal is read as applying to trainees who passed (`passed`); the two-year limit runs from the
  1st of the month after the publication and we take the contract as renewed while the date is strictly before the
  same day two years later.
* Art. 8 n.º 2 and art. 34 n.º 3 are formalized over the list of indices of the target category (ascending), since
  the mapa anexo is not in the DB text. Art. 8 n.º 2: when the current pay is at least the 1st step, the target is
  the first step whose index is strictly higher than the current pay ("índice superior mais aproximado"); art. 34
  n.º 3 uses "igual … ou … imediatamente superior", i.e. the first step with index ≥ the current pay.
* Art. 34 n.º 1: the "aprovados em concursos ainda válidos" alíneas (c, f, h, l) are read as special rules that take
  precedence over the escalão alíneas of the same old category.
* Judgments (necessidades do serviço, indispensabilidade, deficiente cumprimento, circunstâncias excepcionais,
  ramos que o justifiquem) are `Bool` inputs.

## Notes (not findings)
* Art. 6 n.º 8 (at least 6 hours of urgency for trainees) is compatible with the 12-hour cap of art. 29 n.º 3
  (`trainee_urgency_within_cap`).
* The horário acrescido pays 25 % more for 20 % more hours (42 vs 35), so its hourly rate is strictly higher
  (`acrescido_hourly_higher`).
* Art. 34 n.º 1: being approved in a valid concurso never places a person lower than the escalão alíneas
  (`transition_approved_not_lower`), and within each old category the placement is monotone in the old step
  (`transition_monotone_step`).
* Art. 8 n.º 2: if the current pay is at or above the top index of the new category, no step qualifies (`none`);
  whether this can happen depends on the mapa anexo, which the DB does not carry.
* Minimum service from assistente to candidate for assessor superior under art. 7 is 3 + 4 + 3 = 10 years
  (`min_years_to_assessor_superior`); art. 27 b) asks an assessor 8 years in the career, i.e. at least one year as
  assessor on that route (`director_assessor_route_needs_year_as_assessor`).
* Art. 6 n.º 11 excludes only remuneratory effects; whether a step change (art. 8 n.º 1) is "remuneratório" is left
  open — `renewalServiceCounts` takes the purpose as input.

## Left out
* Art. 6 n.ºs 1, 3, 5, 6 (aims, recruitment by national concurso, matters left to portarias); art. 29 n.ºs 2 and 6
  (references to the general law and to a future decree-law); art. 30 n.º 2 (revoked).

## Findings
None.
-/

namespace Law.Acts.DL_414_1991.P007

open Law

/-! ### Dates -/

/-- Add `k` months, keeping the day (no clamping). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  ⟨t.y + m0 / 12, m0 % 12 + 1, t.d⟩

/-- Same day and month `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ### Art. 6 — specialty internship -/

/-- Source: DL 414/1991 [corpo] art. 6 n.º 2 (vigor 1999-11-20). The internship lasts between two and four years;
the exact duration of each branch is fixed by portaria (n.º 6), here a parameter. -/
def internshipDurationValid (years : Nat) : Bool := 2 ≤ years && years ≤ 4

/-- Source: DL 414/1991 [corpo] art. 6 n.º 4 (vigor 1999-11-20). Admission to the branch concurso requires the
corresponding degree listed in art. 9. -/
def internshipCandidateEligible (hasBranchDegree : Bool) : Bool := hasBranchDegree

/-- How the internship is held. -/
inductive TraineeRegime | contratoAdministrativoProvimento | comissaoServicoExtraordinaria
  deriving DecidableEq, Repr

/-- Source: DL 414/1991 [corpo] art. 6 n.º 7 (vigor 1999-11-20). A trainee who is already a civil servant attends in
comissão de serviço extraordinária; otherwise in contrato administrativo de provimento. -/
def traineeRegime (alreadyCivilServant : Bool) : TraineeRegime :=
  if alreadyCivilServant then .comissaoServicoExtraordinaria else .contratoAdministrativoProvimento

/-- Source: DL 414/1991 [corpo] art. 6 n.º 8 (vigor 1999-11-20). Trainee weekly hours. -/
def traineeWeeklyHours : Nat := 35

/-- Source: DL 414/1991 [corpo] art. 6 n.º 8 (vigor 1999-11-20). Minimum weekly urgency hours of a trainee: 6 when
the branch justifies it and the establishment has an urgency service, otherwise none. -/
def traineeMinUrgencyHours (branchJustifies urgencyExists : Bool) : Nat :=
  if branchJustifies && urgencyExists then 6 else 0

/-- Source: DL 414/1991 [corpo] art. 6 n.º 8 (vigor 1999-11-20). A trainee's weekly schedule is lawful when it is 35
hours with at least the required urgency hours inside it. -/
def traineeScheduleOk (branchJustifies urgencyExists : Bool) (total urgency : Nat) : Bool :=
  total == traineeWeeklyHours && traineeMinUrgencyHours branchJustifies urgencyExists ≤ urgency && urgency ≤ total

/-- Source: DL 414/1991 [corpo] art. 6 n.º 9 (vigor 1999-11-20). Trainee pay: the mapa anexo value, unless a trainee
in comissão de serviço extraordinária opts for the pay of the post of origin. -/
def traineePay (regime : TraineeRegime) (optsForOrigin : Bool) (mapaPay originPay : Cents) : Cents :=
  if regime = .comissaoServicoExtraordinaria && optsForOrigin then originPay else mapaPay

/-- Source: DL 414/1991 [corpo] art. 6 n.º 10 (vigor 1999-11-20). 1st of the month following the publication of the
results. -/
def renewalStart (publication : Date) : Date := addMonths ⟨publication.y, publication.m, 1⟩ 1

/-- Source: DL 414/1991 [corpo] art. 6 n.º 10 (vigor 1999-11-20). End of the two-year maximum renewal (exclusive). -/
def renewalLimit (publication : Date) : Date := addYears (renewalStart publication) 2

/-- Source: DL 414/1991 [corpo] art. 6 n.º 10 (vigor 1999-11-20). After publication of the results, the contract or
comissão is automatically renewed until appointment by concurso to a career post, at most two years from the 1st of
the following month. -/
def renewedOn (passed : Bool) (publication today : Date) (appointed : Bool) : Bool :=
  passed && !appointed && decide (publication ≤ today) && decide (today < renewalLimit publication)

/-- Purposes for which service time may count. -/
inductive Purpose | remuneratory | other
  deriving DecidableEq, Repr

/-- Source: DL 414/1991 [corpo] art. 6 n.º 11 (vigor 1999-11-20). Service during the renewal counts in the category
of assistente for every legal purpose except remuneratory ones, provided appointment as assistente follows. -/
def renewalServiceCounts (followedByAssistenteAppointment : Bool) (p : Purpose) : Bool :=
  followedByAssistenteAppointment && p != .remuneratory

theorem renewal_example : renewalLimit ⟨2024, 12, 15⟩ = ⟨2027, 1, 1⟩ := by decide

/-! ### Art. 7 and 27 — access and management posts -/

inductive Category | assistente | assistentePrincipal | assessor | assessorSuperior
  deriving DecidableEq, Repr

def Category.rank : Category → Nat
  | .assistente => 0 | .assistentePrincipal => 1 | .assessor => 2 | .assessorSuperior => 3

/-- Source: DL 414/1991 [corpo] art. 7 n.ºs 1-3 (vigor 1999-11-20). Minimum years in the current category to compete
for the next one: 3 (good and effective service) for assistente principal, 4 classified Bom for assessor, 3 classified
Bom for assessor superior. -/
def minYearsForNext : Category → Option Nat
  | .assistente => some 3
  | .assistentePrincipal => some 4
  | .assessor => some 3
  | .assessorSuperior => none

/-- Source: DL 414/1991 [corpo] art. 7 n.ºs 1-3 (vigor 1999-11-20). Eligibility to compete for the next category
(curricular concurso; public discussion of a work; public provas, respectively). `qualifyingYears` counts the years of
good and effective service (n.º 1) or classified Bom (n.ºs 2, 3) in the current category. -/
def eligibleForNext (c : Category) (qualifyingYears : Nat) : Bool :=
  match minYearsForNext c with
  | some n => n ≤ qualifyingYears
  | none => false

theorem min_years_to_assessor_superior :
    (minYearsForNext .assistente).getD 0 + (minYearsForNext .assistentePrincipal).getD 0
      + (minYearsForNext .assessor).getD 0 = 10 := by decide

/-- Source: DL 414/1991 [corpo] art. 27 a) (vigor 1900-01-01). Chefe de divisão: an assessor superior or assessor of
the branch, or an assistente principal with at least six years of experience in career categories. -/
def eligibleChefeDivisao (sameBranch : Bool) (c : Category) (careerYears : Nat) : Bool :=
  sameBranch && match c with
  | .assessorSuperior | .assessor => true
  | .assistentePrincipal => 6 ≤ careerYears
  | .assistente => false

/-- Source: DL 414/1991 [corpo] art. 27 b) (vigor 1900-01-01). Director de serviços: an assessor superior of the
branch, or an assessor with at least eight years of experience in career categories. -/
def eligibleDirectorServicos (sameBranch : Bool) (c : Category) (careerYears : Nat) : Bool :=
  sameBranch && match c with
  | .assessorSuperior => true
  | .assessor => 8 ≤ careerYears
  | _ => false

/-- On the art. 7 route an assessor has at least 3 + 4 = 7 career years, one short of art. 27 b). -/
theorem director_assessor_route_needs_year_as_assessor :
    (minYearsForNext .assistente).getD 0 + (minYearsForNext .assistentePrincipal).getD 0 = 7
    ∧ eligibleDirectorServicos true .assessor 7 = false
    ∧ eligibleDirectorServicos true .assessor 8 = true := by decide

/-- Every director-eligible person is also chefe-de-divisão eligible. -/
theorem director_implies_chefe (b : Bool) (c : Category) (y : Nat) :
    eligibleDirectorServicos b c y = true → eligibleChefeDivisao b c y = true := by
  cases b <;> cases c <;> simp [eligibleDirectorServicos, eligibleChefeDivisao]

/-! ### Art. 8 — steps and promotion -/

/-- Source: DL 414/1991 [corpo] art. 8 n.º 1 (vigor 1900-01-01). A step change requires three years in the step
immediately below. -/
def stepChangeDue (yearsInStep : Nat) : Bool := 3 ≤ yearsInStep

/-- First position (1-based) in `l` whose element satisfies `p`. -/
def firstIdx (p : Nat → Bool) : List Nat → Nat → Option Nat
  | [], _ => none
  | x :: xs, i => if p x then some i else firstIdx p xs (i + 1)

/-- Source: DL 414/1991 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Step (1-based) on promotion, given the ascending
indices of the new category and the current index: step 1, or, if the current index is already ≥ step 1, the first
step with a higher index. `none` when no step of the new category is higher. -/
def promotionStep (newIndices : List Nat) (current : Nat) : Option Nat :=
  match newIndices with
  | [] => none
  | i1 :: _ => if current < i1 then some 1 else firstIdx (fun i => decide (current < i)) newIndices 1

theorem firstIdx_sat (p : Nat → Bool) (l : List Nat) (i k : Nat) :
    firstIdx p l i = some k → ∃ x, l[k - i]? = some x ∧ p x = true ∧ i ≤ k := by
  induction l generalizing i with
  | nil => simp [firstIdx]
  | cons x xs ih =>
    simp only [firstIdx]
    split
    · intro h; cases h; exact ⟨x, by simp, by assumption, Nat.le_refl _⟩
    · intro h
      obtain ⟨y, hy, hp, hi⟩ := ih (i + 1) h
      refine ⟨y, ?_, hp, by omega⟩
      have : k - i = (k - (i + 1)) + 1 := by omega
      rw [this]; simpa using hy

/-- Promotion always lands on an index strictly above the current one. -/
theorem promotion_raises_index (l : List Nat) (c k : Nat) (h : promotionStep l c = some k) :
    ∃ x, l[k - 1]? = some x ∧ c < x := by
  unfold promotionStep at h
  match l, h with
  | i1 :: rest, h =>
    simp only at h
    split at h
    · cases h; exact ⟨i1, by simp, by assumption⟩
    · obtain ⟨x, hx, hp, _⟩ := firstIdx_sat _ _ _ _ h
      exact ⟨x, hx, by simpa using hp⟩

/-! ### Art. 29–31 — working time and horário acrescido -/

inductive Modality | tempoCompleto | horarioAcrescido
  deriving DecidableEq, Repr

/-- Source: DL 414/1991 [corpo] art. 29 n.º 4 (vigor 1999-11-20). Normal weekly hours of each modality (n.º 1). -/
def weeklyHours : Modality → Nat
  | .tempoCompleto => 35
  | .horarioAcrescido => 42

/-- Source: DL 414/1991 [corpo] art. 29 n.º 3 (vigor 1999-11-20). Maximum weekly hours in urgency services. -/
def maxUrgencyHours : Nat := 12

/-- Source: DL 414/1991 [corpo] art. 29 n.º 3 (vigor 1999-11-20). Urgency periods are within the 12-hour cap. -/
def urgencyWithinCap (h : Nat) : Bool := h ≤ maxUrgencyHours

/-- Source: DL 414/1991 [corpo] art. 29 n.º 5 (vigor 1999-11-20). The horário acrescido may be adopted only when
indispensable, authorised by the Minister on a reasoned proposal of the establishment, and with the worker's consent. -/
def acrescidoAllowed (indispensable ministerAuthorised reasonedProposal workerConsents : Bool) : Bool :=
  indispensable && ministerAuthorised && reasonedProposal && workerConsents

/-- Source: DL 414/1991 [corpo] art. 29 n.º 7 (vigor 1999-11-20). Dispensation from urgency may be granted (it is
discretionary: `granted`) on request to workers in managerial functions or older than 50. -/
def urgencyDispensed (managerial : Bool) (age : Nat) (requested granted : Bool) : Bool :=
  (managerial || 50 < age) && requested && granted

/-- Source: DL 414/1991 [corpo] art. 30 n.º 1 (vigor 2006-01-01). Supplement rate of the horário acrescido (25 %). -/
def acrescidoRate : Rate := 25000

/-- Source: DL 414/1991 [corpo] art. 30 n.º 1 (vigor 2006-01-01). Supplement on the base pay, in 10⁻⁵ cent (exact);
it also enters the holiday and Christmas allowances. -/
def acrescidoSupplement (base : Cents) : Int := scaled base acrescidoRate

/-- Source: DL 414/1991 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Grounds of cessation of the horário acrescido:
service needs ended (a), change of the functional situation (b), request with six months' notice unless the notice
is dispensed in exceptional circumstances (c), proven deficient compliance (d). -/
def acrescidoCeases (needsEnded functionalChange : Bool)
    (request : Option Date) (noticeDispensed : Bool) (today : Date) (deficientProven : Bool) : Bool :=
  needsEnded || functionalChange || deficientProven ||
    match request with
    | some r => noticeDispensed || decide (addMonths r 6 ≤ today)
    | none => false

/-- Why the worker is not working in a given period. -/
inductive WorkStatus | effective | maternity | holidays | training | otherAbsence
  deriving DecidableEq, Repr

/-- Source: DL 414/1991 [corpo] art. 31 n.ºs 2-3 (vigor 1900-01-01). The supplement of art. 30 n.º 1 is due only in
effective work, save maternity absences and holidays; the regime is suspended during training. -/
def acrescidoSupplementDue : WorkStatus → Bool
  | .effective | .maternity | .holidays => true
  | .training | .otherAbsence => false

theorem trainee_urgency_within_cap (b u : Bool) : urgencyWithinCap (traineeMinUrgencyHours b u) = true := by
  cases b <;> cases u <;> decide

/-- Hourly pay under horário acrescido (1,25 × base / 42) beats tempo completo (base / 35). -/
theorem acrescido_hourly_higher (base : Int) (h : 0 < base) :
    (base * 100000 + acrescidoSupplement base) * 35 > base * 100000 * 42 := by
  simp only [acrescidoSupplement, scaled, acrescidoRate]; omega

/-! ### Art. 33 — pay -/

/-- Source: DL 414/1991 [corpo] art. 33 (vigor 1900-01-01). Pay (for the 35-hour week) of a step with `index`, given
the value of index 100 fixed by portaria; exact, in hundredths of a cent. -/
def payX100 (index : Nat) (valueIndex100 : Cents) : Int := index * valueIndex100

/-! ### Art. 34 — transition -/

inductive OldPost
  | segundaClasse (escalao : Nat)
  | primeiraClasse (escalao : Nat)
  | principal
  | assessorOld (escalao : Nat)
  | assessorPrincipal
  deriving DecidableEq, Repr

/-- Source: DL 414/1991 [corpo] art. 34 n.º 1 (vigor 1900-01-01). New (category, step) of a current técnico superior
de saúde; `approved` = approved in a still-valid concurso (alíneas c, f, h, l, which prevail). -/
def transition (p : OldPost) (approved : Bool) : Option (Category × Nat) :=
  match p, approved with
  | .segundaClasse _, true => some (.assistente, 4)
  | .segundaClasse e, false =>
      if 1 ≤ e ∧ e ≤ 3 then some (.assistente, 1) else if 4 ≤ e ∧ e ≤ 5 then some (.assistente, 3) else none
  | .primeiraClasse _, true => some (.assistentePrincipal, 4)
  | .primeiraClasse e, false =>
      if 1 ≤ e ∧ e ≤ 3 then some (.assistentePrincipal, 1)
      else if 4 ≤ e ∧ e ≤ 6 then some (.assistentePrincipal, 3) else none
  | .principal, true => some (.assessor, 2)
  | .principal, false => some (.assistentePrincipal, 5)
  | .assessorOld _, true => some (.assessorSuperior, 1)
  | .assessorOld e, false => if 1 ≤ e ∧ e ≤ 3 then some (.assessor, e + 1) else none
  | .assessorPrincipal, _ => some (.assessorSuperior, 2)

/-- Lexicographic order on (category, step). -/
def placeLe (a b : Category × Nat) : Bool :=
  a.1.rank < b.1.rank || (a.1.rank == b.1.rank && a.2 ≤ b.2)

def optLe : Option (Category × Nat) → Option (Category × Nat) → Bool
  | some a, some b => placeLe a b
  | none, _ => true
  | some _, none => false

theorem transition_approved_not_lower :
    ∀ e : Fin 8,
      optLe (transition (.segundaClasse e) false) (transition (.segundaClasse e) true)
      ∧ optLe (transition (.primeiraClasse e) false) (transition (.primeiraClasse e) true)
      ∧ optLe (transition (.assessorOld e) false) (transition (.assessorOld e) true)
      ∧ optLe (transition .principal false) (transition .principal true) := by decide

theorem transition_monotone_step :
    ∀ e f : Fin 8, e ≤ f →
      optLe (transition (.segundaClasse (e+1)) false) ((transition (.segundaClasse (f+1)) false).orElse
        fun _ => some (.assessorSuperior, 100))
      ∧ optLe (transition (.primeiraClasse (e+1)) false) ((transition (.primeiraClasse (f+1)) false).orElse
        fun _ => some (.assessorSuperior, 100))
      ∧ optLe (transition (.assessorOld (e+1)) false) ((transition (.assessorOld (f+1)) false).orElse
        fun _ => some (.assessorSuperior, 100)) := by decide

/-- Source: DL 414/1991 [corpo] art. 34 n.º 2 (vigor 1900-01-01). Those who became assessor through n.º 1 may access
assessor superior by curricular concurso. -/
def transitionedAssessorAccessByCurricular (c : Category) (viaTransition : Bool) : Bool :=
  viaTransition && c = .assessor

/-- Source: DL 414/1991 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Nutrition graduates in effective nutrition functions
in the general higher-technical or technical careers move to assistente, at the first step whose index equals or
exceeds the current pay (`none` if no step does). -/
def nutritionTransition (inGeneralCareer nutritionDegree effectiveNutrition : Bool)
    (assistenteIndices : List Nat) (current : Nat) : Option (Category × Nat) :=
  if inGeneralCareer && nutritionDegree && effectiveNutrition then
    (firstIdx (fun i => decide (current ≤ i)) assistenteIndices 1).map fun k => (.assistente, k)
  else none

/-- Source: DL 414/1991 [corpo] art. 34 n.º 4 (vigor 1900-01-01). Progression time after transition counts from the
entry into force (parameter): years completed since then, for art. 8 n.º 1. -/
def progressionYearsAfterTransition (entryIntoForce today : Date) : Nat :=
  if entryIntoForce ≤ today then
    today.y - entryIntoForce.y - (if today.m * 100 + today.d < entryIntoForce.m * 100 + entryIntoForce.d then 1 else 0)
  else 0

end Law.Acts.DL_414_1991.P007
