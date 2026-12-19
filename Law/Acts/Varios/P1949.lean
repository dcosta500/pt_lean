import Law.Common

/-!
# Varios batch 1949: passport data retention (DL 86/2000), sanctions of DL 193/2000, biocides transitional rule
# (DL 121/2002), frozen fish products (DL 37/2004), EGTC/AECT (DL 376/2007), EDP 7th reprivatisation (DL 382/2007),
# Republic centenary (DL 17/2008), DL 14/2009 entry into force, RAN/REN for infrastructure (DL 123/2010),
# civil godparenthood (DL 121/2010), forest-biomass power plants (DL 5/2011), INFARMED advisory council (DL 46/2012)

## Articles formalized
* DL 86/2000 art. 12 (SIPEP: up to 10 years; historic file: 20 years), art. 13 (paper destroyed within 15 days of
  digitisation; other documents without permanent effect destroyable after one year).
* DL 193/2000 art. 8 (offences, coima frames, negligence halving, attempt, accessory sanctions), art. 10 (60/10/20/10
  split of the coimas).
* DL 121/2002 art. 38 (other systems until 2014-05-14, extended to the inclusion date; active substances on the
  market by 2000-05-14; RCM 95/95 until 2008-02-16).
* DL 37/2004 art. 3 (fishery / aquaculture products, frozen and quick-frozen thresholds, drained net weight),
  art. 8 (minimum samples per lot, duplicate collection), art. 12 (accessory sanctions, two-year maximum),
  art. 17 (entry into force, deferred articles, 18-month sell-off of old packaging).
* DL 376/2007 art. 5 (notification completeness, 30-day silence, six-month tacit approval, interruption for
  information requests), art. 7 (public deed, legal personality, 10-working-day request to the Committee of Regions).
* DL 382/2007 art. 1 (7th phase ≤ 5 % of the capital).
* DL 17/2008 art. 4 n.º 1 (programme within three months of the Commission's appointment).
* DL 14/2009 art. 7 (entry into force 30 days after publication; only procedures started after it).
* DL 123/2010 art. 8 (25-day forwarding, one-off 10-day request suspending it, 15-day prior communication,
  very serious environmental offence).
* DL 121/2010 art. 4 (six-month decision after a psychosocial report), art. 10 (entry into force after 60 days).
* DL 5/2011 art. 2 (10-year plan reaching 30 %, energy crops ≤ 6-year rotations, 6/12-month submission, 30-day
  appraisal), art. 3 (Z = 9,6; eligibility dates; construction start; €5 000/MW caução; three-month return; entry
  into exploration), art. 3-A (redistribution requests; 0,3 % per six-month period started after 2016-12-31),
  art. 3-B (5,0 % per elapsed month after 2018-12-31 / 2019-12-31).
* DL 46/2012 art. 7 (composition count, one-third request for an extraordinary meeting, SiNATS members).

## Modelling choices and readings
* Month and year periods: `addMonths` moves to the same day k months later, clamped to the last day of the target
  month (modelling choice; no rule on the computation of periods was read). Day periods are calendar days starting
  the day after the event. Working days skip Saturdays, Sundays and a holiday predicate given as a parameter.
* Rates are milli-percent (`Rate`): 0,3 % = 300, 5,0 % = 5000. Coimas are `Cents`.
* DL 86/2000 art. 13 n.º 2: «decorrido um ano» is counted from the document's date (the text names no start).
* DL 193/2000 art. 8 n.º 4: the special attenuation of the attempt is left to DL 433/82 (not read); we only fix that
  the frame is the consummated one. Accessory sanctions depend on gravity and fault: a `Bool` input.
* DL 37/2004 art. 3 c)/d): temperatures in tenths of °C; «pelo menos -18ºC» read as ≤ −18 °C. The quick-freezing
  speed («tão rapidamente quanto necessário») is a judgment input.
* DL 37/2004 art. 17 n.º 1: «90 dias após aquela data» may refer to the publication or to the entry into force;
  both are given (`deferred_readings_differ`: one day apart).
* DL 376/2007 art. 5 n.º 11-13: the "interruption" has a start and an end (n.º 12), so it is read as adding its length
  to the six-month period (reading A); the classical meaning of interruption (a new period starts at its end) is
  reading B. `interruption_readings_differ` shows they differ. One information request is modelled.
* DL 376/2007 art. 7 n.º 1: «na data do registo ou publicação» read as the earlier of the two events.
* DL 123/2010 art. 8 n.º 3: the suspension lasts until the additional elements are delivered (the text gives no
  end). n.º 4 «podem iniciar-se no prazo de 15 dias após» read as "may start once 15 days have passed", consistent
  with the CCDR's 15-day window in n.º 5.
* DL 5/2011: the entry into force of the decree-law is a parameter (not in this batch). Art. 3 n.º 5: construction
  starts on the date the last of the three contracts is signed, provided d) and e) hold. Art. 3-A n.º 5: periods
  start at 2016-12-31 + 6k months and count when they start before the reference date. Art. 3-B: «por cada mês
  decorrido» counts completed months.
* DL 46/2012 art. 7: numbers of other board members, ARS, regional directorates, bb) associations (≤ 2) and SiNATS
  members are parameters.

## Findings
None.

## Notes (not findings)
* DL 5/2011 art. 3-A: the DB shows two n.º 5 (the original and the amended wording); the amended one (licence effects
  or experimental / provisional authorisation) is used. DB artefact.
* DL 5/2011 art. 3-B: the discount has no cap; after 20 completed months it reaches 100 % of the tariff
  (`discount3B_full_after_20_months`). The article itself keeps the option for the market regime, so not a loophole.
* DL 37/2004 art. 8 n.º 1 fixes no minimum number of samples for units below 100 g (`minSamples_none_below_100`);
  the method is in annex I (not in the DB text), so left as a note.
* DL 193/2000 art. 10: when the same entity levies the auto and instructs (ASAE under art. 9) it receives 30 %.
* DL 121/2002 art. 38 and DL 37/2004 art. 17 n.º 2 are spent transitional rules, formalized as stated
  (except art. 38 n.º 3, open-ended until inclusion).

## Left out
DL 193/2000 art. 9 and DL 103/2012 art. 3 (triaged, organisational); DL 17/2008 art. 4 n.º 2-4 (programme content);
DL 46/2012 art. 7 n.º 1, 3, 4, 6 (competences); DL 123/2010 art. 8 n.º 1, 7 (references to RAN/REN regimes).
-/

namespace Law.Acts.Varios.P1949

open Law

/-! ## Calendar helpers -/

/-- Same day `k` months later, clamped to the last day of the target month (modelling choice). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !hol t

/-- First working day strictly after `t` (searching at most 30 days). -/
def nextWorkingDay (hol : Date → Bool) (t : Date) : Date :=
  let rec go : Nat → Date → Date
    | 0, d => d
    | n + 1, d => if isWorkingDay hol d then d else go n (d.addDays 1)
  go 30 (t.addDays 1)

def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => nextWorkingDay hol (addWorkingDays hol t k)

def latest (a b : Date) : Date := if a ≤ b then b else a
def earliest (a b : Date) : Date := if a ≤ b then a else b

/-- Number of completed months from `b` to `d` (0 if `d` is before `b`). -/
def completedMonths (b d : Date) : Nat :=
  let m := (d.y * 12 + d.m) - (b.y * 12 + b.m)
  if addMonths b m ≤ d then m else m - 1

/-- Number of `len`-month periods `[b + len·k, …)` that start strictly before `d`. -/
def periodsStarted (b d : Date) (len : Nat) : Nat :=
  if d ≤ b then 0 else
    let m := (d.y * 12 + d.m) - (b.y * 12 + b.m)
    let last := if addMonths b m < d then m else m - 1
    last / len + 1

/-! ## DL 86/2000 — passports -/

/-- Source: DL 86/2000 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Personal data stay in the SIPEP at most until 10 years after the holder's last passport issue. -/
def sipepRetentionOk (lastIssue deletion : Date) : Bool := decide (deletion ≤ addYears lastIssue 10)

/-- Source: DL 86/2000 [corpo] art. 12 n.º 2 (vigor 1900-01-01). Data may be kept in the historic file for 20 years after the last passport issue. -/
def historicRetentionOk (lastIssue deletion : Date) : Bool := decide (deletion ≤ addYears lastIssue 20)

/-- Source: DL 86/2000 [corpo] art. 13 n.º 1 (vigor 2006-07-31). Paper forms for temporary passports are destroyed at most 15 days after secure digital storage. -/
def paperDestructionDeadline (digitised : Date) : Date := digitised.addDays 15

/-- Source: DL 86/2000 [corpo] art. 13 n.º 2 (vigor 2006-07-31). Other documents without a decision of permanent effect may be destroyed once one year has elapsed. -/
def mayDestroyOther (permanentEffect : Bool) (docDate today : Date) : Bool :=
  !permanentEffect && decide (addYears docDate 1 ≤ today)

/-! ## DL 193/2000 — sanctions -/

/-- Source: DL 193/2000 [decreto] art. 8 n.º 1 (vigor 2012-01-02). Offences: breach of art. 4 n.º 1, 3, 4, 5 or of arts. 5 to 7. -/
def isOffence (art : Nat) (num : Option Nat) : Bool :=
  (art == 4 && (num == some 1 || num == some 3 || num == some 4 || num == some 5)) ||
  (5 ≤ art && art ≤ 7)

inductive Agent | singular | collective deriving DecidableEq, Repr

/-- Source: DL 193/2000 [decreto] art. 8 n.º 2-4 (vigor 2012-01-02). Coima frame (min, max) in cents; negligence halves both limits; attempt uses the consummated frame (special attenuation per DL 433/82, not modelled). -/
def coimaFrame193 (a : Agent) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match a with
    | .singular => (10000, 374000)
    | .collective => (100000, 4489000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

/-- Source: DL 193/2000 [decreto] art. 8 n.º 5 (vigor 2012-01-02). Accessory sanctions a) to g) may be applied with the coima only when gravity and fault justify it (judgment input). -/
def accessoryAllowed193 (offence gravityAndFaultJustify : Bool) : Bool := offence && gravityAndFaultJustify

/-- Source: DL 193/2000 [decreto] art. 10 (vigor 2012-01-02). Split of the coimas (milli-percent): State 60 %, levying entity 10 %, instructing entity 20 %, CACMEP 10 %. -/
def coimaSplit (x : Cents) : Int × Int × Int × Int :=
  (scaled x 60000, scaled x 10000, scaled x 20000, scaled x 10000)

theorem coimaSplit_exhaustive (x : Cents) :
    let s := coimaSplit x; s.1 + s.2.1 + s.2.2.1 + s.2.2.2 = x * 100000 := by
  simp only [coimaSplit, scaled]; omega

/-- The singular and collective frames overlap on [€1 000, €3 740]; a negligent collective agent's minimum (€500) is below an intentional singular agent's maximum. -/
theorem frames_overlap :
    (coimaFrame193 .collective false).1 ≤ (coimaFrame193 .singular false).2 ∧
    (coimaFrame193 .collective true) = (50000, 2244500) := by decide

/-! ## DL 121/2002 — biocides transitional rule -/

def biocideCutoff : Date := ⟨2014, 5, 14⟩

/-- Source: DL 121/2002 [decreto] art. 38 n.º 1, 3 (vigor 2010-02-25). Other systems may be used until 2014-05-14, or until the inclusion date of the active substance in annexes I/I-A if later. -/
def otherSystemsUntil (inclusion : Option Date) : Date :=
  match inclusion with
  | some i => if biocideCutoff < i then i else biocideCutoff
  | none => biocideCutoff

/-- Source: DL 121/2002 [decreto] art. 38 n.º 4 (vigor 2010-02-25). N.º 1 also covers products with active substances on the market by 2000-05-14, not included in annexes I/I-A for that product type, for uses other than R&D or production. -/
def coveredByN4 (firstMarketed : Date) (includedForType rdOrProduction : Bool) : Bool :=
  decide (firstMarketed ≤ ⟨2000, 5, 14⟩) && !includedForType && !rdOrProduction

/-- Source: DL 121/2002 [decreto] art. 38 n.º 5 (vigor 2010-02-25). RCM 95/95 continued to apply until 2008-02-16. -/
def rcm9595Applies (today : Date) : Bool := decide (today ≤ ⟨2008, 2, 16⟩)

theorem otherSystems_never_before_cutoff (i : Option Date) : biocideCutoff ≤ otherSystemsUntil i := by
  unfold otherSystemsUntil
  cases i with
  | none => exact Nat.le_refl _
  | some d =>
    by_cases h : biocideCutoff < d
    · simp only [h, if_true]; exact Nat.le_of_lt h
    · simp only [h, if_false]; exact Nat.le_refl _

/-! ## DL 37/2004 — frozen fishery products -/

inductive AquaticAnimal | fishOrShellfish | aquaticMammal | frog | otherSpecificallyRegulated
  deriving DecidableEq, Repr

/-- Source: DL 37/2004 [decreto] art. 3 a) (vigor 1900-01-01). Fishery product: marine or freshwater animals (incl. roe and milt), excluding aquatic mammals, frogs and animals under specific EU rules. -/
def isFisheryProduct (a : AquaticAnimal) : Bool := a == .fishOrShellfish

/-- Source: DL 37/2004 [decreto] art. 3 b) (vigor 1900-01-01). Aquaculture product: birth and growth controlled by man, or caught young / in the wild and kept captive until commercial size; animals kept alive only to stay alive (no growth) are excluded. -/
def isAquaculture (a : AquaticAnimal) (birthAndGrowthControlled grownInCaptivityToSize : Bool) : Bool :=
  isFisheryProduct a && (birthAndGrowthControlled || grownInCaptivityToSize)

/-- Source: DL 37/2004 [decreto] art. 3 c) (vigor 1900-01-01). Frozen: core temperature (tenths of °C) of −18 °C or colder after thermal stabilisation. -/
def isFrozen (coreTemp : Int) : Bool := decide (coreTemp ≤ -180)

/-- Source: DL 37/2004 [decreto] art. 3 d) (vigor 1900-01-01). Quick-frozen: adequate rapid process, every point kept at ≤ −18 °C without interruption, prepacked and labelled as quick-frozen. -/
def isQuickFrozen (rapidProcess : Bool) (maxTempAnyPoint : Int) (uninterrupted prepacked labelled : Bool) : Bool :=
  rapidProcess && decide (maxTempAnyPoint ≤ -180) && uninterrupted && prepacked && labelled

/-- Source: DL 37/2004 [decreto] art. 3 l) (vigor 1900-01-01). Drained net weight: net weight without glazing water (grams). -/
def drainedNetWeight (netWeight glaze : Nat) : Nat := netWeight - glaze

/-- Every quick-frozen product meets the frozen temperature (its core is one of its points). -/
theorem quickFrozen_is_frozen (r u p l : Bool) (maxT core : Int) (hcore : core ≤ maxT)
    (h : isQuickFrozen r maxT u p l = true) : isFrozen core = true := by
  simp only [isQuickFrozen, isFrozen, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- Source: DL 37/2004 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Minimum samples per lot for the drained net weight: 10 units of 100 g to < 1000 g, 5 units of ≥ 1000 g. -/
def minSamples (netWeightGrams : Nat) : Option Nat :=
  if netWeightGrams ≥ 1000 then some 5
  else if netWeightGrams ≥ 100 then some 10
  else none

/-- Source: DL 37/2004 [decreto] art. 8 n.º 2-3 (vigor 1900-01-01). Samples are collected in duplicate: units collected = twice the minimum; the duplicate serves complaints. -/
def unitsCollected (netWeightGrams : Nat) : Option Nat := (minSamples netWeightGrams).map (2 * ·)

theorem minSamples_none_below_100 (w : Nat) (h : w < 100) : minSamples w = none := by
  unfold minSamples
  rw [if_neg (by omega), if_neg (by omega)]

/-- Source: DL 37/2004 [decreto] art. 12 n.º 1-2 (vigor 1900-01-01). Accessory sanctions a)-g) (gravity and fault as judgment input); b) onwards last at most two years from the final conviction. -/
def accessoryEnd37 (letter : Char) (finalDecision : Date) : Option Date :=
  if letter = 'a' then none else some (addYears finalDecision 2)

def pub37 : Date := ⟨2004, 2, 26⟩

/-- Source: DL 37/2004 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Entry into force the day after publication (2004-02-26). -/
def entry37 : Date := pub37.addDays 1

/-- Source: DL 37/2004 [decreto] art. 17 n.º 1 (vigor 1900-01-01). Art. 6 n.º 2 and arts. 7-9 take effect 90 days after «aquela data»: reading from publication / from entry into force. -/
def deferredEffects (fromEntry : Bool) : Date :=
  if fromEntry then entry37.addDays 90 else pub37.addDays 90

/-- Source: DL 37/2004 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Packaging with printed information not meeting art. 6 n.º 1 b) may be sold until 18 months after entry into force. -/
def oldPackagingSellable (today : Date) : Bool := decide (today ≤ addMonths entry37 18)

theorem deferred_readings_differ :
    deferredEffects false = ⟨2004, 5, 26⟩ ∧ deferredEffects true = ⟨2004, 5, 27⟩ ∧
    addMonths entry37 18 = ⟨2005, 8, 27⟩ := by decide +kernel

/-! ## DL 376/2007 — European groupings of territorial cooperation -/

/-- Source: DL 376/2007 [decreto] art. 5 n.º 2-3 (vigor 2015-04-23). The notification is accepted only if it has all four elements (convention and statutes, members' identity, explanatory memo, duration); otherwise returned. -/
def notificationAccepted (conventionStatutes membersInfo memo duration : Bool) : Bool :=
  conventionStatutes && membersInfo && memo && duration

/-- Source: DL 376/2007 [decreto] art. 5 n.º 5-6 (vigor 2015-04-23). Consulted ministers have 30 days from receipt; with no communication by then, no objection is presumed. -/
def noObjectionPresumed (received today : Date) (communicationReceived : Bool) : Bool :=
  !communicationReceived && decide (received.addDays 30 < today)

/-- An information request: date the observations were sent, date of the reply. -/
structure InfoRequest where
  sent : Date
  replied : Date

/-- Source: DL 376/2007 [decreto] art. 5 n.º 8, 11-13 (vigor 2015-04-23). Six-month decision deadline from an admissible application; an information request interrupts it from the day after sending until the reply, unless the reply comes within 10 working days. Reading A: the interruption's length is added; reading B: a new six-month period runs from the reply. -/
def decisionDeadline (hol : Date → Bool) (received : Date) (req : Option InfoRequest) (readingB : Bool) : Date :=
  match req with
  | none => addMonths received 6
  | some r =>
    let start := r.sent.addDays 1
    if r.replied ≤ addWorkingDays hol start 10 then addMonths received 6
    else if readingB then addMonths r.replied 6
    else (addMonths received 6).addDays (r.replied.toDays - start.toDays)

/-- Source: DL 376/2007 [decreto] art. 5 n.º 8-9 (vigor 2015-04-23). Participation is tacitly approved after the deadline if no decision was notified and no objection raised; creating the AECT also needs formal approval in the seat State. -/
def participationApproved (hol : Date → Bool) (received today : Date) (req : Option InfoRequest)
    (readingB decisionNotified objections : Bool) : Bool :=
  !decisionNotified && !objections && decide (decisionDeadline hol received req readingB < today)

def noHolidays : Date → Bool := fun _ => false

theorem interruption_readings_differ :
    decisionDeadline noHolidays ⟨2024, 1, 10⟩ (some ⟨⟨2024, 3, 1⟩, ⟨2024, 4, 2⟩⟩) false = ⟨2024, 8, 10⟩ ∧
    decisionDeadline noHolidays ⟨2024, 1, 10⟩ (some ⟨⟨2024, 3, 1⟩, ⟨2024, 4, 2⟩⟩) true = ⟨2024, 10, 2⟩ := by
  decide +kernel

/-- A reply within 10 working days leaves the six-month deadline untouched. -/
theorem quick_reply_no_interruption (hol : Date → Bool) (rec : Date) (r : InfoRequest) (b : Bool)
    (h : r.replied ≤ addWorkingDays hol (r.sent.addDays 1) 10) :
    decisionDeadline hol rec (some r) b = addMonths rec 6 := by
  simp only [decisionDeadline, h, if_true]

/-- Source: DL 376/2007 [decreto] art. 7 n.º 1 (vigor 2015-04-23). An AECT seated in Portugal is formed by public deed and acquires legal personality on the date of registration or publication (read: the earlier). -/
def legalPersonalityDate (publicDeed : Bool) (registration publication : Option Date) : Option Date :=
  if !publicDeed then none else
  match registration, publication with
  | some r, some p => some (earliest r p)
  | some r, none => some r
  | none, some p => some p
  | none, none => none

/-- Source: DL 376/2007 [decreto] art. 7 n.º 5 (vigor 2015-04-23). The AECT sends the request to the Committee of the Regions within 10 working days of publication of convention and statutes. -/
def committeeRequestDeadline (hol : Date → Bool) (publication : Date) : Date := addWorkingDays hol publication 10

/-! ## DL 382/2007 — EDP reprivatisation -/

/-- Source: DL 382/2007 [corpo] art. 1 n.º 2 (vigor 1900-01-01). The 7th phase covers shares up to 5 % of EDP's share capital. -/
def seventhPhaseOk (sharesOffered totalShares : Nat) : Bool := decide (sharesOffered * 100 ≤ 5 * totalShares)

/-! ## DL 17/2008 — Republic centenary -/

/-- Source: DL 17/2008 [corpo] art. 4 n.º 1 (vigor 1900-01-01). The programme is approved by RCM within three months of the appointment of the National Commission. -/
def programmeDeadline (appointment : Date) : Date := addMonths appointment 3

/-! ## DL 14/2009 -/

/-- Source: DL 14/2009 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Entry into force 30 days after publication (2009-01-14). -/
def entry14_2009 : Date := (⟨2009, 1, 14⟩ : Date).addDays 30

/-- Source: DL 14/2009 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Applies only to procedures started after the entry into force. -/
def applies14_2009 (procedureStart : Date) : Bool := decide (entry14_2009 < procedureStart)

theorem entry14_2009_date : entry14_2009 = ⟨2009, 2, 13⟩ := by decide

/-! ## DL 123/2010 — infrastructure and RAN/REN -/

/-- Additional-elements request: when asked, when delivered. -/
structure ElementsRequest where
  asked : Date
  delivered : Date

/-- Source: DL 123/2010 [corpo] art. 8 n.º 2-3 (vigor 1900-01-01). The CCDR / RAN entity forwards the process within 25 days of the request; one request for elements within 10 days suspends the 25 days (until delivery). -/
def forwardDeadline (requested : Date) (req : Option ElementsRequest) : Date :=
  match req with
  | some e =>
    if e.asked ≤ requested.addDays 10 then
      requested.addDays (25 + (e.delivered.toDays - e.asked.toDays))
    else requested.addDays 25
  | none => requested.addDays 25

/-- Source: DL 123/2010 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Prospecting and drilling under prior communication may start 15 days after the communication. -/
def prospectingMayStart (communication today : Date) : Bool := decide (communication.addDays 15 ≤ today)

/-- Source: DL 123/2010 [corpo] art. 8 n.º 5, 8 (vigor 1900-01-01). CCDR / heritage institute may impose restrictions within 15 days of the prior communication. -/
def restrictionsInTime (communication notified : Date) : Bool := decide (notified ≤ communication.addDays 15)

/-- Source: DL 123/2010 [corpo] art. 8 n.º 6 (vigor 1900-01-01). Breaching the CCDR's conditions or prospecting without prior communication is a very serious environmental offence. -/
def verySeriousEnvOffence (breachedConditions prospectedWithoutCommunication : Bool) : Bool :=
  breachedConditions || prospectedWithoutCommunication

/-! ## DL 121/2010 — civil godparenthood -/

/-- Source: DL 121/2010 [corpo] art. 4 n.º 1-2 (vigor 1900-01-01). The qualification decision needs a prior psychosocial report and is due within six months of delivery of the instructed application form. -/
def qualificationDeadline (psychosocialReport : Bool) (formDelivered : Date) : Option Date :=
  if psychosocialReport then some (addMonths formDelivered 6) else none

/-- Source: DL 121/2010 [corpo] art. 10 (vigor 1900-01-01). Entry into force 60 days after publication (2010-10-27). -/
def entry121_2010 : Date := (⟨2010, 10, 27⟩ : Date).addDays 60

theorem entry121_2010_date : entry121_2010 = ⟨2010, 12, 26⟩ := by decide

/-! ## DL 5/2011 — forest-biomass power plants -/

/-- Source: DL 5/2011 [corpo] art. 2 n.º 2 (vigor 1900-01-01). The supply plan must reach, within 10 years, 30 % of the plant's biomass needs from the promoted sources. -/
def planTargetMet (promotedSupply needs : Nat) : Bool := decide (30 * needs ≤ 100 * promotedSupply)

/-- Source: DL 5/2011 [corpo] art. 2 n.º 3 (vigor 1900-01-01). Energy crops: fast-growing forest crops with rotations ≤ 6 years, processed for electric or thermal energy. -/
def isEnergyCrop (fastGrowing : Bool) (rotationYears : Nat) (dedicatedToEnergy : Bool) : Bool :=
  fastGrowing && decide (rotationYears ≤ 6) && dedicatedToEnergy

/-- Source: DL 5/2011 [corpo] art. 2 n.º 5-6 (vigor 1900-01-01). Plan due to the AFN six months after entry into exploration, or, for plants already in exploration, 12 months after the decree-law's entry into force (parameter). -/
def planDeadline (lawEntry : Date) (alreadyInExploration : Bool) (exploration : Date) : Date :=
  if alreadyInExploration then addMonths lawEntry 12 else addMonths exploration 6

/-- Source: DL 5/2011 [corpo] art. 2 n.º 7 (vigor 1900-01-01). The AFN appraises the plan within 30 days. -/
def appraisalDeadline (submitted : Date) : Date := submitted.addDays 30

/-- Source: DL 5/2011 [corpo] art. 3 n.º 1 (vigor 2019-04-17). Coefficient Z of DL 189/88 annex II n.º 18 d) i) for dedicated plants, in tenths: 9,6. -/
def zIncentiveTenths : Nat := 96

/-- Source: DL 5/2011 [corpo] art. 3 n.º 7 (vigor 2019-04-17). Entry into exploration: date of the experimental / provisional authorisation if any, else the date the exploration licence takes effect. -/
def explorationDate (licenceEffect : Date) (experimentalOrProvisional : Option Date) : Date :=
  experimentalOrProvisional.getD licenceEffect

/-- Source: DL 5/2011 [corpo] art. 3 n.º 5 (vigor 2019-04-17). Construction starts when construction, equipment and financing contracts are signed, the production licence was requested by 2015-12-31 (2016-12-31 with EIA/AIncA) and a caução of €5 000 per MW is lodged; date = last contract signed. -/
def constructionStart (construction equipment financing : Date) (licenceRequested : Date) (needsEIA : Bool)
    (caucao : Cents) (mw : Nat) : Option Date :=
  let licenceLimit : Date := if needsEIA then ⟨2016, 12, 31⟩ else ⟨2015, 12, 31⟩
  if licenceRequested ≤ licenceLimit ∧ (500000 * (mw : Int) ≤ caucao) then
    some (latest construction (latest equipment financing))
  else none

/-- Source: DL 5/2011 [corpo] art. 3 n.º 2, 4 (vigor 2019-04-17). Incentive eligibility: dedicated plant complying with art. 2, in operation at entry into force or entering exploration by 2019-12-31 (2020-12-31 with EIA), and construction started by 2016-06-30 (2017-06-30 with EIA). -/
def incentiveEligible (dedicated compliesArt2 inOperationAtEntry needsEIA : Bool)
    (exploration : Option Date) (constrStart : Option Date) : Bool :=
  let explLimit : Date := if needsEIA then ⟨2020, 12, 31⟩ else ⟨2019, 12, 31⟩
  let constrLimit : Date := if needsEIA then ⟨2017, 6, 30⟩ else ⟨2016, 6, 30⟩
  dedicated && compliesArt2 &&
  (inOperationAtEntry || (match exploration with | some e => decide (e ≤ explLimit) | none => false)) &&
  (match constrStart with | some c => decide (c ≤ constrLimit) | none => false)

/-- Source: DL 5/2011 [corpo] art. 3 n.º 3 (vigor 2019-04-17). For plants already operating at entry into force, the coefficient applies from 2013-01-01. -/
def incentiveFrom (inOperationAtEntry : Bool) (exploration : Date) : Date :=
  if inOperationAtEntry then ⟨2013, 1, 1⟩ else exploration

/-- Source: DL 5/2011 [corpo] art. 3 n.º 6 (vigor 2019-04-17). The caução is returned, on request, within three months of the exploration licence being issued. -/
def caucaoReturnDeadline (licenceIssued : Date) : Date := addMonths licenceIssued 3

/-- Eligible new plants entered exploration by 2020-12-31 at the latest. -/
theorem eligible_new_plant_by_2020 (d c e : Bool) (expl cs : Option Date)
    (h : incentiveEligible d c false e expl cs = true) :
    ∃ x, expl = some x ∧ x ≤ (⟨2020, 12, 31⟩ : Date) := by
  unfold incentiveEligible at h
  cases expl with
  | none => simp at h
  | some x =>
    refine ⟨x, rfl, ?_⟩
    cases e <;> simp only [Bool.and_eq_true, Bool.false_or, decide_eq_true_eq, if_true] at h
    · have h1 := h.1.2
      simp only [Bool.false_eq_true, if_false] at h1
      exact Nat.le_trans h1 (by decide)
    · exact h.1.2

inductive ChangeRequest | receptionPoint | integrationOrRedistribution deriving DecidableEq, Repr

def base3A : Date := ⟨2016, 12, 31⟩

/-- Source: DL 5/2011 [corpo] art. 3-A n.º 1-5 (vigor 2019-04-17). Plants of art. 1 n.º 2 a) with assigned, uninstalled power may move reception points (Portaria 243/2013, no discount) or, by agreement, integrate/redistribute power; granting the latter brings a tariff discount of 0,3 % per six-month period started between 2016-12-31 and the entry into exploration (milli-percent). -/
def discount3A (k : ChangeRequest) (exploration : Date) : Rate :=
  match k with
  | .receptionPoint => 0
  | .integrationOrRedistribution => 300 * (periodsStarted base3A exploration 6 : Int)

/-- Source: DL 5/2011 [corpo] art. 3-B (vigor 1900-01-01). Plants not covered by art. 3-A n.º 4-5 entering exploration after 2018-12-31 (2019-12-31 with EIA/AIncA) get a 5,0 % tariff discount per elapsed month (milli-percent); the market regime remains an option. -/
def discount3B (coveredBy3A needsEIA : Bool) (exploration : Date) : Rate :=
  if coveredBy3A then 0 else
  let b : Date := if needsEIA then ⟨2019, 12, 31⟩ else ⟨2018, 12, 31⟩
  5000 * (completedMonths b exploration : Int)

theorem discount3A_examples :
    discount3A .integrationOrRedistribution ⟨2016, 12, 31⟩ = 0 ∧
    discount3A .integrationOrRedistribution ⟨2017, 1, 1⟩ = 300 ∧
    discount3A .integrationOrRedistribution ⟨2019, 7, 1⟩ = 1800 := by decide

theorem discount3B_full_after_20_months :
    discount3B false false ⟨2020, 8, 31⟩ = 100000 ∧ discount3B false false ⟨2020, 8, 30⟩ = 95000 ∧
    discount3B false true ⟨2019, 12, 31⟩ = 0 := by decide

/-! ## DL 46/2012 — INFARMED advisory council -/

/-- Source: DL 46/2012 [corpo] art. 7 n.º 2, 7 (vigor 2017-09-08). Members of the advisory council: 25 fixed seats plus the other board members, one per ARS, one per regional health directorate, up to two other associations (bb) and, when acting for SiNATS, the higher-education members. -/
def advisoryMembers (otherBoard ars regionalDirectorates bbAssociations sinats : Nat) (asSiNATS : Bool) : Nat :=
  1 + otherBoard + 1 + ars + 5 + regionalDirectorates + 9 + 2 + 3 + min bbAssociations 2 + 2 + 2 +
  (if asSiNATS then sinats else 0)

/-- Source: DL 46/2012 [corpo] art. 7 n.º 5 (vigor 2017-09-08). Ordinary meeting once per semester; extraordinary when convened by the president, on his initiative or at the request of one third of the members. -/
def extraordinaryMeeting (presidentInitiative : Bool) (requesters members : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesters)

/-- Source: DL 46/2012 [corpo] art. 7 n.º 8 (vigor 2017-09-08). Participation in the meetings is unpaid. -/
def meetingFee : Cents := 0

theorem advisory_bb_capped (b a r x s : Nat) (f : Bool) :
    advisoryMembers b a r x s f ≤ advisoryMembers b a r 2 s f := by
  unfold advisoryMembers; have := Nat.min_le_right x 2; omega

end Law.Acts.Varios.P1949
