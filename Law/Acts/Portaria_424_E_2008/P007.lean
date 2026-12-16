import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 424-E/2008 — PROMAR socio-economic compensations (fixed individual premiums, young fishers'
# vessel acquisition), batch 007

## Articles formalized ([anexo])
2 (beneficiaries, definition of "pescador"), 3 (access conditions of promoters: premium and acquisition),
3-A (admissible vessels), 5 (premium 10 000 €, halved for owners, ≥ 10 % capital; acquisition aid 15 % capped
at 50 000 €), 6 (50 business days to apply, 10-day reply, closing 31-12-2013 unless the Gestor fixes another
date), 7 (50-day decision period with suspension, DGPA authorization before the final decision, IFAP
notification within 10 days, effect 5 days after dispatch), 8 (payment within 50 business days, conditions),
9 (12-month stop, 180 days to acquire and register, extension), 9-A (pro rata refunds, force majeure).

## Modelling choices and readings
* Days are `Date.toDays` numbers. "dias úteis" (art. 6 n.º 2, art. 8) are counted with `Law.Prazos.addC` on a
  calendar `C` (`C.biz`, Mon–Fri non-holiday). Plain "dias" (art. 6 n.º 3, art. 7 n.ºs 2, 5, 6, art. 9 n.º 2 a))
  are counted as continuous days: the portaria does not say which counting regime applies; this is a modelling
  choice, the theorems below do not depend on it except where they name day numbers.
* Art. 7 n.º 2: suspension is an input number of days added to the 50-day period.
* Art. 9-A "pro rata temporis": refund = amount × (unserved months) / (period in months), with months as the
  granularity; the exact value is kept as a numerator (units of 1/period cent), no rounding is stated.
* Art. 5 n.º 2/3: for an individual owner "proprietário" is an input; for a vessel held by a company the
  ≥ 10 % share rule of n.º 3 decides. Rates in milli-percent, exact with `Law.scaled`.
* Art. 3-A c) "entre 5 e 30 anos": read inclusively (5 ≤ age ≤ 30), in whole years.
* Judgment facts (proof of holidays/illness, "devidamente fundamentado", force majeure, completeness) are Bool inputs.

## Theorems / notes
* `decision_impossible_without_timely_dgpa` (art. 7 n.ºs 2 and 4): the final decision on an acquisition aid
  may only follow the DGPA authorization, yet the 50-day period is suspended only for requests under art. 6
  n.º 3; whenever the DGPA authorizes after day 50 (+ suspensions), no decision date satisfies both rules.
* `acq_cap_binds_iff`: the 50 000 € cap binds exactly for acquisition costs of at least 333 333,34 €.
* `premium_owner_half`, `premium_le_full`: owners get 5 000 €, never more than 10 000 €.
* `acq_deadline_readings`: art. 9 n.º 2 a) counts 180 days "a contar da data da notificação referida no n.º 5
  do artigo 7.º"; art. 7 n.º 6 makes the notification effective 5 days after dispatch: the two readings of the
  start differ by exactly 5 days (note, not a finding).
* `age_condition_same`, art. 2 n.º 2 vs art. 3 n.º 3: same age/experience thresholds (consistent).
* Note: art. 5 n.º 5 sends the "máximo elegível" to anexo I, which is not in the DB; n.º 4 itself carries the
  15 % / 50 000 € rule, which is what is formalized.
* Note: art. 9-A n.º 3 exempts only "cancelamento do registo" by force majeure, not alienation (`refund_alienation_no_fm`).
* Note: art. 6 n.º 4 closing date (31-12-2013) is spent unless reopened by the Gestor; encoded as the default
  with an optional override (n.º 5 lets the Gestor set typology, budget, selection rules, execution periods —
  organisational, not encoded beyond the override).

## Left out
Art. 7 n.ºs 1, 3 (competence, discretionary conditions) and art. 9 n.º 1 b), n.º 2 b)–c) (duties to inform /
finance) are kept only as Bool facts; the general conditions of DL 81/2008 arts. 4, 5, 8, 11 are inputs.
-/

namespace Law.Acts.Portaria_424_E_2008.P007

open Law Law.Prazos

/-! ## Art. 2 — beneficiaries -/

/-- Facts about a crew member. -/
structure Crew where
  legalResidentEU : Bool
  professionalFishing : Bool
  vesselRegisteredMainland : Bool
  contractEndedByPermanentCessation : Bool   -- art. 2 n.º 1 / DL 81/2008 art. 3 n.º 1 a) i)
  age : Nat
  yearsAsFisher : Nat
  equivalentTraining : Bool
  firstAcquisition : Bool                   -- acquires (total or partial) ownership for the first time
  deriving Repr

/-- Source: Portaria 424-E/2008 [anexo] art. 2 n.º 3 (vigor 2010-09-29). "pescador": legal EU resident crew
member fishing professionally aboard a vessel registered in a mainland port. -/
def isPescador (c : Crew) : Bool :=
  c.legalResidentEU && c.professionalFishing && c.vesselRegisteredMainland

/-- Source: Portaria 424-E/2008 [anexo] art. 2 n.º 1 (vigor 2010-09-29). Beneficiary of the fixed individual premium. -/
def premiumBeneficiary (c : Crew) : Bool := isPescador c && c.contractEndedByPermanentCessation

/-- Source: Portaria 424-E/2008 [anexo] art. 2 n.º 2 (vigor 2010-09-29). Beneficiary of the acquisition aid:
under 40, ≥ 5 years of proven profession or equivalent training, first-time owner. -/
def acquisitionBeneficiary (c : Crew) : Bool :=
  isPescador c && decide (c.age < 40) && (decide (5 ≤ c.yearsAsFisher) || c.equivalentTraining) &&
    c.firstAcquisition

/-! ## Art. 3 — access conditions of promoters -/

structure PremiumApplicant where
  enrolledOnVesselAtApplication : Bool
  disenrolledForHolidaysOrIllness : Bool   -- art. 3 n.º 2
  proofOfSituation : Bool                  -- art. 3 n.º 2 "devendo fazer prova"
  monthsAboardInLast18 : Nat               -- months worked aboard in the 18 months before application
  socialSecurity : Bool
  generalConditionsDL81 : Bool             -- DL 81/2008 art. 4
  deriving Repr

/-- Source: Portaria 424-E/2008 [anexo] art. 3 n.º 1 a), n.º 2 (vigor 2010-09-29). Enrolment condition, deemed
met when disenrolled for holidays or illness, with proof. -/
def enrolmentMet (p : PremiumApplicant) : Bool :=
  p.enrolledOnVesselAtApplication || (p.disenrolledForHolidaysOrIllness && p.proofOfSituation)

/-- Source: Portaria 424-E/2008 [anexo] art. 3 n.º 1 (vigor 2010-09-29). Access to the fixed individual premium:
enrolment (a), ≥ 12 months aboard in the 18 preceding months (b), social security (c). -/
def premiumAccess (p : PremiumApplicant) : Bool :=
  p.generalConditionsDL81 && enrolmentMet p && decide (12 ≤ p.monthsAboardInLast18) &&
    decide (p.monthsAboardInLast18 ≤ 18) && p.socialSecurity

structure AcqApplicant where
  validSeamanBook : Bool    -- cédula marítima válida
  yearsAsFisher : Nat
  equivalentTraining : Bool
  age : Nat
  everOwnedVessel : Bool
  generalConditionsDL81 : Bool
  deriving Repr

/-- Source: Portaria 424-E/2008 [anexo] art. 3 n.º 3 (vigor 2010-09-29). Access to the acquisition aid. -/
def acqAccess (a : AcqApplicant) : Bool :=
  a.generalConditionsDL81 && a.validSeamanBook && (decide (5 ≤ a.yearsAsFisher) || a.equivalentTraining) &&
    decide (a.age < 40) && !a.everOwnedVessel

/-- Art. 2 n.º 2 and art. 3 n.º 3 b)–c) use the same age and experience thresholds. -/
theorem age_condition_same (c : Crew) (a : AcqApplicant) (h1 : c.age = a.age)
    (h2 : c.yearsAsFisher = a.yearsAsFisher) (h3 : c.equivalentTraining = a.equivalentTraining) :
    (decide (c.age < 40) && (decide (5 ≤ c.yearsAsFisher) || c.equivalentTraining)) =
    (decide (a.age < 40) && (decide (5 ≤ a.yearsAsFisher) || a.equivalentTraining)) := by
  rw [h1, h2, h3]

/-! ## Art. 3-A — admissible vessels -/

structure Vessel where
  inEUFleetRegisterAndLicensed : Bool
  lengthCm : Nat            -- comprimento de fora a fora, centimetres
  ageYears : Nat
  monthsSinceLastSale : Option Nat   -- `none`: never sold
  deriving Repr

/-- Source: Portaria 424-E/2008 [anexo] art. 3-A (vigor 2010-09-29). Vessel admissible: EU register and licence
(a), length < 24 m (b), age 5–30 years inclusive (c), no commercial transaction in the 12 months before the
application (d). -/
def vesselAdmissible (v : Vessel) : Bool :=
  v.inEUFleetRegisterAndLicensed && decide (v.lengthCm < 2400) &&
    decide (5 ≤ v.ageYears) && decide (v.ageYears ≤ 30) &&
    (match v.monthsSinceLastSale with
     | none => true
     | some m => decide (12 ≤ m))

/-! ## Art. 5 — amounts -/

/-- Source: Portaria 424-E/2008 [anexo] art. 5 n.º 1 (vigor 2010-09-29). Fixed individual premium, 10 000 €. -/
def premiumFull : Cents := 1000000

/-- Source: Portaria 424-E/2008 [anexo] art. 5 n.º 3 (vigor 2010-09-29). Company-held vessel: owner iff ≥ 10 %
of the share capital (share in milli-percent). -/
def ownerViaCompany (shareRate : Rate) : Bool := decide (10000 ≤ shareRate)

/-- How the ceased vessel was held. -/
inductive Holding
  | direct (owner : Bool)
  | company (shareRate : Rate)

/-- Source: Portaria 424-E/2008 [anexo] art. 5 n.ºs 2–3 (vigor 2010-09-29). Is the promoter an owner? -/
def isOwner : Holding → Bool
  | .direct o => o
  | .company s => ownerViaCompany s

/-- Source: Portaria 424-E/2008 [anexo] art. 5 n.ºs 1–2 (vigor 2010-09-29). Premium, halved for owners. -/
def premium (h : Holding) : Cents := if isOwner h then premiumFull / 2 else premiumFull

theorem premium_owner_half (h : Holding) (ho : isOwner h = true) : premium h = 500000 := by
  simp [premium, ho, premiumFull]

theorem premium_le_full (h : Holding) : premium h ≤ premiumFull := by
  unfold premium premiumFull; split <;> decide

/-- Cliff at 10 % of the capital: 9,999 % gives 10 000 €, 10 % gives 5 000 €. -/
theorem premium_share_cliff :
    premium (.company 9999) = 1000000 ∧ premium (.company 10000) = 500000 := by decide

/-- Source: Portaria 424-E/2008 [anexo] art. 5 n.º 4 (vigor 2010-09-29). Acquisition aid: 15 % of the cost,
capped at 50 000 €. Value in 10⁻⁵ cent (exact). -/
def acqRate : Rate := 15000
def acqCap : Cents := 5000000
def acqAid (cost : Cents) : Int := min (scaled cost acqRate) (acqCap * 100000)

/-- The cap binds exactly from 333 333,34 € (15 % of 333 333,33 € is still below 50 000 €). -/
theorem acq_cap_binds_iff (cost : Int) :
    acqAid cost = acqCap * 100000 ↔ 33333334 ≤ cost := by
  unfold acqAid scaled acqRate acqCap
  by_cases hc : cost * 15000 ≤ 5000000 * 100000
  · rw [Int.min_eq_left hc]; omega
  · rw [Int.min_eq_right (by omega)]; omega

/-! ## Art. 6 — applications -/

/-- Source: Portaria 424-E/2008 [anexo] art. 6 n.º 2 (vigor 2014-05-23). Premium applications: at the latest
50 business days after the cessation of the professional activity (day `s`). -/
def premiumApplicationDeadline (C : Cal) (s : Nat) : Nat := addC C.biz s 50

def premiumApplicationTimely (C : Cal) (s d : Nat) : Bool := decide (d ≤ premiumApplicationDeadline C s)

/-- Source: Portaria 424-E/2008 [anexo] art. 6 n.º 3 (vigor 2014-05-23). Reply to DRAP requests within 10 days
unless another period is fixed; after that, if no reply, the Gestor *may* archive. -/
def replyPeriod (fixed : Option Nat) : Nat := fixed.getD 10

def mayArchive (fixed : Option Nat) (request : Nat) (reply : Option Nat) (today : Nat) : Bool :=
  match reply with
  | some r => decide (request + replyPeriod fixed < r) && decide (request + replyPeriod fixed < today)
  | none => decide (request + replyPeriod fixed < today)

/-- Source: Portaria 424-E/2008 [anexo] art. 6 n.º 4 (vigor 2014-05-23). Applications close on 31 December 2013
unless the Gestor fixes another date. -/
def closingDate (gestor : Option Date) : Date := gestor.getD ⟨2013, 12, 31⟩

def applicationOpen (gestor : Option Date) (d : Date) : Bool := decide (d ≤ closingDate gestor)

/-- The 50 business days always span at least 50 calendar days, for every holiday calendar. -/
theorem premiumApplicationDeadline_ge (C : Cal) (s : Nat) : s + 50 ≤ premiumApplicationDeadline C s :=
  addC_ge _ _ _

/-! ## Art. 7 — decision and notification -/

/-- Source: Portaria 424-E/2008 [anexo] art. 7 n.º 2 (vigor 2010-09-29). Decision within 50 days from
presentation of a complete process, suspended while requests under art. 6 n.º 3 are pending (`susp` days). -/
def decisionDeadline (complete susp : Nat) : Nat := complete + 50 + susp

/-- Source: Portaria 424-E/2008 [anexo] art. 7 n.º 4 (vigor 2010-09-29). Acquisition aid: final decision only
after the DGPA authorization (day `auth`). -/
def decisionAllowedAcq (auth d : Nat) : Bool := decide (auth ≤ d)

/-- Art. 7 n.ºs 2 and 4 cannot both be met when the DGPA authorizes after the (suspended) 50-day period. -/
theorem decision_impossible_without_timely_dgpa (complete susp auth : Nat)
    (h : decisionDeadline complete susp < auth) :
    ¬ ∃ d, d ≤ decisionDeadline complete susp ∧ decisionAllowedAcq auth d = true := by
  rintro ⟨d, h1, h2⟩
  simp [decisionAllowedAcq] at h2; omega

/-- Source: Portaria 424-E/2008 [anexo] art. 7 n.º 5 (vigor 2010-09-29). IFAP notifies within 10 days of
learning of the approval (day `k`). -/
def notificationDeadline (k : Nat) : Nat := k + 10

/-- Source: Portaria 424-E/2008 [anexo] art. 7 n.º 6 (vigor 2010-09-29). The notification takes effect five
days after dispatch. -/
def notificationEffective (dispatch : Nat) : Nat := dispatch + 5

/-! ## Art. 8 — payment -/

/-- Source: Portaria 424-E/2008 [anexo] art. 8 (vigor 2010-09-29). IFAP pays within 50 business days after the
notification of the grant. -/
def paymentDeadline (C : Cal) (notif : Nat) : Nat := addC C.biz notif 50

/-- Source: Portaria 424-E/2008 [anexo] art. 8 a) (vigor 2010-09-29). Premium payable once the beneficiary
proves no unemployment benefit and delivery of the cédula marítima. -/
def premiumPayable (noUnemploymentBenefit cedulaDelivered : Bool) : Bool :=
  noUnemploymentBenefit && cedulaDelivered

/-- Source: Portaria 424-E/2008 [anexo] art. 8 b) (vigor 2010-09-29). Acquisition aid paid in one instalment
once ownership is definitively registered and the vessel is operational (navigability certificate). -/
def acqPayable (ownershipRegistered navigabilityCertificate : Bool) : Bool :=
  ownershipRegistered && navigabilityCertificate

/-! ## Art. 9 — obligations -/

/-- Source: Portaria 424-E/2008 [anexo] art. 9 n.º 1 a) (vigor 2010-09-29). No return to fishing for 12 months
from the day after delivery of the cédula (months counted with `addMonths`). -/
def stopEnd (cedulaDelivery : Date) : Date := addMonths (cedulaDelivery.addDays 1) 12

def breachesStop (cedulaDelivery restart : Date) : Bool :=
  decide (cedulaDelivery < restart) && decide (restart < stopEnd cedulaDelivery)

/-- Source: Portaria 424-E/2008 [anexo] art. 9 n.º 2 a), n.º 3 (vigor 2010-09-29). Acquire and register within
180 days of the art. 7 n.º 5 notification (`start`), plus any extension granted by the Gestor on a reasoned
request when the delay is not imputable to the promoter. -/
def acqDeadline (start : Nat) (extension : Nat) (reasonedRequest notImputable : Bool) : Nat :=
  start + 180 + (if reasonedRequest && notImputable then extension else 0)

/-- Reading the start as the dispatch or as the effective date (art. 7 n.º 6) shifts the deadline by 5 days. -/
theorem acq_deadline_readings (dispatch ext : Nat) (r n : Bool) :
    acqDeadline (notificationEffective dispatch) ext r n = acqDeadline dispatch ext r n + 5 := by
  unfold acqDeadline notificationEffective; omega

/-! ## Art. 9-A — financial corrections -/

/-- Source: Portaria 424-E/2008 [anexo] art. 9-A n.º 1 (vigor 2010-09-29). Premium refunded pro rata when the
beneficiary returns to fishing before 12 months after delivery of the cédula (`m` whole months elapsed).
Numerator in units of 1/12 cent. -/
def premiumRefund12 (amount : Cents) (m : Nat) : Int :=
  if m < 12 then amount * ((12 : Int) - m) else 0

/-- Source: Portaria 424-E/2008 [anexo] art. 9-A n.ºs 2–3 (vigor 2010-09-29). Acquisition aid refunded pro rata
if the vessel is sold or removed from the fleet register before 5 years (60 months) from payment; no refund
when the register is cancelled by force majeure. Numerator in units of 1/60 cent. -/
inductive Event | alienation | registerCancelled (forceMajeure : Bool)

def acqRefund60 (amount : Cents) (m : Nat) : Event → Int
  | .registerCancelled true => 0
  | _ => if m < 60 then amount * ((60 : Int) - m) else 0

theorem refund_alienation_no_fm (amount : Cents) (m : Nat) (h : m < 60) :
    acqRefund60 amount m .alienation = amount * ((60 : Int) - m) := by
  simp [acqRefund60, h]

/-- The refund never exceeds the aid and decreases with time served. -/
theorem premiumRefund_le (amount : Cents) (ha : 0 ≤ amount) (m : Nat) :
    0 ≤ premiumRefund12 amount m ∧ premiumRefund12 amount m ≤ amount * 12 := by
  unfold premiumRefund12; unfold Cents at *
  split
  · constructor
    · exact Int.mul_nonneg ha (by omega)
    · exact Int.mul_le_mul_of_nonneg_left (by omega) ha
  · constructor <;> omega

end Law.Acts.Portaria_424_E_2008.P007
