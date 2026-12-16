import Law.Common

/-!
# DL n.º 72-A/2010 (execution of the 2010 State Budget), batch 014

## Formalized (ctx `decreto`)
* 68: IGFSS short-term credit lines for ESF-cofinanced training: ceiling of 260 000 000 €, repayment by the end of the
  budget year; the general authorization of n.º 1 and the reference to LEO art. 47 n.º 2 / 48 n.º 2 are inputs.
* 69: direct award ("ajuste directo") of medical services up to the EU thresholds (a parameter) during the year;
  excess medical acts deemed lawfully awarded when the contract value is below 12 500 €; extension of n.º 4 to the other
  technicians, subject to prior ministerial authorization.
* 75: quarterly reporting deadline of the municipalities (day 30 of the month after the end of the quarter).
* 76: DGAL calendar for the 2010 debt figures (31 May 2010, 15 June 2010, 30 days after entry into force).
* 77: default municipal IRS participation of 5 % when there is no deliberation or communication.
* 80: retroactive effect (1 January 2010) and 30-day transfer deadline.

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Dates are `Law.Date`; "no prazo de 30 dias" is counted in
  calendar days with `Date.addDays` (the decree gives no counting rule).
* The budget year is 2010 (art. 93: effects from 1 January 2010; art. 76 n.º 4 "limites de endividamento para 2010").
* Entry into force: art. 94 ("no dia seguinte ao da sua publicação"); publication date 2010-06-18 is the DR date shown
  in the DB header of the act.
* 68 n.º 2 "até ao montante máximo" is an inclusive ceiling; read per credit line stock (the total contracted).
* 69 n.º 1 "até aos limiares comunitários" is inclusive; the thresholds are a parameter. 69 n.º 2 "inferior" is strict.
* 75 n.º 2 a) only points to art. 50 of Lei 2/2007 (no deadline of its own); n.º 4 is organisational.
* 68 n.º 4-5 (use of DGTF services, preferentially for active operations) are organisational and not encoded.

## Notes (not findings)
* `art76_prazos_anteriores_a_vigencia`: the deadlines of art. 76 n.º 1 (31 May 2010) and n.º 2 (15 June 2010) fall
  before the decree entered into force (19 June 2010). Art. 93 gives the decree effect from 1 January 2010, so the
  provision reads as covering acts already done; it is not counted as a finding.
* `art76_n4_depois_de_n2`: the 2010 limits of n.º 4 are due only after the 15 June communication of n.º 2.
* `art75_prazo_valido`: day 30 exists in every month that follows a quarter (January, April, July, October).

## Findings
None.

## Left out
The content of LEO arts. 47 and 48, of Lei 2/2007 arts. 5, 20, 37, 39 and 50, and of art. 6.º-A of the Estatuto da
Aposentação; the methodology of the DGO/DGAL.
-/

namespace Law.Acts.DL_72_A_2010.P014

open Law

/-! ## Calendar of the decree -/

/-- Source: DL 72-A/2010 [decreto] art. 93 (vigor 1900-01-01). Budget year executed by the decree (effects from 1 Jan 2010). -/
def budgetYear : Nat := 2010

/-- Source: DL 72-A/2010 [decreto] art. 94 (vigor 1900-01-01). Entry into force: the day after publication (DR 2010-06-18). -/
def entryIntoForce : Date := Date.addDays ⟨2010, 6, 18⟩ 1

example : entryIntoForce = ⟨2010, 6, 19⟩ := by decide

/-! ## Article 68 -/

/-- Source: DL 72-A/2010 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Ceiling of the IGFSS credit lines for ESF-cofinanced training: 260 000 000 €. -/
def creditLineCeiling : Cents := 26000000000

/-- Source: DL 72-A/2010 [decreto] art. 68 n.º 3 (vigor 1900-01-01). Last day for repaying the credit lines: end of the budget year. -/
def creditLineRepaymentDeadline : Date := ⟨budgetYear, 12, 31⟩

/-- A short-term credit line contracted by IGFSS under art. 68 n.º 2. -/
structure CreditLine where
  /-- total amount contracted, in cents -/
  amount : Cents
  /-- date on which the line is fully repaid -/
  repaidOn : Date
  /-- finances intercalary funding of ESF-cofinanced vocational training -/
  forEsfTraining : Bool
  /-- the regime of LEO art. 47 n.º 2 was complied with (outside the batch) -/
  leo47Complied : Bool

/-- Source: DL 72-A/2010 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Credit line within the ceiling and subject to LEO art. 47 n.º 2. -/
def creditLineContractable (c : CreditLine) : Bool :=
  c.forEsfTraining && c.leo47Complied && decide (c.amount ≤ creditLineCeiling)

/-- Source: DL 72-A/2010 [decreto] art. 68 n.º 3 (vigor 1900-01-01). Credit line lawful overall: contractable and repaid by 31 December. -/
def creditLineLawful (c : CreditLine) : Bool :=
  creditLineContractable c && decide (c.repaidOn ≤ creditLineRepaymentDeadline)

/-- Source: DL 72-A/2010 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Other banking operations (investments, deposits, short-term loans) are authorised when needed to execute the Budget, under LEO art. 48 n.º 2. -/
def bankingOperationAuthorised (neededForBudget leo48Complied : Bool) : Bool :=
  neededForBudget && leo48Complied

/-- A line that is still open in the next year is unlawful, whatever its amount. -/
theorem creditLine_rolled_over_unlawful (c : CreditLine) (h : c.repaidOn.y > budgetYear) :
    creditLineLawful c = false := by
  have hk : ¬ c.repaidOn ≤ creditLineRepaymentDeadline := by
    show ¬ c.repaidOn.key ≤ (Date.mk budgetYear 12 31).key
    unfold Date.key; simp only [budgetYear] at *; omega
  unfold creditLineLawful
  simp [hk]

/-- One cent above the ceiling is never contractable. -/
theorem creditLine_above_ceiling (c : CreditLine) (h : c.amount > creditLineCeiling) :
    creditLineContractable c = false := by
  unfold creditLineContractable
  have : ¬ c.amount ≤ creditLineCeiling := Int.not_le.mpr h
  simp [this]

/-! ## Article 69 -/

/-- Source: DL 72-A/2010 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Direct award of medical services for the incapacity systems, in the budget year, up to the EU thresholds (inclusive). -/
def medicalDirectAwardAllowed (euThreshold value : Cents) (year : Nat)
    (forIncapacityVerification : Bool) : Bool :=
  forIncapacityVerification && year == budgetYear && decide (value ≤ euThreshold)

/-- Source: DL 72-A/2010 [decreto] art. 69 n.º 2 (vigor 1900-01-01). Ceiling (exclusive) of the contract value for excess medical acts to be deemed lawfully awarded: 12 500 €. -/
def excessActsCeiling : Cents := 1250000

/-- Source: DL 72-A/2010 [decreto] art. 69 n.º 2 (vigor 1900-01-01). Expenditure on acts beyond those the expert committed to is deemed lawfully awarded iff the contract value is below 12 500 €. -/
def excessActsDeemedAwarded (expertCurrentlyContracted : Bool) (actsPerformed actsCommitted : Nat)
    (contractValue : Cents) : Bool :=
  expertCurrentlyContracted && decide (actsPerformed > actsCommitted) &&
    decide (contractValue < excessActsCeiling)

/-- Source: DL 72-A/2010 [decreto] art. 69 n.º 4 (vigor 1900-01-01). The regime extends to the other technicians of the special-education teams only with prior authorization of the finance and public-administration ministers. -/
def extendsToOtherTechnicians (specialEducationTeam priorMinisterialAuthorization : Bool) : Bool :=
  specialEducationTeam && priorMinisterialAuthorization

/-- Cliff: at exactly 12 500 € the excess acts are not deemed awarded. -/
theorem excessActs_cliff (n k : Nat) (h : n > k) :
    excessActsDeemedAwarded true n k (excessActsCeiling - 1) = true ∧
    excessActsDeemedAwarded true n k excessActsCeiling = false := by
  unfold excessActsDeemedAwarded excessActsCeiling
  simp [h]

/-- Direct award under n.º 1 is limited to the budget year. -/
theorem medicalDirectAward_only_budgetYear (t v : Cents) (y : Nat) (b : Bool) (h : y ≠ budgetYear) :
    medicalDirectAwardAllowed t v y b = false := by
  unfold medicalDirectAwardAllowed
  simp [h]

/-! ## Article 75 -/

/-- Source: DL 72-A/2010 [decreto] art. 75 n.º 1 (vigor 1900-01-01). Deadline for the quarterly information (DGO and DGAL, n.º 1, 2 b) and 3): day 30 of the month after the end of quarter `q` (1-4) of year `y`. -/
def quarterlyReportDeadline (y q : Nat) : Date :=
  if q ≥ 4 then ⟨y + 1, 1, 30⟩ else ⟨y, 3 * q + 1, 30⟩

/-- The deadline is a real calendar date for every quarter. -/
theorem art75_prazo_valido (y q : Nat) (hq : 1 ≤ q) (hq' : q ≤ 4) :
    (quarterlyReportDeadline y q).valid = true := by
  unfold quarterlyReportDeadline
  have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> simp [Date.valid, Date.daysInMonth]

/-- The deadline falls strictly after the last day of the quarter. -/
theorem art75_prazo_apos_trimestre (y q : Nat) (hq : 1 ≤ q) (hq' : q ≤ 4) :
    (⟨y, 3 * q, 31⟩ : Date) < quarterlyReportDeadline y q := by
  unfold quarterlyReportDeadline
  show Date.key _ < Date.key _
  split <;> simp [Date.key] <;> omega

/-! ## Article 76 -/

/-- Source: DL 72-A/2010 [decreto] art. 76 n.º 1 (vigor 1900-01-01). DGAL computes net debt and short/medium/long-term debt from information supplied by 31 May 2010. -/
def debtInfoDeadline : Date := ⟨2010, 5, 31⟩

/-- Source: DL 72-A/2010 [decreto] art. 76 n.º 2 (vigor 1900-01-01). DGAL communicates the amounts, with calculations, to each municipality and to DGO by 15 June 2010. -/
def debtCommunicationDeadline : Date := ⟨2010, 6, 15⟩

/-- Source: DL 72-A/2010 [decreto] art. 76 n.º 4 (vigor 1900-01-01). DGAL communicates the 2010 debt limits within 30 days of entry into force. -/
def debtLimitsDeadline : Date := Date.addDays entryIntoForce 30

/-- Source: DL 72-A/2010 [decreto] art. 76 n.º 3 (vigor 1900-01-01). The overrun of the limits (Lei 2/2007 arts. 37 and 39) and the reductions of its art. 5 n.º 4 are determined only on the information communicated under n.º 2. -/
def overrunBasisLawful (basedOnN2Communication : Bool) : Bool := basedOnN2Communication

example : debtLimitsDeadline = ⟨2010, 7, 19⟩ := by decide +kernel

/-- Both dated deadlines of n.º 1 and n.º 2 had passed when the decree entered into force. -/
theorem art76_prazos_anteriores_a_vigencia :
    debtInfoDeadline < entryIntoForce ∧ debtCommunicationDeadline < entryIntoForce := by decide +kernel

/-- The limits of n.º 4 come after the debt amounts of n.º 2. -/
theorem art76_n4_depois_de_n2 : debtCommunicationDeadline < debtLimitsDeadline := by decide +kernel

/-! ## Article 77 -/

/-- Source: DL 72-A/2010 [decreto] art. 77 (vigor 1900-01-01). Default municipal IRS participation: 5 %. -/
def defaultIrsParticipation : Rate := 5000

/-- Source: DL 72-A/2010 [decreto] art. 77 (vigor 1900-01-01). Participation rate: the rate deliberated and duly communicated, or 5 % without deliberation or communication. -/
def irsParticipation (deliberatedAndCommunicated : Option Rate) : Rate :=
  deliberatedAndCommunicated.getD defaultIrsParticipation

/-- A municipality that deliberates a rate below 5 % gets less than one that stays silent. -/
theorem silence_beats_lower_deliberation (r : Rate) (h : r < defaultIrsParticipation) :
    irsParticipation (some r) < irsParticipation none := by
  simp [irsParticipation]; exact h

/-! ## Article 80 -/

/-- Source: DL 72-A/2010 [decreto] art. 80 n.º 1 (vigor 1900-01-01). The amendment to art. 6.º-A of the Estatuto da Aposentação (Lei 3-B/2010 art. 29) takes effect on 1 January 2010. -/
def cgaAmendmentEffectiveFrom : Date := ⟨2010, 1, 1⟩

/-- Source: DL 72-A/2010 [decreto] art. 80 n.º 2 (vigor 1900-01-01). Last day for the resulting transfers: 30 days from entry into force. -/
def cgaTransferDeadline : Date := Date.addDays entryIntoForce 30

/-- Source: DL 72-A/2010 [decreto] art. 80 n.º 2 (vigor 1900-01-01). A transfer is timely iff made by the deadline. -/
def cgaTransferTimely (paidOn : Date) : Bool := decide (paidOn ≤ cgaTransferDeadline)

/-- The transfer obligation covers the period from 1 January 2010 and the deadline falls in the same year. -/
theorem cga_deadline_same_year :
    cgaAmendmentEffectiveFrom < cgaTransferDeadline ∧ cgaTransferDeadline.y = budgetYear := by decide +kernel

end Law.Acts.DL_72_A_2010.P014
