import Law.Common
import Law.Prazos.Auxiliares

/-!
# Miscellaneous acts, batch 1854

Articles from DL 255/2009, DL 137/2010, DL 56/2012, DL 14-C/2020, DL 34/2021 (IMA, injunção em matéria de
arrendamento), DL 57-C/2022 (2022 extraordinary price support), DL 54/2025, Lei 20/2008 (corruption in
international trade and in the private sector) and Lei 22/2012.

## Articles formalized
* DL 255/2009 art. 21: entry into force the day after publication (2009-09-24), art. 6 ninety days after it.
* DL 137/2010 art. 7: CGA contributions 8 % (aposentação) and 3 % (sobrevivência);
  art. 8: temporal application of the art. 6 regime, 10-day option window from 2011-01-01, default suspension
  of the pension (n.º 5) and the employer's duty to inform CGA (n.º 4).
* DL 56/2012 art. 13: n.º 3 confirmation of a preventive suspension/closure within 15 days on pain of caducidade.
* DL 14-C/2020 arts. 2, 3, 6, 6-B, 6-C: eligibility for COVID compensation, the PART exemption for payments up to
  2023-12-31, the 2019 PART balances, all reporting / refund / validation deadlines, and the 2023-12-31 sunset.
* DL 34/2021 decreto art. 6 (60-day regulation deadline) and anexo arts. 4 (n.os 9-11), 5, 6, 9, 13, 19.
* DL 57-C/2022 art. 2 (125 € / 50 € support and its eligibility), art. 4 (50 % pension complement with the
  12 × IAS exclusion), art. 4-A (banking-sector pensioners: 50 % minus 125 €).
* DL 54/2025 art. 11 n.º 2: 20-day deadline for notifying / publishing the nominative list.
* Lei 20/2008 arts. 7, 8, 9: penalty frames.
* Lei 22/2012 art. 12: 90-day deadline from entry into force (art. 22, read) for the municipal assembly opinion.

## Modelling choices and readings
* Day counts are calendar days via `Date.addDays`. Procedural rules on counting (CPC suspension in judicial
  holidays, transfer to the next working day; Lei 22/2012 art. 20 sends counting to the CPC) are left out:
  the computed dates are the nominal ones, except in DL 34/2021 anexo art. 19 n.º 1 a).
* DL 34/2021 anexo art. 19 n.º 1 a): the periods of this procedure follow the Código de Processo
  Civil (art. 21) and the procedure is urgent (art. 20 n.º 2), so the judicial holidays do not
  suspend the 10 days, and an end on a Saturday, a Sunday or a holiday passes (art. 138 n.os 1 and
  2 of the Code, `cpcEnd`). The other reading: it is a period to bring an action, outside the
  procedure, and its end passes from a Sunday, a holiday or the judicial holidays (Código Civil,
  arts. 279 e) and 296).
* Judgment facts (essential service, deficit caused by COVID measures, "motivo fundado de urgência", "justo
  impedimento", adequate financing of a pension fund) are `Bool` inputs.
* IAS is a parameter. DL 57-C/2022 art. 4 n.º 4 does not say which year's IAS; art. 4-A n.º 4 says the 2022 IAS
  (Portaria 294/2021, not read): both take it as an input.
* DL 57-C/2022 art. 4-A: 50 % of the pension minus 125 € can be negative for pensions below 250 €; the text
  gives no floor, we floor it at 0 (a negative complement is not a payment). The text also deducts the 125 €
  regardless of whether the pensioner actually received the art. 2 support; n.º 11 leaves the "aferição da
  dedução" to a portaria, so this is a note, not a finding (`banking_deduction_unconditional`).
* DL 14-C/2020 art. 6-B fixes deadlines in 2024 (Feb, Jul, Nov) after the act's own sunset (art. 6-C,
  2023-12-31); art. 6-C opens with "Sem prejuízo dos efeitos previstos no artigo anterior", which resolves it
  (`art6B_deadlines_after_sunset`). Note, not a finding.
* DL 57-C/2022 art. 2 and art. 4 are one-off October 2022 payments; they are formalized (they carry an
  amount rule) rather than triaged.
* Lei 20/2008: frames in months of prison and days of fine; art. 9 n.º 1 "pena de multa" has no ceiling in
  the article (`none`; the general Código Penal ceiling is not read here).

## Findings
* DL 56/2012 art. 13 n.º 3 refers to «a suspensão, cessação ou encerramento a que se refere a alínea
  b) do n.º 1», but n.º 1 b) is «execução coerciva das decisões de autoridade»; the preventive
  suspension / closure power is in n.º 2 b). Only the reference is wrong: n.º 3 itself describes the
  measure («medida preventiva determinada»), so an unconfirmed closure does lapse after 15 days
  (`intended_unconfirmed_lapses`). The parallel rules of DL 45/2019 art. 9 n.º 3 and DL 73/2013
  art. 6 n.º 3 cite the alínea that has the measure. `literal_crossref_measure_never_lapses` shows
  what the letter alone would give.

## Left out
DL 56/2012 art. 13 n.os 1, 2, 4 (list of powers, organisational); DL 34/2021 anexo art. 4 n.º 2 list of
contents (formalized only as far as art. 5 makes them grounds for refusal), n.os 1, 5-8, 12, 13 (forms of
submission); DL 14-C/2020 art. 6 n.os 1-3, 5 (supervision competence and information list); DL 57-C/2022
arts. 2 n.os 6-8, 4 n.os 5-7, 4-A n.os 5-11 (tax withholding, funding and payment channels).
-/

namespace Law.Acts.Varios.P1854

open Law
open Law.Prazos (calendario cpcEnd)

/-! ## DL 255/2009 art. 21 -/

/-- Source: DL 255/2009 [corpo] art. 21 (vigor 1900-01-01). Publication date (DR n.º 186/2009 of 2009-09-24). -/
def dl255_publication : Date := ⟨2009, 9, 24⟩

/-- Source: DL 255/2009 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Entry into force: day after publication. -/
def dl255_entry : Date := dl255_publication.addDays 1

/-- Source: DL 255/2009 [corpo] art. 21 n.º 2 (vigor 1900-01-01). Art. 6 enters into force 90 days after publication. -/
def dl255_art6_entry : Date := dl255_publication.addDays 90

/-- Source: DL 255/2009 [corpo] art. 21 (vigor 1900-01-01). Entry-into-force date of article `n`. -/
def dl255_entryOf (art : Nat) : Date := if art = 6 then dl255_art6_entry else dl255_entry

theorem dl255_dates : dl255_entry = ⟨2009, 9, 25⟩ ∧ dl255_art6_entry = ⟨2009, 12, 23⟩ := by decide +kernel

/-! ## DL 137/2010 arts. 7, 8 -/

/-- Source: DL 137/2010 [corpo] art. 7 (vigor 1900-01-01). Contribution rate for aposentação: 8 % (milli-percent). -/
def cgaRetirementRate : Rate := 8000

/-- Source: DL 137/2010 [corpo] art. 7 (vigor 1900-01-01). Contribution rate for sobrevivência: 3 % (milli-percent). -/
def cgaSurvivorRate : Rate := 3000

/-- Source: DL 137/2010 [corpo] art. 7 (vigor 1900-01-01). Total CGA contributions on a pay base, in 10⁻⁵ cent. -/
def cgaContributions (base : Cents) : Int := scaled base cgaRetirementRate + scaled base cgaSurvivorRate

theorem cgaContributions_eleven_percent (b : Cents) : cgaContributions b = scaled b 11000 := by
  unfold cgaContributions scaled cgaRetirementRate cgaSurvivorRate; omega

/-- Source: DL 137/2010 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Entry into force: day after publication (2010-12-28). -/
def dl137_entry : Date := (⟨2010, 12, 28⟩ : Date).addDays 1

/-- Source: DL 137/2010 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Date from which the art. 6 regime reaches pensioners already working. -/
def dl137_transitionDate : Date := ⟨2011, 1, 1⟩

/-- Source: DL 137/2010 [corpo] art. 8 n.os 1, 2 (vigor 1900-01-01). Date from which the art. 6 regime applies to a pensioner:
new requests filed from entry into force get it at once; those authorized or already working before entry into force get it
from 2011-01-01; a request filed before entry into force for someone not yet working is outside both numbers (`none`). -/
def art6AppliesFrom (requestDate : Date) (authorizedOrWorkingBefore : Bool) : Option Date :=
  if dl137_entry ≤ requestDate then some requestDate
  else if authorizedOrWorkingBefore then some dl137_transitionDate
  else none

/-- Source: DL 137/2010 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Last day of the 10-day option window counted from 2011-01-01. -/
def optionDeadline : Date := dl137_transitionDate.addDays 10

/-- What the pensioner opts to suspend. -/
inductive Suspension | pay | pension
  deriving DecidableEq, Repr

/-- Source: DL 137/2010 [corpo] art. 8 n.os 3, 5 (vigor 1900-01-01). In a cumulation, the option communicated within the window
is followed; without an option, CGA suspends the pension. -/
def suspended (cumulation : Bool) (option : Option Suspension) (optionDate : Date) : Option Suspension :=
  if !cumulation then none
  else match option with
    | some s => if optionDate ≤ optionDeadline then some s else some .pension
    | none => some .pension

/-- Source: DL 137/2010 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The employer must inform CGA when the pay is suspended. -/
def employerMustInformCGA (cumulation : Bool) (option : Option Suspension) (d : Date) : Bool :=
  suspended cumulation option d == some .pay

theorem optionDeadline_val : optionDeadline = ⟨2011, 1, 11⟩ := by decide +kernel

/-- Default: without a timely option, the pension (never the pay) is the one suspended. -/
theorem no_option_pension_suspended (d : Date) : suspended true none d = some .pension := rfl

/-! ## DL 56/2012 art. 13 n.º 3 -/

/-- Kinds of measure, by the number/alínea of art. 13 that grants them. -/
inductive Measure
  | n1b_coerciveExecution      -- n.º 1 b): execução coerciva das decisões de autoridade
  | n2b_preventiveSuspension   -- n.º 2 b): suspensão / cessação / encerramento preventivo
  | other
  deriving DecidableEq, Repr

/-- Source: DL 56/2012 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Maximum days for the president's confirmation. -/
def confirmationDays : Nat := 15

/-- Source: DL 56/2012 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Measures caught by n.º 3 under the literal cross-reference
("alínea b) do n.º 1") only if they are a suspension/cessation/closure, which n.º 1 b) never is. -/
def caughtLiteral (_m : Measure) : Bool := false

/-- Source: DL 56/2012 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Measures caught under the intended reading (n.º 2 b)). -/
def caughtIntended (m : Measure) : Bool := m == .n2b_preventiveSuspension

/-- Source: DL 56/2012 [corpo] art. 13 n.º 3 (vigor 1900-01-01). The measure has lapsed (caducidade) `daysElapsed` days after it
was ordered if it is caught and not confirmed within 15 days (`confirmedOn` = day offset of the confirmation, if any). -/
def lapsed (caught : Measure → Bool) (m : Measure) (confirmedOn : Option Nat) (daysElapsed : Nat) : Bool :=
  caught m && daysElapsed > confirmationDays &&
    (match confirmedOn with
     | some c => !(decide (c ≤ confirmationDays))
     | none => true)

/-- Finding: n.º 3 cites n.º 1 b) instead of n.º 2 b). The error is in the reference only; by the
letter alone no measure would ever lapse. -/
theorem literal_crossref_measure_never_lapses (m : Measure) (c : Option Nat) (t : Nat) :
    lapsed caughtLiteral m c t = false := by
  cases m <;> rfl

/-- The rule, with the right reference: an unconfirmed preventive closure lapses after day 15. -/
theorem intended_unconfirmed_lapses (t : Nat) (h : t > 15) :
    lapsed caughtIntended .n2b_preventiveSuspension none t = true := by
  simp [lapsed, caughtIntended, confirmationDays]; omega

/-! ## DL 14-C/2020 arts. 2, 3, 6, 6-B, 6-C -/

/-- Source: DL 14-C/2020 [corpo] art. 6-C (vigor 2022-12-31). The decree-law is in force until 2023-12-31. -/
def dl14C_sunset : Date := ⟨2023, 12, 31⟩

/-- Source: DL 14-C/2020 [corpo] art. 2 n.º 1 (vigor 2022-12-31). Last day of the period of deficits that can be compensated. -/
def deficitEnd : Date := ⟨2023, 12, 31⟩

/-- Source: DL 14-C/2020 [corpo] art. 2 n.os 1, 2 (vigor 2022-12-31). Financing may compensate a passenger-transport service only if
it is an essential public service identified by the transport authority (n.º 2), deficitary in the coverage of operating costs
by ticket revenue up to 2023-12-31, the deficit being due to the COVID-19 public-health measures. -/
def financingEligible (essentialIdentified deficitary dueToCovidMeasures : Bool) (deficitDate : Date) : Bool :=
  essentialIdentified && deficitary && dueToCovidMeasures && decide (deficitDate ≤ deficitEnd)

/-- Source: DL 14-C/2020 [corpo] art. 3 n.º 2 (vigor 2022-12-31). PART money paid up to 2023-12-31 is exempt from the tariff-reduction
typologies of DL 1-A/2020 art. 3 and from its art. 5 n.º 5. -/
def partExemptFromTypologies (paymentDate : Date) : Bool := decide (paymentDate ≤ ⟨2023, 12, 31⟩)

/-- Source: DL 14-C/2020 [corpo] art. 3 n.º 3 (vigor 2022-12-31). Unspent 2019 PART balances may be used by CIM / metropolitan areas
for restoring and maintaining transport supply that occurred in 2020. -/
def unspent2019PartUsable (isCimOrAM : Bool) (balanceYear useYear : Nat) : Bool :=
  isCimOrAM && balanceYear == 2019 && useYear == 2020

/-- Reporting periods of arts. 6 n.º 4 and 6-B a). -/
inductive Period
  | s1_2020 | s2_2020
  | q1_2021 | q2_2021 | q3_2021 | q4_2021
  | q1_2022 | q2_2022 | q3_2022 | q4_2022
  | q1_2023 | q2_2023 | q3_2023 | q4_2023
  deriving DecidableEq, Repr

/-- Source: DL 14-C/2020 [corpo] art. 6 n.º 4 (vigor 2021-06-01). Deadlines for operators' information to AMT, 2020-2021.
Source: DL 14-C/2020 [corpo] art. 6-B a) (vigor 2022-12-31). Deadlines for the 2022-2023 quarters. -/
def reportDeadline : Period → Date
  | .s1_2020 => ⟨2020, 9, 15⟩
  | .s2_2020 => ⟨2021, 2, 15⟩
  | .q1_2021 => ⟨2021, 5, 15⟩
  | .q2_2021 => ⟨2021, 8, 15⟩
  | .q3_2021 => ⟨2021, 11, 15⟩
  | .q4_2021 => ⟨2022, 2, 15⟩
  | .q1_2022 => ⟨2022, 5, 15⟩
  | .q2_2022 => ⟨2022, 8, 15⟩
  | .q3_2022 => ⟨2022, 11, 15⟩
  | .q4_2022 => ⟨2023, 2, 15⟩
  | .q1_2023 => ⟨2023, 5, 15⟩
  | .q2_2023 => ⟨2023, 8, 15⟩
  | .q3_2023 => ⟨2023, 11, 15⟩
  | .q4_2023 => ⟨2024, 2, 15⟩

/-- Last day of each reporting period. -/
def periodEnd : Period → Date
  | .s1_2020 => ⟨2020, 6, 30⟩ | .s2_2020 => ⟨2020, 12, 31⟩
  | .q1_2021 => ⟨2021, 3, 31⟩ | .q2_2021 => ⟨2021, 6, 30⟩ | .q3_2021 => ⟨2021, 9, 30⟩ | .q4_2021 => ⟨2021, 12, 31⟩
  | .q1_2022 => ⟨2022, 3, 31⟩ | .q2_2022 => ⟨2022, 6, 30⟩ | .q3_2022 => ⟨2022, 9, 30⟩ | .q4_2022 => ⟨2022, 12, 31⟩
  | .q1_2023 => ⟨2023, 3, 31⟩ | .q2_2023 => ⟨2023, 6, 30⟩ | .q3_2023 => ⟨2023, 9, 30⟩ | .q4_2023 => ⟨2023, 12, 31⟩

def allPeriods : List Period :=
  [.s1_2020, .s2_2020, .q1_2021, .q2_2021, .q3_2021, .q4_2021, .q1_2022, .q2_2022, .q3_2022, .q4_2022,
   .q1_2023, .q2_2023, .q3_2023, .q4_2023]

/-- Every report is due after its period ends, and between 45 and 77 days after it (the 1st semester of 2020,
due 15 September, is the only one beyond 47 days). -/
theorem report_after_period :
    allPeriods.all (fun p => decide (periodEnd p < reportDeadline p) &&
      decide ((reportDeadline p).toDays - (periodEnd p).toDays ≤ 77) &&
      decide (45 ≤ (reportDeadline p).toDays - (periodEnd p).toDays)) = true := by decide

/-- Source: DL 14-C/2020 [corpo] art. 6 n.os 6, 7 (vigor 2021-06-01). For 2020 and 2021: cutoff for the information on which AMT
validates refunds, and deadline for ordering the refund / settlement.
Source: DL 14-C/2020 [corpo] art. 6-B b), c) (vigor 2022-12-31). Same for 2022 and 2023. -/
def validationCutoff : Nat → Option Date
  | 2020 => some ⟨2021, 7, 15⟩
  | 2021 => some ⟨2022, 7, 15⟩
  | 2022 => some ⟨2023, 7, 15⟩
  | 2023 => some ⟨2024, 7, 15⟩
  | _ => none

/-- See `validationCutoff`. Refund / settlement order deadline per compensated year. -/
def refundDecisionDeadline : Nat → Option Date
  | 2020 => some ⟨2021, 11, 30⟩
  | 2021 => some ⟨2022, 11, 30⟩
  | 2022 => some ⟨2023, 11, 30⟩
  | 2023 => some ⟨2024, 11, 30⟩
  | _ => none

/-- Last quarterly / semestral report of each year. -/
def lastReportOf : Nat → Option Period
  | 2020 => some .s2_2020 | 2021 => some .q4_2021 | 2022 => some .q4_2022 | 2023 => some .q4_2023
  | _ => none

/-- For every year the sequence is coherent: last report < AMT validation cutoff < refund decision deadline. -/
theorem refund_timeline_ordered :
    [2020, 2021, 2022, 2023].all (fun y =>
      match lastReportOf y, validationCutoff y, refundDecisionDeadline y with
      | some p, some v, some r => decide (reportDeadline p < v) && decide (v < r)
      | _, _, _ => false) = true := by decide

/-- Note: art. 6-B fixes acts after the art. 6-C sunset; "sem prejuízo" in art. 6-C preserves them. -/
theorem art6B_deadlines_after_sunset :
    dl14C_sunset < reportDeadline .q4_2023 ∧
    (∃ v, validationCutoff 2023 = some v ∧ dl14C_sunset < v) ∧
    (∃ r, refundDecisionDeadline 2023 = some r ∧ dl14C_sunset < r) :=
  ⟨by decide, ⟨_, rfl, by decide⟩, ⟨_, rfl, by decide⟩⟩

/-- Source: DL 14-C/2020 [corpo] art. 6-C (vigor 2022-12-31). The decree-law is in force on date `d` (its art. 6-B effects survive). -/
def dl14C_inForce (d : Date) : Bool := decide (d ≤ dl14C_sunset)

/-! ## DL 34/2021 -/

/-- Source: DL 34/2021 [decreto] art. 6 (vigor 1900-01-01). Deadline for the regulating portaria: 60 days from publication (2021-05-14). -/
def imaRegulationDeadline : Date := (⟨2021, 5, 14⟩ : Date).addDays 60

theorem imaRegulationDeadline_val : imaRegulationDeadline = ⟨2021, 7, 13⟩ := by decide +kernel

/-- Ways of filing an IMA application without a lawyer (or with justo impedimento). -/
inductive Filing | registry | post | electronic
  deriving DecidableEq, Repr

/-- Source: DL 34/2021 [anexo] art. 4 n.º 9 (vigor 2024-11-10). Paper/electronic filing is open only to an unrepresented applicant or one
whose lawyer has justo impedimento (n.º 8: a lawyer must file electronically); the act's date is the delivery date at the registry
or the date of the registered post. -/
def filingAllowed (hasLawyer justoImpedimento : Bool) (f : Filing) : Bool :=
  if !hasLawyer || justoImpedimento then true else f == .electronic

/-- Source: DL 34/2021 [anexo] art. 4 n.º 9 a), b) (vigor 2024-11-10). Date of the act: delivery (a) or postal registration (b). -/
def filingDate (f : Filing) (deliveryOrSubmission postalRegistration : Date) : Date :=
  match f with
  | .post => postalRegistration
  | _ => deliveryOrSubmission

/-- Source: DL 34/2021 [anexo] art. 4 n.º 10 (vigor 2024-11-10). The applicant may file with proof of a pending (not yet granted)
legal-aid request when fewer than 30 days remain before the tenant's right is extinguished, or for another founded urgency. -/
def mayFileWithPendingAid (daysToExtinction : Nat) (otherUrgency : Bool) : Bool :=
  decide (daysToExtinction < 30) || otherUrgency

/-- How the fee requirement is met. -/
inductive FeeStatus
  | paid (on : Date)
  | aidGranted (on : Date)          -- dispensa or pagamento faseado
  | aidRequested (on : Date)        -- pending request (n.º 10, art. 19 n.º 1 c))
  deriving DecidableEq, Repr

/-- Source: DL 34/2021 [anexo] art. 4 n.º 11 (vigor 2024-11-10). The procedure starts on the date of payment of the fee or of the joining
of proof that legal aid (dispensa / faseado) was granted; in the n.º 10 case (pending aid request) the start is the joining of the request,
read together with art. 19 n.º 1 c), which equates that joining to payment. -/
def procedureStart : FeeStatus → Date
  | .paid d => d
  | .aidGranted d => d
  | .aidRequested d => d

/-- Grounds for refusal of the IMA application. -/
structure Application where
  officialModel : Bool
  filedInSima : Bool
  toDistribution : Bool
  courtIndicated : Bool
  partiesIdentified : Bool
  signed : Bool
  inPortuguese : Bool
  feeOrAidDoc : Bool
  requestFitsPurpose : Bool
  deriving DecidableEq, Repr

/-- Source: DL 34/2021 [anexo] art. 5 n.º 1 (vigor 1900-01-01). The application may be refused only on grounds a)-h). -/
def mayRefuse (a : Application) : Bool :=
  !a.officialModel || !a.filedInSima || (a.toDistribution && !a.courtIndicated) || !a.partiesIdentified ||
  !a.signed || !a.inPortuguese || !a.feeOrAidDoc || !a.requestFitsPurpose

/-- Source: DL 34/2021 [anexo] art. 5 n.º 3 (vigor 1900-01-01). After a refusal, a new application (or the missing fee document) filed
within 10 days of notification keeps the first application's date; otherwise the procedure starts with the new filing. -/
def startAfterRefusal (firstFiled refusalNotified refiled : Date) : Date :=
  if refiled ≤ refusalNotified.addDays 10 then firstFiled else refiled

/-- Source: DL 34/2021 [anexo] art. 6 n.º 1 (vigor 2023-10-07). Deadline for the defendant to show compliance or oppose: 15 days. -/
def defendantDays : Nat := 15

/-- Source: DL 34/2021 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Opposition within 15 days of notification. -/
def oppositionDays : Nat := 15

theorem art6_art9_same_period : defendantDays = oppositionDays := rfl

/-- Source: DL 34/2021 [anexo] art. 9 n.os 1, 3-5 (vigor 1900-01-01). The opposition counts as deduced only if filed within 15 days of
notification and the fee is shown paid or legal aid granted; if aid is denied, the fee must then be paid within 5 days of the final
denial (`aidDeniedNotified`, `feePaidOn`). -/
def oppositionDeduced (notified filed : Date) (feePaid aidGranted : Bool)
    (aidDeniedNotified feePaidOn : Option Date) : Bool :=
  decide (filed ≤ notified.addDays oppositionDays) &&
  (match aidDeniedNotified with
   | some dn => match feePaidOn with
                | some p => decide (p ≤ dn.addDays 5)
                | none => false
   | none => feePaid || aidGranted)

/-- Source: DL 34/2021 [anexo] art. 13 n.os 1 b), 2 (vigor 1900-01-01). After the executory formula / judgment, the applicant has 10 days
to join the fee / aid documents; failure is treated as withdrawal of the proceedings (desistência da instância). -/
def desistencia (notified : Date) (docsJoinedOn : Option Date) : Bool :=
  match docsJoinedOn with
  | some d => !(decide (d ≤ notified.addDays 10))
  | none => true

/-- Source: DL 34/2021 [anexo] art. 19 n.º 1 a), b) (vigor 2023-10-07). Deadline to bring the action under legal aid: 10 days, not extendable
(an extension request has no effect). -/
def aidActionDeadline (start : Date) (_extensionRequested : Bool) : Date :=
  Date.ofDays (cpcEnd calendario true start.toDays 10)

/-- The ten days end on 24 July 2025, in the judicial holidays, which do not suspend them. Those
from the 16th end on Saturday the 26th: the last day is Monday the 28th. -/
example : aidActionDeadline ⟨2025, 7, 14⟩ false = ⟨2025, 7, 24⟩ ∧
    aidActionDeadline ⟨2025, 7, 16⟩ false = ⟨2025, 7, 28⟩ := by decide +kernel

theorem aidActionDeadline_not_extendable (d : Date) : aidActionDeadline d true = aidActionDeadline d false := rfl

/-- Source: DL 34/2021 [anexo] art. 19 n.º 2 (vigor 2023-10-07). After final denial of aid (dispensa / faseado) the applicant must pay the
fee within 5 days of notification, otherwise the procedure is extinguished. -/
def procedureExtinguished (denialNotified : Date) (paidOn : Option Date) : Bool :=
  match paidOn with
  | some p => !(decide (p ≤ denialNotified.addDays 5))
  | none => true

/-- The 5-day fee window after denial of aid is the same for applicant (art. 19 n.º 2) and defendant (art. 9 n.º 5). -/
theorem denial_window_symmetric (dn p : Date) (filed notified : Date) (h : filed ≤ notified.addDays oppositionDays) :
    oppositionDeduced notified filed false false (some dn) (some p) = !(procedureExtinguished dn (some p)) := by
  have h' : decide (filed ≤ notified.addDays oppositionDays) = true := decide_eq_true h
  simp [oppositionDeduced, procedureExtinguished, h']

/-! ## DL 57-C/2022 arts. 2, 4, 4-A -/

/-- Source: DL 57-C/2022 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Support per eligible person: 125 €. -/
def supportPerPerson : Cents := 12500

/-- Source: DL 57-C/2022 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Support per dependent: 50 €. -/
def supportPerDependent : Cents := 5000

/-- Source: DL 57-C/2022 [corpo] art. 2 n.º 3 a) (vigor 1900-01-01). Gross income ceiling in the 2021 IRS return: 37 800 €. -/
def incomeCeiling : Cents := 3780000

/-- Source: DL 57-C/2022 [corpo] art. 2 n.º 3 b), c) ii), iii) (vigor 1900-01-01). Monthly work-income / reference-pay ceiling: 2 700 €. -/
def monthlyCeiling : Cents := 270000

/-- Facts of a person in September 2022 (art. 2 n.º 3). -/
structure Person where
  resident : Bool
  irsGross2021 : Option Cents          -- `none`: no 2021 IRS return
  categoryH : Bool                      -- declared category H income
  categoryHExcepted : Bool              -- paid only by national entities other than ISS/CGA, or alimony
  monthlyWorkIncome : Option Cents      -- max monthly work income declared to SS in 2021 or 2022
  unemploymentBenefit : Bool
  parentalRefPay : Option Cents
  sicknessMonths : Nat
  sicknessRefPay : Option Cents
  age : Nat
  rsi : Bool
  psi : Bool
  csiWithoutPension : Bool
  informalCarer : Bool
  iefpUnemployed : Bool
  voluntaryUnemployment : Bool
  deriving Repr

/-- Source: DL 57-C/2022 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Eligible for the 125 € support: resident and at least one of a)-d). -/
def eligible (p : Person) : Bool :=
  p.resident && (
    -- a)
    (match p.irsGross2021 with
     | some g => decide (g ≤ incomeCeiling) && (!p.categoryH || p.categoryHExcepted)
     | none => false) ||
    -- b)
    (match p.monthlyWorkIncome with
     | some w => decide (w ≤ monthlyCeiling)
     | none => false) ||
    -- c)
    p.unemploymentBenefit ||
    (match p.parentalRefPay with | some r => decide (r ≤ monthlyCeiling) | none => false) ||
    (match p.sicknessRefPay with
     | some r => decide (1 ≤ p.sicknessMonths) && decide (r ≤ monthlyCeiling)
     | none => false) ||
    (p.rsi && decide (18 ≤ p.age)) || (p.psi && decide (18 ≤ p.age)) ||
    p.csiWithoutPension || p.informalCarer ||
    -- d)
    (p.iefpUnemployed && !p.voluntaryUnemployment))

/-- Dependency grounds of art. 2 n.º 4 a)-g), as facts. -/
structure DependentFacts where
  irsDependentOfEligibleA : Bool   -- a)
  dependentOfArt4Pensioner : Bool   -- b)
  childBenefit : Bool               -- c)
  age : Nat
  rsi : Bool                        -- d)
  psi : Bool                        -- e)
  inCareOfParentalBeneficiary : Bool -- f)
  inSSHousehold : Bool              -- g)
  deriving Repr

/-- Source: DL 57-C/2022 [corpo] art. 2 n.º 4 (vigor 1900-01-01). Qualifies as dependent under one of a)-g). -/
def isDependent (d : DependentFacts) : Bool :=
  d.irsDependentOfEligibleA || d.dependentOfArt4Pensioner || d.childBenefit ||
  (d.rsi && decide (d.age < 18)) || (d.psi && decide (d.age < 18)) ||
  (decide (d.age < 18) && d.inCareOfParentalBeneficiary) || (decide (d.age < 18) && d.inSSHousehold)

/-- Source: DL 57-C/2022 [corpo] art. 2 n.os 2, 5 (vigor 1900-01-01). Amount for one person: 125 € if eligible under n.º 3 (who then cannot
also count as dependent, n.º 5), else 50 € if dependent, else nothing. -/
def supportAmount (p : Person) (d : DependentFacts) : Cents :=
  if eligible p then supportPerPerson else if isDependent d then supportPerDependent else 0

theorem supportAmount_le (p : Person) (d : DependentFacts) : supportAmount p d ≤ 12500 := by
  unfold supportAmount supportPerPerson supportPerDependent; split <;> (try split) <;> decide

/-- Source: DL 57-C/2022 [corpo] art. 4 n.º 3 (vigor 1900-01-01). Complement rate: 50 % of the October 2022 pensions and complements. -/
def complementRate : Rate := 50000

/-- October 2022 amounts entering the art. 4 n.º 3 base. -/
structure PensionOct2022 where
  pensions : Cents          -- a)
  dependency : Cents        -- b)
  spouse : Cents            -- c)
  solidarity : Cents        -- d)
  minimum : Cents           -- e)
  deriving Repr

def PensionOct2022.base (p : PensionOct2022) : Cents :=
  p.pensions + p.dependency + p.spouse + p.solidarity + p.minimum

/-- Source: DL 57-C/2022 [corpo] art. 4 n.os 2-4 (vigor 1900-01-01). Complement to SS / CGA pensioners resident in Portugal: 50 % of the
October 2022 base, excluded when the pension exceeds 12 × IAS. Halves are exact when the base is an even number of cents; we round down. -/
def pensionComplement (resident : Bool) (ias : Cents) (p : PensionOct2022) : Cents :=
  if resident && decide (p.pensions ≤ 12 * ias) then p.base * complementRate / 100000 else 0

/-- Cliff at 12 × IAS: one cent of pension above the ceiling loses a complement of 6 × IAS. -/
theorem complement_cliff (ias : Cents) :
    pensionComplement true ias ⟨12 * ias, 0, 0, 0, 0⟩ = 6 * ias ∧
    pensionComplement true ias ⟨12 * ias + 1, 0, 0, 0, 0⟩ = 0 := by
  unfold pensionComplement PensionOct2022.base complementRate
  simp only [Cents] at *
  constructor
  · rw [if_pos (by simp)]; omega
  · rw [if_neg (by simp; omega)]

/-- Source: DL 57-C/2022 [corpo] art. 4-A n.os 1, 2, 4, 6 b) (vigor 2023-05-20). Banking-sector pensioners resident in Portugal and not covered by
art. 4: 50 % of the October 2022 pension minus 125 € (floored at 0), excluded above 12 × the 2022 IAS. -/
def bankingComplement (resident coveredByArt4 : Bool) (ias2022 pension : Cents) : Cents :=
  if resident && !coveredByArt4 && decide (pension ≤ 12 * ias2022) then
    max 0 (pension * complementRate / 100000 - supportPerPerson)
  else 0

/-- A banking pensioner gets exactly 125 € less than an art. 4 pensioner with the same pension, whenever the half
pension is at least 125 €. -/
theorem banking_vs_general (ias pension : Cents) (h : 25000 ≤ pension) (hc : pension ≤ 12 * ias) :
    bankingComplement true false ias pension + 12500 = pensionComplement true ias ⟨pension, 0, 0, 0, 0⟩ := by
  unfold bankingComplement pensionComplement PensionOct2022.base complementRate supportPerPerson
  simp only [Cents] at *
  rw [if_pos (by simp; omega), if_pos (by simp; omega)]; omega

/-- The 125 € deduction is applied with no condition on having received the art. 2 support (no such input exists),
so a banking pensioner with a 200 € pension (half = 100 €) gets nothing, while an art. 4 pensioner gets 100 €. -/
theorem banking_deduction_unconditional (ias : Int) (h : 20000 ≤ 12 * ias) :
    bankingComplement true false ias 20000 = 0 ∧ pensionComplement true ias ⟨20000, 0, 0, 0, 0⟩ = 10000 := by
  unfold bankingComplement pensionComplement PensionOct2022.base complementRate supportPerPerson
  simp [h]; decide

/-! ## DL 54/2025 art. 11 -/

/-- Source: DL 54/2025 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The nominative list is notified and published within 20 days of the start of the SG merger. -/
def nominativeListDeadline (mergerStart : Date) : Date := mergerStart.addDays 20

/-- Source: DL 54/2025 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Timely iff notified and published by the deadline. -/
def nominativeListTimely (mergerStart notified published : Date) : Bool :=
  decide (notified ≤ nominativeListDeadline mergerStart) && decide (published ≤ nominativeListDeadline mergerStart)

/-! ## Lei 20/2008 arts. 7-9 -/

/-- A penalty frame: prison in months (min, max) and an optional alternative fine with a ceiling in days
(`fine = some none`: fine without a ceiling in the article). -/
structure Frame where
  prisonMinMonths : Nat
  prisonMaxMonths : Nat
  fine : Option (Option Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 20/2008 [corpo] art. 7 (vigor 1900-01-01). Active corruption harming international trade: 1 to 8 years. -/
def activeIntlTrade : Frame := ⟨12, 96, none⟩

/-- Source: Lei 20/2008 [corpo] art. 8 n.os 1, 2 (vigor 2015-04-27). Passive private corruption: up to 5 years or fine up to 600 days;
1 to 8 years if apt to distort competition or cause patrimonial loss to third parties. -/
def passivePrivate (distortsOrHarms : Bool) : Frame :=
  if distortsOrHarms then ⟨12, 96, none⟩ else ⟨1, 60, some (some 600)⟩

/-- Source: Lei 20/2008 [corpo] art. 9 n.os 1, 2 (vigor 2015-04-27). Active private corruption: up to 3 years or fine; up to 5 years or fine up
to 600 days if aimed at or apt to distort competition or cause patrimonial loss. Minimum prison is the general 1 month. -/
def activePrivate (distortsOrHarms : Bool) : Frame :=
  if distortsOrHarms then ⟨1, 60, some (some 600)⟩ else ⟨1, 36, some none⟩

/-- Source: Lei 20/2008 [corpo] art. 9 n.º 3 (vigor 2015-04-27). Attempt is punishable for active private corruption. -/
def activePrivateAttemptPunishable : Bool := true

/-- The briber in the private sector is always punished no more than the bribed employee. -/
theorem active_le_passive (b : Bool) : (activePrivate b).prisonMaxMonths ≤ (passivePrivate b).prisonMaxMonths := by
  cases b <;> decide

/-- Aggravated active private corruption has the same frame as simple passive private corruption. -/
theorem aggravated_active_eq_simple_passive : activePrivate true = passivePrivate false := rfl

/-- Aggravated passive private corruption matches the international-trade bribery frame. -/
theorem aggravated_passive_eq_intl : passivePrivate true = activeIntlTrade := rfl

/-! ## Lei 22/2012 art. 12 -/

/-- Source: Lei 22/2012 [decreto] art. 22 (vigor 1900-01-01). Entry into force: day after publication (2012-05-30). -/
def lei22_entry : Date := (⟨2012, 5, 30⟩ : Date).addDays 1

/-- Source: Lei 22/2012 [decreto] art. 12 (vigor 1900-01-01). The municipal assembly's opinion is due within 90 days of entry into force,
with the parish assemblies' opinions when issued.
Source: Lei 22/2012 [decreto] art. 18 n.º 2 (vigor 1900-01-01). In the Autonomous Regions it is delivered to the regional legislative assembly. -/
def opinionDeadline : Date := lei22_entry.addDays 90

/-- Recipient of the opinion (art. 12 with art. 18 n.º 2). -/
inductive Recipient | assembleiaRepublica | regionalAssembly
  deriving DecidableEq, Repr

/-- Source: Lei 22/2012 [decreto] art. 18 n.º 2 (vigor 1900-01-01). Who receives the art. 11 opinion. -/
def opinionRecipient (autonomousRegion : Bool) : Recipient :=
  if autonomousRegion then .regionalAssembly else .assembleiaRepublica

theorem opinionDeadline_val : opinionDeadline = ⟨2012, 8, 29⟩ := by decide +kernel

end Law.Acts.Varios.P1854
