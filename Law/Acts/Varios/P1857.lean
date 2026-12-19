import Law.Common

/-!
# Miscellaneous acts, batch 1857

Articles from DL 265/1999 (complemento por dependência), DL 122/2000 (legal protection of databases),
DL 250/2003 (aeronautical medicine), DL 383/2007 (diplomatic passports), DL 82/2009 (health authorities),
DL 112/2009 (electronic registration device and tolls), DL 118/2011 (organic law of the AT) and DL 130/2019
(cartography, transitional regime).

## Articles formalized
* DL 265/1999 art. 25 (coima of 20 000$00 to 50 000$00 for false declarations or omissions leading to an undue
  grant).
* DL 122/2000 art. 6 (70 years after the author's death / first disclosure), art. 11 (crime: prison up to
  3 years or fine), art. 16 (manufacturer's right: 15 years from 1 January after manufacture, restarted by
  making available to the public before the lapse), art. 21 (application in time).
* DL 250/2003 art. 4 (AMC: certification up to 3 years, competences), art. 5 (AME: certification up to
  3 years, at least 10 exams a year, lapse at 70, competences), art. 8 (5 and 20 working-day periods),
  art. 12 (validity table by class and age, revalidation vs renewal), art. 15 (accessory sanctions), art. 16
  (cautionary suspension up to six months), art. 23 (entry into force 60 days after publication).
* DL 383/2007 art. 9 (validity of diplomatic passports).
* DL 82/2009 art. 4 (eligibility, renewal 90 days before the term, 90-day caretaker cap, out-of-area
  authorisation up to one year, three in total, no cumulative pay), art. 10 (400 € supplement), art. 19
  (entry into force 90 days after publication).
* DL 112/2009 art. 2 (amended Regulamento art. 3 n.os 5, 6 and art. 5 n.os 6, 7), art. 4-A (toll payment forms),
  art. 5 (60-day deadline for the portarias).
* DL 118/2011 art. 3 (grades of DG and subdirectors), art. 8 n.º 7 (50/50 split of GNR-reported coimas), art. 10 (grade of each management post),
  art. 13-B (U-TAX consultants).
* DL 130/2019 art. 3 (90-day transitional declaration, lapse of registration).

## Modelling choices and readings
* Day periods are calendar days (`Date.addDays`); month and year periods use `addMonths` (same day,
  clamped). "Dias úteis" (DL 250/2003 art. 8) skip Saturdays, Sundays and a holiday predicate given as input.
* Periods counted from publication start on the publication date in the DB header. DL 122/2000 has no
  entry-into-force article in the DB, so its entry date (art. 21 n.º 4) is a parameter.
* DL 122/2000 art. 6 n.º 3 sends the counting to the general copyright rules, which are not in the DB; the
  start of the count is a parameter `countStart : Nat → Nat` (year of the event to first year counted).
* DL 122/2000 art. 16: the right lasts the 15 calendar years starting on 1 January of the year after the
  anchor year; we return the last protected year (anchor + 15).
* DL 250/2003 art. 12: "até à idade de N anos" read as age < N, "ultrapassado os 40 anos" as age > 40.
  N.º 5 "marcado com uma antecedência mínima de 15 dias" read as booked at least 15 days before the
  expiry; the exam must be in the 45 days before the expiry.
* DL 265/1999 art. 25 amounts are kept in escudos as printed (no euro conversion in the text).
* Judgment facts ("razões médicas devidamente fundamentadas", "não sendo possível") are `Bool` inputs.

## Notes (not findings)
* DL 250/2003 art. 12 n.º 3: if "até à idade de 65 anos" were inclusive it would overlap "a partir da idade
  de 65 anos" at exactly 65 (`class2_inclusive_reading_overlaps_at_65`); the exclusive reading has no gap.
* DL 250/2003 art. 12 n.º 5 "por igual período" vs n.º 2: a class 1 holder examined at 40 and revalidated at
  41 gets 12 months by "igual período" but 6 months by n.º 2 (`revalidation_igual_vs_age_rule`). N.º 9 sends
  the matter to JAR-FCL 3.105 (not in the DB), so this is left as a reading, not a finding.
* DL 250/2003 art. 15 n.º 2 and art. 16: the offence of art. 14 n.º 2 is defined by the AMC/AME certificate
  having lapsed, yet the sanction is suspension of the certificate; it bites only if the certificate was
  renewed meanwhile. Art. 15 n.º 1 a) likewise interdicts functions "inerentes ao certificado" for an offender
  who by art. 14 n.º 1 a) holds no certificate; read as a bar on the activity.
* DL 250/2003 art. 15/16: the light offence of art. 14 n.º 3 carries no accessory sanction and no cautionary
  suspension; the very serious offence a) carries interdiction but no cautionary suspension
  (`no_cautionary_for_a`).
* DL 122/2000 art. 16 n.º 2: making the base public in the last protected year pushes the last protected year
  to 30 years after manufacture (`public_release_extends_to_30`).
* Spent transitional rules (DL 112/2009 art. 5, DL 130/2019 art. 3, entry-into-force articles) are encoded
  with their dates.

## Left out
DL 118/2011 art. 3 n.º 3 and the count of 12 subdirectors; art. 8 n.os 1-6 (list of revenues, percentages set by
despacho); DL 250/2003 art. 4 n.os 2, 3, 6, art. 5 n.os 2, 4, 7, art. 8 n.º 2, art. 12 n.os 7-9 (only the
reduction power is encoded); DL 82/2009 art. 4 n.os 1-3, 5-7, 9, 12, 13, 15 (who designates whom);
DL 112/2009 art. 2 Regulamento arts. 1, 2 (scope and definitions), art. 3 n.os 7-9; art. 4-A n.os 6, 8.
-/

namespace Law.Acts.Varios.P1857

open Law

/-- Add `k` calendar months, keeping the day (clamped to the month's length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-- Earlier of two dates. -/
def minDate (a b : Date) : Date := if a ≤ b then a else b

/-- Working-day stepper with explicit fuel (one unit per calendar day examined). -/
def workingDaysGo (holiday : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | _ + 1, t, 0 => t
  | f + 1, t, k + 1 =>
    let n := t.addDays 1
    if decide (n.weekday ≥ 5) || holiday n then workingDaysGo holiday f n (k + 1)
    else workingDaysGo holiday f n k

/-- Add `k` working days (skip Saturday, Sunday and `holiday`), counting from the day after `t`.
Fuel 7k + 366 calendar days: enough unless the holiday input blocks out more than a year. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) (k : Nat) : Date :=
  workingDaysGo holiday (7 * k + 366) t k

/-! ## DL 265/1999 -/

/-- Source: DL 265/1999 [corpo] art. 25 (vigor 1900-01-01). False declarations or omissions about the obligations of
applicants and holders that result in the undue grant of the benefit are a contra-ordenação. -/
def dl265_offence (falseDeclarationOrOmission undueGrant : Bool) : Bool :=
  falseDeclarationOrOmission && undueGrant

/-- Source: DL 265/1999 [corpo] art. 25 (vigor 1900-01-01). Coima frame in escudos: 20 000$00 to 50 000$00. -/
def dl265_coimaMin : Nat := 20000
/-- Source: DL 265/1999 [corpo] art. 25 (vigor 1900-01-01). Upper bound of the coima frame, in escudos. -/
def dl265_coimaMax : Nat := 50000

/-- Source: DL 265/1999 [corpo] art. 25 (vigor 1900-01-01). A coima (escudos) is lawful iff the offence is committed and
the amount is within the frame. -/
def dl265_coimaLawful (falseDecl undueGrant : Bool) (amount : Nat) : Bool :=
  dl265_offence falseDecl undueGrant && decide (dl265_coimaMin ≤ amount) && decide (amount ≤ dl265_coimaMax)

theorem dl265_no_coima_without_undue_grant (a : Nat) : dl265_coimaLawful true false a = false := by
  simp [dl265_coimaLawful, dl265_offence]

/-! ## DL 122/2000 -/

/-- Source: DL 122/2000 [corpo] art. 6 n.os 1, 2, 3 (vigor 1900-01-01). Last year counted in the 70-year term of the
author's right: from the author's death (intellectual creator) or from first disclosure to the public (right
originally vested in other entities). `countStart` is the general copyright counting rule (n.º 3, outside the DB)
mapping the event year to the first year counted. -/
def dbCopyrightLastYear (countStart : Nat → Nat) (vestedInCreator : Bool)
    (deathYear firstDisclosureYear : Nat) : Nat :=
  countStart (if vestedInCreator then deathYear else firstDisclosureYear) + 70 - 1

/-- Acts listed in DL 122/2000 art. 11. -/
inductive DbAct | reproduce | disclose | communicate | makeAvailable | other
  deriving DecidableEq, Repr

/-- Source: DL 122/2000 [corpo] art. 11 (vigor 2023-07-04). Crime of unlawful reproduction, disclosure or communication:
no authorisation, one of the listed acts, direct or indirect commercial purpose, base protected under art. 4
n.º 1 and art. 12. Source: DL 122/2000 [corpo] art. 21 n.º 1 (vigor 1900-01-01). The crime does not share the
1998-01-01 retroactive start: only acts after the entry into force (`entry`) are covered. -/
def dbCrime (entry actDate : Date) (authorised : Bool) (a : DbAct) (commercial isProtected : Bool) : Bool :=
  !authorised && decide (a ≠ .other) && commercial && isProtected && decide (entry ≤ actDate)

/-- Penalty of DL 122/2000 art. 11. -/
inductive DbPenalty | prison (months : Nat) | fine

/-- Source: DL 122/2000 [corpo] art. 11 (vigor 2023-07-04). Prison up to 3 years or a fine. -/
def dbPenaltyLawful : DbPenalty → Bool
  | .prison m => decide (m ≤ 36)
  | .fine => true

/-- Source: DL 122/2000 [corpo] art. 16 n.os 1, 2 (vigor 1900-01-01). Last protected year of the manufacturer's right
(art. 12): 15 years from 1 January of the year after manufacture; if the base is made available to the public
before that term lapses, 15 years from 1 January of the year after the first making available. -/
def makerLastYear (madeYear : Nat) (publicYear : Option Nat) : Nat :=
  match publicYear with
  | some p => if madeYear ≤ p && p ≤ madeYear + 15 then p + 15 else madeYear + 15
  | none => madeYear + 15

theorem makerLastYear_ge (m : Nat) (p : Option Nat) : m + 15 ≤ makerLastYear m p := by
  unfold makerLastYear; split
  · rename_i p; split <;> simp_all <;> omega
  · omega

/-- A base made public in the last protected year is protected until 30 years after manufacture. -/
theorem public_release_extends_to_30 (m : Nat) : makerLastYear m (some (m + 15)) = m + 30 := by
  simp [makerLastYear]

theorem makerLastYear_le (m : Nat) (p : Option Nat) : makerLastYear m p ≤ m + 30 := by
  unfold makerLastYear; split
  · rename_i p; split <;> simp_all <;> omega
  · omega

/-- Source: DL 122/2000 [corpo] art. 21 n.º 1 (vigor 1900-01-01). Copyright protection of databases starts 1998-01-01. -/
def dbCopyrightStart : Date := ⟨1998, 1, 1⟩

/-- Source: DL 122/2000 [corpo] art. 21 n.º 2 (vigor 1900-01-01). The art. 6 term applies to bases created before
1998-01-01 provided it has not yet run out by then (`lastYear` = last year of the art. 6 term). -/
def preexistingCovered (createdBefore1998 : Bool) (lastYear : Nat) : Bool :=
  !createdBefore1998 || decide (1998 ≤ lastYear)

/-- Source: DL 122/2000 [corpo] art. 21 n.º 3 (vigor 1900-01-01). A base protected by copyright on 1998-01-01 keeps its
earlier term even without meeting art. 4 n.º 1: the term is the longer of the old one and the new one. -/
def keptTerm (protectedOn1998 meetsArt4 : Bool) (oldLastYear newLastYear : Nat) : Option Nat :=
  if protectedOn1998 then some (if meetsArt4 then max oldLastYear newLastYear else oldLastYear)
  else if meetsArt4 then some newLastYear else none

/-- Source: DL 122/2000 [corpo] art. 21 n.º 4 (vigor 1900-01-01). The manufacturer's protection also covers bases
completed in the 15 years before the entry into force (year `entryYear`, a parameter: the act has no
entry-into-force article in the DB), counted from 1 January of the year after completion. Returns the last
protected year, if covered. -/
def retroMakerLastYear (entryYear completedYear : Nat) : Option Nat :=
  if completedYear < entryYear && entryYear ≤ completedYear + 15 then some (completedYear + 15) else none

/-! ## DL 250/2003 -/

/-- Medical certificate classes. -/
inductive MedClass | c1 | c2 | c3
  deriving DecidableEq, Repr

/-- Kind of exam / certificate act. -/
inductive MedAct | initial | revalidation | renewal
  deriving DecidableEq, Repr

/-- Source: DL 250/2003 [decreto] art. 4 n.º 1 (vigor 1900-01-01). AMC certification by the INAC (through the AMS) for
at most three years, extendable by equal periods. Source: DL 250/2003 [decreto] art. 5 n.º 1 (vigor 1900-01-01).
AME certification for at most three years. Period in months. -/
def certPeriodLawful (months : Nat) : Bool := decide (0 < months) && decide (months ≤ 36)

/-- Source: DL 250/2003 [decreto] art. 4 n.º 4 a)-c) (vigor 1900-01-01). An AMC may perform every exam: class 1 initial,
class 1 revalidation/renewal (n.º 5 lets it delegate these to an AME), and all class 2 and 3 exams. -/
def amcMayExamine (_c : MedClass) (_a : MedAct) : Bool := true

/-- Source: DL 250/2003 [decreto] art. 4 n.º 4 d), e) (vigor 1900-01-01). An AMC issues initial class 2/3 certificates
and revalidates/renews class 1-3 certificates, by delegation of the AMS. -/
def amcMayIssue (amsDelegation : Bool) : MedClass → MedAct → Bool
  | .c1, .initial => false
  | _, _ => amsDelegation

/-- AME certification state. -/
structure Ame where
  certifiedFor : MedClass → Bool
  age : Nat
  examsLastYear : Nat

/-- Source: DL 250/2003 [decreto] art. 5 n.º 3 (vigor 1900-01-01). At least 10 exams in each year to keep the
certificate. Source: DL 250/2003 [decreto] art. 5 n.º 5 (vigor 1900-01-01). The certificate lapses at 70. -/
def ameCertKept (a : Ame) : Bool := decide (10 ≤ a.examsLastYear) && decide (a.age < 70)

/-- Source: DL 250/2003 [decreto] art. 5 n.º 6 a), b) (vigor 1900-01-01). AME exams: class 2/3 all kinds if certified for
the class; class 1 revalidation/renewal by delegation of an AMC and if certified for class 1. Source: DL 250/2003
[decreto] art. 4 n.º 5 (vigor 1900-01-01). The AMC may delegate class 1 revalidation/renewal exams only to an AME
certified for class 1. -/
def ameMayExamine (a : Ame) (amcDelegation : Bool) : MedClass → MedAct → Bool
  | .c1, .initial => false
  | .c1, _ => ameCertKept a && amcDelegation && a.certifiedFor .c1
  | c, _ => ameCertKept a && a.certifiedFor c

/-- Source: DL 250/2003 [decreto] art. 5 n.º 6 c), d) (vigor 1900-01-01). AME certificates: initial class 2/3 and
revalidation/renewal of class 1-3, by delegation of the AMS and if certified for the class. -/
def ameMayIssue (a : Ame) (amsDelegation : Bool) : MedClass → MedAct → Bool
  | .c1, .initial => false
  | c, _ => ameCertKept a && amsDelegation && a.certifiedFor c

/-- Neither an AMC nor an AME may issue an initial class 1 certificate. -/
theorem no_initial_class1 (a : Ame) (d e : Bool) :
    amcMayIssue d .c1 .initial = false ∧ ameMayIssue a e .c1 .initial = false := ⟨rfl, rfl⟩

theorem ame_none_at_70 (a : Ame) (h : 70 ≤ a.age) (d : Bool) (c : MedClass) (k : MedAct) :
    ameMayExamine a d c k = false := by
  have : ameCertKept a = false := by simp [ameCertKept]; omega
  cases c <;> cases k <;> simp [ameMayExamine, this]

/-- Source: DL 250/2003 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Complaint lodged with the INAC within five working days
of knowledge of the medical decision. -/
def complaintDeadline (holiday : Date → Bool) (knowledge : Date) : Date := addWorkingDays holiday knowledge 5

/-- Source: DL 250/2003 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Decision within 20 working days of notification to the
interested party of the deliberation of art. 7 n.º 1 (constitution of the medical board). -/
def complaintDecisionDeadline (holiday : Date → Bool) (notified : Date) : Date := addWorkingDays holiday notified 20

example : complaintDeadline (fun _ => false) ⟨2026, 12, 11⟩ = ⟨2026, 12, 18⟩ := by decide +kernel

/-- Source: DL 250/2003 [decreto] art. 12 n.os 1-4 (vigor 1900-01-01). Validity in months by class and age (from the date
of the exam): class 1 one year, six months above 40; class 2 five years under 30, two under 50, one under 65,
six months from 65; class 3 two years, one year above 40. -/
def validityMonths : MedClass → Nat → Nat
  | .c1, age => if age > 40 then 6 else 12
  | .c2, age => if age < 30 then 60 else if age < 50 then 24 else if age < 65 then 12 else 6
  | .c3, age => if age > 40 then 12 else 24

/-- Source: DL 250/2003 [decreto] art. 12 n.º 7 (vigor 1900-01-01). The AMS may reduce the validity for duly reasoned
medical reasons endangering aviation safety (`reducedTo`, applied only if shorter). -/
def effectiveValidity (c : MedClass) (age : Nat) (medicalReason : Bool) (reducedTo : Nat) : Nat :=
  if medicalReason then min reducedTo (validityMonths c age) else validityMonths c age

theorem validity_antitone_age (c : MedClass) (a b : Nat) (h : a ≤ b) :
    validityMonths c b ≤ validityMonths c a := by
  cases c <;> simp only [validityMonths] <;> split <;> split <;> (try split) <;> (try split) <;>
    (try split) <;> (try split) <;> omega

theorem validity_at_most_five_years (c : MedClass) (a : Nat) : validityMonths c a ≤ 60 := by
  cases c <;> simp only [validityMonths] <;> split <;> (try split) <;> (try split) <;> omega

/-- Class 2 under the inclusive reading of "até à idade de N anos" (age ≤ N). -/
def class2Inclusive (age : Nat) : List Nat :=
  (if age ≤ 30 then [60] else if age ≤ 50 then [24] else if age ≤ 65 then [12] else []) ++
    (if 65 ≤ age then [6] else [])

/-- Under the inclusive reading two periods apply at exactly 65 (al. c) and d) overlap). -/
theorem class2_inclusive_reading_overlaps_at_65 : class2Inclusive 65 = [12, 6] := by decide

/-- Source: DL 250/2003 [decreto] art. 12 n.º 5 (vigor 1900-01-01). Revalidation window: exam within the 45 days
before the expiry, booked at least 15 days before the expiry. -/
def inRevalidationWindow (expiry exam booked : Date) : Bool :=
  decide (expiry.toDays ≤ exam.toDays + 45) && decide (exam.toDays ≤ expiry.toDays) &&
    decide (booked.toDays + 15 ≤ expiry.toDays)

/-- Source: DL 250/2003 [decreto] art. 12 n.os 5, 6 (vigor 1900-01-01). Start of the new certificate (if fit):
revalidation runs from the old expiry; otherwise renewal runs from the exam date. -/
def newCertStart (expiry exam booked : Date) : Date :=
  if inRevalidationWindow expiry exam booked then expiry else exam

/-- Source: DL 250/2003 [decreto] art. 12 n.º 5 (vigor 1900-01-01). New expiry under the literal "por igual período"
reading (revalidation repeats the previous period) vs the age rule of n.os 2-4 (renewal uses the age table). -/
def newCertExpiry (c : MedClass) (age prevMonths : Nat) (expiry exam booked : Date) : Date :=
  if inRevalidationWindow expiry exam booked then addMonths expiry prevMonths
  else addMonths exam (validityMonths c age)

/-- An early exam inside the window loses no validity: the new certificate starts at the old expiry. -/
theorem revalidation_keeps_remaining (e x b : Date) (h : inRevalidationWindow e x b = true) :
    newCertStart e x b = e := by simp [newCertStart, h]

/-- Two readings differ: class 1 holder examined at 40 (12 months), revalidated at 41: "igual período" gives 12
months, the age rule of n.º 2 gives 6. -/
theorem revalidation_igual_vs_age_rule :
    validityMonths .c1 40 = 12 ∧ validityMonths .c1 41 = 6 := by decide

/-- Offences of DL 250/2003 art. 14 (n.º 1 a)-h) very serious, n.º 2 serious, n.º 3 light). -/
inductive Offence | n1a | n1bh | n2 | n3
  deriving DecidableEq, Repr

/-- Accessory sanctions of art. 15. -/
inductive Accessory | interdiction | suspension (maxMonths : Nat) | none
  deriving DecidableEq, Repr

/-- Source: DL 250/2003 [decreto] art. 15 n.os 1, 2 (vigor 2004-08-24). Accessory sanction available with the coima:
interdiction of the functions for art. 14 n.º 1 a); suspension up to two years for n.º 1 b)-h); suspension up to
one year for n.º 2; none for n.º 3. -/
def accessory : Offence → Accessory
  | .n1a => .interdiction
  | .n1bh => .suspension 24
  | .n2 => .suspension 12
  | .n3 => .none

/-- Source: DL 250/2003 [decreto] art. 16 (vigor 1900-01-01). Cautionary suspension, up to six months, on serious
indications of art. 14 n.º 1 b)-h) or n.º 2. Returns the maximum in months, if available. -/
def cautionaryMax (indications : Bool) : Offence → Option Nat
  | .n1bh => if indications then some 6 else none
  | .n2 => if indications then some 6 else none
  | _ => none

theorem no_cautionary_for_a (b : Bool) : cautionaryMax b .n1a = none := rfl

/-- The cautionary suspension never exceeds the final accessory suspension. -/
theorem cautionary_within_final (o : Offence) (m k : Nat) (h : cautionaryMax true o = some m)
    (hk : accessory o = .suspension k) : m ≤ k := by
  cases o <;> simp [cautionaryMax, accessory] at h hk <;> omega

/-- Source: DL 250/2003 [decreto] art. 23 (vigor 1900-01-01). Entry into force 60 days after publication (2003-10-11). -/
def dl250_entry : Date := (⟨2003, 10, 11⟩ : Date).addDays 60

theorem dl250_entry_val : dl250_entry = ⟨2003, 12, 10⟩ := by decide +kernel

/-! ## DL 383/2007 -/

/-- Categories of holders in DL 383/2007 art. 9. -/
inductive PassportGroup
  | art2n1_a_to_o   -- n.º 1
  | art2n1_p_q      -- n.º 2
  | art3n1_or_art4  -- n.º 4
  deriving DecidableEq, Repr

/-- Source: DL 383/2007 [decreto] art. 9 n.os 1, 2, 4 (vigor 2008-03-29). Expiry of a diplomatic passport: a)-o) for the
whole mandate; p), q) four years; art. 3 n.º 1 and art. 4 the probable duration of the mission, never more than four
years; in every case it lapses earlier on cessation or suspension of the functions (`cessation`).
Source: DL 383/2007 [decreto] art. 9 n.os 3, 5 (vigor 2008-03-29). Holders under art. 2 n.º 2 and art. 3 n.º 2 follow
the same terms while the grounds of the grant remain (`groundsHold`). -/
def passportExpiry (g : PassportGroup) (issue mandateEnd probableEnd : Date) (cessation : Option Date)
    (groundsHold : Bool := true) : Date :=
  let base := match g with
    | .art2n1_a_to_o => mandateEnd
    | .art2n1_p_q => addMonths issue 48
    | .art3n1_or_art4 => minDate probableEnd (addMonths issue 48)
  let base := if groundsHold then base else issue
  match cessation with
  | some c => minDate c base
  | none => base

theorem minDate_le_right (a b : Date) : minDate a b ≤ b := by
  unfold minDate; split
  · assumption
  · show b.key ≤ b.key; omega

theorem mission_passport_capped (i e p : Date) :
    passportExpiry .art3n1_or_art4 i e p none ≤ addMonths i 48 := by
  simp only [passportExpiry, if_true]
  exact minDate_le_right _ _

/-! ## DL 82/2009 -/

/-- Source: DL 82/2009 [corpo] art. 4 n.º 4 (vigor 2024-10-01). Regional health delegates and deputies: public health
doctors with the grade of consultor. Source: DL 82/2009 [corpo] art. 4 n.º 8 (vigor 2024-10-01). Coordinating and
local delegates: public health specialists or, transitionally while none is placed in the unit, specialists in
fields relevant to public health. -/
def delegateEligible (regional publicHealth consultor relevantSpecialist publicHealthPlacedInUnit : Bool) : Bool :=
  if regional then publicHealth && consultor
  else publicHealth || (relevantSpecialist && !publicHealthPlacedInUnit)

/-- Source: DL 82/2009 [corpo] art. 4 n.º 10 (vigor 2024-10-01). The ULS board promotes the renewal of the commission of
local health authorities 90 days before its term. -/
def renewalPromotionDate (termEnd : Date) : Date := subDays termEnd 90

/-- Source: DL 82/2009 [corpo] art. 4 n.º 11 (vigor 2024-10-01). Without renewal, caretaker functions may last at most
90 days from the cessation of the commission. -/
def caretakerAllowed (cessation t : Date) : Bool :=
  decide (cessation ≤ t) && decide (t ≤ cessation.addDays 90)

/-- Source: DL 82/2009 [corpo] art. 4 n.º 13 (vigor 2024-10-01). Out-of-area functions need a reasoned proposal, the
territory inside the same health region, and the agreement of the person. Source: DL 82/2009 [corpo] art. 4 n.º 14
(vigor 2024-10-01). Periods up to one year, renewable up to three years in total (months). -/
def outOfAreaLawful (proposal sameRegion agreement : Bool) (periods : List Nat) : Bool :=
  proposal && sameRegion && agreement && periods.all (fun p => decide (p ≤ 12)) &&
    decide (periods.foldl (· + ·) 0 ≤ 36)

/-- Source: DL 82/2009 [corpo] art. 4 n.º 16 (vigor 2024-10-01). Accumulation with out-of-area functions gives no
accumulation of pay: only the own pay is due. -/
def outOfAreaPay (ownPay _otherPay : Cents) : Cents := ownPay

theorem outOfArea_three_years_max : outOfAreaLawful true true true [12, 12, 12] = true ∧
    outOfAreaLawful true true true [12, 12, 12, 1] = false := by decide

/-- Source: DL 82/2009 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Doctors in effective exercise of health-authority
functions with the duty to report whenever called receive a supplement of 400 €. -/
def healthAuthoritySupplement (effectiveExercise onCallDuty : Bool) : Cents :=
  if effectiveExercise && onCallDuty then 40000 else 0

/-- Source: DL 82/2009 [corpo] art. 19 (vigor 1900-01-01). Entry into force 90 days after publication (2009-04-02). -/
def dl82_entry : Date := (⟨2009, 4, 2⟩ : Date).addDays 90

theorem dl82_entry_val : dl82_entry = ⟨2009, 7, 1⟩ := by decide +kernel

/-! ## DL 112/2009 -/

/-- Vehicle categories of the Regulamento de Matrícula. -/
inductive Vehicle | automobile | trailer | motorcycle | tricycle | moped | quadricycle | industrialMachine
  deriving DecidableEq, Repr

/-- Source: DL 112/2009 [decreto] art. 2 (vigor 1900-01-01). Regulamento art. 3 n.os 5, 6: the electronic registration
device is mandatory for automobiles and their trailers, motorcycles and tricycles allowed on motorways, extendable
by despacho to other categories; exceptions of art. 8 n.os 2 and 4 of the Regulamento. -/
def deviceMandatory (v : Vehicle) (motorwayAllowed extendedByDespacho art8Exception : Bool) : Bool :=
  !art8Exception &&
    (match v with
      | .automobile | .trailer | .motorcycle => true
      | .tricycle => motorwayAllowed || extendedByDespacho
      | _ => extendedByDespacho)

/-- Plate model for motorcycles over 50 cm³ and tricycles. -/
inductive PlateRule | modelVRequired | modelVOptional | notCovered
  deriving DecidableEq, Repr

/-- Source: DL 112/2009 [decreto] art. 2 (vigor 1900-01-01). Regulamento art. 5 n.os 6, 7: motorcycles over 50 cm³ and
tricycles registered from 2007-01-01 must use plastic plate model V; those registered before may switch to it. -/
def plateRule (v : Vehicle) (cc : Nat) (registered : Date) : PlateRule :=
  if (v = .motorcycle && decide (cc > 50)) || v = .tricycle then
    if (⟨2007, 1, 1⟩ : Date) ≤ registered then .modelVRequired else .modelVOptional
  else .notCovered

/-- Toll payment forms of art. 4-A n.º 1. -/
inductive TollPay | device | viaVerde | temporary | postPayment | cash
  deriving DecidableEq, Repr

/-- Source: DL 112/2009 [decreto] art. 4-A n.os 1, 4, 7 (vigor 2021-12-25). Allowed toll payments: on electronic-only
roads the registration device, Via Verde, temporary device or post-payment (not for foreign plates); cash only where
there is manual collection, at the moment of passage. -/
def tollPayAllowed (electronicOnly foreignPlate : Bool) : TollPay → Bool
  | .device | .viaVerde | .temporary => true
  | .postPayment => electronicOnly && !foreignPlate
  | .cash => !electronicOnly

/-- Source: DL 112/2009 [decreto] art. 4-A n.º 5 (vigor 2021-12-25). Without a valid payment the owner owes the toll,
the administrative costs and the coima. -/
def tollDebt (paidValidly : Bool) (toll adminCosts coima : Cents) : Cents :=
  if paidValidly then 0 else toll + adminCosts + coima

theorem foreign_no_postpay (e : Bool) : tollPayAllowed e true .postPayment = false := by
  cases e <;> rfl

/-- Source: DL 112/2009 [decreto] art. 5 (vigor 1900-01-01). The portarias of Regulamento art. 17 n.os 2, 8 and art. 20
are issued within 60 days of the entry into force (day after publication 2009-05-18; art. 11, read in the DB). -/
def dl112_portariaDeadline : Date := ((⟨2009, 5, 18⟩ : Date).addDays 1).addDays 60

theorem dl112_portariaDeadline_val : dl112_portariaDeadline = ⟨2009, 7, 18⟩ := by decide +kernel

/-! ## DL 118/2011 -/

/-- Source: DL 118/2011 [decreto] art. 8 n.º 7 (vigor 2022-01-01). Coimas in proceedings reported by the GNR: 50 % to
the AT, 50 % to the GNR fiscal action unit (whose reporting-officer share is set by despacho). Exact, in 10⁻⁵ cent. -/
def gnrCoimaSplit (amount : Cents) : Int × Int := (scaled amount 50000, scaled amount 50000)

theorem gnrCoimaSplit_total (a : Cents) : (gnrCoimaSplit a).1 + (gnrCoimaSplit a).2 = a * 100000 := by
  simp [gnrCoimaSplit, scaled]; omega

/-- Management posts named in DL 118/2011 art. 10. -/
inductive AtPost
  | directorGeneral | subdirectorGeneral
  | directorCEF | directorUGC | directorUTAX | directorFinancesLisbonPorto
  | directorServices | deputyUGC | deputyUTAX | directorFinances | directorCustoms
  | deputyDirectorFinances | deputyDirectorCustoms
  deriving DecidableEq, Repr

/-- Management grade: superior 1st/2nd, intermediate 1st/2nd. -/
inductive Grade | sup1 | sup2 | int1 | int2
  deriving DecidableEq, Repr

/-- Source: DL 118/2011 [decreto] art. 3 n.os 1, 2 (vigor 1900-01-01). Director-general superior 1st grade, subdirectors
superior 2nd grade, directors of finance and customs intermediate 1st grade.
Source: DL 118/2011 [decreto] art. 10 n.os 2-4 (vigor 2024-02-03). Grades of the other posts; deputy directors of
finance and customs are intermediate 1st or 2nd grade by despacho of the director-general. -/
def allowedGrades : AtPost → List Grade
  | .directorGeneral => [.sup1]
  | .subdirectorGeneral => [.sup2]
  | .directorCEF | .directorUGC | .directorUTAX | .directorFinancesLisbonPorto => [.sup2]
  | .directorServices | .deputyUGC | .deputyUTAX | .directorFinances | .directorCustoms => [.int1]
  | .deputyDirectorFinances | .deputyDirectorCustoms => [.int1, .int2]

/-- Consultant levels of art. 13-B. -/
inductive ConsultantLevel | first | second | third
  deriving DecidableEq, Repr

/-- Source: DL 118/2011 [decreto] art. 13-B n.º 1 (vigor 2024-02-03). Up to five 1st-level, five 2nd-level and two
3rd-level consultants. -/
def consultantCap : ConsultantLevel → Nat
  | .first => 5 | .second => 5 | .third => 2

/-- Source: DL 118/2011 [decreto] art. 13-B n.º 2 (vigor 2024-02-03). Pay level of the single pay scale: 57, 45, 27. -/
def consultantPayLevel : ConsultantLevel → Nat
  | .first => 57 | .second => 45 | .third => 27

/-- Source: DL 118/2011 [decreto] art. 13-B n.º 1 (vigor 2024-02-03). A designation is lawful if the commission lasts at
most three years (renewable by equal periods) and the level's cap is not exceeded. -/
def consultantDesignationLawful (l : ConsultantLevel) (current months : Nat) : Bool :=
  decide (months ≤ 36) && decide (current < consultantCap l)

/-- Source: DL 118/2011 [decreto] art. 13-B n.º 6 (vigor 2024-02-03). For three years after leaving, no work for private
entities advising on tax-advantage mechanisms covered by Lei 26/2020. -/
def consultantBarred (leftOn t : Date) (taxSchemeAdviser : Bool) : Bool :=
  taxSchemeAdviser && decide (t < addMonths leftOn 36)

theorem consultant_total_cap :
    consultantCap .first + consultantCap .second + consultantCap .third = 12 := rfl

/-! ## DL 130/2019 -/

/-- Source: DL 130/2019 [decreto] art. 3 n.º 1 (vigor 2022-07-09). Entities that had made the prior communication under
DL 193/95 art. 8 file the declaration of its n.º 6 within 90 days of the entry into force (day after publication
2019-08-30; art. 5, read in the DB), on pain of lapse of the registration and removal from the list. -/
def dl130_declarationDeadline : Date := ((⟨2019, 8, 30⟩ : Date).addDays 1).addDays 90

/-- Source: DL 130/2019 [decreto] art. 3 n.º 1 (vigor 2022-07-09). Registration lapses if no declaration was filed by
the deadline. -/
def dl130_registrationLapses (priorCommunication : Bool) (filed : Option Date) : Bool :=
  priorCommunication && match filed with
    | some d => decide (dl130_declarationDeadline < d)
    | none => true

/-- Source: DL 130/2019 [decreto] art. 3 n.º 2 (vigor 2022-07-09). For DL 80/2015 art. 199 the periods of DL 193/95
art. 15-A n.º 5 do not apply. -/
def art15AN5PeriodsApply (forArt199DL80_2015 : Bool) : Bool := !forArt199DL80_2015

theorem dl130_declarationDeadline_val : dl130_declarationDeadline = ⟨2019, 11, 29⟩ := by decide +kernel

end Law.Acts.Varios.P1857
