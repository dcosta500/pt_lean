import Law.Common

/-!
# DL 15/1993 (drugs): authorisations, circulation, pharmacists, criminal frames, consumption, treatment

## Articles formalized
4 (competent authority, 30-day opinion, one-year cap on generic authorisations), 8 (maintenance and lapse),
9 (revocation, suspension up to six months), 10 (return/transfer of stocks after revocation), 11 (regime for
tables V and VI, withdrawal for failure to report), 13 (travellers), 16 (pharmacists), 21, 22, 24, 25, 26, 27, 28, 29,
30, 32, 34 (penalty frames, aggravation, attenuation, expulsion/closure), 36-A (deadline for the Ministério Público),
39 (destination of forfeited goods), 40 (consumption), 43 (medical examination), 47 (reports on treatment).

## Modelling choices and readings
* Prison terms are in months (1 year = 12), fines in days of multa. "Até X" has lower bound 0: the statute states no
  lower bound in these articles (the general minimum of the Código Penal is outside the text).
* Tables I to VI are a coarse enumeration `Table`; art. 13 needs the sub-letters and uses `(number, letter)` pairs.
* Facts the statute leaves to judgment ("ilicitude consideravelmente diminuída", "medidas adequadas",
  "grave risco", "se for caso disso") are Boolean inputs.
* Art. 21: table IV gets the n.º 4 frame (1 to 5 years) for every conduct of n.os 1 to 3; n.º 2 literally speaks of the
  substances "referidas no número anterior" (tables I to III), so this is a reading: n.º 4 is taken as the specific rule
  for table IV. Tables V and VI are not covered by art. 21 (`none`).
* Art. 22 requires the agent to know ("sabendo") the use; the frames of n.º 3 apply to the holder of an authorisation.
* Art. 24: "aumentadas de um quarto nos seus limites mínimo e máximo" is `min + min/4`, `max + max/4`; it is exact because
  every frame of arts. 21 and 22 is a multiple of 4 months (`art21_22_frames_divisible_by_four`). Art. 24 aggravates only
  arts. 21 and 22, not the attenuated frame of art. 25 (not stated; not modelled).
* Art. 27 n.º 1: "as penas previstas nos artigos 21.º, n.os 2 e 4, e 25.º": table I-III gets the n.º 2 frame, table IV the
  n.º 4 frame, and the art. 25 frame applies when the illicit is considerably diminished; tables V and VI are outside
  the substances "aí indicadas" (a reading: prescriptions concern tables I to IV).
* Art. 29 n.º 3: the increase of one third is applied to prison and to the fine maximum.
* Art. 30 n.º 4: "não mediando entre elas período superior a um ano" is `second ≤ first + 1 year` by date key (a seizure
  of 29 February is compared with the same calendar day one year later).
* Deadlines counted in calendar days; periods in months are added by calendar month with the day clamped to the month length.
  Art. 8 n.º 1: the 60 days run from the event (death, replacement, change of firm). Art. 10 n.º 2: the 30 days run from the
  last of the listed events that occurred (publication, communication of the confirming ministerial order, final
  judgment); the text does not say what happens if several occur. Art. 43 n.º 3: the 30 days run from the order for the
  examination. Art. 47 n.º 1: three months from the previous report (or from the beginning of the treatment).
* Art. 16 n.º 3: "tiverem decorrido 10 dias sobre a data de emissão": a prescription filled 10 or more days after issue
  is not valid (so the tenth day after issue is already too late).
* Art. 40 n.º 4: the outcome depends on the phase (inquérito: arquivamento; instrução: não pronúncia; julgamento: absolvição).
* Art. 39 n.º 1 shares are computed exactly in units of 10⁻⁵ cent (`Law.scaled`).

## Findings
None.

## Left out
Art. 4 n.os 5 and 7, art. 8 n.º 2 only as Boolean, art. 9 n.º 3 (publication), art. 10 n.º 3 beyond the Boolean for
sale/destruction, art. 11 n.os 3 to 5, 7 and 8, art. 30 n.º 5 reduced to a Boolean, art. 34 n.º 4 only as a predicate,
art. 36-A n.os 1, 2, 4, 5 (judgment of the court), art. 39 n.º 2 only as a Boolean, art. 43 n.os 4 to 6 (clinical/procedural),
art. 47 n.os 2 and 3. Art. 50 is triaged.
-/

namespace Law.Acts.DL_15_1993.P001

open Law

/-! ## Helpers -/

/-- Add `k` calendar months to a date, clamping the day to the length of the resulting month. -/
def addMonths (d : Date) (k : Nat) : Date :=
  let t := d.y * 12 + (d.m - 1) + k
  let y := t / 12
  let m := t % 12 + 1
  ⟨y, m, min d.d (Date.daysInMonth y m)⟩

/-- The tables annexed to the decree-law (coarse, without sub-letters). -/
inductive Table | t1 | t2 | t3 | t4 | t5 | t6
  deriving DecidableEq, Repr

/-- Tables I to III. -/
def Table.isI_III : Table → Bool
  | .t1 | .t2 | .t3 => true
  | _ => false

/-- A penalty frame: prison in months, optional alternative fine (`fineAlt`) with an optional maximum in days. -/
structure Sanction where
  prisonMin : Nat
  prisonMax : Nat
  fineAlt : Bool := false
  fineMaxDays : Option Nat := none
  deriving DecidableEq, Repr

/-- Increase of one quarter of the minimum and maximum limits (art. 24). -/
def Sanction.plusQuarter (s : Sanction) : Sanction :=
  { s with prisonMin := s.prisonMin + s.prisonMin / 4, prisonMax := s.prisonMax + s.prisonMax / 4 }

/-- Increase of one third of the minimum and maximum limits (art. 29 n.º 3). -/
def Sanction.plusThird (s : Sanction) : Sanction :=
  { s with prisonMin := s.prisonMin + s.prisonMin / 3, prisonMax := s.prisonMax + s.prisonMax / 3,
           fineMaxDays := s.fineMaxDays.map (fun d => d + d / 3) }

/-- Convenience: prison between `a` and `b` years. -/
def yrs (a b : Nat) : Sanction := { prisonMin := 12 * a, prisonMax := 12 * b }

/-! ## Art. 4 -/

/-- Authorities named in art. 4. -/
inductive Authority | infarmed | dgce | dgi
  deriving DecidableEq, Repr

/-- What is to be decided under art. 4 n.os 1 to 3. -/
inductive Matter
  /-- conditioning and authorising the activities of art. 2 n.º 4 for tables I to IV -/
  | activitiesTablesI_IV
  /-- import declaration and export authorisation for tables V and VI -/
  | importExportTablesV_VI
  /-- authorising production and manufacture of tables V and VI -/
  | productionTablesV_VI
  deriving DecidableEq, Repr

/-- Source: DL 15/1993 [decreto] art. 4 n.º 1 (vigor 1993-02-21). Competent authority at national level for the activities of tables I to IV
(INFARMED's predecessor, the Instituto Nacional da Farmácia e do Medicamento). Also encodes n.os 2 and 3 for tables V and VI
(Direcção-Geral do Comércio Externo; Direcção-Geral da Indústria). -/
def competentAuthority : Matter → Authority
  | .activitiesTablesI_IV => .infarmed
  | .importExportTablesV_VI => .dgce
  | .productionTablesV_VI => .dgi

/-- Source: DL 15/1993 [decreto] art. 4 n.º 4 (vigor 1993-02-21). Before assessing any request the Instituto sends a copy to the Gabinete de
Combate à Droga, which has 30 days from the sending to give its opinion (last day returned). -/
def gcdOpinionDeadline (copySent : Date) : Date := copySent.addDays 30

/-- Source: DL 15/1993 [decreto] art. 4 n.º 4 (vigor 1993-02-21). The Instituto may assess a request only after the copy was sent. -/
def mayAssessRequest (copySent : Bool) : Bool := copySent

/-- Source: DL 15/1993 [decreto] art. 4 n.º 5 (vigor 1993-02-21). A hierarchical appeal against the authorisation has merely devolutive effect
(the authorisation is not suspended). -/
def hierarchicalAppealSuspends : Bool := false

/-- Source: DL 15/1993 [decreto] art. 4 n.º 6 (vigor 1993-02-21). A generic authorisation granted on `start` cannot last beyond one year
(extensions are possible, each generic authorisation period being measured separately). -/
def genericAuthorisationWithinLimit (start stop : Date) : Bool :=
  decide (stop ≤ addMonths start 12)

/-! ## Art. 8 -/

/-- Source: DL 15/1993 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Last day to apply to maintain the authorisation after the death, replacement of the
holder or change of firm: 60 days after the event. -/
def maintenanceRequestDeadline (event : Date) : Date := event.addDays 60

/-- Source: DL 15/1993 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Maintenance depends on moral and professional suitability. -/
def maintenanceAllowed (moralSuitable professionalSuitable : Bool) : Bool :=
  moralSuitable && professionalSuitable

/-- Source: DL 15/1993 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The authorisation lapses on cessation of activity or, in the cases of n.º 1
(`eventOccurred`), if maintenance was not requested within the deadline (`requestedOn = none` or later than the deadline). -/
def authorisationLapses (activityCeased eventOccurred : Bool) (event : Date) (requestedOn : Option Date) : Bool :=
  activityCeased ||
  (eventOccurred &&
    match requestedOn with
    | none => true
    | some r => decide (maintenanceRequestDeadline event < r))

/-- A request made on the last day is in time (the lapse needs a request strictly after day 60). -/
theorem request_on_last_day_in_time (event : Date) :
    authorisationLapses false true event (some (maintenanceRequestDeadline event)) = false := by
  simp only [authorisationLapses, Bool.false_or, Bool.true_and, decide_eq_false_iff_not]
  intro h; exact Nat.lt_irrefl _ h

/-! ## Art. 9 -/

/-- Source: DL 15/1993 [decreto] art. 9 n.º 1 (vigor 1900-01-01). The Instituto must revoke as soon as the requirements for the grant cease to be met. -/
def mustRevoke (requirementsStillMet : Bool) : Bool := !requirementsStillMet

/-- Source: DL 15/1993 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Revocation or suspension may take place on a technical accident, theft,
deterioration or other irregularity that may create significant risk (`significantRisk`), or non-compliance by the holder. -/
def mayRevokeOrSuspend (significantRisk nonCompliance : Bool) : Bool := significantRisk || nonCompliance

/-- Source: DL 15/1993 [decreto] art. 9 n.º 2 (vigor 1900-01-01). A suspension ordered on `start` lasts at most six months. -/
def suspensionWithinLimit (start stop : Date) : Bool :=
  decide (stop ≤ addMonths start 6)

/-! ## Art. 10 -/

/-- Dates relevant to the 30-day period of art. 10 n.º 2. -/
structure RevocationEvents where
  published : Date
  confirmationCommunicated : Option Date := none
  finalJudgment : Option Date := none

/-- The starting point: the last of the events that occurred (publication of the revocation, communication of the confirming
ministerial order, final confirming judgment). -/
def RevocationEvents.start (e : RevocationEvents) : Date :=
  let a := match e.confirmationCommunicated with
    | some c => if e.published < c then c else e.published
    | none => e.published
  match e.finalJudgment with
  | some j => if a < j then j else a
  | none => a

/-- Source: DL 15/1993 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Last day to request return or transfer of the stocks: 30 days after the start. -/
def returnRequestDeadline (e : RevocationEvents) : Date := e.start.addDays 30

/-- Source: DL 15/1993 [decreto] art. 10 n.º 3 (vigor 1900-01-01). During the period the president may order sale or destruction if there is a risk of deterioration or
of illicit entry into the market. -/
def maySellOrDestroy (deteriorationRisk illicitEntryRisk : Bool) : Bool := deteriorationRisk || illicitEntryRisk

/-- Source: DL 15/1993 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The Instituto may authorise return or transfer of stocks of tables I to IV only on
request of the interested party (and, per n.º 2, within the deadline). -/
def returnAuthorisable (requested : Bool) (requestDate : Date) (e : RevocationEvents) (tableIsI_IV : Bool) : Bool :=
  requested && tableIsI_IV && decide (requestDate ≤ returnRequestDeadline e)

/-- The starting point is never before the publication: later events only postpone the deadline. -/
theorem revocation_start_not_before_publication (e : RevocationEvents) : e.published ≤ e.start := by
  unfold RevocationEvents.start
  have key : ∀ a b : Date, a ≤ (if a < b then b else a) := by
    intro a b; split
    · next h => exact Nat.le_of_lt h
    · exact Nat.le_refl _
  have key2 : ∀ a b : Date, a ≤ (if a < b then b else a) := key
  cases hc : e.confirmationCommunicated <;> cases hj : e.finalJudgment <;> simp only []
  · exact Nat.le_refl _
  · exact key _ _
  · next c =>
    exact key _ _
  · next c j =>
    exact Nat.le_trans (key _ _) (key _ _)

/-! ## Art. 11 -/

/-- Operations on tables V and VI in art. 11 n.º 1. -/
inductive Operation | import_ | placeOnMarket | export_
  deriving DecidableEq, Repr

/-- Control regimes in art. 11 n.º 1. -/
inductive Regime | priorStatisticalSurveillance | licensing
  deriving DecidableEq, Repr

/-- Source: DL 15/1993 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Import and placing on the market of tables V and VI: prior statistical surveillance;
export: licensing. -/
def regimeTablesV_VI : Operation → Regime
  | .import_ | .placeOnMarket => .priorStatisticalSurveillance
  | .export_ => .licensing

/-- Source: DL 15/1993 [decreto] art. 11 n.º 2 (vigor 1900-01-01). With indications that import or export is for illicit production, the supervising/licensing entities
must immediately inform the investigating authority. -/
def mustInformInvestigationAuthority (indications : Bool) : Bool := indications

/-- Source: DL 15/1993 [decreto] art. 11 n.º 6 (vigor 1900-01-01). The licence may be withdrawn or the authorisation revoked for a licensed operator who learned of
suspicious orders or operations and, being able to, did not inform the authorities. -/
def mayWithdrawForNotReporting (learnedOfSuspicious couldInform informed : Bool) : Bool :=
  learnedOfSuspicious && couldInform && !informed

/-! ## Art. 13 -/

/-- A table reference with an optional sub-letter, e.g. `(1, some 'A')` is table I-A. -/
abbrev TableRef := Nat × Option Char

/-- Source: DL 15/1993 [decreto] art. 13 (vigor 2023-03-04). Tables whose substances a person crossing the border may carry for personal use: I-A, I-C, II-B, II-C, III
and IV (III and IV in whole). -/
def travellerTableAllowed : TableRef → Bool
  | (1, some 'A') | (1, some 'C') | (2, some 'B') | (2, some 'C') => true
  | (3, _) | (4, _) => true
  | _ => false

/-- Source: DL 15/1993 [decreto] art. 13 (vigor 2023-03-04). Carrying is allowed if the table is listed, the quantity does not exceed what is necessary for 30 days of treatment
(`daily` per day) and a medical document justifying the need is presented. -/
def mayCarryAcrossBorder (tbl : TableRef) (quantity daily : Nat) (medicalDocument : Bool) : Bool :=
  travellerTableAllowed tbl && decide (quantity ≤ 30 * daily) && medicalDocument

/-! ## Art. 16 -/

/-- Source: DL 15/1993 [decreto] art. 16 n.º 1 (vigor 2009-05-12). Only the pharmacist, or whoever substitutes during absence or impediment, may fill prescriptions for tables I and II. -/
def mayFillPrescription (isPharmacist substitutesAbsentPharmacist : Bool) : Bool :=
  isPharmacist || substitutesAbsentPharmacist

/-- Source: DL 15/1993 [decreto] art. 16 n.º 3 (vigor 2009-05-12). A prescription cannot be filled once 10 days have elapsed since issue, nor more than once. -/
def prescriptionFillable (issued today : Date) (timesAlreadyFilled : Nat) : Bool :=
  decide (issued.toDays ≤ today.toDays) && decide (today.toDays - issued.toDays < 10) && decide (timesAlreadyFilled = 0)

/-- Source: DL 15/1993 [decreto] art. 16 n.º 2 (vigor 2009-05-12). The pharmacist must refuse prescriptions that do not meet the conditions of the previous article. -/
def mustRefusePrescription (meetsPreviousArticle : Bool) : Bool := !meetsPreviousArticle

/-- Source: DL 15/1993 [decreto] art. 16 n.º 4 (vigor 2009-05-12). Pharmacies keep prescriptions on file for a period not exceeding five years. -/
def archiveRetentionOk (years : Nat) : Bool := decide (years ≤ 5)

/-- Reading check: ten days after issue (in day count) is already too late. -/
theorem prescription_day10_too_late (d t : Date) (h : t.toDays = d.toDays + 10) :
    prescriptionFillable d t 0 = false := by
  simp [prescriptionFillable, h]

/-! ## Art. 21 -/

/-- Conducts of art. 21 n.os 1 to 3. -/
inductive Art21Conduct
  /-- n.º 1: acting without authorisation -/
  | unauthorised
  /-- n.º 2: acting against an authorisation, illicitly supplying or placing on the market -/
  | againstAuthorisation
  /-- n.º 3: growing, producing or manufacturing something other than what the authorisation title lists -/
  | beyondTitle
  deriving DecidableEq, Repr

/-- Source: DL 15/1993 [decreto] art. 21 (vigor 1900-01-01). Penalty frame: n.º 1 tables I-III 4 to 12 years; n.os 2 and 3 tables I-III 5 to 15 years; n.º 4 table IV 1 to 5 years. Tables V and VI: not covered. -/
def art21Sanction (t : Table) (c : Art21Conduct) : Option Sanction :=
  match t with
  | .t4 => some (yrs 1 5)
  | .t1 | .t2 | .t3 =>
    match c with
    | .unauthorised => some (yrs 4 12)
    | .againstAuthorisation | .beyondTitle => some (yrs 5 15)
  | .t5 | .t6 => none

/-! ## Art. 22 -/

/-- Conducts of art. 22: n.º 1 (manufacture, import, export, transport, distribution) or n.º 2 (detention). -/
inductive Art22Conduct | manufactureOrTrade | detention
  deriving DecidableEq, Repr

/-- Source: DL 15/1993 [decreto] art. 22 (vigor 1900-01-01). Precursors (tables V and VI), requires knowledge of the illicit use. Without authorisation: n.º 1 2 to 10 years,
n.º 2 1 to 5 years. Holder of an authorisation (n.º 3): 3 to 12 and 2 to 8 years. -/
def art22Sanction (t : Table) (c : Art22Conduct) (holderOfAuthorisation knowsIllicitUse : Bool) : Option Sanction :=
  if (t = .t5 || t = .t6) && knowsIllicitUse then
    match c, holderOfAuthorisation with
    | .manufactureOrTrade, false => some (yrs 2 10)
    | .detention, false => some (yrs 1 5)
    | .manufactureOrTrade, true => some (yrs 3 12)
    | .detention, true => some (yrs 2 8)
  else none

/-! ## Art. 24 -/

/-- Aggravating circumstances of art. 24, a) to l) (there is no k). -/
structure Art24 where
  a : Bool := false
  b : Bool := false
  c : Bool := false
  d : Bool := false
  e : Bool := false
  f : Bool := false
  g : Bool := false
  h : Bool := false
  i : Bool := false
  j : Bool := false
  l : Bool := false

/-- Source: DL 15/1993 [decreto] art. 24 (vigor 2004-04-01). Some circumstance of a) to l) occurs. -/
def Art24.any (x : Art24) : Bool :=
  x.a || x.b || x.c || x.d || x.e || x.f || x.g || x.h || x.i || x.j || x.l

/-- Source: DL 15/1993 [decreto] art. 24 (vigor 2004-04-01). The penalties of arts. 21 and 22 are increased by one quarter in minimum and maximum if any circumstance occurs. -/
def art24Apply (x : Art24) (s : Option Sanction) : Option Sanction :=
  if x.any then s.map Sanction.plusQuarter else s

/-- Every base frame of arts. 21 and 22 is a multiple of 4 months, so the quarter is exact. -/
theorem art21_22_frames_divisible_by_four :
    (∀ t c, ∀ s, art21Sanction t c = some s → s.prisonMin % 4 = 0 ∧ s.prisonMax % 4 = 0) ∧
    (∀ t c h k, ∀ s, art22Sanction t c h k = some s → s.prisonMin % 4 = 0 ∧ s.prisonMax % 4 = 0) := by
  constructor
  · intro t c s h
    cases t <;> cases c <;> simp [art21Sanction, yrs] at h <;> subst h <;> simp
  · intro t c h k s hs
    cases t <;> cases c <;> cases h <;> cases k <;> simp [art22Sanction, yrs] at hs <;> subst hs <;> simp

/-- The aggravated unauthorised trafficking frame of tables I-III (60 to 180 months) is exactly the base frame of n.º 2: an aggravated n.º 1 offender
is punished like a base n.º 2 offender. -/
theorem aggravated_n1_equals_base_n2 :
    art24Apply { a := true } (art21Sanction .t1 .unauthorised) = art21Sanction .t1 .againstAuthorisation := by
  decide

/-- Highest possible prison term under arts. 21, 22 and 24 together is 225 months (18 years 9 months), within 25 years. -/
theorem art24_max_bound (x : Art24) (t c) (s : Sanction) (h : art24Apply x (art21Sanction t c) = some s) :
    s.prisonMax ≤ 225 := by
  cases t <;> cases c <;> cases hx : x.any <;> simp [art24Apply, hx, art21Sanction, yrs, Sanction.plusQuarter] at h <;>
    subst h <;> simp

/-! ## Art. 25 -/

/-- Source: DL 15/1993 [decreto] art. 25 (vigor 1993-02-21). Considerably diminished illicit: tables I-III, V, VI 1 to 5 years; table IV prison up to 2 years or fine up to 240 days. -/
def art25Sanction (t : Table) : Sanction :=
  match t with
  | .t4 => { prisonMin := 0, prisonMax := 24, fineAlt := true, fineMaxDays := some 240 }
  | _ => yrs 1 5

/-- The attenuated frame for tables I-III equals the ordinary frame of art. 21 n.º 4 (table IV): a case of reduced illicit with tables I-III is punished exactly as an ordinary table IV case. -/
theorem art25_I_III_equals_art21_n4 : some (art25Sanction .t1) = art21Sanction .t4 .unauthorised := by decide

/-! ## Art. 26 -/

/-- Facts for art. 26. -/
structure TraffickerConsumer where
  /-- an art. 21 conduct was committed -/
  art21Act : Bool
  /-- the exclusive purpose was to obtain substances for personal use -/
  exclusivePersonalUse : Bool
  /-- quantity held and average individual daily consumption, in the same unit -/
  held : Nat
  dailyConsumption : Nat

/-- Source: DL 15/1993 [decreto] art. 26 n.º 3 (vigor 1900-01-01). The quantity exceeds that necessary for the average individual consumption during five days. -/
def TraffickerConsumer.exceedsFiveDays (x : TraffickerConsumer) : Bool :=
  decide (x.held > 5 * x.dailyConsumption)

/-- Source: DL 15/1993 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Applies if the agent's exclusive purpose is personal use, subject to the five-day cap of n.º 3. -/
def TraffickerConsumer.applies (x : TraffickerConsumer) : Bool :=
  x.art21Act && x.exclusivePersonalUse && !x.exceedsFiveDays

/-- Source: DL 15/1993 [decreto] art. 26 n.º 1 (vigor 1900-01-01). Penalty: tables I-III prison up to 3 years or fine; table IV prison up to 1 year or fine up to 120 days. Tables V and VI: art. 21 does not cover them. -/
def art26Sanction (t : Table) : Option Sanction :=
  match t with
  | .t1 | .t2 | .t3 => some { prisonMin := 0, prisonMax := 36, fineAlt := true }
  | .t4 => some { prisonMin := 0, prisonMax := 12, fineAlt := true, fineMaxDays := some 120 }
  | _ => none

/-- Source: DL 15/1993 [decreto] art. 26 n.º 2 (vigor 1900-01-01). The attempt is punishable. -/
def art26AttemptPunishable : Bool := true

/-! ## Art. 27 -/

/-- Source: DL 15/1993 [decreto] art. 27 n.os 1 and 2 (vigor 1993-02-21). Doctor, pharmacist or substitute acting for a non-therapeutic purpose: frame of art. 21 n.º 2 (tables I-III) or n.º 4 (table IV), or art. 25 if the illicit is
considerably diminished. Tables V and VI are not covered. -/
def art27Sanction (t : Table) (diminishedIllicit : Bool) : Option Sanction :=
  match t with
  | .t5 | .t6 => none
  | _ => if diminishedIllicit then some (art25Sanction t) else art21Sanction t .againstAuthorisation

/-- Source: DL 15/1993 [decreto] art. 27 n.º 3 (vigor 1993-02-21). On conviction under n.os 1 or 2 the court notifies the Ordem dos Médicos or Ordem dos Farmacêuticos. -/
def art27MustNotifyOrder (convictedN1orN2 : Bool) : Bool := convictedN1orN2

/-- Source: DL 15/1993 [decreto] art. 27 n.º 4 (vigor 1993-02-21). Delivering to a manifestly mentally ill person or a minor in breach of the rule: prison up to 1 year or fine up to 120 days. -/
def art27n4Sanction : Sanction := { prisonMin := 0, prisonMax := 12, fineAlt := true, fineMaxDays := some 120 }

/-- Source: DL 15/1993 [decreto] art. 27 n.º 5 (vigor 1993-02-21). The attempt is punishable. -/
def art27AttemptPunishable : Bool := true

/-! ## Art. 28 -/

/-- Roles in a criminal association. -/
inductive Role | promoter | collaborator | leader
  deriving DecidableEq, Repr

/-- Source: DL 15/1993 [decreto] art. 28 (vigor 2020-09-01). Association: promoting/founding/financing 10 to 25 years; collaborating/adhering/supporting 5 to 15; leading 12 to 25.
n.º 4: if its purpose is the conduct of art. 368-A n.os 3 to 5 of the Penal Code or receiving, promoter and leader 2 to 10 years, collaborator 1 to 8. -/
def art28Sanction (r : Role) (moneyLaunderingOrReceivingPurpose : Bool) : Sanction :=
  if moneyLaunderingOrReceivingPurpose then
    match r with
    | .promoter | .leader => yrs 2 10
    | .collaborator => yrs 1 8
  else
    match r with
    | .promoter => yrs 10 25
    | .collaborator => yrs 5 15
    | .leader => yrs 12 25

/-- The reduced frame of n.º 4 is lower in minimum and maximum than the ordinary one for every role. -/
theorem art28_reduced_lower (r : Role) :
    (art28Sanction r true).prisonMax < (art28Sanction r false).prisonMax ∧
    (art28Sanction r true).prisonMin < (art28Sanction r false).prisonMin := by
  cases r <;> decide

/-- Under n.º 4 the promoter and the leader have the same frame: the statute's distinction (10 vs 12 years minimum) disappears. -/
theorem art28_n4_promoter_leader_same : art28Sanction .promoter true = art28Sanction .leader true := by decide

/-! ## Art. 29 -/

/-- Source: DL 15/1993 [decreto] art. 29 n.os 1 and 2 (vigor 1900-01-01). Inciting use: tables I-III prison up to 3 years or fine; table IV prison up to 1 year or fine up to 120 days. -/
def art29Base (t : Table) : Option Sanction :=
  match t with
  | .t1 | .t2 | .t3 => some { prisonMin := 0, prisonMax := 36, fineAlt := true }
  | .t4 => some { prisonMin := 0, prisonMax := 12, fineAlt := true, fineMaxDays := some 120 }
  | _ => none

/-- Source: DL 15/1993 [decreto] art. 29 n.º 3 (vigor 1900-01-01). Limits increased by one third if (a) the victim is a minor, mentally impaired or in the agent's care, or (b) circumstances d), e) or h) of art. 24 occur. -/
def art29Sanction (t : Table) (victimVulnerable : Bool) (c : Art24) : Option Sanction :=
  if victimVulnerable || c.d || c.e || c.h then (art29Base t).map Sanction.plusThird else art29Base t

/-- The one-third increase is exact for the base frames (36, 12 and 120 are multiples of 3). -/
theorem art29_increase_values :
    art29Sanction .t4 true {} = some { prisonMin := 0, prisonMax := 16, fineAlt := true, fineMaxDays := some 160 } := by decide

/-! ## Art. 30 -/

/-- Source: DL 15/1993 [decreto] art. 30 n.º 1 (vigor 2011-01-01). Owner, manager or operator of an establishment who consents to its use for trafficking or illicit use of tables I-IV: 1 to 8 years. -/
def art30n1Sanction : Sanction := yrs 1 8

/-- Source: DL 15/1993 [decreto] art. 30 n.º 2 (vigor 2011-01-01). A person having at their disposal a building, closed premises or vehicle who consents to its habitual use for trafficking or illicit use: 1 to 5 years. -/
def art30n2Sanction : Sanction := yrs 1 5

/-- Source: DL 15/1993 [decreto] art. 30 n.º 4 (vigor 2011-01-01). The n.º 3 offence requires two seizures notified to the agent, with no more than one year between them. -/
def seizuresQualify (first second : Date) (bothNotified : Bool) : Bool :=
  bothNotified && decide (first ≤ second) && decide (second ≤ ⟨first.y + 1, first.m, first.d⟩)

/-- Source: DL 15/1993 [decreto] art. 30 n.º 3 (vigor 2011-01-01). After the notified seizures the agent who does not take adequate measures: prison up to 5 years. `adequateMeasuresTaken` is a judgment. -/
def art30n3Offence (first second : Date) (bothNotified adequateMeasuresTaken : Bool) : Bool :=
  seizuresQualify first second bothNotified && !adequateMeasuresTaken

/-- Source: DL 15/1993 [decreto] art. 30 n.º 3 (vigor 2011-01-01). Frame of n.º 3: prison up to 5 years. -/
def art30n3Sanction : Sanction := { prisonMin := 0, prisonMax := 60 }

/-- Source: DL 15/1993 [decreto] art. 30 n.º 5 (vigor 2011-01-01). When the conditions of n.os 3 and 4 hold, the investigating authority informs the administrative authority which decides on closure. -/
def mustInformAdministrativeAuthority (n3n4Hold : Bool) : Bool := n3n4Hold

/-- Two seizures more than a year apart do not qualify. -/
theorem seizures_too_far_apart : seizuresQualify ⟨2020, 5, 1⟩ ⟨2021, 5, 2⟩ true = false := by decide

/-! ## Art. 32 -/

/-- Source: DL 15/1993 [decreto] art. 32 (vigor 1900-01-01). Abandoning a syringe or instrument used for illicit consumption in a public/open/common-use place, creating danger to life or physical integrity: prison up to 1 year or fine up to 120 days,
only if no more serious penalty applies under another provision. -/
def art32Sanction (inPlace createsDanger moreSeriousPenaltyApplies : Bool) : Option Sanction :=
  if inPlace && createsDanger && !moreSeriousPenaltyApplies then
    some { prisonMin := 0, prisonMax := 12, fineAlt := true, fineMaxDays := some 120 }
  else none

/-! ## Art. 34 -/

/-- Source: DL 15/1993 [decreto] art. 34 n.º 1 (vigor 1900-01-01). A convicted foreign defendant may be expelled for no more than 10 years (in months). -/
def expulsionOk (convictedUnderDecree isForeigner : Bool) (months : Nat) : Bool :=
  convictedUnderDecree && isForeigner && decide (months ≤ 120)

/-- Source: DL 15/1993 [decreto] art. 34 n.º 2 (vigor 1900-01-01). On conviction under art. 30 the closure of the place may be decreed for 1 to 5 years (months 12 to 60). -/
def closureOk (convictedUnderArt30 : Bool) (months : Nat) : Bool :=
  convictedUnderArt30 && decide (12 ≤ months) && decide (months ≤ 60)

/-- Source: DL 15/1993 [decreto] art. 34 n.º 3 (vigor 1900-01-01). Closure already served (judicially or administratively) is taken into account: the remainder to serve. -/
def closureRemaining (sentenced served : Nat) : Nat := sentenced - served

/-- Source: DL 15/1993 [decreto] art. 34 n.º 4 (vigor 1900-01-01). If the defendant is acquitted, an administratively ordered closure ceases immediately. -/
def administrativeClosureContinues (acquitted : Bool) : Bool := !acquitted

/-- The remainder never exceeds the sentence and is zero once the served period reaches it. -/
theorem closureRemaining_le (s p : Nat) : closureRemaining s p ≤ s := by
  unfold closureRemaining; omega

/-! ## Art. 36-A -/

/-- Source: DL 15/1993 [decreto] art. 36-A n.º 3 (vigor 1900-01-01). The Ministério Público has 10 days from notification to oppose the third party's application (last day returned). -/
def thirdPartyOppositionDeadline (notified : Date) : Date := notified.addDays 10

/-! ## Art. 39 -/

/-- Source: DL 15/1993 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Shares of the forfeited proceeds: 30 % to the drug-policy coordinating body, 50 % to the Ministry of Health, 20 % to Justice bodies; each in units of 10⁻⁵ cent. -/
def forfeitureShares (amount : Cents) : Int × Int × Int :=
  (scaled amount 30000, scaled amount 50000, scaled amount 20000)

/-- Source: DL 15/1993 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Sale of motor vehicles needs prior consent of the Direcção-Geral do Património do Estado. -/
def vehicleSaleAllowed (priorConsent : Bool) : Bool := priorConsent

/-- Source: DL 15/1993 [decreto] art. 39 n.º 3 (vigor 1900-01-01). Goods that by nature could be used for other offences are not sold. -/
def mayBeSold (couldServeOtherOffences : Bool) : Bool := !couldServeOtherOffences

/-- Source: DL 15/1993 [decreto] art. 39 n.º 3 (vigor 1900-01-01). Such goods must be destroyed if they have no forensic, scientific or teaching interest. -/
def mustBeDestroyed (couldServeOtherOffences hasInterest : Bool) : Bool := couldServeOtherOffences && !hasInterest

/-- Source: DL 15/1993 [decreto] art. 39 n.º 4 (vigor 1900-01-01). Absent an international convention, goods seized at a foreign State's request are shared half-half (units of 10⁻⁵ cent): requesting State's share. -/
def foreignStateShare (amount : Cents) : Int := scaled amount 50000

/-- The three shares add up to the whole amount (100 %): nothing is left undistributed. -/
theorem forfeiture_shares_complete (a : Cents) :
    (forfeitureShares a).1 + (forfeitureShares a).2.1 + (forfeitureShares a).2.2 = scaled a 100000 := by
  simp [forfeitureShares, scaled]; omega

/-! ## Art. 40 -/

/-- Source: DL 15/1993 [decreto] art. 40 n.º 1 (vigor 2023-10-01). Cultivation for own consumption (tables I-IV): prison up to 3 months or fine up to 30 days. -/
def art40n1Sanction : Sanction := { prisonMin := 0, prisonMax := 3, fineAlt := true, fineMaxDays := some 30 }

/-- Source: DL 15/1993 [decreto] art. 40 n.º 2 (vigor 2023-10-01). Acquisition and detention for own consumption is a contraordenação, not a crime. -/
def acquisitionForOwnUseIsCrime : Bool := false

/-- Source: DL 15/1993 [decreto] art. 40 n.º 3 (vigor 2023-10-01). A quantity exceeding the average individual consumption over 10 days is an indication that the purpose may not be consumption. -/
def exceedsTenDaysIndicium (held dailyConsumption : Nat) : Bool := decide (held > 10 * dailyConsumption)

/-- Phases of the criminal proceedings. -/
inductive Phase | inquiry | instruction | trial
  deriving DecidableEq, Repr

/-- Outcomes of art. 40 n.º 4. -/
inductive Outcome40 | archive | notIndict | acquit
  deriving DecidableEq, Repr

/-- Source: DL 15/1993 [decreto] art. 40 n.º 4 (vigor 2023-10-01). If the quantity exceeds ten days but exclusive personal use is shown, the judicial authority orders, per phase, archiving, non-indictment or
acquittal, plus referral to the commission for dissuasion of drug addiction. -/
def art40n4Outcome (phase : Phase) : Outcome40 :=
  match phase with
  | .inquiry => .archive
  | .instruction => .notIndict
  | .trial => .acquit

/-- Source: DL 15/1993 [decreto] art. 40 n.º 4 (vigor 2023-10-01). The n.º 4 route applies when the quantity exceeds ten days and exclusive personal use is demonstrated. -/
def art40n4Applies (held dailyConsumption : Nat) (exclusivelyOwnUseDemonstrated : Bool) : Bool :=
  exceedsTenDaysIndicium held dailyConsumption && exclusivelyOwnUseDemonstrated

/-- Source: DL 15/1993 [decreto] art. 40 n.º 5 (vigor 2023-10-01). In the n.º 1 case the agent may be dispensed from penalty (a power, not a duty). -/
def mayDispensePenalty (isN1Case : Bool) : Bool := isN1Case

/-- Art. 26 n.º 3 uses a five-day cap and art. 40 n.º 3 a ten-day indicium: a quantity of six days of consumption removes art. 26 from the scope of
exclusive personal use but is not yet an indicium under art. 40 n.º 3. (The provisions have different subjects: art. 21 acts versus plain possession.) -/
theorem five_ten_day_thresholds_differ :
    ({ art21Act := true, exclusivePersonalUse := true, held := 6, dailyConsumption := 1 } : TraffickerConsumer).applies = false ∧
    exceedsTenDaysIndicium 6 1 = false := by decide

/-! ## Art. 43 -/

/-- Source: DL 15/1993 [decreto] art. 43 n.º 1 (vigor 1900-01-01). The Ministério Público of the comarca of residence may order a medical examination if there are indications of a habitual consumer
who puts their health at grave risk or shows social dangerousness. -/
def mayOrderExamination (indicationsOfHabitualUse graveRisk socialDangerousness : Bool) : Bool :=
  indicationsOfHabitualUse && (graveRisk || socialDangerousness)

/-- Who may request the examination (n.º 2). -/
inductive Requester | publicProsecutor | legalRepresentative | spouse | healthAuthority | policeAuthority | other
  deriving DecidableEq, Repr

/-- Source: DL 15/1993 [decreto] art. 43 n.º 2 (vigor 1900-01-01). The examination is on the initiative of the Ministério Público or at the request of the legal representative, spouse, health or police authority. -/
def mayRequestExamination : Requester → Bool
  | .other => false
  | _ => true

/-- Source: DL 15/1993 [decreto] art. 43 n.º 3 (vigor 1900-01-01). The examination takes place within no more than 30 days (counted from the order). -/
def examinationDeadline (ordered : Date) : Date := ordered.addDays 30

/-- Source: DL 15/1993 [decreto] art. 43 n.º 5 (vigor 1900-01-01). If the examination concludes there is drug dependence, the prosecutor proposes voluntary treatment. -/
def mustProposeTreatment (concludedDependent : Bool) : Bool := concludedDependent

/-- Source: DL 15/1993 [decreto] art. 43 n.º 6 (vigor 1900-01-01). On unjustified interruption or refusal of treatment, the prosecutor notifies the Instituto de Reinserção Social. -/
def mustNotifyReintegrationInstitute (interruptedWithoutJustification refused : Bool) : Bool :=
  interruptedWithoutJustification || refused

/-! ## Art. 47 -/

/-- Source: DL 15/1993 [decreto] art. 47 n.º 1 (vigor 1900-01-01). While treatment is part of a pending court case, the doctor or establishment reports every three months, unless another period (in months) was fixed. -/
def nextReportDue (previous : Date) (fixedMonths : Option Nat) : Date :=
  addMonths previous (fixedMonths.getD 3)

/-- Source: DL 15/1993 [decreto] art. 47 n.º 1 (vigor 1900-01-01). A report is overdue on `today` if it was due before today and not sent. -/
def reportOverdue (previous today : Date) (fixedMonths : Option Nat) (sent : Bool) : Bool :=
  !sent && decide (nextReportDue previous fixedMonths < today)

/-- Source: DL 15/1993 [decreto] art. 47 n.º 4 (vigor 1900-01-01). The decree-law prevails over the closed-ward internment rules of the mental health statutes. -/
def drugRulesPrevailOverMentalHealth : Bool := true

end Law.Acts.DL_15_1993.P001
