import Law.Common

/-!
# Varios batch 1788: Lei 35/1994 (legislative authorisation, Penal Code transitional rules) and
# DL 64/2016 anexo I (FATCA due diligence)

## Articles formalized
* Lei 35/1994 art. 5 (content of the authorisation on the transitional rules of DL 400/82: single fine for
  cumulative prison + fine, suspension not covering the fine, no subsidiary prison for fines in quantia, dispensa de
  pena for crimes punishable with prison up to 6 months and fine, suspension and interruption of prescription for
  proceedings instituted until 1987-12-31) and art. 7 (180-day duration).
* DL 64/2016 anexo I art. 11 (pre-existing individual accounts: categories, indicia, cures, paper search, relationship
  manager, deadlines, first reported year, persistence), art. 12 (new individual accounts), art. 13 (pre-existing
  entity accounts), art. 15 (NFFE, passive / active NFFE), art. 17 (other obligations: 31 July reporting, 2015-2016
  NPFI payments, 30 % withholding, information to the payer).

## Modelling choices and readings
* USD thresholds "or the equivalent in euros" are in `Cents` of the same unit the caller uses (conversion and
  aggregation are outside this batch). Balances at 31 December of 2015 or a later year are summarised by their
  maximum so far (`laterYearEndMax`).
* Lei 35/1994 art. 7: the entry into force is a parameter; the day of entry is not counted (last day = entry + 180).
  Art. 5 is encoded as the content the Government was authorised to enact; whether a given rule fits a paragraph is
  computed, facts left to the Penal Code (arts. 49, 74, 80) are `Bool` inputs.
* Art. 11 n.º 2: a) iii and a) iv apply without the "contas de elevado valor" proviso of a) i, ii, so they are given
  priority in `classifyPreexisting`; a) iv (deposit accounts ≤ USD 50 000) has no reference date and is read on the
  current balance. b) "não exceda USD 1 000 000" is read on the 2014-06-30 balance.
* Art. 11 n.º 6: an account with several indicia escapes reportability only if every indicium found is cured by its
  own paragraph (a: W-8 and passport and renunciation; b: W-8 and documentary evidence; c: W-8 or documentary
  evidence). A US phone falls in b) when US numbers are the only ones, in c) otherwise. Indicium n.º 3 a) has no cure.
* Art. 11 n.º 13 b) and art. 13 n.º 5: "seis meses a contar do último dia do ano" Y ends on 30 June Y+1.
* Art. 12 n.º 2: "não exceda, no final de qualquer ano civil" is read as: excluded while no year-end balance so far
  exceeded USD 50 000. The 90-day deadline of n.º 3 runs from 31 December of the year the exclusion ceased.
* Art. 13 n.º 1 "enquanto não exceder USD 1 000 000" is read at year-end (as n.º 2 b) does). The other reading
  (exceeding at any moment) leaves accounts neither excluded nor under review (`entity_gap_under_anytime_reading`);
  that gap creates no conflicting duty, so it is recorded here, not as a finding.
* Art. 15 n.º 2: read as "neither a) nor b)" (`isPassiveNffeIntended`), the reading that art. 13
  n.º 4 d) ii) supports; `isPassiveNffeLiteral` keeps the «ou» of the text only to compare (see
  Findings).
* Art. 15 n.º 3 a): "Menos de 50 %" is strict, compared as `2 * part < total`. f): the start-up exception holds while
  fewer than 24 full months have elapsed since constitution.
* Art. 17 d): the 30 % withholding is exact (`scaled`, units of 10⁻⁵ cent); the statute states no rounding.

## Findings
* Art. 15 n.º 2 joins its two negative conditions with the wrong word. A passive NFFE is one that
  «a) Não seja considerada uma entidade estrangeira não financeira ativa; ou b) Não seja
  considerada, nos termos das Treasury Regulations dos EUA aplicáveis, uma sociedade de pessoas
  estrangeira que efetua retenções na fonte [...] ou uma estrutura fiduciária estrangeira que efetua
  retenções na fonte»: the «ou» between a) and b) should be «e». It does not make an active NFFE
  passive too, nor its account reportable: art. 13 n.º 4 d) ii) treats the two as alternatives, and
  needs no declaration of a passive NFFE when the institution can determine «que a entidade titular
  da conta é uma «entidade estrangeira não financeira ativa»». `passive_literal_includes_active` and
  `passive_literal_changes_art13_outcome` only measure how far the word «ou», taken alone, is from
  the rule.

## Notes (not findings)
* Drafting slips: art. 11 n.º 2 a) i, ii «caso em é aplicável»; a) ii repeats «alínea b) do n.º 13»; n.º 6 c) ii
  «não é cidadão não é cidadão». They change nothing.
* Art. 11 n.º 2 a) iv overlaps c): a deposit account of high value on 2014-06-30 whose current balance is at most
  USD 50 000 is excluded (`deposit_iv_overrides_high_value`); n.º 15 confirms that such accounts are not carried over.
* Art. 11 n.º 2 a) iii excludes insurance contracts whose sale to US residents is prevented whatever their value.
* Lei 35/1994 is a spent authorisation (180 days, art. 7); it is formalized as stated.

## Left out
Art. 15 n.º 4 (definition of passive income: an input), art. 13 n.º 4 d) i (identifying controlling persons, an
AML-based procedure), the content of the art. 11 n.º 9 paper search (which documents), art. 17 a) beyond the
obligation itself.
-/

namespace Law.Acts.Varios.P1788

open Law

/-! ## Lei 35/1994 -/

/-- Source: Lei 35/1994 [corpo] art. 7 (vigor 1900-01-01). The authorisation lasts 180 days counted from entry into force (day of entry not counted). -/
def authorisationLastDay (entryIntoForce : Date) : Date := entryIntoForce.addDays 180

/-- Source: Lei 35/1994 [corpo] art. 7 (vigor 1900-01-01). A decree-law approved on `d` uses the authorisation in time. -/
def authorisationInTime (entryIntoForce d : Date) : Bool :=
  decide (entryIntoForce ≤ d) && decide (d ≤ authorisationLastDay entryIntoForce)

/-- Source: Lei 35/1994 [corpo] art. 5 c) (vigor 1900-01-01). Cumulative prison and fine with the prison replaced by a fine: one single fine equal to the direct fine plus the substitute fine; the art. 49 CP regime applies to it only for fines in time (days). -/
def singleFine (directFine substituteFine : Nat) : Nat := directFine + substituteFine

/-- Source: Lei 35/1994 [corpo] art. 5 c) (vigor 1900-01-01). Art. 49 CP applies to the single fine only when the fines are fines in time. -/
def art49AppliesToSingleFine (finesInTime : Bool) : Bool := finesInTime

/-- Penalties actually suspended. -/
structure Suspension where
  prisonSuspended : Bool
  fineSuspended : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 5 d) (vigor 1900-01-01). With cumulative prison and fine, the court's suspension of the prison does not cover the fine. -/
def suspendCumulative (courtSuspendsPrison : Bool) : Suspension :=
  ⟨courtSuspendsPrison, false⟩

/-- Source: Lei 35/1994 [corpo] art. 5 b) (vigor 1900-01-01). No subsidiary prison is fixed for fines in quantia (Government's option). -/
def subsidiaryPrisonFixed (fineInQuantia : Bool) (otherwiseFixed : Bool) : Bool :=
  !fineInQuantia && otherwiseFixed

/-- Source: Lei 35/1994 [corpo] art. 5 e) (vigor 1900-01-01). The art. 80 CP discount falling on a fine in quantia is made as is equitable (left to judgment). -/
def discountOnFineInQuantia (fineInQuantia discountFallsOnFine : Bool) (equitableDiscount strictDiscount : Nat) : Nat :=
  if fineInQuantia && discountFallsOnFine then equitableDiscount else strictDiscount

/-- Source: Lei 35/1994 [corpo] art. 5 f) (vigor 1900-01-01). Dispensa de pena (art. 74 CP) for crimes in avulsa legislation punishable with prison not above 6 months and fine, if the other art. 74 conditions hold. -/
def dispensaDePenaAvailable (avulsaLegislation : Bool) (maxPrisonMonths : Nat) (alsoFine : Bool)
    (otherArt74Conditions : Bool) : Bool :=
  avulsaLegislation && decide (maxPrisonMonths ≤ 6) && alsoFine && otherArt74Conditions

/-- Source: Lei 35/1994 [corpo] art. 5 g) (vigor 1900-01-01). Proceedings instituted until 31 December 1987 are the only ones covered by g) and h). -/
def oldProceedings (instituted : Date) : Bool := decide (instituted ≤ (⟨1987, 12, 31⟩ : Date))

/-- Source: Lei 35/1994 [corpo] art. 5 g) (vigor 1900-01-01). Prescription is suspended while proceedings are pending from notification of the pronúncia (or equivalent), except in proceedings against absentees. -/
def prescriptionSuspended (instituted : Date) (pronunciaNotified absenteeProceedings : Bool) : Bool :=
  oldProceedings instituted && pronunciaNotified && !absenteeProceedings

/-- Interrupting events of art. 5 h). -/
inductive InterruptEvent
  | notifiedForFirstStatementAsArguido
  | arrest
  | pronunciaNotified
  | trialDateSetInAbsenteeProceedings
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 35/1994 [corpo] art. 5 h) (vigor 1900-01-01). Prescription is interrupted, in proceedings instituted until 1987-12-31, by the four listed events. -/
def prescriptionInterrupted (instituted : Date) (e : InterruptEvent) : Bool :=
  oldProceedings instituted && e != .other

theorem dispensa_six_months_inclusive :
    dispensaDePenaAvailable true 6 true true = true ∧ dispensaDePenaAvailable true 7 true true = false := by
  decide

theorem suspension_never_covers_fine (b : Bool) : (suspendCumulative b).fineSuspended = false := rfl

theorem prescription_rules_only_old (d : Date) (h : (⟨1988, 1, 1⟩ : Date) ≤ d) (p a : Bool) (e : InterruptEvent) :
    prescriptionSuspended d p a = false ∧ prescriptionInterrupted d e = false := by
  have : oldProceedings d = false := by
    simp only [oldProceedings, decide_eq_false_iff_not]
    show ¬ d.key ≤ _
    have h' : (⟨1988, 1, 1⟩ : Date).key ≤ d.key := h
    simp only [Date.key] at *; omega
  simp [prescriptionSuspended, prescriptionInterrupted, this]

/-! ## DL 64/2016 anexo I art. 11: pre-existing individual accounts -/

def usd50k : Cents := 5000000
def usd250k : Cents := 25000000
def usd1M : Cents := 100000000

inductive IndKind
  | depository
  | cashValueInsuranceOrAnnuity
  | other
  deriving DecidableEq, Repr

/-- Facts of an account for art. 11 n.º 2. -/
structure PreexistingIndividual where
  kind : IndKind
  balance20140630 : Cents
  /-- Highest balance at 31 December of 2015 or any later year so far. -/
  laterYearEndMax : Cents
  currentBalance : Cents
  /-- National or US law effectively prevents sale to US residents (a) iii). -/
  saleToUsResidentsPrevented : Bool

/-- Source: DL 64/2016 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Pre-existing account: maintained by a reporting FI on 30 June 2014. -/
def isPreexistingAccount (opened : Date) (stillOpenOn20140630 : Bool) : Bool :=
  decide (opened ≤ (⟨2014, 6, 30⟩ : Date)) && stillOpenOn20140630

/-- Source: DL 64/2016 [anexo] art. 11 n.º 2 c) (vigor 1900-01-01). High-value account: balance above USD 1 000 000 on 2014-06-30 or on 31 December 2015 or a later year. -/
def isHighValue (a : PreexistingIndividual) : Bool :=
  decide (a.balance20140630 > usd1M) || decide (a.laterYearEndMax > usd1M)

/-- Source: DL 64/2016 [anexo] art. 11 n.º 2 a) (vigor 1900-01-01). Exclusions i) to iv): ≤ USD 50 000 (any account) or ≤ USD 250 000 (insurance/annuity) on 2014-06-30 unless high value; insurance whose sale to US residents is prevented; deposit accounts ≤ USD 50 000. -/
def excludedA (a : PreexistingIndividual) : Bool :=
  (decide (a.balance20140630 ≤ usd50k) && !isHighValue a)
  || (a.kind == .cashValueInsuranceOrAnnuity && decide (a.balance20140630 ≤ usd250k) && !isHighValue a)
  || (a.kind == .cashValueInsuranceOrAnnuity && a.saleToUsResidentsPrevented)
  || (a.kind == .depository && decide (a.currentBalance ≤ usd50k))

/-- Lower bound of "contas de menor valor" by kind. -/
def lowerValueFloor : IndKind → Cents
  | .cashValueInsuranceOrAnnuity => usd250k
  | _ => usd50k

/-- Source: DL 64/2016 [anexo] art. 11 n.º 2 b) (vigor 1900-01-01). Lower-value account: 2014-06-30 balance above USD 250 000 (insurance/annuity) or USD 50 000 (others) and not above USD 1 000 000. -/
def isLowerValueLiteral (a : PreexistingIndividual) : Bool :=
  decide (a.balance20140630 > lowerValueFloor a.kind) && decide (a.balance20140630 ≤ usd1M)

inductive IndCategory
  | excluded
  | lowerValue
  | highValue
  deriving DecidableEq, Repr

/-- Source: DL 64/2016 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Category of a pre-existing individual account; exclusions a) iii and iv apply even to high-value accounts. -/
def classifyPreexisting (a : PreexistingIndividual) : IndCategory :=
  if (a.kind == .cashValueInsuranceOrAnnuity && a.saleToUsResidentsPrevented)
      || (a.kind == .depository && decide (a.currentBalance ≤ usd50k)) then .excluded
  else if isHighValue a then .highValue
  else if excludedA a then .excluded
  else .lowerValue

/-- For accounts not caught by a) iii / iv and not of high value, a) i-ii and b) partition the accounts. -/
theorem lower_value_xor_excluded (a : PreexistingIndividual) (hh : isHighValue a = false)
    (hiii : a.saleToUsResidentsPrevented = false) (hiv : a.kind ≠ .depository) :
    (isLowerValueLiteral a = true) ↔ (excludedA a = false) := by
  have hh' : ¬ a.balance20140630 > usd1M := by
    simp only [isHighValue, Bool.or_eq_false_iff, decide_eq_false_iff_not] at hh; exact hh.1
  simp only [isLowerValueLiteral, excludedA, hh, hiii, Bool.not_false, Bool.and_true, Bool.and_false,
    Bool.or_false]
  unfold usd1M at hh'
  cases hk : a.kind
  · exact absurd hk hiv
  · simp only [lowerValueFloor, usd250k, usd50k, usd1M]
    by_cases h1 : a.balance20140630 ≤ 5000000 <;> by_cases h2 : a.balance20140630 ≤ 25000000 <;>
      simp_all <;> (unfold Cents at *; omega)
  · simp only [lowerValueFloor, usd50k, usd1M]
    by_cases h1 : a.balance20140630 ≤ 5000000 <;> simp_all <;> omega

/-- Overlap a) iv / c): a deposit account of high value in 2014 whose balance fell to USD 50 000 is excluded. -/
theorem deposit_iv_overrides_high_value :
    let a : PreexistingIndividual := ⟨.depository, 200000000, 0, usd50k, false⟩
    isHighValue a = true ∧ classifyPreexisting a = .excluded := by
  decide

/-- US indicia of art. 11 n.º 3. -/
inductive Indicium
  | usCitizenOrResident
  | usBirthplace
  | usAddress
  | usPhone
  | standingTransferToUs
  | poaToUsAddress
  | holdMailOnlyAddress
  deriving DecidableEq, Repr

/-- Curing documents of art. 11 n.º 6. -/
structure Cure where
  w8 : Bool
  nonUsPassport : Bool
  renunciationOrExplanation : Bool
  documentaryEvidence : Bool

/-- Source: DL 64/2016 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Whether the documents held cure one indicium: a) birthplace needs W-8 and non-US ID and renunciation; b) address, sole US phones, standing instructions need W-8 and documentary evidence; c) power of attorney, hold-mail address, US phone with a non-US phone need W-8 or documentary evidence; US citizenship/residence has no cure. -/
def cures (onlyUsPhones : Bool) (c : Cure) : Indicium → Bool
  | .usCitizenOrResident => false
  | .usBirthplace => c.w8 && c.nonUsPassport && c.renunciationOrExplanation
  | .usAddress | .standingTransferToUs => c.w8 && c.documentaryEvidence
  | .usPhone => if onlyUsPhones then c.w8 && c.documentaryEvidence else c.w8 || c.documentaryEvidence
  | .poaToUsAddress | .holdMailOnlyAddress => c.w8 || c.documentaryEvidence

/-- Source: DL 64/2016 [anexo] art. 11 n.º 5 (vigor 1900-01-01). An account with an indicium found (or associated by change of circumstances) is reportable unless every indicium is cured under n.º 6. -/
def reportableByIndicia (found : List Indicium) (onlyUsPhones : Bool) (c : Cure) : Bool :=
  found.any (fun i => !cures onlyUsPhones c i)

/-- Source: DL 64/2016 [anexo] art. 11 n.º 8 (vigor 1900-01-01). The paper search of n.º 9 is required for high-value accounts unless the electronic database records all six fields, or (n.º 14) QI/WP/WT documentation was previously obtained. -/
def paperSearchRequired (dbRecordsAllSixFields qiDocumentation : Bool) : Bool :=
  !dbRecordsAllSixFields && !qiDocumentation

/-- Source: DL 64/2016 [anexo] art. 11 n.º 14 (vigor 1900-01-01). The electronic search of n.º 3 for lower-value accounts is not required when QI/WP/WT documentation was previously obtained; high-value accounts are always searched electronically (n.º 7). -/
def electronicSearchRequired (cat : IndCategory) (qiDocumentation : Bool) : Bool :=
  match cat with
  | .excluded => false
  | .lowerValue => !qiDocumentation
  | .highValue => true

/-- Source: DL 64/2016 [anexo] art. 11 n.º 12 (vigor 1900-01-01). Reportability of a pre-existing individual account: indicia (n.os 4, 5, 11, 12) for lower and high value, plus the relationship manager's actual knowledge for high value (n.º 10). -/
def reportablePreexisting (cat : IndCategory) (found : List Indicium) (onlyUsPhones : Bool) (c : Cure)
    (managerKnowsSpecifiedUsPerson : Bool) : Bool :=
  match cat with
  | .excluded => false
  | .lowerValue => reportableByIndicia found onlyUsPhones c
  | .highValue => managerKnowsSpecifiedUsPerson || reportableByIndicia found onlyUsPhones c

/-- Source: DL 64/2016 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Deadline for the electronic review of lower-value accounts. -/
def lowerValueReviewDeadline : Date := ⟨2016, 6, 30⟩

/-- Source: DL 64/2016 [anexo] art. 11 n.º 13 a) (vigor 1900-01-01). Accounts of high value on 2014-06-30 must be reviewed by 30 June 2015. -/
def highValue2014Deadline : Date := ⟨2015, 6, 30⟩

/-- Source: DL 64/2016 [anexo] art. 11 n.º 13 a) (vigor 1900-01-01). First year reported: 2014 if identified by 2014-12-31, 2015 if identified from 2015-01-01 to 2015-06-30; later identification falls outside the paragraph. -/
def firstReportedYear2014Cohort (identified : Date) : Option Nat :=
  if identified ≤ (⟨2014, 12, 31⟩ : Date) then some 2014
  else if identified ≤ (⟨2015, 6, 30⟩ : Date) then some 2015
  else none

/-- Source: DL 64/2016 [anexo] art. 11 n.º 13 b) (vigor 1900-01-01). Accounts that become high value on 31 December of year `y` (≥ 2015): procedures due within six months, i.e. by 30 June of `y + 1`. -/
def laterHighValueDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: DL 64/2016 [anexo] art. 11 n.º 15 (vigor 1900-01-01). An identified account stays reportable in later years unless the holder ceases to be a specified US person; a) iv deposit accounts are not carried over. -/
def reportableInLaterYear (identifiedYear year : Nat) (isIvDepositAccount stillSpecifiedUsPerson : Bool) : Bool :=
  decide (identifiedYear ≤ year) && !isIvDepositAccount && stillSpecifiedUsPerson

/-- Source: DL 64/2016 [anexo] art. 11 n.º 13 c) (vigor 1900-01-01). The n.os 7 to 12 procedures are applied once; later years only the relationship-manager inquiry of n.º 10 is repeated. -/
def highValueProceduresDueInYear (firstApplicationDone : Bool) : Bool × Bool :=
  (!firstApplicationDone, true)

theorem citizenship_never_cured (o : Bool) (c : Cure) (l : List Indicium) :
    reportableByIndicia (.usCitizenOrResident :: l) o c = true := by
  simp [reportableByIndicia, cures]

/-- The same US phone needs both documents when it is the only phone, either when a non-US phone also exists. -/
theorem phone_cure_depends_on_other_phone :
    let c : Cure := ⟨true, false, false, false⟩
    reportableByIndicia [.usPhone] true c = true ∧ reportableByIndicia [.usPhone] false c = false := by
  decide

theorem first_year_boundaries :
    firstReportedYear2014Cohort ⟨2014, 12, 31⟩ = some 2014 ∧
    firstReportedYear2014Cohort ⟨2015, 1, 1⟩ = some 2015 ∧
    firstReportedYear2014Cohort ⟨2015, 7, 1⟩ = none := by
  decide

/-! ## Art. 12: new individual accounts -/

/-- Source: DL 64/2016 [anexo] art. 12 n.º 1 (vigor 2017-08-25). New account: opened or subscribed on or after 1 July 2014. -/
def isNewAccount (opened : Date) : Bool := decide ((⟨2014, 7, 1⟩ : Date) ≤ opened)

theorem new_preexisting_disjoint (opened : Date) (s : Bool) :
    !(isNewAccount opened && isPreexistingAccount opened s) = true := by
  simp only [isNewAccount, isPreexistingAccount]
  by_cases h : (⟨2014, 7, 1⟩ : Date) ≤ opened
  · have h2 : ¬ opened ≤ (⟨2014, 6, 30⟩ : Date) := by
      show ¬ opened.key ≤ _
      have h' : (⟨2014, 7, 1⟩ : Date).key ≤ opened.key := h
      simp only [Date.key] at *; omega
    simp [h2]
  · simp [h]

/-- Source: DL 64/2016 [anexo] art. 12 n.º 2 (vigor 2017-08-25). Deposit accounts and cash-value insurance contracts are excluded while no year-end balance exceeded USD 50 000. -/
def newExcluded (kind : IndKind) (isInsuranceNotAnnuity : Bool) (yearEndBalances : List Cents) : Bool :=
  (kind == .depository || (kind == .cashValueInsuranceOrAnnuity && isInsuranceNotAnnuity))
  && yearEndBalances.all (fun b => decide (b ≤ usd50k))

/-- Source: DL 64/2016 [anexo] art. 12 n.º 3 (vigor 2017-08-25). Self-certification is due at opening, or within 90 days of the end of the year `y` in which the account ceased to be excluded. -/
def selfCertDeadline (opened : Date) (ceasedExcludedInYear : Option Nat) : Date :=
  match ceasedExcludedInYear with
  | none => opened
  | some y => (⟨y, 12, 31⟩ : Date).addDays 90

/-- Source: DL 64/2016 [anexo] art. 12 n.º 3 (vigor 2017-08-25). For the self-certification, a US citizen is a US tax resident even if also resident elsewhere. -/
def usResidentForSelfCert (usCitizen usTaxResident : Bool) : Bool := usCitizen || usTaxResident

/-- Source: DL 64/2016 [anexo] art. 12 n.º 4 (vigor 2017-08-25). A non-excluded new account is reportable when the self-certification shows US residence; n.º 5: after a change of circumstances making it unreliable, a new valid self-certification governs, and failing one the account is reportable. -/
def newIndividualReportable (excluded selfCertUsResident changeMakesUnreliable : Bool)
    (newSelfCertUsResident : Option Bool) : Bool :=
  if excluded then false
  else if changeMakesUnreliable then newSelfCertUsResident.getD true
  else selfCertUsResident

theorem selfCert_deadline_2016 : selfCertDeadline ⟨2015, 1, 1⟩ (some 2016) = ⟨2017, 3, 31⟩ := by decide

theorem no_new_selfcert_reportable (s : Bool) : newIndividualReportable false s true none = true := rfl

/-! ## Art. 13: pre-existing entity accounts -/

structure PreexistingEntity where
  balance20140630 : Cents
  /-- Highest balance at 31 December of 2015 or any later year so far. -/
  laterYearEndMax : Cents

/-- Source: DL 64/2016 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Excluded: balance not above USD 250 000 on 2014-06-30, while it does not exceed USD 1 000 000 (read at year-end). -/
def entityExcluded (e : PreexistingEntity) : Bool :=
  decide (e.balance20140630 ≤ usd250k) && decide (e.laterYearEndMax ≤ usd1M)

/-- Source: DL 64/2016 [anexo] art. 13 n.º 2 (vigor 1900-01-01). Accounts under review: above USD 250 000 on 2014-06-30, or not above then but above USD 1 000 000 on 31 December 2015 or later. -/
def entityReviewed (e : PreexistingEntity) : Bool :=
  decide (e.balance20140630 > usd250k)
  || (decide (e.balance20140630 ≤ usd250k) && decide (e.laterYearEndMax > usd1M))

theorem entity_excluded_xor_reviewed (e : PreexistingEntity) : entityExcluded e = !entityReviewed e := by
  simp only [entityExcluded, entityReviewed]
  by_cases h1 : e.balance20140630 ≤ usd250k <;> by_cases h2 : e.laterYearEndMax ≤ usd1M <;>
    simp_all <;> omega

/-- Alternative reading of n.º 1: the exclusion is lost as soon as the balance exceeds USD 1 000 000 at any moment. -/
def entityExcludedAnyTime (e : PreexistingEntity) (maxEver : Cents) : Bool :=
  decide (e.balance20140630 ≤ usd250k) && decide (maxEver ≤ usd1M)

theorem entity_gap_under_anytime_reading :
    let e : PreexistingEntity := ⟨usd250k, usd1M⟩
    entityExcludedAnyTime e (usd1M + 1) = false ∧ entityReviewed e = false := by
  decide

/-- Facts used by the art. 13 n.º 4 procedures. -/
structure EntityFacts where
  /-- a) information indicates a specified US person (e.g. US place of organisation or address). -/
  usIndicia : Bool
  selfCertNotSpecifiedUs : Bool
  reasonablyDeterminedNotSpecifiedUs : Bool
  /-- The entity is a US person (cured as not specified). -/
  isUsPerson : Bool
  /-- b) a non-US entity that is a financial institution (by information or GIIN list). -/
  isFinancialInstitution : Bool
  /-- c) i) Portuguese or partner-jurisdiction FI. -/
  ptOrPartnerFi : Bool
  /-- c) ii) treated by the IRS as non-participating. -/
  treatedAsNpfiByIrs : Bool
  /-- c) iii) declaration of certified deemed-compliant FFI or exempt beneficial owner. -/
  certifiedDeemedCompliantOrExemptBo : Bool
  /-- c) iii) GIIN of a participating / registered deemed-compliant FFI is on the IRS list. -/
  giinListed : Bool
  /-- d) ii) passive NFFE. -/
  passiveNffe : Bool
  /-- d) iii-iv) some controlling person is a US citizen or resident. -/
  controllingPersonUs : Bool

inductive EntityOutcome
  | notReportable
  | usReportable
  /-- Not reportable, but total payments to it are reported for 2015 and 2016. -/
  | npfiPayments
  deriving DecidableEq, Repr

/-- Source: DL 64/2016 [anexo] art. 13 n.º 4 (vigor 1900-01-01). Outcome for a reviewed pre-existing entity account (also n.º 3): a) specified US person unless self-certified or reasonably determined otherwise; b)-c) FIs, NPFI payment reporting; d) passive NFFE with a US controlling person. -/
def entityOutcome (f : EntityFacts) : EntityOutcome :=
  if f.usIndicia && !f.selfCertNotSpecifiedUs && !f.reasonablyDeterminedNotSpecifiedUs then .usReportable
  else if f.isUsPerson then .notReportable
  else if f.isFinancialInstitution then
    if f.ptOrPartnerFi then (if f.treatedAsNpfiByIrs then .npfiPayments else .notReportable)
    else if f.certifiedDeemedCompliantOrExemptBo || f.giinListed then .notReportable
    else .npfiPayments
  else if f.passiveNffe && f.controllingPersonUs then .usReportable
  else .notReportable

/-- Source: DL 64/2016 [anexo] art. 13 n.º 3 (vigor 1900-01-01). Years for which payments to non-participating FIs are reported. -/
def npfiPaymentYears : List Nat := [2015, 2016]

inductive ControllerInfoSource
  | amlRecords
  | selfCertification
  deriving DecidableEq, Repr

/-- Source: DL 64/2016 [anexo] art. 13 n.º 4 d) iii (vigor 1900-01-01). Controlling persons' US status is taken from AML records if the balance does not exceed USD 1 000 000, from a self-certification otherwise. -/
def controllerInfoSource (balance : Cents) : ControllerInfoSource :=
  if balance ≤ usd1M then .amlRecords else .selfCertification

/-- Source: DL 64/2016 [anexo] art. 13 n.º 5 (vigor 1900-01-01). Review deadline: 30 June 2016 for accounts above USD 250 000 on 2014-06-30; otherwise six months after 31 December of the year `y` the balance exceeded USD 1 000 000. -/
def entityReviewDeadline (e : PreexistingEntity) (yearExceeded : Nat) : Date :=
  if e.balance20140630 > usd250k then ⟨2016, 6, 30⟩ else ⟨yearExceeded + 1, 6, 30⟩

/-- Source: DL 64/2016 [anexo] art. 13 n.º 6 (vigor 1900-01-01). A change of circumstances making the documentation unreliable requires the status to be determined again under n.º 4. -/
def mustRedetermine (changeMakesDocsUnreliable : Bool) : Bool := changeMakesDocsUnreliable

/-! ## Art. 15: NFFE -/

/-- Source: DL 64/2016 [anexo] art. 15 n.º 1 (vigor 1900-01-01). NFFE: a non-US entity that is not an FFI under the Treasury Regulations or is covered by n.º 3 j), or a non-US entity constituted in Portugal or a partner jurisdiction that is not an FI. -/
def isNffe (nonUsEntity ffiUnderTreasuryRegs coveredBy3j constitutedPtOrPartner isFi : Bool) : Bool :=
  nonUsEntity && (!ffiUnderTreasuryRegs || coveredBy3j || (constitutedPtOrPartner && !isFi))

/-- Inputs of the active-NFFE tests (n.º 3). -/
structure ActiveTests where
  passiveIncome : Int
  grossIncome : Int
  passiveAssets : Int
  totalAssets : Int
  regularlyTradedOrRelated : Bool
  usTerritoryAllOwnersResident : Bool
  governmentalOrInternational : Bool
  holdingOfNonFiSubsidiaries : Bool
  presentsAsInvestmentFund : Bool
  startUpInvestingInNonFiBusiness : Bool
  fullMonthsSinceConstitution : Nat
  notFiLastFiveYears : Bool
  liquidatingOrReorganising : Bool
  financingRelatedNonFiOnly : Bool
  groupMainlyNonFi : Bool
  exceptedNffe : Bool
  /-- j) i) to v). -/
  nonProfitConditions : List Bool

/-- Source: DL 64/2016 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Active NFFE: any of criteria a) to j); a) less than 50 % passive income and less than 50 % passive assets; f) start-up only within 24 months; j) all five non-profit conditions. -/
def isActiveNffe (t : ActiveTests) : Bool :=
  (decide (2 * t.passiveIncome < t.grossIncome) && decide (2 * t.passiveAssets < t.totalAssets))
  || t.regularlyTradedOrRelated
  || t.usTerritoryAllOwnersResident
  || t.governmentalOrInternational
  || (t.holdingOfNonFiSubsidiaries && !t.presentsAsInvestmentFund)
  || (t.startUpInvestingInNonFiBusiness && decide (t.fullMonthsSinceConstitution < 24))
  || (t.notFiLastFiveYears && t.liquidatingOrReorganising)
  || (t.financingRelatedNonFiOnly && t.groupMainlyNonFi)
  || t.exceptedNffe
  || (t.nonProfitConditions.length == 5 && t.nonProfitConditions.all id)

/-- Source: DL 64/2016 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Passive NFFE, literal text: an NFFE that is (a) not active, «ou» (b) not a withholding foreign partnership/trust. -/
def isPassiveNffeLiteral (nffe active withholdingPartnershipOrTrust : Bool) : Bool :=
  nffe && (!active || !withholdingPartnershipOrTrust)

/-- Source: DL 64/2016 [anexo] art. 15 n.º 2 (vigor 1900-01-01), with «e» in place of «ou»: neither
active nor a withholding partnership/trust. This is the rule, since art. 13 n.º 4 d) ii) treats
active and passive as alternatives. -/
def isPassiveNffeIntended (nffe active withholdingPartnershipOrTrust : Bool) : Bool :=
  nffe && !active && !withholdingPartnershipOrTrust

/-- Finding: the «ou» between a) and b) of art. 15 n.º 2 should be «e». Taken alone, that word would
also cover an active NFFE that is not a withholding partnership/trust; the rule does not. -/
theorem passive_literal_includes_active :
    isPassiveNffeLiteral true true false = true ∧ isPassiveNffeIntended true true false = false := by
  decide

/-- What the wrong «ou» would change in the art. 13 n.º 4 d) procedure for an active NFFE with a US
controlling person. It is not an effect of the law: art. 13 n.º 4 d) ii) sets active NFFEs apart, so
the account is not reportable. -/
theorem passive_literal_changes_art13_outcome :
    let f (p : Bool) : EntityFacts := ⟨false, false, false, false, false, false, false, false, false, p, true⟩
    entityOutcome (f (isPassiveNffeLiteral true true false)) = .usReportable ∧
    entityOutcome (f (isPassiveNffeIntended true true false)) = .notReportable := by
  decide

theorem half_passive_income_fails_a :
    (decide (2 * (50 : Int) < 100) && decide (2 * (0 : Int) < 100)) = false := by decide

/-! ## Art. 17: other obligations -/

/-- Source: DL 64/2016 [anexo] art. 17 a) (vigor 1900-01-01). The FI must communicate to the AT its IRS registration and GIIN once registered. -/
def mustCommunicateGiin (registeredWithIrs : Bool) : Bool := registeredWithIrs

/-- Source: DL 64/2016 [anexo] art. 17 b) (vigor 1900-01-01). Electronic reporting of US reportable accounts to the AT by 31 July of each year. -/
def art17bDeadline (filingYear : Nat) : Date := ⟨filingYear, 7, 31⟩

/-- Source: DL 64/2016 [anexo] art. 17 c) (vigor 1900-01-01). For 2015 and 2016 only, names of and payments to NPFIs are reported by 31 July of the following year, if payments were made. -/
def npfiNamesDeadline (year : Nat) (paidNpfis : Bool) : Option Date :=
  if year ∈ npfiPaymentYears && paidNpfis then some ⟨year + 1, 7, 31⟩ else none

/-- Source: DL 64/2016 [anexo] art. 17 d) (vigor 1900-01-01). Withholding rate on US-source withholdable payments to NPFIs: 30 %. -/
def withholdingRate : Rate := 30000

/-- Source: DL 64/2016 [anexo] art. 17 d) (vigor 1900-01-01). A QI with primary withholding responsibility, a withholding foreign partnership or trust withholds 30 % of a US-source withholdable payment to an NPFI (exact, units of 10⁻⁵ cent). -/
def withholdingDue (qiPrimary wp wt payeeNpfi usSourceWithholdable : Bool) (amount : Cents) : Int :=
  if (qiPrimary || wp || wt) && payeeNpfi && usSourceWithholdable then scaled amount withholdingRate else 0

/-- Source: DL 64/2016 [anexo] art. 17 e) (vigor 1900-01-01). Other FIs paying, or intermediating, a US-source withholdable payment to an NPFI must give the immediate payer the information needed for withholding and reporting. -/
def mustInformPayer (qiPrimary wp wt payeeNpfi usSourceWithholdable paysOrIntermediates : Bool) : Bool :=
  !(qiPrimary || wp || wt) && payeeNpfi && usSourceWithholdable && paysOrIntermediates

/-- Exactly one of d) and e) applies to an FI paying a US-source withholdable payment to an NPFI. -/
theorem withhold_xor_inform (q p t : Bool) (amount : Cents) (hpos : 0 < amount) :
    (withholdingDue q p t true true amount ≠ 0) = !(mustInformPayer q p t true true true) := by
  have : amount * 30000 ≠ 0 := by unfold Cents at *; omega
  cases q <;> cases p <;> cases t <;> simp [withholdingDue, mustInformPayer, scaled, withholdingRate, this]

theorem npfi_names_only_2015_2016 (y : Nat) (h : y ≠ 2015 ∧ y ≠ 2016) (b : Bool) :
    npfiNamesDeadline y b = none := by
  simp [npfiNamesDeadline, npfiPaymentYears, h.1, h.2]

end Law.Acts.Varios.P1788
