import Law.Common
import Law.Prazos.Counting

/-!
# DL 56/2018, Anexo II (Regime Geral dos Organismos de Investimento Alternativo): capital preservation, marketing
# of OIA, supervision cooperation, coimas, accessory sanctions and the contraordenação procedure (part)

## Articles formalized
228 (conservação do capital); 231, 232, 234, 237-A, 239, 240 (marketing of OIA: CMVM decisions, deadlines, conditions);
243 (temporary waiver); 250, 252 (cooperation: deadline, retention, referral); 255 (coima frames); 261 (accessory
sanctions); 263 (custas, solidarity, destination); 266 (witnesses); 271 (processo sumaríssimo); 272 (suspension);
273 (impugnação); 275 (prescrição); 278 (publication of decisions).

## Units and conventions
Money is `Cents` (€25 000 = `2500000`). Time spans are counted in days (`Date.addDays`), calendar months (`addMonths`,
which clamps the day to the length of the target month; `Law.Prazos.mesesAntes`, when a notice is
counted back from an act) or working days (plain `Nat`, the calendar of working days is
not in the text). "Immediately" ("imediatamente") is read as the same day.

## Modelling choices and readings
* 228 n.º 1: "envidar esforços" is an obligation of means; the module encodes when it is owed (`dutyOwed`) and what
  the manager must not facilitate or vote for, not whether the effort was sufficient. The 24 months are counted from
  the acquisition date to the same day 24 months later, inclusive. The seat in the EU ("com sede na União Europeia") is
  read in two ways: for the issuer only (`scopeIssuerOnly`) or for both kinds of company (`scopeBoth`); they differ
  for a non-listed company with seat outside the EU (`scope_readings_differ`).
* 228 n.º 3 c) says "a restrição estabelecida na alínea c)"; read as alínea c) of n.º 2, the only restriction on own
  shares. 237-A n.º 5 c) says "as condições previstas nas alíneas b) e c)", where c) is itself; the text has no other
  reading, so the condition is an input (`depositaryStateConditions`), not computed.
* 228 n.º 2 c): "a aquisição efetuada" together with earlier acquisitions is taken as the total reduction of net
  assets, supplied as an input (`acquisitionReduction`).
* 234 n.º 3 literally governs "OIA de país terceiro"; the EU feeder AIF of n.º 1 is not a third-country AIF, so it
  is not subject to n.º 3 as written. `conditionsN3` is therefore required only for third-country AIF.
* 237-A n.º 7 and 8: the period runs from the request, or from the receipt of the additional information if it was
  requested; silence after the period is tacit authorization (`outcome237A`), regardless of the conditions of n.º 3.
* 243 n.º 2: "renovável por igual período" is ambiguous between one renewal and repeated renewals;
  `renovacoes_leituras` shows the totals each allows.
* 255 n.º 2: the maximum is raised to the greater of the two values only if that exceeds the legal maximum
  (a "elevação"); `withinMax` encodes it without division. 259 n.º 2 (not in this batch) halves the limits for
  negligence; it is used only in the theorems of the notes below.
* 261 n.º 3: "infração dessa natureza" is read as a previous conviction for a very serious contraordenação.
* 263 n.º 4: the costs are divided in equal parts among all arguidos; each convicted arguido owes one part
  (integer division, cents lost in rounding are not charged). n.º 6 is computed in tenths of UC and then in cents,
  rounding down.
* 266 and 271: periods in working days / days are input counts; the justification of the absence is the number of
  working days after the diligence (0 = at the act). In 271 silence and refusal are inputs; payment within ten days
  is read as acceptance, so it is not silence.
* 272 n.º 5: the revocation grounds are i) (a new contraordenação under this Regime *and* the purposes could not be
  achieved) or ii) (breach of the imposed obligations).
* 275: "coima até" is read as the abstract maximum of the frame that applies to the offence.

## Findings
None. Anexo II republishes the RGOIC, which DL 27/2023 art. 9.º a) revoked («São revogados: a) O
RGOIC»), in force since 2023-05-29; the DB prints it here without that mark.

## Notes (not findings)
* `n5_pessoa_singular_inalcancavel`: 275 n.º 5 sets a 30-month cap for a «coima até (euro) 500
  000,00, tratando-se de pessoas singulares». If "coima até" is the abstract maximum, no natural
  person is within it, because the lowest maximum of the Regime, a grave offence committed with
  negligence (259 n.º 2: halved), is €1 250 000; only the 5-year cap of n.º 6 applies. (The special
  attenuation of an attempt, 259 n.º 3, is ignored: the text does not give its reduction.) Withdrawn
  as a finding: it concerns the text of the revoked RGOIC.
* `n5_pessoa_coletiva_so_graves_negligentes`: for legal persons n.º 5 is reachable only for graves
  with negligence. The same revoked text.

## Left out
Pure duties of information and organisation (the content of the notifications to ESMA and other authorities, 250
n.os 1, 3 to 5, 252 n.os 1 and 2, the transmission of the process), the substantive content of the documents (237-A
n.º 10) and 273 n.os 2, 4, 5. Decisions of the CMVM that depend on judgement ("em tempo útil", "medidas adequadas")
are modelled by the conditions that trigger them.
-/

namespace Law.Acts.DL_56_2018.P006

open Law
open Law.Prazos (mesesAntes)

/-- Add `k` calendar months to a date, clamping the day to the length of the resulting month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Artigo 228: conservação do capital -/

/-- The accounts of the controlled company at the close of the last financial year. -/
structure Accounts where
  netAssets : Int
  subscribedCapital : Int
  unpaidCapital : Int
  unpaidInBalanceSheetAssets : Bool
  legalStatutoryReserves : Int
  lastResult : Int
  retainedProfits : Int
  reservesReleased : Int
  retainedLosses : Int
  imposedReserves : Int

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 2 a) (vigor 1900-01-01). Subscribed capital, less the unpaid part if it is not booked as an asset. -/
def adjustedCapital (a : Accounts) : Int :=
  a.subscribedCapital - (if a.unpaidInBalanceSheetAssets then 0 else a.unpaidCapital)

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 2 a) (vigor 1900-01-01). Floor of net assets: adjusted capital plus legal and statutory reserves. -/
def netAssetFloor (a : Accounts) : Int := adjustedCapital a + a.legalStatutoryReserves

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 2 b) (vigor 1900-01-01). Profit available: result + retained profits + reserves released - retained losses - reserves imposed by law or contract. -/
def distributableProfit (a : Accounts) : Int :=
  a.lastResult + a.retainedProfits + a.reservesReleased - a.retainedLosses - a.imposedReserves

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 2 a) (vigor 1900-01-01). Distribution caught when net assets are, or become because of it, below the floor. -/
abbrev capturedByA (a : Accounts) (dist : Int) : Prop :=
  a.netAssets < netAssetFloor a ∨ a.netAssets - dist < netAssetFloor a

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 2 b) (vigor 1900-01-01). Distribution caught when it exceeds the distributable profit. -/
abbrev capturedByB (a : Accounts) (dist : Int) : Prop := dist > distributableProfit a

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 2 c) (vigor 1900-01-01). Own-share acquisition (when permitted) that brings net assets below the floor of a). -/
abbrev capturedByC (a : Accounts) (permitted : Bool) (acquisitionReduction : Int) : Prop :=
  permitted = true ∧ a.netAssets - acquisitionReduction < netAssetFloor a

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 2 a) e b) (vigor 1900-01-01). A distribution is covered by the duty if it falls under a) or b). -/
abbrev distributionCovered (a : Accounts) (dist : Int) : Prop := capturedByA a dist ∨ capturedByB a dist

/-- The shape of the controlled company. -/
structure Target where
  listedIssuer : Bool
  seatInEU : Bool

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 1 (vigor 1900-01-01). Reading 1: the EU seat qualifies only the issuer of listed shares. -/
abbrev scopeIssuerOnly (t : Target) : Prop := t.listedIssuer = false ∨ t.seatInEU = true

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 1 (vigor 1900-01-01). Reading 2: the EU seat qualifies both the non-listed company and the issuer. -/
abbrev scopeBoth (t : Target) : Prop := t.seatInEU = true

/-- The two readings of the seat requirement differ exactly for non-listed companies with seat outside the EU. -/
theorem scope_readings_differ (t : Target) :
    (scopeIssuerOnly t ∧ ¬ scopeBoth t) ↔ (t.listedIssuer = false ∧ t.seatInEU = false) := by
  obtain ⟨l, s⟩ := t
  cases l <;> cases s <;> simp [scopeIssuerOnly, scopeBoth]

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 1 (vigor 1900-01-01). The duty is owed from the acquisition of control for 24 months (to the same day, inclusive). -/
abbrev dutyOwed (acquired today : Date) : Prop := acquired ≤ today ∧ today ≤ addMonths acquired 24

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 1 a) e b) (vigor 1900-01-01). The manager may not facilitate, support or order a covered operation, and, where authorised to vote for the AIF, may not vote for it. -/
abbrev managerMayNot (acquired today : Date) (covered : Prop) (authorisedToVote votesFor : Bool) : Prop :=
  dutyOwed acquired today ∧ covered ∧ (votesFor = true → authorisedToVote = true)

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 1 b) (vigor 1900-01-01). Voting in favour of a covered operation in the 24 months breaches the duty when the manager is authorised to vote. -/
abbrev votingBreach (acquired today : Date) (covered : Prop) (authorisedToVote votesFor : Bool) : Prop :=
  dutyOwed acquired today ∧ covered ∧ authorisedToVote = true ∧ votesFor = true

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 3 b) (vigor 1900-01-01). A capital reduction to cover losses or to build a non-distributable reserve is outside the duty if that reserve does not exceed 10 % of the reduced capital. -/
abbrev reductionExempt (toCoverLossesOrReserve : Bool) (reserveAfter reducedCapital : Int) : Prop :=
  toCoverLossesOrReserve = true ∧ reserveAfter * 10 ≤ reducedCapital

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 3 a) (vigor 1900-01-01). "Distribution" includes dividends and interest on shares. -/
inductive Payment | dividend | shareInterest | otherDistribution
  deriving DecidableEq

/-- Source: DL 56/2018 [anexo2] art. 228 n.º 3 a) (vigor 1900-01-01). Every kind of payment is a distribution (the list is not exhaustive). -/
def isDistribution : Payment → Bool := fun _ => true

/-- A reserve of exactly 10 % is allowed, one cent above is not. -/
theorem reduction_reserve_cliff :
    reductionExempt true 1000 10000 ∧ ¬ reductionExempt true 1001 10000 := by decide

/-- Control acquired on 2020-02-29: the duty runs to 2022-02-28 (clamped day). -/
theorem duty_leap_clamp :
    dutyOwed ⟨2020, 2, 29⟩ ⟨2022, 2, 28⟩ ∧ ¬ dutyOwed ⟨2020, 2, 29⟩ ⟨2022, 3, 1⟩ := by decide

/-! ## Artigo 231: decisão da CMVM -/

/-- Source: DL 56/2018 [anexo2] art. 231 n.º 1 (vigor 1900-01-01). The CMVM has 20 days from receipt of the fully instructed notification. -/
def decisionDeadline231 (received : Date) : Date := Date.addDays received 20

/-- Source: DL 56/2018 [anexo2] art. 231 n.º 1 (vigor 1900-01-01). The decision was notified within the 20 days. -/
abbrev decisionTimely231 (received notified : Date) : Prop := notified ≤ decisionDeadline231 received

/-- Source: DL 56/2018 [anexo2] art. 231 n.º 2 (vigor 1900-01-01). The CMVM may refuse only for non-compliance, or for a feeder AIF whose master is not an EU AIF managed by an EU manager. -/
abbrev mayRefuse231 (activityNonCompliant feeder masterEuAifWithEuManager : Bool) : Prop :=
  activityNonCompliant = true ∨ (feeder = true ∧ masterEuAifWithEuManager = false)

/-- Source: DL 56/2018 [anexo2] art. 231 n.º 3 (vigor 1900-01-01). Marketing may start from the date of notification of a positive decision. -/
abbrev mayStartMarketing (positiveNotifiedOn : Option Date) (today : Date) : Prop :=
  ∃ d, positiveNotifiedOn = some d ∧ d ≤ today

/-- Source: DL 56/2018 [anexo2] art. 231 n.º 4 (vigor 1900-01-01). Who the CMVM informs: the home authorities always, ESMA when the AIF is managed by a third-country manager. -/
def informees231 (thirdCountryManager : Bool) : Bool × Bool := (true, thirdCountryManager)

/-! ## Artigo 232: alteração substancial -/

/-- Source: DL 56/2018 [anexo2] art. 232 n.º 1 a) (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. A planned change is notified at least one month before it takes
effect. -/
abbrev plannedNoticeOk (noticeOn effectiveOn : Date) : Prop := noticeOn ≤ mesesAntes effectiveOn 1

/-- Source: DL 56/2018 [anexo2] art. 232 n.º 1 b) (vigor 1900-01-01). An unplanned change is notified immediately (same day as the knowledge). -/
abbrev unplannedNoticeOk (knownOn noticeOn : Date) : Prop := noticeOn ≤ knownOn

/-- Source: DL 56/2018 [anexo2] art. 232 n.º 1 (vigor 1900-01-01). Notice of a substantial change, planned or not. -/
abbrev changeNoticeOk (planned : Bool) (noticeOn effectiveOn knownOn : Date) : Prop :=
  if planned then plannedNoticeOk noticeOn effectiveOn else unplannedNoticeOk knownOn noticeOn

/-- Source: DL 56/2018 [anexo2] art. 232 n.º 2 (vigor 1900-01-01). The CMVM must notify that a planned change cannot be adopted when it implies non-compliance or the entity is already non-compliant. -/
abbrev mustObjectToPlanned (plannedNoticeReceived changeImpliesBreach entityBreaches : Bool) : Prop :=
  plannedNoticeReceived = true ∧ (changeImpliesBreach = true ∨ entityBreaches = true)

/-- Source: DL 56/2018 [anexo2] art. 232 n.º 3 (vigor 1900-01-01). The CMVM must take measures (including a ban on marketing if necessary) in the three cases a), b), c). -/
abbrev mustTakeMeasures (adoptedAgainstNotification unforeseenWithConsequences entityNonCompliant : Bool) : Prop :=
  adoptedAgainstNotification = true ∨ unforeseenWithConsequences = true ∨ entityNonCompliant = true

/-- For a change on 28 February the last day is 28 January; for one on 31 March, 28 February
(clamping). -/
theorem notice_month_clamp :
    plannedNoticeOk ⟨2023, 1, 28⟩ ⟨2023, 2, 28⟩ ∧ ¬ plannedNoticeOk ⟨2023, 1, 31⟩ ⟨2023, 2, 28⟩ ∧
    plannedNoticeOk ⟨2023, 2, 28⟩ ⟨2023, 3, 31⟩ ∧ ¬ plannedNoticeOk ⟨2023, 3, 1⟩ ⟨2023, 3, 31⟩ := by
  decide

/-! ## Artigo 234: manager established in Portugal marketing third-country AIF -/

/-- A prospective marketing under 234. -/
structure Marketing234 where
  managerArt65 : Bool
  thirdCountryManagerAuthorisedPT : Bool
  thirdCountryAIF : Bool
  euFeederWithNonEuMaster : Bool
  onlyProfessionalInvestors : Bool
  meetsRegimeRequirements : Bool

/-- Source: DL 56/2018 [anexo2] art. 234 n.os 1 e 2 (vigor 1900-01-01). Marketing is allowed only to professional investors, by an art. 65 manager (own third-country AIF or the feeder) or an authorised third-country manager (its own third-country AIFs). -/
abbrev marketingPermitted (m : Marketing234) : Prop :=
  m.onlyProfessionalInvestors = true ∧
  ((m.managerArt65 = true ∧ (m.thirdCountryAIF = true ∨ m.euFeederWithNonEuMaster = true) ∧ m.meetsRegimeRequirements = true) ∨
   (m.thirdCountryManagerAuthorisedPT = true ∧ m.thirdCountryAIF = true))

/-- Source: DL 56/2018 [anexo2] art. 234 n.º 3 (vigor 1900-01-01). Conditions for a third-country AIF: cooperation arrangement, not on the FATF non-cooperative list, tax-information agreement with Portugal and each other Member State where it will be marketed. -/
abbrev conditionsN3 (cooperation notFatfListed : Bool) (taxAgreementPT : Bool) (taxAgreementsOtherStates : List Bool) : Prop :=
  cooperation = true ∧ notFatfListed = true ∧ taxAgreementPT = true ∧ ∀ b ∈ taxAgreementsOtherStates, b = true

/-- Source: DL 56/2018 [anexo2] art. 234 n.º 3 (vigor 1900-01-01). The conditions of n.º 3 are required for third-country AIF (not the EU feeder, see header). -/
abbrev marketing234Ok (m : Marketing234) (n3 : Prop) : Prop := marketingPermitted m ∧ (m.thirdCountryAIF = true → n3)

/-- Source: DL 56/2018 [anexo2] art. 234 n.os 4 a 6 (vigor 1900-01-01). The communication follows the procedure of 231: 20-day deadline; the CMVM may refuse only for non-compliance (231 n.º 2 a) only, not b)); marketing starts at the notification of a positive decision. -/
abbrev mayRefuse234 (activityNonCompliant : Bool) : Prop := mayRefuse231 activityNonCompliant false true

/-- Source: DL 56/2018 [anexo2] art. 234 n.º 8 (vigor 1900-01-01). A substantial change of the elements is notified under the same time limits as in 232 n.º 1. -/
abbrev changeNoticeOk234 (planned : Bool) (noticeOn effectiveOn knownOn : Date) : Prop :=
  changeNoticeOk planned noticeOn effectiveOn knownOn

/-- Source: DL 56/2018 [anexo2] art. 234 n.º 9 (vigor 1900-01-01). Articles 232 n.os 2 and 3 apply correspondingly: the CMVM objects or takes measures in the same cases. -/
abbrev measures234 (adoptedAgainst unforeseen noncompliant : Bool) : Prop := mustTakeMeasures adoptedAgainst unforeseen noncompliant

/-- For the communication of 234 only the first ground of refusal of 231 n.º 2 exists. -/
theorem refuse234_only_noncompliance (b : Bool) : mayRefuse234 b ↔ b = true := by
  cases b <;> simp [mayRefuse234, mayRefuse231]

/-! ## Artigo 237-A: marketing to non-professional investors -/

/-- Source: DL 56/2018 [anexo2] art. 237-A n.º 1 (vigor 1900-01-01). Marketing to non-professional investors requires CMVM authorization. -/
abbrev needsAuthorization (nonProfessionalInvestors : Bool) : Prop := nonProfessionalInvestors = true

/-- What the request contains. -/
structure Request237 where
  certificate : Bool
  constitutiveDocs : Bool
  marketingTerms : Bool
  lastAnnualReport : Bool
  semiannualReportIfRequired : Bool
  applicableLawAndManager : Bool

/-- Source: DL 56/2018 [anexo2] art. 237-A n.º 2 (vigor 1900-01-01). The request is complete when it carries all of a) to e). -/
abbrev requestComplete (r : Request237) : Prop :=
  r.certificate = true ∧ r.constitutiveDocs = true ∧ r.marketingTerms = true ∧ r.lastAnnualReport = true ∧
  r.semiannualReportIfRequired = true ∧ r.applicableLawAndManager = true

/-- Source: DL 56/2018 [anexo2] art. 237-A n.º 3 (vigor 1900-01-01). Authorization only if safety and protection are similar to Portuguese AIF and there is reciprocity. -/
abbrev conditionsN3_237 (similarProtection reciprocity : Bool) : Prop := similarProtection = true ∧ reciprocity = true

/-- Source: DL 56/2018 [anexo2] art. 237-A n.º 5 (vigor 1900-01-01). Third-country AIF: cooperation, state not on the high-risk list, and the depositary state's conditions if it is a different third country. -/
abbrev conditionsN5 (cooperation notHighRisk : Bool) (depositaryElsewhere depositaryStateConditions : Bool) : Prop :=
  cooperation = true ∧ notHighRisk = true ∧ (depositaryElsewhere = true → depositaryStateConditions = true)

/-- Source: DL 56/2018 [anexo2] art. 237-A n.os 3 e 5 (vigor 1900-01-01). May be granted only when the request is complete, n.º 3 holds, and, for a third-country AIF, n.º 5 holds. -/
abbrev mayGrant (r : Request237) (n3 : Prop) (thirdCountry : Bool) (n5 : Prop) : Prop :=
  requestComplete r ∧ n3 ∧ (thirdCountry = true → n5)

/-- Source: DL 56/2018 [anexo2] art. 237-A n.º 6 (vigor 1900-01-01). Documents in Portuguese or a language customary in international finance. -/
abbrev languageOk (portuguese customaryFinanceLanguage : Bool) : Prop := portuguese = true ∨ customaryFinanceLanguage = true

/-- Source: DL 56/2018 [anexo2] art. 237-A n.º 7 (vigor 1900-01-01). The 30 days run from the request, or from receipt of the additional information requested. -/
def deadline237A (requested : Date) (additionalInfoReceived : Option Date) : Date :=
  Date.addDays (additionalInfoReceived.getD requested) 30

/-- Outcome of a request. -/
inductive Outcome | pending | grantedExpress | refused | grantedTacit
  deriving DecidableEq

/-- Source: DL 56/2018 [anexo2] art. 237-A n.os 7 e 8 (vigor 1900-01-01). A decision notified within the deadline stands; with no notification in time the request is granted; before the deadline it is pending. -/
def outcome237A (deadline today : Date) (decision : Option (Date × Bool)) : Outcome :=
  match decision with
  | some (d, ok) => if d ≤ deadline then (if ok then .grantedExpress else .refused)
                    else if deadline < today then .grantedTacit else .pending
  | none => if deadline < today then .grantedTacit else .pending

/-- Source: DL 56/2018 [anexo2] art. 237-A n.º 9 (vigor 1900-01-01). Changes are notified as soon as they become effective, with the updated version. -/
abbrev changeNotifiedOk237 (notifiedOn effectiveOn : Date) (updatedVersion : Bool) : Prop :=
  notifiedOn ≤ effectiveOn ∧ updatedVersion = true

/-- Source: DL 56/2018 [anexo2] art. 237-A n.os 10 e 11 (vigor 1900-01-01). Documents are free of charge, on the websites of manager and distributor, in durable medium or paper on request, before the investment or when effective, in an allowed language. -/
abbrev informationDutyMet (free onWebsites onRequestDelivery timely langOk : Bool) : Prop :=
  free = true ∧ onWebsites = true ∧ onRequestDelivery = true ∧ timely = true ∧ langOk = true

/-- A late decision does not undo the tacit grant: a refusal notified on day 31 after the request is too late. -/
theorem late_refusal_ineffective :
    outcome237A (deadline237A ⟨2024, 1, 1⟩ none) ⟨2024, 3, 1⟩ (some (⟨2024, 2, 15⟩, false)) = .grantedTacit := by decide

/-- A refusal on the last day of the period stands. -/
theorem refusal_on_last_day :
    outcome237A (deadline237A ⟨2024, 1, 1⟩ none) ⟨2024, 3, 1⟩ (some (⟨2024, 1, 31⟩, false)) = .refused := by decide

/-- Additional information restarts the period from its receipt. -/
theorem additional_info_restarts :
    deadline237A ⟨2024, 1, 1⟩ (some ⟨2024, 1, 20⟩) = ⟨2024, 2, 19⟩ := by decide +kernel

/-! ## Artigo 239 -/

/-- Source: DL 56/2018 [anexo2] art. 239 n.º 1 (vigor 1900-01-01). The CMVM transmits the process within 20 days of receiving it fully instructed. -/
def transmissionDeadline (received : Date) : Date := Date.addDays received 20

/-- Source: DL 56/2018 [anexo2] art. 239 n.º 2 (vigor 1900-01-01). The CMVM must refuse when the activity violates the Regime, or a EU feeder's master is not an EU AIF managed by an EU manager (unlike 231, a duty not a power). -/
abbrev mustRefuse239 (activityViolates euFeeder masterEuAifWithEuManager : Bool) : Prop :=
  activityViolates = true ∨ (euFeeder = true ∧ masterEuAifWithEuManager = false)

/-- Source: DL 56/2018 [anexo2] art. 239 n.º 3 (vigor 1900-01-01). The transmission carries a CMVM declaration that the entity is authorised to manage AIF with that strategy. -/
abbrev transmissionComplete (declarationAttached authorisedForStrategy : Bool) : Prop :=
  declarationAttached = true ∧ authorisedForStrategy = true

/-- Source: DL 56/2018 [anexo2] art. 239 n.º 4 (vigor 1900-01-01). Marketing in the host states may start from the date of the CMVM's notification of the transmission. -/
abbrev mayStartInHostStates (transmissionNotifiedOn : Option Date) (today : Date) : Prop :=
  ∃ d, transmissionNotifiedOn = some d ∧ d ≤ today

/-- Source: DL 56/2018 [anexo2] art. 239 n.º 6 (vigor 1900-01-01). The process and the declaration are in a language customary in international finance. -/
abbrev languageOk239 (processInFinanceLanguage declarationInFinanceLanguage : Bool) : Prop :=
  processInFinanceLanguage = true ∧ declarationInFinanceLanguage = true

/-- The CMVM's power to refuse under 231 and its duty under 239 have the same grounds (for a feeder), so a feeder
whose master is not an EU AIF with an EU manager cannot be neither refused nor transmitted. -/
theorem refuse_grounds_231_239 (a f m : Bool) : mayRefuse231 a f m ↔ mustRefuse239 a f m := by
  simp [mayRefuse231, mustRefuse239]

/-! ## Artigo 240 -/

/-- Source: DL 56/2018 [anexo2] art. 240 n.º 1 (vigor 1900-01-01). Same time limits as 232 n.º 1 for changes of the elements notified under 238. -/
abbrev changeNoticeOk240 (planned : Bool) (noticeOn effectiveOn knownOn : Date) : Prop :=
  changeNoticeOk planned noticeOn effectiveOn knownOn

/-- Source: DL 56/2018 [anexo2] art. 240 n.º 2 (vigor 1900-01-01). Articles 232 n.os 2 and 3 apply correspondingly. -/
abbrev measures240 (adoptedAgainst unforeseen noncompliant : Bool) : Prop := mustTakeMeasures adoptedAgainst unforeseen noncompliant

/-- Source: DL 56/2018 [anexo2] art. 240 n.º 3 (vigor 1900-01-01). The CMVM immediately informs the host authorities of changes it did not oppose, and ESMA only if they concern termination or additional AIF. -/
def informees240 (opposed endsOrAddsAIF : Bool) : Bool × Bool :=
  (!opposed, !opposed && endsOrAddsAIF)

/-! ## Artigo 243 -/

/-- Source: DL 56/2018 [anexo2] art. 243 n.º 1 (vigor 1900-01-01). The matters for which a waiver may be given. -/
inductive Matter | portfolio | financing | relatedParties | corporateEvents
  deriving DecidableEq

/-- A request for a temporary waiver. -/
structure Waiver where
  requestedWithReasons : Bool
  instrumentalAndNecessary : Bool
  months : Nat

/-- Source: DL 56/2018 [anexo2] art. 243 n.os 1 e 2 (vigor 1900-01-01). Temporary waiver: reasoned request, grounded as instrumental and necessary for participants' protection, duration at most three months. -/
abbrev waiverValid (_m : Matter) (w : Waiver) : Prop :=
  w.requestedWithReasons = true ∧ w.instrumentalAndNecessary = true ∧ w.months ≤ 3

/-- Source: DL 56/2018 [anexo2] art. 243 n.º 2 (vigor 1900-01-01). Total duration after `renewals` renewals of an equal period (three months each). -/
def totalMonths (renewals : Nat) : Nat := 3 * (1 + renewals)

/-- Reading "renovável" as a single renewal caps the waiver at six months; reading it as renewable repeatedly leaves
no cap at all. -/
theorem renovacoes_leituras :
    totalMonths 1 = 6 ∧ ∀ N : Nat, ∃ r, N ≤ totalMonths r := by
  refine ⟨rfl, fun N => ⟨N, ?_⟩⟩
  unfold totalMonths; omega

/-! ## Artigo 250 -/

/-- Source: DL 56/2018 [anexo2] art. 250 n.º 2 (vigor 1900-01-01). Two months from the issue of a guideline or recommendation to say whether it is complied with. -/
def confirmationDeadline (issued : Date) : Date := addMonths issued 2

/-- Source: DL 56/2018 [anexo2] art. 250 n.º 2 (vigor 1900-01-01). The confirmation was in time. -/
abbrev confirmationTimely (issued confirmedOn : Date) : Prop := confirmedOn ≤ confirmationDeadline issued

/-- Source: DL 56/2018 [anexo2] art. 250 n.º 2 (vigor 1900-01-01). The CMVM must give ESMA the reasons if either authority does not comply nor intends to. -/
abbrev mustGiveReasons (cmvmComplies bdpComplies : Bool) : Prop := cmvmComplies = false ∨ bdpComplies = false

/-! ## Artigo 252 -/

/-- Source: DL 56/2018 [anexo2] art. 252 n.º 3 (vigor 1900-01-01). Personal data exchanged between authorities may be kept at most five years. -/
abbrev retentionOk (months : Nat) : Prop := months ≤ 60

/-- Source: DL 56/2018 [anexo2] art. 252 n.º 4 (vigor 1900-01-01). The CMVM may refer a disagreement to ESMA, after a binding opinion of Banco de Portugal when the matter is its competence. -/
abbrev mayRefer (disagrees cooperationRequired bdpCompetence bdpBindingOpinion : Bool) : Prop :=
  disagrees = true ∧ cooperationRequired = true ∧ (bdpCompetence = true → bdpBindingOpinion = true)

/-! ## Artigo 255: coimas -/

/-- Seriousness of the contraordenação. -/
inductive Severity | muitoGrave | grave
  deriving DecidableEq

/-- Source: DL 56/2018 [anexo2] art. 255 n.º 1 (vigor 1900-01-01). Minimum coima: €25 000 (very serious), €12 500 (serious). -/
def frameMin : Severity → Int
  | .muitoGrave => 2500000
  | .grave => 1250000

/-- Source: DL 56/2018 [anexo2] art. 255 n.º 1 (vigor 1900-01-01). Maximum coima: €5 000 000 (very serious), €2 500 000 (serious). -/
def frameMax : Severity → Int
  | .muitoGrave => 500000000
  | .grave => 250000000

/-- Source: DL 56/2018 [anexo2] art. 255 n.º 2 (vigor 1900-01-01). The maximum is raised to the greater of three times the economic benefit and (very serious only) 10 % of turnover, when that exceeds the legal maximum. -/
abbrev withinMax (s : Severity) (benefit : Int) (turnover : Option Int) (fine : Int) : Prop :=
  fine ≤ frameMax s ∨ fine ≤ 3 * benefit ∨ (s = .muitoGrave ∧ ∃ t, turnover = some t ∧ fine * 10 ≤ t)

/-- Source: DL 56/2018 [anexo2] art. 255 n.os 1 e 2 (vigor 1900-01-01). A coima lies in the frame, with the raised maximum. -/
abbrev fineInFrame (s : Severity) (benefit : Int) (turnover : Option Int) (fine : Int) : Prop :=
  frameMin s ≤ fine ∧ withinMax s benefit turnover fine

/-- Source: DL 56/2018 [anexo2] art. 255 n.º 4 (vigor 1900-01-01). A duty with a deadline is breached as soon as the deadline is exceeded. -/
abbrev deadlineBreached (deadline today : Date) : Prop := deadline < today

/-- Source: DL 56/2018 [anexo2] art. 255 n.º 5 (vigor 1900-01-01). Information not disclosed through the adequate means counts as not disclosed. -/
abbrev counts_as_disclosed (throughAdequateMeans : Bool) : Prop := throughAdequateMeans = true

/-- The frame of serious offences is exactly half that of very serious ones, at both ends. -/
theorem grave_half_of_muito_grave :
    2 * frameMin .grave = frameMin .muitoGrave ∧ 2 * frameMax .grave = frameMax .muitoGrave := by decide

/-- Without benefit nor turnover information the raised maximum is the legal one. -/
theorem no_raise_without_benefit (s : Severity) (fine : Int) :
    withinMax s 0 none fine ↔ fine ≤ frameMax s := by
  cases s <;> simp [withinMax, frameMax] <;> omega

/-- Only very serious offences have the turnover limb: for serious ones turnover is irrelevant. -/
theorem turnover_irrelevant_grave (b t fine : Int) :
    withinMax .grave b (some t) fine ↔ withinMax .grave b none fine := by
  simp [withinMax]

/-! ## Artigo 261: sanções acessórias -/

/-- Source: DL 56/2018 [anexo2] art. 261 n.º 1 (vigor 1900-01-01). The accessory sanctions a) to f). -/
inductive Accessory | seizure | prohibition | inhibition | publication | revokeAuthorization | cancelRegistration
  deriving DecidableEq

/-- Source: DL 56/2018 [anexo2] art. 261 n.os 2 e 3 (vigor 1900-01-01). Maximum duration in years of b) and c): five from the final decision, doubled for a wilful very serious offence when the offender was previously convicted of one. The others have no duration. -/
def maxYears (s : Accessory) (wilfulVeryGrave previousVeryGrave : Bool) : Option Nat :=
  match s with
  | .prohibition | .inhibition => some (if wilfulVeryGrave && previousVeryGrave then 10 else 5)
  | _ => none

/-- Source: DL 56/2018 [anexo2] art. 261 n.º 2 (vigor 1900-01-01). A duration is allowed if within the cap (when there is one). -/
abbrev durationOk (s : Accessory) (wilfulVeryGrave previousVeryGrave : Bool) (years : Nat) : Prop :=
  ∀ n, maxYears s wilfulVeryGrave previousVeryGrave = some n → years ≤ n

/-- Source: DL 56/2018 [anexo2] art. 261 n.º 5 (vigor 1900-01-01). The authority or court must communicate sanctions c), e), f) to the body that granted the authorization or registration. -/
def mustCommunicate : Accessory → Bool
  | .inhibition | .revokeAuthorization | .cancelRegistration => true
  | _ => false

/-- The cap is always five or ten years. -/
theorem maxYears_five_or_ten (s : Accessory) (w p : Bool) (n : Nat)
    (h : maxYears s w p = some n) : n = 5 ∨ n = 10 := by
  cases s <;> cases w <;> cases p <;> simp [maxYears] at h <;> omega

/-- Revocations and cancellations (e, f) are not capped, though they must be communicated. -/
theorem revocation_uncapped (w p : Bool) :
    maxYears .revokeAuthorization w p = none ∧ maxYears .cancelRegistration w p = none ∧
    mustCommunicate .revokeAuthorization = true := by simp [maxYears, mustCommunicate]

/-! ## Artigo 263: custas -/

/-- Source: DL 56/2018 [anexo2] art. 263 n.º 1 (vigor 1900-01-01). When the offence is also imputable to the entity of 258 n.º 2, it is jointly liable for the agent's coimas, costs and charges. -/
def jointLiability (alsoImputableToEntity : Bool) (agentFine agentCosts : Cents) : Cents :=
  if alsoImputableToEntity then agentFine + agentCosts else 0

/-- Source: DL 56/2018 [anexo2] art. 263 n.º 2 (vigor 1900-01-01). Fines and seized economic benefit go entirely to the Sistema de Indemnização dos Investidores. -/
def proceedsToSII (fines seizedBenefit : Cents) : Cents := fines + seizedBenefit

/-- Source: DL 56/2018 [anexo2] art. 263 n.os 3 e 4 (vigor 1900-01-01). Costs are split equally among all arguidos; only convicted ones owe their part. -/
def custasOwed (total : Nat) (arguidos convicted : Nat) : Nat := convicted * (total / arguidos)

/-- Source: DL 56/2018 [anexo2] art. 263 n.º 6 (vigor 1900-01-01). Reimbursement in tenths of UC: half a UC (5) for the first 100 pages or fraction, plus one tenth for each further 25 pages or fraction. -/
def reimbursementTenthsUC (pages : Nat) : Nat :=
  if pages = 0 then 0 else if pages ≤ 100 then 5 else 5 + (pages - 100 + 24) / 25

/-- Source: DL 56/2018 [anexo2] art. 263 n.º 6 (vigor 1900-01-01). The reimbursement in cents for a given UC (cents), rounded down. -/
def reimbursementCents (uc : Nat) (pages : Nat) : Nat := reimbursementTenthsUC pages * uc / 10

/-- The costs charged never exceed the total, whoever is convicted. -/
theorem custas_le_total (total arguidos convicted : Nat) (h : convicted ≤ arguidos) :
    custasOwed total arguidos convicted ≤ total := by
  unfold custasOwed
  calc convicted * (total / arguidos) ≤ arguidos * (total / arguidos) := Nat.mul_le_mul_right _ h
    _ ≤ total := Nat.mul_div_le total arguidos

/-- The reimbursement is monotone in the number of pages. -/
theorem reimbursement_mono (p q : Nat) (h : p ≤ q) :
    reimbursementTenthsUC p ≤ reimbursementTenthsUC q := by
  unfold reimbursementTenthsUC
  repeat' split
  all_goals omega

/-- The steps: 100 pages half a UC, 101 pages 0,6 UC, 125 pages 0,6 UC, 126 pages 0,7 UC. -/
theorem reimbursement_steps :
    reimbursementTenthsUC 100 = 5 ∧ reimbursementTenthsUC 101 = 6 ∧
    reimbursementTenthsUC 125 = 6 ∧ reimbursementTenthsUC 126 = 7 := by decide

/-! ## Artigo 266 -/

/-- Source: DL 56/2018 [anexo2] art. 266 n.º 1 (vigor 1900-01-01). A witness or expert who does not appear and does not justify the absence at the act or within five working days is penalised. -/
abbrev penaltyApplies (failedToAppear : Bool) (justifiedAfterWD : Option Nat) : Prop :=
  failedToAppear = true ∧ ∀ d, justifiedAfterWD = some d → 5 < d

/-- Source: DL 56/2018 [anexo2] art. 266 n.º 1 (vigor 1900-01-01). The pecuniary sanction is at most 10 UC. -/
abbrev penaltyWithinCap (uc penalty : Cents) : Prop := penalty ≤ 10 * uc

/-- Source: DL 56/2018 [anexo2] art. 266 n.º 2 (vigor 1900-01-01). Payment is due within ten working days of notification, else coercive collection. -/
abbrev coerciveCollection (paidAfterWD : Option Nat) : Prop := ∀ d, paidAfterWD = some d → 10 < d

/-- Justification on the fifth working day saves the absent witness; on the sixth it does not. -/
theorem justification_cliff :
    ¬ penaltyApplies true (some 5) ∧ penaltyApplies true (some 6) ∧ penaltyApplies true none := by
  simp [penaltyApplies]

/-! ## Artigo 271: processo sumaríssimo -/

/-- Source: DL 56/2018 [anexo2] art. 271 n.º 1 (vigor 1900-01-01). Ceiling of the coima in the summary procedure: three times the minimum of the abstract frame. -/
def summaryCeiling (frameMinimum : Int) : Int := 3 * frameMinimum

/-- The decision of n.º 1: an admonition or a coima up to the ceiling. -/
inductive SummaryDecision | admonition (reason : Unit) | fine (amount : Int)

/-- Source: DL 56/2018 [anexo2] art. 271 n.º 1 (vigor 1900-01-01). Available before formal accusation, when the gravity and culpability are slight, and the coima does not exceed the ceiling (a coima still reaches at least the minimum, 255). -/
abbrev summaryAllowed (slightGravityAndCulpa beforeAccusation : Bool) (frameMinimum : Int) (d : SummaryDecision) : Prop :=
  slightGravityAndCulpa = true ∧ beforeAccusation = true ∧
  match d with
  | .admonition _ => True
  | .fine a => frameMinimum ≤ a ∧ a ≤ summaryCeiling frameMinimum

/-- What happens afterwards. -/
structure Reaction where
  refusedOrSilent : Bool
  requestedDiligence : Bool
  ordered : Bool
  complied : Bool
  isFine : Bool
  paidInTenDays : Bool

/-- Source: DL 56/2018 [anexo2] art. 271 n.º 5 (vigor 1900-01-01). The decision lapses on refusal or silence, a request for a further diligence, non-compliance with the n.º 2 order, or non-payment within ten days. -/
abbrev decisionLapses (r : Reaction) : Prop :=
  r.refusedOrSilent = true ∨ r.requestedDiligence = true ∨ (r.ordered = true ∧ r.complied = false) ∨
  (r.isFine = true ∧ r.paidInTenDays = false)

/-- Source: DL 56/2018 [anexo2] art. 271 n.º 6 (vigor 1900-01-01). The decision becomes final, as a conviction, when it has not lapsed (the order was complied with and the coima paid), and the fact cannot be reassessed. -/
abbrev decisionFinal (r : Reaction) : Prop := ¬ decisionLapses r

/-- Source: DL 56/2018 [anexo2] art. 271 n.º 7 (vigor 1900-01-01). No appeal lies against a decision in the summary procedure. -/
abbrev appealable (_summaryDecision : Bool) : Prop := False

/-- The decision is never both final and lapsed. -/
theorem final_xor_lapsed (r : Reaction) : decisionFinal r ↔ ¬ decisionLapses r := Iff.rfl

/-- The summary ceiling is within the frame, with or without negligence, for both severities (so n.º 1 never
reaches the maximum). -/
theorem summary_ceiling_below_max (s : Severity) :
    summaryCeiling (frameMin s) ≤ frameMax s ∧ summaryCeiling (frameMin s / 2) ≤ frameMax s / 2 := by
  cases s <;> decide

/-! ## Artigo 272: suspensão -/

/-- Source: DL 56/2018 [anexo2] art. 272 n.º 3 (vigor 1900-01-01). The suspension lasts two to five years. -/
abbrev suspensionYearsOk (years : Nat) : Prop := 2 ≤ years ∧ years ≤ 5

/-- Source: DL 56/2018 [anexo2] art. 272 n.º 3 (vigor 1900-01-01). It starts when the period for judicial challenge ends and runs for the given years. -/
def suspensionEnd (challengeDeadlineEnd : Date) (years : Nat) : Date := addMonths challengeDeadlineEnd (12 * years)

/-- Source: DL 56/2018 [anexo2] art. 272 n.º 4 (vigor 1900-01-01). Costs are not covered by the suspension. -/
def suspendedAmount (fineOrSanction costs : Cents) (suspended : Bool) : Cents × Cents :=
  (if suspended then 0 else fineOrSanction, costs)

/-- Source: DL 56/2018 [anexo2] art. 272 n.º 5 (vigor 1900-01-01). Revocation in the period: new contraordenação and the purposes not achieved, or breach of the obligations imposed. -/
abbrev revoked (reoffended purposesFailed obligationsBreached : Bool) : Prop :=
  (reoffended = true ∧ purposesFailed = true) ∨ obligationsBreached = true

/-- Source: DL 56/2018 [anexo2] art. 272 n.º 6 (vigor 1900-01-01). The sanction is extinguished when the period elapses without revocation. -/
abbrev extinguished (start : Date) (years : Nat) (today : Date) (rev : Prop) : Prop :=
  suspensionEnd start years < today ∧ ¬ rev

/-- A new contraordenação alone does not revoke if the purposes were still achieved. -/
theorem reoffence_alone_not_enough : ¬ revoked true false false := by simp [revoked]

/-! ## Artigo 273 -/

/-- Source: DL 56/2018 [anexo2] art. 273 n.º 1 (vigor 1900-01-01). The authority sends the file to the Ministério Público within 20 days of the challenge. -/
def remitDeadline (received : Date) : Date := Date.addDays received 20

/-- Source: DL 56/2018 [anexo2] art. 273 n.º 3 (vigor 1900-01-01). The court may decide without a hearing only when neither the arguido, the Ministério Público nor the authority objects. -/
abbrev mayDecideWithoutHearing (arguidoObjects mpObjects authorityObjects : Bool) : Prop :=
  arguidoObjects = false ∧ mpObjects = false ∧ authorityObjects = false

/-- Source: DL 56/2018 [anexo2] art. 273 n.º 6 (vigor 1900-01-01). The Ministério Público may withdraw the accusation only with the authority's agreement. -/
abbrev withdrawalEffective (mpWithdraws authorityAgrees : Bool) : Prop := mpWithdraws = true ∧ authorityAgrees = true

/-- Source: DL 56/2018 [anexo2] art. 273 n.os 7 e 8 (vigor 1900-01-01). The authority may appeal appealable decisions; reformatio in pejus does not apply, and decisions that admit challenge or appeal must say so. -/
abbrev mustStateNoReformatio (admitsChallengeOrAppeal : Bool) : Prop := admitsChallengeOrAppeal = true

/-! ## Artigo 275: prescrição -/

/-- Source: DL 56/2018 [anexo2] art. 275 n.os 5 a 7 (vigor 1900-01-01). Months cap on the suspension of n.º 4, from the abstract maximum coima, the kind of person and whether there was an appeal to the Constitutional Court (doubling). -/
def suspensionCapMonths (maxFine : Cents) (legalPerson tc : Bool) : Nat :=
  let base := if legalPerson then (if maxFine ≤ 150000000 then 30 else 60)
              else (if maxFine ≤ 50000000 then 30 else 60)
  if tc then 2 * base else base

/-- Source: DL 56/2018 [anexo2] art. 275 n.º 1 (vigor 1900-01-01). The procedure prescribes after five years, extended by the days of suspension. -/
def procedureEnd (start : Date) (suspensionDays : Nat) : Date := Date.addDays (addMonths start 60) suspensionDays

/-- Source: DL 56/2018 [anexo2] art. 275 n.º 2 (vigor 1900-01-01). Suspension from the omission of true, clear and complete information until it is given (days). -/
def duplicityDays (omissionOn providedOn : Date) : Nat := providedOn.toDays - omissionOn.toDays

/-- Source: DL 56/2018 [anexo2] art. 275 n.os 4 a 7 (vigor 1900-01-01). Suspension from the notification of the preliminary examination of the appeal until notification of the final decision, limited by the cap. -/
def appealSuspensionDays (examNotified finalNotified : Date) (capMonths : Nat) : Nat :=
  min finalNotified.toDays (addMonths examNotified capMonths).toDays - examNotified.toDays

/-- Source: DL 56/2018 [anexo2] art. 275 n.º 3 (vigor 1900-01-01). Sanctions prescribe five years after the decision becomes final. -/
def sanctionPrescriptionEnd (finalOn : Date) : Date := addMonths finalOn 60

/-- Abstract maximum of the frame with negligence halving (259 n.º 2, not in this batch) and the raise of 255 n.º 2
applied before halving. -/
def maxCapRaisedThenHalved (s : Severity) (neg : Bool) (benefit : Int) (turnover : Int) : Int :=
  let raised := max (max (frameMax s) (3 * benefit)) (if s = .muitoGrave then turnover / 10 else 0)
  if neg then raised / 2 else raised

/-- Same, with the halving first and then the raise. -/
def maxCapHalvedThenRaised (s : Severity) (neg : Bool) (benefit : Int) (turnover : Int) : Int :=
  let base := if neg then frameMax s / 2 else frameMax s
  max (max base (3 * benefit)) (if s = .muitoGrave then turnover / 10 else 0)

/-- 275 n.º 5, pessoas singulares (not a finding: the RGOIC was revoked by DL 27/2023). Whatever the
offence, negligence, benefit or turnover, and in either order of applying 255 n.º 2 and 259 n.º 2,
the abstract maximum exceeds €500 000, so the 30-month limit for natural persons never applies: only
the 60 months (120 with an appeal to the Constitutional Court). -/
theorem n5_pessoa_singular_inalcancavel (s : Severity) (neg : Bool) (benefit turnover : Int) :
    50000000 < maxCapRaisedThenHalved s neg benefit turnover ∧
    50000000 < maxCapHalvedThenRaised s neg benefit turnover ∧
    suspensionCapMonths (maxCapRaisedThenHalved s neg benefit turnover) false false = 60 ∧
    suspensionCapMonths (maxCapHalvedThenRaised s neg benefit turnover) false false = 60 := by
  have key : ∀ s : Severity, 125000000 ≤ frameMax s / 2 := by intro s; cases s <;> decide
  have key2 : ∀ s : Severity, frameMax s / 2 ≤ frameMax s := by intro s; cases s <;> decide
  have e1 : 50000000 < maxCapRaisedThenHalved s neg benefit turnover := by
    have := key s
    have := key2 s
    unfold maxCapRaisedThenHalved
    cases neg <;> cases s <;> simp [frameMax] at * <;> omega
  have e2 : 50000000 < maxCapHalvedThenRaised s neg benefit turnover := by
    have := key s
    unfold maxCapHalvedThenRaised
    cases neg <;> cases s <;> simp [frameMax] at * <;> omega
  refine ⟨e1, e2, ?_, ?_⟩ <;> simp [suspensionCapMonths] <;> omega

/-- For legal persons the 30-month limit of n.º 5 is reached only by serious offences committed with negligence
(maximum €1 250 000), and only when the maximum is not raised. -/
theorem n5_pessoa_coletiva_so_graves_negligentes :
    suspensionCapMonths (maxCapRaisedThenHalved .grave true 0 0) true false = 30 ∧
    suspensionCapMonths (maxCapRaisedThenHalved .grave false 0 0) true false = 60 ∧
    suspensionCapMonths (maxCapRaisedThenHalved .muitoGrave true 0 0) true false = 60 := by decide

/-- A prescription with no suspension: 5 years from the start. -/
theorem procedure_five_years :
    procedureEnd ⟨2020, 6, 15⟩ 0 = ⟨2025, 6, 15⟩ := by decide +kernel

/-! ## Artigo 278: divulgação de decisões -/

/-- Source: DL 56/2018 [anexo2] art. 278 n.º 1 (vigor 1900-01-01). A conviction for a very serious or serious offence is published on the authority's site once the challenge period has elapsed, even if challenged (stating so). -/
abbrev mustPublish (s : Option Severity) (challengePeriodElapsed : Bool) : Prop :=
  s.isSome = true ∧ challengePeriodElapsed = true

/-- Source: DL 56/2018 [anexo2] art. 278 n.º 1 (vigor 1900-01-01). A published extract must contain at least the identity of the agent, the legal type and the nature of the offence. -/
abbrev extractOk (identity legalType nature : Bool) : Prop := identity = true ∧ legalType = true ∧ nature = true

/-- Source: DL 56/2018 [anexo2] art. 278 n.º 4 (vigor 1900-01-01). Publication may be deferred or made anonymous: a) summary proceedings with suspension, or otherwise with slight unlawfulness and guilt; b) risk to a criminal investigation; c) contrary to investors' interests, serious market harm, or disproportionate damage. -/
abbrev mayDeferOrAnonymise (summary suspended slight investigationRisk harmful : Bool) : Prop :=
  (summary = true ∧ (suspended = true ∨ slight = true)) ∨ investigationRisk = true ∨ harmful = true

/-- Source: DL 56/2018 [anexo2] art. 278 n.º 5 (vigor 1900-01-01). Publication may be omitted in the cases of a) and c) when anonymity or deferral is not enough. -/
abbrev mayOmit (caseA caseC insufficient : Bool) : Prop := (caseA = true ∨ caseC = true) ∧ insufficient = true

/-- Source: DL 56/2018 [anexo2] art. 278 n.º 6 (vigor 1900-01-01). Minimum availability, in months from finality: five years, or the duration of a longer accessory sanction. -/
def minAvailabilityMonths (sanctionMonths : Nat) : Nat := max 60 sanctionMonths

/-- The availability period is never shorter than five years nor than the accessory sanction. -/
theorem availability_bounds (m : Nat) : 60 ≤ minAvailabilityMonths m ∧ m ≤ minAvailabilityMonths m := by
  unfold minAvailabilityMonths; omega

end Law.Acts.DL_56_2018.P006
