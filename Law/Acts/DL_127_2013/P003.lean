import Law.Common

/-!
# DL 127/2013 (emissões industriais), capítulos IV a IX: licença de exploração, incineração, solventes, taxas, inspeção

## Articles formalized
* arts. 77, 79, 81 (licença de exploração: validity, outcome of the vistoria, refusal grounds, start of operation, transfer
  and cessation with tacit approval), arts. 83-85 (analysis of the request, project decision, final decision after vistoria),
* arts. 86, 90, 91, 95 (incineration/co-incineration: temperatures, burners, burn-out, which VLE set applies, abnormal
  operation limits), art. 89 (reception of hazardous waste),
* arts. 96, 98, 100, 101, 102 (solvent regime: exclusion, existing installation, derogations, reporting dates, substantial
  change, ban on discharges), arts. 106, 107 (fees and their distribution), art. 110 (inspection intervals and deadlines),
* arts. 115, 117 (reporting and transitional dates), art. 116 (PNRE in force until 31 December 2015), art. 119 d) (conditional
  repeal on the date the portaria of art. 107 n.º 1 enters into force).

## Modelling choices and readings
* Day terms are on day numbers (`Date.toDays`): the day of the act is not counted, a term of `n` days from `s` ends on `s + n`
  (inclusive). Terms in months or years use `addMonths`/`addYears`, clamping the day to the end of the month.
* Percentages are milli-percent (`Rate`); temperatures are whole °C; concentrations whole mg/Nm3.
* Facts left to judgment (conformity of the installation, "prazo razoável", "motivo não imputável", technical or economic
  viability) are `Bool` inputs. Fee amounts are fixed by portaria and are parameters.
* Art. 77 n.º 3-6: refusal grounds of n.º 6 override a favourable auto; a favourable auto without ground gives the LE; a
  correctable defect (n.º 4) or correction measures in the auto (n.º 5) give a conditional LE. If the auto is unfavourable,
  not correctable and no n.º 6 ground applies, the text gives no outcome (`LEOutcome.silent`).
  `art85_overlap` shows that art. 85 n.º 8 literally says both "defere" (favourable auto) and "indefere" (n.º 6 cases) for an
  auto that is favourable while the LA was refused; the mandatory refusal of n.º 6 is read as prevailing. Not a finding.
* Tacit approval (arts. 79 n.º 2, 81 n.º 5): a decision made after the term cannot undo the tacit approval already formed.
* Art. 86 n.º 5: "durante aquelas operações e enquanto a câmara de combustão contiver resíduos não queimados" is read as
  start-up, shut-down, or unburned waste in the chamber. Art. 95 n.º 3: the 4 hours are reached at 240 minutes; operations
  must be suspended at that moment, so exceeding is tolerated only while fewer than 240 minutes have elapsed.
* Art. 98 n.º 2: "na condição de ter entrado em funcionamento até 1 de abril de 2002" is read as applying to the licence,
  registration and application limbs (narrow reading); the wide reading applies it only to the application limb
  (`existing_readings_differ`). Art. 98 n.º 3 "nem técnica nem economicamente viável" is one `Bool` input.
* Art. 101 n.º 1 a): "e que tenha um consumo de solventes inferior a 10 toneladas/ano" is read as attached only to the
  "outros números" limb (wide); the alternative attaches it to both (`substantial_readings_differ`).
* Art. 106 n.º 6: "arredondando-se o resultado para a casa decimal superior" is read as rounding up to the next cent.
* Art. 107 n.º 4 a) i) "No mínimo até 60 %" is read as a floor of 60 % for the APA; with the 5 % of the balcão único this
  leaves 35 % for other entities (`sectionIII_others_cap`), so two entities cannot both receive their 20 % cap.
* Art. 110 n.º 5: the statute gives no interval for installations between the highest and lowest risk.
* Art. 117: the carve-outs of n.º 1 and n.º 2 are modelled per part of the decree-law (`Part`).

## Findings
None.

## Left out
Art. 77 n.º 7 (notifications), art. 79 reference to art. 20, art. 81 n.ºs 2-3 (conditions, documents), art. 84 n.º 4, art. 85
n.º 9 and arts. 91 n.ºs 1-2 (content of annex VI, not in the text), art. 95 n.º 2, art. 98 n.º 7, art. 101 n.ºs 4-6, art. 106
n.º 5, art. 107 n.º 3, art. 110 n.ºs 1-4, 7-9, 12, art. 115 n.ºs 1-3, 5-6 and art. 117 n.ºs 3, 9-12.
-/

namespace Law.Acts.DL_127_2013.P003

open Law

/-! ## Helpers -/

/-- `t` plus `k` months, day clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let n := t.m - 1 + k
  let y := t.y + n / 12
  let m := n % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- `t` plus `k` years. -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- Day `t` lies in the term of `n` days that starts after day `s` (last day `s + n`). -/
def inTerm (s t n : Nat) : Bool := decide (s ≤ t ∧ t ≤ s + n)

/-- Fate of a request that must be decided within a term, with tacit approval on silence. -/
inductive Status where
  | pending
  | decided (favourable : Bool)
  | tacit
  deriving DecidableEq, Repr

/-- Status at day `today` of a request made at day `start`, with a term of `days` days plus `suspended` days of suspension,
and an optional decision `(day, favourable)`. A decision after the term finds a tacit approval already formed. -/
def deadlineStatus (start days suspended today : Nat) (decision : Option (Nat × Bool)) : Status :=
  match decision with
  | some (d, ok) => if d ≤ start + days + suspended then .decided ok else .tacit
  | none => if start + days + suspended < today then .tacit else .pending

/-- The request is granted (expressly or tacitly). -/
def Status.granted : Status → Bool
  | .decided ok => ok
  | .tacit => true
  | .pending => false

theorem tacit_on_silence (start days susp today : Nat) (h : start + days + susp < today) :
    deadlineStatus start days susp today none = .tacit := by
  simp [deadlineStatus, h]

theorem late_decision_cannot_refuse (start days susp today d : Nat) (ok : Bool) (h : start + days + susp < d) :
    (deadlineStatus start days susp today (some (d, ok))).granted = true := by
  have : ¬ d ≤ start + days + susp := by omega
  simp [deadlineStatus, this, Status.granted]

/-! ## Art. 77: licença de exploração -/

/-- Outcome of the request for the LE after the vistoria. `silent`: the text gives no outcome. -/
inductive LEOutcome where
  | issued
  | conditional
  | refused
  | silent
  deriving DecidableEq, Repr

/-- What the vistoria and the other procedures show. -/
structure VistoriaResult where
  /-- auto "favorável ao início de exploração" -/
  favourable : Bool
  /-- conditions found differ from the approved project or the final decision (n.º 4) -/
  nonConformity : Bool
  /-- correction possible in reasonable time (n.º 4) -/
  correctable : Bool
  /-- the auto expresses correction measures for non-compliance (n.º 5) -/
  correctionMeasuresInAuto : Bool
  /-- n.º 6 a): non-conformity to which the auto gives enough weight to refuse -/
  relevantNonConformity : Bool
  /-- n.º 6 b) -/
  laRefused : Bool
  /-- n.º 6 c): TEGEE missing or refused -/
  tegeeMissingOrRefused : Bool
  /-- n.º 6 d): TURH title or prior-information decision missing or refused -/
  turhMissingOrRefused : Bool

/-- Source: DL 127/2013 [decreto] art. 77 n.º 6 (vigor 1900-01-01). The request is refused in any of the four listed cases. -/
def refusalGround (v : VistoriaResult) : Bool :=
  v.relevantNonConformity || v.laRefused || v.tegeeMissingOrRefused || v.turhMissingOrRefused

/-- Source: DL 127/2013 [decreto] art. 77 n.º 3, 4, 5 and 6 (vigor 1900-01-01). Outcome: refusal grounds first, then a favourable
auto gives the LE, otherwise a correctable defect or correction measures give a conditional LE. -/
def leOutcome (v : VistoriaResult) : LEOutcome :=
  if refusalGround v then .refused
  else if v.favourable then .issued
  else if (v.nonConformity && v.correctable) || v.correctionMeasuresInAuto then .conditional
  else .silent

/-- Source: DL 127/2013 [decreto] art. 77 n.º 2 (vigor 1900-01-01). The LE may be issued only after the vistoria and with a copy of the
liability insurance policy. -/
def leMayBeIssued (vistoriaDone insuranceCopy : Bool) : Bool := vistoriaDone && insuranceCopy

/-- Source: DL 127/2013 [decreto] art. 77 n.º 3 (vigor 1900-01-01). The APA issues the LE within 10 days of the vistoria. -/
def leIssuedOnTime (vistoriaDay issueDay : Nat) : Bool := inTerm vistoriaDay issueDay 10

/-- Source: DL 127/2013 [decreto] art. 77 n.º 1 (vigor 1900-01-01). The LE is valid for seven years from its issue (ends on the seventh
anniversary, exclusive). -/
def leInForce (issue t : Date) : Bool := decide (issue ≤ t ∧ t < addYears issue 7)

/-- Source: DL 127/2013 [decreto] art. 77 n.º 1, 8 and 9 (vigor 1900-01-01). Operation may start with the LE or tacit approval, and, if an
urban operation subject to prior control was involved, with the utilisation title or its tacit approval. -/
def mayStartOperation (hasLE tacitApproval urbanOperation useTitle useTitleTacit : Bool) : Bool :=
  (hasLE || tacitApproval) && (!urbanOperation || useTitle || useTitleTacit)

/-- Source: DL 127/2013 [decreto] art. 77 n.º 10 (vigor 1900-01-01). The operator informs the APA at least five days before the start. -/
def startNoticeOk (noticeDay startDay : Nat) : Bool := decide (noticeDay + 5 ≤ startDay)

theorem refusal_overrides_favourable (v : VistoriaResult) (h : refusalGround v = true) : leOutcome v = .refused := by
  simp [leOutcome, h]

theorem issued_needs_no_ground (v : VistoriaResult) (h : leOutcome v = .issued) : refusalGround v = false := by
  unfold leOutcome at h
  by_cases g : refusalGround v = true <;> simp_all

/-! ## Art. 79: transfer -/

/-- Source: DL 127/2013 [decreto] art. 79 n.º 2 (vigor 1900-01-01). The APA decides the transfer within 15 days of the request; silence is
tacit approval. -/
def transferStatus (requestDay today : Nat) (decision : Option (Nat × Bool)) : Status :=
  deadlineStatus requestDay 15 0 today decision

/-- Source: DL 127/2013 [decreto] art. 79 n.º 1 (vigor 1900-01-01). The applicant must prove a liability insurance on the same terms as
the transferor. -/
def transferRequestComplete (insuranceProof : Bool) : Bool := insuranceProof

/-! ## Art. 81: cessation of activity -/

/-- Source: DL 127/2013 [decreto] art. 81 n.º 4, 5 and 6 (vigor 1900-01-01). The APA decides within 90 days, suspended while clarifications are
awaited; silence is tacit approval. `suspendedDays` is the length of the suspension. -/
def cessationStatus (requestDay suspendedDays today : Nat) (decision : Option (Nat × Bool)) : Status :=
  deadlineStatus requestDay 90 suspendedDays today decision

/-- Source: DL 127/2013 [decreto] art. 81 n.º 1 (vigor 1900-01-01). The LE lapses only once cessation is approved. -/
def leLapses (s : Status) : Bool := s.granted

theorem suspension_extends_term (start susp today : Nat) (h : today ≤ start + 90 + susp) :
    cessationStatus start susp today none = .pending := by
  simp [cessationStatus, deadlineStatus]; omega

/-! ## Arts. 83-85: licensing procedure -/

/-- Source: DL 127/2013 [decreto] art. 83 n.º 1 (vigor 1900-01-01). Verification, technical analysis and request for opinions within 10 days
of the application. -/
def analysisOnTime (applicationDay actDay : Nat) : Bool := inTerm applicationDay actDay 10

/-- Source: DL 127/2013 [decreto] art. 83 n.º 2 (vigor 1900-01-01). The operator is invited to correct deficiencies once only. -/
def mayInviteToCorrect (nonConformity alreadyInvited : Bool) : Bool := nonConformity && !alreadyInvited

/-- Source: DL 127/2013 [decreto] art. 83 n.º 3 and 4 (vigor 1900-01-01). The request is refused if the 60 days from the notification lapse
without the deficiencies being cured, unless the delay is not imputable to the operator (recognised by the EC). -/
def refusedForNoCure (notifiedDay : Nat) (cureDay : Option Nat) (today : Nat) (notImputable : Bool) : Bool :=
  !notImputable &&
    (match cureDay with
     | some c => decide (notifiedDay + 60 < c)
     | none => decide (notifiedDay + 60 < today))

/-- Decision of the APA after receiving the additional elements. -/
inductive Art83Step where
  | refuse
  | publish
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 83 n.º 5 (vigor 1900-01-01). Within five days of receiving the elements, refuse if the
non-conformity persists, otherwise publish them. -/
def afterAdditionalElements (nonConformityPersists : Bool) : Art83Step :=
  if nonConformityPersists then .refuse else .publish

/-- Source: DL 127/2013 [decreto] art. 83 n.º 5 (vigor 1900-01-01). Five days from receipt of the additional elements. -/
def step83OnTime (receiptDay actDay : Nat) : Bool := inTerm receiptDay actDay 5

/-- Source: DL 127/2013 [decreto] art. 84 n.º 1 (vigor 1900-01-01). The APA tells the EC its project decision within 40 days of the request
for an opinion. -/
def projectDecisionOnTime (opinionRequestDay decisionDay : Nat) : Bool := inTerm opinionRequestDay decisionDay 40

/-- Source: DL 127/2013 [decreto] art. 84 n.º 2 and 3 (vigor 1900-01-01). The application is refused in the cases of art. 74 n.º 4; the
LA, TURH and TEGEE decisions are only conditions of operation and do not hold up the project decision. -/
def projectApprovable (ground74n4 : Bool) : Bool := !ground74n4

/-- Source: DL 127/2013 [decreto] art. 84 n.º 5 (vigor 1900-01-01). The project decision has effect for two years from the decision. -/
def projectDecisionEffective (decision t : Date) : Bool := decide (decision ≤ t ∧ t ≤ addYears decision 2)

/-- Source: DL 127/2013 [decreto] art. 85 n.º 1 (vigor 2023-02-11). Operation only after the APA's final decision. -/
def mayOperateAfterFinalDecision (finalDecisionGiven : Bool) : Bool := finalDecisionGiven

/-- Source: DL 127/2013 [decreto] art. 85 n.º 2 (vigor 2023-02-11). Final decision within 10 days of the vistoria. -/
def finalDecisionOnTime (vistoriaDay decisionDay : Nat) : Bool := inTerm vistoriaDay decisionDay 10

/-- Source: DL 127/2013 [decreto] art. 85 n.º 3 (vigor 2023-02-11). Absent another regime for the vistoria, it is requested at least 30
days before the planned start of operation. -/
def vistoriaRequestOk (otherRegimeProvidesVistoria : Bool) (requestDay plannedStart : Nat) : Bool :=
  otherRegimeProvidesVistoria || decide (requestDay + 30 ≤ plannedStart)

/-- Source: DL 127/2013 [decreto] art. 85 n.º 5 (vigor 2023-02-11). The vistoria takes place within 20 days of the request, with at least
10 days' notice to the applicant. -/
def vistoriaTimingOk (requestDay noticeDay vistoriaDay : Nat) : Bool :=
  inTerm requestDay vistoriaDay 20 && decide (requestDay ≤ noticeDay ∧ noticeDay + 10 ≤ vistoriaDay)

/-- Source: DL 127/2013 [decreto] art. 85 n.º 6 (vigor 2023-02-11). A later vistoria request must prove compliance with conditions imposed. -/
def subsequentRequestComplete (conditionsImposed proofAttached : Bool) : Bool := !conditionsImposed || proofAttached

/-- Source: DL 127/2013 [decreto] art. 85 n.º 7 (vigor 2023-02-11). The auto is signed and states conformity with the project and
compliance with earlier conditions. -/
def autoComplete (signed statesConformity statesPriorConditions : Bool) : Bool :=
  signed && statesConformity && statesPriorConditions

/-- Source: DL 127/2013 [decreto] art. 85 n.º 8 (vigor 2023-02-11). Granted if the auto is favourable; refused in the cases of art. 77 n.º 6. -/
def grants85 (v : VistoriaResult) : Bool := v.favourable
/-- Source: DL 127/2013 [decreto] art. 85 n.º 8 (vigor 2023-02-11). Refused in the cases of art. 77 n.º 6. -/
def refuses85 (v : VistoriaResult) : Bool := refusalGround v

theorem art85_overlap : ∃ v : VistoriaResult, grants85 v = true ∧ refuses85 v = true :=
  ⟨⟨true, false, false, false, false, true, false, false⟩, rfl, rfl⟩

/-- With a request 30 days ahead, a vistoria within 20 days and a decision within 10, the decision comes before the planned start. -/
theorem decision_before_planned_start (req plan vist dec : Nat) (h1 : vistoriaRequestOk false req plan = true)
    (h2 : inTerm req vist 20 = true) (h3 : finalDecisionOnTime vist dec = true) : dec ≤ plan := by
  simp [vistoriaRequestOk, inTerm, finalDecisionOnTime] at *
  omega

theorem notice_within_ten_days_of_request (req notice vist : Nat) (h : vistoriaTimingOk req notice vist = true) :
    notice ≤ req + 10 := by
  simp [vistoriaTimingOk, inTerm] at h
  omega

/-! ## Arts. 86, 89, 90, 91, 95: incineration and co-incineration -/

/-- Source: DL 127/2013 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Hazardous waste with more than 1 % of halogenated organic substances
(milli-percent, expressed as chlorine). -/
def highHalogen (hazardous : Bool) (halogenMilliPct : Nat) : Bool := hazardous && decide (1000 < halogenMilliPct)

/-- Source: DL 127/2013 [decreto] art. 86 n.º 1 and 2 (vigor 1900-01-01). Minimum gas temperature in °C: 850, or 1100 for high-halogen hazardous waste. -/
def requiredTemp (high : Bool) : Nat := if high then 1100 else 850

/-- Source: DL 127/2013 [decreto] art. 86 n.º 2 and 3 (vigor 1900-01-01). The 1100 °C case must last at least two seconds. -/
def meetsTemperature (high : Bool) (tempC seconds : Nat) : Bool :=
  decide (requiredTemp high ≤ tempC) && (!high || decide (2 ≤ seconds))

/-- Source: DL 127/2013 [decreto] art. 86 n.º 4 and 5 (vigor 1900-01-01). In incineration plants the auxiliary burner must start when the
temperature falls below the threshold, and be used during start-up, shut-down and while unburned waste is in the chamber. -/
def burnerMustBeOn (isIncineration high : Bool) (tempC : Nat) (startup shutdown unburnedWaste : Bool) : Bool :=
  isIncineration && (decide (tempC < requiredTemp high) || startup || shutdown || unburnedWaste)

/-- Source: DL 127/2013 [decreto] art. 86 n.º 6 (vigor 1900-01-01). While the burner is required (start-up, shut-down, temperature below
the threshold) in an incineration plant its fuel may not emit more than gasoil would. -/
def burnerFuelOk (isIncineration startupShutdownOrBelow fuelEmitsNoMoreThanGasoil : Bool) : Bool :=
  !(isIncineration && startupShutdownOrBelow) || fuelEmitsNoMoreThanGasoil

theorem high_halogen_is_stricter (h : Bool) : requiredTemp false ≤ requiredTemp h := by
  cases h <;> simp [requiredTemp]

theorem no_burner_when_compliant (isInc high : Bool) (t : Nat) (h : requiredTemp high ≤ t) :
    burnerMustBeOn isInc high t false false false = false := by
  simp [burnerMustBeOn]; omega

/-- Source: DL 127/2013 [decreto] art. 89 n.º 1, 2, 3 and 5 (vigor 1900-01-01). Hazardous waste may be received only after the operator has
the data (n.º 1) and, unless waived by the APA for an integrated plant burning only its own waste, has the required content of
data, checked the documents and taken representative samples (or sampling is inappropriate). -/
def mayReceiveHazardous (dataObtained dataContentComplete docsVerified sampled samplingInappropriate waiverGranted integratedOwnWasteOnly : Bool) : Bool :=
  dataObtained &&
    ((waiverGranted && integratedOwnWasteOnly) ||
      (dataContentComplete && docsVerified && (sampled || samplingInappropriate)))

/-- Source: DL 127/2013 [decreto] art. 89 n.º 4 (vigor 1900-01-01). Samples are kept for at least one month after the operation. -/
def sampleRetentionOk (operation keptUntil : Date) : Bool := decide (addMonths operation 1 ≤ keptUntil)

theorem waiver_needs_integrated_own_waste (a b c d e : Bool) (h : mayReceiveHazardous a b c d e true false = true) :
    (a && b && c && (d || e)) = true := by
  revert h
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> simp [mayReceiveHazardous]

/-- Source: DL 127/2013 [decreto] art. 90 n.º 1 (vigor 1900-01-01). Burn-out of slag and bottom ash: TOC below 3 % or loss on ignition
below 5 % of dry weight (milli-percent). -/
def burnoutOk (tocMilliPct lossOnIgnitionMilliPct : Nat) : Bool :=
  decide (tocMilliPct < 3000) || decide (lossOnIgnitionMilliPct < 5000)

/-- Source: DL 127/2013 [decreto] art. 90 n.º 3 (vigor 1900-01-01). Infectious hospital waste goes straight into the furnace, not mixed
and without direct handling. -/
def hospitalWasteHandlingOk (mixedWithOtherWaste directlyHandled : Bool) : Bool := !mixedWithOtherWaste && !directlyHandled

/-- Annex VI set of emission limit values. -/
inductive VleSet where
  | part2
  | part3
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 91 n.º 1, 2, 3 and 4 (vigor 2025-08-13). Incineration: part 2. Co-incineration: part 2 for untreated
mixed municipal waste or when more than 40 % of the heat comes from hazardous waste (milli-percent), otherwise part 3. -/
def applicableVleSet (isCoincineration untreatedMixedMunicipal : Bool) (hazardousHeatMilliPct : Nat) : VleSet :=
  if !isCoincineration then .part2
  else if untreatedMixedMunicipal || decide (40000 < hazardousHeatMilliPct) then .part2
  else .part3

theorem forty_percent_is_part3 : applicableVleSet true false 40000 = .part3 := by decide

theorem over_forty_is_part2 (x : Nat) (h : 40000 < x) : applicableVleSet true false x = .part2 := by
  simp [applicableVleSet, h]

/-- Where the wastewater VLE of part 5 apply. -/
inductive CheckPoint where
  | dischargeFromInstallation
  | exitOfTreatmentPlant
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 91 n.º 6 and 7 (vigor 2025-08-13). At the discharge from the installation, or at the exit of a separate plant
treating only that wastewater. -/
def wastewaterCheckPoint (treatedInSeparateDedicatedPlant : Bool) : CheckPoint :=
  if treatedInSeparateDedicatedPlant then .exitOfTreatmentPlant else .dischargeFromInstallation

/-- Source: DL 127/2013 [decreto] art. 91 n.º 5 and 9 (vigor 2025-08-13). Concentration may not exceed the VLE, and dilution to comply is banned. -/
def wastewaterCompliant (concentration vle : Nat) (dilutedToComply : Bool) : Bool :=
  decide (concentration ≤ vle) && !dilutedToComply

/-- Source: DL 127/2013 [decreto] art. 95 n.º 1, 3 and 4 (vigor 1900-01-01). Longest uninterrupted exceedance in minutes: what the LE fixes,
but never beyond four hours. -/
def maxExceedanceMinutes (fixedByApaMinutes : Nat) : Nat := min fixedByApaMinutes 240

/-- Source: DL 127/2013 [decreto] art. 95 n.º 3 (vigor 1900-01-01). After four hours the incineration operations in course are suspended at once. -/
def mustSuspend (elapsedMinutes : Nat) : Bool := decide (240 ≤ elapsedMinutes)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 3 (vigor 1900-01-01). Exceeding the VLE may continue only while the term has not run out. -/
def exceedanceMayContinue (fixedByApaMinutes elapsedMinutes : Nat) : Bool :=
  decide (elapsedMinutes < maxExceedanceMinutes fixedByApaMinutes)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 4 and 5 (vigor 1900-01-01). Accumulated yearly time in abnormal operation per gas-treatment
system must be under sixty hours. -/
def annualAbnormalOk (accumulatedMinutesPerSystem : Nat) : Bool := decide (accumulatedMinutesPerSystem < 3600)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 6 (vigor 1900-01-01). In co-incineration the checks presuppose no hourly mean above twice the VLE. -/
def coincinerationHourlyOk (hourlyMean vle : Nat) : Bool := decide (hourlyMean ≤ 2 * vle)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 7 (vigor 1900-01-01). Particulates from an incineration plant never exceed 150 mg/Nm3 as half-hour means. -/
def particulatesOk (halfHourMeanMgNm3 : Nat) : Bool := decide (halfHourMeanMgNm3 ≤ 150)

/-- Source: DL 127/2013 [decreto] art. 95 n.º 8 (vigor 1900-01-01). The CO and TOC VLE are never exceeded, even in abnormal operation. -/
def coAndTocOk (co coVle toc tocVle : Nat) : Bool := decide (co ≤ coVle) && decide (toc ≤ tocVle)

theorem exceedance_below_four_hours (a e : Nat) (h : exceedanceMayContinue a e = true) : e < 240 := by
  simp [exceedanceMayContinue, maxExceedanceMinutes] at h
  omega

theorem exceedance_and_suspension_exclusive (a e : Nat) :
    ¬ (exceedanceMayContinue a e = true ∧ mustSuspend e = true) := by
  simp [exceedanceMayContinue, maxExceedanceMinutes, mustSuspend]
  omega

/-! ## Arts. 96, 98, 100, 101, 102: solvents -/

/-- Number of trailing years (most recent last) with consumption below the threshold. -/
def trailingYearsBelow (consumption : List Nat) (threshold : Nat) : Nat :=
  ((consumption.reverse).takeWhile (fun c => decide (c < threshold))).length

/-- Source: DL 127/2013 [decreto] art. 96 n.º 2 and 3 (vigor 1900-01-01). An operator may ask for exclusion after three consecutive years below
the part 2 threshold, or after one year when the fall is due to a change of the production process. -/
def mayRequestExclusion (consumption : List Nat) (threshold : Nat) (dueToProcessChange : Bool) : Bool :=
  decide ((if dueToProcessChange then 1 else 3) ≤ trailingYearsBelow consumption threshold)

/-- Source: DL 127/2013 [decreto] art. 96 n.º 5 (vigor 1900-01-01). Above the threshold the operator must notify again. -/
def mustRenotify (consumption threshold : Nat) : Bool := decide (threshold < consumption)

theorem three_years_suffice_for_process_change (c : List Nat) (t : Nat) (h : mayRequestExclusion c t false = true) :
    mayRequestExclusion c t true = true := by
  simp [mayRequestExclusion] at *
  omega

/-- Facts about the installation relevant to being "existente". -/
structure ExistingFacts where
  operatingOn19990329 : Bool
  licenceOrRegistration : Option Date
  completeApplication : Option Date
  startOfOperation : Option Date

/-- Source: DL 127/2013 [decreto] art. 98 n.º 2 (vigor 2025-08-13). Existing installation (narrow reading): operating on 29 March 1999, or licensed
or registered before 1 April 2001, or with a complete application before April 2001, the last two on condition of operating by 1 April 2002. -/
def isExisting (f : ExistingFacts) : Bool :=
  let cut : Date := ⟨2001, 4, 1⟩
  let by2002 := match f.startOfOperation with | some d => decide (d ≤ (⟨2002, 4, 1⟩ : Date)) | none => false
  f.operatingOn19990329 ||
    ((match f.licenceOrRegistration with | some d => decide (d < cut) | none => false) && by2002) ||
    ((match f.completeApplication with | some d => decide (d < cut) | none => false) && by2002)

/-- Source: DL 127/2013 [decreto] art. 98 n.º 2 (vigor 2025-08-13). Wide reading: the 2002 condition applies only to the application limb. -/
def isExistingWide (f : ExistingFacts) : Bool :=
  let cut : Date := ⟨2001, 4, 1⟩
  let by2002 := match f.startOfOperation with | some d => decide (d ≤ (⟨2002, 4, 1⟩ : Date)) | none => false
  f.operatingOn19990329 ||
    (match f.licenceOrRegistration with | some d => decide (d < cut) | none => false) ||
    ((match f.completeApplication with | some d => decide (d < cut) | none => false) && by2002)

theorem existing_readings_differ :
    ∃ f : ExistingFacts, isExisting f = false ∧ isExistingWide f = true :=
  ⟨⟨false, some ⟨2000, 1, 1⟩, none, none⟩, by decide, by decide⟩

theorem narrow_implies_wide (f : ExistingFacts) (h : isExisting f = true) : isExistingWide f = true := by
  unfold isExisting at h
  unfold isExistingWide
  simp only [Bool.or_eq_true, Bool.and_eq_true] at h ⊢
  rcases h with (h | h) | h
  · exact Or.inl (Or.inl h)
  · exact Or.inl (Or.inr h.1)
  · exact Or.inr h

/-- Source: DL 127/2013 [decreto] art. 98 n.º 1 (vigor 2025-08-13). Compliance by the VLE route (a) or by the reduction plan (b). -/
def chapterCompliant (vleRoute reductionPlan : Bool) : Bool := vleRoute || reductionPlan

/-- Source: DL 127/2013 [decreto] art. 98 n.º 3 (vigor 2025-08-13). Diffuse-emission limits may be exceeded if compliance was shown not to be technically
and economically viable, no significant risk is foreseen and the MTD are used. -/
def diffuseDerogationAllowed (shownNotViable noSignificantRisk mtdUsed : Bool) : Bool := shownNotViable && noSignificantRisk && mtdUsed

/-- Source: DL 127/2013 [decreto] art. 98 n.º 4 (vigor 2025-08-13). Coating activities of item 8 that cannot be confined: derogation if shown not
viable and the MTD are used. -/
def coatingDerogationAllowed (item8Coating cannotBeConfined shownNotViable mtdUsed : Bool) : Bool :=
  item8Coating && cannotBeConfined && shownNotViable && mtdUsed

/-- Source: DL 127/2013 [decreto] art. 98 n.º 5 (vigor 2025-08-13). VOC with H340, H350, H350i, H360D or H360F, or halogenated VOC with H341 or H351, must
be confined as far as viable and respect the part 4 VLE. -/
def requiresConfinement (halogenated : Bool) (hazardStatements : List String) : Bool :=
  hazardStatements.any (fun h => h == "H340" || h == "H350" || h == "H350i" || h == "H360D" || h == "H360F")
    || (halogenated && hazardStatements.any (fun h => h == "H341" || h == "H351"))

/-- Source: DL 127/2013 [decreto] art. 98 n.º 6 (vigor 2025-08-13). Two or more activities above the thresholds: the n.º 5 substances meet their
requirements for each activity, the rest meet n.º 1 for each activity or have total emissions no higher than that would give. -/
def multiActivityCompliant (n5SubstancesOk othersEachMeetN1 totalNotAbove : Bool) : Bool :=
  n5SubstancesOk && (othersEachMeetN1 || totalNotAbove)

theorem confinement_for_h350 : requiresConfinement false ["H350"] = true := by decide
theorem no_confinement_for_h341_unhalogenated : requiresConfinement false ["H341"] = false := by decide

/-- Source: DL 127/2013 [decreto] art. 100 n.º 2 (vigor 1900-01-01). Data for year `y` are due by 30 April of year `y + 1`. -/
def annualDataDue (dataYear : Nat) : Date := ⟨dataYear + 1, 4, 30⟩

/-- Source: DL 127/2013 [decreto] art. 100 n.º 2 (vigor 1900-01-01). The submission is on time. -/
def annualDataOnTime (dataYear : Nat) (submitted : Date) : Bool := decide (submitted ≤ annualDataDue dataYear)

/-- Source: DL 127/2013 [decreto] art. 100 n.º 4 (vigor 1900-01-01). Monitoring reports: quarterly for continuous monitoring; within 60 days of the
spot measurement for spot monitoring. -/
def nextContinuousReportDue (last : Date) : Date := addMonths last 3

/-- Source: DL 127/2013 [decreto] art. 100 n.º 4 (vigor 1900-01-01). Spot monitoring report within 60 consecutive days of the measurement. -/
def spotReportOnTime (measurementDay reportDay : Nat) : Bool := inTerm measurementDay reportDay 60

/-- Source: DL 127/2013 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Percentage above which an increase in VOC emissions is a substantial
change: 25 for the lower-threshold activities of the listed items or, wide reading, other items under 10 t/year; 10 otherwise. -/
def substantialThreshold (lowerThresholdListedItems otherItems : Bool) (solventTonsPerYear : Nat) : Nat :=
  if lowerThresholdListedItems || (otherItems && decide (solventTonsPerYear < 10)) then 25 else 10

/-- Source: DL 127/2013 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Narrow reading: the 10-tonne condition also governs the lower-threshold limb. -/
def substantialThresholdNarrow (lowerThresholdListedItems otherItems : Bool) (solventTonsPerYear : Nat) : Nat :=
  if (lowerThresholdListedItems || otherItems) && decide (solventTonsPerYear < 10) then 25 else 10

/-- Source: DL 127/2013 [decreto] art. 101 n.º 1 (vigor 1900-01-01). The change is substantial if emissions rise by more than `pct` percent. -/
def isSubstantialChange (pct oldEmissions newEmissions : Nat) : Bool := decide (oldEmissions * (100 + pct) < newEmissions * 100)

theorem substantial_readings_differ :
    substantialThreshold true false 50 ≠ substantialThresholdNarrow true false 50 := by decide

theorem ten_percent_is_not_substantial_above_cap : isSubstantialChange 10 100 110 = false := by decide

/-- Classification of the altered part. -/
inductive PartClass where
  | newInstallation
  | existingInstallation
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 101 n.º 2 and 3 (vigor 1900-01-01). The altered part is new if the whole installation's VOC emissions exceed
what they would be were the part treated as new, otherwise existing. -/
def alteredPartClass (totalEmissions emissionsIfPartNew : Nat) : PartClass :=
  if emissionsIfPartNew < totalEmissions then .newInstallation else .existingInstallation

/-- Source: DL 127/2013 [decreto] art. 102 (vigor 1900-01-01). Description of a residue for the discharge ban. -/
structure DischargeResidue where
  solid : Bool
  sulfateMotherLiquor : Bool
  sulfateAssociatedAcidResidue : Bool
  chlorideProcessResidue : Bool
  chlorideDilutedFromAbove : Bool
  heavyMetals : Bool
  freeAcidMilliPct : Nat
  treatmentResidueOfBorC : Bool
  neutralisedFilteredOrDecanted : Bool
  metalsOnlyTraces : Bool
  phTenths : Nat

/-- Source: DL 127/2013 [decreto] art. 102 (vigor 1900-01-01). Discharge to any water body, sea or ocean is banned for solids, sulfate-process mother
liquors and their acid residues, chloride-process residues, and the treatment residues of those, except neutralised residues with only
traces of metals and pH above 5.5 before dilution. -/
def dischargeBanned (r : DischargeResidue) : Bool :=
  r.solid ||
  r.sulfateMotherLiquor ||
  (r.sulfateAssociatedAcidResidue && decide (500 < r.freeAcidMilliPct) && r.heavyMetals) ||
  (r.chlorideProcessResidue && r.heavyMetals && (decide (500 < r.freeAcidMilliPct) || r.chlorideDilutedFromAbove)) ||
  (r.treatmentResidueOfBorC && r.heavyMetals &&
    !(r.neutralisedFilteredOrDecanted && r.metalsOnlyTraces && decide (55 < r.phTenths)))

theorem solids_always_banned (r : DischargeResidue) (h : r.solid = true) : dischargeBanned r = true := by
  simp [dischargeBanned, h]

/-! ## Arts. 106, 107: fees -/

/-- Source: DL 127/2013 [decreto] art. 106 n.º 1 and 2 (vigor 1900-01-01). The single fee of the licensing regime applies if there is one; otherwise
the fee fixed by portaria (cents). -/
def feeApplicable (singleFee : Option Cents) (portariaFee : Cents) : Cents :=
  match singleFee with
  | some f => f
  | none => portariaFee

/-- Source: DL 127/2013 [decreto] art. 106 n.º 2 (vigor 1900-01-01). Receipts split 30 % EC and 70 % APA (in units of 10⁻⁵ cent). -/
def ecShare (fee : Cents) : Int := scaled fee 30000
/-- Source: DL 127/2013 [decreto] art. 106 n.º 2 (vigor 1900-01-01). The APA's 70 %. -/
def apaShare (fee : Cents) : Int := scaled fee 70000

/-- Source: DL 127/2013 [decreto] art. 106 n.º 3 (vigor 1900-01-01). Self-assessed payment before the act that starts the procedure. -/
def paidInTime (paymentDay startDay : Nat) : Bool := decide (paymentDay ≤ startDay)

/-- Source: DL 127/2013 [decreto] art. 106 n.º 4 (vigor 1900-01-01). On liminar refusal 70 % of the fee paid is refunded (units of 10⁻⁵ cent). -/
def refundOnLiminarRefusal (feePaid : Cents) : Int := scaled feePaid 70000

/-- Source: DL 127/2013 [decreto] art. 106 n.º 6 and art. 107 n.º 5 (vigor 1900-01-01). Annual update by the consumer price index (milli-percent), rounded up
to the next cent. -/
def updatedFee (fee : Cents) (cpiMilliPct : Int) : Cents :=
  let num := fee * (100000 + cpiMilliPct)
  (num + 99999) / 100000

theorem split_sums_to_fee (fee : Cents) : ecShare fee + apaShare fee = fee * 100000 := by
  simp [ecShare, apaShare, scaled]; rw [← Int.mul_add]; rfl

theorem refund_less_than_fee (fee : Cents) (h : 0 < fee) : refundOnLiminarRefusal fee < fee * 100000 := by
  unfold refundOnLiminarRefusal scaled
  exact Int.mul_lt_mul_of_pos_left (by decide) h

theorem update_never_below_fee (fee : Cents) (cpi : Int) (h0 : 0 ≤ fee) (h : 0 ≤ cpi) : fee ≤ updatedFee fee cpi := by
  show fee ≤ (fee * (100000 + cpi) + 99999) / 100000
  have h1 : fee * 100000 ≤ fee * (100000 + cpi) := Int.mul_le_mul_of_nonneg_left (by omega) h0
  generalize fee * (100000 + cpi) = num at h1 ⊢
  have key : ∀ f n : Int, f * 100000 ≤ n → f ≤ (n + 99999) / 100000 := by intro f n hh; omega
  exact key fee num h1

/-- Shares of the proceeds, milli-percent: (APA, EC, balcão único, other entities in total). -/
structure Shares where
  apa : Int
  ec : Int
  balcao : Int
  others : Int

/-- Source: DL 127/2013 [decreto] art. 107 n.º 4 b) (vigor 1900-01-01). Section IV: 50 % APA, 30 % EC, 5 % balcão único, 15 % among other entities, or to the EC
if none intervened. -/
def sectionIVShares (otherEntities : Nat) : Shares :=
  if otherEntities = 0 then ⟨50000, 45000, 5000, 0⟩ else ⟨50000, 30000, 5000, 15000⟩

/-- Source: DL 127/2013 [decreto] art. 107 n.º 4 a) (vigor 1900-01-01). Section III: APA at least 60 %, 5 % to the balcão único, up to 20 % to each other entity that
spoke in the procedure; with none, everything else reverts to the APA. `others` are the shares of the entities. -/
def sectionIIIValid (apa balcao : Int) (others : List Int) : Bool :=
  decide (balcao = 5000) && decide (60000 ≤ apa) && others.all (fun o => decide (0 ≤ o ∧ o ≤ 20000)) &&
    decide (apa + balcao + others.sum = 100000) && (!others.isEmpty || decide (apa = 95000))

theorem sectionIV_sums (n : Nat) :
    (sectionIVShares n).apa + (sectionIVShares n).ec + (sectionIVShares n).balcao + (sectionIVShares n).others = 100000 := by
  unfold sectionIVShares; split <;> simp

theorem sectionIII_others_cap (apa balcao : Int) (others : List Int) (h : sectionIIIValid apa balcao others = true) :
    others.sum ≤ 35000 := by
  simp [sectionIIIValid] at h
  omega

theorem sectionIII_two_entities_not_both_capped :
    sectionIIIValid 55000 5000 [20000, 20000] = false := by decide

/-! ## Art. 110: inspection -/

/-- Risk level of an installation. -/
inductive RiskLevel where
  | highest
  | intermediate
  | lowest
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 110 n.º 5 (vigor 2025-08-13). Maximum months between on-site visits: one year (highest risk), three years (lowest risk);
none stated in between. -/
def maxVisitIntervalMonths : RiskLevel → Option Nat
  | .highest => some 12
  | .intermediate => none
  | .lowest => some 36

/-- Source: DL 127/2013 [decreto] art. 110 n.º 5 (vigor 2025-08-13). The next visit respects the maximum interval for the risk level. -/
def nextVisitOk (risk : RiskLevel) (last next : Date) : Bool :=
  match maxVisitIntervalMonths risk with
  | some m => decide (next ≤ addMonths last m)
  | none => true

/-- Source: DL 127/2013 [decreto] art. 110 n.º 6 (vigor 2025-08-13). After a serious non-compliance a follow-up visit is made within six months. -/
def followUpOnTime (inspection followUp : Date) : Bool := decide (inspection ≤ followUp ∧ followUp ≤ addMonths inspection 6)

/-- Source: DL 127/2013 [decreto] art. 110 n.º 10 and 11 (vigor 2025-08-13). The report goes to the operator within two months and to the public within
four months of the inspection. -/
def reportOnTime (inspection operatorDate publicDate : Date) : Bool :=
  decide (operatorDate ≤ addMonths inspection 2) && decide (publicDate ≤ addMonths inspection 4)

theorem highest_risk_shorter_than_lowest :
    ∃ a b, maxVisitIntervalMonths .highest = some a ∧ maxVisitIntervalMonths .lowest = some b ∧ a < b :=
  ⟨12, 36, rfl, rfl, by decide⟩

/-! ## Arts. 115 and 117: reporting and transitional dates -/

/-- Source: DL 127/2013 [decreto] art. 115 n.º 4 and 8 (vigor 1900-01-01). The annual inventory and report to the Commission start on 1 January 2016. -/
def inventoryDutyApplies (year : Nat) : Bool := decide (2016 ≤ year)

/-- Source: DL 127/2013 [decreto] art. 115 n.º 7 (vigor 1900-01-01). The summary of the three-year inventories is sent within 12 months of the end of the period. -/
def summaryDue (periodEnd : Date) : Date := addMonths periodEnd 12

/-- Source: DL 127/2013 [decreto] art. 115 n.º 8 (vigor 1900-01-01). Plants not operating more than 1 500 hours a year as a five-year moving average. -/
def limitedHoursPlant (hoursLastFiveYears : List Nat) : Bool :=
  decide (hoursLastFiveYears.length = 5) && decide (hoursLastFiveYears.sum ≤ 7500)

/-- Parts of the decree-law relevant to the carve-outs of art. 117. -/
inductive Part where
  | chapterIII
  | chapterIV
  | annexV
  | annexVI
  | other
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 117 n.º 1 (vigor 1900-01-01). Parts covered by the 7 January 2014 date: all except chapter III and annex V. -/
def coveredByN1 (p : Part) : Bool := !(p == .chapterIII || p == .annexV)

/-- Source: DL 127/2013 [decreto] art. 117 n.º 2 (vigor 1900-01-01). Parts covered by the 7 July 2015 date: all except chapters III and IV and annexes V and VI. -/
def coveredByN2 (p : Part) : Bool := !(p == .chapterIII || p == .chapterIV || p == .annexV || p == .annexVI)

/-- Source: DL 127/2013 [decreto] art. 117 n.º 1 (vigor 1900-01-01). Installations of the old annex I in operation and licensed before 7 January 2013, or with a complete
application before it that start operating by 7 January 2014. -/
def n1Installation (inOldAnnex operatingBefore licensedBefore completeApplicationBefore : Bool) (start : Option Date) : Bool :=
  inOldAnnex &&
    ((operatingBefore && licensedBefore) ||
      (completeApplicationBefore && (match start with | some d => decide (d ≤ (⟨2014, 1, 7⟩ : Date)) | none => false)))

/-- Source: DL 127/2013 [decreto] art. 117 n.º 1 and 2 (vigor 1900-01-01). Date from which the part applies to such an installation: 7 January 2014 (n.º 1),
7 July 2015 (n.º 2, installations outside the old annex I operating before 7 January 2013). -/
def applicationDate (p : Part) (n1 : Bool) (outsideOldAnnexOperatingBefore : Bool) : Option Date :=
  if n1 && coveredByN1 p then some ⟨2014, 1, 7⟩
  else if outsideOldAnnexOperatingBefore && coveredByN2 p then some ⟨2015, 7, 7⟩
  else none

/-- Source: DL 127/2013 [decreto] art. 117 n.º 4 and 5 (vigor 1900-01-01). Combustion plants of art. 46 n.º 2 and 3 are covered from 1 January 2016, those of n.º 4
from 7 January 2013. -/
def combustionApplicationDate (art46Para : Nat) : Option Date :=
  if art46Para = 2 || art46Para = 3 then some ⟨2016, 1, 1⟩ else if art46Para = 4 then some ⟨2013, 1, 7⟩ else none

/-- Regime for the confinement of hazardous VOC. -/
inductive ConfinementRegime where
  | transitional
  | art98n5
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 117 n.º 6, 7 and 8 (vigor 1900-01-01). Until 1 June 2015 the transitional wording governs; from then art. 98 n.º 5. -/
def confinementRegime (d : Date) : ConfinementRegime :=
  if d < (⟨2015, 6, 1⟩ : Date) then .transitional else .art98n5

/-- Source: DL 127/2013 [decreto] art. 117 n.º 8 (vigor 1900-01-01). Until 1 June 2015, halogenated VOC with H341, H351, R40 or R68 whose summed mass flow is at least 100 g/h
must respect a VLE of 20 mg/Nm3 on the sum. -/
def transitionalHalogenatedVle (d : Date) (flagged : Bool) (massFlowGramsPerHour : Nat) : Option Nat :=
  if d < (⟨2015, 6, 1⟩ : Date) && flagged && decide (100 ≤ massFlowGramsPerHour) then some 20 else none

/-- Source: DL 127/2013 [decreto] art. 117 n.º 13 (vigor 1900-01-01). Operators register by 31 December 2013. -/
def registeredInTime (d : Date) : Bool := decide (d ≤ (⟨2013, 12, 31⟩ : Date))

theorem chapterIV_deferred_only_by_n1 : coveredByN1 .chapterIV = true ∧ coveredByN2 .chapterIV = false := by decide

theorem transitional_ends_before_june_2015 : confinementRegime ⟨2015, 5, 31⟩ = .transitional ∧ confinementRegime ⟨2015, 6, 1⟩ = .art98n5 := by
  decide

/-! ## Arts. 116 and 119 -/

/-- Source: DL 127/2013 [decreto] art. 116 (vigor 1900-01-01). The national plan for reducing emissions of large combustion plants
(DL 178/2003) stays in force until 31 December 2015, inclusive. -/
def pnreInForce (t : Date) : Bool := decide (t ≤ (⟨2015, 12, 31⟩ : Date))

/-- Source: DL 127/2013 [decreto] art. 119 d) (vigor 1900-01-01). Art. 32 m) and art. 56 of DL 178/2006 are repealed on the date the portaria of
art. 107 n.º 1 enters into force (`none`: not yet in force). The other items of art. 119 repeal whole acts without a condition. -/
def art119dRepealed (portariaEntryIntoForce : Option Date) (t : Date) : Bool :=
  match portariaEntryIntoForce with
  | some d => decide (d ≤ t)
  | none => false

theorem art119d_not_before_portaria (d t : Date) (h : t < d) : art119dRepealed (some d) t = false := by
  simp only [art119dRepealed]
  have : ¬ d ≤ t := Nat.not_le.mpr h
  simp [this]

end Law.Acts.DL_127_2013.P003
