import Law.Common
import Law.Prazos.Counting

/-!
# DLR 29/2011/A (Azores waste regime): classification of infractions, ancillary sanctions, transitional rules

## Articles formalized
* 229 (classificação das contra-ordenações): the letter lists of n.º 1 (leve, a-nn), n.º 2 (grave, a-ss) and
  n.º 3 (muito grave, a-z) as a classifier on (number, alínea); the extra infractions of n.º 4 (a-q) and their coima
  frames (n.º 5); the quantitative conditions inside n.º 2 c), g), q); the benefit-based raise of the maximum (n.º 7).
* 230 (sanções acessórias): n.º 3 catalogue, the two-year cap of n.º 4, the conditions of n.º 1-3.
* 231 (reposição da situação anterior): the 20-day payment period, the split between guarantee and enforcement (n.º 2-3).
* 235 (planos de ação): one year from entry into force. 246 (entrada em vigor): 30 dias úteis after publication.
* 237 (regime transitório): n.º 1, 3, 4, 5. 238 (aterro): the 50 % and 35 % targets. 239 (reciclagem): 50 % and 70 %.
* 241 (veículos abandonados): n.º 1 a)-c), 2, 3.

## Modelling choices and readings
* Alíneas are indexed from 1 (a = 1, ..., z = 26, aa = 27, ...); `alineaLabel` recovers the letters.
* The classifier says only which gravity the article gives each alínea. The coima frames for leve/grave/muito grave
  are in the general environmental regime (not in this act), so they are not modelled.
* 229 n.º 5 c): "no caso previsto na alínea q)" names no type of person. Read as replacing both a) and b)
  (`coimaFrame`); under the alternative (only b) is replaced) a natural person would stay at the a) frame.
* 229 n.º 7: "a elevação não deve exceder um terço do limite máximo": new maximum <= max + max/3 (cents, floored).
* 229 n.º 2 q): "no prazo de 30 dias ou no prazo acordado": reading A, the agreed period replaces 30 days; reading B,
  the longer of the two applies (`retakeLateA`, `retakeLateB`).
* 229 n.º 2 g): "após a sua conclusão" is read as qualifying only the first limb; the three-month limit is for
  hazardous CDW kept on site and violated when strictly more than three months.
* 231 n.º 2: payment "no prazo de 20 dias" is in time through day 20; enforcement from day 21.
* 235/246: 30 dias úteis counted by `Law.Prazos.addC` (start day excluded) with the national calendar; the
  one-year period of 235 ends on the same calendar date a year later (`addMonths`).
* 237 n.º 5: lapse "seis meses após" is read as on the corresponding date six months later (`addMonths`), in force
  before that date. 238 / 239: "até" a date is read as binding when the end of that day is reached.
* 239 n.º 1 b): the exclusion of category 17 05 04 materials is taken out of both numerator and denominator.
* 241 n.º 2: "não tenham sido removidos no prazo de 30 dias" means not removed by day 30 after collection.
* Judgment facts (gravity justifying a sanction, culpa) are `Bool` inputs.

## Findings
None. (229 n.º 5 c) lets the slaughterhouse-tax frame exceed the legal-person frame of b) for natural persons;
this depends on the reading above and may just be intended, see `q_frame_natural_person`.)

## Left out
The cross-referenced contents of the infractions listed in 229 (the substantive duties live in other articles and
in Regulamentos (CE) 1013/2006 and 1069/2009); 229 n.º 6 (tentativa e negligência, sent to the general law); 230 n.º 1-2
beyond their conditions; 231 n.º 4 (título executivo); 237 n.º 2 and 6, 238 n.º 2 (organisational/procedural).
-/

namespace Law.Acts.DLR_29_2011_A.P030

open Law

/-! ## Article 229 -/

/-- Gravity classes of art. 229 n.º 1-3. -/
inductive Gravity where
  | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 1 a) (vigor 1900-01-01). Letter of the `k`-th alínea (1 = a, 27 = aa). -/
def alineaLabel (k : Nat) : String :=
  String.mk (List.replicate ((k - 1) / 26 + 1) (Char.ofNat (97 + (k - 1) % 26)))

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 1-3 (vigor 1900-01-01). Gravity of alínea `k` (1 = a) of n.º `n`:
n.º 1 a)-nn) leve (40 alíneas), n.º 2 a)-ss) grave (45), n.º 3 a)-z) muito grave (26). -/
def classify (n k : Nat) : Option Gravity :=
  if n = 1 ∧ 1 ≤ k ∧ k ≤ 40 then some .leve
  else if n = 2 ∧ 1 ≤ k ∧ k ≤ 45 then some .grave
  else if n = 3 ∧ 1 ≤ k ∧ k ≤ 26 then some .muitoGrave
  else none

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 4 (vigor 1900-01-01). Alínea `k` (a-q) of n.º 4 is an extra infraction
(Regulamento (CE) 1069/2009 and título III) which is not given a gravity class but its own coima frame. -/
def isN4Infraction (k : Nat) : Bool := decide (1 ≤ k ∧ k ≤ 17)

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 a), 3 a) and 2 c) (vigor 1900-01-01). Abandonment or discharge of
waste in unlicensed places is grave for non-hazardous waste (n.º 2 a)) and muito grave for hazardous waste (n.º 3 a));
the failure to ensure waste management (n.º 2 c)) is grave "com a excepção" of the n.º 3 a) situation. -/
def abandonmentGravity (hazardous : Bool) : Gravity := if hazardous then .muitoGrave else .grave

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 c) (vigor 1900-01-01). Gravity of failing to ensure waste management
under art. 12: grave, except in the situation of n.º 3 a) (abandonment of hazardous waste), which is muito grave. -/
def failToManageGravity (isHazardousAbandonment : Bool) : Gravity := abandonmentGravity isHazardousAbandonment

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 g) (vigor 1900-01-01). Grave: CDW kept on site after the works are
concluded, or hazardous CDW kept on site for more than three months. -/
def cdwKeptViolation (remainsAfterCompletion : Bool) (hazardousMonthsOnSite : Nat) : Bool :=
  remainsAfterCompletion || decide (3 < hazardousMonthsOnSite)

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 q) (vigor 1900-01-01). Reading A: the agreed period (if any) replaces
the 30 days; the retake obligation is breached when more than that has elapsed. -/
def retakeLateA (elapsedDays : Nat) (agreedDays : Option Nat) : Bool :=
  decide (agreedDays.getD 30 < elapsedDays)

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 2 q) (vigor 1900-01-01). Reading B: the longer of 30 days and the
agreed period applies. -/
def retakeLateB (elapsedDays : Nat) (agreedDays : Option Nat) : Bool :=
  decide (max 30 (agreedDays.getD 30) < elapsedDays)

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 5 a)-c) (vigor 1900-01-01). Coima frame (min, max) in cents of the n.º 4
infractions: natural persons 250-3730 EUR, legal persons 2300-44800 EUR, and 2500-44890 EUR for alínea q) (tax of
slaughterhouses) whatever the person. -/
def coimaFrame (legalPerson : Bool) (alineaQ : Bool) : Cents × Cents :=
  if alineaQ then (250000, 4489000)
  else if legalPerson then (230000, 4480000)
  else (25000, 373000)

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 5 (vigor 1900-01-01). A coima amount is within the frame. -/
def coimaWithinFrame (legalPerson alineaQ : Bool) (amount : Cents) : Bool :=
  let f := coimaFrame legalPerson alineaQ
  decide (f.1 ≤ amount ∧ amount ≤ f.2)

/-- Source: DLR 29/2011/A [decreto] art. 229 n.º 7 (vigor 1900-01-01). Maximum coima when the agent obtained a
calculable economic benefit above the maximum and there is no other means of eliminating it: raised up to the benefit,
but by no more than a third of the maximum. -/
def raisedMax (maxCoima benefit : Int) (noOtherMeans : Bool) : Int :=
  if benefit > maxCoima ∧ noOtherMeans = true then min benefit (maxCoima + maxCoima / 3) else maxCoima

theorem alinea_labels : alineaLabel 1 = "a" ∧ alineaLabel 26 = "z" ∧ alineaLabel 27 = "aa" ∧
    alineaLabel 40 = "nn" ∧ alineaLabel 45 = "ss" ∧ alineaLabel 17 = "q" := by decide

theorem classify_iff (n k : Nat) :
    classify n k ≠ none ↔
      (n = 1 ∧ 1 ≤ k ∧ k ≤ 40) ∨ (n = 2 ∧ 1 ≤ k ∧ k ≤ 45) ∨ (n = 3 ∧ 1 ≤ k ∧ k ≤ 26) := by
  unfold classify
  by_cases h1 : n = 1 ∧ 1 ≤ k ∧ k ≤ 40
  · simp [h1]
  · by_cases h2 : n = 2 ∧ 1 ≤ k ∧ k ≤ 45
    · simp [h2]
    · by_cases h3 : n = 3 ∧ 1 ≤ k ∧ k ≤ 26
      · simp [h3]
      · simp only [h1, h2, h3, if_false]
        simp only [ne_eq, not_true_eq_false, false_iff]
        intro h; rcases h with h | h | h <;> contradiction

/-- The n.º 4 infractions get no class in n.º 1-3 (they are not classified, only framed by n.º 5). -/
theorem n4_not_classified (k : Nat) : classify 4 k = none := by
  unfold classify; simp

theorem abandonment_hazardous_worse : abandonmentGravity true ≠ abandonmentGravity false := by decide

/-- Hazardous CDW: exactly three months on site is allowed, four is not. -/
theorem cdw_three_months : cdwKeptViolation false 3 = false ∧ cdwKeptViolation false 4 = true := by decide

/-- The two readings of the retake period differ exactly when the agreed period is shorter than 30 days and the elapsed
time falls between them. -/
theorem retake_readings_differ :
    retakeLateA 20 (some 10) = true ∧ retakeLateB 20 (some 10) = false ∧
    (∀ e a, retakeLateB e a = true → retakeLateA e a = true) := by
  refine ⟨by decide, by decide, ?_⟩
  intro e a h
  simp only [retakeLateB, retakeLateA, decide_eq_true_eq] at *
  cases a <;> simp_all [Option.getD] <;> omega

theorem coimaFrame_wellformed (l q : Bool) : (coimaFrame l q).1 ≤ (coimaFrame l q).2 := by
  cases l <;> cases q <;> decide

/-- Legal-person frame overlaps the natural-person frame (2300 < 3730 EUR). -/
theorem frames_overlap : (coimaFrame true false).1 < (coimaFrame false false).2 := by decide

/-- Under the reading that c) replaces a), a natural person in the q) case can be fined more than a legal person in
any other case, and twelve times the natural-person ceiling. -/
theorem q_frame_natural_person :
    (coimaFrame false true).2 > (coimaFrame true false).2 ∧
    (coimaFrame false true).2 > 12 * (coimaFrame false false).2 := by decide

theorem raisedMax_bounds (m b : Int) (o : Bool) (hm : 0 ≤ m) :
    m ≤ raisedMax m b o ∧ 3 * (raisedMax m b o - m) ≤ m := by
  by_cases h : b > m ∧ o = true
  · have hb : b > m := h.1
    have e : raisedMax m b o = min b (m + m / 3) := by unfold raisedMax; rw [if_pos h]
    rw [e]; clear e h o; simp only [Int.min_def]; split <;> (constructor <;> omega)
  · have e : raisedMax m b o = m := by unfold raisedMax; rw [if_neg h]
    rw [e]; clear e h o; constructor <;> omega

theorem raisedMax_le_benefit (m b : Int) (o : Bool) (h : b > m) (ho : o = true) :
    raisedMax m b o ≤ b := by
  have e : raisedMax m b o = min b (m + m / 3) := by unfold raisedMax; rw [if_pos ⟨h, ho⟩]
  rw [e]; clear e ho o; simp only [Int.min_def]; split <;> omega

/-- No raise without a benefit above the maximum. -/
theorem raisedMax_no_benefit (m b : Int) (o : Bool) (h : b ≤ m) : raisedMax m b o = m := by
  have : ¬ (b > m ∧ o = true) := fun h' => by omega
  unfold raisedMax; rw [if_neg this]

/-! ## Article 230 -/

/-- Ancillary sanctions listed in art. 230 n.º 3. -/
inductive Accessory where
  | seizure | professionBan | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 4 (vigor 1900-01-01). Maximum duration in months, counted from the final
conviction decision: two years for b)-d); a) (apreensão) has no duration. -/
def maxMonths : Accessory → Option Nat
  | .seizure => none
  | _ => some 24

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 4 (vigor 1900-01-01). A duration (months) respects the cap. -/
def durationOk (a : Accessory) (months : Nat) : Bool :=
  match maxMonths a with
  | none => true
  | some m => decide (months ≤ m)

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 4 (vigor 1900-01-01). Latest end of a b)-d) sanction (the same date two
years after the final decision; a 29 February start is clamped by `addMonths`). -/
def latestEnd (decision : Date) : Date := Law.Prazos.addMonths decision 24

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 1 (vigor 1900-01-01). Ancillary sanctions of the general environmental
regime may be imposed together with the coima when the gravity of the infraction justifies it. -/
def canApplyGeneralAccessory (gravityJustifies : Bool) : Bool := gravityJustifies

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 2 (vigor 1900-01-01). Provisional seizure of goods and documents
whenever necessary. -/
def canSeizeProvisionally (necessary : Bool) : Bool := necessary

/-- Source: DLR 29/2011/A [decreto] art. 230 n.º 3 (vigor 1900-01-01). The four sanctions a)-d) may be applied with the
coima only for breaches of Regulamento (CE) 1069/2009 or of título III, according to gravity and culpa. -/
def canApplyN3 (_a : Accessory) (breachOf1069OrTitleIII gravityAndCulpaJustify : Bool) : Bool :=
  breachOf1069OrTitleIII && gravityAndCulpaJustify

theorem seizure_unbounded (m : Nat) : durationOk .seizure m = true := by simp [durationOk, maxMonths]

theorem two_year_cap (a : Accessory) (h : a ≠ .seizure) :
    durationOk a 24 = true ∧ durationOk a 25 = false := by
  cases a <;> simp_all [durationOk, maxMonths]

theorem latestEnd_example : latestEnd ⟨2024, 3, 15⟩ = ⟨2026, 3, 15⟩ := by decide

/-! ## Article 231 -/

/-- Source: DLR 29/2011/A [decreto] art. 231 n.º 2 (vigor 1900-01-01). The services act for the offender's account when the
duty to restore is not voluntarily met; the expenses are collected coercively (execução fiscal) when unpaid 20 days after
notification (payment through day 20 is in time). -/
def coerciveCollection (restorationDone expensesPaid : Bool) (daysSinceNotification : Nat) : Bool :=
  !restorationDone && !expensesPaid && decide (20 < daysSinceNotification)

/-- Source: DLR 29/2011/A [decreto] art. 231 n.º 3 (vigor 1900-01-01). Where the offender gave a caução or other
financial guarantee, it is called first for the unpaid expenses and the insufficiency is collected as in n.º 2.
Returns (taken from the guarantee, left for execução fiscal). -/
def recoverExpenses (unpaid : Int) (guarantee : Option Int) : Int × Int :=
  match guarantee with
  | none => (0, unpaid)
  | some g => (min unpaid g, unpaid - min unpaid g)

theorem recover_conserves (u : Int) (g : Option Int) :
    (recoverExpenses u g).1 + (recoverExpenses u g).2 = u := by
  cases g
  · simp [recoverExpenses]
  · simp only [recoverExpenses, Int.min_def]; split <;> omega

theorem recover_no_remainder_if_enough (u g : Int) (h : u ≤ g) :
    recoverExpenses u (some g) = (u, 0) := by
  simp only [recoverExpenses, Int.min_def]
  rw [if_pos h]; simp

theorem coercive_day_20 :
    coerciveCollection false false 20 = false ∧ coerciveCollection false false 21 = true := by decide

/-! ## Articles 246 and 235 -/

/-- Publication date of the DLR in the Diário da República (série I, 2011-11-16). -/
def publicationDate : Date := ⟨2011, 11, 16⟩

/-- Source: DLR 29/2011/A [decreto] art. 246 (vigor 1900-01-01). Entry into force "30 dias úteis após a data da
publicação": the 30th business day (per calendar `biz` on day numbers) after publication, publication day excluded. -/
def entryIntoForceWith (biz : Nat → Bool) (pub : Date) : Date :=
  Date.ofDays (Law.Prazos.addC biz pub.toDays 30)

/-- Entry into force with the national calendar. -/
def entryIntoForce : Date := entryIntoForceWith Law.Prazos.pt.biz publicationDate

/-- Source: DLR 29/2011/A [decreto] art. 235 (vigor 2016-10-07). Last day to draw up the plans of art. 23: one year from
the entry into force. -/
def planDeadline (entry : Date) : Date := Law.Prazos.addMonths entry 12

/-- Source: DLR 29/2011/A [decreto] art. 235 (vigor 2016-10-07). Waste management entities active at the entry into
force (municipalities and municipal companies included) comply if the plans are ready by the deadline. -/
def planOnTime (activeAtEntry : Bool) (entry readyOn : Date) : Bool :=
  !activeAtEntry || decide (readyOn ≤ planDeadline entry)

theorem entry_in_force_value : entryIntoForce = ⟨2011, 12, 30⟩ := by decide +kernel

theorem plan_deadline_value : planDeadline entryIntoForce = ⟨2012, 12, 30⟩ := by decide +kernel

/-- Whatever the calendar, if every day were a business day the entry into force would be 30 calendar days after
publication. -/
theorem entry_all_days : entryIntoForceWith (fun _ => true) ⟨2011, 11, 16⟩ = ⟨2011, 12, 16⟩ := by decide

/-! ## Article 237 -/

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 1 (vigor 1900-01-01). Licences and concessions issued up to (and on) the
date of entry into force stay in force under their terms. -/
def titleMaintained (issued entry : Date) : Bool := decide (issued ≤ entry)

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 3 (vigor 1900-01-01). For art. 182 n.º 4 the collection network must be
operational in each municipality by 30 June 2012. -/
def collectionNetworkOnTime (operationalOn : Date) : Bool := decide (operationalOn ≤ ⟨2012, 6, 30⟩)

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 4 (vigor 1900-01-01). Reusable packaging (art. 183) must be in use by the
end of 2018 on islands with fewer than 5000 resident inhabitants; no deadline here for other islands. -/
def reusablePackagingDeadline (residents : Nat) : Option Date :=
  if residents < 5000 then some ⟨2018, 12, 31⟩ else none

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 4 (vigor 1900-01-01). Compliance of an island on a given date. -/
def reusablePackagingOk (residents : Nat) (compliedOn : Date) : Bool :=
  match reusablePackagingDeadline residents with
  | none => true
  | some d => decide (compliedOn ≤ d)

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 5 (vigor 1900-01-01). Hospital-waste licences issued by the Direção
Regional de Saúde lapse six months after entry into force. -/
def hospitalLicenceLapseDate (entry : Date) : Date := Law.Prazos.addMonths entry 6

/-- Source: DLR 29/2011/A [decreto] art. 237 n.º 5 (vigor 1900-01-01). A DRS hospital-waste licence is still valid on
`t` iff `t` is before the lapse date (reading: lapses on the date six months later). -/
def hospitalLicenceValid (issuedByDRS : Bool) (entry t : Date) : Bool :=
  !issuedByDRS || decide (t < hospitalLicenceLapseDate entry)

theorem hospital_lapse_value : hospitalLicenceLapseDate entryIntoForce = ⟨2012, 6, 30⟩ := by decide +kernel

/-- The art. 237 n.º 3 date and the n.º 5 lapse date coincide for the national calendar: the hospital licences lapse
the very day the collection networks must be operational. -/
theorem lapse_meets_network_deadline :
    hospitalLicenceLapseDate entryIntoForce = ⟨2012, 6, 30⟩ ∧ collectionNetworkOnTime ⟨2012, 6, 30⟩ = true := by decide +kernel

theorem packaging_threshold :
    reusablePackagingDeadline 4999 = some ⟨2018, 12, 31⟩ ∧ reusablePackagingDeadline 5000 = none := by decide

/-! ## Article 238 -/

/-- Source: DLR 29/2011/A [decreto] art. 238 n.º 1 (vigor 1900-01-01). Base year for the landfill reduction: 1995, or the
most recent earlier year with standardised Eurostat data (`hasData`); if 1995 itself has data it is 1995. -/
def baseYear (hasData : Nat → Bool) : Option Nat :=
  ((List.range 96).find? (fun i => hasData (1995 - i))).map (fun i => 1995 - i)

/-- Source: DLR 29/2011/A [decreto] art. 238 n.º 1 a) b) (vigor 1900-01-01). Maximum share (percent of the base-year
biodegradable municipal waste) that may still go to landfill, binding when the end of day `t` is reached: none before
2013-07-31, 50 % from 2013-07-31, 35 % from 2020-07-31. -/
def landfillCapPercent (t : Date) : Option Nat :=
  if t < ⟨2013, 7, 31⟩ then none
  else if t < ⟨2020, 7, 31⟩ then some 50
  else some 35

/-- Source: DLR 29/2011/A [decreto] art. 238 n.º 1 (vigor 1900-01-01). Tonnage (by weight) sent to landfill respects the
target in force at `t`, given the base-year quantity. -/
def landfillCompliant (t : Date) (toLandfill baseQty : Nat) : Bool :=
  match landfillCapPercent t with
  | none => true
  | some p => decide (toLandfill * 100 ≤ p * baseQty)

theorem landfill_cap_steps :
    landfillCapPercent ⟨2013, 7, 30⟩ = none ∧ landfillCapPercent ⟨2013, 7, 31⟩ = some 50 ∧
    landfillCapPercent ⟨2020, 7, 30⟩ = some 50 ∧ landfillCapPercent ⟨2020, 7, 31⟩ = some 35 := by decide

/-- The 2020 target is strictly stricter: a tonnage compliant in 2021 is compliant in 2015, not conversely. -/
theorem later_target_stricter :
    (∀ q b, landfillCompliant ⟨2021, 1, 1⟩ q b = true → landfillCompliant ⟨2015, 1, 1⟩ q b = true) ∧
    landfillCompliant ⟨2015, 1, 1⟩ 40 100 = true ∧ landfillCompliant ⟨2021, 1, 1⟩ 40 100 = false := by
  refine ⟨?_, by decide, by decide⟩
  intro q b h
  have h1 : landfillCapPercent ⟨2021, 1, 1⟩ = some 35 := by decide
  have h2 : landfillCapPercent ⟨2015, 1, 1⟩ = some 50 := by decide
  simp only [landfillCompliant, h1, h2] at *
  simp at h ⊢
  omega

theorem base_year_1995 : baseYear (fun y => y ≤ 1995) = some 1995 := by decide
theorem base_year_fallback : baseYear (fun y => y ≤ 1993) = some 1993 := by decide
theorem base_year_none : baseYear (fun _ => false) = none := by decide

/-! ## Article 239 -/

/-- Source: DLR 29/2011/A [decreto] art. 239 n.º 1 a) (vigor 1900-01-01). Preparation for reuse and recycling of
municipal waste reaches at least 50 % by weight. -/
def urbanRecyclingMet (prepared total : Nat) : Bool := decide (50 * total ≤ 100 * prepared)

/-- Source: DLR 29/2011/A [decreto] art. 239 n.º 1 b) (vigor 1900-01-01). Material recovery of non-hazardous CDW reaches
at least 70 % by weight, natural materials of LER 17 05 04 excluded from both recovered and total (reading). -/
def cdwRecoveryMet (recovered total naturalRecovered naturalTotal : Int) : Bool :=
  decide (70 * (total - naturalTotal) ≤ 100 * (recovered - naturalRecovered))

/-- Source: DLR 29/2011/A [decreto] art. 239 n.º 2 (vigor 1900-01-01). The targets must be achieved by 31 December 2020:
they bind once the end of that day is reached. -/
def targetsBinding (t : Date) : Bool := decide (⟨2020, 12, 31⟩ ≤ t)

/-- Source: DLR 29/2011/A [decreto] art. 239 n.º 1-2 (vigor 1900-01-01). Both targets are respected on `t` (vacuously
before the deadline). -/
def recyclingTargetsOk (t : Date) (prepared total recovered cdwTotal natRec natTot : Nat) : Bool :=
  !targetsBinding t ||
    (urbanRecyclingMet prepared total && cdwRecoveryMet recovered cdwTotal natRec natTot)

theorem urban_exactly_half : urbanRecyclingMet 50 100 = true ∧ urbanRecyclingMet 49 100 = false := by decide

theorem cdw_exclusion_helps :
    cdwRecoveryMet 60 100 0 0 = false ∧ cdwRecoveryMet 60 100 10 30 = true := by decide

theorem not_binding_before : recyclingTargetsOk ⟨2020, 12, 30⟩ 0 100 0 100 0 0 = true := by decide

/-! ## Article 241 -/

/-- Entities mentioned in art. 241. -/
inductive Body where
  | municipality | region | regionalGovernmentMember | fundoRegionalTransportes
  deriving DecidableEq, Repr

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 1 a) (vigor 1900-01-01). Vehicles collected and considered abandoned
under the Código da Estrada are acquired by occupation by the municipality in whose area they were collected. -/
def acquirerN1 (collectedAndAbandoned : Bool) : Option Body :=
  if collectedAndAbandoned then some .municipality else none

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 1 b) c) (vigor 1900-01-01). Who fixes the removal and collection fee,
charged to the last known owner: the municipality when done by municipal services (or on their account), the member
of the Regional Government for transport (by portaria) when done by regional services (or on their account). -/
def feeSetter (byMunicipalServices : Bool) : Body :=
  if byMunicipalServices then .municipality else .regionalGovernmentMember

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 2 (vigor 1900-01-01). Vehicles abandoned in favour of the Region and not
removed by regional services within 30 days of collection (`removalDay` = days after collection when removed; judged at
`elapsed` days) go to the municipality if the premises are municipal (n.º 1 a) rule). -/
def municipalityTakesRegionVehicle (abandonedForRegion : Bool) (removalDay : Option Nat) (elapsed : Nat)
    (premisesMunicipal : Bool) : Bool :=
  abandonedForRegion && premisesMunicipal && decide (30 < elapsed) &&
    (match removalDay with | none => true | some d => decide (30 < d))

/-- Source: DLR 29/2011/A [decreto] art. 241 n.º 3 (vigor 1900-01-01). Fees and sale proceeds of vehicles collected by
regional services on roads and spaces managed by the Region are revenue of the Fundo Regional dos Transportes Terrestres. -/
def revenueRecipient (byRegionalServices onRegionManagedSpace : Bool) : Option Body :=
  if byRegionalServices && onRegionManagedSpace then some .fundoRegionalTransportes else none

theorem day30_removal_in_time :
    municipalityTakesRegionVehicle true (some 30) 40 true = false ∧
    municipalityTakesRegionVehicle true (some 31) 40 true = true ∧
    municipalityTakesRegionVehicle true none 30 true = false ∧
    municipalityTakesRegionVehicle true none 31 true = true := by decide

theorem fee_setter_distinct : feeSetter true ≠ feeSetter false := by decide

end Law.Acts.DLR_29_2011_A.P030
