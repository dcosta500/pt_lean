import Law.Common

/-!
# Decreto-Lei n.º 103/2023 (dedicação plena; regime jurídico das USF, anexo I), batch 014

## Articles formalized
Anexo I art. 29 (doctors: list-size supplement with the 1,8 uplift, home visits, coordinator, training supervisor,
extended opening hours, IDE compensation), art. 30 (nurses: components, equal group split, 1360 EUR ceiling,
pensionable components, holiday/Christmas subsidies), art. 31 (nurses: list-size supplement, extended hours, IDE),
art. 32 (technical assistants: components, 2000-utente average condition, group split, 687 EUR ceiling), art. 33
(technical assistants: list-size supplement, extended hours, IDE), art. 36 (transition of existing USF), art. 40
n.º 1 (three-year monitoring report), art. 41 (90-day regulation deadline). Tabela I of anexo I (IDE → payment) is
encoded because arts. 29 n.º 7, 31 n.º 4 and 33 n.º 4 compute through it.

## Modelling choices and readings
* Amounts are non-negative cents held in `Nat`; IDE and IDG are in tenths of a percentage point (765 = 76,5 %).
* "por cada aumento de 55 UP acima de 1917 UP" counts complete increments only (floor). "valorizados até a lista
  atingir 2412 UP" caps the UP counted at 2412, so at most 9 increments (doctors and nurses).
* Art. 33 n.º 1 c) «valorizados até ao máximo de 639 UP» is read as 639 UP of increase above 2474 (an absolute 639 UP
  would be below the 2474 starting point), so at most 9 increments.
* Art. 33 n.º 1 a): the 60 EUR per increment is read as a per-assistant amount computed on the average UP per
  assistant; the group total of art. 32 n.º 4 is then `n × amount`, split equally. Under the other reading (60 EUR for
  the whole group) each share is smaller still, so the ceiling theorem below covers both.
* Tabela I: below 50 % nothing; in [50; 90[ `VMM × (IDE − 50) / 40`; from 90 % the full VMM. Rounding is not stated;
  floor to the cent is used.
* Art. 29 n.os 5-6 (and 31 n.os 2-3, 33 n.os 2-3): the hourly value times the contracted weekly hours; the statute does
  not say how this weekly figure becomes monthly pay, so the product is the output.
* Art. 36 n.º 6 depends on the IDE having been "atingido"; the input is the best IDE reached so far. The IDG of
  Portaria 212/2017 is an input. Art. 36 n.º 4 extends only n.º 2 to candidate UCSP; a candidate UCSP with IDG below
  60 % is covered by no paragraph (`notCovered`); it is not an existing USF under n.º 1, so this is not a gap.
* Arts. 40-41: "entrada em vigor do presente regime jurídico" is read as the decree's entry into force (the annex is
  part of the decree), the day after publication on 2023-11-07.

## Notes (not findings)
* The ceilings of art. 30 n.º 6 (1360 EUR) and art. 32 n.º 6 (687 EUR) equal exactly the maximum list supplement plus
  the maximum IDE compensation, so they never bind (`nurse_ceiling_never_binds`, `assistant_ceiling_never_binds`).
  The doctors' ceiling of art. 28 n.º 4 (3484 EUR) is far below the corresponding sum (1794 + 2860 = 4654 EUR): a
  doctor with full IDE gains nothing from the 3rd to the 9th list increment (`doctor_ceiling_flattens_increments`), so
  the 1,8 uplift and the 2412 UP valuation limit of art. 29 n.º 1 b)-c) are partly ineffective for such doctors. This
  is the effect of an explicit ceiling, not a contradiction.
* Art. 33 n.º 2 refers to «o suplemento previsto no n.º 2 do artigo 28.º» (the doctors' extension supplement); the
  assistants' one is art. 32 n.º 2. Tabela I cites «alínea b)» of arts. 29 n.º 7, 31 n.º 4, 33 n.º 4 as fixing the VMM,
  which is in alínea a). Both are slips that change no amount.

## Left out
Art. 29 n.º 8, 31 n.º 5, 33 n.º 5, 30 n.º 3 b), 32 n.º 3 b) (carteira adicional: reference to art. 6); art. 36 n.º 7
(transition to dedicação plena "tem em consideração" the origin regime: judgment); art. 40 n.º 2 (creates the ENA:
organisational).
-/

namespace Law.Acts.DL_103_2023.P014

open Law

/-! ## Tabela I: IDE compensation -/

/-- Source: DL 103/2023 [anexo] tabela I (vigor 1900-01-01). Monthly IDE compensation from the VMM (cents) and the
IDE (tenths of %): 0 below 50 %, `VMM × (IDE − 50)/40` in [50; 90[, VMM from 90 %. -/
def idePay (vmm ide : Nat) : Nat :=
  if ide < 500 then 0 else if ide < 900 then vmm * (ide - 500) / 400 else vmm

theorem idePay_le_vmm (vmm ide : Nat) : idePay vmm ide ≤ vmm := by
  unfold idePay
  split
  · exact Nat.zero_le _
  · split
    · rename_i _ h
      apply Nat.div_le_of_le_mul
      have : ide - 500 ≤ 400 := by omega
      calc vmm * (ide - 500) ≤ vmm * 400 := Nat.mul_le_mul_left _ this
        _ = 400 * vmm := Nat.mul_comm _ _
    · exact Nat.le_refl _

/-- Tabela I is continuous at 90 %: the formula already yields the full VMM there (no cliff). -/
theorem idePay_formula_at_90 (vmm : Nat) : vmm * (900 - 500) / 400 = vmm := by
  simp

/-- Tabela I is monotone in the IDE. -/
theorem idePay_mono (vmm a b : Nat) (h : a ≤ b) : idePay vmm a ≤ idePay vmm b := by
  unfold idePay
  by_cases ha : a < 500
  · simp [ha]
  · by_cases hb9 : b < 900
    · have ha9 : a < 900 := by omega
      have hb5 : ¬ b < 500 := by omega
      simp only [ha, ha9, hb5, hb9, if_false, if_true]
      exact Nat.div_le_div_right (Nat.mul_le_mul_left _ (by omega))
    · have hb5 : ¬ b < 500 := by omega
      simp only [ha, hb5, hb9, if_false]
      split
      · have := idePay_le_vmm vmm a
        unfold idePay at this
        simpa [ha, *] using this
      · exact Nat.le_refl _

/-! ## Art. 29: doctors -/

/-- Source: DL 103/2023 [anexo] art. 29 n.º 1 a) b) (vigor 1900-01-01). Complete 55-UP increments above 1917 UP,
counting UP only up to 2412. -/
def doctorIncrements (up : Nat) : Nat :=
  if up ≤ 1917 then 0 else (min up 2412 - 1917) / 55

/-- Source: DL 103/2023 [anexo] art. 29 n.º 1 a) b) c) (vigor 1900-01-01). Doctor's list-size supplement (cents):
130 EUR per increment, ×1,8 (234 EUR) for the first six, only if the list has at least 1550 utentes. -/
def doctorListSupplement (utentes up : Nat) : Nat :=
  if utentes ≥ 1550 then
    23400 * min (doctorIncrements up) 6 + 13000 * (doctorIncrements up - 6)
  else 0

theorem doctorIncrements_le_9 (up : Nat) : doctorIncrements up ≤ 9 := by
  unfold doctorIncrements; split <;> omega

/-- The doctor's list supplement never exceeds 1794 EUR (6 × 234 + 3 × 130). -/
theorem doctorListSupplement_max (utentes up : Nat) : doctorListSupplement utentes up ≤ 179400 := by
  have := doctorIncrements_le_9 up
  unfold doctorListSupplement; split <;> omega

/-- Source: DL 103/2023 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Home-visit allowance: 30 EUR per visit, at most
20 visits a month (expenses included). -/
def homeVisitAllowance (visits : Nat) : Nat := 3000 * min visits 20

/-- Source: DL 103/2023 [anexo] art. 29 n.os 3 e 4 (vigor 1900-01-01). Coordinator supplement 910 EUR; training
supervisor supplement 520 EUR, open to any USF doctor including the coordinator (they cumulate). -/
def doctorFunctionSupplements (coordinator supervisor : Bool) : Nat :=
  (if coordinator then 91000 else 0) + (if supervisor then 52000 else 0)

/-- Hourly values for extended opening (cents): weekday, weekend/holiday. -/
structure ExtensionRates where
  weekday : Nat
  weekend : Nat

/-- Source: DL 103/2023 [anexo] art. 29 n.º 5 (vigor 1900-01-01). Doctors: 180 EUR (weekdays), 235 EUR (weekends and
holidays). -/
def doctorExtensionRates : ExtensionRates := ⟨18000, 23500⟩

/-- Source: DL 103/2023 [anexo] art. 29 n.º 6 (vigor 1900-01-01). Extension supplement: value × contracted weekly
hours of extension (zero when not contracted). The same rule is art. 31 n.º 3 and art. 33 n.º 3. -/
def extensionSupplement (r : ExtensionRates) (contracted : Bool) (weekdayHours weekendHours : Nat) : Nat :=
  if contracted then r.weekday * weekdayHours + r.weekend * weekendHours else 0

/-- Source: DL 103/2023 [anexo] art. 29 n.º 7 a) b) (vigor 1900-01-01). Doctor's IDE compensation: VMM 2860 EUR
through tabela I. -/
def doctorIde (ide : Nat) : Nat := idePay 286000 ide

/-- Source: DL 103/2023 [anexo] art. 28 n.º 4 (vigor 1900-01-01). Ceiling of 3484 EUR on list supplement (art. 28
n.º 1 a)) plus IDE compensation (art. 28 n.º 3 a)) for a doctor. -/
def doctorCeiling : Nat := 348400

/-- Doctor's capped list supplement + IDE compensation (arts. 28 n.º 4 and 29). -/
def doctorCappedCore (utentes up ide : Nat) : Nat :=
  min (doctorListSupplement utentes up + doctorIde ide) doctorCeiling

/-- With full IDE (≥ 90 %), every list from the 3rd increment up to the 2412 UP limit pays the same: the art. 28 n.º 4
ceiling absorbs increments 3 to 9 and most of the 1,8 uplift. -/
theorem doctor_ceiling_flattens_increments (utentes up ide : Nat)
    (hu : utentes ≥ 1550) (hk : doctorIncrements up ≥ 3) (hi : ide ≥ 900) :
    doctorCappedCore utentes up ide = doctorCeiling := by
  unfold doctorCappedCore doctorListSupplement doctorIde idePay doctorCeiling
  have h1 : ¬ ide < 500 := by omega
  have h2 : ¬ ide < 900 := by omega
  simp only [hu, h1, h2, if_true, if_false]
  omega

/-- IDE compensation alone (≤ 2860 EUR) stays under the ceiling: it only bites in combination with the list
supplement. -/
theorem doctorIde_below_ceiling (ide : Nat) : doctorIde ide < doctorCeiling := by
  have := idePay_le_vmm 286000 ide
  unfold doctorIde doctorCeiling; omega

/-! ## Arts. 30-31: nurses -/

/-- Source: DL 103/2023 [anexo] art. 31 n.º 1 a) b) (vigor 1900-01-01). Nurse's list-size supplement: 100 EUR per
complete 55-UP increment above 1917 UP, UP counted up to 2412, if the list has at least 1550 utentes. -/
def nurseListSupplement (utentes up : Nat) : Nat :=
  if utentes ≥ 1550 then 10000 * doctorIncrements up else 0

/-- Source: DL 103/2023 [anexo] art. 31 n.º 2 (vigor 1900-01-01). Nurses: 89 EUR (weekdays), 115 EUR (weekends and
holidays) per weekly hour of contracted extension (multiplied as in art. 31 n.º 3). -/
def nurseExtensionRates : ExtensionRates := ⟨8900, 11500⟩

/-- Source: DL 103/2023 [anexo] art. 31 n.º 4 a) b) (vigor 1900-01-01). Nurse's IDE compensation: VMM 460 EUR through
tabela I. -/
def nurseIde (ide : Nat) : Nat := idePay 46000 ide

/-- Source: DL 103/2023 [anexo] art. 30 n.º 4 (vigor 1900-01-01). Group components (list supplement, n.º 1, and
extension supplement, n.º 2) are split equally; each member's monthly share. The same rule is art. 32 n.º 4. -/
def groupShare (groupTotal members : Nat) : Nat := groupTotal / members

/-- Source: DL 103/2023 [anexo] art. 30 n.os 5 e 6 (vigor 1900-01-01). Nurse's share of the list supplement plus the
IDE compensation (paid in full to each nurse), capped at 1360 EUR. -/
def nurseCappedCore (listShare ide : Nat) : Nat := min (listShare + nurseIde ide) 136000

/-- A member's equal share of group list supplements never exceeds the individual maximum. -/
theorem groupShare_le (total n m : Nat) (h : total ≤ n * m) : groupShare total n ≤ m :=
  Nat.div_le_of_le_mul (by rw [Nat.mul_comm] at h; exact Nat.mul_comm m n ▸ h)

/-- Art. 30 n.º 6 never binds: 9 × 100 EUR + 460 EUR = 1360 EUR exactly. -/
theorem nurse_ceiling_never_binds (listShare ide : Nat) (h : listShare ≤ 90000) :
    nurseCappedCore listShare ide = listShare + nurseIde ide := by
  have := idePay_le_vmm 46000 ide
  unfold nurseCappedCore nurseIde at *; omega

theorem nurseListSupplement_max (utentes up : Nat) : nurseListSupplement utentes up ≤ 90000 := by
  have := doctorIncrements_le_9 up
  unfold nurseListSupplement; split <;> omega

/-- Workplace components of a team member's pay (arts. 30 and 32). -/
inductive Component | listSupplement | extension | ide | carteira
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [anexo] art. 30 n.os 7 e 8 (vigor 1900-01-01). Nurses: the list supplement and IDE compensation
count for retirement; all components of the article carry holiday and Christmas subsidies. Same rule: art. 32 n.os 7
e 8. -/
def pensionable : Component → Bool
  | .listSupplement => true
  | .ide => true
  | _ => false

/-- See `pensionable`: every component of arts. 30/32 carries holiday and Christmas subsidies. -/
def carriesHolidaySubsidies (_ : Component) : Bool := true

/-! ## Arts. 32-33: technical assistants -/

/-- Source: DL 103/2023 [anexo] art. 33 n.º 1 a) c) (vigor 1900-01-01). Complete 71-UP increments of the average UP
per assistant above 2474 UP, at most 639 UP of increase. -/
def assistantIncrements (avgUp : Nat) : Nat :=
  if avgUp ≤ 2474 then 0 else min (avgUp - 2474) 639 / 71

/-- Source: DL 103/2023 [anexo] art. 32 n.º 1 (vigor 1900-01-01) and art. 33 n.º 1 a) b) (vigor 1900-01-01).
Assistant's list supplement: 60 EUR per increment, only when the average is at least 2000 utentes per assistant. -/
def assistantListSupplement (avgUtentes avgUp : Nat) : Nat :=
  if avgUtentes ≥ 2000 then 6000 * assistantIncrements avgUp else 0

/-- Source: DL 103/2023 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Assistants: 50 EUR (weekdays), 65 EUR (weekends and
holidays) per weekly hour of contracted extension. -/
def assistantExtensionRates : ExtensionRates := ⟨5000, 6500⟩

/-- Source: DL 103/2023 [anexo] art. 33 n.º 4 a) b) (vigor 1900-01-01). Assistant's IDE compensation: VMM 147 EUR
through tabela I. -/
def assistantIde (ide : Nat) : Nat := idePay 14700 ide

/-- Source: DL 103/2023 [anexo] art. 32 n.os 5 e 6 (vigor 1900-01-01). Assistant's share of the list supplement plus
the IDE compensation (paid in full), capped at 687 EUR. -/
def assistantCappedCore (listShare ide : Nat) : Nat := min (listShare + assistantIde ide) 68700

theorem assistantListSupplement_max (a u : Nat) : assistantListSupplement a u ≤ 54000 := by
  unfold assistantListSupplement assistantIncrements
  split
  · split <;> omega
  · omega

/-- Art. 32 n.º 6 never binds: 9 × 60 EUR + 147 EUR = 687 EUR exactly. -/
theorem assistant_ceiling_never_binds (listShare ide : Nat) (h : listShare ≤ 54000) :
    assistantCappedCore listShare ide = listShare + assistantIde ide := by
  have := idePay_le_vmm 14700 ide
  unfold assistantCappedCore assistantIde at *; omega

/-- Extension rates are ordered doctor > nurse > assistant, and weekend > weekday in each group. -/
theorem extension_rates_ordered :
    nurseExtensionRates.weekday < doctorExtensionRates.weekday ∧
    assistantExtensionRates.weekday < nurseExtensionRates.weekday ∧
    nurseExtensionRates.weekend < doctorExtensionRates.weekend ∧
    assistantExtensionRates.weekend < nurseExtensionRates.weekend ∧
    doctorExtensionRates.weekday < doctorExtensionRates.weekend ∧
    nurseExtensionRates.weekday < nurseExtensionRates.weekend ∧
    assistantExtensionRates.weekday < assistantExtensionRates.weekend := by decide

/-! ## Art. 36: transition -/

/-- Kind of unit at the regime's entry into force. -/
inductive UnitKind | usfModelA | usfModelB | ucspCandidate
  deriving DecidableEq, Repr

/-- Remuneration regime resulting from art. 36. -/
inductive RemRegime
  /-- the new regime in full, chapter VII included -/
  | newFull
  /-- the new regime except the chapter VII remuneration -/
  | newWithoutChapterVII
  /-- chapter VII of DL 298/2007, except doctors' base pay (art. 4 n.º 2 of the decree) -/
  | legacy298
  /-- not covered by art. 36 -/
  | notCovered
  deriving DecidableEq, Repr

/-- Source: DL 103/2023 [anexo] art. 36 n.os 1-6 (vigor 2023-12-21). Model A: IDG ≥ 60 % → full regime, else no
chapter VII; candidate UCSP meeting n.º 2 → full regime; model B: legacy chapter VII until 2024-12-31 unless the
professionals reached IDE ≥ 76,5 %. -/
def transitionRegime (kind : UnitKind) (idg bestIde : Nat) (d : Date) : RemRegime :=
  match kind with
  | .usfModelA => if idg ≥ 600 then .newFull else .newWithoutChapterVII
  | .ucspCandidate => if idg ≥ 600 then .newFull else .notCovered
  | .usfModelB => if d ≤ ⟨2024, 12, 31⟩ && bestIde < 765 then .legacy298 else .newFull

/-- Model A units below the IDG threshold stay outside chapter VII at every date and IDE, while model B units all
reach the full regime after 2024: the transition never upgrades a low-IDG model A unit. -/
theorem modelA_low_idg_permanent (idg ide : Nat) (d : Date) (h : idg < 600) :
    transitionRegime .usfModelA idg ide d = .newWithoutChapterVII := by
  simp [transitionRegime]; omega

theorem modelB_after_2024 (idg ide : Nat) (d : Date) (h : (⟨2024, 12, 31⟩ : Date) < d) :
    transitionRegime .usfModelB idg ide d = .newFull := by
  have : ¬ d ≤ ⟨2024, 12, 31⟩ := by
    show ¬ d.key ≤ _; have : (⟨2024, 12, 31⟩ : Date).key < d.key := h; omega
  simp [transitionRegime, this]

/-! ## Arts. 40-41: deadlines -/

/-- Source: DL 103/2023 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Entry into force the day after publication
(Diário da República of 2023-11-07). -/
def entryIntoForce : Date := Date.addDays ⟨2023, 11, 7⟩ 1

/-- Source: DL 103/2023 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Monitoring and evaluation report due within three
years of entry into force (same day and month, three years later). -/
def monitoringReportDeadline : Date := ⟨entryIntoForce.y + 3, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DL 103/2023 [anexo] art. 41 (vigor 1900-01-01). Regulations approved within 90 days of entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 90

/-- Both deadlines had passed at the DB snapshot: 2024-02-06 and 2026-11-08. -/
theorem deadlines_passed :
    regulationDeadline = ⟨2024, 2, 6⟩ ∧ monitoringReportDeadline = ⟨2026, 11, 8⟩ ∧
    regulationDeadline < snapshot ∧ monitoringReportDeadline < snapshot := by decide +kernel

end Law.Acts.DL_103_2023.P014
