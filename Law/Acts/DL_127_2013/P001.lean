import Law.Common

/-!
# DL 127/2013 (emissões industriais): definitions, competences, registry, licence life-cycle (arts. 3, 4, 12, 18, 19, 19-A, 22, 28, 29, 30, 35, 37)

## Articles formalized (DL 127/2013 [decreto])
* art. 3: the definitions that carry a test or a formula: l) combustível determinante, n) COV, q) consumo, t)/v) emissões
  totais, z) horas de funcionamento, g) iii) capacidade nominal, qq) pequena rede isolada, iii) taxa de dessulfurização,
  nnn) VLE (compliance). The other alíneas only name things or point to other acts (not formalized).
* art. 4: n.º 2 c) (CCDR report to the APA by 30 June).
* art. 12: n.º 1 and 2 (who must register, when, five days to update).
* art. 18: n.º 1 g) and h) (2 t/h split) and n.º 2 (what applies to chapter V installations).
* art. 19: n.º 1 (what is an alteration), n.º 3 to 6 (APA deadlines, suspension, standardized LA), n.º 7 (duty to ask for
  an update), n.º 8, n.º 9, n.º 11.
* art. 19-A: n.º 1, 2, 6, 7 (seven-year review, request six months before the end, suspension, lapse).
* art. 22: n.º 1 to 4 (lapse of LA and LE).
* art. 28: n.º 3 (20 days, silence is a favourable opinion).
* art. 29: n.º 2, 3, 4, 6, 8, 9, 10 (exclusion from the RPCIP).
* art. 30: n.º 4 to 6, 8, 11, 12 (VLE, derogation, monitoring).
* art. 35: n.º 1 (content of the request), n.º 4 (three days), n.º 6.
* art. 37: n.º 1 to 5 (the APA's first look at the request, 45 days, liminar rejection).

## Modelling choices and readings
* Deadlines in days are `Nat` counts of elapsed days; the statute does not say whether they are calendar or business days
  (the CPA counts business days in administrative procedure), so the counting rule is left to whoever computes `elapsed`.
  Suspension (art. 19 n.º 5, art. 29 n.º 4, art. 37 n.º 3) is a number of suspended days that is subtracted.
* Deadlines in months and years use `addMonths` (calendar months, the day is cut back to the last day of a shorter month).
* Judgments left to the authority or the operator ("possa ter consequências no ambiente", "motivo atendível", "custos
  desproporcionadamente elevados", "poluição significativa") are `Bool` inputs.
* Art. 3 qq): the "5 %" of interconnection is read on the same year (1996) as the 3 000 GWh; a network with zero consumption
  is not a small isolated network (the ratio is undefined).
* Art. 3 l): ties are broken by thermal power, as the text says; if two fuels tie on both, the statute names no winner
  (`IsDeterminingFuel` then holds for both, but they have the same VLE and power: `Art3.determining_unique_values`).
* Art. 30 n.º 12: "periodicidade mínima ... é de 5 e 10 anos" is read as: the interval between two monitorings is at most 5
  years (groundwater) or 10 years (soil), unless it is based on a systematic risk analysis (then n.º 10 applies).
* Art. 30 n.º 11: "no máximo, de 10 % do VLE" is the detection limit; "sempre que possível" is an input.
* Art. 37 n.º 1 c) i) and ii): the text reads "sem DIA válida ou não se encontrando a decorrer ..." and "sem decisão ..., sem se
  encontrar a decorrer ... ou sem que tenha decorrido o prazo de deferimento tácito". Read literally as "any of these is
  missing" the exemption for a simultaneous procedure that art. 35 n.º 1 q) foresees would be useless, so the default
  reading rejects only when none of the ways out is present (`liminarI`, `liminarII`); the literal reading of i) is
  `liminarILiteral` (differs: `Art37.liminarI_readings_differ`).
* Art. 37 n.º 1 c) iii), v), vi), vii) depend on judgments or documents and are Bool inputs; iii) is not decided here
  (read literally it would cover every AIA project without a dispensation decision, which would make i) and ii) pointless).
* Art. 19 n.º 6: only n.º 5 (suspension) is switched off for a standardized LA; n.º 3 and 4 are kept, as the text says.
* Art. 22 n.º 2 e) and n.º 3 refer to "n.º 3 do artigo anterior", art. 21 n.º 3 (licence lapses if the operator does not answer
  the APA's request for information after failing to send the update six months before expiry); that case is an input
  (`art21n3`).

## Findings
* `Art37.rpag_simultaneous_always_rejected`: art. 35 n.º 1 q) says the request must carry the "menção expressa" of the
  submission of the location opinion or safety report "nos casos em que ... o procedimento previsto no RPAG decorra em
  simultâneo", but art. 37 n.º 1 c) iv) rejects liminarily a project under the RPAG "sem emissão de parecer ... ou com menção
  que este processo decorre em simultâneo". On the literal reading ("com menção") every request that makes the mention
  art. 35 requires is rejected, so that limb of art. 35 can never lead to an accepted request, unlike the AIA case of
  i) where simultaneity saves the request. Depends on reading "com menção" literally; if the text should say "sem menção"
  there is no conflict.

## Left out
Art. 3 alíneas that only define words or refer to other acts; art. 4 n.º 1, n.º 2 a) and b), n.º 3 (competences); art. 12 n.º 3
and 4 (duties of the APA and the EC, no condition); art. 18 n.º 1 a) to f), i), j) as such (publication duties without
condition, except the split of g)/h) and n.º 2); art. 19 n.º 2 and n.º 10; art. 19-A n.º 3, 4, 5, 8; art. 22 n.º 5 and 6;
art. 28 n.º 1 and 2; art. 29 n.º 1, 5 and 7; art. 30 n.º 1, 2, 3, 7, 9, 10; art. 35 n.º 2, 3, 5.
-/

namespace Law.Acts.DL_127_2013.P001

open Law

/-! ## Shared helpers -/

/-- Number of days that count against a deadline once the suspended days are removed. -/
def netDays (elapsed suspended : Nat) : Nat := elapsed - suspended

/-- A deadline of `limit` days is met when the days elapsed minus the suspended days do not exceed it. -/
def withinDays (limit elapsed suspended : Nat) : Bool := netDays elapsed suspended ≤ limit

/-- Add `n` calendar months, cutting the day back to the last day of the target month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) + n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `n` calendar months (never before year 0), cutting the day back to the last day of the target month. -/
def subMonths (t : Date) (n : Nat) : Date :=
  let total := t.y * 12 + (t.m - 1) - n
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

theorem daysInMonth_le (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
  unfold Date.daysInMonth
  split <;> (try split) <;> omega

theorem addMonths_key_mono (t : Date) (h : t.d ≤ 31) {a b : Nat} (hab : a < b) (hm : b - a ≥ 12) :
    (addMonths t a).key < (addMonths t b).key := by
  have h1 := daysInMonth_le ((t.y * 12 + (t.m - 1) + a) / 12) ((t.y * 12 + (t.m - 1) + a) % 12 + 1)
  have h2 := daysInMonth_le ((t.y * 12 + (t.m - 1) + b) / 12) ((t.y * 12 + (t.m - 1) + b) % 12 + 1)
  simp only [addMonths, Date.key]
  omega

/-! ## Art. 3 -/

/-- Source: DL 127/2013 [decreto] art. 3 al. n) (vigor 1900-01-01). COV: an organic compound (or creosote fraction) whose vapour pressure at 293,15 K is at least 0,01 kPa, or with equivalent volatility in the conditions of use. The pressure is in thousandths of kPa. -/
def isVOC (organicCompoundOrCreosoteFraction : Bool) (vapourPressureMilliKPa : Nat)
    (equivalentVolatility : Bool) : Bool :=
  organicCompoundOrCreosoteFraction && (10 ≤ vapourPressureMilliKPa || equivalentVolatility)

/-- Source: DL 127/2013 [decreto] art. 3 al. q) (vigor 1900-01-01). Consumo: total organic-solvent inputs over a calendar year or any 12 months, minus the VOC recovered for reuse. -/
def solventConsumption (totalInputs recoveredForReuse : Int) : Int := totalInputs - recoveredForReuse

/-- Source: DL 127/2013 [decreto] art. 3 al. t) e v) (vigor 1900-01-01). Emissões totais: the sum of diffuse emissions and of residual-gas emissions. -/
def totalEmissions (diffuse residualGases : Nat) : Nat := diffuse + residualGases

/-- Source: DL 127/2013 [decreto] art. 3 al. z) (vigor 1900-01-01). Horas de funcionamento: hours in which a combustion plant works (fully or partly) and emits, excluding start-up and shut-down periods. -/
def operatingHours (hoursEmitting startupShutdownHours : Nat) : Nat := hoursEmitting - startupShutdownHours

/-- Source: DL 127/2013 [decreto] art. 3 al. g) iii) (vigor 1900-01-01). Capacidade nominal of a waste (co)incineration plant: the sum of the furnaces' incineration capacities, in waste per hour. -/
def nominalCapacityIncineration (furnaces : List Nat) : Nat := furnaces.foldl (· + ·) 0

/-- Source: DL 127/2013 [decreto] art. 3 al. qq) (vigor 1900-01-01). Pequena rede isolada: annual consumption in 1996 below 3 000 GWh and less than 5 % of annual consumption obtained by interconnection. -/
def isSmallIsolatedNetwork (consumption1996GWh interconnectedGWh : Nat) : Bool :=
  consumption1996GWh < 3000 && 0 < consumption1996GWh && interconnectedGWh * 100 < 5 * consumption1996GWh

/-- Source: DL 127/2013 [decreto] art. 3 al. iii) (vigor 1900-01-01). Taxa de dessulfurização in milli-percent: sulphur not emitted over the sulphur in the solid fuel fed, same period. -/
def desulphurisationRate (sulphurNotEmitted sulphurInFuel : Nat) : Rate :=
  if sulphurInFuel = 0 then 0 else ((sulphurNotEmitted * 100000 / sulphurInFuel : Nat) : Int)

/-- Source: DL 127/2013 [decreto] art. 3 al. nnn) (vigor 1900-01-01). VLE: the emission mass, concentration or level that must not be exceeded in the period. -/
def withinVLE (measured vle : Nat) : Bool := measured ≤ vle

/-- A fuel used in a mixed-fuel plant, with the VLE fixed for it under art. 46 and its thermal power. -/
structure Fuel where
  vle : Nat
  thermalPower : Nat
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 3 al. l) (vigor 1900-01-01). Combustível determinante: the fuel with the highest VLE, and among fuels with the same VLE the one with the highest thermal power. -/
def IsDeterminingFuel (fuels : List Fuel) (f : Fuel) : Prop :=
  f ∈ fuels ∧ ∀ g ∈ fuels, g.vle < f.vle ∨ (g.vle = f.vle ∧ g.thermalPower ≤ f.thermalPower)

namespace Art3

/-- Two determining fuels of the same plant have the same VLE and the same power (if two fuels tie on both, the text names no winner,
but the values are the same either way). -/
theorem determining_unique_values (fuels : List Fuel) (f g : Fuel)
    (hf : IsDeterminingFuel fuels f) (hg : IsDeterminingFuel fuels g) :
    f.vle = g.vle ∧ f.thermalPower = g.thermalPower := by
  obtain ⟨hfm, hfa⟩ := hf
  obtain ⟨hgm, hga⟩ := hg
  have h1 := hfa g hgm
  have h2 := hga f hfm
  omega

/-- The desulphurisation rate never exceeds 100 % when the sulphur not emitted is at most the sulphur fed. -/
theorem desulphurisation_le_full (a b : Nat) (h : a ≤ b) : desulphurisationRate a b ≤ 100000 := by
  unfold desulphurisationRate
  split
  · decide
  · rename_i hb
    have h2 : a * 100000 ≤ b * 100000 := Nat.mul_le_mul_right 100000 h
    have : a * 100000 / b ≤ 100000 := Nat.div_le_of_le_mul (by omega)
    exact Int.ofNat_le.mpr this

/-- A higher vapour pressure never turns a VOC into a non-VOC. -/
theorem voc_mono (o : Bool) (p q : Nat) (e : Bool) (h : p ≤ q) :
    isVOC o p e = true → isVOC o q e = true := by
  unfold isVOC
  cases o <;> cases e <;> simp <;> omega

end Art3

/-! ## Art. 4 -/

/-- Source: DL 127/2013 [decreto] art. 4 n.º 2 c) (vigor 1900-01-01). The CCDR must send the APA, by 30 June of each year, the list of chapter V installations that reported their VOC self-control and the information of art. 98. -/
def ccdrReportDeadline (year : Nat) : Date := ⟨year, 6, 30⟩

/-- Source: DL 127/2013 [decreto] art. 4 n.º 2 c) (vigor 1900-01-01). The report is on time when sent no later than 30 June of the year (the year in which it is sent). -/
def ccdrReportOnTime (year : Nat) (sent : Date) : Bool := sent.y = year && sent ≤ ccdrReportDeadline year

/-! ## Art. 12 -/

/-- Source: DL 127/2013 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Operators of annex I installations and of waste incineration or co-incineration installations must register with the APA. -/
def mustRegister (annexI wasteIncineration wasteCoIncineration : Bool) : Bool :=
  annexI || wasteIncineration || wasteCoIncineration

/-- Source: DL 127/2013 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The registration is made on the date of the licence application (not after it). -/
def registeredInTime (registration application : Date) : Bool := registration ≤ application

/-- Source: DL 127/2013 [decreto] art. 12 n.º 2 (vigor 1900-01-01). When the responsável técnico ambiental changes, the operator updates the registry within five days (elapsed days counted from the change). -/
def registryUpdateOnTime (daysSinceChange : Nat) : Bool := daysSinceChange ≤ 5

/-! ## Art. 18 -/

/-- Source: DL 127/2013 [decreto] art. 18 n.º 1 g) (vigor 1900-01-01). The APA publishes an annual report for waste (co)incineration with installed capacity of 2 t/h or more (capacity in kg/h). -/
def annualReportPublished (capacityKgPerHour : Nat) : Bool := 2000 ≤ capacityKgPerHour

/-- Source: DL 127/2013 [decreto] art. 18 n.º 1 h) (vigor 1900-01-01). The APA publishes a list of waste (co)incineration installations with installed capacity below 2 t/h (capacity in kg/h). -/
def listedAsSmall (capacityKgPerHour : Nat) : Bool := capacityKgPerHour < 2000

/-- The alíneas of art. 18 n.º 1. -/
inductive InfoItem | a | b | c | d | e | f | g | h | i | j
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 18 n.º 2 (vigor 1900-01-01). For installations covered by chapter V (solvents), alíneas e), i) and j) of n.º 1 apply. -/
def appliesToChapterV (item : InfoItem) : Bool :=
  match item with
  | .e | .i | .j => true
  | _ => false

namespace Art18

/-- Every incineration capacity falls in exactly one of the two publication duties of n.º 1 g) and h): no gap, no overlap at 2 t/h. -/
theorem g_h_partition (c : Nat) : annualReportPublished c = !listedAsSmall c := by
  unfold annualReportPublished listedAsSmall
  by_cases h : 2000 ≤ c
  · simp [h]
  · have h' : c < 2000 := by omega
    simp [h, h']

/-- Of the ten items, exactly three apply to chapter V installations. -/
theorem chapterV_items : (([InfoItem.a, .b, .c, .d, .e, .f, .g, .h, .i, .j]).filter appliesToChapterV).length = 3 := by
  decide

end Art18

/-! ## Art. 19 -/

/-- Facts about a proposed change, as in art. 19 n.º 1. The first three are judgments of the authority or of the facts. -/
structure Change where
  /-- a) modification, change of operation or extension that may have consequences for the environment (e.g. a relevant effect on the LA conditions). -/
  mayAffectEnvironment : Bool
  /-- b) a substantial change in the activities that corresponds to the annex I thresholds. -/
  substantialAtAnnexIThreshold : Bool
  /-- c) transfer, under any title, of the operation or ownership of part of an installation under the same LA. -/
  partialTransfer : Bool
  /-- d) update of the LA resulting from n.º 7. -/
  updateUnderN7 : Bool

/-- Source: DL 127/2013 [decreto] art. 19 n.º 1 (vigor 2023-02-11). A change is an "alteração de exploração" for the LA when one of a) to d) holds. -/
def isExploitationChange (c : Change) : Bool :=
  c.mayAffectEnvironment || c.substantialAtAnnexIThreshold || c.partialTransfer || c.updateUnderN7

/-- Source: DL 127/2013 [decreto] art. 19 n.º 3 (vigor 2023-02-11). For a substantial change the APA tells the EC within 15 days of receiving the request whether the operator must apply for an LA (days suspended under n.º 5 do not count unless n.º 6 applies). -/
def apaN3OnTime (standardizedLA : Bool) (elapsed suspended : Nat) : Bool :=
  withinDays 15 elapsed (if standardizedLA then 0 else suspended)

/-- Source: DL 127/2013 [decreto] art. 19 n.º 4 (vigor 2023-02-11). Without the n.º 3 communication, the APA issues (if needed) an addendum to the LA and informs the EC within 30 days of receiving the proposal. -/
def apaN4OnTime (standardizedLA : Bool) (elapsed suspended : Nat) : Bool :=
  withinDays 30 elapsed (if standardizedLA then 0 else suspended)

/-- Source: DL 127/2013 [decreto] art. 19 n.º 6 (vigor 2023-02-11). The suspension of n.º 5 does not apply to changes of installations under a standardized LA, whose operator must comply with art. 35. -/
def suspensionApplies (standardizedLA : Bool) : Bool := !standardizedLA

/-- Source: DL 127/2013 [decreto] art. 19 n.º 7 a) (vigor 2023-02-11). Deadline to request the LA update after the publication of BAT conclusions for the main activity: at most 4 years after publication. -/
def batUpdateDeadline (publication : Date) : Date := addMonths publication 48

/-- Grounds of n.º 7 b) to f). -/
structure UpdateGrounds where
  /-- b) BAT progress allows a significant reduction and the installation is under no BAT conclusions. -/
  batProgressNoConclusions : Bool
  /-- c) pollution requires revising or fixing new VLE. -/
  pollutionRequiresVLE : Bool
  /-- d) significant BAT changes allow a considerable reduction without excessive burden. -/
  significantBatChange : Bool
  /-- e) operational safety requires other techniques. -/
  safetyRequiresOtherTechniques : Bool
  /-- f) legislative changes require it. -/
  legislativeChange : Bool

/-- Source: DL 127/2013 [decreto] art. 19 n.º 7 (vigor 2023-02-11). The operator must request, through the EC, an update of the LA when BAT conclusions for the main activity were published (a) or one of b) to f) holds. -/
def updateRequired (batConclusionsPublished : Bool) (g : UpdateGrounds) : Bool :=
  batConclusionsPublished || g.batProgressNoConclusions || g.pollutionRequiresVLE || g.significantBatChange ||
    g.safetyRequiresOtherTechniques || g.legislativeChange

/-- Source: DL 127/2013 [decreto] art. 19 n.º 7 a) (vigor 2023-02-11). The update request is on time if made on or before the 4-year deadline. -/
def batUpdateOnTime (publication requested : Date) : Bool := requested ≤ batUpdateDeadline publication

/-- Source: DL 127/2013 [decreto] art. 19 n.º 8 (vigor 2023-02-11). For new installations or substantial changes whose construction starts after the LA was issued, the operator must send the EC and the APA the construction start date and a description of changes to the licensed project. -/
def mustSendConstructionInfo (newOrSubstantial constructionStartsAfterLA : Bool) : Bool :=
  newOrSubstantial && constructionStartsAfterLA

/-- Source: DL 127/2013 [decreto] art. 19 n.º 9 (vigor 2023-02-11). A waste (co)incineration LE may be altered by a reasoned APA decision imposing measures for unforeseeable negative effects, or at the operator's request for a change to the project. -/
def leMayBeAltered (apaReasonedDecisionForUnforeseeableEffects operatorRequestsProjectChange : Bool) : Bool :=
  apaReasonedDecisionForUnforeseeableEffects || operatorRequestsProjectChange

/-- Source: DL 127/2013 [decreto] art. 19 n.º 11 (vigor 2023-02-11). If a n.º 7 ground exists and the operator has not asked for the update, the APA may by reasoned decision require it, on pain of suspension of the LA. -/
def apaMayOrderUpdate (updateRequiredNow operatorRequested apaDecisionReasoned : Bool) : Bool :=
  updateRequiredNow && !operatorRequested && apaDecisionReasoned

namespace Art19

/-- For a standardized LA the suspension of n.º 5 never stops the clock of n.º 3: late days count in full. -/
theorem standardized_clock_not_suspended (elapsed suspended : Nat) :
    apaN3OnTime true elapsed suspended = decide (elapsed ≤ 15) := by
  simp [apaN3OnTime, withinDays, netDays]

/-- Suspension can only help the APA: a request that is on time without suspension stays on time with it. -/
theorem suspension_helps_apa (elapsed s : Nat) :
    apaN3OnTime false elapsed 0 = true → apaN3OnTime false elapsed s = true := by
  simp only [apaN3OnTime, withinDays, netDays, Bool.false_eq_true, ↓reduceIte, decide_eq_true_eq]
  omega

end Art19

/-! ## Art. 19-A -/

/-- Source: DL 127/2013 [decreto] art. 19-A n.º 1 (vigor 1900-01-01). The LA is reviewed within seven years from the latest of its issue, its last alteration and its last review. -/
def reviewTerm (latestEvent : Date) : Date := addMonths latestEvent 84

/-- Source: DL 127/2013 [decreto] art. 19-A n.º 2 (vigor 1900-01-01). The review request must be submitted at least six months before the end of the seven-year period. -/
def reviewRequestDeadline (latestEvent : Date) : Date := subMonths (reviewTerm latestEvent) 6

/-- Source: DL 127/2013 [decreto] art. 19-A n.º 2 (vigor 1900-01-01). The request was submitted in time (on or before the deadline). -/
def reviewRequestInTime (latestEvent : Date) (request : Option Date) : Bool :=
  match request with
  | some r => r ≤ reviewRequestDeadline latestEvent
  | none => false

/-- Source: DL 127/2013 [decreto] art. 19-A n.º 6 (vigor 1900-01-01). Without a request in time (n.º 2), the APA may (with reasons, n.º 8) suspend the LA, once the deadline has passed. -/
def apaMaySuspend (latestEvent : Date) (request : Option Date) (today : Date) : Bool :=
  !reviewRequestInTime latestEvent request && reviewRequestDeadline latestEvent < today

/-- Source: DL 127/2013 [decreto] art. 19-A n.º 7 (vigor 1900-01-01). If the operator did not submit the request before the end of the seven-year period (a request on the last day is not "antes do termo"), the APA declares the LA lapsed (with reasons, n.º 8). -/
def apaMustDeclareLapse (latestEvent : Date) (request : Option Date) (today : Date) : Bool :=
  let beforeTerm := match request with
    | some r => r < reviewTerm latestEvent
    | none => false
  !beforeTerm && reviewTerm latestEvent ≤ today

namespace Art19A

/-- A request submitted after the n.º 2 deadline but before the end of the period is late (suspension possible) yet never leads to lapse. -/
theorem late_request_avoids_lapse (e r today : Date)
    (h1 : reviewRequestDeadline e < r) (h2 : r < reviewTerm e) :
    apaMustDeclareLapse e (some r) today = false ∧
      (reviewRequestInTime e (some r) = false) := by
  have a : ¬ (r ≤ reviewRequestDeadline e) := fun h => by
    have : r.key ≤ (reviewRequestDeadline e).key := h
    have : (reviewRequestDeadline e).key < r.key := h1
    omega
  refine ⟨?_, ?_⟩
  · simp [apaMustDeclareLapse, h2]
  · simp [reviewRequestInTime, a]

/-- Once the lapse window is open, the suspension window is open too (the request deadline lies six months before the end of the term). -/
theorem lapse_implies_suspend (e today : Date) (h : (reviewRequestDeadline e).key < (reviewTerm e).key) :
    apaMustDeclareLapse e none today = true → apaMaySuspend e none today = true := by
  intro hl
  simp only [apaMustDeclareLapse, Bool.and_eq_true, decide_eq_true_eq] at hl
  have h2 : reviewTerm e ≤ today := hl.2
  have h3 : (reviewTerm e).key ≤ today.key := h2
  simp only [apaMaySuspend, reviewRequestInTime, Bool.and_eq_true, Bool.not_eq_true', decide_eq_true_eq]
  refine ⟨trivial, ?_⟩
  show (reviewRequestDeadline e).key < today.key
  omega

end Art19A

end Law.Acts.DL_127_2013.P001
