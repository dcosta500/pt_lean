import Law.Common

/-!
# DL 41/2008, art. 64 — Participação municipal no IRS

Articles formalized:
* DL 41/2008 [decreto] art. 64: unless the municipality deliberated under Lei 2/2007 art. 20 n.º 2, it keeps
  a 5 % participation in the IRS of taxpayers domiciled in its territory.

Locally defined context (read from the DB in this session):
* Lei 2/2007 [decreto] art. 20 (DB version vigor 2014-01-01): n.º 1 variable participation "até 5%" on the
  colecta líquida; n.º 2 it depends on a deliberation communicated by 31 December of the previous year;
  n.º 3 late or missing communication equals absence of deliberation; n.º 4 a deliberated rate below the
  maximum gives the taxpayer a deduction equal to (difference of rates) × colecta líquida.

Modelling choices:
* The deliberation is an input `Option Rate` (`some r` = a valid, timely deliberation fixing `r`;
  `none` = no deliberation, including the cases of Lei 2/2007 art. 20 n.º 3). Timeliness of the
  communication is a separate `Bool` input folded into this by `effectiveDeliberation`.
* Rates in milli-percent (5 % = 5000); amounts exact in units of 10⁻⁵ cent (`Law.scaled`), no rounding.
* The n.º 4 deduction also requires a timely return; that is a `Bool` input.

Notes (not findings):
* Read alone, Lei 2/2007 art. 20 n.º 2 makes the participation depend on a deliberation, so with no
  deliberation it gives nothing; art. 64 instead keeps the 5 % default in that case. This is a deliberate
  special rule of the decree, shown by `art64_default_differs_from_lei2_literal`, not an inconsistency.
* The text of art. 64 does not limit itself to a year, so it is formalized, not triaged as superseded.

Left out: the transfer timing (Lei 2/2007 art. 20 n.º 7) and the domicile rule (n.º 6).
-/

namespace Law.Acts.DL_41_2008.P014

open Law

/-- Source: Lei 2/2007 [decreto] art. 20 n.º 1 (vigor 2014-01-01). Maximum variable participation: 5 %. -/
def maxParticipation : Rate := 5000

/-- Source: DL 41/2008 [decreto] art. 64 (vigor 1900-01-01). Participation kept when there is no deliberation: 5 %. -/
def defaultParticipation : Rate := 5000

/-- Source: Lei 2/2007 [decreto] art. 20 n.º 3 (vigor 2014-01-01). A deliberation counts only if it was
communicated on time; otherwise it equals absence of deliberation. -/
def effectiveDeliberation (deliberated : Option Rate) (communicatedOnTime : Bool) : Option Rate :=
  if communicatedOnTime then deliberated else none

/-- Source: DL 41/2008 [decreto] art. 64 (vigor 1900-01-01). Municipal participation rate in the IRS:
the deliberated rate (capped at 5 % per Lei 2/2007 art. 20 n.º 1) if there is a deliberation, else 5 %. -/
def participationRate : Option Rate → Rate
  | none => defaultParticipation
  | some r => max 0 (min r maxParticipation)

/-- Source: DL 41/2008 [decreto] art. 64 (vigor 1900-01-01). Municipal share of the colecta líquida
(cents) of taxpayers domiciled in the municipality, exact in 10⁻⁵ cent. -/
def municipalShare (deliberation : Option Rate) (colectaLiquida : Cents) : Int :=
  scaled colectaLiquida (participationRate deliberation)

/-- Source: Lei 2/2007 [decreto] art. 20 n.º 4 (vigor 2014-01-01). Taxpayer deduction: (5 % − deliberated
rate) × colecta líquida, only when a rate below the maximum was deliberated and the return was timely. -/
def taxpayerDeduction (deliberation : Option Rate) (timelyReturn : Bool) (colectaLiquida : Cents) : Int :=
  match deliberation with
  | none => 0
  | some _ =>
    if timelyReturn then scaled colectaLiquida (maxParticipation - participationRate deliberation) else 0

/-- Source: Lei 2/2007 [decreto] art. 20 n.º 2 (vigor 2014-01-01). Literal reading of Lei 2/2007 alone:
no deliberation, no participation. -/
def lei2LiteralRate : Option Rate → Rate
  | none => 0
  | some r => max 0 (min r maxParticipation)

/-- The participation rate is always within [0 %, 5 %]. -/
theorem participationRate_bounds (d : Option Rate) :
    0 ≤ participationRate d ∧ participationRate d ≤ maxParticipation := by
  cases d with
  | none => simp [participationRate, defaultParticipation, maxParticipation]
  | some r =>
    simp only [participationRate, maxParticipation]
    unfold Rate at *
    omega

/-- With no (timely) deliberation the municipality keeps the full maximum, so there is no taxpayer deduction. -/
theorem no_deliberation_full_share (late : Option Rate) (c : Cents) (t : Bool) :
    municipalShare (effectiveDeliberation late false) c = scaled c maxParticipation ∧
    taxpayerDeduction (effectiveDeliberation late false) t c = 0 := by
  simp [effectiveDeliberation, municipalShare, participationRate, taxpayerDeduction,
    defaultParticipation, maxParticipation]

/-- With a deliberation and a timely return, municipal share plus taxpayer deduction is exactly 5 % of the
colecta: the deliberated reduction is passed to the taxpayer, never lost or added. -/
theorem share_plus_deduction (r : Rate) (c : Cents) :
    municipalShare (some r) c + taxpayerDeduction (some r) true c = scaled c maxParticipation := by
  simp only [municipalShare, taxpayerDeduction, scaled, if_true]
  rw [← Int.mul_add]
  congr 1
  omega

/-- Art. 64's default departs from the literal Lei 2/2007 art. 20 n.º 2 reading exactly when there is no
deliberation (5 % vs 0 %); with a deliberation the two coincide. -/
theorem art64_default_differs_from_lei2_literal (d : Option Rate) :
    (participationRate d ≠ lei2LiteralRate d ↔ d = none) := by
  cases d with
  | none => simp [participationRate, lei2LiteralRate, defaultParticipation]
  | some r => simp [participationRate, lei2LiteralRate]

end Law.Acts.DL_41_2008.P014
