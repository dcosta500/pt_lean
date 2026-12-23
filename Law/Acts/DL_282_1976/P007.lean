import Law.Common

/-!
# DL 282/1976 (Quadro do Pessoal Militarizado da Marinha, QPMM), batch 007: entry and promotion, supplements, retirement

## Validity
DL 248/1995 [decreto] art. 8 revoked, from 1996-03-01 (art. 9), «as disposições do Decreto-Lei n.º
282/76 […] que contemplam os grupos 1 (Polícia Marítima) e 3 (cabos-de-mar)». For arts. 9 and 11
this module formalizes the text before the revocation. The pay rules of those two groups, art. 19
here, were kept until the new pay system of the Polícia Marítima (art. 7). Art. 25 is formalized
in the wording of DL 219/2005, in force since 2006-01-01 (n.º 1 b) since 2007-01-01), which is
later than the revocation and no longer reached those two groups. Arts. 10, 12, 13 and 14, on the
other groups, are not in that revocation.

## Articles formalized
* Art. 9 (group 1, Polícia Marítima), art. 10 (group 2, Polícia dos Estabelecimentos de Marinha): entry category,
  mode of each promotion, eligibility for the concursos, 4-year diuturnity step.
* Art. 11 (group 3, cabos-de-mar), art. 12 (group 4, troço do mar), art. 13 (group 5, práticos da costa do Algarve),
  art. 14 (group 6, faroleiros): same.
* Art. 19 n.ºs 2, 3 (suplemento de condição de militarizado: 100 % or 83 % of the suplemento de condição militar,
  the latter rounded up to the hundred escudos).
* Art. 25 (retirement: 65 years, 60 years on request, incapacity; 15 % bonus on effective service time).

## Modelling choices and readings
* The full list of categories is in the "quadro anexo" (art. 3), not in the DB. Only the categories the articles name
  are modelled; every other category is `other`, promoted by "antiguidade e escolha" (the "restantes promoções").
  Which candidate wins such a promotion depends on proportions fixed by despacho of the CEMA, so it is not decided here.
* Service time is counted in whole years of "serviço efectivo" in the current category (`yearsInCat`).
  "Após quatro anos" and "pelo menos 2 anos" are both read as `≥`.
* Art. 10 n.º 3 says only "após quatro anos de serviço efectivo", without "naquela categoria" (which arts. 9, 11, 12, 14
  have). `g2DiuturnityLiteral` counts all effective service; `policeEligible` uses time in the category, as in the
  parallel articles. `g2_diuturnity_readings_differ` gives the cases. Treated as a drafting slip (note, not finding).
* Art. 12: the three classes of group 4 (art. 2 n.º 4: manobra, máquinas, electricidade) are modelled as one ladder of
  levels: ajudante → L3 (sota-patrão de costa de 2.ª / maquinista de 3.ª / electricista de 3.ª) → L2 (sota-patrão de
  costa de 1.ª / maquinista de 2.ª / electricista de 2.ª) → L1 → top (cabo da ponte / maquinista-chefe /
  electricista-chefe). L1 is read as the "categorias imediatamente superiores" of n.º 4 and as the patrão de costa /
  maquinista de 1.ª / electricista de 1.ª of n.º 5; the annex that would confirm this is not in the DB.
* Art. 14 n.º 6: "em caso de necessidade", "terço superior" and "condições de promoção à categoria imediata" are inputs.
* Art. 19 n.º 3: 83 % of the suplemento de condição militar (a parameter, in escudos), rounded "para a centena de
  escudos imediatamente superior". Reading A (`roundUpHundred`): the least multiple of 100 not below the value.
  Reading B (`nextHundredStrict`): the next multiple of 100 strictly above (a value already on a hundred goes up 100).
  They differ exactly when 83 % of the amount is a whole number of hundreds (`rounding_readings_differ_iff`).
  The amounts are in escudos (obsolete currency); the formula is kept in the statute's unit.
* Art. 25: the minimum service time is in the Estatuto da Aposentação, so it is a parameter. The incapacity verdict of
  the junta médica, homologated by the CEMA, is a `Bool` input. The 15 % bonus is computed on days of effective service
  with the fractional day dropped (`pensionServiceDays`); the text does not say how to round.

## Notes (not findings)
* Arts. 9 n.º 4 and 10 n.º 5 open the subinspector concurso to subchefes "que a esta última categoria tenham ascendido
  por concurso", but under the same articles promotion to subchefe is never by concurso (it is among the "restantes
  promoções", by antiguidade e escolha): `subchefe_never_by_concurso`, `new_subchefe_not_eligible_subinspector`.
  The clause can only serve subchefes promoted by concurso under an earlier regime, so it is a transitional relic.
  Such a legacy subchefe can reach subinspector with no minimum time, while reaching chefe needs 2 years as subchefe
  (`legacy_subchefe_bypasses_chefe_time`).
* Inspector is open to chefes directly (`chefe_may_skip_subinspector`), and faroleiro-chefe to faroleiros de 1.ª classe
  "em caso de necessidade" (`farol1_may_skip_subchefe`): both are express in the text.
* Art. 19 n.º 3 with very small amounts: the rounding can make 83 % exceed 100 % (`reduced_exceeds_full_tiny`); for any
  amount of at least 600 escudos it does not (`reduced_le_full`). Harmless for real amounts.
* Art. 11 n.º 1 limits entry into group 3 to those in the situation of art. 8 n.º 2 (concursos held under the QPCMM);
  art. 8 n.º 3 (read from the DB) sends new common concursos for groups 1 and 3 to agente de 3.ª classe, consistent with
  the planned extinction of group 3 (art. 2 n.º 7).
* Art. 19 shows vigor 1900-01-01 in the DB although n.º 2 cites DL 190/88: a DB date artefact.
* Art. 25: the article is silent on staff reaching 65 without the minimum service time; that is left to the Estatuto da
  Aposentação and is not modelled.

## Findings
None.

## Left out
Art. 16 (professional instruction: triaged). Art. 19 n.º 1 (list of allowances), n.ºs 4 to 8 (allowances in the same
terms as for the military of the Armada: references only), n.ºs 9, 10 (the supplement counts for pension remuneration
and for holiday and Christmas subsidies: incidence rules with nothing to compute here).
-/

namespace Law.Acts.DL_282_1976.P007

/-! ### Common vocabulary -/

/-- How a promotion is made. -/
inductive Mode
  | diuturnidade        -- automatic, after a period of effective service
  | concurso            -- competition among the eligible
  | antiguidadeEscolha  -- seniority and selection, proportions fixed by despacho of the CEMA
  deriving DecidableEq, Repr

/-- A candidate for promotion: current category, whole years of effective service in it, total years of effective
service, and whether the current category was reached by concurso. -/
structure Candidate (C : Type) where
  cat : C
  yearsInCat : Nat
  yearsService : Nat
  byConcurso : Bool

/-! ### Groups 1 and 2 (arts. 9 and 10) -/

inductive PoliceGroup | g1 | g2
  deriving DecidableEq, Repr

/-- Categories of groups 1 and 2 named in arts. 9 and 10. `entry3` is agente / guarda de 3.ª classe, `second`
agente / guarda de 2.ª classe, `auxiliar` guarda auxiliar (group 2 only), `other` any category in the annex not named. -/
inductive PoliceCat | auxiliar | entry3 | second | subchefe | chefe | subinspector | inspector | other
  deriving DecidableEq, Repr

/-- Source: DL 282/1976 [corpo] art. 9 n.º 1 (vigor 1985-10-01). Entry into group 1 is as agente de 3.ª classe.
Source: DL 282/1976 [corpo] art. 10 n.º 1 (vigor 1985-10-01). Entry into group 2 is as guarda auxiliar. -/
def policeEntry : PoliceGroup → PoliceCat
  | .g1 => .entry3
  | .g2 => .auxiliar

/-- Source: DL 282/1976 [corpo] art. 9 n.ºs 2 a 6 (vigor 1985-10-01). Mode of promotion to each category of group 1.
Source: DL 282/1976 [corpo] art. 10 n.ºs 2 a 7 (vigor 1985-10-01). Same for group 2.
`none`: not a promotion target (entry category, or a category the group does not have). -/
def policeMode : PoliceGroup → PoliceCat → Option Mode
  | .g1, .auxiliar => none
  | .g1, .entry3 => none
  | .g2, .auxiliar => none
  | .g2, .entry3 => some .concurso
  | _, .second => some .diuturnidade
  | _, .chefe => some .concurso
  | _, .subinspector => some .concurso
  | _, .inspector => some .concurso
  | _, .subchefe => some .antiguidadeEscolha
  | _, .other => some .antiguidadeEscolha

/-- Source: DL 282/1976 [corpo] art. 9 n.ºs 2 a 6 (vigor 1985-10-01). Who may be promoted to `target` in group 1.
Source: DL 282/1976 [corpo] art. 10 n.ºs 2 a 7 (vigor 1985-10-01). Same for group 2.
For diuturnity steps eligibility means promotion; for concursos it means admission to the concurso; for
antiguidade e escolha the outcome depends on the despacho (`selected`). -/
def policeEligible (g : PoliceGroup) (target : PoliceCat) (c : Candidate PoliceCat) (selected : Bool) : Bool :=
  match g, target with
  | .g2, .entry3 => c.cat == .auxiliar
  | _, .second => c.cat == .entry3 && c.yearsInCat ≥ 4
  | _, .chefe => c.cat == .subchefe && c.yearsInCat ≥ 2
  | _, .subinspector => c.cat == .chefe || (c.cat == .subchefe && c.byConcurso)
  | _, .inspector => c.cat == .chefe || c.cat == .subinspector
  | g, t => (policeMode g t).isSome && selected

/-- Source: DL 282/1976 [corpo] art. 10 n.º 3 (vigor 1985-10-01). Literal reading: four years of effective service,
not necessarily in the category of guarda de 3.ª classe. -/
def g2DiuturnityLiteral (c : Candidate PoliceCat) : Bool :=
  c.cat == .entry3 && c.yearsService ≥ 4

theorem g2_diuturnity_readings_differ (c : Candidate PoliceCat) :
    policeEligible .g2 .second c false ≠ g2DiuturnityLiteral c ↔
      c.cat = .entry3 ∧ (c.yearsInCat ≥ 4) ≠ (c.yearsService ≥ 4) := by
  cases c with
  | mk cat y s b =>
    cases cat <;> simp [policeEligible, g2DiuturnityLiteral] <;> rfl

/-- Promotion to subchefe is never by concurso, in either group. -/
theorem subchefe_never_by_concurso (g : PoliceGroup) : policeMode g .subchefe ≠ some .concurso := by
  cases g <;> decide

/-- A subchefe promoted under these articles (so not by concurso) is never admitted to the subinspector concurso. -/
theorem new_subchefe_not_eligible_subinspector (g : PoliceGroup) (c : Candidate PoliceCat) (s : Bool)
    (h : c.cat = .subchefe) (hb : c.byConcurso = (policeMode g .subchefe == some .concurso)) :
    policeEligible g .subinspector c s = false := by
  cases g <;> cases c <;> simp_all [policeEligible, policeMode]

/-- A subchefe who reached that category by concurso (earlier regime) may enter the subinspector concurso with no
minimum time, while the chefe concurso requires 2 years as subchefe. -/
theorem legacy_subchefe_bypasses_chefe_time (g : PoliceGroup) (s : Bool) :
    let c : Candidate PoliceCat := ⟨.subchefe, 0, 0, true⟩
    policeEligible g .subinspector c s = true ∧ policeEligible g .chefe c s = false := by
  cases s <;> cases g <;> decide

/-- A chefe may compete for inspector without having been subinspector. -/
theorem chefe_may_skip_subinspector (g : PoliceGroup) (c : Candidate PoliceCat) (s : Bool) (h : c.cat = .chefe) :
    policeEligible g .inspector c s = true := by
  cases g <;> cases c <;> simp_all [policeEligible]

/-! ### Group 3, cabos-de-mar (art. 11) -/

inductive CaboCat | cm3 | cm2 | subchefe | chefe | other
  deriving DecidableEq, Repr

/-- Source: DL 282/1976 [corpo] art. 11 n.º 1 (vigor 1985-10-01). Entry into group 3 only for those in the situation
of art. 8 n.º 2 (`inArt8n2`), and only as cabo-de-mar de 3.ª classe. -/
def caboEntry (inArt8n2 : Bool) : Option CaboCat :=
  if inArt8n2 then some .cm3 else none

/-- Source: DL 282/1976 [corpo] art. 11 n.ºs 2 a 4 (vigor 1985-10-01). Mode of promotion in group 3. -/
def caboMode : CaboCat → Option Mode
  | .cm3 => none
  | .cm2 => some .diuturnidade
  | .chefe => some .concurso
  | .subchefe => some .antiguidadeEscolha
  | .other => some .antiguidadeEscolha

/-- Source: DL 282/1976 [corpo] art. 11 n.ºs 2 a 4 (vigor 1985-10-01). Eligibility for promotion in group 3. -/
def caboEligible (target : CaboCat) (c : Candidate CaboCat) (selected : Bool) : Bool :=
  match target with
  | .cm2 => c.cat == .cm3 && c.yearsInCat ≥ 4
  | .chefe => c.cat == .subchefe && c.yearsInCat ≥ 2
  | t => (caboMode t).isSome && selected

/-! ### Group 4, troço do mar (art. 12) -/

/-- The three classes of group 4 (art. 2 n.º 4). -/
inductive Track | manobra | maquinas | electricidade
  deriving DecidableEq, Repr

/-- Levels of each class: ajudante, L3, L2, L1, top (see the header for the names in each class). -/
inductive Level | ajudante | l3 | l2 | l1 | top
  deriving DecidableEq, Repr

structure TrocoCat where
  track : Track
  level : Level
  deriving DecidableEq, Repr

/-- Source: DL 282/1976 [corpo] art. 12 n.º 1 (vigor 1985-10-01). Entry is as ajudante (de manobra, de maquinista or
de electricista). -/
def trocoEntry (t : Track) : TrocoCat := ⟨t, .ajudante⟩

/-- Source: DL 282/1976 [corpo] art. 12 n.ºs 2 a 5 (vigor 1985-10-01). Mode of promotion to each level. -/
def trocoMode : Level → Option Mode
  | .ajudante => none
  | .l3 => some .concurso
  | .l2 => some .diuturnidade
  | .l1 => some .antiguidadeEscolha
  | .top => some .concurso

/-- Source: DL 282/1976 [corpo] art. 12 n.ºs 2 a 5 (vigor 1985-10-01). Eligibility for promotion within one class:
L3 by concurso among ajudantes, L2 after 4 years in L3, L1 by antiguidade e escolha from L2, top by concurso among
L1 with at least 2 years. -/
def trocoEligible (target : TrocoCat) (c : Candidate TrocoCat) (selected : Bool) : Bool :=
  c.cat.track == target.track &&
  match target.level with
  | .ajudante => false
  | .l3 => c.cat.level == .ajudante
  | .l2 => c.cat.level == .l3 && c.yearsInCat ≥ 4
  | .l1 => c.cat.level == .l2 && selected
  | .top => c.cat.level == .l1 && c.yearsInCat ≥ 2

/-- No promotion crosses classes in group 4. -/
theorem troco_no_cross_track (target : TrocoCat) (c : Candidate TrocoCat) (s : Bool)
    (h : c.cat.track ≠ target.track) : trocoEligible target c s = false := by
  simp [trocoEligible, h]

/-! ### Group 5, práticos da costa do Algarve (art. 13) -/

inductive PraticoCat | p2 | p1 | mor
  deriving DecidableEq, Repr

/-- Source: DL 282/1976 [corpo] art. 13 n.ºs 1 a 3 (vigor 1985-10-01). Entry as prático de 2.ª classe (`none`);
promotion to prático de 1.ª by antiguidade e escolha; to prático-mor by concurso. -/
def praticoMode : PraticoCat → Option Mode
  | .p2 => none
  | .p1 => some .antiguidadeEscolha
  | .mor => some .concurso

/-- Source: DL 282/1976 [corpo] art. 13 n.ºs 2, 3 (vigor 1985-10-01). Eligibility for promotion in group 5. -/
def praticoEligible (target : PraticoCat) (c : Candidate PraticoCat) (selected : Bool) : Bool :=
  match target with
  | .p2 => false
  | .p1 => c.cat == .p2 && selected
  | .mor => c.cat == .p1 && c.yearsInCat ≥ 2

/-! ### Group 6, faroleiros (art. 14) -/

inductive FarolCat | auxiliar | f3 | f2 | f1 | subchefe | chefe
  deriving DecidableEq, Repr

/-- Source: DL 282/1976 [corpo] art. 14 n.ºs 1 a 6 (vigor 1985-10-01). Entry as faroleiro auxiliar (`none`), then
concurso, diuturnity, antiguidade e escolha, concurso, concurso. -/
def farolMode : FarolCat → Option Mode
  | .auxiliar => none
  | .f3 => some .concurso
  | .f2 => some .diuturnidade
  | .f1 => some .antiguidadeEscolha
  | .subchefe => some .concurso
  | .chefe => some .concurso

/-- Inputs of art. 14 n.º 6 for the fallback admission of faroleiros de 1.ª classe. -/
structure ChefeFallback where
  necessity : Bool          -- "em caso de necessidade"
  upperThird : Bool         -- in the "terço superior"
  promotable : Bool         -- "tenham condições de promoção à categoria imediata"

/-- Source: DL 282/1976 [corpo] art. 14 n.ºs 2 a 6 (vigor 1985-10-01). Eligibility for promotion in group 6. -/
def farolEligible (target : FarolCat) (c : Candidate FarolCat) (selected : Bool) (fb : ChefeFallback) : Bool :=
  match target with
  | .auxiliar => false
  | .f3 => c.cat == .auxiliar
  | .f2 => c.cat == .f3 && c.yearsInCat ≥ 4
  | .f1 => c.cat == .f2 && selected
  | .subchefe => c.cat == .f1 && c.yearsInCat ≥ 2
  | .chefe => c.cat == .subchefe || (c.cat == .f1 && fb.necessity && fb.upperThird && fb.promotable)

/-- In case of necessity a faroleiro de 1.ª classe may compete for faroleiro-chefe without being subchefe; without
necessity, never. -/
theorem farol1_may_skip_subchefe (c : Candidate FarolCat) (s : Bool) (fb : ChefeFallback) (h : c.cat = .f1) :
    farolEligible .chefe c s fb = (fb.necessity && fb.upperThird && fb.promotable) := by
  cases c; simp_all [farolEligible]

/-! ### The 4-year diuturnity step is the same in every group that has one -/

theorem diuturnity_four_years :
    (∀ g y, policeEligible g .second ⟨.entry3, y, 0, false⟩ false = decide (y ≥ 4)) ∧
    (∀ y, caboEligible .cm2 ⟨.cm3, y, 0, false⟩ false = decide (y ≥ 4)) ∧
    (∀ t y, trocoEligible ⟨t, .l2⟩ ⟨⟨t, .l3⟩, y, 0, false⟩ false = decide (y ≥ 4)) ∧
    (∀ y fb, farolEligible .f2 ⟨.f3, y, 0, false⟩ false fb = decide (y ≥ 4)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro g y; cases g <;> simp [policeEligible]
  · intro y; simp [caboEligible]
  · intro t y; cases t <;> simp [trocoEligible]
  · intro y fb; simp [farolEligible]

/-! ### Art. 19: suplemento de condição de militarizado -/

inductive Group | g1 | g2 | g3 | g4 | g5 | g6
  deriving DecidableEq, Repr

/-- Least multiple of 100 not below `x / 100` (exact value `x` in hundredths of an escudo). -/
def roundUpHundred (x : Nat) : Nat := (x + 9999) / 10000 * 100

/-- Next multiple of 100 strictly above `x / 100` (exact value `x` in hundredths of an escudo). -/
def nextHundredStrict (x : Nat) : Nat := (x / 10000 + 1) * 100

/-- Source: DL 282/1976 [corpo] art. 19 n.º 2 (vigor 1900-01-01). Groups 1 to 4: 100 % of the suplemento de condição
militar `scm` (escudos).
Source: DL 282/1976 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Groups 5 and 6: 83 % of `scm`, rounded up to the
hundred escudos (reading A, `roundUpHundred`). -/
def supplement (scm : Nat) : Group → Nat
  | .g5 | .g6 => roundUpHundred (scm * 83)
  | _ => scm

/-- Source: DL 282/1976 [corpo] art. 19 n.º 3 (vigor 1900-01-01). Reading B of the rounding: strictly next hundred. -/
def supplementB (scm : Nat) : Group → Nat
  | .g5 | .g6 => nextHundredStrict (scm * 83)
  | _ => scm

theorem rounding_readings_differ_iff (scm : Nat) :
    supplement scm .g5 ≠ supplementB scm .g5 ↔ scm * 83 % 10000 = 0 := by
  simp only [supplement, supplementB, roundUpHundred, nextHundredStrict]
  omega

/-- For any amount of at least 600 escudos the reduced supplement does not exceed the full one. -/
theorem reduced_le_full (scm : Nat) (h : 600 ≤ scm) (g : Group) : supplement scm g ≤ scm := by
  cases g <;> simp only [supplement, roundUpHundred] <;> omega

/-- With a tiny amount the rounding makes 83 % larger than 100 %. -/
theorem reduced_exceeds_full_tiny : supplement 50 .g6 > supplement 50 .g1 := by decide

/-! ### Art. 25: retirement -/

/-- Inputs of art. 25 n.º 1. -/
structure RetirementCase where
  age : Nat
  yearsService : Nat
  requested : Bool
  incapacityHomologated : Bool   -- junta médica da Marinha, homologated by the CEMA

/-- Source: DL 282/1976 [corpo] art. 25 n.º 1 (vigor 2006-01-01). Transition to retirement, given the minimum service
time `minService` of the Estatuto da Aposentação: at 65; at 60 on request; or on incapacity for all service. -/
def transitsToRetirement (minService : Nat) (r : RetirementCase) : Bool :=
  r.yearsService ≥ minService &&
    (r.age ≥ 65 || (r.age ≥ 60 && r.requested) || r.incapacityHomologated)

/-- Source: DL 282/1976 [corpo] art. 25 n.º 2 (vigor 2006-01-01). Service time for the pension: effective service
(days) plus 15 %, fractional day dropped. -/
def pensionServiceDays (effectiveDays : Nat) : Nat := effectiveDays + effectiveDays * 15 / 100

/-- Between 60 and 64, without incapacity, retirement happens only on request. -/
theorem retirement_60_64_needs_request (m : Nat) (r : RetirementCase) (h1 : r.age < 65)
    (h2 : r.incapacityHomologated = false) (h3 : r.requested = false) : transitsToRetirement m r = false := by
  cases r; simp_all [transitsToRetirement]

/-- The bonus never lowers the count and adds at most 15 %. -/
theorem pension_days_bounds (d : Nat) : d ≤ pensionServiceDays d ∧ 100 * pensionServiceDays d ≤ 115 * d := by
  simp only [pensionServiceDays]; omega

end Law.Acts.DL_282_1976.P007
