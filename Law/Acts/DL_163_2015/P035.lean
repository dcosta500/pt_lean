import Law.Common

/-!
# DL 163/2015, art. 34 — Sanções acessórias e medidas cautelares

Formalized:
* art. 34 n.º 1: the ANAC and the GAMA may impose the accessory sanction of suspension of the
  «licença, qualificação, averbamento ou certificado de organização de formação», «pelo período
  máximo de dois anos», «em simultâneo com a aplicação da coima correspondente às contraordenações
  previstas no n.º 1 do artigo 16.º».
* art. 34 n.º 2: the punishment «pode ser publicitada» under art. 13 of the regime of civil
  aeronautical contraordenações (DL 10/2004).

Modelling choices:
* Whether the offence is one of those listed in art. 16 n.º 1 (the «muito graves» under Reg. (UE)
  2015/340 and Reg. (UE) 2018/1139, alíneas a) to mm) as read from the DB) is an input
  `inArt16n1`; offences of art. 16 n.º 2 (graves) and n.º 3 (leves), or of other articles, fall
  outside the accessory sanction of n.º 1.
* The requirements of secção ii of capítulo ii of DL 10/2004 and of art. 21 RGCO (DL 433/82), to
  which n.º 1 refers, were not read here; they are a single `Bool` input `refRequirementsMet`.
  Likewise the conditions of art. 13 DL 10/2004 for publicity are a `Bool` input.
* The sanction is discretionary («podem»): the definitions say when it is *permitted*.
* Duration is counted in whole months; «dois anos» = 24 months. A zero-length suspension is not a
  suspension, so the duration must be positive.

Notes (not findings):
* Several art. 16 n.º 1 offences are committed by persons holding none of the four titles (e.g.
  a) acting without a licence, aa) acting as AeMC without approval); for them the accessory
  sanction has nothing to bite on. This is a limit of the remedy, not an inconsistency.
* The heading mentions «medidas cautelares» but the article contains none.

Findings: none.
-/

namespace Law.Acts.DL_163_2015.P035

/-- The two authorities named in art. 34 n.º 1. -/
inductive Authority
  | ANAC
  | GAMA
  deriving DecidableEq, Repr

/-- The titles that may be suspended under art. 34 n.º 1. -/
inductive SuspendableTitle
  | licenca
  | qualificacao
  | averbamento
  | certificadoOrganizacaoFormacao
  deriving DecidableEq, Repr

/-- Source: DL 163/2015 [corpo] art. 34 n.º 1 (vigor 2020-11-05). Maximum suspension, «dois anos», in months. -/
def maxSuspensionMonths : Nat := 24

/-- A proposed accessory suspension decision. -/
structure SuspensionDecision where
  authority : Authority
  title : SuspendableTitle
  /-- the offence is one of those listed in art. 16 n.º 1 -/
  inArt16n1 : Bool
  /-- the coima for that offence is applied in the same decision («em simultâneo») -/
  coimaAppliedSimultaneously : Bool
  /-- requirements of DL 10/2004 cap. ii secção ii and art. 21 RGCO (not modelled) -/
  refRequirementsMet : Bool
  /-- suspension length in months -/
  months : Nat
  deriving Repr

/-- Source: DL 163/2015 [corpo] art. 34 n.º 1 (vigor 2020-11-05). The accessory suspension is permitted only
for an art. 16 n.º 1 offence, together with its coima, for a positive period of at most two years. -/
def suspensionPermitted (d : SuspensionDecision) : Bool :=
  d.inArt16n1 && d.coimaAppliedSimultaneously && d.refRequirementsMet &&
    decide (0 < d.months) && decide (d.months ≤ maxSuspensionMonths)

/-- Source: DL 163/2015 [corpo] art. 34 n.º 2 (vigor 2020-11-05). A punishment for a contraordenação may be
publicised, subject to art. 13 DL 10/2004 (conditions as an input). -/
def publicityPermitted (punishedForContraordenacao art13ConditionsMet : Bool) : Bool :=
  punishedForContraordenacao && art13ConditionsMet

/-- No suspension can stand alone: without the simultaneous coima it is never permitted. -/
theorem no_suspension_without_coima (d : SuspensionDecision)
    (h : d.coimaAppliedSimultaneously = false) : suspensionPermitted d = false := by
  simp [suspensionPermitted, h]

/-- Offences outside art. 16 n.º 1 (graves, leves, or under other articles) never carry it. -/
theorem no_suspension_outside_art16n1 (d : SuspensionDecision)
    (h : d.inArt16n1 = false) : suspensionPermitted d = false := by
  simp [suspensionPermitted, h]

/-- Any permitted suspension lasts at most 24 months, whatever the authority or title. -/
theorem permitted_le_two_years (d : SuspensionDecision)
    (h : suspensionPermitted d = true) : d.months ≤ 24 := by
  simp [suspensionPermitted, maxSuspensionMonths] at h
  omega

/-- The ceiling is the only limit on length: shortening a permitted suspension keeps it permitted. -/
theorem shorter_still_permitted (d : SuspensionDecision) (m : Nat)
    (h : suspensionPermitted d = true) (hm : 0 < m) (hle : m ≤ d.months) :
    suspensionPermitted { d with months := m } = true := by
  simp only [suspensionPermitted, maxSuspensionMonths, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, _⟩, h5⟩ := h
  exact ⟨⟨⟨⟨h1, h2⟩, h3⟩, hm⟩, by omega⟩

/-- The rule is the same for ANAC and GAMA. -/
theorem authority_irrelevant (d : SuspensionDecision) (a : Authority) :
    suspensionPermitted { d with authority := a } = suspensionPermitted d := rfl

end Law.Acts.DL_163_2015.P035
