import Law.Common

/-!
# DL 133/2023 (carreiras especiais do SIRP), batch 007: experimental period, pay progression, promotion,
# evaluation effects, transition of extinct careers, regulation deadlines

## Articles formalized
* Art. 5 (experimental period of one year, entry at the first position, pay during the period, automatic move to the
  second position on success, the remuneratory option kept by n.º 6).
* Art. 9 (cumulative requirements for the mandatory change of pay position: positive evaluations in 3 years
  (pluricategorial) or 4 years (unicategorial) plus at least 12 points; point scale 6/4/2/0; effect from 1 January).
* Art. 10 (promotion: at least 18 years in the lower category, specific training passed, documentary contest passed).
* Art. 12 n.º 2 (extra holiday days from evaluation capped at three working days).
* Art. 23, 25, 26 (extinct careers and categories, and the transition map to the new special careers).
* Art. 29 (30-day and 180-day deadlines for regulation from entry into force; old regulation survives meanwhile).

## Modelling choices and readings
* Art. 5 n.º 6 keeps "alínea f) do n.º 1 do artigo 63.º da Lei n.º 9/2007", read in the DB: "É aplicável aos
  estagiários já vinculados ao Estado a opção remuneratória prevista na presente lei". The amount of that option is not in
  this act, so it is a parameter (`originPay`) and whether the worker is linked to the State and opts are `Bool` inputs.
* Art. 5 n.º 1: one year is counted as the same calendar day one year later (29 February -> 28 February).
* Art. 9: "avaliações de desempenho positivas" is read as any mention other than «Inadequado» (art. 11 n.º 3 lists the four
  mentions; «Inadequado» is the lowest level). The years requirement counts positive mentions obtained in the current
  position; the points requirement sums the points of all mentions in the current position (an «Inadequado» adds 0).
  Mentions are given as a list, one per year in the current position.
* Art. 12 n.º 2: the extra days themselves are fixed by the portaria of art. 11 n.º 2 (parameter); only the cap is here.
* Art. 29: "no prazo de N dias a contar da data da sua entrada em vigor" is counted in calendar days from the day after
  entry into force (`Date.addDays`). Entry into force is from art. 31 ("primeiro dia do mês seguinte ao da sua
  publicação") and the publication date 2023-12-28 shown in the DB header, giving 2024-01-01.
* Transition (art. 23, 25, 26): levels are kept as `Nat` inside a finite list of the categories that art. 23 extinguishes.

## Notes (not findings)
* Art. 5 n.º 5 moves a worker to the second position automatically after one year, without the 3/4 positive years and
  12 points that art. 9 requires for every other change (`first_move_needs_no_evaluation`). This is plainly intended.
* Art. 9: in the pluricategorial careers, three «Muito bom» give exactly 12 points; with only «Regular» mentions six years
  are needed (`only_regular_needs_six`), so the 12-point test, not the year count, usually binds. The unicategorial test is
  strictly stronger than the pluricategorial one (`uni_implies_pluri`).
* Art. 26 n.º 4 writes "técnico-adjunto de apoio" with a hyphen where n.ºs 2, 3, 5 write "técnico adjunto"; the same career
  (art. 18) is meant. Treated as one career.
* Art. 23 b) iii) extinguishes only levels 1 to 4 of técnico-adjunto de informações in the Estruturas Comuns; levels 5 and 6
  are kept as subsistent by art. 27 n.º 1 (read in the DB), so these fit together (`ec_tai_5_6_not_extinct`).
* Estagiário categories extinguished by art. 23 have no transition rule in art. 25/26; art. 28 n.º 3 (read in the DB) moves
  workers in ongoing stages "para a carreira e categoria para que transitam os atuais titulares", which covers them except
  where the holders themselves have no destination (see the finding).

## Findings
* `ti_career_has_no_transition`, `uncovered_extinct_categories`: depends on the reading. Art. 23 a)
  ii) and b) ii) extinguish the «Carreira de técnico de informações e categorias de técnico de
  informações estagiário e de técnico de informações, de nível 1, 2, 3 e 4», in SIS/SIED and in the
  Estruturas Comuns. Arts. 24 to 28, with the transitions of arts. 25 and 26, do not name it; every
  other extinct non-trainee category has a destination.
  - the career still had holders when the decree-law entered into force: they have no destination
    career;
  - the career had no holders by then, and there was nobody to move. No defect. Lei 9/2007 points
    this way: its art. 72 revoked DL 254/95, except art. 34, and its art. 61, on recruitment, names
    only the técnica superior and the técnico-profissional careers of informações (n.os 3 and 4).
    The text does not settle it.

## Left out
Art. 5 n.º 2 (terminological equivalence stage = experimental period); art. 12 n.º 1 (purpose) and the other effects of
n.º 2 (prizes, discipline: left to the portaria and the disciplinary regime).
-/

namespace Law.Acts.DL_133_2023.P007

open Law

/-! ### Art. 5: experimental period -/

/-- Source: DL 133/2023 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The experimental period lasts one year. -/
def experimentalYears : Nat := 1

/-- Source: DL 133/2023 [decreto] art. 5 n.º 1 (vigor 1900-01-01). End of the one-year period started on `start`
(same calendar day one year later; 29 February maps to 28 February). -/
def experimentalEnd (start : Date) : Date :=
  if start.m = 2 ∧ start.d = 29 then ⟨start.y + experimentalYears, 2, 28⟩
  else ⟨start.y + experimentalYears, start.m, start.d⟩

/-- Phase of a worker recruited to an SIRP special career. -/
inductive Phase where
  | experimental
  | failed
  | succeeded
  deriving DecidableEq, Repr

/-- Source: DL 133/2023 [decreto] art. 5 n.ºs 3, 4, 5 (vigor 1900-01-01). Pay position: entry and the whole experimental
period at the first position (art. 38 LTFP excluded); automatic move to the second on success; `none` after failure. -/
def payPosition : Phase → Option Nat
  | .experimental => some 1
  | .succeeded => some 2
  | .failed => none

/-- Source: DL 133/2023 [decreto] art. 5 n.ºs 4, 6 (vigor 1900-01-01). Monthly pay during the experimental period: the
first position's level, unless the worker is already linked to the State and takes the remuneratory option kept by
n.º 6 (amount `originPay`, from Lei 9/2007). -/
def experimentalPay (firstPositionPay originPay : Cents) (linkedToState opts : Bool) : Cents :=
  if linkedToState && opts then originPay else firstPositionPay

/-- Source: DL 133/2023 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Service time during the experimental period counts
in full. -/
def countedServiceDays (daysServed : Nat) : Nat := daysServed

/-- Art. 5 n.º 6 only matters for workers linked to the State: others always get the first-position pay. -/
theorem option_only_for_linked (p o : Cents) (opts : Bool) :
    experimentalPay p o false opts = p := by
  simp [experimentalPay]

/-! ### Art. 9: mandatory change of pay position -/

/-- Evaluation mentions (art. 11 n.º 3 / art. 9 n.º 3). -/
inductive Mention where
  | excelente
  | muitoBom
  | regular
  | inadequado
  deriving DecidableEq, Repr

/-- Source: DL 133/2023 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Points per mention: 6, 4, 2, 0. -/
def points : Mention → Nat
  | .excelente => 6
  | .muitoBom => 4
  | .regular => 2
  | .inadequado => 0

/-- Source: DL 133/2023 [decreto] art. 9 n.º 1 a) (vigor 1900-01-01). Reading: positive = any mention but «Inadequado». -/
def positive (m : Mention) : Bool := m != .inadequado

def totalPoints (ms : List Mention) : Nat := (ms.map points).foldr (· + ·) 0
def positiveYears (ms : List Mention) : Nat := (ms.filter positive).length

inductive CareerKind where
  | pluricategorial
  | unicategorial
  deriving DecidableEq, Repr

/-- Source: DL 133/2023 [decreto] art. 9 n.ºs 1 a), 2 a) (vigor 1900-01-01). Years of positive evaluation required. -/
def requiredPositiveYears : CareerKind → Nat
  | .pluricategorial => 3
  | .unicategorial => 4

/-- Source: DL 133/2023 [decreto] art. 9 n.ºs 1 b), 2 b) (vigor 1900-01-01). Minimum points. -/
def requiredPoints : Nat := 12

/-- Source: DL 133/2023 [decreto] art. 9 n.ºs 1, 2 (vigor 1900-01-01). Cumulative requirements for the mandatory change,
given the mentions obtained in the current pay position. -/
def mandatoryChange (k : CareerKind) (ms : List Mention) : Bool :=
  decide (positiveYears ms ≥ requiredPositiveYears k) && decide (totalPoints ms ≥ requiredPoints)

/-- Source: DL 133/2023 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Effective date of a change taking place in `year`:
1 January of that year, except when it results from promotion or entry (then the actual date `actual`). -/
def changeEffectiveDate (year : Nat) (actual : Date) (fromPromotionOrEntry : Bool) : Date :=
  if fromPromotionOrEntry then actual else ⟨year, 1, 1⟩

/-- Art. 5 n.º 5 versus art. 9: the move from the first to the second position after the experimental period needs no
evaluation at all, while art. 9 would refuse it on an empty record. -/
theorem first_move_needs_no_evaluation (k : CareerKind) :
    payPosition .succeeded = some 2 ∧ mandatoryChange k [] = false := by
  cases k <;> decide

/-- Three «Muito bom» exactly reach the pluricategorial threshold. -/
theorem three_muito_bom_suffice :
    mandatoryChange .pluricategorial [.muitoBom, .muitoBom, .muitoBom] = true := by decide

/-- Two «Excelente» give 12 points but not the three positive years. -/
theorem two_excelente_not_enough :
    mandatoryChange .pluricategorial [.excelente, .excelente] = false := by decide

/-- With only «Regular» mentions, five years are not enough and six are, in either kind of career. -/
theorem only_regular_needs_six (k : CareerKind) :
    mandatoryChange k (List.replicate 5 .regular) = false ∧
    mandatoryChange k (List.replicate 6 .regular) = true := by
  cases k <;> decide

/-- The unicategorial test is stronger: whoever meets it meets the pluricategorial one. -/
theorem uni_implies_pluri (ms : List Mention) :
    mandatoryChange .unicategorial ms = true → mandatoryChange .pluricategorial ms = true := by
  simp only [mandatoryChange, requiredPositiveYears, Bool.and_eq_true, decide_eq_true_eq]
  omega

/-- ... and strictly so. -/
theorem uni_strictly_stronger :
    mandatoryChange .pluricategorial [.excelente, .excelente, .excelente] = true ∧
    mandatoryChange .unicategorial [.excelente, .excelente, .excelente] = false := by decide

/-! ### Art. 10: promotion -/

/-- Source: DL 133/2023 [decreto] art. 10 a) (vigor 1900-01-01). Minimum years in the lower category. -/
def promotionMinYears : Nat := 18

/-- Source: DL 133/2023 [decreto] art. 10 (vigor 1900-01-01). Promotion to the higher category of the same special
career: at least 18 years in the lower category, specific training passed, and subsequent approval in a documentary
contest (all cumulative). -/
def promotionAllowed (yearsInLowerCategory : Nat) (trainingPassed contestPassed : Bool) : Bool :=
  decide (yearsInLowerCategory ≥ promotionMinYears) && trainingPassed && contestPassed

theorem promotion_needs_18_years (y : Nat) (t c : Bool) :
    promotionAllowed y t c = true → 18 ≤ y := by
  simp [promotionAllowed, promotionMinYears]
  omega

/-! ### Art. 12 n.º 2: extra holiday days -/

/-- Source: DL 133/2023 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Extra working days of holiday from the evaluation,
as set by the portaria (`portariaDays`), capped at three. -/
def extraHolidayDays (portariaDays : Nat) : Nat := min portariaDays 3

theorem extra_holiday_le_three (n : Nat) : extraHolidayDays n ≤ 3 := Nat.min_le_right _ _

/-! ### Art. 23, 25, 26: extinct careers and transition -/

inductive Service where
  | sisSied
  | estruturasComuns
  deriving DecidableEq, Repr

inductive AuxKind where
  | encarregado | telefonista | operadorReprografia | auxiliarAdministrativo | guardaNoturno | servente
  deriving DecidableEq, Repr

/-- Old categories (DL 225/85 and DL 254/95), with their level where relevant. -/
inductive OldCat where
  | tsiEstagiario
  | tsi (level : Nat)                 -- técnico superior de informações
  | tci (level : Nat)                 -- técnico coordenador de informações
  | tiEstagiario
  | ti (level : Nat)                  -- técnico de informações
  | taiEstagiario
  | tai (level : Nat)                 -- técnico-adjunto de informações
  | chefeNucleo
  | adjTecSecretariado (level : Nat)
  | tecAuxInformacoes (level : Nat)
  | motorista (level : Nat)
  | vigilante (level : Nat)
  | auxiliar (k : AuxKind)
  deriving DecidableEq, Repr

/-- New special careers / categories. -/
inductive NewCat where
  | oficialInformacoes
  | oficialSuperiorInformacoes
  | oficialAdjuntoInformacoes
  | oficialAdjuntoEspecialista
  | tsApoio (level : Nat)
  | taApoio
  | tsegApoio
  | auxApoio
  deriving DecidableEq, Repr

/-- Source: DL 133/2023 [decreto] art. 23 (vigor 1900-01-01). Every category extinguished, per service. -/
def extinctList : List (Service × OldCat) :=
  -- a) SIS and SIED
  [(.sisSied, .tsiEstagiario)] ++ ([1, 2, 3].map fun n => (.sisSied, .tsi n)) ++
  ([1, 2].map fun n => (.sisSied, .tci n)) ++
  [(.sisSied, .tiEstagiario)] ++ ([1, 2, 3, 4].map fun n => (.sisSied, .ti n)) ++
  [(.sisSied, .taiEstagiario)] ++ ([1, 2, 3, 4, 5, 6].map fun n => (.sisSied, .tai n)) ++
  -- b) Estruturas Comuns
  [(.estruturasComuns, .tsiEstagiario)] ++ ([1, 2, 3].map fun n => (.estruturasComuns, .tsi n)) ++
  ([1, 2].map fun n => (.estruturasComuns, .tci n)) ++
  [(.estruturasComuns, .tiEstagiario)] ++ ([1, 2, 3, 4].map fun n => (.estruturasComuns, .ti n)) ++
  [(.estruturasComuns, .taiEstagiario)] ++ ([1, 2, 3, 4].map fun n => (.estruturasComuns, .tai n)) ++
  [(.estruturasComuns, .chefeNucleo)] ++
  ([1, 2].map fun n => (.estruturasComuns, .adjTecSecretariado n)) ++
  ([1, 2, 3, 4].map fun n => (.estruturasComuns, .tecAuxInformacoes n)) ++
  ([1, 2].map fun n => (.estruturasComuns, .motorista n)) ++
  ([1, 2].map fun n => (.estruturasComuns, .vigilante n)) ++
  ([AuxKind.encarregado, .telefonista, .operadorReprografia, .auxiliarAdministrativo, .guardaNoturno, .servente].map
    fun k => (.estruturasComuns, .auxiliar k))

/-- Source: DL 133/2023 [decreto] art. 25 (vigor 1900-01-01). Transition of SIS/SIED workers. -/
def transitionSisSied : OldCat → Option NewCat
  | .tsi n => if 1 ≤ n ∧ n ≤ 3 then some .oficialInformacoes else none
  | .tci n => if 1 ≤ n ∧ n ≤ 2 then some .oficialSuperiorInformacoes else none
  | .tai n => if 1 ≤ n ∧ n ≤ 3 then some .oficialAdjuntoInformacoes
              else if 4 ≤ n ∧ n ≤ 6 then some .oficialAdjuntoEspecialista else none
  | _ => none

/-- Source: DL 133/2023 [decreto] art. 26 (vigor 1900-01-01). Transition of Estruturas Comuns workers. -/
def transitionEC : OldCat → Option NewCat
  | .tsi n => if 1 ≤ n ∧ n ≤ 3 then some (.tsApoio 1) else none
  | .tci n => if 1 ≤ n ∧ n ≤ 2 then some (.tsApoio 2) else none
  | .tai n => if 1 ≤ n ∧ n ≤ 4 then some .taApoio else none
  | .chefeNucleo => some .taApoio
  | .adjTecSecretariado n => if 1 ≤ n ∧ n ≤ 2 then some .taApoio else none
  | .tecAuxInformacoes n => if 1 ≤ n ∧ n ≤ 4 then some .taApoio else none
  | .motorista n => if 1 ≤ n ∧ n ≤ 2 then some .tsegApoio else none
  | .vigilante n => if 1 ≤ n ∧ n ≤ 2 then some .tsegApoio else none
  | .auxiliar _ => some .auxApoio
  | _ => none

def transition : Service → OldCat → Option NewCat
  | .sisSied => transitionSisSied
  | .estruturasComuns => transitionEC

/-- Source: DL 133/2023 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Categories kept as subsistent in the Estruturas
Comuns that relate to the art. 23 list (técnico-adjunto de informações, levels 5 and 6). -/
def subsistentEC : List OldCat := [.tai 5, .tai 6]

/-- Extinct categories without any transition rule in art. 25 / 26. -/
theorem uncovered_extinct_categories :
    extinctList.filter (fun p => transition p.1 p.2 == none) =
      [(.sisSied, .tsiEstagiario), (.sisSied, .tiEstagiario), (.sisSied, .ti 1), (.sisSied, .ti 2),
       (.sisSied, .ti 3), (.sisSied, .ti 4), (.sisSied, .taiEstagiario),
       (.estruturasComuns, .tsiEstagiario), (.estruturasComuns, .tiEstagiario), (.estruturasComuns, .ti 1),
       (.estruturasComuns, .ti 2), (.estruturasComuns, .ti 3), (.estruturasComuns, .ti 4),
       (.estruturasComuns, .taiEstagiario)] := by decide

/-- Finding that depends on the reading: if the técnico de informações career still had holders at
entry into force, it is extinguished in both services and they have no destination. No defect if it
had none. -/
theorem ti_career_has_no_transition (s : Service) (n : Nat) (h : 1 ≤ n ∧ n ≤ 4) :
    (s, OldCat.ti n) ∈ extinctList ∧ transition s (.ti n) = none := by
  obtain ⟨h1, h4⟩ := h
  have : n = 1 ∨ n = 2 ∨ n = 3 ∨ n = 4 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> cases s <;> decide

/-- Art. 23 b) iii) and art. 27 n.º 1 fit: EC técnico-adjunto levels 5 and 6 are subsistent, not extinct. -/
theorem ec_tai_5_6_not_extinct :
    ∀ c ∈ subsistentEC, (Service.estruturasComuns, c) ∉ extinctList := by decide

/-! ### Art. 29: regulation deadlines -/

/-- Source: DL 133/2023 [decreto] art. 31 (vigor 1900-01-01). Entry into force: first day of the month after
publication. -/
def entryIntoForceOf (pub : Date) : Date :=
  if pub.m = 12 then ⟨pub.y + 1, 1, 1⟩ else ⟨pub.y, pub.m + 1, 1⟩

/-- Publication date of DL 133/2023 (Diário da República n.º 249/2023, Série I de 2023-12-28, DB header). -/
def publication : Date := ⟨2023, 12, 28⟩

def entryIntoForce : Date := entryIntoForceOf publication

/-- Source: DL 133/2023 [decreto] art. 29 n.ºs 1, 2 (vigor 1900-01-01). Deadline for approving regulation: 180 days for
the portaria of art. 11 n.º 2, 30 days for any other regulation, counted from entry into force. -/
def regulationDeadline (isArt11Portaria : Bool) : Date :=
  entryIntoForce.addDays (if isArt11Portaria then 180 else 30)

/-- Source: DL 133/2023 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Whether the regulation currently applicable keeps
applying: only until the new act is approved, and only where it does not contradict the decree-law. -/
def oldRegulationApplies (newApproved contradictsDecree : Bool) : Bool :=
  !newApproved && !contradictsDecree

theorem deadlines :
    entryIntoForce = ⟨2024, 1, 1⟩ ∧ regulationDeadline false = ⟨2024, 1, 31⟩ ∧
    regulationDeadline true = ⟨2024, 6, 29⟩ := by decide +kernel

end Law.Acts.DL_133_2023.P007
