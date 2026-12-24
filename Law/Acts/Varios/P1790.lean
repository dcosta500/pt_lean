import Law.Common
import Law.Prazos.Suspensos

/-!
# Varios batch 1790: DL 55/2018 art. 33, DL 82/2021 arts. 68, 69, 74, 78, 79, Lei 113/2019 art. 5,
# Lei 37/2014 arts. 2, 3-A, 5, DL 99/2024 art. 8, Lei 78/2017 art. 33, Lei 31/2012 arts. 10, 11, 12, 15,
# DLR 17/2009/A arts. 10, 11

## Articles formalized
* DL 55/2018 art. 33 n.º 3 (six-year monitoring period, interim evaluation every two years).
* DL 82/2021 art. 68 (activities banned in APPS at «muito elevado»/«máximo» danger and their exceptions),
  art. 69 (mandatory equipment of motorised machines, ban on spark-generating works, exceptions, night window),
  art. 74 (allocation of the proceeds of coimas), art. 78 (deadlines for manuals and regulation),
  art. 79 n.ºs 1, 2, 4, 10, 11 (PMDFCI effective until 2026-12-31, DL 124/2006 fuel rules meanwhile, soil
  classification fallback, condition of access to subsidies).
* Lei 113/2019 art. 5 (effects from the following sporting season, one-year training term, 90-day protocol term).
* Lei 37/2014 art. 2 n.ºs 2, 4, 6, 13, 19 (identifier, two-factor authentication, ways to obtain the CMD,
  qualified certificate at 16, 10-day retention), art. 3-A (signing with CMD, upgrade routes), art. 5 (60 days).
* DL 99/2024 art. 8, Lei 31/2012 art. 15 (entry into force), Lei 78/2017 art. 33 (effects and one-year validity).
* Lei 31/2012 art. 10 (120-day term and minimum content of the rent-insurance regime), art. 11 n.ºs 1, 2
  (landlord's option to keep the NRAU 2006 update regime, 30-day communication), art. 12 (90-day term).
* DLR 17/2009/A art. 10 (modalities of afectação, conditions of intercarreiras afectação, one-year mobility),
  art. 11 (when the worker's agreement is required).

## Modelling choices and readings
* Days are `Nat`; "N dias após / a contar de" a date does not count that date (last day = date + N).
  "Um ano a contar de" a date ends on the same calendar day of the following year.
* The last day of a period for an act passes from a Sunday or holiday to the next working day
  (Código Civil, art. 279 e), `fimDoPrazo` and `passaFim`). Entry into force, the term of the plans
  (art. 79 n.ºs 1 and 2 of DL 82/2021), that of Lei 78/2017 and the 10 days of retention of Lei
  37/2014 do not.
* DL 82/2021: fire danger level (art. 43, read in this session) is reduced to the levels the text distinguishes.
  Art. 68 n.º 3 applies art. 43 n.ºs 5 to 7 "com as devidas adaptações": a CCON determination is read as
  replacing the danger-level condition, the APPS condition being kept. Art. 68 n.º 2 a) and b) are read as
  exceptions to the circulation/permanence ban (c) only; b) covers circulation, not permanence. n.º 2 c): the
  mitigation measures must be met at least 48 h before the event.
* Art. 69 n.º 4 ("do pôr do sol até às 11 horas") is minutes since midnight: at or after sunset, or up to 11:00
  inclusive. Whether a tool is one of the n.º 2 listed equipments, or an "agricultural/forest machine" for n.º 4,
  is an input. Safety conditions "designadamente as previstas no n.º 1" are read as including n.º 1 compliance.
  The n.º 2 ban covers «territórios rurais» and the «envolvente de áreas edificadas», which may be
  urban soil (art. 3 e)); the n.º 4 window covers only «territórios rurais». In n.º 3 c) the
  condition on fumigation is read as that of the honey harvest, and «por métodos manuais» as that of
  the cork.
* Art. 43 n.º 5 also lets the CCON apply the restrictions of art. 69 at any danger level.
  `banTriggered` has that input for art. 68; `equipmentDutyApplies` and `works69Forbidden` do not,
  and give only the rule by level.
* Art. 74: shares are `Rate` (milli-percent). Art. 74 n.º 1 refers to art. 72 n.º 2 a) (light offences: art. 72
  n.º 1 f), s), u), read in this session). n.º 3 is encoded as: the State's 60 % becomes municipal
  revenue, only when the câmara both reported and instructed. The shares of n.º 1 b) to d) go to
  whoever did each act.
* Art. 79 n.º 11: "primeiro dia do segundo mês anterior à referida data" (2026-12-31) is read as 2026-10-01
  (November is the first month before, October the second). "Aprovado há menos de 60 dias" is strict.
* Lei 31/2012 arts. 10 and 12 give no trigger for the 120/90-day terms: the trigger is a parameter.
  Lei 37/2014 has no entry-into-force article in the DB: the art. 5 trigger is a parameter. By its
  art. 6, arts. 2 and 3 only «produzem efeitos com a entrada em vigor da portaria prevista no artigo
  anterior».
* Lei 78/2017 art. 33: the year ends at the end of the day with the same date (Código Civil, art.
  279 c)), so 2018-11-01 is still in force. The other reading: the year is full on 2018-10-31, and
  that day is out.
* DLR 17/2009/A art. 11 n.º 1 (the general regime of DLR 49/2006/A, not read) is an input
  (`agreementRequiredUnderGeneralRegime`); n.ºs 3 to 6 are the cases where the agreement can never be dispensed.

## Findings
* DL 82/2021 art. 69 n.º 1 a): «Um ou dois extintores de 6 kg cada, de acordo com a sua massa máxima
  e consoante esta seja inferior ou superior a 10 000 kg». A machine whose maximum mass is exactly
  10 000 kg is neither below nor above, so the text does not fix whether it needs one or two
  extinguishers (`extinguishers_gap_at_10000`). It needs at least one in any case. No other
  paragraph of the article settles the number.

## Notes (not findings)
* DL 82/2021 art. 78 n.º 3: the regulation of art. 47 n.º 3 was due 60 days after publication
  (2021-12-12, a Sunday, which passes to 2021-12-13), before the decree's general entry into force
  on 2022-01-01 (art. 81 n.º 1) (`regulation_due_before_entry_into_force`).
  Art. 79 n.º 7 keeps the DL 124/2006 annex criteria until that regulation, so nothing is left unregulated.
* DL 82/2021 art. 79 n.º 11 applies "a partir da data estabelecida no n.º 1" (2026-12-31), the last day on which the
  PMDFCI still produce effects: a one-day overlap (`subsidy_condition_overlaps_last_plan_day`), harmless.
* DL 82/2021 art. 80 c) (read in this session) revokes DL 124/2006 «sem prejuízo do disposto nos n.os 3 e 4 do artigo
  anterior»; art. 79 n.ºs 5 to 8 also keep parts of DL 124/2006 alive (commissions, annex criteria, «zonas
  críticas»). The saving clause of art. 80 is narrower than art. 79, but art. 79 is itself the later special rule.
* Lei 37/2014 art. 3-A n.º 4 lists the routes a), b), d), e), f) of art. 2 n.º 6 for upgrading to a CMD with
  qualified certificate: the postal-letter route c) is excluded (`upgrade_excludes_postal_route`). The age of 16 in
  art. 3-A n.º 1 repeats art. 2 n.º 13.
* Lei 78/2017 has expired on its own terms (one year from 2017-11-01), but Lei 65/2019 art. 1 n.º 1
  «mantém em vigor e generaliza a aplicação do sistema de informação cadastral simplificada» that it
  created. Lei 31/2012 art. 11 n.º 4 (RABC for 2012) is
  a spent one-year rule and is left out.

## Left out
DL 55/2018 art. 33 n.ºs 1, 2, 4 (organisation); DL 82/2021 art. 78 (who drafts), art. 79 n.ºs 3, 5 to 9
(commissions, transfer of references, publicity); Lei 37/2014 art. 2 n.ºs 1, 3, 5, 7 to 12, 14 to 18 (purpose, data
protection, AMA competence, portaria), art. 3-A n.ºs 2, 3; Lei 31/2012 art. 11 n.ºs 3, 4; DLR 17/2009/A art. 10
n.ºs 1 to 5 beyond the classification and n.º 7 (consolidation of the mobility by despacho). DL
46369/1965 arts. 1 and 9 are triaged (superseded).
-/

namespace Law.Acts.Varios.P1790

open Law
open Law.Prazos (addMonths calendario ccEnd passaFim)

/-! ## Helpers -/

/-- The last of `dias` consecutive days after `inicio`, for an act; an end on a Sunday or holiday
passes to the next working day.
Source: DL 47344/1966 [anexo] art. 279 b), e) (vigor 1900-01-01). -/
def fimDoPrazo (inicio : Date) (dias : Nat) : Date :=
  Date.ofDays (ccEnd calendario inicio.toDays dias)

/-- First day of the `k`-th month after the month of `t`. -/
def firstDayOfMonthAfter (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  ⟨t.y + idx / 12, idx % 12 + 1, 1⟩

/-! ## DL 55/2018 art. 33 -/

/-- Source: DL 55/2018 [decreto] art. 33 n.º 3 (vigor 1900-01-01). Monitoring and evaluation run for six years. -/
def monitoringYears : Nat := 6

/-- Source: DL 55/2018 [decreto] art. 33 n.º 3 (vigor 1900-01-01). An interim evaluation is due at the end of every second
year strictly inside the six-year period (year 6 closes the period). -/
def interimEvaluationDue (yearsElapsed : Nat) : Bool :=
  decide (0 < yearsElapsed) && decide (yearsElapsed < monitoringYears) && yearsElapsed % 2 == 0

/-- Two interim evaluations (years 2 and 4) fall within the period. -/
theorem two_interim_evaluations :
    (List.range 7).filter interimEvaluationDue = [2, 4] := by decide

/-! ## DL 82/2021: shared inputs -/

/-- Source: DL 82/2021 [decreto] art. 43 n.º 2 (vigor 1900-01-01). Rural fire danger levels. -/
inductive DangerLevel where
  | reduced | moderate | high | veryHigh | maximum
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 43 n.º 4 (vigor 1900-01-01). Restrictions apply at «muito elevado» or «máximo». -/
def DangerLevel.restricted : DangerLevel → Bool
  | .veryHigh | .maximum => true
  | _ => false

/-! ## DL 82/2021 art. 68 -/

/-- Activities listed in art. 68 n.º 1. -/
inductive Activity68 where
  | organisedEvent        -- a) events concentrating people in forest territories
  | recreationEquipment   -- b) forest recreation equipment
  | forestAreaPresence    -- c) circulation or permanence in public/community forest areas
  | aircraft              -- d) drones, gliders, airships, ultralights, paragliders
  deriving DecidableEq, Repr

/-- Facts about the person or event. -/
structure Ctx68 where
  /-- n.º 4: civil protection, emergency, security forces, SGIFR forces, Armed Forces. -/
  protectionOrSecurityForce : Bool
  /-- n.º 2 a): permanent/temporary resident, works there, or assists vulnerable persons. -/
  residentWorkerOrCarer : Bool
  /-- n.º 2 b): access to home or work has no alternative route. -/
  noAlternativeRoute : Bool
  /-- c) only: true for circulation, false for permanence. -/
  isCirculation : Bool
  /-- n.º 2 c): prior authorisation of the municipal civil-protection authority (for the event or its circulation). -/
  eventAuthorised : Bool
  /-- n.º 2 c): circulation associated with an authorised event. -/
  eventAssociatedCirculation : Bool
  /-- n.º 2 c): hours before the event at which the mitigation measures were met. -/
  mitigationHoursBefore : Nat

/-- Source: DL 82/2021 [decreto] art. 68 n.ºs 1, 3 (vigor 2023-07-15). The bans apply in APPS territories with
activity restrictions when the danger level is «muito elevado»/«máximo», or when the CCON so determines (art. 43
n.º 5, applied by n.º 3). -/
def banTriggered (inRestrictedApps : Bool) (level : DangerLevel) (cconDetermined : Bool) : Bool :=
  inRestrictedApps && (level.restricted || cconDetermined)

/-- Source: DL 82/2021 [decreto] art. 68 n.ºs 2, 4 (vigor 2023-07-15). Exceptions: forces (all activities);
residents/workers/carers and no-alternative-route circulation (c only); authorised events with mitigation met at
least 48 h before, and their circulation. -/
def exempt68 (a : Activity68) (c : Ctx68) : Bool :=
  c.protectionOrSecurityForce ||
  match a with
  | .forestAreaPresence =>
      c.residentWorkerOrCarer || (c.isCirculation && c.noAlternativeRoute) ||
      (c.isCirculation && c.eventAssociatedCirculation && c.eventAuthorised && decide (48 ≤ c.mitigationHoursBefore))
  | .organisedEvent => c.eventAuthorised && decide (48 ≤ c.mitigationHoursBefore)
  | _ => false

/-- Source: DL 82/2021 [decreto] art. 68 n.º 1 (vigor 2023-07-15). The activity is prohibited. -/
def prohibited68 (inRestrictedApps : Bool) (level : DangerLevel) (cconDetermined : Bool) (a : Activity68) (c : Ctx68) : Bool :=
  banTriggered inRestrictedApps level cconDetermined && !exempt68 a c

/-- Residence or work in the area never lifts the drone or recreation-equipment ban (only the forces exception does). -/
theorem residents_not_exempt_from_aircraft_ban (c : Ctx68) (l : DangerLevel) (h : c.protectionOrSecurityForce = false)
    (hl : l.restricted = true) :
    prohibited68 true l false .aircraft c = true ∧ prohibited68 true l false .recreationEquipment c = true := by
  simp [prohibited68, banTriggered, exempt68, h, hl]

/-- Permanence (not circulation) without residence/work is not saved by the no-alternative-route exception. -/
theorem no_alternative_route_covers_circulation_only (c : Ctx68) (h1 : c.protectionOrSecurityForce = false)
    (h2 : c.residentWorkerOrCarer = false) (h3 : c.isCirculation = false) :
    prohibited68 true .maximum false .forestAreaPresence c = true := by
  simp [prohibited68, banTriggered, exempt68, DangerLevel.restricted, h1, h2, h3]

/-! ## DL 82/2021 art. 69 -/

/-- Source: DL 82/2021 [decreto] art. 69 n.º 1 a) (vigor 2023-07-15). Number of 6 kg extinguishers: one below
10 000 kg maximum mass, two above; the text fixes nothing at exactly 10 000 kg (`none`). -/
def extinguishersRequired (maxMassKg : Nat) : Option Nat :=
  if maxMassKg < 10000 then some 1 else if 10000 < maxMassKg then some 2 else none

/-- Finding: at exactly 10 000 kg the text does not say whether one or two extinguishers are
required. -/
theorem extinguishers_gap_at_10000 : extinguishersRequired 10000 = none := by decide

/-- Every other mass is covered. -/
theorem extinguishers_defined_elsewhere (m : Nat) (h : m ≠ 10000) : (extinguishersRequired m).isSome = true := by
  unfold extinguishersRequired
  by_cases h1 : m < 10000
  · simp [h1]
  · have : 10000 < m := by omega
    simp [h1, this]

/-- Source: DL 82/2021 [decreto] art. 69 n.º 1 (vigor 2023-07-15). A motorised machine is equipped as required:
the extinguishers of a) (at least one at exactly 10 000 kg, see the finding) and spark arresters
unless it is a chainsaw, brushcutter or other small portable machine. -/
def equipmentCompliant (maxMassKg extinguishers : Nat) (smallPortable sparkArrester : Bool) : Bool :=
  (match extinguishersRequired maxMassKg with
   | some n => decide (n ≤ extinguishers)
   | none => decide (1 ≤ extinguishers)) &&
  (smallPortable || sparkArrester)

/-- Source: DL 82/2021 [decreto] art. 69 n.º 1 (vigor 2023-07-15). The n.º 1 duty applies to works in rural territory
or near built-up areas at «muito elevado»/«máximo» danger. -/
def equipmentDutyApplies (ruralOrNearBuiltUp : Bool) (level : DangerLevel) : Bool :=
  ruralOrNearBuiltUp && level.restricted

/-- Forest operations of art. 69 n.º 3 f). -/
structure ForestOps where
  authorisedByMunicipalCivilProtection : Bool
  caeInAnnex : Bool
  usesMachinery : Bool
  annexAuxiliaryMeasures : Bool
  supportVehicleExtinguisherKg : Nat

/-- Exceptions of art. 69 n.º 3. -/
inductive Exception69 where
  | emergency                                              -- a)
  | essentialFarmWork (essentialAndUrgent inAgriOrForestLand : Bool)  -- b)
  | corkExtraction (manualMethods : Bool)                  -- c), cork
  | honeyHarvest (noIncandescentFumigation : Bool)         -- c), honey
  | nonMetallicBrushcutter                                 -- d)
  | urgentCriticalService                                  -- e)
  | forestOperations (f : ForestOps)                       -- f)

/-- Source: DL 82/2021 [decreto] art. 69 n.º 3 (vigor 2023-07-15). Whether the exception holds; `n1ok` is
compliance with the n.º 1 equipment (required in b) and f)). -/
def Exception69.holds (n1ok : Bool) : Exception69 → Bool
  | .emergency => true
  | .essentialFarmWork e l => e && l && n1ok
  | .corkExtraction manual => manual
  | .honeyHarvest nf => nf
  | .nonMetallicBrushcutter => true
  | .urgentCriticalService => true
  | .forestOperations f =>
      f.authorisedByMunicipalCivilProtection && f.caeInAnnex && n1ok &&
      (if f.usesMachinery then f.annexAuxiliaryMeasures else decide (2 ≤ f.supportVehicleExtinguisherKg))

/-- Source: DL 82/2021 [decreto] art. 69 n.º 4 (vigor 2023-07-15). From sunset until 11:00 agricultural and forest
machines may be used with the safety conditions (incl. n.º 1). Times are minutes since midnight. -/
def nightWindowAllows (agriOrForestMachine n1ok : Bool) (minute sunsetMinute : Nat) : Bool :=
  agriOrForestMachine && n1ok && (decide (sunsetMinute ≤ minute) || decide (minute ≤ 11 * 60))

/-- Source: DL 82/2021 [decreto] art. 69 n.ºs 2, 3, 4 (vigor 2023-07-15). Works with listed spark-generating equipment
in rural territory or near built-up areas at «muito elevado»/«máximo» danger are forbidden unless an exception of
n.º 3 applies or, in rural territory only, the n.º 4 window. -/
def works69Forbidden (ruralTerritory nearBuiltUp listedEquipment : Bool) (level : DangerLevel)
    (exc : Option Exception69) (n1ok agriOrForestMachine : Bool) (minute sunsetMinute : Nat) : Bool :=
  (ruralTerritory || nearBuiltUp) && level.restricted && listedEquipment &&
  !((match exc with | some e => e.holds n1ok | none => false) ||
    (ruralTerritory && nightWindowAllows agriOrForestMachine n1ok minute sunsetMinute))

/-- Near a built-up area but outside rural territory, the night window never lifts the ban. -/
theorem no_night_window_outside_rural_territory (level : DangerLevel) (n1ok machine : Bool)
    (minute sunset : Nat) (h : level.restricted = true) :
    works69Forbidden false true true level none n1ok machine minute sunset = true := by
  simp [works69Forbidden, h]

/-- An equipped machine at 22:00, with sunset at 21:00: allowed in rural territory, forbidden on the
urban soil around a built-up area. -/
example : works69Forbidden true false true .maximum none true true (22 * 60) (21 * 60) = false ∧
    works69Forbidden false true true .maximum none true true (22 * 60) (21 * 60) = true := by
  decide

/-- At noon, cork cut with a chainsaw is forbidden; extracted by hand it is not. -/
example : [false, true].map (fun manual => works69Forbidden true false true .maximum
    (some (.corkExtraction manual)) true false (12 * 60) (21 * 60)) = [true, false] := by
  decide

/-- Manual forest operations need a support-vehicle extinguisher of at least 2 kg. -/
theorem forest_ops_without_machinery_need_2kg (f : ForestOps) (n1ok : Bool) (h : f.usesMachinery = false)
    (hk : f.supportVehicleExtinguisherKg < 2) : (Exception69.forestOperations f).holds n1ok = false := by
  have : decide (2 ≤ f.supportVehicleExtinguisherKg) = false := by simp; omega
  simp [Exception69.holds, h, this]

/-- Farm work under n.º 3 b) is never excepted without the n.º 1 equipment. -/
theorem farm_work_needs_equipment (e l : Bool) : (Exception69.essentialFarmWork e l).holds false = false := by
  simp [Exception69.holds]

/-! ## DL 82/2021 art. 74 -/

/-- Recipients of coima proceeds. -/
inductive Recipient74 where
  | state | instructingEntity | reportingEntity | decidingEntity | icnf
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 74 n.ºs 1, 2 (vigor 1900-01-01). Share (milli-percent) of the proceeds:
light offences of art. 72 n.º 2 a): 60/20/10/10 (State, instructing, reporting, deciding); all others: 60/20/20
(State, reporting, ICNF). -/
def share74 (lightOffence : Bool) : Recipient74 → Rate
  | .state => 60000
  | .instructingEntity => if lightOffence then 20000 else 0
  | .reportingEntity => if lightOffence then 10000 else 20000
  | .decidingEntity => if lightOffence then 10000 else 0
  | .icnf => if lightOffence then 0 else 20000

/-- Both allocations distribute exactly 100 %. -/
theorem share74_total (b : Bool) :
    share74 b .state + share74 b .instructingEntity + share74 b .reportingEntity + share74 b .decidingEntity
      + share74 b .icnf = 100000 := by
  cases b <;> decide

/-- Source: DL 82/2021 [decreto] art. 74 n.ºs 1, 3 (vigor 1900-01-01). Municipal share of a
light-offence coima: the share of each act that the câmara (or its president) did and, when it both
reported and instructed, the State's 60 %. -/
def municipalShare74 (camaraReported camaraInstructed camaraDecided : Bool) : Rate :=
  (if camaraReported && camaraInstructed then share74 true .state else 0) +
  (if camaraInstructed then share74 true .instructingEntity else 0) +
  (if camaraReported then share74 true .reportingEntity else 0) +
  (if camaraDecided then share74 true .decidingEntity else 0)

/-- The municipality keeps the whole coima exactly when the câmara reported, instructed and decided.
-/
theorem municipality_keeps_all_iff (r i d : Bool) :
    municipalShare74 r i d = 100000 ↔ r = true ∧ i = true ∧ d = true := by
  cases r <;> cases i <;> cases d <;> decide

/-- The GNR reports, the câmara instructs and its president decides: 20 % and 10 %. -/
example : municipalShare74 false true true = 30000 := by decide

/-! ## DL 82/2021 arts. 78, 79 -/

/-- Source: DL 82/2021 [decreto] art. 81 n.º 1 (vigor 1900-01-01). General entry into force: 2022-01-01. -/
def dl82EntryIntoForce : Date := ⟨2022, 1, 1⟩

/-- Source: DL 82/2021 [decreto] art. 78 n.º 3 (vigor 1900-01-01). Publication date (DR n.º 199/2021, 2021-10-13). -/
def dl82Publication : Date := ⟨2021, 10, 13⟩

/-- Source: DL 82/2021 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Articulation processes and process manual: one year
from entry into force. -/
def manualDeadline : Date := passaFim (addMonths dl82EntryIntoForce 12)

/-- Source: DL 82/2021 [decreto] art. 78 n.º 2 (vigor 1900-01-01). Fire-danger methodology manual: published within
60 days of entry into force. -/
def dangerMethodologyDeadline : Date := fimDoPrazo dl82EntryIntoForce 60

/-- Source: DL 82/2021 [decreto] art. 78 n.º 3 (vigor 1900-01-01). Regulation of art. 47 n.º 3: published by the ICNF
within 60 days of the decree's publication. -/
def fuelRegulationDeadline : Date := fimDoPrazo dl82Publication 60

/-- The first and the last pass: 1 January 2023 is a Sunday and a holiday, 12 December 2021 a
Sunday. -/
theorem dl82_deadlines :
    manualDeadline = ⟨2023, 1, 2⟩ ∧ dangerMethodologyDeadline = ⟨2022, 3, 2⟩ ∧
    fuelRegulationDeadline = ⟨2021, 12, 13⟩ := by decide +kernel

/-- Note: the regulation was due before the decree's general entry into force. -/
theorem regulation_due_before_entry_into_force : fuelRegulationDeadline < dl82EntryIntoForce := by decide +kernel

/-- Source: DL 82/2021 [decreto] art. 79 n.ºs 1, 2 (vigor 1900-01-01). Last day of effect of the PMDFCI. -/
def plansEnd : Date := ⟨2026, 12, 31⟩

/-- Source: DL 82/2021 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Art. 79 n.º 2 produces effects from 2021-01-01. -/
def expiredPlansRevivalStart : Date := ⟨2021, 1, 1⟩

/-- Source: DL 82/2021 [decreto] art. 79 n.ºs 1, 2 (vigor 1900-01-01). A PMDFCI produces effects on `d`: plans in force
until 2026-12-31; plans whose term ended by 2021 also, counted from 2021-01-01 (art. 81 n.º 3), unless replaced. -/
def planEffective (termEndedBy2021 replacedOrRevoked : Bool) (d : Date) : Bool :=
  !replacedOrRevoked && decide (d ≤ plansEnd) && (!termEndedBy2021 || decide (expiredPlansRevivalStart ≤ d))

/-- Source: DL 82/2021 [decreto] art. 79 n.º 4 (vigor 1900-01-01). While a PMDFCI is effective, the DL 124/2006 rules on
the secondary-network fuel duties and their coimas apply. -/
def dl124FuelRulesApply (planEffectiveNow : Bool) : Bool := planEffectiveNow

/-- Soil class for the decree's purposes. -/
inductive Soil where | urban | rustic
  deriving DecidableEq, Repr

/-- Source: DL 82/2021 [decreto] art. 79 n.º 10 (vigor 1900-01-01). Without classification under DL 80/2015, land in a
PDM "área urbana consolidada" or "área urbanizada" is urban; all other land is rustic. -/
def fallbackSoil (inConsolidatedOrUrbanisedArea : Bool) : Soil :=
  if inConsolidatedOrUrbanisedArea then .urban else .rustic

/-- Source: DL 82/2021 [decreto] art. 79 n.º 11 (vigor 1900-01-01). Cut-off for sending the draft programme. -/
def draftSendingCutoff : Date := ⟨2026, 10, 1⟩

/-- Source: DL 82/2021 [decreto] art. 79 n.º 11 (vigor 1900-01-01). From 2026-12-31, a municipality accesses public
benefits/subsidies and contratos-programa only if its programa municipal de execução is in force, or it sent the draft
by 2026-10-01 and it was not returned for improvement, or the sub-regional programme was approved less than 60 days
before. -/
def municipalAccess (d : Date) (programmeInForce : Bool) (draftSent : Option Date) (returnedForImprovement : Bool)
    (subRegionalApproved : Option Date) : Bool :=
  decide (d < plansEnd) || programmeInForce ||
  (match draftSent with | some s => decide (s ≤ draftSendingCutoff) && !returnedForImprovement | none => false) ||
  (match subRegionalApproved with | some a => decide (a ≤ d) && decide (d.toDays < a.toDays + 60) | none => false)

/-- Note: on 2026-12-31 plans still produce effects and the access condition already bites. -/
theorem subsidy_condition_overlaps_last_plan_day :
    planEffective false false plansEnd = true ∧ municipalAccess plansEnd false none false none = false := by decide +kernel

/-! ## Lei 113/2019 art. 5 -/

/-- Source: Lei 113/2019 [decreto] art. 5 n.º 1 (vigor 2019-09-12). Publication date (DR n.º 174/2019, 2019-09-11). -/
def lei113Publication : Date := ⟨2019, 9, 11⟩

/-- Source: Lei 113/2019 [decreto] art. 8 (vigor 2019-09-12). Entry into force the day after publication. -/
def lei113EntryIntoForce : Date := lei113Publication.addDays 1

/-- Source: Lei 113/2019 [decreto] art. 5 n.º 1 (vigor 2019-09-12). Art. 9 n.º 2 and art. 16-A of Lei 39/2009 apply
to sporting seasons starting in the calendar year after publication or later. -/
def appliesToSeason (seasonStartYear : Nat) : Bool := decide (lei113Publication.y + 1 ≤ seasonStartYear)

/-- Source: Lei 113/2019 [decreto] art. 5 n.º 2 (vigor 2019-09-12). Specific training of art. 10-A n.º 2: within one
year of entry into force. -/
def trainingDeadline : Date := passaFim (addMonths lei113EntryIntoForce 12)

/-- Source: Lei 113/2019 [decreto] art. 5 n.º 3 (vigor 2019-09-12). Protocol of art. 51-A: within 90 days of entry
into force. -/
def protocolDeadline : Date := fimDoPrazo lei113EntryIntoForce 90

theorem lei113_dates : lei113EntryIntoForce = ⟨2019, 9, 12⟩ ∧ trainingDeadline = ⟨2020, 9, 12⟩ ∧
    protocolDeadline = ⟨2019, 12, 11⟩ ∧ appliesToSeason 2019 = false ∧ appliesToSeason 2020 = true := by decide +kernel

/-! ## Lei 37/2014 (Chave Móvel Digital) -/

/-- Identifier associated with the CMD. -/
inductive CmdIdentifier where | civilId | taxNumber | passport
  deriving DecidableEq, Repr

/-- Source: Lei 37/2014 [corpo] art. 2 n.ºs 1, 2 (vigor 2024-02-08). Citizens use their civil identification number;
a foreigner without one uses the NIF of the residence document or, failing that, the passport number. -/
def cmdIdentifier (hasCivilId hasNifOnResidenceDoc : Bool) : CmdIdentifier :=
  if hasCivilId then .civilId else if hasNifOnResidenceDoc then .taxNumber else .passport

/-- Source: Lei 37/2014 [corpo] art. 2 n.º 4 (vigor 2024-02-08). CMD authentication: permanent password plus a
one-time code or device biometrics. -/
def cmdAuthenticates (password oneTimeCode biometric : Bool) : Bool := password && (oneTimeCode || biometric)

/-- Ways of obtaining the CMD (art. 2 n.º 6 a) to f)). -/
inductive ObtainRoute where
  | afterCardDelivery | electronicCertificate | postalLetter | inPerson | remoteBiometric | videoconference
  deriving DecidableEq, Repr

/-- Source: Lei 37/2014 [corpo] art. 2 n.º 13 (vigor 2024-02-08). A qualified signature certificate may be issued
with the CMD at the request of a citizen aged 16 or more not subject to accompaniment measures. -/
def qualifiedCertEligible (age : Nat) (underAccompaniment : Bool) : Bool :=
  decide (16 ≤ age) && !underAccompaniment

/-- Source: Lei 37/2014 [corpo] art. 2 n.º 19 (vigor 2024-02-08). Card images collected (with consent) for the
remote-biometric route may be kept at most 10 days. -/
def cardImageRetentionOk (consent : Bool) (daysStored : Nat) : Bool := consent && decide (daysStored ≤ 10)

/-- Source: Lei 37/2014 [corpo] art. 3-A n.º 1 (vigor 2021-12-01). Signing with the CMD: holder aged 16+ with a
qualified certificate, entering identification and password, plus a one-time code or device biometrics. -/
def cmdSigns (age : Nat) (hasQualifiedCert identification password oneTimeCode biometric : Bool) : Bool :=
  decide (16 ≤ age) && hasQualifiedCert && identification && password && (oneTimeCode || biometric)

/-- Source: Lei 37/2014 [corpo] art. 3-A n.º 4 (vigor 2021-12-01). A holder aged 16+ without qualified certificate may
request a new CMD with it through routes a), b), d), e), f) of art. 2 n.º 6. -/
def upgradeRouteAllowed (age : Nat) : ObtainRoute → Bool
  | .postalLetter => false
  | _ => decide (16 ≤ age)

/-- Note: the postal-letter route available for the first CMD is not available for the upgrade. -/
theorem upgrade_excludes_postal_route (age : Nat) : upgradeRouteAllowed age .postalLetter = false := rfl

/-- Signing without the password is impossible whatever the second factor. -/
theorem signing_needs_password (a : Nat) (c i o b : Bool) : cmdSigns a c i false o b = false := by
  simp [cmdSigns]

/-- Source: Lei 37/2014 [corpo] art. 5 (vigor 1900-01-01). The regulating portaria is due 60 days after the law's
entry into force (a parameter: the DB has no entry-into-force article). -/
def portariaDeadline (entryIntoForce : Date) : Date := fimDoPrazo entryIntoForce 60

/-! ## DL 99/2024 art. 8, Lei 78/2017 art. 33, Lei 31/2012 art. 15 -/

/-- Source: DL 99/2024 [decreto] art. 8 (vigor 1900-01-01). Entry into force 15 days after publication (2024-12-03). -/
def dl99EntryIntoForce : Date := Date.addDays ⟨2024, 12, 3⟩ 15

theorem dl99_date : dl99EntryIntoForce = ⟨2024, 12, 18⟩ := by decide +kernel

/-- Source: Lei 78/2017 [corpo] art. 33 (vigor 1900-01-01). Effects from the first day of the third month after
publication (2017-08-17). -/
def lei78EffectsStart : Date := firstDayOfMonthAfter ⟨2017, 8, 17⟩ 3

/-- Source: Lei 78/2017 [corpo] art. 33 (vigor 1900-01-01). The law is in force for one year from
the start of effects, up to and including the day with the same date (the other reading is in the
header). -/
def lei78InForce (d : Date) : Bool :=
  decide (lei78EffectsStart ≤ d) && decide (d ≤ addMonths lei78EffectsStart 12)

theorem lei78_window : lei78EffectsStart = ⟨2017, 11, 1⟩ ∧ lei78InForce ⟨2018, 11, 1⟩ = true ∧
    lei78InForce ⟨2018, 11, 2⟩ = false ∧ lei78InForce snapshot = false := by decide +kernel

/-- Source: Lei 31/2012 [decreto] art. 15 (vigor 1900-01-01). Entry into force 90 days after publication (2012-08-14). -/
def lei31EntryIntoForce : Date := Date.addDays ⟨2012, 8, 14⟩ 90

theorem lei31_date : lei31EntryIntoForce = ⟨2012, 11, 12⟩ := by decide +kernel

/-! ## Lei 31/2012 arts. 10, 11, 12 -/

/-- Source: Lei 31/2012 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The rent-insurance regime is due within 120 days
of `trigger` (not stated by the text). -/
def rentInsuranceDeadline (trigger : Date) : Date := fimDoPrazo trigger 120

/-- Source: Lei 31/2012 [decreto] art. 10 n.º 2 (vigor 1900-01-01). A rent-insurance contract conforming to the
mandated solutions: main cover is tenant default on rent; it is offered by an authorised insurer; individual or group. -/
def rentInsuranceConforms (coversRentDefault authorisedInsurer : Bool) : Bool := coversRentDefault && authorisedInsurer

/-- Source: Lei 31/2012 [decreto] art. 12 (vigor 1900-01-01). The four complementary decree-laws are to be adapted
within 90 days of `trigger` (not stated by the text). -/
def adaptationDeadline (trigger : Date) : Date := fimDoPrazo trigger 90

/-- Source: Lei 31/2012 [decreto] art. 11 n.º 1 (vigor 1900-01-01). A landlord who started the rent update under arts.
30 to 56 of Lei 6/2006 (original text) may keep that regime if, at entry into force, the phased update (2, 5 or 10
years) is running or the conditions of art. 35 / 52 of Lei 6/2006 are met. -/
def mayKeepOldUpdateRegime (startedUpdate phasedUpdateRunning oldConditionsMet : Bool) : Bool :=
  startedUpdate && (phasedUpdateRunning || oldConditionsMet)

/-- Source: Lei 31/2012 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The option is communicated to the IHRU within 30
days of entry into force. -/
def optionCommunicationDeadline : Date := fimDoPrazo lei31EntryIntoForce 30

/-- Source: Lei 31/2012 [decreto] art. 11 n.ºs 1, 2 (vigor 1900-01-01). The option takes effect if eligible and
communicated in time. -/
def optionEffective (startedUpdate phasedUpdateRunning oldConditionsMet : Bool) (communicated : Date) : Bool :=
  mayKeepOldUpdateRegime startedUpdate phasedUpdateRunning oldConditionsMet && decide (communicated ≤ optionCommunicationDeadline)

theorem option_deadline : optionCommunicationDeadline = ⟨2012, 12, 12⟩ := by decide +kernel

/-! ## DLR 17/2009/A arts. 10, 11 -/

/-- Source: DLR 17/2009/A [decreto] art. 10 n.º 1 (vigor 1900-01-01). Modalities of afectação. -/
inductive Afectacao where | internal | external | serviceCentre
  deriving DecidableEq, Repr

/-- Source: DLR 17/2009/A [decreto] art. 10 n.º 2 (vigor 1900-01-01). Internal: within the same staff establishment;
external: between establishments of the regional administration. -/
def afectacaoKind (sameEstablishment : Bool) : Afectacao := if sameEstablishment then .internal else .external

/-- Target of the afectação, relative to the worker's position. -/
inductive Target where
  | sameCategory (differentActivity : Bool)
  | higherCategorySameCareer
  | lowerCategorySameCareer
  | careerSameComplexity
  | careerHigherComplexity
  | careerLowerComplexity
  deriving DecidableEq, Repr

/-- Source: DLR 17/2009/A [decreto] art. 10 n.ºs 4, 6 (vigor 1900-01-01). The afectação is lawful: in the category, the
worker needs adequate qualification only for a different activity; intercarreiras/categorias needs adequate
qualification and no substantial change of position. -/
def afectacaoLawful (t : Target) (adequateQualification substantialChange : Bool) : Bool :=
  match t with
  | .sameCategory diff => !diff || adequateQualification
  | _ => adequateQualification && !substantialChange

/-- Source: DLR 17/2009/A [decreto] art. 10 n.º 8 (vigor 1900-01-01). Internal mobility of local-administration workers
in regional services lasts up to one year, unless extended. A month begun counts as a whole one:
twelve months and ten days are 13. -/
def localMobilityWithinTerm (monthsElapsed : Nat) (extended : Bool) : Bool := extended || decide (monthsElapsed ≤ 12)

/-- Source: DLR 17/2009/A [decreto] art. 11 n.ºs 2 to 6 (vigor 1900-01-01). The worker's agreement
is required for moves between islands, definitive moves to a different activity, moves down and
moves over one year to a body unable to hire indefinitely; otherwise as in DLR 49/2006/A (input). In
`expectedMonths` a month begun counts as a whole one. -/
def agreementRequired (external differentIslands definitive : Bool) (t : Target)
    (bodyCannotHireIndefinitely : Bool) (expectedMonths : Nat) (agreementRequiredUnderGeneralRegime : Bool) : Bool :=
  (external && differentIslands) ||
  (definitive && t == .sameCategory true) ||
  t == .lowerCategorySameCareer || t == .careerLowerComplexity ||
  (bodyCannotHireIndefinitely && decide (12 < expectedMonths)) ||
  agreementRequiredUnderGeneralRegime

/-- Source: DLR 17/2009/A [decreto] art. 11 n.º 2 (vigor 1900-01-01). An afectação at the worker's request needs the
interest and convenience of the regional administration. -/
def requestedAfectacaoAllowed (administrationInterest : Bool) : Bool := administrationInterest

/-- A downgrade always needs the worker's agreement, whatever the general regime says. -/
theorem downgrade_needs_agreement (e i d b : Bool) (m : Nat) :
    agreementRequired e i d .lowerCategorySameCareer b m false = true ∧
    agreementRequired e i d .careerLowerComplexity b m false = true := by
  cases e <;> cases i <;> cases d <;> cases b <;> simp [agreementRequired]

end Law.Acts.Varios.P1790
