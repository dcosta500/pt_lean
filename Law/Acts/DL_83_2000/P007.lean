import Law.Common
import Law.Prazos.Counting

/-!
# DL 83/2000 — Portuguese passports (regime of the passaporte comum, especial, para estrangeiros, temporário),
batch 007

## Articles formalized (all, [decreto])
12 (claims: new passport, free if claimed within 30 days, or 6 months for a manufacturing defect),
22 (INCM issues; delivery within 6 working days of the proof of approval; urgency fees),
23 (minors leaving the territory: written parental authorisation, validity ≤ 1 year, default 6 months),
24 (common passport valid 5 years; renewal window 6 months, or 1 year in exceptional cases; surrender of the old one),
28 (cancellation on loss of nationality; communication by day 8 of the following month),
34 (special passport: fixed validity ≤ 4 years, lapses on loss of office),
38 (passport for foreigners ≤ 2 years; return right mention), 38-A (temporary passport ≤ 1 year),
38-C (documents to instruct a temporary-passport request), 45 (coima 250 € – 750 €, accessory seizure),
48 (competence; 40 / 30 / 30 split of coima proceeds), 50 (transitional: minors in family passports until 16),
52 (entry into force 120 days after publication).

## Modelling choices and readings
* Dates use `Law.Date`; months / years are counted with `Law.Prazos.addMonths` (corresponding day, or the last
  day of the month). Day periods are counted in calendar days, start day excluded; the transfer of an end falling
  on a closed day (CC / CPA counting rules) is not modelled.
* Art. 12 n.º 2: the 30-day period applies to every ground; the 6-month period only to "defeito de fabrico".
  The waiver also presupposes that the claim was granted (n.º 1).
* Art. 22 n.º 2: "dias úteis" are counted with a calendar `Law.Prazos.Cal` (input) via `Law.Prazos.addC`.
* Art. 23 n.º 3: the text does not say what happens if the document states a validity over one year. Main reading
  (`authExpiryCapped`): capped at one year; alternative (`authExpiryStrict`): such an authorisation is void.
  `auth_readings_differ` gives the only cases where they part. Validity stated in months (input).
* Art. 24 n.º 4: the renewal window is measured from the issue date (54 or 48 months after it), i.e. 6 / 12 months
  before the 5-year expiry; "casos excepcionais devidamente fundamentados" is a Bool input.
* Art. 34: the validity fixed by the competent entity is an input in months; it is capped at 48.
* Art. 50 n.º 2: the 16th birthday is the same day and month 16 years later (29 February not normalised).
* Judgment inputs: urgency, exceptional case, visas justifying retention, "uso indevido".

## Notes (not findings)
* Art. 22 n.º 4 refers to "prazo mais curto do que o previsto no n.º 1", but n.º 1 sets no period (it assigns
  competence to the INCM); the only period is in n.º 2. Read as a slip for n.º 2 (`urgencyFeeDue`).
* Art. 48 n.º 3: the shares add up to 100 % (`split_total`); every coima in whole euros splits into whole cents
  (`split_whole_cents`).
* Maximum validities are nested: temporary (12 months) ≤ foreigners (24) ≤ special (48) ≤ common (60)
  (`max_validities_nested`).

## Findings
None.

## Left out
Art. 22 n.º 1 and art. 48 n.ºs 1–2 (competence only); art. 28 n.º 3 (communication channel); art. 38 n.º 2
(return right is a mention, recorded as a field only); art. 38-A n.º 4 (subsidiary application, no rule of its own).
-/

namespace Law.Acts.DL_83_2000.P007

open Law
open Law.Prazos (addMonths)

theorem dim_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth; split <;> (try split) <;> omega

/-- Adding more months never gives an earlier date. -/
theorem addMonths_key_mono (i : Date) {k k' : Nat} (h : k ≤ k') :
    (addMonths i k).key ≤ (addMonths i k').key := by
  rcases Nat.eq_or_lt_of_le h with rfl | hlt
  · exact Nat.le_refl _
  · simp only [addMonths, Date.key]
    have h1 := Nat.min_le_right i.d (Date.daysInMonth (i.y + (i.m - 1 + k) / 12) ((i.m - 1 + k) % 12 + 1))
    have h2 := dim_le_31 (i.y + (i.m - 1 + k) / 12) ((i.m - 1 + k) % 12 + 1)
    omega

/-! ## Art. 12 — claims -/

inductive ClaimGround where
  | serviceError        -- "erro dos serviços emitentes"
  | manufacturingDefect -- "defeito de fabrico"
  | other
  deriving DecidableEq, Repr

/-- Source: DL 83/2000 [decreto] art. 12 n.º 1 (vigor 2006-07-31). A granted claim based on a service error or a
manufacturing defect entails the issue of a new passport. -/
def newPassportIssued (granted : Bool) (g : ClaimGround) : Bool :=
  granted && (g == .serviceError || g == .manufacturingDefect)

/-- Source: DL 83/2000 [decreto] art. 12 n.º 2 (vigor 2006-07-31). The reissue is free if the claim is lodged
within 30 days of delivery, or within six months of delivery for a manufacturing defect. -/
def reissueFree (granted : Bool) (g : ClaimGround) (delivered claimed : Date) : Bool :=
  newPassportIssued granted g &&
    (decide (claimed ≤ delivered.addDays 30) ||
      (g == .manufacturingDefect && decide (claimed ≤ addMonths delivered 6)))

/-- A defect claim is free in every case where a service-error claim on the same dates would be free. -/
theorem defect_free_of_error_free (d c : Date) :
    reissueFree true .serviceError d c = true → reissueFree true .manufacturingDefect d c = true := by
  simp [reissueFree, newPassportIssued]
  intro h; exact Or.inl h

/-- The six-month window is strictly wider: a defect claim on day 31 is free, a service-error claim is not. -/
example : reissueFree true .manufacturingDefect ⟨2024, 1, 10⟩ ⟨2024, 2, 10⟩ = true ∧
    reissueFree true .serviceError ⟨2024, 1, 10⟩ ⟨2024, 2, 10⟩ = false := by decide

/-! ## Art. 22 — delivery period -/

/-- Source: DL 83/2000 [decreto] art. 22 n.º 2 (vigor 2006-07-31). Last day (day number) for delivery of the
electronic passport: six working days counted from the issue of the proof of approval. -/
def deliveryDeadline (C : Law.Prazos.Cal) (proof : Date) : Nat :=
  Law.Prazos.addC C.biz proof.toDays 6

/-- Source: DL 83/2000 [decreto] art. 22 n.ºs 3–4 (vigor 2006-07-31). Urgency fees are charged only when the
applicant requested urgency and the entity ensures a period shorter than the legal one (n.º 4 says "n.º 1"; read
as n.º 2, see header). -/
def urgencyFeeDue (C : Law.Prazos.Cal) (proof : Date) (requested : Bool) (deliveredDay : Nat) : Bool :=
  requested && decide (deliveredDay < deliveryDeadline C proof)

/-- Six working days are never fewer than six calendar days. -/
theorem deliveryDeadline_ge (C : Law.Prazos.Cal) (p : Date) : p.toDays + 6 ≤ deliveryDeadline C p :=
  Law.Prazos.addC_ge _ _ _

/-- No urgency fee without a request, however fast the delivery. -/
theorem no_fee_without_request (C : Law.Prazos.Cal) (p : Date) (d : Nat) : urgencyFeeDue C p false d = false := rfl

/-! ## Art. 23 — minors leaving the territory -/

structure Authorisation where
  issued : Date
  written : Bool
  dated : Bool
  certifiedSignature : Bool   -- signature of the holder of parental authority "legalmente certificada"
  statedMonths : Option Nat   -- validity mentioned in the document, if any
  deriving Repr

/-- Source: DL 83/2000 [decreto] art. 23 n.ºs 3–4 (vigor 2018-03-15). Expiry, main reading: stated validity capped
at one year; six months if none is stated. -/
def authExpiryCapped (a : Authorisation) : Date :=
  match a.statedMonths with
  | none => addMonths a.issued 6
  | some k => addMonths a.issued (min k 12)

/-- Source: DL 83/2000 [decreto] art. 23 n.ºs 3–4 (vigor 2018-03-15). Expiry, alternative reading: a stated
validity over one year makes the document non-compliant (no expiry). -/
def authExpiryStrict (a : Authorisation) : Option Date :=
  match a.statedMonths with
  | none => some (addMonths a.issued 6)
  | some k => if k ≤ 12 then some (addMonths a.issued k) else none

/-- Source: DL 83/2000 [decreto] art. 23 n.ºs 1–4 (vigor 2018-03-15). A minor may leave the national territory
iff accompanied by a holder of parental authority, or carrying a written, dated authorisation with certified
signature that is in force on the day (usable any number of times, main reading for the cap). -/
def minorMayLeave (accompaniedByParent : Bool) (auth : Option Authorisation) (day : Date) : Bool :=
  accompaniedByParent ||
    match auth with
    | none => false
    | some a => a.written && a.dated && a.certifiedSignature &&
        decide (a.issued ≤ day) && decide (day ≤ authExpiryCapped a)

/-- The two readings of the one-year cap agree except when the document states more than 12 months. -/
theorem auth_readings_differ (a : Authorisation) :
    authExpiryStrict a ≠ some (authExpiryCapped a) ↔ ∃ k, a.statedMonths = some k ∧ 12 < k := by
  rcases a with ⟨i, w, d, c, s⟩
  cases s with
  | none => simp [authExpiryStrict, authExpiryCapped]
  | some k =>
    by_cases h : k ≤ 12
    · simp [authExpiryStrict, authExpiryCapped, h, Nat.min_eq_left h]
    · simp [authExpiryStrict, authExpiryCapped, h]; omega

/-- Without a stated period the authorisation lasts six months — inside the one-year ceiling. -/
theorem default_within_cap (a : Authorisation) (h : a.statedMonths = none) :
    authExpiryCapped a = addMonths a.issued 6 := by simp [authExpiryCapped, h]

/-! ## Art. 24 — common passport -/

/-- Source: DL 83/2000 [decreto] art. 24 n.º 1 (vigor 2018-03-15). The common passport is valid for five years. -/
def commonMaxMonths : Nat := 60

def commonExpiry (issued : Date) : Date := addMonths issued commonMaxMonths

inductive RenewalReason where
  | expiry          -- "decurso do prazo de validade"
  | outdatedData    -- "desactualização dos elementos de identificação"
  | art25Situation  -- situations of art. 25
  deriving DecidableEq, Repr

/-- Source: DL 83/2000 [decreto] art. 24 n.ºs 3–4 (vigor 2018-03-15). A new common passport may be requested
for outdated data or art. 25 situations at any time; for expiry only in the six months before expiry, or in the
year before it in duly reasoned exceptional cases. -/
def renewalAdmissible (issued request : Date) (r : RenewalReason) (exceptional : Bool) : Bool :=
  match r with
  | .expiry =>
      let start := addMonths issued (commonMaxMonths - (if exceptional then 12 else 6))
      decide (start ≤ request)
  | _ => true

/-- Source: DL 83/2000 [decreto] art. 24 n.º 5 (vigor 2018-03-15). The old passport is surrendered unless it
bears visas whose duration justifies keeping it. -/
def mustSurrenderOld (visasJustifyRetention : Bool) : Bool := !visasJustifyRetention

/-- The exceptional window always contains the ordinary one. -/
theorem renewal_exceptional_wider (i q : Date) :
    renewalAdmissible i q .expiry false = true → renewalAdmissible i q .expiry true = true := by
  simp only [renewalAdmissible, commonMaxMonths, decide_eq_true_eq]
  intro h
  show (addMonths i 48).key ≤ q.key
  exact Nat.le_trans (addMonths_key_mono i (by decide : 48 ≤ 54)) h

/-! ## Art. 28 — cancellation -/

/-- Source: DL 83/2000 [decreto] art. 28 n.ºs 1–2 (vigor 2023-10-29). Loss of nationality cancels the common
passport; the Conservatória dos Registos Centrais communicates it to the SIPEP by day 8 of the month following
the registration. -/
def lossCommunicationDeadline (registration : Date) : Date :=
  if registration.m = 12 then ⟨registration.y + 1, 1, 8⟩ else ⟨registration.y, registration.m + 1, 8⟩

/-- Source: DL 83/2000 [decreto] art. 28 n.º 1 (vigor 2023-10-29). Loss of Portuguese nationality cancels the
common passport. -/
def commonCancelled (lostNationality : Bool) : Bool := lostNationality

/-- The deadline always falls after the registration day (for valid dates). -/
theorem loss_deadline_after (t : Date) (hv : t.valid = true) : t < lossCommunicationDeadline t := by
  unfold Date.valid at hv
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hv
  show t.key < (lossCommunicationDeadline t).key
  unfold lossCommunicationDeadline
  have := dim_le_31 t.y t.m
  split <;> simp only [Date.key] <;> omega

/-! ## Arts. 34, 38, 38-A — other passports -/

/-- Source: DL 83/2000 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Maximum validity of the special passport. -/
def specialMaxMonths : Nat := 48

/-- Source: DL 83/2000 [decreto] art. 34 n.ºs 1–2 (vigor 1900-01-01). The special passport is valid for the
period fixed by the competent entity (never over four years) and lapses as soon as the holder loses the office or
the mission / situation ends. -/
def specialValid (issued : Date) (fixedMonths : Nat) (cessation : Option Date) (day : Date) : Bool :=
  decide (issued ≤ day) && decide (day ≤ addMonths issued (min fixedMonths specialMaxMonths)) &&
    match cessation with
    | none => true
    | some c => decide (day < c)

/-- Source: DL 83/2000 [decreto] art. 34 n.º 3 (vigor 1900-01-01). Once lapsed, the requesting service must
seize and return it. -/
def specialMustBeSeized (issued : Date) (fixedMonths : Nat) (cessation : Option Date) (day : Date) : Bool :=
  decide (issued ≤ day) && !specialValid issued fixedMonths cessation day

/-- Source: DL 83/2000 [decreto] art. 38 n.º 1 (vigor 1900-01-01). Maximum validity of the passport for
foreigners: two years. -/
def foreignersMaxMonths : Nat := 24

/-- Source: DL 83/2000 [decreto] art. 38-A n.ºs 2–3 (vigor 2015-04-21). Maximum validity of the temporary
passport: one year (to be replaced by a common passport as soon as possible). -/
def temporaryMaxMonths : Nat := 12

/-- Generic check that a fixed validity respects a ceiling. -/
def validityOk (maxMonths fixedMonths : Nat) : Bool := decide (fixedMonths ≤ maxMonths)

/-- A special passport is never valid beyond four years from issue, whatever term is fixed. -/
theorem special_never_beyond_4y (i : Date) (k : Nat) (c : Option Date) (d : Date)
    (h : specialValid i k c d = true) : d ≤ addMonths i 48 := by
  simp only [specialValid, specialMaxMonths, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨_, h2⟩, _⟩ := h
  show d.key ≤ (addMonths i 48).key
  have := addMonths_key_mono i (Nat.min_le_right k 48)
  exact Nat.le_trans h2 this

/-- Maximum validities are nested: temporary ≤ foreigners ≤ special ≤ common. -/
theorem max_validities_nested :
    temporaryMaxMonths < foreignersMaxMonths ∧ foreignersMaxMonths < specialMaxMonths ∧
    specialMaxMonths < commonMaxMonths := by decide

/-! ## Art. 38-C — temporary passport request -/

structure TempRequest where
  photos : Nat                 -- identical colour passport photos, under one year old
  formFilled : Bool
  forMinorOrIncapable : Bool
  parentalOrGuardianProof : Bool
  groundsImputableToApplicant : Bool
  urgencyJustification : Bool
  deriving Repr

/-- Source: DL 83/2000 [decreto] art. 38-C a)–d) (vigor 2006-07-31). A temporary-passport request is complete
iff it carries two photos, the filled-in form, proof of parental authority / guardianship for a minor or
incapable person, and a document justifying urgency when the grounds are imputable to the applicant. -/
def tempRequestComplete (r : TempRequest) : Bool :=
  r.photos == 2 && r.formFilled &&
    (!r.forMinorOrIncapable || r.parentalOrGuardianProof) &&
    (!r.groundsImputableToApplicant || r.urgencyJustification)

/-! ## Arts. 45, 48 — coimas -/

inductive Misuse where
  | replacedPassport | secondPassport | specialPassport
  deriving DecidableEq, Repr

/-- Source: DL 83/2000 [decreto] art. 45 n.º 1 (vigor 2006-07-31). Coima frame (cents) for misuse of a replaced,
second or special passport: 250 € to 750 €. -/
def coimaMin : Cents := 25000
/-- Source: DL 83/2000 [decreto] art. 45 n.º 1 (vigor 2006-07-31). Upper bound of the coima frame. -/
def coimaMax : Cents := 75000

/-- Source: DL 83/2000 [decreto] art. 45 n.ºs 1–2 (vigor 2006-07-31). A coima `x` is lawful for any of the three
misuses iff within the frame; seizure of the passport may be added as accessory sanction. -/
def coimaLawful (_m : Misuse) (x : Cents) : Bool := decide (coimaMin ≤ x ∧ x ≤ coimaMax)

/-- Source: DL 83/2000 [decreto] art. 45 n.º 2 (vigor 2006-07-31). Seizure is available in every such case. -/
def seizureAvailable (_m : Misuse) : Bool := true

/-- Source: DL 83/2000 [decreto] art. 48 n.º 3 (vigor 2006-07-31). Shares of coima proceeds (milli-percent):
State 40 %, granting entity 30 %, manager of the electronic-passport information system 30 %. -/
def shareState : Rate := 40000
def shareGranting : Rate := 30000
def shareSystem : Rate := 30000

theorem split_total : shareState + shareGranting + shareSystem = 100000 := by decide

/-- Every coima in whole euros splits exactly into whole cents. -/
theorem split_whole_cents (e : Int) :
    (scaled (100 * e) shareState) % 100000 = 0 ∧ (scaled (100 * e) shareGranting) % 100000 = 0 ∧
    (scaled (100 * e) shareSystem) % 100000 = 0 := by
  simp only [scaled, shareState, shareGranting, shareSystem]; omega

/-! ## Arts. 50, 52 — transitional and entry into force -/

/-- Source: DL 83/2000 [decreto] art. 50 n.º 2 (vigor 1900-01-01). Inclusion of a minor in a pre-existing family
common passport lapses when the minor turns 16, without prejudice to the lapse of the passport itself. -/
def minorInclusionValid (passportValid : Bool) (birth day : Date) : Bool :=
  passportValid && decide (day < ⟨birth.y + 16, birth.m, birth.d⟩)

/-- Source: DL 83/2000 [decreto] art. 50 n.º 1 (vigor 1900-01-01). Passports issued before entry into force keep
their validity; replacement may be requested against surrender. -/
def oldPassportValid (issued entry : Date) (validUntil day : Date) : Bool :=
  decide (issued < entry) && decide (day ≤ validUntil)

/-- Source: DL 83/2000 [decreto] art. 52 (vigor 1900-01-01). Entry into force 120 days after publication
(DR n.º 109/2000, Série I-A, 2000-05-11). -/
def publication : Date := ⟨2000, 5, 11⟩
def entryIntoForce : Date := publication.addDays 120

theorem entryIntoForce_date : entryIntoForce = ⟨2000, 9, 8⟩ := by decide +kernel

end Law.Acts.DL_83_2000.P007
