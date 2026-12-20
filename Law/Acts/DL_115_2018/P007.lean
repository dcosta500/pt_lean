import Law.Common
import Law.Trabalho.LTFP

/-!
# DL 115/2018 (special careers of conservador and oficial de registos), batch 007

## Articles formalized
art. 6 (180-day deadline for the remuneration diploma), 14 (entry into the conservador career: degree routes,
initial training of 12 months outside the probation period, fixed-term contract or comissão de serviço for the
training, pay option, 60 / 10 / 30 / 30-day timeline, two-year occupation duty, bar after withdrawal, compensation),
15 (recruitment by concurso, biennial simplified movement, 120-day portaria deadline, two-year occupation duty and bar
from the next procedure), 16 (240-day probation from start of functions), 26 (entry into the oficial career: degree,
five-month training inside the probation period, two-year occupation duty after probation, bar, compensation), 27
(admission to oficial de registos especialista: ten years and rating not below Adequado; 30 % cap; above 25 % needs a
reasoned proposal and favourable opinion; one-year occupation duty), 28 (as art. 15 for oficiais), 29 (240-day
probation), 31 (impediments and the exceptions of n.º 2), 33 (mobility: 18 months in the category, three years
intercareer, option for base pay of origin), 35 (seniority lists by 30 June, reference 31 December of the previous
year), 38 (120-day deadline for the SIADAP adaptation portaria), 40 (transition of adjuntos: district pools lasting
five years, extinction on placement, last five years of service as adjunto in the concurso), 42 (service time counted
for the transition; substitution periods over 30 days).

Triaged: none.

## Modelling choices and readings
* Days are counted as calendar days (`Date.addDays`); "anos" are added on the calendar (`plusYears`), "meses" are
  kept as month counts. The statute does not say how 29 February anniversaries fall; `plusYears` keeps the day number.
* The entry into force of DL 115/2018 is not in the DB text (art. 49 only fixes "produz efeitos a 1 de janeiro de
  2018"); it is a parameter for arts. 6 and 38. The publication date 2018-12-21 (DB header) is the trigger of arts.
  14 n.º 12 and 15 n.º 3.
* Judgement inputs (rating "não inferior a Adequado", the art. 2020 CC cohabitation condition, "considerado
  necessário") are `Bool` inputs.
* Art. 31: "parentes ou afins na linha reta ou até ao 2.º grau da linha colateral" is encoded as any degree in the
  direct line, degree ≤ 2 in the collateral line, for both kinship and affinity. n.º 2 is applied as an exception to
  n.º 1 for the two cases it names.
* Art. 42 n.º 2: each substitution period counts in full if it exceeds 30 days, and not at all otherwise (cliff:
  `n42_cliff`).

## Notes (not findings)
* Art. 14 n.º 10 counts the 30 days from "o final do prazo referido no n.º 7" (the 60 days for the lists), not from
  the 10-day preference period of n.º 8. Read literally, the preference window always closes at least 20 days before
  the placement deadline (`n14_preferences_before_placement`), so the timeline stays coherent.
* Arts. 14 n.º 11 and 15 n.º 5 (conservador) state the same two-year duty from the same start; their consequences
  add up (compensation, n.º 15 of art. 14; bar from the next procedure, n.º 6 of art. 15). For oficiais, art. 28 n.º 5
  (two years from the contract) is implied by art. 26 n.º 3 (two years after a 240-day probation that starts no earlier
  than the contract): `n26_duty_implies_n28_duty`.
* The 240-day probation of arts. 16 and 29 equals the LTFP period for técnico superior (Lei 35/2014 art. 49 n.º 1 c),
  read in this session): `probation_eq_ltfp_tecnico_superior`. The five-month oficial training (art. 26 n.º 2) always
  fits inside it (`n26_training_fits_probation`).
* Art. 27 n.º 2 counts against the whole oficial category: with three or fewer oficiais no especialista post is
  allowed (`n27_small_category_none`).

## Findings
* Art. 14 n.º 10 has the placement results publicized «nos locais previstos no n.º 6», but n.º 6
  (training pay) names no place. The only places of the article are in n.º 7: «na sede do IRN,
  I. P., e, bem assim, publicadas no respetivo sítio institucional na Internet». Only the wrong
  reference is claimed. That a publicity made nowhere meets the rule is the literal result of it
  (`n14_10_literal_any_place`, `n14_10_readings_differ`), which nobody would defend: the duty to
  publicize stays, in the places of n.º 7.

## Left out
Art. 14 n.º 13 (subsidiary application of the regime and the LTFP), art. 15 n.º 3 and 28 n.º 3 content of the
portaria, art. 31 reference to Código do Notariado art. 5 n.º 3 (only the exceptions written in n.º 2 are encoded),
art. 38 content of SIADAP, art. 40 n.º 6 (reasoned assignment decision).
-/

namespace Law.Acts.DL_115_2018.P007

open Law

/-- Calendar anniversary `k` years later (day number kept). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Publication date of DL 115/2018 (DR n.º 246/2018, Série I, 2018-12-21). -/
def publication : Date := ⟨2018, 12, 21⟩

/-! ## Deadlines for implementing acts (arts. 6, 14 n.º 12, 15 n.º 3, 38) -/

/-- Source: DL 115/2018 [corpo] art. 6 (vigor 1900-01-01). Remuneration positions fixed by a diploma to be approved
within 180 days after entry into force (entry into force is a parameter). -/
def remunerationDiplomaDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 180

/-- Source: DL 115/2018 [corpo] art. 38 (vigor 1900-01-01). SIADAP adaptation portaria within 120 days after entry
into force. -/
def siadapPortariaDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 120

/-- Source: DL 115/2018 [corpo] art. 14 n.º 12 (vigor 2026-10-28). Training portaria within 120 days after
publication. -/
def trainingPortariaDeadline : Date := publication.addDays 120

/-- Source: DL 115/2018 [corpo] art. 15 n.º 3 (vigor 2026-10-28). Concurso portaria within 120 days after
publication. -/
def concursoPortariaDeadline : Date := publication.addDays 120

/-! ## Art. 14: entry into the conservador career -/

/-- Degree routes of art. 14 n.º 1 a). `pre74_2006`: law degree before DL 74/2006; `bologna`: law degree under
DL 74/2006 (or equivalent recognized degree for route iii). -/
structure Degree where
  pre74_2006 : Bool
  bologna : Bool
  /-- curricular part of a master's / doctorate in law at a Portuguese university, or recognized equivalent -/
  mastersCurricular : Bool
  /-- effective years of experience in registry services -/
  registryYears : Nat

/-- Source: DL 115/2018 [corpo] art. 14 n.º 1 (vigor 2026-10-28). Cumulative entry requirements: general public
employment requirements, one of routes i) to iii), and approval in the initial training course. -/
def conservadorEntry (general : Bool) (d : Degree) (trainingPassed : Bool) : Bool :=
  general &&
  (d.pre74_2006 || (d.bologna && d.mastersCurricular) || (d.bologna && decide (5 ≤ d.registryYears))) &&
  trainingPassed

/-- A Bologna graduate without the master's part needs at least five years of registry experience. -/
theorem n14_bologna_needs_five_years (g t : Bool) (n : Nat) (h : n < 5) :
    conservadorEntry g ⟨false, true, false, n⟩ t = false := by
  simp [conservadorEntry]; omega

/-- Source: DL 115/2018 [corpo] art. 14 n.º 3 (vigor 2026-10-28). Initial training: 12 months, before admission,
not part of the probation period. -/
def conservadorTrainingMonths : Nat := 12

/-- Bond during training. -/
inductive TrainingBond | fixedTermContract | comissaoServico
  deriving DecidableEq, Repr

/-- Source: DL 115/2018 [corpo] art. 14 n.º 4 (vigor 2026-10-28). After approval in the concurso: comissão de
serviço if the candidate holds an indefinite public employment bond, otherwise a fixed-term contract with IRN.
Source: DL 115/2018 [corpo] art. 14 n.º 5 (vigor 2026-10-28). Either bond lasts the training period (months). -/
def trainingBond (indefinitePublicBond : Bool) : TrainingBond × Nat :=
  (if indefinitePublicBond then .comissaoServico else .fixedTermContract, conservadorTrainingMonths)

/-- Source: DL 115/2018 [corpo] art. 14 n.º 6 (vigor 2026-10-28). Monthly pay during training: the amount fixed by
the art. 6 diploma, or, in comissão de serviço and at the candidate's option, the pay of origin. -/
def trainingPay (bond : TrainingBond) (optsForOrigin : Bool) (diplomaAmount originPay : Cents) : Cents :=
  if bond = .comissaoServico ∧ optsForOrigin then originPay else diplomaAmount

/-- A fixed-term trainee always gets the diploma amount. -/
theorem n14_fixed_term_no_option (o : Bool) (a p : Cents) : trainingPay .fixedTermContract o a p = a := by
  simp [trainingPay]

/-- Timeline of art. 14 n.os 7, 8, 10, 11, in day numbers (`Date.toDays`). -/
structure Timeline where
  completion : Nat   -- end of the training course
  lists : Nat        -- publication of the final lists
  preferences : Nat  -- candidate's indication of preferences
  placements : Nat   -- publicity of the placements
  contract : Nat     -- indefinite contract

/-- Source: DL 115/2018 [corpo] art. 14 n.º 7 (vigor 2026-10-28). Lists within 60 days after completion.
Source: DL 115/2018 [corpo] art. 14 n.º 8 (vigor 2026-10-28). Preferences within 10 days of the lists.
Source: DL 115/2018 [corpo] art. 14 n.º 10 (vigor 2026-10-28). Placements within 30 days after the end of the
n.º 7 period.
Source: DL 115/2018 [corpo] art. 14 n.º 11 (vigor 2026-10-28). Contract within 30 days of the placements. -/
def timelineOk (t : Timeline) : Prop :=
  t.completion ≤ t.lists ∧ t.lists ≤ t.completion + 60 ∧
  t.lists ≤ t.preferences ∧ t.preferences ≤ t.lists + 10 ∧
  t.placements ≤ t.completion + 60 + 30 ∧
  t.placements ≤ t.contract ∧ t.contract ≤ t.placements + 30

/-- The last day for preferences is always at least 20 days before the placement deadline of n.º 10 (literal
reading, counted from the end of the n.º 7 period). -/
theorem n14_preferences_before_placement (t : Timeline) (h : timelineOk t) :
    t.lists + 10 + 20 ≤ t.completion + 60 + 30 := by
  unfold timelineOk at h; omega

/-- Overall: the indefinite contract is signed at most 120 days after the end of training. -/
theorem n14_contract_within_120 (t : Timeline) (h : timelineOk t) : t.contract ≤ t.completion + 120 := by
  unfold timelineOk at h; omega

/-- Places where IRN publicizes. -/
inductive Place | irnSeat | irnWebsite
  deriving DecidableEq, Repr

/-- Places named in each number of art. 14 (only n.º 7 names any).
Source: DL 115/2018 [corpo] art. 14 n.º 7 (vigor 2026-10-28). Lists posted at the IRN seat and on its website. -/
def placesInNumber : Nat → List Place
  | 7 => [.irnSeat, .irnWebsite]
  | _ => []

/-- Source: DL 115/2018 [corpo] art. 14 n.º 10 (vigor 2026-10-28). Placements publicized "nos locais previstos no
n.º 6": a publicity in `used` satisfies the place requirement when it covers every place of the referenced number. -/
def placementPlacesOk (refNumber : Nat) (used : List Place) : Bool :=
  (placesInNumber refNumber).all (fun p => used.contains p)

/-- With the reference as printed (n.º 6, which names no place), the place requirement is empty.
Only the wrong reference is a finding, not that a publicity made nowhere meets the rule. -/
theorem n14_10_literal_any_place (used : List Place) : placementPlacesOk 6 used = true := rfl

/-- Finding: n.º 10 says n.º 6 where the places are in n.º 7. With the reference corrected, a
publicity made nowhere fails. -/
theorem n14_10_readings_differ : placementPlacesOk 6 [] = true ∧ placementPlacesOk 7 [] = false := by decide

/-- Source: DL 115/2018 [corpo] art. 14 n.º 11 (vigor 2026-10-28). Effective occupation for at least two years
from the contract. Source: DL 115/2018 [corpo] art. 15 n.º 5 (vigor 2026-10-28). Same duty for those placed by
concurso. -/
def conservadorDutyEnd (contract : Date) : Date := plusYears contract 2

/-- Consequences of withdrawal / breach for a conservador candidate. -/
structure Consequences where
  barredNextProcedure : Bool
  compensateTraining : Bool
  deriving DecidableEq, Repr

/-- Source: DL 115/2018 [corpo] art. 14 n.º 14 (vigor 2026-10-28). Withdrawal after selection bars the next
concurso. Source: DL 115/2018 [corpo] art. 14 n.º 15 (vigor 2026-10-28). Withdrawal after the start of training or
breach of the occupation duty: compensation of the training cost. Source: DL 115/2018 [corpo] art. 15 n.º 6
(vigor 2026-10-28). Breach of the n.º 5 duty bars the next procedure. -/
def conservadorConsequences (withdrewAfterSelection withdrewAfterTrainingStart breachedDuty : Bool) :
    Consequences :=
  ⟨withdrewAfterSelection || withdrewAfterTrainingStart || breachedDuty,
   withdrewAfterTrainingStart || breachedDuty⟩

/-- Source: DL 115/2018 [corpo] art. 15 n.º 2 (vigor 2026-10-28). Simplified movement procedure every two years,
when considered necessary. Source: DL 115/2018 [corpo] art. 28 n.º 2 (vigor 2026-10-28). Same for oficiais. -/
def movementDue (necessary : Bool) (lastMovementYear year : Nat) : Bool :=
  necessary && decide (lastMovementYear + 2 ≤ year)

/-! ## Probation (arts. 16, 29) -/

/-- Source: DL 115/2018 [corpo] art. 16 (vigor 1900-01-01). Conservador probation: 240 days from the start of
functions in the post applied for. Source: DL 115/2018 [corpo] art. 29 (vigor 1900-01-01). Same for oficiais. -/
def probationDays : Nat := 240

def probationEnd (startOfFunctions : Date) : Date := startOfFunctions.addDays probationDays

theorem probation_eq_ltfp_tecnico_superior :
    probationDays = Law.Trabalho.LTFP.probIndet .tecnicoSuperior := rfl

/-! ## Art. 26: entry into the oficial career -/

/-- Accepted degrees. -/
inductive OficialDegree | direito | solicitadoria | administracaoPublica | other
  deriving DecidableEq, Repr

/-- Source: DL 115/2018 [corpo] art. 26 n.º 1 (vigor 2026-10-28). General requirements and a licenciatura in
Direito, Solicitadoria or Administração Pública. -/
def oficialEntry (general : Bool) (d : OficialDegree) : Bool := general && d != .other

/-- Source: DL 115/2018 [corpo] art. 26 n.º 2 (vigor 2026-10-28). Five-month training right after entry, inside the
probation period. -/
def oficialTrainingMonths : Nat := 5

/-- Five months are at most 5 × 31 days, inside the 240-day probation. -/
theorem n26_training_fits_probation : oficialTrainingMonths * 31 < probationDays := by decide

/-- Source: DL 115/2018 [corpo] art. 26 n.º 3 (vigor 2026-10-28). Occupation for at least two years after the
probation period. -/
def oficialEntryDutyEnd (startOfFunctions : Date) : Date := plusYears (probationEnd startOfFunctions) 2

/-- Source: DL 115/2018 [corpo] art. 28 n.º 5 (vigor 2026-10-28). Occupation for at least two years from the
indefinite contract (oficiais placed by concurso). -/
def oficialConcursoDutyEnd (contract : Date) : Date := plusYears contract 2

/-- In day numbers: with functions starting no earlier than the contract, the art. 26 n.º 3 duty (2 years after
the 240-day probation) outlasts the art. 28 n.º 5 duty (2 years after the contract), for any 2-year length `L`. -/
theorem n26_duty_implies_n28_duty (contract start L : Nat) (h : contract ≤ start) :
    contract + L ≤ start + probationDays + L := by
  unfold probationDays; omega

/-- Source: DL 115/2018 [corpo] art. 26 n.º 4 (vigor 2026-10-28). Withdrawal after entry bars the next concurso.
Source: DL 115/2018 [corpo] art. 26 n.º 5 (vigor 2026-10-28). Withdrawal after entry or breach of the n.º 3 duty:
compensation. Source: DL 115/2018 [corpo] art. 28 n.º 6 (vigor 2026-10-28). Breach of the n.º 5 duty bars the
next procedure. -/
def oficialConsequences (withdrewAfterEntry breachedEntryDuty breachedConcursoDuty : Bool) : Consequences :=
  ⟨withdrewAfterEntry || breachedConcursoDuty, withdrewAfterEntry || breachedEntryDuty⟩

/-! ## Art. 27: oficial de registos especialista -/

/-- Source: DL 115/2018 [corpo] art. 27 n.º 1 (vigor 1900-01-01). Ten years of effective functions as oficial and a
rating not below Adequado. -/
def especialistaEligible (yearsAsOficial : Nat) (ratingAtLeastAdequado : Bool) : Bool :=
  decide (10 ≤ yearsAsOficial) && ratingAtLeastAdequado

/-- Source: DL 115/2018 [corpo] art. 27 n.º 2 (vigor 1900-01-01). Especialista posts up to 30 % of the number of
oficiais. -/
def especialistaWithinCap (especialistas oficiais : Nat) : Bool := decide (100 * especialistas ≤ 30 * oficiais)

/-- Source: DL 115/2018 [corpo] art. 27 n.º 3 (vigor 1900-01-01). Above 25 %: reasoned proposal and prior favourable
opinion of the finance, public administration and justice members. -/
def especialistaNeedsOpinion (especialistas oficiais : Nat) : Bool := decide (25 * oficiais < 100 * especialistas)

/-- Lawful staffing plan: within the cap, and with the opinion when above 25 %. -/
def especialistaPlanOk (especialistas oficiais : Nat) (proposalAndOpinion : Bool) : Bool :=
  especialistaWithinCap especialistas oficiais &&
  (!especialistaNeedsOpinion especialistas oficiais || proposalAndOpinion)

/-- Without the opinion, the plan is lawful exactly up to 25 %. -/
theorem n27_no_opinion_iff (s o : Nat) :
    especialistaPlanOk s o false = true ↔ 100 * s ≤ 25 * o := by
  simp [especialistaPlanOk, especialistaWithinCap, especialistaNeedsOpinion]; omega

/-- The opinion never lifts the 30 % cap. -/
theorem n27_cap_absolute (s o : Nat) (h : 30 * o < 100 * s) : especialistaPlanOk s o true = false := by
  simp [especialistaPlanOk, especialistaWithinCap]; omega

theorem n27_small_category_none (s o : Nat) (ho : o ≤ 3) (hs : 0 < s) (b : Bool) :
    especialistaPlanOk s o b = false := by
  simp [especialistaPlanOk, especialistaWithinCap]; omega

/-- Source: DL 115/2018 [corpo] art. 27 n.º 4 (vigor 1900-01-01). Especialista occupation duty: never less than one
year. -/
def especialistaDutyEnd (admission : Date) : Date := plusYears admission 1

/-! ## Art. 31: impediments -/

/-- Relation of a person to the registrar. -/
inductive Relation
  | self
  | spouseNotSeparated
  | cohabitantArt2020CC
  | directLine (degree : Nat)          -- kinship or affinity in the direct line
  | collateral (degree : Nat)          -- kinship or affinity in the collateral line
  | none
  deriving DecidableEq, Repr

/-- Source: DL 115/2018 [corpo] art. 31 n.º 1 a) (vigor 1900-01-01). Persons covered: the registrar, spouse not
separated, art. 2020 CC cohabitant, relatives or affines in the direct line or up to the 2nd collateral degree. -/
def coveredPerson : Relation → Bool
  | .self | .spouseNotSeparated | .cohabitantArt2020CC => true
  | .directLine _ => true
  | .collateral d => decide (d ≤ 2)
  | .none => false

/-- A party to an act. -/
inductive Party
  | person (r : Relation)
  /-- company in which the registrar, alone or with covered persons, holds a participation -/
  | company (heldByCovered : Bool) (sociedadePorAcoes : Bool)
  /-- public-utility legal person whose administration the registrar belongs to -/
  | publicUtilityAdministered
  deriving DecidableEq, Repr

/-- Source: DL 115/2018 [corpo] art. 31 n.º 1 (vigor 1900-01-01). The registrar cannot perform acts where a covered
person (a) or a company in which they hold any participation (b) intervenes as party, attorney, representative or
beneficiary. Source: DL 115/2018 [corpo] art. 31 n.º 2 (vigor 1900-01-01). Exception: sociedade por ações with
such shareholders, and public-utility legal persons in whose administration the registrar sits. -/
def impeded : Party → Bool
  | .person r => coveredPerson r
  | .company held sa => held && !sa
  | .publicUtilityAdministered => false

theorem n31_cousin_not_impeded : impeded (.person (.collateral 4)) = false := by decide
theorem n31_sibling_impeded : impeded (.person (.collateral 2)) = true := by decide
/-- Any participation in a non-SA company impedes; an SA never does. -/
theorem n31_company (held sa : Bool) : impeded (.company held sa) = (held && !sa) := rfl

/-! ## Art. 33: mobility -/

inductive Mobility | inCategory | interCareer
  deriving DecidableEq, Repr

/-- Source: DL 115/2018 [corpo] art. 33 n.º 2 (vigor 2026-10-28). Mobility in the category: at most 18 months.
Source: DL 115/2018 [corpo] art. 33 n.º 3 (vigor 2026-10-28). Intercareer mobility: at most three years. -/
def mobilityMaxMonths : Mobility → Nat
  | .inCategory => 18
  | .interCareer => 36

def mobilityOk (m : Mobility) (months : Nat) : Bool := decide (months ≤ mobilityMaxMonths m)

/-- Source: DL 115/2018 [corpo] art. 33 n.º 4 (vigor 2026-10-28). The worker may opt for the base pay of origin. -/
def mobilityBasePay (optsForOrigin : Bool) (originPay destinationPay : Cents) : Cents :=
  if optsForOrigin then originPay else destinationPay

/-! ## Art. 35: seniority lists -/

/-- Source: DL 115/2018 [corpo] art. 35 (vigor 1900-01-01). Lists of year `y` organized by 30 June of `y`, with
reference to 31 December of `y - 1`. Returns (deadline, reference date). -/
def seniorityList (y : Nat) : Date × Date := (⟨y, 6, 30⟩, ⟨y - 1, 12, 31⟩)

/-! ## Art. 40: transition of adjuntos de conservador -/

/-- Source: DL 115/2018 [corpo] art. 40 n.º 5 (vigor 1900-01-01). District pools last five years and then end
automatically (start date is a parameter: the text does not fix it). -/
def poolEnd (poolStart : Date) : Date := plusYears poolStart 5

/-- Source: DL 115/2018 [corpo] art. 40 n.º 2 (vigor 1900-01-01). A pool post ends when its occupant is placed by
concurso. Source: DL 115/2018 [corpo] art. 40 n.º 6 (vigor 1900-01-01). At the end of the pool, unplaced
conservadores are assigned to necessary posts in the district. Returns whether the occupant still holds a pool post
on `today`. -/
def holdsPoolPost (poolStart today : Date) (placedBy : Option Date) : Bool :=
  decide (today < poolEnd poolStart) &&
  match placedBy with
  | some p => decide (today < p)
  | none => true

/-- Source: DL 115/2018 [corpo] art. 40 n.º 4 (vigor 1900-01-01). In the concurso, service as adjunto counts only for
the last five years: days of the adjunto period `[a, b)` (day numbers) inside `[ref - window, ref)`. -/
def adjuntoDaysCounted (a b ref window : Nat) : Nat :=
  min b ref - max a (ref - window)

theorem n40_counted_le_window (a b ref window : Nat) : adjuntoDaysCounted a b ref window ≤ window := by
  unfold adjuntoDaysCounted; omega

/-! ## Art. 42: service time -/

/-- Source: DL 115/2018 [corpo] art. 42 n.º 1 (vigor 2026-10-28). Full service in the conservador and notário
careers counts for the conservador transition. Source: DL 115/2018 [corpo] art. 42 n.º 2 (vigor 2026-10-28).
Substitution of a conservador as adjunto counts for periods over 30 days. -/
def conservadorServiceDays (careerDays : Nat) (substitutionPeriods : List Nat) : Nat :=
  careerDays + (substitutionPeriods.filter (fun p => decide (30 < p))).foldl (· + ·) 0

/-- Source: DL 115/2018 [corpo] art. 42 n.º 3 (vigor 2026-10-28). Full service as ajudante or escriturário counts for
the oficial transition. -/
def oficialServiceDays (ajudanteDays escriturarioDays : Nat) : Nat := ajudanteDays + escriturarioDays

/-- Cliff: a 30-day substitution adds nothing, a 31-day one adds 31 days. -/
theorem n42_cliff (c : Nat) :
    conservadorServiceDays c [30] = c ∧ conservadorServiceDays c [31] = c + 31 := by
  simp [conservadorServiceDays]

/-- Two 30-day substitutions (60 days) count less than one of 31. -/
theorem n42_split_loses (c : Nat) : conservadorServiceDays c [30, 30] < conservadorServiceDays c [31] := by
  simp [conservadorServiceDays]

end Law.Acts.DL_115_2018.P007
