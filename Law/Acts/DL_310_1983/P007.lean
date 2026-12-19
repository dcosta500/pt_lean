import Law.Common

/-!
# DL 310/1983 — reform of music, dance, theatre and cinema education, batch 007

## Articles formalized ([corpo])
11 (portaria window of 3 years to adapt the competition regime; hiring of persons of recognised competence
regardless of qualifications), 20 (60-day deadline to appoint the installing commissions),
22 (Comissão Coordenadora: start 1983-10-01, budget management until end of 1983, own school budgets from
1984-01-01, membership), 28 (Conservatório de Música da Madeira: costs borne by the Ministry until 1983-12-31,
by the Region afterwards), 30 (entry into the transitional staff lists: 5 years of service by 1983-12-31 plus an
option within 30 days; 3 years: guaranteed contract of 2 years renewable once for 1 year; foreign teachers),
32 (transitional-list teachers: 18 weekly hours, overtime only above that; salary option),
35 (teachers not reaching the thresholds of art. 30 may be hired under the general terms),
37 (old curricula until the 1984-1985 school year; old higher courses kept until new ones exist, exams for
3 more school years), 41 (who bears the costs: predecessor establishments' appropriations until end of 1983).

## Triaged
17 (organisation of the higher schools; reference to polytechnic legislation), 18 (applies the polytechnic
career statute; portaria power; courses deemed adequate — references only).

## Modelling choices and readings
* The act's entry-into-force date is not in the DB text (vigor shows 1900-01-01, a DB artefact), so it is a
  parameter (`entryIntoForce`). Publication date 1983-07-01 is from the DB header.
* "Anos" of a window (art. 11 n.º 4) are calendar anniversaries; service years (art. 30) are completed years
  counted to 1983-12-31, an input.
* School years (art. 37) are indexed by the calendar year in which they start (1984-1985 ↦ 1984).
* Art. 30 n.º 4 "completem 3 anos": read as 3 ≤ years < 5 for the contract guarantee, the 5-year group being
  routed to n.os 2/3 (a teacher with 5 years who does not opt also falls to n.º 4, since he has 3 years).
  N.º 4 does not require the option declaration; we do not add it.
* Art. 30 n.º 5 foreign teachers: "condições previstas nos n.os 3 e 4 ... respectivamente": n.º 3 conditions ⇒
  contract kept without time limit; n.º 4 conditions ⇒ contract as in n.º 4. N.º 5 names n.º 3 only, not
  n.º 2 (Conservatório Nacional); we apply n.º 5 to foreign teachers of either list (note, not a finding: n.º 2
  and n.º 3 are parallel).
* Art. 35 n.º 1 "não completem ... 5 ou 3 anos": main reading = below 3 years (the residual group of art. 30);
  the literal "below 5" reading is `art35_eligible_lit`; `art35_readings_differ` shows they part only for 3 or 4
  years, where art. 30 n.º 4 already guarantees a contract — harmless, a note.
* Art. 32 n.º 4: hours beyond 18 may still be assigned; only they count as overtime.
* Art. 20 n.º 2 counts 60 calendar days from publication (no CPA rule in 1983) ⇒ 1983-08-30.
* Art. 41 n.º 1 is silent on who pays after 1983 for the vocational schools; art. 22 n.º 5 (own budgets from
  1984-01-01) fills that, see `art41_art22_handover`.
* Ministerial despachos/portarias and judgments ("reconhecida competência", "se tal for necessário para terminar
  a sua profissionalização", "esgotado o objecto do seu mandato") are Bool inputs.

## Findings
None.

## Left out
Art. 11 n.os 1–3, 6, art. 20 n.os 1, 3, 4, art. 22 n.º 3 a), c), d) and n.º 7, art. 30 n.os 6–8, art. 32 n.os 1, 3,
art. 35 n.º 2, art. 37 n.os 1, 3: referrals or organisational, nothing to compute.
-/

namespace Law.Acts.DL_310_1983.P007

open Law

/-- Publication date of DL 310/83 (DR n.º 149/1983, Série I, 1983-07-01), from the DB header. -/
def publication : Date := ⟨1983, 7, 1⟩

/-- Same calendar day `k` years later. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Bounds of a valid date used by the date-boundary theorems. -/
theorem valid_bounds (t : Date) (hv : t.valid = true) : 1 ≤ t.m ∧ t.m ≤ 12 ∧ 1 ≤ t.d ∧ t.d ≤ 31 := by
  have hd : Date.daysInMonth t.y t.m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  omega

/-! ## Art. 11 -/

/-- Source: DL 310/1983 [corpo] art. 11 n.º 4 (vigor 1900-01-01). A portaria may alter the general teacher
competition regime only within 3 years of the act's entry into force (`entryIntoForce` is a parameter). -/
def art11_portariaMayAlterCompetitions (entryIntoForce portariaDate : Date) : Bool :=
  decide (entryIntoForce ≤ portariaDate) && decide (portariaDate < addYears entryIntoForce 3)

/-- Source: DL 310/1983 [corpo] art. 11 n.º 5 (vigor 1900-01-01). National or foreign persons of recognised
competence may be hired as teachers, equated to any career category, whatever their qualifications. -/
def art11_mayHireRecognised (recognisedCompetence _hasQualifications : Bool) : Bool :=
  recognisedCompetence

/-- Qualifications never matter under art. 11 n.º 5. -/
theorem art11_qualifications_irrelevant (c q₁ q₂ : Bool) :
    art11_mayHireRecognised c q₁ = art11_mayHireRecognised c q₂ := rfl

/-! ## Art. 20 -/

/-- Source: DL 310/1983 [corpo] art. 20 n.º 2 (vigor 1900-01-01). The installing commissions of the new Escolas
Superiores are appointed within 60 days of publication. -/
def art20_appointmentDeadline : Date := publication.addDays 60

/-- Source: DL 310/1983 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Appointment on `d` is timely. -/
def art20_appointmentTimely (d : Date) : Bool :=
  decide (publication ≤ d) && decide (d ≤ art20_appointmentDeadline)

theorem art20_deadline_is_aug30 : art20_appointmentDeadline = ⟨1983, 8, 30⟩ := by decide +kernel

/-! ## Art. 22 -/

/-- Source: DL 310/1983 [corpo] art. 22 n.º 4 (vigor 1900-01-01). The Comissão Coordenadora starts on 1983-10-01. -/
def art22_start : Date := ⟨1983, 10, 1⟩

/-- Source: DL 310/1983 [corpo] art. 22 n.º 4 (vigor 1900-01-01). The commission is in office from 1983-10-01
until extinguished by ministerial despacho (`extinctionDespacho` = date of that despacho, if any). -/
def art22_inOffice (extinctionDespacho : Option Date) (d : Date) : Bool :=
  decide (art22_start ≤ d) &&
    match extinctionDespacho with
    | none => true
    | some e => decide (d < e)

/-- Source: DL 310/1983 [corpo] art. 22 n.º 3 b) (vigor 1900-01-01). The commission manages the Conservatório
Nacional's budget appropriations until the end of the 1983 economic year. -/
def art22_managesConservatorioBudget (extinctionDespacho : Option Date) (d : Date) : Bool :=
  art22_inOffice extinctionDespacho d && decide (d ≤ (⟨1983, 12, 31⟩ : Date))

/-- Source: DL 310/1983 [corpo] art. 22 n.º 5 (vigor 1900-01-01). From 1984-01-01 each school of arts. 20 and 21
has its own budget and self-management. -/
def art22_schoolOwnBudget (d : Date) : Bool := decide ((⟨1984, 1, 1⟩ : Date) ≤ d)

/-- Source: DL 310/1983 [corpo] art. 22 n.os 1, 6 (vigor 1900-01-01). A school's president sits on the commission
until a ministerial despacho removes the school because coordination is no longer needed. -/
def art22_schoolMember (removalDespacho : Option Date) (d : Date) : Bool :=
  match removalDespacho with
  | none => true
  | some r => decide (d < r)

/-- From the commission's start, budget responsibility passes with neither gap nor overlap (valid dates):
the commission until 1983-12-31, the schools' own budgets from 1984-01-01. -/
theorem art22_budget_partition (d : Date) (hv : d.valid = true) (h : art22_start ≤ d) :
    (art22_managesConservatorioBudget none d || art22_schoolOwnBudget d) = true ∧
    (art22_managesConservatorioBudget none d && art22_schoolOwnBudget d) = false := by
  obtain ⟨y, m, dd⟩ := d
  have hb := valid_bounds ⟨y, m, dd⟩ hv
  simp only at hb
  simp only [art22_managesConservatorioBudget, art22_inOffice, art22_schoolOwnBudget, art22_start,
    LE.le, Date.key] at h ⊢
  have h' : 19831001 ≤ y * 10000 + m * 100 + dd := h
  constructor
  · by_cases hy : y * 10000 + m * 100 + dd ≤ 19831231
    · simp [h', hy]
    · have : 19840101 ≤ y * 10000 + m * 100 + dd := by omega
      simp [this]
  · by_cases hy : y * 10000 + m * 100 + dd ≤ 19831231
    · have : ¬ 19840101 ≤ y * 10000 + m * 100 + dd := by omega
      simp [this]
    · simp [hy]

/-! ## Art. 28 -/

inductive MadeiraPayer | ministry | region deriving DecidableEq, Repr

/-- Source: DL 310/1983 [corpo] art. 28 n.º 2 (vigor 1900-01-01). Running costs of the Conservatório de Música da
Madeira: Ministry of Education until 1983-12-31, Região Autónoma da Madeira from then on. -/
def art28_payer (d : Date) : MadeiraPayer :=
  if d ≤ (⟨1983, 12, 31⟩ : Date) then .ministry else .region

/-! ## Art. 30 -/

/-- Situation of a teacher under art. 30, assessed at 1983-12-31. -/
structure Teacher where
  /-- completed years of service by 1983-12-31, counted under n.os 2–3, 6–8 (for n.º 3: with
  habilitações próprias, including the despacho of n.º 8) -/
  yearsBy1983 : Nat
  /-- already in the quadro of the establishment (not merely contracted) -/
  inQuadro : Bool
  /-- declared the option for the transitional list within 30 days of entry into force -/
  optionTimely : Bool
  foreign : Bool
  deriving Repr

inductive Art30Outcome
  | transitionalList           -- n.os 2, 3
  | contractNoLimit            -- n.º 5, foreign teacher meeting n.º 3
  | contract2PlusRenewal       -- n.os 4, 5
  | none                       -- art. 35 (general terms)
  deriving DecidableEq, Repr

/-- Source: DL 310/1983 [corpo] art. 30 n.º 2 (vigor 1900-01-01). The option for the transitional list is due
within 30 days after the act's entry into force. -/
def art30_optionTimely (entryIntoForce declared : Date) : Bool :=
  decide (entryIntoForce ≤ declared) && decide (declared ≤ entryIntoForce.addDays 30)

/-- Source: DL 310/1983 [corpo] art. 30 n.os 2, 3, 4, 5 (vigor 1900-01-01). Quadro teachers, or contracted ones
with 5 years of service by 1983-12-31, who opt in time, enter the transitional list; foreign teachers meeting
those conditions keep their contracts without time limit; teachers with 3 years get a contract (2 years,
renewable once for 1 year). -/
def art30_outcome (t : Teacher) : Art30Outcome :=
  if (t.inQuadro || 5 ≤ t.yearsBy1983) && t.optionTimely then
    if t.foreign then .contractNoLimit else .transitionalList
  else if 3 ≤ t.yearsBy1983 then .contract2PlusRenewal
  else .none

/-- Source: DL 310/1983 [corpo] art. 30 n.º 4 (vigor 1900-01-01). Duration in years of the guaranteed contract:
2, plus 1 if needed to finish professionalisation. -/
def art30_contractYears (neededForProfissionalizacao : Bool) : Nat :=
  2 + (if neededForProfissionalizacao then 1 else 0)

theorem art30_contract_at_most_3 (b : Bool) : art30_contractYears b ≤ 3 := by
  cases b <;> decide

/-- A contracted teacher with fewer than 3 years gets nothing from art. 30 (falls to art. 35). -/
theorem art30_below3_nothing (t : Teacher) (hq : t.inQuadro = false) (h : t.yearsBy1983 < 3) :
    art30_outcome t = .none := by
  have h5 : ¬ 5 ≤ t.yearsBy1983 := by omega
  have h3 : ¬ 3 ≤ t.yearsBy1983 := by omega
  simp [art30_outcome, hq, h5, h3]

/-- Missing the 30-day option drops a 5-year contracted teacher to the 2(+1)-year contract. -/
theorem art30_late_option_cliff (t : Teacher) (h : 5 ≤ t.yearsBy1983) (ho : t.optionTimely = false) :
    art30_outcome t = .contract2PlusRenewal := by
  have h3 : 3 ≤ t.yearsBy1983 := by omega
  simp [art30_outcome, ho, h3]

/-! ## Art. 32 -/

/-- Source: DL 310/1983 [corpo] art. 32 n.º 4 (vigor 1900-01-01). Transitional-list teachers in vocational schools:
up to 18 weekly hours of teaching; only hours beyond 18 count as overtime. -/
def art32_overtimeHours (weeklyHours : Nat) : Nat := weeklyHours - 18

theorem art32_overtime_iff (h : Nat) : 0 < art32_overtimeHours h ↔ 18 < h := by
  unfold art32_overtimeHours; omega

/-- Source: DL 310/1983 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Transitional-list teachers in higher schools are
equated to the corresponding career category and may opt for the salary of their original list. -/
def art32_salary (categorySalary originSalary : Cents) (optsOrigin : Bool) : Cents :=
  if optsOrigin then originSalary else categorySalary

/-- With the best choice, the teacher never earns less than either salary. -/
theorem art32_best_choice (c o : Cents) :
    c ≤ max (art32_salary c o true) (art32_salary c o false) ∧
    o ≤ max (art32_salary c o true) (art32_salary c o false) := by
  simp only [art32_salary, if_true, Bool.false_eq_true, if_false]
  exact ⟨Int.le_max_right _ _, Int.le_max_left _ _⟩

/-! ## Art. 35 -/

/-- Source: DL 310/1983 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Teachers in service at publication who do not
reach the art. 30 thresholds by 1983-12-31 may be hired under the general terms (main reading: below 3 years). -/
def art35_eligible (inServiceAtPublication : Bool) (yearsBy1983 : Nat) : Bool :=
  inServiceAtPublication && decide (yearsBy1983 < 3)

/-- Literal alternative reading of art. 35 n.º 1: below 5 years. -/
def art35_eligible_lit (inServiceAtPublication : Bool) (yearsBy1983 : Nat) : Bool :=
  inServiceAtPublication && decide (yearsBy1983 < 5)

theorem art35_readings_differ (y : Nat) :
    art35_eligible true y ≠ art35_eligible_lit true y ↔ (y = 3 ∨ y = 4) := by
  simp only [art35_eligible, art35_eligible_lit, Bool.true_and, ne_eq, decide_eq_decide]
  omega

/-! ## Art. 37 -/

/-- Source: DL 310/1983 [corpo] art. 37 n.os 2, 3 (vigor 1900-01-01). Students may finish the general Music and
Dance courses under the old curricula up to the 1984-1985 school year (index = starting year); afterwards
they must move to the new curricula. -/
def art37_oldCurriculumAllowed (schoolYear : Nat) : Bool := decide (schoolYear ≤ 1984)

/-- Source: DL 310/1983 [corpo] art. 37 n.º 4 (vigor 1900-01-01). Old higher Music courses (Decreto 18881) and the
Theatre/Cinema courses stay while the new polytechnic courses are not created; their exams may be held in the
3 school years after publication of the creating diplomas. `firstYearAfter` = index of the first school year
after that publication (none: not yet created). -/
def art37_oldHigherCourseRuns (firstYearAfter : Option Nat) : Bool := firstYearAfter.isNone

/-- Source: DL 310/1983 [corpo] art. 37 n.º 4 (vigor 1900-01-01). Exams of the old higher courses allowed in
school year `sy`. -/
def art37_oldExamsAllowed (firstYearAfter : Option Nat) (sy : Nat) : Bool :=
  match firstYearAfter with
  | none => true
  | some k => decide (sy < k + 3)

theorem art37_exam_window (k sy : Nat) (h : k ≤ sy) :
    art37_oldExamsAllowed (some k) sy = true ↔ sy - k < 3 := by
  simp only [art37_oldExamsAllowed, decide_eq_true_eq]; omega

/-! ## Art. 41 -/

inductive CostSource | predecessorAppropriations | schoolOwnBudget | ministryPolytechnicAppropriations
  deriving DecidableEq, Repr

/-- Source: DL 310/1983 [corpo] art. 41 n.os 1, 2 (vigor 1900-01-01). Costs of the music and dance schools and of
the transitional lists: appropriations of the predecessor establishments until end of 1983 (afterwards: own
budget, art. 22 n.º 5); new Escolas Superiores: Ministry appropriations for new polytechnic establishments. -/
def art41_source (newEscolaSuperior : Bool) (d : Date) : CostSource :=
  if newEscolaSuperior then .ministryPolytechnicAppropriations
  else if d ≤ (⟨1983, 12, 31⟩ : Date) then .predecessorAppropriations
  else .schoolOwnBudget

/-- Art. 41 n.º 1 and art. 22 n.º 5 hand over without overlap: own-budget funding exactly when art. 22 n.º 5
applies (valid dates). -/
theorem art41_art22_handover (d : Date) (hv : d.valid = true) :
    (art41_source false d = .schoolOwnBudget) ↔ art22_schoolOwnBudget d = true := by
  obtain ⟨y, m, dd⟩ := d
  have hb := valid_bounds ⟨y, m, dd⟩ hv
  simp only at hb
  simp only [art41_source, art22_schoolOwnBudget, LE.le, Date.key, decide_eq_true_eq]
  by_cases hy : y * 10000 + m * 100 + dd ≤ 19831231
  · have : ¬ 19840101 ≤ y * 10000 + m * 100 + dd := by omega
    simp [hy, this]
  · have : 19840101 ≤ y * 10000 + m * 100 + dd := by omega
    simp [hy, this]

end Law.Acts.DL_310_1983.P007
