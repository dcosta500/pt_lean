import Law.Common
import Law.Prazos.Auxiliares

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
* Periods of the procedure (arts. 40, 42 n.º 6, 51 n.º 4, 60, 66, 71 to 74, 76 n.os 1 and 9) count
  in working days (CPA, art. 87), on the national calendar (`fimDiasUteis`). The DL has no general
  counting rule; art. 100 n.º 4 b) alone says "dias seguidos". The other reading, consecutive days,
  is not encoded. Art. 60 gives no first day: the application is taken, and no suspension.
* Art. 49 n.º 1 f) (a report, 20 days) counts in consecutive days (`fimDoPrazo`). The advance notice
  of art. 76 n.º 2 is read as 10 consecutive days; working days, the other reading, is not encoded.
* Fixed dates and periods in months or years for an act pass from a Sunday or holiday to the next
  working day (`passaFim`; CC, art. 279 e)): arts. 48 n.º 10, 49 n.º 1 a), c), e), n.os 2 and 4,
  51 n.º 1, 62 n.º 3. Durations, validities and periodicities do not: arts. 46 n.º 8, 48 n.º 1,
  49 n.º 1, 50, 61 n.º 3. Regional and municipal holidays are not in the calendar.
* A missing act and silence count only after the last day; an act dated after `today` does not exist
  yet; a late decision or order does not undo what silence has produced.
* Arts. 42 n.º 6 and 51 n.º 4: a decision counts if notified within the period (art. 23 n.º 1). The
  general rule of the CPA, art. 130 n.º 2, looks at the dispatch of the notice, "até ao primeiro dia
  útil seguinte ao termo do prazo da decisão": `tacitAfterCpa130` is that reading.
* Suspensions: the day of the request is suspended, as art. 73 n.º 5 says ("suspende-se na data em
  que é recebida"), and the period resumes the day after the items arrive. The other reading counts
  the day of the request. A request after the last day has no effect. While the items are missing
  there is no end.
* Art. 40: n.º 3 halves the deadlines of n.os 1 and 2 (80 -> 40, 50 -> 25). Under n.º 4 there is no
  deadline before the DIA, opinion or report; under n.º 5 none once the n.os 1-3 date has passed
  without the TURH. When both apply, the later date is taken (`turh_never_shortens`). The
  suspensions are those of art. 37 n.º 3. n.º 9 (standard licences) is modelled by having no
  deadline from this article.
* The accredited entities of art. 40 n.º 3 and art. 60 n.º 5 were those of art. 16, revoked by DL
  11/2023, art. 36 e). The two rules are kept as written.
* Art. 40 n.º 6: the rejection grounds are Bool facts (the statute leaves their assessment to the
  APA); g) has the justification of art. 30 n.º 6 as an input.
* Art. 45: "licença a partir de 1 de julho de 1987" is inclusive; art. 48 n.º 7, 49 h) and 50 n.º 3
  say "depois de", strict. Powers are in kW (15 MW = 15 000 kW). n.º 3 is applied to both n.º 1 and
  n.º 2 complexes.
* Art. 46 n.os 2 and 3 can both apply to one permit (an old plant that benefited from the art. 6
  exemption of DL 178/2003); the text then asks for part 1 and part 2 of annex V. Both readings are
  defined and the overlap is exhibited (`overlap_example`); it is not claimed as a defect because
  n.º 3 reads as the special rule.
* Art. 46 n.os 7-9: the 6 months are calendar months (clamped to the end of the month). The 10 days
  do not count the day of the start (CC, art. 279 b)); counting it, the other reading, ends one day
  earlier. The "necessidade prioritária" lifts the 10-day limit.
* Arts. 46 n.º 2, 48 n.º 1 and 51 n.º 1 b): "desde que ... entrado em funcionamento até" is applied
  to the licence and to the complete application alike; the other reading ties it to the
  application only.
* Art. 48 n.º 8: the 2020 threshold is the annual figure, though the PTN ends on 30 June 2020.
* Art. 48 n.º 6: the VLE of the licence stay as a minimum for the plants of the plan. It is not a
  condition of `ptnExemptFromVLE`, which is only about art. 46 n.º 2; `vleNotRelaxed` tests it.
* Art. 49: when n.º 4 and n.º 5 both apply, n.º 5 is taken whole (32 000 hours, from 2016); the
  other reading keeps the dates of n.º 4 (the text does not say). Percentages by weight are in
  permille so that 45 % = 450.
* Art. 50: keeping the VLE of the licences (n.º 2) is read as a condition of the exemption; the
  other reading makes it a separate duty.
* Art. 51: the five-year moving average is read as the ratio of the five-year totals, and needs the
  five years.
* Art. 56 n.º 1: the weighted VLE is kept as a fraction (numerator, denominator) because the statute
  gives no rounding; `weightedVLEWithin` compares exactly. The "combustível determinante" is that of
  art. 3 l): the highest VLE and, among the fuels with it, the most thermal power; the other reading
  takes, on a tie, the most powerful of all the fuels. n.º 2 is optional ("podem aplicar-se").
* Art. 56 n.º 3: "a média dos VLE ... fixados na parte 7" is read as the average limit value that
  part 7 of annex V sets for the plant (1 000 or 600 mg/Nm3); the other reading, the mean of the two
  values (800), is not encoded.
* Art. 59 a): "em funcionamento e autorizada a laborar antes de 28 de dezembro de 2002" is read as:
  authorised and started operating before that date. Then a) is implied by b)
  (`existing_a_implies_b`).
* Art. 66 n.º 2 d): "mais de 30 %" strict. n.º 6: "igual ao valor dos limiares" is inclusive; the
  annex I threshold is a parameter.
* Art. 71 n.º 3: the 20 days are counted from the application. n.º 4: without an order dated within
  them, the instruction is regular, whatever the application's conformity; a liminar rejection
  within them ends the procedure instead.
* Art. 76 n.º 3 b): "não deve exceder uma semana" is read as at most 7 calendar days counting both
  ends.
* Annex V: the database has parts 1 to 10; numbered tables of parts 1, 2, 3, 5, 8, 9 and 10 are
  missing ("ver documento original"), and parts 4, 6 and 7 are complete. The CAE classification
  beyond the four codes listed is an input.

## Findings
None. Art. 46 n.os 2/3 and art. 59 a)/b) overlap, art. 71 n.º 4 (a silent APA after n.º 3 is treated
as regular instruction) and art. 66 n.os 3-4 (silence of the APA leads to a mere averbamento, even
for a substantial change) depend on readings; not claimed.

## Left out
Art. 40 n.os 7, 8 (communications; LA has no term except arts. 19 n.º 7, 19-A, 22). Art. 42 n.º 2
(content of the base report, "designadamente"). Art. 46 n.os 1, 13, 14 beyond the VLE routing, n.º
10; annex V values other than part 7. Art. 48 n.os 8 b)-d) numbers (computed from annex V), 9,
11-13. Art. 49 n.os 2-3 (content of the reports to the Commission). Art. 50 n.º 4. Art. 51 n.os 2-3.
Art. 52 n.º 2 (verification by the EC), "adequado". Art. 53 n.º 1. Art. 56 n.º 2 b) beyond the
arithmetic. Art. 60 n.os 1, 3, 4. Art. 61 n.º 2 (revoked). Art. 62 n.os 1-2 (minimisation,
portaria). Art. 71 n.º 1, 7. Art. 72 n.os 3-5. Art. 74 n.os 1, 2, 6, 7. Art. 76 n.os 5-6.
-/

namespace Law.Acts.DL_127_2013.P002

open Law
open Law.Prazos (addC_mono_k addMonths calendario cpaEnd emFalta fimDiasUteis fimDoPrazo passaFim
  roll_mono uteisEntre)

/-- Add `n` calendar years (29 February becomes 28 February). -/
def addYears (t : Date) (n : Nat) : Date := addMonths t (12 * n)

/-! ## Silence and suspensions -/

/-- A request that silence grants: still open, decided in time, or granted by silence. -/
inductive TacitState | pending | decided | tacit
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 42 n.º 6, art. 51 n.º 4 (vigor 1900-01-01). Silence grants
only once the last of the `days` working days has passed; a decision dated after `today` does not
exist yet. -/
def tacitAfter (days : Nat) (submitted today : Date) (decisionOn : Option Date) : TacitState :=
  if emFalta (fimDiasUteis submitted days) today decisionOn then .tacit
  else if decisionOn.any (fun d => decide (d ≤ today)) then .decided
  else .pending

/-- Source: DL 4/2015 [anexo] art. 130 n.º 2 (vigor 2023-02-11). The same by the general rule: the
notice may still be dispatched on the first working day after the period. -/
def tacitAfterCpa130 (days : Nat) (submitted today : Date) (dispatchedOn : Option Date) :
    TacitState :=
  tacitAfter (days + 1) submitted today dispatchedOn

/-- The two rules differ: with 30 working days from 2 March 2026, a notice of 15 April is late for
art. 23 and in time under the CPA. -/
example : tacitAfter 30 ⟨2026, 3, 2⟩ ⟨2026, 5, 4⟩ (some ⟨2026, 4, 15⟩) = .tacit ∧
    [15, 16].map (fun d => tacitAfterCpa130 30 ⟨2026, 3, 2⟩ ⟨2026, 5, 4⟩ (some ⟨2026, 4, d⟩)) =
      [.decided, .tacit] := by
  decide +kernel

theorem late_decision_keeps_tacit (days : Nat) (submitted today d : Date)
    (hd : fimDiasUteis submitted days < d) (ht : fimDiasUteis submitted days < today) :
    tacitAfter days submitted today (some d) = .tacit := by
  have : ¬ d ≤ fimDiasUteis submitted days := Nat.not_le.mpr hd
  simp [tacitAfter, emFalta, ht, this]

/-- A suspension of a period: from the day a request is made until the items arrive (`none` while
they are missing). -/
structure Suspension where
  requestedOn : Date
  receivedOn : Option Date

/-- The later of two days. -/
def latest (a b : Date) : Date := if a ≤ b then b else a

theorem le_latest (a b : Date) : a ≤ latest a b := by
  unfold latest
  split
  · assumption
  · exact Nat.le_refl a.key

/-- The suspensions as known on `today`: a later request or receipt does not exist yet. -/
def knownOn (today : Date) (suspensions : List Suspension) : List Suspension :=
  (suspensions.filter fun s => decide (s.requestedOn ≤ today)).map fun s =>
    { s with receivedOn := s.receivedOn.filter fun r => decide (r ≤ today) }

/-- One suspension of a period that has `state.2` working days to run after `state.1`: none while it
is open; no effect if requested after the last day. -/
def suspendStep (state : Date × Nat) (s : Suspension) : Option (Date × Nat) :=
  if fimDiasUteis state.1 state.2 < s.requestedOn then some state
  else s.receivedOn.map fun r =>
    (latest state.1 r,
      state.2 - uteisEntre calendario.biz state.1.toDays (s.requestedOn.toDays - 1))

/-- Source: DL 127/2013 [decreto] art. 66 n.º 5, art. 73 n.º 5 (vigor 1900-01-01). The end of `days`
working days after `start`, with the suspensions taken in their order. -/
def endWithSuspensions (start : Date) (days : Nat) (suspensions : List Suspension) : Option Date :=
  (suspensions.foldlM suspendStep (start, days)).map fun state => fimDiasUteis state.1 state.2

/-! ## Article 40 -/

/-- Source: DL 127/2013 [decreto] art. 40 n.º 1 a 3 (vigor 2025-08-13). Days for the LA decision: 80, 50 with prior AIA, halved when an accredited entity instructed. -/
def laBaseDays (priorAIA accredited : Bool) : Nat :=
  let d := if priorAIA then 80 - 30 else 80
  if accredited then d / 2 else d

/-- Facts of an LA procedure used to fix the decision deadline. -/
structure LAProcess where
  receivedOn : Date
  priorAIA : Bool
  accredited : Bool
  /-- art. 40 n.º 9: standardised licence. -/
  standardLicence : Bool
  /-- art. 40 n.º 4: the LA runs together with the AIA or RPAG procedure. -/
  simultaneous : Bool
  /-- day of the DIA / location opinion / safety report approval. -/
  eventOn : Option Date
  turhNeeded : Bool
  turhIssuedOn : Option Date
  /-- art. 37 n.º 3: requests to the EC for items, which suspend the decision period. -/
  suspensions : List Suspension

/-- Source: DL 127/2013 [decreto] art. 40 n.º 1 a 3 (vigor 2025-08-13). The date of n.os 1 to 3,
with the suspensions. -/
def laBaseDeadline (p : LAProcess) (today : Date) : Option Date :=
  endWithSuspensions p.receivedOn (laBaseDays p.priorAIA p.accredited)
    (knownOn today p.suspensions)

/-- Source: DL 127/2013 [decreto] art. 40 n.º 4 (vigor 2025-08-13). With simultaneous AIA/RPAG the
decision is due 10 working days after the DIA etc., none before it; otherwise the n.os 1-3 date. -/
def laDeadlineSimultaneous (p : LAProcess) (today : Date) : Option Date :=
  if p.simultaneous then
    (p.eventOn.filter (fun e => decide (e ≤ today))).bind fun e =>
      endWithSuspensions e 10 (knownOn today p.suspensions)
  else laBaseDeadline p today

/-- Source: DL 127/2013 [decreto] art. 40 n.º 5 (vigor 2025-08-13). `d4` is the date of n.os 1-4: a
TURH issued after the n.os 1-3 date gives 3 working days from its issue; none while, that date
past, it is missing. -/
def laTurhDeadline (p : LAProcess) (today : Date) (d4 : Option Date) : Option Date :=
  let base := laBaseDeadline p today
  match p.turhIssuedOn.filter (fun t => decide (t ≤ today)) with
  | some t =>
    if base.any (fun b => decide (b < t)) then
      d4.bind fun d => (endWithSuspensions t 3 (knownOn today p.suspensions)).map (latest d)
    else d4
  | none => if base.any (fun b => decide (b < today)) then none else d4

/-- Source: DL 127/2013 [decreto] art. 40 n.º 5, 9 (vigor 2025-08-13). Last day of the LA decision:
none for standard licences. -/
def laDecisionDeadline (p : LAProcess) (today : Date) : Option Date :=
  if p.standardLicence then none
  else if p.turhNeeded then laTurhDeadline p today (laDeadlineSimultaneous p today)
  else laDeadlineSimultaneous p today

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

theorem laTurhDeadline_ge (p : LAProcess) (today d : Date) (d4 : Option Date)
    (h : laTurhDeadline p today d4 = some d) : ∃ d', d4 = some d' ∧ d' ≤ d := by
  unfold laTurhDeadline at h
  dsimp only at h
  split at h
  · split at h
    · cases h4 : d4 with
      | none => simp [h4] at h
      | some d' =>
        simp [h4] at h
        obtain ⟨e, _, he⟩ := h
        exact ⟨d', rfl, he ▸ le_latest d' e⟩
    · exact ⟨d, h, Nat.le_refl d.key⟩
  · split at h
    · cases h
    · exact ⟨d, h, Nat.le_refl d.key⟩

/-- Whenever a TURH still leaves a deadline, it is not earlier than without the TURH. -/
theorem turh_never_shortens (p : LAProcess) (today d : Date)
    (h : laDecisionDeadline p today = some d) :
    ∃ d', laDecisionDeadline { p with turhNeeded := false } today = some d' ∧ d' ≤ d := by
  have e : laDecisionDeadline { p with turhNeeded := false } today =
      if p.standardLicence then none else laDeadlineSimultaneous p today := rfl
  rw [e]
  unfold laDecisionDeadline at h
  cases hs : p.standardLicence with
  | true => simp [hs] at h
  | false =>
    cases ht : p.turhNeeded with
    | true => exact laTurhDeadline_ge p today d _ (by simpa [hs, ht] using h)
    | false => exact ⟨d, by simpa [hs, ht] using h, Nat.le_refl d.key⟩

/-- Standard licences have no deadline under this article (n.º 9). -/
theorem standard_licence_no_deadline (p : LAProcess) (today : Date)
    (h : p.standardLicence = true) :
    laDecisionDeadline p today = none := by simp [laDecisionDeadline, h]

/-- Received on 2 March 2026 with a TURH still to be issued: 26 June while that date runs, none once
it has passed. A TURH of 6 July gives 3 working days from it. -/
example :
    let p : LAProcess := ⟨⟨2026, 3, 2⟩, false, false, false, false, none, true, none, []⟩
    laDecisionDeadline p ⟨2026, 6, 26⟩ = some ⟨2026, 6, 26⟩ ∧
    laDecisionDeadline p ⟨2026, 6, 27⟩ = none ∧
    laDecisionDeadline { p with turhIssuedOn := some ⟨2026, 7, 6⟩ } ⟨2026, 7, 7⟩ =
      some ⟨2026, 7, 9⟩ := by
  decide +kernel

/-- With a simultaneous AIA there is no deadline before the DIA, and 10 working days after it. A
request for items of 16 March, met on 30 March, moves the 80 days from 26 June to 13 July. -/
example :
    let p : LAProcess := ⟨⟨2026, 3, 2⟩, false, false, false, true, none, false, none, []⟩
    laDecisionDeadline p ⟨2026, 3, 9⟩ = none ∧
    laDecisionDeadline { p with eventOn := some ⟨2026, 3, 2⟩ } ⟨2026, 3, 9⟩ =
      some ⟨2026, 3, 16⟩ ∧
    let asked : Suspension := ⟨⟨2026, 3, 16⟩, some ⟨2026, 3, 30⟩⟩
    laDecisionDeadline { p with simultaneous := false, suspensions := [asked] } ⟨2026, 4, 1⟩ =
      some ⟨2026, 7, 13⟩ := by
  decide +kernel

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

def closureTacitlyApproved (r : ClosureRequest) (submitted today : Date)
    (decisionOn : Option Date) : TacitState :=
  tacitAfter (closureTacitDays r) submitted today decisionOn

/-- A plan delivered on 2 March 2026 is not approved that day; the 90 working days end on
10 July. -/
example : closureTacitlyApproved .decommissioningPlan ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ none = .pending ∧
    [10, 11].map (fun d =>
      closureTacitlyApproved .decommissioningPlan ⟨2026, 3, 2⟩ ⟨2026, 7, d⟩ none) =
      [.pending, .tacit] := by
  decide +kernel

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

/-- Source: DL 127/2013 [decreto] art. 48 n.º 5, 7 (vigor 1900-01-01). A plan plant is exempt from
the art. 46 n.º 2 VLE only for the pollutants of the plan, and not for NOx where n.º 7 applies. -/
def ptnExemptFromVLE (gasTurbine solidFuel : Bool) (powerKW : Nat) (firstLicence : Date)
    (p : Pollutant) : Bool :=
  (ptnPollutants gasTurbine).contains p
  && !(p == .nox && mustMeetNOxPart1 powerKW solidFuel firstLicence)

/-- A 600 MW coal plant of the plan first licensed in 1990 is exempt for SO2 and not for NOx. -/
example : [Pollutant.nox, .so2].map (ptnExemptFromVLE false true 600000 ⟨1990, 1, 1⟩) =
    [false, true] := by
  decide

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

/-- Source: DL 127/2013 [decreto] art. 48 n.º 10 (vigor 1900-01-01). Last day to assess a new PTN
version: six months after receipt. -/
def ptnReassessmentDeadline (received : Date) : Date := passaFim (addMonths received 6)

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
  solidFuel : Bool
  firstLicence : Date
  /-- the NOx VLE of part 1 of annex V are met. -/
  meetsNOxPart1 : Bool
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

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 a), b), c), g), h), i) (vigor 1900-01-01). The
conditions: declaration by 1 Jan 2014 within the cap, authentic signed Portuguese document, sent on
by 1 Feb 2014, VLE of 2015 kept, NOx part 1 where h) applies, no art. 6 exemption. -/
def lifeLimitedOk (c : LifeLimited) : Bool :=
  decide (c.declarationDate ≤ passaFim ⟨2014, 1, 1⟩) && decide (c.committedHours ≤ hoursCap c)
  && c.authenticDocument && c.inPortuguese && c.signedByLegalRep
  && decide (c.ecForwardedOn ≤ passaFim ⟨2014, 2, 1⟩) && c.vleMaintained
  && (!mustMeetNOxPart1 c.powerKW c.solidFuel c.firstLicence || c.meetsNOxPart1)
  && !c.hasArt6Exemption

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 a), 4, 5 (vigor 1900-01-01). The hours run between
the two dates of the exemption stay within the cap. -/
def hoursWithinCap (c : LifeLimited) (hoursRun : Nat) : Bool := decide (hoursRun ≤ hoursCap c)

/-- Source: DL 127/2013 [decreto] art. 49 n.º 4, 5 (vigor 1900-01-01). The dates of n.º 4 apply;
when n.º 5 applies too, it is taken whole. -/
def usesSmallGridRule (c : LifeLimited) : Bool := smallIsolatedGrid c && !domesticLigniteCase c

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 (vigor 1900-01-01). The exemption applies between 1
Jan 2016 and 31 Dec 2023 (from 1 Jan 2020 for the 18 000 hours of n.º 4). -/
def exemptionActive (c : LifeLimited) (t : Date) : Bool :=
  decide ((if usesSmallGridRule c then (⟨2020, 1, 1⟩ : Date) else ⟨2016, 1, 1⟩) ≤ t)
  && decide (t ≤ (⟨2023, 12, 31⟩ : Date))

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 e), n.º 4 (vigor 1900-01-01). Last day for the hours
register of year `y`: 30 April of `y+1` (years from 2016, or 2020 in the n.º 4 case), none outside
the exemption years. -/
def hoursRegisterDue (smallGrid : Bool) (y : Nat) : Option Date :=
  if (if smallGrid then 2020 else 2016) ≤ y ∧ y ≤ 2023 then some (passaFim ⟨y + 1, 4, 30⟩)
  else none

/-- Source: DL 127/2013 [decreto] art. 49 n.º 1 f) (vigor 1900-01-01). The EC sends the register to
the APA within 20 consecutive days of receipt. -/
def registerForwardDeadline (receivedOn : Date) : Date := fimDoPrazo receivedOn 20

/-- Source: DL 127/2013 [decreto] art. 49 n.º 2, 3, 4 (vigor 1900-01-01). Last day of the APA's list
to the Commission: 1 Jan 2016, or 1 Jan 2020 in the n.º 4 case. -/
def commissionListDue (smallGrid : Bool) : Date :=
  passaFim (if smallGrid then ⟨2020, 1, 1⟩ else ⟨2016, 1, 1⟩)

theorem hours_caps_ordered : (17500 : Nat) < 18000 ∧ 18000 < 32000 := by decide

theorem register_first_year : hoursRegisterDue false 2015 = none
    ∧ hoursRegisterDue false 2016 = some ⟨2017, 5, 2⟩ ∧ hoursRegisterDue true 2019 = none
    ∧ hoursRegisterDue true 2023 = some ⟨2024, 4, 30⟩ := by decide +kernel

/-- A 200 MW fuel-oil plant that meets the other conditions is exempt with no NOx test; a 600 MW
coal plant first licensed in 1990 needs it. 2 January 2014 is in time: the 1st is a holiday. -/
example : lifeLimitedOk ⟨⟨2014, 1, 2⟩, 17500, true, true, true, ⟨2014, 2, 1⟩, true, false,
      ⟨1990, 1, 1⟩, false, false, none, false, 200000, false, false, 0, 0, 0, 0⟩ = true ∧
    lifeLimitedOk ⟨⟨2014, 1, 2⟩, 17500, true, true, true, ⟨2014, 2, 1⟩, true, true,
      ⟨1990, 1, 1⟩, false, false, none, false, 600000, false, false, 0, 0, 0, 0⟩ = false := by
  decide +kernel

/-- The list to the Commission: 1 January 2016 and 2020 are holidays. The 20 days for a register
received on 2 March 2026 end on a Sunday and pass to the 23rd. -/
example : commissionListDue false = ⟨2016, 1, 2⟩ ∧ commissionListDue true = ⟨2020, 1, 2⟩ ∧
    registerForwardDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 23⟩ := by
  decide +kernel

/-! ## Article 50 -/

/-- Source: DL 127/2013 [decreto] art. 50 n.º 3 (vigor 1900-01-01). Over 500 MW, solid fuel, first
licence after 1 July 1987: NOx VLE of part 1 (same test as art. 48 n.º 7). -/
def isolatedGridNOxPart1 (powerKW : Nat) (solidFuel : Bool) (firstLicence : Date) : Bool :=
  mustMeetNOxPart1 powerKW solidFuel firstLicence

/-- Source: DL 127/2013 [decreto] art. 50 n.º 1, 2, 3 (vigor 1900-01-01). A plant on the list is
exempt, for a pollutant, from the art. 46 n.os 2-3 VLE until 31 Dec 2019, if the VLE of its licence
are kept; not for the NOx of the large solid-fuel plants. -/
def isolatedGridExempt (onList licenceVLEKept : Bool) (powerKW : Nat) (solidFuel : Bool)
    (firstLicence t : Date) (pollutant : Pollutant) : Bool :=
  onList && licenceVLEKept && decide (t ≤ (⟨2019, 12, 31⟩ : Date))
  && !(pollutant == .nox && isolatedGridNOxPart1 powerKW solidFuel firstLicence)

theorem isolated_exemption_ends :
    isolatedGridExempt true true 100000 false ⟨1990, 1, 1⟩ ⟨2019, 12, 31⟩ .so2 = true ∧
    isolatedGridExempt true true 100000 false ⟨1990, 1, 1⟩ ⟨2020, 1, 1⟩ .so2 = false := by
  decide

/-- A 600 MW coal plant first licensed in 1990 keeps the NOx limit, not the SO2 one. -/
example : [Pollutant.nox, .so2].map
    (isolatedGridExempt true true 600000 true ⟨1990, 1, 1⟩ ⟨2019, 1, 1⟩) = [false, true] := by
  decide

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

/-- Source: DL 127/2013 [decreto] art. 51 n.º 1 c) (vigor 1900-01-01). Over the five years at least
half of the useful heat produced goes to a public heating network. -/
def usefulHeatHalf (fiveYears : List (Nat × Nat)) : Bool :=
  fiveYears.length == 5 && decide (0 < fiveYears.foldl (fun s p => s + p.2) 0)
  && decide (fiveYears.foldl (fun s p => s + p.2) 0 ≤ 2 * fiveYears.foldl (fun s p => s + p.1) 0)

/-- Source: DL 127/2013 [decreto] art. 51 n.º 1 (vigor 1900-01-01). Exemption request by 31 Dec
2022; cumulatively at most 200 MW, old plant, half of the useful heat to a public heating network
over five years, VLE of 2015 kept until 2022. -/
def localHeatingExemptible (c : LocalHeating) : Bool :=
  decide (c.requestDate ≤ passaFim ⟨2022, 12, 31⟩) && decide (c.powerKW ≤ 200000)
  && pre2002Plant c.firstLicence c.completeApplication c.operationStart
  && usefulHeatHalf c.fiveYears
  && c.vleKeptUntil2022

/-- Source: DL 127/2013 [decreto] art. 51 n.º 4 (vigor 1900-01-01). No answer within 30 working days
of the request is a tacit grant (art. 23 adapted). -/
def localHeatingTacit (submitted today : Date) (decisionOn : Option Date) : TacitState :=
  tacitAfter 30 submitted today decisionOn

theorem exactly_half_heat_qualifies :
    localHeatingExemptible ⟨⟨2022, 1, 1⟩, 200000, some ⟨2000, 1, 1⟩, none, ⟨2001, 1, 1⟩,
      List.replicate 5 (50, 100), true⟩ = true := by decide +kernel

theorem more_than_200MW_fails :
    localHeatingExemptible ⟨⟨2022, 1, 1⟩, 200001, some ⟨2000, 1, 1⟩, none, ⟨2001, 1, 1⟩,
      List.replicate 5 (50, 100), true⟩ = false := by decide +kernel

/-- Without the five years there is no average, however much heat goes to the network. -/
theorem incomplete_average_fails (c : LocalHeating) (h : c.fiveYears.length ≠ 5) :
    localHeatingExemptible c = false := by
  simp [localHeatingExemptible, usefulHeatHalf, h]

/-- A request delivered on 2 March 2026 is still undecided on 14 April, the 30th working day. -/
example : [14, 15].map (fun d => localHeatingTacit ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩ none) =
    [.pending, .tacit] := by
  decide +kernel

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

/-- A fuel burnt in a mixed-firing plant. VLE in mg/Nm3 (for the whole installation's nominal
power), heat in kW. -/
structure FuelUse where
  vle : Int
  heatKW : Nat
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 56 n.º 1 b), c) (vigor 1900-01-01). Numerator of the weighted VLE: sum of each fuel's VLE times its heat. -/
def weightedNum (fs : List FuelUse) : Int := fs.foldl (fun s f => s + f.vle * (f.heatKW : Int)) 0

/-- Source: DL 127/2013 [decreto] art. 56 n.º 1 b) (vigor 1900-01-01). Denominator: total heat of all fuels. -/
def totalHeat (fs : List FuelUse) : Nat := fs.foldl (fun s f => s + f.heatKW) 0

/-- Source: DL 127/2013 [decreto] art. 56 n.º 1 c) (vigor 1900-01-01). The emission concentration respects the added weighted VLE (exact comparison, no rounding). -/
def weightedVLEWithin (fs : List FuelUse) (conc : Int) : Bool :=
  decide (conc * (totalHeat fs : Int) ≤ weightedNum fs)

/-- The one of two fuels that art. 3 l) prefers. -/
def moreDetermining (g f : FuelUse) : FuelUse :=
  if g.vle < f.vle ∨ (g.vle = f.vle ∧ g.heatKW < f.heatKW) then f else g

/-- Source: DL 127/2013 [decreto] art. 3 l) (vigor 1900-01-01). The determining fuel: the highest
VLE and, among the fuels with that VLE, the most thermal power. -/
def determiningFuel : List FuelUse → Option FuelUse
  | [] => none
  | f :: rest => some (rest.foldl moreDetermining f)

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 b) ii) (vigor 1900-01-01). Adjusted VLE of the determining fuel: twice its VLE minus the lowest VLE among the fuels used. -/
def adjustedVLE (fs : List FuelUse) (f : FuelUse) : Int :=
  match fs.map (·.vle) with
  | [] => f.vle
  | v :: vs => 2 * f.vle - vs.foldl min v

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 b) iii), iv) (vigor 1900-01-01). Numerator with the
determining fuel's VLE replaced by the adjusted one. -/
def refineryNum (fs : List FuelUse) : Int :=
  match determiningFuel fs with
  | none => 0
  | some f => weightedNum fs + (adjustedVLE fs f - f.vle) * (f.heatKW : Int)

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 a) (vigor 1900-01-01). Share of heat from the
determining fuel at least 50 %. -/
def determiningShareAtLeastHalf (fs : List FuelUse) : Bool :=
  match determiningFuel fs with
  | none => false
  | some f => decide (totalHeat fs ≤ 2 * f.heatKW)

/-- Source: DL 127/2013 [decreto] art. 56 n.º 2 (vigor 1900-01-01). Numerator (over the total heat)
of the optional refinery-residue rule: the determining fuel's VLE when it supplies at least half the
heat, else the adjusted weighted sum. -/
def refineryRuleNum (fs : List FuelUse) : Int :=
  match determiningFuel fs with
  | none => 0
  | some f =>
    if determiningShareAtLeastHalf fs then f.vle * (totalHeat fs : Int) else refineryNum fs

/-- Source: DL 127/2013 [decreto] art. 56 n.º 3 (vigor 1900-01-01). The optional average SO2 limit
(mg/Nm3) of part 7 of annex V: 1 000 for the plants of its point a) (`pre2002Plant`), 600 for the
others; none for gas turbines and engines. -/
def part7SO2Limit (oldPlant turbineOrEngine : Bool) : Option Nat :=
  if turbineOrEngine then none else some (if oldPlant then 1000 else 600)

/-- Source: DL 127/2013 [decreto] art. 56 n.º 3 (vigor 1900-01-01). The average SO2 emission is
within that limit; `none` where part 7 sets none. -/
def part7Respected (oldPlant turbineOrEngine : Bool) (averageSO2 : Nat) : Option Bool :=
  (part7SO2Limit oldPlant turbineOrEngine).map fun limit => decide (averageSO2 ≤ limit)

theorem single_fuel (v : Int) (h : Nat) :
    weightedNum [⟨v, h⟩] = v * h ∧ totalHeat [⟨v, h⟩] = h := by
  simp [weightedNum, totalHeat]

/-- With the determining fuel at exactly 50 % of the heat and the other fuel having the lowest VLE, the second
branch of n.º 2 b) gives the same limit as n.º 2 a): the rule is continuous at the 50 % threshold. -/
theorem refinery_continuous_at_half (vd vm : Int) (p : Nat) (h : vm ≤ vd) :
    refineryNum [⟨vd, p⟩, ⟨vm, p⟩] = vd * ((totalHeat [⟨vd, p⟩, ⟨vm, p⟩] : Nat) : Int) := by
  have hm : min vd vm = vm := Int.min_eq_right h
  have hd : determiningFuel [⟨vd, p⟩, ⟨vm, p⟩] = some ⟨vd, p⟩ := by
    simp [determiningFuel, moreDetermining, Int.not_lt.mpr h]
  simp only [refineryNum, hd, weightedNum, adjustedVLE, totalHeat, List.map, List.foldl, hm]
  simp [Int.sub_mul, Int.mul_add]
  rw [Int.two_mul, Int.add_mul]
  omega

/-- An average of 800 is within the limit of an old plant and above that of the others. -/
example : [true, false].map (fun old => part7Respected old false 800) =
    [some true, some false] := by
  decide

/-- The fuel of VLE 400 determines, although it gives 40 % of the heat: the limit is 340. -/
example : refineryRuleNum [⟨400, 40⟩, ⟨100, 60⟩] = 34000 ∧
    determiningFuel [⟨400, 40⟩, ⟨400, 60⟩, ⟨100, 90⟩] = some ⟨400, 60⟩ := by
  decide +kernel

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

/-- Source: DL 127/2013 [decreto] art. 60 n.º 2, 5 (vigor 1900-01-01). Last day of the APA's
decision, in working days from the application. -/
def incinerationDeadline (m : LicensingModel) (accreditedEntities : Bool) (applied : Date) : Date :=
  fimDiasUteis applied (incinerationDays m accreditedEntities)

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

/-- Source: DL 127/2013 [decreto] art. 62 n.º 3 (vigor 1900-01-01). Licences issued up to the entry
into force of the portaria are reviewed within two years of that date. -/
def reviewDeadline (portariaInForce : Date) : Date := passaFim (addYears portariaInForce 2)

/-- Two years from 1 May 2024 end on a holiday, 1 May 2026. -/
example : reviewDeadline ⟨2024, 5, 1⟩ = ⟨2026, 5, 2⟩ := by
  decide +kernel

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

/-- Source: DL 127/2013 [decreto] art. 66 n.º 3, 5 (vigor 1900-01-01). Last day for the APA to say
whether a new application is needed: 15 working days from receipt, with the suspensions. -/
def substantialDecisionDeadline (received : Date) (suspensions : List Suspension) : Option Date :=
  endWithSuspensions received 15 suspensions

/-- Source: DL 127/2013 [decreto] art. 66 n.º 4, 5 (vigor 1900-01-01). Last day to tell the EC of
the recorded amendment when the APA did not speak: 30 working days, with the suspensions. -/
def averbamentoDeadline (received : Date) (suspensions : List Suspension) : Option Date :=
  endWithSuspensions received 30 suspensions

/-- From 2 March 2026 the two periods end on 23 March and 14 April. A request made on 24 March,
after the first, stops only the second. -/
example : substantialDecisionDeadline ⟨2026, 3, 2⟩ [] = some ⟨2026, 3, 23⟩ ∧
    averbamentoDeadline ⟨2026, 3, 2⟩ [] = some ⟨2026, 4, 14⟩ ∧
    substantialDecisionDeadline ⟨2026, 3, 2⟩ [⟨⟨2026, 3, 24⟩, none⟩] = some ⟨2026, 3, 23⟩ ∧
    averbamentoDeadline ⟨2026, 3, 2⟩ [⟨⟨2026, 3, 24⟩, none⟩] = none ∧
    substantialDecisionDeadline ⟨2026, 3, 2⟩ [⟨⟨2026, 3, 9⟩, some ⟨2026, 3, 16⟩⟩] =
      some ⟨2026, 3, 31⟩ := by
  decide +kernel

/-- Source: DL 127/2013 [decreto] art. 66 n.º 7 (vigor 1900-01-01). A substantial alteration requires a new licensing procedure. -/
def newLicensingRequired (substantial : Bool) : Bool := substantial

theorem thirty_percent_strict :
    isAlteration ⟨false, false, false, false, 100, 130, 100, 100⟩ = false
    ∧ isAlteration ⟨false, false, false, false, 100, 131, 100, 100⟩ = true := by decide

theorem threshold_inclusive : isSubstantial false 10 10 = true ∧ isSubstantial false 9 10 = false := by decide

/-! ## Articles 71 to 73 -/

/-- Source: DL 127/2013 [decreto] art. 71 n.º 2 (vigor 1900-01-01). Summary check and making the
file available to the entities within five working days of the application. -/
def summaryCheckDeadline (applied : Date) : Date := fimDiasUteis applied 5

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3 (vigor 1900-01-01). Within 20 working days of the
application the APA either invites correction or rejects liminarly. -/
def art71n3Deadline (applied : Date) : Date := fimDiasUteis applied 20

/-- Outcomes of the instruction phase. -/
inductive Instruction
  | pending
  | regularlyInstructed
  | inviteToImprove
  | liminarRejection
  deriving DecidableEq, Repr

/-- The two orders of art. 71 n.º 3. -/
inductive InstructionOrder | invitation | rejection
  deriving DecidableEq, Repr

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3 (vigor 1900-01-01). The order the APA is to issue:
none for a conforming application, an invitation if the defect can be cured, else a rejection. -/
def orderDue (nonConform curable : Bool) : Option InstructionOrder :=
  if !nonConform then none else if curable then some .invitation else some .rejection

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3, 4 (vigor 1900-01-01). Where the instruction stands:
an order dated within the period counts; after it without one, the instruction is regular. -/
def instructionState (applied today : Date) (order : Option (InstructionOrder × Date)) :
    Instruction :=
  match order.filter (fun o => decide (o.2 ≤ today ∧ o.2 ≤ art71n3Deadline applied)) with
  | some (.invitation, _) => .inviteToImprove
  | some (.rejection, _) => .liminarRejection
  | none => if art71n3Deadline applied < today then .regularlyInstructed else .pending

/-- Source: DL 127/2013 [decreto] art. 71 n.º 5 (vigor 1900-01-01). Last of the operator's 30
working days after the invitation. -/
def operatorReplyDeadline (invitedOn : Date) : Date := fimDiasUteis invitedOn 30

/-- Source: DL 127/2013 [decreto] art. 71 n.º 5, 6 (vigor 1900-01-01). After an invitation: rejected
once the 30 days pass without a reply; with a timely one, regular only if everything was
supplied. -/
def afterInvitation (invitedOn today : Date) (replyOn : Option Date) (fullyCured : Bool) :
    Instruction :=
  if emFalta (operatorReplyDeadline invitedOn) today replyOn then .liminarRejection
  else if replyOn.any (fun r => decide (r ≤ today)) then
    if fullyCured then .regularlyInstructed else .liminarRejection
  else .pending

/-- Source: DL 127/2013 [decreto] art. 71 n.º 6 (vigor 1900-01-01). The APA's 10 working days run
from the operator's addition. -/
def apaAfterAdditionDeadline (additionOn : Date) : Date := fimDiasUteis additionOn 10

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3 a), n.º 5 (vigor 1900-01-01). The suspension of the
APA/entities' deadline ends at the earlier of receipt of the items and the end of the operator's 30
days. -/
def suspensionEnd (invitedOn : Date) (receivedOn : Option Date) : Date :=
  match receivedOn with
  | some r => if r ≤ operatorReplyDeadline invitedOn then r else operatorReplyDeadline invitedOn
  | none => operatorReplyDeadline invitedOn

/-- Source: DL 127/2013 [decreto] art. 71 n.º 3 a) (vigor 1900-01-01). The suspension an invitation
opens. -/
def invitationSuspension (invitedOn : Date) (receivedOn : Option Date) : Suspension :=
  ⟨invitedOn, some (suspensionEnd invitedOn receivedOn)⟩

/-- Source: DL 127/2013 [decreto] art. 72 n.º 1, 2 (vigor 1900-01-01). The APA convenes, within five days of the application, a meeting to be held within 10 days of the application when it deems it convenient and no opinion is waived. -/
def meetingCalled (apaConsidersConvenient opinionsWaived : Bool) : Bool := apaConsidersConvenient && !opinionsWaived

/-- Source: DL 127/2013 [decreto] art. 72 n.º 1 (vigor 1900-01-01). Last day to convene. -/
def meetingConvocationDeadline (applied : Date) : Date := fimDiasUteis applied 5

/-- Source: DL 127/2013 [decreto] art. 72 n.º 1 (vigor 1900-01-01). Last day for the meeting. -/
def meetingLatestDay (applied : Date) : Date := fimDiasUteis applied 10

/-- Source: DL 127/2013 [decreto] art. 73 n.º 1, 5 (vigor 1900-01-01). Consulted entities answer
within 20 working days of receiving the file, suspended from the day a completion request reaches
the APA until the entity receives the items or the refusal. -/
def opinionDeadline (receivedFile : Date) (suspensions : List Suspension) : Option Date :=
  endWithSuspensions receivedFile 20 suspensions

/-- Source: DL 127/2013 [decreto] art. 73 n.º 2 (vigor 1900-01-01). No opinion is needed if the application comes with an opinion/authorisation/title and its factual and legal premises are valid and unchanged. -/
def opinionNeeded (hasEquivalentTitle premisesUnchanged : Bool) : Bool := !(hasEquivalentTitle && premisesUnchanged)

/-- Source: DL 127/2013 [decreto] art. 73 n.º 3 (vigor 1900-01-01). An entity may ask once for the
operator to be invited to complete the file, if the request reaches the APA by the 10th day of the
art. 71 n.º 3 period. -/
def completionRequestAllowed (applied requestReceived : Date) (alreadyAsked : Bool) : Bool :=
  !alreadyAsked && decide (requestReceived ≤ fimDiasUteis applied 10)

/-- An order dated after the 20 days does not undo the regular instruction of n.º 4. -/
theorem late_order_ignored (applied today d : Date) (order : InstructionOrder)
    (h : art71n3Deadline applied < d) :
    instructionState applied today (some (order, d)) = instructionState applied today none := by
  have : ¬ d ≤ art71n3Deadline applied := Nat.not_le.mpr h
  simp [instructionState, Option.filter, this]

/-- A cured application is regular only if cured within the 30 days: after an invitation of
2 March 2026 they end on 14 April. -/
theorem thirty_day_cliff :
    afterInvitation ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ (some ⟨2026, 4, 14⟩) true = .regularlyInstructed ∧
    afterInvitation ⟨2026, 3, 2⟩ ⟨2026, 4, 15⟩ (some ⟨2026, 4, 15⟩) true = .liminarRejection := by
  decide +kernel

/-- A period of up to six months in working days never ends earlier for having more days. -/
theorem cpaEnd_days_mono (start : Nat) {fewer more : Nat} (h : fewer ≤ more) :
    cpaEnd calendario false start fewer ≤ cpaEnd calendario false start more := by
  simp only [cpaEnd, Bool.false_eq_true, if_false]
  exact roll_mono _ (addC_mono_k _ _ h)

/-- Day 10 (art. 73 n.º 3, and the latest meeting of art. 72) is never after day 20 (art. 71
n.º 3), in day numbers. -/
theorem request_window_inside (start : Nat) :
    cpaEnd calendario false start 10 ≤ cpaEnd calendario false start 20 :=
  cpaEnd_days_mono start (by decide)

/-- A suspension never ends later than the operator's 30 days. -/
theorem suspension_bounded (invitedOn : Date) (receivedOn : Option Date) :
    suspensionEnd invitedOn receivedOn ≤ operatorReplyDeadline invitedOn := by
  unfold suspensionEnd
  cases receivedOn with
  | none => exact Nat.le_refl (operatorReplyDeadline invitedOn).key
  | some r =>
    dsimp only
    split
    · assumption
    · exact Nat.le_refl (operatorReplyDeadline invitedOn).key

/-- Applied on 2 March 2026, with defects and no order: pending on 30 March, the last of the 20
days, and regularly instructed the next day, also with an invitation issued late. -/
example : [30, 31].map (fun d => instructionState ⟨2026, 3, 2⟩ ⟨2026, 3, d⟩ none) =
      [.pending, .regularlyInstructed] ∧
    instructionState ⟨2026, 3, 2⟩ ⟨2026, 4, 2⟩ (some (.invitation, ⟨2026, 4, 1⟩)) =
      .regularlyInstructed ∧
    afterInvitation ⟨2026, 3, 2⟩ ⟨2026, 3, 2⟩ none false = .pending ∧
    summaryCheckDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ ∧
    meetingLatestDay ⟨2026, 3, 2⟩ = ⟨2026, 3, 16⟩ ∧
    opinionDeadline ⟨2026, 3, 2⟩ [⟨⟨2026, 3, 16⟩, some ⟨2026, 3, 23⟩⟩] = some ⟨2026, 4, 8⟩ ∧
    apaAfterAdditionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-! ## Article 74 -/

/-- Source: DL 127/2013 [decreto] art. 74 n.º 3 (vigor 1900-01-01). Last day to communicate the
decision on the project: 50 working days from the application, with the suspensions of art. 71
n.º 3 a). -/
def projectDecisionDeadline (applied : Date) (suspensions : List Suspension) : Option Date :=
  endWithSuspensions applied 50 suspensions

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

/-- Without suspensions the 50 days of art. 74 n.º 3 end no later than the 60 of the autonomous
model of art. 60 (day numbers). Not so with accredited entities: art. 60 n.º 5 then gives 48. -/
theorem art74_within_art60 (start : Nat) :
    cpaEnd calendario false start 50 ≤
      cpaEnd calendario false start (incinerationDays .autonomous false) :=
  cpaEnd_days_mono start (by decide)

/-- From 2 March 2026 the 50 days end on 13 May, and on 28 May with the items asked on 16 March
and received on 30 March. The accredited autonomous limit ends on 11 May. -/
example : projectDecisionDeadline ⟨2026, 3, 2⟩ [] = some ⟨2026, 5, 13⟩ ∧
    projectDecisionDeadline ⟨2026, 3, 2⟩
      [invitationSuspension ⟨2026, 3, 16⟩ (some ⟨2026, 3, 30⟩)] = some ⟨2026, 5, 28⟩ ∧
    incinerationDeadline .autonomous true ⟨2026, 3, 2⟩ = ⟨2026, 5, 11⟩ ∧
    incinerationDeadline .autonomous false ⟨2026, 3, 2⟩ = ⟨2026, 5, 27⟩ := by
  decide +kernel

/-! ## Article 76 -/

/-- Source: DL 127/2013 [decreto] art. 76 n.º 1 (vigor 1900-01-01). Last of the 30 working days
after the operator's request on which the inspection is to be held. -/
def inspectionDeadline (requested : Date) : Date := fimDiasUteis requested 30

/-- Source: DL 127/2013 [decreto] art. 76 n.º 2 (vigor 1900-01-01). Notice at least 10 consecutive
days before the inspection. -/
def inspectionNoticeOk (notice inspection : Date) : Bool :=
  decide (notice.toDays + 10 ≤ inspection.toDays)

/-- Source: DL 127/2013 [decreto] art. 76 n.º 3 (vigor 1900-01-01). Option b) period of at most one week (both ends counted). -/
def inspectionWindowOk (first last : Nat) : Bool := decide (first ≤ last) && decide (last - first + 1 ≤ 7)

/-- Source: DL 127/2013 [decreto] art. 76 n.º 4 (vigor 1900-01-01). The fee revenue of the APA is
refunded once the 30 days pass without the inspection, for a reason not imputable to the
operator. -/
def refundDue (requested today : Date) (heldOn : Option Date) (operatorAtFault : Bool) : Bool :=
  emFalta (inspectionDeadline requested) today heldOn && !operatorAtFault

/-- Source: DL 127/2013 [decreto] art. 76 n.º 7, 8 (vigor 1900-01-01). The report has the four elements a) to d); a refusal proposal based on non-conformity must say why it is relevant enough. -/
def inspectionReportComplete (conformity corrections complaints proposal : Bool)
    (proposesRefusalForNonConformity reasonsGiven : Bool) : Bool :=
  conformity && corrections && complaints && proposal && (!proposesRefusalForNonConformity || reasonsGiven)

/-- Source: DL 127/2013 [decreto] art. 76 n.º 9 (vigor 1900-01-01). Last day to make the report
available: the 5th working day after the inspection. -/
def reportAvailabilityDeadline (inspection : Date) : Date := fimDiasUteis inspection 5

/-- An inspection held after the last day does not take the refund away. -/
theorem late_inspection_keeps_refund (requested today held : Date)
    (hh : inspectionDeadline requested < held) (ht : inspectionDeadline requested < today) :
    refundDue requested today (some held) false = true := by
  have : ¬ held ≤ inspectionDeadline requested := Nat.not_le.mpr hh
  simp [refundDue, emFalta, ht, this]

/-- Requested on 2 March 2026: the inspection is due by 14 April, so the latest notice for that day
is 4 April, and an inspection held on 30 April still leaves the refund due. -/
example : inspectionDeadline ⟨2026, 3, 2⟩ = ⟨2026, 4, 14⟩ ∧
    [4, 5].map (fun d => inspectionNoticeOk ⟨2026, 4, d⟩ ⟨2026, 4, 14⟩) = [true, false] ∧
    [14, 15].map (fun d => refundDue ⟨2026, 3, 2⟩ ⟨2026, 4, d⟩ none false) = [false, true] ∧
    refundDue ⟨2026, 3, 2⟩ ⟨2026, 5, 15⟩ (some ⟨2026, 4, 30⟩) false = true ∧
    reportAvailabilityDeadline ⟨2026, 3, 2⟩ = ⟨2026, 3, 9⟩ := by
  decide +kernel

end Law.Acts.DL_127_2013.P002
