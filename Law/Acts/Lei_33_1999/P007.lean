import Law.Common
import Law.Prazos.Counting

/-!
# Lei 33/1999 (identificação civil), batch 007: compulsory presentation of the BI, validity, renewal,
documents accompanying the request, access logs, retention of data and documents, complaints, nationality-loss
communication, offences and coimas

## Articles formalized
Lei 33/1999 [corpo] arts. 4 (when the BI must be shown; provisional school enrolment, 60 days), 13 (validity 5 / 10
years / for life, extension ≤ 1 year), 14 (renewal grounds, 6-month window), 15 (documents; 12-month validity of
certificates, minors under 16), 26 n.º 2 (search logs kept ≥ 1 year), 31 (data kept 5 years after death, historic
file 20 years), 32 (microfilming before destruction; other documents after 1 year), 38 (rectification, 2.ª via,
free issue), 40 (deadline: day 8 of the following month), 47 n.º 2 (prison ≤ 1 year or fine ≤ 120 days), 49 (coima
249,40–748,20 €, 60/40 split), 50 (coima 498,80–3 740,98 €, seizure, n.ºs 2–4 of art. 49). Nothing triaged.

## Modelling choices and readings
* Dates use `Law.Date`; periods in months/years end on the corresponding day (`Law.Prazos.addMonths`, CC 279 c)).
  Short periods in days (art. 4 n.º 2, art. 38 n.º 3) are elapsed calendar days from the trigger, an input.
* Art. 13 n.º 1: "antes ou depois de o titular atingir 35 anos" read as: age at issue < 35 → 5 years, ≥ 35 → 10
  years; "depois de perfazer 55 anos" read as age at issue ≥ 55 → for life. N.º 2: the extension is up to 12 months
  and needs the services' convenience (a `Bool`).
* Art. 14 n.º 3: renewal for lapse may be requested on a day `r` with `r ≤ term ≤ r + 6 months`; a lifetime card has
  no term, so it can never be renewed on that ground (`lifetime_no_lapse_renewal`).
* Art. 15 n.º 2: "certidões … referentes a menores de 16 anos" — the text does not say at which moment the holder
  must be under 16 (issue of the certificate or submission of the request). Both readings are modelled;
  `art15_readings_differ` gives the case where they part. A drafting ambiguity, noted only.
  N.º 1 a) "obtidas há menos de um ano" is strict. N.º 4 ("pode ser solicitada") is a discretionary `Bool`.
* Art. 31: the limits apply only once the holder has died (no limit while alive). The database period is contained
  in the historic-file period (`art31_db_within_historic`).
* Art. 38 n.º 3: free if (service error ∧ complaint within 30 days of issue of the original) ∨ loss of the request
  or of the card before delivery.
* Art. 40: the communication is the one by the Conservatória dos Registos Centrais of art. 23 n.º 4 (read from the
  DB: "A perda da nacionalidade é recolhida da comunicação da Conservatória dos Registos Centrais"); "por cidadãos
  portugueses" qualifies the loss of nationality, not who communicates.
* Arts. 49–50: coimas in cents, inclusive bounds; the 60 % / 40 % split is kept exact (units of 1/100 cent).
  Art. 50 n.º 2 applies art. 49 n.ºs 2–4 (competence, recurso hierárquico, split): only the split is computed.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Left out
Art. 14 n.ºs 1 and 4 and art. 15 n.º 5 (form and place of the request / proof of name change: procedure);
art. 26 n.º 1 (duty to adopt measures); art. 47 n.º 1 (pure reference to Lei 67/98 arts. 35 ff.); art. 49 n.ºs 2–3
(competence, recurso hierárquico).
-/

namespace Law.Acts.Lei_33_1999.P007

open Law
open Law.Prazos (addMonths mesesAntes)

/-! ## Art. 4 — compulsory presentation of the BI -/

/-- School levels relevant to art. 4 n.º 1 a). -/
inductive SchoolLevel | basico1 | basico2 | basico3 | secundario | superior
  deriving DecidableEq, Repr

/-- Situations listed in art. 4 n.º 1 (plus "quando exigida por legislação especial"). -/
inductive Purpose
  | specialLaw
  | schoolEnrolment (lvl : SchoolLevel)
  | passport
  | taxDeclarant
  | drivingOrPilotLicence
  | publicServant
  | nubente
  | huntingOrWeaponLicence
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 33/1999 [corpo] art. 4 n.º 1 (vigor 1900-01-01). Presentation of the BI is compulsory for a national
citizen in the listed cases; for school enrolment only from the 2.º ciclo do ensino básico. -/
def biRequired : Purpose → Bool
  | .specialLaw => true
  | .schoolEnrolment l => l != .basico1
  | .passport | .taxDeclarant | .drivingOrPilotLicence | .publicServant | .nubente
  | .huntingOrWeaponLicence => true
  | .other => false

/-- Status of a school enrolment. -/
inductive Enrolment | provisional | definitive | void
  deriving DecidableEq, Repr

/-- Source: Lei 33/1999 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Without the BI the enrolment is provisional; it
becomes void if the BI is not presented at the school office within 60 days. `presentedOn` = day (counted from the
enrolment) on which the BI was presented, if ever; `t` = days elapsed. -/
def enrolmentStatus (shownAtEnrolment : Bool) (presentedOn : Option Nat) (t : Nat) : Enrolment :=
  if shownAtEnrolment then .definitive else
  match presentedOn with
  | some d => if d ≤ 60 ∧ d ≤ t then .definitive else if t ≤ 60 then .provisional else .void
  | none => if t ≤ 60 then .provisional else .void

/-- Presentation after day 60 cannot rescue the enrolment. -/
theorem art4_late_presentation_void (d t : Nat) (hd : 60 < d) (ht : 60 < t) :
    enrolmentStatus false (some d) t = .void := by
  have h1 : ¬ (d ≤ 60 ∧ d ≤ t) := by omega
  have h2 : ¬ t ≤ 60 := by omega
  simp [enrolmentStatus, h1, h2]

/-! ## Art. 13 — validity -/

/-- Validity of a BI. -/
inductive Validity | years (n : Nat) | lifetime
  deriving DecidableEq, Repr

/-- Source: Lei 33/1999 [corpo] art. 13 n.º 1 (vigor 1900-01-01). 5 years if issued before 35, 10 years from 35,
for life when issued after the holder turns 55 (age in whole years at issue). -/
def validity (ageAtIssue : Nat) : Validity :=
  if 55 ≤ ageAtIssue then .lifetime else if 35 ≤ ageAtIssue then .years 10 else .years 5

/-- Source: Lei 33/1999 [corpo] art. 13 n.º 2 (vigor 1900-01-01). Extension "por conveniência dos serviços" by at
most one year (in months). -/
def extensionOk (convenience : Bool) (extMonths : Nat) : Bool :=
  extMonths == 0 || (convenience && extMonths ≤ 12)

/-- Source: Lei 33/1999 [corpo] art. 13 n.ºs 1–2 (vigor 1900-01-01). Term of a BI (none if lifetime), including an
admissible extension. -/
def term (issue : Date) (ageAtIssue extMonths : Nat) : Option Date :=
  match validity ageAtIssue with
  | .lifetime => none
  | .years n => some (addMonths issue (12 * n + extMonths))

/-- Age of the holder (in years) at which a time-limited card expires, ignoring the extension. -/
def expiryAge (ageAtIssue : Nat) : Option Nat :=
  match validity ageAtIssue with
  | .lifetime => none
  | .years n => some (ageAtIssue + n)

/-- A time-limited BI never runs past the holder's 64th birthday-year (65 with the maximal extension); every
card issued from 55 is for life. -/
theorem art13_expiry_age_le (a k : Nat) (h : expiryAge a = some k) : k ≤ 64 := by
  unfold expiryAge validity at h
  by_cases h1 : 55 ≤ a
  · simp [h1] at h
  · by_cases h2 : 35 ≤ a
    · simp [h1, h2] at h; omega
    · simp [h1, h2] at h; omega

/-- Validity never shortens with age at issue. -/
theorem art13_monotone (a b : Nat) (hab : a ≤ b) (n m : Nat)
    (ha : validity a = .years n) (hb : validity b = .years m) : n ≤ m := by
  unfold validity at ha hb
  by_cases h1 : 55 ≤ b
  · simp [h1] at hb
  · have h1' : ¬ 55 ≤ a := by omega
    by_cases h2 : 35 ≤ a
    · have : 35 ≤ b := by omega
      simp [h1, h1', h2, this] at ha hb; omega
    · simp [h1', h2] at ha
      by_cases h3 : 35 ≤ b <;> simp [h1, h3] at hb <;> omega

/-! ## Art. 14 — renewal -/

/-- Grounds for renewal, art. 14 n.º 2. -/
inductive RenewalGround | lapse | outdatedData | badCondition | loss | destruction | theft
  deriving DecidableEq, Repr

/-- Source: Lei 33/1999 [corpo] art. 14 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Renewal for lapse of validity may be requested in the six
months preceding the term. -/
def lapseWindow (request trm : Date) : Bool :=
  decide (mesesAntes trm 6 ≤ request) && decide (request ≤ trm)

/-- The window for a term on 31 August opens on 28 February. -/
example :
    lapseWindow ⟨2026, 2, 28⟩ ⟨2026, 8, 31⟩ = true ∧
    lapseWindow ⟨2026, 2, 27⟩ ⟨2026, 8, 31⟩ = false := by decide

/-- Source: Lei 33/1999 [corpo] art. 14 n.ºs 2–3 (vigor 1900-01-01). Admissibility of a renewal request on a given
ground; the other grounds (n.º 2, subject to art. 19 for bad condition/loss/destruction/theft) are not time-bound. -/
def renewalAdmissible (g : RenewalGround) (request : Date) (trm : Option Date) : Bool :=
  match g with
  | .lapse => match trm with
    | some t => lapseWindow request t
    | none => false
  | _ => true

/-- A lifetime BI (issued from 55) can never be renewed for lapse of validity. -/
theorem lifetime_no_lapse_renewal (issue request : Date) (a e : Nat) (h : 55 ≤ a) :
    renewalAdmissible .lapse request (term issue a e) = false := by
  simp [renewalAdmissible, term, validity, h]

/-! ## Art. 15 — documents accompanying the request -/

/-- Photos must have been «obtidas há menos de um ano» at the request.

Source: Lei 33/1999 [corpo] art. 15 n.º 1 a) (vigor 1900-01-01);
DL 47344/1966 [anexo] art. 279 c) (vigor 1900-01-01), counted back. -/
def photoRecent (taken request : Date) : Bool := decide (mesesAntes request 12 < taken)

/-- On 28 February 2025 a photo of 29 February 2024 is less than a year old. -/
example :
    photoRecent ⟨2024, 2, 29⟩ ⟨2025, 2, 28⟩ = true ∧
    photoRecent ⟨2024, 2, 28⟩ ⟨2025, 2, 28⟩ = false := by decide

/-- Source: Lei 33/1999 [corpo] art. 15 n.º 2 (vigor 1900-01-01). Certificates are valid for 12 months from issue,
except those concerning minors under 16, which have no time limit. `minorUnder16` per the chosen reading. -/
def certValid (minorUnder16 : Bool) (issued use : Date) : Bool :=
  minorUnder16 || decide (use ≤ addMonths issued 12)

/-- Reading A: the holder's age at the issue of the certificate decides. -/
def certValidAtIssue (ageAtIssue : Nat) (issued use : Date) : Bool := certValid (ageAtIssue < 16) issued use
/-- Reading B: the holder's age at the request decides. -/
def certValidAtUse (ageAtUse : Nat) (issued use : Date) : Bool := certValid (ageAtUse < 16) issued use

/-- The two readings part when a certificate issued to a 15-year-old is used two years later, at 17. -/
theorem art15_readings_differ :
    certValidAtIssue 15 ⟨2020, 1, 1⟩ ⟨2022, 1, 2⟩ = true ∧
    certValidAtUse 17 ⟨2020, 1, 1⟩ ⟨2022, 1, 2⟩ = false := by decide

/-- Source: Lei 33/1999 [corpo] art. 15 n.ºs 1 b), 3, 4 (vigor 1900-01-01). Whether the birth certificate must be
submitted: always on a first request; on renewal only if there were changes it must prove, or if the services ask
for it because the last BI was not shown or its security features were altered. -/
def birthCertRequired (renewal changes lastBiNotShownOrAltered servicesAsk : Bool) : Bool :=
  !renewal || changes || (lastBiNotShownOrAltered && servicesAsk)

/-- Source: Lei 33/1999 [corpo] art. 15 n.º 1 (vigor 1900-01-01). The request is complete with two identical recent
photos, the birth certificate where required (and still valid) and the verbete with fingerprint. -/
def requestComplete (photos : Nat) (photosRecent certRequired certOk verbete : Bool) : Bool :=
  photos == 2 && photosRecent && (!certRequired || certOk) && verbete

/-! ## Art. 26 n.º 2 — search logs -/

/-- Source: Lei 33/1999 [corpo] art. 26 n.º 2 (vigor 1900-01-01). Logs of direct searches (or attempts) must be kept
for at least one year: deleting on `deleted` is lawful only from one year after the search. -/
def logDeletionOk (search deleted : Date) : Bool := decide (addMonths search 12 ≤ deleted)

/-! ## Art. 31 — retention of personal data -/

/-- Source: Lei 33/1999 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Data may stay in the database until five years
after the holder's death (no limit while alive). -/
def inDatabaseAllowed (death : Option Date) (t : Date) : Bool :=
  match death with
  | none => true
  | some d => decide (t ≤ addMonths d 60)

/-- Source: Lei 33/1999 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Data may be kept in a historic file for 20 years
from the holder's death. -/
def inHistoricAllowed (death : Option Date) (t : Date) : Bool :=
  match death with
  | none => true
  | some d => decide (t ≤ addMonths d 240)

theorem addMonths_key_mono (d : Date) (j k : Nat) (h : j ≤ k) :
    (addMonths d j).key ≤ (addMonths d k).key := by
  unfold addMonths Date.key
  simp only
  have hm : (d.m - 1 + j) / 12 * 12 + (d.m - 1 + j) % 12 ≤ (d.m - 1 + k) / 12 * 12 + (d.m - 1 + k) % 12 := by
    have := Nat.div_add_mod (d.m - 1 + j) 12
    have := Nat.div_add_mod (d.m - 1 + k) 12
    omega
  have hd1 : min d.d (Date.daysInMonth (d.y + (d.m - 1 + j) / 12) ((d.m - 1 + j) % 12 + 1)) ≤ 31 := by
    have : Date.daysInMonth (d.y + (d.m - 1 + j) / 12) ((d.m - 1 + j) % 12 + 1) ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  have hj := Nat.mod_lt (d.m - 1 + j) (by decide : 12 > 0)
  have hk := Nat.mod_lt (d.m - 1 + k) (by decide : 12 > 0)
  by_cases hy : (d.m - 1 + j) / 12 = (d.m - 1 + k) / 12
  · have hmm : (d.m - 1 + j) % 12 ≤ (d.m - 1 + k) % 12 := by omega
    rw [hy] at hd1 ⊢
    rcases Nat.lt_or_eq_of_le hmm with hlt | heq
    · have : min d.d (Date.daysInMonth (d.y + (d.m - 1 + k) / 12) ((d.m - 1 + j) % 12 + 1)) ≤ 31 := hd1
      omega
    · rw [heq]; omega
  · have hy' : (d.m - 1 + j) / 12 + 1 ≤ (d.m - 1 + k) / 12 := by
      have := Nat.div_le_div_right (c := 12) (Nat.add_le_add_left h (d.m - 1)); omega
    have : (d.y + (d.m - 1 + j) / 12) * 10000 + 10000 ≤ (d.y + (d.m - 1 + k) / 12) * 10000 := by
      rw [Nat.add_mul, Nat.add_mul]; have := Nat.mul_le_mul_right 10000 hy'; omega
    omega

/-- Whenever data may lawfully stay in the database, it may also stay in the historic file. -/
theorem art31_db_within_historic (d t : Date)
    (h : inDatabaseAllowed (some d) t = true) : inHistoricAllowed (some d) t = true := by
  simp only [inDatabaseAllowed, inHistoricAllowed, decide_eq_true_eq] at *
  have := addMonths_key_mono d 60 240 (by decide)
  show t.key ≤ _
  exact Nat.le_trans h this

/-! ## Art. 32 — retention of documents -/

/-- Source: Lei 33/1999 [corpo] art. 32 n.º 1 (vigor 1900-01-01). BI requests and certificates not issued by the
Portuguese civil registry may be destroyed only after microfilming or secure electronic storage. -/
def requestDestructionOk (archived : Bool) : Bool := archived

/-- Source: Lei 33/1999 [corpo] art. 32 n.º 2 (vigor 1900-01-01). Other service documents may be destroyed one year
after their date, unless they contain a decision with permanent effect. -/
def otherDestructionOk (permanentDecision : Bool) (docDate t : Date) : Bool :=
  !permanentDecision && decide (addMonths docDate 12 ≤ t)

/-! ## Art. 38 — complaints -/

/-- Source: Lei 33/1999 [corpo] art. 38 n.ºs 1–2 (vigor 1900-01-01). A new card (rectified BI or 2.ª via) is due if
a complaint for error is upheld or the card was lost before delivery. -/
def reissueDue (complaintUpheldForError lostBeforeDelivery : Bool) : Bool :=
  complaintUpheldForError || lostBeforeDelivery

/-- Source: Lei 33/1999 [corpo] art. 38 n.º 3 (vigor 1900-01-01). The reissue is free for an error of the services
complained of within 30 days of the original's issue, or for loss of the request or card before delivery.
`daysToComplaint` = days from issue of the original to the complaint. -/
def reissueFree (serviceError : Bool) (daysToComplaint : Nat) (lostBeforeDelivery : Bool) : Bool :=
  (serviceError && daysToComplaint ≤ 30) || lostBeforeDelivery

/-- A service error complained of on day 31 is charged, unless the card was lost before delivery. -/
theorem art38_day31_charged : reissueFree true 31 false = false ∧ reissueFree true 31 true = true := by decide

/-! ## Art. 40 — communication of loss of nationality -/

/-- Source: Lei 33/1999 [corpo] art. 40 (vigor 1900-01-01). The communication must reach the Direcção de Serviços de
Identificação Civil by day 8 of the month after the registration. -/
def nationalityLossDeadline (reg : Date) : Date :=
  if reg.m = 12 then ⟨reg.y + 1, 1, 8⟩ else ⟨reg.y, reg.m + 1, 8⟩

/-- Source: Lei 33/1999 [corpo] art. 40 (vigor 1900-01-01). Timeliness of the communication. -/
def nationalityLossTimely (reg comm : Date) : Bool := decide (comm ≤ nationalityLossDeadline reg)

/-- The deadline always falls strictly after the registration (for a valid date). -/
theorem art40_deadline_after (reg : Date) (h : reg.valid = true) : reg < nationalityLossDeadline reg := by
  unfold Date.valid at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  have hd : reg.d ≤ 31 := by
    have : Date.daysInMonth reg.y reg.m ≤ 31 := by unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  unfold nationalityLossDeadline
  show reg.key < _
  split <;> simp [Date.key] <;> omega

/-! ## Art. 47 n.º 2 — misuse of non-automated files -/

/-- Penalty frame of art. 47 n.º 2. -/
structure CrimeFrame where
  prisonMaxMonths : Nat
  fineMaxDays : Nat
  deriving Repr

/-- Source: Lei 33/1999 [corpo] art. 47 n.º 2 (vigor 1900-01-01). Improperly obtaining, supplying or using data
from non-automated civil-identification files, diverting them from their legal purpose: prison up to one year or a
fine up to 120 days (alternative). -/
def art47Frame : CrimeFrame := ⟨12, 120⟩

/-- Source: Lei 33/1999 [corpo] art. 47 n.º 2 (vigor 1900-01-01). The crime requires improper obtaining, supply or
use, and diversion from the legal purpose. -/
def art47Applies (improper obtainedSuppliedOrUsed diverted : Bool) : Bool :=
  improper && obtainedSuppliedOrUsed && diverted

/-! ## Arts. 49–50 — coimas -/

/-- Source: Lei 33/1999 [corpo] art. 49 n.º 1 (vigor 2002-01-01). Unlawful retention of another person's BI:
coima 249,40 € to 748,20 € (cents). -/
def art49Min : Cents := 24940
/-- Source: Lei 33/1999 [corpo] art. 49 n.º 1 (vigor 2002-01-01). Maximum of the coima (cents). -/
def art49Max : Cents := 74820

/-- Source: Lei 33/1999 [corpo] art. 50 n.º 1 (vigor 2002-01-01). Unauthorised sale of exclusive official forms:
coima 498,80 € to 3 740,98 € (cents), plus seizure of the forms and of the proceeds. -/
def art50Min : Cents := 49880
/-- Source: Lei 33/1999 [corpo] art. 50 n.º 1 (vigor 2002-01-01). Maximum of the coima (cents). -/
def art50Max : Cents := 374098

/-- Source: Lei 33/1999 [corpo] art. 50 n.º 1 (vigor 2002-01-01). The sale is an offence only without an
authorising despacho; seizure of forms and proceeds accompanies the coima. -/
def art50Offence (authorised : Bool) : Bool := !authorised

/-- Source: Lei 33/1999 [corpo] art. 49 n.º 1 (vigor 2002-01-01). A concrete coima respects the frame of art. 49. -/
def art49InFrame (c : Cents) : Bool := decide (art49Min ≤ c ∧ c ≤ art49Max)
/-- Source: Lei 33/1999 [corpo] art. 50 n.º 1 (vigor 2002-01-01). A concrete coima respects the frame of art. 50. -/
def art50InFrame (c : Cents) : Bool := decide (art50Min ≤ c ∧ c ≤ art50Max)

/-- Source: Lei 33/1999 [corpo] art. 49 n.º 4 (vigor 2002-01-01), applied to art. 50 by art. 50 n.º 2 (vigor
2002-01-01). 60 % of the proceeds to the State, 40 % to the Cofre dos Conservadores, Notários e Funcionários de
Justiça; exact, in units of 1/100 cent. -/
def stateShare (c : Cents) : Int := c * 60
/-- Source: Lei 33/1999 [corpo] art. 49 n.º 4 (vigor 2002-01-01). Cofre's 40 % share (units of 1/100 cent). -/
def cofreShare (c : Cents) : Int := c * 40

theorem art49_split_exhaustive (c : Cents) : stateShare c + cofreShare c = c * 100 := by
  unfold stateShare cofreShare; omega

end Law.Acts.Lei_33_1999.P007
