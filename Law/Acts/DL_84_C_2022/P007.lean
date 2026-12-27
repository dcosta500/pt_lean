import Law.Common
import Law.Prazos.Auxiliares

/-!
# DL 84-C/2022 (serviço eletrónico europeu e nacional de portagem, SEEP / SENP), batch 007

## Articles formalized
* 4: access requirements a)-f), the extra CSC art. 4 step for entities without seat in Portugal, five-year
  authorization that lapses if not renewed, renewal requested ≥ 120 days before expiry, registration = issue date.
* 5: technical dossier (CE declaration / certificate, Reg. 2020/204 certifications, three-year experience record;
  partners' record when the entity is less than 24 months old).
* 6: financial capacity: guarantee ≥ 3 % of the annual toll revenue base, ≥ 500 000 € for entities under 24 months,
  assets > liabilities, and the payment-services exemption (n.º 5).
* 8: good repute: who declares (entity, or its managers when under 24 months old), the eight negative conditions,
  the two-year look-back of f), and the n.º 2 relief for cancelled or justified-despite convictions.
* 10: SEEP recognition: four Member States within 36 months, full coverage of a State within 24 months of the
  first contract (sectors of non-compliant toll chargers excluded), 60-day duty to contract, mediation trigger,
  loss of the SEEP authorization and survival of the SENP one.
* 11: SENP scope (all sectors, or only exclusively-electronic sectors for post-payment), 12-month deadline, loss,
  and the start-of-activity condition.
* 12: 30-day publication of coverage after registration.
* 15 and 30: accreditation at least one month before the start of a new / modified system, plan published at
  least one month before; non-discrimination of the sector regulation; acceptance of CE-marked components.
* 19: mediation deadlines (10 working days, 30 days, six months).
* 23: 30-day window for the AMT to object to adhesion contracts, silence = favourable.
* 25: which plate may use which payment system, the 15-working-day post-payment window (+1 working day under
  n.º 11), same-day bundling, administrative and adhesion costs, survival of the right to collect, plate-image
  destruction.
* 28 and 54 n.º 1-3: on-board equipment technologies, the 5,8 GHz-only exception for light vehicles until
  2027-12-31, LDR equipment, heavy vehicles.
* 32: notification within 10 working days. 33: committee opinion within three months.
* 37: data within two working days, report to the IMT on failure.
* 40 and 41: conditions for the IRN data transfer, deletion on payment or eight years after transfer, the
  eight-year storage limit and the closed list of purposes.
* 46: coima frame 2 000,00 € - 44 891,81 €; negligence capped at half the maximum through RGCO art. 17 n.º 4
  (DL 433/1982 art. 17, read in this session), applicable by art. 46 n.º 1.
* 49: 20 / 20 / 60 split of fines, the fiscalizing entity's share reverting to the State.
* 51: report due 2023-04-19 and every three years thereafter.
* 54: entry into force 2023-01-08 (art. 56, read in this session: "30.º dia seguinte ao da sua publicação";
  publication 2022-12-09 per the DB header), the two-year transitional periods of n.º 6-7, automatic
  authorization of pre-existing entities (n.º 4-5).

## Modelling choices and readings
* General rule, art. 50 (vigor 1900-01-01), n.º 2: «Os prazos referidos no presente decreto-lei são
  contínuos, com exceção dos que são estabelecidos expressamente em dias úteis.» N.º 1: «Aos casos
  omissos, aplicam-se as normas do Código do Procedimento Administrativo». N.º 2 leaves open the day
  of the event, which is not counted, and an end on a day on which the service is closed, which
  moves to the next working day (DL 4/2015 [anexo] art. 87 b) and f)).
* So the periods of the AMT (19 n.ºs 4 and 6, 23 n.º 4) are consecutive, and their end is
  transferred.
* No transfer where nothing is done before a service, so the end may be a Sunday or a holiday: the
  60 days for the toll charger to contract (10 n.º 6), the publication on the provider's own
  platform (12 n.º 3), the opinion of the Electronic Toll Committee, a body of the Union (33 n.º 4),
  the report to the Commission, with a fixed date (51), the adaptation periods (54 n.ºs 6-7), the
  validity of the authorization (4 n.º 4) and the keeping of data (40, 41). The notices of 4 n.º 6
  (120 days), 15 and 30 (one month) are counted backwards, in consecutive days or months, and only
  have to have run.
* The 36, 24 and 12 months of 10 and 11 run from the date of the registration or of the first
  contract, and are consecutive. «Demonstram, no prazo de» is read as an act before the IMT, which
  registers the provider: an end on a day on which it is closed moves (`monthsDeadline`), and the
  period has only passed the day after. In the other reading nothing moves.
* Art. 56 (entry into force) fixes the day on which the act starts to bind: calendar days.
* Periods in working days are modelled by the index of the working day on which the act happens (1 = first working
  day after the trigger); the holiday calendar is outside the text.
* Month and year arithmetic: `addMonths` clamps the day to the month length; `addYears` keeps month and day (a
  29 February start gives the non-existent 29 February, still correctly ordered by `Date.key`).
* 4 n.º 6 "com a antecedência de 120 dias": read as at least 120 days before expiry.
* 6 n.º 3 "valor mínimo de 500 000": read as a floor on the n.º 1 c) guarantee (required = max(3 %, 500 000 €)).
* 6 n.º 1 c): the revenue base (estimated, or collected in the previous year) is an input.
* 28 n.º 4 read as: a SEEP on-board unit must support all three technologies of n.º 1, save the n.º 8 exception.
* 54 n.º 1 ("enquanto se mantiverem funcionais", no end date) vs n.º 2 (acceptance obligation until 2027-12-31):
  read as a permission and an obligation, which differ after 2027 (`ldr_readings_differ`). Not a finding: n.º 1
  does not by itself oblige anyone to accept.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.

## Notes (not findings)
* 10 n.º 8 and 11 n.º 4 speak of the authorization "dada nos termos do n.º 5 do artigo 4.º"; the authorization is
  issued under art. 4 n.º 4 (n.º 5 is the verification on issue/renewal). The rule is unaffected.
* 46 n.º 2 b) cites "n.º 8 do artigo 4.º" (the register) for the duty of demonstration / communication, which is in
  art. 4 n.º 7; the offence is fully described in words.
* 25 n.º 9 cites "o prazo estabelecido no n.º 7" for the 15-working-day period of n.º 1 a) (n.º 7 counts it).
* 30 n.º 1's one-month minimum for publishing the plan does not secure 15 n.º 2's accreditation one month before
  start; 15 n.º 2 is the stricter rule (`plan_minimum_insufficient_for_accreditation`).
* 40 n.º 2 b) (delete on payment, or eight years after transfer) sits within 41 n.º 2 b) (eight-year storage).

## Findings
None.

## Left out
Art. 48 (reference-only: sends accessory sanctions to the RGCO).
-/

namespace Law.Acts.DL_84_C_2022.P007

open Law
open Law.Prazos (Cal addMonths calendario roll roll_ge mesesAntes)

/-! ## Date helpers -/

/-- `k` years after `t` (same month and day). -/
def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-! ## Art. 4 — access to the activity -/

/-- Source: DL 84-C/2022 [decreto] art. 4 n.º 2 (vigor 1900-01-01). The six access requirements a)-f). -/
structure AccessReqs where
  iso9001 : Bool          -- a) EN ISO 9001 or equivalent
  equipmentAndCE : Bool   -- b) technical equipment and CE declaration / certificate
  competence : Bool       -- c) competence in toll services or pertinent fields
  financialCapacity : Bool -- d) adequate financial capacity (art. 6)
  riskPlanAudited : Bool  -- e) global risk plan, audited at least every two years
  goodRepute : Bool       -- f) good repute (art. 8)
  deriving Repr

/-- Source: DL 84-C/2022 [decreto] art. 4 n.º 2 (vigor 1900-01-01). All requirements met. -/
def AccessReqs.met (r : AccessReqs) : Bool :=
  r.iso9001 && r.equipmentAndCE && r.competence && r.financialCapacity && r.riskPlanAudited && r.goodRepute

/-- Source: DL 84-C/2022 [decreto] art. 4 n.º 1, 3 (vigor 1900-01-01). May apply to the IMT: entities with
effective seat in Portugal need the requirements; others must also first comply with CSC art. 4. -/
def mayApply (seatInPortugal csc4Complied : Bool) (r : AccessReqs) : Bool :=
  r.met && (seatInPortugal || csc4Complied)

/-- Source: DL 84-C/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Expiry of an authorization: five years. -/
def authExpiry (issued : Date) : Date := addYears issued 5

/-- Source: DL 84-C/2022 [decreto] art. 4 n.º 4 (vigor 1900-01-01). In force on `d`: from issue, before expiry,
lapsing unless renewed. -/
def authInForce (issued d : Date) (renewed : Bool) : Bool :=
  decide (issued ≤ d) && (decide (d < authExpiry issued) || renewed)

/-- Source: DL 84-C/2022 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Renewal requested at least 120 days before
the end of the term. -/
def renewalTimely (issued request : Date) : Bool :=
  request.toDays + 120 ≤ (authExpiry issued).toDays

/-- Source: DL 84-C/2022 [decreto] art. 4 n.º 5, 9 (vigor 1900-01-01). Registration as SEEP/SENP provider takes
effect on the issue date of the authorization, which requires the (re)verified requirements. -/
def registrationDate (reqsVerified : Bool) (issued : Date) : Option Date :=
  if reqsVerified then some issued else none

theorem cannot_apply_without_requirements (s c : Bool) (r : AccessReqs) (h : r.met = false) :
    mayApply s c r = false := by
  simp [mayApply, h]

/-! ## Art. 5 — technical capacity -/

/-- Source: DL 84-C/2022 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Partners' record needed for entities
incorporated less than 24 months ago. -/
def partnersRecordRequired (monthsSinceIncorporation : Nat) : Bool := monthsSinceIncorporation < 24

/-- Source: DL 84-C/2022 [decreto] art. 5 n.º 1-3 (vigor 1900-01-01). Complete dossier: CE declaration or notified
body certificate, Reg. 2020/204 certifications, experience over the last three years (`experienceYears ≥ 3`),
plus partners' record when required. -/
def technicalDossierComplete (ceOrCert reg2020Certs : Bool) (experienceYears : Nat)
    (monthsSinceIncorporation : Nat) (partnersRecord : Bool) : Bool :=
  ceOrCert && reg2020Certs && decide (3 ≤ experienceYears) &&
    (!partnersRecordRequired monthsSinceIncorporation || partnersRecord)

/-! ## Art. 6 — financial capacity -/

/-- Source: DL 84-C/2022 [decreto] art. 6 n.º 1 c) (vigor 1900-01-01). Guarantee rate 3 % (milli-percent). -/
def guaranteeRate : Rate := 3000

/-- Source: DL 84-C/2022 [decreto] art. 6 n.º 3 (vigor 1900-01-01). Floor 500 000,00 € for entities < 24 months. -/
def newEntityFloor : Cents := 50000000

/-- Source: DL 84-C/2022 [decreto] art. 6 n.º 1 c), 3 (vigor 1900-01-01). Guarantee sufficient (exact, in
10⁻⁵ cent: guarantee × 10⁵ ≥ base × 3 000); the floor applies under 24 months. -/
def guaranteeOk (revenueBase guarantee : Cents) (monthsSinceIncorporation : Nat) : Bool :=
  decide (scaled revenueBase guaranteeRate ≤ guarantee * 100000) &&
    (!decide (monthsSinceIncorporation < 24) || decide (newEntityFloor ≤ guarantee))

/-- Source: DL 84-C/2022 [decreto] art. 6 n.º 4-5 (vigor 1900-01-01). Financial capacity: exempt under the payment
services regime (DL 91/2018), or assets > liabilities and the guarantee condition. -/
def financialCapacityOk (paymentServicesRegime : Bool) (assets liabilities revenueBase guarantee : Cents)
    (monthsSinceIncorporation : Nat) : Bool :=
  paymentServicesRegime ||
    (decide (liabilities < assets) && guaranteeOk revenueBase guarantee monthsSinceIncorporation)

theorem guarantee_monotone (b g g' : Cents) (n : Nat) (hg : g ≤ g') (h : guaranteeOk b g n = true) :
    guaranteeOk b g' n = true := by
  simp only [guaranteeOk, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, Bool.not_eq_true',
    decide_eq_false_iff_not] at *
  unfold Cents scaled at *
  obtain ⟨h1, h2⟩ := h
  refine ⟨by omega, ?_⟩
  rcases h2 with h2 | h2
  · exact Or.inl h2
  · exact Or.inr (by unfold newEntityFloor at *; omega)

/-- A new entity with revenue base 10 000 000 € needs 500 000 €, not the 300 000 € of the 3 %: the floor binds. -/
theorem floor_binds_for_new_entity :
    guaranteeOk 1000000000 30000000 0 = false ∧ guaranteeOk 1000000000 30000000 24 = true := by decide

/-! ## Art. 8 — good repute -/

/-- Source: DL 84-C/2022 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The declaration is made by the entity, or by
the managers / directors when it was incorporated less than 24 months ago (`true` = managers). -/
def declarantsAreManagers (monthsSinceIncorporation : Nat) : Bool := monthsSinceIncorporation < 24

/-- Source: DL 84-C/2022 [decreto] art. 8 n.º 1-2 (vigor 1900-01-01). Facts of the declaration (`true` = the
negative fact holds, i.e. the declarant is clean on that point). -/
structure ReputationFacts where
  noGraveProfessionalSanction : Bool  -- a)
  socialSecurityOk : Bool             -- b)
  taxesOk : Bool                      -- c)
  noRgcoCcpAccessory : Bool           -- d)
  noLabourCodeAccessory : Bool        -- e)
  undeclaredLabourSanction : Option Date  -- f) date of the last such sanction
  conviction : Bool                   -- g) final conviction for one of the listed crimes
  convictionCancelled : Bool          -- n.º 2: cancelled from the criminal record (Lei 37/2015)
  imtJustifiesDespite : Bool          -- n.º 2: IMT justifiedly considers repute intact
  noTradeBan : Bool                   -- h)

/-- Source: DL 84-C/2022 [decreto] art. 8 n.º 1-2 (vigor 1900-01-01). Good repute on date `d`: a)-e), h) clean;
f) no sanction "há menos de dois anos"; g) no conviction, unless cancelled or justified by the IMT. -/
def goodRepute (f : ReputationFacts) (d : Date) : Bool :=
  f.noGraveProfessionalSanction && f.socialSecurityOk && f.taxesOk && f.noRgcoCcpAccessory &&
    f.noLabourCodeAccessory && f.noTradeBan &&
    (match f.undeclaredLabourSanction with
     | none => true
     | some s => decide (addYears s 2 ≤ d)) &&
    (!f.conviction || f.convictionCancelled || f.imtJustifiesDespite)

/-- The n.º 2 relief covers only the crimes of g): a tax default bars repute whatever the IMT thinks. -/
theorem relief_only_for_crimes (f : ReputationFacts) (d : Date) (h : f.taxesOk = false) :
    goodRepute f d = false := by
  simp [goodRepute, h]

/-! ## Art. 10 — SEEP recognition -/

/-- Source: DL 84-C/2022 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Deadline in months after registration. -/
def seepDeadlineMonths : Nat := 36

/-- Source: DL 84-C/2022 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Minimum number of Member States fully
covered. -/
def seepMinStates : Nat := 4

/-- Last day of a period of `months` months after `event`, moved to the next day on which the IMT
is open (`C.opn`), as a day number.
Source: DL 84-C/2022 [decreto] art. 50 n.ºs 1 e 2; DL 4/2015 [anexo] art. 87 f). -/
def monthsDeadline (C : Cal) (event : Date) (months : Nat) : Nat :=
  roll C.opn (addMonths event months).toDays

/-- Source: DL 84-C/2022 [decreto] art. 10 n.º 1, 8 (vigor 1900-01-01). Loses the SEEP
authorization: on `today` the deadline has passed and by its last day fewer than four Member States
were fully covered by contracts. -/
def seepAuthLost (C : Cal) (registration today : Date) (statesCovered : Nat) : Bool :=
  decide (monthsDeadline C registration seepDeadlineMonths < today.toDays) &&
    decide (statesCovered < seepMinStates)

/-- Source: DL 84-C/2022 [decreto] art. 10 n.º 2, 5 (vigor 1900-01-01). After the 24 months from
the first contract in a State, all its SEEP sectors are covered, except those whose toll charger
breaches art. 15 n.º 6. Sectors: (covered by the last day, tollChargerNonCompliant). -/
def stateCoverageOk (C : Cal) (firstContract today : Date) (sectors : List (Bool × Bool)) : Bool :=
  !decide (monthsDeadline C firstContract 24 < today.toDays) || sectors.all (fun s => s.1 || s.2)

/-- First contract on 10 March 2025: an uncovered sector counts from 11 March 2027 on. -/
example : [10, 11].map (fun d =>
    stateCoverageOk calendario ⟨2025, 3, 10⟩ ⟨2027, 3, d⟩ [(false, false)]) = [true, false] := by
  decide +kernel

/-- Source: DL 84-C/2022 [decreto] art. 10 n.º 6-7 (vigor 1900-01-01). Mediation before the AMT is available when a
national toll charger has not contracted within 60 days of the request, or has terminated without ground. -/
def mediationAvailable (daysSinceRequest : Nat) (contracted terminatedWithoutGround : Bool) : Bool :=
  (decide (60 < daysSinceRequest) && !contracted) || terminatedWithoutGround

/-- Source: DL 84-C/2022 [decreto] art. 10 n.º 8 (vigor 1900-01-01). After losing SEEP, the SENP authorization
survives iff art. 11 is complied with. -/
def senpSurvivesSeepLoss (art11Complied : Bool) : Bool := art11Complied

/-! ## Art. 11 — SENP recognition -/

/-- Source: DL 84-C/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Admissible scope: all SENP sectors, or (post-
payment only) the sectors with exclusively electronic collection. -/
inductive SenpScope | allSectors | electronicOnlyPostPayment
  deriving DecidableEq, Repr

/-- Source: DL 84-C/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The restricted scope is only for
post-payment. -/
def scopeAdmissible (s : SenpScope) (postPayment : Bool) : Bool :=
  match s with
  | .allSectors => true
  | .electronicOnlyPostPayment => postPayment

/-- Source: DL 84-C/2022 [decreto] art. 11 n.º 2, 4 (vigor 1900-01-01). Loses the SENP
authorization if the relevant sectors were not contracted by the last day of the 12 months from
registration. -/
def senpAuthLost (C : Cal) (registration today : Date) (contractedInTime : Bool) : Bool :=
  decide (monthsDeadline C registration 12 < today.toDays) && !contractedInTime

/-- Registered on 10 January 2025: the twelve months end on Saturday, 10 January 2026, and the
authorization is only lost from Tuesday, 13 January 2026. -/
example : [12, 13].map (fun d =>
    senpAuthLost calendario ⟨2025, 1, 10⟩ ⟨2026, 1, d⟩ false) = [false, true] := by
  decide +kernel

/-- Source: DL 84-C/2022 [decreto] art. 11 n.º 5 (vigor 1900-01-01); art. 46 n.º 2 e) (vigor 1900-01-01). May
start activity only once every sector of its scope is contracted; starting earlier is an offence. -/
def maySenpStart (scopeSectorsContracted : List Bool) : Bool := scopeSectorsContracted.all id

/-! ## Art. 12 — coverage -/

/-- Source: DL 84-C/2022 [decreto] art. 12 n.º 1-3 (vigor 1900-01-01). Coverage published within 30 days of the
registration being granted (updated yearly); coverage kept unless the toll charger is in breach. -/
def coveragePublicationTimely (granted published : Date) : Bool :=
  decide (granted ≤ published) && decide (published.toDays ≤ granted.toDays + 30)

/-! ## Art. 15 and 30 — sector regulation and accreditation -/

/-- Source: DL 84-C/2022 [decreto] art. 15 n.º 2, 4 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Accreditation (or re-accreditation) obtained at least one
month before the new or modified system starts. -/
def accreditationInTime (accredited start : Date) : Bool := decide (accredited ≤ mesesAntes start 1)

/-- Accredited on 31 January for a start on 28 February: the last day was 28 January. -/
example : accreditationInTime ⟨2026, 1, 31⟩ ⟨2026, 2, 28⟩ = false := by decide

/-- Source: DL 84-C/2022 [decreto] art. 15 n.º 6 (vigor 1900-01-01). Sector regulation admissible: non-discriminatory
and not tied to technical solutions that block interoperability. -/
def sectorRegulationAdmissible (discriminatory blocksInteroperability : Bool) : Bool :=
  !discriminatory && !blocksInteroperability

/-- Source: DL 84-C/2022 [decreto] art. 30 n.º 1-2 (vigor 1900-01-01); DL 47344/1966 [anexo] art.
279 c) (vigor 1900-01-01), counted back. Assessment plan published in the sector regulation at least
one month before the new / modified system starts. -/
def planPublishedInTime (published start : Date) : Bool := decide (published ≤ mesesAntes start 1)

/-- Source: DL 84-C/2022 [decreto] art. 30 n.º 6-7 (vigor 1900-01-01). Components with CE marking or a declaration
of conformity / suitability are accepted; a check already done in that procedure cannot be required again. -/
def componentAccepted (ceMarking declaration : Bool) : Bool := ceMarking || declaration

/-- Source: DL 84-C/2022 [decreto] art. 30 n.º 7 (vigor 1900-01-01). A requested verification is admissible only if
not already performed in the conformity procedure. -/
def verificationAdmissible (alreadyPerformed : Bool) : Bool := !alreadyPerformed

/-- Publishing the plan exactly one month ahead (30 n.º 1) leaves no time for accreditation one month ahead
(15 n.º 2): accreditation cannot precede the plan. -/
theorem plan_minimum_insufficient_for_accreditation :
    planPublishedInTime ⟨2025, 1, 1⟩ ⟨2025, 2, 1⟩ = true ∧
    accreditationInTime ⟨2025, 1, 15⟩ ⟨2025, 2, 1⟩ = false := by decide

/-! ## Art. 19 — mediation -/

/-- Source: DL 84-C/2022 [decreto] art. 19 n.º 3 (vigor 1900-01-01). Counterpart answers within ten working days
of receiving the communication (working-day index). -/
def counterpartTimely (workingDayIndex : Nat) : Bool := workingDayIndex ≤ 10

/-- Source: DL 84-C/2022 [decreto] art. 50 n.ºs 1 and 2 (vigor 1900-01-01); DL 4/2015 [anexo] art.
87 b) and f). Last day of a period of `dias` consecutive days after `inicio`, moved to the next
working day if the service is closed. -/
def fimPrazo (C : Cal) (inicio dias : Nat) : Nat := roll C.opn (inicio + dias)

/-- Source: DL 84-C/2022 [decreto] art. 19 n.º 4 and art. 50 (vigor 1900-01-01). AMT pronounces on
the file within 30 days of receipt of the request: last day. -/
def instructionDeadline (C : Cal) (receipt : Date) : Nat := fimPrazo C receipt.toDays 30

/-- Source: DL 84-C/2022 [decreto] art. 19 n.º 6 and art. 50 (vigor 1900-01-01). Opinion within six
months of receipt: last day. -/
def opinionDeadline (C : Cal) (receipt : Date) : Nat := roll C.opn (addMonths receipt 6).toDays

/-! ## Art. 23 — adhesion contracts -/

/-- Source: DL 84-C/2022 [decreto] art. 23 n.º 3-4 and art. 50 (vigor 1900-01-01). Drafts sent
before start of activity; the AMT may order corrections within 30 days; no notification in time =
favourable opinion. `sent` = day of sending, `notice` = day of an AMT correction notice, if any: a
notice before the sending is not one on these drafts. -/
def tacitFavourable (C : Cal) (sent : Nat) (notice : Option Nat) : Bool :=
  match notice with
  | none => true
  | some k => decide (k < sent) || decide (fimPrazo C sent 30 < k)

/-- A correction notice from the sending up to the 30th consecutive day always prevents the tacit
opinion. -/
theorem notice_within_thirty_days_prevents_tacit (C : Cal) (sent k : Nat) (h0 : sent ≤ k)
    (h : k ≤ sent + 30) :
    tacitFavourable C sent (some k) = false := by
  have := roll_ge C.opn (sent + 30)
  simp only [tacitFavourable, fimPrazo, Bool.or_eq_false_iff, decide_eq_false_iff_not]
  omega

/-! ## Art. 25 — payment without on-board equipment -/

/-- Source: DL 84-C/2022 [decreto] art. 25 n.º 1 (vigor 1900-01-01). The three listed payment systems. -/
inductive PaySystem | postPayment | prePayment | automatic
  deriving DecidableEq, Repr

/-- Source: DL 84-C/2022 [decreto] art. 25 n.º 1-2 (vigor 1900-01-01). Post-payment: national plates on SENP
roads with exclusively electronic collection; pre-payment and automatic: foreign plates only. -/
def mayUse (s : PaySystem) (foreignPlate exclusivelyElectronicSenp : Bool) : Bool :=
  match s with
  | .postPayment => !foreignPlate && exclusivelyElectronicSenp
  | .prePayment | .automatic => foreignPlate

/-- Source: DL 84-C/2022 [decreto] art. 25 n.º 1 a), 7, 11 (vigor 1900-01-01). Post-payment in time: by the 15th
working day counted from 0h of the day after the passage, plus one working day if the toll could not be put to
collection on the next working day for technical reasons. -/
def postPaymentTimely (workingDayIndex : Nat) (technicalDelay : Bool) : Bool :=
  workingDayIndex ≤ 15 + (if technicalDelay then 1 else 0)

/-- Source: DL 84-C/2022 [decreto] art. 25 n.º 9 (vigor 1900-01-01). The right to collect survives a technical
impossibility of collecting within the period; otherwise it follows the period. -/
def rightToCollectSurvives (workingDayIndex : Nat) (technicalDelay technicalImpossibility : Bool) : Bool :=
  postPaymentTimely workingDayIndex technicalDelay || technicalImpossibility

/-- Source: DL 84-C/2022 [decreto] art. 25 n.º 8 (vigor 1900-01-01). Post-payment settles all same-day trips in one
act: the paid set must equal the set of that day's trips. -/
def sameDayBundleOk (tripsOfDay paid : List Nat) : Bool :=
  tripsOfDay.all (paid.contains ·) && paid.all (tripsOfDay.contains ·)

/-- Source: DL 84-C/2022 [decreto] art. 25 n.º 5-6 (vigor 1900-01-01). Amount due: toll plus administrative costs
(art. 43), plus adhesion costs for pre-payment and automatic payment. -/
def amountDue (s : PaySystem) (toll adminCosts adhesionCosts : Cents) : Cents :=
  toll + adminCosts + (match s with | .postPayment => 0 | _ => adhesionCosts)

/-- Source: DL 84-C/2022 [decreto] art. 25 n.º 4 (vigor 1900-01-01). The plate image must be destroyed once paid
and the complaint period has run. -/
def plateImageMustBeDestroyed (paid complaintPeriodOver : Bool) : Bool := paid && complaintPeriodOver

/-- No plate can use both post-payment and a foreign-plate system on the same road. -/
theorem post_and_foreign_systems_disjoint (f e : Bool) (s : PaySystem) (hs : s ≠ .postPayment) :
    !(mayUse .postPayment f e && mayUse s f e) = true := by
  cases s <;> cases f <;> cases e <;> simp_all [mayUse]

/-- A national-plate vehicle on a road without exclusively electronic collection has none of the three listed
systems (the list is open: "designadamente"). -/
theorem national_plate_conventional_road_no_listed_system (s : PaySystem) :
    mayUse s false false = false := by
  cases s <;> rfl

/-! ## Art. 28 and 54 — on-board equipment technologies -/

/-- Source: DL 84-C/2022 [decreto] art. 28 n.º 8 (vigor 1900-01-01); art. 54 n.º 2 (vigor 1900-01-01). Sunset of the
5,8 GHz-only and LDR allowances. -/
def microwaveSunset : Date := ⟨2027, 12, 31⟩

/-- Source: DL 84-C/2022 [decreto] art. 28 n.º 1 (vigor 1900-01-01). New systems with on-board equipment use only
satellite positioning, mobile communications and/or 5,8 GHz microwave. -/
def newSystemTechOk (sat mobile mw other : Bool) : Bool := (sat || mobile || mw) && !other

/-- Source: DL 84-C/2022 [decreto] art. 28 n.º 4, 8 (vigor 1900-01-01); art. 54 n.º 3 (vigor 1900-01-01). SEEP
on-board unit admissible: supports all three technologies, or (light vehicle, until 2027-12-31, for sectors not
needing satellite/mobile) microwave only. Heavy vehicles always need all three. -/
def seepObuAdmissible (heavy sat mobile mw sectorNeedsSatOrMobile : Bool) (d : Date) : Bool :=
  (sat && mobile && mw) ||
    (!heavy && mw && !sat && !mobile && !sectorNeedsSatOrMobile && decide (d ≤ microwaveSunset))

/-- Source: DL 84-C/2022 [decreto] art. 54 n.º 1 (vigor 1900-01-01). LDR microwave units distributed up to
2010-06-30 may be used while functional, if they meet the portaria's specifications. -/
def ldrUsePermitted (distributed : Date) (functional portariaOk : Bool) : Bool :=
  decide (distributed ≤ ⟨2010, 6, 30⟩) && functional && portariaOk

/-- Source: DL 84-C/2022 [decreto] art. 54 n.º 2 (vigor 1900-01-01). SENP providers and toll chargers must accept
LDR units until 2027-12-31. -/
def ldrAcceptanceRequired (d : Date) : Bool := decide (d ≤ microwaveSunset)

/-- After 2027 n.º 1 still permits a functional LDR unit while n.º 2 no longer obliges anyone to accept it. -/
theorem ldr_readings_differ :
    ldrUsePermitted ⟨2009, 1, 1⟩ true true = true ∧ ldrAcceptanceRequired ⟨2028, 1, 1⟩ = false := by decide

/-- Microwave-only units are never admissible for heavy vehicles. -/
theorem heavy_needs_all (sat mobile n : Bool) (d : Date) (h : (sat && mobile) = false) :
    seepObuAdmissible true sat mobile true n d = false := by
  cases sat <;> cases mobile <;> simp_all [seepObuAdmissible]

/-! ## Art. 32, 33, 37 -/

/-- Source: DL 84-C/2022 [decreto] art. 32 n.º 2 (vigor 1900-01-01). Assessment decisions notified within ten
working days of adoption (working-day index). -/
def decisionNotifiedTimely (workingDayIndex : Nat) : Bool := workingDayIndex ≤ 10

/-- Source: DL 84-C/2022 [decreto] art. 33 n.º 4 (vigor 1900-01-01). The Electronic Toll Committee's opinion on a
contested notified body is due within three months of referral. -/
def committeeOpinionDeadline (referral : Date) : Date := addMonths referral 3

/-- Source: DL 84-C/2022 [decreto] art. 37 n.º 3-4 (vigor 1900-01-01). The SEEP provider delivers the data within two
working days of receiving the request; otherwise the toll charger informs the IMT. -/
def mustInformImt (workingDayIndexOfDelivery : Option Nat) : Bool :=
  match workingDayIndexOfDelivery with
  | none => true
  | some k => decide (2 < k)

/-! ## Art. 40 and 41 — data -/

/-- Source: DL 84-C/2022 [decreto] art. 40 n.º 1 (vigor 1900-01-01). IRN supplies the data only when a)-c) hold. -/
def irnMaySupply (procedureCompliant entityResponsible paymentEndsNonPayment : Bool) : Bool :=
  procedureCompliant && entityResponsible && paymentEndsNonPayment

/-- Source: DL 84-C/2022 [decreto] art. 40 n.º 2 b) (vigor 1900-01-01). Data must be deleted once the toll is paid
or, if still unpaid, eight years after the transfer. -/
def mustDelete (paid : Bool) (transfer d : Date) : Bool := paid || decide (addYears transfer 8 ≤ d)

/-- Source: DL 84-C/2022 [decreto] art. 41 n.º 2 b) (vigor 1900-01-01). Storage of personal data limited to eight
years from collection. -/
def storageAllowed (collected d : Date) : Bool := decide (d < addYears collected 8)

/-- Source: DL 84-C/2022 [decreto] art. 41 n.º 4 (vigor 1900-01-01). The closed list of purposes. -/
inductive Purpose | identifyNonPayer | taxObligations | identifyVehicleAndHolder | other
  deriving DecidableEq, Repr

/-- Source: DL 84-C/2022 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Use allowed only for the listed purposes. -/
def purposeAllowed : Purpose → Bool
  | .other => false
  | _ => true

/-- When the data were collected on transfer, art. 40's deletion point never lets them outlive art. 41's limit. -/
theorem deletion_within_storage (paid : Bool) (t d : Date) (h : storageAllowed t d = false) :
    mustDelete paid t d = true := by
  simp only [storageAllowed, mustDelete, decide_eq_false_iff_not, Bool.or_eq_true, decide_eq_true_eq] at *
  exact Or.inr (Nat.le_of_not_lt h)

/-! ## Art. 46 and 49 — coimas -/

/-- Source: DL 84-C/2022 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Minimum coima 2 000,00 €. -/
def coimaMin : Cents := 200000

/-- Source: DL 84-C/2022 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Maximum coima 44 891,81 €. -/
def coimaMax : Cents := 4489181

/-- Source: DL 84-C/2022 [decreto] art. 46 n.º 2 a)-r) (vigor 1900-01-01). The eighteen offences. -/
inductive Offence
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r
  deriving DecidableEq, Repr

/-- Source: DL 84-C/2022 [decreto] art. 46 n.º 1, 3 (vigor 1900-01-01); DL 433/1982 [corpo] art. 17 n.º 4 (vigor
2002-01-01). Admissible coima for any offence: within [2 000,00 €, 44 891,81 €]; for negligence (punishable,
n.º 3) at most half the maximum, since art. 46 does not distinguish. -/
def coimaAdmissible (_o : Offence) (negligent : Bool) (x : Cents) : Bool :=
  decide (coimaMin ≤ x) && (if negligent then decide (2 * x ≤ coimaMax) else decide (x ≤ coimaMax))

theorem negligent_frame_nonempty (off : Offence) :
    coimaAdmissible off true coimaMin = true ∧ coimaAdmissible off true 2244590 = true ∧
    coimaAdmissible off true 2244591 = false := by
  cases off <;> decide

/-- Source: DL 84-C/2022 [decreto] art. 49 (vigor 1900-01-01). Shares of the fine (milli-percent): applying
entity, fiscalizing entity, State. The fiscalizing entity's 20 % reverts to the State if it cannot collect own
revenue. -/
def fineShares (fiscalizerOwnRevenue : Bool) : Rate × Rate × Rate :=
  if fiscalizerOwnRevenue then (20000, 20000, 60000) else (20000, 0, 80000)

theorem fine_shares_total (b : Bool) :
    (fineShares b).1 + (fineShares b).2.1 + (fineShares b).2.2 = 100000 := by
  cases b <;> decide

/-! ## Art. 51 — reports -/

/-- Source: DL 84-C/2022 [decreto] art. 51 n.º 1 (vigor 1900-01-01). The `k`-th report (k = 0 first): 19 April 2023,
then every three years. -/
def reportDue (k : Nat) : Date := ⟨2023 + 3 * k, 4, 19⟩

theorem next_report_after_snapshot : snapshot < reportDue 2 ∧ reportDue 1 < snapshot := by decide

/-! ## Art. 54 — transitional -/

/-- Source: DL 84-C/2022 [decreto] art. 56 (vigor 1900-01-01). Entry into force: 30th day after publication
(2022-12-09). -/
def entryIntoForce : Date := Date.addDays ⟨2022, 12, 9⟩ 30

/-- Source: DL 84-C/2022 [decreto] art. 54 n.º 6-7 (vigor 1900-01-01). End of the two-year adaptation periods. -/
def transitionEnd : Date := addYears entryIntoForce 2

/-- Source: DL 84-C/2022 [decreto] art. 54 n.º 4-5 (vigor 1900-01-01). Entities already in the electronic
vehicle identification system on entry into force are deemed authorized SENP providers (equipment deemed
certified). -/
def deemedAuthorizedSenp (inSievOnEntry : Date → Bool) : Bool := inSievOnEntry entryIntoForce

/-- Source: DL 84-C/2022 [decreto] art. 54 n.º 6-7 (vigor 1900-01-01). Obligations of arts. 5-8 (on renewal), 15
and 29, and the new payment systems of arts. 24-25, bind transitional entities only from the end of the period. -/
def transitionalObligationBinds (d : Date) : Bool := decide (transitionEnd ≤ d)

theorem transition_dates : entryIntoForce = ⟨2023, 1, 8⟩ ∧ transitionEnd = ⟨2025, 1, 8⟩ := by decide

theorem transition_over_at_snapshot : transitionalObligationBinds snapshot = true := by decide

end Law.Acts.DL_84_C_2022.P007
