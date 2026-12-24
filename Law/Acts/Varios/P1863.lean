import Law.Common
import Law.Prazos.Counting

/-!
# Varios 1863: DL 51/2024 (teacher-training grants), DR 41/90 (ADSE medical board), DR 3/2009 (registry of
irrevocable powers of attorney), Lei 7/2001 (de facto unions), Lei 49/2008 (LOIC, criminal investigation) and
Lei 21/2023 (startups)

## Articles formalized
* DL 51/2024 art. 8 (grant eligibility, three-year duty to apply to teacher competitions, 20 QZP + 60 school
  preference codes) and art. 12 (in force the day after publication, until 2028-07-31).
* DR 41/90 art. 3 (two-doctor section, worker's own doctor within 10 working days, 50 % / 100 % pay of the
  art. 15 n.º 2 ceiling, no adjournment for the worker's doctor's absence), art. 6 a) (60 consecutive days of
  absence, across calendar years), art. 9 n.º 2 (summons at least 5 working days ahead), art. 19 (in force
  30 days after publication).
* DR 3/2009 art. 2 (registration the same or next working day; 24 h after a technical failure; no effect before
  registration; who may request optional registration), art. 4-A (code valid 3 months, 10 EUR), art. 4-B
  (5-day payment window, else the request lapses), art. 13 (data deleted at the earliest of three events,
  15 years after the grant at the latest).
* Lei 7/2001 art. 1 (union = more than two years of cohabitation), art. 2 (impediments), art. 2-A (proof by
  parish declaration: required companion documents in the three cases), art. 5 (survivor's housing right: five
  years or the union's length; co-ownership; lapse after more than one year away; own-house exclusion; tenancy and
  pre-emption), art. 6 (death benefits independent of need; complementary proof by two years of common tax
  domicile; court action if doubts persist).
* Lei 49/2008 art. 2 n.º 3 (report to the MP within 10 days), art. 5 n.º 1-2 (non-competent OPC: only urgent acts;
  remit within 24 h), art. 7 (PJ competence classes), art. 10 n.º 2 (24 h), art. 22 (in force 30 days after
  publication).
* Lei 21/2023 art. 2 (startup), art. 3 (business angels), art. 6 (cessation; 3-yearly confirmation; 30-day
  notice), art. 11 (contraordenação grave, coima 1 700 - 24 000 EUR).

## Modelling choices and readings
* «X dias após a data da publicação» is read as publication date + X calendar days (`Date.addDays`).
* Working-day deadlines are on working-day indices (`Nat`); the calendar of working days is outside the texts.
  Hour deadlines are on hour indices.
* «há mais de dois anos» / «há mais de cinco anos» compare dates: the anniversary date must be
  strictly before the reference date.
* Periods in years and months end on the corresponding day, or on the last day of the month when
  there is none (DL 47344/1966 [anexo] art. 279 c), `Law.Prazos.addMonths`).
* Lei 7/2001 art. 5 n.º 1: the five years of the survivor's rights are a duration, so their end does
  not pass from a Sunday or holiday.
* DR 41/90 art. 3 n.º 6: the art. 15 n.º 2 ceiling is a parameter (art. 15 was not read).
* DR 3/2009 art. 2 n.º 4: «nas vinte e quatro horas seguintes» is measured from an input reference hour (the
  moment access becomes possible again is the natural reading; the text does not say).
* DR 3/2009 art. 4-A n.º 1: «três meses» are calendar months; they are the life of the code, so
  their end does not pass.
* Lei 49/2008 art. 7: the crime is described by a category plus the numeric facts the text uses (abstract maximum
  penalty, tax amount). Category membership (e.g. «económico-financeiros») is an input, not decided here.
* Lei 21/2023 art. 2 n.º 1 a) «período inferior a 10 anos» is on whole years of activity; c) turnover in cents.

## Notes (not findings)
* Lei 21/2023 art. 6 n.º 1 and n.º 4 end the status when «os requisitos previstos no n.º 1 do artigo 2.º» stop
  being met; art. 2 n.º 3 lets a Startup Portugal declaration supply a missing f). Read literally, a company admitted
  through n.º 3 never met n.º 1 f), so art. 6 would end its status at once (`art6_literal_vs_supplied`). The
  sensible reading treats the declaration as satisfying f); the module encodes that reading (`startupWithSupply`).
  Not reported as a finding: «suprida» naturally means the requirement counts as met.
* Lei 7/2001 art. 5 n.º 2: the rights last 5 years, or the union's length when it began more than 5 years before
  death, so the duration never drops below 5 years and is continuous at the 5-year mark (`habitation_at_least_five`).
* Lei 7/2001 art. 5 n.º 6 excludes only the «direito real de habitação»; the right of use of the contents (n.º 1)
  is kept even when the survivor has a house in the municipality (`own_house_keeps_contents_use`).
* DR 41/90 art. 3 n.º 8 says «sinistrado» while n.º 3 and 7 speak of the «trabalhador»; same person, harmless.
* Lei 49/2008 art. 7 n.º 3 o) covers crimes «conexos» with n.º 3 d), j) and l) while n.º 2 q) covers d), j), o) of
  n.º 2; different lists, different paragraphs; nothing changes.

## Findings
None.

## Left out
DR 41/90 art. 3 n.º 1-2 and art. 6 b)-g), art. 9 n.º 1 (competences, internal organisation), DR 3/2009 art. 13 n.º 2
(automatic deletion is a system requirement), Lei 49/2008 art. 2 n.º 1-2, 4-7, art. 5 n.º 3, art. 10 n.º 1, 3
(direction and cooperation), DL 51/2024 art. 8 n.º 4 (amounts set by despacho), Lei 7/2001 art. 1 n.º 1, art. 2-A
n.º 5, art. 5 n.º 8, 10 (references to the penal law and to CC art. 1106).
-/

namespace Law.Acts.Varios.P1863

open Law
open Law.Prazos (addMonths)

/-! ## DL 51/2024 -/

/-- Admission profile for the grant of DL 51/2024 art. 8 n.º 1. -/
inductive GrantEntry
  /-- a) enrols in the licenciatura in Educação Básica. -/
  | licEducacaoBasica
  /-- a) enrols in a master's speciality of the annex to DL 79/2014. -/
  | mestradoAnnex
  /-- b) holder of a master's or doctorate who enrols in a master's speciality of the annex to DL 79/2014. -/
  | holderIntoMestradoAnnex
  /-- anything else. -/
  | other
  deriving DecidableEq, Repr

/-- Source: DL 51/2024 [corpo] art. 8 n.º 1 (vigor 2025-09-20). A grant may be awarded (at most one per school
year) only to the entrants of a) or b). Conditions and amounts are set by despacho (n.º 4): `despachoConditions`. -/
def grantMayBeAwarded (e : GrantEntry) (grantsThisYear : Nat) (despachoConditions : Bool) : Bool :=
  e != .other && grantsThisYear == 0 && despachoConditions

/-- Source: DL 51/2024 [corpo] art. 8 n.º 2 (vigor 2025-09-20). The grant holder must apply to the permanent and
temporary teacher competitions of DL 32-A/2023 held in the three years after completing the master's. -/
def mustApply (masterCompleted competition : Date) : Bool :=
  decide (masterCompleted < competition) && decide (competition ≤ addMonths masterCompleted 36)

/-- Source: DL 51/2024 [corpo] art. 8 n.º 3 (vigor 2025-09-20). The application complies only with at least 20 QZP
codes and at least 60 school (cluster or non-clustered school) codes as preferences. -/
def preferencesComply (qzpCodes schoolCodes : Nat) : Bool := decide (qzpCodes ≥ 20) && decide (schoolCodes ≥ 60)

/-- Source: DL 51/2024 [corpo] art. 12 n.º 1 (vigor 1900-01-01). In force the day after publication (DR of
2024-08-28). -/
def dl51EntryIntoForce : Date := Date.addDays ⟨2024, 8, 28⟩ 1

/-- Source: DL 51/2024 [corpo] art. 12 n.º 2 (vigor 1900-01-01). The decree-law is in force until 2028-07-31. -/
def dl51InForce (t : Date) : Bool := decide (dl51EntryIntoForce ≤ t) && decide (t ≤ ⟨2028, 7, 31⟩)

theorem dl51_entry : dl51EntryIntoForce = ⟨2024, 8, 29⟩ := by decide

/-- A master's completed on 2028-06-30 still triggers the duty to apply in competitions held after the decree-law
expires: the duty of art. 8 n.º 2 outlives art. 12 n.º 2. -/
theorem duty_outlives_decree :
    mustApply ⟨2028, 6, 30⟩ ⟨2030, 5, 1⟩ = true ∧ dl51InForce ⟨2030, 5, 1⟩ = false := by decide

/-! ## DR 41/90 (ADSE medical board) -/

/-- Source: DR 41/1990 [corpo] art. 3 n.º 3 (vigor 2019-06-29). Composition of a section: two ADSE doctors (one
presides), plus the worker's own doctor in the case of art. 26 of Lei 35/2014 if indicated in time (n.º 7). -/
def sectionDoctors (art26Case indicatedInTime : Bool) : Nat :=
  if art26Case && indicatedInTime then 3 else 2

/-- Source: DR 41/1990 [corpo] art. 3 n.º 7 (vigor 2019-06-29). The worker's doctor counts only if indicated to the
ADSE within 10 working days of the notification of the board date (working-day indices). -/
def indicatedInTime (notifiedWd indicatedWd : Nat) : Bool :=
  decide (notifiedWd ≤ indicatedWd) && decide (indicatedWd ≤ notifiedWd + 10)

/-- Source: DR 41/1990 [corpo] art. 3 n.º 6 (vigor 2019-06-29). Pay of an ADSE representative: 50 % of the
art. 15 n.º 2 ceiling (parameter) when presiding one weekly session, 100 % when presiding more; cents. -/
def representativePay (ceiling : Cents) (weeklySessionsPresided : Nat) : Cents :=
  if weeklySessionsPresided = 0 then 0
  else if weeklySessionsPresided = 1 then ceiling / 2 else ceiling

/-- Source: DR 41/1990 [corpo] art. 3 n.º 8 (vigor 2019-06-29). The absence of the worker's doctor is no ground to
adjourn the board, save in duly proven exceptional cases. -/
def adjournForOwnDoctorAbsence (exceptionalProven : Bool) : Bool := exceptionalProven

/-- Source: DR 41/1990 [corpo] art. 6 a) (vigor 1900-01-01). The board is competent (on request) once the absence
reaches 60 consecutive days, counted across calendar years. -/
def board60Days (consecutiveAbsenceDays : Nat) (requested : Bool) : Bool :=
  requested && decide (consecutiveAbsenceDays ≥ 60)

/-- Source: DR 41/1990 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Summons by registered letter with acknowledgement,
at least 5 working days before the board (working-day indices). -/
def summonsValid (registeredWithAR : Bool) (summonsWd boardWd : Nat) : Bool :=
  registeredWithAR && decide (summonsWd + 5 ≤ boardWd)

/-- Source: DR 41/1990 [corpo] art. 19 (vigor 1900-01-01). In force 30 days after publication (DR of 1990-11-29). -/
def dr41EntryIntoForce : Date := Date.addDays ⟨1990, 11, 29⟩ 30

theorem dr41_entry : dr41EntryIntoForce = ⟨1990, 12, 29⟩ := by decide

/-- Pay never exceeds the art. 15 n.º 2 ceiling. -/
theorem pay_le_ceiling (c : Cents) (h : 0 ≤ c) (n : Nat) : representativePay c n ≤ c := by
  unfold representativePay
  simp only [Cents] at *
  split
  · exact h
  · split
    · exact Int.le_trans (Int.ediv_le_self 2 h) (Int.le_refl c)
    · exact Int.le_refl c

/-! ## DR 3/2009 (powers of attorney) -/

/-- Source: DR 3/2009 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Mandatory registration: irrevocable powers with
powers to transfer real estate, or others made mandatory by law. -/
def registrationMandatory (irrevocable transfersRealEstate mandatoryByLaw : Bool) : Bool :=
  irrevocable && (transfersRealEstate || mandatoryByLaw)

/-- Source: DR 3/2009 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Registration (of the power, n.º 1, or of its
extinction, n.º 2) on the day of the grant/titling or the next working day (working-day indices). -/
def registrationInTime (grantWd registeredWd : Nat) : Bool :=
  decide (grantWd ≤ registeredWd) && decide (registeredWd ≤ grantWd + 1)

/-- Source: DR 3/2009 [corpo] art. 2 n.º 4 (vigor 1900-01-01). After a technical failure, mentioned in the document,
registration within the following 24 hours (hour indices from the reference hour). -/
def registrationInTimeAfterFailure (failureMentioned : Bool) (refHour registeredHour : Nat) : Bool :=
  failureMentioned && decide (refHour ≤ registeredHour) && decide (registeredHour ≤ refHour + 24)

/-- Source: DR 3/2009 [corpo] art. 2 n.º 5 (vigor 1900-01-01). A power under n.º 1 produces effects only once
registered; other powers are unaffected. -/
def powerEffective (mandatory registered : Bool) : Bool := !mandatory || registered

/-- Who may request a registration. -/
inductive Requester | mandante | mandatario | entidadeOutorga | other
  deriving DecidableEq, Repr

/-- Source: DR 3/2009 [corpo] art. 2 n.º 6 (vigor 1900-01-01). Optional registration of other written powers may be
requested by the principal, the agent or the entity before which it was granted or the signatures recognised
(n.º 7). -/
def optionalRequestValid (written : Bool) (r : Requester) : Bool := written && r != .other

/-- Source: DR 3/2009 [corpo] art. 4-A n.º 1 (vigor 2012-10-01). The identification code is available for three
months. -/
def codeAvailable (issued t : Date) : Bool := decide (issued ≤ t) && decide (t ≤ addMonths issued 3)

/-- Source: DR 3/2009 [corpo] art. 4-A n.º 2 (vigor 2012-10-01). Fee for the identification code: 10 EUR. -/
def codeFee : Cents := 1000

/-- Source: DR 3/2009 [corpo] art. 4-B n.º 2 (vigor 2012-10-01). Without immediate card payment (n.º 1), payment is
due within 5 days of the reference; otherwise the registration request lapses (day indices). -/
def requestLapses (paidByCardImmediately : Bool) (referenceDay : Nat) (paidDay : Option Nat) : Bool :=
  if paidByCardImmediately then false
  else match paidDay with
    | some p => decide (p > referenceDay + 5)
    | none => true

/-- Source: DR 3/2009 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Data are deleted at the earliest of: registration of
the extinction (a), 15 years after the grant (b), the end of strict necessity (c). -/
def deletionDate (grant : Date) (extinctionRegistered noLongerNeeded : Option Date) : Date :=
  let cands := [extinctionRegistered, some (addMonths grant 180), noLongerNeeded].filterMap id
  cands.foldl (fun acc d => if d < acc then d else acc) (addMonths grant 180)

/-- Granted on 29 February 2024, the data are deleted by 28 February 2039. -/
example : deletionDate ⟨2024, 2, 29⟩ none none = ⟨2039, 2, 28⟩ := by
  decide +kernel

theorem deletion_le_15y (g : Date) (a c : Option Date) :
    (deletionDate g a c).key ≤ (addMonths g 180).key := by
  unfold deletionDate
  generalize (List.filterMap id [a, some (addMonths g 180), c]) = l
  suffices ∀ acc, acc.key ≤ (addMonths g 180).key →
      (l.foldl (fun acc d => if d < acc then d else acc) acc).key ≤ (addMonths g 180).key from
    this _ (Nat.le_refl _)
  induction l with
  | nil => intro acc h; exact h
  | cons x xs ih =>
    intro acc h
    apply ih
    show (if x < acc then x else acc).key ≤ _
    split
    · rename_i hx; exact Nat.le_trans (Nat.le_of_lt hx) h
    · exact h

/-! ## Lei 7/2001 (de facto unions) -/

/-- Source: Lei 7/2001 [corpo] art. 1 n.º 2 (vigor 2010-09-04). Two persons, of any sex, living in conditions
analogous to spouses for more than two years. -/
def unionExists (livingAsSpouses : Bool) (start ref : Date) : Bool :=
  livingAsSpouses && decide (addMonths start 24 < ref)

/-- Impediments of art. 2. -/
structure Impediments where
  ageAtRecognition : Nat
  notoriousDementia : Bool
  dementiaAfterUnionStart : Bool
  /-- dementia under an accompaniment ruling that does not so provide -/
  accompanimentWithoutClause : Bool
  undissolvedMarriage : Bool
  judicialSeparation : Bool
  directLineKinship : Bool
  collateralSecondDegree : Bool
  directLineAffinity : Bool
  priorHomicideConviction : Bool

/-- Source: Lei 7/2001 [corpo] art. 2 (vigor 2019-02-10). Rights or benefits founded on the union are excluded by:
age under 18 at recognition, notorious dementia (unless later than the start of the union; under accompaniment
only if the ruling so provides), undissolved marriage without separation of persons and goods, kinship or affinity,
prior conviction for intentional homicide against the other's spouse. -/
def impeded (i : Impediments) : Bool :=
  decide (i.ageAtRecognition < 18)
  || (i.notoriousDementia && !i.dementiaAfterUnionStart && !i.accompanimentWithoutClause)
  || (i.undissolvedMarriage && !i.judicialSeparation)
  || i.directLineKinship || i.collateralSecondDegree || i.directLineAffinity
  || i.priorHomicideConviction

/-- The three situations of art. 2-A n.º 2-4. -/
inductive ProofCase | ongoing | dissolved | death
  deriving DecidableEq, Repr

/-- Documents accompanying a parish declaration. -/
structure ProofDocs where
  jointHonourDecl : Bool        -- both members, «há mais de dois anos»
  declMentionsEnd : Bool        -- dissolved: when the union ended
  otherRefusesJoint : Bool      -- dissolved: the other member will not sign
  singleHonourDecl : Bool       -- dissolved (refusal) or death: the interested party's declaration
  birthCertBoth : Bool
  birthCertInterested : Bool
  deathCert : Bool
  parishAttestsTwoYears : Bool  -- death: residence with the deceased for more than two years

/-- Source: Lei 7/2001 [corpo] art. 2-A n.º 2 (vigor 2010-09-04). Completeness of a proof by parish declaration
(n.º 2 ongoing, n.º 3 dissolved, n.º 4 death); n.º 1: other proof is free unless a rule requires specific documents. -/
def parishProofComplete : ProofCase → ProofDocs → Bool
  | .ongoing, p => p.jointHonourDecl && p.birthCertBoth
  | .dissolved, p => p.declMentionsEnd && p.birthCertBoth &&
      (p.jointHonourDecl || (p.otherRefusesJoint && p.singleHonourDecl))
  | .death, p => p.parishAttestsTwoYears && p.singleHonourDecl && p.birthCertInterested && p.deathCert

/-- Source: Lei 7/2001 [corpo] art. 5 n.º 2 (vigor 2010-09-04). Duration (days) of the survivor's housing and use
rights: five years from death (n.º 1), or the union's length when it began more than five years before death. -/
def habitationDays (start death : Date) : Nat :=
  if start < ⟨death.y - 5, death.m, death.d⟩ then death.toDays - start.toDays
  else (addMonths death 60).toDays - death.toDays

/-- Death on 29 February 2024 after a short union: five years to 28 February 2029, 1826 days. -/
example : habitationDays ⟨2024, 1, 1⟩ ⟨2024, 2, 29⟩ = 1826 := by
  decide +kernel

/-- Survivor's rights: real right of habitation, right of use of the contents, duration in days. -/
structure SurvivorRights where
  habitation : Bool
  contentsUse : Bool
  days : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 7/2001 [corpo] art. 5 n.º 1 (vigor 2010-09-04). Survivor's rights when the deceased owned (or, n.º 3,
co-owned) the family home; n.º 6: no habitation right if the survivor owns a house in the municipality (Lisbon/Porto:
with bordering municipalities, `ownHouseInArea`); n.º 4: court extension (`courtExtensionDays`). -/
def survivorRights (deceasedOwnerOrCoOwner ownHouseInArea : Bool) (start death : Date)
    (courtExtensionDays : Nat) : SurvivorRights :=
  if deceasedOwnerOrCoOwner then
    { habitation := !ownHouseInArea, contentsUse := true,
      days := habitationDays start death + courtExtensionDays }
  else { habitation := false, contentsUse := false, days := 0 }

/-- Source: Lei 7/2001 [corpo] art. 5 n.º 5 (vigor 2010-09-04). The rights lapse if the survivor does not live in the
house for more than one year, unless due to force majeure (days absent vs. days in that year). -/
def rightsLapse (daysAway yearDays : Nat) (forceMajeure : Bool) : Bool :=
  !forceMajeure && decide (daysAway > yearDays)

/-- Source: Lei 7/2001 [corpo] art. 5 n.º 7 (vigor 2010-09-04). After the habitation period the survivor may stay as
tenant at market terms (n.º 8: court fixes terms failing agreement), unless the owners meet the legal requirements
for a landlord's termination; n.º 9: pre-emption while living there on any title. -/
def mayStayAsTenant (habitationEnded ownersMeetTermination : Bool) : Bool :=
  habitationEnded && !ownersMeetTermination

/-- Source: Lei 7/2001 [corpo] art. 5 n.º 9 (vigor 2010-09-04). Pre-emption on sale while the survivor lives in the
property on any title. -/
def hasPreemption (livesThere : Bool) : Bool := livesThere

/-- Source: Lei 7/2001 [corpo] art. 6 n.º 1 (vigor 2019-01-01). The survivor gets the death benefits of art. 3 e), f),
g) regardless of need of maintenance: eligibility does not take `needsMaintenance` into account. -/
def deathBenefitsEligible (unionProven notImpeded : Bool) (needsMaintenance : Bool) : Bool :=
  let _ := needsMaintenance
  unionProven && notImpeded

/-- Outcome of the payer's verification (art. 6 n.º 2-3). -/
inductive PayerStep | pay | courtAction
  deriving DecidableEq, Repr

/-- Source: Lei 7/2001 [corpo] art. 6 n.º 2 (vigor 2019-01-01). With well-founded doubts the payer may ask
complementary proof (e.g. common tax domicile for more than two years at death); if doubts remain it must bring
court action (n.º 3). -/
def payerStep (groundedDoubts doubtsRemainAfterProof : Bool) : PayerStep :=
  if groundedDoubts && doubtsRemainAfterProof then .courtAction else .pay

/-- Source: Lei 7/2001 [corpo] art. 6 n.º 2 (vigor 2019-01-01). Complementary proof: common tax domicile for more
than two years at the date of death. -/
def commonDomicileProof (domicileStart death : Date) : Bool :=
  decide (addMonths domicileStart 24 < death)

/-- The duration never falls below five years (from death). -/
theorem habitation_at_least_five (s d : Date) :
    (addMonths d 60).toDays - d.toDays ≤ habitationDays s d ∨ s < ⟨d.y - 5, d.m, d.d⟩ := by
  unfold habitationDays
  split
  · exact Or.inr (by assumption)
  · exact Or.inl (Nat.le_refl _)

/-- An 8-year union gives 8 years; a union of exactly 5 years gives 5 years. -/
theorem habitation_examples :
    habitationDays ⟨2016, 3, 1⟩ ⟨2024, 3, 1⟩ = 2922 ∧ habitationDays ⟨2019, 3, 1⟩ ⟨2024, 3, 1⟩ = 1826 := by decide

/-- n.º 6 removes only the habitation right: the use of the contents survives. -/
theorem own_house_keeps_contents_use (s d : Date) (e : Nat) :
    (survivorRights true true s d e).habitation = false ∧ (survivorRights true true s d e).contentsUse = true := by
  simp [survivorRights]

/-! ## Lei 49/2008 (LOIC) -/

/-- Source: Lei 49/2008 [corpo] art. 2 n.º 3 (vigor 1900-01-01). OPC report the crime to the MP within at most
10 days of learning of it (day indices). -/
def reportInTime (learnedDay reportedDay : Nat) : Bool :=
  decide (learnedDay ≤ reportedDay) && decide (reportedDay ≤ learnedDay + 10)

/-- Source: Lei 49/2008 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Remittance of a case revealing connected crimes
outside the OPC's competence: within 24 hours (hour indices), save deferred competence. -/
def remitInTime (deferred : Bool) (revealedHour remittedHour : Nat) : Bool :=
  deferred || (decide (revealedHour ≤ remittedHour) && decide (remittedHour ≤ revealedHour + 24))

/-- Source: Lei 49/2008 [corpo] art. 5 n.º 1 (vigor 1900-01-01). A non-competent OPC (no deferred competence) may
only practise the necessary and urgent precautionary acts. -/
def mayActBeyondUrgent (competent deferred : Bool) : Bool := competent || deferred

/-- Source: Lei 49/2008 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Facts about preparation or execution of crimes
outside the OPC's competence are communicated within 24 hours (hour indices). -/
def communicateInTime (learnedHour communicatedHour : Nat) : Bool :=
  decide (learnedHour ≤ communicatedHour) && decide (communicatedHour ≤ learnedHour + 24)

/-- Source: Lei 49/2008 [corpo] art. 22 (vigor 1900-01-01). In force 30 days after publication (DR of
2008-08-27). -/
def loicEntryIntoForce : Date := Date.addDays ⟨2008, 8, 27⟩ 30

theorem loic_entry : loicEntryIntoForce = ⟨2008, 9, 26⟩ := by decide

/-- Crime categories used by art. 7 (membership is an input). -/
inductive CrimeCat
  -- n.º 2
  | deathElement | slaveryKidnapHostage | culturalIdentityOrIHL | counterfeitCurrency | transportSecurity
  | armedMutiny | criminalAssociation | stateSecurity | moneyLaundering | corruptionGroup | terrorism
  | againstTopOfficials | politicalOfficeAbuse | subsidyFraud | bankRobbery | connected2
  -- n.º 3
  | sexualMinorsOrIncapable | sexualOther | culturalPropertyTheft | burla | insolvency | documentForgery
  | arsonExplosion | pollution | explosivesWeapons | drugTrafficking | economicFinancial | cyber
  | vehicleArmsTrafficking | privateSecurity | connected3
  -- n.º 4
  | tax | illegalImmigration | humanTrafficking | connectedDocs4 | securitiesMarket
  | other
  deriving DecidableEq, Repr

/-- Facts a crime carries for art. 7. -/
structure Crime where
  cat : CrimeCat
  /-- abstract maximum penalty, in years -/
  maxPenaltyYears : Nat := 0
  /-- only for `stateSecurity`: concerns the electoral process -/
  electoral : Bool := false
  /-- for `arsonExplosion`: intentional -/
  intentional : Bool := true
  /-- for `drugTrafficking`: DL 15/93 art. 21, 22, 23, 27, 28 or otherwise reported/known to PJ -/
  drugQualifies : Bool := true
  /-- for `tax`: amount in cents -/
  amount : Cents := 0

/-- PJ competence classes. -/
inductive PJClass
  /-- n.º 2: reserved, cannot be deferred -/
  | reservedNonDeferable
  /-- n.º 3: reserved, subject to art. 8 -/
  | reserved
  /-- n.º 4: also PJ, without prejudice to GNR-UAF / CMVM; n.º 5 originating OPC keeps it -/
  | shared
  /-- not by force of art. 7 n.º 2-4 (may still be committed under art. 8) -/
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 49/2008 [corpo] art. 7 n.º 2 (vigor 2023-02-15). Classification of a crime under art. 7 n.º 2
(reserved, non-deferable), n.º 3 (reserved, art. 8 applies) and n.º 4 (shared). Thresholds: transport security with
abstract penalty ≥ 8 years; sexual crimes against minors/incapable or with penalty > 5 years; burla > 5 years; tax
crimes > 500 000 EUR; state-security crimes except electoral ones; arson etc. only if intentional. -/
def pjClass (c : Crime) : PJClass :=
  match c.cat with
  | .deathElement | .slaveryKidnapHostage | .culturalIdentityOrIHL | .counterfeitCurrency | .armedMutiny
  | .criminalAssociation | .moneyLaundering | .corruptionGroup | .terrorism | .againstTopOfficials
  | .politicalOfficeAbuse | .subsidyFraud | .bankRobbery | .connected2 => .reservedNonDeferable
  | .transportSecurity => if c.maxPenaltyYears ≥ 8 then .reservedNonDeferable else .none
  | .stateSecurity => if c.electoral then .none else .reservedNonDeferable
  | .sexualMinorsOrIncapable => .reserved
  | .sexualOther => if c.maxPenaltyYears > 5 then .reserved else .none
  | .burla => if c.maxPenaltyYears > 5 then .reserved else .none
  | .arsonExplosion => if c.intentional then .reserved else .none
  | .drugTrafficking => if c.drugQualifies then .reserved else .none
  | .culturalPropertyTheft | .insolvency | .documentForgery | .pollution | .explosivesWeapons
  | .economicFinancial | .cyber | .vehicleArmsTrafficking | .privateSecurity | .connected3 => .reserved
  | .tax => if c.amount > 50000000 then .shared else .none
  | .illegalImmigration | .humanTrafficking | .connectedDocs4 | .securitiesMarket => .shared
  | .other => .none

/-- Source: Lei 49/2008 [corpo] art. 7 n.º 5 (vigor 2023-02-15). In the n.º 4 cases the OPC that started the
investigation (by acquiring the notícia do crime or by order of the judicial authority) carries it on. -/
def investigatorShared (startedByOtherOPC : Bool) : Bool := startedByOtherOPC

/-- Cliffs: a tax crime of exactly 500 000 EUR is outside n.º 4 a); a transport-security crime punishable with
up to 7 years is outside n.º 2 e); a burla punishable with exactly 5 years is outside n.º 3 c). -/
theorem pj_cliffs :
    pjClass { cat := .tax, amount := 50000000 } = .none ∧
    pjClass { cat := .tax, amount := 50000001 } = .shared ∧
    pjClass { cat := .transportSecurity, maxPenaltyYears := 7 } = .none ∧
    pjClass { cat := .transportSecurity, maxPenaltyYears := 8 } = .reservedNonDeferable ∧
    pjClass { cat := .burla, maxPenaltyYears := 5 } = .none := by decide

/-! ## Lei 21/2023 (startups) -/

/-- Facts for the startup test of art. 2 n.º 1. -/
structure Company where
  yearsActive : Nat
  employees : Nat
  turnover : Cents
  fromLargeCompanyOrControlled : Bool
  seatOrRepInPT : Bool
  employeesInPT : Nat
  innovative : Bool          -- f) i)
  ventureRound : Bool        -- f) ii)
  realEstate : Bool          -- n.º 2: excluded from f) ii)
  bpfInvestment : Bool       -- f) iii)
  startupPortugalDecl : Bool -- n.º 3

/-- Source: Lei 21/2023 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Requirements a) to e). -/
def startupBase (c : Company) : Bool :=
  decide (c.yearsActive < 10) && decide (c.employees < 250) && decide (c.turnover ≤ 5000000000)
  && !c.fromLargeCompanyOrControlled && (c.seatOrRepInPT || decide (c.employeesInPT ≥ 25))

/-- Source: Lei 21/2023 [corpo] art. 2 n.º 2 (vigor 1900-01-01). Requirement f), with real-estate companies
excluded from ii). -/
def startupF (c : Company) : Bool :=
  c.innovative || (c.ventureRound && !c.realEstate) || c.bpfInvestment

/-- Source: Lei 21/2023 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Startup: a)-e) and f), where a missing f) may be
supplied by a prior Startup Portugal declaration. -/
def startupWithSupply (c : Company) : Bool := startupBase c && (startupF c || c.startupPortugalDecl)

/-- Literal art. 6 n.º 1 test: the requirements «previstos no n.º 1 do artigo 2.º» only. -/
def art2n1Literal (c : Company) : Bool := startupBase c && startupF c

/-- Source: Lei 21/2023 [corpo] art. 6 n.º 1 (vigor 1900-01-01). The status ends when the requirements stop being met
(n.º 4: also on Startup Portugal's own finding); n.º 2: it lapses without the three-yearly confirmation. -/
def statusContinues (c : Company) (yearsSinceConfirmation : Nat) : Bool :=
  startupWithSupply c && decide (yearsSinceConfirmation ≤ 3)

/-- Source: Lei 21/2023 [corpo] art. 6 n.º 3 (vigor 1900-01-01). A company that stops meeting the requirements must
notify Startup Portugal within 30 days of the event (day indices). -/
def notifiedInTime (eventDay notifiedDay : Nat) : Bool :=
  decide (eventDay ≤ notifiedDay) && decide (notifiedDay ≤ eventDay + 30)

/-- Source: Lei 21/2023 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Breach of art. 6 n.º 3 (n.º 1: contraordenação
grave, RJCE applies, n.º 3): coima between 1 700 EUR and 24 000 EUR. -/
def coimaInFrame (c : Cents) : Bool := decide (170000 ≤ c) && decide (c ≤ 2400000)

/-- Source: Lei 21/2023 [corpo] art. 11 n.º 1 (vigor 1900-01-01). Late or missing notice is a contraordenação. -/
def art6Breach (eventDay : Nat) (notifiedDay : Option Nat) : Bool :=
  match notifiedDay with
  | some d => !notifiedInTime eventDay d
  | none => true

/-- Source: Lei 21/2023 [corpo] art. 3 n.º 2 (vigor 1900-01-01). A legal person is a business angel when majority-
owned and managed by an individual business angel, with the stated investment policy, an SME investing only in SMEs,
at least 15 % of its capitalisation contributed by the angel, and lawfully set up in Portugal. Rate in milli-%. -/
def collectiveBusinessAngel (ownedByAngel investPolicy smeOnly lawful : Bool) (angelShare : Rate) : Bool :=
  ownedByAngel && investPolicy && smeOnly && lawful && decide (angelShare ≥ 15000)

/-- The two readings of art. 6 n.º 1 differ exactly for companies admitted through the n.º 3 declaration. -/
theorem art6_literal_vs_supplied (c : Company) :
    startupWithSupply c ≠ art2n1Literal c ↔
      (startupBase c = true ∧ startupF c = false ∧ c.startupPortugalDecl = true) := by
  unfold startupWithSupply art2n1Literal
  cases startupBase c <;> cases startupF c <;> cases c.startupPortugalDecl <;> decide

/-- The 30-day notice is breached on day 31. -/
theorem art6_breach_day31 (e : Nat) :
    art6Breach e (some (e + 30)) = false ∧ art6Breach e (some (e + 31)) = true := by
  simp [art6Breach, notifiedInTime]

end Law.Acts.Varios.P1863
