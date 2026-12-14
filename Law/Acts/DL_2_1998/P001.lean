import Law.Common

/-!
# Decreto-Lei n.º 2/98 (decreto), batch 001

## Formalized
* decreto art. 3: unlicensed driving of a motor vehicle on a public road (crime), with the higher frame of n.º 2 for
  a motorcycle or car.
* anexo art. 23: visibility is reduced or insufficient when the driver cannot see the whole width of the carriageway
  over at least 50 m.

## Modelling choices
* The penalty is an alternative: prison up to a maximum number of months, or a fine ("pena de multa") up to a maximum
  number of days. Only the maxima are given by the text; minima come from the general penal code and are not stated.
* "habilitado nos termos do Código da Estrada" is the `Bool` input `habilitado`; "via pública ou equiparada" is
  `viaPublicaOuEquiparada`. "motociclo ou automóvel" is `motocicloOuAutomovel`.
* n.º 2 applies "nos termos do número anterior", so only when the conduct of n.º 1 is present.

## Theorems
None: the article is a plain rule and any theorem would restate the definition.

## Left out
* All other articles of the `anexo` in this batch (the 1998 reprint of the Código da Estrada, coimas in escudos): they are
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

/-- Source: DL 2/1998 [anexo] art. 23 (vigor 1900-01-01). Visibility is reduced or insufficient when the driver cannot
see the whole width of the carriageway over an extent of at least 50 m; the input is the metres over which it can be seen. -/
def visibilidadeReduzida (extensaoVisivelMetros : Nat) : Bool := decide (extensaoVisivelMetros < 50)

end Law.Acts.DL_2_1998.P001
