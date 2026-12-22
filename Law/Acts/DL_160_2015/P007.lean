import Law.Common

/-!
# DL 160/2015 (regime jurídico da atividade prestamista) — batch 007: decreto arts. 4, 5, 6, 8, 11, 15, 17, 19,
20, 21, 24, 26, 27, 28, 29, 30, 31, 34, 36, 40, 42

## Articles formalized
* art. 4: completeness of the authorization request (elements a)–f), h); g) revoked), DGAE's 5-day check, the
  10-day correction period on pain of liminary rejection, non-application to credit institutions.
* art. 5: 5-day decision, 30 days from receipt to prove the mandatory insurance (no start of activity without it),
  5-day issue of the title, 30-day duty to communicate changes, new title for changes of alínea c).
* art. 6: the idoneidade test (circumstances a)–e), the five-year insolvency window, crimes i)–ix) punishable with
  at least six months, extension to administrators of a legal person, irrelevance after cancellation of the criminal
  record entry, caducity of the title back-dated to the circumstance).
* art. 8: contents of the prior communication for a new establishment; closure communicated within 60 days.
* art. 11: the mandatory insurance amount (100 000 € in the first year; average of the previous year's valuations
  when above 100 000 €).
* art. 15: voluntary cessation (publicity duties, liquidation auction not before 30 days, also on caducity,
  communication to DGAE within 60 days).
* art. 17: written form, two copies, mandatory content, ban on contracts with incapable persons.
* art. 19: valuation fee capped at 1 % of the loan, forbidden without prior information or the art. 13 b) posting.
* art. 20: interest cap of 85 % of the Banco de Portugal maximum credit-card TAEG for Q1 (a parameter); 30/360 for
  the initial term and actual/360 for renewals.
* art. 21: one-month term renewable up to two years, automatic renewal on payment of interest, no fees on renewal.
* art. 24: amortization at any time; partial amortization only at renewal and at least 10 % of the capital owed.
* art. 26: redemption price; optional contractual 5-business-day notice, not for the art. 29 n.º 2 redemption.
* art. 27: sale after more than three months of default; 10-day publicity and borrower notice; 20-day ASAE notice;
  avoiding the sale by redemption or payment of interest; 5 % on interest paid in the sale phase.
* art. 28: two-hour exam, base bid not below valuation, adjudication, relegation to a new auction, ASAE suspension.
* art. 29: 11 % sale commission; redemption until adjudication; sale phase = the five business days before the
  announced auction date.
* art. 30: remainder after capital, interest and sale fee, paid within six months; 8-day notice after the summary map;
  unclaimed remainders 60 % State / 40 % lender.
* art. 31: summary map within 30 days, ASAE copy within 10 days after that, State share delivered after six months,
  five-year records.
* art. 34: accessory sanctions up to two years, 30-day posting of the decision extract.
* art. 36: fines split 60 % State / 30 % ASAE / 10 % DGAE.
* art. 40 n.º 1, 2: validity of DL 365/99 licences; 180 days from entry into force of the new RJOC (a parameter).
* art. 42: entry into force 60 days after publication (2015-08-11, the date in the DB header).

## Modelling choices and readings
* Periods in "dias" are calendar days (`Date.addDays`); "meses"/"anos" are calendar months with day clamping
  (`addMonths`). The CPA may count the DGAE's administrative deadlines (arts. 4, 5) differently; the model takes the
  statute's day counts on calendar days. "Dias úteis" are Monday to Friday minus a `holiday` input.
* "Por período superior a três meses" (arts. 17 n.º 3 h), 27 n.º 1): the sale date is strictly after default + 3 months.
* Money is `Cents`; rates are `Rate` (milli-percent). Amounts involving a percentage are kept exact in units of
  10⁻⁵ cent (`× 100000`), as the statute does not round.
* art. 20 n.º 3: interest = capital × annual nominal rate × days / 360, with 30 days for the initial one-month term
  (30/360) and the actual number of days for a renewal (actual/360). `art20_renewal_31_days_costs_more`.
* art. 21 n.º 1: "Salvo disposição contratual em contrário" is read as covering both the one-month term and the
  two-year ceiling (`contractOverrides`); the default is at most 24 one-month periods (23 renewals).
* art. 29 n.º 3: the sale phase is read as the span from the fifth business day before the announced auction date
  up to the day before it (weekends inside the span included). Before the auction there is no bid, so the
  "valor da licitação" of n.º 2 is an input (`bid`).
* art. 6 n.º 2 a): the "salvo ... plano especial de recuperação" exception is read as covering every limb of a).
* art. 11 n.º 3 sets the amount only when the average exceeds 100 000 €, and n.º 2's minimum is limited to the first
  year; two readings (`insuranceLiteral`, `insuranceFloor`), see Findings.
* art. 28 n.º 9: ASAE suspends for breach of art. 28 or of art. 27 n.º 2 and 7 only; a breach of the borrower notice
  of art. 27 n.º 3 is not a suspension ground (`art28_no_suspension_for_borrower_notice`). Noted, not a finding: n.º 3
  remains binding and is sanctioned elsewhere in the act.
* art. 28 n.º 8: after two consecutive auctions without bids the obligation to relegate ends; what happens next is
  not stated (left out).
* art. 30 n.º 2 + art. 31 n.º 1: the borrower can lawfully be told of the sale as late as 38 days after the sale was
  concluded (`art30_notice_latest`), within the six-month payment period.
* art. 5 n.º 2: no consequence is stated for missing the 30-day insurance proof other than not starting activity.

## Findings
* Art. 29 n.ºs 2 and 3 (depends on the reading): n.º 2 lets the borrower redeem «Até ao momento da
  adjudicação», with a commission of 11 % «cobrável apenas nas situações de resgate na fase de
  venda», and n.º 3 defines that phase as the «cinco dias úteis imediatamente anteriores à data
  anunciada para a realização do leilão». If «anteriores à data» excludes the day of the auction,
  redeeming on that day before adjudication costs no commission, while redeeming the day before
  costs 11 % of the bid value (`auction_day_no_commission_if_day_excluded`); the same holds for the
  5 % of art. 27 n.º 6. If the phase runs until the auction itself, whose announcement gives
  «Local, dia e hora» (art. 27 n.º 2 a)), the difference disappears. N.º 2 supports this reading:
  the commission «incide sobre o valor da licitação», and there are bids only at the auction.
* Art. 11 n.ºs 2 and 3 (depends on the reading): after the first year the amount of the insurance
  is the average of the valuations «quando essa média for superior a (euro) 100 000,00». To the
  letter, no amount and no minimum is fixed when the average is 100 000 € or less
  (`art11_literal_gap`), since n.º 2 sets its minimum «Durante o primeiro ano de atividade». In the
  other reading the minimum of n.º 2 stays until the average exceeds that same value
  (`insuranceFloor`), and there is no gap; the insurance is still mandatory every year (n.º 1).

## Left out
* Art. 4 n.º 1 contents as data (an input per element); art. 6 n.º 5 (duty to give reasons); art.
  15 n.º 1 publicity channels (Bool inputs); art. 17 n.º 4 optional fields; art. 27 n.ºs 8, 9 and
  art. 28 n.º 2 (references to the RJOC and ASAE listing duties); art. 31 n.º 1 list of the map
  contents; art. 40 n.ºs 3, 4 (paper forms until the IT systems work).
-/

namespace Law.Acts.DL_160_2015.P007

open Law

/-- Add `k` calendar months, clamping the day to the month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `d` is on or before `start + k` days. -/
def within (start d : Date) (k : Nat) : Bool := decide (d ≤ start.addDays k)

/-- A business day: Monday to Friday and not a holiday (holidays are an input). -/
def isBusinessDay (holiday : Date → Bool) (t : Date) : Bool := decide (t.weekday < 5) && !holiday t

/-- Day number reached by stepping back `k` business days from day number `n` (bounded by `fuel` steps). -/
def backBusiness (holiday : Date → Bool) : Nat → Nat → Nat → Nat
  | 0, n, _ => n
  | _, n, 0 => n
  | fuel + 1, n, k + 1 =>
    let p := n - 1
    if isBusinessDay holiday (Date.ofDays p) then backBusiness holiday fuel p k
    else backBusiness holiday fuel p (k + 1)

/-! ## Arts. 4, 5 and 42 — authorization procedure -/

/-- Publication date (Diário da República n.º 155/2015, Série I de 2015-08-11, DB header). -/
def publication : Date := ⟨2015, 8, 11⟩

/-- Source: DL 160/2015 [decreto] art. 42 (vigor 1900-01-01). Entry into force 60 days after publication. -/
def entryIntoForce : Date := publication.addDays 60

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 10, 10⟩ := by decide +kernel

/-- The elements of the authorization form, art. 4 n.º 1 (alínea g) is revoked). -/
structure RequestForm where
  identification : Bool   -- a) name/firm and NIF
  seatAddress : Bool      -- b)
  registryCode : Bool     -- c) permanent certificate / start-of-activity declaration
  criminalRecords : Bool  -- d) of the applicant or of every administrator/director/manager
  cae64923 : Bool         -- e) CAE 64923
  establishments : Bool   -- f)
  honourDeclaration : Bool -- h) no ground of inidoneidade
  deriving DecidableEq, Repr

/-- Source: DL 160/2015 [decreto] art. 4 n.º 1 e 3 (vigor 2017-11-01). The request is complete when every element a)–f), h) is present; the article does not apply to credit institutions. -/
def requestComplete (creditInstitution : Bool) (f : RequestForm) : Bool :=
  creditInstitution ||
    (f.identification && f.seatAddress && f.registryCode && f.criminalRecords && f.cae64923 &&
      f.establishments && f.honourDeclaration)

/-- Outcome of DGAE's conformity check. -/
inductive CheckOutcome | proceeds | liminaryRejection | pending
  deriving DecidableEq, Repr

/-- Source: DL 160/2015 [decreto] art. 4 n.º 2 (vigor 2017-11-01). DGAE checks within 5 days of submission; an incomplete request gets an invitation to correct, and the applicant has at most 10 days to complete it, failing which it is liminarily rejected. -/
def conformityCheckDeadline (submitted : Date) : Date := submitted.addDays 5

/-- Source: DL 160/2015 [decreto] art. 4 n.º 2 (vigor 2017-11-01). Outcome on `asOf` of a request that was incomplete at submission and got an invitation on `invited`. -/
def correctionOutcome (invited asOf : Date) (correctedOn : Option Date) : CheckOutcome :=
  match correctedOn with
  | some c => if within invited c 10 then .proceeds else .liminaryRejection
  | none => if within invited asOf 10 then .pending else .liminaryRejection

/-- Source: DL 160/2015 [decreto] art. 5 n.º 1 (vigor 1900-01-01). DGAE communicates the decision within 5 days after verifying correct instruction. -/
def decisionDeadline (verified : Date) : Date := verified.addDays 5

/-- Source: DL 160/2015 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Proof of the mandatory insurance is due within 30 days of receipt of the favourable decision; activity may start only once the proof is given (and the title issued). -/
def insuranceProofDeadline (decisionReceived : Date) : Date := decisionReceived.addDays 30

/-- Source: DL 160/2015 [decreto] art. 5 n.º 2 e 3 (vigor 1900-01-01). Activity may start on `d` only if insurance proof has been delivered and the title is available. -/
def mayStartActivity (d : Date) (insuranceProof titleIssued : Option Date) : Bool :=
  match insuranceProof, titleIssued with
  | some p, some t => decide (p ≤ d) && decide (t ≤ d)
  | _, _ => false

/-- Source: DL 160/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). The title is made available within 5 days of receiving the insurance proof. -/
def titleDeadline (proofReceived : Date) : Date := proofReceived.addDays 5

/-- Changes that must be communicated, art. 5 n.º 4. -/
inductive Change | insurance | managers | nameFormSeat
  deriving DecidableEq, Repr

/-- Source: DL 160/2015 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Every listed change is communicated within 30 days of its occurrence (a change of managers with proof of their idoneidade). -/
def changeCommunicatedInTime (occurred communicated : Date) : Bool :=
  decide (occurred ≤ communicated) && within occurred communicated 30

/-- Source: DL 160/2015 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Only alínea c) changes (name, legal form, seat) give rise to a new title listing all establishments. -/
def newTitleIssued : Change → Bool
  | .nameFormSeat => true
  | _ => false

/-! ## Art. 6 — idoneidade -/

/-- A conviction relevant under art. 6 n.º 2 b). -/
structure Conviction where
  listedCrime : Bool          -- one of i)–ix)
  maxPenaltyMonths : Nat      -- maximum prison penalty for the crime
  final : Bool                -- trânsito em julgado
  cancelledOn : Option Date   -- definitive cancellation of the criminal record entry
  deriving Repr

/-- The facts about one natural or legal person relevant to art. 6 n.º 2. -/
structure Facts where
  insolvencyDeclared : Option Date
  inLiquidationOrAnalogous : Bool
  insolvencyProceedingPending : Bool
  specialRecoveryPlan : Bool
  convictions : List Conviction
  unfairCompetitionConviction : Bool    -- final
  creditInstitutionRulesConviction : Bool -- final
  commerceBanned : Bool
  deriving Repr

/-- Source: DL 160/2015 [decreto] art. 6 n.º 2 b) e n.º 4 (vigor 1900-01-01). A final conviction for a listed crime punishable with at least six months, not yet cancelled in the criminal record on `asOf`. -/
def Conviction.relevant (asOf : Date) (c : Conviction) : Bool :=
  c.listedCrime && c.final && decide (6 ≤ c.maxPenaltyMonths) &&
    match c.cancelledOn with
    | some d => decide (asOf < d)
    | none => true

/-- Source: DL 160/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Some circumstance of inidoneidade a)–e) holds for this person on `asOf` (insolvency counts if declared in the last five years; the special recovery plan excepts the whole of a)). -/
def Facts.unfit (asOf : Date) (f : Facts) : Bool :=
  let insolvent := match f.insolvencyDeclared with
    | some d => decide (d ≤ asOf) && decide (asOf ≤ addMonths d 60)
    | none => false
  let a := (insolvent || f.inLiquidationOrAnalogous || f.insolvencyProceedingPending) && !f.specialRecoveryPlan
  a || f.convictions.any (·.relevant asOf) || f.unfairCompetitionConviction ||
    f.creditInstitutionRulesConviction || f.commerceBanned

/-- Source: DL 160/2015 [decreto] art. 6 n.º 1, 2 e 3 (vigor 1900-01-01). The applicant is idóneo (may exercise the activity) iff no circumstance holds for it nor, for a legal person, for any of its administrators, directors or managers. -/
def idoneous (asOf : Date) (applicant : Facts) (managers : List Facts) : Bool :=
  !applicant.unfit asOf && managers.all (fun m => !m.unfit asOf)

/-- Source: DL 160/2015 [decreto] art. 6 n.º 6 (vigor 1900-01-01). Supervening loss of idoneidade makes the title lapse as from the date of the circumstance, so the title is valid on `d` only before it. -/
def titleValidOn (d : Date) (unfitSince : Option Date) : Bool :=
  match unfitSince with
  | some u => decide (d < u)
  | none => true

/-- A conviction stops counting the day its record entry is cancelled. -/
theorem art6_cancellation (c : Conviction) (d : Date) (h : c.cancelledOn = some d) :
    c.relevant d = false := by
  simp only [Conviction.relevant, h]
  have : ¬ d < d := Nat.lt_irrefl d.key
  simp [this]

/-! ## Art. 8 — new establishments -/

/-- Source: DL 160/2015 [decreto] art. 8 n.º 1 e 2 (vigor 2017-11-01). A new establishment opens on regular submission of a prior communication containing art. 4 n.º 1 a) and f) and proof of the updated insured capital. -/
def newEstablishmentCommunicationRegular (authorized identification establishments insuranceUpdated : Bool) : Bool :=
  authorized && identification && establishments && insuranceUpdated

/-- Source: DL 160/2015 [decreto] art. 8 n.º 3 (vigor 2017-11-01). Closure of an establishment is communicated within 60 days of its occurrence. -/
def closureCommunicatedInTime (closed communicated : Date) : Bool :=
  decide (closed ≤ communicated) && within closed communicated 60

/-! ## Art. 11 — mandatory insurance -/

/-- 100 000 € in cents. -/
def insuranceMin : Cents := 10000000

/-- Source: DL 160/2015 [decreto] art. 11 n.º 2 e 3 (vigor 1900-01-01). Literal reading: in the first year the minimum is 100 000 €; later, the amount is the previous calendar year's average valuation when above 100 000 €, and nothing is fixed otherwise (`none`). -/
def insuranceLiteral (firstYear : Bool) (avgPrevYear : Cents) : Option Cents :=
  if firstYear then some insuranceMin
  else if avgPrevYear > insuranceMin then some avgPrevYear else none

/-- Source: DL 160/2015 [decreto] art. 11 n.º 2 e 3 (vigor 1900-01-01). Floor reading: the 100 000 € minimum carries over, so the amount is the larger of 100 000 € and the previous year's average. -/
def insuranceFloor (firstYear : Bool) (avgPrevYear : Cents) : Cents :=
  if firstYear then insuranceMin else max insuranceMin avgPrevYear

/-- Source: DL 160/2015 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The renewal of the insurance is proved to DGAE every year. -/
def insuranceRenewalProved (yearsOfActivity proofsGiven : Nat) : Bool := decide (yearsOfActivity ≤ proofsGiven)

/-- **Finding, depends on the reading.** After the first year, with an average of valuations at or
below 100 000 €, the literal reading fixes no amount; the floor reading keeps 100 000 €. -/
theorem art11_literal_gap (avg : Cents) (h : avg ≤ insuranceMin) :
    insuranceLiteral false avg = none ∧ insuranceFloor false avg = insuranceMin := by
  unfold insuranceMin at *
  refine ⟨?_, ?_⟩
  · simp only [insuranceLiteral, insuranceMin, Bool.false_eq_true, if_false]
    rw [if_neg (by unfold Cents at *; omega)]
  · simp only [insuranceFloor, insuranceMin, Bool.false_eq_true, if_false]
    unfold Cents at *; omega

/-- The two readings agree whenever the literal text fixes an amount. -/
theorem art11_readings_agree (fy : Bool) (avg x : Cents) (h : insuranceLiteral fy avg = some x) :
    insuranceFloor fy avg = x := by
  cases fy
  · simp only [insuranceLiteral, insuranceFloor, insuranceMin, Bool.false_eq_true, if_false] at *
    split at h
    · cases h; unfold Cents at *; omega
    · cases h
  · simp only [insuranceLiteral, insuranceFloor, if_true] at *
    cases h; rfl

/-! ## Art. 15 — cessation -/

/-- Source: DL 160/2015 [decreto] art. 15 n.º 1, 2 e 3 (vigor 1900-01-01). On voluntary cessation (or caducity of the title) the liquidation auction may be held on `auction` only once the newspaper notice (and website notice, if any), the door notice and the written notice to every borrower have all been given, at least 30 days before. -/
def liquidationAuctionAllowed (auction : Date) (newspaper door borrowers : Option Date) (website : Option Date)
    (hasWebsite : Bool) : Bool :=
  let ok (o : Option Date) := match o with
    | some p => decide (p.addDays 30 ≤ auction)
    | none => false
  ok newspaper && ok door && ok borrowers && (!hasWebsite || ok website)

/-- Source: DL 160/2015 [decreto] art. 15 n.º 4 (vigor 1900-01-01). Cessation is communicated to DGAE within 60 days of its occurrence. -/
def cessationCommunicatedInTime (ceased communicated : Date) : Bool :=
  decide (ceased ≤ communicated) && within ceased communicated 60

/-! ## Art. 17 — the contract -/

/-- Source: DL 160/2015 [decreto] art. 17 n.º 1, 2, 3 e 5 (vigor 1900-01-01). A pledge loan contract is valid in form when written, in two copies, signed by both parties, identifying the parties and the pledged things, containing all eleven items of n.º 3 a)–k), and not made with a person incapable under the Civil Code. -/
def contractFormValid (written twoCopies signedByBoth partiesAndThings : Bool) (items : Fin 11 → Bool)
    (borrowerIncapable : Bool) : Bool :=
  written && twoCopies && signedByBoth && partiesAndThings && (List.finRange 11).all items && !borrowerIncapable

/-! ## Art. 19 — valuation fee -/

/-- Source: DL 160/2015 [decreto] art. 19 n.º 1, 2 e 3 (vigor 1900-01-01). Maximum valuation fee (×10⁻⁵ cent): a single rate of at most 1 % on the loan amount, charged at conclusion of the contract; zero if the borrower was not informed of the rate before valuation or the rate is not posted (art. 13 b)). -/
def maxValuationFee (loan : Cents) (informedBefore posted : Bool) : Int :=
  if informedBefore && posted then loan * 1000 else 0

/-- Source: DL 160/2015 [decreto] art. 19 n.º 1 e 3 (vigor 1900-01-01). A fee (in cents) is lawful. -/
def valuationFeeLawful (loan fee : Cents) (informedBefore posted : Bool) : Bool :=
  decide (0 ≤ fee) && decide (fee * 100000 ≤ maxValuationFee loan informedBefore posted)

/-! ## Art. 20 — interest -/

/-- Source: DL 160/2015 [decreto] art. 20 n.º 1 e 2 (vigor 1900-01-01). The annual nominal rate is lawful if it does not exceed 85 % of the maximum credit-card TAEG for Q1 of the calendar year in force when the contract is concluded or renewed (published by the Banco de Portugal; a parameter). -/
def interestRateLawful (rate taegCardsQ1 : Rate) : Bool := decide (rate * 100 ≤ taegCardsQ1 * 85)

/-- Source: DL 160/2015 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Interest for a period, scaled by 360 × 100000 (exact): 30/360 for the initial term, actual/360 (the number of days the renewal lasts) for renewals. -/
def interestScaled (capital : Cents) (rate : Rate) (renewal : Bool) (actualDays : Nat) : Int :=
  capital * rate * (if renewal then (actualDays : Int) else 30)

/-- A renewal over a 31-day month costs 31/30 of the initial month for the same capital and rate. -/
theorem art20_renewal_31_days_costs_more :
    interestScaled 100000 20000 false 31 < interestScaled 100000 20000 true 31 := by decide

/-! ## Art. 21 — term and renewal -/

/-- Source: DL 160/2015 [decreto] art. 21 n.º 1 e 2 (vigor 1900-01-01). Unless the contract provides otherwise, after `periods` one-month periods the contract renews automatically when the previous month's interest (and any default interest) is paid, up to a total of two years (24 periods). -/
def renews (contractOverrides : Bool) (periods : Nat) (interestPaid defaultInterestPaid : Bool) : Bool :=
  interestPaid && defaultInterestPaid && (contractOverrides || decide (periods + 1 ≤ 24))

/-- Source: DL 160/2015 [decreto] art. 21 n.º 1 (vigor 1900-01-01). End of the `n`-th one-month period of a contract starting on `start`. -/
def periodEnd (start : Date) (n : Nat) : Date := addMonths start n

/-- Source: DL 160/2015 [decreto] art. 21 n.º 3 (vigor 1900-01-01). No fee or commission (in particular no valuation fee) is charged on renewal. -/
def renewalFee : Cents := 0

/-- Under the default rule at most 23 renewals follow the first month. -/
theorem art21_max_renewals (p : Nat) (a b : Bool) (h : renews false p a b = true) : p ≤ 23 := by
  simp [renews] at h; omega

/-! ## Art. 24 — amortization -/

/-- Source: DL 160/2015 [decreto] art. 24 n.º 1 e 2 (vigor 1900-01-01). A payment of capital is a lawful amortization: the whole outstanding capital (with interest) at any time, or a partial amount of at least 10 % of the capital owed made at a renewal. -/
def amortizationLawful (outstanding amount : Cents) (atRenewal : Bool) : Bool :=
  decide (amount = outstanding) ||
    (atRenewal && decide (0 < amount) && decide (amount < outstanding) && decide (amount * 10 ≥ outstanding))

/-- Source: DL 160/2015 [decreto] art. 24 n.º 3 (vigor 1900-01-01). After a partial amortization, future interest runs only on the capital still owed. -/
def capitalAfter (outstanding amount : Cents) : Cents := outstanding - amount

/-- Between renewals only full repayment is possible. -/
theorem art24_partial_only_at_renewal (o a : Cents) (h : amortizationLawful o a false = true) : a = o := by
  simp [amortizationLawful] at h; exact h

/-! ## Arts. 26, 27 and 29 — redemption, sale phase and sale fees -/

/-- Source: DL 160/2015 [decreto] art. 29 n.º 3 (vigor 1900-01-01). First day of the sale phase: the fifth business day before the announced auction date. -/
def salePhaseStart (holiday : Date → Bool) (auction : Date) : Date :=
  Date.ofDays (backBusiness holiday 400 auction.toDays 5)

/-- Source: DL 160/2015 [decreto] art. 29 n.º 3 (vigor 1900-01-01). `d` falls in the sale phase: from the fifth business day before the announced auction date up to the day before it. -/
def inSalePhase (holiday : Date → Bool) (auction d : Date) : Bool :=
  decide (salePhaseStart holiday auction ≤ d) && decide (d < auction)

/-- Source: DL 160/2015 [decreto] art. 29 n.º 1 (vigor 1900-01-01). Sale commission (×10⁻⁵ cent): 11 % of the adjudication price, paid by the borrower to the lender. -/
def saleFee (price : Cents) : Int := price * 11000

/-- Source: DL 160/2015 [decreto] art. 26 n.º 1 e art. 29 n.º 2 (vigor 1900-01-01). Amount (×10⁻⁵ cent) to redeem on `d` (allowed until adjudication): capital, interest due and, only in the sale phase, 11 % of the bid value. -/
def redemptionPrice (holiday : Date → Bool) (auction d : Date) (capital interest bid : Cents) : Int :=
  (capital + interest) * 100000 + (if inSalePhase holiday auction d then saleFee bid else 0)

/-- Source: DL 160/2015 [decreto] art. 26 n.º 2 e 3 (vigor 1900-01-01). Redemption may be conditioned on 5 business days' notice only if so agreed in the contract, and never for the art. 29 n.º 2 redemption until adjudication. -/
def noticeRequired (agreedInContract saleRedemption : Bool) : Bool := agreedInContract && !saleRedemption

/-- Source: DL 160/2015 [decreto] art. 27 n.º 5 e 6 (vigor 1900-01-01). Amount (×10⁻⁵ cent) to avoid the sale by paying the overdue interest before the auction: the interest, plus at most 5 % of it if paid in the sale phase. -/
def interestPaymentToAvoidSale (holiday : Date → Bool) (auction d : Date) (overdueInterest : Cents) : Int :=
  overdueInterest * 100000 + (if inSalePhase holiday auction d then overdueInterest * 5000 else 0)

/-- **Finding, depends on the reading** (art. 29 n.ºs 2 and 3). If the sale phase excludes the day
of the auction: with an auction announced for Wednesday 18 June 2025 (no holidays), redeeming on
that day before adjudication costs only capital and interest, while redeeming the day before adds
11 % of the bid. If the phase runs until the auction, both pay it. -/
theorem auction_day_no_commission_if_day_excluded :
    let nh : Date → Bool := fun _ => false
    redemptionPrice nh ⟨2025, 6, 18⟩ ⟨2025, 6, 18⟩ 100000 2000 150000 = 102000 * 100000 ∧
    redemptionPrice nh ⟨2025, 6, 18⟩ ⟨2025, 6, 17⟩ 100000 2000 150000 = 102000 * 100000 + 150000 * 11000 := by
  decide +kernel

/-- The sale phase of that auction starts on Wednesday 11 June 2025 (a weekend lies inside it). -/
theorem art29_phase_example : salePhaseStart (fun _ => false) ⟨2025, 6, 18⟩ = ⟨2025, 6, 11⟩ := by decide +kernel

/-- Source: DL 160/2015 [decreto] art. 27 n.º 1 (vigor 1900-01-01). The pledged thing may be sold (auction or direct sale to entitled entities) on `sale` only after more than three months of default. -/
def maySell (defaultSince sale : Date) : Bool := decide (addMonths defaultSince 3 < sale)

/-- Source: DL 160/2015 [decreto] art. 27 n.º 2, 3 e 7 (vigor 1900-01-01). Notices for an auction on `auction`: public announcements (newspaper, door, website if any) and the written notice to borrowers at least 10 days before; communication to ASAE at least 20 days before. -/
structure AuctionNotices where
  newspaper : Date
  door : Date
  website : Option Date
  borrowers : Date
  asae : Date
  deriving Repr

/-- Source: DL 160/2015 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Publicity with at least 10 days' notice. -/
def publicityOk (auction : Date) (n : AuctionNotices) (hasWebsite : Bool) : Bool :=
  decide (n.newspaper.addDays 10 ≤ auction) && decide (n.door.addDays 10 ≤ auction) &&
    (!hasWebsite || match n.website with
      | some w => decide (w.addDays 10 ≤ auction)
      | none => false)

/-- Source: DL 160/2015 [decreto] art. 27 n.º 3 (vigor 1900-01-01). Written notice to borrowers at least 10 days before. -/
def borrowerNoticeOk (auction : Date) (n : AuctionNotices) : Bool := decide (n.borrowers.addDays 10 ≤ auction)

/-- Source: DL 160/2015 [decreto] art. 27 n.º 7 (vigor 1900-01-01). Communication to ASAE at least 20 days before. -/
def asaeNoticeOk (auction : Date) (n : AuctionNotices) : Bool := decide (n.asae.addDays 20 ≤ auction)

/-! ## Art. 28 — conduct of auctions -/

/-- Source: DL 160/2015 [decreto] art. 28 n.º 1 e 5 (vigor 1900-01-01). Conduct requirements: public exam for at least the two hours before the sale; base bid not below the valuation. -/
def conductOk (examHours : Nat) (baseBid valuation : Cents) : Bool :=
  decide (2 ≤ examHours) && decide (valuation ≤ baseBid)

/-- Source: DL 160/2015 [decreto] art. 28 n.º 9 (vigor 1900-01-01). ASAE suspends and postpones the auction when art. 28 or art. 27 n.º 2 or 7 is not observed. -/
def asaeSuspends (auction : Date) (n : AuctionNotices) (hasWebsite : Bool) (art28Ok : Bool) : Bool :=
  !art28Ok || !publicityOk auction n hasWebsite || !asaeNoticeOk auction n

/-- Source: DL 160/2015 [decreto] art. 28 n.º 6 (vigor 1900-01-01). The thing is adjudicated to the highest bid, on deposit of its value (the lender bidding is exempt from the deposit, n.º 4). -/
def adjudicated (isHighest deposited bidderIsLender : Bool) : Bool := isHighest && (deposited || bidderIsLender)

/-- Source: DL 160/2015 [decreto] art. 28 n.º 7 e 8 (vigor 1900-01-01). With no bid, the thing must go to another auction, unless there was no bid in two consecutive auctions. -/
def mustRelegate (noBidNow noBidPrevious : Bool) : Bool := noBidNow && !noBidPrevious

/-- A missing notice to borrowers (art. 27 n.º 3) alone is not a ground for ASAE to suspend the auction. -/
theorem art28_no_suspension_for_borrower_notice :
    ∃ a n, borrowerNoticeOk a n = false ∧ asaeSuspends a n false true = false :=
  ⟨⟨2025, 6, 30⟩, ⟨⟨2025, 6, 1⟩, ⟨2025, 6, 1⟩, none, ⟨2025, 6, 29⟩, ⟨2025, 6, 1⟩⟩, by decide +kernel⟩

/-! ## Arts. 30 and 31 — remainder and post-sale duties -/

/-- Source: DL 160/2015 [decreto] art. 30 n.º 1 (vigor 1900-01-01). Remainder (×10⁻⁵ cent) due to the borrower: sale price minus capital, interest counted to the day and the 11 % sale fee, if positive. -/
def remainder (price capital interest : Cents) : Int :=
  max 0 (price * 100000 - (capital + interest) * 100000 - saleFee price)

/-- Source: DL 160/2015 [decreto] art. 30 n.º 1 (vigor 1900-01-01). The remainder is delivered within six months of the sale. -/
def remainderDeadline (sale : Date) : Date := addMonths sale 6

/-- Source: DL 160/2015 [decreto] art. 30 n.º 2 (vigor 1900-01-01). The borrower is told of the sale, by registered letter, within 8 days after the summary map is drawn up. -/
def borrowerSaleNoticeDeadline (mapDrawn : Date) : Date := mapDrawn.addDays 8

/-- Source: DL 160/2015 [decreto] art. 30 n.º 5 (vigor 1900-01-01). Unclaimed remainders after six months: 60 % to the State, 40 % to the lender (in units of 1/100 of the remainder's unit). -/
def unclaimedSplit (r : Int) : Int × Int := (r * 60, r * 40)

/-- Source: DL 160/2015 [decreto] art. 31 n.º 1 e 2 (vigor 1900-01-01). The summary map is drawn up within 30 days of the conclusion of the sale; a copy goes to ASAE within 10 days of the end of that period. -/
def mapDeadline (concluded : Date) : Date := concluded.addDays 30

/-- Source: DL 160/2015 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Deadline for sending the map to ASAE. -/
def asaeMapDeadline (concluded : Date) : Date := (mapDeadline concluded).addDays 10

/-- Source: DL 160/2015 [decreto] art. 31 n.º 3 e 4 (vigor 1900-01-01). The State's share is delivered to a tax office once six months from the sale have passed; contract and sale-map registers are kept for five years. -/
def stateShareDue (sale d : Date) : Bool := decide (addMonths sale 6 < d)

/-- Source: DL 160/2015 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Records kept on `d` for a register entry made on `made`. -/
def mustKeepRecord (made d : Date) : Bool := decide (made ≤ d) && decide (d ≤ addMonths made 60)

/-- The remainder never exceeds 89 % of the sale price. -/
theorem art30_remainder_le (p c i : Cents) (hc : 0 ≤ c) (hi : 0 ≤ i) (hp : 0 ≤ p) :
    remainder p c i ≤ p * 89000 := by
  simp only [remainder, saleFee]; unfold Cents at *; omega

/-- The 60/40 split exhausts the remainder. -/
theorem art30_split_total (r : Int) : (unclaimedSplit r).1 + (unclaimedSplit r).2 = r * 100 := by
  simp only [unclaimedSplit]; omega

/-- A sale concluded on 1 July 2025 may lawfully be notified to the borrower as late as 8 August (38 days). -/
theorem art30_notice_latest : borrowerSaleNoticeDeadline (mapDeadline ⟨2025, 7, 1⟩) = ⟨2025, 8, 8⟩ := by
  decide +kernel

/-! ## Arts. 34 and 36 — sanctions and fines -/

/-- Accessory sanctions of art. 34 n.º 1. -/
inductive Accessory | forfeiture | interdiction (months : Nat) | closure (months : Nat) | suspension (months : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 160/2015 [decreto] art. 34 n.º 1 (vigor 1900-01-01). An accessory sanction (applied with a fine, by gravity and fault) is within its frame: interdiction, closure and suspension up to two years. -/
def accessoryLawful : Accessory → Bool
  | .forfeiture => true
  | .interdiction m | .closure m | .suspension m => decide (m ≤ 24)

/-- Source: DL 160/2015 [decreto] art. 34 n.º 2 e 3 (vigor 1900-01-01). The extract of the decision is posted in the establishment for 30 days, at the offender's expense. -/
def extractPostingDays : Nat := 30

/-- Source: DL 160/2015 [decreto] art. 36 (vigor 1900-01-01). Split of fine proceeds (×1/100): 60 % State, 30 % ASAE, 10 % DGAE. -/
def fineSplit (fine : Cents) : Int × Int × Int := (fine * 60, fine * 30, fine * 10)

theorem art36_total (f : Cents) : (fineSplit f).1 + (fineSplit f).2.1 + (fineSplit f).2.2 = f * 100 := by
  simp only [fineSplit]; unfold Cents at *; omega

/-! ## Art. 40 — transitional rules -/

/-- Source: DL 160/2015 [decreto] art. 40 n.º 1 (vigor 1900-01-01). A licence under DL 365/99 stays valid until cessation of activity or supervening failure of a requirement of this decree-law. -/
def oldLicenceValid (ceased requirementsMet : Bool) : Bool := !ceased && requirementsMet

/-- Source: DL 160/2015 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Lenders licensed under DL 365/99 communicate their valuers and certificates within 180 days of entry into force of the new RJOC (a parameter). -/
def valuersCommunicatedInTime (rjocInForce communicated : Date) : Bool := within rjocInForce communicated 180

end Law.Acts.DL_160_2015.P007
