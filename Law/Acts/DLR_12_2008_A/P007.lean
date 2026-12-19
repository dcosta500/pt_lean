import Law.Common

/-!
# DLR 12/2008/A (Azores): statute of the regional public manager, articles 12 to 40 (batch 007)

## Articles formalized
* 12: requirements of a valid nomination (n.º 3-4), the prior parliamentary hearing for entities with direct
  regional participation above 50 % (n.º 7-8), and the pre-electoral blackout with its vacancy-and-urgency exception
  and the confirmation requirement (n.º 9).
* 12-A: the hearing procedure: 3 working days for the despacho, 20 days for the hearing, 5 days to send the report,
  and the 30-day backstop after which the nomination may proceed without the report.
* 13: three-year mandate, coincident within the same organ, renewable without limit.
* 15: the management-contract windows of n.º 2 (first three months of the year / three months from designation),
  its annual term capped at the end of the mandate, and the conditions for a specific severance regime (n.º 3).
* 19: incompatibilities (n.º 1-3), the authorisations for cross-designation (n.º 4-5), nullity of post-mandate
  contracts (n.º 6) and the kinship impediment (n.º 7).
* 23: dismissal for mere convenience: indemnity of the base salary up to the end of the mandate, capped at one year,
  and the reduction/refund of n.º 4.
* 26, 28: caps on non-executive pay (1/3, 1/2 with committee work, 2/3 in accumulation; no variable component), no
  extra pay for art. 17 n.º 4 accumulation with reversion to the company.
* 36: application to current mandates, service time frozen for suppressed supplementary pension plans, conditions to
  draw supplementary pensions, the one-year deadline to end incompatibilities without indemnity.
* 38: the end-2008 deadline to adapt company statutes and the prevalence of the diploma afterwards.
* 40: entry into force 60 days after publication (published 2008-05-19, so 2008-07-18).

## Modelling choices and readings
* Money in cents. Judgments ("devidamente fundamentada", "comprovadas idoneidade", "urgência", "especialmente
  fundamentada") are `Bool` inputs. Participation is a `Rate` in milli-percent (50 % = 50000).
* 23: the remaining mandate is counted in whole months by the caller; the one-year cap is 12 months. The n.º 4
  reduction is read per month: months × (manager salary − origin/new salary), floored at 0.
* 12-A: working days are computed with a caller-supplied holiday predicate (weekends always excluded); "vinte dias"
  and "cinco dias" are read as calendar days. The report itself (n.º 4) has no deadline, so the 5-day sending period
  of n.º 5 is counted from the report.
* 13 n.º 1 "em regra": the three years are the default; a different term is an input.
* 36 n.º 4: "no prazo máximo de um ano" counted from the entry into force (art. 40).

## Notes (not findings)
* 12-A: even with the report sent the same day as the hearing, a fully compliant chain (3 working days + 20 + 5)
  reaches exactly day 30 when the 3 working days span a weekend, and exceeds it if a holiday also falls in them
  (`art12A_compliant_chain_can_exceed_backstop`). The 30-day backstop of n.º 6 can therefore run out while the
  Assembly is within its deadlines. A design tension, not reported as a finding (n.º 6 is a deliberate backstop and
  "relatório" drafting already has no deadline).
* 12 n.º 7 speaks only of "nomeação", n.º 8 of "indigitado ou proposto": the committee hearing is mandatory also for
  candidates proposed for election (`hearingRequired`).
* 13 n.º 2 renews "nos termos do n.º 3 do artigo 12.º", i.e. by the same nomination procedure; no renewal limit.
* 26: with committee work the global cap (1/2) leaves room for a complement of up to 1/6 of the executive fixed pay
  above the 1/3 fixed cap (`art26_complement_room`).

## Left out
12 n.º 1 (qualitative profile beyond the Bool input), n.º 5-6 and n.º 10 (CReSAPRA competences; election under
commercial law), 15 n.º 1 (content of the contract), 19 n.º 8-9 (references to Lei 64/93 and a communication duty
without deadline), 23 n.º 2 (competence).
-/

namespace Law.Acts.DLR_12_2008_A.P007

open Law

/-! ## Art. 12 — designation -/

/-- Source: DLR 12/2008/A [corpo] art. 12 n.º 3 (vigor 1900-01-01). Formal requirements of a nomination. -/
structure NominationFile where
  /-- n.º 1: proven suitability, capacity, management experience, public-interest sense (judgment). -/
  profileOk : Bool
  /-- n.º 3: resolution of the Conselho do Governo Regional. -/
  byCouncilResolution : Bool
  /-- n.º 3: "devidamente fundamentada". -/
  reasoned : Bool
  /-- n.º 3: published in the Jornal Oficial with a CV note. -/
  publishedWithCV : Bool
  /-- n.º 3: proposed jointly by the finance member and the sector member. -/
  proposedByFinance : Bool
  proposedBySector : Bool
  /-- n.º 4: proposal accompanied by the (non-binding) CReSAPRA evaluation. -/
  cresapraEvaluationAttached : Bool
  /-- n.º 4: the CReSAPRA evaluation is favourable (irrelevant: non-binding). -/
  cresapraFavourable : Bool

/-- Source: DLR 12/2008/A [corpo] art. 12 n.º 1, n.º 3, n.º 4 (vigor 1900-01-01). The nomination meets the formal
requirements; the CReSAPRA evaluation must exist but its sense does not matter ("não vinculativa"). -/
def NominationFile.formallyValid (f : NominationFile) : Bool :=
  f.profileOk && f.byCouncilResolution && f.reasoned && f.publishedWithCV &&
  f.proposedByFinance && f.proposedBySector && f.cresapraEvaluationAttached

theorem cresapra_non_binding (f : NominationFile) :
    f.formallyValid = { f with cresapraFavourable := !f.cresapraFavourable }.formallyValid := rfl

/-- Source: DLR 12/2008/A [corpo] art. 12 n.º 7, n.º 8 (vigor 1900-01-01). A prior hearing in the Assembly is
required for the chair of the executive organ of a regional SPE entity with direct regional participation above 50 %
(milli-percent). -/
def hearingRequired (inRegionalSPE isExecutiveChair : Bool) (directParticipation : Rate) : Bool :=
  inRegionalSPE && isExecutiveChair && decide (directParticipation > 50000)

theorem hearing_not_required_at_exactly_half :
    hearingRequired true true 50000 = false := by decide

/-- Outcome of the pre-electoral blackout test. -/
inductive BlackoutOutcome
  | allowed
  | forbidden
  | allowedSubjectToConfirmation
  deriving DecidableEq, Repr

/-- Source: DLR 12/2008/A [corpo] art. 12 n.º 9 (vigor 1900-01-01). Between the calling of regional elections (or
the dismissal of the Government) and the parliamentary investiture of the new Government, no nomination or proposal
for election may occur, except with vacancy AND urgency; then it depends on confirmation by the new Government,
unless (for a proposal) the election has already taken place. -/
def blackout (inBlackoutPeriod vacancy urgency isElectionProposal electionHeld : Bool) : BlackoutOutcome :=
  if !inBlackoutPeriod then .allowed
  else if !(vacancy && urgency) then .forbidden
  else if isElectionProposal && electionHeld then .allowed
  else .allowedSubjectToConfirmation

/-- Vacancy alone (without urgency) does not lift the blackout. -/
theorem blackout_needs_both (p e : Bool) : blackout true true false p e = .forbidden := by
  cases p <;> cases e <;> rfl

/-! ## Art. 12-A — hearing procedure -/

/-- Working-day successor search: the date reached after `k` working days from `t` (weekends excluded,
`holiday` supplied by the caller). Bounded by `fuel` steps. -/
def addWorkingDays (holiday : Date → Bool) (t : Date) : Nat → (fuel : Nat := 400) → Date
  | 0, _ => t
  | _, 0 => t
  | k + 1, fuel + 1 =>
    let n := t.addDays 1
    if n.weekday ≥ 5 || holiday n then addWorkingDays holiday n (k + 1) fuel
    else addWorkingDays holiday n k fuel

/-- Source: DLR 12/2008/A [corpo] art. 12-A n.º 2 (vigor 1900-01-01). Deadline for the President of the Assembly
to send the communication to the committee: 3 working days after receipt. -/
def despachoDeadline (holiday : Date → Bool) (communication : Date) : Date :=
  addWorkingDays holiday communication 3

/-- Source: DLR 12/2008/A [corpo] art. 12-A n.º 3 (vigor 1900-01-01). The committee must hold the hearing within
20 days of the despacho. -/
def hearingDeadline (despacho : Date) : Date := despacho.addDays 20

/-- Source: DLR 12/2008/A [corpo] art. 12-A n.º 5 (vigor 1900-01-01). The report is sent to the President of the
Government within 5 days. -/
def reportSendingDeadline (report : Date) : Date := report.addDays 5

/-- Source: DLR 12/2008/A [corpo] art. 12-A n.º 6 (vigor 1900-01-01), art. 12 n.º 7 (vigor 1900-01-01). The
nomination may proceed once the report is received, or without it once thirty days have elapsed since the
communication. -/
def nominationMayProceed (communication today : Date) (reportReceived : Bool) : Bool :=
  reportReceived || decide ((communication.addDays 30) < today)

/-- With the report drafted the same day as the hearing, the latest compliant sending day is the despacho
span (calendar days taken by 3 working days) + 25. The backstop is exceeded as soon as the span is above 5, i.e.
whenever a holiday falls inside a weekend-spanning despacho period. -/
theorem art12A_compliant_chain_can_exceed_backstop (span : Nat) (h : span > 5) :
    span + 20 + 5 > 30 := by omega

/-- Concrete case: communication on Friday 2024-12-20, Christmas (25 Dec) a holiday: the despacho deadline is
Thursday 26 Dec, six calendar days later. -/
example : despachoDeadline (fun d => d == ⟨2024, 12, 25⟩) ⟨2024, 12, 20⟩ = ⟨2024, 12, 26⟩ := by
  decide +kernel

/-! ## Art. 13 — mandate -/

/-- Source: DLR 12/2008/A [corpo] art. 13 n.º 1, n.º 2 (vigor 2014-10-31). The mandate lasts three years as a rule
(another term only where the rule is displaced), and can be renewed successively without limit. -/
def mandateYears (exceptionalTerm : Option Nat) : Nat := exceptionalTerm.getD 3

/-- Source: DLR 12/2008/A [corpo] art. 13 n.º 2 (vigor 2014-10-31). Renewal: allowed any number of times, by the
procedure of art. 12 n.º 3. -/
def renewalAllowed (_previousMandates : Nat) (nominationValid : Bool) : Bool := nominationValid

theorem renewal_unlimited (n : Nat) : renewalAllowed n true = true := rfl

/-! ## Art. 15 — management contracts -/

/-- Add `k` calendar months, clamping the day to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: DLR 12/2008/A [corpo] art. 15 n.º 2 a), b) (vigor 1900-01-01). The contract is signed in time: for an
ongoing mandate, within the first three months of the year; for a new mandate, within three months of
designation. -/
def contractInTime (newMandate : Bool) (designation signing : Date) : Bool :=
  if newMandate then decide (signing ≤ addMonths designation 3) && decide (designation ≤ signing)
  else decide (signing.m ≤ 3)

/-- Source: DLR 12/2008/A [corpo] art. 15 n.º 2 (vigor 1900-01-01). The annual contract ends at the end of the
year or at the end of the manager's mandate, whichever is earlier. -/
def contractEnd (signing mandateEnd : Date) : Date :=
  let yearEnd : Date := ⟨signing.y, 12, 31⟩
  if mandateEnd < yearEnd then mandateEnd else yearEnd

/-- Source: DLR 12/2008/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). A specific severance regime is allowed only
exceptionally, for heightened management objectives, with prior authorisation by Council resolution. -/
def specificSeveranceAllowed (heightenedObjectives priorCouncilResolution : Bool) : Bool :=
  heightenedObjectives && priorCouncilResolution

example : addMonths ⟨2024, 11, 30⟩ 3 = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 19 — incompatibilities and impediments -/

/-- Source: DLR 12/2008/A [corpo] art. 19 n.º 1 (vigor 1900-01-01). A directing post in the regional, Azorean,
State administration or an independent regulator is incompatible, unless by inherence, non-executive, or in a
non-profit body. -/
def directingPostIncompatible (holdsDirectingPost byInherence nonExecutive nonProfit : Bool) : Bool :=
  holdsDirectingPost && !byInherence && !nonExecutive && !nonProfit

/-- Source: DLR 12/2008/A [corpo] art. 19 n.º 2, n.º 3 (vigor 1900-01-01). A non-executive manager may not hold
other activities in the same company (n.º 2); a non-executive manager or a member of the general-meeting board may
not hold activities in competing private companies of the same sector (n.º 3). -/
def nonExecutiveActivityForbidden (nonExecutive generalMeetingBoard sameCompany competingPrivateSameSector : Bool) :
    Bool :=
  (nonExecutive && sameCompany) || ((nonExecutive || generalMeetingBoard) && competingPrivateSameSector)

/-- Source: DLR 12/2008/A [corpo] art. 19 n.º 4, n.º 5 (vigor 1900-01-01). Designation of a non-executive manager to
another regional SPE company: special reasoning, plus authorisation of the finance member and the sector member of
the company where they serve when within the regional business sectors; not needed for art. 17 n.º 4 companies. -/
def crossDesignationAllowed (art17n4Company speciallyReasoned withinRegionalSectors authFinance authSector : Bool) :
    Bool :=
  art17n4Company || (speciallyReasoned && (!withinRegionalSectors || (authFinance && authSector)))

/-- Source: DLR 12/2008/A [corpo] art. 19 n.º 6 (vigor 1900-01-01). A contract signed during the mandate with the
companies of n.º 2-4, to run after cessation, is null unless both members of Government expressly authorised it. -/
def postMandateContractNull (signedDuringMandate runsAfterCessation withListedCompany authFinance authSector : Bool) :
    Bool :=
  signedDuringMandate && runsAfterCessation && withListedCompany && !(authFinance && authSector)

/-- Relationship of the manager with the interested person. -/
inductive Relation
  | self
  | represented
  | spouse
  | lineal (blood : Bool) (degree : Nat)
  | collateral (blood : Bool) (degree : Nat)
  | commonHousehold
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 12/2008/A [corpo] art. 19 n.º 7 (vigor 1900-01-01). The manager must declare themselves impeded when
the interest is their own (or as representative / business manager), their spouse's, a relative or in-law in the
direct line (any degree) or up to the 2nd degree collateral, or a person in common household. -/
def impeded : Relation → Bool
  | .self | .represented | .spouse | .commonHousehold => true
  | .lineal _ d => decide (d ≥ 1)
  | .collateral _ d => decide (d ≤ 2)
  | .other => false

/-- Siblings (2nd collateral degree) impede; cousins (4th) and uncles/nephews (3rd) do not. -/
theorem impeded_collateral (b : Bool) :
    impeded (.collateral b 2) = true ∧ impeded (.collateral b 3) = false := by
  cases b <;> decide

/-! ## Art. 23 — dismissal for mere convenience -/

/-- Source: DLR 12/2008/A [corpo] art. 23 n.º 3 (vigor 2009-10-15). Indemnity: base salary up to the end of the
mandate, capped at one year (12 months). -/
def convenienceIndemnity (monthlyBase : Cents) (monthsRemaining : Nat) : Cents :=
  monthlyBase * (min monthsRemaining 12 : Nat)

/-- Source: DLR 12/2008/A [corpo] art. 23 n.º 4 (vigor 2009-10-15). On return to the origin post, or taking a post
in the regional public sector within that period, the indemnity is reduced to the salary difference (manager minus
origin/new salary), never negative. -/
def reducedIndemnity (monthlyBase otherSalary : Cents) (monthsRemaining : Nat) : Cents :=
  max 0 (monthlyBase - otherSalary) * (min monthsRemaining 12 : Nat)

/-- Source: DLR 12/2008/A [corpo] art. 23 n.º 4 (vigor 2009-10-15). The part already paid above the reduced amount
must be returned. -/
def indemnityRefund (paid monthlyBase otherSalary : Cents) (monthsRemaining : Nat) : Cents :=
  max 0 (paid - reducedIndemnity monthlyBase otherSalary monthsRemaining)

theorem indemnity_capped (b : Cents) (hb : 0 ≤ b) (m : Nat) :
    convenienceIndemnity b m ≤ b * 12 := by
  unfold convenienceIndemnity
  have : ((min m 12 : Nat) : Int) ≤ 12 := by omega
  exact Int.mul_le_mul_of_nonneg_left this hb

theorem reduced_le_full (b o : Cents) (hb : 0 ≤ b) (ho : 0 ≤ o) (m : Nat) :
    reducedIndemnity b o m ≤ convenienceIndemnity b m := by
  unfold reducedIndemnity convenienceIndemnity
  simp only [Cents] at *
  have hm : (0 : Int) ≤ ((min m 12 : Nat) : Int) := Int.natCast_nonneg _
  have : max 0 (b - o) ≤ b := Int.max_le.mpr ⟨hb, by omega⟩
  exact Int.mul_le_mul_of_nonneg_right this hm

/-! ## Arts. 26 and 28 — non-executive pay -/

/-- Source: DLR 12/2008/A [corpo] art. 26 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). Non-executive pay is lawful when:
no variable component; fixed pay ≤ 1/3 of executive fixed pay; with effective committee work, fixed + complement ≤
1/2 of executive fixed pay (no complement otherwise). -/
def nonExecutivePayOk (execFixed fixed complement variablePay : Cents) (committeeWork : Bool) : Bool :=
  variablePay == 0 && decide (0 ≤ fixed) && decide (0 ≤ complement) && decide (3 * fixed ≤ execFixed) &&
  (if committeeWork then decide (2 * (fixed + complement) ≤ execFixed) else complement == 0)

/-- With committee work, room above the 1/3 fixed cap is up to 1/6 of the executive pay. -/
theorem art26_complement_room (e : Cents) :
    nonExecutivePayOk (6 * e) (2 * e) e 0 true = true ↔ 0 ≤ e := by
  unfold nonExecutivePayOk
  simp only [Cents] at *
  constructor
  · intro h; simp at h; omega
  · intro h; simp; omega

/-- Source: DLR 12/2008/A [corpo] art. 28 n.º 2 (vigor 1900-01-01). In accumulation under art. 19 n.º 4, total
non-executive pay ≤ 2/3 of the highest executive fixed pay. -/
def accumulatedPayOk (highestExecFixed accumulated : Cents) : Bool :=
  decide (3 * accumulated ≤ 2 * highestExecFixed)

/-- Source: DLR 12/2008/A [corpo] art. 28 n.º 1, n.º 3 (vigor 1900-01-01). Accumulation under art. 17 n.º 4 gives no
additional pay; what would be due reverts to the company where the manager serves. Returns (paid to manager,
reverted to company). -/
def art17n4Accumulation (wouldBeDue : Cents) : Cents × Cents := (0, wouldBeDue)

/-- Two non-executive posts each at the art. 26 n.º 1 maximum (1/3 of the same executive pay) exactly meet the
art. 28 n.º 2 cap. -/
theorem two_max_posts_meet_cap (e : Cents) : accumulatedPayOk (3 * e) (e + e) = true := by
  unfold accumulatedPayOk; simp only [Cents] at *; simp; omega

/-! ## Art. 40 — entry into force; Art. 36 and 38 — transitional rules -/

/-- Source: DLR 12/2008/A [corpo] art. 40 (vigor 1900-01-01). Entry into force 60 days after publication
(Diário da República of 2008-05-19). -/
def entryIntoForce : Date := Date.addDays ⟨2008, 5, 19⟩ 60

theorem entryIntoForce_eq : entryIntoForce = ⟨2008, 7, 18⟩ := by decide

/-- Source: DLR 12/2008/A [corpo] art. 36 n.º 2 (vigor 1900-01-01). For suppressed supplementary pension plans
whose requirements were met at entry into force, only service until that date counts. -/
def countedServiceDays (serviceUntilEntry totalService : Nat) : Nat := min serviceUntilEntry totalService

/-- Source: DLR 12/2008/A [corpo] art. 36 n.º 3 (vigor 1900-01-01). Supplementary retirement benefits can be drawn
only after ceasing as manager, with the general retirement requirements met and retirement actually taken. -/
def supplementaryPensionPayable (ceasedFunctions generalRequirementsMet retired : Bool) : Bool :=
  ceasedFunctions && generalRequirementsMet && retired

/-- Source: DLR 12/2008/A [corpo] art. 36 n.º 1, n.º 4 (vigor 1900-01-01). The diploma applies to current mandates;
nonconforming incompatibility or accumulation must end within one year of entry into force. -/
def incompatibilityDeadline : Date := ⟨entryIntoForce.y + 1, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: DLR 12/2008/A [corpo] art. 36 n.º 4, n.º 5 (vigor 1900-01-01). A nonconforming manager after the
deadline must have ended the mandate; the mandate ending this way gives no indemnity or subvention. -/
def transitionalCessationIndemnity (_wouldOtherwiseBeDue : Cents) : Cents := 0

def transitionalBreach (nonconforming : Bool) (today : Date) : Bool :=
  nonconforming && decide (incompatibilityDeadline < today)

theorem incompatibilityDeadline_eq : incompatibilityDeadline = ⟨2009, 7, 18⟩ := by decide

/-- Source: DLR 12/2008/A [corpo] art. 38 n.º 1, n.º 2 (vigor 1900-01-01). Statutes of regional public companies
must be adapted by the end of 2008; after that, the diploma prevails over non-adapted statutes, save special sectoral
legislation. -/
def diplomaPrevailsOverStatute (statuteConflicts statuteAdapted specialSectoralLaw : Bool) (today : Date) : Bool :=
  statuteConflicts && !statuteAdapted && !specialSectoralLaw && decide ((⟨2008, 12, 31⟩ : Date) < today)

end Law.Acts.DLR_12_2008_A.P007
