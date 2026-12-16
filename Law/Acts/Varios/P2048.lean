import Law.Common

/-!
# Varios batch 2048: Madeira and Azores regional decrees

DLR 28-A/1999/M arts. 16, 29; DLR 6/2006/M arts. 2, 4, 11, 15; DLR 33/2006/M art. 6; DLR 8/2012/A arts. 6, 14,
15, 17; DLR 34/2012/M arts. 6, 11, 17-A; DLR 1/2013/A arts. 12, 14, 18; DLR 35/2016/M arts. 4, 8;
DLR 7/2019/M arts. 3, 5; DLR 20/2021/A arts. 3, 4, 5.

## Articles formalized
* DLR 28-A/1999/M (IDE-RAM) art. 16 n.ºs 2, 4 (pool for the fiscal único, three-year mandate renewable once),
  art. 29 n.ºs 2, 3 (budget approval by both secretaries, accounts due 31 March of the following year).
* DLR 6/2006/M (CARAM, E. P. E.) art. 2 n.º 2 (registration within 90 days of publication, fee-exempt), art. 4
  (capital, 50 % paid up, remainder within four years of registration, increase/reduction by CGR), art. 11 n.º 2
  (plans by 30 November with the fiscal organ's opinion), art. 15 (transition of staff, three-year option for an
  individual contract, one-year renewable secondments).
* DLR 8/2012/A art. 6 n.ºs 5, 6 (coordinator's teaching-load reduction with floors, four-hour cap), art. 14
  (school eviction periods for cases and contacts), art. 15 n.ºs 2, 4 (end of eviction, 48-hour report), art. 17
  (90-day regulation term).
* DLR 34/2012/M art. 11 (60-day term for the ISSM statutes), art. 17-A (20 % / 12 % supplement on TRU level 19,
  12 times a year).
* DLR 1/2013/A art. 12 n.º 2 (three-year board mandates), art. 14 (composition and mandates of the strategic
  council), art. 18 (causes of cessation, three-year cooling-off).
* DLR 35/2016/M art. 4 n.º 4 (substitution order of the Inspetor Regional), art. 8 (posts in the annex map).
* DLR 7/2019/M art. 3 (points for nurses 2004 onwards), art. 5 (phasing of increments and arrears).
* DLR 20/2021/A art. 3 n.º 1 i), m) (10 working days, 30 days), art. 4 n.ºs 2, 4 (60 days), art. 5 n.ºs 1, 3, 6
  (two-thirds election, ineligibilities, pay).

## Modelling choices and readings
* "N dias a contar de / seguintes a" a date: the date is not counted (last day = date + N). "N anos a contar de":
  same calendar day N years later (`addYears`). Working days are given as an input count (no holiday calendar).
* Entry into force: DLR 6/2006/M art. 17 and DLR 34/2012/M [decreto] art. 4 (read in this session) both say "no dia
  seguinte ao da sua publicação". DLR 34/2012/M art. 11 is in an amended wording (vigor 2016-07-16), so its trigger
  is a parameter; the original entry-into-force date is given as `issmOriginalEntryIntoForce`.
* DLR 8/2012/A art. 6 n.º 5: "duas horas ... por cada 500 alunos" is read as 2 hours per complete block of 500
  students; the base teaching load is an input. Floors: 21 h (pré-escolar, 1.º ciclo), 18 h otherwise.
* Art. 14: times are whole hours or days since the event the text names. "Quatro semanas" = 28 days. Typhoid: the
  authority's declaration when analyses stay positive is read as an alternative way out (no 28-day condition).
  Hepatitis A is ambiguous («pelo menos durante sete dias ... ou até ao desaparecimento da icterícia, quando
  presente»); both readings are encoded and `hepA_readings_differ` gives the cases where they differ.
* DLR 1/2013/A art. 14: n.º 4 («Para além do presidente ... representam o Governo Regional outras entidades») is read
  as counting the president among the 7 government representatives; the government has a majority either way
  (`gov_majority_both_readings`).
* DLR 7/2019/M art. 3: points are tenths (1,5 points = 15). n.º 4 ("desde a última alteração ... e antes do ano de
  2018") is read as a window: years strictly after the year of the last change and before 2018. n.º 2 runs "até à
  alteração dos Estatutos": the year of that amendment is an optional input. n.º 7 and n.º 8 together: a year
  qualifies iff it is the entry year or suspensive absences are at most 6 months (`year_qualifies_iff`).
* Art. 5: increments as `Rate` share of the increment, by month index `year*12 + month`.
* DLR 20/2021/A art. 5 n.º 1: "maioria de dois terços" does not say of what; the base (deputies present or in office)
  is an input; `twoThirds_base_matters` shows the readings differ.

## Findings
None.

## Notes (not findings)
* DLR 28-A/1999/M art. 16 n.º 3 is a fragment («Atendendo ao grau de complexidade e exigência inerente ao exercício
  do cargo.») with no main clause: the heading announces "remuneração" but no remuneration rule is stated. Left out.
* DLR 28-A/1999/M art. 29 n.º 3 still requires the opinion of the «comissão de fiscalização», while art. 16 (wording
  of 2015) makes the fiscal único the control organ; arts. 17 to 20 of the act in the DB still speak of the commission
  too. A stale reference in a mixed-version DB text; the opinion is modelled as a generic fiscal-organ opinion.
* DLR 6/2006/M art. 4: 50 % of 1 250 000 € is exactly the 625 000 € remainder (`remainder_consistent`).
* DLR 34/2012/M art. 6 lists three members («presidente, vice-presidente e um vogal») against two grades
  («respetivamente, ... de 1.º grau e de 2.º grau»): a drafting slip in "respetivamente"; triaged organisational.
* DLR 35/2016/M art. 8: the annex map gives 1 superior post of 1.º grau and 2 intermediate posts of 1.º grau.
* DLR 8/2012/A art. 19 (read): the act takes effect for the school year 2015/2016; art. 17's 90-day term is counted
  from publication (2012-03-16) as the text says.

## Left out
Competences and organisation: DLR 28-A/1999/M art. 16 n.ºs 1, 3, art. 29 n.º 1; DLR 6/2006/M art. 4 n.ºs 3, 4,
art. 11 n.º 1; DLR 8/2012/A art. 6 n.ºs 1 to 4, 7, art. 15 n.ºs 1, 3; DLR 1/2013/A art. 12 n.º 1, art. 14 n.ºs 1, 2,
7; DLR 35/2016/M art. 4 n.ºs 1 to 3; DLR 20/2021/A art. 3 other alíneas, art. 4 n.ºs 1, 3, art. 5 n.ºs 2, 4, 5, 7, 8.
Triaged: DLR 33/2006/M art. 6, DLR 34/2012/M art. 6.
-/

namespace Law.Acts.Varios.P2048

open Law

/-! ## Helpers -/

/-- The same calendar day `k` years later (29 February maps to 28 February in a common year). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-! ## DLR 28-A/1999/M (IDE-RAM) -/

/-- Pools from which the fiscal único may be chosen. -/
inductive FiscalPool where
  | cmvmAuditor | roc
  deriving DecidableEq, Repr

/-- Source: DLR 28-A/1999/M [anexo] art. 16 n.º 2 (vigor 2015-08-14). The fiscal único is drawn from CMVM-registered
auditors; a ROC (or SROC) only when choosing from the CMVM pool «não se mostrar adequado». -/
def fiscalPoolAllowed (cmvmPoolAdequate : Bool) : FiscalPool → Bool
  | .cmvmAuditor => true
  | .roc => !cmvmPoolAdequate

/-- Source: DLR 28-A/1999/M [anexo] art. 16 n.º 4 (vigor 2015-08-14). Mandate of three years. -/
def fiscalMandateYears : Nat := 3

/-- Source: DLR 28-A/1999/M [anexo] art. 16 n.º 4 (vigor 2015-08-14). The `k`-th consecutive mandate (k ≥ 1) is
lawful only for k ≤ 2: renewable «uma única vez». -/
def fiscalMandateAllowed (k : Nat) : Bool := decide (1 ≤ k) && decide (k ≤ 2)

/-- Source: DLR 28-A/1999/M [anexo] art. 16 n.º 4 (vigor 2015-08-14). End of a mandate started on `start`. -/
def fiscalMandateEnd (start : Date) : Date := addYears start fiscalMandateYears

/-- Any lawful sequence of mandates totals at most six years. -/
theorem fiscal_tenure_le_six (k : Nat) (h : fiscalMandateAllowed k = true) :
    k * fiscalMandateYears ≤ 6 := by
  simp [fiscalMandateAllowed] at h
  unfold fiscalMandateYears; omega

/-- Source: DLR 28-A/1999/M [anexo] art. 29 n.º 2 (vigor 1900-01-01). The annual budget needs the prior approval of
the supervising secretary and of the finance secretary. -/
def budgetApproved (tutelaApproves financeApproves : Bool) : Bool := tutelaApproves && financeApproves

/-- Source: DLR 28-A/1999/M [anexo] art. 29 n.º 3 (vigor 1900-01-01). Report and accounts of year `y` are submitted
by 31 March of `y + 1`, both for approval and to the Tribunal de Contas. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-- Source: DLR 28-A/1999/M [anexo] art. 29 n.º 3 (vigor 1900-01-01). Submission is timely when on or before the
deadline and accompanied by the fiscal organ's report and opinion. -/
def accountsSubmissionValid (y : Nat) (submitted : Date) (withFiscalOpinion : Bool) : Bool :=
  decide (submitted ≤ accountsDeadline y) && withFiscalOpinion

/-! ## DLR 6/2006/M (CARAM, E. P. E.) -/

/-- Source: DLR 6/2006/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Date of publication of the decree. -/
def caramPublication : Date := ⟨2006, 3, 14⟩

/-- Source: DLR 6/2006/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Commercial registration, ex officio and exempt from
fees, within the 90 days following publication. -/
def caramRegistrationDeadline : Date := caramPublication.addDays 90

/-- Source: DLR 6/2006/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Fees and emoluments due on the registration. -/
def caramRegistrationFee : Cents := 0

/-- The registration had to be made by 12 June 2006. -/
theorem caram_registration_deadline : caramRegistrationDeadline = ⟨2006, 6, 12⟩ := by decide +kernel

/-- Source: DLR 6/2006/M [corpo] art. 4 n.º 1 (vigor 1900-01-01). Statutory capital: 1 250 000 €. -/
def caramCapital : Cents := 125000000

/-- Source: DLR 6/2006/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). Share of the capital paid up: 50 %. -/
def caramPaidUpRate : Rate := 50000

/-- Source: DLR 6/2006/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). Remainder to pay in cash: 625 000 €. -/
def caramRemainder : Cents := 62500000

/-- The remainder stated in n.º 2 is exactly the unpaid 50 % of the capital stated in n.º 1. -/
theorem remainder_consistent :
    scaled caramCapital (100000 - caramPaidUpRate) = caramRemainder * 100000 := by decide

/-- Source: DLR 6/2006/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). Last day to pay the remainder: four years from the
definitive registration. -/
def caramRemainderDeadline (definitiveRegistration : Date) : Date := addYears definitiveRegistration 4

/-- Source: DLR 6/2006/M [corpo] art. 4 n.º 2 (vigor 1900-01-01). A payment of the remainder is lawful when in cash
and on or before the deadline (one or more instalments). -/
def caramRemainderPaymentValid (definitiveRegistration paid : Date) (inCash : Bool) : Bool :=
  inCash && decide (paid ≤ caramRemainderDeadline definitiveRegistration)

/-- Source: DLR 6/2006/M [corpo] art. 4 n.º 5 (vigor 1900-01-01). Capital may be increased or reduced only by
deliberation of the Conselho do Governo Regional. -/
def caramCapitalChangeValid (cgrDeliberation : Bool) : Bool := cgrDeliberation

/-- Source: DLR 6/2006/M [corpo] art. 11 n.º 2 (vigor 1900-01-01). Financial plans are sent for approval, with the
fiscal organ's opinion, by 30 November of each year. -/
def caramPlansDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

/-- Source: DLR 6/2006/M [corpo] art. 11 n.º 2 (vigor 1900-01-01). Plans sent in year `y` are valid when on time and
with the fiscal organ's opinion. -/
def caramPlansValid (y : Nat) (sent : Date) (withFiscalOpinion : Bool) : Bool :=
  decide (sent ≤ caramPlansDeadline y) && withFiscalOpinion

/-- Source: DLR 6/2006/M [corpo] art. 17 (vigor 1900-01-01). Entry into force: day after publication. -/
def caramEntryIntoForce : Date := caramPublication.addDays 1

/-- Staff of the Divisão de Matadouros at entry into force. -/
inductive MatadouroStaff where
  | fixedTermContract | civilServant
  deriving DecidableEq, Repr

/-- Where each kind of staff goes on entry into force. -/
inductive Destination where
  | caramSameSituation | regionalSecretariatQuadro
  deriving DecidableEq, Repr

/-- Source: DLR 6/2006/M [corpo] art. 15 n.ºs 1, 2 (vigor 1900-01-01). Fixed-term workers move to CARAM keeping their
situation; civil servants move to a quadro of the regional secretariat. -/
def transitDestination : MatadouroStaff → Destination
  | .fixedTermContract => .caramSameSituation
  | .civilServant => .regionalSecretariatQuadro

/-- Source: DLR 6/2006/M [corpo] art. 15 n.º 3 (vigor 1900-01-01). Last day for a civil servant's written option for
an individual employment contract: three years from entry into force. -/
def contractOptionDeadline : Date := addYears caramEntryIntoForce 3

/-- Source: DLR 6/2006/M [corpo] art. 15 n.º 3 (vigor 1900-01-01). The option is valid when made by a civil servant
of n.º 2, in writing to the agriculture member, within the term. -/
def contractOptionValid (staff : MatadouroStaff) (declared : Date) (inWriting : Bool) : Bool :=
  staff == .civilServant && inWriting && decide (declared ≤ contractOptionDeadline)

theorem contract_option_deadline : contractOptionDeadline = ⟨2009, 3, 15⟩ := by decide +kernel

/-- Source: DLR 6/2006/M [corpo] art. 15 n.º 5 (vigor 1900-01-01). Each commission or requisition period at CARAM is
at most one year (in months), renewable without limit. -/
def secondmentPeriodValid (months : Nat) : Bool := decide (0 < months) && decide (months ≤ 12)

/-- Source: DLR 6/2006/M [corpo] art. 15 n.º 5 (vigor 1900-01-01). Any number of valid periods is lawful. -/
def secondmentChainValid (periods : List Nat) : Bool := periods.all secondmentPeriodValid

/-- Unlimited renewal: ten consecutive one-year periods are lawful. -/
theorem secondment_unlimited : secondmentChainValid (List.replicate 10 12) = true := by decide

/-! ## DLR 8/2012/A (school health) -/

/-- Teaching levels distinguished by art. 6 n.º 5. -/
inductive TeachLevel where
  | preEscolarOr1Ciclo | other
  deriving DecidableEq, Repr

/-- Source: DLR 8/2012/A [corpo] art. 6 n.º 5 (vigor 1900-01-01). Weekly teaching-load floor: 21 h (pré-escolar and
1.º ciclo), 18 h in the other cycles. -/
def teachingFloor : TeachLevel → Nat
  | .preEscolarOr1Ciclo => 21
  | .other => 18

/-- Source: DLR 8/2012/A [corpo] art. 6 n.º 5 (vigor 1900-01-01). Reduction of two hours per complete block of 500
students. -/
def coordinatorReduction (students : Nat) : Nat := 2 * (students / 500)

/-- Source: DLR 8/2012/A [corpo] art. 6 n.º 5 (vigor 1900-01-01). Coordinator's teaching load: base minus the
reduction, never below the floor (a base already below the floor is not raised). -/
def coordinatorTeachingHours (lvl : TeachLevel) (base students : Nat) : Nat :=
  base - min (coordinatorReduction students) (base - teachingFloor lvl)

theorem coordinator_hours_floor (lvl : TeachLevel) (base students : Nat) :
    min base (teachingFloor lvl) ≤ coordinatorTeachingHours lvl base students ∧
    coordinatorTeachingHours lvl base students ≤ base := by
  unfold coordinatorTeachingHours; omega

/-- Source: DLR 8/2012/A [corpo] art. 6 n.º 6 (vigor 1900-01-01). Team members are spared non-teaching tasks up to a
maximum of four hours. -/
def teamMemberSparedHours (requested : Nat) : Nat := min requested 4

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 a) (vigor 1900-01-01). Diphtheria case: two negative swabs at least
24 h apart, after 24 h without antimicrobial treatment. -/
def diphtheriaCaseMayReturn (twoNegatives : Bool) (gapHours hoursOffTreatment : Nat) : Bool :=
  twoNegatives && decide (24 ≤ gapHours) && decide (24 ≤ hoursOffTreatment)

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 b) (vigor 1900-01-01). Scarlet fever / group A strep: until clinical
cure, but ends on a negative swab, or 24 h after the start of correct antibiotics certified by a doctor. -/
def scarletMayReturn (clinicalCure negativeSwab certifiedAntibiotic : Bool) (hoursOnAntibiotic : Nat) : Bool :=
  clinicalCure || negativeSwab || (certifiedAntibiotic && decide (24 ≤ hoursOnAntibiotic))

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 c) (vigor 1900-01-01). Typhoid/paratyphoid: at least 28 days after
onset and three negative stool tests at least 24 h apart, not before 48 h off antibiotics; or, when tests remain
positive, a declaration of the health authority. -/
def typhoidMayReturn (daysSinceOnset : Nat) (threeNegatives : Bool) (minGapHours hoursOffTherapy : Nat)
    (testsStillPositive authorityDeclaration : Bool) : Bool :=
  (decide (28 ≤ daysSinceOnset) && threeNegatives && decide (24 ≤ minGapHours) && decide (48 ≤ hoursOffTherapy))
  || (testsStillPositive && authorityDeclaration)

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 d) (vigor 1900-01-01). Hepatitis A, reading A: at least seven days
and, when jaundice is present, also until it disappears. -/
def hepAMayReturnCumulative (daysSinceOnset : Nat) (jaundicePresent jaundiceGone : Bool) : Bool :=
  decide (7 ≤ daysSinceOnset) && (!jaundicePresent || jaundiceGone)

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 d) (vigor 1900-01-01). Hepatitis A, reading B: seven days, or, when
jaundice is present, until it disappears (alternative periods). -/
def hepAMayReturnAlternative (daysSinceOnset : Nat) (jaundicePresent jaundiceGone : Bool) : Bool :=
  if jaundicePresent then jaundiceGone else decide (7 ≤ daysSinceOnset)

/-- The readings differ exactly when jaundice is present: B lets the person back when jaundice clears before day 7,
A keeps them out. Without jaundice they agree. -/
theorem hepA_readings_differ :
    hepAMayReturnCumulative 3 true true = false ∧ hepAMayReturnAlternative 3 true true = true ∧
    ∀ d, hepAMayReturnCumulative d false false = hepAMayReturnAlternative d false false := by
  refine ⟨by decide, by decide, fun d => ?_⟩
  simp [hepAMayReturnCumulative, hepAMayReturnAlternative]

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 e) (vigor 1900-01-01). Hepatitis B: excluded while acute until clinical
cure; chronic carriers only with exudative dermatoses or clinically relevant coagulopathy with active bleeding. -/
def hepBExcluded (acute clinicalCure chronicCarrier exudativeDermatosis activeBleeding : Bool) : Bool :=
  (acute && !clinicalCure) || (chronicCarrier && (exudativeDermatosis || activeBleeding))

/-- Diseases of art. 14 n.º 1 with a period counted in days from a named event. -/
inductive TimedDisease where
  | mumps            -- h) from glandular swelling (minimum)
  | rubella          -- j) from rash (minimum)
  | measles          -- k) from rash (minimum)
  | pertussisTreated -- m) from start of correct antibiotics
  | pertussisUntreated -- m) from paroxysmal cough
  | chickenpox       -- o) from eruption
  deriving DecidableEq, Repr

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 h), j), k), m), o) (vigor 1900-01-01). Days of eviction after the
named event: mumps 9, rubella 7, measles 4, pertussis 5 (treated) or 21 (untreated), chickenpox 5. -/
def timedEvictionDays : TimedDisease → Nat
  | .mumps => 9
  | .rubella => 7
  | .measles => 4
  | .pertussisTreated => 5
  | .pertussisUntreated => 21
  | .chickenpox => 5

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 h), j), k), m), o) (vigor 1900-01-01). Return allowed once the period
has run. -/
def timedMayReturn (d : TimedDisease) (daysSinceEvent : Nat) : Bool := decide (timedEvictionDays d ≤ daysSinceEvent)

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 j) (vigor 1900-01-01). Pregnant women under 20 weeks without immune
protection are kept away until rubella serology is clarified. -/
def pregnantRubellaExcluded (gestationWeeks : Nat) (immune serologyClarified : Bool) : Bool :=
  decide (gestationWeeks < 20) && !immune && !serologyClarified

/-- Diseases of art. 14 n.º 1 that end on a clinical or documentary event. -/
inductive EventDisease where
  | impetigo | meningococcal | polio | tineaCapitis | tuberculosis
  deriving DecidableEq, Repr

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 1 f), g), i), l), n) (vigor 1900-01-01). Impetigo: cure or medical
declaration of no contagion risk; meningococcal: cure; polio: negative stool analysis; scalp ringworm: declaration of
adequate treatment; pulmonary TB: declaration of no risk based on bacteriological exam. -/
def eventMayReturn : EventDisease → (clinicalCure declaration negativeAnalysis : Bool) → Bool
  | .impetigo, cure, decl, _ => cure || decl
  | .meningococcal, cure, _, _ => cure
  | .polio, _, _, neg => neg
  | .tineaCapitis, _, decl, _ => decl
  | .tuberculosis, _, decl, _ => decl

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 2 a) (vigor 1900-01-01). Diphtheria contact: seven days, or earlier on two
negative swabs at least 24 h apart. -/
def diphtheriaContactMayReturn (daysSinceContact : Nat) (twoNegatives : Bool) (gapHours : Nat) : Bool :=
  decide (7 ≤ daysSinceContact) || (twoNegatives && decide (24 ≤ gapHours))

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 2 b) (vigor 1900-01-01). Polio contacts: only those not correctly
vaccinated, until absence of virus in stools is shown. -/
def polioContactExcluded (correctlyVaccinated virusAbsenceShown : Bool) : Bool :=
  !correctlyVaccinated && !virusAbsenceShown

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 2 c) (vigor 1900-01-01). Pertussis contacts: only under 7 and not
correctly vaccinated, for at least five days from the start of prophylactic antibiotics. -/
def pertussisContactExcluded (ageYears : Nat) (correctlyVaccinated : Bool) (daysOnProphylaxis : Nat) : Bool :=
  decide (ageYears < 7) && !correctlyVaccinated && decide (daysOnProphylaxis < 5)

/-- Source: DLR 8/2012/A [corpo] art. 14 n.º 2 d) (vigor 1900-01-01). Meningococcal contacts: until a medical
declaration that adequate chemoprophylaxis has started. -/
def meningococcalContactExcluded (chemoprophylaxisDeclared : Bool) : Bool := !chemoprophylaxisDeclared

/-- Pertussis contacts aged 7 or more, or correctly vaccinated, are never evicted. -/
theorem pertussis_contact_scope (age days : Nat) (vacc : Bool) (h : 7 ≤ age ∨ vacc = true) :
    pertussisContactExcluded age vacc days = false := by
  unfold pertussisContactExcluded
  rcases h with h | h
  · have : ¬ age < 7 := by omega
    simp [this]
  · simp [h]

/-- A diphtheria contact is never kept out for more than seven days, while a case has no fixed maximum. -/
theorem diphtheria_contact_bounded (d gap : Nat) (neg : Bool) (h : 7 ≤ d) :
    diphtheriaContactMayReturn d neg gap = true := by
  simp [diphtheriaContactMayReturn, h]

/-- Source: DLR 8/2012/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). Eviction ends on a medical declaration of cure or
of no disease, but not before the art. 14 periods have run. -/
def evictionCeases (medicalDeclaration art14PeriodsMet : Bool) : Bool := medicalDeclaration && art14PeriodsMet

/-- Source: DLR 8/2012/A [corpo] art. 15 n.º 4 (vigor 1900-01-01). A doctor who suspects or confirms one of the art. 14
diseases reports it to the delegado de saúde within at most 48 hours. -/
def doctorReportTimely (hoursSinceSuspicion : Nat) : Bool := decide (hoursSinceSuspicion ≤ 48)

/-- Source: DLR 8/2012/A [corpo] art. 17 (vigor 1900-01-01). Regulation due within 90 days of publication
(2012-03-16). -/
def schoolHealthRegulationDeadline : Date := (⟨2012, 3, 16⟩ : Date).addDays 90

theorem school_health_regulation_deadline : schoolHealthRegulationDeadline = ⟨2012, 6, 14⟩ := by decide +kernel

/-! ## DLR 34/2012/M (ISSM, IP-RAM) -/

/-- Source: DLR 34/2012/M [decreto] art. 4 (vigor 1900-01-01). Original entry into force: day after publication
(2012-11-16). -/
def issmOriginalEntryIntoForce : Date := (⟨2012, 11, 16⟩ : Date).addDays 1

/-- Source: DLR 34/2012/M [anexo] art. 11 (vigor 2016-07-16). The statutes are approved by joint portaria within 60
days of entry into force. -/
def issmStatutesDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-- Kinds of permanent-availability service under art. 17-A n.º 1. -/
inductive ServiceMode where
  | h24      -- a) every day, 24 h/day
  | extended -- b) every day, extended hours
  deriving DecidableEq, Repr

/-- Source: DLR 34/2012/M [anexo] art. 17-A n.º 1 a), b) (vigor 2024-07-30). Supplement rates on TRU level 19:
20 % for 24-hour service, 12 % for extended hours. -/
def supplementRate : ServiceMode → Rate
  | .h24 => 20000
  | .extended => 12000

/-- Source: DLR 34/2012/M [anexo] art. 17-A n.ºs 1, 2 (vigor 2024-07-30). Monthly supplement (units of 10⁻⁵ cent) for
a worker assigned to a line or response defined by despacho that requires permanent availability; none otherwise.
`level19` is the value of TRU level 19 (a parameter). -/
def monthlySupplement (level19 : Cents) (eligible : Bool) (mode : ServiceMode) : Int :=
  if eligible then scaled level19 (supplementRate mode) else 0

/-- Source: DLR 34/2012/M [anexo] art. 17-A n.º 1 (vigor 2024-07-30). Paid 12 times a year. -/
def annualSupplement (level19 : Cents) (eligible : Bool) (mode : ServiceMode) : Int :=
  12 * monthlySupplement level19 eligible mode

/-- The 24-hour supplement is never below the extended-hours one. -/
theorem h24_ge_extended (l : Cents) (e : Bool) (h : 0 ≤ l) :
    monthlySupplement l e .extended ≤ monthlySupplement l e .h24 := by
  unfold Cents at *
  cases e <;> simp [monthlySupplement, scaled, supplementRate] <;> omega

/-! ## DLR 1/2013/A (SDEA, EPER) -/

/-- Source: DLR 1/2013/A [anexo] art. 12 n.º 2 (vigor 1900-01-01). Board members are appointed for three-year mandates;
end of a mandate started on `start`. -/
def sdeaBoardMandateEnd (start : Date) : Date := addYears start 3

/-- Source: DLR 1/2013/A [anexo] art. 14 n.º 3 (vigor 1900-01-01). Government representatives on the council. -/
def councilGovReps : Nat := 7

/-- Source: DLR 1/2013/A [anexo] art. 14 n.º 3 (vigor 1900-01-01). Private-sector representatives on the council. -/
def councilPrivateReps : Nat := 6

/-- Source: DLR 1/2013/A [anexo] art. 14 n.º 5 (vigor 1900-01-01). Private members proposed by the Câmara do Comércio
e Indústria dos Açores (5) and by the Associação dos Industriais de Construção Civil e Obras Públicas (1). -/
def privateNominations : List Nat := [5, 1]

/-- The two nominating bodies fill exactly the six private seats. -/
theorem private_nominations_fill_seats : privateNominations.foldl (· + ·) 0 = councilPrivateReps := by decide

/-- Government seats under reading A (president among the 7) or B (president in addition). -/
def govSeats (presidentAmongSeven : Bool) : Nat := if presidentAmongSeven then councilGovReps else councilGovReps + 1

theorem gov_majority_both_readings (r : Bool) : councilPrivateReps < govSeats r := by
  cases r <;> decide

/-- Source: DLR 1/2013/A [anexo] art. 14 n.º 6 (vigor 1900-01-01). Council mandates last two years. -/
def councilMandateYears : Nat := 2

/-- Source: DLR 1/2013/A [anexo] art. 14 n.º 6 (vigor 1900-01-01). A new mandate is allowed unless a private-sector
member has already served two consecutive mandates. -/
def councilMandateAllowed (privateSector : Bool) (consecutiveServed : Nat) : Bool :=
  !privateSector || decide (consecutiveServed < 2)

/-- Causes of cessation of board members. -/
inductive CessationCause where
  | termExpired | permanentIncapacity | supervenientIncompatibility | resignation | dismissal | dissolution
  deriving DecidableEq, Repr

/-- Source: DLR 1/2013/A [anexo] art. 18 n.º 1 (vigor 1900-01-01). Each listed cause ends the board member's
functions; dismissal only under the regional public-manager statute. -/
def cessationEffective (c : CessationCause) (dismissalUnderStatute : Bool) : Bool :=
  match c with
  | .dismissal => dismissalUnderStatute
  | _ => true

/-- Source: DLR 1/2013/A [anexo] art. 18 n.º 2 (vigor 1900-01-01). For three years after leaving office, a former board
member may not work for or serve a company (or its group) that received support deliberated by SDEA. -/
def coolingOffBars (leftOffice act : Date) (companyBenefited : Bool) : Bool :=
  companyBenefited && decide (act < addYears leftOffice 3)

/-! ## DLR 35/2016/M (ARAE) -/

/-- Who replaces the Inspetor Regional. -/
inductive Substitute where
  | directorInspectionServices | designatedInspector
  deriving DecidableEq, Repr

/-- Source: DLR 35/2016/M [decreto] art. 4 n.º 4 (vigor 1900-01-01). In absence or impediment, the Diretor de Serviços
de Inspeção; failing that, an inspection-career worker designated by the Secretary on the Inspetor's proposal
(`none` while no such designation exists). -/
def inspectorSubstitute (directorAvailable designatedOnProposal : Bool) : Option Substitute :=
  if directorAvailable then some .directorInspectionServices
  else if designatedOnProposal then some .designatedInspector
  else none

/-- Source: DLR 35/2016/M [decreto] art. 8 (vigor 2025-07-03). Posts in the annex map: 1 superior post of 1.º grau,
2 intermediate posts of 1.º grau. -/
def araePosts : Nat × Nat := (1, 2)

/-! ## DLR 7/2019/M (nurses' points) -/

/-- One year of a nurse's record. Points are tenths of a point. -/
structure YearRecord where
  year : Nat
  negativeEvaluation : Bool
  /-- Points obtained by ponderação curricular (tenths), if requested. -/
  curricularPoints : Option Int
  /-- Months of unpaid leave or mobility with suspension of the bond in the year. -/
  suspensiveAbsenceMonths : Nat
  /-- Year of entry, access or start of functions. -/
  entryYear : Bool
  deriving Repr

/-- Source: DLR 7/2019/M [corpo] art. 3 n.ºs 7, 8 (vigor 2021-08-27). Months of effective service: only suspensive
absences over six months are deducted. -/
def effectiveMonths (r : YearRecord) : Nat :=
  if 6 < r.suspensiveAbsenceMonths then 12 - r.suspensiveAbsenceMonths else 12

/-- Source: DLR 7/2019/M [corpo] art. 3 n.ºs 7, 9 (vigor 2021-08-27). A year yields points if six months of effective
service, or if it is the entry year. -/
def yearQualifies (r : YearRecord) : Bool := r.entryYear || decide (6 ≤ effectiveMonths r)

/-- The two thresholds coincide: a non-entry year qualifies iff suspensive absences are at most six months. -/
theorem year_qualifies_iff (r : YearRecord) (h : r.entryYear = false) :
    yearQualifies r = true ↔ r.suspensiveAbsenceMonths ≤ 6 := by
  unfold yearQualifies effectiveMonths
  simp only [h, Bool.false_or, decide_eq_true_eq]
  split <;> omega

/-- Year `y` falls before the year the SESARAM statutes are amended (always, while not amended). -/
def beforeAmendment : Option Nat → Nat → Bool
  | some a, y => decide (y < a)
  | none, _ => true

/-- Source: DLR 7/2019/M [corpo] art. 3 n.ºs 1, 2 (vigor 2021-08-27). Points for a qualifying year (tenths):
2004–2014: 1,5, or −1 after a negative evaluation, or the higher curricular points obtained for 2004–2007;
from 2015 until the year the SESARAM statutes are amended (exclusive): 1. -/
def yearPoints (statutesAmendedYear : Option Nat) (r : YearRecord) : Int :=
  if !yearQualifies r then 0
  else if 2004 ≤ r.year ∧ r.year ≤ 2014 then
    if r.negativeEvaluation then -10
    else match r.curricularPoints with
      | some p => if r.year ≤ 2007 ∧ 15 < p then p else 15
      | none => 15
  else if 2015 ≤ r.year ∧ beforeAmendment statutesAmendedYear r.year = true then 10
  else 0

/-- Source: DLR 7/2019/M [corpo] art. 3 n.º 4 (vigor 2021-08-27). Points accrue for years after the last change of
remuneration position and before 2018. -/
def yearInWindow (lastChangeYear : Nat) (r : YearRecord) : Bool :=
  decide (lastChangeYear < r.year) && decide (r.year < 2018)

/-- Source: DLR 7/2019/M [corpo] art. 3 n.ºs 1, 2, 4 (vigor 2021-08-27). Accumulated points (tenths). -/
def accumulatedPoints (statutesAmendedYear : Option Nat) (lastChangeYear : Nat) (rs : List YearRecord) : Int :=
  ((rs.filter (yearInWindow lastChangeYear)).map (yearPoints statutesAmendedYear)).foldl (· + ·) 0

/-- Changes of remuneration position listed in art. 3 n.º 5. -/
inductive PositionChange where
  | dl437TransitionAutomatic | careerTransitionRepositioning | graduatedNurseStep | trainerFunctions
  | academicDegree | contest2007to2009Inferior | other
  deriving DecidableEq, Repr

/-- Source: DLR 7/2019/M [corpo] art. 3 n.º 5 (vigor 2021-08-27). Only changes outside the n.º 5 list reset the
point window. -/
def resetsWindow : PositionChange → Bool
  | .other => true
  | _ => false

/-- Source: DLR 7/2019/M [corpo] art. 3 n.º 6 (vigor 2021-08-27). Points above those required for a mandatory change
after 2018-01-01 carry over to the next change. -/
def excessPoints (accumulated required : Int) : Int := max 0 (accumulated - required)

/-- In 2004–2014 a qualifying year without negative evaluation earns more than any year from 2015. -/
theorem early_year_beats_late (s : Option Nat) (r r' : YearRecord)
    (h1 : yearQualifies r = true) (hy : 2004 ≤ r.year ∧ r.year ≤ 2014) (hn : r.negativeEvaluation = false)
    (hy' : 2015 ≤ r'.year) : yearPoints s r' < yearPoints s r := by
  have hlow : ¬ (2004 ≤ r'.year ∧ r'.year ≤ 2014) := by omega
  have hr' : yearPoints s r' ≤ 10 := by
    unfold yearPoints; simp only [hlow, if_false]
    split
    · omega
    · split <;> omega
  have hr : 15 ≤ yearPoints s r := by
    unfold yearPoints
    simp only [h1, Bool.not_true, Bool.false_eq_true, if_false, hy, and_self, if_true, hn]
    split
    · split <;> omega
    · omega
  omega

/-- Source: DLR 7/2019/M [corpo] art. 5 n.º 1 (vigor 1900-01-01). Share of the monthly increment due for month
`m` of year `y`: 75 % with effects from May 2019 (paid from July 2019), 100 % from December 2019. -/
def incrementShare (y m : Nat) : Rate :=
  if y * 12 + m ≥ 2019 * 12 + 12 then 100000
  else if y * 12 + m ≥ 2019 * 12 + 5 then 75000
  else 0

/-- Source: DLR 7/2019/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Instalments of the arrears since 2018-01-01:
(year, month, share). -/
def arrearsSchedule : List (Nat × Nat × Rate) :=
  [(2019, 7, 10000), (2019, 10, 10000), (2020, 5, 20000), (2020, 10, 20000), (2021, 5, 20000), (2021, 10, 20000)]

/-- Source: DLR 7/2019/M [corpo] art. 5 n.º 2 (vigor 1900-01-01). Cumulative share of arrears paid by month `m` of
year `y`. -/
def arrearsPaidBy (y m : Nat) : Rate :=
  ((arrearsSchedule.filter (fun e => e.1 * 12 + e.2.1 ≤ y * 12 + m)).map (fun e => e.2.2)).foldl (· + ·) 0

/-- The instalments add up to exactly 100 %, completed in October 2021; by the end of 2020 only 60 % is paid. -/
theorem arrears_complete : arrearsPaidBy 2021 10 = 100000 ∧ arrearsPaidBy 2021 9 = 80000 ∧
    arrearsPaidBy 2020 12 = 60000 := by decide

/-! ## DLR 20/2021/A (Provedor Regional do Animal) -/

/-- Source: DLR 20/2021/A [corpo] art. 3 n.º 1 i) (vigor 1900-01-01). Opinion on draft acts within 10 working days
(working days elapsed are an input). -/
def draftOpinionTimely (workingDaysElapsed : Nat) : Bool := decide (workingDaysElapsed ≤ 10)

/-- Source: DLR 20/2021/A [corpo] art. 3 n.º 1 m) (vigor 1900-01-01). Written information to the Government or the
Assembly within at most 30 days of receipt of the request. -/
def informationTimely (daysSinceReceipt : Nat) : Bool := decide (daysSinceReceipt ≤ 30)

/-- Source: DLR 20/2021/A [corpo] art. 4 n.º 2 (vigor 1900-01-01). The Provedor answers written complaints or
suggestions within 60 days. -/
def complaintAnswerTimely (days : Nat) : Bool := decide (days ≤ 60)

/-- Source: DLR 20/2021/A [corpo] art. 4 n.º 4 (vigor 1900-01-01). Entities addressed answer recommendations within 60
days with a reasoned opinion. -/
def recommendationAnswerValid (days : Nat) (reasonedOpinion : Bool) : Bool := decide (days ≤ 60) && reasonedOpinion

/-- Source: DLR 20/2021/A [corpo] art. 5 n.º 1 (vigor 2022-01-01). Elected by a two-thirds majority of `base` (the
base, deputies present or in office, is left open by the text). -/
def provedorElected (votesFor base : Nat) : Bool := decide (2 * base ≤ 3 * votesFor)

/-- The base matters: the same 38 votes are two thirds of 57 deputies present but not of 60 in office. -/
theorem twoThirds_base_matters : provedorElected 38 57 = true ∧ provedorElected 38 60 = false := by decide

/-- Grounds of ineligibility of art. 5 n.º 3. -/
structure ProvedorCandidate where
  partyLeader : Bool
  animalAssociationDirector : Bool
  regionalPublicCompanyDirector : Bool
  governmentMember : Bool
  supplierToAdministration : Bool

/-- Source: DLR 20/2021/A [corpo] art. 5 n.º 3 (vigor 2022-01-01). A candidate is ineligible if any listed ground
applies. -/
def provedorIneligible (c : ProvedorCandidate) : Bool :=
  c.partyLeader || c.animalAssociationDirector || c.regionalPublicCompanyDirector || c.governmentMember
    || c.supplierToAdministration

/-- Source: DLR 20/2021/A [corpo] art. 5 n.º 6 (vigor 2022-01-01). Pay equals that of a chefe de divisão; a public
worker with a higher salary of origin may opt for it. -/
def provedorPay (chefeDivisao origin : Cents) (publicWorker optsForOrigin : Bool) : Cents :=
  if publicWorker && optsForOrigin && decide (chefeDivisao < origin) then origin else chefeDivisao

theorem provedor_pay_ge_chefe (c o : Cents) (pw opt : Bool) : c ≤ provedorPay c o pw opt := by
  unfold provedorPay Cents at *; split
  · rename_i h; simp at h; omega
  · omega

end Law.Acts.Varios.P2048
