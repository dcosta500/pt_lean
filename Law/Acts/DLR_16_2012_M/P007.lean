import Law.Common

/-!
# DLR 16/2012/M (Madeira): Organic Structure of the Legislative Assembly, staff and finance rules (batch 007)

## Articles formalized
* 15: Administrative Council: casting vote of the secretary-general, extraordinary meetings (two members, 24 hours'
  notice), quorum (two members, one of them the secretary-general or substitute), pay of outside members (50 %) and
  attendance fee (1/15 of the secretary-general's monthly gross salary per meeting day).
* 23: one-year period to request the pecuniary rights (from consolidation, or from entry into force for rights
  already consolidated, on pain of lapse); retroactive payments yearly, capped by the pay of the period; n.º 4
  reductions during the PAEF as a caller-supplied function.
* 34: 18-month probation, dispensation (except the first 6 months) after at least 3 years of matching functions in
  the Assembly with evaluation not below "Bom"; extension by days of absence and leave.
* 34-A: final evaluation on a 0-20 scale, success at 15 or more.
* 35, 36, 36-A: categories and number of pay positions; eligibility for the upper category; 35 n.º 5 placement;
  36-A five-year commission, eligibility, pay of the encarregado.
* 37: supplementary pay ((35 % Rb) x 14)/12 and its non-cumulation with overtime and night allowances.
* 39: exclusivity and the two exceptions for other public functions (unpaid; paid, only cases a) to d), teaching
  overlapping the main schedule by at most one third).
* 40: intermediate-management recruitment: 6 / 4 years of experience for 1st / 2nd degree, and the n.º 3 route.
* 41: three-year renewable commission; first appointment by choice for one year; competition opened no later than
  120 days before its end; preference on a tie; extension of the commission until the competition is decided.
* 46: annual staff budget of groups and single-deputy parties, staff-table ceiling, auxiliary secretaries at 85 %,
  post-cessation indemnity (8 % per complete year, capped at 80 %, as many months as served, suspended on public pay).
* 47: monthly subsidy (2/3 SMNR per deputy plus 1 SMNR x deputies) and the n.º 3 guarantee.
* 49: budget project by 31 October and approval by 30 November of the preceding year.
* 59: career transitions and the one-year window for the special competition of n.º 2.

## Modelling choices and readings
* Money in cents, rates in milli-percent. Where the statute divides (2/3, 1/15, x14/12) results are kept exact by
  returning a fixed multiple (names end in `X3`, `X12`, `X15`).
* "um ano a contar de" is the same calendar day of the next year (`oneYearAfter`); the act's entry-into-force date
  is a parameter (not read here).
* Judgments ("manifesto interesse público", "competência técnica", authorisations, "avaliação positiva") are `Bool`.
* 23 n.º 4 refers to the regional pay-reduction rules of the PAEF: these are a caller-supplied function.
* 34 n.º 6: the period is first counted in months (day clamped to month length) and then extended by absence days.
* 36-A n.º 4: read as the lowest encarregado position paying more than the current assistant position; if none does,
  the current pay is kept ("se esta for mais favorável").
* 39 n.º 1: a private activity is barred when it may affect impartiality/independence (`Bool`); n.º 2-3 are the only
  exceptions for other public functions.
* 46 n.º 1 a): the formula «15 x 14 SMNR (...)/mês/número de deputados» is read as 15 SMNR per month for 14 months
  per deputy (`art46_annualBudget`). The literal division by the number of deputies (`art46_annualBudget_divided`)
  coincides only for one deputy (`art46_readings_differ`). Noted as a drafting obscurity, not a finding.
* 47 n.º 3 is limited by its own text to the VIII Legislature; it is kept as a `Bool` input (no date asserted).

## Findings
None.

## Notes (not findings)
* 36 n.º 3 excepts «o posicionamento decorrente do disposto no n.º 2 do artigo 59.º», but 59 n.º 2 leads only into
  the base category of consultor parlamentar (`art59n2_never_tecnico_coordenador`); the transition into the
  técnico de apoio parlamentar career is 59 n.º 3. The exception is dead as written; 59 n.º 3 still governs the
  transition as a special rule, so no rule changes.
* 40 n.º 3 states no experience requirement; under the reading that it only waives the degree, the experience of n.º 1
  (functions requiring a licenciatura) would be hard to meet for non-graduates. Both readings are encoded
  (`art40_readings_differ`).
* 15 n.º 6 gives the outside members of n.º 5 the attendance fee on top of the 50 %; from 8 meetings in a month
  they earn more than the secretary-general's salary (`art15_outside_member_exceeds_sg`). Explicit choice of the text.
* 47 n.º 2 pays a "monthly" subsidy «em duodécimos»: harmless wording.
* Left out: 34-A n.º 1-3, 37 n.º 2, 5, 6, 41 n.º 2, 6, 7, 46 n.º 9-10, 49 n.º 2, 4 (competence and procedure only).
-/

namespace Law.Acts.DLR_16_2012_M.P007
open Law

/-! ## Helpers -/

/-- Same calendar day one year later ("prazo de um ano a contar de"). -/
def oneYearAfter (t : Date) : Date := ⟨t.y + 1, t.m, t.d⟩

/-- Add `k` months, clamping the day to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 15 — Administrative Council -/

/-- Source: DLR 16/2012/M [decreto] art. 15 n.º 1 (vigor 1900-01-01). A vote passes with a majority; on a tie the
president (the secretary-general) has the casting vote. -/
def art15_passes (votesFor votesAgainst : Nat) (presidentVotedFor : Bool) : Bool :=
  votesFor > votesAgainst || (votesFor == votesAgainst && presidentVotedFor)

/-- Source: DLR 16/2012/M [decreto] art. 15 n.º 3 (vigor 1900-01-01). An extraordinary meeting is validly convened by
the president, on his initiative or at the request of two members, with at least 24 hours' notice and the agenda. -/
def art15_extraordinaryValid (presidentInitiative : Bool) (requestingMembers noticeHours : Nat)
    (agendaGiven : Bool) : Bool :=
  (presidentInitiative || requestingMembers ≥ 2) && noticeHours ≥ 24 && agendaGiven

/-- Source: DLR 16/2012/M [decreto] art. 15 n.º 4 (vigor 1900-01-01). Quorum: two members present, one of them the
secretary-general or his substitute. -/
def art15_quorum (present : Nat) (sgOrSubstitutePresent : Bool) : Bool :=
  present ≥ 2 && sgOrSubstitutePresent

/-- Source: DLR 16/2012/M [decreto] art. 15 n.º 5-6 (vigor 1900-01-01). Monthly pay of a council member, times 15:
outside appointees get 50 % of the SG's gross salary; inherent/internal members and outside appointees get 1/15 of it
per meeting day attended. -/
def art15_payX15 (sgSalary : Cents) (outsideAppointee internalMember : Bool) (meetingsAttended : Nat) : Int :=
  (if outsideAppointee then 15 * sgSalary / 2 else 0) +
  (if outsideAppointee || internalMember then sgSalary * meetingsAttended else 0)

theorem art15_tie_needs_president (n : Nat) : art15_passes n n false = false := by
  simp [art15_passes]

/-- Outside members attending 8 or more meetings in a month earn more than the SG's salary. -/
theorem art15_outside_member_exceeds_sg (s : Int) (k : Nat) (hs : 0 < s) (hk : 8 ≤ k) :
    art15_payX15 (2 * s) true false k > 15 * (2 * s) := by
  simp only [Cents] at *
  simp only [art15_payX15, if_true, Bool.true_or]
  have h1 : 15 * (2 * s) / 2 = 15 * s := by omega
  rw [h1]
  have h := Int.mul_nonneg (show 0 ≤ 2 * s by omega) (show (0 : Int) ≤ (k : Int) - 8 by omega)
  rw [Int.mul_sub] at h
  omega

/-! ## Art. 23 — Request of the pecuniary rights -/

/-- Source: DLR 16/2012/M [decreto] art. 23 n.º 1-2 (vigor 1900-01-01). Request in time: within one year of the
consolidation of the right, or, for rights consolidated before entry into force, within one year of entry into force
(on pain of lapse). -/
def art23_requestInTime (entryIntoForce consolidation request : Date) : Bool :=
  if consolidation < entryIntoForce then decide (request ≤ oneYearAfter entryIntoForce)
  else decide (request ≤ oneYearAfter consolidation)

/-- Source: DLR 16/2012/M [decreto] art. 23 n.º 3-4 (vigor 1900-01-01). Yearly retroactive payment: capped by what the
beneficiary would earn in functions during the period, then subject to the PAEF reductions (`reduce`). -/
def art23_retroactivePayment (claimed wouldEarn : Cents) (duringPAEF : Bool) (reduce : Cents → Cents) : Cents :=
  let capped := min claimed wouldEarn
  if duringPAEF then reduce capped else capped

theorem art23_cap (c w : Cents) (r : Cents → Cents) :
    art23_retroactivePayment c w false r ≤ w := by
  simp only [Cents] at *
  simp [art23_retroactivePayment]; omega

/-! ## Art. 34 and 34-A — Probation -/

/-- Source: DLR 16/2012/M [decreto] art. 34 n.º 4 (vigor 1900-01-01). Conditions for dispensation: proposal of the
supervisor, request, at least 3 years of matching functions in the Assembly, evaluation not below "Bom". -/
def art34_dispensable (supervisorProposal request : Bool) (yearsMatchingFunctions : Nat) (evalAtLeastBom : Bool) :
    Bool :=
  supervisorProposal && request && yearsMatchingFunctions ≥ 3 && evalAtLeastBom

/-- Source: DLR 16/2012/M [decreto] art. 34 n.º 3-4 (vigor 1900-01-01). Months of probation: 18, or the
non-dispensable first 6 when dispensed. -/
def art34_months (dispensed : Bool) : Nat := if dispensed then 6 else 18

/-- Source: DLR 16/2012/M [decreto] art. 34 n.º 6 (vigor 1900-01-01). End of probation: counted from the contractual
start, extended by days of absence (even justified) and leave. -/
def art34_end (start : Date) (dispensed : Bool) (absenceDays : Nat) : Date :=
  (addMonths start (art34_months dispensed)).addDays absenceDays

/-- Source: DLR 16/2012/M [decreto] art. 34-A n.º 4 (vigor 1900-01-01). Success: score on the 0-20 scale not below 15. -/
def art34A_success (score : Nat) : Bool := score ≤ 20 && score ≥ 15

theorem art34_dispensation_saves_at_most_12 (d : Bool) : 6 ≤ art34_months d ∧ art34_months d ≤ 18 := by
  cases d <;> decide

example : art34_end ⟨2024, 1, 15⟩ false 10 = ⟨2025, 7, 25⟩ := by decide +kernel

/-! ## Art. 35, 36, 36-A — Careers -/

inductive Category
  | consultor | consultorPrincipal | tecnicoApoio | tecnicoApoioCoordenador | assistenteOperacional
  | encarregadoOperacional
  deriving DecidableEq, Repr

/-- Source: DLR 16/2012/M [decreto] art. 35 n.º 2 (vigor 1900-01-01). Number of pay positions: consultor 10,
principal 4. Also art. 36 n.º 2 (técnico 9, coordenador 4) and art. 36-A n.º 2 (assistente 8, encarregado 3). -/
def positions : Category → Nat
  | .consultor => 10 | .consultorPrincipal => 4 | .tecnicoApoio => 9 | .tecnicoApoioCoordenador => 4
  | .assistenteOperacional => 8 | .encarregadoOperacional => 3

/-- Source: DLR 16/2012/M [decreto] art. 35 n.º 4 (vigor 1900-01-01). May apply to consultor parlamentar principal:
consultores at the 4th position or above meeting the legal requirements for a position change. -/
def art35_eligible (position : Nat) (meetsPositionChangeRequirements : Bool) : Bool :=
  4 ≤ position && position ≤ positions .consultor && meetsPositionChangeRequirements

/-- Source: DLR 16/2012/M [decreto] art. 35 n.º 5 (vigor 1900-01-01). A consultor at the 10th position who ascends is
placed at the 2nd position of principal; other placements are left to the general law (`none`). -/
def art35_placement (position : Nat) : Option Nat := if position = 10 then some 2 else none

/-- Source: DLR 16/2012/M [decreto] art. 36 n.º 4 (vigor 1900-01-01). May apply to coordenador: técnicos at the 6th
position or above with positive evaluation in the Assembly in the previous 10 years. -/
def art36_eligible (position : Nat) (positiveEvalLast10Years : Bool) : Bool :=
  6 ≤ position && position ≤ positions .tecnicoApoio && positiveEvalLast10Years

/-- Source: DLR 16/2012/M [decreto] art. 36-A n.º 3 (vigor 1900-01-01). Encarregado: five-year renewable commission,
chosen among assistentes with positive evaluation in the Assembly in the last five years. -/
def art36A_commissionYears : Nat := 5

/-- Source: DLR 16/2012/M [decreto] art. 36-A n.º 3 (vigor 1900-01-01). Eligibility for the encarregado commission. -/
def art36A_eligible (isAssistente positiveEvalLast5Years : Bool) : Bool := isAssistente && positiveEvalLast5Years

/-- Source: DLR 16/2012/M [decreto] art. 36-A n.º 4 (vigor 1900-01-01). Encarregado pay: the lowest encarregado position
paying more than the current assistente position, if any (more favourable); otherwise the current pay. -/
def art36A_pay (current : Cents) (encPay : Nat → Cents) : Cents :=
  match [1, 2, 3].find? (fun p => decide (encPay p > current)) with
  | some p => encPay p
  | none => current

theorem art36A_pay_ge_current (c : Int) (e : Nat → Int) : art36A_pay c e ≥ c := by
  cases h : List.find? (fun p => decide (e p > c)) [1, 2, 3] with
  | some p =>
    have hp := List.find?_some h
    simp only [decide_eq_true_eq] at hp
    simp only [art36A_pay, h]
    exact Int.le_of_lt hp
  | none => simp only [art36A_pay, h]; exact Int.le_refl c

theorem art35_eligible_range : ((List.range 11).filter (fun p => art35_eligible p true)).length = 7 := by decide

theorem art35_placement_valid : ∀ p x, art35_placement p = some x → x ≤ positions .consultorPrincipal := by
  intro p x h; unfold art35_placement at h; split at h <;> simp_all [positions] <;> omega

/-! ## Art. 37 — Supplementary pay -/

/-- Source: DLR 16/2012/M [decreto] art. 37 n.º 3 (vigor 1900-01-01). Twelve times the supplement ((35 % Rb) x 14)/12,
in 10⁻⁵ cent. -/
def art37_supplementX12 (rb : Cents) : Int := scaled rb 35000 * 14

/-- Source: DLR 16/2012/M [decreto] art. 37 n.º 4 (vigor 1900-01-01). Overtime and night allowances are not paid
on top of the supplement. -/
def art37_overtimePayable (hasSupplement : Bool) (overtime : Cents) : Cents :=
  if hasSupplement then 0 else overtime

/-- The supplement is between 40 % and 41 % of base pay (exactly 40,83(3) %). -/
theorem art37_between_40_and_41 (rb : Cents) (h : 0 < rb) :
    12 * scaled rb 40000 < art37_supplementX12 rb ∧ art37_supplementX12 rb < 12 * scaled rb 41000 := by
  simp only [Cents] at *
  unfold art37_supplementX12 scaled; omega

/-! ## Art. 39 — Exclusivity and accumulation -/

inductive PaidCase | inerencia | representacao | docenciaInvestigacao | conferencias
  deriving DecidableEq, Repr

structure OtherActivity where
  isPublic : Bool
  remunerated : Bool
  mayAffectIndependence : Bool
  manifestPublicInterest : Bool
  authorizedByTopManager : Bool   -- n.º 2, reasoned dispatch
  authorizedByPresident : Bool    -- n.º 3
  paidCase : Option PaidCase
  fullWeeklyHoursKept : Bool
  overlapMinutes : Nat
  mainScheduleMinutes : Nat

/-- Source: DLR 16/2012/M [decreto] art. 39 n.º 1-3 (vigor 1900-01-01). Whether the other activity may be held:
private ones only if they cannot affect independence; unpaid public ones with public interest and the top manager's
authorisation; paid public ones only in cases a)-d) with the President's authorisation, teaching overlapping the main
schedule by at most one third. -/
def art39_allowed (a : OtherActivity) : Bool :=
  if !a.isPublic then !a.mayAffectIndependence
  else if !a.remunerated then a.manifestPublicInterest && a.authorizedByTopManager
  else a.manifestPublicInterest && a.authorizedByPresident &&
    match a.paidCase with
    | none => false
    | some .docenciaInvestigacao => a.fullWeeklyHoursKept && 3 * a.overlapMinutes ≤ a.mainScheduleMinutes
    | some _ => true

theorem art39_paid_outside_cases (a : OtherActivity) (h1 : a.isPublic = true) (h2 : a.remunerated = true)
    (h3 : a.paidCase = none) : art39_allowed a = false := by
  simp [art39_allowed, h1, h2, h3]

/-! ## Art. 40 — Intermediate management -/

/-- Source: DLR 16/2012/M [decreto] art. 40 n.º 1 (vigor 1900-01-01). Years of experience: 6 for 1st degree, 4 for 2nd. -/
def art40_yearsRequired (degree : Nat) : Nat := if degree = 1 then 6 else 4

structure Candidate where
  openEndedPublicWorker : Bool
  licenciado : Bool
  competent : Bool
  yearsInDegreeFunctions : Nat
  tecnicoApoioParlamentar : Bool

/-- Source: DLR 16/2012/M [decreto] art. 40 n.º 1 (vigor 1900-01-01). General route. -/
def art40_generalRoute (degree : Nat) (c : Candidate) : Bool :=
  c.openEndedPublicWorker && c.licenciado && c.competent && c.yearsInDegreeFunctions ≥ art40_yearsRequired degree

/-- Source: DLR 16/2012/M [decreto] art. 40 n.º 3 (vigor 1900-01-01). Reading A: técnicos de apoio parlamentar form an
autonomous pool (no degree, no experience stated). -/
def art40_eligibleA (degree : Nat) (c : Candidate) : Bool :=
  art40_generalRoute degree c || c.tecnicoApoioParlamentar

/-- Source: DLR 16/2012/M [decreto] art. 40 n.º 3 (vigor 1900-01-01). Reading B: only the degree is waived. -/
def art40_eligibleB (degree : Nat) (c : Candidate) : Bool :=
  art40_generalRoute degree c ||
  (c.tecnicoApoioParlamentar && c.openEndedPublicWorker && c.competent &&
    c.yearsInDegreeFunctions ≥ art40_yearsRequired degree)

theorem art40_readings_differ :
    ∃ c, art40_eligibleA 1 c = true ∧ art40_eligibleB 1 c = false :=
  ⟨⟨true, false, true, 0, true⟩, by decide, by decide⟩

/-! ## Art. 41 — Commissions -/

/-- Source: DLR 16/2012/M [decreto] art. 41 n.º 1, 3 (vigor 1900-01-01). Commission length in years: 3 (renewable),
or 1 for a first appointment by choice in services created by the act. -/
def art41_commissionYears (firstAppointmentByChoice : Bool) : Nat := if firstAppointmentByChoice then 1 else 3

/-- Source: DLR 16/2012/M [decreto] art. 41 n.º 4 (vigor 1900-01-01). The competition opens no later than 120 days
before the end of the one-year commission. -/
def art41_competitionInTime (opening commissionEnd : Date) : Bool :=
  opening.toDays + 120 ≤ commissionEnd.toDays

/-- Source: DLR 16/2012/M [decreto] art. 41 n.º 5 (vigor 1900-01-01). The appointee wins a tie (preference). -/
def art41_appointeeWins (appointeeScore rivalScore : Nat) : Bool := appointeeScore ≥ rivalScore

/-- Source: DLR 16/2012/M [decreto] art. 41 n.º 5 (vigor 1900-01-01). The commission is extended until the competition
is decided. -/
def art41_effectiveEnd (commissionEnd : Date) (decision : Option Date) : Date :=
  match decision with
  | some d => if commissionEnd < d then d else commissionEnd
  | none => commissionEnd

example : art41_competitionInTime ⟨2013, 5, 3⟩ ⟨2013, 9, 1⟩ = true := by decide
example : art41_competitionInTime ⟨2013, 5, 5⟩ ⟨2013, 9, 1⟩ = false := by decide

/-! ## Art. 46 — Parliamentary groups' offices -/

/-- Source: DLR 16/2012/M [decreto] art. 46 n.º 1 a) (vigor 1900-01-01). Annual staff budget: 15 x 14 SMNR per deputy
(reading: 15 SMNR a month, 14 months, per deputy). -/
def art46_annualBudget (smnr : Cents) (deputies : Nat) : Cents := 15 * 14 * smnr * deputies

/-- Source: DLR 16/2012/M [decreto] art. 46 n.º 1 a) (vigor 1900-01-01). Literal reading dividing by the number of
deputies. -/
def art46_annualBudget_divided (smnr : Cents) (deputies : Nat) : Cents := 15 * 14 * smnr / deputies

/-- Source: DLR 16/2012/M [decreto] art. 46 n.º 2 (vigor 1900-01-01). The staff table may not exceed the budget. -/
def art46_tableAdmissible (tableCost budget : Cents) : Bool := tableCost ≤ budget

/-- Source: DLR 16/2012/M [decreto] art. 46 n.º 3 (vigor 1900-01-01). Auxiliary secretaries: 85 % of secretaries' pay
(in 10⁻⁵ cent). -/
def art46_auxSecretaryPay (secretaryPay : Cents) : Int := scaled secretaryPay 85000

/-- Source: DLR 16/2012/M [decreto] art. 46 n.º 5-6 (vigor 1900-01-01). Indemnity rate: 8 % per complete year,
capped at 80 %. -/
def art46_indemnityRate (completeYears : Nat) : Rate := min (8000 * (completeYears : Int)) 80000

/-- Source: DLR 16/2012/M [decreto] art. 46 n.º 5-7 (vigor 1900-01-01). Monthly indemnity (10⁻⁵ cent): only after
certified cessation, suspended while receiving public pay; paid for as many months as served. -/
def art46_monthlyIndemnity (remuneration : Cents) (completeYears : Nat) (ceased receivingPublicPay : Bool) : Int :=
  if ceased && !receivingPublicPay then scaled remuneration (art46_indemnityRate completeYears) else 0

/-- Source: DLR 16/2012/M [decreto] art. 46 n.º 5 (vigor 1900-01-01). Number of monthly payments = months served. -/
def art46_indemnityMonths (monthsServed : Nat) : Nat := monthsServed

theorem art46_cap_from_10_years (y : Nat) (h : 10 ≤ y) : art46_indemnityRate y = 80000 := by
  unfold art46_indemnityRate; simp only [Rate]; omega

theorem art46_readings_differ (s : Int) (hs : 0 < s) (d : Nat) (hd : 2 ≤ d) :
    art46_annualBudget s d ≠ art46_annualBudget_divided s d := by
  simp only [Cents] at *
  unfold art46_annualBudget art46_annualBudget_divided
  have hA : 0 < 15 * 14 * s := by omega
  generalize 15 * 14 * s = A at *
  have h1 : A / (d : Int) ≤ A := Int.ediv_le_self _ (by omega)
  have h := Int.mul_nonneg (show 0 ≤ A by omega) (show (0 : Int) ≤ (d : Int) - 2 by omega)
  rw [Int.mul_sub] at h
  omega

/-! ## Art. 47 — Subsidy to parties -/

/-- Source: DLR 16/2012/M [decreto] art. 47 n.º 1 a) (vigor 1900-01-01). Monthly subsidy times 3: 2/3 SMNR per deputy
plus 1 SMNR x number of deputies. -/
def art47_monthlyX3 (smnr : Cents) (deputies : Nat) : Int := 2 * smnr * deputies + 3 * smnr * deputies

/-- Source: DLR 16/2012/M [decreto] art. 47 n.º 3 (vigor 1900-01-01). Within the VIII Legislature the subsidy acquired
on 31 December 2004 is kept if the new formula gives less (times 3). -/
def art47_paidX3 (smnr : Cents) (deputies : Nat) (withinVIIILegislature : Bool) (acquired2004 : Cents) : Int :=
  if withinVIIILegislature then max (art47_monthlyX3 smnr deputies) (3 * acquired2004)
  else art47_monthlyX3 smnr deputies

theorem art47_five_thirds (s : Cents) (d : Nat) : art47_monthlyX3 s d = 5 * s * d := by
  unfold art47_monthlyX3; simp only [Int.mul_assoc]; omega

/-! ## Art. 49 — Budget -/

/-- Source: DLR 16/2012/M [decreto] art. 49 n.º 1 (vigor 1900-01-01). Project deadline: 31 October of the preceding
year. -/
def art49_projectDeadline (budgetYear : Nat) : Date := ⟨budgetYear - 1, 10, 31⟩

/-- Source: DLR 16/2012/M [decreto] art. 49 n.º 3 (vigor 1900-01-01). Plenary approval deadline: 30 November of the
preceding year. -/
def art49_approvalDeadline (budgetYear : Nat) : Date := ⟨budgetYear - 1, 11, 30⟩

theorem art49_order (y : Nat) : art49_projectDeadline y < art49_approvalDeadline y := by
  show Date.key _ < Date.key _
  simp [art49_projectDeadline, art49_approvalDeadline, Date.key]

example : (art49_projectDeadline 2025).addDays 30 = art49_approvalDeadline 2025 := by decide +kernel

/-! ## Art. 59 — Transitions -/

inductive OldCareer
  | tecnicoSuperiorParlamentar | tecnicaParlamentar | adjuntoParlamentar | administrativoParlamentar | tesoureiro
  | economoParlamentar | auxiliar | operaria | encarregadoPessoalAuxiliar
  deriving DecidableEq, Repr

/-- Source: DLR 16/2012/M [decreto] art. 59 n.º 1, 3, 4, 5 (vigor 1900-01-01). Automatic transitions (career or
category); the carreira técnica parlamentar has none (only the competition of n.º 2). -/
def art59_transition : OldCareer → Option Category
  | .tecnicoSuperiorParlamentar => some .consultor
  | .tecnicaParlamentar => none
  | .adjuntoParlamentar | .administrativoParlamentar | .tesoureiro | .economoParlamentar => some .tecnicoApoio
  | .auxiliar | .operaria => some .assistenteOperacional
  | .encarregadoPessoalAuxiliar => some .encarregadoOperacional

/-- Source: DLR 16/2012/M [decreto] art. 59 n.º 2 (vigor 1900-01-01). The special competition for the carreira técnica
parlamentar leads to the base category of consultor parlamentar. -/
def art59n2_target : Category := .consultor

/-- Source: DLR 16/2012/M [decreto] art. 59 n.º 2 (vigor 1900-01-01). The competition opens within one year of entry
into force; placement not below the current position. -/
def art59n2_valid (entryIntoForce opening : Date) (currentPosition newPosition : Nat) : Bool :=
  decide (opening ≤ oneYearAfter entryIntoForce) && newPosition ≥ currentPosition

theorem art59n2_never_tecnico_coordenador : art59n2_target ≠ .tecnicoApoioCoordenador := by decide

theorem art59_no_transition_to_upper_categories (o : OldCareer) :
    art59_transition o ≠ some .consultorPrincipal ∧ art59_transition o ≠ some .tecnicoApoioCoordenador := by
  cases o <;> decide

end Law.Acts.DLR_16_2012_M.P007
