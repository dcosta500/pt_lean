import Law.Common
import Law.Penal.Frames

/-!
# Lei 31/2004 (crimes against international humanitarian law): entry into force, definitions, crimes, incapacities

## Articles formalized
* [decreto] art. 5 (entry into force: 30 days after publication; annex art. 3 on 14 September 2004).
* [anexo] art. 2 (definitions: international / non-international armed conflict, protected persons, children).
  The lists of c), d), e) (Geneva Conventions, Protocols I and II and their approving acts) only name instruments;
  they enter as the `Bool` input "protected under the Geneva Conventions / Protocol I" of f) i).
* [anexo] arts. 8, 9, 10, 11, 12, 13, 14, 15, 16, 16-A, 17, 18: the elements of each crime (context, victim, act,
  intent) and its prison frame.
* [anexo] art. 19: discretionary electoral / jury incapacity of 2 to 10 years.

## Modelling choices and readings
* Prison durations use the conventions of `Law.Penal.Frames` (days, 1 month = 30 days, 1 year = 360 days), so the
  frames can be compared with CP art. 41 and art. 23, which apply through annex art. 4 ("Aos crimes previstos nesta lei
  são aplicáveis subsidiariamente as disposições do Código Penal").
* Every judgment of the text ("generalizado ou sistemático", "excessivos", "sem necessidade militar",
  "violação manifesta", "concreta gravidade do facto", "perfídia", who is a mercenary under international law) is a
  `Bool` input. "Nomeadamente" / "designadamente" / "sem prejuízo de outros" lists are encoded as sufficient, with an
  open `other…` input for the general clause.
* Decreto art. 5 n.º 1: "30 dias após a sua publicação" is read as entry on the 30th day after the publication date
  (2004-07-22, from the DRE header), i.e. 2004-08-21; the counting rules of other acts are not applied.
* Art. 2 a) / b): the two definitions are not exclusive. A war of self-determination (a) iii)) fought inside one
  State's territory against its government also meets b) (`conflict_types_overlap`). The overlap matters only for
  art. 10 n.º 2 (international conflicts only), which then applies; every other crime covers both types.
* Art. 2 f) ii): in a non-international conflict a civilian not "em poder do inimigo" is not a protected person, so
  art. 10 n.º 1 does not reach a killing of such a civilian; art. 11 a) (attacking civilians) does, with the same
  10–25-year frame (`nonint_civilian_covered_by_art11`). Art. 10 n.º 1 says "pessoa protegida pelo direito
  internacional humanitário"; it is read as the defined "pessoas protegidas" of art. 2 f).
* Art. 2 g): children are persons under 18 completed years.
* Art. 14 n.º 2 "as condutas descritas no número anterior" either includes the result of n.º 1 ("causando deste modo a
  morte ou ferimentos graves", reading `withResult`) or only the misuse (reading `misuseOnly`). Under the second
  reading a misuse without perfídia and without result is punished (1–5 years) while the same misuse *with* perfídia and
  without result falls outside both numbers (`art14_readings`). The first reading (the natural one) has no such
  inversion: in both cases the result is required. Not reported as a finding; perfidious killing, wounding or capture
  is in any case art. 11 j) (10–25 years).
* Art. 18 n.º 1 "recrutar ou intentar recrutar" puts the attempt at the full 1–5-year frame, so the attenuated attempt
  of CP art. 23 n.º 2 has no room there.

## Theorems
* `frames_within_art41`: every frame respects CP art. 41 (min ≥ 1 month, max ≤ 25 years, min ≤ max);
  `over20_iff_25`: a frame exceeds the 20-year rule exactly when it reaches 25 years (genocide, crimes against humanity,
  war crimes of arts. 10, 11, 12, 14 n.º 1, aggression), i.e. these are "casos previstos na lei" of art. 41 n.º 2.
* `attempt_punishable_all`: through annex art. 4 and CP art. 23 n.º 1 the attempt of every crime of the act is
  punishable (every maximum is ≥ 5 years), including the attempt of incitement (8 n.º 2, 17) and of the agreement
  to commit genocide (8 n.º 3).
* `art8_graded`: genocide > public incitement > agreement, in both limits.
* `art14_perfidy_cliff`: with perfídia the minimum (10 years) is twice the maximum without it (5 years).
* `art5_annex3_later`: annex art. 3 enters into force 24 days after the rest of the law.

## Findings
None.

## Left out
Art. 2 c), d), e) (lists of instruments, see above). Art. 12 n.º 2 d)–h): the convention named in each alínea is only
recorded as the input "in violation of the applicable convention". Art. 19: the five elections are enumerated; the
effects of the incapacity on each electoral law are not modelled.
-/

namespace Law.Acts.Lei_31_2004.P007

open Law.Penal.Frames (month year prisonMin prisonMaxRegra prisonMaxAbs attemptPunishable)

/-! ## Entry into force (decreto art. 5) -/

/-- Publication date of Lei 31/2004 (DR n.º 171/2004, Série I-A de 2004-07-22, DRE header). -/
def publication : Date := ⟨2004, 7, 22⟩

/-- Source: Lei 31/2004 [decreto] art. 5 n.º 1 (vigor 1900-01-01). The law enters into force 30 days after publication. -/
def entryGeneral : Date := publication.addDays 30

/-- Source: Lei 31/2004 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Annex art. 3 enters into force on 14 September 2004. -/
def entryAnnexArt3 : Date := ⟨2004, 9, 14⟩

/-- Source: Lei 31/2004 [decreto] art. 5 (vigor 1900-01-01). Date of entry into force of an annex article. -/
def entryOfAnnexArticle (art : Nat) : Date := if art = 3 then entryAnnexArt3 else entryGeneral

theorem entryGeneral_eq : entryGeneral = ⟨2004, 8, 21⟩ := by decide +kernel

theorem art5_annex3_later :
    entryGeneral < entryAnnexArt3 ∧ entryAnnexArt3.toDays - entryGeneral.toDays = 24 := by decide +kernel

/-! ## Definitions (anexo art. 2) -/

/-- Facts describing a situation of armed violence. -/
structure Conflict where
  /-- a) i) between States, with or without declaration of war -/
  betweenStates : Bool
  /-- a) ii) total or partial occupation of a State's territory -/
  occupation : Bool
  /-- a) iii) peoples fighting colonial domination, foreign occupation or segregation regimes (self-determination) -/
  selfDetermination : Bool
  /-- b) unfolds in the territory of one State -/
  inOneStateTerritory : Bool
  /-- b) prolonged character -/
  prolonged : Bool
  /-- b) government authorities against organised armed groups -/
  govVsArmedGroups : Bool
  /-- b) organised armed groups among themselves -/
  armedGroupsAmongThemselves : Bool
  /-- b) only internal disturbances and tensions (sporadic or isolated violence and similar) -/
  internalDisturbanceOnly : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 2 a) (vigor 1900-01-01). International armed conflict. -/
def Conflict.international (c : Conflict) : Bool :=
  c.betweenStates || c.occupation || c.selfDetermination

/-- Source: Lei 31/2004 [anexo] art. 2 b) (vigor 1900-01-01). Non-international armed conflict. -/
def Conflict.nonInternational (c : Conflict) : Bool :=
  c.inOneStateTerritory && c.prolonged && (c.govVsArmedGroups || c.armedGroupsAmongThemselves)
    && !c.internalDisturbanceOnly

/-- Either kind of armed conflict: the context required by arts. 10 n.º 1, 11 to 16. -/
def Conflict.armed (c : Conflict) : Bool := c.international || c.nonInternational

/-- The definitions of art. 2 a) and b) can both hold for the same conflict. -/
theorem conflict_types_overlap : ∃ c : Conflict, c.international ∧ c.nonInternational :=
  ⟨⟨false, false, true, true, true, true, false, false⟩, by decide⟩

/-- Facts about a person, for art. 2 f). -/
structure Person where
  /-- f) i) protected for the purposes of the 1949 Geneva Conventions and Protocol I (general clause) -/
  protectedGCP1 : Bool
  woundedSickOrShipwrecked : Bool
  prisonerOfWar : Bool
  medicalOrReligious : Bool
  civilian : Bool
  /-- f) ii) takes no active part in the hostilities -/
  noActivePart : Bool
  /-- f) ii) in the power of the enemy -/
  inEnemyPower : Bool
  /-- f) iii) enemy combatant who laid down arms or has no other means of defence -/
  horsDeCombat : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 2 f) (vigor 1900-01-01). Protected person, by kind of conflict
(i) international, ii) non-international, iii) both). -/
def Person.protected (p : Person) (international : Bool) : Bool :=
  p.horsDeCombat ||
  (if international then
    p.protectedGCP1 || p.woundedSickOrShipwrecked || p.prisonerOfWar || p.medicalOrReligious || p.civilian
  else
    p.woundedSickOrShipwrecked || (p.noActivePart && p.inEnemyPower))

/-- Source: Lei 31/2004 [anexo] art. 2 g) (vigor 1900-01-01). A child is a human being under 18 years of age. -/
def isChild (ageYears : Nat) : Bool := ageYears < 18

/-! ## Prison frames -/

/-- A prison frame in days (Frames convention). -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

def yrs (n : Nat) : Nat := n * year

/-- The offences of chapter II. -/
inductive Offence
  | genocide | genocideIncitement | genocideAgreement
  | humanity
  | warPersons | warPersonsIntl
  | warMethods | warMeans | warEmblemTargets
  | emblemMisusePerfidy | emblemMisuseNoPerfidy
  | warProperty | warOtherRights
  | aggression
  | warIncitement | mercenaries
  deriving DecidableEq, Repr

open Offence in
/-- Source: Lei 31/2004 [anexo] art. 8 n.ºs 1–3 (vigor 1900-01-01). Genocide 12–25, incitement 2–8, agreement 1–5 years.
Source: Lei 31/2004 [anexo] art. 9 (vigor 1900-01-01). Crimes against humanity 12–25 years.
Source: Lei 31/2004 [anexo] art. 10 n.ºs 1–2 (vigor 1900-01-01). War crimes against persons 10–25 years.
Source: Lei 31/2004 [anexo] art. 11 (vigor 1900-01-01). Prohibited methods of warfare 10–25 years.
Source: Lei 31/2004 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Prohibited means of warfare 10–25 years.
Source: Lei 31/2004 [anexo] art. 13 (vigor 1900-01-01). Attacks on missions and emblem-marked objects 10–20 years.
Source: Lei 31/2004 [anexo] art. 14 n.ºs 1–2 (vigor 1900-01-01). Misuse of emblems: with perfídia 10–25, without 1–5.
Source: Lei 31/2004 [anexo] art. 15 (vigor 1900-01-01). War crimes against property 5–15 years.
Source: Lei 31/2004 [anexo] art. 16 (vigor 1900-01-01). War crimes against other rights 5–15 years.
Source: Lei 31/2004 [anexo] art. 16-A n.º 1 (vigor 2019-02-08). Aggression 10–25 years.
Source: Lei 31/2004 [anexo] art. 17 (vigor 1900-01-01). Incitement to war 1–5 years.
Source: Lei 31/2004 [anexo] art. 18 n.º 1 (vigor 1900-01-01). Recruiting mercenaries 1–5 years. -/
def frame : Offence → Frame
  | genocide => ⟨yrs 12, yrs 25⟩
  | genocideIncitement => ⟨yrs 2, yrs 8⟩
  | genocideAgreement => ⟨yrs 1, yrs 5⟩
  | humanity => ⟨yrs 12, yrs 25⟩
  | warPersons => ⟨yrs 10, yrs 25⟩
  | warPersonsIntl => ⟨yrs 10, yrs 25⟩
  | warMethods => ⟨yrs 10, yrs 25⟩
  | warMeans => ⟨yrs 10, yrs 25⟩
  | warEmblemTargets => ⟨yrs 10, yrs 20⟩
  | emblemMisusePerfidy => ⟨yrs 10, yrs 25⟩
  | emblemMisuseNoPerfidy => ⟨yrs 1, yrs 5⟩
  | warProperty => ⟨yrs 5, yrs 15⟩
  | warOtherRights => ⟨yrs 5, yrs 15⟩
  | aggression => ⟨yrs 10, yrs 25⟩
  | warIncitement => ⟨yrs 1, yrs 5⟩
  | mercenaries => ⟨yrs 1, yrs 5⟩

/-! ## Genocide (art. 8) -/

inductive GroupKind | national | ethnic | racial | religious | other
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Groups protected: national, ethnic, racial, religious. -/
def GroupKind.protected : GroupKind → Bool
  | .other => false
  | _ => true

/-- Source: Lei 31/2004 [anexo] art. 8 n.º 1 a)–e) (vigor 1900-01-01). -/
inductive GenocideAct
  | killing | seriousBodilyHarm | destructiveConditions | transferChildren | preventBirths
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 8 n.ºs 1–3 (vigor 1900-01-01). Which offence of art. 8 a conduct falls under:
n.º 1 needs the intent to destroy, in whole or in part, a protected group as such, and an act a)–e); n.º 2 public and
direct incitement to genocide; n.º 3 an agreement to commit genocide. -/
def art8 (group : GroupKind) (intentToDestroy : Bool) (act : Option GenocideAct)
    (publicDirectIncitement agreement : Bool) : Option Offence :=
  if intentToDestroy && group.protected && act.isSome then some .genocide
  else if publicDirectIncitement then some .genocideIncitement
  else if agreement then some .genocideAgreement
  else none

/-! ## Crimes against humanity (art. 9) -/

/-- Source: Lei 31/2004 [anexo] art. 9 a)–l) (vigor 1900-01-01). `sexualViolence` covers g) i)–vi). -/
inductive HumanityAct
  | killing | extermination | enslavement | deportation | imprisonment | torture | sexualViolence
  | persecution | enforcedDisappearance | apartheid | otherInhumane
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 9 (vigor 1900-01-01). An act a)–l) within a widespread or systematic attack against
any civilian population. -/
def art9 (widespreadOrSystematicAttackOnCivilians : Bool) (act : Option HumanityAct) : Option Offence :=
  if widespreadOrSystematicAttackOnCivilians && act.isSome then some .humanity else none

/-! ## War crimes (arts. 10–16) -/

/-- Source: Lei 31/2004 [anexo] art. 10 n.º 1 a)–l) (vigor 1900-01-01). -/
inductive WarActPersons
  | killing | torture | mutilationExperiments | greatSuffering | killingHorsDeCombat | hostages
  | sexualViolenceGraveBreach | recruitChildren | deportationOrDetention | executionWithoutTrial | outragesDignity
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 10 n.º 1 (vigor 1900-01-01). In an armed conflict of either kind, an act a)–l)
against a protected person. For h), see `recruitmentIsCrime`. -/
def art10n1 (c : Conflict) (victim : Person) (act : Option WarActPersons) : Option Offence :=
  if c.armed && victim.protected c.international && act.isSome then some .warPersons else none

/-- Source: Lei 31/2004 [anexo] art. 10 n.º 1 h) with art. 2 g) (vigor 1900-01-01). Recruiting, enlisting or using a
person of `ageYears` in hostilities is the crime of h) iff the person is a child. -/
def recruitmentIsCrime (c : Conflict) (ageYears : Nat) : Bool := c.armed && isChild ageYears

/-- Source: Lei 31/2004 [anexo] art. 10 n.º 2 (vigor 1900-01-01). International conflicts only: a) transfer of
population by the occupying power; b) compelling a prisoner of war or protected person to serve the enemy power;
c) delaying repatriation of prisoners after hostilities ceased, without justifying reason. -/
def art10n2 (c : Conflict) (transferPopulation compelService : Bool)
    (delayRepatriation afterCessation justified : Bool) : Option Offence :=
  if c.international && (transferPopulation || compelService || (delayRepatriation && afterCessation && !justified))
  then some .warPersonsIntl else none

/-- Source: Lei 31/2004 [anexo] art. 11 a)–j) (vigor 1900-01-01). Conditions written into an alínea
(knowledge and excess in d), excess in i)) are folded into the input that the alínea is met. -/
def art11 (c : Conflict) (alineaMet : Bool) : Option Offence :=
  if c.armed && alineaMet then some .warMethods else none

/-- Source: Lei 31/2004 [anexo] art. 12 n.º 2 a)–h) (vigor 1900-01-01). -/
inductive ListedWeapon
  | poison | gases | expandingBullets | antipersonnelMines | chemical | nonDetectableFragments | incendiary | blindingLaser
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Alíneas d)–h) require a violation of the named
convention or protocol. -/
def ListedWeapon.needsConventionViolation : ListedWeapon → Bool
  | .poison | .gases | .expandingBullets => false
  | _ => true

/-- Source: Lei 31/2004 [anexo] art. 12 n.ºs 1–2 (vigor 1900-01-01). In an armed conflict, using weapons or methods
that by nature cause superfluous injury or unnecessary suffering or have indiscriminate effects, in violation of the
law of armed conflict (n.º 1), which "designadamente" includes the listed weapons (n.º 2). -/
def art12 (c : Conflict) (generalClause : Bool) (listed : Option ListedWeapon) (conventionViolated : Bool) :
    Option Offence :=
  let listedHit := match listed with
    | some w => !w.needsConventionViolation || conventionViolated
    | none => false
  if c.armed && (generalClause || listedHit) then some .warMeans else none

/-- Source: Lei 31/2004 [anexo] art. 13 a)–b) (vigor 1900-01-01). Attack on a peace-keeping or humanitarian mission
entitled to civilian protection, or on objects or personnel duly marked with the Geneva emblems. -/
def art13 (c : Conflict) (missionAttack missionEntitledCivilianProtection : Bool)
    (emblemAttack dulyMarked : Bool) : Option Offence :=
  if c.armed && ((missionAttack && missionEntitledCivilianProtection) || (emblemAttack && dulyMarked))
  then some .warEmblemTargets else none

/-- The two readings of art. 14 n.º 2 "as condutas descritas no número anterior". -/
inductive Art14Reading | withResult | misuseOnly
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 14 n.ºs 1–2 (vigor 1900-01-01). Misuse of a flag of truce, the national flag,
enemy or UN insignia or uniform, or Geneva emblems: with perfídia and causing death or serious injury, 10–25 years;
without perfídia, 1–5 years. -/
def art14 (r : Art14Reading) (c : Conflict) (misuse perfidy deathOrSeriousInjury : Bool) : Option Offence :=
  if !(c.armed && misuse) then none
  else if perfidy then (if deathOrSeriousInjury then some .emblemMisusePerfidy else none)
  else match r with
    | .withResult => if deathOrSeriousInjury then some .emblemMisuseNoPerfidy else none
    | .misuseOnly => some .emblemMisuseNoPerfidy

/-- Source: Lei 31/2004 [anexo] art. 15 a)–c) (vigor 1900-01-01). a) large-scale or high-value appropriation or
destruction without military necessity or unlawfully and arbitrarily; b) attacks on cultural, religious, educational,
medical buildings that are not military objectives; c) pillage. -/
def art15 (c : Conflict) (largeScaleOrHighValue unnecessaryOrArbitrary : Bool)
    (protectedBuilding militaryObjective : Bool) (pillage : Bool) : Option Offence :=
  if c.armed && ((largeScaleOrHighValue && unnecessaryOrArbitrary) || (protectedBuilding && !militaryObjective) || pillage)
  then some .warProperty else none

/-- Source: Lei 31/2004 [anexo] art. 16 (vigor 1900-01-01). Declaring abolished, suspended or inadmissible in court
the rights and actions of nationals of the enemy party. -/
def art16 (c : Conflict) (abolishesEnemyNationalsRights : Bool) : Option Offence :=
  if c.armed && abolishesEnemyNationalsRights then some .warOtherRights else none

/-! ## Aggression (art. 16-A) -/

/-- Source: Lei 31/2004 [anexo] art. 16-A n.º 3 a)–g) (vigor 2019-02-08). -/
inductive AggressionAct
  | invasionOccupationAnnexation | bombardment | blockade | attackOnForces | forcesBeyondAgreement
  | territoryForThirdState | armedBands
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 16-A n.ºs 1–3 (vigor 2019-02-08). A person in a position to effectively control
or direct the political or military action of a State plans, prepares, initiates or executes an act of aggression
(n.º 3 list, with or without declaration of war, or any other use of armed force under n.º 2) which by character,
gravity and scale is a manifest violation of the UN Charter. No armed conflict context is required. -/
def art16A (leader : Bool) (participates : Bool) (listed : Option AggressionAct) (otherUseOfForceN2 : Bool)
    (manifestViolation : Bool) : Option Offence :=
  if leader && participates && (listed.isSome || otherUseOfForceN2) && manifestViolation then some .aggression
  else none

/-! ## Related offences (arts. 17–18) -/

/-- Source: Lei 31/2004 [anexo] art. 17 (vigor 1900-01-01). Public and repeated incitement to hatred against a people
with intent to start a war. -/
def art17 (publicly repeatedly intentToStartWar : Bool) : Option Offence :=
  if publicly && repeatedly && intentToStartWar then some .warIncitement else none

/-- Source: Lei 31/2004 [anexo] art. 18 n.ºs 1–2 (vigor 1900-01-01). Recruiting or attempting to recruit a mercenary
(as defined by international law) for a foreign State's military service or for an armed organisation seeking to
overthrow another State's government or attack its independence, integrity or institutions. -/
def art18 (recruitsOrAttempts mercenaryUnderIntlLaw forForeignState forSubversiveOrganisation : Bool) :
    Option Offence :=
  if recruitsOrAttempts && mercenaryUnderIntlLaw && (forForeignState || forSubversiveOrganisation)
  then some .mercenaries else none

/-! ## Incapacities (art. 19) -/

/-- Source: Lei 31/2004 [anexo] art. 19 (vigor 2007-09-15). Rights the court may suspend. -/
inductive IncapacityScope
  | votePresident | voteAR | voteEP | voteRegionalAssemblies | voteLocal | standForElection | juror
  deriving DecidableEq, Repr

/-- Source: Lei 31/2004 [anexo] art. 19 (vigor 2007-09-15). The court may impose the incapacity only on a person
convicted of a crime of this law, where the concrete gravity of the fact and its bearing on civic fitness justify it,
for 2 to 10 years. -/
def incapacityAllowed (convictedUnderThisLaw gravityJustifies : Bool) (years : Nat) : Bool :=
  convictedUnderThisLaw && gravityJustifies && 2 ≤ years && years ≤ 10

/-- Source: Lei 31/2004 [anexo] art. 4 (vigor 1900-01-01). The Código Penal applies subsidiarily to the crimes of this
law (so CP arts. 23 and 41 apply to the frames above). -/
def cpSubsidiary : Bool := true

/-! ## Theorems -/

/-- Every frame respects CP art. 41 n.ºs 1–3. -/
theorem frames_within_art41 (o : Offence) :
    prisonMin ≤ (frame o).lo ∧ (frame o).lo ≤ (frame o).hi ∧ (frame o).hi ≤ prisonMaxAbs := by
  cases o <;> decide

/-- A frame exceeds the 20-year rule of art. 41 n.º 1 exactly when it reaches the 25-year limit of n.º 2. -/
theorem over20_iff_25 (o : Offence) : prisonMaxRegra < (frame o).hi ↔ (frame o).hi = prisonMaxAbs := by
  cases o <;> decide

/-- The offences using the 25-year limit. -/
theorem over20_list (o : Offence) :
    prisonMaxRegra < (frame o).hi ↔
      o ∈ [.genocide, .humanity, .warPersons, .warPersonsIntl, .warMethods, .warMeans, .emblemMisusePerfidy,
        .aggression] := by
  cases o <;> decide

/-- Through annex art. 4, CP art. 23 n.º 1 makes the attempt of every offence of the act punishable. -/
theorem attempt_punishable_all (o : Offence) : cpSubsidiary = true ∧ attemptPunishable (frame o).hi := by
  unfold attemptPunishable; cases o <;> decide

/-- Art. 8: genocide, incitement and agreement are strictly graded in both limits. -/
theorem art8_graded :
    (frame .genocideAgreement).lo < (frame .genocideIncitement).lo ∧
    (frame .genocideIncitement).lo < (frame .genocide).lo ∧
    (frame .genocideAgreement).hi < (frame .genocideIncitement).hi ∧
    (frame .genocideIncitement).hi < (frame .genocide).hi := by decide

/-- Art. 14: the minimum with perfídia is twice the maximum without it. -/
theorem art14_perfidy_cliff :
    (frame .emblemMisusePerfidy).lo = 2 * (frame .emblemMisuseNoPerfidy).hi := by decide

/-- Art. 14 n.º 2: under `misuseOnly` a misuse without result is punished without perfídia but not with it; under
`withResult` neither is (so the readings differ exactly on misuse without result and without perfídia). -/
theorem art14_readings (c : Conflict) (h : c.armed = true) :
    art14 .misuseOnly c true false false = some .emblemMisuseNoPerfidy ∧
    art14 .misuseOnly c true true false = none ∧
    art14 .withResult c true false false = none ∧
    (∀ p d, art14 .withResult c true p d ≠ art14 .misuseOnly c true p d ↔ p = false ∧ d = false) := by
  refine ⟨by simp [art14, h], by simp [art14, h], by simp [art14, h], ?_⟩
  intro p d; cases p <;> cases d <;> simp [art14, h]

/-- Art. 2 f) ii): in a non-international conflict a civilian taking no part in hostilities but not in the power of
the enemy is not a protected person, so art. 10 n.º 1 does not apply; an attack on that civilian is art. 11 a), with
the same frame. -/
theorem nonint_civilian_covered_by_art11 (c : Conflict) (hi : c.international = false) (hn : c.nonInternational = true)
    (p : Person) (_hc : p.civilian = true) (hp : p.inEnemyPower = false) (hw : p.woundedSickOrShipwrecked = false)
    (hh : p.horsDeCombat = false) (act : WarActPersons) :
    art10n1 c p (some act) = none ∧ art11 c true = some .warMethods ∧ frame .warMethods = frame .warPersons := by
  refine ⟨?_, ?_, by decide⟩
  · simp [art10n1, Person.protected, hi, hp, hw, hh]
  · simp [art11, Conflict.armed, hn]

/-- Art. 10 n.º 1 h) with art. 2 g): recruiting a 17-year-old is a crime, an 18-year-old is not. -/
theorem recruitment_age_cutoff (c : Conflict) (h : c.armed = true) :
    recruitmentIsCrime c 17 = true ∧ recruitmentIsCrime c 18 = false := by
  simp [recruitmentIsCrime, isChild, h]

end Law.Acts.Lei_31_2004.P007
