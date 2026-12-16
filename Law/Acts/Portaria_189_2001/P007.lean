import Law.Common

/-!
# Portaria 189/2001 (SNS price regulation, anexo I), batch 007: inpatient GDH billing, transfers, short and long
# stays, psychiatry, specific criteria, readmission, day surgery, private rooms

## Articles formalized
Portaria 189/2001 [anexo] arts. 3 (GDH prices for inpatients), 4 (patients treated as inpatients), 5 (transfers),
6 (short- and long-stay outliers), 7 (psychiatry), 9 (specific criteria), 10 (readmission), 11 (day surgery),
13 (private rooms).

## Modelling choices and readings
* Money in euro cents (`Law.Cents`), using the euro amounts printed next to the escudo amounts; rates in
  milli-percent. The level-1 district-hospital reduction to 90 % (arts. 3 n.º 2, 11 n.º 3) is applied exactly with
  `Law.scaled` (result in 10⁻⁵ cent); the statute does not say how to round.
* The GDH tables (anexos II and II-A) are not in the batch text; a table row is the parameter `GdhRow`
  (price, columns D/E; 100 % daily, columns G/H; 60 % daily, columns I/J; thresholds, columns K, L, M). Which of
  the paired columns (D or E, G or H, I or J) applies is not stated in these articles; the row is taken as already
  resolved for the hospital.
* The art. 12 n.º 1 ward dailies that arts. 6, 7, 9 and 13 point to are defined locally (`art12_*`), read from the DB.
* Art. 3 n.º 3 a) / art. 11 n.º 2: the table is a function of a date (`TableAt`) and is evaluated at discharge.
* Art. 3 n.º 3 d): the 24-hour window is read inclusively, counted in whole hours from admission.
* Art. 6 n.º 2: "por cada dia de internamento a contar do respectivo limiar superior" is read as `days - L` extra
  days (the threshold day itself is not counted), so the bill is continuous at L. The other reading
  (`days - L + 1`) bills exactly one more 60 % daily for every stay ≥ L (`art6_readings_differ`). Likewise at M.
* Art. 6: the 90 % reduction of art. 3 n.º 2 applies to the amounts taken from the Tabela (columns D to J), not to
  the art. 12 daily billed beyond column M; the two parts are kept apart (`StayBill`).
* Art. 6 has a cliff at the lower threshold K: a stay of K days is billed K × daily, a stay of K + 1 days the flat
  price. Whether a longer stay can be billed less depends on the table values (not in the DB):
  `art6_monotone_iff_low` shows the bill is monotone exactly when K × daily ≤ price (with L > K + 1 and
  non-negative dailies); `art6_cliff_example` shows the drop otherwise. Not a finding without the table.
* Art. 4: patients who did not stay a night (art. 2 n.º 2) and left against advice or died are billed one 100 %
  daily ("100 % da diária"); procedure not performed or transferred: nothing.
* Art. 5 n.º 4 b) / n.º 5: the receiving hospital's continuity GDH is 465 or 466 (which one is a grouping input);
  the exception compares the price of that GDH with the price of the origin GDH. Under the exception the receiving
  hospital never bills more than the origin GDH price (`art5_n5_le_origin`). N.º 2 a): the sending hospital bills
  at most 50 % of the GDH price (`art5_n2_sending_le_half`).
* Art. 7 n.º 1 b): "até 60 dias após um episódio de internamento anterior" read as at most 60 days between the
  previous discharge and the new admission. A psychiatric readmission within 60 days is billed at the "outros
  serviços" daily (42,90 €), lower than the psychiatric-hospital daily (68,83 €) used for non-acute cases
  (`art7_readmission_daily_lower`): a policy choice, noted only. For readmissions within 72 hours art. 7 n.º 1 b)
  (per-day billing) and art. 10 n.º 1 (no new GDH) both speak; art. 7 b) expressly displaces the GDH rules, so it is
  read as the special rule (`psychReadmissionBill`).
* Art. 9 n.º 1 bills "conforme o disposto no n.º 1 do artigo 12.º": the daily is chosen by hospital kind. The
  Instituto de Oftalmologia Dr. Gama Pinto (art. 3 n.º 1) has no line of its own in art. 12 n.º 1; it is mapped to
  "outros serviços de saúde com internamento" as an explicit modelling choice (note, not a finding).
  N.º 2: permanently ventilated patients are billed 50 % of the ICU daily per day (237,43 €, exact).
* Art. 10: the 72-hour window is read inclusively, in hours from discharge; "clinicamente relacionado" and
  "consolidação de tratamento" are `Bool` inputs.
* Art. 11 n.os 5 and 6: an admission for complications during the procedure/recovery, or within 24 hours of
  discharge (inclusive), replaces the day-surgery GDH by the inpatient GDH only.
* Art. 13: the room supplements of n.º 1 are per day (unit not stated; read as per day of stay). N.º 4 gives no
  companion daily for the semiprivate room (`none`). Medical fees (n.º 3) are an external input.
* All escudo/euro pairs of arts. 12 n.º 1 and 13 agree with the 200,482 conversion rate to the cent
  (`euro_conversions_correct`).

## Findings
None.

## Left out
Art. 3 n.º 3 b) and c) are encoded structurally (one GDH per episode, the price covers all services); the transport
costs of art. 5 n.º 8 (anexo III-A) and the urgency act prices of art. 19 are external inputs.
-/

namespace Law.Acts.Portaria_189_2001.P007

open Law

/-! ## Art. 12 n.º 1 dailies (outside the batch, read from the DB) -/

/-- Source: Portaria 189/2001 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Ward dailies a)–f), in cents. -/
def art12_central : Cents := 19952
/-- Source: Portaria 189/2001 [anexo] art. 12 n.º 1 b) (vigor 1900-01-01). District hospitals, 152,13 €. -/
def art12_district : Cents := 15213
/-- Source: Portaria 189/2001 [anexo] art. 12 n.º 1 c) (vigor 1900-01-01). Health-centre inpatient units, 68,83 €. -/
def art12_healthCentre : Cents := 6883
/-- Source: Portaria 189/2001 [anexo] art. 12 n.º 1 d) (vigor 1900-01-01). Psychiatric hospitals, 68,83 €. -/
def art12_psychiatric : Cents := 6883
/-- Source: Portaria 189/2001 [anexo] art. 12 n.º 1 e) (vigor 1900-01-01). Other inpatient services, 42,90 €. -/
def art12_other : Cents := 4290
/-- Source: Portaria 189/2001 [anexo] art. 12 n.º 1 f) (vigor 1900-01-01). Recognised ICUs, 474,86 €. -/
def art12_icu : Cents := 47486

/-! ## Art. 3 — scope, discharge-date table, level-1 reduction, urgency acts, GDH 483 -/

/-- Hospitals listed in art. 3 n.º 1 (others are outside the GDH regime). -/
inductive Provider
  | central | ipoRegional | gamaPinto
  | district (level1 : Bool)
  | other
  deriving DecidableEq, Repr

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 1 (vigor 1900-01-01). The GDH inpatient table applies only to
central hospitals, IPO regional centres, the Instituto Gama Pinto and district hospitals. -/
def gdhApplies : Provider → Bool
  | .other => false
  | _ => true

/-- One row of the GDH table (anexo II). -/
structure GdhRow where
  price : Cents      -- columns D/E
  daily : Cents      -- columns G/H, 100 % of the daily
  dailyLong : Cents  -- columns I/J, 60 % of the daily
  lower : Nat        -- column K
  upper : Nat        -- column L
  maxT : Nat         -- column M
  deriving Repr

/-- The table in force at a date, indexed by GDH number. -/
abbrev TableAt := Date → Nat → GdhRow

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 3 a) (vigor 1900-01-01). The value billed is the one in force on
the patient's discharge date (admission date irrelevant). -/
def rowForEpisode (t : TableAt) (_admission discharge : Date) (gdh : Nat) : GdhRow := t discharge gdh

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Level-1 district hospitals bill 90 % of the
Tabela; result in 10⁻⁵ cent. Also art. 11 n.º 3 for day surgery. -/
def tableFactor (p : Provider) : Rate :=
  match p with
  | .district true => 90000
  | _ => 100000

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 2 (vigor 1900-01-01). A Tabela amount as billed by provider `p`,
exact (10⁻⁵ cent). -/
def tableAmount (p : Provider) (x : Cents) : Int := scaled x (tableFactor p)

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 3 d) (vigor 1900-01-01). An urgency act may be billed on top of the
GDH only if the admission came through urgency, the act falls within 24 hours of admission, and it was not one of
the acts coded for grouping the patient. -/
def urgencyActBillable (viaUrgency : Bool) (hoursAfterAdmission : Nat) (codedForGrouping : Bool) : Bool :=
  viaUrgency && hoursAfterAdmission ≤ 24 && !codedForGrouping

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 5 (vigor 1900-01-01). GDH 483 prices only with mechanical
ventilation (ICD-9-CM 96.7X); otherwise the GDH 482 prices apply. -/
def priceGdh (grouped : Nat) (mechanicallyVentilated : Bool) : Nat :=
  if grouped = 483 && !mechanicallyVentilated then 482 else grouped

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 3 c) (vigor 1900-01-01). One episode carries exactly one GDH
(a single field), whatever the number of services; n.º 3 b): its price covers all inpatient services, so the only
extras are urgency acts (n.º 3 d) and transport (art. 5 n.º 8). -/
structure Episode where
  gdh : Nat
  admission : Date
  discharge : Date
  days : Nat

/-! ## Art. 6 — short and long stays (art. 3 n.º 4) -/

/-- A stay bill split into the Tabela part (subject to art. 3 n.º 2) and the art. 12 part. -/
structure StayBill where
  tablePart : Cents
  art12Part : Cents
  deriving Repr, DecidableEq

/-- Source: Portaria 189/2001 [anexo] art. 6 n.os 1 e 2 (vigor 1900-01-01). Also art. 3 n.º 4: flat GDH price,
except stays ≤ K (per day at 100 % daily), stays ≥ L (price + 60 % daily per day from L), and stays ≥ M (from M on,
the art. 12 n.º 1 e) daily). -/
def stayBill (r : GdhRow) (days : Nat) : StayBill :=
  if days ≤ r.lower then ⟨days * r.daily, 0⟩
  else if days < r.upper then ⟨r.price, 0⟩
  else if days < r.maxT then ⟨r.price + (days - r.upper : Nat) * r.dailyLong, 0⟩
  else ⟨r.price + (r.maxT - r.upper : Nat) * r.dailyLong, (days - r.maxT : Nat) * art12_other⟩

/-- Source: Portaria 189/2001 [anexo] art. 3 n.º 4 (vigor 1900-01-01). Amount billed per patient for a GDH stay,
with the level-1 reduction on the Tabela part only (10⁻⁵ cent). -/
def gdhBill (p : Provider) (r : GdhRow) (days : Nat) : Int :=
  let b := stayBill r days
  tableAmount p b.tablePart + scaled b.art12Part 100000

/-- The other reading of art. 6 n.º 2: the threshold day itself counts. -/
def stayBillInclusive (r : GdhRow) (days : Nat) : StayBill :=
  if days ≤ r.lower then ⟨days * r.daily, 0⟩
  else if days < r.upper then ⟨r.price, 0⟩
  else if days < r.maxT then ⟨r.price + (days - r.upper + 1 : Nat) * r.dailyLong, 0⟩
  else ⟨r.price + (r.maxT - r.upper + 1 : Nat) * r.dailyLong, (days - r.maxT : Nat) * art12_other⟩

/-- The two readings of "a contar do limiar superior" differ by exactly one 60 % daily on every stay ≥ L
(when K < L). -/
theorem art6_readings_differ (r : GdhRow) (days : Nat) (hK : r.lower < r.upper) (hL : r.upper ≤ days) :
    (stayBillInclusive r days).tablePart = (stayBill r days).tablePart + r.dailyLong := by
  unfold stayBillInclusive stayBill
  have h1 : ¬ days ≤ r.lower := by omega
  have h2 : ¬ days < r.upper := by omega
  simp only [h1, h2, if_false]
  split
  all_goals (push_cast; rw [Int.add_mul, Int.one_mul, Int.add_assoc])

/-- Total of a stay bill. -/
def StayBill.total (b : StayBill) : Cents := b.tablePart + b.art12Part

/-- Cliff at K: if K × daily exceeds the flat price, a stay of K + 1 days is billed less than one of K days. -/
theorem art6_cliff_example :
    let r : GdhRow := ⟨100000, 40000, 24000, 3, 10, 20⟩
    (stayBill r 4).total < (stayBill r 3).total := by decide

/-- Below L, the bill is monotone in the length of stay exactly when K × daily ≤ price (given K + 1 < L). -/
theorem art6_monotone_iff_low (r : GdhRow) (hd : 0 ≤ r.daily) (hKL : r.lower + 1 < r.upper) :
    (∀ d₁ d₂, d₁ ≤ d₂ → d₂ < r.upper → (stayBill r d₁).total ≤ (stayBill r d₂).total) ↔
      (r.lower : Int) * r.daily ≤ r.price := by
  constructor
  · intro h
    have := h r.lower (r.lower + 1) (by omega) hKL
    simpa [stayBill, StayBill.total, show ¬ r.lower + 1 ≤ r.lower by omega, hKL] using this
  · intro hp d₁ d₂ h12 h2
    unfold stayBill StayBill.total
    simp only [h2, if_true]
    by_cases a : d₁ ≤ r.lower <;> by_cases b : d₂ ≤ r.lower <;> simp only [a, b, if_true, if_false]
    · have : (d₁ : Int) ≤ d₂ := by omega
      simp only [Int.add_zero]; exact Int.mul_le_mul_of_nonneg_right this hd
    · simp only [Int.add_zero]
      have : (d₁ : Int) ≤ r.lower := by omega
      exact Int.le_trans (Int.mul_le_mul_of_nonneg_right this hd) hp
    · omega
    · simp only [show d₁ < r.upper by omega, if_true]; exact Int.le_refl _

/-! ## Art. 4 — patients treated as inpatients (art. 2 n.º 2) -/

/-- Ways a patient leaves without staying a night (art. 2 n.º 2). -/
inductive EarlyExit
  | againstAdvice | death | procedureNotDone | transferred
  deriving DecidableEq, Repr

/-- Source: Portaria 189/2001 [anexo] art. 4 a) e b) (vigor 1900-01-01). Against medical advice or death: one
100 % daily (columns G/H); procedure not performed or transfer to another establishment: no payment. -/
def equiparadoBill (r : GdhRow) : EarlyExit → Cents
  | .againstAdvice | .death => r.daily
  | .procedureNotDone | .transferred => 0

/-! ## Art. 5 — transfers -/

/-- Source: Portaria 189/2001 [anexo] art. 5 n.º 2 a) (vigor 1900-01-01). Transfer for lack of resources: the
sending hospital bills the days up to the transfer at the 100 % daily, capped at 50 % of the GDH price. -/
def sendingLackOfResources (r : GdhRow) (daysBefore : Nat) : Cents :=
  min ((daysBefore : Int) * r.daily) (r.price / 2)

/-- Source: Portaria 189/2001 [anexo] art. 5 n.º 2 b) (vigor 1900-01-01). The hospital treating the transferred
patient bills the price of the GDH (with art. 3 n.º 4 / art. 6). -/
def treatingLackOfResources (r : GdhRow) (days : Nat) : StayBill := stayBill r days

theorem art5_n2_sending_le_half (r : GdhRow) (d : Nat) : sendingLackOfResources r d ≤ r.price / 2 :=
  Int.min_le_right _ _

/-- Kind of continuity GDH the receiving hospital groups into (art. 5 n.º 4 b). -/
inductive ContinuityGdh | g465 | g466
  deriving DecidableEq, Repr

/-- Source: Portaria 189/2001 [anexo] art. 5 n.os 3 a 6 (vigor 1900-01-01). Bill of the hospital receiving a
patient for continuity of care: GDH 465/466 (via art. 3 n.º 4 / art. 6); but if that GDH's price exceeds the price
of the origin GDH, days at the origin 100 % daily capped at the origin price (n.º 5); if operated on there, its own
GDH (n.º 6). -/
def receivingContinuity (origin cont own : GdhRow) (days : Nat) (surgery : Bool) : Cents :=
  if surgery then (stayBill own days).total
  else if cont.price > origin.price then min ((days : Int) * origin.daily) origin.price
  else (stayBill cont days).total

/-- Under the n.º 5 exception the receiving hospital never bills more than the origin GDH price. -/
theorem art5_n5_le_origin (origin cont own : GdhRow) (days : Nat) (h : cont.price > origin.price) :
    receivingContinuity origin cont own days false ≤ origin.price := by
  simp only [receivingContinuity, h, if_true]
  exact Int.min_le_right _ _

/-- Source: Portaria 189/2001 [anexo] art. 5 n.º 4 a) (vigor 1900-01-01). Also n.º 3: the sending (treating)
hospital bills its GDH under art. 3 n.º 4 and art. 6. -/
def sendingContinuity (r : GdhRow) (days : Nat) : StayBill := stayBill r days

/-- Source: Portaria 189/2001 [anexo] art. 5 n.º 7 (vigor 1900-01-01). Transfer for an exam requiring admission,
treatment continuing at origin: the treating hospital bills its GDH; the examining hospital may bill the third
party nothing. -/
def examTransfer (r : GdhRow) (days : Nat) : Cents × Cents := ((stayBill r days).total, 0)

/-- Source: Portaria 189/2001 [anexo] art. 5 n.º 8 (vigor 1900-01-01). Air Force helicopter or ambulance transport
is billed on top of the GDH at the anexo III-A cost (external input). -/
def withTransport (gdhAmount : Cents) (helicopterOrAmbulance : Bool) (transportCost : Cents) : Cents :=
  gdhAmount + if helicopterOrAmbulance then transportCost else 0

/-- Source: Portaria 189/2001 [anexo] art. 5 n.º 9 (vigor 1900-01-01). Patients assisted abroad: n.os 2 to 8
apply unchanged (same functions). Art. 5 n.º 10: a responsible third party may move the patient outside the SNS
on paying the GDH price under art. 3 n.º 4 and art. 6. -/
def thirdPartyTransferOut (r : GdhRow) (days : Nat) : Cents := (stayBill r days).total

/-! ## Art. 7 — psychiatry -/

/-- Source: Portaria 189/2001 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Acute episodes: GDH rules, unless admitted
within 60 days of a previous psychiatric episode in the same hospital (per day at the "outros serviços" daily);
non-acute: per day at the psychiatric-hospital daily. `none` = GDH rules apply. -/
def psychDaily (acute : Bool) (daysSincePrevPsychSameHosp : Option Nat) : Option Cents :=
  if acute then
    match daysSincePrevPsychSameHosp with
    | some n => if n ≤ 60 then some art12_other else none
    | none => none
  else some art12_psychiatric

/-- Source: Portaria 189/2001 [anexo] art. 7 n.º 1 b) (vigor 1900-01-01). Bill of a psychiatric episode; for an
acute readmission within 60 days the per-day rule displaces the GDH rules (including art. 10). -/
def psychReadmissionBill (r : GdhRow) (acute : Bool) (prev : Option Nat) (days : Nat) : Cents :=
  match psychDaily acute prev with
  | some d => (days : Int) * d
  | none => (stayBill r days).total

theorem art7_readmission_daily_lower :
    psychDaily true (some 30) = some 4290 ∧ psychDaily false none = some 6883 := by decide

/-! ## Art. 9 — specific criteria -/

/-- Source: Portaria 189/2001 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Cochlear implant, vitreoretinopathy surgery,
pancreas or intestine transplant, ICD implantation/replacement: no GDH price; per day at the art. 12 n.º 1 daily
of the hospital (ICU days at the ICU daily). Gama Pinto mapped to "outros serviços" (modelling choice). -/
def art9Daily (p : Provider) (icu : Bool) : Cents :=
  if icu then art12_icu else
  match p with
  | .central | .ipoRegional => art12_central
  | .district _ => art12_district
  | .gamaPinto | .other => art12_other

/-- Source: Portaria 189/2001 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Permanently ventilated patients: per day,
50 % of the ICU daily. -/
def ventilatedPerDay : Cents := art12_icu / 2

theorem art9_ventilated_exact : ventilatedPerDay * 2 = art12_icu ∧ ventilatedPerDay = 23743 := by decide

/-! ## Art. 10 — readmission -/

/-- Source: Portaria 189/2001 [anexo] art. 10 n.os 1 e 2 (vigor 1900-01-01). A readmission to the same hospital
within 72 hours of discharge pays no new GDH, unless clinically unrelated or for consolidation of treatment. -/
def readmissionGdhPaid (sameHospital : Bool) (hoursSinceDischarge : Nat)
    (clinicallyRelated consolidation : Bool) : Bool :=
  !(sameHospital && hoursSinceDischarge ≤ 72) || !clinicallyRelated || consolidation

/-! ## Art. 11 — day surgery -/

inductive DaySurgeryOutcome | daySurgeryGdh | inpatientGdhOnly
  deriving DecidableEq, Repr

/-- Source: Portaria 189/2001 [anexo] art. 11 n.os 5 e 6 (vigor 1900-01-01). Admission for complications during
the procedure/recovery, or within 24 hours after discharge, replaces the day-surgery GDH by the inpatient GDH. -/
def daySurgeryOutcome (admittedDuring : Bool) (complicationAdmissionHours : Option Nat) : DaySurgeryOutcome :=
  if admittedDuring then .inpatientGdhOnly
  else match complicationAdmissionHours with
    | some h => if h ≤ 24 then .inpatientGdhOnly else .daySurgeryGdh
    | none => .daySurgeryGdh

/-- Source: Portaria 189/2001 [anexo] art. 11 n.os 1 a 4 (vigor 1900-01-01). Day-surgery price from anexo II-A in
force at discharge, 90 % for level-1 district hospitals, only for art. 3 n.º 1 providers (`none` otherwise). -/
def daySurgeryPrice (p : Provider) (tableII_A : Date → Nat → Cents) (discharge : Date) (gdh : Nat) : Option Int :=
  if gdhApplies p then some (tableAmount p (tableII_A discharge gdh)) else none

/-! ## Art. 13 — private rooms -/

inductive Room | special | first | second | semiprivate
  deriving DecidableEq, Repr

/-- Source: Portaria 189/2001 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Private-room supplement for SNS users with
no responsible third party. -/
def roomSupplement : Room → Cents
  | .special => 13418 | .first => 10026 | .second => 5986 | .semiprivate => 3292

/-- Billing method of art. 13 n.º 2. -/
inductive Method | byGdh | byDaily

/-- Source: Portaria 189/2001 [anexo] art. 13 n.os 2 e 3 (vigor 1900-01-01). Self-paying or third-party users:
supplements plus 80 % of the GDH price (by GDH) or the art. 12 dailies; plus medical fees when the doctor is chosen
privately. Result in 10⁻⁵ cent. -/
def privateRoomBill (m : Method) (room : Room) (days : Nat) (gdhPrice art12Dailies : Cents)
    (doctorChosen : Bool) (fees : Cents) : Int :=
  scaled ((days : Int) * roomSupplement room) 100000 +
  (match m with
    | .byGdh => scaled gdhPrice 80000
    | .byDaily => scaled art12Dailies 100000) +
  scaled (if doctorChosen then fees else 0) 100000

/-- Source: Portaria 189/2001 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Companion daily in a private room
(lodging and breakfast); none listed for the semiprivate room. -/
def companionDaily : Room → Option Cents
  | .special => some 3741 | .first => some 2494 | .second => some 1870 | .semiprivate => none

/-- Each euro amount is the escudo amount at 200,482 PTE/€ rounded to the cent (|esc·10⁵ − c·200482| ≤ 100241). -/
theorem euro_conversions_correct :
    let ok (esc : Int) (c : Int) : Bool := (esc * 100000 - c * 200482).natAbs ≤ 100241
    ok 40000 art12_central && ok 30500 art12_district && ok 13800 art12_healthCentre &&
    ok 13800 art12_psychiatric && ok 8600 art12_other && ok 95200 art12_icu &&
    ok 26900 (roomSupplement .special) && ok 20100 (roomSupplement .first) &&
    ok 12000 (roomSupplement .second) && ok 6600 (roomSupplement .semiprivate) &&
    ok 7500 3741 && ok 5000 2494 && ok 3750 1870 = true := by decide

end Law.Acts.Portaria_189_2001.P007
