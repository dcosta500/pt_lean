import Law.Common
import Law.Prazos.Auxiliares

/-!
# Miscellaneous acts, batch 1887

Articles from Portaria 77/2018 (Chave Móvel Digital, CMD), Portaria 83/2018 (special access competition, music
degree, Universidade de Aveiro), Decreto 32/2004 (Portugal-Angola social security convention), DLR 21/2016/M
(IFCN, IP-RAM) and DL 519-F/1979 (registry and notary offices).

## Articles formalized
* Portaria 77/2018 art. 8 (blocking, 24-hour suspension, cancellation grounds, revocation), art. 9 (validity tied
  to the identification document, +30 days for the Portuguese civil ID, cap of 10 years and 30 days, suspension
  after the al. a) term), art. 12 (EEA transfer rule and the retention / deletion periods), art. 14 (legacy CMD
  valid until 2027-12-31; 12-month review of the sustainability model).
* Portaria 83/2018 anexo arts. 4, 5 (eliminatory 10/20 threshold), 6 (General test: three parts, mean rounded to
  tenths, pass at 7 with no part below 5, dispensation), 8 (candidacy conditions), 16 (selection minima),
  17 (ranking formula 0,8 PA + 0,1 ES + 0,1 PI).
* Decreto 32/2004 anexo arts. 4 (material scope, 3-month opposition window, exclusions), 9 (posting 24 + 24 months,
  crews, ship work, multi-state work), 10 (diplomatic staff, one-off option), 22 (Angolan average remuneration
  below 12 months, minimum-amount complement), 42 (arbitration after 6 months), 46 (2-year window for restored
  benefits), 47 (annual tacit renewal, denunciation notice).
* DLR 21/2016/M art. 22 (statutes within 60 days of entry into force).
* DL 519-F/1979 arts. 5 and 13 (offices outside the concelho seat: freguesia seat with more than 30 000
  inhabitants), 34 (Conservatória dos Registos Centrais: 3-year commissions, seniority and grade requirements),
  56 (substitutes' emolument share: 70 % / full / option; interim; travel costs), 69 (60-day hierarchical
  reclamation, 8-day appeal after an unfavourable decision, priority of the judicial appeal).

## Modelling choices and readings
* "N anos" / "N meses" are calendar years / months (`addYears`, `addMonths`): they end on the
  corresponding day, or on the last day of the month when there is none (DL 47344/1966 [anexo]
  art. 279 c)); a year is twelve months. Day counts are calendar days; no procedural counting rules
  are applied.
* Decreto 32/2004 art. 46 n.os 4 and 5: the two years are a period for a request, so an end on a
  Sunday or holiday passes to the next working day (DL 47344/1966 [anexo] art. 279 e)). The other
  reading: they are a duration, and their end does not pass.
* The cap of Portaria 77/2018 art. 9 n.º 2 is a validity, and the periods of art. 12 are read as the
  longest a record is kept: none passes from a Sunday or holiday. The other reading of art. 12: a
  period for the act of deleting, which would pass.
* Judgment facts (abusive use, "volume de serviço o justifique", agreement of the competent authority) are `Bool`
  inputs. Dates not in the batch (entry into force of the Convention, of the DLR, of the Portaria) are parameters.
* Portaria 77/2018 art. 9: for the Portuguese civil ID (al. a)) the CMD runs until document expiry + 30 days and
  is then *suspended* until renewal (n.º 3); for a passport (al. b)) art. 8 n.º 5 b) *cancels* it when the
  passport expires; for a residence title (al. c)) the CMD simply expires. When the 10-year-30-day cap bites
  first, the CMD expires at the cap (n.º 3 speaks only of the al. a) term). `base_document_expiry_treatment`
  shows the three different outcomes the day after document expiry.
* Portaria 77/2018 art. 12 n.º 7: biometric data "eliminados diariamente ... após a conclusão do procedimento" is
  read as a deadline of the day after conclusion.
* Portaria 77/2018 art. 14 n.º 1 keeps legacy CMDs valid until 2027-12-31; the art. 9 n.º 2 cap governs only "os
  prazos referidos no número anterior", so a legacy CMD may legitimately outlive 10 years and 30 days
  (`legacy_may_exceed_art9_cap`, with a hypothetical 2017 attribution date). Note, not a finding.
* Portaria 83/2018 art. 6 n.º 7: the mean of three integer grades is k/3, never a tie at the hundredths, so
  any rounding to tenths gives the same pass/fail; pass iff the sum of the parts is at least 21 and each part is
  at least 5 (`general_pass_iff`).
* Portaria 83/2018 art. 17: grades in tenths, the score in hundredths exactly, and `rankScoreTenths` rounds half
  up ("cálculo, até às décimas" does not name the rounding). n.º 1 calls the score "escala inteira de 0 a 20"
  while n.º 2 computes it to tenths (`rank_score_not_integer`): drafting slip, note. How PA is built from the
  art. 4/5 and art. 6 grades is not stated, so PA is an input with its own minimum of 10.
* Portaria 83/2018 art. 5 n.º 2 sends to "o edital a que se refere o artigo 14.º"; art. 14 is the jury and the
  edital is art. 15 (as arts. 4 and 6 say). Wrong cross-reference that changes no rule: note.
* Portaria 83/2018 art. 16 b) requires a General-test grade of at least 7 without excepting candidates dispensed
  under art. 6 n.º 5; read literally a dispensed candidate cannot meet it (`dispensed_literal_fails_art16`). The
  purposive reading (the minimum applies to those who sit the test) is obvious from art. 14 n.º 2 f); note.
* Decreto 32/2004 art. 47 n.º 2: "até seis meses antes do termo do ano civil" is read as notice on or before
  30 June; a later notice is read as taking effect at the end of the following year (the text does not say what
  a late notice does). `denunciation_gives_six_months` checks that the Convention always survives at least six
  calendar months after a valid notice.
* Decreto 32/2004 art. 10 n.º 2: "conforme o caso" read as: 1 year from the Convention's entry into force for
  activity begun before it, 6 months from the start of activity otherwise.
* Decreto 32/2004 art. 22 n.º 2: the Angolan average remuneration is total / months, floored to the cent (the
  text does not round).
* DL 519-F/1979 art. 34: "mais de oito anos de serviço" is strict, measured with dates (start + 8 years <
  appointment date). Only the grades "Bom" and "Bom com distinção" appear; the scale is modelled as four ordered
  levels around them.
* DL 519-F/1979 art. 56: amounts in the `scaled` unit (10⁻⁵ cent). For an ajudante (al. c)) the option is between
  the post's emolument share and nothing extra (his own remuneration is outside the article).
* DLR 21/2016/M art. 22 n.º 2 says the statutes are approved "nos termos do disposto no artigo 7.º", which is the
  board composition; the reference is probably meant for n.º 1. It changes no rule: note.

## Findings
None.

## Left out
Portaria 77/2018 art. 8 n.º 2 (unblocking "nos termos previstos para o registo", reference), art. 12 n.os 1, 5,
10 (organisational); Portaria 83/2018 arts. 4-6 n.os 1-3 (content of the tests), art. 8 n.os 2 and 5 (references
to DL 296-A/98 and to CNAES deliberations); Decreto 32/2004 art. 4 n.os 1, 2, 4 (list of legislations), art. 42
n.º 3; DL 519-F/1979 art. 13 n.os 3-5 (territorial competence of notaries), art. 34 n.º 3 (reference to art. 30).
DLR 21/2016/M art. 7 is triaged (organisational).
-/

namespace Law.Acts.Varios.P1887

open Law
open Law.Prazos (passaFim)

/-! ## Date helpers -/

/-- Add whole calendar months, clamping the day to the last day of the resulting month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.m - 1 + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add whole calendar years, as twelve months each. -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split
  · split <;> decide
  all_goals decide

/-! ## Portaria 77/2018 art. 8 — blocking, suspension, cancellation, revocation -/

/-- Facts about a CMD relevant to art. 8. -/
structure CmdFacts where
  /-- n.º 1: successive wrong alphanumeric codes were entered. -/
  wrongCodesInSuccession : Bool
  /-- n.º 3: abusive use was found (judgment). -/
  abusiveUse : Bool
  /-- n.º 4: the registration document was cancelled for reasons of identity fraud. -/
  registrationCancelledForFraud : Bool
  /-- n.º 4: the associated phone number or e-mail does not belong to the holder. -/
  contactNotHolders : Bool
  /-- n.º 5 a): death or supervening incapacity, communicated by the IRN. -/
  deathOrIncapacityNotifiedByIRN : Bool
  /-- n.º 5 b): the passport (on which the CMD rests) lost validity. -/
  passportExpired : Bool
  /-- n.º 6: the holder asked for revocation (any time, electronically or by phone). -/
  revocationRequested : Bool
  deriving Repr, DecidableEq

/-- Source: Portaria 77/2018 [decreto] art. 8 n.º 1 (vigor 2022-12-31). The permanent password may (not must) be blocked after successive wrong codes. -/
def mayBlock (f : CmdFacts) : Bool := f.wrongCodesInSuccession

/-- Source: Portaria 77/2018 [decreto] art. 8 n.º 3 (vigor 2022-12-31). Length in hours of each temporary suspension for abusive use. -/
def abuseSuspensionHours : Nat := 24

/-- Source: Portaria 77/2018 [decreto] art. 8 n.º 3 (vigor 2022-12-31). Abusive use allows (does not require) temporary suspension. -/
def maySuspendForAbuse (f : CmdFacts) : Bool := f.abusiveUse

/-- Source: Portaria 77/2018 [decreto] art. 8 n.os 4, 5, 6 (vigor 2022-12-31). Grounds on which the CMD (and its signature certificate) is cancelled. -/
def mustCancel (f : CmdFacts) : Bool :=
  f.registrationCancelledForFraud || f.contactNotHolders ||
  f.deathOrIncapacityNotifiedByIRN || f.passportExpired || f.revocationRequested

/-- Blocking and suspension are discretionary and do not cancel; only the listed grounds do. -/
theorem abuse_alone_never_cancels (f : CmdFacts)
    (h : f.registrationCancelledForFraud = false ∧ f.contactNotHolders = false ∧
      f.deathOrIncapacityNotifiedByIRN = false ∧ f.passportExpired = false ∧ f.revocationRequested = false) :
    mustCancel f = false := by
  obtain ⟨h1, h2, h3, h4, h5⟩ := h
  simp [mustCancel, h1, h2, h3, h4, h5]

/-! ## Portaria 77/2018 art. 9 — validity -/

/-- The identification document on which the CMD validity rests (art. 9 n.º 1 a), b), c)). -/
inductive BaseDoc
  | portugueseCivilId   -- a) documento de identificação civil português
  | foreignPassport     -- b) passaporte, cidadão estrangeiro sem NIC português
  | residenceTitle      -- c) título ou cartão de residência
  deriving Repr, DecidableEq

/-- Source: Portaria 77/2018 [decreto] art. 9 n.º 1 (vigor 2022-12-31). Days added to the document's validity: 30 for al. a), none otherwise. -/
def graceDays : BaseDoc → Nat
  | .portugueseCivilId => 30
  | _ => 0

/-- Source: Portaria 77/2018 [decreto] art. 9 n.º 1 (vigor 2022-12-31). Nominal end of the CMD: document expiry plus the grace days. -/
def nominalEnd (doc : BaseDoc) (docExpiry : Date) : Date :=
  if graceDays doc = 0 then docExpiry else docExpiry.addDays (graceDays doc)

/-- Source: Portaria 77/2018 [decreto] art. 9 n.º 2 (vigor 2022-12-31). Cap: 10 years and 30 days from attribution. -/
def capEnd (attribution : Date) : Date := (addYears attribution 10).addDays 30

/-- Attributed on 29 February 2024, the ten years end on 28 February 2034: the cap is 30 March. -/
example : capEnd ⟨2024, 2, 29⟩ = ⟨2034, 3, 30⟩ := by
  decide +kernel

/-- Source: Portaria 77/2018 [decreto] art. 9 n.os 1, 2 (vigor 2022-12-31). Last day of validity: the nominal end, capped. -/
def validityEnd (doc : BaseDoc) (attribution docExpiry : Date) : Date :=
  if nominalEnd doc docExpiry ≤ capEnd attribution then nominalEnd doc docExpiry else capEnd attribution

inductive CmdStatus
  | active
  | suspended
  | cancelled
  | expired
  deriving Repr, DecidableEq

/-- Source: Portaria 77/2018 [decreto] art. 9 n.os 1-3 (vigor 2022-12-31). Status on `today`: after the al. a) term the CMD is suspended until renewal; past the cap it expires.
Source: Portaria 77/2018 [decreto] art. 8 n.º 5 b) (vigor 2022-12-31). A passport-based CMD is cancelled when the passport loses validity. -/
def statusAt (doc : BaseDoc) (attribution docExpiry today : Date) : CmdStatus :=
  match doc with
  | .foreignPassport =>
      if docExpiry < today then .cancelled
      else if capEnd attribution < today then .expired else .active
  | .portugueseCivilId =>
      if capEnd attribution < today then .expired
      else if nominalEnd doc docExpiry < today then .suspended else .active
  | .residenceTitle =>
      if validityEnd doc attribution docExpiry < today then .expired else .active

theorem validityEnd_le_cap (doc : BaseDoc) (a e : Date) : validityEnd doc a e ≤ capEnd a := by
  unfold validityEnd
  split
  · assumption
  · exact Nat.le_refl _

/-- The day after document expiry, the three bases give three different outcomes (attributed 2024-01-10,
document valid until 2029-06-30): civil ID still active (30-day grace), passport cancelled, residence title
expired. -/
theorem base_document_expiry_treatment :
    statusAt .portugueseCivilId ⟨2024, 1, 10⟩ ⟨2029, 6, 30⟩ ⟨2029, 7, 1⟩ = .active ∧
    statusAt .foreignPassport ⟨2024, 1, 10⟩ ⟨2029, 6, 30⟩ ⟨2029, 7, 1⟩ = .cancelled ∧
    statusAt .residenceTitle ⟨2024, 1, 10⟩ ⟨2029, 6, 30⟩ ⟨2029, 7, 1⟩ = .expired ∧
    statusAt .portugueseCivilId ⟨2024, 1, 10⟩ ⟨2029, 6, 30⟩ ⟨2029, 7, 31⟩ = .suspended := by
  decide +kernel

/-! ## Portaria 77/2018 art. 12 — data security and retention -/

/-- Source: Portaria 77/2018 [decreto] art. 12 n.º 2 (vigor 2022-12-31). Personal data may leave the EEA only on a Commission adequacy decision (art. 45 GDPR). -/
def transferAllowed (destinationInEEA adequacyDecision : Bool) : Bool :=
  destinationInEEA || adequacyDecision

/-- Source: Portaria 77/2018 [decreto] art. 12 n.º 3 (vigor 2022-12-31). Authentication record deleted one year after the authentication. -/
def authRecordDeletion (occurred : Date) : Date := addYears occurred 1

/-- Source: Portaria 77/2018 [decreto] art. 12 n.º 4 (vigor 2022-12-31). Signature record deleted seven years after revocation or cancellation of the CMD. -/
def signatureRecordDeletion (cmdEnded : Date) : Date := addYears cmdEnded 7

/-- Source: Portaria 77/2018 [decreto] art. 12 n.º 6 (vigor 2022-12-31). Attribution-registration data erased seven years after revocation or cancellation. -/
def attributionDataDeletion (cmdEnded : Date) : Date := addYears cmdEnded 7

/-- Source: Portaria 77/2018 [decreto] art. 12 n.º 7 (vigor 2022-12-31). Biometric registration data deleted daily after the procedure ends (read: by the next day). -/
def biometricDataDeletion (procedureConcluded : Date) : Date := procedureConcluded.addDays 1

/-- Source: Portaria 77/2018 [decreto] art. 12 n.º 8 (vigor 2022-12-31). Data for evolutionary development deleted within 10 days. -/
def evolutionDataDeletion (collected : Date) : Date := collected.addDays 10

/-- Source: Portaria 77/2018 [decreto] art. 12 n.º 9 (vigor 2022-12-31). Videoconference recordings (art. 4-B) deleted seven years after revocation or cancellation. -/
def videoRecordingDeletion (cmdEnded : Date) : Date := addYears cmdEnded 7

/-- The three CMD-lifetime records share one deletion date, and an authentication made on the last day of the
CMD is erased six years earlier than the signatures. -/
theorem lifetime_records_aligned (e : Date) :
    signatureRecordDeletion e = attributionDataDeletion e ∧
    attributionDataDeletion e = videoRecordingDeletion e ∧
    (authRecordDeletion e).y + 6 = (signatureRecordDeletion e).y := by
  refine ⟨rfl, rfl, ?_⟩
  simp only [authRecordDeletion, signatureRecordDeletion, addYears, addMonths]
  omega

/-- From 29 February 2024, one and seven years end on 28 February. -/
example : authRecordDeletion ⟨2024, 2, 29⟩ = ⟨2025, 2, 28⟩ ∧
    signatureRecordDeletion ⟨2024, 2, 29⟩ = ⟨2031, 2, 28⟩ := by
  decide +kernel

/-! ## Portaria 77/2018 art. 14 — transitional -/

/-- Source: Portaria 77/2018 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Last day of validity of CMDs existing at entry into force. -/
def legacyValidUntil : Date := ⟨2027, 12, 31⟩

/-- Source: Portaria 77/2018 [decreto] art. 14 n.º 1 (vigor 1900-01-01). A legacy CMD is valid while not replaced, cancelled or revoked, until 2027-12-31. -/
def legacyValid (today : Date) (replaced cancelledOrRevoked : Bool) : Bool :=
  decide (today ≤ legacyValidUntil) && !replaced && !cancelledOrRevoked

/-- Source: Portaria 77/2018 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Review of the sustainability model within 12 months of entry into force. -/
def sustainabilityReviewDeadline (entryIntoForce : Date) : Date := addMonths entryIntoForce 12

/-- Art. 14 is not bound by the art. 9 n.º 2 cap: a CMD attributed (hypothetically) on 2017-01-01 is still
valid on 2027-12-31, past its 10-years-30-days mark. Note, not a finding. -/
theorem legacy_may_exceed_art9_cap :
    legacyValid ⟨2027, 12, 31⟩ false false = true ∧ capEnd ⟨2017, 1, 1⟩ < ⟨2027, 12, 31⟩ := by
  decide +kernel

/-! ## Portaria 83/2018 anexo arts. 4, 5, 6, 8, 16, 17 -/

/-- Source: Portaria 83/2018 [anexo] art. 4 n.os 3, 4 (vigor 1900-01-01). Specific musical aptitude test (0-20 integer): eliminatory below 10. -/
def specificMusicalPass (g : Nat) : Bool := 10 ≤ g && g ≤ 20

/-- Source: Portaria 83/2018 [anexo] art. 5 n.os 3, 4 (vigor 1900-01-01). Specific aptitude test (musicology, 0-20 integer): eliminatory below 10. -/
def specificMusicologyPass (g : Nat) : Bool := 10 ≤ g && g ≤ 20

/-- Source: Portaria 83/2018 [anexo] art. 6 n.os 4, 7 (vigor 1900-01-01). Final General-test grade in tenths: mean of the three integer parts, rounded (half up) to tenths. -/
def generalFinalTenths (a b c : Nat) : Nat := (20 * (a + b + c) + 3) / 6

/-- Source: Portaria 83/2018 [anexo] art. 6 n.º 8 (vigor 1900-01-01). Pass: final grade ≥ 7 and no part below 5. -/
def generalPass (a b c : Nat) : Bool :=
  70 ≤ generalFinalTenths a b c && 5 ≤ a && 5 ≤ b && 5 ≤ c

/-- Source: Portaria 83/2018 [anexo] art. 6 n.os 5, 6 (vigor 1900-01-01). Eligible for dispensation: expressly requested, attends/attended a music degree, proof filed in time. -/
def generalDispensable (requested musicDegree proofInTime : Bool) : Bool :=
  requested && musicDegree && proofInTime

theorem general_pass_iff (a b c : Nat) :
    generalPass a b c = true ↔ 21 ≤ a + b + c ∧ 5 ≤ a ∧ 5 ≤ b ∧ 5 ≤ c := by
  simp only [generalPass, generalFinalTenths, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- The floor of 5 per part is compatible with the mean of 7: (5, 5, 11) passes, (6, 7, 7) fails. -/
theorem general_pass_examples : generalPass 5 5 11 = true ∧ generalPass 6 7 7 = false := by decide

/-- Facts on a candidate's admission route (art. 8). -/
structure Applicant where
  secondaryCompleted : Bool
  entranceExamsPassed : Bool
  /-- n.º 2: entrance exam replaced under art. 20-A of DL 296-A/98. -/
  entranceExamReplaced : Bool
  over23TestsPassed : Bool
  /-- n.º 3: is or was enrolled in a higher-education course. -/
  previouslyEnrolledHigherEd : Bool
  /-- n.º 4: may complete the al. a) qualification by the end of the previous school year. -/
  mayCompleteSecondaryInTime : Bool
  deriving Repr, DecidableEq

/-- Source: Portaria 83/2018 [anexo] art. 8 n.os 1-3 (vigor 1900-01-01). Unconditional admission to the competition. -/
def mayApply (p : Applicant) : Bool :=
  (p.secondaryCompleted && (p.entranceExamsPassed || p.entranceExamReplaced)) ||
  p.over23TestsPassed || p.previouslyEnrolledHigherEd

/-- Source: Portaria 83/2018 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Conditional admission. -/
def mayApplyConditionally (p : Applicant) : Bool := !mayApply p && p.mayCompleteSecondaryInTime

/-- Source: Portaria 83/2018 [anexo] art. 16 (vigor 1900-01-01). Selection minima: specific test ≥ 10, General test ≥ 7 with each part ≥ 5 (no exception for dispensed candidates). -/
def selected (specific : Nat) (general : Option (Nat × Nat × Nat)) : Bool :=
  10 ≤ specific &&
  match general with
  | some (a, b, c) => generalPass a b c
  | none => false

/-- Art. 16 is exactly the conjunction of the art. 4/5 and art. 6 thresholds for candidates who sit both. -/
theorem art16_matches_arts4_6 (s a b c : Nat) (hs : s ≤ 20) :
    selected s (some (a, b, c)) = (specificMusicalPass s && generalPass a b c) := by
  simp only [selected, specificMusicalPass]
  have : decide (s ≤ 20) = true := by simp [hs]
  rw [this, Bool.and_true]

/-- Read literally, a candidate dispensed from the General test (art. 6 n.º 5) has no grade and fails art. 16 b). -/
theorem dispensed_literal_fails_art16 (s : Nat) : selected s none = false := by
  simp [selected]

/-- Source: Portaria 83/2018 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Admissible only with PA ≥ 10 (PA in tenths). -/
def rankAdmissible (pa : Nat) : Bool := 100 ≤ pa

/-- Source: Portaria 83/2018 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Exact score in hundredths: 0,8 PA + 0,1 ES + 0,1 PI with grades in tenths. -/
def rankScoreHundredths (pa es pi : Nat) : Nat := 8 * pa + es + pi

/-- Source: Portaria 83/2018 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Score computed to tenths (half-up rounding is a reading). -/
def rankScoreTenths (pa es pi : Nat) : Nat := (rankScoreHundredths pa es pi + 5) / 10

theorem rank_score_bounds (pa es pi : Nat) (h1 : pa ≤ 200) (h2 : es ≤ 200) (h3 : pi ≤ 200)
    (hA : rankAdmissible pa = true) :
    80 ≤ rankScoreTenths pa es pi ∧ rankScoreTenths pa es pi ≤ 200 := by
  simp only [rankAdmissible, decide_eq_true_eq] at hA
  simp only [rankScoreTenths, rankScoreHundredths]
  omega

/-- n.º 1 says "escala inteira", but the n.º 2 formula gives tenths: PA 12,0, ES 15,0, PI 13,0 gives 12,4. -/
theorem rank_score_not_integer : rankScoreTenths 120 150 130 = 124 := by decide

/-! ## Decreto 32/2004 anexo art. 4 — material scope -/

/-- Source: Decreto 32/2004 [anexo] art. 4 n.os 1, 5 (vigor 1900-01-01). A regime is covered if listed in n.º 1 and not a special civil-servant or cooperante regime. -/
def regimeCovered (listedInN1 civilServantSpecial cooperante : Bool) : Bool :=
  listedInN1 && !civilServantSpecial && !cooperante

/-- Kinds of later normative acts (art. 4 n.os 2, 3). -/
inductive LaterAct
  | amendsCovered
  | newBranch
  | newBeneficiaryCategories
  deriving Repr, DecidableEq

/-- Source: Decreto 32/2004 [anexo] art. 4 n.os 2, 3 (vigor 1900-01-01). Applies to a later act: amendments always; a new branch only by agreement; new categories unless the other State notifies opposition within 3 months of publication. -/
def appliesToLaterAct (k : LaterAct) (agreement : Bool) (published : Date) (opposition : Option Date) : Bool :=
  match k with
  | .amendsCovered => true
  | .newBranch => agreement
  | .newBeneficiaryCategories =>
      match opposition with
      | none => true
      | some d => addMonths published 3 < d

theorem late_opposition_ineffective :
    appliesToLaterAct .newBeneficiaryCategories false ⟨2020, 1, 15⟩ (some ⟨2020, 4, 16⟩) = true ∧
    appliesToLaterAct .newBeneficiaryCategories false ⟨2020, 1, 15⟩ (some ⟨2020, 4, 15⟩) = false := by
  decide +kernel

/-! ## Decreto 32/2004 anexo art. 9 — special rules -/

inductive State
  | portugal
  | angola
  deriving Repr, DecidableEq

/-- Source: Decreto 32/2004 [anexo] art. 9 n.º 1 (vigor 1900-01-01). A posted worker stays under the sending State's law: expected ≤ 24 months, not replacing a posted worker, and beyond 24 months only with prior agreement, for at most 24 more. -/
def postingKeepsSendingLaw (expectedMonths actualMonths : Nat) (replacingPosted priorAgreement : Bool) : Bool :=
  !replacingPosted && decide (expectedMonths ≤ 24) &&
    (decide (actualMonths ≤ 24) || (priorAgreement && decide (actualMonths ≤ 48)))

theorem posting_max_48 (e a : Nat) (r g : Bool) (h : postingKeepsSendingLaw e a r g = true) : a ≤ 48 := by
  simp only [postingKeepsSendingLaw, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq] at h
  omega

theorem posting_no_agreement_max_24 (e a : Nat) (r : Bool) (h : postingKeepsSendingLaw e a r false = true) :
    a ≤ 24 := by
  simp only [postingKeepsSendingLaw, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq,
    Bool.false_eq_true, false_and, or_false] at h
  omega

/-- Source: Decreto 32/2004 [anexo] art. 9 n.º 2 (vigor 1900-01-01). Air/sea transport or fishing crew: law of the company's seat, unless employed by a branch in the other State. -/
def crewLaw (seat : State) (employingBranch : Option State) : State :=
  match employingBranch with
  | some b => b
  | none => seat

/-- Source: Decreto 32/2004 [anexo] art. 9 n.º 3 (vigor 1900-01-01). Loading/repair/watch on board, not crew, during the ship's stay in the other State's waters: that State's law. -/
def shipWorkLaw (watersState : State) : State := watersState

/-- Source: Decreto 32/2004 [anexo] art. 9 n.º 4 (vigor 1900-01-01). Same employer in both States: law of residence, or of the company's seat if resident in neither. -/
def multiStateLaw (residence : Option State) (seat : State) : State := residence.getD seat

/-! ## Decreto 32/2004 anexo art. 10 — diplomatic and consular staff -/

/-- Source: Decreto 32/2004 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Option deadline: 1 year from entry into force for activity begun before it, else 6 months from start. -/
def optionDeadline (entryIntoForce activityStart : Date) : Date :=
  if activityStart ≤ entryIntoForce then addMonths entryIntoForce 12 else addMonths activityStart 6

/-- Source: Decreto 32/2004 [anexo] art. 10 n.os 1, 2 (vigor 1900-01-01). Applicable law: the State of service, unless a national of the represented State opts (once, in time) for its law. -/
def diplomaticStaffLaw (serviceState representedState : State) (nationalOfRepresented : Bool)
    (optionDate : Option Date) (alreadyOpted : Bool) (entryIntoForce activityStart : Date) : State :=
  match optionDate with
  | some d =>
      if nationalOfRepresented && !alreadyOpted && decide (d ≤ optionDeadline entryIntoForce activityStart)
      then representedState else serviceState
  | none => serviceState

/-! ## Decreto 32/2004 anexo art. 22 — calculation of benefits -/

/-- Source: Decreto 32/2004 [anexo] art. 22 n.º 2 (vigor 1900-01-01). With fewer than 12 months under Angolan law, the base is total remuneration / months (floored to the cent). -/
def angolanBase (totalRemuneration : Cents) (months : Nat) (otherwiseBase : Cents) : Cents :=
  if months < 12 ∧ 0 < months then totalRemuneration / (months : Int) else otherwiseBase

/-- Source: Decreto 32/2004 [anexo] art. 22 n.º 3 (vigor 1900-01-01). Complement paid by the State of residence up to its legal minimum. -/
def residenceComplement (minimum ptBenefit aoBenefit : Cents) : Cents :=
  max 0 (minimum - (ptBenefit + aoBenefit))

theorem complement_reaches_minimum (m p a : Cents) :
    m ≤ p + a + residenceComplement m p a ∧ 0 ≤ residenceComplement m p a := by
  unfold residenceComplement Cents at *
  omega

/-! ## Decreto 32/2004 anexo art. 42 — disputes -/

/-- Source: Decreto 32/2004 [anexo] art. 42 n.os 1, 2 (vigor 1900-01-01). Unresolved dispute goes to the arbitral commission after six months of negotiation. -/
def arbitrationAvailable (disputeStart today : Date) (resolved : Bool) : Bool :=
  !resolved && decide (addMonths disputeStart 6 ≤ today)

/-! ## Decreto 32/2004 anexo art. 46 — transitional -/

/-- Benefit withheld for nationality/residence is restored from entry into force if requested
within two years, otherwise from the request date. The end of the two years passes from a Sunday or
holiday.

Source: Decreto 32/2004 [anexo] art. 46 n.os 4, 5 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def restoredBenefitStart (entryIntoForce request : Date) : Date :=
  if request ≤ passaFim (addYears entryIntoForce 2) then entryIntoForce else request

/-- Caducidade and prescription are not opposable only to requests made within the two years, the
end passed from a Sunday or holiday.

Source: Decreto 32/2004 [anexo] art. 46 n.º 5 (vigor 1900-01-01);
DL 47344/1966 [anexo] arts. 279 c), e) and 296 (vigor 1900-01-01). -/
def limitationNotOpposable (entryIntoForce request : Date) : Bool :=
  decide (request ≤ passaFim (addYears entryIntoForce 2))

theorem late_request_loses_arrears (e r : Date) (h : passaFim (addYears e 2) < r) :
    restoredBenefitStart e r = r ∧ limitationNotOpposable e r = false := by
  unfold restoredBenefitStart limitationNotOpposable
  have : ¬ r ≤ passaFim (addYears e 2) := by
    intro h'; exact absurd (Nat.lt_of_lt_of_le h h') (Nat.lt_irrefl _)
  simp [this]

/-- In force on 9 March 2023: the two years end on Sunday, 9 March 2025, so a request of Monday
still reaches back. -/
example : restoredBenefitStart ⟨2023, 3, 9⟩ ⟨2025, 3, 10⟩ = ⟨2023, 3, 9⟩ ∧
    restoredBenefitStart ⟨2023, 3, 9⟩ ⟨2025, 3, 11⟩ = ⟨2025, 3, 11⟩ ∧
    limitationNotOpposable ⟨2023, 3, 9⟩ ⟨2025, 3, 10⟩ = true := by
  decide +kernel

/-! ## Decreto 32/2004 anexo art. 47 — duration and denunciation -/

/-- Source: Decreto 32/2004 [anexo] art. 47 n.os 1, 2 (vigor 1900-01-01). Last day of the Convention after a denunciation notice: 31 December of the notice year if notified by 30 June, else (reading) of the next year. -/
def denunciationEnd (notice : Date) : Date :=
  if notice.m ≤ 6 then ⟨notice.y, 12, 31⟩ else ⟨notice.y + 1, 12, 31⟩

theorem denunciation_gives_six_months (n : Date) (hm : 1 ≤ n.m ∧ n.m ≤ 12) :
    addMonths n 6 ≤ denunciationEnd n := by
  have hd := daysInMonth_le_31 (n.y + (n.m - 1 + 6) / 12) ((n.m - 1 + 6) % 12 + 1)
  show (addMonths n 6).key ≤ (denunciationEnd n).key
  unfold denunciationEnd
  split <;>
  · simp only [addMonths, Date.key]
    have := Nat.min_le_right n.d (Date.daysInMonth (n.y + (n.m - 1 + 6) / 12) ((n.m - 1 + 6) % 12 + 1))
    omega

/-! ## DLR 21/2016/M art. 22 -/

/-- Source: DLR 21/2016/M [corpo] art. 22 n.º 2 (vigor 1900-01-01). The IFCN, IP-RAM statutes are approved within 60 days of the decree's entry into force. -/
def ifcnStatutesDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-! ## DL 519-F/1979 arts. 5, 13 — location of offices -/

/-- Source: DL 519-F/1979 [corpo] art. 5 n.º 3 (vigor 2009-01-01). A registry office may sit in the concelho seat, or outside it only in a freguesia seat with more than 30 000 inhabitants. -/
def registryOfficeLocationAllowed (concelhoSeat freguesiaSeat : Bool) (population : Nat) : Bool :=
  concelhoSeat || (freguesiaSeat && decide (30000 < population))

/-- Source: DL 519-F/1979 [corpo] art. 5 n.º 2 (vigor 2009-01-01). More than one office of the same kind in a concelho only when the volume of work justifies it. -/
def additionalRegistryOfficeAllowed (volumeJustifies : Bool) : Bool := volumeJustifies

/-- Source: DL 519-F/1979 [corpo] art. 13 n.os 1, 2 (vigor 1900-01-01). A notary office may sit in the concelho seat, or outside it only in a freguesia seat with more than 30 000 inhabitants. -/
def notaryOfficeLocationAllowed (concelhoSeat freguesiaSeat : Bool) (population : Nat) : Bool :=
  concelhoSeat || (freguesiaSeat && decide (30000 < population))

/-- Registry and notary offices obey the same location test; exactly 30 000 inhabitants does not suffice. -/
theorem location_rules_coincide (c f : Bool) (p : Nat) :
    registryOfficeLocationAllowed c f p = notaryOfficeLocationAllowed c f p ∧
    registryOfficeLocationAllowed false true 30000 = false := by
  simp [registryOfficeLocationAllowed, notaryOfficeLocationAllowed]

/-! ## DL 519-F/1979 art. 34 — Conservatória dos Registos Centrais -/

/-- Service grade, ordered; only `bom` and `bomComDistincao` are named by the article. -/
inductive Grade
  | belowBom
  | bom
  | bomComDistincao
  | aboveBomComDistincao
  deriving Repr, DecidableEq

def Grade.rank : Grade → Nat
  | .belowBom => 0
  | .bom => 1
  | .bomComDistincao => 2
  | .aboveBomComDistincao => 3

/-- Source: DL 519-F/1979 [corpo] art. 34 n.os 1, 2 (vigor 1993-09-01). Commission of service length in years (periods of three years). -/
def commissionYears : Nat := 3

/-- Source: DL 519-F/1979 [corpo] art. 34 n.º 1 (vigor 1993-09-01). Conservador: civil-registry conservador with more than 8 years of service and grade not below "Bom com distinção". -/
def eligibleConservadorRC (civilRegistryConservador : Bool) (serviceStart appointment : Date) (g : Grade) : Bool :=
  civilRegistryConservador && decide (addYears serviceStart 8 < appointment) && decide (2 ≤ g.rank)

/-- Source: DL 519-F/1979 [corpo] art. 34 n.º 2 (vigor 1993-09-01). Conservador-adjunto: more than 5 years of service and grade not below "Bom". -/
def eligibleAdjuntoRC (civilRegistryConservador : Bool) (serviceStart appointment : Date) (g : Grade) : Bool :=
  civilRegistryConservador && decide (addYears serviceStart 5 < appointment) && decide (1 ≤ g.rank)

theorem conservador_implies_adjunto (c : Bool) (s a : Date) (g : Grade)
    (h : eligibleConservadorRC c s a g = true) : eligibleAdjuntoRC c s a g = true := by
  simp only [eligibleConservadorRC, eligibleAdjuntoRC, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨hc, hs⟩, hg⟩ := h
  refine ⟨⟨hc, ?_⟩, by omega⟩
  show (addYears s 5).key < a.key
  have : (addYears s 8).key < a.key := hs
  have h31 := daysInMonth_le_31 (s.y + (s.m - 1 + 12 * 5) / 12) ((s.m - 1 + 12 * 5) % 12 + 1)
  have hmin := Nat.min_le_right s.d
    (Date.daysInMonth (s.y + (s.m - 1 + 12 * 5) / 12) ((s.m - 1 + 12 * 5) % 12 + 1))
  simp only [addYears, addMonths, Date.key] at *
  omega

/-! ## DL 519-F/1979 art. 56 — substitutes' emolument share -/

inductive Substitute
  | accumulating      -- a) conservador/notário designado em acumulação
  | exclusive         -- b) nomeado/destacado em função exclusiva de substituição
  | ajudante          -- c) ajudante
  deriving Repr, DecidableEq

/-- Source: DL 519-F/1979 [corpo] art. 56 n.os 1, 2 (vigor 1995-10-05). Emolument share of a substitute (in `scaled` units): 70 % in accumulation, full if exclusive, full on option for an ajudante, full for an interim appointment. -/
def substituteShare (k : Substitute) (interim ajudanteOpts : Bool) (postShare : Cents) : Int :=
  if interim then scaled postShare 100000
  else match k with
    | .accumulating => scaled postShare 70000
    | .exclusive => scaled postShare 100000
    | .ajudante => if ajudanteOpts then scaled postShare 100000 else 0

/-- Source: DL 519-F/1979 [corpo] art. 56 n.º 3 (vigor 1995-10-05). Travel costs except for interim; daily allowance only when accumulating with the head of an office in another locality. -/
def travelCostsDue (interim : Bool) : Bool := !interim

/-- Source: DL 519-F/1979 [corpo] art. 56 n.º 3 (vigor 1995-10-05). Ajudas de custo: not interim, and accumulation with the head of an office in another locality. -/
def dailyAllowanceDue (interim accumulatingHeadElsewhere : Bool) : Bool := !interim && accumulatingHeadElsewhere

theorem accumulating_gets_less (p : Cents) (hp : 0 < p) :
    substituteShare .accumulating false false p < substituteShare .exclusive false false p := by
  simp only [substituteShare, scaled, Bool.false_eq_true, ↓reduceIte]
  unfold Cents at *
  omega

/-! ## DL 519-F/1979 art. 69 — hierarchical reclamation -/

/-- Source: DL 519-F/1979 [corpo] art. 69 n.º 3 (vigor 1900-01-01). Reclamation to the director-general within 60 days of receipt of the decision. -/
def reclamationDeadline (receipt : Date) : Date := receipt.addDays 60

/-- Source: DL 519-F/1979 [corpo] art. 69 n.º 4 (vigor 1900-01-01). After an unfavourable director-general decision, the appeal against the initial decision is filed within 8 days of notification. -/
def postReclamationAppealDeadline (notification : Date) : Date := notification.addDays 8

/-- Source: DL 519-F/1979 [corpo] art. 69 n.os 2, 3 (vigor 1900-01-01). Reclamation admissible: in time and, if the decision is appealable to court, before any appeal is filed. -/
def reclamationAdmissible (receipt filed : Date) (appealable appealAlreadyFiled : Bool) : Bool :=
  decide (filed ≤ reclamationDeadline receipt) && !(appealable && appealAlreadyFiled)

/-- Source: DL 519-F/1979 [corpo] art. 69 n.º 5 (vigor 1900-01-01). The reclamation proceeds only if no judicial appeal was filed before it is decided (simultaneous or earlier appeal prevails). -/
def reclamationProceeds (admissible appealFiledBeforeDecision : Bool) : Bool :=
  admissible && !appealFiledBeforeDecision

theorem appeal_prevails (adm : Bool) : reclamationProceeds adm true = false := by
  simp [reclamationProceeds]

end Law.Acts.Varios.P1887
