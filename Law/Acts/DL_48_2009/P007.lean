import Law.Common

/-!
# DL 48/2009 (Escola Portuguesa de Díli / Timor-Leste) — arts. 9, 10, 12, 14, 16, 18, 19, 23

## Articles formalized
* art. 9 — conselho de patronos: who may trigger a meeting, homologation suspends execution,
  3-year renewable unpaid mandate, travel Portugal → Timor-Leste counts as service.
* art. 10 — direção: 1 diretor + 2 subdiretores, 4-year comissão de serviço, who designates,
  remuneration equivalence (1.º / 2.º grau).
* art. 12 — conselho pedagógico: at most 17 members, diretor presides by inerência.
* art. 14 — conselho pedagógico: monthly ordinary meeting, extraordinary triggers (one third of
  members in office), specialised committee's scope.
* art. 16 — docentes: 2-year minimum stay, indemnity and loss of return supports on breach,
  force-majeure exceptions (n.º 11, open list).
* art. 18 — garantias: keeping the lugar de origem up to 4 years, annual home trip (n.º 14 d))
  only in calendar years other than the start and end year, capped at 3 (n.º 15), and the
  one-off prémio de permanência after 4 continuous years (n.º 16).
* art. 19 — insurance premium split 35 % / 65 %, worker share capped at the Portuguese
  regime-geral amount.
* art. 23 — transitional hiring of unqualified teachers until the end of 2011-2012 (≤ 1/5 of
  teaching staff, ≥ 3 years of experience).

## Modelling choices and readings
* Judgment calls ("pôr em causa o interesse público", "motivo de força maior", "competência
  técnica ... adequadas") are `Bool` inputs.
* Art. 14 n.º 1 "um terço dos seus membros": read as at least one third, `3 * k ≥ n`.
* Art. 9 n.º 1 b) "maioria dos seus membros": strict majority, `2 * k > n`.
* Art. 19 n.º 3: exact cents × milli-percent; the statute does not say how to round.
  The cap applies to the worker; the text is silent on who bears the excess, so we leave the
  Escola's share at 65 % and expose the uncovered remainder (`premiumUncovered`).
* Art. 18 n.º 14 d) / n.º 15: years counted as calendar years `start..end`; a trip is due for
  each year strictly between them, at most 3 in total.

## Findings
* Art. 14 n.º 2 (outdated reference): the specialised committee of parents and students takes part
  in «competências previstas nas alíneas c), d), f), j), l) e m) do artigo anterior», but art. 13,
  in the wording of DL 214/2015 (vigor 2015-09-30), has only a generic n.º 1 with no alíneas and a
  revoked n.º 2 (`parentsCommitteeAlineas_not_in_art13`). Only the reference is claimed, not that
  the committee takes part in no competence: art. 13 n.º 1 gives the conselho pedagógico the
  «competências legais definidas no regime de autonomia, administração e gestão», and DL 75/2008
  lists them by alíneas in art. 33 and lets parents and students be invited to the specialised
  committees (art. 34 n.º 2). No rule says which of those alíneas correspond to the ones cited;
  DL 214/2015 and the earlier wording of art. 13 are not in the DB.

## Notes (not findings)
* Art. 18 n.º 3 is followed by alíneas a)–d) (installation, residence, travel, health insurance)
  that do not attach to its text — a leftover of a revoked list; the supports now live in n.º 14.
* Art. 23 n.º 2 points to art. 16 n.os 3 and 4, both revoked (DB): the fallback recruitment
  regime is void; n.º 1 is spent since the end of school year 2011-2012 (`transitional_spent`).
* Art. 10 n.º 3 gives a 4-year term to the «direção dos polos» but a)/b) only name who designates
  the diretor and subdiretores; polos and the «adjuntos» of art. 18 n.º 14 are not defined in
  arts. 1–24 of the corpo as read. Left as a gap.
* Art. 16 n.º 10 refers to art. 18 n.º 14 a) and c), which exist (install/return; outbound and
  return trip).

## Left out
The substance of the recruitment portaria, ECD (DL 139-A/90) content, supports' amounts
(despacho), Timor-Leste social security (art. 19 n.º 1–2 only allocate employer cost).
-/

namespace Law.Acts.DL_48_2009.P007
open Law

/-! ## Art. 9 — conselho de patronos -/

/-- Source: DL 48/2009 [corpo] art. 9 n.º 1 a) (vigor 1900-01-01). Ordinary meetings per year. -/
def patronosOrdinaryMeetingsPerYear : Nat := 2

/-- Source: DL 48/2009 [corpo] art. 9 n.º 1 b) (vigor 1900-01-01). An extraordinary meeting is held
on the president's initiative or at the request of a majority of the `n` members (`k` requesting). -/
def patronosExtraordinary (presidentInitiative : Bool) (k n : Nat) : Bool :=
  presidentInitiative || decide (2 * k > n)

/-- Source: DL 48/2009 [corpo] art. 9 n.º 2 (vigor 1900-01-01). A deliberation is executable unless
the president judges it endangers the public interest, in which case it is submitted to homologation
and suspended until homologated. -/
def patronosDeliberationExecutable (presidentSeesRisk homologated : Bool) : Bool :=
  !presidentSeesRisk || homologated

/-- Source: DL 48/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Mandate length in years (renewable). -/
def patronosMandateYears : Nat := 3

/-- Source: DL 48/2009 [corpo] art. 9 n.º 3 (vigor 1900-01-01). The mandate is renewable. -/
def patronosMandateRenewable : Bool := true

/-- Source: DL 48/2009 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Remuneration for the mandate (none). -/
def patronosRemuneration : Cents := 0

/-- Travel situation of a member of the conselho de patronos. -/
structure PatronoTrip where
  fromPortugalToTimor : Bool
  inExerciseOfMandate : Bool

/-- Source: DL 48/2009 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Travel Portugal → Timor-Leste in
exercise of the mandate: dispensed from professional activity, counts as service, transport and
ajudas de custo due. -/
def patronoTripIsService (t : PatronoTrip) : Bool :=
  t.fromPortugalToTimor && t.inExerciseOfMandate

theorem patronos_president_alone_suffices (k n : Nat) :
    patronosExtraordinary true k n = true := by simp [patronosExtraordinary]

/-- Half of the members is not enough to force an extraordinary meeting. -/
theorem patronos_half_not_enough (n : Nat) :
    patronosExtraordinary false n (2 * n) = false := by
  simp [patronosExtraordinary]

/-! ## Art. 10 — direção -/

inductive DirecaoRole | diretor | subdiretor
  deriving DecidableEq, Repr

/-- Source: DL 48/2009 [corpo] art. 10 n.º 1 (vigor 2015-09-30). Number of seats per role. -/
def direcaoSeats : DirecaoRole → Nat
  | .diretor => 1
  | .subdiretor => 2

/-- Source: DL 48/2009 [corpo] art. 10 n.º 3 (vigor 2015-09-30). Comissão de serviço length (years). -/
def direcaoTermYears : Nat := 4

/-- Government members who sign the designation despacho. -/
inductive Signatory | primeiroMinistro | negociosEstrangeiros | educacao
  deriving DecidableEq, Repr

/-- Source: DL 48/2009 [corpo] art. 10 n.º 3 a) b) (vigor 2015-09-30). Signatories of the
designation: PM + foreign affairs + education for the diretor; foreign affairs + education for a
subdiretor. -/
def designators : DirecaoRole → List Signatory
  | .diretor => [.primeiroMinistro, .negociosEstrangeiros, .educacao]
  | .subdiretor => [.negociosEstrangeiros, .educacao]

/-- Source: DL 48/2009 [corpo] art. 10 n.º 2 (vigor 2015-09-30). Eligibility: the judged
qualifications and selection through the concursal procedure. -/
def direcaoEligible (adequateProfile selectedByConcurso : Bool) : Bool :=
  adequateProfile && selectedByConcurso

/-- Source: DL 48/2009 [corpo] art. 10 n.º 4 (vigor 2015-09-30). Equivalent dirigente superior grade. -/
def remunerationGrade : DirecaoRole → Nat
  | .diretor => 1
  | .subdiretor => 2

theorem direcao_size : direcaoSeats .diretor + direcaoSeats .subdiretor = 3 := rfl

/-- The subdiretor's signatories are a strict subset of the diretor's. -/
theorem subdiretor_designators_subset :
    ∀ s, s ∈ designators .subdiretor → s ∈ designators .diretor := by decide

/-! ## Art. 12 — conselho pedagógico -/

/-- Source: DL 48/2009 [corpo] art. 12 n.º 2 (vigor 2015-09-30). Maximum number of members. -/
def pedagogicoMaxMembers : Nat := 17

/-- Source: DL 48/2009 [corpo] art. 12 n.º 2 a) b) (vigor 2015-09-30). A composition fixed in the
regulamento interno is valid if it has at most 17 members, includes the department coordinators
and the other coordination structures with pluridisciplinary representation. -/
def pedagogicoCompositionValid (members : Nat) (hasDeptCoordinators hasOtherStructures : Bool) : Bool :=
  decide (members ≤ pedagogicoMaxMembers) && hasDeptCoordinators && hasOtherStructures

/-- Source: DL 48/2009 [corpo] art. 12 n.º 3 (vigor 2015-09-30). The president is the diretor. -/
def pedagogicoPresident : DirecaoRole := .diretor

/-! ## Art. 14 — conselho pedagógico, functioning -/

/-- Source: DL 48/2009 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Ordinary meetings: once a month. -/
def pedagogicoOrdinaryPerYear : Nat := 12

/-- Source: DL 48/2009 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Extraordinary meeting: president's
initiative, request of at least one third of the `n` members in office (`k` requesting), or a request
for opinion by the diretor or the president of the conselho de patronos that justifies it. -/
def pedagogicoExtraordinary (presidentInitiative : Bool) (k n : Nat)
    (opinionRequestJustifies : Bool) : Bool :=
  presidentInitiative || decide (3 * k ≥ n) || opinionRequestJustifies

/-- Source: DL 48/2009 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Alíneas of art. 13 in whose
exercise the parents' and students' committee participates. -/
def parentsCommitteeAlineas : List Char := ['c', 'd', 'f', 'j', 'l', 'm']

/-- Source: DL 48/2009 [corpo] art. 13 n.º 1 (vigor 2015-09-30). Current art. 13 has no lettered
alíneas (n.º 1 is a generic reference to the autonomy regime; n.º 2 revoked). -/
def art13Alineas : List Char := []

/-- None of the alíneas that art. 14 n.º 2 cites exists in art. 13 as it stands. It shows that the
reference is outdated, not that the committee has no scope. -/
theorem parentsCommitteeAlineas_not_in_art13 :
    parentsCommitteeAlineas.filter (· ∈ art13Alineas) = [] := by decide

/-- With 17 members (the art. 12 maximum), 6 requesting members suffice, 5 do not. -/
theorem pedagogico_third_of_max :
    pedagogicoExtraordinary false 6 pedagogicoMaxMembers false = true ∧
    pedagogicoExtraordinary false 5 pedagogicoMaxMembers false = false := by decide

/-! ## Art. 16 — docentes: minimum stay -/

/-- Source: DL 48/2009 [corpo] art. 16 n.º 9 (vigor 2025-05-13). Minimum stay in years from the
start of functions. -/
def minStayYears : Nat := 2

/-- Source: DL 48/2009 [corpo] art. 16 n.º 11 (vigor 2025-05-13). Listed force-majeure grounds
(open list: «designadamente»; `other` is a judged ground). -/
inductive ExcuseGround
  | accidenteTrabalho | doencaProfissional | internamento | doencaIncapacitante
  | instabilidadeReconhecida | other (judgedForceMajeure : Bool)

/-- Source: DL 48/2009 [corpo] art. 16 n.º 11 (vigor 2025-05-13). Whether a ground excuses. -/
def ExcuseGround.excuses : ExcuseGround → Bool
  | .other j => j
  | _ => true

/-- Consequences of leaving the Escola. -/
structure BreachConsequence where
  /-- must indemnify the installation support paid -/
  indemnity : Cents
  /-- loses the return supports of art. 18 n.º 14 a) (return) and c) (return trip) -/
  losesReturnSupports : Bool
  deriving DecidableEq, Repr

/-- Source: DL 48/2009 [corpo] art. 16 n.º 10 (vigor 2025-05-13). Leaving after `yearsServed`
full years: if under 2 years and not excused, indemnify the installation support paid and lose the
return supports; otherwise nothing. -/
def breachConsequence (yearsServed : Nat) (installationSupportPaid : Cents)
    (excuse : Option ExcuseGround) : BreachConsequence :=
  let excused := match excuse with | some g => g.excuses | none => false
  if yearsServed < minStayYears && !excused then
    { indemnity := installationSupportPaid, losesReturnSupports := true }
  else
    { indemnity := 0, losesReturnSupports := false }

theorem no_consequence_after_min_stay (y : Nat) (p : Cents) (e : Option ExcuseGround)
    (h : minStayYears ≤ y) : breachConsequence y p e = ⟨0, false⟩ := by
  unfold breachConsequence
  have : ¬ y < minStayYears := by omega
  simp [this]

/-! ## Art. 18 — garantias -/

/-- Source: DL 48/2009 [corpo] art. 18 n.º 3 (vigor 2025-05-13). A career teacher keeps the lugar
de origem for at most 4 years of functions at the Escola. -/
def keepsOriginPost (isCareerTeacher : Bool) (yearsAtEscola : Nat) : Bool :=
  isCareerTeacher && decide (yearsAtEscola ≤ 4)

/-- Source: DL 48/2009 [corpo] art. 18 n.º 14 d) (vigor 2025-05-13). Calendar years in which an
annual home trip is due: those that are neither the start nor the end year. -/
def homeTripYears (startYear endYear : Nat) : Nat := endYear - startYear - 1

/-- Source: DL 48/2009 [corpo] art. 18 n.º 15 (vigor 2025-05-13). For docentes, the annual home trip
is due at most three times. -/
def homeTripsDue (isDocente : Bool) (startYear endYear : Nat) : Nat :=
  if isDocente then min 3 (homeTripYears startYear endYear) else homeTripYears startYear endYear

/-- Source: DL 48/2009 [corpo] art. 18 n.º 16 (vigor 2025-05-13). Prémio de permanência: one
monthly base salary, once, after 4 continuous years. -/
def permanenceBonus (continuousYears : Nat) (monthlyBase : Cents) : Cents :=
  if 4 ≤ continuousYears then monthlyBase else 0

/-- Within the 4-year window that keeps the lugar de origem (art. 18 n.º 3), a stint starting in
year `s` and ending at most 4 calendar years later has at most 3 intermediate years: the n.º 15 cap
only bites for docentes staying beyond that window. -/
theorem trip_cap_binds_only_beyond_window (s e : Nat) (h : e ≤ s + 4) :
    homeTripsDue true s e = homeTripsDue false s e := by
  simp [homeTripsDue, homeTripYears]; omega

theorem bonus_cliff (b : Cents) : permanenceBonus 3 b = 0 ∧ permanenceBonus 4 b = b := by
  simp [permanenceBonus]

/-! ## Art. 19 — protecção social -/

/-- Source: DL 48/2009 [corpo] art. 19 n.º 3 (vigor 2015-09-30). Worker share 35 %, Escola 65 %
(milli-percent). -/
def workerShare : Rate := 35000
/-- Source: DL 48/2009 [corpo] art. 19 n.º 3 (vigor 2015-09-30). Escola share. -/
def escolaShare : Rate := 65000

/-- Source: DL 48/2009 [corpo] art. 19 n.º 3 (vigor 2015-09-30). Worker contribution to the
premium, in 10⁻⁵ cent: 35 % of the premium, capped at what the worker would pay in the Portuguese
regime geral for the same eventualities (`ptCap`, in cents). -/
def workerContribution (premium ptCap : Cents) : Int :=
  min (scaled premium workerShare) (ptCap * 100000)

/-- Source: DL 48/2009 [corpo] art. 19 n.º 3 (vigor 2015-09-30). Escola contribution (65 %). -/
def escolaContribution (premium : Cents) : Int := scaled premium escolaShare

/-- Part of the premium not covered when the worker cap binds (the text does not allocate it). -/
def premiumUncovered (premium ptCap : Cents) : Int :=
  premium * 100000 - workerContribution premium ptCap - escolaContribution premium

theorem shares_sum : workerShare + escolaShare = 100000 := rfl

theorem worker_le_cap (p c : Cents) : workerContribution p c ≤ c * 100000 := by
  unfold workerContribution; omega

/-- Uncovered remainder is zero exactly when the cap does not bind. -/
theorem uncovered_zero_iff (p c : Cents) :
    premiumUncovered p c = 0 ↔ p * 35000 ≤ c * 100000 := by
  unfold premiumUncovered workerContribution escolaContribution scaled workerShare escolaShare
  unfold Cents at *; omega

/-! ## Art. 23 — regime transitório -/

/-- Source: DL 48/2009 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Last day of the window, modelled as
the end of school year 2011-2012 (taken as 2012-08-31; the text names only the school year). -/
def transitionalEnd : Date := ⟨2012, 8, 31⟩

/-- Source: DL 48/2009 [corpo] art. 23 n.º 1 (vigor 1900-01-01). An unqualified person may be hired
if within the window, with ≥ 3 years of teaching experience, and if after hiring unqualified staff
do not exceed one fifth of the total teaching staff. -/
def transitionalHireAllowed (hireDate : Date) (experienceYears unqualifiedAfter totalAfter : Nat) : Bool :=
  decide (hireDate ≤ transitionalEnd) && decide (3 ≤ experienceYears) &&
    decide (5 * unqualifiedAfter ≤ totalAfter)

theorem transitional_spent (d : Date) (a b c : Nat) (h : transitionalEnd < d) :
    transitionalHireAllowed d a b c = false := by
  have h' : ¬ d ≤ transitionalEnd := by
    intro h2
    have h1 : transitionalEnd.key < d.key := h
    have h3 : d.key ≤ transitionalEnd.key := h2
    omega
  simp [transitionalHireAllowed, h']

/-- In particular the rule is spent at the project snapshot date. -/
theorem transitional_spent_at_snapshot (a b c : Nat) :
    transitionalHireAllowed snapshot a b c = false :=
  transitional_spent snapshot a b c (by decide)

end Law.Acts.DL_48_2009.P007
