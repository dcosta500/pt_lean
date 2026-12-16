import Law.Common

/-!
# DLR 17/2014/M (Madeira, ARM S.A. water and waste concession): term, authority powers, staff, coimas, bases

## Articles formalized
* decreto art. 9 (30-year concession, renewal up to 20 years) and anexo Base IV (same term, construction time included);
* decreto art. 13 (mandatory opinions by distance bands and abstraction flow, prior authorisation in the 10 m strip);
* decreto art. 19 n.º 2 b) and d) (when tariffs need the concedente's approval; plans of at least five years);
* decreto art. 20 n.º 5 (company agreement of Valor Ambiente: earlier of its own term or 36 months), n.º 6;
* decreto art. 22 (coima frames by type of offender; attempt and negligence up to half the maxima);
* decreto art. 24 (who decides, by alínea of art. 22 n.º 1; 50/50 split of the coima product);
* anexo Base VIII n.os 4, 7, 9, 10 (lease term cap; option deadlines; 30-day payment by the Region);
* anexo Base XXII (tacit approval after 60 days unless already in the investment plans);
* anexo Base XXIX (30-day municipal opinion, then 30-day tacit approval);
* anexo Base XXXI (contractual fine of at least 50 000 €, CPI-updated);
* anexo Base XXXIX (redemption after one third of the term, one year's notice; deduction of debts).

Triaged: decreto art. 16 (list of revenues).

## Modelling choices and readings
* Durations of the concession are whole years; deadlines inside the bases are whole months or days counted from the
  trigger the text names (`Nat` inputs). Money is in cents.
* Art. 13 n.º 1 c) i (interference "de alguma forma") and ii (inside the protection perimeter) depend on facts or
  instruments outside the text: `Bool` inputs. Distances are metres from the outer limit of the installation, flows in m³/day.
* Art. 22 n.º 2: "puníveis até metade dos montantes máximos" halves only the maximum; the minimum is unchanged.
* Art. 24 n.º 2: each half is kept exact as `scaled x 50000` (no rounding rule in the text).
* Base VIII n.º 7 "no prazo de dezoito meses antes do termo": two readings, (A) notice at least 18 months before the term,
  (B) notice somewhere inside the last 18 months. Under (B) a late notice gives the municipality an option window
  (n.º 9, six months) that runs past the term, while n.º 10 already makes the goods revert to the Region if payment is
  not made "até ao termo" (`baseVIII_readingB_window_past_term`). Under (A) the window always closes at least 12 months
  before the term (`baseVIII_readingA_window_before_term`). Kept as a note: the text supports (A) reasonably.
* Base XXXIX n.º 1: the one-third condition is checked (A) at the date of notice or (B) at the date the redemption takes
  effect (one year after notice, n.º 2). On a 30-year term, the earliest takeover is month 132 under (A) and month 120
  under (B) (`baseXXXIX_earliest_takeover_readings`). "prazo contratual" is the term in force (with any renewal), an input.

## Theorems of interest
* `term_at_most_50` / `art9_baseIV_agree`: art. 9 n.º 3 and Base IV give the same term, at most 50 years.
* `art13_flow_cliff`: at exactly 500 m³/day the protection perimeter jumps from 60 m to 500 m.
* `art22_negligence_max_above_min`: for both types of offender the halved maximum stays above the minimum.
* `baseXXXI_min_fine_exceeds_max_coima`: the minimum contractual fine (50 000 €) exceeds the largest coima of art. 22.
* `baseXXIX_tacit_by_day_60`: a regulation not expressly refused is approved at the latest 60 days after submission.

## Notes (not findings)
* Base XXXI n.º 4 updates "Os limites das multas", plural, but n.º 1 states only a minimum; there is no maximum to update.
* Art. 16 h) lists the coima product as ARM revenue; art. 24 n.º 2 gives ARM only 50 %. Consistent: h) lists the type of
  revenue, not its share.
* Base XXII n.º 2 cites art. 7 of DL 555/99 for the municipal opinion; not read, and not needed for the deadline.
-/

namespace Law.Acts.DLR_17_2014_M.P007

open Law

/-! ## Term of the concession -/

/-- Source: DLR 17/2014/M [decreto] art. 9 n.º 3 (vigor 1900-01-01). Concession term in years: 30 from signature, plus a renewal of at most 20 years; `none` if the renewal exceeds the cap. -/
def art9Term (renewalYears : Nat) : Option Nat :=
  if renewalYears ≤ 20 then some (30 + renewalYears) else none

/-- Source: DLR 17/2014/M [anexo] art. Base IV (vigor 1900-01-01). Concession term in years: 30 from signature, renewal up to 20, construction time included (does not extend the term). -/
def baseIVTerm (renewalYears : Nat) (_constructionYears : Nat) : Option Nat :=
  if renewalYears ≤ 20 then some (30 + renewalYears) else none

theorem art9_baseIV_agree (r c : Nat) : art9Term r = baseIVTerm r c := rfl

theorem term_at_most_50 (r t : Nat) (h : art9Term r = some t) : 30 ≤ t ∧ t ≤ 50 := by
  unfold art9Term at h
  split at h <;> simp_all <;> omega

/-! ## Art. 13: authority powers -/

/-- Kinds of installation that generate a protection strip under art. 13 n.º 1 c) iii to vi. -/
inductive Installation where
  | reservoirOrPumping        -- reservatórios, estações elevatórias (iii)
  | treatmentOrSorting        -- ETA, ETAR, tratamento de resíduos, triagem (iv)
  | groundwaterCapture (flowM3PerDay : Nat)  -- captação subterrânea para consumo humano (v, vi)
  deriving DecidableEq, Repr

/-- Source: DLR 17/2014/M [decreto] art. 13 n.º 1 c) (vigor 2015-08-14). Width in metres of the strip/perimeter (iii 30 m, iv 100 m, v 60 m if max daily flow < 500 m³, vi 500 m if ≥ 500 m³). -/
def strip : Installation → Nat
  | .reservoirOrPumping => 30
  | .treatmentOrSorting => 100
  | .groundwaterCapture q => if q < 500 then 60 else 500

/-- Source: DLR 17/2014/M [decreto] art. 13 n.º 1 c) (vigor 2015-08-14). ARM's opinion is mandatory: (i) any action that may interfere with the concession's infrastructure or water resources, (ii) works inside a protection perimeter of a drinking-water source, (iii–vi) works within the strip of an installation. -/
def opinionMandatory (mayInterfere insideProtectionPerimeter : Bool)
    (nearby : List (Installation × Nat)) : Bool :=
  mayInterfere || insideProtectionPerimeter || nearby.any (fun p => decide (p.2 ≤ strip p.1))

/-- Source: DLR 17/2014/M [decreto] art. 13 n.º 1 d) (vigor 2015-08-14). Prior authorisation of ARM needed for works, felling or planting of large trees within 10 m of main canals, collectors, outfalls or main supply pipes laid outside the road network. -/
def priorAuthorisationNeeded (isWorksOrLargeTrees outsideRoadNetwork : Bool) (distanceM : Nat) : Bool :=
  isWorksOrLargeTrees && outsideRoadNetwork && decide (distanceM ≤ 10)

theorem art13_flow_cliff :
    strip (.groundwaterCapture 499) = 60 ∧ strip (.groundwaterCapture 500) = 500 := by decide

theorem art13_strip_monotone_flow (q q' : Nat) (h : q ≤ q') :
    strip (.groundwaterCapture q) ≤ strip (.groundwaterCapture q') := by
  simp only [strip]; split <;> split <;> omega

/-! ## Art. 19: approvals by the concedente -/

/-- Source: DLR 17/2014/M [decreto] art. 19 n.º 2 b) (vigor 1900-01-01). Tariffs need the concedente's approval only when not coherent with the economic-financial study annexed to the contract. -/
def tariffNeedsApproval (coherentWithStudy : Bool) : Bool := !coherentWithStudy

/-- Source: DLR 17/2014/M [decreto] art. 19 n.º 2 d) (vigor 1900-01-01). Multi-year activity and financial plans submitted for approval must cover at least five years. -/
def planPeriodValid (years : Nat) : Bool := decide (5 ≤ years)

/-! ## Art. 20: staff -/

/-- Source: DLR 17/2014/M [decreto] art. 20 n.º 5 (vigor 2018-01-10). Last month (counted from the incorporation of Valor Ambiente into ARM) in which its company agreement applies: its own remaining term or 36 months, whichever comes first. -/
def agreementEndMonth (remainingTermMonths : Nat) : Nat := min remainingTermMonths 36

theorem art20_never_beyond_36 (r : Nat) : agreementEndMonth r ≤ 36 := Nat.min_le_right _ _

/-- Source: DLR 17/2014/M [decreto] art. 20 n.º 6 (vigor 2018-01-10). At the end of the concession, workers of public origin seconded to ARM return to their original service. -/
def returnsToOrigin (publicOrigin concessionEnded : Bool) : Bool := publicOrigin && concessionEnded

/-! ## Art. 22 and 24: contraordenações -/

inductive Offender where
  | singular
  | collective
  deriving DecidableEq, Repr

/-- Offences of art. 22 n.º 1, alíneas a) to x). -/
inductive Art22Item where
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w | x
  deriving DecidableEq, Repr

/-- Source: DLR 17/2014/M [decreto] art. 22 n.º 1 (vigor 2019-08-14). Coima frame (min, max) in cents: 3,74 € to 3 740 € (natural person) or 4 480 € to 44 800 € (legal person). -/
def coimaFrame : Offender → Cents × Cents
  | .singular => (374, 374000)
  | .collective => (448000, 4480000)

/-- Source: DLR 17/2014/M [decreto] art. 22 n.º 2 (vigor 2019-08-14). Attempt and negligence: punishable up to half the maximum; the minimum is unchanged. -/
def coimaFrameReduced (o : Offender) : Cents × Cents :=
  ((coimaFrame o).1, (coimaFrame o).2 / 2)

/-- Source: DLR 17/2014/M [decreto] art. 22 n.º 1 (vigor 2019-08-14). A coima is within the legal frame (full, or reduced for attempt/negligence under n.º 2). -/
def coimaValid (o : Offender) (attemptOrNegligence : Bool) (amount : Cents) : Bool :=
  let f := if attemptOrNegligence then coimaFrameReduced o else coimaFrame o
  decide (f.1 ≤ amount ∧ amount ≤ f.2)

theorem art22_negligence_max_above_min (o : Offender) :
    (coimaFrameReduced o).1 < (coimaFrameReduced o).2 := by
  cases o <;> decide

inductive Decider where
  | arm
  | concedente
  deriving DecidableEq, Repr

/-- Source: DLR 17/2014/M [decreto] art. 24 n.º 1 (vigor 1900-01-01). ARM always instructs; it also decides, except for art. 22 n.º 1 a), b), e), f), decided by the concedente. -/
def decider : Art22Item → Decider
  | .a | .b | .e | .f => .concedente
  | _ => .arm

/-- Source: DLR 17/2014/M [decreto] art. 24 n.º 2 (vigor 1900-01-01). Split of the coima product (exact, units of 10⁻⁵ cent): 50 % Region, 50 % ARM. -/
def coimaSplit (product : Cents) : Int × Int := (scaled product 50000, scaled product 50000)

theorem art24_split_complete (x : Cents) : (coimaSplit x).1 + (coimaSplit x).2 = x * 100000 := by
  simp only [coimaSplit, scaled]; omega

/-! ## Base VIII: goods at the end of the concession -/

/-- Source: DLR 17/2014/M [anexo] art. Base VIII n.º 4 (vigor 1900-01-01). A lease of goods for the concession is admissible only if the concedente/municipalities keep the step-in right and it does not outlast the concession contract. -/
def leaseAdmissible (stepInReserved : Bool) (leaseEndMonth concessionEndMonth : Nat) : Bool :=
  stepInReserved && decide (leaseEndMonth ≤ concessionEndMonth)

/-- Source: DLR 17/2014/M [anexo] art. Base VIII n.º 7 (vigor 1900-01-01). Reading A: the notice to the municipalities is sent at least 18 months before the term (months from signature). -/
def noticeOkA (noticeMonth termMonth : Nat) : Bool := decide (noticeMonth + 18 ≤ termMonth)

/-- Source: DLR 17/2014/M [anexo] art. Base VIII n.º 7 (vigor 1900-01-01). Reading B: the notice is sent within the last 18 months before the term. -/
def noticeOkB (noticeMonth termMonth : Nat) : Bool :=
  decide (termMonth ≤ noticeMonth + 18 ∧ noticeMonth ≤ termMonth)

/-- Source: DLR 17/2014/M [anexo] art. Base VIII n.º 9 (vigor 1900-01-01). Last month for the municipality to send its option: six months from receipt of the notice. -/
def optionDeadline (receiptMonth : Nat) : Nat := receiptMonth + 6

/-- Source: DLR 17/2014/M [anexo] art. Base VIII n.º 10 (vigor 1900-01-01). Goods revert to the Region if the option was not exercised in time or the amount of n.º 6 was not paid by the term. -/
def revertsToRegion (optionExercisedInTime paidByTerm : Bool) : Bool :=
  !optionExercisedInTime || !paidByTerm

/-- Source: DLR 17/2014/M [anexo] art. Base VIII n.º 10 (vigor 1900-01-01). In that case the Region pays the concessionaire within 30 days of the term (days from the term). -/
def regionPaymentTimely (dayOfPayment : Nat) : Bool := decide (dayOfPayment ≤ 30)

theorem baseVIII_readingA_window_before_term (n t : Nat) (h : noticeOkA n t = true) :
    optionDeadline n + 12 ≤ t := by
  simp [noticeOkA, optionDeadline] at *; omega

theorem baseVIII_readingB_window_past_term :
    noticeOkB 357 360 = true ∧ 360 < optionDeadline 357 := by decide

/-! ## Base XXII and XXIX: tacit approvals -/

/-- Source: DLR 17/2014/M [anexo] art. Base XXII n.os 1 e 2 (vigor 1900-01-01). A construction project is authorised if already in the investment plans, or expressly approved, or not expressly refused within 60 days. -/
def projectAuthorised (inInvestmentPlans expresslyApproved expresslyRefused : Bool) (daysElapsed : Nat) : Bool :=
  inInvestmentPlans || expresslyApproved || (!expresslyRefused && decide (60 < daysElapsed))

/-- Source: DLR 17/2014/M [anexo] art. Base XXIX n.os 1 e 2 (vigor 1900-01-01). Day (from submission) on which the concedente's 30-day period starts: when the municipal opinion is given, or at day 30 at the latest. -/
def approvalPeriodStart (opinionDay : Option Nat) : Nat :=
  match opinionDay with
  | some d => min d 30
  | none => 30

/-- Source: DLR 17/2014/M [anexo] art. Base XXIX n.os 2 e 3 (vigor 1900-01-01). A regulation (or amendment) is tacitly approved once 30 days run from the start of the concedente's period without express refusal. -/
def regulationTacitlyApproved (opinionDay : Option Nat) (expresslyRefused : Bool) (day : Nat) : Bool :=
  !expresslyRefused && decide (approvalPeriodStart opinionDay + 30 < day)

theorem baseXXIX_tacit_by_day_60 (o : Option Nat) :
    regulationTacitlyApproved o false 61 = true := by
  cases o <;> simp [regulationTacitlyApproved, approvalPeriodStart] <;> omega

/-! ## Base XXXI: contractual fines -/

/-- Source: DLR 17/2014/M [anexo] art. Base XXXI n.os 1 e 4 (vigor 1900-01-01). Minimum contractual fine in cents: 50 000 € updated by the Madeira CPI (cumulative factor in milli-percent, 100000 = no update), exact in units of 10⁻⁵ cent. -/
def minFine (cpiFactor : Rate) : Int := scaled 5000000 cpiFactor

/-- Source: DLR 17/2014/M [anexo] art. Base XXXI n.º 1 (vigor 1900-01-01). A contractual fine is admissible if not below the (updated) minimum; no maximum is stated. -/
def fineAdmissible (cpiFactor : Rate) (amount : Cents) : Bool := decide (minFine cpiFactor ≤ amount * 100000)

theorem baseXXXI_min_fine_exceeds_max_coima :
    (coimaFrame .collective).2 * 100000 < minFine 100000 := by decide

/-! ## Base XXXIX: redemption -/

/-- Source: DLR 17/2014/M [anexo] art. Base XXXIX n.os 1 e 2 (vigor 1900-01-01). Reading A: at the notice, one third of the contractual term has run and the takeover is at least 12 months later (months from signature). -/
def redemptionOkA (termMonths noticeMonth takeoverMonth : Nat) (publicInterest : Bool) : Bool :=
  publicInterest && decide (termMonths ≤ 3 * noticeMonth ∧ noticeMonth + 12 ≤ takeoverMonth)

/-- Source: DLR 17/2014/M [anexo] art. Base XXXIX n.os 1 e 2 (vigor 1900-01-01). Reading B: one third of the term has run when the redemption takes effect, with at least 12 months' notice. -/
def redemptionOkB (termMonths noticeMonth takeoverMonth : Nat) (publicInterest : Bool) : Bool :=
  publicInterest && decide (termMonths ≤ 3 * takeoverMonth ∧ noticeMonth + 12 ≤ takeoverMonth)

/-- Source: DLR 17/2014/M [anexo] art. Base XXXIX n.º 5 (vigor 1900-01-01). Redemption compensation (fixed by the independent entity under n.º 3) less debts to the concedente for contractual fines and damages. -/
def redemptionNet (compensation fineDebts damageDebts : Cents) : Cents :=
  compensation - fineDebts - damageDebts

theorem baseXXXIX_earliest_takeover_readings :
    redemptionOkA 360 120 132 true = true ∧ (∀ n, redemptionOkA 360 n 131 true = false) ∧
    redemptionOkB 360 108 120 true = true ∧ (∀ n, redemptionOkB 360 n 119 true = false) := by
  refine ⟨by decide, ?_, by decide, ?_⟩ <;> intro n <;> simp [redemptionOkA, redemptionOkB] <;> omega

end Law.Acts.DLR_17_2014_M.P007
