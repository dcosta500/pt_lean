import Law.Common

/-!
# DLR 4/2024/M ("Programa de Renda Reduzida", Madeira), batch 007: concepts, allocation, lease, rent, termination

## Articles formalized
DLR 4/2024/M arts. 6 (concepts: household, young household, dependants, incapacity, RAB/RAL/RMML, TEA),
13 (grounds for rejection, 5-10 working-day hearing notice), 16 (allocation by score, reserve pool validity),
17 (waiver of allocation, 2-year bar on new registration), 18 (5-year lease, 2-year renewals, yearly documents),
19 (rent limits: general limit and 80 % of the reference rent), 20 (rent band 15 %-35 % of RMML),
23 (grounds for termination by the managing entity), 24 (waiver of the lease by non-use), 25 (abandoned movables
after 60 days), 32 n.º 7 (retention of personal data for 5 years after the contract ends).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Facts left to judgment (false declarations, "alterações
  significativas", "condições de habitabilidade", requirements of arts. 8 and 9) are named `Bool` inputs.
  The general rent limit and the reference-rent formula are set by the regulating portaria: parameters.
* "Meses"/"anos" are calendar months via a local `addMonths` (day clamped to the end of the target month);
  "há mais de"/"superior a" is strict.
* Art. 6 c): the one member allowed up to 37 is read as any one member of a household that contains a spouse or
  de facto partner of more than two years (the text says "um dos membros do agregado familiar").
* Art. 6 j): the itemised list in subparas. i)-iv) is "nomeadamente", so the fallback RAB is the sum of the given
  components minus the excluded meal allowance, family allowance and study grants.
* Art. 6 l)/p): RMML = RAL / 12 is kept exact by comparing `12 * rent` with the RAL (no division).
* Art. 20 n.º 5 lets a joint portaria change the 15 %/35 %: they are parameters with the statutory defaults.
* Art. 16: the DB text carries two paragraphs numbered 4: the original one (reserve list valid two years) and the
  amended one (reserve pool valid 6 months or until a new notice for the same municipality, whichever first). Read
  as a DB artefact of the amendment (vigor 2025-07-03); both are encoded and `art16_versions_differ` shows where
  they part. Not a finding. Art. 17 n.º 3 points to "n.º 4 do artigo anterior", which fits either version.
  Art. 16 n.º 5 / art. 10 n.º 5 keep validated candidacies active, so the pool's expiry does not drop them.

## Notes (not findings)
* Art. 19 vs art. 20: the rent must be at most min(general limit, 80 % of reference) and at least 15 % of the RMML.
  When 15 % of the RMML exceeds that cap there is no lawful rent (`art20_band_empty`). Whether this can happen
  depends on portaria values (limits, reference formula) and on the art. 8 income window (12-70 RMMG), none of
  which fix the cap; recorded as a note.
* Art. 24 n.º 2 b) cites art. 33 n.º 2 (read from the DB: utilities must inform the managing entity of contracts and
  consumption); consistent.

## Left out
Art. 6 a), d), g), h), i), m), n), o), q) are definitions without a decidable condition beyond what is modelled (or
turn on the portaria / INE data). Art. 32 n.os 1-6 and 8 are data-protection principles; only the n.º 7 retention
period is computed.
-/

namespace Law.Acts.DLR_4_2024_M.P007

open Law

/-- Calendar-month addition, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 6 — concepts -/

/-- Relation of a person to the candidate (art. 6 b)). -/
inductive Relation where
  | spouse
  | deFactoPartner (since : Date)
  | kin (degree : Nat)          -- parentes e afins, linha reta ou colateral
  | adoptedOrWard               -- adotados, tutelados, confiados por decisão
  | other
  deriving Repr

/-- Source: DLR 4/2024/M [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Who can be part of the household besides the
candidate: spouse, de facto partner for more than two years, kin/affines up to the 3rd degree, adopted, wards and
children entrusted by decision; all only if living in "economia comum". -/
def householdMemberOk (r : Relation) (economiaComum : Bool) (today : Date) : Bool :=
  economiaComum &&
  match r with
  | .spouse => true
  | .deFactoPartner since => decide (addMonths since 24 < today)
  | .kin g => decide (g ≤ 3)
  | .adoptedOrWard => true
  | .other => false

/-- Source: DLR 4/2024/M [corpo] art. 6 n.º 1 c) (vigor 1900-01-01). Young household: every member at most 35, or,
where there is a spouse/partner of more than two years, one member may be up to 37. `ages` lists every member. -/
def youngHousehold (ages : List Nat) (hasCouple : Bool) : Bool :=
  ages.all (· ≤ 35) ||
  (hasCouple && ages.all (· ≤ 37) && (ages.filter (· > 35)).length ≤ 1)

/-- Source: DLR 4/2024/M [corpo] art. 6 n.º 1 e) (vigor 1900-01-01). Dependant: non-emancipated minor in the
candidate's care, adult up to 25 studying in an official school, or person with certified incapacity. -/
def dependant (age : Nat) (emancipated inCare studyingOfficial certifiedIncapacity : Bool) : Bool :=
  (age < 18 && !emancipated && inCare) || (18 ≤ age && age ≤ 25 && studyingOfficial) || certifiedIncapacity

/-- Source: DLR 4/2024/M [corpo] art. 6 n.º 1 f) (vigor 1900-01-01). Person with incapacity: degree ≥ 60 %
(milli-percent). -/
def withIncapacity (degree : Rate) : Bool := decide (60000 ≤ degree)

/-- Gross income components for the art. 6 j) fallback. -/
structure IncomeItems where
  wages : Cents              -- including diuturnidades, overtime, bonuses, subsidies
  mealAllowance : Cents      -- excluded
  familyAllowance : Cents    -- excluded
  studyGrants : Cents        -- excluded
  pensions : Cents
  socialBenefits : Cents     -- unemployment, RSI, employment programmes
  otherDeclared : Cents

/-- Source: DLR 4/2024/M [corpo] art. 6 n.º 1 j) (vigor 1900-01-01). RAB: global income of the last validated IRS
return; if that is zero or there is no return, the sum of gross income less meal allowance, family allowance and
study grants. -/
def rab (irsGlobal : Option Cents) (it : IncomeItems) : Cents :=
  match irsGlobal with
  | some g => if g ≠ 0 then g else
      it.wages - it.mealAllowance - it.familyAllowance - it.studyGrants + it.pensions + it.socialBenefits
        + it.otherDeclared
  | none =>
      it.wages - it.mealAllowance - it.familyAllowance - it.studyGrants + it.pensions + it.socialBenefits
        + it.otherDeclared

/-- Source: DLR 4/2024/M [corpo] art. 6 n.º 1 k) (vigor 1900-01-01). RAL: RAB less IRS withholding and mandatory
social contributions (SS, CGA, ADSE, SAMS or equivalent). -/
def ral (rabV withholding contributions : Cents) : Cents := rabV - withholding - contributions

/-- Source: DLR 4/2024/M [corpo] art. 6 n.º 1 p) (vigor 1900-01-01). TEA = monthly rent / RMML with RMML = RAL/12
(art. 6 l)); returned as milli-percent, `12 * rent * 100000 / RAL` (truncated). -/
def tea (rent ralV : Cents) : Rate := if ralV ≤ 0 then 0 else 12 * rent * 100000 / ralV

/-! ## Art. 13 — rejection -/

/-- Grounds of art. 13 n.º 1. -/
structure RejectionFacts where
  failsArt8 : Bool
  impedimentArt9 : Bool
  documentsInconsistentOrMissing : Bool
  nonAdmissionArt11 : Bool
  debtsIhmTaxSS : Bool
  falseDeclarationsOrFraud : Bool

/-- Source: DLR 4/2024/M [corpo] art. 13 n.º 1 (vigor 2025-07-03). Any of the six grounds rejects the candidacy. -/
def rejected (f : RejectionFacts) : Bool :=
  f.failsArt8 || f.impedimentArt9 || f.documentsInconsistentOrMissing || f.nonAdmissionArt11 || f.debtsIhmTaxSS ||
    f.falseDeclarationsOrFraud

/-- Source: DLR 4/2024/M [corpo] art. 13 n.º 2 (vigor 2025-07-03). The hearing period set in the rejection notice
must be between 5 and 10 working days. -/
def hearingPeriodOk (workingDays : Nat) : Bool := decide (5 ≤ workingDays ∧ workingDays ≤ 10)

/-! ## Art. 16 / 17 — allocation, reserve pool, waiver -/

/-- Source: DLR 4/2024/M [corpo] art. 16 n.º 1 (vigor 2025-07-03). Allocation goes to the highest score:
candidate with `score` is allocated against the list `others` iff no other candidate scores higher (ties resolved
by the art. 15 criteria, outside this batch). -/
def topScore (score : Nat) (others : List Nat) : Bool := others.all (· ≤ score)

/-- Source: DLR 4/2024/M [corpo] art. 16 n.º 4 (vigor 2025-07-03). Original n.º 4 kept in the DB text: the reserve
list is valid for two years. -/
def reserveValidOld (listDate today : Date) : Bool := decide (today < addMonths listDate 24)

/-- Source: DLR 4/2024/M [corpo] art. 16 n.º 4 (vigor 2025-07-03). Amended n.º 4: the reserve pool is valid for
6 months or until a new notice for the same municipality opens, whichever first. -/
def reserveValidNew (poolDate today : Date) (newNotice : Option Date) : Bool :=
  decide (today < addMonths poolDate 6) &&
  match newNotice with
  | some n => decide (today < n)
  | none => true

/-- Source: DLR 4/2024/M [corpo] art. 17 n.º 1 (vigor 1900-01-01). Waiver of allocation: refusing the dwelling,
not showing up to sign, or refusing to sign. -/
def allocationWaived (refuses noShow refusesToSign : Bool) : Bool := refuses || noShow || refusesToSign

/-- Source: DLR 4/2024/M [corpo] art. 17 n.º 2 (vigor 1900-01-01). After a waiver the registration is archived and
a new registration is barred for two years. -/
def mayRegisterAgain (waiverDate : Option Date) (today : Date) : Bool :=
  match waiverDate with
  | none => true
  | some w => decide (addMonths w 24 ≤ today)

/-! ## Art. 18 — lease -/

/-- Source: DLR 4/2024/M [corpo] art. 18 n.º 1 (vigor 2025-12-31). Lease end after `k` renewals: 5 years plus
2 years per renewal, from the start date. -/
def leaseEnd (start : Date) (renewals : Nat) : Date := addMonths start (60 + 24 * renewals)

/-- Source: DLR 4/2024/M [corpo] art. 18 n.º 2 (vigor 2025-12-31). Deadline for the tenant's proof of continued
eligibility for contract year `y ≥ 2`: end of the first quarter of that year (absent a different portaria
periodicity); `none` for year 1. -/
def docsDeadline (start : Date) (y : Nat) : Option Date :=
  if y < 2 then none else some (addMonths start (12 * (y - 1) + 3))

/-- Source: DLR 4/2024/M [corpo] art. 18 n.º 3 (vigor 2025-12-31). Late/missing documents or loss of the grounds
of allocation lead to non-renewal or termination. -/
def nonRenewalOrTermination (docsDelivered : Option Date) (deadline : Date) (stillEligible : Bool) : Bool :=
  (match docsDelivered with
   | none => true
   | some d => decide (deadline < d)) || !stillEligible

/-! ## Art. 19 / 20 — rent -/

/-- Rent parameters: general limit (portaria), reference rent (portaria formulas), effort-rate band. -/
structure RentParams where
  generalLimit : Cents
  referenceRent : Cents
  minEffort : Rate := 15000
  maxEffort : Rate := 35000

/-- Source: DLR 4/2024/M [corpo] art. 19 n.º 1 (vigor 1900-01-01). The rent may not exceed the general limit nor
80 % of the reference rent of the dwelling. -/
def withinArt19 (p : RentParams) (rent : Cents) : Bool :=
  decide (rent ≤ p.generalLimit) && decide (rent * 100000 ≤ p.referenceRent * 80000)

/-- Source: DLR 4/2024/M [corpo] art. 20 n.º 2 (vigor 2025-12-31). Rent between 15 % and 35 % of the RMML
(= RAL/12), compared exactly as `12 * rent` against the RAL. -/
def withinEffortBand (p : RentParams) (ralV rent : Cents) : Bool :=
  decide (ralV * p.minEffort ≤ 12 * rent * 100000) && decide (12 * rent * 100000 ≤ ralV * p.maxEffort)

/-- Source: DLR 4/2024/M [corpo] art. 20 n.º 1 (vigor 2025-12-31). A lawful rent meets the art. 19 limits and the
effort-rate band. -/
def lawfulRent (p : RentParams) (ralV rent : Cents) : Bool := withinArt19 p rent && withinEffortBand p ralV rent

/-- Source: DLR 4/2024/M [corpo] art. 20 n.º 3 (vigor 2025-12-31). Ordinary rent review: yearly from the second
contract year (contract year `y`, absent a different portaria periodicity); n.º 4 adds an extraordinary review on
request after significant changes. -/
def rentReviewDue (y : Nat) (requestedExtraordinary significantChange : Bool) : Bool :=
  decide (2 ≤ y) || (requestedExtraordinary && significantChange)

/-! ## Art. 23 — termination by the managing entity -/

structure TerminationFacts where
  rentUnpaid : Bool
  breachRegulation : Bool
  unlawfulUse : Bool
  otherPurpose : Bool
  assignment : Bool
  impedimentArt9 : Bool
  falseDeclarations : Bool
  outsiderStayStart : Option Date   -- outsider living in the dwelling since, without prior authorisation
  docsOrEligibilityFailure : Bool    -- art. 18 failure

/-- Source: DLR 4/2024/M [corpo] art. 23 (vigor 2025-12-31). Grounds a)-i) for termination; h) needs an
unauthorised outsider staying more than one month. -/
def terminationGround (f : TerminationFacts) (today : Date) : Bool :=
  f.rentUnpaid || f.breachRegulation || f.unlawfulUse || f.otherPurpose || f.assignment || f.impedimentArt9 ||
  f.falseDeclarations ||
  (match f.outsiderStayStart with
   | some s => decide (addMonths s 1 < today)
   | none => false) ||
  f.docsOrEligibilityFailure

/-! ## Art. 24 / 25 — waiver by non-use, vacating, abandoned goods -/

/-- Source: DLR 4/2024/M [corpo] art. 24 n.º 1 e n.º 2 (vigor 1900-01-01). Waiver of the lease by non-use: two
failed delivery attempts at least two weeks apart within the period, utility records showing no supply contracts or
consumption, and more than two consecutive months elapsed from the end of the authorised absence or, without
authorisation, from the first attempt. -/
def leaseWaived (authorisedUntil : Option Date) (attempt1 attempt2 : Date) (bothFailedByAbsence noUtilities : Bool)
    (today : Date) : Bool :=
  let start := authorisedUntil.getD attempt1
  bothFailedByAbsence && noUtilities &&
  decide (attempt1.addDays 14 ≤ attempt2) &&
  decide (start ≤ attempt1) && decide (attempt2 ≤ addMonths start 2) &&
  decide (addMonths start 2 < today)

/-- Source: DLR 4/2024/M [corpo] art. 24 n.º 3 (vigor 1900-01-01). After the waiver, the tenant has 30 days from
notification to hand back the dwelling; failing that, eviction under art. 25. -/
def evictionDue (notified today : Date) (handedBack : Bool) : Bool :=
  !handedBack && decide (notified.addDays 30 < today)

/-- Source: DLR 4/2024/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). Movables left behind are abandoned to the
managing entity if not claimed within 60 days of receiving the notice, unless otherwise agreed. -/
def goodsAbandoned (noticeReceived today : Date) (claimed agreementOtherwise : Bool) : Bool :=
  !agreementOtherwise && !claimed && decide (noticeReceived.addDays 60 < today)

/-! ## Art. 32 — data retention -/

/-- Source: DLR 4/2024/M [corpo] art. 32 n.º 7 (vigor 1900-01-01). Personal data are kept 5 years after the end of
the contractual relationship, or for another period mandatory by law (`legalEnd`). -/
def retentionEnd (contractEnd : Date) (legalEnd : Option Date) : Date :=
  legalEnd.getD (addMonths contractEnd 60)

/-! ## Theorems -/

/-- Art. 6 c): a one-person household aged 36 is never young (the 37 allowance needs a couple). -/
theorem art6_single36_notYoung : youngHousehold [36] false = false := by decide

/-- Art. 6 c): the same 36-year-old with a 30-year-old partner is young; two members over 35 are not. -/
theorem art6_couple_allowance :
    youngHousehold [36, 30] true = true ∧ youngHousehold [36, 36] true = false := by decide

/-- Art. 6 c): every member of a young household is at most 37. -/
theorem art6_young_le37 (ages : List Nat) (c : Bool) (h : youngHousehold ages c = true) :
    ∀ a ∈ ages, a ≤ 37 := by
  intro a ha
  simp only [youngHousehold, Bool.or_eq_true, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  rcases h with h | ⟨⟨_, h⟩, _⟩
  · have := h a ha; omega
  · exact h a ha

/-- Art. 6 j): a non-zero IRS global income decides the RAB; the itemised fallback is ignored. -/
theorem art6_rab_irs_first (g : Cents) (h : g ≠ 0) (it it' : IncomeItems) :
    rab (some g) it = rab (some g) it' := by simp [rab, h]

/-- Art. 6 k): with non-negative deductions, RAL never exceeds RAB. -/
theorem art6_ral_le_rab (r w c : Cents) (hw : 0 ≤ w) (hc : 0 ≤ c) : ral r w c ≤ r := by
  unfold ral; unfold Cents at *; omega

/-- Arts. 19-20: if 15 % of the RMML is above either art. 19 cap, no rent is lawful. -/
theorem art20_band_empty (p : RentParams) (ralV : Cents)
    (h : p.generalLimit * 1200000 < ralV * p.minEffort ∨
         p.referenceRent * 80000 * 12 < ralV * p.minEffort) :
    ∀ rent, lawfulRent p ralV rent = false := by
  intro rent
  cases p with
  | mk gl rr mn mx =>
    simp only [lawfulRent, withinArt19, withinEffortBand, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    simp only at h
    unfold Cents Rate at *
    generalize ralV * mn = X at *
    by_cases h1 : rent ≤ gl
    · by_cases h2 : rent * 100000 ≤ rr * 80000
      · by_cases h3 : X ≤ 12 * rent * 100000
        · exfalso; omega
        · exact Or.inr (Or.inl h3)
      · exact Or.inl (Or.inr h2)
    · exact Or.inl (Or.inl h1)

/-- Art. 20 n.º 2: every rent in the band has a TEA between 15 % and 35 % (milli-percent, truncated). -/
theorem art20_tea_in_band (p : RentParams) (ralV rent : Cents) (hr : 0 < ralV)
    (h : withinEffortBand { p with minEffort := 15000, maxEffort := 35000 } ralV rent = true) :
    15000 ≤ tea rent ralV ∧ tea rent ralV ≤ 35000 := by
  simp only [withinEffortBand, Bool.and_eq_true, decide_eq_true_eq] at h
  unfold Cents Rate at *
  have hn : ¬ ralV ≤ 0 := by omega
  simp only [tea, hn, if_false]
  constructor
  · exact (Int.le_ediv_iff_mul_le hr).2 (by rw [Int.mul_comm]; exact h.1)
  · exact Int.le_of_lt_add_one ((Int.ediv_lt_iff_lt_mul hr).2 (by omega))

/-- Art. 18 n.º 1: after one renewal the lease runs 7 years (5 + 2) from the start date. -/
theorem art18_seven_years : leaseEnd ⟨2025, 7, 3⟩ 1 = ⟨2032, 7, 3⟩ := by decide

/-- Art. 16 n.º 4: the two paragraphs numbered 4 in the DB disagree one year after the list (no new notice). -/
theorem art16_versions_differ :
    reserveValidOld ⟨2025, 7, 3⟩ ⟨2026, 7, 3⟩ = true ∧
    reserveValidNew ⟨2025, 7, 3⟩ ⟨2026, 7, 3⟩ none = false := by decide

/-- Art. 16 n.º 4 (amended): a new notice ends the pool before 6 months. -/
theorem art16_new_notice_ends_pool :
    reserveValidNew ⟨2025, 7, 3⟩ ⟨2025, 9, 1⟩ (some ⟨2025, 8, 1⟩) = false := by decide

/-- Art. 17 n.º 2: one day before the two-year mark a new registration is barred; on the mark it is allowed. -/
theorem art17_two_year_bar :
    mayRegisterAgain (some ⟨2025, 3, 10⟩) ⟨2027, 3, 9⟩ = false ∧
    mayRegisterAgain (some ⟨2025, 3, 10⟩) ⟨2027, 3, 10⟩ = true := by decide

/-- Art. 24: without authorised absence, no waiver can be found before two months after the first attempt. -/
theorem art24_needs_two_months (a1 a2 today : Date) (b u : Bool)
    (h : leaseWaived none a1 a2 b u today = true) : addMonths a1 2 < today := by
  simp only [leaseWaived, Option.getD, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

/-- Art. 13 n.º 2: the hearing window is exactly 5..10 working days. -/
theorem art13_hearing_window (d : Nat) : hearingPeriodOk d = true ↔ 5 ≤ d ∧ d ≤ 10 := by
  simp [hearingPeriodOk]

end Law.Acts.DLR_4_2024_M.P007
