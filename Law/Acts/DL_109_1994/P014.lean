import Law.Common
import Law.Coimas.Frames

/-!
# DL 109/94 (petroleum prospection, research, development and production) — arts. 68, 74, 77, 84

## Formalized
* art. 68 (contra-ordenações): the nine escudo frames of n.º 1 a)–i); negligence (n.º 3) with the
  RGCO art. 17 n.º 4 halving of the maximum (reused from `Law.Coimas.Frames.n4Allows`); the automatic
  proportional update of n.º 2 (new/old RGCO limit as parameters); the 60 % / 40 % split of n.º 6.
  Offence d) ("falta de prestação das cauções … dentro dos prazos previstos no artigo 74.º") and e)
  (late annual plans, arts. 31 and 40 n.º 1) are wired to the deadlines they refer to.
* art. 74 (cauções): validity of the caução provisória (n.ºs 1–2), amount and validity of the caução of
  the licença de avaliação prévia (n.º 5), annual concession cauções (n.ºs 6–7), admissible forms and
  the declaration needed for guarantees/insurance (n.ºs 8–9), extinction (n.º 10), replacement within
  30 days of use (n.º 11).
* art. 77 (association / transfer of position need prior ministerial authorisation; transfer of
  shares > 50 % of capital is equated to a transfer of position).
* art. 84 (deep offshore zone beyond the 200 m bathymetric line): which limits of arts. 19, 22, 35, 36
  and 41 are lifted while the specific regulation is not published. The lifted limits are defined
  locally from those articles (each with its own Source line).

## Modelling choices / readings
* Escudo amounts are natural numbers of escudos (as in `Law.Coimas.Frames`). Dates are compared via
  `Date.toDays`. "Um ano" (art. 74 n.º 2) is the same calendar day of the next year.
* Art. 68 n.º 3 does not say how negligence is punished; we apply RGCO art. 17 n.º 4 (maximum halved,
  minimum unchanged). Under that reading the negligent frame of f) collapses to exactly 3 000 000$
  (`neg_f_pinned`); all nine negligent frames are non-empty (`neg_frames_nonempty`).
* Art. 68 n.º 2: updated amount = base × newLimit / oldLimit, floored (the text gives no rounding).
* Art. 68 n.º 6: the State share is floor(60 %), the GPEP receives the remainder.
* Art. 74 n.º 7 ("prestadas simultaneamente com a apresentação dos planos anuais") read as a deadline
  equal to the date the plan is *actually* presented; theorem `late_plan_caucao_reading` shows that
  under the alternative reading (the plan's art. 31 deadline) a caução delivered together with a late
  plan would also be an offence d). Not a finding: both readings are open, e) catches the late plan.

## Notes (not findings)
* Art. 84 n.º 2 b) lists four prazos ("inicial", "de produção", "para restituição de áreas", "para
  demarcação") against three articles "respectivamente" (22.º, 36.º, 41.º): art. 22 holds both the
  initial and the production term (n.ºs 1–5). A drafting slip with no effect on the rule.
* Art. 84 b) lifting the art. 41 demarcation term overlaps art. 41 n.º 2, which already lets the GPEP
  extend it when technically justified; for deep concessions no authorisation is then needed.
* Art. 77 n.º 2 speaks of "a transmissão … das respectivas quotas ou acções que representem mais de
  50 %": exactly 50 % is not caught, and read per transfer, successive transfers each ≤ 50 % are not
  either (`split_transfer_escapes`). Whether transfers aggregate is interpretive; recorded as a note.
* No entry-into-force article of DL 109/94 is in the DB, so art. 83 (90-day term for the portaria)
  is triaged as spent.

## Left out
* Art. 68 n.ºs 4–5 (non-exoneration, GPEP competence) and art. 74 n.ºs 3–4 (amount fixed by the GPEP,
  scope of the caução) carry no computation beyond what is modelled.
-/

namespace Law.Acts.DL_109_1994.P014

open Law

/-! ## Art. 68 — coima frames -/

/-- The nine offences of art. 68 n.º 1. -/
inductive Offence
  | a_noPlans          -- activities without approved plans and projects
  | b_refuseInfo       -- refusal to deliver information requested by the GPEP
  | c_confidentiality  -- breach of art. 67 n.º 1
  | d_caucao           -- cauções not provided within the art. 74 deadlines
  | e_latePlans        -- plans of arts. 31 and 40 n.º 1 not delivered in time
  | f_art42            -- breach of art. 42 (production before plan approval)
  | g_art43            -- breach of art. 43 (daily measurement and record)
  | h_safety           -- preventive measures of arts. 70 n.º 2 / 71 n.º 2 not adopted
  | i_fees             -- fees and charges not paid in time
  deriving DecidableEq, Repr

def allOffences : List Offence :=
  [.a_noPlans, .b_refuseInfo, .c_confidentiality, .d_caucao, .e_latePlans, .f_art42, .g_art43,
   .h_safety, .i_fees]

/-- Source: DL 109/1994 [corpo] art. 68 n.º 1 (vigor 1900-01-01). Coima frame (min, max) in escudos per alínea a)–i). -/
def frame : Offence → Nat × Nat
  | .a_noPlans => (500000, 6000000)
  | .b_refuseInfo => (500000, 6000000)
  | .c_confidentiality => (2000000, 6000000)
  | .d_caucao => (100000, 2500000)
  | .e_latePlans => (1000000, 3000000)
  | .f_art42 => (3000000, 6000000)
  | .g_art43 => (2000000, 6000000)
  | .h_safety => (2000000, 6000000)
  | .i_fees => (100000, 1000000)

/-- Source: DL 109/1994 [corpo] art. 68 n.º 3 (vigor 1900-01-01). "A negligência é punível": an intentional
coima must lie in the frame; a negligent one keeps the minimum and, since the article does not
distinguish the maximum, is capped at half of it (RGCO art. 17 n.º 4, `Law.Coimas.n4Allows`). -/
def coimaAllowed (o : Offence) (negligent : Bool) (c : Nat) : Prop :=
  (frame o).1 ≤ c ∧ (if negligent then Law.Coimas.n4Allows (frame o).2 c else c ≤ (frame o).2)

instance (o : Offence) (n : Bool) (c : Nat) : Decidable (coimaAllowed o n c) := by
  unfold coimaAllowed Law.Coimas.n4Allows; cases n <;> infer_instance

/-- Every frame is well ordered and every negligent frame is non-empty. -/
theorem neg_frames_nonempty :
    allOffences.all (fun o => decide ((frame o).1 ≤ (frame o).2 ∧ 2 * (frame o).1 ≤ (frame o).2)) = true := by
  decide

/-- Under the RGCO halving reading, the negligent frame of f) collapses to one amount: 3 000 000$. -/
theorem neg_f_pinned (c : Nat) : coimaAllowed .f_art42 true c ↔ c = 3000000 := by
  simp only [coimaAllowed, frame, Law.Coimas.n4Allows, if_true]; omega

/-- f) is the only offence whose negligent frame is a single point. -/
theorem neg_pinned_only_f :
    allOffences.filter (fun o => 2 * (frame o).1 == (frame o).2) = [.f_art42] := by decide

/-- Source: DL 109/1994 [corpo] art. 68 n.º 2 (vigor 1900-01-01). Amounts are "automaticamente alterados na proporção"
of updates to the RGCO limits: `base × newLimit / oldLimit` (floored; limits are parameters). -/
def updated (base newLimit oldLimit : Nat) : Nat := base * newLimit / oldLimit

/-- The proportional update preserves the order of every frame. -/
theorem updated_preserves_frame (lo hi n o : Nat) (h : lo ≤ hi) : updated lo n o ≤ updated hi n o :=
  Nat.div_le_div_right (Nat.mul_le_mul_right n h)

/-- Source: DL 109/1994 [corpo] art. 68 n.º 6 (vigor 1900-01-01). 60 % of the coima is State revenue (floored). -/
def stateShare (c : Nat) : Nat := c * 60 / 100
/-- Source: DL 109/1994 [corpo] art. 68 n.º 6 (vigor 1900-01-01). 40 % is GPEP revenue (remainder after the State share). -/
def gpepShare (c : Nat) : Nat := c - stateShare c

theorem shares_sum (c : Nat) : stateShare c + gpepShare c = c := by
  unfold gpepShare stateShare; omega

/-- For whole multiples of 5 escudos the split is exact 3:2. -/
theorem shares_exact (k : Nat) : stateShare (5 * k) = 3 * k ∧ gpepShare (5 * k) = 2 * k := by
  unfold gpepShare stateShare; omega

/-! ## Art. 31 (deadline referred to by art. 68 e) and art. 74 n.º 7) -/

/-- Source: DL 109/1994 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Annual plan for year `y`: due "até ao final do mês de
Outubro do ano anterior"; n.º 2: the first plan within 60 days of the contract signature. Applied to
development/production plans by art. 40 n.º 1. Result in days (`Date.toDays`). -/
def planDeadline (first : Bool) (signature : Date) (y : Nat) : Nat :=
  if first then signature.toDays + 60 else (Date.toDays ⟨y - 1, 10, 31⟩)

/-- Source: DL 109/1994 [corpo] art. 68 n.º 1 e) (vigor 1900-01-01). Offence e): plan not delivered (`none`) or
delivered after the art. 31 deadline. -/
def offenceE (first : Bool) (signature : Date) (y : Nat) (delivered : Option Nat) : Bool :=
  match delivered with
  | none => true
  | some t => decide (planDeadline first signature y < t)

/-! ## Art. 74 — cauções -/

/-- Same calendar day one year later (art. 74 n.º 2 "um ano"). -/
def oneYearLater (d : Date) : Date := ⟨d.y + 1, d.m, d.d⟩

/-- Source: DL 109/1994 [corpo] art. 74 n.º 1 (vigor 1900-01-01). The provisional caução must be kept "até 60 dias após
a decisão ministerial", but (n.º 2) never for more than one year from its provision. Days. -/
def provisionalRequiredUntil (provided decision : Date) : Nat :=
  min (decision.toDays + 60) (oneYearLater provided).toDays

/-- n.º 2 binds exactly when the decision comes later than one year minus 60 days after provision. -/
theorem provisional_cap_binds (provided decision : Date) :
    provisionalRequiredUntil provided decision < decision.toDays + 60 ↔
      (oneYearLater provided).toDays < decision.toDays + 60 := by
  unfold provisionalRequiredUntil; omega

/-- Source: DL 109/1994 [corpo] art. 74 n.º 5 (vigor 1900-01-01). Caução of the licença de avaliação prévia:
50 % of the budgeted works (cents, floored at odd cents). -/
def licenceCaucaoAmount (budget : Nat) : Nat := budget / 2

/-- Source: DL 109/1994 [corpo] art. 74 n.º 5 (vigor 1900-01-01). Its validity: the licence term plus 60 days (days). -/
def licenceCaucaoUntil (licenceEnd : Date) : Nat := licenceEnd.toDays + 60

/-- Source: DL 109/1994 [corpo] art. 74 n.º 6 (vigor 1900-01-01). During the initial term, the concession caução is
annual and equals 50 % of the budget of the art. 31 annual plan; outside it this rule sets no amount. -/
def concessionCaucaoAmount (inInitialTerm : Bool) (planBudget : Nat) : Option Nat :=
  if inInitialTerm then some (planBudget / 2) else none

/-- Admissible forms of caução. -/
inductive Form | deposit | bankGuarantee | insurance
  deriving DecidableEq, Repr

/-- Source: DL 109/1994 [corpo] art. 74 n.º 9 (vigor 1900-01-01). With n.º 8 (in favour of the GPEP, by deposit,
bank guarantee or insurance): a guarantee or insurance is valid only with the issuer's declaration of
immediate and unconditional payment up to its value. -/
def formValid (inFavourOfGPEP : Bool) (f : Form) (unconditionalDeclaration : Bool) : Bool :=
  inFavourOfGPEP && (match f with
    | .deposit => true
    | .bankGuarantee | .insurance => unconditionalDeclaration)

/-- Source: DL 109/1994 [corpo] art. 74 n.º 10 (vigor 1900-01-01). A caução is still in force at day `t` if within
its validity, or if it must be renewed/replaced and the renewal/replacement has not been issued. -/
def inForce (validUntil t : Nat) (mustRenew renewalIssued : Bool) : Bool :=
  decide (t ≤ validUntil) || (mustRenew && !renewalIssued)

/-- Source: DL 109/1994 [corpo] art. 74 n.º 11 (vigor 1900-01-01). After (partial) use, a replacement of identical
amount is due within 30 days of the use. -/
def replacementDeadline (useDay : Nat) : Nat := useDay + 30

/-- Source: DL 109/1994 [corpo] art. 74 n.º 11 (vigor 1900-01-01). The replacement complies iff same amount and on time. -/
def replacementOk (useDay usedAmount : Nat) (newAmount : Nat) (provided : Option Nat) : Bool :=
  newAmount == usedAmount && (match provided with | some t => decide (t ≤ replacementDeadline useDay) | none => false)

/-- Which art. 74 caução is in question for art. 68 d). -/
inductive CaucaoDue
  | annual (planPresented : Option Nat)   -- n.º 7: simultaneous with the plan
  | replacement (useDay : Nat)            -- n.º 11: within 30 days of use

/-- Source: DL 109/1994 [corpo] art. 74 n.º 7 (vigor 1900-01-01). Deadline of a due caução (days): the day the annual
plan is presented (n.º 7), or 30 days after use (n.º 11); `none` if no deadline has started. -/
def caucaoDeadline : CaucaoDue → Option Nat
  | .annual p => p
  | .replacement u => some (replacementDeadline u)

/-- Source: DL 109/1994 [corpo] art. 68 n.º 1 d) (vigor 1900-01-01). Offence d): the caução is not provided by its
art. 74 deadline (checked at day `now`). -/
def offenceD (due : CaucaoDue) (provided : Option Nat) (now : Nat) : Bool :=
  match caucaoDeadline due with
  | none => false
  | some dl => match provided with
    | some t => decide (dl < t)
    | none => decide (dl < now)

/-- Reading check: a caução delivered together with a late annual plan is no offence d) under the
"actual presentation" reading of n.º 7, but would be one if the deadline were the art. 31 deadline;
the plan itself is then an offence e) either way. -/
theorem late_plan_caucao_reading (sig : Date) (y t : Nat) (hlate : planDeadline false sig y < t) :
    offenceD (.annual (some t)) (some t) t = false ∧
    offenceD (.annual (some (planDeadline false sig y))) (some t) t = true ∧
    offenceE false sig y (some t) = true := by
  simp [offenceD, caucaoDeadline, offenceE, hlate, Nat.lt_irrefl]

/-! ## Art. 77 — association and transfer of position -/

/-- Operations of a licensee / concessionaire. -/
inductive Op
  | association            -- "participação não societária de interesses" with third parties
  | positionTransfer
  | shareTransfer (milliPct : Nat)   -- shares/quotas transferred, in thousandths of a percent of capital
  deriving DecidableEq, Repr

/-- Source: DL 109/1994 [corpo] art. 77 n.º 2 (vigor 1900-01-01). A share transfer is equated to a transfer of
position iff it represents "mais de 50 %" of the share capital. -/
def equatedToTransfer : Op → Bool
  | .shareTransfer p => decide (50000 < p)
  | .positionTransfer => true
  | .association => false

/-- Source: DL 109/1994 [corpo] art. 77 n.º 1 (vigor 1900-01-01). The operation is lawful iff it needs no
authorisation, or prior ministerial authorisation was given. -/
def lawful (op : Op) (priorAuthorisation : Bool) : Bool :=
  let needs := match op with
    | .association => true
    | _ => equatedToTransfer op
  !needs || priorAuthorisation

/-- Exactly 50 % is not caught; neither are, read per transfer, two transfers of 30 % each (60 % in
total). -/
theorem split_transfer_escapes :
    lawful (.shareTransfer 50000) false = true ∧
    lawful (.shareTransfer 30000) false = true ∧ lawful (.shareTransfer 60000) false = false := by
  decide

/-! ## Art. 84 — deep offshore zone: limits lifted -/

/-- Source: DL 109/1994 [corpo] art. 19 n.º 2 (vigor 1900-01-01). The initial concession area may not exceed 16 lotes. -/
def maxLots : Nat := 16
/-- Source: DL 109/1994 [corpo] art. 22 n.º 1 (vigor 1900-01-01). Initial term: eight years (n.º 2: two one-year extensions). -/
def initialYears : Nat := 8
/-- Source: DL 109/1994 [corpo] art. 22 n.º 2 (vigor 1900-01-01). At most two one-year extensions of the initial term. -/
def maxInitialExtensions : Nat := 2
/-- Source: DL 109/1994 [corpo] art. 22 n.º 3 (vigor 1900-01-01). Production term: 25 years. -/
def productionYears : Nat := 25
/-- Source: DL 109/1994 [corpo] art. 22 n.º 5 (vigor 1900-01-01). Production term extensions up to 15 years in total. -/
def maxProductionExt : Nat := 15
/-- Source: DL 109/1994 [corpo] art. 35 n.º 2 (vigor 1900-01-01). At least one sondagem per block per year, from year 4. -/
def minSoundingsPerBlockYear : Nat := 1
/-- Source: DL 109/1994 [corpo] art. 36 n.º 1 (vigor 1994-05-31). Restitute at least 50 % of the area (n.º 2: again 50 %). -/
def minRestitutionPct : Nat := 50
/-- Source: DL 109/1994 [corpo] art. 41 n.º 1 (vigor 1900-01-01). Demarcation within five years of plan approval
(n.º 2: GPEP may extend when technically justifiable). -/
def demarcationYears : Nat := 5

/-- Terms of a concession, as proposed in a contract. -/
structure Terms where
  lots : Nat
  initialTerm : Nat          -- years, including extensions
  productionTerm : Nat       -- years, including extensions
  restitutionPct : Nat       -- smallest restitution percentage, at each restitution
  demarcationTerm : Nat      -- years
  gpepDemarcationExt : Bool  -- art. 41 n.º 2 authorisation
  soundingsPerBlockYear : Nat
  deriving Repr

/-- The general limits of arts. 19, 22, 35, 36 and 41. -/
def generalOk (t : Terms) : Bool :=
  decide (t.lots ≤ maxLots) &&
  decide (t.initialTerm ≤ initialYears + maxInitialExtensions) &&
  decide (t.productionTerm ≤ productionYears + maxProductionExt) &&
  decide (minRestitutionPct ≤ t.restitutionPct) &&
  (decide (t.demarcationTerm ≤ demarcationYears) || t.gpepDemarcationExt) &&
  decide (minSoundingsPerBlockYear ≤ t.soundingsPerBlockYear)

/-- Source: DL 109/1994 [corpo] art. 84 n.º 1 (vigor 1900-01-01). The deep regime covers concessions "na zona imersa
para além da batimétrica dos 200 m" (strictly beyond), while the specific regulation is not published. -/
def deepRegime (depthM : Nat) (specificRegulation : Bool) : Bool :=
  decide (200 < depthM) && !specificRegulation

/-- Source: DL 109/1994 [corpo] art. 84 n.º 2 (vigor 1900-01-01). In the deep regime a) the area limit, b) the term
limits (initial, production, demarcation), c) the minimum restitution and d) the minimum number of
sondagens are lifted; otherwise the general limits apply. -/
def termsOk (depthM : Nat) (specificRegulation : Bool) (t : Terms) : Bool :=
  deepRegime depthM specificRegulation || generalOk t

/-- The deep regime is purely a relaxation: anything lawful in shallow water is lawful in deep water. -/
theorem deep_relaxes (d : Nat) (r : Bool) (t : Terms) (h : generalOk t = true) : termsOk d r t = true := by
  simp [termsOk, h]

/-- … strictly so: a 17-lot concession is lawful only beyond 200 m (and only without regulation). -/
theorem deep_strict :
    let t : Terms := ⟨17, 10, 40, 50, 5, false, 1⟩
    termsOk 201 false t = true ∧ termsOk 200 false t = false ∧ termsOk 201 true t = false := by
  decide

end Law.Acts.DL_109_1994.P014
