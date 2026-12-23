import Law.Common
import Law.Prazos.Counting

/-!
# DL 112/2017 — inland aquatic resources (pesca em águas interiores), batch 013

## Articles formalized (all [decreto])
* art. 3 — the definitions that carry a decidable test: t)/u) lentic vs lotic water (dam height 2 m),
  m)/n) partial vs total emptying (minimum operating level, bottom-outlet level).
* art. 9 — permitted gear, number of rods (2; 3 in carp fishing; 1 in salmonid waters), hooks per rod,
  carp-fishing hook gap ≥ 8 mm, landing aids.
* art. 12 — identification label (≥ 10 × 5 cm), two buoys (≥ 30 cm) per net or per caçada, ZPP exception,
  forfeiture eligibility.
* art. 17 — didactic / technical / scientific capture authorisation: ≤ 12 months, decision in 45 days, report
  within 30 days of the term, bar on a new authorisation, automatic renewal after the report.
* art. 19 — emptying of water bodies: minimum lead times (6 months / 3 months / 30 days), ICNF reply periods
  (45 / 30 / 15 days), tacit approval only in case c), emergency exception, 3-month execution report.
* art. 23, 24 — MMIN opinions: 30 days with tacit favourable opinion; approval valid five years.
* art. 27 — restocking: eligible entities, binding APA opinion, decision 45 days, report 30 days, bar.
* art. 28 — fish releases: cumulative conditions, decision 15 days, report 30 days after the competition, bar.
* art. 29 — prohibitions on holding / trading aquatic species, exceptions of n.os 3–4, five-day grace for
  professional catches, documentary conditions of n.os 5, 7, 8.
* art. 30 — import / export authorisation requested three months ahead.
* art. 33 — exclusive fishing in private waters: signage condition, number within 30 days, report by 31 March.
* art. 34 — ZPL: APA opinion dispensable after 40 days, concession for 5 or 10 years, licences required.
* art. 35 — size limits of conceded ZPL (15 km lotic / 80 ha lentic, + 2 km per tributary), exemptions,
  half-river option above 100 m width.
* art. 37 — transfer protocol 10 to 20 years.
* art. 38 — daily quotas reserved (≤ 75 %, ≤ 50 %, ≥ 25 %).
* art. 39 — 30-day public consultation, grounds for summary rejection.
* art. 40 — managing-entity deadlines (31 January; sign removal within 15 days).
* art. 41 — when a ZPL takes effect; fee within 30 days; signage within six months.
* art. 43 — renewal conditions; request at least six months before term.
* art. 46 — exclusive fishing for competitions: eligible entities, maximum durations (30 / 3 / 5 days),
  30-day request lead, 5-day edital lead, 30-day statistics, bar.
* art. 48 — documents to be carried, 48 hours to present them, exceptions by reference to art. 47.
* art. 53 — non-resident licence: holders, validity 7 days / 30 days / calendar year.
* art. 57 — special licence for a fixed fishery: pre-1963 existence, location, 90-day decision, fee within
  10 days, efficacy tied to the water-use title, signage.

## Modelling choices and readings
* Day-counted periods are on a plain day index (`Nat`): the deadline of an n-day period starting on day `s`
  is `s + n` (start day excluded). Month and year periods use `Law.Prazos.addMonths` (CC 279 c) convention).
* Heights and levels are in centimetres, lengths in metres, areas in m² (1 ha = 10 000 m²); 2 m = 200 cm.
* Art. 9 n.º 2 vs n.º 3: in salmonid waters the one-rod rule of n.º 3 is read as the special rule and governs
  carp fishing too (`salmonid_overrides_carp`).
* Art. 35 n.º 1 "podendo incluir 2 km de cada um dos seus afluentes" is read as additional to the 15 km / 80 ha
  of the main body (`zplWithinLimits` takes the tributary lengths separately).
* Art. 34 n.º 2: the APA opinion is due within 30 days of the request; the final decision may be taken
  without it only once 40 days have passed since the request.
* Art. 53 n.º 2: a 7- / 30-day licence is read as covering its start day, so its last day is start + 6 / + 29;
  the annual licence runs to 31 December of its year ("ano civil").
* Judgment calls (habitat suitability, "motivos de interesse público", "conhecimento técnico") are `Bool` inputs.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Notes (not findings)
* Art. 17 n.os 5 and 8: the report is due only "Findo o período de validade" and automatic renewal comes "após
  receção do relatório", so a multi-year activity always has at least one day uncovered between expiry and
  renewal (`art17_renewal_gap`) unless the report is accepted early. A drafting slip of timing, not a rule
  conflict: ICNF can accept the report on the expiry day in practice.
* Art. 19 n.º 4: tacit approval exists only for case c); for a)/b) silence has no effect. Deliberate.
* Art. 34 n.º 2 leaves a 10-day window (days 31–40 after the request) in which the APA is late but the
  decision still cannot be taken without it (`apa_late_window`). Deliberate grace period.
* Art. 48 n.º 3 exempts the cases of art. 47 b)–d) from the whole of n.º 1, including the identity document.
* Art. 3 t)/u) define lentic/lotic by dam height only; an undammed lake is lentic by enumeration.

## Findings
None.

## Left out
Pure definitions without a test (most of art. 3), portaria/deliberation powers (art. 9 n.º 10, art. 19 n.º 8,
art. 27 n.º 11, art. 34 n.os 8–9, art. 46 n.os 5 and 10, art. 57 n.º 6 amount), forms and submission channels.
-/

namespace Law.Acts.DL_112_2017.P013

open Law
open Law.Prazos (mesesAntes)

/-! ## Art. 3 — lentic / lotic, partial / total emptying -/

/-- Source: DL 112/2017 [decreto] art. 3 t) (vigor 1900-01-01). A body dammed by an infrastructure higher than
2 m (200 cm) is lentic. -/
def dammedLentic (damHeightCm : Nat) : Bool := damHeightCm > 200

/-- Source: DL 112/2017 [decreto] art. 3 u) (vigor 1900-01-01). A river stretch dammed by an infrastructure
of height ≤ 2 m (200 cm) remains lotic. -/
def dammedLotic (damHeightCm : Nat) : Bool := damHeightCm ≤ 200

/-- Every dammed stretch is exactly one of lentic / lotic: no gap, no overlap at 2 m. -/
theorem dammed_lentic_xor_lotic (h : Nat) : dammedLentic h = !dammedLotic h := by
  unfold dammedLentic dammedLotic
  by_cases hh : h > 200 <;> simp [hh] <;> omega

inductive Emptying | noEmptying | partialEmptying | totalEmptying
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 3 m), n) (vigor 1900-01-01). Classification of an abnormal level
reduction: total if the level reaches or goes below the bottom outlet; partial if it goes below the minimum
operating level without reaching the bottom outlet. `abnormal` = not from normal operation. -/
def emptyingClass (abnormal : Bool) (level minOp bottom : Nat) : Emptying :=
  if !abnormal then .noEmptying
  else if level ≤ bottom then .totalEmptying
  else if level < minOp then .partialEmptying
  else .noEmptying

/-- Every abnormal level below the minimum operating level is classified (partial or total): m) and n)
leave no gap below the minimum operating level. -/
theorem emptying_below_min_classified (level minOp bottom : Nat) (hl : level < minOp) :
    emptyingClass true level minOp bottom ≠ .noEmptying := by
  unfold emptyingClass
  by_cases h : level ≤ bottom <;> simp [h, hl]

/-! ## Art. 9 — gear of recreational and sport fishing -/

inductive Target | fish | crayfish
  deriving DecidableEq, Repr

inductive Gear | rod | camaroeiro | balanca | manual | other
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Rod for fish; camaroeiro, balança/ratel
or hand capture for freshwater crayfish. -/
def gearAllowed : Target → Gear → Bool
  | .fish, .rod => true
  | .crayfish, .camaroeiro | .crayfish, .balanca | .crayfish, .manual => true
  | _, _ => false

/-- Source: DL 112/2017 [decreto] art. 9 n.os 2, 3 (vigor 1900-01-01). Maximum rods in simultaneous use:
2, or 3 in carp fishing; only 1 in salmonid waters. -/
def maxRods (salmonidWaters carpFishing : Bool) : Nat :=
  if salmonidWaters then 1 else if carpFishing then 3 else 2

/-- In salmonid waters carp fishing gets one rod, not three. -/
theorem salmonid_overrides_carp : maxRods true true = 1 := rfl

theorem maxRods_le_three (s c : Bool) : maxRods s c ≤ 3 := by
  cases s <;> cases c <;> decide

/-- Source: DL 112/2017 [decreto] art. 9 n.º 5 (vigor 1900-01-01). One hook per rod, unless an artificial
lure is used (then more hooks or a treble are allowed). -/
def hooksOk (artificialLure : Bool) (hooks : Nat) : Bool := artificialLure || hooks ≤ 1

/-- Source: DL 112/2017 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Permitted landing aids: camaroeiro,
barbless gaff, holding pliers; other specific aids only in carp fishing. -/
def landingAidOk (carpFishing isCamaroeiro isBarblessGaff isPliers : Bool) : Bool :=
  carpFishing || isCamaroeiro || isBarblessGaff || isPliers

/-- Source: DL 112/2017 [decreto] art. 9 n.º 8 b) (vigor 1900-01-01). Carp-fishing hooks: gap between point
and shank not under 8 mm (in tenths of a millimetre: ≥ 80). -/
def carpHookOk (gapTenthMm : Nat) : Bool := gapTenthMm ≥ 80

/-! ## Art. 12 — identification and marking of professional gear -/

/-- Source: DL 112/2017 [decreto] art. 12 n.º 1 c), d) (vigor 1900-01-01). Label of resistant material,
at least 10 cm long and 5 cm wide (in mm: 100 × 50), legible and uncovered. -/
def labelOk (resistant legible uncovered : Bool) (lengthMm widthMm : Nat) : Bool :=
  resistant && legible && uncovered && lengthMm ≥ 100 && widthMm ≥ 50

/-- Source: DL 112/2017 [decreto] art. 12 n.º 2 a)–d) (vigor 1900-01-01). Marking of gill nets in free
waters: two spherical surface buoys (one per end of the net, or of the caçada when nets act together), each
of diameter ≥ 30 cm (300 mm) with the fisher's number visible above water. -/
def buoysOk (buoys : Nat) (spherical numberVisible : Bool) (diameterMm : Nat) : Bool :=
  buoys == 2 && spherical && numberVisible && diameterMm ≥ 300

/-- Source: DL 112/2017 [decreto] art. 12 n.os 1–3 (vigor 1900-01-01). Compliance of professional gear: in
a ZPP the management plan's system applies (input `zppPlanOk`); in free waters the label is required, and
gill nets also need the buoys. -/
def gearMarkingOk (inZPP zppPlanOk isGillNet labelOk' buoysOk' : Bool) : Bool :=
  if inZPP then zppPlanOk else labelOk' && (!isGillNet || buoysOk')

/-- Source: DL 112/2017 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Professional gear may (discretion) be
declared forfeit to the State if abandoned, or not identified / marked as required. -/
def forfeitable (abandoned markingOk : Bool) : Bool := abandoned || !markingOk

/-! ## Art. 17 — didactic, technical or scientific capture -/

/-- Source: DL 112/2017 [decreto] art. 17 n.º 2 (vigor 1900-01-01). Maximum validity of the credential:
12 months. -/
def art17MaxValidityMonths : Nat := 12

/-- Source: DL 112/2017 [decreto] art. 17 n.º 2 (vigor 1900-01-01). A credential issued on `issue` and
expiring on `expiry` respects the 12-month maximum. -/
def art17ValidityOk (issue expiry : Date) : Bool :=
  decide (expiry ≤ Law.Prazos.addMonths issue art17MaxValidityMonths)

/-- Source: DL 112/2017 [decreto] art. 17 n.º 4 (vigor 1900-01-01). Decision on the request within 45 days
(day index of the deadline). -/
def art17DecisionDeadline (request : Nat) : Nat := request + 45

/-- Source: DL 112/2017 [decreto] art. 17 n.º 5 (vigor 1900-01-01). The report is sent after the end of
validity and within 30 days of it: day `r` is timely iff `expiry < r ≤ expiry + 30`. -/
def art17ReportTimely (expiry r : Nat) : Bool := expiry < r && r ≤ expiry + 30

/-- Source: DL 112/2017 [decreto] art. 17 n.º 6 (vigor 1900-01-01). A new authorisation is barred while a
report is overdue and not regularised (late report delivered together with a justification of the delay). -/
def art17NewAuthBarred (reportOverdue lateReportDelivered justified : Bool) : Bool :=
  reportOverdue && !(lateReportDelivered && justified)

/-- Source: DL 112/2017 [decreto] art. 17 n.º 8 (vigor 1900-01-01). Automatic renewal for activities lasting
more than one year with unchanged conditions, effective after receipt of the report (day `r`). -/
def art17AutoRenewal (overOneYear unchanged reportReceived : Bool) : Bool :=
  overOneYear && unchanged && reportReceived

/-- Expiry on day `e`; renewal (after a timely report on day `r`) starts at `r`: day `e + 1` … `r` is
uncovered, at least one day. -/
theorem art17_renewal_gap (e r : Nat) (h : art17ReportTimely e r = true) : e < r := by
  simp [art17ReportTimely] at h; omega

/-! ## Art. 19 — emptying of water bodies -/

/-- Art. 19 n.º 2 categories: a) total emptying of classified public-service reservoirs or of reservoirs of
large dams; b) other reservoir emptyings; c) partial or total emptying of ditches, canals, other bodies. -/
inductive EmptyCase | a | b | c
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 19 n.º 2 (vigor 2017-09-07). Category of an emptying. -/
def emptyCase (isReservoir total classifiedOrLargeDam : Bool) : EmptyCase :=
  if isReservoir then (if total && classifiedOrLargeDam then .a else .b) else .c

/-- Source: DL 112/2017 [decreto] art. 19 n.º 2 (vigor 2017-09-07). Latest date for submitting the proposal
of measures before an emptying starting on `start`: 6 months (a), 3 months (b) before; for c) see
`art19LeadDaysC` (30 days). Returns `none` for c). -/
def art19LeadMonths : EmptyCase → Option Nat
  | .a => some 6
  | .b => some 3
  | .c => none

/-- Source: DL 112/2017 [decreto] art. 19 n.º 2 c) (vigor 2017-09-07). Lead time in days for case c). -/
def art19LeadDaysC : Nat := 30

/-- Source: DL 112/2017 [decreto] art. 19 n.º 2 (vigor 2017-09-07); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. A proposal submitted on `proposal` for an emptying starting on
`start` respects the minimum lead (for c) in day indices `pDay`, `sDay`). -/
def art19ProposalTimely (k : EmptyCase) (proposal start : Date) (pDay sDay : Nat) : Bool :=
  match art19LeadMonths k with
  | some n => decide (proposal ≤ mesesAntes start n)
  | none => pDay + art19LeadDaysC ≤ sDay

/-- Proposal on 31 August for 28 February: the last day was 28 August. -/
example : art19ProposalTimely .a ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ 0 0 = false := by decide

/-- Source: DL 112/2017 [decreto] art. 19 n.º 3 (vigor 2017-09-07). ICNF reply period from the proposal:
45 (a), 30 (b), 15 (c) days. -/
def art19ReplyDays : EmptyCase → Nat
  | .a => 45
  | .b => 30
  | .c => 15

/-- Source: DL 112/2017 [decreto] art. 19 n.º 4 (vigor 2017-09-07). Tacit approval if ICNF has not replied
by the deadline, only in case c). -/
def art19TacitApproval (k : EmptyCase) (proposalDay today : Nat) (replied : Bool) : Bool :=
  k == .c && !replied && proposalDay + art19ReplyDays k < today

/-- Source: DL 112/2017 [decreto] art. 19 n.º 5 (vigor 2017-09-07). In an emergency where the n.º 2 lead
cannot be met, the communication is owed as soon as possible with written justification and the measures
adopted; otherwise the n.º 2 lead applies. -/
def art19CommunicationOk (emergency leadImpossible timely asSoonAsPossible justified : Bool) : Bool :=
  if emergency && leadImpossible then asSoonAsPossible && justified else timely

/-- Source: DL 112/2017 [decreto] art. 19 n.º 6 (vigor 2017-09-07). Execution report due three months after
completion of the emptying and of the measures. -/
def art19ReportDeadline (completion : Date) : Date := Law.Prazos.addMonths completion 3

/-- Silence never approves outside case c). -/
theorem art19_no_tacit_ab (k : EmptyCase) (hk : k ≠ .c) (p t : Nat) (r : Bool) :
    art19TacitApproval k p t r = false := by
  cases k <;> simp_all [art19TacitApproval]

/-- In case c) the ICNF reply period (15 days) ends before the earliest emptying start (30 days). -/
theorem art19_c_reply_before_start (p : Nat) :
    p + art19ReplyDays .c < p + art19LeadDaysC := by simp [art19ReplyDays, art19LeadDaysC]

/-! ## Art. 23, 24 — minimisation measures (MMIN) -/

/-- Source: DL 112/2017 [decreto] art. 23 n.º 2 (vigor 1900-01-01). In water-use title procedures the ICNF
opinion is due in 30 days; absent by then, it is presumed favourable. Outcome on day `today`:
`some true` favourable, `some false` unfavourable, `none` pending. -/
def art23Opinion (requestDay today : Nat) (issued : Option Bool) : Option Bool :=
  match issued with
  | some v => some v
  | none => if requestDay + 30 < today then some true else none

/-- Source: DL 112/2017 [decreto] art. 23 n.º 5 (vigor 1900-01-01). Approval of the MMIN valid five years:
a new approval is needed if works have not started by then. -/
def art23NeedsNewApproval (approval worksStart : Date) (started : Bool) (today : Date) : Bool :=
  let limit := Law.Prazos.addMonths approval 60
  if started then decide (limit < worksStart) else decide (limit < today)

/-- Source: DL 112/2017 [decreto] art. 24 n.os 3, 4 (vigor 1900-01-01). Changes to the MMIN projects need
ICNF approval before execution; opinion due in 30 days, silence equals a favourable opinion. -/
def art24ChangeApproved (requestDay today : Nat) (issued : Option Bool) : Bool :=
  match issued with
  | some v => v
  | none => requestDay + 30 < today

/-! ## Art. 27 — restocking -/

inductive RestockEntity | icnf | zplManager | privateExclusive | scientific | aiaProject | other
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 27 n.os 1, 4 (vigor 1900-01-01). ICNF restocks itself; it may
authorise the entities of n.º 4 a)–d) only. -/
def restockEligible : RestockEntity → Bool
  | .other => false
  | _ => true

/-- Source: DL 112/2017 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Binding APA opinion needed in drinking-
water bodies, bathing waters and reservoirs with significant annual oscillation or classed as sensitive. -/
def restockNeedsAPA (drinkingWater bathing reservoirOscillatingOrSensitive : Bool) : Bool :=
  drinkingWater || bathing || reservoirOscillatingOrSensitive

/-- Source: DL 112/2017 [decreto] art. 27 n.os 7, 8 (vigor 1900-01-01). Decision within 45 days of the
request; report within 30 days of the restocking (day indices). -/
def art27Deadlines (request restocking : Nat) : Nat × Nat := (request + 45, restocking + 30)

/-- Source: DL 112/2017 [decreto] art. 27 n.º 9 (vigor 1900-01-01). New authorisation barred until the
overdue report is delivered with a justification. -/
def art27NewAuthBarred (reportOverdue lateReportDelivered justified : Bool) : Bool :=
  reportOverdue && !(lateReportDelivered && justified)

/-! ## Art. 28 — releases (largadas) -/

/-- Source: DL 112/2017 [decreto] art. 28 n.os 1–3 (vigor 1900-01-01). A release may be authorised only for
a sport-fishing competition, where it reduces effort on native species without significant impact, and
if the cumulative conditions of n.º 2 a)–c) and the specimen conditions of n.º 3 hold. -/
def releaseAuthorisable (forCompetition reducesEffort noSignificantImpact
    siteRetainsAndNotNativeHabitat selectiveMethods geneticOk
    speciesAuthorised legalSize fromHealthyAuthorisedUnit : Bool) : Bool :=
  forCompetition && reducesEffort && noSignificantImpact &&
  siteRetainsAndNotNativeHabitat && selectiveMethods && geneticOk &&
  speciesAuthorised && legalSize && fromHealthyAuthorisedUnit

/-- Source: DL 112/2017 [decreto] art. 28 n.os 4, 5 (vigor 1900-01-01). Decision within 15 days of the
request; report within 30 days of the competition date (day indices). -/
def art28Deadlines (request competition : Nat) : Nat × Nat := (request + 15, competition + 30)

/-- Source: DL 112/2017 [decreto] art. 28 n.º 6 (vigor 1900-01-01). New authorisation barred until the
overdue report is delivered with a justification. -/
def art28NewAuthBarred (reportOverdue lateReportDelivered justified : Bool) : Bool :=
  reportOverdue && !(lateReportDelivered && justified)

/-- A release outside a competition is never authorisable. -/
theorem release_needs_competition (a b c d e f g h : Bool) :
    releaseAuthorisable false a b c d e f g h = false := rfl

/-! ## Art. 29 — holding, trade, transport, display -/

/-- Facts about a specimen and its holder relevant to art. 29. -/
structure Holding where
  fishingAuthorisedSpecies : Bool  -- species fishable under the art. 4 portaria
  mustBeReturned : Bool            -- art. 8 n.º 2 b)
  sizeAuthorised : Bool
  inSeason : Bool
  daysAfterSeasonEnd : Nat         -- days since the season end in the water body of capture (if out of season)
  professionalCatch : Bool
  alive : Bool
  returnForbidden : Bool           -- species whose return to the water is forbidden
  -- n.º 3 exceptions (each already including its documentary condition)
  aquacultureDocumented : Bool
  processingDocumented : Bool
  scientificDocumented : Bool
  emptyingArt19 : Bool
  restockingDocumented : Bool
  -- n.º 4 exceptions (n.º 1 only)
  deadAbroadDocumented : Bool
  importedDocumented : Bool

/-- Source: DL 112/2017 [decreto] art. 29 n.º 1 a)–d) (vigor 1900-01-01). Grounds of n.º 1; d) spares
professional catches during the five days after the season end. -/
def n1Ground (h : Holding) : Bool :=
  !h.fishingAuthorisedSpecies || h.mustBeReturned || !h.sizeAuthorised ||
  (!h.inSeason && !(h.professionalCatch && h.daysAfterSeasonEnd ≤ 5))

/-- Source: DL 112/2017 [decreto] art. 29 n.os 1–4 (vigor 1900-01-01). Holding is prohibited if a n.º 1
ground applies and no n.º 3 / n.º 4 exception applies, or if live specimens of a species whose return is
forbidden are held (n.º 2) and no n.º 3 exception applies. -/
def holdingProhibited (h : Holding) : Bool :=
  let ex3 := h.aquacultureDocumented || h.processingDocumented || h.scientificDocumented ||
             h.emptyingArt19 || h.restockingDocumented
  let ex4 := h.deadAbroadDocumented || h.importedDocumented
  (n1Ground h && !ex3 && !ex4) || (h.alive && h.returnForbidden && !ex3)

/-- Source: DL 112/2017 [decreto] art. 29 n.º 5 (vigor 1900-01-01). Professional catches may be held, sold,
displayed or transported only with the professional licence, the relevant-species licence if applicable,
the ZPP special licence if caught in a ZPP, and proof of origin by the holder. -/
def professionalCatchDocsOk (proLicence relevantNeeded relevantLicence inZPP zppLicence originProved : Bool) :
    Bool :=
  proLicence && (!relevantNeeded || relevantLicence) && (!inZPP || zppLicence) && originProved

/-- Source: DL 112/2017 [decreto] art. 29 n.os 7, 8 (vigor 1900-01-01). Recreational catches: from a ZPL,
held and transported only with that ZPL's special licence; relevant species only with their special licence. -/
def recreationalHoldingOk (fromZPL zplLicence relevantSpecies relevantLicence : Bool) : Bool :=
  (!fromZPL || zplLicence) && (!relevantSpecies || relevantLicence)

/-- Out of season, day 1–5 after the end: a professional catch escapes n.º 1 d), a recreational one does not. -/
theorem art29_grace_professional_only (h : Holding)
    (h1 : h.fishingAuthorisedSpecies = true) (h2 : h.mustBeReturned = false) (h3 : h.sizeAuthorised = true)
    (h4 : h.inSeason = false) (h5 : h.daysAfterSeasonEnd ≤ 5) :
    n1Ground h = !h.professionalCatch := by
  unfold n1Ground; rw [h1, h2, h3, h4]
  cases hp : h.professionalCatch <;> simp [h5]

/-! ## Art. 30 — import / export -/

/-- Source: DL 112/2017 [decreto] art. 30 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The import/export authorisation is requested three months before
the operation. -/
def art30Timely (request operation : Date) : Bool :=
  decide (request ≤ mesesAntes operation 3)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : art30Timely ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

/-! ## Art. 33 — exclusive fishing in private waters -/

/-- Source: DL 112/2017 [decreto] art. 33 n.os 1, 3 (vigor 1900-01-01). The exclusive depends on prior
signage (annex II model); the communication carries cartography, APA declaration and title documents. -/
def privateExclusiveEffective (signed cartography apaDeclaration titleDocs : Bool) : Bool :=
  signed && cartography && apaDeclaration && titleDocs

/-- Source: DL 112/2017 [decreto] art. 33 n.º 2 (vigor 1900-01-01). ICNF assigns the sign number within
30 days of the communication (day index). -/
def art33NumberDeadline (communication : Nat) : Nat := communication + 30

/-- Source: DL 112/2017 [decreto] art. 33 n.º 5 (vigor 1900-01-01). Annual report on year `y - 1` due by
31 March of year `y`. -/
def art33ReportDue (y : Nat) : Date := ⟨y, 3, 31⟩

/-! ## Art. 34 — ZPL general rules -/

/-- Source: DL 112/2017 [decreto] art. 34 n.º 2 (vigor 1900-01-01). The final decision may dispense with the
binding APA opinion only if the APA, asked on day `ask` to issue it within 30 days, has not done so 40 days
after the request. -/
def zplDecisionWithoutAPA (ask today : Nat) (apaIssued : Bool) : Bool :=
  !apaIssued && ask + 40 ≤ today

/-- APA late (more than 30 days) yet the decision cannot dispense with it: days 31–39 after the request. -/
theorem apa_late_window (ask d : Nat) (_late : 30 < d) (h2 : d < 40) :
    zplDecisionWithoutAPA ask (ask + d) false = false := by
  simp [zplDecisionWithoutAPA]; omega

/-- Source: DL 112/2017 [decreto] art. 34 n.º 3 (vigor 1900-01-01). Concession period: 5 or 10 years
(renewable). -/
def zplConcessionYearsOk (years : Nat) : Bool := years == 5 || years == 10

/-- Source: DL 112/2017 [decreto] art. 34 n.º 5 (vigor 1900-01-01). A municipality may request a ZPL partly
outside its territory only with the prior favourable opinion of each competent municipality. -/
def municipalZplOk (partlyOutside favourableOpinions : Bool) : Bool :=
  !partlyOutside || favourableOpinions

/-- Source: DL 112/2017 [decreto] art. 34 n.º 6 (vigor 1900-01-01). Fishing in a ZPL only for holders of a
general recreational licence and the ZPL special licence. -/
def zplFishingAllowed (generalLicence specialLicence : Bool) : Bool := generalLicence && specialLicence

/-! ## Art. 35 — size of conceded ZPL -/

/-- Source: DL 112/2017 [decreto] art. 35 n.os 1, 3 (vigor 1900-01-01). Conceded ZPL: up to 15 km (15 000 m)
along the axis in lotic waters, or 80 ha (800 000 m²) at NPA in lentic waters, plus up to 2 km (2 000 m) of
each tributary; ZPL created by ICNF or requested by municipalities have no size limit. -/
def zplWithinLimits (icnfOrMunicipal lotic : Bool) (mainSize : Nat) (tributaries : List Nat) : Bool :=
  icnfOrMunicipal ||
  ((if lotic then mainSize ≤ 15000 else mainSize ≤ 800000) && tributaries.all (· ≤ 2000))

/-- Source: DL 112/2017 [decreto] art. 35 n.os 2, 3 (vigor 1900-01-01). Conceded ZPL are one continuous stretch
or area, except those created by ICNF or requested by municipalities, which may span distinct bodies. -/
def zplContinuityOk (icnfOrMunicipal continuous : Bool) : Bool := icnfOrMunicipal || continuous

/-- Source: DL 112/2017 [decreto] art. 35 n.º 4 (vigor 1900-01-01). A ZPL may cover only one bank-to-axis
half of a lotic water body only if its width exceeds 100 m. -/
def halfRiverAllowed (lotic : Bool) (widthM : Nat) : Bool := lotic && widthM > 100

/-- A lotic ZPL over 15 km is admissible only if created by ICNF or requested by a municipality. -/
theorem zpl_over_15km_needs_public (pub : Bool) (len : Nat) (ts : List Nat) (h : 15000 < len)
    (ok : zplWithinLimits pub true len ts = true) : pub = true := by
  cases pub
  · simp [zplWithinLimits] at ok; omega
  · rfl

/-! ## Art. 37 — transfer protocol -/

/-- Source: DL 112/2017 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Protocol of at least 10 and at most 20
years. -/
def protocolYearsOk (years : Nat) : Bool := 10 ≤ years && years ≤ 20

/-! ## Art. 38 — reserved daily quotas -/

inductive ZplManager | anglerAssoc | municipality | tourism | other
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 38 n.os 1–3 (vigor 1900-01-01). Reserved daily quota (in percent):
angler associations ≤ 75 % for members; municipalities ≤ 50 % for local anglers; tourism operators ≥ 25 %
for local anglers. -/
def quotaOk : ZplManager → Nat → Bool
  | .anglerAssoc, q => q ≤ 75
  | .municipality, q => q ≤ 50
  | .tourism, q => 25 ≤ q && q ≤ 100
  | .other, q => q ≤ 100

/-- Tourism managers must reserve local anglers a share; the other two may reserve none. -/
theorem tourism_must_reserve : quotaOk .tourism 0 = false ∧ quotaOk .anglerAssoc 0 = true ∧
    quotaOk .municipality 0 = true := by decide

/-! ## Art. 39 — creation procedure -/

/-- Source: DL 112/2017 [decreto] art. 39 n.º 4 (vigor 1900-01-01). Public consultation of 30 consecutive
days from day `start`; last day included. -/
def consultationEnd (start : Nat) : Nat := start + 30

/-- Source: DL 112/2017 [decreto] art. 39 n.º 6 (vigor 1900-01-01). Summary rejection if requirements fail,
the applicant owes the State or ICNF, or for duly reasoned public interest. -/
def summaryRejection (requirementsMet debts publicInterest : Bool) : Bool :=
  !requirementsMet || debts || publicInterest

/-! ## Art. 40, 41 — managing entities, start of activity -/

/-- Source: DL 112/2017 [decreto] art. 40 c), d) (vigor 1900-01-01). Results of year `y - 1` and the annual
fee are due by 31 January of year `y`. -/
def art40AnnualDue (y : Nat) : Date := ⟨y, 1, 31⟩

/-- Source: DL 112/2017 [decreto] art. 40 g) (vigor 1900-01-01). Signs removed within 15 days of the end of
the concession (day index). -/
def signRemovalDeadline (concessionEnd : Nat) : Nat := concessionEnd + 15

/-- Source: DL 112/2017 [decreto] art. 41 n.º 1 (vigor 1900-01-01). A ZPL takes effect with its signage and,
if conceded, after payment of the annual fee. -/
def zplEffective (conceded signed feePaid : Bool) : Bool := signed && (!conceded || feePaid)

/-- Source: DL 112/2017 [decreto] art. 41 n.os 2, 3 (vigor 1900-01-01). From the publication of the creation
order (day `pub`, date `pubDate`): fee for the first year in full within 30 days; signage within six months. -/
def art41Deadlines (pub : Nat) (pubDate : Date) : Nat × Date :=
  (pub + 30, Law.Prazos.addMonths pubDate 6)

/-- A paid-up conceded ZPL still has no effect until signed. -/
theorem zpl_needs_signage (c p : Bool) : zplEffective c false p = false := rfl

/-! ## Art. 43 — renewal -/

/-- Source: DL 112/2017 [decreto] art. 43 n.os 1, 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Renewal requires the fee paid, a favourable APA opinion and
public consultation, and a request filed at least six months before the term. -/
def renewalOk (feePaid apaFavourable consulted : Bool) (request term : Date) : Bool :=
  feePaid && apaFavourable && consulted && decide (request ≤ mesesAntes term 6)

/-! ## Art. 46 — exclusive fishing for competitions -/

inductive CompEntity | federation | municipality | fishingAssoc | tourism | anglerAssoc | training
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 46 n.os 1, 2 (vigor 1900-01-01). Maximum duration in days:
30 (federations, a), 3 (b, c, d), 5 (e, f). -/
def compMaxDays : CompEntity → Nat
  | .federation => 30
  | .municipality | .fishingAssoc | .tourism => 3
  | .anglerAssoc | .training => 5

/-- Source: DL 112/2017 [decreto] art. 46 n.os 2–4 (vigor 1900-01-01). Request at least 30 days before the
start, edital at least 5 days before, duration within the maximum (day indices). -/
def compExclusiveOk (e : CompEntity) (request edital start days : Nat) (docsOk : Bool) : Bool :=
  docsOk && request + 30 ≤ start && edital + 5 ≤ start && days ≤ compMaxDays e

/-- Source: DL 112/2017 [decreto] art. 46 n.os 8, 9 (vigor 1900-01-01). Statistics due within 30 days of
the competition; new exclusives barred until the missing data are sent. -/
def compNewExclusiveBarred (competitionEnd today : Nat) (statsSent : Bool) : Bool :=
  !statsSent && competitionEnd + 30 < today

/-- Source: DL 112/2017 [decreto] art. 46 n.º 7 (vigor 1900-01-01). During a competition only participants
may fish in the delimited places. -/
def compFishingAllowed (duringCompetition inDelimitedPlace participant : Bool) : Bool :=
  !(duringCompetition && inDelimitedPlace) || participant

theorem compMaxDays_le_30 (e : CompEntity) : compMaxDays e ≤ 30 := by cases e <;> decide

/-! ## Art. 48 — documents -/

/-- Source: DL 112/2017 [decreto] art. 48 n.os 1–3 (vigor 1900-01-01). On demand, a fisher without the
licence(s), ID and plan documents is in breach only if he does not present them to the agent within 48 hours;
the cases of art. 47 b)–d) (crayfish recreational, art. 17 capture, fishing parks) are exempt. -/
def art48Breach (exemptArt47bcd carried : Bool) (hoursToPresent : Option Nat) : Bool :=
  !exemptArt47bcd && !carried &&
  (match hoursToPresent with
   | some h => 48 < h
   | none => true)

/-! ## Art. 53 — non-resident licence -/

inductive NRValidity | days7 | days30 | calendarYear
  deriving DecidableEq, Repr

/-- Source: DL 112/2017 [decreto] art. 53 n.os 1, 2 (vigor 1900-01-01). Holders: non-residents and accredited
diplomatic/consular staff; validity 7 days, 30 days or one calendar year. Last valid day for a licence starting
on `start`. -/
def nrLastDay (start : Date) : NRValidity → Date
  | .days7 => Date.addDays start 6
  | .days30 => Date.addDays start 29
  | .calendarYear => ⟨start.y, 12, 31⟩

/-- Source: DL 112/2017 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Eligibility for the non-resident licence. -/
def nrEligible (nonResident diplomatAccredited : Bool) : Bool := nonResident || diplomatAccredited

/-! ## Art. 57 — fixed fisheries -/

/-- Source: DL 112/2017 [decreto] art. 57 n.os 1, 3 (vigor 1900-01-01). The special licence requires a water-
use title, proof that the fishery existed on 1 January 1963 (and was exploited before), and a location in a ZPP
or in free waters where professional fishing is allowed. -/
def fixedFisheryEligible (hasTURH : Bool) (firstExisted : Date) (exploitedBefore1963 inZPP proFreeWaters : Bool) :
    Bool :=
  hasTURH && decide (firstExisted ≤ ⟨1963, 1, 1⟩) && exploitedBefore1963 && (inZPP || proFreeWaters)

/-- Source: DL 112/2017 [decreto] art. 57 n.os 4, 6 (vigor 1900-01-01). Decision within 90 days; fee paid
within 10 days of notification (day indices). -/
def art57Deadlines (application notification : Nat) : Nat × Nat := (application + 90, notification + 10)

/-- Source: DL 112/2017 [decreto] art. 57 n.os 7, 8 (vigor 1900-01-01). Fishing at the fixed fishery requires
an effective licence (valid water-use title) and the signage of annex II. -/
def fixedFisheryMayFish (licence turhValid signed : Bool) : Bool := licence && turhValid && signed

/-- A fishery built after 1 January 1963 never qualifies. -/
theorem fixed_fishery_post1963 (t : Bool) (d : Date) (h : (⟨1963, 1, 1⟩ : Date) < d) (a b c : Bool) :
    fixedFisheryEligible t d a b c = false := by
  have : ¬ d ≤ ⟨1963, 1, 1⟩ := by
    show ¬ d.key ≤ Date.key ⟨1963, 1, 1⟩
    have h' : Date.key ⟨1963, 1, 1⟩ < d.key := h
    omega
  simp [fixedFisheryEligible, this]

end Law.Acts.DL_112_2017.P013
