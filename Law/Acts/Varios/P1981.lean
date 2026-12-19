import Law.Common
import Law.Prazos.Counting

/-!
# Varios batch 1981: aircrew rest periods, teacher evaluation scope, GMO export coimas, food-hygiene codes and
# appeals, urban-lease licences, toys, public-service compensations, AEC contracts, coastal VTS

## Articles formalized
* DL 139/2004 art. 18 (minimum rest: 11 h base, rest ≥ preceding FDP, transport above 2 h added, 14 h + 30 min per
  zone from the 4.ª for ≥ 3 zones or 100 % of the FDP, 24 h away from base for ≥ 6 zones, commander reduction ≤ 2 h
  not below 11 h; 48 h notice).
* DL 27/2006 art. 2 (personal scope: quadro teachers, non-quadro teachers with > 6 years of service, special-education
  course holders).
* DL 36/2006 art. 5 (second notification after 270 days without decision, suspended while information is requested;
  5-year record keeping; content of the accompanying document, j) ii) excluded for food/feed by n.º 3), art. 7
  (accessory sanctions b)–f) at most two years from the final decision; restart needs express authorisation), art. 9
  (competence: inspecting entities other than police; police-detected cases go to the IGAOT).
* DL 113/2006 art. 3 (opinions in 60 days, extension ≤ 30 days if reasoned, 15 days to decline, silence = favourable,
  evaluation 30 days after, suspension), art. 4 (appeal within 4 h, junta within 24 h or 1st working day after the
  rejection, 2 + 1 composition with casting vote), art. 7 (accessory sanctions b)–g) at most two years from res
  judicata).
* DL 160/2006 art. 5 (licence of use as condition of urban lease; pre-RGEU and urgency exceptions; coima ≥ one year of
  rent within the general legal limits; termination by the tenant; nullity for a different purpose; exclusion of
  non-habitable spaces).
* DL 173/2007 art. 10 (in force 30 days after publication on 2007-05-08: 2007-06-07).
* DL 10/2007 art. 2 (toy: ludic product for children under 14; childcare article by purpose).
* DL 167/2008 art. 10 (settlement within 30 days; carry-over if ≤ 10 % of the annual compensation, contract continued
  and IGF opinion), art. 13 (quarterly payment within 30 days; Q4 by the complementary period, at most 30 days into the
  year).
* DL 212/2009 art. 4 (fixed-term contract ≥ 30 days, expiring at the end of the school year), art. 7 (3 working days
  to apply; reserve list only if more qualified candidates than vacancies), art. 8 (2 working days to accept, else the
  next candidate), art. 9 (documents within 10 working days, extension ≤ 10 working days, dispensation of a) and b)).
* DL 263/2009 art. 7 (VTS scope: ≥ 300 GT, dangerous goods, passengers, fishing/recreational ≥ 24 m, towing > 100 m;
  State vessels excluded), art. 14 (30-day retention), art. 19 (coimas 350–3 500 € / 3 500–35 000 €, halved for
  negligence and attempt), art. 20 (proceeds 15/25/60), art. 22 n.º 1–2 (30-day proposal; automatic certification
  after ≥ 2 years of service).

## Modelling choices and readings
* Durations of DL 139/2004 in minutes; DL 113/2006 art. 4 in hours (absolute hour numbers supplied by the caller).
* Day deadlines count calendar days with the trigger excluded; "dias úteis" (DL 212/2009) use `Law.Prazos.addC` with
  a caller-supplied working-day predicate.
* DL 139/2004 art. 18 n.º 8: "a partir da 4.ª zona" adds 30 min for each zone beyond the third. n.º 9 is read as fixing
  the rest at exactly 24 h away from base (it says "igual a"), displacing n.º 8 there; transport time of n.º 7 is added
  on top in every case away from base. An INAC authorisation of n.º 5 is an optional replacement base.
* DL 27/2006 art. 2 n.º 1: "com mais de seis anos de tempo de serviço docente" may qualify only the holders of
  habilitação própria, or both groups of non-quadro teachers. Both readings are encoded (`scopeReadings_differ`). Under
  the narrow reading, n.º 2 adds nothing for non-quadro qualified teachers; under the wide one it extends the scope.
  Service time is counted in days, a year being 365 days (the text gives no convention).
* DL 113/2006 art. 3: one record per consulted entity; its consultation ends on the day it answers or declines, or at
  the end of the 60 (+ extension) days; the evaluation deadline is 30 days after the last entity's end, plus suspended
  days (n.º 8). An answer given after the deadline does not count (n.º 6).
* DL 160/2006 art. 5 n.º 5: "não inferior a um ano de renda, observados os limites legais" is read as a frame whose
  floor is twelve months of rent, capped by the general legal maximum (a parameter: DL 433/82 was not read here).
* DL 263/2009 art. 22 n.º 2: "por um período mínimo de dois anos" compares the start of service plus two calendar
  years with the entry into force (a parameter: art. 27 is outside this batch).
* Facts left to judgment (gravity of the infraction, "condições de conservação", "devidamente fundamentados",
  "interesse legítimo", fault of the landlord, urgency alleged) are `Bool` inputs.

## Notes (not findings)
* DL 139/2004 art. 18 n.º 10: the commander can only reduce rests longer than 11 h (`no_reduction_at_base`), and the
  jump from 2 to 3 zones raises the minimum rest from 11 h to 14 h (`three_zone_cliff`).
* DL 139/2004 art. 18 n.º 9 fixes 24 h even if the preceding FDP exceeded 24 h, which n.º 6 would forbid; FDP limits
  elsewhere in the act make this practically unreachable, so it is left as a note.
* DL 113/2006 art. 4 n.º 6: with three members and the authority holding two seats, a tie can only arise from an
  abstention; the authority's two experts always prevail when they agree (`authority_prevails`).
* DL 212/2009 art. 4 n.º 2: a contract signed with fewer than 30 days left in the school year cannot satisfy both the
  30-day minimum and expiry at the end of the year (`late_contract_impossible`); read as excluding such contracts.
* DL 36/2006 art. 5 n.º 3 removes j) ii) for food/feed products; l), which covers exactly those products, takes j)'s
  information and is read with that exclusion.
* DL 263/2009 art. 19: the halved collective minimum (1 750 €) is below the singular maximum (3 500 €), so the frames
  overlap (`frames_overlap`).

## Findings
None.

## Left out
DL 139/2004 art. 18 n.º 1, 2, 4 (qualitative duties); the list of offences of DL 36/2006 art. 5 n.º 1 other than
d), f) and j)–n) (kept as an inductive tag); n.º 4 (RJCE reference); DL 113/2006 art. 3 n.º 1, 2, 9 and art. 4 n.º 4,
5, 9–13 (contents, custody, emoluments); DL 263/2009 art. 14 n.º 4–6 (access and fees); DL 212/2009 art. 8 n.º 1, 4.
-/

namespace Law.Acts.Varios.P1981

open Law

/-! ## DL 139/2004 art. 18 (aircrew rest) -/

/-- Inputs for the minimum rest after a flight duty period (minutes). -/
structure RestInput where
  /-- duration of the preceding flight duty period -/
  fdp : Nat
  /-- time zones of longitude difference between start and end of the FDP (totally or partially crossed) -/
  zones : Nat
  outsideBase : Bool
  /-- transport time to and from the place of rest, both ways -/
  transport : Nat
  /-- base rest authorised by the INAC instead of 11 h, if any -/
  inacBase : Option Nat := none
  deriving Repr

/-- Source: DL 139/2004 [decreto] art. 18 n.º 5 a 9 (vigor 1900-01-01). Minimum rest in minutes: 11 h (or the
INAC-authorised base); at least the preceding FDP if longer (n.º 6); ≥ 3 zones: 14 h + 30 min per zone from the 4.ª,
or the FDP if longer (n.º 8); ≥ 6 zones away from base: 24 h (n.º 9); away from base, transport beyond 2 h is added
(n.º 7). -/
def minRest (i : RestInput) : Nat :=
  let base := i.inacBase.getD 660
  let core :=
    if 6 ≤ i.zones && i.outsideBase then 1440
    else if 3 ≤ i.zones then max (840 + 30 * (i.zones - 3)) i.fdp
    else max base i.fdp
  core + (if i.outsideBase && 120 < i.transport then i.transport - 120 else 0)

/-- Source: DL 139/2004 [decreto] art. 18 n.º 10 (vigor 1900-01-01). The commander may reduce a rest by at most 2 h,
not below 11 h, only if the previous rest was not reduced; the reduction is added to the next rest. -/
def reductionAllowed (required reduction : Nat) (prevReduced : Bool) : Bool :=
  !prevReduced && reduction ≤ 120 && 660 + reduction ≤ required

/-- Source: DL 139/2004 [decreto] art. 18 n.º 10 (vigor 1900-01-01). Next rest after a reduction: its own minimum plus
the reduction (and it cannot itself be reduced, since `prevReduced` is then true). -/
def nextRestAfterReduction (nextRequired reduction : Nat) : Nat := nextRequired + reduction

/-- Source: DL 139/2004 [decreto] art. 18 n.º 3 (vigor 1900-01-01). The operator must announce any flight at least 48
hours in advance. -/
def noticeOk (noticeHours : Nat) : Bool := 48 ≤ noticeHours

/-- No lawful reduction ever brings the rest below 11 h. -/
theorem reduction_floor (r red : Nat) (p : Bool) (h : reductionAllowed r red p = true) : 660 ≤ r - red := by
  simp [reductionAllowed] at h; omega

/-- A rest of exactly 11 h cannot be reduced at all. -/
theorem no_reduction_at_base (red : Nat) (p : Bool) (h : 0 < red) : reductionAllowed 660 red p = false := by
  simp [reductionAllowed]; omega

/-- Two consecutive reductions are impossible. -/
theorem no_double_reduction (r red : Nat) : reductionAllowed r red true = false := by simp [reductionAllowed]

/-- The minimum rest is never below 11 h without an INAC authorisation. -/
theorem minRest_ge_base (i : RestInput) (h : i.inacBase = none) : 660 ≤ minRest i := by
  unfold minRest; rw [h]; simp only [Option.getD]
  split <;> (try split) <;> omega

/-- Cliff: a short FDP at base crossing 2 zones needs 11 h, crossing 3 zones 14 h. -/
theorem three_zone_cliff :
    minRest { fdp := 300, zones := 2, outsideBase := false, transport := 0 } = 660 ∧
    minRest { fdp := 300, zones := 3, outsideBase := false, transport := 0 } = 840 := by decide

/-! ## DL 27/2006 art. 2 (scope) -/

/-- A teacher or candidate for the scope of DL 27/2006. -/
structure Teacher where
  inQuadro : Bool
  profQualification : Bool
  habilitacaoPropria : Bool
  serviceDays : Nat
  /-- holder of a professional qualification with approval in a special-education course (art. 36 Lei 46/86) -/
  specialEdCourse : Bool
  deriving Repr

/-- "mais de seis anos" of teaching service (365-day years). -/
def moreThanSixYears (t : Teacher) : Bool := 6 * 365 < t.serviceDays

/-- Source: DL 27/2006 [decreto] art. 2 n.º 1 e 2 (vigor 1900-01-01). Wide reading: the six-year condition qualifies
both qualified and habilitação-própria non-quadro teachers; n.º 2 adds special-education course holders. -/
def inScopeWide (t : Teacher) : Bool :=
  t.inQuadro || ((t.profQualification || t.habilitacaoPropria) && moreThanSixYears t) ||
  (t.profQualification && t.specialEdCourse)

/-- Source: DL 27/2006 [decreto] art. 2 n.º 1 e 2 (vigor 1900-01-01). Narrow reading: the six-year condition qualifies
only holders of habilitação própria; every professionally qualified teacher is covered. -/
def inScopeNarrow (t : Teacher) : Bool :=
  t.inQuadro || t.profQualification || (t.habilitacaoPropria && moreThanSixYears t)

/-- The readings differ for a non-quadro qualified teacher with three years of service. -/
theorem scopeReadings_differ :
    let t : Teacher := ⟨false, true, false, 3 * 365, false⟩
    inScopeNarrow t = true ∧ inScopeWide t = false := by decide

/-- The wide reading is always contained in the narrow one. -/
theorem wide_sub_narrow (t : Teacher) : inScopeWide t = true → inScopeNarrow t = true := by
  cases t with
  | mk q p h s e => cases q <;> cases p <;> cases h <;> cases e <;> simp [inScopeWide, inScopeNarrow]

/-! ## DL 36/2006 (transboundary movements of GMOs) -/

/-- Source: DL 36/2006 [decreto] art. 5 n.º 1 d) e n.º 2 (vigor 2021-07-28). The exporter must send a second
notification when the importing authority has not communicated its decision within 270 days of receipt of the first
notification; days during which complementary information was requested do not count. -/
def secondNotificationDue (daysSinceReceipt suspendedDays : Nat) (decided : Bool) : Bool :=
  !decided && 270 < daysSinceReceipt - suspendedDays

/-- Source: DL 36/2006 [decreto] art. 5 n.º 1 f) (vigor 2021-07-28). Breach if the record of the notification, receipt
and decision is kept for less than five years (dates of the record and of disposal). -/
def recordBreach (recorded disposed : Date) : Bool :=
  disposed < ⟨recorded.y + 5, recorded.m, recorded.d⟩

/-- Intended use of a GMO shipment (art. 5 n.º 1 j)–n)). -/
inductive GmoUse | foodFeedProcessing | contained | release | other
  deriving DecidableEq, Repr

/-- Source: DL 36/2006 [decreto] art. 5 n.º 1 j) a n) e n.º 3 (vigor 2021-07-28). Number of information items the
accompanying document must carry: j) i) and ii) (ii) dropped for food/feed products by n.º 3), plus 2 for l) and m),
plus 4 for n). Omitting any of them is an offence. -/
def requiredItems (u : GmoUse) : Nat :=
  let j := if u == .foodFeedProcessing then 1 else 2
  j + match u with
    | .foodFeedProcessing => 2
    | .contained => 2
    | .release => 4
    | .other => 4

/-- Food/feed shipments carry one item fewer than contained-use shipments, because of n.º 3. -/
theorem foodFeed_lighter : requiredItems .foodFeedProcessing + 1 = requiredItems .contained := by decide

/-- Accessory sanctions of DL 36/2006 art. 7 n.º 1. -/
inductive Accessory36 | lossOfMachines | interdiction | subsidies | tenders | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 36/2006 [decreto] art. 7 n.º 1 e 2 (vigor 2021-07-28). An accessory sanction may be imposed only when the
gravity justifies it; b) to f) last at most two years (24 months) from the final decision; a) has no duration. -/
def accessory36Lawful (s : Accessory36) (gravityJustifies : Bool) (months : Nat) : Bool :=
  gravityJustifies && (s == .lossOfMachines || months ≤ 24)

/-- Source: DL 36/2006 [decreto] art. 7 n.º 3 (vigor 2021-07-28). Restarting the activity requires express
authorisation of the licensing entity, even after the sanction has run out. -/
def mayRestart36 (sanctionEnded expressAuthorisation : Bool) : Bool := sanctionEnded && expressAuthorisation

/-- Who instructs and decides a DL 36/2006 case. -/
inductive Decider36 | inspectingEntity | igaot
  deriving DecidableEq, Repr

/-- Source: DL 36/2006 [decreto] art. 9 (vigor 1900-01-01). Inspecting entities other than police instruct and decide;
infractions detected by police authorities go to the IGAOT. -/
def decider36 (detectedByPolice : Bool) : Decider36 :=
  if detectedByPolice then .igaot else .inspectingEntity

/-! ## DL 113/2006 (food hygiene) -/

/-- Response of one entity consulted on a draft code (day numbers counted from the receipt of the request = 0). -/
structure Consulted where
  /-- reasoned extension (n.º 5), in days; capped at 30 -/
  extension : Nat := 0
  extensionReasoned : Bool := false
  /-- day of the opinion, if any -/
  answered : Option Nat := none
  /-- day on which it informed that it would not give an opinion, if any (n.º 4) -/
  declined : Option Nat := none
  deriving Repr

/-- Source: DL 113/2006 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Opinion deadline: 60 days, extended by at most 30 days
in duly reasoned cases. -/
def opinionDeadline (c : Consulted) : Nat :=
  60 + (if c.extensionReasoned then min c.extension 30 else 0)

/-- Source: DL 113/2006 [corpo] art. 3 n.º 4 (vigor 1900-01-01). A refusal to give an opinion must be communicated within
15 days of receipt of the request. -/
def declineTimely (c : Consulted) : Bool :=
  match c.declined with | some d => d ≤ 15 | none => true

/-- Source: DL 113/2006 [corpo] art. 3 n.º 6 (vigor 1900-01-01). No opinion received within the deadline counts as a
favourable opinion. -/
def deemedFavourable (c : Consulted) : Bool :=
  match c.answered with | some d => opinionDeadline c < d | none => true

/-- End of the consultation of one entity: its answer or refusal, else the end of its deadline. -/
def consultationEnd (c : Consulted) : Nat :=
  match c.answered, c.declined with
  | some a, _ => min a (opinionDeadline c)
  | none, some d => min d (opinionDeadline c)
  | none, none => opinionDeadline c

/-- Source: DL 113/2006 [corpo] art. 3 n.º 7 e 8 (vigor 1900-01-01). The evaluation must be concluded 30 days after the
opinions are received or their deadlines (n.º 4 or 5) expire; suspended days (requests for clarification) are added. -/
def evaluationDeadline (cs : List Consulted) (suspendedDays : Nat) : Nat :=
  (cs.map consultationEnd).foldl max 0 + 30 + suspendedDays

theorem consultationEnd_le (c : Consulted) : consultationEnd c ≤ 90 := by
  have : opinionDeadline c ≤ 90 := by unfold opinionDeadline; split <;> omega
  unfold consultationEnd; split <;> omega

theorem foldl_max_le (l : List Nat) (a b : Nat) (ha : a ≤ b) (h : ∀ x ∈ l, x ≤ b) : l.foldl max a ≤ b := by
  induction l generalizing a with
  | nil => simpa
  | cons x xs ih =>
    simp only [List.foldl]
    apply ih
    · have := h x (by simp); omega
    · intro y hy; exact h y (by simp [hy])

/-- The evaluation is never due later than 120 days after the request, plus suspended days. -/
theorem evaluation_le_120 (cs : List Consulted) (s : Nat) : evaluationDeadline cs s ≤ 120 + s := by
  have : (cs.map consultationEnd).foldl max 0 ≤ 90 :=
    foldl_max_le _ 0 90 (by omega) (by
      intro x hx; simp only [List.mem_map] at hx; obtain ⟨c, _, rfl⟩ := hx; exact consultationEnd_le c)
  unfold evaluationDeadline; omega

/-- Source: DL 113/2006 [corpo] art. 4 n.º 3 (vigor 2008-11-19). The appeal against rejection must be filed within four
hours of the rejection (absolute hour numbers). -/
def appealTimely (rejectionHour filedHour : Nat) : Bool := rejectionHour ≤ filedHour && filedHour ≤ rejectionHour + 4

/-- Source: DL 113/2006 [corpo] art. 4 n.º 8 (vigor 2008-11-19). The junta meets within 24 hours of receipt of the
request; with conservation conditions this may be extended to the 1st working day after the rejection (given as the
last hour of that day). -/
def juntaDeadline (receiptHour endOfFirstWorkingDayAfterRejection : Nat) (conservation : Bool) : Nat :=
  if conservation then max (receiptHour + 24) endOfFirstWorkingDayAfterRejection else receiptHour + 24

/-- Votes in the appeal junta (true = confirm rejection; `none` = abstention). -/
structure JuntaVotes where
  president : Option Bool
  authorityExpert : Option Bool
  appellantExpert : Option Bool
  deriving Repr

/-- Source: DL 113/2006 [corpo] art. 4 n.º 6 e 7 (vigor 2008-11-19). Junta of two experts of the authority (one presides,
with casting vote; neither the inspector) and a veterinarian of the appellant (designated by the authority if the
appellant designates none): majority, the president deciding ties. Returns whether the rejection is confirmed. -/
def juntaDecision (v : JuntaVotes) : Bool :=
  let votes := [v.president, v.authorityExpert, v.appellantExpert]
  let yes := (votes.filter (· == some true)).length
  let no := (votes.filter (· == some false)).length
  if yes > no then true else if no > yes then false else v.president.getD true

/-- Source: DL 113/2006 [corpo] art. 4 n.º 6 a) (vigor 2008-11-19). The inspector who rejected cannot sit as an
authority expert. -/
def juntaCompositionOk (presidentIsInspector expertIsInspector : Bool) : Bool :=
  !presidentIsInspector && !expertIsInspector

/-- When both authority experts vote the same way, they decide, whatever the appellant's expert does. -/
theorem authority_prevails (b : Bool) (x : Option Bool) :
    juntaDecision ⟨some b, some b, x⟩ = b := by
  cases b <;> cases x with
  | none => rfl
  | some c => cases c <;> rfl

/-- Accessory sanctions of DL 113/2006 art. 7 n.º 1. -/
inductive Accessory113 | loss | interdiction | subsidies | fairs | tenders | closure | suspension
  deriving DecidableEq, Repr

/-- Source: DL 113/2006 [corpo] art. 7 n.º 1 e 2 (vigor 1900-01-01). Accessory sanctions are imposed with the coima
according to gravity and fault; b) and following last at most two years (24 months) from res judicata; a) has no
duration. -/
def accessory113Lawful (s : Accessory113) (gravityAndFault : Bool) (months : Nat) : Bool :=
  gravityAndFault && (s == .loss || months ≤ 24)

/-! ## DL 160/2006 art. 5 (licence of use for urban leases) -/

/-- Facts of a lease contract relevant to art. 5. -/
structure Lease where
  nonHabitableSpace : Bool      -- n.º 9 (publicity etc.)
  licenceForPurpose : Bool      -- licence attesting aptitude for the contract's purpose
  builtBeforeRGEU : Bool
  constructionDateDocAttached : Bool
  urgencyAlleged : Bool
  licenceRequestedInTime : Bool
  purposeDiffersFromLicence : Bool
  deriving Repr

/-- Source: DL 160/2006 [corpo] art. 5 n.º 1 a 3 e 9 (vigor 1900-01-01). The building may be leased iff it has a licence
of use for the purpose, or predates the RGEU (with an authentic document of the date attached), or urgency is alleged
and the licence was requested in time; non-habitable spaces are outside the rule. -/
def licenceRequirementMet (l : Lease) : Bool :=
  l.nonHabitableSpace || l.licenceForPurpose || (l.builtBeforeRGEU && l.constructionDateDocAttached) ||
  (l.urgencyAlleged && l.licenceRequestedInTime)

/-- Source: DL 160/2006 [corpo] art. 5 n.º 8 e 9 (vigor 1900-01-01). A lease for a purpose other than the licensed one
is null (outside the n.º 9 spaces). -/
def leaseNull (l : Lease) : Bool := !l.nonHabitableSpace && l.purposeDiffersFromLicence

/-- Source: DL 160/2006 [corpo] art. 5 n.º 5 e 7 (vigor 1900-01-01). The landlord is liable to a coima (and the tenant
may terminate with damages) when the requirement is breached by the landlord's fault, unless the lack of licence is
due to a delay not imputable to him. -/
def landlordLiable (l : Lease) (landlordFault delayNotImputable : Bool) : Bool :=
  !licenceRequirementMet l && landlordFault && !delayNotImputable

/-- Source: DL 160/2006 [corpo] art. 5 n.º 5 (vigor 1900-01-01). Coima frame: not below one year of rent (12 × monthly
rent), within the general legal maximum `legalMax` (DL 433/82, a parameter). Returns (min, max). -/
def leaseCoimaFrame (monthlyRent legalMax : Cents) : Cents × Cents := (min (12 * monthlyRent) legalMax, legalMax)

/-- When a year of rent exceeds the legal maximum the frame collapses to that maximum. -/
theorem frame_collapses (r m : Cents) (h : m < 12 * r) : leaseCoimaFrame r m = (m, m) := by
  unfold Cents at *
  simp only [leaseCoimaFrame, Prod.mk.injEq, and_true]
  exact Int.min_eq_right (Int.le_of_lt h)

/-! ## DL 173/2007 art. 10 -/

/-- Publication date of DL 173/2007 (DR n.º 88/2007, 2007-05-08). -/
def pub173 : Date := ⟨2007, 5, 8⟩

/-- Source: DL 173/2007 [corpo] art. 10 (vigor 1900-01-01). In force 30 days after publication. -/
def entry173 : Date := pub173.addDays 30

theorem entry173_date : entry173 = ⟨2007, 6, 7⟩ := by decide +kernel

/-! ## DL 10/2007 art. 2 -/

/-- Purposes of a product relevant to DL 10/2007. -/
structure Product where
  ludic : Bool
  /-- youngest age (years) of the intended users -/
  youngestUserAge : Nat
  forSleepRelaxHygieneFeedingSucking : Bool
  forChildren : Bool
  deriving Repr

/-- Source: DL 10/2007 [decreto] art. 2 b) (vigor 1900-01-01). Toy: designed or clearly intended for play by children
under 14. -/
def isToy (p : Product) : Bool := p.ludic && p.youngestUserAge < 14

/-- Source: DL 10/2007 [decreto] art. 2 a) (vigor 1900-01-01). Childcare article: any product for children's sleep,
relaxation, hygiene, feeding or sucking. -/
def isChildcare (p : Product) : Bool := p.forChildren && p.forSleepRelaxHygieneFeedingSucking

/-! ## DL 167/2008 (compensation for services of general interest) -/

/-- Source: DL 167/2008 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Excess or deficit is repaid or paid within 30 days of
the end of the contract period (day numbers). -/
def settlementDeadline (periodEnd : Nat) : Nat := periodEnd + 30

/-- Source: DL 167/2008 [corpo] art. 10 n.º 2 e 3 (vigor 1900-01-01). The excess or deficit may be carried over to the
next period iff it does not exceed 10 % of the annual compensation, the same contract continues and the IGF gave a
prior opinion. -/
def mayCarryOver (gap annualComp : Cents) (contractContinues igfOpinion : Bool) : Bool :=
  decide (100 * gap.natAbs ≤ 10 * annualComp.natAbs) && contractContinues && igfOpinion

/-- Last day of quarter `q` (1–4). -/
def quarterEnd (y q : Nat) : Date :=
  match q with | 1 => ⟨y, 3, 31⟩ | 2 => ⟨y, 6, 30⟩ | 3 => ⟨y, 9, 30⟩ | _ => ⟨y, 12, 31⟩

/-- Source: DL 167/2008 [corpo] art. 13 (vigor 1900-01-01). Transitional payment of the compensation: within 30 days of
the end of each quarter; for the 4th quarter by the end of the complementary period (`complementaryEnd`), which may
not go beyond 30 days after the start of the year. -/
def quarterPaymentDeadline (y q : Nat) (complementaryEnd : Date) : Date :=
  if q < 4 then (quarterEnd y q).addDays 30
  else
    let cap := (Date.mk (y + 1) 1 1).addDays 30
    if complementaryEnd ≤ cap then complementaryEnd else cap

theorem q3_and_q4_cap :
    quarterPaymentDeadline 2009 3 ⟨2010, 3, 1⟩ = ⟨2009, 10, 30⟩ ∧
    quarterPaymentDeadline 2009 4 ⟨2010, 3, 1⟩ = ⟨2010, 1, 31⟩ := by decide +kernel

/-! ## DL 212/2009 (AEC technicians) -/

/-- Source: DL 212/2009 [corpo] art. 4 n.º 2 (vigor 1900-01-01). A fixed-term contract lasts at least 30 days and
expires at the end of the school year: lawful iff at least 30 days remain (day numbers). -/
def aecContractLawful (start schoolYearEnd : Nat) : Bool := start + 30 ≤ schoolYearEnd

/-- A contract starting with fewer than 30 days left cannot meet both rules. -/
theorem late_contract_impossible (s e : Nat) (h : e < s + 30) : aecContractLawful s e = false := by
  simp [aecContractLawful]; omega

/-- Source: DL 212/2009 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Applications within the three working days after the
offer is published (`wday` = working-day predicate on day numbers). -/
def applicationLastDay (wday : Nat → Bool) (published : Nat) : Nat := Law.Prazos.addC wday published 3

/-- Source: DL 212/2009 [corpo] art. 7 n.º 3 (vigor 1900-01-01). The ranking list is a recruitment reserve (until the end
of the school year) iff it holds more qualified candidates than advertised vacancies. -/
def isReserve (qualifiedCandidates vacancies : Nat) : Bool := vacancies < qualifiedCandidates

/-- Source: DL 212/2009 [corpo] art. 8 n.º 2 e 3 (vigor 2015-08-25). Acceptance by electronic means within the two
working days after the communication; otherwise the placement passes to the next ranked candidate. -/
def acceptanceLastDay (wday : Nat → Bool) (communicated : Nat) : Nat := Law.Prazos.addC wday communicated 2

/-- Source: DL 212/2009 [corpo] art. 8 n.º 3 (vigor 2015-08-25). Whether the placement passes to the next candidate. -/
def passesToNext (wday : Nat → Bool) (communicated : Nat) (acceptedOn : Option Nat) : Bool :=
  match acceptedOn with
  | some d => acceptanceLastDay wday communicated < d
  | none => true

/-- Source: DL 212/2009 [corpo] art. 9 n.º 1 a 3 (vigor 1900-01-01). Documents are due within 10 working days of the
placement, extendable on a reasoned request by up to 10 more working days; otherwise acceptance is void (art. 8 n.º
3 applies). -/
def documentsLastDay (wday : Nat → Bool) (placed : Nat) (extension : Nat) (extensionAuthorised : Bool) : Nat :=
  Law.Prazos.addC wday placed (10 + if extensionAuthorised then min extension 10 else 0)

/-- Source: DL 212/2009 [corpo] art. 9 n.º 4 (vigor 1900-01-01). Documents a) and b) are dispensed if the worker held the
same functions in the municipality in the previous or current school year, they are in the file, and the interruption
since the last day of pay did not exceed 180 working days. -/
def docsABDispensed (sameFunctionsRecently inFile : Bool) (interruptionWorkingDays : Nat) : Bool :=
  sameFunctionsRecently && inFile && interruptionWorkingDays ≤ 180

/-- The document deadline never exceeds 20 working days. -/
theorem documents_cap (w : Nat → Bool) (p e : Nat) (a : Bool) :
    documentsLastDay w p e a ≤ Law.Prazos.addC w p 20 := by
  unfold documentsLastDay
  apply Law.Prazos.addC_mono_k
  split <;> omega

/-! ## DL 263/2009 (coastal VTS) -/

/-- A vessel (lengths in cm). -/
structure Vessel where
  stateVessel : Bool       -- Marinha, AMN, GNR (n.º 3)
  grossTonnage : Nat
  dangerousGoods : Bool
  passengers : Bool
  fishing : Bool
  recreational : Bool
  length : Nat
  /-- length of a towing combination (tug + tow), if towing -/
  towLength : Option Nat
  deriving Repr

/-- Source: DL 263/2009 [corpo] art. 7 (vigor 1900-01-01). Subject to the mainland coastal VTS: ≥ 300 GT, or dangerous or
polluting goods, passengers, fishing or recreational craft of ≥ 24 m, towing combinations > 100 m; never State vessels. -/
def subjectToVTS (v : Vessel) : Bool :=
  !v.stateVessel &&
  (300 ≤ v.grossTonnage || v.dangerousGoods || v.passengers ||
   ((v.fishing || v.recreational) && 2400 ≤ v.length) ||
   (match v.towLength with | some l => 10000 < l | none => false))

theorem state_never_subject (v : Vessel) (h : v.stateVessel = true) : subjectToVTS v = false := by
  simp [subjectToVTS, h]

/-- Source: DL 263/2009 [corpo] art. 14 n.º 2 e 3 (vigor 1900-01-01). Image and VHF records are kept for 30 days; records
of incidents needed for proceedings are kept beyond. Whether a record may be erased on day `today`. -/
def mayErase (recordedDay today : Nat) (neededForProceedings : Bool) : Bool :=
  !neededForProceedings && recordedDay + 30 < today

/-- Source: DL 263/2009 [corpo] art. 19 n.º 1 e 2 (vigor 1900-01-01). Coima frame (cents) for breach of art. 8 or of
art. 10 n.º 3: 350–3 500 € for individuals, 3 500–35 000 € for legal persons; halved for negligence or attempt. -/
def vtsFrame (legalPerson negligenceOrAttempt : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := if legalPerson then (350000, 3500000) else (35000, 350000)
  if negligenceOrAttempt then (lo / 2, hi / 2) else (lo, hi)

theorem frames_overlap : (vtsFrame true true).1 < (vtsFrame false false).2 := by decide

/-- Source: DL 263/2009 [corpo] art. 20 (vigor 1900-01-01). Split of the proceeds, in percent: entity raising the
report, instructing entity, State. -/
def proceedsSplit : Nat × Nat × Nat := (15, 25, 60)

theorem split_total : proceedsSplit.1 + proceedsSplit.2.1 + proceedsSplit.2.2 = 100 := by decide

/-- Source: DL 263/2009 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Ports already with a VTS send the draft regulation
within 30 days of the entry into force (a parameter). -/
def portProposalDeadline (entry : Date) : Date := entry.addDays 30

/-- Source: DL 263/2009 [corpo] art. 22 n.º 2 (vigor 1900-01-01). Operators with at least two years of service as VTS
operators at the entry into force are automatically certified (still asking the ANCTM for the declaration, n.º 3). -/
def autoCertified (serviceStart entry : Date) : Bool :=
  decide ((⟨serviceStart.y + 2, serviceStart.m, serviceStart.d⟩ : Date) ≤ entry)

end Law.Acts.Varios.P1981
