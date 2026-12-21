import Law.Common

/-!
# DLR 5/2003/A (Azores): regional regime of administrative police and licensing of lawful games, selected articles

## Articles formalized
* 9: new licence title on change of location or on reopening one year (or more) after closure, whatever the cause.
* 11: age rule for game rooms and play (16, or over 12 with a parent), no licensing near schools, no banked games
  and no play by under-16s where alcohol is sold, playing hours 7 h - 24 h.
* 12: entry of under-16s into restaurants / bars with dance spaces (restaurants: accompanied by an adult; bars: over
  12, 14 h - 18 h on Saturdays, Sundays and holidays).
* 13: strip-tease shows only in dance halls with the municipal special licence, refusal for public order, access 18+.
* 20: prior opinions before closure / revocation, the urgency exception (< 15 days) and the 15-day opinion deadline.
* 24: negligence always punishable, attempt only for the offences listed in n.º 3.
* 25: repetition (identical offence within one year of the finality of the previous punishment) and the increase
  (one third, then one half for each further repetition).
* 26 n.º 3: the inspecting entity sends the auto de notícia within two days.
* 29, 30, 31: coima frames (guest register; age / alcohol / show restrictions; games), the player's half frame, the
  accessory interdiction of up to two years.
* 38: regulations due 60 days after entry into force; 41: entry into force 30 days after publication
  (publication date 2003-03-11, from the DB header of the act).

## Modelling choices and readings
* Ages in whole years; "mais de 12" / "maiores de 12" = age ≥ 13. Times in minutes since midnight (0-1439).
* 11 n.º 6: "antes das 7 e depois das 24 horas" on a 0-24 h clock means play is allowed from 7:00 to midnight.
* 12 n.º 3: "entre as 14 e as 18 horas" is read as [14:00, 18:00). The "sem prejuízo" of arts. 10 and 11 is kept
  outside (`danceEntryAllowed` only decides art. 12).
* 11 n.º 1 vs n.º 4: n.º 4 (alcohol) has no parental exception; it is read as special and prevailing
  (`alcohol_displaces_parent_exception`).
* 20 n.º 2: "em prazo inferior ao do número seguinte" = a decision deadline under 15 days; urgency itself is a
  `Bool` judgment.
* Day counts (20 n.º 3, 26 n.º 3, 38, 41) are continuous calendar days from the day after the trigger; the act does
  not state a counting rule.
* 25 n.º 1: the new offence is read as committed on or after the finality date and strictly before its first
  anniversary (same day and month next year). 25 n.º 2: "um terço por uma repetição e metade por cada uma das
  seguintes" has two readings: cumulative (1/3 + 1/2 + 1/2 ...) and per-step (the n-th repetition adds only its own
  increment). `repetition_readings_differ_iff` shows they differ for every repetition from the second on.
  The increase applies to the coima applied, so it can exceed the frame maximum (`repetition_can_exceed_max`).
* 31 n.º 4: the player frame is exactly half of the n.º 1 / n.º 2 frames (37,50-187,50 € and 50-200 €).

## Notes (not findings)
* 31 n.º 5 refers to "valores aplicáveis a pessoa singular", but none of the frames in arts. 29-31 distinguishes
  natural from legal persons, so n.º 5 changes nothing.
* 11 n.º 3 (banked games where alcohol is sold) is fined by art. 30 n.º 1 (125-500 €) and banked games in general by
  art. 31 n.º 2 (100-400 €); this reads as a special, aggravated frame for the alcohol case.
* 24 n.º 3 lists exactly the provisions fined by art. 30 n.º 1 (`attempt_list_eq_art30_n1`).

## Findings
* `minor_play_double_frame`: depends on the reading. Art. 30 n.º 1 fines the violation of art. 11
  n.º 1 (play by under-16s "em qualquer estabelecimento") with 125-500 €, while art. 31 n.º 3 fines
  «A permissão da prática de jogos por pessoa de idade inferior à permitida» with 100-500 €.
  - If the operator who permits the play also breaches the ban of art. 11 n.º 1, and neither rule
    prevails, the same conduct has two frames: a coima in [100 €, 125 €) is lawful under one and not
    the other, and only the art. 30 version makes the attempt punishable (art. 24 n.º 3).
  - If art. 31 n.º 3, which describes the permission itself, is the special rule, only its frame
    applies to the operator. No defect. No theorem encodes this reading.

## Left out
* 25 n.º 3 (register of infractions), 26 n.os 1-2 (competence, who reports), 11 n.º 5 (notice model
  by portaria): organisational.
-/

namespace Law.Acts.DLR_5_2003_A.P007

open Law

/-! ## Article 9 -/

/-- Same day and month, `k` years later (anniversary used for "decorrido um ano"). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DLR 5/2003/A [corpo] art. 9 (vigor 1900-01-01). A new licence title is required on change of location (a), or on reopening once a year has elapsed after closure, coercive or by non-renewal (b). -/
def newLicenceRequired (locationChanged : Bool) (closureReopening : Option (Date × Date)) : Bool :=
  locationChanged ||
    match closureReopening with
    | some (closure, reopening) => decide (addYears closure 1 ≤ reopening)
    | none => false

theorem reopen_within_year_no_new_title :
    newLicenceRequired false (some (⟨2024, 5, 10⟩, ⟨2025, 5, 9⟩)) = false ∧
    newLicenceRequired false (some (⟨2024, 5, 10⟩, ⟨2025, 5, 10⟩)) = true := by decide

/-! ## Article 11 -/

/-- Source: DLR 5/2003/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Under-16s barred from game rooms and from play, unless over 12 and accompanied by a parent. -/
def ageRuleOk (age : Nat) (withParent : Bool) : Bool :=
  decide (16 ≤ age) || (decide (12 < age) && withParent)

/-- Source: DLR 5/2003/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). Lawful games may not be licensed in premises near schools (proximity is a judgment). -/
def licensableNearSchool (nearSchool : Bool) : Bool := !nearSchool

/-- Source: DLR 5/2003/A [corpo] art. 11 n.º 6 (vigor 1900-01-01). Play forbidden before 7 h and after 24 h (`t` minutes since midnight, 0-1439). -/
def playHourOk (t : Nat) : Bool := decide (420 ≤ t) && decide (t < 1440)

/-- Source: DLR 5/2003/A [corpo] art. 11 n.º 1, 3, 4 e 6 (vigor 1900-01-01). Whether a person may play a given game: age rule, no banked games and no under-16 play where alcohol is sold, hours. -/
def playAllowed (age : Nat) (withParent alcoholSold banked : Bool) (t : Nat) : Bool :=
  ageRuleOk age withParent && !(alcoholSold && banked) &&
    !(alcoholSold && decide (age < 16)) && playHourOk t

/-- Where alcohol is sold, the parental exception of n.º 1 never helps: only 16+ may play. -/
theorem alcohol_displaces_parent_exception (age t : Nat) (b : Bool) :
    playAllowed age true true b t = true → 16 ≤ age := by
  unfold playAllowed ageRuleOk playHourOk
  cases b <;> by_cases h : age < 16 <;> simp_all

/-- Age 12 exactly is not "mais de 12": barred even with a parent. -/
theorem age12_barred : ageRuleOk 12 true = false ∧ ageRuleOk 13 true = true := by decide

/-! ## Article 12 -/

inductive DanceVenue | restaurant | bar
  deriving DecidableEq, Repr

/-- Source: DLR 5/2003/A [corpo] art. 12 n.º 1-3 (vigor 1900-01-01). Entry into restaurants / bars with dance spaces: 16+, or under 16 in a restaurant with an adult, or over 12 in a bar 14 h-18 h on Saturdays, Sundays and holidays. -/
def danceEntryAllowed (v : DanceVenue) (age : Nat) (withAdult weekendOrHoliday : Bool) (t : Nat) : Bool :=
  decide (16 ≤ age) ||
    match v with
    | .restaurant => withAdult
    | .bar => decide (12 < age) && weekendOrHoliday && decide (840 ≤ t) && decide (t < 1080)

/-- In a bar, an adult's company never admits an under-16 outside the weekend afternoon window. -/
theorem bar_adult_irrelevant (age t : Nat) (h : age < 16) :
    danceEntryAllowed .bar age true false t = false := by
  simp [danceEntryAllowed]; omega

/-! ## Article 13 -/

/-- Source: DLR 5/2003/A [corpo] art. 13 n.º 1-2 (vigor 1900-01-01). Strip-tease or similar shows: only in dance halls, with the municipal special licence, which must be refused when public order, safety or tranquillity require. -/
def stripShowLawful (inDanceHall licenceGranted : Bool) : Bool := inDanceHall && licenceGranted

/-- Source: DLR 5/2003/A [corpo] art. 13 n.º 2 (vigor 1900-01-01). The special licence may be granted only if public order does not justify refusal. -/
def specialLicenceGrantable (publicOrderJustifiesRefusal : Bool) : Bool := !publicOrderJustifiesRefusal

/-- Source: DLR 5/2003/A [corpo] art. 13 n.º 3 (vigor 1900-01-01). Access to such shows is reserved to over-18s (read as age 18 or more). -/
def stripShowAccess (age : Nat) : Bool := decide (18 ≤ age)

/-! ## Article 20 -/

/-- Source: DLR 5/2003/A [corpo] art. 20 n.º 3 (vigor 1900-01-01). Deadline for the prior opinions (days). -/
def opinionDays : Nat := 15

/-- Source: DLR 5/2003/A [corpo] art. 20 n.º 1-2 (vigor 1900-01-01). Opinions (Government departments, municipality, security forces) precede closure / revocation unless exceptional circumstances require a decision in less than the 15 days of n.º 3. -/
def opinionsRequired (exceptional : Bool) (decisionDeadlineDays : Nat) : Bool :=
  !(exceptional && decide (decisionDeadlineDays < opinionDays))

/-- Source: DLR 5/2003/A [corpo] art. 20 n.º 3 (vigor 1900-01-01). Last day for an opinion requested on `asked` (calendar days). -/
def opinionDeadline (asked : Date) : Date := asked.addDays opinionDays

/-- Urgency alone does not dispense the opinions: the decision deadline must also be under 15 days. -/
theorem urgency_needs_short_deadline (d : Nat) : opinionsRequired true d = false ↔ d < 15 := by
  simp [opinionsRequired, opinionDays]

/-! ## Article 24 -/

/-- Offences of arts. 29-31 (by the paragraph that fines them or the duty breached). -/
inductive Offence
  | noGuestRegister        -- 29 n.º 1
  | otherGuestRegister     -- 29 n.º 2
  | art11n1 | art11n3 | art11n4 | art12n1 | art13n3   -- 30 n.º 1
  | showWithoutLicence     -- 30 n.º 2
  | gamesWithoutLicence    -- 31 n.º 1
  | bankedGames            -- 31 n.º 2
  | underAgePlay           -- 31 n.º 3
  deriving DecidableEq, Repr

/-- Source: DLR 5/2003/A [corpo] art. 24 n.º 2-3 (vigor 1900-01-01). Negligence is always punishable; attempt only for 11 n.º 1, 3, 4, 12 n.º 1, 13 n.º 3. -/
def attemptPunishable : Offence → Bool
  | .art11n1 | .art11n3 | .art11n4 | .art12n1 | .art13n3 => true
  | _ => false

/-! ## Article 25 -/

/-- Source: DLR 5/2003/A [corpo] art. 25 n.º 1 (vigor 1900-01-01). Repetition: identical offence committed before one year has elapsed from the finality of the previous punishment. -/
def isRepetition (identical : Bool) (finality offence : Date) : Bool :=
  identical && decide (finality ≤ offence) && decide (offence < addYears finality 1)

inductive RepReading | cumulative | perStep
  deriving DecidableEq, Repr

/-- Source: DLR 5/2003/A [corpo] art. 25 n.º 2 (vigor 1900-01-01). Multiplier of the applied coima, in sixths, for the `n`-th repetition (0 = none): +1/3 for the first, +1/2 for each following. -/
def repFactor6 : RepReading → Nat → Nat
  | _, 0 => 6
  | _, 1 => 8
  | .cumulative, n + 1 => 8 + 3 * n
  | .perStep, _ + 1 => 9

/-- Source: DLR 5/2003/A [corpo] art. 25 n.º 2 (vigor 1900-01-01). Increased coima, in cents × 6 (exact). -/
def repeatedCoima6 (r : RepReading) (n : Nat) (base : Cents) : Int := base * repFactor6 r n

/-- The two readings of "metade por cada uma das seguintes" agree only up to the first repetition. -/
theorem repetition_readings_differ_iff (n : Nat) :
    repFactor6 .cumulative n ≠ repFactor6 .perStep n ↔ 2 ≤ n := by
  match n with
  | 0 => decide
  | 1 => decide
  | k + 2 => simp [repFactor6]; omega

/-- A first repetition fined at the frame maximum ends above the maximum. -/
theorem repetition_can_exceed_max (r : RepReading) (m : Int) (h : 0 < m) :
    repeatedCoima6 r 1 m > 6 * m := by
  simp only [repeatedCoima6, repFactor6]; omega

/-! ## Article 26 -/

/-- Source: DLR 5/2003/A [corpo] art. 26 n.º 3 (vigor 1900-01-01). Last day to send the auto de notícia to the competent Government member (two days). -/
def autoDeadline (drawnUp : Date) : Date := drawnUp.addDays 2

/-! ## Articles 29-31: coima frames -/

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def Frame.contains (f : Frame) (x : Cents) : Bool := decide (f.lo ≤ x) && decide (x ≤ f.hi)

/-- Source: DLR 5/2003/A [corpo] art. 29 n.º 1-2 (vigor 1900-01-01). Guest-register frames: missing register 100-750 €, other breaches 50-250 €. -/
def frame29 : Offence → Option Frame
  | .noGuestRegister => some ⟨10000, 75000⟩
  | .otherGuestRegister => some ⟨5000, 25000⟩
  | _ => none

/-- Source: DLR 5/2003/A [corpo] art. 30 n.º 1-2 (vigor 2008-08-06). Restriction frames: 11 n.º 1, 3, 4, 12 n.º 1, 13 n.º 3 → 125-500 €; show without (or against) the special licence → 100-1000 €. -/
def frame30 : Offence → Option Frame
  | .art11n1 | .art11n3 | .art11n4 | .art12n1 | .art13n3 => some ⟨12500, 50000⟩
  | .showWithoutLicence => some ⟨10000, 100000⟩
  | _ => none

/-- Source: DLR 5/2003/A [corpo] art. 30 n.º 3 (vigor 2008-08-06). The accessory interdiction of activity may last up to two years (months). -/
def interdictionLawful (months : Nat) : Bool := decide (months ≤ 24)

/-- Source: DLR 5/2003/A [corpo] art. 31 n.º 1-3 e 6 (vigor 1900-01-01). Games frames for the operator (associations of art. 7 included): no / wrong licence 75-375 €, banked games 100-400 €, under-age play 100-500 €. -/
def frame31 : Offence → Option Frame
  | .gamesWithoutLicence => some ⟨7500, 37500⟩
  | .bankedGames => some ⟨10000, 40000⟩
  | .underAgePlay => some ⟨10000, 50000⟩
  | _ => none

/-- Source: DLR 5/2003/A [corpo] art. 31 n.º 4-5 (vigor 1900-01-01). Each participating player in n.º 1 / n.º 2 games: half of the operator's minimum and maximum (natural-person values). -/
def playerFrame31 (o : Offence) : Option Frame :=
  match o with
  | .gamesWithoutLicence | .bankedGames => (frame31 o).map fun f => ⟨f.lo / 2, f.hi / 2⟩
  | _ => none

theorem player_frames :
    playerFrame31 .gamesWithoutLicence = some ⟨3750, 18750⟩ ∧
    playerFrame31 .bankedGames = some ⟨5000, 20000⟩ ∧
    playerFrame31 .underAgePlay = none := by decide

/-- 24 n.º 3 lists exactly the offences fined by 30 n.º 1. -/
theorem attempt_list_eq_art30_n1 (o : Offence) :
    attemptPunishable o = true ↔ frame30 o = some ⟨12500, 50000⟩ := by
  cases o <;> decide

/-- Finding that depends on the reading: if art. 30 n.º 1 (via 11 n.º 1) and art. 31 n.º 3 both
apply to letting an under-16 play, a 100 € coima is lawful under one and not the other, and only the
first admits punishable attempt. If art. 31 n.º 3 is the special rule, there is no defect. -/
theorem minor_play_double_frame :
    (frame30 .art11n1).map (·.contains 10000) = some false ∧
    (frame31 .underAgePlay).map (·.contains 10000) = some true ∧
    attemptPunishable .art11n1 = true ∧ attemptPunishable .underAgePlay = false := by decide

/-! ## Articles 38 and 41 -/

/-- Publication of the act in Diário da República n.º 59/2003, Série I-A (from the DB header). -/
def publication : Date := ⟨2003, 3, 11⟩

/-- Source: DLR 5/2003/A [corpo] art. 41 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: DLR 5/2003/A [corpo] art. 38 (vigor 1900-01-01). Regulations of arts. 5 n.º 2, 11 n.º 5 and 22 n.º 1 due within 60 days of entry into force. -/
def regulationDeadline : Date := entryIntoForce.addDays 60

theorem dates : entryIntoForce = ⟨2003, 4, 10⟩ ∧ regulationDeadline = ⟨2003, 6, 9⟩ := by decide +kernel

end Law.Acts.DLR_5_2003_A.P007
