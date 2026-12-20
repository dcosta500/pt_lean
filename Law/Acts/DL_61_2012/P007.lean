import Law.Common

/-!
# Decreto-Lei n.º 61/2012 (inspecção de navios pelo Estado do porto) — batch 007

## Articles formalized
Context `decreto`: 3 (x, z, t, dd, ee), 7, 10, 11, 12, 14, 17, 18, 22, 23, 30, 35, 38, 39, 41.
Triaged: none.

## Modelling choices and readings
* Times of day and voyage times are absolute minutes (`Nat`) from a midnight epoch; day windows ("15 dias") are day
  numbers; months are month indices. "No prazo de N horas" ends at trigger + N h, inclusive.
* Art. 3 x): «Período nocturno» = 22h to 7h. A minute `t` is nocturnal iff `t mod 1440 ≥ 1320 ∨ t mod 1440 < 420`.
  Art. 14 b) "escala ... apenas durante o período nocturno" is read as: every minute of [ATA, ATD) is nocturnal
  (`nightOnlyCall`, proved sound; such a call lasts at most 9 h).
* Art. 3 z): the share is a fraction (Portugal's distinct ships over the sum over all EU States and the Paris MOU
  region). Art. 9 b) / 11 compare a *number* of inspections and calls with that share; the decree does not say to
  which total the share is applied, so the resulting number of inspections (`quota`) is an input. Note only.
* Art. 7: the intervals and risk profiles are in annex II (not in this batch). Risk is an ordered level; a schedule is
  valid if the interval strictly grows as the risk falls and high-risk intervals are ≤ 6 months.
* Art. 10: "5 %"/"10 %" are exact (`missed*100 ≤ 5*total`). Missed inspections are counted net of art. 12 n.º 2
  (postponed and registered in THETIS) and art. 14 (anchorage excuses). Cliff: below 20 high-risk (resp. 10 other)
  Priority I ships, no missed inspection is tolerated. N.º 2 (priorities) is not decidable and left out.
* Art. 11: n.º 1 applies when Priority I calls exceed the quota, n.º 2 when Priority I + II calls are below it; between
  them the plain rule of art. 9 b) applies. Note (not a finding): read literally, the deeming rule of n.º 1 is inert:
  its condition (Priority I inspections ≥ quota) already satisfies art. 9 b) on its own (`art11_n1_implies_art9b`),
  and its 70 % floor is already implied by art. 10 (`art10_implies_70pct`). N.º 2 is a real relief.
* Art. 17: "com mais de 12 anos de idade" is read on age in months (> 144). "Não inspeccionados durante os últimos seis
  meses" and the factors of annex II are `Bool` inputs. Alínea c) adds to a)/b) only high-risk ships inspected within
  six months that have overriding/unexpected factors (`art17_c_adds_exactly`).
* Art. 18 n.º 1: the notification deadline is `max(ATD previous port, ETA − 72 h)` (`art18_deadline_eq_max`).
* Art. 22: "detido mais de duas vezes durante os 36 [24] meses anteriores" = at least 3 detentions whose month index is
  within the last 36 [24] months (month of decision included). N.º 2: the refusal applies once the ship has left the
  port of the third detention and the decision has been taken. The title speaks of "primeira e segunda recusa" but
  the text defines no second refusal (it is referred to in art. 23 n.º 1); the second refusal is an input there.
* Art. 23: before 24 months the refusal stands; at 24 months it may be revoked iff the four cumulative conditions of
  n.º 2 hold (`Bool` inputs: lists, RO recognition under Reg. 391/2009, company performance per annex II, annex IX
  points 3 to 9); otherwise it becomes permanent (n.º 3).
* Art. 30, 35, 38, 39: the decidable parts: cumulative conditions for proceeding to a repair yard, the 30-day
  maximum correction period, the 72 h validation, the 24 h rectification, the non-suspensive challenge, 1 April.
* Art. 41: frames in cents; negligence halves both limits (n.º 2). The attempt is "especialmente atenuada" (n.º 3);
  by DL 433/1982 art. 18 n.º 3 (read in the DB, defined locally) special attenuation halves both limits. Attempt is
  modelled only for intentional conduct. Distribution 60 % / 40 %: the State share is truncated to the cent and the
  DGRM takes the rest (rounding not stated). Note: 41 n.º 1 b) speaks of "não transmissão ... à DGRM das informações
  previstas no n.º 2 do artigo 18.º", while art. 18 n.º 2 obliges the port authority to enter them in SafeSeaNet;
  the mismatch is of wording only and is recorded here as a note. The articles 33 and 36 cited there are not read.

## Findings
* `art22_forceMajeure_black_not_grey`: depends on the reading. Art. 22 n.º 3 says «A alínea a) do
  n.º 1 não se aplica nas situações descritas no artigo 32.º», the cases of force majeure. Alínea a)
  is about the black list and b) about the grey one, of lower risk.
  - the exception is exhaustive: a grey-listed ship with three detentions is refused even in a case
    of force majeure, and a black-listed one in the same case is not;
  - art. 32, by which access «pode ser autorizado pelo capitão do porto em caso de força maior»,
    applies by itself to any ship refused under art. 22: the grey-listed one can be admitted too. No
    defect.

## Left out
Art. 3 definitions other than x, z, t, dd, ee (pure terminology); 10 n.º 2; 17 n.º 2 to 4 (duties without numbers);
18 n.º 2 ("de imediato"); 30 n.º 4, 5; 35 n.º 1 to 4; 38 n.º 1; 41 n.º 4, 6.
-/

namespace Law.Acts.DL_61_2012.P007

open Law

/-! ## Art. 3 — definitions with a decidable content -/

/-- Source: DL 61/2012 [decreto] art. 3 x) (vigor 2020-12-03). «Período nocturno» between 22 h and 7 h:
minute `t` (absolute, from a midnight epoch) is nocturnal. -/
def isNight (t : Nat) : Prop := t % 1440 ≥ 1320 ∨ t % 1440 < 420

instance (t : Nat) : Decidable (isNight t) := by unfold isNight; infer_instance

/-- Source: DL 61/2012 [decreto] art. 3 dd) ee) (vigor 2020-12-03). Ro-ro passenger ships and high-speed passenger craft
must carry "mais de 12 passageiros". -/
def carriesPassengersForDefinition (passengers : Nat) : Bool := passengers > 12

/-- Source: DL 61/2012 [decreto] art. 3 t) (vigor 2020-12-03). «Navio»: sea-going, non-national flag, to which at least
one convention of art. 4 applies. -/
def isNavio (seaGoing nationalFlag : Bool) (conventionsApplicable : Nat) : Bool :=
  seaGoing && !nationalFlag && conventionsApplicable ≥ 1

/-- Source: DL 61/2012 [decreto] art. 3 z) (vigor 2020-12-03). Portugal's inspection share as a fraction:
distinct ships calling at national ports over the sum of distinct ships calling in each Member State and the Paris MOU
region (Portugal's count is one of the summands). -/
structure QuotaShare where
  ptShips : Nat
  otherShips : Nat

def QuotaShare.num (q : QuotaShare) : Nat := q.ptShips
def QuotaShare.den (q : QuotaShare) : Nat := q.ptShips + q.otherShips

/-- The share never exceeds 1. -/
theorem quotaShare_le_one (q : QuotaShare) : q.num ≤ q.den := by
  simp [QuotaShare.num, QuotaShare.den]

/-! ## Art. 7 — periodic and additional inspections -/

/-- Source: DL 61/2012 [decreto] art. 7 a) (vigor 1900-01-01). A schedule of periodic-inspection intervals (months)
by risk level (higher = riskier) is admissible iff the interval grows as the risk falls and does not exceed six months
for high-risk profiles. -/
def validSchedule (interval : Nat → Nat) (highRisk : Nat → Bool) : Prop :=
  (∀ r₁ r₂, r₁ < r₂ → interval r₂ < interval r₁) ∧ (∀ r, highRisk r = true → interval r ≤ 6)

/-- Source: DL 61/2012 [decreto] art. 7 b) (vigor 1900-01-01). An additional inspection is due, regardless of the time
since the last periodic one: always with an overriding factor (ii.2A); with an unexpected factor (ii.2B) only if the
DGRM so decides on technical assessment. -/
def additionalInspection (overriding unexpected dgrmDecides : Bool) : Bool :=
  overriding || (unexpected && dgrmDecides)

/-- Under a valid schedule any level riskier than a high-risk one also has an interval below six months. -/
theorem riskier_than_high_lt_6 (interval : Nat → Nat) (hr : Nat → Bool) (h : validSchedule interval hr)
    (r r' : Nat) (hr_r : hr r = true) (hlt : r < r') : interval r' < 6 := by
  have := h.1 r r' hlt; have := h.2 r hr_r; omega

/-! ## Art. 12 and 14 — inspections that do not count as missed -/

/-- Source: DL 61/2012 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Admissible postponement of a Priority I inspection:
a) at the next national call, with no other EU / Paris MOU call in between and a delay ≤ 15 days; or b) in another
EU / Paris MOU port within 15 days, with that State's prior agreement. -/
structure Postponement where
  nextCallNational : Bool
  callsElsewhereMeanwhile : Bool
  delayDays : Nat
  inOtherPortWithinDays : Option Nat   -- days until the inspection in another EU / Paris MOU port
  otherStateAgreed : Bool

def Postponement.admissible (p : Postponement) : Bool :=
  (p.nextCallNational && !p.callsElsewhereMeanwhile && p.delayDays ≤ 15) ||
  (match p.inOtherPortWithinDays with
   | some d => d ≤ 15 && p.otherStateAgreed
   | none => false)

/-- Source: DL 61/2012 [decreto] art. 12 n.º 2 (vigor 1900-01-01). An admissible postponement registered in THETIS is
not counted as a missed inspection. -/
def Postponement.excuses (p : Postponement) (registeredThetis : Bool) : Bool :=
  p.admissible && registeredThetis

/-- Source: DL 61/2012 [decreto] art. 14 b) with art. 3 x) (vigor 1900-01-01). The call [ATA, ATD) lies wholly in one
nocturnal period: shifting time by 2 h, the night is [0, 540) of each day. -/
def nightOnlyCall (ata atd : Nat) : Bool :=
  (ata + 120) % 1440 < 540 && atd ≤ ata + (540 - (ata + 120) % 1440)

/-- `nightOnlyCall` is sound: every minute of the call is nocturnal. -/
theorem nightOnlyCall_sound (ata atd : Nat) (h : nightOnlyCall ata atd = true) :
    ∀ t, ata ≤ t → t < atd → isNight t := by
  intro t h1 h2
  simp [nightOnlyCall] at h
  unfold isNight
  omega

/-- A night-only call lasts at most nine hours. -/
theorem nightOnlyCall_le_9h (ata atd : Nat) (h : nightOnlyCall ata atd = true) : atd ≤ ata + 540 := by
  simp [nightOnlyCall] at h; omega

/-- Source: DL 61/2012 [decreto] art. 14 (vigor 1900-01-01). A missed inspection of a ship at anchorage is not counted
when: a) it is inspected in another EU / Paris MOU port or anchorage within 15 days; b) the call is only nocturnal or
too short, with the reason registered in THETIS; c) the DGRM finds a safety/environmental risk, reason registered. -/
structure AnchorageFacts where
  inspectedElsewhereWithinDays : Option Nat
  ata : Nat
  atd : Nat
  tooShort : Bool          -- "duração demasiado curta" (judgment)
  riskFound : Bool         -- DGRM assessment (judgment)
  registeredThetis : Bool

def AnchorageFacts.excuses (a : AnchorageFacts) : Bool :=
  (match a.inspectedElsewhereWithinDays with | some d => d ≤ 15 | none => false) ||
  ((nightOnlyCall a.ata a.atd || a.tooShort) && a.registeredThetis) ||
  (a.riskFound && a.registeredThetis)

/-! ## Art. 10 — tolerance of missed Priority I inspections -/

structure MissedInspection where
  highRisk : Bool
  postponement : Option (Postponement × Bool)   -- art. 12 facts and THETIS registration
  anchorage : Option AnchorageFacts              -- present iff the ship was at anchorage

/-- Art. 12 n.º 2 and art. 14 applied: does this missed inspection count? -/
def MissedInspection.counts (m : MissedInspection) : Bool :=
  !(match m.postponement with | some (p, r) => p.excuses r | none => false) &&
  !(match m.anchorage with | some a => a.excuses | none => false)

def countedMissed (hr : Bool) (ms : List MissedInspection) : Nat :=
  (ms.filter (fun m => m.counts && m.highRisk == hr)).length

/-- Source: DL 61/2012 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The annual obligation of art. 9 a) is met when the
missed inspections do not exceed 5 % of the high-risk and 10 % of the other Priority I ships calling. -/
def tolerance10 (missedHR totalHR missedOther totalOther : Nat) : Prop :=
  missedHR * 100 ≤ 5 * totalHR ∧ missedOther * 100 ≤ 10 * totalOther

def art10Fulfilled (totalHR totalOther : Nat) (ms : List MissedInspection) : Prop :=
  tolerance10 (countedMissed true ms) totalHR (countedMissed false ms) totalOther

/-- Cliff: with fewer than 20 high-risk Priority I ships, not a single counted miss is tolerated. -/
theorem art10_noMiss_below20 (mHR tHR mO tO : Nat) (h : tolerance10 mHR tHR mO tO) (ht : tHR < 20) : mHR = 0 := by
  unfold tolerance10 at h; omega

/-- Same cliff for the other Priority I ships below 10. -/
theorem art10_noMiss_below10 (mHR tHR mO tO : Nat) (h : tolerance10 mHR tHR mO tO) (ht : tO < 10) : mO = 0 := by
  unfold tolerance10 at h; omega

/-! ## Art. 11 — balance of inspection shares -/

structure Art11Facts where
  quota : Nat          -- number of inspections corresponding to Portugal's share (art. 3 z, art. 9 b)
  callsP1 : Nat
  callsP2 : Nat
  shipsP1 : Nat
  shipsP2 : Nat
  inspP1 : Nat
  inspP2 : Nat
  art9aMet : Bool      -- inspections required by art. 9 a) (with the art. 10 tolerance)

/-- Plain art. 9 b): Priority I + II inspections at least equal to the quota. -/
def art9b (f : Art11Facts) : Prop := f.inspP1 + f.inspP2 ≥ f.quota

/-- Source: DL 61/2012 [decreto] art. 11 n.º 1 and 2 (vigor 1900-01-01). Art. 9 b) deemed met: n.º 1 if Priority I calls
exceed the quota, with Priority I inspections ≥ quota and in any case ≥ 70 % of Priority I ships; n.º 2 if Priority I +
II calls are below the quota, with art. 9 a) met and ≥ 85 % of Priority II ships inspected; otherwise plain art. 9 b). -/
def art11Compliant (f : Art11Facts) : Prop :=
  if f.callsP1 > f.quota then f.inspP1 ≥ f.quota ∧ f.inspP1 * 100 ≥ 70 * f.shipsP1
  else if f.callsP1 + f.callsP2 < f.quota then f.art9aMet = true ∧ f.inspP2 * 100 ≥ 85 * f.shipsP2
  else art9b f

/-- Note: the deeming condition of n.º 1 already satisfies plain art. 9 b). -/
theorem art11_n1_implies_art9b (f : Art11Facts) (h : f.inspP1 ≥ f.quota) : art9b f := by
  unfold art9b; omega

/-- Note: compliance with art. 10 (≤ 5 % / ≤ 10 % missed) already gives ≥ 70 % of Priority I ships inspected. -/
theorem art10_implies_70pct (mHR tHR mO tO : Nat) (h : tolerance10 mHR tHR mO tO) (h1 : mHR ≤ tHR) (h2 : mO ≤ tO) :
    (tHR + tO - mHR - mO) * 100 ≥ 70 * (tHR + tO) := by
  unfold tolerance10 at h; omega

/-- N.º 2 is a real relief: it can be met while plain art. 9 b) fails. -/
theorem art11_n2_relief :
    ∃ f : Art11Facts, art11Compliant f ∧ ¬ art9b f :=
  ⟨⟨100, 10, 10, 10, 20, 10, 17, true⟩, by simp [art11Compliant], by simp [art9b]⟩

/-! ## Art. 17 — eligibility for an expanded inspection -/

inductive ShipType | passenger | oilTanker | gasCarrier | chemicalTanker | bulkCarrier | other
  deriving DecidableEq, Repr

def ShipType.listed : ShipType → Bool
  | .other => false
  | _ => true

structure ExpandedFacts where
  highRisk : Bool
  inspectedLast6Months : Bool
  type : ShipType
  ageMonths : Nat
  overridingOrUnexpected : Bool
  reinspectionAfterRefusal : Bool   -- refusal under art. 21 to 23

/-- "com mais de 12 anos de idade", on age in months. -/
def ExpandedFacts.oldListed (e : ExpandedFacts) : Bool := e.type.listed && e.ageMonths > 144

/-- Source: DL 61/2012 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Categories a) to d) eligible for an expanded
inspection. -/
def ExpandedFacts.eligible (e : ExpandedFacts) : Bool :=
  (e.highRisk && !e.inspectedLast6Months) ||
  e.oldListed ||
  ((e.highRisk || e.oldListed) && e.overridingOrUnexpected) ||
  e.reinspectionAfterRefusal

/-- Alínea c) adds to a), b), d) exactly the high-risk ships inspected within six months that show factors. -/
theorem art17_c_adds_exactly (e : ExpandedFacts) :
    e.eligible = ((e.highRisk && !e.inspectedLast6Months) || e.oldListed || e.reinspectionAfterRefusal ||
      (e.highRisk && e.inspectedLast6Months && e.overridingOrUnexpected)) := by
  cases h1 : e.highRisk <;> cases h2 : e.inspectedLast6Months <;> cases h3 : e.oldListed <;>
    cases h4 : e.overridingOrUnexpected <;> cases h5 : e.reinspectionAfterRefusal <;>
    simp [ExpandedFacts.eligible, h1, h2, h3, h4, h5]

/-! ## Art. 18 — notification of arrival -/

/-- Source: DL 61/2012 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Latest moment (minutes) for the master of an
eligible ship to notify: 72 h before ETA, or at departure from the previous port if the voyage is under 72 h. -/
def notificationDeadline (depPrev eta : Nat) : Nat :=
  if eta - depPrev < 72 * 60 then depPrev else eta - 72 * 60

def notifiedInTime (depPrev eta notifiedAt : Nat) : Bool := notifiedAt ≤ notificationDeadline depPrev eta

/-- The two branches join without a jump: the deadline is the later of departure and ETA − 72 h. -/
theorem art18_deadline_eq_max (depPrev eta : Nat) (h : depPrev ≤ eta) :
    notificationDeadline depPrev eta = max depPrev (eta - 72 * 60) := by
  unfold notificationDeadline; split <;> omega

/-! ## Art. 22 — refusal of access (black / grey list) -/

inductive FlagList | black | grey | white
  deriving DecidableEq, Repr

/-- Detentions (month indices) within the last `w` months up to `now`. -/
def detentionsWithin (w now : Nat) (dets : List Nat) : Nat :=
  (dets.filter (fun d => d ≤ now && now < d + w)).length

/-- Source: DL 61/2012 [decreto] art. 22 n.º 1 and 3 (vigor 2020-12-03). Refusal of access: black-listed flag and more
than two detentions in the previous 36 months (not in the situations of art. 32), or grey-listed flag and more than two
detentions in the previous 24 months. -/
def refused22 (flag : FlagList) (now : Nat) (dets : List Nat) (forceMajeure32 : Bool) : Bool :=
  match flag with
  | .black => detentionsWithin 36 now dets > 2 && !forceMajeure32
  | .grey => detentionsWithin 24 now dets > 2
  | .white => false

/-- Source: DL 61/2012 [decreto] art. 22 n.º 2 (vigor 2020-12-03). The refusal applies once the ship leaves the port of
the third detention and the refusal decision has been taken. -/
def refusalApplies22 (refused leftPortOfThirdDetention decisionTaken : Bool) : Bool :=
  refused && leftPortOfThirdDetention && decisionTaken

theorem detentionsWithin_mono (w w' now : Nat) (dets : List Nat) (h : w ≤ w') :
    detentionsWithin w now dets ≤ detentionsWithin w' now dets := by
  unfold detentionsWithin
  induction dets with
  | nil => simp
  | cons d ds ih =>
    simp only [List.filter_cons]
    by_cases h1 : (d ≤ now && now < d + w) = true
    · have h2 : (d ≤ now && now < d + w') = true := by simp at h1 ⊢; omega
      simp [h1, h2]; omega
    · by_cases h2 : (d ≤ now && now < d + w') = true
      · simp [h1, h2]; omega
      · simp [h1, h2]; omega

/-- Outside force majeure, a black-listed flag is refused whenever the grey-listed one would be. -/
theorem art22_black_covers_grey (now : Nat) (dets : List Nat) (h : refused22 .grey now dets false = true) :
    refused22 .black now dets false = true := by
  simp [refused22] at h ⊢
  have := detentionsWithin_mono 24 36 now dets (by omega); omega

/-- Finding that depends on the reading: if the exception of art. 22 n.º 3 is exhaustive, in a case
of force majeure (art. 32) the same detention record leads to refusal under the grey list and not
under the black one, the worse of the two. No defect if art. 32 applies by itself to both. -/
theorem art22_forceMajeure_black_not_grey :
    refused22 .grey 30 [10, 20, 30] true = true ∧ refused22 .black 30 [10, 20, 30] true = false := by
  decide

/-! ## Art. 23 — third refusal -/

/-- Source: DL 61/2012 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Any detention in an EU port or anchorage after the
second refusal leads to refusal of access to all national ports and anchorages. -/
def thirdRefusal (secondRefusalIssued detainedAfterInEU : Bool) : Bool :=
  secondRefusalIssued && detainedAfterInEU

inductive ThirdRefusalStatus | inForce | revocable | permanent
  deriving DecidableEq, Repr

/-- Source: DL 61/2012 [decreto] art. 23 n.º 2 and 3 (vigor 1900-01-01). Before 24 months from issue the refusal is in
force; at the end of 24 months it may be revoked only if a) to d) hold cumulatively, otherwise it becomes permanent. -/
def thirdRefusalStatus (monthsSinceIssue : Nat) (notListed roRecognised highPerformanceCompany annexIX : Bool) :
    ThirdRefusalStatus :=
  if monthsSinceIssue < 24 then .inForce
  else if notListed && roRecognised && highPerformanceCompany && annexIX then .revocable
  else .permanent

/-- No revocation is possible before 24 months, whatever the conditions. -/
theorem art23_no_revocation_before_24 (m : Nat) (a b c d : Bool) (h : m < 24) :
    thirdRefusalStatus m a b c d = .inForce := by
  simp [thirdRefusalStatus, h]

/-- Missing any single condition at 24 months makes the refusal permanent. -/
theorem art23_any_missing_permanent (m : Nat) (a b c d : Bool) (h : 24 ≤ m) (hm : (a && b && c && d) = false) :
    thirdRefusalStatus m a b c d = .permanent := by
  have : ¬ m < 24 := by omega
  simp [thirdRefusalStatus, this, hm]

/-! ## Art. 30 — follow-up to detentions -/

/-- Source: DL 61/2012 [decreto] art. 30 n.º 1 and 2 (vigor 2015-02-07). The DGRM may let the ship proceed to the
nearest appropriate repair yard only if the deficiencies cannot be corrected in port, the voyage is safe (judgment),
and the conditions of the flag State and of the yard State are respected. -/
def mayProceedToYard (notCorrectableInPort safeVoyage flagAndYardConditions : Bool) : Bool :=
  notCorrectableInPort && safeVoyage && flagAndYardConditions

/-- Source: DL 61/2012 [decreto] art. 30 n.º 3 (vigor 2015-02-07). For an art. 25 n.º 6 deficiency, a correction period
imposed by the DGRM may not exceed 30 days. -/
def correctionPeriodOk (days : Nat) : Bool := days ≤ 30

/-! ## Art. 35, 38, 39 — information deadlines -/

/-- Source: DL 61/2012 [decreto] art. 35 n.º 5 (vigor 1900-01-01). The DGRM validates inspection data for publication in
THETIS within 72 hours (minutes) of their entry. -/
def validationInTime (enteredAt validatedAt : Nat) : Bool := validatedAt ≤ enteredAt + 72 * 60

/-- Source: DL 61/2012 [decreto] art. 38 n.º 2 b) (vigor 1900-01-01). Published information is rectified within 24 hours
(minutes) of the decision annulling the detention or refusal of access. -/
def rectificationInTime (annulledAt rectifiedAt : Nat) : Bool := rectifiedAt ≤ annulledAt + 24 * 60

/-- Source: DL 61/2012 [decreto] art. 38 n.º 3 (vigor 1900-01-01). A challenge does not suspend the detention or refusal:
the decision applies whatever the state of the challenge. -/
def decisionApplies (decided : Bool) (_challengePending : Bool) : Bool := decided

/-- Source: DL 61/2012 [decreto] art. 39 (vigor 1900-01-01). Annex XIII data are delivered to the Commission by 1 April
of each year. -/
def art39InTime (year : Nat) (delivered : Date) : Bool :=
  delivered.y < year || (delivered.y == year && decide (delivered ≤ ⟨year, 4, 1⟩))

/-! ## Art. 41 — coimas -/

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

inductive Infraction
  | a_masterNotification18 | b_portAuthorityInfo | c_conventionBreachDetention | d_continuedOperations
  | e_falseForceMajeureInfo | f_pilotNoReport
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: DL 61/2012 [decreto] art. 41 n.º 1 (vigor 2015-02-07). Frame for every infraction a) to f), cents:
2 200 € to 3 700 € (singular), 10 000 € to 44 000 € (colectiva). -/
def frame41 (_i : Infraction) : Person → Frame
  | .singular => ⟨220000, 370000⟩
  | .colectiva => ⟨1000000, 4400000⟩

def halve (f : Frame) : Frame := ⟨f.lo / 2, f.hi / 2⟩

/-- Source: DL 433/1982 [corpo] art. 18 n.º 3 (vigor 1995-10-01). Special attenuation halves both limits of the coima. -/
def speciallyAttenuated (f : Frame) : Frame := halve f

/-- Source: DL 61/2012 [decreto] art. 41 n.º 2 and 3 (vigor 2015-02-07). Negligence halves both limits; the attempt
(intentional) carries the frame of the completed offence specially attenuated. -/
def frameApplicable (i : Infraction) (p : Person) (negligent attempt : Bool) : Frame :=
  if negligent then halve (frame41 i p)
  else if attempt then speciallyAttenuated (frame41 i p)
  else frame41 i p

/-- Source: DL 433/1982 [corpo] art. 17 n.º 1 to 3 (vigor 2002-01-01). Default maxima, cents: 3 740,98 € / 44 891,81 €
(dolo), 1 870,49 € / 22 445,91 € (negligence). -/
def rgcoMax : Person → Bool → Cents
  | .singular, false => 374098
  | .colectiva, false => 4489181
  | .singular, true => 187049
  | .colectiva, true => 2244591

/-- All frames are non-empty. -/
theorem art41_nonempty (i : Infraction) (p : Person) (n a : Bool) :
    (frameApplicable i p n a).lo ≤ (frameApplicable i p n a).hi := by
  cases i <;> cases p <;> cases n <;> cases a <;> decide

/-- Every maximum of art. 41 stays below the general maxima of the RGCO. -/
theorem art41_within_rgco (i : Infraction) (p : Person) (n : Bool) :
    (frameApplicable i p n false).hi ≤ rgcoMax p n := by
  cases i <;> cases p <;> cases n <;> decide

/-- Negligence and attempt give the same frame. -/
theorem art41_negligence_eq_attempt (i : Infraction) (p : Person) :
    frameApplicable i p true false = frameApplicable i p false true := by
  cases i <;> cases p <;> rfl

/-- Source: DL 61/2012 [decreto] art. 41 n.º 5 (vigor 2015-02-07). Proceeds: 60 % to the State (truncated to the cent,
rounding not stated), 40 % (the rest) to the DGRM. -/
def splitProceeds (amount : Nat) : Nat × Nat :=
  (amount * 60 / 100, amount - amount * 60 / 100)

theorem splitProceeds_total (amount : Nat) : (splitProceeds amount).1 + (splitProceeds amount).2 = amount := by
  simp [splitProceeds]; omega

end Law.Acts.DL_61_2012.P007
