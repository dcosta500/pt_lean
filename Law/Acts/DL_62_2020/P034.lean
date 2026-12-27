import Law.Common
import Law.Prazos.Suspensos

/-!
# DL 62/2020 (Sistema Nacional de Gás) — batch 034

## Articles formalized
[decreto]: 135 (OTI management independence: ERSE three-week objection window, objection grounds, three-year /
six-month cooling-off with the majority rule, four-year post-term ban), 139 (compliance officer: timing of
investment proposals, duty to report a blocked investment due in the next three years), 141 (ERSE's duty and
choice of measures when the OTI drops a PDIRG investment for the next three years; conditions only for the tender
route; cost pass-through), 143 (legal separation of the distribution operator; exemption below 100 000
clients; VIU instructions), 144 (compliance programme for vertically integrated DSOs with ≥ 100 000 clients),
152 (exemption for new infrastructure: conditions, third-country consultation period ≤ 3 months, lapse of the
Commission approval after 2 / 5 years), 157 n.º 3 (revision of compliance programmes within three months),
158 n.os 6-7 (six-month / three-month implementation deadlines).
[anexo] (Bases of the RNTIAT concession): III (term ≤ 30 years; renewal notice ≥ 2 years), X (tacit
authorisation of write-offs in 30 days; immovables need ministerial authorisation; nullity), XII (share
encumbrance / transfer: tacit authorisation in 60 days, financing exception, 30-day communication), XIII (60-day
tacit authorisation of deliberations and shareholder agreements), XIV (financial autonomy ratio > 20 %),
XIX (information within 10 working days), XXIII (36-hour notice of interruptions), XXIX (biennial submission by the
end of Q1 of odd years), XXXI (monthly reserves report by day 15), XXXII (caução of 10 000 000 €, 30-day
replenishment, release one year after extinction), XXXIX (contractual fines ≤ 10 000 000 € / 5 000 000 €,
periodic penalty ≤ 5 % per day up to 5 000 000 €, prior notice, 20-day payment), XL (sequestration; rescission
after 6 months), XLI (presumed quitação one year after extinction), XLII (concedente's powers in the last two
years), XLIV (rescue after 15 years with one year's notice; net book value).

## Modelling choices and readings
* Money in cents (`Law.Cents`). Dates are `Law.Date`; periods in months / years use `Law.Prazos.addMonths`
  (CC 279 c)). Periods in days that the text does not qualify (30, 60 days, three weeks) are given as a count of
  days already elapsed in whichever counting regime applies (CC or CPA): the regime is not stated, so we do not fix
  it. Base XIX's "10 dias úteis" uses `Law.Prazos.addC` over a calendar's business days.
* Tacit approvals (Base X n.º 2, XII n.º 5, XIII n.º 3) and art. 135 n.º 3 share one model, `tacitOutcome`:
  an express reply inside the window decides; a refusal / objection after the window is too late; silence until the
  window closes means approval.
  The last day of the window is inside it, so a silence approves only from the next day (day `w + 1`
  of consecutive days). The other reading: on the last day itself.
* Art. 135 n.º 10: «durante um período de quatro anos após o termo» includes the fourth anniversary
  (Código Civil, art. 279 c)). The other reading: the ban is over on that day.
* Base XL n.º 7: that the sequestro lasts «por seis meses» is time elapsed, so the option arises the
  day after the last one (Código Civil, art. 279 c)); a Sunday or holiday does not move it. The
  other reading applies art. 279 e) and waits for the next working day.
* A lapse, a release after a waiting period and a silence count only once the last day has passed
  (Código Civil, art. 279 c)): the approval of art. 152 n.º 9, the release of the caução «um ano
  após a data da extinção» (Base XXXII n.º 6) and the quitação presumed when, «decorrido um ano»,
  there is no contrary declaration (Base XLI n.º 3). The other reading: they arise on the
  anniversary itself.
* Art. 135 n.º 4 lists the only grounds of objection; an objection on other grounds is treated as not raised.
  "Maioria" (n.º 5) is read as strictly more than half.
* "Nos três anos seguintes" (art. 139 n.º 2, art. 141 n.º 1) read as planned year p with y < p ≤ y + 3.
* Art. 143 n.º 7 is read with "que não excedam os termos do plano financeiro" qualifying the instructions on
  construction / improvement only; instructions on daily operation are always barred.
* Base XIV: the "rácio de autonomia financeira" is not defined in the text; we take equity / total assets.
* Base XLIV n.º 1: "decorridos ... 15 anos ... mediante notificação ... com pelo menos um ano de antecedência"
  admits two readings (15 years elapsed at notice, or at the rescue itself); both are encoded and
  `rescue_readings_differ` shows they differ. Compensation (n.º 4) only has to "atender" to the net book value and lost
  profits, so we encode the net book value (n.os 5-6), not a closed formula.
* Base XXXIX n.º 8 updates "o valor máximo das multas" yearly; whether the separate 5 000 000 € global ceiling of the
  periodic penalty (n.º 2 b)) is also updated is not said. `spcTotal` takes both ceilings as parameters;
  `spc_cap_day20` shows that with the base values the global ceiling is reached exactly on day 20.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
  The year of the rescue notice (Base XLIV) runs from the notice instead, as its n.º 2 says:
  «decorrido o período de um ano sobre a notificação do resgate».
* Fixed dates for an act (Bases XXIX n.º 3 and XXXI n.º 2) pass from a Sunday or holiday to the next
  working day (`passaFim`; DL 47344/1966 [anexo] arts. 279 e) and 296); a Saturday does not pass.
  The other reading: the day the text names.

## Notes (not findings)
* Art. 143 n.º 9 exempts "a forma de comunicação prevista na alínea e) do n.º 2"; communication / image is in
  alínea d), alínea e) is about shareholdings. Since n.º 9 also exempts "a separação jurídica prevista no presente
  artigo" as a whole, the miscitation changes nothing: small distributors are outside the whole article.
* Art. 157 n.º 3 dates the revision from the RRC revision "ao abrigo do n.º 3 do artigo seguinte"; art. 158
  n.º 3 (current text, vigor 2025-05-22) keeps Portaria 1213/2010 in force and says nothing about the RRC. The trigger
  (publication of the RRC revision) is still identifiable, so the rule is unaffected.
* Art. 143 n.º 9 (< 100 000 clients: no separation) and art. 144 n.º 1 (≥ 100 000 clients: compliance programme)
  meet exactly at 100 000 (`programme_implies_separation`, `thresholds_partition`).
* Base III n.º 2 (renewal notice ≥ 2 years before the term) and Base XLII n.º 1 (concedente's powers in the last two
  years) meet only at the edge (`renewal_notice_not_inside_window`).
* Base XXXII n.º 6 (caução released one year after extinction) and Base XLI n.º 3 (quitação presumed after one
  year) coincide (`caucao_release_with_quitacao`).
* Base X: useful movable assets can never be transferred, immovables can with ministerial authorisation
  (`movable_stricter_than_immovable`): asymmetric but consistent with n.º 1 "sem prejuízo dos números seguintes".
* Art. 158 n.os 6-7 deadlines expired in 2021 (`art158_deadlines_spent`).

## Findings
None.

## Left out
Art. 135 n.os 1-2, 9 (competence, information, complaint), art. 139 n.os 1 a)-f) and 3 (functions), art. 143 n.os
1-6 except as Bool inputs, art. 144 n.os 2-7 (content and approval of the programme), art. 152 n.os 2-4, 6-8
(procedure), art. 157 n.os 1-2 and art. 158 n.os 1-5 (continuity of earlier acts), Bases XLI n.os 1-2, 4 and XLII
n.º 2 (effects and procedure). The CPI updates (Base XXXII n.º 5, XXXIX n.º 8) take the index as an input.
Triaged: Base XXV.
-/

namespace Law.Acts.DL_62_2020.P034

open Law Law.Prazos

/-! ## Shared: tacit approval / absence of objection within a window -/

/-- Reply of an authority to a request or notification. -/
inductive Reply
  | approve (day : Nat)
  | refuse (day : Nat)
  | silence
  deriving DecidableEq, Repr

/-- Outcome of a request on day `t` (days counted since receipt), given a window of `w` days; a
silence approves once the last of them has passed. `some true` = approved, `some false` = refused,
`none` = still pending. -/
def tacitOutcome (w : Nat) (r : Reply) (t : Nat) : Option Bool :=
  match r with
  | .approve d => if d ≤ t then some true else if w < t then some true else none
  | .refuse d => if d ≤ w ∧ d ≤ t then some false else if w < t then some true else none
  | .silence => if w < t then some true else none

/-- No approval on the thirtieth day; there is one on the thirty-first. -/
example : [30, 31].map (tacitOutcome 30 .silence) = [none, some true] := by decide

/-- A refusal sent after the window never defeats the tacit approval. -/
theorem late_refusal_ineffective (w d t : Nat) (hd : w < d) (ht : w < t) :
    tacitOutcome w (.refuse d) t = some true := by
  unfold tacitOutcome
  have : ¬ (d ≤ w ∧ d ≤ t) := by omega
  simp [this, ht]

/-- Once the window has closed, the request is never pending. -/
theorem decided_after_window (w t : Nat) (r : Reply) (ht : w < t) :
    (tacitOutcome w r t).isSome := by
  cases r with
  | approve d => unfold tacitOutcome; by_cases h : d ≤ t <;> simp [h, ht]
  | refuse d => unfold tacitOutcome; by_cases h : d ≤ w ∧ d ≤ t <;> simp [h, ht]
  | silence => simp [tacitOutcome, ht]

/-! ## Art. 135 -/

/-- Source: DL 62/2020 [decreto] art. 135 n.º 3 (vigor 1900-01-01). "Três semanas" from notification of ERSE,
in days. -/
def oti135Window : Nat := 3 * 7

/-- Source: DL 62/2020 [decreto] art. 135 n.º 4 (vigor 1900-01-01). ERSE may object only on doubts about the
professional independence of the appointee (a) or about the justification of an early termination (b). -/
def validObjectionGround (independenceDoubt earlyTerminationDoubt : Bool) : Bool :=
  independenceDoubt || earlyTerminationDoubt

/-- Source: DL 62/2020 [decreto] art. 135 n.º 3 (vigor 1900-01-01). The supervisory organ's decision produces
effects on day `t` after notification of ERSE iff ERSE has not raised a valid objection within three weeks
(`objectionDay = none` when no objection). `some true` = effective, `some false` = blocked, `none` = pending. -/
def otiDecisionEffect (objectionDay : Option Nat) (independenceDoubt earlyTerminationDoubt : Bool)
    (t : Nat) : Option Bool :=
  match objectionDay with
  | some d =>
      if validObjectionGround independenceDoubt earlyTerminationDoubt then
        tacitOutcome oti135Window (.refuse d) t
      else tacitOutcome oti135Window .silence t
  | none => tacitOutcome oti135Window .silence t

/-- An objection without one of the n.º 4 grounds cannot stop the decision. -/
theorem objection_without_ground (d : Option Nat) (t : Nat) (ht : 21 < t) :
    otiDecisionEffect d false false t = some true := by
  cases d <;> simp [otiDecisionEffect, validObjectionGround, tacitOutcome, oti135Window] <;> omega

/-- Source: DL 62/2020 [decreto] art. 135 n.º 5 (vigor 1900-01-01). Look-back for the majority: three years. -/
def coolingMajorityMonths : Nat := 36

/-- Source: DL 62/2020 [decreto] art. 135 n.º 6 (vigor 1900-01-01). Look-back for the other managers: six months. -/
def coolingOthersMonths : Nat := 6

/-- A manager / board member: months since the last position, interest or business tie with the VIU, its
group companies or majority shareholders (OTI itself excluded); `none` = never. -/
structure Member where
  monthsSinceVIUTie : Option Nat
  deriving DecidableEq, Repr

/-- Clean over a look-back of `k` months. -/
def Member.cleanFor (m : Member) (k : Nat) : Bool :=
  match m.monthsSinceVIUTie with
  | none => true
  | some n => decide (k ≤ n)

/-- Source: DL 62/2020 [decreto] art. 135 n.º 5 e n.º 6 (vigor 1900-01-01). The management complies iff a
strict majority is clean over three years and every one of the others is clean over six months. -/
def managementComplies (ms : List Member) : Bool :=
  2 * (ms.filter (·.cleanFor coolingMajorityMonths)).length > ms.length &&
    ms.all (·.cleanFor coolingOthersMonths)

/-- Three-year clean implies six-month clean, so a fully three-year-clean (non-empty) board complies. -/
theorem all_strict_complies (ms : List Member) (hne : ms ≠ []) (h : ∀ m ∈ ms, m.cleanFor 36 = true) :
    managementComplies ms = true := by
  have hf : ms.filter (·.cleanFor coolingMajorityMonths) = ms := by
    apply List.filter_eq_self.mpr; intro m hm; exact h m hm
  have hlen : 0 < ms.length := List.length_pos_iff.mpr hne
  simp only [managementComplies, hf, Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true]
  refine ⟨by omega, ?_⟩
  intro m hm
  have := h m hm
  unfold Member.cleanFor at *
  cases hx : m.monthsSinceVIUTie <;> simp_all [coolingOthersMonths] <;> omega

/-- Exactly half clean over three years is not a majority. -/
theorem half_is_not_majority :
    managementComplies [⟨none⟩, ⟨some 12⟩] = false := by decide

/-- Source: DL 62/2020 [decreto] art. 135 n.º 10 e n.º 11 (vigor 1900-01-01). Managers, board members, executive
managers and their direct reports on network matters may not enter any relation with the VIU, its group
companies or majority shareholders until four years after the end of their contract / mandate. -/
def postTermBanned (termEnd today : Date) : Bool := decide (today ≤ addMonths termEnd 48)

/-- A term that ended on 10 March 2022: the ban still holds on 10 March 2026. -/
example : [10, 11].map (fun d => postTermBanned ⟨2022, 3, 10⟩ ⟨2026, 3, d⟩) = [true, false] := by
  decide

/-- Source: DL 62/2020 [decreto] art. 135 n.º 7 e n.º 8 (vigor 1900-01-01). While in office (managers, board and all
OTI staff): no functions, ties, interests or remuneration from the VIU side (OTI excluded), and pay not dependent on
VIU results other than the OTI's. -/
def inOfficeCompliant (functionOrTieWithVIU interestInVIU paidByVIU payLinkedToVIUResults : Bool) : Bool :=
  !functionOrTieWithVIU && !interestInVIU && !paidByVIU && !payLinkedToVIUResults

/-! ## Art. 139 and 141 -/

/-- "Nos três anos seguintes": planned year `p` lies in the three years after year `y`. -/
def inNextThreeYears (y p : Nat) : Bool := decide (y < p ∧ p ≤ y + 3)

/-- Source: DL 62/2020 [decreto] art. 139 n.º 1 g) (vigor 1900-01-01). Investment proposals reach ERSE no later
than their presentation to the OTI supervisory organ. -/
def proposalTimely (sentToERSE presentedToSupervisor : Nat) : Bool := decide (sentToERSE ≤ presentedToSupervisor)

/-- Source: DL 62/2020 [decreto] art. 139 n.º 2 (vigor 1900-01-01). The compliance officer must report when the VIU
(general meeting or its supervisory members) blocks a deliberation, delaying or preventing a network investment
that the ten-year plan places in the next three years. -/
def complianceMustReport (viuBlocked delaysOrPrevents : Bool) (y plannedYear : Nat) : Bool :=
  viuBlocked && delaysOrPrevents && inNextThreeYears y plannedYear

/-- Source: DL 62/2020 [decreto] art. 141 n.º 1 (vigor 1900-01-01). The OTI must notify ERSE, with reasons, of any
decision not to carry out a PDIRG investment planned for the next three years. -/
def otiMustNotify (decidesNotToInvest : Bool) (y plannedYear : Nat) : Bool :=
  decidesNotToInvest && inNextThreeYears y plannedYear

/-- Measures of art. 141 n.º 2. -/
inductive Measure | order | tender | capitalIncrease
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [decreto] art. 141 n.º 2 (vigor 1900-01-01). ERSE is bound to adopt one of the measures
when the OTI's reasons are not compelling and outside its control and the investment is still justified. -/
def erseMustAct (reasonsCompellingAndExternal stillJustified : Bool) : Bool :=
  !reasonsCompellingAndExternal && stillJustified

/-- Source: DL 62/2020 [decreto] art. 141 n.º 3 (vigor 1900-01-01). Conditions (third-party financing, building,
OTI operation) may be imposed only when ERSE chose the tender. -/
def conditionsAllowed (m : Measure) : Bool := m == .tender

/-- Source: DL 62/2020 [decreto] art. 141 n.º 4 (vigor 1900-01-01). OTI's duty to inform investors, connect and
facilitate, in the tender and capital-increase routes. -/
def otiMustAssistInvestors (m : Measure) : Bool := m == .tender || m == .capitalIncrease

/-- Source: DL 62/2020 [decreto] art. 141 n.º 6 (vigor 1900-01-01). Costs go to the global-use tariff (or another
tariff on all consumers) whenever ERSE used its n.º 2 powers. -/
def costsPassedToAllConsumers (ersUsedPowers : Bool) : Bool := ersUsedPowers

/-- The report duty of the compliance officer (139 n.º 2) covers the same window as the OTI's notification
duty (141 n.º 1). -/
theorem same_three_year_window (y p : Nat) :
    complianceMustReport true true y p = otiMustNotify true y p := rfl

/-! ## Art. 143 and 144 -/

/-- Source: DL 62/2020 [decreto] art. 143 n.º 9 (vigor 1900-01-01). Client threshold: 100 000. -/
def dsoClientThreshold : Nat := 100000

/-- Source: DL 62/2020 [decreto] art. 143 n.º 1 e n.º 9 (vigor 1900-01-01). Legal separation (and the article's
criteria) is required unless the distributor serves fewer than 100 000 clients. -/
def legalSeparationRequired (clients : Nat) : Bool := decide (dsoClientThreshold ≤ clients)

/-- Source: DL 62/2020 [decreto] art. 143 n.º 2 a) a e) (vigor 1900-01-01). Minimum criteria of independence. -/
def separationCriteriaMet (managersInOtherGasCos interestsUnprotected hasPublishedCode
    differentiatedImage holdsStakeInOtherGasCos : Bool) : Bool :=
  !managersInOtherGasCos && !interestsUnprotected && hasPublishedCode && differentiatedImage &&
    !holdsStakeInOtherGasCos

/-- Source: DL 62/2020 [decreto] art. 143 n.º 7 (vigor 1900-01-01). A VIU instruction to its DSO is barred if it
concerns daily operation, or specific construction / improvement decisions within the approved financial plan. -/
def viuInstructionBarred (dailyOperation constructionDecision exceedsApprovedPlan : Bool) : Bool :=
  dailyOperation || (constructionDecision && !exceedsApprovedPlan)

/-- Source: DL 62/2020 [decreto] art. 144 n.º 1 (vigor 1900-01-01). Compliance programme for DSOs in a vertically
integrated undertaking serving 100 000 clients or more. -/
def complianceProgrammeRequired (verticallyIntegrated : Bool) (clients : Nat) : Bool :=
  verticallyIntegrated && decide (100000 ≤ clients)

theorem programme_implies_separation (vi : Bool) (c : Nat) (h : complianceProgrammeRequired vi c = true) :
    legalSeparationRequired c = true := by
  simp [complianceProgrammeRequired, legalSeparationRequired, dsoClientThreshold] at *; omega

/-- For an integrated DSO the two thresholds meet exactly: programme iff separation. -/
theorem thresholds_partition (c : Nat) :
    complianceProgrammeRequired true c = legalSeparationRequired c := rfl

/-- Source: DL 62/2020 [decreto] art. 157 n.º 3 (vigor 1900-01-01). Compliance programmes (art. 123, 137, 144) are
revised within three months of publication of the revised RRC. -/
def programmeRevisionDeadline (rrcRevisionPublished : Date) : Date := addMonths rrcRevisionPublished 3

/-! ## Art. 152 -/

/-- Source: DL 62/2020 [decreto] art. 152 n.º 1 a) a d) (vigor 1900-01-01). Conditions for the exemption (b's legal
separation is waived for capacity increases / changes of existing infrastructure). -/
def exemptionEligible (wouldNotInvestOtherwise capacityIncreaseOrChange separateOwner chargesFees
    noHarmToCompetitionMarketSecurity : Bool) : Bool :=
  wouldNotInvestOtherwise && (capacityIncreaseOrChange || separateOwner) && chargesFees &&
    noHarmToCompetitionMarketSecurity

/-- Source: DL 62/2020 [decreto] art. 152 n.º 5 (vigor 1900-01-01). The period fixed for third countries'
reaction must be reasonable and no longer than three months. -/
def consultationPeriodOk (consultationDate periodEnd : Date) (reasonable : Bool) : Bool :=
  reasonable && decide (periodEnd ≤ addMonths consultationDate 3)

/-- Source: DL 62/2020 [decreto] art. 152 n.º 9 (vigor 1900-01-01). The Commission's approval lapses two years
after adoption if construction has not started, or five years after if not operational, unless the Commission
attributes the delay to major obstacles beyond the holder's control. -/
def approvalLapsed (adoption today : Date) (constructionStarted operational excusedDelay : Bool) : Bool :=
  !excusedDelay &&
    ((!constructionStarted && decide (addMonths adoption 24 < today)) ||
     (!operational && decide (addMonths adoption 60 < today)))

/-- Adopted on 4 March 2024, without construction: on 4 March 2026 the approval has not lapsed. -/
example : [4, 5].map (fun d => approvalLapsed ⟨2024, 3, 4⟩ ⟨2026, 3, d⟩ false false false) =
    [false, true] := by
  decide

/-- An operational infrastructure (hence started) never lapses. -/
theorem operational_never_lapses (a t : Date) (e : Bool) :
    approvalLapsed a t true true e = false := by
  cases e <;> simp [approvalLapsed]

/-! ## Art. 158 -/

/-- Source: DL 62/2020 [decreto] art. 158 n.º 6 (vigor 2025-05-22). Regulations of n.º 2 amended within six months
of publication (DR of 2020-08-28). -/
def regulationsAmendDeadline : Date := addMonths ⟨2020, 8, 28⟩ 6

/-- Source: DL 62/2020 [decreto] art. 158 n.º 7 (vigor 2025-05-22). Portaria fixing registration fees within three
months (start given as input: the text names none). -/
def feesPortariaDeadline (start : Date) : Date := addMonths start 3

theorem art158_deadlines_spent :
    regulationsAmendDeadline < snapshot ∧ feesPortariaDeadline ⟨2020, 8, 28⟩ < snapshot := by decide

/-! ## Base III, XLII, XLIV — duration, final years, rescue -/

/-- Source: DL 62/2020 [anexo] art. Base III n.º 1 (vigor 1900-01-01). Term ≤ 30 years from signature. -/
def concessionTermOk (signature termEnd : Date) : Bool := decide (termEnd ≤ addMonths signature 360)

/-- Source: DL 62/2020 [anexo] art. Base III n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Intention to renew notified at least two years before the
term. -/
def renewalNoticeTimely (notice termEnd : Date) : Bool := decide (notice ≤ mesesAntes termEnd 24)

/-- Notice on 29 February 2028 for 28 February 2030: the last day was 28 February 2028. -/
example : renewalNoticeTimely ⟨2028, 2, 29⟩ ⟨2030, 2, 28⟩ = false := by decide

/-- Source: DL 62/2020 [anexo] art. Base XLII n.º 1 (vigor 1900-01-01). The concedente's transition powers apply
in the last two years of the term. -/
def inFinalTwoYears (today termEnd : Date) : Bool := decide (today < termEnd ∧ termEnd ≤ addMonths today 24)

/-- A month has at most 31 days. -/
theorem daysInMonth_le_31 (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- A timely notice inside the final two years was given on the last day. -/
theorem renewal_notice_not_inside_window (n e : Date) (hn : n.valid = true) (he : e.valid = true)
    (hy : 2 ≤ e.y) (h1 : renewalNoticeTimely n e = true) (h2 : inFinalTwoYears n e = true) :
    n.key = (mesesAntes e 24).key := by
  simp only [renewalNoticeTimely, inFinalTwoYears, decide_eq_true_eq] at h1 h2
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hn he
  have a : n.key ≤ (mesesAntes e 24).key := h1
  have c : e.key ≤ (addMonths n 24).key := h2.2
  have d1 := daysInMonth_le_31 n.y n.m
  have d2 := daysInMonth_le_31 e.y e.m
  simp only [mesesAntes, addMonths, Date.key] at a c ⊢
  omega

/-- Source: DL 62/2020 [anexo] art. Base XLIV n.º 1 (vigor 1900-01-01). Reading A: public interest, notice sent
when 15 years have elapsed, rescue at least one year after notice. -/
def rescueOkA (start notice rescue : Date) (publicInterest : Bool) : Bool :=
  publicInterest && decide (addMonths start 180 ≤ notice) && decide (addMonths notice 12 ≤ rescue)

/-- Source: DL 62/2020 [anexo] art. Base XLIV n.º 1 (vigor 1900-01-01). Reading B: the rescue itself takes place
after 15 years, notice at least one year before it. -/
def rescueOkB (start notice rescue : Date) (publicInterest : Bool) : Bool :=
  publicInterest && decide (addMonths start 180 ≤ rescue) && decide (addMonths notice 12 ≤ rescue)

theorem rescueA_implies_B (s n r : Date) (p : Bool) (h : rescueOkA s n r p = true)
    (hn : n.key ≤ (addMonths n 12).key) : rescueOkB s n r p = true := by
  simp only [rescueOkA, rescueOkB, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨⟨hp, h1⟩, h2⟩ := h
  have a : (addMonths s 180).key ≤ n.key := h1
  have b : (addMonths n 12).key ≤ r.key := h2
  exact ⟨⟨hp, show (addMonths s 180).key ≤ r.key by omega⟩, h2⟩

/-- Notice in year 14, rescue at year 15: allowed under B, not under A. -/
theorem rescue_readings_differ :
    rescueOkA ⟨2020, 1, 1⟩ ⟨2034, 1, 1⟩ ⟨2035, 1, 1⟩ true = false ∧
    rescueOkB ⟨2020, 1, 1⟩ ⟨2034, 1, 1⟩ ⟨2035, 1, 1⟩ true = true := by decide

/-- Source: DL 62/2020 [anexo] art. Base XLIV n.º 5 e n.º 6 (vigor 1900-01-01). Book value at rescue, net of
depreciation, financial contributions and non-repayable subsidies (incl. assets ceded by the concedente); assets
abnormally run down through the concessionaire's fault are valued at their actual working state. -/
def rescueAssetValue (gross depreciation contributions subsidies : Cents) (abnormallyDepreciated : Bool)
    (actualStateValue : Cents) : Cents :=
  if abnormallyDepreciated then actualStateValue
  else max 0 (gross - depreciation - contributions - subsidies)

/-! ## Base X, XII, XIII — assets, shares, deliberations -/

/-- Source: DL 62/2020 [anexo] art. Base X n.º 2 (vigor 1900-01-01). Write-off window: 30 days. -/
def writeOffWindow : Nat := 30

/-- Kinds of disposal under Base X. -/
inductive Disposal | writeOffUseless | immovable | otherAsset
  deriving DecidableEq, Repr

/-- Source: DL 62/2020 [anexo] art. Base X n.º 1 a n.º 4 (vigor 1900-01-01). Valid disposal (otherwise null):
useless assets written off with (tacit, 30-day) authorisation of the concedente; immovables with authorisation of the
energy minister; anything else prohibited. -/
def disposalValid (k : Disposal) (concedenteReply : Reply) (daysSinceRequest : Nat) (ministerAuth : Bool) : Bool :=
  match k with
  | .writeOffUseless => tacitOutcome writeOffWindow concedenteReply daysSinceRequest == some true
  | .immovable => ministerAuth
  | .otherAsset => false

theorem movable_stricter_than_immovable (r : Reply) (t : Nat) :
    disposalValid .otherAsset r t true = false ∧ disposalValid .immovable r t true = true := ⟨rfl, rfl⟩

/-- Source: DL 62/2020 [anexo] art. Base XII n.º 5 e Base XIII n.º 3 (vigor 1900-01-01). Tacit authorisation if not
refused in writing within 60 days. -/
def authorisationWindow : Nat := 60

/-- Source: DL 62/2020 [anexo] art. Base XII n.º 5 e n.º 6 (vigor 1900-01-01). Share encumbrance / transfer is valid
(else null) with the concedente's authorisation (tacit after 60 days), except encumbrance in favour of lenders that
undertake to seek authorisation before enforcement. -/
def shareDealingValid (isEncumbranceForLenders lendersUndertookAuth : Bool) (r : Reply) (t : Nat) : Bool :=
  (isEncumbranceForLenders && lendersUndertookAuth) || tacitOutcome authorisationWindow r t == some true

/-- Source: DL 62/2020 [anexo] art. Base XII n.º 7 (vigor 1900-01-01). The lenders' encumbrance is communicated
with a certified copy within 30 days of its constitution. -/
def lenderEncumbranceReportedInTime (daysSinceConstitution : Nat) : Bool := decide (daysSinceConstitution ≤ 30)

/-- Source: DL 62/2020 [anexo] art. Base XIII n.º 1 a n.º 3 (vigor 1900-01-01). Deliberations on object,
transformation, merger, demerger or dissolution, and shareholder agreements, need prior authorisation, tacit after
60 days without written refusal. -/
def deliberationAuthorised (needsAuth : Bool) (r : Reply) (t : Nat) : Bool :=
  !needsAuth || tacitOutcome authorisationWindow r t == some true

/-! ## Base XIV, XIX, XXIII, XXIX, XXXI -/

/-- Source: DL 62/2020 [anexo] art. Base XIV n.º 2 (vigor 1900-01-01). Year-end financial autonomy ratio
(equity / total assets) strictly above 20 %. -/
def autonomyRatioOk (equity totalAssets : Cents) : Bool := decide (5 * equity > totalAssets)

theorem autonomy_exactly_20_fails (a : Cents) : autonomyRatioOk a (5 * a) = false := by
  simp [autonomyRatioOk]

/-- Source: DL 62/2020 [anexo] art. Base XIX n.º 2 (vigor 1900-01-01). Information due within 10 working days of
the request (day number), unless the concedente fixed another deadline by reasoned decision. -/
def infoDeadline (C : Cal) (request : Nat) (fixedByReasonedDecision : Option Nat) : Nat :=
  match fixedByReasonedDecision with
  | some d => d
  | none => addC C.biz request 10

/-- Source: DL 62/2020 [anexo] art. Base XIX n.º 3 (vigor 1900-01-01). Missing, false, inaccurate or incomplete
information by the deadline is a breach of the concession contract. -/
def infoBreach (C : Cal) (request : Nat) (fixed : Option Nat) (deliveredOn : Option Nat) (accurate : Bool) : Bool :=
  match deliveredOn with
  | none => true
  | some d => !accurate || decide (infoDeadline C request fixed < d)

theorem info_deadline_ge_two_weeks (C : Cal) (r : Nat) : r + 10 ≤ infoDeadline C r none :=
  addC_ge C.biz r 10

/-- Source: DL 62/2020 [anexo] art. Base XXIII n.º 2 e n.º 3 (vigor 1900-01-01). A service interruption is lawful
for public interest, or for service reasons when imperative and alternatives are exhausted; users are warned at
least 36 hours ahead, save for urgent safety works. -/
def interruptionLawful (publicInterest imperativeService alternativesExhausted urgentSafety : Bool)
    (noticeHours : Nat) : Bool :=
  (publicInterest || (imperativeService && alternativesExhausted)) && (urgentSafety || decide (36 ≤ noticeHours))

/-- Source: DL 62/2020 [anexo] art. Base XXIX n.º 3 (vigor 1900-01-01). RNTIAT characterisation and PDIRG proposal
due by the end of the first quarter of each odd year; none due in even years. -/
def planningSubmissionDue (y : Nat) : Option Date :=
  if y % 2 = 1 then some (passaFim ⟨y, 3, 31⟩) else none

/-- Source: DL 62/2020 [anexo] art. Base XXXI n.º 2 (vigor 1900-01-01). Report on reserves of month `m` of year `y`
due on day 15 of the following month. -/
def reservesReportDue (y m : Nat) : Date :=
  passaFim (if m = 12 then ⟨y + 1, 1, 15⟩ else ⟨y, m + 1, 15⟩)

/-- 15 November 2026 is a Sunday. -/
example : reservesReportDue 2026 10 = ⟨2026, 11, 16⟩ := by decide +kernel

/-! ## Base XXXII, XXXIX — caução and contractual sanctions -/

/-- Source: DL 62/2020 [anexo] art. Base XXXII n.º 1 (vigor 1900-01-01). Caução of 10 000 000 € (base value,
updated every three years by CPI, n.º 5). -/
def caucaoBase : Cents := 1000000000

/-- Source: DL 62/2020 [anexo] art. Base XXXII n.º 4 (vigor 1900-01-01). After use, the full amount is restored
within 30 days. -/
def caucaoRestoredInTime (daysSinceUse : Nat) : Bool := decide (daysSinceUse ≤ 30)

/-- Source: DL 62/2020 [anexo] art. Base XXXII n.º 6 (vigor 1900-01-01). Release only after extinction: one year
after it, or earlier by express determination of the minister. -/
def caucaoReleasable (extinction today : Date) (expressDetermination : Bool) : Bool :=
  decide (extinction < today) &&
    (expressDetermination || decide (addMonths extinction 12 < today))

/-- Source: DL 62/2020 [anexo] art. Base XLI n.º 3 (vigor 1900-01-01). Quitação presumed one year after extinction
absent a contrary declaration. -/
def quitacaoPresumed (extinction today : Date) (contraryDeclared : Bool) : Bool :=
  !contraryDeclared && decide (addMonths extinction 12 < today)

/-- Extinct on 10 March 2025: on 10 March 2026 the caução is still held and nothing is presumed. -/
example : [10, 11].map (fun d => (caucaoReleasable ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ false,
    quitacaoPresumed ⟨2025, 3, 10⟩ ⟨2026, 3, d⟩ false)) = [(false, false), (true, true)] := by
  decide

theorem caucao_release_with_quitacao (e t : Date) (he : e.key < (addMonths e 12).key) :
    quitacaoPresumed e t false = caucaoReleasable e t false := by
  simp only [quitacaoPresumed, caucaoReleasable, LT.lt, Bool.not_false, Bool.true_and,
    Bool.false_or]
  by_cases h : (addMonths e 12).key < t.key
  · have : e.key < t.key := by omega
    simp [h, this]
  · simp [h]

/-- Source: DL 62/2020 [anexo] art. Base XXXIX n.º 1 (vigor 1900-01-01). General contractual fine ceiling
10 000 000 € (base value, updated yearly, n.º 8). -/
def fineCapGeneral : Cents := 1000000000

/-- Source: DL 62/2020 [anexo] art. Base XXXIX n.º 2 a) (vigor 1900-01-01). Fine ceiling for breach of Bases XIX and
XXXIII: 5 000 000 €. -/
def fineCapInfo : Cents := 500000000

/-- Source: DL 62/2020 [anexo] art. Base XXXIX n.º 2 b) (vigor 1900-01-01). Periodic penalty: per day of delay at
most 5 % of the applicable maximum fine, total at most the global ceiling (5 000 000 € base). -/
def spcTotal (maxFine globalCap daily : Cents) (days : Nat) : Cents :=
  min (min daily (maxFine * 5 / 100) * days) globalCap

/-- Source: DL 62/2020 [anexo] art. Base XXXIX n.º 3 e n.º 5 (vigor 1900-01-01). Fines / penalties only after
notice to repair, failure to (fully) repair within the fixed period, and opportunity of written defence. -/
def sanctionApplicable (notifiedToRepair repairedFullyInTime defenceOpportunity : Bool) : Bool :=
  notifiedToRepair && !repairedFullyInTime && defenceOpportunity

/-- Source: DL 62/2020 [anexo] art. Base XXXIX n.º 7 (vigor 1900-01-01). The caução may be drawn if the fine is not
paid within 20 days of its notification. -/
def mayDrawCaucaoForFine (daysSinceNotification : Nat) (paid : Bool) : Bool :=
  !paid && decide (20 < daysSinceNotification)

/-- With the base values, the periodic penalty at its daily maximum (250 000 €) reaches the global ceiling
exactly on day 20, and never exceeds it. -/
theorem spc_cap_day20 :
    spcTotal fineCapInfo 500000000 fineCapInfo 19 < 500000000 ∧
    spcTotal fineCapInfo 500000000 fineCapInfo 20 = 500000000 := by decide

theorem spc_le_cap (M g d : Cents) (n : Nat) : spcTotal M g d n ≤ g := by
  unfold spcTotal; exact Int.min_le_right _ _

/-! ## Base XL — sequestration -/

/-- Source: DL 62/2020 [anexo] art. Base XL n.º 2 (vigor 1900-01-01). Grounds for sequestration, imputable to the
concessionaire. -/
def sequestrationGround (imputable stoppage graveDeficiency infrastructureDeficiency : Bool) : Bool :=
  imputable && (stoppage || graveDeficiency || infrastructureDeficiency)

/-- Source: DL 62/2020 [anexo] art. Base XL n.º 7 (vigor 1900-01-01). The concessionaire may rescind
if the sequestration lasts six months after normal operation was restored, once the last day of
those months has passed. -/
def concessionaireMayRescind (normalRestored today : Date) (stillSequestered : Bool) : Bool :=
  stillSequestered && decide (addMonths normalRestored 6 < today)

/-- Restored on 14 January 2026: no option yet on 14 July. -/
example : [14, 15].map (fun d => concessionaireMayRescind ⟨2026, 1, 14⟩ ⟨2026, 7, d⟩ true) =
    [false, true] := by
  decide

/-- Source: DL 62/2020 [anexo] art. Base XL n.º 8 e n.º 9 (vigor 1900-01-01). The concedente may rescind at once if
the concessionaire does not resume within the fixed period, or if grave deficiencies persist after resumption. -/
def concedenteMayRescind (resumedInTime deficienciesPersistAfterResumption : Bool) : Bool :=
  !resumedInTime || deficienciesPersistAfterResumption

end Law.Acts.DL_62_2020.P034
