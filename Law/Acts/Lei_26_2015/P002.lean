import Law.Common

/-!
# Lei n.º 26/2015 (entidades de gestão coletiva), batch 002

## Formalized (ctx `decreto`)
arts. 47, 51, 53, 54, 56, 60, 61, 63.

## Modelling choices and readings
* Dates are `Law.Date`; "N dias" is `Date.addDays` (calendar days, no art. 279.º CC / CPA counting rules), "N meses" is
  `addMonths` (same day of the later month, clamped to the last day of that month; the statute says nothing about
  clamping, so this is a reading).
* Art. 47 n.º 1-2: a tariff is described by its origin (`TariffOrigin`, the four alíneas) and whether the agreement /
  deposit / decision has lapsed (`denúncia` or `caducidade`); n.º 2 makes the lapse irrelevant. n.º 3: the deadline for
  provisional licences is the end of the period of art. 44 n.º 6 (input) plus 15 days, or an earlier date asked by the
  user ("outro mais curto"); the content of art. 42 n.º 2 b) and n.º 4 is not reproduced. n.º 4: the difference
  between what was due under the tariff determined by the comissão de peritos and what was charged is paid (positive)
  or returned (negative) from the start of the negotiation (collective) or of the use (individual). n.º 5-6: the licence
  is still required, and recourse to courts is not prejudiced; n.º 6 extends this to every case where the remuneration is
  not the counterpart of a free use or compulsory licence expressly provided by law.
* Art. 51: grounds and the maximum duration (one year) of the provisional management commission. "Gravemente
  prejudiciais" is a Bool input. The lawsuit itself (CPC) is not modelled.
* Art. 53: frames in cents. n.º 3 reduces limits to one third and n.º 4 negligence halves them. Both reductions can
  apply to the same case (a natural person acting for the entity, negligently); the statute does not say how or whether
  they combine, so we read them as cumulative (1/6). To stay exact, frames are expressed in sixths of a cent
  (`Sixths`). Attempt (n.º 4) gives "sanção especialmente atenuada" with no number, so it only has the flag
  `attenuated`; it does not change the frame. n.º 3 is read as applying to the frame for natural persons of n.º 1/n.º 2
  (the agent is a natural person). The list of violated provisions is encoded as (article, n.º) pairs.
* Art. 54: accessory sanctions need a coima applied simultaneously, are applied to entidades de gestão coletiva, and (b-d)
  last at most two years from the final conviction decision.
* Art. 56: shares of the coima in 10⁻⁵ cent (`Law.scaled`), exact, no rounding.
* Art. 60: deadlines with the entry into force (art. 63) as trigger. Art. 60 n.º 1, 6, 8, 9 and n.º 5 a), c) state no
  deadline/threshold and are left to the triage/omissions below, except n.º 9 (continuation in force of tariffs) which is
  given as a predicate.

## Findings
None.

## Left out
Arts. 60 n.º 1 (IGAC verifies information), 60 n.º 5 a) and c), 60 n.º 6, 60 n.º 8; the content of the
procedures cross-referenced in art. 47.
-/

namespace Law.Acts.Lei_26_2015.P002

open Law (Cents Rate Date)

/-- `addMonths d k`: the same day `k` months later, clamped to the end of that month. -/
def addMonths (d : Date) (k : Nat) : Date :=
  let total := d.m - 1 + k
  let y := d.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-! ## Art. 47.º — Efeitos da pendência dos procedimentos de fixação de tarifários -/

/-- The four kinds of tariff of art. 47 n.º 1 a)-d). -/
inductive TariffOrigin
  | generalAgreementDeposited   -- a) acordo com entidades representativas de utilizadores, depositado junto da IGAC
  | individualAgreement         -- b) acordo anterior no procedimento individual do art. 46.º
  | previouslyDeposited         -- c) anterior depósito junto da IGAC
  | collectiveDecision          -- d) decisão anterior no procedimento coletivo do art. 45.º
  deriving DecidableEq, Repr

/-- A tariff, with whether the agreement, deposit or decision that produced it has lapsed. -/
structure Tariff where
  origin : TariffOrigin
  lapsed : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 1 (vigor 2017-08-24). A listed tariff stays provisionally in force while a procedure
is pending (`pending`). -/
def provisionallyInForce47_1 (pending : Bool) (t : Tariff) : Bool := pending && (match t.origin with | _ => true)

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 2 (vigor 2017-08-24). n.º 1 applies even though the agreement, deposit or decision
lapsed by denúncia or caducidade: `lapsed` is irrelevant. -/
def provisionallyInForce (pending : Bool) (t : Tariff) : Bool := provisionallyInForce47_1 pending t

theorem lapse_irrelevant (pending : Bool) (o : TariffOrigin) (l₁ l₂ : Bool) :
    provisionallyInForce pending ⟨o, l₁⟩ = provisionallyInForce pending ⟨o, l₂⟩ := rfl

theorem no_pending_no_force (t : Tariff) : provisionallyInForce false t = false := by
  simp [provisionallyInForce, provisionallyInForce47_1]

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 3 (vigor 2017-08-24). Last day for issuing provisional licences when the tariffs were
fixed unilaterally by the entidades de gestão coletiva and none of n.º 1 applies: 15 days after the end of the period of art. 44
n.º 6 (`end44n6`), or a shorter deadline if the user asks for one (`requested`, a date). -/
def provisionalLicenceDeadline (end44n6 : Date) (requested : Option Date) : Date :=
  let ordinary := end44n6.addDays 15
  match requested with
  | some r => if r < ordinary then r else ordinary
  | none => ordinary

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 3 (vigor 2017-08-24). The rule applies only outside n.º 1 and when the tariffs were
fixed unilaterally. -/
def art47_3Applies (coveredByN1 unilateral : Bool) : Bool := !coveredByN1 && unilateral

theorem licence_deadline_le (e : Date) (r : Option Date) :
    provisionalLicenceDeadline e r ≤ e.addDays 15 := by
  unfold provisionalLicenceDeadline
  cases r with
  | none => exact Nat.le_refl _
  | some r =>
    simp only
    split
    · rename_i h; exact Nat.le_of_lt h
    · exact Nat.le_refl _

/-- Kind of procedure of art. 47 n.º 4. -/
inductive Procedure | collective | individual
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 4 (vigor 2017-08-24). Date from which missing or excess amounts are paid or returned:
the start of the negotiation (collective procedure) or the start of the use (individual procedure). -/
def settlementStart (p : Procedure) (negotiationStart useStart : Date) : Date :=
  match p with
  | .collective => negotiationStart
  | .individual => useStart

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 4 (vigor 2017-08-24). Once the comissão de peritos has fixed the tariff, the
difference `due - charged` (cents) is paid by the user if positive (amount in falta) and returned to the user if negative (excess). -/
def settlement (due charged : Cents) : Cents := due - charged

/-- Direction of an adjustment: who pays. -/
def userPays (due charged : Cents) : Bool := charged < due
/-- Direction of an adjustment: refund to the user. -/
def userRefunded (due charged : Cents) : Bool := due < charged

theorem settlement_exclusive (due charged : Cents) :
    ¬ (userPays due charged = true ∧ userRefunded due charged = true) := by
  intro ⟨h1, h2⟩
  simp only [userPays, decide_eq_true_eq] at h1
  simp only [userRefunded, decide_eq_true_eq] at h2
  have a : (charged : Int) < due := h1
  have b : (due : Int) < charged := h2
  exact absurd a (Int.lt_asymm b)

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 5 (vigor 2017-08-24). Recourse to a tariff-fixing procedure does not dispense users
from obtaining the licence or authorisation needed for the use (always required). -/
def licenceStillRequired : Bool := true

/-- Source: Lei 26/2015 [decreto] art. 47 n.º 6 (vigor 2017-08-24). n.º 5 applies whenever the remuneration is not the
counterpart of a free use or of a compulsory licence expressly provided by law. -/
def art47_5Applies (freeUseOrCompulsoryLicence : Bool) : Bool := !freeUseOrCompulsoryLicence

/-! ## Art. 51.º — Destituição dos corpos gerentes -/

/-- Source: Lei 26/2015 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Management acts gravely harmful to the entity, its members or
cooperators, or third parties (`gravelyHarmful`) by the corpos gerentes of an entity incorporated in Portugal give grounds to ask a
court to remove the governing bodies. -/
def groundsForRemovalRequest (incorporatedInPortugal gravelyHarmful : Bool) : Bool :=
  incorporatedInPortugal && gravelyHarmful

/-- Source: Lei 26/2015 [decreto] art. 51 n.º 3 (vigor 1900-01-01). The provisional management commission appointed by the judge
lasts at most one year (12 months); it must be appointed when the judge decides (`removed`). -/
def commissionDurationValid (months : Nat) : Bool := months ≤ 12

/-- Source: Lei 26/2015 [decreto] art. 51 n.º 3 (vigor 1900-01-01). Latest end of the provisional management commission. -/
def commissionLatestEnd (start : Date) : Date := addMonths start 12

/-! ## Art. 53.º — Contraordenações -/

/-- Fine frame in sixths of a cent. -/
structure Frame where
  min : Int
  max : Int
  deriving DecidableEq, Repr

/-- Convert euros to sixths of a cent. -/
def eurosToSixths (e : Nat) : Int := (e : Int) * 100 * 6

/-- The two tiers of art. 53 n.º 1 and n.º 2. -/
inductive Tier | n1 | n2
  deriving DecidableEq, Repr

/-- Who is punished. -/
inductive Offender | naturalPerson | legalPerson
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 53 n.º 1 and n.º 2 (vigor 2017-08-24). Base frame: n.º 1 is 250-2 500 € (natural persons) and
500-15 000 € (legal persons); n.º 2 is 600-3 000 € and 1 200-30 000 €. -/
def baseFrame : Tier → Offender → Frame
  | .n1, .naturalPerson => ⟨eurosToSixths 250, eurosToSixths 2500⟩
  | .n1, .legalPerson => ⟨eurosToSixths 500, eurosToSixths 15000⟩
  | .n2, .naturalPerson => ⟨eurosToSixths 600, eurosToSixths 3000⟩
  | .n2, .legalPerson => ⟨eurosToSixths 1200, eurosToSixths 30000⟩

/-- Source: Lei 26/2015 [decreto] art. 53 n.º 3 and n.º 4 (vigor 2017-08-24). Frame after reductions: a natural person acting for
or representing the entity (`actsForEntity`) has the limits reduced to one third (n.º 3); negligence halves them (n.º 4). Cumulative
reading. Attempt does not change the limits. -/
def frame (t : Tier) (o : Offender) (actsForEntity negligent : Bool) : Frame :=
  let b := baseFrame t o
  let f : Int := (if actsForEntity then 1 else 3) * (if negligent then 1 else 2)
  ⟨b.min * f / 6, b.max * f / 6⟩

/-- Source: Lei 26/2015 [decreto] art. 53 n.º 4 (vigor 2017-08-24). In case of attempt the sanction is "especialmente atenuada"
(flag only, the statute gives no amount). -/
def attenuated (attempt : Bool) : Bool := attempt

/-- A provision: article label and number. -/
structure Prov where
  art : String
  n : Nat
  deriving DecidableEq, Repr

private def mk (a : String) (ns : List Nat) : List Prov := ns.map (fun n => ⟨a, n⟩)

/-- Source: Lei 26/2015 [decreto] art. 53 n.º 1 (vigor 2017-08-24). Provisions whose violation falls in the first tier. -/
def tier1Provisions : List Prov :=
  mk "19" [2, 3] ++ mk "20" [1, 3, 4] ++ mk "28" [1, 2, 3, 4, 5, 6, 7] ++ mk "29" [5] ++ mk "32" [2] ++
  mk "35" [1] ++ mk "36" [1, 2, 4, 5] ++ mk "37" [1] ++ mk "37-A" [1, 2] ++ mk "38" [1] ++ mk "47" [3] ++
  mk "48-A" [1, 2] ++ mk "48-B" [1, 2] ++ mk "48-C" [1] ++ mk "48-D" [2, 5, 6] ++ mk "48-F" [3, 4]

/-- Source: Lei 26/2015 [decreto] art. 53 n.º 2 (vigor 2017-08-24). Provisions whose violation falls in the second tier. -/
def tier2Provisions : List Prov :=
  mk "7" [2] ++ mk "8" [2] ++ mk "11" [1] ++ mk "14" [2] ++ mk "22" [3] ++ mk "26" [1, 3] ++ mk "26-A" [1, 2, 3] ++
  mk "27" [1, 2] ++ mk "29" [1, 2, 3] ++ mk "30" [1, 2, 5] ++ mk "33" [4, 5] ++ mk "34" [3, 4, 5, 6] ++
  mk "35" [2, 4, 5, 6] ++ mk "39" [2, 4, 6] ++ mk "41" [1] ++ mk "48-E" [1, 2, 3]

/-- Source: Lei 26/2015 [decreto] art. 53 n.º 1 and n.º 2 (vigor 2017-08-24). Tier of a violated provision, if it is a
contraordenação under art. 53. -/
def tierOf (p : Prov) : Option Tier :=
  if p ∈ tier1Provisions then some .n1 else if p ∈ tier2Provisions then some .n2 else none

/-- Source: Lei 26/2015 [decreto] art. 53 n.º 1 to n.º 4 (vigor 2017-08-24). Fine frame (sixths of a cent) for a violated
provision, if any. -/
def fineFrame (p : Prov) (o : Offender) (actsForEntity negligent : Bool) : Option Frame :=
  (tierOf p).map (fun t => frame t o actsForEntity negligent)

/-- The two lists of provisions share no element, so `tierOf` is unambiguous. -/
theorem tiers_disjoint : ∀ p ∈ tier1Provisions, p ∉ tier2Provisions := by decide

theorem frame_min_le_max (t : Tier) (o : Offender) (a n : Bool) :
    (frame t o a n).min ≤ (frame t o a n).max := by
  cases t <;> cases o <;> cases a <;> cases n <;> decide

/-- The reductions of n.º 3 and n.º 4 can cumulate: a negligent natural person acting for the entity pays at most 1/6 of
the base maximum. -/
theorem cumulative_max (t : Tier) :
    (frame t .naturalPerson true true).max * 6 = (baseFrame t .naturalPerson).max := by
  cases t <;> decide

/-- The n.º 2 tier is strictly heavier than n.º 1 on both limits for each offender type. -/
theorem tier2_heavier (o : Offender) :
    (baseFrame .n1 o).min < (baseFrame .n2 o).min ∧ (baseFrame .n1 o).max < (baseFrame .n2 o).max := by
  cases o <;> decide

/-! ## Art. 54.º — Sanções acessórias -/

/-- The accessory sanctions of art. 54 n.º 1. -/
inductive Accessory
  | forfeiture        -- a) perda de objetos pertencentes ao agente
  | activityBan       -- b) interdição do exercício da atividade
  | registryCancel    -- c) cancelamento ou suspensão do registo
  | closure           -- d) encerramento de estabelecimento
  deriving DecidableEq, Repr

/-- Source: Lei 26/2015 [decreto] art. 54 n.º 1 (vigor 2017-08-24). An accessory sanction may be applied to an entidade de gestão
coletiva simultaneously with a coima (`fineApplied`), under the general regime, according to the gravity of the infraction and the
agent's culpa (`gravityAndCulpaWarrant`, a judgment input). -/
def accessoryApplicable (isEntity fineApplied gravityAndCulpaWarrant : Bool) : Bool :=
  isEntity && fineApplied && gravityAndCulpaWarrant

/-- Source: Lei 26/2015 [decreto] art. 54 n.º 2 (vigor 2017-08-24). Maximum duration in months: two years for b), c) and d), counted from
the final conviction decision; a) is a forfeiture with no duration. -/
def maxDurationMonths : Accessory → Option Nat
  | .forfeiture => none
  | _ => some 24

/-- Source: Lei 26/2015 [decreto] art. 54 n.º 2 (vigor 2017-08-24). A duration is valid if it respects the cap; a) has no duration. -/
def durationValid (s : Accessory) (months : Nat) : Bool :=
  match maxDurationMonths s with
  | some m => months ≤ m
  | none => false

/-- Source: Lei 26/2015 [decreto] art. 54 n.º 2 (vigor 2017-08-24). Latest end of an accessory sanction of b)-d), counted from the final
conviction decision. -/
def latestEnd (s : Accessory) (finalDecision : Date) : Option Date :=
  (maxDurationMonths s).map (addMonths finalDecision)

/-! ## Art. 56.º — Produto das coimas -/

/-- Source: Lei 26/2015 [decreto] art. 56 (vigor 1900-01-01). 40 % of the proceeds go to the IGAC (in 10⁻⁵ cent, exact). -/
def igacShare (c : Cents) : Int := Law.scaled c 40000

/-- Source: Lei 26/2015 [decreto] art. 56 (vigor 1900-01-01). 60 % of the proceeds go to the State (in 10⁻⁵ cent, exact). -/
def stateShare (c : Cents) : Int := Law.scaled c 60000

theorem shares_sum (c : Cents) : igacShare c + stateShare c = c * 100000 := by
  unfold igacShare stateShare Law.scaled; omega

/-! ## Art. 63.º and 61.º — entry into force and regulation -/

/-- Source: Lei 26/2015 [decreto] art. 63 (vigor 1900-01-01). The law enters into force 30 days after its publication. -/
def entryIntoForce (publication : Date) : Date := publication.addDays 30

/-- Source: Lei 26/2015 [decreto] art. 61 (vigor 1900-01-01). The Government must regulate the law within 30 days of its entry
into force (publication date as input): last day. -/
def regulationDeadline (publication : Date) : Date := (entryIntoForce publication).addDays 30

/-- Source: Lei 26/2015 [decreto] art. 61 (vigor 1900-01-01). The regulation is on time if made by the deadline. -/
def regulationOnTime (publication regulation : Date) : Bool := regulation ≤ regulationDeadline publication

/-! ## Art. 60.º — Disposições transitórias -/

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 2 a) (vigor 2019-07-09). Last day to adapt the statutes: six months after entry into force. -/
def statutesAdaptationDeadline (publication : Date) : Date := addMonths (entryIntoForce publication) 6

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 2 b) (vigor 2019-07-09). Last day to put in place the procedures of art. 37 n.º 2 to 4:
one year after entry into force. -/
def procedures37Deadline (publication : Date) : Date := addMonths (entryIntoForce publication) 12

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 3 (vigor 2019-07-09). Last day to implement the joint licensing counters: one year after
entry into force. -/
def counterDeadline (publication : Date) : Date := addMonths (entryIntoForce publication) 12

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 4 (vigor 2019-07-09). If the counters were not implemented when the period of n.º 3 ends,
the IGAC adopts the measures of art. 37 n.º 4 within 30 days. Latest date for the measures, if the counters are still missing. -/
def igacMeasuresDeadline (publication : Date) (countersImplementedByDeadline : Bool) : Option Date :=
  if countersImplementedByDeadline then none else some ((counterDeadline publication).addDays 30)

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 5 b) (vigor 2019-07-09). Until the portaria of art. 44 n.º 4 enters into force, the
counterparty names its arbitrator and attaches its proposal within 20 days of receiving the notification. -/
def counterpartyNominationDeadline (notificationReceived : Date) : Date := notificationReceived.addDays 20

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 5 (vigor 2019-07-09). The transitional arbitration regime applies only while the
portaria of art. 44 n.º 4 is not yet in force. -/
def transitionalArbitrationApplies (portariaInForce : Bool) : Bool := !portariaInForce

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 7 (vigor 2019-07-09). Entities applying, on the date of entry into force (publication),
deposited general tariffs not fixed by agreement with representatives of a significant number of users (`fixedByAgreementWithSignificant`
false) must start negotiations within 30 days of entry into force. Latest start date, if obliged. -/
def negotiationStartDeadline (publication : Date) (deposited fixedByAgreementWithSignificant : Bool) : Option Date :=
  if deposited && !fixedByAgreementWithSignificant then some ((entryIntoForce publication).addDays 30) else none

/-- Source: Lei 26/2015 [decreto] art. 60 n.º 9 (vigor 2019-07-09). During the negotiations of n.º 7 and 8 and, absent agreement,
during the procedure before the comissão de peritos, the general tariffs of n.º 7 remain in force. -/
def n7TariffInForce (isN7Tariff negotiating expertProcedurePending : Bool) : Bool :=
  isN7Tariff && (negotiating || expertProcedurePending)

end Law.Acts.Lei_26_2015.P002
