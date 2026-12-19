import Law.Common
import Law.Coimas.Frames

/-!
# Lei 7/2008 — inland fisheries (pesca nas águas interiores), batch 007

## Articles formalized ([corpo])
23 (who may fish: licence, age 16 for professional fishing, accompanied minors), 26 (licence conditions:
age, no fishing ban), 30 (crimes: prison / multa frames, negligence), 31 (contra-ordenação frames per alínea,
natural vs legal person, attempt / negligence specially attenuated, coima should exceed the benefit),
32 (interdiction 1–5 years, forfeiture, inhibition 1–5 years after a fishing crime), 34 (10 / 30 / 60 % split
of coima proceeds), 35 (voluntary payment ≤ 2 500 €, non-resident deposit = maximum coima, seizure).

## Triaged
40 (180-day deadline for the Government to publish complementary legislation; spent).

## Modelling choices and readings
* Money in integer cents (`Nat`, to reuse `Law.Coimas.Frames.attenAllows`); ages in completed years.
* Art. 23 / 26 "maiores de 16 anos" vs "menores de 16 anos": main reading `age ≥ 16` (having completed 16),
  which makes the two complementary. The strict reading (`age > 16`) leaves a 16-year-old with neither a
  licence nor the accompanied-minor regime; `age16_readings_differ` / `age16_gap_strict` show exactly that
  age. Noted as a reading, not a finding (the usual legal sense of "maior de 16" is the first).
* Art. 31 n.º 2 "especialmente atenuada": RGCO art. 18 n.º 3 (read from the DB) halves both limits; reused
  as `Law.Coimas.attenAllows`.
* Art. 31 n.º 4 "sempre que possível": read as "whenever the benefit is below the frame maximum"; above it,
  only the RGCO art. 18 n.º 2 elevation could help and that is not formalized here.
* Art. 35 n.º 5 "valor máximo": main reading = the maximum of the frame of the alínea for the offender's
  person type; whether the halved maximum under art. 31 n.º 2 counts is open, and
  `voluntary_readings_differ` shows it matters only for r) (3 000 € / 5 000 € halved to 1 500 € / 2 500 €).
* Art. 35 n.º 1 voluntary payment amount is "nos termos da lei geral": an input, not modelled.
* Judgment calls ("adequada licença", "processos ou meios não autorizados", "pode implicar") are Bool inputs.

## Notes (not findings)
* Art. 31 n.º 1 l): the legal-person minimum (5 000 €) equals the natural-person minimum, unlike every other
  alínea in the 5 000 € group (`l_same_min`). j) and l) cap natural persons at 22 500 €. Policy, not a defect.
* Art. 31 n.º 1 c) (non-mouth-capture means) overlaps the conduct punished as a crime by art. 30 n.º 1
  (harpoons, tridents...); the concurrence of crime and contra-ordenação is a general-law question.
* Art. 31 frames for legal persons reach 70 000 €; art. 31 sets its own frames, so the RGCO default maxima
  do not apply.
* Art. 31 n.º 1 u) is revoked; art. 26 n.º 3 c) is revoked.

## Findings
None.

## Left out
Art. 26 n.ºs 1, 2, 4, 5 (licence types, issuing bodies), n.º 6 (fee set by portaria: outside data);
art. 23 n.º 3 civil liability of parents (general law); art. 30 non-statutory penal rules (Código Penal).
-/

namespace Law.Acts.Lei_7_2008.P007

open Law.Coimas

/-! ## Arts. 23 and 26 — who may fish -/

inductive Modality | ludica | desportiva | profissional
  deriving DecidableEq, Repr

/-- Reading of "maior de 16 anos": `true` = completed 16 (`≥ 16`), `false` = strictly older (`> 16`). -/
def maiorDe16 (inclusive : Bool) (age : Nat) : Bool :=
  if inclusive then 16 ≤ age else 16 < age

/-- Source: Lei 7/2008 [corpo] art. 26 n.º 3 (vigor 2015-10-13). Conditions to obtain a fishing licence:
a) older than 16; b) no legal, administrative or judicial fishing ban (c) revoked). -/
def mayObtainLicence (inclusive : Bool) (age : Nat) (banned : Bool) : Bool :=
  maiorDe16 inclusive age && !banned

structure Fisher where
  age : Nat
  /-- holds the licence adequate for the modality and the other documents legally required -/
  licensed : Bool
  /-- accompanied by a holder of a professional or lúdica fishing licence -/
  accompaniedByLicensed : Bool

/-- Source: Lei 7/2008 [corpo] art. 23 n.ºs 1–3 (vigor 2015-10-13). Lúdica/desportiva: licence holders, or
under-16s accompanied by a holder of a professional or lúdica licence; profissional: over 16 and licensed. -/
def mayFish (inclusive : Bool) (m : Modality) (f : Fisher) : Bool :=
  match m with
  | .profissional => maiorDe16 inclusive f.age && f.licensed
  | .ludica | .desportiva => f.licensed || (decide (f.age < 16) && f.accompaniedByLicensed)

/-- Under-16s can never fish professionally, whatever the reading. -/
theorem minor_no_professional (inc : Bool) (f : Fisher) (h : f.age < 16) :
    mayFish inc .profissional f = false := by
  cases inc <;> simp [mayFish, maiorDe16] <;> omega

/-- Main reading: anyone may fish lúdica either via a licence (age ≥ 16, no ban) or as an accompanied
minor — the two regimes leave no age uncovered. -/
theorem inclusive_no_gap (age : Nat) :
    mayObtainLicence true age false = true ∨ age < 16 := by
  simp [mayObtainLicence, maiorDe16]; omega

/-- Strict reading: at exactly 16 there is neither a licence nor the accompanied-minor exception. -/
theorem age16_gap_strict (acc banned : Bool) :
    mayObtainLicence false 16 banned = false ∧
    mayFish false .ludica ⟨16, false, acc⟩ = false := by
  simp [mayObtainLicence, maiorDe16, mayFish]

/-- The two readings of "maior de 16" differ exactly at age 16. -/
theorem age16_readings_differ (age : Nat) :
    maiorDe16 true age ≠ maiorDe16 false age ↔ age = 16 := by
  simp [maiorDe16]; omega

/-! ## Art. 30 — crimes -/

/-- Penalty frame: prison maximum (days) and multa frame (days of multa). -/
structure CrimeFrame where
  prisonMaxDays : Nat
  multaMinDays : Nat
  multaMaxDays : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 7/2008 [corpo] art. 30 n.ºs 1–2 (vigor 1900-01-01). Fishing with unauthorised means
(explosives, electricity, toxic substances, harpoons...): prison up to 180 days or multa 60–200 days;
by negligence: prison up to 90 days or multa 30–100 days. `None` when the means are authorised. -/
def art30Frame (unauthorisedMeans negligent : Bool) : Option CrimeFrame :=
  if !unauthorisedMeans then none
  else if negligent then some ⟨90, 30, 100⟩ else some ⟨180, 60, 200⟩

/-- The negligent frame is exactly half of the intentional one in every component. -/
theorem art30_negligence_halves :
    art30Frame true false = (art30Frame true true).map
      (fun f => ⟨2 * f.prisonMaxDays, 2 * f.multaMinDays, 2 * f.multaMaxDays⟩) := by decide

/-! ## Art. 31 — contra-ordenações -/

inductive Person | singular | colectiva
  deriving DecidableEq, Repr

/-- Alíneas of art. 31 n.º 1 (u) revoked). -/
inductive Alinea | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t | v | x | z
  deriving DecidableEq, Repr

def Alinea.all : List Alinea :=
  [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .l, .m, .n, .o, .p, .q, .r, .s, .t, .v, .x, .z]

/-- Euros to cents. -/
def eur (x : Nat) : Nat := 100 * x

/-- Source: Lei 7/2008 [corpo] art. 31 n.º 1 (vigor 2015-10-13). Coima frame (min, max) in cents per
alínea and person type, as transcribed. -/
def frame : Alinea → Person → Nat × Nat
  | .a, .singular | .b, .singular | .c, .singular | .d, .singular | .e, .singular
  | .f, .singular | .g, .singular | .h, .singular | .i, .singular | .m, .singular
  | .z, .singular => (eur 5000, eur 50000)
  | .a, .colectiva | .b, .colectiva | .c, .colectiva | .d, .colectiva | .e, .colectiva
  | .f, .colectiva | .g, .colectiva | .h, .colectiva | .i, .colectiva | .m, .colectiva
  | .z, .colectiva | .j, .colectiva => (eur 10000, eur 70000)
  | .j, .singular => (eur 5000, eur 22500)
  | .l, .singular => (eur 5000, eur 22500)
  | .l, .colectiva => (eur 5000, eur 50000)
  | .n, .singular => (eur 1500, eur 16000)
  | .n, .colectiva => (eur 5000, eur 25000)
  | .o, .singular => (eur 250, eur 2000)
  | .o, .colectiva => (eur 500, eur 2500)
  | .p, .singular => (eur 150, eur 2000)
  | .p, .colectiva => (eur 300, eur 2500)
  | .q, .singular => (eur 250, eur 2000)
  | .q, .colectiva => (eur 300, eur 2500)
  | .r, .singular => (eur 250, eur 3000)
  | .r, .colectiva => (eur 500, eur 5000)
  | .s, .singular => (eur 150, eur 2000)
  | .s, .colectiva => (eur 300, eur 2500)
  | .t, .singular => (eur 250, eur 30000)
  | .t, .colectiva => (eur 1000, eur 50000)
  | .v, .singular => (eur 100, eur 2000)
  | .v, .colectiva => (eur 300, eur 2500)
  | .x, .singular => (eur 250, eur 2000)
  | .x, .colectiva => (eur 300, eur 2500)

/-- Every frame is well formed and the legal-person frame dominates the natural-person one
(minimum and maximum never lower). -/
theorem frames_ordered :
    ∀ k ∈ Alinea.all, (frame k .singular).1 ≤ (frame k .singular).2 ∧
      (frame k .colectiva).1 ≤ (frame k .colectiva).2 ∧
      (frame k .singular).1 ≤ (frame k .colectiva).1 ∧
      (frame k .singular).2 ≤ (frame k .colectiva).2 := by decide

/-- l) is the only alínea of the 5 000 € group whose legal-person minimum is not raised. -/
theorem l_same_min :
    ∀ k ∈ Alinea.all, (frame k .singular).1 = eur 5000 →
      ((frame k .colectiva).1 = (frame k .singular).1 ↔ k = .l) := by decide

/-- Source: Lei 7/2008 [corpo] art. 31 n.ºs 1–2 (vigor 2015-10-13). Admissible coima `c` (cents): within
the frame, or, for attempt or negligence, within the specially attenuated frame (RGCO art. 18 n.º 3:
both limits halved, `Law.Coimas.attenAllows`). -/
def coimaAllowed (k : Alinea) (p : Person) (attemptOrNegligence : Bool) (c : Nat) : Prop :=
  if attemptOrNegligence then attenAllows (frame k p).1 (frame k p).2 c
  else (frame k p).1 ≤ c ∧ c ≤ (frame k p).2

instance (k : Alinea) (p : Person) (b : Bool) (c : Nat) : Decidable (coimaAllowed k p b c) := by
  unfold coimaAllowed attenAllows; cases b <;> simp only [Bool.false_eq_true, if_false, if_true] <;>
    infer_instance

/-- The attenuated frame of v) for a natural person runs from 50 € to 1 000 €. -/
theorem v_attenuated : coimaAllowed .v .singular true (eur 50) ∧ coimaAllowed .v .singular true (eur 1000)
    ∧ ¬ coimaAllowed .v .singular true (eur 1000 + 1) ∧ ¬ coimaAllowed .v .singular true (eur 50 - 1) := by
  decide

/-- Source: Lei 7/2008 [corpo] art. 31 n.ºs 3–4 (vigor 2015-10-13). The coima should exceed the economic
benefit `b` "sempre que possível", read as: whenever the benefit is below the applicable maximum. -/
def exceedsBenefitWhenPossible (hi b c : Nat) : Prop := b < hi → b < c

/-- Within the frame the art. 31 n.º 4 target is always attainable (the maximum works). -/
theorem n4_attainable (lo hi b : Nat) (h : lo ≤ hi) :
    ∃ c, lo ≤ c ∧ c ≤ hi ∧ exceedsBenefitWhenPossible hi b c :=
  ⟨hi, h, Nat.le_refl _, fun hb => hb⟩

/-! ## Art. 32 — accessory sanctions -/

/-- Source: Lei 7/2008 [corpo] art. 32 n.ºs 1–2 (vigor 1900-01-01). Interdiction of the right to fish
(optional, after conviction for a crime or contra-ordenação under the law): 1 to 5 years. -/
def interdictionAllowed (convicted : Bool) (years : Nat) : Bool :=
  convicted && 1 ≤ years && years ≤ 5

/-- Source: Lei 7/2008 [corpo] art. 32 n.º 6 (vigor 1900-01-01). Anyone convicted of a fishing crime is
inhibited from managing or sitting on the bodies of a concessionaire of a zona de pesca lúdica for 1 to 5
years (mandatory: "fica inibido"; a contra-ordenação does not trigger it). -/
def inhibitionAllowed (convictedOfCrime : Bool) (years : Nat) : Bool :=
  convictedOfCrime && 1 ≤ years && years ≤ 5

/-- Source: Lei 7/2008 [corpo] art. 32 n.ºs 1, 3–5 (vigor 1900-01-01). Forfeiture to the State may reach
the objects used or meant for the infraction (fishing gear, boats, vehicles) and its products; it may follow
a conviction, or failure to respect an interdiction; a suspended penalty need not cover it (n.º 4). -/
def forfeitureAvailable (convicted interdictionBreached : Bool) : Bool :=
  convicted || interdictionBreached

/-! ## Art. 34 — allocation of coima proceeds -/

/-- Source: Lei 7/2008 [corpo] art. 34 a)–c) (vigor 1900-01-01). Shares in milli-percent: 10 % to the
entity that drew up the auto, 30 % to the deciding entity, 60 % to the State. -/
def shareAuto : Rate := 10000
def shareDecisor : Rate := 30000
def shareEstado : Rate := 60000

/-- The three shares exhaust the proceeds exactly (in exact units; the statute states no rounding). -/
theorem shares_exhaust (x : Cents) :
    scaled x shareAuto + scaled x shareDecisor + scaled x shareEstado = scaled x 100000 := by
  unfold scaled shareAuto shareDecisor shareEstado; omega

/-! ## Art. 35 — voluntary payment and deposit -/

/-- Source: Lei 7/2008 [corpo] art. 35 n.º 5 (vigor 1900-01-01). Voluntary payment is admissible iff the
maximum coima does not exceed 2 500 €. -/
def voluntaryAdmissible (maxCoima : Nat) : Bool := decide (maxCoima ≤ eur 2500)

/-- Main reading: the maximum of the alínea's frame for the person type. -/
def voluntaryFor (k : Alinea) (p : Person) : Bool := voluntaryAdmissible (frame k p).2

/-- Alternative reading under art. 31 n.º 2: the halved maximum of the attenuated frame. -/
def voluntaryForAttenuated (k : Alinea) (p : Person) : Bool := voluntaryAdmissible ((frame k p).2 / 2)

/-- Exactly the alíneas o), p), q), s), v), x) admit voluntary payment (for both person types). -/
theorem voluntary_alineas :
    ∀ k ∈ Alinea.all, ∀ p ∈ [Person.singular, .colectiva], voluntaryFor k p = true ↔
      k ∈ [.o, .p, .q, .s, .v, .x] := by decide

/-- The readings part only for r): 3 000 € / 5 000 € halved to 1 500 € / 2 500 €. -/
theorem voluntary_readings_differ :
    ∀ k ∈ Alinea.all, ∀ p ∈ [Person.singular, .colectiva], voluntaryFor k p ≠ voluntaryForAttenuated k p ↔ k = .r := by
  decide

inductive Outcome35
  | paidOnTheSpot
  | depositMade (amount : Nat)
  | objectsSeized
  | ordinaryProcedure
  deriving DecidableEq, Repr

/-- Source: Lei 7/2008 [corpo] art. 35 n.ºs 1–4 (vigor 1900-01-01). When voluntary payment is admissible
(n.º 5) the offender may pay on the spot; a non-resident who does not must deposit the maximum coima of
the frame, failing which the objects used are seized until deposit, payment or acquittal. -/
def art35 (maxCoima : Nat) (resident paidOnSpot depositMade : Bool) : Outcome35 :=
  if !voluntaryAdmissible maxCoima then .ordinaryProcedure
  else if paidOnSpot then .paidOnTheSpot
  else if resident then .ordinaryProcedure
  else if depositMade then .depositMade maxCoima
  else .objectsSeized

/-- The non-resident deposit never exceeds 2 500 €: it exists only for frames with voluntary payment. -/
theorem deposit_le_2500 (m : Nat) (r p d : Bool) (amt : Nat)
    (h : art35 m r p d = .depositMade amt) : amt ≤ eur 2500 := by
  unfold art35 voluntaryAdmissible at h
  by_cases hm : m ≤ eur 2500
  · cases r <;> cases p <;> cases d <;> simp_all
  · simp [hm] at h

end Law.Acts.Lei_7_2008.P007
