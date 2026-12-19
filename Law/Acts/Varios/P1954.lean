import Law.Common

/-!
# Varios batch 1954: Portaria 326/2015 (post-evaluation AIA verifiers), Portaria 418/2015 (PDR 2020 DLBC
# operating costs), Portaria 227/2016 («Totosorteio»), Portaria 92-E/2017 (reimbursed incontinence devices),
# Portaria 73/2018 (SCAP attorney certification), Portaria 36/2021 (2021 collector coins)

## Articles formalized
* Portaria 326/2015 [anexo] arts. 2 (cumulative access conditions: degree area, ≥ 40 h training covering ≥ 2 of
  5 areas or equivalent training given, 5 years' experience covering ≥ 2 of 3 areas, ≥ 4 full-day audits in the
  3 years before applying), 3 (activity report due by 31 January each year), 6 (certificate valid 4 years),
  7 (validation for 4 more years: request at least 3 months before expiry; conditions a)-e) incl. ≥ 30 h of
  update training; non-validation bars the activity), 8 (discretionary revocation on grounds a)-d); 4-year bar).
* Portaria 418/2015 [decreto] arts. 3 (DLBC: public authorities or any single interest group ≤ 49 % of the votes;
  ETL members not in the GAL management body), 8 (n.º 1 k document-retention period: 3 years, or a longer period
  fixed elsewhere; n.º 1 m / n.º 2 start-of-execution deadline and extension), 9 (100 % non-repayable grant;
  25 % cap on operating and animation costs; 40 % flat rate on direct staff costs), 12 (45/60/5 working-day
  deadlines; missing documents ground refusal), 13 (30 working days to accept, caducity unless justified),
  14 (500 € petty cash, 20 % advance with a 100 % guarantee, ≤ 5 payment requests a year, 90-day last request
  with IFAP extension, 3-month cut-off in the PDR 2020 closure year, payment means).
* Portaria 227/2016 [anexo] arts. 6 (50 % of receipts to prizes; 1 000 000 € prize per normal draw; special
  draws by plan), 14 (venue and procedure by prize value; payment start; 90-day caducity; incapable winners),
  15 (claim deadlines 12/60 days from the draw; caducity).
* Portaria 92-E/2017 [decreto] arts. 3 (100 % of the PVP; prescription mentioning the portaria; maximum PVP),
  5 (20-day review, 5-day reply, grounds for summary refusal), 6 (10-day objections, 10-day proposal),
  7 (notice 15 to 30 days ahead of a start on the first day of a month), 8 (60-day sell-off; monthly cut-off on
  the 15th, effect on the first of the next month), 10 (PVP ≤ maximum; changes notified ≥ 20 days ahead, on the
  first of a month).
* Portaria 73/2018 [corpo] arts. 9 (attorney certification valid at most 1 year; e-proxy registration),
  14 (48 hours on working days; default distribution to IRN), 16 (40 € fee, 10 € on refusal, free manager
  certification, application valid only once paid, 10 % to AMA).
* Portaria 36/2021 [corpo] art. 2 (face values 2,50 / 5,00 / 10,00 € by alínea of art. 1; finishes).

Nothing triaged.

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Periods "no prazo de N dias a contar de X": X + N
  calendar days on the day count of `Law.Date`. Working days ("dias úteis") take a calendar `isBD` as input;
  `addBD` moves to the N-th working day after the start (searching at most 30 days ahead for each one).
* Months and years are added on the calendar with the day clamped to the target month (`addMonths`).
* Portaria 326/2015 art. 2 c): equivalent training given by the candidate ("formação ministrada pelo candidato,
  desde que devidamente comprovada") substitutes for the b) training; modelled as an alternative.
  Art. 7 n.º 1: "até três meses antes da caducidade" = request on or before expiry − 3 months.
* Portaria 418/2015 art. 14 n.os 7 and 9: both deadlines apply in the closure year; the effective deadline is the
  earlier one. The IFAP extension of n.º 8 lifts only n.º 7.
* Portaria 92-E/2017 art. 8 n.º 4: a communication by the 15th takes effect on the first day of the next month;
  one after the 15th is read as falling into the next monthly cycle (effect a month later). The text does not say
  this expressly.
* Judgement facts ("devidamente justificados", "motivo justificado", "sempre que se justifique", positive
  evaluation, honourability) are `Bool` inputs. Revocation under 326/2015 art. 8 is discretionary ("pode").

## Notes (not findings)
* Portaria 227/2016 art. 14 n.º 3: d) covers prizes ≥ 2 000 € and «inferior a (euro) 5.000», and e) prizes «superior a 5.000»; a prize of exactly 5 000 € has no payment procedure in
  n.º 3 (`n3_procedure_gap_at_5000`). N.º 2 still sends it to the Departamento de Jogos, and n.º 6 d) (online
  channel) uses "igual ou superior", so this is a drafting slip.
* Portaria 227/2016 art. 15 n.º 5: the 12-day deadline applies to prizes «igual ou superior» to 5 000 €, but the
  accumulation exception speaks of prizes «superior» to 5 000 €: a small prize accumulated with one of exactly
  5 000 € keeps 60 days (`accumulation_threshold_mismatch`). Drafting slip with a narrow edge case.
* Portaria 227/2016 art. 6: the fixed 1 000 000 € prize exceeds the 50 % prize pool whenever the draw's receipts
  are below 2 000 000 € (`fixed_prize_exceeds_pool`); the article does not say how a shortfall is covered.
* Portaria 92-E/2017 art. 10 n.º 1 cites «n.º 2 do artigo 3.º» for the maximum PVP; in the DB text the maximum
  PVP is in art. 3 n.º 4 and n.º 2 is about prescription. Wrong pointer, the rule itself is unchanged.
* Portaria 92-E/2017 art. 10 n.º 3 «o abrigo» is a typo for «ao abrigo».
* Portaria 326/2015 art. 8 n.º 1 c) refers to art. 4 n.º 2, which is outside this batch: kept as a `Bool` input.

## Findings
None.

## Left out
Descriptive parts (326/2015 art. 3 n.os 1-2 duties, report models; 418/2015 art. 3 definitions other than the
voting cap and ETL incompatibility; 36/2021 art. 2 n.º 1 coin designs; procedural communication channels).
-/

namespace Law.Acts.Varios.P1954

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, clamping the day to the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Next working day strictly after day-number `n` (search bounded by 30 days). -/
def nextBD (isBD : Date → Bool) (n : Nat) : Nat :=
  go 30 (n + 1)
where
  go : Nat → Nat → Nat
  | 0, m => m
  | f + 1, m => if isBD (Date.ofDays m) then m else go f (m + 1)

theorem nextBD.go_ge (isBD : Date → Bool) : ∀ f m, m ≤ nextBD.go isBD f m
  | 0, m => by simp [nextBD.go]
  | f + 1, m => by
      unfold nextBD.go
      split
      · omega
      · have := nextBD.go_ge isBD f (m + 1); omega

theorem nextBD_gt (isBD : Date → Bool) (n : Nat) : n < nextBD isBD n := by
  have := nextBD.go_ge isBD 30 (n + 1); unfold nextBD; omega

/-- The `k`-th working day after `t`. -/
def addBDNum (isBD : Date → Bool) (n : Nat) : Nat → Nat
  | 0 => n
  | k + 1 => nextBD isBD (addBDNum isBD n k)

def addBD (isBD : Date → Bool) (t : Date) (k : Nat) : Date :=
  Date.ofDays (addBDNum isBD t.toDays k)

theorem addBDNum_mono (isBD : Date → Bool) (n : Nat) (j : Nat) :
    ∀ k, addBDNum isBD n k ≤ addBDNum isBD n (k + j) := by
  induction j with
  | zero => intro k; simp
  | succ j ih =>
      intro k
      have h1 := ih k
      have h2 := nextBD_gt isBD (addBDNum isBD n (k + j))
      show addBDNum isBD n k ≤ nextBD isBD (addBDNum isBD n (k + j))
      omega

/-! ## Portaria 326/2015 — post-evaluation verifiers -/

/-- Candidate profile for the verifier qualification. -/
structure Candidate where
  degreeInListedArea : Bool
  trainingHours : Nat
  /-- how many of the five areas i)-v) of alínea b) the training covers -/
  trainingAreas : Nat
  /-- equivalent training given by the candidate, duly proven (alínea c) -/
  equivalentTrainingGiven : Bool
  experienceYears : Nat
  /-- how many of the three areas i)-iii) of alínea d) the experience covers -/
  experienceAreas : Nat
  /-- full audits (≥ 1 day each) as effective auditor in the 3 years before applying -/
  qualifyingAudits : Nat

/-- Source: Portaria 326/2015 [anexo] art. 2 (vigor 2017-01-18). Cumulative access conditions a)-e). -/
def eligibleVerifier (c : Candidate) : Bool :=
  c.degreeInListedArea
  && ((decide (40 ≤ c.trainingHours) && decide (2 ≤ c.trainingAreas)) || c.equivalentTrainingGiven)
  && decide (5 ≤ c.experienceYears) && decide (2 ≤ c.experienceAreas)
  && decide (4 ≤ c.qualifyingAudits)

/-- Source: Portaria 326/2015 [anexo] art. 3 n.º 3 b) (vigor 1900-01-01). Annual activity report due by 31 January
    of each year. -/
def activityReportDue (year : Nat) : Date := ⟨year, 1, 31⟩

def activityReportOnTime (year : Nat) (submitted : Date) : Bool :=
  decide (submitted ≤ activityReportDue year)

/-- Source: Portaria 326/2015 [anexo] art. 6 n.º 2 (vigor 1900-01-01). The certificate is valid for four years from
    issue. -/
def certificateExpiry (issued : Date) : Date := addYears issued 4

/-- Source: Portaria 326/2015 [anexo] art. 7 n.º 1 (vigor 2017-01-18). Validation request must be filed at least
    three months before the certificate (or validation declaration) lapses. -/
def validationRequestDeadline (expiry : Date) : Date :=
  -- three months back: go back to the month index, clamp the day
  let idx := (expiry.y * 12 + (expiry.m - 1)) - 3
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min expiry.d (Date.daysInMonth y m)⟩

def validationRequestOnTime (expiry filed : Date) : Bool :=
  decide (filed ≤ validationRequestDeadline expiry)

structure ValidationFile where
  requestOnTime : Bool
  positiveWitnessAudits : Bool
  dutiesOfArt3Met : Bool
  /-- update training in the four-year period, hours -/
  updateTrainingHours : Nat
  activityShownLast4Years : Bool
  attendedMeeting : Bool
  /-- `true` when the meeting had exercises and they were passed, or there were none -/
  meetingExercisesPassed : Bool
  /-- mandatory training ordered by APA under n.º 4 has been done (or none was ordered) -/
  mandatoryTrainingDone : Bool

/-- Source: Portaria 326/2015 [anexo] art. 7 n.os 1, 3, 4 (vigor 2017-01-18). Conditions for validating the
    qualification for four more years. -/
def validationGranted (v : ValidationFile) : Bool :=
  v.requestOnTime && v.positiveWitnessAudits && v.dutiesOfArt3Met
  && decide (30 ≤ v.updateTrainingHours) && v.activityShownLast4Years
  && v.attendedMeeting && v.meetingExercisesPassed && v.mandatoryTrainingDone

/-- Source: Portaria 326/2015 [anexo] art. 7 n.os 1, 7 (vigor 2017-01-18). Whether the verifier may act on a date:
    within the current term, or within a validated four-year extension; non-validation bars the activity. -/
def mayActAfterValidation (expiry : Date) (v : ValidationFile) (d : Date) : Bool :=
  decide (d < expiry) || (validationGranted v && decide (d < addYears expiry 4))

theorem nonValidated_barred (expiry : Date) (v : ValidationFile) (d : Date)
    (h : validationGranted v = false) (hd : ¬ d < expiry) :
    mayActAfterValidation expiry v d = false := by
  simp [mayActAfterValidation, h, hd]

/-- Revocation grounds of art. 8 n.º 1 a)-d). -/
structure RevocationGrounds where
  falseStatements : Bool
  unrehabilitatedConvictionOrDiscipline : Bool
  breachOfArt4n2 : Bool
  useOutsidePostEvaluation : Bool

/-- Source: Portaria 326/2015 [anexo] art. 8 n.º 1 (vigor 1900-01-01). APA *may* revoke when any ground holds;
    the decision is discretionary (`apaDecides`). -/
def revoked (g : RevocationGrounds) (apaDecides : Bool) : Bool :=
  (g.falseStatements || g.unrehabilitatedConvictionOrDiscipline || g.breachOfArt4n2
    || g.useOutsidePostEvaluation) && apaDecides

/-- Source: Portaria 326/2015 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Revocation bars the activity for four years
    from the revocation. -/
def barredAfterRevocation (revokedOn d : Date) : Bool :=
  decide (revokedOn ≤ d) && decide (d < addYears revokedOn 4)

/-! ## Portaria 418/2015 — PDR 2020 DLBC operating and animation costs -/

/-- Source: Portaria 418/2015 [decreto] art. 3 b) ii) (vigor 1900-01-01). At decision level neither public
    authorities nor any single interest group holds more than 49 % of the voting rights (shares in milli-percent). -/
def dlbcVotingOk (publicShare : Rate) (groupShares : List Rate) : Bool :=
  decide (publicShare ≤ 49000) && groupShares.all (fun s => decide (s ≤ 49000))

/-- Source: Portaria 418/2015 [decreto] art. 3 d) (vigor 1900-01-01). ETL members may not sit at the same time on
    the GAL management body. -/
def etlCompositionOk (etl managementBody : List Nat) : Bool :=
  etl.all (fun p => !managementBody.contains p)

/-- Source: Portaria 418/2015 [decreto] art. 8 n.º 1 k) (vigor 2018-11-27). Document retention: three years from
    closure, or a longer period fixed by national or State-aid law. -/
def retentionYears (otherLegalPeriod : Nat) : Nat := max 3 otherLegalPeriod

def retentionEnd (closure : Date) (otherLegalPeriod : Nat) : Date :=
  addYears closure (retentionYears otherLegalPeriod)

/-- Source: Portaria 418/2015 [decreto] art. 8 n.º 1 m), n.º 2 (vigor 2018-11-27). Start of physical execution is
    proved by a payment request (an advance does not count) filed within the set deadline, which the gestor may
    extend in exceptional, justified cases. -/
def startOfExecutionProved (deadline : Date) (extendedDeadline : Option Date)
    (firstNonAdvanceRequest : Option Date) : Bool :=
  match firstNonAdvanceRequest with
  | none => false
  | some r => decide (r ≤ (extendedDeadline.getD deadline))

/-- Source: Portaria 418/2015 [decreto] art. 9 n.os 1-2 (vigor 2021-11-25). Non-repayable grant at 100 % of eligible
    expenditure. -/
def supportAmount (eligible : Cents) : Cents := eligible * 100000 / 100000

/-- Source: Portaria 418/2015 [decreto] art. 9 n.º 3 (vigor 2021-11-25). Operating and animation support is capped
    at 25 % of the FEADER-financed public expenditure of the DLBC strategy (compared exactly, ×100000). -/
def operatingWithinCap (operating feaderPublic : Cents) : Bool :=
  decide (operating * 100000 ≤ feaderPublic * 25000)

/-- Source: Portaria 418/2015 [decreto] art. 9 n.º 4 (vigor 2021-11-25). Simplified costs of annex I n.os 2-10:
    flat rate of 40 % of eligible direct staff costs (exact, in 10⁻⁵ cent). -/
def flatRateCosts (directStaff : Cents) : Int := scaled directStaff 40000

theorem supportAmount_full (e : Cents) : supportAmount e = e := by
  unfold supportAmount; simp

/-- Source: Portaria 418/2015 [decreto] art. 12 n.os 3, 5 (vigor 2021-11-25). Opinion within 45 working days and
    decision within 60 working days of the application deadline. -/
def opinionDeadline (isBD : Date → Bool) (applicationDeadline : Date) : Date :=
  addBD isBD applicationDeadline 45

def decisionDeadline (isBD : Date → Bool) (applicationDeadline : Date) : Date :=
  addBD isBD applicationDeadline 60

/-- Source: Portaria 418/2015 [decreto] art. 12 n.º 5 (vigor 2021-11-25). Decision communicated within five
    working days of its issue. -/
def communicationDeadline (isBD : Date → Bool) (issued : Date) : Date := addBD isBD issued 5

/-- Source: Portaria 418/2015 [decreto] art. 12 n.º 2 (vigor 2021-11-25). Failure to deliver requested documents,
    or no answer, is a ground for not approving the application. -/
def refusalGround (documentsRequested delivered : Bool) : Bool := documentsRequested && !delivered

/-- The opinion deadline never falls after the decision deadline, on any working-day calendar. -/
theorem opinion_before_decision (isBD : Date → Bool) (t : Date) :
    addBDNum isBD t.toDays 45 ≤ addBDNum isBD t.toDays 60 :=
  addBDNum_mono isBD t.toDays 15 45

/-- Source: Portaria 418/2015 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Acceptance term within 30 working days,
    otherwise the approval lapses, unless a justified reason not attributable to the beneficiary is accepted. -/
def approvalLapses (isBD : Date → Bool) (notified : Date) (submitted : Option Date)
    (justifiedAccepted : Bool) : Bool :=
  !justifiedAccepted &&
    match submitted with
    | none => true
    | some s => decide (addBD isBD notified 30 < s)

/-- Source: Portaria 418/2015 [decreto] art. 14 n.º 4 (vigor 1900-01-01). Petty-cash fund of at most 500 €. -/
def pettyCashOk (fund : Cents) : Bool := decide (fund ≤ 50000)

/-- Source: Portaria 418/2015 [decreto] art. 14 n.º 5 (vigor 1900-01-01). Advance of at most 20 % of the approved
    public expenditure; guarantee of 100 % of the advance. -/
def advanceOk (advance approvedPublic : Cents) : Bool :=
  decide (0 ≤ advance) && decide (advance * 100000 ≤ approvedPublic * 20000)

def advanceGuarantee (advance : Cents) : Cents := advance

/-- Source: Portaria 418/2015 [decreto] art. 14 n.º 6 (vigor 1900-01-01). At most five payment requests per year per
    approved application, the advance request not counted. -/
def requestsPerYearOk (nonAdvanceRequests : Nat) : Bool := decide (nonAdvanceRequests ≤ 5)

/-- Source: Portaria 418/2015 [decreto] art. 14 n.os 7-9 (vigor 1900-01-01). Last payment request: within 90 days of
    completion (IFAP may extend), and in the PDR 2020 closure year no later than three months before closure;
    the earlier deadline governs. -/
def lastRequestDeadline (completion : Date) (ifapExtension : Option Date) (closure : Option Date) : Date :=
  let base := ifapExtension.getD (completion.addDays 90)
  match closure with
  | none => base
  | some c =>
      let cut := validationRequestDeadline c  -- three months before `c`
      if cut < base then cut else base

def lastRequestAdmissible (completion : Date) (ifapExtension closure : Option Date) (filed : Date) : Bool :=
  decide (filed ≤ lastRequestDeadline completion ifapExtension closure)

/-- Means of payment accepted under n.º 3. -/
inductive PayMeans | transfer | directDebit | cheque | cash
  deriving DecidableEq

/-- Source: Portaria 418/2015 [decreto] art. 14 n.os 3, 10 (vigor 1900-01-01). Only transfer, direct debit or cheque
    backed by a bank statement, except operating costs classified as other direct costs. -/
def expenseAccepted (m : PayMeans) (bankStatement otherDirectCost : Bool) : Bool :=
  otherDirectCost || (m != .cash && bankStatement)

/-- In the closure year, the three-month cut-off can bind before the 90-day period: example with completion on
    2023-09-01 and closure on 2023-12-31. -/
theorem closure_cutoff_binds :
    lastRequestDeadline ⟨2023, 9, 1⟩ none (some ⟨2023, 12, 31⟩) = ⟨2023, 9, 30⟩ := by decide

/-! ## Portaria 227/2016 — «Totosorteio» -/

/-- Source: Portaria 227/2016 [anexo] art. 6 n.º 1 (vigor 2025-07-26). 50 % of each draw's receipts (admitted bets
    plus non-refundable cancelled bets) go to prizes (exact, ×100000). -/
def prizePoolScaled (admitted cancelledNoRefund : Cents) : Int :=
  scaled (admitted + cancelledNoRefund) 50000

/-- Source: Portaria 227/2016 [anexo] art. 6 n.os 2-3 (vigor 2025-07-26). One prize of 1 000 000 € per normal draw;
    special draws follow their published plan. -/
def drawPrizes (special : Bool) (plan : List Cents) : List Cents :=
  if special then plan else [100000000]

theorem fixed_prize_exceeds_pool (a c : Cents) (h : a + c < 200000000) (h0 : 0 ≤ a + c) :
    prizePoolScaled a c < 100000000 * 100000 := by
  unfold prizePoolScaled scaled; unfold Cents at *; omega

/-- Paper-ticket payment procedures of art. 14 n.º 3. -/
inductive Procedure | cashAtTerminal | bankTransfer | transferAfterIdAnyMediator | transferAfterIdDepartment
  deriving DecidableEq, Repr

/-- Source: Portaria 227/2016 [anexo] art. 14 n.os 1-2 (vigor 2017-07-28). Prizes below 5 000 € at any mediator or
    the Departamento de Jogos; 5 000 € or more only at the Departamento (`true` = Departamento only). -/
def departmentOnly (prize : Cents) : Bool := decide (500000 ≤ prize)

/-- Source: Portaria 227/2016 [anexo] art. 14 n.º 3 b)-e) (vigor 2017-07-28). Procedure by prize value, as written;
    `none` where no alínea applies. -/
def paperProcedure (prize : Cents) : Option Procedure :=
  if prize ≤ 15000 then some .cashAtTerminal
  else if prize < 200000 then some .bankTransfer
  else if prize < 500000 then some .transferAfterIdAnyMediator
  else if 500000 < prize then some .transferAfterIdDepartment
  else none

theorem n3_procedure_gap_at_5000 : paperProcedure 500000 = none ∧ departmentOnly 500000 = true := by decide

theorem n3_gap_only_at_5000 (p : Cents) (h : p ≠ 500000) : (paperProcedure p).isSome := by
  unfold Cents at *
  unfold paperProcedure
  by_cases h1 : p ≤ 15000
  · simp [h1]
  by_cases h2 : p < 200000
  · simp [h1, h2]
  by_cases h3 : p < 500000
  · simp [h1, h2, h3]
  have h4 : 500000 < p := by omega
  simp [h1, h2, h3, h4]

/-- Online-channel procedures of art. 14 n.º 6. -/
inductive OnlineProcedure | playerCard | transferToLinkedAccount | transferAfterEForm | transferAfterInPersonId
  deriving DecidableEq

/-- Source: Portaria 227/2016 [anexo] art. 14 n.º 6 (vigor 2017-07-28). Online prizes: card credit up to 150 €,
    transfer below 2 000 €, transfer after e-form and identification below 5 000 €, in-person identification from
    5 000 €. -/
def onlineProcedure (prize : Cents) : OnlineProcedure :=
  if prize ≤ 15000 then .playerCard
  else if prize < 200000 then .transferToLinkedAccount
  else if prize < 500000 then .transferAfterEForm
  else .transferAfterInPersonId

/-- Source: Portaria 227/2016 [anexo] art. 14 n.os 4-5, 8 (vigor 2017-07-28). Payment of a terminal-registered
    prize starts, in days after the draw: below 5 000 € the next day; from 5 000 € after the claims period
    (art. 15 n.º 5: 12 days), i.e. day 13. -/
def paymentStartOffset (prize : Cents) : Nat := if prize < 500000 then 1 else 13

/-- Source: Portaria 227/2016 [anexo] art. 14 n.º 8 (vigor 2017-07-28). The right to the prize lapses 90 days after
    the draw. -/
def caducityDays : Nat := 90

def paymentWindow (draw : Date) (prize : Cents) : Date × Date :=
  (draw.addDays (paymentStartOffset prize), draw.addDays caducityDays)

/-- Source: Portaria 227/2016 [anexo] art. 14 n.º 7 (vigor 2017-07-28). Prizes of incapable persons are paid only to
    their legal representatives. -/
def mayReceive (winnerIncapable isLegalRepresentative isWinner : Bool) : Bool :=
  if winnerIncapable then isLegalRepresentative else isWinner

/-- Source: Portaria 227/2016 [anexo] art. 15 n.os 5-6 (vigor 1900-01-01). Claim deadline in days from the draw:
    12 days for prizes of 5 000 € or more, or when accumulated with a prize above 5 000 €; 60 days otherwise.
    The deadline is one of caducity. -/
def claimDays (prize : Cents) (accumulatedWithAbove5000 : Bool) : Nat :=
  if 500000 ≤ prize || accumulatedWithAbove5000 then 12 else 60

def claimAdmissible (draw received : Date) (prize : Cents) (acc : Bool) : Bool :=
  decide (received.toDays ≤ draw.toDays + claimDays prize acc)

/-- A small prize accumulated with one of exactly 5 000 € keeps 60 days, while the 5 000 € prize itself has 12. -/
theorem accumulation_threshold_mismatch :
    claimDays 10000 (decide ((500000 : Int) > 500000)) = 60 ∧ claimDays 500000 false = 12 := by decide

/-- Every prize, including those held until the claims period ends, can be paid before the right lapses, and every
    claim deadline of art. 15 ends before the caducity of art. 14 n.º 8. -/
theorem payment_starts_before_caducity (prize : Cents) (acc : Bool) :
    paymentStartOffset prize < caducityDays ∧ claimDays prize acc < caducityDays := by
  unfold paymentStartOffset caducityDays claimDays
  constructor <;> split <;> decide


/-! ## Portaria 92-E/2017 — reimbursed devices for incontinence and retention -/

/-- Source: Portaria 92-E/2017 [decreto] art. 3 n.os 1-2 (vigor 2025-03-01). The State pays 100 % of the PVP set for
    reimbursement, only on a prescription that expressly mentions the portaria. -/
def stateContribution (pvp : Cents) (prescriptionMentionsPortaria : Bool) : Cents :=
  if prescriptionMentionsPortaria then pvp * 100000 / 100000 else 0

/-- Source: Portaria 92-E/2017 [decreto] art. 3 n.º 3 (vigor 2025-03-01). Inclusion presupposes market-placement
    compliance and the technical characteristics fixed by despacho. -/
def inclusionPossible (marketCompliant technicalSpecsMet : Bool) : Bool :=
  marketCompliant && technicalSpecsMet

/-- Source: Portaria 92-E/2017 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The proposed PVP may not exceed the
    maximum PVP of the device's group (art. 3 n.º 4 regime, when one is set). -/
def pvpAdmissible (pvp : Cents) (maxPvp : Option Cents) : Bool :=
  match maxPvp with
  | none => true
  | some m => decide (pvp ≤ m)

/-- Source: Portaria 92-E/2017 [decreto] art. 5 n.os 2-3 (vigor 2025-03-01). INFARMED reviews within 20 days; the
    applicant answers within 5 days of notification. -/
def infarmedReviewDeadline (filed : Date) : Date := filed.addDays 20
def applicantReplyDeadline (notified : Date) : Date := notified.addDays 5

/-- Source: Portaria 92-E/2017 [decreto] art. 5 n.º 4 (vigor 2025-03-01). Summary refusal: no reply within the
    5 days, application not corrected after notice, or INFARMED models not used. -/
def summaryRefusal (notified : Date) (reply : Option Date) (correctedAfterNotice usedModels : Bool) : Bool :=
  (match reply with
   | none => true
   | some r => decide (applicantReplyDeadline notified < r))
  || !correctedAfterNotice || !usedModels

/-- Source: Portaria 92-E/2017 [decreto] art. 6 n.os 2-3 (vigor 2025-03-01). Objections within 10 days of receiving
    the favourable opinion; INFARMED proposes inclusion within 10 days of validation. -/
def objectionsDeadline (opinionReceived : Date) : Date := opinionReceived.addDays 10
def proposalDeadline (validated : Date) : Date := validated.addDays 10

/-- Source: Portaria 92-E/2017 [decreto] art. 7 n.º 1 (vigor 2025-03-01). Start, suspension or cessation of
    marketing is notified no less than 15 and no more than 30 days before the effective date, which must be the
    first day of a month. -/
def marketingNoticeOk (notice effective : Date) : Bool :=
  decide (effective.d = 1)
  && decide (notice.toDays + 15 ≤ effective.toDays) && decide (effective.toDays ≤ notice.toDays + 30)

/-- Source: Portaria 92-E/2017 [decreto] art. 8 n.º 3 (vigor 2025-03-01). Devices already on the market have a
    60-day sell-off period. -/
def sellOffEnd (start : Date) : Date := start.addDays 60

/-- First day of the month after `t`. -/
def firstOfNextMonth (t : Date) : Date := if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: Portaria 92-E/2017 [decreto] art. 8 n.º 4 (vigor 2025-03-01). Inclusion in or removal from the files
    happens monthly up to the 15th, with effect from the first day of the next month; a communication after the
    15th is read as joining the next monthly cycle. -/
def listingEffective (communicated : Date) : Date :=
  if communicated.d ≤ 15 then firstOfNextMonth communicated
  else firstOfNextMonth (firstOfNextMonth communicated)

/-- Source: Portaria 92-E/2017 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Price changes are notified at least 20
    days before taking effect, on the first day of a month. -/
def priceChangeOk (notice effective : Date) : Bool :=
  decide (effective.d = 1) && decide (notice.toDays + 20 ≤ effective.toDays)

theorem listing_effective_first (t : Date) : (listingEffective t).d = 1 := by
  unfold listingEffective firstOfNextMonth
  split <;> split <;> (try split) <;> rfl

/-! ## Portaria 73/2018 — SCAP attorney certification -/

/-- Source: Portaria 73/2018 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Certification of the capacity and powers of
    attorney is valid for at most one year. -/
def attorneyCertValidOk (issued expires : Date) : Bool := decide (expires ≤ addYears issued 1)

/-- Source: Portaria 73/2018 [corpo] art. 9 n.os 2-4 (vigor 1900-01-01). Adhesion through an electronic proxy needs
    the proxy registered on the official site and the proxy code presented by the attorney. -/
def proxyAdhesionOk (proxyRegistered codePresented : Bool) : Bool := proxyRegistered && codePresented

/-- Who handles a certification request. -/
inductive Handler | chosenProfessional | irn
  deriving DecidableEq

/-- Source: Portaria 73/2018 [corpo] art. 14 n.os 2-3 (vigor 2025-01-07). The citizen may choose a lawyer,
    solicitor or notary or IRN; with no choice the case goes to IRN. -/
def handler (chosenProfessional : Option Nat) : Handler :=
  match chosenProfessional with
  | some _ => .chosenProfessional
  | none => .irn

/-- Source: Portaria 73/2018 [corpo] art. 14 n.º 1 (vigor 2025-01-07). The service is provided on working days
    within 48 hours, counted here in working-day hours (`elapsedWorkingHours`). -/
def serviceOnTime (elapsedWorkingHours : Nat) : Bool := decide (elapsedWorkingHours ≤ 48)

/-- Outcome of a certification request. -/
inductive CertKind | attorneyGranted | attorneyRefused | manager
  deriving DecidableEq

/-- Source: Portaria 73/2018 [corpo] art. 16 n.os 1, 2, 4 (vigor 2025-01-07). Fees: 40 € for attorney certification,
    10 € on refusal, free for administrator/manager/director certification. -/
def certFee : CertKind → Cents
  | .attorneyGranted => 4000
  | .attorneyRefused => 1000
  | .manager => 0

/-- Source: Portaria 73/2018 [corpo] art. 16 n.º 6 (vigor 2025-01-07). The application counts as validly filed only
    once the electronic receipt is issued and the fee is paid in full. -/
def applicationValid (receiptIssued : Bool) (paid due : Cents) : Bool := receiptIssued && decide (due ≤ paid)

/-- Source: Portaria 73/2018 [corpo] art. 16 n.os 7-8 (vigor 2025-01-07). IRN transfers 10 % of the amounts collected
    to AMA (exact, in 10⁻⁵ cent). -/
def amaShare (collected : Cents) : Int := scaled collected 10000

theorem ama_share_of_fee : amaShare (certFee .attorneyGranted) = 400 * 100000 := by decide

/-! ## Portaria 36/2021 — 2021 collector coins -/

/-- Coins of art. 1 by alínea. -/
inductive Coin | a | b | c | d | e | f
  deriving DecidableEq, Repr

/-- Source: Portaria 36/2021 [corpo] art. 2 n.os 2-4 (vigor 1900-01-01). Face value: 2,50 € for a), 5,00 € for b) to
    e), 10,00 € for f). -/
def faceValue : Coin → Cents
  | .a => 250
  | .b | .c | .d | .e => 500
  | .f => 1000

/-- Source: Portaria 36/2021 [corpo] art. 2 n.º 5 (vigor 1900-01-01). Coins b) to e) are minted in normal and proof
    finish. -/
def hasProofVersion : Coin → Bool
  | .b | .c | .d | .e => true
  | _ => false

end Law.Acts.Varios.P1954
