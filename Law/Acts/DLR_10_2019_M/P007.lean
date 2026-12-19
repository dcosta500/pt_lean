import Law.Common
import Law.Coimas.Frames

/-!
# DLR 10/2019/M, batch 007: ARM, S. A. — concession of the Madeira water and waste system

## Articles formalized
* art. 9 n.º 3 and Base IV (duration): 30 years from the contract, renewable up to 20 more; at most 50 years.
* art. 13 n.º 1 c) iii)–vi), d) (ARM opinions and authorisations): the protection strips (30 m / 100 m / 10 m) and
  the groundwater-abstraction perimeters (60 m below 500 m³/day, 500 m from 500 m³/day).
* art. 19 n.º 2 (approvals by the concedente): budgets, regulations, tariffs only when not coherent with the
  economic-financial study, multi-year plans covering at least five years.
* art. 20 n.ºs 1, 3–7 (staff): transfer of private-law and mobility staff, the Valor Ambiente company agreement
  (earlier of its own term and 36 months from incorporation), return of public-origin staff at the end.
* art. 22 (contraordenações): the 24 offences, frames 3,74–3 740 € (natural) / 4 480–44 800 € (legal person), the
  halved maxima for attempt and negligence.
* art. 24 (instruction and decision; destination of the coimas): decision by the concedente for art. 22 n.º 1
  a), b), e), f), otherwise ARM; 50 % / 50 % split.
* Base VIII (property, reversion, option of the municipalities): who owns, n.º 4 lease-term cap, the n.º 6
  compensation basis, the n.º 7/9/10 option timeline and the fallback reversion to the Region.
* Base XXII (approval of construction projects): exemption for projects in the investment plan, 60-day tacit
  approval subject to special-procedure periods.
* Base XXIX (operating regulations): 30-day opinions, 30-day tacit approval.
* Base XXXI (contractual fines): minimum 50 000 € graded by gravity, imposed by the concedente.
* Base XXXIX (resgate): only after one third of the contract term, with at least one year's notice; possession one
  year after notice; compensation net of fines and damages owed to the concedente.

## Modelling choices and readings
* Periods in years/months are month counts from the contract signature (`Nat`); day periods are day indices.
* Art. 13 c) v)/vi): "inferiores a 500 m3/dia" / "superiores ou igual a 500 m3/dia", flow in m³/day (`Nat`).
* Art. 22: amounts in cents. "consoante se trate de pessoa singular ou coletiva" pairs the first frame with natural
  persons. n.º 2 halves only the maxima ("até metade dos montantes máximos"); the minimum is unchanged.
* Art. 24 n.º 2: the 50 % shares are computed exactly (in half-cents, i.e. on `2 * amount`).
* Base VIII n.º 7 "no prazo de dezoito meses antes do termo" is read as "at the latest 18 months before the term"
  (reading A). Under reading A the municipalities' 6-month window closes at least 11 months before the term if receipt follows notice within a month
  (`optionWindow_before_term`). The other reading (any time within the last 18 months) lets the window run past
  the term (`readingB_window_can_pass_term`); see notes.
* Base XXXIX "um terço do prazo contratual" is taken on the current contract term in months (360 for the initial
  term); a renewal lengthens it. Judgment inputs ("motivos de interesse público", gravity) are `Bool`/inputs.

## Findings
None.

## Notes (not findings)
* The art. 22 frames are the RGCO art. 17 defaults rounded down to whole euros (3 740 ≤ 3 740,98; 44 800 ≤ 44 891,81),
  so both lie within the RGCO general frame (`art22_within_rgco`); the halved maxima of n.º 2 (1 870 € / 22 400 €)
  do not exceed RGCO art. 17 n.º 3 either (`art22_neg_within_rgco`). The legal-person minimum (4 480 €) is far above
  the natural-person one (3,74 €), allowed by the "se o contrário não resultar de lei" proviso.
* Art. 13 c) v)–vi): at 500 m³/day the perimeter jumps from 60 m to 500 m (`perimeter_cliff`); the two cases are
  exhaustive and disjoint (`perimeter_total`).
* Art. 16 h) lists "o produto proveniente da aplicação das coimas" as ARM revenue while art. 24 n.º 2 gives 50 % to the
  Region; read together, ARM's revenue is its half. Art. 16 h) also refers to art. 23 e) (payment of the cost of
  correcting the infraction), which matches.
* Base VIII n.º 5 says the assets revert "sem qualquer indemnização" and yet "mediante … o pagamento do valor" of n.º 6;
  the n.º 6 amount is a payment for unforeseen approved investments, not an indemnity. Harmless.
* Base VIII n.º 7 reading B (see above) would leave the n.º 10 fallback ("não exercício do direito de opção")
  undetermined at the term; reading A avoids it, so it is not reported as a finding.
* Base XXXI n.º 4 updates "os limites das multas" by the Madeira CPI, but n.º 1 sets only a minimum (no maximum).
  Base XXXIX n.º 1 does not say whether "prazo contratual" is the initial 30 years or includes a renewal.
* Art. 20 n.ºs 8–11 are revoked; art. 9 n.ºs 1–2, art. 13 n.º 1 a)–b), e)–i) and n.º 2, art. 19 n.º 1, Base VIII
  n.ºs 2–3, 11 are allocations of powers/property with no decidable condition and are only described here.
-/

namespace Law.Acts.DLR_10_2019_M.P007

open Law Law.Coimas

/-! ## Duration (art. 9 n.º 3, Base IV) -/

/-- Source: DLR 10/2019/M [anexo] art. 9 n.º 3 (vigor 1900-01-01). Initial term: 30 years (in months) from signature. -/
def initialTermMonths : Nat := 30 * 12

/-- Source: DLR 10/2019/M [anexo] art. 9 n.º 3 (vigor 1900-01-01). Renewal "até ao limite máximo de 20 anos". -/
def maxRenewalMonths : Nat := 20 * 12

/-- Source: DLR 10/2019/M [anexo] art. Base IV (vigor 1900-01-01). Term of the concession (months from signature,
construction time included) given the renewal agreed under the contract; `none` if the renewal exceeds 20 years. -/
def concessionTerm (renewalMonths : Nat) : Option Nat :=
  if renewalMonths ≤ maxRenewalMonths then some (initialTermMonths + renewalMonths) else none

theorem concessionTerm_le_50y (r t : Nat) (h : concessionTerm r = some t) : t ≤ 50 * 12 := by
  unfold concessionTerm at h
  split at h
  · cases h; unfold initialTermMonths; unfold maxRenewalMonths at *; omega
  · cases h

/-! ## Protection strips and perimeters (art. 13 n.º 1 c), d)) -/

inductive Infra where
  | reservoir | pumpingStation | wastewaterPumping            -- c) iii)
  | waterTreatment | wastewaterTreatment | wasteTreatment | sorting  -- c) iv)
  | mainChannelOffRoad                                       -- d)
  deriving DecidableEq, Repr

/-- Source: DLR 10/2019/M [anexo] art. 13 n.º 1 c) iii), iv), d) (vigor 1900-01-01). Width (m) of the strip, measured
from the outer limits of the infrastructure, in which works need an ARM opinion (c) or prior authorisation (d). -/
def stripWidth : Infra → Nat
  | .reservoir | .pumpingStation | .wastewaterPumping => 30
  | .waterTreatment | .wastewaterTreatment | .wasteTreatment | .sorting => 100
  | .mainChannelOffRoad => 10

/-- Source: DLR 10/2019/M [anexo] art. 13 n.º 1 d) (vigor 1900-01-01). Within 10 m of off-road main channels/collectors,
works or felling/planting of large trees need prior authorisation (not merely an opinion). -/
def needsPriorAuthorisation (i : Infra) (distanceM : Nat) : Bool :=
  i == .mainChannelOffRoad && decide (distanceM ≤ stripWidth i)

/-- Source: DLR 10/2019/M [anexo] art. 13 n.º 1 c) iii), iv) (vigor 1900-01-01). Works within the strip need a
mandatory ARM opinion. -/
def needsOpinionStrip (i : Infra) (distanceM : Nat) : Bool :=
  i != .mainChannelOffRoad && decide (distanceM ≤ stripWidth i)

/-- Source: DLR 10/2019/M [anexo] art. 13 n.º 1 c) v), vi) (vigor 1900-01-01). Perimeter (m) around a groundwater
abstraction for human consumption: 60 m below 500 m³/day maximum daily flow, 500 m from 500 m³/day. -/
def abstractionPerimeter (maxDailyFlowM3 : Nat) : Nat :=
  if maxDailyFlowM3 < 500 then 60 else 500

/-- Source: DLR 10/2019/M [anexo] art. 13 n.º 1 c) v), vi) (vigor 1900-01-01). Works within the perimeter need an
ARM opinion. -/
def needsOpinionAbstraction (maxDailyFlowM3 distanceM : Nat) : Bool :=
  decide (distanceM ≤ abstractionPerimeter maxDailyFlowM3)

theorem perimeter_total (q : Nat) : abstractionPerimeter q = 60 ∨ abstractionPerimeter q = 500 := by
  unfold abstractionPerimeter; split <;> simp

theorem perimeter_cliff : abstractionPerimeter 499 = 60 ∧ abstractionPerimeter 500 = 500 := by decide

theorem perimeter_mono (q q' : Nat) (h : q ≤ q') : abstractionPerimeter q ≤ abstractionPerimeter q' := by
  unfold abstractionPerimeter; split <;> split <;> omega

/-! ## Approvals by the concedente (art. 19 n.º 2) -/

inductive ActKind where
  | budget | tariffs | regulation | multiYearPlan
  deriving DecidableEq, Repr

/-- Source: DLR 10/2019/M [anexo] art. 19 n.º 2 a)–d) (vigor 1900-01-01). Whether an ARM act needs the concedente's
approval: always for budgets, regulations and plans; for tariffs only when not coherent with the economic-financial
study annexed to the contract. -/
def needsConcedenteApproval (k : ActKind) (coherentWithStudy : Bool) : Bool :=
  match k with
  | .tariffs => !coherentWithStudy
  | _ => true

/-- Source: DLR 10/2019/M [anexo] art. 19 n.º 2 d) (vigor 1900-01-01). A multi-year plan must cover at least five years. -/
def planPeriodValid (years : Nat) : Bool := decide (5 ≤ years)

/-! ## Staff (art. 20) -/

inductive OriginEmployer where
  | privateContract   -- n.º 3: contract with IGSERV, IGA, Valor Ambiente, IGH
  | publicMobility    -- n.º 4: public bond, in mobility at those companies
  deriving DecidableEq, Repr

/-- Source: DLR 10/2019/M [anexo] art. 20 n.ºs 3, 4 (vigor 1900-01-01). Both groups transfer to ARM; private staff keep
their bond (n.º 3), public staff keep the mobility regime (n.º 4). Returns "keeps the mobility regime". -/
def transfersKeepingMobility : OriginEmployer → Bool
  | .privateContract => false
  | .publicMobility => true

/-- Source: DLR 10/2019/M [anexo] art. 20 n.º 6 (vigor 1900-01-01). At the end of the concession public-origin staff
return to their service of origin. -/
def returnsToOriginAtEnd (o : OriginEmployer) : Bool := o == .publicMobility

/-- Source: DLR 10/2019/M [anexo] art. 20 n.º 5 (vigor 1900-01-01). Last month (index) in which the Valor Ambiente
company agreement applies: the earlier of its own expiry and 36 months after incorporation into ARM. -/
def agreementEnd (ownExpiry incorporation : Nat) : Nat := min ownExpiry (incorporation + 36)

theorem agreementEnd_le_36 (e i : Nat) : agreementEnd e i ≤ i + 36 := Nat.min_le_right _ _

/-! ## Contraordenações (art. 22) -/

/-- Source: DLR 10/2019/M [anexo] art. 22 n.º 1 a)–x) (vigor 1900-01-01). The 24 offences, by alínea letter. -/
inductive Offence where
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s | t | u | v | w | x
  deriving DecidableEq, Repr

inductive Person where
  | natural | legal
  deriving DecidableEq, Repr

/-- Source: DLR 10/2019/M [anexo] art. 22 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in cents: 3,74–3 740 €
for natural persons, 4 480–44 800 € for legal persons. -/
def frame : Person → Cents × Cents
  | .natural => (374, 374000)
  | .legal => (448000, 4480000)

/-- Source: DLR 10/2019/M [anexo] art. 22 n.º 2 (vigor 1900-01-01). Attempt and negligence: punishable up to half of
the maxima (minimum unchanged). -/
def frameReduced (p : Person) : Cents × Cents := ((frame p).1, (frame p).2 / 2)

/-- Source: DLR 10/2019/M [anexo] art. 22 n.ºs 1, 2 (vigor 1900-01-01). Whether a coima `c` is within the applicable
frame (`reduced` = attempt or negligence). -/
def coimaAdmissible (p : Person) (reduced : Bool) (c : Cents) : Bool :=
  let fr := if reduced then frameReduced p else frame p
  decide (fr.1 ≤ c ∧ c ≤ fr.2)

/-- The reduced frames are non-empty: half the maximum stays above the minimum. -/
theorem reduced_nonempty (p : Person) : (frameReduced p).1 ≤ (frameReduced p).2 := by
  cases p <;> decide

/-- Both frames lie within the RGCO art. 17 n.ºs 1–2 general limits. -/
theorem art22_within_rgco :
    (frame .natural).1 = (rgcoMinNat : Int) ∧ (frame .natural).2 ≤ (rgcoMaxNat : Int) ∧
    (frame .legal).2 ≤ (rgcoMaxLeg : Int) := by decide

/-- The halved maxima lie within the RGCO art. 17 n.º 3 negligence maxima. -/
theorem art22_neg_within_rgco :
    (frameReduced .natural).2 ≤ (rgcoNegMaxNat : Int) ∧ (frameReduced .legal).2 ≤ (rgcoNegMaxLeg : Int) := by
  decide

/-! ## Competence and destination of the coimas (art. 24) -/

inductive Decider where
  | arm | concedente
  deriving DecidableEq, Repr

/-- Source: DLR 10/2019/M [anexo] art. 24 n.º 1 (vigor 1900-01-01). ARM always instructs; it decides too, except for
art. 22 n.º 1 a), b), e), f), decided by the concedente. -/
def decider : Offence → Decider
  | .a | .b | .e | .f => .concedente
  | _ => .arm

/-- Source: DLR 10/2019/M [anexo] art. 24 n.º 2 a), b) (vigor 1900-01-01). Shares (Region, ARM) of a coima of `c` cents,
in half-cents: 50 % each. -/
def coimaSplitHalfCents (c : Cents) : Int × Int := (c, c)

theorem split_exhaustive (c : Cents) : (coimaSplitHalfCents c).1 + (coimaSplitHalfCents c).2 = 2 * c := by
  unfold coimaSplitHalfCents; simp only; omega

/-! ## Property and reversion (Base VIII) -/

/-- Source: DLR 10/2019/M [anexo] art. Base VIII n.º 4 (vigor 1900-01-01). A lease of assets for the concession is
admissible only if the concedente/municipalities keep the step-in right and it does not outlast the concession. -/
def leaseAdmissible (stepInReserved : Bool) (leaseEnd concessionEnd : Nat) : Bool :=
  stepInReserved && decide (leaseEnd ≤ concessionEnd)

/-- Source: DLR 10/2019/M [anexo] art. Base VIII n.º 6 (vigor 1900-01-01). Assets that give ARM a right to payment at
the term: new expansion/modernisation investments not foreseen in the contract, at its cost, approved or imposed by
the concedente. The amount (corrected book value net of tax depreciation and investment subsidies) is an input. -/
def compensableInvestment (notInContract atOwnCost approvedOrImposed : Bool) : Bool :=
  notInContract && atOwnCost && approvedOrImposed

/-- Source: DLR 10/2019/M [anexo] art. Base VIII n.º 7 (vigor 1900-01-01). Reading A: the concedente notifies the
municipalities at the latest 18 months before the term (months). -/
def notificationTimely (notice term : Nat) : Bool := decide (notice + 18 ≤ term)

/-- Source: DLR 10/2019/M [anexo] art. Base VIII n.º 9 (vigor 1900-01-01). Last month for the municipality to send its
option: six months from receipt of the notification. -/
def optionDeadline (receipt : Nat) : Nat := receipt + 6

inductive Recipient where
  | municipality | region
  deriving DecidableEq, Repr

/-- Source: DLR 10/2019/M [anexo] art. Base VIII n.ºs 5, 10 (vigor 1900-01-01). Destination of municipal assets at the
term: the municipality if it exercised the option in time and paid the n.º 6 amount by the term; otherwise the Region
(which then pays the concessionaire within 30 days of the term). -/
def municipalAssetRecipient (receipt optionSent payment term : Nat) : Recipient :=
  if optionSent ≤ optionDeadline receipt ∧ payment ≤ term then .municipality else .region

/-- Source: DLR 10/2019/M [anexo] art. Base VIII n.º 10 (vigor 1900-01-01). Deadline (day index) for the Region's payment
when assets revert to it: thirty days after the term. -/
def regionPaymentDeadline (termDay : Nat) : Nat := termDay + 30

/-- Under reading A (with receipt not before notice and within a month of it), the option window closes at least
11 months before the term. -/
theorem optionWindow_before_term (notice receipt term : Nat) (h : notificationTimely notice term = true)
    (hr : receipt ≤ notice + 1) : optionDeadline receipt + 11 ≤ term := by
  unfold notificationTimely at h; unfold optionDeadline; simp at h; omega

/-- Under reading B (notification any time within the last 18 months), the window can end after the term. -/
theorem readingB_window_can_pass_term : ∃ notice term : Nat,
    term - 18 ≤ notice ∧ notice ≤ term ∧ term < optionDeadline notice := ⟨359, 360, by decide⟩

/-! ## Construction projects (Base XXII) and regulations (Base XXIX) -/

/-- Source: DLR 10/2019/M [anexo] art. Base XXII n.ºs 1, 2 (vigor 1900-01-01). Whether a construction project is
approved by day `today` (days since submission): exempt if already in the investment plan; otherwise approved if
expressly approved, or tacitly once the period (60 days, unless a special procedure sets another) has run without an
express refusal. -/
def projectApproved (inInvestmentPlan expresslyApproved expresslyRefused : Bool)
    (specialPeriod : Option Nat) (today : Nat) : Bool :=
  inInvestmentPlan ||
    (!expresslyRefused && (expresslyApproved || decide (specialPeriod.getD 60 ≤ today)))

/-- Source: DLR 10/2019/M [anexo] art. Base XXIX n.ºs 1–3 (vigor 1900-01-01). Day on which the concedente's tacit
approval of an operating regulation arises: opinions (municipalities or users) are due within 30 days of submission;
after the opinion or the end of that period, approval is tacit after 30 more days. `opinionDay` is the day the
opinion was given, if any. -/
def regulationTacitApprovalDay (opinionDay : Option Nat) : Nat :=
  let start := match opinionDay with
    | some d => min d 30
    | none => 30
  start + 30

theorem regulation_tacit_le_60 (o : Option Nat) : regulationTacitApprovalDay o ≤ 60 := by
  unfold regulationTacitApprovalDay; cases o <;> simp <;> omega

/-! ## Contractual fines (Base XXXI) -/

/-- Source: DLR 10/2019/M [anexo] art. Base XXXI n.ºs 1, 4 (vigor 1900-01-01). Minimum fine for breach of the
concession contract: 50 000 € (cents), updated annually by the Madeira CPI (`cpiFactorMilli`, 1000 = unchanged). -/
def minContractFine (cpiFactorMilli : Nat) : Cents := 5000000 * cpiFactorMilli / 1000

/-- Source: DLR 10/2019/M [anexo] art. Base XXXI n.ºs 1, 2 (vigor 1900-01-01). A fine is admissible if imposed by the
concedente and not below the (updated) minimum; the amount within that is graded by gravity (input). -/
def contractFineAdmissible (byConcedente : Bool) (cpiFactorMilli : Nat) (fine : Cents) : Bool :=
  byConcedente && decide (minContractFine cpiFactorMilli ≤ fine)

/-! ## Resgate (Base XXXIX) -/

/-- Source: DLR 10/2019/M [anexo] art. Base XXXIX n.º 1 (vigor 1900-01-01). The concedente may give notice of resgate
at month `notice` if public-interest grounds exist and at least one third of the contract term has elapsed. -/
def resgateNoticeAllowed (publicInterest : Bool) (contractTermMonths notice : Nat) : Bool :=
  publicInterest && decide (contractTermMonths ≤ 3 * notice)

/-- Source: DLR 10/2019/M [anexo] art. Base XXXIX n.ºs 1, 2 (vigor 1900-01-01). Month in which the concedente (or the
municipalities) take possession: one year after the notice. -/
def resgatePossession (notice : Nat) : Nat := notice + 12

/-- Source: DLR 10/2019/M [anexo] art. Base XXXIX n.ºs 3, 5 (vigor 1900-01-01). Compensation actually due: the amount
fixed by the independent third party, less fines and damages owed to the concedente (floored at zero). -/
def resgateCompensation (fixed finesOwed damagesOwed : Cents) : Cents :=
  max 0 (fixed - finesOwed - damagesOwed)

/-- On the initial 30-year term, the earliest notice is at 10 years and the earliest possession at 11 years. -/
theorem resgate_earliest (pi : Bool) (n : Nat) (h : resgateNoticeAllowed pi initialTermMonths n = true) :
    120 ≤ n ∧ 132 ≤ resgatePossession n := by
  unfold resgateNoticeAllowed initialTermMonths at h; unfold resgatePossession
  simp at h; omega

end Law.Acts.DLR_10_2019_M.P007
