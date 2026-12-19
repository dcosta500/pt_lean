import Law.Common

/-!
# Miscellaneous acts, batch 1855

Articles from Lei 22/2012 (reorganização administrativa territorial autárquica), Lei 13/2019 (arrendamento),
LO 4/2014 (SIRP, registo de interesses), Portaria 362/2000 (inspecções a instalações de gás), Portaria 64/2009
(credenciação SCIE), Portaria 773/2009 (registo ANEPC) and Portaria 21/2023 (programa de formação, energia).

## Articles formalized
* Lei 22/2012 art. 13 (composition of the Unidade Técnica: 16 members, CCDR members vote only on municipalities of
  their region, 20-day designation deadline), art. 14 (n.º 2 non-aggregating deliberation = absence of opinion,
  except where art. 6 n.º 3 applies; n.º 3 20 days after the art. 12 deadline), art. 15 (n.º 3 20-day window for
  an alternative project), art. 16 (n.º 2 contents of a merger proposal, n.º 5 FGM participation + 15 %).
* Lei 13/2019 art. 14 (n.º 3 protected long-term tenants, n.º 4 deferred effect, n.º 5 void communications),
  art. 15 (180-day deadline for the injunction decree-law).
* LO 4/2014 art. 3 (6-month deferral, 10-day and 30-day registration deadlines), art. 5 (entry into force).
* Portaria 362/2000 anexo arts. 3 (inspection triggers and periodicity), 4 (n.os 3-6 consequences of anomalies),
  10 (critical / non-critical defects and the aggregation rules), 14 (certificate, 15 days), 15 (10 working days,
  suspension, 30 days for clarifications), 17 (15-day reclamação).
* Portaria 64/2009 arts. 4 (credentialing requirements), 11 (impediments), 14 (60 % remuneration and payee).
* Portaria 773/2009 art. 8 (10-day duty to notify changes).
* Portaria 21/2023 arts. 3 (recipients), 6 (course durations), 7 (group size), 13 (bolsa and employer support),
  14 (80 % hiring duty, pay floor, 60 days, 12 months), 20 (10-day regulation deadline).

## Modelling choices and readings
* Day counts are calendar days via `Date.addDays`; working-day periods (Portaria 362/2000 art. 15) are kept as
  counts of working days, not dates. A month period (LO 4/2014 art. 3) uses `addMonths` (same day, clamped).
* Lei 13/2019 art. 15 says "No prazo de 180 dias" without a trigger; we count from entry into force (Lei 13/2019
  art. 16, read: day after publication 2019-02-12).
* Judgment facts ("devidamente fundamentadas", "adequado", "afetadas pelo aumento dos custos de energia") are
  `Bool` inputs. RMMG and IAS are parameters.
* Portaria 362/2000 art. 3 n.º 2: the three periodicity classes can overlap (e.g. a 25-year-old unremodelled hotel
  installation is in a) and c)); the article gives no priority. We return the shortest applicable period
  (`periodicity_overlap`). Note, not a finding: DL 521/99 art. 13, to which n.º 2 refers, is not read here.
  Installations in no class (e.g. a recent domestic one) have no periodic inspection under this article.
* Portaria 362/2000 art. 10: an exempt type-B water heater (n.º 2 p) exception) without flue is critical below
  8 m3 (n.º 1 e), no exemption) and no defect at all from 8 m3 (`exempt_heater_cliff`). Deliberate threshold.
* Portaria 362/2000 art. 15 n.º 2 "fica suspenso, reiniciando-se após resposta": "suspenso" suggests the remaining
  days resume, "reiniciando-se" suggests a fresh 10 days. Both readings are given and differ whenever days had
  already run (`appraisal_readings_differ`). The 30 days of n.º 3 are taken as calendar days.
* Portaria 21/2023 art. 6 n.º 6 "até 50 % do projeto" is measured in training hours (the text does not say).
  Art. 14 n.º 2 "pelo menos, 80 %" is a ceiling division of the trainees who completed with success.
* Portaria 21/2023 produces effects until 2024-12-31 (art. 21, read), "sem prejuízo da sua eventual prorrogação".

## Notes (not findings)
* DB artefact: the text of Portaria 362/2000 anexo art. 10 runs on into the whole of Anexo II (Estatuto das
  Entidades Inspectoras, arts. 1-10). Only Anexo I art. 10 n.os 1-5 is formalized as art. 10. Arts. 14, 15, 17 are
  labelled "Anexo I" in the DB but speak of "o presente Estatuto"; they are cited as the DB labels them.
* Lei 13/2019 art. 14 n.º 4 cites "Lei n.º 30/2018, de 16 de julho" and n.º 5 "Lei n.º 30/2018, de 14 de junho".
  The DB title gives 2018-07-16; the n.º 5 date is a slip that does not change the rule.
* Lei 13/2019 art. 14 n.os 3 and 5 single out different grounds of CC art. 1101 (read): n.º 3 allows only b)
  (demolition / deep works) against protected tenants, n.º 5 only saves past communications grounded on a) (own
  housing need). Different scopes (future opposition vs communications sent under Lei 30/2018), no conflict.
* Lei 22/2012 art. 14 n.º 2 excepts "os casos previstos no n.º 3 do artigo 6.º"; art. 6 is marked revoked in the
  DB. The whole 2012 process is spent; the exception is encoded with the art. 6 n.º 3 text as read.

## Left out
Lei 22/2012 art. 14 n.os 1, 4, art. 16 n.os 3, 4 (competences, cooperation, "tratamento preferencial");
Lei 13/2019 art. 14 n.os 1, 2 (unconditional retroactive application of the new CC wording); Portaria 362/2000
art. 4 n.os 1, 2 (who inspects; checklist), art. 17 n.os 1, 4; Portaria 21/2023 art. 6 n.os 1-3, 8-12,
art. 13 n.os 2, 3, 5, art. 14 n.º 1, art. 20 n.os 2-4 (catalogue, certification, procedure).
-/

namespace Law.Acts.Varios.P1855

open Law

/-- Add `k` calendar months, keeping the day (clamped to the month's length). -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Lei 22/2012 arts. 13-16 -/

/-- Source: Lei 22/2012 [decreto] art. 22 (vigor 1900-01-01). Entry into force: day after publication (2012-05-30). -/
def lei22_entry : Date := (⟨2012, 5, 30⟩ : Date).addDays 1

/-- Source: Lei 22/2012 [decreto] art. 12 (vigor 1900-01-01). Municipal assembly opinion due within 90 days of entry into force. -/
def lei22_opinionDeadline : Date := lei22_entry.addDays 90

/-- Members of the Unidade Técnica by designating body. -/
inductive UTMember
  | ar | dgal | dgt | ccdr (region : Nat) | anmp | anafre
  deriving DecidableEq, Repr

/-- Source: Lei 22/2012 [decreto] art. 13 n.º 2 (vigor 1900-01-01). Seats per designating body: AR 5 (incl. president),
DGAL 1, DGT 1, CCDR 5 (one per CCDR), ANMP 2, ANAFRE 2. -/
def utSeats : List (String × Nat) :=
  [("AR", 5), ("DGAL", 1), ("DGT", 1), ("CCDR", 5), ("ANMP", 2), ("ANAFRE", 2)]

theorem ut_total_members : (utSeats.map Prod.snd).foldl (· + ·) 0 = 16 := by decide

/-- Source: Lei 22/2012 [decreto] art. 13 n.º 3 (vigor 1900-01-01). CCDR-designated members take part and vote only on
municipalities within their CCDR's territory; the others vote on every deliberation. -/
def utMayVote (m : UTMember) (municipalityRegion : Nat) : Bool :=
  match m with
  | .ccdr r => r == municipalityRegion
  | _ => true

/-- Source: Lei 22/2012 [decreto] art. 13 n.º 4 (vigor 1900-01-01). Designations communicated to the AR within 20 days of entry into force. -/
def utDesignationDeadline : Date := lei22_entry.addDays 20

theorem utDesignationDeadline_val : utDesignationDeadline = ⟨2012, 6, 20⟩ := by decide +kernel

/-- Source: Lei 22/2012 [decreto] art. 6 n.º 3 (vigor 2021-12-21). Reorganization is not mandatory in municipalities with
four or fewer parishes. -/
def reorganizationOptional (parishes : Nat) : Bool := parishes ≤ 4

/-- What the AR / Unidade Técnica treats the municipal assembly's pronouncement as. -/
inductive Pronouncement | absent | proposesAggregation | noAggregation
  deriving DecidableEq, Repr

/-- Source: Lei 22/2012 [decreto] art. 14 n.º 2 (vigor 1900-01-01). A deliberation that aggregates no parish counts as an
absence of pronouncement, except in the art. 6 n.º 3 case (≤ 4 parishes). `true` = treated as absent. -/
def treatedAsAbsent (p : Pronouncement) (parishes : Nat) : Bool :=
  match p with
  | .absent => true
  | .noAggregation => !reorganizationOptional parishes
  | .proposesAggregation => false

theorem small_municipality_may_refuse (n : Nat) (h : n ≤ 4) : treatedAsAbsent .noAggregation n = false := by
  simp [treatedAsAbsent, reorganizationOptional, h]

/-- Source: Lei 22/2012 [decreto] art. 14 n.º 3 (vigor 1900-01-01). Proposals, opinions and projects of the Unidade
Técnica within 20 days after the end of the art. 12 period.
Source: Lei 22/2012 [decreto] art. 15 n.º 1 (vigor 1900-01-01). The project after an opinion of nonconformity is due in the same period. -/
def utDeadline : Date := lei22_opinionDeadline.addDays 20

theorem utDeadline_val : utDeadline = ⟨2012, 9, 18⟩ := by decide +kernel

/-- Source: Lei 22/2012 [decreto] art. 15 n.º 3 (vigor 1900-01-01). After receiving the UT project the municipal assembly
may present an alternative project to the AR within 20 days of receipt. -/
def alternativeProjectTimely (receipt filed : Date) : Bool :=
  decide (receipt ≤ filed) && decide (filed ≤ receipt.addDays 20)

/-- Elements of a merger proposal. -/
structure MergerProposal where
  identifiesMunicipalities : Bool
  newName : Bool
  limits : Bool
  seat : Bool
  justification : Bool

/-- Source: Lei 22/2012 [decreto] art. 16 n.os 1, 2 (vigor 1900-01-01). A merger proposal, presented within the art. 11
pronouncement, must contain all of a)-e). -/
def mergerProposalComplete (p : MergerProposal) (withinArt11Pronouncement : Bool) : Bool :=
  withinArt11Pronouncement && p.identifiesMunicipalities && p.newName && p.limits && p.seat && p.justification

/-- Source: Lei 22/2012 [decreto] art. 16 n.º 5 (vigor 1900-01-01). Increase of the FGM participation of a merged municipality: 15 %. -/
def fgmIncrease : Rate := 15000

/-- Source: Lei 22/2012 [decreto] art. 16 n.º 5 (vigor 1900-01-01). FGM participation (in 10⁻⁵ cent) of a municipality
created by merger: base + 15 % until the end of the mandate following the merger, base afterwards. -/
def fgmParticipation (base : Cents) (createdByMerger beforeEndOfNextMandate : Bool) : Int :=
  if createdByMerger && beforeEndOfNextMandate then scaled base 100000 + scaled base fgmIncrease
  else scaled base 100000

/-! ## Lei 13/2019 arts. 14, 15 -/

/-- Source: Lei 13/2019 [corpo] art. 16 (vigor 1900-01-01). Entry into force: day after publication (2019-02-12). -/
def lei13_entry : Date := (⟨2019, 2, 12⟩ : Date).addDays 1

/-- Grounds of CC art. 1101: a) own housing need, b) demolition / deep works, c) five-year notice. -/
inductive Ground1101 | a | b | c | other
  deriving DecidableEq, Repr

/-- Tenant situation at the entry into force of Lei 13/2019. -/
structure Tenant where
  limitedDurationNRAU26 : Bool   -- habitational limited-duration contract under NRAU art. 26 n.º 1
  yearsInPremises : Nat          -- full years of residence
  age : Nat
  disabilityPct : Nat

/-- Source: Lei 13/2019 [corpo] art. 14 n.º 3 (vigor 1900-01-01). Protected: NRAU art. 26 n.º 1 limited-duration
housing lease, more than 20 years in the premises, and age ≥ 65 or certified disability ≥ 60 %. -/
def protectedTenant (t : Tenant) : Bool :=
  t.limitedDurationNRAU26 && t.yearsInPremises > 20 && (t.age ≥ 65 || t.disabilityPct ≥ 60)

/-- Source: Lei 13/2019 [corpo] art. 14 n.º 3 (vigor 1900-01-01). For a protected tenant the landlord may oppose renewal
or denounce only on the ground of CC art. 1101 b). -/
def landlordMayTerminate (t : Tenant) (g : Ground1101) : Bool :=
  if protectedTenant t then g == .b else true

/-- "More than 20 years": exactly 20 years is not enough (age 70). -/
theorem twenty_years_not_enough :
    landlordMayTerminate ⟨true, 20, 70, 0⟩ .a = true ∧ landlordMayTerminate ⟨true, 21, 70, 0⟩ .a = false := by decide

/-- Source: Lei 13/2019 [corpo] art. 14 n.º 4 (vigor 1900-01-01). The new NRAU art. 36 n.º 10 takes effect the day
after Lei 30/2018 ceases to be in force (a parameter). -/
def nrau36n10EffectDate (lei30End : Date) : Date := lei30End.addDays 1

/-- Source: Lei 13/2019 [corpo] art. 14 n.º 5 (vigor 1900-01-01). A landlord's opposition to renewal sent during Lei
30/2018 to a tenant it covered has effect only if grounded on CC art. 1101 a). -/
def oppositionUnderLei30Effective (coveredByLei30 sentDuringLei30 : Bool) (g : Ground1101) : Bool :=
  if coveredByLei30 && sentDuringLei30 then g == .a else true

/-- Source: Lei 13/2019 [corpo] art. 15 (vigor 1900-01-01). The Government approves the injunction decree-law within
180 days (counted from entry into force). -/
def injunctionDLDeadline : Date := lei13_entry.addDays 180

theorem injunctionDLDeadline_val : injunctionDLDeadline = ⟨2019, 8, 12⟩ := by decide +kernel

/-! ## LO 4/2014 arts. 3, 5 -/

/-- Source: LO 4/2014 [decreto] art. 5 (vigor 1900-01-01). Entry into force 30 days from publication (2014-08-13). -/
def lo4_entry : Date := (⟨2014, 8, 13⟩ : Date).addDays 30

theorem lo4_entry_val : lo4_entry = ⟨2014, 9, 12⟩ := by decide +kernel

/-- Source: LO 4/2014 [decreto] art. 3 n.º 1 (vigor 1900-01-01). Arts. 33-B to 33-D apply to SIRP staff only after six
months; during that period they may ask to leave the SIRP. -/
def sirpDeferralEnd : Date := addMonths lo4_entry 6

/-- Source: LO 4/2014 [decreto] art. 3 n.º 1 (vigor 1900-01-01). A SIRP staff member may request cessation of functions
under the transitional rule iff the request falls within the six months. -/
def sirpCessationWindow (request : Date) : Bool :=
  decide (lo4_entry ≤ request) && decide (request ≤ sirpDeferralEnd)

/-- Source: LO 4/2014 [decreto] art. 3 n.º 2 (vigor 1900-01-01). SIRP staff in office then have 10 days to file the art. 33-C register. -/
def sirpRegisterDeadline : Date := sirpDeferralEnd.addDays 10

/-- Source: LO 4/2014 [decreto] art. 3 n.º 3 (vigor 1900-01-01). Members of the Conselho de Fiscalização in office: 30 days
from entry into force for the art. 8-A register. -/
def councilRegisterDeadline : Date := lo4_entry.addDays 30

theorem lo4_dates :
    sirpDeferralEnd = ⟨2015, 3, 12⟩ ∧ sirpRegisterDeadline = ⟨2015, 3, 22⟩ ∧
    councilRegisterDeadline = ⟨2014, 10, 12⟩ := by decide +kernel

/-! ## Portaria 362/2000 -/

/-- Events requiring an inspection. -/
structure GasEvents where
  layoutOrPipeChange : Bool
  gasLeak : Bool
  newSupplyContract : Bool

/-- Source: Portaria 362/2000 [anexo] art. 3 n.º 1 (vigor 1900-01-01). An inspection is due on a change of layout / section /
nature of the piping, a gas leak, or a new supply contract. -/
def inspectionRequired (e : GasEvents) : Bool := e.layoutOrPipeChange || e.gasLeak || e.newSupplyContract

/-- Features of an installation relevant to periodic inspection. -/
structure GasInstallation where
  publicUse : Bool              -- tourism / restaurant, school, hospital / health, barracks
  capacityPersons : Nat
  industrial : Bool
  annualNaturalGasM3 : Nat       -- or equivalent
  ageYears : Nat
  remodelled : Bool

/-- Source: Portaria 362/2000 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Applicable periodicities in years: 2 (a) public-use
or capacity > 250), 3 (b) industrial > 50 000 m3/year), 5 (c) more than 20 years, never remodelled). -/
def periodicities (i : GasInstallation) : List Nat :=
  (if i.publicUse || i.capacityPersons > 250 then [2] else []) ++
  (if i.industrial && i.annualNaturalGasM3 > 50000 then [3] else []) ++
  (if i.ageYears > 20 && !i.remodelled then [5] else [])

/-- Source: Portaria 362/2000 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Periodic inspection interval: shortest applicable
period (reading; the text gives no priority), `none` if the installation is in no class. -/
def periodicity (i : GasInstallation) : Option Nat := (periodicities i).min?

/-- A 25-year-old unremodelled hotel installation falls in a) and c). -/
theorem periodicity_overlap :
    periodicities ⟨true, 0, false, 0, 25, false⟩ = [2, 5] ∧ periodicity ⟨true, 0, false, 0, 25, false⟩ = some 2 := by
  decide

/-- A recent domestic installation has no periodic inspection under art. 3. -/
theorem domestic_no_periodic : periodicity ⟨false, 4, false, 0, 10, false⟩ = none := by decide

/-- Critical defects of art. 10 n.º 1. -/
inductive Critical | leak | nonMetalHose | metalHose | typeABInBedroomOrBath | typeABNoFlueSmallRoom
  deriving DecidableEq, Repr

/-- Non-critical defects of art. 10 n.º 2, by alínea. -/
inductive NonCritical | a | b | c | d | e | f | g | h | i | j | k | l | m | n | o | p | q | r | s
  deriving DecidableEq, Repr

/-- Source: Portaria 362/2000 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Non-critical defects must be removed within 3 months. -/
def nonCriticalMonths : Nat := 3

/-- Source: Portaria 362/2000 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Group whose simultaneity (≥ 2) is critical. -/
def groupTwo : List NonCritical := [.c, .k, .p]

/-- Source: Portaria 362/2000 [anexo] art. 10 n.º 4 (vigor 1900-01-01). Group whose simultaneity (≥ 3) is critical. -/
def groupThree : List NonCritical := [.a, .e, .f, .l, .n, .o, .q]

/-- Source: Portaria 362/2000 [anexo] art. 10 n.os 1, 3, 4 (vigor 1900-01-01). The findings count as a critical defect iff
there is an n.º 1 defect, two or more distinct defects among c), k), p), or three or more among a), e), f), l), n), o), q). -/
def isCritical (crit : List Critical) (nc : List NonCritical) : Bool :=
  !crit.isEmpty ||
  (groupTwo.filter (nc.contains ·)).length ≥ 2 ||
  (groupThree.filter (nc.contains ·)).length ≥ 3

/-- Source: Portaria 362/2000 [anexo] art. 10 n.º 5 (vigor 1900-01-01). With a critical defect (or one deemed so) supply
cannot start, or must be suspended. -/
def supplyAllowed (crit : List Critical) (nc : List NonCritical) : Bool := !isCritical crit nc

theorem two_of_group_two_critical : isCritical [] [.c, .p] = true := by decide
theorem two_of_group_three_not_critical : isCritical [] [.a, .e] = false := by decide
theorem mixed_groups_not_critical : isCritical [] [.c, .a, .e, .s, .r] = false := by decide

/-- Appliance placement facts relevant to art. 10 n.os 1 d), e), 2 p), q). -/
structure Appliance where
  typeA : Bool          -- not connected
  typeB : Bool          -- connected, not sealed
  bedroomOrBath : Bool
  flue : Bool           -- evacuation duct / chimney / permanent opening
  roomDm3 : Nat         -- room volume in dm3 (8 m3 = 8000)
  exemptHeater : Bool   -- n.º 2 p) exception (small water heaters installed before the Regulation)

/-- Source: Portaria 362/2000 [anexo] art. 10 n.º 1 d), e) (vigor 1900-01-01). Critical: type A/B in bedroom or bathroom;
type A/B without flue in a room under 8 m3. -/
def applianceCritical (x : Appliance) : List Critical :=
  (if (x.typeA || x.typeB) && x.bedroomOrBath then [.typeABInBedroomOrBath] else []) ++
  (if (x.typeA || x.typeB) && !x.flue && x.roomDm3 < 8000 then [.typeABNoFlueSmallRoom] else [])

/-- Source: Portaria 362/2000 [anexo] art. 10 n.º 2 p), q) (vigor 1900-01-01). Non-critical: type B without flue in a room
of 8 m3 or more (unless exempt heater); type A without chimney / opening in a room of 8 m3 or more. -/
def applianceNonCritical (x : Appliance) : List NonCritical :=
  (if x.typeB && !x.flue && x.roomDm3 ≥ 8000 && !x.exemptHeater then [.p] else []) ++
  (if x.typeA && !x.flue && x.roomDm3 ≥ 8000 then [.q] else [])

/-- An exempt type-B heater without flue: critical at 7 999 dm3, no defect at all at 8 000 dm3. -/
theorem exempt_heater_cliff :
    let small : Appliance := ⟨false, true, false, false, 7999, true⟩
    let big : Appliance := ⟨false, true, false, false, 8000, true⟩
    supplyAllowed (applianceCritical small) (applianceNonCritical small) = false ∧
    applianceCritical big = [] ∧ applianceNonCritical big = [] := by decide

/-- Outcome of an inspection. -/
inductive InspectionOutcome
  | certificate                        -- compliant: report + certificate
  | correctNow_cutSupply               -- critical: immediate removal, distributor stops supply
  | correctWithin (months : Nat)       -- non-critical: correction within the art. 10 period, then re-inspection
  deriving DecidableEq, Repr

/-- Source: Portaria 362/2000 [anexo] art. 4 n.os 3-5 (vigor 2001-07-15). No certificate while anomalies remain; critical
defects: immediate removal and supply cut; non-critical: correction within the art. 10 maximum, then new inspection.
Source: Portaria 362/2000 [anexo] art. 14 n.os 1, 2 (vigor 1900-01-01). Certificate only when the installation complies;
otherwise notification of the corrections, no certificate until executed and verified. -/
def inspectionOutcome (crit : List Critical) (nc : List NonCritical) : InspectionOutcome :=
  if isCritical crit nc then .correctNow_cutSupply
  else if nc.isEmpty then .certificate
  else .correctWithin nonCriticalMonths

/-- Source: Portaria 362/2000 [anexo] art. 4 n.º 6 (vigor 2001-07-15). Corrections only by an installer credentialed by DGE. -/
def correctionValid (byCredentialedInstaller : Bool) : Bool := byCredentialedInstaller

theorem no_certificate_with_defects (crit : List Critical) (nc : List NonCritical)
    (h : inspectionOutcome crit nc = .certificate) : crit = [] ∧ nc = [] := by
  unfold inspectionOutcome isCritical at h
  cases crit <;> cases nc <;> simp_all <;> split at h <;> simp_all

/-- Source: Portaria 362/2000 [anexo] art. 14 n.º 3 (vigor 1900-01-01). Certificate and report sent to the requester within
15 days of the inspection. -/
def certificateDeadline (inspection : Date) : Date := inspection.addDays 15

/-- Source: Portaria 362/2000 [anexo] art. 15 n.os 1, 4 (vigor 1900-01-01). Project appraisal and inspections: 10 working days
from acceptance of the request. -/
def appraisalWorkingDays : Nat := 10

/-- Source: Portaria 362/2000 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Working days left after the requester answers a request
for clarification made when `elapsed` working days had run. `restart = true`: "reiniciando-se" as a fresh period;
`false`: suspension, the remainder resumes. -/
def appraisalDaysAfterAnswer (elapsed : Nat) (restart : Bool) : Nat :=
  if restart then appraisalWorkingDays else appraisalWorkingDays - elapsed

theorem appraisal_readings_differ (k : Nat) (h1 : 0 < k) (h2 : k ≤ 10) :
    appraisalDaysAfterAnswer k true ≠ appraisalDaysAfterAnswer k false := by
  simp [appraisalDaysAfterAnswer, appraisalWorkingDays]; omega

/-- Source: Portaria 362/2000 [anexo] art. 15 n.os 3, 5 (vigor 1900-01-01). The project is approved only if clarifications
requested are supplied within 30 days of the request and are sufficient. -/
def projectMayBeApproved (clarificationRequested : Bool) (daysToAnswer : Option Nat) (sufficient : Bool) : Bool :=
  if clarificationRequested then
    match daysToAnswer with
    | some d => d ≤ 30 && sufficient
    | none => false
  else true

/-- Source: Portaria 362/2000 [anexo] art. 17 n.º 2 (vigor 1900-01-01). Reclamação to the territorial DRE within 15 days of
knowledge of the act.
Source: Portaria 362/2000 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Reclamations on Estatuto art. 8 n.º 1 situations are reported to DGE. -/
def reclamationTimely (knowledge filed : Date) : Bool :=
  decide (knowledge ≤ filed) && decide (filed ≤ knowledge.addDays 15)

/-- Source: Portaria 362/2000 [anexo] art. 17 n.º 3 (vigor 1900-01-01). Whether DGE must be told of the reclamation. -/
def reclamationToDGE (concernsArt8n1 : Bool) : Bool := concernsArt8n1

/-! ## Portaria 64/2009 -/

/-- Fire-brigade affiliation and rank for art. 4 n.º 4 b). -/
inductive FireRank
  | munAdjuntoTecnico | munSubchefe1a | munLower           -- i) professional / mixed municipal brigades
  | volAdjuntoComandoTrained | volOficial2a | volBombeiro1a | volLower  -- ii) voluntary / mixed association brigades
  deriving DecidableEq, Repr

/-- Source: Portaria 64/2009 [corpo] art. 4 n.º 3 (vigor 2020-07-19). Municipal technicians: recognised architecture /
engineering / technical-engineering degree, registered in the professional order, specific SCIE training. -/
def municipalTechnicianEligible (degree registeredInOrder scieTraining : Bool) : Bool :=
  degree && registeredInOrder && scieTraining

/-- Source: Portaria 64/2009 [corpo] art. 4 n.º 4 (vigor 2020-07-19). Fire-brigade members: SCIE training, at least the
listed rank, and at least the 12th school year. -/
def firefighterEligible (scieTraining : Bool) (rank : FireRank) (schoolYears : Nat) : Bool :=
  scieTraining && schoolYears ≥ 12 &&
  match rank with
  | .munLower | .volLower => false
  | _ => true

/-- Prior involvement of the credentialed entity with the building. -/
structure ScieHistory where
  gaveOpinionOnProject : Bool
  didVistoria : Bool
  buildingHadVistoria : Bool
  didLastRegularInspection : Bool
  personalInterest : Bool   -- own, as representative or business manager, or of spouse / relatives (n.º 2 b))

/-- Acts a credentialed entity may perform. -/
inductive ScieAct | vistoria | firstRegularInspection | regularInspection | opinion
  deriving DecidableEq, Repr

/-- Source: Portaria 64/2009 [corpo] art. 11 n.os 1, 2 (vigor 2020-07-19). The entity is impeded from the act. -/
def impeded (h : ScieHistory) : ScieAct → Bool
  | .vistoria => h.personalInterest || h.gaveOpinionOnProject
  | .firstRegularInspection =>
      h.personalInterest || h.didVistoria || (!h.buildingHadVistoria && h.gaveOpinionOnProject)
  | .regularInspection => h.personalInterest || h.didLastRegularInspection
  | .opinion => h.personalInterest

/-- Source: Portaria 64/2009 [corpo] art. 14 (vigor 2020-07-19). Remuneration: 60 % of the fee. -/
def scieRemunerationRate : Rate := 60000

/-- Who is paid by ANEPC. -/
inductive Payee | municipality | firefightersAssociation
  deriving DecidableEq, Repr

/-- Source: Portaria 64/2009 [corpo] art. 14 b), c) (vigor 2020-07-19). Amount (10⁻⁵ cent) and payee: the municipality for
entities credentialed under art. 3 n.º 2, the humanitarian association for those under art. 3 n.º 3. -/
def scieRemuneration (fee : Cents) (underArt3n3 : Bool) : Int × Payee :=
  (scaled fee scieRemunerationRate, if underArt3n3 then .firefightersAssociation else .municipality)

/-! ## Portaria 773/2009 -/

/-- Source: Portaria 773/2009 [corpo] art. 8 (vigor 2020-10-01). Registered entities notify ANEPC of changes within 10 days. -/
def changeNotificationTimely (change notified : Date) : Bool := decide (notified ≤ change.addDays 10)

/-! ## Portaria 21/2023 -/

/-- Source: Portaria 21/2023 [corpo] art. 21 (vigor 2024-01-06). Entry into force the day after publication (2023-01-06). -/
def p21_entry : Date := (⟨2023, 1, 6⟩ : Date).addDays 1

/-- Source: Portaria 21/2023 [corpo] art. 21 (vigor 2024-01-06). Effects until 2024-12-31 (unless extended). -/
def p21_effectsEnd : Date := ⟨2024, 12, 31⟩

/-- A candidate for the programme. -/
structure Candidate where
  workerOfAffectedEmployer : Bool       -- incl. employer in energy-transition / efficiency process
  paidMemberOfAffectedMicro : Bool      -- n.º 2
  unemployed : Bool
  registeredIEFP : Bool
  age : Nat

/-- Source: Portaria 21/2023 [corpo] art. 3 n.os 1, 2 (vigor 2024-01-06). Recipients: workers of affected employers (paid
statutory members of affected micro-enterprises equated), or unemployed aged ≥ 18 registered at IEFP. -/
def recipient (c : Candidate) : Bool :=
  c.workerOfAffectedEmployer || c.paidMemberOfAffectedMicro || (c.unemployed && c.registeredIEFP && c.age ≥ 18)

/-- Source: Portaria 21/2023 [corpo] art. 3 n.º 3 (vigor 2024-01-06). Priority recipient: a recipient in one of a)-e). -/
def priorityRecipient (c : Candidate) (inPriorityCondition : Bool) : Bool := recipient c && inPriorityCondition

/-- A course in a training project. -/
structure Course where
  hours : Nat
  tailored : Bool         -- "à medida"
  practicalHours : Nat    -- work-based practical training

/-- Source: Portaria 21/2023 [corpo] art. 6 n.os 4-7 (vigor 1900-01-01). Project validity: each course 25-350 h (tailored
courses free of the minimum, up to 50 % of the project hours); practical training at most the course length and
mandatory with unemployed trainees; IEFP-approved exceptional cases are free of the limits. -/
def projectValid (cs : List Course) (hasUnemployed exceptionalApproved : Bool) : Bool :=
  let total := (cs.map Course.hours).foldl (· + ·) 0
  let tailoredH := ((cs.filter Course.tailored).map Course.hours).foldl (· + ·) 0
  let practical := cs.all fun c => c.practicalHours ≤ c.hours && (!hasUnemployed || c.practicalHours > 0)
  practical &&
  (exceptionalApproved ||
    (cs.all (fun c => c.hours ≤ 350 && (c.tailored || 25 ≤ c.hours)) && 2 * tailoredH ≤ total))

/-- Source: Portaria 21/2023 [corpo] art. 7 n.os 1, 3 (vigor 1900-01-01). Groups of 12-30 trainees, or other sizes when duly
justified and with prior IEFP authorisation. -/
def groupSizeOk (n : Nat) (justifiedAndAuthorised : Bool) : Bool := (12 ≤ n && n ≤ 30) || justifiedAndAuthorised

/-- Source: Portaria 21/2023 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Maximum monthly bolsa for unemployed trainees:
1 RMMG at QNQ level ≥ 5, 85 % of RMMG otherwise (10⁻⁵ cent). -/
def maxBolsa (rmmg : Cents) (qnqLevel : Nat) : Int :=
  if qnqLevel ≥ 5 then scaled rmmg 100000 else scaled rmmg 85000

/-- Source: Portaria 21/2023 [corpo] art. 13 n.º 4 (vigor 1900-01-01). Employer support: 50 % of IAS per worker covered,
whatever the number of actions attended (10⁻⁵ cent). -/
def employerSupport (ias : Cents) (workers : Nat) : Int := scaled ias 50000 * workers

/-- Source: Portaria 21/2023 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Minimum hires: at least 80 % of those who completed
with success (rounded up). -/
def minHires (completed : Nat) : Nat := (80 * completed + 99) / 100

/-- Source: Portaria 21/2023 [corpo] art. 14 n.º 2 a), b) (vigor 1900-01-01). Minimum gross monthly base pay (cents):
1 320 € for a young person up to 35 inclusive with QNQ level ≥ 5, 2 × IAS otherwise (subject to the IRCT). -/
def minPay (ias : Cents) (age qnqLevel : Nat) : Cents :=
  if age ≤ 35 && qnqLevel ≥ 5 then 132000 else 2 * ias

/-- Source: Portaria 21/2023 [corpo] art. 14 n.os 2, 3 (vigor 1900-01-01). Hiring duty met: enough open-ended contracts at
the minimum pay, each signed within 60 days of the end of training. -/
def hiringDutyMet (completed : Nat) (hires : List (Date × Bool)) (trainingEnd : Date) : Bool :=
  -- each hire: (contract date, open-ended at or above the minimum pay)
  (hires.filter fun h => h.2 && decide (h.1 ≤ trainingEnd.addDays 60)).length ≥ minHires completed

/-- Source: Portaria 21/2023 [corpo] art. 14 n.º 4 (vigor 1900-01-01). Employers training their own staff keep the
contracts for 12 months after training ends. -/
def retentionEnd (trainingEnd : Date) : Date := addMonths trainingEnd 12

/-- Source: Portaria 21/2023 [corpo] art. 20 n.º 1 (vigor 1900-01-01). IEFP's specific regulation approved within 10 days of entry into force. -/
def regulationDeadline : Date := p21_entry.addDays 10

theorem regulationDeadline_val : regulationDeadline = ⟨2023, 1, 17⟩ := by decide +kernel

theorem minHires_examples : minHires 12 = 10 ∧ minHires 10 = 8 ∧ minHires 30 = 24 := by decide

/-- The 80 % floor is really at least 80 %. -/
theorem minHires_ge (n : Nat) : 80 * n ≤ 100 * minHires n := by unfold minHires; omega

end Law.Acts.Varios.P1855
