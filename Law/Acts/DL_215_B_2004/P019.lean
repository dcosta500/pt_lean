import Law.Common

/-!
# DL 215-B/2004, batch 019: bases of the Litoral Centro motorway concession (term, shareholding, information,
expropriations, design and construction, widening)

## Articles formalized
* Base I (definitions): the Corredor (200 m on each side of the axis, 400 m in all), the VAL Máximo
  (924 531 722 €), and the Auto-Estrada's minimum of two lanes per direction.
* Base IX (assets): reversion (at the Termo for the n.º 1 lanços, at entry into service for the n.º 2 lanço),
  alienation of movables only with immediate equivalent substitution unless they lost utility, 10 days to report a
  charge in favour of the financiers, write-off tacitly authorised after 30 days, sales reported within 30 days, and in
  the last five years 30 days' prior notice with a 10-day opposition window (opposition voids the deal).
* Base X (term): end on the last working day of the month after the VAL of toll revenue reaches the VAL Máximo,
  clamped to the 22-year minimum and 30-year maximum counted from signature.
* Base XII (shareholding): changes in relative positions need MF and MOP authorisation; transfers banned until three
  years after the last lanço enters service unless authorised; afterwards third parties allowed while the original
  shareholders keep domínio (or the Concedente authorises otherwise); 10 days to report; tacit authorisation 60 days.
* Base XIII (capital): 50 000 €; reduction only with consent (tacit after 30 working days); no own shares until the
  whole motorway is built.
* Base XIV (statutes, shareholders' agreement): prior authorisation during the lock-up (capital increases under the
  subscription agreement excepted), other agreement changes reported within 30 days, convertible instruments
  requested at least 30 working days ahead of the earlier of issue or commitment, deeds sent within 30 days, tacit
  authorisation after 30 working days.
* Base XV (charges on shares): prior authorisation (tacit after 30 days) except charges for the financiers (reported
  within 30 days); the base lapses three years after the last lanço enters service.
* Base XVI (information): accounts by 31 May, half-year accounts by 30 September, semester financial information
  three / five months after each semester, quarterly VAL reports once the VAL reaches 96 %, monthly at 99 %.
* Base XXII (expropriations): 30 days for the Concedente to request corrections; the Programa de Trabalhos deadline
  for the affected parcel plans is suspended from notification to cure.
* Base XXIII: a delay imputable to the Concedente of more than 30 days gives a right to financial rebalancing.
* Base XXV: construction must start within 12 months of signature.
* Base XXVIII: programme submitted within 30 working days; tacit approval after 30 working days of delivery, suspended
  while clarifications are pending.
* Base XXX (design criteria): base speed 120 km/h (100 km/h only in exceptionally difficult zones on a justified
  proposal), horizon year = 20th year after opening, at least two initial lanes per direction on the n.º 1 lanços,
  guardrails on embankments higher than 3 m and separators narrower than 9 m.
* Base XXXI (approval): tacit approval after 60 days; a request for corrections within 20 days restarts the period,
  a later one only suspends it; with an environment ministry opinion the period runs from the earlier of its receipt
  or its legal deadline; rebalancing if the approved route leaves the Corredor (with cost increase, or with delay
  imputable to the Concedente).
* Base XXXII: works only after approval of the execution project and of the specifications (tacit after 30 days).
* Base XXXIII: recovery plan within the period set by the IEP, never over 15 working days; IEP answer within 15
  working days; rebalancing for delays imputable to the Concedente.
* Base XXXIV (widening): one more lane per direction by two years after the year in which the TMDA
  reaches 3 500 (four-lane lanços; as printed, see Findings) or 60 000 (six-lane lanços).

## Modelling choices and readings
* Day periods are day indices (`Nat`); working-day periods are counts of working days elapsed (the calendar is an
  input). Anniversary dates add whole years to the signature date (a 29 February signature is not special-cased).
* Generic tacit approval (`tacit`): granted once the period has run with no written refusal inside it.
* Base X n.º 2 formula is an image in the DB («ver fórmula no documento original»); the month in which the VAL reaches
  the VAL Máximo is an input, and the last working day of a month is a parameter.
* Base XVI l) / m): "o VAL atinja 96% / 99%" is read as 96 % / 99 % of the VAL Máximo.
* Base XXXI n.º 2: "reinício da contagem de novo prazo" is read as a fresh 60 days counted from the correction or
  clarification; a request made after the 60 days have run is ineffective (approval already tacit).
* Judgment inputs ("devidamente fundamentada", "zonas excepcionalmente difíceis", "imputável ao Concedente",
  "perdido utilidade") are `Bool`s.

## Findings
* Base XXXIV n.º 1 a): «até dois anos depois daquele em que o TMDA atingir 3500 veículos». Only the
  wrong number is claimed, almost certainly a dropped zero. The six-lane trigger of the same n.º 1,
  in b), is 60 000, 17 times as much (`four_lane_trigger_far_below_six`), and the parallel bases
  have 35 000 for four lanes (DL 393-A/1998 Base XXXII n.º 1 a), DL 294/1997 Base XXVII n.º 1 a)).
  That a four-lane lanço has to be widened at 3 500 is not claimed. `widening_bases_vs_contract`
  also compares with the contract minute (RCM 134-A/2004), which is not in the present DB:
  the values of `contractWideningTrigger` could not be checked there.

## Notes (not findings)
* Base X: because the term is VAL-driven, the "últimos cinco anos" of Base IX n.º 10 cannot be located in advance; the
  window starts between year 17 and year 25 after signature (`lastFiveYears_start_range`).
* Base XVI h) deadlines coincide with those of b) and c) (`semester_info_matches_accounts`); the l) deadline (day 30
  of January, April, July, October) always exists (`quarterly_day30_exists`).
* Base XXXI n.º 2 creates a cliff at day 20/21: a request on day 20 restarts the full 60 days, on day 21 it only
  suspends them (`approval_cliff_day20`); restarting is never earlier than suspending (`restart_ge_suspend`).
* Base XV n.º 5 lapses after the lock-up, but Base XII n.ºs 4 and 6 keep the domínio requirement and nullity for the
  whole concession, so enforcement of share charges after the lock-up stays bounded: no gap.

## Left out
* Base I other definitions (names of contracts and entities), Base IX n.ºs 1-4, 12-13 (domain
  status, fair value by agreement), Base XVI a), d), e), n) (immediate/prompt duties), Base XXX
  n.º 4 b), d)-h), 5, 6 (qualitative works), Base XXXII n.ºs 3-5, Base XXXIII n.ºs 3-4 (imposed
  plan, continuing works).
-/

namespace Law.Acts.DL_215_B_2004.P019
open Law

/-- Granted at `now` when `limit` units have run since the request `req` with no written refusal inside the period
(a refusal after the period is too late). Helper for the tacit-approval rules below. -/
def tacit (limit req now : Nat) (refusal : Option Nat) : Bool :=
  decide (req + limit ≤ now) &&
    (match refusal with
     | none => true
     | some r => decide (req + limit < r))

/-- Whole-year anniversary of a date. -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

theorem addYears_mono (t : Date) {a b : Nat} (h : a ≤ b) : addYears t a ≤ addYears t b := by
  show (addYears t a).key ≤ (addYears t b).key
  simp only [addYears, Date.key]
  have : (t.y + a) * 10000 ≤ (t.y + b) * 10000 := Nat.mul_le_mul_right _ (by omega)
  omega

/-! ## Base I — definitions -/

/-- Source: DL 215-B/2004 [anexo] art. Base I n.º 1 aaa) (vigor 1900-01-01). VAL Máximo, 924 531 722 €, in cents. -/
def valMaximo : Cents := 92453172200

/-- Source: DL 215-B/2004 [anexo] art. Base I n.º 1 s) (vigor 1900-01-01). A point at signed offset `x` metres from the
route axis lies in the Corredor (200 m to each side). -/
def inCorredor (x : Int) : Bool := decide (-200 ≤ x ∧ x ≤ 200)

/-- Source: DL 215-B/2004 [anexo] art. Base I n.º 1 h) (vigor 1900-01-01). The Auto-Estrada has at least two lanes in
each direction. -/
def minLanesPerDirection : Nat := 2

/-- The Corredor is exactly 400 m wide: its two edges are in, anything beyond is out. -/
theorem corredor_width_400 : inCorredor (-200) = true ∧ inCorredor 200 = true ∧
    ∀ x, inCorredor x = true → x + 200 ≤ 400 ∧ -200 ≤ x := by
  refine ⟨by decide, by decide, fun x h => ?_⟩
  simp [inCorredor] at h; omega

/-! ## Base IX — assets -/

/-- Lanços of Base II: n.º 1 (operated under toll) or n.º 2 (built and transferred). -/
inductive Lanco where
  | operated
  | transferred
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base IX n.º 11 (vigor 1900-01-01). Reversion date, free of charge: Termo for the
n.º 1 lanços, entry into service for the n.º 2 lanço. -/
def reversionDate (l : Lanco) (termo entryIntoService : Date) : Date :=
  match l with
  | .operated => termo
  | .transferred => entryIntoService

/-- Source: DL 215-B/2004 [anexo] art. Base IX n.º 7 (vigor 1900-01-01). Movables of Base VII n.º 1 b) may be sold only
with immediate substitution by equal-or-better items, unless they have lost utility for the Concession. -/
def mayAlienateMovable (immediateEquivalentSubstitution lostUtility : Bool) : Bool :=
  immediateEquivalentSubstitution || lostUtility

/-- Source: DL 215-B/2004 [anexo] art. Base IX n.º 6 (vigor 1900-01-01). A charge on movables in favour of the
financiers is reported (certified copy) within 10 days of its execution. -/
def chargeReportedInTime (executionDay sentDay : Nat) : Bool := decide (sentDay ≤ executionDay + 10)

/-- Source: DL 215-B/2004 [anexo] art. Base IX n.º 8 (vigor 1900-01-01). Write-off of assets that lost utility:
authorised unless the Concedente opposes within 30 days of receiving the request. -/
def writeOffAuthorised (received now : Nat) (opposition : Option Nat) : Bool := tacit 30 received now opposition

/-- Source: DL 215-B/2004 [anexo] art. Base IX n.ºs 9-10 (vigor 1900-01-01). A sale of movables under n.º 5 is valid
and duly reported: outside the last five years, reported within 30 days after it; inside them, notified at least 30
days before and not opposed within 10 days of receipt of the notice (opposition makes it void). -/
def saleValid (inLastFiveYears : Bool) (dealDay noticeDay : Nat) (opposition : Option Nat) : Bool :=
  if inLastFiveYears then
    decide (noticeDay + 30 ≤ dealDay) &&
      (match opposition with
       | none => true
       | some o => decide (noticeDay + 10 < o))
  else decide (noticeDay ≤ dealDay + 30)

/-- In the last five years the opposition window always closes before the earliest lawful deal date. -/
theorem opposition_closes_before_deal (noticeDay dealDay : Nat) (h : noticeDay + 30 ≤ dealDay) :
    noticeDay + 10 < dealDay := by omega

/-! ## Base X — term -/

/-- Inputs of Base X: signature date, the (year, month) in which the VAL of toll revenue reaches the VAL Máximo, if
it does, and the calendar's last working day of a month. -/
structure TermInputs where
  signature : Date
  valReached : Option (Nat × Nat)
  lastWorkingDay : Nat → Nat → Date

def nextMonth (y m : Nat) : Nat × Nat := if m = 12 then (y + 1, 1) else (y, m + 1)

/-- Source: DL 215-B/2004 [anexo] art. Base X n.º 3 a) (vigor 1900-01-01). Not less than 22 years from signature. -/
def minEnd (s : Date) : Date := addYears s 22

/-- Source: DL 215-B/2004 [anexo] art. Base X n.º 3 b) (vigor 1900-01-01). Expires at 24h of the 30th anniversary of
signature. -/
def maxEnd (s : Date) : Date := addYears s 30

/-- Source: DL 215-B/2004 [anexo] art. Base X n.ºs 1, 3 (vigor 1900-01-01). End of the concession: last working day of
the month after the VAL reaches the VAL Máximo, clamped to [22nd, 30th anniversary]. -/
def concessionEnd (i : TermInputs) : Date :=
  match i.valReached with
  | none => maxEnd i.signature
  | some (y, m) =>
    let e := i.lastWorkingDay (nextMonth y m).1 (nextMonth y m).2
    if e < minEnd i.signature then minEnd i.signature
    else if maxEnd i.signature < e then maxEnd i.signature
    else e

/-- Whatever the traffic, the end lies between the 22nd and the 30th anniversary of signature. -/
theorem concessionEnd_bounds (i : TermInputs) :
    minEnd i.signature ≤ concessionEnd i ∧ concessionEnd i ≤ maxEnd i.signature := by
  have hmm : minEnd i.signature ≤ maxEnd i.signature := addYears_mono _ (by omega)
  have refl : ∀ d : Date, d ≤ d := fun d => Nat.le_refl d.key
  unfold concessionEnd
  split
  · exact ⟨hmm, refl _⟩
  · simp only
    split
    · exact ⟨refl _, hmm⟩
    · rename_i h1
      split
      · exact ⟨hmm, refl _⟩
      · rename_i h2
        have h1' := Nat.not_lt.mp h1
        have h2' := Nat.not_lt.mp h2
        exact ⟨h1', h2'⟩

/-- The "last five years" of Base IX n.º 10 start between the 17th and the 25th anniversary of signature. -/
theorem lastFiveYears_start_range (i : TermInputs) :
    addYears i.signature 17 ≤ addYears i.signature 22 ∧
    (minEnd i.signature).y - 5 = i.signature.y + 17 ∧ (maxEnd i.signature).y - 5 = i.signature.y + 25 := by
  refine ⟨addYears_mono _ (by omega), ?_, ?_⟩ <;> simp [minEnd, maxEnd, addYears] <;> omega

/-! ## Base XII — shareholding -/

/-- Source: DL 215-B/2004 [anexo] art. Base XII n.º 3 (vigor 1900-01-01); also Base XIV n.ºs 1-2 and Base XV n.º 5.
End of the lock-up: three years after the last lanço enters service. -/
def lockUpEnd (lastEntry : Date) : Date := addYears lastEntry 3

/-- Source: DL 215-B/2004 [anexo] art. Base XII n.ºs 1, 3, 4, 6 (vigor 1900-01-01). A share transfer is valid: never
without MF+MOP authorisation if it changes relative positions; during the lock-up only with the Concedente's
authorisation; afterwards only while the original shareholders keep domínio (CSC art. 486), unless authorised. -/
def transferValid (d lastEntry : Date) (changesRelativePositions mfMopAuthorised concedenteAuthorised
    originalShareholdersKeepDominio : Bool) : Bool :=
  (!changesRelativePositions || mfMopAuthorised) &&
    (if d ≤ lockUpEnd lastEntry then concedenteAuthorised
     else originalShareholdersKeepDominio || concedenteAuthorised)

/-- Source: DL 215-B/2004 [anexo] art. Base XII n.º 5 (vigor 1900-01-01). Changes in share ownership reported within 10
days of the request. -/
def ownershipReportInTime (requestDay sentDay : Nat) : Bool := decide (sentDay ≤ requestDay + 10)

/-- Source: DL 215-B/2004 [anexo] art. Base XII n.º 8 (vigor 1900-01-01). Authorisations of this base are tacit after
60 days without written refusal. -/
def shareAuthorisation (req now : Nat) (refusal : Option Nat) : Bool := tacit 60 req now refusal

/-! ## Base XIII — capital -/

/-- Source: DL 215-B/2004 [anexo] art. Base XIII n.º 1 (vigor 1900-01-01). Share capital, fully paid, 50 000 €. -/
def shareCapital : Cents := 5000000

/-- Source: DL 215-B/2004 [anexo] art. Base XIII n.º 3 (vigor 1900-01-01). Capital reduction only with the Concedente's
consent, tacit after 30 working days without written refusal (`reqWd`, `nowWd`: working-day counters). -/
def capitalReductionAllowed (expressConsent : Bool) (reqWd nowWd : Nat) (refusal : Option Nat) : Bool :=
  expressConsent || tacit 30 reqWd nowWd refusal

/-- Source: DL 215-B/2004 [anexo] art. Base XIII n.º 4 (vigor 1900-01-01). No own shares until the whole motorway is
built. -/
def mayHoldOwnShares (constructionComplete : Bool) : Bool := constructionComplete

/-! ## Base XIV — statutes and shareholders' agreement -/

/-- Source: DL 215-B/2004 [anexo] art. Base XIV n.ºs 1, 4 (vigor 1900-01-01). A statute amendment needs prior
authorisation (on pain of nullity) during the lock-up, except a capital increase conforming to the subscription
agreement. -/
def statuteAmendmentNeedsAuth (d lastEntry : Date) (capitalIncreasePerAgreement : Bool) : Bool :=
  decide (d ≤ lockUpEnd lastEntry) && !capitalIncreasePerAgreement

/-- Source: DL 215-B/2004 [anexo] art. Base XIV n.º 2 (vigor 1900-01-01). Shareholders' agreement change: prior
authorisation during the lock-up if it may affect domínio rules; otherwise (`false`) reported within 30 days. -/
def agreementChangeNeedsAuth (d lastEntry : Date) (affectsDominio : Bool) : Bool :=
  decide (d ≤ lockUpEnd lastEntry) && affectsDominio

/-- Source: DL 215-B/2004 [anexo] art. Base XIV n.º 3 (vigor 1900-01-01). Request for instruments that may breach
Base XII n.ºs 1-4: at least 30 working days before the earlier of issue and the creating/commitment instrument. -/
def instrumentRequestInTime (requestWd issueWd commitmentWd : Nat) : Bool :=
  decide (requestWd + 30 ≤ min issueWd commitmentWd)

/-- Source: DL 215-B/2004 [anexo] art. Base XIV n.ºs 5-6 (vigor 1900-01-01). Deeds sent within 30 days of execution;
authorisations tacit after 30 working days. -/
def deedSentInTime (executionDay sentDay : Nat) : Bool := decide (sentDay ≤ executionDay + 30)

/-- Source: DL 215-B/2004 [anexo] art. Base XIV n.º 6 (vigor 1900-01-01). Tacit authorisation after 30 working days. -/
def statuteAuthorisation (reqWd nowWd : Nat) (refusal : Option Nat) : Bool := tacit 30 reqWd nowWd refusal

/-! ## Base XV — charges on shares -/

/-- Source: DL 215-B/2004 [anexo] art. Base XV n.ºs 1, 2, 5 (vigor 1900-01-01). A charge on shares is valid: after the
lock-up the base no longer applies; before it, charges for the financiers are free (reported within 30 days), others
need authorisation, tacit after 30 days without written refusal. -/
def shareChargeValid (d lastEntry : Date) (forFinanciers : Bool) (req now : Nat) (refusal : Option Nat)
    (expressAuth : Bool) : Bool :=
  if lockUpEnd lastEntry < d then true
  else forFinanciers || expressAuth || tacit 30 req now refusal

/-- Source: DL 215-B/2004 [anexo] art. Base XV n.º 2 (vigor 1900-01-01). Financiers' charges reported within 30 days
of constitution. -/
def financierChargeReported (constitutedDay sentDay : Nat) : Bool := decide (sentDay ≤ constitutedDay + 30)

/-! ## Base XVI — information duties -/

/-- Source: DL 215-B/2004 [anexo] art. Base XVI b) (vigor 1900-01-01). Annual accounts for year `y`: by 31 May of y+1. -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 5, 31⟩

/-- Source: DL 215-B/2004 [anexo] art. Base XVI c) (vigor 1900-01-01). First-half accounts: by 30 September. -/
def halfYearDeadline (y : Nat) : Date := ⟨y, 9, 30⟩

/-- Last day of the month `k` months after month `m` of year `y`. -/
def endOfMonthAfter (y m k : Nat) : Date :=
  let t := (m - 1) + k
  let y' := y + t / 12
  let m' := t % 12 + 1
  ⟨y', m', Date.daysInMonth y' m'⟩

/-- Source: DL 215-B/2004 [anexo] art. Base XVI h) (vigor 1900-01-01). Financial information: three months after the
first civil semester (June), five months after the second (December). -/
def semesterInfoDeadline (y : Nat) (firstSemester : Bool) : Date :=
  if firstSemester then endOfMonthAfter y 6 3 else endOfMonthAfter y 12 5

theorem semester_info_matches_accounts (y : Nat) :
    semesterInfoDeadline y true = halfYearDeadline y ∧ semesterInfoDeadline y false = accountsDeadline y := by
  simp [semesterInfoDeadline, endOfMonthAfter, halfYearDeadline, accountsDeadline, Date.daysInMonth]

/-- Source: DL 215-B/2004 [anexo] art. Base XVI l), m) (vigor 1900-01-01). The VAL has reached `pct` % of the VAL
Máximo. -/
def valReachedPct (pct : Nat) (val : Cents) : Bool := decide (100 * val ≥ (pct : Int) * valMaximo)

/-- Reporting frequency for toll revenue / VAL. -/
inductive Frequency where
  | annual
  | quarterly
  | monthly
  deriving DecidableEq, Repr

/-- Source: DL 215-B/2004 [anexo] art. Base XVI j), l), m) (vigor 1900-01-01). Finest reporting frequency due in period
`p` (month index), given the month index in which 96 % and 99 % were first reached: quarterly from the quarter after
the one in which 96 % was reached, monthly from the month after the one in which 99 % was reached. Annual is always
due (j). -/
def frequency (p : Nat) (reached96 reached99 : Option Nat) : Frequency :=
  match reached99 with
  | some m => if m < p then .monthly else
      match reached96 with
      | some q => if q / 3 < p / 3 then .quarterly else .annual
      | none => .annual
  | none =>
      match reached96 with
      | some q => if q / 3 < p / 3 then .quarterly else .annual
      | none => .annual

/-- The 99 % trigger implies the 96 % one (the VAL is cumulative, so the monthly regime is reached through the
quarterly one). -/
theorem reached99_implies_96 (val : Cents) (h : valReachedPct 99 val = true) : valReachedPct 96 val = true := by
  unfold valReachedPct valMaximo at *
  simp only [decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-- Source: DL 215-B/2004 [anexo] art. Base XVI l) (vigor 1900-01-01). Quarterly report: day 30 (or next working day)
of the month after the quarter (`q` = 0..3). -/
def quarterlyReportDay (y q : Nat) : Date :=
  if q = 3 then ⟨y + 1, 1, 30⟩ else ⟨y, 3 * q + 4, 30⟩

theorem quarterly_day30_exists (y q : Nat) (hq : q < 4) : (quarterlyReportDay y q).valid = true := by
  have : q = 0 ∨ q = 1 ∨ q = 2 ∨ q = 3 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> simp [quarterlyReportDay, Date.valid, Date.daysInMonth]

/-- Source: DL 215-B/2004 [anexo] art. Base XVI g) (vigor 1900-01-01). Revised Base Case within 15 days of agreement. -/
def baseCaseSentInTime (agreementDay sentDay : Nat) : Bool := decide (sentDay ≤ agreementDay + 15)

/-- Source: DL 215-B/2004 [anexo] art. Base XVI i), j) (vigor 1900-01-01). Annual works and toll reports: during the
first quarter of the following year. -/
def annualReportInTime (y : Nat) (sent : Date) : Bool := decide (sent.y = y + 1 ∧ sent.m ≤ 3)

/-! ## Base XXII, XXIII — expropriations -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXII n.º 3 (vigor 1900-01-01). The Concedente's correction notice must come
within 30 days of receipt of the expropriation documents. -/
def correctionNoticeInTime (receivedDay noticeDay : Nat) : Bool := decide (noticeDay ≤ receivedDay + 30)

/-- Source: DL 215-B/2004 [anexo] art. Base XXII n.º 3 (vigor 1900-01-01). Programa de Trabalhos expropriation deadline
for a parcel plan: suspended from notification to cure if the plan is the one flagged. -/
def expropriationDeadline (original : Nat) (flagged : Bool) (notifiedDay curedDay : Nat) : Nat :=
  if flagged then original + (curedDay - notifiedDay) else original

/-- Source: DL 215-B/2004 [anexo] art. Base XXIII n.º 3 (vigor 1900-01-01). Rebalancing (Base LXXXIV) for a delay
imputable to the Concedente of more than 30 days. -/
def expropriationRebalancing (imputableToConcedente : Bool) (delayDays : Nat) : Bool :=
  imputableToConcedente && decide (30 < delayDays)

/-! ## Base XXV, XXVIII — start and programme -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXV n.º 2 (vigor 1900-01-01). Construction starts within 12 months of
signature. -/
def constructionStartInTime (signature start : Date) : Bool := decide (start ≤ addYears signature 1)

/-- Source: DL 215-B/2004 [anexo] art. Base XXVIII n.º 1 (vigor 1900-01-01). Programme of studies submitted within 30
working days of signature (`wd` = working days since signature). -/
def programmeSubmittedInTime (wd : Nat) : Bool := decide (wd ≤ 30)

/-- Source: DL 215-B/2004 [anexo] art. Base XXVIII n.º 3 (vigor 1900-01-01). Tacitly approved once 30 working days
since delivery have run, not counting the working days spent awaiting requested clarifications. -/
def programmeTacitlyApproved (wdSinceDelivery wdSuspended : Nat) : Bool :=
  decide (30 + wdSuspended ≤ wdSinceDelivery)

/-! ## Base XXX — design criteria -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXX n.ºs 1-2 (vigor 1900-01-01). Admissible base speed (km/h): 120, or 100
in exceptionally difficult zones on a duly justified proposal. -/
def baseSpeedAllowed (v : Nat) (exceptionallyDifficult justifiedProposal : Bool) : Bool :=
  v == 120 || (v == 100 && exceptionallyDifficult && justifiedProposal)

/-- Source: DL 215-B/2004 [anexo] art. Base XXX n.º 3 (vigor 1900-01-01). Horizon year for cross-section sizing: the
20th year after the lanço opens. -/
def horizonYear (openingYear : Nat) : Nat := openingYear + 20

/-- Source: DL 215-B/2004 [anexo] art. Base XXX n.º 3 (vigor 1900-01-01). Initial lanes per direction admissible: at
least two on the n.º 1 lanços. -/
def initialLanesOk (l : Lanco) (lanesPerDirection : Nat) : Bool :=
  match l with
  | .operated => decide (2 ≤ lanesPerDirection)
  | .transferred => true

/-- Source: DL 215-B/2004 [anexo] art. Base XXX n.º 4 c) (vigor 1900-01-01). Guardrails required at an embankment
higher than 3 m, a separator narrower than 9 m, or an obstacle near the platform (centimetres). -/
def guardrailRequired (embankmentCm separatorCm : Nat) (nearObstacle : Bool) : Bool :=
  decide (300 < embankmentCm) || decide (separatorCm < 900) || nearObstacle

/-! ## Base XXXI, XXXII — approval of studies and works -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXXI n.º 3 (vigor 1900-01-01). Start of the approval period when an
environment ministry opinion is required: the earlier of its receipt and its legal deadline. -/
def approvalStart (presented : Nat) (opinion : Option (Nat × Nat)) : Nat :=
  match opinion with
  | none => presented
  | some (received, legalDeadline) => min received legalDeadline

/-- Source: DL 215-B/2004 [anexo] art. Base XXXI n.ºs 1-2 (vigor 1900-01-01). Day of tacit approval by the MOP: 60 days
from the start; a request for corrections within 20 days restarts 60 days from the answer, a later one (still within
the 60 days) suspends the period until the answer. -/
def tacitApprovalDay (start : Nat) (request : Option (Nat × Nat)) : Nat :=
  match request with
  | none => start + 60
  | some (r, a) =>
    if r ≤ start + 20 then a + 60
    else if r < start + 60 then start + 60 + (a - r)
    else start + 60

/-- A day-20 request restarts the full period; a day-21 request with the same answer date ends 21 days earlier. -/
theorem approval_cliff_day20 (s a : Nat) (ha : s + 21 ≤ a) :
    tacitApprovalDay s (some (s + 20, a)) = a + 60 ∧ tacitApprovalDay s (some (s + 21, a)) = a + 39 := by
  have h1 : ¬ (s + 21 ≤ s + 20) := by omega
  have h2 : s + 21 < s + 60 := by omega
  refine ⟨by simp [tacitApprovalDay], ?_⟩
  simp only [tacitApprovalDay, if_neg h1, if_pos h2]
  omega

/-- Restarting is never earlier than suspending for the same request and answer. -/
theorem restart_ge_suspend (s r a : Nat) (hr : s ≤ r) (ha : r ≤ a) : s + 60 + (a - r) ≤ a + 60 := by omega

/-- Source: DL 215-B/2004 [anexo] art. Base XXXI n.ºs 5-6 (vigor 1900-01-01). Rebalancing when the approved route of
lanços b)-d) of Base II n.º 1 leaves the Corredor, with proven cost increase or with delay imputable to the Concedente. -/
def routeRebalancing (routeOutsideCorredor costIncreaseProven delayImputable : Bool) : Bool :=
  routeOutsideCorredor && (costIncreaseProven || delayImputable)

/-- Source: DL 215-B/2004 [anexo] art. Base XXXII n.ºs 1-2 (vigor 1900-01-01). Works may start only after the execution
project is approved and the specifications are approved (expressly, or tacitly 30 days after submission). -/
def worksMayStart (projectApproved specsExpresslyApproved : Bool) (specsSubmitted now : Nat)
    (refusal : Option Nat) : Bool :=
  projectApproved && (specsExpresslyApproved || tacit 30 specsSubmitted now refusal)

/-! ## Base XXXIII — work programme -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIII n.º 2 (vigor 1900-01-01). The recovery-plan period fixed by the IEP
is lawful only up to 15 working days; the IEP answers within 15 working days of presentation. -/
def recoveryPeriodLawful (fixedWd : Nat) : Bool := decide (fixedWd ≤ 15)

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIII n.º 2 (vigor 1900-01-01). IEP's answer within 15 working days. -/
def iepAnswerInTime (presentedWd answeredWd : Nat) : Bool := decide (answeredWd ≤ presentedWd + 15)

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIII n.ºs 1, 3 (vigor 1900-01-01). A programme change by the
concessionária is admissible only if it does not postpone any entry into service (save Base XXVI n.º 3); the IEP may
impose measures if the plan is late or not approved. -/
def programmeChangeAdmissible (postponesEntry baseXXVI3Applies : Bool) : Bool :=
  !postponesEntry || baseXXVI3Applies

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIII n.º 3 (vigor 1900-01-01). IEP may impose measures or its own plan. -/
def iepMayImpose (planPresentedInTime planApproved : Bool) : Bool := !planPresentedInTime || !planApproved

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIII n.º 5 (vigor 1900-01-01). Rebalancing for programme delays imputable
to the Concedente. -/
def programmeRebalancing (delay imputableToConcedente : Bool) : Bool := delay && imputableToConcedente

/-! ## Base XXXIV — widening -/

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIV n.º 1 a)-b) (vigor 1900-01-01). TMDA trigger for
one more lane per direction, by total number of lanes, with the printed 3 500 (see Findings). -/
def wideningTrigger (lanes : Nat) : Option Nat :=
  if lanes = 4 then some 3500 else if lanes = 6 then some 60000 else none

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIV n.º 1 (vigor 1900-01-01). Widening due for a n.º 1 lanço. -/
def wideningRequired (l : Lanco) (lanes tmda : Nat) : Bool :=
  match l, wideningTrigger lanes with
  | .operated, some t => decide (t ≤ tmda)
  | _, _ => false

/-- Source: DL 215-B/2004 [anexo] art. Base XXXIV n.º 1 (vigor 1900-01-01). Last year by which the extra lane must be
in service: two years after the year in which the trigger was reached. -/
def wideningDeadlineYear (yearReached : Nat) : Nat := yearReached + 2

/-- Source: RCM 134-A/2004 [corpo] minuta do contrato cl. 37.1 a)-b) (vigor 2004-09-16). The
contract minute for the same concession: triggers 35 000 (four lanes) and 60 000 (six lanes). This
act is not in the present DB, so the values are unchecked. -/
def contractWideningTrigger (lanes : Nat) : Option Nat :=
  if lanes = 4 then some 35000 else if lanes = 6 then some 60000 else none

/-- Source: DL 393-A/1998 [anexo] art. Base XXXII n.º 1 a) (vigor 1900-01-01). Sibling concession: four-lane trigger
35 000. -/
def siblingFourLaneTrigger : Nat := 35000

/-- Finding (wrong number only): from 3 500 to 34 999 the printed number would require widening a
four-lane lanço, and the sibling concession (with the contract minute, which is not in the present
DB) would not. That the widening is due at 3 500 is not claimed. -/
theorem widening_bases_vs_contract (tmda : Nat) (h1 : 3500 ≤ tmda) (h2 : tmda < 35000) :
    wideningRequired .operated 4 tmda = true ∧
    (match contractWideningTrigger 4 with | some t => decide (t ≤ tmda) | none => false) = false ∧
    tmda < siblingFourLaneTrigger := by
  simp [wideningRequired, wideningTrigger, contractWideningTrigger, siblingFourLaneTrigger]; omega

/-- The four-lane trigger is more than 17 times below the six-lane one (60 000 / 3 500 ≈ 17,1). -/
theorem four_lane_trigger_far_below_six :
    wideningTrigger 4 = some 3500 ∧ wideningTrigger 6 = some 60000 ∧ 17 * 3500 < 60000 := by decide

/-- The widening rule never applies to the transferred lanço (Base II n.º 2). -/
theorem widening_only_operated (lanes tmda : Nat) : wideningRequired .transferred lanes tmda = false := by
  simp [wideningRequired]

end Law.Acts.DL_215_B_2004.P019
