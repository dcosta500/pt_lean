import Law.Common

/-!
# DLR 9/1999/A (Azores): cetacean watching, articles 5 to 32 (batch 007)

## Articles formalized
* 5: eligibility for a tourist-operation licence (n.º 3 a)–f), all cumulative).
* 7: licence validity (5-year initial term, yearly automatic renewal, counting from 1 April), immediate lapse,
  grounds for cassation (1-year notice for ground a)), pro-rata refund of fees on cassation under a).
* 11: operators' duties with a deadline or a number (annual statistics by 31 December, scientific observers on
  15 days' notice, at most three a year) and the full list mapped to the coima frames of art. 26.
* 12: suspension of the operation; no indemnity only if notified at least one year in advance.
* 13: audiovisual-recording authorisation: 30-day advance request, DRT opinion (binding when negative, tacitly
  favourable after 15 days), conditions; refusal grounds are judgment inputs.
* 21: swimming rules (no swimming with whales, at most 2 swimmers, 3 release attempts, 50 m radius, 15 minutes,
  second crew member, engine out of gear, recovery distance above 50 m).
* 26: the four coima frames (natural / legal person), negligence and attempt punishable, accessory sanctions.
* 28: competence to instruct and to decide (2 500 € threshold).
* 29: allocation of coima revenue (60 % Region / 40 % maritime authority).
* 32: transitional regime (30-day request deadline, one-year deadline for the technical staff).

## Modelling choices and readings
* Money in cents (`Cents`). Revenue shares are kept exact via `Law.scaled` (units of 10⁻⁵ cent).
* Art. 7: licence terms are counted in whole years from 1 April of a start year (n.º 2); the statute does not say
  which 1 April (before or after issue), so the start year is an input. The refund of n.º 4 («em função do período
  decorrido desde a emissão até à cassação») is read as the unexpired fraction of the fee, in months, floored to
  the cent (rounding is a modelling choice).
* Art. 12: «não sendo devida qualquer indemnização ... desde que notificados com a antecedência mínima de um ano»
  is read as: indemnity is excluded only when the notice is at least one year; otherwise the article is silent and
  we return `true` for "indemnity not excluded".
* Art. 13: «no mínimo com 30 dias de antecedência» is met when the request date plus 30 days is on or before the
  start of the operation. The DRT opinion is a three-valued input (favourable / negative / none); silence for 15
  days counts as favourable.
* Art. 28 n.º 2: a coima of exactly 2 500 € is decided by the regional director («superior a»).
* Art. 32: the act entered into force on the day after publication (art. 33; DR of 1999-03-22), i.e. 1999-03-23.

## Findings
* `negligent_n1_natural_frame_empty`, `other_frames_nonempty_when_halved`: depends on the reading.
  Art. 26 n.º 1 has the frame 2 500 €–3 740 € for natural persons, and n.º 5 says «A negligência e a
  tentativa são puníveis», without a separate maximum for negligence. Under RGCO (DL 433/82) art. 17
  n.º 4, negligence «só pode ser sancionado até metade daquele montante».
  - If art. 17 n.º 4 applies to this regional frame and halves only the maximum, the negligent
    maximum is 1 870 €, below the 2 500 € minimum: no coima satisfies both bounds. Every other frame
    of art. 26 stays non-empty when halved.
  - If the reduction also lowered the minimum, or if the special minimum of art. 26 n.º 1 prevailed,
    the frame would not be empty. No defect. No theorem encodes this reading.

## Notes
* Art. 32 n.º 2 refers to «o disposto no n.º 2 do artigo 5.º, salvo a respectiva alínea f)»; n.º 2 of art. 5 is
  revoked and the licensing conditions a)–f) are now in n.º 3 (f = technical staff of art. 10). Likewise n.º 3
  cites «alínea b) do artigo 10.º», now art. 10 n.º 1 b). Renumbering slips in a spent transitional rule (deadlines
  1999-04-22 and 2000-03-23); we model the intended reference to art. 5 n.º 3.
* Art. 21 n.º 1 (no swimming with whales) is caught both by art. 26 n.º 1 d) (explicitly) and by n.º 2 g) («normas
  de natação junto aos golfinhos definidas no artigo 21.º»); the special mention in n.º 1 d) and the words "junto
  aos golfinhos" resolve it in favour of n.º 1. Not a finding.
* Art. 7: n.º 1 makes renewal depend on a minimum activity fixed by portaria of the Secretário Regional da
  Economia, n.º 3 b) cassation on a minimum fixed by joint portaria (tourism + environment). Two instruments for
  what is presumably one level; both are delegated, so the minimum is an input here.
* Art. 7 n.º 3: non-payment of the fee both makes the licence lapse (requirement 5 n.º 3 e) ceases) and is a
  ground for cassation (c)); the overlap changes nothing in outcome.

## Left out
* Not modelled: the content of portarias (minimum activity, caução of art. 13 n.º 5, signalling of
  art. 21 n.º 3), art. 11 n.º 2 (confidentiality) and the information content of art. 13 n.º 1 a)–h)
  beyond a completeness flag.
-/

namespace Law.Acts.DLR_9_1999_A.P007

open Law

/-! ## Art. 5 — licensing -/

/-- Applicant facts relevant to art. 5 n.º 3. -/
structure Applicant where
  seatInEU : Bool              -- a)
  fiscalCompliant : Bool       -- b) declared activity and complies with tax law
  socialSecurityOk : Bool      -- c)
  maritimeLicensedOrPending : Bool  -- d)
  feePaidInTime : Bool         -- e) within the period set by the DRT
  hasTechnicalStaff : Bool     -- f) art. 10
  deriving Repr

/-- Source: DLR 9/1999/A [decreto] art. 5 n.º 3 (vigor 2003-03-27). A licence is granted iff all of a)–f) hold
(licensing by the DRT after hearing the DRA, n.º 1). -/
def licenceGranted (a : Applicant) : Bool :=
  a.seatInEU && a.fiscalCompliant && a.socialSecurityOk && a.maritimeLicensedOrPending &&
  a.feePaidInTime && a.hasTechnicalStaff

/-- Requirements a)–e) without f): the set art. 32 n.º 2 demands at once from pre-existing operators. -/
def requirementsExceptStaff (a : Applicant) : Bool :=
  a.seatInEU && a.fiscalCompliant && a.socialSecurityOk && a.maritimeLicensedOrPending && a.feePaidInTime

theorem licence_iff (a : Applicant) :
    licenceGranted a = (requirementsExceptStaff a && a.hasTechnicalStaff) := by
  cases a; simp [licenceGranted, requirementsExceptStaff, Bool.and_assoc]

/-! ## Art. 7 — validity, lapse, cassation, refund -/

/-- Source: DLR 9/1999/A [decreto] art. 7 n.º 1 (vigor 2004-03-23). Initial validity: five years. -/
def initialTermYears : Nat := 5

/-- Source: DLR 9/1999/A [decreto] art. 7 n.ºs 1-2 (vigor 2004-03-23). End of validity (1 April of the year
returned) after `renewals` automatic yearly renewals, the count starting on 1 April of `startYear`. -/
def validUntil (startYear renewals : Nat) : Date := ⟨startYear + initialTermYears + renewals, 4, 1⟩

/-- Source: DLR 9/1999/A [decreto] art. 7 n.º 1 (vigor 2004-03-23). Automatic yearly renewal unless the rules of
the decree were breached or the minimum activity (fixed by portaria) was not reached. -/
def renews (breach minActivityMet : Bool) : Bool := !breach && minActivityMet

/-- Cassation grounds of art. 7 n.º 3. -/
inductive CassationGround
  | riskNotified (noticeDays : Nat)  -- a) risk to cetaceans / product, notified in advance
  | belowMinActivity                  -- b)
  | feesUnpaid                        -- c)
  | violation                         -- d)
  deriving Repr

/-- Source: DLR 9/1999/A [decreto] art. 7 n.º 3 (vigor 2004-03-23). Immediate lapse when any requirement of
art. 5 n.º 3 a)–f) or of art. 9 ceases to hold. -/
def lapses (stillMeetsArt5 : Bool) (meetsArt9 : Bool) : Bool := !(stillMeetsArt5 && meetsArt9)

/-- Source: DLR 9/1999/A [decreto] art. 7 n.º 3 a)-d) (vigor 2004-03-23). Whether the DRT must cassate before the
term, without indemnity; ground a) requires notice of at least one year (365 days, modelling choice). -/
def mustCassate : CassationGround → Bool
  | .riskNotified d => decide (365 ≤ d)
  | .belowMinActivity => true
  | .feesUnpaid => true
  | .violation => true

/-- Source: DLR 9/1999/A [decreto] art. 7 n.º 4 (vigor 2004-03-23). Refund on cassation under n.º 3 a): the fee
in proportion to the unexpired part of the period (months), floored to the cent; nothing for other grounds. -/
def refund (g : CassationGround) (fee : Cents) (totalMonths elapsedMonths : Nat) : Cents :=
  match g with
  | .riskNotified _ =>
      if totalMonths = 0 then 0
      else fee * ((totalMonths - elapsedMonths : Nat) : Int) / (totalMonths : Int)
  | _ => 0

theorem refund_le_fee (d : Nat) (fee : Cents) (t e : Nat) (hf : 0 ≤ fee) :
    refund (.riskNotified d) fee t e ≤ fee := by
  simp only [refund]
  by_cases h0 : t = 0
  · simp [h0]; exact hf
  · simp only [h0, if_false]
    have ht : (0 : Int) < t := by omega
    have hle : ((t - e : Nat) : Int) ≤ t := by omega
    have : fee * ((t - e : Nat) : Int) ≤ fee * t := Int.mul_le_mul_of_nonneg_left hle hf
    calc fee * ((t - e : Nat) : Int) / t ≤ fee * t / t := Int.ediv_le_ediv ht this
      _ = fee := by rw [Int.mul_ediv_cancel _ (by omega)]

/-- Only ground a) gives a refund. -/
theorem refund_only_for_risk (fee : Cents) (t e : Nat) :
    refund .belowMinActivity fee t e = 0 ∧ refund .feesUnpaid fee t e = 0 ∧ refund .violation fee t e = 0 :=
  ⟨rfl, rfl, rfl⟩

/-! ## Art. 11 — operators' duties -/

/-- The duties of art. 11 n.º 1. -/
inductive Duty | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: DLR 9/1999/A [decreto] art. 11 n.º 1 d) (vigor 2003-03-27). Annual client statistics (by month and
nationality) for year `y` are on time iff delivered by 31 December of `y`. -/
def statsOnTime (y : Nat) (delivered : Date) : Bool := decide (delivered ≤ ⟨y, 12, 31⟩)

/-- Source: DLR 9/1999/A [decreto] art. 11 n.º 1 e) (vigor 2003-03-27). The operator must take a scientific
observer on board free of charge iff the DRT asked at least 15 days in advance and fewer than three observers
have already been taken that year. -/
def mustEmbarkObserver (request boarding : Date) (alreadyThisYear : Nat) : Bool :=
  decide ((request.addDays 15) ≤ boarding) && decide (alreadyThisYear < 3)

/-! ## Art. 12 — suspension -/

/-- Source: DLR 9/1999/A [decreto] art. 12 (vigor 1900-01-01). Suspension (total or partial) on scientific
evidence of significant risk; indemnity to licensed operators is excluded only when they were notified at least
one year in advance. Returns `true` when indemnity is NOT excluded by this article. -/
def indemnityNotExcluded (notice suspension : Date) : Bool :=
  !decide (⟨notice.y + 1, notice.m, notice.d⟩ ≤ suspension)

/-! ## Art. 13 — audiovisual recording -/

/-- DRT opinion on an audiovisual authorisation request. -/
inductive Opinion | favourable | negative | none
  deriving DecidableEq, Repr

/-- Source: DLR 9/1999/A [decreto] art. 13 n.º 1 (vigor 2003-03-27). The request is timely iff filed at least
30 days before the operation. -/
def requestTimely (request start : Date) : Bool := decide (request.addDays 30 ≤ start)

/-- Source: DLR 9/1999/A [decreto] art. 13 n.º 2 (vigor 2003-03-27). Effective DRT opinion: binding when negative;
silence beyond 15 days after the request counts as favourable. Returns `none` while still pending. -/
def effectiveOpinion (op : Opinion) (daysSinceRequest : Nat) : Opinion :=
  match op with
  | .none => if 15 < daysSinceRequest then .favourable else .none
  | o => o

/-- Source: DLR 9/1999/A [decreto] art. 13 n.ºs 1, 2, 4, 5 (vigor 2003-03-27). Authorisation may be granted only
with a complete request, a non-negative effective opinion and the caução lodged; the director may still refuse on
lateness, negative past experience or insufficient risk mitigation (judgment inputs, list not exhaustive). -/
def mayAuthorise (complete : Bool) (op : Opinion) (daysSinceRequest : Nat) (cautionLodged : Bool)
    (timely pastExperienceOk risksMitigated otherGroundForRefusal : Bool) : Bool :=
  complete && effectiveOpinion op daysSinceRequest == .favourable && cautionLodged &&
  timely && pastExperienceOk && risksMitigated && !otherGroundForRefusal

/-- A negative opinion blocks the authorisation whatever the other inputs. -/
theorem negative_opinion_binding (c : Bool) (n : Nat) (k t p r o : Bool) :
    mayAuthorise c .negative n k t p r o = false := by
  cases c <;> rfl

/-! ## Art. 21 — swimming -/

/-- One release of swimmers. -/
structure SwimRelease where
  withWhales : Bool
  swimmers : Nat
  attemptNo : Nat            -- 1-based
  maxDistToBoat_m : Nat
  minutesInWater : Nat
  crew : Nat                 -- crew on board including the helmsman
  snorkelEquipped : Bool
  physicalContact : Bool
  engineEngaged : Bool
  recoveryDistToAnimals_m : Nat
  deriving Repr

/-- Source: DLR 9/1999/A [decreto] art. 21 n.ºs 1, 3-8 (vigor 2003-03-27). Compliance with the swimming rules
(the release decision of n.º 2 is left to the helmsman's judgment). -/
def swimCompliant (s : SwimRelease) : Bool :=
  !s.withWhales && 2 ≤ s.crew && s.attemptNo ≤ 3 && s.snorkelEquipped && s.swimmers ≤ 2 &&
  s.maxDistToBoat_m ≤ 50 && !s.physicalContact && s.minutesInWater ≤ 15 && !s.engineEngaged &&
  50 < s.recoveryDistToAnimals_m

/-! ## Art. 26 — coimas -/

/-- Offender type. -/
inductive Person | natural | legal
  deriving DecidableEq, Repr

/-- Paragraph of art. 26 defining the frame. -/
inductive Para | n1 | n2 | n3 | n4
  deriving DecidableEq, Repr

/-- Source: DLR 9/1999/A [decreto] art. 26 n.ºs 1-4 (vigor 2003-03-27). Coima frame (min, max) in cents. -/
def frame : Para → Person → Cents × Cents
  | .n1, .natural => (250000, 374000)
  | .n1, .legal   => (1500000, 4000000)
  | .n2, .natural => (100000, 374000)
  | .n2, .legal   => (500000, 1500000)
  | .n3, .natural => (25000, 250000)
  | .n3, .legal   => (150000, 500000)
  | .n4, .natural => (15000, 250000)
  | .n4, .legal   => (30000, 500000)

/-- Source: DLR 9/1999/A [decreto] art. 26 n.º 1 b), n.º 2 c), n.º 3 a) (vigor 2003-03-27). Which frame punishes
the breach of each duty of art. 11 n.º 1. -/
def dutyFrame : Duty → Para
  | .a => .n2
  | .b | .c | .d | .e => .n3
  | .f => .n1

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). When the law does not distinguish the maximum
for negligence, negligent conduct is punishable only up to half of it (exact, cents). -/
def negligentMaxAllows (max c : Cents) : Bool := decide (2 * c ≤ max)

/-- Source: DLR 9/1999/A [decreto] art. 26 n.º 5 (vigor 2003-03-27) with DL 433/1982 [corpo] art. 17 n.º 4
(vigor 2002-01-01). Admissible coima `c` for a breach under paragraph `p`, negligent or not. -/
def admissible (p : Para) (who : Person) (negligent : Bool) (c : Cents) : Bool :=
  let (lo, hi) := frame p who
  decide (lo ≤ c) && decide (c ≤ hi) && (!negligent || negligentMaxAllows hi c)

/-- Finding that depends on the reading: if RGCO art. 17 n.º 4 halves only the maximum, a negligent
natural person under n.º 1 cannot receive any coima (half of 3 740 € < 2 500 €). If the minimum is
lowered too, or prevails, there is no defect. -/
theorem negligent_n1_natural_frame_empty (c : Int) : admissible .n1 .natural true c = false := by
  simp only [admissible, frame, negligentMaxAllows, Bool.not_true, Bool.false_or]
  cases h : decide ((250000 : Int) ≤ c) && decide (c ≤ (374000 : Int)) && decide (2 * c ≤ (374000 : Int)) with
  | false => rfl
  | true =>
    simp only [Bool.and_eq_true, decide_eq_true_eq] at h
    omega

/-- Every other frame keeps its minimum admissible under negligence. -/
theorem other_frames_nonempty_when_halved :
    admissible .n1 .legal true 1500000 = true ∧ admissible .n2 .natural true 100000 = true ∧
    admissible .n2 .legal true 500000 = true ∧ admissible .n3 .natural true 25000 = true ∧
    admissible .n3 .legal true 150000 = true ∧ admissible .n4 .natural true 15000 = true ∧
    admissible .n4 .legal true 30000 = true := by decide

/-- All frames of art. 26 are well formed (min ≤ max). -/
theorem frames_ordered (p : Para) (w : Person) : (frame p w).1 ≤ (frame p w).2 := by
  cases p <;> cases w <;> decide

/-- Accessory sanctions of art. 26 n.º 6. -/
inductive Accessory | cassation | interdiction (months : Nat) | lossOfSubsidy
  deriving Repr

/-- Source: DLR 9/1999/A [decreto] art. 26 n.º 6 (vigor 2003-03-27). Availability of an accessory sanction:
immediate cassation only for n.º 1 b), d), e); interdiction up to two years; loss of public subsidies. -/
def accessoryAvailable (p : Para) (alinea : Char) : Accessory → Bool
  | .cassation => p == .n1 && (alinea == 'b' || alinea == 'd' || alinea == 'e')
  | .interdiction m => decide (m ≤ 24)
  | .lossOfSubsidy => true

/-! ## Art. 28 — competence -/

/-- Instructing / deciding authority. -/
inductive Authority | maritime | drt | secretary | director
  deriving DecidableEq, Repr

/-- Source: DLR 9/1999/A [decreto] art. 28 n.º 1 (vigor 2003-03-27). The maritime authority instructs when it
learned of the facts first; otherwise the DRT. -/
def instructs (maritimeFirst : Bool) : Authority := if maritimeFirst then .maritime else .drt

/-- Source: DLR 9/1999/A [decreto] art. 28 n.º 2 (vigor 2003-03-27). The tourism member of the Government decides
coimas above 2 500 € and accessory sanctions b), c) of art. 26 n.º 6; the regional director decides the rest. -/
def decides (coima : Cents) (accessoryBorC : Bool) : Authority :=
  if 250000 < coima || accessoryBorC then .secretary else .director

/-- Every legal-person coima under n.ºs 1 and 2 of art. 26 goes to the member of the Government. -/
theorem legal_n1_n2_to_secretary (p : Para) (c : Int) (hp : p = .n1 ∨ p = .n2)
    (h : admissible p .legal false c = true) : decides c false = .secretary := by
  have hlo : (frame p .legal).1 ≤ c := by
    simp only [admissible, Bool.not_false, Bool.true_or, Bool.and_true, Bool.and_eq_true,
      decide_eq_true_eq] at h
    exact h.1
  have : (250000 : Int) < c := by
    rcases hp with rfl | rfl <;> dsimp only [frame] at hlo <;> unfold Cents at hlo <;> omega
  simp [decides, this]

/-! ## Art. 29 — revenue -/

/-- Source: DLR 9/1999/A [decreto] art. 29 n.ºs 1-2 (vigor 2003-03-27). Shares (Region, maritime authority) of a
coima, exact in units of 10⁻⁵ cent: all to the Region, or 60 % / 40 % when the maritime authority issued the
notice of infringement. -/
def revenueShares (coima : Cents) (maritimeAuthor : Bool) : Int × Int :=
  if maritimeAuthor then (scaled coima 60000, scaled coima 40000) else (scaled coima 100000, 0)

theorem revenue_complete (c : Cents) (m : Bool) :
    (revenueShares c m).1 + (revenueShares c m).2 = c * 100000 := by
  cases m <;> simp [revenueShares, scaled] <;> omega

/-! ## Art. 32 — transitional regime -/

/-- Source: DLR 9/1999/A [decreto] art. 33 (vigor 1900-01-01). Entry into force: the day after publication
(DR of 1999-03-22). -/
def entryIntoForce : Date := Date.addDays ⟨1999, 3, 22⟩ 1

/-- Source: DLR 9/1999/A [decreto] art. 32 n.º 1 (vigor 1900-01-01). Pre-existing operators wishing to continue
must request the licence within 30 days of entry into force, else art. 26 n.º 1 a) applies. -/
def requestDeadline : Date := entryIntoForce.addDays 30

def transitionalRequestOnTime (request : Date) : Bool := decide (request ≤ requestDeadline)

/-- Source: DLR 9/1999/A [decreto] art. 32 n.º 2 (vigor 1900-01-01). Pre-existing operators must meet the
licensing requirements except the technical staff at once; the staff requirement within one year of entry into
force, else the licence lapses. -/
def staffDeadline : Date := ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩

def transitionalLicenceLapses (a : Applicant) (staffFrom : Option Date) : Bool :=
  !requirementsExceptStaff a ||
    match staffFrom with
    | some t => !decide (t ≤ staffDeadline)
    | none => true

/-- Source: DLR 9/1999/A [decreto] art. 32 n.º 3 (vigor 1900-01-01). Crews of pre-existing operators must enrol
in the training of art. 10 n.º 1 b), else art. 26 n.º 2 a) applies. -/
def crewTrainingSanctionPara (enrolled : Bool) : Option Para := if enrolled then none else some .n2

theorem transitional_dates :
    entryIntoForce = ⟨1999, 3, 23⟩ ∧ requestDeadline = ⟨1999, 4, 22⟩ ∧ staffDeadline = ⟨2000, 3, 23⟩ := by
  refine ⟨?_, ?_, ?_⟩ <;> decide +kernel

end Law.Acts.DLR_9_1999_A.P007
