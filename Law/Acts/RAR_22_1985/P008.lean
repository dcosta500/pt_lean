import Law.Common

/-!
# Acto de Adesão de Espanha e Portugal (RAR 22/1985), annex: transitional and safeguard provisions, arts. 373 to 399

## Articles formalized
373 (customs duties as own resources), 374 (degressive refund of VAT/GNP resources), 376 (CIF price of steel to the
Azores and Madeira), 377 (tobacco tax derogation), 379 (safeguard measures and Commission deadlines), 381 (first meeting
of the Assembly), 394 (deferral of the agricultural rules), 398 (notification of ECSC art. 65 agreements), 399 (communication
of radiation-protection provisions).
Triaged: 380 (anti-dumping, judgment), 396 (adaptations, reference/organisational).

## Modelling choices and readings
* The DRE text of most of these articles is cut off mid-sentence (373 ends at "integralmente devido a part", 374 at
  "em favor do R", 376 at "território continental da República", 377 at "Decisão do Conselho de 19 de Dezemb",
  379 n.º 4 at "um trabalho a", 381, 394 n.º 3, 396, 398, 399 likewise). Only what is printed is encoded. Whatever follows
  the cut (the date from which duties on oilseeds and phased agricultural products are fully due, the treatment of the
  amount tied to the deduction of the 1985 Decision, the rest of 394 n.º 3, the starting point of the 3 months of art. 399)
  is out; the start of art. 399's period is therefore a parameter.
* "adesão" (the accession date) is not in these articles: it is a parameter.
* "1.ª etapa" and the classification of a product (general, oilseeds under Regulamento 136/66, phased agricultural product)
  are inputs. Percentages are milli-percent and the refund is money times rate (`Law.scaled`, units of 10^-5 cent).
* Art. 379 n.º 2: "5 dias úteis a contar da recepção" counts working days after the day of receipt, the working-day calendar is
  a parameter; the 24 hours are elapsed hours.
* Art. 398: "Apenas os acordos e decisões notificados se mantêm" is read as notified within the 3 months (strict reading);
  the literal reading (any notification) is `provisionallyInForceLiteral`.

## Findings
None.

## Left out
Monthly calculation and availability to the Commission of art. 373, the amount tied to the 1985 Decision deduction in art. 374,
and everything printed after the truncation points.
-/

namespace Law.Acts.RAR_22_1985.P008

open Law

def d (y m dd : Nat) : Date := ⟨y, m, dd⟩

/-- One month later; the day is clamped to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.y * 12 + (t.m - 1) + n
  let y := k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ### Article 373 -/

/-- The classes of product that art. 373 distinguishes. -/
inductive Product373
  | general
  | oilseeds        -- "sementes e frutos oleaginosos e produtos seus derivados", Regulamento 136/66/CEE
  | phasedAgri      -- "produtos agrícolas sujeitos a transição por etapas", arts. 309.º a 341.º
  deriving DecidableEq, Repr

/-- Source: RAR 22/1985 [anexo] art. 373 (vigor 1900-01-01). Customs duties counted as own resources, computed as if Portugal applied the
common customs tariff: general products until 1992-12-31, oilseeds and phased agricultural products until 1995-12-31;
phased agricultural imports are excluded during the first stage. -/
def ownResourceDuties (p : Product373) (firstStage : Bool) (day : Date) : Prop :=
  day ≤ (match p with
    | .general => d 1992 12 31
    | _ => d 1995 12 31) ∧ ¬ (p = .phasedAgri ∧ firstStage = true)

instance (p : Product373) (f : Bool) (t : Date) : Decidable (ownResourceDuties p f t) := by
  unfold ownResourceDuties; infer_instance

/-- Source: RAR 22/1985 [anexo] art. 373 (vigor 1900-01-01). Amount of the duty: the common-tariff duty, or, if the Commission's measures
under art. 210 n.º 3 are applied, the levy ("direito nivelador de compensação") on the third-country products used. -/
def dutyAmount (art210n3Applied : Bool) (tariffDuty levyDuty : Cents) : Cents :=
  if art210n3Applied then levyDuty else tariffDuty

/-- Source: RAR 22/1985 [anexo] art. 373 (vigor 1900-01-01). From 1993-01-01 the total of the duties is fully due for general products (the
date for oilseeds and phased products is cut off in the DB text). -/
def fullyDueGeneral (day : Date) : Prop := d 1993 1 1 ≤ day

instance (t : Date) : Decidable (fullyDueGeneral t) := by unfold fullyDueGeneral; infer_instance

/-- For general products the transitional scope and the full liability partition all dates (no gap, no overlap). -/
theorem general_373_partition (t : Date) (hm1 : 1 ≤ t.m) (hm : t.m ≤ 12) (hd1 : 1 ≤ t.d) (hd : t.d ≤ 31) :
    (ownResourceDuties .general false t ∨ fullyDueGeneral t) ∧
    ¬ (ownResourceDuties .general false t ∧ fullyDueGeneral t) := by
  have : ∀ a b : Date, (a ≤ b) ↔ a.key ≤ b.key := fun _ _ => Iff.rfl
  unfold ownResourceDuties fullyDueGeneral
  simp only [d, this, Date.key]
  simp
  omega

/-! ### Article 374 -/

/-- Source: RAR 22/1985 [anexo] art. 374 (vigor 1900-01-01). Degressive refund percentage (milli-percent) of the VAT and GNP resources:
87 % in 1986, 70 % 1987, 55 % 1988, 40 % 1989, 25 % 1990, 5 % 1991; the text gives none for other years. -/
def refundPct (y : Nat) : Option Rate :=
  if y = 1986 then some 87000 else if y = 1987 then some 70000 else if y = 1988 then some 55000
  else if y = 1989 then some 40000 else if y = 1990 then some 25000 else if y = 1991 then some 5000 else none

/-- Source: RAR 22/1985 [anexo] art. 374 (vigor 1900-01-01). Resources are fully due from 1986-01-01. -/
def fullyDue374 (day : Date) : Prop := d 1986 1 1 ≤ day

/-- Source: RAR 22/1985 [anexo] art. 374 (vigor 1900-01-01). Refund of the payments made in year `y` (money x rate, 10^-5 cent):
the percentage applies to the payments minus the part tied to the deduction of art. 3 n.º 3 b), c), d) of the 1985 Decision
(`deductionShare`); the treatment of that part is cut off in the DB text. -/
def refund374 (y : Nat) (payments deductionShare : Cents) : Option Int :=
  (refundPct y).map fun r => scaled (payments - deductionShare) r

/-- Source: RAR 22/1985 [anexo] art. 374 (vigor 1900-01-01). The refund is paid "durante o mês seguinte àquele em que foi posto à disposição
da Comissão": the payment date falls in the calendar month after the month of availability. -/
def refundPaidInTime (madeAvailable payment : Date) : Prop :=
  payment.y * 12 + payment.m = madeAvailable.y * 12 + madeAvailable.m + 1

/-- The refund percentage never increases from one year to the next, never exceeds 100 %. -/
theorem refundPct_none (y : Nat) (h : ¬ (1986 ≤ y ∧ y ≤ 1991)) : refundPct y = none := by
  unfold refundPct
  have h1 : y ≠ 1986 := by omega
  have h2 : y ≠ 1987 := by omega
  have h3 : y ≠ 1988 := by omega
  have h4 : y ≠ 1989 := by omega
  have h5 : y ≠ 1990 := by omega
  have h6 : y ≠ 1991 := by omega
  simp [h1, h2, h3, h4, h5, h6]

theorem refundPct_antitone_bounded :
    (∀ y, ∀ a b, refundPct y = some a → refundPct (y + 1) = some b → b ≤ a) ∧
    (∀ y r, refundPct y = some r → 0 < r ∧ r ≤ 100000) := by
  constructor
  · intro y a b ha hb
    by_cases h : 1986 ≤ y ∧ y ≤ 1990
    · have : y = 1986 ∨ y = 1987 ∨ y = 1988 ∨ y = 1989 ∨ y = 1990 := by omega
      rcases this with rfl | rfl | rfl | rfl | rfl <;> simp [refundPct] at ha hb <;> subst ha <;> subst hb <;> decide
    · by_cases h' : y = 1991
      · subst h'; simp [refundPct] at hb
      · rw [refundPct_none y (by omega)] at ha; simp at ha
  · intro y r h
    by_cases hy : 1986 ≤ y ∧ y ≤ 1991
    · have : y = 1986 ∨ y = 1987 ∨ y = 1988 ∨ y = 1989 ∨ y = 1990 ∨ y = 1991 := by omega
      rcases this with rfl | rfl | rfl | rfl | rfl | rfl <;> simp [refundPct] at h <;> subst h <;> decide
    · rw [refundPct_none y hy] at h; simp at h

/-! ### Articles 376 and 377 -/

/-- Source: RAR 22/1985 [anexo] art. 376 (vigor 1900-01-01). Derogation of art. 60 of the ECSC Treaty: until 1992-12-31 Portuguese steel
undertakings may apply in the Azores and Madeira a CIF destination-port price equal to a parity price in force on the
Portuguese mainland (the DB text is cut off after "território continental da República"). -/
def steelCifDerogation (portugueseSteelUndertaking destinationAutonomousRegion : Bool) (day : Date)
    (cifPrice parityPrice : Cents) : Prop :=
  portugueseSteelUndertaking = true ∧ destinationAutonomousRegion = true ∧ day ≤ d 1992 12 31 ∧ cifPrice = parityPrice

/-- Source: RAR 22/1985 [anexo] art. 377 (vigor 1900-01-01). Until 1992-12-31 Portugal may derogate from art. 95 of the EEC Treaty as to the
special consumption tax on manufactured tobacco produced in the Azores and Madeira, on the conditions of annex XXXII
(`annexXXXIIConditionsMet`, a fact input). -/
def tobaccoTaxDerogation (producedInAutonomousRegion annexXXXIIConditionsMet : Bool) (day : Date) : Prop :=
  producedInAutonomousRegion = true ∧ annexXXXIIConditionsMet = true ∧ day ≤ d 1992 12 31

/-! ### Article 379 -/

/-- Source: RAR 22/1985 [anexo] art. 379 n.º 1 (vigor 1900-01-01). Last day on which a State may ask to be authorized safeguard measures: 1992-12-31, or
1995-12-31 for products and sectors with transitional derogatory measures of equivalent duration. -/
def safeguardRequestLimit (equivalentTransitionalDerogation : Bool) : Date :=
  if equivalentTransitionalDerogation then d 1995 12 31 else d 1992 12 31

/-- Source: RAR 22/1985 [anexo] art. 379 n.º 1 (vigor 1900-01-01). A request for authorization of safeguard measures is admissible on `day`. -/
def safeguardRequestInTime (equivalentTransitionalDerogation : Bool) (day : Date) : Prop :=
  day ≤ safeguardRequestLimit equivalentTransitionalDerogation

/-- Source: RAR 22/1985 [anexo] art. 379 n.º 4 (vigor 1900-01-01). Luxembourg labour market: the protective measures, once authorized,
may be applied only temporarily, until 1995-12-31 (the date bounds the application of the measures, not the request; rest of the
paragraph cut off in the DB text). -/
def luxembourgMeasuresInTime (day : Date) : Prop := day ≤ d 1995 12 31

/-- The Commission's deadlines of art. 379 n.º 2. -/
inductive CommissionCase
  | graveEconomicDifficulties   -- 5 dias úteis, request express and with the evaluation elements
  | agricultureFisheriesDisturbance   -- 24 horas
  deriving DecidableEq, Repr

/-- Number of working days in the half-open interval (receipt, decision]. -/
def workdaysBetween (isWorkday : Date → Bool) (receipt decision : Date) : Nat :=
  ((List.range (decision.toDays - receipt.toDays)).filter fun k => isWorkday (receipt.addDays (k + 1))).length

/-- Source: RAR 22/1985 [anexo] art. 379 n.º 2 (vigor 1900-01-01). Commission decided in time. Grave economic difficulties: at most 5 working days after
receipt of the express request with the evaluation elements (otherwise the period has not started). Agriculture and fisheries:
within 24 hours of receipt (`elapsedHours`). -/
def commissionInTime (c : CommissionCase) (isWorkday : Date → Bool) (expressRequestWithElements : Bool)
    (receipt decision : Date) (elapsedHours : Nat) : Prop :=
  match c with
  | .graveEconomicDifficulties =>
      expressRequestWithElements = true ∧ receipt.toDays ≤ decision.toDays ∧
        workdaysBetween isWorkday receipt decision ≤ 5
  | .agricultureFisheriesDisturbance => elapsedHours ≤ 24

/-- If every day is a working day, 5 working days are exactly 5 calendar days. -/
theorem fiveWorkdays_allDays (receipt decision : Date) (h : receipt.toDays ≤ decision.toDays) :
    workdaysBetween (fun _ => true) receipt decision ≤ 5 ↔ decision.toDays ≤ receipt.toDays + 5 := by
  have e : ((List.range (decision.toDays - receipt.toDays)).filter fun k => (fun _ : Date => true) (receipt.addDays (k + 1))) = List.range (decision.toDays - receipt.toDays) :=
    List.filter_eq_self.2 (by simp)
  simp only [workdaysBetween, e, List.length_range]
  omega

/-- With a Monday-to-Friday week, a request received on a Friday (1986-01-03) is still answered in time on Friday 1986-01-10,
7 calendar days later; the same request is late one working day after. -/
theorem fiveWorkdays_weekend_example :
    workdaysBetween (fun t => decide (t.weekday < 5)) ⟨1986, 1, 3⟩ ⟨1986, 1, 10⟩ = 5 ∧
    workdaysBetween (fun t => decide (t.weekday < 5)) ⟨1986, 1, 3⟩ ⟨1986, 1, 13⟩ = 6 := by decide

/-! ### Article 381 -/

/-- Source: RAR 22/1985 [anexo] art. 381 (vigor 1900-01-01). The Assembly meets at most one month after accession (`accession` is a parameter). -/
def assemblyMeetingInTime (accession meeting : Date) : Prop :=
  accession ≤ meeting ∧ meeting ≤ addMonths accession 1

/-! ### Article 394 -/

/-- Source: RAR 22/1985 [anexo] art. 394 n.º 1 e 2 (vigor 1900-01-01). The agricultural regulation (and the amendments the Act introduces) apply
only from 1986-03-01, except that the deferral does not apply to the adaptations of CAP acts made under art. 396 to fix the qualified
majority in management committees (n.º 2; `qualifiedMajorityAdaptation`). -/
def agriRulesApply (qualifiedMajorityAdaptation : Bool) (day : Date) : Prop :=
  qualifiedMajorityAdaptation = true ∨ d 1986 3 1 ≤ day

/-- Source: RAR 22/1985 [anexo] art. 394 n.º 3 (vigor 1900-01-01). Until 1986-02-28 trade with the new Member States follows the regime applied
before (the continuation of the sentence is cut off in the DB text). -/
def preAccessionTradeRegime (day : Date) : Prop := day ≤ d 1986 2 28

/-- The deferral of n.º 1 starts the day after the end of the n.º 3 regime, and (outside the n.º 2 adaptations) the two never overlap. -/
theorem deferral_no_gap :
    d 1986 3 1 = Date.addDays (d 1986 2 28) 1 ∧ ∀ t, ¬ (agriRulesApply false t ∧ preAccessionTradeRegime t) := by
  refine ⟨by decide +kernel, fun t => ?_⟩
  have : ∀ a b : Date, (a ≤ b) ↔ a.key ≤ b.key := fun _ _ => Iff.rfl
  simp only [agriRulesApply, preAccessionTradeRegime, this, d, Date.key]
  simp
  omega

/-! ### Articles 398 and 399 -/

/-- Source: RAR 22/1985 [anexo] art. 398 (vigor 1900-01-01). Notification to the Commission of agreements, decisions and practices that
accession brings under ECSC art. 65 is in time within 3 months after accession. -/
def notification398InTime (accession notification : Date) : Prop :=
  accession ≤ notification ∧ notification ≤ addMonths accession 3

/-- Source: RAR 22/1985 [anexo] art. 398 (vigor 1900-01-01). Strict reading: only the agreements notified in time stay provisionally in
force until the Commission decides. -/
def provisionallyInForce (accession notification : Date) (notified : Bool) (commissionHasDecided : Bool) : Prop :=
  notified = true ∧ notification398InTime accession notification ∧ commissionHasDecided = false

/-- Source: RAR 22/1985 [anexo] art. 398 (vigor 1900-01-01). Literal reading: any notified agreement stays, whenever notified. -/
def provisionallyInForceLiteral (notified : Bool) (commissionHasDecided : Bool) : Prop :=
  notified = true ∧ commissionHasDecided = false

/-- The strict reading implies the literal one; they differ for a late notification. -/
theorem strict_implies_literal (a n : Date) (nb cd : Bool) :
    provisionallyInForce a n nb cd → provisionallyInForceLiteral nb cd := fun h => ⟨h.1, h.2.2⟩

theorem readings_differ_when_late :
    provisionallyInForceLiteral true false ∧ ¬ provisionallyInForce ⟨1986, 1, 1⟩ ⟨1986, 5, 1⟩ true false := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro h
  have := h.2.1.2
  revert this; decide

/-- Source: RAR 22/1985 [anexo] art. 399 (vigor 1900-01-01). The Member States communicate to the Commission, within 3 months from `start`
(the starting point is cut off in the DB text), the provisions protecting populations and workers from ionizing radiation. -/
def radiationCommunicationInTime (start communication : Date) : Prop :=
  start ≤ communication ∧ communication ≤ addMonths start 3

end Law.Acts.RAR_22_1985.P008
