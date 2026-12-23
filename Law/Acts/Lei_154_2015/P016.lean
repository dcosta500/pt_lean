import Law.Common
import Law.Prazos.Counting

/-!
# Lei n.º 154/2015 (Estatuto da Ordem dos Solicitadores e dos Agentes de Execução), batch 016

## Articles formalized
Decreto: art. 3 (transitional rules: n.º 1, 2, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 19, 20, 21, 22, 23, 24) and
art. 6 (entry into force, delayed effect of the Estatuto).
Anexo (Estatuto): art. 10 (regions), 11 (delegações distritais), 12 (counting date of the associados), 20 (bastonário:
report deadline, delegation), 23 (mesa da assembleia geral), 24 (convocation, representation, quorum), 25 (meetings),
27 (assembleia de representantes), 30 (conselho geral), 32 (conselho superior: composition), 34 (conselho superior:
sections, plenary, two-thirds), 34-B (the 120-day opinion of the A3ES), 38 (congresso), 41 (assembleias de representantes
dos colégios), 44 (conselhos profissionais: meetings), 45 / 50 / 55 (the plan and budget deadlines of conselhos
profissionais, conselhos regionais and delegações distritais), 48 (assembleias regionais), 53 (assembleias distritais),
72 (eleições intercalares e antecipadas), 74 (escusa e renúncia). No article is triaged.

## Modelling choices and readings
* Dates use `Law.Date`; "dias a contar de" is `Date.addDays` (the day of the event is day 0, the last day is inclusive).
  Months and years are added with the same day of the month, clamped to the last day of a shorter month (`addMonths`).
* The publication date is 2015-09-14 (the DRE header of the act). The Estatuto enters into force with the law
  (art. 6 n.º 1); "entrada em vigor da presente lei" and "entrada em vigor do Estatuto" are both read as that date, while
  art. 6 n.º 2 delays the effect of the norms not needed for the elections.
* Fractions are exact: `atLeast n d part whole` is `part/whole ≥ n/d`, `moreThan` is strict.
* "maioria simples" is read as more votes for than against; "maioria absoluta" as more than half of the members of the
  body (or of those present when the text says "dos presentes"); "maioria qualificada de dois terços" as at least 2/3.
* Facts of judgment (the "condições necessárias para a inscrição", whether the pending case results from activity as
  solicitador, whether the entity is in the CAAJ remit) are `Bool` inputs.
* Art. 3 n.º 1: "promove a realização de eleições" is read as: the elections are held within 180 days of publication;
  the mandate "termina em dezembro de 2017" is any date in December 2017.
* Art. 3 n.º 14 gives a year without saying from when; the start is an input. Art. 3 n.º 17: the 60 % / 40 % split gives
  the remainder of the division to the fundo de garantia (the larger share). Art. 3 n.º 20: "a outra metade conjuntamente
  com o valor apurado a 31 de dezembro de 2017" is read as the remaining half of the 2016 amount plus the 2017 amount; the
  first instalment is due in January 2017. Art. 3 n.º 22: "há menos de 10 anos" is measured at the application date.
* Art. 10 n.º 3: the 10 % comparison is the associados of the area of the Relação over all associados; n.º 4 is "inferior".
* Art. 24 n.º 4: "dois terços destes" has two readings (of the associados inscritos, or of those present or represented),
  `amendmentApprovedRegistered` and `amendmentApprovedPresent`.
* Art. 25 n.º 5: "nos 20 dias seguintes a contar da receção" is counted from the receipt of the request.
* Art. 27 n.º 5 a): "mais de metade" first call; "pelo menos um terço" second call; amendments need more than half on both.
* Art. 72 n.º 2: whether the trigger falls in the last year of the mandate is a `Bool` (the mandate length is art. 71,
  not in this batch). Art. 74 n.º 3: an escusa motivated by an impeding fact takes effect on presentation (the text only
  fixes the 30 days for the other cases).
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Findings
* `readingA_quorum_redundant` / `readings_differ`: depends on the reading. Art. 24 n.º 4 requires «a
  presença, ou representação de um mínimo de 10 % dos associados inscritos e votação favorável de
  dois terços destes».
  - «destes» means the associados inscritos, the nearest antecedent: the 10 % presence requirement
    can never bind, as two thirds of all must vote in favour;
  - «destes» means those present or represented: the two requirements are independent. No defect.
* `n21_covers_n11` / `n21_not_covered_by_n11`: depends on the reading. Art. 3 n.º 11 and n.º 21 both
  let candidates who finished a stage begun under DL 88/2003 enrol within five (solicitadores) or
  three (agentes de execução) years, but n.º 11 also requires that «ao abrigo daquela legislação já
  reunissem as condições necessárias para a inscrição ou reinscrição» and n.º 21 does not. Both
  periods, counted from the entry into force of the Estatuto, are over.
  - both numbers rule the same candidates: n.º 21 makes the extra condition of n.º 11 empty;
  - n.º 11 is for those who already met the conditions of the old law, and n.º 21 only opens the
    period to those who finished the stage and still have to meet the other conditions. No defect.
* `art55f_vs_art53`: depends on the reading. Art. 55 f) has the delegações distritais submit their
  plan and budget «à aprovação da assembleia regional», whereas arts. 52 b) and 53 n.º 1 have the
  assembleias distritais approve that proposal. The theorem only shows that the two rules name
  different bodies.
  - one approval: the two rules give it to different bodies. Art. 55 f) then looks like a leftover
    of art. 50 f), which has the same words for the conselhos regionais;
  - two steps: the assembleia distrital approves the proposal, and the assembleia regional approves
    afterwards, as art. 47 c) gives it the plan and budget to be considered in those of the Ordem,
    and art. 53 n.º 3 says that the district deliberations «não vinculam os órgãos nacionais ou
    regionais da Ordem». No defect.

## Left out
Art. 3 n.º 3, 4, 5 (which organs stay in office, cooptation), n.º 18 (a regulation may define periods); art. 10 n.º 6 seats
are only `seatOf`; art. 11 n.º 5, 6 (association of districts with the judicial map, assignment of concelhos): only the 90
days; art. 20 n.º 1 a) to o), q), n.º 2, 5; art. 23 n.º 4 a), b), c), d), e), n.º 5, 6; art. 24 n.º 2; art. 25 n.º 1 b),
n.º 2, 3, 4, 6; art. 27 n.º 4, 7, 8, 9, 10, 11, 13; art. 30 n.º 3, 7; art. 32 n.º 4, 5; art. 34 n.º 2 (revoked), n.º 3, 4,
7 (only the forum); art. 34-B n.º 1 a) to d), f) to r), n.º 2, 3 (competences without a computable condition); art. 38
n.º 4 to 6; art. 41 n.º 2, 3; art. 44 n.º 2; the competence lists of art. 45, 50, 55 other than their deadlines; art. 48
n.º 3, 4; art. 53 n.º 3; art. 72 n.º 1 b), c), n.º 4; art. 74 n.º 1 (grounds of escusa), n.º 2.
-/

namespace Law.Acts.Lei_154_2015.P016

open Law
open Law.Prazos (mesesAntes)

/-! ## Helpers -/

/-- `part/whole ≥ n/d`. -/
def atLeast (n d part whole : Nat) : Prop := d * part ≥ n * whole

/-- `part/whole > n/d`. -/
def moreThan (n d part whole : Nat) : Prop := d * part > n * whole

/-- Add `n` months keeping the day of the month, clamped to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := t.m - 1 + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- `d` is not before `start` and at most `n` days after it. -/
def withinDays (start d : Date) (n : Nat) : Bool := decide (start ≤ d) && decide (d ≤ start.addDays n)

def dmin (a b : Date) : Date := if a ≤ b then a else b

theorem Date.le_refl' (a : Date) : a ≤ a := Nat.le_refl a.key

theorem dmin_le_right (a b : Date) : dmin a b ≤ b := by
  unfold dmin
  split
  · assumption
  · exact Date.le_refl' b

/-- `a` is a least element of the candidates `others` ("o que tenha menor número"). -/
def isLeast (a : Nat) (others : List Nat) : Prop := ∀ o ∈ others, a ≤ o

/-- Publication of Lei 154/2015 in the Diário da República. -/
def publication : Date := ⟨2015, 9, 14⟩

/-! ## Art. 6: entry into force -/

/-- Source: Lei 154/2015 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The law enters into force 30 days after its publication. -/
def entryIntoForce : Date := publication.addDays 30

/-- Source: Lei 154/2015 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The Estatuto norms not needed for the elections take
effect 180 days after entry into force, or on the date the new organs take office if that is earlier. -/
def statuteEffectsDate (organsTookOffice : Option Date) : Date :=
  let late := entryIntoForce.addDays 180
  match organsTookOffice with
  | some p => dmin p late
  | none => late

theorem effects_not_after_180 (p : Option Date) : statuteEffectsDate p ≤ entryIntoForce.addDays 180 := by
  unfold statuteEffectsDate
  cases p with
  | none => exact Date.le_refl' _
  | some p => exact dmin_le_right p _

/-- The latest possible possession under art. 3 n.º 1 and 2 (180 days to elect, 60 to take office) is after the 180-day
long-stop of art. 6 n.º 2, so the long-stop can bind. -/
theorem long_stop_binds_in_transition :
    statuteEffectsDate (some (publication.addDays (180 + 60))) = entryIntoForce.addDays 180 := by decide

/-! ## Art. 3: transitional rules -/

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 1 (vigor 1900-01-01). The first elections (and the end of their mandate,
December 2017) of the new organs happen within 180 days of publication. -/
def firstElectionsOk (electionDate mandateEnd : Date) : Prop :=
  electionDate ≤ publication.addDays 180 ∧ mandateEnd.y = 2017 ∧ mandateEnd.m = 12

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). The elected organs take office within 60 days of the
elections. -/
def transitionalPossessionOnTime (election possession : Date) : Bool := withinDays election possession 60

theorem first_elections_before_general_effects :
    publication.addDays 180 < statuteEffectsDate none := by decide

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 6 (vigor 1900-01-01). The assembleia geral approves all regulations of the
Estatuto within two years of taking office. -/
def regulationsApprovedOnTime (tookOffice approvedOn : Date) : Prop := approvedOn ≤ addYears tookOffice 2

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 7 (vigor 1900-01-01). A regulation approved under the old Estatuto stays in
force (with adaptations) until replaced, but only the provisions that conform to the new Estatuto apply. -/
def oldRegulationProvisionApplies (replaced contradictsNewStatute : Bool) : Bool :=
  !replaced && !contradictsNewStatute

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 8 (vigor 1900-01-01). The conselho geral sets up the comissão instaladora of
the Coimbra regional council within 60 days of publication. -/
def installationCommissionOnTime (constitutedOn : Date) : Bool := withinDays publication constitutedOn 60

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 9 (vigor 1900-01-01). Solicitadores regularly inscribed at the entry into
force are recognised as having full standing to be inscribed in the colégio dos solicitadores. -/
def solicitadorRecognised (regularlyInscribedAtEntry : Bool) : Bool := regularlyInscribedAtEntry

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 10 (vigor 1900-01-01). Agentes de execução regularly registered at the entry
into force are recognised as having full standing to be inscribed in the colégio dos agentes de execução. -/
def agenteExecucaoRecognised (regularlyRegisteredAtEntry : Bool) : Bool := regularlyRegisteredAtEntry

inductive Profession
  | solicitador
  | agenteExecucao

/-- Years allowed to enrol: five for solicitadores, three for agentes de execução. -/
def enrolmentYears : Profession → Nat
  | .solicitador => 5
  | .agenteExecucao => 3

structure Candidate where
  profession : Profession
  /-- Finished with success a stage begun under DL 88/2003. -/
  completedStage : Bool
  /-- Already met the conditions for inscription or reinscription under the old law. -/
  hadConditionsUnderOldLaw : Bool

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 11 (vigor 1900-01-01). Candidates who finished the old stage and already met
the old conditions may enrol within 5 (solicitadores) or 3 (agentes de execução) years of the entry into force. -/
def mayEnrolN11 (c : Candidate) (enrolOn : Date) : Prop :=
  c.completedStage = true ∧ c.hadConditionsUnderOldLaw = true ∧
    enrolOn ≤ addYears entryIntoForce (enrolmentYears c.profession)

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 21 (vigor 1900-01-01). Same as n.º 11 without the condition about the old
requirements: finished the old stage and enrol within 5 or 3 years. -/
def mayEnrolN21 (c : Candidate) (enrolOn : Date) : Prop :=
  c.completedStage = true ∧ enrolOn ≤ addYears entryIntoForce (enrolmentYears c.profession)

/-- Finding that depends on the reading: if both numbers rule the same candidates, whoever may enrol
under n.º 11 may enrol under n.º 21, and the extra condition of n.º 11 is empty. -/
theorem n21_covers_n11 (c : Candidate) (d : Date) : mayEnrolN11 c d → mayEnrolN21 c d :=
  fun ⟨h1, _, h3⟩ => ⟨h1, h3⟩

theorem n21_not_covered_by_n11 :
    ∃ (c : Candidate) (d : Date), mayEnrolN21 c d ∧ ¬ mayEnrolN11 c d :=
  ⟨⟨.solicitador, true, false⟩, entryIntoForce, ⟨rfl, by decide⟩, fun ⟨_, h, _⟩ => by cases h⟩

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 22 (vigor 1900-01-01). Solicitadores whose inscription was cancelled less than
10 years before may re-enrol within five years of the entry into force. -/
def mayReenrolSolicitador (cancelledOn enrolOn : Date) : Prop :=
  enrolOn < addYears cancelledOn 10 ∧ enrolOn ≤ addYears entryIntoForce 5

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 12 (vigor 1900-01-01). A new incompatibility or impediment of the Estatuto
does not hurt rights legally acquired under the old law, except in the case of n.º 13. -/
def newIncompatibilityBites (newIncompatibility acquiredRight isN13Case : Bool) : Bool :=
  newIncompatibility && (!acquiredRight || isN13Case)

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 13 (vigor 1900-01-01). Solicitadores and advogados who are agentes de execução
and are incompatible with judicial mandate must end the incompatibility by 31 December 2017; mandates already
constituted by the entry into force may continue. -/
def incompatibilityEndedOnTime (endedOn : Date) : Prop := endedOn ≤ ⟨2017, 12, 31⟩

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 13 (vigor 1900-01-01). A judicial mandate constituted up to the entry into force
may be continued. -/
def judicialMandateMayContinue (constitutedOn : Date) : Prop := constitutedOn ≤ entryIntoForce

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 14 (vigor 1900-01-01). Agentes de execução in societies have one year to opt
(the start of the year is not stated; input). -/
def societyOptionOnTime (start choice : Date) : Prop := start ≤ choice ∧ choice ≤ addYears start 1

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 15 (vigor 1900-01-01). After the elections of n.º 1, disciplinary cases pending
in the secções regionais deontológicas arising from activity as solicitador go to the conselho superior. -/
def disciplinaryCaseTransferred (afterElections pendingInSRD fromSolicitadorActivity : Bool) : Bool :=
  afterElections && pendingInSRD && fromSolicitadorActivity

inductive Entity
  | ordem
  | caaj

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 16 (vigor 1900-01-01). A reference to the Câmara dos Solicitadores means the
Ordem, except for the attributions of the CAAJ, where it means the CAAJ. -/
def chamberReferenceMeans (caajAttribution : Bool) : Entity := if caajAttribution then .caaj else .ordem

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 17 (vigor 1900-01-01). Debt of agentes de execução to the caixa de
compensações: 60 % to the fundo de garantia (with the rounding remainder), 40 % to the caixa. -/
def caixaShare (debt : Int) : Int := debt * 40 / 100

def fundoShare (debt : Int) : Int := debt - caixaShare debt

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 17 (vigor 1900-01-01). The split applies to process opened before 31 March
2009 whose debt was not declared by the entry into force or is found in an inspection. -/
def debtSplitApplies (processOpened : Date) (declaredByEntry foundInInspection : Bool) : Bool :=
  decide (processOpened < ⟨2009, 3, 31⟩) && (!declaredByEntry || foundInInspection)

theorem split_exact (debt : Int) : fundoShare debt + caixaShare debt = debt := by
  unfold fundoShare caixaShare; omega

theorem fundo_at_least_caixa (debt : Int) (h : 0 ≤ debt) : caixaShare debt ≤ fundoShare debt := by
  unfold fundoShare caixaShare; omega

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 19 (vigor 1900-01-01). Societies formed before the law must adopt the new rules
within 180 days of entry into force. -/
def societyAdoptedOnTime (adoptedOn : Option Date) : Bool :=
  match adoptedOn with
  | some d => decide (d ≤ entryIntoForce.addDays 180)
  | none => false

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 19 (vigor 1900-01-01). Otherwise (once the period has elapsed) their dissolution
may be requested. -/
def dissolutionMayBeRequested (adoptedOn : Option Date) : Bool := !societyAdoptedOnTime adoptedOn

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 20 (vigor 1900-01-01). Caução: half of the amount found at 31 Dec 2016, delivered
in the following month (January 2017). -/
def firstInstalment (v2016 : Int) : Int := v2016 / 2

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 20 (vigor 1900-01-01). The first instalment is delivered in the month after the
amount was found (January 2017). -/
def firstInstalmentOnTime (d : Date) : Prop := d.y = 2017 ∧ d.m = 1

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 20 (vigor 1900-01-01). The other half of the 2016 amount is delivered together with
the amount found at 31 Dec 2017. -/
def secondInstalment (v2016 v2017 : Int) : Int := (v2016 - firstInstalment v2016) + v2017

theorem instalments_cover_both_years (v2016 v2017 : Int) :
    firstInstalment v2016 + secondInstalment v2016 v2017 = v2016 + v2017 := by
  unfold secondInstalment firstInstalment; omega

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 23 (vigor 1900-01-01). The renewal limits of art. 71 do not apply to mandates
from elections before the entry into force. -/
def renewalLimitApplies (electedOn : Date) : Bool := decide (entryIntoForce ≤ electedOn)

/-- Source: Lei 154/2015 [decreto] art. 3 n.º 24 (vigor 1900-01-01). The old Estatuto stays in force until all norms of the new
one are in force. -/
def oldStatuteInForce (allNewNormsInForce : Bool) : Bool := !allNewNormsInForce

/-! ## Arts. 10 to 12: regions, delegações, counting date -/

inductive Relacao
  | lisboa
  | evora
  | porto
  | guimaraes
  | coimbra
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Until Lisboa and Porto are split, the Lisboa region covers
the Relações of Lisboa and Évora, the Porto region those of Porto and Guimarães (Coimbra alone); the value is the region
(named after its Relação) of the given Relação. -/
def interimRegion : Relacao → Relacao
  | .lisboa => .lisboa
  | .evora => .lisboa
  | .porto => .porto
  | .guimaraes => .porto
  | .coimbra => .coimbra

theorem interim_regions_are_three (r : Relacao) :
    interimRegion r = .lisboa ∨ interimRegion r = .porto ∨ interimRegion r = .coimbra := by
  cases r <;> simp [interimRegion]

/-- Source: Lei 154/2015 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Seats of the regional councils: Lisboa, Porto and Coimbra
(`none` for a region the text gives no seat). -/
def seatOf : Relacao → Option String
  | .lisboa => some "Lisboa"
  | .porto => some "Porto"
  | .coimbra => some "Coimbra"
  | .evora => none
  | .guimaraes => none

/-- Source: Lei 154/2015 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Lisboa or Porto may be split by a simple majority of the
assembleia geral if the associados of the area of the Relação are more than 10 % of all. -/
def mayDisaggregate (areaAssociados total votesFor votesAgainst : Nat) : Prop :=
  moreThan 1 10 areaAssociados total ∧ votesFor > votesAgainst

/-- Source: Lei 154/2015 [anexo] art. 10 n.º 4 (vigor 1900-01-01). If the associados of the area of the Relação are fewer than
10 % of all, the assembleia geral may join the region to the neighbouring region with the fewest associados. -/
def mayAggregate (areaAssociados total : Nat) : Prop := 10 * areaAssociados < total

/-- Source: Lei 154/2015 [anexo] art. 10 n.º 4 (vigor 1900-01-01). The target of the aggregation has the least associados
among the neighbouring regions. -/
def isAggregationTarget (candidate : Nat) (neighbours : List Nat) : Prop := isLeast candidate neighbours

/-- At exactly 10 % neither n.º 3 nor n.º 4 allows a change: the text has a gap. -/
theorem ten_percent_gap (area total votesFor votesAgainst : Nat) (h : 10 * area = total) :
    ¬ mayDisaggregate area total votesFor votesAgainst ∧ ¬ mayAggregate area total := by
  unfold mayDisaggregate mayAggregate moreThan; omega

/-- Source: Lei 154/2015 [anexo] art. 10 n.º 5 (vigor 1900-01-01). The assembleia de representantes may change the conselho
geral's decision on aggregation within 90 days. -/
def regionDecisionAlterationOnTime (decidedOn alteredOn : Date) : Bool := withinDays decidedOn alteredOn 90

/-- Source: Lei 154/2015 [anexo] art. 11 n.º 2 (vigor 1900-01-01). A district with fewer than 25 effective associados is
aggregated to the neighbouring delegação with the least representativeness, except an autonomous region (n.º 3). -/
def mustAggregateDelegacao (effectiveAssociados : Nat) (autonomousRegion : Bool) : Prop :=
  effectiveAssociados < 25 ∧ autonomousRegion = false

/-- Source: Lei 154/2015 [anexo] art. 11 n.º 2 (vigor 1900-01-01). The target is the neighbouring delegação with the least
associados. -/
def isDelegacaoTarget (candidate : Nat) (neighbours : List Nat) : Prop := isLeast candidate neighbours

/-- Source: Lei 154/2015 [anexo] art. 11 n.º 3 (vigor 1900-01-01). An autonomous region is one delegação and no other can be
aggregated to it. -/
def mayAggregateTo (targetIsAutonomousRegion : Bool) : Bool := !targetIsAutonomousRegion

/-- Source: Lei 154/2015 [anexo] art. 11 n.º 4 (vigor 1900-01-01). The assembleia geral may alter the conselho geral's
decision on aggregation within 90 days. -/
def delegacaoDecisionAlterationOnTime (decidedOn alteredOn : Date) : Bool := withinDays decidedOn alteredOn 90

/-- Source: Lei 154/2015 [anexo] art. 11 n.º 6 (vigor 1900-01-01). The assembleia geral may alter the assignment of concelhos
(district in several Relações) if requested within 90 days. -/
def concelhoAssignmentChangeRequestedOnTime (decidedOn requestedOn : Date) : Bool := withinDays decidedOn requestedOn 90

/-- The 31 December before `year`, the counting date of art. 12. -/
def countingDate (year : Nat) : Date := ⟨year - 1, 12, 31⟩

structure Associate where
  inscribedOn : Date
  /-- Date from which the inscription no longer exists. -/
  cancelledOn : Option Date

/-- Source: Lei 154/2015 [anexo] art. 12 n.º 1 (vigor 1900-01-01). The associados counted for `year` are those inscribed on
31 December of the previous year. -/
def isCounted (year : Nat) (a : Associate) : Bool :=
  decide (a.inscribedOn ≤ countingDate year) &&
    (match a.cancelledOn with
     | none => true
     | some c => decide (countingDate year < c))

def countedAssociates (year : Nat) (as : List Associate) : Nat := (as.filter (isCounted year)).length

theorem late_inscription_not_counted (year : Nat) (hy : 1 ≤ year) (a : Associate) (h : a.inscribedOn.y = year) :
    isCounted year a = false := by
  unfold isCounted countingDate
  have : ¬ (a.inscribedOn ≤ (⟨year - 1, 12, 31⟩ : Date)) := by
    show ¬ (a.inscribedOn.key ≤ Date.key ⟨year - 1, 12, 31⟩)
    unfold Date.key; simp only [h]; omega
  simp [this]

/-- Source: Lei 154/2015 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The regional and local distribution uses the professional
domicile declared by 31 December of the previous year (the latest one declared by then; `none` if none). -/
def domicileAt {α : Type} (year : Nat) (history : List (Date × α)) : Option α :=
  ((history.filter (fun p => decide (p.1 ≤ countingDate year))).foldl
    (fun acc p => match acc with
      | none => some p
      | some q => if q.1 ≤ p.1 then some p else some q) none).map (·.2)

/-! ## Art. 20: bastonário -/

/-- Source: Lei 154/2015 [anexo] art. 20 n.º 1 p) (vigor 2024-04-01). The annual report to the Assembleia da República and the
Government is due by 31 March. -/
def reportOnTime (submitted : Date) (year : Nat) : Prop := submitted ≤ ⟨year, 3, 31⟩

inductive Delegatee
  | conselhoGeralMember
  | secretarioGeral

/-- Source: Lei 154/2015 [anexo] art. 20 n.º 3 e 4 (vigor 2024-04-01). The bastonário may delegate any competence to the
members of the conselho geral (n.º 3), and to the secretário-geral only those of n.º 1 d) (n.º 4). Competences are
identified by their letter. -/
def delegable (competence : Char) : Delegatee → Bool
  | .conselhoGeralMember => true
  | .secretarioGeral => competence == 'd'

theorem secretario_only_d (c : Char) (h : delegable c .secretarioGeral = true) : c = 'd' := by
  simpa [delegable] using h

/-! ## Art. 23 to 25: assembleia geral -/

inductive MesaRole
  | presidente
  | primeiroSecretario
  | segundoSecretario

/-- Source: Lei 154/2015 [anexo] art. 23 n.º 2 e 3 (vigor 1900-01-01). The president is replaced by the first secretary and,
failing him, by the second; if none is available the assembly chooses among those present (`none`). -/
def presidingMember (presidenteAvailable primeiroAvailable segundoAvailable : Bool) : Option MesaRole :=
  if presidenteAvailable then some .presidente
  else if primeiroAvailable then some .primeiroSecretario
  else if segundoAvailable then some .segundoSecretario
  else none

/-- Source: Lei 154/2015 [anexo] art. 23 n.º 4 f) (vigor 1900-01-01). The president gives the new organs office within 30 days
of their election. -/
def possessionGivenOnTime (elected given : Date) : Bool := withinDays elected given 30

structure Convocation where
  noticeDays : Nat
  byEmail : Bool
  onWebsite : Bool
  inDailyPaper : Bool
  /-- The documents to be approved were sent by the institutional email. -/
  documentsByEmail : Bool

/-- Source: Lei 154/2015 [anexo] art. 24 n.º 1 (vigor 1900-01-01). The notice is sent at least 10 days before, by email, and at
the same time published on the website and in a daily paper. -/
def convocationFormal (c : Convocation) : Prop :=
  10 ≤ c.noticeDays ∧ c.byEmail = true ∧ c.onWebsite = true ∧ c.inDailyPaper = true

/-- Source: Lei 154/2015 [anexo] art. 25 n.º 8 (vigor 1900-01-01). Only the formalities of art. 24 n.º 1 are essential to the
validity of deliberations (so the documents of n.º 2 are not). -/
def convocationValidForDeliberations (c : Convocation) : Prop := convocationFormal c

/-- Source: Lei 154/2015 [anexo] art. 24 n.º 3 (vigor 1900-01-01). A representative may not represent more than five
associados. -/
def representationOk (represented : Nat) : Prop := represented ≤ 5

/-- Source: Lei 154/2015 [anexo] art. 24 n.º 4 (vigor 1900-01-01). Reading A: amendment of the Estatuto, referendum or removal
of national organs need 10 % of the inscribed associados present or represented and 2/3 of the inscribed in favour. -/
def amendmentApprovedRegistered (registered present favourable : Nat) : Prop :=
  atLeast 1 10 present registered ∧ atLeast 2 3 favourable registered

/-- Source: Lei 154/2015 [anexo] art. 24 n.º 4 (vigor 1900-01-01). Reading B: 10 % of the inscribed present or represented and
2/3 of those present or represented in favour. -/
def amendmentApprovedPresent (registered present favourable : Nat) : Prop :=
  atLeast 1 10 present registered ∧ atLeast 2 3 favourable present

/-- Finding that depends on the reading: if «destes» (art. 24 n.º 4) means the inscribed, the 10 %
presence requirement follows from the two thirds and never binds. No defect in reading B. -/
theorem readingA_quorum_redundant (registered present favourable : Nat) (h : favourable ≤ present)
    (hf : atLeast 2 3 favourable registered) : atLeast 1 10 present registered := by
  unfold atLeast at *; omega

/-- The two readings of «destes» give different results: 1000 inscribed, 200 present, 140 in favour.
-/
theorem readings_differ :
    ∃ registered present favourable : Nat,
      amendmentApprovedPresent registered present favourable ∧ ¬ amendmentApprovedRegistered registered present favourable :=
  ⟨1000, 200, 140, by unfold amendmentApprovedPresent atLeast; omega, by unfold amendmentApprovedRegistered atLeast; omega⟩

/-- Source: Lei 154/2015 [anexo] art. 24 n.º 5 (vigor 1900-01-01). If half the members are not present at the hour, the assembly
meets 15 minutes later and any number validates the deliberation, except the matters of n.º 4. -/
def assemblyMayDeliberate (n4Matter : Bool) (members registered present favourable minutesAfterHour : Nat) : Prop :=
  if n4Matter then amendmentApprovedRegistered registered present favourable
  else 2 * present ≥ members ∨ 15 ≤ minutesAfterHour

/-- Source: Lei 154/2015 [anexo] art. 25 n.º 1 a) e b) (vigor 1900-01-01). Ordinary meetings: December (plan and budget) and
March (report and accounts). -/
def ordinaryMeetingMonth (month : Nat) : Bool := month == 12 || month == 3

/-- Source: Lei 154/2015 [anexo] art. 25 n.º 1 d) (vigor 1900-01-01). A meeting is requested by the bastonário, the conselho
fiscal or at least a tenth of the associados in force. -/
def meetingRequestSuffices (byBastonario byConselhoFiscal : Bool) (requesters inForce : Nat) : Prop :=
  byBastonario = true ∨ byConselhoFiscal = true ∨ atLeast 1 10 requesters inForce

/-- Source: Lei 154/2015 [anexo] art. 25 n.º 5 (vigor 1900-01-01). The president convenes within 10 days of receiving the
request, for a meeting in the 20 days from receipt (days after receipt). -/
def requestedMeetingTimely (convokedAfter meetingAfter : Nat) : Prop := convokedAfter ≤ 10 ∧ meetingAfter ≤ 20

/-- With the 10 days of notice of art. 24 n.º 1, a convocation on the last permitted day forces the meeting on day 20. -/
theorem last_day_convocation_forces_day_20 (convokedAfter meetingAfter : Nat)
    (h : requestedMeetingTimely convokedAfter meetingAfter) (hn : convokedAfter + 10 ≤ meetingAfter)
    (hl : convokedAfter = 10) : meetingAfter = 20 := by
  unfold requestedMeetingTimely at h; omega

/-- Source: Lei 154/2015 [anexo] art. 25 n.º 7 (vigor 1900-01-01). An unfinished meeting continues at a new day within 15
days. -/
def continuationOnTime (first next : Date) : Bool := withinDays first next 15

/-! ## Art. 27: assembleia de representantes -/

/-- Source: Lei 154/2015 [anexo] art. 27 n.º 1 d) (vigor 2024-04-01). The assembly meets at the initiative of at least a third
of its members. -/
def initiativeByMembers (requesters members : Nat) : Prop := atLeast 1 3 requesters members

/-- Source: Lei 154/2015 [anexo] art. 27 n.º 1 f) (vigor 2024-04-01). A deliberation of the colleges' or regional assemblies
needs two thirds of their members. -/
def initiativeByOtherAssemblies (favourable members : Nat) : Prop := atLeast 2 3 favourable members

/-- Source: Lei 154/2015 [anexo] art. 27 n.º 2 (vigor 2024-04-01). At least eight days of notice. -/
def noticeOk (days : Nat) : Prop := 8 ≤ days

/-- Source: Lei 154/2015 [anexo] art. 27 n.º 3 (vigor 2024-04-01). The assemblies of n.º 1 f) are convened within 30 days of
receipt of the request. -/
def convokedOnTime (received convoked : Date) : Bool := withinDays received convoked 30

inductive Call
  | first
  | second

/-- Source: Lei 154/2015 [anexo] art. 27 n.º 5 (vigor 2024-04-01). Quorum: more than half of the members, or at the second
call at least a third; for an amendment of the Estatuto always more than half. -/
def representativesQuorum (amendment : Bool) (call : Call) (members present : Nat) : Prop :=
  if amendment then moreThan 1 2 present members
  else match call with
    | .first => moreThan 1 2 present members
    | .second => atLeast 1 3 present members

/-- Source: Lei 154/2015 [anexo] art. 27 n.º 6 (vigor 2024-04-01). Approval by an absolute majority of the valid votes,
abstentions excluded; an amendment of the Estatuto needs an absolute majority of all representatives. -/
def representativesApproved (amendment : Bool) (members favourable validVotes : Nat) : Prop :=
  if amendment then moreThan 1 2 favourable members else moreThan 1 2 favourable validVotes

/-- The quorum b) for amendments cannot fail once the amendment is approved. -/
theorem amendment_quorum_redundant (members present favourable validVotes : Nat) (h : favourable ≤ present)
    (ha : representativesApproved true members favourable validVotes) : representativesQuorum true .first members present := by
  unfold representativesApproved moreThan at ha
  unfold representativesQuorum moreThan
  simp only [if_true] at *
  omega

/-- Source: Lei 154/2015 [anexo] art. 27 n.º 12 (vigor 2024-04-01). An absence may be justified before the conselho superior
within 10 days after the meeting. -/
def absenceJustifiedOnTime (meeting justified : Date) : Bool := withinDays meeting justified 10

/-! ## Art. 30: conselho geral -/

/-- Source: Lei 154/2015 [anexo] art. 30 n.º 1 (vigor 1900-01-01). The bastonário presides; failing him the first vice-president
and then the second (`none`: nobody can preside). -/
inductive Chair
  | bastonario
  | firstVicePresident
  | secondVicePresident

def conselhoGeralChair (bastonarioAvailable firstAvailable secondAvailable : Bool) : Option Chair :=
  if bastonarioAvailable then some .bastonario
  else if firstAvailable then some .firstVicePresident
  else if secondAvailable then some .secondVicePresident
  else none

/-- Source: Lei 154/2015 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Decisions by simple majority. -/
def conselhoGeralDecides (favourable against : Nat) : Prop := favourable > against

/-- Source: Lei 154/2015 [anexo] art. 30 n.º 4 (vigor 1900-01-01). No meeting without a majority of the members and the
bastonário or a substitute. -/
def conselhoGeralMayMeet (members present : Nat) (bastonarioOrSubstitutePresent : Bool) : Prop :=
  moreThan 1 2 present members ∧ bastonarioOrSubstitutePresent = true

/-- Source: Lei 154/2015 [anexo] art. 30 n.º 5 (vigor 1900-01-01). A guest who is not an associado needs the approval of the
majority of the members. -/
def guestAdmitted (isAssociado : Bool) (approving members : Nat) : Prop :=
  isAssociado = true ∨ moreThan 1 2 approving members

/-- Source: Lei 154/2015 [anexo] art. 30 n.º 6 (vigor 1900-01-01). Only the members vote, and cannot be represented. -/
def mayVote (isMember isRepresentative : Bool) : Bool := isMember && !isRepresentative

/-! ## Art. 32 to 34: conselho superior -/

/-- Source: Lei 154/2015 [anexo] art. 32 n.º 1 (vigor 2024-04-01). Eleven members. -/
def conselhoSuperiorSize : Nat := 11

/-- Source: Lei 154/2015 [anexo] art. 32 n.º 1 e 3 (vigor 2024-04-01). At least a third are non-members of the Ordem, and the
election must produce members of both kinds. -/
def conselhoSuperiorComposition (nonInscribed : Nat) : Prop :=
  atLeast 1 3 nonInscribed conselhoSuperiorSize ∧ 1 ≤ nonInscribed ∧ nonInscribed < conselhoSuperiorSize

theorem min_nonInscribed_is_four (e : Nat) : conselhoSuperiorComposition e ↔ 4 ≤ e ∧ e ≤ 10 := by
  unfold conselhoSuperiorComposition atLeast conselhoSuperiorSize; omega

/-- Source: Lei 154/2015 [anexo] art. 32 n.º 2 (vigor 2024-04-01). The president has a casting vote in a tie. -/
def carriesWithCastingVote (favourable against : Nat) (presidentFavourable : Bool) : Prop :=
  favourable > against ∨ (favourable = against ∧ presidentFavourable = true)

/-- Source: Lei 154/2015 [anexo] art. 34 n.º 1 (vigor 2024-04-01). Each section has at least three members, at least one a
non-inscribed personality. -/
def sectionComposition (size nonInscribed : Nat) : Prop := 3 ≤ size ∧ 1 ≤ nonInscribed ∧ nonInscribed ≤ size

inductive Respondent
  | bastonario
  | conselhoGeral
  | conselhoSupervisao
  | conselhoProfissional
  | conselhoSuperior
  | other
  deriving DecidableEq

inductive Forum
  | sectionOfActivity
  | plenary
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 34 n.º 3 e 5 b) (vigor 2024-04-01). The plenary tries in first instance disciplinary cases
against the bastonário and the members of the conselhos geral, de supervisão, profissionais and superior, unless the matter
is their functions as agente de execução; the section of the activity decides the others. -/
def firstInstanceForum (r : Respondent) (actingAsAgenteExecucao : Bool) : Forum :=
  if r ≠ .other ∧ actingAsAgenteExecucao = false then .plenary else .sectionOfActivity

/-- Source: Lei 154/2015 [anexo] art. 34 n.º 6 (vigor 2024-04-01). Suspension, definitive interdiction and the accessory
sanctions on those persons need two thirds of the members of the plenary. -/
def plenarySanctionCarried (favourable members : Nat) : Prop := atLeast 2 3 favourable members

theorem eight_of_eleven_needed (favourable : Nat) :
    plenarySanctionCarried favourable conselhoSuperiorSize ↔ 8 ≤ favourable := by
  unfold plenarySanctionCarried atLeast conselhoSuperiorSize; omega

/-- Source: Lei 154/2015 [anexo] art. 34-B n.º 1 e) (vigor 1900-01-01). The binding opinion of the A3ES is issued within 120
days of the request. -/
def a3esOpinionOnTime (requested issued : Date) : Bool := withinDays requested issued 120

/-! ## Art. 38 to 55: congress and subordinate organs -/

/-- Source: Lei 154/2015 [anexo] art. 38 n.º 1 (vigor 1900-01-01). The ordinary congress is every four years. -/
def ordinaryCongressOnTime (previous next : Date) : Prop := next ≤ addYears previous 4

/-- Source: Lei 154/2015 [anexo] art. 38 n.º 1 (vigor 1900-01-01). Extraordinary congress: decision of the bastonário, or
three quarters of the conselho geral members present, or an absolute majority of those present in the assembleia geral. -/
def extraordinaryCongressDecided (byBastonario : Bool) (cgFavourable cgPresent agFavourable agPresent : Nat) : Prop :=
  byBastonario = true ∨ atLeast 3 4 cgFavourable cgPresent ∨ moreThan 1 2 agFavourable agPresent

/-- Source: Lei 154/2015 [anexo] art. 38 n.º 3 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. The congress is convened at least six months ahead (ordinary) or
one month (extraordinary). -/
def congressNoticeOk (ordinary : Bool) (convoked congress : Date) : Prop :=
  convoked ≤ mesesAntes congress (if ordinary then 6 else 1)

/-- Convened on 31 August for 28 February: the last day was 28 August. -/
example : ¬ congressNoticeOk true ⟨2025, 8, 31⟩ ⟨2026, 2, 28⟩ := by
  unfold congressNoticeOk
  decide

/-- Source: Lei 154/2015 [anexo] art. 41 n.º 1 a) e b) (vigor 1900-01-01). Colleges' assemblies meet by 15 October (plan and
budget) and by 31 March (opinion on the report). -/
def collegeAssemblyOnTime (planMeeting reportMeeting : Date) (year : Nat) : Prop :=
  planMeeting ≤ ⟨year, 10, 15⟩ ∧ reportMeeting ≤ ⟨year, 3, 31⟩

/-- Source: Lei 154/2015 [anexo] art. 41 n.º 1 c) (vigor 1900-01-01). A meeting may be requested by a third of the elected
representatives. -/
def collegeAssemblyRequest (requesters elected : Nat) : Prop := atLeast 1 3 requesters elected

/-- Source: Lei 154/2015 [anexo] art. 44 n.º 1 (vigor 1900-01-01). Each conselho profissional meets every two months. -/
def councilOrdinaryMeetingOnTime (previous next : Date) : Prop := next ≤ addMonths previous 2

/-- Source: Lei 154/2015 [anexo] art. 45 n) (vigor 1900-01-01). Each conselho profissional presents its plan and budget
proposal to the conselho geral by 15 October. -/
def councilProposalOnTime (presented : Date) (year : Nat) : Prop := presented ≤ ⟨year, 10, 15⟩

/-- Source: Lei 154/2015 [anexo] art. 50 g) (vigor 1900-01-01). Each conselho regional presents its proposal to the conselho
geral by 15 October. -/
def regionalProposalOnTime (presented : Date) (year : Nat) : Prop := presented ≤ ⟨year, 10, 15⟩

/-- Source: Lei 154/2015 [anexo] art. 55 g) (vigor 1900-01-01). Each delegação distrital presents its proposal to the conselho
regional by 30 September. -/
def delegacaoProposalOnTime (presented : Date) (year : Nat) : Prop := presented ≤ ⟨year, 9, 30⟩

theorem delegacao_deadline_before_regional (year : Nat) :
    (⟨year, 9, 30⟩ : Date) < ⟨year, 10, 15⟩ := by
  show Date.key ⟨year, 9, 30⟩ < Date.key ⟨year, 10, 15⟩
  simp only [Date.key]; omega

/-- Source: Lei 154/2015 [anexo] art. 48 n.º 1 e 2 (vigor 1900-01-01). The regional assemblies meet in March and September;
also when the conselho regional so decides by an absolute majority of its members, or on request of 10 % of the members. -/
def regionalAssemblyMeets (month : Nat) (councilFavourable councilMembers requesters assemblyMembers : Nat) : Prop :=
  month = 3 ∨ month = 9 ∨ moreThan 1 2 councilFavourable councilMembers ∨ atLeast 1 10 requesters assemblyMembers

inductive PlanApprover
  | assembleiaDistrital
  | assembleiaRegional
  deriving DecidableEq

/-- Source: Lei 154/2015 [anexo] art. 53 n.º 1 (vigor 1900-01-01). The district assemblies meet by 31 March (reports and
accounts) and by 30 September (the proposal of plan and budget for the next year), to approve them. -/
def districtAssemblyOnTime (reportMeeting planMeeting : Date) (year : Nat) : Prop :=
  reportMeeting ≤ ⟨year, 3, 31⟩ ∧ planMeeting ≤ ⟨year, 9, 30⟩

/-- Source: Lei 154/2015 [anexo] art. 53 n.º 1 (vigor 1900-01-01). The body that approves the plan proposal under art. 53. -/
def art53PlanApprover : PlanApprover := .assembleiaDistrital

/-- Source: Lei 154/2015 [anexo] art. 55 f) (vigor 1900-01-01). The body that approves the delegação's plan proposal, read
literally from art. 55 f). -/
def art55fPlanApprover : PlanApprover := .assembleiaRegional

/-- Finding that depends on the reading: arts. 55 f) and 53 n.º 1 name different approving bodies.
No defect if they are two steps, the district approval and then the regional one (art. 47 c)). -/
theorem art55f_vs_art53 : art55fPlanApprover ≠ art53PlanApprover := by decide

/-- Source: Lei 154/2015 [anexo] art. 53 n.º 2 (vigor 1900-01-01). An extraordinary meeting when the delegação so decides by a
simple majority. -/
def districtExtraordinaryMeeting (favourable against : Nat) : Prop := favourable > against

/-! ## Art. 72 and 74: mandates -/

/-- Source: Lei 154/2015 [anexo] art. 72 n.º 1 a) (vigor 2024-04-01). By-elections when more than half of the elected members
resign or are permanently impeded. -/
def byElectionRequired (elected gone : Nat) : Prop := moreThan 1 2 gone elected

/-- Source: Lei 154/2015 [anexo] art. 72 n.º 2 (vigor 2024-04-01). If the trigger regarding the conselho geral happens in the
last year of the mandate, early elections are held for all organs. -/
def earlyElectionsForAll (triggerForConselhoGeral inLastYear : Bool) : Bool := triggerForConselhoGeral && inLastYear

/-- Source: Lei 154/2015 [anexo] art. 72 n.º 3 (vigor 2024-04-01). The dissolution deliberation of n.º 1 b) needs two thirds of
the members, at an extraordinary meeting convened expressly with at least 15 days' notice. -/
def dissolutionDeliberationValid (favourable members noticeDays : Nat) (expresslyConvened : Bool) : Prop :=
  atLeast 2 3 favourable members ∧ 15 ≤ noticeDays ∧ expresslyConvened = true

inductive Request
  | escusa (motivatedByImpediment : Bool)
  | renuncia

/-- Source: Lei 154/2015 [anexo] art. 74 n.º 3 (vigor 1900-01-01). An escusa not motivated by an impeding fact, and a
renúncia, take effect 30 days after presentation unless a replacement is earlier (then at the replacement). -/
def effectiveDate (r : Request) (presented : Date) (replacement : Option Date) : Date :=
  match r with
  | .escusa true => presented
  | _ =>
    match replacement with
    | some s => dmin s (presented.addDays 30)
    | none => presented.addDays 30

/-- A delayed request (renúncia, or an escusa without an impeding fact) never takes effect later than 30 days after
presentation. -/
theorem delayed_effective_within_30_days (r : Request) (hr : r = .renuncia ∨ r = .escusa false)
    (presented : Date) (s : Option Date) : effectiveDate r presented s ≤ presented.addDays 30 := by
  have key : ∀ r : Request, (r = .renuncia ∨ r = .escusa false) →
      effectiveDate r presented s = (match s with
        | some s => dmin s (presented.addDays 30)
        | none => presented.addDays 30) := by
    intro r hr; rcases hr with rfl | rfl <;> rfl
  rw [key r hr]
  cases s with
  | none => exact Date.le_refl' _
  | some s => exact dmin_le_right s _

end Law.Acts.Lei_154_2015.P016
