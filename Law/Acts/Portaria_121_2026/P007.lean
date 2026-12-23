import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 121/2026 (PEPAC forestry investment support), part 7

## Articles formalized
Diploma: 3 a) and q) (contiguous areas: separation ≤ 20 m; «povoamento florestal»: cover ≥ 10 %, height > 5 m,
area ≥ 0,50 ha, average width ≥ 20 m), 4 (operations of relevant territorial scale: ≥ 750 ha, or ≥ 100 ha with
qualifying areas/holders; infrastructure-only investment excluded from the area), 9 (eligibility at farm level:
contiguous area ≥ 0,50 ha, investment ≥ 5 000 €, RJAAR authorization and PGF at submission or issued within the
art. 16 n.º 3 analysis period, 25 % native broadleaves on post-cut reforestation, no double funding), 10 (same for
relevant-scale operations, without the area and investment floors), 11 (expenses eligible after submission, n.ºs 48–49
of anexo I up to six months before; burnt areas only if the fire was more than five years ago; annex limits by
proportional reduction; exclusions), 13 (non-repayable grant; cumulative caps 3 M€ / 1,5 M€ excluding C.3.2.4/7/8;
proportional reduction; single-beneficiary rule at 50 % of capital; progressive 10 / 20 p.p. reduction above
250 k€ / 500 k€), 16 (opinion in 45 business days, decision in 60 business days from the closing date, notification
in 5 business days), 17 (30 business days to accept, otherwise lapse save justified reason), 18 (obligations: start
and non-interruption > 90 days proved by payment requests, 5-year no lease/sale and holding periods, 3-business-day
notice, documents for 3 years or longer national period, revocation grounds), 19 (start in 6 and conclude in 24
months from acceptance, unless the aviso provides otherwise; extension), 21 (advance ≤ 50 % with 100 % guarantee,
proportional regularisation, each request ≥ 10 %, intermediate requests within 90 days of the last liquidation, last
request within 90 days of conclusion, closing-year limit), 22 (IFAP opinion in 45 business days), 25 (> 10 %
declared/validated gap: proportional reduction plus an additional reduction, total capped at the whole support).
Triaged: none.

## Modelling choices and readings
* Areas in m² (`Nat`, 1 ha = 10 000 m²), lengths in cm, money in cents, rates in milli-percent (`Law.Rate`).
* Business-day periods ("dias úteis") use the CPA regime of `Law.Prazos.cpaEnd` (start day excluded, weekends and
  holidays skipped), parametric in the calendar `C`; day numbers are `Date.toDays`. Month periods use
  `Law.Prazos.addMonths`; "seis meses antes" uses the mirror `subMonths` (day clamped to the month length).
  The notice of 18 n.º 2 h) does not use `cpaEnd`: it is counted back from the execution with
  `addC`, and the day of the notice counts while that of the execution does not.
* 4 n.º 2: «numa área igual ou superior a 100 hectares» is read as the qualifying area itself being ≥ 100 ha
  (`scaleRelevant`); the other reading (operation ≥ 100 ha that includes some qualifying area) is
  `scaleRelevantWholeOp`, and `n4_readings_differ` shows they differ. Not a finding: a drafting ambiguity.
* 9 g) / 10 f): the 25 % of native broadleaves is introduced by «nomeadamente», but is then stated as «em pelo
  menos 25 %». `strict = true` makes the 25 % mandatory when the stand is pure; `strict = false` keeps only the
  judgement "introduces structural/compositional change".
* 9 n.ºs 4–5 / 10 n.ºs 4–5: «prazo de análise da candidatura, nos termos do n.º 3 do artigo 16.º» = the 45 business
  days counted from the closing date of applications (`analysisDeadline`).
* 11 n.º 4: «após a data de submissão» is read strictly (the submission day itself is not eligible). 11 n.º 5: the
  date from which the five years are counted is not stated; it is the input `refDate`.
* 11 n.º 3 and 13 n.º 6: «redução proporcional» scales every item by limit/total, so the eligible total becomes
  the limit: modelled as `min`.
* 13 n.ºs 9–10: support = Σ over the brackets of amount × (level − reduction). The levels of anexo II are not in this
  batch (parameter `r`); the formula assumes `r ≥ 20 p.p.` (below that the text does not say what happens).
* 25 n.º 3: «superior a 10 %» does not say 10 % of what; `base` chooses validated or declared (`n25_bases_differ`).
  «redução adicional no montante correspondente à diferença apurada» is read as the difference itself (money).
  The support is the validated amount × level; n.º 4 floors the payable support at 0.

## Findings
None.

## Notes (not findings)
* 13 n.º 5 a) (3 M€ cap: ZIF, AIGP, baldio groups, EGF, UGF, Mata Nacional / Perímetro Florestal) and the n.º 9
  exemption list (also entidade gestora de baldio and OPF) differ: an OPF is exempt from degressivity but has the
  1,5 M€ cap. Not inconsistent.
* `degressive_avg_at_private_cap`: at the 1,5 M€ cap a non-exempt private beneficiary gets the level minus exactly
  15 p.p. on average. `degressive_increment_bounds`: the progressive brackets of n.º 10 avoid any cliff.
* `max_ten_requests`: 21 n.º 6 (each request ≥ 10 % of the approved public expense) allows at most 10 requests;
  with the 90-day chain of 18 n.º 2 f) these span at most 810 days after the first one (`request_span`), shorter than
  the 24-month execution of 19 n.º 1 extended under 19 n.º 2; 18 n.º 4 allows extending f), which resolves it.
* 18 n.º 2 f) counts 90 days between requests; 21 n.º 7 counts 90 days from the liquidation of the previous one.
  The later clock is looser; both are kept.
* `n25_cliff`: crossing the 10 % threshold by one cent cuts the payable amount by about the whole difference.
* 16 n.º 3 opinion deadline never falls after the n.º 6 decision deadline (`opinion_before_decision`).
* 10 has no 0,50 ha / 5 000 € floor (`art10_no_investment_floor`); relevant-scale operations are ≥ 100 ha anyway.

## Left out
Remaining definitions of art. 3 (pure references to other acts), the annex I/II/III contents, the objectives of
art. 2 and investment types of art. 7, the content of OT and avisos, the procedure of hearings (16 n.º 5), and the
EU/national rules referred to in 22 n.º 5 and 25 n.ºs 1–2.
-/

namespace Law.Acts.Portaria_121_2026.P007

open Law Law.Prazos

/-! ## Art. 3 — definitions with numbers -/

/-- Source: Portaria 121/2026 [decreto] art. 3 a) (vigor 2026-06-30). Two areas are contiguous if adjacent, or separated
by natural or artificial elements (roads, paths, water lines) of width ≤ 20 m (width in cm). -/
def contiguous (adjacent : Bool) (separationWidthCm : Nat) : Bool :=
  adjacent || decide (separationWidthCm ≤ 2000)

/-- Source: Portaria 121/2026 [decreto] art. 3 q) (vigor 2026-06-30). «Povoamento florestal»: forest trees with cover
≥ 10 %, height at maturity > 5 m, area ≥ 0,50 ha and average width ≥ 20 m (young stands, windbreaks included). -/
def isForestStand (coverRate : Rate) (heightAtMaturityCm areaM2 avgWidthCm : Nat) : Bool :=
  decide (coverRate ≥ 10000) && decide (heightAtMaturityCm > 500) && decide (areaM2 ≥ 5000) &&
    decide (avgWidthCm ≥ 2000)

/-! ## Art. 4 — operations of relevant territorial scale -/

/-- Source: Portaria 121/2026 [decreto] art. 4 n.º 3 (vigor 2026-06-30). Area counted for the scale test: investments
exclusively in infrastructure do not count. -/
def countedArea (totalAreaM2 infraOnlyAreaM2 : Nat) : Nat := totalAreaM2 - infraOnlyAreaM2

/-- Source: Portaria 121/2026 [decreto] art. 4 n.º 1 e n.º 2 (vigor 2026-06-30). Relevant scale: counted area ≥ 750 ha;
or ≥ 100 ha of qualifying area (regime florestal, AIGP or ZIF, or held by central/local administration, baldio
managers, EGF, UGF). Reading: the qualifying area itself must reach 100 ha. -/
def scaleRelevant (totalAreaM2 infraOnlyAreaM2 qualifyingAreaM2 : Nat) : Bool :=
  decide (countedArea totalAreaM2 infraOnlyAreaM2 ≥ 7500000) || decide (qualifyingAreaM2 ≥ 1000000)

/-- Source: Portaria 121/2026 [decreto] art. 4 n.º 2 (vigor 2026-06-30). Alternative reading of n.º 2: the operation
includes some qualifying area and its counted area is ≥ 100 ha. -/
def scaleRelevantWholeOp (totalAreaM2 infraOnlyAreaM2 qualifyingAreaM2 : Nat) : Bool :=
  decide (countedArea totalAreaM2 infraOnlyAreaM2 ≥ 7500000) ||
    (decide (qualifyingAreaM2 > 0) && decide (countedArea totalAreaM2 infraOnlyAreaM2 ≥ 1000000))

/-- The two readings of 4 n.º 2 differ: 200 ha with 1 ha in a ZIF qualifies only under the whole-operation reading. -/
theorem n4_readings_differ :
    scaleRelevant 2000000 0 10000 = false ∧ scaleRelevantWholeOp 2000000 0 10000 = true := by decide

/-! ## Art. 16 — deadlines for analysis and decision -/

/-- Source: Portaria 121/2026 [decreto] art. 16 n.º 3 (vigor 1900-01-01). Opinion on the application: at most 45
business days from the closing date for applications (day numbers). -/
def analysisDeadline (C : Cal) (closingDay : Nat) : Nat := cpaEnd C false closingDay 45

/-- Source: Portaria 121/2026 [decreto] art. 16 n.º 6 (vigor 1900-01-01). Decision within 60 business days of the
closing date for applications (after hearing the management committee). -/
def decisionDeadline (C : Cal) (closingDay : Nat) : Nat := cpaEnd C false closingDay 60

/-- Source: Portaria 121/2026 [decreto] art. 16 n.º 6 (vigor 1900-01-01). Notification of the decision within 5
business days of the decision date. -/
def notificationDeadline (C : Cal) (decisionDay : Nat) : Nat := cpaEnd C false decisionDay 5

/-- Source: Portaria 121/2026 [decreto] art. 16 n.º 2 (vigor 1900-01-01). Failure to deliver requested documents or
to answer is a ground for not approving the application. -/
def notApprovalGround (documentsRequested answered : Bool) : Bool := documentsRequested && !answered

theorem cpaEnd_mono (C : Cal) (s : Nat) {j k : Nat} (h : j ≤ k) : cpaEnd C false s j ≤ cpaEnd C false s k := by
  unfold cpaEnd
  exact roll_mono _ (addC_mono_k _ _ h)

/-- The opinion deadline never falls after the decision deadline, for every calendar. -/
theorem opinion_before_decision (C : Cal) (s : Nat) : analysisDeadline C s ≤ decisionDeadline C s :=
  cpaEnd_mono C s (by decide)

/-! ## Art. 9 and 10 — eligibility of operations -/

/-- Source: Portaria 121/2026 [decreto] art. 9 n.º 3, n.º 4 e n.º 5 (vigor 2026-06-30). A document (RJAAR authorization
or communication, d); PGF approval when compulsory, e)) counts as present if held at submission, or if it was
requested before submission and issued within the art. 16 n.º 3 analysis period.
Source: Portaria 121/2026 [decreto] art. 10 n.º 3, n.º 4 e n.º 5 (vigor 1900-01-01). Same rule for c) and d). -/
def documentOK (C : Cal) (required heldAtSubmission requestedBeforeSubmission : Bool)
    (issuedDay : Option Nat) (closingDay : Nat) : Bool :=
  !required || heldAtSubmission ||
    (requestedBeforeSubmission &&
      match issuedDay with
      | some d => decide (d ≤ analysisDeadline C closingDay)
      | none => false)

/-- Source: Portaria 121/2026 [decreto] art. 9 n.º 1 g) (vigor 2026-06-30). Reforestation after a cut is eligible only
if it changes structure/composition; under the strict reading, in a pure stand native broadleaves must be introduced
on at least 25 % of the area to convert.
Source: Portaria 121/2026 [decreto] art. 10 n.º 1 f) (vigor 1900-01-01). Same condition. -/
def reforestationAfterCutOK (strict isReforestationAfterCut changesStructure pureStand : Bool)
    (nativeBroadleafM2 areaToConvertM2 : Nat) : Bool :=
  !isReforestationAfterCut ||
    (changesStructure && (!strict || !pureStand || decide (100 * nativeBroadleafM2 ≥ 25 * areaToConvertM2)))

/-- Conditions shared by art. 9 and art. 10. -/
structure CommonConditions where
  investmentTypeArt7 : Bool
  objectivesArt2 : Bool
  technicalCoherence : Bool
  rjaarOK : Bool             -- result of `documentOK` for the RJAAR authorization
  pgfOK : Bool               -- result of `documentOK` for the PGF
  prfSpeciesUsed : Bool      -- PROF species or well-adapted species in reconversion
  reforestationOK : Bool     -- result of `reforestationAfterCutOK`
  pendingOrFundedElsewhere : Bool
  withdrawalPresented : Bool

/-- Source: Portaria 121/2026 [decreto] art. 9 n.º 1 h) (vigor 2026-06-30). No investment pending or already approved /
funded under FEADER or other EU funds, unless a withdrawal was presented. -/
def noDoubleFunding (c : CommonConditions) : Bool := !c.pendingOrFundedElsewhere || c.withdrawalPresented

def commonOK (c : CommonConditions) : Bool :=
  c.investmentTypeArt7 && c.objectivesArt2 && c.technicalCoherence && c.rjaarOK && c.pgfOK && c.prfSpeciesUsed &&
    c.reforestationOK && noDoubleFunding c

/-- Source: Portaria 121/2026 [decreto] art. 9 n.º 1 a) b) e n.º 2 (vigor 2026-06-30). Farm-level operations: contiguous
area to intervene ≥ 0,50 ha (infrastructure-only areas excluded) and total investment ≥ 5 000 €, plus c)–h). -/
def farmLevelEligible (c : CommonConditions) (contiguousAreaM2 infraOnlyAreaM2 : Nat) (totalInvestment : Cents) :
    Bool :=
  decide (contiguousAreaM2 - infraOnlyAreaM2 ≥ 5000) && decide (totalInvestment ≥ 500000) && commonOK c

/-- Source: Portaria 121/2026 [decreto] art. 10 n.º 1 a) e n.º 2 (vigor 1900-01-01). Relevant-scale operations: art. 4
scale (infrastructure-only areas excluded), plus b)–g); no area or investment floor. -/
def scaleOpEligible (c : CommonConditions) (totalAreaM2 infraOnlyAreaM2 qualifyingAreaM2 : Nat) : Bool :=
  scaleRelevant totalAreaM2 infraOnlyAreaM2 qualifyingAreaM2 && commonOK c

/-- Art. 10 has no investment floor: a relevant-scale operation of 4 000 € is eligible under 10, not under 9. -/
theorem art10_no_investment_floor (c : CommonConditions) (h : commonOK c = true) :
    scaleOpEligible c 1000000 0 1000000 = true ∧ farmLevelEligible c 1000000 0 400000 = false := by
  simp [scaleOpEligible, farmLevelEligible, scaleRelevant, countedArea, h]

/-! ## Art. 11 — eligible expenses -/

/-- Mirror of `addMonths`: the date `k` months before, day clamped to the month length. -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 121/2026 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Expenses are eligible after the submission
date; those of anexo I n.ºs 48 and 49 may be incurred up to six months before it. -/
def expenseDateEligible (annexItem48or49 : Bool) (expense submission : Date) : Bool :=
  decide (submission < expense) || (annexItem48or49 && decide (subMonths submission 6 ≤ expense))

/-- Source: Portaria 121/2026 [decreto] art. 11 n.º 5 (vigor 1900-01-01). On burnt areas, only areas where the fire
occurred more than five years before the reference date are eligible. -/
def burntAreaEligible (fireDate : Option Date) (refDate : Date) : Bool :=
  match fireDate with
  | none => true
  | some f => decide (addMonths f 60 < refDate)

/-- Source: Portaria 121/2026 [decreto] art. 11 n.º 6 e n.º 7 (vigor 1900-01-01). Not eligible: investments
incompatible with existing PEPAC commitments, or on an area with a similar approved operation or commitments in force
under rural development programmes. -/
def notExcluded (incompatibleWithPEPAC similarOperationOrCommitments : Bool) : Bool :=
  !incompatibleWithPEPAC && !similarOperationOrCommitments

/-- Source: Portaria 121/2026 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Annex I limits are checked per application;
an excess is cut by proportional reduction, so the eligible total becomes the limit. -/
def eligibleAfterAnnexLimit (validated limit : Cents) : Cents := min validated limit

/-! ## Art. 13 — form, level and limits of support -/

inductive SupportForm | reimbursement | unitCosts
  deriving DecidableEq, Repr

/-- Source: Portaria 121/2026 [decreto] art. 13 n.º 1, n.º 2 e n.º 3 (vigor 2026-06-30). Non-repayable grant, as
reimbursement of costs incurred and paid or as unit costs, the form being fixed in the aviso. -/
def supportFormOf (avisoForm : SupportForm) : SupportForm := avisoForm

/-- Source: Portaria 121/2026 [decreto] art. 13 n.º 5 a) b) (vigor 2026-06-30). Cumulative cap on eligible investment
in C.3.2: 3 M€ per ZIF, AIGP, baldio group, EGF, UGF, Mata Nacional and Perímetro Florestal; 1,5 M€ otherwise. -/
def cumulativeCap (collectiveEntity : Bool) : Cents := if collectiveEntity then 300000000 else 150000000

/-- Source: Portaria 121/2026 [decreto] art. 13 n.º 5 e n.º 6 (vigor 2026-06-30). Accumulated eligible investment,
not counting C.3.2.4, C.3.2.7 and C.3.2.8, is cut by proportional reduction to the cap. -/
def cappedCumulative (collectiveEntity : Bool) (accumulated excludedTypologies : Cents) : Cents :=
  min (accumulated - excludedTypologies) (cumulativeCap collectiveEntity)

/-- Source: Portaria 121/2026 [decreto] art. 13 n.º 7 (vigor 2026-06-30). One beneficiary: one holds ≥ 50 % of the
other's capital (directly or indirectly), or both are ≥ 50 % held by the same persons. -/
def sameBeneficiary (shareAinB shareBinA commonOwnersInA commonOwnersInB : Rate) : Bool :=
  decide (shareAinB ≥ 50000) || decide (shareBinA ≥ 50000) ||
    (decide (commonOwnersInA ≥ 50000) && decide (commonOwnersInB ≥ 50000))

/-- Source: Portaria 121/2026 [decreto] art. 13 n.º 9 (vigor 2026-06-30). Degressivity applies to private natural or
legal persons, except managers of ZIF, AIGP and baldio, baldio groups, EGF, UGF and OPF. -/
def degressivityApplies (privatePerson exemptEntity : Bool) : Bool := privatePerson && !exemptEntity

/-- Source: Portaria 121/2026 [decreto] art. 13 n.º 9 a) b) e n.º 10 (vigor 2026-06-30). Total reduction (cents ×
milli-percent), applied progressively: 10 p.p. on the bracket 250 k€–500 k€, 20 p.p. above 500 k€. -/
def degressiveReduction (I : Cents) : Int :=
  10000 * (min I 50000000 - min I 25000000) + 20000 * (I - min I 50000000)

/-- Source: Portaria 121/2026 [decreto] art. 13 n.º 8, n.º 9 e n.º 10 (vigor 2026-06-30). Support (cents × milli-percent)
for eligible investment `I` at anexo II level `r`: the weighted average level applies to all the investment. -/
def support (applies : Bool) (r : Rate) (I : Cents) : Int :=
  if applies then I * r - degressiveReduction I else I * r

/-- No cliff: each extra cent of investment adds between `r − 20 p.p.` and `r` of support. -/
theorem degressive_increment_bounds (I d : Cents) (hI : 0 ≤ I) (hd : 0 ≤ d) :
    0 ≤ degressiveReduction (I + d) - degressiveReduction I ∧
      degressiveReduction (I + d) - degressiveReduction I ≤ 20000 * d := by
  unfold degressiveReduction Cents at *
  simp only [Int.min_def]
  split <;> split <;> split <;> split <;> omega

/-- Below 250 000 € nothing is reduced. -/
theorem degressive_none_below (I : Cents) (h : I ≤ 25000000) : degressiveReduction I = 0 := by
  unfold degressiveReduction Cents at *
  simp only [Int.min_def]
  split <;> (try split) <;> omega

/-- At the 1,5 M€ cap of 13 n.º 5 b), a non-exempt private beneficiary gets on average exactly 15 p.p. less. -/
theorem degressive_avg_at_private_cap (r : Rate) :
    support true r (cumulativeCap false) = (r - 15000) * cumulativeCap false := by
  simp only [support, cumulativeCap, degressiveReduction, if_true, Bool.false_eq_true, if_false]
  unfold Rate at *
  simp only [Int.min_def]
  omega

/-! ## Art. 17 — acceptance -/

/-- Source: Portaria 121/2026 [decreto] art. 17 n.º 2 (vigor 1900-01-01). The approval lapses if the acceptance term is
not submitted and authenticated within 30 business days of the notification, unless a justified reason not imputable
to the beneficiary is accepted. -/
def approvalLapses (C : Cal) (notificationDay : Nat) (submittedDay : Option Nat) (justifiedReason : Bool) : Bool :=
  !justifiedReason &&
    match submittedDay with
    | some d => decide (d > cpaEnd C false notificationDay 30)
    | none => true

/-! ## Art. 19 — execution periods -/

/-- Source: Portaria 121/2026 [decreto] art. 19 n.º 1 e n.º 2 (vigor 1900-01-01). Latest start of physical and financial
execution: 6 months from the authenticated acceptance (unless the aviso sets another period), plus any extension. -/
def startDeadline (acceptance : Date) (avisoMonths : Option Nat) (extensionMonths : Nat) : Date :=
  addMonths acceptance (avisoMonths.getD 6 + extensionMonths)

/-- Source: Portaria 121/2026 [decreto] art. 19 n.º 1 e n.º 2 (vigor 1900-01-01). Latest conclusion: 24 months from the
authenticated acceptance (unless the aviso sets another period), plus any extension. -/
def conclusionDeadline (acceptance : Date) (avisoMonths : Option Nat) (extensionMonths : Nat) : Date :=
  addMonths acceptance (avisoMonths.getD 24 + extensionMonths)

/-! ## Art. 18 — obligations -/

/-- Source: Portaria 121/2026 [decreto] art. 18 n.º 1 d) (vigor 1900-01-01). Documents are kept 3 years from closing,
or longer if national or State-aid law sets a longer period (months). -/
def documentRetentionMonths (otherLawMonths : Nat) : Nat := max 36 otherLawMonths

/-- Source: Portaria 121/2026 [decreto] art. 18 n.º 2 e) e g) (vigor 1900-01-01). For five years from the last payment
the beneficiary may not lease or sell the co-financed equipment, stands and facilities without authorization, and must
keep holding the areas: this is the last day of that period. -/
def retentionEnd (lastPayment : Date) : Date := addMonths lastPayment 60

/-- Source: Portaria 121/2026 [decreto] art. 18 n.º 2 e) (vigor 1900-01-01). A lease or sale breaches e) if made within
the five years without prior authorization. -/
def disposalBreach (lastPayment disposal : Date) (authorized : Bool) : Bool :=
  !authorized && decide (disposal ≤ retentionEnd lastPayment)

/-- Execution of drilling, fertilisation, pH correction and irrigation must be notified at least
three business days in advance: three from the day of the notice, which counts, to the eve of the
execution («com uma antecedência mínima de três dias úteis»).

Source: Portaria 121/2026 [decreto] art. 18 n.º 2 h) (vigor 1900-01-01); DL 4/2015 [anexo] art. 87
b), c) (vigor 1900-01-01), counted back. -/
def noticeOK (C : Cal) (noticeDay executionDay : Nat) : Bool :=
  decide (addC C.biz (noticeDay - 1) 3 < executionDay)

/-- For an execution on Wednesday 18 March 2026, Sunday the 15th is too late and Friday the 13th is
in time. -/
example :
    let execution := Date.toDays ⟨2026, 3, 18⟩
    noticeOK pt (Date.toDays ⟨2026, 3, 15⟩) execution = false ∧
    noticeOK pt (Date.toDays ⟨2026, 3, 13⟩) execution = true := by decide +kernel

/-- Source: Portaria 121/2026 [decreto] art. 18 n.º 2 f) (vigor 1900-01-01). Non-interruption: successive payment
requests (advances excluded) are never more than 90 consecutive days apart (day numbers, increasing). -/
def noInterruption : List Nat → Bool
  | a :: b :: l => decide (a ≤ b) && decide (b ≤ a + 90) && noInterruption (b :: l)
  | _ => true

/-- Source: Portaria 121/2026 [decreto] art. 18 n.º 4, n.º 5 e n.º 7 (vigor 1900-01-01). Failing to prove the start
(a)) or non-interruption (f)) within the period, as possibly extended by the managing authority, or missing the art. 19
periods, is a ground for revoking the approval. -/
def revocationGround (startProvedInTime noInterruptionProved extensionGranted executionPeriodsMet : Bool) : Bool :=
  (!(startProvedInTime && noInterruptionProved) && !extensionGranted) || !executionPeriodsMet

/-- With the 90-day chain, the last request falls at most `90 × (number of gaps)` days after the first. -/
theorem request_chain_span (a : Nat) (l : List Nat) (h : noInterruption (a :: l) = true) :
    ((a :: l).getLast (by simp)) ≤ a + 90 * l.length := by
  induction l generalizing a with
  | nil => simp
  | cons b t ih =>
    simp only [noInterruption, Bool.and_eq_true, decide_eq_true_eq] at h
    have := ih b h.2
    simp only [List.getLast_cons_cons, List.length_cons]
    omega

/-! ## Art. 21 — payment requests -/

/-- Source: Portaria 121/2026 [decreto] art. 21 n.º 4 (vigor 1900-01-01). An advance is at most 50 % of the approved
public expense and requires a guarantee to IFAP of 100 % of the advance. -/
def advanceOK (approvedPublic advance guarantee : Cents) : Bool :=
  decide (2 * advance ≤ approvedPublic) && decide (guarantee ≥ advance)

/-- Source: Portaria 121/2026 [decreto] art. 21 n.º 5 (vigor 1900-01-01). The advance is regularised proportionally in
each request: deduction = advance × request / approved public expense (numerator; denominator the approved amount). -/
def advanceDeductionNum (advance request : Cents) : Int := advance * request

/-- Requests that together reach the approved public expense regularise the whole advance. -/
theorem advance_fully_regularised (advance : Cents) (reqs : List Cents) :
    (reqs.map (advanceDeductionNum advance)).sum = advance * reqs.sum := by
  induction reqs with
  | nil => simp
  | cons x t ih => simp [List.sum_cons, ih, advanceDeductionNum, Int.mul_add]

/-- Source: Portaria 121/2026 [decreto] art. 21 n.º 6 (vigor 1900-01-01). Each request represents at least 10 % of the
approved public expense. -/
def requestMinOK (approvedPublic request : Cents) : Bool := decide (10 * request ≥ approvedPublic)

/-- Source: Portaria 121/2026 [decreto] art. 21 n.º 7 (vigor 1900-01-01). An intermediate request is due within 90
consecutive days of the liquidation of the previous one. -/
def intermediateOK (prevLiquidationDay submitDay : Nat) : Bool := decide (submitDay ≤ prevLiquidationDay + 90)

/-- Source: Portaria 121/2026 [decreto] art. 21 n.º 8, n.º 9 e n.º 12 (vigor 1900-01-01). The last request is due
within 90 consecutive days of conclusion (on pain of rejection, unless IFAP extends it); in the PEPAC closing year it
must be submitted at least six months before the closing date. -/
def lastRequestOK (conclusion submit closing : Date) (ifapExtension : Bool) : Bool :=
  (ifapExtension || decide (submit.toDays ≤ conclusion.toDays + 90)) &&
    (submit.y != closing.y || decide (submit ≤ subMonths closing 6))

/-- 21 n.º 6 allows at most 10 payment requests. -/
theorem max_ten_requests (A : Cents) (hA : 0 < A) (reqs : List Cents)
    (hmin : ∀ r ∈ reqs, requestMinOK A r = true) (hsum : reqs.sum ≤ A) : reqs.length ≤ 10 := by
  have key : ∀ l : List Cents, (∀ r ∈ l, requestMinOK A r = true) → 10 * l.sum ≥ A * l.length := by
    intro l hl
    induction l with
    | nil => simp
    | cons x t ih =>
      have hx := hl x (by simp)
      have ht := ih (fun r hr => hl r (by simp [hr]))
      simp only [requestMinOK, decide_eq_true_eq] at hx
      simp only [List.sum_cons, List.length_cons]
      unfold Cents at *
      have e : A * ((t.length + 1 : Nat) : Int) = A * (t.length : Int) + A := by
        push_cast; rw [Int.mul_add, Int.mul_one]
      rw [e]
      omega
  have k := key reqs hmin
  unfold Cents at *
  have h1 : A * (reqs.length : Int) ≤ A * 10 := by omega
  have h2 : (reqs.length : Int) ≤ 10 := Int.le_of_mul_le_mul_left h1 hA
  omega

/-- Ten requests 90 days apart span at most 810 days (21 n.º 6 with 18 n.º 2 f)). -/
theorem request_span (A : Cents) (hA : 0 < A) (a : Nat) (days : List Nat) (amounts : List Cents)
    (hlen : amounts.length = days.length + 1) (hmin : ∀ r ∈ amounts, requestMinOK A r = true)
    (hsum : amounts.sum ≤ A) (h : noInterruption (a :: days) = true) :
    ((a :: days).getLast (by simp)) ≤ a + 810 := by
  have h10 := max_ten_requests A hA amounts hmin hsum
  have := request_chain_span a days h
  omega

/-! ## Art. 22 — analysis of payment requests -/

/-- Source: Portaria 121/2026 [decreto] art. 22 n.º 1 e n.º 2 (vigor 1900-01-01). IFAP's opinion on a payment request is
due within 45 business days of its submission; missing complementary elements are a ground for non-approval. -/
def paymentOpinionDeadline (C : Cal) (submitDay : Nat) : Nat := cpaEnd C false submitDay 45

/-! ## Art. 25 — reductions -/

inductive GapBase | validated | declared
  deriving DecidableEq, Repr

/-- Source: Portaria 121/2026 [decreto] art. 25 n.º 3 (vigor 1900-01-01). The gap between declared and validated amounts
exceeds 10 % (of the base chosen by the reading). -/
def gapExceeds (base : GapBase) (declared validated : Cents) : Bool :=
  match base with
  | .validated => decide (10 * (declared - validated) > validated)
  | .declared => decide (10 * (declared - validated) > declared)

/-- Source: Portaria 121/2026 [decreto] art. 25 n.º 3 e n.º 4 (vigor 1900-01-01). Payable support (10⁻⁵ cent): validated
amount × level (proportional reduction), minus, if the gap exceeds 10 %, an additional reduction equal to the gap;
total reductions never exceed the whole support. -/
def payableAfterCheck (base : GapBase) (r : Rate) (declared validated : Cents) : Int :=
  let s := scaled validated r
  if gapExceeds base declared validated then max 0 (s - (declared - validated) * 100000) else s

/-- The two bases differ: declared 1 110 €, validated 1 000 €. -/
theorem n25_bases_differ :
    gapExceeds .validated 111000 100000 = true ∧ gapExceeds .declared 111000 100000 = false := by decide

/-- Cliff at 10 %: one cent less validated (declared 1 100 €, level 50 %) cuts the payable support from 500 € to about
400 €. -/
theorem n25_cliff :
    payableAfterCheck .validated 50000 110000 100000 = 5000000000 ∧
      payableAfterCheck .validated 50000 110000 99999 = 3999850000 := by decide

/-- n.º 4: the payable support is never negative. -/
theorem n25_nonneg (base : GapBase) (r : Rate) (d v : Cents) (hr : 0 ≤ r) (hv : 0 ≤ v) :
    0 ≤ payableAfterCheck base r d v := by
  unfold payableAfterCheck scaled
  split
  · exact Int.le_max_left _ _
  · exact Int.mul_nonneg hv hr

end Law.Acts.Portaria_121_2026.P007
