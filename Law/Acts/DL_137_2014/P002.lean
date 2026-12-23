import Law.Common

/-!
# DL 137/2014 — art. 83 (Normas transitórias): succession of QREN / PRODER / PRRN / PROMAR managing authorities

## Validity
The act is not revoked: DL 5/2023 art. 73 a) makes it subsidiary to the rules of Portugal 2030. But
DL 5/2023 passes these powers on to other bodies, and the DB does not mark it in art. 83:
* DL 5/2023 art. 72 n.º 1, since 2023-01-26 (art. 74): "A CIC Portugal 2030 assume as competências
  da comissão interministerial de coordenação do Acordo de Parceria - CIC Portugal 2020."
* DL 5/2023 art. 72 n.os 2 and 3: the managing authorities of the mainland programmes, of the PDR
  2020, of the PRORURAL+ and of the PRODERAM 2020 are extinguished "nas condições previstas nos
  números seguintes", and the authorities of Portugal 2030 and of the PEPAC take over their powers,
  as they do those of the Mar 2020. For the mainland the date is not 2023-01-26: a despacho fixes it
  for each authority (n.os 4 and 5). Those of the autonomous regions follow the terms "a estabelecer
  pelos competentes membros dos respetivos governos regionais" (n.º 12). None of these acts is in
  the articles read here.

So the authorities of `NewAuthority` are in turn succeeded, which `successor` does not follow.

## Articles formalized (`DL 137/2014 [corpo]`)
83 (n.os 4, 5, 6, 9, 10, 14 and 15).

## Modelling choices and readings
* n.º 4: the successor of each 2007-2013 programme is a total function `successor`. Regional programmes of the
  continent are identified by a region index (`d`: "o PO regional equivalente"), so the index is carried over.
* n.os 5 and 6: the succession "produz efeitos mediante despacho ... publicado na 2.ª série do
  Diário da República". a)-e) need the despacho of n.º 5, f)-g) that of n.º 6. The publication date
  is an input (`Option Date`); the date of extinction is fixed by the despacho and is also an input
  (`extinctionDate`). The succession is read as effective on
  `t` once the despacho is published and `t` has reached the extinction date it fixes.
* n.º 9: the designations of gestor, etc. are extinguished on the date of publication of the despachos of n.os 5 and 6.
  n.º 10: the despacho may keep in office those considered indispensable; this is a `Bool` input
  (`keptByDespacho`) because the text leaves it to the despacho and to judgment ("indispensáveis").
* n.º 14: "durante o período de um ano a contar da data da entrada em vigor": the last day is the same calendar day one
  year later (29 February moves to the last day of February). It is a period in which the procedures
  are allowed, so its end does not move to an open day. The entry-into-force date is a parameter.
  The act sets none, and was published on Friday 2014-09-12, so it entered into force on the 5th day
  after, 2014-09-17 (Lei 74/98 art. 2 n.º 2), and the period ended on 2015-09-17
  (`negotiation_boundary`). Negotiation procedures are allowed in that period "sem prejuízo dos
  limiares" of Directive 2004/18/CE; those thresholds are not in the text and are not modelled, so
  `negotiationAllowed` is only the national permission.
* n.º 15: modelled as the choice of who exercises the competence of art. 26 n.º 1 a).

## Findings
None.

## Left out
n.os 7 and 8: the succession in the autonomous regions follows terms set by the regional
governments, and takes effect by despacho of their member, as in n.os 5 and 6; `OldProgramme` has
only the programmes of the mainland. n.os 1, 2, 3, 11, 12, 13 and 16 (assumption of competences,
deliberations, transfer of staff, acts needed to start the programmes, the FEAC authority):
organisational, with no decidable condition. n.º 3 (extinction) is carried by the effect rule for
n.º 4 a)-g).
-/

namespace Law.Acts.DL_137_2014.P002

open Law

/-- Programmes of the 2007-2013 period whose managing authorities are dealt with in art. 83 n.º 4. -/
inductive OldProgramme where
  | poph | compete | povt
  /-- a regional operational programme of the continent, with a region index -/
  | regional (region : Nat)
  | atFeder | atFse
  | proder | prrn | promar
  deriving DecidableEq, Repr

/-- Managing authorities of Portugal 2020 named in art. 83 n.º 4. -/
inductive NewAuthority where
  | poInclusaoSocialEmprego
  | poCompetitividadeInternacionalizacao
  | poSustentabilidadeEficiencia
  /-- the managing authority of the regional PO of the same region -/
  | regional (region : Nat)
  | poAssistenciaTecnica
  | pdr2020
  | mar2020
  deriving DecidableEq, Repr

/-- Source: DL 137/2014 [corpo] art. 83 n.º 4 a) a g) (vigor 1900-01-01). Which Portugal 2020 managing authority assumes
each old programme. -/
def successor : OldProgramme → NewAuthority
  | .poph => .poInclusaoSocialEmprego
  | .compete => .poCompetitividadeInternacionalizacao
  | .povt => .poSustentabilidadeEficiencia
  | .regional r => .regional r
  | .atFeder => .poAssistenciaTecnica
  | .atFse => .poAssistenciaTecnica
  | .proder => .pdr2020
  | .prrn => .pdr2020
  | .promar => .mar2020

/-- Which paragraph supplies the despacho on which the succession depends: n.º 5 (members of the Government of
art. 23 n.º 3) or n.º 6 (agriculture and sea). -/
inductive DespachoKind where
  | n5 | n6
  deriving DecidableEq, Repr

/-- Source: DL 137/2014 [corpo] art. 83 n.os 4, 5 e 6 (vigor 1900-01-01). n.º 5 governs alíneas a) to e), n.º 6 governs
alíneas f) and g). -/
def despachoKind : OldProgramme → DespachoKind
  | .proder => .n6
  | .prrn => .n6
  | .promar => .n6
  | _ => .n5

/-- Inputs for the effect of the succession of one programme. -/
structure Despacho where
  /-- publication date in the 2.ª série do Diário da República, if published -/
  published : Option Date
  /-- date of extinction fixed by the despacho -/
  extinctionDate : Date

/-- Source: DL 137/2014 [corpo] art. 83 n.os 3, 5 e 6 (vigor 1900-01-01). The old authority is extinct and the new one
has assumed its competences on `t` only when the despacho is published and its extinction date has been reached. -/
def successionEffective (d : Despacho) (t : Date) : Bool :=
  match d.published with
  | none => false
  | some p => decide (p ≤ t) && decide (d.extinctionDate ≤ t)

/-- Source: DL 137/2014 [corpo] art. 83 n.os 9 e 10 (vigor 1900-01-01). The designations of gestor, gestores de eixo
ou de fundo, coordenadores, chefes de projeto and secretários técnicos are extinguished from the publication of the
despacho, except for those the despacho keeps in office as indispensable (`keptByDespacho`, a judgment). -/
def designationExtinct (published : Option Date) (keptByDespacho : Bool) (t : Date) : Bool :=
  match published with
  | none => false
  | some p => decide (p ≤ t) && !keptByDespacho

/-- Last day of the period of one year counted from `entry`; 29 February moves to the last day of February. -/
def oneYearEnd (entry : Date) : Date :=
  ⟨entry.y + 1, entry.m, min entry.d (Date.daysInMonth (entry.y + 1) entry.m)⟩

/-- Source: DL 137/2014 [corpo] art. 83 n.º 14 (vigor 1900-01-01). Negotiation procedures may be used for goods and
services for the governance bodies (`forGovernanceBodies`) from the entry into force to the end of one year after it.
The thresholds of Directive 2004/18/CE are unaffected and not modelled. -/
def negotiationAllowed (entry t : Date) (forGovernanceBodies : Bool) : Bool :=
  forGovernanceBodies && decide (entry ≤ t) && decide (t ≤ oneYearEnd entry)

/-- Who exercises the competence of art. 26 n.º 1 a). -/
inductive Exerciser where
  | presidenteComissaoDiretiva
  | orgaoCoordenacaoTecnicaGeralComGestoresQren
  deriving DecidableEq, Repr

/-- Source: DL 137/2014 [corpo] art. 83 n.º 15 (vigor 1900-01-01). While the president of the comissão diretiva of a
thematic, regional-continente or technical-assistance PO is not designated, the competence of art. 26 n.º 1 a) belongs to
the órgão de coordenação técnica geral dos FEEI together with the gestores of the QREN POs. -/
def exerciserArt26 (presidentDesignated : Bool) : Exerciser :=
  if presidentDesignated then .presidenteComissaoDiretiva else .orgaoCoordenacaoTecnicaGeralComGestoresQren

/-- Two old programmes (FEDER and FSE technical assistance) merge into one successor, so `successor` is not injective. -/
theorem successor_not_injective : ¬ ∀ a b, successor a = successor b → a = b := by
  intro h
  have := h .atFeder .atFse rfl
  cases this

/-- Only the two pairs (TA FEDER, TA FSE) and (PRODER, PRRN) share a successor. -/
theorem successor_eq_iff (a b : OldProgramme) :
    successor a = successor b → a = b ∨ (a = .atFeder ∧ b = .atFse) ∨ (a = .atFse ∧ b = .atFeder)
      ∨ (a = .proder ∧ b = .prrn) ∨ (a = .prrn ∧ b = .proder) := by
  cases a <;> cases b <;> simp [successor] <;> intro h <;> simp_all

/-- A regional programme is always taken over by the regional authority of the same region. -/
theorem regional_same_region (r : Nat) : successor (.regional r) = .regional r := rfl

/-- Without a published despacho nothing takes effect, whatever the date. -/
theorem no_effect_without_despacho (e t : Date) : successionEffective ⟨none, e⟩ t = false := rfl

/-- Succession never takes effect before the extinction date fixed by the despacho. -/
theorem no_effect_before_extinction (d : Despacho) (t : Date) (h : t < d.extinctionDate) :
    successionEffective d t = false := by
  unfold successionEffective
  have : ¬ d.extinctionDate ≤ t := by
    intro h2
    have h1 : t.key < d.extinctionDate.key := h
    have h3 : d.extinctionDate.key ≤ t.key := h2
    omega
  cases d.published <;> simp [this]

/-- With the entry into force on 2014-09-17, n.º 14 allows the negotiation procedures from that day
up to and including 2015-09-17. -/
theorem negotiation_boundary :
    negotiationAllowed ⟨2014, 9, 17⟩ ⟨2015, 9, 17⟩ true = true ∧
    negotiationAllowed ⟨2014, 9, 17⟩ ⟨2015, 9, 18⟩ true = false ∧
    negotiationAllowed ⟨2014, 9, 17⟩ ⟨2014, 9, 16⟩ true = false := by decide

/-- Entry into force on 29 February: the year ends on 28 February of the next (non-leap) year. -/
theorem leap_day_end : oneYearEnd ⟨2016, 2, 29⟩ = ⟨2017, 2, 28⟩ := by decide

/-- Never allowed for goods and services that are not for the governance bodies. -/
theorem negotiation_needs_governance (entry t : Date) : negotiationAllowed entry t false = false := rfl

end Law.Acts.DL_137_2014.P002
