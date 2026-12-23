import Law.Common
import Law.Prazos.Counting

/-!
# Lei 36/2013 — quality and safety of human organs for transplantation, batch 007

## Articles formalized (all, [decreto])
7 (authorization of procurement/transplant units: 60-day availability notice, IPST opinion → DGS authorization,
prior approval of changes, revocation grounds incl. three consecutive years below target, annual report by the
last day of the following month), 13 (traceability: data kept at least 30 years after donation; content of the
data sent to / received from other Member States), 14 (adverse-event reporting: 3-month final report unless
justified), 21 (classification of contraordenações, escalation by facilitation and reincidência, negligence and
attempt halve the amounts), 22 (coima frames), 24 (60/30/10 split of coima proceeds), 24-A n.º 2 (DGS ≥ 60 % of
fee revenue), 25 (transitional: 12 months adaptation, then 30 working days to request renewal, early renewal),
27 (regulations within 120 days of entry into force).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`).
* Art. 7 n.º 2: the trigger (entry into force of the law, or creation of the unit) is an input; the 60 days are
  read as calendar days (the article does not say how they are counted). Art. 27 likewise: the entry-into-force
  date is an input (no entry-into-force article of Lei 36/2013 was found in the DB).
* Art. 7 n.º 8 "até ao último dia do mês seguinte ao ano a que respeitam": for year Y the deadline is 31 January
  of Y+1.
* Month arithmetic (art. 14 n.º 5 d), art. 25 n.º 1) uses `addMonths`, which clamps the day to the
  end of the target month (31 August + 6 months = 28/29 February). The statute does not state this
  rule. Years in art. 13 n.º 4 are `addMonths _ (12*k)`. The last six months and five years of
  art. 21 n.ºs 3 j) and 4 o) are counted back from the new infraction (`Law.Prazos.mesesAntes`).
* Art. 25 n.º 2 "30 dias úteis": the working days elapsed since the end of the adaptation period are an input
  (no holiday calendar is modelled).
* Art. 21: the listed provisions are kept as a table of (article, number, alínea) entries; `classTable_nodup`
  proves no provision is listed in two classes. Where a number is cited without alíneas, alínea `none` stands
  for the whole number; for art. 12, 13, 19-A, 19-B the whole article is cited and number `0` stands for it.
* Art. 21 n.º 5 / art. 22: "os montantes das coimas … reduzidos a metade" is read as halving both the minimum and
  the maximum of the frame. Art. 22 a) states no minimum for leves; we use 0 (the general regime minimum, which
  this batch does not state, would apply in practice). The "desde" minimum in b) and c) is read as common to
  natural and legal persons.
* Art. 13 n.º 4: "conservados durante pelo menos 30 anos" + "destruídos logo que não sejam necessários" read
  together: destruction is due only once 30 years have elapsed *and* the data are no longer needed; "needed"
  is a Bool input. The alternative (destroy as soon as not needed, even before 30 years) contradicts "pelo
  menos" and is not modelled.
* Judgment calls (public-health/deontological/ethical reasons, "motivo fundamentado", meeting the portaria
  requirements, IPST favourable opinion) are Bool inputs.

## Findings
* Art. 7 n.º 7: the revocation clause applies to "uma autorização concedida para o exercício das atividades de
  colheita de órgãos", but its quantitative ground refers to "as metas definidas em quantidade para o respetivo
  tipo de transplante, nos termos previstos no n.º 6", and n.º 6 sets minimum numbers only for "unidades de
  transplantação". Read literally, a transplantation unit that falls below the DGS minimum for three consecutive
  years has no revocation ground in art. 7 (`transplant_unit_never_revocable_literal`), while the quantity ground
  is attached to procurement authorizations, for which n.º 6 defines no target. Depends on reading "colheita …
  para fins de transplantação" as not covering transplantation-unit authorizations (n.º 1, 5 and 8 of the same
  article name "colheita e transplantação" / "unidades de transplantação" separately). The broad reading is
  encoded as `revocableBroad`; `revocation_readings_differ` gives the case where they part.

## Notes (not findings)
* Art. 22: frame edges touch: leve max = grave min = 750 €; grave max for legal persons = muito grave min =
  22 500 € (`grave_mgrave_touch_collective`). For natural persons there is a gap 10 000–22 500 €
  (`mgrave_gap_singular`), and even halved (negligence/attempt) a muito grave exceeds any intentional grave
  (`negligent_mgrave_above_grave_singular`); for legal persons the halved muito grave frame overlaps the grave
  frame (`negligent_mgrave_overlaps_grave_collective`).
* Art. 21 n.º 3 c) classes as graves breaches of art. 14 n.º 2 and n.º 5, which are duties of the IPST and the DGS
  themselves (public authorities); noted only.
* Art. 21 n.º 4 b) cites art. 7 n.º 1 and 5 together for "funcionamento … sem a autorização"; n.º 5 is about
  changes without prior approval. Both encoded as muito grave.
* Art. 24: shares sum to 100 % (`split_exact`).

## Left out
Art. 7 n.º 1 and art. 24-A n.º 1 (content delegated to portarias), art. 7 n.º 6 (DGS fixes the minimum: input),
art. 13 n.º 1-3 and art. 14 n.º 1-4 (duties to keep systems, without a decidable condition beyond what is
encoded), art. 21 n.º 1 (data-protection breaches follow another regime, not encoded), annexes I–IV.
-/

namespace Law.Acts.Lei_36_2013.P007

open Law
open Law.Prazos (mesesAntes)

/-! ## Date helpers -/

/-- Add `k` months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let total := t.m - 1 + k
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

example : addMonths ⟨2013, 6, 12⟩ 12 = ⟨2014, 6, 12⟩ := by decide
example : addMonths ⟨2023, 8, 31⟩ 6 = ⟨2024, 2, 29⟩ := by decide

/-! ## Art. 7 — authorization -/

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Deadline to tell the IPST of availability
for procurement: 60 days from the law's entry into force or the unit's creation (trigger is an input). -/
def availabilityDeadline (trigger : Date) : Date := trigger.addDays 60

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 2 (vigor 1900-01-01). An establishment complies if it has no
ventilatory-support care, or it communicated its availability on or before the deadline. -/
def availabilityCompliant (hasVentilatorySupport : Bool) (trigger : Date) (communicated : Option Date) : Bool :=
  !hasVentilatorySupport ||
    match communicated with
    | some d => decide (d ≤ availabilityDeadline trigger)
    | none => false

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 3 (vigor 1900-01-01). The DGS may issue the authorization only
after a favourable IPST opinion and if the unit meets the portaria requirements (n.º 1, n.º 4). -/
def authorizationIssuable (ipstFavourable meetsPortariaRequirements : Bool) : Bool :=
  ipstFavourable && meetsPortariaRequirements

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 5 (vigor 1900-01-01). A unit may change its activities only with
the DGS's prior approval. -/
def changePermitted (dgsPriorApproval : Bool) : Bool := dgsPriorApproval

/-- Whether three consecutive entries of `missed` (chronological, `true` = target missed) occur. -/
def threeConsecutiveMisses : List Bool → Bool
  | a :: b :: c :: rest => (a && b && c) || threeConsecutiveMisses (b :: c :: rest)
  | _ => false

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 6 (vigor 1900-01-01). A year's target is missed when the number of
transplants is below the DGS minimum (the minimum is an input). -/
def yearMissed (dgsMinimum transplants : Nat) : Bool := decide (transplants < dgsMinimum)

inductive UnitKind | procurement | transplantation
  deriving DecidableEq, Repr

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Literal reading: only an authorization for
procurement ("colheita") may be revoked, for public-health/deontological/ethical reasons or after three
consecutive years below the quantitative target. -/
def revocableLiteral (kind : UnitKind) (reasons : Bool) (missedByYear : List Bool) : Bool :=
  kind == .procurement && (reasons || threeConsecutiveMisses missedByYear)

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Broad reading: the clause covers both
procurement and transplantation authorizations. -/
def revocableBroad (_kind : UnitKind) (reasons : Bool) (missedByYear : List Bool) : Bool :=
  reasons || threeConsecutiveMisses missedByYear

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 8 (vigor 1900-01-01). The annual report for year `y` is due by the
last day of the month following that year, i.e. 31 January of `y+1`. -/
def annualReportDeadline (y : Nat) : Date := ⟨y + 1, 1, 31⟩

/-- Source: Lei 36/2013 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Report on time. -/
def annualReportOnTime (y : Nat) (submitted : Date) : Bool := decide (submitted ≤ annualReportDeadline y)

/-- Finding: under the literal reading a transplantation unit is never revocable under art. 7 n.º 7, whatever
its record. -/
theorem transplant_unit_never_revocable_literal (r : Bool) (ms : List Bool) :
    revocableLiteral .transplantation r ms = false := by
  simp [revocableLiteral]

theorem revocation_readings_differ :
    revocableLiteral .transplantation false [true, true, true] = false ∧
    revocableBroad .transplantation false [true, true, true] = true := by decide

/-- Two missed years in a row (without other reasons) never suffice, however they are spread. -/
theorem two_misses_insufficient (k : UnitKind) :
    revocableBroad k false [true, true] = false ∧
    revocableBroad k false [true, true, false, true, true] = false := by
  cases k <;> decide

/-! ## Art. 13 — traceability -/

/-- Source: Lei 36/2013 [decreto] art. 13 n.º 4 (vigor 2015-02-02). Earliest date traceability data may be
destroyed: 30 years after the donation. -/
def retentionEnd (donation : Date) : Date := addMonths donation (12 * 30)

/-- Source: Lei 36/2013 [decreto] art. 13 n.º 4 (vigor 2015-02-02). Destruction is due (and allowed) once at
least 30 years have elapsed and the data are no longer needed. -/
def mustDestroy (donation now : Date) (stillNeeded : Bool) : Bool :=
  decide (retentionEnd donation ≤ now) && !stillNeeded

theorem no_destruction_before_30y (donation now : Date) (needed : Bool)
    (h : now < retentionEnd donation) : mustDestroy donation now needed = false := by
  have h' : now.key < (retentionEnd donation).key := h
  have : ¬ (retentionEnd donation ≤ now) := fun h2 => by
    have h2' : (retentionEnd donation).key ≤ now.key := h2
    omega
  simp [mustDestroy, this]

/-- Source: Lei 36/2013 [decreto] art. 13 n.º 5 (vigor 2015-02-02). Data sent by the DGS to the destination
Member State: organ specification, donor national ID, procurement date, procurement unit's name and contacts. -/
structure OutgoingData where
  organSpec : Bool
  donorId : Bool
  procurementDate : Bool
  procurementUnit : Bool

/-- Source: Lei 36/2013 [decreto] art. 13 n.º 5 (vigor 2015-02-02). All four items present. -/
def OutgoingData.complete (x : OutgoingData) : Bool :=
  x.organSpec && x.donorId && x.procurementDate && x.procurementUnit

/-- Source: Lei 36/2013 [decreto] art. 13 n.º 6 (vigor 2015-02-02). Information for the Member State of origin:
recipient ID or, if not transplanted, final use; transplant date if applicable; transplant unit. -/
structure ReturnData where
  transplanted : Bool
  recipientId : Bool
  finalUse : Bool
  transplantDate : Bool
  transplantUnit : Bool

/-- Source: Lei 36/2013 [decreto] art. 13 n.º 6 (vigor 2015-02-02). Completeness; the date and unit are required
only when the organ was transplanted ("se aplicável"; c) read as applying to transplanted organs only). -/
def ReturnData.complete (x : ReturnData) : Bool :=
  if x.transplanted then x.recipientId && x.transplantDate && x.transplantUnit else x.finalUse

/-! ## Art. 14 — serious adverse events -/

/-- Source: Lei 36/2013 [decreto] art. 14 n.º 5 d) (vigor 2015-02-02). Final report due three months after the
initial report was transmitted. -/
def finalReportDeadline (initialSent : Date) : Date := addMonths initialSent 3

/-- Source: Lei 36/2013 [decreto] art. 14 n.º 5 d) (vigor 2015-02-02). On time, or excused by a reasoned
ground ("salvo motivo fundamentado"). -/
def finalReportCompliant (initialSent : Date) (finalSent : Option Date) (motivoFundamentado : Bool) : Bool :=
  motivoFundamentado ||
    match finalSent with
    | some d => decide (d ≤ finalReportDeadline initialSent)
    | none => false

/-! ## Art. 21 — classification -/

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- A cited provision: article (as written, e.g. "18-A"), number (0 = whole article), alínea (`none` = whole
number). -/
structure Ref where
  art : String
  n : Nat
  al : Option Char
  deriving DecidableEq, Repr

/-- Source: Lei 36/2013 [decreto] art. 21 n.º 2 (vigor 2015-02-02). Provisions whose breach is leve. -/
def leveRefs : List Ref :=
  [⟨"7", 2, none⟩, ⟨"7", 8, none⟩, ⟨"10", 1, none⟩, ⟨"11", 2, none⟩,
   ⟨"15", 1, none⟩, ⟨"15", 3, none⟩, ⟨"15", 4, none⟩]

/-- Source: Lei 36/2013 [decreto] art. 21 n.º 3 (vigor 2015-02-02). Provisions whose breach is grave
(alíneas a) to h)). -/
def graveRefs : List Ref :=
  [⟨"9", 1, some 'f'⟩, ⟨"9", 1, some 'g'⟩, ⟨"9", 1, some 'h'⟩, ⟨"9", 1, some 'i'⟩, ⟨"9", 3, none⟩,
   ⟨"11", 4, some 'a'⟩, ⟨"11", 4, some 'b'⟩, ⟨"14", 2, none⟩, ⟨"14", 5, none⟩, ⟨"15", 2, none⟩,
   ⟨"16", 7, none⟩, ⟨"18-A", 1, none⟩, ⟨"18-A", 2, none⟩, ⟨"18-A", 3, none⟩,
   ⟨"19-A", 0, none⟩, ⟨"19-B", 0, none⟩, ⟨"17", 2, none⟩, ⟨"17", 6, none⟩]

/-- Source: Lei 36/2013 [decreto] art. 21 n.º 4 (vigor 2015-02-02). Provisions whose breach is muito grave
(alíneas a) to m)). -/
def muitoGraveRefs : List Ref :=
  [⟨"4", 1, none⟩, ⟨"4", 2, none⟩, ⟨"4", 4, none⟩, ⟨"4", 5, none⟩, ⟨"4", 6, none⟩,
   ⟨"7", 1, none⟩, ⟨"7", 5, none⟩,
   ⟨"9", 1, some 'a'⟩, ⟨"9", 1, some 'b'⟩, ⟨"9", 1, some 'c'⟩, ⟨"9", 1, some 'd'⟩, ⟨"9", 1, some 'e'⟩,
   ⟨"10", 2, none⟩, ⟨"10", 3, none⟩, ⟨"11", 1, none⟩, ⟨"11", 3, none⟩, ⟨"11", 5, none⟩, ⟨"11", 6, none⟩,
   ⟨"12", 0, none⟩, ⟨"13", 0, none⟩, ⟨"14", 1, none⟩,
   ⟨"16", 1, none⟩, ⟨"16", 2, none⟩, ⟨"16", 3, none⟩, ⟨"16", 4, none⟩, ⟨"16", 5, none⟩, ⟨"16", 6, none⟩,
   ⟨"17", 3, none⟩, ⟨"17", 4, none⟩, ⟨"17", 5, none⟩, ⟨"18-A", 4, none⟩, ⟨"19", 1, none⟩]

/-- Source: Lei 36/2013 [decreto] art. 21 n.º 2 (vigor 2015-02-02). Base class of a breach of a listed
provision (n.º 2–4); `none` if the provision is not listed. A whole-article entry (n = 0) covers every number. -/
def classify (r : Ref) : Option Severity :=
  let hit (l : List Ref) := l.contains r || l.contains ⟨r.art, 0, none⟩ || l.contains ⟨r.art, r.n, none⟩
  if hit muitoGraveRefs then some .muitoGrave
  else if hit graveRefs then some .grave
  else if hit leveRefs then some .leve
  else none

/-- Consistency: no provision is listed in two classes, and no list repeats an entry. -/
theorem classTable_nodup : (leveRefs ++ graveRefs ++ muitoGraveRefs).Nodup := by decide

/-- Class after escalation: `toMG` = a ground making it muito grave, `toG` = a ground making it grave. -/
def escalateCore (base : Severity) (toMG toG : Bool) : Severity :=
  if base == .muitoGrave || toMG then .muitoGrave
  else if base == .grave || toG then .grave
  else .leve

/-- Source: Lei 36/2013 [decreto] art. 21 n.ºs 3 and 4 (vigor 2015-02-02); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01), counted back.

Escalation: i) an infraction used to
facilitate or conceal a leve is grave; j) reincidência in a leve within the last six months is grave;
n.º 4 n) facilitating/concealing a grave or muito grave is muito grave; o) reincidência in a grave within the
last five years is muito grave. `facilitated` is the class of the infraction facilitated/concealed, if any;
`priorLeve`/`priorGrave` the date of an earlier infraction of that class. -/
def escalate (base : Severity) (facilitated : Option Severity)
    (priorLeve priorGrave : Option Date) (now : Date) : Severity :=
  let within (p : Option Date) (months : Nat) :=
    match p with
    | some d => decide (mesesAntes now months ≤ d) && decide (d ≤ now)
    | none => false
  escalateCore base
    (facilitated == some .grave || facilitated == some .muitoGrave || within priorGrave (12 * 5))
    (facilitated == some .leve || within priorLeve 6)

/-- A leve on 31 August: an earlier leve of 28 February makes it grave, and one of the 27th does
not. -/
example :
    escalate .leve none (some ⟨2026, 2, 28⟩) none ⟨2026, 8, 31⟩ = .grave ∧
    escalate .leve none (some ⟨2026, 2, 27⟩) none ⟨2026, 8, 31⟩ = .leve := by decide

/-- Art. 7 n.º 2 breach is leve; operating without authorization (n.º 1) is muito grave; art. 13 muito grave. -/
example : classify ⟨"7", 2, none⟩ = some .leve ∧ classify ⟨"7", 1, none⟩ = some .muitoGrave ∧
    classify ⟨"13", 4, none⟩ = some .muitoGrave ∧ classify ⟨"14", 5, some 'd'⟩ = some .grave := by decide

/-! ## Art. 22 — coimas (with art. 21 n.º 5) -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

structure Frame where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- Source: Lei 36/2013 [decreto] art. 22 (vigor 1900-01-01). Coima frames by class and person. Leve: up to
750 € (no minimum stated: 0). Grave: 750 € to 10 000 € (natural) / 22 500 € (legal). Muito grave: 22 500 € to
35 000 € (natural) / 66 000 € (legal). -/
def baseFrame : Severity → Person → Frame
  | .leve, _ => ⟨0, 75000⟩
  | .grave, .singular => ⟨75000, 1000000⟩
  | .grave, .coletiva => ⟨75000, 2250000⟩
  | .muitoGrave, .singular => ⟨2250000, 3500000⟩
  | .muitoGrave, .coletiva => ⟨2250000, 6600000⟩

/-- Source: Lei 36/2013 [decreto] art. 21 n.º 5 (vigor 2015-02-02). Negligence and attempt are punishable, with
the amounts of the frame halved (both limits). -/
def frame (s : Severity) (p : Person) (negligentOrAttempt : Bool) : Frame :=
  let f := baseFrame s p
  if negligentOrAttempt then ⟨f.lo / 2, f.hi / 2⟩ else f

theorem frames_wellformed (s : Severity) (p : Person) (b : Bool) : (frame s p b).lo ≤ (frame s p b).hi := by
  cases s <;> cases p <;> cases b <;> decide

theorem grave_mgrave_touch_collective :
    (frame .grave .coletiva false).hi = (frame .muitoGrave .coletiva false).lo ∧
    (frame .leve .coletiva false).hi = (frame .grave .coletiva false).lo := by decide

theorem mgrave_gap_singular :
    (frame .grave .singular false).hi < (frame .muitoGrave .singular false).lo := by decide

theorem negligent_mgrave_above_grave_singular :
    (frame .grave .singular false).hi < (frame .muitoGrave .singular true).lo := by decide

theorem negligent_mgrave_overlaps_grave_collective :
    (frame .muitoGrave .coletiva true).lo < (frame .grave .coletiva false).hi := by decide

/-- Escalation never lowers the class's minimum. -/
theorem escalate_monotone_min (s : Severity) (a b : Bool) (p : Person) :
    (baseFrame s p).lo ≤ (baseFrame (escalateCore s a b) p).lo := by
  cases s <;> cases a <;> cases b <;> cases p <;> decide

/-! ## Art. 24 / 24-A — proceeds and fees -/

/-- Source: Lei 36/2013 [decreto] art. 24 (vigor 1900-01-01). Shares of coima proceeds (milli-percent): State
60 %, DGS 30 %, IGAS 10 %. -/
def shareState : Rate := 60000
def shareDGS : Rate := 30000
def shareIGAS : Rate := 10000

/-- Source: Lei 36/2013 [decreto] art. 24 (vigor 1900-01-01). Split of an amount, exact in 10⁻⁵ cent. -/
def split (x : Cents) : Int × Int × Int := (scaled x shareState, scaled x shareDGS, scaled x shareIGAS)

theorem split_exact (x : Cents) : (split x).1 + (split x).2.1 + (split x).2.2 = x * 100000 := by
  simp only [split, scaled, shareState, shareDGS, shareIGAS]; omega

/-- Source: Lei 36/2013 [decreto] art. 24-A n.º 2 (vigor 2015-02-02). A fee-revenue allocation is admissible only
if the DGS receives at least 60 % (and no share exceeds 100 %). -/
def feeAllocationValid (dgsShare : Rate) : Bool := decide (60000 ≤ dgsShare ∧ dgsShare ≤ 100000)

/-! ## Art. 25 — transitional regime -/

/-- Source: Lei 36/2013 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Publication date of the law (DR 2013-06-12)
and end of the 12-month adaptation period counted from it. -/
def publication : Date := ⟨2013, 6, 12⟩
def adaptationEnd : Date := addMonths publication 12

/-- Source: Lei 36/2013 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Renewal request by a unit already operating
is timely if made after the adaptation period within 30 working days (`workingDaysAfterEnd` = working days
elapsed since its end), or (n.º 3) before the end of the period if the unit already meets the requirements. -/
def renewalTimely (filed : Date) (workingDaysAfterEnd : Nat) (meetsRequirements : Bool) : Bool :=
  if filed < adaptationEnd then meetsRequirements
  else decide (workingDaysAfterEnd ≤ 30)

example : adaptationEnd = ⟨2014, 6, 12⟩ := by decide

/-! ## Art. 27 — regulations -/

/-- Source: Lei 36/2013 [decreto] art. 27 (vigor 1900-01-01). Regulations due within 120 days of the law's entry
into force (the entry-into-force date is an input). -/
def regulationDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

end Law.Acts.Lei_36_2013.P007
