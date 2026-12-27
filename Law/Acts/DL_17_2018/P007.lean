import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 17/2018 (agências de viagens e turismo, viagens organizadas): arts. 2, 7-9, 22-27, 29, 30, 37-40, 45, 48

## Articles formalized
* art. 2: classification of a combination of travel services as «viagem organizada» (n.º 1 p), n.ºs 2 and 3) or
  «serviços de viagem conexos» (n.º 1 n), n.ºs 2 and 4); «viajante» (n.º 1 q)).
* art. 7: instruction of the mera comunicação prévia (n.ºs 2-3), five-day payment notice (n.º 5), start of activity
  (n.º 6).
* art. 8: 30-day period to communicate changes (n.º 3); the 750 € registration fee and the count of its automatic
  1 March updates (n.º 4).
* art. 9: irregularities published in the RNAVT (n.º 1) and the grounds for immediate cancellation (n.º 2).
* art. 22: assignment of the package contract (seven days, written notice, cost cap).
* art. 23: price increase (cumulative conditions, 20 days, durable medium, the 8 % threshold, price reduction).
* art. 24: alteration of other terms, the traveller's options and the 14-day refund.
* art. 25: rescission by the traveller (contractual / default fee, zero fee on unavoidable circumstances, refund).
* art. 26: 14-day right of withdrawal for off-premises contracts, excluded at fair stands.
* art. 27: rescission by the agency (grounds, notice deadlines by trip length, refund, who is liable).
* art. 29: price reduction, compensation and its exceptions, netting against EU-regulation compensation, two-year
  prescription.
* art. 30: assistance, the assistance fee cap, the three-night accommodation cap and its exceptions.
* art. 37: FGVT minimum amount and which claims it covers.
* arts. 38-39: FGVT financing (2 500 € single contribution, additional contribution below 3 M€ up to 4 M€, 30 days),
  activation (three titles, 10-day notice, 15-day reposition, 60-day request deadline, deemed observance).
* art. 40: Comissão Arbitral (10 days to convene, 20 days to deliberate, majority of those present, casting vote).
* art. 45: ASAE precautionary measures and the cancellation consequences (n.ºs 3-4).
* art. 48: accessory sanctions (suspension at most two years).

Triaged: art. 53 (spent one-year reassessment duty; art. 55 entry into force 2018-07-01).

## Modelling choices and readings
* Periods are elapsed whole days (`Nat`) from the trigger the article names; "até N dias antes da partida" is
  `N ≤ daysBefore`; "no prazo de N dias" is `elapsed ≤ N`; "prazo máximo de N dias" likewise.
* Art. 27 n.º 2: trip length is measured in hours. "Inferior a dois dias" is `< 48 h`, "dois a seis dias" is
  `48 h ≤ d ≤ 144 h`, "superior a seis dias" is `> 144 h`; the three cases partition all lengths.
* Art. 2: the service types present are four Booleans (transport, accommodation, car rental, other tourist services);
  "pelo menos dois tipos diferentes" counts them. Judgments ("proporção significativa", "característica essencial",
  "a título ocasional", "grupo limitado") are Boolean inputs.
* Money in cents. Art. 23 n.º 4 "exceder 8 %" is `100 · increase > 8 · total`. Art. 25 n.º 3's default fee is clamped
  at 0 (the text does not contemplate savings above the price).
* Art. 8 n.º 4: the update index and its rounding are outside the text; only the update count is computed (first update
  on 2019-03-01, the first 1 March after entry into force on 2018-07-01 per art. 55).
* Art. 29 n.º 4 "deduzidas uma da outra": the amount due under this DL is the excess over the EU-regulation amount; the
  total received is then the larger of the two (`art29_total_is_max`).
* Art. 29 n.º 5: the start of the two-year period is not stated; it is an input date. The claim is
  in time up to the corresponding day, included (`Law.Prazos.addMonths`), and an end on a Sunday or
  holiday passes to the next working day (Código Civil, arts. 279 e) and 296, `passaFim`). The
  other reading: a prescription is a duration, and its end does not pass.
* Art. 26: the article does not state when the 14 days start; the elapsed days are an input.
* Art. 38 n.º 2: the additional contribution per turnover band is in anexo I, which the DB gives only as
  "ver documento original"; the amount is a parameter.

## Notes (not findings)
* Art. 38 n.º 2 tops up only below 3 M€, while art. 37 n.º 3 sets the minimum at 4 M€: a fund between the two is below
  its stated minimum with no top-up (`fgvt_band_below_minimum_no_topup`). This is a deliberate hysteresis band.
* Art. 39 n.º 5 deems the 60-day period observed whenever a complaint was lodged, without saying by when. Literal
  reading: any complaint suffices; purposive reading: a complaint within the 60 days. They differ
  (`art39_n5_readings_differ`); `art39RequestTimely` takes the reading as an input.
* Art. 25 n.º 7 sets the 14-day refund only for n.ºs 1-3; the n.º 4 case is read as a special case of n.º 1 with a
  zero fee, so the 14 days apply.
* Art. 30 n.º 6 speaks of "a limitação dos custos prevista no n.º 3"; n.º 3 limits nights, read as that limit.
* Art. 27 n.º 4 conditions the refund on the agency having met n.ºs 2-3; read as describing the lawful rescission.
* Art. 9 n.º 2 b): the start of the five-day period is not stated; elapsed days from the duty to deliver are an input.

## Findings
* `fgvt_reposition_cancellation_conflict`, `art45_n4_d_idle_given_art9`: depends on the reading. For
  the agency that does not repay the FGVT within the 15 days of art. 39 n.º 3, art. 9 n.º 2 d) says
  that Turismo de Portugal «cancela, de imediato, a inscrição no RNAVT»; art. 45 n.º 1 d) lets ASAE
  suspend the activity for the same fact, and n.º 4 says that «O não cumprimento do disposto nas
  alíneas d) e f) do n.º 1, no prazo de 30 dias, implica o cancelamento imediato da inscrição».
  - the 30 days are a period to cure the fault: art. 9 already requires the cancellation while
    art. 45 still allows the repayment;
  - the 30 days only add a ground for cancellation, after ASAE's measure, and leave art. 9 n.º 2 d)
    untouched: for d) the added ground has no effect of its own (`art45_n4_d_idle_given_art9`), but
    it has one for f). No defect.

## Left out
* Art. 53 (one-off reassessment of the FGVT regime, period expired on 2019-07-01): triaged.
-/

namespace Law.Acts.DL_17_2018.P007

open Law

/-! ## Art. 2: viagem organizada and serviços de viagem conexos -/

/-- The travel services in a combination and the facts art. 2 turns on. -/
structure Combination where
  transport : Bool
  accommodation : Bool
  carRental : Bool
  otherTourist : Bool
  /-- n.º 1 p) i): combined by a single trader before a single contract for all services. -/
  singleTraderSingleContract : Bool
  /-- n.º 1 p) ii) 1): bought at a single point of sale and chosen before the traveller agrees to pay. -/
  singlePointChosenBeforePay : Bool
  /-- n.º 1 p) ii) 2): offered, sold or invoiced at a global price. -/
  globalPrice : Bool
  /-- n.º 1 p) ii) 3): advertised or sold as «viagem organizada» or similar. -/
  advertisedAsPackage : Bool
  /-- n.º 1 p) ii) 4): combined after a contract letting the traveller choose among a selection. -/
  selectionContract : Bool
  /-- n.º 1 p) ii) 5): linked online booking with name, payment data and e-mail transmitted. -/
  linkedOnlineDataTransmitted : Bool
  /-- Hours between confirmation of the first booking and the last contract (n.º 1 n) ii), p) ii) 5)). -/
  hoursToLastContract : Nat
  /-- n.º 1 n): separate contracts with different providers. -/
  separateContracts : Bool
  /-- n.º 1 n) i): separate selection and payment facilitated on one visit / contact. -/
  facilitatedSameVisit : Bool
  /-- n.º 1 n) ii): targeted facilitation of an additional service with another trader. -/
  facilitatedTargeted : Bool
  /-- n.º 2 a). -/
  durationHours : Nat
  overnightIncluded : Bool
  /-- n.º 2 b): agency acts as mere intermediary for separate services requested by the client. -/
  mereIntermediary : Bool
  /-- n.º 2 c): occasional, non-profit, limited group. -/
  occasionalNonProfitLimited : Bool
  /-- n.º 2 d). -/
  businessTravelAgreement : Bool
  /-- n.ºs 3 a) and 4: the other tourist services are not a significant proportion of the value. -/
  otherNotSignificant : Bool
  /-- n.ºs 3 a) and 4: not advertised as, nor otherwise, an essential feature. -/
  otherNotEssential : Bool
  /-- n.º 3 b): the other tourist services chosen and bought only after a main service began. -/
  otherChosenAfterStart : Bool

/-- Number of the three "main" service types (art. 2 n.º 1 m) i)-iii)). -/
def mainTypes (c : Combination) : Nat :=
  (if c.transport then 1 else 0) + (if c.accommodation then 1 else 0) + (if c.carRental then 1 else 0)

/-- Number of different service types present (art. 2 n.º 1 m)). -/
def typeCount (c : Combination) : Nat := mainTypes c + (if c.otherTourist then 1 else 0)

/-- Source: DL 17/2018 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The four general exclusions from both notions. -/
def generalExclusion (c : Combination) : Bool :=
  (decide (c.durationHours < 24) && !c.overnightIncluded) || c.mereIntermediary ||
    c.occasionalNonProfitLimited || c.businessTravelAgreement

/-- Source: DL 17/2018 [decreto] art. 2 n.º 3 (vigor 1900-01-01). One main type plus ancillary tourist services is not a package. -/
def packageAncillaryExclusion (c : Combination) : Bool :=
  decide (mainTypes c = 1) && c.otherTourist &&
    ((c.otherNotSignificant && c.otherNotEssential) || c.otherChosenAfterStart)

/-- Source: DL 17/2018 [decreto] art. 2 n.º 1 p) (vigor 1900-01-01). Package: two or more types, combined under i) or one of ii) 1)-5), and no exclusion (n.ºs 2, 3). -/
def isPackage (c : Combination) : Bool :=
  decide (2 ≤ typeCount c) &&
    (c.singleTraderSingleContract || c.singlePointChosenBeforePay || c.globalPrice ||
      c.advertisedAsPackage || c.selectionContract ||
      (c.linkedOnlineDataTransmitted && decide (c.hoursToLastContract ≤ 24))) &&
    !generalExclusion c && !packageAncillaryExclusion c

/-- Source: DL 17/2018 [decreto] art. 2 n.º 4 (vigor 1900-01-01). One main type plus non-significant, non-essential tourist services is not a linked arrangement. -/
def linkedAncillaryExclusion (c : Combination) : Bool :=
  decide (mainTypes c = 1) && c.otherTourist && c.otherNotSignificant && c.otherNotEssential

/-- Source: DL 17/2018 [decreto] art. 2 n.º 1 n) (vigor 1900-01-01). Linked travel arrangement: two or more types, not a package, separate contracts, facilitated under i) or ii) (≤ 24 h). -/
def isLinked (c : Combination) : Bool :=
  decide (2 ≤ typeCount c) && !isPackage c && c.separateContracts &&
    (c.facilitatedSameVisit || (c.facilitatedTargeted && decide (c.hoursToLastContract ≤ 24))) &&
    !generalExclusion c && !linkedAncillaryExclusion c

/-- Source: DL 17/2018 [decreto] art. 2 n.º 1 q) (vigor 1900-01-01). A traveller is anyone not covered by a general business-travel agreement. -/
def isTraveller (coveredByBusinessAgreement : Bool) : Bool := !coveredByBusinessAgreement

theorem package_linked_exclusive (c : Combination) : ¬ (isPackage c = true ∧ isLinked c = true) := by
  intro ⟨h1, h2⟩
  simp [isLinked, h1] at h2

/-- A day trip of exactly 24 hours without overnight stay is not excluded by n.º 2 a); 23 hours is. -/
theorem duration_boundary (c : Combination) (h : c.overnightIncluded = false) (hm : c.mereIntermediary = false)
    (ho : c.occasionalNonProfitLimited = false) (hb : c.businessTravelAgreement = false) :
    generalExclusion { c with durationHours := 24 } = false ∧ generalExclusion { c with durationHours := 23 } = true := by
  simp [generalExclusion, h, hm, ho, hb]

/-- n.º 3 b) (ancillary services bought after the start) has no counterpart in n.º 4: such a combination is excluded
  from packages but can still be a linked arrangement. -/
theorem after_start_not_package_but_linked :
    ∃ c : Combination, isPackage c = false ∧ isLinked c = true ∧ c.otherChosenAfterStart = true := by
  refine ⟨⟨true, false, false, true, true, false, false, false, false, false, 0, true, true, false,
    72, true, false, false, false, false, false, true⟩, by decide, by decide, rfl⟩

/-! ## Art. 7: mera comunicação prévia -/

/-- Source: DL 17/2018 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Instruction elements a)-e); a)-c) may be replaced by a declaration with their web address when online (n.º 3). -/
def art7Instructed (registryExtract tradeName insurance fgvtProof feeProof : Bool)
    (onlineDeclarationForAtoC : Bool) : Bool :=
  ((registryExtract && tradeName && insurance) || onlineDeclarationForAtoC) && fgvtProof && feeProof

/-- Source: DL 17/2018 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Days within which Turismo de Portugal notifies an applicant who has not paid the art. 8 n.º 4 fee. -/
def art7PaymentNoticeDays : Nat := 5

/-- Source: DL 17/2018 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Whether the payment notice is due and was sent in time. -/
def art7PaymentNoticeOk (paidBefore : Bool) (noticeDay : Option Nat) : Bool :=
  paidBefore || match noticeDay with
    | some d => decide (d ≤ art7PaymentNoticeDays)
    | none => false

/-- Source: DL 17/2018 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Activity may start once the communication is regular and the fee is paid. -/
def art7MayStart (regularCommunication feePaid : Bool) : Bool := regularCommunication && feePaid

/-! ## Art. 8: RNAVT -/

/-- Source: DL 17/2018 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Changes a)-e) are communicated within 30 days of occurring. -/
def art8ChangeCommunicatedInTime (daysAfterChange : Nat) : Bool := decide (daysAfterChange ≤ 30)

/-- Source: DL 17/2018 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Base registration fee, 750,00 €, in cents. -/
def art8BaseFee : Cents := 75000

/-- Source: DL 17/2018 [decreto] art. 55 (vigor 1900-01-01). Entry into force, 2018-07-01. -/
def entryIntoForce : Date := ⟨2018, 7, 1⟩

/-- Source: DL 17/2018 [decreto] art. 8 n.º 4 (vigor 1900-01-01). Number of automatic 1 March updates applied on date `t` (on or after entry into force). -/
def art8UpdatesBy (t : Date) : Nat :=
  if t < entryIntoForce then 0
  else if 3 ≤ t.m then t.y - 2018 else t.y - 2019

/-- Source: DL 17/2018 [decreto] art. 8 n.º 4 (vigor 1900-01-01). One update step: previous fee times (1 + IPC variation), exact, in 10⁻⁵ cent (rounding not stated). -/
def art8UpdateStep (prev : Cents) (ipcVariation : Rate) : Int := prev * (100000 + ipcVariation)

theorem art8_updates_examples :
    art8UpdatesBy ⟨2019, 2, 28⟩ = 0 ∧ art8UpdatesBy ⟨2019, 3, 1⟩ = 1 ∧ art8UpdatesBy ⟨2026, 12, 9⟩ = 8 := by
  decide

/-! ## Art. 9: publicity and cancellation -/

/-- Source: DL 17/2018 [decreto] art. 39 n.º 3 (vigor 1900-01-01). The agency failed to repay the FGVT within 15 days of the payment by the fund. -/
def fgvtRepositionFailed (fundPaid repaid : Bool) (daysSinceFundPayment : Nat) : Bool :=
  fundPaid && !repaid && decide (15 < daysSinceFundPayment)

/-- Facts on an agency relevant to arts. 9 and 45. -/
structure AgencyState where
  unreportedCessionOrClosure : Bool
  daysInactive : Nat
  inactivityJustified : Bool
  guaranteeProofMissing : Bool
  daysProofMissing : Nat
  fundPaid : Bool
  repaid : Bool
  daysSinceFundPayment : Nat
  seriousIrregularity : Bool
  insolventWithoutPlan : Bool
  dissolved : Bool
  noValidInsurance : Bool
  additionalContributionUnpaid : Bool

/-- Source: DL 17/2018 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Irregularity to be published in the RNAVT while it lasts (list not exhaustive: "nomeadamente"). -/
def art9Publish (s : AgencyState) : Bool :=
  s.unreportedCessionOrClosure || (decide (90 < s.daysInactive) && !s.inactivityJustified) ||
    s.guaranteeProofMissing || fgvtRepositionFailed s.fundPaid s.repaid s.daysSinceFundPayment ||
    s.seriousIrregularity

/-- Source: DL 17/2018 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Immediate cancellation of the registration. -/
def art9Cancel (s : AgencyState) : Bool :=
  s.insolventWithoutPlan || s.dissolved || (s.guaranteeProofMissing && decide (5 < s.daysProofMissing)) ||
    s.noValidInsurance || fgvtRepositionFailed s.fundPaid s.repaid s.daysSinceFundPayment

/-! ## Art. 45: ASAE precautionary measures -/

/-- Source: DL 17/2018 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Grounds for temporary suspension / closure. -/
def art45Grounds (s : AgencyState) : Bool :=
  s.insolventWithoutPlan || (decide (90 < s.daysInactive) && !s.inactivityJustified) || s.noValidInsurance ||
    fgvtRepositionFailed s.fundPaid s.repaid s.daysSinceFundPayment || s.seriousIrregularity ||
    s.additionalContributionUnpaid

/-- Source: DL 17/2018 [decreto] art. 45 n.º 2 (vigor 1900-01-01). The measure also needs a reasoned risk of serious harm. -/
def art45MeasureAllowed (s : AgencyState) (seriousHarmRisk : Bool) : Bool := art45Grounds s && seriousHarmRisk

/-- Source: DL 17/2018 [decreto] art. 45 n.º 4 (vigor 1900-01-01). Cancellation when ground d) or f) is not cured within 30 days (of the measure). -/
def art45n4Cancel (s : AgencyState) (daysSinceMeasure : Nat) : Bool :=
  (fgvtRepositionFailed s.fundPaid s.repaid s.daysSinceFundPayment || s.additionalContributionUnpaid) &&
    decide (30 < daysSinceMeasure)

/-- Source: DL 17/2018 [decreto] art. 45 n.º 4 (vigor 1900-01-01). Cure-period reading: for d)/f) alone, cancellation is barred while the 30 days run. -/
def art45n4CurePeriodRunning (s : AgencyState) (daysSinceMeasure : Nat) : Bool :=
  (fgvtRepositionFailed s.fundPaid s.repaid s.daysSinceFundPayment || s.additionalContributionUnpaid) &&
    decide (daysSinceMeasure ≤ 30)

/-- Source: DL 17/2018 [decreto] art. 45 n.º 3 (vigor 1900-01-01). No valid insurance: ASAE informs Turismo de Portugal for cancellation. -/
def art45InformForCancellation (s : AgencyState) : Bool := s.noValidInsurance

/-- Art. 45 n.º 3 agrees with art. 9 n.º 2 c). -/
theorem art45_n3_consistent (s : AgencyState) : art45InformForCancellation s = true → art9Cancel s = true := by
  intro h; simp [art45InformForCancellation] at h; simp [art9Cancel, h]

/-- Finding that depends on the reading: if the 30 days of art. 45 n.º 4 are a period to cure, an
agency 20 days past the FGVT payment without repaying, 4 days into ASAE's measure, must already be
cancelled under art. 9 n.º 2 d) while art. 45 still gives time to cure. No defect if n.º 4 only adds
a ground for cancellation. -/
theorem fgvt_reposition_cancellation_conflict :
    ∃ s : AgencyState, ∃ d : Nat, art9Cancel s = true ∧ art45n4CurePeriodRunning s d = true ∧
      art45n4Cancel s d = false := by
  refine ⟨⟨false, 0, false, false, 0, true, false, 20, false, false, false, false, false⟩, 4, ?_, ?_, ?_⟩ <;> decide

/-- On the other reading, in which art. 45 n.º 4 only adds a ground, it brings no cancellation for
d) beyond art. 9 n.º 2 d). -/
theorem art45_n4_d_idle_given_art9 (s : AgencyState) (d : Nat) (hf : s.additionalContributionUnpaid = false) :
    art45n4Cancel s d = true → art9Cancel s = true := by
  intro h
  unfold art45n4Cancel at h
  rw [hf, Bool.or_false] at h
  have h1 := ((Bool.and_eq_true _ _).mp h).1
  simp [art9Cancel, h1]

/-! ## Art. 22: assignment -/

/-- Source: DL 17/2018 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The traveller may assign to a person meeting all conditions, on written notice at least seven days before departure. -/
def art22AssignmentAllowed (assigneeMeetsConditions writtenNotice : Bool) (daysBeforeDeparture : Nat) : Bool :=
  assigneeMeetsConditions && writtenNotice && decide (7 ≤ daysBeforeDeparture)

/-- Source: DL 17/2018 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Chargeable assignment costs: proven, and at most the costs actually borne by the agency. -/
def art22ChargeableCosts (claimed actualBorne : Cents) (proven : Bool) : Cents :=
  if proven then max 0 (min claimed actualBorne) else 0

theorem art22_costs_le_actual (c a : Int) (p : Bool) (ha : 0 ≤ a) : art22ChargeableCosts c a p ≤ a := by
  unfold art22ChargeableCosts
  split
  · exact Int.max_le.mpr ⟨ha, Int.min_le_right _ _⟩
  · exact ha

/-! ## Art. 23: price increase -/

/-- Facts on a proposed price increase. -/
structure PriceIncrease where
  contractProvidesWithRules : Bool
  contractGivesReductionRight : Bool
  /-- n.º 2 b): results directly from fuel/energy, third-party taxes or exchange rates. -/
  directCause : Bool
  daysBeforeDeparture : Nat
  /-- n.º 3: clear notice with justification and calculation on a durable medium. -/
  notifiedDurable : Bool
  increase : Cents
  totalPrice : Cents

/-- Source: DL 17/2018 [decreto] art. 23 n.º 2 (vigor 1900-01-01). Cumulative conditions and the 20-day limit, plus the n.º 3 notice; otherwise n.º 1 bars any increase. -/
def art23IncreaseAllowed (p : PriceIncrease) : Bool :=
  p.contractProvidesWithRules && p.contractGivesReductionRight && p.directCause &&
    decide (20 ≤ p.daysBeforeDeparture) && p.notifiedDurable

/-- Source: DL 17/2018 [decreto] art. 23 n.º 4 (vigor 1900-01-01). An increase above 8 % of the total price triggers art. 24 n.ºs 2-6. -/
def art23AboveEightPercent (p : PriceIncrease) : Bool := decide (8 * p.totalPrice < 100 * p.increase)

/-- Source: DL 17/2018 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Price reduction for cost decreases, less actual administrative expenses. -/
def art23Reduction (costDecrease adminExpenses : Cents) : Cents := max 0 (costDecrease - adminExpenses)

/-- Exactly 8 % does not trigger the art. 24 rights; any cent above does. -/
theorem art23_eight_percent_boundary :
    art23AboveEightPercent ⟨true, true, true, 30, true, 8000, 100000⟩ = false ∧
    art23AboveEightPercent ⟨true, true, true, 30, true, 8001, 100000⟩ = true := by decide

/-! ## Art. 24: alteration of other terms -/

/-- Source: DL 17/2018 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Unilateral alteration only if foreseen in the contract, insignificant and notified on a durable medium. -/
def art24MinorAlterationAllowed (foreseen insignificant notified : Bool) : Bool :=
  foreseen && insignificant && notified

/-- Source: DL 17/2018 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Events giving the traveller the choice to accept or rescind without penalty. -/
def art24TravellerOptions (significantChange specialReqUnmet : Bool) (p : PriceIncrease) : Bool :=
  significantChange || specialReqUnmet || art23AboveEightPercent p

/-- Source: DL 17/2018 [decreto] art. 24 n.º 6 (vigor 1900-01-01). On rescission without accepting a substitute, full refund within 14 days. -/
def art24RefundInTime (rescinded acceptedSubstitute : Bool) (daysToRefund : Nat) : Bool :=
  !(rescinded && !acceptedSubstitute) || decide (daysToRefund ≤ 14)

/-! ## Art. 25: rescission by the traveller -/

/-- Source: DL 17/2018 [decreto] art. 25 n.ºs 2-4 (vigor 1900-01-01). Rescission fee: zero on unavoidable circumstances at destination; else the contractual fee; else price less savings and revenues. -/
def art25Fee (unavoidableAtDestination : Bool) (contractFee : Option Cents) (price savings revenues : Cents) : Cents :=
  if unavoidableAtDestination then 0
  else match contractFee with
    | some f => f
    | none => max 0 (price - savings - revenues)

/-- Source: DL 17/2018 [decreto] art. 25 n.ºs 5, 7 (vigor 1900-01-01). Refund: payments less the fee, within 14 days. -/
def art25Refund (paid fee : Cents) : Cents := paid - fee

/-- Source: DL 17/2018 [decreto] art. 25 n.º 7 (vigor 1900-01-01). Refund deadline, 14 days after rescission. -/
def art25RefundInTime (daysToRefund : Nat) : Bool := decide (daysToRefund ≤ 14)

theorem art25_default_fee_le_price (p s r : Int) (hs : 0 ≤ s) (hr : 0 ≤ r) (hp : 0 ≤ p) (u : Bool) :
    art25Fee u none p s r ≤ p := by
  unfold art25Fee
  split
  · exact hp
  · exact Int.max_le.mpr ⟨hp, by omega⟩

theorem art25_unavoidable_full_refund (paid p s r : Cents) (f : Option Cents) :
    art25Refund paid (art25Fee true f p s r) = paid := by simp [art25Refund, art25Fee]

/-! ## Art. 26: withdrawal -/

/-- Source: DL 17/2018 [decreto] art. 26 (vigor 1900-01-01). Withdrawal without reasons within 14 days for off-premises contracts, except at identified agency stands at tourism fairs. -/
def art26Withdrawal (offPremises fairStand : Bool) (daysElapsed : Nat) : Bool :=
  offPremises && !fairStand && decide (daysElapsed ≤ 14)

/-! ## Art. 27: rescission by the agency -/

/-- Source: DL 17/2018 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Latest notice, in hours before the start, for too few participants, by trip length in hours. -/
def art27NoticeHours (tripHours : Nat) : Nat :=
  if 144 < tripHours then 20 * 24 else if 48 ≤ tripHours then 7 * 24 else 48

/-- Source: DL 17/2018 [decreto] art. 27 n.ºs 1-3 (vigor 1900-01-01). Lawful rescission: too few participants with notice by the contractual and statutory limits, or unavoidable circumstances notified before the start. -/
def art27RescissionLawful (tooFew unavoidable : Bool) (contractNoticeHours tripHours noticeHoursBefore : Nat)
    (notifiedWithoutUndueDelay : Bool) : Bool :=
  (tooFew && decide (contractNoticeHours ≤ noticeHoursBefore) &&
      decide (art27NoticeHours tripHours ≤ noticeHoursBefore)) ||
    (unavoidable && notifiedWithoutUndueDelay && decide (0 < noticeHoursBefore))

/-- Source: DL 17/2018 [decreto] art. 27 n.ºs 4-5 (vigor 1900-01-01). Full refund, no extra compensation, within 14 days. -/
def art27RefundInTime (daysToRefund : Nat) : Bool := decide (daysToRefund ≤ 14)

/-- Source: DL 17/2018 [decreto] art. 27 n.ºs 6-7 (vigor 1900-01-01). Organiser liable for the refund in case b), retailer jointly; in case a) the general rule (the contracting agency). -/
def art27OrganiserLiable (unavoidable : Bool) : Bool := unavoidable

theorem art27_notice_monotone (a b : Nat) (h : a ≤ b) : art27NoticeHours a ≤ art27NoticeHours b := by
  unfold art27NoticeHours; split <;> split <;> (try split) <;> (try split) <;> omega

/-- Cliff: one more hour of trip (47 h to 48 h) raises the notice from 48 hours to 7 days. -/
theorem art27_cliff_48h : art27NoticeHours 47 = 48 ∧ art27NoticeHours 48 = 168 := by decide

/-! ## Art. 29: reduction and compensation -/

/-- Source: DL 17/2018 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Price reduction during non-conformity unless the agency proves it is imputable to the traveller. -/
def art29ReductionRight (nonConformity imputableTraveller : Bool) : Bool := nonConformity && !imputableTraveller

/-- Source: DL 17/2018 [decreto] art. 29 n.º 2 (vigor 1900-01-01). Compensation unless the agency proves a), b) (unconnected third party and unforeseeable or unavoidable) or c). -/
def art29CompensationRight (nonConformity imputableTraveller thirdParty unforeseeableOrUnavoidable
    unavoidableCircumstances : Bool) : Bool :=
  nonConformity && !(imputableTraveller || (thirdParty && unforeseeableOrUnavoidable) || unavoidableCircumstances)

/-- Source: DL 17/2018 [decreto] art. 29 n.º 4 (vigor 1900-01-01). Amount due under this DL after deducting EU-regulation compensation. -/
def art29NetDue (underDL underEU : Cents) : Cents := max 0 (underDL - underEU)

/-- Source: DL 17/2018 [decreto] art. 29 n.º 5 (vigor 1900-01-01). The claim is in time up to the
end of the two years from their start, the last day included, passed from a Sunday or holiday. -/
def art29ClaimInTime (start t : Date) : Bool :=
  decide (t ≤ Law.Prazos.passaFim (Law.Prazos.addMonths start 24))

/-- The last day counts: Tuesday, 10 March 2026. Sunday, 8 March, passes to Monday the 9th. -/
example :
    [10, 11].map (fun d => art29ClaimInTime ⟨2024, 3, 10⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    [9, 10].map (fun d => art29ClaimInTime ⟨2024, 3, 8⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide +kernel

theorem art29_total_is_max (a b : Int) : b + art29NetDue a b = max a b := by
  unfold art29NetDue
  show b + max (0 : Int) (a - b) = max a b
  omega

/-! ## Art. 30: assistance -/

/-- Source: DL 17/2018 [decreto] art. 30 n.º 2 (vigor 1900-01-01). Assistance fee: only if the difficulty was caused deliberately or negligently, and at most the actual costs. -/
def art30AssistanceFee (causedByTraveller : Bool) (asked actualCosts : Cents) : Cents :=
  if causedByTraveller then max 0 (min asked actualCosts) else 0

/-- Source: DL 17/2018 [decreto] art. 30 n.ºs 3, 5-7 (vigor 1900-01-01). Nights of accommodation the organiser must cover when return is impossible: capped at 3 (or a longer EU period), uncapped for notified vulnerable travellers (≥ 48 h before) or when the carrier cannot invoke the circumstances. -/
def art30NightsCovered (needed euNights : Nat) (vulnerable : Bool) (hoursNotifiedBefore : Nat)
    (carrierCanInvoke : Bool) : Nat :=
  if (vulnerable && decide (48 ≤ hoursNotifiedBefore)) || !carrierCanInvoke then needed
  else min needed (max 3 euNights)

theorem art30_cap (n e h : Nat) : art30NightsCovered n e false h true ≤ max 3 e := by
  simp only [art30NightsCovered, Bool.false_and, Bool.not_true, Bool.or_false]
  exact Nat.min_le_right _ _

/-- Cliff: a vulnerable traveller notified 47 hours before gets 3 nights out of 10, notified 48 hours before all 10. -/
theorem art30_notice_cliff :
    art30NightsCovered 10 0 true 47 true = 3 ∧ art30NightsCovered 10 0 true 48 true = 10 := by decide

/-! ## Arts. 37-39: FGVT -/

/-- Source: DL 17/2018 [decreto] art. 37 n.º 3 (vigor 1900-01-01). FGVT minimum amount, 4 000 000,00 €, in cents. -/
def fgvtMinimum : Cents := 400000000

/-- Source: DL 17/2018 [decreto] art. 37 n.ºs 4-6 (vigor 1900-01-01). A traveller's claim is payable by the FGVT. -/
def art37Covered (businessAgreement isolatedAirTicket : Bool)
    (insolvencyNonProvision nonPerformanceRefund extraExpenses : Bool) : Bool :=
  !businessAgreement && !isolatedAirTicket && (insolvencyNonProvision || nonPerformanceRefund || extraExpenses)

/-- Source: DL 17/2018 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Single contribution on RNAVT registration, 2 500,00 €. -/
def art38SingleContribution : Cents := 250000

/-- Source: DL 17/2018 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Threshold below which additional contributions are called, 3 000 000,00 €. -/
def art38Trigger : Cents := 300000000

/-- Source: DL 17/2018 [decreto] art. 38 n.º 2 (vigor 1900-01-01). Additional contributions are called when the fund falls below 3 M€; the shortfall to the 4 M€ minimum is what is raised (per-agency amount in anexo I, a parameter). -/
def art38Shortfall (fund : Cents) : Cents :=
  if fund < art38Trigger then fgvtMinimum - fund else 0

/-- Source: DL 17/2018 [decreto] art. 38 n.º 3 (vigor 1900-01-01). Additional contribution paid within 30 days of notification. -/
def art38PaidInTime (daysAfterNotice : Nat) : Bool := decide (daysAfterNotice ≤ 30)

theorem fgvt_band_below_minimum_no_topup :
    ∀ f : Int, art38Trigger ≤ f → f < fgvtMinimum → art38Shortfall f = 0 := by
  intro f h1 _
  unfold art38Shortfall
  rw [if_neg (Int.not_lt.mpr h1)]

/-- Title presented to activate the FGVT (art. 39 n.º 1). -/
inductive ActivationTitle
  | judgmentOrArbitralFinal
  | apavtOmbudsman (listedAsRAL : Bool)
  | arbitralCommissionRequest

/-- Source: DL 17/2018 [decreto] art. 39 n.º 1 (vigor 1900-01-01). The title is admissible (the ombudsman only if listed as RAL entity). -/
def art39TitleAdmissible : ActivationTitle → Bool
  | .judgmentOrArbitralFinal => true
  | .apavtOmbudsman listed => listed
  | .arbitralCommissionRequest => true

/-- Source: DL 17/2018 [decreto] art. 39 n.ºs 2-3 (vigor 1900-01-01). The FGVT pays only after the agencies, notified, did not pay within 10 days. -/
def art39FundPays (notified agenciesPaid : Bool) (daysSinceNotice : Nat) : Bool :=
  notified && !agenciesPaid && decide (10 < daysSinceNotice)

/-- Source: DL 17/2018 [decreto] art. 39 n.ºs 4-5 (vigor 1900-01-01). Arbitral request in time: within 60 days (or a longer contractual period) of the trigger, or deemed so by a complaint; `literal` drops any time limit on the complaint. -/
def art39RequestTimely (literal : Bool) (contractDays : Nat) (daysSinceTrigger : Nat)
    (complaintDay : Option Nat) : Bool :=
  let limit := max 60 contractDays
  decide (daysSinceTrigger ≤ limit) ||
    match complaintDay with
    | some d => literal || decide (d ≤ limit)
    | none => false

theorem art39_n5_readings_differ :
    art39RequestTimely true 0 200 (some 150) = true ∧ art39RequestTimely false 0 200 (some 150) = false := by decide

/-! ## Art. 40: Comissão Arbitral -/

/-- Source: DL 17/2018 [decreto] art. 40 n.ºs 1, 5 (vigor 1900-01-01). Convened within 10 days of the request and deliberating within 20 days of convocation. -/
def art40Timely (daysToConvene daysToDeliberate : Nat) : Bool :=
  decide (daysToConvene ≤ 10) && decide (daysToDeliberate ≤ 20)

/-- Source: DL 17/2018 [decreto] art. 40 n.º 5 (vigor 1900-01-01). Majority of members present, president's casting vote on a tie. -/
def art40Adopted (present votesFor : Nat) (presidentFor : Bool) : Bool :=
  decide (present < 2 * votesFor) || (decide (present = 2 * votesFor) && presidentFor)

theorem art40_tie_president (present v : Nat) (h : present = 2 * v) :
    art40Adopted present v true = true ∧ art40Adopted present v false = false := by
  simp [art40Adopted, h]

/-! ## Art. 48: accessory sanctions -/

/-- Source: DL 17/2018 [decreto] art. 48 n.º 1 (vigor 2021-07-28). Suspension of activity / closure, when the gravity justifies it, for at most two years (24 months). -/
def art48SuspensionAllowed (gravityJustifies : Bool) (months : Nat) : Bool :=
  gravityJustifies && decide (months ≤ 24)

end Law.Acts.DL_17_2018.P007
