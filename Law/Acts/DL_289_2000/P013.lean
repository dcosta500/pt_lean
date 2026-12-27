import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL n.º 289/2000 (Regulamento da Lei do Serviço Militar), batch 013

## Formalized
* `[decreto]` art. 4 (transition of RV/RC/SEN military to the new RC regime, opt-out declaration within two months).
* `[anexo]` arts. 16 (recenseamento: communication calendar, retention, NIM), 25, 26, 27, 28, 29, 32, 34, 37, 39, 40,
  42, 45, 48, 50, 52, 53, 55, 56, 57, 58, 63, 65.

## Modelling choices and readings
* Periods counted in days are `Nat` day offsets from the triggering event (day 0 = the event); "no prazo de N dias"
  means offset ≤ N. Art. 34 n.º 1 is counted from date to date instead: the candidature lapses only
  after the last day of the year, which passes from a Sunday or holiday to the next working day
  (DL 47344/1966 [anexo] arts. 279 c), e) and 296); the other reading: it does not move. A late
  incorporation does not undo the lapse.
  Art. 28: the year of validity is read from date to date, and its end does not move.
  Elsewhere months and years are kept as counts in their own unit (months for arts. 25, 45, 50, 52
  and 58; years for ages). The statute does not say whether days are working days (except art. 29
  n.º 1 d)); the arithmetic holds in either unit.
* Facts left to judgment (doença impossibilitante, assistência indispensável, justo impedimento, motivo atendível,
  aptidão psicofísica adequada, habilitações adequadas) are `Bool` inputs.
* Art. 4: the maximum service period is the sum of the maximum durations of Lei 30/87 art. 27 n.os 2 and 3, which
  are not read here: they are parameters (`maxA`, `maxB`). The date of entry into force of the
  decree is a parameter. Without a written declaration within two months the military transit
  automatically; an opt-out after the deadline is ineffective (read: the declaration must be
  "apresentada no prazo máximo").
* Art. 4 n.º 3: the declaration is made to the military service, in an administrative procedure, so
  the end of the two months passes from a Saturday, Sunday or holiday to the next working day (DL
  4/2015 [anexo] art. 87 f)). The other reading moves it only from a Sunday or holiday (DL
  47344/1966 [anexo] art. 279 e)).
* Art. 16 n.º 3: monthly communication from the civil year in which the citizen turns 17 (no end year is stated);
  annual communication from the year he turns 19 to the year his military obligations end. n.º 7: the last two digits
  of the NIM are the year in which the citizen turns 20, i.e. `(birthYear + 20) % 100`.
* Art. 25 n.º 2 c) and art. 27: "aguardar classificação" requires a possible evolution within three months; the retest
  is in the 10 days after those three months and its result is only Apto or Inapto (`retestOutcome`).
  Art. 27 cites "alínea c) do n.º 3 do artigo 25.º"; art. 25 n.º 3 has no alíneas and the rule is in n.º 2 c). The
  words "que aguarde classificação" and "prazo ali previsto" identify the rule unambiguously, so this is a numbering
  slip (note, not a finding).
* Art. 28: validity of an Apto result is one year from the averbamento unless the branch fixes another period
  (`Option Nat` override, in months).
* Art. 29 n.º 1: c) death within the 5 days immediately before the tests; d) marriage within the 11 working days
  immediately before (working-day offset); i) exam on the test day or on the two following days. n.º 2: request in
  5 days from the test date, decision in 10 days (from the request; the statute does not say, read so).
* Art. 40 n.º 1 (convocation, Subsecção III) gives 10 days to justify a missed test, whereas art. 29 n.º 2 (general
  provisions, Subsecção I) requires the justification request within 5 days. `justification_windows_differ` shows a
  request on days 6–10 is late under art. 29 but avoids "compelido" under art. 40. Read as lex specialis for convoked
  citizens (art. 40 governs them), this is not reported as a finding; it is recorded here for the reviewer.
* Art. 37 n.º 1: priority factors as a lexicographic key: (a) unjustified failure first, then (b) younger age band
  (annual bands from 19, n.º 3; "por ordem sucessiva de faixas etárias" read as the 19-year-olds first), then (c) not
  married and not in união de facto. Random draw within equal keys (n.º 2) is not modelled.
* Art. 45 n.º 3: RC lasts at least 2 and at most 6 years (24..72 months), subject to LSM art. 28 n.º 3 (not read; a
  `Bool` exception flag lifts the ceiling). Art. 50: RV is 12 months. Art. 52 n.º 1: 4 months, extendable to 12.
* Art. 52 n.º 2-3: those excluded from the extension are ordered by group a) married/união de facto, b) dependants,
  c) only child, and within a group the younger is preferred. "preferindo os mais novos" is read as: the younger is
  excluded first (he is preferred for the exclusion benefit). n.º 5: documents at least 15 days before the extension.
* Art. 55 and 56: reserve of availability until age 35; for convocation it covers six years after the end of service,
  capped by the age limit (`convocationReserveEndAge`).
* Art. 57 n.º 3: the equivalent ceremony is available only while the citizen is 18.
* Art. 58 n.º 2: presumption of permanent residence abroad when residence started at least six months before the
  notification of the convocation (months as counts).
* Art. 65 n.º 2: the incorporation-exemption request is due by 15 days before incorporation, unless the determining
  fact could not be foreseen before that deadline.

## Findings
None.

## Left out
Art. 16 n.os 1, 2, 5 (data sources, list of data, access rights); art. 25 n.os 1, 3-5; art. 26 n.os 2-4 (place and
composition of the junta); art. 32 n.º 3 (special conditions by portaria); art. 39 n.º 1 (list of documents);
art. 45 n.os 1, 2, 4; art. 53 n.os 2, 5; art. 57 n.º 1.
-/

namespace Law.Acts.DL_289_2000.P013

/-! ## Decreto, art. 4.º — transitional regime -/

/-- The end of a period of an administrative procedure, passed from a Saturday, Sunday or holiday
to the next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimAdm (fim : Law.Date) : Law.Date :=
  Law.Date.ofDays (Law.Prazos.roll Law.Prazos.calendario.opn fim.toDays)

/-- Source: DL 289/2000 [decreto] art. 4 n.º 3 (vigor 1900-01-01). The opt-out declaration is timely
when filed by the end of the two months that follow the decree's entry into force. -/
def optOutTimely (entryIntoForce filed : Law.Date) : Bool :=
  decide (filed ≤ passaFimAdm (Law.Prazos.addMonths entryIntoForce 2))

/-- Source: DL 289/2000 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Military serving in RV, RC or SEN
destined to those forms at entry into force transit to the new RC unless they file a timely written
declaration to the contrary (`declared = none` means no declaration). -/
def transitsToNewRC (inRVorRCorSEN : Bool) (entryIntoForce : Law.Date)
    (declared : Option Law.Date) : Bool :=
  inRVorRCorSEN &&
    match declared with
    | none => true
    | some d => !optOutTimely entryIntoForce d

/-- Source: DL 289/2000 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Those transiting keep the possibility to serve for the
sum of the maximum durations of Lei 30/87 art. 27 n.os 2 and 3 (`maxA`, `maxB`, parameters). -/
def transitionalMaxService (maxA maxB : Nat) : Nat := maxA + maxB

/-- Source: DL 289/2000 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Those who opt for the new regime keep their seniority. -/
def seniorityAfterTransition (seniority : Nat) (transits : Bool) : Option Nat :=
  if transits then some seniority else none

theorem late_optout_still_transits (entry filed : Law.Date)
    (h : passaFimAdm (Law.Prazos.addMonths entry 2) < filed) :
    transitsToNewRC true entry (some filed) = true := by
  have hn : ¬ filed ≤ passaFimAdm (Law.Prazos.addMonths entry 2) := Nat.not_le.mpr h
  simp [transitsToNewRC, optOutTimely, hn]

/-- With an entry into force supposed on 20 November 2000, the two months end on Saturday, 20
January 2001: a declaration of Monday the 22nd is in time, one of 9 February is not. -/
example : optOutTimely ⟨2000, 11, 20⟩ ⟨2001, 1, 22⟩ = true ∧
    optOutTimely ⟨2000, 11, 20⟩ ⟨2001, 1, 23⟩ = false ∧
    optOutTimely ⟨2000, 11, 20⟩ ⟨2001, 2, 9⟩ = false := by
  decide +kernel

/-! ## Anexo, art. 16.º — recenseamento -/

/-- Source: DL 289/2000 [anexo] art. 16 n.º 3 a) (vigor 2009-03-03). Monthly communication by the IRN from the civil year
in which the citizen turns 17. -/
def monthlyCommunication (birthYear year : Nat) : Bool := birthYear + 17 ≤ year

/-- Source: DL 289/2000 [anexo] art. 16 n.º 3 b) (vigor 2009-03-03). Annual communication from the year the citizen turns 19
until 31 December of the year his military obligations end. -/
def annualCommunication (birthYear obligationsEndYear year : Nat) : Bool :=
  birthYear + 19 ≤ year && year ≤ obligationsEndYear

/-- Source: DL 289/2000 [anexo] art. 16 n.º 4 (vigor 2009-03-03). The data are kept until 31 December of the year after the
one in which the citizen ceases to be subject to military obligations. -/
def retentionUntil (obligationsEndYear : Nat) : Law.Date := ⟨obligationsEndYear + 1, 12, 31⟩

/-- Source: DL 289/2000 [anexo] art. 16 n.º 7 (vigor 2009-03-03). NIM: eight digits, the first six random, the last two the
year in which the citizen turns 20. -/
def nim (random6 birthYear : Nat) : Nat := (random6 % 1000000) * 100 + (birthYear + 20) % 100

theorem nim_eight_digits (r b : Nat) : nim r b < 100000000 := by
  unfold nim; have := Nat.mod_lt r (by decide : 0 < 1000000); have := Nat.mod_lt (b+20) (by decide : 0 < 100); omega

theorem nim_suffix (r b : Nat) : nim r b % 100 = (b + 20) % 100 := by
  unfold nim; omega

/-- The data are kept at least one full year after annual communication stops. -/
theorem retention_after_last_communication (b e y : Nat) (h : annualCommunication b e y = true) :
    y < (retentionUntil e).y := by
  simp [annualCommunication, retentionUntil] at *; omega

/-! ## Arts. 25.º–29.º — classification tests -/

inductive Classification | apto | inapto | aguardar
  deriving DecidableEq, Repr

/-- Source: DL 289/2000 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Apto if the profile is met; otherwise awaiting
classification when evolution to the profile within the next three months is possible; otherwise Inapto. -/
def classify (meetsProfile : Bool) (monthsToPossibleEvolution : Option Nat) : Classification :=
  if meetsProfile then .apto
  else match monthsToPossibleEvolution with
    | some m => if m ≤ 3 then .aguardar else .inapto
    | none => .inapto

/-- Source: DL 289/2000 [anexo] art. 25 n.º 3 (vigor 1900-01-01). A reasoned declaration is delivered for Inapto and
awaiting classification. -/
def reasonedDeclarationDue (c : Classification) : Bool := c != .apto

/-- Source: DL 289/2000 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Hierarchical appeal to the DGPRM head: filed within 5
days of notification; decided within 30 days on a new examination. -/
def appealTimely (daysAfterNotification : Nat) : Bool := daysAfterNotification ≤ 5

/-- Source: DL 289/2000 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Last day for the appeal decision (days after filing). -/
def appealDecisionDeadline (filingDay : Nat) : Nat := filingDay + 30

/-- Source: DL 289/2000 [anexo] art. 26 n.º 3 (vigor 1900-01-01). The junta de revisão: DGPRM and branch representatives,
plus the appellant's representative only if requested. -/
def juntaSize (appellantRequestsRep : Bool) : Nat := if appellantRequestsRep then 3 else 2

/-- Source: DL 289/2000 [anexo] art. 27 (vigor 1900-01-01). Retest window for a citizen awaiting classification: within the
10 days after the three months of art. 25 n.º 2 c); `day` counts days after the end of those three months. -/
def retestInWindow (day : Nat) : Bool := 1 ≤ day && day ≤ 10

/-- Source: DL 289/2000 [anexo] art. 27 (vigor 1900-01-01). On retest the citizen is classified only Apto or Inapto. -/
def retestOutcome (meetsProfile : Bool) : Classification := if meetsProfile then .apto else .inapto

theorem retest_never_awaits (b : Bool) : retestOutcome b ≠ .aguardar := by cases b <;> decide

/-- Source: DL 289/2000 [anexo] art. 28 (vigor 1900-01-01). Validity of an Apto result, in months from the averbamento:
12 by default, or the period fixed by the branch. -/
def aptoValidityMonths (branchOverride : Option Nat) : Nat := branchOverride.getD 12

/-- Source: DL 289/2000 [anexo] art. 28 (vigor 1900-01-01). Is an Apto result still valid on
`today`, counting from the day of the averbamento? -/
def aptoStillValid (branchOverride : Option Nat) (averbamento today : Law.Date) : Bool :=
  decide (averbamento ≤ today) &&
    decide (today ≤ Law.Prazos.addMonths averbamento (aptoValidityMonths branchOverride))

/-- Averbado on 10 January 2025: not valid the day before, valid on 10 January 2026, and no longer
twenty days later. -/
example : aptoStillValid none ⟨2025, 1, 10⟩ ⟨2025, 1, 9⟩ = false ∧
    aptoStillValid none ⟨2025, 1, 10⟩ ⟨2026, 1, 10⟩ = true ∧
    aptoStillValid none ⟨2025, 1, 10⟩ ⟨2026, 1, 30⟩ = false := by
  decide

/-- Facts relevant to justifying an absence from the tests (art. 29 n.º 1). Day offsets count backwards (days before
the test) or forwards (days after) as named. -/
structure AbsenceFacts where
  illnessPreventing : Bool := false
  familyIllnessAssistanceIndispensable : Bool := false
  /-- days before the test on which a spouse, ascendant, descendant or sibling died -/
  closeDeathDaysBefore : Option Nat := none
  /-- working days before the test on which the citizen married (1 = the working day immediately before) -/
  marriageWorkingDaysBefore : Option Nat := none
  maternityArt10 : Bool := false
  paternityArt11 : Bool := false
  adoptionArt13 : Bool := false
  hospitalisedOrDetained : Bool := false
  /-- days after the test day of an exam in a recognised school (0 = same day) -/
  examDaysAfter : Option Nat := none
  justImpediment : Bool := false

/-- Source: DL 289/2000 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Closed list of justified absences from the tests. -/
def absenceJustified (f : AbsenceFacts) : Bool :=
  f.illnessPreventing || f.familyIllnessAssistanceIndispensable ||
  (match f.closeDeathDaysBefore with | some d => d ≤ 5 | none => false) ||
  (match f.marriageWorkingDaysBefore with | some d => 1 ≤ d && d ≤ 11 | none => false) ||
  f.maternityArt10 || f.paternityArt11 || f.adoptionArt13 || f.hospitalisedOrDetained ||
  (match f.examDaysAfter with | some d => d ≤ 2 | none => false) ||
  f.justImpediment

/-- Source: DL 289/2000 [anexo] art. 29 n.º 2 (vigor 1900-01-01). The justification request is due within 5 days of the
scheduled test date, with documentary proof. -/
def justificationRequestTimely (daysAfterTest : Nat) (withProof : Bool) : Bool := daysAfterTest ≤ 5 && withProof

/-- Source: DL 289/2000 [anexo] art. 29 n.º 2 (vigor 1900-01-01). Final decision within 10 days (counted from the request). -/
def justificationDecisionDeadline (requestDay : Nat) : Nat := requestDay + 10

/-- Source: DL 289/2000 [anexo] art. 29 n.º 3 (vigor 1900-01-01). The notification of the final decision must carry a new
test date. -/
def decisionNotificationValid (hasNewTestDate : Bool) : Bool := hasNewTestDate

/-! ## Arts. 32.º, 34.º — recrutamento normal -/

/-- Source: DL 289/2000 [anexo] art. 32 n.º 2 (vigor 1900-01-01). General admission conditions (all cumulative). -/
def generalAdmission (portuguese : Bool) (age : Nat) (fit notBarredPublicFunctions notSentencedEffectivePrison
    militaryRegular adequateEducation : Bool) : Bool :=
  portuguese && 18 ≤ age && fit && notBarredPublicFunctions && notSentencedEffectivePrison &&
    militaryRegular && adequateEducation

theorem minors_never_admitted (p f a b c d : Bool) (age : Nat) (h : age < 18) :
    generalAdmission p age f a b c d = false := by
  simp [generalAdmission]; intros; omega

/-- Source: DL 289/2000 [anexo] art. 34 n.º 1 (vigor 1900-01-01). The candidature lapses if there is no incorporation
within one year (12 months) of its formalisation; also lapses on unjustified absence from a test (n.º 2). -/
def candidatureLapsed (formalised today : Date) (incorporation : Option Date)
    (unjustifiedAbsence : Bool) : Bool :=
  unjustifiedAbsence ||
    Law.Prazos.emFalta (Law.Prazos.passaFim (Law.Prazos.addMonths formalised 12)) today
      incorporation

/-- Formalised on 10 March 2025: on 10 March 2026 it has not lapsed, the next day it has. -/
example : [10, 11].map (fun d => candidatureLapsed ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ none false) =
    [false, true] := by
  decide +kernel

/-- Source: DL 289/2000 [anexo] art. 34 n.º 3 (vigor 1900-01-01). After lapse by unjustified absence, a new candidature
only after 90 days. -/
def newCandidatureAllowed (daysSinceLapse : Nat) : Bool := 90 ≤ daysSinceLapse

/-! ## Arts. 37.º–42.º — recrutamento excepcional (convocação) -/

/-- Source: DL 289/2000 [anexo] art. 37 n.os 1 e 3 (vigor 1900-01-01). Priority key for the reserve contingents (lower
is called first): unjustified failure of military duties, then annual age band from 19 (younger band first), then
not married / not in união de facto. Below 19 the citizen is not in the band list (`none`). -/
def contingentKey (unjustifiedFailure : Bool) (age : Nat) (marriedOrUnion : Bool) : Option (Nat × Nat × Nat) :=
  if unjustifiedFailure then some (0, 0, 0)
  else if age < 19 then none
  else some (1, age - 19, if marriedOrUnion then 1 else 0)

/-- Lexicographic order on keys. -/
def keyBefore : Nat × Nat × Nat → Nat × Nat × Nat → Bool
  | (a1, b1, c1), (a2, b2, c2) => a1 < a2 || (a1 == a2 && (b1 < b2 || (b1 == b2 && c1 < c2)))

theorem failure_first (age : Nat) (m : Bool) (h : 19 ≤ age) :
    ∃ k1 k2, contingentKey true 30 true = some k1 ∧ contingentKey false age m = some k2 ∧ keyBefore k1 k2 = true := by
  refine ⟨(0, 0, 0), (1, age - 19, if m then 1 else 0), rfl, ?_, ?_⟩
  · have : ¬ age < 19 := by omega
    simp [contingentKey, this]
  · simp [keyBefore]

/-- Source: DL 289/2000 [anexo] art. 39 n.º 2 (vigor 1900-01-01). Documentary proof of declared facts counts only if
delivered within 10 days of presentation for the tests. -/
def declaredFactRelevant (proofDay : Nat) : Bool := proofDay ≤ 10

/-- Source: DL 289/2000 [anexo] art. 40 n.º 1 (vigor 1900-01-01). A convoked citizen who misses a test and does not justify
within 10 days, or refuses a test, is noted "compelido". -/
def notedCompelled (missed : Bool) (justificationDay : Option Nat) (refused : Bool) : Bool :=
  refused || (missed && match justificationDay with | some d => 10 < d | none => true)

/-- Source: DL 289/2000 [anexo] art. 40 n.º 2 (vigor 1900-01-01). Whatever the decision on the justification, a new test
is notified immediately after a missed test. -/
def newTestNotified (missed : Bool) : Bool := missed

/-- Art. 29 n.º 2 (5 days) and art. 40 n.º 1 (10 days) give different windows: a request on day 6–10 is late under
the general rule but avoids "compelido" under the convocation rule. -/
theorem justification_windows_differ (d : Nat) (h1 : 5 < d) (h2 : d ≤ 10) :
    justificationRequestTimely d true = false ∧ notedCompelled true (some d) false = false := by
  simp [justificationRequestTimely, notedCompelled]; omega

/-- Source: DL 289/2000 [anexo] art. 42 (vigor 1900-01-01). The convocation lapses if the recruit is not incorporated
within 60 days of the end of the classification tests. -/
def convocationLapsed (daysSinceTestsEnd : Nat) (incorporated : Bool) : Bool :=
  !incorporated && 60 < daysSinceTestsEnd

/-! ## Arts. 45.º–53.º — forms of service -/

/-- Source: DL 289/2000 [anexo] art. 45 n.º 3 (vigor 1900-01-01). RC lasts at least two and at most six years (months),
the ceiling being subject to LSM art. 28 n.º 3 (`lsmException`). -/
def rcDurationValid (months : Nat) (lsmException : Bool) : Bool :=
  24 ≤ months && (months ≤ 72 || lsmException)

/-- Source: DL 289/2000 [anexo] art. 48 n.os 2-3 (vigor 1900-01-01). Rescission during the experimental period: written,
at least five days in advance, and reasoned when it is the branch's initiative. -/
def experimentalRescissionValid (inExperimentalPeriod written : Bool) (noticeDays : Nat) (byBranch reasoned : Bool) :
    Bool :=
  inExperimentalPeriod && written && 5 ≤ noticeDays && (!byBranch || reasoned)

/-- Source: DL 289/2000 [anexo] art. 50 n.º 1 (vigor 1900-01-01). RV lasts 12 months. -/
def rvMonths : Nat := 12

/-- RV is shorter than the minimum RC (art. 50 n.º 1 vs art. 45 n.º 3), so the RC rules apply to RV only "com as
necessárias adaptações" (art. 50 n.º 2): the RC duration rule cannot apply as is. -/
theorem rv_below_rc_minimum (e : Bool) : rcDurationValid rvMonths e = false := by
  cases e <;> decide

/-- Source: DL 289/2000 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Service under convocation: 4 months, extendable up to a
total of 12 months. -/
def convocationServiceValid (months : Nat) (extended : Bool) : Bool :=
  if extended then 4 < months && months ≤ 12 else months == 4

/-- Exclusion group for the extension (art. 52 n.º 2), 0 = married/união de facto, 1 = dependants, 2 = only child,
3 = none. -/
def exclusionGroup (marriedOrUnion dependants onlyChild : Bool) : Nat :=
  if marriedOrUnion then 0 else if dependants then 1 else if onlyChild then 2 else 3

/-- Source: DL 289/2000 [anexo] art. 52 n.os 2-3 (vigor 1900-01-01). `x` is excluded from the extension before `y`: lower
group first; within a group the younger first. Group 3 is never excluded on these grounds. -/
def excludedBefore (gx ax gy ay : Nat) : Bool :=
  gx < 3 && (gx < gy || (gx == gy && ax < ay))

/-- Source: DL 289/2000 [anexo] art. 52 n.º 5 (vigor 1900-01-01). Authentic documents must be delivered at least 15 days
before the planned extension date. -/
def extensionDocsTimely (daysBeforeExtension : Nat) : Bool := 15 ≤ daysBeforeExtension

/-- Source: DL 289/2000 [anexo] art. 53 n.º 1 (vigor 1900-01-01). A recruit who does not present himself must communicate
the reasons within 48 hours. -/
def nonPresentationNoticeTimely (hoursAfter : Nat) : Bool := hoursAfter ≤ 48

/-- Source: DL 289/2000 [anexo] art. 53 n.º 3 (vigor 1900-01-01). Written decision on the justification within 30 days. -/
def incorporationJustificationDecisionDeadline (requestDay : Nat) : Nat := requestDay + 30

/-- Source: DL 289/2000 [anexo] art. 53 n.º 4 (vigor 1900-01-01). Justifying motives: those of art. 29 n.º 1 or exercise of
LPMP rights. -/
def incorporationAbsenceJustified (f : AbsenceFacts) (lpmpRights : Bool) : Bool :=
  absenceJustified f || lpmpRights

/-- Source: DL 289/2000 [anexo] art. 53 n.º 6 (vigor 1900-01-01). Unjustified (or not atendível) recruits who on
presentation can no longer pass basic training move to the recruitment reserve. -/
def toRecruitmentReserve (justifiedAndAtendivel canStillPassBasicTraining : Bool) : Bool :=
  !justifiedAndAtendivel && !canStillPassBasicTraining

/-! ## Arts. 55.º–56.º — reserva de disponibilidade -/

/-- Source: DL 289/2000 [anexo] art. 55 (vigor 1900-01-01). Those who end RC/RV, end convocation/mobilisation service,
or leave the QP while fit for convocation transit to the reserve of availability, until age 35. -/
def inAvailabilityReserve (endedRCorRV endedConvocation leftQPStillFit : Bool) (age : Nat) : Bool :=
  (endedRCorRV || endedConvocation || leftQPStillFit) && age < 35

/-- Source: DL 289/2000 [anexo] art. 56 (vigor 1900-01-01). For convocation the reserve covers six years after the end of
effective service, capped by the age 35 limit of art. 55; returns the age at which it ends. -/
def convocationReserveEndAge (ageAtEndOfService : Nat) : Nat := min (ageAtEndOfService + 6) 35

/-- The six-year convocation reserve is cut short for anyone ending service after age 29. -/
theorem reserve_cut_short (a : Nat) (h : 29 < a) : convocationReserveEndAge a < a + 6 := by
  unfold convocationReserveEndAge; omega

/-! ## Arts. 57.º–65.º — Dia da Defesa Nacional, dispensa, adiamento -/

/-- Source: DL 289/2000 [anexo] art. 57 n.os 2-3 (vigor 1900-01-01). Attendance at the Dia da Defesa Nacional is postponed
in the cases of art. 29 n.º 1; the postponed citizen attends an equivalent ceremony only while still 18. -/
def equivalentCeremonyDue (f : AbsenceFacts) (age : Nat) : Bool := absenceJustified f && age == 18

/-- Source: DL 289/2000 [anexo] art. 58 n.º 2 (vigor 1900-01-01). Permanent legal residence abroad is presumed when it has
lasted at least six months at the notification of the convocation. -/
def residenceAbroadPresumed (monthsResidentAtNotification : Nat) : Bool := 6 ≤ monthsResidentAtNotification

inductive StudyStage | notYetHigherEd | enrolledUnderOneYear | enrolledOverOneYear | postgraduate
  deriving DecidableEq, Repr

inductive StudyProof | habilitacoes | matricula | aproveitamentoAnoAnterior | inscricaoPosGraduacao
  deriving DecidableEq, Repr

/-- Source: DL 289/2000 [anexo] art. 63 (vigor 1900-01-01). Document proving the higher-education postponement ground, by
stage of studies. -/
def requiredStudyProof : StudyStage → StudyProof
  | .notYetHigherEd => .habilitacoes
  | .enrolledUnderOneYear => .matricula
  | .enrolledOverOneYear => .aproveitamentoAnoAnterior
  | .postgraduate => .inscricaoPosGraduacao

/-- Source: DL 289/2000 [anexo] art. 65 n.º 1 (vigor 1900-01-01). Request for postponement/exemption from the tests within
15 days of notification. -/
def testExemptionRequestTimely (daysAfterNotification : Nat) : Bool := daysAfterNotification ≤ 15

/-- Source: DL 289/2000 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Request for exemption from incorporation up to 15 days
before incorporation, unless the determining fact could not be foreseen before that deadline. -/
def incorporationExemptionRequestTimely (daysBeforeIncorporation : Nat) (unforeseeable : Bool) : Bool :=
  15 ≤ daysBeforeIncorporation || unforeseeable

/-- Source: DL 289/2000 [anexo] art. 65 n.º 4 (vigor 1900-01-01). Decision within 10 days of the request's entry. -/
def exemptionDecisionDeadline (entryDay : Nat) : Nat := entryDay + 10

end Law.Acts.DL_289_2000.P013
