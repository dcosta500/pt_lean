import Law.Common
import Law.Prazos.Auxiliares

/-!
# Decreto-Lei n.º 81/2013 (novo regime do exercício da atividade pecuária, NREAP) — batch 013

## Articles formalized (context `decreto`)
1, 2, 3, 5, 9, 14, 20, 21, 22, 23, 24, 25, 27, 29, 30, 32, 35, 36, 38.
Nothing triaged.

## Modelling choices and readings
* The act has no rule for counting its periods. The periods of the licensing procedure (arts. 14,
  20 to 25, 27 and 32) are therefore counted in working days (CPA art. 87 c)), with
  `Law.Prazos.fimDiasUteis`, and a suspension (art. 20 n.º 6) adds the working days it lasts.
  Other reading: consecutive days (CC art. 279), with an end on a Sunday or holiday passed to the
  next working day; those ends are never later.
* Advance notices (arts. 21 n.º 2, 30 n.ºs 3–4) and the week of art. 21 n.º 3 b) are in
  consecutive days and do not move.
* The communication of the start (arts. 35 n.º 4, 36 n.º 3) is a duty of the holder, with the farm
  already authorised: consecutive days, the end passed from a Sunday or holiday (CC art. 279 e),
  `fimDoPrazo`). Other reading: working days. A communication dated before the start does not count,
  since the period is «até 5 dias após esse facto»; the other reading accepts it.
* The lack of an act has its effect only after the last day, seen from the day `hoje`
  (`emFalta`); an act dated after `hoje` does not exist yet, and a late cure, opinion or decision
  does not undo the effect.
* CPA art. 130 n.º 2 gives tacit approval only if the notification of the decision is not sent by
  the first working day after the end of the period, so that under it a notification sent on that
  day is still in time (art. 32 n.º 3); the reading used is the act's own period.
* "Um ano" (art. 9 n.º 3) runs from the issue date to the same calendar date one year later, compared on
  `Date.key` (a 29 February issue then expires at the end of 28 February).
* Livestock quantities are in hundredths of a cabeça normal (centi-CN), areas in hundredths of a hectare, so that
  1,4 CN/ha and 2,8 CN/ha are exact integer comparisons. Composting / biogas capacities (art. 3 n.º 4) are whole
  m³ (or tonnes, for composting).
* Art. 1 n.º 3 a): CAE-Rev.3 subclass codes are 5-digit numbers (01410 = `1410`); the group is `code / 100`.
* Art. 2 y): "pastoreio" plus stocking ≤ 1,4 CN/ha, or ≤ 2,8 CN/ha when grazing covers at least two thirds of the
  feed needs (share in permille, `3·share ≥ 2000`); or, for non-herbivores, low intensity / low density (judgment,
  `Bool`). z) intensive = not extensive.
* Art. 3 n.º 4 a): "As unidades técnicas, as instalações de compostagem com capacidade instalada superior a 500 m3
  ... bem como as unidades de produção de biogás com capacidade superior a 100 m3" — technical units are read as
  class 1 whatever their size (no threshold is attached to them, and b) has no value to compare them with).
* Art. 3 n.º 1–3, 6: the Annex I class (and any criteria under n.º 6) is an input; only n.º 7's override is encoded.
* Art. 20 n.º 8 halves "os prazos referidos nos n.os 3 a 6": the 40-day period of n.º 2 is not halved, but the
  "10.º dia do prazo fixado no n.º 2" of n.º 4 is (to the 5th day). The CCDR exception is a `Bool`.
* Art. 20 n.º 2 and n.º 8 refer to "decisão da CCDR ... nos termos do n.º 2 do artigo 56.º"; art. 56 n.º 2 (read in
  this session) only lets the applicant route location consultations through this procedure. Note only.
* Art. 21 n.º 3 b): "período, que não deve exceder uma semana" read as at most 7 days counting both ends.
* Art. 24: n.º 6 is read as an exhaustive list of permitted refusal grounds (`refused_has_ground`). A correctable
  nonconformity (n.º 4, "prazo razoável" is a judgment) leads to a conditioned licence rather than refusal.
* Art. 24 n.º 7: "deve ser favorável ... se não existir causa de indeferimento ou estiver pendente a emissão de
  qualquer título" — scope of "não" is ambiguous. `earlyStartFavourableNeither` (neither a ground nor a pending
  title) is the reading used; `earlyStartFavourableLiteralOr` (no ground, or a title pending) is the alternative,
  and `earlyStart_readings_differ` gives the case where they part. Note only (drafting ambiguity).
* Art. 25 n.º 7 ("deve proferir decisão favorável condicionada") is mandatory when the nonconformity is correctable.
* Art. 27 n.º 2 ("é recusado se") read as a closed list.
* Art. 29 n.º 2 a) "aumento de 30 % da capacidade instalada" read as an increase of at least 30 %.
* Art. 32 n.º 1 counts from "a data da notificação prevista no n.º 3": art. 32 n.º 3 has no notification; read as
  the art. 30 n.º 3 notification (note only, the meaning is plain).
* Art. 32 n.º 3 and art. 30 n.ºs 3–4 are two separate conditions: `mayExecuteAlteration` answers
  only the first, and the planned execution date must also respect the notice (`alterNoticeOk`).
  The window of art. 32 is in working days and the notice in consecutive ones: for class 3 the
  window never closes before the earliest date the notice allows
  (`class3_window_covers_notice`); for classes 1 and 2 it can close before or after it.
* Art. 35 n.º 2 / 36 n.º 1 refer to "a certidão prevista no artigo 28.º" (tacit approval certificate, art. 28
  read in this session): an input `Bool`.
* Art. 38: n.º 2 b) applies to explorations of class 1 or 2 with some NP above 75 CN, and always to entrepostos and
  centros de agrupamento. `militaryEquines_no_vet_duty` shows that the art. 3 n.º 7 class-3 override removes the
  n.º 2 b) duty from Armed Forces / security forces equine explorations whatever their size (note: the duty is
  textually tied to classes 1–2).

## Findings
* `composting_500_unclassified`, `biogas_100_unclassified`: art. 3 n.º 4 sends composting units «com
  capacidade instalada superior a 500 m3» and biogas units «com capacidade superior a 100 m3» to the
  class 1 procedure, and «As unidades com capacidade inferior aos valores referidos na alínea
  anterior» to class 2. A unit of exactly 500 m³ (composting) or 100 m³ (biogas) falls in neither,
  so n.º 4 assigns it no procedure. Both words leave out the exact value, and no other number of
  art. 3 assigns it; "igual ou inferior" in b) would close the gap. The DB does not transcribe
  Annex I.
* Art. 20 n.º 7: a consulted entity is deemed to have pronounced favourably when no express opinion
  reaches the coordinator «no prazo previsto no n.º 3». The n.º 3 period (20 working days from
  submission) is the coordinator's own, for its preparatory opinion; the entity's period is that of
  n.º 2 (40 working days from receipt of the file). Only the wrong reference, to n.º 3 instead of
  n.º 2, is claimed. Two effects of the words as written are not claimed, because only the period of
  n.º 2 belongs to the entity: that an opinion given within the 40 working days is replaced by a
  deemed favourable one (`tacit_literal_differs_from_n2`), and that no tacit favourable opinion ever
  arises where n.º 3 does not apply (`tacit_literal_false_without_coord_opinion`).

## Left out
Art. 1 n.º 1, 2, 5–8 (object, delegations to portarias); art. 2 definitions other than b), y), z); art. 3 n.º 2,
5, 6 (criteria by judgment / procedure); art. 9 n.º 1 (list of entities); art. 14 n.º 3–6 (forms, IT system);
art. 21 n.º 5–6 (single vistoria with RJUE, on request); art. 23 n.º 1–2, 5; art. 25 n.º 2–4; art. 30 n.º 1–2;
art. 32 n.º 2, 4; art. 35 n.º 5 / 36 n.º 4 (compliance of tacitly approved projects); art. 38 n.º 1, 2 a) c), 3, 4,
6, 8 (duties without a decidable condition).
-/

namespace Law.Acts.DL_81_2013.P013

open Law
open Law.Prazos (calendario cpaEnd cpa_ge_cont emFalta fimDiasUteis fimDoPrazo)

/-- Livestock activity class (art. 3). -/
inductive LClass | c1 | c2 | c3
  deriving DecidableEq, Repr

/-! ## Art. 1 — scope -/

/-- Source: DL 81/2013 [decreto] art. 1 n.º 3 a) (vigor 1900-01-01). CAE-Rev.3 subclass within NREAP scope:
groups 014, 015 and subclass 46230, except 01491 (apicultura) and 01493 (animais de companhia). -/
def caeInScope (code : Nat) : Bool :=
  (code / 100 == 14 || code / 100 == 15 || code == 46230) && code != 1491 && code != 1493

/-- Source: DL 81/2013 [decreto] art. 1 n.º 4 (vigor 1900-01-01). Occasional events, without fixed installations
and lasting less than 7 calendar days, are outside the NREAP (only DL 142/2006 applies). -/
def occasionalEventExcluded (occasional fixedInstallations : Bool) (durationDays : Nat) : Bool :=
  occasional && !fixedInstallations && durationDays < 7

/-- Source: DL 81/2013 [decreto] art. 1 n.º 3 b) (vigor 1900-01-01). Whether the NREAP applies: an in-scope CAE
activity (a) or an effluent-management activity annexed to a farm / autonomous unit (b), minus the n.º 4
exclusion of occasional events. -/
def nreapApplies (code : Nat) (effluentUnit occasional fixedInstallations : Bool) (durationDays : Nat) : Bool :=
  (caeInScope code || effluentUnit) && !occasionalEventExcluded occasional fixedInstallations durationDays

/-! ## Art. 2 — definitions with a decidable condition -/

/-- Source: DL 81/2013 [decreto] art. 2 b) (vigor 2026-07-22). Temporary livestock activity: under 120 days a year. -/
def temporaryActivity (daysPerYear : Nat) : Bool := daysPerYear < 120

/-- Inputs for the extensive / intensive test (centi-CN, centi-ha, permille). -/
structure Stocking where
  usesGrazing : Bool
  cnCenti : Nat
  areaCentiHa : Nat
  /-- share of the herd's feed needs met by grazing, permille -/
  grazingSharePermille : Nat
  herbivore : Bool
  /-- "baixa intensidade produtiva ou ... baixa densidade animal" (judgment) -/
  lowIntensity : Bool

/-- Source: DL 81/2013 [decreto] art. 2 y) (vigor 2026-07-22). Extensive production: grazing with stocking
≤ 1,4 CN/ha, extendable to 2,8 CN/ha if two thirds of feed needs come from grazing; or low intensity /
density for non-herbivore species. -/
def extensive (s : Stocking) : Bool :=
  (s.usesGrazing &&
    (10 * s.cnCenti ≤ 14 * s.areaCentiHa ||
      (10 * s.cnCenti ≤ 28 * s.areaCentiHa && 2000 ≤ 3 * s.grazingSharePermille))) ||
  (!s.herbivore && s.lowIntensity)

/-- Source: DL 81/2013 [decreto] art. 2 z) (vigor 2026-07-22). Intensive production: not extensive. -/
def intensive (s : Stocking) : Bool := !extensive s

/-- Fewer animals on the same land never turn an extensive farm intensive. -/
theorem extensive_mono_cn (s : Stocking) (n : Nat) (h : n ≤ s.cnCenti) (he : extensive s = true) :
    extensive { s with cnCenti := n } = true := by
  unfold extensive at *
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true'] at *
  rcases he with ⟨hg, h1 | ⟨h2, h3⟩⟩ | h4
  · exact Or.inl ⟨hg, Or.inl (by omega)⟩
  · exact Or.inl ⟨hg, Or.inr ⟨by omega, h3⟩⟩
  · exact Or.inr h4

/-- The two-thirds cliff: 2 CN on 1 ha of grazing is extensive at 667 ‰ of feed from grazing, intensive at 666 ‰. -/
theorem two_thirds_cliff :
    extensive ⟨true, 200, 100, 667, true, false⟩ = true ∧
    extensive ⟨true, 200, 100, 666, true, false⟩ = false := by decide

/-! ## Art. 3 — classification -/

/-- Autonomous effluent-management units of art. 3 n.º 4. -/
inductive EffluentUnit
  | technical
  /-- capacity in m³ or tonnes of effluent -/
  | composting (cap : Nat)
  /-- capacity in m³ -/
  | biogas (cap : Nat)
  /-- exploração agrícola gestora de efluentes pecuários -/
  | managingFarm

/-- Source: DL 81/2013 [decreto] art. 3 n.º 4 (vigor 2026-07-22). Procedure class for autonomous effluent units:
class 1 above 500 (composting) / 100 m³ (biogas) and for technical units; class 2 below those values and for
managing farms; `none` where the text assigns nothing. -/
def effluentUnitClass : EffluentUnit → Option LClass
  | .technical => some .c1
  | .composting c => if 500 < c then some .c1 else if c < 500 then some .c2 else none
  | .biogas c => if 100 < c then some .c1 else if c < 100 then some .c2 else none
  | .managingFarm => some .c2

/-- Finding: a composting unit of exactly 500 m³ is neither "superior a 500" nor "inferior". -/
theorem composting_500_unclassified : effluentUnitClass (.composting 500) = none := by decide

/-- Finding: a biogas unit of exactly 100 m³ is neither "superior a 100" nor "inferior". -/
theorem biogas_100_unclassified : effluentUnitClass (.biogas 100) = none := by decide

/-- These are the only unclassified capacities. -/
theorem effluent_gap_only_at_threshold (c : Nat) :
    (effluentUnitClass (.composting c) = none ↔ c = 500) ∧
    (effluentUnitClass (.biogas c) = none ↔ c = 100) := by
  simp only [effluentUnitClass]
  constructor <;> constructor <;> intro h
  all_goals first
    | (by_cases h1 : 500 < c <;> by_cases h2 : c < 500 <;> simp_all <;> omega)
    | (by_cases h1 : 100 < c <;> by_cases h2 : c < 100 <;> simp_all <;> omega)
    | (subst h; decide)

/-- Source: DL 81/2013 [decreto] art. 3 n.º 7 (vigor 2026-07-22). Armed Forces / security forces equine
explorations, in their own installations and for their own purposes, follow the class 3 regime; otherwise the
Annex I class (input) applies. -/
def activityClass (annexClass : LClass) (militaryEquines : Bool) : LClass :=
  if militaryEquines then .c3 else annexClass

/-! ## Art. 5 — detenção caseira -/

/-- Source: DL 81/2013 [decreto] art. 5 n.º 1 (vigor 2026-07-22). Home keeping only when installed capacity
≤ 3 CN and no species exceeds 2 CN (centi-CN). -/
def homeKeeping (installedCenti : Nat) (perSpeciesCenti : List Nat) : Bool :=
  installedCenti ≤ 300 && perSpeciesCenti.all (· ≤ 200)

/-- With a single species the 3 CN ceiling is unreachable: the per-species 2 CN cap binds. -/
theorem homeKeeping_single_species (t : Nat) : homeKeeping t [t] = true ↔ t ≤ 200 := by
  simp [homeKeeping]; omega

/-- Source: DL 81/2013 [decreto] art. 5 n.º 2 (vigor 2026-07-22). Home keepers may be required to register as
class 3 by order of the director-general (risk / sanitary judgment, input). -/
def homeKeeperMustRegisterClass3 (installedCenti : Nat) (perSpecies : List Nat) (dgOrder : Bool) : Bool :=
  homeKeeping installedCenti perSpecies && dgOrder

/-! ## Art. 9 — opinions of public entities -/

/-- Source: DL 81/2013 [decreto] art. 9 n.º 2 (vigor 1900-01-01). An unfavourable opinion binds the coordinator
only if the law so provides, it rests on legal / regulatory constraints and it arrives within the legal period. -/
def opinionBinding (unfavourable lawMakesBinding groundedOnConstraints deliveredInTime : Bool) : Bool :=
  unfavourable && lawMakesBinding && groundedOnConstraints && deliveredInTime

/-- Source: DL 81/2013 [decreto] art. 9 n.º 3 (vigor 1900-01-01). A prior opinion / authorisation submitted with
the request avoids a new pronouncement if not more than one year has passed since issue, or, past that, if its
factual and legal assumptions are unchanged. -/
def priorOpinionReusable (issued submitted : Date) (assumptionsUnchanged : Bool) : Bool :=
  decide (submitted.key ≤ (Date.mk (issued.y + 1) issued.m issued.d).key) || assumptionsUnchanged

/-! ## Art. 14 — admission of requests -/

/-- Source: DL 81/2013 [decreto] art. 14 n.º 1 (vigor 1900-01-01). A request is admitted only with the required
elements and after payment of the fee. -/
def requestAdmissible (elementsComplete feePaid : Bool) : Bool := elementsComplete && feePaid

/-- Source: DL 81/2013 [decreto] art. 14 n.º 2 (vigor 1900-01-01). After notice of the intention not
to admit (day `notice`), the request fails once 30 working days pass without the gaps cured. -/
def notAdmittedAfterNotice (notice hoje : Date) (cured : Option Date) : Bool :=
  emFalta (fimDiasUteis notice 30) hoje cured

/-- Cured on 14 April, the 30th working day after 2 March, is in time; nothing is decided before
that day has passed. -/
example :
    notAdmittedAfterNotice ⟨2026, 3, 2⟩ ⟨2026, 5, 1⟩ (some ⟨2026, 4, 14⟩) = false ∧
    notAdmittedAfterNotice ⟨2026, 3, 2⟩ ⟨2026, 5, 1⟩ (some ⟨2026, 4, 15⟩) = true ∧
    [14, 15].map (fun d => notAdmittedAfterNotice ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩ none) =
      [false, true] := by
  decide +kernel

/-! ## Art. 20 — opinions in the procedure -/

/-- Procedure in which consultations take place. -/
inductive Proc | autorizacao | declaracaoPrevia
  deriving DecidableEq

/-- Source: DL 81/2013 [decreto] art. 20 n.º 8 (vigor 1900-01-01). Periods of n.º 3 to 6 are halved for the
declaração prévia, except for the CCDR decision. -/
def halved (p : Proc) (ccdr : Bool) (k : Nat) : Nat :=
  if p = .declaracaoPrevia && !ccdr then k / 2 else k

/-- Source: DL 81/2013 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Coordinator forwards the request
to the consulted entities within 5 working days of admission. -/
def forwardDeadline (admission : Date) : Date := fimDiasUteis admission 5

/-- Source: DL 81/2013 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Consulted entity's period: 40
working days from receipt of the file plus those of a suspension (n.º 6); `none` for the regimes
with their own periods (CCDR under art. 56 n.º 2, environmental licence, safety report, AIA, water
title). Not halved by n.º 8. -/
def entityDeadline (specialRegime : Bool) (receipt : Date) (suspended : Nat) : Option Date :=
  if specialRegime then none else some (fimDiasUteis receipt (40 + suspended))

/-- Source: DL 81/2013 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Coordinator's period for an
opinion on which the consulted entity depends: 20 working days from submission (10 for declaração
prévia, n.º 8). -/
def coordOpinionDeadline (p : Proc) (ccdr : Bool) (submission : Date) : Date :=
  fimDiasUteis submission (halved p ccdr 20)

/-- Source: DL 81/2013 [decreto] art. 20 n.º 4 (vigor 1900-01-01). A consulted entity's request to
invite the applicant to cure omissions must reach the coordinator by the 10th working day of the
n.º 2 period (5th for declaração prévia, n.º 8). -/
def cureRequestTimely (p : Proc) (ccdr : Bool) (receipt requestDay : Date) : Bool :=
  decide (requestDay ≤ fimDiasUteis receipt (halved p ccdr 10))

/-- Source: DL 81/2013 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Applicant's period to add the
elements: 20 working days from the coordinator's order (10 for declaração prévia). -/
def applicantSupplyDeadline (p : Proc) (ccdr : Bool) (order : Date) : Date :=
  fimDiasUteis order (halved p ccdr 20)

/-- Source: DL 81/2013 [decreto] art. 20 n.º 7 (vigor 1900-01-01). Tacit favourable opinion, literal
reading: no express opinion reached the coordinator within "o prazo previsto no n.º 3". When n.º 3
does not apply (`dependsOnCoord = false`) there is no such period. -/
def tacitFavourableLiteral (dependsOnCoord : Bool) (p : Proc) (ccdr : Bool) (submission hoje : Date)
    (delivered : Option Date) : Bool :=
  dependsOnCoord && emFalta (coordOpinionDeadline p ccdr submission) hoje delivered

/-- Alternative reading of art. 20 n.º 7 with the entity's own n.º 2 period; the regimes that
`entityDeadline` leaves out have no tacit opinion here. -/
def tacitFavourableN2 (specialRegime : Bool) (receipt : Date) (suspended : Nat) (hoje : Date)
    (delivered : Option Date) : Bool :=
  match entityDeadline specialRegime receipt suspended with
  | some limit => emFalta limit hoje delivered
  | none => false

/-- The periods of art. 20 from Monday, 2 March 2026. -/
example :
    forwardDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    entityDeadline false ⟨2026, 3, 2⟩ 0 = some ⟨2026, 4, 28⟩ ∧
    coordOpinionDeadline .autorizacao false ⟨2026, 3, 2⟩ = ⟨2026, 3, 30⟩ ∧
    applicantSupplyDeadline .autorizacao false ⟨2026, 3, 2⟩ = ⟨2026, 3, 30⟩ ∧
    cureRequestTimely .autorizacao false ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ = true ∧
    cureRequestTimely .autorizacao false ⟨2026, 3, 2⟩ ⟨2026, 3, 17⟩ = false := by
  decide +kernel

/-- Under n.º 2 an opinion of 27 April stands; silence counts only after 28 April, a later opinion
does not undo it, and the special regimes have no such silence. -/
example :
    tacitFavourableN2 false ⟨2026, 3, 2⟩ 0 ⟨2026, 5, 5⟩ (some ⟨2026, 4, 27⟩) = false ∧
    [28, 29].map (fun d => tacitFavourableN2 false ⟨2026, 3, 2⟩ 0 ⟨2026, 4, d⟩ none) =
      [false, true] ∧
    tacitFavourableN2 false ⟨2026, 3, 2⟩ 0 ⟨2026, 5, 5⟩ (some ⟨2026, 4, 29⟩) = true ∧
    tacitFavourableN2 true ⟨2026, 3, 2⟩ 0 ⟨2026, 5, 5⟩ none = false := by
  decide +kernel

/-- Finding: art. 20 n.º 7 cites the period of n.º 3, the coordinator's own, where it means that of
n.º 2. With the number as written, an opinion delivered after the n.º 3 period and within that of
n.º 2 is timely and yet replaced by a deemed favourable one. Only the wrong reference is claimed,
not that effect. -/
theorem tacit_literal_differs_from_n2 (s r d hoje : Date) (susp : Nat)
    (h1 : coordOpinionDeadline .autorizacao false s < d)
    (h2 : d ≤ fimDiasUteis r (40 + susp))
    (h3 : coordOpinionDeadline .autorizacao false s < hoje) :
    tacitFavourableLiteral true .autorizacao false s hoje (some d) = true ∧
    tacitFavourableN2 false r susp hoje (some d) = false := by
  have hlate : ¬ d ≤ coordOpinionDeadline .autorizacao false s := Nat.not_le.mpr h1
  constructor
  · simp [tacitFavourableLiteral, emFalta, h3, hlate]
  · simp [tacitFavourableN2, entityDeadline, emFalta, h2]

/-- Such an opinion exists: submission and receipt on 2 March 2026, opinion on 27 April. -/
example :
    tacitFavourableLiteral true .autorizacao false ⟨2026, 3, 2⟩ ⟨2026, 5, 5⟩
      (some ⟨2026, 4, 27⟩) = true ∧
    tacitFavourableN2 false ⟨2026, 3, 2⟩ 0 ⟨2026, 5, 5⟩ (some ⟨2026, 4, 27⟩) = false := by
  decide +kernel

/-- Not claimed as a finding: with the wrong number of n.º 7 as written, no tacit favourable opinion
would arise where the entity's opinion does not depend on a coordinator opinion, even if the entity
never answers. The period meant is that of n.º 2. -/
theorem tacit_literal_false_without_coord_opinion (p : Proc) (ccdr : Bool) (s hoje : Date)
    (d : Option Date) :
    tacitFavourableLiteral false p ccdr s hoje d = false := rfl

/-! ## Art. 21 — vistoria -/

/-- Source: DL 81/2013 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Vistoria within 30 working days
of admission of the operating-licence request. -/
def vistoriaTimely (admission day : Date) : Bool :=
  decide (day.toDays ≤ (fimDiasUteis admission 30).toDays)

/-- Source: DL 81/2013 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Notice of the vistoria at least
10 consecutive days ahead. -/
def vistoriaNoticeOk (notice firstDay : Date) : Bool :=
  decide (notice.toDays + 10 ≤ firstDay.toDays)

/-- Source: DL 81/2013 [decreto] art. 21 n.º 3 (vigor 1900-01-01). A fixed-day vistoria is one day
with joint presence; a period vistoria may not exceed one week (7 days counting both ends). -/
def vistoriaWindowOk (fixedDay : Bool) (firstDay lastDay : Date) : Bool :=
  if fixedDay then firstDay == lastDay
  else decide (firstDay.toDays ≤ lastDay.toDays ∧ lastDay.toDays ≤ firstDay.toDays + 6)

/-- Source: DL 81/2013 [decreto] art. 21 n.º 4 (vigor 1900-01-01). The coordinator's share of the
fee is refunded when the 30 working days lapse without vistoria for reasons not attributable to the
applicant. -/
def feeRefundDue (admission hoje : Date) (held : Option Date) (attributableToApplicant : Bool) :
    Bool :=
  !attributableToApplicant && emFalta (fimDiasUteis admission 30) hoje held

/-- To hold a timely vistoria the notice must go out at least 10 consecutive days before the end of
the 30 working days. -/
theorem latest_notice (adm notice v : Date) (h1 : vistoriaTimely adm v = true)
    (h2 : vistoriaNoticeOk notice v = true) :
    notice.toDays + 10 ≤ (fimDiasUteis adm 30).toDays := by
  simp only [vistoriaTimely, vistoriaNoticeOk, decide_eq_true_eq] at h1 h2
  exact Nat.le_trans h2 h1

/-- Admission on 2 March 2026: the vistoria is timely on 14 April, and the refund is due only from
the 15th. -/
example :
    vistoriaTimely ⟨2026, 3, 2⟩ ⟨2026, 4, 14⟩ = true ∧
    vistoriaTimely ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ = false ∧
    [14, 15].map (fun d => feeRefundDue ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩ none false) = [false, true] := by
  decide +kernel

/-! ## Art. 22 — auto de vistoria -/

/-- Source: DL 81/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The auto must contain conformity findings,
correction measures, a position on complaints and a proposed final decision; n.º 2: a refusal proposal based on
nonconformity must state why it is relevant enough. -/
def autoValid (conformity corrections complaints proposal refusalForNonconformity statesRelevance : Bool) :
    Bool :=
  conformity && corrections && complaints && proposal && (!refusalForNonconformity || statesRelevance)

/-- Source: DL 81/2013 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Copies of the auto to the
applicant on the last vistoria day or within the next 10 working days. -/
def autoCopiesTimely (lastDay delivered : Date) : Bool :=
  decide (lastDay ≤ delivered ∧ delivered ≤ fimDiasUteis lastDay 10)

/-- A vistoria ending on 2 March 2026: copies until 16 March. -/
example :
    autoCopiesTimely ⟨2026, 3, 2⟩ ⟨2026, 3, 16⟩ = true ∧
    autoCopiesTimely ⟨2026, 3, 2⟩ ⟨2026, 3, 17⟩ = false := by
  decide +kernel

/-! ## Decisions (arts. 23–27) -/

/-- Outcome of a decision. -/
inductive Outcome | favourable | conditioned | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 81/2013 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Decision on the installation
authorisation within 15 working days of the last opinion received or, if some entity is silent, of
the end of its period. -/
def installDecisionDeadline (allPronounced : Bool) (lastReceipt periodEnd : Date) : Date :=
  fimDiasUteis (if allPronounced then lastReceipt else periodEnd) 15

/-- Refusal grounds of art. 23 n.º 4 a)–h). -/
structure InstallGrounds where
  diaUnfavourable : Bool
  envLicenceRefused : Bool
  urbanRefused : Bool
  safetyReportRefused : Bool
  wasteLicenceRefused : Bool
  gheTitleRefused : Bool
  waterTitleRefused : Bool
  locationUnfavourable : Bool

/-- Source: DL 81/2013 [decreto] art. 23 n.º 4 (vigor 1900-01-01). The installation authorisation is refused on
any of the grounds a)–h). -/
def installRefused (g : InstallGrounds) : Bool :=
  g.diaUnfavourable || g.envLicenceRefused || g.urbanRefused || g.safetyReportRefused ||
  g.wasteLicenceRefused || g.gheTitleRefused || g.waterTitleRefused || g.locationUnfavourable

/-- Source: DL 81/2013 [decreto] art. 23 n.º 6 (vigor 1900-01-01). Communication of the decision
within 5 working days. -/
def installCommunicationDeadline (decision : Date) : Date := fimDiasUteis decision 5

/-- Source: DL 81/2013 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Licence decision 10 working days
from the vistoria, or from knowledge of the environmental licence decision when that comes after the
end of the first period (the RJUE periods when alteration works are imposed are outside this
model). -/
def licenceDecisionDeadline (vistoria : Date) (envKnowledge : Option Date) : Date :=
  let first := fimDiasUteis vistoria 10
  match envKnowledge with
  | some k => if first < k then fimDiasUteis k 10 else first
  | none => first

/-- From 2 March 2026: installation by 23 March, its communication (from a decision of 2 March) by
9 March, licence by 16 March, or by 6 April if the environmental licence is only known on 20
March. -/
example :
    installDecisionDeadline true ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ ∧
    installCommunicationDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    licenceDecisionDeadline ⟨2026, 3, 2⟩ none = ⟨2026, 3, 16⟩ ∧
    licenceDecisionDeadline ⟨2026, 3, 2⟩ (some ⟨2026, 3, 20⟩) = ⟨2026, 4, 6⟩ := by
  decide +kernel

/-- Facts relevant to the operating licence (art. 24 n.º 2–6). -/
structure LicenceFacts where
  /-- n.º 6 a) nonconformity with legal / regulatory constraints -/
  nonconformLegal : Bool
  /-- n.º 6 b) nonconformity with the authorisation conditions, given sufficient relevance by the auto -/
  nonconformConditionsRelevant : Bool
  envLicenceRefused : Bool
  missingConsultation : Bool
  missingGheTitle : Bool
  missingWaterTitle : Bool
  /-- n.º 4: correction possible within a reasonable period (judgment) -/
  correctable : Bool
  /-- n.º 4–5: other correction measures noted in the auto -/
  minorCorrections : Bool

/-- Source: DL 81/2013 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Exhaustive list of permitted refusal grounds. -/
def licenceRefusalGround (f : LicenceFacts) : Bool :=
  f.nonconformLegal || f.nonconformConditionsRelevant || f.envLicenceRefused || f.missingConsultation ||
  f.missingGheTitle || f.missingWaterTitle

/-- Source: DL 81/2013 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Licence decision: refusal for missing titles,
consultations or a refused environmental licence; nonconformity leads to a conditioned licence if correctable
(n.º 4), else refusal; other corrections give a conditioned licence (n.º 5); otherwise the licence is granted. -/
def licenceDecision (f : LicenceFacts) : Outcome :=
  if f.envLicenceRefused || f.missingConsultation || f.missingGheTitle || f.missingWaterTitle then .unfavourable
  else if f.nonconformLegal || f.nonconformConditionsRelevant then
    (if f.correctable then .conditioned else .unfavourable)
  else if f.minorCorrections then .conditioned
  else .favourable

/-- The modelled decision never refuses outside the n.º 6 list. -/
theorem refused_has_ground (f : LicenceFacts) (h : licenceDecision f = .unfavourable) :
    licenceRefusalGround f = true := by
  cases f with
  | mk a b c d e g cor mi =>
    cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases g <;> cases cor <;> cases mi <;>
      simp_all [licenceDecision, licenceRefusalGround]

/-- Source: DL 81/2013 [decreto] art. 24 n.º 7 (vigor 1900-01-01). Early-start decision when the vistoria was not
held in time for reasons not attributable to the applicant, who shows the RJUE use-authorisation request; reading
"neither a refusal ground nor a pending title". -/
def earlyStartFavourableNeither (vistoriaLate notAttributable hasRequestProof refusalGround titlePending : Bool) :
    Bool :=
  vistoriaLate && notAttributable && hasRequestProof && !refusalGround && !titlePending

/-- Alternative literal reading of art. 24 n.º 7: "no refusal ground, or a title pending". -/
def earlyStartFavourableLiteralOr (vistoriaLate notAttributable hasRequestProof refusalGround titlePending : Bool) :
    Bool :=
  vistoriaLate && notAttributable && hasRequestProof && (!refusalGround || titlePending)

theorem earlyStart_readings_differ :
    earlyStartFavourableNeither true true true false true = false ∧
    earlyStartFavourableLiteralOr true true true false true = true ∧
    earlyStartFavourableNeither true true true true true = false ∧
    earlyStartFavourableLiteralOr true true true true true = true := by decide

/-- Source: DL 81/2013 [decreto] art. 25 n.º 5 (vigor 1900-01-01). Decision on the declaração
prévia: 10 working days from the last opinion (or end of the consultation period if an entity is
silent), or 20 from presentation when there are no mandatory consultations. No prior vistoria is
needed (n.º 1). -/
def declDecisionDeadline (consultations allPronounced : Bool)
    (lastReceipt periodEnd presentation : Date) : Date :=
  if consultations then fimDiasUteis (if allPronounced then lastReceipt else periodEnd) 10
  else fimDiasUteis presentation 20

/-- Facts relevant to the declaração prévia decision (art. 25 n.º 6–7). -/
structure DeclFacts where
  /-- n.º 6 a) nonconformity with sufficient relevance -/
  nonconformRelevant : Bool
  titlesRefused : Bool
  ccdrUnfavourable : Bool
  urbanRefused : Bool
  /-- n.º 7: correctable nonconformities -/
  correctable : Bool

/-- Source: DL 81/2013 [decreto] art. 25 n.º 6 (vigor 1900-01-01). Unfavourable only on grounds a)–d); n.º 7:
correctable nonconformities must yield a conditioned favourable decision. -/
def declDecision (f : DeclFacts) : Outcome :=
  if f.titlesRefused || f.ccdrUnfavourable || f.urbanRefused then .unfavourable
  else if f.correctable then .conditioned
  else if f.nonconformRelevant then .unfavourable
  else .favourable

/-- Source: DL 81/2013 [decreto] art. 25 n.º 8 (vigor 1900-01-01). Communication of the final
decision within 5 working days. -/
def declCommunicationDeadline (decision : Date) : Date := fimDiasUteis decision 5

theorem declUnfavourable_has_ground (f : DeclFacts) (h : declDecision f = .unfavourable) :
    (f.nonconformRelevant || f.titlesRefused || f.ccdrUnfavourable || f.urbanRefused) = true := by
  cases f with
  | mk a b c d e => cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> simp_all [declDecision]

/-- Source: DL 81/2013 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Registration decided within 5
working days. -/
def registrationDeadline (submission : Date) : Date := fimDiasUteis submission 5

/-- From 2 March 2026. -/
example :
    declDecisionDeadline false true ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ = ⟨2026, 3, 30⟩ ∧
    declCommunicationDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    registrationDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

/-- Source: DL 81/2013 [decreto] art. 27 n.º 2 (vigor 1900-01-01). Registration refused if the form is wrongly
filled, the activity belongs to a higher class, or mandatory documents are missing. -/
def registrationRefused (formDefective higherClass missingDocs : Bool) : Bool :=
  formDefective || higherClass || missingDocs

/-! ## Arts. 29–32 — alterations -/

/-- Regime for an alteration. `notification` = prior notice of art. 30 n.º 3. -/
inductive AlterRegime | autorizacaoPrevia | declaracaoPrevia | notification
  deriving DecidableEq, Repr

/-- Inputs of art. 29. -/
structure Alteration where
  exceedsAnnexIClass1 : Bool
  exceedsAIA : Bool
  exceedsPCIP : Bool
  /-- n.º 1 d): class 1 activity substantially different (reasoned decision of the coordinator) -/
  class1SubstantiallyDifferent : Bool
  capacityBeforeCenti : Nat
  capacityAfterCenti : Nat
  /-- n.º 2 b): substantially different with more risk (reasoned decision) -/
  substantiallyDifferentRisk : Bool
  class3ToClass2 : Bool

/-- Source: DL 81/2013 [decreto] art. 29 n.º 1 (vigor 2026-07-22). Prior authorisation when the alteration
exceeds the Annex I class 1 thresholds, the AIA or PCIP thresholds, or is found substantially different (class 1).
N.º 2: otherwise declaração prévia only if capacity rises by 30 % or more, the coordinator finds higher risk, or
class 3 becomes class 2; any other alteration only needs the art. 30 n.º 3 notice. -/
def alterRegime (a : Alteration) : AlterRegime :=
  if a.exceedsAnnexIClass1 || a.exceedsAIA || a.exceedsPCIP || a.class1SubstantiallyDifferent then
    .autorizacaoPrevia
  else if 130 * a.capacityBeforeCenti ≤ 100 * a.capacityAfterCenti || a.substantiallyDifferentRisk ||
      a.class3ToClass2 then .declaracaoPrevia
  else .notification

/-- Source: DL 81/2013 [decreto] art. 30 n.º 3 (vigor 1900-01-01). Minimum notice before executing an alteration
not subject to prior control: 30 days, 5 days for class 3 (n.º 4). -/
def alterNoticeDays : LClass → Nat
  | .c3 => 5
  | _ => 30

/-- Source: DL 81/2013 [decreto] art. 30 n.º 4 (vigor 1900-01-01). The notice is timely iff given at
least the class-dependent minimum of consecutive days before execution. -/
def alterNoticeOk (cls : LClass) (notice execution : Date) : Bool :=
  decide (notice.toDays + alterNoticeDays cls ≤ execution.toDays)

/-- Source: DL 81/2013 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Window for the coordinator to
subject the alteration to prior authorisation / declaração prévia: 20 working days from the notice,
5 for class 3. -/
def alterDecisionWindow : LClass → Nat
  | .c3 => 5
  | _ => 20

/-- The last day of the art. 32 n.º 1 window. -/
def alterWindowEnd (cls : LClass) (notice : Date) : Date :=
  fimDiasUteis notice (alterDecisionWindow cls)

/-- Source: DL 81/2013 [decreto] art. 32 n.º 3 (vigor 1900-01-01). With no decision communicated by
the end of the window, the applicant may execute the alteration. -/
def mayExecuteAlteration (cls : LClass) (notice hoje : Date) (decision : Option Date) : Bool :=
  emFalta (alterWindowEnd cls notice) hoje decision

/-- The class 3 window never closes before the earliest execution date of its notice: on that day a
decision may still be communicated. `cpaEnd` gives the day number of `alterWindowEnd`. -/
theorem class3_window_covers_notice (n : Date) :
    n.toDays + alterNoticeDays .c3 ≤
      cpaEnd calendario false n.toDays (alterDecisionWindow .c3) :=
  cpa_ge_cont _ _ _

/-- A notice of 2 March 2026: a decision of 25 March is in time, and without one the alteration may
be executed only from 31 March. -/
example :
    mayExecuteAlteration .c2 ⟨2026, 3, 2⟩ ⟨2026, 3, 26⟩ (some ⟨2026, 3, 25⟩) = false ∧
    mayExecuteAlteration .c2 ⟨2026, 3, 2⟩ ⟨2026, 4, 30⟩ (some ⟨2026, 3, 25⟩) = false ∧
    [30, 31].map (fun d => mayExecuteAlteration .c2 ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none) =
      [false, true] := by
  decide +kernel

/-- For classes 1 and 2 the window may close before the 30 days of notice (30 March against 1 April
2026) or after them (12 January 2027 against 10 January). -/
example :
    alterWindowEnd .c2 ⟨2026, 3, 2⟩ = ⟨2026, 3, 30⟩ ∧
    alterNoticeOk .c2 ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ = true ∧
    alterNoticeOk .c2 ⟨2026, 3, 2⟩ ⟨2026, 3, 31⟩ = false ∧
    alterWindowEnd .c2 ⟨2026, 12, 11⟩ = ⟨2027, 1, 12⟩ ∧
    alterNoticeOk .c2 ⟨2026, 12, 11⟩ ⟨2027, 1, 10⟩ = true := by
  decide +kernel

/-- A capacity increase under 30 % with no other trigger only needs the prior notice. -/
theorem small_increase_notification (a : Alteration)
    (h0 : (a.exceedsAnnexIClass1 || a.exceedsAIA || a.exceedsPCIP || a.class1SubstantiallyDifferent) = false)
    (h1 : 100 * a.capacityAfterCenti < 130 * a.capacityBeforeCenti)
    (h2 : a.substantiallyDifferentRisk = false) (h3 : a.class3ToClass2 = false) :
    alterRegime a = .notification := by
  have : ¬ (130 * a.capacityBeforeCenti ≤ 100 * a.capacityAfterCenti) := by omega
  simp [alterRegime, h0, h2, h3, this]

/-! ## Arts. 35–36 — start of activity -/

/-- Source: DL 81/2013 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Start of activity: the earlier of
first use of the installations and first transfer of animals. -/
def startDay (firstUse firstTransfer : Date) : Date :=
  if firstTransfer < firstUse then firstTransfer else firstUse

/-- Source: DL 81/2013 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Class 1: may start with the favourable (or
conditioned) licence decision or the art. 28 certificate; n.º 3: if an urban operation under prior control is
involved, also the use title or a tacit-approval certificate. -/
def mayStartClass1 (favourableLicence art28Certificate urbanOperation useTitle : Bool) : Bool :=
  (favourableLicence || art28Certificate) && (!urbanOperation || useTitle)

/-- Source: DL 81/2013 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Class 2: may start with the favourable (or
conditioned) decision on the declaração prévia or the art. 28 certificate; n.º 2: same urban-operation condition. -/
def mayStartClass2 (favourableDecl art28Certificate urbanOperation useTitle : Bool) : Bool :=
  (favourableDecl || art28Certificate) && (!urbanOperation || useTitle)

/-- Source: DL 81/2013 [decreto] art. 35 n.º 4 (vigor 1900-01-01). The start date must be
communicated within 5 days after it. -/
def startCommunicationTimely (start comm : Date) : Bool :=
  decide (start ≤ comm ∧ comm ≤ fimDoPrazo start 5)

/-- Source: DL 81/2013 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Same 5-day communication duty
for class 2. -/
def startCommunicationTimelyClass2 (start comm : Date) : Bool := startCommunicationTimely start comm

/-- A start on 3 March 2026: the 5th day is Sunday the 8th, so Monday the 9th is in time. -/
example :
    startCommunicationTimely ⟨2026, 3, 3⟩ ⟨2026, 3, 9⟩ = true ∧
    startCommunicationTimely ⟨2026, 3, 3⟩ ⟨2026, 3, 10⟩ = false ∧
    startCommunicationTimelyClass2 ⟨2026, 3, 3⟩ ⟨2026, 3, 9⟩ = true ∧
    startCommunicationTimely ⟨2026, 3, 3⟩ ⟨2026, 3, 2⟩ = false := by
  decide +kernel

/-! ## Art. 38 — conditions of exercise -/

/-- Kind of installation. -/
inductive Facility | exploracao | entreposto | centroAgrupamento
  deriving DecidableEq

/-- Source: DL 81/2013 [decreto] art. 38 n.º 2 b) (vigor 2026-07-22). Veterinary sanitary responsibility and a
hygiene-sanitary programme per NP are required for class 1 or 2 explorations with some NP above 75 CN, and for
every entreposto and centro de agrupamento (NP capacities in centi-CN). -/
def vetResponsibilityRequired (fac : Facility) (cls : LClass) (npCenti : List Nat) : Bool :=
  match fac with
  | .exploracao => (cls == .c1 || cls == .c2) && npCenti.any (7500 < ·)
  | _ => true

/-- Source: DL 81/2013 [decreto] art. 38 n.º 5 (vigor 2026-07-22). Keeping the licence / title / registration is
conditional on animal welfare, identification-registration-movement rules, traceability and food hygiene, and a
valid water-use title where applicable. -/
def titleMaintained (welfare identification traceability waterTitleNeeded waterTitleValid : Bool) : Bool :=
  welfare && identification && traceability && (!waterTitleNeeded || waterTitleValid)

/-- Source: DL 81/2013 [decreto] art. 38 n.º 7 (vigor 2026-07-22). When producer and licence holder differ, they are
jointly liable for the duties, for the NPs the producer uses. -/
def jointlyLiable (producerIsHolder npUsedByProducer : Bool) : Bool := !producerIsHolder && npUsedByProducer

/-- Art. 3 n.º 7 with art. 38 n.º 2 b): military equine explorations never carry the veterinary duty, whatever the
size of their NPs or their Annex I class. -/
theorem militaryEquines_no_vet_duty (annex : LClass) (nps : List Nat) :
    vetResponsibilityRequired .exploracao (activityClass annex true) nps = false := by
  simp [vetResponsibilityRequired, activityClass]

end Law.Acts.DL_81_2013.P013
