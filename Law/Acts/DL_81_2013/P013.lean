import Law.Common

/-!
# Decreto-Lei n.º 81/2013 (novo regime do exercício da atividade pecuária, NREAP) — batch 013

## Articles formalized (context `decreto`)
1, 2, 3, 5, 9, 14, 20, 21, 22, 23, 24, 25, 27, 29, 30, 32, 35, 36, 38.
Nothing triaged.

## Modelling choices and readings
* Periods in "dias" are modelled on abstract day indices (`Nat`): "no prazo de k dias contados de t" = the act is
  timely iff done on a day `≤ t + k`. The act's counting rule (business vs calendar days) is not in this batch and is
  left to the caller, who supplies the day indices. Suspensions add the suspended days.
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
  the art. 30 n.º 3 notification (note only, the meaning is plain). `decision_window_within_notice` shows the
  decision window always closes no later than the planned execution date when the minimum notice is respected
  (for class 3 exactly on it).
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
  reaches the coordinator «no prazo previsto no n.º 3». The n.º 3 period (20 days from submission)
  is the coordinator's own, for its preparatory opinion; the entity's period is that of n.º 2 (40
  days from receipt of the file). Only the wrong reference, to n.º 3 instead of n.º 2, is claimed.
  Two effects of the words as written are not claimed, because only the period of n.º 2 belongs to
  the entity: that an opinion given within the 40 days is replaced by a deemed favourable one
  (`tacit_literal_differs_from_n2`), and that no tacit favourable opinion ever arises where n.º 3
  does not apply (`tacit_literal_false_without_coord_opinion`).

## Left out
Art. 1 n.º 1, 2, 5–8 (object, delegations to portarias); art. 2 definitions other than b), y), z); art. 3 n.º 2,
5, 6 (criteria by judgment / procedure); art. 9 n.º 1 (list of entities); art. 14 n.º 3–6 (forms, IT system);
art. 21 n.º 5–6 (single vistoria with RJUE, on request); art. 23 n.º 1–2, 5; art. 25 n.º 2–4; art. 30 n.º 1–2;
art. 32 n.º 2, 4; art. 35 n.º 5 / 36 n.º 4 (compliance of tacitly approved projects); art. 38 n.º 1, 2 a) c), 3, 4,
6, 8 (duties without a decidable condition).
-/

namespace Law.Acts.DL_81_2013.P013

open Law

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

/-- Source: DL 81/2013 [decreto] art. 14 n.º 2 (vigor 1900-01-01). After notice of the intention not to admit
(day `notice`), the request fails unless the gaps are cured within 30 days. -/
def notAdmittedAfterNotice (notice : Nat) (cured : Option Nat) : Bool :=
  match cured with
  | none => true
  | some c => notice + 30 < c

/-! ## Art. 20 — opinions in the procedure -/

/-- Procedure in which consultations take place. -/
inductive Proc | autorizacao | declaracaoPrevia
  deriving DecidableEq

/-- Source: DL 81/2013 [decreto] art. 20 n.º 8 (vigor 1900-01-01). Periods of n.º 3 to 6 are halved for the
declaração prévia, except for the CCDR decision. -/
def halved (p : Proc) (ccdr : Bool) (k : Nat) : Nat :=
  if p = .declaracaoPrevia && !ccdr then k / 2 else k

/-- Source: DL 81/2013 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Coordinator forwards the request to the
consulted entities within 5 days of admission. -/
def forwardDeadline (admission : Nat) : Nat := admission + 5

/-- Source: DL 81/2013 [decreto] art. 20 n.º 2 (vigor 1900-01-01). Consulted entity's period: 40 days from
receipt of the file plus any suspension (n.º 6); `none` for the regimes with their own periods (CCDR under art.
56 n.º 2, environmental licence, safety report, AIA, water title). Not halved by n.º 8. -/
def entityDeadline (specialRegime : Bool) (receipt suspended : Nat) : Option Nat :=
  if specialRegime then none else some (receipt + 40 + suspended)

/-- Source: DL 81/2013 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Coordinator's period for an opinion on which
the consulted entity depends: 20 days from submission (10 for declaração prévia, n.º 8). -/
def coordOpinionDeadline (p : Proc) (ccdr : Bool) (submission : Nat) : Nat :=
  submission + halved p ccdr 20

/-- Source: DL 81/2013 [decreto] art. 20 n.º 4 (vigor 1900-01-01). A consulted entity's request to invite the
applicant to cure omissions must reach the coordinator by the 10th day of the n.º 2 period (5th for declaração
prévia, n.º 8). -/
def cureRequestTimely (p : Proc) (ccdr : Bool) (receipt requestDay : Nat) : Bool :=
  decide (requestDay ≤ receipt + halved p ccdr 10)

/-- Source: DL 81/2013 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Applicant's period to add the elements: 20
days from the coordinator's order (10 for declaração prévia). -/
def applicantSupplyDeadline (p : Proc) (ccdr : Bool) (order : Nat) : Nat := order + halved p ccdr 20

/-- Source: DL 81/2013 [decreto] art. 20 n.º 7 (vigor 1900-01-01). Tacit favourable opinion, literal reading:
no express opinion reached the coordinator within "o prazo previsto no n.º 3". When n.º 3 does not apply
(`dependsOnCoord = false`) there is no such period. -/
def tacitFavourableLiteral (dependsOnCoord : Bool) (p : Proc) (ccdr : Bool) (submission : Nat)
    (delivered : Option Nat) : Bool :=
  if dependsOnCoord then
    match delivered with
    | none => true
    | some d => coordOpinionDeadline p ccdr submission < d
  else false

/-- Alternative reading of art. 20 n.º 7 with the entity's own n.º 2 period. -/
def tacitFavourableN2 (receipt suspended : Nat) (delivered : Option Nat) : Bool :=
  match delivered with
  | none => true
  | some d => receipt + 40 + suspended < d

/-- Finding: art. 20 n.º 7 cites the period of n.º 3, the coordinator's own, where it means that of
n.º 2. With the number as written, an opinion delivered on day `submission + 21` would be timely
under n.º 2 and yet replaced by a deemed favourable one. Only the wrong reference is claimed, not
that effect. -/
theorem tacit_literal_differs_from_n2 (s r susp : Nat) (h : s ≤ r) :
    entityDeadline false r susp = some (r + 40 + susp) ∧ s + 21 ≤ r + 40 + susp ∧
    tacitFavourableLiteral true .autorizacao false s (some (s + 21)) = true ∧
    tacitFavourableN2 r susp (some (s + 21)) = false := by
  refine ⟨rfl, by omega, ?_, ?_⟩
  · simp [tacitFavourableLiteral, coordOpinionDeadline, halved]
  · simp [tacitFavourableN2]; omega

/-- Not claimed as a finding: with the wrong number of n.º 7 as written, no tacit favourable opinion
would arise where the entity's opinion does not depend on a coordinator opinion, even if the entity
never answers. The period meant is that of n.º 2. -/
theorem tacit_literal_false_without_coord_opinion (p : Proc) (ccdr : Bool) (s : Nat)
    (d : Option Nat) :
    tacitFavourableLiteral false p ccdr s d = false := rfl

/-! ## Art. 21 — vistoria -/

/-- Source: DL 81/2013 [decreto] art. 21 n.º 1 (vigor 1900-01-01). Vistoria within 30 days of admission of the
operating-licence request. -/
def vistoriaTimely (admission day : Nat) : Bool := decide (day ≤ admission + 30)

/-- Source: DL 81/2013 [decreto] art. 21 n.º 2 (vigor 1900-01-01). Notice of the vistoria at least 10 days ahead. -/
def vistoriaNoticeOk (notice firstDay : Nat) : Bool := decide (notice + 10 ≤ firstDay)

/-- Source: DL 81/2013 [decreto] art. 21 n.º 3 (vigor 1900-01-01). A fixed-day vistoria is one day with joint
presence; a period vistoria may not exceed one week (7 days counting both ends). -/
def vistoriaWindowOk (fixedDay : Bool) (firstDay lastDay : Nat) : Bool :=
  if fixedDay then firstDay == lastDay else decide (firstDay ≤ lastDay && lastDay ≤ firstDay + 6)

/-- Source: DL 81/2013 [decreto] art. 21 n.º 4 (vigor 1900-01-01). The coordinator's share of the fee is refunded
when the 30-day period lapses without vistoria for reasons not attributable to the applicant. -/
def feeRefundDue (admission : Nat) (held : Option Nat) (attributableToApplicant : Bool) : Bool :=
  !attributableToApplicant &&
    match held with
    | none => true
    | some v => admission + 30 < v

/-- To hold a timely vistoria the notice must go out by day 20 after admission. -/
theorem latest_notice (adm notice v : Nat) (h1 : vistoriaTimely adm v = true)
    (h2 : vistoriaNoticeOk notice v = true) : notice ≤ adm + 20 := by
  simp [vistoriaTimely, vistoriaNoticeOk] at *; omega

/-! ## Art. 22 — auto de vistoria -/

/-- Source: DL 81/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The auto must contain conformity findings,
correction measures, a position on complaints and a proposed final decision; n.º 2: a refusal proposal based on
nonconformity must state why it is relevant enough. -/
def autoValid (conformity corrections complaints proposal refusalForNonconformity statesRelevance : Bool) :
    Bool :=
  conformity && corrections && complaints && proposal && (!refusalForNonconformity || statesRelevance)

/-- Source: DL 81/2013 [decreto] art. 22 n.º 3 (vigor 1900-01-01). Copies of the auto to the applicant on the
last vistoria day or within the next 10 days. -/
def autoCopiesTimely (lastDay delivered : Nat) : Bool := decide (lastDay ≤ delivered && delivered ≤ lastDay + 10)

/-! ## Decisions (arts. 23–27) -/

/-- Outcome of a decision. -/
inductive Outcome | favourable | conditioned | unfavourable
  deriving DecidableEq, Repr

/-- Source: DL 81/2013 [decreto] art. 23 n.º 3 (vigor 1900-01-01). Decision on the installation authorisation
within 15 days of the last opinion received or, if some entity is silent, of the end of its period. -/
def installDecisionDeadline (allPronounced : Bool) (lastReceipt periodEnd : Nat) : Nat :=
  (if allPronounced then lastReceipt else periodEnd) + 15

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

/-- Source: DL 81/2013 [decreto] art. 23 n.º 6 (vigor 1900-01-01). Communication of the decision within 5 days. -/
def installCommunicationDeadline (decision : Nat) : Nat := decision + 5

/-- Source: DL 81/2013 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Licence decision 10 days from the vistoria, or
from knowledge of the environmental licence decision when that comes after the end of the first period (the
RJUE periods when alteration works are imposed are outside this model). -/
def licenceDecisionDeadline (vistoria : Nat) (envKnowledge : Option Nat) : Nat :=
  match envKnowledge with
  | some k => if vistoria + 10 < k then k + 10 else vistoria + 10
  | none => vistoria + 10

theorem licenceDeadline_ge (v : Nat) (k : Option Nat) : v + 10 ≤ licenceDecisionDeadline v k := by
  cases k with
  | none => simp [licenceDecisionDeadline]
  | some k => simp only [licenceDecisionDeadline]; split <;> omega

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

/-- Source: DL 81/2013 [decreto] art. 25 n.º 5 (vigor 1900-01-01). Decision on the declaração prévia: 10 days from
the last opinion (or end of the consultation period if an entity is silent), or 20 days from presentation when
there are no mandatory consultations. No prior vistoria is needed (n.º 1). -/
def declDecisionDeadline (consultations allPronounced : Bool) (lastReceipt periodEnd presentation : Nat) : Nat :=
  if consultations then (if allPronounced then lastReceipt else periodEnd) + 10 else presentation + 20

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

/-- Source: DL 81/2013 [decreto] art. 25 n.º 8 (vigor 1900-01-01). Communication of the final decision within 5 days. -/
def declCommunicationDeadline (decision : Nat) : Nat := decision + 5

theorem declUnfavourable_has_ground (f : DeclFacts) (h : declDecision f = .unfavourable) :
    (f.nonconformRelevant || f.titlesRefused || f.ccdrUnfavourable || f.urbanRefused) = true := by
  cases f with
  | mk a b c d e => cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> simp_all [declDecision]

/-- Source: DL 81/2013 [decreto] art. 27 n.º 1 (vigor 1900-01-01). Registration decided within 5 days. -/
def registrationDeadline (submission : Nat) : Nat := submission + 5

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

/-- Source: DL 81/2013 [decreto] art. 30 n.º 4 (vigor 1900-01-01). The notice is timely iff given at least the
class-dependent minimum before execution. -/
def alterNoticeOk (cls : LClass) (notice execution : Nat) : Bool := decide (notice + alterNoticeDays cls ≤ execution)

/-- Source: DL 81/2013 [decreto] art. 32 n.º 1 (vigor 1900-01-01). Window for the coordinator to subject the
alteration to prior authorisation / declaração prévia: 20 days from the notice, 5 days for class 3. -/
def alterDecisionWindow : LClass → Nat
  | .c3 => 5
  | _ => 20

/-- Source: DL 81/2013 [decreto] art. 32 n.º 3 (vigor 1900-01-01). With no decision communicated by the end of the
window, the applicant may execute the alteration. -/
def mayExecuteAlteration (cls : LClass) (notice : Nat) (decision : Option Nat) (day : Nat) : Bool :=
  notice + alterDecisionWindow cls < day &&
    match decision with
    | none => true
    | some d => notice + alterDecisionWindow cls < d

/-- When the minimum notice is respected, the art. 32 window closes no later than the planned execution date. -/
theorem decision_window_within_notice (cls : LClass) (n e : Nat) (h : alterNoticeOk cls n e = true) :
    n + alterDecisionWindow cls ≤ e := by
  cases cls <;> simp [alterNoticeOk, alterNoticeDays, alterDecisionWindow] at * <;> omega

/-- A capacity increase under 30 % with no other trigger only needs the prior notice. -/
theorem small_increase_notification (a : Alteration)
    (h0 : (a.exceedsAnnexIClass1 || a.exceedsAIA || a.exceedsPCIP || a.class1SubstantiallyDifferent) = false)
    (h1 : 100 * a.capacityAfterCenti < 130 * a.capacityBeforeCenti)
    (h2 : a.substantiallyDifferentRisk = false) (h3 : a.class3ToClass2 = false) :
    alterRegime a = .notification := by
  have : ¬ (130 * a.capacityBeforeCenti ≤ 100 * a.capacityAfterCenti) := by omega
  simp [alterRegime, h0, h2, h3, this]

/-! ## Arts. 35–36 — start of activity -/

/-- Source: DL 81/2013 [decreto] art. 35 n.º 1 (vigor 1900-01-01). Start of activity: the earlier of first use of
the installations and first transfer of animals. -/
def startDay (firstUse firstTransfer : Nat) : Nat := min firstUse firstTransfer

/-- Source: DL 81/2013 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Class 1: may start with the favourable (or
conditioned) licence decision or the art. 28 certificate; n.º 3: if an urban operation under prior control is
involved, also the use title or a tacit-approval certificate. -/
def mayStartClass1 (favourableLicence art28Certificate urbanOperation useTitle : Bool) : Bool :=
  (favourableLicence || art28Certificate) && (!urbanOperation || useTitle)

/-- Source: DL 81/2013 [decreto] art. 36 n.º 1 (vigor 1900-01-01). Class 2: may start with the favourable (or
conditioned) decision on the declaração prévia or the art. 28 certificate; n.º 2: same urban-operation condition. -/
def mayStartClass2 (favourableDecl art28Certificate urbanOperation useTitle : Bool) : Bool :=
  (favourableDecl || art28Certificate) && (!urbanOperation || useTitle)

/-- Source: DL 81/2013 [decreto] art. 35 n.º 4 (vigor 1900-01-01). The start date must be communicated within 5
days after it. -/
def startCommunicationTimely (start comm : Nat) : Bool := decide (start ≤ comm && comm ≤ start + 5)

/-- Source: DL 81/2013 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Same 5-day communication duty for class 2. -/
def startCommunicationTimelyClass2 (start comm : Nat) : Bool := startCommunicationTimely start comm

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
