import Law.Common

/-!
# DLR 13/2024/A (Azores regional statute of volunteer firefighters), batch 007

## Articles formalized
DLR 13/2024/A arts. 5 (education majorações, capped at 50 % / 25 % of the Azores RMMG; 50 % ATL reimbursement),
8 (eligibility for priority access to care homes: 15 years of service and need), 9 (10 % housing majoração, not
cumulable), 10 (50 % of pension contributions, ceiling 15 000 €), 13 (annual exams in the first semester,
extraordinary inspections, transfer to reserve on incapacity), 15 (yearly extraordinary support = 50 % of the Azores
RMMG), 16 (50 % reduction of fees, free entry to regional cultural spaces), 17 (more than one year of leave ->
reserve), 21 / 23 (career quotas 25 % / 30 % of the approved staff), 26 (disciplinary competence; 15-day appeal,
10-day decision), 28 (uniform plan within 180 days of entry into force), 28-A (regulation within 60 days of entry
into force).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); amounts derived from a rate are returned exactly in
  `scaled` units (10⁻⁵ cent). The Azores RMMG is a parameter.
* Art. 5 n.º 1: which n.º of DL 241/2007 art. 6 a regalia falls under is an input (`Regalia`); this module states
  nothing about the content of DL 241/2007. "no limite, a 50 %" is read as a ceiling; by n.º 2 the base is the
  amount actually paid and not reimbursed, so the majoração = min(paid - reimbursed, cap).
* Art. 9 n.º 2 "não é cumulável": read as granting the better of the two majorações, never both
  (`housingTotal`). The text does not say which prevails; this is a reading.
* Art. 13 n.º 3 / art. 17: "há mais de 12 meses" and "ultrapasse um ano" are strict, calendar months/years
  (day clamped to month end via a local `addMonths`).
* Art. 26 n.º 3: the 15 and 10 days are counted as elapsed days from the trigger; whether they are working days
  (CPA) is outside this article, so the count is the caller's.
* Arts. 28 / 28-A: the act was published 2024-11-29 (DB header) and, by art. 30 (read from the DB), enters into force
  the day after: 2024-11-30.

## Notes (not findings)
* Art. 28-A (added by DLR 10/2025/A, vigor 2025-02-13) sets "60 dias após a sua entrada em vigor"; counted from the
  entry into force of DLR 13/2024/A this expired on 2025-01-29, before art. 28-A itself was in force
  (`art28A_deadline_before_own_vigor`). An internal deadline on the Government with no sanction: noted, not a finding.
* Art. 8 n.º 1 speaks of "bombeiros voluntários", n.º 2 of "todos os bombeiros" plus association officers and
  FBRAA bodies; n.º 2 is read as the operative eligibility list.
* Art. 10 n.º 5 calls the pension support "majorações": copied from art. 5 n.º 6, changes nothing.
* Arts. 21 n.º 2 + 23 n.º 2 together allow at most 55 % of the approved staff in the two careers (`quotas_combined`).

## Left out
Art. 5 n.os 3-7 and art. 10 n.os 2-6 (filing and payment procedure), art. 13 n.os 2, 4, 5 (vaccination, who pays,
protocol), art. 16 n.º 3 is folded in as the identification condition, arts. 21 n.º 1 / 23 n.º 1 (competence to
approve the regulations). Art. 5 n.º 9 and art. 15: "termos e condições" left to a regional regulatory decree.
-/

namespace Law.Acts.DLR_13_2024_A.P007

open Law

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-- Calendar-month addition, day clamped to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 5 — education majorações -/

/-- Which paragraph of DL 241/2007 art. 6 the regalia was granted under (an input). -/
inductive Regalia where
  | n3 | n5 | n6c | n7 | n8 | other
  deriving DecidableEq, Repr

/-- Source: DLR 13/2024/A [corpo] art. 5 n.º 1 (vigor 2025-02-13). Ceiling rate: 50 % of the RMMG for
regalias of n.os 3, 5 and 6 c), 25 % for n.os 7 and 8, none otherwise. -/
def art5CapRate : Regalia → Rate
  | .n3 | .n5 | .n6c => 50000
  | .n7 | .n8 => 25000
  | .other => 0

/-- Source: DLR 13/2024/A [corpo] art. 5 n.º 1 a) b) n.º 2 (vigor 2025-02-13). Majoração (scaled units): the
amount actually paid and not reimbursed, up to the ceiling on the Azores RMMG at the start of the school year;
zero unless the firefighter benefited under DL 241/2007 art. 6 n.º 11. -/
def art5Majoracao (benefitedN11 : Bool) (r : Regalia) (rmmgAzores paid reimbursed : Cents) : Int :=
  if benefitedN11 then
    max 0 (min ((paid - reimbursed) * full) (scaled rmmgAzores (art5CapRate r)))
  else 0

/-- Source: DLR 13/2024/A [corpo] art. 5 n.º 8 (vigor 2025-02-13). Access is open to any number of descendants
and may be enjoyed simultaneously with the firefighter: the only condition is being a descendant or the
firefighter himself. -/
def art5BeneficiaryAdmitted (isFirefighter isDescendant : Bool) (_otherBeneficiaries : Nat) : Bool :=
  isFirefighter || isDescendant

/-- Source: DLR 13/2024/A [corpo] art. 5 n.º 9 (vigor 2025-02-13). ATL reimbursement (scaled units): 50 % of
the expenses, for volunteers of the command and active staff only. -/
def art5AtlReimbursement (commandOrActive volunteer : Bool) (expenses : Cents) : Int :=
  if commandOrActive && volunteer then scaled expenses 50000 else 0

theorem art5_never_exceeds_net_paid (b : Bool) (r : Regalia) (rm p q : Cents) (h : 0 ≤ p - q) :
    art5Majoracao b r rm p q ≤ (p - q) * full := by
  unfold art5Majoracao full
  unfold Cents at *
  cases b <;> simp only [Bool.false_eq_true, ↓reduceIte] <;> omega

/-- The 25 % ceiling is half the 50 % ceiling. -/
theorem art5_caps_ratio (rm : Cents) :
    scaled rm (art5CapRate .n3) = 2 * scaled rm (art5CapRate .n7) := by
  simp only [scaled, art5CapRate]; omega

/-- A fully reimbursed fee yields no majoração. -/
theorem art5_reimbursed_gives_zero (b : Bool) (r : Regalia) (rm p : Cents) :
    art5Majoracao b r rm p p = 0 := by
  unfold art5Majoracao full scaled
  cases b <;> simp only [Bool.false_eq_true, ↓reduceIte] <;> omega

/-! ## Art. 8 — priority access to care homes -/

/-- Persons listed in art. 8 n.º 2. -/
inductive Art8Person where
  | firefighter | associationOfficer | fbraaOfficer | other
  deriving DecidableEq, Repr

/-- Source: DLR 13/2024/A [corpo] art. 8 n.º 2 (vigor 1900-01-01). Eligible: a listed person with at least 15
years of good behaviour and effective service who proves material and family need. -/
def art8Eligible (p : Art8Person) (yearsGoodService : Nat) (provesNeed : Bool) : Bool :=
  p != .other && 15 ≤ yearsGoodService && provesNeed

/-! ## Art. 9 — housing majoração -/

/-- Source: DLR 13/2024/A [corpo] art. 9 n.º 1 (vigor 1900-01-01). 10 % of the housing benefit granted
(scaled units), for firefighters of Azores-based associations applying to regional housing programmes. -/
def art9Majoracao (azoresAssociation : Bool) (benefit : Cents) : Int :=
  if azoresAssociation then scaled benefit 10000 else 0

/-- Source: DLR 13/2024/A [corpo] art. 9 n.º 2 (vigor 1900-01-01). Not cumulable with another housing
majoração under special legislation: the better one is granted, never both (reading). `other` is in scaled units. -/
def housingTotal (azoresAssociation : Bool) (benefit : Cents) (other : Int) : Int :=
  benefit * full + max (art9Majoracao azoresAssociation benefit) other

theorem art9_no_stacking (b : Cents) (o : Int) (hb : 0 < b) (ho : 0 < o) :
    housingTotal true b o < b * full + art9Majoracao true b + o := by
  unfold housingTotal art9Majoracao scaled full
  unfold Cents at *
  simp only [↓reduceIte, Int.max_def]
  split <;> omega

/-! ## Art. 10 — pension service-time bonus -/

/-- Source: DLR 13/2024/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Ceiling of the support: 15 000 €. -/
def art10Ceiling : Cents := 1500000

/-- Source: DLR 13/2024/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Support (scaled units): 50 % of the
contributions borne, at most 15 000 €, for volunteers with the DL 241/2007 art. 10 bonus. -/
def art10Support (hasBonus : Bool) (contributions : Cents) : Int :=
  if hasBonus then min (scaled contributions 50000) (art10Ceiling * full) else 0

/-- The ceiling binds exactly from 30 000 € of contributions. -/
theorem art10_ceiling_binds_iff (c : Cents) :
    art10Support true c = art10Ceiling * full ↔ 3000000 ≤ c := by
  unfold art10Support scaled art10Ceiling full
  unfold Cents at *
  simp only [↓reduceIte]; omega

theorem art10_monotone (c d : Cents) (h : c ≤ d) : art10Support true c ≤ art10Support true d := by
  unfold art10Support scaled art10Ceiling full
  unfold Cents at *
  simp only [↓reduceIte]; omega

/-! ## Art. 13 — medical surveillance -/

/-- Source: DLR 13/2024/A [corpo] art. 13 n.º 1 (vigor 1900-01-01). The annual exam of year `y` is on time
when held in the first semester of that year. -/
def art13ExamOnTime (y : Nat) (exam : Date) : Bool :=
  exam.y == y && 1 ≤ exam.m && exam.m ≤ 6

/-- Situations listed in art. 13 n.º 3. -/
inductive Art13Situation where
  | traineeAdmission | readmission | mobility
  | reserve (since : Date)
  | none
  deriving DecidableEq, Repr

/-- Source: DLR 13/2024/A [corpo] art. 13 n.º 3 (vigor 1900-01-01). Extraordinary inspection required before
admission as trainee, readmission, mobility, or for reserve members of more than 12 months at `today`. -/
def art13ExtraordinaryRequired (s : Art13Situation) (today : Date) : Bool :=
  match s with
  | .traineeAdmission | .readmission | .mobility => true
  | .reserve since => decide (addMonths since 12 < today)
  | .none => false

/-- Source: DLR 13/2024/A [corpo] art. 13 n.º 6 (vigor 1900-01-01). Incapacity found at the inspection on
health grounds moves the volunteer to the reserve. -/
def art13ToReserve (incapableOnHealthGrounds : Bool) : Bool := incapableOnHealthGrounds

/-- Exactly 12 months in reserve is not enough ("há mais de"). -/
example : art13ExtraordinaryRequired (.reserve ⟨2025, 3, 1⟩) ⟨2026, 3, 1⟩ = false := by decide
example : art13ExtraordinaryRequired (.reserve ⟨2025, 3, 1⟩) ⟨2026, 3, 2⟩ = true := by decide

/-! ## Art. 15 — extraordinary support -/

/-- Source: DLR 13/2024/A [corpo] art. 15 n.º 1 n.º 2 (vigor 2025-02-13). Yearly non-salary support (scaled
units): 50 % of the Azores RMMG, for volunteers serving Azores humanitarian associations. -/
def art15Support (volunteerAzoresAssociation : Bool) (rmmgAzores : Cents) : Int :=
  if volunteerAzoresAssociation then scaled rmmgAzores 50000 else 0

/-- The yearly support equals the art. 5 n.º 1 a) ceiling. -/
theorem art15_eq_art5_cap (rm : Cents) : art15Support true rm = scaled rm (art5CapRate .n3) := rfl

/-! ## Art. 16 — other benefits -/

/-- Source: DLR 13/2024/A [corpo] art. 16 n.º 1 n.º 3 (vigor 1900-01-01). Fee payable (scaled units) to a body
under Government tutelage: half the fee when the firefighter identifies himself with the card, else the full fee. -/
def art16FeePayable (identified : Bool) (fee : Cents) : Int :=
  if identified then scaled fee 50000 else fee * full

/-- Source: DLR 13/2024/A [corpo] art. 16 n.º 2 n.º 3 (vigor 1900-01-01). Free entry to regional cultural and
science spaces, with identification, except private events or events outside the space's usual activities. -/
def art16FreeEntry (identified privateEvent unusualEvent : Bool) : Bool :=
  identified && !privateEvent && !unusualEvent

/-! ## Art. 17 — leave -/

/-- Source: DLR 13/2024/A [corpo] art. 17 (vigor 1900-01-01). A firefighter whose leave exceeds one year
(started `start`, still on leave at `today`) passes automatically to the reserve. -/
def art17ToReserve (start today : Date) : Bool :=
  decide (addMonths start 12 < today)

/-! ## Arts. 21 and 23 — career quotas -/

/-- Source: DLR 13/2024/A [corpo] art. 21 n.º 2 (vigor 1900-01-01). Officer career within 25 % of the approved
staff. -/
def art21QuotaOk (officers staff : Nat) : Bool := 100 * officers ≤ 25 * staff

/-- Source: DLR 13/2024/A [corpo] art. 23 n.º 2 (vigor 1900-01-01). Specialist career within 30 % of the
approved staff. -/
def art23QuotaOk (specialists staff : Nat) : Bool := 100 * specialists ≤ 30 * staff

theorem quotas_combined (o s n : Nat) (h1 : art21QuotaOk o n = true) (h2 : art23QuotaOk s n = true) :
    100 * (o + s) ≤ 55 * n := by
  unfold art21QuotaOk at h1; unfold art23QuotaOk at h2
  simp only [decide_eq_true_eq] at h1 h2; omega

/-- With a staff of 10, at most 2 officers (2.5 rounds down). -/
example : art21QuotaOk 2 10 = true ∧ art21QuotaOk 3 10 = false := by decide

/-! ## Art. 26 — disciplinary competence -/

/-- Who decides on the commander's disciplinary penalty and the appeal. -/
inductive Authority where
  | presidentSRPCBA | regionalMinister
  deriving DecidableEq, Repr

/-- Source: DLR 13/2024/A [corpo] art. 26 n.º 1 n.º 2 (vigor 1900-01-01). Penalties on the commander are applied
by the SRPCBA president; the optional hierarchical appeal goes to the regional minister. -/
def art26Authority (appeal : Bool) : Authority :=
  if appeal then .regionalMinister else .presidentSRPCBA

/-- Source: DLR 13/2024/A [corpo] art. 26 n.º 3 (vigor 1900-01-01). The appeal is timely within 15 days. -/
def art26AppealTimely (daysElapsed : Nat) : Bool := daysElapsed ≤ 15

/-- Source: DLR 13/2024/A [corpo] art. 26 n.º 3 (vigor 1900-01-01). The minister decides within 10 days. -/
def art26DecisionTimely (daysElapsed : Nat) : Bool := daysElapsed ≤ 10

/-! ## Arts. 28 and 28-A — implementing acts -/

/-- Source: DLR 13/2024/A [corpo] art. 30 (vigor 1900-01-01). Entry into force: the day after publication
(published 2024-11-29). -/
def entryIntoForce : Date := Date.addDays ⟨2024, 11, 29⟩ 1

/-- Source: DLR 13/2024/A [corpo] art. 28 (vigor 1900-01-01). Deadline for the uniform/insignia plan portaria:
180 days from entry into force. -/
def art28Deadline : Date := Date.addDays entryIntoForce 180

/-- Source: DLR 13/2024/A [corpo] art. 28-A (vigor 2025-02-13). Deadline to regulate the act: 60 days after its
entry into force. -/
def art28ADeadline : Date := Date.addDays entryIntoForce 60

/-- Vigor of art. 28-A as added by DLR 10/2025/A (DB `vigor`). -/
def art28AVigor : Date := ⟨2025, 2, 13⟩

theorem art28_deadline_value : art28Deadline = ⟨2025, 5, 29⟩ := by decide +kernel

/-- Art. 28-A's 60-day deadline had already run out when art. 28-A entered into force. -/
theorem art28A_deadline_before_own_vigor :
    art28ADeadline = ⟨2025, 1, 29⟩ ∧ art28ADeadline < art28AVigor := by decide +kernel

end Law.Acts.DLR_13_2024_A.P007
