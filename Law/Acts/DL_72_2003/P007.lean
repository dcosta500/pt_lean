import Law.Common

/-!
# Decreto-Lei n.º 72/2003 (deliberate release and placing on the market of GMOs) — batch 007

## Articles formalized (context `decreto`)
6, 7, 11, 14 (chapter II procedure for release notifications);
15, 15-A, 16, 17, 18, 20, 21, 23, 24, 25, 26 (chapter III, placing on the market); 29, 30, 34, 35, 36, 38, 38-A
(chapter IV). Nothing triaged (`results/triage/DL_72_2003_007.jsonl` is empty).

## Modelling choices and readings
* Periods "no prazo de N dias a contar de X" are encoded as day offsets (`Nat`) from the trigger, converted to a date
  with `Date.addDays`; calendar days, last day included. The act does not say whether days are working days.
* Periods in years/months are deadline *keys*: `addYears`/`subMonths` keep the day unclamped (e.g. 29 Feb → "29 Feb"
  of a common year). Such a key is used only for `≤` comparisons, where it orders exactly like the last day of the
  month, so no clamping is needed.
* Art. 6 + 7: the 90-day decision period is extended by the information-request suspension (until the reply, no cap)
  and by the public-consultation suspension, capped at 30 days.
* Art. 11 n.º 1: "por um período inferior a 60 dias" is a strict upper bound with no minimum (1 day complies).
  Art. 11 n.º 1 says the consultation "deve" be promoted while art. 7 n.º 2 says "Quando a autoridade competente
  entenda recorrer à consulta pública"; harmless, art. 7 only governs the suspension. A consultation longer than 30
  days is allowed (art. 11) but only 30 days of it suspend the period (`consultation_outlasts_suspension`); note only.
* Art. 14 n.º 2: the 30-day observation window is read as running from the dispatch of the summary.
* Art. 15 n.º 5 is read as suspending the n.º 3 exemption (products authorised by other Community legislation) until
  the announced EU regulation is in force; whether it also reaches n.º 4 (Reg. 2309/93) is not decided by the text,
  here it does not.
* Art. 15-A: the date of application of Reg. (CE) 1829/2003 is not in the DB text, so it is a parameter.
* Art. 17 n.º 5 "15 dias após" is read as a deadline (at the latest 15 days after dispatch to the notifier).
* Art. 18 / 21: outcomes are modelled with an explicit `Reading` (see Findings). Art. 21: an unfavourable opinion
  (n.º 3) gives `notRenewed`; n.º 4 to 6 only govern the favourable case.
* Art. 20 n.º 3 b) and n.º 4 are both upper bounds, so the latest expiry is their minimum. When the catalogue
  inclusion is on or after the issue date, n.º 4 is never the binding bound (`seed_bound_dead_when_inclusion_after_issue`);
  note only (harmless dead clause).
* Art. 21 n.º 1 "no prazo máximo de nove meses antes da caducidade" is read as: at the latest nine months before
  expiry (or until 2006-10-17 for Dir. 90/220/CEE authorisations).
* Art. 23 n.º 4 counts the no-objection window from the "divulgação das novas informações" while n.º 3 counts the
  objection window from the distribution of the assessment report; when the report is distributed later, the n.º 4
  window closes first (`art23_windows_diverge`). Depends on what "divulgação" means; note only.
* Money in cents; shares in milli-percent (`Law.Rate`); trace proportions in milli-percent (0,9 % = 900).

## Findings
* Art. 18 n.º 3 and art. 21 n.º 6: «Quando as objecções a que se refere o artigo anterior forem
  resolvidas no prazo de» 105 (75) days. The objections are those of n.º 2 (art. 18) / n.º 5 (art.
  21); arts. 17 and 20 mention none. So both should say «número anterior», and only the two wrong
  references are claimed. That an objection resolved in time has no outcome is not claimed: it is
  the literal result of the wrong words (`art18_readings_differ`, `art21_readings_differ`), and only
  «número anterior» gives the two numbers a meaning.

## Left out
Art. 15 n.º 2 is encoded only as the DGPC hearing condition; art. 16 n.º 2, art. 25 n.º 1 a), c) to h), j) and
n.º 2 (competences without a decidable condition beyond what is encoded); art. 38 n.º 2 (quarterly transfer).
-/

namespace Law.Acts.DL_72_2003.P007

open Law

/-! ## Calendar helpers -/

/-- Deadline key `n` years after `t` (day unclamped; compare only). -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

/-- Deadline key `n` months before `t` (day unclamped; compare only). Assumes `1 ≤ t.m`. -/
def subMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - n
  ⟨total / 12, total % 12 + 1, t.d⟩

/-- Earlier of two dates (by key). -/
def dmin (a b : Date) : Date := if a.key ≤ b.key then a else b

/-- An act on date `act` meets `deadline` (deadline day included). -/
def onTime (deadline act : Date) : Bool := decide (act ≤ deadline)

/-! ## Art. 6 and 7 — decision on a release notification and suspension of the period -/

/-- Source: DL 72/2003 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Suspension caused by a public consultation:
the actual consultation days, but never more than 30. -/
def consultationSuspension (consultationUsed : Bool) (consultationDays : Nat) : Nat :=
  if consultationUsed then min consultationDays 30 else 0

/-- Source: DL 72/2003 [decreto] art. 7 n.º 1 (vigor 1900-01-01). A reasoned request for further information
suspends the period from the request until the reply (uncapped). -/
def infoSuspension (reasonedRequest : Bool) (daysUntilReply : Nat) : Nat :=
  if reasonedRequest then daysUntilReply else 0

/-- Source: DL 72/2003 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Last day (offset from the receipt of the
notification) for the written decision: 90 days plus the art. 7 suspensions. -/
def art6DecisionOffset (reasonedRequest : Bool) (daysUntilReply : Nat)
    (consultationUsed : Bool) (consultationDays : Nat) : Nat :=
  90 + infoSuspension reasonedRequest daysUntilReply + consultationSuspension consultationUsed consultationDays

/-- Source: DL 72/2003 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Decision deadline as a date. -/
def art6DecisionDeadline (receipt : Date) (reasonedRequest : Bool) (daysUntilReply : Nat)
    (consultationUsed : Bool) (consultationDays : Nat) : Date :=
  receipt.addDays (art6DecisionOffset reasonedRequest daysUntilReply consultationUsed consultationDays)

/-- Source: DL 72/2003 [decreto] art. 6 n.º 2 (vigor 1900-01-01). A refusal is valid only if reasoned; a grant
needs no reasoning under this article. -/
def art6DecisionFormValid (refusal reasoned writtenForm : Bool) : Bool :=
  writtenForm && (!refusal || reasoned)

/-- Without an information request the decision is due between day 90 and day 120 after receipt. -/
theorem art6_without_info_request_bounds (cu : Bool) (cd r : Nat) :
    90 ≤ art6DecisionOffset false r cu cd ∧ art6DecisionOffset false r cu cd ≤ 120 := by
  unfold art6DecisionOffset infoSuspension consultationSuspension
  cases cu <;> simp <;> omega

/-- An information request has no cap: any deadline offset can be reached. -/
theorem art6_info_request_uncapped (n : Nat) : n ≤ art6DecisionOffset true n false 0 := by
  unfold art6DecisionOffset infoSuspension consultationSuspension
  simp

/-! ## Art. 11 — public consultation -/

/-- Source: DL 72/2003 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The consultation must precede the decision
and last less than 60 days (no minimum is set). -/
def consultationValid (consultationDays : Nat) (beforeDecision : Bool) : Bool :=
  beforeDecision && consultationDays < 60

/-- Source: DL 72/2003 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Publicity of the consultation: notice in two
national newspapers, in a regional/local one when possible, stating the place of consultation and the start and end
of the period, also made available electronically. N.º 2 (submissions taken into account) is the input
`submissionsConsidered`. -/
def consultationPublicityOk (nationalPapers : Nat) (regionalPossible regionalPublished : Bool)
    (statesPlace statesStartEnd electronic submissionsConsidered : Bool) : Bool :=
  decide (2 ≤ nationalPapers) && (!regionalPossible || regionalPublished) && statesPlace && statesStartEnd &&
    electronic && submissionsConsidered

/-- A lawful consultation of up to 59 days can outlast the 30-day suspension it triggers. -/
theorem consultation_outlasts_suspension :
    consultationValid 59 true = true ∧ consultationSuspension true 59 = 30 := by decide

/-! ## Art. 14 — information to the Commission -/

/-- Source: DL 72/2003 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The summary of each notification goes to the
Commission within 30 days of its receipt (offset in days). -/
def summaryOnTime (summaryOffset : Nat) : Bool := decide (summaryOffset ≤ 30)

/-- Source: DL 72/2003 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Member States' observations are admissible
within 30 days (read: from the dispatch of the summary). -/
def observationAdmissible (summaryOffset observationOffset : Nat) : Bool :=
  decide (summaryOffset ≤ observationOffset ∧ observationOffset ≤ summaryOffset + 30)

/-- Source: DL 72/2003 [decreto] art. 14 n.º 3 (vigor 1900-01-01). The Commission must be told of the final
decision (with reasons for a refusal) and of release results. -/
def finalDecisionReportComplete (refusal reasonsGiven resultsSent : Bool) : Bool :=
  (!refusal || reasonsGiven) && resultsSent

/-- If the summary is sent on time, every admissible observation arrives before the art. 6 decision deadline. -/
theorem observations_precede_decision (s o r cd : Nat) (cu rr : Bool) (hs : summaryOnTime s = true)
    (ho : observationAdmissible s o = true) : o ≤ art6DecisionOffset rr r cu cd := by
  simp [summaryOnTime, observationAdmissible, art6DecisionOffset] at *
  omega

/-! ## Art. 15 — placing on the market -/

/-- Source: DL 72/2003 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Hearings before a national authorisation:
DGS always; DGPC too for a PSGM (n.º 2). -/
def hearingsDone (isPSGM heardDGS heardDGPC : Bool) : Bool := heardDGS && (!isPSGM || heardDGPC)

/-- Inputs for the art. 15 exemptions and mutual recognition. -/
structure Art15Case where
  nationalAuthorisation : Bool
  /-- n.º 3: authorised by Community legislation with Annex II/III risk assessment and equivalent requirements. -/
  communityEquivalentRoute : Bool
  /-- n.º 5: the EU regulation announced in art. 12 n.º 3 of Dir. 2001/18/CE is in force. -/
  euRegulationInForce : Bool
  /-- n.º 5: accepted under Dir. 2001/18/CE. -/
  acceptedUnderDirective : Bool
  /-- n.º 4: authorised under Reg. (CE) 2309/93 with Annex II/III risk assessment. -/
  reg2309Route : Bool
  /-- n.º 6/7: written authorisation by another Member State under Dir. 2001/18/CE. -/
  otherMemberStateAuthorisation : Bool
  /-- n.º 6: specific conditions of use and protection strictly respected. -/
  conditionsRespected : Bool
  /-- n.º 7: provisional measure under art. 25 n.º 1 b). -/
  art25bMeasure : Bool
  deriving Repr

/-- Source: DL 72/2003 [decreto] art. 15 n.º 3 (vigor 1900-01-01). Chapter III does not apply to a product on the
n.º 3 route (subject to n.º 5) or the n.º 4 route. -/
def chapterIIIExempt (c : Art15Case) : Bool :=
  (c.communityEquivalentRoute && (c.euRegulationInForce || c.acceptedUnderDirective)) || c.reg2309Route

/-- Source: DL 72/2003 [decreto] art. 15 n.º 7 (vigor 1900-01-01). May the product be placed on the market /
used in Portugal (n.º 1, 3 to 7)? A product authorised by another Member State may be used if its conditions are
respected and cannot be restricted except by an art. 25 n.º 1 b) measure. -/
def mayPlaceOnMarket (c : Art15Case) : Bool :=
  c.nationalAuthorisation || chapterIIIExempt c ||
    (c.otherMemberStateAuthorisation && c.conditionsRespected && !c.art25bMeasure)

/-- Source: DL 72/2003 [decreto] art. 15 n.º 8 (vigor 1900-01-01). After an art. 25 n.º 1 b) measure the Commission
is informed immediately and must decide within 60 days of being informed (offset in days). -/
def commissionResponseDue (informedOffset : Nat) : Nat := informedOffset + 60

/-- Before the EU regulation, the n.º 3 route alone does not open the market (n.º 5). -/
theorem art15_n5_blocks_n3 :
    mayPlaceOnMarket ⟨false, true, false, false, false, false, false, false⟩ = false := by
  decide

/-! ## Art. 15-A — transitional relief for adventitious traces -/

/-- Source: DL 72/2003 [decreto] art. 15-A n.º 1 (vigor 2004-07-08). Arts. 16 to 26 do not apply to traces of
GMOs in products for direct use as food, feed or processing that meet art. 47 of Reg. (CE) 1829/2003, while the
article is in force (n.º 2: three years from the date of application of that regulation, a parameter). -/
def art15ARelief (today regApplication : Date) (foodFeedOrProcessing meetsArt47 : Bool) : Bool :=
  foodFeedOrProcessing && meetsArt47 && decide (regApplication ≤ today) && onTime (addYears regApplication 3) today

/-! ## Art. 16 — notification -/

/-- Contents of an art. 16 n.º 1 notification. -/
structure Notification where
  annexIIIandIVInfo : Bool        -- a)
  riskAssessment : Bool           -- b)
  marketingConditions : Bool      -- c)
  proposedValidityYears : Nat     -- d)
  monitoringPlan : Bool           -- e)
  labellingProposalWithGmoStatement : Bool  -- f)
  packagingProposal : Bool        -- g)
  dossierSummary : Bool           -- h)
  priorReleaseData : Bool         -- n.º 4
  deriving Repr

/-- Source: DL 72/2003 [decreto] art. 16 n.º 1 (vigor 1900-01-01). A notification is complete when it has every
item a) to h), the proposed validity is at most 10 years, and (n.º 4) prior release data are included. The Annex IV
part B waiver of n.º 3 is a discretionary input of the authority folded into `annexIIIandIVInfo`. -/
def notificationComplete (n : Notification) : Bool :=
  n.annexIIIandIVInfo && n.riskAssessment && n.marketingConditions && decide (n.proposedValidityYears ≤ 10) &&
    n.monitoringPlan && n.labellingProposalWithGmoStatement && n.packagingProposal && n.dossierSummary &&
    n.priorReleaseData

/-- Source: DL 72/2003 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Another notifier's data may be relied on only
if not confidential or with that notifier's written consent. -/
def mayUseOthersData (confidential writtenConsent : Bool) : Bool := !confidential || writtenConsent

/-- Source: DL 72/2003 [decreto] art. 16 n.º 6 (vigor 1900-01-01). A use different from the one notified needs a
new notification. -/
def newNotificationRequired (differentUse : Bool) : Bool := differentUse

/-! ## Art. 17 — assessment report -/

/-- Source: DL 72/2003 [decreto] art. 17 n.º 3 (vigor 1900-01-01). The assessment report reaches the notifier
within 90 days of receipt; a refusal (unfavourable opinion) must be reasoned (n.º 4). -/
def art17ReportOk (reportOffset : Nat) (favourable reasoned : Bool) : Bool :=
  decide (reportOffset ≤ 90) && (favourable || reasoned)

/-- Source: DL 72/2003 [decreto] art. 17 n.º 5 (vigor 1900-01-01). Offset (from receipt) by which an unfavourable
report must be sent to the Commission: 15 days after dispatch to the notifier. -/
def unfavourableToCommissionBy (reportOffset : Nat) : Nat := reportOffset + 15

/-- An unfavourable report reaches the Commission at the latest on day 105 after receipt. -/
theorem unfavourable_report_by_day_105 (r : Nat) (fav rs : Bool) (h : art17ReportOk r fav rs = true) :
    unfavourableToCommissionBy r ≤ 105 := by
  simp [art17ReportOk, unfavourableToCommissionBy] at h ⊢
  omega

/-! ## Art. 18 and 21 — decision after the assessment report -/

/-- How "objecções a que se refere o artigo anterior" (art. 18 n.º 3, art. 21 n.º 6) is read. -/
inductive Reading | literal | purposive
  deriving DecidableEq, Repr

inductive Outcome | authorise | suspendUntilCommission | notRenewed | noRule
  deriving DecidableEq, Repr

/-- Source: DL 72/2003 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Outcome of a first marketing notification with a
favourable report, offsets counted from the distribution of the report by the Commission: no objection within 60
days → authorise (n.º 1); objection not resolved within 105 days → suspend until the Commission decides (n.º 2);
objection resolved within 105 days → authorise (n.º 3) only if "artigo anterior" is read as the previous number. -/
def art18Outcome (rd : Reading) (objectionOffset : Option Nat) (resolvedOffset : Option Nat) : Outcome :=
  match objectionOffset with
  | none => .authorise
  | some o =>
    if 60 < o then .authorise
    else match resolvedOffset with
      | some r => if r ≤ 105 then (if rd = .purposive then .authorise else .noRule) else .suspendUntilCommission
      | none => .suspendUntilCommission

/-- Source: DL 72/2003 [decreto] art. 18 n.º 3 (vigor 1900-01-01). After authorising, the other Member States and
the Commission are informed within 30 days (offset from the decision). -/
def art18InformOnTime (decisionOffset informOffset : Nat) : Bool := decide (informOffset ≤ decisionOffset + 30)

/-- Finding: art. 18 n.º 3 says «artigo anterior» where it means «número anterior». The two readings
differ exactly on a timely objection resolved within 105 days. Only the wrong reference is claimed,
not that such an objection has no outcome. -/
theorem art18_readings_differ (o : Option Nat) (r : Option Nat) :
    art18Outcome .literal o r ≠ art18Outcome .purposive o r ↔
      ∃ ov rv, o = some ov ∧ ov ≤ 60 ∧ r = some rv ∧ rv ≤ 105 := by
  cases o with
  | none => simp [art18Outcome]
  | some ov =>
    cases r with
    | none => by_cases h : 60 < ov <;> simp [art18Outcome, h]
    | some rv =>
      by_cases h : 60 < ov <;> by_cases h2 : rv ≤ 105 <;> simp [art18Outcome, h, h2] <;> omega

/-- Source: DL 72/2003 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Last day to apply for renewal: nine months
before expiry, or 2006-10-17 for authorisations under Dir. 90/220/CEE. -/
def renewalApplicationDeadline (expiry : Date) (underDir90_220 : Bool) : Date :=
  if underDir90_220 then ⟨2006, 10, 17⟩ else subMonths expiry 9

/-- Source: DL 72/2003 [decreto] art. 21 n.º 1 (vigor 1900-01-01). The renewal notification contains a copy of the
authorisation, the monitoring report, any new risk information, and if needed a proposal to change conditions. -/
def renewalNotificationComplete (copy monitoringReport newInfoGiven proposalIfNeeded : Bool) : Bool :=
  copy && monitoringReport && newInfoGiven && proposalIfNeeded

/-- Source: DL 72/2003 [decreto] art. 21 n.º 4 (vigor 1900-01-01). Renewal outcome, offsets from the distribution
of the assessment report: unfavourable opinion → not renewed by this procedure; favourable and no objection within
60 days → renew; objection unresolved within 75 days → suspend (n.º 5); resolved within 75 days → renew (n.º 6),
only on the purposive reading. -/
def art21Outcome (rd : Reading) (favourable : Bool) (objectionOffset resolvedOffset : Option Nat) : Outcome :=
  if !favourable then .notRenewed
  else match objectionOffset with
    | none => .authorise
    | some o =>
      if 60 < o then .authorise
      else match resolvedOffset with
        | some r => if r ≤ 75 then (if rd = .purposive then .authorise else .noRule) else .suspendUntilCommission
        | none => .suspendUntilCommission

/-- Source: DL 72/2003 [decreto] art. 21 n.º 8 (vigor 1900-01-01). While the renewal procedure runs, the notifier
may keep marketing under the existing conditions. -/
def mayContinueDuringRenewal (renewalPending withinConditions : Bool) : Bool := renewalPending && withinConditions

/-- Source: DL 72/2003 [decreto] art. 21 n.º 9 (vigor 1900-01-01). A renewal is granted for at most 10 years,
unless specific reasons justify a longer (or shorter) period. Refusal must be reasoned (n.º 7). -/
def renewalDurationOk (years : Nat) (specificReasons : Bool) : Bool := decide (years ≤ 10) || specificReasons

/-- Finding: art. 21 n.º 6 has the same wrong reference. The renewal readings differ exactly on a
timely objection resolved within 75 days. That such an objection has no outcome is not claimed. -/
theorem art21_readings_differ (o r : Option Nat) :
    art21Outcome .literal true o r ≠ art21Outcome .purposive true o r ↔
      ∃ ov rv, o = some ov ∧ ov ≤ 60 ∧ r = some rv ∧ rv ≤ 75 := by
  cases o with
  | none => simp [art21Outcome]
  | some ov =>
    cases r with
    | none => by_cases h : 60 < ov <;> simp [art21Outcome, h]
    | some rv =>
      by_cases h : 60 < ov <;> by_cases h2 : rv ≤ 75 <;> simp [art21Outcome, h, h2] <;> omega

/-! ## Art. 20 — the authorisation -/

/-- Source: DL 72/2003 [decreto] art. 20 n.º 3 b) (vigor 1900-01-01). Latest expiry key: 10 years from issue; for
seed-only approvals (n.º 4) also at the latest 10 years after the first catalogue inclusion. -/
def authorisationLatestExpiry (issue : Date) (firstCatalogueInclusion : Option Date) : Date :=
  match firstCatalogueInclusion with
  | none => addYears issue 10
  | some c => dmin (addYears issue 10) (addYears c 10)

/-- Source: DL 72/2003 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Marketing is lawful only after the notifier is
notified of the authorisation (published in the Diário da República, n.º 1) and within its conditions and validity. -/
def mayMarketUnderAuthorisation (notifiedOfAuthorisation withinConditions : Bool) (today issue : Date)
    (catalogue : Option Date) : Bool :=
  notifiedOfAuthorisation && withinConditions && onTime (authorisationLatestExpiry issue catalogue) today

/-- Source: DL 72/2003 [decreto] art. 20 n.º 3 (vigor 1900-01-01). The authorisation states scope, validity
(≤ 10 years), conditions, control samples, labelling with the GMO statement and monitoring requirements. -/
def authorisationContentOk (scope : Bool) (validityYears : Nat) (conditions samples labelling monitoring : Bool) :
    Bool :=
  scope && decide (validityYears ≤ 10) && conditions && samples && labelling && monitoring

/-- Note: when the catalogue inclusion is not before the issue date, the seed bound (n.º 4) never binds. -/
theorem seed_bound_dead_when_inclusion_after_issue (issue c : Date) (h : issue ≤ c) :
    authorisationLatestExpiry issue (some c) = addYears issue 10 := by
  have h' : issue.key ≤ c.key := h
  simp only [Date.key] at h'
  simp only [authorisationLatestExpiry, dmin, addYears, Date.key]
  rw [if_pos (by omega)]

/-- A renewal may exceed 10 years for specific reasons; the first authorisation never may. -/
theorem renewal_can_exceed_initial_cap :
    renewalDurationOk 12 true = true ∧ authorisationContentOk true 12 true true true true = false := by decide

/-! ## Art. 23 — new information -/

/-- Source: DL 72/2003 [decreto] art. 23 n.º 2 (vigor 1900-01-01). After authorisation, the assessment report on new
information goes to the Commission within 60 days of receipt of the information. -/
def art23ReportOnTime (reportOffset : Nat) : Bool := decide (reportOffset ≤ 60)

/-- Source: DL 72/2003 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Last offset (from disclosure of the new
information) for objections: 60 days from the distribution of the report. -/
def art23ObjectionWindowEnd (distributionOffset : Nat) : Nat := distributionOffset + 60

/-- Source: DL 72/2003 [decreto] art. 23 n.º 4 (vigor 1900-01-01). Must the authority modify the authorisation,
and by what offset from disclosure? No reasoned objection within 60 days of disclosure → by day 90; pending issues
resolved within 75 days → within 30 days of the resolution. -/
def art23ModificationDue (objectionOffset resolvedOffset : Option Nat) : Option Nat :=
  match objectionOffset with
  | none => some 90
  | some o =>
    if 60 < o then some 90
    else match resolvedOffset with
      | some r => if r ≤ 75 then some (r + 30) else none
      | none => none

/-- Note: if the report is distributed after disclosure, the n.º 4 window closes before the n.º 3 window. -/
theorem art23_windows_diverge (d : Nat) (hd : 0 < d) : 60 < art23ObjectionWindowEnd d := by
  unfold art23ObjectionWindowEnd; omega

/-- Source: DL 72/2003 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Before authorisation, significant new risk
information is communicated immediately to the Commission and Member States. -/
def mustCommunicateImmediately (beforeAuthorisation significant : Bool) : Bool := beforeAuthorisation && significant

/-! ## Art. 24 — Community procedure -/

/-- Source: DL 72/2003 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Offset (from the start of the 120-day period)
by which the decision is adopted and published: 120 days, suspended while the Commission awaits information from the
notifier, and while it awaits a scientific committee for at most 90 days. -/
def art24DecisionOffset (infoWait committeeWait : Nat) : Nat := 120 + infoWait + min committeeWait 90

/-- Source: DL 72/2003 [decreto] art. 24 n.º 3 (vigor 1900-01-01). After a favourable decision the authority
authorises and informs within 30 days of publication/notification of the decision. -/
def art24InformOnTime (publicationOffset informOffset : Nat) : Bool :=
  decide (informOffset ≤ publicationOffset + 30)

/-- Committee waits beyond 90 days do not extend the period. -/
theorem art24_committee_cap (i c : Nat) (h : 90 ≤ c) : art24DecisionOffset i c = art24DecisionOffset i 90 := by
  unfold art24DecisionOffset; omega

/-! ## Art. 25 — powers of the authority -/

inductive Measure | none | conditionOrProhibitProvisionally | emergency
  deriving DecidableEq, Repr

/-- Source: DL 72/2003 [decreto] art. 25 n.º 1 b) (vigor 1900-01-01). Strongest measure available against a product
authorised in another Member State, on new information or new assessment: risk to health and environment →
provisional conditioning/prohibition; serious risk → emergency measures (suspension, revocation). -/
def maxMeasure (newInformation risk seriousRisk : Bool) : Measure :=
  if !newInformation || !risk then .none
  else if seriousRisk then .emergency else .conditionOrProhibitProvisionally

/-- Source: DL 72/2003 [decreto] art. 25 n.º 1 i) (vigor 1900-01-01). Requests, comments or reasoned objections on
another Member State's procedure are timely within 60 days of the distribution of the assessment report. -/
def foreignProcedureObjectionTimely (offset : Nat) : Bool := decide (offset ≤ 60)

/-! ## Art. 26 — labelling -/

/-- Source: DL 72/2003 [decreto] art. 26 n.º 3 (vigor 2004-07-08). Labelling requirements of the authorisation
apply (n.º 1) unless the product is for direct processing and has accidental or technically unavoidable traces of
authorised GMOs not above 0,9 % (900 milli-percent) or a lower Commission threshold. The n.º 2 threshold for other
products is a parameter set by the authority. -/
def labellingRequired (directProcessing accidental : Bool) (traces : Rate) (commissionThreshold : Option Rate)
    (n2Threshold : Option Rate) : Bool :=
  let t := match commissionThreshold with | some c => min c 900 | none => 900
  if directProcessing then !(accidental && decide (traces ≤ t))
  else match n2Threshold with
    | some u => !(accidental && decide (traces < u))
    | none => true

/-- A Commission threshold can only lower the 0,9 % exemption. -/
theorem commission_threshold_only_lowers (tr c : Rate) (h : labellingRequired true true tr none none = true) :
    labellingRequired true true tr (some c) none = true := by
  simp [labellingRequired] at *
  omega

/-! ## Art. 29 and 30 -/

/-- Source: DL 72/2003 [decreto] art. 29 (vigor 1900-01-01). The report on the application of the act goes to the
Commission every three years: the next one is due three years after the previous one. -/
def nextReportDue (previous : Date) : Date := addYears previous 3

/-- Source: DL 72/2003 [decreto] art. 30 (vigor 1900-01-01). Deadline for phasing out harmful antibiotic-resistance
markers: 2004-12-31 for chapter III (market) GMOs, 2008-12-31 for chapter II (release) GMOs. -/
def markerPhaseOutDeadline (chapterIII : Bool) : Date :=
  if chapterIII then ⟨2004, 12, 31⟩ else ⟨2008, 12, 31⟩

/-! ## Art. 34 to 36 — sanctions -/

/-- Source: DL 72/2003 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Coima frame (cents) for violating arts. 5, 8,
16, 20, 21 and 22: natural persons €498,80–€3740; legal persons €2494,10–€44891,81. Attempt and negligence are
always punishable (n.º 2), with the same frame here. -/
def coimaFrame (legalPerson : Bool) : Cents × Cents :=
  if legalPerson then (249410, 4489181) else (49880, 374000)

/-- Source: DL 72/2003 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Punishable conduct: completed, attempted or
negligent violation. -/
def punishable (violation attempt negligence : Bool) : Bool := violation || attempt || negligence

/-- Source: DL 72/2003 [decreto] art. 34 n.º 1 (vigor 1900-01-01). A precautionary measure needs gravity that
justifies it; a bond may not exceed the maximum coima abstractly applicable; a hearing, when possible, gives at least
three days (n.º 2). -/
def precautionaryMeasureOk (gravityJustifies : Bool) (legalPerson : Bool) (bond : Option Cents)
    (hearingPossible : Bool) (hearingDays : Nat) : Bool :=
  gravityJustifies &&
    (match bond with | some b => decide (b ≤ (coimaFrame legalPerson).2) | none => true) &&
    (!hearingPossible || decide (3 ≤ hearingDays))

/-- The coima frames of natural and legal persons overlap. -/
theorem coima_frames_overlap : (coimaFrame true).1 < (coimaFrame false).2 := by decide

inductive AccessorySanction | forfeiture | ban | noSubsidies | noTenders | closure
  deriving DecidableEq, Repr

/-- Source: DL 72/2003 [decreto] art. 36 n.º 2 (vigor 1900-01-01). Sanctions b) to e) last at most two years from
the final conviction; forfeiture (a) has no duration. -/
def accessoryEndOk (s : AccessorySanction) (finalDecision endDate : Date) : Bool :=
  match s with
  | .forfeiture => true
  | _ => onTime (addYears finalDecision 2) endDate

/-! ## Art. 38 and 38-A — destination of coimas and fees -/

/-- Source: DL 72/2003 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Shares of coima revenue (milli-percent):
reporting entity 10 %, applying entity 30 %, State 60 %. -/
def coimaShares : Rate × Rate × Rate := (10000, 30000, 60000)

theorem coimaShares_total : coimaShares.1 + coimaShares.2.1 + coimaShares.2.2 = 100000 := by decide

/-- Source: DL 72/2003 [decreto] art. 38-A n.º 1 (vigor 2004-07-08). The fee for assessing an art. 5 or 16
notification (amount set by portaria, a parameter) lies between €1500 and €20000. -/
def feeWithinBounds (fee : Cents) : Bool := decide (150000 ≤ fee ∧ fee ≤ 2000000)

/-- Source: DL 72/2003 [decreto] art. 38-A n.º 3 (vigor 2004-07-08). Fee shares (milli-percent) for Instituto do
Ambiente, DGS and DGPC: 80/20/0, or 60/20/20 when DGPC takes part (n.º 2, 3). -/
def feeShares (dgpcInvolved : Bool) : Rate × Rate × Rate :=
  if dgpcInvolved then (60000, 20000, 20000) else (80000, 20000, 0)

theorem feeShares_total (b : Bool) : (feeShares b).1 + (feeShares b).2.1 + (feeShares b).2.2 = 100000 := by
  cases b <;> decide

end Law.Acts.DL_72_2003.P007
