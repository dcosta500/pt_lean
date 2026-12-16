import Law.Common

/-!
# Lei n.º 1/99 (Estatuto do Jornalista) — batch 007

Articles formalized (all `corpo`): 1, 2, 3, 5, 7-A (n.ºs 4–5), 7-B (n.ºs 1, 3, 4), 12, 13, 14 (n.º 2 g)),
18-A (n.º 2), 19, 20, 21.
Triaged: art. 7-C (arbitration commission: composition and procedure, organisational).

## Modelling choices and readings
* Periods in days: an act is on time when `act ≤ trigger.addDays k` (trigger day not counted, last day
  included). Periods in months/years use a local `addMonths` (same day `n` months later; the day is not
  clamped, comparisons go through `Date.key`, so a 31st overflowing a short month still orders correctly).
* Art. 1 n.º 3: "10 anos seguidos ou 15 interpolados" is read as: longest uninterrupted run ≥ 10 years,
  or total (possibly interrupted) time ≥ 15 years. Both are inputs in whole years.
* Art. 2: "maiores de 18 anos" read as age ≥ 18 (civil majority), plus full civil rights (input).
* Art. 3: the activities of n.º 1 a)–f) and n.º 2 are `Bool` inputs; n.º 3 (voluntary unpaid promotion
  of public-interest/solidarity actions or of the outlet's own news activity) is an exception that is
  checked before n.º 2. n.º 5: the incompatibility for a)/n.º 2 ends only when both three months after
  the last broadcast have run *and* proof of the end of the contract is shown. n.º 6: after a)/b), a
  further six months' bar in related editorial areas (relatedness is recognised by the conselho de
  redacção: a `Bool` input).
* Art. 12 n.º 4: compensation = max(1.5 × monthly (base + diuturnidades) × completed years,
  3 × monthly). Computed in cents with `Int` floor division on the 1.5 factor (half-cent rounding).
* Art. 13: a conselho de redacção is elected iff the outlet has ≥ 5 journalists; below 5 the
  journalists exercise its competences collectively.
* Art. 18-A n.º 2: the eight members are designated equally (4 + 4); "maioria absoluta" of "aqueles"
  read as more than half of the eight, i.e. ≥ 5 votes.
* Art. 20: coima frames in cents; n.º 3 halves both limits for negligence. n.º 7: 60 % to the State and
  40 % to the CCPJ, the State share computed by floor division and the CCPJ taking the remainder.
* Art. 21 n.º 4: the record in the three preceding years is given as counts of written reprimands and
  suspensions; a registered warning never counts towards it.

## Theorems (no findings)
* `fifteen_total_always_suffices`, `ten_consecutive_suffices` (art. 1 n.º 3).
* `exception_beats_promotion` (art. 3 n.º 3 over n.º 2).
* `ad_bar_lasts_three_months_without_proof` (art. 3 n.º 5): without proof of the contract's end the
  incompatibility never ends, however long ago the last broadcast.
* `example_ad_related_return` (art. 3 n.ºs 5–6): for an ad last shown on 2024-01-15 whose contract
  ended immediately, the earliest return to related editorial areas is 2024-10-15 (3 + 6 months).
* `stage_graduate_six_months_shorter` (art. 5 n.º 1).
* `late_stage_notice_fined` (art. 5 n.º 3 + art. 20 n.º 1 b) ii)).
* `indemnity_floor_binds`, `indemnity_formula_from_two_years`, `indemnity_at_least_three_months`
  (art. 12 n.º 4): the three-month floor is what is paid for fewer than two completed years.
* `one_side_cannot_coopt` (art. 18-A n.º 2): neither the journalists' nor the operators' four members
  can coopt the president alone.
* `official_frames_double` (art. 19).
* `negligent_max_below_intentional_max`, `ccpj_split_exact` (art. 20).
* `first_offender_not_suspended`, `warnings_never_lead_to_suspension` (art. 21 n.º 4).

## Notes (not findings)
* Art. 20 n.º 1 c) ii) speaks of "limites impostos pelo n.º 4 do artigo 7.º-A": n.º 4 does limit the
  superiors' modifications (dimensioning or linguistic correction only), so the reference has a
  sensible literal reading; the five-year cap of n.º 5 is not separately sanctioned.
* Art. 20 n.º 2 (interdiction up to 12 months) and art. 21 n.º 2 c) (suspension up to 12 months) use
  the same ceiling.
* Art. 7-C n.º 2 "dois licenciados em Direito escolhidos por cada uma das partes" can be read as two in
  total (one per party; commission of 3) or two per party (commission of 5); both give an odd number.
  Triaged as organisational.

## Left out
Art. 1 n.ºs 1–2 are encoded as Boolean conditions only (the activity criteria turn on judgment);
art. 5 n.ºs 2, 4 (portaria; seniority counts the stage — encoded as a one-line sum); art. 7-A n.ºs 1–3
(what is a protected work; moral rights); art. 7-B n.ºs 2, 5; art. 12 n.º 6 (ERC competence);
art. 13 n.º 4 a)–g) (competences); art. 14 except n.º 2 g) (open-textured ethical duties);
art. 18-A n.ºs 1, 3–6 (nature and competence); art. 20 n.ºs 5–6 (competent authority);
art. 21 n.ºs 1–3, 5–7 (procedure).
-/

namespace Law.Acts.Lei_1_1999.P007

open Law

/-! ## Calendar helpers -/

/-- Same day `n` months later (day not clamped; compare through `Date.key`). -/
def addMonths (d : Date) (n : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + n
  ⟨t / 12, t % 12 + 1, d.d⟩

/-- `act` falls within `k` days counted from `trigger` (last day included). -/
def withinDays (trigger act : Date) (k : Nat) : Bool := decide (act ≤ trigger.addDays k)

/-- `act` falls within `n` months counted from `trigger`. -/
def withinMonths (trigger act : Date) (n : Nat) : Bool := decide (act ≤ addMonths trigger n)

/-! ## Art. 1 — Who is a journalist -/

/-- Activity profile for art. 1 n.ºs 1–2 (each criterion is a judgment left to the facts). -/
structure Activity where
  mainOccupation : Bool
  permanent : Bool
  paid : Bool
  editorialCapacity : Bool
  /-- research, gathering, selection and treatment of facts, news or opinions for information. -/
  newsFunctions : Bool
  /-- through the press, a news agency, radio, TV or another electronic medium. -/
  massMedium : Bool
  /-- at the service of publications predominantly promoting commercial/industrial activities. -/
  commercialPublication : Bool

/-- Source: Lei 1/1999 [corpo] art. 1 n.º 1 (vigor 2007-11-11). Journalist by current activity,
excluded by n.º 2 when serving predominantly commercial publications. -/
def journalistByActivity (a : Activity) : Bool :=
  a.mainOccupation && a.permanent && a.paid && a.editorialCapacity && a.newsFunctions &&
    a.massMedium && !a.commercialPublication

/-- Source: Lei 1/1999 [corpo] art. 1 n.º 3 (vigor 2007-11-11). Former journalists: 10 consecutive or
15 interpolated years of main, permanent and paid activity, if they request and keep the title updated. -/
def journalistBySeniority (longestRunYears totalYears : Nat) (titleRequestedAndUpdated : Bool) : Bool :=
  titleRequestedAndUpdated && (decide (10 ≤ longestRunYears) || decide (15 ≤ totalYears))

/-- Source: Lei 1/1999 [corpo] art. 1 n.ºs 1–3 (vigor 2007-11-11). Either route qualifies. -/
def isJournalist (a : Activity) (longestRunYears totalYears : Nat) (title : Bool) : Bool :=
  journalistByActivity a || journalistBySeniority longestRunYears totalYears title

theorem fifteen_total_always_suffices (run total : Nat) (h : 15 ≤ total) :
    journalistBySeniority run total true = true := by
  simp [journalistBySeniority, h]

theorem ten_consecutive_suffices (run total : Nat) (h : 10 ≤ run) :
    journalistBySeniority run total true = true := by
  simp [journalistBySeniority, h]

/-! ## Art. 2 — Capacity -/

/-- Source: Lei 1/1999 [corpo] art. 2 (vigor 1900-01-01). Over 18 and in full enjoyment of civil rights. -/
def hasCapacity (age : Nat) (fullCivilRights : Bool) : Bool := decide (18 ≤ age) && fullCivilRights

/-! ## Art. 3 — Incompatibilities -/

/-- Other activities of the journalist (art. 3 n.ºs 1–3). -/
structure OtherActivities where
  /-- a) gathering, conception or presentation of advertising messages. -/
  advertising : Bool
  /-- b) marketing, PR, press office, communication consulting, commercial strategy. -/
  marketing : Bool
  /-- c) intelligence/security services or police. -/
  securityPolice : Bool
  /-- d) military service. -/
  military : Bool
  /-- e) sovereign/political office (Lei 64/93 art. 1 n.º 2 a), b), c), e), g)), regional deputy, or advisers. -/
  politicalOffice : Bool
  /-- f) executive functions, full or half time, in a local authority organ. -/
  localExecutive : Bool
  /-- n.º 2: initiatives promoting products/services/entities through the journalist's notoriety. -/
  notorietyPromotion : Bool
  /-- n.º 2: the initiative was determined by exclusively editorial criteria. -/
  exclusivelyEditorial : Bool
  /-- n.º 3: voluntary, unpaid action of public-interest/solidarity promotion or of the outlet's own news activity. -/
  voluntaryUnpaidExempt : Bool

/-- Source: Lei 1/1999 [corpo] art. 3 n.ºs 1–3 (vigor 2007-11-11). The journalist is in a situation of
incompatibility (n.º 1 list, or n.º 2 promotion not editorially determined, unless n.º 3 applies). -/
def incompatible (o : OtherActivities) : Bool :=
  o.advertising || o.marketing || o.securityPolice || o.military || o.politicalOffice ||
    o.localExecutive ||
    (o.notorietyPromotion && !o.exclusivelyEditorial && !o.voluntaryUnpaidExempt)

theorem exception_beats_promotion (o : OtherActivities) (h3 : o.voluntaryUnpaidExempt = true)
    (h1 : o.advertising = false ∧ o.marketing = false ∧ o.securityPolice = false ∧ o.military = false ∧
      o.politicalOffice = false ∧ o.localExecutive = false) :
    incompatible o = false := by
  obtain ⟨a, b, c, d, e, f⟩ := h1
  simp [incompatible, a, b, c, d, e, f, h3]

/-- Source: Lei 1/1999 [corpo] art. 3 n.º 5 (vigor 2007-11-11). For advertising presentation (n.º 1 a))
or notoriety promotion (n.º 2) the incompatibility has ended on `today` only if three months have run
since the last broadcast and proof of the end of the image/voice/name contract has been shown. -/
def adIncompatibilityEnded (lastBroadcast today : Date) (contractEndProved : Bool) : Bool :=
  decide (addMonths lastBroadcast 3 ≤ today) && contractEndProved

theorem ad_bar_lasts_three_months_without_proof (last today : Date) :
    adIncompatibilityEnded last today false = false := by
  simp [adIncompatibilityEnded]

/-- Source: Lei 1/1999 [corpo] art. 3 n.º 6 (vigor 2007-11-11). After an a)/b) incompatibility ended on
`ended`, the journalist may work on `today` in a related editorial area (as recognised by the conselho
de redacção) only once six months have run. -/
def mayWorkInArea (wasAdOrMarketing : Bool) (ended today : Date) (relatedArea : Bool) : Bool :=
  !(wasAdOrMarketing && relatedArea) || decide (addMonths ended 6 ≤ today)

/-- Earliest date on which a journalist who presented ads may return to a related editorial area,
when proof of the contract's end is available at once (art. 3 n.ºs 5–6). -/
def earliestRelatedReturn (lastBroadcast : Date) : Date := addMonths (addMonths lastBroadcast 3) 6

theorem example_ad_related_return :
    earliestRelatedReturn ⟨2024, 1, 15⟩ = ⟨2024, 10, 15⟩ ∧
    adIncompatibilityEnded ⟨2024, 1, 15⟩ ⟨2024, 4, 15⟩ true = true ∧
    adIncompatibilityEnded ⟨2024, 1, 15⟩ ⟨2024, 4, 14⟩ true = false ∧
    mayWorkInArea true ⟨2024, 4, 15⟩ ⟨2024, 10, 14⟩ true = false ∧
    mayWorkInArea true ⟨2024, 4, 15⟩ ⟨2024, 10, 15⟩ true = true := by decide

/-! ## Art. 20 — Coimas (defined early: used by arts. 3 and 5) -/

/-- A coima frame in cents. -/
structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 1/1999 [corpo] art. 20 n.º 1 a) (vigor 2007-11-11). Infraction of art. 3: €200–€5 000. -/
def frameA : Frame := ⟨20000, 500000⟩
/-- Source: Lei 1/1999 [corpo] art. 20 n.º 1 b) (vigor 2007-11-11). Art. 4 n.º 1, 15 n.º 2, 17 n.º 1, 5 n.º 3: €1 000–€7 500. -/
def frameB : Frame := ⟨100000, 750000⟩
/-- Source: Lei 1/1999 [corpo] art. 20 n.º 1 c) (vigor 2007-11-11). Art. 4 n.º 2, 7-A n.ºs 2 and 4, 7-B n.ºs 2–4, 15 n.º 3, 12 n.ºs 1–3: €2 500–€15 000. -/
def frameC : Frame := ⟨250000, 1500000⟩

/-- Source: Lei 1/1999 [corpo] art. 20 n.º 3 (vigor 2007-11-11). Negligence halves both limits. -/
def applicableFrame (f : Frame) (negligent : Bool) : Frame :=
  if negligent then ⟨f.min / 2, f.max / 2⟩ else f

/-- Source: Lei 1/1999 [corpo] art. 20 n.º 2 (vigor 2007-11-11). Accessory interdiction for art. 3
infractions: at most 12 months. -/
def interdictionAllowed (months : Nat) : Bool := decide (months ≤ 12)

/-- Source: Lei 1/1999 [corpo] art. 20 n.º 4 (vigor 2007-11-11). Attempt is punishable only for art. 12
n.ºs 1 and 2. -/
def attemptPunishable (art12Paragraph : Nat) : Bool := art12Paragraph == 1 || art12Paragraph == 2

/-- Articles whose coimas are processed by the CCPJ (art. 20 n.ºs 5, 7): 3, 4, 5, 7-A, 7-B, 15, 17. -/
inductive Art where
  | a3 | a4 | a5 | a7A | a7B | a8 | a12 | a15 | a17
  deriving DecidableEq, Repr

/-- Source: Lei 1/1999 [corpo] art. 20 n.ºs 7–8 (vigor 2007-11-11). Split of a coima `total` (cents):
(State, CCPJ). 60/40 for arts. 3, 4, 5, 7-A, 7-B, 15, 17; all to the State otherwise. -/
def coimaSplit (a : Art) (total : Cents) : Cents × Cents :=
  match a with
  | .a8 | .a12 => (total, 0)
  | _ => (total * 60 / 100, total - total * 60 / 100)

theorem ccpj_split_exact (a : Art) (t : Int) : (coimaSplit a t).1 + (coimaSplit a t).2 = t := by
  cases a <;> simp only [coimaSplit] <;> unfold Cents at * <;> omega

theorem negligent_max_below_intentional_max (f : Frame) (h : 0 < f.max) :
    (applicableFrame f true).max < (applicableFrame f false).max := by
  unfold Cents at *; simp [applicableFrame]; omega

/-- Source: Lei 1/1999 [corpo] art. 3 n.º 4 (vigor 2007-11-11) with art. 20 n.º 1 a). A journalist in
incompatibility who still exercises the profession commits the art. 3 infraction (frame a)). -/
def art3Coima (o : OtherActivities) (stillExercising negligent : Bool) : Option Frame :=
  if incompatible o && stillExercising then some (applicableFrame frameA negligent) else none

/-! ## Art. 5 — Access to the profession -/

/-- Source: Lei 1/1999 [corpo] art. 5 n.º 1 (vigor 2007-11-11). Mandatory stage: 12 months with a degree in
social communication or equivalent course, 18 months otherwise. -/
def stageMonths (commDegree : Bool) : Nat := if commDegree then 12 else 18

theorem stage_graduate_six_months_shorter : stageMonths false = stageMonths true + 6 := rfl

/-- Source: Lei 1/1999 [corpo] art. 5 n.º 3 (vigor 2007-11-11). The head of information communicates the
trainee's admission and tutor within 15 days of the start (or restart) of the stage. -/
def stageNoticeOnTime (start notice : Date) : Bool := withinDays start notice 15

/-- Source: Lei 1/1999 [corpo] art. 20 n.º 1 b) ii) (vigor 2007-11-11). Failure to observe art. 5 n.º 3
is punished within frame b). -/
def stageNoticeCoima (start : Date) (notice : Option Date) (negligent : Bool) : Option Frame :=
  match notice with
  | some n => if stageNoticeOnTime start n then none else some (applicableFrame frameB negligent)
  | none => some (applicableFrame frameB negligent)

theorem late_stage_notice_fined :
    stageNoticeCoima ⟨2025, 3, 1⟩ (some ⟨2025, 3, 16⟩) false = none ∧
    stageNoticeCoima ⟨2025, 3, 1⟩ (some ⟨2025, 3, 17⟩) false = some frameB := by decide

/-- Source: Lei 1/1999 [corpo] art. 5 n.º 4 (vigor 2007-11-11). Stage time counts for seniority. -/
def seniorityMonths (stage afterStage : Nat) : Nat := stage + afterStage

/-! ## Art. 7-A / 7-B — Copyright -/

/-- Source: Lei 1/1999 [corpo] art. 7-A n.º 5 (vigor 2007-11-11). An advance transfer of future works by an
occasional or independent contributor covers a work only if produced within five years of the transfer. -/
def advanceTransferCovers (occasionalOrIndependent : Bool) (transfer produced : Date) : Bool :=
  !occasionalOrIndependent || withinMonths transfer produced 60

/-- Source: Lei 1/1999 [corpo] art. 7-A n.º 4 (vigor 2007-11-11). The journalist cannot oppose a formal
modification by a hierarchical superior in the same newsroom dictated by size or linguistic correction
(he may still refuse to sign). -/
def mayOpposeModification (bySuperiorSameNewsroom formalForSizeOrLanguage : Bool) : Bool :=
  !(bySuperiorSameNewsroom && formalForSizeOrLanguage)

/-- Source: Lei 1/1999 [corpo] art. 7-B n.ºs 1, 3 (vigor 2007-11-11). A use by the employer is covered by the
employment contract (no autonomous remuneration) if for information purposes, in an outlet (or site) of
the company/group, within 30 days of first public availability. -/
def useCoveredByContract (informative inGroupOutlet : Bool) (firstAvailable useDate : Date) : Bool :=
  informative && inGroupOutlet && withinDays firstAvailable useDate 30

/-- Source: Lei 1/1999 [corpo] art. 7-B n.º 1 (vigor 2007-11-11). Salaried journalists are owed autonomous
remuneration for uses outside n.º 3. -/
def autonomousRemunerationDue (informative inGroupOutlet : Bool) (first use : Date) : Bool :=
  !useCoveredByContract informative inGroupOutlet first use

/-- Source: Lei 1/1999 [corpo] art. 7-B n.º 4 (vigor 2007-11-11). Uses in modes of exploitation unknown at
the earlier agreements are presumed authorised pending a new agreement, for at most three months. -/
def newModePresumed (newAgreementPending : Bool) (presumptionStart useDate : Date) : Bool :=
  newAgreementPending && withinMonths presumptionStart useDate 3

/-! ## Art. 12 — Independence and conscience clause -/

/-- Source: Lei 1/1999 [corpo] art. 12 n.º 2 (vigor 2007-11-11). Editorial orders from someone without a
direction or management post in the news area may be refused. -/
def mayRefuseOrder (editorialMatter issuerInNewsManagement : Bool) : Bool :=
  editorialMatter && !issuerInNewsManagement

/-- Source: Lei 1/1999 [corpo] art. 12 n.º 3 (vigor 2007-11-11). Opposition to publication in a different
outlet (even of the same group), if founded on reasoned disagreement with its editorial line. -/
def mayOpposeOtherOutlet (differentOutlet reasonedDisagreement : Bool) : Bool :=
  differentOutlet && reasonedDisagreement

/-- Source: Lei 1/1999 [corpo] art. 12 n.º 4 (vigor 2007-11-11). The request to the ERC must be made within
60 days of the change in line or nature of the outlet. -/
def ercRequestOnTime (change request : Date) : Bool := withinDays change request 60

/-- Source: Lei 1/1999 [corpo] art. 12 n.º 5 (vigor 2007-11-11). The ERC must decide within 30 days of the
request (`ercOnTime`); the journalist must terminate within 30 days of notification, under caducity. -/
def ercOnTime (request decision : Date) : Bool := withinDays request decision 30

/-- Source: Lei 1/1999 [corpo] art. 12 n.ºs 4–5 (vigor 2007-11-11). Termination with just cause is valid:
timely request, ERC confirmation of a profound change, termination within 30 days of notification. -/
def conscienceTerminationValid (change request notification termination : Date)
    (ercConfirms : Bool) : Bool :=
  ercRequestOnTime change request && ercConfirms && withinDays notification termination 30

/-- Source: Lei 1/1999 [corpo] art. 12 n.º 4 (vigor 2007-11-11). Compensation: 1.5 months of base pay and
diuturnidades (`monthly`, cents) per completed year of service, never less than three months. -/
def conscienceIndemnity (monthly : Cents) (completedYears : Nat) : Cents :=
  max (3 * monthly * completedYears / 2) (3 * monthly)

theorem indemnity_floor_binds (m : Int) (hm : 0 ≤ m) (n : Nat) (hn : n ≤ 2) :
    conscienceIndemnity m n = 3 * m := by
  have : n = 0 ∨ n = 1 ∨ n = 2 := by omega
  rcases this with rfl | rfl | rfl <;> simp only [conscienceIndemnity, Int.max_def, Cents] <;> push_cast <;> split <;> omega

theorem indemnity_at_least_three_months (m : Int) (n : Nat) :
    3 * m ≤ conscienceIndemnity m n := by
  simp only [conscienceIndemnity, Int.max_def, Cents]; split <;> omega

theorem indemnity_formula_from_two_years (m : Int) (hm : 0 ≤ m) (n : Nat) (hn : 2 ≤ n) :
    conscienceIndemnity m n = 3 * m * n / 2 := by
  simp only [conscienceIndemnity, Cents]
  have h1 : 3 * m * 2 ≤ 3 * m * (n : Int) :=
    Int.mul_le_mul_of_nonneg_left (by omega) (by omega)
  rw [Int.max_def]
  generalize 3 * m * (n : Int) = c at *
  split <;> omega

/-! ## Art. 13 — Participation; conselho de redacção -/

/-- Who exercises the conselho de redacção's competences. -/
inductive NewsroomBody where
  | electedCouncil
  | allJournalists
  deriving DecidableEq, Repr

/-- Source: Lei 1/1999 [corpo] art. 13 n.ºs 2–3 (vigor 2007-11-11). Five or more journalists elect a council
(secret ballot); below five, all journalists exercise its competences. -/
def newsroomBody (journalists : Nat) : NewsroomBody :=
  if 5 ≤ journalists then .electedCouncil else .allJournalists

/-- Source: Lei 1/1999 [corpo] art. 13 n.º 4 h) (vigor 2007-11-11). Opinion on disciplinary liability within
five days of receiving the file. -/
def disciplinaryOpinionOnTime (received opinion : Date) : Bool := withinDays received opinion 5

/-- Source: Lei 1/1999 [corpo] art. 13 n.º 1 (vigor 2007-11-11). Right to take part in editorial orientation,
except in doctrinal or confessional outlets. -/
def editorialParticipationRight (doctrinalOrConfessional : Bool) : Bool := !doctrinalOrConfessional

/-! ## Art. 14 n.º 2 g) — Identification of victims and minors -/

/-- Source: Lei 1/1999 [corpo] art. 14 n.º 2 g) (vigor 2007-11-11). A victim of crimes against sexual freedom,
honour or privacy may not be identified before the trial hearing, nor after it if under 16; minors subject
to sanctioning tutelary measures may never be identified. -/
def identificationForbidden (protectedVictim tutelaryMinor trialHeld : Bool) (victimAge : Nat) : Bool :=
  tutelaryMinor || (protectedVictim && (!trialHeld || decide (victimAge < 16)))

/-! ## Art. 18-A — CCPJ composition -/

/-- Source: Lei 1/1999 [corpo] art. 18-A n.º 2 (vigor 2007-11-11). A designated member needs at least 10 years
as a journalist and a valid card or equivalent title. -/
def ccpjMemberEligible (yearsAsJournalist : Nat) (validCard : Bool) : Bool :=
  decide (10 ≤ yearsAsJournalist) && validCard

/-- Source: Lei 1/1999 [corpo] art. 18-A n.º 2 (vigor 2007-11-11). Eight designated members, half by the
journalists and half by the operators. -/
def ccpjDesignated : Nat := 8
def seatsPerSide : Nat := ccpjDesignated / 2

/-- Source: Lei 1/1999 [corpo] art. 18-A n.º 2 (vigor 2007-11-11). The president is coopted by absolute
majority of the eight designated members. -/
def presidentCoopted (votesFor : Nat) : Bool := decide (ccpjDesignated < 2 * votesFor)

theorem one_side_cannot_coopt : presidentCoopted seatsPerSide = false ∧ presidentCoopted 5 = true := by
  decide

/-! ## Art. 19 — Crime against freedom of information -/

/-- A criminal penalty frame: maximum prison (months) or maximum fine (days). -/
structure CrimeFrame where
  maxPrisonMonths : Nat
  maxFineDays : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 1/1999 [corpo] art. 19 n.ºs 1–2 (vigor 1900-01-01). Up to 1 year or 120 days' fine; an agent
or official of the State or a public body acting as such: up to 2 years or 240 days. -/
def art19Frame (publicOfficialActingAsSuch : Bool) : CrimeFrame :=
  if publicOfficialActingAsSuch then ⟨24, 240⟩ else ⟨12, 120⟩

theorem official_frames_double :
    (art19Frame true).maxPrisonMonths = 2 * (art19Frame false).maxPrisonMonths ∧
    (art19Frame true).maxFineDays = 2 * (art19Frame false).maxFineDays := by decide

/-! ## Art. 21 — Professional disciplinary sanctions -/

/-- Penalties of art. 21 n.º 2. -/
inductive Penalty where
  | registeredWarning
  | writtenReprimand
  | suspension (months : Nat)
  deriving DecidableEq, Repr

/-- Source: Lei 1/1999 [corpo] art. 21 n.ºs 2 c), 4 (vigor 2007-11-11). A penalty is admissible: suspension
up to 12 months, and only if in the three preceding years the agent had at least two written reprimands
or one suspension. -/
def penaltyAdmissible (reprimands3y suspensions3y : Nat) : Penalty → Bool
  | .registeredWarning => true
  | .writtenReprimand => true
  | .suspension m => decide (m ≤ 12) && (decide (2 ≤ reprimands3y) || decide (1 ≤ suspensions3y))

theorem first_offender_not_suspended (m : Nat) : penaltyAdmissible 0 0 (.suspension m) = false := by
  simp [penaltyAdmissible]

theorem warnings_never_lead_to_suspension (r : Nat) (hr : r ≤ 1) (m : Nat) :
    penaltyAdmissible r 0 (.suspension m) = false := by
  simp [penaltyAdmissible]; omega

/-- Source: Lei 1/1999 [corpo] art. 21 n.º 8 (vigor 2007-11-11). The outlet publishes the operative part of
the conviction within seven days after it becomes final. -/
def convictionPublishedOnTime (final published : Date) : Bool := withinDays final published 7

end Law.Acts.Lei_1_1999.P007
