import Law.Common

/-!
# DL 193/95 (official cartography regime), batch 007: arts. 3, 8, 15, 15-A, 16, 17

All text read from `data/dre.sqlite3`, `DL 193/1995 [corpo]`, consolidated wording of DL 130/2019
(vigor 2019-08-31).

## Formalized
* art. 3: official vs homologated cartography (n.ºs 1–3), the use rule for public bodies and public
  service concessionaires (n.º 6: official first, homologated only in its absence, both registered),
  thematic cartography base (n.º 7), integration in the Base de Dados Nacional de Cartografia (n.º 10:
  topographic vector/image, official or homologated, scale 1:10 000 or larger) and compulsory public
  access for publicly funded cartography (n.º 11).
* art. 8: who needs a *mera comunicação prévia* (n.º 1), where it is filed (n.ºs 2–3: DGT, or IH for
  hydrographic), the 5-year exercise period after paying the fee (n.º 7), the 60-day cessation
  notice (n.º 9) and the exceptions of n.º 10.
* art. 15: when homologation is required (n.ºs 1–2), the competent authority (n.ºs 5–6), the 90-day
  decision deadline (n.º 7), and the prior hearing before a refusal (n.º 9).
* art. 15-A: the cartography to use in territorial plans and programmes: official/homologated base
  (n.º 1), format by plan type (n.ºs 2–3), up to date (n.º 4), age limits at the date of the
  deliberation that starts the procedure (n.º 5), the exempted dynamics (n.ºs 7–8), renewal of the
  homologation (n.º 6, homologated cartography only), positional accuracy (n.º 9).
* art. 16: archive retention, at least 10 years unless another rule sets a longer period (n.ºs 5–6),
  and the duty to hand over the elements (n.º 7).
* art. 17: the offence list (n.º 1 a)–i)), the three coima frames (n.ºs 2–4), attempt and negligence
  (n.º 5), split of the proceeds (n.º 8). RGCO art. 17 n.º 4 is restated locally (art. 17 of DL 193/95
  does not distinguish dolo from negligence in its maxima).

## Modelling choices and readings
* Ages "inferior a cinco/três anos" are compared on `Date.key` shifted by whole years (an edition on
  29 February is compared with the key 29 February of the later year, harmless).
* Accuracy in millimetres; "melhor ou igual a" = error ≤ bound.
* Judgment facts (`atualizada`, whether official cartography is available, whether programmes need
  it "quando aplicável") are `Bool` inputs.

## Findings
* `art8_n10_readings_differ`, `art8_literal_own_use_still_needs_mcp`: depends on the reading.
  Art. 8 n.º 10 excepts some activities «do disposto nos n.os 2 e 3» (where and how to file), not
  from n.º 1 (the duty to file), and art. 17 n.º 1 d) punishes the exercise «com desrespeito pelo
  disposto no n.º 1 do artigo 8.º». Read literally, a private entity that produces topographic
  cartography «destinada ao uso exclusivo da entidade produtora» still owes a mera comunicação
  prévia, and commits an offence without it, but has nowhere to file it. If n.º 10 exempts from
  the communication itself, it owes nothing and there is no gap; n.º 7 supports this, since it
  lets the activities of n.º 1 be exercised «sem prejuízo do disposto no n.º 10». The readings
  differ exactly on the n.º 10 activities of non-public producers in the n.º 1 domains.

## Notes (not findings)
* art. 17 n.º 3 has a stray "e" ("até (euro) 2 000, e no caso de pessoa singular"); harmless.
* art. 15-A n.º 6 allows renewal only of *homologated* cartography; official cartography older than
  the n.º 5 limits has no renewal route (it must be re-edited). Policy, not a gap.
* art. 15-A n.ºs 7–8 exempt the listed dynamics only from n.º 5 (age), not from n.º 4 (updated) or
  n.º 9 (accuracy) — `exempt_only_from_age`.
* art. 16 n.º 1 still names the IGP (now DGT, as n.º 3 says); art. 3 n.º 4, art. 15 n.ºs 3–4 revoked.

## Left out
Purely organisational parts (art. 3 n.ºs 5, 8, 9, 12, 13; art. 8 n.ºs 4–6, 8; art. 15
n.ºs 8, 10; art. 16 n.ºs 1–4; art. 17 n.ºs 6–7).
-/

namespace Law.Acts.DL_193_1995.P007

open Law

/-! ## Art. 3 -/

inductive CartoKind
  | topoVector | topoImage | hydrographic | thematic
  deriving DecidableEq, Repr

structure Carto where
  kind : CartoKind
  /-- produced under art. 2 n.º 1 (by the State's competent bodies) -/
  producedUnderArt2n1 : Bool
  /-- recognised under art. 15 as meeting the technical norms -/
  recognisedArt15 : Bool
  /-- registered in the Registo Nacional de Dados Geográficos -/
  registered : Bool
  /-- scale denominator (1:N) -/
  scaleDen : Nat
  deriving Repr

/-- Source: DL 193/1995 [corpo] art. 3 n.º 1 (vigor 2019-08-31). Official = produced under art. 2 n.º 1. -/
def isOfficial (c : Carto) : Bool := c.producedUnderArt2n1

/-- Source: DL 193/1995 [corpo] art. 3 n.º 2 (vigor 2019-08-31). Homologated = topographic/hydrographic
(n.º 2) or thematic (n.º 3) cartography recognised under art. 15. -/
def isHomologated (c : Carto) : Bool := c.recognisedArt15

/-- Source: DL 193/1995 [corpo] art. 3 n.º 6 (vigor 2019-08-31). Public bodies and concessionaires may use
only official cartography or, in its absence, homologated cartography, provided it is registered. -/
def publicBodyMayUse (c : Carto) (officialAvailable : Bool) : Bool :=
  c.registered && (isOfficial c || (isHomologated c && !officialAvailable))

/-- Source: DL 193/1995 [corpo] art. 3 n.º 7 (vigor 2019-08-31). Thematic cartography: the topographic or
hydrographic base used must be official or homologated. -/
def thematicBaseOk (base : Carto) : Bool :=
  base.kind != .thematic && (isOfficial base || isHomologated base)

/-- Source: DL 193/1995 [corpo] art. 3 n.º 10 (vigor 2019-08-31). Topographic vector/image cartography,
official or homologated, at scale 1:10 000 or larger, integrates the BDNC. -/
def integratesBDNC (c : Carto) : Bool :=
  (c.kind == .topoVector || c.kind == .topoImage) && (isOfficial c || isHomologated c)
    && c.scaleDen ≤ 10000

/-- Source: DL 193/1995 [corpo] art. 3 n.º 11 (vigor 2019-08-31). Cartography acquired with national or EU
public funding is compulsorily of public access. -/
def mustBePublicAccess (publiclyFunded : Bool) : Bool := publiclyFunded

/-- An unregistered map can never be used by a public body, whatever its status. -/
theorem unregistered_never_usable (c : Carto) (oa : Bool) (h : c.registered = false) :
    publicBodyMayUse c oa = false := by simp [publicBodyMayUse, h]

/-- When registered official cartography exists, a merely homologated map is barred. -/
theorem homologated_barred_when_official (c : Carto) (h : isOfficial c = false) :
    publicBodyMayUse c true = false := by simp [publicBodyMayUse, h]

/-! ## Art. 8 -/

inductive Domain
  | topoVector | topoImage | hydrographic | aerialCoverage | other
  deriving DecidableEq, Repr

structure Activity where
  domain : Domain
  /-- the producer is a legally competent public body -/
  competentPublic : Bool
  /-- n.º 10 a): printing and sale of publications with cartographic content -/
  printingOrSale : Bool
  /-- n.º 10 b): cartography for the producer's exclusive use -/
  exclusiveOwnUse : Bool
  deriving Repr

def inN1Domain : Domain → Bool
  | .other => false
  | _ => true

/-- Source: DL 193/1995 [corpo] art. 8 n.º 10 (vigor 2019-08-31). Activities excepted from n.ºs 2 and 3. -/
def n10Excepted (a : Activity) : Bool := a.printingOrSale || a.exclusiveOwnUse

/-- Source: DL 193/1995 [corpo] art. 8 n.º 1 (vigor 2019-08-31). Literal reading: the duty of mera
comunicação prévia binds every non-public producer in the listed domains (n.º 10 does not touch n.º 1). -/
def needsMCPLiteral (a : Activity) : Bool := inN1Domain a.domain && !a.competentPublic

/-- Source: DL 193/1995 [corpo] art. 8 n.º 10 (vigor 2019-08-31). Purposive reading: the n.º 10 activities
need no communication at all. -/
def needsMCPPurposive (a : Activity) : Bool := needsMCPLiteral a && !n10Excepted a

inductive Authority
  | DGT | IH | regional | thematicBody
  deriving DecidableEq, Repr

/-- Source: DL 193/1995 [corpo] art. 8 n.º 2 (vigor 2019-08-31). Where the communication is filed (DGT;
IH for hydrographic, n.º 3); `none` when n.ºs 2–3 do not apply (n.º 10) or the domain is outside n.º 1. -/
def filingAuthority (a : Activity) : Option Authority :=
  if n10Excepted a || !inN1Domain a.domain then none
  else if a.domain == .hydrographic then some .IH else some .DGT

/-- Source: DL 193/1995 [corpo] art. 8 n.º 7 (vigor 2019-08-31). The activity may be exercised for 5 years
after payment of the fee. -/
def mayExercise (feePaid t : Date) : Bool :=
  decide (feePaid ≤ t) && decide (t.key < feePaid.key + 5 * 10000)

/-- Source: DL 193/1995 [corpo] art. 8 n.º 9 (vigor 2019-08-31). Cessation must be communicated within 60
days; last day of the period. -/
def cessationNoticeDeadline (ceased : Date) : Date := ceased.addDays 60

/-- **Finding (depends on the reading).** Read literally, an excepted non-public producer must
communicate but has nowhere to file (n.ºs 2–3 do not apply to it). If n.º 10 exempts from the
communication, nothing is owed. -/
theorem art8_literal_own_use_still_needs_mcp :
    let a : Activity := ⟨.topoVector, false, false, true⟩
    needsMCPLiteral a = true ∧ filingAuthority a = none ∧ needsMCPPurposive a = false := by
  decide

/-- The two readings of n.º 10 differ exactly on excepted, non-public activities in the n.º 1 domains. -/
theorem art8_n10_readings_differ (a : Activity) :
    needsMCPLiteral a ≠ needsMCPPurposive a ↔
      (inN1Domain a.domain = true ∧ a.competentPublic = false ∧ n10Excepted a = true) := by
  cases a with
  | mk d c p o => cases d <;> cases c <;> cases p <;> cases o <;> decide

/-- Whenever a communication is due under the purposive reading, a filing authority exists. -/
theorem purposive_always_has_channel (a : Activity) (h : needsMCPPurposive a = true) :
    (filingAuthority a).isSome = true := by
  cases a with
  | mk d c p o =>
    cases d <;> cases c <;> cases p <;> cases o <;> simp_all [needsMCPPurposive, needsMCPLiteral,
      n10Excepted, inN1Domain, filingAuthority]

/-! ## Art. 15 -/

/-- Source: DL 193/1995 [corpo] art. 15 n.º 1 (vigor 2019-08-31). Homologation is required for public use of
cartography produced by non-competent entities, and (n.º 2) for topographic cartography updated by
municipalities under art. 2 n.º 11. -/
def homologationRequired (forPublicUse competentPublic municipalUpdate : Bool) : Bool :=
  (forPublicUse && !competentPublic) || municipalUpdate

/-- Source: DL 193/1995 [corpo] art. 15 n.º 5 (vigor 2019-08-31). Authority to which homologation is
requested: DGT or the regional administration (topographic), IH (hydrographic), the thematic body (n.º 6). -/
def homologationAuthority (k : CartoKind) (autonomousRegion : Bool) : Authority :=
  match k with
  | .topoVector | .topoImage => if autonomousRegion then .regional else .DGT
  | .hydrographic => .IH
  | .thematic => .thematicBody

/-- Source: DL 193/1995 [corpo] art. 15 n.º 7 (vigor 2019-08-31). Homologation is decided within 90 days. -/
def homologationDecisionDeadline (requested : Date) : Date := requested.addDays 90

/-- Source: DL 193/1995 [corpo] art. 15 n.º 9 (vigor 2019-08-31). A refusal requires a prior hearing of the
interested parties (CPA). -/
def refusalLawful (priorHearingHeld : Bool) : Bool := priorHearingHeld

/-! ## Art. 15-A -/

inductive Plan
  | diretor | urbanizacao | pormenor | programa
  deriving DecidableEq, Repr

inductive Format
  | vector | imageCompleted | imageBare
  deriving DecidableEq, Repr

inductive Dynamic
  | elaboration | revision | alteration | alterationUnder2ha | adaptation | simplified
  | materialCorrection | preventiveMeasures | rerae
  deriving DecidableEq, Repr

/-- Source: DL 193/1995 [corpo] art. 15-A n.º 2 (vigor 2019-08-31). Format allowed: PDM/PU vector or image
completed by vector oro-hydrographic, road/rail and toponymic data; PP only vector (n.º 3). -/
def formatOk : Plan → Format → Bool
  | .pormenor, f => f == .vector
  | .diretor, f | .urbanizacao, f => f != .imageBare
  | .programa, _ => true

/-- Source: DL 193/1995 [corpo] art. 15-A n.º 5 (vigor 2019-08-31). Maximum age (years, exclusive) of the
edition or homologation date at the deliberation date: 5 for PD, 3 for PU and PP. -/
def maxAgeYears : Plan → Option Nat
  | .diretor => some 5
  | .urbanizacao | .pormenor => some 3
  | .programa => none

def youngerThan (years : Nat) (edition deliberation : Date) : Bool :=
  decide (deliberation.key < edition.key + years * 10000)

/-- Source: DL 193/1995 [corpo] art. 15-A n.º 7 (vigor 2019-08-31). Dynamics exempt from n.º 5 (also
RERAE alterations, n.º 8). -/
def exemptFromAge : Dynamic → Bool
  | .alterationUnder2ha | .adaptation | .simplified | .materialCorrection
  | .preventiveMeasures | .rerae => true
  | _ => false

/-- Source: DL 193/1995 [corpo] art. 15-A n.º 9 (vigor 2019-08-31). Positional accuracy bounds in mm
(planimetry, altimetry): PD 5 m, PU 2 m, PP 0,30 m / 0,40 m. -/
def accuracyBound : Plan → Option (Nat × Nat)
  | .diretor => some (5000, 5000)
  | .urbanizacao => some (2000, 2000)
  | .pormenor => some (300, 400)
  | .programa => none

def accuracyOk (p : Plan) (planErr altErr : Nat) : Bool :=
  match accuracyBound p with
  | some (bp, ba) => decide (planErr ≤ bp) && decide (altErr ≤ ba)
  | none => true

structure PlanCarto where
  officialOrHomologated : Bool
  format : Format
  updated : Bool
  edition : Date
  planErr : Nat
  altErr : Nat
  deriving Repr

/-- Source: DL 193/1995 [corpo] art. 15-A n.º 1 (vigor 2019-08-31). Whole compliance test for the
cartography of a plan (n.ºs 1–5, 7–9); for programmes n.º 1 applies "quando aplicável" (input). -/
def planCartoOk (p : Plan) (d : Dynamic) (c : PlanCarto) (deliberation : Date)
    (programmeNeedsOfficial : Bool := true) : Bool :=
  let baseOk := if p == .programa then (!programmeNeedsOfficial || c.officialOrHomologated)
                else c.officialOrHomologated
  let ageOk := match maxAgeYears p with
    | some y => exemptFromAge d || youngerThan y c.edition deliberation
    | none => true
  baseOk && formatOk p c.format && c.updated && ageOk && accuracyOk p c.planErr c.altErr

/-- Source: DL 193/1995 [corpo] art. 15-A n.º 6 (vigor 2019-08-31). Renewal of the homologation may be
requested when homologated cartography fails n.º 5 but is still up to date. -/
def mayRequestRenewal (homologated failsAge stillUpdated : Bool) : Bool :=
  homologated && failsAge && stillUpdated

/-- Accuracy is nested: PP ⇒ PU ⇒ PD. -/
theorem accuracy_nested (e a : Nat) :
    (accuracyOk .pormenor e a = true → accuracyOk .urbanizacao e a = true) ∧
    (accuracyOk .urbanizacao e a = true → accuracyOk .diretor e a = true) := by
  simp [accuracyOk, accuracyBound]; omega

/-- A PP never accepts image cartography, even completed. -/
theorem pormenor_vector_only (d : Dynamic) (c : PlanCarto) (t : Date) (h : c.format ≠ .vector) :
    planCartoOk .pormenor d c t = false := by
  cases hf : c.format <;> simp_all [planCartoOk, formatOk]

/-- The n.ºs 7–8 exemptions lift only the age limit: an exempted alteration with stale-dated but
otherwise compliant cartography passes, while too coarse accuracy still fails. -/
theorem exempt_only_from_age :
    let old : PlanCarto := ⟨true, .vector, true, ⟨2000, 1, 1⟩, 300, 400⟩
    let coarse : PlanCarto := ⟨true, .vector, true, ⟨2000, 1, 1⟩, 301, 400⟩
    planCartoOk .pormenor .adaptation old ⟨2024, 1, 1⟩ = true ∧
    planCartoOk .pormenor .revision old ⟨2024, 1, 1⟩ = false ∧
    planCartoOk .pormenor .adaptation coarse ⟨2024, 1, 1⟩ = false := by
  decide

/-! ## Art. 16 -/

/-- Source: DL 193/1995 [corpo] art. 16 n.º 5 (vigor 2019-08-31). Archive retention: at least 10 years, or a
longer period set by another rule; technical data kept for the same period (n.º 6). -/
def retentionYears (otherRule : Option Nat) : Nat :=
  match otherRule with
  | some y => max 10 y
  | none => 10

/-- Source: DL 193/1995 [corpo] art. 16 n.º 7 (vigor 2019-08-31). Elements must be handed over whenever
the inspecting entity asks, while within the retention period. -/
def mustHandOver (requested : Bool) (yearsSinceWork : Nat) (otherRule : Option Nat) : Bool :=
  requested && decide (yearsSinceWork < retentionYears otherRule)

theorem retention_at_least_10 (o : Option Nat) : 10 ≤ retentionYears o := by
  cases o <;> simp [retentionYears]; omega

/-! ## Art. 17 -/

inductive Offence
  | a | b | c | d | e | f | g | h | i
  deriving DecidableEq, Repr

inductive Person
  | singular | coletiva
  deriving DecidableEq, Repr

/-- Source: DL 193/1995 [corpo] art. 17 n.º 2 (vigor 2019-08-31). Frame (cents) of n.º 2 for e); n.º 3 for
a), b), d), f), g); n.º 4 for c), h), i). -/
def frame : Offence → Person → Cents × Cents
  | .e, .singular => (60000, 370000)
  | .e, .coletiva => (500000, 4480000)
  | .a, .singular | .b, .singular | .d, .singular | .f, .singular | .g, .singular => (30000, 200000)
  | .a, .coletiva | .b, .coletiva | .d, .coletiva | .f, .coletiva | .g, .coletiva => (300000, 2000000)
  | .c, .singular | .h, .singular | .i, .singular => (20000, 150000)
  | .c, .coletiva | .h, .coletiva | .i, .coletiva => (200000, 1500000)

/-- Source: DL 433/1982 [corpo] art. 17 n.º 4 (vigor 2002-01-01). If the law does not distinguish dolo from
negligence in the maximum, negligence is punished up to half of it. -/
def negligenceMax (m : Cents) : Cents := m / 2

/-- Source: DL 193/1995 [corpo] art. 17 n.º 5 (vigor 2019-08-31). Attempt and negligence are punishable;
the applicable frame (negligence capped by RGCO art. 17 n.º 4). -/
def applicableFrame (o : Offence) (p : Person) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) := frame o p
  if negligent then (lo, negligenceMax hi) else (lo, hi)

/-- Source: DL 193/1995 [corpo] art. 17 n.º 8 (vigor 2019-08-31). Proceeds: 60 % State, 40 % applying
entity (milli-percent rates). -/
def stateShare : Rate := 60000
def entityShare : Rate := 40000

def coimaLawful (o : Offence) (p : Person) (negligent : Bool) (x : Cents) : Bool :=
  let (lo, hi) := applicableFrame o p negligent
  decide (lo ≤ x) && decide (x ≤ hi)

/-- In every frame the singular maximum is below the coletiva minimum (no overlap). -/
theorem singular_below_coletiva (o : Offence) :
    (frame o .singular).2 < (frame o .coletiva).1 := by
  cases o <;> decide

/-- Negligent frames stay non-empty: half the maximum still exceeds the minimum, in every cell. -/
theorem negligent_frame_nonempty (o : Offence) (p : Person) :
    (applicableFrame o p true).1 < (applicableFrame o p true).2 := by
  cases o <;> cases p <;> decide

/-- Breach of art. 3 n.º 6 (c) is fined less than breach of art. 3 n.º 7 (b), and both less than e). -/
theorem frames_ordered (p : Person) :
    (frame .c p).2 < (frame .b p).2 ∧ (frame .b p).2 < (frame .e p).2 := by
  cases p <;> decide

theorem shares_total : stateShare + entityShare = 100000 := by decide

end Law.Acts.DL_193_1995.P007
