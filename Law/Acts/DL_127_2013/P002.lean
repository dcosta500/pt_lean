import Law.Common

/-!
# Decreto-Lei n.º 127/2013 (emissões industriais), batch 002

## Articles formalized
Art. 40 (final decision on the LA: deadlines, rejection grounds, standard licences), 42 (closure phase: base report,
decommissioning plan, tacit approval), 45 (aggregation of combustion units), 46 (which part of annex V applies,
derogations, extensions), 48 (national transition plan), 49 (limited-life derogation), 50 (small isolated grids),
51 (local heating plants), 52 (CO2 capture readiness), 53 (breakdown of abatement), 56 (mixed firing), 59 (existing
incineration plant), 60 (incineration licensing: models and deadlines), 61 (final decision: roles, seven-year
validity), 62 (n.º 3: review of licences), 66 (alterations), 71 (formulation and instruction of the application),
72 (meeting of the entities), 73 (opinions), 74 (decision approving the installation), 76 (pre-operation inspection).

## Modelling choices and readings
* Procedural deadlines count in calendar days on an abstract day line (`Nat := Nat`); a "prazo de N dias contados da
  data X" ends on day X + N and an act is on time when its day is at most that. Fixed historical dates use `Law.Date`.
* Art. 40: n.º 3 halves the deadlines of n.os 1 and 2 (80 -> 40, 50 -> 25). When n.º 4 (simultaneous AIA/RPAG) and
  n.º 5 (late TURH) both apply, the later of the two dates is taken; n.º 5 only ever lengthens (`turh_never_shortens`).
  n.º 9 (standard licences) is modelled by having no deadline from this article.
* Art. 40 n.º 6: the rejection grounds are Bool facts (the statute leaves their assessment to the APA); g) has the
  justification of art. 30 n.º 6 as an input.
* Art. 45: "licença a partir de 1 de julho de 1987" is inclusive; art. 48 n.º 7, 49 h) and 50 n.º 3 say "depois de",
  strict. Powers are in kW (15 MW = 15 000 kW). n.º 3 is applied to both n.º 1 and n.º 2 complexes.
* Art. 46 n.os 2 and 3 can both apply to one permit (an old plant that benefited from the art. 6 exemption of
  DL 178/2003); the text then asks for part 1 and part 2 of annex V. Both readings are defined and the overlap is
  exhibited (`overlap_example`); it is not claimed as a defect because n.º 3 reads as the special rule.
* Art. 46 n.os 7-9: the 6 months are calendar months (clamped to the end of the month), the 10 days are days;
  the "necessidade prioritária" lifts the 10-day limit.
* Art. 49: when n.º 4 and n.º 5 both seem to apply the 32 000 hours of n.º 5 are taken (the text does not say).
  Percentages by weight are in permille so that 45 % = 450.
* Art. 51: the five-year moving average is read as the ratio of the five-year totals.
* Art. 56 n.º 1: the weighted VLE is kept as a fraction (numerator, denominator) because the statute gives no
  rounding; `weightedVLEWithin` compares exactly. The "combustível determinante" is a flag of the fuel (not defined
  in the text). n.º 2 is optional ("podem aplicar-se").
* Art. 59 a): "em funcionamento e autorizada a laborar antes de 28 de dezembro de 2002" is read as: authorised and
  started operating before that date. Then a) is implied by b) (`existing_a_implies_b`).
* Art. 66 n.º 2 d): "mais de 30 %" strict. n.º 6: "igual ao valor dos limiares" is inclusive; the annex I
  threshold is a parameter.
* Art. 71 n.º 3: the 20 days are counted from the application. Art. 73 n.º 5: the suspension is the number of days
  between the day the request is received and the day the entity receives the answer.
* Art. 76 n.º 3 b): "não deve exceder uma semana" is read as at most 7 calendar days counting both ends.
* The annex V tables, the annex I thresholds and the CAE classification beyond the four codes listed are not in the
  DB text and are inputs.

## Findings
None. Art. 46 n.os 2/3 and art. 59 a)/b) overlap, art. 71 n.º 4 (a silent APA after n.º 3 is treated as regular
instruction) and art. 66 n.os 3-4 (silence of the APA leads to a mere averbamento, even for a substantial change)
are discussed in theorems but depend on readings; not claimed.

## Left out
Art. 40 n.os 7, 8 (communications; LA has no term except arts. 19 n.º 7, 19-A, 22). Art. 42 n.º 2 (content of the base
report, "designadamente"). Art. 46 n.os 1, 13, 14 beyond the VLE routing, n.º 10; annex V values. Art. 48 n.os 8 b)-d)
numbers (computed from annex V), 9, 11-13. Art. 49 n.os 2-3 (reports to the Commission). Art. 50 n.º 4. Art. 51 n.os 2-3.
Art. 52 n.º 2 (verification by the EC), "adequado". Art. 53 n.º 1. Art. 56 n.º 2 b) beyond the arithmetic. Art. 60 n.os 1, 3, 4.
Art. 61 n.º 2 (revoked). Art. 62 n.os 1-2 (minimisation, portaria). Art. 71 n.º 1, 7. Art. 72 n.os 3-5. Art. 74 n.os 1, 2, 6, 7.
Art. 76 n.os 5-6.
-/

namespace Law.Acts.DL_127_2013.P002

open Law

/-- Add `n` calendar months, clamping the day to the length of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let tot := t.m - 1 + n
  let y := t.y + tot / 12
  let m := tot % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Add `n` calendar years (29 February becomes 28 February). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-- The decision is tacit when no decision was communicated by the end of the period of `days` after `submitted`. -/
def tacitAfter (days : Nat) (submitted : Nat) (decisionOn : Option Nat) : Bool :=
  match decisionOn with
  | none => true
  | some d => decide (submitted + days < d)

/-! ## Article 40 -/

/-- Source: DL 127/2013 [decreto] art. 40 n.º 1 a 3 (vigor 2025-08-13). Days for the LA decision: 80, 50 with prior AIA, halved when an accredited entity instructed. -/
def laBaseDays (priorAIA accredited : Bool) : Nat :=
  let d := if priorAIA then 80 - 30 else 80
  if accredited then d / 2 else d

/-- Facts of an LA procedure used to fix the decision deadline. -/
structure LAProcess where
  receivedOn : Nat
  priorAIA : Bool
  accredited : Bool
  /-- art. 40 n.º 9: standardised licence. -/
  standardLicence : Bool
  /-- day of the DIA / location opinion / safety report approval, when the LA runs together with AIA or RPAG. -/
  simultaneousEvent : Option Nat
  turhNeeded : Bool
  turhIssuedOn : Option Nat

/-- Source: DL 127/2013 [decreto] art. 40 n.º 4 (vigor 2025-08-13). With simultaneous AIA/RPAG the decision is due 10 days after the DIA etc.; otherwise the n.os 1-3 date. -/
def laDeadlineSimultaneous (p : LAProcess) : Nat :=
  match p.simultaneousEvent with
  | some e => e + 10
  | none => p.receivedOn + laBaseDays p.priorAIA p.accredited

/-- Source: DL 127/2013 [decreto] art. 40 n.º 5, 9 (vigor 2025-08-13). Last day of the LA decision: none for standard licences; a TURH issued after the n.os 1-3 deadline gives 3 days from its issue. -/
def laDecisionDeadline (p : LAProcess) : Option Nat :=
  if p.standardLicence then none
  else
    let base := p.receivedOn + laBaseDays p.priorAIA p.accredited
    let d4 := laDeadlineSimultaneous p
    match p.turhNeeded, p.turhIssuedOn with
    | true, some t => if base < t then some (max d4 (t + 3)) else some d4
    | _, _ => some d4

/-- Grounds of art. 40 n.º 6 (as facts established by the APA). -/
structure LAGrounds where
  diaUnfavourable : Bool      -- a)
  safetyOrLocation : Bool     -- b)
  tegeeRefused : Bool         -- c)
  turhRefused : Bool          -- d)
  pgepRefused : Bool          -- e)
  cannotMeetVLE : Bool        -- f)
  departsFromMTD : Bool       -- g)
  mtdJustifiedArt30n6 : Bool  -- justification of art. 30 n.º 6 that removes g)
  missingEssential : Bool     -- h)
  otherNonCompliance : Bool   -- i), already with "relevo suficiente"

/-- Source: DL 127/2013 [decreto] art. 40 n.º 6 (vigor 2025-08-13). The LA is rejected when any of the grounds a) to i) holds (g only without the art. 30 n.º 6 justification). -/
def laRejected (g : LAGrounds) : Bool :=
  g.diaUnfavourable || g.safetyOrLocation || g.tegeeRefused || g.turhRefused || g.pgepRefused
    || g.cannotMeetVLE || (g.departsFromMTD && !g.mtdJustifiedArt30n6) || g.missingEssential
    || g.otherNonCompliance

theorem accredited_halves : laBaseDays false true = 40 ∧ laBaseDays true true = 25 ∧
    laBaseDays false false = 80 ∧ laBaseDays true false = 50 := by decide

theorem accredited_never_longer (a : Bool) : laBaseDays a true ≤ laBaseDays a false := by
  cases a <;> decide

/-- A late TURH can only postpone the deadline, never advance it. -/
theorem turh_never_shortens (p : LAProcess) (h : p.standardLicence = false) :
    ∃ d d', laDecisionDeadline p = some d ∧ laDecisionDeadline { p with turhNeeded := false } = some d' ∧ d' ≤ d := by
  have e : laDecisionDeadline { p with turhNeeded := false } = some (laDeadlineSimultaneous p) := by
    simp [laDecisionDeadline, h, laDeadlineSimultaneous]
  rw [e]
  unfold laDecisionDeadline
  simp only [h]
  cases hn : p.turhNeeded <;> cases ht : p.turhIssuedOn <;> simp
  all_goals try (exact ⟨_, rfl, Nat.le_refl _⟩)
  split <;> exact ⟨_, rfl, by omega⟩

/-- Standard licences have no deadline under this article (n.º 9). -/
theorem standard_licence_no_deadline (p : LAProcess) (h : p.standardLicence = true) :
    laDecisionDeadline p = none := by simp [laDecisionDeadline, h]

/-! ## Article 42 -/

/-- Moment at which the base report must be submitted. -/
inductive BaseReportMoment
  | beforeStart | firstRenewalOrChange
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Base report required only if relevant hazardous substances are used, produced or released; due before operation starts, or at the first renewal/substantial change/update when already operating. -/
def baseReportDue (hazardousSubstances alreadyOperating : Bool) : Option BaseReportMoment :=
  if hazardousSubstances then
    some (if alreadyOperating then .firstRenewalOrChange else .beforeStart)
  else none

/-- Source: DL 127/2013 [decreto] art. 42 n.º 4 (vigor 1900-01-01). Site must be restored to satisfactory conditions, or to the initial state (base report) if the installation caused significant pollution. -/
inductive RestoreTarget | satisfactory | initialState
  deriving DecidableEq, Repr

def restoreTarget (significantPollution : Bool) : RestoreTarget :=
  if significantPollution then .initialState else .satisfactory

/-- Source: DL 127/2013 [decreto] art. 42 n.º 6 (vigor 1900-01-01). Tacit approval: 90 days for the decommissioning plan (n.º 3), 30 days for the completion report (n.º 5). -/
inductive ClosureRequest | decommissioningPlan | completionReport
  deriving DecidableEq, Repr

def closureTacitDays : ClosureRequest → Nat
  | .decommissioningPlan => 90
  | .completionReport => 30

def closureTacitlyApproved (r : ClosureRequest) (submitted : Nat) (decisionOn : Option Nat) : Bool :=
  tacitAfter (closureTacitDays r) submitted decisionOn

/-- Source: DL 127/2013 [decreto] art. 42 n.º 7 (vigor 1900-01-01). After the total definitive closure of the PCIP activity the licence stays valid (applicable points) until the final decommissioning report is approved. -/
def licenceKeptAfterClosure (totalPCIPClosure finalReportApproved : Bool) : Bool :=
  totalPCIPClosure && !finalReportApproved

/-- Source: DL 127/2013 [decreto] art. 42 n.º 8 (vigor 1900-01-01). Without a base report, on definitive cessation the operator must remove/control/contain/reduce the substances so the site poses no significant risk. -/
def residualDutyOnCessation (baseReportWasRequired : Bool) : Bool := !baseReportWasRequired

theorem report_period_longer : closureTacitDays .completionReport < closureTacitDays .decommissioningPlan := by decide

/-! ## Article 45 -/

/-- A combustion unit. Power in kW. -/
structure CombustionUnit where
  powerKW : Nat
  stack : Nat
  firstLicence : Option Date
  completeApplication : Option Date
  /-- the APA's view that, for technical and economic reasons, the gases could go to a common stack. -/
  apaSaysCouldShareStack : Bool

/-- 15 MW in kW (art. 45 n.º 3). -/
def minUnitKW : Nat := 15000

/-- Source: DL 127/2013 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Licensed (or complete application) from 1 July 1987. -/
def licensedFrom1987 (u : CombustionUnit) : Bool :=
  (match u.firstLicence with | some d => decide ((⟨1987, 7, 1⟩ : Date) ≤ d) | none => false)
  || (match u.completeApplication with | some d => decide ((⟨1987, 7, 1⟩ : Date) ≤ d) | none => false)

/-- Source: DL 127/2013 [decreto] art. 45 n.º 1, 2 (vigor 1900-01-01). The units form one installation when they share a stack, or all were licensed from 1987-07-01 and the APA considers they could. -/
def formsOneInstallation (us : List CombustionUnit) : Bool :=
  match us with
  | [] => false
  | u :: rest =>
      rest.all (fun v => v.stack == u.stack)
      || (us.all (fun v => licensedFrom1987 v && v.apaSaysCouldShareStack))

/-- Source: DL 127/2013 [decreto] art. 45 n.º 3 (vigor 1900-01-01). Total nominal thermal power of a complex: sum of the units of at least 15 MW. -/
def complexPowerKW (us : List CombustionUnit) : Nat :=
  (us.filter (fun u => minUnitKW ≤ u.powerKW)).foldl (fun s u => s + u.powerKW) 0

/-- Small units never count: a complex of units below 15 MW each has total power zero. -/
theorem small_units_vanish (us : List CombustionUnit) (h : ∀ u ∈ us, u.powerKW < minUnitKW) :
    complexPowerKW us = 0 := by
  unfold complexPowerKW
  have : us.filter (fun u => minUnitKW ≤ u.powerKW) = [] := by
    rw [List.filter_eq_nil_iff]
    intro u hu
    have := h u hu
    simp; omega
  rw [this]; rfl

/-- Example: ten 14.9 MW units on one stack have zero aggregated power for art. 45. -/
example : complexPowerKW (List.replicate 10 ⟨14900, 1, none, none, false⟩) = 0 := by decide

/-! ## Article 46 -/

/-- Parts of annex V. -/
inductive AnnexVPart | part1 | part2
  deriving DecidableEq, Repr

/-- Facts of a combustion permit for art. 46. -/
structure CombustionPermit where
  licenceDate : Option Date
  completeApplicationDate : Option Date
  operationStart : Date
  /-- exemption of art. 6 of DL 178/2003. -/
  hasArt6Exemption : Bool
  /-- still operating after 1 January 2016. -/
  operatingAfter2016 : Bool

/-- Source: DL 127/2013 [decreto] art. 46 n.º 2 (vigor 1900-01-01). Licensed (or complete application) before 7 Jan 2013 and operating by 7 Jan 2014: part 1 of annex V. -/
def n2Applies (p : CombustionPermit) : Bool :=
  ((match p.licenceDate with | some d => decide (d < (⟨2013, 1, 7⟩ : Date)) | none => false)
   || (match p.completeApplicationDate with | some d => decide (d < (⟨2013, 1, 7⟩ : Date)) | none => false))
  && decide (p.operationStart ≤ (⟨2014, 1, 7⟩ : Date))

/-- Source: DL 127/2013 [decreto] art. 46 n.º 3 (vigor 1900-01-01). Art. 6 exemption of DL 178/2003 and still operating after 1 Jan 2016: part 2. -/
def n3Applies (p : CombustionPermit) : Bool := p.hasArt6Exemption && p.operatingAfter2016

/-- Source: DL 127/2013 [decreto] art. 46 n.º 2 a 4 (vigor 1900-01-01). Literal reading: every part the permit is caught by; n.º 4 (part 2) for permits outside n.os 2 and 3. -/
def requiredParts (p : CombustionPermit) : List AnnexVPart :=
  (if n2Applies p then [AnnexVPart.part1] else []) ++ (if n3Applies p then [AnnexVPart.part2] else [])
  ++ (if !n2Applies p && !n3Applies p then [AnnexVPart.part2] else [])

/-- Reading A: n.º 2 prevails when both apply. -/
def partN2First (p : CombustionPermit) : AnnexVPart :=
  if n2Applies p then .part1 else .part2

/-- Reading B: n.º 3 (the special case) prevails when both apply. -/
def partN3First (p : CombustionPermit) : AnnexVPart :=
  if n3Applies p then .part2 else if n2Applies p then .part1 else .part2

/-- An old plant with the art. 6 exemption, licensed 2002, running since 2003, still running in 2016. -/
def overlapExample : CombustionPermit :=
  ⟨some ⟨2002, 1, 1⟩, none, ⟨2003, 1, 1⟩, true, true⟩

theorem overlap_example :
    requiredParts overlapExample = [.part1, .part2] ∧ partN2First overlapExample ≠ partN3First overlapExample := by
  decide

/-- Source: DL 127/2013 [decreto] art. 46 n.º 5, 6 (vigor 1900-01-01). VLE are applied to each common stack but by reference to the total nominal power of the whole installation. -/
def vleReferencePowerKW (installation : List CombustionUnit) : Nat := complexPowerKW installation

/-- Kinds of derogation of n.º 7. -/
inductive DerogationKind | lowSulphurShortage | gasSupplyInterruption
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 46 n.º 7 (vigor 1900-01-01). Request conditions: (a) normally uses low-sulphur fuel and cannot comply because of a serious shortage proved by the EC; (b) gas-only plant exceptionally using other fuels because of a sudden gas interruption. -/
def derogationRequestable (k : DerogationKind) (normallyLowSulphur shortageProvedByEC gasOnly exceptionalOtherFuel suddenGasCut : Bool) : Bool :=
  match k with
  | .lowSulphurShortage => normallyLowSulphur && shortageProvedByEC
  | .gasSupplyInterruption => gasOnly && exceptionalOtherFuel && suddenGasCut

/-- Source: DL 127/2013 [decreto] art. 46 n.º 8 (vigor 1900-01-01). Latest end of a derogation: 6 months (a); 10 days (b) unless there is a priority need to keep energy supplies (no limit then). -/
def derogationLatestEnd (k : DerogationKind) (start : Date) (priorityEnergyNeed : Bool) : Option Date :=
  match k with
  | .lowSulphurShortage => some (addMonths start 6)
  | .gasSupplyInterruption => if priorityEnergyNeed then none else some (start.addDays 10)

/-- Source: DL 127/2013 [decreto] art. 46 n.º 9 (vigor 1900-01-01). The APA may fix a period different from the requested one but within the n.º 8 maximum. -/
def derogationPeriodValid (k : DerogationKind) (start finish : Date) (priorityEnergyNeed : Bool) : Bool :=
  match derogationLatestEnd k start priorityEnergyNeed with
  | some e => decide (finish ≤ e)
  | none => true

/-- Scope of the part 2 VLE after an extension or alteration. -/
inductive VLEScope | extendedPartOnly | alteredPartOnly
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 46 n.º 11 (vigor 1900-01-01). Extension: part 2 VLE apply to the extended part, set by the nominal power of the whole installation. -/
def extensionRegime : AnnexVPart × VLEScope := (.part2, .extendedPartOnly)

/-- Source: DL 127/2013 [decreto] art. 46 n.º 12 (vigor 1900-01-01). Alteration with environmental consequences affecting a part of at least 50 MW: part 2 applies to the altered part, by the power of the whole. -/
def alterationRegime (envConsequences : Bool) (alteredPartKW : Nat) : Option (AnnexVPart × VLEScope) :=
  if envConsequences && 50000 ≤ alteredPartKW then some (.part2, .alteredPartOnly) else none

/-- Source: DL 127/2013 [decreto] art. 46 n.º 13 (vigor 1900-01-01). Diesel engines: only the VLE of point 11 of parts 1 and 2 of annex V apply (`true` = only those). -/
def dieselOnlyPoint11 (isDieselEngine : Bool) : Bool := isDieselEngine

/-- Source: DL 127/2013 [decreto] art. 46 n.º 14 (vigor 1900-01-01). Pulp recovery boilers: the licence VLE at the date of entry into force are kept as a minimum. -/
def recoveryBoilerVLEOk (licenceVLEAtEntryIntoForce newVLE : Nat) : Bool := decide (newVLE ≤ licenceVLEAtEntryIntoForce)

theorem alteration_threshold_inclusive : (alterationRegime true 50000).isSome ∧ (alterationRegime true 49999).isNone := by decide

/-- A gas-only exceptional derogation is much shorter than the sulphur one, unless there is a priority need. -/
theorem gas_derogation_shorter : derogationLatestEnd .gasSupplyInterruption ⟨2020, 1, 1⟩ false = some ⟨2020, 1, 11⟩
    ∧ derogationLatestEnd .lowSulphurShortage ⟨2020, 1, 31⟩ false = some ⟨2020, 7, 31⟩
    ∧ derogationLatestEnd .lowSulphurShortage ⟨2020, 8, 31⟩ false = some ⟨2021, 2, 28⟩ := by decide

/-! ## Common conditions of arts. 48 to 51 -/

/-- Source: DL 127/2013 [decreto] art. 48 n.º 7 (vigor 1900-01-01). More than 500 MW, solid fuels, first licence after 1 July 1987: NOx VLE of part 1 of annex V (same rule in art. 49 n.º 1 h) and art. 50 n.º 3). -/
def mustMeetNOxPart1 (powerKW : Nat) (solidFuel : Bool) (firstLicence : Date) : Bool :=
  decide (500000 < powerKW) && solidFuel && decide ((⟨1987, 7, 1⟩ : Date) < firstLicence)

/-- "Pelo menos mantidos": the new limit is no higher than the one in the licence at 31 December 2015. -/
def vleNotRelaxed (limit2015 limitNow : Nat) : Bool := decide (limitNow ≤ limit2015)

/-- The old-plant condition of arts. 48 n.º 1 and 51 n.º 1 b): first licence (or complete application) before 27 Nov 2002 and in operation by 27 Nov 2003. -/
def pre2002Plant (firstLicence completeApplication : Option Date) (operationStart : Date) : Bool :=
  ((match firstLicence with | some d => decide (d < (⟨2002, 11, 27⟩ : Date)) | none => false)
   || (match completeApplication with | some d => decide (d < (⟨2002, 11, 27⟩ : Date)) | none => false))
  && decide (operationStart ≤ (⟨2003, 11, 27⟩ : Date))

/-! ## Article 48 -/

/-- Pollutants of the PTN. -/
inductive Pollutant | nox | so2 | dust
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 48 n.º 1 (vigor 1900-01-01). The PTN may be made and applied between 1 Jan 2016 and 30 Jun 2020. -/
def ptnPeriodOpen (t : Date) : Bool :=
  decide ((⟨2016, 1, 1⟩ : Date) ≤ t) && decide (t ≤ (⟨2020, 6, 30⟩ : Date))

/-- Source: DL 127/2013 [decreto] art. 48 n.º 2, 3 (vigor 1900-01-01). Pollutants covered: NOx, SO2 and dust; for gas turbines only NOx. -/
def ptnPollutants (gasTurbine : Bool) : List Pollutant :=
  if gasTurbine then [.nox] else [.nox, .so2, .dust]

/-- Source: DL 127/2013 [decreto] art. 48 n.º 1, 4 (vigor 1900-01-01). Eligible: the old-plant condition and none of the exclusions (art. 49 n.º 1 or art. 51 applies; refinery low-calorific gases; art. 6 exemption). -/
def ptnEligible (oldPlant coveredByArt49or51 refineryLowCalorificGas art6Exemption : Bool) : Bool :=
  oldPlant && !coveredByArt49or51 && !refineryLowCalorificGas && !art6Exemption

/-- Source: DL 127/2013 [decreto] art. 48 n.º 5 (vigor 1900-01-01). A plan plant is exempt from the art. 46 n.º 2 VLE only for pollutants covered by the plan. -/
def ptnExemptFromVLE (gasTurbine : Bool) (p : Pollutant) : Bool := (ptnPollutants gasTurbine).contains p

/-- Source: DL 127/2013 [decreto] art. 48 n.º 8 d) (vigor 1900-01-01). Thresholds for 2017 and 2018 fall linearly between the 2016 and 2019 thresholds; returned multiplied by 3 to stay exact. -/
def ptnThresholdTimes3 (t2016 t2019 : Int) (year : Nat) : Option Int :=
  match year with
  | 2016 => some (3 * t2016)
  | 2017 => some (2 * t2016 + t2019)
  | 2018 => some (t2016 + 2 * t2019)
  | 2019 => some (3 * t2019)
  | 2020 => some (3 * t2019)
  | _ => none

/-- Source: DL 127/2013 [decreto] art. 48 n.º 8 e) (vigor 1900-01-01). When a plan plant closes, the total emissions of the remaining ones may not rise because of it. -/
def closureDoesNotRaiseOthers (othersBefore othersAfter : Nat) : Bool := decide (othersAfter ≤ othersBefore)

/-- Source: DL 127/2013 [decreto] art. 48 n.º 10 (vigor 1900-01-01). A new PTN version is assessed within six months of receipt. -/
def ptnReassessmentDeadline (received : Date) : Date := addMonths received 6

/-- Source: DL 127/2013 [decreto] art. 48 n.º 14 (vigor 1900-01-01). The PTN cannot exempt from the other environmental legislation. -/
def ptnCanExemptFromOtherLaw : Bool := false

theorem ptn_thresholds_between (t16 t19 : Int) (h : t19 ≤ t16) :
    ∃ a b, ptnThresholdTimes3 t16 t19 2017 = some a ∧ ptnThresholdTimes3 t16 t19 2018 = some b
      ∧ 3 * t19 ≤ b ∧ b ≤ a ∧ a ≤ 3 * t16 ∧ a - b = b - 3 * t19 ∧ 3 * t16 - a = a - b := by
  refine ⟨2 * t16 + t19, t16 + 2 * t19, rfl, rfl, ?_⟩
  omega

theorem gas_turbine_only_nox : ptnPollutants true = [.nox] := rfl

/-! ## Article 49 -/

/-- Facts for the limited-life derogation. -/
structure LifeLimited where
  declarationDate : Date
  committedHours : Nat
  authenticDocument : Bool
  inPortuguese : Bool
  signedByLegalRep : Bool
  ecForwardedOn : Date
  vleMaintained : Bool
  big500Solid : Bool
  hasArt6Exemption : Bool
  /-- n.º 4: small isolated grid, share of the grid's electricity at 6 Jan 2011 (percent), cannot meet VLE. -/
  smallGridSharePct : Option Nat
  cannotMeetVLE : Bool
  /-- n.º 5 -/
  powerKW : Nat
  startedBefore19861231 : Bool
  domesticSolid : Bool
  ncvKJkg : Nat
  moisturePermille : Nat
  moistureAshPermille : Nat
  caoInAshPermille : Nat

/-- Source: DL 127/2013 [decreto] art. 49 n.º 4 (vigor 1900-01-01). Small isolated grid: at least 35 % of the grid's output at 6 Jan 2011 and unable to meet the VLE. -/
def smallIsolatedGrid (c : LifeLimited) : Bool :=
  (match c.smallGridSharePct with | some s => decide (35 ≤ s) | none => false) && c.cannotMeetVLE

/-- Source: DL 127/2013 [decreto] art. 49 n.º 5 (vigor 1900-01-01). Over 1 500 MW, in operation before 31 Dec 1986, burning domestic solid fuel with NCV < 5 800 kJ/kg, moisture > 45 %, moisture+ash > 60 %, CaO in ash > 10 %. -/
def domesticLigniteCase (c : LifeLimited) : Bool :=
  decide (1500000 < c.powerKW) && c.startedBefore19861231 && c.domesticSolid && decide (c.ncvKJkg < 5800)
  && decide (450 < c.moisturePermille) && decide (600 < c.moistureAshPermille) && decide (100 < c.caoInAshPermille)

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 a), 4, 5 (vigor 1900-01-01). Cap on operating hours: 17 500; 18 000 (small isolated grid, from 2020); 32 000 (n.º 5, which is taken first). -/
def hoursCap (c : LifeLimited) : Nat :=
  if domesticLigniteCase c then 32000 else if smallIsolatedGrid c then 18000 else 17500

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 a), b), c), g), h), i) (vigor 1900-01-01). The exemption conditions: declaration by 1 Jan 2014 within the cap, authentic Portuguese signed document, forwarded by 1 Feb 2014, VLE of 2015 kept, NOx part 1 for the big solid-fuel plants, no art. 6 exemption. -/
def lifeLimitedOk (c : LifeLimited) : Bool :=
  decide (c.declarationDate ≤ (⟨2014, 1, 1⟩ : Date)) && decide (c.committedHours ≤ hoursCap c)
  && c.authenticDocument && c.inPortuguese && c.signedByLegalRep
  && decide (c.ecForwardedOn ≤ (⟨2014, 2, 1⟩ : Date)) && c.vleMaintained
  && c.big500Solid && !c.hasArt6Exemption

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 (vigor 1900-01-01). The exemption applies between 1 Jan 2016 and 31 Dec 2023 (from 1 Jan 2020 for the 18 000 hours of n.º 4). -/
def exemptionActive (c : LifeLimited) (t : Date) : Bool :=
  decide ((if smallIsolatedGrid c then (⟨2020, 1, 1⟩ : Date) else ⟨2016, 1, 1⟩) ≤ t) && decide (t ≤ (⟨2023, 12, 31⟩ : Date))

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 e), f), n.º 4 (vigor 1900-01-01). Annual hours register for year `y` due on 30 April of `y+1` (from the year 2016, or 2020 in the n.º 4 case), none outside the exemption years. -/
def hoursRegisterDue (smallGrid : Bool) (y : Nat) : Option Date :=
  if (if smallGrid then 2020 else 2016) ≤ y ∧ y ≤ 2023 then some ⟨y + 1, 4, 30⟩ else none

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 f) (vigor 1900-01-01). The EC forwards the register to the APA within 20 days of receipt. -/
def registerForwardDeadline (receivedOn : Nat) : Nat := receivedOn + 20

/-- Source: DL 127/2013 [decreto] art. 49 n.º 2, 3, 4 (vigor 1900-01-01). APA's list to the Commission: due 1 Jan 2016, or 1 Jan 2020 in the n.º 4 case. -/
def commissionListDue (smallGrid : Bool) : Date := if smallGrid then ⟨2020, 1, 1⟩ else ⟨2016, 1, 1⟩

theorem hours_caps_ordered : (17500 : Nat) < 18000 ∧ 18000 < 32000 := by decide

theorem register_first_year : hoursRegisterDue false 2015 = none ∧ hoursRegisterDue false 2016 = some ⟨2017, 4, 30⟩
    ∧ hoursRegisterDue true 2019 = none ∧ hoursRegisterDue true 2023 = some ⟨2024, 4, 30⟩ := by decide

/-! ## Article 50 -/

/-- Source: DL 127/2013 [decreto] art. 50 n.º 1, 2 (vigor 1900-01-01). Plants on the isolated-grid list are exempt from the art. 46 n.os 2-3 VLE until 31 Dec 2019, provided the VLE of their licences are kept. -/
def isolatedGridExempt (onList : Bool) (t : Date) : Bool :=
  onList && decide (t ≤ (⟨2019, 12, 31⟩ : Date))

/-- Source: DL 127/2013 [decreto] art. 50 n.º 3 (vigor 1900-01-01). Over 500 MW, solid fuel, first licence after 1 July 1987: NOx VLE of part 1 (same test as art. 48 n.º 7). -/
def isolatedGridNOxPart1 (powerKW : Nat) (solidFuel : Bool) (firstLicence : Date) : Bool :=
  mustMeetNOxPart1 powerKW solidFuel firstLicence

theorem isolated_exemption_ends : isolatedGridExempt true ⟨2019, 12, 31⟩ = true ∧ isolatedGridExempt true ⟨2020, 1, 1⟩ = false := by decide

/-! ## Article 51 -/

/-- Facts of a local-heating plant. -/
structure LocalHeating where
  requestDate : Date
  powerKW : Nat
  firstLicence : Option Date
  completeApplication : Option Date
  operationStart : Date
  /-- last five years: (useful heat supplied to the public network, total useful heat). -/
  fiveYears : List (Nat × Nat)
  vleKeptUntil2022 : Bool

/-- Source: DL 127/2013 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Exemption request by 31 Dec 2022; cumulatively at most 200 MW, old plant, at least 50 % of useful heat to a public heating network over five years, VLE of 2015 kept until 2022. -/
def localHeatingExemptible (c : LocalHeating) : Bool :=
  decide (c.requestDate ≤ (⟨2022, 12, 31⟩ : Date)) && decide (c.powerKW ≤ 200000)
  && pre2002Plant c.firstLicence c.completeApplication c.operationStart
  && decide (c.fiveYears.foldl (fun s p => s + p.2) 0 ≤ 2 * c.fiveYears.foldl (fun s p => s + p.1) 0)
  && c.vleKeptUntil2022

/-- Source: DL 127/2013 [decreto] art. 51 n.º 4 (vigor 1900-01-01). No answer within 30 days of the request is a tacit grant (art. 23 adapted). -/
def localHeatingTacit (submitted : Nat) (decisionOn : Option Nat) : Bool := tacitAfter 30 submitted decisionOn

theorem exactly_half_heat_qualifies :
    localHeatingExemptible ⟨⟨2022, 1, 1⟩, 200000, some ⟨2000, 1, 1⟩, none, ⟨2001, 1, 1⟩, [(50, 100)], true⟩ = true := by decide

theorem more_than_200MW_fails :
    localHeatingExemptible ⟨⟨2022, 1, 1⟩, 200001, some ⟨2000, 1, 1⟩, none, ⟨2001, 1, 1⟩, [(50, 100)], true⟩ = false := by decide

/-! ## Article 52 -/

/-- Source: DL 127/2013 [decreto] art. 52 n.º 1 (vigor 1900-01-01). Applies to plants of at least 300 MW electrical whose initial construction licence (or, lacking it, exploitation licence) was granted after 25 Jun 2009. -/
def co2ReadinessApplies (electricalMW : Nat) (initialLicence : Date) : Bool :=
  decide (300 ≤ electricalMW) && decide ((⟨2009, 6, 25⟩ : Date) < initialLicence)

/-- Source: DL 127/2013 [decreto] art. 52 n.º 1, 3 (vigor 1900-01-01). When it applies, all three conditions (storage sites, transport, retrofit) must be met; if they are, space on site must be assured. -/
def co2ReadinessMet (storageSites transportViable retrofitViable : Bool) : Bool :=
  storageSites && transportViable && retrofitViable

def co2SpaceRequired (applies : Bool) (met : Bool) : Bool := applies && met

/-! ## Article 53 -/

/-- Source: DL 127/2013 [decreto] art. 53 n.º 2 (vigor 1900-01-01). After an abatement breakdown the operator must reduce or stop (or burn low-pollution fuel) if normal operation cannot resume within 24 hours, unless the APA derogated. -/
def mustReduceOrSwitchFuel (canResumeWithin24h apaDerogated24h : Bool) : Bool :=
  !canResumeWithin24h && !apaDerogated24h

/-- Source: DL 127/2013 [decreto] art. 53 n.º 3 (vigor 1900-01-01). Notification to the APA within 48 hours (counted from the breakdown). -/
def notifiedInTime (hoursUntilNotice : Nat) : Bool := decide (hoursUntilNotice ≤ 48)

/-- Source: DL 127/2013 [decreto] art. 53 n.º 4, 5 (vigor 1900-01-01). At most 120 hours without abatement per calendar year, unless the APA derogated. -/
def annualHoursOk (hoursWithoutAbatement : Nat) (apaDerogated120h : Bool) : Bool :=
  apaDerogated120h || decide (hoursWithoutAbatement ≤ 120)

/-- Source: DL 127/2013 [decreto] art. 53 n.º 5 (vigor 1900-01-01). The APA may derogate only for an imperative need to keep energy supplies, or while replacing the plant with one that may raise overall emissions. -/
def apaMayDerogate (imperativeSupply replacementRaisesEmissions : Bool) : Bool :=
  imperativeSupply || replacementRaisesEmissions

theorem annual_cap_without_derogation (h : Nat) : annualHoursOk h false = true ↔ h ≤ 120 := by
  simp [annualHoursOk]

/-! ## Article 56 -/

/-- A fuel burnt in a mixed-firing plant. VLE in mg/Nm3 (for the whole installation's nominal power), heat in kW. -/
structure FuelUse where
  vle : Int
  heatKW : Nat
  determining : Bool

/-- Source: DL 127/2013 [decreto] art. 56 n.º 1 b), c) (vigor 1900-01-01). Numerator of the weighted VLE: sum of each fuel's VLE times its heat. -/
def weightedNum (fs : List FuelUse) : Int := fs.foldl (fun s f => s + f.vle * (f.heatKW : Int)) 0

/-- Source: DL 127/2013 [decreto] art. 56 n.º 1 b) (vigor 1900-01-01). Denominator: total heat of all fuels. -/
def totalHeat (fs : List FuelUse) : Nat := fs.foldl (fun s f => s + f.heatKW) 0

/-- Source: DL 127/2013 [decreto] art. 56 n.º 1 c) (vigor 1900-01-01). The emission concentration respects the added weighted VLE (exact comparison, no rounding). -/
def weightedVLEWithin (fs : List FuelUse) (conc : Int) : Bool :=
  decide (conc * (totalHeat fs : Int) ≤ weightedNum fs)

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 b) ii) (vigor 1900-01-01). Adjusted VLE of the determining fuel: twice its VLE minus the lowest VLE among the fuels used. -/
def adjustedVLE (fs : List FuelUse) (f : FuelUse) : Int :=
  match fs.map (·.vle) with
  | [] => f.vle
  | v :: vs => 2 * f.vle - vs.foldl min v

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 b) iii) (vigor 1900-01-01). Numerator with the determining fuel's VLE replaced by the adjusted one. -/
def refineryNum (fs : List FuelUse) : Int :=
  fs.foldl (fun s f => s + (if f.determining then adjustedVLE fs f else f.vle) * (f.heatKW : Int)) 0

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 a) (vigor 1900-01-01). Share of heat from the determining fuel at least 50 %. -/
def determiningShareAtLeastHalf (fs : List FuelUse) : Bool :=
  decide (totalHeat fs ≤ 2 * (fs.filter (·.determining)).foldl (fun s f => s + f.heatKW) 0)

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 (vigor 1900-01-01). Numerator (over the total heat) of the optional refinery-residue rule: the determining fuel's VLE when it supplies at least half the heat, else the adjusted weighted sum. -/
def refineryRuleNum (fs : List FuelUse) : Int :=
  if determiningShareAtLeastHalf fs then
    (match fs.find? (·.determining) with
     | some f => f.vle * (totalHeat fs : Int)
     | none => 0)
  else refineryNum fs

/-- Source: DL 127/2013 [decreto] art. 56 n.º 3 (vigor 1900-01-01). Optionally, the average of the SO2 VLE of part 7 of annex V (given as a list). -/
def part7Average (vles : List Int) : Option Int :=
  if vles.isEmpty then none else some (vles.foldl (· + ·) 0 / vles.length)

theorem single_fuel (v : Int) (h : Nat) : weightedNum [⟨v, h, true⟩] = v * h ∧ totalHeat [⟨v, h, true⟩] = h := by
  simp [weightedNum, totalHeat]

/-- With the determining fuel at exactly 50 % of the heat and the other fuel having the lowest VLE, the second
branch of n.º 2 b) gives the same limit as n.º 2 a): the rule is continuous at the 50 % threshold. -/
theorem refinery_continuous_at_half (vd vm : Int) (p : Nat) (h : vm ≤ vd) :
    refineryNum [⟨vd, p, true⟩, ⟨vm, p, false⟩] = vd * ((totalHeat [⟨vd, p, true⟩, ⟨vm, p, false⟩] : Nat) : Int) := by
  have hm : min vd vm = vm := Int.min_eq_right h
  simp only [refineryNum, adjustedVLE, totalHeat, List.map, List.foldl, hm]
  simp [Int.sub_mul, Int.mul_add]
  rw [Int.two_mul, Int.add_mul]

/-! ## Article 59 -/

/-- Facts of an incineration plant for art. 59. -/
structure IncinerationPlant where
  authorisedOn : Option Date
  operationStart : Option Date
  completeApplicationOn : Option Date

/-- Source: DL 127/2013 [decreto] art. 59 a) (vigor 1900-01-01). Operating and authorised before 28 Dec 2002. -/
def existingA (p : IncinerationPlant) : Bool :=
  (match p.authorisedOn with | some a => decide (a < (⟨2002, 12, 28⟩ : Date)) | none => false)
  && (match p.operationStart with | some s => decide (s < (⟨2002, 12, 28⟩ : Date)) | none => false)

/-- Source: DL 127/2013 [decreto] art. 59 b) (vigor 1900-01-01). Authorised before 28 Dec 2002 and operating by 28 Dec 2003. -/
def existingB (p : IncinerationPlant) : Bool :=
  (match p.authorisedOn with | some a => decide (a < (⟨2002, 12, 28⟩ : Date)) | none => false)
  && (match p.operationStart with | some s => decide (s ≤ (⟨2003, 12, 28⟩ : Date)) | none => false)

/-- Source: DL 127/2013 [decreto] art. 59 c) (vigor 1900-01-01). Complete application by 28 Dec 2002 and operating by 28 Dec 2004. -/
def existingC (p : IncinerationPlant) : Bool :=
  (match p.completeApplicationOn with | some a => decide (a ≤ (⟨2002, 12, 28⟩ : Date)) | none => false)
  && (match p.operationStart with | some s => decide (s ≤ (⟨2004, 12, 28⟩ : Date)) | none => false)

/-- Source: DL 127/2013 [decreto] art. 59 (vigor 1900-01-01). Existing plant: one of the three situations. -/
def existingPlant (p : IncinerationPlant) : Bool := existingA p || existingB p || existingC p

/-- Situation a) is contained in b): the first limb adds nothing under the reading that "em funcionamento" means
having started before the date. -/
theorem existing_a_implies_b (p : IncinerationPlant) (h : existingA p = true) : existingB p = true := by
  unfold existingA existingB at *
  cases ha : p.authorisedOn <;> cases hs : p.operationStart <;> simp_all
  rename_i a s
  have h1 := h.2
  have : s ≤ (⟨2003, 12, 28⟩ : Date) := by
    have h3 : s < (⟨2002, 12, 28⟩ : Date) := h1
    show s.key ≤ _
    have : s.key < (⟨2002, 12, 28⟩ : Date).key := h3
    simp [Date.key] at this ⊢
    omega
  exact this

/-! ## Articles 60 and 61 -/

/-- Licensing models of art. 60 n.º 2. -/
inductive LicensingModel | autonomous | articulated
  deriving DecidableEq, Repr

/-- CAE codes of the autonomous model: 38211, 38212, 38220, 39000. -/
def autonomousCAE : List Nat := [38211, 38212, 38220, 39000]

/-- Source: DL 127/2013 [decreto] art. 60 n.º 2 (vigor 1900-01-01). Autonomous procedure for the four listed CAE codes of the main activity, articulated for all others. -/
def licensingModel (cae : Nat) : LicensingModel :=
  if autonomousCAE.contains cae then .autonomous else .articulated

/-- Source: DL 127/2013 [decreto] art. 60 n.º 2, 5 (vigor 1900-01-01). Maximum days: 60 (autonomous), 50 (articulated); reduced by a fifth when accredited entities took part in instruction. -/
def incinerationDays (m : LicensingModel) (accreditedEntities : Bool) : Nat :=
  let d := match m with | .autonomous => 60 | .articulated => 50
  if accreditedEntities then d - d / 5 else d

theorem accredited_fifth : incinerationDays .autonomous true = 48 ∧ incinerationDays .articulated true = 40
    ∧ incinerationDays .autonomous false = 60 ∧ incinerationDays .articulated false = 50 := by decide

theorem cae_38211_autonomous : licensingModel 38211 = .autonomous ∧ licensingModel 38221 = .articulated := by decide

/-- Roles of the APA in art. 61 n.º 1. -/
inductive ApaRole | competentEntity | consultedEntity
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 61 n.º 1 (vigor 2025-08-13). APA decides as EC in the autonomous model (approval and LE only after a conforming inspection) and as consulted entity in the articulated one (binding opinions before building and before operation, the latter after a conforming inspection). -/
def apaRole : LicensingModel → ApaRole
  | .autonomous => .competentEntity
  | .articulated => .consultedEntity

/-- Source: DL 127/2013 [decreto] art. 61 n.º 1 a), b) ii) (vigor 2025-08-13). The exploitation step (LE / opinion for operation) requires a conforming inspection. -/
def exploitationStepAllowed (inspectionConforming : Bool) : Bool := inspectionConforming

/-- Source: DL 127/2013 [decreto] art. 61 n.º 3 (vigor 2025-08-13). The final decision, express or tacit, in either model, is valid for seven years (from its date). -/
def finalDecisionExpiry (decisionDate : Date) : Date := addYears decisionDate 7

/-- Source: DL 127/2013 [decreto] art. 62 n.º 3 (vigor 1900-01-01). Licences issued up to the entry into force of the portaria must be reviewed by the APA within two years of that date. -/
def reviewDeadline (portariaInForce : Date) : Date := addYears portariaInForce 2

def licenceNeedsReview (issued portariaInForce : Date) : Bool := decide (issued ≤ portariaInForce)

theorem validity_seven_years : finalDecisionExpiry ⟨2024, 2, 29⟩ = ⟨2031, 2, 28⟩ ∧ finalDecisionExpiry ⟨2024, 5, 10⟩ = ⟨2031, 5, 10⟩ := by decide

/-! ## Article 66 -/

/-- Facts of a proposed alteration of an incineration plant. -/
structure Alteration where
  r1D10Switch : Bool
  newHazardousWasteNotAuthorised : Bool
  newNonHazardousNotAuthorised : Bool
  equipmentChange : Bool
  areaBefore : Nat
  areaAfter : Nat
  wasteBefore : Nat
  wasteAfter : Nat

/-- Source: DL 127/2013 [decreto] art. 66 n.º 2 (vigor 1900-01-01). An alteration: R1/D10 switch; new hazardous waste; new non-hazardous waste needing equipment change; more than 30 % extra area or waste quantity. -/
def isAlteration (a : Alteration) : Bool :=
  a.r1D10Switch || a.newHazardousWasteNotAuthorised || (a.newNonHazardousNotAuthorised && a.equipmentChange)
  || decide (130 * a.areaBefore < 100 * a.areaAfter) || decide (130 * a.wasteBefore < 100 * a.wasteAfter)

/-- Source: DL 127/2013 [decreto] art. 66 n.º 6 (vigor 1900-01-01). Substantial: non-hazardous plant moving to hazardous waste, or a capacity increase at least equal to the annex I threshold. -/
def isSubstantial (nonHazardousPlantToHazardous : Bool) (capacityIncrease annexIThreshold : Nat) : Bool :=
  nonHazardousPlantToHazardous || decide (annexIThreshold ≤ capacityIncrease)

/-- Source: DL 127/2013 [decreto] art. 66 n.º 3, 5 (vigor 1900-01-01). Nat by which the APA decides whether a new licence application is needed: 15 days from receipt, plus days suspended for clarifications. -/
def substantialDecisionDeadline (received : Nat) (suspendedDays : Nat) : Nat := received + 15 + suspendedDays

/-- Source: DL 127/2013 [decreto] art. 66 n.º 4, 5 (vigor 1900-01-01). If the APA did not speak, the amendment is recorded and the EC informed within 30 days of receiving the proposal (plus suspended days). -/
def averbamentoDeadline (received : Nat) (suspendedDays : Nat) : Nat := received + 30 + suspendedDays

/-- Source: DL 127/2013 [decreto] art. 66 n.º 7 (vigor 1900-01-01). A substantial alteration requires a new licensing procedure. -/
def newLicensingRequired (substantial : Bool) : Bool := substantial

theorem thirty_percent_strict :
    isAlteration ⟨false, false, false, false, 100, 130, 100, 100⟩ = false
    ∧ isAlteration ⟨false, false, false, false, 100, 131, 100, 100⟩ = true := by decide

theorem threshold_inclusive : isSubstantial false 10 10 = true ∧ isSubstantial false 9 10 = false := by decide

/-! ## Articles 71 to 73 -/

/-- Source: DL 127/2013 [decreto] art. 71 n.º 2 (vigor 1900-01-01). Summary check and making the file available to the entities within five days of the application. -/
def summaryCheckDeadline (applied : Nat) : Nat := applied + 5

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3 (vigor 1900-01-01). Within 20 days of the application the APA either invites correction or rejects liminarly. -/
def art71n3Deadline (applied : Nat) : Nat := applied + 20

/-- Outcomes of the instruction phase. -/
inductive Instruction
  | regularlyInstructed
  | inviteToImprove
  | liminarRejection
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3, 4 (vigor 1900-01-01). First reaction: conformity gives the automatic notice of regular instruction; non-conformity gives an invitation if it can be cured, else a liminar rejection. -/
def firstReaction (nonConform curable : Bool) : Instruction :=
  if !nonConform then .regularlyInstructed else if curable then .inviteToImprove else .liminarRejection

/-- Source: DL 127/2013 [decreto] art. 71 n.º 5, 6 (vigor 1900-01-01). After an invitation: the operator has 30 days or the application is liminarly rejected; the APA then (10 days) makes the file available if everything was supplied, else rejects liminarly. -/
def afterInvitation (operatorReplyDays : Option Nat) (fullyCured : Bool) : Instruction :=
  match operatorReplyDays with
  | none => .liminarRejection
  | some d => if 30 < d then .liminarRejection else if fullyCured then .regularlyInstructed else .liminarRejection

/-- Source: DL 127/2013 [decreto] art. 71 n.º 6 (vigor 1900-01-01). The APA's 10 days run from the operator's addition. -/
def apaAfterAdditionDeadline (additionOn : Nat) : Nat := additionOn + 10

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3 a), n.º 5 (vigor 1900-01-01). The suspension of the APA/entities' deadline ends at the earlier of receipt of the items and the end of the operator's 30 days. -/
def suspensionEnd (invitedOn : Nat) (receivedOn : Option Nat) : Nat :=
  match receivedOn with
  | some r => min r (invitedOn + 30)
  | none => invitedOn + 30

/-- Source: DL 127/2013 [decreto] art. 72 n.º 1, 2 (vigor 1900-01-01). The APA convenes, within five days of the application, a meeting to be held within 10 days of the application when it deems it convenient and no opinion is waived. -/
def meetingCalled (apaConsidersConvenient opinionsWaived : Bool) : Bool := apaConsidersConvenient && !opinionsWaived

def meetingConvocationDeadline (applied : Nat) : Nat := applied + 5
def meetingLatestDay (applied : Nat) : Nat := applied + 10

/-- Source: DL 127/2013 [decreto] art. 73 n.º 1, 5 (vigor 1900-01-01). Consulted entities answer within 20 days of receiving the file; the period is suspended from the day a completion request reaches the APA until the entity receives the additional items or the rejection. -/
def opinionDeadline (receivedFile requestDay resumeDay : Nat) (requested : Bool) : Nat :=
  receivedFile + 20 + (if requested then resumeDay - requestDay else 0)

/-- Source: DL 127/2013 [decreto] art. 73 n.º 2 (vigor 1900-01-01). No opinion is needed if the application comes with an opinion/authorisation/title and its factual and legal premises are valid and unchanged. -/
def opinionNeeded (hasEquivalentTitle premisesUnchanged : Bool) : Bool := !(hasEquivalentTitle && premisesUnchanged)

/-- Source: DL 127/2013 [decreto] art. 73 n.º 3 (vigor 1900-01-01). An entity may ask once for the operator to be invited to complete the file, if the request reaches the APA by the 10th day of the art. 71 n.º 3 period. -/
def completionRequestAllowed (dayOfPeriod : Nat) (alreadyAsked : Bool) : Bool := !alreadyAsked && decide (dayOfPeriod ≤ 10)

theorem silent_apa_means_regular : firstReaction false true = .regularlyInstructed := by decide

/-- A cured application is regular only if cured within 30 days; day 31 is too late. -/
theorem thirty_day_cliff : afterInvitation (some 30) true = .regularlyInstructed ∧ afterInvitation (some 31) true = .liminarRejection := by decide

/-- The completion request window (day 10) lies inside the entities' 20-day window and the 20-day APA window. -/
theorem request_window_inside (applied : Nat) : applied + 10 ≤ art71n3Deadline applied := by
  unfold art71n3Deadline; omega

/-- The meeting day 10 is before the end of the 20-day period. -/
theorem meeting_before_art71_deadline (applied : Nat) : meetingLatestDay applied < art71n3Deadline applied := by
  unfold meetingLatestDay art71n3Deadline; omega

/-- A suspension never ends later than 30 days after the invitation. -/
theorem suspension_bounded (i : Nat) (r : Option Nat) : suspensionEnd i r ≤ i + 30 := by
  unfold suspensionEnd; cases r <;> simp <;> omega

/-! ## Article 74 -/

/-- Source: DL 127/2013 [decreto] art. 74 n.º 3 (vigor 1900-01-01). The APA communicates the decision approving the execution and operation project within 50 days of the application. -/
def projectDecisionDeadline (applied : Nat) : Nat := applied + 50

/-- Source: DL 127/2013 [decreto] art. 74 n.º 4 (vigor 1900-01-01). Refusal on the grounds of art. 40 n.º 6 except e) (PGEP) and g) (MTD), and when the LA was refused. -/
def licenceRefused (g : LAGrounds) (laRefused : Bool) : Bool :=
  g.diaUnfavourable || g.safetyOrLocation || g.tegeeRefused || g.turhRefused || g.cannotMeetVLE
  || g.missingEssential || g.otherNonCompliance || laRefused

/-- Source: DL 127/2013 [decreto] art. 74 n.º 5 (vigor 1900-01-01). The decision may be given before the final decisions on LA, TURH and TEGEE, which only condition the operating licence; so their absence is not a ground now. -/
def mayDecideBeforeLaTurhTegee : Bool := true

/-- The refusal grounds of art. 74 never look at e) or g). -/
theorem refusal_ignores_e_g (g : LAGrounds) (a b c : Bool) :
    licenceRefused { g with pgepRefused := a, departsFromMTD := b, mtdJustifiedArt30n6 := c } = licenceRefused g := by
  funext l; simp [licenceRefused]

/-- Art. 74 refuses at most what art. 40 rejects, plus the LA refusal. -/
theorem refusal_implies_la_rejected (g : LAGrounds) : licenceRefused g false = true → laRejected g = true := by
  unfold licenceRefused laRejected
  rcases g with ⟨a, b, c, d, e, f, g, h, i, j⟩
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> cases f <;> cases g <;> cases h <;> cases i <;> cases j <;> simp

/-- The 50-day project decision falls inside the 60-day autonomous-model limit of art. 60. -/
theorem art74_within_art60 (applied : Nat) : projectDecisionDeadline applied ≤ applied + incinerationDays .autonomous false := by
  unfold projectDecisionDeadline; simp [incinerationDays]

/-! ## Article 76 -/

/-- Source: DL 127/2013 [decreto] art. 76 n.º 1 (vigor 1900-01-01). The inspection is held within 30 days of the operator's request. -/
def inspectionDeadline (requested : Nat) : Nat := requested + 30

/-- Source: DL 127/2013 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Notice at least 10 days before the inspection. -/
def inspectionNoticeOk (notice inspection : Nat) : Bool := decide (notice + 10 ≤ inspection)

/-- Source: DL 127/2013 [decreto] art. 76 n.º 3 (vigor 1900-01-01). Option b) period of at most one week (both ends counted). -/
def inspectionWindowOk (first last : Nat) : Bool := decide (first ≤ last) && decide (last - first + 1 ≤ 7)

/-- Source: DL 127/2013 [decreto] art. 76 n.º 4 (vigor 1900-01-01). If the 30 days pass without the inspection, for a reason not imputable to the operator, the APA must immediately refund the part of the fee that is its own revenue. -/
def refundDue (requested today : Nat) (held operatorAtFault : Bool) : Bool :=
  decide (inspectionDeadline requested < today) && !held && !operatorAtFault

/-- Source: DL 127/2013 [decreto] art. 76 n.º 7, 8 (vigor 1900-01-01). The report has the four elements a) to d); a refusal proposal based on non-conformity must say why it is relevant enough. -/
def inspectionReportComplete (conformity corrections complaints proposal : Bool)
    (proposesRefusalForNonConformity reasonsGiven : Bool) : Bool :=
  conformity && corrections && complaints && proposal && (!proposesRefusalForNonConformity || reasonsGiven)

/-- Source: DL 127/2013 [decreto] art. 76 n.º 9 (vigor 1900-01-01). The report is made available by the 5th day after the inspection. -/
def reportAvailabilityDeadline (inspection : Nat) : Nat := inspection + 5

/-- The notice must be given by day 20 after the request if the inspection is to be held on the last allowed day. -/
theorem latest_notice (requested notice insp : Nat) (h : inspectionNoticeOk notice insp = true)
    (h2 : insp ≤ inspectionDeadline requested) : notice ≤ requested + 20 := by
  unfold inspectionNoticeOk at h
  unfold inspectionDeadline at h2
  simp at h; omega

theorem refund_after_deadline_only (r t : Nat) (h : refundDue r t false false = true) : r + 30 < t := by
  unfold refundDue inspectionDeadline at h
  simp at h; omega

end Law.Acts.DL_127_2013.P002
