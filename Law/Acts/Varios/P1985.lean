import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1985: Portaria 197/2006 (direct sale of fish), Portaria 1594/2007 (simplified succession and
# conjugal partition), Portaria 68-C/2008 (penal mediation), Portaria 377/2008 (road-accident proposals),
# Portaria 622/2008 (land-registry fees), Portaria 629/2009 (ganchorra fishery), Portaria 312/2009
# (over-indebtedness systems), Portaria 696/2009 art. 4-A (certidão permanente)

## Articles formalized
* Portaria 197/2006 arts. 4-8: authorization valid for the calendar year of grant; annual IRS/IRC copy; revocation
  for income below the despacho values, communicated by 15 November; transport guides and their 3-calendar-year
  retention; obligations of holders (48 hours, day 15 of the following month, DOCAPESCA); DGPA 3-year register;
  registration fee at most 50 % of the auction fee.
* Portaria 1594/2007 arts. 2, 3, 5, 6, 9, 12: scheduling limits (7 / 10 / 5 / 7 working days unless the parties
  want a later date), rescheduling for late documents (< 5 working days, indispensable), 2-working-day guarantee,
  MP opinion first, partition right after the conference if appeal is renounced; electronic/fax transmission and
  diary order of remote requests (0-16 h / 16-24 h); experimental period to 2008-05-30 and its exclusions (75 %).
* Portaria 68-C/2008 [anexo] arts. 7, 9, 10, 11: attendance and representation, no-show consequences, 5-day
  justification; 3 months plus at most 2 of extension; grounds of termination and 5-day report; written agreement,
  one copy per participant, one month to renew the complaint.
* Portaria 377/2008 arts. 6, 7, 11: retirement presumed at 70; monthly income (fiscally proven net income, RMMG
  floor, unemployed: better of indexed 3-year average or subsidy); absolute permanent incapacity: capital, two
  thirds of it, or four years of net income (≥ 65 back to two thirds); preference for a rent of ≥ 2/3.
* Portaria 622/2008 art. 2: land-registry certificate, copy and information fees (two readings of the 150 € limit).
* Portaria 629/2009 art. 1: fishing window (Sunday 19 h to Saturday 10 h), five trips a week, catch limits per
  species (seasonal for amêijoa-branca), logbook, landing ports, stricter OP limits.
* Portaria 312/2009 arts. 2, 5: suspension/inclusion in the public execution list (60 days, plan), voluntary
  recognition, 30-day decision.
* Portaria 696/2009 art. 4-A: certidão permanente for 1, 3 or 5 years, renewal by the end of the term.

## Triaged
* Portaria 68-C/2008 [anexo] art. 16 (non-exhaustive list of information duties, organisational).

## Modelling choices and readings
* Working-day counts (Portaria 1594/2007) are inputs (`Nat`): holidays are not in the text. "Só pode ser marcada
  para uma data posterior a N dias úteis ... se esta for a vontade dos interessados" = the date is at most N working
  days after the request, or the parties wanted a later one.
* Periods in months/years use `Law.Prazos.addMonths` (CC 279 c)). Day periods use `Date.toDays`; hours are given as
  elapsed hours. The start of the 5-day periods of Portaria 68-C/2008 arts. 7 n.º 7 and 10 n.º 2 is a parameter
  where the text does not fix it (art. 7 n.º 7).
* "Prazo mínimo de três anos civis" (Portaria 197/2006 arts. 5 n.º 2 b), 6 n.º 3 b)): three full calendar years
  after the year of issue (discard allowed from 1 January of year + 4). Counting the year of issue would allow it
  one year earlier (`retention_readings_differ`). Art. 7 (DGPA register, "três anos", not "civis") uses 36 months.
* Portaria 377/2008: anexo III (the capital formula) is "ver documento original" in the DB; the capital is an
  input. Two thirds are computed exactly as `2 * c / 3` in cents (floor; the text does not round). "Quatro anos de
  rendimentos líquidos" = 48 × the monthly net income of art. 6 n.os 2-4 (via art. 7 n.º 1 c)). Rates in
  milli-percent (60 % = 60000; 75 % = 75000).
* Portaria 377/2008 art. 6 n.os 3-4: whether the RMMG floor of n.º 3 also applies to the n.º 4 amount of an
  unemployed victim is not stated; both readings are modelled (`unemployedIncomeA` without floor,
  `unemployedIncomeB` with it) and differ whenever the better of average and subsidy is below the RMMG
  (`unemployed_readings_differ`).
* Portaria 622/2008 art. 2 n.º 3.1: «Por cada página a mais - (euro) 1 até ao limite de (euro) 150» is read either as
  a cap on the extra-page charge (total ≤ 180 €) or on the whole charge (total ≤ 150 €); they differ from 131 pages
  (`page_cap_readings_differ`).
* Portaria 629/2009: the "semana" for trips and weekly limits is the fishing week opened on Sunday at 19 h; the
  caller supplies the daily, weekly and monthly totals per species group.

## Findings
None.

## Notes (not findings)
* Portaria 197/2006 art. 8 refers to «a taxa de registo a que se refere o n.º 2 do artigo 6.º»: the fee is named in
  art. 6 n.º 1 h); n.º 2 only says where it is paid. Art. 6 n.º 3 «notas de venda a que se refere o número
  anterior» likewise points to n.º 2, which mentions them only through n.º 1 f)-g). Both are harmless.
* Portaria 1594/2007 art. 2 n.º 2 (applied to conjugal partition by art. 5 n.º 8) and art. 5 n.º 5 overlap: with
  documents delivered 2 to 4 working days before, the date is "assured" by n.º 5 yet may be rescheduled under art. 2
  n.º 2 if indispensable (`docs_window_2_to_4`). N.º 5 is a necessary condition, so there is no contradiction.
* Portaria 1594/2007 art. 5 n.º 4: when a parental agreement is presented, the date is set only after the MP's
  favourable opinion; if it arrives later than 5 working days after the request, no date satisfies n.º 2 without the
  parties' will (`mp_opinion_late_needs_parties_will`). Read as a special rule displacing n.º 2.
* Portaria 1594/2007 art. 9 n.º 3: a request received at exactly 16:00 falls in both a) and b)
  (`sixteen_hours_in_both`); the DB text gives no tie-break.
* Portaria 1594/2007 art. 12 n.º 3 b) speaks of «algum dos herdeiros» in a conjugal partition (copied from n.º 2 b));
  encoded as "one of the parties". During the experimental period art. 3 n.º 1 a) (foreign succession law) can never
  apply to a promoted procedure (`foreign_succession_unreachable_in_trial`). Art. 12 is spent since 2008-05-30.
* Portaria 629/2009 art. 1: the DB shows a «2 -» without a «1 -»; the lettered list is read as n.º 1. Weekly limits
  bind before the trip cap: five trips at the daily amêijoa or castanhola maximum exceed the weekly one, and the
  castanhola monthly limit binds from the third full week (`weekly_binds_before_trips`, `monthly_binds_week3`).
* Portaria 377/2008 art. 7 n.º 4 sends lesados aged ≥ 65 with reconversion possible from n.º 3 (four years of
  income) to n.º 2 (two thirds of the capital); which is larger depends on anexo III, absent from the DB.

## Left out
The content of the transport-guide and sales-note models and the hygiene duties of Portaria 197/2006 art. 6 n.º 1
a)-d) (judgment inputs); the despacho 14 694/2003 income values (parameter); the anexo III capital formula of
Portaria 377/2008; CPC arts. 1420-1422 (Portaria 1594/2007 art. 5 n.º 6).
-/

namespace Law.Acts.Varios.P1985

open Law
open Law.Prazos (addMonths)

/-! ## Portaria 197/2006 -/

/-- Source: Portaria 197/2006 [corpo] art. 4 n.º 1 (vigor 2010-05-04). A DGPA authorization granted on `granted` is valid until 31 December of the same calendar year. -/
def authValidOn (granted d : Date) : Bool :=
  decide (granted ≤ d) && d.y == granted.y

/-- Source: Portaria 197/2006 [corpo] art. 4 n.º 2 (vigor 2010-05-04). The yearly fishing-licence renewal request must come with a copy of the last IRS or IRC return. -/
def renewalRequestComplete (renewalRequested lastIrsIrcCopy : Bool) : Bool :=
  renewalRequested && lastIrsIrcCopy

/-- Source: Portaria 197/2006 [corpo] art. 4 n.º 3 (vigor 2010-05-04). The DGPA may revoke the direct-sale authorization when the proven income is below the despacho 14 694/2003 values (a parameter). -/
def mayRevoke (provenIncome despachoValue : Cents) : Bool := decide (provenIncome < despachoValue)

/-- Source: Portaria 197/2006 [corpo] art. 4 n.º 4 (vigor 2010-05-04). Revocation must be communicated by 15 November of the year. -/
def revocationTimely (year : Nat) (communicated : Date) : Bool :=
  communicated.y == year && decide (communicated ≤ ⟨year, 11, 15⟩)

/-- Live bivalves, marine gastropods, echinoderms and tunicates versus other fish. -/
inductive Catch | liveShellfish | other deriving DecidableEq, Repr

/-- Where the movement of the fish ends. -/
inductive Destination | saleConcluded | purificationOrDispatchCentre deriving DecidableEq, Repr

/-- Source: Portaria 197/2006 [corpo] art. 5 n.º 1 (vigor 2010-05-04). A DGPA transport guide must accompany the fish from capture/landing until the sale is concluded, or, for live shellfish, until entry in a purification or dispatch centre. -/
def guideCoversTo (c : Catch) (dst : Destination) : Bool :=
  match dst with
  | .saleConcluded => true
  | .purificationOrDispatchCentre => c == .liveShellfish

/-- Source: Portaria 197/2006 [corpo] art. 5 n.º 2 (vigor 2010-05-04). Formalities on buying guides: holder's name and licence number filled in at purchase; copies kept at least three calendar years (discard allowed from `issueYear + 4`). -/
def guideFormalitiesMet (filledAtPurchase : Bool) (issueYear discardYear : Nat) : Bool :=
  filledAtPurchase && decide (discardYear ≥ issueYear + 4)

/-- Alternative reading of "três anos civis" counting the year of issue. -/
def retentionCountingIssueYear (issueYear discardYear : Nat) : Bool := decide (discardYear ≥ issueYear + 3)

theorem retention_readings_differ (y : Nat) :
    guideFormalitiesMet true y (y + 3) = false ∧ retentionCountingIssueYear y (y + 3) = true := by
  simp [guideFormalitiesMet, retentionCountingIssueYear]

/-- Day 15 of the month following `d`. -/
def day15NextMonth (d : Date) : Date :=
  if d.m = 12 then ⟨d.y + 1, 1, 15⟩ else ⟨d.y, d.m + 1, 15⟩

/-- Source: Portaria 197/2006 [corpo] art. 6 n.º 1 f) (vigor 2010-05-04). Copy of the sales-note duplicates delivered or sent within 48 hours of the first sale. -/
def duplicateCopyTimely (hoursAfterFirstSale : Nat) : Bool := decide (hoursAfterFirstSale ≤ 48)

/-- Source: Portaria 197/2006 [corpo] art. 6 n.º 1 g) (vigor 2010-05-04). When the duplicates were not delivered within 48 hours, the originals must be delivered by day 15 of the following month. -/
def originalsTimely (hoursAfterFirstSale : Nat) (sale delivered : Date) : Bool :=
  duplicateCopyTimely hoursAfterFirstSale || decide (delivered ≤ day15NextMonth sale)

/-- Source: Portaria 197/2006 [corpo] art. 6 n.º 1 h) (vigor 2010-05-04). Social-security, IVA and registration-fee amounts paid by day 15 of the following month. -/
def paymentsTimely (sale paid : Date) : Bool := decide (paid ≤ day15NextMonth sale)

/-- Source: Portaria 197/2006 [corpo] art. 6 n.º 2 (vigor 2010-05-04). Obligations e) to h) are fulfilled at the DOCAPESCA services nearest the holder's residence. -/
def fulfilledAtRightPlace (atNearestDocapesca : Bool) : Bool := atNearestDocapesca

/-- Source: Portaria 197/2006 [corpo] art. 6 n.º 3 (vigor 2010-05-04). Sales-note book filled at purchase; each note in triplicate (original with the fish, duplicate to the auction/DOCAPESCA post, triplicate kept at least three calendar years). -/
def salesNotesOk (filledAtPurchase triplicate : Bool) (issueYear discardYear : Nat) : Bool :=
  filledAtPurchase && triplicate && decide (discardYear ≥ issueYear + 4)

theorem december_sale_rolls_year (y d : Nat) : day15NextMonth ⟨y, 12, d⟩ = ⟨y + 1, 1, 15⟩ := by
  simp [day15NextMonth]

/-- Source: Portaria 197/2006 [corpo] art. 7 (vigor 1900-01-01). The DGPA keeps the register of guide and sales-note books sold for three years. -/
def dgpaRegisterKeptUntil (sold : Date) : Date := addMonths sold 36

/-- Source: Portaria 197/2006 [corpo] art. 8 (vigor 1900-01-01). The registration fee fixed by DOCAPESCA may not exceed 50 % of the fee charged to the producer at auction. -/
def registrationFeeOk (fee auctionFee : Cents) : Bool := decide (2 * fee ≤ auctionFee)

theorem registration_fee_max (a f : Cents) (h : registrationFeeOk f a = true) : f ≤ a / 2 := by
  have h' : 2 * f ≤ a := of_decide_eq_true h
  unfold Cents at *; omega

/-! ## Portaria 1594/2007 -/

/-- Source: Portaria 1594/2007 [corpo] art. 2 n.º 1 (vigor 1900-01-01). The succession procedure may be set more than 7 working days after the request only if the parties so wish. -/
def baseDateAllowed (wdAfterRequest : Nat) (partiesWant : Bool) : Bool :=
  decide (wdAfterRequest ≤ 7) || partiesWant

/-- Source: Portaria 1594/2007 [corpo] art. 2 n.º 2 (vigor 1900-01-01). The date may be rescheduled if the parties' documents arrive less than 5 working days before it and rescheduling is absolutely indispensable. -/
def mayReschedule (docsWdBefore : Nat) (indispensable : Bool) : Bool :=
  decide (docsWdBefore < 5) && indispensable

/-- Source: Portaria 1594/2007 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Electronic or fax sending counts as making documents available, but the originals must still be shown at the procedure. -/
def docsOkAtProcedure (madeAvailable originalsShown : Bool) : Bool := madeAvailable && originalsShown

/-- Facts of a succession relevant to art. 3 n.º 1. -/
structure Succession where
  foreignLaw : Bool
  willOrSuccessionContract : Bool
  repudiation : Bool
  collation : Bool
  goodsOrRights : Nat
  sharesInOtherUndividedEstates : Bool
  futureGoods : Bool
  goodsAbroadOrForeignLaw : Bool

/-- Source: Portaria 1594/2007 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Special succession cases: foreign law, will or succession contract, repudiation, collation, or an estate with more than 15 goods, shares in other undivided estates, future goods, or goods abroad. -/
def Succession.special (s : Succession) : Bool :=
  s.foreignLaw || s.willOrSuccessionContract || s.repudiation || s.collation ||
    decide (s.goodsOrRights > 15) || s.sharesInOtherUndividedEstates || s.futureGoods ||
    s.goodsAbroadOrForeignLaw

/-- Source: Portaria 1594/2007 [corpo] art. 3 n.º 2 (vigor 1900-01-01). In the special cases the date is within 10 working days of the request, later only if the parties so wish; otherwise art. 2 n.º 1 (7 days). -/
def successionDateAllowed (s : Succession) (wdAfterRequest : Nat) (partiesWant : Bool) : Bool :=
  decide (wdAfterRequest ≤ (if s.special then 10 else 7)) || partiesWant

theorem fifteen_vs_sixteen_goods :
    successionDateAllowed ⟨false, false, false, false, 15, false, false, false⟩ 9 false = false ∧
    successionDateAllowed ⟨false, false, false, false, 16, false, false, false⟩ 9 false = true := by decide

/-- Facts of a conjugal partition relevant to arts. 5-6. -/
structure Conjugal where
  foreignLawOrAtypicalConvention : Bool
  sharesInOtherUndividedEstates : Bool
  futureGoods : Bool
  notificationNeeded : Bool
  parentalAgreement : Bool

/-- Source: Portaria 1594/2007 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Special conjugal cases: foreign-law or atypical property regime, shares in other undivided estates, or future goods (limit 7 working days). -/
def Conjugal.special (c : Conjugal) : Bool :=
  c.foreignLawOrAtypicalConvention || c.sharesInOtherUndividedEstates || c.futureGoods

/-- Source: Portaria 1594/2007 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Conjugal partition is set for the conference date, at most 5 working days after the request (n.º 3: after the presumed notification when one is needed), later only if the parties wish; art. 6 n.º 2 raises the limit to 7 in the special cases. `wdAfterTrigger` counts from the request or the presumed notification. -/
def conjugalDateAllowed (c : Conjugal) (wdAfterTrigger : Nat) (partiesWant : Bool) : Bool :=
  decide (wdAfterTrigger ≤ (if c.special then 7 else 5)) || partiesWant

/-- Source: Portaria 1594/2007 [corpo] art. 5 n.º 4 (vigor 1900-01-01). With an agreement on parental responsibilities for minor children, the date is set and notices sent only after the MP's favourable opinion is received. -/
def maySetConjugalDate (c : Conjugal) (mpFavourableReceived : Bool) : Bool :=
  !c.parentalAgreement || mpFavourableReceived

theorem mp_opinion_late_needs_parties_will (c : Conjugal) (w : Nat) (h : w > 7) :
    conjugalDateAllowed c w false = false := by
  unfold conjugalDateAllowed; cases c.special <;> simp <;> omega

/-- Source: Portaria 1594/2007 [corpo] art. 5 n.º 5 (vigor 1900-01-01). The scheduled dates are assured only if the parties' documents are delivered at least 2 working days before. -/
def dateAssured (docsWdBefore : Nat) : Bool := decide (docsWdBefore ≥ 2)

/-- Source: Portaria 1594/2007 [corpo] art. 5 n.º 7 (vigor 1900-01-01). The partition takes place immediately after the conference and the decree of separation or divorce, if the parties expressly renounced appeal. -/
def partitionImmediatelyAfterConference (decreed appealRenounced : Bool) : Bool := decreed && appealRenounced

/-- Source: Portaria 1594/2007 [corpo] art. 5 n.º 8 (vigor 1900-01-01). Art. 2 n.os 2-3 apply: rescheduling for documents delivered under 5 working days before, when indispensable. -/
def conjugalMayReschedule (docsWdBefore : Nat) (indispensable : Bool) : Bool :=
  mayReschedule docsWdBefore indispensable

theorem docs_window_2_to_4 (k : Nat) (h1 : 2 ≤ k) (h2 : k ≤ 4) :
    dateAssured k = true ∧ conjugalMayReschedule k true = true := by
  simp [dateAssured, conjugalMayReschedule, mayReschedule]; omega

/-- Source: Portaria 1594/2007 [corpo] art. 9 n.º 1 (vigor 1900-01-01). Registration requests are sent electronically, by fax only when electronic means are unavailable; copies of documents go along only when the registry has no electronic access to them. -/
def channelOk (electronicAvailable sentByFax : Bool) : Bool := !sentByFax || !electronicAvailable

def copiesRequired (registryHasElectronicAccess : Bool) : Bool := !registryHasElectronicAccess

/-- Source: Portaria 1594/2007 [corpo] art. 9 n.º 2 (vigor 1900-01-01). The registry sends the parties a certificate free of charge. -/
def certificateFee : Cents := 0

inductive DiarySlot | afterLastPersonalToday | beforeFirstPersonalNextDay deriving DecidableEq, Repr

/-- Source: Portaria 1594/2007 [corpo] art. 9 n.º 3 (vigor 1900-01-01). Remote requests (minute of reception, 0-1440) are annotated after today's last personal presentation if received between 0 and 16 h, before the next day's first one if between 16 and 24 h. -/
def diarySlots (minute : Nat) : List DiarySlot :=
  (if minute ≤ 960 then [.afterLastPersonalToday] else []) ++
    (if 960 ≤ minute ∧ minute ≤ 1440 then [.beforeFirstPersonalNextDay] else [])

theorem sixteen_hours_in_both :
    diarySlots 960 = [.afterLastPersonalToday, .beforeFirstPersonalNextDay] := by decide

/-- Source: Portaria 1594/2007 [corpo] art. 13 n.º 1 (vigor 1900-01-01). In force the day after publication (2007-12-17). -/
def p1594InForce : Date := (⟨2007, 12, 17⟩ : Date).addDays 1

/-- Source: Portaria 1594/2007 [corpo] art. 12 n.º 1 (vigor 1900-01-01). The experimental period starts after entry into force and ends on 30 May 2008. -/
def inExperimentalPeriod (d : Date) : Bool := decide (p1594InForce ≤ d) && decide (d ≤ ⟨2008, 5, 30⟩)

/-- Company-share condition of art. 12 n.os 2 b) and 3 b) (share in milli-percent). -/
def companySharesBar (sharesInSocQuotasNomeColComandita companiesOwnImmovables : Bool)
    (maxPartyShare : Rate) (partnersReducedToSpousesInCommunity : Bool) : Bool :=
  sharesInSocQuotasNomeColComandita && companiesOwnImmovables &&
    (decide (maxPartyShare ≥ 75000) || partnersReducedToSpousesInCommunity)

/-- Source: Portaria 1594/2007 [corpo] art. 12 n.º 2 (vigor 1900-01-01). During the experimental period a simplified succession cannot be promoted under foreign law, with the company-share bar, or when the partition splits buildings, creates horizontal property, or creates/increases co-ownership of rural land. -/
def successionPromotable (d : Date) (foreignLaw companyBar splitsOrHorizontal ruralCoOwnership : Bool) : Bool :=
  !inExperimentalPeriod d || !(foreignLaw || companyBar || splitsOrHorizontal || ruralCoOwnership)

/-- Source: Portaria 1594/2007 [corpo] art. 12 n.º 3 (vigor 1900-01-01). Same bars for the conjugal partition, with only foreign-law property regimes excluded (not atypical conventions). -/
def conjugalPromotable (d : Date) (foreignLawRegime companyBar splitsOrHorizontal ruralCoOwnership : Bool) : Bool :=
  !inExperimentalPeriod d || !(foreignLawRegime || companyBar || splitsOrHorizontal || ruralCoOwnership)

theorem foreign_succession_unreachable_in_trial (d : Date) (h : inExperimentalPeriod d = true) (b1 b2 b3 : Bool) :
    successionPromotable d true b1 b2 b3 = false := by
  simp [successionPromotable, h]

theorem trial_bounds :
    p1594InForce = ⟨2007, 12, 18⟩ ∧ inExperimentalPeriod ⟨2008, 5, 30⟩ = true ∧
    inExperimentalPeriod ⟨2008, 5, 31⟩ = false := by decide

/-! ## Portaria 68-C/2008 (Regulamento do SMP) -/

/-- Source: Portaria 68-C/2008 [anexo] art. 7 n.º 2 (vigor 1900-01-01). The complainant takes the offended party's place if the latter lacks discernment to understand the complaint right or died without renouncing it. -/
def complainantReplacesOffended (lacksDiscernment diedWithoutRenouncing : Bool) : Bool :=
  lacksDiscernment || diedWithoutRenouncing

/-- Source: Portaria 68-C/2008 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Legal persons are represented by an agent with special powers to withdraw, confess and settle. -/
def legalPersonProperlyRepresented (desistir confessar transigir : Bool) : Bool :=
  desistir && confessar && transigir

inductive AbsenceOutcome | newDate | informMPToEnd | proceed deriving DecidableEq, Repr

/-- Source: Portaria 68-C/2008 [anexo] art. 7 n.º 4 (vigor 1900-01-01). n.º 4-5: a timely notice of impossibility gives a new date; missing the new date or an unjustified absence makes the mediator inform the MP to end mediation. -/
def absenceOutcome (absent noticeInTime isRescheduledSession justified : Bool) : AbsenceOutcome :=
  if !absent then .proceed
  else if isRescheduledSession || !justified then .informMPToEnd
  else if noticeInTime then .newDate
  else .informMPToEnd

/-- Source: Portaria 68-C/2008 [anexo] art. 7 n.º 7 (vigor 1900-01-01). A mediator unable to give prior notice justifies the absence to GRAL within five days (start date supplied by the caller). -/
def mediatorJustificationTimely (start just : Date) : Bool := decide (just.toDays ≤ start.toDays + 5)

/-- Source: Portaria 68-C/2008 [anexo] art. 9 n.º 1 (vigor 1900-01-01). n.º 1-2: mediation ends at most three months after remittance, extensible by the MP, on the mediator's request, with a strong chance of agreement and the participants' consent, by at most two months. -/
def mediationDeadline (remitted : Date) (extMonths : Nat) (strongChance participantsAgree mpGrants : Bool) : Date :=
  if strongChance && participantsAgree && mpGrants then addMonths remitted (3 + min extMonths 2)
  else addMonths remitted 3

theorem extension_capped (r : Date) (e : Nat) (b : Bool) :
    mediationDeadline r e true true b = mediationDeadline r (min e 2) true true b := by
  cases b <;> simp [mediationDeadline]

/-- Source: Portaria 68-C/2008 [anexo] art. 10 n.º 1 (vigor 1900-01-01). Mediation ends when the deadline passes without agreement, consent is revoked, agreement proves impossible, or the agreement is signed. -/
def mediationEnds (deadlinePassed agreed consentRevoked impossible signed : Bool) : Bool :=
  (deadlinePassed && !agreed) || consentRevoked || impossible || signed

/-- Source: Portaria 68-C/2008 [anexo] art. 10 n.º 2 (vigor 1900-01-01). The result is reported to GRAL at most five days after the signature or the finding of impossibility. -/
def resultReportTimely (event report : Date) : Bool := decide (report.toDays ≤ event.toDays + 5)

/-- Source: Portaria 68-C/2008 [anexo] art. 11 n.º 3 (vigor 1900-01-01). One copy of the agreement per participating party. -/
def agreementCopies (participants : Nat) : Nat := participants

/-- Source: Portaria 68-C/2008 [anexo] art. 11 n.º 2 (vigor 1900-01-01). If the agreement is not complied with in the fixed period, the offended party may renew the complaint within one month (from the end of that period), reopening the inquiry. -/
def complaintRenewalAllowed (complied : Bool) (complianceEnd renewal : Date) : Bool :=
  !complied && decide (complianceEnd < renewal) && decide (renewal ≤ addMonths complianceEnd 1)

/-! ## Portaria 377/2008 -/

/-- Source: Portaria 377/2008 [decreto] art. 6 n.º 1 b) (vigor 1900-01-01). For the surviving spouse or disabled dependent child, the victim is presumed to retire at 70; years of support = 70 − age at the accident (art. 12). -/
def yearsUntilRetirement (ageAtAccident : Nat) : Nat := 70 - ageAtAccident

/-- Source: Portaria 377/2008 [decreto] art. 6 n.º 3 (vigor 1900-01-01). n.º 2-3: monthly income = fiscally proven net income; the RMMG when there is no return, no fixed profession, or income below the RMMG. -/
def monthlyIncome (declared : Option Cents) (hasProfession : Bool) (rmmg : Cents) : Cents :=
  match declared with
  | some x => if hasProfession && decide (x ≥ rmmg) then x else rmmg
  | none => rmmg

/-- Source: Portaria 377/2008 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Unemployed victim of working age with a profession: the more favourable of the indexed 3-year net average and the unemployment subsidy (reading A: no RMMG floor). -/
def unemployedIncomeA (avg3Indexed subsidy : Cents) : Cents := max avg3Indexed subsidy

/-- Reading B: the n.º 3 RMMG floor also applies. -/
def unemployedIncomeB (avg3Indexed subsidy rmmg : Cents) : Cents := max (max avg3Indexed subsidy) rmmg

theorem unemployed_readings_differ (a s r : Cents) (h : max a s < r) :
    unemployedIncomeA a s < unemployedIncomeB a s r := by
  unfold Cents at *; simp only [unemployedIncomeA, unemployedIncomeB] at *; omega

inductive IPA | absoluteAllWork | habitualNoReconversion | habitualWithReconversion deriving DecidableEq, Repr

/-- Source: Portaria 377/2008 [decreto] art. 7 n.º 2 (vigor 1900-01-01). n.º 1-4: absolute incapacity → anexo III capital; for the habitual profession without reconversion → two thirds of it; with reconversion → four years of net income, except from age 65 → two thirds of the capital. -/
def ipaProposal (k : IPA) (age : Nat) (capital monthlyNet : Cents) : Cents :=
  match k with
  | .absoluteAllWork => capital
  | .habitualNoReconversion => 2 * capital / 3
  | .habitualWithReconversion => if age ≥ 65 then 2 * capital / 3 else 48 * monthlyNet

theorem age65_cliff (c m : Cents) :
    ipaProposal .habitualWithReconversion 64 c m = 48 * m ∧
    ipaProposal .habitualWithReconversion 65 c m = 2 * c / 3 := by
  simp [ipaProposal]

/-- Source: Portaria 377/2008 [decreto] art. 11 (vigor 1900-01-01). For lesados under 25 or with incapacity ≥ 60 % the proposal should preferably be a rent (or mixed) reserving at least two thirds for the rent, save specially justified cases. -/
def rentPreferred (age : Nat) (incapacity : Rate) : Bool := decide (age < 25) || decide (incapacity ≥ 60000)

def rentShareOk (rentPart total : Cents) (speciallyJustified : Bool) : Bool :=
  speciallyJustified || decide (3 * rentPart ≥ 2 * total)

/-! ## Portaria 622/2008 art. 2 -/

/-- Per-building charge: first building plus each further one (n ≥ 1). -/
def perBuilding (first extra : Cents) (n : Nat) : Cents := first + extra * ((n - 1 : Nat) : Int)

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 1 (vigor 2015-11-01). Negative certificate: 30 € for one building, 16 € per further building. -/
def negativeCertFee (buildings : Nat) : Cents := perBuilding 3000 1600 buildings

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 2 (vigor 2015-11-01). Certificate or copy of registration acts: 30 € for one building, 16 € per further building. -/
def actsCertFee (buildings : Nat) : Cents := perBuilding 3000 1600 buildings

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 3 (vigor 2015-11-01). Certificate or copy of documents: 30 € up to 10 pages, 1 € per further page up to 150 € (reading A: cap on the extra-page charge). -/
def docsCertFeeA (pages : Nat) : Cents := 3000 + min (100 * ((pages - 10 : Nat) : Int)) 15000

/-- Reading B: the 150 € limit caps the whole charge. -/
def docsCertFeeB (pages : Nat) : Cents := min (3000 + 100 * ((pages - 10 : Nat) : Int)) 15000

theorem page_cap_readings_differ :
    docsCertFeeA 130 = docsCertFeeB 130 ∧ docsCertFeeA 131 ≠ docsCertFeeB 131 ∧
    docsCertFeeA 1000 = 18000 ∧ docsCertFeeB 1000 = 15000 := by decide

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 4 (vigor 2015-11-01). Each certificate on a periodic residence right: 12 €. -/
def drhpCertFee : Cents := 1200

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 5 (vigor 2015-11-01). Written information: 11 € for one building, 5 € per further building. -/
def writtenInfoFee (buildings : Nat) : Cents := perBuilding 1100 500 buildings

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 6 (vigor 2015-11-01). Written information not on buildings: 15 €. -/
def otherInfoFee : Cents := 1500

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 7 (vigor 2015-11-01). Uncertified photocopy 1 € per page; n.º 7.1: digital PDF copy 0,50 € per page. -/
def uncertifiedCopyFee (pages : Nat) (pdf : Bool) : Cents := (if pdf then 50 else 100) * (pages : Int)

/-- Source: Portaria 622/2008 [corpo] art. 2 n.º 8 (vigor 2015-11-01). The amount paid for certificates and copies is refunded when issuance is refused. -/
def refund (paid : Cents) (refused : Bool) : Cents := if refused then paid else 0

/-! ## Portaria 629/2009 art. 1 -/

/-- Source: Portaria 629/2009 [corpo] art. 1 (vigor 2017-02-14). a): ganchorra fishing allowed from Sunday 19 h to Saturday 10 h (weekday 0 = Monday … 6 = Sunday, hour 0-23). -/
def fishingAllowedAt (weekday hour : Nat) : Bool :=
  if weekday = 6 then decide (hour ≥ 19)
  else if weekday = 5 then decide (hour < 10)
  else decide (weekday < 5)

/-- Amêijoa-branca high season: 15 July-15 September and 15 December-15 January. -/
def ameijoaHighSeason (d : Date) : Bool :=
  (d.m == 7 && decide (d.d ≥ 15)) || d.m == 8 || (d.m == 9 && decide (d.d ≤ 15)) ||
    (d.m == 12 && decide (d.d ≥ 15)) || (d.m == 1 && decide (d.d ≤ 15))

/-- Source: Portaria 629/2009 [corpo] art. 1 (vigor 2017-02-14). c) i): amêijoa-branca limits per vessel (kg): high season 2100/week and 1050/day, otherwise 1800/week and 900/day. Returns (daily, weekly). -/
def ameijoaLimits (d : Date) : Nat × Nat := if ameijoaHighSeason d then (1050, 2100) else (900, 1800)

/-- Catch totals (kg) of one vessel. -/
structure Catches where
  ameijoaDay : Nat
  ameijoaWeek : Nat
  castanholaDay : Nat
  castanholaWeek : Nat
  castanholaMonth : Nat
  conquilhaDay : Nat
  longueiraoDay : Nat
  otherDay : Nat

/-- Source: Portaria 629/2009 [corpo] art. 1 (vigor 2017-02-14). b)-e): at most five trips a week; catch limits of c) (castanhola 1000/day, 2000/week, 5000/month; conquilha 200/day; longueirão 100/day; others 750/day); logbook whatever the vessel length; landing at Aveiro, Matosinhos or Figueira da Foz. -/
def vesselCompliant (d : Date) (tripsThisWeek : Nat) (c : Catches) (logbook landedAtListedPort : Bool) : Bool :=
  decide (tripsThisWeek ≤ 5) &&
  decide (c.ameijoaDay ≤ (ameijoaLimits d).1) && decide (c.ameijoaWeek ≤ (ameijoaLimits d).2) &&
  decide (c.castanholaDay ≤ 1000) && decide (c.castanholaWeek ≤ 2000) && decide (c.castanholaMonth ≤ 5000) &&
  decide (c.conquilhaDay ≤ 200) && decide (c.longueiraoDay ≤ 100) && decide (c.otherDay ≤ 750) &&
  logbook && landedAtListedPort

/-- Source: Portaria 629/2009 [corpo] art. 1 (vigor 2017-02-14). n.º 2: producer organisations may set other limits, without prejudice to the statutory maxima: the binding limit is the lower one. -/
def effectiveLimit (op : Option Nat) (s : Nat) : Nat :=
  match op with
  | some o => min o s
  | none => s

theorem weekly_binds_before_trips (d : Date) :
    5 * (ameijoaLimits d).1 > (ameijoaLimits d).2 ∧ 5 * 1000 > 2000 := by
  unfold ameijoaLimits; split <;> decide

theorem monthly_binds_week3 : 3 * 2000 > 5000 ∧ 2 * 2000 ≤ 5000 := by decide

theorem window_edges :
    fishingAllowedAt 6 18 = false ∧ fishingAllowedAt 6 19 = true ∧
    fishingAllowedAt 5 9 = true ∧ fishingAllowedAt 5 10 = false := by decide

/-! ## Portaria 312/2009 -/

/-- Source: Portaria 312/2009 [corpo] art. 2 n.º 1 (vigor 2013-09-01). n.º 1 and 4: recognition is optional and open to any public or private legal person meeting the application requirements. -/
def mayApplyForRecognition (legalPerson meetsRequirements : Bool) : Bool := legalPerson && meetsRequirements

/-- Source: Portaria 312/2009 [corpo] art. 2 n.º 3 (vigor 2013-09-01). a): an over-indebted debtor's entries are suspended for 60 days after the first contact and while a plan drawn up with the accredited entity is complied with. -/
def entriesSuspended (daysSinceFirstContact : Nat) (planExists planComplied : Bool) : Bool :=
  decide (daysSinceFirstContact ≤ 60) || (planExists && planComplied)

/-- Source: Portaria 312/2009 [corpo] art. 2 n.º 3 (vigor 2013-09-01). b): entries are (re)included when no agreement was reached within 60 days or the plan is not complied with. -/
def entriesIncluded (daysSinceFirstContact : Nat) (planExists planComplied : Bool) : Bool :=
  (decide (daysSinceFirstContact > 60) && !planExists) || (planExists && !planComplied)

/-- After the 60 days the two rules are complementary. -/
theorem suspension_inclusion_partition (n : Nat) (h : n > 60) (p q : Bool) :
    entriesSuspended n p q = !entriesIncluded n p q := by
  have h1 : decide (n ≤ 60) = false := decide_eq_false (by omega)
  have h2 : decide (n > 60) = true := decide_eq_true h
  cases p <;> cases q <;> simp only [entriesSuspended, entriesIncluded, h1, h2] <;> rfl

/-- Within the 60 days, a plan already in breach makes a) and b) both apply. -/
theorem overlap_within_60 : entriesSuspended 30 true false = true ∧ entriesIncluded 30 true false = true := by decide

/-- Source: Portaria 312/2009 [corpo] art. 5 (vigor 2013-09-01). GRAL decides on recognition within 30 days of the application. -/
def recognitionDecisionTimely (applied decided : Date) : Bool := decide (decided.toDays ≤ applied.toDays + 30)

/-! ## Portaria 696/2009 art. 4-A -/

/-- Source: Portaria 696/2009 [corpo] art. 4-A n.º 1 (vigor 2012-10-01). The certidão permanente is available for 1, 3 or 5 years, renewable for equal periods. -/
def validTerm (years : Nat) : Bool := years == 1 || years == 3 || years == 5

def termEnd (start : Date) (years : Nat) : Date := addMonths start (12 * years)

/-- Source: Portaria 696/2009 [corpo] art. 4-A n.º 2 (vigor 2012-10-01). Renewal must take place by the end of the current term, for a period equal to it. -/
def renewalOk (start : Date) (years renewalYears : Nat) (renewal : Date) : Bool :=
  validTerm years && renewalYears == years && decide (renewal ≤ termEnd start years)

end Law.Acts.Varios.P1985
