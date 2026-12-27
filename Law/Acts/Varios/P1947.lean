import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1947: DLR 3/2014/A (SOREFIL cultural support, Azores), DLR 18/2020/A (family-farming statute,
# Azores), DLR 1/2023/M (mortgage-interest support, Madeira), DL 165/1986 (Madeira free zone), DL 408/1989
# (higher-education and research pay structure), DL 268/1994 (condominium)

## Articles formalized
* DLR 3/2014/A art. 11 (15-business-day decision; support realised in the year of grant; lapse on a)-d), with
  the 60-day contract and 30-day final-report periods; effects only after publication in the Jornal Oficial; advance
  up to 80 %; balance paid on invoices and final report), art. 14 (final report within 30 days of the conclusion of
  the project; approval closes the file).
* DLR 18/2020/A art. 3 b), c) (family farm: family labour > 50 % of total labour in UTA; household members),
  art. 4-B (20-business-day decision), art. 4-C (two-year validity from issue; 10-business-day renewal; renewed
  title counted from its own issue), art. 4-D (revocation grounds, prior hearing, loss of rights), art. 5
  (cumulative conditions: age ≥ 18, taxable income ≤ 34 RMMG, POSEI support ≤ 10 000 €, family farm in the Region
  registered in iSIP, unpaid family labour ≥ 50 % of the estimated labour, fiscal domicile), art. 7 (10 business days
  to report changes).
* DLR 1/2023/M art. 4 (renegotiation diligence in the six months before the application), art. 5 (household,
  dependants, monthly income = 1/12, effort rate, reference date 2022-07-31, convergence factor 0,5 a year up to 2 %,
  convergence rate), art. 6 (eligibility: residence, credit up to 2022-07-31, capital ≤ 240 000 €), art. 7
  (support ≤ 200 € and ≤ instalment increase; no support if TE after > 45 % or support < 25 €; duration; cessation;
  cumulation), art. 8 (exclusion grounds; TE before < 25 %), art. 9 n.º 1 c) (spread reduced by ≥ 10 %),
  art. 11 (cessation, two-year bar, refund with moratory interest for a) and b), prior hearing).
* DL 165/1986 art. 7 (free-zone tax exemptions; c) only until 2011-12-31), art. 9 (no employer social-security
  deductions for trainees/apprentices admitted under 22, until they reach 22).
* DL 408/1989 art. 2 (pay = index × index-100 value / 100; rector 355, vice-rector 340; full-time = 2/3 of
  exclusive dedication), art. 3 (promotion escalão), art. 4 (three years per escalão, two for trainee assistants and
  trainee researchers), art. 5 (transition rules n.os 2-7, 9, 10), art. 6 (dates of effect and of extinction of
  escalão 0).
* DL 268/1994 art. 1-A (remote assembly of condominium owners), art. 3 (15-day registered-mail notice of a sale;
  liability of the seller on default).

## Modelling choices and readings
* "No prazo de N dias a contar de X" / "N dias após X": the day of X is not counted; the last day is X + N calendar
  days. Months and years are added on the calendar with the day clamped (`addMonths`). Business-day periods take
  the calendar as an input `isBD`; an act is in time if fewer than N business days strictly separate it from the
  event.
* Money in cents, rates in milli-percent (`Law.Common`). Exact values kept; ratios are compared cross-multiplied.
* Judgement facts («fundamentadamente», «não disponham da totalidade dos meios», breach of obligations, abusive use)
  are `Bool` inputs. RMMG, the index-100 value, the income band and weights of the DLR 1/2023/M portaria are
  parameters.
* DLR 18/2020/A art. 4-B: the 20 business days run from the later of submission and receipt of the complete file.
  Art. 3 c): the closing condition (common economy and regular participation) is read as applying to every member.
* DLR 1/2023/M: the effort rate (art. 5 q) is instalment / (corrected annual income / 12), compared cross-multiplied; TE after support uses
  the instalment net of the support. The TE thresholds of art. 7 n.º 4 a) (45 %) and art. 8 n.º 5 c) (25 %) are
  updatable by portaria (art. 7 n.º 7, art. 8 n.º 6), so they are parameters with the statutory defaults.
  Art. 9 n.º 1 c): "redução do spread, em pelo menos 10 %" is read as a relative reduction of the spread.
  "Nos seis meses anteriores à candidatura" = diligence on or before the application and no more than six calendar
  months earlier. "Menores de idade" is a `Bool` input (age of majority not read in this batch).
* DL 408/1989 art. 5 n.os 5 and 6: the two years in the situation of trainee assistant are counted
  from the day it began to the day of the transition, from date to date (DL 47344/1966 [anexo] art.
  279 c)). Less than two years is before the day on which they end, more than two from the day
  after.
* DL 408/1989 art. 3 b): "índice superior mais aproximado" is the first escalão of the new category paying strictly
  more than the current pay; "escalão seguinte" applies when the pay that progression in the old category would give
  is higher than that escalão's pay (if no following escalão exists, the found one is kept).
* DL 268/1994 art. 1-A: "a maioria dos condóminos" is read as more than half of the condominium owners by number.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Notes (not findings)
* DLR 3/2014/A: art. 11 n.º 4 d) counts 30 days from the *planned* conclusion, art. 14 n.º 2 from the actual
  conclusion. When the project ends after the planned date, a report on time under art. 14 still triggers the lapse
  of art. 11 (`late_conclusion_report_in_time_but_lapsed`). Late conclusion is itself likely a contractual breach
  (art. 11 n.º 4 b)-c)), so this is recorded as a note. The two expense tables of art. 14 n.º 4 b)-c) are images in
  the DB ("ver documento original"); the rest of art. 14 is formalized.
* DLR 18/2020/A: art. 3 b) needs family labour > 50 % of the actual total; art. 5 e) ≥ 50 % of the *estimated*
  labour and unpaid. At exactly half (actual = estimated) e) is met but b) is not
  (`exactly_half_meets_e_not_b`); different bases, so not a conflict. Art. 4-D c): during the six months after
  expiry an unrenewed title cannot be revoked on ground c) (`no_c_revocation_within_six_months`).
* DLR 1/2023/M: art. 4 n.º 2 and art. 8 n.º 5 d) state the same renegotiation condition (`renegotiation_rules_agree`).
  An instalment increase under 25 € can never yield support (`small_increase_no_support`). The convergence factor
  saturates at 2 % after four years (`convergence_factor_saturates`).
* DL 408/1989 art. 5: an assistente estagiário whose two years in that situation end on the very
  day of the transition is covered by neither n.º 5 ("menos de dois anos") nor n.º 6
  ("mais de dois anos") (`trainee_exactly_two_years_unaddressed`); a professor
  auxiliar with no special diuturnidade is not covered by n.º 4. If "sua categoria" in n.º 3 is the same category
  for a professor auxiliar agregado as for a professor auxiliar, the agregado with 2 or 3 diuturnidades lands one
  escalão below the non-agregado (`auxiliar_agregado_below_auxiliar`); the categories were not read in this batch.
  This is a spent 1989 transitional rule, so recorded as notes.
* DL 165/1986 art. 7 c): the exemption ended on 2011-12-31 (`zfm_c_expired`); a), b), d), e) carry no end date.

## Left out
Definitions without a threshold (DLR 18/2020/A art. 3 a), d)-j); DLR 1/2023/M art. 5 h)-l), p)); the ranking
weights of DLR 1/2023/M art. 9 n.º 2 (portaria); communications of DLR 18/2020/A arts. 4-B n.º 3, 4-D n.º 4; the
content items of the final report (DLR 3/2014/A art. 14 n.os 1, 4, 5); the posting of the administrator's identity and
owners' contact data (DL 268/1994 art. 3 n.os 1-2).
-/

namespace Law.Acts.Varios.P1947

open Law
open Law.Prazos (addMonths mesesAntes)

/-! ## Date helpers -/

/-- `act` is no later than the last day of a period of `n` days counted from `event` (day of `event` excluded). -/
def withinDays (event act : Date) (n : Nat) : Bool := decide (act.toDays ≤ event.toDays + n)

/-- Business days strictly between `event` and `act`. -/
def bdStrictlyBetween (isBD : Date → Bool) (event act : Date) : Nat :=
  ((List.range (act.toDays - event.toDays - 1)).filter
    (fun i => isBD (Date.ofDays (event.toDays + i + 1)))).length

/-- `act` is within `n` business days of `event`: on or before the `n`-th business day after it. -/
def withinBD (isBD : Date → Bool) (event act : Date) (n : Nat) : Bool :=
  decide (act.toDays ≤ event.toDays) || decide (bdStrictlyBetween isBD event act < n)

/-- The period of `n` days after `start` has run out by `today` and `done` (if any) did not occur within it. -/
def periodMissed (start : Date) (n : Nat) (done : Option Date) (today : Date) : Bool :=
  decide (start.toDays + n < today.toDays) &&
    !(match done with | some d => withinDays start d n | none => false)

/-! ## DLR 3/2014/A — SOREFIL -/

/-- Source: DLR 3/2014/A [corpo] art. 11 n.º 1 (vigor 2020-04-02). The regional member of government decides on the viability and amount within fifteen business days of receiving the commission's minutes. -/
def grantDecisionInTime (isBD : Date → Bool) (minutesReceived decision : Date) : Bool :=
  withinBD isBD minutesReceived decision 15

/-- Source: DLR 3/2014/A [corpo] art. 11 n.º 3 (vigor 2020-04-02). The supported activity is carried out in the calendar year in which the support is granted. -/
def realisedInGrantYear (granted executed : Date) : Bool := decide (granted.y = executed.y)

structure SorefilGrant where
  communication : Date
  contractReturned : Option Date
  obligationBreach : Bool
  activitiesMismatch : Bool
  plannedConclusion : Date
  finalReport : Option Date

/-- Source: DLR 3/2014/A [corpo] art. 11 n.º 4 d) (vigor 2020-04-02). Lapse ground d): thirty days after the planned conclusion without the final report. -/
def lapseD (plannedConclusion : Date) (finalReport : Option Date) (today : Date) : Bool :=
  periodMissed plannedConclusion 30 finalReport today

/-- Source: DLR 3/2014/A [corpo] art. 11 n.º 4 (vigor 2020-04-02). The support lapses if a) the signed contract is not returned within sixty days of the communication, b) any obligation is breached, c) the activities do not match the application, or d) the final report is not delivered within thirty days of the planned conclusion. -/
def grantLapsed (g : SorefilGrant) (today : Date) : Bool :=
  periodMissed g.communication 60 g.contractReturned today || g.obligationBreach || g.activitiesMismatch ||
    lapseD g.plannedConclusion g.finalReport today

/-- Source: DLR 3/2014/A [corpo] art. 11 n.º 5 (vigor 2020-04-02). The grant produces effects only after its publication in the Jornal Oficial. -/
def grantEffective (publication : Option Date) (t : Date) : Bool :=
  match publication with | some p => decide (p ≤ t) | none => false

/-- Source: DLR 3/2014/A [corpo] art. 11 n.º 6 (vigor 2020-04-02). An advance may be paid of up to 80 % of the total granted. -/
def advanceOk (total advance : Cents) : Bool :=
  decide (0 ≤ advance) && decide (100 * advance ≤ 80 * total)

/-- Source: DLR 3/2014/A [corpo] art. 11 n.º 7 (vigor 2020-04-02). The whole support, or the balance after an advance, is paid when invoices, receipts and proofs of payment and the final report are presented; returns the amount then payable. -/
def balancePayable (total advancePaid : Cents) (proofsPresented reportPresented : Bool) : Cents :=
  if proofsPresented && reportPresented then total - advancePaid else 0

/-- Source: DLR 3/2014/A [corpo] art. 14 n.º 2 (vigor 1900-01-01). The final report is sent to the regional culture directorate within thirty days of the conclusion of the project. -/
def finalReportInTime (conclusion report : Date) : Bool := withinDays conclusion report 30

/-- Source: DLR 3/2014/A [corpo] art. 14 n.º 3 (vigor 1900-01-01). The application file is closed only once the final report is analysed and approved by the directorate. -/
def fileClosed (reportApproved : Bool) : Bool := reportApproved

/-- When the project ends after the planned date, a final report on the last day allowed by art. 14 n.º 2 is in time
there, yet ground d) of art. 11 n.º 4 has already run. -/
theorem late_conclusion_report_in_time_but_lapsed (planned actual report today : Date)
    (hlate : planned.toDays < actual.toDays) (hr : report.toDays = actual.toDays + 30)
    (ht : report.toDays ≤ today.toDays) :
    finalReportInTime actual report = true ∧ lapseD planned (some report) today = true := by
  simp only [finalReportInTime, lapseD, periodMissed, withinDays]
  constructor
  · simp; omega
  · simp; omega

/-! ## DLR 18/2020/A — Estatuto da Agricultura Familiar (Azores) -/

/-- Source: DLR 18/2020/A [corpo] art. 3 b) (vigor 2022-08-27). Family farm: family labour, in UTA, is more than 50 % of the farm's total labour (both in the same unit, e.g. milli-UTA). -/
def familyFarm (familyLabour totalLabour : Nat) : Bool := decide (totalLabour < 2 * familyLabour)

inductive Kin
  | spouse | unionOfFact
  | directLine (degree : Nat)
  | affinity
  | otherDependant
  deriving DecidableEq, Repr

/-- Source: DLR 18/2020/A [corpo] art. 3 c) (vigor 2022-08-27). Household: spouses, direct-line relatives in the 1st and 2nd degree, relatives by affinity, partners in union of fact and other dependants, living in common economy with the farm holder and taking part regularly in the farm's activity. -/
def farmHouseholdMember (k : Kin) (commonEconomy participatesRegularly : Bool) : Bool :=
  let kinOk := match k with
    | .directLine d => decide (1 ≤ d ∧ d ≤ 2)
    | _ => true
  kinOk && commonEconomy && participatesRegularly

/-- Source: DLR 18/2020/A [corpo] art. 4-B n.º 1 (vigor 2022-08-27). The directorate decides within 20 business days after the submission of the request or the receipt of the complete documentation (the later of the two). -/
def statuteDecisionInTime (isBD : Date → Bool) (submission docsComplete decision : Date) : Bool :=
  let start := if submission.toDays ≤ docsComplete.toDays then docsComplete else submission
  withinBD isBD start decision 20

/-- Source: DLR 18/2020/A [corpo] art. 4-C n.os 1 and 4 (vigor 2022-08-27). The statute is valid for two years from the issue of the title (a renewed title counts from its own issue). -/
def titleExpiry (issue : Date) : Date := addMonths issue 24

/-- Source: DLR 18/2020/A [corpo] art. 4-C n.os 1 and 4 (vigor 2022-08-27). The title is valid on `t` when `t` lies between its issue and the end of the two-year period. -/
def titleValidOn (issue t : Date) : Bool := decide (issue ≤ t) && decide (t ≤ titleExpiry issue)

/-- Source: DLR 18/2020/A [corpo] art. 4-C n.º 3 (vigor 2022-08-27). The renewed title is issued within 10 business days of receipt of the renewal request. -/
def renewalInTime (isBD : Date → Bool) (request renewal : Date) : Bool := withinBD isBD request renewal 10

/-- Source: DLR 18/2020/A [corpo] art. 4-D n.º 1 c) (vigor 2022-08-27). Ground c): the title was not renewed within six months of the end of its validity. -/
def notRenewedInSixMonths (expiry : Date) (renewalRequest : Option Date) (today : Date) : Bool :=
  decide (addMonths expiry 6 < today) &&
    !(match renewalRequest with | some r => decide (r ≤ addMonths expiry 6) | none => false)

/-- Source: DLR 18/2020/A [corpo] art. 4-D n.º 1 (vigor 2022-08-27). The title may be revoked on a) breach of an attribution condition, b) abusive or fraudulent use to obtain benefits, or c) no renewal within six months after expiry. -/
def mayRevokeTitle (conditionBreached abusiveUse : Bool) (expiry : Date) (renewalRequest : Option Date)
    (today : Date) : Bool :=
  conditionBreached || abusiveUse || notRenewedInSixMonths expiry renewalRequest today

/-- Source: DLR 18/2020/A [corpo] art. 4-D n.os 2 and 3 (vigor 2022-08-27). A revocation is lawful only on a ground of n.º 1 and after hearing the interested party under the CPA; it entails the loss of the access rights of the diploma. Returns whether the holder keeps the rights. -/
def keepsStatuteRights (revocationDecided groundExists heard : Bool) : Bool :=
  !(revocationDecided && groundExists && heard)

/-- Source: DLR 18/2020/A [corpo] art. 5 (vigor 2022-08-27). Cumulative conditions for the title: holder of a family farm (art. 3 b) seated in the Region with parcels in iSIP; age ≥ 18; taxable income ≤ 34 × regional RMMG; POSEI-Açores support in the previous year ≤ 10 000 €; unpaid family labour ≥ 50 % of the estimated labour; fiscal domicile in the Region. Labour figures in a common unit. -/
def statuteEligible (age : Nat) (taxableIncome rmmg poseiPrevYear : Cents)
    (familyLabour totalLabour : Nat) (farmInRegionISIP : Bool)
    (unpaidFamilyLabour estimatedLabour : Nat) (fiscalDomicileInRegion : Bool) : Bool :=
  decide (18 ≤ age) && decide (taxableIncome ≤ 34 * rmmg) && decide (poseiPrevYear ≤ 1000000) &&
    familyFarm familyLabour totalLabour && farmInRegionISIP &&
    decide (estimatedLabour ≤ 2 * unpaidFamilyLabour) && fiscalDomicileInRegion

/-- Source: DLR 18/2020/A [corpo] art. 7 n.º 1 b) (vigor 2022-08-27). The holder reports any change of the attribution conditions within 10 business days. -/
def changeReportedInTime (isBD : Date → Bool) (change report : Date) : Bool := withinBD isBD change report 10

/-- At exactly half family labour (and the estimate equal to the actual labour), art. 5 e) is met but the farm is
not a family farm under art. 3 b). -/
theorem exactly_half_meets_e_not_b (n : Nat) :
    decide (2 * n ≤ 2 * n) = true ∧ familyFarm n (2 * n) = false := by
  simp [familyFarm]

/-- Ground c) of art. 4-D cannot be used on any day up to six months after expiry. -/
theorem no_c_revocation_within_six_months (expiry today : Date) (r : Option Date)
    (h : today ≤ addMonths expiry 6) : notRenewedInSixMonths expiry r today = false := by
  simp only [notRenewedInSixMonths]
  have hk : today.key ≤ (addMonths expiry 6).key := h
  have : ¬ (addMonths expiry 6 < today) := fun h2 => by
    have : (addMonths expiry 6).key < today.key := h2
    omega
  simp [this]

/-! ## DLR 1/2023/M — mortgage-interest support (Madeira) -/

/-- Source: DLR 1/2023/M [corpo] art. 5 m) (vigor 1900-01-01). Reference date: 31 July 2022. -/
def referenceDate : Date := ⟨2022, 7, 31⟩

/-- Source: DLR 1/2023/M [corpo] art. 4 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Support is granted only once the applicant proves a
renegotiation diligence with the credit institution in the six months before the application. -/
def renegotiatedInTime (diligence application : Date) : Bool :=
  decide (mesesAntes application 6 ≤ diligence) && decide (diligence ≤ application)

/-- Application of 31 August: a diligence of 28 February counts, and one of the 27th does not. -/
example :
    renegotiatedInTime ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = true ∧
    renegotiatedInTime ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = false := by decide

inductive HhKin
  | spouse
  | unionOfFact (years : Nat)
  | relative (degree : Nat)
  | adoptedOrWardOrEntrusted
  deriving DecidableEq, Repr

/-- Source: DLR 1/2023/M [corpo] art. 5 a) (vigor 1900-01-01). Household member besides the applicant, living in common economy: spouse or partner in union of fact for more than two years; relatives and in-laws, direct or collateral, up to the 3rd degree; adopted, wards and entrusted children. -/
def hhMember (k : HhKin) (commonEconomy : Bool) : Bool :=
  commonEconomy && match k with
    | .spouse => true
    | .unionOfFact y => decide (2 < y)
    | .relative d => decide (1 ≤ d ∧ d ≤ 3)
    | .adoptedOrWardOrEntrusted => true

/-- Source: DLR 1/2023/M [corpo] art. 5 c) (vigor 1900-01-01). Dependant: unemancipated minor in the applicant's charge; adult up to 25 studying in an official establishment; or incapacity ≥ 60 %. -/
def dependant (isMinor emancipated : Bool) (age : Nat) (studyingOfficial : Bool) (incapacity : Rate) : Bool :=
  (isMinor && !emancipated) || (!isMinor && decide (age ≤ 25) && studyingOfficial) || decide (60000 ≤ incapacity)

/-- Source: DLR 1/2023/M [corpo] art. 5 q) (vigor 1900-01-01). Effort rate above `threshold`: instalment / (corrected annual income / 12) > threshold, cross-multiplied. -/
def teAbove (instalment correctedAnnual : Cents) (threshold : Rate) : Bool :=
  decide (threshold * correctedAnnual < 12 * instalment * 100000)

/-- Source: DLR 1/2023/M [corpo] art. 5 q) (vigor 1900-01-01). Effort rate below `threshold`, cross-multiplied. -/
def teBelow (instalment correctedAnnual : Cents) (threshold : Rate) : Bool :=
  decide (12 * instalment * 100000 < threshold * correctedAnnual)

/-- Source: DLR 1/2023/M [corpo] art. 5 n) (vigor 1900-01-01). Convergence factor: 0,5 percentage point added per year, up to 2 % (milli-percent). -/
def convergenceFactor (years : Nat) : Rate := min (500 * (years : Int)) 2000

/-- Source: DLR 1/2023/M [corpo] art. 5 o) (vigor 1900-01-01). Convergence rate: the Euribor in force on the reference date plus the convergence factor. -/
def convergenceRate (euriborAtRef : Rate) (years : Nat) : Rate := euriborAtRef + convergenceFactor years

/-- Source: DLR 1/2023/M [corpo] art. 6 (vigor 1900-01-01). Beneficiaries: resident in Madeira; mortgage credit contracted by 31 July 2022 with contracted capital up to 240 000 €; lacking the means to face the increase; application formalised with IHM. -/
def beneficiaryEligible (resident : Bool) (creditDate : Date) (capital : Cents) (lacksMeans applied : Bool) : Bool :=
  resident && decide (creditDate ≤ referenceDate) && decide (capital ≤ 24000000) && lacksMeans && applied

/-- Source: DLR 1/2023/M [corpo] art. 7 n.os 1 and 2 (vigor 2024-01-30). Maximum monthly support: 200 € and no more than the increase of the instalment since the reference date. -/
def supportCap (instalmentNow instalmentRef : Cents) : Cents :=
  min 20000 (max 0 (instalmentNow - instalmentRef))

/-- Source: DLR 1/2023/M [corpo] art. 7 n.os 1, 2, 4 and 7 (vigor 2024-01-30). Support `s` may be granted: within the cap, at least 25 €, and the effort rate after the support (instalment net of `s`) not above `teMaxAfter` (45 % unless updated by portaria). -/
def supportGrantable (teMaxAfter : Rate) (instalmentNow instalmentRef correctedAnnual s : Cents) : Bool :=
  decide (s ≤ supportCap instalmentNow instalmentRef) && decide (2500 ≤ s) &&
    !teAbove (instalmentNow - s) correctedAnnual teMaxAfter

/-- Statutory default of art. 7 n.º 4 a). -/
def teMaxAfterDefault : Rate := 45000

/-- Source: DLR 1/2023/M [corpo] art. 7 n.os 3 and 5 (vigor 2024-01-30). Support continues while the convergence rate is below the Euribor in force, the property has not been transferred and it is still the permanent home. -/
def supportContinues (convRate euriborNow : Rate) (transferred permanentHome : Bool) : Bool :=
  decide (convRate < euriborNow) && !transferred && permanentHome

/-- Source: DLR 1/2023/M [corpo] art. 7 n.º 6 (vigor 2024-01-30). Cumulation with national support: the amounts received are deducted so that total support never exceeds the charges. -/
def payableAfterCumulation (s otherSupport charges : Cents) : Cents :=
  max 0 (min s (charges - otherSupport))

/-- Source: DLR 1/2023/M [corpo] art. 8 n.os 5 and 6 (vigor 2024-01-30). Exclusion: income outside the portaria band, other property fit for permanent housing, TE before support below `teMinBefore` (25 % unless updated), or no renegotiation diligence in the six months before the application. -/
def applicationExcluded (teMinBefore : Rate) (incomeLo incomeHi annualIncome : Cents) (otherProperty : Bool)
    (instalment correctedAnnual : Cents) (diligence : Option Date) (application : Date) : Bool :=
  decide (annualIncome < incomeLo) || decide (incomeHi < annualIncome) || otherProperty ||
    teBelow instalment correctedAnnual teMinBefore ||
    !(match diligence with | some d => renegotiatedInTime d application | none => false)

/-- Statutory default of art. 8 n.º 5 c). -/
def teMinBeforeDefault : Rate := 25000

/-- Source: DLR 1/2023/M [corpo] art. 9 n.º 1 c) (vigor 1900-01-01). Ranking criterion c): the spread was reduced by at least 10 % in the renegotiation (relative reduction). -/
def spreadReducedTenPct (oldSpread newSpread : Rate) : Bool := decide (oldSpread ≤ 10 * (oldSpread - newSpread))

/-- Breaches listed in art. 11 n.º 2. -/
inductive Breach | falseStatements | notPermanentResidence | missingDocuments | other
  deriving DecidableEq, Repr

/-- Source: DLR 1/2023/M [corpo] art. 11 n.os 1 and 4 (vigor 1900-01-01). After prior hearing, a breach ends the support at once and bars the beneficiary from regional housing programmes for two years. -/
def barredFromHousing (heard : Bool) (decision t : Date) : Bool :=
  heard && decide (decision ≤ t) && decide (t < addMonths decision 24)

/-- Source: DLR 1/2023/M [corpo] art. 11 n.os 3 and 4 (vigor 1900-01-01). For breaches a) and b), after prior hearing, the beneficiary owes IHM everything received plus moratory interest until payment. -/
def refundOwed (heard : Bool) (b : Breach) (received interest : Cents) : Cents :=
  if heard && (b = .falseStatements || b = .notPermanentResidence) then received + interest else 0

theorem renegotiation_rules_agree (d a : Date) (teMin lo hi inc inst corr : Cents) :
    (applicationExcluded teMin lo hi inc false inst corr (some d) a = false) →
    renegotiatedInTime d a = true := by
  simp only [applicationExcluded]
  cases renegotiatedInTime d a <;> simp

/-- An instalment increase of less than 25 € can never be supported, whatever the effort rate. -/
theorem small_increase_no_support (teMax : Rate) (now ref corr s : Cents) (h : now - ref < 2500) :
    supportGrantable teMax now ref corr s = false := by
  simp only [supportGrantable, supportCap]
  unfold Cents at *
  have hc : min 20000 (max 0 (now - ref)) < 2500 := by
    rw [Int.min_def, Int.max_def]; split <;> split <;> omega
  by_cases h2 : 2500 ≤ s
  · have h3 : ¬ s ≤ min 20000 (max 0 (now - ref)) := by omega
    simp [h3]
  · simp [h2]

theorem convergence_factor_saturates (y : Nat) (h : 4 ≤ y) : convergenceFactor y = 2000 := by
  simp only [convergenceFactor]
  unfold Rate
  rw [Int.min_def]; split <;> omega

/-! ## DL 165/1986 — Madeira free zone -/

inductive ZfmTax
  | sisa | successionGift          -- a) on acquisitions of immovables for installation
  | capitalGains                   -- b)
  | predial | industrial | complementar  -- c) on income from the free-zone activity
  | localTaxes                     -- d)
  | extraordinaryProfits           -- e)
  deriving DecidableEq, Repr

/-- Source: DL 165/1986 [corpo] art. 7 (vigor 1900-01-01). Exemptions of free-zone firms: a) sisa and succession/gift tax on immovables for their installation; b) capital-gains tax on the listed transfers; c) contribuição predial, industrial and imposto complementar on free-zone income until 31 December 2011; d) local taxes and fees; e) extraordinary taxes on profits and expenses. `qualifies` is the letter's own object condition. -/
def zfmExempt (installedInZfm : Bool) (tax : ZfmTax) (qualifies : Bool) (t : Date) : Bool :=
  installedInZfm && qualifies && match tax with
    | .predial | .industrial | .complementar => decide (t ≤ ⟨2011, 12, 31⟩)
    | _ => true

theorem zfm_c_expired (q : Bool) (t : Date) (h : (⟨2011, 12, 31⟩ : Date) < t) :
    zfmExempt true .predial q t = false ∧ zfmExempt true .industrial q t = false ∧
      zfmExempt true .complementar q t = false := by
  have hk : (⟨2011, 12, 31⟩ : Date).key < t.key := h
  have : ¬ (t ≤ ⟨2011, 12, 31⟩) := fun h2 => by
    have : t.key ≤ (⟨2011, 12, 31⟩ : Date).key := h2
    omega
  simp [zfmExempt, this]

/-- Source: DL 165/1986 [corpo] art. 9 (vigor 1900-01-01). No employer social-security deductions on the pay of workers admitted to free-zone firms under 22 as trainees or apprentices, until they reach 22. -/
def zfmEmployerSSExempt (ageAtAdmission ageNow : Nat) (traineeOrApprentice : Bool) : Bool :=
  decide (ageAtAdmission < 22) && traineeOrApprentice && decide (ageNow < 22)

/-! ## DL 408/1989 — higher-education and research pay -/

/-- Source: DL 408/1989 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Monthly base pay for an index, ×100: index × the index-100 value fixed by portaria (exact; divide by 100 for the pay). -/
def payTimes100 (index : Nat) (index100Value : Cents) : Int := index * index100Value

/-- Source: DL 408/1989 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Rector: index 355; vice-rector: index 340. -/
def rectorIndex : Nat := 355
/-- Source: DL 408/1989 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Vice-rector index. -/
def viceRectorIndex : Nat := 340

/-- Source: DL 408/1989 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Full-time pay is two thirds of exclusive-dedication pay for the same category (checked exactly). -/
def fullTimePayOk (exclusive fullTime : Cents) : Bool := decide (3 * fullTime = 2 * exclusive)

/-- First escalão (index from `i`, pay) whose pay is strictly above `x`. -/
def firstAbove : List Int → Int → Nat → Option (Nat × Int)
  | [], _, _ => none
  | p :: ps, x, i => if x < p then some (i, p) else firstAbove ps x (i + 1)

theorem firstAbove_gt : ∀ (l : List Int) (x : Int) (i j : Nat) (p : Int),
    firstAbove l x i = some (j, p) → x < p
  | [], _, _, _, _, h => by simp [firstAbove] at h
  | q :: qs, x, i, j, p, h => by
    simp only [firstAbove] at h
    split at h
    · simp at h; omega
    · exact firstAbove_gt qs x (i + 1) j p h

/-- Source: DL 408/1989 [decreto] art. 3 (vigor 1900-01-01). Promotion: to escalão 1 of the new category (pay list `scale`, escalão k at position k-1); if already paid at least escalão 1, to the escalão with the closest higher pay, or to the following escalão when progression in the old category would pay more than that one. Returns the escalão number. -/
def promotionEscalao (scale : List Int) (current progressionPay : Int) : Option Nat :=
  match scale with
  | [] => none
  | e1 :: _ =>
    if current < e1 then some 1 else
    match firstAbove scale current 0 with
    | none => none
    | some (j, p) => if p < progressionPay ∧ j + 1 < scale.length then some (j + 2) else some (j + 1)

/-- In the closest-higher case of art. 3 b) the escalão found pays strictly more than the current pay. -/
theorem promotion_closest_pays_more (scale : List Int) (x : Int) (j : Nat) (p : Int)
    (h : firstAbove scale x 0 = some (j, p)) : x < p := firstAbove_gt scale x 0 j p h

/-- Source: DL 408/1989 [decreto] art. 4 (vigor 1900-01-01). Progression by change of escalão after three years in the previous escalão, two years for trainee assistants and trainee researchers. -/
def mayProgress (monthsInEscalao : Nat) (traineeAssistantOrResearcher : Bool) : Bool :=
  decide ((if traineeAssistantOrResearcher then 24 else 36) ≤ monthsInEscalao)

/-- Outcome of a transition rule of art. 5. -/
inductive Transition
  | escalao (n : Nat)
  | nextHigherPay   -- escalão with the pay immediately above (n.os 1, 5, 8)
  | unaddressed
  deriving DecidableEq, Repr

/-- Source: DL 408/1989 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Full professors: escalão 1 with up to three special diuturnidades, escalão 2 with four. -/
def catedraticoTransition (d : Nat) : Transition :=
  if d ≤ 3 then .escalao 1 else if d = 4 then .escalao 2 else .unaddressed

/-- Source: DL 408/1989 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Associate professors (with or without agregação) and agregado assistant professors: escalão 1, 2 or 3 with up to two, three or four special diuturnidades. -/
def associadoTransition (d : Nat) : Transition :=
  if d ≤ 2 then .escalao 1 else if d = 3 then .escalao 2 else if d = 4 then .escalao 3 else .unaddressed

/-- Source: DL 408/1989 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Assistant professors: one to four special diuturnidades give escalão 1 to 4. -/
def auxiliarTransition (d : Nat) : Transition :=
  if 1 ≤ d ∧ d ≤ 4 then .escalao d else .unaddressed

/-- Source: DL 408/1989 [decreto] art. 5 n.os 5 and 6 (vigor 1900-01-01). Trainee assistants: under two years in that situation, escalão with the pay immediately above; over two years, escalão 2. -/
def traineeAssistantTransition (traineeSince transition : Date) : Transition :=
  if transition < addMonths traineeSince 24 then .nextHigherPay
  else if addMonths traineeSince 24 < transition then .escalao 2
  else .unaddressed

/-- A trainee since 10 January 2024: escalão 2 for a transition on 11 January 2026. -/
example : [9, 10, 11].map (fun d => traineeAssistantTransition ⟨2024, 1, 10⟩ ⟨2026, 1, d⟩) =
    [.nextHigherPay, .unaddressed, .escalao 2] := by decide

/-- Source: DL 408/1989 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Specialists and researchers of art. 29 of DL 68/88: general-scale index 560 in exclusivity, otherwise 405. -/
def specialistIndex (exclusive : Bool) : Nat := if exclusive then 560 else 405

/-- Source: DL 408/1989 [decreto] art. 5 n.º 9 (vigor 1900-01-01). Transition pay, ×100: pay due on 30 September 1989 updated by 12 % plus accessory pay that is not a supplement. -/
def transitionPayTimes100 (paySep89 accessoryNonSupplement : Cents) : Int :=
  112 * paySep89 + 100 * accessoryNonSupplement

/-- Source: DL 408/1989 [decreto] art. 5 n.º 10 (vigor 1900-01-01). Trainee assistants and 1st-triennium assistants whose updated pay exceeds the last escalão go to the last escalão, keeping the updated pay; returns (to last escalão, pay kept ×100). -/
def capAtLastEscalao (updatedTimes100 lastEscalaoPay : Int) : Bool × Int :=
  if 100 * lastEscalaoPay < updatedTimes100 then (true, updatedTimes100) else (false, 100 * lastEscalaoPay)

theorem trainee_exactly_two_years_unaddressed (since : Date) :
    traineeAssistantTransition since (addMonths since 24) = .unaddressed := by
  have irr : ¬ addMonths since 24 < addMonths since 24 := Nat.lt_irrefl _
  simp [traineeAssistantTransition, irr]

/-- If agregado and non-agregado assistant professors share the category, 2 or 3 diuturnidades place the agregado one
escalão lower. -/
theorem auxiliar_agregado_below_auxiliar :
    associadoTransition 2 = .escalao 1 ∧ auxiliarTransition 2 = .escalao 2 ∧
    associadoTransition 3 = .escalao 2 ∧ auxiliarTransition 3 = .escalao 3 := by decide

/-- Source: DL 408/1989 [decreto] art. 6 n.os 1 and 2 (vigor 1900-01-01). Effects from 1 October 1989; first-year pay of the portaria applies from 1 October 1989 to 31 December 1990. -/
def firstYearPayApplies (t : Date) : Bool := decide ((⟨1989, 10, 1⟩ : Date) ≤ t) && decide (t ≤ ⟨1990, 12, 31⟩)

inductive Escalao0Group | politecnicoAssistente1Trienio | investigacao | others
  deriving DecidableEq, Repr

/-- Source: DL 408/1989 [decreto] art. 6 n.os 3 and 4 (vigor 1900-01-01). Extinction of escalão 0: 31 August 1990 (polytechnic 1st-triennium assistants), 31 December 1990 (research career), 31 December 1991 (the other listed categories). -/
def escalao0Extinction : Escalao0Group → Date
  | .politecnicoAssistente1Trienio => ⟨1990, 8, 31⟩
  | .investigacao => ⟨1990, 12, 31⟩
  | .others => ⟨1991, 12, 31⟩

/-! ## DL 268/1994 — condominium -/

/-- Source: DL 268/1994 [corpo] art. 1-A (vigor 2022-04-10). The assembly is held remotely when the administration so determines or a majority of the owners requests it; but not if an owner who justifiably cannot take part remotely told the administration and was not given the means. -/
def remoteAssemblyAllowed (adminDetermines : Bool) (requesting owners : Nat)
    (someUnableNotifiedWithoutMeans : Bool) : Bool :=
  (adminDetermines || decide (owners < 2 * requesting)) && !someUnableNotifiedWithoutMeans

/-- Source: DL 268/1994 [corpo] art. 3 n.º 3 (vigor 2022-04-10). The seller notifies the administrator of the sale by registered mail sent within 15 days, with the new owner's full name and tax number. -/
def saleNotifiedInTime (sale sent : Date) (registeredMail withNameAndNif : Bool) : Bool :=
  registeredMail && withNameAndNif && withinDays sale sent 15

/-- Source: DL 268/1994 [corpo] art. 3 n.º 4 (vigor 2022-04-10). Without that notice the seller bears the costs of identifying the new owner and the charges of late payment of the contributions falling due after the sale. -/
def sellerLiability (notifiedInTime : Bool) (identificationCosts lateChargesAfterSale : Cents) : Cents :=
  if notifiedInTime then 0 else identificationCosts + lateChargesAfterSale

end Law.Acts.Varios.P1947
