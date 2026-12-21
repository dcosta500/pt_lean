import Law.Common

/-!
# Azores technical and financial cooperation with parishes (DLR 6/2024/A), batch 007

## Articles formalized
DLR 6/2024/A arts. 10 (rate and euro caps of the direct contribution), 11 (parish seats; proportional split in
multi-purpose buildings), 12 (majorations), 15 (40 % advance), 16 (application period), 19 n.º 2 (opinion
deadlines), 24 n.º 2 (50-point threshold), 28 n.º 1 (approval by 31 March), 30 n.os 1 and 4, 31 n.º 4 (communication
and draft-agreement deadlines), 38 (one-year extension), 44 (monitoring committee; two-thirds election), 45 n.º 2
(annual report deadline), 46 n.º 6 (exceptional cooperation up to 100 %), 49 and 50 (regulation, forms and portal
deadlines), 51 n.os 2 and 3 (2024 transitional rules).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Amounts `eligible * rate` are in 10⁻⁵ cent and are compared
  with `cap * 100000`; nothing is rounded because the statute does not say how.
* Art. 10: the granted base rate is a decision ("pode atingir até") and is an input; the rule clamps it to the
  ceiling of the competence area and the result to the euro cap. Art. 10 n.º 2 raises the euro cap to € 500 000 only
  for alíneas b) and c) and only for "investimentos de interesse público regional" (a `Bool` input); the rate ceiling
  is unchanged.
* Art. 11 n.º 1 (seats, art. 4 n.º 1 f), read from the DB) has its own ceiling (85 %, € 250 000), above the € 100 000
  of art. 10 n.º 1 a) for parish-competence projects (`seat_cap_exceeds_parish_cap`). Art. 11 n.º 2 "dividido
  proporcionalmente": the criterion of proportion is not given; the parish's share is an input fraction, and the
  division is floor division (an assumption).
* Art. 12: "majorados em 15 %" read as percentage points added to the base rate, then clamped by n.º 2 to the
  limits of arts. 10 and 11 (both the rate ceiling and the euro cap). So a project already at its ceiling rate gains
  nothing from majorations (`majoration_noop_at_ceiling`); for art. 10 n.º 1 b) (100 %) majorations can only help a
  base rate below 100 %. Alíneas b) and c) are exclusive by island; Corvo is not in the list of alínea b), so it
  falls under alínea c) and needs the despacho parameters (`corvo_needs_parameters`). Total majoration ≤ 50 points
  (`majoration_le_50`). Alternative reading (majoration as a % of the amount) not modelled; with the n.º 2 clamp it
  has the same ceiling behaviour.
* Art. 15 n.º 2: up to 40 % of the contracted amount after publication of the agreement; the rest only against proof
  of expenditure (a `Bool`). Proof is read as unlocking the whole remainder (no proportionality is stated).
* Art. 16: "decorre até 15 de fevereiro" (no start date given): an application of year `y` is on time iff filed in
  year `y` on or before 15 February. Art. 51 n.º 2 a) replaces this in 2024 by 30 days after the entry into force of
  the art. 49 n.º 1 regulation (an input date). The ordinary 2024 date had passed before publication
  (2024-08-08, DB header) (`ordinary_2024_deadline_before_publication`).
* Art. 19 n.º 2, art. 30 n.º 4: working days are modelled as indices on a working-day calendar (holidays not
  modelled). Arts. 30 n.º 1, 31 n.º 4, 49, 50: "dias" without "úteis" counted as calendar days (`Date.addDays`);
  the general counting rules of other acts were not read and are not applied.
* Art. 24 n.º 2: a score ≥ 50 on 0-100 forces a positive opinion; below 50 the article fixes nothing (left open).
* Art. 38: "prorrogado por um ano, contado da data de conclusão prevista" = same day and month one year later
  (a 29 February date gives 29 February of a non-leap year; not normalised). The despacho and the size/nature
  assessment are a `Bool` input.
* Art. 44: committee of 2 + 1 + 1 + 1 = 5; the cooperation department holds 2 seats and the chair, not a majority
  (`committee_department_not_majority`). Two-thirds "dos deputados em efetividade de funções" read as
  `3 * votes ≥ 2 * inOffice`.
* Art. 46 n.º 6: up to 100 % "do montante global a investir", set by resolution. Whether the euro caps of art. 10
  still apply via n.º 2 ("aplica-se o disposto no presente diploma") is not said; the two readings differ above
  € 350 000 (`exceptional_readings_differ`). Note only: n.º 6 is the specific rule and the capped reading is not
  forced by the text.
* Art. 49/50: deadlines computed from publication 2024-08-08 and entry into force 2024-08-09 (art. 53, read from the
  DB: day after publication). The portal deadline (art. 50) falls after the regulation deadline (art. 49 n.º 1),
  which is consistent with art. 51 n.º 2 b) providing for an unavailable portal (`portal_deadline_after_regulation`).
* Art. 51 n.º 3: maximum execution 2025-06-30 for non-multiannual 2024 applications. Whether art. 38's one-year
  extension can go beyond it is not said; readings differ (`execution_2024_readings_differ`). Note only.

## Findings
* Art. 28 n.º 1 (depends on the reading): «Até ao dia 31 de março de cada ano» is not adapted by the
  2024 transitional rule (art. 51 n.º 2 shifts only the application deadline). If it is the 31 March
  of the application year, the 2024 approval deadline (2024-03-31) precedes the act's publication
  (`approval_2024_deadline_before_publication`), so it cannot be met. If it is the 31 March that
  follows the application (2025-03-31), the deadline can be met and the defect disappears: even the
  worst-case communication + draft-agreement path (15 + 30 days) ends 2025-05-15, about six weeks
  before the art. 51 n.º 3 execution limit (`path_2024_worst_case`).

## Left out
Art. 15 n.º 1, art. 19 n.os 1, 3, 4, art. 24 n.os 1, 3 to 6 (criteria weights left to each department), art. 28
n.º 2, art. 30 n.os 2, 3, art. 31 n.os 1 to 3, art. 44 n.º 1, art. 45 n.º 1, art. 46 n.os 1 to 5, 7, art. 51 n.os 1
and 2 b): competence and content of documents, no decidable condition.
-/

namespace Law.Acts.DLR_6_2024_A.P007

open Law

/-! ## Art. 10 — rate ceilings and euro caps -/

/-- Competence area of the project (art. 10 n.º 1 a) to c)). -/
inductive Competence | parish | regional | joint
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Maximum rate of eligible expenditure per area. -/
def maxRate : Competence → Rate
  | .parish => 85000
  | .regional => 100000
  | .joint => 85000

/-- Source: DLR 6/2024/A [corpo] art. 10 n.º 2 (vigor 1900-01-01). Euro cap per area, raised to € 500 000 for
alíneas b) and c) when the investment is of regional public interest. -/
def cap (c : Competence) (regionalPublicInterest : Bool) : Cents :=
  match c with
  | .parish => 10000000
  | .regional => if regionalPublicInterest then 50000000 else 35000000
  | .joint => if regionalPublicInterest then 50000000 else 25000000

/-- Clamp a rate to `[0, ceiling]`. -/
def clampRate (r ceiling : Rate) : Rate := max 0 (min r ceiling)

/-- Source: DLR 6/2024/A [corpo] art. 10 n.º 1 (vigor 1900-01-01). Direct contribution (10⁻⁵ cent) for a granted
base rate: rate clamped to the area ceiling, amount clamped to the euro cap. -/
def art10Support (c : Competence) (pi : Bool) (eligible : Cents) (baseRate : Rate) : Int :=
  min (eligible * clampRate baseRate (maxRate c)) (cap c pi * 100000)

/-! ## Art. 11 — parish seats -/

/-- Source: DLR 6/2024/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Seat projects (art. 4 n.º 1 f)): rate ceiling 85 %. -/
def seatMaxRate : Rate := 85000

/-- Source: DLR 6/2024/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Seat projects: euro cap € 250 000. -/
def seatCap : Cents := 25000000

/-- Source: DLR 6/2024/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). In a multi-purpose building only the parish's
proportional share of the global cost is supported (share criterion is an input; floor division). -/
def seatEligibleShare (globalCost : Cents) (parishPart totalParts : Nat) : Cents :=
  if totalParts = 0 then 0 else globalCost * parishPart / totalParts

/-- Source: DLR 6/2024/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Seat contribution (10⁻⁵ cent). -/
def seatSupport (eligible : Cents) (baseRate : Rate) : Int :=
  min (eligible * clampRate baseRate seatMaxRate) (seatCap * 100000)

/-! ## Art. 12 — majorations -/

inductive Island | santaMaria | saoMiguel | terceira | graciosa | saoJorge | pico | faial | flores | corvo
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/A [corpo] art. 12 n.º 1 b) (vigor 1900-01-01). Islands with the automatic 15 % majoration. -/
def listedIsland : Island → Bool
  | .santaMaria | .graciosa | .saoJorge | .pico | .faial | .flores => true
  | _ => false

structure MajorationFacts where
  parishesInvolved : Nat
  island : Island
  /-- alínea c): meets the economic and social parameters set by despacho -/
  meetsDespachoParameters : Bool
  /-- alínea d): area defined as of regional interest -/
  regionalInterestArea : Bool

/-- Source: DLR 6/2024/A [corpo] art. 12 n.º 1 (vigor 1900-01-01). Majoration in milli-percent points:
a) 15 if more than one parish; b) 15 on the listed islands, else c) 15 if the despacho parameters are met;
d) 20 for areas of regional interest. -/
def majoration (f : MajorationFacts) : Rate :=
  (if f.parishesInvolved > 1 then 15000 else 0)
  + (if listedIsland f.island then 15000 else if f.meetsDespachoParameters then 15000 else 0)
  + (if f.regionalInterestArea then 20000 else 0)

/-- Kind of project: general (art. 10) or parish seat (art. 11). -/
inductive Project | general (c : Competence) (pi : Bool) | seat
  deriving DecidableEq, Repr

/-- Source: DLR 6/2024/A [corpo] art. 12 n.º 2 (vigor 1900-01-01). Majorations are cumulative up to the limits of
arts. 10 and 11: base rate plus majoration, then the article's own clamps. -/
def supportWithMajoration (p : Project) (eligible : Cents) (baseRate : Rate) (f : MajorationFacts) : Int :=
  match p with
  | .general c pi => art10Support c pi eligible (baseRate + majoration f)
  | .seat => seatSupport eligible (baseRate + majoration f)

theorem majoration_nonneg (f : MajorationFacts) : 0 ≤ majoration f := by
  unfold majoration; repeat' split
  all_goals decide

theorem majoration_le_50 (f : MajorationFacts) : majoration f ≤ 50000 := by
  unfold majoration; repeat' split
  all_goals decide

/-- Corvo is not in alínea b): a single-parish Corvo project outside a regional-interest area gets no majoration
unless the despacho parameters of alínea c) are met. -/
theorem corvo_needs_parameters :
    majoration ⟨1, .corvo, false, false⟩ = 0 ∧ majoration ⟨1, .flores, false, false⟩ = 15000 := by decide +kernel

/-- Whatever the majorations, the contribution never exceeds the euro cap of arts. 10/11. -/
theorem support_le_cap (p : Project) (e : Cents) (r : Rate) (f : MajorationFacts) :
    supportWithMajoration p e r f ≤
      (match p with | .general c pi => cap c pi | .seat => seatCap) * 100000 := by
  cases p <;> exact Int.min_le_right _ _

/-- A project whose base rate already reaches its ceiling gains nothing from majorations. -/
theorem majoration_noop_at_ceiling (c : Competence) (pi : Bool) (e : Cents) (r : Rate) (f : MajorationFacts)
    (h : maxRate c ≤ r) :
    supportWithMajoration (.general c pi) e r f = art10Support c pi e r := by
  have h0 := majoration_nonneg f
  simp only [supportWithMajoration, art10Support, clampRate]
  unfold Rate at *
  have h1 : min (r + majoration f) (maxRate c) = maxRate c := by omega
  have h2 : min r (maxRate c) = maxRate c := by omega
  rw [h1, h2]

/-- The seat cap (art. 11) is higher than the parish-competence cap (art. 10 n.º 1 a)): at € 300 000 eligible
and the maximum rate, a seat gets € 250 000 and a parish-competence project € 100 000. -/
theorem seat_cap_exceeds_parish_cap :
    seatSupport 30000000 85000 = 25000000 * 100000 ∧
    art10Support .parish true 30000000 85000 = 10000000 * 100000 := by decide +kernel

/-- Art. 10 n.º 2 does not reach parish-competence projects: the cap is the same with or without regional public
interest. -/
theorem public_interest_irrelevant_for_parish (e : Cents) (r : Rate) :
    art10Support .parish true e r = art10Support .parish false e r := rfl

/-- At the 85 % ceiling the € 100 000 parish cap binds from € 117 647,06 of eligible expenditure. -/
theorem parish_cap_binds (e : Cents) (h : 11764706 ≤ e) :
    art10Support .parish false e 85000 = 10000000 * 100000 := by
  have hc : clampRate 85000 (maxRate .parish) = 85000 := by decide +kernel
  simp only [art10Support, hc, cap]
  unfold Cents at *; omega

/-! ## Art. 15 — advance -/

/-- Source: DLR 6/2024/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). Maximum cumulative transfer (10⁻⁵ cent):
nothing before publication of the agreement, up to 40 % after it, the remainder against proof of expenditure. -/
def maxTransfer (contracted : Cents) (agreementPublished proofOfExpenditure : Bool) : Int :=
  if !agreementPublished then 0
  else if proofOfExpenditure then contracted * 100000
  else contracted * 40000

/-! ## Arts. 16, 28, 51 n.º 2 a) — application period and approval -/

/-- Source: DLR 6/2024/A [corpo] art. 51 n.º 2 a) (vigor 1900-01-01). 2024: applications until 30 days after the
entry into force of the art. 49 n.º 1 regulation. -/
def applicationDeadline (year : Nat) (regulationInForce : Date) : Date :=
  if year = 2024 then regulationInForce.addDays 30 else ⟨year, 2, 15⟩

/-- Source: DLR 6/2024/A [corpo] art. 16 (vigor 1900-01-01). An application of year `year` is on time iff filed in
that year on or before the deadline (15 February; art. 51 n.º 2 a) for 2024). -/
def applicationOnTime (year : Nat) (regulationInForce filed : Date) : Prop :=
  filed.y = year ∧ filed ≤ applicationDeadline year regulationInForce

/-- Source: DLR 6/2024/A [corpo] art. 28 n.º 1 (vigor 1900-01-01). Approval by the Conselho do Governo Regional
until 31 March of each year. -/
def approvalDeadline (year : Nat) : Date := ⟨year, 3, 31⟩

/-- Publication date of DLR 6/2024/A (DB header). -/
def publication : Date := ⟨2024, 8, 8⟩

/-- Source: DLR 6/2024/A [corpo] art. 53 (vigor 1900-01-01). Entry into force: the day after publication. -/
def entryIntoForce : Date := publication.addDays 1

theorem entryIntoForce_eq : entryIntoForce = ⟨2024, 8, 9⟩ := by decide +kernel

theorem ordinary_2024_deadline_before_publication : (⟨2024, 2, 15⟩ : Date) < publication := by decide +kernel

/-- Finding (depends on the reading): if art. 28 n.º 1 means the 31 March of the application year,
the 2024 approval deadline precedes publication. If it means the following 31 March, it does not
(`path_2024_worst_case`). -/
theorem approval_2024_deadline_before_publication : approvalDeadline 2024 < publication := by decide +kernel

/-- Ordinary years: 44 calendar days (45 in a leap year) between the application and approval deadlines, within
which art. 19 n.º 2 allows up to 20 working days for opinions. -/
theorem ordinary_window :
    (approvalDeadline 2025).toDays - (Date.toDays ⟨2025, 2, 15⟩) = 44 ∧
    (approvalDeadline 2028).toDays - (Date.toDays ⟨2028, 2, 15⟩) = 45 := by decide +kernel

/-! ## Art. 19 n.º 2, art. 24 n.º 2 — opinions -/

/-- Source: DLR 6/2024/A [corpo] art. 19 n.º 2 (vigor 1900-01-01). On working-day indices: the opinion request is
due within 5 working days of submission, the opinion within 15 working days of the request. -/
def opinionTimely (submitted requested delivered : Nat) : Prop :=
  submitted ≤ requested ∧ requested ≤ submitted + 5 ∧ requested ≤ delivered ∧ delivered ≤ requested + 15

theorem opinion_within_20_working_days (s r d : Nat) (h : opinionTimely s r d) : d ≤ s + 20 := by
  unfold opinionTimely at h; omega

/-- Source: DLR 6/2024/A [corpo] art. 24 n.º 2 (vigor 1900-01-01). A score of at least 50 on 0-100 forces a
positive opinion (below 50 the article is silent). -/
def opinionMustBePositive (score : Nat) : Bool := score ≤ 100 && 50 ≤ score

/-! ## Arts. 30, 31 — communication and draft agreement -/

/-- Source: DLR 6/2024/A [corpo] art. 30 n.º 1 (vigor 1900-01-01). Communication of the decision within 15 days of
publication of the resolution. -/
def communicationDeadline (resolutionPublished : Date) : Date := resolutionPublished.addDays 15

/-- Source: DLR 6/2024/A [corpo] art. 30 n.º 4 (vigor 1900-01-01). Hearing of the interested parties: 5 working
days (working-day indices). -/
def hearingEnds (hearingStart : Nat) : Nat := hearingStart + 5

/-- Source: DLR 6/2024/A [corpo] art. 31 n.º 4 (vigor 1900-01-01). Draft agreement presented within 30 days of the
approval communication. -/
def draftDeadline (communicated : Date) : Date := communicated.addDays 30

/-! ## Art. 38, art. 51 n.º 3 — execution period -/

/-- Source: DLR 6/2024/A [corpo] art. 38 (vigor 1900-01-01). Completion date, extended by one year from the
planned date if the despacho grants it. -/
def completionDeadline (planned : Date) (extensionGranted : Bool) : Date :=
  if extensionGranted then ⟨planned.y + 1, planned.m, planned.d⟩ else planned

/-- Source: DLR 6/2024/A [corpo] art. 51 n.º 3 (vigor 1900-01-01). Maximum execution date for non-multiannual
applications filed in 2024. -/
def maxExecution2024 : Date := ⟨2025, 6, 30⟩

/-- Strict reading: art. 51 n.º 3 caps the art. 38 extension. -/
def completion2024Strict (planned : Date) (ext : Bool) : Date :=
  let d := completionDeadline planned ext
  if d ≤ maxExecution2024 then d else maxExecution2024

theorem execution_2024_readings_differ :
    completionDeadline maxExecution2024 true = ⟨2026, 6, 30⟩ ∧
    completion2024Strict maxExecution2024 true = ⟨2025, 6, 30⟩ := by decide +kernel

/-- If 2024 applications are approved on 2025-03-31 (published that day), the worst-case communication and
draft-agreement deadlines end on 2025-05-15, before the art. 51 n.º 3 limit. -/
theorem path_2024_worst_case :
    draftDeadline (communicationDeadline (approvalDeadline 2025)) = ⟨2025, 5, 15⟩ ∧
    draftDeadline (communicationDeadline (approvalDeadline 2025)) < maxExecution2024 := by decide +kernel

/-! ## Art. 44 — monitoring committee -/

/-- Source: DLR 6/2024/A [corpo] art. 44 n.º 2 (vigor 1900-01-01). Seats: cooperation department 2 (one chairs),
finance 1, ANAFRE 1, Assembly 1. -/
def committeeSeats : Nat := 2 + 1 + 1 + 1

/-- Source: DLR 6/2024/A [corpo] art. 44 n.º 2 (vigor 1900-01-01). The Assembly representative is elected by
two thirds of the deputies in office. -/
def electedByTwoThirds (votes inOffice : Nat) : Bool := 2 * inOffice ≤ 3 * votes

theorem committee_department_not_majority : committeeSeats = 5 ∧ 2 * 2 < committeeSeats := by decide +kernel

/-! ## Art. 45 — annual report -/

/-- Source: DLR 6/2024/A [corpo] art. 45 n.º 2 (vigor 1900-01-01). Report on year `y` sent to the Assembly by
31 March of `y + 1`. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 3, 31⟩

/-! ## Art. 46 — exceptional cooperation -/

/-- Source: DLR 6/2024/A [corpo] art. 46 n.º 6 (vigor 1900-01-01). Exceptional contribution (10⁻⁵ cent): rate set
by resolution, up to 100 % of the global amount. -/
def exceptionalSupport (globalAmount : Cents) (resolutionRate : Rate) : Int :=
  globalAmount * clampRate resolutionRate 100000

/-- If the art. 10 caps were also applied (via n.º 2), a € 600 000 regional-competence repair at 100 % would be cut
to € 350 000. -/
theorem exceptional_readings_differ :
    exceptionalSupport 60000000 100000 = 60000000 * 100000 ∧
    art10Support .regional false 60000000 100000 = 35000000 * 100000 := by decide +kernel

/-! ## Arts. 49, 50 — regulation, forms, portal -/

/-- Source: DLR 6/2024/A [corpo] art. 49 n.º 1 (vigor 1900-01-01). Implementing acts within 30 days of publication. -/
def regulationDeadline : Date := publication.addDays 30

/-- Source: DLR 6/2024/A [corpo] art. 49 n.º 2 (vigor 1900-01-01). Forms and panel model within 15 days of entry
into force. -/
def formsDeadline : Date := entryIntoForce.addDays 15

/-- Source: DLR 6/2024/A [corpo] art. 50 (vigor 1900-01-01). Portal available within 30 days of entry into force. -/
def portalDeadline : Date := entryIntoForce.addDays 30

theorem portal_deadline_after_regulation :
    regulationDeadline = ⟨2024, 9, 7⟩ ∧ formsDeadline = ⟨2024, 8, 24⟩ ∧ portalDeadline = ⟨2024, 9, 8⟩ ∧
    regulationDeadline < portalDeadline := by decide +kernel

/-- If the regulation enters into force on its art. 49 n.º 1 deadline, 2024 applications run until 2024-10-07. -/
theorem applications_2024_if_regulation_on_time :
    applicationDeadline 2024 regulationDeadline = ⟨2024, 10, 7⟩ := by decide +kernel

end Law.Acts.DLR_6_2024_A.P007
