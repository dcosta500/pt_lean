import Law.Common

/-!
# DL 64/2007 (licensing of social-support establishments): procedure, deadlines, supervision, coimas

## Articles formalized
DL 64/2007 [corpo] art. 5-A (atypical responses: ISS opinion in 30 days, one extension), 8 (mandatory opinions:
binding when unfavourable, 30 days, one extension, tacit concordance), 8-A (dispensation of requirements: grounds,
tacit grant at 30 days, fire-safety limit), 9 (joint inspection: 30 days, quorum, veto of each member), 10 (licence of
use within 30 days of a conforming inspection), 10-A (works exempt from prior control: 30-day communication, housing
compatibility up to 20 users, joint liability), 17-A (document conference: 5 days, 10 days to regularise, cessation),
18-A (prior communication with a 30-day period for opposition), 19-A (which alterations go by 30-day communication and
which by the chapter II regime), 20 (suspension after more than one year of interruption, 10 days to contest),
21 (lapse after more than five years or definitive cessation), 30 (reporting obligations and their deadlines),
31 (biennial inspection, correction period of at least 10 days), 34 (30 days to communicate results),
39-C (serious infractions), 39-E (coima frames), 39-G (halving for non-profit entities, one-third uplift on
recidivism), 39-H (accessory sanctions, three-year cap), 39-I (uplift up to the economic benefit, capped at one
third), 40 (acts to be published; 30-day door notice), 48 (entry into force 60 days after publication).

## Modelling choices and readings
* Periods are elapsed day counts (`Nat`) supplied by the caller; the act does not say how they are counted, and this
  module does not decide between calendar and business days. "No prazo de N dias" = elapsed ≤ N.
* Periods "superior a um ano / cinco anos" (art. 20, 21) and "de dois em dois anos" (art. 31 n.º 2) are compared on
  the same calendar day k years later (`yearsLater`), via the sortable `Date.key`.
* Coimas (39-E, 39-G) are kept exact in sixths of a cent, so halving and the one-third uplift never round. 39-G
  n.º 1 and n.º 2 are applied together (both multiply both limits). The uplift of 39-I n.º 2 is computed on the limit
  "legalmente estabelecido" as already adjusted by 39-G (reading: the maximum applicable to that agent); it is kept in
  eighteenths of a cent.
* 39-E needs only the split of art. 39-B (outside the batch, read from the DB) between alínea a) and alíneas b)-k);
  it is encoded as a two-case type with its own Source line. Art. 39-D (leves) needs no encoding beyond the frame.
* Judgment criteria ("condições excecionais e devidamente fundamentadas", "salvaguardada a segurança", "grave ou
  significativa desconformidade", "irregularidades", "outros meios de o eliminar") are `Bool` inputs.

## Notes (not findings)
* Art. 5-A n.º 3 gives no effect to the ISS's silence, unlike art. 8 n.º 7 (tacit concordance) and art. 8-A n.º 3
  (tacit grant); the deadline is encoded without a silence effect.
* Art. 8-A n.º 3: a tacit dispensation arises on silence whatever the grounds of n.º 2 (`tacit_ignores_grounds`),
  limited only by n.º 4 (fire safety); this is how tacit acts work, not a gap.
* Art. 18-A n.º 6 requires the title of art. 18 to be issued "no prazo referido no n.º 1", i.e. within the same
  30 days that the ISS has for opposition; art. 18 n.º 3 (read from the DB) makes the missing title harmless.
* Art. 19-A n.º 1 lets a change of maximum capacity (art. 18 n.º 1 e)) be communicated up to 30 days afterwards, while
  art. 30 n.º 2 c) asks for any change of the art. 18 elements within 30 days and art. 39-B c) (read from the DB)
  punishes "excesso da capacidade em relação à autorizada" as very serious. Read together, an increase is lawful only
  once communicated; a decrease is the natural case for after-the-fact communication. Not claimed as a finding.
* Art. 39-C e) punishes the missing annual "mapas estatísticos dos utentes", which art. 30 n.º 2 a) does not list
  (it lists the price list, staff maps and a declaration); 30 n.º 2 d) ("outra documentação prevista em legislação
  específica") may supply it. Drafting mismatch only.
* 39-G with 39-E: the frames are disjoint for the same entity and flags, touching only at 5 000 € (grave max =
  muito grave b)-k) min, `grave_touches_muitoGraveOthers`), but a recidivist leve maximum exceeds a non-profit
  first-offence grave minimum (`frames_overlap_across_flags`). Expected effect of the adjustments, not a finding.
* Art. 8 n.º 1 a) and n.º 3, 9 n.º 2 c) and n.º 4, 31 n.º 3 are revoked in the DB text.

## Findings
None.

## Left out
Art. 8 n.º 1 and 2 (subject matter of each opinion: organisational), 9 n.º 3 and 6 (participants without vote, copy
of the auto), 9 n.º 8 and 10 n.º 2-3 (by reference to the RJUE; its content is not read here), 10-A n.º 3 (contents
of the termo de responsabilidade), 17-A n.º 4, 20 n.º 4, 21 n.º 2, 30 n.º 1, 31 n.º 1 (competence), 39-H n.º 2 and 4,
39-I n.º 1 (judgment factors), 40 n.º 2 (where to publish).
-/

namespace Law.Acts.DL_64_2007.P007

open Law

/-- Elapsed-day test: `elapsed` days after the trigger is still within a period of `limit` days. -/
def within (elapsed limit : Nat) : Bool := elapsed ≤ limit

/-- The same calendar day `k` years later (used for "superior a k anos" and "de dois em dois anos"). -/
def yearsLater (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## Art. 5-A: atypical or innovative responses -/

/-- Source: DL 64/2007 [corpo] art. 5-A n.º 3 (vigor 2022-01-10). Last day for the ISS opinion: 30 days from receipt,
60 if extended once by an equal period (the promoter must be told of the extension). -/
def atypicalOpinionDeadline (extended : Bool) : Nat := if extended then 60 else 30

/-! ## Art. 8: mandatory opinions -/

/-- Source: DL 64/2007 [corpo] art. 8 n.os 5 e 6 (vigor 2022-01-10). Opinion deadline: 30 days from receipt of the
câmara's request (or of the applicant's request made directly to the ISS); one extension by an equal period, only in
exceptional, reasoned conditions. -/
def opinionDeadline (extensionRequested exceptionalAndReasoned : Bool) : Nat :=
  if extensionRequested && exceptionalAndReasoned then 60 else 30

inductive OpinionEffect
  | favourable
  | bindingUnfavourable
  | tacitConcordance
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 8 n.os 4 a 7 (vigor 2022-01-10). Effect of an entity's opinion: an unfavourable
opinion received in time binds; an opinion not received within the (possibly extended) period counts as concordance.
`received = some (day, favourable)`. -/
def opinionEffect (received : Option (Nat × Bool)) (extensionRequested exceptionalAndReasoned : Bool) :
    OpinionEffect :=
  match received with
  | some (day, fav) =>
    if within day (opinionDeadline extensionRequested exceptionalAndReasoned) then
      (if fav then .favourable else .bindingUnfavourable)
    else .tacitConcordance
  | none => .tacitConcordance

/-- A late unfavourable opinion loses its binding force: it counts as concordance. -/
theorem late_unfavourable_is_concordance (day : Nat) (e x : Bool) (h : 60 < day) :
    opinionEffect (some (day, false)) e x = .tacitConcordance := by
  have : ¬ day ≤ opinionDeadline e x := by unfold opinionDeadline; split <;> omega
  simp [opinionEffect, within, this]

/-- An unfounded extension (no exceptional reasons) does not move the deadline: day 31 is already late. -/
theorem unfounded_extension_ineffective :
    opinionEffect (some (31, false)) true false = .tacitConcordance := by decide

/-! ## Art. 8-A: dispensation of requirements -/

/-- Source: DL 64/2007 [corpo] art. 8-A n.º 2 (vigor 2022-01-10). Grounds for dispensation: a) architectural or
structural impact; b) essential/innovative projects with safety of persons and goods safeguarded; c) manifest
cost-benefit disproportion, d) shareable functional areas of coupled responses, both with safety, service conditions
and quality safeguarded. -/
def dispensationGround (affectsArchitecture blocksEssentialProject personsGoodsSafe costDisproportion
    sharedAreas usersSafeAndQuality : Bool) : Bool :=
  affectsArchitecture || (blocksEssentialProject && personsGoodsSafe)
    || ((costDisproportion || sharedAreas) && usersSafeAndQuality)

/-- Source: DL 64/2007 [corpo] art. 8-A n.os 3 e 4 (vigor 2022-01-10). Dispensation in force: express decision
(`some granted`) or tacit grant when no express decision within 30 days; never where it compromises fire-safety
legislation. `ground` is the result of `dispensationGround`, relevant to the express decision. -/
def dispensationEffective (ground : Bool) (expressDecision : Option Bool) (daysElapsed : Nat)
    (compromisesFireSafety : Bool) : Bool :=
  !compromisesFireSafety &&
    match expressDecision with
    | some granted => granted && ground
    | none => !(within daysElapsed 30)

theorem tacit_ignores_grounds (d : Nat) (h : 30 < d) :
    dispensationEffective false none d false = true := by
  simp [dispensationEffective, within]; omega

theorem fire_safety_never_dispensed (g : Bool) (e : Option Bool) (d : Nat) :
    dispensationEffective g e d true = false := by simp [dispensationEffective]

/-! ## Art. 9 and 10: joint inspection and licence of use -/

/-- Source: DL 64/2007 [corpo] art. 9 n.º 1 (vigor 2022-01-10). The (optional) joint inspection takes place within
30 days after the interested parties communicate completion of the works. -/
def inspectionInTime (daysAfterCompletionNotice : Nat) : Bool := within daysAfterCompletionNotice 30

/-- A voting member of the commission (art. 9 n.º 2 a), b), d)). `vote = none` means absent. -/
structure Member where
  regularlyConvened : Bool
  vote : Option Bool
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 9 n.º 5 (vigor 2022-01-10). Absence of a member does not prevent the inspection
(nor the licence) when every absent member was regularly convened. -/
def absencesHarmless (ms : List Member) : Bool :=
  ms.all fun m => m.vote.isSome || m.regularlyConvened

/-- Source: DL 64/2007 [corpo] art. 9 n.º 7 (vigor 2022-01-10). The licence or authorisation of use cannot be granted
when the auto is unfavourable or any member casts a reasoned unfavourable vote. -/
def licenceNotBarred (autoFavourable : Bool) (ms : List Member) : Bool :=
  autoFavourable && ms.all fun m => m.vote != some false

/-- Each voting member has a veto: one unfavourable vote bars the licence whatever the others vote. -/
theorem single_veto (a : Bool) (m : Member) (ms : List Member) (h : m.vote = some false) :
    licenceNotBarred a (m :: ms) = false := by
  simp [licenceNotBarred, h]

/-- An absent (regularly convened) member cannot bar the licence. -/
theorem absent_member_no_veto (a : Bool) (ms : List Member) :
    licenceNotBarred a (⟨true, none⟩ :: ms) = licenceNotBarred a ms := by
  have h : ((none : Option Bool) != some false) = true := rfl
  simp [licenceNotBarred, h]

/-- Source: DL 64/2007 [corpo] art. 10 n.º 1 (vigor 2022-01-10). After an inspection finding the installation in
line with the approved project, the câmara issues the licence or authorisation of use within 30 days. -/
def licenceDue (inspected conformsToProject : Bool) (daysSinceInspection : Nat) : Bool :=
  inspected && conformsToProject && !(within daysSinceInspection 30)

/-! ## Art. 10-A: works exempt from prior control -/

/-- Source: DL 64/2007 [corpo] art. 10-A n.º 1 (vigor 2022-01-10). Exempt works must be communicated to the ISS
within 30 days after completion when they install/alter a response compatible with the licence of use, do not
prejudice the minimum requirements and do not change the response or its maximum capacity. -/
def exemptWorksRegime (compatibleWithLicence keepsMinimumRequirements changesResponseOrCapacity : Bool) : Bool :=
  compatibleWithLicence && keepsMinimumRequirements && !changesResponseOrCapacity

/-- Source: DL 64/2007 [corpo] art. 10-A n.º 1 (vigor 2022-01-10). Communication of exempt works is late once more
than 30 days have passed since completion. -/
def exemptWorksCommunicationLate (inRegime : Bool) (daysSinceCompletion : Nat) : Bool :=
  inRegime && !(within daysSinceCompletion 30)

/-- Source: DL 64/2007 [corpo] art. 10-A n.º 2 (vigor 2022-01-10). A response installed in an apartment or house is
compatible with a housing licence when it is of a listed (or similar) residential type and has capacity up to 20. -/
def compatibleWithHousing (residentialTypeInHousing : Bool) (capacity : Nat) : Bool :=
  residentialTypeInHousing && capacity ≤ 20

theorem housing_cliff : compatibleWithHousing true 20 = true ∧ compatibleWithHousing true 21 = false := by decide

/-- Source: DL 64/2007 [corpo] art. 10-A n.º 4 (vigor 2022-01-10). The signer of the termo de responsabilidade is
jointly liable with the promoter for damage caused by a serious or significant non-conformity. -/
def signerJointlyLiable (seriousNonconformity damageCaused : Bool) : Bool :=
  seriousNonconformity && damageCaused

/-! ## Art. 17-A: document conference -/

inductive ConferenceOutcome
  | conforming
  | awaitingElements
  | ceased
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 17-A n.os 1 a 3 (vigor 2022-01-10). Conference within 5 days; if conditions are
not met the ISS notifies (with express warning) for additional elements within 10 days; failure to regularise ends the
effects of the prior communication. `regularised = none` while the 10 days still run. -/
def conferenceOutcome (conforms warned : Bool) (daysSinceNotice : Nat) (regularised : Bool) :
    ConferenceOutcome :=
  if conforms then .conforming
  else if regularised then .conforming
  else if warned && !(within daysSinceNotice 10) then .ceased
  else .awaitingElements

/-- Source: DL 64/2007 [corpo] art. 17-A n.º 1 (vigor 2022-01-10). The conference of the documents of art. 16 is due
within 5 days. -/
def conferenceInTime (days : Nat) : Bool := within days 5

/-- Without the express warning of n.º 2 the cessation of n.º 3 cannot follow. -/
theorem no_cessation_without_warning (c : Bool) (d : Nat) (r : Bool) :
    conferenceOutcome c false d r ≠ .ceased := by
  unfold conferenceOutcome; cases c <;> cases r <;> simp

/-! ## Art. 18-A: prior communication with a period -/

/-- Source: DL 64/2007 [corpo] art. 18-A n.os 1, 4, 5 e 6 (vigor 2023-12-30). A residential response under
art. 15-A b) may start only after the 30 days for opposition; a reasoned opposition (based on irregularities found in
the visit) bars it. `oppositionDay = some d` when the ISS opposed on day d. -/
def mayStartOperating (daysSinceCommunication : Nat) (oppositionDay : Option Nat)
    (irregularitiesFound reasonedOnReport : Bool) : Bool :=
  30 < daysSinceCommunication &&
    match oppositionDay with
    | some d => !(within d 30 && irregularitiesFound && reasonedOnReport)
    | none => true

theorem never_before_30 (n : Nat) (o : Option Nat) (i r : Bool) (h : n ≤ 30) :
    mayStartOperating n o i r = false := by
  simp [mayStartOperating]; omega

/-- A late opposition (after day 30) does not prevent the start. -/
theorem late_opposition_ineffective (n d : Nat) (i r : Bool) (hn : 30 < n) (hd : 30 < d) :
    mayStartOperating n (some d) i r = true := by
  simp [mayStartOperating, within]; omega

/-! ## Art. 19-A: alterations -/

/-- Elements of the licence, art. 18 n.º 1 (read from the DB): a) name, b) location, c) managing entity,
d) social response, e) maximum capacity, f) date of issue. -/
inductive LicenceElement
  | name | location | manager | response | capacity | issueDate
  deriving DecidableEq, Repr

inductive AlterationRegime
  | communicateWithin30
  | priorCommunicationChapterII
  | none
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 19-A n.os 1 a 3 (vigor 2023-12-30). Changes to a), c), e) are communicated within
30 days; changes to b) and d) follow the chapter II regime and are communicated by prior communication. -/
def alterationRegime : LicenceElement → AlterationRegime
  | .name | .manager | .capacity => .communicateWithin30
  | .location | .response => .priorCommunicationChapterII
  | .issueDate => .none

/-- Source: DL 64/2007 [corpo] art. 19-A n.º 4 (vigor 2023-12-30). Changes to approved projects of equipment financed
under the PRR and PARES need no ISS appraisal of architecture or execution projects. -/
def needsIssProjectAppraisal (prrOrPares : Bool) : Bool := !prrOrPares

/-! ## Art. 20 and 21: suspension and lapse -/

/-- Strictly more than `k` years since `start` on date `now`. -/
def moreThanYears (start now : Date) (k : Nat) : Bool := decide ((yearsLater start k).key < now.key)

inductive AuthStatus
  | inForce
  | suspensionGround
  | lapsed
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 20 n.º 1 (vigor 2022-01-10). Source: DL 64/2007 [corpo] art. 21 n.º 1 (vigor
2022-01-10). Interruption for more than one year → suspension; more than five years or definitive cessation → lapse.
`interruptedSince = none` when operating. -/
def authStatus (interruptedSince : Option Date) (now : Date) (definitiveCessation : Bool) : AuthStatus :=
  if definitiveCessation then .lapsed
  else match interruptedSince with
    | none => .inForce
    | some s =>
      if moreThanYears s now 5 then .lapsed
      else if moreThanYears s now 1 then .suspensionGround
      else .inForce

/-- The lapse threshold implies the suspension threshold (the two grounds are nested). -/
theorem lapse_implies_suspension_ground (s n : Date) (h : moreThanYears s n 5 = true) :
    moreThanYears s n 1 = true := by
  simp [moreThanYears, yearsLater, Date.key] at *; omega

/-- Source: DL 64/2007 [corpo] art. 20 n.os 2 e 3 (vigor 2022-01-10). The suspension is decided if no answer is
filed within 10 days of notice of the proposal, or the contestation fails. -/
def suspensionDecided (answerDay : Option Nat) (contestationSucceeds : Bool) : Bool :=
  match answerDay with
  | some d => !(within d 10) || !contestationSucceeds
  | none => true

/-! ## Art. 30: reporting obligations -/

inductive Report
  | annualPricesAndStaff
  | internalRulesChange
  | elementChangeOrInterruption
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 30 n.º 2 a) a c) (vigor 2022-01-10). Timing of reports to the ISS, as days
relative to the event (negative = before): annual price list/staff maps (once a year, encoded as 365),
internal-rules changes at least 30 days before they take effect, element changes or interruption/cessation within
30 days after. -/
def reportOffset : Report → Int
  | .annualPricesAndStaff => 365
  | .internalRulesChange => -30
  | .elementChangeOrInterruption => 30

/-- Source: DL 64/2007 [corpo] art. 30 n.º 2 (vigor 2022-01-10). A report sent `sentAt` days relative to the event
(negative = before) complies. -/
def reportInTime (r : Report) (sentAt : Int) : Bool := decide (sentAt ≤ reportOffset r)

/-! ## Art. 31 and 34: supervision -/

/-- Source: DL 64/2007 [corpo] art. 31 n.º 2 (vigor 2022-01-10). At least one inspection every two years: the next
inspection is due no later than the same day two years after the last. -/
def inspectionOverdue (last now : Date) : Bool := moreThanYears last now 2

/-- Source: DL 64/2007 [corpo] art. 31 n.º 4 (vigor 2022-01-10). The period for correcting non-conformities must be at
least 10 days, where the safety of persons and goods is safeguarded. -/
def correctionPeriodValid (safetySafeguarded : Bool) (days : Nat) : Bool :=
  !safetySafeguarded || 10 ≤ days

/-- Source: DL 64/2007 [corpo] art. 34 (vigor 1900-01-01). Results of evaluation and inspection actions are
communicated to the managing entity within 30 days of their conclusion. -/
def resultsCommunicatedInTime (daysAfterConclusion : Nat) : Bool := within daysAfterConclusion 30

/-! ## Art. 39-B, 39-C, 39-E, 39-G, 39-I: coimas -/

/-- Source: DL 64/2007 [corpo] art. 39-B (vigor 1900-01-01). Very serious infractions, split as art. 39-E needs it:
alínea a) (operating without licence or valid authorisation) versus alíneas b) to k). -/
inductive Gravity
  | muitoGraveA
  | muitoGraveOthers
  | grave
  | leve
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 39-C (vigor 1900-01-01). The eight serious infractions, a) to h). -/
inductive GraveInfraction
  | noReplacementRequest30   -- a) name/manager change, 30 days
  | noLocationCapacityNotice -- b)
  | noInterruptionNotice30   -- c) 30 days
  | noInternalRulesNotice30  -- d) 30 days before
  | noAnnualMaps             -- e)
  | monthlyAttendanceData    -- f) only with a cooperation agreement
  | falsePriorCommunication  -- g)
  | noCriminalRecord         -- h)
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 39-C a), c), d) (vigor 1900-01-01). The deadline embedded in the infraction, as
days relative to the event (negative = before), where there is one. -/
def graveDeadline : GraveInfraction → Option Int
  | .noReplacementRequest30 => some 30
  | .noInterruptionNotice30 => some 30
  | .noInternalRulesNotice30 => some (-30)
  | _ => none

/-- The deadlines punished by 39-C c) and d) are exactly those of art. 30 n.º 2 c) and b). -/
theorem grave_matches_art30 :
    graveDeadline .noInterruptionNotice30 = some (reportOffset .elementChangeOrInterruption) ∧
    graveDeadline .noInternalRulesNotice30 = some (reportOffset .internalRulesChange) := by decide

/-- Source: DL 64/2007 [corpo] art. 39-E (vigor 1900-01-01). Base frame (min, max) in cents. -/
def frame : Gravity → Cents × Cents
  | .muitoGraveA => (2000000, 4000000)
  | .muitoGraveOthers => (500000, 1000000)
  | .grave => (250000, 500000)
  | .leve => (50000, 100000)

/-- Multiplier in sixths: ×1/2 for non-profit entities, ×4/3 on recidivism. -/
def factor6 (nonProfit recidivist : Bool) : Int :=
  (if nonProfit then 3 else 6) * (if recidivist then 4 else 3) / 3

/-- Source: DL 64/2007 [corpo] art. 39-G n.os 1 e 2 (vigor 1900-01-01). Applicable frame in sixths of a cent: both
limits halved for entities without profit aim, both raised by one third on recidivism (exact). -/
def frame6 (g : Gravity) (nonProfit recidivist : Bool) : Int × Int :=
  ((frame g).1 * factor6 nonProfit recidivist, (frame g).2 * factor6 nonProfit recidivist)

theorem frame_ordered (g : Gravity) (np r : Bool) : (frame6 g np r).1 ≤ (frame6 g np r).2 := by
  cases g <;> cases np <;> cases r <;> decide

/-- Same entity and flags: leve < grave ≤ muito grave b)-k) < muito grave a), touching only at grave max. -/
theorem grave_touches_muitoGraveOthers (np r : Bool) :
    (frame6 .leve np r).2 < (frame6 .grave np r).1 ∧
    (frame6 .grave np r).2 = (frame6 .muitoGraveOthers np r).1 ∧
    (frame6 .muitoGraveOthers np r).2 < (frame6 .muitoGraveA np r).1 := by
  cases np <;> cases r <;> decide

/-- Across flags the frames overlap: a recidivist leve maximum (1 333,33 €) exceeds a non-profit first grave
minimum (1 250 €). -/
theorem frames_overlap_across_flags :
    (frame6 .grave true false).1 < (frame6 .leve false true).2 := by decide

/-- Source: DL 64/2007 [corpo] art. 39-I n.º 2 (vigor 1900-01-01). Maximum in eighteenths of a cent: when the
calculable benefit exceeds the applicable maximum and there is no other way to remove it, the maximum rises to the
benefit, but by no more than one third of that maximum. -/
def effectiveMax18 (g : Gravity) (np r : Bool) (benefit : Cents) (noOtherMeans : Bool) : Int :=
  let m6 := (frame6 g np r).2
  if noOtherMeans && decide (benefit * 6 > m6) then min (benefit * 18) (m6 * 4) else m6 * 3

theorem effectiveMax_bounds (g : Gravity) (np r : Bool) (b : Cents) (o : Bool) :
    (frame6 g np r).2 * 3 ≤ effectiveMax18 g np r b o ∧
    effectiveMax18 g np r b o ≤ (frame6 g np r).2 * 4 := by
  have hpos : 0 ≤ (frame6 g np r).2 := by cases g <;> cases np <;> cases r <;> decide
  unfold effectiveMax18
  generalize (frame6 g np r).2 = m at *
  dsimp only
  split
  · rename_i h
    have hb : b * 6 > m := by simp at h; exact h.2
    unfold Cents at *
    rw [Int.min_def]; split <;> omega
  · omega

/-- Stacked on recidivism, the benefit uplift takes a private for-profit very-serious a) maximum from 40 000 € to
at most 71 111,11 € (16/9 of the base). -/
theorem stacked_uplift :
    effectiveMax18 .muitoGraveA false true 100000000 true = 4000000 * 18 * 16 / 9 := by decide

/-! ## Art. 39-H: accessory sanctions -/

inductive Accessory
  | interdiction | professionBan | subsidyLoss | closure | publication
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 39-H n.os 1 e 3 (vigor 1900-01-01). Accessory sanctions only with very serious or
serious infractions; a) and b) last at most three years from the final decision (`years` requested). -/
def accessoryAllowed (g : Gravity) (s : Accessory) (years : Nat) : Bool :=
  (g != .leve) &&
    match s with
    | .interdiction | .professionBan => years ≤ 3
    | _ => true

/-! ## Art. 40 and 48 -/

inductive PublicAct
  | startByPriorCommunication
  | authorisationEvent   -- issue, replacement, suspension, cessation or lapse
  | conviction
  | closureDecision
  | other
  deriving DecidableEq, Repr

/-- Source: DL 64/2007 [corpo] art. 40 n.º 1 (vigor 1900-01-01). Acts the ISS must publicise. -/
def mustPublicise : PublicAct → Bool
  | .other => false
  | _ => true

/-- Source: DL 64/2007 [corpo] art. 40 n.º 3 (vigor 1900-01-01). On closure, a notice is posted on the main door and
kept for 30 days. -/
def doorNoticeStillDue (closed : Bool) (daysPosted : Nat) : Bool := closed && daysPosted < 30

/-- Publication date (Diário da República n.º 52/2007, 2007-03-14, from the DB header). -/
def publication : Date := ⟨2007, 3, 14⟩

/-- Source: DL 64/2007 [corpo] art. 48 (vigor 1900-01-01). Entry into force 60 days after publication (counted as
`addDays publication 60`). -/
def entryIntoForce : Date := publication.addDays 60

theorem entryIntoForce_date : entryIntoForce = ⟨2007, 5, 13⟩ := by decide +kernel

end Law.Acts.DL_64_2007.P007
