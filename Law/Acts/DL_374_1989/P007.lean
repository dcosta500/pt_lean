import Law.Common
import Law.Prazos.Counting

/-!
# DL 374/89 (natural gas: import, transport and distribution), corpo, batch 007

## Articles formalized
* 1: scope; the operations of the import/transport activity (n.º 2) and of the distribution activity (n.º 3);
  pressure classes alta (> 20 bar), média (≤ 20 and > 4 bar), baixa (≤ 4 bar) of n.º 5.
* 5: construction/maintenance costs borne by the concessionaire; mandatory civil-liability insurance with a
  minimum guarantee fixed by portaria "até 31 de Janeiro de cada ano civil".
* 7: concession duration ≤ 40 years from publication of the granting act; renewal conditions (n.º 3).
* 10: easement restrictions by pipeline tier (ploughing deeper than 50 cm, planting, building, within strips of
  2 / 5 / 10 m for alta pressão, halved for média, 1 m for baixa) and the 36 m cap on temporary occupation.
* 11-D: who may apply for an autonomous local network licence, the presumption of n.º 3, the grant condition of
  n.º 1, and the transitional operation of n.os 4-6.
* 11-E: licence duration ≤ 20 years.
* 11-I: filling-station licences (regime, documents for public-service regime, grant, 10 years + successive
  5-year extensions, and the application of art. 11-J n.os 4 and 5 by n.º 6).
* 11-J: private distribution licences (conditions, no reversion, removal within six months, exception of n.º 6).
* 14: reinstatement, single reinstatement operation (n.º 3), urgent repairs without prior licence and the
  three-working-day communication (n.os 4-5), emergency measures (n.os 6-7).

## Modelling choices and readings
* Pressures in millibar, distances in centimetres, durations in whole years, dates as `Law.Date`.
* Strips "numa faixa de X m para cada lado do eixo" are read inclusively (distance from the axis ≤ X).
* 10 n.º 4 b) II): the média-pressão construction distance is fixed by the safety regulation; it is a parameter
  `medBuild`. 10 n.º 4 c) reduces I)-III) to 1 m for baixa pressão; the 50 cm ploughing depth is kept.
  Halving the 2 m ploughing strip gives exactly the 1 m of baixa pressão (`plough_media_eq_baixa`). If the
  regulation set a média construction distance below 1 m, baixa pressão would be more restricted than média
  (`build_inversion_if_regulation_below_1m`); this depends on an outside regulation, so it is a note.
* 11-D n.º 2 b): the "pelo menos 50 %" concerns the SGPS's holding in the concessionaires; n.º 3 "maioritária"
  concerns the concessionaire/SGPS holding in the candidate (> 50 %). A candidate held at exactly 50 % gets no
  presumption (`no_presumption_at_50`). The presumption ("presume-se") is rebuttable: input `rebutted`.
* 11-D n.º 6: "exploração pela entidade diferente da concessionária" needs the reasoned request of n.º 5 and
  the minister's prior authorization.
* 11-I n.º 5: extensions are unbounded in number, so a filling-station licence can last longer than the 20-year
  cap on local networks (11-E) and even the 40-year cap on concessions (art. 7) (`filling_unbounded`,
  `filling_exceeds_concession_cap`). Policy choice, not a finding.
* 11-I n.º 6 applies 11-J n.os 4 and 5 but not n.º 6 (no removal if the installations pass to a concessionaire or
  local-network licensee). Literally the removal duty then survives such a transfer for filling stations; "com
  as devidas adaptações" may cover it (`filling_removal_readings_differ`). Note, not a finding.
* 11-J n.º 5 and 11-I: six months counted with CC art. 279 c) (`Law.Prazos.addMonths`) from the extinction date.
* 14 n.º 5: "comunicá-las ... no prazo máximo de três dias úteis" does not say from when; the trigger day is an
  input (the repair date is the natural reading). Working days = `Law.Prazos.Cal.biz`.
* 1: n.º 5 defines média pressão but neither n.º 2 nor n.º 3 names it (transport is via the alta-pressão network,
  distribution supplies baixa pressão); art. 10 n.º 4 b) nevertheless regulates média-pressão pipelines. Gap in the
  scope wording, harmless: note.

## Findings
None.

## Left out
* Art. 7 n.º 2 (harmonization of durations, discretionary), 10 n.os 1-3 (content of the easement, technical depth
  by regulation), 11-D n.º 7 (portaria content), 11-I n.º 4 competence, 11-J n.º 2 competence and n.º 3 (reference
  to 11-F/11-G, not read), 14 n.º 1 (regulation) are organisational or referential.
-/

namespace Law.Acts.DL_374_1989.P007

open Law

/-! ## Art. 1 -/

/-- Source: DL 374/1989 [corpo] art. 1 n.º 5 (vigor 2000-02-13). Pressure classes; pressure in millibar
(alta > 20 bar, média ≤ 20 and > 4 bar, baixa ≤ 4 bar). -/
inductive PressureClass | alta | media | baixa
  deriving DecidableEq, Repr

/-- Source: DL 374/1989 [corpo] art. 1 n.º 5 a)-c) (vigor 2000-02-13). Classification of a service pressure
given in millibar. -/
def pressureClass (mbar : Nat) : PressureClass :=
  if mbar > 20000 then .alta else if mbar > 4000 then .media else .baixa

theorem pressureClass_spec (p : Nat) :
    (pressureClass p = .alta ↔ 20000 < p) ∧
    (pressureClass p = .media ↔ 4000 < p ∧ p ≤ 20000) ∧
    (pressureClass p = .baixa ↔ p ≤ 4000) := by
  unfold pressureClass
  by_cases h1 : p > 20000 <;> by_cases h2 : p > 4000 <;> simp [h1, h2] <;> omega

/-- Operations named in art. 1 n.os 2 and 3. -/
inductive Op
  | supplyAndPlacement          -- n.º 2 a)
  | receptionStorageTreatmentRegas  -- n.º 2 b), n.º 3 a)
  | highPressureOrOtherTransport  -- n.º 2 c)
  | supplyToDistributorsAndDirectConsumers -- n.º 2 d)
  | lowPressureRegionalNetwork  -- n.º 3 b) i)
  | lowPressureAutonomousLocalNetwork -- n.º 3 b) ii)
  | lowPressureFillingStation   -- n.º 3 b) iii)
  deriving DecidableEq, Repr

/-- Source: DL 374/1989 [corpo] art. 1 n.º 2 (vigor 2000-02-13). Operations of the import and transport
activity. -/
def inImportTransport : Op → Bool
  | .supplyAndPlacement | .receptionStorageTreatmentRegas | .highPressureOrOtherTransport
  | .supplyToDistributorsAndDirectConsumers => true
  | _ => false

/-- Source: DL 374/1989 [corpo] art. 1 n.º 3 (vigor 2000-02-13). Operations of the distribution activity. -/
def inDistribution : Op → Bool
  | .receptionStorageTreatmentRegas | .lowPressureRegionalNetwork | .lowPressureAutonomousLocalNetwork
  | .lowPressureFillingStation => true
  | _ => false

/-- The two activities overlap exactly on reception, storage, treatment and regasification. -/
theorem activities_overlap (o : Op) :
    (inImportTransport o && inDistribution o) = true ↔ o = .receptionStorageTreatmentRegas := by
  cases o <;> decide

/-! ## Art. 5 -/

/-- Source: DL 374/1989 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Who bears the cost of construction,
maintenance and repair of installations in the concessionaire's projects. -/
inductive Party | concessionaire | state
  deriving DecidableEq, Repr

/-- Source: DL 374/1989 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Costs of works in the concessionaire's
projects are borne by the concessionaire. -/
def worksCostBearer (_inConcessionaireProject : Bool) : Party := .concessionaire

/-- Source: DL 374/1989 [corpo] art. 5 n.os 2-3 (vigor 1900-01-01). The concessionaire complies when it holds
a civil-liability policy whose guarantee is at least the minimum fixed by portaria (parameter). -/
def insuranceCompliant (hasPolicy : Bool) (guarantee minimum : Cents) : Prop :=
  hasPolicy = true ∧ minimum ≤ guarantee

/-- Source: DL 374/1989 [corpo] art. 5 n.º 3 (vigor 1900-01-01). The portaria fixing the minimum guarantee for
year `y` is due by 31 January of that year. -/
def minimumPortariaOnTime (y : Nat) (published : Date) : Prop :=
  published ≤ ⟨y, 1, 31⟩

/-! ## Art. 7 -/

/-- Source: DL 374/1989 [corpo] art. 7 n.º 1 (vigor 1900-01-01). A concession's term may not end later than
40 years after publication of the granting act. -/
def concessionTermValid (publication termEnd : Date) : Prop :=
  termEnd ≤ Law.Prazos.addMonths publication (40 * 12)

/-- Source: DL 374/1989 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Renewal possible only if justified by the
public interest and the concessionaire is complying with the concession contract. -/
def renewable (publicInterest complying : Bool) : Bool := publicInterest && complying

/-! ## Art. 10 -/

/-- Pipeline tier of art. 10 n.º 4: a) 1.º escalão / alta pressão, b) 2.º escalão / média pressão,
c) baixa-pressão distribution network. -/
inductive Tier | alta | media | baixa
  deriving DecidableEq, Repr

/-- Source: DL 374/1989 [corpo] art. 10 n.º 4 a) I) (vigor 2000-02-13). Maximum ploughing/digging depth
inside the strip: 50 cm. -/
def maxDigDepthCm : Nat := 50

/-- Source: DL 374/1989 [corpo] art. 10 n.º 4 a) I), b) I), c) (vigor 2000-02-13). Half-width of the
no-deep-ploughing strip, cm: 2 m, halved for média, 1 m for baixa. -/
def ploughStripCm : Tier → Nat
  | .alta => 200 | .media => 200 / 2 | .baixa => 100

/-- Source: DL 374/1989 [corpo] art. 10 n.º 4 a) II), b) I), c) (vigor 2000-02-13). Half-width of the
no-planting strip, cm: 5 m, halved for média, 1 m for baixa. -/
def plantStripCm : Tier → Nat
  | .alta => 500 | .media => 500 / 2 | .baixa => 100

/-- Source: DL 374/1989 [corpo] art. 10 n.º 4 a) III), b) II), c) (vigor 2000-02-13). Half-width of the
no-construction strip, cm: 10 m; for média fixed by the safety regulation (`medBuild`); 1 m for baixa. -/
def buildStripCm (medBuild : Nat) : Tier → Nat
  | .alta => 1000 | .media => medBuild | .baixa => 100

/-- Activities restricted by art. 10 n.º 4. -/
inductive Activity
  | dig (depthCm : Nat)
  | plant
  | build
  deriving DecidableEq, Repr

/-- Source: DL 374/1989 [corpo] art. 10 n.º 4 a)-c) (vigor 2000-02-13). Whether an activity at distance
`distCm` from the pipeline axis is prohibited (temporary constructions included). -/
def prohibited (medBuild : Nat) (t : Tier) (a : Activity) (distCm : Nat) : Bool :=
  match a with
  | .dig d => decide (maxDigDepthCm < d) && decide (distCm ≤ ploughStripCm t)
  | .plant => decide (distCm ≤ plantStripCm t)
  | .build => decide (distCm ≤ buildStripCm medBuild t)

/-- Source: DL 374/1989 [corpo] art. 10 n.º 5 (vigor 2000-02-13). Temporary occupation for material deposits
may not exceed 36 m of width. -/
def tempOccupationValid (widthCm : Nat) : Bool := widthCm ≤ 3600

/-- Halving the 2 m alta strip gives exactly the 1 m of baixa pressão: média and baixa coincide for digging. -/
theorem plough_media_eq_baixa (mb d x : Nat) :
    prohibited mb .media (.dig d) x = prohibited mb .baixa (.dig d) x := rfl

/-- Digging and planting restrictions are nested alta ⊇ média ⊇ baixa. -/
theorem nested_dig_plant (mb x d : Nat) :
    (prohibited mb .baixa (.dig d) x = true → prohibited mb .media (.dig d) x = true) ∧
    (prohibited mb .media (.dig d) x = true → prohibited mb .alta (.dig d) x = true) ∧
    (prohibited mb .baixa .plant x = true → prohibited mb .media .plant x = true) ∧
    (prohibited mb .media .plant x = true → prohibited mb .alta .plant x = true) := by
  simp [prohibited, ploughStripCm, plantStripCm]; omega

/-- Shallow work (≤ 50 cm) is never restricted, whatever the tier and distance. -/
theorem shallow_dig_free (mb : Nat) (t : Tier) (d x : Nat) (h : d ≤ 50) :
    prohibited mb t (.dig d) x = false := by
  simp [prohibited, maxDigDepthCm]; omega

/-- If the safety regulation fixed the média construction distance below 1 m, a point would be closed to
building next to a baixa-pressão network but open next to a média-pressão pipeline. -/
theorem build_inversion_if_regulation_below_1m (mb : Nat) (h : mb < 100) :
    prohibited mb .baixa .build 100 = true ∧ prohibited mb .media .build 100 = false := by
  simp [prohibited, buildStripCm]; omega

/-! ## Art. 11-D -/

/-- Facts about a candidate for an autonomous local network licence (art. 11-D). Stakes in basis points
(10000 = 100 %). -/
structure Candidate where
  isCompany : Bool
  /-- n.º 2 a): participated by the import and transport concessionaire. -/
  heldByTransportConcessionaire : Bool
  /-- n.º 2 b) first case: participated by a natural-gas concessionaire. -/
  heldByGasConcessionaire : Bool
  /-- n.º 2 b) second case: participated by an SGPS ... -/
  heldBySgps : Bool
  /-- ... whose holding in the concessionaires is `sgpsStakeInConcessionairesBp`. -/
  sgpsStakeInConcessionairesBp : Nat
  /-- n.º 3: holding of the concessionaire / SGPS in the candidate. -/
  parentStakeBp : Nat
  /-- n.º 1 / n.º 2 c): proven technical, financial and management capacity and experience. -/
  provenCapacity : Bool
  /-- n.º 1: real adaptation and interest in the public service. -/
  realInterest : Bool
  /-- the n.º 3 presumption is rebutted on the facts. -/
  rebutted : Bool

/-- Source: DL 374/1989 [corpo] art. 11-D n.º 2 a), b) (vigor 1900-01-01). Candidate in categories a) or b). -/
def groupCandidate (c : Candidate) : Bool :=
  c.heldByTransportConcessionaire || c.heldByGasConcessionaire ||
    (c.heldBySgps && decide (5000 ≤ c.sgpsStakeInConcessionairesBp))

/-- Source: DL 374/1989 [corpo] art. 11-D n.º 2 (vigor 1900-01-01). Who may apply: companies in a), b) or c). -/
def mayApply (c : Candidate) : Bool :=
  c.isCompany && (groupCandidate c || c.provenCapacity)

/-- Source: DL 374/1989 [corpo] art. 11-D n.º 3 (vigor 1900-01-01). Presumption of experience and capacity for
a)/b) candidates when the parent's holding is a majority (> 50 %). -/
def presumedCapable (c : Candidate) : Bool :=
  groupCandidate c && decide (5000 < c.parentStakeBp)

/-- Source: DL 374/1989 [corpo] art. 11-D n.os 1, 3 (vigor 1900-01-01). Licence may be granted: eligible,
experience and capacity proven or presumed (and not rebutted), and real interest shown. -/
def licenceGrantable (c : Candidate) : Bool :=
  mayApply c && (c.provenCapacity || (presumedCapable c && !c.rebutted)) && c.realInterest

theorem no_presumption_at_50 (c : Candidate) (h : c.parentStakeBp = 5000) : presumedCapable c = false := by
  simp [presumedCapable, h]

/-- An SGPS holding exactly 50 % of the concessionaires qualifies its participated company under b). -/
theorem sgps_at_50_qualifies (c : Candidate) (h1 : c.heldBySgps = true)
    (h2 : c.sgpsStakeInConcessionairesBp = 5000) : groupCandidate c = true := by
  simp [groupCandidate, h1, h2]

/-- Who runs a transitional autonomous network ordered under art. 11-D n.º 4. -/
inductive Runner | concessionaireDirectly | otherUnderItsResponsibility
  deriving DecidableEq, Repr

/-- Source: DL 374/1989 [corpo] art. 11-D n.os 4-6 (vigor 1900-01-01). Transitional operation is lawful when
ordered by the minister in the public interest; operation by another entity needs a reasoned request and prior
ministerial authorization. -/
def transitionalOperationLawful (ordered : Bool) (r : Runner) (reasonedRequest priorAuthorization : Bool) :
    Bool :=
  ordered && match r with
    | .concessionaireDirectly => true
    | .otherUnderItsResponsibility => reasonedRequest && priorAuthorization

/-! ## Art. 11-E -/

/-- Source: DL 374/1989 [corpo] art. 11-E (vigor 1900-01-01). Autonomous local network licence: at most
20 years. -/
def localNetworkDurationValid (years : Nat) : Bool := years ≤ 20

/-! ## Art. 11-I -/

/-- Source: DL 374/1989 [corpo] art. 11-I n.º 2 (vigor 2000-02-13). Public-service regime if the station
supplies the general public, private regime if it supplies the holder's own vehicles. -/
inductive Regime | publicService | privative
  deriving DecidableEq, Repr

/-- Source: DL 374/1989 [corpo] art. 11-I n.º 2 (vigor 2000-02-13). -/
def fillingRegime (suppliesGeneralPublic : Bool) : Regime :=
  if suppliesGeneralPublic then .publicService else .privative

/-- Source: DL 374/1989 [corpo] art. 11-I n.os 1, 3, 4 (vigor 2000-02-13). Filling-station licence grantable:
technical and financial capacity, strict compliance with the technical regulation, and, for the public-service
regime, title to the land, municipal authorization and any other authorization required. -/
def fillingGrantable (r : Regime) (capacity regulationCompliant landTitle municipalAuth
    otherAuthRequired otherAuth : Bool) : Bool :=
  capacity && regulationCompliant &&
    (r != .publicService || (landTitle && municipalAuth && (!otherAuthRequired || otherAuth)))

/-- Source: DL 374/1989 [corpo] art. 11-I n.º 5 (vigor 2000-02-13). Total duration after `k` extensions:
10 years + 5 years per extension. -/
def fillingDuration (k : Nat) : Nat := 10 + 5 * k

/-- The reachable durations are exactly 10, 15, 20, ... years. -/
theorem fillingDuration_reachable (y : Nat) :
    (∃ k, fillingDuration k = y) ↔ 10 ≤ y ∧ (y - 10) % 5 = 0 := by
  constructor
  · rintro ⟨k, rfl⟩; unfold fillingDuration; omega
  · rintro ⟨h1, h2⟩; exact ⟨(y - 10) / 5, by unfold fillingDuration; omega⟩

/-- No ceiling on the number of extensions: durations are unbounded. -/
theorem filling_unbounded (N : Nat) : ∃ k, N < fillingDuration k :=
  ⟨N, by unfold fillingDuration; omega⟩

/-- Seven extensions (45 years) exceed both the 20-year cap of art. 11-E and the 40-year cap of art. 7. -/
theorem filling_exceeds_concession_cap :
    localNetworkDurationValid (fillingDuration 7) = false ∧ 40 < fillingDuration 7 := by decide

/-! ## Art. 11-J (and 11-I n.º 6) -/

/-- Source: DL 374/1989 [corpo] art. 11-J n.º 1 (vigor 2000-02-13). Private distribution licence: justified
interest, outside concession areas and public-service consumption poles, and submission to the licence
conditions and regulations. -/
def privateGrantable (justifiedInterest outsideConcessionAreas submits : Bool) : Bool :=
  justifiedInterest && outsideConcessionAreas && submits

/-- Source: DL 374/1989 [corpo] art. 11-J n.º 4 (vigor 2000-02-13). Installations do not revert to the State
on extinction, whatever the cause. -/
def revertsToState (_cause : Nat) : Bool := false

/-- Source: DL 374/1989 [corpo] art. 11-J n.º 5 (vigor 2000-02-13). Deadline for removing installations on the
public domain: six months from extinction. -/
def removalDeadline (extinction : Date) : Date := Law.Prazos.addMonths extinction 6

/-- Source: DL 374/1989 [corpo] art. 11-J n.os 5-6 (vigor 2000-02-13). The removal duty applies to installations
on the public domain unless they are transferred to a concessionaire or local-network licensee. -/
def privateRemovalRequired (onPublicDomain transferred : Bool) : Bool := onPublicDomain && !transferred

/-- Source: DL 374/1989 [corpo] art. 11-I n.º 6 (vigor 2000-02-13). Literal reading: only 11-J n.os 4 and 5
apply to filling stations, so the removal duty does not depend on a transfer. -/
def fillingRemovalRequiredLiteral (onPublicDomain _transferred : Bool) : Bool := onPublicDomain

/-- Source: DL 374/1989 [corpo] art. 11-I n.º 6 (vigor 2000-02-13). Adapted reading: the 11-J n.º 6 exception
carried over "com as devidas adaptações". -/
def fillingRemovalRequiredAdapted (onPublicDomain transferred : Bool) : Bool :=
  privateRemovalRequired onPublicDomain transferred

/-- Compliance: if removal is required, it is done by the deadline. -/
def removalCompliant (required : Bool) (extinction : Date) (removedOn : Option Date) : Prop :=
  required = true → ∃ r, removedOn = some r ∧ r ≤ removalDeadline extinction

/-- The two readings of 11-I n.º 6 differ exactly when public-domain installations are transferred. -/
theorem filling_removal_readings_differ (p t : Bool) :
    fillingRemovalRequiredLiteral p t ≠ fillingRemovalRequiredAdapted p t ↔ p = true ∧ t = true := by
  cases p <;> cases t <;> decide

example : removalDeadline ⟨2025, 8, 31⟩ = ⟨2026, 2, 28⟩ := by decide

/-! ## Art. 14 -/

/-- Source: DL 374/1989 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Reinstatement must be agreed as a single
operation when ground/pavement was lifted and other entities' works in the same place also need a final
reinstatement. -/
def singleReinstatementRequired (groundLifted concurrentWorksNeedReinstatement : Bool) : Bool :=
  groundLifted && concurrentWorksNeedReinstatement

/-- Source: DL 374/1989 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Urgent repairs (e.g. ruptures) need no prior
works licence. -/
def priorLicenceNeeded (urgent : Bool) : Bool := !urgent

/-- Source: DL 374/1989 [corpo] art. 14 n.º 5 (vigor 1900-01-01). Last day (day index) for communicating an
urgent repair: three working days after the trigger day `s`. -/
def communicationDeadline (C : Law.Prazos.Cal) (s : Nat) : Nat := Law.Prazos.addC C.biz s 3

/-- Source: DL 374/1989 [corpo] art. 14 n.os 4-5 (vigor 1900-01-01). An urgent repair is regular when it is
communicated by the deadline. -/
def urgentRepairRegular (C : Law.Prazos.Cal) (s communicatedOn : Nat) : Prop :=
  communicatedOn ≤ communicationDeadline C s

/-- Three working days are never fewer than three calendar days. -/
theorem communication_at_least_3 (C : Law.Prazos.Cal) (s : Nat) : s + 3 ≤ communicationDeadline C s :=
  Law.Prazos.addC_ge _ s 3

/-- Without holidays, a repair on Friday 2026-12-11 must be communicated by Wednesday 2026-12-16. -/
example : Law.Prazos.addC Law.Prazos.bizW (Date.toDays ⟨2026, 12, 11⟩) 3 = Date.toDays ⟨2026, 12, 16⟩ := by
  decide

end Law.Acts.DL_374_1989.P007
