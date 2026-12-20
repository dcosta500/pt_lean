import Law.Common
import Law.Prazos.Counting

/-!
# DL 151/2005 — medicated feedingstuffs for animals (alimentos medicamentosos), batch 007

## Articles formalized ([corpo])
2 (definitions with a decidable content: e) mineral feed, ≥ 40 % total ash; g) farm animals;
u) daily ration referred to 12 % moisture), 5 (requirements of manufacturing units; records kept 5 years
from the last entry), 6 (manufacturing authorization: eligibility, application contents, 30 / 20 dias úteis
for inspection and decision, derogation for autoprodutores), 7 (5-year validity from the registration
number, renewal request at least 90 days before expiry or caducidade, revocation), 8 (packaging: non-recoverable
packaging, recoverable containers of at least 200 kg, tankers), 11 (prescription validity 30 days, one
month of treatment, triplicate, 10-day registration, 5-year retention, 5-day loss report), 13 (distributor
requirements, 5-year retention, pre-packed supply only), 14 (distribution authorization, 30 / 20 dias úteis,
n.º 7 referral), 15 (intra-EU introduction: four conditions, 48 h prior notice, certificate forwarded within
5 days, copy kept 5 years; treated animals), 21 (every listed conduct is a grave economic contra-ordenação;
attempt and negligence punishable), 22 (accessory sanctions; 2-year maximum for b) and c)), 27 n.ºs 3–4
(price despacho published by the end of the preceding year; 5-day loss report), 28 (180 days from entry into
force for existing manufacturers to apply), 30 (entry into force 180 days after publication).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* DL 151/2005 art. 10 n.º 1 (supply only "mediante receita") — used for the note on art. 21 g).
* DL 433/1982 (RGCO) art. 21 n.º 2 — 2-year maximum for suspension of authorizations (`rgcoAccessoryMaxMonths`).
* The RJCE (DL 9/2021) annex fixing the amount of a grave economic contra-ordenação is NOT in the DB
  (only its [decreto] amending articles are): the coima amounts of art. 21 are not encoded, only the class.

## Modelling choices and readings
* Days are `Nat` day numbers (`Date.toDays`); periods "de N dias" are continuous, start day excluded
  (end = start + N). Year periods use `Prazos.addMonths` (same day, or last day of the month).
* "Dias úteis" (arts. 6, 14) are counted with `Prazos.cpaEnd C false` (business days, start excluded, end on
  a closed day rolled forward) for an arbitrary calendar `C`.
* Art. 30 "180 dias após a sua publicação": entry into force on publication date + 180 days
  (2006-02-26). Art. 28: 180 days counted from that day (2006-08-25). Art. 28 is spent (2006).
* Matters of judgment ("apropriadas e suficientes", "adequada", "justificadas") are `Bool` inputs.
* Art. 2 g): the clause "na medida em que tenham sido criadas numa exploração" is read as applying only to the
  last group (aquatic, apicultural and avian species, `FarmReading.lastGroup`); the alternative reading
  (it qualifies every group) is `FarmReading.allGroups`; they differ exactly for domestic/wild animals of the
  listed species not raised on a farm (`farm_readings_differ`).

## Findings
* `dist_literal_never_lapses`, `dist_readings_differ`: the reference in art. 14 n.º 7 is incomplete.
  It applies to the «alterações, renovações e revogações» of the distribution authorizations «as
  mesmas exigências impostas à autorização de fabrico, […] constantes dos artigos 5.º e 6.º». The
  five-year validity, the renewal and the revocation of the manufacturing authorization are in
  art. 7, which is not named; art. 6 n.º 8 covers only the alterations. Only the reference is wrong:
  the mention of «renovações e revogações» makes sense only with art. 7, so it is not claimed that a
  distribution authorization has no term, never lapses or cannot be revoked.

## Notes (not findings)
* Art. 21 g) is conjunctive: "sem prescrição médico-veterinária e em desrespeito pelas condições estabelecidas
  no artigo 10.º". Since art. 10 n.º 1 itself requires the receita, the conjunction collapses to "sem
  prescrição" (`g_collapses`); supplying in excess of the prescribed quantity is caught by i) (art. 12 n.º 2).
* Art. 21 t) (five-year retention of prescriptions) overlaps h) (art. 11 procedure, incl. n.º 3). Art. 21 has no
  item for an alteration made without prior authorization (art. 6 n.º 8); manufacturing after caducidade
  (art. 7 n.º 2) falls under d).
* Art. 22 n.º 2 caps only b) and c); for d) (suspension) the RGCO art. 21 n.º 2 cap of two years applies.
* Art. 13 n.º 1 e) gives no start for the 5 years (contrast art. 5 h)); the start is an input.
* Art. 6 n.º 10 derogates art. 3 for autoprodutores but not n.º 2 ("só ... estabelecimentos aprovados ... para
  o fabrico de alimentos compostos"); the derogation is encoded as replacing the n.º 2 condition, as intended.
* Art. 7 n.º 2 sets only a latest date for renewal (90 days before expiry), no earliest one.
* Art. 11 n.º 4 and art. 27 n.º 4 impose the same 5-day loss report on the vet.

## Left out
None.
-/

namespace Law.Acts.DL_151_2005.P007

open Law Law.Prazos

/-! ## Art. 2 — definitions -/

/-- Source: DL 151/2005 [corpo] art. 2 e) (vigor 1900-01-01). Mineral feed: complementary feed mainly of
minerals with at least 40 % total ash (`ashMilliPct` in milli-percent of the feed). -/
def mineralAshMin : Rate := 40000

/-- Source: DL 151/2005 [corpo] art. 2 e) (vigor 1900-01-01). Whether a feed is an «alimento mineral». -/
def isMineralFeed (complementary mainlyMinerals : Bool) (ashMilliPct : Rate) : Bool :=
  complementary && mainlyMinerals && decide (mineralAshMin ≤ ashMilliPct)

theorem mineral_cliff : isMineralFeed true true 39999 = false ∧ isMineralFeed true true 40000 = true := by
  decide

/-- Species groups named in art. 2 g). -/
inductive Species
  | bovine | swine | ovine | caprine | solipede | rabbit | poultry   -- first list
  | aquatic | apicultural | avian                                     -- last group
  | other
  deriving DecidableEq, Repr

def Species.firstList : Species → Bool
  | .bovine | .swine | .ovine | .caprine | .solipede | .rabbit | .poultry => true
  | _ => false

def Species.lastGroup : Species → Bool
  | .aquatic | .apicultural | .avian => true
  | _ => false

inductive FarmReading | lastGroup | allGroups deriving DecidableEq, Repr

/-- Source: DL 151/2005 [corpo] art. 2 g) (vigor 1900-01-01). «Animais de exploração»: domestic animals of
the first list (or wild animals of those species), and aquatic, apicultural and avian species "na medida em
que tenham sido criadas numa exploração". `domestic` covers both domestic and wild animals of the first list. -/
def isFarmAnimal (r : FarmReading) (s : Species) (raisedOnFarm : Bool) : Bool :=
  match r with
  | .lastGroup => s.firstList || (s.lastGroup && raisedOnFarm)
  | .allGroups => (s.firstList || s.lastGroup) && raisedOnFarm

/-- The two readings of the trailing clause of art. 2 g) differ exactly for first-list animals not raised on
a farm. -/
theorem farm_readings_differ (s : Species) (f : Bool) :
    isFarmAnimal .lastGroup s f ≠ isFarmAnimal .allGroups s f ↔ (s.firstList = true ∧ f = false) := by
  cases s <;> cases f <;> decide

/-- Source: DL 151/2005 [corpo] art. 2 u) (vigor 1900-01-01). Daily ration referred to 12 % moisture: a mass
`m` with moisture `w` milli-percent corresponds to `m·(100 % − w)/(100 % − 12 %)` at 12 % moisture
(returned exactly as numerator/denominator). -/
def rationRefMoisture : Rate := 12000
def massAt12 (m : Int) (w : Rate) : Int × Int := (m * (100000 - w), 100000 - rationRefMoisture)

/-! ## Art. 5 — manufacturing units -/

/-- Source: DL 151/2005 [corpo] art. 5 a)–g) (vigor 1900-01-01). Requirements for a compound-feed unit that
wants to manufacture medicated feed (each item a judgment or fact input). -/
structure UnitReqs where
  facilitiesAdequate : Bool       -- a)
  staffQualified : Bool           -- b)
  hygieneGMP : Bool               -- c)
  lockedSeparateStorage : Bool    -- d)
  qualityControlPlan : Bool       -- e)
  dailyRecords : Bool             -- f)
  distributorRecorded : Bool      -- g)
  deriving DecidableEq, Repr

def UnitReqs.ok (u : UnitReqs) : Bool :=
  u.facilitiesAdequate && u.staffQualified && u.hygieneGMP && u.lockedSeparateStorage &&
  u.qualityControlPlan && u.dailyRecords && u.distributorRecorded

/-- Source: DL 151/2005 [corpo] art. 5 h) (vigor 1900-01-01). Records of f) and g) kept five years from the
date of the last entry: last day of retention. -/
def art5RetentionEnd (lastEntry : Date) : Date := addMonths lastEntry 60

/-! ## Art. 6 — manufacturing authorization -/

/-- Source: DL 151/2005 [corpo] art. 6 n.ºs 3–4 (vigor 1900-01-01). Application: identification of applicant
and responsible vet, compound-feed approval number, storage plan (identification, physical separation,
hygiene, restricted access), proof of fee payment. -/
structure MfgApplication where
  applicantId : Bool
  vetId : Bool
  approvalNumber : Bool
  planIdentification : Bool
  planSeparation : Bool
  planHygiene : Bool
  planRestrictedAccess : Bool
  feePaid : Bool
  deriving DecidableEq, Repr

def MfgApplication.complete (a : MfgApplication) : Bool :=
  a.applicantId && a.vetId && a.approvalNumber && a.planIdentification && a.planSeparation &&
  a.planHygiene && a.planRestrictedAccess && a.feePaid

/-- Source: DL 151/2005 [corpo] art. 6 n.ºs 1, 2, 10 (vigor 1900-01-01). The director-general may grant the
authorization only to an officially approved compound-feed establishment (n.º 2) or, by derogation, to an
autoprodutor with additional guarantees stated in the despacho that meets arts. 4 and 5 (n.º 10); the
application must be complete and the inspection favourable; the grant itself remains discretionary
(`dgDecides`). -/
def mfgGrantable (approvedCompound autoprodutor extraGuarantees meetsArt4 : Bool) (u : UnitReqs)
    (a : MfgApplication) (inspectionOk dgDecides : Bool) : Bool :=
  let eligible := approvedCompound || (autoprodutor && extraGuarantees && meetsArt4)
  eligible && u.ok && a.complete && inspectionOk && dgDecides

/-- Source: DL 151/2005 [corpo] art. 6 n.º 5 (vigor 1900-01-01). Inspection within 30 dias úteis of the receipt
of the application (day number of the last day). -/
def mfgInspectionDeadline (C : Cal) (receipt : Nat) : Nat := cpaEnd C false receipt 30

/-- Source: DL 151/2005 [corpo] art. 6 n.º 6 (vigor 1900-01-01). Result and despacho communicated within 20 dias
úteis of the inspection. -/
def mfgDecisionDeadline (C : Cal) (inspection : Nat) : Nat := cpaEnd C false inspection 20

/-- Whatever the holiday calendar, the 30 + 20 dias úteis of art. 6 n.ºs 5–6 (inspection on its last day)
take at least 66 calendar days from receipt (40 + 26 weekend-only floor). -/
theorem mfg_procedure_at_least_66 (C : Cal) (r : Nat) :
    r + 66 ≤ mfgDecisionDeadline C (mfgInspectionDeadline C r) := by
  have h1 := cpa_weekend_floor C r 30 (by decide)
  have h2 := cpa_weekend_floor C (mfgInspectionDeadline C r) 20 (by decide)
  unfold mfgDecisionDeadline mfgInspectionDeadline at *
  omega

/-! ## Art. 7 — validity, renewal, revocation -/

/-- Source: DL 151/2005 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Five-year validity counted from the date the
registration number (art. 6 n.º 7) is assigned: day on which validity ends. -/
def mfgExpiry (registration : Date) : Date := addMonths registration 60

/-- Source: DL 151/2005 [corpo] art. 7 n.º 2 (vigor 1900-01-01). A renewal request (with proof of the fee) is
timely iff filed at least 90 days before expiry (day numbers). -/
def renewalTimely (expiry request : Nat) (feeProof : Bool) : Bool :=
  feeProof && decide (request + 90 ≤ expiry)

/-- Source: DL 151/2005 [corpo] art. 7 n.ºs 2–3 (vigor 1900-01-01). The authorization is in force on day `d`
unless it has lapsed (expiry reached without a timely renewal request) or been revoked (conditions of the
authorization no longer observed, at any moment). -/
def mfgInForce (registration : Date) (renewalReq : Option (Nat × Bool)) (conditionsBreached : Bool)
    (d : Nat) : Bool :=
  let e := (mfgExpiry registration).toDays
  let renewed := match renewalReq with
    | some (r, fee) => renewalTimely e r fee
    | none => false
  !conditionsBreached && (decide (d < e) || renewed)

/-- A request filed 89 days before expiry no longer saves the authorization (caducidade). -/
theorem renewal_cliff (e : Nat) (h : 90 ≤ e) :
    renewalTimely e (e - 90) true = true ∧ renewalTimely e (e - 89) true = false := by
  simp [renewalTimely]; omega

/-! ## Art. 8 — packaging -/

/-- Kind of container in art. 8. -/
inductive Pack | nonRecoverable | recoverable | tanker deriving DecidableEq, Repr

/-- Source: DL 151/2005 [corpo] art. 8 n.º 1 (vigor 1900-01-01). Minimum capacity of a recoverable container,
in kg. -/
def recoverableMinKg : Nat := 200

/-- Source: DL 151/2005 [corpo] art. 8 n.ºs 1–4 (vigor 1900-01-01). Medicated feed may be placed on the market
only in: non-recoverable packaging of resistant material, closed so that opening prevents reuse (n.ºs 1–2);
recoverable containers of at least 200 kg, closed tamper-evidently and cleaned before reuse (n.ºs 1, 3, 4); or
tankers that do not alter the feed, cleaned before reuse (n.ºs 1, 4). -/
def packagingOk (p : Pack) (capacityKg : Nat) (resistant closedNoReuse tamperEvident noAlteration
    cleanedBeforeReuse : Bool) : Bool :=
  match p with
  | .nonRecoverable => resistant && closedNoReuse
  | .recoverable => decide (recoverableMinKg ≤ capacityKg) && tamperEvident && cleanedBeforeReuse
  | .tanker => noAlteration && cleanedBeforeReuse

theorem recoverable_199_never (a b c d e : Bool) : packagingOk .recoverable 199 a b c d e = false := by
  simp [packagingOk, recoverableMinKg]

/-! ## Art. 11 — prescriptions -/

/-- Source: DL 151/2005 [corpo] art. 11 n.º 1 a)–f) (vigor 2008-09-27). A prescription is regular iff issued
in triplicate, used within 30 days of issue (start day excluded), for a single treatment, for no more than one
month of treatment, all fields filled in, and with the vet's vinheta. `treatmentDays ≤ monthDays` where
`monthDays` is the length of the month of treatment (input). -/
def prescriptionValidityDays : Nat := 30

def prescriptionOk (triplicate singleTreatment allFields vinheta : Bool) (issue use treatmentDays monthDays : Nat) :
    Bool :=
  triplicate && singleTreatment && allFields && vinheta &&
  decide (issue ≤ use) && decide (use ≤ issue + prescriptionValidityDays) && decide (treatmentDays ≤ monthDays)

/-- Source: DL 151/2005 [corpo] art. 11 n.º 2 (vigor 2008-09-27). Manufacturer/distributor registers the
prescription within 10 days (start: receipt of the prescription, input). -/
def registrationDeadline (receipt : Nat) : Nat := receipt + 10

/-- Source: DL 151/2005 [corpo] art. 11 n.º 3 (vigor 2008-09-27). Vet, manufacturer, distributor and buyer keep
their copies five years from the date of prescription. -/
def prescriptionRetentionEnd (prescribed : Date) : Date := addMonths prescribed 60

/-- Source: DL 151/2005 [corpo] art. 11 n.º 4 (vigor 2008-09-27). Loss/destruction of prescriptions reported
by the vet to DGV within 5 days (start: the fact, input). -/
def lossReportDeadline11 (fact : Nat) : Nat := fact + 5

/-- A prescription used on day 31 after issue is irregular whatever else holds. -/
theorem prescription_day31 (a b c d : Bool) (i t m : Nat) : prescriptionOk a b c d i (i + 31) t m = false := by
  simp [prescriptionOk, prescriptionValidityDays]

/-! ## Art. 13 — distributors -/

/-- Source: DL 151/2005 [corpo] art. 13 n.ºs 1 a)–d) and 2 (vigor 1900-01-01). Distributor requirements, and
supply only of pre-packed feed ready for use labelled with conditions of use and the safety interval. -/
structure DistReqs where
  storageTransportStaff : Bool   -- a)
  goodDistributionPractice : Bool -- b)
  lockedStorage : Bool           -- c)
  records : Bool                 -- d)
  deriving DecidableEq, Repr

def DistReqs.ok (r : DistReqs) : Bool :=
  r.storageTransportStaff && r.goodDistributionPractice && r.lockedStorage && r.records

def distSupplyOk (r : DistReqs) (prePacked readyForUse labelUse labelSafetyInterval : Bool) : Bool :=
  r.ok && prePacked && readyForUse && labelUse && labelSafetyInterval

/-- Source: DL 151/2005 [corpo] art. 13 n.º 1 e) (vigor 1900-01-01). Records of d) kept for five years (start
not stated: input). -/
def distRetentionEnd (start : Date) : Date := addMonths start 60

/-! ## Art. 14 — distribution authorization -/

/-- Source: DL 151/2005 [corpo] art. 14 n.ºs 1–2 (vigor 1900-01-01). Distribution needs the director-general's
authorization on an application identifying applicant, responsible vet and activity, with the storage plan and
proof of the fee. -/
def distGrantable (applicantId vetId activity plan feePaid inspectionOk dgDecides : Bool) : Bool :=
  applicantId && vetId && activity && plan && feePaid && inspectionOk && dgDecides

/-- Source: DL 151/2005 [corpo] art. 14 n.ºs 3–4 (vigor 1900-01-01). Inspection within 30 dias úteis of receipt;
communication within 20 dias úteis of the inspection. -/
def distInspectionDeadline (C : Cal) (receipt : Nat) : Nat := cpaEnd C false receipt 30
def distDecisionDeadline (C : Cal) (inspection : Nat) : Nat := cpaEnd C false inspection 20

/-- Readings of the referral in art. 14 n.º 7 ("artigos 5.º e 6.º"). -/
inductive Ref14 | literal | arts6and7 deriving DecidableEq, Repr

/-- Source: DL 151/2005 [corpo] art. 14 n.º 7 (vigor 1900-01-01). Expiry of a distribution authorization:
under the literal referral to arts. 5–6 no term applies (`none`); if the referral is read as covering art. 7,
the five-year term from the registration number applies. -/
def distExpiry (r : Ref14) (registration : Date) : Option Date :=
  match r with
  | .literal => none
  | .arts6and7 => some (addMonths registration 60)

/-- Source: DL 151/2005 [corpo] art. 14 n.º 7 (vigor 1900-01-01). Has the distribution authorization lapsed on
day `d` (no timely renewal)? -/
def distLapsed (r : Ref14) (registration : Date) (timelyRenewal : Bool) (d : Nat) : Bool :=
  match distExpiry r registration with
  | none => false
  | some e => !timelyRenewal && decide (e.toDays ≤ d)

/-- Finding: the reference of art. 14 n.º 7 leaves out art. 7. The theorem proves that the printed
articles (5 and 6) give no term; it is not claimed that a distribution authorization never
lapses. -/
theorem dist_literal_never_lapses (reg : Date) (t : Bool) (d : Nat) : distLapsed .literal reg t d = false := rfl

/-- Why the missing reference matters: with and without art. 7 the result differs for every
authorization not renewed in time, from its fifth anniversary. -/
theorem dist_readings_differ (reg : Date) (d : Nat) (h : (addMonths reg 60).toDays ≤ d) :
    distLapsed .literal reg false d ≠ distLapsed .arts6and7 reg false d := by
  simp [distLapsed, distExpiry, h]

/-! ## Art. 15 — intra-EU trade -/

/-- Source: DL 151/2005 [corpo] art. 15 n.º 1 a) iii) (vigor 1900-01-01). Prior notice at least 48 hours
before introduction (times in hours). -/
def noticeHours : Nat := 48

/-- Source: DL 151/2005 [corpo] art. 15 n.º 1 a) i)–iv) (vigor 1900-01-01). Introduction of medicated feed
allowed iff made according to the act from authorised premixes of composition similar to those authorised in
Portugal, acquired through an authorised distributor, notified by it to the DG and the regional director at
least 48 h in advance with the consignee indicated, and accompanied by the annex certificate. -/
def introductionOk (madeOk similarComposition viaAuthDistributor consigneeIndicated certificate : Bool)
    (noticeAt arrivalAt : Nat) : Bool :=
  madeOk && similarComposition && viaAuthDistributor && consigneeIndicated && certificate &&
  decide (noticeAt + noticeHours ≤ arrivalAt)

/-- Source: DL 151/2005 [corpo] art. 15 n.º 1 a) iv) (vigor 1900-01-01). Consignee forwards the original
certificate and a copy within 5 days of receipt, and keeps a third copy five years. -/
def certForwardDeadline (receipt : Nat) : Nat := receipt + 5
def certCopyRetentionEnd (receipt : Date) : Date := addMonths receipt 60

/-- Source: DL 151/2005 [corpo] art. 15 n.º 1 b) (vigor 1900-01-01). Treated farm animals or their products
may enter if fed medicated feed made under art. 4, subject to the residue and hormone rules (inputs). -/
def treatedAnimalsOk (fedArt4Feed residueRulesOk hormoneRulesOk : Bool) : Bool :=
  fedArt4Feed && residueRulesOk && hormoneRulesOk

theorem notice_47h_too_late (a b c d e : Bool) (t : Nat) : introductionOk a b c d e t (t + 47) = false := by
  simp [introductionOk, noticeHours]

/-! ## Art. 21 — contra-ordenações -/

/-- The conducts listed in art. 21 n.º 1 a)–t). -/
inductive Offence
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t
  deriving DecidableEq, Repr

inductive EconClass | leve | grave | muitoGrave deriving DecidableEq, Repr

/-- Source: DL 151/2005 [corpo] art. 21 n.º 1 (vigor 2021-07-28). Every listed conduct is a grave economic
contra-ordenação under the RJCE (amounts not in the DB). -/
def offenceClass (_ : Offence) : EconClass := .grave

/-- Source: DL 151/2005 [corpo] art. 21 n.º 2 (vigor 2021-07-28). Attempt and negligence are punishable. -/
def attemptPunishable : Bool := true
def negligencePunishable : Bool := true

/-- Source: DL 151/2005 [corpo] art. 21 n.º 1 g) (vigor 2021-07-28). Supply "sem prescrição
médico-veterinária e em desrespeito pelas condições estabelecidas no artigo 10.º" (literal conjunction);
`art10Breach` is the breach of any art. 10 condition. -/
def offenceG (withPrescription art10Breach : Bool) : Bool := !withPrescription && art10Breach

/-- Source: DL 151/2005 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Supply without receita is itself a breach of
art. 10 (other art. 10 conditions: `otherBreach`). -/
def art10Breach (withPrescription otherBreach : Bool) : Bool := !withPrescription || otherBreach

/-- Note: given art. 10 n.º 1, item g) reduces to supply without prescription. -/
theorem g_collapses (p o : Bool) : offenceG p (art10Breach p o) = !p := by
  cases p <;> cases o <;> rfl

/-! ## Art. 22 — accessory sanctions -/

inductive Accessory | forfeiture | interdiction | closure | suspension deriving DecidableEq, Repr

/-- Source: DL 433/1982 [corpo] art. 21 n.º 2 (vigor 1995-10-01). RGCO: interdiction, closure and suspension
last at most two years from the final decision. -/
def rgcoAccessoryMaxMonths : Nat := 24

/-- Source: DL 151/2005 [corpo] art. 22 n.ºs 1–2 (vigor 1900-01-01). Accessory sanctions (cumulative with the
coima, by gravity and fault): b) and c) at most two years from the final decision; d) capped by RGCO art. 21
n.º 2; a) forfeiture has no duration. -/
def accessoryMaxMonths : Accessory → Option Nat
  | .forfeiture => none
  | .interdiction => some 24
  | .closure => some 24
  | .suspension => some rgcoAccessoryMaxMonths

def accessoryDurationOk (s : Accessory) (months : Nat) : Bool :=
  match accessoryMaxMonths s with
  | none => true
  | some k => decide (months ≤ k)

/-! ## Art. 27 — RAMA and vinheta -/

/-- Source: DL 151/2005 [corpo] art. 27 n.º 3 (vigor 2008-09-27). The annual price despacho applies in year `y`
only if published by the end of year `y − 1`. -/
def priceDespachoApplies (published : Date) (y : Nat) : Bool := decide (published ≤ (⟨y - 1, 12, 31⟩ : Date))

/-- Source: DL 151/2005 [corpo] art. 27 n.º 4 (vigor 2008-09-27). Loss of RAMA or vinheta reported by the vet
within at most 5 days (start: the fact, input). -/
def lossReportDeadline27 (fact : Nat) : Nat := fact + 5

/-! ## Arts. 28 and 30 — transitional period, entry into force -/

/-- Publication: Diário da República n.º 166/2005, Série I-A, 2005-08-30 (DB header of the act). -/
def publication : Date := ⟨2005, 8, 30⟩

/-- Source: DL 151/2005 [corpo] art. 30 (vigor 1900-01-01). Entry into force 180 days after publication. -/
def entryIntoForce : Date := Date.addDays publication 180

/-- Source: DL 151/2005 [corpo] art. 28 (vigor 1900-01-01). Units and autoprodutores already manufacturing at
publication have 180 days from entry into force to apply for the art. 6 authorization. -/
def adaptationDeadline : Date := Date.addDays entryIntoForce 180

def adaptationRequestTimely (manufacturingAtPublication : Bool) (request : Date) : Bool :=
  manufacturingAtPublication && decide (request ≤ adaptationDeadline)

theorem dates : entryIntoForce = ⟨2006, 2, 26⟩ ∧ adaptationDeadline = ⟨2006, 8, 25⟩ := by
  decide +kernel

end Law.Acts.DL_151_2005.P007
