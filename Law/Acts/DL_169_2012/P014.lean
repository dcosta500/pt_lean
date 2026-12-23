import Law.Common
import Law.Prazos.Counting

/-!
# DL 169/2012 (Sistema da Indústria Responsável, SIR, anexo) — batch 014

## Articles formalized (context `anexo`)
* art. 29: decision on the standardised prior authorisation (15-day / 10-day deadlines, effect only after the
  insurance appraisal, mandatory prior vistoria cases, the only two grounds of an unfavourable decision, conditions to
  start exploration, 30-day / 5-day advance requests and communications, 5-day release of the vistoria result).
* art. 30: start of the type 2 procedure (15-day check, 10th-day requests of the consulted entities, 15-day correction
  under pain of liminary rejection, 5-day second check, proof of regular instruction).
* art. 32: issue of the digital installation and exploration title (when it is issued, the six non-issuance causes,
  start of exploration with insurance, 5-day advance communication).
* art. 36: conformity vistorias (purposes, cap of three for the conditions of the title, measures after the third,
  annual vistorias of PCIP-excluded establishments, 5-day submission of the report).
* art. 37: global re-examination after seven years (six-month window for RJPCIP establishments, 30-day notice of the
  vistorias, continuity when the delay is not imputable to the industrial).
* art. 38: suspension, restart, cessation, change of holder (30-day communication, DGAV notification, three-month
  notice for RJPCIP cessation, lapse after three years of inactivity, vistoria for type 1 between one and three years).
* art. 39: classification of the procedure applicable to an alteration (with vistoria / without vistoria / mera
  comunicação prévia / none).
* art. 39-A: prior appreciation (when required, mandatory consultees, 20-day / 5-day periods, outcome, tacit
  permission to execute and its exception).
* art. 48: lapse of the ZER installation title (four years, one extension by an equal period, AIA condition).
* art. 51: ZER communications (5 days before start, 5 days after knowledge of the accreditation decision).
* art. 52: ZER control (suspension of at most six months, re-examination after five years).
* art. 53: ZER communications (30 days) and the two lapse causes with their exceptions.
* art. 54: classification of ZER alterations.
* art. 57: ZER conversion procedure (30/30/20-day periods, binding unfavourable opinions, six-month compliance period
  and 10-day unfavourable decision, publication the next day).
* art. 65: provisional activity of non-accredited entities (six months, IPAC decision in 60 days).
* art. 66 n.º 1: accreditation decision within six months of the complete on-site assessment.
* art. 67: duties of accredited entities (five-year minimum record keeping; the others are inputs).
* art. 72: precautionary measures (conditions; at most six months).
* art. 76: accessory sanctions (two-year maximum for b)–d), publicity for type 1 establishments).
* art. 77: competence to instruct and decide contraordenações (ASAE / câmara municipal).
* art. 81: municipal fee regulations (scope, public discussion of at least 30 days).
* art. 83: third-party complaints (40-day forwarding, 40-day / 20-day decision, verification under art. 36 n.º 4–5).
Nothing triaged (`results/triage/DL_169_2012_014.jsonl` is empty).

## Modelling choices and readings
* Day periods are on a day index (a `Nat`, e.g. `Date.toDays`): "no prazo de N dias contado de X" is
  `act ≤ X + N`. The counting rule (calendar or business days) is not in the batch text; if business days apply, read
  the index as a business-day index. Month and year periods are on `Law.Date` with `addMonths` (same day, clamped to
  the end of a shorter month).
* "Com a antecedência mínima de N dias relativamente a T" / "não inferior a N dias" is `act + N ≤ T`.
* Judgements ("relevo suficiente", "motivo não imputável", "perigo grave", "sanáveis", "gravidade da infração") are
  `Bool` inputs; discretionary powers ("pode ser prorrogado", "podem ser aplicadas") return admissibility, not the act.
* Art. 29 n.º 10: the start of exploration also requires that the decision has taken effect under n.º 2 (insurance
  appraisal). N.º 10 says only "sem prejuízo do disposto nos números seguintes", but a decision without effect cannot
  ground the start; this reading is encoded (`art29MayStart`).
* Art. 30: a despacho issued after the 15-day period is treated as not issued (n.º 8: "não podendo ser solicitados
  quaisquer elementos adicionais"); a correction filed late leads to liminary rejection (n.º 9).
* Art. 32 n.º 4: with consultations, the title issues on the insertion of the last act if every consulted entity
  pronounced, otherwise at the end of the pronouncement period.
* Art. 36 n.º 6 "periodicidade mínima anual" is read as at least one vistoria per year. N.º 4's cap of three concerns
  the vistorias to check the conditions fixed in the title; n.º 6 vistorias are kept separate. If they were counted
  together, an excluded establishment would hit the cap in its fourth year (`art36_annual_exceeds_cap`).
* Art. 38 n.º 1 "suspensão por mais de um ano": the duty exists when the suspension lasts beyond one year from its
  start (`addMonths start 12 < now`); n.º 3 "igual ou superior a três anos": `addMonths start 36 ≤ now`.
* Art. 39: percentages in milli-percent (30 % = 30000), "superior a 30 %" strict. The conditions that depend on other
  regimes (RJAIA, REI, RPAG, CELE, waste, air, water) are `Bool` inputs. An alteration of a type 1 or 2 establishment
  outside n.ºs 1 and 3, or of a type 3 outside n.ºs 1, 3 and 4, is subject to no procedure (`none`).
* Art. 39-A n.º 5 is drafted as "do arquivamento do pedido, ou, no caso de este não se encontrar devidamente
  instruído, de estar a alteração sujeita". Read literally the classification is notified when the request is NOT duly
  instructed; we read it as the evident intent (archiving when not duly instructed, classification otherwise). N.º 5
  b) "não abrangida pelo disposto no número anterior" is read as "na alínea anterior" (art. 39 n.º 1). Notes, not
  findings.
* Art. 48 n.º 2 "por igual período de tempo": one extension of four years.
* Art. 77: n.º 2 (câmara as coordinating entity) is read as a special rule displacing n.º 1.
* A notice due some months or years before an act is counted back from the act
  (`Law.Prazos.mesesAntes`): the last day is the corresponding one, or the end of that month.
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
None.

## Observations (not findings)
* `art39A_silence_overrides_art39`: under art. 39-A n.º 9, if the coordinating entity does not decide within the n.º 5
  period and no consulted entity expressly asked for a procedure, the industrial may execute an alteration that art. 39
  n.º 1 subjects to procedure with prior vistoria. This is the tacit-approval design of n.ºs 9–10.
* `art39_type3_large_increase_free`: art. 39 n.º 3 d) covers only types 1 and 2; a type 3 establishment that grows by
  more than 30 % without changing type, CAE, air title or water areas is subject to no procedure.
* `art39_thirty_cliff`: at exactly 30 % growth a type 1/2 alteration is subject to no procedure, above it to one.
* `art37_zer_reexam_earlier`: a ZER is re-examined after five years (art. 52 n.º 4), an establishment after seven.
* `art53_vs_art38_non_imputable`: three years of inactivity not imputable to the holder lapse an establishment's title
  (art. 38 n.º 3 has no exception) but not a ZER's (art. 53 n.º 2 b)).
* `art65_66_gap`: the provisional authorisation (at most six months, art. 65 n.º 1) can expire before the accreditation
  deadline (six months from the on-site assessment, art. 66 n.º 1): provisional start 2024-01-01, assessment
  2024-03-01, expiry 2024-07-01, deadline 2024-09-01. Art. 65 n.º 4 is revoked in the DB text.
* `art76_closure_not_published`: art. 76 n.º 3 publishes a), b), c) for type 1 establishments, not d) closure.
* `art30_latest_proof`, `art57_decision_bound`, `art32_silence_issues`: bounds and tacit issue.

## Left out
Art. 29 n.º 1, 3 and 9, art. 30 n.º 1–4, art. 32 n.º 2 (content), 6 and 9, art. 36 n.º 3 and 8, art. 37 n.º 5–6,
art. 38 n.º 4 and 6, art. 39 n.º 5–6, art. 39-A n.º 2, 6–8, art. 52 n.º 1, 3, 5–6, art. 53 n.º 3, art. 54 n.º 4,
art. 57 n.º 5, 7, art. 66 n.º 2, art. 81 n.º 2 and 4, art. 83 n.º 1, 3, 5: content of acts, notifications, platform
duties and references with nothing to decide beyond what is encoded.
-/

namespace Law.Acts.DL_169_2012.P014

open Law
open Law.Prazos (mesesAntes)

/-! ## Time helpers -/

/-- `act` is within `n` days counted from `trigger` (the last day included). -/
def within (trigger : Nat) (n : Nat) (act : Nat) : Bool := decide (act ≤ trigger + n)

/-- `act` happens at least `n` days before `target`. -/
def inAdvance (n : Nat) (act target : Nat) : Bool := decide (act + n ≤ target)

/-- Same day `n` months later; clamped to the last day of a shorter month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let total := (t.m - 1) + n
  let y := t.y + total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 29 — standardised prior authorisation -/

/-- Source: DL 169/2012 [anexo] art. 29 n.º 5 (vigor 1900-01-01). Without consultations: decision within 15 days of the request.
Source: DL 169/2012 [anexo] art. 29 n.º 6 (vigor 1900-01-01). With consultations: 10 days from the last opinion, or from the end of the pronouncement period if an entity is silent. -/
def art29DecisionDeadline (consultations : Bool) (request : Nat) (allPronounced : Bool)
    (lastOpinion consultTerm : Nat) : Nat :=
  if !consultations then request + 15
  else if allPronounced then lastOpinion + 10 else consultTerm + 10

/-- Source: DL 169/2012 [anexo] art. 29 n.º 4 (vigor 1900-01-01). Prior vistoria needed only for agri-food activity with unprocessed animal raw material or waste operations requiring it. -/
def art29PriorVistoria (agroAnimalRaw wasteNeedsVistoria : Bool) : Bool :=
  agroAnimalRaw || wasteNeedsVistoria

/-- Source: DL 169/2012 [anexo] art. 29 n.º 8 (vigor 1900-01-01). An unfavourable decision is admissible only on ground a) (scope mismatch) or b) (unfavourable CCDR decision on location). -/
def art29UnfavourableAdmissible (scopeMismatch ccdrUnfavourable : Bool) : Bool :=
  scopeMismatch || ccdrUnfavourable

/-- Source: DL 169/2012 [anexo] art. 29 n.º 7 (vigor 1900-01-01). With a controlled urban operation and a food-safety or fire-safety vistoria the favourable decision is conditional on that vistoria. -/
def art29Conditioned (urbanOperation foodOrFireVistoria : Bool) : Bool :=
  urbanOperation && foodOrFireVistoria

/-- Source: DL 169/2012 [anexo] art. 29 n.º 7 (vigor 1900-01-01). The applicant requests the conditioning vistoria at least 30 days before the start date. -/
def art29VistoriaRequestOnTime (request start : Nat) : Bool := inAdvance 30 request start

/-- Source: DL 169/2012 [anexo] art. 29 n.º 11 (vigor 1900-01-01). The vistoria result is released on its last day or within the five following days. -/
def art29ResultOnTime (lastVistoriaDay release : Nat) : Bool :=
  decide (lastVistoriaDay ≤ release) && within lastVistoriaDay 5 release

/-- Source: DL 169/2012 [anexo] art. 29 n.º 13 (vigor 1900-01-01). The start date is communicated at least five days in advance. -/
def art29StartCommOnTime (comm start : Nat) : Bool := inAdvance 5 comm start

/-- Facts relevant to the start of exploration under art. 29. -/
structure Art29Start where
  favourableNotified : Bool      -- favourable or conditionally favourable decision notified
  tacitCertificate : Bool        -- certificate of tacit approval (art. 16 n.º 3)
  insuranceApproved : Bool       -- n.º 2
  agroAnimalRaw : Bool
  wasteNeedsVistoria : Bool
  priorVistoriaDone : Bool       -- n.º 11
  urbanOperation : Bool          -- n.º 12
  useTitleOrTacit : Bool
  foodOrFireVistoria : Bool      -- n.º 7
  conditionVistoriaDone : Bool

/-- Source: DL 169/2012 [anexo] art. 29 n.º 10 (vigor 1900-01-01). Start on the notification or tacit certificate, subject to n.ºs 11, 12 (and 2, 7, see header).
Source: DL 169/2012 [anexo] art. 29 n.º 2 (vigor 1900-01-01). The decision has effect only after positive appraisal of the insurance policy.
Source: DL 169/2012 [anexo] art. 29 n.º 12 (vigor 1900-01-01). With a controlled urban operation, start depends on the use authorisation or its tacit certificate. -/
def art29MayStart (s : Art29Start) : Bool :=
  (s.favourableNotified || s.tacitCertificate) && s.insuranceApproved
  && (!art29PriorVistoria s.agroAnimalRaw s.wasteNeedsVistoria || s.priorVistoriaDone)
  && (!s.urbanOperation || s.useTitleOrTacit)
  && (!art29Conditioned s.urbanOperation s.foodOrFireVistoria || s.conditionVistoriaDone)

theorem art29_start_needs_vistoria (s : Art29Start) (h : art29MayStart s = true)
    (hc : s.agroAnimalRaw = true ∨ s.wasteNeedsVistoria = true) : s.priorVistoriaDone = true := by
  unfold art29MayStart art29PriorVistoria at h
  rcases hc with hc | hc <;> simp_all

theorem art29_silent_entity_ignores_opinions (r o o' t : Nat) :
    art29DecisionDeadline true r false o t = art29DecisionDeadline true r false o' t := rfl

/-! ## Art. 30 — start of the type 2 procedure -/

/-- The coordinating entity's act under n.º 6. -/
inductive Despacho where
  | none
  | invite (d : Nat)
  | reject (d : Nat)
  deriving DecidableEq, Repr

inductive Art30Outcome where
  | rejected
  | instructed (proofDay : Nat)
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 30 n.º 7 (vigor 2015-06-01). Consulted entities ask for an invitation (or support rejection) by the 10th day of the 15-day period. -/
def art30EntityOnTime (request ask : Nat) : Bool := within request 10 ask

/-- Source: DL 169/2012 [anexo] art. 30 n.º 6 (vigor 2015-06-01). Invitation or liminary rejection within 15 days of the request date.
Source: DL 169/2012 [anexo] art. 30 n.º 8 (vigor 2015-06-01). No act in time: proof of regular instruction at the end of the period.
Source: DL 169/2012 [anexo] art. 30 n.º 9 (vigor 2015-06-01). 15 days to correct, under pain of liminary rejection.
Source: DL 169/2012 [anexo] art. 30 n.º 10 (vigor 2015-06-01). Second liminary rejection within 5 days of the correction.
Source: DL 169/2012 [anexo] art. 30 n.º 11 (vigor 2015-06-01). No second rejection: proof of regular instruction. -/
def art30Outcome (request : Nat) (desp : Despacho) (correction second : Option Nat) : Art30Outcome :=
  match desp with
  | .reject d => if d ≤ request + 15 then .rejected else .instructed (request + 15)
  | .invite d =>
    if d ≤ request + 15 then
      match correction with
      | some c =>
        if c ≤ d + 15 then
          match second with
          | some r => if r ≤ c + 5 then .rejected else .instructed (c + 5)
          | none => .instructed (c + 5)
        else .rejected
      | none => .rejected
    else .instructed (request + 15)
  | .none => .instructed (request + 15)

theorem art30_latest_proof (r : Nat) (desp : Despacho) (c s : Option Nat) (p : Nat)
    (h : art30Outcome r desp c s = .instructed p) : p ≤ r + 35 := by
  unfold art30Outcome at h
  repeat' split at h
  all_goals simp only [Art30Outcome.instructed.injEq, reduceCtorEq] at h
  all_goals omega

/-! ## Art. 32 — digital installation and exploration title -/

/-- The non-issuance causes of n.º 5. -/
structure Art32Causes where
  nonConformity : Bool          -- a) desconformidade ...
  sufficientRelevance : Bool    -- a) ... to which the consulted entity attributes sufficient relevance
  ghgRefused : Bool             -- b)
  waterRefused : Bool           -- c)
  wasteRefused : Bool           -- d)
  noArchitectureApproval : Bool -- e)
  airRefused : Bool             -- f)

/-- Source: DL 169/2012 [anexo] art. 32 n.º 5 (vigor 2018-07-01). The title is not issued when one of causes a) to f) occurs. -/
def art32Blocked (c : Art32Causes) : Bool :=
  (c.nonConformity && c.sufficientRelevance) || c.ghgRefused || c.waterRefused || c.wasteRefused
  || c.noArchitectureApproval || c.airRefused

/-- Source: DL 169/2012 [anexo] art. 32 n.º 3 (vigor 2018-07-01). No pronouncement due: title on the day of the proof of regular instruction.
Source: DL 169/2012 [anexo] art. 32 n.º 4 (vigor 2018-07-01). With consultations: on insertion of the last act, or at the end of the pronouncement period if an entity is silent. -/
def art32IssueDay (c : Art32Causes) (consultations : Bool) (proofDay : Nat) (allPronounced : Bool)
    (lastInsertion consultTerm : Nat) : Option Nat :=
  if art32Blocked c then none
  else if !consultations then some proofDay
  else if allPronounced then some lastInsertion else some consultTerm

/-- Source: DL 169/2012 [anexo] art. 32 n.º 1 (vigor 2018-07-01). Exploration only after issue of the title.
Source: DL 169/2012 [anexo] art. 32 n.º 7 (vigor 2018-07-01). Start once the title is issued and the art. 4 n.º 1 insurance is contracted. -/
def art32MayStart (issued : Option Nat) (today : Nat) (insured : Bool) : Bool :=
  match issued with
  | some d => decide (d ≤ today) && insured
  | none => false

/-- Source: DL 169/2012 [anexo] art. 32 n.º 8 (vigor 2018-07-01). Start communicated at least 5 days in advance. -/
def art32StartCommOnTime (comm start : Nat) : Bool := inAdvance 5 comm start

theorem art32_silence_issues (c : Art32Causes) (h : art32Blocked c = false) (p t o : Nat) :
    art32IssueDay c true p false o t = some t := by
  simp [art32IssueDay, h]

theorem art32_no_start_without_insurance (i : Option Nat) (t : Nat) : art32MayStart i t false = false := by
  cases i <;> simp [art32MayStart]

/-! ## Art. 36 — conformity vistorias -/

/-- Source: DL 169/2012 [anexo] art. 36 n.º 1 (vigor 2015-06-01). The purposes of a conformity vistoria. -/
inductive Art36Purpose where
  | conditionsCheck | alterations | complaints | complaintMeasures | deactivationMeasures | industrialRequest
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 36 n.º 4 (vigor 2015-06-01). At most three conformity vistorias to check the conditions of the title. -/
def art36MaySchedule (alreadyDone : Nat) : Bool := decide (alreadyDone < 3)

inductive Art36Measure where
  | none | suspension | closure
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 36 n.º 5 (vigor 2015-06-01). After a failed third vistoria: suspension if the defects are sanable, closure otherwise. -/
def art36AfterThird (vistoriasDone : Nat) (allMet sanable : Bool) : Art36Measure :=
  if vistoriasDone ≥ 3 && !allMet then (if sanable then .suspension else .closure) else .none

/-- Source: DL 169/2012 [anexo] art. 36 n.º 6 (vigor 2015-06-01). Establishments excluded from PCIP: at least one conformity vistoria per year (reading). -/
def art36AnnualRequired (yearsSinceExclusion : Nat) : Nat := yearsSinceExclusion

/-- Source: DL 169/2012 [anexo] art. 36 n.º 7 (vigor 2015-06-01). The report is submitted on the last day of the vistoria or within the five following days. -/
def art36ReportOnTime (lastDay submit : Nat) : Bool := decide (lastDay ≤ submit) && within lastDay 5 submit

theorem art36_annual_exceeds_cap (y : Nat) (h : 4 ≤ y) : art36MaySchedule (art36AnnualRequired y - 1) = false := by
  simp [art36MaySchedule, art36AnnualRequired]; omega

/-! ## Art. 37 — re-examination -/

/-- Source: DL 169/2012 [anexo] art. 37 n.º 1 (vigor 1900-01-01). Types 1 and 2: global re-examination after seven years from the title or its last update. -/
def art37ReexamDue (base : Date) : Date := addMonths base 84

/-- Source: DL 169/2012 [anexo] art. 37 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. RJPCIP establishments: in the six months before the end of
validity of the environmental licence. -/
def art37PcipWindow (licenceEnd reexam : Date) : Bool :=
  decide (mesesAntes licenceEnd 6 ≤ reexam) && decide (reexam < licenceEnd)

/-- The window for a licence that ends on 31 August opens on 28 February. -/
example :
    art37PcipWindow ⟨2026, 8, 31⟩ ⟨2026, 2, 28⟩ = true ∧
    art37PcipWindow ⟨2026, 8, 31⟩ ⟨2026, 2, 27⟩ = false := by decide

/-- Source: DL 169/2012 [anexo] art. 37 n.º 4 (vigor 1900-01-01). The agenda of re-examination vistorias is communicated at least 30 days in advance. -/
def art37NoticeOnTime (notice vistoria : Nat) : Bool := inAdvance 30 notice vistoria

/-- Source: DL 169/2012 [anexo] art. 37 n.º 7 (vigor 1900-01-01). A late re-examination vistoria for a reason not imputable to the industrial does not affect continuity. -/
def art37ContinuityProtected (vistoriaLate imputableToIndustrial : Bool) : Bool :=
  !vistoriaLate || !imputableToIndustrial

/-! ## Art. 38 — suspension, restart, cessation -/

inductive EstType where
  | t1 | t2 | t3
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 38 n.º 1 (vigor 2015-06-01). Suspension must be communicated once it lasts more than one year. -/
def art38SuspensionReportable (start now : Date) : Bool := decide (addMonths start 12 < now)

/-- Source: DL 169/2012 [anexo] art. 38 n.º 1 (vigor 2015-06-01). Communication within 30 days of the fact; DGAV notified for animal-origin food, by-products and feed establishments. -/
def art38CommOnTime (fact comm : Nat) : Bool := within fact 30 comm

/-- Source: DL 169/2012 [anexo] art. 38 n.º 1 (vigor 2015-06-01). DGAV is also notified for the listed sectors. -/
def art38NotifyDGAV (foodAnimalRaw byProducts feed : Bool) : Bool := foodAnimalRaw || byProducts || feed

/-- Source: DL 169/2012 [anexo] art. 38 n.º 2 (vigor 2015-06-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. RJPCIP cessation communicated at least three months before. -/
def art38PcipCessationOnTime (comm cessation : Date) : Bool :=
  decide (comm ≤ mesesAntes cessation 3)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : art38PcipCessationOnTime ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

inductive RestartRegime where
  | free | vistoria | newInstallation
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 38 n.º 3 (vigor 2015-06-01). Three or more years of inactivity: the title lapses.
Source: DL 169/2012 [anexo] art. 38 n.º 4 (vigor 2015-06-01). Restart after lapse follows the rules for new installations.
Source: DL 169/2012 [anexo] art. 38 n.º 5 (vigor 2015-06-01). Type 1, inactive more than one and less than three years: vistoria before restart. -/
def art38Restart (ty : EstType) (inactiveSince restart : Date) : RestartRegime :=
  if addMonths inactiveSince 36 ≤ restart then .newInstallation
  else if ty = .t1 && addMonths inactiveSince 12 < restart then .vistoria
  else .free

theorem art38_types23_no_vistoria (ty : EstType) (h : ty ≠ .t1) (a b : Date) :
    art38Restart ty a b ≠ .vistoria := by
  unfold art38Restart; split <;> simp_all

/-! ## Art. 39 — alterations -/

/-- An alteration, described by the regime tests of art. 39 (`Bool`) and growth in milli-percent. -/
structure Alteration where
  ty : EstType
  aiaProjectAlteration : Bool      -- n.º 1 a)
  reiSubstantial : Bool            -- n.º 1 b)
  rpagRiskIncrease : Bool          -- n.º 1 c)
  hazardousWasteLicence : Bool     -- n.º 1 d)
  reiExploitationAlteration : Bool -- n.º 3 a)
  nonHazWasteLicence : Bool        -- n.º 3 b)
  celeChange : Bool                -- n.º 3 c)
  capacityGrowth : Rate            -- n.º 3 d), cumulative
  areaGrowth : Rate                -- n.º 3 d), cumulative
  becomesType2 : Bool              -- n.º 3 e)
  airOrWaterChange : Bool          -- n.º 3 f)
  caeChange : Bool                 -- n.º 4

inductive Procedure where
  | withVistoria | withoutVistoria | meraComunicacao | none
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 39 n.º 1 (vigor 2023-02-11). Alterations subject to procedure with prior vistoria. -/
def art39n1 (a : Alteration) : Bool :=
  a.aiaProjectAlteration || a.reiSubstantial || a.rpagRiskIncrease || a.hazardousWasteLicence

/-- Source: DL 169/2012 [anexo] art. 39 n.º 3 (vigor 2023-02-11). Alterations subject to procedure without prior vistoria. -/
def art39n3 (a : Alteration) : Bool :=
  (a.ty = .t1 && a.reiExploitationAlteration)
  || ((a.ty = .t1 || a.ty = .t2) && (a.nonHazWasteLicence || a.celeChange
        || decide (a.capacityGrowth > 30000) || decide (a.areaGrowth > 30000)))
  || (a.ty = .t3 && a.becomesType2)
  || a.airOrWaterChange

/-- Source: DL 169/2012 [anexo] art. 39 n.º 1 (vigor 2023-02-11). With vistoria first.
Source: DL 169/2012 [anexo] art. 39 n.º 3 (vigor 2023-02-11). Then without vistoria.
Source: DL 169/2012 [anexo] art. 39 n.º 4 (vigor 2023-02-11). Type 3 with a change of CAE: mera comunicação prévia. -/
def art39Procedure (a : Alteration) : Procedure :=
  if art39n1 a then .withVistoria
  else if art39n3 a then .withoutVistoria
  else if a.ty = .t3 && a.caeChange then .meraComunicacao
  else .none

/-- A plain alteration: only growth, nothing else. -/
def plainGrowth (ty : EstType) (g : Rate) : Alteration :=
  ⟨ty, false, false, false, false, false, false, false, g, 0, false, false, false⟩

theorem art39_thirty_cliff :
    art39Procedure (plainGrowth .t1 30000) = .none ∧
    art39Procedure (plainGrowth .t1 30001) = .withoutVistoria := by decide

theorem art39_type3_large_increase_free (g : Rate) :
    art39Procedure (plainGrowth .t3 g) = .none := by
  simp [art39Procedure, art39n1, art39n3, plainGrowth]

/-! ## Art. 39-A — prior appreciation -/

/-- Source: DL 169/2012 [anexo] art. 39-A n.º 1 (vigor 2015-06-01). Prior appreciation is required for a case-by-case AIA alteration, a possible REI art. 19 n.º 1 alteration, or a possible relevant RPAG hazard increase. -/
def art39ARequired (aiaCaseByCase reiPossible rpagPossible : Bool) : Bool :=
  aiaCaseByCase || reiPossible || rpagPossible

/-- Mandatory consultees. -/
inductive Consultee where
  | apa | ccdr
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 39-A n.º 3 (vigor 2015-06-01). a): APA and CCDR (only the AIA authority gives the opinion); b), c): APA. -/
def art39AConsultees (aiaCaseByCase reiPossible rpagPossible : Bool) : List Consultee :=
  (if aiaCaseByCase then [.apa, .ccdr] else []) ++
  (if !aiaCaseByCase && (reiPossible || rpagPossible) then [.apa] else [])

/-- Source: DL 169/2012 [anexo] art. 39-A n.º 4 (vigor 2015-06-01). Consultees pronounce within 20 days of receipt.
Source: DL 169/2012 [anexo] art. 39-A n.º 5 (vigor 2015-06-01). The coordinator notifies within 5 days of the last opinion or of the end of the opinion period. -/
def art39ADeadline (receipt : Nat) (lastOpinion : Option Nat) : Nat :=
  match lastOpinion with
  | some d => (if d ≤ receipt + 20 then d else receipt + 20) + 5
  | none => receipt + 25

/-- Source: DL 169/2012 [anexo] art. 39-A n.º 5 (vigor 2015-06-01). Classification notified when duly instructed (reading, see header); archiving otherwise. -/
def art39AOutcome (dulyInstructed : Bool) (a : Alteration) : Option Procedure :=
  if !dulyInstructed then none
  else match art39Procedure a with
    | .none => some .meraComunicacao   -- n.º 5 c) "nos restantes casos"
    | p => some p

/-- Source: DL 169/2012 [anexo] art. 39-A n.º 9 (vigor 2015-06-01). No decision in time, or notification of mera comunicação: the industrial may execute without further formalities.
Source: DL 169/2012 [anexo] art. 39-A n.º 10 (vigor 2015-06-01). Not when a consulted entity expressly and timely pronounced on the need for a procedure. -/
def art39AMayExecute (deadline : Nat) (notified : Option (Nat × Procedure)) (expressPronouncement : Bool) : Bool :=
  let tacit := match notified with
    | none => true
    | some (d, p) => decide (deadline < d) || p == .meraComunicacao
  tacit && !expressPronouncement

theorem art39A_silence_overrides_art39 (a : Alteration) (h : art39n1 a = true) (dl : Nat) :
    art39Procedure a = .withVistoria ∧ art39AMayExecute dl none false = true := by
  simp [art39Procedure, h, art39AMayExecute]

theorem art39A_deadline_bound (r : Nat) (o : Option Nat) : art39ADeadline r o ≤ r + 25 := by
  cases o with
  | none => simp [art39ADeadline]
  | some d => simp only [art39ADeadline]; split <;> omega

/-! ## Art. 48 — lapse of the ZER installation title -/

/-- Source: DL 169/2012 [anexo] art. 48 n.º 2 (vigor 2015-06-01). Extension by an equal period if the delay is not imputable to the managing entity.
Source: DL 169/2012 [anexo] art. 48 n.º 3 (vigor 2015-06-01). With an AIA / conformity decision in the TUA, only with a favourable pronouncement under RJAIA. -/
def art48ExtensionAdmissible (requested notImputable aiaDecision favourablePronouncement : Bool) : Bool :=
  requested && notImputable && (!aiaDecision || favourablePronouncement)

/-- Source: DL 169/2012 [anexo] art. 48 n.º 1 (vigor 2015-06-01). The title lapses if works on infrastructures have not started within four years of issue (eight if extended). -/
def art48Lapsed (issue now : Date) (worksStart : Option Date) (extended : Bool) : Bool :=
  let limit := addMonths issue (if extended then 96 else 48)
  decide (limit < now) && match worksStart with
    | some w => decide (limit < w)
    | none => true

/-! ## Art. 51 — ZER communications -/

/-- Source: DL 169/2012 [anexo] art. 51 a) (vigor 2015-06-01). Start of ZER exploration communicated at least five days in advance. -/
def art51StartOnTime (comm start : Nat) : Bool := inAdvance 5 comm start

/-- Source: DL 169/2012 [anexo] art. 51 b) (vigor 2015-06-01). Accreditation decision communicated within five days of knowledge. -/
def art51AccreditationOnTime (knowledge comm : Nat) : Bool := within knowledge 5 comm

/-! ## Art. 52 — ZER control and re-examination -/

/-- Source: DL 169/2012 [anexo] art. 52 n.º 2 (vigor 2015-06-01). Suspension of the ZER exploration title for at most six months. -/
def art52SuspensionAdmissible (conditionsBreached : Bool) (months : Nat) : Bool :=
  conditionsBreached && decide (months ≤ 6)

/-- Source: DL 169/2012 [anexo] art. 52 n.º 4 (vigor 2015-06-01). ZER global re-examination after five years from issue or last update. -/
def art52ReexamDue (base : Date) : Date := addMonths base 60

theorem art37_zer_reexam_earlier : art52ReexamDue ⟨2020, 3, 15⟩ < art37ReexamDue ⟨2020, 3, 15⟩ := by decide

/-! ## Art. 53 — ZER: communications and lapse -/

/-- Source: DL 169/2012 [anexo] art. 53 n.º 1 (vigor 2015-06-01). Suspension, restart, cessation, change of holder communicated within 30 days. -/
def art53CommOnTime (fact comm : Nat) : Bool := within fact 30 comm

/-- Source: DL 169/2012 [anexo] art. 53 n.º 2 (vigor 2015-06-01). Lapse: a) accreditation refused, annulled or suspended unless subcontracting; b) three years' inactivity unless not imputable. -/
def art53Lapsed (accreditationLost subcontracted : Bool) (inactiveSince now : Date) (notImputable : Bool) : Bool :=
  (accreditationLost && !subcontracted) || (decide (addMonths inactiveSince 36 ≤ now) && !notImputable)

theorem art53_vs_art38_non_imputable :
    art53Lapsed false false ⟨2020, 1, 1⟩ ⟨2023, 1, 1⟩ true = false ∧
    art38Restart .t2 ⟨2020, 1, 1⟩ ⟨2023, 1, 1⟩ = .newInstallation := by decide

/-! ## Art. 54 — ZER alterations -/

/-- Source: DL 169/2012 [anexo] art. 54 n.º 1 (vigor 2015-06-01). AIA: procedure with vistoria (type 1).
Source: DL 169/2012 [anexo] art. 54 n.º 2 (vigor 2015-06-01). Area growth over 30 % or change of permitted CAE: without vistoria (type 2).
Source: DL 169/2012 [anexo] art. 54 n.º 3 (vigor 2015-06-01). Otherwise mera comunicação prévia (type 3). -/
def art54Procedure (aia : Bool) (areaGrowth : Rate) (caeChange : Bool) : Procedure :=
  if aia then .withVistoria
  else if decide (areaGrowth > 30000) || caeChange then .withoutVistoria
  else .meraComunicacao

theorem art54_always_some_procedure (a : Bool) (g : Rate) (c : Bool) : art54Procedure a g c ≠ .none := by
  unfold art54Procedure; split
  · simp
  · split <;> simp

/-! ## Art. 57 — ZER conversion -/

/-- Source: DL 169/2012 [anexo] art. 57 n.º 1 (vigor 2015-06-01). Consultation launched within 30 days of the request.
Source: DL 169/2012 [anexo] art. 57 n.º 2 (vigor 2015-06-01). Entities pronounce within 30 days of receipt.
Source: DL 169/2012 [anexo] art. 57 n.º 4 (vigor 2015-06-01). Decision within 20 days of the end of the n.º 2 period. -/
def art57DecisionDeadline (receipt : Nat) : Nat := receipt + 30 + 20

/-- Source: DL 169/2012 [anexo] art. 57 n.º 1 (vigor 2015-06-01). Consultation on time. -/
def art57ConsultOnTime (request consult : Nat) : Bool := within request 30 consult

/-- Source: DL 169/2012 [anexo] art. 57 n.º 3 (vigor 2015-06-01). An unfavourable opinion binds only if the law says so, it is grounded in legal conditions and it arrives in time. -/
def art57Binding (byLaw grounded : Bool) (receipt opinion : Nat) : Bool :=
  byLaw && grounded && within receipt 30 opinion

/-- Source: DL 169/2012 [anexo] art. 57 n.º 6 (vigor 2015-06-01). Compliance period of at most six months; then unfavourable decision within 10 days if no proof. -/
def art57CompliancePeriodOk (months : Nat) : Bool := decide (months ≤ 6)

/-- Source: DL 169/2012 [anexo] art. 57 n.º 6 (vigor 2015-06-01). Unfavourable decision within 10 days of the end of the compliance period. -/
def art57FinalOnTime (periodEnd decision : Nat) : Bool := within periodEnd 10 decision

/-- Source: DL 169/2012 [anexo] art. 57 n.º 8 (vigor 2015-06-01). Decisions published on the day after their issue. -/
def art57PublicationDay (issue : Nat) : Nat := issue + 1

theorem art57_decision_bound (req consult : Nat) (h : art57ConsultOnTime req consult = true) :
    art57DecisionDeadline consult ≤ req + 80 := by
  simp [art57ConsultOnTime, within, art57DecisionDeadline] at *; omega

/-! ## Arts. 65 and 66 — accreditation -/

/-- Source: DL 169/2012 [anexo] art. 65 n.º 1 (vigor 2015-06-01). Provisional exercise for at most six months, with IAPMEI authorisation on a favourable IPAC opinion. -/
def art65Provisional (iapmeiAuthorised ipacFavourable : Bool) (start now : Date) : Bool :=
  iapmeiAuthorised && ipacFavourable && decide (start ≤ now) && decide (now < addMonths start 6)

/-- Source: DL 169/2012 [anexo] art. 65 n.º 3 (vigor 2015-06-01). IPAC decides within 60 days of the request for provisional exercise. -/
def art65IpacOnTime (request decision : Nat) : Bool := within request 60 decision

/-- Source: DL 169/2012 [anexo] art. 66 n.º 1 (vigor 2015-06-01). Accreditation decision within six months of the complete on-site assessment. -/
def art66Deadline (assessment : Date) : Date := addMonths assessment 6

theorem art65_66_gap :
    art65Provisional true true ⟨2024, 1, 1⟩ ⟨2024, 8, 1⟩ = false ∧
    ⟨2024, 8, 1⟩ < art66Deadline ⟨2024, 3, 1⟩ := by decide

/-! ## Art. 67 — duties of accredited entities -/

/-- Source: DL 169/2012 [anexo] art. 67 (vigor 2015-06-01). Compliance: a) confidentiality, b) competence, c) ISO/IEC 17020 system, d) records kept at least five years, e) art. 4 n.º 2 insurance. -/
def art67Compliant (confidential competent qualitySystem : Bool) (recordsKeptYears : Nat) (insured : Bool) : Bool :=
  confidential && competent && qualitySystem && decide (5 ≤ recordsKeptYears) && insured

/-! ## Art. 72 — precautionary measures -/

/-- Source: DL 169/2012 [anexo] art. 72 (vigor 2015-06-01). On an SIR infraction posing grave danger, detected in art. 36/37 vistorias or by the inspecting entities, suspension, closure or seizure for at most six months. -/
def art72MeasureAdmissible (detectedByCompetent sirInfraction graveDanger : Bool) (months : Nat) : Bool :=
  detectedByCompetent && sirInfraction && graveDanger && decide (months ≤ 6)

/-! ## Art. 76 — accessory sanctions -/

inductive Accessory where
  | forfeiture | subsidies | suspension | closure
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 76 n.º 2 (vigor 2015-06-01). Sanctions b), c), d) last at most two years from the final decision; a) has no duration. -/
def art76MaxMonths : Accessory → Option Nat
  | .forfeiture => none
  | _ => some 24

/-- Source: DL 169/2012 [anexo] art. 76 n.º 3 (vigor 2015-06-01). Sanctions a), b), c) applied to type 1 establishments are published at the offender's expense. -/
def art76Published (ty : EstType) : Accessory → Bool
  | .closure => false
  | _ => ty == .t1

theorem art76_closure_not_published (ty : EstType) :
    art76Published ty .closure = false ∧ art76Published .t1 .suspension = true := by
  cases ty <;> decide

/-! ## Art. 77 — competence -/

inductive Authority where
  | asae | camara
  deriving DecidableEq, Repr

/-- Source: DL 169/2012 [anexo] art. 77 n.º 1 (vigor 2015-06-01). ASAE instructs, its inspector-general decides.
Source: DL 169/2012 [anexo] art. 77 n.º 2 (vigor 2015-06-01). The câmara municipal when it is the coordinating entity (special rule). -/
def art77Competent (camaraIsCoordinator : Bool) : Authority :=
  if camaraIsCoordinator then .camara else .asae

/-! ## Art. 81 — municipal fee regulations -/

/-- Source: DL 169/2012 [anexo] art. 81 n.º 1 (vigor 2015-06-01). Municipal regulations on fees for art. 79 acts when the câmara is the coordinating entity.
Source: DL 169/2012 [anexo] art. 81 n.º 3 (vigor 2015-06-01). Public discussion of at least 30 days before approval. -/
def art81RegulationValid (camaraIsCoordinator : Bool) (discussionStart discussionEnd approval : Nat) : Bool :=
  camaraIsCoordinator && decide (discussionStart + 30 ≤ discussionEnd) && decide (discussionEnd ≤ approval)

/-! ## Art. 83 — third-party complaints -/

/-- Source: DL 169/2012 [anexo] art. 83 n.º 2 (vigor 2015-06-01). A complaint lodged with another entity is forwarded within 40 days. -/
def art83ForwardOnTime (lodged forwarded : Nat) : Bool := within lodged 40 forwarded

/-- Source: DL 169/2012 [anexo] art. 83 n.º 4 (vigor 2015-06-01). Decision within 40 days of presentation, or, with consultations, within 20 days of the pronouncement or of the end of the 40-day period (n.º 3). -/
def art83DecisionDeadline (presented : Nat) (consultation : Option (Nat × Option Nat)) : Nat :=
  match consultation with
  | none => presented + 40
  | some (c, some p) => (if p ≤ c + 40 then p else c + 40) + 20
  | some (c, none) => c + 40 + 20

/-- Source: DL 169/2012 [anexo] art. 83 n.º 6 (vigor 2015-06-01). Verification of the conditions by vistoria, applying art. 36 n.ºs 4 and 5 (at most three). -/
def art83MayScheduleVerification (alreadyDone : Nat) : Bool := art36MaySchedule alreadyDone

theorem art83_consultation_bound (pr c : Nat) (o : Option Nat) (hc : c ≤ pr + 40) :
    art83DecisionDeadline pr (some (c, o)) ≤ pr + 100 := by
  cases o with
  | none => simp only [art83DecisionDeadline]; omega
  | some p => simp only [art83DecisionDeadline]; split <;> omega

end Law.Acts.DL_169_2012.P014
