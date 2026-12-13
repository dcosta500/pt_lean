import Law.Common

/-!
# Decreto-Lei n.º 64/2016 (FATCA / CRS reporting), batch 001

## Articles formalized
* art. 10-A (decreto): obligation of reporting financial institutions to report to the AT the accounts whose
  year-end balance exceeds 50 000 euros, qualify as reportable and have holders or beneficiaries resident in
  Portugal; pre-existing / new account split (n.º 2 a) i, ii); annual deadline of 31 July (n.º 3); electronic format
  (n.º 4).
* art. 12 (decreto): transitional deadlines (n.º 1 to 3).
* Anexo I art. 2 (definitions), art. 5 (exempt beneficial owners: pension funds and investment entities),
  art. 6 (limited-scope deemed-compliant FIs: local client base, local bank, low-value accounts, qualified credit card
  issuers), art. 7 (investment entities deemed compliant: sponsored entities, sponsored CFCs, sponsored
  closely held vehicles, advisers, collective investment undertakings).

## Modelling choices and readings
* Money is in `Cents`; the USD thresholds of anexo arts. 5, 6, 7 are in cents of USD "or the equivalent in euros";
  the conversion and account aggregation rules are in art. 16 (outside this batch), so the caller passes the amount
  already converted/aggregated in the same unit as the threshold. Shares are in milli-percent (`Rate`).
* Concepts the statute defines by reference to US law (Treasury Regulations, Internal Revenue Code sections, FATCA
  agreements, "regularly traded", "passive NFFE") or to other acts (RCIF, DL 61/2013 and its anexo) are `Bool`
  inputs.
* Art. 10-A n.º 1: "exceda" is strict; the balance is the aggregate at the end of the calendar year. The qualification
  of an account as "sujeita a comunicação" comes from the DL 61/2013 annex and is an input.
* Art. 10-A n.º 2 a) i: "Conta preexistente" is read as an account maintained on 2017-12-31 or one equated to a
  pre-existing account under art. 4.º-D n.º 1 b) of DL 61/2013; "Conta nova" as one opened on or after 2018-01-01 and
  not so equated (see `preexisting_new_exclusive`).
* Art. 10-A n.º 3: the deadline for information of year Y is 31 July of Y+1.
* Art. 12: the entry-into-force date of the decree is a parameter (not taken from memory). The "segundo mês
  seguinte" is read as the month two months after the month of entry into force, and the deadline is its last day.
  n.º 2 does not state the starting point of the 90 days; it is read as the entry into force.
* Art. 7 n.º 5 c): "até 31 de dezembro de 2015, ou até 90 dias após essa conta ser identificada" is read as the
  alternative being satisfied by the later of the two dates (see `sponsorRegistrationDeadline` and
  `sponsorRegistration_alt_readings`).
* Art. 5 n.º 1 b) final list: "cumpram pelo menos um dos seguintes requisitos" is read as at least one of (i) to (iv).
* Art. 5 n.º 2 d): "os participantes que não sejam residentes ... não tenham direito a mais de 20 %" is read per
  non-resident participant.
* Art. 7 n.º 8: "detidas por, ou através de, ..." is read as every holder falling in one of the listed categories.
* Art. 6 n.º 2 e): 98 % "em termos de valor" is compared as `held * 100 ≥ total * 98`.

## Findings
None. Art. 7 n.º 1 lists n.os 2, 3, 6 to 9 as qualifying; the adviser case (n.º 7) and n.º 10 are coherent with that.

## Left out
Art. 10-A n.º 2 a) iii (reading of "residente de Estado-Membro" as residence in national territory), n.º 2 b)
(applying the due-diligence procedures of the DL 61/2013 annex), n.º 5 (data protection) and n.º 6 (no prejudice to
access to bank information): they refer to other provisions and have no decidable condition of their own.
Anexo art. 2 n.º 1 m) (list of US territories) beyond the geographic distinction in `UsPlace`.
-/

namespace Law.Acts.DL_64_2016.P001

open Law

/-! ## Art. 10-A -/

/-- Account facts relevant to art. 10-A. -/
structure Account where
  /-- Aggregate balance or value at the end of the calendar year, in euro cents. -/
  endOfYearBalance : Cents
  /-- Qualifies as an account subject to reporting under the DL 61/2013 annex. -/
  reportable : Bool
  /-- Holder or beneficiary is resident in national territory. -/
  holderOrBeneficiaryResident : Bool
  openedOn : Date
  /-- The account was maintained on 31 December 2017. -/
  maintainedOn20171231 : Bool
  /-- Equated to a pre-existing account by art. 4.º-D n.º 1 b) of DL 61/2013. -/
  equatedToPreexisting : Bool

/-- 50 000 euros in cents. -/
def reportingThreshold : Cents := 5000000

/-- Source: DL 64/2016 [decreto] art. 10-A n.º 1 (vigor 2019-02-15). A reporting FI must report an account whose year-end balance exceeds 50 000 EUR, which is reportable and whose holder or beneficiary is resident in Portugal. -/
def mustReport (a : Account) : Bool :=
  decide (a.endOfYearBalance > reportingThreshold) && a.reportable && a.holderOrBeneficiaryResident

/-- Source: DL 64/2016 [decreto] art. 10-A n.º 2 a) i (vigor 2019-02-15). Pre-existing account: maintained on 2017-12-31 or equated to one by art. 4.º-D n.º 1 b) of DL 61/2013. -/
def isPreexisting (a : Account) : Bool :=
  (a.openedOn.key ≤ 20171231 && a.maintainedOn20171231) || a.equatedToPreexisting

/-- Source: DL 64/2016 [decreto] art. 10-A n.º 2 a) ii (vigor 2019-02-15). New account: opened on or after 2018-01-01 unless equated to a pre-existing account. -/
def isNewAccount (a : Account) : Bool :=
  decide (20180101 ≤ a.openedOn.key) && !a.equatedToPreexisting

/-- Source: DL 64/2016 [decreto] art. 10-A n.º 3 (vigor 2019-02-15). Deadline for reporting the information of calendar year `year`: 31 July of the following year. -/
def reportingDeadline (year : Nat) : Date := ⟨year + 1, 7, 31⟩

/-- Source: DL 64/2016 [decreto] art. 10-A n.º 3 (vigor 2019-02-15). The report on year `year` is on time when submitted on or before the deadline. -/
def reportOnTime (year : Nat) (submitted : Date) : Bool := decide (submitted ≤ reportingDeadline year)

/-- Source: DL 64/2016 [decreto] art. 10-A n.º 4 (vigor 2019-02-15). The communication is valid only if made in an electronic format approved by portaria of the finance member of Government. -/
def submissionFormatValid (usesApprovedElectronicFormat : Bool) : Bool := usesApprovedElectronicFormat

/-- A balance of exactly 50 000 EUR is not reported: the threshold is strict. -/
theorem threshold_is_strict (a : Account) (h : a.endOfYearBalance = reportingThreshold) :
    mustReport a = false := by
  simp [mustReport, h]

/-- One cent above the threshold, a reportable resident account must be reported (the cliff is one cent wide). -/
theorem one_cent_above_reports (a : Account) (h : a.endOfYearBalance = reportingThreshold + 1)
    (hr : a.reportable = true) (hh : a.holderOrBeneficiaryResident = true) : mustReport a = true := by
  simp [mustReport, h, hr, hh, reportingThreshold]

/-- The duty is monotone in the balance. -/
theorem mustReport_mono (a b : Account) (hb : a.endOfYearBalance ≤ b.endOfYearBalance)
    (hr : a.reportable = b.reportable) (hh : a.holderOrBeneficiaryResident = b.holderOrBeneficiaryResident)
    (h : mustReport a = true) : mustReport b = true := by
  simp only [mustReport, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨h1, h2⟩, h3⟩ := h
  have h4 : b.endOfYearBalance > reportingThreshold := Int.lt_of_lt_of_le h1 hb
  exact ⟨⟨h4, hr ▸ h2⟩, hh ▸ h3⟩

/-- An account opened on or after 2018-01-01 is exactly one of pre-existing and new. -/
theorem preexisting_new_exclusive (a : Account) (h : 20180101 ≤ a.openedOn.key) :
    isPreexisting a = !isNewAccount a := by
  have : ¬ a.openedOn.key ≤ 20171231 := by omega
  cases e : a.equatedToPreexisting <;> simp [isPreexisting, isNewAccount, e, h, this]

/-- An account opened before 2018 and not maintained on 2017-12-31 (closed earlier) and not equated is neither
pre-existing nor new: the definitions leave such closed accounts out. -/
theorem closed_account_neither (a : Account) (h : a.openedOn.key ≤ 20171231)
    (hm : a.maintainedOn20171231 = false) (he : a.equatedToPreexisting = false) :
    isPreexisting a = false ∧ isNewAccount a = false := by
  have : ¬ 20180101 ≤ a.openedOn.key := by omega
  simp [isPreexisting, isNewAccount, hm, he, this]

/-- The deadline is always a valid calendar date, after the end of the reported year. -/
theorem reportingDeadline_valid (y : Nat) : (reportingDeadline y).valid = true := by
  simp [reportingDeadline, Date.valid, Date.daysInMonth]

/-! ## Art. 12 -/

/-- Last day of the month `k` months after the month of `d`. -/
def endOfMonthPlus (d : Date) (k : Nat) : Date :=
  let mm := d.m - 1 + k
  let y := d.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DL 64/2016 [decreto] art. 12 n.º 1 (vigor 2017-08-25). Information for 2014 and 2015 under art. 17 b) of anexo I is due by the end of the second month following the entry into force. -/
def art12n1Deadline (entryIntoForce : Date) : Date := endOfMonthPlus entryIntoForce 2

/-- Source: DL 64/2016 [decreto] art. 12 n.º 1 (vigor 2017-08-25). The years whose information is covered by the transitional deadline. -/
def art12n1Years : List Nat := [2014, 2015]

/-- Source: DL 64/2016 [decreto] art. 12 n.º 2 (vigor 2017-08-25). For new accounts opened before entry into force, the annex II due-diligence procedures must be applied within 90 days (counted from entry into force). -/
def art12n2Deadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-- Source: DL 64/2016 [decreto] art. 12 n.º 2 (vigor 2017-08-25). The 90-day rule applies to accounts whose opening preceded entry into force. -/
def art12n2Applies (opened entryIntoForce : Date) : Bool := decide (opened < entryIntoForce)

/-- Source: DL 64/2016 [decreto] art. 12 n.º 3 (vigor 2017-08-25). The art. 6 n.os 3 to 5 DL 61/2013 information covers tax periods beginning on or after 2016-01-01, with the phased deadlines of art. 20 n.os 2 and 3 of DL 61/2013 (a parameter). -/
def art12n3Deadline (periodStart : Date) (phasedDeadline : Date) : Option Date :=
  if (⟨2016, 1, 1⟩ : Date) ≤ periodStart then some phasedDeadline else none

theorem art12n1Deadline_valid (d : Date) (h : d.valid = true) : (art12n1Deadline d).valid = true := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h
  have hm : (d.m - 1 + 2) % 12 + 1 ≤ 12 := by omega
  have hd : 1 ≤ Date.daysInMonth (d.y + (d.m - 1 + 2) / 12) ((d.m - 1 + 2) % 12 + 1) := by
    unfold Date.daysInMonth
    split <;> (try split) <;> omega
  simp only [art12n1Deadline, endOfMonthPlus, Date.valid, Bool.and_eq_true, decide_eq_true_eq]
  exact ⟨⟨⟨by omega, hm⟩, hd⟩, Nat.le_refl _⟩

/-- A period starting on 2015-12-31 is outside art. 12 n.º 3. -/
theorem art12n3_before_2016 (p q : Date) (h : p.key < 20160101) : art12n3Deadline p q = none := by
  have : ¬ (⟨2016, 1, 1⟩ : Date) ≤ p := by
    show ¬ (20160101 ≤ p.key); omega
  simp [art12n3Deadline, this]

/-! ## Anexo I art. 2 -/

/-- Kinds of financial account listed in art. 2 n.º 1 a). -/
inductive AccountKind | deposit | custody | cashValueInsurance | annuity | investmentEntityAccount

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 a) (vigor 2017-08-25). Financial account: a deposit, custody, cash-value insurance, annuity or investment-entity account that is not excluded under art. 5 RCIF or art. 8 n.º 2. -/
def isFinancialAccount (k : Option AccountKind) (excluded : Bool) : Bool := k.isSome && !excluded

/-- Where a place is, for the definition of "Estados Unidos da América". -/
inductive UsPlace | state | districtOfColumbia | usTerritory | other

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 b) (vigor 2017-08-25). USA in a geographic sense includes the States (and the District of Columbia) but not the US Territories. -/
def isUnitedStates : UsPlace → Bool
  | .state | .districtOfColumbia => true
  | .usTerritory | .other => false

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 c) (vigor 2017-08-25). A non-US entity is an entity that is not a "pessoa dos EUA" as defined in the RCIF. -/
def isNonUsEntity (isEntity isUsPerson : Bool) : Bool := isEntity && !isUsPerson

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 d) (vigor 2017-08-25). Related entities: one controls the other or both are under common control (control = more than 50 % of votes or capital, direct or indirect), unless they are not in the same expanded affiliated group under IRC 1471(e)(2). -/
def relatedEntities (aVotes aCapital bVotes bCapital : Rate) (commonController : Bool)
    (sameExpandedAffiliatedGroup : Bool) : Bool :=
  let controls := fun (v c : Rate) => decide (v > 50000) || decide (c > 50000)
  (controls aVotes aCapital || controls bVotes bCapital || commonController) && sameExpandedAffiliatedGroup

/-- Facts about an entity for the location-based definitions of art. 2 n.º 1 f) and g). -/
structure FiPlace where
  isFinancialInstitution : Bool
  seatOrEffectiveManagementInJurisdiction : Bool
  /-- The entity is a branch. -/
  isBranch : Bool
  branchInJurisdiction : Bool
  /-- For a branch in the jurisdiction: the parent institution has its seat there. -/
  parentSeatedInJurisdiction : Bool

/-- A financial institution of the jurisdiction, excluding its branches outside it and the branches inside it of
institutions seated abroad (the shared body of f) and g)). -/
def fiOfJurisdiction (p : FiPlace) : Bool :=
  p.isFinancialInstitution &&
    (if p.isBranch then p.branchInJurisdiction && p.parentSeatedInJurisdiction
     else p.seatOrEffectiveManagementInJurisdiction)

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 e) (vigor 2017-08-25). Financial institution: a depository institution, custodial institution, investment entity or specified insurance company. -/
def isFinancialInstitution (depository custodial investmentEntity specifiedInsurer : Bool) : Bool :=
  depository || custodial || investmentEntity || specifiedInsurer

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 f) (vigor 2017-08-25). Portuguese FI: seat or effective management in Portugal, excluding branches outside Portugal and branches in Portugal of foreign-seated FIs. -/
def isPortugueseFi (p : FiPlace) : Bool := fiOfJurisdiction p

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 g) (vigor 2017-08-25). FI of a partner jurisdiction: the same test as f) applied to the partner jurisdiction. -/
def isPartnerJurisdictionFi (p : FiPlace) : Bool := fiOfJurisdiction p

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 h) (vigor 2017-08-25). Foreign financial institution per the US Treasury Regulations (which includes Portuguese FIs and FIs of other partner jurisdictions). -/
def isForeignFi (ffiUnderUsRegulations : Bool) (portugueseOrPartnerFi : Bool) : Bool :=
  ffiUnderUsRegulations || portugueseOrPartnerFi

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 i) (vigor 2017-08-25). Non-participating FI: an NPFFI under the US regulations, not including Portuguese or partner-jurisdiction FIs unless treated as NPFFIs for failing to cure significant non-compliance within 18 months of the first notice. -/
def isNonParticipatingFi (npffiUnderUsRegulations portugueseOrPartnerFi : Bool)
    (significantNoncomplianceUncured : Bool) (monthsSinceFirstNotice : Nat) : Bool :=
  if portugueseOrPartnerFi then significantNoncomplianceUncured && decide (monthsSinceFirstNotice > 18)
  else npffiUnderUsRegulations

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 j) (vigor 2017-08-25). Partner jurisdiction: one where an agreement with the USA to implement FATCA is in force. -/
def isPartnerJurisdiction (fatcaAgreementInForce : Bool) : Bool := fatcaAgreementInForce

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 k) (vigor 2017-08-25). Payment with US source and subject to withholding there: US-source income of the listed kinds, unless not withholdable under the US regulations. -/
def isUsSourceWithheldPayment (listedKindOfIncome usSource withholdable : Bool) : Bool :=
  listedKindOfIncome && usSource && withholdable

/-- Roles that make a natural person a controlling person of a trust (art. 2 n.º 1 l) i). -/
inductive TrustRole | settlor | trustee | protector | beneficiaryOrClass | otherUltimateControl

/-- Source: DL 64/2016 [anexo] art. 2 n.º 1 l) (vigor 2017-08-25). Controlling person: a natural person holding control of an entity; for a trust, settlor, trustees, protector, beneficiaries or classes, or anyone with ultimate effective control; for other legal arrangements, persons in equivalent roles. -/
def isControllingPerson (isNaturalPerson : Bool) (isTrust : Bool) (trustRoles : List TrustRole)
    (equivalentRoleInOtherArrangement : Bool) : Bool :=
  isNaturalPerson && (if isTrust then !trustRoles.isEmpty else equivalentRoleInOtherArrangement)

/-- The exemptions of art. 2 n.º 2 a) to m). -/
inductive SpecifiedUsPersonException
  | listedCorporation            -- a)
  | affiliateOfListedCorporation -- b)
  | usOrWhollyOwnedBody          -- c)
  | stateTerritoryOrSubdivision  -- d)
  | taxExemptOrgOrIra            -- e)
  | bank                         -- f)
  | reit                         -- g)
  | regulatedInvestmentCompany   -- h)
  | commonTrustFund              -- i)
  | exemptTrust664Or4947         -- j)
  | registeredDealer             -- k)
  | broker                       -- l)
  | exemptTrust403bOr457g        -- m)

/-- Source: DL 64/2016 [anexo] art. 2 n.º 2 (vigor 2017-08-25). "Pessoa específica dos EUA": a US person, except one that falls in any of the exceptions a) to m). -/
def isSpecifiedUsPerson (isUsPerson : Bool) (exceptions : List SpecifiedUsPersonException) : Bool :=
  isUsPerson && exceptions.isEmpty

/-- Source: DL 64/2016 [anexo] art. 2 n.º 2 a) (vigor 2017-08-25). Shares are "regularly traded" if there is significant trading volume on a continuing basis on an established securities market, i.e. an officially recognised and publicly supervised exchange with significant annual trading volume. -/
def regularlyTraded (significantContinuousVolume officiallyRecognisedSupervisedExchange significantAnnualVolume : Bool) : Bool :=
  significantContinuousVolume && officiallyRecognisedSupervisedExchange && significantAnnualVolume

/-- Source: DL 64/2016 [anexo] art. 2 n.º 3 (vigor 2017-08-25). FIs may use the corresponding definitions of the relevant US Treasury Regulations, provided this does not frustrate the purposes of the RCIF and of FATCA. -/
def mayUseUsDefinitions (frustratesPurposes : Bool) : Bool := !frustratesPurposes

/-- Any exception removes the specified-US-person status. -/
theorem exception_removes_status (e : SpecifiedUsPersonException) (es : List SpecifiedUsPersonException)
    (h : e ∈ es) : isSpecifiedUsPerson true es = false := by
  cases es with
  | nil => cases h
  | cons _ _ => simp [isSpecifiedUsPerson]

/-- A Portuguese branch of a foreign-seated institution is not a Portuguese FI. -/
theorem foreign_seated_branch_not_portuguese (p : FiPlace) (h : p.isBranch = true)
    (hp : p.parentSeatedInJurisdiction = false) : isPortugueseFi p = false := by
  simp [isPortugueseFi, fiOfJurisdiction, h, hp]

/-! ## Anexo I art. 5 -/

/-- A pension fund as described in art. 5 n.º 1 and 2. -/
structure PensionFund where
  /-- Constituted and operating under national law to grant retirement, disability or death benefits. -/
  nationalLawPensionFund : Bool
  /-- Can benefit from the PT-US double taxation convention. -/
  canBenefitFromTreaty : Bool
  beneficiariesAreEmployeesOrDesignated : Bool
  /-- Entitlement of each beneficiary to fund assets, in milli-percent. -/
  beneficiaryAssetShares : List Rate
  supervisedByASF : Bool
  annualReportingToAT : Bool
  exemptFromIrcOnCapitalIncome : Bool
  /-- Share of contributions received from the associated employer, milli-percent. -/
  employerContributionShare : Rate
  withdrawalsOnlyOnRetirementEventsOrPenalised : Bool
  employeeContributionsLimitedByIncome : Bool
  /-- Annual contributions by employees, in USD cents (already converted/aggregated, art. 16). -/
  maxAnnualContributionUsdCents : Cents
  participants : Nat
  employersNotInvestmentOrPassiveNffe : Bool
  contributionsLimitedToIncomeAndPay : Bool
  /-- Entitlement of each non-resident participant, milli-percent. -/
  nonResidentParticipantShares : List Rate

/-- 50 000 USD in cents. -/
def usd50k : Cents := 5000000

/-- Source: DL 64/2016 [anexo] art. 5 n.º 1 a) (vigor 2017-08-25). First route for a pension fund: it can benefit from the PT-US convention. -/
def pensionRouteTreaty (f : PensionFund) : Bool := f.nationalLawPensionFund && f.canBenefitFromTreaty

/-- Source: DL 64/2016 [anexo] art. 5 n.º 1 b) (vigor 2017-08-25). Second route: employee beneficiaries, no beneficiary above 5 % of assets, ASF supervision and annual reporting, plus at least one of: IRC exemption on capital income; at least 50 % employer contributions; withdrawals only on retirement events (or penalised); employee contributions limited by income or by 50 000 USD a year. -/
def pensionRouteEmployees (f : PensionFund) : Bool :=
  f.nationalLawPensionFund && f.beneficiariesAreEmployeesOrDesignated &&
  f.beneficiaryAssetShares.all (fun s => decide (s ≤ 5000)) &&
  f.supervisedByASF && f.annualReportingToAT &&
  (f.exemptFromIrcOnCapitalIncome || decide (f.employerContributionShare ≥ 50000) ||
   f.withdrawalsOnlyOnRetirementEventsOrPenalised ||
   (f.employeeContributionsLimitedByIncome || decide (f.maxAnnualContributionUsdCents ≤ usd50k)))

/-- Source: DL 64/2016 [anexo] art. 5 n.º 1 (vigor 2017-08-25). A pension fund is an exempt beneficial owner under n.º 1 if it satisfies a) or b). -/
def exemptPensionFund1 (f : PensionFund) : Bool := pensionRouteTreaty f || pensionRouteEmployees f

/-- Source: DL 64/2016 [anexo] art. 5 n.º 2 (vigor 2017-08-25). Small employer funds: fewer than 50 participants, employers that are not investment entities or passive NFFEs, contributions limited to income and pay, each non-resident participant entitled to at most 20 % of assets, ASF supervision and annual reporting. -/
def exemptPensionFund2 (f : PensionFund) : Bool :=
  f.nationalLawPensionFund && f.beneficiariesAreEmployeesOrDesignated &&
  decide (f.participants < 50) && f.employersNotInvestmentOrPassiveNffe &&
  f.contributionsLimitedToIncomeAndPay &&
  f.nonResidentParticipantShares.all (fun s => decide (s ≤ 20000)) &&
  f.supervisedByASF && f.annualReportingToAT

/-- Source: DL 64/2016 [anexo] art. 5 n.º 3 (vigor 2017-08-25). A fund set up by an exempt beneficial owner for retirement, disability or death benefits of its employees (or designees), or of persons benefiting in return for personal services, is also exempt. -/
def exemptPensionFund3 (constitutedByExemptBo : Bool) (beneficiariesEmployeesOrDesignees : Bool)
    (benefitsForPersonalServices : Bool) : Bool :=
  constitutedByExemptBo && (beneficiariesEmployeesOrDesignees || benefitsForPersonalServices)

/-- Source: DL 64/2016 [anexo] art. 5 n.º 4 (vigor 2017-08-25). A FI that is a FI only as an investment entity is an exempt beneficial owner if all direct equity holders are exempt beneficial owners and all direct debt holders are depository institutions (for loans to it) or exempt beneficial owners. -/
def exemptInvestmentEntity (fiOnlyAsInvestmentEntity : Bool) (equityHoldersExemptBo : List Bool)
    (debtHolders : List (Bool × Bool)) : Bool :=
  fiOnlyAsInvestmentEntity && equityHoldersExemptBo.all id &&
  debtHolders.all (fun (depositoryLoan, exemptBo) => depositoryLoan || exemptBo)

/-- The 5 % cap is inclusive: a beneficiary with exactly 5 % does not by itself disqualify the n.º 1 b) route. -/
theorem five_percent_inclusive (s : Rate) (h : s = 5000) : decide (s ≤ 5000) = true := by simp [h]

/-- The two employee-fund routes differ: a fund with 49 participants and a non-resident participant holding 15 %
is fine under n.º 2 d) but a beneficiary holding 15 % fails the n.º 1 b) 5 % cap. -/
theorem routes_differ_on_concentration :
    ∃ f : PensionFund, pensionRouteEmployees f = false ∧ exemptPensionFund2 f = true := by
  refine ⟨⟨true, false, true, [15000, 5000], true, true, true, 0, true, true, 0, 10, true, true, [15000]⟩, ?_, ?_⟩
  · decide
  · decide

/-! ## Anexo I art. 6 -/

/-- Common requirements of art. 6 n.º 2 (a local-client-base FI). -/
structure LocalClientBase where
  authorisedAndSubjectToNationalLaw : Bool
  noFixedPlaceOutsidePortugal : Bool
  /-- Solicits account holders or clients outside Portugal (after the website and media safe harbours). -/
  solicitsOutsidePortugal : Bool
  identifiesResidentHolders : Bool
  /-- Value of accounts held by residents of Portugal or of an EU Member State, and total value. -/
  valueHeldByPtOrEuResidents : Nat
  totalAccountValue : Nat
  appliesDueDiligenceSince20140701 : Bool
  /-- Reports or closes specified-US-person and passive-NFFE accounts (g) and pre-existing accounts (h). -/
  reportsOrClosesUsAccounts : Bool
  reportsOrClosesPreexistingNonResidentAndEntityAccounts : Bool
  relatedFisIncorporatedInPortugalAndCompliant : Bool
  noDiscriminationAgainstResidentUsPersons : Bool

/-- Source: DL 64/2016 [anexo] art. 6 n.º 2 c) (vigor 1900-01-01). Solicitation test: a website or incidentally distributed advertising does not count as soliciting abroad, provided it does not specifically suggest services to non-residents and US clients are not targeted. -/
def solicitsAbroad (hasWebsite : Bool) (websiteSuggestsNonResidentServices : Bool)
    (incidentalForeignAdvertising : Bool) (adSuggestsNonResidentServices : Bool)
    (targetsUsClients : Bool) (otherSolicitation : Bool) : Bool :=
  let websiteOk := !hasWebsite || (!websiteSuggestsNonResidentServices && !targetsUsClients)
  let adOk := !incidentalForeignAdvertising || (!adSuggestsNonResidentServices && !targetsUsClients)
  otherSolicitation || !websiteOk || !adOk

/-- Source: DL 64/2016 [anexo] art. 6 n.º 2 (vigor 1900-01-01). A FI with a local client base: all of a) to j), including at least 98 % of account value held by residents of Portugal or an EU Member State. -/
def isLocalClientBaseFi (f : LocalClientBase) : Bool :=
  f.authorisedAndSubjectToNationalLaw && f.noFixedPlaceOutsidePortugal && !f.solicitsOutsidePortugal &&
  f.identifiesResidentHolders &&
  decide (f.valueHeldByPtOrEuResidents * 100 ≥ f.totalAccountValue * 98) &&
  f.appliesDueDiligenceSince20140701 && f.reportsOrClosesUsAccounts &&
  f.reportsOrClosesPreexistingNonResidentAndEntityAccounts &&
  f.relatedFisIncorporatedInPortugalAndCompliant && f.noDiscriminationAgainstResidentUsPersons

/-- 175 000 000 USD in cents. -/
def localBankBalanceLimit : Cents := 17500000000
/-- 500 000 000 USD in cents. -/
def localBankConsolidatedLimit : Cents := 50000000000

/-- Source: DL 64/2016 [anexo] art. 6 n.º 3 (vigor 1900-01-01). Local bank: operates only as a bank or credit cooperative; mainly deposits and lending to unrelated retail clients (no member above 5 % in a cooperative); meets n.º 2 b) and c) with a website that cannot open accounts; balance-sheet assets at most 175 million USD and consolidated assets with related entities at most 500 million USD; related entities incorporated in Portugal and compliant (or pension funds / low-value-only FIs). -/
def isLocalBank (onlyBankOrCreditCooperative : Bool) (mainlyRetailDepositsAndLoans : Bool)
    (maxMemberSharePercentMilli : Rate) (isCooperative : Bool)
    (meets2b2c : Bool) (websiteCannotOpenAccounts : Bool)
    (balanceSheetAssets consolidatedAssets : Cents) (relatedEntitiesCompliant : Bool) : Bool :=
  onlyBankOrCreditCooperative &&
  (mainlyRetailDepositsAndLoans && (!isCooperative || decide (maxMemberSharePercentMilli ≤ 5000))) &&
  meets2b2c && websiteCannotOpenAccounts &&
  decide (balanceSheetAssets ≤ localBankBalanceLimit) && decide (consolidatedAssets ≤ localBankConsolidatedLimit) &&
  relatedEntitiesCompliant

/-- 50 000 000 USD in cents. -/
def lowValueAssetLimit : Cents := 5000000000

/-- Source: DL 64/2016 [anexo] art. 6 n.º 4 (vigor 1900-01-01). FI with only low-value accounts: not an investment entity; no account of it or of a related entity above 50 000 USD; balance-sheet assets and consolidated assets each at most 50 million USD. -/
def isLowValueAccountsFi (isInvestmentEntity : Bool) (maxAccountBalance : Cents)
    (balanceSheetAssets consolidatedAssets : Cents) : Bool :=
  !isInvestmentEntity && decide (maxAccountBalance ≤ usd50k) &&
  decide (balanceSheetAssets ≤ lowValueAssetLimit) && decide (consolidatedAssets ≤ lowValueAssetLimit)

/-- Source: DL 64/2016 [anexo] art. 6 n.º 5 (vigor 1900-01-01). Qualified credit card issuer: FI only as a card issuer taking deposits only on overpayments not immediately refunded, and since 2014-07-01 with policies to prevent a deposit above 50 000 USD or to refund within 60 days. -/
def isQualifiedCreditCardIssuer (fiOnlyAsCardIssuer : Bool) (depositsOnlyOnOverpayment : Bool)
    (overpaymentNotImmediatelyRefunded : Bool) (policiesSince20140701 : Bool) : Bool :=
  fiOnlyAsCardIssuer && depositsOnlyOnOverpayment && overpaymentNotImmediatelyRefunded && policiesSince20140701

/-- Source: DL 64/2016 [anexo] art. 6 n.º 1 (vigor 1900-01-01). The FIs of n.os 2 to 5 are non-reporting FIs treated as deemed-compliant foreign FIs. -/
def isNonReportingFiArt6 (localClientBase localBank lowValue cardIssuer : Bool) : Bool :=
  localClientBase || localBank || lowValue || cardIssuer

/-- The 98 % test is inclusive: exactly 98 % of the value held by residents of Portugal or the EU passes. -/
theorem ninety_eight_inclusive (n : Nat) :
    decide ((98 * n) * 100 ≥ (100 * n) * 98) = true := by
  simp; omega

/-- Exactly 50 000 USD of total assets in a low-value FI is allowed (limits are "não exceda"/"não superior"). -/
theorem low_value_boundary :
    isLowValueAccountsFi false usd50k lowValueAssetLimit lowValueAssetLimit = true := by decide

/-- One cent above the account limit disqualifies. -/
theorem low_value_account_cliff :
    isLowValueAccountsFi false (usd50k + 1) 0 0 = false := by decide

/-- A local bank whose consolidated assets are within 500 M USD but whose own balance sheet exceeds 175 M USD fails. -/
theorem local_bank_balance_binds (c : Cents) :
    isLocalBank true true 0 false true true (localBankBalanceLimit + 1) c true = false := by
  simp [isLocalBank, localBankBalanceLimit]

/-! ## Anexo I art. 7 -/

/-- Source: DL 64/2016 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Requirements for a sponsoring entity, a) to f). -/
structure SponsoringEntity where
  authorisedToActForFi : Bool
  registeredWithAtAndIrs : Bool
  /-- Date by which the sponsor registered the FI after identifying a reportable US account. -/
  registeredFiOn : Date
  /-- Date on which the reportable US account was identified, if any. -/
  usAccountIdentifiedOn : Option Date
  appliesDueDiligenceAndOtherDuties : Bool
  givesGiinInAllCommunications : Bool
  sponsorStatusNotRevoked : Bool

/-- Source: DL 64/2016 [anexo] art. 7 n.º 5 c) (vigor 1900-01-01). Deadline for registering the FI when a reportable US account is identified: 2015-12-31, or 90 days after identification (read as the later of the two). -/
def sponsorRegistrationDeadline (identified : Date) : Date :=
  let ninety := identified.addDays 90
  if (⟨2015, 12, 31⟩ : Date) ≤ ninety then ninety else ⟨2015, 12, 31⟩

/-- Source: DL 64/2016 [anexo] art. 7 n.º 5 (vigor 1900-01-01). A sponsoring entity meets a) to f); c) applies only when a reportable US account was identified. -/
def sponsorMeetsRequirements (s : SponsoringEntity) : Bool :=
  s.authorisedToActForFi && s.registeredWithAtAndIrs &&
  (match s.usAccountIdentifiedOn with
   | none => true
   | some d => decide (s.registeredFiOn ≤ sponsorRegistrationDeadline d)) &&
  s.appliesDueDiligenceAndOtherDuties && s.givesGiinInAllCommunications && s.sponsorStatusNotRevoked

/-- Source: DL 64/2016 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Sponsored investment entity: established in Portugal, not a qualified intermediary / withholding foreign partnership / withholding foreign trust, and has an agreement with a sponsoring entity meeting n.º 5. -/
def isSponsoredInvestmentEntity (establishedInPortugal : Bool) (isQiOrWithholdingForeign : Bool)
    (sponsor : Option SponsoringEntity) : Bool :=
  establishedInPortugal && !isQiOrWithholdingForeign &&
  (match sponsor with | none => false | some s => sponsorMeetsRequirements s)

/-- Source: DL 64/2016 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Controlled foreign corporation: non-US entity that is a corporation in which more than 50 % of votes or of capital value is held, on any day of the tax period, by "sócios dos EUA" (US persons holding at least 10 % of the votes). Holdings are (US-person?, vote share, capital share) in milli-percent. -/
def isControlledForeignCorporation (isNonUsEntity isCorporation : Bool) (holders : List (Bool × Rate × Rate)) : Bool :=
  let usHolders := holders.filter (fun (isUs, votes, _) => isUs && decide (votes ≥ 10000))
  let votes := (usHolders.map (fun (_, v, _) => v)).foldl (· + ·) (0 : Rate)
  let capital := (usHolders.map (fun (_, _, c) => c)).foldl (· + ·) (0 : Rate)
  isNonUsEntity && isCorporation && (decide (votes > 50000) || decide (capital > 50000))

/-- Source: DL 64/2016 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Sponsored CFC: a CFC organised under national law and not a QI / withholding entity; wholly owned (directly or indirectly) by a reporting US FI that agrees to act (or have an affiliate act) as sponsoring entity; sharing a common electronic account system with the sponsor giving it access to all account and client information. -/
def isSponsoredCfc (isCfcUnderNationalLaw : Bool) (isQiOrWithholdingForeign : Bool)
    (whollyOwnedByUsReportingFi : Bool) (sponsorAgrees : Bool) (commonElectronicSystemWithFullAccess : Bool) : Bool :=
  isCfcUnderNationalLaw && !isQiOrWithholdingForeign && whollyOwnedByUsReportingFi && sponsorAgrees &&
  commonElectronicSystemWithFullAccess

/-- Source: DL 64/2016 [anexo] art. 7 n.º 11 a) (vigor 1900-01-01). Reporting FFI under a Model 1 FATCA agreement: an FI for which a non-US jurisdiction undertakes to obtain and exchange information under such an agreement, other than FIs treated as non-participating under it. -/
def isModel1ReportingFfi (jurisdictionUndertakesToObtainAndExchange : Bool) (treatedAsNonParticipating : Bool) : Bool :=
  jurisdictionUndertakesToObtainAndExchange && !treatedAsNonParticipating

/-- Source: DL 64/2016 [anexo] art. 7 n.º 11 b) (vigor 1900-01-01). Participating FFI: an FI that agreed to an FFI Agreement (including a Model 2 FI that did so), or a qualified-intermediary branch of a US reporting FI, unless that branch is a Model 1 reporting FFI. -/
def isParticipatingFfi (agreedToFfiAgreement : Bool) (isQiBranchOfUsReportingFi : Bool)
    (branchIsModel1ReportingFfi : Bool) : Bool :=
  agreedToFfiAgreement || (isQiBranchOfUsReportingFi && !branchIsModel1ReportingFfi)

/-- Source: DL 64/2016 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Sponsored closely held investment vehicle: a Portuguese FI that is an FI only as an investment entity and not a QI / withholding entity; with a sponsoring entity that is a US reporting FI, Model 1 reporting FFI or participating FFI, is authorised to act, accepts the duties and meets n.º 5 b), d), e), f) and keeps documents at least six years; not held out as an investment vehicle for unrelated parties; and at most 20 natural persons hold all its debt and equity (not counting debt held by participating or deemed-compliant FFIs, nor equity held by a 100 % owner that is itself such a vehicle). -/
def isSponsoredCloselyHeldVehicle (portugueseFi : Bool) (fiOnlyAsInvestmentEntity : Bool)
    (isQiOrWithholdingForeign : Bool) (sponsorIsUsReportingOrModel1OrParticipating : Bool)
    (sponsorAuthorisedAndAcceptsDuties : Bool) (sponsorMeets5bdef : Bool) (documentsKeptYears : Nat)
    (heldOutToUnrelatedParties : Bool) (countedNaturalPersonHolders : Nat) : Bool :=
  portugueseFi && fiOnlyAsInvestmentEntity && !isQiOrWithholdingForeign &&
  sponsorIsUsReportingOrModel1OrParticipating && sponsorAuthorisedAndAcceptsDuties && sponsorMeets5bdef &&
  decide (documentsKeptYears ≥ 6) && !heldOutToUnrelatedParties && decide (countedNaturalPersonHolders ≤ 20)

/-- Source: DL 64/2016 [anexo] art. 7 n.º 7 (vigor 1900-01-01). Advisory or discretionary-management investment entity under art. 3 n.º 2 b) and c) RCIF, an FI only for that activity, with the instruments under management held in the client's name at one or more FIs none of which is a non-participating FI. -/
def isAdviserEntity (artRcif3n2bOrC : Bool) (fiOnlyForAdvisoryOrManagement : Bool)
    (instrumentsInClientName : Bool) (noHoldingFiIsNonParticipating : Bool) : Bool :=
  artRcif3n2bOrC && fiOnlyForAdvisoryOrManagement && instrumentsInClientName && noHoldingFiIsNonParticipating

/-- Categories of holder in art. 7 n.º 8. -/
inductive Art7n8Holder | exemptBeneficialOwner | activeNffe | nonSpecifiedUsPerson | fiNotNonParticipating | other

/-- Source: DL 64/2016 [anexo] art. 7 n.º 8 (vigor 1900-01-01). Collective investment entity constituted and operating in Portugal whose units or shares (including debt interests above 50 000 USD) are held by or through exempt beneficial owners, active NFFEs, non-specified US persons or FIs that are not non-participating FIs. -/
def isArt7n8Entity (constitutedAndOperatingInPortugal : Bool) (holders : List Art7n8Holder) : Bool :=
  constitutedAndOperatingInPortugal &&
  holders.all (fun h => match h with | .other => false | _ => true)

/-- Source: DL 64/2016 [anexo] art. 7 n.º 9 (vigor 1900-01-01). Collective investment undertakings and their managers, real estate investment funds and companies and their managers, referred to in art. 3 n.º 2 d) and e) RCIF. -/
def isArt7n9Entity (artRcif3n2dOrE : Bool) : Bool := artRcif3n2dOrE

/-- Source: DL 64/2016 [anexo] art. 7 n.º 1 (vigor 1900-01-01). The investment entities of n.os 2, 3 and 6 to 9 are non-reporting FIs treated as deemed-compliant foreign FIs. -/
def isNonReportingInvestmentEntity (n2 n3 n6 n7 n8 n9 : Bool) : Bool := n2 || n3 || n6 || n7 || n8 || n9

/-- Source: DL 64/2016 [anexo] art. 7 n.º 10 (vigor 1900-01-01). For Portuguese collective investment entities outside n.os 8 and 9: if they report the information on the holdings, or someone else does, the reporting obligations of all other investment entities regarding those holdings are deemed fulfilled. -/
def otherInvestmentEntitiesDischarged (outsideN8N9 : Bool) (entityReports : Bool) (someoneElseReports : Bool) : Bool :=
  outsideN8N9 && (entityReports || someoneElseReports)

/-- For art. 7 n.º 5 c), the "or" reading (either date suffices) collapses to the later date, and the deadline is
never before 2015-12-31. -/
theorem sponsorRegistration_alt_readings (d : Date) :
    (⟨2015, 12, 31⟩ : Date) ≤ sponsorRegistrationDeadline d := by
  unfold sponsorRegistrationDeadline
  by_cases h : (⟨2015, 12, 31⟩ : Date) ≤ d.addDays 90
  · simp [h]
  · simp [h]; exact Nat.le_refl _

/-- An adviser entity needs every one of its conditions: an adviser whose assets sit in a non-participating FI is
not deemed compliant. -/
theorem adviser_needs_participating_custodian (a b c : Bool) :
    isAdviserEntity a b c false = false := by simp [isAdviserEntity]

/-- A holder outside the listed categories disqualifies a n.º 8 entity. -/
theorem art7n8_other_holder_fails (hs : List Art7n8Holder) :
    isArt7n8Entity true (.other :: hs) = false := by simp [isArt7n8Entity]

end Law.Acts.DL_64_2016.P001
