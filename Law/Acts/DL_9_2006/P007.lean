import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Ambiente

/-!
# DL 9/2006 — Regulamento da Actividade de Observação de Cetáceos (Portugal Continental), batch 007

## Articles formalized
* [decreto] art. 2 (transitional 60-day window to apply for the art. 10 authorization), with
  [decreto] art. 3 (entry into force the day after publication) read for the start date.
* [anexo] art. 7 (observation: 30-minute cap, ≤ 3 knots within 30 m, withdrawal astern, ≤ 3
  platforms within 100 m, 60º sector, radio coordination by the first platform).
* [anexo] art. 10 (tourist-operation authorization: 30 working days, cumulative requirements,
  tacit approval), art. 12 (three-year validity, renewal, caducidade).
* [anexo] art. 15 (operator duties, incl. the five-year training gap, January statistics, ≤ 12
  free places a year on 15 days' notice).
* [anexo] art. 16 (scientific observation authorization: 30 working days, file contents a)–h),
  qualified observers), art. 17 (report deadlines), art. 20 (audio-visual authorization, optional
  conditions of n.º 3).
* [anexo] art. 25 n.º 2 (publicity of graves / muito graves convictions when the fine exceeds half
  the abstract maximum).

Triaged: [anexo] art. 27 (reference-only, destination of coimas = Lei 50/2006 art. 73, already in
`Law.Coimas.Ambiente`).

## Modelling choices and readings
* Days are `Law.Date.toDays` numbers; working days use `Law.Prazos.addC` over a caller-supplied
  working-day predicate (e.g. `Law.Prazos.pt.biz`). "até / com a antecedência mínima de 30 dias úteis
  antes da data" is read as: the 30th working day after filing (filing day excluded) falls strictly
  before the intended start date (`atLeast30WorkingDaysBefore`).
* Art. 2: "60 dias contado a partir dessa mesma data" — no counting rule in the text; read as 60
  calendar days, entry day excluded. Publication 2006-01-06 is taken from the DB header of the act;
  so the window closed on 2006-03-08 (`transitional_deadline_2006`). The rule is spent.
* Art. 10 n.º 5: "no prazo previsto no n.º 2" — n.º 2 sets a filing deadline for the applicant, not a
  response period for the ICN. Two readings are encoded (`TacitReading`): (i) the ICN has 30 working
  days from filing; (ii) the ICN has until the intended start date. For a timely request both give an
  authorization by the start date (`tacit_timely_both`); for a late request they differ
  (`tacit_late_readings_differ`). Kept as a note: on timely filings the practical effect is the same.
  A tacit approval is read as requiring a regular application (n.º 3, `formComplete`).
* Art. 12: "três anos" counted with CC art. 279 c) (`Law.Prazos.addMonths`, 36 months per period).
* Art. 15 e): "duas acções de formação consecutivas não pode exceder os cinco anos" = the later
  training date is at most 60 months after the earlier one. f) "em Janeiro de cada ano … relativos
  ao ano anterior" = delivery in January of year `y + 1` for year `y`. g) the operator owes at most
  the remaining of the 12 yearly places, and nothing on less than 15 days' notice.
* Art. 17: a project running from `s` to `e` (both inclusive) has "duração inferior a um ano" when
  the day after `e` is before the first anniversary of `s`. "plurianuais" is encoded under two
  readings: spanning more than one calendar year, or lasting more than one year.
* Art. 25 n.º 2: "ultrapasse metade do montante máximo" = `2 × fine > max`. The maximum is a parameter;
  it is instantiated with the current Lei 50/2006 table (`Law.Coimas.Ambiente.t15`) and, because
  art. 24 cites "Lei n.º 50/2006 … alterada pela Lei n.º 89/2009", also with the 2009 table (`t09`).
* Judgment calls ("sinais de perturbação", safety of the vessel, "riscos significativos", ICN's
  discretion "podem ser concedidas") are Bool inputs.

## Findings
* `annual_project_no_deadline`: depends on the reading. Art. 17 a) sets the report deadline «no caso
  de programas ou projectos plurianuais», and b) sets two months from the end of the project «quando
  este tenha duração inferior a um ano». The case is a project of exactly one year, inside one
  calendar year (2025-01-01 to 2025-12-31).
  - «inferior a um ano» is strict: the project is neither plurianual, in either encoded sense, nor
    shorter than one year, and no deadline applies to its report;
  - b) is the counterpart of «plurianuais» and covers every project that does not exceed one year:
    the deadline is two months. No defect. No theorem encodes this reading.

## Notes (not findings)
* [decreto] art. 2 sanctions late requests with «a sanção prevista na alínea a) do n.º 1 do artigo
  24.º»; in the current art. 24 n.º 1 a) is the art. 5 n.º 3 prohibitions, and operating without
  authorization is n.º 1 c). Both are muito graves, so the sanction is unchanged (the reference
  predates the 2010 rewording of art. 24); and the rule is spent.
* Art. 7 n.º 3 (≤ 3 knots within 30 m) only arises when the cetaceans themselves come closer: active
  approach within 30 m is banned by art. 6 n.º 3 a).
* Art. 16 / art. 20 have no tacit-approval rule, unlike art. 10 n.º 5.
* Art. 25 n.º 2: under the 2015 table a fine at the minimum is never publishable
  (`publicity_never_at_minimum_t15`); under the 2009 table every muito grave fine of a singular
  person is (`publicity_always_mg_sing_t09`).

## Left out
* Art. 16 n.º 3 (the ICN may ask for more information or opinions: no condition) and art. 25 n.os 1
  and 3 (accessory sanctions, provisional seizure), which only point to Lei 50/2006.
-/

namespace Law.Acts.DL_9_2006.P007

open Law Law.Prazos
open Law.Coimas.Ambiente (Grav Who Cul Frame t15 t09)

/-! ## [decreto] art. 2 — transitional window -/

/-- Source: DL 9/2006 [decreto] art. 3 (vigor 1900-01-01). Entry into force "no dia seguinte ao da
sua publicação"; publication 2006-01-06 (DR n.º 5/2006, Série I-A, DB header). -/
def entryIntoForce : Nat := Date.toDays ⟨2006, 1, 6⟩ + 1

/-- Source: DL 9/2006 [decreto] art. 2 (vigor 1900-01-01). Operators active at entry into force must
apply for the art. 10 authorization "no prazo de 60 dias contado a partir dessa mesma data"
(calendar days, entry day excluded). Returns the last day of the window. -/
def transitionalDeadline (entry : Nat) : Nat := entry + 60

/-- Source: DL 9/2006 [decreto] art. 2 (vigor 1900-01-01). An operator active at entry into force
is in breach on day `t` when the window has closed and no request was filed within it; the sanction
is the muito grave class of art. 24 n.º 1 (`transitionalSanction`). -/
def transitionalBreach (entry : Nat) (activeAtEntry : Bool) (requestDay : Option Nat) (t : Nat) :
    Bool :=
  activeAtEntry && decide (transitionalDeadline entry < t) &&
    (match requestDay with
     | some d => decide (transitionalDeadline entry < d)
     | none => true)

/-- Source: DL 9/2006 [decreto] art. 2 (vigor 1900-01-01). "sanção prevista na alínea a) do n.º 1
do artigo 24.º": a muito grave environmental offence. -/
def transitionalSanction : Grav := .mg

theorem transitional_deadline_2006 :
    Date.ofDays (transitionalDeadline entryIntoForce) = ⟨2006, 3, 8⟩ := by decide

/-! ## [anexo] art. 7 — observation -/

/-- State of one platform at a moment of an observation. Speed in tenths of a knot, distances in
metres, time in minutes. -/
structure Obs7 where
  minutesInArea : Nat
  distanceM : Nat
  speedTenthsKnot : Nat
  /-- a speed ≤ 3 knots would endanger the vessel or passengers (n.º 3 exception) -/
  safetyAtRisk : Bool
  /-- the animals show signs of disturbance (art. 3 j)) -/
  disturbed : Bool
  /-- the platform is leaving the approach area from astern of the cetaceans -/
  withdrawingAstern : Bool
  /-- the cetaceans are travelling, and the art. 6 n.º 2 b) rules are respected -/
  travelling : Bool
  art6n2bRespected : Bool
  /-- other platforms present in the approach area (n.º 5) -/
  multiPlatform : Bool
  platformsWithin100m : Nat
  parallelIn60SectorAstern : Bool
  coordinatedByFirst : Bool

/-- Source: DL 9/2006 [anexo] art. 7 n.ºs 1–5 (vigor 1900-01-01). Compliance of a platform:
≤ 30 minutes in the approach area (n.º 1); art. 6 n.º 2 b) when the cetaceans travel (n.º 2);
≤ 3 knots within 30 m unless unsafe (n.º 3); withdrawal astern once the time is spent or on
disturbance (n.º 4); with several platforms: ≤ 3 within 100 m, parallel in a 60º sector astern,
coordinated by radio by the first platform (n.º 5 a)–c)). -/
def compliant7 (o : Obs7) : Bool :=
  decide (o.minutesInArea ≤ 30) &&
  (!o.travelling || o.art6n2bRespected) &&
  (!decide (o.distanceM < 30) || o.safetyAtRisk || decide (o.speedTenthsKnot ≤ 30)) &&
  (!(decide (30 ≤ o.minutesInArea) || o.disturbed) || o.withdrawingAstern) &&
  (!o.multiPlatform ||
    (decide (o.platformsWithin100m ≤ 3) && o.parallelIn60SectorAstern && o.coordinatedByFirst))

/-- Disturbance obliges withdrawal at any time, even before the 30 minutes are spent. -/
theorem art7_disturbance_forces_withdrawal (o : Obs7) (h : compliant7 o = true)
    (hd : o.disturbed = true) : o.withdrawingAstern = true := by
  cases hw : o.withdrawingAstern
  · simp [compliant7, hd, hw] at h
  · rfl

/-- A fourth platform within 100 m is never compliant. -/
theorem art7_fourth_platform (o : Obs7) (hm : o.multiPlatform = true)
    (hp : 4 ≤ o.platformsWithin100m) : compliant7 o = false := by
  have : ¬ o.platformsWithin100m ≤ 3 := by omega
  simp [compliant7, hm, this]

/-! ## [anexo] art. 10 — authorization of tourist operations -/

/-- Source: DL 9/2006 [anexo] art. 10 n.º 2 (vigor 2010-10-01), also art. 16 n.º 2 and art. 20 n.º 2.
"até 30 dias úteis antes da data em que se pretende iniciar a actividade": the 30th working day after
filing falls strictly before the start date. `wd` is the working-day predicate. -/
def atLeast30WorkingDaysBefore (wd : Nat → Bool) (filed start : Nat) : Bool :=
  decide (addC wd filed 30 < start)

/-- Source: DL 9/2006 [anexo] art. 10 n.º 4 (vigor 2010-10-01). Cumulative requirements a)–c); they
make an entity eligible, the grant itself is discretionary ("podem ser concedidas"). -/
structure Req10 where
  licensedAnimationOrMaritimeTourism : Bool
  registeredAtMaritimeDelegation : Bool
  minimumTechnicalStaff : Bool

/-- Source: DL 9/2006 [anexo] art. 10 n.º 4 (vigor 2010-10-01). All of a), b), c). -/
def eligible10 (r : Req10) : Bool :=
  r.licensedAnimationOrMaritimeTourism && r.registeredAtMaritimeDelegation && r.minimumTechnicalStaff

/-- The two readings of "no prazo previsto no n.º 2" in art. 10 n.º 5. -/
inductive TacitReading | icnHas30WorkingDays | untilStartDate

structure App10 where
  filed : Nat
  start : Nat
  /-- electronic form duly filled and documented (n.º 3) -/
  formComplete : Bool
  decisionDay : Option Nat
  granted : Bool

/-- Source: DL 9/2006 [anexo] art. 10 n.º 5 (vigor 2010-10-01). Day on which silence becomes a tacit
approval, under each reading. -/
def tacitDay (r : TacitReading) (wd : Nat → Bool) (a : App10) : Nat :=
  match r with
  | .icnHas30WorkingDays => addC wd a.filed 30
  | .untilStartDate => a.start

/-- Source: DL 9/2006 [anexo] art. 10 n.ºs 1, 3, 5 (vigor 2010-10-01). Authorization held on day `t`:
an express decision within the period governs; otherwise a regular application is tacitly
approved from the tacit day on. -/
def authorized10 (r : TacitReading) (wd : Nat → Bool) (a : App10) (t : Nat) : Bool :=
  match a.decisionDay with
  | some d =>
    if d ≤ tacitDay r wd a then a.granted && decide (d ≤ t)
    else a.formComplete && decide (tacitDay r wd a ≤ t)
  | none => a.formComplete && decide (tacitDay r wd a ≤ t)

/-- A timely, regular request left unanswered gives an authorization by the start date under both
readings. -/
theorem tacit_timely_both (r : TacitReading) (wd : Nat → Bool) (a : App10)
    (ht : atLeast30WorkingDaysBefore wd a.filed a.start = true) (hc : a.formComplete = true)
    (hn : a.decisionDay = none) : authorized10 r wd a a.start = true := by
  simp [atLeast30WorkingDaysBefore] at ht
  cases r <;> simp [authorized10, hn, hc, tacitDay] <;> omega

/-- For a late request left unanswered the readings differ on the start date. -/
theorem tacit_late_readings_differ (wd : Nat → Bool) (a : App10)
    (hl : a.start < addC wd a.filed 30) (hc : a.formComplete = true) (hn : a.decisionDay = none) :
    authorized10 .untilStartDate wd a a.start = true ∧
      authorized10 .icnHas30WorkingDays wd a a.start = false := by
  have : ¬ addC wd a.filed 30 ≤ a.start := by omega
  simp [authorized10, hn, hc, tacitDay, this]

/-! ## [anexo] art. 12 — validity -/

/-- Source: DL 9/2006 [anexo] art. 12 n.º 1 (vigor 2010-10-01). "válida por um prazo de três anos,
renovável por iguais períodos": end of the current period after `renewals` renewals (CC 279 c)). -/
def expiry12 (issue : Date) (renewals : Nat) : Date := addMonths issue (36 * (renewals + 1))

/-- Source: DL 9/2006 [anexo] art. 12 n.º 2 (vigor 2010-10-01). Renewal requires no significant risk
to the cetaceans' welfare and the art. 10 n.º 4 requirements still met. -/
def renewable12 (noSignificantRisk : Bool) (r : Req10) : Bool := noSignificantRisk && eligible10 r

/-- Source: DL 9/2006 [anexo] art. 12 n.ºs 1, 3 (vigor 2010-10-01). Valid on `today` when within the
current three-year period and the art. 10 n.º 4 requirements still hold (otherwise "caduca"). -/
def valid12 (issue : Date) (renewals : Nat) (r : Req10) (today : Date) : Bool :=
  eligible10 r && decide (today < expiry12 issue renewals)

/-- Losing any art. 10 n.º 4 requirement ends the authorization before its term. -/
theorem caducidade12 (issue today : Date) (k : Nat) (r : Req10) (h : eligible10 r = false) :
    valid12 issue k r today = false := by
  simp [valid12, h]

/-! ## [anexo] art. 15 — operator duties -/

/-- Source: DL 9/2006 [anexo] art. 15 e) (vigor 2010-10-01). Two consecutive training actions of a
technician or crew member are at most five years apart. -/
def trainingGapOk (earlier later : Date) : Bool := decide (later ≤ addMonths earlier 60)

/-- Source: DL 9/2006 [anexo] art. 15 f) (vigor 2010-10-01). Statistics for year `y` are delivered
"em Janeiro de cada ano … relativos ao ano anterior". -/
def statisticsTimely (y : Nat) (delivered : Date) : Bool := delivered.y == y + 1 && delivered.m == 1

/-- Source: DL 9/2006 [anexo] art. 15 g) (vigor 2010-10-01). Free places owed to scientific observers:
"em número não superior a doze lugares por ano, sempre que solicitado pelo ICN com 15 dias de
antecedência". `used` = places already given this year. -/
def placesOwed (used requested noticeDays : Nat) : Nat :=
  if 15 ≤ noticeDays then min requested (12 - used) else 0

theorem places_capped (used requested notice : Nat) (h : used ≤ 12) :
    used + placesOwed used requested notice ≤ 12 := by
  unfold placesOwed; split <;> omega

/-- Source: DL 9/2006 [anexo] art. 15 a)–h) (vigor 2010-10-01). The operator's duties in a period;
e), f), g) use the numeric rules above. -/
structure Duties15 where
  authorizationDisplayed : Bool
  speciesInfoGiven : Bool
  regulationCopyAvailable : Bool
  exhibitsOnRequest : Bool
  /-- pairs of consecutive training dates, for all technicians and crew -/
  trainingPairs : List (Date × Date)
  statsYear : Nat
  statsDelivered : Option Date
  placesUsed : Nat
  placesRequested : Nat
  noticeDays : Nat
  placesGiven : Nat
  cooperatesWithInspection : Bool

/-- Source: DL 9/2006 [anexo] art. 15 a)–h) (vigor 2010-10-01). All duties met; a breach is a leve
offence under art. 24 n.º 3 b). -/
def duties15Met (d : Duties15) : Bool :=
  d.authorizationDisplayed && d.speciesInfoGiven && d.regulationCopyAvailable &&
  d.exhibitsOnRequest && d.trainingPairs.all (fun p => trainingGapOk p.1 p.2) &&
  (match d.statsDelivered with
   | some t => statisticsTimely d.statsYear t
   | none => false) &&
  decide (placesOwed d.placesUsed d.placesRequested d.noticeDays ≤ d.placesGiven) &&
  d.cooperatesWithInspection

/-! ## [anexo] arts. 16, 17, 20 — scientific and audio-visual operations -/

/-- Contents a)–h) required by art. 16 n.º 2 and art. 20 n.º 2 (identical lists). -/
structure ProjectFile where
  responsibles : Bool
  humanMeans : Bool
  objectivesMethod : Bool
  targetSpecies : Bool
  placesDurationEffort : Bool
  platformsEquipment : Bool
  contactAndExceptions : Bool
  risksAndSuccess : Bool

def ProjectFile.complete (f : ProjectFile) : Bool :=
  f.responsibles && f.humanMeans && f.objectivesMethod && f.targetSpecies &&
  f.placesDurationEffort && f.platformsEquipment && f.contactAndExceptions && f.risksAndSuccess

/-- Source: DL 9/2006 [anexo] art. 16 n.ºs 1, 2, 4 (vigor 2010-10-01). A scientific-observation
request is regular when filed electronically with the antecedência mínima de 30 dias úteis and items
a)–h); embarked observers must be qualified researchers or students under their responsibility. -/
def sciRequestRegular (wd : Nat → Bool) (filed start : Nat) (electronic : Bool) (f : ProjectFile)
    (observersQualified : Bool) : Bool :=
  electronic && atLeast30WorkingDaysBefore wd filed start && f.complete && observersQualified

/-- Source: DL 9/2006 [anexo] art. 16 n.º 4 (vigor 2010-10-01). "investigadores habilitados ou
estudantes à sua responsabilidade". -/
def observerOk (qualifiedResearcher studentUnderResearcher : Bool) : Bool :=
  qualifiedResearcher || studentUnderResearcher

/-- Source: DL 9/2006 [anexo] art. 20 n.ºs 1–3 (vigor 2010-10-01). An audio-visual operation is
lawful when the request was regular (electronic, ≥ 30 working days, a)–h)), the ICN authorized it,
and any condition the ICN imposed under n.º 3 (independent observer on board, copies of the final
product) is met. -/
def audiovisualLawful (wd : Nat → Bool) (filed start : Nat) (electronic : Bool) (f : ProjectFile)
    (authorized observerImposed observerOnBoard copiesImposed copiesDelivered : Bool) : Bool :=
  electronic && atLeast30WorkingDaysBefore wd filed start && f.complete && authorized &&
  (!observerImposed || observerOnBoard) && (!copiesImposed || copiesDelivered)

/-- Source: DL 9/2006 [anexo] art. 17 b) (vigor 2010-10-01). "duração inferior a um ano": the day
after the last day `e` comes before the first anniversary of the start `s`. -/
def shortProject (s e : Date) : Bool :=
  decide (e.toDays + 1 < (addMonths s 12).toDays)

/-- Source: DL 9/2006 [anexo] art. 17 a) (vigor 2010-10-01). "plurianuais", reading 1: spanning more
than one calendar year. -/
def multiannualCalendar (s e : Date) : Bool := decide (s.y < e.y)

/-- Source: DL 9/2006 [anexo] art. 17 a) (vigor 2010-10-01). "plurianuais", reading 2: lasting more
than one year. -/
def multiannualDuration (s e : Date) : Bool :=
  decide ((addMonths s 12).toDays < e.toDays + 1)

/-- Source: DL 9/2006 [anexo] art. 17 a), b) (vigor 2010-10-01). Report deadlines (day numbers):
a) the end of January of each year after the start, for multiannual projects; b) two months after the
end, for projects shorter than one year. Empty when neither case applies. `multi` is the reading of
"plurianuais". -/
def reportDeadlines (multi : Date → Date → Bool) (s e : Date) : List Nat :=
  (if multi s e then
    (List.range (e.y - s.y + 1)).map (fun i => Date.toDays ⟨s.y + i + 1, 1, 31⟩)
   else []) ++
  (if shortProject s e then [Date.toDays (addMonths e 2)] else [])

/-- Finding that depends on the reading: if «inferior a um ano» is strict, a project of exactly one
year within one calendar year has no report deadline, in either encoded sense of «plurianuais». No
defect if art. 17 b) covers every project that does not exceed one year. -/
theorem annual_project_no_deadline :
    reportDeadlines multiannualCalendar ⟨2025, 1, 1⟩ ⟨2025, 12, 31⟩ = [] ∧
    reportDeadlines multiannualDuration ⟨2025, 1, 1⟩ ⟨2025, 12, 31⟩ = [] := by decide

/-! ## [anexo] art. 25 n.º 2 — publicity -/

/-- Source: DL 9/2006 [anexo] art. 25 n.º 2 (vigor 2010-10-01). Conviction for a grave or muito grave
offence of art. 24 may be published when "a medida concreta da coima aplicada ultrapasse metade do
montante máximo da coima abstractamente aplicável" (cents). -/
def publishable (g : Grav) (fine maxAbstract : Nat) : Bool :=
  g != .leve && decide (maxAbstract < 2 * fine)

theorem publicity_never_leve (fine m : Nat) : publishable .leve fine m = false := by
  simp [publishable]

/-- Under the current Lei 50/2006 table, a fine at the frame minimum is never publishable. -/
theorem publicity_never_at_minimum_t15 :
    ∀ g ∈ [Grav.leve, .grave, .mg], ∀ w ∈ [Who.sing, .col], ∀ c ∈ [Cul.neg, .dolo],
      publishable g (t15 g w c).lo (t15 g w c).hi = false := by decide

/-- Under the 2009 table cited by art. 24, every muito grave fine of a singular person within the
frame is publishable. -/
theorem publicity_always_mg_sing_t09 (c : Cul) (fine : Nat) (h : (t09 .mg .sing c).lo ≤ fine) :
    publishable .mg fine (t09 .mg .sing c).hi = true := by
  cases c <;> simp [t09, publishable] at * <;> omega

end Law.Acts.DL_9_2006.P007
