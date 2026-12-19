import Law.Common

/-!
# Varios batch 1903: DL 96-A/2006 (bathing areas), DL 114/2007 (consultation of tax/contribution status),
# DL 370/2007 (clearance to sail), DL 108/2007 (lamp fee), DL 357/2007 (completion of secondary education by adults),
# DL 53/2008 (cereal-based and baby foods), DL 81/2009, DL 61/2010 (aerosol dispensers)

## Articles formalized
* DL 96-A/2006 art. 14 (split of coima proceeds 10/10/20/60).
* DL 114/2007 art. 4 (consent channel; procedure-bound consent; 10 working days to make information available),
  art. 6 (6-month validity of the information; only consenting holders; status only, never the amounts owed).
* DL 370/2007 art. 5 (clearance valid until 24:00 of the day after signature), art. 13 (coima frames, natural and
  legal persons; who may be liable), art. 18 (split 30/70).
* DL 108/2007 art. 4 (calculation in February/August on the previous semester or an estimate; 30 days to pay),
  art. 5 (split 80/20), art. 6 (January/July reports; clients over 12 500 lamps; 30-day initial report covering
  three years; retailers over 25 000 lamps report by the end of the first quarter), art. 10 (30-day deadline for
  regulations).
* DL 357/2007 art. 3 (who may apply), art. 4 (incomplete path: 1..6 disciplinas/ano missing or below 10; excluded
  subjects), art. 12 (concluded at >= 10; final grade per case a/b/c with rounding to units).
* DL 53/2008 art. 2 (lactentes / crianças de pouca idade; food categories), art. 5 (0,01 mg/kg default MRL, annex VI
  exceptions), art. 7 (minimum age >= 4 months; gluten statement under 6 months; optional percentage claims only
  above 15 % of the reference value), art. 8 (90-day window for GPP requests), art. 10 (which conducts are very
  serious economic offences).
* DL 81/2009 art. 13 (entry into force 90 days after publication on 2009-04-02).
* DL 61/2010 art. 2 (scope by capacity and container material), art. 5 (mandatory inscriptions; label option at
  <= 150 ml; flammable-content statement).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Split shares are kept exact (`scaled`).
* "No prazo de N dias a contar de X" / "N dias após X": last day is `X.addDays N`.
* DL 114/2007 art. 4 n.º 4 "10 dias úteis": working days exclude Saturdays, Sundays and a caller-supplied holiday
  predicate; the day of the request is not counted.
* DL 114/2007 art. 6 n.º 2 "validade de seis meses": from the date of the consultation to the same day six months
  later, clamped to the end of the month (`addMonths`).
* DL 370/2007 art. 5: valid from the signature date through the whole of the following day.
* DL 357/2007 art. 3 "mais de 18 anos": strictly after the 18th birthday (compared by date key, so a 29 February
  birthday falls between 28 February and 1 March). The art. 1 n.º 2 extension is an input flag.
* DL 357/2007 art. 4: a path with zero missing disciplinas/ano is complete, not "incompleto"; we require >= 1.
* DL 357/2007 art. 12 "média aritmética simples, arredondada às unidades": integer grades 0..20, half rounded up.
* DL 53/2008 art. 2 b) "entre 1 e 3 anos": two readings, up to the 3rd birthday (36 months) or up to the 4th
  (`youngChildInclusive` / `youngChildUntilFour`). Ages in completed months.
* DL 53/2008 art. 5: residues in µg/kg (0,01 mg/kg = 10 µg/kg); annex VI limits are a caller-supplied function.
* DL 61/2010 art. 2: capacity in ml (natural numbers).

## Findings
None.

## Notes (not findings)
* DL 357/2007 art. 12 n.º 2 b)/c) let averaging compensate a failed prova: with an origin grade of 20 a prova of 0
  still gives 10 and concludes the subject (`case_c_compensates_zero`); with half-up rounding, 10 and 9 give 10
  (`case_c_ten_nine_concludes`). No article of the decree sets a minimum prova score (arts. 8-11 read); this is the
  chosen grading design.
* DL 53/2008 art. 10 n.º 1 b) punishes the omission of "qualquer das indicações estabelecidas no n.º 2 do artigo
  7.º", but art. 7 n.º 2 b) is only a permission ("podem ter a indicação") and f) applies "se necessário". Read
  literally, omitting an optional indication would be a very serious offence (`art10b_literal_vs_mandatory`); it is
  read as covering only the mandatory indications. A drafting slip with an obvious reading, so a note.
* DL 370/2007 art. 13: for n.º 1 the legal-person minimum (10 000 €) exceeds the natural-person maximum (3 700 €),
  while for n.º 2 the frames overlap (`frames_n1_disjoint`, `frames_n2_overlap`).
* DL 61/2010: every aerosol in scope with an unprotected-glass or fragmenting-plastic container can use the label
  option of art. 5 n.º 2 (`fragile_in_scope_label_option`).
* DL 108/2007 arts. 6 n.º 4 and 10 depend on the entry into force of the decree and of the art. 1 n.º 3 portaria:
  parameters. These are spent transitional rules.

## Left out / triaged
DL 357/2007 art. 16 (data-gap: table II of annex B is "ver documento original"); DL 108/2007 art. 7 and DL 53/2008
art. 11 (organisational / RJCE reference: triaged). DL 114/2007 art. 6 n.º 4-7 (passwords and access registers:
organisational); DL 108/2007 art. 4 n.º 3, art. 5 n.º 2-3, art. 6 n.º 2-3 (enforcement title, use of revenue,
form, invoices); DL 53/2008 art. 7 n.º 2 d)-f), n.º 3 a) (content of nutrition statements); DL 61/2010 art. 5
n.º 1 a)-e) beyond presence flags.
-/

namespace Law.Acts.Varios.P1903

open Law

/-! ## Shared helpers -/

/-- Monday..Friday and not a holiday. -/
def isWorkingDay (isHoliday : Date → Bool) (d : Date) : Bool := decide (d.weekday < 5) && !isHoliday d

/-- Working days in the half-open interval (start, stop]. -/
def workingDaysAfter (isHoliday : Date → Bool) (start stop : Date) : Nat :=
  ((List.range (stop.toDays - start.toDays)).filter
    (fun i => isWorkingDay isHoliday (Date.ofDays (start.toDays + i + 1)))).length

/-- Same day `k` months later, clamped to the last day of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- 100 % in milli-percent. -/
def full : Rate := 100000

/-! ## DL 96-A/2006 art. 14 -/

inductive Coima96Beneficiary | autuante | isn | instructingAuthority | state
  deriving DecidableEq, Repr

/-- Source: DL 96-A/2006 [corpo] art. 14 (vigor 1900-01-01). Share of coima proceeds: 10 % entity drawing up the
auto, 10 % Instituto de Socorros a Náufragos, 20 % instructing/deciding authority, 60 % State. -/
def coima96Share : Coima96Beneficiary → Rate
  | .autuante => 10000
  | .isn => 10000
  | .instructingAuthority => 20000
  | .state => 60000

theorem coima96_shares_total :
    coima96Share .autuante + coima96Share .isn + coima96Share .instructingAuthority + coima96Share .state = full := by
  decide

/-! ## DL 114/2007 arts. 4 and 6 -/

/-- How the consent is given. -/
inductive ConsentChannel
  /-- Expressly on the e-declarations / Segurança Social Directa websites (n.º 1). -/
  | website
  /-- In the application opening the procedure, valid only for that procedure (n.º 2). -/
  | initiatingApplication
  deriving DecidableEq, Repr

/-- Source: DL 114/2007 [corpo] art. 4 n.º 1-2 (vigor 1900-01-01). Channel of consent: in procedures for tax or
contribution benefits, financial support, social-security rights or active employment policies, consent is given in
the initiating application; otherwise expressly on the websites. -/
def consentChannel (benefitOrSupportProcedure : Bool) : ConsentChannel :=
  if benefitOrSupportProcedure then .initiatingApplication else .website

/-- Source: DL 114/2007 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Consent given in an initiating application covers
a consultation only within that same procedure. -/
def consentCovers (channel : ConsentChannel) (sameProcedure : Bool) : Bool :=
  match channel with
  | .website => true
  | .initiatingApplication => sameProcedure

/-- Source: DL 114/2007 [corpo] art. 4 n.º 4 (vigor 1900-01-01). After consent, the information is available within
10 working days of each consultation request: true when the availability date is timely. -/
def availabilityTimely (isHoliday : Date → Bool) (consentGiven : Bool) (requestedOn availableOn : Date) : Bool :=
  consentGiven && decide (requestedOn ≤ availableOn) &&
    decide (workingDaysAfter isHoliday requestedOn availableOn ≤ 10)

/-- Source: DL 114/2007 [corpo] art. 6 n.º 2 (vigor 1900-01-01). The information obtained is valid for six months. -/
def consultationValidUntil (consultedOn : Date) : Date := addMonths consultedOn 6

/-- Source: DL 114/2007 [corpo] art. 6 n.º 2 (vigor 1900-01-01). Whether a consultation result may still be relied on. -/
def consultationValidOn (consultedOn d : Date) : Bool :=
  decide (consultedOn ≤ d) && decide (d ≤ consultationValidUntil consultedOn)

inductive InfoItem | regularisedStatus | amountOwed | otherData
  deriving DecidableEq, Repr

/-- Source: DL 114/2007 [corpo] art. 6 n.º 3 (vigor 1900-01-01). Only the regularised/not-regularised status of
holders who consented under art. 4 may be shown; any other information, namely amounts owed, is barred. -/
def mayDisclose (holderConsented : Bool) : InfoItem → Bool
  | .regularisedStatus => holderConsented
  | _ => false

theorem amounts_never_disclosed (c : Bool) : mayDisclose c .amountOwed = false := rfl

/-! ## DL 370/2007 arts. 5, 13, 18 -/

/-- Source: DL 370/2007 [corpo] art. 5 (vigor 1900-01-01). The clearance to sail is valid until 24:00 of the day
after its signature by the harbour master (or delegate). -/
def clearanceValidOn (signedOn d : Date) : Bool :=
  decide (signedOn ≤ d) && decide (d ≤ signedOn.addDays 1)

/-- Coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

def Frame.contains (f : Frame) (x : Cents) : Bool := decide (f.min ≤ x) && decide (x ≤ f.max)

inductive Offence370
  /-- n.º 1 a) cargo/people moved after notification of clearance; b) breach of a suspension order. -/
  | movementAfterClearance | suspensionBreach
  /-- n.º 2 a) formalities of logbooks/oil record book; b) not presenting them. -/
  | logbookFormalities | logbookNotPresented
  deriving DecidableEq, Repr

/-- Source: DL 370/2007 [corpo] art. 13 n.º 1, 2, 4 (vigor 1900-01-01). Coima frames: n.º 1 2 200-3 700 €
(legal persons 10 000-44 000 €); n.º 2 1 200-3 000 € (legal persons 2 500-30 000 €). -/
def frame370 (o : Offence370) (legalPerson : Bool) : Frame :=
  match o, legalPerson with
  | .movementAfterClearance, false | .suspensionBreach, false => ⟨220000, 370000⟩
  | .movementAfterClearance, true | .suspensionBreach, true => ⟨1000000, 4400000⟩
  | .logbookFormalities, false | .logbookNotPresented, false => ⟨120000, 300000⟩
  | .logbookFormalities, true | .logbookNotPresented, true => ⟨250000, 3000000⟩

inductive Party370 | shipownerOrOwner | masterOrSkipper | shippingAgent | other
  deriving DecidableEq, Repr

/-- Source: DL 370/2007 [corpo] art. 13 n.º 3 (vigor 1900-01-01). The offences apply to acts whose responsibility
lies with the shipowner and/or owner, the master or skipper, or the shipping agent. -/
def mayBeLiable : Party370 → Bool
  | .other => false
  | _ => true

theorem frames_n1_disjoint :
    (frame370 .movementAfterClearance false).max < (frame370 .movementAfterClearance true).min := by decide

theorem frames_n2_overlap :
    (frame370 .logbookFormalities true).min < (frame370 .logbookFormalities false).max := by decide

/-- Source: DL 370/2007 [corpo] art. 18 (vigor 1900-01-01). Coima proceeds: 30 % to the local maritime authority
body, 70 % to the State (`true` = maritime authority). -/
def coima370Share (maritimeAuthority : Bool) : Rate := if maritimeAuthority then 30000 else 70000

theorem coima370_total : coima370Share true + coima370Share false = full := by decide

/-! ## DL 108/2007 arts. 4, 5, 6, 10 -/

/-- Source: DL 108/2007 [corpo] art. 4 n.º 1 (vigor 1900-01-01). DGEG computes and notifies the fee in February and
August of each calendar year. -/
def isFeeCalculationMonth (m : Nat) : Bool := m == 2 || m == 8

inductive FeeBase | reportedSales | dgegEstimate
  deriving DecidableEq, Repr

/-- Source: DL 108/2007 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The base is the quantities sold in the previous
semester or, if information is missing or late, a DGEG estimate from earlier sales. -/
def feeBase (infoReceivedInTime : Bool) : FeeBase :=
  if infoReceivedInTime then .reportedSales else .dgegEstimate

/-- Source: DL 108/2007 [corpo] art. 4 n.º 2 (vigor 1900-01-01). The revenue guide must be paid within 30 days of
notification. -/
def feePaymentDeadline (notifiedOn : Date) : Date := notifiedOn.addDays 30

/-- Source: DL 108/2007 [corpo] art. 5 n.º 1 (vigor 2017-01-01). Allocation of the fee: 80 % Fundo Ambiental, 20 %
Fundo de Eficiência Energética (`true` = Fundo Ambiental). -/
def lampFeeShare (fundoAmbiental : Bool) : Rate := if fundoAmbiental then 80000 else 20000

theorem lampFee_total : lampFeeShare true + lampFeeShare false = full := by decide

/-- Source: DL 108/2007 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Producers, importers and other agents report in
January and July on the previous semester. -/
def isReportMonth (m : Nat) : Bool := m == 1 || m == 7

/-- Source: DL 108/2007 [corpo] art. 6 n.º 1 (vigor 1900-01-01). A client must be itemised when it bought more than
12 500 lamps in the semester. -/
def clientItemised (lampsBought : Nat) : Bool := decide (12500 < lampsBought)

/-- Source: DL 108/2007 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Initial report within 30 days of the entry into force
of the art. 1 n.º 3 portaria, covering sales per semester over the last three years (six semesters). -/
def initialReportDeadline (portariaInForce : Date) : Date := portariaInForce.addDays 30

/-- Source: DL 108/2007 [corpo] art. 6 n.º 4 (vigor 1900-01-01). Number of semesters covered by the initial report. -/
def initialReportSemesters : Nat := 3 * 2

/-- Source: DL 108/2007 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Retailers/wholesalers selling more than 25 000 lamps
a year across all their shops must report last year's sales by the end of the first quarter: `some` deadline when the
duty applies. -/
def retailerReportDeadline (lampsSoldLastYear : Nat) (reportYear : Nat) : Option Date :=
  if 25000 < lampsSoldLastYear then some ⟨reportYear, 3, 31⟩ else none

/-- Source: DL 108/2007 [corpo] art. 10 (vigor 1900-01-01). Portarias and other regulations are published within 30
days after the decree's entry into force (a parameter). -/
def regulationsDeadline (decreeInForce : Date) : Date := decreeInForce.addDays 30

/-! ## DL 357/2007 arts. 3, 4, 12 -/

/-- Source: DL 357/2007 [decreto] art. 3 (vigor 1900-01-01). Adults over 18 who attended without completing an art. 2
plan of study (or are covered by art. 1 n.º 2) and seek certification of completion of secondary education. -/
def applicantEligible (birth applicationDate : Date) (attendedArt2PlanIncomplete coveredByArt1n2 seeksCertification : Bool) :
    Bool :=
  decide ((⟨birth.y + 18, birth.m, birth.d⟩ : Date) < applicationDate) &&
    (attendedArt2PlanIncomplete || coveredByArt1n2) && seeksCertification

inductive SubjectKind | ordinary | educacaoFisica | emrc | dps
  deriving DecidableEq, Repr

/-- One disciplina/ano (n.º 2: each year of a multi-year subject, or a whole annual subject). -/
structure DisciplineYear where
  kind : SubjectKind
  /-- Internal assessment at the end of the year; `none` = missing. -/
  grade : Option Nat
  deriving DecidableEq, Repr

/-- Source: DL 357/2007 [decreto] art. 4 n.º 1, 3 (vigor 1900-01-01). A disciplina/ano counts as outstanding when
its grade is below 10 or missing; Educação Física, EMR and DPS are not counted. -/
def outstanding (d : DisciplineYear) : Bool :=
  d.kind == .ordinary && match d.grade with
    | none => true
    | some g => decide (g < 10)

def outstandingCount (ds : List DisciplineYear) : Nat := (ds.filter outstanding).length

/-- Source: DL 357/2007 [decreto] art. 4 n.º 1 (vigor 1900-01-01). A path is "incompleto" when up to six
disciplinas/ano (inclusive) are outstanding (and at least one). -/
def incompletePath (ds : List DisciplineYear) : Bool :=
  decide (1 ≤ outstandingCount ds) && decide (outstandingCount ds ≤ 6)

theorem excluded_subjects_ignored (ds : List DisciplineYear) (g : Option Nat) (k : SubjectKind) (hk : k ≠ .ordinary) :
    incompletePath (⟨k, g⟩ :: ds) = incompletePath ds := by
  have h0 : outstanding ⟨k, g⟩ = false := by cases k <;> simp_all [outstanding]
  simp [incompletePath, outstandingCount, List.filter, h0]

/-- Source: DL 357/2007 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Subject concluded with a final grade >= 10 (0-20). -/
def concluded (finalGrade : Nat) : Bool := decide (10 ≤ finalGrade)

/-- Simple arithmetic mean rounded to units, half up. -/
def roundedMean (gs : List Nat) : Nat :=
  if gs.length = 0 then 0 else (2 * gs.sum + gs.length) / (2 * gs.length)

inductive FinalGradeCase
  /-- a) one school-level conclusion prova or national exam. -/
  | singleProva (g : Nat)
  /-- b) several conclusion provas taken under the decree. -/
  | severalProvas (gs : List Nat)
  /-- c) origin-course grade of the disciplina/ano and the conclusion prova. -/
  | originAndProva (origin prova : Nat)

/-- Source: DL 357/2007 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Final grade per case; in c) the origin grade
counts only if >= 10 (otherwise `none`: case c is not available). -/
def finalGrade : FinalGradeCase → Option Nat
  | .singleProva g => some g
  | .severalProvas gs => some (roundedMean gs)
  | .originAndProva o p => if 10 ≤ o then some (roundedMean [o, p]) else none

theorem case_c_compensates_zero : (finalGrade (.originAndProva 20 0)).map concluded = some true := by decide

theorem case_c_ten_nine_concludes : (finalGrade (.originAndProva 10 9)).map concluded = some true := by decide

theorem case_c_needs_passing_origin (o p : Nat) (h : o < 10) : finalGrade (.originAndProva o p) = none := by
  simp [finalGrade]; omega

/-! ## DL 53/2008 arts. 2, 5, 7, 8, 10 -/

/-- Source: DL 53/2008 [decreto] art. 2 n.º 1 a) (vigor 1900-01-01). «Lactentes»: under 12 months. -/
def isLactente (ageMonths : Nat) : Bool := decide (ageMonths < 12)

/-- Source: DL 53/2008 [decreto] art. 2 n.º 1 b) (vigor 1900-01-01). «Crianças de pouca idade», 1 to 3 years, read
as up to the 3rd birthday (36 completed months). -/
def youngChildInclusive (ageMonths : Nat) : Bool := decide (12 ≤ ageMonths) && decide (ageMonths ≤ 36)

/-- Source: DL 53/2008 [decreto] art. 2 n.º 1 b) (vigor 1900-01-01). Alternative reading: up to (excluding) the 4th
birthday. -/
def youngChildUntilFour (ageMonths : Nat) : Bool := decide (12 ≤ ageMonths) && decide (ageMonths < 48)

theorem lactente_young_child_partition (a : Nat) (h : a ≤ 36) :
    (isLactente a || youngChildInclusive a) = true ∧ ¬ (isLactente a = true ∧ youngChildInclusive a = true) := by
  simp [isLactente, youngChildInclusive]; omega

theorem young_child_readings_differ : youngChildInclusive 40 = false ∧ youngChildUntilFour 40 = true := by decide

inductive FoodCategory
  | simpleCereal | cerealWithProtein | pasta | rusksBiscuits
  | babyFood
  deriving DecidableEq, Repr

/-- Source: DL 53/2008 [decreto] art. 2 n.º 2-4 (vigor 1900-01-01). Cereal-based foods are the four categories of
n.º 3; baby foods are those not cereal-based. -/
def isCerealBased : FoodCategory → Bool
  | .babyFood => false
  | _ => true

/-- Source: DL 53/2008 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Default maximum residue of any specific pesticide:
0,01 mg/kg = 10 µg/kg in the ready-to-eat or reconstituted product. -/
def defaultMrlMicrogramsPerKg : Nat := 10

/-- Source: DL 53/2008 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Residue compliant: annex VI substances use their
own limit (`annexVI`), all others the 10 µg/kg default. -/
def residueCompliant (annexVI : Option Nat) (residueMicrogramsPerKg : Nat) : Bool :=
  decide (residueMicrogramsPerKg ≤ annexVI.getD defaultMrlMicrogramsPerKg)

/-- Source: DL 53/2008 [decreto] art. 7 n.º 2 a) (vigor 1900-01-01). The labelled minimum age of use cannot be under
4 months. -/
def minAgeLabelValid (labelledAgeMonths : Nat) : Bool := decide (4 ≤ labelledAgeMonths)

/-- Source: DL 53/2008 [decreto] art. 7 n.º 2 b) (vigor 1900-01-01). A product recommended from 4 months may say so,
unless independent qualified persons hold a contrary opinion. -/
def mayClaimFromFourMonths (labelledAgeMonths : Nat) (contraryIndependentOpinion : Bool) : Bool :=
  labelledAgeMonths == 4 && !contraryIndependentOpinion

/-- Source: DL 53/2008 [decreto] art. 7 n.º 2 c) (vigor 1900-01-01). Gluten presence/absence must be stated when the
labelled age is under 6 months. -/
def glutenStatementRequired (labelledAgeMonths : Nat) : Bool := decide (labelledAgeMonths < 6)

/-- Source: DL 53/2008 [decreto] art. 7 n.º 3 b) (vigor 1900-01-01). A percentage-of-reference statement for an
annex V vitamin/mineral is allowed only if the amount exceeds 15 % of the reference value. -/
def percentClaimAllowed (amount reference : Nat) : Bool := decide (15 * reference < 100 * amount)

/-- Source: DL 53/2008 [decreto] art. 8 n.º 3 (vigor 1900-01-01). GPP may require scientific data within 90 days of
receiving the label. -/
def gppRequestTimely (labelReceived requestOn : Date) : Bool :=
  decide (labelReceived ≤ requestOn) && decide (requestOn ≤ labelReceived.addDays 90)

/-- Labelling indications of art. 7 n.º 2. -/
inductive LabelItem | minAge | fromFourMonthsClaim | gluten | energyNutrients | mineralsVitamins | preparation
  deriving DecidableEq, Repr

/-- Conduct relevant to art. 10. -/
inductive Conduct53
  | compositionOrResidueBreach
  | missingLabelItem (i : LabelItem) (requiredInCase : Bool)
  | missingArt8Communication
  | other

/-- Source: DL 53/2008 [decreto] art. 10 n.º 1 (vigor 2021-07-28). Very serious economic offence (RJCE): composition
or residue breach, or annex VII pesticides (a); missing art. 7 n.º 2 indication (b), read as only the indications
mandatory in the case; missing art. 8 communication (c). Negligence also punishable (n.º 2). -/
def verySerious : Conduct53 → Bool
  | .compositionOrResidueBreach => true
  | .missingLabelItem _ requiredInCase => requiredInCase
  | .missingArt8Communication => true
  | .other => false

/-- Source: DL 53/2008 [decreto] art. 10 n.º 1 b) (vigor 2021-07-28). Literal reading: any missing art. 7 n.º 2
indication, mandatory or not. -/
def verySeriousLiteral : Conduct53 → Bool
  | .missingLabelItem _ _ => true
  | c => verySerious c

theorem art10b_literal_vs_mandatory :
    verySeriousLiteral (.missingLabelItem .fromFourMonthsClaim false) = true ∧
    verySerious (.missingLabelItem .fromFourMonthsClaim false) = false := by decide

/-! ## DL 81/2009 art. 13 -/

/-- Publication of DL 81/2009 (DB header: Diário da República n.º 65/2009, Série I de 2009-04-02). -/
def dl81_2009Publication : Date := ⟨2009, 4, 2⟩

/-- Source: DL 81/2009 [corpo] art. 13 (vigor 2013-10-12). Entry into force 90 days after publication. -/
def dl81_2009EntryIntoForce : Date := dl81_2009Publication.addDays 90

example : dl81_2009EntryIntoForce = ⟨2009, 7, 1⟩ := by decide +kernel

/-! ## DL 61/2010 arts. 2, 5 -/

inductive Container
  | metal
  /-- Plasticised or permanently protected glass, or plastic that does not fragment on rupture. -/
  | protectedGlassOrSafePlastic
  /-- Unprotected glass, or plastic that may fragment. -/
  | unprotectedGlassOrFragmentingPlastic
  deriving DecidableEq, Repr

/-- Source: DL 61/2010 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Maximum capacity in scope per container (ml). -/
def maxCapacity : Container → Nat
  | .metal => 1000
  | .protectedGlassOrSafePlastic => 220
  | .unprotectedGlassOrFragmentingPlastic => 150

/-- Source: DL 61/2010 [decreto] art. 2 n.º 1-2 (vigor 1900-01-01). A non-reusable aerosol dispenser is in scope
unless its total capacity is under 50 ml or above the per-material ceiling. -/
def aerosolInScope (c : Container) (capacityMl : Nat) : Bool :=
  decide (50 ≤ capacityMl) && decide (capacityMl ≤ maxCapacity c)

/-- Source: DL 61/2010 [decreto] art. 5 n.º 2 (vigor 2014-04-29). Dispensers of 150 ml or less may carry the
inscriptions on an affixed label. -/
def inscriptionsMayBeOnLabel (capacityMl : Nat) : Bool := decide (capacityMl ≤ 150)

/-- Source: DL 61/2010 [decreto] art. 5 n.º 1 (vigor 2014-04-29). All mandatory inscriptions present: responsible
person, inverted-epsilon mark, batch code, annex 2.2 safety indications, net volume. -/
def inscriptionsComplete (responsible epsilon batchCode safety netVolume : Bool) : Bool :=
  responsible && epsilon && batchCode && safety && netVolume

/-- Source: DL 61/2010 [decreto] art. 5 n.º 3 (vigor 2014-04-29). The «Contém X % em massa de componentes
inflamáveis» statement is required when the dispenser has flammable components but is not classified flammable or
extremely flammable. -/
def flammableStatementRequired (hasFlammableComponents classifiedFlammable : Bool) : Bool :=
  hasFlammableComponents && !classifiedFlammable

theorem fragile_in_scope_label_option (cap : Nat)
    (h : aerosolInScope .unprotectedGlassOrFragmentingPlastic cap = true) : inscriptionsMayBeOnLabel cap = true := by
  simp [aerosolInScope, maxCapacity, inscriptionsMayBeOnLabel] at *; omega

end Law.Acts.Varios.P1903
