import Law.Prazos.Auxiliares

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
* art. 19-A: n.º 1, 2, 6, 7 (seven-year review, request six months before the end, suspension,
  lapse), with the transitional rule of DL 89/2025 art. 6 n.º 1 to 3.
* art. 22: n.º 1 to 5 (lapse of LA and LE, new licence); DL 11/2023 art. 36 e) (art. 21 revoked).
* art. 28: n.º 3 (20 days, silence is a favourable opinion).
* art. 29: n.º 2, 3, 4, 6, 8, 9, 10 (exclusion from the RPCIP).
* art. 30: n.º 4 to 6, 8, 11, 12 (VLE, derogation, monitoring).
* art. 35: n.º 1 (content of the request), n.º 4 (three days), n.º 6.
* art. 37: n.º 1 to 5 (the APA's first look at the request, 45 days, liminar rejection).

## Modelling choices and readings
* `batUpdateOnTime` (art. 19 n.º 7 a)) also refuses an act dated before the event that starts the
  period.
* The act sets no rule for counting its periods in days. Those of arts. 19, 28, 29 n.º 3, 35 and 37
  belong to the administrative procedure and count in working days (Código do Procedimento
  Administrativo, art. 87 b), c)). The other reading counts consecutive days, with the end passing
  from a Sunday or holiday (Código Civil, art. 279 e)). Arts. 12 n.º 2 and 29 n.º 8 are duties to
  report, outside a procedure: consecutive days, with that passing, and working days in the other
  reading. The holidays are the national ones of
  `Law.Prazos.calendario`; regional and municipal holidays are not in it. The other legal period of
  art. 35 n.º 4 is counted the same way.
* The last day counts. Silence (arts. 28 n.º 3, 29 n.º 6, 37 n.º 5) has effect only after it, an
  act dated after `today` does not exist yet, and a later act does not undo the effect. For art. 37
  n.º 4 this means that a rejection after the five days does not count; the other reading takes the
  five days as indicative.
* Suspensions (art. 19 n.º 5, art. 29 n.º 4, art. 37 n.º 3) stop the days from that of the request
  to that of the answer, both included, as art. 73 n.º 5 says for the opinions: the period
  «suspende-se na data em que é recebida» the request. So a request made on the last day leaves one
  day to run, and one made after it changes nothing. The other reading counts the day of the
  request.
* Art. 29 n.º 6 sends to art. 23, by which the request is granted if the decision was not notified
  within the period. The general rule of the Código do Procedimento Administrativo, art. 130 n.º 2,
  looks at the dispatch of the notice, «até ao primeiro dia útil seguinte ao termo do prazo da
  decisão»: `exclusionTacitlyGrantedCpa130` is that reading.
* Art. 37 n.º 3 suspends the period to decide on the LA (art. 40), not the 15 days of n.º 1, at the
  end of which that very request may be the decision. `decisionDaysRun` counts the days of the
  period of art. 40, whose length is not formalized here.
* Art. 37 n.º 2: the 45 days run from the day the rectification is asked of the operator (input);
  without an answer the request is treated as rejected once they pass.
* Ends for an act in months or on a fixed date pass from a Sunday or holiday to the next working
  day (Código Civil, arts. 279 e) and 296): art. 4 n.º 2 c), art. 19 n.º 7 a), art. 22 n.º 3. The
  twelve months of art. 22 n.º 4 are counted from the issue, not from the day the six months passed
  to.
* Deadlines in months and years use `Law.Prazos.addMonths` and `mesesAntes`.
* Art. 19-A n.º 1 and 2: the seven years measure the life of the licence until review and the six
  months are an advance, so neither end passes. The other reading passes both, the request being an
  act of the operator. The period of n.º 7 ends at 24h of its last day (Código Civil, art. 279 c)),
  so a request of that day is still made before the end.
* DL 89/2025 art. 6 n.º 1: «No caso das licenças ambientais emitidas ou alteradas há mais de seis
  anos, os respetivos titulares devem submeter o pedido de revisão [...] no prazo de seis meses a
  contar da data da entrada em vigor»; n.º 3 gives lapse. Issue, alteration or review before 13
  August 2019 is transitional, and the six months end on 13 February 2026. The `latestEvent` is the
  one known today: an alteration or review after 13 August 2025 starts a new seven years.
* Art. 19-A n.º 6 speaks of the request «nos termos previstos no n.º 2», so no suspension is given
  for a transitional licence; the other reading allows it after 13 February 2026, when the licence
  must be declared lapsed anyway.
* Art. 19 n.º 7 a) and n.º 11: the APA may impose the update only after the four years
  (`apaMayOrderUpdate`). The letter of n.º 11, which does not repeat the period, is
  `apaMayOrderUpdateLiteral`.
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
* Art. 22 n.º 2 e) and n.º 3 refer to "n.º 3 do artigo anterior". Art. 21 was revoked by DL 11/2023
  art. 36 e), with effects from 1 March 2023 (art. 38 n.º 1), so that ground only counts for a
  failure before that day (`lapseByArt21n3`). The other reading ends it on 11 February 2023, when
  that act came into force.

## Findings
* `Art37.rpag_simultaneous_rejected_literal`: art. 37 n.º 1 c) iv) rejects liminarily a project
  under the RPAG «sem emissão de parecer [...] ou com menção que este processo decorre em
  simultâneo». The words are contrary to three other rules: art. 36 n.º 3 («o procedimento de LA
  pode decorrer em simultâneo com o procedimento do RPAG»), art. 35 n.º 1 q), which asks for the
  «menção expressa» in that case, and art. 40 n.º 4, which gives the period to decide «Quando o
  procedimento de LA decorrer em simultâneo». Only this defect of the text is claimed (it reads as
  if «com menção» stood for "sem menção"). That all those requests are rejected is not: the three
  rules presuppose that they go on. `liminarIV` encodes the words as printed.
* `Art22.art21n3_without_target`: art. 22 n.º 2 e) («Nos casos previstos no n.º 3 do artigo
  anterior») and n.º 3 («A LE caduca igualmente nos termos do disposto no n.º 3 do artigo
  anterior») still send to art. 21 n.º 3, which DL 11/2023 art. 36 e) revoked. Two lapse grounds
  in the letter of the law have no rule to send to. Only the reference is claimed.

## Left out
Art. 3 alíneas that only define words or refer to other acts; art. 4 n.º 1, n.º 2 a) and b), n.º 3 (competences); art. 12 n.º 3
and 4 (duties of the APA and the EC, no condition); art. 18 n.º 1 a) to f), i), j) as such (publication duties without
condition, except the split of g)/h) and n.º 2); art. 19 n.º 2 and n.º 10; art. 19-A n.º 3, 4, 5, 8; art. 22 n.º 6;
art. 28 n.º 1 and 2; art. 29 n.º 1, 5 and 7; art. 30 n.º 1, 2, 3, 7, 9, 10; art. 35 n.º 2, 3, 5;
art. 37 n.º 6 (revoked); DL 89/2025 art. 6 n.º 4 (reasons for the declaration of lapse).
-/

namespace Law.Acts.DL_127_2013.P001

open Law
open Law.Prazos (addMonths mesesAntes passaFim fimDiasUteis fimDoPrazo emFalta dentroDeDiasUteis
  dentroDeUteis uteisEntre calendario)

/-! ## Shared helpers -/

/-- A request for clarifications or elements: the day it is made and the day they arrive
(`none`: not yet). -/
structure Clarification where
  asked : Date
  received : Option Date

/-- The day number `d` is suspended: it is not before a request nor after its answer.

Source: DL 127/2013 [decreto] art. 19 n.º 5 (vigor 2023-02-11).
Source: DL 127/2013 [decreto] art. 29 n.º 4 (vigor 1900-01-01). -/
def suspendedOn (requests : List Clarification) (d : Nat) : Bool :=
  requests.any fun c =>
    decide (c.asked.toDays ≤ d) && c.received.all fun r => decide (d ≤ r.toDays)

/-- An act of day `done` is within `days` working days of `start`, without the suspended ones.

Source: DL 4/2015 [anexo] art. 87 b), c) (vigor 1900-01-01). -/
def withinClarified (days : Nat) (start : Date) (requests : List Clarification)
    (done : Date) : Bool :=
  dentroDeDiasUteis (fun d => calendario.biz d && !suspendedOn requests d) start days done

/-- A suspension never turns an act in time into a late one. -/
theorem suspension_only_extends (days : Nat) (start done : Date) (requests : List Clarification)
    (h : dentroDeDiasUteis calendario.biz start days done = true) :
    withinClarified days start requests done = true := by
  simp only [withinClarified, dentroDeDiasUteis, dentroDeUteis, uteisEntre,
    decide_eq_true_eq] at *
  refine Nat.lt_of_le_of_lt (List.countP_mono_left fun i _ hi => ?_) h
  simp only [Bool.and_eq_true] at hi
  exact hi.1

/-- A request made once the period has run does not reopen it. -/
theorem late_request_does_not_reopen (days : Nat) (start done : Date) (c : Clarification)
    (hover : dentroDeDiasUteis calendario.biz start days c.asked = false)
    (hlater : c.asked.toDays ≤ done.toDays) :
    withinClarified days start [c] done = false := by
  simp only [withinClarified, dentroDeDiasUteis, dentroDeUteis, uteisEntre,
    decide_eq_false_iff_not, Nat.not_lt] at *
  have sub : (List.range (c.asked.toDays - 1 - start.toDays)).Sublist
      (List.range (done.toDays - 1 - start.toDays)) := List.range_sublist.mpr (by omega)
  refine Nat.le_trans hover (Nat.le_trans (List.countP_mono_left fun i hi h => ?_) sub.countP_le)
  rw [List.mem_range] at hi
  have : ¬ c.asked.toDays ≤ start.toDays + 1 + i := by omega
  simp [suspendedOn, this, h]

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

/-- Source: DL 127/2013 [decreto] art. 4 n.º 2 c) (vigor 1900-01-01). The CCDR must send the APA, by
30 June of each year (passed from a Sunday or holiday), the list of chapter V installations that
reported their VOC self-control and the information of art. 98. -/
def ccdrReportDeadline (year : Nat) : Date := passaFim ⟨year, 6, 30⟩

/-- Source: DL 127/2013 [decreto] art. 4 n.º 2 c) (vigor 1900-01-01). The report of the year is on
time when sent no later than that day; an earlier send is not excluded. -/
def ccdrReportOnTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ccdrReportDeadline year)

/-- 30 June 2024 is a Sunday: the list may still be sent on 1 July. -/
example : ccdrReportDeadline 2024 = ⟨2024, 7, 1⟩ := by decide +kernel

/-! ## Art. 12 -/

/-- Source: DL 127/2013 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Operators of annex I installations and of waste incineration or co-incineration installations must register with the APA. -/
def mustRegister (annexI wasteIncineration wasteCoIncineration : Bool) : Bool :=
  annexI || wasteIncineration || wasteCoIncineration

/-- Source: DL 127/2013 [decreto] art. 12 n.º 2 (vigor 1900-01-01). The registration is made on the date of the licence application (not after it). -/
def registeredInTime (registration application : Date) : Bool := registration ≤ application

/-- Source: DL 127/2013 [decreto] art. 12 n.º 2 (vigor 1900-01-01). When the responsável técnico
ambiental changes, the operator updates the registry within five days. -/
def registryUpdateOnTime (change updated : Date) : Bool :=
  decide (updated ≤ fimDoPrazo change 5)

/-- From Tuesday, 10 March 2026, the five days end on Sunday the 15th and pass to the 16th; five
working days would end on the 17th. -/
example : [16, 17].map (fun d => registryUpdateOnTime ⟨2026, 3, 10⟩ ⟨2026, 3, d⟩) =
    [true, false] := by decide +kernel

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

/-- Source: DL 127/2013 [decreto] art. 19 n.º 3 (vigor 2023-02-11). For a substantial change the
APA tells the EC within 15 working days of receiving the request whether the operator must apply for
an LA (the suspension of n.º 5 does not apply under n.º 6). -/
def apaN3OnTime (standardizedLA : Bool) (received done : Date)
    (requests : List Clarification) : Bool :=
  withinClarified 15 received (if standardizedLA then [] else requests) done

/-- Source: DL 127/2013 [decreto] art. 19 n.º 4 (vigor 2023-02-11). Without the n.º 3 communication,
the APA issues (if needed) an addendum to the LA and informs the EC within 30 working days of
receiving the proposal. -/
def apaN4OnTime (standardizedLA : Bool) (received done : Date)
    (requests : List Clarification) : Bool :=
  withinClarified 30 received (if standardizedLA then [] else requests) done

/-- Source: DL 127/2013 [decreto] art. 19 n.º 6 (vigor 2023-02-11). The suspension of n.º 5 does not apply to changes of installations under a standardized LA, whose operator must comply with art. 35. -/
def suspensionApplies (standardizedLA : Bool) : Bool := !standardizedLA

/-- Source: DL 127/2013 [decreto] art. 19 n.º 7 a) (vigor 2023-02-11). Last day to request the LA
update after the publication of BAT conclusions for the main activity: 4 years after it, passed from
a Sunday or holiday. -/
def batUpdateDeadline (publication : Date) : Date := passaFim (addMonths publication 48)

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
def batUpdateOnTime (publication requested : Date) : Bool :=
  decide (publication ≤ requested) && decide (requested ≤ batUpdateDeadline publication)

/-- Source: DL 127/2013 [decreto] art. 19 n.º 8 (vigor 2023-02-11). For new installations or substantial changes whose construction starts after the LA was issued, the operator must send the EC and the APA the construction start date and a description of changes to the licensed project. -/
def mustSendConstructionInfo (newOrSubstantial constructionStartsAfterLA : Bool) : Bool :=
  newOrSubstantial && constructionStartsAfterLA

/-- Source: DL 127/2013 [decreto] art. 19 n.º 9 (vigor 2023-02-11). A waste (co)incineration LE may be altered by a reasoned APA decision imposing measures for unforeseeable negative effects, or at the operator's request for a change to the project. -/
def leMayBeAltered (apaReasonedDecisionForUnforeseeableEffects operatorRequestsProjectChange : Bool) : Bool :=
  apaReasonedDecisionForUnforeseeableEffects || operatorRequestsProjectChange

/-- Source: DL 127/2013 [decreto] art. 19 n.º 11 (vigor 2023-02-11). Without a request from the
operator, the APA may by reasoned decision require the update, on pain of suspension of the LA: for
n.º 7 a) once the four years have passed, for b) to f) while the ground exists. -/
def apaMayOrderUpdate (publication : Option Date) (g : UpdateGrounds) (requested : Option Date)
    (apaDecisionReasoned : Bool) (today : Date) : Bool :=
  (publication.any (fun p => decide (batUpdateDeadline p < today)) || updateRequired false g) &&
    !(requested.any fun r => decide (r ≤ today)) && apaDecisionReasoned

/-- The other reading, the letter of n.º 11: the situation of n.º 7 a) exists from the publication.

Source: DL 127/2013 [decreto] art. 19 n.º 11 (vigor 2023-02-11). -/
def apaMayOrderUpdateLiteral (publication : Option Date) (g : UpdateGrounds)
    (requested : Option Date) (apaDecisionReasoned : Bool) (today : Date) : Bool :=
  updateRequired (publication.any fun p => decide (p ≤ today)) g &&
    !(requested.any fun r => decide (r ≤ today)) && apaDecisionReasoned

namespace Art19

/-- For a standardized LA the suspension of n.º 5 never stops the clock of n.º 3. -/
theorem standardized_clock_not_suspended (received done : Date)
    (requests : List Clarification) :
    apaN3OnTime true received done requests =
      dentroDeDiasUteis calendario.biz received 15 done := by
  simp [apaN3OnTime, withinClarified, suspendedOn]

/-- A communication on time without suspension stays on time with it. -/
theorem suspension_helps_apa (received done : Date) (requests : List Clarification)
    (h : apaN3OnTime false received done [] = true) :
    apaN3OnTime false received done requests = true :=
  suspension_only_extends 15 received done requests
    (by simpa [apaN3OnTime, withinClarified, suspendedOn] using h)

/-- Received on 2 March 2026, the 15 working days end on the 23rd. Clarifications pending from the
9th to the 13th move the end to the 30th. -/
example : [23, 24].map (fun d => apaN3OnTime false ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ []) =
      [true, false] ∧
    [30, 31].map (fun d => apaN3OnTime false ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩
      [⟨⟨2026, 3, 9⟩, some ⟨2026, 3, 13⟩⟩]) = [true, false] := by
  decide +kernel

/-- Conclusions published on 21 December 2021: the four years end on Sunday, 21 December 2025, so
on the 22nd. Only afterwards may the APA impose the update; by the letter of n.º 11 it already could
the day after the publication. -/
example : batUpdateDeadline ⟨2021, 12, 21⟩ = ⟨2025, 12, 22⟩ ∧
    [(2021, 12, 22), (2025, 12, 22), (2025, 12, 23)].map (fun (y, m, d) =>
      apaMayOrderUpdate (some ⟨2021, 12, 21⟩) ⟨false, false, false, false, false⟩ none true
        ⟨y, m, d⟩) = [false, false, true] ∧
    apaMayOrderUpdateLiteral (some ⟨2021, 12, 21⟩) ⟨false, false, false, false, false⟩ none true
      ⟨2021, 12, 22⟩ = true := by
  decide +kernel

end Art19

/-! ## Art. 19-A -/

/-- The LA was issued or altered more than six years before 13 August 2025, the entry into force of
DL 89/2025.

Source: DL 89/2025 [decreto] art. 6 n.º 1 e 2 (vigor 1900-01-01). -/
def transitionalLicence (latestEvent : Date) : Bool :=
  decide (latestEvent < mesesAntes ⟨2025, 8, 13⟩ 72)

/-- End of the period before which the review must be requested: seven years from the latest of
issue, alteration and review; six months from 13 August 2025 for a transitional licence.

Source: DL 127/2013 [decreto] art. 19-A n.º 1 (vigor 1900-01-01).
Source: DL 89/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). -/
def reviewTerm (latestEvent : Date) : Date :=
  if transitionalLicence latestEvent then addMonths ⟨2025, 8, 13⟩ 6
  else addMonths latestEvent 84

/-- Last day for the request: six months before the end of the seven years; the end of the six
months of the transitional period.

Source: DL 127/2013 [decreto] art. 19-A n.º 2 (vigor 1900-01-01).
Source: DL 89/2025 [decreto] art. 6 n.º 1 (vigor 1900-01-01). -/
def reviewRequestDeadline (latestEvent : Date) : Date :=
  if transitionalLicence latestEvent then reviewTerm latestEvent
  else mesesAntes (reviewTerm latestEvent) 6

/-- Source: DL 127/2013 [decreto] art. 19-A n.º 2 (vigor 1900-01-01). The request was submitted in
time (on or before the deadline). A request made before the latest event is that of an earlier
review. -/
def reviewRequestInTime (latestEvent : Date) (request : Option Date) : Bool :=
  match request with
  | some r => decide (latestEvent ≤ r) && decide (r ≤ reviewRequestDeadline latestEvent)
  | none => false

/-- Source: DL 127/2013 [decreto] art. 19-A n.º 6 (vigor 1900-01-01). Without a request in time
(n.º 2), the APA may (with reasons, n.º 8) suspend the LA, once the deadline has passed. It is not
applied to a transitional licence, whose period is not that of n.º 2. -/
def apaMaySuspend (latestEvent : Date) (request : Option Date) (today : Date) : Bool :=
  !transitionalLicence latestEvent && !reviewRequestInTime latestEvent request &&
    reviewRequestDeadline latestEvent < today

/-- The APA declares the LA lapsed (with reasons, n.º 8) once the period has ended without a
request; one made on the last day is still before its end.

Source: DL 127/2013 [decreto] art. 19-A n.º 7 (vigor 1900-01-01).
Source: DL 89/2025 [decreto] art. 6 n.º 3 (vigor 1900-01-01). -/
def apaMustDeclareLapse (latestEvent : Date) (request : Option Date) (today : Date) : Bool :=
  let beforeTerm := match request with
    | some r => decide (latestEvent ≤ r) && decide (r ≤ reviewTerm latestEvent)
    | none => false
  !beforeTerm && reviewTerm latestEvent < today

namespace Art19A

/-- A request submitted after the n.º 2 deadline but within the period is late (suspension possible)
yet never leads to lapse. -/
theorem late_request_avoids_lapse (e r today : Date) (h0 : e ≤ r)
    (h1 : reviewRequestDeadline e < r) (h2 : r ≤ reviewTerm e) :
    apaMustDeclareLapse e (some r) today = false ∧
      (reviewRequestInTime e (some r) = false) := by
  have a : ¬ (r ≤ reviewRequestDeadline e) := fun h => by
    have : r.key ≤ (reviewRequestDeadline e).key := h
    have : (reviewRequestDeadline e).key < r.key := h1
    omega
  refine ⟨?_, ?_⟩
  · simp [apaMustDeclareLapse, h0, h2]
  · simp [reviewRequestInTime, a]

/-- Licence reviewed on 1 March 2020: the request of 2019 was for that review, so the APA may
suspend it after 1 September 2026, and declares it lapsed after 1 March 2027, unless a request comes
by that day. -/
example :
    apaMaySuspend ⟨2020, 3, 1⟩ (some ⟨2019, 6, 3⟩) ⟨2026, 10, 1⟩ = true ∧
    apaMustDeclareLapse ⟨2020, 3, 1⟩ (some ⟨2019, 6, 3⟩) ⟨2027, 3, 1⟩ = false ∧
    apaMustDeclareLapse ⟨2020, 3, 1⟩ (some ⟨2019, 6, 3⟩) ⟨2027, 3, 2⟩ = true ∧
    apaMustDeclareLapse ⟨2020, 3, 1⟩ (some ⟨2027, 3, 1⟩) ⟨2027, 3, 2⟩ = false ∧
    apaMaySuspend ⟨2020, 3, 1⟩ (some ⟨2026, 6, 3⟩) ⟨2026, 10, 1⟩ = false := by decide

/-- Licence of 1 January 2015: the operator has until 13 February 2026 to ask for the review. -/
example :
    apaMustDeclareLapse ⟨2015, 1, 1⟩ none ⟨2025, 9, 1⟩ = false ∧
    apaMustDeclareLapse ⟨2015, 1, 1⟩ none ⟨2026, 2, 13⟩ = false ∧
    apaMustDeclareLapse ⟨2015, 1, 1⟩ none ⟨2026, 2, 14⟩ = true ∧
    apaMustDeclareLapse ⟨2015, 1, 1⟩ (some ⟨2026, 2, 13⟩) ⟨2026, 3, 1⟩ = false := by decide

/-- Outside the transitional regime, once the lapse window is open the suspension window is open too
(the request deadline lies six months before the end of the term). -/
theorem lapse_implies_suspend (e today : Date) (ht : transitionalLicence e = false)
    (h : (reviewRequestDeadline e).key < (reviewTerm e).key) :
    apaMustDeclareLapse e none today = true → apaMaySuspend e none today = true := by
  intro hl
  simp only [apaMustDeclareLapse, Bool.and_eq_true, decide_eq_true_eq] at hl
  have h3 : (reviewTerm e).key < today.key := hl.2
  simp only [apaMaySuspend, ht, reviewRequestInTime, Bool.not_false, Bool.true_and,
    decide_eq_true_eq]
  show (reviewRequestDeadline e).key < today.key
  omega

end Art19A


/-! ## Art. 22 -/

/-- The two licences of the regime: the environmental licence (LA) and the operating licence (LE) of waste (co)incineration. -/
inductive LicenceKind | LA | LE
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Absence of activity for a reason attributable to the operator makes the licence lapse: after three years or more for the LA, one year or more for the LE (periods in months). -/
def lapsesForInactivity (k : LicenceKind) (attributableToOperator : Bool) (monthsInactive : Nat) : Bool :=
  attributableToOperator &&
    match k with
    | .LA => 36 ≤ monthsInactive
    | .LE => 12 ≤ monthsInactive

/-- Facts for the further lapse cases of art. 22 n.º 2 (the LA). -/
structure LALapseFacts where
  /-- a) the exploitation title or authorisation lapsed. -/
  exploitationTitleLapsed : Bool
  /-- b) the installed capacity fell below the annex I thresholds. -/
  belowAnnexIThresholds : Bool
  /-- c) exclusion from the regime was obtained. -/
  exclusionObtained : Bool
  /-- d) part of an annex I installation was transferred without complying with art. 20 n.º 1 c). -/
  transferWithoutArt20n1c : Bool
  /-- e) the cases of art. 21 n.º 3: the day the operator failed to give the information the APA
  asked for (`none`: no such failure). -/
  art21n3 : Option Date

/-- Art. 21 is revoked, with effects from 1 March 2023 (art. 38 n.º 1 of the same act).

Source: DL 11/2023 [decreto] art. 36 e) (vigor 1900-01-01). -/
def revogacaoArt21 : Date := ⟨2023, 3, 1⟩

/-- The remission to art. 21 n.º 3 only reaches a failure of a day when that article was in force.

Source: DL 127/2013 [decreto] art. 22 n.º 2 e) e n.º 3 (vigor 1900-01-01). -/
def lapseByArt21n3 (failed : Option Date) : Bool :=
  failed.any fun d => decide (d < revogacaoArt21)

/-- Source: DL 127/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The LA also lapses in any of the
cases a) to e). -/
def laLapsesOtherwise (f : LALapseFacts) : Bool :=
  f.exploitationTitleLapsed || f.belowAnnexIThresholds || f.exclusionObtained ||
    f.transferWithoutArt20n1c || lapseByArt21n3 f.art21n3

/-- Source: DL 127/2013 [decreto] art. 22 n.º 3 e 4 (vigor 1900-01-01). Last day to start
exploiting a waste (co)incineration installation: six months from the issue of the LE, or twelve
with the single extension of n.º 4 ("motivo atendível" is an input); it passes from a Sunday or
holiday. -/
def leStartDeadline (issued : Date) (extensionGranted motivoAtendivel : Bool) : Date :=
  passaFim (if extensionGranted && motivoAtendivel then addMonths issued 12
    else addMonths issued 6)

/-- Source: DL 127/2013 [decreto] art. 22 n.º 3 (vigor 1900-01-01). The LE lapses (besides art. 21
n.º 3) when the deadline has passed on `today` and exploitation had not started within it. -/
def leLapsesForNotStarting (issued : Date) (extensionGranted motivoAtendivel : Bool)
    (start : Option Date) (today : Date) : Bool :=
  emFalta (leStartDeadline issued extensionGranted motivoAtendivel) today start

/-- Source: DL 127/2013 [decreto] art. 22 n.º 3 (vigor 1900-01-01). The LE also lapses in the cases
of art. 21 n.º 3 (day of the failure, `art21n3`), and for inactivity (n.º 1 b)). -/
def leLapses (issued : Date) (extensionGranted motivoAtendivel : Bool) (art21n3 : Option Date)
    (start : Option Date) (today : Date) (inactiveAttributable : Bool)
    (monthsInactive : Nat) : Bool :=
  lapseByArt21n3 art21n3 ||
    leLapsesForNotStarting issued extensionGranted motivoAtendivel start today ||
    lapsesForInactivity .LE inactiveAttributable monthsInactive

/-- Source: DL 127/2013 [decreto] art. 22 n.º 5 (vigor 1900-01-01). After lapse, any further exploitation needs a new licence, under the regime for new installations. -/
def newLicenceRequired (lapsed exploitingAfterwards : Bool) : Bool := lapsed && exploitingAfterwards

namespace Art22

/-- The same inactivity (attributable to the operator) lapses the LE before the LA: for 12 to 35 months only the LE lapses. -/
theorem le_lapses_before_la (m : Nat) (h1 : 12 ≤ m) (h2 : m < 36) :
    lapsesForInactivity .LE true m = true ∧ lapsesForInactivity .LA true m = false := by
  simp only [lapsesForInactivity, Bool.true_and, decide_eq_true_eq, decide_eq_false_iff_not]
  omega

/-- If the lapse for inactivity applies to the LA, it applies to the LE: the LE rule is the stricter. -/
theorem la_lapse_implies_le_lapse (b : Bool) (m : Nat) :
    lapsesForInactivity .LA b m = true → lapsesForInactivity .LE b m = true := by
  cases b <;> simp [lapsesForInactivity] <;> omega

/-- **Finding.** Art. 22 n.os 2 e) and 3 still send to art. 21 n.º 3, revoked by DL 11/2023: a
failure from the day the revocation took effect lapses neither the LA nor the LE. -/
theorem art21n3_without_target (d : Date) (h : revogacaoArt21 ≤ d) :
    laLapsesOtherwise ⟨false, false, false, false, some d⟩ = false ∧
      ∀ issued extended motivo start today inactive months,
        leLapses issued extended motivo (some d) start today inactive months =
          leLapses issued extended motivo none start today inactive months := by
  have h' : revogacaoArt21.key ≤ d.key := h
  have : ¬ d < revogacaoArt21 := fun hd => by
    have : d.key < revogacaoArt21.key := hd
    omega
  have gone : lapseByArt21n3 (some d) = false := by simp [lapseByArt21n3, this]
  refine ⟨by simp [laLapsesOtherwise, gone], fun _ _ _ _ _ _ _ => ?_⟩
  unfold leLapses
  rw [gone]
  rfl

/-- LE of 8 September 2025: six months end on Sunday, 8 March 2026, so on the 9th. An LE of 5
January 2026 with a start foreseen for 1 September has not lapsed in February. -/
example : leStartDeadline ⟨2025, 9, 8⟩ false false = ⟨2026, 3, 9⟩ ∧
    leLapsesForNotStarting ⟨2026, 1, 5⟩ false false (some ⟨2026, 9, 1⟩) ⟨2026, 2, 1⟩ = false ∧
    leLapsesForNotStarting ⟨2026, 1, 5⟩ false false (some ⟨2026, 9, 1⟩) ⟨2026, 9, 1⟩ = true := by
  decide +kernel

/-- Without the "motivo atendível" the extension is ineffective, whatever the APA granted. -/
theorem no_reason_no_extension (issued : Date) :
    leStartDeadline issued true false = leStartDeadline issued false false := by
  simp [leStartDeadline]

end Art22

/-! ## Art. 28 -/

/-- Outcome of the opinion required by art. 28 n.º 1. -/
inductive OpinionState | favourable | unfavourable | pending
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 28 n.º 3 (vigor 1900-01-01). The opinion is due within 20
working days of the request; silence equals a favourable opinion once they have passed.
`issued = some (day, favourable)`; one dated after `today` or after the period does not count. -/
def opinionState (requested today : Date) (issued : Option (Date × Bool)) : OpinionState :=
  let deadline := fimDiasUteis requested 20
  match issued.filter fun p => decide (p.1 ≤ deadline) && decide (p.1 ≤ today) with
  | some (_, fav) => if fav then .favourable else .unfavourable
  | none => if deadline < today then .favourable else .pending

namespace Art28

/-- An opinion can only be unfavourable if it was issued within the period. -/
theorem unfavourable_only_if_in_time (requested today : Date) (issued : Option (Date × Bool))
    (h : opinionState requested today issued = .unfavourable) :
    ∃ d, issued = some (d, false) ∧ d ≤ fimDiasUteis requested 20 := by
  cases issued with
  | none =>
    simp [opinionState, Option.filter] at h
    split at h <;> simp at h
  | some p =>
    obtain ⟨d, f⟩ := p
    by_cases hc : d ≤ fimDiasUteis requested 20 ∧ d ≤ today
    · cases f
      · exact ⟨d, rfl, hc.1⟩
      · simp [opinionState, Option.filter, hc.1, hc.2] at h
    · have : (decide (d ≤ fimDiasUteis requested 20) && decide (d ≤ today)) = false := by
        simpa using hc
      simp [opinionState, Option.filter, this] at h
      split at h <;> simp at h

/-- Requested on 2 March 2026, the 20 working days end on the 30th: an unfavourable opinion of the
31st does not count. -/
example : [30, 31].map (fun d => opinionState ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩
      (some (⟨2026, 3, 31⟩, false))) = [.pending, .favourable] := by
  decide +kernel

end Art28

/-! ## Art. 29 -/

/-- Source: DL 127/2013 [decreto] art. 29 n.º 2 (vigor 1900-01-01). An LA of an installation for which exclusion was requested lapses when the EC issues a favourable decision on the exclusion. -/
def laLapsesOnExclusion (hasLA favourableDecisionIssued : Bool) : Bool := hasLA && favourableDecisionIssued

/-- Source: DL 127/2013 [decreto] art. 29 n.º 3 e 4 (vigor 1900-01-01). The APA gives its binding
opinion on the exclusion within 15 working days of receiving the file from the EC, not counting the
days on which clarifications asked of the operator are pending. -/
def exclusionOpinionOnTime (received done : Date) (requests : List Clarification) : Bool :=
  withinClarified 15 received requests done

/-- Source: DL 127/2013 [decreto] art. 29 n.º 6 (vigor 1900-01-01). If the opinion of n.º 3 is not
communicated within the period, the request is tacitly granted under art. 23, once the period has
passed on `today`; a later communication does not undo it. -/
def exclusionTacitlyGranted (received today : Date) (requests : List Clarification)
    (communicated : Option Date) : Bool :=
  !exclusionOpinionOnTime received today requests &&
    !(communicated.any fun c => exclusionOpinionOnTime received c requests)

/-- Before day `day` there was a working day on which the 15 days of art. 29 n.º 3 had already
passed. -/
def exclusionNoticeDayRun (received day : Date) (requests : List Clarification) : Bool :=
  decide (0 < uteisEntre (fun d => calendario.biz d &&
    !exclusionOpinionOnTime received (Date.ofDays d) requests) received.toDays (day.toDays - 1))

/-- Source: DL 4/2015 [anexo] art. 130 n.º 2 (vigor 2023-02-11). The tacit grant by the general
rule: no notice dispatched up to the first working day after the end of the period. -/
def exclusionTacitlyGrantedCpa130 (received today : Date) (requests : List Clarification)
    (dispatched : Option Date) : Bool :=
  exclusionNoticeDayRun received today requests &&
    dispatched.all fun c => exclusionNoticeDayRun received c requests

/-- Source: DL 127/2013 [decreto] art. 29 n.º 8 (vigor 1900-01-01). The EC reports the result of the
annual verification of an excluded installation's nominal capacity to the APA within 10 days. -/
def annualVerificationReportOnTime (verification sent : Date) : Bool :=
  decide (sent ≤ fimDoPrazo verification 10)

/-- Source: DL 127/2013 [decreto] art. 29 n.º 9 (vigor 1900-01-01). The EC revokes the exclusion when the installation exceeds the capacity for which the operator was authorised (and informs the APA, IGAMAOT and ASAE). -/
def mustRevokeExclusion (actualCapacity authorisedCapacity : Nat) : Bool := authorisedCapacity < actualCapacity

/-- Source: DL 127/2013 [decreto] art. 29 n.º 10 (vigor 1900-01-01). The operator must apply for an LA when the exclusion is revoked or a change brings the installation under the regime again. -/
def mustApplyForLA (exclusionRevoked changeBringsUnderRegime : Bool) : Bool := exclusionRevoked || changeBringsUnderRegime

namespace Art29

/-- An opinion communicated within the period excludes the tacit grant, whenever one looks. -/
theorem no_tacit_grant_in_time (received today c : Date) (requests : List Clarification)
    (h : exclusionOpinionOnTime received c requests = true) :
    exclusionTacitlyGranted received today requests (some c) = false := by
  simp [exclusionTacitlyGranted, h]

/-- A late opinion does not undo the tacit grant. -/
theorem late_opinion_keeps_tacit_grant (received today c : Date)
    (requests : List Clarification)
    (h : exclusionOpinionOnTime received c requests = false) :
    exclusionTacitlyGranted received today requests (some c) =
      exclusionTacitlyGranted received today requests none := by
  simp [exclusionTacitlyGranted, h]

/-- File received on 2 March 2026: tacit grant from the 24th. Clarifications asked on the 24th and
awaited until 7 April do not reopen the period, and an opinion of 27 April changes nothing. -/
example : [23, 24].map (fun d => exclusionTacitlyGranted ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ [] none) =
      [false, true] ∧
    exclusionTacitlyGranted ⟨2026, 3, 2⟩ ⟨2026, 4, 8⟩
      [⟨⟨2026, 3, 24⟩, some ⟨2026, 4, 7⟩⟩] none = true ∧
    exclusionTacitlyGranted ⟨2026, 3, 2⟩ ⟨2026, 4, 28⟩ [] (some ⟨2026, 4, 27⟩) = true := by
  decide +kernel

/-- The two rules on the notice differ: for a file received on 2 March 2026, one of 24 March is late
for art. 23 and in time under CPA art. 130 n.º 2. -/
theorem notice_readings_differ :
    exclusionTacitlyGranted ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ [] (some ⟨2026, 3, 24⟩) = true ∧
    [24, 25].map (fun d => exclusionTacitlyGrantedCpa130 ⟨2026, 3, 2⟩ ⟨2026, 4, 1⟩ []
      (some ⟨2026, 3, d⟩)) = [false, true] := by
  decide +kernel

/-- Verification on 2 April 2026: the ten days end on Sunday the 12th and pass to the 13th; with
Good Friday, ten working days would end on the 17th. -/
example : [13, 14].map (fun d =>
    annualVerificationReportOnTime ⟨2026, 4, 2⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-- An installation using exactly its authorised capacity does not lose the exclusion. -/
theorem at_limit_not_revoked (c : Nat) : mustRevokeExclusion c c = false := by
  simp [mustRevokeExclusion]

end Art29

/-! ## Art. 30 -/

/-- Source: DL 127/2013 [decreto] art. 30 n.º 4 (vigor 1900-01-01). A VLE in an LA, in normal
operation, must not exceed the BAT-associated emission level of the BAT conclusions, for the same
period (or shorter periods) and the same reference conditions. The derogation of n.º 6 is
`derogationAllowed`, not part of this test. -/
def vleRespectsBatAel (vle batAel : Nat) (samePeriodOrShorter sameReferenceConditions : Bool) :
    Bool :=
  samePeriodOrShorter && sameReferenceConditions && vle ≤ batAel

/-- Source: DL 127/2013 [decreto] art. 30 n.º 5 (vigor 1900-01-01). Without BAT-associated levels in the conclusions, the VLE must guarantee the best environmental performance the installation can reach in normal operation (a judgment, input). -/
def vleBestPerformance (guaranteesBestAttainablePerformance : Bool) : Bool := guaranteesBestAttainablePerformance

/-- Grounds of art. 30 n.º 6 for a less strict VLE. -/
structure Derogation where
  /-- no significant pollution is caused. -/
  noSignificantPollution : Bool
  /-- a high level of protection of the environment as a whole is reached. -/
  highProtection : Bool
  /-- the operator showed that BAT levels mean disproportionately high costs compared with the environmental benefit. -/
  disproportionateCostsShown : Bool
  /-- a) geographical location or local environmental conditions. -/
  locationGround : Bool
  /-- b) technical characteristics of the installation. -/
  technicalGround : Bool

/-- Source: DL 127/2013 [decreto] art. 30 n.º 6 (vigor 1900-01-01). The APA may set less strict VLE if there is no significant pollution, a high level of protection, and the operator shows disproportionate costs due to a) location or b) technical characteristics. -/
def derogationAllowed (d : Derogation) : Bool :=
  d.noSignificantPollution && d.highProtection && d.disproportionateCostsShown && (d.locationGround || d.technicalGround)

/-- Source: DL 127/2013 [decreto] art. 30 n.º 8 (vigor 1900-01-01). A derogated VLE cannot exceed the VLE of the annexes where they apply (`none` = no annex VLE applies). -/
def derogatedVleWithinAnnex (derogatedVle : Nat) (annexVle : Option Nat) : Bool :=
  match annexVle with
  | some a => derogatedVle ≤ a
  | none => true

/-- Source: DL 127/2013 [decreto] art. 30 n.º 11 (vigor 1900-01-01). Where possible, the monitoring method has a detection limit of at most 10 % of the VLE in the LA (same unit; `possible` is a judgment). -/
def detectionLimitOk (possible : Bool) (detectionLimit vle : Nat) : Bool :=
  !possible || detectionLimit * 10 ≤ vle

/-- Medium monitored under art. 30 n.º 12. -/
inductive Medium | groundwater | soil
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 30 n.º 12 (vigor 1900-01-01). The next monitoring of
groundwater or soil comes at the latest 5 or 10 years after the previous one (read as a maximum
interval), unless the periodicity rests on a systematic analysis of contamination risks, then set
under n.º 10 (not decided here, `true`). -/
def monitoringIntervalOk (m : Medium) (basedOnRiskAnalysis : Bool) (previous next : Date) : Bool :=
  basedOnRiskAnalysis ||
    match m with
    | .groundwater => decide (next ≤ addMonths previous 60)
    | .soil => decide (next ≤ addMonths previous 120)

namespace Art30

/-- A derogation needs both a ground and the disproportionate cost: location or technical ground alone is not enough. -/
theorem ground_alone_not_enough (d : Derogation) (h : d.disproportionateCostsShown = false) :
    derogationAllowed d = false := by
  simp [derogationAllowed, h]

/-- Where the annex sets a VLE, the derogated VLE under n.º 6 stays at or below it, hence no looser than the annex. -/
theorem derogation_capped (v a : Nat) (h : derogatedVleWithinAnnex v (some a) = true) : v ≤ a := by
  simpa [derogatedVleWithinAnnex] using h

/-- Past five years and up to ten, a monitoring is in time for soil only. -/
theorem soil_longer_than_groundwater (previous next : Date)
    (h1 : addMonths previous 60 < next) (h2 : next ≤ addMonths previous 120) :
    monitoringIntervalOk .soil false previous next = true ∧
      monitoringIntervalOk .groundwater false previous next = false := by
  simp only [monitoringIntervalOk, Bool.false_or, decide_eq_true_eq, decide_eq_false_iff_not]
  refine ⟨h2, fun h => ?_⟩
  have : next.key ≤ (addMonths previous 60).key := h
  have : (addMonths previous 60).key < next.key := h1
  omega

/-- Groundwater monitored on 10 January 2020: 10 January 2025 completes the five years; 10 October
2025 is too late. -/
example : monitoringIntervalOk .groundwater false ⟨2020, 1, 10⟩ ⟨2025, 1, 10⟩ = true ∧
    monitoringIntervalOk .groundwater false ⟨2020, 1, 10⟩ ⟨2025, 10, 10⟩ = false := by
  decide

end Art30

/-! ## Art. 35 -/

/-- What the LA request carries (art. 35 n.º 1), one flag per alínea: `true` when the element is in the form. -/
structure LARequest where
  a_description : Bool
  b_technicalOfficer : Bool
  c_rawMaterials : Bool
  d_emissionSources : Bool
  /-- e) site description. -/
  e_siteState : Bool
  /-- e) and, when applicable, the base report (art. 42 n.º 2). -/
  e_baseReport : Bool
  f_drawingsDigital : Bool
  g_emissionsAndValues : Bool
  h_technologyAndBat : Bool
  i_wasteMeasures : Bool
  j_art7Measures : Bool
  k_monitoring : Bool
  l_alternatives : Bool
  /-- m) destination of livestock effluents and carcasses, if applicable. -/
  m_livestock : Bool
  n_nonTechnicalSummary : Bool
  /-- o) data for the TEGEE, if requested at the same time (art. 24). -/
  o_tegee : Bool
  /-- p) data for the OGR and water-resource decisions, if requested at the same time (arts. 28 and 25). -/
  p_ogrWater : Bool
  /-- q) express mention of delivery of the EIA/RECAPE with DIA, the location opinion request or the safety report, if the AIA or RPAG procedure runs at the same time. -/
  q_aiaRpagMention : Bool

/-- Which of the conditional alíneas apply to the case. -/
structure LARequestCase where
  baseReportApplicable : Bool
  livestockApplicable : Bool
  tegeeSimultaneous : Bool
  ogrWaterSimultaneous : Bool
  aiaOrRpagSimultaneous : Bool

/-- Source: DL 127/2013 [decreto] art. 35 n.º 1 (vigor 1900-01-01). The request is complete when the unconditional elements a) to d), f) to l) and n) are present and the conditional ones (e base report, m, o, p, q) are present whenever they apply. -/
def requestComplete (r : LARequest) (c : LARequestCase) : Bool :=
  r.a_description && r.b_technicalOfficer && r.c_rawMaterials && r.d_emissionSources && r.e_siteState &&
  r.f_drawingsDigital && r.g_emissionsAndValues && r.h_technologyAndBat && r.i_wasteMeasures && r.j_art7Measures &&
  r.k_monitoring && r.l_alternatives && r.n_nonTechnicalSummary &&
  (!c.baseReportApplicable || r.e_baseReport) &&
  (!c.livestockApplicable || r.m_livestock) && (!c.tegeeSimultaneous || r.o_tegee) &&
  (!c.ogrWaterSimultaneous || r.p_ogrWater) && (!c.aiaOrRpagSimultaneous || r.q_aiaRpagMention)

/-- Source: DL 127/2013 [decreto] art. 35 n.º 4 (vigor 1900-01-01). The EC sends the request to the
APA within three working days of receiving the form, unless another law sets a different period
(`otherLegalPeriod`, counted the same way). -/
def ecSendsOnTime (otherLegalPeriod : Option Nat) (received sent : Date) : Bool :=
  decide (sent ≤ fimDiasUteis received (otherLegalPeriod.getD 3))

/-- Source: DL 127/2013 [decreto] art. 35 n.º 6 (vigor 1900-01-01). Any alteration under art. 19 to an installation holding a standardized LA obliges the operator to send the information of n.º 1. -/
def mustSendN1Info (standardizedLA alterationUnderArt19 : Bool) : Bool := standardizedLA && alterationUnderArt19

/-! ## Art. 37 -/

/-- The APA's choices in art. 37 n.º 1. -/
inductive FirstLook | conferenceCall | askForRectification | rejectLiminarly
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 37 n.º 1 (vigor 2023-02-11). The APA checks the instruction
and decides within 15 working days of the request; n.º 3 does not suspend them. -/
def firstLookOnTime (requested decided : Date) : Bool :=
  decide (decided ≤ fimDiasUteis requested 15)

/-- Facts for art. 37 n.º 1 c). -/
structure LiminarFacts where
  /-- i) a project subject to AIA, in the execution-project phase. -/
  aiaExecutionPhase : Bool
  validDIA : Bool
  aiaProcedureOrVerificationRunning : Bool
  /-- ii) a project subject to AIA in the previous-study or preliminary-project phase. -/
  aiaEarlyPhase : Bool
  conformityDecisionOfExecutionProject : Bool
  tacitDeferralPeriodElapsed : Bool
  /-- iii) an AIA project without a decision dispensing the procedure (judgment, not decided here). -/
  aiaWithoutDispensation : Bool
  /-- iv) a project under the RPAG. -/
  rpag : Bool
  locationOpinionOrSafetyReportApproved : Bool
  mentionsSimultaneousRpag : Bool
  /-- v) VLE proposed differ from BAT-associated levels without cost-effectiveness analysis. -/
  vleDissonantWithoutAnalysis : Bool
  /-- vi) non-BAT technique proposed without justification. -/
  nonBatWithoutJustification : Bool
  /-- vii) deficient instruction that cannot be remedied. -/
  irremediableDeficiency : Bool

/-- Source: DL 127/2013 [decreto] art. 37 n.º 1 c) i) (vigor 2023-02-11). Default reading: rejection when the project in execution phase has neither a valid DIA nor a running AIA or conformity procedure. -/
def liminarI (f : LiminarFacts) : Bool :=
  f.aiaExecutionPhase && !f.validDIA && !f.aiaProcedureOrVerificationRunning

/-- Source: DL 127/2013 [decreto] art. 37 n.º 1 c) i) (vigor 2023-02-11). Literal reading of "sem DIA válida ou não se encontrando a decorrer": rejection when either is missing. -/
def liminarILiteral (f : LiminarFacts) : Bool :=
  f.aiaExecutionPhase && (!f.validDIA || !f.aiaProcedureOrVerificationRunning)

/-- Source: DL 127/2013 [decreto] art. 37 n.º 1 c) ii) (vigor 2023-02-11). Default reading: rejection when the early-phase project has neither the conformity decision, nor a running verification, nor the lapse of the tacit-deferral period. -/
def liminarII (f : LiminarFacts) : Bool :=
  f.aiaEarlyPhase && !f.conformityDecisionOfExecutionProject && !f.aiaProcedureOrVerificationRunning && !f.tacitDeferralPeriodElapsed

/-- Source: DL 127/2013 [decreto] art. 37 n.º 1 c) iv) (vigor 2023-02-11). Literal reading: a project under the RPAG is rejected when the location opinion or safety-report approval has not been issued, or when the request mentions that the RPAG procedure runs simultaneously. -/
def liminarIV (f : LiminarFacts) : Bool :=
  f.rpag && (!f.locationOpinionOrSafetyReportApproved || f.mentionsSimultaneousRpag)

/-- Source: DL 127/2013 [decreto] art. 37 n.º 1 c) (vigor 2023-02-11). The request is rejected liminarly in any of the cases i) to vii) (default readings of i) and ii)). -/
def liminarRejection (f : LiminarFacts) : Bool :=
  liminarI f || liminarII f || f.aiaWithoutDispensation || liminarIV f || f.vleDissonantWithoutAnalysis ||
    f.nonBatWithoutJustification || f.irremediableDeficiency

/-- Source: DL 127/2013 [decreto] art. 37 n.º 3 (vigor 2023-02-11). Working days of the period to
decide on the LA (art. 40) run after `start` and up to `upTo`: it is suspended from a request for
elements until the APA receives them all. -/
def decisionDaysRun (start upTo : Date) (requests : List Clarification) : Nat :=
  uteisEntre (fun d => calendario.biz d && !suspendedOn requests d) start.toDays upTo.toDays

/-- Source: DL 127/2013 [decreto] art. 37 n.º 2 (vigor 2023-02-11). The operator had 45 working days
after the request for rectification to answer, and on `today` they have passed without it. -/
def rectificationMissed (asked today : Date) (answered : Option Date) : Bool :=
  emFalta (fimDiasUteis asked 45) today answered

/-- Source: DL 127/2013 [decreto] art. 37 n.º 4 (vigor 2023-02-11). The APA rejects within five
working days of the filing of the additional elements. -/
def apaRejectionOnTime (filed rejected : Date) : Bool :=
  decide (rejected ≤ fimDiasUteis filed 5)

/-- Where the request stands after the request for rectification. -/
inductive AfterRectification | pending | rejected | technicalEvaluation
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 37 n.º 4 e 5 (vigor 2023-02-11). Elements filed on `filed`:
rejected if non-conformity remains and the APA rejected within the five days; without such a
rejection the request goes to technical evaluation and public consultation once they pass. -/
def afterAdditionalElements (filed today : Date) (rejection : Option Date)
    (nonConformityRemains : Bool) : AfterRectification :=
  if nonConformityRemains && rejection.any (fun r =>
      decide (filed ≤ r) && decide (r ≤ today) && apaRejectionOnTime filed r) then .rejected
  else if fimDiasUteis filed 5 < today then .technicalEvaluation
  else .pending

/-- Source: DL 127/2013 [decreto] art. 37 n.º 2 e 5 (vigor 2023-02-11). No answer within the 45 days
leads to liminar rejection; an answer in time opens the five days of n.º 4. -/
def afterRectification (asked today : Date) (answered rejection : Option Date)
    (nonConformityRemains : Bool) : AfterRectification :=
  if rectificationMissed asked today answered then .rejected
  else match answered.filter fun f => decide (f ≤ today) with
    | some f => afterAdditionalElements f today rejection nonConformityRemains
    | none => .pending

namespace Art37

/-- The default and literal readings of c) i) differ: valid DIA but no running procedure is rejected only on the literal reading. -/
theorem liminarI_readings_differ :
    ∃ f : LiminarFacts, liminarI f = false ∧ liminarILiteral f = true :=
  ⟨⟨true, true, false, false, false, false, false, false, false, false, false, false, false⟩, by decide, by decide⟩

/-- Where the default reading rejects, the literal reading rejects too: the literal is strictly the wider rule. -/
theorem liminarI_implies_literal (f : LiminarFacts) : liminarI f = true → liminarILiteral f = true := by
  unfold liminarI liminarILiteral
  cases f.aiaExecutionPhase <;> cases f.validDIA <;> cases f.aiaProcedureOrVerificationRunning <;> simp

/-- Finding, in the wording only: c) iv) as printed rejects every request that makes the mention
asked for by art. 35 n.º 1 q). It is not the effect of the law, since arts. 36 n.º 3 and 40 n.º 4
let the two procedures run at the same time. -/
theorem rpag_simultaneous_rejected_literal (f : LiminarFacts) (h1 : f.rpag = true)
    (h2 : f.mentionsSimultaneousRpag = true) :
    liminarRejection f = true := by
  simp [liminarRejection, liminarIV, h1, h2]

/-- Unlike the RPAG mention, a simultaneous AIA procedure can save the request (c) i), default reading). -/
theorem aia_simultaneous_not_rejected_by_i (f : LiminarFacts) (h : f.aiaProcedureOrVerificationRunning = true) :
    liminarI f = false := by
  simp [liminarI, h]

/-- A rejection after the five days does not undo the passage to technical evaluation. -/
theorem late_rejection_ignored (filed today r : Date) (nonConformityRemains : Bool)
    (h : apaRejectionOnTime filed r = false) :
    afterAdditionalElements filed today (some r) nonConformityRemains =
      afterAdditionalElements filed today none nonConformityRemains := by
  simp [afterAdditionalElements, h]

/-- Rectification asked on 2 March 2026 and answered on the 16th: with no decision, the request is
pending on the 19th and has moved on by the 24th; a rejection of the 23rd is in time. -/
example : [19, 24].map (fun d => afterRectification ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩
      (some ⟨2026, 3, 16⟩) none true) = [.pending, .technicalEvaluation] ∧
    [23, 24].map (fun d => afterRectification ⟨2026, 3, 2⟩ ⟨2026, 3, 25⟩
      (some ⟨2026, 3, 16⟩) (some ⟨2026, 3, d⟩) true) = [.rejected, .technicalEvaluation] := by
  decide +kernel

/-- With no answer, the 45 working days end on 6 May. The 15 days of the first look end on 23
March; of the period of art. 40, eleven working days of March are suspended by n.º 3. -/
example : [6, 7].map (fun d =>
      afterRectification ⟨2026, 3, 2⟩ ⟨2026, 5, d⟩ none none true) = [.pending, .rejected] ∧
    [23, 24].map (fun d => firstLookOnTime ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩) = [true, false] ∧
    decisionDaysRun ⟨2026, 3, 2⟩ ⟨2026, 3, 31⟩
      [⟨⟨2026, 3, 9⟩, some ⟨2026, 3, 23⟩⟩] = 10 := by
  decide +kernel

/-- A complete (no ground) request is never rejected liminarly. -/
theorem clean_request_not_rejected (f : LiminarFacts)
    (h1 : f.aiaExecutionPhase = false) (h2 : f.aiaEarlyPhase = false) (h3 : f.aiaWithoutDispensation = false)
    (h4 : f.rpag = false) (h5 : f.vleDissonantWithoutAnalysis = false) (h6 : f.nonBatWithoutJustification = false)
    (h7 : f.irremediableDeficiency = false) : liminarRejection f = false := by
  simp [liminarRejection, liminarI, liminarII, liminarIV, h1, h2, h3, h4, h5, h6, h7]

end Art37

end Law.Acts.DL_127_2013.P001
