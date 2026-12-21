import Law.Common

/-!
# Varios batch 1835: DL 57/2008, DL 145/2015, DL 66/2017, DL 26/2021, DRR 5/2025/M, Lei 36/1994, Portaria 142-B/2012

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 57/2008 [corpo] art. 20` (unfair commercial practices, interim measures): who may complain (n.º 1),
  the measure needs no fault or proof of damage (n.º 2) but a prior plausibility judgment (n.º 3); prior hearing of the
  trader with three business days to answer (n.º 4), waived in the cases of n.º 5; expiry of the measure (n.º 6); appeal (n.º 7).
* `DL 145/2015 [corpo] art. 5`: record keeping for plant protection products, kept at least five years.
* `DL 145/2015 [corpo] art. 6`: sales data of year Y sent to DGAV by 1 April of Y+1.
* `DL 145/2015 [corpo] art. 12`: provisional sale authorisations granted before entry into force keep one-year validity, renewable.
* `DL 145/2015 [corpo] art. 14`: every offence of n.º 1 a)-k) is a "contraordenação económica muito grave"; attempt and negligence punishable.
* `DL 66/2017 [corpo] art. 2 d)` and `art. 6-A`: the UGF area rule (each plot at most 50 ha, total 100 to 5000 ha) and the recognition requirements.
* `DL 66/2017 [corpo] art. 8`: five years to start forest certification, certificate by the end of the sixth year.
* `DL 66/2017 [corpo] art. 10`: 15-day duty to report changes, annual certification proof.
* `DL 66/2017 [corpo] art. 11`: verification of requirements every two years.
* `DL 26/2021 [corpo] art. 8`: inventory information due 60 days after the platform is available, updates within 30 days of the fact,
  MAI properties reserved for security forces.
* `DL 26/2021 [corpo] art. 13`: ISS opinion (30 days) except for art. 8 n.º 6 applications; 20-year lock on the use of financed housing and
  full repayment on earlier withdrawal; the whole article is in chapter IV, so it is gated by art. 18 n.º 2.
* `DL 26/2021 [corpo] art. 18`: entry into force the day after publication (2021-03-31), chapter IV until 2026-08-31.
* `DRR 5/2025/M [corpo] art. 12`: 45-day deadline for the restructuring proposals, composition of the management units, prior favourable opinion.
* `Lei 36/1994 [corpo] art. 15`: entry into force 90 days after publication (1994-09-29).
* `Portaria 142-B/2012 [corpo] arts. 3, 4, 5, 6, 7`: SNS coverage of non-urgent patient transport, proof of the conditions,
  transport mode and route deviations, companion.

## Modelling choices and readings
* Dates use `Law.Date`. "N dias" deadlines are calendar days added with `Date.addDays` (no CPA suspension rules are in these texts).
  "N anos" uses `addYears` (same day and month, clamped to 28 February when 29 February does not exist; a reading).
* DL 57/2008 art. 20 n.º 4: business days are not computable without a holiday calendar, so the number of business days elapsed since
  notification is an input. Reading: the measure may be adopted once the three business days have run or the trader has answered.
  "Sempre que possível" is a `Bool` input. N.º 6 only fixes the end of the measure when its term precedes the final decision (`none` otherwise).
* DL 145/2015 art. 12: validity counted from the grant date (the article does not say); renewals are a count input.
  The entry-into-force date of DL 145/2015 is a parameter (not read).
* DL 66/2017 art. 8: "até ao final do sexto ano de reconhecimento" is read as the sixth anniversary of recognition.
* Portaria 142-B/2012: percentages are whole percent; judgments of doctors and of the SNS bodies are `Bool` inputs.
  Art. 4 n.º 2 b) "decorrente das situações previstas no n.º 1 do artigo anterior" is read as the clinical situations only, since art. 4 n.º 1
  excludes patients in the full art. 3 n.º 1 situation (which includes economic insufficiency).
  Art. 6 n.º 4 "iguais ou inferiores a 10 km ou 30 minutos" is read disjunctively (`deviationOk`); the conjunctive reading
  (`deviationOkBoth`) is stricter (`art6_readings_differ`).
  Art. 7: the list is "nomeadamente" (illustrative); the operative condition is the doctor's justification.

## Findings
* `art5_exactly60_no_certificate` (depends on the reading): Portaria 142-B/2012 art. 3 n.º 1 a)
  covers «Incapacidade igual ou superior a 60 %» and art. 4 n.º 2 d) a «grau de incapacidade igual
  ou superior a 60 %», but by art. 5 n.º 4 it is «A comprovação da incapacidade superior a 60%» that
  «depende ainda da apresentação de atestado médico de incapacidades multiusos». If «superior» is
  strict, a patient with exactly 60 % qualifies and needs no certificate. If n.º 4 refers to the
  incapacity that gives the right to the transport, which includes exactly 60 %, that patient needs
  it too and the defect disappears. No paragraph says so.

## Notes (not findings)
* Art. 3 n.º 3 of the Portaria covers VDTD transport for anyone economically insufficient whose clinical situation justifies it, so the
  list in n.º 1 a)-c) only adds coverage for ambulance transport (`art3_vdtd_reduces`).
* Art. 5 n.º 3 of the Portaria cites "alínea c) do n.º 1 do artigo 4.º"; art. 4 n.º 1 has no alíneas. The case needing prior
  authorisation is art. 4 n.º 2 f), which carries that requirement itself, so nothing is lost. Art. 5 n.º 5 cites "artigos 4.º e 5.º"
  (presumably 3.º and 4.º); harmless.
* DL 26/2021 art. 13 n.ºs 10-11 (20-year lock) sit in chapter IV, which lapses on 2026-08-31 (art. 18 n.º 2). For any housing made
  available from September 2006 on the 20-year lock ends after the sunset (`art13_lock_outlives_chapterIV`). Whether the obligation survives the
  sunset is a question of intertemporal law outside these texts, so this is recorded as a note.
* DL 145/2015 art. 14 f) (failure to keep records for five years) matches art. 5 n.º 3 ("pelo menos cinco anos") exactly (`art14f_matches_art5`).
* DL 66/2017 art. 2 d) and art. 6-A d) state the same area rule (`ugf_area_same`).

## Left out
The RJCE frames themselves (not in these texts); DL 57/2008 art. 20 n.º 5 c) public consultation; the record contents of DL 145/2015 art. 5
n.ºs 1-2 and the reference to Lei 26/2013 (n.º 4); DL 66/2017 art. 6-A a) (objectives of art. 3 n.º 2, not read) is a `Bool` input.
-/

namespace Law.Acts.Varios.P1835

open Law

/-- Same day and month `k` years later, clamped to the last day of the month (29 February). -/
def addYears (t : Date) (k : Nat) : Date :=
  let y := t.y + k
  ⟨y, t.m, min t.d (Date.daysInMonth y t.m)⟩

/-! ## DL 57/2008 art. 20 -/

/-- Source: DL 57/2008 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Any person with a legitimate interest (competitors included) may complain. -/
def mayComplain (legitimateInterest : Bool) : Bool := legitimateInterest

/-- Source: DL 57/2008 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Interim measure (temporary cessation, or prior ban of an imminent practice)
is available whenever the prior plausibility judgment of n.º 3 is positive; fault and real damage are irrelevant. -/
def measureAvailable (plausibleUnfairPractice : Bool) (_fault _realDamage : Bool) : Bool :=
  plausibleUnfairPractice

/-- Source: DL 57/2008 [corpo] art. 20 n.º 5 (vigor 1900-01-01). Grounds that exclude the hearing: a) urgency, b) the hearing would
compromise the decision, c) too many interested parties. -/
structure HearingWaiver where
  urgent : Bool
  compromisesDecision : Bool
  tooManyInterested : Bool

/-- Source: DL 57/2008 [corpo] art. 20 n.º 4 (vigor 1900-01-01). The trader is heard first "sempre que possível", unless n.º 5 applies. -/
def hearingRequired (possible : Bool) (w : HearingWaiver) : Bool :=
  possible && !(w.urgent || w.compromisesDecision || w.tooManyInterested)

/-- Source: DL 57/2008 [corpo] art. 20 n.º 4 (vigor 1900-01-01). The trader has three business days after notification to answer. -/
def hearingDays : Nat := 3

/-- Source: DL 57/2008 [corpo] art. 20 n.ºs 2-5 (vigor 1900-01-01). The measure may be adopted now: it is available and either no hearing is
required or the trader was notified and has answered or three business days have elapsed. -/
def mayAdoptMeasure (plausible possible : Bool) (w : HearingWaiver) (notified answered : Bool)
    (businessDaysElapsed : Nat) : Bool :=
  measureAvailable plausible false false &&
    (!hearingRequired possible w || (notified && (answered || decide (hearingDays ≤ businessDaysElapsed))))

/-- Source: DL 57/2008 [corpo] art. 20 n.º 6 (vigor 1900-01-01). The measure ends at its own term when that term precedes the final decision
(administrative or on appeal); otherwise this article does not fix the end. -/
def measureEnd (term finalDecision : Date) : Option Date :=
  if term < finalDecision then some term else none

/-- Source: DL 57/2008 [corpo] art. 20 n.º 7 (vigor 1900-01-01). An appeal always lies to the court of the area where the practice occurred. -/
def appealAvailable : Bool := true

theorem art20_waiver_any_ground (p : Bool) (w : HearingWaiver)
    (h : w.urgent || w.compromisesDecision || w.tooManyInterested) : hearingRequired p w = false := by
  simp [hearingRequired, h]

/-- Without notification, a measure that needs a hearing cannot be adopted, however many days pass. -/
theorem art20_no_notification_blocks (pl : Bool) (w : HearingWaiver) (n : Nat) (a : Bool)
    (h : hearingRequired true w = true) : mayAdoptMeasure pl true w false a n = false := by
  simp [mayAdoptMeasure, h]

/-! ## DL 145/2015 arts. 5, 6, 12, 14 -/

/-- Source: DL 145/2015 [corpo] art. 5 n.º 3 (vigor 1900-01-01). Records are kept for at least five years. -/
def recordRetentionYears : Nat := 5

/-- Source: DL 145/2015 [corpo] art. 5 n.ºs 1-3 (vigor 1900-01-01). The operator (producer, supplier, distributor, importer or exporter
acting in Portugal) complies if it keeps an up-to-date record and has kept it for at least five years (or since it was made, if younger). -/
def art5Compliant (operatorInScope keepsRecord : Bool) (yearsKept recordAgeYears : Nat) : Bool :=
  !operatorInScope || (keepsRecord && decide (min recordAgeYears recordRetentionYears ≤ yearsKept))

/-- Source: DL 145/2015 [corpo] art. 6 (vigor 1900-01-01). Sales quantities (kg) of year `y` are due to DGAV by 1 April of `y+1`. -/
def salesDataDue (salesYear : Nat) : Date := ⟨salesYear + 1, 4, 1⟩

/-- Source: DL 145/2015 [corpo] art. 6 (vigor 1900-01-01). An authorisation holder complies if it sent the data on or before the due date. -/
def salesDataOnTime (salesYear : Nat) (sent : Date) : Bool := decide (sent ≤ salesDataDue salesYear)

/-- Source: DL 145/2015 [corpo] art. 12 (vigor 1900-01-01). A provisional sale authorisation granted before entry into force is valid on
date `t` within one year from the grant, extended by one year per renewal. -/
def provisionalValid (entryIntoForce granted t : Date) (renewals : Nat) : Bool :=
  decide (granted < entryIntoForce) && decide (granted ≤ t) && decide (t < addYears granted (1 + renewals))

/-- Source: DL 145/2015 [corpo] art. 14 n.º 1 (vigor 2021-07-28). The offences a) to k). -/
inductive Offence145 | a | b | c | d | e | f | g | h | i | j | k
  deriving DecidableEq, Repr

inductive RJCEClass | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 145/2015 [corpo] art. 14 n.º 1 (vigor 2021-07-28). Every listed offence is "contraordenação económica muito grave" (RJCE). -/
def offenceClass (_ : Offence145) : RJCEClass := .muitoGrave

/-- Source: DL 145/2015 [corpo] art. 14 n.º 2 (vigor 2021-07-28). Attempt and negligence are punishable under the RJCE. -/
def attemptPunishable : Bool := true
/-- Source: DL 145/2015 [corpo] art. 14 n.º 2 (vigor 2021-07-28). Negligence is punishable under the RJCE. -/
def negligencePunishable : Bool := true

/-- Source: DL 145/2015 [corpo] art. 14 n.º 1 f) (vigor 2021-07-28). Offence f): not keeping a record, or not keeping it for five years. -/
def offenceF (operatorInScope keepsRecord : Bool) (yearsKept recordAgeYears : Nat) : Bool :=
  operatorInScope && (!keepsRecord || decide (yearsKept < min recordAgeYears 5))

/-- Source: DL 145/2015 [corpo] art. 14 n.º 1 i) (vigor 2021-07-28). Offence i): sales data not made available as art. 6 requires. -/
def offenceI (salesYear : Nat) (sent : Option Date) : Bool :=
  match sent with
  | none => true
  | some d => !salesDataOnTime salesYear d

theorem art14f_matches_art5 (o k : Bool) (y a : Nat) :
    offenceF o k y a = !art5Compliant o k y a := by
  cases o <;> cases k <;> simp [offenceF, art5Compliant, recordRetentionYears]
  by_cases h : y < min a 5
  · simp [h, Nat.not_le.mpr h]
  · simp [h, Nat.not_lt.mp h]

theorem art14_all_muito_grave : ∀ o : Offence145, offenceClass o = .muitoGrave := fun _ => rfl

/-! ## DL 66/2017 arts. 2, 6-A, 8, 10, 11 -/

/-- Source: DL 66/2017 [corpo] art. 2 d) (vigor 2017-12-24). UGF area rule: contiguous rural plots of at most 50 ha each, total area
from 100 to 5000 ha (hectares, whole numbers). -/
def ugfAreaOkDef (plots : List Nat) : Bool :=
  plots.all (· ≤ 50) && decide (100 ≤ plots.sum) && decide (plots.sum ≤ 5000)

/-- Source: DL 66/2017 [corpo] art. 6-A d) (vigor 2017-12-24). Recognition area requirement: assets of 100 to 5000 ha of contiguous plots,
each at most 50 ha. -/
def ugfAreaOkReq (plots : List Nat) : Bool :=
  decide (100 ≤ plots.sum) && decide (plots.sum ≤ 5000) && plots.all (· ≤ 50)

inductive UgfForm | agriculturalCooperative | associationWithLegalPersonality | other
  deriving DecidableEq, Repr

structure UgfApplicant where
  pursuesArt3Objectives : Bool
  mainObjectForestry : Bool
  complementaryHarmsMain : Bool
  form : UgfForm
  plots : List Nat
  plotsContiguous : Bool
  adequateManagement : Bool

/-- Source: DL 66/2017 [corpo] art. 6-A (vigor 2017-12-24). Requirements a) to e) for recognition as UGF. -/
def ugfRecognisable (u : UgfApplicant) : Bool :=
  u.pursuesArt3Objectives && u.mainObjectForestry && !u.complementaryHarmsMain &&
  (u.form != .other) && u.plotsContiguous && ugfAreaOkReq u.plots && u.adequateManagement

theorem ugf_area_same (p : List Nat) : ugfAreaOkDef p = ugfAreaOkReq p := by
  simp only [ugfAreaOkDef, ugfAreaOkReq]
  cases p.all (· ≤ 50) <;> simp

/-- A UGF needs at least two plots: one plot is at most 50 ha, below the 100 ha minimum. -/
theorem ugf_needs_two_plots (x : Nat) : ugfAreaOkReq [x] = false := by
  simp [ugfAreaOkReq]; omega

/-- Source: DL 66/2017 [corpo] art. 8 (vigor 2017-12-24). Latest date to start forest certification: five years from recognition. -/
def certStartDeadline (recognised : Date) : Date := addYears recognised 5

/-- Source: DL 66/2017 [corpo] art. 8 (vigor 2017-12-24). Latest date to obtain the certificate: end of the sixth year of recognition. -/
def certObtainDeadline (recognised : Date) : Date := addYears recognised 6

/-- Source: DL 66/2017 [corpo] art. 8 (vigor 2017-12-24). A recognised EGF complies if it started on time and holds the certificate on time. -/
def certCompliant (recognised : Date) (started obtained : Option Date) (today : Date) : Bool :=
  (match started with
   | some s => decide (s ≤ certStartDeadline recognised)
   | none => decide (today ≤ certStartDeadline recognised)) &&
  (match obtained with
   | some o => decide (o ≤ certObtainDeadline recognised)
   | none => decide (today ≤ certObtainDeadline recognised))

/-- Source: DL 66/2017 [corpo] art. 10 a) (vigor 2017-12-24). Changes to statutes or to assets under management: report to ICNF within 15 days. -/
def changeReportDeadline (occurred : Date) : Date := Date.addDays occurred 15

/-- Source: DL 66/2017 [corpo] art. 10 a) (vigor 2017-12-24). The report was made on time. -/
def changeReportedOnTime (occurred reported : Date) : Bool := decide (reported ≤ changeReportDeadline occurred)

/-- Source: DL 66/2017 [corpo] art. 10 b) (vigor 2017-12-24). The certification proof is sent every year: compliant in year `y` iff some
proof was sent in `y`. -/
def annualProofSent (y : Nat) (sentYears : List Nat) : Bool := sentYears.contains y

/-- Source: DL 66/2017 [corpo] art. 11 (vigor 1900-01-01). ICNF verifies the requirements every two years: the next verification is due two
years after the previous one (or after recognition). -/
def nextVerification (last : Date) : Date := addYears last 2

/-! ## DL 26/2021 arts. 8, 13, 18 -/

/-- Source: DL 26/2021 [corpo] art. 18 n.º 1 (vigor 1900-01-01). Published 2021-03-31, in force the following day. -/
def dl26EntryIntoForce : Date := Date.addDays ⟨2021, 3, 31⟩ 1

/-- Source: DL 26/2021 [corpo] art. 18 n.º 2 (vigor 1900-01-01). Chapter IV is in force until 31 August 2026. -/
def chapterIVLastDay : Date := ⟨2026, 8, 31⟩

/-- Source: DL 26/2021 [corpo] art. 18 (vigor 1900-01-01). Chapter IV is in force on date `t`. -/
def chapterIVInForce (t : Date) : Bool := decide (dl26EntryIntoForce ≤ t) && decide (t ≤ chapterIVLastDay)

theorem dl26_entry : dl26EntryIntoForce = ⟨2021, 4, 1⟩ := by decide

theorem chapterIV_lapsed_at_snapshot : chapterIVInForce snapshot = false := by decide

/-- Source: DL 26/2021 [corpo] art. 8 n.º 4 (vigor 2023-10-29). The inventory information is due 60 days after the platform is available. -/
def inventoryInfoDue (platformAvailable : Date) : Date := Date.addDays platformAvailable 60

/-- Source: DL 26/2021 [corpo] art. 8 n.º 5 (vigor 2023-10-29). Any change is reported to IHRU within at most 30 days of the fact. -/
def inventoryUpdateDue (fact : Date) : Date := Date.addDays fact 30

/-- Source: DL 26/2021 [corpo] art. 8 n.º 6 (vigor 2023-10-29). A property of the internal-administration area in the inventory may only house
members of the security forces temporarily. -/
def maiPropertyUseAllowed (ownedByMAI inInventory forSecurityForces : Bool) : Bool :=
  !(ownedByMAI && inInventory) || forSecurityForces

/-- Source: DL 26/2021 [corpo] art. 13 n.ºs 4-5 (vigor 2023-10-29). The ISS opinion is needed unless the application is under art. 8 n.º 6. -/
def issOpinionRequired (underArt8n6 : Bool) : Bool := !underArt8n6

/-- Source: DL 26/2021 [corpo] art. 13 n.º 4 (vigor 2023-10-29). The ISS gives its opinion within 30 days. -/
def issOpinionDue (requested : Date) : Date := Date.addDays requested 30

/-- Source: DL 26/2021 [corpo] art. 13 n.º 10 (vigor 2023-10-29). Financed housing may be withdrawn from its purpose only after 20 years from
its availability. -/
def lockEnd (available : Date) : Date := addYears available 20

/-- Source: DL 26/2021 [corpo] art. 13 n.ºs 10-11 (vigor 2023-10-29). Amount to repay (all sums received) if the housing is withdrawn from its
purpose on date `w`. Gated by chapter IV being in force (art. 18 n.º 2). -/
def repayment (available w : Date) (received : Cents) : Cents :=
  if chapterIVInForce w && decide (w < lockEnd available) then received else 0

/-- Source: DL 26/2021 [corpo] art. 13 n.º 1 (vigor 2023-10-29). Applications are filed with IHRU, while chapter IV is in force. -/
def applicationAdmissible (filed : Date) (filedWithIHRU : Bool) : Bool := filedWithIHRU && chapterIVInForce filed

/-- For any housing made available from September 2006 on, the 20-year lock ends after chapter IV lapses. -/
theorem art13_lock_outlives_chapterIV (a : Date) (ha : 2007 ≤ a.y ∨ (a.y = 2006 ∧ 9 ≤ a.m)) :
    chapterIVLastDay < lockEnd a := by
  show chapterIVLastDay.key < (lockEnd a).key
  simp only [Date.key, chapterIVLastDay, lockEnd, addYears]
  omega

/-! ## DRR 5/2025/M art. 12 -/

/-- Source: DRR 5/2025/M [corpo] art. 12 n.º 2 (vigor 2025-10-02). Proposals of regional regulatory decrees for the restructuring go to the
Regional Government Council within 45 days of entry into force. -/
def restructuringProposalDue (entryIntoForce : Date) : Date := Date.addDays entryIntoForce 45

inductive CareerGrade | tecnicoSuperior | otherComplexity3 | lower
  deriving DecidableEq, Repr

/-- Source: DRR 5/2025/M [corpo] art. 12 n.ºs 3-4 (vigor 2025-10-02). Each regional department has a management unit, and it includes a
member of the "técnico superior" career or another of complexity grade 3. -/
def managementUnitOk (hasUnit : Bool) (members : List CareerGrade) : Bool :=
  hasUnit && members.any (· != .lower)

/-- Source: DRR 5/2025/M [corpo] art. 12 n.º 6 (vigor 2025-10-02). Organic decrees need a prior favourable opinion of the finance member. -/
def organicDecreeMayProceed (favourableOpinion : Bool) : Bool := favourableOpinion

/-! ## Lei 36/1994 art. 15 -/

/-- Source: Lei 36/1994 [corpo] art. 15 (vigor 1900-01-01). In force 90 days after publication (1994-09-29). -/
def lei36EntryIntoForce : Date := Date.addDays ⟨1994, 9, 29⟩ 90

theorem lei36_entry : lei36EntryIntoForce = ⟨1994, 12, 28⟩ := by decide

/-! ## Portaria 142-B/2012 arts. 3 to 7 -/

/-- Source: Portaria 142-B/2012 [corpo] art. 3 n.º 1 b) (vigor 2022-07-01). Causes of an incapacitating clinical condition, i) to xiii). -/
inductive Cause
  | vascularMotorSequelae | transplant | severeHeartRespFailure | severeVisual | orthopaedic | neuromuscular
  | psychiatric | oncological | burns | riskPregnancy | infectiousPublicRisk | chronicRenalFailure | cerebralPalsy
  deriving DecidableEq, Repr

structure Patient where
  economicInsufficiency : Bool
  clinicalJustifies : Bool
  incapacityPct : Nat
  /-- art. 3 n.º 2: bedridden, isolation, wheelchair, orientation or locomotion difficulty. -/
  incapacitatingSituation : Bool
  causes : List Cause
  transplantHospitalIndication : Bool
  minorLifeLimiting : Bool

/-- Source: Portaria 142-B/2012 [corpo] art. 3 n.º 1 (vigor 2022-07-01). Economic insufficiency, clinical justification and one of
a) incapacity of at least 60 %, b) incapacitating condition from a listed cause (transplants need the hospital's indication),
c) a minor with a life-limiting disease. -/
def art3n1 (p : Patient) : Bool :=
  p.economicInsufficiency && p.clinicalJustifies &&
  (decide (60 ≤ p.incapacityPct) ||
   (p.incapacitatingSituation &&
     p.causes.any (fun c => c != .transplant || p.transplantHospitalIndication)) ||
   p.minorLifeLimiting)

inductive Vehicle | ambulance | vdtd
  deriving DecidableEq, Repr

/-- Source: Portaria 142-B/2012 [corpo] art. 3 n.º 2 (vigor 2022-07-01). The incapacitating situation requires an ambulance. -/
def ambulanceRequired (p : Patient) : Bool := p.incapacitatingSituation

/-- Source: Portaria 142-B/2012 [corpo] art. 3 n.ºs 1-3 (vigor 2022-07-01). SNS pays the non-urgent transport: under n.º 1 (by ambulance
when n.º 2 requires it), or under n.º 3 in a VDTD for any economically insufficient patient whose clinical situation justifies it. -/
def art3Covered (p : Patient) (v : Vehicle) : Bool :=
  match v with
  | .ambulance => art3n1 p
  | .vdtd => (art3n1 p && !ambulanceRequired p) || (p.economicInsufficiency && p.clinicalJustifies)

/-- Source: Portaria 142-B/2012 [corpo] art. 3 n.º 4 (vigor 2022-07-01). Transport for physiatry is paid for at most 120 days unless an
extension was justified by the doctor and authorised. -/
def physiatryCovered (day : Nat) (extensionAuthorised : Bool) : Bool := decide (day ≤ 120) || extensionAuthorised

theorem art3n1_implies_base (p : Patient) (h : art3n1 p = true) :
    p.economicInsufficiency = true ∧ p.clinicalJustifies = true := by
  simp only [art3n1, Bool.and_eq_true] at h; exact ⟨h.1.1, h.1.2⟩

/-- In a VDTD, coverage is just economic insufficiency plus clinical justification: n.º 1's list matters only for ambulances. -/
theorem art3_vdtd_reduces (p : Patient) :
    art3Covered p .vdtd = (p.economicInsufficiency && p.clinicalJustifies) := by
  cases h : art3n1 p
  · simp [art3Covered, h]
  · have := art3n1_implies_base p h
    simp [art3Covered, h, this.1, this.2]

/-- Source: Portaria 142-B/2012 [corpo] art. 4 n.º 2 (vigor 2022-07-01). Clinical conditions a) to f) for prolonged and continued care. -/
inductive ProlongedCondition
  | chronicRenal
  | acuteRehab (day : Nat) (fromArt3Clinical : Bool)
  | oncologyTransplantHomeDialysis
  | lifelongRehabMotor (pct : Nat)
  | palliativeRNCP
  | other (justifiedAndAuthorised : Bool)

/-- Source: Portaria 142-B/2012 [corpo] art. 4 n.º 2 (vigor 2022-07-01). Whether the condition is covered (b) at most 120 days; d) at least
60 % motor incapacity; f) prior case-by-case authorisation). -/
def prolongedConditionOk : ProlongedCondition → Bool
  | .chronicRenal => true
  | .acuteRehab day fromArt3 => fromArt3 && decide (day ≤ 120)
  | .oncologyTransplantHomeDialysis => true
  | .lifelongRehabMotor pct => decide (60 ≤ pct)
  | .palliativeRNCP => true
  | .other ok => ok

/-- Source: Portaria 142-B/2012 [corpo] art. 4 n.º 1 (vigor 2022-07-01). Patients outside art. 3 n.º 1 who imperatively need prolonged and
continued care in a listed condition. -/
def art4Covered (p : Patient) (needsProlongedCare : Bool) (c : ProlongedCondition) : Bool :=
  !art3n1 p && needsProlongedCare && prolongedConditionOk c

/-- Source: Portaria 142-B/2012 [corpo] art. 4 n.º 4 (vigor 2022-07-01). Art. 4 transport is by ambulance or VDTD per art. 3 n.ºs 2 and 3. -/
def art4VehicleOk (p : Patient) (v : Vehicle) : Bool := v == .ambulance || !ambulanceRequired p

theorem art3_art4_disjoint (p : Patient) (n : Bool) (c : ProlongedCondition) :
    ¬ (art3n1 p = true ∧ art4Covered p n c = true) := by
  intro ⟨h1, h2⟩; simp [art4Covered, h1] at h2

/-- Source: Portaria 142-B/2012 [corpo] art. 5 n.º 4 (vigor 1900-01-01). Proof of incapacity
"superior a 60%" also needs the multi-use medical certificate; «superior» is read as strict (the
other reading is in Findings). -/
def certificateRequired (pct : Nat) : Bool := decide (60 < pct)

/-- Source: Portaria 142-B/2012 [corpo] art. 5 n.ºs 1-3 (vigor 1900-01-01). Proof: economic insufficiency per DL 113/2011 art. 6 (input),
the clinical situation certified by an SNS doctor at prescription and recorded in the file, and the certificate when n.º 4 requires it. -/
def art5Proven (econUnderDL113 snsDoctorCertified recordedInFile hasCertificate : Bool) (pct : Nat) : Bool :=
  econUnderDL113 && snsDoctorCertified && recordedInFile && (!certificateRequired pct || hasCertificate)

/-- Finding (depends on the reading): if «superior» in art. 5 n.º 4 is strict, a patient with
exactly 60 % qualifies under art. 3 n.º 1 a) without the certificate. There is no defect if n.º 4
refers to the incapacity that gives the right to the transport. -/
theorem art5_exactly60_no_certificate :
    ∃ p : Patient, p.incapacityPct = 60 ∧ art3n1 p = true ∧ certificateRequired p.incapacityPct = false ∧
      art5Proven true true true false p.incapacityPct = true :=
  ⟨⟨true, true, 60, false, [], false, false⟩, rfl, by decide, by decide, by decide⟩

/-- Source: Portaria 142-B/2012 [corpo] art. 6 n.º 4 (vigor 2022-07-01). Allowed route deviation for grouping: at most 10 km or 30 minutes. -/
def deviationOk (km minutes : Nat) : Bool := decide (km ≤ 10) || decide (minutes ≤ 30)

/-- Source: Portaria 142-B/2012 [corpo] art. 6 n.º 4 (vigor 2022-07-01). Conjunctive reading: at most 10 km and at most 30 minutes. -/
def deviationOkBoth (km minutes : Nat) : Bool := decide (km ≤ 10) && decide (minutes ≤ 30)

/-- Source: Portaria 142-B/2012 [corpo] art. 6 n.º 3 (vigor 2022-07-01). Individual ambulance transport needs the doctor's reasoned justification. -/
def individualAmbulanceOk (doctorJustified : Bool) : Bool := doctorJustified

theorem art6_readings_differ : deviationOk 25 20 = true ∧ deviationOkBoth 25 20 = false := by decide

theorem art6_both_implies_either (k m : Nat) (h : deviationOkBoth k m = true) : deviationOk k m = true := by
  simp [deviationOkBoth, deviationOk] at *; omega

/-- Source: Portaria 142-B/2012 [corpo] art. 7 (vigor 1900-01-01). Companion allowed when the patient is entitled to transport and the doctor
justifies the need; the listed situations (third-person allowance, under 18, profound mental disability, severe cognitive problems, total
deafness, visual deficit above 80 %) are examples only. -/
def companionAllowed (entitled doctorJustifies : Bool) (_listedSituation : Bool) : Bool := entitled && doctorJustifies

theorem art7_list_not_sufficient (e : Bool) : companionAllowed e false true = false := by
  simp [companionAllowed]

end Law.Acts.Varios.P1835
