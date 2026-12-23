import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 2059: dental clinics (Portaria 99/2024), pathology labs (Portaria 87/2024), agricultural
# treasury credit line (Portaria 45-A/2024), entry into force (Portaria 261/2024), fishing closures
# (Portaria 372/2024), control commissions (Portaria 304/2024), fuel subsidy for small fishing (Portaria 254/2025)

## Articles formalized
* Portaria 99/2024 art. 7 (retention ≥ 5 years unless the law sets longer), 10 (qualification of the clinical /
  service / technical director, one directorship per professional, 30-day replacement), 13 (ceiling heights 2,10 m /
  2,00 m, lift 2,40 × 1,30 × 2,10 m when required, medicine storage), 21 (five-year adaptation period from entry into
  force on 2024-03-14, licence request in the same period for licensed units only).
* Portaria 45-A/2024 art. 3 (global 100 000 000 €, first-come allocation, charge ≤ 1 200 000 €), 4 (individual credit
  ≤ 30 % of the best of the last five years' sales; de minimis cap 300 000 € / 20 000 € incl. cumulation; proportional
  reduction), 7 (≤ 3 years, first amortization ≤ 2 years, ≤ 3 drawings in 9 months, 100 % interest subsidy on
  min(reference, contractual) rate).
* Portaria 261/2024 art. 11 (in force 45 days after publication on 2024-10-14: 2024-11-28).
* Portaria 372/2024 art. 2 (crustaceans closed in January; lobster ovigerous always, Oct–Dec except ≤ 5 % bycatch),
  3 (rays May–June, ≤ 5 % bycatch), 4 (monkfish Jan–Feb, ≤ 3 % bycatch), 5 (octopus closures 2025 by zone, zone
  declaration by 15 June, egg-laden pots), 9 (measures published ≥ 30 days ahead, associations' list by 31 January).
* Portaria 87/2024 art. 9 (retention ≥ 5 years), 11 (instruction documents by entity type, staff list within 60
  days of the licence, averbamento elements), 13 (clinical director, 30-day replacement), 16 (EU / non-EU agreements,
  tacit approval after 10 working days), 17 (location in part of a building only exceptionally, ceiling 2,40 m, other
  conditional duties), 19 (five-year adaptation from entry into force on 2024-03-12).
* Portaria 304/2024 art. 5 and 9 (commission meets at least yearly, notice ≥ 5 working days).
* Portaria 254/2025 art. 2 (eligibility of fishing, aquaculture < 20 t and salt-works operators; tax/contribution
  status), 3 (subsidy = 0,73 × kW × days × unit reduction; Nov/Dec days = Jan–Oct monthly average).

## Modelling choices and readings
* Day counts in calendar days on day numbers (trigger day excluded); working days use `Law.Prazos.addC` with a
  caller-supplied working-day predicate. Years are added on the calendar label (`plusYears`).
* Entry into force of Portarias 99/2024 and 87/2024 ("no dia seguinte ao da sua publicação", their art. 23) with the
  publication dates in the DB header (2024-03-13, 2024-03-11).
* Portaria 304/2024: "antecedência mínima de cinco dias úteis" is counted back from the meeting:
  there are at least five working days from the day the convocation is sent, which counts, to the
  eve.
* Portaria 45-A/2024 art. 3 n.º 3: first-come allocation reads as each applicant receiving min(request, remainder)
  until the global amount is reached; the text does not say whether a partly covered request is cut or refused.
* Portaria 45-A/2024 art. 4: the cap is on the aid in gross grant equivalent (ESB), given as a rate in
  milli-percent of the credit (a parameter: the portaria does not fix it). Proportional reduction (n.º 4) of the credit
  so that other de minimis aid + this aid ≤ cap equals `room / esb` (floor; rounding is not stated).
* Portaria 99/2024 art. 10 n.º 5: directorships in consultórios where the director is the only professional are not
  counted toward the one-directorship limit.
* Portaria 254/2025 art. 3: power in hundredths of kW, unit reduction in 10⁻⁴ €/l, subsidy kept exact in 10⁻⁸ €;
  activity in tenths of a day (Jan–Oct total × 12 / 10). No rounding is stated.

## Notes (not findings)
* Portaria 45-A/2024 art. 4 n.º 2 cites Regulamento (UE) 2023/2831, n.º 3 cites 2023/2381 (same act, digits
  swapped); art. 3 n.º 2 (vigor 2024-03-20) still cites Regulamento 1407/2013. Neither changes the cap.
* Portaria 45-A/2024 art. 4 n.º 4 refers to "limite estipulado no número anterior": n.º 3 itself refers back to the
  limits of n.º 2, so the rule is clear.
* Portaria 99/2024 art. 10 n.º 5 limits only the "diretor clínico/serviço"; the odontology "diretor técnico" (n.º 2)
  is not covered by the one-directorship rule, although n.º 4 requires his physical presence.
* Portaria 372/2024 art. 3 and 4 forbid capture, keeping on board and landing but, unlike art. 2 and 5, not
  exposure for sale or first sale (`rays_sale_not_covered`).
* Portaria 372/2024 art. 5 n.º 3 "Nos posteriores a 2025" (word "anos" missing): drafting slip.
* Portaria 67/2024 art. 3-A: triaged `superseded` (limited to the 2024-2025 season and to 2025).

## Findings
1. Portaria 87/2024 art. 13 n.º 4 and n.º 6 make the physical presence and the 30-day replacement of the diretor de
   serviço depend on «no caso previsto no número anterior» / «no caso previsto no n.º 3», but n.º 3 is
   «[Revogado.]»; the integrated-establishment case is n.º 2. Read literally, the diretor de serviço of a lab inside a
   multi-activity establishment has neither duty (`p87_literal_no_service_director_duty`,
   `p87_readings_differ`), whereas the twin rule in Portaria 99/2024 art. 10 n.º 6 points correctly to its n.º 3
   (`p99_service_director_duty`). Depends on reading the references literally rather than as n.º 2.

## Left out
Purely descriptive duties (documents in the archive list, competences of the director, accessibility and hygiene
standards without a number) are encoded only as named Boolean inputs where they condition a rule.
-/

namespace Law.Acts.Varios.P2059

open Law

/-- Calendar-label year addition (29 February edge not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## Retention (Portaria 99/2024 art. 7, Portaria 87/2024 art. 9) -/

/-- Source: Portaria 99/2024 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Retention of quality, waste, regulation and
inspection records: five years, or the longer legal period if any (`legal = 0`: none). The documents of n.º 1 keep
only the legal period, `legal`. -/
def p99Retention (nTwo : Bool) (legal : Nat) : Nat := if nTwo then max 5 legal else legal

/-- Source: Portaria 87/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Same five-year minimum for the lab's quality
and contract records; n.º 1 and n.º 3 documents keep the legal period. -/
def p87Retention (nTwo : Bool) (legal : Nat) : Nat := if nTwo then max 5 legal else legal

theorem retention_floor (legal : Nat) : 5 ≤ p99Retention true legal ∧ 5 ≤ p87Retention true legal := by
  simp [p99Retention, p87Retention]; omega

/-! ## Directors (Portaria 99/2024 art. 10, Portaria 87/2024 art. 13) -/

inductive Qual | medicoDentista | estomatologista | odontologista | anatomoPatologista | other
  deriving DecidableEq, Repr

structure DentalUnit where
  odontologyOnly : Bool
  integrated : Bool      -- inside an establishment with other activity types (n.º 3)
  deriving Repr

/-- Source: Portaria 99/2024 [decreto] art. 10 n.º 1–3 (vigor 1900-01-01). Admissible qualification of the person
technically directing the unit: dentist or stomatologist (n.º 1, also the diretor de serviço of n.º 3); in an
odontology-only unit the diretor técnico may be an odontologista "nas condições previstas na lei" (`lawOk`). -/
def p99DirectorOk (u : DentalUnit) (q : Qual) (lawOk : Bool) : Bool :=
  let n1 := q == .medicoDentista || q == .estomatologista
  if u.integrated then n1
  else if u.odontologyOnly then n1 || (q == .odontologista && lawOk)
  else n1

/-- A directorship held by a professional: whether he is the only professional working there. -/
structure Directorship where
  soleProfessional : Bool

/-- Source: Portaria 99/2024 [decreto] art. 10 n.º 5 (vigor 1900-01-01). At most one directorship as diretor
clínico/serviço, consultórios where only he works not counted. -/
def p99DirectorshipsOk (ds : List Directorship) : Bool :=
  (ds.filter (fun d => !d.soleProfessional)).length ≤ 1

/-- Source: Portaria 99/2024 [decreto] art. 10 n.º 6 (vigor 1900-01-01). Replacement of the diretor clínico (or, in
the n.º 3 case, of the diretor de serviço) within 30 days of permanent impediment or cessation (day numbers). -/
def p99ReplacementTimely (event replaced : Nat) : Bool := replaced ≤ event + 30

/-- The paragraph a cross-reference points to, and what that paragraph currently provides. -/
inductive Para | integratedCase | revoked | other
  deriving DecidableEq, Repr

/-- Portaria 99/2024 art. 10: n.º 3 is the integrated-establishment case. -/
def p99Para : Nat → Para
  | 3 => .integratedCase
  | _ => .other

/-- Portaria 87/2024 art. 13: n.º 2 is the integrated case, n.º 3 is «[Revogado.]». -/
def p87Para : Nat → Para
  | 2 => .integratedCase
  | 3 => .revoked
  | _ => .other

/-- Source: Portaria 99/2024 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Duties of presence and replacement fall on
the diretor de serviço only "no caso previsto no n.º 3" (`ref = 3`), i.e. when the referenced paragraph is the
integrated case and the unit is integrated. -/
def p99ServiceDirectorDuty (integrated : Bool) (ref : Nat := 3) : Bool :=
  integrated && p99Para ref == .integratedCase

/-- Source: Portaria 87/2024 [decreto] art. 13 n.º 4 (vigor 2025-10-07). Presence of the diretor clínico or, "no caso
previsto no número anterior" (n.º 3, `ref`), of the diretor de serviço; n.º 6 uses the same reference for the 30-day
replacement. `ref = 3` is the literal reading, `ref = 2` the intended one. -/
def p87ServiceDirectorDuty (integrated : Bool) (ref : Nat) : Bool :=
  integrated && p87Para ref == .integratedCase

/-- Source: Portaria 87/2024 [decreto] art. 13 n.º 1, n.º 2, n.º 6 (vigor 2025-10-07). The lab (or its service, if
integrated) is directed by a doctor specialised in anatomia patológica; replacement within 30 days. -/
def p87DirectorOk (q : Qual) : Bool := q == .anatomoPatologista

def p87ReplacementTimely (event replaced : Nat) : Bool := replaced ≤ event + 30

theorem p99_service_director_duty : p99ServiceDirectorDuty true = true := by decide

/-- Finding: literally, the diretor de serviço of an integrated lab has no presence / replacement duty. -/
theorem p87_literal_no_service_director_duty (i : Bool) : p87ServiceDirectorDuty i 3 = false := by
  cases i <;> decide

theorem p87_readings_differ : p87ServiceDirectorDuty true 3 ≠ p87ServiceDirectorDuty true 2 := by decide

/-- An odontologist can direct only an odontology-only, non-integrated unit. -/
theorem odontologist_only_odontology (u : DentalUnit) (l : Bool) (h : p99DirectorOk u .odontologista l = true) :
    u.odontologyOnly = true ∧ u.integrated = false := by
  cases u with
  | mk o i => cases o <;> cases i <;> simp_all [p99DirectorOk]

theorem sole_consultorios_unlimited (n : Nat) :
    p99DirectorshipsOk ((List.replicate n ⟨true⟩) ++ [⟨false⟩]) = true := by
  simp [p99DirectorshipsOk, List.filter_append]

/-! ## Construction (Portaria 99/2024 art. 13, Portaria 87/2024 art. 17) -/

inductive Space | circulation | storage | other
  deriving DecidableEq, Repr

/-- Source: Portaria 99/2024 [decreto] art. 13 n.º 7 (vigor 1900-01-01). Minimum useful ceiling height in cm:
horizontal circulation 210, storage / dirty / cleaning rooms 200, elsewhere the general legal minimum `legal`. -/
def p99MinHeight (s : Space) (legal : Nat) : Nat :=
  match s with | .circulation => 210 | .storage => 200 | .other => legal

/-- Source: Portaria 87/2024 [decreto] art. 17 n.º 12 (vigor 2025-04-12). Circulation and storage rooms ≥ 240 cm. -/
def p87MinHeight (s : Space) (legal : Nat) : Nat :=
  match s with | .circulation => 240 | .storage => 240 | .other => legal

theorem lab_stricter (s : Space) (l : Nat) : p99MinHeight s l ≤ p87MinHeight s l := by
  cases s <;> simp [p99MinHeight, p87MinHeight]

/-- A 2,20 m corridor is fine for a dental clinic and too low for a pathology lab. -/
theorem corridor_220 : 210 ≤ 220 ∧ ¬ (240 ≤ 220) := by decide

/-- Source: Portaria 99/2024 [decreto] art. 13 n.º 8 (vigor 1900-01-01). A lift is required when (no level access or
more than one floor) and stretchers or beds are planned; inner dimensions ≥ 240 × 130 × 210 cm. -/
def p99LiftRequired (levelAccess : Bool) (floors : Nat) (stretchers : Bool) : Bool :=
  (!levelAccess || floors > 1) && stretchers

def p99LiftOk (len wid hei : Nat) : Bool := len ≥ 240 && wid ≥ 130 && hei ≥ 210

/-- Source: Portaria 99/2024 [decreto] art. 13 n.º 9 (vigor 1900-01-01). Medicine storage, when it exists: restricted
access, identified, temperature and humidity monitored. -/
def p99MedStorageOk (exists_ restricted identified monitored : Bool) : Bool :=
  !exists_ || (restricted && identified && monitored)

theorem no_lift_without_stretchers (a : Bool) (f : Nat) : p99LiftRequired a f false = false := by
  simp [p99LiftRequired]

/-- Source: Portaria 87/2024 [decreto] art. 17 n.º 2–3 (vigor 2025-04-12). A lab may occupy part of a building only
exceptionally: the other activities do not advise against it, special technical installations are operationally
independent, and the portaria's technical provisions are met. -/
def p87LocationOk (ownBuilding othersCompatible independent provisionsMet : Bool) : Bool :=
  ownBuilding || (othersCompatible && independent && provisionsMet)

/-- Source: Portaria 87/2024 [decreto] art. 17 n.º 9, 11, 13 (vigor 2025-04-12). Conditional duties: dispensers at
non-manual-tap washbasins, SABA where care is given, water-quality assessment for valences with specific needs,
emergency shower and eye-wash where toxic, irritant or corrosive products are handled. -/
def p87ConditionalOk (basin dispensers care saba waterNeed waterAssessed toxic shower : Bool) : Bool :=
  (!basin || dispensers) && (!care || saba) && (!waterNeed || waterAssessed) && (!toxic || shower)

/-! ## Adaptation periods (Portaria 99/2024 art. 21, Portaria 87/2024 art. 19) -/

/-- Source: Portaria 99/2024 [decreto] art. 23 (vigor 1900-01-01). In force the day after publication (2024-03-13). -/
def p99InForce : Date := Date.addDays ⟨2024, 3, 13⟩ 1

/-- Source: Portaria 87/2024 [decreto] art. 23 (vigor 1900-01-01). In force the day after publication (2024-03-11). -/
def p87InForce : Date := Date.addDays ⟨2024, 3, 11⟩ 1

inductive Holder | licensed | ipssMilitaryPublic | pendingProcess
  deriving DecidableEq, Repr

/-- Source: Portaria 99/2024 [decreto] art. 21 n.º 1, 3, 4 (vigor 2025-10-07). Deadline to adapt (five years from
entry into force) and whether a licence must be requested in the same period; holders of pending processes may opt in
(n.º 4) and have no deadline here. -/
def p99Adaptation : Holder → Option (Date × Bool)
  | .licensed => some (plusYears p99InForce 5, true)
  | .ipssMilitaryPublic => some (plusYears p99InForce 5, false)
  | .pendingProcess => none

/-- Source: Portaria 87/2024 [decreto] art. 19 n.º 1–4 (vigor 1900-01-01). Same scheme; n.º 2: units already
licensed by the ERS under DL 127/2014 that would follow the ordinary procedure ask for a new licence without prior
inspection by reasoned request (`ersLicensedOrdinary`). -/
def p87Adaptation : Holder → Option (Date × Bool)
  | .licensed => some (plusYears p87InForce 5, true)
  | .ipssMilitaryPublic => some (plusYears p87InForce 5, false)
  | .pendingProcess => none

def p87NoInspectionRoute (h : Holder) (ersLicensedOrdinary : Bool) : Bool :=
  h == .licensed && ersLicensedOrdinary

theorem adaptation_deadlines :
    p99Adaptation .licensed = some (⟨2029, 3, 14⟩, true) ∧
    p87Adaptation .licensed = some (⟨2029, 3, 12⟩, true) := by decide

/-! ## Agricultural treasury line (Portaria 45-A/2024) -/

/-- Source: Portaria 45-A/2024 [corpo] art. 3 n.º 1, n.º 4 (vigor 2024-03-20). Global credit 100 000 000 € and
budget charge ceiling 1 200 000 € (cents). -/
def globalCredit : Nat := 10000000000
def chargeCeiling : Nat := 120000000

/-- Source: Portaria 45-A/2024 [corpo] art. 3 n.º 3 (vigor 2024-03-20). Allocation by order of submission until the
global amount is reached: each request gets min(request, remainder). -/
def allocate : Nat → List Nat → List Nat
  | _, [] => []
  | rem, r :: rs => min r rem :: allocate (rem - min r rem) rs

theorem allocate_sum (rem : Nat) (rs : List Nat) : (allocate rem rs).sum ≤ rem := by
  induction rs generalizing rem with
  | nil => simp [allocate]
  | cons r rs ih =>
    simp only [allocate, List.sum_cons]
    have := ih (rem - min r rem)
    omega

theorem line_never_exceeded (rs : List Nat) : (allocate globalCredit rs).sum ≤ globalCredit :=
  allocate_sum _ _

inductive Sector | processingMarketing | primaryProduction
  deriving DecidableEq, Repr

/-- Source: Portaria 45-A/2024 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Aid cap in ESB per beneficiary (cents):
300 000 € for processing/marketing, 20 000 € for primary agricultural production. -/
def aidCap : Sector → Nat
  | .processingMarketing => 30000000
  | .primaryProduction => 2000000

/-- Source: Portaria 45-A/2024 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Credit ≤ 30 % of the best of the last five
closed years' sales (floor in cents). -/
def salesCap (sales : List Nat) : Nat := (sales.take 5).foldl max 0 * 3 / 10

/-- Room left under the cap, in 10⁻⁵ cent, after other de minimis aid `other` (cents). -/
def room (s : Sector) (other : Nat) : Nat := (aidCap s - other) * 100000

/-- Source: Portaria 45-A/2024 [corpo] art. 4 n.º 3–4 (vigor 1900-01-01). If the aid (`credit × esb`, esb in
milli-percent) plus other de minimis aid exceeds the cap, the credit is reduced in proportion to the excess. -/
def adjustedCredit (s : Sector) (other esb credit : Nat) : Nat :=
  if credit * esb ≤ room s other then credit else room s other / esb

def individualCredit (s : Sector) (other esb requested : Nat) (sales : List Nat) : Nat :=
  adjustedCredit s other esb (min requested (salesCap sales))

theorem adjusted_within_cap (s : Sector) (other esb credit : Nat) :
    adjustedCredit s other esb credit * esb ≤ room s other := by
  unfold adjustedCredit
  split
  · assumption
  · exact Nat.div_mul_le_self _ _

theorem adjusted_le (s : Sector) (other esb credit : Nat) :
    adjustedCredit s other esb credit ≤ credit := by
  unfold adjustedCredit
  split
  · exact Nat.le_refl _
  · rename_i hn
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm]; omega

/-- Aid already at the cap leaves no credit with positive ESB. -/
theorem cap_exhausted (s : Sector) (other esb credit : Nat) (h : aidCap s ≤ other) (he : 0 < esb) :
    adjustedCredit s other esb credit = 0 ∨ esb = 0 := by
  left
  have hr : room s other = 0 := by simp [room]; omega
  unfold adjustedCredit
  rw [hr]
  split
  · rename_i hc
    rcases Nat.eq_zero_or_pos credit with h0 | h0
    · exact h0
    · exact absurd hc (by have := Nat.mul_pos h0 he; omega)
  · simp

/-- A loan: months from the contract. -/
structure Loan where
  termMonths : Nat
  firstAmortMonths : Nat
  installments : Nat
  draws : List Nat

/-- Source: Portaria 45-A/2024 [corpo] art. 7 n.º 1–2 (vigor 1900-01-01). Term ≤ 3 years, equal yearly
installments, the first within 2 years; at most three drawings within 9 months, the first on the contract date. -/
def loanOk (l : Loan) : Bool :=
  l.termMonths ≤ 36 && 1 ≤ l.firstAmortMonths && l.firstAmortMonths ≤ 24 && 1 ≤ l.installments &&
  l.firstAmortMonths + 12 * (l.installments - 1) ≤ l.termMonths &&
  l.draws.length ≤ 3 && l.draws.head? == some 0 && l.draws.all (· ≤ 9)

theorem at_most_three_installments (l : Loan) (h : loanOk l = true) : l.installments ≤ 3 := by
  simp [loanOk] at h; omega

/-- Source: Portaria 45-A/2024 [corpo] art. 7 n.º 5–6 (vigor 1900-01-01). Interest subsidy of 100 % of the
reference rate, replaced by the bank's rate when lower; the borrower pays the rest. -/
def subsidyRate (reference contract : Rate) : Rate := min reference contract
def borrowerRate (reference contract : Rate) : Rate := contract - subsidyRate reference contract

theorem borrower_rate (r c : Rate) : borrowerRate r c = max 0 (c - r) := by
  unfold borrowerRate subsidyRate Rate at *; omega

/-! ## Portaria 261/2024 art. 11 -/

/-- Source: Portaria 261/2024 [decreto] art. 11 (vigor 1900-01-01). In force 45 days after publication
(2024-10-14). -/
def p261InForce : Date := Date.addDays ⟨2024, 10, 14⟩ 45

theorem p261_date : p261InForce = ⟨2024, 11, 28⟩ := by decide

/-! ## Fishing closures (Portaria 372/2024) -/

inductive Species | gamba | camaraoVermelho | camaraoPurpura | lagostim | carabineiro
  | lagosta | lavagante | raia | tamboril | polvo | other
  deriving DecidableEq, Repr

inductive Act | capture | keepOnBoard | landing | exposeForSale | firstSale
  deriving DecidableEq, Repr

/-- A catch situation at landing: month/day, ovigerous, caught as bycatch, species weight and total weight. -/
structure Catch where
  m : Nat
  d : Nat
  ovigerous : Bool := false
  bycatch : Bool := false
  weight : Nat := 0
  total : Nat := 0

def md (c : Catch) : Nat := c.m * 100 + c.d

/-- Bycatch within `pct` % of the total catch weight ("não podendo ... ser superior a"). -/
def bycatchOk (c : Catch) (pct : Nat) : Bool := c.bycatch && 100 * c.weight ≤ pct * c.total

/-- Source: Portaria 372/2024 [corpo] art. 2 n.º 1, n.º 3 (vigor 1900-01-01). Forbidden (all five acts):
listed crustaceans in January; lobster and European lobster when ovigerous, or between 1 October and 31 December
unless bycatch ≤ 5 % of the catch on board. -/
def art2Banned (s : Species) (c : Catch) : Bool :=
  match s with
  | .gamba | .camaraoVermelho | .camaraoPurpura | .lagostim | .carabineiro => c.m == 1
  | .lagosta | .lavagante => c.ovigerous || (c.m ≥ 10 && !bycatchOk c 5)
  | _ => false

/-- Source: Portaria 372/2024 [corpo] art. 2 n.º 2 (vigor 1900-01-01). In January, bottom otter trawling aimed at
crustaceans with 55 mm minimum mesh is forbidden. -/
def art2TrawlBanned (m : Nat) (crustaceanOtterTrawl : Bool) : Bool := m == 1 && crustaceanOtterTrawl

/-- Source: Portaria 372/2024 [corpo] art. 3 (vigor 1900-01-01). Rays: capture, keeping and landing forbidden 1 May
to 30 June except as bycatch ≤ 5 %; sale is not covered. -/
def art3Banned (a : Act) (c : Catch) : Bool :=
  (a == .capture || a == .keepOnBoard || a == .landing) &&
  501 ≤ md c && md c ≤ 630 && !bycatchOk c 5

/-- Source: Portaria 372/2024 [corpo] art. 4 (vigor 1900-01-01). Monkfish: 1 January to the last day of February,
except as bycatch ≤ 3 %; sale is not covered. -/
def art4Banned (a : Act) (c : Catch) : Bool :=
  (a == .capture || a == .keepOnBoard || a == .landing) && (c.m == 1 || c.m == 2) && !bycatchOk c 3

theorem rays_sale_not_covered (c : Catch) : art3Banned .firstSale c = false ∧ art4Banned .exposeForSale c = false := by
  simp [art3Banned, art4Banned]

theorem lobster_five_percent_edge :
    art2Banned .lagosta { m := 11, d := 1, bycatch := true, weight := 5, total := 100 } = false ∧
    art2Banned .lagosta { m := 11, d := 1, bycatch := true, weight := 6, total := 100 } = true := by decide

/-- Ovigerous lobster is protected all year, even as bycatch. -/
theorem ovigerous_always (c : Catch) (h : c.ovigerous = true) : art2Banned .lagosta c = true := by
  simp [art2Banned, h]

inductive Zone | north | centre | south
  deriving DecidableEq, Repr

/-- Source: Portaria 372/2024 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Octopus closure in 2025 only, by the zone of
the reference port (or the zone declared under n.º 2): north 17 Jul–15 Aug, centre 16 Aug–14 Sep, south 15 Sep–14 Oct. -/
def octopusClosure : Zone → Date × Date
  | .north => (⟨2025, 7, 17⟩, ⟨2025, 8, 15⟩)
  | .centre => (⟨2025, 8, 16⟩, ⟨2025, 9, 14⟩)
  | .south => (⟨2025, 9, 15⟩, ⟨2025, 10, 14⟩)

def octopusBanned (z : Zone) (t : Date) : Bool :=
  decide ((octopusClosure z).1 ≤ t) && decide (t ≤ (octopusClosure z).2)

/-- Source: Portaria 372/2024 [corpo] art. 5 n.º 2, n.º 4 (vigor 1900-01-01). Zone declaration to the DGRM by 15 June
2025; pots with egg-laying are re-immersed at once, at any time of the year. -/
def zoneDeclarationTimely (t : Date) : Bool := decide (t ≤ ⟨2025, 6, 15⟩)
def potOk (hasEggs reimmersed : Bool) : Bool := !hasEggs || reimmersed

def len (z : Zone) : Nat := (octopusClosure z).2.toDays - (octopusClosure z).1.toDays + 1

/-- Each zone closes for 30 days, and the three closures follow each other without gap or overlap. -/
theorem octopus_30_days_consecutive :
    len .north = 30 ∧ len .centre = 30 ∧ len .south = 30 ∧
    (octopusClosure .centre).1 = Date.addDays (octopusClosure .north).2 1 ∧
    (octopusClosure .south).1 = Date.addDays (octopusClosure .centre).2 1 := by decide +kernel

theorem date_le_iff (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl

theorem octopus_only_2025 (z : Zone) (t : Date) (h : t.y ≠ 2025) (hm : t.m ≤ 12) (hd : t.d ≤ 31) :
    octopusBanned z t = false := by
  cases z <;> simp only [octopusBanned, octopusClosure, date_le_iff, Date.key, Bool.and_eq_false_iff,
    decide_eq_false_iff_not] <;> omega

/-- Source: Portaria 372/2024 [corpo] art. 9 n.º 3–4 (vigor 1900-01-01). Instrumental measures published on the DGRM
site at least 30 days before their period starts; associations update their vessel list by 31 January. -/
def measureTimely (published start : Date) : Bool := published.toDays + 30 ≤ start.toDays
def listUpdateTimely (y : Nat) (t : Date) : Bool := decide (t ≤ ⟨y, 1, 31⟩)

/-! ## Pathology lab procedure (Portaria 87/2024 art. 11, 16) -/

inductive Entity | privateUnit | ipss | other
  deriving DecidableEq, Repr

inductive Doc | commercialRegistry | ipssDeclaration | staffList | projects | anepcOpinion | fireInspection
  | useAuthorisation
  deriving DecidableEq, Repr

/-- Source: Portaria 87/2024 [decreto] art. 11 n.º 1 (vigor 2025-04-12). Documents required besides DL 127/2014:
registry/ID for private units (a), IPSS declaration (b), then c)–f) and h) for all (g revoked). -/
def requiredDocs (e : Entity) : List Doc :=
  (match e with | .privateUnit => [.commercialRegistry] | .ipss => [.ipssDeclaration] | .other => []) ++
  [.staffList, .projects, .anepcOpinion, .fireInspection, .useAuthorisation]

/-- Source: Portaria 87/2024 [decreto] art. 11 n.º 1 c) (vigor 2025-04-12). When only a commitment is filed, the
staff list is due within 60 days of the licence (day numbers). -/
def staffListTimely (licence delivered : Nat) : Bool := delivered ≤ licence + 60

/-- Source: Portaria 87/2024 [decreto] art. 11 n.º 2 (vigor 2025-04-12). Averbamento request for a new valence:
identification, valence, staff qualification, equipment (if applicable), updated project. -/
def averbamentoComplete (ident valence staff equipmentNeeded equipment project : Bool) : Bool :=
  ident && valence && staff && (!equipmentNeeded || equipment) && project

/-- Source: Portaria 87/2024 [decreto] art. 16 n.º 1–2 (vigor 1900-01-01). A collaboration agreement with an EU lab
of equivalent quality is only transmitted; with a non-EU lab it needs approval, tacitly given when no objection comes
within 10 working days of the communication (`c` = working day predicate). -/
def agreementEffective (c : Nat → Bool) (eu equivalentQuality : Bool) (comm : Nat) (objection : Option Nat)
    (today : Nat) : Bool :=
  equivalentQuality &&
  (eu || match objection with
    | some o => decide (Law.Prazos.addC c comm 10 < o) && decide (Law.Prazos.addC c comm 10 < today)
    | none => decide (Law.Prazos.addC c comm 10 < today))

/-- Tacit approval never comes before 10 calendar days have passed. -/
theorem tacit_after_ten_days (c : Nat → Bool) (comm today : Nat) (o : Option Nat)
    (h : agreementEffective c false true comm o today = true) : comm + 10 < today := by
  have hg := Law.Prazos.addC_ge c comm 10
  cases o <;> simp [agreementEffective] at h <;> omega

/-- Source: Portaria 87/2024 [decreto] art. 16 n.º 3 (vigor 1900-01-01). A licensed lab may serve as another lab's
collection post only where the Manual de Boas Práticas allows. -/
def collectionPostOk (manualAllows : Bool) : Bool := manualAllows

/-! ## Commissions (Portaria 304/2024 art. 5, 9) -/

/-- At least one meeting a year, each convened at least five working days before, counted back from
the meeting.

Source: Portaria 304/2024 [decreto] arts. 5 n.º 2, 9 n.º 2 (vigor 1900-01-01); DL 4/2015 [anexo]
art. 87 b), c) (vigor 1900-01-01), counted back. -/
def commissionOk (c : Nat → Bool) (meetings : List (Nat × Nat)) : Bool :=
  meetings.length ≥ 1 && meetings.all (fun p => decide (Law.Prazos.addC c (p.1 - 1) 5 < p.2))

/-- For a meeting on Friday 20 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let convened := fun day : Date =>
      commissionOk Law.Prazos.pt.biz [(day.toDays, Date.toDays ⟨2026, 3, 20⟩)]
    convened ⟨2026, 3, 15⟩ = false ∧ convened ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: Portaria 304/2024 [decreto] art. 5 n.º 2 (vigor 1900-01-01). CCACC: yearly meeting, 5 working days'
notice. (`meetings`: convocation day, meeting day, within one year.) -/
def ccaccOk (c : Nat → Bool) (meetings : List (Nat × Nat)) : Bool := commissionOk c meetings

/-- Source: Portaria 304/2024 [decreto] art. 9 n.º 2 (vigor 1900-01-01). CCCCS: same rule. -/
def ccccsOk (c : Nat → Bool) (meetings : List (Nat × Nat)) : Bool := commissionOk c meetings

theorem notice_at_least_five_days (c : Nat → Bool) (ms : List (Nat × Nat)) (h : ccaccOk c ms = true) :
    ∀ p ∈ ms, p.1 + 5 ≤ p.2 := by
  intro p hp
  simp [ccaccOk, commissionOk, List.all_eq_true] at h
  have := h.2 p.1 p.2 hp
  have := Law.Prazos.addC_ge c (p.1 - 1) 5
  omega

/-! ## Fuel subsidy (Portaria 254/2025) -/

inductive Applicant
  | fishing (smallArtisanalCoastal shipowner continentFleet validLicence petrolOrLpg : Bool)
  | aquaculture (naturalOrSme licence : Bool) (avgKg3y : Nat) (auxBoatPetrol equipmentPetrol : Bool)
  | saltWorks (naturalOrSme licence : Bool) (equipment : Nat)

/-- Source: Portaria 254/2025 [corpo] art. 2 n.º 1–3, n.º 5 (vigor 1900-01-01). Eligibility: small artisanal and
coastal fishing on petrol/LPG; aquaculture of natural persons or SMEs averaging < 20 t over three years with a petrol
or LPG auxiliary boat or listed equipment; salt works with at least one listed machine; in every case regular tax and
contribution status. -/
def eligible (a : Applicant) (taxOk : Bool) : Bool :=
  taxOk &&
  match a with
  | .fishing s o f l p => s && o && f && l && p
  | .aquaculture n l kg b e => n && l && decide (kg < 20000) && (b || e)
  | .saltWorks n l eq => n && l && decide (eq ≥ 1)

theorem aquaculture_20t_cliff :
    eligible (.aquaculture true true 19999 true false) true = true ∧
    eligible (.aquaculture true true 20000 true false) true = false := by decide

/-- Source: Portaria 254/2025 [corpo] art. 3 (vigor 1900-01-01). Activity days in tenths: Jan–Oct days from auction
records, November and December each the Jan–Oct monthly average (total × 12 / 10). -/
def activityTenths (janToOct : List Nat) : Nat := 12 * (janToOct.take 10).sum

/-- Subsidy in 10⁻⁸ €: K = 0,73 × power (0,01 kW) × activity (0,1 day) × unit reduction (10⁻⁴ €/l), scaled. -/
def subsidyNum (powerHundredthsKw : Nat) (janToOct : List Nat) (unitTenThousandths : Nat) : Nat :=
  73 * powerHundredthsKw * activityTenths janToOct * unitTenThousandths

theorem subsidy_mono_power (p p' : Nat) (a : List Nat) (u : Nat) (h : p ≤ p') :
    subsidyNum p a u ≤ subsidyNum p' a u := by
  unfold subsidyNum
  exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ h))

/-- The two estimated months add exactly a fifth to the Jan–Oct activity. -/
theorem activity_extrapolation (a : List Nat) : activityTenths a = 10 * (a.take 10).sum + 2 * (a.take 10).sum := by
  unfold activityTenths; omega

end Law.Acts.Varios.P2059
