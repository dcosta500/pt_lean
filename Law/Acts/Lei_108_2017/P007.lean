import Law.Common
import Law.Prazos.Counting

/-!
# Lei 108/2017 — support for the victims of the 2017/2018 forest fires, batch 007

## Articles formalized ([corpo])
3 (free SNS follow-up: components, minimum one year, clinical extension), 8 (exceptional social benefits:
eligibility per alínea, minimum one year for the pensioners' monthly supplement, mandatory extension),
10 (PDR 2020 action 6.2.2: 100 % support below 5 000 € RPB income in 2015, contract within 3 days,
30 % advance within 15 days, 85 % cap against invoices, remainder only if compatible), 11 (support = loss
minus insurance indemnity, actual or hypothetical; duty to insure on resumption; 6-month commission),
14 (CPAPI: three members, magistrate presides, constituted within 30 days), 18 (6-month filing period,
minors until 6 months after majority/emancipation, 6-month decision period), 25 (plan within 60 days,
500 teams in 2019, 50 new teams in 2017), 28 (support office and commission: one year, extendable),
33 (regulation within 30 days).

## Modelling choices and readings
* Entry into force (art. 34): "no dia seguinte ao da sua publicação"; publication 2017-11-23 (DB header),
  so `entry = 2017-11-24`. Periods in months use `Law.Prazos.addMonths` (CC 279 c)); periods in days are
  counted as calendar days with `Date.addDays` (start day excluded); the CC 279 e) roll-over of an end on a
  Sunday/holiday is not applied (none of the results below depends on a few days).
* Art. 3 n.º 4 / art. 8 n.º 4: the start of the one-year period is not stated; it is an input. Art. 3 extension
  is optional ("podendo, por indicação clínica"); art. 8 n.º 4 extension is due ("devendo ser prorrogado")
  for the period the assessment finds necessary: both are month inputs.
* Art. 8 n.º 2 and art. 3 n.º 2 are non-exhaustive ("designadamente"); judgment facts (carência económica,
  "comprovada", "situação familiar") are Bool inputs.
* Art. 10 n.º 4: the alternative support level (when RPB ≥ 5 000 € or EU-incompatible) is set elsewhere
  (portaria, n.º 6): a parameter. "inferior a 5000 (euro)" is strict. Rates in milli-percent.
* Art. 11 n.º 3: an indemnity above the loss gives zero support (clamped at 0; the text does not address it).
  n.º 4 "é igualmente tomado em consideração o valor da provável indemnização" read as: deducted like an
  actual one.
* Art. 18 n.º 2: the date of majority or emancipation (whichever first) is an input; n.º 4 has no stated trigger
  for the decision period; we count from filing.

## Findings
* `aug2018_claims_time_barred`: depends on the reading. Art. 18 n.º 1 gives six months «a contar da
  data de entrada em vigor da presente lei, sob pena de caducidade do direito, salvo impedimento que
  a mesma considere justificado». Lei 71/2018 art. 321 added the 3–10 August 2018 fires (art. 1
  n.º 1 c)), «De forma a atribuir às vítimas» of them «medidas de apoio idênticas», and art. 14
  n.º 1 gives the CPAPI the claims for every fire in art. 1 n.º 1, but art. 18 was not adjusted.
  - The six months always run from 2017-11-24: they ended on 2018-05-24, so every claim for the
    August 2018 fires (by a victim who was of age on 2017-11-24) is out of time on the day of the
    fire, saved only by an "impedimento" that the CPAPI considers justified. (Same mechanism, but
    not impossible, for the October 2017 fires added by Lei 13/2018: about 2½ months left — note
    only.)
  - For the victims added later, the six months run from the entry into force of the law that
    included them, since otherwise the extension would have no object here. No defect. No theorem
    encodes this reading.

## Notes (not findings)
* Art. 14 n.º 3 and art. 33 deadlines coincide (both 2017-12-24, `cpapi_and_regulation_same_day`).
* Art. 14 n.º 1 refers to "os incêndios referidos no n.º 1 do artigo 1.º"; since Lei 71/2018 that number's
  alínea d) is prevention measures, not fires — harmless.
* Art. 25 targets (2017, 2019) and the 60-day plan deadline are spent but encoded.

## Left out
Art. 10 n.º 5 a) and n.º 6, art. 11 n.ºs 1–2, 7, art. 14 n.ºs 4–5, art. 25 n.º 3, art. 28 n.ºs 1–3
(organisational content with nothing to decide beyond what is encoded).
-/

namespace Law.Acts.Lei_108_2017.P007

open Law

/-! ## Dates -/

/-- Source: Lei 108/2017 [corpo] art. 34 (vigor 1900-01-01). Entry into force: day after publication
(DR 226/2017 of 2017-11-23). -/
def publication : Date := ⟨2017, 11, 23⟩
def entry : Date := publication.addDays 1

theorem entry_eq : entry = ⟨2017, 11, 24⟩ := by decide +kernel

/-! ## Art. 3 — SNS follow-up -/

/-- What a victim receives from the SNS (non-exhaustive list of n.º 2). -/
structure SNSEntitlement where
  freeFollowUp : Bool
  feeExemption : Bool          -- a) isenção de taxas moderadoras
  freeMedicines : Bool         -- b) medicamentos, produtos tópicos e ajudas técnicas
  freeTransport : Bool         -- c) transporte de doentes
  deriving DecidableEq, Repr

/-- Source: Lei 108/2017 [corpo] art. 3 n.ºs 1–3 (vigor 1900-01-01). Victims get free SNS follow-up
including a)–c), at the SNS's charge; non-victims get nothing under this article. -/
def snsEntitlement (victim : Bool) : SNSEntitlement :=
  ⟨victim, victim, victim, victim⟩

/-- Source: Lei 108/2017 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Supports last at least one year from
`start`; extendable by clinical indication for the period considered necessary (`extMonths`). -/
def snsSupportEnd (start : Date) (clinicalIndication : Bool) (extMonths : Nat) : Date :=
  Law.Prazos.addMonths start (12 + if clinicalIndication then extMonths else 0)

/-! ## Art. 8 — exceptional social benefits -/

inductive Benefit
  | uniqueImmediate      -- a)
  | pensionerSupplement  -- b)
  | relativesSupport     -- c)
  | otherEventual        -- d)
  deriving DecidableEq, Repr

structure Claimant where
  victim : Bool
  familyLostIncome : Bool          -- a) família que perdeu as suas fontes de rendimento
  pensioner : Bool
  lostComplementaryIncome : Bool   -- b)
  relativeOfDeceased : Bool        -- c)
  provenNeed : Bool                -- d) comprovada carência económica

/-- Source: Lei 108/2017 [corpo] art. 8 n.ºs 1–2 (vigor 1900-01-01). Eligibility per alínea (victims only). -/
def eligible (c : Claimant) : Benefit → Bool
  | .uniqueImmediate => c.victim && c.familyLostIncome
  | .pensionerSupplement => c.victim && c.pensioner && c.lostComplementaryIncome
  | .relativesSupport => c.relativeOfDeceased
  | .otherEventual => c.victim && c.provenNeed

/-- Source: Lei 108/2017 [corpo] art. 8 n.º 4 (vigor 1900-01-01). The pensioners' supplement (n.º 2 b))
lasts at least one year and must be extended for the period the socio-economic assessment finds necessary. -/
def supplementEnd (start : Date) (neededExtMonths : Nat) : Date :=
  Law.Prazos.addMonths start (12 + neededExtMonths)

/-! ## Art. 10 — agroforestry productive potential (PDR 2020, action 6.2.2) -/

/-- Source: Lei 108/2017 [corpo] art. 10 n.º 4 (vigor 1900-01-01). 5 000 € RPB income threshold (2015). -/
def rpbThreshold : Cents := 500000

/-- Source: Lei 108/2017 [corpo] art. 10 n.ºs 3–4 (vigor 1900-01-01). Support level (milli-percent of eligible
expenditure): 100 % if RPB income in 2015 < 5 000 € and EU-compatible, else the portaria level; no support
below the portaria's minimum eligible expenditure. -/
def supportRate (rpb2015 : Cents) (euCompatible : Bool) (portariaRate : Rate)
    (expense minExpense : Cents) : Rate :=
  if expense < minExpense then 0
  else if rpb2015 < rpbThreshold && euCompatible then 100000 else portariaRate

/-- Source: Lei 108/2017 [corpo] art. 10 n.º 5 b) (vigor 1900-01-01). Contract due within three days of the
beneficiary's acceptance of the decision, provided the beneficiary meets the legal requirements. -/
def contractOnTime (acceptance contract : Date) (requirementsMet : Bool) : Bool :=
  !requirementsMet || decide (contract ≤ acceptance.addDays 3)

/-- Source: Lei 108/2017 [corpo] art. 10 n.º 5 c) (vigor 1900-01-01). 30 % advance by bank transfer
within 15 days of signature. -/
def advanceRate : Rate := 30000
def advanceDue (signature : Date) : Date := signature.addDays 15

/-- Source: Lei 108/2017 [corpo] art. 10 n.º 5 c) (vigor 1900-01-01). Cumulative ceiling of payments:
against invoices up to 85 %; the rest (to 100 %) against receipt only when compatible with PDR 2020 rules. -/
def paymentCeiling (pdrCompatible : Bool) : Rate := if pdrCompatible then 100000 else 85000

/-- Above the 5 000 € line the support drops from 100 % to the portaria level: a one-cent cliff. -/
theorem rpb_cliff (p : Rate) (e m : Cents) (hp : p < 100000) (he : m ≤ e) :
    supportRate (rpbThreshold - 1) true p e m = 100000 ∧ supportRate rpbThreshold true p e m = p ∧
    supportRate rpbThreshold true p e m < supportRate (rpbThreshold - 1) true p e m := by
  unfold supportRate rpbThreshold
  unfold Cents Rate at *
  have : ¬ e < m := by omega
  rw [if_neg this, if_neg this]
  have h1 : (decide ((500000 : Int) - 1 < 500000) && true) = true := by decide
  have h2 : (decide ((500000 : Int) < 500000) && true) = false := by decide
  rw [if_pos h1, h2]
  simp only [Bool.false_eq_true, if_false]
  exact ⟨trivial, trivial, hp⟩

/-- The tranches are ordered: advance ≤ invoice ceiling ≤ total; 15 % is withheld when PDR rules forbid
paying the remainder against receipt. -/
theorem tranches_ordered (b : Bool) :
    advanceRate ≤ paymentCeiling false ∧ paymentCeiling false ≤ paymentCeiling b ∧
    paymentCeiling true - paymentCeiling false = 15000 := by
  cases b <;> decide

/-! ## Art. 11 — other economic activities -/

/-- Source: Lei 108/2017 [corpo] art. 11 n.ºs 3–4 (vigor 2018-03-10). Support = total loss minus the insurer's
indemnity; without insurance, minus the probable indemnity had a policy existed. Clamped at 0. -/
def businessSupport (loss : Cents) (insured : Bool) (indemnity probableIndemnity : Cents) : Cents :=
  max 0 (loss - if insured then indemnity else probableIndemnity)

/-- Source: Lei 108/2017 [corpo] art. 11 n.º 5 (vigor 2018-03-10). An uninsured company supported under n.º 4
must refund the support if it resumes activity without taking out insurance. -/
def mustRefund (insured received resumed insuredAfterResumption : Bool) : Bool :=
  !insured && received && resumed && !insuredAfterResumption

/-- Source: Lei 108/2017 [corpo] art. 11 n.º 6 (vigor 2018-03-10). The operating commission lasts six months
from its creation, extendable by Government decision (`extMonths`). -/
def commissionEnd (creation : Date) (extMonths : Nat) : Date :=
  Law.Prazos.addMonths creation (6 + extMonths)

/-- Not insuring never pays: an uninsured firm gets exactly what an insured one with the probable
indemnity would get, and support never exceeds the loss. -/
theorem no_gain_from_not_insuring (loss ind : Cents) (h : 0 ≤ ind) :
    businessSupport loss false 0 ind = businessSupport loss true ind 0 ∧
    businessSupport loss false 0 ind ≤ max 0 loss := by
  unfold businessSupport
  unfold Cents at *
  simp only [Bool.false_eq_true, if_false, if_true]
  constructor
  · trivial
  · omega

/-! ## Art. 14 and 33 — CPAPI and regulation deadlines -/

inductive Member | magistrate | doctor | lawyer
  deriving DecidableEq, Repr

/-- Source: Lei 108/2017 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Three members: a magistrate (CSM, presides),
a doctor (Ordem dos Médicos), a lawyer (Ordem dos Advogados). -/
def cpapi : List Member := [.magistrate, .doctor, .lawyer]
def cpapiChair : Member := .magistrate

/-- Source: Lei 108/2017 [corpo] art. 14 n.º 3 (vigor 1900-01-01). CPAPI constituted within 30 days of entry
into force. -/
def cpapiDeadline : Date := entry.addDays 30

/-- Source: Lei 108/2017 [corpo] art. 33 (vigor 1900-01-01). Regulation within at most 30 days of entry into
force. -/
def regulationDeadline : Date := entry.addDays 30

theorem cpapi_and_regulation_same_day :
    cpapiDeadline = regulationDeadline ∧ cpapiDeadline = ⟨2017, 12, 24⟩ := by decide +kernel

/-! ## Art. 18 — filing and decision periods -/

/-- Source: Lei 108/2017 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Six months from entry into force, on pain
of caducidade. -/
def filingDeadline : Date := Law.Prazos.addMonths entry 6

/-- Source: Lei 108/2017 [corpo] art. 18 n.ºs 1–2 (vigor 1900-01-01). A claim is on time if filed within six
months of entry into force, or — for a victim who was a minor at entry — within six months of majority or
emancipation (`majority`), or if the CPAPI accepts a justified impediment. -/
def filedOnTime (filing : Date) (minorAtEntry : Bool) (majority : Date) (justifiedImpediment : Bool) : Bool :=
  justifiedImpediment ||
    (if minorAtEntry then decide (filing ≤ Law.Prazos.addMonths majority 6)
     else decide (filing ≤ filingDeadline))

/-- Source: Lei 108/2017 [corpo] art. 18 n.º 4 (vigor 1900-01-01). The CPAPI decides within six months
(counted here from filing), extendable by reasoned decision. -/
def decisionDeadline (filing : Date) (extended : Bool) (extMonths : Nat) : Date :=
  Law.Prazos.addMonths filing (6 + if extended then extMonths else 0)

/-- Source: Lei 108/2017 [corpo] art. 1 n.º 1 c) (vigor 2018-03-10). Fires of 3–10 August 2018 (Monchique,
Silves, Portimão, Odemira), added by Lei 71/2018 art. 321. -/
def aug2018FireStart : Date := ⟨2018, 8, 3⟩

/-- Source: Lei 108/2017 [corpo] art. 1 n.º 1 b) (vigor 2018-03-10). Fires of 15–16 October 2017. -/
def oct2017FireStart : Date := ⟨2017, 10, 15⟩

theorem filingDeadline_eq : filingDeadline = ⟨2018, 5, 24⟩ := by decide +kernel

/-- Finding that depends on the reading: counted from the entry into force of the original law, the
filing period of art. 18 n.º 1 ended before the August 2018 fires began, so every claim by an adult
victim of those fires is late unless the CPAPI excuses it. If it runs from the law that included
those victims, there is no defect. -/
theorem aug2018_claims_time_barred (filing majority : Date) (h : aug2018FireStart ≤ filing) :
    filingDeadline < aug2018FireStart ∧ filedOnTime filing false majority false = false := by
  have hd : filingDeadline.key = 20180524 := by rw [filingDeadline_eq]; rfl
  have ha : aug2018FireStart.key = 20180803 := rfl
  refine ⟨?_, ?_⟩
  · show filingDeadline.key < aug2018FireStart.key
    omega
  · have hf : aug2018FireStart.key ≤ filing.key := h
    simp only [filedOnTime, Bool.false_or, Bool.false_eq_true, ↓reduceIte, decide_eq_false_iff_not]
    show ¬ filing.key ≤ filingDeadline.key
    omega

/-! ## Art. 25 and 28 -/

/-- Source: Lei 108/2017 [corpo] art. 25 n.ºs 1–2 a) (vigor 1900-01-01). Plan to Parliament within 60 days of
entry into force; 500 teams of sapadores florestais in 2019; 50 new teams created in 2017. -/
def planDeadline : Date := entry.addDays 60
def targetsMet (planDate : Date) (newTeams2017 teams2019 : Nat) : Bool :=
  decide (planDate ≤ planDeadline) && decide (50 ≤ newTeams2017) && decide (500 ≤ teams2019)

/-- Source: Lei 108/2017 [corpo] art. 28 n.º 4 (vigor 1900-01-01). The support office and its commission work
for one year from their constitution, extendable for the period necessary (`extMonths`). -/
def officeEnd (constitution : Date) (extMonths : Nat) : Date :=
  Law.Prazos.addMonths constitution (12 + extMonths)

theorem planDeadline_eq : planDeadline = ⟨2018, 1, 23⟩ := by decide +kernel

end Law.Acts.Lei_108_2017.P007
