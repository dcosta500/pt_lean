import Law.Common

/-!
# DL 454/1991 (regime jurídico do cheque sem provisão), batch 007

## Articles formalized
1 (rescission of the cheque convention: duty, presumption, co-holders, return of modules in 10 working days,
effect from notification, two-year ban, Banco de Portugal authorization), 1.º-A (30 consecutive days to regularize,
contents of the notice, amount due with interest at the legal rate + 10 pp, fees borne by the drawer),
2 (reporting duties to the Banco de Portugal), 3 (risk listing, two-year ban at other banks, deletion of the
information), 4 (two-year ban for listed entities, removal by the Banco de Portugal), 8 (drawee must pay cheques up
to 150 € from its own modules), 11 (crime: elements, 150 € threshold, post-dated cheques, "valor elevado", penalty
frames, extinction by regularization, special mitigation), 11.º-A (complaint, 15 days to complete it, PGR
authorization of withdrawal), 12 (accessory sanctions: 6 months to 6 years of interdiction, edital of at least one
month, rehabilitation after two years), 14 (coima frames, minimums for legal persons, 40/60 split).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Facts left to judgment ("circunstâncias especialmente
  ponderosas", "sérios indícios", good conduct) are named `Bool` inputs. Periods counted in working days are given
  as the number of working days elapsed (no calendar is applied).
* 1 n.º 2: the presumption is read as establishing, for the bank's duty, the loss of confidence of n.º 1 whenever a
  cheque presented in time is unpaid and not regularized under 1.º-A; other "utilização indevida" is an input.
* 1 n.º 6, 3 n.º 2, 4: "dois anos a contar da data" is read with CC art. 279 b)/c) style counting: the ban covers
  every day up to and including the anniversary of the starting date (`banEnd`), so a new convention is allowed
  from the next day. For a 29 February start the key comparison allows it from 1 March, matching the end on
  28 February. Art. 1 n.º 6 and 3 n.º 2 count from "a data da decisão de rescisão", art. 4 from "a rescisão"; we
  take one date for both (if rescission dates from the notification of n.º 5, the periods differ by a few days).
* 1.º-A n.º 1: the 30 consecutive days run from the day after the (deemed) notification; the notification date is an
  input (the presumption of art. 5 is outside this batch).
* 1.º-A n.º 3: the statute gives an annual rate and no day-count convention; interest is accrued actual/365, kept
  exact by scaling the amount by `100000 * 365` (`amountDueScaled`).
* 11 n.º 1 c): the endorser's cheque is read as subject to the same 150 € threshold ("referidas nas alíneas
  anteriores"). Without that reading c) would criminalize endorsing a cheque of any amount.
* 11 n.º 2: "valor elevado" is the amount above 50 UC of CP art. 202 a) (defined locally); the UC is a parameter.
  The plain frame "pena de multa" has no maximum in the text (`none`: general CP rules apply).
* 11 n.º 5 vs 8 n.º 1: the 150 € ceiling of the drawee's guarantee and the "superior a 150 €" threshold of the crime
  partition the amounts exactly (`guarantee_excludes_crime`, `crime_requires_unguaranteed_amount`).

## Notes (not findings)
* 14 n.º 4: the DB text reads «de (euro) 1995,19 e de (euro) 399038, em caso de dolo, e de (euro) 997,60 e (euro)
  l995,19». "399038" has lost its comma (and "l995,19" has a letter l), which points to a transcription artefact;
  the euro conversion of the other figures and the pairing with 1995,19 for negligence give 3990,38 €. We encode
  3990,38 € (`legalPersonMin`). Read literally, 399 038 € is above the n.º 2 maximum of 24 939,89 €, which would
  leave the dolo frame for legal persons empty (`literal_minimum_exceeds_maximum`). Not claimed as a finding:
  most likely an artefact of the DB text.
* 1 n.º 7 vs 4: the rescinding bank may contract again early only with Banco de Portugal authorization based on
  "circunstâncias especialmente ponderosas" and proof of regularization; removal from the list under art. 4 needs
  only "circunstâncias ponderosas" and no proof of regularization (`removal_easier_than_authorization`). The two
  acts are different (removal lifts the art. 3 effects at other banks, n.º 7 lifts the n.º 6 ban at the rescinding
  bank), so this is a difference of standards, not a contradiction.
* 2 d) (reporting non-payment of cheques up to 150 €) presupposes the breach or justified refusal of art. 8; every
  unpaid guaranteed cheque is reportable (`unpaid_guaranteed_is_reportable`).

## Findings
None.

## Left out
The contents of the notice of 1.º-A n.º 2 (encoded as a completeness check only), Banco de Portugal regulatory
powers (3 n.ºs 4-5), the form of publicity (12 n.ºs 3-4) beyond the one-month minimum, the communications of 12
n.ºs 5 and 9, competence of 14 n.º 5. Art. 16 (entry into force) is triaged as spent.
-/

namespace Law.Acts.DL_454_1991.P007

open Law

/-! ## Art. 8: drawee's guarantee up to 150 € -/

/-- Source: DL 454/1991 [corpo] art. 8 n.º 1 (vigor 2005-09-28). Ceiling of the cheques the drawee must pay
regardless of funds: 150 €. -/
def guaranteeCeiling : Cents := 15000

/-- Source: DL 454/1991 [corpo] art. 8 n.º 1 (vigor 2005-09-28). Source: DL 454/1991 [corpo] art. 8 n.º 2
(vigor 2005-09-28). Source: DL 454/1991 [corpo] art. 8 n.º 3 (vigor 2005-09-28). The drawee must pay a cheque from
a module it supplied, of at most 150 €, despite lack of funds, unless it justifiably refuses on another ground
(serious indications of forgery, theft, breach of trust or misappropriation being such grounds). -/
def draweeMustPay (ownModule : Bool) (amount : Cents) (seriousIndications otherJustifiedGround : Bool) : Bool :=
  ownModule && decide (amount ≤ guaranteeCeiling) && !(seriousIndications || otherJustifiedGround)

/-! ## Art. 1.º-A: regularization -/

/-- Source: DL 454/1991 [corpo] art. 1-A n.º 1 (vigor 2015-10-04). Last day (day number) to regularize: 30
consecutive days after the notification of the drawer. -/
def regularizationDeadline (notificationDay : Nat) : Nat := notificationDay + 30

/-- Source: DL 454/1991 [corpo] art. 1-A n.º 2 (vigor 2015-10-04). The notice must state the end of the period and
the place, and warn of rescission, the bans of art. 3 and the listing. -/
structure Notice where
  statesDeadlineAndPlace : Bool
  warnsRescission : Bool
  warnsBanOtherBanks : Bool
  warnsListing : Bool

/-- Source: DL 454/1991 [corpo] art. 1-A n.º 2 (vigor 2015-10-04). The notice contains every mandatory element. -/
def Notice.valid (n : Notice) : Bool :=
  n.statesDeadlineAndPlace && n.warnsRescission && n.warnsBanOtherBanks && n.warnsListing

/-- Source: DL 454/1991 [corpo] art. 1-A n.º 3 (vigor 2015-10-04). Annual default interest rate: the legal rate plus
10 percentage points (milli-percent). -/
def moraRate (legalRate : Rate) : Rate := legalRate + 10000

/-- Source: DL 454/1991 [corpo] art. 1-A n.º 3 (vigor 2015-10-04). Value of the cheque plus default interest for
`days`, scaled by `100000 * 365` (actual/365 reading). -/
def amountDueScaled (value : Cents) (legalRate : Rate) (days : Nat) : Int :=
  value * 100000 * 365 + value * moraRate legalRate * days

/-- Source: DL 454/1991 [corpo] art. 1-A n.º 1 (vigor 2015-10-04). Source: DL 454/1991 [corpo] art. 1-A n.º 3
(vigor 2015-10-04). Regularization: deposit or direct payment to the holder, proven to the drawee, of the value and
the interest, made within the 30 days. -/
def regularized (value : Cents) (legalRate : Rate) (notificationDay paymentDay : Nat) (paid : Cents)
    (provenToDrawee : Bool) : Bool :=
  provenToDrawee && decide (paymentDay ≤ regularizationDeadline notificationDay) &&
    decide (amountDueScaled value legalRate (paymentDay - notificationDay) ≤ paid * 100000 * 365)

/-- Who bears a charge. -/
inductive Party | drawer | holder | drawee
  deriving DecidableEq, Repr

/-- Source: DL 454/1991 [corpo] art. 1-A n.º 4 (vigor 2015-10-04). Commissions and expenses of the return of the
cheque are borne exclusively by the drawer. -/
def returnChargesBorneBy : Party := .drawer

/-- Paying the face value alone after at least one day never regularizes (interest is due at a positive rate). -/
theorem face_value_not_enough (v : Cents) (legal : Rate) (n p : Nat) (proven : Bool)
    (hv : 0 < v) (hl : 0 ≤ legal) (hp : n < p) :
    regularized v legal n p v proven = false := by
  unfold regularized amountDueScaled moraRate
  unfold Cents Rate at *
  have hd : (0 : Int) < ((p - n : Nat) : Int) := Int.natCast_pos.mpr (by omega)
  have h1 : 0 < legal + 10000 := by omega
  have h2 : 0 < v * (legal + 10000) := Int.mul_pos hv h1
  have h3 : 0 < v * (legal + 10000) * ((p - n : Nat) : Int) := Int.mul_pos h2 hd
  have : ¬ (v * 100000 * 365 + v * (legal + 10000) * ((p - n : Nat) : Int) ≤ v * 100000 * 365) :=
    Int.not_le.mpr (Int.lt_add_of_pos_right _ h3)
  simp [this]

/-! ## Art. 1: rescission of the cheque convention -/

/-- Source: DL 454/1991 [corpo] art. 1 n.º 1 (vigor 1998-01-01). Source: DL 454/1991 [corpo] art. 1 n.º 2
(vigor 1998-01-01). The bank must rescind when the user's improper use shows loss of confidence; this is presumed
when a cheque presented for payment is unpaid and the situation is not regularized under art. 1.º-A. -/
def mustRescind (unpaidPresented regularizedInTime otherImproperUse : Bool) : Bool :=
  (unpaidPresented && !regularizedInTime) || otherImproperUse

/-- Source: DL 454/1991 [corpo] art. 1 n.º 3 (vigor 1998-01-01). On joint accounts rescission extends to every
co-holder, but is annulled for those who prove they had no part in the acts. -/
def rescissionCoversCoHolder (provedUninvolved : Bool) : Bool := !provedUninvolved

/-- Source: DL 454/1991 [corpo] art. 1 n.º 4 (vigor 1998-01-01). Unused cheque modules must be returned within 10
working days (counted from the notification of the decision). -/
def modulesReturnedInTime (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 10)

/-- Source: DL 454/1991 [corpo] art. 1 n.º 5 (vigor 1998-01-01). The entities covered may no longer draw cheques
on the rescinding bank from the day the notification is deemed made. -/
def mayDrawOnRescindingBank (day notificationEffectiveDay : Nat) : Bool := decide (day < notificationEffectiveDay)

/-- Last day of a two-year period starting at `d` (anniversary, see header). -/
def banEnd (d : Date) : Date := ⟨d.y + 2, d.m, d.d⟩

/-- Source: DL 454/1991 [corpo] art. 1 n.º 7 (vigor 1998-01-01). The Banco de Portugal may authorize an early new
convention only for especially weighty circumstances and on proof of regularization. -/
def bdpMayAuthorize (especiallyWeighty regularizationProved : Bool) : Bool :=
  especiallyWeighty && regularizationProved

/-- Source: DL 454/1991 [corpo] art. 1 n.º 6 (vigor 1998-01-01). The rescinding bank may not conclude a new
convention with the same entity before two years from the rescission decision, save BdP authorization. -/
def rescindingBankMayContract (decision day : Date) (bdpAuthorized : Bool) : Bool :=
  decide (banEnd decision < day) || bdpAuthorized

/-! ## Art. 3 and 4: risk listing -/

/-- Source: DL 454/1991 [corpo] art. 3 n.º 1 (vigor 2003-04-25). Entities whose convention was rescinded, or that
drew cheques after the notification (art. 1 n.º 5), are listed as risky cheque users. -/
def listed (rescinded violatedArt1n5 : Bool) : Bool := rescinded || violatedArt1n5

/-- Source: DL 454/1991 [corpo] art. 4 (vigor 1900-01-01). The BdP may remove names from the list, on a bank's
proposal or the entity's request, given weighty circumstances. -/
def bdpMayRemove (weighty proposalOrRequest : Bool) : Bool := weighty && proposalOrRequest

/-- Source: DL 454/1991 [corpo] art. 3 n.º 2 (vigor 2003-04-25). Source: DL 454/1991 [corpo] art. 3 n.º 3
(vigor 2003-04-25). Source: DL 454/1991 [corpo] art. 4 (vigor 1900-01-01). Any other bank must immediately rescind
a listed entity's convention and may not conclude a new one for two years from the rescission decision, unless the
BdP authorizes it (art. 1 n.º 6 applied by n.º 3) or removes the name from the list (art. 4). -/
def otherBankMayContract (isListed : Bool) (decision day : Date) (bdpAuthorized removed : Bool) : Bool :=
  !isListed || decide (banEnd decision < day) || bdpAuthorized || removed

/-- Source: DL 454/1991 [corpo] art. 3 n.º 2 (vigor 2003-04-25). Listing requires every other bank to rescind an
existing convention immediately. -/
def otherBankMustRescind (isListed removed : Bool) : Bool := isListed && !removed

/-- Source: DL 454/1991 [corpo] art. 3 n.º 6 (vigor 2003-04-25). Information supplied by the BdP must be deleted
when the two-year stay ends, on a removal decision or at the end of a judicial decision, unless the holder expressly
consents to keeping it. -/
def mustDeleteInformation (twoYearsEnded removalDecided judicialTermEnded holderConsents : Bool) : Bool :=
  (twoYearsEnded || removalDecided || judicialTermEnded) && !holderConsents

/-- Removal from the list (art. 4) can be granted where the art. 1 n.º 7 authorization cannot: weighty but not
especially weighty circumstances, or no proof of regularization. -/
theorem removal_easier_than_authorization :
    bdpMayRemove true true = true ∧ bdpMayAuthorize false false = false ∧ bdpMayAuthorize true false = false := by
  decide

/-- The ban at other banks ends exactly when the rescinding bank's ban does (same start date). -/
theorem bans_end_together (decision day : Date) :
    otherBankMayContract true decision day false false = rescindingBankMayContract decision day false := by
  simp [otherBankMayContract, rescindingBankMayContract]

/-! ## Art. 2: reporting duties -/

/-- Source: DL 454/1991 [corpo] art. 2 (vigor 2005-09-28). Cases the bank must report to the BdP: rescission;
unpaid cheque presented in time without rescission; cheque drawn after notification of rescission; non-payment of
a cheque up to 150 € from its own module; refusal in breach of art. 9 n.º 1. -/
def mustReport (rescission unpaidWithoutRescission drawnAfterNotification : Bool)
    (unpaidOwnModule : Bool) (amount : Cents) (refusalBreachArt9 : Bool) : Bool :=
  rescission || unpaidWithoutRescission || drawnAfterNotification ||
    (unpaidOwnModule && decide (amount ≤ 15000)) || refusalBreachArt9

/-- Every unpaid cheque that the drawee was bound to pay under art. 8 is reportable under art. 2 d). -/
theorem unpaid_guaranteed_is_reportable (a : Cents) (s o : Bool) (r u d e : Bool)
    (h : draweeMustPay true a s o = true) : mustReport r u d true a e = true := by
  simp [draweeMustPay, guaranteeCeiling] at h
  simp [mustReport, h.1]

/-! ## Art. 11: crime of issuing a cheque without funds -/

/-- Source: DL 454/1991 [corpo] art. 11 n.º 1 (vigor 2005-09-28). Conduct of a), b) or c). -/
inductive Conduct
  /-- a) issue and deliver a cheque not fully paid for lack of funds or irregular drawing -/
  | issueAndDeliver
  /-- b) withdraw funds, forbid payment, close or alter the account, so preventing payment -/
  | preventPayment
  /-- c) endorse a cheque knowing the causes of non-payment -/
  | endorseKnowing
  deriving DecidableEq, Repr

/-- Facts of a case under art. 11. -/
structure CrimeFacts where
  conduct : Conduct
  amount : Cents
  /-- "causando prejuízo patrimonial ao tomador do cheque ou a terceiro" -/
  causesLoss : Bool
  /-- the non-payment or impediment described in the alínea of `conduct` occurred -/
  unpaidForStatedCause : Bool
  /-- presented "nos termos e prazos estabelecidos pela Lei Uniforme Relativa ao Cheque" -/
  presentedInTime : Bool
  /-- n.º 3: dated later than delivery to the taker -/
  postdated : Bool
  /-- n.º 5: regularization within the art. 1.º-A period -/
  regularizedInTime : Bool

/-- Source: DL 454/1991 [corpo] art. 11 n.º 1 (vigor 2005-09-28). Source: DL 454/1991 [corpo] art. 11 n.º 3
(vigor 2005-09-28). The elements of the crime: loss, conduct, amount above 150 €, timely presentation, and the
cheque not post-dated. -/
def crimeConstituted (f : CrimeFacts) : Bool :=
  f.causesLoss && f.unpaidForStatedCause && decide (f.amount > 15000) && f.presentedInTime && !f.postdated

/-- Source: DL 454/1991 [corpo] art. 11 n.º 5 (vigor 2005-09-28). Criminal liability is extinguished by
regularization under art. 1.º-A. -/
def criminallyLiable (f : CrimeFacts) : Bool := crimeConstituted f && !f.regularizedInTime

/-- Source: DL 48/1995 [corpo] art. 202 a) (vigor 1900-01-01). "Valor elevado": above 50 UC at the time of the
facts (referred to by DL 454/1991 art. 11 n.º 2). -/
def valorElevado (uc : Cents) (amount : Cents) : Bool := decide (amount > 50 * uc)

/-- A penalty frame: maximum prison in years, and maximum fine in days if the text gives one. -/
structure PenaltyFrame where
  prisonMaxYears : Nat
  fineMaxDays : Option Nat
  deriving DecidableEq, Repr

/-- Source: DL 454/1991 [corpo] art. 11 n.º 1 (vigor 2005-09-28). Source: DL 454/1991 [corpo] art. 11 n.º 2
(vigor 2005-09-28). Prison up to 3 years or a fine; for a cheque of "valor elevado", prison up to 5 years or a fine
up to 600 days. -/
def penaltyFrame (uc amount : Cents) : PenaltyFrame :=
  if valorElevado uc amount then ⟨5, some 600⟩ else ⟨3, none⟩

/-- Source: DL 454/1991 [corpo] art. 11 n.º 6 (vigor 2005-09-28). Payment with repair of the damage after the
regularization period but before the first-instance hearing opens allows special mitigation. -/
def specialMitigationAvailable (paidWithRepair afterRegularizationPeriod beforeHearing : Bool) : Bool :=
  paidWithRepair && afterRegularizationPeriod && beforeHearing

/-- Source: DL 454/1991 [corpo] art. 11 n.º 4 (vigor 2005-09-28). Principals are jointly and severally liable for
fines and damages of their representatives who acted in that capacity and in their interest. -/
def principalLiable (representativeConvicted actedAsRepresentative inPrincipalsInterest : Bool) : Bool :=
  representativeConvicted && actedAsRepresentative && inPrincipalsInterest

/-- A cheque the drawee is bound to pay (art. 8) can never ground the crime (art. 11). -/
theorem guarantee_excludes_crime (f : CrimeFacts) (s o : Bool)
    (h : draweeMustPay true f.amount s o = true) : criminallyLiable f = false := by
  simp [draweeMustPay, guaranteeCeiling] at h
  have : ¬ (15000 < f.amount) := Int.not_lt.mpr h.1
  simp [criminallyLiable, crimeConstituted, this]

/-- Conversely the crime only covers amounts outside the art. 8 guarantee: no amount is in neither and none in
both. -/
theorem crime_requires_unguaranteed_amount (f : CrimeFacts) (h : crimeConstituted f = true) :
    ∀ s o, draweeMustPay true f.amount s o = false := by
  intro s o
  simp only [crimeConstituted, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq] at h
  have : ¬ (f.amount ≤ 15000) := Int.not_le.mpr h.1.1.2
  simp [draweeMustPay, guaranteeCeiling, this]

/-- The frame never gets milder as the amount grows. -/
theorem penalty_monotone (uc a b : Cents) (h : a ≤ b) :
    (penaltyFrame uc a).prisonMaxYears ≤ (penaltyFrame uc b).prisonMaxYears := by
  unfold penaltyFrame valorElevado
  unfold Cents at *
  by_cases ha : a > 50 * uc
  · have hb : b > 50 * uc := by omega
    simp [ha, hb]
  · by_cases hb : b > 50 * uc <;> simp [ha, hb]

/-- Regularization in time always removes liability, whatever the other facts. -/
theorem regularization_extinguishes (f : CrimeFacts) (h : f.regularizedInTime = true) :
    criminallyLiable f = false := by
  simp [criminallyLiable, h]

/-! ## Art. 11.º-A: complaint -/

/-- Source: DL 454/1991 [corpo] art. 11-A n.º 1 (vigor 2005-09-28). Proceedings depend on a complaint. -/
def proceedingsMayStart (complaintFiled : Bool) : Bool := complaintFiled

/-- Source: DL 454/1991 [corpo] art. 11-A n.º 2 (vigor 2005-09-28). Elements the complaint must state. -/
structure Complaint where
  underlyingObligationFacts : Bool
  deliveryDate : Bool
  evidence : Bool

/-- Source: DL 454/1991 [corpo] art. 11-A n.º 3 (vigor 2005-09-28). If an element is missing the complaint still
counts as filed, and the Public Prosecutor gives the complainant 15 days to supply it; `none` when nothing is
missing. -/
def supplementPeriodDays (c : Complaint) : Option Nat :=
  if c.underlyingObligationFacts && c.deliveryDate && c.evidence then none else some 15

/-- Source: DL 454/1991 [corpo] art. 11-A n.º 4 (vigor 2005-09-28). Withdrawal of the complaint needs PGR
authorization when the State is the offended party. -/
def withdrawalNeedsPGR (stateOffended : Bool) : Bool := stateOffended

/-! ## Art. 12: accessory sanctions -/

/-- Source: DL 454/1991 [corpo] art. 12 n.º 1 (vigor 1998-01-01). Source: DL 454/1991 [corpo] art. 12 n.º 2
(vigor 1998-01-01). Interdiction of cheque use, only on conviction under art. 11, lasts 6 months to 6 years. -/
def interdictionValid (convictedArt11 : Bool) (months : Nat) : Bool :=
  convictedArt11 && decide (6 ≤ months) && decide (months ≤ 72)

/-- Source: DL 454/1991 [corpo] art. 12 n.º 3 (vigor 1998-01-01). The edital is posted for at least one month, at the
convict's expense. -/
def editalValid (months : Nat) : Bool := decide (1 ≤ months)

/-- Offences arising from an interdiction. -/
inductive InterdictionBreach | noOffence | desobediencia | desobedienciaQualificada
  deriving DecidableEq, Repr

/-- Source: DL 454/1991 [corpo] art. 12 n.º 6 (vigor 1998-01-01). Source: DL 454/1991 [corpo] art. 12 n.º 7
(vigor 1998-01-01). Drawing cheques during the interdiction is qualified disobedience; not returning the modules as
ordered is disobedience. -/
def interdictionBreach (drewDuringInterdiction failedToReturnModules : Bool) : InterdictionBreach :=
  if drewDuringInterdiction then .desobedienciaQualificada
  else if failedToReturnModules then .desobediencia else .noOffence

/-- Source: DL 454/1991 [corpo] art. 12 n.º 8 (vigor 1998-01-01). Judicial rehabilitation needs at least two years
(24 months) after serving the main penalty with conduct making reoffending unlikely. -/
def rehabilitationPossible (monthsSinceMainPenaltyServed : Nat) (goodConduct : Bool) : Bool :=
  decide (24 ≤ monthsSinceMainPenaltyServed) && goodConduct

/-! ## Art. 14: contra-ordenações -/

/-- The two tiers of art. 14 (n.º 1 and n.º 2). -/
inductive Tier | n1 | n2
  deriving DecidableEq, Repr

/-- Culpability. -/
inductive Culpa | dolo | negligencia
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 454/1991 [corpo] art. 14 n.º 1 (vigor 2002-01-01). Source: DL 454/1991 [corpo] art. 14 n.º 2
(vigor 2002-01-01). General frames: 748,20 € to 12 469,95 € (reporting omissions, art. 7 requirements);
1 496,39 € to 24 939,89 € (rescission, new convention or modules in breach, late notice, breach of art. 8 n.º 1 or
9 n.º 1, unjustified refusal). -/
def generalFrame : Tier → Frame
  | .n1 => ⟨74820, 1246995⟩
  | .n2 => ⟨149639, 2493989⟩

/-- Source: DL 454/1991 [corpo] art. 14 n.º 4 (vigor 2002-01-01). Minimums when committed by organs of a legal
person: 1 995,19 € / 3 990,38 € with dolo, 997,60 € / 1 995,19 € with negligence (reading "399038" as 3990,38, see
header). -/
def legalPersonMin : Tier → Culpa → Cents
  | .n1, .dolo => 199519
  | .n2, .dolo => 399038
  | .n1, .negligencia => 99760
  | .n2, .negligencia => 199519

/-- Source: DL 454/1991 [corpo] art. 14 n.º 3 (vigor 2002-01-01). Source: DL 454/1991 [corpo] art. 14 n.º 4
(vigor 2002-01-01). Applicable frame: negligence is always punishable; organs of legal persons get the higher
minimum. -/
def frame (t : Tier) (legalPersonOrgan : Bool) (c : Culpa) : Frame :=
  if legalPersonOrgan then ⟨legalPersonMin t c, (generalFrame t).max⟩ else generalFrame t

/-- Source: DL 454/1991 [corpo] art. 14 n.º 2 (vigor 2002-01-01). Offence of n.º 2 b): the notice of art. 1.º-A not
given within 30 working days of the facts (`none` = never given). -/
def lateNoticeOffence (noticeGivenAfterWorkingDays : Option Nat) : Bool :=
  match noticeGivenAfterWorkingDays with
  | none => true
  | some k => decide (30 < k)

/-- Source: DL 454/1991 [corpo] art. 14 n.º 6 (vigor 2002-01-01). Share of the coima proceeds (milli-percent):
40 % to the Banco de Portugal, 60 % to the State. -/
def shareBdP : Rate := 40000
/-- Source: DL 454/1991 [corpo] art. 14 n.º 6 (vigor 2002-01-01). State share: 60 %. -/
def shareState : Rate := 60000

/-- The literal DB figure of art. 14 n.º 4 ("399038"). -/
def literalLegalPersonMinN2Dolo : Cents := 39903800

theorem shares_sum_to_whole : shareBdP + shareState = 100000 := by decide

/-- Under the 3 990,38 € reading every frame is non-empty, and the legal-person minimum is never below the general
one. -/
theorem frames_coherent :
    ∀ t b c, (frame t b c).min ≤ (frame t b c).max ∧ (generalFrame t).min ≤ (frame t b c).min := by
  intro t b c; cases t <;> cases b <;> cases c <;> decide

/-- Read literally, the dolo minimum for legal persons under n.º 2 exceeds the n.º 2 maximum. -/
theorem literal_minimum_exceeds_maximum : (generalFrame .n2).max < literalLegalPersonMinN2Dolo := by decide

end Law.Acts.DL_454_1991.P007
