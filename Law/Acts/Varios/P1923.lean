import Law.Common

/-!
# Varios batch 1923 — Lei 17/2003, Lei 36/2015, Lei 105/2019, Lei 19/2022, Lei 25-A/2025

## Articles formalized (all 24 in the batch)
* Lei 17/2003 (citizens' legislative initiative) [corpo] arts. 8, 9, 11, 12, 13: admission grounds and the 30
  working-day cure period, 30-day committee report with suspensions, 30-day specialty vote, 15-day final vote,
  lapse at the end of the legislature and the one-year renewal window, no renewal in the same session after rejection.
* Lei 36/2015 (EU supervision measures) [decreto] arts. 3, 16, 18, 20, 22, 24, 26: listed offences without double
  criminality (≥ 3 years), withdrawal of the certificate (10 days), recognition deadline (20 + 20 working days,
  30–60 day postponement), refusal grounds and prior consultation, prolongation / reexamination (30–60 days,
  renewable once), follow-up decision (30–60 days), entry into force 90 days after publication.
* Lei 105/2019 [anexo] arts. 1, 2, 4, 9, 10, 12, 15: scope (24-hour connection rule), eligible cost (ticket-issue
  fee capped at 30 €), beneficiary categories (6 months' residence, 185-day habitual residence), the subsidy
  (eligible cost minus the 86 / 65 / 119 / 89 € caps, zero at or below the cap), one-year use obligation,
  quarterly reporting (30 days), 24-hour notice of fare changes, annual review timing.
* Lei 19/2022 [corpo] arts. 3, 5, 6: 2023 rent coefficients (IRS 0,90 and table, IRC 0,87), 2023 pension update
  bands (4,43 / 4,07 / 3,53 %), PPR/PPE rescue rules for 2023–2024.
* Lei 25-A/2025 [decreto] arts. 5, 8: composition of the parish extinction committee, 2025 deadlines.

## Modelling choices and readings
* Money in cents, rates in milli-percent, coefficients in thousandths. Percent updates are kept exact
  (units of 10⁻⁵ cent); no rounding is stated.
* Day counts that the text measures in "dias úteis" are taken as already-counted working days (input);
  calendar-day periods are counted with `Date.addDays` or as plain day counts.
* Judgment calls ("prazo razoável", "circunstâncias excecionais", matter outside the legal object, ne bis in idem,
  immunity …) are Bool inputs. Cross-referenced requirements (Lei 17/2003 arts. 4, 6; Lei 36/2015 arts. 4, 12, 13;
  CIRS / CIRC rates; Lei 25-A/2025 art. 2, 7) are Bool inputs: no fact about them is stated here.
* Lei 36/2015 art. 3: "duração máxima não inferior a três anos" = maximum ≥ 36 months.
* Lei 17/2003 art. 9: the 30-day period is extended day for day by the suspension periods of n.º 5 (input days).
* Lei 105/2019 art. 4: subsidy = eligible cost − cap when the cost exceeds the cap (n.º 1 "sem limite máximo",
  n.º 5 nothing at or below the cap). Art. 1 n.º 4 read as: the n.º 2 / n.º 3 extensions require all legs within 24 h.
* Lei 19/2022 art. 3 n.º 2: a special rate absent from the table (e.g. 25 %) gets no coefficient (`none`).
* Lei 19/2022 art. 5: pensions above 12 IAS are outside the article (no update by it).
* Lei 25-A/2025 art. 5 n.º 3: committee = president + one per represented list + 4 or 5 citizens; size must be odd.

## Notes (not findings)
* Lei 19/2022 art. 5 applies one rate to the whole pension (not marginal), so the update reverses rankings just
  above 2 IAS and 6 IAS (`pension_rank_reversal_2ias`, `pension_rank_reversal_6ias`) whenever IAS ≥ 1,45 € /
  ≥ 0,32 € resp., and just above 12 IAS a pension gets nothing (`pension_cliff_12ias`, IAS ≥ 0,03 €). Tiered whole-amount
  updates are the usual design; recorded as a property, not a finding.
* Lei 17/2003 art. 13: because the initiative lapses at the end of the legislature and renewal is only possible in
  the next one within one year of entry, an initiative entered more than a year before the legislature ends can
  never be renewed (`renewal_impossible_if_entered_early`). Consistent with the text; noted.
* Lei 25-A/2025 art. 5: for every number of represented lists exactly one of 4 / 5 citizens gives an odd committee
  (`committee_citizens_unique`), so n.º 3 is always satisfiable. Art. 5 n.º 6 (31 May) precedes art. 8 (15 / 30
  June) (`extinction_timeline_ordered`).
* Lei 19/2022 art. 3: the effective rate after the coefficient is strictly increasing in the nominal rate across the
  table, and the relief lies between 2,53 and 3,00 percentage points (`rent_effective_rate_increasing`,
  `rent_relief_band`).
* Lei 105/2019 is a Lei whose annex says "o presente decreto-lei" (art. 1 n.º 1, art. 2 proémio); art. 15 n.º 1 refers
  to "n.os 2 a 4 do artigo 4.º" although only n.º 2 sets a value. Drafting slips, no effect.
* Lei 36/2015 art. 16 n.º 3 says "A decisão pode ainda ser retirada" (n.os 1–2 speak of the certidão); read as the
  certificate, and n.º 3 is not limited to supervision not yet begun (literal reading).
* Lei 19/2022 art. 3 (rents "devidas e pagas em 2023") and art. 6 (until 31-12-2024) are time-limited; encoded with
  their date conditions rather than triaged.

## Findings
None.

## Left out
Purely organisational paragraphs (publication, hearing duties, portarias, supervision by BdP/ASF, transmission to the
competent authority), and the content of the provisions cross-referenced.
-/

namespace Law.Acts.Varios.P1923
open Law

/-! ## Lei 17/2003 — citizens' legislative initiative -/

/-- Inputs for admission (judgment / cross-referenced facts as Bools). -/
structure Initiative where
  outsideLegalObject : Bool   -- n.º 1 a)
  breachesArt4Limits : Bool   -- n.º 1 b)
  failsArt6Requirements : Bool -- n.º 1 c)
  deriving Repr

/-- Source: Lei 17/2003 [corpo] art. 8 n.º 1 (vigor 1900-01-01). The President admits unless a), b) or c) holds. -/
def admitted (i : Initiative) : Bool :=
  !(i.outsideLegalObject || i.breachesArt4Limits || i.failsArt6Requirements)

/-- Source: Lei 17/2003 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Only in case c) is refusal preceded by notice
    with up to 30 working days to cure; `cured`/`workingDaysUsed` describe the response. Result: admitted after cure. -/
def admittedAfterCure (i : Initiative) (cured : Bool) (workingDaysUsed : Nat) : Bool :=
  if !i.outsideLegalObject && !i.breachesArt4Limits && i.failsArt6Requirements then
    cured && workingDaysUsed ≤ 30
  else admitted i

/-- Source: Lei 17/2003 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Prior notice is due only in case c). -/
def noticeBeforeRefusal (i : Initiative) : Bool := i.failsArt6Requirements

theorem cure_does_not_rescue_a_or_b (i : Initiative) (c : Bool) (n : Nat)
    (h : i.outsideLegalObject = true ∨ i.breachesArt4Limits = true) : admittedAfterCure i c n = false := by
  cases i with
  | mk a b c' => cases a <;> cases b <;> cases c' <;> simp_all [admittedAfterCure, admitted]

/-- Source: Lei 17/2003 [corpo] art. 9 n.º 1 (vigor 1900-01-01). 30-day report period, extended by the
    suspensions of n.º 5 (mandatory consultation, public discussion, art. 6 n.º 3 diligence asked by the committee). -/
def reportDeadline (remitted : Date) (consultDays publicDiscDays diligenceDays : Nat) : Date :=
  remitted.addDays (30 + consultDays + publicDiscDays + diligenceDays)

/-- Source: Lei 17/2003 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Hearing of the citizens' committee is mandatory;
    n.º 2 consultation when legally required. The report procedure is regular only if both hold. -/
def committeeProcedureRegular (heardCitizens consultRequired consultDone : Bool) : Bool :=
  heardCitizens && (!consultRequired || consultDone)

theorem reportDeadline_unsuspended :
    reportDeadline ⟨2024, 3, 1⟩ 0 0 0 = ⟨2024, 3, 31⟩ := by decide

/-- Source: Lei 17/2003 [corpo] art. 11 n.º 3 (vigor 1900-01-01). Specialty vote: after hearing the citizens'
    committee, within at most 30 days (of the remission, n.º 1). -/
def specialtyVoteTimely (daysSinceRemission : Nat) (heardCitizens : Bool) : Bool :=
  heardCitizens && daysSinceRemission ≤ 30

/-- Source: Lei 17/2003 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Final global vote within 15 days of the end of the
    specialty stage; n.º 2 the citizens' committee is notified of the plenary date. -/
def finalVoteTimely (daysSinceSpecialtyEnd : Nat) (committeeNotified : Bool) : Bool :=
  committeeNotified && daysSinceSpecialtyEnd ≤ 15

/-- Source: Lei 17/2003 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Renewal of a non-voted initiative: request in
    the following legislature, at most one year after the initiative's entry. Dates as day numbers. -/
def renewable (entryDay requestDay legislatureEndDay : Nat) (voted : Bool) : Bool :=
  !voted && legislatureEndDay < requestDay && requestDay ≤ entryDay + 365

/-- Source: Lei 17/2003 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The initiative lapses at the end of the legislature. -/
def lapsed (today legislatureEndDay : Nat) : Bool := legislatureEndDay < today

/-- Source: Lei 17/2003 [corpo] art. 13 n.º 3 (vigor 1900-01-01). A definitively rejected initiative cannot be
    renewed in the same legislative session. -/
def renewalAfterRejectionAllowed (rejectionSession requestSession : Nat) : Bool :=
  rejectionSession != requestSession

theorem renewal_impossible_if_entered_early (e r l : Nat) (v : Bool) (h : e + 365 ≤ l) :
    renewable e r l v = false := by
  unfold renewable; cases v <;> simp; omega

/-! ## Lei 36/2015 — supervision measures (European framework) -/

/-- The 32 offence categories of art. 3 n.º 1 a)–ff). -/
inductive ListedOffence
  | orgCrime | terrorism | humanTrafficking | childSexExploitation | drugs | arms | corruption | fraud
  | moneyLaundering | counterfeitCurrency | cybercrime | environment | illegalEntry | homicideGBH | organs
  | kidnapping | racism | armedRobbery | culturalGoods | swindling | extortion | counterfeiting | adminDocs
  | paymentMeans | hormones | nuclear | vehicles | rape | arson | icc | hijacking | sabotage
  deriving DecidableEq, Repr

/-- Source: Lei 36/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). No double-criminality check for a listed
    offence punishable in the issuing State with a maximum of at least three years (36 months). -/
def noDoubleCriminality (listed : Option ListedOffence) (maxMonthsIssuing : Nat) : Bool :=
  listed.isSome && 36 ≤ maxMonthsIssuing

/-- Source: Lei 36/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Otherwise recognition requires that the facts
    also be an offence under Portuguese law. -/
def doubleCriminalityMet (listed : Option ListedOffence) (maxMonthsIssuing : Nat) (offenceInPT : Bool) : Bool :=
  noDoubleCriminality listed maxMonthsIssuing || offenceInPT

/-- Grounds of art. 20 n.º 1 (judgment / cross-referenced facts as inputs). -/
structure RefusalFacts where
  certIncompleteUncorrected : Bool  -- a) not corrected in the period fixed
  correctionPeriod : Nat            -- a) days fixed by the authority (30–60)
  art12CriteriaUnmet : Bool         -- b)
  neBisInIdem : Bool                -- c)
  offenceInPT : Bool                -- d)
  prescribedWithPTJurisdiction : Bool -- e)
  immunity : Bool                   -- f)
  underAge : Bool                   -- g)
  mustRefuseSurrender : Bool        -- h)
  onlyTaxDifference : Bool          -- n.º 2: sole objection is a different tax / customs / exchange regime

/-- Source: Lei 36/2015 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Refusal of recognition is permitted if some
    ground a)–h) holds; d) only in the case of art. 3 n.º 2; a) only with a 30–60 day correction period;
    n.º 2: a mere tax-regime difference is never a ground. -/
def mayRefuse (f : RefusalFacts) (listed : Option ListedOffence) (maxMonths : Nat) : Bool :=
  !f.onlyTaxDifference &&
  ((f.certIncompleteUncorrected && 30 ≤ f.correctionPeriod && f.correctionPeriod ≤ 60)
   || f.art12CriteriaUnmet || f.neBisInIdem
   || (!noDoubleCriminality listed maxMonths && !f.offenceInPT)
   || f.prescribedWithPTJurisdiction || f.immunity || f.underAge || f.mustRefuseSurrender)

/-- Source: Lei 36/2015 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Before refusing on a), b) or c) the issuing
    authority must be consulted. -/
def mustConsultBeforeRefusal (f : RefusalFacts) : Bool :=
  f.certIncompleteUncorrected || f.art12CriteriaUnmet || f.neBisInIdem

/-- Source: Lei 36/2015 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Under ground h), if the issuing State does not
    withdraw, Portugal may still recognise (n.º 4 information given). -/
def mayRecogniseDespiteH (informedIssuing issuingWithdrew : Bool) : Bool :=
  informedIssuing && !issuingWithdrew

theorem listed_offence_excludes_ground_d (f : RefusalFacts) (o : ListedOffence) (m : Nat) (hm : 36 ≤ m)
    (ha : f.certIncompleteUncorrected = false) (hb : f.art12CriteriaUnmet = false) (hc : f.neBisInIdem = false)
    (he : f.prescribedWithPTJurisdiction = false) (hf : f.immunity = false) (hg : f.underAge = false)
    (hh : f.mustRefuseSurrender = false) : mayRefuse f (some o) m = false := by
  have : noDoubleCriminality (some o) m = true := by simp [noDoubleCriminality]; omega
  simp [mayRefuse, ha, hb, hc, he, hf, hg, hh, this]

/-- Source: Lei 36/2015 [decreto] art. 16 n.º 1 (vigor 1900-01-01). The certificate may be withdrawn, before
    supervision starts, after information on a maximum supervision period (a) or an adaptation (b); n.º 3 also
    when the executing State reports ground art. 20 n.º 1 h). -/
def mayWithdrawCertificate (supervisionStarted infoMaxPeriod infoAdaptation groundH : Bool) : Bool :=
  (!supervisionStarted && (infoMaxPeriod || infoAdaptation)) || groundH

/-- Source: Lei 36/2015 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Withdrawal communicated within 10 days. -/
def withdrawalCommunicatedInTime (days : Nat) : Bool := days ≤ 10

/-- Source: Lei 36/2015 [decreto] art. 18 n.º 1 (vigor 1900-01-01). Recognition within 20 working days of receipt;
    n.º 2 extended by 20 working days if an appeal is lodged in the issuing State. -/
def recognitionDeadlineWorkingDays (appealInIssuing : Bool) : Nat :=
  20 + (if appealInIssuing then 20 else 0)

/-- Source: Lei 36/2015 [decreto] art. 18 n.º 4 (vigor 1900-01-01). Decision may be postponed 30–60 days for an
    incomplete or non-matching certificate to be corrected. -/
def validPostponement (certDefective : Bool) (days : Nat) : Bool :=
  certDefective && 30 ≤ days && days ≤ 60

/-- Source: Lei 36/2015 [decreto] art. 18 n.º 3 (vigor 1900-01-01). A recognition decision is on time if within
    the n.º 1–2 deadline, or late only in exceptional circumstances with immediate information to the issuing State. -/
def recognitionLawful (appeal : Bool) (workingDaysTaken : Nat) (exceptional informedIssuing : Bool) : Bool :=
  workingDaysTaken ≤ recognitionDeadlineWorkingDays appeal || (exceptional && informedIssuing)

theorem recognition_max_without_exception (a : Bool) : recognitionDeadlineWorkingDays a ≤ 40 := by
  cases a <;> decide

/-- Source: Lei 36/2015 [decreto] art. 22 n.º 4 (vigor 1900-01-01). Reexamination confirmation: reply period of
    30–60 days, renewable once; n.º 5 supervision may cease once the (possibly renewed) period lapses unanswered. -/
def mayCeaseAfterReexamRequest (period : Nat) (renewed : Bool) (daysElapsed : Nat) (answered : Bool) : Bool :=
  30 ≤ period && period ≤ 60 && !answered && (if renewed then 2 * period else period) < daysElapsed

/-- Source: Lei 36/2015 [decreto] art. 22 n.º 3 (vigor 1900-01-01). After due notification of withdrawal of the
    certificate, the measures end. -/
def mustEndMeasures (withdrawalNotified : Bool) : Bool := withdrawalNotified

theorem reexam_cease_after_120 (p : Nat) (r : Bool) (hp1 : 30 ≤ p) (hp2 : p ≤ 60) (d : Nat) (hd : 120 < d) :
    mayCeaseAfterReexamRequest p r d false = true := by
  unfold mayCeaseAfterReexamRequest; cases r <;> simp <;> omega

/-- Source: Lei 36/2015 [decreto] art. 24 n.º 5 (vigor 1900-01-01). After a breach reported (n.º 3) with no
    follow-up decision, a 30–60 day period may be imposed; n.º 6 supervision may cease if it lapses with no decision. -/
def mayCeaseAfterBreach (period daysElapsed : Nat) (decisionTaken : Bool) : Bool :=
  30 ≤ period && period ≤ 60 && !decisionTaken && period < daysElapsed

/-- Source: Lei 36/2015 [decreto] art. 26 (vigor 1900-01-01). Entry into force 90 days after publication
    (DR 2015-05-04). -/
def lei36_2015_publication : Date := ⟨2015, 5, 4⟩
/-- Source: Lei 36/2015 [decreto] art. 26 (vigor 1900-01-01). Entry-into-force date. -/
def lei36_2015_inForce : Date := lei36_2015_publication.addDays 90

theorem lei36_2015_inForce_date : lei36_2015_inForce = ⟨2015, 8, 2⟩ := by decide +kernel

/-! ## Lei 105/2019 — social mobility subsidy (Madeira) -/

/-- Source: Lei 105/2019 [anexo] art. 1 n.º 1 (vigor 1900-01-01). Covered routes; n.º 2 Porto Santo legs and n.º 3
    single-ticket stopovers count only if all legs fall within 24 hours (n.º 4). -/
inductive Route | madeiraMainland | madeiraAzores
  deriving DecidableEq, Repr

/-- Source: Lei 105/2019 [anexo] art. 1 n.º 3 (vigor 1900-01-01). A multi-leg journey on one ticket (or via Porto
    Santo, n.º 2) is covered if destination/stopover is in the Azores or mainland and, n.º 4, within 24 hours. -/
def multiLegCovered (singleTicket destOrStopAzoresOrMainland : Bool) (hoursTotal : Nat) : Bool :=
  singleTicket && destOrStopAzoresOrMainland && hoursTotal ≤ 24

/-- Source: Lei 105/2019 [anexo] art. 2 b) (vigor 1900-01-01). Air eligible cost: fares + airport taxes + mandated
    charges + the ticket-issue fee capped at 30 € (ii); optional services excluded (not passed in). -/
def airEligibleCost (fares airportTaxes mandatedCharges issueFee : Cents) : Cents :=
  fares + airportTaxes + mandatedCharges + min issueFee 3000

/-- Beneficiary categories of art. 2 e)–g). -/
inductive Beneficiary | resident | assimilated | student
  deriving DecidableEq, Repr

/-- Source: Lei 105/2019 [anexo] art. 2 f) (vigor 1900-01-01). Resident: habitual residence and tax domicile in
    Madeira, eligible nationality/status, and at least six months' residence at the date of travel. -/
def isResident (habitualAndTaxDomicile eligibleStatus : Bool) (monthsResident : Nat) : Bool :=
  habitualAndTaxDomicile && eligibleStatus && 6 ≤ monthsResident

/-- Source: Lei 105/2019 [anexo] art. 2 h) (vigor 1900-01-01). Habitual residence: at least 185 days per calendar year. -/
def habitualResidence (daysInYear : Nat) : Bool := 185 ≤ daysInYear

/-- Source: Lei 105/2019 [anexo] art. 2 g) (vigor 1900-01-01). Assimilated residents (regional government, posted
    public workers, workers under a Madeira contract, minors with a resident parent) need no six-month period. -/
def isAssimilated (regionalGov postedPublic madeiraContract minorWithResidentParent : Bool) : Bool :=
  regionalGov || postedPublic || madeiraContract || minorWithResidentParent

/-- Source: Lei 105/2019 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Maximum paid by the beneficiary at purchase. -/
def beneficiaryCap : Route → Beneficiary → Cents
  | .madeiraMainland, .student => 6500
  | .madeiraMainland, _ => 8600
  | .madeiraAzores, .student => 8900
  | .madeiraAzores, _ => 11900

/-- Source: Lei 105/2019 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Subsidy = eligible cost minus the cap, without
    upper limit; n.º 5 none when the cost is at or below the cap. -/
def subsidy (r : Route) (b : Beneficiary) (eligibleCost : Cents) : Cents :=
  if eligibleCost ≤ beneficiaryCap r b then 0 else eligibleCost - beneficiaryCap r b

/-- Source: Lei 105/2019 [anexo] art. 4 n.º 3 (vigor 1900-01-01). Ticket not used within one year: the subsidy
    must be returned to the State. -/
def mustRepay (used : Bool) (daysSincePurchase : Nat) : Bool := !used && 365 < daysSincePurchase

theorem beneficiary_pays_min_cost_cap (r : Route) (b : Beneficiary) (c : Cents) :
    c - subsidy r b c = min c (beneficiaryCap r b) := by
  unfold subsidy; unfold Cents at *; split <;> omega

theorem subsidy_unbounded (r : Route) (b : Beneficiary) (n : Cents) :
    ∃ c, n ≤ subsidy r b c := ⟨n + beneficiaryCap r b + 1, by
      unfold subsidy; unfold Cents at *; cases r <;> cases b <;> simp only [beneficiaryCap] <;> split <;> omega⟩

/-- Source: Lei 105/2019 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Budget execution data communicated to the
    Madeira bodies within 30 days after each quarter. -/
def quarterlyReportDeadline (quarterEnd : Date) : Date := quarterEnd.addDays 30

/-- Source: Lei 105/2019 [anexo] art. 10 (vigor 1900-01-01). The payment provider reports to the IGF within 30 days
    after each quarter. -/
def igfReportTimely (daysAfterQuarter : Nat) : Bool := daysAfterQuarter ≤ 30

/-- Source: Lei 105/2019 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Carriers notify ANAC/AMT of fare changes at
    least 24 hours before they take effect. -/
def fareChangeNoticeTimely (hoursBefore : Nat) : Bool := 24 ≤ hoursBefore

/-- Source: Lei 105/2019 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Evaluation in the first three months of the year,
    the new value applies from April; n.º 4 in the first year an earlier review after six months of force. -/
def reviewTimingOk (evalMonth : Nat) (applyMonth : Nat) : Bool :=
  1 ≤ evalMonth && evalMonth ≤ 3 && evalMonth < applyMonth && applyMonth = 4

theorem quarterlyReport_q1_2024 : quarterlyReportDeadline ⟨2024, 3, 31⟩ = ⟨2024, 4, 30⟩ := by decide

/-! ## Lei 19/2022 -/

/-- Source: Lei 19/2022 [corpo] art. 3 n.º 2 (vigor 2023-10-07). Support coefficient (thousandths) by special
    IRS rate (milli-percent); rates not in the table get none. -/
def rentCoefficientSpecial : Rate → Option Nat
  | 26000 => some 900 | 24000 => some 890 | 23000 => some 890 | 22000 => some 880
  | 21000 => some 870 | 20000 => some 870 | 19000 => some 860 | 18000 => some 850
  | 16000 => some 820 | 15000 => some 810 | 14000 => some 790 | 10000 => some 700
  | 5000 => some 450 | _ => none

/-- Taxation regime of the rent income. -/
inductive RentRegime
  | irsGeneral         -- CIRS art. 68 n.º 1 or art. 72 n.º 2 rates
  | irsSpecial (r : Rate) -- CIRS art. 72 n.os 3–5 rates
  | ircGeneral         -- CIRC art. 87 rates, not simplified regime
  | ircSimplified

/-- Source: Lei 19/2022 [corpo] art. 3 n.º 5 (vigor 2023-10-07). Rents due and paid in 2023, contract in force
    before 2022-01-01 (communicated when applicable), not updated above the legal coefficient; n.º 6 lost on early
    termination imputable to the landlord. -/
def rentEligible (dueYear paidYear : Nat) (contractStart : Date) (communicatedIfRequired updatedAboveCoef
    earlyTerminationByLandlord : Bool) : Bool :=
  dueYear == 2023 && paidYear == 2023 && contractStart < ⟨2022, 1, 1⟩ && communicatedIfRequired
    && !updatedAboveCoef && !earlyTerminationByLandlord

/-- Source: Lei 19/2022 [corpo] art. 3 n.º 1 (vigor 2023-10-07). Coefficient applied after art. 41 CIRS deductions:
    0,90 (IRS general), n.º 2 table, n.º 3 0,87 (IRC), n.º 4 none in the IRC simplified regime. -/
def rentCoefficient : RentRegime → Option Nat
  | .irsGeneral => some 900
  | .irsSpecial r => rentCoefficientSpecial r
  | .ircGeneral => some 870
  | .ircSimplified => none

/-- Source: Lei 19/2022 [corpo] art. 3 n.º 1 (vigor 2023-10-07). Taxable rent (in 10⁻³ cent) after the coefficient. -/
def taxableRent (reg : RentRegime) (eligible : Bool) (netRent : Cents) : Int :=
  match (if eligible then rentCoefficient reg else none) with
  | some k => netRent * k
  | none => netRent * 1000

def rentTable : List (Rate × Nat) :=
  [(26000, 900), (24000, 890), (23000, 890), (22000, 880), (21000, 870), (20000, 870), (19000, 860),
   (18000, 850), (16000, 820), (15000, 810), (14000, 790), (10000, 700), (5000, 450)]

theorem rentTable_matches : rentTable.all (fun p => rentCoefficientSpecial p.1 == some p.2) = true := by decide

/-- Effective rate (rate × coefficient) strictly decreases down the table, i.e. increases with the nominal rate. -/
theorem rent_effective_rate_increasing :
    (rentTable.zip rentTable.tail).all (fun (a, b) => b.1 * b.2 < a.1 * a.2) = true := by decide

/-- Relief rate × (1 − coefficient) lies between 2,53 and 3,00 percentage points for every row. -/
theorem rent_relief_band :
    rentTable.all (fun (r, k) => 2530 * 1000 ≤ r * (1000 - k) && r * (1000 - k) ≤ 3000 * 1000) = true := by decide

/-- Source: Lei 19/2022 [corpo] art. 5 n.º 1 (vigor 1900-01-01). 2023 update rate by IAS band (pensions granted before
    2022-01-01); above 12 IAS the article gives no update (n.º 2 CGA pensions alike). -/
def pensionUpdateRate (p ias : Cents) : Rate :=
  if p ≤ 2 * ias then 4430 else if p ≤ 6 * ias then 4070 else if p ≤ 12 * ias then 3530 else 0

/-- Source: Lei 19/2022 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Updated pension (in 10⁻⁵ cent), effective 2023-01-01. -/
def updatedPensionScaled (p ias : Cents) : Int := p * (100000 + pensionUpdateRate p ias)

theorem pension_rank_reversal_2ias (ias : Cents) (h : 145 ≤ ias) :
    updatedPensionScaled (2 * ias + 1) ias < updatedPensionScaled (2 * ias) ias := by
  unfold updatedPensionScaled pensionUpdateRate; unfold Cents at *
  have h1 : ¬ (2 * ias + 1 ≤ 2 * ias) := by omega
  have h2 : 2 * ias + 1 ≤ 6 * ias := by omega
  have h3 : 2 * ias ≤ 2 * ias := by omega
  simp only [h1, h2, h3, if_true, if_false]
  omega

theorem pension_rank_reversal_6ias (ias : Cents) (h : 32 ≤ ias) :
    updatedPensionScaled (6 * ias + 1) ias < updatedPensionScaled (6 * ias) ias := by
  unfold updatedPensionScaled pensionUpdateRate; unfold Cents at *
  have h1 : ¬ (6 * ias + 1 ≤ 2 * ias) := by omega
  have h2 : ¬ (6 * ias + 1 ≤ 6 * ias) := by omega
  have h3 : 6 * ias + 1 ≤ 12 * ias := by omega
  have h4 : ¬ (6 * ias ≤ 2 * ias) := by omega
  have h5 : 6 * ias ≤ 6 * ias := by omega
  simp only [h1, h2, h3, h4, h5, if_true, if_false]
  omega

theorem pension_cliff_12ias (ias : Cents) (h : 3 ≤ ias) :
    updatedPensionScaled (12 * ias + 1) ias < updatedPensionScaled (12 * ias) ias := by
  unfold updatedPensionScaled pensionUpdateRate; unfold Cents at *
  have h1 : ¬ (12 * ias + 1 ≤ 2 * ias) := by omega
  have h2 : ¬ (12 * ias + 1 ≤ 6 * ias) := by omega
  have h3 : ¬ (12 * ias + 1 ≤ 12 * ias) := by omega
  have h4 : ¬ (12 * ias ≤ 2 * ias) := by omega
  have h5 : ¬ (12 * ias ≤ 6 * ias) := by omega
  have h6 : 12 * ias ≤ 12 * ias := by omega
  simp only [h1, h2, h3, h4, h5, h6, if_true, if_false]
  omega

/-- Purpose of a PPR/PPE/PPR-E reimbursement. -/
inductive RescuePurpose | free | mortgageInstalment | mortgageEarlyRepayment

/-- Source: Lei 19/2022 [corpo] art. 6 n.º 1 (vigor 2024-01-01). Free reimbursement until 2024-12-31 up to one IAS
    per month; n.º 2 mortgage / construction / housing-cooperative instalments in 2023–2024 without penalty or
    five-year minimum; n.º 3 early repayment of those loans up to 24 IAS per year. `alreadyThisMonth` /
    `alreadyThisYear` = amounts already rescued under the same heading. -/
def rescueAllowed (purpose : RescuePurpose) (d : Date) (amount alreadyThisMonth alreadyThisYear ias : Cents) : Bool :=
  match purpose with
  | .free => d ≤ ⟨2024, 12, 31⟩ && alreadyThisMonth + amount ≤ ias
  | .mortgageInstalment => (d.y == 2023 || d.y == 2024)
  | .mortgageEarlyRepayment => (d.y == 2023 || d.y == 2024) && alreadyThisYear + amount ≤ 24 * ias

/-- Source: Lei 19/2022 [corpo] art. 6 n.º 5 (vigor 2024-01-01). Institutions publicise the regime until 2024-12-31. -/
def publicityDutyActive (d : Date) : Bool := d ≤ ⟨2024, 12, 31⟩

theorem rescue_closed_2025 (p : RescuePurpose) (a m y i : Cents) :
    rescueAllowed p ⟨2025, 1, 1⟩ a m y i = false := by
  cases p <;> rfl

/-! ## Lei 25-A/2025 — parish extinction committee -/

/-- Source: Lei 25-A/2025 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Committee: the parish president, one member per
    represented list, 4 or 5 elected citizens; total odd. n.º 4 at least one member registered in each parish to be
    restored (`coveredParishes` = parishes so covered). -/
def committeeValid (lists citizens parishesToRestore coveredParishes : Nat) : Bool :=
  4 ≤ citizens && citizens ≤ 5 && (1 + lists + citizens) % 2 == 1 && parishesToRestore ≤ coveredParishes

/-- Source: Lei 25-A/2025 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Constituted within 30 days of entry into force;
    n.º 6 updated inventory approved by 2025-05-31. -/
def committeeTimely (inForce constituted inventory : Date) : Bool :=
  constituted ≤ inForce.addDays 30 && inventory ≤ ⟨2025, 5, 31⟩

/-- Source: Lei 25-A/2025 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Final maps approved by 2025-06-15; n.º 2 ratified
    by the parish assembly by 2025-06-30. -/
def mapsTimely (approved ratified : Date) : Bool :=
  approved ≤ ⟨2025, 6, 15⟩ && ratified ≤ ⟨2025, 6, 30⟩ && approved ≤ ratified

theorem committee_citizens_unique (lists : Nat) :
    (committeeValid lists 4 0 0 = true ∧ committeeValid lists 5 0 0 = false) ∨
    (committeeValid lists 4 0 0 = false ∧ committeeValid lists 5 0 0 = true) := by
  unfold committeeValid
  rcases Nat.mod_two_eq_zero_or_one lists with h | h
  · left; simp; omega
  · right; simp; omega

theorem extinction_timeline_ordered :
    (⟨2025, 5, 31⟩ : Date) < ⟨2025, 6, 15⟩ ∧ (⟨2025, 6, 15⟩ : Date) < ⟨2025, 6, 30⟩ := by decide

end Law.Acts.Varios.P1923
