import Law.Common
import Law.Prazos.Counting

/-!
# Varios 1864: Lei 21/2023 (startups, effects), Portaria 1535/2008 (electronic deposit of authenticated private
documents, online registration), Portaria 262/2011 (creches), Portaria 150/2013 (special access competition),
Portaria 181-D/2015 (re-entry and change of course), Portaria 108/2015 (PDR 2020 support), DLR 5/2022/A (plastic
bags, Azores) and DL 47947/1967 (foreign fishing vessels)

## Articles formalized
* Lei 21/2023 art. 12: effects from 2023-01-01; chapter II 180 days after publication (2023-05-25); EBF art. 43.º-C
  for plans approved by 2022-12-31 (startup recognition within 12 months of entry into force, art. 13: the day after
  publication); CFI changes from 2024-01-01; n.º 4 kept IRS exemption (two-year holding); n.º 5 category G gain.
* Portaria 1535/2008 art. 7 (deposit on the authentication date, 48 h after a technical failure, authentication date
  prevails), art. 12-A (code valid six months), art. 12-B (five-day payment, else deposit not made), art. 12-C
  (renewal for one year from confirmed payment, may be asked one month ahead or after expiry), art. 22 (five-day
  payment, else the registration request is void; other modalities by despacho).
* Portaria 262/2011 art. 3 (creche age: under 3 years), art. 7 (group caps 10/14/18, heterogeneous groups of 16 from
  walking, 2 m² per child, n.º 7 1 m² above 16, ISS increase of up to two in b) and c)).
* Portaria 150/2013 art. 2 (admission conditions, exam list and 95 floor), art. 8 (candidature conditions, 9,5),
  art. 17 (NC = 0,10 S + 0,90 CFPEA, rounded half-up to tenths), art. 23 (lapse, call of next candidates, four
  working days).
* Portaria 181-D/2015 art. 7 (credit cap, +10 % in justified cases), art. 23 (seven days), art. 26 (31 December).
* Portaria 108/2015 art. 7 (up to 100 %, 40 % flat rate), art. 10 (30 working days, lapse), art. 12 (advance up to
  20 %, budget limit, regularisation, n.º 2 not applicable to simplified costs).
* DLR 5/2022/A art. 2 (thresholds: alcoholic > 0,5 % vol, light bag < 50 µm, very light < 15 µm), art. 7 (0,10 EUR
  per bag with exceptions, VAT not on the tax, declaration by the last day of February, liquidation within 30 days,
  payment by 31 May), art. 8 (advertising on light bags, awareness message and its minimum area).
* DL 47947/1967 art. 4 (coima frames by gross tonnage, licensed / unlicensed vessel), art. 5 (two-year bar, doubling
  in the territorial sea, tripling for explosives).

## Modelling choices and readings
* «X dias após a publicação» = publication + X calendar days (`Date.addDays`). Month and year periods use `addMonths`
  (end-of-month clamping). Working-day deadlines are on working-day indices; hour deadlines on hour indices.
* Portaria 150/2013 art. 17: S and CFPEA are inputs in hundredths of a valor (0-2000); NC is returned in tenths.
* Portaria 262/2011 art. 3 «até aos 3 anos» is read as age under 36 months; parents' impediment is an input.
* Portaria 181-D/2015 art. 7: credits are whole ECTS units; «superior em 10 %» is `required * 10 ≤ base * 11`.
* DLR 5/2022/A: thickness in µm, areas in cm², alcohol in hundredths of % vol. The awareness message's minimum area
  (art. 8 n.º 6) is max(20 % of the surface, advertising + logo area when that exceeds 20 %).
* DL 47947/1967: coimas stay in escudos as written (the DB gives no euro conversion); tonnage is whole tAB; the
  calculated vessel value is an input. Art. 5 n.º 2 and 3 together: two readings (×6 cumulative, ×3 the higher one),
  both encoded (`aggravation_readings_differ`).
* Judgment facts (motivo justificado, casos devidamente fundamentados, prova de capacidade, circunstâncias) are
  `Bool` inputs.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Notes (not findings)
* Lei 21/2023 art. 12 n.º 3 counts the CFI art. 38 n.º 7 c) periods «desde a data de produção de efeitos da presente
  lei», «sem prejuízo» of n.º 2 c): 2023-01-01 (n.º 1) or 2024-01-01 (n.º 2 c)). Both dates are encoded
  (`lei21Effects`, `cfiEffects`); the periods themselves (CFI art. 38) were not read.
* DLR 5/2022/A art. 8 n.º 1 says «leves e ultraleves»; art. 2 defines «muito leve», which is a subset of «leve»
  (`very_light_is_light`), so the extra word changes nothing. Art. 7 n.º 5 says «contribuição» for the «taxa».
* DLR 5/2022/A art. 8 n.º 6: the message must be at least as large as the advertising + logo when these exceed 20 %,
  so advertising above half the bag cannot fit (`ads_above_half_do_not_fit`): an implicit 50 % cap, not a conflict.
* DLR 5/2022/A art. 7: data submitted on the last day of February are liquidated (30 days) before the 31 May payment
  date in every year (`liquidation_before_payment`).
* DL 47947/1967 art. 4 n.º 2 e): the maximum is the vessel's calculated value; if it is below 11 200 000$00 the frame
  is empty (`frame_e_inverted`). Bands «até 20» / «de 21» leave fractional tonnage 20-21 unassigned (whole tAB here).

## Findings
* Portaria 262/2011 art. 7 n.º 7: «No caso previsto na alínea c) do n.º 2», but n.º 2 has no
  alíneas. Only the reference is wrong: the target is n.º 3 c), groups of 24-36 months, the only cap
  above 16, and n.os 5 and 9 already cite n.º 3. The 1 m² reduction does apply: the minimum area of
  a full 18-child room is 34 m² and not 36 m² (20-child room after the ISS increase: 36 and not
  40 m²), as `area_readings_differ` shows. The wording before Portaria 426/2023 is not in the DB.
* DL 47947/1967 art. 4 n.º 3 vs n.º 2 d)-e) (depends on the reading): a vessel with no licence at
  all has a floor of 3 500 000$00, below the floor for a licensed vessel above 500 tAB that breaches
  its licence (5 600 000$00 / 11 200 000$00): `unlicensed_floor_below_licensed`. If the floors are
  meant to follow the gravity of the breach, this is a slip. If the lower floor is a choice of the
  law, the defect disappears: n.º 3 has a single floor for any tonnage, and its maximum is the
  calculated value of the vessel, its instruments and gear (the same as in n.º 2 e), but not as in
  n.º 2 d), which is 16 000 000$00), so the coima can be graduated. Only the floors are compared:
  forfeitures differ too (the licensed vessel also loses its licence, the unlicensed one all its
  gear).

## Left out
Portaria 1535/2008 art. 12-A n.º 2 and art. 12-C n.º 5 (emoluments set elsewhere), art. 12-C n.º 2 (channels),
Portaria 262/2011 art. 7 n.º 1, 4, 8 (organisation, judgment), Portaria 150/2013 art. 17 n.º 2 (CNAES deliberation),
Portaria 108/2015 art. 10 n.º 1, art. 12 n.º 1 (procedure), DLR 5/2022/A art. 2 definitions without a threshold,
art. 8 n.º 2, 4, 5 (content of messages), DL 47947/1967 art. 4 n.º 1 (retention procedure).
-/

namespace Law.Acts.Varios.P1864

open Law
open Law.Prazos (mesesAntes)

/-- Same day, `k` months later, clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let s := (t.m - 1) + k
  let y := t.y + s / 12
  let m := s % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Same month and day, `k` years later (29 February not normalised). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Lei 21/2023 art. 12 -/

/-- Publication of Lei 21/2023 (DR n.º 101/2023, 2023-05-25). -/
def lei21Publication : Date := ⟨2023, 5, 25⟩

/-- Source: Lei 21/2023 [corpo] art. 13 (vigor 1900-01-01). In force the day after publication. -/
def lei21EntryIntoForce : Date := lei21Publication.addDays 1

/-- Source: Lei 21/2023 [corpo] art. 12 n.º 1 (vigor 2024-01-01). The law produces effects from 2023-01-01. -/
def lei21Effects : Date := ⟨2023, 1, 1⟩

/-- Source: Lei 21/2023 [corpo] art. 12 n.º 2 a) (vigor 2024-01-01). Chapter II produces effects 180 days after
publication. -/
def chapterIIEffects : Date := lei21Publication.addDays 180

/-- Source: Lei 21/2023 [corpo] art. 12 n.º 2 c) (vigor 2024-01-01). The CFI amendments produce effects on
2024-01-01. -/
def cfiEffects : Date := ⟨2024, 1, 1⟩

/-- Source: Lei 21/2023 [corpo] art. 12 n.º 2 b) (vigor 2024-01-01). The amended EBF art. 43.º-C also applies to plans
approved by 2022-12-31 if the granting entity is recognised as startup within 12 months of entry into force, or shows
it was a startup when the plan was approved. -/
def ebf43CAppliesToOldPlan (planApproved : Date) (recognisedOn : Option Date) (startupAtApproval : Bool) : Bool :=
  decide (planApproved ≤ ⟨2022, 12, 31⟩) &&
    (startupAtApproval ||
      match recognisedOn with
      | some r => decide (r ≤ addMonths lei21EntryIntoForce 12)
      | none => false)

/-- Source: Lei 21/2023 [corpo] art. 12 n.º 4 (vigor 2024-01-01). Workers who held the securities at entry into force
and benefited from the old art. 43.º-C exemption keep it if the securities stay with them at least two years from the
exercise of the option or subscription. -/
def exemptionKept (heldAtEntry benefited : Bool) (exercise disposal : Date) : Bool :=
  heldAtEntry && benefited && decide (addYears exercise 2 ≤ disposal)

/-- Source: Lei 21/2023 [corpo] art. 12 n.º 5 (vigor 2024-01-01). Category G gain on disposal: positive difference
between realisation value and market value at acquisition of the option or right (cents). -/
def categoryGGain (realisation marketAtAcquisition : Cents) : Cents :=
  max 0 (realisation - marketAtAcquisition)

theorem lei21_dates :
    lei21EntryIntoForce = ⟨2023, 5, 26⟩ ∧ chapterIIEffects = ⟨2023, 11, 21⟩ ∧
      addMonths lei21EntryIntoForce 12 = ⟨2024, 5, 26⟩ := by decide +kernel

/-- The general effects are retroactive to before publication; chapter II starts later. -/
theorem lei21_retroactive : lei21Effects < lei21Publication ∧ lei21Publication < chapterIIEffects := by decide

theorem gain_nonneg (r m : Cents) : 0 ≤ categoryGGain r m := by
  unfold categoryGGain; simp only [Cents] at *; omega

/-! ## Portaria 1535/2008 -/

/-- Source: Portaria 1535/2008 [corpo] art. 7 n.º 1 (vigor 1900-01-01). The deposit is made on the authentication
date; after a technical impossibility, mentioned in the instructing document (n.º 2), within the following 48 hours
(hour indices from the end of the impossibility). -/
def depositTimely (authDate depositDate : Date) (technicalFailureMentioned : Bool) (refHour depositHour : Nat) :
    Bool :=
  depositDate == authDate ||
    (technicalFailureMentioned && decide (refHour ≤ depositHour) && decide (depositHour ≤ refHour + 48))

/-- Source: Portaria 1535/2008 [corpo] art. 7 n.º 3 (vigor 1900-01-01). For the registration deadline the
authentication date prevails over the deposit date. -/
def registrationClockStart (authDate _depositDate : Date) : Date := authDate

/-- Source: Portaria 1535/2008 [corpo] art. 12-A n.º 1 (vigor 2012-10-01). The identification code is available for
six months. -/
def codeAvailable (issued t : Date) : Bool := decide (issued ≤ t) && decide (t < addMonths issued 6)

/-- Source: Portaria 1535/2008 [corpo] art. 12-B n.º 2 (vigor 2012-10-01). Payment within five days of the generation
of the reference (unless paid at once by card, n.º 1), else the deposit is deemed not made. -/
def depositEffective (paidByCard : Bool) (refGenerated : Date) (paidOn : Option Date) : Bool :=
  paidByCard ||
    match paidOn with
    | some p => decide (refGenerated ≤ p) && decide (p ≤ refGenerated.addDays 5)
    | none => false

/-- Source: Portaria 1535/2008 [corpo] art. 12-C n.º 3 (vigor 2012-10-01). The renewed access code is valid one year
from the confirmation of payment. -/
def renewedUntil (paymentConfirmed : Date) : Date := addMonths paymentConfirmed 12

/-- Source: Portaria 1535/2008 [corpo] art. 12-C n.º 4 (vigor 2012-10-01); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back. Renewal (asked by anyone with the identification
code, n.º 1) may be requested from one month before expiry, and also after expiry. -/
def renewalRequestAllowed (hasIdCode : Bool) (expiry request : Date) : Bool :=
  hasIdCode && decide (mesesAntes expiry 1 ≤ request)

/-- Source: Portaria 1535/2008 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Registration charges paid within five days of
the reference (unless paid by card at once), else the request is void; n.º 3: other modalities allowed by despacho
of the IRN president (`otherModalityUsed`). -/
def registrationRequestValid (paidByCard otherModalityUsed : Bool) (refGenerated : Date) (paidOn : Option Date) :
    Bool :=
  paidByCard || otherModalityUsed ||
    match paidOn with
    | some p => decide (refGenerated ≤ p) && decide (p ≤ refGenerated.addDays 5)
    | none => false

/-- A renewal can be requested after expiry (n.º 4 «mesmo depois de findo»). -/
theorem renewal_after_expiry : renewalRequestAllowed true ⟨2025, 3, 1⟩ ⟨2026, 3, 1⟩ = true := by decide

/-- One day too early is refused: the window opens one month before expiry. For an expiry on 31
March, it opens on 28 February. -/
theorem renewal_window_opens :
    renewalRequestAllowed true ⟨2025, 4, 30⟩ ⟨2025, 3, 30⟩ = true ∧
    renewalRequestAllowed true ⟨2025, 4, 30⟩ ⟨2025, 3, 29⟩ = false ∧
    renewalRequestAllowed true ⟨2026, 3, 31⟩ ⟨2026, 2, 28⟩ = true ∧
    renewalRequestAllowed true ⟨2026, 3, 31⟩ ⟨2026, 2, 27⟩ = false := by decide

/-! ## Portaria 262/2011 (creche) -/

/-- Source: Portaria 262/2011 [decreto] art. 3 (vigor 1900-01-01). A creche takes children up to 3 years of age
(under 36 months), while the parents or holders of parental responsibilities are impeded. -/
def creheEligible (ageMonths : Nat) (parentsImpeded : Bool) : Bool := decide (ageMonths < 36) && parentsImpeded

/-- Age band of a group (art. 7 n.º 3). -/
inductive Band
  /-- a) until walking. -/
  | preWalking
  /-- b) from walking to 24 months. -/
  | walkingTo24
  /-- c) 24 to 36 months. -/
  | m24to36
  /-- n.º 5: heterogeneous group, from walking. -/
  | heterogeneous
  deriving DecidableEq, Repr

/-- Source: Portaria 262/2011 [decreto] art. 7 n.º 3 (vigor 2023-12-12). Maximum children per group: 10 / 14 / 18;
n.º 5 heterogeneous groups (only from walking, when n.º 3 groups cannot be formed) at most 16 per room; n.º 9 the
ISS may authorise up to two more in b) and c) groups only. -/
def maxGroup (b : Band) (issExtra : Nat) : Nat :=
  match b with
  | .preWalking => 10
  | .walkingTo24 => 14 + min issExtra 2
  | .m24to36 => 18 + min issExtra 2
  | .heterogeneous => 16

/-- Source: Portaria 262/2011 [decreto] art. 7 n.º 6 (vigor 2023-12-12). Literal reading: n.º 7 refers to a
non-existent «alínea c) do n.º 2», so every group needs 2 m² per child (in m²). -/
def minAreaLiteral (_b : Band) (children : Nat) : Nat := 2 * children

/-- Source: Portaria 262/2011 [decreto] art. 7 n.º 7 (vigor 2023-12-12). Intended reading: in the n.º 3 c) case each
child beyond 16 needs only 1 m². -/
def minAreaIntended (b : Band) (children : Nat) : Nat :=
  if b = .m24to36 then 2 * min children 16 + (children - 16) else 2 * children

/-- Source: Portaria 262/2011 [decreto] art. 7 n.º 9 (vigor 2023-12-12). A group is lawful if within its cap and its
own room meets the minimum area (given which reading of n.º 7 is used). -/
def groupLawful (b : Band) (issExtra children roomArea : Nat) (intended : Bool) : Bool :=
  decide (children ≤ maxGroup b issExtra) &&
    decide ((if intended then minAreaIntended b children else minAreaLiteral b children) ≤ roomArea)

/-- Finding: n.º 7 cites n.º 2 c) instead of n.º 3 c). With the right reference the minimum area of
full 24-36 month rooms is lower than by the letter alone. -/
theorem area_readings_differ :
    minAreaLiteral .m24to36 18 = 36 ∧ minAreaIntended .m24to36 18 = 34 ∧
      minAreaLiteral .m24to36 20 = 40 ∧ minAreaIntended .m24to36 20 = 36 ∧
      groupLawful .m24to36 2 20 36 true = true ∧ groupLawful .m24to36 2 20 36 false = false := by decide

/-- The ISS increase never applies to pre-walking groups. -/
theorem prewalking_cap_fixed (e : Nat) : maxGroup .preWalking e = 10 := rfl

/-- Caps never exceed 20 children. -/
theorem cap_le_20 (b : Band) (e : Nat) : maxGroup b e ≤ 20 := by
  cases b <;> simp only [maxGroup] <;> omega

/-! ## Portaria 150/2013 -/

/-- Source: Portaria 150/2013 [anexo] art. 2 n.º 1 b) (vigor 2020-03-11). Eligible entrance exams (codes). -/
def eligibleExams : List Nat := [10, 12, 13, 15, 16, 18]

/-- Source: Portaria 150/2013 [anexo] art. 2 n.º 1 (vigor 2020-03-11). Cumulative conditions: secondary course
concluded by the school year before the application; one listed exam with at least 95 (0-200), or a substitution
under DL 296-A/98 art. 20.º-A (n.º 2); proof of capacity; not an international student. Exams are (code, grade). -/
def mayApply (secondaryYear applicationYear : Nat) (exams : List (Nat × Nat)) (substituted capacityProof
    internationalStudent : Bool) : Bool :=
  decide (secondaryYear < applicationYear) &&
    (substituted || exams.any (fun e => eligibleExams.contains e.1 && decide (e.2 ≥ 95))) &&
    capacityProof && !internationalStudent

/-- Source: Portaria 150/2013 [anexo] art. 17 n.º 1 (vigor 1900-01-01). NC = S × 0,10 + CFPEA × 0,90, rounded to
tenths with 0,05 rounding up. Inputs in hundredths of a valor, result in tenths. -/
def ncTenths (s cfpea : Nat) : Nat := (s + 9 * cfpea + 50) / 100

/-- Source: Portaria 150/2013 [anexo] art. 8 (vigor 2020-03-11). Candidature to a variant: specific exams taken, each
at or above its fixed minimum, and NC at least 9,5. -/
def variantCandidature (examsTaken examsAtMinimum : Bool) (nc : Nat) : Bool :=
  examsTaken && examsAtMinimum && decide (nc ≥ 95)

/-- Source: Portaria 150/2013 [anexo] art. 23 n.º 2 (vigor 2020-03-11). The right to enrol lapses unless exercised by
the edital deadline (n.º 1); called-up candidates (n.º 3) have four working days after receiving the notification
(n.º 4); working-day indices. -/
def enrolmentInTime (calledUp : Bool) (editalDeadlineWd notifiedWd enrolWd : Nat) : Bool :=
  if calledUp then decide (notifiedWd ≤ enrolWd) && decide (enrolWd ≤ notifiedWd + 4)
  else decide (enrolWd ≤ editalDeadlineWd)

/-- Source: Portaria 150/2013 [anexo] art. 23 n.º 3 (vigor 2020-03-11). Candidates called after withdrawals or
no-shows: the next unplaced ones in decreasing order of grade, until vacancies or candidates run out. -/
def calledUp (freedVacancies unplacedCandidates : Nat) : Nat := min freedVacancies unplacedCandidates

theorem nc_le_20 (s c : Nat) (hs : s ≤ 2000) (hc : c ≤ 2000) : ncTenths s c ≤ 200 := by
  unfold ncTenths; omega

theorem nc_mono (s s' c c' : Nat) (hs : s ≤ s') (hc : c ≤ c') : ncTenths s c ≤ ncTenths s' c' := by
  unfold ncTenths; exact Nat.div_le_div_right (by omega)

/-- The 9,5 threshold of art. 8 c) on the rounded grade: exact raw threshold 9,45. -/
theorem nc_threshold (s c : Nat) : ncTenths s c ≥ 95 ↔ s + 9 * c ≥ 9450 := by
  unfold ncTenths; omega

/-! ## Portaria 181-D/2015 -/

/-- Source: Portaria 181-D/2015 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Credits still to complete may not exceed the
total required minus the credits of the whole previous training in the same (or preceding) pair. -/
def creditCap (totalRequired previousCredits : Nat) : Nat := totalRequired - previousCredits

/-- Source: Portaria 181-D/2015 [anexo] art. 7 n.º 2 (vigor 1900-01-01). In duly justified cases the credits to
complete may exceed the n.º 1 cap by at most 10 %. -/
def creditsLawful (totalRequired previousCredits required : Nat) (justified : Bool) : Bool :=
  if justified then decide (required * 10 ≤ creditCap totalRequired previousCredits * 11)
  else decide (required ≤ creditCap totalRequired previousCredits)

/-- Source: Portaria 181-D/2015 [anexo] art. 23 (vigor 1900-01-01). A student with valid enrolment in the previous
year whose request is refused may enrol in the old course within seven days of the publication of the decision. -/
def fallbackEnrolment (validPreviousEnrolment : Bool) (published enrol : Date) : Bool :=
  validPreviousEnrolment && decide (published ≤ enrol) && decide (enrol ≤ published.addDays 7)

/-- Source: Portaria 181-D/2015 [anexo] art. 26 (vigor 1900-01-01). Institutions report the year's numbers to the DGES
by 31 December of each year. -/
def communicationTimely (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 12, 31⟩)

theorem justified_cap_wider (t p r : Nat) :
    creditsLawful t p r false = true → creditsLawful t p r true = true := by
  intro h
  simp only [creditsLawful, Bool.false_eq_true, if_false, if_true, decide_eq_true_eq] at h ⊢
  omega

/-! ## Portaria 108/2015 -/

/-- Source: Portaria 108/2015 [corpo] art. 7 n.º 1 (vigor 2023-07-18). Non-repayable grant of up to 100 % of eligible
expenses (cents). -/
def grantLawful (grant eligible : Cents) : Bool := decide (0 ≤ grant) && decide (grant ≤ eligible)

/-- Source: Portaria 108/2015 [corpo] art. 7 n.º 2 (vigor 2023-07-18). Simplified costs: flat rate of 40 % of the
eligible direct staff costs (exact, in 10⁻⁵ cent). -/
def flatRateCosts (directStaffCosts : Cents) : Int := scaled directStaffCosts 40000

/-- Source: Portaria 108/2015 [corpo] art. 10 n.º 2 (vigor 1900-01-01). The acceptance term must be submitted within 30
working days, else the approval lapses, unless for a justified reason not imputable to the beneficiary and accepted
by the managing authority (working-day indices). -/
def approvalLapses (notifiedWd : Nat) (submittedWd : Option Nat) (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
    match submittedWd with
    | some s => decide (s > notifiedWd + 30)
    | none => true

/-- Source: Portaria 108/2015 [corpo] art. 12 n.º 3 (vigor 1900-01-01). An advance of at most 20 % of the approved
public expenditure, limited by PDR 2020 budget availability (n.º 6), regularised by the last payment request
(n.º 4; request indices). -/
def advanceLawful (advance approvedPublic budgetAvailable : Cents) (regularisedIdx lastRequestIdx : Nat) : Bool :=
  decide (advance * 100 ≤ approvedPublic * 20) && decide (advance ≤ budgetAvailable) &&
    decide (regularisedIdx ≤ lastRequestIdx)

/-- Source: Portaria 108/2015 [corpo] art. 12 n.º 5 (vigor 1900-01-01). Proof of expenses actually paid (n.º 2) is
not required for simplified-cost operations. -/
def paidExpenseProofRequired (simplifiedCosts : Bool) : Bool := !simplifiedCosts

/-! ## DLR 5/2022/A -/

/-- Source: DLR 5/2022/A [corpo] art. 2 f) (vigor 1900-01-01). Alcoholic beverage: total alcohol above 0,5 % vol
(hundredths of % vol). -/
def alcoholic (abvHundredths : Nat) : Bool := decide (abvHundredths > 50)

/-- Source: DLR 5/2022/A [corpo] art. 2 r) (vigor 1900-01-01). Light plastic bag: wall under 50 µm. -/
def lightBag (micron : Nat) : Bool := decide (micron < 50)

/-- Source: DLR 5/2022/A [corpo] art. 2 s) (vigor 1900-01-01). Very light plastic bag: wall under 15 µm. -/
def veryLightBag (micron : Nat) : Bool := decide (micron < 15)

theorem very_light_is_light (m : Nat) : veryLightBag m = true → lightBag m = true := by
  simp [veryLightBag, lightBag]; omega

/-- Bag facts for art. 7. -/
structure Bag where
  /-- primary packaging of meat, fish and derivatives. -/
  meatFishPrimary : Bool
  /-- reusable isothermal or synthetic raffia bag. -/
  reusableIsoOrRaffia : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 5/2022/A [corpo] art. 7 n.º 1 (vigor 1900-01-01). Tax of 0,10 EUR per plastic bag supplied in retail
or restaurant/bar activities (sedentary or not), except meat/fish primary packaging and reusable isothermal or
raffia bags (cents). -/
def bagTax (retailOrRestaurant : Bool) (bags : List Bag) : Cents :=
  if retailOrRestaurant then
    10 * ((bags.filter (fun b => !b.meatFishPrimary && !b.reusableIsoOrRaffia)).length : Int)
  else 0

/-- Source: DLR 5/2022/A [corpo] art. 7 n.º 3 (vigor 1900-01-01). VAT is not charged on the tax: the VAT base of a bag
line is the bag's own price only. -/
def bagVatBase (bagPrice _tax : Cents) : Cents := bagPrice

/-- Last day of February of a year. -/
def lastDayFeb (y : Nat) : Date := ⟨y, 2, Date.daysInMonth y 2⟩

/-- Source: DLR 5/2022/A [corpo] art. 7 n.º 4 (vigor 1900-01-01). Data of year `y` are submitted by the last day of
February of `y + 1`. -/
def declarationTimely (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ lastDayFeb (y + 1))

/-- Source: DLR 5/2022/A [corpo] art. 7 n.º 6 (vigor 1900-01-01). The liquidation document is issued within 30 days of
receipt of the data. -/
def liquidationDeadline (received : Date) : Date := received.addDays 30

/-- Source: DLR 5/2022/A [corpo] art. 7 n.º 7 (vigor 1900-01-01). Payment by 31 May of each year. -/
def paymentTimely (y : Nat) (paid : Date) : Bool := decide (paid ≤ ⟨y, 5, 31⟩)

/-- Data received on the last day of February are liquidated before the 31 May payment date (years 2023-2122). -/
theorem liquidation_before_payment :
    ∀ k, k < 100 → liquidationDeadline (lastDayFeb (2023 + k)) ≤ ⟨2023 + k, 5, 31⟩ := by decide

/-- Source: DLR 5/2022/A [corpo] art. 8 n.º 1 (vigor 1900-01-01). Light bags may carry no advertising except the
establishment's logo or name, on at most 20 % of the total surface (cm²; gussets and handles excluded, n.º 7). -/
def lightBagMarkingLawful (micron : Nat) (otherAdvertising : Bool) (logoArea totalSurface : Nat) : Bool :=
  !lightBag micron || (!otherAdvertising && decide (logoArea * 100 ≤ totalSurface * 20))

/-- Source: DLR 5/2022/A [corpo] art. 8 n.º 3 (vigor 1900-01-01). An awareness message is mandatory on bags with
advertising or logo, except reusable isothermal or raffia bags. -/
def messageRequired (hasAdOrLogo reusableIsoOrRaffia : Bool) : Bool := hasAdOrLogo && !reusableIsoOrRaffia

/-- Source: DLR 5/2022/A [corpo] art. 8 n.º 6 (vigor 1900-01-01). Minimum message area: 20 % of the surface, or the
advertising + logo area when this exceeds 20 % (exact, in hundredths of cm²). -/
def minMessageArea100 (adLogoArea totalSurface : Nat) : Nat :=
  if adLogoArea * 100 > totalSurface * 20 then adLogoArea * 100 else totalSurface * 20

/-- Advertising above half the bag leaves no room for the mandatory message. -/
theorem ads_above_half_do_not_fit (a t : Nat) (h : 2 * a > t) :
    a * 100 + minMessageArea100 a t > t * 100 := by
  unfold minMessageArea100; split <;> omega

/-! ## DL 47947/1967 -/

/-- A coima frame in escudos (minimum, maximum). -/
structure Frame where
  min : Nat
  max : Nat
  deriving DecidableEq, Repr

/-- Source: DL 47947/1967 [corpo] art. 4 n.º 2 (vigor 1984-06-19). Licensed foreign vessel retained under n.º 1:
coima by gross tonnage (whole tAB); e) up to the vessel's calculated value (with gear). -/
def frameLicensed (tab vesselValue : Nat) : Frame :=
  if tab ≤ 20 then ⟨300000, 2000000⟩
  else if tab ≤ 100 then ⟨1000000, 4000000⟩
  else if tab ≤ 500 then ⟨2000000, 8000000⟩
  else if tab ≤ 1000 then ⟨5600000, 16000000⟩
  else ⟨11200000, vesselValue⟩

/-- Source: DL 47947/1967 [corpo] art. 4 n.º 3 (vigor 1984-06-19). Vessel not authorised to fish: 3 500 000$00 up to
the vessel's calculated value. -/
def frameUnlicensed (vesselValue : Nat) : Frame := ⟨3500000, vesselValue⟩

/-- Source: DL 47947/1967 [corpo] art. 5 n.º 2 (vigor 1984-06-19). Limits doubled inside the territorial sea; n.º 3
tripled for explosives or harmful substances. `cumulative` chooses the reading when both apply (×6 or ×3). -/
def aggravated (f : Frame) (territorialSea explosives cumulative : Bool) : Frame :=
  let k := if territorialSea && explosives then (if cumulative then 6 else 3)
    else if explosives then 3 else if territorialSea then 2 else 1
  ⟨f.min * k, f.max * k⟩

/-- Source: DL 47947/1967 [corpo] art. 5 n.º 1 (vigor 1984-06-19). A sanctioned vessel may be barred from a Portuguese
fishing licence for up to 2 years. -/
def barLawful (barYears : Nat) : Bool := decide (barYears ≤ 2)

/-- Finding (depends on the reading): a vessel with no licence has a lower floor than a licensed
vessel above 500 tAB breaching its licence. It is a defect if the floors are meant to follow the
gravity of the breach, and not if the single floor of n.º 3 is a choice of the law. -/
theorem unlicensed_floor_below_licensed (tab v : Nat) (h : tab > 500) :
    (frameUnlicensed v).min < (frameLicensed tab v).min := by
  unfold frameUnlicensed frameLicensed
  have h1 : ¬ tab ≤ 20 := by omega
  have h2 : ¬ tab ≤ 100 := by omega
  have h3 : ¬ tab ≤ 500 := by omega
  by_cases h4 : tab ≤ 1000 <;> simp [h1, h2, h3, h4]

/-- Floors increase with tonnage. -/
theorem licensed_floor_mono (a b v : Nat) (h : a ≤ b) : (frameLicensed a v).min ≤ (frameLicensed b v).min := by
  unfold frameLicensed
  by_cases a1 : a ≤ 20 <;> by_cases a2 : a ≤ 100 <;> by_cases a3 : a ≤ 500 <;> by_cases a4 : a ≤ 1000 <;>
    by_cases b1 : b ≤ 20 <;> by_cases b2 : b ≤ 100 <;> by_cases b3 : b ≤ 500 <;> by_cases b4 : b ≤ 1000 <;>
    simp [a1, a2, a3, a4, b1, b2, b3, b4] <;> omega

/-- The e) frame is empty when the vessel is worth less than its floor. -/
theorem frame_e_inverted : (frameLicensed 1500 10000000).max < (frameLicensed 1500 10000000).min := by decide

theorem aggravation_readings_differ (f : Frame) (h : 0 < f.min) :
    (aggravated f true true true).min ≠ (aggravated f true true false).min := by
  simp [aggravated]; omega

end Law.Acts.Varios.P1864
