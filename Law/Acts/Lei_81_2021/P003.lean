import Law.Common
import Law.Prazos.Counting

/-!
# Lei 81/2021, Anexo II (Código Mundial Antidopagem), Parte 1: artigos 5 e 7

## Articles formalized
5 (testing authority, testing at events, whereabouts, return of retired athletes), 7 (results management:
who is responsible, provisional suspensions, content of decisions, retired athletes).

## Modelling choices and readings
* Authority (5.2) is a `Bool` per anti-doping organisation (ADO) type, computed from facts about the athlete
  (`Athlete`). WADA's authority under "artigo 20.7.10" is an input, since that article is not in this batch.
* 5.3.1: at an international event the responsible organisation is the one that runs the event; at a national event
  it is the national ADO (NADO). 5.3.2: an ADO that is not responsible may test at the venue with the permission of the
  event body, or with WADA's approval after the event body was consulted ("a AMA não deve aprovar ... antes de
  consultar"); WADA's decision is final, so it is a `Bool` input.
* 5.5: "grupo-alvo" membership is a `Bool`; consequences under Code article 2.4 apply only to athletes in the pool.
  The notification duty (before inclusion and on removal) is a duty of the ADO and is not made a condition of the
  consequence, because the text does not say so. The permitted uses of whereabouts data are an enumeration.
* 5.6.1 / 5.6.2: "seis meses de antecedência" is counted back from the competition
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month. The
  remaining suspension in 5.6.2 is given in months. WADA's exception is stated for 5.6.1 only and is
  not extended to 5.6.2.
* 7.1.1: "no prazo de sete dias, a contar da data de notificação" is inclusive of the 7th day, as in P005.
* 7.4.1: the signatory's four capacities are one `Bool` (`capacityOk`). "Elimination" of the mandatory suspension is
  the athlete's proof (i) of possible contaminated product or (ii) of entitlement to the reduced period of 10.2.4.1
  for a recreational substance. If the mandatory case is eliminated, the text does not say whether the optional rule
  of 7.4.2 can still be used; `optionalAllowed` only covers cases outside 7.4.1.
* 7.4.3 overrides 7.4.1 and 7.4.2 ("Não obstante"): without a hearing opportunity in the ADO's rules no provisional
  suspension can be imposed (`no_hearing_no_suspension`).
* 7.4.4: the athlete may accept up to the last day of the 10-day period, or before the day of the first competition
  after the report/notification, whichever is later. If the athlete does not compete again the second limb does not
  exist and only the 10-day limb applies (the text is silent).
* 7.1 default rule: the ADO that initiated and conducted the sample collection; if none, the first to notify.
  The exceptions 6.6 and 6.8 are not in this batch and are an input (`override`).

## Findings
None.

## Left out
5.1, 5.1.1, 5.4.1, 5.4.2, 5.7 (purposes and duties delegated to the International Standard for Testing, no decidable
condition); 5.6.2 duty to notify the sanctioning ADO of the retirement; 7.4.3 last sentence (the ADO's rules must
provide an expedited appeal; a duty on the rules, not a condition of imposing); 7 introductory paragraph (principles; minimum criteria are those of
the International Standard for Results Management), 7.1.1 (CAS single arbitrator, expedited review), 7.2 and 7.6
(only refer to the International Standard and to article 14), 7.1.4 content of the event body's hearing (covered by
`decisionIssues`), 7.1.6 transmission to WADA through ADAMS (no period).
-/

namespace Law.Acts.Lei_81_2021.P003

open Law
open Law.Prazos (mesesAntes)

/-! ## Artigo 5 -/

/-- Facts about an athlete that decide which organisations may test. -/
structure Athlete where
  /-- national, resident, licence holder or member of a sports organisation of the country (5.2.1) -/
  linkedToCountry : Bool
  /-- present in the country of the NADO (5.2.1) -/
  presentInCountry : Bool
  /-- under the rules of the international federation, or member/licence holder of it or of its national federations (5.2.2) -/
  underIntFederation : Bool
  /-- participates in an event of the major event organisation (5.2.3) -/
  inItsEvent : Bool
  /-- entered in a future event of the major event organisation, or otherwise subject to its authority for a future event (5.2.3) -/
  enteredFutureEvent : Bool
  /-- the athlete has retired (5.2.5) -/
  retired : Bool

/-- Whether the test is in or out of competition. -/
inductive Timing | inCompetition | outOfCompetition
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 2.1 (vigor 1900-01-01). A NADO may test, in and out of competition, athletes linked to its country or present in it. -/
def nadoAuthority (a : Athlete) : Bool := a.linkedToCountry || a.presentInCountry

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 2.2 (vigor 1900-01-01). An international federation may test, in and out of competition, athletes under its rules. -/
def intFederationAuthority (a : Athlete) : Bool := a.underIntFederation

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 2.3 (vigor 1900-01-01). A major event organisation may test in competition at its events, and out of competition athletes entered in (or subject to its authority for) a future event. -/
def majorEventAuthority (a : Athlete) : Timing → Bool
  | .inCompetition => a.inItsEvent
  | .outOfCompetition => a.enteredFutureEvent

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 2.4 (vigor 1900-01-01). WADA may test in and out of competition as defined in article 20.7.10 (the condition is an input). -/
def wadaAuthority (art20_7_10 : Bool) : Bool := art20_7_10

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 2.5 (vigor 1900-01-01). An ADO may test any athlete over whom it has authority who has not retired, including athletes serving a suspension. -/
def canTest (hasAuthority : Bool) (a : Athlete) : Bool := hasAuthority && !a.retired

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 2.6 (vigor 1900-01-01). When testing is delegated to a NADO, it may collect additional samples or instruct additional analyses at its own cost, and must then notify the delegating federation or major event organisation. -/
def mustNotifyDelegator (additionalSamples additionalAnalysis : Bool) : Bool :=
  additionalSamples || additionalAnalysis

/-- Who bears the cost of the additional samples or analyses of 5.2.6. -/
inductive Payer | nado | delegator
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 2.6 (vigor 1900-01-01). Additional samples and analyses under a delegation are at the NADO's expense. -/
def additionalTestingPayer : Payer := Payer.nado

/-- The organisation responsible for testing at an event venue. -/
inductive Org | eventOrganiser | nado | other
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 3.1 (vigor 1900-01-01). Only one organisation tests at the venue during the event period: the organiser of an international event, the NADO for a national event. -/
def venueResponsible (internationalEvent : Bool) : Org :=
  if internationalEvent then Org.eventOrganiser else Org.nado

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 3.1 (vigor 1900-01-01). On request of the event body, tests during the event period away from the venue must be coordinated with it. -/
def mustCoordinateOffVenue (requestedByEventBody : Bool) : Bool := requestedByEventBody

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 3.2 (vigor 1900-01-01). An ADO that otherwise has authority to test (`hasAuthority`) and is not responsible for the event may test at the venue if the event body permits, or if WADA, after consulting the event body, approves. -/
def mayTestAtVenue (hasAuthority isResponsible permissionGranted wadaApproves wadaConsultedEventBody : Bool) : Bool :=
  hasAuthority && (isResponsible || permissionGranted || (wadaApproves && wadaConsultedEventBody))

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 3.2 (vigor 1900-01-01). Tests authorised under 5.3.2 count as out-of-competition tests unless the authorisation says otherwise. -/
def authorisedVenueTestTiming (authorisationSaysOtherwise : Option Timing) : Timing :=
  authorisationSaysOtherwise.getD Timing.outOfCompetition

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 3.2 (vigor 1900-01-01). Results management of an authorised venue test belongs to the ADO that initiated it, unless the event body's rules provide otherwise. -/
def venueTestResultsManager (initiator : Org) (eventBodyRulesOverride : Option Org) : Org :=
  eventBodyRulesOverride.getD initiator

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). Athletes in the target pool of their international federation or NADO must file whereabouts. -/
def mustFileWhereabouts (inTargetPool : Bool) : Bool := inTargetPool

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). Only athletes in the target pool are subject to the consequences of Code article 2.4 (whereabouts failures); for others the ADO may collect whereabouts but impose consequences other than those of 2.4. -/
def art24Consequences (inTargetPool : Bool) : Bool := inTargetPool

/-- Purposes for which whereabouts information may be used. -/
inductive WhereaboutsUse
  | planningCoordinationTesting   -- planear, coordenar ou realizar controlo de dopagem
  | biologicalPassportOrAnalytical -- informação relevante para passaporte biológico ou outros resultados analíticos
  | supportInvestigation          -- apoiar investigação de possível violação
  | supportProceedings            -- apoiar processos que aleguem violação
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). Whereabouts must be used exclusively for the four listed purposes. -/
def whereaboutsUseAllowed : WhereaboutsUse → Bool
  | .other => false
  | _ => true

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). Whereabouts must be destroyed once no longer relevant for the permitted purposes. -/
def mustDestroyWhereabouts (stillRelevantForAllowedPurpose : Bool) : Bool := !stillRelevantForAllowedPurpose

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 5 (vigor 1900-01-01). The athlete must be notified before entering the target pool and on leaving it. -/
def notificationDuties (entering leaving : Bool) : Bool := entering || leaving

/-- Add calendar months to a date; the day is clamped to the last day of the resulting month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 6.1 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. An international-level athlete, or a national-level one in a
target pool, who retired may not compete again before having been available for testing on written
notice to the federation and NADO six months ahead, unless WADA grants an exception. -/
def mayCompeteAfterRetirement (applies : Bool) (notice : Option Date) (competition : Date)
    (wadaException : Bool) : Bool :=
  !applies || wadaException ||
    (match notice with
     | none => false
     | some n => n.toDays ≤ (mesesAntes competition 6).toDays)

/-- Notice on 31 August for 28 February: the last day was 28 August. -/
example :
    mayCompeteAfterRetirement true (some ⟨2025, 8, 31⟩) ⟨2026, 2, 28⟩ false = false := by decide

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 6.1.1 (vigor 1900-01-01). Competitive results obtained in breach of 5.6.1 are disqualified, unless the athlete demonstrates that he could not reasonably have known the event was international or national. -/
def resultsDisqualified (competedInBreach athleteShowedCouldNotKnow : Bool) : Bool :=
  competedInBreach && !athleteShowedCouldNotKnow

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 6.2 (vigor 1900-01-01). Notice period, in months, for an athlete who retired while serving a suspension: six, or the remaining suspension at retirement if longer. -/
def retiredSuspendedNoticeMonths (remainingSuspensionMonths : Nat) : Nat :=
  max 6 remainingSuspensionMonths

/-- Source: Lei 81/2021 [anexo2] art. 5 n.º 6.2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. An athlete who retired while suspended may not compete in
international or national events before having been available for testing on prior written notice of
`retiredSuspendedNoticeMonths`. -/
def mayCompeteAfterSuspendedRetirement (notice : Option Date) (competition : Date)
    (remainingSuspensionMonths : Nat) : Bool :=
  match notice with
  | none => false
  | some n => n.toDays ≤
      (mesesAntes competition (retiredSuspendedNoticeMonths remainingSuspensionMonths)).toDays

/-- A suspended athlete who retires can be tested only if not retired; the retirement flag cuts all authority. -/
theorem retired_not_testable (h : Bool) (a : Athlete) (r : a.retired = true) : canTest h a = false := by
  simp [canTest, r]

/-- The six-month notice has no exception inside a suspension: more than six months remaining always lengthens the wait. -/
theorem noticeMonths_ge_six (r : Nat) : 6 ≤ retiredSuspendedNoticeMonths r := by
  unfold retiredSuspendedNoticeMonths; omega

theorem noticeMonths_mono {r s : Nat} (h : r ≤ s) :
    retiredSuspendedNoticeMonths r ≤ retiredSuspendedNoticeMonths s := by
  unfold retiredSuspendedNoticeMonths; omega

/-- With six months or less remaining, 5.6.2 coincides with 5.6.1 (without the exception). -/
theorem noticeMonths_short {r : Nat} (h : r ≤ 6) : retiredSuspendedNoticeMonths r = 6 := by
  unfold retiredSuspendedNoticeMonths; omega

/-- Exactly six months is enough; one day less is not (5.6.1). -/
example : mayCompeteAfterRetirement true (some ⟨2025, 1, 10⟩) ⟨2025, 7, 10⟩ false = true := by decide
example : mayCompeteAfterRetirement true (some ⟨2025, 1, 10⟩) ⟨2025, 7, 9⟩ false = false := by decide

/-- A notice that satisfies 5.6.1 can fail 5.6.2 when more than six months of the suspension remain, and the WADA
exception of 5.6.1 has no counterpart there. -/
theorem suspended_retiree_waits_longer :
    mayCompeteAfterRetirement true (some ⟨2025, 1, 10⟩) ⟨2025, 7, 10⟩ false = true ∧
    mayCompeteAfterSuspendedRetirement (some ⟨2025, 1, 10⟩) ⟨2025, 7, 10⟩ 24 = false := by decide

/-- Month-end clamping: a notice on 31 August is satisfied on 28 February. -/
theorem addMonths_clamp : addMonths ⟨2025, 8, 31⟩ 6 = ⟨2026, 2, 28⟩ := by decide

/-- Outside the target pool no whereabouts failure under 2.4 can arise. -/
theorem no_art24_outside_pool : art24Consequences false = false := rfl

/-- Without permission, WADA's approval alone is not enough: it must have consulted the event body first. -/
theorem wada_needs_consultation : mayTestAtVenue true false false true false = false := rfl

/-! ## Artigo 7 -/

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1 (vigor 1900-01-01). Default responsible ADO: the one that initiated and conducted sample collection, or, if there was none, the one that first notified the person of the alleged violation and investigated it; the exceptions (6.6, 6.8, 7.1.3 to 7.1.5) are an input and prevail. -/
def responsibleAdo {Ado : Type} (override : Option Ado) (collector firstNotifier : Option Ado) : Option Ado :=
  match override with
  | some o => some o
  | none => match collector with
    | some c => some c
    | none => firstNotifier

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1.1 (vigor 1900-01-01). An ADO involved in a dispute on responsibility may appeal WADA's decision to CAS within seven days of its notification. -/
def casAppealInTime (notified filing : Date) : Bool :=
  notified.toDays ≤ filing.toDays && filing.toDays ≤ notified.toDays + 7

/-- Which organisation is treated as having collected the samples under 7.1.2. -/
inductive Collector | nado | delegator
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1.2 (vigor 1900-01-01). If the NADO collects additional samples under 5.2.6 it is the collecting ADO; if it only instructs the laboratory to run additional analyses, the international federation or major event organisation that delegated is. -/
def collectingAdo (nadoCollectedAdditionalSamples : Bool) : Collector :=
  if nadoCollectedAdditionalSamples then Collector.nado else Collector.delegator

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1.3 (vigor 1900-01-01). Results management passes to the international federation (or a third party with authority) when the NADO's rules give it no authority over the person or when it refuses to exercise it. -/
def passesToInternationalFederation (nadoRulesGiveAuthority nadoRefuses : Bool) : Bool :=
  !nadoRulesGiveAuthority || nadoRefuses

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1.4 (vigor 1900-01-01). A major event organisation that takes only limited responsibility for results management must refer the case to the international federation to complete it. -/
def mustReferToFederation (limitedResponsibility : Bool) : Bool := limitedResponsibility

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1.5 (vigor 1900-01-01). If an ADO directed by WADA does not conduct results management within the reasonable time set by WADA, that is non-compliance. -/
def refusalIsNonCompliance (directedByWada refusedWithinWadaTime : Bool) : Bool :=
  directedByWada && refusedWithinWadaTime

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1.5 (vigor 1900-01-01). The refusing ADO must reimburse the costs and lawyers' fees of the ADO WADA designates instead; failing to reimburse is also non-compliance. -/
def reimbursementDefaultIsNonCompliance (replacementDesignated reimbursed : Bool) : Bool :=
  replacementDesignated && !reimbursed

/-- Who administers results management of a whereabouts failure. -/
inductive WhereaboutsAdmin | internationalFederation | nado
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 1.6 (vigor 1900-01-01). A whereabouts failure (filing failure or missed test) is administered by the international federation or NADO to which the athlete provided whereabouts. -/
def whereaboutsFailureAdmin (providedToFederation : Bool) : WhereaboutsAdmin :=
  if providedToFederation then WhereaboutsAdmin.internationalFederation else WhereaboutsAdmin.nado

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 3 (vigor 1900-01-01). Before notifying an alleged violation the ADO must check ADAMS and contact WADA and other relevant ADOs for prior violations. -/
def mayNotifyViolation (checkedAdams contactedWadaAndAdos : Bool) : Bool :=
  checkedAdams && contactedWadaAndAdos

/-- Kind of adverse finding that may lead to a provisional suspension. -/
inductive FindingKind | adverseAnalytical | adversePassport | otherViolation
  deriving DecidableEq, Repr

/-- Facts of a possible violation relevant to provisional suspension. -/
structure ProvCase where
  kind : FindingKind
  /-- for a passport finding, the review of the adverse passport finding is complete -/
  passportReviewComplete : Bool
  /-- the substance or method is a specified substance or specified method -/
  specified : Bool
  /-- the signatory is the event entity, team selector, applicable international federation, or ADO with results authority -/
  capacityOk : Bool
  /-- the athlete proved to the panel that the violation may involve a contaminated product -/
  contaminatedProven : Bool
  /-- recreational substance and the athlete proved entitlement to the reduced period of 10.2.4.1 -/
  recreationalReducedProven : Bool
  /-- the signatory adopted an optional rule under 7.4.2 -/
  optionalRuleAdopted : Bool
  /-- rules allow a prior hearing, or a summary hearing in due time after imposition (7.4.3 a, b) -/
  hearingAvailable : Bool

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.1 (vigor 1900-01-01). Scope of the mandatory provisional suspension: an adverse analytical finding, or an adverse passport finding after review, for a prohibited substance or method that is not specified. -/
def mandatoryScope (c : ProvCase) : Bool :=
  (c.kind == FindingKind.adverseAnalytical ||
    (c.kind == FindingKind.adversePassport && c.passportReviewComplete)) && !c.specified

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.1 (vigor 1900-01-01). The mandatory suspension is eliminated if the athlete proves a possible contaminated product, or a recreational substance with entitlement to the reduced period of 10.2.4.1. -/
def mandatoryEliminated (c : ProvCase) : Bool := c.contaminatedProven || c.recreationalReducedProven

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.1 (vigor 1900-01-01). A provisional suspension must be imposed (immediately or after review and notification under 7.2) when the case is in scope, the signatory has one of the four capacities and the suspension was not eliminated. -/
def mandatoryDuty (c : ProvCase) : Bool := mandatoryScope c && c.capacityOk && !mandatoryEliminated c

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.1 (vigor 1900-01-01). A panel decision not to eliminate the mandatory suspension on a contaminated-product claim is not appealable. -/
def contaminatedRefusalAppealable : Bool := false

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.2 (vigor 1900-01-01). A signatory may, by rule, impose a provisional suspension for violations outside 7.4.1 (specified substances, contaminated products, other violations) before the B sample analysis or the final hearing. -/
def optionalAllowed (c : ProvCase) : Bool := !mandatoryScope c && c.optionalRuleAdopted

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.3 (vigor 1900-01-01). A provisional suspension may be imposed only if the rules give the person a prior hearing, or a summary hearing in due time afterwards; this prevails over 7.4.1 and 7.4.2. -/
def provisionalSuspensionPermitted (c : ProvCase) : Bool :=
  c.hearingAvailable && (mandatoryDuty c || optionalAllowed c)

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.4 (vigor 1900-01-01). An athlete may voluntarily accept a provisional suspension by the last day of the 10-day period after the B sample report (or waiver) or notification of another violation, or before the day of the first competition after it, whichever is later. -/
def athleteMayAcceptVoluntarily (trigger accept : Date) (firstCompetitionAfter : Option Date) : Bool :=
  accept.toDays ≤ trigger.toDays + 10 ||
    (match firstCompetitionAfter with
     | none => false
     | some c => accept.toDays < c.toDays)

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.4 (vigor 1900-01-01). Another person may accept voluntarily within 10 days of notification of the violation. -/
def otherPersonMayAcceptVoluntarily (notified accept : Date) : Bool :=
  notified.toDays ≤ accept.toDays && accept.toDays ≤ notified.toDays + 10

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.4 (vigor 1900-01-01). If the person withdraws the voluntary acceptance, no credit is given for the time already served. -/
def creditForTimeServed (withdrewAcceptance : Bool) : Bool := !withdrewAcceptance

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.5 (vigor 1900-01-01). If a suspension rested on an A sample and the B sample (if requested) does not confirm it, no further provisional suspension may be imposed for a violation of 2.1. -/
def furtherProvisionalSuspensionAllowed (bAnalysed bConfirms : Bool) : Bool :=
  !(bAnalysed && !bConfirms)

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 4.5 (vigor 1900-01-01). An athlete or team removed from an event for a 2.1 violation not confirmed by the B sample may continue in the event if reinsertion is still possible without prejudice to the event. -/
def mayContinueInEvent (removedFor21 bNotConfirmed reinsertionPossible : Bool) : Bool :=
  removedFor21 && bNotConfirmed && reinsertionPossible

/-- Issues that a results management decision must address. -/
inductive Issue
  | violationOrSuspensionAndFacts   -- se houve violação ou se deve ser imposta suspensão provisória, factos, artigos violados
  | disqualification               -- desqualificações (9 e 10.10; 10.1 for event bodies)
  | lossOfMedalsPointsPrizes
  | ineligibilityPeriodAndStart
  | financialPenalties
  deriving DecidableEq, Repr

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 5 (vigor 1900-01-01). Issues a decision must determine: all five for an ordinary ADO (7.5.1); for a major event organisation limited to its event, at least the finding and facts and the disqualification and loss of medals, points and prizes (7.5.2); such an organisation need not set ineligibility or financial penalties beyond its event. -/
def decisionIssues (majorEventLimited : Bool) : List Issue :=
  if majorEventLimited then
    [.violationOrSuspensionAndFacts, .disqualification, .lossOfMedalsPointsPrizes]
  else
    [.violationOrSuspensionAndFacts, .disqualification, .lossOfMedalsPointsPrizes,
     .ineligibilityPeriodAndStart, .financialPenalties]

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 5 (vigor 1900-01-01). A decision may be limited in geographic or sport scope only for a major event organisation's own event (7.5.2); otherwise it may not (7.5.1). -/
def decisionScopeMayBeLimited (majorEventOrganisation : Bool) : Bool := majorEventOrganisation

/-- Source: Lei 81/2021 [anexo2] art. 7 n.º 7 (vigor 1900-01-01). If the person retires during results management the conducting ADO keeps authority; if before it began, the ADO that had authority when the violation was committed has it. -/
def retiredAuthority {Ado : Type} (proceedingsStarted : Bool) (conducting authorityAtViolation : Ado) : Ado :=
  if proceedingsStarted then conducting else authorityAtViolation

/-- Without a hearing opportunity no provisional suspension can be imposed, even where 7.4.1 makes it mandatory. -/
theorem no_hearing_no_suspension (c : ProvCase) (h : c.hearingAvailable = false) :
    provisionalSuspensionPermitted c = false := by
  simp [provisionalSuspensionPermitted, h]

/-- A proven contaminated product removes the mandatory duty. -/
theorem contaminated_removes_duty (c : ProvCase) (h : c.contaminatedProven = true) :
    mandatoryDuty c = false := by
  simp [mandatoryDuty, mandatoryEliminated, h]

/-- The optional route never covers a case that is in the mandatory scope, even if the mandatory suspension was
eliminated: in that situation the text leaves no suspension at all (see header). -/
theorem eliminated_mandatory_no_optional (c : ProvCase) (hs : mandatoryScope c = true)
    (he : mandatoryEliminated c = true) : provisionalSuspensionPermitted c = false := by
  simp [provisionalSuspensionPermitted, mandatoryDuty, optionalAllowed, hs, he]

/-- The athlete's window can be wider than the 10 days given to other persons: the same notification on the same
day lets the athlete accept, but not another person, if the athlete's first competition comes later. -/
theorem athlete_window_wider :
    athleteMayAcceptVoluntarily ⟨2025, 3, 1⟩ ⟨2025, 3, 20⟩ (some ⟨2025, 4, 1⟩) = true ∧
    otherPersonMayAcceptVoluntarily ⟨2025, 3, 1⟩ ⟨2025, 3, 20⟩ = false := by decide

/-- The seventh day is in time, the eighth is not (7.1.1). -/
theorem cas_appeal_boundary :
    casAppealInTime ⟨2025, 3, 1⟩ ⟨2025, 3, 8⟩ = true ∧
    casAppealInTime ⟨2025, 3, 1⟩ ⟨2025, 3, 9⟩ = false := by decide

/-- A major event organisation's decision obligations are a subset of an ordinary ADO's. -/
theorem event_issues_subset : ∀ i ∈ decisionIssues true, i ∈ decisionIssues false := by decide

/-- After a non-confirming B sample no further provisional suspension for 2.1. -/
theorem b_not_confirmed_no_more : furtherProvisionalSuspensionAllowed true false = false := rfl

end Law.Acts.Lei_81_2021.P003
