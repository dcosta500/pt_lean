import Law.Common

/-!
# DLR 21/2013/M (Madeira pupil statute), batch 014

## Articles formalized
DLR 21/2013/M art. 47 (contraordenação of parents / encarregados de educação: offence, coima, one auto per
educando, global cap per school, alternative sanction of loss of school support, competences, destination of the
proceeds, sanction for non-payment, maximum duration of the alternative sanction).

## Modelling choices and readings
* The coima amounts are not numbers in the text: they are the maximum support for escalão II pupils for buying
  textbooks, set by the regulation on ação social educativa. They are parameters: `maxEscalaoII : Level → Cents`
  (per year/cycle attended) and `cap3Ciclo` (the highest escalão II maximum for a 3.º ciclo pupil, n.º 4).
* N.º 1: the offence needs (i) conscious and repeated non-compliance with the duties of art. 46 n.º 2 (read from the
  DB: enrolment / attendance duties and appearing at school), by parents of a minor pupil, and (ii) refusal,
  non-appearance or ineffectiveness of the parental-training sessions determined under art. 46. Both are judgment
  facts and enter as `Bool` inputs.
* N.os 3–4: one auto per educando, each at the n.º 2 amount for that child's level; when there is more than one
  educando the global amount in the same school is capped by `cap3Ciclo`. How the cap is split between autos is not
  stated; only the global total is modelled. Children in different schools are counted per school.
* N.º 5: the alternative sanction (privation of school support and restitution) is available only when the pupils
  benefit from ação social educativa and "o seu benefício para o aluno não esteja a ser realizado" (a `Bool` input);
  it is a power ("podem ser aplicadas").
* N.º 9 b): the doubled coima doubles the amount "previsto nos n.os 2, 3 ou 4", i.e. the (capped) amount; so the
  doubled total stays within twice the cap (`art47_double_le_twice_cap`).
* N.º 10: the alternative sanction lasts at most one school year; n.º 9 a) may add the following school year.

## Notes (not findings)
* N.º 1 requires "incumprimento consciente" while n.º 6 makes negligence punishable; read as covering conscious
  negligence. Not modelled further.
* N.º 7 c) names the "Secretário Regional da Educação e Recursos Humanos" (the department name of 2013).

## Findings
* N.º 4 (depends on the reading and on the regulation) caps the multi-educando total at the 3.º
  ciclo escalão II maximum, while n.º 2 alone (one educando) has no cap. If the cap covers pupils of
  every level and the regulation fixes, for the level attended (e.g. secundário), an escalão II
  maximum above the 3.º ciclo one, a parent with two such children in the same school pays less in
  total than a parent with one (`art47_two_children_pay_less_than_one`). If no level has a maximum
  above the 3.º ciclo one, or if the cap only covers pupils of the ensino básico, the defect
  disappears. The regulation is not in the DB; `coimaTotal` applies the cap to every level.

## Left out
No number of art. 47: each of n.os 1 to 10 has a definition.
-/

namespace Law.Acts.DLR_21_2013_M.P014

open Law

/-- Year or cycle of schooling attended by the educando (the coima depends on it). -/
inductive Level where
  | ciclo1 | ciclo2 | ciclo3 | secundario
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 1 (vigor 1900-01-01). The contraordenação: conscious and repeated
non-compliance by parents of a minor pupil with the art. 46 n.º 2 duties, together with refusal, non-appearance
or ineffectiveness of the parental-training sessions determined under art. 46. -/
def isOffence (pupilMinor consciousReiterated sessionsDetermined
    refused notAppeared ineffective : Bool) : Bool :=
  pupilMinor && consciousReiterated && sessionsDetermined && (refused || notAppeared || ineffective)

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 6 (vigor 1900-01-01). Negligence is punishable: the offence of
n.º 1 is punished whether committed with intent or negligently. -/
def punishable (offence : Bool) (_negligent : Bool) : Bool := offence

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 2 (vigor 1900-01-01). Coima for one educando: the maximum
escalão II textbook support for the year/cycle attended (parameter from the ação social educativa regulation). -/
def coimaOne (maxEscalaoII : Level → Cents) (l : Level) : Cents := maxEscalaoII l

/-- Sum of the per-educando autos (n.º 3: one auto per educando). -/
def sumAutos (maxEscalaoII : Level → Cents) : List Level → Cents
  | [] => 0
  | l :: ls => coimaOne maxEscalaoII l + sumAutos maxEscalaoII ls

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 3 (vigor 1900-01-01). Number of autos: one per educando concerned. -/
def numAutos (children : List Level) : Nat := children.length

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 4 (vigor 1900-01-01). Global coima for the educandos of one
parent in the same school: the sum of the autos, capped (only when there is more than one educando) by the highest
escalão II maximum for a 3.º ciclo pupil. -/
def coimaTotal (maxEscalaoII : Level → Cents) (cap3Ciclo : Cents) (children : List Level) : Cents :=
  let s := sumAutos maxEscalaoII children
  if children.length > 1 then min s cap3Ciclo else s

/-- Sanction imposed under n.os 2–5. -/
inductive Sanction where
  | coima (amount : Cents)
  /-- privation of school support and its restitution (n.º 5) -/
  | privationSupport
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 5 (vigor 1900-01-01). The alternative sanction (privation of
school support and restitution) may replace the coima only for beneficiaries of ação social educativa and provided
the benefit is not being realised for the pupil. -/
def alternativeAvailable (aseBeneficiary benefitNotRealised : Bool) : Bool :=
  aseBeneficiary && benefitNotRealised

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 5 (vigor 1900-01-01). Sanction applied: the alternative one when
the authority chooses it and it is available, otherwise the coima of n.os 2–4. -/
def sanction (maxEscalaoII : Level → Cents) (cap3Ciclo : Cents) (children : List Level)
    (aseBeneficiary benefitNotRealised chooseAlternative : Bool) : Sanction :=
  if chooseAlternative && alternativeAvailable aseBeneficiary benefitNotRealised then .privationSupport
  else .coima (coimaTotal maxEscalaoII cap3Ciclo children)

/-- Who acts in the proceedings. -/
inductive Authority where
  | schoolDirector | inspecaoRegionalEducacao | secretarioRegionalEducacao
  deriving DecidableEq, Repr

inductive Step where
  | autoNoticia | instrucao | aplicacaoCoima
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 7 (vigor 1900-01-01). Competences: the school director drafts
the autos, the Inspeção Regional de Educação instructs, the Secretário Regional (subdelegable) applies the coima. -/
def competent : Step → Authority
  | .autoNoticia => .schoolDirector
  | .instrucao => .inspecaoRegionalEducacao
  | .aplicacaoCoima => .secretarioRegionalEducacao

inductive Destination where
  | fundoEscolar | regiao
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 8 (vigor 1900-01-01). Proceeds of the coimas: school fund in
schools with 2.º/3.º ciclo and/or secundário, the Região Autónoma da Madeira otherwise. -/
def destination (schoolHas2or3CicloOrSec : Bool) : Destination :=
  if schoolHas2or3CicloOrSec then .fundoEscolar else .regiao

/-- Consequence of non-payment under n.º 9. -/
inductive NonPayment where
  | none
  /-- privation, in the following school year, of textbook support -/
  | privationNextYear
  | doubleCoima (amount : Cents)
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 9 (vigor 1900-01-01). Non-payment (imputable to the parent or
pupil) of the coima or of the restitution may lead, by decision of the school director: a) after the alternative
sanction, to privation of textbook support in the next school year; b) otherwise, to a coima of twice the n.os 2–4
amount. -/
def nonPayment (imputable directorDecides : Bool) (s : Sanction) : NonPayment :=
  if imputable && directorDecides then
    match s with
    | .privationSupport => .privationNextYear
    | .coima a => .doubleCoima (2 * a)
  else .none

/-- Source: DLR 21/2013/M [corpo] art. 47 n.º 10 (vigor 1900-01-01). Maximum duration, in school years, of the
alternative sanction of n.º 5; the n.º 9 a) privation in the following year is additional. -/
def maxAlternativeYears (nonPaymentPrivation : Bool) : Nat :=
  1 + (if nonPaymentPrivation then 1 else 0)

/-! ## Theorems -/

/-- Without the parental-training sessions having been determined, there is no offence, however serious the
non-compliance. -/
theorem art47_needs_sessions (m c r n i : Bool) : isOffence m c false r n i = false := by
  cases m <;> cases c <;> rfl

/-- With more than one educando, the global coima never exceeds the 3.º ciclo cap. -/
theorem art47_total_le_cap (f : Level → Cents) (cap : Cents) (ch : List Level) (h : ch.length > 1) :
    coimaTotal f cap ch ≤ cap := by
  simp only [coimaTotal, h, if_true]
  exact Int.min_le_right _ _

/-- The doubled coima of n.º 9 b) stays within twice the cap when there is more than one educando. -/
theorem art47_double_le_twice_cap (f : Level → Cents) (cap : Cents) (ch : List Level) (h : ch.length > 1)
    (a : Cents) (hs : nonPayment true true (.coima (coimaTotal f cap ch)) = .doubleCoima a) : a ≤ 2 * cap := by
  simp only [nonPayment, Bool.and_self, if_true, NonPayment.doubleCoima.injEq] at hs
  have := art47_total_le_cap f cap ch h
  unfold Cents at *
  omega

/-- Finding (depends on the reading and on the regulation): if the cap of art. 47 n.º 4 covers every
level and the escalão II maximum of a level exceeds the 3.º ciclo one (`hcap`), two children at that
level in the same school cost the parent less than one. Otherwise there is no such defect. -/
theorem art47_two_children_pay_less_than_one (f : Level → Cents) (cap : Cents) (l : Level)
    (hcap : cap < f l) : coimaTotal f cap [l, l] < coimaTotal f cap [l] := by
  simp only [coimaTotal, sumAutos, coimaOne, List.length]
  simp only [show (0 + 1 + 1 > 1) from by decide, if_true, show ¬ (0 + 1 > 1) from by decide, if_false]
  unfold Cents at *
  omega

/-- The alternative sanction is never available to non-beneficiaries of ação social educativa: they always get a
coima. -/
theorem art47_nonbeneficiary_gets_coima (f : Level → Cents) (cap : Cents) (ch : List Level) (b c : Bool) :
    sanction f cap ch false b c = .coima (coimaTotal f cap ch) := by
  cases b <;> cases c <;> rfl

end Law.Acts.DLR_21_2013_M.P014
