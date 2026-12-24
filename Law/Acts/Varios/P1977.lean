import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Suspensos

/-!
# Varios batch 1977: Portaria 295/2026 arts. 2, 3, 9, 12, 13, 14; Portaria 330/2026 arts. 3 to 6;
# Decreto 2-A/2020 arts. 4, 23; DLR 11/1983/M arts. 1, 2; DLR 15/2005/M arts. 3, 12; DLR 1/2011/M arts. 3, 4;
# DLR 23/2018/M arts. 3, 4, 6; DLR 18/2025/A art. 2

## Articles formalized
* Portaria 295/2026 (evaluation of diplomats, MNE): art. 2 (who is the «dirigente máximo» / «dirigente superior de
  2.º grau»), art. 3 (scope, the more-than-six-months-outside option, 15-day written option, which regime applies),
  art. 9 (composition of the comissão paritária), art. 12 (who contracts objectives and proposes the evaluation),
  art. 13 (calendar of phases), art. 14 (number of objectives/competences, weights, one-level boost capped at 5).
* Portaria 330/2026 (Tejo estuary fishing): art. 3 (vessels up to 11 m and 75 kW), art. 4 (gear and their numeric
  limits), art. 5 (general and navigation-safety restrictions), art. 6 (bivalves: hours, days, daily catch caps,
  licensing limits, marking).
* Decreto 2-A/2020 (state of emergency): art. 4 (special protection duty: who, permitted purposes, exemptions),
  art. 23 e) (passenger cap of one third of seats).
* DLR 11/1983/M: art. 1 (insurance surcharges 13 %, 4 %, 2 % and their base), art. 2 (collection, deposit and
  reporting deadlines).
* DLR 15/2005/M: art. 3 (numbering of the complementary network and designation of former principal stretches),
  art. 12 (gradient and radius limits).
* DLR 1/2011/M: art. 3 (vehicles up to 25 years old, tachograph), art. 4 (exceptional transport: conditions, coimas,
  liable party).
* DLR 23/2018/M: art. 3 (recovery schedule of service time), art. 4 (one-year minimum stay), art. 6 n.ºs 1, 2, 3, 6, 7.
* DLR 18/2025/A art. 2 (cheque-dentista income ceiling).

## Modelling choices and readings
* Days are `Nat`; "N dias a contar de / após" a date does not count that date (last day = date + N).
* Portaria 295/2026 has no counting rule of its own. The 15 days of art. 3 n.º 6 and the 10 days of
  art. 13 n.º 1 h) are periods of an administrative procedure and count in working days (DL 4/2015
  art. 87). The other reading takes the "dias" of the text as consecutive days. The dilação of
  art. 88, for those who live outside the mainland, is not modelled: the diplomats in the external
  service are such a case.
* The fixed dates of Portaria 295/2026 art. 13 pass to the first working day when the service is
  closed (DL 4/2015 art. 87 f)). The other reading keeps them on the day that the text names. It
  matters in a), «até ao dia 31 de dezembro do ano anterior a que se refere a avaliação»: for 2029,
  `phaseDeadline` gives 2 January 2029, already in the year of the evaluation.
* Portaria 295/2026 art. 3 n.º 2: "seis meses" is a parameter in days (`sixMonthsDays`); the strict "superior".
  Art. 3 n.º 6 gives no consequence for a late or missing option: we only decide whether the option is valid.
  Art. 9 n.º 2 «dos quais apenas um membro deste Conselho» is read as exactly one Council member among the five
  Administration vogais. Art. 13 n.º 1 does not say which year each date belongs to: a) is in year Y−1, b) in year Y
  (the evaluated year), d) to i) in year Y+1. Art. 13 n.º 1 h) "no prazo de 10 dias após a respetiva notificação" is
  read as the window for the evaluee's request (counted from the notification of the evaluation).
* Art. 14 weights are `Rate` (milli-percent); "entre 50 % e 70 %" is inclusive.
* Portaria 330/2026: lengths in centimetres or millimetres, power in watts, catch in kg; the gear is a closed
  inductive type and each gear's numeric limits a Bool check. Art. 6 n.º 2 b) («é ainda ... limitada a 100 kg») is
  read as cumulating with n.º 1 c) (the lower cap wins).
* Decreto 2-A/2020 art. 4 n.º 1 a) «maiores de 70 anos» is age > 70 (completed years). Health-risk status is an input.
  Art. 23 e) "um terço" is the floor of seats / 3.
* DLR 11/1983/M: surcharges kept exact (`Cents × Rate`, units of 10⁻⁵ cent). Months are indexed `y*12 + (m-1)`.
  Art. 2 n.os 3 and 4 are duties to report, outside any procedure: consecutive days, and an end on a
  Sunday or holiday passes (Código Civil, art. 279 e)). The end of the deposit passes too, and the
  10 days of n.º 3 follow it. The other reading counts them from the last day of the month.
* DLR 15/2005/M art. 12: gradients in milli-percent, radii in centimetres. "Justificação" is a Bool input.
* DLR 1/2011/M art. 3: "antiguidade não superior a 25 anos, contada a partir da data da primeira matrícula" is
  `t ≤ firstRegistration + 25 years` (same calendar day). National comparison: Lei 13/2006 art. 5 n.º 3 b) (read in
  this session) suspends the licence when the vehicle is more than 20 years old.
* DLR 23/2018/M art. 6 n.º 1: "tempo de serviço remanescente" is read as the time above four years in the previous
  escalão; time in months.

## Findings
* `dlr11_1983_deposit_clauses_disagree`, `dlr11_1983_readings_differ` (depend on the reading): by
  DLR 11/1983/M art. 2 n.º 2 insurers deposit «No decurso do 2.º mês a seguir àquele em que se
  efectuaram as cobranças» «o quantitativo cobrado no mês anterior». If «mês anterior» is the month
  before the deposit, it is never the month of the collections: one of the two expressions fails,
  and following one or the other moves the deposit and the deadline of n.º 3 by a month. If it is
  the month of the collections, already mentioned in the same number, the two expressions agree, the
  deposit is in the second month and the defect disappears. No paragraph says which.
* `p330_drift_trammel_limits_conflict` (depends on the reading): by Portaria 330/2026 art. 4 n.º 1
  k) «Cada embarcação apenas pode ter a bordo e utilizar uma rede que tem as seguintes
  características», and one of them is «número máximo de redes por caçada (por embarcação): 15». If
  each net counts, a vessel with 2 to 15 nets meets the second limit and breaks the first. If «uma
  rede» is the gear as a whole, that is, one caçada of up to 15 nets, both limits hold together and
  the defect disappears. Al. l) also tells the caçada from its nets («4 caçadas, cada uma com até 10
  redes»), for another gear. No paragraph says which.

## Notes (not findings)
* Portaria 295/2026 art. 13: contracting (b) and the evaluation proposal (d) both fall on 31 January (of different
  years under our reading). The commission's review window h) (request within 10 days of a notification made by
  15 April) ends before the 31 May homologation (`p295_review_window_before_homologation`): proved
  for the evaluations of 2026 to 2035, and up to 2100 for a notification on the last day of phase g).
  Window e)
  "entre 11 e 28 de fevereiro" leaves 29 February out in leap years (harmless).
* Portaria 295/2026 art. 9: n.ºs 2 and 4 are consistent only with five evaluee categories (`p295_categories_five`).
* Portaria 330/2026 art. 6 n.º 1 c): with at most four apanhadores, 4 × 50 kg = 200 kg, so the 200 kg per vessel cap
  binds only with more than four crew (`p330_vessel_cap_binds_only_above_four`); for the winch dredge the 100 kg cap of
  n.º 2 b) always binds from two crew (`p330_winch_cap_is_100_from_two_crew`). Art. 4 j) (10 licences for the winch
  dredge) fits within the 50 berbigoeira vessels of art. 6 n.º 8. Art. 6 n.º 12 refers to "zonas definidas no artigo
  6.º" (the zones are in art. 2): a self-reference that changes no rule (the despacho power is clear).
* Decreto 2-A/2020 art. 4 n.º 3 lets only the n.º 1 b) group (chronic illness) circulate for work; a healthy person
  over 70 may not (`d2a2020_over70_no_work_purpose`).
* DLR 15/2005/M is no longer in force, except arts. 4 to 7 and the annexes: DLR 32/2017/M art. 35
  revoked it («É revogado o Decreto Legislativo Regional n.º 15/2005/M»), and art. 34 kept only «Os
  artigos 4.º a 7.º, assim como os anexos» until new rules replace them. Arts. 3 and 12, formalized
  here, are not among them.
* DLR 15/2005/M art. 12: a) ii) speaks of «curvas de raio inferior a 15 m (lancetes)», yet b) i)
  says «Nos lancetes, o raio mínimo é de 15 m, podendo baixar a 12 m em casos muito especiais».
  Every lancete is below the 15 m minimum, so it always needs the "muito especial" case
  (`dlr15_2005_lancete_never_meets_ordinary_minimum`). Not a finding: art. 12 was revoked by DLR
  32/2017/M art. 35 and is not among the articles that its art. 34 kept.
* DLR 15/2005/M art. 3 n.º 4: stretches of exactly 3 km fall in neither branch (`< 3 km`, `> 3 km`), and the branch
  for longer stretches refers to «a designação referida no n.º 3», which names none (numbering from 201 is in n.º 2).
  Both are resolved by the annex II list «conforme consta da relação anexa», so they are notes.
* DLR 1/2011/M art. 3: vehicles 21 to 25 years old may serve in Madeira although the national licence is suspended
  above 20 years (`dlr1_2011_regional_age_exceeds_national`): an intended regional adaptation.
* DLR 23/2018/M art. 3: the tranches total 3 411 days (`dlr23_2018_total`); art. 4 never loses time
  (`dlr23_2018_no_time_lost`).

## Left out
Portaria 295/2026 art. 3 n.ºs 3, 4 (references to Lei 66-B/2007, not read; only the routing is encoded), art. 9 n.º 5,
art. 12 n.º 2 (request for additional elements), art. 13 n.º 3, art. 14 n.ºs 2 to 4; Portaria 330/2026 art. 5 n.ºs 1
c), d), g), h), i), n.ºs 3, 4 (judgment/reporting/reference), art. 6 n.ºs 3, 4, 9, 13 (inputs only);
Decreto 2-A/2020 art. 23 a) to d), f), g) (competences); DLR 11/1983/M art. 2 n.º 5; DLR 15/2005/M art. 12 c);
DLR 23/2018/M art. 6 n.ºs 4, 5 (suspension of DRR 26/2012/M provisions and bonus timing, not read).
Triaged: DLR 1/2011/M art. 1 (reference-only), art. 5 (organisational).
-/

namespace Law.Acts.Varios.P1977

open Law
open Law.Prazos (calendario cpaEnd passaFim roll)

/-! ## Helpers -/

/-- The last of `dias` working days after `inicio`, in an administrative procedure.
Source: DL 4/2015 [anexo] art. 87 b), c), f) (vigor 1900-01-01). -/
def fimDiasUteis (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (cpaEnd calendario false inicio.toDays dias)

/-- A fixed date of the procedure, passed to the first working day when the service is closed.
Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def diaAberto (d : Date) : Date := Date.ofDays (roll calendario.opn d.toDays)

/-- The same calendar day `k` years later (no normalisation; used only for `≤` comparisons). -/
def plusYears (t : Date) (k : Nat) : Date := { t with y := t.y + k }

/-! ## Portaria 295/2026 — evaluation of diplomats -/

/-- Kinds of MNE service relevant to the definitions. -/
inductive MneService | secretariaGeral | otherInternal | external
  deriving DecidableEq, Repr

inductive MneRole | secretarioGeral | dirigenteSuperior1 | titularMissao
  deriving DecidableEq, Repr

/-- Source: Portaria 295/2026 [decreto] art. 2 a) (vigor 1900-01-01). The «dirigente máximo do serviço» per service. -/
def dirigenteMaximo : MneService → MneRole
  | .secretariaGeral => .secretarioGeral
  | .otherInternal => .dirigenteSuperior1
  | .external => .titularMissao

inductive ConsularPost | consulGeral | consul | other
  deriving DecidableEq, Repr

/-- Source: Portaria 295/2026 [decreto] art. 2 b) (vigor 1900-01-01). Consuls-general (even if equated to heads of
mission) and consuls are «dirigentes superiores de 2.º grau». -/
def isDirigenteSuperior2 : ConsularPost → Bool
  | .consulGeral | .consul => true
  | .other => false

/-- Source: Portaria 295/2026 [decreto] art. 3 n.º 2 (vigor 1900-01-01). The outside-service option exists when the
diplomat spent more than six months of the year (continuous or not) outside MNE services. -/
def outsideOptionApplies (daysOutside sixMonthsDays : Nat) : Bool := daysOutside > sixMonthsDays

inductive OutsideOption | lastEvaluation | firstAfterReturn
  deriving DecidableEq, Repr

/-- Source: Portaria 295/2026 [decreto] art. 3 n.º 6 (vigor 1900-01-01). The option must be in
writing within 15 working days of the end of the functions. -/
def optionDeadline (cessation : Date) : Date := fimDiasUteis cessation 15

/-- Functions ended on Monday, 1 March 2027: until the 22nd, and not the 16th. -/
example : optionDeadline ⟨2027, 3, 1⟩ = ⟨2027, 3, 22⟩ := by decide +kernel

/-- Source: Portaria 295/2026 [decreto] art. 3 n.ºs 2, 5, 6 (vigor 1900-01-01). An option counts when the case
qualifies (n.º 2, or n.º 5 at the end of an ambassador's/head of mission's functions), it is in writing and it is made
within the deadline. -/
def optionValid (daysOutside sixMonthsDays : Nat) (endOfAmbassadorFunctions : Bool)
    (written : Bool) (cessation made : Date) : Bool :=
  (outsideOptionApplies daysOutside sixMonthsDays || endOfAmbassadorFunctions) && written &&
    decide (made ≤ optionDeadline cessation)

inductive EvalRegime | portaria | portariaWithSiadap2 | lei66B_art2_n3
  deriving DecidableEq, Repr

/-- Source: Portaria 295/2026 [decreto] art. 3 n.ºs 1, 3, 4 (vigor 1900-01-01). Ambassadors and heads of mission:
regime of Lei 66-B/2007 art. 2 n.º 3; diplomats in management posts: this portaria with SIADAP 2 as subsidiary law;
others: this portaria. -/
def evalRegime (ambassadorOrHeadOfMission dirigente : Bool) : EvalRegime :=
  if ambassadorOrHeadOfMission then .lei66B_art2_n3
  else if dirigente then .portariaWithSiadap2 else .portaria

/-- A proposed composition of the comissão paritária. -/
structure Comissao where
  adminEffective : Nat
  adminSubstitutes : Nat
  councilMembersAmongAdmin : Nat
  categories : Nat
  electedEffectivePerCategory : Nat
  electedSubstitutesPerCategory : Nat
  termYears : Nat

/-- Source: Portaria 295/2026 [decreto] art. 9 n.ºs 2, 3, 4 (vigor 1900-01-01). Ten vogais: five Administration
(only one from the Council) and five elected, one per category; ten Administration designees (5 + 5 substitutes)
and ten elected (one effective and one substitute per category); two-year terms. -/
def comissaoValid (c : Comissao) : Bool :=
  c.adminEffective = 5 && c.adminSubstitutes = 5 && c.councilMembersAmongAdmin = 1 &&
  c.electedEffectivePerCategory = 1 && c.electedSubstitutesPerCategory = 1 &&
  c.adminEffective + c.categories * c.electedEffectivePerCategory = 10 &&
  c.categories * (c.electedEffectivePerCategory + c.electedSubstitutesPerCategory) = 10 &&
  c.termYears = 2

theorem p295_categories_five (c : Comissao) (h : comissaoValid c = true) : c.categories = 5 := by
  simp only [comissaoValid, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨⟨⟨⟨⟨_, _⟩, _⟩, h1⟩, h2⟩, _⟩, h3⟩, _⟩ := h
  rw [h1, h2] at h3
  omega

inductive Proposer | superior | headOfMissionAccrediting | delegatedSecondGrade | secretarioGeral
  deriving DecidableEq, Repr

/-- Inputs for art. 12. -/
structure ProposerCase where
  evalueeHeadsConsulate : Bool   -- titular of a consulado-geral or consulado
  internalService : Bool
  superiorAvailable : Bool       -- head of mission / 1.º grau exists, is present and not impeded
  delegated : Bool               -- competence delegated in a 2.º grau dirigente
  delegateOutranksEvaluee : Bool

/-- Source: Portaria 295/2026 [decreto] art. 12 n.ºs 1, 2 (vigor 1900-01-01). Who contracts objectives and proposes
the evaluation: the head of mission in the accrediting State for heads of consular posts; a delegated 2.º grau
dirigente of higher category in internal services; the superior (head of mission or 1.º grau); failing these, the
secretário-geral (n.º 2, without prejudice to the delegation). -/
def proposer (c : ProposerCase) : Proposer :=
  if c.evalueeHeadsConsulate then
    (if c.superiorAvailable then .headOfMissionAccrediting else .secretarioGeral)
  else if c.internalService && c.delegated && c.delegateOutranksEvaluee then .delegatedSecondGrade
  else if c.superiorAvailable then .superior
  else .secretarioGeral

theorem p295_delegation_needs_internal_and_rank (c : ProposerCase)
    (h : proposer c = .delegatedSecondGrade) :
    c.internalService = true ∧ c.delegateOutranksEvaluee = true := by
  unfold proposer at h
  cases c with
  | mk a b s d r => cases a <;> cases b <;> cases s <;> cases d <;> cases r <;> simp_all

inductive Phase | planning | contracting | revision | proposal | commission | harmonisation
  | communication | paritaria | homologation
  deriving DecidableEq, Repr

/-- Source: Portaria 295/2026 [decreto] art. 13 n.º 1 (vigor 1900-01-01). Deadline (last day) of each phase of the
evaluation of year `y`; `none` for the revision (no deadline) and for the paritária phase (computed from the
notification, see `paritariaDeadline`). -/
def phaseDeadline (y : Nat) : Phase → Option Date
  | .planning => some (diaAberto ⟨y - 1, 12, 31⟩)
  | .contracting => some (diaAberto ⟨y, 1, 31⟩)
  | .revision => none
  | .proposal => some (diaAberto ⟨y + 1, 1, 31⟩)
  | .commission => some (diaAberto ⟨y + 1, 2, 28⟩)
  | .harmonisation => some (diaAberto ⟨y + 1, 3, 31⟩)
  | .communication => some (diaAberto ⟨y + 1, 4, 15⟩)
  | .paritaria => none
  | .homologation => some (diaAberto ⟨y + 1, 5, 31⟩)

/-- Sunday, 31 January 2027: the contracting for 2027 may be done until Monday, 1 February. -/
example : phaseDeadline 2027 .contracting = some ⟨2027, 2, 1⟩ := by decide +kernel

/-- Source: Portaria 295/2026 [decreto] art. 13 n.º 1 e) (vigor 1900-01-01). The commission evaluates between
11 and 28 February. -/
def commissionWindowOk (y : Nat) (d : Date) : Bool :=
  decide ((⟨y + 1, 2, 11⟩ : Date) ≤ d) && decide (d ≤ diaAberto ⟨y + 1, 2, 28⟩)

/-- Source: Portaria 295/2026 [decreto] art. 13 n.º 1 h) (vigor 1900-01-01). Paritária review, when requested,
within 10 working days after notification. -/
def paritariaDeadline (notification : Date) : Date := fimDiasUteis notification 10

/-- Notified on Thursday, 15 April 2027: until the 29th, and not the 25th. -/
example : paritariaDeadline ⟨2027, 4, 15⟩ = ⟨2027, 4, 29⟩ := by decide +kernel

/-- Source: Portaria 295/2026 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Phases c) and h) are optional. -/
def phaseOptional : Phase → Bool
  | .revision | .paritaria => true
  | _ => false

/-- A notification on any day from 1 to 15 April leaves the 10 days before 31 May (evaluations of
2026 to 2035), and so does one on the last day of phase g) when the 15th passes (2026 to 2100). -/
theorem p295_review_window_before_homologation :
    (∀ y ∈ List.range' 2026 10, ∀ d ∈ List.range' 1 15,
      paritariaDeadline ⟨y + 1, 4, d⟩ < ⟨y + 1, 5, 31⟩) ∧
    ∀ y ∈ List.range' 2026 75,
      paritariaDeadline (diaAberto ⟨y + 1, 4, 15⟩) < ⟨y + 1, 5, 31⟩ := by
  constructor <;> decide +kernel

/-- Council choices under art. 14 n.º 1. -/
structure CouncilChoice where
  objectives : Nat
  competences : Nat
  weightObjectives : Rate   -- milli-percent

/-- Source: Portaria 295/2026 [decreto] art. 14 n.º 1 (vigor 1900-01-01). At least three objectives and three
competences; weight of objectives 50 %–70 % up to secretário de embaixada (inclusive), 60 %–70 % for the other
categories. -/
def councilChoiceValid (upToSecretarioEmbaixada : Bool) (c : CouncilChoice) : Bool :=
  decide (3 ≤ c.objectives) && decide (3 ≤ c.competences) &&
  decide ((if upToSecretarioEmbaixada then 50000 else 60000) ≤ c.weightObjectives) &&
  decide (c.weightObjectives ≤ 70000)

theorem p295_competences_weight_band (up : Bool) (c : CouncilChoice)
    (h : councilChoiceValid up c = true) :
    30000 ≤ 100000 - c.weightObjectives ∧
      100000 - c.weightObjectives ≤ (if up then 50000 else 40000) := by
  simp only [councilChoiceValid, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨_, _⟩, h1⟩, h2⟩ := h
  have hw : ∃ w : Int, c.weightObjectives = w := ⟨_, rfl⟩
  obtain ⟨w, hw⟩ := hw
  rw [hw] at h1 h2 ⊢
  cases up
  · have a : (60000 : Int) ≤ w := h1
    have b : w ≤ (70000 : Int) := h2
    show (30000 : Int) ≤ 100000 - w ∧ (100000 : Int) - w ≤ 40000
    omega
  · have a : (50000 : Int) ≤ w := h1
    have b : w ≤ (70000 : Int) := h2
    show (30000 : Int) ≤ 100000 - w ∧ (100000 : Int) - w ≤ 50000
    omega

/-- Source: Portaria 295/2026 [decreto] art. 14 n.º 5 (vigor 1900-01-01). The competence chosen for e-learning is
raised one level, up to the maximum of 5, when the training is completed with success. -/
def boostedCompetence (score : Nat) (completed : Bool) : Nat :=
  if completed then min (score + 1) 5 else score

theorem p295_boost_capped (s : Nat) (hs : s ≤ 5) (b : Bool) : boostedCompetence s b ≤ 5 := by
  unfold boostedCompetence; cases b <;> simp <;> omega

theorem p295_boost_useless_at_top : boostedCompetence 5 true = 5 := by decide

/-! ## Portaria 330/2026 — Tejo estuary fishing -/

/-- Source: Portaria 330/2026 [corpo] art. 3 n.ºs 1, 2 (vigor 1900-01-01). Commercial fishing: local fishing vessels
up to 11 m overall length and 75 kW engine power (any deck type), or apanhadores/pescadores apeados authorised by
DGRM. Length in cm, power in W. -/
def mayFishCommercially (localVessel : Bool) (lengthCm powerW : Nat) (authorisedApeado : Bool) : Bool :=
  (localVessel && lengthCm ≤ 1100 && powerW ≤ 75000) || authorisedApeado

/-- Source: Portaria 330/2026 [corpo] art. 4 n.ºs 1, 2 (vigor 1900-01-01). Gear allowed in the zone (licensed under
DL 73/2020 arts. 39 ff.), and the two auxiliary tools. -/
inductive Gear
  | corrico | canaLinhaMao | palangre | piteira | toneira | galricho | gaiola20 | gaiola30
  | dragaMao | dragaSarilho | tresmalhoDeriva | tresmalhoFundeado | emalharUmPano
  | facaMariscar | sachoCaboCurto | ancinho | bicheiro | camaroeiro
  deriving DecidableEq, Repr

/-- Measured characteristics of a gear in use (unused fields are ignored by the gear's check). Lengths in mm. -/
structure GearUse where
  hookOpeningMm : Nat := 0
  hooks : Nat := 0
  madreLengthMm : Nat := 0
  madres : Nat := 0
  perFisher : Nat := 0
  perVessel : Nat := 0
  openingLengthMm : Nat := 0
  meshMm : Nat := 0
  arcDistanceMm : Nat := 0
  lengthMm : Nat := 0
  heightMm : Nat := 0
  handleLengthMm : Nat := 0
  travessaMm : Nat := 0
  toothLengthMm : Nat := 0
  toothSpacingMm : Nat := 0
  barSpacingMm : Nat := 0
  widthMm : Nat := 0
  netsAboard : Nat := 0
  netsPerFleet : Nat := 0
  fleets : Nat := 0
  distanceFromVesselMm : Nat := 0
  driftAttachedToVessel : Bool := true

/-- Source: Portaria 330/2026 [corpo] art. 4 n.º 1 a)-p), n.º 2 (vigor 1900-01-01). Numeric limits of each gear
(hook openings, numbers of hooks/gear, mesh sizes, dimensions). -/
def gearOk : Gear → GearUse → Bool
  | .corrico, u => 8 ≤ u.hookOpeningMm
  | .canaLinhaMao, u => u.hooks ≤ 3 && 8 ≤ u.hookOpeningMm
  | .palangre, u => u.madreLengthMm ≤ 900000 && u.hooks ≤ 200 && 8 ≤ u.hookOpeningMm && u.madres ≤ 10
  | .piteira, u => u.hooks ≤ 9 && u.perFisher ≤ 2
  | .toneira, u => u.perFisher ≤ 2
  | .galricho, u => u.openingLengthMm ≤ 700 && 20 ≤ u.meshMm && u.perVessel ≤ 150
  | .gaiola20, u => u.arcDistanceMm ≤ 150 && 20 ≤ u.meshMm && u.perVessel ≤ 100
  | .gaiola30, u => u.lengthMm ≤ 400 && 30 ≤ u.meshMm && u.perVessel ≤ 150
  | .dragaMao, u => u.handleLengthMm ≤ 14000 && u.travessaMm = 500 && u.toothLengthMm ≤ 120 &&
      15 ≤ u.toothSpacingMm && 16 ≤ u.barSpacingMm && u.distanceFromVesselMm ≤ 50000
  | .dragaSarilho, u => u.widthMm ≤ 560 && u.heightMm ≤ 500 && u.toothLengthMm ≤ 170 &&
      25 ≤ u.toothSpacingMm && 30 ≤ u.meshMm
  | .tresmalhoDeriva, u => u.netsAboard ≤ 1 && u.lengthMm ≤ 40000 && u.heightMm ≤ 3000 &&
      80 ≤ u.meshMm && u.netsPerFleet ≤ 15
  | .tresmalhoFundeado, u => u.lengthMm ≤ 50000 && u.heightMm ≤ 2000 && 80 ≤ u.meshMm &&
      u.fleets ≤ 4 && u.netsPerFleet ≤ 10
  | .emalharUmPano, u => 100 ≤ u.meshMm && u.lengthMm ≤ 50000 && u.heightMm ≤ 4000 &&
      u.netsAboard ≤ 15 && u.driftAttachedToVessel
  | .facaMariscar, _ => true
  | .sachoCaboCurto, _ => true
  | .ancinho, _ => true
  | .bicheiro, _ => true
  | .camaroeiro, u => 20 ≤ u.meshMm

/-- Source: Portaria 330/2026 [corpo] art. 4 n.º 1 j) (vigor 1900-01-01). At most 10 licences for the winch dredge. -/
def maxWinchDredgeLicences : Nat := 10

/-- Finding (depends on the reading): if each net counts, a vessel using a caçada of 2 to 15 nets
meets the limit of 15 nets of art. 4 n.º 1 k) and breaks the limit of one. There is no defect if
«uma rede» is the whole caçada. -/
theorem p330_drift_trammel_limits_conflict (n : Nat) (h : 2 ≤ n ∧ n ≤ 15) :
    n ≤ 15 ∧ gearOk .tresmalhoDeriva
      { netsAboard := n, netsPerFleet := n, lengthMm := 40000, heightMm := 3000, meshMm := 80 } = false := by
  simp [gearOk]; omega

/-- Source: Portaria 330/2026 [corpo] art. 5 n.º 1 e) (vigor 1900-01-01). Anchored trammel and single-panel gillnets:
at most 24 consecutive hours set, then at least 12 hours out before being set again. -/
def anchoredNetSoakOk (hoursSet hoursOutBefore : Nat) : Bool := hoursSet ≤ 24 && 12 ≤ hoursOutBefore

/-- Source: Portaria 330/2026 [corpo] art. 5 n.º 1 f) (vigor 1900-01-01). Gillnets and trammel nets may not both be
used in the same tide. -/
def sameTideNetsOk (usesGillnet usesTrammel : Bool) : Bool := !(usesGillnet && usesTrammel)

/-- Source: Portaria 330/2026 [corpo] art. 5 n.º 1 j) (vigor 1900-01-01). No fishing in the cala de Saragoça from
1 June to 31 August. -/
def saragocaClosed (d : Date) : Bool := decide (601 ≤ d.m * 100 + d.d ∧ d.m * 100 + d.d ≤ 831)

/-- Places with a minimum fishing distance under art. 5 n.º 2. -/
inductive Place | quayOrTerminal | pontoonRampMilitaryFortLighthouseWarshipOps | dangerousCargoShip
  | beachInSeason
  deriving DecidableEq, Repr

/-- Source: Portaria 330/2026 [corpo] art. 5 n.º 2 c), d), e) (vigor 1900-01-01). Minimum distance (m): 300 from
quays and floating terminals; 100 from pontoons, ramps, military units, forts, lighthouses, lifeboat ramps, warships
and vessels in port operations; 500 from ships with dangerous cargo; 200 from the beach line in bathing areas in
season. -/
def minDistanceM : Place → Nat
  | .quayOrTerminal => 300
  | .pontoonRampMilitaryFortLighthouseWarshipOps => 100
  | .dangerousCargoShip => 500
  | .beachInSeason => 200

/-- Source: Portaria 330/2026 [corpo] art. 5 n.º 2 c)-e) (vigor 1900-01-01). Fishing "a menos de" the distance is banned. -/
def tooClose (p : Place) (distanceM : Nat) : Bool := distanceM < minDistanceM p

/-- Source: Portaria 330/2026 [corpo] art. 5 n.º 2 f), n.º 5 (vigor 1900-01-01). Drift gear is banned in poor
visibility; towed bottom-contact gear is banned in the ZEC/ZPE Estuário do Tejo. -/
def gearContextOk (drift poorVisibility towedBottom inZecZpe : Bool) : Bool :=
  !(drift && poorVisibility) && !(towedBottom && inZecZpe)

/-- Source: Portaria 330/2026 [corpo] art. 6 n.º 1 a) (vigor 1900-01-01). Bivalves only from sunrise to sunset and
never on Saturdays, Sundays or national holidays (`weekday`: 0 = Monday). -/
def bivalveTimeOk (d : Date) (nationalHoliday : Bool) (minute sunrise sunset : Nat) : Bool :=
  decide (d.weekday < 5) && !nationalHoliday && decide (sunrise ≤ minute) && decide (minute ≤ sunset)

/-- Source: Portaria 330/2026 [corpo] art. 6 n.º 1 b) (vigor 1900-01-01). Licensed apanhador/pescador: 50 kg a day. -/
def individualDailyCapKg : Nat := 50

inductive DredgeVessel | handDredge | winchDredge
  deriving DecidableEq, Repr

/-- Source: Portaria 330/2026 [corpo] art. 6 n.º 1 c), n.º 2 b) (vigor 1900-01-01). Daily cap per berbigoeira
vessel: 50 kg per crew member, at most 200 kg; the winch dredge is further limited to 100 kg. -/
def vesselDailyCapKg (g : DredgeVessel) (crew : Nat) : Nat :=
  let base := min (50 * crew) 200
  match g with
  | .handDredge => base
  | .winchDredge => min base 100

/-- Source: Portaria 330/2026 [corpo] art. 6 n.º 1 c), d), n.º 2 a), c) (vigor 1900-01-01). Operation conditions:
at most four apanhadores per vessel; crew working apeado within 50 m; upstream of the 25 de Abril bridge the vessel
used as platform is anchored fore and aft and the winch dredge is banned; downstream the winch-dredge vessel is
anchored by the bow. -/
def vesselOperationOk (g : DredgeVessel) (apanhadores distanceApeadoM : Nat) (upstream anchoredBow anchoredStern : Bool) :
    Bool :=
  apanhadores ≤ 4 && distanceApeadoM ≤ 50 &&
  (match g, upstream with
   | .winchDredge, true => false
   | .winchDredge, false => anchoredBow
   | .handDredge, true => anchoredBow && anchoredStern
   | .handDredge, false => true)

theorem p330_vessel_cap_binds_only_above_four (crew : Nat) (h : crew ≤ 4) :
    vesselDailyCapKg .handDredge crew = 50 * crew := by
  simp [vesselDailyCapKg]; omega

theorem p330_winch_cap_is_100_from_two_crew (crew : Nat) (h : 2 ≤ crew) :
    vesselDailyCapKg .winchDredge crew = 100 := by
  simp [vesselDailyCapKg]; omega

/-- Source: Portaria 330/2026 [corpo] art. 6 n.º 5 (vigor 1900-01-01). One vessel per owner/armador resident in a
riverside municipality, never licensed for both dredges at once. -/
def ownerLicensingOk (residentRiverside : Bool) (vesselsOfOwner : Nat) (bothDredges : Bool) : Bool :=
  residentRiverside && vesselsOfOwner ≤ 1 && !bothDredges

/-- Source: Portaria 330/2026 [corpo] art. 6 n.º 6 (vigor 1900-01-01). Priority upstream of the bridge for vessels
licensed for winch dredge or beam trawl in one of the last six years (`yearsSinceLicence`, 1 = last year). -/
def upstreamPriority (yearsSinceLicence : Option Nat) : Bool :=
  match yearsSinceLicence with
  | some k => 1 ≤ k && k ≤ 6
  | none => false

/-- Source: Portaria 330/2026 [corpo] art. 6 n.ºs 7, 8 (vigor 1900-01-01). At most 400 new apanhadores for
amêijoa-japonesa with hand dredge; 50 berbigoeira vessels. -/
def maxNewJapaneseClamApanhadores : Nat := 400

/-- Source: Portaria 330/2026 [corpo] art. 6 n.º 8 (vigor 1900-01-01). Number of berbigoeira vessels to license. -/
def berbigoeiraVessels : Nat := 50

theorem p330_winch_licences_within_berbigoeira : maxWinchDredgeLicences ≤ berbigoeiraVessels := by decide

/-- Source: Portaria 330/2026 [corpo] art. 6 n.ºs 10, 11 (vigor 1900-01-01). «Apanha de bivalves» in black letters at
least 10 cm high (yellow band for the hand dredge, all-orange hull for the winch dredge). -/
def markingOk (letterHeightMm : Nat) (black correctColour : Bool) : Bool :=
  100 ≤ letterHeightMm && black && correctColour

/-! ## Decreto 2-A/2020 — special protection duty -/

inductive Purpose | goods | health | postBankInsurance | physicalActivity | pets | otherJustified | work | other
  deriving DecidableEq, Repr

structure Citizen where
  age : Nat
  immunoOrChronicRisk : Bool
  onSickLeave : Bool
  healthOrCivilProtection : Bool
  politicianMagistrateSocialPartner : Bool

/-- Source: Decreto 2-A/2020 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Over 70, or immunosuppressed/chronically
ill persons considered at risk by the health authority. -/
def specialProtection (c : Citizen) : Bool := c.age > 70 || c.immunoOrChronicRisk

/-- Source: Decreto 2-A/2020 [decreto] art. 4 n.ºs 2, 3, 4 (vigor 1900-01-01). Whether a protected citizen may
circulate for the purpose (collective physical activity is excluded; "outros motivos" need justification;
work only for the n.º 1 b) group not on sick leave; exemptions of n.º 4). -/
def mayCirculate (c : Citizen) (p : Purpose) (collective justified : Bool) : Bool :=
  if !specialProtection c || c.healthOrCivilProtection || c.politicianMagistrateSocialPartner then true
  else match p with
    | .goods | .health | .postBankInsurance | .pets => true
    | .physicalActivity => !collective
    | .otherJustified => justified
    | .work => c.immunoOrChronicRisk && !c.onSickLeave
    | .other => false

theorem d2a2020_over70_no_work_purpose (c : Citizen) (h : c.age > 70) (hr : c.immunoOrChronicRisk = false)
    (h1 : c.healthOrCivilProtection = false) (h2 : c.politicianMagistrateSocialPartner = false) (a b : Bool) :
    mayCirculate c .work a b = false := by
  simp [mayCirculate, specialProtection, h, hr, h1, h2]

/-- Source: Decreto 2-A/2020 [decreto] art. 23 e) (vigor 1900-01-01). The measure the transport ministers may set:
maximum passengers reduced to one third of the seats. -/
def maxPassengers (seats : Nat) : Nat := seats / 3

/-! ## DLR 11/1983/M — civil protection insurance surcharges -/

inductive InsuranceLine | fire | agriculturalLivestock | lifeHealthWorkMotorLiabilityPersonal | other
  deriving DecidableEq, Repr

/-- Source: DLR 11/1983/M [corpo] art. 1 1) (vigor 2013-01-01). Surcharge rate: 13 % fire, 4 % agricultural and
livestock, 2 % life, health, work accidents, motor, liability and personal accidents. -/
def surchargeRate : InsuranceLine → Rate
  | .fire => 13000
  | .agriculturalLivestock => 4000
  | .lifeHealthWorkMotorLiabilityPersonal => 2000
  | .other => 0

/-- Source: DLR 11/1983/M [corpo] art. 1 2) (vigor 2013-01-01). The base is premiums plus charges plus the cost of the
policy or addendum (exact, units of 10⁻⁵ cent). -/
def surcharge (l : InsuranceLine) (premium charges policyCost : Cents) : Int :=
  scaled (premium + charges + policyCost) (surchargeRate l)

/-- Month index `y*12 + (m-1)`. -/
def monthIdx (y m : Nat) : Nat := y * 12 + (m - 1)

def lastDayOfMonth (i : Nat) : Date :=
  let y := i / 12
  let m := i % 12 + 1
  ⟨y, m, Date.daysInMonth y m⟩

/-- Source: DLR 11/1983/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Literal first clause: deposit during the second
month after the collection month. -/
def depositMonth (collection : Nat) : Nat := collection + 2

/-- Source: DLR 11/1983/M [corpo] art. 2 n.º 2 (vigor 1900-01-01). Second clause, with «mês
anterior» read as the month before the deposit: the deposit covers the amount collected in that
month. -/
def coveredMonth (deposit : Nat) : Nat := deposit - 1

/-- Alternative reading of n.º 2 consistent with «mês anterior»: deposit in the month after collection. -/
def depositMonthAlt (collection : Nat) : Nat := collection + 1

/-- Source: DLR 11/1983/M [corpo] art. 2 n.º 3 (vigor 1900-01-01). Within 10 days after the deposit period ends, the
insurer sends the deposit slip and the list of collections by line. Both ends pass a Sunday or
holiday. -/
def reportDeadline (depositMonthIdx : Nat) : Date :=
  passaFim ((passaFim (lastDayOfMonth depositMonthIdx)).addDays 10)

/-- Deposit in April 2026: the 10 days end on Sunday, 10 May, and pass to Monday. Deposit in May:
the 31st is a Sunday, so the 10 days run from 1 June, and 11 June is a Thursday. -/
example : reportDeadline (monthIdx 2026 4) = ⟨2026, 5, 11⟩ ∧
    reportDeadline (monthIdx 2026 5) = ⟨2026, 6, 11⟩ := by decide +kernel

/-- Finding (depends on the reading): if «mês anterior» is the month before the deposit, it is never
the month of the collections. There is no defect if it is the month of the collections itself. -/
theorem dlr11_1983_deposit_clauses_disagree (m : Nat) : coveredMonth (depositMonth m) ≠ m := by
  simp [coveredMonth, depositMonth]

/-- Finding (depends on the reading): for collections of January 2026 the report is due on 10 April
with a deposit in the second month, and on 10 March with a deposit in the next month. -/
theorem dlr11_1983_readings_differ :
    reportDeadline (depositMonth (monthIdx 2026 1)) = ⟨2026, 4, 10⟩ ∧
    reportDeadline (depositMonthAlt (monthIdx 2026 1)) = ⟨2026, 3, 10⟩ := by decide +kernel

/-- Source: DLR 11/1983/M [corpo] art. 2 n.º 4 (vigor 1900-01-01). ISP reports by 31 March (semester ended
31 December) and 30 September (semester ended 30 June), passed from a Sunday or holiday. -/
def ispReportDeadline (y : Nat) (secondSemesterOfPreviousYear : Bool) : Date :=
  passaFim (if secondSemesterOfPreviousYear then ⟨y, 3, 31⟩ else ⟨y, 9, 30⟩)

/-- 31 March 2024 was Easter Sunday: until Monday, 1 April. -/
example : ispReportDeadline 2024 true = ⟨2024, 4, 1⟩ ∧
    ispReportDeadline 2024 false = ⟨2024, 9, 30⟩ := by decide +kernel

/-! ## DLR 15/2005/M — Madeira regional road network -/

/-- Source: DLR 15/2005/M [decreto] art. 3 n.º 2 (vigor 1900-01-01). Complementary roads are numbered from 201. -/
def complementaryNumberOk (n : Nat) : Bool := 201 ≤ n

inductive StretchDesignation | parentWithSuffix | ownComplementaryNumber | unspecified
  deriving DecidableEq, Repr

/-- Source: DLR 15/2005/M [decreto] art. 3 n.º 4 (vigor 1900-01-01). Former principal stretches moved to the
complementary network: under 3 km keep the principal designation with a suffix (101-1); over 3 km take the
complementary designation. Exactly 3 km is not covered by the text (the annex fixes the names). Length in m. -/
def stretchDesignation (lengthM : Nat) : StretchDesignation :=
  if lengthM < 3000 then .parentWithSuffix
  else if lengthM > 3000 then .ownComplementaryNumber
  else .unspecified

/-- Source: DLR 15/2005/M [decreto] art. 12 a) (vigor 1900-01-01). Maximum gradient: 9 % as a rule, 12 % with
justification; in curves of radius under 15 m (lancetes) 5 %, except very special justified cases (still within
the 12 % ceiling of i)). Gradient in milli-percent, radius in cm. -/
def gradientOk (gradient : Rate) (radiusCm : Nat) (justified veryspecial : Bool) : Bool :=
  if radiusCm < 1500 then
    decide (gradient ≤ 5000) || (veryspecial && decide (gradient ≤ 12000))
  else
    decide (gradient ≤ 9000) || (justified && decide (gradient ≤ 12000))

/-- Source: DLR 15/2005/M [decreto] art. 12 a) ii) (vigor 1900-01-01). A lancete is a curve of radius under 15 m. -/
def isLancete (radiusCm : Nat) : Bool := radiusCm < 1500

/-- Source: DLR 15/2005/M [decreto] art. 12 b) i) (vigor 1900-01-01). In lancetes the minimum radius is 15 m, down to
12 m in very special justified cases. -/
def lanceteRadiusOk (radiusCm : Nat) (veryspecial : Bool) : Bool :=
  decide (1500 ≤ radiusCm) || (veryspecial && decide (1200 ≤ radiusCm))

/-- Note, not a finding: no lancete meets the ordinary minimum radius. Art. 12 was revoked by DLR
32/2017/M art. 35, and art. 34 did not keep it. -/
theorem dlr15_2005_lancete_never_meets_ordinary_minimum (r : Nat) (h : isLancete r = true) :
    lanceteRadiusOk r false = false := by
  simp [isLancete, lanceteRadiusOk] at *; omega

/-! ## DLR 1/2011/M — collective transport of children in Madeira -/

/-- Source: DLR 1/2011/M [corpo] art. 3 n.ºs 1, 2 (vigor 2017-01-17). A vehicle running only in Madeira may be used
if it is not older than 25 years from first registration and has an approved tachograph (other licensing
requirements are an input). -/
def regionalVehicleOk (firstRegistration t : Date) (tachograph otherRequirements : Bool) : Bool :=
  decide (t ≤ plusYears firstRegistration 25) && tachograph && otherRequirements

/-- Source: Lei 13/2006 [corpo] art. 5 n.º 3 b) (vigor 2026-03-25). National rule: the licence is suspended when the
vehicle is more than 20 years old from first registration. -/
def nationalLicenceSuspendedForAge (firstRegistration t : Date) : Bool :=
  decide (plusYears firstRegistration 20 < t)

theorem dlr1_2011_regional_age_exceeds_national (f t : Date)
    (h1 : plusYears f 20 < t) (h2 : t ≤ plusYears f 25) :
    regionalVehicleOk f t true true = true ∧ nationalLicenceSuspendedForAge f t = true := by
  simp [regionalVehicleOk, nationalLicenceSuspendedForAge, h1, h2]

/-- Facts of an exceptional transport (art. 4). -/
structure ExceptionalTransport where
  authorised : Bool
  driverYearsInCategory : Nat
  cqmRequired : Bool
  hasCqm : Bool
  extinguisher : Bool
  firstAidKit : Bool
  inspectionRequired : Bool
  inspectionApproved : Bool
  children : Nat
  seats : Nat
  under12InFrontOrNextToDriver : Bool
  twoFloors : Bool
  vigilantes : Nat
  seatbeltsAndRestraints : Bool
  under3Aboard : Bool

/-- Source: DLR 1/2011/M [corpo] art. 4 n.º 3 a)-d), f) (vigor 1900-01-01). Conditions other than vigilantes. -/
def conditionsExceptE (x : ExceptionalTransport) : Bool :=
  2 ≤ x.driverYearsInCategory && (!x.cqmRequired || x.hasCqm) &&
  x.extinguisher && x.firstAidKit && (!x.inspectionRequired || x.inspectionApproved) &&
  x.children ≤ x.seats &&
  (!(x.seats > 9) || !x.under12InFrontOrNextToDriver) &&
  (x.seatbeltsAndRestraints || !x.under3Aboard)

/-- Source: DLR 1/2011/M [corpo] art. 4 n.º 3 e) (vigor 1900-01-01). Over nine seats: one vigilante; two if the
vehicle has two floors or carries more than 30 children. -/
def conditionE (x : ExceptionalTransport) : Bool :=
  if x.seats > 9 then
    (if x.twoFloors || x.children > 30 then 2 ≤ x.vigilantes else 1 ≤ x.vigilantes)
  else true

/-- Source: DLR 1/2011/M [corpo] art. 4 n.ºs 4, 5 (vigor 1900-01-01). Coima frames in euro: unauthorised
exceptional transport 150–500; breach of one or more n.º 3 conditions 100–300. -/
def coimaFrames (x : ExceptionalTransport) : List (Nat × Nat) :=
  (if x.authorised then [] else [(150, 500)]) ++
  (if conditionsExceptE x && conditionE x then [] else [(100, 300)])

inductive Liable | transporter | organiser
  deriving DecidableEq, Repr

/-- Source: DLR 1/2011/M [corpo] art. 4 n.º 6 (vigor 1900-01-01). The transporter is liable, except for the
vigilante condition e), for which the organiser is. -/
def liable (x : ExceptionalTransport) : List Liable :=
  (if !x.authorised || !conditionsExceptE x then [.transporter] else []) ++
  (if conditionE x then [] else [.organiser])

theorem dlr1_2011_only_vigilante_breach_hits_organiser (x : ExceptionalTransport)
    (ha : x.authorised = true) (hc : conditionsExceptE x = true) (he : conditionE x = false) :
    liable x = [.organiser] ∧ coimaFrames x = [(100, 300)] := by
  simp [liable, coimaFrames, ha, hc, he]

/-! ## DLR 23/2018/M — recovery of teachers' service time (Madeira) -/

/-- Source: DLR 23/2018/M [corpo] art. 3 n.º 1 (vigor 1900-01-01). Tranches added on 1 January: 545 days in each
year 2019 to 2024, 141 days in 2025. -/
def tranches : List (Date × Nat) :=
  [(⟨2019,1,1⟩, 545), (⟨2020,1,1⟩, 545), (⟨2021,1,1⟩, 545), (⟨2022,1,1⟩, 545),
   (⟨2023,1,1⟩, 545), (⟨2024,1,1⟩, 545), (⟨2025,1,1⟩, 141)]

theorem dlr23_2018_total : (tranches.map Prod.snd).foldl (· + ·) 0 = 3411 := by decide

/-- Source: DLR 23/2018/M [corpo] art. 3 n.ºs 1, 2 (vigor 1900-01-01). Days recovered by date `t`: tranches dated on
or before `t` (and before the end of the employment link, if any), never more than the teacher's uncounted time. -/
def recovered (owed : Nat) (t : Date) (cessation : Option Date) : Nat :=
  let ok (d : Date) : Bool := decide (d ≤ t) && (match cessation with | some c => decide (d < c) | none => true)
  min owed ((tranches.filter (fun p => ok p.1)).map Prod.snd |>.foldl (· + ·) 0)

theorem dlr23_2018_recovered_le_owed (o : Nat) (t : Date) (c : Option Date) : recovered o t c ≤ o := by
  unfold recovered; exact Nat.min_le_left _ _

/-- Source: DLR 23/2018/M [corpo] art. 4 n.ºs 1, 2 (vigor 1900-01-01). Day (counted from entry into the escalão) on
which the teacher progresses: when the requirement `req` minus credited time `credited` is met, but never before one
year (365 days) of stay. -/
def progressionDay (req credited : Nat) : Nat := max (req - credited) 365

/-- Source: DLR 23/2018/M [corpo] art. 4 n.º 3 (vigor 1900-01-01). The provisional stay beyond what the requirement
needed counts for progression in the next escalão. -/
def carryOver (req credited : Nat) : Nat := progressionDay req credited - (req - credited)

theorem dlr23_2018_no_time_lost (req c : Nat) :
    progressionDay req c - carryOver req c = req - c ∧ carryOver req c ≤ 365 := by
  unfold carryOver progressionDay; omega

/-- Source: DLR 23/2018/M [corpo] art. 6 n.ºs 1, 3 (vigor 2026-04-29). Teachers who progressed to the 2.º, 3.º or 4.º
escalão with more than four years (48 months) in the previous one get the remaining time counted in the new
escalão (unless covered by the portaria of art. 39 n.º 3 of the Estatuto). Months. -/
def remainingCredit (newEscalao monthsInPrevious : Nat) (excepted : Bool) : Nat :=
  if !excepted && 2 ≤ newEscalao && newEscalao ≤ 4 && monthsInPrevious > 48 then monthsInPrevious - 48 else 0

/-- Source: DLR 23/2018/M [corpo] art. 6 n.ºs 2, 3, 7 (vigor 2026-04-29). Teachers moved from the 4.º–6.º escalões
(DL 312/99) to the 1.º–3.º (DLR 6/2008/M) recover one year and reach the 4.º escalão at 15 years of service
(20 for bacharéis). -/
def reachesFourthEscalao (fromOldEscalao yearsOfService : Nat) (bacharel excepted : Bool) : Bool :=
  !excepted && 4 ≤ fromOldEscalao && fromOldEscalao ≤ 6 &&
    decide ((if bacharel then 20 else 15) ≤ yearsOfService)

/-- Source: DLR 23/2018/M [corpo] art. 6 n.º 6 (vigor 2026-04-29). Required training: 12 h 30 min per complete year
actually served in each escalão (minutes). -/
def requiredTrainingMinutes (completeYears : Nat) : Nat := 750 * completeYears

/-! ## DLR 18/2025/A — cheque-dentista -/

/-- Source: DLR 18/2025/A [corpo] art. 2 (vigor 2026-11-10). Eligible when the household's annual gross income per
capita is at most 14 times the Azores RMMG plus 20 % (cents, exact). -/
def chequeDentistaEligible (registeredSRS : Bool) (perCapitaAnnual rmmgAzores : Cents) : Bool :=
  registeredSRS && decide (100 * perCapitaAnnual ≤ 14 * rmmgAzores * 120)

theorem dlr18_2025_ceiling_monotone (i r r' : Cents) (hr : r ≤ r')
    (h : chequeDentistaEligible true i r = true) : chequeDentistaEligible true i r' = true := by
  simp only [chequeDentistaEligible, Bool.true_and, decide_eq_true_eq] at *
  unfold Cents at *; omega

end Law.Acts.Varios.P1977
