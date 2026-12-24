import Law.Common
import Law.IRS.Incidencia
import Law.Fiscal.CPPT

/-!
# CIRS (Lei 82-E/2014, annex): off-market securities, remedies, 1 % designation

## Articles formalized
* 138: declaration of securities operations made without the entities of arts. 123 and 124 (n.º 1),
  bar on payment and joint liability (n.º 2), proof needed for the other rights (n.º 3).
* 140: prior reclamação graciosa for an error in the return (n.º 2), start of the substituído's
  periods for undue withholding (n.º 3). N.ºs 4 and 5 are revoked.
* 152: 1 % quota (n.º 1), publication of the list (n.º 3), assessment note (n.º 4), transfer date
  (n.º 5), no cumulation (n.º 6).

## Modelling choices and readings
* The statutory filing dates of the return come from `Law.IRS.Incidencia` (`filingStart`,
  `filingEnd`, `filingExtended`), and the length and counting of the periods of reclamação
  (120 days; 2 years for a final withholding, CPPT art. 132.º) and impugnação (3 months) from
  `Law.Fiscal.CPPT`. There the
  end of the reclamação passes from a weekend or public holiday to the next working day
  (`shiftService`). The impugnação is an act in court, and its end also passes from the judicial
  holidays (`shiftCourt`).
* Periods follow the Civil Code rule: the day of the event is not counted.
* Art. 138 n.º 1: the 30 calendar days also follow the Civil Code (arts. 279.º and 296.º), so a term
  ending on a closed day moves to the next working day. Saturdays are treated as closed days, as in
  CPPT art. 20.º n.º 1; Civil Code art. 279.º e) itself names only Sundays and holidays.
* Art. 138 n.º 2, "quando esta se mostre devida": main reading, the declaration is due as soon as
  n.º 1 imposes it (`mayPay`). Alternative: only once the filing term is over (`mayPayAfterTerm`).
  `mayPay_readings_differ_iff` gives the exact cases where they part.
* Art. 140 n.º 3, "a impossibilidade de ser efetuada a correção (…) ou de o respetivo montante ser
  levado em conta": main reading, either impossibility is enough (`specialStart`). Alternative: both
  routes must be closed (`specialStartBoth`). `specialStart_readings_differ_iff` gives the exact
  cases, and `either_reading_not_after_return` a consequence that speaks for the alternative.
* Art. 152: amounts are exact, in 10⁻⁵ cent (`Law.scaled`); the text has no rounding rule.

## Observations (none is claimed as an error in the law)
* `intermediated_holder_needs_proof_only_for_other_rights`: a buyer through a bank needs no proof to
  be paid dividends (n.º 2), but does to exercise any other right (n.º 3).
* `late_return_closes_reclamacao`: the two years of art. 140 n.º 2 run from the legal term, so they
  can be over before a very late return is even filed.
* `lei16_lei35_not_barred_by_152`: art. 152 n.º 6 does not itself stop a taxpayer from combining the
  other two designations; Lei 35/98 art. 14.º n.º 14 does (`at_most_one_designation`).
* Art. 152 n.º 5 fixes no transfer date for returns filed out of time (`transferDeadline` is `none`).

## Findings
None.

## Left out
* 138 n.ºs 2–3: the reservation of the RGIT penalties (in `Law.Fiscal.RGIT`) and the power of the
  Ministério Público to seek an inhibition of the rights, which is discretionary.
* 140 n.º 1: general reference to the remedies of the LGT and the CPPT.
* 152 n.º 2: entry of the sums under their own heading of the State Budget.
-/

namespace Law.Acts.Lei_82_E_2014.P003
open Law Law.Date

/-! ## Art. 138: securities operations without a reporting intermediary -/

/-- An acquisition or disposal of shares or other securities. `intervention` says whether it was
made with the intervention of an entity of art. 123.º or 124.º (notaries and similar; banks). -/
structure Operation where
  date : Date
  intervention : Bool

/-- The two parties on whom n.º 1 places the duty, each for its own side of the operation. -/
inductive Party | alienante | adquirente
  deriving DecidableEq, Repr

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 1 (vigor 1900-01-01). Seller and buyer alike must file the official declaration when the operation had no intervention of the entities of arts. 123.º and 124.º. -/
def declarationRequired (_ : Party) (op : Operation) : Bool := !op.intervention

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 1 (vigor 1900-01-01). Last day (as a day number) to
file: «nos 30 dias subsequentes à realização das operações», passed from a weekend or public
holiday to the next working day. -/
def declarationLastDay (op : Operation) : Nat := Law.Fiscal.CPPT.shiftService (toDays op.date + 30)

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 1 (vigor 1900-01-01). The party's duty is met on `filed` (`none` = not filed): no declaration is required, or it was filed after the operation (the same day included) and by the last day. -/
def declarationDutyMet (p : Party) (op : Operation) (filed : Option Date) : Bool :=
  !declarationRequired p op ||
    match filed with
    | none => false
    | some d => decide (toDays op.date ≤ toDays d) && decide (toDays d ≤ declarationLastDay op)

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 2 (vigor 1900-01-01). The entity paying or making available income or gains from the securities may do so only on proof that the holder's declaration was filed, "quando esta se mostre devida"; here, whenever n.º 1 requires it. -/
def mayPay (p : Party) (op : Operation) (proofOfDeclaration : Bool) : Bool :=
  !declarationRequired p op || proofOfDeclaration

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 2 (vigor 1900-01-01). Alternative reading: the declaration "se mostra devida" only once its filing term is over, so payment up to the last day of the term needs no proof. -/
def mayPayAfterTerm (p : Party) (op : Operation) (proofOfDeclaration : Bool) (payDay : Date) : Bool :=
  !(declarationRequired p op && decide (declarationLastDay op < toDays payDay)) || proofOfDeclaration

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 2 (vigor 1900-01-01). Amount for which an entity that paid is jointly and severally liable: the holder's tax left unassessed because of the breach (`unassessedTax`), if it paid when it could not. -/
def payerJointLiability (p : Party) (op : Operation) (proofOfDeclaration : Bool)
    (unassessedTax : Cents) : Cents :=
  if mayPay p op proofOfDeclaration then 0 else unassessedTax

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 3 (vigor 1900-01-01). To exercise any right other than those of n.º 2, directly or through a financial institution, the acquirer must prove either that the declaration was filed or that the acquisition had the intervention of the entities of arts. 123.º and 124.º. -/
def mayExerciseOtherRights (proofOfDeclaration proofOfIntervention : Bool) : Bool :=
  proofOfDeclaration || proofOfIntervention

/-- Those who answer for the duty of proof of n.º 3. -/
inductive ProofBearer | titular | entidade
  deriving DecidableEq, Repr

/-- Source: Lei 82-E/2014 [anexo] art. 138 n.º 3 (vigor 1900-01-01). When another right is exercised without either proof, both the holder and the entity before which it is exercised are responsible. -/
def responsibleForMissingProof (proofOfDeclaration proofOfIntervention : Bool) : List ProofBearer :=
  if mayExerciseOtherRights proofOfDeclaration proofOfIntervention then []
  else [.titular, .entidade]

/-- The two readings of "quando esta se mostre devida" differ exactly for a payment made by the last
day of the filing term, on securities acquired without an intermediary, with no proof of the declaration: barred
under the main reading, allowed under the alternative. -/
theorem mayPay_readings_differ_iff (p : Party) (op : Operation) (proof : Bool) (payDay : Date) :
    mayPay p op proof ≠ mayPayAfterTerm p op proof payDay ↔
      op.intervention = false ∧ proof = false ∧ toDays payDay ≤ declarationLastDay op := by
  cases h : op.intervention <;> cases proof <;>
    simp [mayPay, mayPayAfterTerm, declarationRequired, h]

/-- A holder who bought through a bank and shows nothing can be paid income (n.º 2) but cannot
exercise any other right (n.º 3): n.º 3 asks for proof even where no declaration was ever due. -/
theorem intermediated_holder_needs_proof_only_for_other_rights (p : Party) (op : Operation)
    (h : op.intervention = true) :
    mayPay p op false = true ∧ mayExerciseOtherRights false false = false := by
  simp [mayPay, declarationRequired, mayExerciseOtherRights, h]

/-! ## Art. 140: remedies -/

/-- Source: Lei 82-E/2014 [anexo] art. 140 n.º 2 (vigor 1900-01-01). Last day (as a day
number) of the prior reclamação graciosa for an error in the return: «dois anos a contar do termo do
prazo legal para a entrega da declaração», whenever the return was really filed. `legalEnd` is that
term; the last day passes from a weekend or public holiday to the next working day. -/
def errorReclamacaoLastDay (legalEnd : Date) : Nat :=
  Law.Fiscal.CPPT.shiftService (toDays (Law.Fiscal.CPPT.addMonths legalEnd 24))

/-- Source: Lei 82-E/2014 [anexo] art. 140 n.º 2 (vigor 1900-01-01). Whether the requirement of a prior reclamação is met for an impugnação lodged on `impugnacao`: with an error in the return, a reclamação must have been filed before it and in time; without one, n.º 2 asks for nothing. The impugnação's own period is a separate requirement. -/
def priorReclamacaoMet (errorInReturn : Bool) (legalEnd : Date) (reclamacao : Option Date)
    (impugnacao : Date) : Bool :=
  !errorInReturn ||
    match reclamacao with
    | none => false
    | some r => decide (toDays r ≤ errorReclamacaoLastDay legalEnd) &&
        decide (toDays r ≤ toDays impugnacao)

/-- For income of year `y`, the two years end (before they pass from a closed day) on 30 June of `y
+ 3`, or
on 31 December of `y + 3` when art. 60.º n.º 3 extended the filing term (foreign-source income). -/
theorem error_reclamacao_calendar (y : Nat) :
    errorReclamacaoLastDay (Law.IRS.Incidencia.filingEnd (y + 1)) =
      Law.Fiscal.CPPT.shiftService (toDays ⟨y + 3, 6, 30⟩) ∧
    errorReclamacaoLastDay (Law.IRS.Incidencia.filingExtended (y + 1)) =
      Law.Fiscal.CPPT.shiftService (toDays ⟨y + 3, 12, 31⟩) := by
  simp [errorReclamacaoLastDay, Law.Fiscal.CPPT.addMonths, Law.IRS.Incidencia.filingEnd,
    Law.IRS.Incidencia.filingExtended, daysInMonth]

/-- If the return is filed after the two years are over, no reclamação filed from then on opens the
way to an impugnação based on an error in that return. -/
theorem late_return_closes_reclamacao (legalEnd returnFiled r impugnacao : Date)
    (hlate : errorReclamacaoLastDay legalEnd < toDays returnFiled)
    (hr : toDays returnFiled ≤ toDays r) :
    priorReclamacaoMet true legalEnd (some r) impugnacao = false := by
  simp only [priorReclamacaoMet, Bool.not_true, Bool.false_or, Bool.and_eq_false_iff,
    decide_eq_false_iff_not]
  left; omega

/-- Facts of n.º 3: an amount withheld wholly or partly unduly, and whether each of the two ways of
putting it right is still possible. -/
structure Withholding where
  /-- "o ano (…) a que a retenção disser respeito" -/
  year : Nat
  /-- "importâncias total ou parcialmente indevidas" -/
  undue : Bool
  /-- the correction by the withholding entity (n.º 4 of art. 98.º) can still be made -/
  correctionPossible : Bool
  /-- the amount can be taken into account in the final assessment of the tax -/
  creditPossible : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 140 n.º 3 (vigor 1900-01-01). Condition of the special start, main reading: undue withholding and at least one of the two ways of putting it right is impossible. -/
def specialStart (w : Withholding) : Bool := w.undue && (!w.correctionPossible || !w.creditPossible)

/-- Source: Lei 82-E/2014 [anexo] art. 140 n.º 3 (vigor 1900-01-01). Condition of the special start, alternative reading: undue withholding and neither way of putting it right is possible. -/
def specialStartBoth (w : Withholding) : Bool :=
  w.undue && (!w.correctionPossible && !w.creditPossible)

/-- Source: Lei 82-E/2014 [anexo] art. 140 n.º 3 (vigor 1900-01-01). Date from which the periods of the substituído are counted: 20 January of the year after the one the withholding concerns if the condition (`special`, under either reading) holds, otherwise the date given by the general rules. -/
def substituidoStart (special : Bool) (w : Withholding) (generalStart : Date) : Date :=
  if special then ⟨w.year + 1, 1, 20⟩ else generalStart

/-- Source: Lei 82-E/2014 [anexo] art. 140 n.º 3 (vigor 1900-01-01). Last day of the substituído's reclamação, counted from that start. Art. 140.º gives no length; the CPPT does: two years for a final withholding (`final`, art. 132.º n.ºs 3 and 4), 120 days (art. 70.º n.º 1) when the withholding is a mere payment on account. -/
def substituidoReclamacaoLastDay (special final : Bool) (w : Withholding) (generalStart : Date) : Nat :=
  let start := substituidoStart special w generalStart
  if final then Law.Fiscal.CPPT.shiftService (toDays (Law.Fiscal.CPPT.addMonths start 24))
  else Law.Fiscal.CPPT.rgEnd start

/-- Source: Lei 82-E/2014 [anexo] art. 140 n.º 3 (vigor 1900-01-01). Last day of the substituído's impugnação, with the general period of three months (CPPT, art. 102.º n.º 1) counted from that start (`none` = no limit, when the ground is nullity). It covers a direct impugnação, not one that follows the denial of a reclamação. -/
def substituidoImpugnacaoLastDay (special : Bool) (w : Withholding) (generalStart : Date)
    (nullity : Bool) : Option Nat :=
  Law.Fiscal.CPPT.impugnacaoEnd (substituidoStart special w generalStart) nullity

/-- The two readings of n.º 3 differ exactly when the withholding is undue and one, but only one, of
the two ways of putting it right is still possible. -/
theorem specialStart_readings_differ_iff (w : Withholding) :
    specialStart w ≠ specialStartBoth w ↔
      w.undue = true ∧ w.correctionPossible ≠ w.creditPossible := by
  obtain ⟨y, a, b, c⟩ := w
  cases a <;> cases b <;> cases c <;> simp [specialStart, specialStartBoth]

/-- Under the main reading, an undue withholding on account of the tax that the payer can no longer
correct but that the final assessment can still absorb starts the periods on 20 January. The
impugnação then ends before 30 June, the last day to file the return on which that assessment is
based, and the reclamação no later than that day, passed in the same way. -/
theorem either_reading_not_after_return (w : Withholding) (g : Date)
    (hu : w.undue = true) (hc : w.correctionPossible = false) :
    substituidoReclamacaoLastDay (specialStart w) false w g ≤
        Law.Fiscal.CPPT.shiftService (toDays (Law.IRS.Incidencia.filingEnd (w.year + 1))) ∧
    ∃ n, substituidoImpugnacaoLastDay (specialStart w) w g false = some n ∧
      n < toDays (Law.IRS.Incidencia.filingEnd (w.year + 1)) := by
  have hs : specialStart w = true := by simp [specialStart, hu, hc]
  have h2 := Law.Fiscal.CPPT.shiftCourt_le (toDays ⟨w.year + 1, 4, 20⟩)
  have ha : Law.Fiscal.CPPT.addMonths ⟨w.year + 1, 1, 20⟩ 3 = ⟨w.year + 1, 4, 20⟩ := by
    simp [Law.Fiscal.CPPT.addMonths, daysInMonth]
  refine ⟨?_, _, rfl, ?_⟩
  · simp only [substituidoReclamacaoLastDay, substituidoStart, hs, if_true, Law.Fiscal.CPPT.rgEnd,
      Bool.false_eq_true, if_false]
    apply Law.Fiscal.CPPT.shiftService_mono
    simp [toDays, Law.IRS.Incidencia.filingEnd]
    omega
  · simp only [substituidoStart, hs, if_true, ha]
    simp [toDays, Law.IRS.Incidencia.filingEnd] at h2 ⊢
    omega

/-! ## Art. 152: designation of 1 % of the tax -/

/-- A possible beneficiary of art. 152.º. -/
structure Entity where
  /-- "pessoa coletiva de utilidade pública" -/
  publicUtility : Bool
  cultural : Bool
  youth : Bool
  sport : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 152 n.º 1 (vigor 2024-11-15). The beneficiary must be a legal person of public utility with activities of a cultural, youth or sporting nature and interest. -/
def eligibleEntity (e : Entity) : Bool := e.publicUtility && (e.cultural || e.youth || e.sport)

/-- The designations a taxpayer makes in one return. -/
structure Designations where
  /-- cultural, youth or sporting entity, art. 152.º CIRS -/
  cirs152 : Bool
  /-- Lei n.º 16/2001 (churches, religious communities, welfare bodies) -/
  lei16_2001 : Bool
  /-- Lei n.º 35/98 (environmental bodies) -/
  lei35_98 : Bool

/-- Source: Lei 82-E/2014 [anexo] art. 152 n.º 6 (vigor 2024-11-15). The designation of art. 152.º cannot be combined with that of Lei n.º 16/2001 nor with that of Lei n.º 35/98. -/
def cumulationAllowed152 (c : Designations) : Bool :=
  !(c.cirs152 && (c.lei16_2001 || c.lei35_98))

/-- Source: Lei 82-E/2014 [anexo] art. 152 n.º 1, n.º 6 (vigor 2024-11-15). Amount validly designated, exact, in 10⁻⁵ cent: 1 % of the IRS assessed on the annual return, if the return indicates an eligible entity and no incompatible designation. The text does not say what follows from an incompatible one; here it yields no valid art. 152.º designation. -/
def quota152 (assessedTax : Cents) (e : Entity) (c : Designations) : Int :=
  if c.cirs152 && eligibleEntity e && cumulationAllowed152 c then scaled assessedTax 1000 else 0

/-- Source: Lei 82-E/2014 [anexo] art. 152 n.º 3 (vigor 2024-11-15). The Tax Authority must publish the list of eligible entities by the first day of the filing period of art. 60.º in year `y` (1 April). -/
def listPublishedInTime (published : Date) (y : Nat) : Bool :=
  decide (published ≤ Law.IRS.Incidencia.filingStart y)

/-- Source: Lei 82-E/2014 [anexo] art. 152 n.º 4 (vigor 2024-11-15). The assessment note must identify the beneficiary and state the amount designated under n.º 1 (`none` = not stated). -/
def noteComplies (identifiesBeneficiary : Bool) (statedAmount : Option Int) (designated : Int) : Bool :=
  identifiesBeneficiary && statedAmount == some designated

/-- Source: Lei 82-E/2014 [anexo] art. 152 n.º 5 (vigor 2024-11-15). Last day to transfer the sum to the beneficiary: 31 March of the year after the return was filed, for returns filed by the legal term `legalEnd`; for later returns n.º 5 fixes no date (`none`). -/
def transferDeadline (filed legalEnd : Date) : Option Date :=
  if filed ≤ legalEnd then some ⟨filed.y + 1, 3, 31⟩ else none

/-- The rule of Lei n.º 35/98, art. 14.º n.º 14: its designation is an alternative to that of Lei
n.º 16/2001. Restated here only to complete the picture. -/
def cumulationAllowedLei35 (c : Designations) : Bool := !(c.lei35_98 && c.lei16_2001)

/-- Number of designations made; each is worth 1 % of the tax under its own statute. -/
def designationCount (c : Designations) : Nat :=
  c.cirs152.toNat + c.lei16_2001.toNat + c.lei35_98.toNat

/-- Art. 152.º n.º 6 alone leaves open the combination of the other two designations (2 %). -/
theorem lei16_lei35_not_barred_by_152 (c : Designations) :
    (cumulationAllowed152 c = true ∧ 2 ≤ designationCount c) ↔
      c.cirs152 = false ∧ c.lei16_2001 = true ∧ c.lei35_98 = true := by
  obtain ⟨a, b, d⟩ := c
  cases a <;> cases b <;> cases d <;> simp [cumulationAllowed152, designationCount]

/-- Both rules hold exactly when at most one designation is made, so a taxpayer never gives away
more than 1 % of the tax in all. -/
theorem at_most_one_designation (c : Designations) :
    (cumulationAllowed152 c = true ∧ cumulationAllowedLei35 c = true) ↔ designationCount c ≤ 1 := by
  obtain ⟨a, b, d⟩ := c
  cases a <;> cases b <;> cases d <;>
    simp [cumulationAllowed152, cumulationAllowedLei35, designationCount]

/-- A return filed on the last day of the extended term (31 December, art. 60.º n.º 3) keeps the
same transfer date as one filed on 1 April: 90 days after filing, or 91 across a 29 February. -/
theorem extended_return_transfer (y : Nat) :
    transferDeadline (Law.IRS.Incidencia.filingExtended y) (Law.IRS.Incidencia.filingExtended y) =
      transferDeadline (Law.IRS.Incidencia.filingStart y) (Law.IRS.Incidencia.filingEnd y) ∧
    toDays ⟨y + 1, 3, 31⟩ = toDays (Law.IRS.Incidencia.filingExtended y) +
      (if isLeap (y + 1) then 91 else 90) := by
  constructor
  · have h1 : Law.IRS.Incidencia.filingExtended y ≤ Law.IRS.Incidencia.filingExtended y :=
      Nat.le_refl _
    have h2 : Law.IRS.Incidencia.filingStart y ≤ Law.IRS.Incidencia.filingEnd y := by
      show Date.key _ ≤ Date.key _
      simp [Date.key, Law.IRS.Incidencia.filingStart, Law.IRS.Incidencia.filingEnd]
    simp [transferDeadline, h1, h2]
    simp [Law.IRS.Incidencia.filingExtended, Law.IRS.Incidencia.filingStart]
  · have s := Law.Fiscal.CPPT.leap_step y
    simp only [Law.IRS.Incidencia.filingExtended, Law.Fiscal.CPPT.toDays_eq]
    cases h : isLeap (y + 1) <;> simp [h] at s ⊢ <;> omega

end Law.Acts.Lei_82_E_2014.P003
