import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 91/2009 (proteção na parentalidade), capítulo V: requerimento, prova, pagamento, prescrição

## Articles formalized
* art. 66 (requerimento): 6-month term from the determining fact (n.º 2), reduction of the concession period for late
  filing during that period (n.º 3), subscription (n.º 4), request and 6-month term for the compensatory benefit of
  art. 7 n.º 2 with the cessation exception (n.ºs 5-7), claim by the family of a deceased beneficiary (n.º 8);
* art. 68 (meios de prova): when the medical certificate must accompany the request (n.º 1, with art. 67 n.ºs 1 and 3),
  online evidence (n.º 2), 5-year duty to keep originals (n.º 3);
* art. 71-A: hospital certificate as condition of the internment / prematurity acréscimos;
* art. 76: certificate for the subsidy for assistance to a child with disability or chronic illness, the art. 75 n.ºs 2-3
  waivers (child aged 12 or more), and the prorogation notice "no prazo de 10 dias úteis antes do termo";
* art. 81: monthly or single payment, and the acréscimos paid on the last days of the concession period;
* art. 82: 5-year prescription from the date the benefit is put to payment with the creditor's knowledge.

## Modelling choices and readings
* Terms in months/years use `addMonths` (day clamped to the end of the month); the day of the triggering event is not
  counted and the last day of the term is included. Day-level reasoning is on day numbers (`Date.toDays`).
* Art. 66 n.ºs 2 and 6: the last day to request passes from a Sunday or holiday to the next working
  day (Código Civil, arts. 279 e) and 296, `passaFim`). The delay of n.º 3 is counted from that day;
  in the other reading from the corresponding day of the sixth month.
* Art. 66 n.º 3: the delay is counted in days after the last day of the 6-month term; the concession period
  `[s, e]` is reduced by that delay. The text says nothing about a late request made after the concession period has
  ended (`Outcome66.lateAfterPeriod`); we do not decide it. `late_within_period_floor` shows that a late request made on
  the last day of the period still keeps `deadline - s + 1` days (the days up to the deadline), and
  `granted_antitone` that filing later never yields more days.
* Art. 66 n.º 6: read literally, the cessation exception applies whatever the date of cessation: a cessation long after
  the ordinary term starts a new term (`cessation_reopens_expired_claim`), and a cessation early in the year the
  subsidies were due ends the term before the ordinary one (`cessation_shortens_term`). Both follow from the words
  "situação em que o prazo se inicia a contar da data dessa cessação"; noted, not a finding (the provision may be read as
  limited to subsidies falling due at cessation).
* Art. 66 n.º 8: the term for the death subsidy request is set elsewhere and is a parameter.
* Art. 68 n.º 3 gives no starting point for the 5 years; the start is a parameter.
* Art. 76 n.º 3 "no prazo de 10 dias úteis antes do termo" has two readings: a deadline (at the latest 10 working days
  before the end) or a window (within the last 10 working days). `prorogation_readings_differ` shows each admits a
  notice the other rejects. Working days exclude Saturday, Sunday and a holiday predicate given as input.
* Art. 76 applies art. 75 n.ºs 2-3: for a child aged 12 or more, the disability certificate is waived while a disability
  benefit is paid, and the chronic-illness certificate is required only with the first request
  (`older_child_needs_no_more_certificates`). Art. 7 n.º 1 i) now also names "doença oncológica"; art. 76 does not, so
  its waivers are modelled only for disability and chronic illness (the general rule of art. 68 still applies).
* Art. 81 n.º 1 "se justificar o pagamento de uma só vez" is a `Bool` input.
* Art. 82: the end of the five years passes from a Sunday or holiday (Código Civil arts. 279 e) and
  296). The other reading: a prescription is a duration, and its end does not pass.

## Findings
None.

## Left out
Art. 66 n.º 1 (form and channel), n.º 9 (revoked); art. 68 n.º 1 "outros documentos comprovativos" (listed in other
articles). Art. 87 is triaged (spent transitional rule). Its cross-references "alíneas c) ... e e) do mesmo artigo 7.º" and
"alínea a) do n.º 1 do artigo 15.º" no longer match the current art. 7 (where c) is now the subsidy for interruption of
pregnancy) and art. 15 (28 days); harmless since the rule is spent.
-/

namespace Law.Acts.DL_91_2009.P014

open Law
open Law.Prazos (passaFim)

/-! ## Helpers -/

/-- `t` plus `k` months, day clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `t` plus `k` years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## Art. 66 — requerimento e prazo -/

/-- Source: DL 91/2009 [corpo] art. 66 n.º 2 (vigor 2026-08-14). Last day to request a subsidy: six months from the
determining fact, the end passed from a Sunday or holiday. -/
def requestDeadline (fact : Date) : Date := passaFim (addMonths fact 6)

/-- Outcome of a subsidy request (art. 66 n.ºs 2-3), on day numbers. -/
inductive Outcome66 where
  /-- On time: the full concession period. -/
  | full
  /-- Late but during the legal concession period: the period is reduced by `delay` days. -/
  | reduced (delay : Nat)
  /-- Late and after the concession period: the article does not say. -/
  | lateAfterPeriod
  deriving DecidableEq, Repr

/-- Source: DL 91/2009 [corpo] art. 66 n.ºs 2-3 (vigor 2026-08-14). Request filed on day `f`, last day of the term `dl`,
concession period ending on day `e`: on time, reduced by the delay if filed during the concession period, otherwise
outside the text. -/
def outcomeDays (dl e f : Nat) : Outcome66 :=
  if f ≤ dl then .full
  else if f ≤ e then .reduced (f - dl)
  else .lateAfterPeriod

/-- Source: DL 91/2009 [corpo] art. 66 n.ºs 2-3 (vigor 2026-08-14). The same on calendar dates: fact, filing date and
last day of the legal concession period. -/
def outcome (fact filing concEnd : Date) : Outcome66 :=
  outcomeDays (requestDeadline fact).toDays concEnd.toDays filing.toDays

/-- The six months from 8 September 2025 end on Sunday, 8 March 2026: a request of Monday the 9th
is on time. -/
example : outcome ⟨2025, 9, 8⟩ ⟨2026, 3, 9⟩ ⟨2026, 6, 30⟩ = .full := by decide +kernel

/-- Source: DL 91/2009 [corpo] art. 66 n.º 3 (vigor 2026-08-14). Days granted for a concession period `[s, e]`
("redução no período de concessão pelo período de tempo respeitante ao atraso"); `none` where the text is silent. -/
def grantedDays (dl s e f : Nat) : Option Nat :=
  match outcomeDays dl e f with
  | .full => some (e + 1 - s)
  | .reduced d => some (e + 1 - s - d)
  | .lateAfterPeriod => none

/-- A late request on the last day of the concession period keeps the days from its start up to the deadline. -/
theorem late_within_period_floor (dl s e : Nat) (h1 : s ≤ dl) (h2 : dl < e) :
    grantedDays dl s e e = some (dl + 1 - s) := by
  unfold grantedDays outcomeDays
  rw [if_neg (by omega), if_pos (Nat.le_refl e)]
  simp only [Option.some.injEq]; omega

/-- Filing later never yields more days (while the text gives an answer). -/
theorem granted_antitone (dl s e f g a b : Nat) (hfg : f ≤ g)
    (ha : grantedDays dl s e f = some a) (hb : grantedDays dl s e g = some b) : b ≤ a := by
  unfold grantedDays outcomeDays at ha hb
  by_cases h1 : f ≤ dl <;> by_cases h2 : f ≤ e <;> by_cases h3 : g ≤ dl <;> by_cases h4 : g ≤ e <;>
    simp [h1, h2, h3, h4] at ha hb <;> omega

/-- Source: DL 91/2009 [corpo] art. 66 n.º 4 (vigor 2026-08-14). The request is signed by the holder of the right or, in
their name, by their legal representative. -/
def validSignatory (isHolder isLegalRepOfHolder : Bool) : Bool := isHolder || isLegalRepOfHolder

/-- Source: DL 91/2009 [corpo] art. 66 n.º 6 (vigor 2026-08-14). Last day to request the compensatory benefit for
unpaid holiday/Christmas subsidies due in `yearDue`: six months from 1 January of the following year, or from the
cessation of the employment contract if it ceased, the end passed from a Sunday or holiday. -/
def compDeadline (yearDue : Nat) (cessation : Option Date) : Date :=
  match cessation with
  | none => passaFim (addMonths ⟨yearDue + 1, 1, 1⟩ 6)
  | some c => passaFim (addMonths c 6)

/-- Source: DL 91/2009 [corpo] art. 66 n.ºs 5-7 (vigor 2026-08-14). The compensatory benefit of art. 7 n.º 2 is granted
only on a request filed in time, with the employer's declaration of the unpaid amounts and of the legal or contractual
ground for non-payment. -/
def compRequestAdmissible (yearDue : Nat) (cessation : Option Date) (filing : Date)
    (employerDeclaration : Bool) : Bool :=
  decide (filing.toDays ≤ (compDeadline yearDue cessation).toDays) && employerDeclaration

/-- Literal reading: a cessation years later starts a new term for subsidies whose ordinary term had expired. -/
theorem cessation_reopens_expired_claim :
    compRequestAdmissible 2020 none ⟨2025, 3, 15⟩ true = false ∧
    compRequestAdmissible 2020 (some ⟨2025, 3, 1⟩) ⟨2025, 3, 15⟩ true = true := by decide +kernel

/-- A cessation early in the year the subsidies were due ends the term before the ordinary one. -/
theorem cessation_shortens_term :
    compRequestAdmissible 2020 none ⟨2021, 3, 1⟩ true = true ∧
    compRequestAdmissible 2020 (some ⟨2020, 2, 1⟩) ⟨2021, 3, 1⟩ true = false := by decide +kernel

/-- 1 July 2018 is a Sunday: the request for the subsidies of 2017 may still be made on the 2nd. -/
example : compRequestAdmissible 2017 none ⟨2018, 7, 2⟩ true = true := by decide +kernel

/-- Source: DL 91/2009 [corpo] art. 66 n.º 8 (vigor 2026-08-14). The family of a beneficiary who died meeting the
substantive conditions without having claimed the compensatory benefit may claim it, if entitled to the death subsidy,
within the term for the death subsidy request (a parameter). -/
def heirsMayClaim (metConditions claimedInLife deathSubsidyRight : Bool) (filing deathSubsidyDeadline : Date) : Bool :=
  metConditions && !claimedInLife && deathSubsidyRight && decide (filing.toDays ≤ deathSubsidyDeadline.toDays)

/-! ## Art. 68 — meios de prova -/

/-- Who issued a medical certificate. -/
inductive Issuer where
  | snsHealthService   -- SNS health-care provider (centro de saúde, hospital), not an emergency service
  | snsEmergency
  | other
  deriving DecidableEq, Repr

/-- Source: DL 91/2009 [corpo] art. 67 n.º 3 (vigor 2026-08-14). Competent services: health-care providers such as
health centres and hospitals, "com excepção dos serviços de urgência". -/
def competentIssuer : Issuer → Bool
  | .snsHealthService => true
  | _ => false

/-- Source: DL 91/2009 [corpo] art. 68 n.º 1 (vigor 1900-01-01). The request must be accompanied by the medical
certificate when one is needed and it was not issued by the competent services of art. 67 n.ºs 1 and 3. -/
def mustAttachMedicalCert (certNeeded : Bool) (issuer : Issuer) : Bool :=
  certNeeded && !competentIssuer issuer

/-- An emergency-service certificate never dispenses attaching it. -/
theorem emergency_cert_must_be_attached : mustAttachMedicalCert true .snsEmergency = true := rfl

/-- Source: DL 91/2009 [corpo] art. 68 n.º 2 (vigor 1900-01-01). Evidence for an online request may be sent online if
correctly digitised and fully legible. -/
def onlineEvidenceAccepted (onlineRequest correctlyDigitised fullyLegible : Bool) : Bool :=
  onlineRequest && correctlyDigitised && fullyLegible

/-- Source: DL 91/2009 [corpo] art. 68 n.º 3 (vigor 1900-01-01). The beneficiary must keep the originals for five years
(from `start`, which the text does not fix) and present them on request. -/
def mustKeepOriginals (start today : Date) : Bool :=
  decide (today.toDays ≤ (addYears start 5).toDays)

/-! ## Art. 71-A — acréscimos por internamento e prematuridade -/

/-- Source: DL 91/2009 [corpo] art. 71-A (vigor 1900-01-01). The internment / prematurity acréscimos depend on a
hospital certificate of the internment period; without it no acréscimo days, with it at most the certified days. -/
def provenAcrescimoDays (hospitalCertifiedDays : Option Nat) (claimed : Nat) : Nat :=
  match hospitalCertifiedDays with
  | none => 0
  | some c => min c claimed

/-! ## Art. 76 — assistência a filho com deficiência ou doença crónica -/

/-- The condition of the child. -/
inductive Condition where
  | disability
  | chronicIllness
  deriving DecidableEq, Repr

/-- Source: DL 91/2009 [corpo] art. 76 n.ºs 1-2 (vigor 1900-01-01). The medical certificate is required, except, for a
child aged 12 or more (art. 75 n.ºs 2-3), a disability certificate while a disability benefit is paid, and a
chronic-illness certificate after the first request. -/
def certRequired76 (c : Condition) (age : Nat) (disabilityBenefitPaid firstRequest : Bool) : Bool :=
  if 12 ≤ age then
    match c with
    | .disability => !disabilityBenefitPaid
    | .chronicIllness => firstRequest
  else true

/-- The waivers only ever help: an older child never needs a certificate a younger one would not. -/
theorem older_child_needs_no_more_certificates (c : Condition) (a b : Nat) (p f : Bool) (hab : a ≤ b)
    (h : certRequired76 c b p f = true) : certRequired76 c a p f = true := by
  unfold certRequired76 at *
  by_cases ha : 12 ≤ a
  · rw [if_pos ha]; rw [if_pos (by omega)] at h; exact h
  · rw [if_neg ha]

/-- Working day on day numbers: Monday-Friday and not a holiday. -/
def isWorking (hol : Nat → Bool) (n : Nat) : Bool := (n + 2) % 7 < 5 && !hol n

/-- The day `k` working days before day `n`. -/
def backWorking (hol : Nat → Bool) : Nat → Nat → Nat
  | n, 0 => n
  | 0, _ + 1 => 0
  | n + 1, k + 1 => if isWorking hol n then backWorking hol n k else backWorking hol n (k + 1)

/-- Source: DL 91/2009 [corpo] art. 76 n.º 3 (vigor 1900-01-01). Deadline reading of "no prazo de 10 dias úteis antes
do termo do período de concessão": the notice is given at the latest 10 working days before the end. -/
def prorogationDeadline (hol : Nat → Bool) (endDay notice : Nat) : Bool :=
  decide (notice ≤ backWorking hol endDay 10)

/-- Source: DL 91/2009 [corpo] art. 76 n.º 3 (vigor 1900-01-01). Window reading: the notice is given within the last
10 working days before the end. -/
def prorogationWindow (hol : Nat → Bool) (endDay notice : Nat) : Bool :=
  decide (backWorking hol endDay 10 ≤ notice ∧ notice ≤ endDay)

/-- The two readings disagree both ways (no holidays, end on day 739000). -/
theorem prorogation_readings_differ :
    prorogationDeadline (fun _ => false) 739000 738950 = true ∧
    prorogationWindow (fun _ => false) 739000 738950 = false ∧
    prorogationDeadline (fun _ => false) 739000 738999 = false ∧
    prorogationWindow (fun _ => false) 739000 738999 = true := by decide

/-! ## Arts. 81-82 — pagamento e prescrição -/

/-- How a subsidy is paid. -/
inductive PayMode where
  | monthly
  | single
  deriving DecidableEq, Repr

/-- Source: DL 91/2009 [corpo] art. 81 n.º 1 (vigor 1900-01-01). Monthly, unless its short duration justifies a single
payment. -/
def payMode (singlePaymentJustified : Bool) : PayMode :=
  if singlePaymentJustified then .single else .monthly

/-- Source: DL 91/2009 [corpo] art. 81 n.º 2 (vigor 1900-01-01). The `k` acréscimo days (twins, internment, prematurity,
multiple adoption) are placed on the last days of the concession period ending on day `e`: days `e + 1 - k .. e`. -/
def acrescimoWindow (e k : Nat) : Nat × Nat := (e + 1 - k, e)

/-- The acréscimo days lie inside the concession period `[s, e]` when they do not exceed its length. -/
theorem acrescimo_inside (s e k : Nat) (hse : s ≤ e) (hk : k ≤ e + 1 - s) :
    s ≤ (acrescimoWindow e k).1 ∧ (acrescimoWindow e k).2 = e := by
  simp [acrescimoWindow]; omega

/-- Source: DL 91/2009 [corpo] art. 82 (vigor 1900-01-01). The right to a subsidy prescribes five years after it was put
to payment with the creditor's knowledge; without that event the term does not run. The end passes
from a Sunday or holiday. -/
def prescribed (postedWithKnowledge : Option Date) (today : Date) : Bool :=
  match postedWithKnowledge with
  | none => false
  | some p => decide ((passaFim (addYears p 5)).toDays < today.toDays)

/-- The five years end on Sunday, 8 March 2026: Monday the 9th is still in time. -/
example : prescribed (some ⟨2021, 3, 8⟩) ⟨2026, 3, 9⟩ = false ∧
    prescribed (some ⟨2021, 3, 8⟩) ⟨2026, 3, 10⟩ = true := by
  decide +kernel

end Law.Acts.DL_91_2009.P014
