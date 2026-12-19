import Law.Common
import Law.PropriedadeIndustrial.CPI

/-!
# DR 61/1994 — contraordenações (arts. 70, 80)

Articles formalized:
* `DR 61/1994 [corpo]` art. 70 — supply of substances in tabelas I–IV without a prescription (normal or
  special): contraordenação económica *grave* under the RJCE; optional accessory interdiction from acting as
  director técnico of any pharmacy for up to two years.
* `DR 61/1994 [corpo]` art. 80 — offences in the precursor/licensing regime (n.os 1–10), each classified
  *grave* or *muito grave* under the RJCE; optional accessory interdiction of the authorised activity for at
  most two years counted from the final conviction (n.º 11).

Triaged: art. 87 (one-year transitional period from the 1994 entry into force — spent).

Modelling choices:
* The RJCE gravity classes, company-size classes and euro frames are reused from
  `Law.PropriedadeIndustrial.CPI` (`Grav`, `Size`, `rjce`, sourced there from DL 9/2021 art. 167, the DB
  fragment embedding the annexed RJCE). This file does not restate RJCE content.
* Whether a substance falls in tabelas I–IV, whether an EU-regulation duty was breached, and whether conduct
  "dificultar o acesso" are named inputs; the article only maps each breach to a gravity class.
* The accessory sanctions are optional ("Pode"); they are modelled as an `Option` of months whose admissibility
  is a bound of 24 months. Durations are in months.

Notes (not findings):
* Art. 70 n.º 2 gives no starting point for the two-year interdiction, while art. 80 n.º 11 counts it "a partir
  da data da decisão condenatória definitiva"; the start for art. 70 is left to the general regime.
* Every breach in art. 80 is grave or muito grave, never leve (`art80_never_leve`); the documentation and
  record-keeping failures of n.º 7 are punished at least as heavily as late communications under n.º 4
  for every company size (`records_ge_late_communication`).

Findings: none.
-/

namespace Law.Acts.DR_61_1994.P014

open Law.PropriedadeIndustrial.CPI (Grav Size rjce rjce_gravity_mono)

/-! ## Art. 70 — supply without prescription -/

/-- Kind of prescription accompanying a supply. -/
inductive Receita | nenhuma | normal | especial deriving DecidableEq, Repr

/-- Source: DR 61/1994 [corpo] art. 70 n.º 1 (vigor 2021-07-28). Supplying substances or preparations of
tabelas I–IV "sem receita médica, especial ou normal" is an offence; either kind of prescription suffices. -/
def art70Offence (inTablesItoIV : Bool) (r : Receita) : Bool :=
  inTablesItoIV && r == .nenhuma

/-- Source: DR 61/1994 [corpo] art. 70 n.º 1 (vigor 2021-07-28). The offence is a contraordenação
económica grave punished under the RJCE; `none` when there is no offence. -/
def art70Class (inTablesItoIV : Bool) (r : Receita) : Option Grav :=
  if art70Offence inTablesItoIV r then some .grave else none

/-- Source: DR 61/1994 [corpo] art. 70 n.º 1 (vigor 2021-07-28). Admissible coima (euros) for an
offender of size `s`: within the RJCE grave frame. -/
def art70CoimaOk (inTablesItoIV : Bool) (r : Receita) (s : Size) (c : Nat) : Prop :=
  art70Offence inTablesItoIV r = true ∧ (rjce .grave s).1 ≤ c ∧ c ≤ (rjce .grave s).2

/-- Source: DR 61/1994 [corpo] art. 70 n.º 2 (vigor 2021-07-28). Optional accessory interdiction of the
activity as director técnico in any pharmacy, "até dois anos" (24 months); only with an art. 70 offence. -/
def art70AccessoryOk (inTablesItoIV : Bool) (r : Receita) (months : Option Nat) : Prop :=
  match months with
  | none => True
  | some m => art70Offence inTablesItoIV r = true ∧ m ≤ 24

/-- Either kind of prescription removes the offence; substances outside tabelas I–IV are never caught. -/
theorem art70_offence_iff (t : Bool) (r : Receita) :
    art70Offence t r = true ↔ t = true ∧ r = .nenhuma := by
  cases t <;> cases r <;> decide

/-! ## Art. 80 — breaches of the licensing / precursor obligations -/

/-- The conduct types of art. 80 n.os 1–10. -/
inductive Breach
  | unlicensedActivity        -- n.º 1: activity of art. 2 n.º 2 without licence or operator registration
  | exportImportNoAuth        -- n.º 2: no authorisation under arts. 12, 20 Reg. (CE) 111/2005
  | reg273Art4                -- n.º 3: art. 4 Reg. (CE) 273/2004
  | lateCommunication         -- n.º 4: communication deadlines (EU law and this decree)
  | reg1277Art6               -- n.º 5: art. 6 Reg. (CE) 1277/2005
  | reg1277Art10n2            -- n.º 6: art. 10 n.º 2 Reg. (CE) 1277/2005
  | labellingDocsRecords      -- n.º 7: labelling, documentation, records, retention
  | art48A                    -- n.º 8: art. 48.º-A n.os 1, 2 and 4
  | art49Or52B                -- n.º 9: art. 49 n.os 2, 3 and art. 52.º-B n.º 2
  | obstruction               -- n.º 10: obstructing inspection
  deriving DecidableEq, Repr

/-- Source: DR 61/1994 [corpo] art. 80 n.os 1–10 (vigor 2021-07-28). Gravity class of each breach under
the RJCE: n.os 1, 2, 5, 6, 7, 10 muito grave; n.os 3, 4, 8, 9 grave. -/
def art80Class : Breach → Grav
  | .unlicensedActivity => .muitoGrave
  | .exportImportNoAuth => .muitoGrave
  | .reg273Art4 => .grave
  | .lateCommunication => .grave
  | .reg1277Art6 => .muitoGrave
  | .reg1277Art10n2 => .muitoGrave
  | .labellingDocsRecords => .muitoGrave
  | .art48A => .grave
  | .art49Or52B => .grave
  | .obstruction => .muitoGrave

/-- Source: DR 61/1994 [corpo] art. 80 n.os 1–10 (vigor 2021-07-28). Admissible coima (euros) for breach
`b` by an offender of size `s`: within the RJCE frame of its class. -/
def art80CoimaOk (b : Breach) (s : Size) (c : Nat) : Prop :=
  (rjce (art80Class b) s).1 ≤ c ∧ c ≤ (rjce (art80Class b) s).2

/-- Source: DR 61/1994 [corpo] art. 80 n.º 11 (vigor 2021-07-28). Optional accessory interdiction of the
authorised activity "por um período máximo de dois anos" (24 months). -/
def art80AccessoryOk (months : Option Nat) : Prop :=
  match months with
  | none => True
  | some m => m ≤ 24

/-- Source: DR 61/1994 [corpo] art. 80 n.º 11 (vigor 2021-07-28). The interdiction runs from the date the
conviction becomes final: end month index = final-decision month index + duration. -/
def art80AccessoryEnd (finalDecisionMonth months : Nat) : Nat := finalDecisionMonth + months

/-- No breach in art. 80 is leve. -/
theorem art80_never_leve (b : Breach) : art80Class b ≠ .leve := by
  cases b <;> decide

/-- Missing or wrong documentation/records (n.º 7) always costs at least the maximum for a late
communication (n.º 4), for every company size. -/
theorem records_ge_late_communication (s : Size) :
    (rjce (art80Class .lateCommunication) s).2 ≤ (rjce (art80Class .labellingDocsRecords) s).1 :=
  (rjce_gravity_mono s).2.2.2.2

/-- The art. 80 accessory interdiction never ends later than 24 months after the final decision. -/
theorem art80_accessory_end_bound (d m : Nat) (h : art80AccessoryOk (some m)) :
    art80AccessoryEnd d m ≤ d + 24 := by
  simp only [art80AccessoryOk] at h; simp only [art80AccessoryEnd]; omega

/-- Supplying without prescription (art. 70) is in the same class as a late communication (art. 80 n.º 4),
and strictly below unlicensed activity (art. 80 n.º 1) for every size. -/
theorem art70_vs_art80 (s : Size) :
    art70Class true .nenhuma = some (art80Class .lateCommunication) ∧
    (rjce .grave s).2 ≤ (rjce (art80Class .unlicensedActivity) s).1 :=
  ⟨rfl, (rjce_gravity_mono s).2.2.2.2⟩

end Law.Acts.DR_61_1994.P014
