import Law.Common

/-!
# Lei 34/1987 (crimes de responsabilidade dos titulares de cargos políticos), arts. 33–35, 37, 39, 43

Articles formalized:
* art. 33 — President of the Republic: forum (Plenário do STJ) and the initiative of the process
  (proposal by one fifth, deliberation by two thirds of the deputies *em efectividade de funções*).
* arts. 34, 35, 37, 39 — detention shield and suspension rule for deputies to the AR, members of the
  Government, deputies to a regional Legislative Assembly and members of a Regional Government;
  forum of the President of the AR (art. 34 n.º 3) and of the Prime Minister (art. 35 n.º 4);
  extension of art. 35 n.º 2 to the Representantes da República (art. 35 n.º 3).
* art. 43 — witness lists and new documents may be changed until three days before the date
  designated for the start of trial; a postponement does not move that limit.

Modelling choices:
* The maximum prison penalty is given in whole months; "superior a 3 anos" is `> 36` months.
* "dois terços"/"um quinto" are compared exactly by cross-multiplication against the number of
  deputies in office (not those present), so an absence or abstention counts against the initiative.
* Art. 43: dates are day numbers (`Law.Date.toDays`); "até três dias antes" is read as
  `act day + 3 ≤ designated day`. The designated day is the original one (postponement irrelevant).
* "crime do tipo referido no número anterior" (n.º 2 of arts. 34, 35, 37, 39) is read as the crime
  description (doloso, max > 3 years); flagrante delito is a circumstance of the arrest, not of the
  crime type. The alternative reading (also requiring flagrante) is encoded and compared
  (`suspension_readings_differ`).

Notes (not findings):
* Art. 35 n.º 3 extends only "o disposto no número anterior" (the suspension rule, n.º 2) to the
  Representantes da República; the detention shield of n.º 1 is not extended by this article.
* Arts. 34, 35, 37 and 39 use the same exception wording; one predicate encodes all four
  (`detention_exception_uniform`).

Findings: none.
Left out: the competence of the deciding Assembly beyond who decides (organisational).
-/

namespace Law.Acts.Lei_34_1987.P014

open Law

/-! ## Art. 33 — President of the Republic -/

/-- Courts that try office holders under this chapter. -/
inductive Forum where
  | stjPlenario
  | relacaoLisboaPlenarioRecursoSTJ
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 33 n.º 1 (vigor 1900-01-01). The PR answers before the Plenário do STJ. -/
def forumPresidente : Forum := .stjPlenario

/-- Source: Lei 34/1987 [corpo] art. 33 n.º 2 (vigor 1900-01-01). Initiative: proposal by ≥ 1/5 and approval by ≥ 2/3 of the deputies in office. -/
def initiativePR (inOffice proposers votesFor : Nat) : Bool :=
  decide (5 * proposers ≥ inOffice) && decide (3 * votesFor ≥ 2 * inOffice)

/-- Any deliberation that passes also had enough votes to have been proposed: the proposal hurdle
never binds once two thirds vote in favour, provided the proposers are among the supporters. -/
theorem twoThirds_implies_fifth (n v : Nat) (h : 3 * v ≥ 2 * n) : 5 * v ≥ n := by omega

/-- Monotone in votes: more votes in favour never defeat an initiative. -/
theorem initiativePR_mono (n p v v' : Nat) (hv : v ≤ v')
    (h : initiativePR n p v = true) : initiativePR n p v' = true := by
  simp [initiativePR] at *; omega

/-- Absences count against: the threshold is fixed by the number in office, so with `n` in office
and only `k < 2n/3` present, the initiative fails however the present deputies vote. -/
theorem absences_block (n p k v : Nat) (hv : v ≤ k) (hk : 3 * k < 2 * n) :
    initiativePR n p v = false := by
  simp [initiativePR]; intro _; omega

/-! ## Arts. 34, 35, 37, 39 — detention shield and suspension -/

/-- The crime charged or underlying the arrest. -/
structure Crime where
  doloso : Bool
  /-- Upper limit of the prison penalty, in months. -/
  maxPrisonMonths : Nat
  deriving Repr

/-- Office holders covered by arts. 34–39 in this batch. -/
inductive Office where
  | deputadoAR
  | membroGoverno
  | deputadoALR
  | membroGovernoRegional
  | representanteRepublica
  deriving DecidableEq, Repr

/-- Body whose authorization/decision is required. -/
inductive Body where
  | assembleiaRepublica
  | assembleiaLegislativa
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 34 n.º 1 (vigor 2022-03-21). "crime doloso a que corresponda pena de prisão cujo limite máximo seja superior a 3 anos". -/
def seriousCrime (c : Crime) : Bool := c.doloso && decide (c.maxPrisonMonths > 36)

/-- Source: Lei 34/1987 [corpo] art. 34 n.º 1 (vigor 2022-03-21). Detention of a deputy without authorization only for a serious crime AND in flagrante delito. -/
def mayDetainWithoutAuth (c : Crime) (flagrante : Bool) : Bool := seriousCrime c && flagrante

/-- Source: Lei 34/1987 [corpo] art. 35 n.º 1 (vigor 2022-03-21). Same detention shield for members of the Government (authorization by the AR). -/
def mayDetainMembroGovernoWithoutAuth (c : Crime) (flagrante : Bool) : Bool :=
  seriousCrime c && flagrante

/-- Source: Lei 34/1987 [corpo] art. 37 n.º 1 (vigor 2022-03-21). Same shield for regional deputies (authorization by their Assembleia Legislativa). -/
def mayDetainDeputadoALRWithoutAuth (c : Crime) (flagrante : Bool) : Bool :=
  seriousCrime c && flagrante

/-- Source: Lei 34/1987 [corpo] art. 39 n.º 1 (vigor 2022-03-21). Same shield for members of a Regional Government (authorization by the Assembleia Legislativa). -/
def mayDetainMembroGRWithoutAuth (c : Crime) (flagrante : Bool) : Bool :=
  seriousCrime c && flagrante

/-- Source: Lei 34/1987 [corpo] art. 34 n.º 1 (vigor 2022-03-21). Body that must authorize detention, where the article grants a shield
(art. 34 n.º 1, 35 n.º 1, 37 n.º 1, 39 n.º 1); `none` where the articles in this batch grant none. -/
def authorizingBody : Office → Option Body
  | .deputadoAR => some .assembleiaRepublica
  | .membroGoverno => some .assembleiaRepublica
  | .deputadoALR => some .assembleiaLegislativa
  | .membroGovernoRegional => some .assembleiaLegislativa
  | .representanteRepublica => none

/-- Body that decides the suspension after a definitive accusation (n.º 2 of each article;
art. 35 n.º 3 extends art. 35 n.º 2 to the Representantes da República). -/
def suspensionBody : Office → Body
  | .deputadoAR => .assembleiaRepublica
  | .membroGoverno => .assembleiaRepublica
  | .deputadoALR => .assembleiaLegislativa
  | .membroGovernoRegional => .assembleiaLegislativa
  | .representanteRepublica => .assembleiaRepublica

/-- Outcome of the suspension decision. -/
inductive Suspension where
  | mandatory
  | discretionary
  | notYet
  deriving DecidableEq, Repr

/-- Source: Lei 34/1987 [corpo] art. 34 n.º 2 (vigor 2022-03-21). After definitive accusation the Assembly decides; suspension is mandatory for a crime of the n.º 1 type (doloso, max > 3 years). -/
def suspension (accusedDefinitively : Bool) (c : Crime) : Suspension :=
  if !accusedDefinitively then .notYet
  else if seriousCrime c then .mandatory else .discretionary

/-- Source: Lei 34/1987 [corpo] art. 35 n.º 2 (vigor 2022-03-21). Same suspension rule for members of the Government (decided by the AR). -/
def suspensionMembroGoverno (accused : Bool) (c : Crime) : Suspension := suspension accused c

/-- Source: Lei 34/1987 [corpo] art. 35 n.º 3 (vigor 2022-03-21). Art. 35 n.º 2 applies to the Representantes da República. -/
def suspensionRepresentante (accused : Bool) (c : Crime) : Suspension := suspensionMembroGoverno accused c

/-- Source: Lei 34/1987 [corpo] art. 37 n.º 2 (vigor 2022-03-21). Same suspension rule for regional deputies (their Assembleia Legislativa decides). -/
def suspensionDeputadoALR (accused : Bool) (c : Crime) : Suspension := suspension accused c

/-- Source: Lei 34/1987 [corpo] art. 39 n.º 2 (vigor 2022-03-21). Same suspension rule for members of a Regional Government. -/
def suspensionMembroGR (accused : Bool) (c : Crime) : Suspension := suspension accused c

/-- Alternative reading of "crime do tipo referido no número anterior": also require flagrante. -/
def suspensionAlt (accused : Bool) (c : Crime) (flagrante : Bool) : Suspension :=
  if !accused then .notYet
  else if mayDetainWithoutAuth c flagrante then .mandatory else .discretionary

/-- Source: Lei 34/1987 [corpo] art. 34 n.º 3 (vigor 2022-03-21). The President of the AR answers before the Plenário do STJ. -/
def forumPresidenteAR : Forum := .stjPlenario

/-- Source: Lei 34/1987 [corpo] art. 35 n.º 4 (vigor 2022-03-21). The Prime Minister answers before the Plenário da Relação de Lisboa, with appeal to the STJ. -/
def forumPrimeiroMinistro : Forum := .relacaoLisboaPlenarioRecursoSTJ

/-- The four detention exceptions are the same predicate. -/
theorem detention_exception_uniform (c : Crime) (f : Bool) :
    mayDetainMembroGovernoWithoutAuth c f = mayDetainWithoutAuth c f ∧
    mayDetainDeputadoALRWithoutAuth c f = mayDetainWithoutAuth c f ∧
    mayDetainMembroGRWithoutAuth c f = mayDetainWithoutAuth c f := ⟨rfl, rfl, rfl⟩

/-- Cliff at exactly 3 years: a crime punishable up to 36 months never lifts the shield,
37 months does (if doloso and in flagrante). -/
theorem threshold_cliff :
    mayDetainWithoutAuth ⟨true, 36⟩ true = false ∧ mayDetainWithoutAuth ⟨true, 37⟩ true = true := by
  decide

/-- A negligent crime never lifts the shield nor makes suspension mandatory, whatever the penalty. -/
theorem negligent_never (m : Nat) (f a : Bool) :
    mayDetainWithoutAuth ⟨false, m⟩ f = false ∧ suspension a ⟨false, m⟩ ≠ .mandatory := by
  cases a <;> simp [mayDetainWithoutAuth, seriousCrime, suspension]

/-- Without flagrante delito, detention always needs authorization, even when suspension
after accusation is mandatory. -/
theorem mandatory_suspension_but_shielded (c : Crime) (h : seriousCrime c = true) :
    mayDetainWithoutAuth c false = false ∧ suspension true c = .mandatory := by
  simp [mayDetainWithoutAuth, suspension, h]

/-- The two readings of n.º 2 differ exactly for serious crimes not caught in flagrante. -/
theorem suspension_readings_differ (c : Crime) (f : Bool) :
    suspension true c ≠ suspensionAlt true c f ↔ (seriousCrime c = true ∧ f = false) := by
  cases h : seriousCrime c <;> cases f <;> simp [suspension, suspensionAlt, mayDetainWithoutAuth, h]

/-- The Representante da República is subject to the suspension rule (art. 35 n.º 3) though
no article in this batch gives him a detention shield. -/
theorem representante_suspension_only (c : Crime) :
    suspensionRepresentante true c = suspension true c ∧
    authorizingBody .representanteRepublica = none := ⟨rfl, rfl⟩

/-! ## Art. 43 — late change of witness lists and documents -/

/-- Source: Lei 34/1987 [corpo] art. 43 (vigor 1900-01-01). Changing witness lists / joining new documents is lawful until three days before the date originally designated for the trial; a postponement (`actualStart`) is irrelevant. -/
def lateChangeLawful (actDay designatedStart _actualStart : Date) : Bool :=
  decide (actDay.toDays + 3 ≤ designatedStart.toDays)

/-- Postponing the trial never reopens the window. -/
theorem postponement_irrelevant (a d s s' : Date) :
    lateChangeLawful a d s = lateChangeLawful a d s' := rfl

/-- Doing it earlier is never worse. -/
theorem earlier_ok (a a' d s : Date) (h : a'.toDays ≤ a.toDays)
    (hl : lateChangeLawful a d s = true) : lateChangeLawful a' d s = true := by
  simp [lateChangeLawful] at *; omega

/-- Example: trial designated for 2024-03-10; 2024-03-07 is the last lawful day. -/
example : lateChangeLawful ⟨2024, 3, 7⟩ ⟨2024, 3, 10⟩ ⟨2024, 4, 1⟩ = true ∧
    lateChangeLawful ⟨2024, 3, 8⟩ ⟨2024, 3, 10⟩ ⟨2024, 4, 1⟩ = false := by decide +kernel

end Law.Acts.Lei_34_1987.P014
