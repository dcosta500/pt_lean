import Law.Common

/-!
# Lei n.º 12/2009 (tissues and cells of human origin) — batch 007

## Articles formalized
Context `decreto`: 6 (inspection interval, triggers, competent authority), 8 (traceability:
register and 30-year retention), 8-D (10 working-day updates of the EU Compendium), 10 (30-year retention of records,
annual report), 14 (qualifications of the responsible person, delegation), 26 (reports to the Commission),
27 (classification of contra-ordenações, reincidence, negligence/attempt), 28 (coima frames), 31 (split of coima
proceeds), 32 n.º 3 (at least 50 % of fee revenue to public banks), 34 (transitional periods).
Triaged: none (empty `results/triage/Lei_12_2009_007.jsonl`).

## Modelling choices and readings
* Money in cents (`Law.Cents`), shares in milli-percent (`Law.Rate`).
* "N anos" periods use `addYears` (same day and month; last day of the month if it does not exist); "12 meses" uses
  `addMonths` with the same rule. The deadline day counts. The statute does not say how periods are counted.
* Working days ("dias úteis", art. 8-D n.º 2 and art. 34 n.º 2): Monday to Friday and not a holiday; the holiday
  calendar is an input (`isHoliday`). The count starts on the day after the trigger.
* Art. 26: "antes de 7 de Abril de 2009" is strict; "de três em três anos" is read as the same day every three years
  after the first deadline (report k is due before 7 April of 2009 + 3k). This is a reading.
* Art. 34 n.º 1: "data da publicação" is 2009-03-26 (DR n.º 60/2009 header shown by the DB). Both periods expired
  long ago (12 months: 2010-03-26); the rule is formalized because it is a dated deadline, but it is spent.
* Art. 27/28: the infractions are an enum, one constructor per alínea (grouped numbers of one article in one
  constructor). Where art. 28 gives no minimum ("até"), the minimum is the general minimum of the RGCO, taken as a
  parameter `generalMin` (not read in this session). Art. 27 n.º 5: negligence and attempt halve both limits.
* Art. 27 n.º 3 l) / n.º 4 aa): reincidence is modelled as Bool inputs "a leve was committed in the last six months"
  and "a grave was committed in the last five years". A leve that becomes grave by reincidence is not escalated again
  by n.º 4 aa) (it is a new grave infraction of type l), not a repeated grave): a reading.
* Art. 6 n.º 7 / art. 14 n.º 5: reproductive cells and embryonic stem cells handled within PMA or gamete preservation
  go to the CNPMA (with IGAS) and to a separate diploma; everything else to the ASST.

## Findings
* `graveCollectiveFloor_below_singular`, `grave_collective_can_equal_leve`: depends on the reading.
  Art. 28 b) punishes the grave infractions with coimas «desde (euro) 500 a (euro) 1500, para
  pessoas singulares, e até (euro) 15 000 para pessoas colectivas».
  - «até» gives legal persons no special minimum (c) does: «desde (euro) 15 000 até (euro) 44 000»)
    and only the general one of DL 433/82 applies: a legal person can be fined less for a grave
    infraction than the minimum for a natural person, and as much as for a leve one;
  - «desde (euro) 500» governs both parts of the sentence: the minimum is the same for both. No
    defect.

## Notes (not findings)
* Art. 27 n.º 5 says the amounts «referidos no número seguinte» are halved, but there is no n.º 6: the frames are in
  art. 28. The meaning is clear; encoded against art. 28.
* Art. 32 n.º 2 refers to «a portaria referida no artigo anterior», but the portaria is in n.º 1 of the same article
  (art. 31 has none). Harmless slip.
* Art. 27 n.º 2 a) punishes non-compliance with art. 14 n.º 5, which imposes no duty (it defers to a separate
  diploma); art. 27 n.º 4 z) punishes «incumprimento» of art. 34 n.º 3, which is a consequence (suspension), not a
  duty. Art. 14 n.º 6 (communication of the responsible person) is not in the art. 27 list.
* The same failure to keep anexo X traceability data for 30 years falls under art. 8 n.º 5 (muito grave via art. 27
  n.º 4 l), whole art. 8) and art. 10 n.º 3 (grave via n.º 3 b)); concurso is for the general regime.
  Art. 8 n.º 5 counts the 30 years from clinical use; art. 10 n.º 3 gives no start.
* Leve max (500 €) equals the grave natural-person min (500 €): the frames touch at one point.
* Art. 26's first deadline (before 2009-04-07) is 12 days after publication.

## Left out
Art. 6 n.º 2–4, 8; art. 8 n.º 1, 4, 6 (descriptive duties); art. 10 n.º 1, 2, 5 (content of the records);
art. 14 n.º 3 (list of functions); art. 32 n.º 1–2 (fees fixed by portaria).
-/

namespace Law.Acts.Lei_12_2009.P007

open Law

/-! ## Calendar helpers -/

/-- Same day and month `n` years later; last day of the month if that day does not exist. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same day `n` months later; last day of the month if that day does not exist. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let idx := (t.m - 1) + n
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Monday–Friday and not a holiday. -/
def isWorkingDay (isHoliday : Date → Bool) (t : Date) : Bool :=
  Date.weekday t < 5 && !isHoliday t

/-- The `n`-th working day after `t` (`t` itself not counted); bounded search (`fuel` days). -/
def addWorkingDaysAux (isHoliday : Date → Bool) : Nat → Date → Nat → Date
  | 0, t, _ => t
  | _, t, 0 => t
  | fuel + 1, t, n + 1 =>
    let t' := Date.addDays t 1
    if isWorkingDay isHoliday t' then
      (if n = 0 then t' else addWorkingDaysAux isHoliday fuel t' n)
    else addWorkingDaysAux isHoliday fuel t' (n + 1)

/-- The `n`-th working day after `t`. -/
def addWorkingDays (isHoliday : Date → Bool) (t : Date) (n : Nat) : Date :=
  addWorkingDaysAux isHoliday (7 * n + 400) t n

/-- Date of publication of Lei 12/2009 (DR n.º 60/2009, Série I de 2009-03-26). -/
def publication : Date := ⟨2009, 3, 26⟩

/-! ## Competent authority (art. 6 n.º 7, art. 14 n.º 5) -/

inductive Authority | ASST | CNPMA
  deriving DecidableEq, Repr

/-- Cells/acts that fall in the PMA regime: reproductive cells or embryonic stem cells, handled within PMA
techniques or gamete preservation. -/
def pmaRegime (reproductiveOrEmbryonicStem withinPMAorGametePreservation : Bool) : Bool :=
  reproductiveOrEmbryonicStem && withinPMAorGametePreservation

/-- Source: Lei 12/2009 [decreto] art. 6 n.º 7 (vigor 2017-09-24). Inspection/control powers of n.º 1–6 belong to
the CNPMA (with IGAS) for reproductive/embryonic stem cells in PMA or gamete preservation, else to the ASST. -/
def inspectionAuthority (reproductiveOrEmbryonicStem withinPMAorGametePreservation : Bool) : Authority :=
  if pmaRegime reproductiveOrEmbryonicStem withinPMAorGametePreservation then .CNPMA else .ASST

/-! ## Art. 6 — inspections -/

/-- Source: Lei 12/2009 [decreto] art. 6 n.º 1 (vigor 2017-09-24). The next periodic inspection or control measure
must take place no later than two years after the previous one. -/
def nextInspectionDeadline (previous : Date) : Date := addYears previous 2

/-- Source: Lei 12/2009 [decreto] art. 6 n.º 1 (vigor 2017-09-24). A sequence of inspection dates complies when each
gap does not exceed two years. -/
def inspectionScheduleOk : List Date → Prop
  | a :: b :: rest => a ≤ b ∧ b ≤ nextInspectionDeadline a ∧ inspectionScheduleOk (b :: rest)
  | _ => True

/-- Source: Lei 12/2009 [decreto] art. 6 n.º 5 (vigor 2017-09-24); art. 6 n.º 6 (vigor 2017-09-24). An extraordinary
inspection/control is due on (suspected) serious adverse reactions or incidents, or at the justified request of another
Member State in a case of serious incident or adverse reaction. -/
def extraordinaryInspectionDue (seriousAdverseOrSuspected otherMSRequest requestJustified seriousIncident : Bool) :
    Bool :=
  seriousAdverseOrSuspected || (otherMSRequest && requestJustified && seriousIncident)

/-! ## Art. 8 — traceability -/

inductive TraceRegister | RPT_IPST | CNPMA_donor_register
  deriving DecidableEq, Repr

/-- Source: Lei 12/2009 [decreto] art. 8 n.º 2 (vigor 2017-09-24); art. 8 n.º 3 (vigor 2017-09-24). The unique
donation number is integrated in the CNPMA register for PMA centres using third-party reproductive donations, else in
the Registo Português de Transplantação (IPST). -/
def traceRegister (pmaCentreThirdPartyDonation : Bool) : TraceRegister :=
  if pmaCentreThirdPartyDonation then .CNPMA_donor_register else .RPT_IPST

/-- Source: Lei 12/2009 [decreto] art. 8 n.º 5 (vigor 2017-09-24). Traceability data must be kept at least until 30
years after clinical use; destroying them earlier is a breach. -/
def traceDataMinUntil (clinicalUse : Date) : Date := addYears clinicalUse 30

def traceRetentionOk (clinicalUse destroyed : Date) : Prop := traceDataMinUntil clinicalUse ≤ destroyed

/-! ## Art. 8-D — EU Compendium updates -/

inductive CompendiumTrigger
  | newBankAuthorised | infoChangedOrWrong
  | newTissueType | newActivity | conditionsOrExemptions | suspension | revocation | voluntaryCessation
  deriving DecidableEq, Repr

/-- Source: Lei 12/2009 [decreto] art. 8-D n.º 2 (vigor 2017-09-24). For every listed trigger (a), b), c) i)–vi)) the
DGS/CNPMA must update the Compendium within 10 working days. -/
def compendiumDeadline (isHoliday : Date → Bool) (_trigger : CompendiumTrigger) (event : Date) : Date :=
  addWorkingDays isHoliday event 10

inductive CompendiumBody | DGS | CNPMA
  deriving DecidableEq, Repr

/-- Source: Lei 12/2009 [decreto] art. 8-D n.º 1 (vigor 2017-09-24). Validation/update belongs to the CNPMA in its
area and to the DGS otherwise. -/
def compendiumBody (cnpmaArea : Bool) : CompendiumBody := if cnpmaArea then .CNPMA else .DGS

/-! ## Art. 10 — records -/

/-- Source: Lei 12/2009 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Records may be destroyed only after a minimum of
30 years; once that minimum has elapsed they are to be destroyed as soon as no longer needed for traceability. -/
def recordDestructionAllowed (recordDate today : Date) (neededForTraceability : Bool) : Bool :=
  decide (addYears recordDate 30 ≤ today) && !neededForTraceability

/-- Source: Lei 12/2009 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Banks and application services submit one annual
activity report (to IPST or CNPMA by area); a missing report counts against keeping the authorisation. -/
def annualReportOk (reportsInYear : Nat) : Bool := reportsInYear ≥ 1

/-! ## Art. 14 — responsible person -/

inductive Degree | medicine | pharmaceuticalSciences | biologicalSciences | other
  deriving DecidableEq, Repr

/-- Source: Lei 12/2009 [decreto] art. 14 n.º 1 (vigor 2017-09-24). Physician or graduate in pharmaceutical or
biological sciences, with at least two years' experience in the area. -/
def qualified (d : Degree) (yearsExperience : Nat) : Bool :=
  d != .other && yearsExperience ≥ 2

/-- Source: Lei 12/2009 [decreto] art. 14 n.º 2 (vigor 2017-09-24); art. 14 n.º 5 (vigor 2017-09-24). The n.º 1
requirement does not apply to PMA centres (qualifications there come from a separate diploma, given as input). -/
def responsiblePersonOk (pmaCentre : Bool) (d : Degree) (yearsExperience : Nat) (pmaDiplomaOk : Bool) : Bool :=
  if pmaCentre then pmaDiplomaOk else qualified d yearsExperience

/-- Source: Lei 12/2009 [decreto] art. 14 n.º 4 (vigor 2017-09-24). Functions may be delegated only to someone with
the n.º 1 qualifications. -/
def delegationOk (d : Degree) (yearsExperience : Nat) : Bool := qualified d yearsExperience

/-! ## Art. 26 — reports to the Commission -/

/-- Source: Lei 12/2009 [decreto] art. 26 (vigor 1900-01-01). Report `k` (k = 0 first) is due strictly before
7 April of 2009 + 3k. -/
def reportDeadline (k : Nat) : Date := ⟨2009 + 3 * k, 4, 7⟩

def reportOnTime (k : Nat) (submitted : Date) : Prop := submitted < reportDeadline k

/-- Source: Lei 12/2009 [decreto] art. 26 (vigor 1900-01-01). The first deadline fell 12 days after publication. -/
theorem first_report_12_days_after_publication : Date.addDays publication 12 = reportDeadline 0 := by decide +kernel

/-! ## Art. 27 — classification -/

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Infraction
  -- n.º 2
  | art14n5 | art21n5
  -- n.º 3
  | art5listed | art10n3n4 | art14n1n3n4 | art15 | art13n2 | art22n7 | art21n1to4
  | disobeyInstructions | resistInformation | coverLeve | misleadingAdvertising
  -- n.º 4
  | unauthorisedContinued | art10n1n2 | art9 | art16 | art17 | art18 | art19 | art20n1 | art12 | art25 | art8
  | art13n1 | art11n1to5 | art22n1356 | persistentMisleadingAdvertising | art23 | art24 | licenceMisuse
  | qualitySafetyDanger | coverGraveOrMG | repeatedDisobedience | refuseInformation | art34n3
  deriving DecidableEq, Repr

/-- Source: Lei 12/2009 [decreto] art. 27 n.º 2 (vigor 1900-01-01); art. 27 n.º 3 (vigor 1900-01-01);
art. 27 n.º 4 (vigor 1900-01-01). Base gravity of each listed infraction (before reincidence). -/
def baseGravity : Infraction → Gravity
  | .art14n5 | .art21n5 => .leve
  | .art5listed | .art10n3n4 | .art14n1n3n4 | .art15 | .art13n2 | .art22n7 | .art21n1to4
  | .disobeyInstructions | .resistInformation | .coverLeve | .misleadingAdvertising => .grave
  | _ => .muitoGrave

/-- Source: Lei 12/2009 [decreto] art. 27 n.º 3 l) (vigor 1900-01-01); art. 27 n.º 4 aa) (vigor 1900-01-01).
A leve repeated within six months is grave; a grave repeated within five years is muito grave. -/
def effectiveGravity (i : Infraction) (leveInLast6Months graveInLast5Years : Bool) : Gravity :=
  match baseGravity i with
  | .leve => if leveInLast6Months then .grave else .leve
  | .grave => if graveInLast5Years then .muitoGrave else .grave
  | .muitoGrave => .muitoGrave

/-- Reincidence never lowers gravity. -/
def Gravity.rank : Gravity → Nat | .leve => 0 | .grave => 1 | .muitoGrave => 2

theorem effectiveGravity_ge_base (i : Infraction) (a b : Bool) :
    (baseGravity i).rank ≤ (effectiveGravity i a b).rank := by
  unfold effectiveGravity
  cases baseGravity i <;> cases a <;> cases b <;> decide

/-! ## Art. 28 — coima frames -/

inductive Person | singular | collective
  deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 12/2009 [decreto] art. 28 (vigor 1900-01-01). Coima frames in cents; `generalMin` is the general
RGCO minimum used where the article gives only an upper limit ("até"). -/
def frame (generalMin : Cents) : Gravity → Person → Frame
  | .leve, _ => ⟨generalMin, 50000⟩
  | .grave, .singular => ⟨50000, 150000⟩
  | .grave, .collective => ⟨generalMin, 1500000⟩
  | .muitoGrave, .singular => ⟨150000, 350000⟩
  | .muitoGrave, .collective => ⟨1500000, 4400000⟩

/-- Source: Lei 12/2009 [decreto] art. 27 n.º 5 (vigor 1900-01-01). Negligence and attempt are punishable, with both
limits of the art. 28 frame halved. -/
def applicableFrame (generalMin : Cents) (g : Gravity) (p : Person) (negligentOrAttempt : Bool) : Frame :=
  let f := frame generalMin g p
  if negligentOrAttempt then ⟨f.min / 2, f.max / 2⟩ else f

def withinFrame (f : Frame) (amount : Cents) : Prop := f.min ≤ amount ∧ amount ≤ f.max

/-- Finding that depends on the reading: if «desde (euro) 500» is only for natural persons, whenever
the general minimum is below 500 € the grave floor for a legal person is below that of a natural
person. No defect if the 500 € are the minimum for both. -/
theorem graveCollectiveFloor_below_singular (generalMin : Cents) (h : generalMin < 50000) :
    (frame generalMin .grave .collective).min < (frame generalMin .grave .singular).min := by
  exact h

/-- Under that same reading, any amount allowed for a leve infraction is also allowed for a grave
one by a legal person. -/
theorem grave_collective_can_equal_leve (generalMin amount : Cents)
    (h : withinFrame (frame generalMin .leve .collective) amount) :
    withinFrame (frame generalMin .grave .collective) amount := by
  simp only [withinFrame, frame] at *; unfold Cents at *; omega

/-- Leve and grave (natural person) frames meet exactly at 500 €. -/
theorem leve_grave_singular_touch (generalMin : Cents) (h : generalMin ≤ 50000) :
    withinFrame (frame generalMin .leve .singular) 50000 ∧
    withinFrame (frame generalMin .grave .singular) 50000 := by
  simp only [withinFrame, frame]; unfold Cents at *; omega

/-- Halving is exact: all statutory limits are even numbers of cents. -/
theorem halving_exact (g : Gravity) (p : Person) :
    (frame 0 g p).max % 2 = 0 := by
  cases g <;> cases p <;> decide

/-! ## Art. 31 — proceeds -/

inductive Beneficiary | state | authority | igas
  deriving DecidableEq, Repr

/-- Source: Lei 12/2009 [decreto] art. 31 (vigor 1900-01-01). Share of coima proceeds (milli-percent): 60 % State,
30 % ASST or CNPMA by area, 10 % IGAS. -/
def proceedsShare : Beneficiary → Rate
  | .state => 60000 | .authority => 30000 | .igas => 10000

theorem proceeds_sum_100 :
    proceedsShare .state + proceedsShare .authority + proceedsShare .igas = 100000 := by decide

/-! ## Art. 32 n.º 3 — fees -/

/-- Source: Lei 12/2009 [decreto] art. 32 n.º 3 (vigor 1900-01-01). The portaria's allocation of fee revenue is valid
only if at least 50 % goes to public tissue and cell banks (share in milli-percent, within 0–100 %). -/
def feeAllocationOk (publicBanksShare : Rate) : Prop := 50000 ≤ publicBanksShare ∧ publicBanksShare ≤ 100000

/-! ## Art. 34 — transitional periods -/

/-- Source: Lei 12/2009 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Units already operating had at most 12 months
from publication to adapt. -/
def adaptationDeadline : Date := addMonths publication 12

theorem adaptationDeadline_eq : adaptationDeadline = ⟨2010, 3, 26⟩ := by decide +kernel

/-- Source: Lei 12/2009 [decreto] art. 34 n.º 2 (vigor 1900-01-01); art. 34 n.º 4 (vigor 1900-01-01). After the
adaptation period, 30 working days to request renewal from the ASST; not applicable to PMA centres. -/
def renewalDeadline (isHoliday : Date → Bool) : Date := addWorkingDays isHoliday adaptationDeadline 30

/-- Source: Lei 12/2009 [decreto] art. 34 n.º 3 (vigor 1900-01-01); art. 34 n.º 4 (vigor 1900-01-01). Activities are
suspended (until an inspection for authorisation) when a non-PMA unit did not request renewal in time. -/
def suspended (isHoliday : Date → Bool) (pmaCentre : Bool) (request : Option Date) (inspected : Bool) : Bool :=
  !pmaCentre && !inspected &&
    match request with
    | none => true
    | some r => !(decide (r ≤ renewalDeadline isHoliday))

/-- PMA centres are never suspended under art. 34 n.º 3. -/
theorem pma_never_suspended (isHoliday : Date → Bool) (r : Option Date) (i : Bool) :
    suspended isHoliday true r i = false := by simp [suspended]

/-- With no holidays, 30 working days after 2010-03-26 (a Friday) is 2010-05-07. -/
example : renewalDeadline (fun _ => false) = ⟨2010, 5, 7⟩ := by decide +kernel

end Law.Acts.Lei_12_2009.P007
