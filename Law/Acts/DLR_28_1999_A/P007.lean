import Law.Common

/-!
# DLR 28/1999/A — Azores Regional Health Service (SRS) statute, batch 007

## Articles formalized ([corpo])
22 (SRS staff: urgent fixed-term hires of 6 months, renewable, 2-year ceiling; at most one third of the unit's
staff), 24 (incentive schemes: remunerative incentives at most 5 years per grant, renewable),
26 (unpaid leave: 10-year ceiling, early termination when its grounds cease, renewals up to the ceiling),
28 (who bears the charges; exemptions of n.º 2; 1,5 × IAS income tests; user charges (taxas moderadoras) only in
hospital urgency services, waived on referral or admission), 31 (automatic rescission of agreements with
subsystems / insurers unpaid 180 days after the due date), 47 (municipal health delegates: 3-year
commission renewable for equal periods), 48 (regional public-health coordinator: 3-year commission; preferred pool),
48-A (coordinator's deadlines: annual report by 15 March, opinion on next year's plan by 30 November),
54 (transitional: non-conforming contracts stay in force until 180 days after entry into force).

## Modelling choices and readings
* Durations in months (art. 22, 24, 26, 47, 48); "seis meses" = 6, "dois anos" = 24, "cinco anos" = 60,
  "10 anos" = 120, "três anos" = 36. Day periods (art. 31, 54) use `Date.addDays`.
* Art. 22 n.º 2 "renovável por igual período, até ao máximo de dois anos": main reading = successive 6-month
  renewals up to 24 months (`urgentHire_maxRenewals` = 3). The literal singular reading (one renewal only) caps
  at 12 months and leaves the two-year ceiling without effect; `art22_readings_differ` shows where they part.
  Recorded as a note (drafting ambiguity), not as a finding.
* Art. 22 n.º 3: the count of fixed-term contracts (including the one proposed) must satisfy
  `3 × count ≤ staff`, staff measured at the date of the proposal (input).
* Art. 26: the leave ends at the earlier of the granted term and the month its grounds cease (input; `none` =
  grounds persist). Renewals: the cumulative total must stay ≤ 120 months.
* Art. 28 n.º 2 j): "rendimento médio mensal, dividido pelo número de pessoas a quem cabe a direção do agregado"
  is encoded exactly as `income ≤ 1,5 × IAS × heads` (`2·income ≤ 3·IAS·heads`); dependants do not enter the test
  (`art28j_independent_of_dependants`). IAS is a parameter. k): unemployment benefit ≤ 1,5 IAS plus a Bool "cannot
  prove insufficiency for a transitory reason". The membership facts of a)–i), l)–n) are Bool inputs.
* Art. 28 n.º 4–5: the user charge is due only in hospital urgency attendance, with no prior referral by the listed
  entities, no admission to inpatient care via the urgency service, and no n.º 2 exemption ("Sem prejuízo do
  disposto no n.º 2"). Referral by any of the five listed bodies is a single Bool.
* Art. 31 n.º 5: rescission happens on the first day after `due + 180 days` with the payment still outstanding.
* Art. 47 / 48: commission end = start + 36 × (1 + renewals) months; renewals unbounded ("renovável por iguais
  períodos"). Art. 48 n.º 2 "preferencialmente": the pool is a preference, not an eligibility bar; we encode the
  preferred pool and prove that a candidate outside it is still appointable.
* Art. 48-A b): the annual report's year is the year of the deadline (input); c): opinion due by 30 November of
  year Y on the plan for Y + 1.
* Art. 54 "até 180 dias após a sua entrada em vigor": "sua" read as the diploma's entry into force (the DB vigor is
  a placeholder, so the date is a parameter); the contracts' own entry into force would make the rule circular.

## Findings
None.

## Left out
Art. 22 n.º 1, 24 n.º 1–2, 4, 26 n.º 3–4, 28 n.º 1, 3, 31 n.º 1–4, 6, 47 n.º 1, 4, 48 n.º 1, 5, 48-A a), d)–f): competence and
organisational rules with no decidable condition (kept in the definitions' scope as inputs where relevant).
-/

namespace Law.Acts.DLR_28_1999_A.P007

open Law

/-! ## Art. 22 — urgent fixed-term hires -/

/-- Source: DLR 28/1999/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Each urgent-need hire period: six months. -/
def urgentHirePeriodMonths : Nat := 6

/-- Source: DLR 28/1999/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Overall ceiling of an urgent-need hire: two years. -/
def urgentHireCeilingMonths : Nat := 24

/-- Source: DLR 28/1999/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Total months after `renewals` renewals by equal period. -/
def urgentHireTotal (renewals : Nat) : Nat := urgentHirePeriodMonths * (1 + renewals)

/-- Source: DLR 28/1999/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Main reading: successive renewals allowed while the total stays within two years. -/
def urgentHireRenewalOk (renewals : Nat) : Bool := urgentHireTotal renewals ≤ urgentHireCeilingMonths

/-- Source: DLR 28/1999/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Literal singular reading: at most one renewal ("por igual período"). -/
def urgentHireRenewalOkSingle (renewals : Nat) : Bool :=
  renewals ≤ 1 && urgentHireTotal renewals ≤ urgentHireCeilingMonths

/-- Source: DLR 28/1999/A [corpo] art. 22 n.º 3 (vigor 1900-01-01). Fixed-term contracts under n.º 2 may not exceed one third of the unit's staff at the date of the proposal. -/
def fixedTermQuotaOk (contracts staffAtProposal : Nat) : Bool := 3 * contracts ≤ staffAtProposal

/-- Source: DLR 28/1999/A [corpo] art. 22 n.º 2 (vigor 1900-01-01). Hire authorised: urgent need, secretary's authorisation, renewal ceiling and the n.º 3 quota. -/
def urgentHireAllowed (urgentNeed authorisedBySecretary : Bool) (renewals contracts staff : Nat) : Bool :=
  urgentNeed && authorisedBySecretary && urgentHireRenewalOk renewals && fixedTermQuotaOk contracts staff

/-- Under the main reading at most 3 renewals fit (4 periods = 24 months). -/
theorem urgentHire_maxRenewals (r : Nat) : urgentHireRenewalOk r = true ↔ r ≤ 3 := by
  simp [urgentHireRenewalOk, urgentHireTotal, urgentHirePeriodMonths, urgentHireCeilingMonths]
  omega

/-- The two readings of n.º 2 part exactly at 2 and 3 renewals (18 and 24 months); under the singular reading
the two-year ceiling never binds. -/
theorem art22_readings_differ (r : Nat) :
    (urgentHireRenewalOk r = true ∧ urgentHireRenewalOkSingle r = false) ↔ (r = 2 ∨ r = 3) := by
  simp [urgentHireRenewalOk, urgentHireRenewalOkSingle, urgentHireTotal, urgentHirePeriodMonths,
    urgentHireCeilingMonths]
  omega

theorem art22_single_ceiling_dead (r : Nat) (h : r ≤ 1) : urgentHireTotal r ≤ 12 := by
  simp [urgentHireTotal, urgentHirePeriodMonths]; omega

/-- A unit with fewer than 3 staff can hire no one under n.º 2. -/
theorem fixedTermQuota_small_unit (s : Nat) (h : s < 3) : fixedTermQuotaOk 1 s = false := by
  simp [fixedTermQuotaOk]; omega

/-! ## Art. 24 — incentives -/

/-- Source: DLR 28/1999/A [corpo] art. 24 n.º 3 (vigor 1900-01-01). A remunerative incentive lasts at most five years per grant (renewal allowed); non-remunerative ones have no ceiling here. -/
def incentiveDurationOk (remunerative : Bool) (months : Nat) : Bool :=
  !remunerative || months ≤ 60

/-! ## Art. 26 — unpaid leave -/

/-- Source: DLR 28/1999/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). Maximum duration of unpaid leave: 10 years. -/
def unpaidLeaveCeilingMonths : Nat := 120

/-- Source: DLR 28/1999/A [corpo] art. 26 n.º 2 (vigor 1900-01-01). A grant or renewal is valid if the cumulative leave stays within 10 years. -/
def unpaidLeaveGrantOk (alreadyUsed requested : Nat) : Bool :=
  alreadyUsed + requested ≤ unpaidLeaveCeilingMonths

/-- Source: DLR 28/1999/A [corpo] art. 26 n.º 1 (vigor 1900-01-01). Effective end (months from start): the granted term, cut short when the grounds cease, never beyond 10 years. -/
def unpaidLeaveEnd (granted : Nat) (groundsCease : Option Nat) : Nat :=
  let t := min granted unpaidLeaveCeilingMonths
  match groundsCease with
  | none => t
  | some c => min t c

theorem unpaidLeaveEnd_le_ceiling (g : Nat) (c : Option Nat) : unpaidLeaveEnd g c ≤ 120 := by
  cases c <;> simp [unpaidLeaveEnd, unpaidLeaveCeilingMonths] <;> omega

theorem unpaidLeaveEnd_grounds (g c : Nat) : unpaidLeaveEnd g (some c) ≤ c := by
  simp [unpaidLeaveEnd]; omega

/-! ## Art. 28 — charges and exemptions -/

/-- Situations of art. 28 n.º 2 established as facts (inputs). -/
structure UserSituation where
  pregnantOrParturient : Bool        -- a)
  transplanted : Bool                -- b)
  disabilityPct : Nat                -- c) degree of incapacity, %
  bloodDonor : Bool                  -- d)
  livingDonor : Bool                 -- e)
  minor : Bool                       -- f)
  childProtectionProcess : Bool      -- g)
  tutelaryMeasure : Bool             -- h)
  courtPlacement : Bool              -- i)
  householdMonthlyIncome : Cents     -- j)
  householdHeads : Nat               -- j) persons heading the household
  unemployedRegistered : Bool        -- k)
  unemploymentBenefit : Cents        -- k)
  cannotProveTransitory : Bool       -- k)
  firefighter : Bool                 -- l)
  firefighterAssocExecutive : Bool   -- m)
  militaryPermanentlyDisabled : Bool -- n)
  dependantOfExempt : Bool           -- j)/k) dependant (or spouse, k) of an exempt user

/-- Source: DLR 28/1999/A [corpo] art. 28 n.º 2 j) (vigor 2023-01-01). Economic insufficiency: monthly income divided by the household heads ≤ 1,5 × IAS. -/
def economicInsufficiency (ias income : Cents) (heads : Nat) : Bool :=
  heads > 0 && 2 * income ≤ 3 * ias * heads

/-- Source: DLR 28/1999/A [corpo] art. 28 n.º 2 k) (vigor 2023-01-01). Registered unemployed with benefit ≤ 1,5 IAS who transitorily cannot prove insufficiency. -/
def unemployedExempt (ias : Cents) (s : UserSituation) : Bool :=
  s.unemployedRegistered && 2 * s.unemploymentBenefit ≤ 3 * ias && s.cannotProveTransitory

/-- Source: DLR 28/1999/A [corpo] art. 28 n.º 2 (vigor 2023-01-01). Exemption from payment of charges (alíneas a) to n)). -/
def exemptFromCharges (ias : Cents) (s : UserSituation) : Bool :=
  s.pregnantOrParturient || s.transplanted || s.disabilityPct ≥ 60 || s.bloodDonor || s.livingDonor ||
  s.minor || s.childProtectionProcess || s.tutelaryMeasure || s.courtPlacement ||
  economicInsufficiency ias s.householdMonthlyIncome s.householdHeads || unemployedExempt ias s ||
  s.dependantOfExempt || s.firefighter || s.firefighterAssocExecutive || s.militaryPermanentlyDisabled

/-- Source: DLR 28/1999/A [corpo] art. 28 n.º 4 (vigor 2023-01-01). Taxa moderadora due only in hospital urgency attendance, subject to n.º 2 and n.º 5. -/
def userChargeDue (ias : Cents) (s : UserSituation) (hospitalUrgency priorReferral admittedViaUrgency : Bool) :
    Bool :=
  hospitalUrgency && !priorReferral && !admittedViaUrgency && !exemptFromCharges ias s

/-- Source: DLR 28/1999/A [corpo] art. 28 n.º 1 (vigor 2023-01-01). Who answers for charges besides the Region (alíneas a)–e)). -/
inductive ChargeBearer
  | userOrBeneficiaryShare | subsystem | legallyOrContractuallyBound | privateRoomGuarantor | infringer
  deriving DecidableEq, Repr

/-- The j) test ignores the number of dependants: only income and heads matter. -/
theorem art28j_independent_of_dependants (ias i : Cents) (h : Nat) (s₁ s₂ : UserSituation)
    (h₁ : s₁.householdMonthlyIncome = i) (h₂ : s₂.householdMonthlyIncome = i)
    (e₁ : s₁.householdHeads = h) (e₂ : s₂.householdHeads = h) :
    economicInsufficiency ias s₁.householdMonthlyIncome s₁.householdHeads =
    economicInsufficiency ias s₂.householdMonthlyIncome s₂.householdHeads := by
  rw [h₁, h₂, e₁, e₂]

/-- The income test is monotone: lower income never loses the exemption. -/
theorem economicInsufficiency_mono (ias i j : Cents) (h : Nat) (hij : j ≤ i)
    (hi : economicInsufficiency ias i h = true) : economicInsufficiency ias j h = true := by
  unfold economicInsufficiency at *
  simp only [Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨h0, h1⟩ := hi
  unfold Cents at *
  exact ⟨h0, Int.le_trans (by omega) h1⟩

/-- Outside hospital urgency no user charge is ever due. -/
theorem no_charge_outside_urgency (ias : Cents) (s : UserSituation) (r a : Bool) :
    userChargeDue ias s false r a = false := by
  simp [userChargeDue]

/-- An exempt user pays nothing even in urgency. -/
theorem exempt_never_pays (ias : Cents) (s : UserSituation) (u r a : Bool)
    (h : exemptFromCharges ias s = true) : userChargeDue ias s u r a = false := by
  simp [userChargeDue, h]

/-! ## Art. 31 — collection; rescission of unpaid agreements -/

/-- Source: DLR 28/1999/A [corpo] art. 31 n.º 5 (vigor 2007-01-01). An agreement with a subsystem / insurer is automatically rescinded once 180 days after the agreed due date pass with the payment outstanding. -/
def agreementRescinded (due today : Date) (paid : Bool) : Bool :=
  !paid && decide (today.toDays > due.toDays + 180)

/-- Rescission depends only on the payment and on the 180-day mark. -/
theorem rescission_iff (d t : Date) :
    agreementRescinded d t false = true ↔ t.toDays > d.toDays + 180 := by
  simp [agreementRescinded]

theorem rescission_example :
    agreementRescinded ⟨2024, 1, 31⟩ ⟨2024, 7, 30⟩ false = true ∧
    agreementRescinded ⟨2024, 1, 31⟩ ⟨2024, 7, 29⟩ false = false := by decide

/-! ## Art. 47 / 48 — health delegates and the regional coordinator -/

/-- Source: DLR 28/1999/A [corpo] art. 47 n.º 2 (vigor 2010-01-05). Municipal health delegate commission: three years, renewable for equal periods; end in months from start. -/
def delegateCommissionEnd (renewals : Nat) : Nat := 36 * (1 + renewals)

/-- Source: DLR 28/1999/A [corpo] art. 48 n.º 3 (vigor 2010-01-05). Regional public-health coordinator commission: three years, renewable for equal periods. -/
def coordinatorCommissionEnd (renewals : Nat) : Nat := 36 * (1 + renewals)

/-- Source: DLR 28/1999/A [corpo] art. 47 n.º 1 (vigor 2010-01-05). Delegate eligibility: a physician from the public-health career, or from another career with suitable profile (judgment input). -/
def delegateEligible (physician publicHealthCareer suitableProfile : Bool) : Bool :=
  physician && (publicHealthCareer || suitableProfile)

/-- Source: DLR 28/1999/A [corpo] art. 48 n.º 2 (vigor 2010-01-05). Preferred pool for the coordinator: public-health career physicians, or other physicians with ≥ 3 years as health delegate. -/
def coordinatorPreferred (physician publicHealthCareer : Bool) (yearsAsDelegate : Nat) : Bool :=
  physician && (publicHealthCareer || yearsAsDelegate ≥ 3)

/-- Source: DLR 28/1999/A [corpo] art. 48 n.º 2 (vigor 2010-01-05). Appointment needs a proposal by the regional health director and the member's despacho; the pool is only preferential. -/
def coordinatorAppointable (proposedByDirector despacho : Bool) : Bool := proposedByDirector && despacho

/-- "preferencialmente": a candidate outside the preferred pool remains appointable. -/
theorem coordinator_pool_not_bar :
    coordinatorPreferred true false 2 = false ∧ coordinatorAppointable true true = true := by decide

/-- Commissions always end on a multiple of 36 months, and the two articles give identical terms. -/
theorem commissions_aligned (r : Nat) :
    delegateCommissionEnd r = coordinatorCommissionEnd r ∧ delegateCommissionEnd r % 36 = 0 := by
  simp [delegateCommissionEnd, coordinatorCommissionEnd]

/-! ## Art. 48-A — coordinator's deadlines -/

/-- Source: DLR 28/1999/A [corpo] art. 48-A b) (vigor 2010-01-05). Annual epidemiological report due by 15 March. -/
def reportDeadline (year : Nat) : Date := ⟨year, 3, 15⟩

/-- Source: DLR 28/1999/A [corpo] art. 48-A c) (vigor 2010-01-05). Opinion on the plan for year `planYear` due by 30 November of the preceding year. -/
def planOpinionDeadline (planYear : Nat) : Date := ⟨planYear - 1, 11, 30⟩

/-- Source: DLR 28/1999/A [corpo] art. 48-A b) (vigor 2010-01-05). Report on time iff delivered on or before 15 March. -/
def reportOnTime (year : Nat) (delivered : Date) : Bool := decide (delivered ≤ reportDeadline year)

theorem planOpinion_before_planYear (y : Nat) (h : 1 ≤ y) :
    planOpinionDeadline y < (⟨y, 1, 1⟩ : Date) := by
  show (planOpinionDeadline y).key < (⟨y, 1, 1⟩ : Date).key
  simp [planOpinionDeadline, Date.key]; omega

/-! ## Art. 54 — transitional regime -/

/-- Source: DLR 28/1999/A [corpo] art. 54 (vigor 1900-01-01). A contract not conforming to art. 36 stays in force, under current conditions, until 180 days after the diploma's entry into force. -/
def nonConformingContractInForce (conformsArt36 : Bool) (diplomaInForce today : Date) : Bool :=
  conformsArt36 || decide (today.toDays ≤ diplomaInForce.toDays + 180)

theorem nonConforming_lapses (e t : Date) (h : t.toDays > e.toDays + 180) :
    nonConformingContractInForce false e t = false := by
  simp [nonConformingContractInForce]; omega

end Law.Acts.DLR_28_1999_A.P007
