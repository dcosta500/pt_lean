import Law.Common

/-!
# DL 103/2019 — Sines container terminal (Novo Terminal) concession bases, part 7

## Articles formalized (all of the batch; nothing triaged)
* art. 5 and Base IX — 50-year term, extension of at most 10 years by agreement, no right to extension.
* Base VI — concession assets: 15-day authorisation windows, 10-day communication of financiers' charges,
  last-five-years 30-day notice / 10-day opposition, replacement rule for alienated movables.
* Base X — Novo Terminal minimum configuration (n.º 2), phased minimums (n.º 11), approval timings,
  per-day sanctions and the one-year resolution trigger.
* Base XI — 90-day lead time for the regulations, yearly tariff calendar, CPI update of maximum tariffs.
* Base XX — share transfers: prior authorisation, 60-day tacit approval, 10/15-day financiers' windows.
* Base XXI — by-laws changes: prior authorisation, exemptions, 45-day lead time, silence = refusal.
* Base XXII — yearly information calendar.
* Base XXVII / XXVIII — financial rebalancing (concessionaire) and compensation (grantor) triggers.
* Base XXXVIII — sanction frame 10 000–150 000 €/day, the delay schedule of n.º 4, CCP caps, payment windows.
* Base XXXIX — force majeure classification, exclusions, insurable-risk rule.
* Base XL — insurance: 30-day proof deadline, changes needing authorisation.
* Base XLI — caução: 15-day replenishment, release one year after extinction.
* Base XLVI — redemption after one third of the term, 3-month notice, compensation.
* Base XLVIII — grounds for sanctioning termination; caução forfeiture plus excess damages.
* Base LI — reversion: free, except the net book value of authorised last-five-years investments.

## External facts (read from the DB)
* DL 18/2008 (CCP) [anexo] art. 329 n.º 2 and n.º 3: cumulative pecuniary sanctions capped at 20 % of the
  contract price, raised to 30 % when the grantor decides not to terminate (`ccpCap20`, `ccpCap30`).

## Modelling choices and readings
* Durations in months / days as `Nat`; "end of the k-th year of the concession" is month `12*k`.
* Judgment calls ("interesse público", "violação grave", "imprevisível e irresistível") are `Bool` inputs.
* Base XXXVIII n.º 4 caps ("até ao montante de") are read as maxima, inside the n.º 1 frame; the n.º 1 floor
  of 10 000 € still applies, so each delay band is a range [10 000 €, cap].
* Base XLVI: "um terço do prazo de vigência" is taken on the term in force (50 years ⇒ month 200); with an
  extension the threshold moves (`resgateThreshold` is parameterised by the term).

## Notes (not findings)
* art. 5 and Base IX repeat the same term rule (Concession vs Contract), consistent (`art5_baseIX_agree`).
* Base XX n.º 4 makes silence an approval (60 days); Base XXI n.º 4 makes silence a refusal. Different but
  coherent regimes. Base VI n.º 3 / n.º 5 and Base XX n.º 7 fix 15-day windows without saying what silence means.
* Base XI n.º 6 sends extraordinary tariff changes to "APS, S. A." while n.º 5 sends ordinary ones to the
  Concedente; left as written.
* Base X n.º 11: the first-phase deadline (60 months after approval) falls after the final deadline (end of
  year 14) iff approval comes after month 108 (`phase1_after_final_iff`). Approval timing is bounded by
  n.º 3–6 only through AIA steps, so this is a latent ordering gap, not a finding.
* Base XXXIX n.º 10 sends disputes to "base LIV", which does not exist in the DB (the bases end at LIII,
  the dispute-resolution base). Base LIII n.º 1 covers all disputes anyway, so nothing is lost.

## Findings
* Base XXVII n.º 6 (wrong reference): the 90 days before a party may resort to Base LIII run
  «sobre a notificação referida no n.º 3», but n.º 3 has no notification («As alterações à lei
  geral […] ficam expressamente excluídas»), and no other paragraph of Base XXVII provides for
  one. The words are those of Base XXVIII n.º 7, whose n.º 3 does have a notification («A
  Concedente notifica a Concessionária»). Only the reference is claimed, not that the 90 days
  cannot run: the notification can be read as the one by which a party asks for the rebalancing,
  and Base LIII n.º 1 sends the procedure to the «Caderno de Encargos» and the «Contrato de
  Concessão». `rebalancing_not_open_without_notice` only shows what the model gives when there is
  no notification; after one, as in Base XXVIII, the period runs (`compensation_standstill_runs`).

## Left out
Pure duties without a decidable element (inventory upkeep, cooperation, knowledge-transfer team).
-/

namespace Law.Acts.DL_103_2019.P007
open Law

/-! ## art. 5 / Base IX — term -/

/-- Source: DL 103/2019 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Initial term of the concession, in years. -/
def art5Term : Nat := 50

/-- Source: DL 103/2019 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Maximum extension, in years. -/
def art5MaxExtension : Nat := 10

/-- Source: DL 103/2019 [decreto] art. Base IX n.º 1 (vigor 2022-03-22). Term of the Concession Contract, in years. -/
def baseIXTerm : Nat := 50

/-- Source: DL 103/2019 [decreto] art. Base IX n.º 2 (vigor 2022-03-22). Maximum extension of the contract, in years. -/
def baseIXMaxExtension : Nat := 10

/-- Source: DL 103/2019 [decreto] art. Base IX n.º 2 (vigor 2022-03-22). An extension of `ext` years is lawful only by
agreement, with public interest, a compliant concessionaire, and `ext ≤ 10`. -/
def extensionLawful (agreement publicInterest compliant : Bool) (ext : Nat) : Bool :=
  agreement && publicInterest && compliant && ext ≤ baseIXMaxExtension

/-- Source: DL 103/2019 [decreto] art. Base IX n.º 3 (vigor 2022-03-22). The concessionaire has no right to an
extension: without the grantor's agreement no extension is lawful, whatever the other conditions. -/
theorem no_right_to_extension (pi c : Bool) (ext : Nat) : extensionLawful false pi c ext = false := by
  simp [extensionLawful]

/-- Source: DL 103/2019 [decreto] art. Base IX n.º 1 (vigor 2022-03-22). Term in force, in years. -/
def termInForce (ext : Nat) : Nat := baseIXTerm + ext

theorem art5_baseIX_agree : art5Term = baseIXTerm ∧ art5MaxExtension = baseIXMaxExtension := ⟨rfl, rfl⟩

theorem max_total_term (a p c : Bool) (ext : Nat) (h : extensionLawful a p c ext = true) :
    termInForce ext ≤ 60 := by
  simp [extensionLawful, baseIXMaxExtension] at h
  simp [termInForce, baseIXTerm]; omega

/-! ## Base VI — concession assets -/

/-- Source: DL 103/2019 [decreto] art. Base VI n.º 3 (vigor 1900-01-01). Days for the grantor's written authorisation
of alienating/charging the movables (same window for financiers' enforcement in n.º 5). -/
def assetAuthDays : Nat := 15

/-- Source: DL 103/2019 [decreto] art. Base VI n.º 4 (vigor 1900-01-01). Days after constitution to send a certified copy
of a financiers' charge not apparent from the financing contracts. -/
def chargeNoticeDays : Nat := 10

/-- Source: DL 103/2019 [decreto] art. Base VI n.º 3 (vigor 1900-01-01). Alienating or charging an n.º 3 movable is valid
only with prior grantor authorisation, or (n.º 4) as a charge for financiers under the financing contracts; and
(n.º 6) an alienation needs immediate equivalent-or-better replacement unless the asset lost its usefulness. -/
def movableActValid (isAlienation authorised forFinanciers lostUsefulness replacedEquivalent : Bool) : Bool :=
  (authorised || (forFinanciers && !isAlienation)) &&
  (!isAlienation || lostUsefulness || replacedEquivalent)

/-- Source: DL 103/2019 [decreto] art. Base VI n.º 8 (vigor 1900-01-01). In the last five years: minimum notice (days)
before an n.º 4 deal, and the grantor's opposition window after receipt. -/
def lastYearsNoticeDays : Nat := 30
/-- Source: DL 103/2019 [decreto] art. Base VI n.º 8 (vigor 1900-01-01). Grantor's opposition window, days after receipt. -/
def oppositionDays : Nat := 10

/-- Source: DL 103/2019 [decreto] art. Base VI n.º 8 (vigor 1900-01-01). The notice duty applies when the deal falls in the
last five years (60 months) of a term of `termMonths`. -/
def inLastFiveYears (termMonths month : Nat) : Bool := termMonths - 60 ≤ month && month < termMonths

/-- Source: DL 103/2019 [decreto] art. Base VI n.º 8 (vigor 1900-01-01). Deal on day `deal`, communication sent on day
`sent`, received on `recv`: it may proceed iff the notice is ≥ 30 days and no opposition within 10 days of receipt. -/
def lastYearsDealAllowed (sent recv deal : Nat) (opposedOn : Option Nat) : Bool :=
  sent + lastYearsNoticeDays ≤ deal &&
  match opposedOn with
  | none => true
  | some o => !(recv ≤ o && o ≤ recv + oppositionDays)

/-- If the communication arrives within 20 days of sending, the opposition window closes before the earliest deal. -/
theorem opposition_window_before_deal (sent recv deal : Nat) (h1 : sent + 30 ≤ deal) (h2 : recv ≤ sent + 20) :
    recv + oppositionDays ≤ deal := by
  simp [oppositionDays]; omega

/-! ## Base X — Novo Terminal -/

/-- Installations of the terminal (metres of quay, hectares of yard, number of quay cranes, rail loading lines). -/
structure Terminal where
  quayM : Nat
  yardHa : Nat
  cranes : Nat
  railLines : Nat
  deriving Repr

/-- Source: DL 103/2019 [decreto] art. Base X n.º 2 (vigor 2022-03-22). Minimum configuration: quay ≥ 940 m,
yard ≥ 30 ha, ≥ 2 rail loading lines, ≥ 10 quay cranes (preliminary design length 1375 m is not a minimum). -/
def finalConfigOk (t : Terminal) : Bool :=
  940 ≤ t.quayM && 30 ≤ t.yardHa && 2 ≤ t.railLines && 10 ≤ t.cranes

/-- Source: DL 103/2019 [decreto] art. Base X n.º 2 (vigor 2022-03-22). Preliminary design quay length, metres. -/
def designQuayM : Nat := 1375

/-- Source: DL 103/2019 [decreto] art. Base X n.º 11 a) (vigor 2022-03-22). First phase: quay ≥ 500 m,
yard ≥ 11 ha, ≥ 3 quay cranes, in operation by the end of month 60 after project approval. -/
def phase1Ok (t : Terminal) : Bool := 500 ≤ t.quayM && 11 ≤ t.yardHa && 3 ≤ t.cranes

/-- Source: DL 103/2019 [decreto] art. Base X n.º 11 a) (vigor 2022-03-22). Phase-1 deadline (concession month). -/
def phase1Deadline (approvalMonth : Nat) : Nat := approvalMonth + 60

/-- Source: DL 103/2019 [decreto] art. Base X n.º 11 b) (vigor 2022-03-22). Final deadline: end of the 14th year. -/
def finalDeadline : Nat := 14 * 12

/-- The phases are nested: the final configuration satisfies the phase-1 minimums. -/
theorem final_implies_phase1 (t : Terminal) (h : finalConfigOk t = true) : phase1Ok t = true := by
  simp [finalConfigOk, phase1Ok] at *; omega

theorem design_above_minimum : 940 ≤ designQuayM := by decide

/-- Ordering gap: phase 1 is due after the final deadline exactly when approval comes after month 108. -/
theorem phase1_after_final_iff (a : Nat) : finalDeadline < phase1Deadline a ↔ 108 < a := by
  simp [finalDeadline, phase1Deadline]; omega

/-- Source: DL 103/2019 [decreto] art. Base X n.º 3 (vigor 2022-03-22). Days after the contract's entry into force
to submit the execution project. -/
def projectSubmitDays : Nat := 30
/-- Source: DL 103/2019 [decreto] art. Base X n.º 4 (vigor 2022-03-22). Days for the grantor to forward it to the AIA
authority, from receipt. -/
def forwardToAIADays : Nat := 5
/-- Source: DL 103/2019 [decreto] art. Base X n.º 6 (vigor 2022-03-22). Days for the grantor to decide, from the
favourable AIA decision (or tacit approval). -/
def appraisalDays : Nat := 20

/-- Source: DL 103/2019 [decreto] art. Base X n.º 5 (vigor 2022-03-22). Works may start (n.º 8) only after grantor
approval, which itself requires a prior favourable AIA decision. -/
def worksMayStart (aiaFavourable grantorApproved : Bool) : Bool := aiaFavourable && grantorApproved

/-- Source: DL 103/2019 [decreto] art. Base X n.º 13 (vigor 2022-03-22). Delay persisting more than one year
(365 days) allows sanctioning termination; until then per-day sanctions (n.º 12). -/
def baseXTerminationOpen (delayDays : Nat) : Bool := 365 < delayDays

/-! ## Base XI — regulations and tariffs -/

/-- Source: DL 103/2019 [decreto] art. Base XI n.º 1 (vigor 1900-01-01). Days before the planned start of operation
for proposing the operation regulation (also the tariff regulation, n.º 4). -/
def regulationLeadDays : Nat := 90

/-- Source: DL 103/2019 [decreto] art. Base XI n.º 1 (vigor 1900-01-01). Proposal on day `p` is timely iff at least 90 days
before the start on day `s`. -/
def regulationTimely (p s : Nat) : Bool := p + regulationLeadDays ≤ s

/-- Source: DL 103/2019 [decreto] art. Base XI n.º 5 (vigor 1900-01-01). Ordinary maximum tariffs for year `t` are due
by 30 November of `t-1`; extraordinary changes (n.º 6) by 30 September of `t-1`. -/
def tariffDeadline (t : Nat) (extraordinary : Bool) : Date :=
  if extraordinary then ⟨t - 1, 9, 30⟩ else ⟨t - 1, 11, 30⟩

theorem extraordinary_earlier (t : Nat) : tariffDeadline t true < tariffDeadline t false := by
  show (tariffDeadline t true).key < (tariffDeadline t false).key
  simp [tariffDeadline, Date.key]

/-- Source: DL 103/2019 [decreto] art. Base XI n.º 5 (vigor 1900-01-01). Updated maximum tariff (cents): previous cap
times (1 + CPI-with-housing 12-month average variation to October), CPI in milli-percent; exact, in 10⁻⁵ cent. -/
def updatedMaxTariff (prev : Cents) (cpi : Rate) : Int := prev * (100000 + cpi)

theorem tariff_update_monotone (p : Cents) (c1 c2 : Rate) (hp : 0 ≤ p) (h : c1 ≤ c2) :
    updatedMaxTariff p c1 ≤ updatedMaxTariff p c2 := by
  unfold Rate at *
  unfold updatedMaxTariff; exact Int.mul_le_mul_of_nonneg_left (by omega) hp

/-! ## Base XX — shares -/

/-- Source: DL 103/2019 [decreto] art. Base XX n.º 4 (vigor 1900-01-01). Days after which silence approves a transfer. -/
def shareTacitDays : Nat := 60

/-- Source: DL 103/2019 [decreto] art. Base XX n.º 1 (vigor 1900-01-01). A transfer/charge of shares (or an act with
equivalent effect, n.º 5) is valid iff expressly authorised, or not refused in writing within 60 days of the request
(n.º 4), or (n.º 6) a charge in favour of financiers. -/
def shareActValid (expressAuth : Bool) (refusedOn : Option Nat) (daysSinceRequest : Nat)
    (financiersCharge : Bool) : Bool :=
  expressAuth || financiersCharge ||
  (match refusedOn with
   | none => shareTacitDays < daysSinceRequest
   | some r => shareTacitDays < r && shareTacitDays < daysSinceRequest)

/-- Source: DL 103/2019 [decreto] art. Base XX n.º 7 (vigor 1900-01-01). Days for authorising financiers' enforcement
on shares (n.º 6: 10 days to communicate the charge). -/
def shareEnforceAuthDays : Nat := 15

theorem silence_approves_after_60 (d : Nat) (h : 60 < d) : shareActValid false none d false = true := by
  simp [shareActValid, shareTacitDays]; omega

/-! ## Base XXI — by-laws -/

/-- Kinds of corporate change. -/
inductive Change | capitalIncrease | seatChange | boardChange | otherAmendment | merger | division | dissolution
  | shareholderAgreement
  deriving DecidableEq, Repr

/-- Source: DL 103/2019 [decreto] art. Base XXI n.º 2 (vigor 1900-01-01). Exempt changes (capital increase per bases
XIX/XX, seat change per base XVIII, change of board members); everything else in n.º 1 and n.º 6 needs authorisation. -/
def needsAuthorisation (c : Change) (conditionsMet : Bool) : Bool :=
  match c with
  | .capitalIncrease | .seatChange => !conditionsMet
  | .boardChange => false
  | _ => true

/-- Source: DL 103/2019 [decreto] art. Base XXI n.º 3 (vigor 1900-01-01). Minimum lead time (days) before the meeting. -/
def bylawsLeadDays : Nat := 45

/-- Source: DL 103/2019 [decreto] art. Base XXI n.º 4 (vigor 1900-01-01). Request on day `r`, meeting on day `m`:
authorised only with timely request and express approval by the meeting date; silence means refusal. -/
def bylawsAuthorised (r m : Nat) (approvedOn : Option Nat) : Bool :=
  r + bylawsLeadDays ≤ m &&
  match approvedOn with
  | none => false
  | some a => a ≤ m

/-- Source: DL 103/2019 [decreto] art. Base XXI n.º 5 (vigor 1900-01-01). Days after execution to send the registry copy. -/
def registryCopyDays : Nat := 30

theorem bylaws_silence_refuses (r m : Nat) : bylawsAuthorised r m none = false := by
  simp [bylawsAuthorised]

/-! ## Base XXII — information calendar -/

/-- Yearly reporting items with fixed dates. -/
inductive Report | annualAccounts | semesterAccounts | semesterInfoH1 | semesterInfoH2 | assetRegister | staff
  deriving DecidableEq, Repr

/-- Source: DL 103/2019 [decreto] art. Base XXII a) (vigor 1900-01-01). Due date of each fixed-date report for
reference year `y`: a) 31 May of y+1; b) 30 Sep of y; c) 3 months after 30 Jun of y and 5 months after 31 Dec of y;
h) 31 Jan; i) 30 Sep (g: 15 days on request; j: monthly). -/
def reportDue (r : Report) (y : Nat) : Date :=
  match r with
  | .annualAccounts => ⟨y + 1, 5, 31⟩
  | .semesterAccounts => ⟨y, 9, 30⟩
  | .semesterInfoH1 => ⟨y, 9, 30⟩
  | .semesterInfoH2 => ⟨y + 1, 5, 31⟩
  | .assetRegister => ⟨y, 1, 31⟩
  | .staff => ⟨y, 9, 30⟩

/-- Source: DL 103/2019 [decreto] art. Base XXII g) (vigor 1900-01-01). Days to answer a request for information. -/
def infoRequestDays : Nat := 15

/-- The semester reports of c) fall on the same dates as the accounts of a) and b). -/
theorem semester_info_aligned (y : Nat) :
    reportDue .semesterInfoH1 y = reportDue .semesterAccounts y ∧
    reportDue .semesterInfoH2 y = reportDue .annualAccounts y := ⟨rfl, rfl⟩

/-! ## Base XXVII / XXVIII — rebalancing and compensation -/

/-- Events that may change the concession economics. -/
structure Event where
  unilateralModification : Bool
  specificLegislation : Bool
  generalLaw : Bool          -- general (tax, environmental, labour) law change
  unfavourable : Bool        -- direct unfavourable impact on concessionaire
  favourable : Bool          -- direct favourable impact
  deriving Repr

/-- Source: DL 103/2019 [decreto] art. Base XXVII n.º 1 (vigor 1900-01-01). The concessionaire is entitled to
rebalancing only for (n.º 2) unilateral modifications or specific legislation with unfavourable impact, never for
general-law changes (n.º 3). -/
def rebalancingRight (e : Event) : Bool :=
  e.unfavourable && (e.unilateralModification || (e.specificLegislation && !e.generalLaw))

/-- Source: DL 103/2019 [decreto] art. Base XXVIII n.º 1 (vigor 1900-01-01). The grantor is compensated for the
full benefit (n.º 5) of the mirror-image events with favourable impact; general law excluded (n.º 2). -/
def compensationRight (e : Event) : Bool :=
  e.favourable && (e.unilateralModification || (e.specificLegislation && !e.generalLaw))

theorem general_law_never_rebalances (e : Event) (h : e.unilateralModification = false) (hg : e.generalLaw = true) :
    rebalancingRight e = false ∧ compensationRight e = false := by
  simp [rebalancingRight, compensationRight, h, hg]

/-- Source: DL 103/2019 [decreto] art. Base XXVIII n.º 3 (vigor 1900-01-01). Days for the grantor's notification. -/
def compensationNoticeDays : Nat := 30

/-- Source: DL 103/2019 [decreto] art. Base XXVIII n.º 7 (vigor 1900-01-01). Standstill (days after notification)
before arbitration under base LIII (same figure in Base XXVII n.º 6). -/
def standstillDays : Nat := 90

/-- Source: DL 103/2019 [decreto] art. Base XXVII n.º 6 (vigor 1900-01-01). The notification
"referida no n.º 3", taken to the letter: Base XXVII n.º 3 has none, so `none`. Read as the
notification of the request, it is a day. -/
def rebalancingNoticeLiteral : Option Nat := none

/-- Arbitration is open on day `d` iff the triggering notification exists and 90 days have elapsed. -/
def arbitrationOpen (notice : Option Nat) (d : Nat) : Bool :=
  match notice with
  | none => false
  | some n => n + standstillDays ≤ d

/-- With no notification the model never opens the dispute process. It shows that the reference of
Base XXVII n.º 6 is wrong, not that the 90 days cannot run in law. -/
theorem rebalancing_not_open_without_notice (d : Nat) :
    arbitrationOpen rebalancingNoticeLiteral d = false := rfl

theorem compensation_standstill_runs (n : Nat) : arbitrationOpen (some n) (n + 90) = true := by
  simp [arbitrationOpen, standstillDays]

/-! ## Base XXXVIII — pecuniary sanctions -/

/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 1 (vigor 2022-03-22). Daily sanction frame, cents. -/
def sanctionMin : Cents := 1000000
/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 1 (vigor 2022-03-22). Daily sanction maximum, cents. -/
def sanctionMax : Cents := 15000000

/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 4 (vigor 2022-03-22). Daily cap for the `k`-th day of delay in
the project or a construction stage: days 1–15 €15 000, 16–30 €25 000, 31–60 €50 000, from 61 €62 500. -/
def delayDailyCap (k : Nat) : Cents :=
  if k ≤ 15 then 1500000 else if k ≤ 30 then 2500000 else if k ≤ 60 then 5000000 else 6250000

/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 4 (vigor 2022-03-22). Maximum cumulative sanction after `n`
days of delay (sum of the daily caps), before the CCP global caps. -/
def delayCumulativeCap : Nat → Cents
  | 0 => 0
  | n + 1 => delayCumulativeCap n + delayDailyCap (n + 1)

/-- Source: DL 18/2008 [anexo] art. 329 n.º 2 (vigor 2026-10-01). Cumulative pecuniary sanctions ≤ 20 % of the price. -/
def ccpCap20 (price : Cents) : Int := price * 20 / 100
/-- Source: DL 18/2008 [anexo] art. 329 n.º 3 (vigor 2026-10-01). Raised to 30 % when the grantor does not terminate. -/
def ccpCap30 (price : Cents) : Int := price * 30 / 100

/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 4 (vigor 2022-03-22). A daily delay sanction is lawful iff
inside the n.º 1 frame and under the n.º 4 cap for that day. -/
def delaySanctionLawful (k : Nat) (amount : Cents) : Bool :=
  sanctionMin ≤ amount && amount ≤ delayDailyCap k && amount ≤ sanctionMax

/-- Every band of n.º 4 lies inside the n.º 1 frame: nonempty and below €150 000. -/
theorem delay_caps_inside_frame (k : Nat) : sanctionMin ≤ delayDailyCap k ∧ delayDailyCap k ≤ sanctionMax := by
  unfold delayDailyCap sanctionMin sanctionMax
  split <;> (try split) <;> (try split) <;> decide

theorem delay_cap_monotone (j k : Nat) (h : j ≤ k) : delayDailyCap j ≤ delayDailyCap k := by
  unfold delayDailyCap
  by_cases a : k ≤ 15 <;> by_cases b : k ≤ 30 <;> by_cases c : k ≤ 60 <;>
  by_cases a' : j ≤ 15 <;> by_cases b' : j ≤ 30 <;> by_cases c' : j ≤ 60 <;>
  simp [a, b, c, a', b', c'] <;> omega

/-- After 60 days of delay the cumulative cap is €2 100 000 (15·15k + 15·25k + 30·50k). -/
theorem cumulative_60 : delayCumulativeCap 60 = 210000000 := by decide

/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 5 (vigor 2022-03-22). Days for voluntary payment, after which the
caução may be drawn; then 15 days to replenish it (same as Base XLI n.º 4). -/
def voluntaryPaymentDays : Nat := 10
/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 5 (vigor 2022-03-22). Days to replenish the caução. -/
def sanctionReplenishDays : Nat := 15

/-- Source: DL 103/2019 [decreto] art. Base XXXVIII n.º 6 (vigor 2022-03-22). Delay sanctions are revoked if the delay
is recovered so that operation starts on the planned date. -/
def delaySanctionsRevoked (actualStart plannedStart : Nat) : Bool := actualStart ≤ plannedStart

/-! ## Base XXXIX — force majeure -/

/-- Facts about an event invoked as force majeure. -/
structure FMEvent where
  unforeseeableIrresistible : Bool   -- n.º 1
  independentOfConcessionaire : Bool -- n.º 1
  internalStrike : Bool              -- n.º 3 b)
  causedByConcessionaireBreach : Bool -- n.º 3 c), d), e)
  itFailureNoSabotage : Bool         -- n.º 3 f)
  notFMForSubcontractor : Bool       -- n.º 3 a)
  accessBlockadeDays : Option Nat    -- n.º 2 b)
  deriving Repr

/-- Source: DL 103/2019 [decreto] art. Base XXXIX n.º 1 (vigor 1900-01-01). Force majeure: the n.º 1 test (an access
blockade counts only beyond 30 consecutive days, n.º 2 b)) and none of the n.º 3 exclusions. -/
def isForceMajeure (e : FMEvent) : Bool :=
  e.unforeseeableIrresistible && e.independentOfConcessionaire &&
  (match e.accessBlockadeDays with | none => true | some d => 30 < d) &&
  !e.internalStrike && !e.causedByConcessionaireBreach && !e.itFailureNoSabotage && !e.notFMForSubcontractor

theorem internal_strike_not_fm (e : FMEvent) (h : e.internalStrike = true) : isForceMajeure e = false := by
  simp [isForceMajeure, h]

/-- Source: DL 103/2019 [decreto] art. Base XXXIX n.º 8 (vigor 1900-01-01). Insurable-risk rule: applies if the risk
was insurable in EU markets for at least 6 months before the event, unless excluded by n.º 9 (war, riots,
terrorism, atomic radiation), whether or not a policy was taken out. -/
def insurableRuleApplies (monthsInsurable : Nat) (n9Excluded : Bool) : Bool :=
  6 ≤ monthsInsurable && !n9Excluded

/-- Source: DL 103/2019 [decreto] art. Base XXXIX n.º 4 (vigor 1900-01-01). Exoneration for an affected obligation:
force majeure, performance actually prevented, and (n.º 8 a)) not made possible by the insurance indemnity. -/
def exonerated (fm prevented insurancePermitsPerformance : Bool) (monthsInsurable : Nat) (n9 : Bool) : Bool :=
  fm && prevented && !(insurableRuleApplies monthsInsurable n9 && insurancePermitsPerformance)

/-- Source: DL 103/2019 [decreto] art. Base XXXIX n.º 10 (vigor 1900-01-01). Days after the n.º 5 notice before either
party may go to dispute resolution. -/
def fmStandstillDays : Nat := 90

/-! ## Base XL — insurance -/

/-- Source: DL 103/2019 [decreto] art. Base XL n.º 2 (vigor 1900-01-01). Days after signature to prove the insurance. -/
def insuranceProofDays : Nat := 30

/-- Source: DL 103/2019 [decreto] art. Base XL n.º 6 (vigor 1900-01-01). Modifying or ending a policy, reducing capital
or cover, suspension, cancellation or deductible change (n.º 9) is lawful only with prior express authorisation,
even on non-payment of the premium. -/
def policyChangeLawful (expressAuth : Bool) : Bool := expressAuth

/-! ## Base XLI — caução -/

/-- Source: DL 103/2019 [decreto] art. Base XLI n.º 4 (vigor 1900-01-01). Days to replenish after a draw. -/
def cautionReplenishDays : Nat := 15

/-- Source: DL 103/2019 [decreto] art. Base XLI n.º 5 (vigor 1900-01-01). The caução can be released only once a year
(365 days) has passed since extinction of the contract. -/
def cautionReleasable (extinctionDay day : Nat) : Bool := extinctionDay + 365 ≤ day

theorem replenish_windows_agree : cautionReplenishDays = sanctionReplenishDays := rfl

/-! ## Base XLVI — redemption -/

/-- Source: DL 103/2019 [decreto] art. Base XLVI n.º 1 (vigor 2022-03-22). Redemption takes effect only after one third
of the term (in months) has elapsed. -/
def resgateThreshold (termMonths : Nat) : Nat := termMonths / 3

/-- Source: DL 103/2019 [decreto] art. Base XLVI n.º 2 (vigor 2022-03-22). Redemption effective at month `eff`, notified
at month `notif`: public interest, at least one third elapsed, and at least 3 months' notice (n.º 3: the notice may
run inside the first third). -/
def resgateLawful (publicInterest : Bool) (termMonths notif eff : Nat) : Bool :=
  publicInterest && resgateThreshold termMonths ≤ eff && notif + 3 ≤ eff

/-- With the 50-year term the earliest effective redemption is month 200, notifiable from month 197. -/
theorem earliest_resgate : resgateLawful true 600 197 200 = true ∧ resgateLawful true 600 197 199 = false := by
  decide

/-- Source: DL 103/2019 [decreto] art. Base XLVI n.º 7 (vigor 2022-03-22). Compensation: updated book value net of
depreciation of the works and assets incorporated. -/
def resgateCompensation (updatedBookValue accumulatedDepreciation : Cents) : Cents :=
  updatedBookValue - accumulatedDepreciation

/-! ## Base XLVIII — sanctioning termination -/

/-- Source: DL 103/2019 [decreto] art. Base XLVIII n.º 2 (vigor 1900-01-01). Decidable grounds: f) project/construction
delay over one year; g) cumulative pecuniary sanctions above 20 % of the price (CCP art. 329 n.º 2); the other
listed grounds and the n.º 1 clause are judgment inputs. -/
def terminationGround (constructionDelayDays : Nat) (cumSanctions price : Cents) (otherGround : Bool) : Bool :=
  baseXTerminationOpen constructionDelayDays || ccpCap20 price < cumSanctions || otherGround

/-- Source: DL 103/2019 [decreto] art. Base XLVIII n.º 7 (vigor 1900-01-01). On termination the caução is forfeited as a
penalty clause; damages are owed only for the excess over it. -/
def damagesBeyondCaution (damages caution : Cents) : Cents := max 0 (damages - caution)

theorem total_recovery (d c : Cents) : c + damagesBeyondCaution d c = max c d := by
  unfold Cents at *
  unfold damagesBeyondCaution; rw [Int.max_def, Int.max_def]; split <;> split <;> omega

/-- The one-year delay ground of Base X n.º 13 and Base XLVIII n.º 2 f) coincide. -/
theorem delay_ground_consistent (s p : Cents) (k : Nat) (h : 365 < k) : terminationGround k s p false = true := by
  simp [terminationGround, baseXTerminationOpen, h]

/-! ## Base LI — reversion -/

/-- Source: DL 103/2019 [decreto] art. Base LI n.º 3 (vigor 1900-01-01). Indemnity for an investment made at month `m`
of a term of `termMonths`: its net book value, only if it is a replacement/modernisation of port equipment made in
the last five years, expressly authorised with the grantor assuming the duty to indemnify; otherwise reversion is
free (n.º 2). -/
def reversionIndemnity (termMonths m : Nat) (portEquipment authorisedWithIndemnity : Bool) (netBookValue : Cents) :
    Cents :=
  if termMonths - 60 ≤ m && m < termMonths && portEquipment && authorisedWithIndemnity then netBookValue else 0

theorem early_investment_free (m : Nat) (h : m < 540) (pe a : Bool) (v : Cents) :
    reversionIndemnity 600 m pe a v = 0 := by
  simp [reversionIndemnity]; intro h'; omega

end Law.Acts.DL_103_2019.P007
