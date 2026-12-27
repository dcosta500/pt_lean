import Law.Common
import Law.Prazos.Auxiliares

/-!
# Varios batch 1838: DL 74/2012 (natural-gas regulated tariffs), DL 14/2013 (taxpayer register),
# DL 66/2021 (social broadband tariff), Lei 83/1995 (popular action), Lei 43/2006 (AR and the EU),
# Portaria 246-A/2016 (partial diesel refund for freight and passenger transport)

## Articles formalized
* DL 74/2012 [corpo] art. 4-A (indexation offence is a contraordenação leve under Lei 9/2013; negligence halves
  the limits; 60/40 split of the proceeds), art. 5 (vulnerable customers: 20 business days' notice of payment,
  15 business days' interpellation before interruption), art. 6 (information duties: the ≤ 10 000 m3 scope of
  the CUR duty, 30-day deadline after entry into force, website information kept until extinction).
* DL 14/2013 [corpo] art. 24 (15-day deadline to communicate register changes, effect from communication,
  ex officio grounds, new card), art. 28 (public services: 30 days), art. 45 (entry into force 30 days after
  publication on 2013-01-28).
* DL 66/2021 [corpo] art. 4 (eligibility; income ceiling 5 808 € + 50 % per member without income, at most 10),
  art. 5 (price fixed for 1 January of the following year, proposal by 20 September; 80 % / 100 % warnings;
  consent for extra traffic), art. 7 (20 September proposal deadline), art. 9 (10-day activation, 30 June,
  30-day duty of the beneficiary, cessation after a failed check), art. 13 (coima frames by company size),
  art. 14 (60 days from publication, 8 days after the portaria, tacit approval after 10 days).
* Lei 83/1995 [corpo] art. 5 (≥ 20 days between notice and hearing save urgency), art. 7 (5 days), art. 10
  (more than 20 hearings: representatives within 5 days, at most 20 hearings, publication option), art. 20
  (no preparos; partial success exempt; total loss 1/10 to 1/2 of the costs), art. 22 (3-year prescription from
  res judicata).
* Lei 43/2006 [corpo] art. 5 n.ºs 4–5 (annual report in the first quarter covering the directives approved in the
  two previous years).
* Portaria 246-A/2016 [corpo] art. 5 (eligible vehicles: ≥ 35 t and IUC category D, or ≥ 22 seats), art. 6
  (40 000 l / 2 000 GJ per vehicle and calendar year, counter not reset by change of owner), art. 11 (data due by
  the 15th of the following month, dispensed fields), art. 12 (available by the 20th, claims until the 25th),
  art. 13 (payment within three months, IBAN choice, CIEC monthly limit as parameter), art. 14 (suspension grounds,
  decision within three months unless sent to inspection).

## Out-of-batch facts used (read from the DB in this session)
* Lei 9/2013 [decreto] art. 32 n.º 4 (leve coima ≤ 2 % of the previous year's turnover) and n.º 5 c) (≤ 150 000 €
  in the first year of activity), defined locally with their own `Source:` lines.

## Modelling choices and readings
* Calendar-day periods use `Date.addDays` (trigger day not counted); business days are indices in a business-day
  calendar supplied by the caller. Month periods ("três meses") use `addMonths`, clamping the day to the month's
  length; year periods likewise (`addYears`).
* DL 66/2021 art. 4 f): ceiling = 5 808 € × (1 + 0,5 × k) with k = number of household members without any income
  (the applicant included), k capped at 10 ("até um limite de 10 pessoas" read as a cap on the members counted).
* DL 66/2021 art. 9 n.º 10: «mediante comunicação prévia, e no prazo de 30 dias após aquela comunicação cessar»
  is read as: cessation after the communication and at most 30 days after it. The other reading (a 30-day notice
  period, cessation only from day 30) shares only day 30 with it (`cessation_readings_meet_only_at_30`).
* Lei 83/1995 art. 5 n.º 3: «deverão mediar, pelo menos, 20 dias» read as hearing date ≥ notice date + 20.
* Lei 83/1995 art. 10 n.º 1: «fim do período referido no n.º 1 do artigo 7.º» read as the end of the 5-day period
  of art. 7 n.º 1 (so 10 days after the consultation); the alternative (end of the consultation period itself)
  gives 5 days earlier and coincides with the request deadline itself
  (`representatives_readings_differ`, `representatives_alt_same_as_requests`).
* Lei 83/1995 art. 20 n.º 3: the amount `x` for costs `c` must satisfy c ≤ 10x and 2x ≤ c (exact, no rounding);
  full success is not dealt with here (general law) and returns `none`.
* Lei 83/1995 art. 22 n.º 4: the holder claims the compensation by an act, so the end of the three
  years passes from a Sunday or holiday (CC arts. 279 e) and 296). The other reading: a
  prescription is a duration, and its end does not pass.
* Lei 43/2006 art. 5 n.º 5: «nos dois anos anteriores» counted from the report's year (years Y-2 and Y-1).
* Portaria 246-A/2016 art. 6: the refundable quantity of a fill is `min fill (limit - usedThisYear)`; the counter
  belongs to the vehicle, not to the owner (n.º 2), so the owner is not an input at all.

## Findings
None.

## Notes (not findings)
* DL 74/2012 art. 4-A n.º 1 refers to «artigo 2.º, … alínea j) do n.º 3 do artigo 29.º, e … n.º 4 do artigo 32.º
  da Lei n.º 9/2013»: art. 29 n.º 3 j) is the residual leve offence and art. 32 n.º 4 the 2 % turnover cap, both
  read; coherent. Lei 9/2013 sets no minimum for leves in art. 32, so the negligence halving bites on the cap
  (`negligent_cap_half`).
* DL 66/2021 art. 13: the muito grave frame dominates the grave frame for every company size, and both frames are
  monotone in size (`muitoGrave_dominates`, `frames_monotone_size`). The micro muito grave minimum equals the small
  grave minimum (2 000 €), harmless.
* DL 66/2021 art. 4 f): the ceiling peaks at 34 848 € (`income_ceiling_max`).
* Portaria 246-A/2016: communication (15th) < availability (20th) < claims (25th) all in the following month
  (`portaria_monthly_order`); a suspended refund (art. 14 n.º 2) has the same 3-month horizon as the ordinary
  payment (art. 13 n.º 3) unless sent to inspection (`suspension_same_horizon`).
* DL 14/2013 art. 45 gives 2013-02-27; DL 66/2021 art. 14 n.º 2 gives 2021-09-28.

## Left out
DL 74/2012 art. 4-A n.ºs 3–4 (tentativa "especialmente atenuada" and ERSE competence: general regime), art. 6 n.º 1
and n.º 3 (website content, no condition); DL 14/2013 art. 24 n.ºs 4–5, 7 (procedure); DL 66/2021 art. 5 n.ºs 1–2, 4
(price criteria), art. 9 n.ºs 2, 4–5 (consultation procedure), art. 14 n.ºs 1, 3, 5–6; Lei 83/1995 art. 5 n.ºs 1–2,
art. 7 n.º 2, art. 10 n.º 3, art. 20 n.ºs 4–5, art. 22 n.ºs 1–3, 5; Lei 43/2006 art. 5 n.ºs 1–3, 6 (information
lists); Portaria 246-A/2016 art. 5 n.º 2 (definition, folded into the weight input).
-/

namespace Law.Acts.Varios.P1838

open Law
open Law.Prazos (passaFim)

/-! ## Date helpers -/

/-- `k` months after `t`, the day clamped to the length of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `k` years after `t` (29 February clamped to 28 February). -/
def addYears (t : Date) (k : Nat) : Date :=
  ⟨t.y + k, t.m, min t.d (Date.daysInMonth (t.y + k) t.m)⟩

/-- Day `d` of the month following the month of `t`. -/
def dayOfNextMonth (t : Date) (d : Nat) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, d⟩ else ⟨t.y, t.m + 1, d⟩

/-! ## DL 74/2012 — natural gas -/

/-- Source: Lei 9/2013 [decreto] art. 32 n.º 4 (vigor 2013-01-28). Cap of a leve coima: 2 % of the previous year's turnover (cents). -/
def leveCapTurnover (turnover : Cents) : Int := turnover * 2 / 100

/-- Source: Lei 9/2013 [decreto] art. 32 n.º 5 c) (vigor 2013-01-28). Cap of a leve coima in the first year of activity: 150 000 €. -/
def leveCapFirstYear : Cents := 15000000

/-- Leve coima cap under Lei 9/2013 art. 32 n.ºs 4–5 (the first-year cap replaces the turnover cap). -/
def leveCap (turnover : Cents) (firstYear : Bool) : Int :=
  if firstYear then leveCapFirstYear else leveCapTurnover turnover

/-- Source: DL 74/2012 [corpo] art. 4-A n.º 1 (vigor 2015-01-31). The offence: a free-market supplier indexes the price to the transitional tariff, or revises it by indexation clauses following the art. 4 mechanism. -/
def indexationOffence (freeMarketSupplier indexesToTransitional revisesByIndexation : Bool) : Bool :=
  freeMarketSupplier && (indexesToTransitional || revisesByIndexation)

/-- Source: DL 74/2012 [corpo] art. 4-A n.ºs 1, 2 (vigor 2015-01-31). Maximum coima for the leve offence; halved for negligence. -/
def indexationMaxCoima (turnover : Cents) (firstYear negligent : Bool) : Int :=
  if negligent then leveCap turnover firstYear / 2 else leveCap turnover firstYear

/-- Source: DL 74/2012 [corpo] art. 4-A n.º 5 (vigor 2015-01-31). Split of the proceeds: 60 % State, 40 % ERSE (State share rounded down, ERSE takes the rest). -/
def coimaSplit (amount : Cents) : Cents × Cents :=
  (amount * 60 / 100, amount - amount * 60 / 100)

theorem coimaSplit_sum (a : Int) : (coimaSplit a).1 + (coimaSplit a).2 = a := by
  show a * 60 / 100 + (a - a * 60 / 100) = a
  omega

theorem negligent_cap_half (t : Cents) (fy : Bool) :
    indexationMaxCoima t fy true = indexationMaxCoima t fy false / 2 := by
  simp [indexationMaxCoima]

/-- Source: DL 74/2012 [corpo] art. 5 n.º 2 a) (vigor 1900-01-01). The payment demand to a vulnerable customer must reach them in writing at least 20 business days before the payment deadline (business-day indices). -/
def paymentNoticeOk (written : Bool) (noticeBD deadlineBD : Nat) : Bool :=
  written && noticeBD + 20 ≤ deadlineBD

/-- Source: DL 74/2012 [corpo] art. 5 n.º 2 b) (vigor 1900-01-01). Interruption for default only if the default justifies it and the customer was interpellated in writing at least 15 business days before. -/
def interruptionAllowed (defaultJustifies written : Bool) (interpellationBD interruptionBD : Nat) : Bool :=
  defaultJustifies && written && interpellationBD + 15 ≤ interruptionBD

/-- Source: DL 74/2012 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Vulnerable customers keep the right to supply by a last-resort supplier. -/
def vulnerableCurRight (economicallyVulnerable : Bool) : Bool := economicallyVulnerable

/-- Source: DL 74/2012 [corpo] art. 6 n.º 2 a) (vigor 2015-01-31). Customers of the CUR who must receive the information with their invoices: annual consumption ≤ 10 000 m3. -/
def curInfoRecipient (annualM3 : Nat) : Bool := annualM3 ≤ 10000

/-- Source: DL 74/2012 [corpo] art. 6 n.º 2 a) (vigor 2015-01-31). Deadline for the first information: 30 days after the decree's entry into force (a parameter). -/
def curInfoDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 30

/-- Source: DL 74/2012 [corpo] art. 6 n.º 2 c) (vigor 2015-01-31). The CUR must keep the information on its website while the transitional tariffs are not extinct. -/
def curWebsiteDuty (today extinction : Date) : Bool := decide (today < extinction)

/-! ## DL 14/2013 — taxpayer register -/

/-- Source: DL 14/2013 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Deadline to communicate a change: 15 days from the fact, unless another legal period applies. -/
def changeDeadline (fact : Date) (otherLegalPeriod : Option Nat) : Date :=
  fact.addDays (otherLegalPeriod.getD 15)

/-- Source: DL 14/2013 [corpo] art. 24 n.º 2 (vigor 1900-01-01). A taxpayer-communicated change takes effect only from its communication to the AT (none before it is communicated). -/
def changeEffectiveFrom (communication : Option Date) : Option Date := communication

/-- Source: DL 14/2013 [corpo] art. 24 n.º 3 (vigor 1900-01-01). Grounds for ex officio alteration of identification data. -/
def exOfficioAlteration (knownViaCompetenceOrArt28 courtDecision serviceError : Bool) : Bool :=
  knownViaCompetenceOrArt28 || courtDecision || serviceError

/-- Source: DL 14/2013 [corpo] art. 24 n.º 6 (vigor 1900-01-01). A new taxpayer card is issued after any change to data on the face of the card (save the cartão de cidadão / RNPC regimes). -/
def newCardIssued (faceDataChanged otherRegimeApplies : Bool) : Bool :=
  faceDataChanged && !otherRegimeApplies

/-- Source: DL 14/2013 [corpo] art. 28 (vigor 1900-01-01). Public services must communicate relevant facts to the AT within 30 days of knowledge. -/
def publicServiceDeadline (knowledge : Date) : Date := knowledge.addDays 30

/-- Source: DL 14/2013 [corpo] art. 45 (vigor 1900-01-01). Entry into force 30 days after publication (DR of 2013-01-28). -/
def dl14_2013_entryIntoForce : Date := (⟨2013, 1, 28⟩ : Date).addDays 30

example : dl14_2013_entryIntoForce = ⟨2013, 2, 27⟩ := by decide

/-! ## DL 66/2021 — social broadband tariff -/

/-- Source: DL 66/2021 [corpo] art. 4 n.º 1 f) (vigor 1900-01-01). Annual income ceiling: 5 808 € plus 50 % per household member without any income (applicant included), at most 10. -/
def incomeCeiling (membersWithoutIncome : Nat) : Cents :=
  580800 + 290400 * min (membersWithoutIncome : Int) 10

/-- Benefits listed in art. 4 n.º 1 a)–e), g). -/
structure Benefits where
  csi : Bool
  rsi : Bool
  desemprego : Bool
  abonoFamilia : Bool
  invalidezOuPSI : Bool
  pensaoSocialVelhice : Bool

/-- Source: DL 66/2021 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Eligibility of a natural person for the social broadband tariff. -/
def eligible (b : Benefits) (annualIncome : Cents) (membersWithoutIncome : Nat) : Bool :=
  b.csi || b.rsi || b.desemprego || b.abonoFamilia || b.invalidezOuPSI || b.pensaoSocialVelhice
    || decide (annualIncome ≤ incomeCeiling membersWithoutIncome)

theorem income_ceiling_max (k : Nat) : incomeCeiling k ≤ 3484800 := by
  show (580800 + 290400 * min (k : Int) 10 : Int) ≤ 3484800; omega

theorem income_ceiling_mono (j k : Nat) (h : j ≤ k) : incomeCeiling j ≤ incomeCeiling k := by
  show (580800 + 290400 * min (j : Int) 10 : Int) ≤ 580800 + 290400 * min (k : Int) 10; omega

/-- Source: DL 66/2021 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The tariff fixed for year `y+1` takes effect on 1 January; the ANACOM proposal is due by 20 September of year `y`. -/
def tariffSchedule (y : Nat) : Date × Date := (⟨y, 9, 20⟩, ⟨y + 1, 1, 1⟩)

/-- Source: DL 66/2021 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Warnings due at 80 % and at 100 % of the contracted traffic limit. -/
def warningsDue (used limit : Nat) : Bool × Bool :=
  (decide (80 * limit ≤ 100 * used), decide (limit ≤ used))

/-- Source: DL 66/2021 [corpo] art. 5 n.º 6 (vigor 1900-01-01). Extra traffic beyond the limit only with prior express consent and a clear, agreed price. -/
def extraTrafficAllowed (priorExpressConsent priceAgreed : Bool) : Bool :=
  priorExpressConsent && priceAgreed

/-- Source: DL 66/2021 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Conditions proposal due by 20 September of year `y` to apply in year `y+1`. -/
def conditionsProposalOnTime (y : Nat) (submitted : Date) : Bool :=
  decide (submitted ≤ (⟨y, 9, 20⟩ : Date))

/-- Source: DL 66/2021 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Activation deadline: 10 days after receiving ANACOM's information. -/
def activationDeadline (anacomInfo : Date) : Date := anacomInfo.addDays 10

/-- Source: DL 66/2021 [corpo] art. 9 n.ºs 6, 7 (vigor 1900-01-01). Annual check: companies send data by 30 June, ANACOM confirms in September. -/
def annualCheckOk (y : Nat) (dataSent confirmation : Date) : Bool :=
  decide (dataSent ≤ (⟨y, 6, 30⟩ : Date)) && confirmation.y == y && confirmation.m == 9

/-- Source: DL 66/2021 [corpo] art. 9 n.º 8 (vigor 1900-01-01). A beneficiary who stops qualifying must tell the provider within 30 days. -/
def beneficiaryDeadline (stoppedQualifying : Date) : Date := stoppedQualifying.addDays 30

/-- Source: DL 66/2021 [corpo] art. 9 n.ºs 9, 10 (vigor 1900-01-01). Cessation after a failed eligibility check: prior communication, no consent to the new conditions, cessation within 30 days after the communication (day offsets). -/
def cessationAllowed (eligibilityConfirmed consentNewTerms : Bool) (daysAfterCommunication : Nat) : Bool :=
  !eligibilityConfirmed && !consentNewTerms && 0 < daysAfterCommunication && daysAfterCommunication ≤ 30

/-- Alternative reading of art. 9 n.º 10: a 30-day notice period. -/
def cessationAllowedNotice (eligibilityConfirmed consentNewTerms : Bool) (daysAfterCommunication : Nat) : Bool :=
  !eligibilityConfirmed && !consentNewTerms && 30 ≤ daysAfterCommunication

theorem cessation_readings_meet_only_at_30 (d : Nat) :
    (cessationAllowed false false d && cessationAllowedNotice false false d) = true ↔ d = 30 := by
  simp [cessationAllowed, cessationAllowedNotice]; omega

inductive Severity | grave | muitoGrave
  deriving DecidableEq, Repr

inductive CompanySize | micro | pequena | media | grande
  deriving DecidableEq, Repr

def CompanySize.rank : CompanySize → Nat
  | .micro => 0 | .pequena => 1 | .media => 2 | .grande => 3

/-- Source: DL 66/2021 [corpo] art. 13 n.ºs 3, 4 (vigor 1900-01-01). Coima frame (min, max) in cents by severity and company size. -/
def coimaFrame : Severity → CompanySize → Cents × Cents
  | .grave, .micro => (100000, 1000000)
  | .grave, .pequena => (200000, 2500000)
  | .grave, .media => (400000, 5000000)
  | .grave, .grande => (1000000, 100000000)
  | .muitoGrave, .micro => (200000, 5000000)
  | .muitoGrave, .pequena => (600000, 15000000)
  | .muitoGrave, .media => (1000000, 45000000)
  | .muitoGrave, .grande => (2000000, 500000000)

/-- Source: DL 66/2021 [corpo] art. 13 n.ºs 1, 2 (vigor 1900-01-01). Offences and their severity. -/
inductive Offence
  | obstructAudit | lateActivation | infoDuty | art14Communication
  | art3Breach | notApplyingTariff | anacomOrders
  deriving DecidableEq, Repr

/-- Source: DL 66/2021 [corpo] art. 13 n.ºs 1, 2 (vigor 1900-01-01). Severity of each offence. -/
def Offence.severity : Offence → Severity
  | .obstructAudit | .lateActivation | .infoDuty | .art14Communication => .grave
  | _ => .muitoGrave

/-- Source: DL 66/2021 [corpo] art. 13 n.ºs 3, 4 (vigor 1900-01-01). Whether a coima lies in the frame. -/
def coimaInFrame (o : Offence) (s : CompanySize) (c : Cents) : Bool :=
  let f := coimaFrame o.severity s
  decide (f.1 ≤ c) && decide (c ≤ f.2)

theorem muitoGrave_dominates (s : CompanySize) :
    (coimaFrame .grave s).1 < (coimaFrame .muitoGrave s).1 ∧
    (coimaFrame .grave s).2 < (coimaFrame .muitoGrave s).2 := by
  cases s <;> decide

theorem frames_monotone_size (v : Severity) (s t : CompanySize) (h : s.rank ≤ t.rank) :
    (coimaFrame v s).1 ≤ (coimaFrame v t).1 ∧ (coimaFrame v s).2 ≤ (coimaFrame v t).2 := by
  cases v <;> cases s <;> cases t <;> simp [CompanySize.rank] at h <;> decide

/-- Source: DL 66/2021 [corpo] art. 14 n.º 2 (vigor 2021-07-31). ANACOM's first information due 60 days after publication (DR of 2021-07-30). -/
def anacomFirstInfoDeadline : Date := (⟨2021, 7, 30⟩ : Date).addDays 60

example : anacomFirstInfoDeadline = ⟨2021, 9, 28⟩ := by decide

/-- Source: DL 66/2021 [corpo] art. 14 n.º 4 (vigor 2021-07-31). Companies communicate their terms within 8 days of the portaria's entry into force. -/
def termsCommunicationDeadline (portariaInForce : Date) : Date := portariaInForce.addDays 8

/-- Source: DL 66/2021 [corpo] art. 14 n.º 7 (vigor 2021-07-31). Offers are deemed approved if ANACOM does not respond within 10 days of the communication. -/
def tacitlyApproved (communication : Date) (anacomResponse : Option Date) (today : Date) : Bool :=
  match anacomResponse with
  | some r => decide (communication.addDays 10 < r) && decide (communication.addDays 10 < today)
  | none => decide (communication.addDays 10 < today)

/-! ## Lei 83/1995 — popular action -/

/-- Source: Lei 83/1995 [corpo] art. 5 n.º 3 (vigor 1900-01-01). At least 20 days between notice and hearing, save duly justified urgency. -/
def hearingDateOk (notice hearing : Date) (justifiedUrgency : Bool) : Bool :=
  justifiedUrgency || decide (notice.toDays + 20 ≤ hearing.toDays)

/-- Source: Lei 83/1995 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Deadline to ask to be heard or to submit written observations: 5 days after the end of the consultation. -/
def hearingRequestDeadline (consultationEnd : Date) : Date := consultationEnd.addDays 5

/-- Source: Lei 83/1995 [corpo] art. 10 n.ºs 1, 2, 4 (vigor 1900-01-01). More than 20 hearings: representatives may be required (and chosen by the authority up to 20). -/
def mayRequireRepresentatives (hearings : Nat) : Bool := 20 < hearings

/-- Source: Lei 83/1995 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Representatives indicated within 5 days of the end of the art. 7 n.º 1 period. -/
def representativesDeadline (consultationEnd : Date) : Date := consultationEnd.addDays 10

/-- Alternative reading of art. 10 n.º 1: the period is the consultation itself. -/
def representativesDeadlineAlt (consultationEnd : Date) : Date := consultationEnd.addDays 5

/-- Under the alternative reading, representatives must be named on the same day the hearing requests close,
before the authority can know whether more than 20 hearings are needed. -/
theorem representatives_alt_same_as_requests (c : Date) :
    representativesDeadlineAlt c = hearingRequestDeadline c := rfl

theorem representatives_readings_differ :
    representativesDeadline ⟨2025, 1, 31⟩ = ⟨2025, 2, 10⟩ ∧
    representativesDeadlineAlt ⟨2025, 1, 31⟩ = ⟨2025, 2, 5⟩ := by decide

/-- Source: Lei 83/1995 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Hearings after the authority picks representatives: at most 20. -/
def hearingsAfterSelection (hearings : Nat) : Nat := min hearings 20

/-- Source: Lei 83/1995 [corpo] art. 10 n.º 4 (vigor 1900-01-01). Option to publish the answers in two daily and one regional newspaper. -/
def mayPublishAnswers (representativesUsed : Bool) (writtenObservations : Nat) : Bool :=
  representativesUsed || 20 < writtenObservations

inductive Outcome | fullSuccess | partialSuccess | totalLoss
  deriving DecidableEq, Repr

/-- Source: Lei 83/1995 [corpo] art. 20 n.º 1 (vigor 1900-01-01). No preparos are due for a popular action. -/
def preparos : Cents := 0

/-- Source: Lei 83/1995 [corpo] art. 20 n.ºs 2, 3 (vigor 1900-01-01). Whether amount `x` is a lawful cost order on the plaintiff, given the normal costs `c` (none: not regulated here). -/
def costOrderOk (o : Outcome) (c x : Cents) : Option Bool :=
  match o with
  | .partialSuccess => some (x == 0)
  | .totalLoss => some (decide (c ≤ 10 * x) && decide (2 * x ≤ c))
  | .fullSuccess => none

theorem partial_success_cliff (c x : Int) (hc : 0 < c) (h : costOrderOk .totalLoss c x = some true) :
    costOrderOk .partialSuccess c x = some false := by
  simp only [costOrderOk, Option.some.injEq, Bool.and_eq_true, decide_eq_true_eq] at h
  simp only [costOrderOk, Option.some.injEq, beq_eq_false_iff_ne, ne_eq]
  have h1 : (c : Int) ≤ 10 * x := h.1
  intro hx; subst hx; omega

/-- The right to compensation prescribes 3 years after the judgment recognising it becomes final:
the last day, passed from a Sunday or holiday.

Source: Lei 83/1995 [corpo] art. 22 n.º 4 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def compensationPrescription (resJudicata : Date) : Date := passaFim (addYears resJudicata 3)

/-- Final on 9 March 2022: the three years end on Sunday, 9 March 2025. -/
example : compensationPrescription ⟨2022, 3, 9⟩ = ⟨2025, 3, 10⟩ := by decide +kernel

/-! ## Lei 43/2006 — Assembleia da República and the EU -/

/-- Source: Lei 43/2006 [corpo] art. 5 n.º 4 (vigor 2023-09-01). The annual report is presented in the first quarter of year `y`. -/
def reportOnTime (y : Nat) (presented : Date) : Bool := presented.y == y && presented.m ≤ 3

/-- Source: Lei 43/2006 [corpo] art. 5 n.º 5 (vigor 2023-09-01). The report of year `y` must cover every directive approved in the two previous years. -/
def directiveCovered (y approvalYear : Nat) : Bool := y - 2 ≤ approvalYear && approvalYear + 1 ≤ y

/-! ## Portaria 246-A/2016 — partial refund for professional diesel -/

inductive Use | freight | passengers
  deriving DecidableEq, Repr

/-- Source: Portaria 246-A/2016 [corpo] art. 5 n.ºs 1, 2 (vigor 2023-12-27). Vehicle eligibility: freight ≥ 35 t (gross weight of the combination) taxed in IUC category D or EU equivalent; passengers ≥ 22 seats. -/
def vehicleEligible : Use → (tonnes seats : Nat) → (iucCatDOrEuEquivalent : Bool) → Bool
  | .freight, t, _, d => 35 ≤ t && d
  | .passengers, _, s, _ => 22 ≤ s

/-- Source: Portaria 246-A/2016 [corpo] art. 5 n.ºs 3, 4 (vigor 2023-12-27). A fill is eligible when the vehicle qualifies, AT data errors were first corrected, and a foreign vehicle is registered on the portal or communicated with the fill. -/
def fillEligible (vehicleOk atDataCorrect foreignReg registeredOrCommunicated : Bool) : Bool :=
  vehicleOk && atDataCorrect && (!foreignReg || registeredOrCommunicated)

inductive Fuel | gasoleo | gasNatural
  deriving DecidableEq, Repr

/-- Source: Portaria 246-A/2016 [corpo] art. 6 n.º 1 (vigor 2023-12-27). Annual limit per vehicle: 40 000 litres of diesel, 2 000 GJ of natural gas. -/
def annualLimit : Fuel → Nat
  | .gasoleo => 40000
  | .gasNatural => 2000

/-- Source: Portaria 246-A/2016 [corpo] art. 6 n.ºs 1, 2 (vigor 2023-12-27). Refundable part of a fill given the vehicle's quantity already used this calendar year (whatever the owner). -/
def refundable (f : Fuel) (usedThisYear fill : Nat) : Nat := min fill (annualLimit f - usedThisYear)

theorem refundable_never_exceeds_limit (f : Fuel) (u q : Nat) (h : u ≤ annualLimit f) :
    u + refundable f u q ≤ annualLimit f := by
  unfold refundable; omega

/-- Source: Portaria 246-A/2016 [corpo] art. 11 n.º 2 (vigor 2023-12-27). Fill data must reach the AT by the 15th of the following month. -/
def communicationDeadline (fill : Date) : Date := dayOfNextMonth fill 15

/-- Fields of art. 11 n.º 1 a)–n). -/
inductive Field | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving DecidableEq, Repr

/-- Source: Portaria 246-A/2016 [corpo] art. 11 n.ºs 1, 3, 4 (vigor 2023-12-27). Whether a field must be sent: d), j), k) dispensed under e-invoicing; m) only for vehicles registered in another member state and not already in the AT register. -/
def fieldRequired (eInvoicing foreignVehicle inAtRegister : Bool) : Field → Bool
  | .d | .j | .k => !eInvoicing
  | .m => foreignVehicle && !inAtRegister
  | _ => true

/-- Source: Portaria 246-A/2016 [corpo] art. 12 (vigor 1900-01-01). Data available on the portal by the 20th of the following month; claims until the 25th. -/
def portalDates (fill : Date) : Date × Date := (dayOfNextMonth fill 20, dayOfNextMonth fill 25)

theorem portaria_monthly_order (fill : Date) :
    communicationDeadline fill < (portalDates fill).1 ∧ (portalDates fill).1 < (portalDates fill).2 := by
  unfold communicationDeadline portalDates dayOfNextMonth
  split <;> exact ⟨by show Date.key _ < Date.key _; simp only [Date.key]; omega,
    by show Date.key _ < Date.key _; simp only [Date.key]; omega⟩

/-- Source: Portaria 246-A/2016 [corpo] art. 13 n.ºs 1, 2 (vigor 2023-12-27). Refunds are processed per fill without request, within the CIEC art. 15 n.º 4 monthly limit (a parameter): refund granted given the month's earlier refunds. -/
def monthlyCapped (cap alreadyThisMonth computed : Cents) : Cents :=
  max 0 (min computed (cap - alreadyThisMonth))

/-- Source: Portaria 246-A/2016 [corpo] art. 13 n.º 3 (vigor 2023-12-27). Payment within three months of the communication of the fill. -/
def paymentDeadline (communication : Date) : Date := addMonths communication 3

/-- Source: Portaria 246-A/2016 [corpo] art. 13 n.º 3 (vigor 2023-12-27). IBAN used: the one in the AT register, else the last used in a VAT refund. -/
def payIban {α : Type} (registerIban lastVatIban : Option α) : Option α :=
  registerIban.orElse fun _ => lastVatIban

/-- Source: Portaria 246-A/2016 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Grounds to suspend for manual analysis: a claim under art. 12 or risk-based selection. -/
def maySuspend (claimed riskSelected : Bool) : Bool := claimed || riskSelected

/-- Source: Portaria 246-A/2016 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Decision on a suspended refund within three months of the communication, unless sent to the Inspeção Tributária e Aduaneira. -/
def suspendedDecisionDeadline (communication : Date) (sentToInspection : Bool) : Option Date :=
  if sentToInspection then none else some (addMonths communication 3)

theorem suspension_same_horizon (c : Date) :
    suspendedDecisionDeadline c false = some (paymentDeadline c) := rfl

end Law.Acts.Varios.P1838
