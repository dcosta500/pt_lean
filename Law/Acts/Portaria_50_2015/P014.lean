import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 50/2015 (agri-environment and climate aid, PDR 2020) — arts. 75, 77, 78

## Articles formalized
* **art. 75** (extinção dos compromissos): extinction without refund on emparcelamento integral when the
  candidatura cannot be altered under art. 74 n.º 3 (n.º 1); the force-majeure list a)–i) with each item's own
  conditions, open-ended ("nomeadamente", n.º 2); written notice to IFAP within 15 dias úteis of the occurrence,
  extendable if justified and accepted (n.º 3); full payment of the year of the event if the payment request was
  filed (n.º 4); refusal of the adaptation after a change of mandatory rules under Reg. (UE) 1305/2013 art. 48,
  ending the commitment without refund for the period complied with (n.º 5).
* **art. 77** (reduções ou exclusões): total refund plus extinction on breach of any eligibility criterion or no
  payment request in two consecutive years (n.º 2); refund of the majorações for the year on loss of membership of
  a grouping / producer organisation (n.º 3); condicionalidade breach -> reduction under other law, an input here
  (n.º 4); the separate diploma on reductions due within 45 days of publication (n.º 5).
* **art. 78** (transição): the portaria applies to commitments taken in 2011–2013 under Portarias 229-B/2008,
  232-A/2008 and 427-A/2009 if the supported area falls by no more than 10 % and the payment request is filed in
  the PU 2015 (n.º 1); without that request they cease without refund (n.º 2).

## Modelling choices
* Judgment calls ("parte significativa", "não era previsível", "não imputável", "incúria", "devidamente
  justificado e aceite") are `Bool` inputs. The n.º 2 list is exemplary ("nomeadamente"): an `other` case carries
  an input saying the authority recognised it as force majeure.
* "Incapacidade profissional ... superior a três meses": the end of the incapacity must be strictly after the date
  three months after its start (CC 279 c) month arithmetic, `Law.Prazos.addMonths`).
* 15 dias úteis (n.º 3) counted with the national calendar of `Law.Prazos` (start day excluded, weekends and
  holidays skipped); the calendar is a parameter.
* Art. 77 n.º 5's 45 days are read as continuous calendar days from the publication date 2015-02-25 shown in the DB
  header ("Série I de 2015-02-25"), start day excluded. This is an instruction to the Government with no sanction.
* Areas in art. 78 are in any common unit (Nat); "redução superior a 10 %" is `(before - after) * 100 > 10 * before`.

## Theorems
* `incapacity_exactly_three_months_not_enough`: a three-month incapacity ending on the anniversary day does not
  qualify (strict "superior").
* `notice_deadline_at_least_15_days`: the n.º 3 deadline is never earlier than 15 calendar days after the event.
* `single_missed_year_no_total_refund` vs `transitional_single_miss_ends_commitment`: under art. 77 n.º 2 b) one
  missed year never triggers total refund, while for transitional commitments missing the PU 2015 request alone
  ends the commitment (without refund, art. 78 n.º 2).
* `transition_ten_percent_boundary`: a reduction of exactly 10 % keeps the transitional regime; one unit more
  (on a 1000-unit area) loses it.

## Notes (not findings)
* Art. 78 n.º 1 leaves open what happens to a 2011–2013 commitment whose area falls by more than 10 % but whose
  request is filed: the portaria simply does not apply (`transitionApplies = false`); its fate is governed by the
  earlier portarias, which are outside this batch.
* Art. 77 n.º 4 and n.º 5 delegate the amounts of reductions to EU / national law and a separate diploma; only the
  triggers and the 45-day deadline are encoded.

Findings: none.
-/

namespace Law.Acts.Portaria_50_2015.P014

open Law Law.Prazos

/-! ## Art. 75 — extinction of commitments -/

/-- Inputs for force-majeure item c) (family member). -/
structure FamilyMemberEvent where
  deathOrIncapacityOver3Months : Bool
  cohabits : Bool
  significantShareOfWork : Bool
  familyFarm : Bool

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 2 b) (vigor 1900-01-01). Incapacity strictly over three months:
its end is after the date three months after its start. -/
def incapacityOver3Months (start finish : Date) : Bool :=
  decide ((addMonths start 3).toDays < finish.toDays)

/-- The force-majeure situations of art. 75 n.º 2, each with the inputs its item requires. -/
inductive ForceMajeure
  | death                                                              -- a)
  | incapacity (start finish : Date)                                   -- b)
  | familyMember (e : FamilyMemberEvent)                               -- c)
  | expropriation (wholeOrSignificant foreseeable : Bool)              -- d)
  | catastrophe (significantPart : Bool)                               -- e)
  | phytosanitary                                                      -- f) "parte ou a totalidade"
  | livestockBuildingsDestroyed (imputable : Bool)                     -- g)
  | epizootic (fromNegligence : Bool)                                  -- h)
  | herdLoss (imputable maintainOrReplacePossible : Bool)              -- i)
  | other (recognised : Bool)                                          -- "nomeadamente"

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 2 a)–i) (vigor 1900-01-01). Whether a situation qualifies
as force majeure under its item's conditions. -/
def ForceMajeure.qualifies : ForceMajeure → Bool
  | .death => true
  | .incapacity s f => incapacityOver3Months s f
  | .familyMember e => e.deathOrIncapacityOver3Months && e.cohabits && e.significantShareOfWork && e.familyFarm
  | .expropriation w fo => w && !fo
  | .catastrophe sp => sp
  | .phytosanitary => true
  | .livestockBuildingsDestroyed imp => !imp
  | .epizootic neg => !neg
  | .herdLoss imp poss => !imp && !poss
  | .other r => r

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 1 (vigor 1900-01-01). Emparcelamento integral (or similar
public land restructuring under DL 384/88 / DL 103/90) extinguishes the commitment without refund only when the
candidatura cannot be altered under art. 74 n.º 3. -/
def landConsolidationExtinguishes (integralConsolidation alterationPossible : Bool) : Bool :=
  integralConsolidation && !alterationPossible

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 1, n.º 2 (vigor 1900-01-01). Commitment extinguished without
refund of the aid. -/
def extinguishedWithoutRefund (integralConsolidation alterationPossible : Bool)
    (fm : Option ForceMajeure) : Bool :=
  landConsolidationExtinguishes integralConsolidation alterationPossible ||
    (match fm with | some e => e.qualifies | none => false)

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 3 (vigor 1900-01-01). Last day (day number) for the written
notice to IFAP: 15 dias úteis counted from the occurrence. -/
def noticeDeadline (C : Cal) (occurrence : Date) : Nat := addC C.biz occurrence.toDays 15

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 3 (vigor 1900-01-01). Notice is timely if written and within
15 dias úteis, or later if duly justified and accepted by IFAP. -/
def noticeValid (C : Cal) (occurrence notice : Date) (written justifiedAndAccepted : Bool) : Bool :=
  written && (decide (notice.toDays ≤ noticeDeadline C occurrence) || justifiedAndAccepted)

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 4 (vigor 1900-01-01). Payment due for the year of the event:
the full annual payment if the commitment could not be met because of an n.º 1 / n.º 2 case and the payment
request was filed; otherwise this rule grants nothing (`none`). -/
def yearOfEventPayment (fullAnnual : Cents) (causedByCase paymentRequestFiled : Bool) : Option Cents :=
  if causedByCase && paymentRequestFiled then some fullAnnual else none

/-- Source: Portaria 50/2015 [decreto] art. 75 n.º 5 (vigor 1900-01-01). After a change of mandatory rules
(Reg. (UE) 1305/2013 art. 48), refusing the adaptation ends the commitment; no refund is due for the period
complied with. Returns the refund owed for that period (always 0) when the beneficiary refuses, `none` if the
commitment continues. -/
def refuseAdaptation (rulesChanged refuses : Bool) : Option Cents :=
  if rulesChanged && refuses then some 0 else none

/-! ## Art. 77 — reductions and exclusions -/

/-- Source: Portaria 50/2015 [decreto] art. 77 n.º 2 b) (vigor 1900-01-01). No payment request in two
consecutive years among the commitment years `y0 .. y0+n-1` (`filed y` = request filed in year `y`). -/
def twoConsecutiveMissed (filed : Nat → Bool) (y0 n : Nat) : Bool :=
  (List.range (n - 1)).any fun i => !filed (y0 + i) && !filed (y0 + i + 1)

/-- Source: Portaria 50/2015 [decreto] art. 77 n.º 2 (vigor 1900-01-01). Total refund of the aid and extinction of
the commitment: breach of any eligibility criterion, or two consecutive years without a payment request. -/
def totalRefund (eligibilityBreached : Bool) (filed : Nat → Bool) (y0 n : Nat) : Bool :=
  eligibilityBreached || twoConsecutiveMissed filed y0 n

/-- Source: Portaria 50/2015 [decreto] art. 77 n.º 3 (vigor 1900-01-01). Loss of membership of a grouping or
producer organisation: refund of that year's majorações. -/
def majorationRefund (majorationsOfYear : Cents) (lostMembership : Bool) : Cents :=
  if lostMembership then majorationsOfYear else 0

/-- Source: Portaria 50/2015 [decreto] art. 77 n.º 4 (vigor 1900-01-01). Condicionalidade breach (art. 6) reduces
the aid by the reduction fixed by EU / national law (`legalReduction`, an input), capped at the aid. -/
def afterConditionality (aid legalReduction : Cents) (breach : Bool) : Cents :=
  if breach then max 0 (aid - legalReduction) else aid

/-- Publication date of Portaria 50/2015 (DB header: "Série I de 2015-02-25"). -/
def publication : Date := ⟨2015, 2, 25⟩

/-- Source: Portaria 50/2015 [decreto] art. 77 n.º 5 (vigor 1900-01-01). Deadline for the separate diploma on
reductions and exclusions: 45 days from publication (continuous days, start day excluded). -/
def diplomaDeadline : Date := publication.addDays 45

/-! ## Art. 78 — transition -/

/-- Source: Portaria 50/2015 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Supported area did not fall by more
than 10 %. -/
def areaReductionWithin10 (before after : Nat) : Bool :=
  decide ((before - after) * 100 ≤ 10 * before)

/-- The earlier regulations whose commitments are covered by art. 78. -/
inductive OldRegime | p229B_2008 | p232A_2008 | p427A_2009 | otherRegime
  deriving DecidableEq

/-- Source: Portaria 50/2015 [decreto] art. 78 n.º 1 (vigor 1900-01-01). The portaria applies, until the end of
their term, to commitments taken in 2011, 2012 or 2013 under Portarias 229-B/2008, 232-A/2008, 427-A/2009, if
the area fell by at most 10 % and the payment request was filed in the PU 2015. -/
def transitionApplies (r : OldRegime) (yearTaken before after : Nat) (filedPU2015 : Bool) : Bool :=
  r != .otherRegime && (yearTaken == 2011 || yearTaken == 2012 || yearTaken == 2013) &&
    areaReductionWithin10 before after && filedPU2015

/-- Source: Portaria 50/2015 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Without the PU 2015 payment request a
covered commitment ceases, with no refund of aid received. -/
def transitionalCeasesWithoutRefund (r : OldRegime) (yearTaken : Nat) (filedPU2015 : Bool) : Bool :=
  r != .otherRegime && (yearTaken == 2011 || yearTaken == 2012 || yearTaken == 2013) && !filedPU2015

/-! ## Theorems -/

/-- "Superior a três meses" is strict: an incapacity from 2016-01-10 to 2016-04-10 does not qualify, one more
day does. -/
theorem incapacity_exactly_three_months_not_enough :
    (ForceMajeure.incapacity ⟨2016, 1, 10⟩ ⟨2016, 4, 10⟩).qualifies = false ∧
    (ForceMajeure.incapacity ⟨2016, 1, 10⟩ ⟨2016, 4, 11⟩).qualifies = true := by
  decide +kernel

/-- The n.º 3 notice deadline is never before 15 calendar days after the event, for any calendar. -/
theorem notice_deadline_at_least_15_days (C : Cal) (t : Date) :
    t.toDays + 15 ≤ noticeDeadline C t := addC_ge _ _ _

/-- Late notice is still valid when justified and accepted, whatever the delay. -/
theorem late_notice_saved_by_acceptance (C : Cal) (t n : Date) :
    noticeValid C t n true true = true := by
  simp [noticeValid]

/-- Under art. 77 n.º 2 b) a commitment where no two consecutive years are missed never triggers total refund on
that ground: in particular a single missed year does not. -/
theorem single_missed_year_no_total_refund (y0 n k : Nat) :
    totalRefund false (fun y => y != k) y0 n = false := by
  simp only [totalRefund, twoConsecutiveMissed, Bool.false_or, List.any_eq_false, List.mem_range]
  intro i _
  by_cases h : y0 + i = k
  · have : y0 + i + 1 ≠ k := by omega
    simp [this]
  · simp [h]

/-- By contrast, for a 2011–2013 commitment under the covered portarias, missing the single PU 2015 request
ends it (without refund), and the transitional regime does not apply. -/
theorem transitional_single_miss_ends_commitment (r : OldRegime) (h : r ≠ .otherRegime)
    (y before after : Nat) (hy : y = 2011 ∨ y = 2012 ∨ y = 2013) :
    transitionalCeasesWithoutRefund r y false = true ∧ transitionApplies r y before after false = false := by
  have hr : (r != OldRegime.otherRegime) = true := by simp [h]
  rcases hy with rfl | rfl | rfl <;> simp [transitionalCeasesWithoutRefund, transitionApplies, hr]

/-- 10 % boundary: on 1000 units, 900 left keeps the transitional regime, 899 left loses it. -/
theorem transition_ten_percent_boundary :
    transitionApplies .p232A_2008 2012 1000 900 true = true ∧
    transitionApplies .p232A_2008 2012 1000 899 true = false := by
  decide +kernel

/-- Art. 75 n.º 1 never applies while the candidatura can still be altered under art. 74 n.º 3. -/
theorem consolidation_needs_no_alteration (i : Bool) :
    landConsolidationExtinguishes i true = false := by
  simp [landConsolidationExtinguishes]

end Law.Acts.Portaria_50_2015.P014
