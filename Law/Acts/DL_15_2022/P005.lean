import Law.Common
import Law.Prazos.Counting

/-!
# DL 15/2022 (regime jurídico do SEN) — certificação, separação do ORD, monitorização, disposições transitórias

Statutory text: `data/dre.sqlite3`, act `DL 15/2022 [decreto]`.

## Articles formalized
* §1 Art. 229.º (certification of an RNT operator controlled from third countries: ERSE / Commission
  deadline chain, tacit absence of objection).
* §2 Arts. 233.º and 234.º (legal unbundling of the distribution system operator, ORD, with the 100 000
  client threshold; compliance programme, eligibility and tenure of the compliance officer).
* §3 Art. 247.º (RMSA in even years / simplified report in odd years, 31 May).
* §4 Art. 252.º (interruption of injection or supply: obligation, prior hearing, power reduction).
* §5 Transitional chapter: arts. 276.º (pending processes), 277.º (conversion of micro/mini/small
  production), 279.º (closure of power plants), 282.º (smart meters), 285.º (LV concessions), 286.º, 287.º,
  289.º (end of transitional tariffs), 290.º (intertemporal cut-off), 292.º (supplier switching
  operator), 293.º (social tariff review windows), 295.º, 296.º, 297.º, 300.º (CAE), 301.º, 303.º.

## Modelling choices and readings
* Dates are `Law.Date`; "N meses" is `addMonths` (same day N months later, clamped to the last day of
  the month, as in Código Civil art. 279.º); "N dias" is `Date.addDays` (calendar days). The statute does
  not say whether the days of arts. 252.º n.º 2, 286.º and 292.º n.º 4 are continuous or business days;
  we use calendar days and say so in each docstring.
* "Data de entrada em vigor do presente decreto-lei" is a parameter (`inForce`): it is not in the
  articles of this batch. Likewise the publication date is read from the DB header (2022-01-14).
* Facts left to judgment (indications "fortes", "suscetíveis", "adequados") are `Bool` inputs.
* Properties recorded as theorems, which are not defects of the law: `bt_complementary` (arts. 233.º
  n.º 9 and 234.º n.º 1 are exactly complementary on LV operators of integrated companies),
  `compliance_reading_strict` (the two readings of "igual período" in art. 234.º n.º 6),
  `conversion_can_exceed_1MW` (art. 277.º n.º 5 caps each unit, not the converted total).
* Art. 289.º n.º 1 lists "MT, BTE e BTN" but gives dates only for BTE and BTN; the MT end date is a
  parameter (`mtEnd`), not invented.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## FINDINGS
* `commission_deadline_can_precede_draft` (art. 229.º n.ºs 4, 6, 7): depends on the reading of the
  "pedido" of n.º 6. Reading A: it is the request for certification notified to the Commission under
  n.º 2 (the only request the article names: «pedido de certificação» in n.os 2, 4 and 8), so the
  Commission's two-month period can end before ERSE has even had to produce the draft (four months),
  and n.º 7 would deem "no objections" to a draft that did not yet exist. Reading B: it is the
  request for an opinion that the sending of the draft under n.º 5 constitutes, so the period counts
  from receipt of the draft and there is no conflict (`commission_after_draft_B`). The text of n.º 6
  favours B: the opinion is «sobre o projeto de decisão remetido nos termos do número anterior» and
  the extension serves consultations «sobre o referido projeto de decisão», which cannot start
  before the draft exists.

## Left out
Art. 229.º n.ºs 8, 10, 11 and art. 233.º n.º 6 a) modalities (publication, content of notices,
coordination mechanisms) are only partly modelled; art. 291.º is triaged.
-/

namespace Law.Acts.DL_15_2022.P005

open Law
open Law.Prazos (mesesAntes)

/-! ## Calendar helpers -/

theorem dim_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

/-- `n` calendar months after `t`; if the target month is shorter, the last day of that month
(Código Civil art. 279.º). Helper, not a statute definition. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.y * 12 + (t.m - 1) + n
  let y := tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem addMonths_mono (a b : Date) (n : Nat) (ha : a.valid = true) (hb : b.valid = true)
    (h : a ≤ b) : addMonths a n ≤ addMonths b n := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at ha hb
  have h' : a.key ≤ b.key := h
  simp only [Date.key] at h'
  show (addMonths a n).key ≤ (addMonths b n).key
  simp only [addMonths, Date.key]
  have h1 := dim_le ((a.y * 12 + (a.m - 1) + n) / 12) ((a.y * 12 + (a.m - 1) + n) % 12 + 1)
  have h2 := dim_le ((b.y * 12 + (b.m - 1) + n) / 12) ((b.y * 12 + (b.m - 1) + n) % 12 + 1)
  have h3 := dim_le a.y a.m
  have h4 := dim_le b.y b.m
  have hd : a.y * 12 + (a.m - 1) ≤ b.y * 12 + (b.m - 1) := by omega
  by_cases hlt : a.y * 12 + (a.m - 1) < b.y * 12 + (b.m - 1)
  · omega
  · have heq : a.y * 12 + (a.m - 1) = b.y * 12 + (b.m - 1) := by omega
    have hy : a.y = b.y := by omega
    have hm : a.m = b.m := by omega
    have hdd : a.d ≤ b.d := by omega
    have e1 : (a.y * 12 + (a.m - 1) + n) = (b.y * 12 + (b.m - 1) + n) := by omega
    rw [e1]
    omega

/-! ## §1 Art. 229.º — certification relative to third countries -/

/-- Source: DL 15/2022 [decreto] art. 229 n.º 1 (vigor 1900-01-01). Art. 229.º applies only when the RNT
concessionaire is controlled by a person or persons from third countries (non-EU). -/
def thirdCountryProcedure (controlledByThirdCountry : Bool) : Bool := controlledByThirdCountry

/-- Source: DL 15/2022 [decreto] art. 229 n.º 4 (vigor 1900-01-01). ERSE's draft decision is due at most
four months after the request is submitted. -/
def draftDeadline (request : Date) : Date := addMonths request 4

/-- Source: DL 15/2022 [decreto] art. 229 n.º 6 (vigor 1900-01-01). The Commission's opinion is due two
months after receipt (reading: of the date `received`), four if it consults ACER, the energy member of
Government or interested parties. -/
def commissionDeadline (received : Date) (consults : Bool) : Date :=
  addMonths received (if consults then 4 else 2)

/-- Source: DL 15/2022 [decreto] art. 229 n.º 7 (vigor 1900-01-01). No opinion within the period means
the Commission is deemed to have no objection (reading: an opinion issued after the deadline does not
count as an opinion "no prazo"). -/
def deemedNoObjection (opinion : Option Date) (deadline : Date) : Bool :=
  match opinion with
  | none => true
  | some d => decide (deadline < d)

/-- Source: DL 15/2022 [decreto] art. 229 n.º 9 (vigor 1900-01-01). ERSE's final decision is due two
months after receiving the opinion, or after the end of the period for it if no (timely) opinion came. -/
def finalDeadline (opinion : Option Date) (deadline : Date) : Date :=
  match opinion with
  | some d => if d ≤ deadline then addMonths d 2 else addMonths deadline 2
  | none => addMonths deadline 2

/-- Source: DL 15/2022 [decreto] art. 229 n.º 3 (vigor 1900-01-01). ERSE must immediately notify the
Commission of changes or transactions that may lead to third-country control of the concessionaire or
the RNT (`susceptible` is the judgment fact). -/
def mustNotifyCommissionOfChange (pending : Bool) (susceptible : Bool) : Bool := pending && susceptible

/-- Source: DL 15/2022 [decreto] art. 229 n.º 2 (vigor 1900-01-01). When the third-country procedure
applies, ERSE must notify the Commission of the certification request. -/
def mustNotifyRequest (controlledByThirdCountry : Bool) : Bool := thirdCountryProcedure controlledByThirdCountry

/-- Source: DL 15/2022 [decreto] art. 229 n.º 5 (vigor 1900-01-01). The draft is sent to the Commission for an
opinion on (a) independence and legal/patrimonial separation (art. 226.º) and (b) security of EU supply:
both questions are put (the opinion's content is not decidable). -/
def opinionTopics : List String :=
  ["independencia e separacao juridica e patrimonial (art. 226.º)", "seguranca do abastecimento da UE"]

/-- Reading A: the Commission's period of n.º 6 runs from the request notified under n.º 2. -/
def commissionDeadlineA (request : Date) (consults : Bool) : Date := commissionDeadline request consults

/-- Reading B: it runs from the date ERSE sends the draft (n.º 5). -/
def commissionDeadlineB (draftSent : Date) (consults : Bool) : Date := commissionDeadline draftSent consults

/-- Under reading A, the Commission's two-month period ends before ERSE's four-month draft deadline:
ERSE may validly send the draft on the last day and "no objection" is already deemed. -/
theorem commission_deadline_can_precede_draft :
    ∃ request : Date, request.valid = true ∧
      commissionDeadlineA request false < draftDeadline request ∧
      deemedNoObjection none (commissionDeadlineA request false) = true := by
  refine ⟨⟨2030, 1, 15⟩, by decide, by decide, by decide⟩

/-- Under reading A even the extended (four-month) period only ties with the draft deadline. -/
theorem commission_extended_A_ties (request : Date) :
    commissionDeadlineA request true = draftDeadline request := rfl

/-- Under reading B the opinion deadline always follows the sending of the draft (valid date). -/
theorem commission_after_draft_B (draftSent : Date) (c : Bool) (h : draftSent.valid = true) :
    draftSent < commissionDeadlineB draftSent c := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at h
  show draftSent.key < (commissionDeadline draftSent c).key
  have := dim_le draftSent.y draftSent.m
  have := dim_le ((draftSent.y * 12 + (draftSent.m - 1) + (if c then 4 else 2)) / 12)
    ((draftSent.y * 12 + (draftSent.m - 1) + (if c then 4 else 2)) % 12 + 1)
  unfold commissionDeadline addMonths Date.key
  simp only []
  split <;> omega


/-! ## §2 Arts. 233.º and 234.º — distribution system operator (ORD) -/

/-- Facts about an ORD. Judgment-laden facts (`effectiveDecisionPower`, "recursos necessários") are inputs. -/
structure ORD where
  /-- LV (BT) network operator -/
  lowVoltage : Bool
  /-- number of clients served -/
  clients : Nat
  verticallyIntegrated : Bool
  legallySeparate : Bool
  /-- managers sit on bodies of / take part in producer, transporter or supplier companies (n.º 3 a)) -/
  managersInOtherBodies : Bool
  /-- managers have contractual/professional links or economic interests there (n.º 4 a)) -/
  managersHaveLinks : Bool
  /-- managers receive remuneration or financial benefit from those companies (n.º 4 b)) -/
  managersReceiveBenefit : Bool
  /-- managers' remuneration depends on activities or results of those companies (n.º 8) -/
  payDependsOnGroup : Bool
  /-- has and publishes a code of conduct (n.º 3 c)) -/
  hasPublishedCode : Bool
  /-- distinct image and communication (n.º 3 d)) -/
  distinctImage : Bool
  /-- holds, directly or through a controlled company, equity in such companies (n.º 3 e)) -/
  holdsEquity : Bool
  /-- has the human, technical, financial and material resources (n.º 5) -/
  hasResources : Bool
  /-- effective, independent decision power over network assets (n.º 5) -/
  effectiveDecisionPower : Bool
  /-- the integrated company gives instructions beyond the approved financial plan (n.º 7) -/
  instructionsBeyondPlan : Bool

/-- Source: DL 15/2022 [decreto] art. 233 n.º 9 (vigor 1900-01-01). Legal separation (n.º 1) and the
distinct-image rule (n.º 3 d)) are not required of LV operators serving fewer than 100 000 clients. -/
def exemptFromSeparation (o : ORD) : Bool := o.lowVoltage && decide (o.clients < 100000)

/-- Source: DL 15/2022 [decreto] art. 233 n.º 1 (vigor 1900-01-01). The ORD must be legally independent
of other, non-distribution activities, unless exempt under n.º 9. -/
def legalSeparationOK (o : ORD) : Bool := exemptFromSeparation o || o.legallySeparate

/-- Source: DL 15/2022 [decreto] art. 233 n.º 3 a)-e), n.º 4 a)-b), n.º 8 (vigor 1900-01-01). Minimum
criteria: managers not on / not linked to / not paid by generation, transport or supply companies, nor
paid by results of the group; code of conduct; no equity in such companies; distinct image unless exempt
(n.º 9; reading: n.º 9 exempts only the form of communication of d), not a), b), c), e)). -/
def minimumCriteriaOK (o : ORD) : Bool :=
  !o.managersInOtherBodies && !o.managersHaveLinks && !o.managersReceiveBenefit && !o.payDependsOnGroup &&
  o.hasPublishedCode && (exemptFromSeparation o || o.distinctImage) && !o.holdsEquity

/-- Source: DL 15/2022 [decreto] art. 233 n.º 5 and n.º 7 (vigor 1900-01-01). An ORD of a vertically
integrated company needs the resources and an effective independent decision power, and the integrated
company may not instruct beyond the approved financial plan (n.º 6 b) allows the plan and debt ceilings). -/
def integratedIndependenceOK (o : ORD) : Bool :=
  !o.verticallyIntegrated || (o.hasResources && o.effectiveDecisionPower && !o.instructionsBeyondPlan)

/-- Source: DL 15/2022 [decreto] art. 233 n.º 1, 3, 5, 7, 9 (vigor 1900-01-01). All of art. 233.º satisfied. -/
def ordCompliant (o : ORD) : Bool := legalSeparationOK o && minimumCriteriaOK o && integratedIndependenceOK o

/-- Source: DL 15/2022 [decreto] art. 234 n.º 1 (vigor 1900-01-01). A compliance programme is required
of an ORD of a vertically integrated company serving at least 100 000 clients. -/
def complianceProgrammeRequired (o : ORD) : Bool := o.verticallyIntegrated && decide (100000 ≤ o.clients)

/-- Arts. 233.º n.º 9 and 234.º n.º 1 are exactly complementary for an integrated LV operator: it is
exempt from separation iff it need not have a compliance programme. -/
theorem bt_complementary (o : ORD) (hbt : o.lowVoltage = true) (hvi : o.verticallyIntegrated = true) :
    exemptFromSeparation o = !complianceProgrammeRequired o := by
  unfold exemptFromSeparation complianceProgrammeRequired
  rw [hbt, hvi]
  by_cases h : o.clients < 100000
  · simp [h]
  · simp [h]
    omega

/-- An operator that is not LV never gets the exemption, whatever its size. -/
theorem non_bt_never_exempt (o : ORD) (h : o.lowVoltage = false) : exemptFromSeparation o = false := by
  simp [exemptFromSeparation, h]

/-- The exemption only relaxes: whatever complies when not exempt complies when exempt. -/
theorem exempt_relaxes (o : ORD) (h : exemptFromSeparation o = false) (ho : ordCompliant o = true) :
    ordCompliant { o with lowVoltage := true, clients := 0 } = true := by
  simp [ordCompliant, legalSeparationOK, minimumCriteriaOK, integratedIndependenceOK,
    exemptFromSeparation] at *
  simp_all

/-- A tie (art. 234.º n.º 5) with the entity or its group: `none` never held, `some k` ceased `k` months ago
(`some 0`: currently held). -/
abbrev Tie := Option Nat

/-- Source: DL 15/2022 [decreto] art. 234 n.º 5 (vigor 1900-01-01). Ineligible if now or in the last two
years (reading: fewer than 24 months ago) a member of a corporate body, service provider, employee or
recipient of dependent benefits of the entity or of companies in a control/group relationship. -/
def tieBlocks (t : Tie) : Bool :=
  match t with
  | none => false
  | some k => decide (k < 24)

/-- Source: DL 15/2022 [decreto] art. 234 n.º 4-5 (vigor 1900-01-01). Eligibility of the person
designated as compliance officer: no blocking tie of the four kinds. -/
def officerEligible (organ provider employee benefits : Tie) : Bool :=
  !(tieBlocks organ || tieBlocks provider || tieBlocks employee || tieBlocks benefits)

/-- Source: DL 15/2022 [decreto] art. 234 n.º 6 (vigor 1900-01-01). Functions last at most five years. -/
def tenureOK (months : Nat) : Bool := decide (months ≤ 60)

/-- Source: DL 15/2022 [decreto] art. 234 n.º 6 (vigor 1900-01-01). Reading A: may serve again once a period
equal to the five-year maximum has passed since the mandate ended. -/
def canReturnA (monthsSinceEnd : Nat) : Bool := decide (60 ≤ monthsSinceEnd)

/-- Source: DL 15/2022 [decreto] art. 234 n.º 6 (vigor 1900-01-01). Reading B: a period equal to the
time actually served. -/
def canReturnB (served monthsSinceEnd : Nat) : Bool := decide (served ≤ monthsSinceEnd)

/-- Reading A is at least as strict as reading B for every legal tenure. -/
theorem compliance_reading_strict (served m : Nat) (h : tenureOK served = true)
    (hA : canReturnA m = true) : canReturnB served m = true := by
  simp [tenureOK, canReturnA, canReturnB] at *; omega

/-- The two readings differ exactly for tenures shorter than five years. -/
theorem compliance_readings_differ : canReturnA 36 = false ∧ canReturnB 36 36 = true := by decide

/-- Source: DL 15/2022 [decreto] art. 234 n.º 2, 7, 8 (vigor 1900-01-01). The programme must include
verification measures and the code of conduct of art. 233.º n.º 3 c), be approved by ERSE beforehand,
and an annual report goes to ERSE. -/
def programmeValid (hasVerification hasCode approvedByERSE : Bool) : Bool :=
  hasVerification && hasCode && approvedByERSE

/-! ## §3 Art. 247.º — supply-security monitoring reports -/

/-- Source: DL 15/2022 [decreto] art. 247 n.º 1 (vigor 2026-08-28). The RMSA is due from DGEG by 31 May of
each even year. -/
def rmsaDue (y : Nat) : Option Date := if y % 2 = 0 then some ⟨y, 5, 31⟩ else none

/-- Source: DL 15/2022 [decreto] art. 247 n.º 2 (vigor 2026-08-28). The simplified report is due by 31 May of
each odd year. -/
def simplifiedDue (y : Nat) : Option Date := if y % 2 = 1 then some ⟨y, 5, 31⟩ else none

/-- Source: DL 15/2022 [decreto] art. 247 n.º 9 (vigor 2026-08-28). Only the RMSA (n.º 1) goes to the
Commission, not the simplified report. -/
def sentToCommission (y : Nat) : Bool := (rmsaDue y).isSome

/-- Source: DL 15/2022 [decreto] art. 247 n.º 5 c)-e) (vigor 2026-08-28). Horizons: supply/demand balance
for five years (c), electricity-security outlook from year 5 to 15 (d), interconnection investment
intentions for at least five years (e). -/
def rmsaHorizonsOK (balanceYears outlookFrom outlookTo interconnectionYears : Nat) : Bool :=
  decide (balanceYears = 5) && decide (outlookFrom = 5) && decide (outlookTo = 15) &&
    decide (5 ≤ interconnectionYears)

/-- Each year exactly one of the two reports falls due, always on 31 May. -/
theorem one_report_per_year (y : Nat) :
    ((rmsaDue y).isSome ≠ (simplifiedDue y).isSome) ∧
    ((rmsaDue y).getD ⟨0,0,0⟩ = ⟨y,5,31⟩ ∨ (simplifiedDue y).getD ⟨0,0,0⟩ = ⟨y,5,31⟩) := by
  unfold rmsaDue simplifiedDue
  by_cases h : y % 2 = 0
  · have h' : ¬ y % 2 = 1 := by omega
    simp [h, h']
  · have h' : y % 2 = 1 := by omega
    simp [h, h']

/-! ## §4 Art. 252.º — interruption of injection or supply -/

/-- Source: DL 15/2022 [decreto] art. 252 n.º 1 (vigor 1900-01-01). Duty to interrupt when there are
strong indications of unlawful appropriation of energy (AIE) or of installation breaches endangering
people or property. -/
def interruptionGround (aie unsafeInstallation : Bool) : Bool := aie || unsafeInstallation

/-- Source: DL 15/2022 [decreto] art. 252 n.º 2-3 (vigor 1900-01-01). The interruption is preceded by a
hearing of the contract holder, who has 10 days (reading: the full period must elapse, counted here
in whichever days the caller uses) and, in the regulated cases, by a reduction of contracted power. -/
def interruptionAllowed (ground heardNotified : Bool) (daysElapsed : Nat)
    (reductionCase reductionDone : Bool) : Bool :=
  ground && heardNotified && decide (10 ≤ daysElapsed) && (!reductionCase || reductionDone)

/-- No interruption before the hearing period has run. -/
theorem no_interruption_before_hearing (g h : Bool) (d : Nat) (r r' : Bool) (hd : d < 10) :
    interruptionAllowed g h d r r' = false := by
  simp [interruptionAllowed]; omega

/-! ## §5 Transitional chapter -/

/-- Source: DL 15/2022 [decreto] art. 276 n.º 4 (vigor 1900-01-01). A beneficiary of injection capacity granted
before DL 76/2019 without licence/registration/certificate has six months from entry into force to
apply, on pain of the procedure being archived and the capacity released. -/
def pending4Deadline (inForce : Date) : Date := addMonths inForce 6

/-- Source: DL 15/2022 [decreto] art. 276 n.º 4 (vigor 1900-01-01). Archived iff no request was lodged by the
deadline (`applied` is the date of the request, if any). -/
def pending4Archived (inForce : Date) (applied : Option Date) : Bool :=
  match applied with
  | none => true
  | some d => decide (pending4Deadline inForce < d)

/-- Source: DL 15/2022 [decreto] art. 276 n.º 2 (vigor 1900-01-01). Deadlines running in pending prior-control
procedures keep the length of the regime in force when counting began. -/
def usesOldDeadlines (countStart inForce : Date) : Bool := decide (countStart < inForce)

/-- Source: DL 15/2022 [decreto] art. 276 n.º 7-8 (vigor 1900-01-01). Agreement procedures with final
classification continue under art. 20.º n.º 12 ff. with their yearly dates referred to the calendar
year after entry into force; other pending requests lapse (new request possible). -/
def agreementReferenceYear (inForce : Date) : Nat := inForce.y + 1

/-- Source: DL 15/2022 [decreto] art. 276 n.º 7-8 (vigor 1900-01-01). Fate of a pending request. -/
def pendingRequestLapses (alreadyFinalClassification : Bool) : Bool := !alreadyFinalClassification

/-- Source: DL 15/2022 [decreto] art. 276 n.º 3 (vigor 1900-01-01). Art. 22.º n.º 10 does not apply to
pending processes waiting for RESP capacity after the lottery with the guarantee already lodged. -/
def art22n10Applies (waitingAfterLottery guaranteeLodged : Bool) : Bool :=
  !(waitingAfterLottery && guaranteeLodged)

/-- A small production unit as in art. 277.º n.º 5. -/
structure Unit277 where
  renewable : Bool
  singleTechnology : Bool
  /-- installed capacity in W -/
  capacityW : Nat
  totalSaleToGrid : Bool
  registeredUnderDL172 : Bool
  inOperation : Bool
  holder : Nat
  connectionPoint : Nat

/-- Source: DL 15/2022 [decreto] art. 277 n.º 5 (vigor 2026-08-28). A unit may be converted if renewable,
single-technology, at most 1 MW, selling all energy to the grid, registered under DL 172/2006 (as
amended by DL 76/2019) and in operation. -/
def unitConvertible (u : Unit277) : Bool :=
  u.renewable && u.singleTechnology && decide (u.capacityW ≤ 1000000) && u.totalSaleToGrid &&
    u.registeredUnderDL172 && u.inOperation

/-- Source: DL 15/2022 [decreto] art. 277 n.º 5-7 (vigor 2026-08-28). A set of units can be merged into one
centre iff non-empty, each is convertible, all have the same holder and connection point (n.º 5), and
the holder applied electronically to DGEG (n.º 6); DGEG then issues one title for the total installed
capacity and the previous registrations lapse (n.º 7). -/
def mergeAllowed (us : List Unit277) (holderApplied : Bool) : Bool :=
  match us with
  | [] => false
  | u :: rest =>
      holderApplied && us.all unitConvertible &&
        rest.all (fun v => v.holder == u.holder && v.connectionPoint == u.connectionPoint)

/-- Source: DL 15/2022 [decreto] art. 277 n.º 7 (vigor 2026-08-28). Capacity of the single title. -/
def mergedCapacity (us : List Unit277) : Nat := (us.map Unit277.capacityW).foldl (· + ·) 0

/-- The per-unit 1 MW cap of n.º 5 does not bound the converted total. -/
theorem conversion_can_exceed_1MW :
    ∃ us : List Unit277, mergeAllowed us true = true ∧ 1000000 < mergedCapacity us :=
  ⟨[⟨true, true, 1000000, true, true, true, 1, 1⟩, ⟨true, true, 1000000, true, true, true, 1, 1⟩],
    by decide +kernel, by decide +kernel⟩

/-- Source: DL 15/2022 [decreto] art. 277 n.º 1, 4 (vigor 2026-08-28). Pequena produção, microprodução and
miniprodução centres may convert into UPAC; the UPAC registration makes the preexisting registrations
lapse. -/
def convertToUPAC (inOperationAsSmallUnit : Bool) : Bool := inOperationAsSmallUnit

/-- Source: DL 15/2022 [decreto] art. 279 n.º 1 (vigor 1900-01-01). The last licence holder of a plant that
stopped before entry into force (or its successor) must give DGEG a closure plan within six months. -/
def closurePlanDeadline (inForce : Date) : Date := addMonths inForce 6

/-- Source: DL 15/2022 [decreto] art. 279 n.º 1 (vigor 1900-01-01). Plan is late if absent or filed after
the deadline. -/
def closurePlanLate (inForce : Date) (filed : Option Date) : Bool :=
  match filed with
  | none => true
  | some d => decide (closurePlanDeadline inForce < d)

/-- Source: DL 15/2022 [decreto] art. 279 n.º 2-3 (vigor 1900-01-01). The last holder bears all dismantling
costs; the RESP operator dismantles unneeded RESP infrastructure (after the grantor's authorisation) at
the last holder's expense. Result: the share of dismantling costs of the last holder, in cents. -/
def lastHolderCost (plantCosts respInfraCosts : Nat) : Nat := plantCosts + respInfraCosts

/-- Source: DL 15/2022 [decreto] art. 279 n.º 4 (vigor 1900-01-01). Failure to comply with n.º 3
bars new injection capacity for the holder and for companies it controls. -/
def barredFromNewCapacity (holderBreached controlledByBreacher : Bool) : Bool :=
  holderBreached || controlledByBreacher

/-- Source: DL 15/2022 [decreto] art. 282 n.º 1 (vigor 1900-01-01). Once ERSE studies find smart meters economically viable,
the Government approves a schedule ensuring 100 % coverage of final clients until 2024 (reading: through 31
December 2024). Returns whether the coverage obligation is breached. -/
def smartMeterBreach (viable scheduleApproved : Bool) (installed total : Nat) (today : Date) : Bool :=
  viable && scheduleApproved && decide (⟨2024, 12, 31⟩ < today) && decide (installed < total)

/-- Source: DL 15/2022 [decreto] art. 282 n.º 2 (vigor 1900-01-01). ERSE presents, within six months of entry
into force, a schedule by area with quarterly phasing for LV networks. -/
def ersePresentationDeadline (inForce : Date) : Date := addMonths inForce 6

/-- Source: DL 15/2022 [decreto] art. 285 n.º 1-2 (vigor 1900-01-01). LV concession contracts are extended
automatically, even if their term has passed, until the new operator actually starts. -/
def lvConcessionInForce (termPassed newOperatorStarted : Bool) : Bool := !newOperatorStarted || !termPassed

/-- Source: DL 15/2022 [decreto] art. 285 n.º 3 (vigor 1900-01-01). Until the new operator starts, the
concessionaire sends the grantor an updated asset register every year in open digital format, splitting
specific, shared-by-sets and shared-by-all assets. -/
def cadastreDue (newOperatorStarted : Bool) (yearsSinceLast : Nat) : Bool :=
  !newOperatorStarted && decide (1 ≤ yearsSinceLast)

/-- Source: DL 15/2022 [decreto] art. 285 n.º 4 (vigor 1900-01-01). Current contracts may be amended
(transitorily until their end) only for the three aims a)-c). -/
def amendmentPermitted (newTech mobilityTransition smartGrids : Bool) : Bool :=
  newTech || mobilityTransition || smartGrids

/-- Source: DL 15/2022 [decreto] art. 285 n.º 5 (vigor 1900-01-01). Within three months of entry into force the
concessionaire agrees the contractual amendments with ANMP. -/
def amendmentAgreementDeadline (inForce : Date) : Date := addMonths inForce 3

/-- Publication date of the act (header of the DB row: DR n.º 10/2022, 2022-01-14). -/
def publication : Date := ⟨2022, 1, 14⟩

/-- Source: DL 15/2022 [decreto] art. 286 n.º 1 (vigor 1900-01-01). DGEG sets the accreditation criteria of the
closed-distribution operator within 120 days of publication (calendar days, reading). -/
def accreditationCriteriaDeadline : Date := publication.addDays 120

example : accreditationCriteriaDeadline = ⟨2022, 5, 14⟩ := by decide +kernel

/-- Source: DL 15/2022 [decreto] art. 287 n.º 1-2 (vigor 1900-01-01). Last-resort supply licences stay until a new
licence is granted; until then the CUR must buy from producers with guaranteed or bonus remuneration and
from producers with connection power up to 1 MW. -/
def curMustBuy (newLicenceGranted guaranteedOrBonus : Bool) (connectionW : Nat) : Bool :=
  !newLicenceGranted && (guaranteedOrBonus || decide (connectionW ≤ 1000000))

/-- Customer levels in art. 289.º -/
inductive Level | mt | bte | btnLarge | btnSmall
  deriving DecidableEq, Repr

/-- Source: DL 15/2022 [decreto] art. 289 n.º 1 (vigor 2025-04-24). End of the CUR obligation: BTE 31 Dec 2022; BTN
(both bands) 31 Dec 2027; MT has no date in the text (parameter `mtEnd`). -/
def transitionalEnd (mtEnd : Option Date) : Level → Option Date
  | .mt => mtEnd
  | .bte => some ⟨2022, 12, 31⟩
  | .btnLarge => some ⟨2027, 12, 31⟩
  | .btnSmall => some ⟨2027, 12, 31⟩

/-- Source: DL 15/2022 [decreto] art. 289 n.º 2 (vigor 2025-04-24). Transitional tariff = energy + network access +
commercialization tariffs, with no worsening factor. -/
def transitionalTariff (energy access commercialization : Int) : Int := energy + access + commercialization

/-- Source: DL 15/2022 [decreto] art. 289 n.º 4 (vigor 2025-04-24). From the end date of the level, new contracts
must be at free prices (reading: before it they may still be under the transitional tariff). Vulnerable
clients keep the CUR option (n.º 6, see `vulnerableMayUseCUR`). -/
def newContractMustBeFree (mtEnd : Option Date) (l : Level) (d : Date) : Bool :=
  match transitionalEnd mtEnd l with
  | none => false
  | some e => decide (e ≤ d)

/-- Source: DL 15/2022 [decreto] art. 289 n.º 3 (vigor 2025-04-24). Until 31 Dec 2027 free-price BTN clients may
opt for a regime equivalent to the transitional tariffs. -/
def equivalentRegimeOption (l : Level) (d : Date) : Bool :=
  (l == .btnLarge || l == .btnSmall) && decide (d ≤ ⟨2027, 12, 31⟩)

/-- Source: DL 15/2022 [decreto] art. 289 n.º 6 (vigor 2025-04-24). Economically vulnerable clients may opt for
the CUR and keep the network-access discount. -/
def vulnerableMayUseCUR (vulnerable : Bool) : Bool := vulnerable

/-- Source: DL 15/2022 [decreto] art. 289 n.º 7 (vigor 2025-04-24); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. Each CUR notifies its clients at least six months before the
end date. -/
def noticeInTime (sent endDate : Date) : Bool := decide (sent ≤ mesesAntes endDate 6)

/-- Notice on 31 August for 28 February: the last day was 28 August. -/
example : noticeInTime ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

theorem forced_free_mono (mtEnd : Option Date) (l : Level) (d d' : Date) (h : d ≤ d')
    (hf : newContractMustBeFree mtEnd l d = true) : newContractMustBeFree mtEnd l d' = true := by
  unfold newContractMustBeFree at *
  generalize transitionalEnd mtEnd l = t at *
  cases t with
  | none => simp at hf
  | some e =>
    simp only [decide_eq_true_eq] at *
    exact Nat.le_trans hf h

theorem bte_ends_before_btn : newContractMustBeFree none .bte ⟨2023, 1, 1⟩ = true ∧
    newContractMustBeFree none .btnSmall ⟨2023, 1, 1⟩ = false := by decide

/-- Without a date for MT the text imposes no cut-off at all. -/
theorem mt_no_cutoff (d : Date) : newContractMustBeFree none .mt d = false := rfl

/-- Source: DL 15/2022 [decreto] art. 290 n.º 1 (vigor 1900-01-01). Only tariff adjustments for guaranteed or
bonus-remuneration over-costs incurred up to 31 Dec 2025 may be passed through to regulated revenues. -/
def adjustmentPassable (overcostDate : Date) : Bool := decide (overcostDate ≤ ⟨2025, 12, 31⟩)

/-- Source: DL 15/2022 [decreto] art. 292 n.º 1-2 (vigor 1900-01-01). ADENE (OLMCA) and the SEN global manager keep
the switching functions until the art. 153.º licence is granted. -/
def switchingOperatorIsLicensed (licenceGranted : Bool) : Bool := licenceGranted

/-- Source: DL 15/2022 [decreto] art. 292 n.º 3 (vigor 1900-01-01). The competitive procedure for the OLMCA
licence runs within one year of entry into force. -/
def olmcaProcedureDeadline (inForce : Date) : Date := addMonths inForce 12

/-- Source: DL 15/2022 [decreto] art. 292 n.º 4 (vigor 1900-01-01). If the licence holder asks, ADENE and the global
manager have 60 days (calendar, reading) to transfer systems, hand over data free of charge and
identify staff. -/
def handoverDeadline (request : Date) : Date := request.addDays 60

/-- Source: DL 15/2022 [decreto] art. 293 n.º 1 (vigor 1900-01-01). The social tariff regime is reviewed in the
last six months of each four-year period counted from entry into force: window `k` (k ≥ 1) is
`[inForce + 48k − 6 months, inForce + 48k months]`. -/
def reviewWindow (inForce : Date) (k : Nat) : Date × Date :=
  (addMonths inForce (48 * k - 6), addMonths inForce (48 * k))

/-- Source: DL 15/2022 [decreto] art. 293 n.º 1 (vigor 1900-01-01). Whether `d` lies in a review window (first
twenty periods). -/
def inReviewWindow (inForce d : Date) : Bool :=
  (List.range 20).any fun i =>
    let w := reviewWindow inForce (i + 1)
    decide (w.1 ≤ d) && decide (d ≤ w.2)

/-- Source: DL 15/2022 [decreto] art. 295 n.º 1 (vigor 1900-01-01). ERSE's study on ocean renewables is due one year
after entry into force. -/
def oceanStudyDeadline (inForce : Date) : Date := addMonths inForce 12

/-- Source: DL 15/2022 [decreto] art. 296 n.º 2 (vigor 1900-01-01). The flow-reversal study is carried out by an
independent entity chosen by prior consultation inviting at least three entities, and submitted within
one year of entry into force. -/
def fluxStudyValid (invited : Nat) (submitted inForce : Date) : Bool :=
  decide (3 ≤ invited) && decide (submitted ≤ addMonths inForce 12)

/-- Source: DL 15/2022 [decreto] art. 297 n.º 1 (vigor 1900-01-01). DGEG's market-agent registration platform is due
one year after entry into force. -/
def platformDeadline (inForce : Date) : Date := addMonths inForce 12

/-- Source: DL 15/2022 [decreto] art. 300 n.º 3 (vigor 1900-01-01). Amount to pass into the global system use tariff
(cents; negative = net revenue): costs of REN Trading and the RNT concessionaire under the CAEs plus
dismantling costs of the last CAE plant (not if its commercial exploitation continues after the CAE),
minus revenue from the CAE energy and from natural-gas auctions. -/
def caeDifferential (renCosts dismantlingCosts energyRevenue gasAuctionRevenue : Int)
    (exploitationContinues : Bool) : Int :=
  (renCosts + (if exploitationContinues then 0 else dismantlingCosts)) - (energyRevenue + gasAuctionRevenue)

/-- Source: DL 15/2022 [decreto] art. 300 n.º 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. The RNT concessionaire's technical assessment must be done at
least six months before the last CAE plant lapses. -/
def assessmentInTime (assessment lapse : Date) : Bool := decide (assessment ≤ mesesAntes lapse 6)

/-- Source: DL 15/2022 [decreto] art. 300 n.º 1 (vigor 1900-01-01). CAE plants keep operating under their contract
until its end. -/
def caePlantUnderContract (contractEnded : Bool) : Bool := !contractEnded

theorem caeDifferential_mono (c d r g : Int) (b : Bool) (c' : Int) (h : c ≤ c') :
    caeDifferential c d r g b ≤ caeDifferential c' d r g b := by
  unfold caeDifferential; split <;> omega

theorem caeDifferential_antitone (c d r g r' : Int) (b : Bool) (h : r ≤ r') :
    caeDifferential c d r' g b ≤ caeDifferential c d r g b := by
  unfold caeDifferential; split <;> omega

theorem caeDifferential_continuing (c d r g : Int) (d' : Int) :
    caeDifferential c d r g true = caeDifferential c d' r g true := by
  simp [caeDifferential]

/-- Source: DL 15/2022 [decreto] art. 301 n.º 1-2 (vigor 1900-01-01). The line easement regime is to be submitted
by DGEG within six months of entry into force; until the new legislation enters into force, DL 43335
keeps governing installation and easements. -/
def easementProjectDeadline (inForce : Date) : Date := addMonths inForce 6

/-- Source: DL 15/2022 [decreto] art. 301 n.º 2 (vigor 1900-01-01). Old regime applies strictly before the new
legislation starts (none yet: always). -/
def oldEasementRegimeApplies (newLawStart : Option Date) (d : Date) : Bool :=
  match newLawStart with
  | none => true
  | some s => decide (d < s)

/-- Source: DL 15/2022 [decreto] art. 303 n.º 1 (vigor 1900-01-01). The regulations of art. 235.º must be updated
within 18 months. -/
def regulationUpdateDeadline (inForce : Date) : Date := addMonths inForce 18

end Law.Acts.DL_15_2022.P005
