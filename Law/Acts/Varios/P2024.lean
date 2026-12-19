import Law.Common

/-!
# Varios batch 2024 — DL 96/2026, DL 110-A/2026, DRR 16/2011/A, DRR 11/2013/A (guarda-florestal),
# DRR 27/2021/A, Despachos 2384-A/2015, 4837/2026, 11837/2026

All text read from `data/dre.sqlite3` in this session.

## Articles formalized
* `DL 96/2026 [decreto] art. 8` — entry into force 60 days after publication (DR 2026-05-04, from the DB
  header) and the later effect date 2026-12-04 for arts. 3.º and 4.º (`dl96EntryIntoForce`, `dl96Art34Effects`).
* `DL 96/2026 [decreto] art. 7` — 60-day transitional deadline, from entry into force, for the staff
  performing animal killing to apply for the DGAV authorization (`dl96AuthDeadline`).
* `DL 110-A/2026 [decreto] art. 2` — scope (`Entity`, `Applicant`, `inScope`).
* `DL 110-A/2026 [decreto] art. 3` — the IMT support (n.os 1–5) and the IFAP agri-food support (n.º 6):
  who gets which (`imtSupportLiteral`, `imtSupportBroad`, `ifapSupport`), the annex amount per vehicle
  (`annexFuel`, `annexAdBlue`, `perVehicleSupport`; annex read from the DB, `[anexo] art. Anexo`),
  the 60-day application window, first-come allocation up to the budget (`grantQueue`), and the
  30-day voluntary repayment / legal interest on undue payments (`coerciveRecovery`, `interestDays`).
* `DL 110-A/2026 [decreto] art. 4` — the two budgets (30 M€ and 500 000 €).
* `DL 110-A/2026 [decreto] art. 6` — deferral of Social Security contributions (May–July 2026 → Aug–Oct),
  eligibility, three equal instalments, 10 working-day window to request instalments.
* `DRR 16/2011/A [corpo] art. 1` — when the Azores user charge is due, and its ceiling (one third of the
  SRS price list).
* `DRR 11/2013/A [anexo3] arts. 2, 3, 6, 14` — guarda-florestal career: recruitment age/education,
  probation, access to mestre-florestal, the two six-month course phases, notice for schedule changes,
  monthly weekend rest, and the level-15 transition rule.
* `DRR 27/2021/A [anexo] arts. 4 (n.º 1), 7` — three-member board; extraordinary meetings at the request
  of a majority; no abstentions.
* `Despacho 2384-A/2015 [corpo] arts. 2, 4` — documents required for the group-120 certification by
  origin group; 5 working-day complaint; the 180-day experience requirement, independent of hours.
* `Despacho 4837/2026 [decreto] art. 17` — eligibility for 3.º grau intermediate management posts.
* `Despacho 11837/2026 [corpo] arts. 4, 6, 8` — requirements for delegated bodies / natural persons, the
  two-year cooling-off conflicts, provisional delegation (≤ 12 months, one extension ≤ 12 months),
  five-year record retention.

## Modelling choices
* Day periods are counted with the start day excluded (`Date.addDays start n`). Months/years are counted
  by calendar (`plusYears` keeps month and day; 29 February is not special-cased).
* "Idade igual ou inferior a 30 anos, completados no ano de abertura" is read as
  `openingYear − birthYear ≤ 30` (age reached during that year).
* Judgment facts ("competência técnica", "adequado", "devidamente fundamentados", "motivo não imputável")
  are named `Bool` inputs. Working days are an input count (no holiday calendar).
* `grantQueue` reads art. 3 n.º 3 ("por ordem de submissão ... até ao limite da dotação") as stopping at
  the first validated application that no longer fits.
* Interest (art. 3 n.º 5) is the legal rate, a parameter; the statute fixes only the start (end of the
  voluntary-repayment period) and the end (full repayment), which is what `interestDays` encodes.

## Theorems
* `annex_liters_times_price`: each annex amount is litres × €/litre (the table is internally consistent).
* `perVehicleSupport_monotone`: the per-vehicle amount never decreases with vehicle weight.
* `imt_budget_vehicles`, `ifap_budget_vehicles`: the 30 M€ budget covers at most 65 530 vehicles in the
  heaviest class with AdBlue, the 500 000 € budget at most 1 092.
* `grantQueue_le_budget`: allocation never exceeds the budget.
* `deferral_months`: n.º 1 ("três meses") and n.º 3 (August–October) agree month by month.
* `equal_instalments_iff`: three equal instalments in cents exist iff the total is divisible by 3.
* `dl110_deadline`, `dl96_dates`: concrete dates of the windows.
* `transition_principal_total`, `transition_mestre_high_uncovered`: level-15 split.
* `course_fills_probation`: the two six-month phases equal the one-year probation in which the course runs.
* `provisional_total_le_24`: a provisional delegation can never last more than 24 months.
* `experience_hours_irrelevant`.

## Findings (reading-dependent)
1. DL 110-A/2026 art. 2 n.º 2 a) brings tow-truck ("pronto-socorro") operators into the decree's scope,
   but art. 3 n.º 6 covers only b)–f), art. 6 n.º 1 only operators of art. 2 n.º 1, and art. 3 n.º 1 creates
   the IMT support "no setor dos transportes de mercadorias por conta de outrem". Read literally, no
   measure reaches them (`towTruck_no_measure_literal`); only if "operadores abrangidos" in art. 3 n.º 2
   extends n.º 1 do they get the annex amount (`towTruck_readings_differ`).
2. DRR 11/2013/A anexo III art. 14 n.º 2 exempts transitioned guardas, "para efeitos de acesso à categoria
   de mestre-florestal", from "o curso de formação específico previsto no n.º 2 do artigo 2.º" — the
   integration course. Access (art. 2 n.º 4) uses a different course (the one of art. 3 n.º 5). Read
   literally, the exemption leaves the access requirements unchanged (`exemption_literal_void`); only under
   the reading that it targets the access course does it change anything (`exemption_readings_differ`).

## Notes (not findings)
* Annex: the 3 500–7 500 kg and 7 500–35 000 kg classes get the same fuel amount (900 l, 270 €); only the
  AdBlue amounts differ. The annex heading says "a que se refere o n.º 1 do artigo 3.º" though n.º 6 also uses it.
* Art. 6 n.º 4 "três prestações mensais sucessivas e iguais" cannot be exactly equal in cents unless the
  total is a multiple of 3 cents (`equal_instalments_iff`); harmless rounding.
* DRR 11/2013/A anexo III art. 14: current mestres-florestais (not "principal") earning at or above level 15
  are covered by neither n.º 1 nor n.º 3; since the category mestre-florestal continues in the career, they
  simply keep it. n.º 4 ("transições referidas no número anterior") literally covers only n.º 3.
  n.º 2 counts "12 anos na carreira" where art. 2 n.º 4 counts "12 anos na categoria".
* Despacho 2384-A/2015 art. 2 n.º 7: b) and d) are "quando aplicável", c) is not, so read literally every
  applicant (including n.º 10 masters) needs the 110/220/330 initial-training certificate; modelled
  literally. n.os 10 and 11 cite the same Portaria provision (art. 5.º b) i) and art. 7.º n.º 3); not checked.
  Art. 2 n.º 7 e) requires "um ano de experiência", which art. 4 defines as 180 days of service.
* DL 96/2026: art. 7's deadline (2026-09-01) ends before arts. 3–4 take effect (2026-12-04), but the
  authorization it refers to (art. 31.º n.º 5 of DL 113/2013) is amended by art. 2 (read in the DB), which
  applies from entry into force; no conflict.

## Left out
DR 11/2012 arts. 3, 13; DRR 11/2013/A anexo arts. 51, 73; DRR 27/2021/A art. 27: organisational (triaged).
Despacho 11837/2026 art. 8 duties other than record retention are plain obligations (encoded as Bools).
-/

namespace Law.Acts.Varios.P2024

open Law

/-- Same month and day, `n` years later (used for "dois anos"). -/
def plusYears (d : Date) (n : Nat) : Date := ⟨d.y + n, d.m, d.d⟩

/-! ## DL 96/2026 (animals used for scientific purposes) -/

/-- Publication date of DL 96/2026 (DR n.º 85/2026, Série I de 2026-05-04, from the DB header). -/
def dl96Publication : Date := ⟨2026, 5, 4⟩

/-- Source: DL 96/2026 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def dl96EntryIntoForce : Date := dl96Publication.addDays 60

/-- Source: DL 96/2026 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Arts. 3.º and 4.º (annexes II and V of
DL 113/2013) produce effects only from 2026-12-04. -/
def dl96Art34Effects : Date := ⟨2026, 12, 4⟩

/-- Source: DL 96/2026 [decreto] art. 8 (vigor 1900-01-01). Date from which a given article of the decree
applies: arts. 3 and 4 from the special date, the rest from entry into force. -/
def dl96AppliesFrom (art : Nat) : Date :=
  if art = 3 ∨ art = 4 then dl96Art34Effects else dl96EntryIntoForce

/-- Source: DL 96/2026 [decreto] art. 7 (vigor 1900-01-01). Staff already performing animal killing must
apply for the art. 31.º n.º 5 authorization within 60 days of entry into force. -/
def dl96AuthDeadline : Date := dl96EntryIntoForce.addDays 60

/-- Source: DL 96/2026 [decreto] art. 7 (vigor 1900-01-01). A request filed on `d` by such staff is timely. -/
def dl96AuthTimely (d : Date) : Prop := d ≤ dl96AuthDeadline

instance (d : Date) : Decidable (dl96AuthTimely d) := inferInstanceAs (Decidable (d ≤ _))

theorem dl96_dates :
    dl96EntryIntoForce = ⟨2026, 7, 3⟩ ∧ dl96AuthDeadline = ⟨2026, 9, 1⟩ ∧
    dl96AuthDeadline < dl96Art34Effects := by decide +kernel

/-! ## DL 110-A/2026 (fuel/AdBlue support, April 2026) -/

/-- Source: DL 110-A/2026 [decreto] art. 8 (vigor 1900-01-01). Enters into force the day after publication
(DR n.º 107/2026, Suplemento, 2026-06-03); effects from 2026-04-01. -/
def dl110EntryIntoForce : Date := (⟨2026, 6, 3⟩ : Date).addDays 1

/-- Entity types of art. 2. -/
inductive Entity
  | hireHaulier      -- n.º 1: goods transport for hire, IMT-licensed
  | towTruck         -- n.º 2 a)
  | agriCoop         -- n.º 2 b)
  | coopOwnedFirm    -- n.º 2 c)
  | producerOrg      -- n.º 2 d)
  | fishIndustry     -- n.º 2 e)
  | aquaculture      -- n.º 2 f)
  deriving DecidableEq, Repr

structure Applicant where
  kind : Entity
  fossilFuel : Bool
  validInspection : Bool
  imtLicensedForHire : Bool
  /-- direct or indirect ownership by accredited cooperatives, basis points (10 000 = 100 %) -/
  coopOwnershipBp : Nat
  agriculturalActivity : Bool
  /-- recognized under Portaria 298/2019 -/
  recognizedPO : Bool

/-- Source: DL 110-A/2026 [decreto] art. 2 (vigor 1900-01-01). Scope: n.º 1 hauliers (fossil fuel, valid
inspection, IMT licence for hire); n.º 2 a) tow trucks (fossil fuel, valid inspection); b)–f). -/
def inScope (a : Applicant) : Bool :=
  match a.kind with
  | .hireHaulier => a.fossilFuel && a.validInspection && a.imtLicensedForHire
  | .towTruck => a.fossilFuel && a.validInspection
  | .agriCoop => true
  | .coopOwnedFirm => decide (a.coopOwnershipBp > 5000) && a.agriculturalActivity
  | .producerOrg => a.recognizedPO
  | .fishIndustry | .aquaculture => true

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Literal reading: the IMT support is
for the goods-transport-for-hire sector, i.e. art. 2 n.º 1 operators. -/
def imtSupportLiteral (a : Applicant) : Bool := a.kind == .hireHaulier && inScope a

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Broad reading: "os operadores abrangidos"
includes the tow-truck operators of art. 2 n.º 2 a). -/
def imtSupportBroad (a : Applicant) : Bool :=
  (a.kind == .hireHaulier || a.kind == .towTruck) && inScope a

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 6 (vigor 1900-01-01). IFAP per-vehicle support for own-account
agri-food transport, for the entities of art. 2 n.º 2 b) to f). -/
def ifapSupport (a : Applicant) : Bool :=
  (a.kind != .hireHaulier && a.kind != .towTruck) && inScope a

/-- Weight classes of the annex. -/
inductive WClass | upTo3500 | to7500 | below35000 | from35000
  deriving DecidableEq, Repr

/-- Source: DL 110-A/2026 [anexo] art. Anexo (vigor 1900-01-01). Weight classes: ≤ 3 500 kg; 3 500 < × ≤ 7 500;
7 500 < × < 35 000; ≥ 35 000. -/
def wclass (kg : Nat) : WClass :=
  if kg ≤ 3500 then .upTo3500 else if kg ≤ 7500 then .to7500
  else if kg < 35000 then .below35000 else .from35000

/-- Source: DL 110-A/2026 [anexo] art. Anexo (vigor 1900-01-01). Fuel: (litres/vehicle/month, cents/litre,
cents/vehicle/month). -/
def annexFuel : WClass → Nat × Nat × Int
  | .upTo3500 => (380, 30, 11400)
  | .to7500 => (900, 30, 27000)
  | .below35000 => (900, 30, 27000)
  | .from35000 => (2100, 20, 42000)

/-- Source: DL 110-A/2026 [anexo] art. Anexo (vigor 1900-01-01). AdBlue: (litres, cents/litre, cents). -/
def annexAdBlue : WClass → Nat × Nat × Int
  | .upTo3500 => (14, 30, 420)
  | .to7500 => (36, 30, 1080)
  | .below35000 => (54, 30, 1620)
  | .from35000 => (126, 30, 3780)

theorem annex_liters_times_price : ∀ c : WClass,
    ((annexFuel c).1 * (annexFuel c).2.1 : Int) = (annexFuel c).2.2 ∧
    ((annexAdBlue c).1 * (annexAdBlue c).2.1 : Int) = (annexAdBlue c).2.2 := by
  intro c; cases c <;> decide

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 1 (vigor 1900-01-01). One-off amount per vehicle for April
2026 (one month): annex fuel amount plus, for vehicles using AdBlue, the AdBlue amount. -/
def perVehicleSupport (kg : Nat) (usesAdBlue : Bool) : Cents :=
  (annexFuel (wclass kg)).2.2 + (if usesAdBlue then (annexAdBlue (wclass kg)).2.2 else 0)

theorem perVehicleSupport_monotone (k1 k2 : Nat) (b : Bool) (h : k1 ≤ k2) :
    perVehicleSupport k1 b ≤ perVehicleSupport k2 b := by
  unfold perVehicleSupport wclass
  cases b <;>
  · by_cases a1 : k1 ≤ 3500 <;> by_cases a2 : k1 ≤ 7500 <;> by_cases a3 : k1 < 35000 <;>
    by_cases b1 : k2 ≤ 3500 <;> by_cases b2 : k2 ≤ 7500 <;> by_cases b3 : k2 < 35000 <;>
    simp [a1, a2, a3, b1, b2, b3, annexFuel, annexAdBlue] <;> omega

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Application form within 60 days of
entry into force. -/
def applicationDeadline : Date := dl110EntryIntoForce.addDays 60

theorem dl110_deadline : dl110EntryIntoForce = ⟨2026, 6, 4⟩ ∧ applicationDeadline = ⟨2026, 8, 3⟩ := by
  decide +kernel

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Validated applications, in submission
order, are granted until the available budget is exhausted (stopping at the first that does not fit). -/
def grantQueue (budget : Cents) : List Cents → List Cents
  | [] => []
  | a :: as => if a ≤ budget then a :: grantQueue (budget - a) as else []

theorem grantQueue_le_budget (as : List Cents) : ∀ budget : Cents, 0 ≤ budget →
    (grantQueue budget as).foldr (· + ·) 0 ≤ budget := by
  induction as with
  | nil => intro b hb; simp only [Cents] at *; simp [grantQueue]; omega
  | cons a as ih =>
    intro b hb
    simp only [Cents] at *
    unfold grantQueue
    by_cases h : a ≤ b
    · simp only [Cents] at h
      simp only [h, if_true, List.foldr_cons]
      have := ih (b - a) (by omega)
      omega
    · simp [h]; omega

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 4 (vigor 1900-01-01). After notification for voluntary
repayment of an undue payment, recovery is coercive unless repaid within 30 days. -/
def coerciveRecovery (notification : Date) (repaid : Option Date) : Bool :=
  match repaid with
  | none => true
  | some r => decide (r.toDays > notification.toDays + 30)

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Days of legal interest on the undue
amount: from the end of the voluntary-repayment period until full repayment. -/
def interestDays (notification repayment : Date) : Nat :=
  repayment.toDays - (notification.toDays + 30)

/-- Source: DL 110-A/2026 [decreto] art. 3 n.º 5 (vigor 1900-01-01). Interest in 10⁻⁵ cent·day units per
year (legal rate `r` in milli-percent per year; the day basis is not stated). -/
def interestScaled (amount : Cents) (r : Rate) (notification repayment : Date) : Int :=
  scaled amount r * (interestDays notification repayment : Int)

theorem no_interest_if_voluntary (n r : Date) (h : coerciveRecovery n (some r) = false) :
    interestDays n r = 0 := by
  simp [coerciveRecovery] at h; unfold interestDays; omega

/-- Source: DL 110-A/2026 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Budget for the IMT support: 30 M€. -/
def imtBudget : Cents := 3000000000

/-- Source: DL 110-A/2026 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Maximum for the IFAP support (n.º 6):
500 000,00 €, from the Ministry of Finance central allocation. -/
def ifapBudget : Cents := 50000000

theorem imt_budget_vehicles :
    65530 * perVehicleSupport 35000 true ≤ imtBudget ∧ 65531 * perVehicleSupport 35000 true > imtBudget := by
  decide

theorem ifap_budget_vehicles :
    1092 * perVehicleSupport 35000 true ≤ ifapBudget ∧ 1093 * perVehicleSupport 35000 true > ifapBudget := by
  decide

/-- Source: DL 110-A/2026 [decreto] art. 6 n.os 1, 2 (vigor 1900-01-01). Deferral of contributions only for
art. 2 n.º 1 operators with regularized contributory and tax status at the date of the request. -/
def deferralEligible (a : Applicant) (regularized : Bool) : Bool :=
  a.kind == .hireHaulier && inScope a && regularized

/-- Source: DL 110-A/2026 [decreto] art. 6 n.os 1, 3 (vigor 1900-01-01). Contributions due in May, June, July
2026 are paid three months later (August, September, October), without default interest. -/
def deferredMonth (m : Nat) : Option Nat :=
  if m = 5 then some 8 else if m = 6 then some 9 else if m = 7 then some 10 else none

theorem deferral_months : ∀ m, 5 ≤ m → m ≤ 7 → deferredMonth m = some (m + 3) := by
  intro m h1 h2
  have : m = 5 ∨ m = 6 ∨ m = 7 := by omega
  rcases this with rfl | rfl | rfl <;> rfl

/-- Source: DL 110-A/2026 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Three successive, equal monthly
instalments adding up to the total. -/
def validInstalments (total a b c : Cents) : Prop := a = b ∧ b = c ∧ a + b + c = total

theorem equal_instalments_iff (total : Cents) :
    (∃ a b c, validInstalments total a b c) ↔ total % 3 = 0 := by
  unfold validInstalments
  constructor
  · rintro ⟨a, b, c, rfl, rfl, rfl⟩; simp only [Cents] at *; omega
  · intro h; simp only [Cents] at *; exact ⟨total / 3, total / 3, total / 3, rfl, rfl, by omega⟩

/-- Source: DL 110-A/2026 [decreto] art. 6 n.os 5, 6 (vigor 1900-01-01). Instalment request must be made
within 10 working days after the July notification (working days counted by the caller). -/
def instalmentRequestTimely (workingDaysAfterNotification : Nat) : Bool :=
  workingDaysAfterNotification ≤ 10

theorem towTruck_no_measure_literal (a : Applicant) (r : Bool) (h : a.kind = .towTruck) :
    imtSupportLiteral a = false ∧ ifapSupport a = false ∧ deferralEligible a r = false := by
  simp [imtSupportLiteral, ifapSupport, deferralEligible, h]

theorem towTruck_readings_differ :
    ∃ a : Applicant, inScope a = true ∧ imtSupportBroad a = true ∧ imtSupportLiteral a = false :=
  ⟨⟨.towTruck, true, true, false, 0, false, false⟩, rfl, rfl, rfl⟩

/-! ## DRR 16/2011/A (Azores user charges) -/

inductive Service | urgency | otherCare
  deriving DecidableEq

/-- Source: DRR 16/2011/A [corpo] art. 1 n.º 1 (vigor 2020-04-03). Charge due at urgency services, or for
consultations/other care when not referred by the SRS or SNS. -/
def chargeDue (s : Service) (referredBySRSorSNS : Bool) : Bool :=
  match s with
  | .urgency => true
  | .otherCare => !referredBySRSorSNS

/-- Source: DRR 16/2011/A [corpo] art. 1 n.º 3 (vigor 2020-04-03). A charge may not exceed one third of the SRS
price list for similar acts. -/
def chargeWithinCap (charge price : Cents) : Prop := 3 * charge ≤ price

theorem max_charge (price : Cents) :
    chargeWithinCap (price / 3) price ∧ ¬ chargeWithinCap (price / 3 + 1) price := by
  unfold chargeWithinCap; simp only [Cents] at *; omega

/-! ## DRR 11/2013/A, anexo III (guarda-florestal career) -/

/-- Source: DRR 11/2013/A [anexo3] art. 2 n.º 1 (vigor 1900-01-01). Recruitment: age ≤ 30 reached in the
year the procedure opens, and 12.º ano (or equivalent). -/
def recruitEligible (birthYear openingYear : Nat) (has12thGrade : Bool) : Bool :=
  decide (openingYear - birthYear ≤ 30) && has12thGrade

/-- Source: DRR 11/2013/A [anexo3] art. 2 n.os 2, 3 (vigor 1900-01-01). Probation (in which the integration
course runs) lasts one year; integration requires passing the course. -/
def probationMonths : Nat := 12

/-- Source: DRR 11/2013/A [anexo3] art. 2 n.º 2 (vigor 1900-01-01). Integration in the career. -/
def integrated (passedIntegrationCourse : Bool) : Bool := passedIntegrationCourse

/-- Requirements of the access procedure to mestre-florestal. -/
structure AccessReq where
  needsAccessCourse : Bool
  needsIntegrationCourse : Bool
  minYears : Nat

/-- Source: DRR 11/2013/A [anexo3] art. 2 n.º 4 (vigor 1900-01-01). Access to mestre-florestal: competition
with a specific course (the one of art. 3 n.º 5) and curricular evaluation, ≥ 12 years as guarda (probation
counting), performance "adequado" or better. -/
def accessReq : AccessReq := ⟨true, false, 12⟩

/-- Source: DRR 11/2013/A [anexo3] art. 2 n.º 4 (vigor 1900-01-01). Admission to the access competition. -/
def accessAdmissible (r : AccessReq) (yearsInclProbation : Nat) (adequateOrBetter : Bool) : Bool :=
  decide (yearsInclProbation ≥ r.minYears) && adequateOrBetter

/-- Source: DRR 11/2013/A [anexo3] art. 3 n.º 1 (vigor 1900-01-01). The integration course: two eliminatory
phases of six months each. -/
def coursePhaseMonths : Nat := 6

theorem course_fills_probation : 2 * coursePhaseMonths = probationMonths := rfl

/-- Source: DRR 11/2013/A [anexo3] art. 3 n.º 4 (vigor 1900-01-01). Swap of second-phase location: agreement
of both workers, before placement, with the forestry service's concurrence. -/
def swapAllowed (bothAgree beforePlacement serviceConcurs : Bool) : Bool :=
  bothAgree && beforePlacement && serviceConcurs

/-- Source: DRR 11/2013/A [anexo3] art. 6 n.º 4 (vigor 1900-01-01). Changes to the monthly schedule must be
notified one week (168 h) in advance, or 48 h in exceptional cases. -/
def scheduleChangeNoticeOk (hoursNotice : Nat) (exceptional : Bool) : Bool :=
  if exceptional then hoursNotice ≥ 48 else hoursNotice ≥ 168

/-- Source: DRR 11/2013/A [anexo3] art. 6 n.º 3 (vigor 1900-01-01). The monthly schedule must, at least once
a month, make the rest days coincide with Saturday and Sunday (`(satRest, sunRest)` per weekend). -/
def monthlyWeekendRestOk (weekends : List (Bool × Bool)) : Bool := weekends.any (fun p => p.1 && p.2)

inductive OldCat | mestre | mestrePrincipal
  deriving DecidableEq, Repr
inductive NewCat | guarda | mestre
  deriving DecidableEq, Repr

/-- Source: DRR 11/2013/A [anexo3] art. 14 n.os 1, 3 (vigor 1900-01-01). Transition by remuneration against
level 15 of the single pay scale (`level15` a parameter): below → guarda-florestal (n.º 1); mestre-florestal
principal at or above → mestre-florestal (n.º 3); otherwise art. 14 provides nothing (`none`). -/
def transition (c : OldCat) (pay level15 : Cents) : Option NewCat :=
  if pay < level15 then some .guarda
  else match c with
    | .mestrePrincipal => some .mestre
    | .mestre => none

theorem transition_principal_total (pay l : Cents) : (transition .mestrePrincipal pay l).isSome := by
  unfold transition; split <;> simp

theorem transition_mestre_high_uncovered (pay l : Cents) (h : l ≤ pay) : transition .mestre pay l = none := by
  unfold transition; simp only [Cents] at *; simp; omega

/-- Source: DRR 11/2013/A [anexo3] art. 14 n.º 2 (vigor 1900-01-01). Literal reading: transitioned guardas are
exempt from the course "previsto no n.º 2 do artigo 2.º" (integration course), with 12 years in the career. -/
def transitionedAccessLiteral (r : AccessReq) : AccessReq := { r with needsIntegrationCourse := false }

/-- Source: DRR 11/2013/A [anexo3] art. 14 n.º 2 (vigor 1900-01-01). Purposive reading: the exemption "para
efeitos de acesso" targets the access course. -/
def transitionedAccessPurposive (r : AccessReq) : AccessReq := { r with needsAccessCourse := false }

theorem exemption_literal_void : transitionedAccessLiteral accessReq = accessReq := rfl

theorem exemption_readings_differ :
    (transitionedAccessLiteral accessReq).needsAccessCourse = true ∧
    (transitionedAccessPurposive accessReq).needsAccessCourse = false := ⟨rfl, rfl⟩

/-! ## DRR 27/2021/A (IAMA board) -/

/-- Source: DRR 27/2021/A [anexo] art. 4 n.º 1 (vigor 1900-01-01). Board: a president and two vogais. -/
def boardSize : Nat := 3

/-- Source: DRR 27/2021/A [anexo] art. 7 n.º 1 (vigor 1900-01-01). Ordinary meeting weekly; extraordinary when
the president convenes it, on own initiative or at the request of a majority of members. -/
def extraordinaryRequestValid (requesters : Nat) : Bool := 2 * requesters > boardSize

/-- Source: DRR 27/2021/A [anexo] art. 7 n.º 2 (vigor 1900-01-01). No abstentions: every vote is for or against. -/
inductive BoardVote | favor | contra
  deriving DecidableEq

theorem two_vogais_majority : extraordinaryRequestValid 2 = true ∧ extraordinaryRequestValid 1 = false := by
  decide

/-! ## Despacho 2384-A/2015 (group 120 certification) -/

inductive OriginGroup | g110 | g220 | g330 | masterRef7
  deriving DecidableEq

structure Docs where
  idCopy : Bool
  masterCert : Bool
  initialTrainingCert : Bool
  internshipDecl : Bool
  experienceDecl : Bool
  complement : Bool      -- complemento de formação superior for the group
  celta : Bool
  yl : Bool
  ready : Bool
  steady : Bool
  go : Bool

/-- Source: Despacho 2384-A/2015 [corpo] art. 2 n.os 8–11 (vigor 2017-06-26). Extra qualification by origin. -/
def extraQualification : OriginGroup → Docs → Bool
  | .g110, d => d.complement || (d.celta && d.yl) || (d.ready && d.steady && d.go)
  | .g220, d | .g330, d | .masterRef7, d => d.complement || (d.steady && d.go)

/-- Source: Despacho 2384-A/2015 [corpo] art. 2 n.º 7 (vigor 2017-06-26). Mandatory documents (b and d only
"quando aplicável"), plus the extra qualification. -/
def applicationComplete (g : OriginGroup) (d : Docs) (masterApplies internshipApplies : Bool) : Bool :=
  d.idCopy && (!masterApplies || d.masterCert) && d.initialTrainingCert &&
  (!internshipApplies || d.internshipDecl) && d.experienceDecl && extraQualification g d

/-- Source: Despacho 2384-A/2015 [corpo] art. 2 n.º 16 (vigor 2017-06-26). Mandatory complaint against refusal,
on paper, within 5 working days of notification. -/
def complaintTimely (workingDays : Nat) : Bool := workingDays ≤ 5

/-- A period of service counted towards the experience requirement. -/
structure ServicePeriod where
  days : Nat
  contractedHours : Nat
  qualifying : Bool  -- Oferta Complementar, AEC English, or curricular English in the 3.º ano

/-- Source: Despacho 2384-A/2015 [corpo] art. 4 (vigor 2017-06-26). 180 days of qualifying service,
regardless of contracted hours. -/
def experienceOk (ps : List ServicePeriod) : Bool :=
  decide ((ps.filter (·.qualifying)).foldr (fun p s => p.days + s) 0 ≥ 180)

theorem experience_hours_irrelevant (ps : List ServicePeriod) (f : ServicePeriod → Nat) :
    experienceOk (ps.map fun p => { p with contractedHours := f p }) = experienceOk ps := by
  unfold experienceOk
  congr 2
  induction ps with
  | nil => rfl
  | cons p ps ih => by_cases h : p.qualifying <;> simp_all [List.filter]

/-! ## Despacho 4837/2026 -/

/-- Source: Despacho 4837/2026 [decreto] art. 17 (vigor 1900-01-01). 3.º grau intermediate management:
competition among indefinite-term public employees, graduates, with technical competence and aptitude, and
two years' relevant experience in the Técnico Superior career. -/
def grade3Eligible (indefinitePublicEmployment graduate competentAndApt : Bool)
    (yearsRelevantAsTecnicoSuperior : Nat) : Bool :=
  indefinitePublicEmployment && graduate && competentAndApt && decide (yearsRelevantAsTecnicoSuperior ≥ 2)

/-! ## Despacho 11837/2026 (DGAV delegation of official controls) -/

structure BodyReq where
  knowledge : Bool        -- a)
  means : Bool            -- b)
  procedures : Bool       -- c)
  staff : Bool            -- d)
  noConflict : Bool       -- e)
  notBarred : Bool        -- f)

/-- Source: Despacho 11837/2026 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Delegated bodies: all of a) to f). -/
def bodyQualifies (r : BodyReq) : Bool :=
  r.knowledge && r.means && r.procedures && r.staff && r.noConflict && r.notBarred

/-- Source: Despacho 11837/2026 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Natural persons: a), b), e), f) plus
adequate qualifications, training and experience. -/
def personQualifies (r : BodyReq) (qualified : Bool) : Bool :=
  r.knowledge && r.means && r.noConflict && r.notBarred && qualified

/-- Source: Despacho 11837/2026 [corpo] art. 4 n.º 6 (vigor 1900-01-01). Conflict if a former DGAV worker or
manager with control functions joins the body (or works for it as technical lead/executor) before two years
have passed since leaving DGAV. -/
def revolvingDoorConflict (hadControlFunctions : Bool) (leftDGAV joined : Date) : Bool :=
  hadControlFunctions && decide (joined < plusYears leftDGAV 2)

/-- Source: Despacho 11837/2026 [corpo] art. 4 n.º 7 (vigor 1900-01-01). A controller may not take up
employment/services with a controlled entity within two years of the last control there. -/
def postControlBarred (lastControl relationStart : Date) : Bool :=
  decide (relationStart < plusYears lastControl 2)

/-- Source: Despacho 11837/2026 [corpo] art. 6 n.os 3, 4 (vigor 1900-01-01). Provisional delegation to a
non-accredited body: cumulative conditions a)–d) and at most 12 months. -/
def provisionalOk (notExcluded conditionsVerified accreditationRequested limited : Bool) (months : Nat) : Bool :=
  notExcluded && conditionsVerified && accreditationRequested && limited && decide (months ≤ 12)

/-- Source: Despacho 11837/2026 [corpo] art. 6 n.º 7 (vigor 1900-01-01). A single extension of at most 12
months, if the lack of accreditation is not imputable to the body and quality is not compromised. -/
def extensionOk (priorExtensions months : Nat) (notImputable noCompromise : Bool) : Bool :=
  decide (priorExtensions = 0) && decide (months ≤ 12) && notImputable && noCompromise

/-- Source: Despacho 11837/2026 [corpo] art. 6 n.os 5, 6 (vigor 1900-01-01). At the end of the term the
provisional delegation lapses unless accreditation was obtained within it (then it may be converted). -/
def lapses (accreditedWithinTerm : Bool) : Bool := !accreditedWithinTerm

theorem provisional_total_le_24 (m e : Nat) (a b c d n1 n2 : Bool)
    (h1 : provisionalOk a b c d m = true) (h2 : extensionOk 0 e n1 n2 = true) : m + e ≤ 24 := by
  simp [provisionalOk, extensionOk] at h1 h2; omega

/-- Source: Despacho 11837/2026 [corpo] art. 8 f) (vigor 1900-01-01). Records of delegated activities must be
kept for at least five years. -/
def retentionOk (yearsKept : Nat) : Bool := yearsKept ≥ 5

/-- Source: Despacho 11837/2026 [corpo] art. 8 (vigor 1900-01-01). Compliance with the duties a)–h). -/
def delegateCompliant (reports incidents followsGuidance grantsAccess reportsChanges : Bool)
    (yearsKept : Nat) (trainsStaff correctivePlan : Bool) : Bool :=
  reports && incidents && followsGuidance && grantsAccess && reportsChanges && retentionOk yearsKept &&
  trainsStaff && correctivePlan

end Law.Acts.Varios.P2024
