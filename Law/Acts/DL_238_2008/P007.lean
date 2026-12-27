import Law.Common
import Law.Prazos.Suspensos

/-!
# DL 238/2008 — bases of the wave-energy pilot-zone concession (batch 007)

## Articles formalized
* decreto art. 1 and anexo Base IV — 45-year concession term (`termYears`, `concessionEnd`).
* Base V n.º 3 — yearly inventory due 31 May, referred to 31 December of the previous year.
* Base IX — 5 % of annual profits to the conservation and renewal fund; use of the fund needs ministerial authorisation.
* Base XI n.º 1 and 3 — characterisation document due within 120 days of the contract; public access after approval.
* Base XVII n.º 1 — annual fee due from the 5.º ano if at least 25 % of the pilot-zone area is occupied.
* Base XIX — financial re-balancing: grounds, significance test, 30-day notice, audit confirmation, benefit sharing.
* Base XXIII — rescission by the grantor: grounds, exclusions, insolvency, change of control, hearing, 90-day warning.
* Base XXIV — sequestration and the concessionaire's option to rescind after six months.
* Base XXV — redemption (resgate) in the last third of the term, one year after notice.
* Base XXIX — force majeure: exoneration, re-balancing vs. resolution, 10-day notice.
* Base XXX — deliberations needing approval, ineffectiveness, 60-day tacit approval, mortgage authorisation.
* Base XXXV — arbitration: 3 arbitrators, 20-day defence, 10-day choice of the third arbitrator, 6-month decision.

Triaged: Base XV (list of revenue heads, no decidable condition).

## Modelling choices and readings
* Day periods are counted as calendar days with `Date.addDays`; the bases do not say how to count them.
* The yearly inventory (Base V n.º 3) is an act: a 31 May on a Sunday or holiday passes to the next
  working day (`Law.Prazos.passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a Saturday does
  not pass. The other reading: 31 May itself.
* «Superior a um ano» (Base XXIII n.º 1 b) and e)) is read from date to date (DL 47344/1966
  [anexo] art. 279 c)): from the day after the one on which the year ends. No last day moves.
* Base XXV counts whole months of the term (a year = 12 months).
* Base XXIV n.º 5 is counted on dates: the sequestration must last «por seis meses» after normal
  operation was restored, so the option arises once the last day of those months has passed (Código
  Civil, art. 279 c), `Law.Prazos.addMonths`). The other reading: on the last day itself.
* "A partir do 5.º ano" (Base XVII) is read on the ordinal contract year (year 1 = first year), i.e. year ≥ 5.
* Judgment-laden facts ("grave", "reiterada", "significativo", "interesse público", "justificados") are `Bool` inputs.
* Base XXIII n.º 2 (force majeure / accepted justification) is applied to the n.º 1 grounds only; n.º 3 and 4 carry
  their own exceptions.
* Base XXX n.º 4 names the minister for energy while n.º 1 names the "concedente"; we read the minister as acting for
  the grantor, so the 60-day tacit approval applies to every n.º 1 deliberation.
* Base XXX n.º 4: the tacit approval exists only once the sixtieth consecutive day has passed. The
  other reading: on the sixtieth day itself.
* Base XXV n.º 1 is ambiguous on whether the notice of intent must itself fall within the last third; both readings
  are encoded and compared (`resgate_readings_differ`).

## Findings
* Base XXX n.º 2 (drafting error): a mortgage must secure «financiamentos para a construção,
  apetrechamento, promoção e comercialização da marina», but the concession (Base I) is a
  wave-energy pilot zone and has no marina; the word appears nowhere else in the bases. It looks
  like text carried over from a marina concession. Only the wrong word is claimed, not that a
  mortgage can never be authorised: Base XXX n.º 2 is about the «obras e instalações fixadas na
  área da concessão», and the purpose can be read as the financing of those works
  (`hypotheca_possible_corrective`). Nor is it the only exception to the ban of Base XX n.º 1: by
  Base VII n.º 2 the «bens afectos à concessão» may be «onerados com autorização do concedente».
  `mortgagePermittedLiteral_eq_false` only shows what the word, taken to the letter, would give.

## Notes (not findings)
* Base XIX n.º 2 "sejam causa efeito directo" is garbled but its sense (direct cause of a significant cost increase or
  revenue loss) is clear.
* Base XIX n.º 7 cross-refers to "n.º 4 da base i", which (read in the DB) does deal with other activities: correct.

## Left out
Base V n.º 1-2, Base XI n.º 2 (lists of bodies to consult), Base XXIX n.º 2 (examples), Base XXXV
n.º 6, 8.
-/

namespace Law.Acts.DL_238_2008.P007
open Law

/-! ## Term (art. 1, Base IV) -/

/-- Source: DL 238/2008 [decreto] art. 1 (vigor 1900-01-01). The concession is granted for 45 years. -/
def termYearsDecree : Nat := 45

/-- Source: DL 238/2008 [anexo] art. Base IV (vigor 1900-01-01). The concession lasts 45 years. -/
def termYears : Nat := 45

/-- Source: DL 238/2008 [anexo] art. Base IV (vigor 1900-01-01). End date: same day and month, 45 years after the contract. -/
def concessionEnd (contract : Date) : Date := ⟨contract.y + termYears, contract.m, contract.d⟩

/-- The decree and the bases agree on the term. -/
theorem term_consistent : termYearsDecree = termYears := rfl

/-- Term in months. -/
def termMonths : Nat := termYears * 12

/-! ## Base V n.º 3 — yearly inventory -/

/-- Source: DL 238/2008 [anexo] art. Base V n.º 3 (vigor 1900-01-01). Inventory for year `y` is due by 31 May of `y`. -/
def inventoryDeadline (y : Nat) : Date := Law.Prazos.passaFim ⟨y, 5, 31⟩

/-- 31 May 2026 is a Sunday. -/
example : inventoryDeadline 2026 = ⟨2026, 6, 1⟩ := by decide +kernel

/-- Source: DL 238/2008 [anexo] art. Base V n.º 3 (vigor 1900-01-01). The inventory is referred to 31 December of `y - 1`. -/
def inventoryReferenceDate (y : Nat) : Date := ⟨y - 1, 12, 31⟩

/-- Source: DL 238/2008 [anexo] art. Base V n.º 3 (vigor 1900-01-01). Submission in year `y` is timely iff by 31 May. -/
def inventoryTimely (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ inventoryDeadline y)

/-- The reference date always precedes the day that the base names (5 months gap). -/
theorem inventory_reference_before_named_day (y : Nat) (h : 1 ≤ y) :
    inventoryReferenceDate y < ⟨y, 5, 31⟩ := by
  show (y - 1) * 10000 + 12 * 100 + 31 < y * 10000 + 5 * 100 + 31
  have : y = (y - 1) + 1 := by omega
  rw [this]; simp; omega

/-! ## Base IX — conservation and renewal fund -/

/-- Source: DL 238/2008 [anexo] art. Base IX n.º 1 (vigor 1900-01-01). Fund share: 5 % of annual profits (milli-percent). -/
def fundRate : Rate := 5000

/-- Source: DL 238/2008 [anexo] art. Base IX n.º 1 (vigor 1900-01-01). Yearly allocation, in 10⁻⁵ cent: 5 % of profit; a
loss year (no "lucros") gives nothing. -/
def fundAllocation (annualProfit : Cents) : Int :=
  if annualProfit > 0 then scaled annualProfit fundRate else 0

/-- Source: DL 238/2008 [anexo] art. Base IX n.º 2 (vigor 1900-01-01). The fund may be invested in new acquisitions or other
useful use only with express authorisation of the minister for energy. -/
def fundOtherUseAllowed (expressMinisterialAuthorisation usefulForConcession : Bool) : Bool :=
  expressMinisterialAuthorisation && usefulForConcession

theorem fundAllocation_nonneg (p : Cents) : 0 ≤ fundAllocation p := by
  unfold fundAllocation scaled fundRate Cents at *; split <;> omega

theorem fundAllocation_mono (p q : Cents) (h : p ≤ q) : fundAllocation p ≤ fundAllocation q := by
  unfold fundAllocation scaled fundRate Cents at *; split <;> split <;> omega

/-! ## Base XI — characterisation document -/

/-- Source: DL 238/2008 [anexo] art. Base XI n.º 1 (vigor 1900-01-01). Maximum period: 120 days from the contract. -/
def characterisationDays : Nat := 120

/-- Source: DL 238/2008 [anexo] art. Base XI n.º 1 (vigor 1900-01-01). Last day to submit the document for approval. -/
def characterisationDeadline (contract : Date) : Date := contract.addDays characterisationDays

/-- Source: DL 238/2008 [anexo] art. Base XI n.º 1 (vigor 1900-01-01). Timely submission. -/
def characterisationTimely (contract submitted : Date) : Bool :=
  decide (submitted ≤ characterisationDeadline contract)

/-- Source: DL 238/2008 [anexo] art. Base XI n.º 3 (vigor 1900-01-01). Public access to the data is owed immediately once the
grantor has approved the document (and not before). -/
def publicAccessOwed (approved : Bool) : Bool := approved

/-! ## Base XVII — annual fee to the grantor -/

/-- Source: DL 238/2008 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). The fee is due in ordinal contract year `year`
(1 = first) iff `year ≥ 5` and at least 25 % of the pilot-zone area is occupied by pre-commercial or commercial projects.
The percentage is left to the contract. -/
def annualFeeDue (year : Nat) (occupiedArea totalArea : Nat) : Bool :=
  decide (5 ≤ year) && decide (4 * occupiedArea ≥ totalArea)

/-- Source: DL 238/2008 [anexo] art. Base XVII n.º 1 (vigor 1900-01-01). Fee amount: contract percentage `r` of revenue
(10⁻⁵ cent), when due. -/
def annualFee (year occupiedArea totalArea : Nat) (revenue : Cents) (r : Rate) : Int :=
  if annualFeeDue year occupiedArea totalArea then scaled revenue r else 0

/-- No fee in the first four years whatever the occupation. -/
theorem no_fee_first_four_years (y o t : Nat) (h : y < 5) : annualFeeDue y o t = false := by
  unfold annualFeeDue; simp; omega

/-- Below 25 % occupation no fee is ever due, even late in the term. -/
theorem no_fee_below_quarter (y o t : Nat) (h : 4 * o < t) : annualFeeDue y o t = false := by
  unfold annualFeeDue; simp; omega

/-! ## Base XIX — financial re-balancing -/

structure RebalanceCase where
  unilateralModification : Bool   -- n.º 1 a)
  forceMajeure : Bool             -- n.º 1 b)
  forceMajeureResolution : Bool   -- n.º 1 b) exception
  contractProvides : Bool         -- n.º 1 c)
  significantDirectEffect : Bool  -- n.º 2
  auditConfirms : Bool            -- n.º 4
  factInNotification : Bool       -- n.º 5
  deriving DecidableEq, Repr

/-- Source: DL 238/2008 [anexo] art. Base XIX n.º 1 (vigor 1900-01-01). Grounds for re-balancing. -/
def rebalanceGround (c : RebalanceCase) : Bool :=
  c.unilateralModification || (c.forceMajeure && !c.forceMajeureResolution) || c.contractProvides

/-- Source: DL 238/2008 [anexo] art. Base XIX n.º 2 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XIX n.º 4 (vigor 1900-01-01).
Source: DL 238/2008 [anexo] art. Base XIX n.º 5 (vigor 1900-01-01). Re-balancing is owed iff a ground exists, it directly
causes a significant cost increase or revenue loss, the grantor confirms after independent audit, and the fact was notified. -/
def rebalanceOwed (c : RebalanceCase) : Bool :=
  rebalanceGround c && c.significantDirectEffect && c.auditConfirms && c.factInNotification

/-- Source: DL 238/2008 [anexo] art. Base XIX n.º 3 (vigor 1900-01-01). First notice: within 30 days of the occurrence. -/
def rebalanceNoticeDeadline (occurrence : Date) : Date := occurrence.addDays 30

/-- Source: DL 238/2008 [anexo] art. Base XIX n.º 3 (vigor 1900-01-01). Timely first notice. -/
def rebalanceNoticeTimely (occurrence notice : Date) : Bool := decide (notice ≤ rebalanceNoticeDeadline occurrence)

/-- Source: DL 238/2008 [anexo] art. Base XIX n.º 7 (vigor 1900-01-01). Grantor shares benefits from activities outside the
contract object (e.g. Base I n.º 4) or from specific legislative changes, except tax and environmental law changes, that
directly affect revenue or costs of the new activities. -/
def grantorSharesBenefits (fromOtherActivities specificLegislativeChange taxOrEnvironmentalLaw directImpact : Bool) : Bool :=
  (fromOtherActivities || (specificLegislativeChange && !taxOrEnvironmentalLaw)) && directImpact

/-! ## Base XXIX — force majeure -/

inductive FMConsequence | rebalance | resolution
  deriving DecidableEq, Repr

/-- Source: DL 238/2008 [anexo] art. Base XXIX n.º 3 (vigor 1900-01-01). Exoneration only for obligations directly affected
and to the extent performance was actually prevented. -/
def fmExonerated (directlyAffected effectivelyPrevented : Bool) : Bool := directlyAffected && effectivelyPrevented

/-- Source: DL 238/2008 [anexo] art. Base XXIX n.º 3 (vigor 1900-01-01). Resolution if impossibility is definitive or
re-balancing is excessively onerous for the grantor; otherwise re-balancing. (n.º 4: decided by agreement, else arbitration.) -/
def fmConsequence (definitiveImpossibility excessivelyOnerous : Bool) : FMConsequence :=
  if definitiveImpossibility || excessivelyOnerous then .resolution else .rebalance

/-- Source: DL 238/2008 [anexo] art. Base XXIX n.º 6 (vigor 1900-01-01). Notice of a force-majeure event within 10 days. -/
def fmNoticeDeadline (event : Date) : Date := event.addDays 10

/-- Bases XIX n.º 1 b) and XXIX n.º 3 agree: a force-majeure case yields a re-balancing ground exactly when XXIX
does not lead to resolution (with no other ground present). -/
theorem fm_rebalance_consistent (d e : Bool) (c : RebalanceCase)
    (hfm : c.forceMajeure = true) (hu : c.unilateralModification = false) (hc : c.contractProvides = false)
    (hres : c.forceMajeureResolution = (fmConsequence d e == .resolution)) :
    rebalanceGround c = (fmConsequence d e == .rebalance) := by
  unfold rebalanceGround; rw [hu, hc, hfm, hres]
  unfold fmConsequence; cases d <;> cases e <;> decide

/-! ## Base XXIII — rescission by the grantor -/

structure RescissionFacts where
  graveOrRepeated : Bool              -- n.º 1 "de forma grave e ou reiterada"
  startDeadlineMissedImputable : Bool -- a)
  interruptedSince : Option Date      -- b) imputable interruption/abandonment; `none`: none
  oppositionToSupervision : Bool      -- c)
  refusalToMaintain : Bool            -- d)
  unpaidSince : Option Date           -- e) `none`: paid
  repeatedDisobedienceSanctionsIneffective : Bool -- f)
  unauthorisedTransfer : Bool         -- g)
  fraud : Bool                        -- h)
  forceMajeure : Bool                 -- n.º 2
  acceptedJustified : Bool            -- n.º 2
  insolvency : Bool                   -- n.º 3
  creditorsAllowedToTakeOver : Bool   -- n.º 3
  controlChangingCapitalTransfer : Bool -- n.º 4
  priorConsent : Bool                 -- n.º 4
  today : Date                        -- the day b) or e) ended, or the current day
  deriving DecidableEq, Repr

/-- Source: DL 238/2008 [anexo] art. Base XXIII n.º 1 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XXIII n.º 2 (vigor 1900-01-01).
The n.º 1 grounds (b and e need more than one year), committed gravely and/or repeatedly, unless due to force majeure
or accepted as justified. -/
def paragraph1Ground (f : RescissionFacts) : Bool :=
  f.graveOrRepeated && !f.forceMajeure && !f.acceptedJustified &&
  (f.startDeadlineMissedImputable ||
   f.interruptedSince.any (fun d => decide (Law.Prazos.addMonths d 12 < f.today)) ||
   f.oppositionToSupervision || f.refusalToMaintain ||
   f.unpaidSince.any (fun d => decide (Law.Prazos.addMonths d 12 < f.today)) ||
   f.repeatedDisobedienceSanctionsIneffective || f.unauthorisedTransfer || f.fraud)

/-- Source: DL 238/2008 [anexo] art. Base XXIII n.º 3 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XXIII n.º 4 (vigor 1900-01-01).
All rescission grounds: n.º 1, insolvency unless creditors are allowed to take over, change of control without consent. -/
def rescissionGround (f : RescissionFacts) : Bool :=
  paragraph1Ground f || (f.insolvency && !f.creditorsAllowedToTakeOver) ||
  (f.controlChangingCapitalTransfer && !f.priorConsent)

/-- Source: DL 238/2008 [anexo] art. Base XXIII n.º 6 (vigor 1900-01-01). Minimum cure period in a warning for merely culpable faults. -/
def minWarningDays : Nat := 90

/-- Source: DL 238/2008 [anexo] art. Base XXIII n.º 5 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XXIII n.º 6 (vigor 1900-01-01).
Rescission may be declared iff there is a ground, the concessionaire was heard, and, for merely culpable faults, a
warning with a cure period of at least 90 days expired without performance. -/
def rescissionMayBeDeclared (f : RescissionFacts) (heard merelyCulpable : Bool)
    (warningDays : Nat) (curePeriodExpired cured : Bool) : Bool :=
  rescissionGround f && heard &&
  (!merelyCulpable || (decide (warningDays ≥ minWarningDays) && curePeriodExpired && !cured))

/-- Source: DL 238/2008 [anexo] art. Base XXIII n.º 7 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XXIII n.º 8 (vigor 1900-01-01).
Effects: free reversion and loss of the Base IX fund, taking effect on written communication. -/
structure RescissionEffects where
  freeReversionToState : Bool
  fundForfeited : Bool
  effectiveOnCommunication : Bool
  deriving DecidableEq, Repr

/-- Source: DL 238/2008 [anexo] art. Base XXIII n.º 7 (vigor 1900-01-01). Effects of a declared rescission. -/
def rescissionEffects (declaredAndCommunicated : Bool) : RescissionEffects :=
  ⟨declaredAndCommunicated, declaredAndCommunicated, declaredAndCommunicated⟩

/-- Force majeure removes every n.º 1 ground, but not insolvency (n.º 3). -/
theorem fm_blocks_par1_not_insolvency (f : RescissionFacts) (h : f.forceMajeure = true)
    (hi : f.insolvency = true) (hc : f.creditorsAllowedToTakeOver = false) :
    paragraph1Ground f = false ∧ rescissionGround f = true := by
  unfold rescissionGround paragraph1Ground; simp [h, hi, hc]

/-- If no other n.º 1 fact is present, non-payment is a ground only from the day after the one on
which the year ends. -/
theorem nonpayment_threshold (f : RescissionFacts) (hg : f.graveOrRepeated = true)
    (hfm : f.forceMajeure = false) (hj : f.acceptedJustified = false)
    (ha : f.startDeadlineMissedImputable = false)
    (hb : ∀ s, f.interruptedSince = some s → ¬ Law.Prazos.addMonths s 12 < f.today)
    (hc : f.oppositionToSupervision = false) (hd : f.refusalToMaintain = false)
    (hf : f.repeatedDisobedienceSanctionsIneffective = false) (hgt : f.unauthorisedTransfer = false)
    (hh : f.fraud = false) (d : Date) (hn : f.unpaidSince = some d) :
    paragraph1Ground f = decide (Law.Prazos.addMonths d 12 < f.today) := by
  have hi : f.interruptedSince.any
      (fun s => decide (Law.Prazos.addMonths s 12 < f.today)) = false := by
    cases h : f.interruptedSince with
    | none => rfl
    | some s => simp [hb s h]
  simp [paragraph1Ground, hg, hfm, hj, ha, hc, hd, hf, hgt, hh, hn, hi]

/-- Unpaid since 10 January 2025: a ground from 11 January 2026 on. -/
example : [10, 11].map (fun d => paragraph1Ground ⟨true, false, none, false, false,
    some ⟨2025, 1, 10⟩, false, false, false, false, false, false, false, false, false,
    ⟨2026, 1, d⟩⟩) = [false, true] := by
  decide

/-! ## Base XXIV — sequestration -/

/-- Source: DL 238/2008 [anexo] art. Base XXIV n.º 1 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XXIV n.º 2 (vigor 1900-01-01).
Sequestration allowed iff (a) cessation/interruption with grave consequences or (b) grave deficiencies, occurring gravely
and repeatedly, for reasons imputable to the concessionaire. -/
def sequestrationAllowed (cessationWithGraveConsequences graveDeficiencies grave repeated imputable : Bool) : Bool :=
  (cessationWithGraveConsequences || graveDeficiencies) && grave && repeated && imputable

/-- Source: DL 238/2008 [anexo] art. Base XXIV n.º 5 (vigor 1900-01-01). The concessionaire may
opt for rescission if the sequestration is maintained six months after normal operation was
restored, once the last day of those months has passed. -/
def concessionaireMayRescind (stillSequestrated : Bool) (normalRestored today : Date) : Bool :=
  stillSequestrated && decide (Law.Prazos.addMonths normalRestored 6 < today)

/-- Restored on 14 January 2026: no option yet on 14 July. -/
example : [14, 15].map (fun d => concessionaireMayRescind true ⟨2026, 1, 14⟩ ⟨2026, 7, d⟩) =
    [false, true] := by
  decide

/-! ## Base XXV — redemption (resgate) -/

/-- Source: DL 238/2008 [anexo] art. Base XXV n.º 1 (vigor 1900-01-01). Start of the last third of the 45-year term, in months. -/
def lastThirdStartMonth : Nat := termMonths - termMonths / 3

/-- Source: DL 238/2008 [anexo] art. Base XXV n.º 1 (vigor 1900-01-01). Reading A: the redemption (at month `t` of the term)
falls in the last third, for public interest, at least 12 months after the notice of intent (month `notice`). -/
def resgateAllowedA (publicInterest : Bool) (notice t : Nat) : Bool :=
  publicInterest && decide (lastThirdStartMonth ≤ t) && decide (t < termMonths) && decide (notice + 12 ≤ t)

/-- Source: DL 238/2008 [anexo] art. Base XXV n.º 1 (vigor 1900-01-01). Reading B: the notice itself must also be given in
the last third. -/
def resgateAllowedB (publicInterest : Bool) (notice t : Nat) : Bool :=
  resgateAllowedA publicInterest notice t && decide (lastThirdStartMonth ≤ notice)

theorem lastThird_is_year_30 : lastThirdStartMonth = 30 * 12 := by decide

/-- Under reading A redemption can take effect at the start of year 31 (month 360); under reading B not before
month 372. They differ exactly for redemption dates in months 360–371 with notice before month 360. -/
theorem resgate_readings_differ :
    resgateAllowedA true 348 360 = true ∧ (∀ n, resgateAllowedB true n 371 = false) ∧
    (∀ n t, resgateAllowedB true n t = true → 372 ≤ t) := by
  refine ⟨by decide, ?_, ?_⟩
  · intro n; unfold resgateAllowedB resgateAllowedA lastThirdStartMonth termMonths termYears; simp; omega
  · intro n t h; unfold resgateAllowedB resgateAllowedA lastThirdStartMonth termMonths termYears at h
    simp at h; omega

/-- Under either reading, no redemption before month 360 of the term. -/
theorem no_resgate_before_last_third (n t : Nat) (h : t < 360) : resgateAllowedA true n t = false := by
  unfold resgateAllowedA lastThirdStartMonth termMonths termYears; simp; omega

/-! ## Base XXX — deliberations subject to approval; mortgage -/

inductive Deliberation
  | changeObject | capitalChange | transformMergeDissolve | bondIssue | subconcessionOrTransfer
  | cessationOfUse | other
  deriving DecidableEq, Repr

/-- Source: DL 238/2008 [anexo] art. Base XXX n.º 1 (vigor 1900-01-01). Deliberations needing the grantor's approval. -/
def needsApproval : Deliberation → Bool
  | .other => false
  | _ => true

/-- Source: DL 238/2008 [anexo] art. Base XXX n.º 4 (vigor 1900-01-01). Tacit approval after 60 days without express pronouncement. -/
def tacitApprovalDays : Nat := 60

/-- Source: DL 238/2008 [anexo] art. Base XXX n.º 3 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XXX n.º 4 (vigor 1900-01-01).
A deliberation is effective iff it needs no approval, or was expressly approved, or the sixtieth
day since the request has passed with no express pronouncement. -/
def deliberationEffective (d : Deliberation) (expresslyApproved expressPronouncement : Bool)
    (daysSinceRequest : Nat) : Bool :=
  !needsApproval d || expresslyApproved ||
  (!expressPronouncement && decide (tacitApprovalDays < daysSinceRequest))

/-- Silence does not approve on the sixtieth day. -/
example : [60, 61].map (deliberationEffective .bondIssue false false) = [false, true] := by
  decide

/-- Assets that a mortgage-backed financing could be for. The concession object (Base I) is the wave-energy pilot zone. -/
inductive FinancedAsset | pilotZoneWorks | marina
  deriving DecidableEq, Repr

/-- Modelling fact from Base I n.º 1: the concession establishment contains the pilot zone and its support facilities;
there is no marina. -/
def inConcession : FinancedAsset → Bool
  | .pilotZoneWorks => true
  | .marina => false

/-- Source: DL 238/2008 [anexo] art. Base XXX n.º 2 (vigor 1900-01-01). Literal reading: mortgage on works in the concession
area allowed iff the minister authorises and it secures financing for the construction, equipment, promotion and
commercialisation of the marina. -/
def mortgagePermittedLiteral (ministerAuthorises : Bool) (asset : FinancedAsset) : Bool :=
  ministerAuthorises && inConcession asset && asset == .marina

/-- Source: DL 238/2008 [anexo] art. Base XXX n.º 2 (vigor 1900-01-01). Corrective reading: "marina" read as the concession's
own works. -/
def mortgagePermittedCorrective (ministerAuthorises : Bool) (asset : FinancedAsset) : Bool :=
  ministerAuthorises && inConcession asset

/-- With "marina" taken to the letter no mortgage meets Base XXX n.º 2. It shows that the word is
wrong, not that a mortgage can never be authorised. -/
theorem mortgagePermittedLiteral_eq_false (m : Bool) (a : FinancedAsset) :
    mortgagePermittedLiteral m a = false := by
  cases m <;> cases a <;> decide

theorem hypotheca_possible_corrective : mortgagePermittedCorrective true .pilotZoneWorks = true := by decide

/-! ## Base XXXV — arbitration -/

/-- Source: DL 238/2008 [anexo] art. Base XXXV n.º 2 (vigor 1900-01-01). The tribunal has three members. -/
def arbitrators : Nat := 3

/-- Source: DL 238/2008 [anexo] art. Base XXXV n.º 3 (vigor 1900-01-01). Respondent names its arbitrator and files its defence
within 20 days of receiving the request. -/
def defenceDeadline (receipt : Date) : Date := receipt.addDays 20

/-- Source: DL 238/2008 [anexo] art. Base XXXV n.º 4 (vigor 1900-01-01). The two party arbitrators choose the third within 10 days. -/
def thirdArbitratorDeadline (bothNamed : Date) : Date := bothNamed.addDays 10

inductive ThirdAppointer | partyArbitrators | presidentRelacao
  deriving DecidableEq, Repr

/-- Source: DL 238/2008 [anexo] art. Base XXXV n.º 4 (vigor 1900-01-01). Who appoints the third arbitrator. -/
def thirdAppointer (agreedWithin10Days : Bool) : ThirdAppointer :=
  if agreedWithin10Days then .partyArbitrators else .presidentRelacao

/-- Calendar-month addition with end-of-month clamping (helper). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  let y := t.y + z / 12
  let m := z % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DL 238/2008 [anexo] art. Base XXXV n.º 5 (vigor 1900-01-01). Source: DL 238/2008 [anexo] art. Base XXXV n.º 7 (vigor 1900-01-01).
The tribunal is constituted when the third arbitrator accepts and tells both parties; the award is due within six months
of constitution unless the parties agree otherwise (`agreedMonths`). The award is final and unappealable. -/
def awardDeadline (constitution : Date) (agreedMonths : Option Nat) : Date :=
  addMonths constitution (agreedMonths.getD 6)

example : awardDeadline ⟨2009, 8, 31⟩ none = ⟨2010, 2, 28⟩ := by decide

end Law.Acts.DL_238_2008.P007
