import Law.Common
import Law.Civil.GeralObrigacoes

/-!
# DL 26852/1936 — Regulamento de licenças para instalações eléctricas, batch 013

## Articles formalized (all `[corpo]`)
3 (public-service licences need a concession; small-installation and expansion exceptions),
7 (types A / B / C of private installations), 9 (competence for type A, exceptions processed as type B,
exemptions from licence and vistoria), 12 (type B / C licensing), 16 (filing, copies, declarations,
qualification for the term of responsibility), 18 (instruction deadlines, consultations, tacit favourable
opinion, 60-day guia), 19 (15-day public display, costs on the distributor), 20 (claims, 10 days for câmaras,
deemed absence of claims), 25 (2-year completion, 2-year extension, consequences), 26 (claims window, stamped
paper, 15-day removal), 27 (installations exempt from establishment licence), 28 (works exempt from licence
and operation licence, 60-day communication), 32 (private licence request), 39 (completion deadlines for
private installations), 42 (operation responsibility), 43 (vistoria deadlines, tacit start of operation),
46 (30-day dispatch of the visa'd project), 50 (sharing of interference costs with the telegraph service),
52 (works by landowners, 3-day notice, 15-day / 3-month removal), 55 (indemnities, arbitrator costs ≤ 1/4),
56 (intimation timeline, 10 + 10 days), 58-A (60/40 split of coima proceeds), 59 (coima frames, doubling,
reincidence), 60 (coima for not complying with the art. 26 n.º 4 intimation).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Voltages in volts, power in VA / W as written
  (the statute mixes kW and kVA; we do not convert).
* Periods "de N dias" are counted as calendar days with `Date.addDays`; periods in months / years use
  art. 279.º c) of the Código Civil via `Law.Civil.GeralObrigacoes.addMonths` / `addYears`.
* Judgment conditions (força maior, "pequena importância", "não diminua a segurança", "estruturas importantes",
  "casos justificados", interference with roads / railways / rivers) are Bool inputs.
* Art. 9 n.º 1 a): "centrais termoeléctricas, fotovoltaicas, eólicas, de maré e outras que utilizem as energias
  renováveis de potência não superior a 100 kVA" has two readings: every thermal plant ≤ 100 kVA (`Art9Reading.broad`)
  or only renewable plants (`Art9Reading.renewableOnly`). Under the broad reading al. b) is redundant
  (`art9_b_redundant_under_broad`); the readings differ exactly on non-renewable thermal plants that are not for
  safety / emergency (`art9_readings_differ`).
* Art. 39: n.º 1 (types A/B crossing property or > 500 m: 1 year from the licence) is read as special with respect to
  n.º 2 (type B: 2 years from approval of the project); `art39_licensed_B_shorter` shows the licensed (larger)
  type B installation gets the shorter period.
* Art. 43 n.º 2: "nos trinta dias seguintes" — operation may start from day 31 after the request (doubled under n.º 4).
* Art. 59 n.º 3 doubles both bounds of the frame; n.º 5-6 multiply the *primitive* coima (as applied, including
  the n.º 3 doubling). No coima is stated beyond the second reincidence (seizure instead).
* Art. 50 § 3 and art. 55 § 2 shares are kept exact in thirds / quarters of a cent (the statute does not round).

## Notes (not findings)
* Art. 7: the types are not mutually exclusive — a permanent own-production installation also fed in medium voltage
  is both A and B (`art7_A_B_overlap`) — and not exhaustive: a temporary own-production installation not fed by a
  public network is in no type (`art7_temporary_unclassified`); art. 9 n.º 2 a) exempts such mobile sets anyway.
* Art. 16: n.º 3 and § 5 (and art. 26 n.os 2-4 and §§ 1-3) are near-duplicates: the 1976 numbered paragraphs sit
  next to the 1936 §§ in the consolidated DB text. Read as one rule each.
* Art. 16 § 2 thresholds (250 kW / 15 kV, execution) differ from art. 42 n.º 2 (250 kVA / 30 kV, operation):
  between 15 and 30 kV a montador may take operation responsibility though the project needs an electrical
  engineer (`art16_art42_thresholds_differ`). Different stages; not a conflict.
* Art. 18 n.º 9 shifts "os prazos referidos nos n.os 6 e 7"; n.º 8's office-dispatch period is n.º 7's, so it
  shifts with it. Encoded literally.
* Art. 20 n.º 2: the deemed absence of claims is read as covering claims routed through the câmara; claims sent
  directly to DGE under n.º 1 are not erased (literal reading would do so — noted, not claimed).
* Art. 27 n.º 1 d) "linhas aéreas de alta tensão, de tensão nominal não superior a 1 kV" — the class is empty if
  "alta tensão" means > 1 kV (outside this batch); j) cites art. 9 n.º 4, which is revoked. The 60 kV boundary is
  inclusive for overhead lines (c) but exclusive for underground lines (a) (`art27_60kV_overhead_not_underground`).
* Art. 43 n.º 5 speaks of "instalações de serviço particular de 2.ª categoria", a classification not used in
  art. 7 (types A/B/C); left as an input.
* Art. 60 sets only maxima; no minimum is stated (general regime outside the batch, parameter `min`).

## Findings
None.

## Left out
Procedural content without a decidable condition (who studies the project, contents of reports), art. 46 n.º 2
second sentence (cross-reference to art. 45), art. 56 § 3-4 criminal and possession consequences beyond the timeline.
-/

namespace Law.Acts.DL_26852_1936.P013

open Law
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-- `t + k` calendar days as a day number (for comparisons). -/
def dayNo (t : Date) : Nat := t.toDays

/-! ### Art. 3 — public-service licences -/

structure PublicInstallation where
  hasConcession : Bool          -- concession from the State or the municipality
  withinConcessionArea : Bool
  conformsToCaderno : Bool
  lowVoltage : Bool
  population : Nat              -- inhabitants of the locality
  consumers : Nat
  installedPowerW : Nat
  expansionOfAuthorized : Bool  -- expansion of an installation operating under a simple authorisation
  extendsToOtherLocalities : Bool
  altersOperatingConditions : Bool
  extendsContract : Bool
  deriving Repr

/-- Source: DL 26852/1936 [corpo] art. 3 § único a) (vigor 1900-01-01). Small LV installation: population < 500, ≤ 15 consumers, ≤ 10 kW. -/
def smallException (i : PublicInstallation) : Bool :=
  i.lowVoltage && i.population < 500 && i.consumers ≤ 15 && i.installedPowerW ≤ 10000

/-- Source: DL 26852/1936 [corpo] art. 3 § único b) (vigor 1900-01-01). Expansion of an authorised installation, without new localities, new conditions or contract extension. -/
def expansionException (i : PublicInstallation) : Bool :=
  i.expansionOfAuthorized && !i.extendsToOtherLocalities && !i.altersOperatingConditions && !i.extendsContract

/-- Source: DL 26852/1936 [corpo] art. 3 (vigor 1900-01-01). A public-service establishment licence may be granted only with a concession, inside its area and within its caderno de encargos, save the § único exceptions. -/
def art3Licensable (i : PublicInstallation) : Bool :=
  smallException i || expansionException i ||
    (i.hasConcession && i.withinConcessionArea && i.conformsToCaderno)

/-- Source: DL 26852/1936 [corpo] art. 3 § único a) (vigor 1900-01-01). Licences under a) must reserve the Government's right to order dismantling without indemnity or a paid transfer. -/
def mustCarryDismantleClause (i : PublicInstallation) : Bool := smallException i

/-- The small-installation exception has a hard cliff at 500 inhabitants. -/
theorem art3_population_cliff (i : PublicInstallation) (h : i.population = 500) :
    smallException i = false := by
  simp [smallException, h]

/-! ### Art. 7 — classification of private installations -/

structure PrivateInstallation where
  permanent : Bool
  ownProduction : Bool
  ownProductionLV : Bool
  ownPowerVA : Nat
  safetyOrEmergency : Bool
  fedByPublicMVorHigher : Bool   -- média, alta ou muito alta tensão
  fedByPublicLV : Bool
  deriving Repr

/-- Source: DL 26852/1936 [corpo] art. 7 (vigor 2007-06-01). Type C: fed by a public LV network, or permanent own LV production ≤ 100 kVA for safety / emergency. -/
def isTypeC (p : PrivateInstallation) : Bool :=
  p.fedByPublicLV ||
    (p.permanent && p.ownProduction && p.ownProductionLV && p.ownPowerVA ≤ 100000 && p.safetyOrEmergency)

/-- Source: DL 26852/1936 [corpo] art. 7 (vigor 2007-06-01). Type A: permanent with own production, not in type C. -/
def isTypeA (p : PrivateInstallation) : Bool := p.permanent && p.ownProduction && !isTypeC p

/-- Source: DL 26852/1936 [corpo] art. 7 (vigor 2007-06-01). Type B: fed by public-service installations in medium, high or very high voltage. -/
def isTypeB (p : PrivateInstallation) : Bool := p.fedByPublicMVorHigher

theorem art7_A_B_overlap :
    ∃ p, isTypeA p = true ∧ isTypeB p = true :=
  ⟨⟨true, true, false, 500000, false, true, false⟩, rfl, rfl⟩

theorem art7_temporary_unclassified :
    ∃ p : PrivateInstallation, p.ownProduction = true ∧
      isTypeA p = false ∧ isTypeB p = false ∧ isTypeC p = false :=
  ⟨⟨false, true, true, 20000, false, false, false⟩, rfl, rfl, rfl, rfl⟩

/-! ### Art. 9 — type A: competence, exceptions, exemptions -/

inductive Plant | thermal | thermalRenewable | photovoltaic | wind | tidal | otherRenewable | other
  deriving DecidableEq, Repr

def Plant.renewable : Plant → Bool
  | .thermalRenewable | .photovoltaic | .wind | .tidal | .otherRenewable => true
  | _ => false

inductive Art9Reading | broad | renewableOnly
  deriving DecidableEq, Repr

structure TypeAWork where
  plant : Plant
  powerVA : Nat
  safetyOrEmergency : Bool
  relocationSameSiteUnchanged : Bool   -- c)
  engineOrGeneratorReplacement : Bool  -- d)
  newPowerVA : Nat
  oldPowerVA : Nat
  deriving Repr

/-- Source: DL 26852/1936 [corpo] art. 9 n.º 1 a)-d) (vigor 2007-06-01). Exceptions to the competence of the regional director. -/
def art9Exception (r : Art9Reading) (w : TypeAWork) : Bool :=
  let a := match r with
    | .broad => (w.plant == .thermal || w.plant.renewable) && w.powerVA ≤ 100000
    | .renewableOnly => w.plant.renewable && w.powerVA ≤ 100000
  let b := (w.plant == .thermal || w.plant == .thermalRenewable) && w.powerVA ≤ 100000 && w.safetyOrEmergency
  let c := (w.plant == .thermal || w.plant == .thermalRenewable) && w.relocationSameSiteUnchanged
  let d := w.engineOrGeneratorReplacement && w.newPowerVA ≤ w.oldPowerVA
  a || b || c || d

structure MinorInstallation where
  mobileLVGenset : Bool
  temporaryLoad : Bool
  constructionSite : Bool
  certified : Bool
  powerVA : Nat
  highSensitivityRCDMainSwitch : Bool
  pvOrWindForSELV : Bool
  selvPowerW : Nat
  deriving Repr

/-- Source: DL 26852/1936 [corpo] art. 9 n.º 2 (vigor 2007-06-01). Not subject to establishment licence or vistoria: certified mobile LV gensets ≤ 50 kVA for temporary loads (not construction sites) with high-sensitivity RCD as main switch; PV/wind for SELV equipment ≤ 1000 W. -/
def art9Exempt (m : MinorInstallation) : Bool :=
  (m.mobileLVGenset && m.temporaryLoad && !m.constructionSite && m.certified && m.powerVA ≤ 50000 &&
      m.highSensitivityRCDMainSwitch) ||
    (m.pvOrWindForSELV && m.selvPowerW ≤ 1000)

inductive Art9Regime | exempt | asTypeB | regionalDirector
  deriving DecidableEq, Repr

/-- Source: DL 26852/1936 [corpo] art. 9 n.º 1 / n.º 3 (vigor 2007-06-01). Type A licence by the regional director, except a)-d), which are licensed as type B. -/
def art9Regime (r : Art9Reading) (exempt : Bool) (w : TypeAWork) : Art9Regime :=
  if exempt then .exempt else if art9Exception r w then .asTypeB else .regionalDirector

theorem art9_b_redundant_under_broad (w : TypeAWork) (hb : w.plant = .thermal) :
    art9Exception .broad w = art9Exception .broad { w with safetyOrEmergency := false } := by
  rcases w with ⟨p, pw, s, rel, e, n, o⟩
  subst hb
  cases s <;> cases rel <;> cases e <;> by_cases h : pw ≤ 100000 <;> simp [art9Exception, h]

theorem art9_readings_differ (w : TypeAWork) :
    art9Exception .broad w ≠ art9Exception .renewableOnly w ↔
      (w.plant = .thermal ∧ w.powerVA ≤ 100000 ∧ w.safetyOrEmergency = false ∧
        w.relocationSameSiteUnchanged = false ∧
        ¬ (w.engineOrGeneratorReplacement = true ∧ w.newPowerVA ≤ w.oldPowerVA)) := by
  rcases w with ⟨p, pw, s, rel, e, n, o⟩
  cases p <;> cases s <;> cases rel <;> cases e <;>
    by_cases h1 : pw ≤ 100000 <;> by_cases h2 : n ≤ o <;>
    simp [art9Exception, Plant.renewable, h1, h2]

/-! ### Art. 12 / 32 — type B and C licensing, requests -/

/-- Source: DL 26852/1936 [corpo] art. 12 n.º 1 (vigor 2007-06-01). Type B needs an establishment licence from the regional director when it crosses the property limits or exceeds 500 m. -/
def typeBNeedsLicence (crossesProperty : Bool) (lengthM : Nat) : Bool := crossesProperty || lengthM > 500

/-- Source: DL 26852/1936 [corpo] art. 12 n.º 2 (vigor 2007-06-01). Type C crossing private property: no establishment licence; project appraisal and certification by the inspecting associations. -/
def typeCNeedsLicence (_crossesPrivateProperty : Bool) : Bool := false

/-- Source: DL 26852/1936 [corpo] art. 12 n.º 3 (vigor 2007-06-01). Owners' authorisations required whenever the installation crosses the requester's property limits. -/
def ownerAuthorisationsRequired (crossesProperty : Bool) : Bool := crossesProperty

/-- Source: DL 26852/1936 [corpo] art. 32 n.º 1 (vigor 2007-06-01). A licence request (with project in triplicate) is filed for type A needing a licence, or type B crossing private property or > 500 m. -/
def art32RequestRequired (typeA typeANeedsLicence typeB crossesProperty : Bool) (lengthM : Nat) : Bool :=
  (typeA && typeANeedsLicence) || (typeB && (crossesProperty || lengthM > 500))

/-- Source: DL 26852/1936 [corpo] art. 32 n.º 1 (vigor 2007-06-01). Copies of the project. -/
def art32ProjectCopies : Nat := 3

/-- Source: DL 26852/1936 [corpo] art. 32 n.º 3 (vigor 2007-06-01). Authentic or authenticated written owner authorisations when private domains are occupied. -/
def art32AuthorisationsRequired (occupiesPrivateDomains : Bool) : Bool := occupiesPrivateDomains

/-- Art. 32 n.º 1 and art. 12 n.º 1 use the same trigger for type B. -/
theorem art32_matches_art12 (c : Bool) (l : Nat) :
    art32RequestRequired false false true c l = typeBNeedsLicence c l := by
  simp [art32RequestRequired, typeBNeedsLicence]

/-! ### Art. 16 — filing and term of responsibility -/

/-- Source: DL 26852/1936 [corpo] art. 16 n.º 2 (vigor 1976-06-10). Urban electric traction: request with project in sextuplicate to the DG of land transport, three copies forwarded. -/
def tractionCopies : Nat × Nat := (6, 3)

/-- Source: DL 26852/1936 [corpo] art. 16 n.º 3 (vigor 1976-06-10). Notarised undertaking required when public or private domains are occupied and there is no declaration of public utility (also § 5). -/
def art16DeclarationRequired (occupiesDomains publicUtility : Bool) : Bool := occupiesDomains && !publicUtility

/-- Source: DL 26852/1936 [corpo] art. 16 § 1.º (vigor 1976-06-10). Traction lines: prior municipal approval of the routes is an essential condition of the licence. -/
def tractionLicensable (municipalApproval : Bool) : Bool := municipalApproval

inductive Tech | electricalEngineer | electrotechTechEngineer | mechanicalEngineer | condutorElectrotecnia
  | montadorElectricista | other
  deriving DecidableEq, Repr

/-- Source: DL 26852/1936 [corpo] art. 16 § 2.º (vigor 1976-06-10). Term of responsibility for execution / operation: an electrical engineer above 250 kW or 15 000 V; otherwise also a mechanical engineer or condutor (§ 3 keeps previously qualified persons). -/
def art16MaySign (t : Tech) (powerW voltageV : Nat) (grandfathered : Bool) : Bool :=
  grandfathered || t == .electricalEngineer ||
    (!(powerW > 250000 || voltageV > 15000) && (t == .mechanicalEngineer || t == .condutorElectrotecnia))

/-! ### Art. 42 — operation responsibility -/

/-- Source: DL 26852/1936 [corpo] art. 42 n.º 1 (vigor 2007-06-01). Vistoria requests for public-service and private A/B installations carry the operation term. -/
def operationTermRequired (publicService typeA typeB : Bool) : Bool := publicService || typeA || typeB

/-- Source: DL 26852/1936 [corpo] art. 42 n.º 2 (vigor 2007-06-01). Operation responsibility: electrical engineer or electrotechnical technical engineer; up to 30 kV and 250 kVA also a montador electricista. -/
def art42MayAssume (t : Tech) (voltageV powerVA : Nat) : Bool :=
  t == .electricalEngineer || t == .electrotechTechEngineer ||
    (t == .montadorElectricista && voltageV ≤ 30000 && powerVA ≤ 250000)

theorem art16_art42_thresholds_differ :
    art42MayAssume .montadorElectricista 20000 200000 = true ∧
      art16MaySign .mechanicalEngineer 200000 20000 false = false := by decide

/-! ### Art. 18 — instruction, consultations, guia -/

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 2 (vigor 2007-06-01). Period fixed for missing elements: 15 to 60 days; failure may lead to filing. -/
def elementsPeriodValid (days : Nat) : Bool := 15 ≤ days && days ≤ 60

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 3 (vigor 2007-06-01). CTT consulted for high-voltage lines crossing telecom lines or longer than 500 m. -/
def cttConsultation (highVoltage crossesTelecom : Bool) (lengthM : Nat) : Bool :=
  highVoltage && (crossesTelecom || lengthM > 500)

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 4 (vigor 2007-06-01). Consultations for HV/LV lines crossing railways between station switches or occupying railway land, navigable rivers, national-road zones, or crossing electrified railways. -/
def art18n4Consultation (crossesRailwayStation occupiesRailwayLand navigableRiver nationalRoad
    electrifiedRailway : Bool) : Bool :=
  crossesRailwayStation || occupiesRailwayLand || navigableRiver || nationalRoad || electrifiedRailway

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 6 (vigor 2007-06-01). Silence of a consulted entity for 30 days counts as a favourable opinion. -/
def tacitFavourable (consultSent today : Date) (answered : Bool) : Bool :=
  !answered && dayNo today ≥ dayNo consultSent + 30

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 11 (vigor 2007-06-01). Requests with authorisations of all owners and competent entities are dispensed from consultations and editais. -/
def consultationsNeeded (anyConsultOrEditais allAuthorisations : Bool) : Bool :=
  anyConsultOrEditais && !allAuthorisations

structure Art18Case where
  entry : Date
  deficientOrThirdParty : Bool
  elementsReceived : Date
  consultOrEditais : Bool         -- after n.º 11
  responsesReceived : Date
  stateFunded : Bool
  deriving Repr

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 9 (vigor 2007-06-01). Deficient or third-party-dependent cases count from receipt of the missing elements. -/
def art18Start (c : Art18Case) : Date := if c.deficientOrThirdParty then c.elementsReceived else c.entry

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 7-10 (vigor 2007-06-01). Deadline for the licence-fee guia: 60 days from entry (n.º 7), or 15 days after the responses where consultations / editais apply (n.º 8); none for state-funded works (n.º 10). -/
def guiaDeadline (c : Art18Case) : Option Date :=
  if c.stateFunded then none
  else if c.consultOrEditais then some (c.responsesReceived.addDays 15)
  else some ((art18Start c).addDays 60)

/-- Source: DL 26852/1936 [corpo] art. 18 n.º 8 (vigor 2007-06-01). Consultation / editais letters must go out within the n.º 7 period. -/
def consultLettersDeadline (c : Art18Case) : Option Date :=
  if c.stateFunded || !c.consultOrEditais then none else some ((art18Start c).addDays 60)

theorem guia_none_iff_state_funded (c : Art18Case) : guiaDeadline c = none ↔ c.stateFunded = true := by
  unfold guiaDeadline; cases c.stateFunded <;> cases c.consultOrEditais <;> simp

/-! ### Art. 19 / 20 — editais and claims -/

/-- Source: DL 26852/1936 [corpo] art. 19 n.º 1 (vigor 1989-06-12). Editais required for power stations and high-voltage lines. -/
def editaisRequired (powerStation highVoltageLine : Bool) : Bool := powerStation || highVoltageLine

/-- Source: DL 26852/1936 [corpo] art. 19 n.º 1-2 (vigor 1989-06-12). Public display (DGE and câmaras) for 15 days. -/
def displayEnd (start : Date) : Date := start.addDays 15

/-- Source: DL 26852/1936 [corpo] art. 19 n.º 3 (vigor 1989-06-12). Costs of publishing and posting the editais are always borne by the public distributor. -/
def editaisCostPayer : String := "distribuidor público"

/-- Source: DL 26852/1936 [corpo] art. 20 n.º 1 (vigor 1989-06-12). Câmaras forward claims within at most 10 days after the edital period. -/
def camaraForwardDeadline (editalEnd : Date) : Date := editalEnd.addDays 10

/-- Source: DL 26852/1936 [corpo] art. 20 n.º 2 (vigor 1989-06-12). After that period without a câmara answer, no claims (via the câmara) are deemed to exist. -/
def deemedNoCamaraClaims (editalEnd today : Date) (camaraAnswered : Bool) : Bool :=
  !camaraAnswered && dayNo today > dayNo (camaraForwardDeadline editalEnd)

/-! ### Art. 25 — completion of public-service installations -/

/-- Source: DL 26852/1936 [corpo] art. 25 / § 1.º (vigor 1900-01-01). Completion within 2 years of the licence, extendable once by 2 years for force majeure; § 2.º a shorter period may be fixed by the Minister. -/
def art25Deadline (licence : Date) (forceMajeureExtension : Bool) (ministerialYears : Option Nat) : Date :=
  match ministerialYears with
  | some y => addYears licence (min y 2)
  | none => addYears licence (if forceMajeureExtension then 4 else 2)

inductive Art25Outcome | inTime | dismantleAndFile | loseRemainder
  deriving DecidableEq, Repr

/-- Source: DL 26852/1936 [corpo] art. 25 (vigor 1900-01-01). After the deadline: not operable → dismantle (else illegally established); partly in operation → right to the remainder lost. -/
def art25Outcome (deadline today : Date) (complete partInOperation : Bool) : Art25Outcome :=
  if complete || dayNo today ≤ dayNo deadline then .inTime
  else if partInOperation then .loseRemainder else .dismantleAndFile

/-! ### Art. 26 / 60 — claims by landowners, removal, coima -/

/-- Source: DL 26852/1936 [corpo] art. 26 n.º 1 (vigor 1976-06-10). Landowners' claims from the start of works until 30 days after the vistoria. -/
def art26ClaimInTime (worksStart vistoria claim : Date) : Bool :=
  dayNo worksStart ≤ dayNo claim && dayNo claim ≤ dayNo vistoria + 30

/-- Source: DL 26852/1936 [corpo] art. 26 n.º 2-3 (vigor 1976-06-10). Stamped paper required, except for non-public-utility installations when the ground is lack of occupation authorisation (§ 2.º: also free of emoluments). -/
def stampedPaperRequired (publicUtility groundNoAuthorisation : Bool) : Bool :=
  publicUtility || !groundNoAuthorisation

/-- Source: DL 26852/1936 [corpo] art. 26 n.º 4 (vigor 1976-06-10). Occupation without prior authorisation (non-public-utility): dismantle or divert within 15 days of the intimation. -/
def removalDeadline (intimation : Date) : Date := intimation.addDays 15

/-- Source: DL 26852/1936 [corpo] art. 60 (vigor 2006-08-10). Coima for not complying with the art. 26 n.º 4 intimation: up to 750 €, up to 7500 € on reincidence (no minimum stated: `min` parameter). -/
def art60Max (reincident : Bool) : Cents := if reincident then 750000 else 75000

def art60Valid (min : Cents) (reincident : Bool) (c : Cents) : Bool := min ≤ c && c ≤ art60Max reincident

/-- Art. 60 applies only once the 15-day period of art. 26 n.º 4 has passed without compliance. -/
def art60Triggered (intimation today : Date) (complied : Bool) : Bool :=
  !complied && dayNo today > dayNo (removalDeadline intimation)

/-! ### Art. 27 — exemption from establishment licence -/

inductive Art27Item
  | a (voltageV : Nat)                          -- underground HV lines
  | b (foreseenInProject : Bool)
  | c (voltageV : Nat) (ownerAuthDeclared : Bool)  -- overhead lines
  | d (voltageV : Nat)
  | e (voltageV : Nat)                          -- substations
  | f (voltageV : Nat)                          -- transformer / switching posts
  | g | h | i | j
  deriving Repr

/-- Source: DL 26852/1936 [corpo] art. 27 n.º 1 (vigor 2007-06-01). Item-level conditions of the list a)-j). -/
def Art27Item.qualifies : Art27Item → Bool
  | .a v => v < 60000
  | .b fo => fo
  | .c v dcl => 1000 < v && v ≤ 60000 && dcl
  | .d v => v ≤ 1000
  | .e v => v < 60000
  | .f v => v < 60000
  | .g | .h | .i | .j => true

/-- Items subject to the n.º 2 interference condition. -/
def Art27Item.interferenceChecked : Art27Item → Bool
  | .a _ | .c _ _ | .d _ | .h | .i => true
  | _ => false

/-- Source: DL 26852/1936 [corpo] art. 27 n.º 1-2 (vigor 2007-06-01). No establishment licence if not state-funded, the item qualifies, and (for a, c, d, h, i) no interference with national roads, railways, navigable rivers, or a favourable opinion. -/
def art27Exempt (it : Art27Item) (stateFunded interferes favourableOpinion : Bool) : Bool :=
  !stateFunded && it.qualifies && (!it.interferenceChecked || !interferes || favourableOpinion)

theorem art27_60kV_overhead_not_underground :
    art27Exempt (.c 60000 true) false false false = true ∧
      art27Exempt (.a 60000) false false false = false := by decide

/-- Source: DL 26852/1936 [corpo] art. 27 n.º 3-4 (vigor 2007-06-01). Project in triplicate before works, dispensable for a) extensions / modifications ≤ 1000 m. -/
def art27ProjectRequired (it : Art27Item) (extensionOrModification : Bool) (lengthM : Nat) : Bool :=
  match it with
  | .a _ => !(extensionOrModification && lengthM ≤ 1000)
  | _ => true

/-- Source: DL 26852/1936 [corpo] art. 27 n.º 4 (vigor 2007-06-01). Memória and plan due by the end of June of the year after the works. -/
def art27MemoriaDeadline (worksYear : Nat) : Date := ⟨worksYear + 1, 6, 30⟩

/-- Source: DL 26852/1936 [corpo] art. 27 n.º 6 (vigor 2007-06-01). Vistoria under art. 41 before operation, except n.º 4 cases. -/
def art27VistoriaRequired (it : Art27Item) (ext : Bool) (lengthM : Nat) : Bool :=
  art27ProjectRequired it ext lengthM

/-! ### Art. 28 — works exempt from licence and operation licence -/

inductive Art28Item
  | a (newVA authorisedVA : Nat) (foreseen smallModNoSafetyLoss transformerSwap : Bool)
  | b (distanceFromPostM : Nat)
  | c (otherOwnerLand newOwnerAgrees : Bool)
  | d (improvesSafetyOrOperation : Bool)
  | e
  deriving Repr

/-- Source: DL 26852/1936 [corpo] art. 28 n.º 1-2 (vigor 1976-06-10). Exempt from prior licence for establishment and operation if the item conditions hold and there is no interference with national roads, railways or rivers. -/
def art28Exempt (it : Art28Item) (interferes : Bool) : Bool :=
  !interferes &&
    match it with
    | .a n au fo sm sw => (sw && (n ≤ au || fo)) || sm
    | .b dist => dist ≤ 1000
    | .c other agrees => !other || agrees
    | .d imp => imp
    | .e => true

/-- Source: DL 26852/1936 [corpo] art. 28 n.º 3 (vigor 1976-06-10). Communication within 60 days of completion for a), c), d), e); b) instead keeps updated network plans (n.º 4). -/
def art28CommunicationDeadline (it : Art28Item) (completion : Date) : Option Date :=
  match it with
  | .b _ => none
  | _ => some (completion.addDays 60)

/-! ### Art. 39 — completion of private installations -/

/-- Source: DL 26852/1936 [corpo] art. 39 n.º 1-3 (vigor 2007-06-01). Types A/B crossing property or > 500 m: 1 year from the licence; other type B: 2 years from notice of project approval; +1 year on reasoned request. -/
def art39Deadline (typeA typeB crossesOr500 : Bool) (licence approvalNotice : Date) (extended : Bool) :
    Option Date :=
  let ext := if extended then 1 else 0
  if (typeA || typeB) && crossesOr500 then some (addYears licence (1 + ext))
  else if typeB then some (addYears approvalNotice (2 + ext))
  else none

/-- Source: DL 26852/1936 [corpo] art. 39 n.º 4 (vigor 2007-06-01). Missing the deadline revokes the licence or project approval. -/
def art39Revoked (deadline : Option Date) (today : Date) (complete : Bool) : Bool :=
  match deadline with
  | some d => !complete && dayNo today > dayNo d
  | none => false

theorem art39_licensed_B_shorter (t : Date) :
    art39Deadline false true true t t false = some (addYears t 1) ∧
      art39Deadline false true false t t false = some (addYears t 2) := ⟨rfl, rfl⟩

/-! ### Art. 43 / 46 — vistoria -/

/-- Source: DL 26852/1936 [corpo] art. 43 n.º 4 (vigor 1976-06-10). Periods of n.os 2-3 doubled after a rectifying project (art. 41 n.º 6). -/
def art43Factor (rectifying : Bool) : Nat := if rectifying then 2 else 1

/-- Source: DL 26852/1936 [corpo] art. 43 n.º 2-3 (vigor 1976-06-10). Public service: without vistoria in the following 30 days the requester may start operation, unless refused in writing within 15 days of the request. -/
def mayStartOperation (publicService : Bool) (request today : Date) (vistoriaDone : Bool)
    (refusalDate : Option Date) (rectifying : Bool) : Bool :=
  let f := art43Factor rectifying
  let refused := match refusalDate with
    | some r => dayNo r ≤ dayNo request + 15 * f
    | none => false
  publicService && !vistoriaDone && !refused && dayNo today > dayNo request + 30 * f

/-- Source: DL 26852/1936 [corpo] art. 43 n.º 3 (vigor 1976-06-10). After a valid refusal, vistoria within 60 days of the request. -/
def vistoriaDeadlineAfterRefusal (request : Date) (rectifying : Bool) : Date :=
  request.addDays (60 * art43Factor rectifying)

theorem art43_refusal_blocks (r t : Date) (rect : Bool) :
    mayStartOperation true r t false (some r) rect = false := by
  simp [mayStartOperation]

/-- Source: DL 26852/1936 [corpo] art. 46 n.º 1 (vigor 1976-06-10). Visa'd project sent within 30 days of the vistoria if not handed over. -/
def projectDispatchDeadline (vistoria : Date) (handedOver : Bool) : Option Date :=
  if handedOver then none else some (vistoria.addDays 30)

/-- Source: DL 26852/1936 [corpo] art. 46 n.º 2 (vigor 1976-06-10). Already inspected installations in operation whose report reached the Repartição get their operation licence from it. -/
def licenceByRepartition (inspectedAndOperating reportSent : Bool) : Bool := inspectedAndOperating && reportSent

/-! ### Art. 50 — interference with telegraph / telephone lines -/

/-- Source: DL 26852/1936 [corpo] art. 50 § 3.º (vigor 1900-01-01). Costs: all on the Correios e Telégrafos if its line is later; otherwise 1/3 CTT and 2/3 the energy line. Values in thirds of a cent: (CTT, energy). -/
def art50SharesThirds (cost : Cents) (telecomLater : Bool) : Int × Int :=
  if telecomLater then (3 * cost, 0) else (cost, 2 * cost)

theorem art50_shares_sum (c : Cents) (b : Bool) :
    (art50SharesThirds c b).1 + (art50SharesThirds c b).2 = 3 * c := by
  cases b <;> simp [art50SharesThirds] <;> omega

/-- Source: DL 26852/1936 [corpo] art. 50 § 2.º (vigor 1900-01-01). Non-compliance with the notified works allows CTT to execute them. -/
def cttMayExecute (deadline today : Date) (done : Bool) : Bool := !done && dayNo today > dayNo deadline

/-! ### Art. 52 — works by landowners -/

/-- Source: DL 26852/1936 [corpo] art. 52 (vigor 1900-01-01). Owner may build without indemnity, warning the concessionaire at least 3 days ahead. -/
def noticeSufficient (notice works : Date) : Bool := dayNo notice + 3 ≤ dayNo works

/-- Source: DL 26852/1936 [corpo] art. 52 § único (vigor 1900-01-01). Removal period: 15 days; for important structures a longer one fixed by the section head, never over 3 months. -/
def removalPeriodValid (important : Bool) (start deadline : Date) : Bool :=
  if important then dayNo (start.addDays 15) ≤ dayNo deadline && dayNo deadline ≤ dayNo (addMonths start 3)
  else deadline == start.addDays 15

/-- Source: DL 26852/1936 [corpo] art. 52 § único (vigor 1900-01-01). After the period the inspection section may remove at the owner's / concessionaire's cost. -/
def inspectionMayRemove (deadline today : Date) (removed : Bool) : Bool := !removed && dayNo today > dayNo deadline

/-! ### Art. 55 — indemnities and arbitration -/

/-- Source: DL 26852/1936 [corpo] art. 55 (vigor 1936-10-01). Indemnity owed when occupation reduces income or area, or causes damage from construction. -/
def indemnityDue (incomeReduced areaReduced constructionDamage : Bool) : Bool :=
  incomeReduced || areaReduced || constructionDamage

/-- Source: DL 26852/1936 [corpo] art. 55 § 1.º (vigor 1936-10-01). No agreement: arbitration on request of either party; arbitrators: one per party and a third from the Repartição. -/
def arbitrators : Nat := 3

/-- Source: DL 26852/1936 [corpo] art. 55 § 2.º (vigor 1936-10-01). Travel costs of the Repartição's arbitrator charged to the parties only up to 1/4 of the indemnity, in equal parts. In quarter-cents: total chargeable; each party pays half of it. -/
def arbitratorCostChargeableQ (travelCost indemnity : Cents) : Int := min (4 * travelCost) indemnity

theorem arbitrator_cost_cap (c i : Cents) : arbitratorCostChargeableQ c i ≤ i := by
  unfold arbitratorCostChargeableQ; exact Int.min_le_right _ _

/-! ### Art. 56 — access and intimation -/

/-- Source: DL 26852/1936 [corpo] art. 56 § 2.º (vigor 1936-10-01). If personal intimation fails within 10 days of the requisition, it is made to a substitute or posted for a further 10 days. -/
def substituteIntimationFrom (requisition : Date) : Date := requisition.addDays 10

/-- Source: DL 26852/1936 [corpo] art. 56 § 2.º-3.º (vigor 1936-10-01). Posted intimation runs 10 more days; opposition after that leads to an auto for qualified disobedience. -/
def postedIntimationEnd (requisition : Date) : Date := (substituteIntimationFrom requisition).addDays 10

/-! ### Art. 58-A — destination of coimas -/

/-- Source: DL 26852/1936 [corpo] art. 58-A n.º 3 (vigor 2006-08-10). Proceeds: 60 % State, 40 % DGGE (exact, units of 10⁻⁵ cent). -/
def coimaSplit (c : Cents) : Int × Int := (scaled c 60000, scaled c 40000)

theorem coimaSplit_total (c : Cents) : (coimaSplit c).1 + (coimaSplit c).2 = scaled c 100000 := by
  simp only [coimaSplit, scaled]; omega

/-! ### Art. 59 — coimas for unlicensed public-service installations -/

/-- Source: DL 26852/1936 [corpo] art. 59 n.º 1-3 (vigor 2006-08-10). Frame: 250-2500 €; 750-7500 € outside the concession / caderno or without concession; both doubled if found in operation. -/
def art59Frame (outsideConcession inOperation : Bool) : Cents × Cents :=
  let lo : Int := if outsideConcession then 75000 else 25000
  let hi : Int := if outsideConcession then 750000 else 250000
  if inOperation then (2 * lo, 2 * hi) else (lo, hi)

def art59Valid (outside op : Bool) (c : Cents) : Bool :=
  (art59Frame outside op).1 ≤ c && c ≤ (art59Frame outside op).2

/-- Source: DL 26852/1936 [corpo] art. 59 n.º 5-6 (vigor 2006-08-10). k-th coima: primitive; first reincidence 2×; second reincidence 5× the primitive; beyond, embargo / seizure, no coima stated. n.º 7: the installing firm incurs the same coimas. -/
def art59Coima (primitive : Cents) : Nat → Option Cents
  | 0 => some primitive
  | 1 => some (2 * primitive)
  | 2 => some (5 * primitive)
  | _ => none

theorem art59_frames_overlap : art59Valid false false 250000 = true ∧ art59Valid true false 250000 = true := by
  decide

theorem art59_max (outside op : Bool) (p : Int) (hp : art59Valid outside op p = true) (k : Nat) (c : Int)
    (hc : art59Coima p k = some c) : c ≤ 7500000 := by
  have h1 : p ≤ 1500000 := by
    cases outside <;> cases op <;> simp [art59Valid, art59Frame] at hp <;> unfold Cents at hp <;> omega
  match k, hc with
  | 0, hc => simp [art59Coima] at hc; unfold Cents at hc; omega
  | 1, hc => simp [art59Coima] at hc; unfold Cents at hc; omega
  | 2, hc => simp [art59Coima] at hc; unfold Cents at hc; omega

end Law.Acts.DL_26852_1936.P013
