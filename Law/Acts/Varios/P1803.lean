import Law.Common
import Law.Coimas.Ambiente

/-!
# Varios batch 1803: DL 270/2003, DL 79/2013, DL 28-B/2020, Lei 54/2005, DL 495/1988

## Articles formalized
* DL 270/2003 art. 82 (presumption of meeting arts. 10-11 for incumbent rail operators: first licensing, national
  licences only, rebuttable, documents still due; 12-month adaptation period counted from the art. 66-I regulation;
  continued operation unless a reasoned INTF danger decision), art. 86 (who pays the regulation fee; 31 July deadline).
* DL 79/2013 art. 3 (EEE voltage limits 1000 V AC / 1500 V DC, cables under 250 V, economic operators), art. 5
  (ten restricted substances and their concentration ceilings, phase-in dates, spare-part and cable exemptions, toys),
  art. 7, 8, 9, 12 (10-year retention/identification periods; mandate limits; importer pre-placement checks),
  art. 19 (muito grave environmental offence by manufacturer or importer; frame from `Law.Coimas.Ambiente`).
* DL 28-B/2020 art. 3 (coima frames, per passenger / per day, reincidência +1/3, negligence -50 %), art. 4
  (voluntary payment at the minimum, reincidência requires dolo, deposit of the minimum within 5 working days or the
  maximum on conviction), art. 5 (supervising entities, 48-hour communication), art. 6-A (accessory sanctions on
  reincidência, at most six months), art. 6-B (publicity means, edital at least 30 days, de-indexing), art. 7
  (processing entity), art. 8 (50/20/30 and 50/25/25 splits).
* Lei 54/2005 art. 9 (private management only with a title; 2016-01-01 identification deadline), art. 24 (adjacent
  zone line: 100-year flood or greatest known flood; Regions' road rule), art. 25 (prohibited and conditioned building
  areas, floor above the 100-year flood level, nullity, opinion within 100 m, ban up to two years), art. 26 (55/35/10
  split; frame from the Lei da Água as a parameter; attempt and negligence punishable).
* DL 495/1988 art. 1 (SGPS: holding of at least 10 % of voting capital held over one year), art. 3 (holdings under
  10 %: 30 % cap, 1 million contos, merger/demerger, subordination contract; six-month regularisation, extension).

## Modelling choices and readings
* Months/years counted by `addMonths` (same day number, clamped to month end). Working days in DL 28-B/2020 art. 4
  n.º 7 are given as a count (no holiday calendar in the text).
* DL 270/2003 art. 82: the act's entry into force and the art. 66-I regulation's entry into force are inputs.
  Art. 86 n.º 2: "até 31 de Julho de cada ano" can attach to the portaria or to the AMT proposal; the date check is
  the same, the object is a parameter of the reading.
* DL 79/2013 art. 5: concentrations in ppm by weight (0,1 % = 1000 ppm, 0,01 % = 100 ppm). n.º 2 phases in the
  listed categories only; EEE within the scope of DL 230/2004 have no phase-in date here (that act's restriction,
  art. 6, is revoked by DL 79/2013 art. 25, and n.º 4 a) / n.º 5 a) presuppose the restriction since 2006), so n.º 1
  applies to them unconditionally. Annex I/II exemptions (n.º 3) and "beneficiou de uma isenção" (n.º 5 g) are inputs.
* DL 28-B/2020 art. 3: amounts in sixths of a cent once modified (+1/3, then /2 stay exact). The n.º 2 frames are per
  passenger / per day, so the total is the count times the unit frame.
* DL 28-B/2020 art. 7 assigns no processing entity for alínea q) offences by passengers (art. 3 n.º 3) or by ship
  operators (art. 3 n.º 2); `processingEntity` returns `none` there and RGCO art. 34 n.º 2 (read in this session,
  applicable through art. 9) fills the gap (`processingFallback`). Not a finding.
* DL 495/1988 art. 3 n.º 3 b): "1 milhão de contos" kept in contos; no euro conversion is in the text.

## Findings
* DL 28-B/2020 art. 6-B n.º 3 has a wrong reference: «Quando a publicidade tenha lugar através de
  sítios na Internet, nos termos das alíneas a) e b) do n.º 1». Alínea b) of n.º 1 is not a website
  («Através da afixação de edital»); the second website is that of c) («No sítio na Internet do
  infrator»), so n.º 3 should cite a) and c) (`deindex_literal_misses_infractor_site`,
  `deindex_literal_b_branch_not_internet`). The duty to de-index still covers the infractor's
  website: n.º 3 is about publicity «através de sítios na Internet», and in n.º 1 only a) and c)
  provide for it (`deindexPurposive`).

## Notes
* DL 28-B/2020 art. 6-A n.º 2 says "alíneas a) a h)" but n.º 1 has only a) to g); n.º 1 g) refers to "artigo 6.º-C",
  which does not exist in the DB (publicity is art. 6-B); n.º 1 cites "alínea q) do n.º 1 do artigo 2.º" though art. 2
  has no numbered paragraphs. Harmless slips.
* DL 28-B/2020: reincidência (art. 4 n.º 5) requires dolo, so the aggravation never combines with the negligence
  reduction (`recid_excludes_negligence`). The edital minimum (30 days) fits within the six-month cap
  (`edital_fits_cap`).
* DL 79/2013 art. 5 n.º 4: windows b)-d) let reused parts go into EEE placed up to ten years after the origin cut-off;
  e) gives no extension (`reuse_window_years`). n.º 6 toy exception covers DEHP, BBP, DBP but not DIBP
  (`toy_exception_not_dibp`).
* DL 79/2013 art. 19 n.º 1 "CConstitui": DB typo.

## Left out
DL 270/2003 art. 82 n.º 5-6 (general regime and art. 19 fees: references); art. 86 n.º 3-4 (criteria for the proposal,
judgment). DL 79/2013 art. 3 definitions without a decidable element; art. 7 b), e), i)-k), art. 9 i)-j) and
translation duties (procedural). DL 28-B/2020 art. 3 n.º 6-7, art. 4 n.º 1, 4, 6 (references and general effects),
art. 6-A n.º 3-4 (communications). Lei 54/2005 art. 25 n.º 8, 10 a), c) (delegation, execution procedure).
-/

namespace Law.Acts.Varios.P1803

open Law

/-! ## Date helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-! ## DL 270/2003 -/

inductive LicenceScope | national | international
  deriving DecidableEq, Repr

/-- Source: DL 270/2003 [decreto] art. 82 n.º 1, 2, 4 (vigor 2007-06-15). Presumption that the requirements of arts.
10-11 are met: the company already provided rail transport services when the diploma entered into force, this is its
first licensing procedure, the licence is of a national-transport type, and the issuer has not rebutted it by a
reasoned decision (possible at any time). -/
def presumptionApplies (incumbentAtEntry firstLicensing : Bool) (scope : LicenceScope)
    (rebuttedByReasonedDecision : Bool) : Bool :=
  incumbentAtEntry && firstLicensing && scope == .national && !rebuttedByReasonedDecision

/-- Source: DL 270/2003 [decreto] art. 82 n.º 3 (vigor 2007-06-15). The presumption does not dispense the documents of
section III of chapter III: the formal examination needs them in every case; the substantive requirements are met
either by the presumption or by proof (`requirementsProved`). -/
def passesFormalExam (docsSubmitted presumption requirementsProved : Bool) : Bool :=
  docsSubmitted && (presumption || requirementsProved)

/-- Source: DL 270/2003 [decreto] art. 82 n.º 7, 9 (vigor 2007-06-15). End of the 12-month period to adapt to the
safety-certification rules, counted from the entry into force `regEntry` of the art. 66-I regulation. -/
def safetyAdaptationDeadline (regEntry : Date) : Date := addMonths regEntry 12

/-- Source: DL 270/2003 [decreto] art. 82 n.º 8 (vigor 2007-06-15). During that period an incumbent may keep
operating unless the INTF decides, with reasons, that it endangers safety. -/
def mayKeepOperating (incumbentAtEntry : Bool) (regEntry today : Date) (intfDangerDecision : Bool) : Bool :=
  incumbentAtEntry && decide (regEntry ≤ today) && decide (today < safetyAdaptationDeadline regEntry) &&
    !intfDangerDecision

/-- The presumption never reaches international licences nor a second licensing procedure. -/
theorem presumption_only_national_first (inc f r : Bool) (s : LicenceScope) :
    presumptionApplies inc f s r = true → s = .national ∧ f = true ∧ inc = true := by
  cases inc <;> cases f <;> cases r <;> cases s <;> decide

/-- Without the documents the formal exam fails even with the presumption. -/
theorem no_docs_no_pass (p q : Bool) : passesFormalExam false p q = false := by
  cases p <;> cases q <;> rfl

inductive Art86Entity | metroInfraManager | lightMetroInfraManager | other
  deriving DecidableEq, Repr

/-- Source: DL 270/2003 [decreto] art. 86 n.º 1 (vigor 1900-01-01). Managers of the infrastructure of metro and
surface light-metro systems pay the regulation fee. -/
def paysRegulationFee : Art86Entity → Bool
  | .metroInfraManager | .lightMetroInfraManager => true
  | .other => false

/-- Source: DL 270/2003 [decreto] art. 86 n.º 2 (vigor 1900-01-01). The amount is set by joint portaria on a reasoned
AMT proposal "até 31 de Julho de cada ano": the act (portaria or proposal, see header) dated `d` for year `year` is on
time iff not after 31 July of that year. -/
def feeActOnTime (year : Nat) (d : Date) : Bool := decide (d ≤ ⟨year, 7, 31⟩)

/-! ## DL 79/2013 — definitions -/

inductive Current | ac | dc
  deriving DecidableEq, Repr

/-- Source: DL 79/2013 [decreto] art. 3 n.º 1 j), n.º 2 (vigor 2019-07-01). EEE: depends on electric currents or
electromagnetic fields for at least one intended function, or generates/transfers/measures them, and is designed
for a rated voltage not above 1000 V AC or 1500 V DC. -/
def isEEE (dependsForSomeFunction generatesTransfersMeasures : Bool) (c : Current) (volts : Nat) : Bool :=
  (dependsForSomeFunction || generatesTransfersMeasures) &&
    match c with
    | .ac => volts ≤ 1000
    | .dc => volts ≤ 1500

/-- Source: DL 79/2013 [decreto] art. 3 n.º 1 b) (vigor 2019-07-01). Cables: rated voltage below 250 V, serving to
connect or extend EEE to the mains or to connect EEE to each other. -/
def isCable (volts : Nat) (connectsEEE : Bool) : Bool := volts < 250 && connectsEEE

inductive Role | manufacturer | authorisedRep | importer | distributor | none
  deriving DecidableEq, Repr

/-- Source: DL 79/2013 [decreto] art. 3 n.º 1 i), l), p), s), x) (vigor 2019-07-01). Role of a person: manufacturer
(makes or has EEE designed/made and markets it under its name or mark), importer (established in the EU, places EEE
from a third country on the EU market), authorised representative (established in the EU with a written mandate),
distributor (other person in the supply chain making EEE available). Economic operators are exactly these four. -/
def role (marketsUnderOwnName establishedInEU fromThirdCountry placesOnMarket writtenMandate
    makesAvailable : Bool) : Role :=
  if marketsUnderOwnName then .manufacturer
  else if establishedInEU && fromThirdCountry && placesOnMarket then .importer
  else if establishedInEU && writtenMandate then .authorisedRep
  else if makesAvailable then .distributor
  else .none

def isEconomicOperator (r : Role) : Bool := r != .none

/-- Every cable voltage is inside the EEE voltage range, for both AC and DC. -/
theorem cable_voltage_within_EEE (v : Nat) (c : Current) (h : isCable v true = true) :
    isEEE true false c v = true := by
  simp [isCable] at h
  cases c <;> simp [isEEE] <;> omega

/-! ## DL 79/2013 art. 5 — restricted substances -/

inductive Substance | Pb | Hg | Cd | CrVI | PBB | PBDE | DEHP | BBP | DBP | DIBP
  deriving DecidableEq, Repr

/-- Source: DL 79/2013 [decreto] art. 5 n.º 1 (vigor 2019-07-01). Maximum concentration by weight in homogeneous
materials, in ppm: cadmium 0,01 % (100 ppm), every other substance 0,1 % (1000 ppm). -/
def maxPpm : Substance → Nat
  | .Cd => 100
  | _ => 1000

inductive Category
  | medical | monitoring | ivd | industrialMonitoring
  | otherOutside230   -- other EEE outside the scope of DL 230/2004
  | inScope230        -- EEE within the scope of DL 230/2004
  deriving DecidableEq, Repr

/-- Source: DL 79/2013 [decreto] art. 5 n.º 2 (vigor 2019-07-01). Date from which n.º 1 applies to EEE placed on the
market: medical devices and monitoring/control instruments 2014-07-22, IVD 2016-07-22, industrial monitoring/control
2017-07-22, other EEE outside DL 230/2004 2019-07-22. EEE within DL 230/2004: no phase-in (header). -/
def phaseIn : Category → Option Date
  | .medical | .monitoring => some ⟨2014, 7, 22⟩
  | .ivd => some ⟨2016, 7, 22⟩
  | .industrialMonitoring => some ⟨2017, 7, 22⟩
  | .otherOutside230 => some ⟨2019, 7, 22⟩
  | .inScope230 => none

def restrictionInForce (c : Category) (placed : Date) : Bool :=
  match phaseIn c with
  | none => true
  | some d => decide (d ≤ placed)

/-- Source: DL 79/2013 [decreto] art. 5 n.º 4 (vigor 2019-07-01). Reused spare part: reuse inside closed, controllable
business-to-business return systems with the consumer informed, recovered from EEE of `originCat` placed at
`originPlaced` and used in EEE placed at `usedPlaced`: a) any EEE before 2006-07-01, used before 2016-07-01;
b) medical/monitoring before 2014-07-22, used before 2024-07-22; c) IVD before 2016-07-22, used before 2026-07-22;
d) industrial monitoring before 2017-07-22, used before 2027-07-22; e) other EEE outside DL 230/2004 before
2019-07-22, used before 2019-07-22. -/
def reusedSpareExempt (closedLoop consumerInformed : Bool) (originCat : Category) (originPlaced usedPlaced : Date) :
    Bool :=
  closedLoop && consumerInformed &&
  ((decide (originPlaced < ⟨2006, 7, 1⟩) && decide (usedPlaced < ⟨2016, 7, 1⟩)) ||
   (match originCat with
    | .medical | .monitoring => decide (originPlaced < ⟨2014, 7, 22⟩) && decide (usedPlaced < ⟨2024, 7, 22⟩)
    | .ivd => decide (originPlaced < ⟨2016, 7, 22⟩) && decide (usedPlaced < ⟨2026, 7, 22⟩)
    | .industrialMonitoring => decide (originPlaced < ⟨2017, 7, 22⟩) && decide (usedPlaced < ⟨2027, 7, 22⟩)
    | .otherOutside230 => decide (originPlaced < ⟨2019, 7, 22⟩) && decide (usedPlaced < ⟨2019, 7, 22⟩)
    | .inScope230 => false))

/-- Source: DL 79/2013 [decreto] art. 5 n.º 5 (vigor 2019-07-01). Cables or spare parts for EEE of category `cat`
placed at `eeePlaced`: a) any EEE before 2006-07-01; b) medical before 2014-07-22; c) IVD before 2016-07-22;
d) monitoring before 2014-07-22; e) industrial monitoring before 2017-07-22; f) other EEE outside DL 230/2004 before
2019-07-22; g) EEE placed during the validity of an exemption it benefited from, for that exemption. -/
def cableOrSpareExempt (cat : Category) (eeePlaced : Date) (underExemption : Bool) : Bool :=
  decide (eeePlaced < ⟨2006, 7, 1⟩) || underExemption ||
  match cat with
  | .medical | .monitoring => decide (eeePlaced < ⟨2014, 7, 22⟩)
  | .ivd => decide (eeePlaced < ⟨2016, 7, 22⟩)
  | .industrialMonitoring => decide (eeePlaced < ⟨2017, 7, 22⟩)
  | .otherOutside230 => decide (eeePlaced < ⟨2019, 7, 22⟩)
  | .inScope230 => false

/-- Source: DL 79/2013 [decreto] art. 5 n.º 6 (vigor 2019-07-01). Toys subject to REACH annex XVII entry 51 are not
caught for g) DEHP, h) BBP, i) DBP. -/
def substanceRestricted (toyEntry51 : Bool) (s : Substance) : Bool :=
  !(toyEntry51 && (s == .DEHP || s == .BBP || s == .DBP))

inductive ItemKind | eee | cable | sparePart
  deriving DecidableEq, Repr

structure Item where
  kind : ItemKind
  cat : Category            -- category of the EEE (for parts and cables: of the EEE they serve)
  placed : Date             -- placing on the market of the item / EEE
  annexExempt : Bool        -- n.º 3: application listed in annex I or II
  toyEntry51 : Bool         -- n.º 6
  ppm : Substance → Nat     -- concentration in homogeneous materials

def allSubstances : List Substance := [.Pb, .Hg, .Cd, .CrVI, .PBB, .PBDE, .DEHP, .BBP, .DBP, .DIBP]

/-- Source: DL 79/2013 [decreto] art. 5 n.º 1, 2, 3, 6 (vigor 2019-07-01). Content condition: every restricted
substance is at or below its ceiling. -/
def contentOk (i : Item) : Bool :=
  allSubstances.all (fun s => !substanceRestricted i.toyEntry51 s || decide (i.ppm s ≤ maxPpm s))

/-- Source: DL 79/2013 [decreto] art. 5 n.º 1-5 (vigor 2019-07-01). May the item be placed on the market? Yes if the
restriction is not yet in force for its category, it is an annex application, a cable/spare-part exemption applies
(`partExempt`: n.º 4 or n.º 5, computed by the caller), or the content condition holds. -/
def mayPlace (i : Item) (partExempt : Bool) : Bool :=
  !restrictionInForce i.cat i.placed || i.annexExempt ||
    ((i.kind == .cable || i.kind == .sparePart) && partExempt) || contentOk i

/-- Cadmium's ceiling is ten times stricter than any other substance's. -/
theorem cadmium_strictest (s : Substance) (h : s ≠ .Cd) : maxPpm s = 10 * maxPpm .Cd := by
  cases s <;> simp_all [maxPpm]

/-- The toy exception never reaches DIBP. -/
theorem toy_exception_not_dibp : substanceRestricted true .DIBP = true := by decide

/-- n.º 4 b)-d): the recipient cut-off is ten years after the origin cut-off; e): none. -/
theorem reuse_window_years :
    addYears ⟨2014, 7, 22⟩ 10 = ⟨2024, 7, 22⟩ ∧ addYears ⟨2016, 7, 22⟩ 10 = ⟨2026, 7, 22⟩ ∧
    addYears ⟨2017, 7, 22⟩ 10 = ⟨2027, 7, 22⟩ ∧ addYears ⟨2019, 7, 22⟩ 0 = ⟨2019, 7, 22⟩ := by decide

/-- The phase-in dates are in the order of n.º 2 a)-d). -/
theorem phaseIn_ordered :
    (⟨2014, 7, 22⟩ : Date) < ⟨2016, 7, 22⟩ ∧ (⟨2016, 7, 22⟩ : Date) < ⟨2017, 7, 22⟩ ∧
    (⟨2017, 7, 22⟩ : Date) < ⟨2019, 7, 22⟩ := by decide

/-! ## DL 79/2013 arts. 7, 8, 9, 12 — duties -/

/-- Source: DL 79/2013 [decreto] art. 7 n.º 1 d), f) (vigor 2016-06-25); art. 8 n.º 3 a) (vigor 2016-06-25);
art. 9 n.º 1 f), h) (vigor 2016-06-25). Technical documentation, declaration of conformity and registers of
non-conforming/recalled EEE are kept for not less than 10 years from placing on the market. -/
def retentionOk (placed keptUntil : Date) : Bool := decide (addYears placed 10 ≤ keptUntil)

/-- Source: DL 79/2013 [decreto] art. 12 (vigor 1900-01-01). On request of the supervisory authorities, an economic
operator must identify its suppliers and customers of an EEE at least during 10 years after placing on the market:
the duty certainly binds for any request before that date. -/
def mustIdentify (r : Role) (placed request : Date) : Bool :=
  isEconomicOperator r && decide (request < addYears placed 10)

/-- Source: DL 79/2013 [decreto] art. 7 n.º 1 c) (vigor 2016-06-25). The manufacturer draws up the EU declaration
and affixes CE marking only when conformity was demonstrated by the internal production control procedure. -/
def mayAffixCE (conformityDemonstrated : Bool) : Bool := conformityDemonstrated

structure Mandate where
  includesDesignDuty : Bool      -- art. 7 n.º 1 a)
  includesTechDocDrafting : Bool
  keepsDocs10y : Bool            -- n.º 3 a)
  providesInfo : Bool            -- n.º 3 b)
  cooperates : Bool              -- n.º 3 c)
  written : Bool

/-- Source: DL 79/2013 [decreto] art. 8 n.º 1, 3 (vigor 2016-06-25). A valid mandate is written, excludes the duty
of art. 7 n.º 1 a) and the drafting of the technical documentation, and at least allows keeping the documents 10
years, providing information on reasoned request and cooperating. -/
def mandateValid (m : Mandate) : Bool :=
  m.written && !m.includesDesignDuty && !m.includesTechDocDrafting && m.keepsDocs10y && m.providesInfo &&
    m.cooperates

/-- Source: DL 79/2013 [decreto] art. 9 n.º 1 a)-e) (vigor 2016-06-25). The importer may place EEE only if it
conforms, the manufacturer applied the conformity assessment and drew up the technical documentation, met art. 7
n.º 1 g)-h) (identification, name and address), the EEE bears CE marking with the required documents, the importer
shows its own name and address, and the importer has no reason to believe it does not conform with art. 5. -/
def importerMayPlace (conforms assessed techDoc idAndAddress ceAndDocs ownNameShown suspectsNonConformity : Bool) :
    Bool :=
  conforms && assessed && techDoc && idAndAddress && ceAndDocs && ownNameShown && !suspectsNonConformity

/-- Retention to exactly the tenth anniversary suffices; one day short of it does not (example: 2020-03-01). -/
theorem retention_boundary :
    retentionOk ⟨2020, 3, 1⟩ ⟨2030, 3, 1⟩ = true ∧ retentionOk ⟨2020, 3, 1⟩ ⟨2030, 2, 28⟩ = false := by decide

/-! ## DL 79/2013 art. 19 -/

/-- Source: DL 79/2013 [decreto] art. 19 n.º 1, 2 (vigor 2019-07-01). Muito grave environmental offence: placing on
the market, by its manufacturer or importer, EEE containing substances restricted under art. 5 n.º 1 (here: placement
not allowed by `mayPlace`). Attempt and negligence are punishable, so culpa is any. -/
def art19Offence (r : Role) (placedOnMarket allowed : Bool) : Bool :=
  (r == .manufacturer || r == .importer) && placedOnMarket && !allowed

/-- Source: DL 79/2013 [decreto] art. 19 n.º 1, 2 (vigor 2019-07-01). Frame: the muito grave frame of Lei 50/2006
(`Law.Coimas.Ambiente.eff`, sixths of a cent), with the attempt flag available since attempt is punishable. -/
def art19Frame (w : Coimas.Ambiente.Who) (c : Coimas.Ambiente.Cul) (m : Coimas.Ambiente.Mods) :
    Coimas.Ambiente.Frame :=
  Coimas.Ambiente.eff .mg w c m

/-- Distributors and authorised representatives never commit this offence. -/
theorem art19_not_distributor (p a : Bool) :
    art19Offence .distributor p a = false ∧ art19Offence .authorisedRep p a = false := by
  cases p <;> cases a <;> decide

/-! ## DL 28-B/2020 -/

structure Range where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

inductive Person | singular | collective
  deriving DecidableEq, Repr

inductive Carrier | airline | airportManager | shipOperator
  deriving DecidableEq, Repr

/-- Offences of art. 3: general duties (alíneas a)-p), r)-w)); carrier per passenger (n.º 2 a)); carrier per day
(n.º 2 b)); passenger (n.º 3). -/
inductive Offence
  | general (p : Person)
  | carrierPerPassenger (c : Carrier) (passengers : Nat)
  | carrierPerDay (c : Carrier) (days : Nat)
  | passenger
  deriving DecidableEq, Repr

/-- Source: DL 28-B/2020 [corpo] art. 3 n.º 1-3 (vigor 2021-11-28). Base frames in cents: general duties 100-500 €
(singular) / 1000-10 000 € (collective); carriers 20 000-40 000 € per passenger embarked without the test or PLF
proof, or per day of non-compliance; passengers 300-800 €. -/
def baseFrame : Offence → Range
  | .general .singular => ⟨10000, 50000⟩
  | .general .collective => ⟨100000, 1000000⟩
  | .carrierPerPassenger _ n => ⟨2000000 * n, 4000000 * n⟩
  | .carrierPerDay _ n => ⟨2000000 * n, 4000000 * n⟩
  | .passenger => ⟨30000, 80000⟩

/-- Source: DL 28-B/2020 [corpo] art. 4 n.º 5 (vigor 2021-11-28). Reincidente: committed with dolo after being
notified of another offence against the same provision. -/
def reincidente (dolo notifiedSameProvision : Bool) : Bool := dolo && notifiedSameProvision

/-- Source: DL 28-B/2020 [corpo] art. 3 n.º 4, 5 (vigor 2021-11-28). Modified limit in sixths of a cent: reincidência
raises both limits by one third; negligence halves them. -/
def modLimit (recid negligent : Bool) (x : Nat) : Nat :=
  let a := 6 * x
  let a := if recid then a + a / 3 else a
  if negligent then a / 2 else a

def frame (o : Offence) (recid negligent : Bool) : Range :=
  ⟨modLimit recid negligent (baseFrame o).lo, modLimit recid negligent (baseFrame o).hi⟩

/-- Reincidência needs dolo, so the aggravated frame never meets the negligence reduction. -/
theorem recid_excludes_negligence (n : Bool) : reincidente false n = false := by cases n <;> rfl

/-- Reincidência scales the frame by exactly 4/3 (in sixths of a cent, exact). -/
theorem recid_four_thirds (o : Offence) :
    3 * (frame o true false).lo = 4 * (frame o false false).lo ∧
    3 * (frame o true false).hi = 4 * (frame o false false).hi := by
  simp only [frame, modLimit]; simp; omega

/-- A collective's minimum for general duties is twice the singular maximum. -/
theorem collective_min_vs_singular_max :
    (baseFrame (.general .collective)).lo = 2 * (baseFrame (.general .singular)).hi := by decide

/-- Source: DL 28-B/2020 [corpo] art. 4 n.º 2, 3 (vigor 2021-11-28). Voluntary payment after notification settles the
coima at the minimum of the applicable frame. -/
def voluntaryPayment (o : Offence) (recid negligent : Bool) : Nat := (frame o recid negligent).lo

/-- Source: DL 28-B/2020 [corpo] art. 4 n.º 7, 8 (vigor 2021-11-28). For carrier offences (art. 3 n.º 2) the legal
representative is notified to deposit the frame minimum within at most five working days; if no deposit is made, the
coima on conviction is the frame maximum. `none` means the ordinary measurement applies. -/
def depositRequired : Offence → Bool
  | .carrierPerPassenger _ _ | .carrierPerDay _ _ => true
  | _ => false

def depositAmount (o : Offence) (recid negligent : Bool) : Nat := (frame o recid negligent).lo

def depositTimely (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 5

def coimaIfNoDeposit (o : Offence) (recid negligent : Bool) (workingDaysAtDeposit : Option Nat) : Option Nat :=
  if depositRequired o then
    match workingDaysAtDeposit with
    | some k => if depositTimely k then none else some (frame o recid negligent).hi
    | none => some (frame o recid negligent).hi
  else none

/-- Not depositing doubles the carrier's exposure relative to the deposit (per passenger or per day). -/
theorem no_deposit_doubles (c : Carrier) (n : Nat) (r g : Bool) :
    coimaIfNoDeposit (.carrierPerPassenger c n) r g none = some (2 * depositAmount (.carrierPerPassenger c n) r g) := by
  cases r <;> cases g <;> simp [coimaIfNoDeposit, depositRequired, depositAmount, frame, modLimit, baseFrame] <;> omega

inductive Entity | GNR | PSP | PoliciaMaritima | ASAE | PoliciasMunicipais | SEF | ANAC | SGMAI
  deriving DecidableEq, Repr

/-- Source: DL 28-B/2020 [corpo] art. 5 n.º 1, 2 (vigor 2021-11-28). Supervising entities: general duties GNR, PSP,
Polícia Marítima, ASAE, municipal police; passenger test proof SEF, PSP, GNR; carrier offences of airlines and
airport managers ANAC. Ship operators' alínea q) offences are not assigned in n.º 2. -/
def supervisors : Offence → List Entity
  | .general _ => [.GNR, .PSP, .PoliciaMaritima, .ASAE, .PoliciasMunicipais]
  | .passenger => [.SEF, .PSP, .GNR]
  | .carrierPerPassenger .shipOperator _ | .carrierPerDay .shipOperator _ => []
  | .carrierPerPassenger _ _ | .carrierPerDay _ _ => [.ANAC]

/-- Source: DL 28-B/2020 [corpo] art. 5 n.º 4 (vigor 2021-11-28). SEF and PSP pass the report data to ANAC within at
most 48 hours. -/
def reportToANACTimely (hoursElapsed : Nat) : Bool := hoursElapsed ≤ 48

/-- Source: DL 28-B/2020 [corpo] art. 7 n.º 1, 2, 4 (vigor 2021-11-28). Processing entity: SGMAI for general duties
(coimas applied by its Secretary-General); ANAC for alínea q) offences under art. 3 n.º 2 by airlines and airport
managers. No entity named for passengers or ship operators. -/
def processingEntity : Offence → Option Entity
  | .general _ => some .SGMAI
  | .carrierPerPassenger .airline _ | .carrierPerPassenger .airportManager _ => some .ANAC
  | .carrierPerDay .airline _ | .carrierPerDay .airportManager _ => some .ANAC
  | _ => none

/-- Source: DL 433/1982 [corpo] art. 34 n.º 2 (vigor 1990-01-15), applicable via DL 28-B/2020 art. 9. "No silêncio da
lei" the services designated by the competent Government member are competent: modelled as the `designated` input. -/
def processingFallback (o : Offence) (designated : Entity) : Entity :=
  (processingEntity o).getD designated

/-- The art. 7 gap: passenger and ship-operator offences have no named processing entity. -/
theorem processing_gap (n : Nat) :
    processingEntity .passenger = none ∧ processingEntity (.carrierPerPassenger .shipOperator n) = none := by
  constructor <;> rfl

inductive Accessory | interdiction | publicProcurementBan | closure | fiscalCreditBenefits | subsidies
  | licenceSuspension | publicity
  deriving DecidableEq, Repr

/-- Source: DL 28-B/2020 [corpo] art. 6-A n.º 1 (vigor 2021-11-28). Accessory sanctions are available for alínea q)
offences of airlines, airport managers or ship operators, only on reincidência and when gravity and culpa justify
it (`gravityJustifies`, judgment). -/
def accessoryAvailable (o : Offence) (recid gravityJustifies : Bool) : Bool :=
  (match o with
   | .carrierPerPassenger _ _ | .carrierPerDay _ _ => true
   | _ => false) && recid && gravityJustifies

/-- Source: DL 28-B/2020 [corpo] art. 6-A n.º 2 (vigor 2021-11-28). Each accessory sanction lasts at most six months
from the final conviction decision `finalDecision`. -/
def accessoryDurationOk (finalDecision endDate : Date) : Bool :=
  decide (finalDecision ≤ endDate) && decide (endDate ≤ addMonths finalDecision 6)

inductive PublicityMeans | authorityWebsite | edital | infractorWebsite | newspapers
  deriving DecidableEq, Repr

def PublicityMeans.isInternet : PublicityMeans → Bool
  | .authorityWebsite | .infractorWebsite => true
  | _ => false

/-- Source: DL 28-B/2020 [corpo] art. 6-B n.º 1 (vigor 2021-11-28). Publicity after a final decision: authority
website; edital at the establishment for not less than 30 days; infractor's website only if it trades through an
online platform; national daily plus local/regional periodical at the infractor's expense. -/
def publicityValid (m : PublicityMeans) (finalDecision onlinePlatform : Bool) (editalDays : Nat) : Bool :=
  finalDecision &&
  match m with
  | .authorityWebsite => true
  | .edital => 30 ≤ editalDays
  | .infractorWebsite => onlinePlatform
  | .newspapers => true

/-- Source: DL 28-B/2020 [corpo] art. 6-B n.º 3 (vigor 2021-11-28). De-indexing from search engines
(whenever possible), with the reference as written, "alíneas a) e b) do n.º 1"; kept to compare. -/
def deindexLiteral (m : PublicityMeans) : Bool :=
  m.isInternet && (m == .authorityWebsite || m == .edital)

/-- Source: DL 28-B/2020 [corpo] art. 6-B n.º 3 (vigor 2021-11-28). The rule: every publicity
«através de sítios na Internet», that is, alíneas a) and c) of n.º 1. -/
def deindexPurposive (m : PublicityMeans) : Bool := m.isInternet

/-- Finding: the reference of n.º 3 to alíneas a) and b) leaves out c), the infractor's website,
which is a «sítio na Internet» and so is covered by the duty all the same. -/
theorem deindex_literal_misses_infractor_site :
    deindexLiteral .infractorWebsite = false ∧ deindexPurposive .infractorWebsite = true := by decide

/-- Finding: alínea b), which n.º 3 cites, is the edital and not a website; the reference should be
to c). -/
theorem deindex_literal_b_branch_not_internet : deindexLiteral .edital = false := by decide

/-- The 30-day minimum edital fits inside the six-month cap of art. 6-A n.º 2 for any final decision date. -/
theorem edital_fits_cap : (Date.addDays ⟨2021, 12, 1⟩ 30) ≤ addMonths ⟨2021, 12, 1⟩ 6 := by decide

/-- Source: DL 28-B/2020 [corpo] art. 8 n.º 1 (vigor 2021-11-28). Split of general-duty coimas in milli-percent:
State 50 %, deciding entity 20 %, supervising entity 30 %. -/
def splitGeneral : List Rate := [50000, 20000, 30000]

/-- Source: DL 28-B/2020 [corpo] art. 8 n.º 2 (vigor 2021-11-28). Split of alínea q) coimas: State 50 %, ANAC 25 %,
the entity issuing the report 25 %. -/
def splitQ : List Rate := [50000, 25000, 25000]

theorem splits_total : splitGeneral.foldl (· + ·) 0 = 100000 ∧ splitQ.foldl (· + ·) 0 = 100000 := by decide

/-! ## Lei 54/2005 -/

/-- Source: Lei 54/2005 [corpo] art. 9 n.º 2 (vigor 2014-06-24). A private-law entity may manage public water domain
assets only under a use title from the licensing authority. -/
def privateManagementLawful (privateEntity hasUseTitle : Bool) : Bool := !privateEntity || hasUseTitle

/-- Source: Lei 54/2005 [corpo] art. 9 n.º 3 (vigor 2014-06-24). The national water authority identifies and makes
public the beds and margins in its jurisdiction by 1 January 2016 (then keeps them updated). -/
def identificationOnTime (d : Date) : Bool := decide (d ≤ ⟨2016, 1, 1⟩)

/-- Source: Lei 54/2005 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Outer line of an adjacent zone: the line of the
100-year return-period flood, or the greatest known flood when there are no data to identify the former
(distances from the water, any unit). -/
def adjacentOuterLine (has100yData : Bool) (line100y greatestKnown : Nat) : Nat :=
  if has100yData then line100y else greatestKnown

/-- Source: Lei 54/2005 [corpo] art. 24 n.º 2, 5 (vigor 1900-01-01). Inner limit: the margin limit; in the
Autonomous Regions, if the bed limit line reaches a regional or municipal road, the bed limit. -/
def adjacentInnerLine (autonomousRegion bedLineReachesRoad : Bool) (bedLimit marginLimit : Nat) : Nat :=
  if autonomousRegion && bedLineReachesRoad then bedLimit else marginLimit

def inAdjacentZone (inner outer x : Nat) : Bool := inner ≤ x && x ≤ outer

inductive ProhibitedAct
  | destroyVegetationOrRelief (traditionalFarming : Bool)
  | dumpOrDeposit
  | obstructiveConstruction
  | subdivideBelowMinUnit
  deriving DecidableEq, Repr

/-- Source: Lei 54/2005 [corpo] art. 25 n.º 2 (vigor 1900-01-01). Interdictions in prohibited-building areas
(traditional farming excepted from alínea a)). -/
def prohibitedInForbiddenArea : ProhibitedAct → Bool
  | .destroyVegetationOrRelief trad => !trad
  | _ => true

/-- Source: Lei 54/2005 [corpo] art. 25 n.º 5, 6 (vigor 1900-01-01). A building in a conditioned-building area is
allowed only with a water-use authorisation, if it complements licensed buildings or lies in approved plans, flood
effects are minimised, and its lowest floor is strictly above the 100-year flood level. -/
def conditionedBuildingAllowed (authorised complementOrPlanned floodMitigated : Bool) (lowestFloor flood100 : Int) :
    Bool :=
  authorised && complementOrPlanned && floodMitigated && decide (lowestFloor > flood100)

/-- Source: Lei 54/2005 [corpo] art. 25 n.º 7 (vigor 1900-01-01). Acts or licences that breach the regime are null. -/
def actValid (respectsRegime : Bool) : Bool := respectsRegime

/-- Source: Lei 54/2005 [corpo] art. 25 n.º 9 (vigor 1900-01-01). Plans, urbanisation contracts and urban operations
in areas next to the sea or watercourses not yet classified need a favourable opinion of the water authority when
inside the 100-year flood limit, or within 100 m of the margin line when that limit is unknown. -/
def opinionRequired (classified : Bool) (flood100Limit : Option Nat) (distanceFromMargin : Nat) : Bool :=
  !classified &&
  match flood100Limit with
  | some l => distanceFromMargin ≤ l
  | none => distanceFromMargin ≤ 100

/-- Source: Lei 54/2005 [corpo] art. 25 n.º 10 b) (vigor 1900-01-01). Companies continuing embargoed works may be
barred from public tenders for at most two years. -/
def tenderBanOk (start endDate : Date) : Bool := decide (start ≤ endDate) && decide (endDate ≤ addYears start 2)

/-- Floor exactly at the 100-year level fails n.º 6. -/
theorem floor_at_flood_level_fails (a b c : Bool) (h : Int) : conditionedBuildingAllowed a b c h h = false := by
  simp [conditionedBuildingAllowed]

/-- Source: Lei 54/2005 [corpo] art. 26 n.º 3 (vigor 1900-01-01). Split of coimas: State 55 %, applying authority
35 %, reporting entity 10 % (milli-percent). -/
def split54 : List Rate := [55000, 35000, 10000]

theorem split54_total : split54.foldl (· + ·) 0 = 100000 := by decide

/-- Source: Lei 54/2005 [corpo] art. 26 n.º 1, 2, 4 (vigor 1900-01-01). Breach of art. 25 by owners, holders of real
rights of use, tenants, or their agents is an offence; the coima lies within the Lei da Água frame (`lo`, `hi`,
parameters); attempt and negligence are always punishable. -/
def art26Liable (ownerHolderTenantOrAgent breachedArt25 : Bool) : Bool := ownerHolderTenantOrAgent && breachedArt25

def art26CoimaOk (lo hi amount : Nat) : Bool := lo ≤ amount && amount ≤ hi

/-! ## DL 495/1988 -/

/-- Source: DL 495/1988 [corpo] art. 1 n.º 2, 3 (vigor 1994-12-29). A holding is an indirect exercise of economic
activity when it is not occasional (held over one year, or otherwise shown not occasional) and reaches at least 10 %
of the voting capital, directly or through companies the SGPS dominates. `votingPermille` in tenths of a percent. -/
def qualifyingHolding (heldDays : Nat) (otherwiseNotOccasional : Bool) (votingPermille : Nat) : Bool :=
  (heldDays > 365 || otherwiseNotOccasional) && votingPermille ≥ 100

/-- Source: DL 495/1988 [corpo] art. 3 n.º 3, 4 (vigor 1998-12-02). Holdings under 10 % are allowed only:
a) up to 30 % of the value of the ≥10 % holdings in the last approved balance (in the incorporation year, that year's
balance); b) acquisition value of each holding not below 1 million contos; c) from merger or demerger of the
participated company; d) company under a subordination contract with the SGPS. Values in contos. -/
def smallHoldingAllowed (smallTotalValue qualifyingTotalValue acquisitionValue : Nat)
    (fromMergerOrDemerger subordinationContract : Bool) : Bool :=
  decide (10 * smallTotalValue ≤ 3 * qualifyingTotalValue) || decide (acquisitionValue ≥ 1000000) ||
    fromMergerOrDemerger || subordinationContract

/-- Source: DL 495/1988 [corpo] art. 3 n.º 5, 6 (vigor 1998-12-02). Exceeding the 30 % limit must be regularised
within six months of its occurrence, extendable by reasoned order of the Minister of Finance. -/
def regularisationDeadline (exceeded : Date) (ministerExtension : Option Date) : Date :=
  ministerExtension.getD (addMonths exceeded 6)

/-- The 30 % cap is exact: a small-holdings value of 30 % of the qualifying value passes, a unit more fails
(other routes closed). -/
theorem cap_boundary (q : Nat) :
    smallHoldingAllowed (3 * q) (10 * q) 0 false false = true ∧
    smallHoldingAllowed (3 * q + 1) (10 * q) 0 false false = false := by
  simp [smallHoldingAllowed]; omega

/-- A one-year holding (365 days) is not yet deemed non-occasional by n.º 3. -/
theorem one_year_not_enough : qualifyingHolding 365 false 500 = false := by decide

end Law.Acts.Varios.P1803
