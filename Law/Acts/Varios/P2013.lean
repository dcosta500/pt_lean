import Law.Common

/-!
# Varios batch 2013: Portaria 260/2009 (agri-food quality support, PRODER), Portaria 275/2010 (OSH service fees),
# Portaria 1099/2010 (municipal hunting zone Canelas - Espiunca), Portaria 119/2011 (justice modernisation fund),
# Portaria 232/2012 (review of the Portuguese-abroad exam), Portaria 261/2013 (stewards at sports events),
# Portaria 207-A/2013 (LPG/NG vehicles), Portaria 20/2013 (directed fishing bans), Portaria 368/2013 (court archives)

## Articles formalized
* Portaria 260/2009 [anexo] art. 7 (annual applications, at most five consecutive years from the first),
  art. 8 (annual ceiling 3 000 € per holding; only certified areas/livestock count), art. 10 (priority ranking
  MPB > DOP(3+) > DOP(1-2) > IGP(3+) > IGP(1-2) > ETG > PRODI, then decreasing area/CN; decision by 15 September),
  art. 11 (OC -> GPP by 30 January of the following year, GPP -> IFAP by 15 March; payment after controls).
* Portaria 275/2010 [corpo] art. 2 (fees for authorisation of OSH services; surcharge 325 € per area for high risk).
* Portaria 1099/2010 [corpo] art. 2 (zone created for six years, 2 932 ha), art. 3 (hunter access shares
  25/30/35/10 %).
* Portaria 119/2011 [anexo] art. 2 (plan by 31 December of the previous year, report by 15 April of the following
  year, strategic proposals by 31 October of the previous year), art. 5 (financing up to 100 %; instruction
  elements and the n.º 7 exemptions), art. 8 (documents within 30 days of notification), art. 9 (advances:
  270 / 30 days; payment block; extension by at least the reprogramming period), art. 10 (half-yearly reports for
  projects longer than 12 months, final report), art. 11 (resolution on imputable non-compliance; refund in 30 days).
* Portaria 232/2012 [corpo] art. 7-A (5 / 3 / 3 working days; 20 € fee refunded only on a higher grade),
  art. 7-B (5 / 15 / 3 working days; no review of a reviewed exam).
* Portaria 261/2013 [corpo] art. 4 (coordinator for high-risk events; steward ratios 1/300, 1/400; minimum two;
  spectators = tickets issued up to 72 h before), art. 5 (communications 48 h / 6 h / 2 h before),
  art. 7 (entry into force 15 days after publication on 2013-08-14).
* Portaria 207-A/2013 [decreto] art. 2 (entry into force 15 days after publication on 2013-06-25); [anexo] art. 8
  (extraordinary inspection in a category B centre; certificate issued less than 30 days before).
* Portaria 20/2013 [corpo] art. 1 (directed fishing banned at 80 % of quota, 95 % for anglerfish and rays; bycatch
  5 % of landings or 50 kg for rays; Beryx regime; continuation after 30 September by despacho).
* Portaria 368/2013 [anexo] art. 2 (start of conservation periods; "findos" 3 months after the trigger),
  art. 12 (digital preservation plan within 2 years of publication on 2013-12-24).

## Modelling choices and readings
* Publication dates come from the DB header of each act. "N dias" are calendar days added to the trigger date
  (trigger day not counted), via `Date.addDays`. "N anos" / "N meses" use `addMonths` (day clamped).
* Working-day periods (Portaria 232/2012) are modelled as counts of working days elapsed; the calendar of
  holidays is outside the text.
* Portaria 261/2013 art. 4: "a relação ... é de 1/300" is read as one steward per started block of 300 spectators
  (ceiling division), floored at two (n.º 3). The floor reading is given as an alternative (`stewardsFloorReading`)
  and the two differ (`ceil_vs_floor_differ`).
* Portaria 20/2013 art. 1: utilisation and bycatch shares are in milli-percent (`Rate`); "até 5 %" is inclusive.
  n.º 5 (continuation after 30 September) is attached to the 80 % threshold only, as worded; whether the despacho
  is issued is a `Bool` input.
* Portaria 260/2009 art. 7: years are numbered from the year of the first application (year 1); eligibility is
  years 1..5, consecutively counted (a skipped year still consumes the window).
* Portaria 119/2011 art. 9 n.º 6: "prorrogados, no mínimo, por período equivalente" sets only a lower bound on the
  extension; the granted extension is an input checked against it.

## Findings
None.

## Notes (not findings)
* Portaria 119/2011 anexo arts. 2, 5, 8, 10 alternate "IGFEJ" and "IGFIJ" for the same institute (the old name);
  a drafting slip that changes nothing.
* Portaria 119/2011 art. 9 n.º 6 "no mínimo" leaves the extension unbounded above (`extension_unbounded_above`);
  a harmless drafting choice, not a gap, since the extension is tied to an approved reprogramming.
* Portaria 260/2009 art. 8 n.º 2: the unit amounts (anexo I) and art. 10 n.º 2 CN table (anexo II) are not in
  this batch; unit amounts are a parameter and the ranking takes CN already converted.
* Portaria 1099/2010 art. 3: the four shares add up to exactly 100 % (`hunter_shares_total`).
* Portaria 261/2013 art. 4: for events below 600 (1/300) or 800 (1/400) spectators the minimum of two governs
  (`minimum_two_governs_small`).

## Left out
* Portaria 368/2013 [anexo] art. 7 (triaged): sampling with an error "que rondará os 10%" and remittance to the
  district archive; no decidable condition.
-/

namespace Law.Acts.Varios.P2013

open Law

/-- Add `k` calendar months, clamping the day to the last day of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Portaria 260/2009 — support for agri-food quality schemes -/

/-- Source: Portaria 260/2009 [anexo] art. 7 n.º 1-2 (vigor 1900-01-01). The yearly application is eligible only
in years 1..5 counted consecutively from the year of the first application (year 1). -/
def aidYearEligible (yearIndex : Nat) : Bool := 1 ≤ yearIndex && yearIndex ≤ 5

/-- Source: Portaria 260/2009 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Year index of a calendar year, counted from
the year of the first application (consecutive, skipped years count). -/
def aidYearIndex (firstApplicationYear year : Nat) : Nat := year + 1 - firstApplicationYear

theorem aid_window_closes_after_five (first : Nat) : aidYearEligible (aidYearIndex first (first + 5)) = false := by
  simp [aidYearEligible, aidYearIndex]; omega

/-- Source: Portaria 260/2009 [anexo] art. 8 n.º 1 (vigor 2010-08-28). Annual ceiling per holding: 3 000 €. -/
def aidAnnualCap : Cents := 300000

/-- One product group line: unit amount (anexo I, a parameter), quantity (ha or CN, in hundredths), and whether
it is under the control and certification system. -/
structure AidLine where
  unitAmountPerUnit : Cents
  quantityHundredths : Nat
  certified : Bool

/-- Source: Portaria 260/2009 [anexo] art. 8 n.º 1-3 (vigor 2010-08-28). Annual support: sum over certified lines of
unit amount × quantity, capped at 3 000 € per holding. -/
def aidAmount (lines : List AidLine) : Cents :=
  let raw := (lines.filter (·.certified)).foldl
    (fun acc l => acc + l.unitAmountPerUnit * (l.quantityHundredths : Int) / 100) 0
  min raw aidAnnualCap

theorem aid_never_exceeds_cap (ls : List AidLine) : aidAmount ls ≤ aidAnnualCap := by
  unfold aidAmount; exact Int.min_le_right _ _

theorem aid_uncertified_ignored (ls : List AidLine) (l : AidLine) (h : l.certified = false) :
    aidAmount (l :: ls) = aidAmount ls := by
  simp [aidAmount, List.filter, h]

/-- Quality scheme of an application, for ranking. -/
inductive Scheme | MPB | DOP | IGP | ETG | PRODI
  deriving DecidableEq, Repr

/-- Source: Portaria 260/2009 [anexo] art. 10 n.º 1 (vigor 2010-08-28). Priority class (0 is highest): MPB; DOP with
3+ products; DOP with 1-2; IGP with 3+; IGP with 1-2; ETG; PRODI. -/
def priorityClass (s : Scheme) (certifiedProducts : Nat) : Nat :=
  match s with
  | .MPB => 0
  | .DOP => if certifiedProducts ≥ 3 then 1 else 2
  | .IGP => if certifiedProducts ≥ 3 then 3 else 4
  | .ETG => 5
  | .PRODI => 6

structure AidApplication where
  scheme : Scheme
  certifiedProducts : Nat
  areaHundredthsHa : Nat
  livestockHundredthsCN : Nat   -- already converted with the anexo II table

/-- Source: Portaria 260/2009 [anexo] art. 10 n.º 1-2 (vigor 2010-08-28). `a` ranks before `b`: lower priority
class; within a class, larger area, then (equal area) more CN. -/
def ranksBefore (a b : AidApplication) : Bool :=
  let ca := priorityClass a.scheme a.certifiedProducts
  let cb := priorityClass b.scheme b.certifiedProducts
  ca < cb || (ca == cb && (a.areaHundredthsHa > b.areaHundredthsHa ||
    (a.areaHundredthsHa == b.areaHundredthsHa && a.livestockHundredthsCN > b.livestockHundredthsCN)))

/-- Area never lifts an application over a better priority class. -/
theorem class_dominates_area (a b : AidApplication)
    (h : priorityClass a.scheme a.certifiedProducts < priorityClass b.scheme b.certifiedProducts) :
    ranksBefore b a = false := by
  simp only [ranksBefore]
  have h1 : ¬ priorityClass b.scheme b.certifiedProducts < priorityClass a.scheme a.certifiedProducts := by omega
  have h2 : (priorityClass b.scheme b.certifiedProducts == priorityClass a.scheme a.certifiedProducts) = false := by
    simp; omega
  simp [h1, h2]

/-- Source: Portaria 260/2009 [anexo] art. 10 n.º 3-4 (vigor 2010-08-28). The decision (by the PRODER manager, on
eligibility, ranking and budget) is communicated by IFAP by 15 September of the application year. -/
def decisionDeadline (applicationYear : Nat) : Date := ⟨applicationYear, 9, 15⟩

/-- Source: Portaria 260/2009 [anexo] art. 10 n.º 3 (vigor 2010-08-28). Approval requires eligibility and that the
application fits in the budget after the higher-ranked ones. -/
def aidApproved (eligible : Bool) (cumulativeRequestedIncl budget : Cents) : Bool :=
  eligible && decide (cumulativeRequestedIncl ≤ budget)

/-- Source: Portaria 260/2009 [anexo] art. 11 n.º 3 (vigor 2010-08-28). OCs send the art. 6 c) information to GPP by
30 January of the year after the payment-claim year. -/
def ocToGppDeadline (claimYear : Nat) : Date := ⟨claimYear + 1, 1, 30⟩

/-- Source: Portaria 260/2009 [anexo] art. 11 n.º 3 (vigor 2010-08-28). GPP sends the validated information to IFAP by
15 March following. -/
def gppToIfapDeadline (claimYear : Nat) : Date := ⟨claimYear + 1, 3, 15⟩

/-- Source: Portaria 260/2009 [anexo] art. 11 n.º 1-2 (vigor 2010-08-28). Annual payment by IFAP requires a payment
claim and completion of administrative and on-the-spot controls. -/
def aidPayable (paymentClaimFiled adminControlsDone onSpotControlsDone : Bool) : Bool :=
  paymentClaimFiled && adminControlsDone && onSpotControlsDone

theorem gpp_after_oc (y : Nat) : ocToGppDeadline y < gppToIfapDeadline y := by
  show Date.key _ < Date.key _
  simp only [ocToGppDeadline, gppToIfapDeadline, Date.key]; omega

/-! ## Portaria 275/2010 — fees for OSH service authorisation -/

inductive OshArea | safety | health
  deriving DecidableEq, Repr

inductive OshAct | externalService | internalExemption | inspection | urgentInspection
  deriving DecidableEq, Repr

/-- Source: Portaria 275/2010 [corpo] art. 2 a)-e) (vigor 2026-01-29). Fee per act; equal for the safety and health
areas (c) revoked). -/
def oshFee : OshAct → OshArea → Cents
  | .externalService, _ => 45000
  | .internalExemption, _ => 58000
  | .inspection, _ => 193500
  | .urgentInspection, _ => 322500

/-- Source: Portaria 275/2010 [corpo] art. 2 f) (vigor 2026-01-29). High-risk activities: 325 € more per area. -/
def oshHighRiskSurcharge (areas : Nat) : Cents := 32500 * (areas : Int)

theorem osh_fee_area_independent (a : OshAct) : oshFee a .safety = oshFee a .health := by
  cases a <;> rfl

theorem osh_urgent_premium : ∀ a, oshFee .urgentInspection a - oshFee .inspection a = 129000 := by
  intro a; cases a <;> decide

/-! ## Portaria 1099/2010 — municipal hunting zone Canelas - Espiunca -/

/-- Source: Portaria 1099/2010 [corpo] art. 2 (vigor 1900-01-01). Zone created for six years (area 2 932 ha); end of
the period from a start date (outside the text, a parameter). -/
def huntingZoneEnd (start : Date) : Date := addMonths start (6 * 12)

/-- Source: Portaria 1099/2010 [corpo] art. 2 (vigor 1900-01-01). Area of the zone, in hectares. -/
def huntingZoneAreaHa : Nat := 2932

/-- Hunter category under art. 15 a)-d) of DL 202/2004 (as cited). -/
inductive HunterCat | a | b | c | d
  deriving DecidableEq, Repr

/-- Source: Portaria 1099/2010 [corpo] art. 3 a)-d) (vigor 1900-01-01). Share of access per hunter category (%). -/
def hunterShare : HunterCat → Nat
  | .a => 25 | .b => 30 | .c => 35 | .d => 10

theorem hunter_shares_total :
    hunterShare .a + hunterShare .b + hunterShare .c + hunterShare .d = 100 := by decide

/-! ## Portaria 119/2011 — justice modernisation fund -/

/-- Source: Portaria 119/2011 [anexo] art. 2 n.º 2 a) (vigor 2017-08-02). Annual activity plan approved by 31
December of the previous year. -/
def planDeadline (year : Nat) : Date := ⟨year - 1, 12, 31⟩

/-- Source: Portaria 119/2011 [anexo] art. 2 n.º 2 b) (vigor 2017-08-02). Annual execution report approved by 15 April
of the following year. -/
def reportDeadline (year : Nat) : Date := ⟨year + 1, 4, 15⟩

/-- Source: Portaria 119/2011 [anexo] art. 2 n.º 2 c) (vigor 2017-08-02). Strategic proposals presented to the
minister by 31 October of the previous year. -/
def proposalsDeadline (year : Nat) : Date := ⟨year - 1, 10, 31⟩

theorem proposals_before_plan (y : Nat) : proposalsDeadline y < planDeadline y := by
  show Date.key _ < Date.key _
  simp only [proposalsDeadline, planDeadline, Date.key]; omega

/-- Source: Portaria 119/2011 [anexo] art. 5 n.º 2 f) (vigor 2017-08-02). The financing percentage set in the notice
may go up to 100 % of eligible expenditure (milli-percent). -/
def financingRateValid (r : Rate) : Bool := decide (0 ≤ r ∧ r ≤ 100000)

/-- Kind of project for the instruction exemptions. -/
structure FundProject where
  cofinancedByOtherFund : Bool
  copyOfOtherApplicationGiven : Bool
  pilotApprovedByMinister : Bool

/-- Source: Portaria 119/2011 [anexo] art. 5 n.º 4, 7 (vigor 2017-08-02). Elements d), e), f) of n.º 4 (financial
programming, benefits, contribution to modernisation) are required unless the project is cofinanced by another fund
(with a copy of that application) or is an approved proof-of-concept/pilot. -/
def requiresDEF (p : FundProject) : Bool :=
  !((p.cofinancedByOtherFund && p.copyOfOtherApplicationGiven) || p.pilotApprovedByMinister)

/-- Source: Portaria 119/2011 [anexo] art. 8 n.º 6 (vigor 2017-08-02). Contract documents due within 30 calendar days
of the notification of approval. -/
def contractDocsDeadline (notified : Date) : Date := notified.addDays 30

inductive PaymentMode | advanceOnNeed | advanceOnInvoice | reimbursement
  deriving DecidableEq, Repr

/-- Source: Portaria 119/2011 [anexo] art. 9 n.º 2 a) (vigor 2017-08-02). An advance on justified need may not exceed
the financial programming of the application for the economic year. -/
def advanceOnNeedAllowed (amount programmedForYear : Cents) (needJustified : Bool) : Bool :=
  needJustified && decide (amount ≤ programmedForYear)

/-- Source: Portaria 119/2011 [anexo] art. 9 n.º 3-4, 6 (vigor 2017-08-02). Days, from the day after the effective
payment, to present proof: 270 for advance on need, 30 for advance on invoice, plus any extension granted. -/
def proofPeriodDays : PaymentMode → Option Nat
  | .advanceOnNeed => some 270
  | .advanceOnInvoice => some 30
  | .reimbursement => none

/-- Source: Portaria 119/2011 [anexo] art. 9 n.º 3-4, 6 (vigor 2017-08-02). Last day to present proof of an advance:
`paid + period + extension` (day of payment not counted). -/
def proofDeadline (m : PaymentMode) (paid : Date) (extensionDays : Nat) : Option Date :=
  (proofPeriodDays m).map fun k => paid.addDays (k + extensionDays)

/-- Source: Portaria 119/2011 [anexo] art. 9 n.º 6 (vigor 2017-08-02). An extension after an approved reprogramming
must be at least the length of the reprogramming. -/
def extensionValid (reprogrammingApproved : Bool) (reprogrammingDays extensionDays : Nat) : Bool :=
  if reprogrammingApproved then decide (reprogrammingDays ≤ extensionDays) else extensionDays == 0

theorem extension_unbounded_above (r e : Nat) (h : r ≤ e) : extensionValid true r e = true := by
  simp [extensionValid, h]

/-- Source: Portaria 119/2011 [anexo] art. 9 n.º 5 (vigor 2017-08-02). No further payment (to this or any other
application of the beneficiary) while some advance proof is overdue. -/
def furtherPaymentsBlocked (overdueProofs : List Bool) : Bool := overdueProofs.any id

/-- Source: Portaria 119/2011 [anexo] art. 9 n.º 7 (vigor 2017-08-02). Under an advance on need, unexecuted funds may
be returned only after the final report (art. 10 n.º 3). -/
def mayReturnUnexecuted (finalReportPresented : Bool) : Bool := finalReportPresented

/-- Source: Portaria 119/2011 [anexo] art. 10 n.º 3 (vigor 2017-08-02). Half-yearly reports are owed only for projects
lasting more than 12 months; a final report is always owed. -/
def halfYearlyReportsRequired (durationMonths : Nat) : Bool := durationMonths > 12

/-- Source: Portaria 119/2011 [anexo] art. 10 n.º 2 (vigor 2017-08-02). Any change to the approved physical,
financial or temporal programming needs prior approval. -/
def changeLawful (changed priorApproval : Bool) : Bool := !changed || priorApproval

/-- Source: Portaria 119/2011 [anexo] art. 11 n.º 1 (vigor 2017-08-02). The contract may be resolved on non-compliance
with objectives, obligations or start/end deadlines imputable to the beneficiary. -/
def contractResolvable (nonCompliance imputableToBeneficiary : Bool) : Bool :=
  nonCompliance && imputableToBeneficiary

/-- Source: Portaria 119/2011 [anexo] art. 11 n.º 2 (vigor 2017-08-02). On resolution, amounts received are refunded
within 30 calendar days of notification. -/
def refundDeadline (notified : Date) : Date := notified.addDays 30

/-! ## Portaria 232/2012 — review of the written part of the exam -/

/-- Source: Portaria 232/2012 [corpo] art. 7-A n.º 2, 4, 5 (vigor 2017-08-08). Working-day periods: request 5 days after
the publication of grades; jury sends scan in 3; reasoned request 3 days after the read receipt. -/
def reviewRequestDays : Nat := 5
/-- Source: Portaria 232/2012 [corpo] art. 7-A n.º 4 (vigor 2017-08-08). Days for the local jury to send the scanned exam. -/
def scanSendDays : Nat := 3
/-- Source: Portaria 232/2012 [corpo] art. 7-A n.º 5 (vigor 2017-08-08). Days for the reasoned review request. -/
def reasonedRequestDays : Nat := 3

/-- Source: Portaria 232/2012 [corpo] art. 7-A n.º 2 (vigor 2017-08-08). A request filed `elapsed` working days after
publication of the grades is timely. -/
def reviewRequestTimely (elapsedWorkingDays : Nat) : Bool := elapsedWorkingDays ≤ reviewRequestDays

/-- Source: Portaria 232/2012 [corpo] art. 7-A n.º 3 (vigor 2017-08-08). Fee 20 €, refunded only if the review gives a
higher grade. -/
def reviewFeeKept (oldGrade newGrade : Nat) : Cents := if newGrade > oldGrade then 0 else 2000

/-- Source: Portaria 232/2012 [corpo] art. 7-B n.º 1-3 (vigor 2017-08-08). Working days: local jury proposal 5, national
jury decision 15, communication 3. -/
def reviewStageDays : List Nat := [5, 15, 3]

/-- Source: Portaria 232/2012 [corpo] art. 7-B n.º 4 (vigor 2017-08-08). A review request on an already reviewed exam
is inadmissible. -/
def reviewAdmissible (alreadyReviewed : Bool) (elapsedWorkingDays : Nat) : Bool :=
  !alreadyReviewed && reviewRequestTimely elapsedWorkingDays

theorem fee_kept_if_same_grade (g : Nat) : reviewFeeKept g g = 2000 := by simp [reviewFeeKept]

/-- Maximum working days from receipt of the reasoned request to the communication of the decision. -/
theorem review_stages_total : reviewStageDays.foldl (· + ·) 0 = 23 := by decide

/-! ## Portaria 261/2013 — stewards at sports events -/

/-- Source: Portaria 261/2013 [corpo] art. 4 n.º 1 (vigor 2021-01-17). A high-risk event needs a security
coordinator. -/
def coordinatorRequired (highRisk : Bool) : Bool := highRisk

/-- Source: Portaria 261/2013 [corpo] art. 4 n.º 2 (vigor 2021-01-17). Spectators per steward: 300 for high-risk
senior events, 400 otherwise. -/
def spectatorsPerSteward (highRisk senior : Bool) : Nat := if highRisk && senior then 300 else 400

/-- Source: Portaria 261/2013 [corpo] art. 4 n.º 2-4 (vigor 2021-01-17). Minimum stewards: one per started block of
the ratio over tickets/invitations issued up to 72 h before, never fewer than two. -/
def minStewards (highRisk senior : Bool) (ticketsIssued72h : Nat) : Nat :=
  max 2 ((ticketsIssued72h + spectatorsPerSteward highRisk senior - 1) / spectatorsPerSteward highRisk senior)

/-- Alternative reading of the ratio (floor division), with the same floor of two. -/
def stewardsFloorReading (highRisk senior : Bool) (tickets : Nat) : Nat :=
  max 2 (tickets / spectatorsPerSteward highRisk senior)

theorem min_two (h s : Bool) (n : Nat) : 2 ≤ minStewards h s n := by
  simp [minStewards]; omega

theorem minimum_two_governs_small (n : Nat) (hn : n ≤ 600) : minStewards true true n = 2 := by
  simp [minStewards, spectatorsPerSteward]; omega

theorem ceil_vs_floor_differ : minStewards true true 1000 = 4 ∧ stewardsFloorReading true true 1000 = 3 := by
  decide

theorem minStewards_monotone (h s : Bool) (m n : Nat) (hmn : m ≤ n) : minStewards h s m ≤ minStewards h s n := by
  unfold minStewards
  have : (m + spectatorsPerSteward h s - 1) / spectatorsPerSteward h s
      ≤ (n + spectatorsPerSteward h s - 1) / spectatorsPerSteward h s := Nat.div_le_div_right (by omega)
  omega

/-- Source: Portaria 261/2013 [corpo] art. 5 n.º 1 b), 2 (vigor 2021-01-17). Hours before kick-off by which: the
coordinator is identified (48), the steward list sent (6), the updated list sent to the police (2). -/
structure CommsHoursBefore where
  coordinatorId : Nat
  stewardList : Nat
  policeUpdate : Nat

/-- Source: Portaria 261/2013 [corpo] art. 5 n.º 1 b), 2 (vigor 2021-01-17). Communications are timely when sent at
least 48 h, 6 h and 2 h before the start. -/
def commsTimely (c : CommsHoursBefore) : Bool :=
  c.coordinatorId ≥ 48 && c.stewardList ≥ 6 && c.policeUpdate ≥ 2

/-- Source: Portaria 261/2013 [corpo] art. 5 n.º 3 (vigor 2021-01-17). Fewer stewards than the art. 4 minimum is a
breach (referred to Lei 34/2013 art. 59 n.º 3 d)). -/
def stewardShortfall (highRisk senior : Bool) (tickets deployed : Nat) : Bool :=
  deployed < minStewards highRisk senior tickets

/-- Source: Portaria 261/2013 [corpo] art. 7 (vigor 1900-01-01). Entry into force 15 days after publication
(2013-08-14). -/
def p261EntryIntoForce : Date := (⟨2013, 8, 14⟩ : Date).addDays 15

theorem p261_eif : p261EntryIntoForce = ⟨2013, 8, 29⟩ := by decide

/-! ## Portaria 207-A/2013 — LPG / NG vehicles -/

/-- Source: Portaria 207-A/2013 [decreto] art. 2 (vigor 1900-01-01). Entry into force 15 days after publication
(2013-06-25). -/
def p207AEntryIntoForce : Date := (⟨2013, 6, 25⟩ : Date).addDays 15

theorem p207A_eif : p207AEntryIntoForce = ⟨2013, 7, 10⟩ := by decide

/-- Source: Portaria 207-A/2013 [anexo] art. 8 n.º 3-5, 7 (vigor 1900-01-01). The extraordinary inspection of a
converted vehicle passes the formal requirements when held in a category B centre with a safety certificate issued
less than 30 days before the inspection. -/
def lpgInspectionFormallyOk (categoryBCentre : Bool) (certIssued inspection : Date) : Bool :=
  categoryBCentre && decide (certIssued.toDays ≤ inspection.toDays) &&
    decide (inspection.toDays - certIssued.toDays < 30)

/-- Source: Portaria 207-A/2013 [anexo] art. 8 n.º 1 (vigor 1900-01-01). A converted vehicle may circulate only after
approval in the extraordinary inspection. -/
def mayCirculate (converted approvedInInspection : Bool) : Bool := !converted || approvedInInspection

theorem cert_30_days_boundary :
    lpgInspectionFormallyOk true ⟨2024, 1, 1⟩ ⟨2024, 1, 30⟩ = true ∧
    lpgInspectionFormallyOk true ⟨2024, 1, 1⟩ ⟨2024, 1, 31⟩ = false := by decide

/-! ## Portaria 20/2013 — directed fishing bans -/

inductive Stock | anglerfish | rays | beryx | other
  deriving DecidableEq, Repr

/-- Source: Portaria 20/2013 [corpo] art. 1 n.º 1, 3, 4 (vigor 2016-11-19). Quota utilisation (milli-percent) at which
directed fishing is banned: 95 % for anglerfish and rays, 80 % otherwise. -/
def banThreshold : Stock → Rate
  | .anglerfish => 95000
  | .rays => 95000
  | _ => 80000

/-- Source: Portaria 20/2013 [corpo] art. 1 n.º 1, 5 (vigor 2016-11-19). Directed fishing is banned once the threshold
is reached, unless (80 % stocks only) the level was reached after 30 September and a despacho allows continuation. -/
def directedFishingBanned (s : Stock) (utilisation : Rate) (reachedAfter30Sep despachoContinuation : Bool) : Bool :=
  decide (banThreshold s ≤ utilisation) &&
    !(banThreshold s == 80000 && reachedAfter30Sep && despachoContinuation)

/-- Bycatch limit after the ban. -/
inductive BycatchLimit | pctOfLanding (r : Rate) | kg (k : Nat)
  deriving DecidableEq, Repr

/-- Source: Portaria 20/2013 [corpo] art. 1 n.º 1-4 (vigor 2016-11-19). Bycatch allowed per vessel per trip after the
ban: 50 kg for rays, 5 % of the total landed otherwise (for Beryx: only alfonsino, as bycatch). -/
def bycatchLimit : Stock → BycatchLimit
  | .rays => .kg 50
  | _ => .pctOfLanding 5000

/-- Source: Portaria 20/2013 [corpo] art. 1 n.º 2 (vigor 2016-11-19). After a Beryx ban: B. decadactylus still fished
directedly, B. splendens as bycatch only, every other species may not be landed. -/
inductive BeryxLanding | decadactylusDirected | splendensBycatch | forbidden
  deriving DecidableEq, Repr

def beryxRegime (isDecadactylus isSplendens : Bool) : BeryxLanding :=
  if isDecadactylus then .decadactylusDirected else if isSplendens then .splendensBycatch else .forbidden

/-- Source: Portaria 20/2013 [corpo] art. 1 n.º 1, 3 (vigor 2016-11-19). Landing within the percentage bycatch limit
(milli-percent of the total landed by the vessel in the trip, inclusive). -/
def bycatchWithinPct (bycatchKg totalKg : Nat) (r : Rate) : Bool :=
  decide ((bycatchKg : Int) * 100000 ≤ (totalKg : Int) * r)

/-- The September exception never reaches anglerfish or rays. -/
theorem september_exception_not_for_95 (u : Rate) (a d : Bool) (h : 95000 ≤ u) :
    directedFishingBanned .rays u a d = true ∧ directedFishingBanned .anglerfish u a d = true := by
  simp [directedFishingBanned, banThreshold]; omega

/-! ## Portaria 368/2013 — court archives -/

inductive ArchiveTable | t1 | t4 | other
  deriving DecidableEq, Repr

inductive CaseKind | civil | criminal | interrupted | inquiry | otherMP
  deriving DecidableEq, Repr

/-- Source: Portaria 368/2013 [anexo] art. 2 n.º 4 (vigor 1900-01-01). Date a case counts as closed for archiving:
3 months after final judgment (civil), after the non-conviction decision / end of sentence (criminal), after the
archiving order (inquiry); immediately on interruption or once the purpose is fulfilled. -/
def closedForArchive (k : CaseKind) (trigger : Date) : Date :=
  match k with
  | .civil | .criminal | .inquiry => addMonths trigger 3
  | .interrupted | .otherMP => trigger

/-- Source: Portaria 368/2013 [anexo] art. 2 n.º 3 (vigor 1900-01-01). Start of the conservation period: table I from
the archiving order; table IV from the definitive cancellation of the criminal record; other tables from the date
the case counts as closed. -/
def conservationStart (t : ArchiveTable) (archivingOrder recordCancelled closed : Date) : Date :=
  match t with
  | .t1 => archivingOrder
  | .t4 => recordCancelled
  | .other => closed

/-- Source: Portaria 368/2013 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The digital preservation plan is due within
2 years of publication (2013-12-24). -/
def preservationPlanDeadline : Date := addMonths ⟨2013, 12, 24⟩ 24

theorem preservation_plan_deadline : preservationPlanDeadline = ⟨2015, 12, 24⟩ := by decide

end Law.Acts.Varios.P2013
