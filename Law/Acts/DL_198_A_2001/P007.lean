import Law.Common
import Law.Prazos.Counting

/-!
# DL 198-A/2001 — Bases of the concession for the environmental recovery of degraded mining areas, batch 007

## Articles formalized ([anexo])
Base V (10-year term, renewable), Base XI (what needs the grantor's approval; who exercises the grantor's powers),
Base XIII (annual accounts by the end of the 1st semester of the following year), Base XIV (caução = 1 % of the
annual budget, recourse without court decision, one-month replenishment, release one year after the end),
Base XV (IGM opinion deemed favourable after 30 days; concessionaire abstains when the mining-rights holder
assumes the plan), Base XIX (project approval deemed granted after 60 days), Base XX (contractual fines between
500 000$00 and 9 000 000$00, CPI update, draw on the caução after 30 days), Base XXVI (rescue: one-year notice,
indemnity set-off against fines and damages).

## Modelling choices and readings
* Fine limits are kept in escudos (`$00`), the unit of the text; the annual CPI update (n.º 4) is a ratio
  `num/den` given as input (floor division). No euro conversion is applied (not in the article).
* Caução: 1 % = 1000 milli-percent of the annual budget, exact via `Law.scaled` (units of 10⁻⁵ cent).
* "Anos"/"mês" counted with `Law.Prazos.addMonths` (CC 279 c)). The 30- and 60-day tacit periods are given as
  days elapsed (the counting regime — calendar or business days — is not stated in the bases; caller's input).
* Base XXVI n.º 4 set-off: indemnity minus debts; a negative balance is a residual debt of the concessionaire.
* Judgment calls ("interesse público o justifique", gravity of the breach) are Bool / input parameters.

## Findings
* Competence for contractual fines: depends on the reading. Base XI n.º 2 (wording in force
  2005-03-14) says that the grantor's powers «referidos nas presentes bases» are «exercidos
  conjuntamente pelos membros do Governo responsáveis pelas áreas da economia, das finanças e do
  ambiente». Base XX n.º 1 has the fines applied «pelo concedente», but n.º 2, never amended,
  gives them to the «Ministros da Economia e do Ambiente e do Ordenamento do Território». If
  Base XI n.º 2, which is later, covers every power of the grantor in the bases, a fine without
  the Finance minister meets Base XX n.º 2 and not Base XI n.º 2
  (`jointlyValid_fineMinistersXX_not_grantorMinistersXI`), and so for Base XIV n.º 2 (caução) and
  Base XXVI n.os 2 and 3 (rescue). If Base XX n.º 2 is a special rule, it still gives the fines to
  its two ministers and there is no conflict. No rule of the act says which prevails.

## Notes (not findings)
* Base XIX cites approval «nos termos referidos nas bases XI e XII»: Base XII is revoked in the DB and Base XI
  (2005 wording) no longer mentions projects. The 60-day tacit approval still reads as applying to recovery
  projects (Base XV n.º 1 speaks of their approval), so the stale reference changes no rule.
* Base XIV n.º 2 lets the caução be drawn as soon as a fine is unpaid or contested; Base XX n.º 5 says unpaid
  fines «podem» be drawn after 30 days. XX n.º 5 is permissive, not exclusive, so there is no conflict; the
  theorem `caucao_draw_before_30_days` only records that the 30-day window does not protect a contesting
  concessionaire.
* Base XIII n.º 3 names the Ministers of Economy and of Environment as addressees (not a competence rule).

## Left out
* The IGM's/DRAOT's inspection powers (XIII n.º 1-2), use of the mineral public domain (XV n.º 1),
  Base XV n.º 2's prior opinion as such (a procedural condition, encoded only as
  `interventionAllowed`).
-/

namespace Law.Acts.DL_198_A_2001.P007

open Law Law.Prazos

/-! ## Base V — term -/

/-- Source: DL 198-A/2001 [anexo] art. Base V (vigor 1900-01-01). The concession lasts 10 years from the
signing of the contract. -/
def concessionEnd (signed : Date) : Date := addMonths signed 120

/-- Source: DL 198-A/2001 [anexo] art. Base V (vigor 1900-01-01). Renewal is possible only if the public
interest justifies it. -/
def renewable (publicInterest : Bool) : Bool := publicInterest

/-! ## Base XI — grantor's approval and who exercises the powers -/

/-- Source: DL 198-A/2001 [anexo] art. Base XI n.º 1 a) (vigor 2005-03-14). Multi-year activity and financial
plans submitted for approval must cover at least three years. -/
def planPeriodOk (years : Nat) : Bool := decide (3 ≤ years)

/-- An update of an annual budget, described by its effects. -/
structure BudgetUpdate where
  reducesForecastResults : Bool
  increasesExpenses : Bool
  increasesFinancingNeed : Bool

/-- Source: DL 198-A/2001 [anexo] art. Base XI n.º 1 b) (vigor 2005-03-14). Annual budgets always need approval;
an update needs it only if it reduces forecast results, increases expenses or increases the financing need. -/
def updateNeedsApproval (u : BudgetUpdate) : Bool :=
  u.reducesForecastResults || u.increasesExpenses || u.increasesFinancingNeed

inductive Minister | economy | finance | environment
  deriving DecidableEq, Repr

/-- Source: DL 198-A/2001 [anexo] art. Base XI n.º 2 (vigor 2005-03-14). The grantor's powers in the bases are
exercised jointly by the ministers of economy, finance and environment. -/
def grantorMinistersXI : List Minister := [.economy, .finance, .environment]

/-- Source: DL 198-A/2001 [anexo] art. Base XX n.º 2 (vigor 1900-01-01). Contractual fines are applied by the
Ministers of Economy and of Environment. -/
def fineMinistersXX : List Minister := [.economy, .environment]

/-- A joint act is valid when every required minister signs. -/
def jointlyValid (required signers : List Minister) : Bool := required.all (signers.contains ·)

/-- A fine signed by Economy and Environment satisfies Base XX n.º 2 but not Base XI n.º 2. A
conflict only if Base XI n.º 2 also covers the fines; if Base XX n.º 2 is a special rule, its two
ministers are enough. -/
theorem jointlyValid_fineMinistersXX_not_grantorMinistersXI :
    jointlyValid fineMinistersXX [.economy, .environment] = true ∧
    jointlyValid grantorMinistersXI [.economy, .environment] = false := by decide

/-! ## Base XIII — annual accounts -/

/-- Source: DL 198-A/2001 [anexo] art. Base XIII n.º 3 (vigor 1900-01-01). Accounting documents for exercise
`y` are due by the end of the 1st semester of the following year (30 June of `y+1`). -/
def accountsDeadline (y : Nat) : Date := ⟨y + 1, 6, 30⟩

/-- Source: DL 198-A/2001 [anexo] art. Base XIII n.º 3 (vigor 1900-01-01). Timely and compliant delivery:
by the deadline and certified by an auditor accepted by the grantor. -/
def accountsCompliant (y : Nat) (sent : Date) (certifiedByAcceptedAuditor : Bool) : Bool :=
  decide (sent ≤ accountsDeadline y) && certifiedByAcceptedAuditor

/-! ## Base XIV — caução -/

/-- Source: DL 198-A/2001 [anexo] art. Base XIV n.º 1 (vigor 1900-01-01). The caução corresponds to 1 % of
the annual budget (exact, units of 10⁻⁵ cent). -/
def caucaoScaled (annualBudget : Cents) : Int := scaled annualBudget 1000

/-- Source: DL 198-A/2001 [anexo] art. Base XIV n.º 2 (vigor 1900-01-01). The caução may be drawn, without
court decision, by ministerial order, when a contractual fine is unpaid or contested. -/
def caucaoMayBeDrawn (finePaid contested ministerialOrder : Bool) : Bool :=
  (!finePaid || contested) && ministerialOrder

/-- Source: DL 198-A/2001 [anexo] art. Base XIV n.º 3 (vigor 1900-01-01). A caução given by deposit must be
replenished within one month of the date it was used. -/
def replenishDeadline (used : Date) : Date := addMonths used 1

/-- Source: DL 198-A/2001 [anexo] art. Base XIV n.º 4 (vigor 1900-01-01). The caução may be released only after
one year has run from the end of the concession. -/
def caucaoReleasable (concessionEnded today : Date) : Bool := decide (addMonths concessionEnded 12 < today)

/-! ## Base XV — IGM opinion, plan assumed by the mining-rights holder -/

/-- Source: DL 198-A/2001 [anexo] art. Base XV n.º 3 (vigor 1900-01-01). The IGM opinion is deemed favourable
if not issued within 30 days of the (complete) request entering the IGM. -/
def opinionFavourable (issued : Option Bool) (daysElapsed : Nat) : Bool :=
  match issued with
  | some v => v
  | none => decide (30 < daysElapsed)

/-- Source: DL 198-A/2001 [anexo] art. Base XV n.º 2 (vigor 1900-01-01). An intervention in an area under
mining rights granted under DL 90/90 needs a prior favourable IGM opinion. -/
def interventionAllowed (inMiningRightsArea : Bool) (issued : Option Bool) (daysElapsed : Nat) : Bool :=
  !inMiningRightsArea || opinionFavourable issued daysElapsed

/-- Source: DL 198-A/2001 [anexo] art. Base XV n.º 4 (vigor 1900-01-01). The concessionaire abstains from
executing a recovery plan assumed, with IGM approval, by the mining-rights holder. -/
def concessionaireExecutes (assumedByHolder igmApproved : Bool) : Bool := !(assumedByHolder && igmApproved)

/-! ## Base XIX — tacit approval of projects -/

/-- Source: DL 198-A/2001 [anexo] art. Base XIX (vigor 1900-01-01). Approval of a project is deemed granted
unless expressly refused within 60 days (special procedural periods prevail, `specialPeriod`). -/
def projectApproved (expressDecision : Option Bool) (daysElapsed : Nat) (specialPeriod : Option Nat) : Bool :=
  match expressDecision with
  | some v => v
  | none => decide (specialPeriod.getD 60 < daysElapsed)

/-! ## Base XX — contractual fines -/

/-- Source: DL 198-A/2001 [anexo] art. Base XX n.º 1 (vigor 1900-01-01). Minimum fine, in escudos. -/
def fineMinEsc : Nat := 500000
/-- Source: DL 198-A/2001 [anexo] art. Base XX n.º 1 (vigor 1900-01-01). Maximum fine, in escudos. -/
def fineMaxEsc : Nat := 9000000

/-- Source: DL 198-A/2001 [anexo] art. Base XX n.º 4 (vigor 1900-01-01). Limits updated by the CPI ratio
`num/den` (cumulative index, input). -/
def updated (limit num den : Nat) : Nat := limit * num / den

/-- Source: DL 198-A/2001 [anexo] art. Base XX n.º 1, n.º 4 (vigor 1900-01-01). A fine (escudos) is within the
CPI-updated frame. -/
def fineInFrame (fine num den : Nat) : Bool :=
  decide (updated fineMinEsc num den ≤ fine ∧ fine ≤ updated fineMaxEsc num den)

/-- The updated frame is never empty, whatever the index. -/
theorem frame_nonempty (num den : Nat) : updated fineMinEsc num den ≤ updated fineMaxEsc num den := by
  unfold updated fineMinEsc fineMaxEsc
  exact Nat.div_le_div_right (Nat.mul_le_mul_right _ (by decide))

/-- Source: DL 198-A/2001 [anexo] art. Base XX n.º 5 (vigor 1900-01-01). A fine not paid voluntarily within
30 days of notification may be drawn from the caução. -/
def fineDrawableXX (paid : Bool) (notified today : Date) : Bool :=
  !paid && decide (notified.addDays 30 < today)

/-- Note: Base XIV n.º 2 allows drawing a contested fine on the very day of notification, when Base XX n.º 5
would not yet allow it. -/
theorem caucao_draw_before_30_days :
    caucaoMayBeDrawn false true true = true ∧
    fineDrawableXX false ⟨2025, 3, 3⟩ ⟨2025, 3, 3⟩ = false ∧
    fineDrawableXX false ⟨2025, 3, 3⟩ ⟨2025, 4, 3⟩ = true := by decide

/-! ## Base XXVI — rescue -/

/-- Source: DL 198-A/2001 [anexo] art. Base XXVI n.º 1, n.º 2 (vigor 1900-01-01). Rescue needs public
interest and one year's notice by registered letter; the ministers take possession one year after notice. -/
def rescuePossessionDate (noticeReceived : Date) : Date := addMonths noticeReceived 12

/-- Source: DL 198-A/2001 [anexo] art. Base XXVI n.º 1, n.º 2 (vigor 1900-01-01). Possession may be taken
when public interest justifies it, notice was given by registered letter with receipt, and the year has run. -/
def rescueMayTakePossession (publicInterest registeredLetter : Bool) (noticeReceived today : Date) : Bool :=
  publicInterest && registeredLetter && decide (rescuePossessionDate noticeReceived ≤ today)

/-- Source: DL 198-A/2001 [anexo] art. Base XXVI n.º 3, n.º 4 (vigor 1900-01-01). The indemnity (set by an
independent third party, input) is set off against debts to the grantor for fines and damages; a negative
result is a residual debt of the concessionaire. -/
def rescueBalance (indemnity fineDebts damageDebts : Cents) : Cents := indemnity - fineDebts - damageDebts

theorem rescueBalance_le (i f d : Cents) (hf : 0 ≤ f) (hd : 0 ≤ d) : rescueBalance i f d ≤ i := by
  unfold rescueBalance Cents at *; omega

end Law.Acts.DL_198_A_2001.P007
