import Law.Common

/-!
# Decreto-Lei n.º 2/98 (decreto), batch 001

## Formalized
* decreto art. 3: unlicensed driving of a motor vehicle on a public road (crime), with the higher frame of n.º 2 for
  a motorcycle or car.

## Modelling choices
* The penalty is an alternative: prison up to a maximum number of months, or a fine ("pena de multa") up to a maximum
  number of days. Only the maxima are given by the text; minima come from the general penal code and are not stated.
* "habilitado nos termos do Código da Estrada" is the `Bool` input `habilitado`; "via pública ou equiparada" is
  `viaPublicaOuEquiparada`. "motociclo ou automóvel" is `motocicloOuAutomovel`.
* n.º 2 applies "nos termos do número anterior", so only when the conduct of n.º 1 is present.

## What the theorems show
* The n.º 2 frame is exactly double the n.º 1 frame in both alternatives (`art3_n2_dobro`).

## Left out
* All articles of the `anexo` in this batch (the 1998 reprint of the Código da Estrada, coimas in escudos): they are
  triaged as superseded by the republished text in Lei 72/2013 [anexo].
-/

namespace Law.Acts.DL_2_1998.P001

/-- Maximum penalty, alternatively prison (months) or fine (days). -/
structure PenaMax where
  prisaoMesesAte : Nat
  multaDiasAte : Nat
  deriving DecidableEq, Repr

/-- Source: DL 2/1998 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Frame for driving a motor vehicle without being
licensed: prison up to 1 year or fine up to 120 days. -/
def art3_n1 : PenaMax := ⟨12, 120⟩

/-- Source: DL 2/1998 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Frame when the vehicle is a motorcycle or car:
prison up to 2 years or fine up to 240 days. -/
def art3_n2 : PenaMax := ⟨24, 240⟩

/-- Source: DL 2/1998 [decreto] art. 3 n.os 1 e 2 (vigor 1900-01-01). Maximum penalty for driving a motor vehicle on a
public road or equivalent without being licensed under the Código da Estrada; `none` if the offence is not made out. -/
def art3 (viaPublicaOuEquiparada habilitado motocicloOuAutomovel : Bool) : Option PenaMax :=
  if viaPublicaOuEquiparada && !habilitado then
    some (if motocicloOuAutomovel then art3_n2 else art3_n1)
  else none

/-- The n.º 2 frame is double the n.º 1 frame, in both alternatives. -/
theorem art3_n2_dobro :
    art3_n2.prisaoMesesAte = 2 * art3_n1.prisaoMesesAte ∧ art3_n2.multaDiasAte = 2 * art3_n1.multaDiasAte := by
  decide

/-- The offence is made out exactly when the road is public (or equivalent) and the driver is not licensed. -/
theorem art3_punido_iff (v h m : Bool) : (art3 v h m).isSome = true ↔ (v = true ∧ h = false) := by
  cases v <;> cases h <;> cases m <;> simp [art3]

/-- Where the offence is made out, a motorcycle or car never gets a lower maximum than another vehicle. -/
theorem art3_veiculo_mais_grave (p : PenaMax) (h1 : art3 true false true = some p) :
    art3_n1.prisaoMesesAte ≤ p.prisaoMesesAte ∧ art3_n1.multaDiasAte ≤ p.multaDiasAte := by
  simp [art3, art3_n2, art3_n1] at h1
  subst h1; decide

end Law.Acts.DL_2_1998.P001
