import Law.Common

/-!
# DL 121/2011 (Lei Orgânica do MNE), batch 007: senior posts of the central services, designation and competence

## Articles formalized
* Art. 8 n.ºs 5, 6 (Secretaria-Geral: who heads each integrated service, grades of the posts).
* Art. 9 n.º 4 (DGPE: director-geral and three subdirectores-gerais, grades).
* Art. 10 n.º 3 (IGDC: inspector-geral, 1.º grau).
* Art. 11 n.º 5 (DGAE: director-geral and two subdirectores-gerais, grades).
* Art. 12 n.º 4 (DGACCP: director-geral and one subdirector-geral, grades).
* Art. 20 (eligibility of diplomats for each kind of senior/intermediate post; general-law recruitment; tenure).
* Art. 21 (which authority, and by which act, appoints, promotes, places or accredits).
* Art. 27 (60-day deadline for the organic diplomas; transitional application of the former rules).

## Modelling choices and readings
* Diplomatic categories are ordered as art. 20 itself presupposes ("não inferior a"): secretário de embaixada <
  conselheiro de embaixada < ministro plenipotenciário < embaixador. Lower categories are not named in art. 20 and are
  not modelled (no post here is open to them).
* Art. 20 n.º 3 "a título excepcional" is a judgment fact (`exceptional : Bool`).
* Art. 20 n.º 5 "de categoria não inferior a secretário de embaixada com, pelo menos, cinco anos na categoria" can be read
  with the five years attaching only to secretários (`eligibleInt2A`, the reading used in `eligible`) or to every
  category (`eligibleInt2B`). Under B a conselheiro with fewer than five years in the category may head a 1.º grau
  intermediate unit (n.º 4) but not a 2.º grau one (`readingB_breaks_monotonicity`); under A eligibility is monotone
  down the whole ladder (`eligibility_monotone`). The readings differ exactly for conselheiros and above with under
  five years (`int2_readings_differ_iff`). Noted as a drafting ambiguity, not a finding: reading A is the natural one and
  mirrors n.º 4, where the years plainly attach only to the secretário.
* Art. 20 n.º 6: general-law recruitment of non-diplomats is possible only if the service's own legislation "expressamente o
  preveja" (input); its requirements are in the general law and are a parameter (`generalLawOk`).
* Art. 21 n.º 4 b) covers intermediate posts only "cujos cargos sejam providos por funcionários diplomáticos"; for others
  the article names no authority (`none`). Placement of diplomats below conselheiro is likewise not regulated here.
  n.º 4 c) is "sem prejuízo do disposto no n.º 1": placement as head of mission goes to the PR decree.
* Art. 27: the act's entry-into-force date is not in the DB text of this batch, so it is a parameter; days are calendar
  days from the day after (`Date.addDays`). n.º 2 keeps the former rules until the new diplomas enter into force,
  whether or not the 60 days were met (`former_rules_survive_missed_deadline`): the deadline has no sanction. This is a
  spent transitional rule (2011/2012); it is encoded but has no present-day effect.

## Notes (not findings)
* Art. 8 n.º 5 e): the Centro de Competências de Apoio à Política Externa is headed by the secretário-geral himself, so it
  has no post of its own to designate (`ccape_head_is_sg`).
* Art. 20 n.º 1 (secretário-geral: embaixador only) is stricter than n.º 2 for other 1.º grau posts (embaixador or ministro
  plenipotenciário), although art. 8 n.º 6 makes the SG a 1.º grau post; n.º 1 is the special rule (`sg_rule_stricter`).
* Art. 8 n.ºs 4 c) / 5 c), art. 9 n.º 3 a) are revoked in the DB text.

## Findings
None.

## Left out
Missions and attributions (arts. 8 to 12 n.ºs 1 to 3, art. 11 n.º 4): organisational, no decidable condition. Art. 20 n.º 7
change of placement "nos termos previstos no Estatuto da Carreira Diplomática" (outside this act).
-/

namespace Law.Acts.DL_121_2011.P007

open Law

/-! ### Diplomatic categories and posts -/

/-- Diplomatic categories named in art. 20, in the order its "não inferior a" presupposes. -/
inductive Category
  | secretario | conselheiro | ministroPlen | embaixador
  deriving DecidableEq, Repr

def Category.rank : Category → Nat
  | .secretario => 0 | .conselheiro => 1 | .ministroPlen => 2 | .embaixador => 3

/-- Kinds of post distinguished by art. 20. -/
inductive PostKind
  | secretaryGeneral | superior1 | superior2 | intermediate1 | intermediate2
  deriving DecidableEq, Repr

/-- Senior posts of the central services created by arts. 8 to 12. -/
inductive Post
  | secretarioGeral | secretarioGeralAdjunto
  | chefeProtocolo | subchefeProtocolo
  | diretorDGA | diretorAdjuntoDGA
  | diretorInstitutoDiplomatico
  | dirGeralDGPE | subdirGeralDGPE
  | inspectorGeralIGDC
  | dirGeralDGAE | subdirGeralDGAE
  | dirGeralDGACCP | subdirGeralDGACCP
  deriving DecidableEq, Repr

/-- Source: DL 121/2011 [decreto] art. 8 n.º 5 (vigor 2025-04-12). Grade of direcção superior of each SG post (n.º 5 a), b), d) and n.º 6). -/
def sgGrade : Post → Option Nat
  | .secretarioGeral => some 1 | .secretarioGeralAdjunto => some 2
  | .chefeProtocolo => some 1 | .subchefeProtocolo => some 2
  | .diretorDGA => some 1 | .diretorAdjuntoDGA => some 2
  | .diretorInstitutoDiplomatico => some 2
  | _ => none

/-- Source: DL 121/2011 [decreto] art. 9 n.º 4 (vigor 2018-01-26). DGPE: director-geral 1.º grau, subdirectores-gerais 2.º grau. -/
def dgpeGrade : Post → Option Nat
  | .dirGeralDGPE => some 1 | .subdirGeralDGPE => some 2 | _ => none

/-- Source: DL 121/2011 [decreto] art. 10 n.º 3 (vigor 1900-01-01). IGDC: inspector-geral, 1.º grau. -/
def igdcGrade : Post → Option Nat
  | .inspectorGeralIGDC => some 1 | _ => none

/-- Source: DL 121/2011 [decreto] art. 11 n.º 5 (vigor 2025-04-12). DGAE: director-geral 1.º grau, subdirectores-gerais 2.º grau. -/
def dgaeGrade : Post → Option Nat
  | .dirGeralDGAE => some 1 | .subdirGeralDGAE => some 2 | _ => none

/-- Source: DL 121/2011 [decreto] art. 12 n.º 4 (vigor 1900-01-01). DGACCP: director-geral 1.º grau, subdirector-geral 2.º grau. -/
def dgaccpGrade : Post → Option Nat
  | .dirGeralDGACCP => some 1 | .subdirGeralDGACCP => some 2 | _ => none

/-- Grade of every post, combining arts. 8 to 12. -/
def Post.grade (p : Post) : Nat :=
  ((((sgGrade p).orElse fun _ => dgpeGrade p).orElse fun _ => igdcGrade p).orElse fun _ => dgaeGrade p).orElse
    (fun _ => dgaccpGrade p) |>.getD 0

/-- Source: DL 121/2011 [decreto] art. 9 n.º 4 (vigor 2018-01-26). Number of holders: three subdirectores-gerais in the DGPE. -/
def holdersDGPE : Post → Nat
  | .subdirGeralDGPE => 3 | .dirGeralDGPE => 1 | _ => 0

/-- Source: DL 121/2011 [decreto] art. 11 n.º 5 (vigor 2025-04-12). Number of holders: two subdirectores-gerais in the DGAE. -/
def holdersDGAE : Post → Nat
  | .subdirGeralDGAE => 2 | .dirGeralDGAE => 1 | _ => 0

/-- Number of holders of each post (one unless arts. 9 n.º 4 / 11 n.º 5 say otherwise). -/
def Post.holders (p : Post) : Nat :=
  if holdersDGPE p ≠ 0 then holdersDGPE p else if holdersDGAE p ≠ 0 then holdersDGAE p else 1

/-- Units of the SG under art. 8 n.º 4 (revoked c) omitted). -/
inductive SGUnit | protocolo | dga | institutoDiplomatico | ccape
  deriving DecidableEq, Repr

/-- Source: DL 121/2011 [decreto] art. 8 n.º 5 (vigor 2025-04-12). Who heads each unit of the SG; the CCAPE is headed by the secretário-geral (e)). -/
def unitHead : SGUnit → Post
  | .protocolo => .chefeProtocolo
  | .dga => .diretorDGA
  | .institutoDiplomatico => .diretorInstitutoDiplomatico
  | .ccape => .secretarioGeral

/-- The art. 20 kind of each post: the SG is special (n.º 1), others by grade. -/
def Post.kind (p : Post) : PostKind :=
  if p = .secretarioGeral then .secretaryGeneral
  else if p.grade = 1 then .superior1 else .superior2

/-! ### Art. 20: eligibility -/

structure Candidate where
  isDiplomat : Bool
  cat : Category
  /-- Whole years in the current category. -/
  yearsInCat : Nat
  deriving Repr

/-- Source: DL 121/2011 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Reading A: the five years attach only to secretários de embaixada. -/
def eligibleInt2A (c : Candidate) : Bool :=
  c.cat.rank ≥ 1 || (c.cat = .secretario && c.yearsInCat ≥ 5)

/-- Source: DL 121/2011 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Reading B: five years in the category for every category. -/
def eligibleInt2B (c : Candidate) : Bool :=
  c.yearsInCat ≥ 5

/-- Source: DL 121/2011 [decreto] art. 20 n.ºs 1 to 5 (vigor 1900-01-01). Eligibility of a diplomat for each kind of post
(n.º 5 under reading A); `exceptional` is the "a título excepcional" judgment of n.º 3. -/
def eligibleDiplomat (exceptional : Bool) : PostKind → Candidate → Bool
  | .secretaryGeneral, c => c.cat = .embaixador
  | .superior1, c => c.cat = .embaixador || c.cat = .ministroPlen
  | .superior2, c => c.cat.rank ≥ 2 || (exceptional && c.cat = .conselheiro && c.yearsInCat ≥ 3)
  | .intermediate1, c => c.cat.rank ≥ 1 || (c.cat = .secretario && c.yearsInCat ≥ 9)
  | .intermediate2, c => eligibleInt2A c

/-- Source: DL 121/2011 [decreto] art. 20 n.º 6 (vigor 1900-01-01). Who may be designated: diplomats under n.ºs 1-5; others
only under the general law and only if the service's legislation expressly provides for it. -/
def eligible (exceptional generalLawProvided generalLawOk : Bool) (k : PostKind) (c : Candidate) : Bool :=
  (c.isDiplomat && eligibleDiplomat exceptional k c) || (generalLawProvided && generalLawOk)

inductive Tenure | indefiniteCommission | generalLaw
  deriving DecidableEq, Repr

/-- Source: DL 121/2011 [decreto] art. 20 n.º 7 (vigor 1900-01-01). A diplomat holds the post in comissão de serviço por tempo indeterminado. -/
def tenure (c : Candidate) : Tenure :=
  if c.isDiplomat then .indefiniteCommission else .generalLaw

/-! ### Art. 21: competence -/

inductive Authority
  | prDecree        -- decreto do Presidente da República
  | govDecree       -- decreto do Governo
  | pmAndMNE        -- despacho do Primeiro-Ministro e do MNE
  | mne             -- despacho do MNE
  deriving DecidableEq, Repr

inductive Subject
  | headOfMission                         -- n.º 1: embaixadores, chefes de missão, enviados extraordinários
  | promotionToEmbaixador                 -- n.º 2
  | superiorPost (grade : Nat)            -- n.ºs 3, 4 a)
  | intermediatePost (byDiplomat : Bool)  -- n.º 4 b)
  | placement (cat : Category) (asHeadOfMission : Bool)  -- n.º 4 c)
  | consul                                -- n.º 4 d) (cônsules-gerais, cônsules, honorários)
  | viceConsulOrChanceler                 -- n.º 4 e)
  | lettersPatent                         -- n.º 4 f)
  | credentials                           -- n.º 4 g)

/-- Source: DL 121/2011 [decreto] art. 21 (vigor 1900-01-01). Authority for each act; `none` where the article names none. -/
def authority : Subject → Option Authority
  | .headOfMission => some .prDecree
  | .promotionToEmbaixador => some .govDecree
  | .superiorPost 1 => some .pmAndMNE
  | .superiorPost 2 => some .mne
  | .superiorPost _ => none
  | .intermediatePost true => some .mne
  | .intermediatePost false => none
  | .placement _ true => some .prDecree
  | .placement c false => if c.rank ≥ 1 then some .mne else none
  | .consul => some .mne
  | .viceConsulOrChanceler => some .mne
  | .lettersPatent => some .mne
  | .credentials => some .mne

/-! ### Art. 27 -/

/-- Source: DL 121/2011 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Last day to approve the organic diplomas: 60 days after entry into force. -/
def organicDeadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 60

/-- Source: DL 121/2011 [decreto] art. 27 n.º 2 (vigor 1900-01-01). On day `t` a service is still governed by its former rules iff its new organic diploma is not yet in force. -/
def formerRulesApply (newDiplomaInForce : Option Date) (t : Date) : Bool :=
  match newDiplomaInForce with
  | none => true
  | some d => decide (t < d)

/-! ### Theorems -/

/-- Every post of arts. 8 to 12 is a direcção superior post of 1.º or 2.º grau. -/
theorem every_post_graded : ∀ p : Post, p.grade = 1 ∨ p.grade = 2 := by
  intro p; cases p <;> decide

/-- Every post of arts. 8 to 12 has a designating authority under art. 21 (n.º 3 or n.º 4 a)); the SG's is the joint despacho. -/
theorem every_post_has_authority :
    ∀ p : Post, (authority (.superiorPost p.grade)).isSome = true := by
  intro p; cases p <;> decide

theorem sg_by_pm_and_mne : authority (.superiorPost Post.secretarioGeral.grade) = some .pmAndMNE := by decide

theorem ccape_head_is_sg : unitHead .ccape = .secretarioGeral ∧ Post.secretarioGeral.kind = .secretaryGeneral := by
  decide

/-- Art. 20 n.º 1 is strictly narrower than n.º 2: a ministro plenipotenciário may hold any other 1.º grau post, not the SG. -/
theorem sg_rule_stricter :
    (∀ e c, eligibleDiplomat e .secretaryGeneral c = true → eligibleDiplomat e .superior1 c = true) ∧
    ∃ c, eligibleDiplomat false .superior1 c = true ∧ eligibleDiplomat false .secretaryGeneral c = false := by
  refine ⟨?_, ⟨⟨true, .ministroPlen, 0⟩, by decide, by decide⟩⟩
  intro e c h; cases c with | mk d cat y => cases cat <;> simp_all [eligibleDiplomat]

/-- Under reading A, eligibility is monotone down the ladder SG → 1.º → 2.º → intermediate 1.º → intermediate 2.º. -/
theorem eligibility_monotone (e : Bool) (c : Candidate) :
    (eligibleDiplomat e .secretaryGeneral c = true → eligibleDiplomat e .superior1 c = true) ∧
    (eligibleDiplomat e .superior1 c = true → eligibleDiplomat e .superior2 c = true) ∧
    (eligibleDiplomat e .superior2 c = true → eligibleDiplomat e .intermediate1 c = true) ∧
    (eligibleDiplomat e .intermediate1 c = true → eligibleDiplomat e .intermediate2 c = true) := by
  cases c with
  | mk d cat y =>
    cases cat <;> cases e <;>
      simp [eligibleDiplomat, eligibleInt2A, Category.rank] <;> omega

/-- Under reading B of n.º 5, a conselheiro just promoted can head a 1.º grau intermediate unit but not a 2.º grau one. -/
theorem readingB_breaks_monotonicity :
    ∃ c : Candidate, eligibleDiplomat false .intermediate1 c = true ∧ eligibleInt2B c = false :=
  ⟨⟨true, .conselheiro, 0⟩, by decide, by decide⟩

/-- The two readings of n.º 5 differ exactly for categories above secretário with under five years in the category. -/
theorem int2_readings_differ_iff (c : Candidate) :
    eligibleInt2A c ≠ eligibleInt2B c ↔ (c.cat.rank ≥ 1 ∧ c.yearsInCat < 5) := by
  cases c with
  | mk d cat y =>
    cases cat <;> simp [eligibleInt2A, eligibleInt2B, Category.rank] <;> omega

/-- A conselheiro reaches a 2.º grau post only through the exceptional route, and only with at least three years. -/
theorem conselheiro_superior2_iff (y : Nat) (e : Bool) :
    eligibleDiplomat e .superior2 ⟨true, .conselheiro, y⟩ = true ↔ (e = true ∧ y ≥ 3) := by
  cases e <;> simp [eligibleDiplomat, Category.rank]

/-- Art. 21 n.º 4 c) yields to n.º 1: placing an embaixador as head of mission is by PR decree, otherwise by MNE despacho. -/
theorem placement_head_of_mission :
    authority (.placement .embaixador true) = some .prDecree ∧
    authority (.placement .embaixador false) = some .mne := by decide

/-- Art. 27: missing the 60-day deadline does not end the former rules; they apply until the new diploma is in force. -/
theorem former_rules_survive_missed_deadline (eif t : Date) (_h : organicDeadline eif < t) :
    formerRulesApply none t = true ∧ ∀ d, t < d → formerRulesApply (some d) t = true := by
  refine ⟨rfl, fun d hd => ?_⟩
  simp [formerRulesApply, hd]

end Law.Acts.DL_121_2011.P007
