import Law.Common

/-!
# Lei 115/2009 (Código da Execução das Penas e Medidas Privativas da Liberdade), batch 017

## Articles formalized (all in the anexo)
* art. 174 (council convened within 20 days of the end of instruction; hearing right after; who is notified).
* art. 175 n.º 3 (plano de reinserção social within 15 days, at the judge's discretion).
* art. 177 (Ministério Público's opinion within 5 days of the hearing; mandatory content of a grant; notification).
* art. 178 (suspension of the decision for at most three months).
* art. 180 (renewal of the instance: every 12 months; relatively indeterminate sentences: 1 year / 2 years).
* art. 181 (special deadlines when the conviction becomes final after day A − 90: 30-day instruction, halved periods).
* art. 185 (non-compliance incident in liberdade condicional: hearing within 10 days, unjustified absence counts as
  a hearing, who is notified / communicated).
* art. 188-C (expulsion: copy within 48 hours, appeal standing, scope, suspensive and urgent effect).
* art. 195 (non-compliance with a licença de saída: immediate arrest warrant on non-return; art. 185 n.ºs 2–6).
* art. 198 (prison services communicate decisions to the Ministério Público within 24 hours).
* art. 203 (impugnação: 8 days, 5 for disciplinary decisions; required content).
* art. 204 (despacho liminar within 5 days: reject if inadmissible or manifestly unfounded, otherwise admit).
* art. 205 n.ºs 1, 3 (5 days to respond; Ministério Público notified only when not the impugnante).
* art. 206 (decision notified; 5-day decision deadline for disciplinary impugnações).
* art. 209 (new decision within 5 days or execution in the period the sentence fixes).
* art. 212 (petition for execution within 15 days after the art. 209 period; 5 days to perfect; no rejection).
* art. 213 (8 days to answer; Ministério Público notified only when not the petitioner).
* art. 216 (who may request modification of the execution of the prison sentence).
* art. 218 (Ministério Público 2 days when not the applicant; judge decides within 2 days).
* art. 222-D (incidents in regime de permanência na habitação: art. 185 applies; appeal under art. 186 without
  suspensive effect).
* art. 224 (pardon request filed until 30 June of each year).
* art. 225 (pardon instruction: elements requested in 5 days; 90 days, extendable to at most 120).
* art. 226 (Ministério Público 5 days, judge 8 days).

## Triaged
Art. 222-C (organisational, see the triage file).

## Modelling choices and readings
* Procedural days are day numbers (`Nat`), counted as calendar days; art. 152 n.º 2 (read in this session) sends the
  counting to the civil procedure law, which is not formalized here. "Within N days after x" is `x < y ≤ x + N`
  ("um dos 20 dias seguintes", "num dos 10 dias posteriores") or `y ≤ x + N`.
* Hours (arts. 188-C n.º 3, 198) are counted in hours from the triggering act.
* Months (arts. 178, 180) shift the calendar date by whole months, clamping the day to the end of the month; the
  statute does not say how a missing day is handled.
* Art. 181 b) halves the periods of arts. 174 n.º 1 (20), 175 n.º 3 (15) and 177 n.º 1 (5). The halves of 15 and 5
  are 7,5 and 2,5 days; the statute gives no rounding. Two readings (`Rounding.down`, `Rounding.up`) are kept and
  `halved_readings_differ` gives the exact periods where they differ (not a finding: half a day changes at most the
  last day of a short period; recorded as a note for the reviewer).
* Art. 181 trigger: "transitar em julgado após o 90.º dia anterior à data admissível" is read as
  `admissible < transit + 90`, i.e. strictly after day `admissible − 90`.
* Art. 180 n.º 1 «por mais de um ano»: one year and one day is already more. The input has the whole
  months of prison still to serve and the days beyond them.
* Art. 180 n.º 2 b) is read as: the first renewal two years after the continuation starts, then each further year
  while liberdade condicional is not granted.
* Art. 216 b) "familiar" is an input (the statute does not define the degree).
* Judgment calls ("se o considerar oportuno", "inadmissível ou manifestamente improcedente", "fundamentadamente",
  "excepcionalmente", "falta injustificada") are `Bool` inputs.

## Notes (not findings)
* Art. 195 n.º 1 refers to "a comunicação referida no número anterior", but it is its own n.º 1; the communication is
  the one in art. 194 (read in this session). Harmless slip.
* Art. 185 n.º 7 notifies "o recluso" although in liberdade condicional the person is "o condenado" (n.º 2).
* Art. 195 n.º 3 does not communicate a revocation of a licença de saída to the identificação criminal services,
  whereas art. 185 n.º 7 does for liberdade condicional (`saida_revocation_not_to_registo` vs
  `lc_revocation_to_registo`); art. 195 n.º 2 imports only n.ºs 2 to 6 of art. 185, so this is consistent.
* Art. 222-D n.º 5 keeps art. 186 (read in this session) for appeals, "exceto quanto ao efeito suspensivo": a
  revocation of the regime de permanência na habitação is appealable without suspensive effect, unlike a revocation
  of liberdade condicional (`rph_vs_lc_appeal`).

## Findings
None.

## Left out
Art. 174 n.º 1 venue/hour, art. 175 n.ºs 1, 2, 4 (the council's vote has no threshold; its opinion is advisory),
art. 177 n.º 2 b) content of CP arts. 61 n.º 5 / 90 n.º 2 (not read; the date is an input), art. 185 n.ºs 1, 3, 5, 6,
8, art. 188-C n.º 2 list of services, art. 195 n.º 4 cômputo, art. 205 n.ºs 2, 4, art. 209 n.º 2, art. 213 n.º 2,
art. 225 n.ºs 1, 3.
-/

namespace Law.Acts.Lei_115_2009.P017

open Law

/-! ## Calendar helper -/

/-- Shift a date by whole months, clamping the day to the last day of the target month. -/
def shiftMonths (t : Date) (k : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) + k
  let y := idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Parties notified or communicated -/

/-- Parties and services that the articles of this batch notify or inform. -/
inductive Party
  | mp | condenado | defensor | estabelecimento | reinsercao | outrosServicosExecucao
  | identificacaoCriminal | sef | autorDecisao | afetados
  deriving DecidableEq, Repr

/-! ## Liberdade condicional: arts. 174, 175, 177, 178, 181 -/

/-- Rounding readings for the halved periods of art. 181 b). -/
inductive Rounding | down | up
  deriving DecidableEq, Repr

/-- Halve a period of days under a rounding reading. -/
def halve (r : Rounding) (n : Nat) : Nat :=
  match r with
  | .down => n / 2
  | .up => (n + 1) / 2

/-- Source: Lei 115/2009 [anexo] art. 181 (vigor 1900-01-01). The special regime applies when the conviction becomes
final after the 90th day before the date admissible for liberdade condicional. -/
def specialRegime (transit admissible : Nat) : Bool := decide (admissible < transit + 90)

/-- Source: Lei 115/2009 [anexo] art. 181 a) (vigor 1900-01-01). In the special regime the instruction ends at the
latest 30 days after receipt of the elements of CPP art. 477. -/
def specialInstructionOk (reception closing : Nat) : Prop := closing ≤ reception + 30

/-- Source: Lei 115/2009 [anexo] art. 174 n.º 1 (vigor 1900-01-01). Council convened for one of the 20 days after the
despacho (halved under art. 181 b)). -/
def art174Days (special : Bool) (r : Rounding) : Nat := if special then halve r 20 else 20

/-- Source: Lei 115/2009 [anexo] art. 174 n.º 1 (vigor 1900-01-01). The council meets on one of the days following the
despacho within the period, and the hearing of the recluso takes place right after it (same day). -/
def councilOk (special : Bool) (r : Rounding) (despacho council hearing : Nat) : Prop :=
  despacho < council ∧ council ≤ despacho + art174Days special r ∧ hearing = council

/-- Source: Lei 115/2009 [anexo] art. 174 n.º 2 (vigor 1900-01-01). The despacho is notified to the Ministério
Público, the recluso and his defender (if any), and communicated to the prison and to reinserção social. -/
def notified174 (hasDefender : Bool) : Party → Bool
  | .mp | .condenado | .estabelecimento | .reinsercao => true
  | .defensor => hasDefender
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 175 n.º 3 (vigor 1900-01-01). If the judge finds it opportune with a view to
regime de prova, the plano de reinserção social is requested with a 15-day period (halved under art. 181 b)).
`none` = no plan requested. -/
def planDays (judgeOpportune special : Bool) (r : Rounding) : Option Nat :=
  if judgeOpportune then some (if special then halve r 15 else 15) else none

/-- Source: Lei 115/2009 [anexo] art. 177 n.º 1 (vigor 1900-01-01). The Ministério Público's opinion is due within the
five days after the hearing (halved under art. 181 b)). -/
def mpOpinionDays (special : Bool) (r : Rounding) : Nat := if special then halve r 5 else 5

/-- Content of a decision granting liberdade condicional. -/
structure GrantDecision where
  endDate : Option Nat
  fiveYearDate : Option Nat
  conditionsFixed : Bool
  planApproved : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 177 n.º 2 (vigor 1900-01-01). A grant fixes the end date, the five-year date
when the CP case applies (`fiveYearCase`), the conditions, and approves the plan if regime de prova is imposed. -/
def grantComplete (fiveYearCase regimeProva : Bool) (g : GrantDecision) : Bool :=
  g.endDate.isSome && (!fiveYearCase || g.fiveYearDate.isSome) && g.conditionsFixed &&
  (!regimeProva || g.planApproved)

/-- Source: Lei 115/2009 [anexo] art. 177 n.º 3 (vigor 1900-01-01). Notified to recluso, defender, Ministério
Público; after becoming final communicated to prison and reinserção social, and, on a grant, to the other services
and to the identificação criminal services. -/
def informed177 (granted : Bool) : Party → Bool
  | .mp | .condenado | .defensor | .estabelecimento | .reinsercao => true
  | .outrosServicosExecucao | .identificacaoCriminal => granted
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 178 (vigor 1900-01-01). The decision may be suspended for at most three months,
for one of the stated purposes (verification of circumstances, plan). -/
def suspensionOk (purposeStated : Bool) (start stop : Date) : Bool :=
  purposeStated && decide (stop ≤ shiftMonths start 3)

/-- Source: Lei 115/2009 [anexo] art. 180 n.º 1 (vigor 1900-01-01). Determinate sentence: when liberdade condicional
was refused and the prison continues for more than a year, the instance renews 12 months after the
previous decision.

`remainingDays`: days beyond the whole months. -/
def renewal180 (remainingMonths remainingDays : Nat) (previousDecision : Date) : Option Date :=
  if 12 < remainingMonths ∨ (remainingMonths = 12 ∧ 0 < remainingDays)
  then some (shiftMonths previousDecision 12) else none

/-- With one year and ten days still to serve the instance renews; with one year to the day not. -/
example : renewal180 12 10 ⟨2025, 3, 10⟩ = some ⟨2026, 3, 10⟩ ∧
    renewal180 12 0 ⟨2025, 3, 10⟩ = none := by decide

/-- Triggers of art. 180 n.º 2 for relatively indeterminate sentences. -/
inductive IndetTrigger
  | refused            -- a) "não concessão"
  | revoked            -- b) start of the continuation after revocation
  | refusedAfterRenewal -- b) second sentence: each later refusal
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 180 n.º 2 (vigor 1900-01-01). Relatively indeterminate sentence, until the
concrete sentence is served: renewal one year after a refusal, two years after the continuation that follows a
revocation, then each further year. `none` once the concrete sentence is served. -/
def renewal180Indet (concreteServed : Bool) (t : IndetTrigger) (from_ : Date) : Option Date :=
  if concreteServed then none else
  match t with
  | .refused | .refusedAfterRenewal => some (shiftMonths from_ 12)
  | .revoked => some (shiftMonths from_ 24)

/-- Under art. 181 b), 20 halves to 10 under both readings, but 15 and 5 give 7/8 and 2/3 days. -/
theorem halved_readings_differ :
    art174Days true .down = art174Days true .up ∧
    planDays true true .down = some 7 ∧ planDays true true .up = some 8 ∧
    mpOpinionDays true .down = 2 ∧ mpOpinionDays true .up = 3 := by decide

/-- Normal track (art. 173 n.º 2, instruction closed at least 60 days before the admissible date, read this session):
the council and the Ministério Público's opinion fit at least 35 days before the admissible date. -/
theorem normal_track_fits (admissible closing council hearing opinion : Nat) (r : Rounding)
    (hc : closing + 60 ≤ admissible) (h1 : councilOk false r closing council hearing)
    (h2 : opinion ≤ hearing + mpOpinionDays false r) : opinion + 35 ≤ admissible := by
  unfold councilOk art174Days at h1; unfold mpOpinionDays at h2; simp at h1 h2; omega

/-- Special track: from receipt of the elements, the Ministério Público's opinion comes within 43 days at most
(30 + 10 + 3), under either rounding. -/
theorem special_track_bound (reception closing council hearing opinion : Nat) (r : Rounding)
    (h0 : specialInstructionOk reception closing) (h1 : councilOk true r closing council hearing)
    (h2 : opinion ≤ hearing + mpOpinionDays true r) : opinion ≤ reception + 43 := by
  unfold specialInstructionOk at h0; unfold councilOk art174Days at h1; unfold mpOpinionDays at h2
  cases r <;> simp [halve] at h1 h2 <;> omega

/-- The special regime starts exactly where the art. 173 n.º 1 lead time (90 days) can no longer be met after the
conviction is final. -/
theorem special_regime_iff (transit admissible : Nat) (h : 90 ≤ admissible) :
    specialRegime transit admissible = true ↔ admissible - 90 < transit := by
  unfold specialRegime; simp; omega

/-- A grant that imposes regime de prova without approving a plan is incomplete. -/
theorem grant_needs_plan (f : Bool) (g : GrantDecision) (h : g.planApproved = false) :
    grantComplete f true g = false := by
  unfold grantComplete; simp [h]

/-! ## Non-compliance incidents: arts. 185, 195, 222-D -/

/-- Source: Lei 115/2009 [anexo] art. 185 n.º 2 (vigor 1900-01-01). The hearing is set for one of the 10 days after
the notification of the opening. -/
def incidentHearingOk (opening hearing : Nat) : Prop := opening < hearing ∧ hearing ≤ opening + 10

/-- Attendance of the convicted person at the hearing. -/
inductive Attendance | present | absentJustified | absentUnjustified
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 185 n.º 4 (vigor 1900-01-01). An unjustified absence counts as an actual
hearing for all legal purposes. -/
def heard : Attendance → Bool
  | .present | .absentUnjustified => true
  | .absentJustified => false

/-- Source: Lei 115/2009 [anexo] art. 185 n.º 2 (vigor 1900-01-01). Opening notified to the Ministério Público,
reinserção social, the other services, the condenado and his defender. -/
def notified185Opening : Party → Bool
  | .mp | .reinsercao | .outrosServicosExecucao | .condenado | .defensor => true
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 185 n.º 7 (vigor 1900-01-01). The decision goes to recluso, defender and
Ministério Público; after it is final to prison, reinserção social and other services, and, on revocation, to the
identificação criminal services. -/
def informed185 (revoked : Bool) : Party → Bool
  | .mp | .condenado | .defensor | .estabelecimento | .reinsercao | .outrosServicosExecucao => true
  | .identificacaoCriminal => revoked
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 195 n.º 1 (vigor 1900-01-01). If the incident is based on the recluso not
returning in time from a licença de saída, the judge orders an arrest warrant at once. -/
def immediateWarrant (notReturned : Bool) : Bool := notReturned

/-- Source: Lei 115/2009 [anexo] art. 195 n.º 2 (vigor 1900-01-01). Art. 185 n.ºs 2 to 6 apply: same 10-day hearing
window and the same effect of an unjustified absence. -/
def saidaHearingOk (opening hearing : Nat) : Prop := incidentHearingOk opening hearing

/-- Source: Lei 115/2009 [anexo] art. 195 n.º 3 (vigor 1900-01-01). The decision goes to recluso, defender and
Ministério Público, and after it is final to prison and reinserção social only. -/
def informed195 : Party → Bool
  | .mp | .condenado | .defensor | .estabelecimento | .reinsercao => true
  | _ => false

theorem lc_revocation_to_registo : informed185 true .identificacaoCriminal = true := rfl
theorem saida_revocation_not_to_registo : informed195 .identificacaoCriminal = false := rfl

/-- Effects of an appeal. -/
structure AppealEffect where
  suspensive : Bool
  urgent : Bool
  deriving DecidableEq, Repr

/-- Art. 186 n.º 3 (read this session, outside the batch): an appeal against revocation of liberdade condicional is
suspensive and urgent.
Source: Lei 115/2009 [anexo] art. 186 n.º 3 (vigor 1900-01-01). -/
def lcRevocationAppeal : AppealEffect := ⟨true, true⟩

/-- Source: Lei 115/2009 [anexo] art. 222-D n.º 5 (vigor 2017-11-21). The decision maintaining or revoking the regime
de permanência na habitação is appealable under art. 186, except for the suspensive effect. -/
def rphRevocationAppeal : AppealEffect := { lcRevocationAppeal with suspensive := false }

/-- Source: Lei 115/2009 [anexo] art. 222-D n.º 3 (vigor 2017-11-21). The incident starts with the communication of
n.ºs 1–2 (gross or repeated breach; new crime) and follows art. 185: same hearing window. -/
def rphHearingOk (grossOrRepeated newConviction : Bool) (opening hearing : Nat) : Prop :=
  (grossOrRepeated || newConviction) = true ∧ incidentHearingOk opening hearing

theorem rph_vs_lc_appeal :
    rphRevocationAppeal.suspensive = false ∧ lcRevocationAppeal.suspensive = true ∧
    rphRevocationAppeal.urgent = true := by decide

/-! ## Expulsion: art. 188-C -/

/-- Source: Lei 115/2009 [anexo] art. 188-C n.º 3 (vigor 2013-03-23). On request of the condenado or the Ministério
Público, a copy of the recording or record is delivered within 48 hours. -/
def copyOnTime (requestHour deliveryHour : Nat) : Prop := deliveryHour ≤ requestHour + 48

/-- Source: Lei 115/2009 [anexo] art. 188-C n.º 5 (vigor 2013-03-23). Only the Ministério Público and the condenado may
appeal. -/
def mayAppealExpulsion : Party → Bool
  | .mp | .condenado => true
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 188-C n.ºs 4, 6 (vigor 2013-03-23). The appeal is limited to granting or refusing
execution of the expulsion, and is suspensive and urgent. -/
def expulsionAppeal (onlyOnExpulsionQuestion : Bool) : Option AppealEffect :=
  if onlyOnExpulsionQuestion then some ⟨true, true⟩ else none

/-- Source: Lei 115/2009 [anexo] art. 188-C n.ºs 1, 2 (vigor 2013-03-23). Decision notified to condenado, defender and
Ministério Público; an order to execute is, once final, also communicated to prison, identificação criminal, SEF
and the other services. -/
def informed188C (executes : Bool) : Party → Bool
  | .mp | .condenado | .defensor => true
  | .estabelecimento | .identificacaoCriminal | .sef | .outrosServicosExecucao => executes
  | _ => false

/-! ## Verification of legality and impugnação: arts. 198, 203–206, 209, 212, 213 -/

/-- Source: Lei 115/2009 [anexo] art. 198 (vigor 1900-01-01). Decisions subject to verification of legality are
communicated to the Ministério Público immediately, within 24 hours. -/
def communicationOnTime (decisionHour commHour : Nat) : Prop := commHour ≤ decisionHour + 24

/-- Source: Lei 115/2009 [anexo] art. 203 n.º 1 (vigor 1900-01-01). Period to challenge from the communication or
notification: 8 days, or 5 for a disciplinary decision. -/
def impugnacaoDays (disciplinary : Bool) : Nat := if disciplinary then 5 else 8

/-- Source: Lei 115/2009 [anexo] art. 203 n.º 1 (vigor 1900-01-01). Timeliness of an impugnação. -/
def impugnacaoOnTime (disciplinary : Bool) (notification filing : Nat) : Prop :=
  filing ≤ notification + impugnacaoDays disciplinary

/-- Matter of an impugnação. -/
structure Impugnacao where
  hasSummary : Bool
  hasConclusion : Bool
  onFacts : Bool
  indicatesEvidence : Bool
  onLaw : Bool
  specifiesNorms : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 203 n.ºs 2–4 (vigor 1900-01-01). No special form, but a summary of reasons and a
conclusion; evidence when on facts; the violated norms when on law. -/
def impugnacaoWellFormed (i : Impugnacao) : Bool :=
  i.hasSummary && i.hasConclusion && (!i.onFacts || i.indicatesEvidence) && (!i.onLaw || i.specifiesNorms)

/-- Outcome of the despacho liminar. -/
inductive Liminar | reject | admitted | invitePerfect
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 204 (vigor 1900-01-01). Within five days the judge rejects an inadmissible or
manifestly unfounded impugnação, otherwise admits it; he may instead invite the impugnante to perfect a defective one
(n.º 2). -/
def despachoLiminar (inadmissible manifestlyUnfounded defective invite : Bool) : Liminar :=
  if inadmissible || manifestlyUnfounded then .reject
  else if defective && invite then .invitePerfect
  else .admitted

/-- Source: Lei 115/2009 [anexo] art. 204 n.º 1 (vigor 1900-01-01). The despacho is due within five days of receipt. -/
def liminarOnTime (receipt despacho : Nat) : Prop := despacho ≤ receipt + 5

/-- Source: Lei 115/2009 [anexo] art. 205 n.º 1 (vigor 1900-01-01). After admission, the author of the decision and the
Ministério Público (when not the impugnante) are notified to respond within five days. -/
def notified205 (mpIsImpugnante : Bool) : Party → Bool
  | .autorDecisao => true
  | .mp => !mpIsImpugnante
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 205 n.º 1 (vigor 1900-01-01). Period to respond. -/
def responseDays : Nat := 5

/-- Source: Lei 115/2009 [anexo] art. 205 n.º 3 (vigor 1900-01-01). For a disciplinary impugnação the registry, with no
despacho, requests the disciplinary file and the medical report if any. -/
def requestDisciplinaryFile (disciplinary : Bool) : Bool := disciplinary

/-- Art. 152 n.º 1 (read this session): default period of 10 days for any procedural act "salvo disposição legal em
contrário". Source: Lei 115/2009 [anexo] art. 152 n.º 1 (vigor 1900-01-01). -/
def defaultDays : Nat := 10

/-- Source: Lei 115/2009 [anexo] art. 206 n.º 2 (vigor 1900-01-01). Five days to decide a disciplinary impugnação;
otherwise the art. 152 n.º 1 default applies. -/
def decisionDays (disciplinary : Bool) : Nat := if disciplinary then 5 else defaultDays

/-- Source: Lei 115/2009 [anexo] art. 206 n.º 1 (vigor 1900-01-01). Decision notified to the Ministério Público, the
recluso, the author of the act and other affected entities. -/
def notified206 : Party → Bool
  | .mp | .condenado | .autorDecisao | .afetados => true
  | _ => false

/-- A disciplinary impugnação runs faster at every judicial step than an ordinary one. -/
theorem disciplinary_faster :
    impugnacaoDays true < impugnacaoDays false ∧ decisionDays true < decisionDays false := by decide

/-- How the author of the annulled decision must comply. -/
inductive Compliance
  | newDecision            -- a) new decision, within 5 days
  | executeSentence (n : Nat) -- b) execute in the period the sentence fixes
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 209 n.º 1 (vigor 1900-01-01). Period (days from the sentence) to comply. -/
def complianceDays : Compliance → Nat
  | .newDecision => 5
  | .executeSentence n => n

/-- Source: Lei 115/2009 [anexo] art. 212 n.º 1 (vigor 1900-01-01). If the services do not execute in the art. 209
period, the impugnante may petition for execution in the 15 following days. -/
def petitionWindow (c : Compliance) (sentence petition : Nat) (executed : Bool) : Prop :=
  executed = false ∧ sentence + complianceDays c < petition ∧ petition ≤ sentence + complianceDays c + 15

/-- Outcome of a timely petition for execution. -/
inductive PetitionOutcome | proceeds | invitePerfect
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 212 n.ºs 2–3 (vigor 1900-01-01). A petition that does not specify the acts
needed is not rejected: it proceeds, or the judge invites perfection within five days. -/
def petitionOutcome (specifiesActs invite : Bool) : PetitionOutcome :=
  if !specifiesActs && invite then .invitePerfect else .proceeds

/-- Source: Lei 115/2009 [anexo] art. 212 n.º 3 (vigor 1900-01-01). Period to perfect. -/
def perfectDays : Nat := 5

/-- Source: Lei 115/2009 [anexo] art. 213 n.º 1 (vigor 1900-01-01). The obliged entity answers in eight days; the
Ministério Público is notified when it is not the petitioner. -/
def notified213 (mpIsPetitioner : Bool) : Party → Bool
  | .autorDecisao => true
  | .mp => !mpIsPetitioner
  | _ => false

/-- Source: Lei 115/2009 [anexo] art. 213 n.º 1 a) (vigor 1900-01-01). Answer period. -/
def answerDays : Nat := 8

/-- After a new-decision duty (art. 209 a)), a petition for execution is possible only from day 6 to day 20 after the
sentence. -/
theorem petition_window_new_decision (s p : Nat) :
    petitionWindow .newDecision s p false ↔ s + 6 ≤ p ∧ p ≤ s + 20 := by
  unfold petitionWindow complianceDays; simp; omega

/-- A complete petition is never sent back for perfection. -/
theorem complete_petition_proceeds (i : Bool) : petitionOutcome true i = .proceeds := by
  cases i <;> rfl

/-! ## Modification of execution: arts. 216, 218 -/

/-- Who may apply. -/
inductive Applicant
  | condenado | spouseOrPartner | familiar | mp | director | other
  deriving DecidableEq, Repr

/-- Source: Lei 115/2009 [anexo] art. 216 (vigor 1900-01-01). Standing to request modification of the execution: the
condenado, the spouse or partner (same or other sex) or a relative, and the Ministério Público (of its own motion or on
a reasoned proposal, e.g. of the prison director). -/
def hasStanding : Applicant → Bool
  | .condenado | .spouseOrPartner | .familiar | .mp => true
  | .director | .other => false

/-- The director cannot apply himself; his proposal goes through the Ministério Público. -/
theorem director_via_mp : hasStanding .director = false ∧ hasStanding .mp = true := by decide

/-- Source: Lei 115/2009 [anexo] art. 218 (vigor 1900-01-01). After instruction: Ministério Público's opinion within
2 days unless it is the applicant, then decision within 2 days of the last step. -/
def modificationOnTime (mpIsApplicant : Bool) (endInstr mpOpinion lastStep decision : Nat) : Prop :=
  (mpIsApplicant = true ∨ (endInstr < mpOpinion ∧ mpOpinion ≤ endInstr + 2)) ∧ decision ≤ lastStep + 2

/-! ## Pardon (indulto): arts. 224–226 -/

/-- Source: Lei 115/2009 [anexo] art. 224 (vigor 1900-01-01). The request or proposal goes to the Presidente da
República and may be filed until 30 June of each year. -/
def pardonFiledOnTime (t : Date) : Bool := t.m < 6 || (t.m == 6 && t.d ≤ 30)

/-- For a valid date, the 30 June cut-off is exactly "month at most June". -/
theorem pardon_cutoff_month (t : Date) (hv : t.valid = true) : pardonFiledOnTime t = true ↔ t.m ≤ 6 := by
  unfold Date.valid at hv; unfold pardonFiledOnTime
  simp at hv
  obtain ⟨⟨⟨_, _⟩, _⟩, hd⟩ := hv
  by_cases h6 : t.m = 6
  · simp [h6, Date.daysInMonth] at hd ⊢; omega
  · simp [h6]; omega

/-- Source: Lei 115/2009 [anexo] art. 225 n.º 2 (vigor 1900-01-01). Elements the registry requests (within five days):
prison items only if deprived of liberty, health information only if the request rests on health. -/
def elementsRequested (deprived healthGrounds : Bool) : List String :=
  (if deprived then ["processo individual", "relatório dos serviços prisionais", "parecer do director"] else []) ++
  ["relatório de reinserção social"] ++
  (if healthGrounds then ["informação de saúde"] else []) ++
  ["registo criminal", "sentença", "cômputo homologado"]

/-- Source: Lei 115/2009 [anexo] art. 225 n.º 2 (vigor 1900-01-01). Request period. -/
def requestElementsDays : Nat := 5

/-- Source: Lei 115/2009 [anexo] art. 225 n.ºs 4–5 (vigor 1900-01-01). Instruction within 90 days of autuação,
exceptionally extended by a reasoned judge's decision up to 120 days. -/
def pardonInstructionLimit (extended : Bool) (extension : Nat) : Nat :=
  if extended then max 90 (min 120 extension) else 90

/-- Source: Lei 115/2009 [anexo] art. 226 (vigor 1900-01-01). Ministério Público's opinion within five days of the end
of instruction, then the judge pronounces within eight days and sends the file to the Minister. -/
def pardonTailOk (endInstr mpOpinion judge : Nat) : Prop :=
  mpOpinion ≤ endInstr + 5 ∧ judge ≤ mpOpinion + 8

/-- From autuação, the file reaches the Minister after at most 133 days (120 + 5 + 8). -/
theorem pardon_max_timeline (autuacao endInstr mp judge ext : Nat) (b : Bool)
    (h1 : endInstr ≤ autuacao + pardonInstructionLimit b ext) (h2 : pardonTailOk endInstr mp judge) :
    judge ≤ autuacao + 133 := by
  unfold pardonInstructionLimit at h1; unfold pardonTailOk at h2
  cases b <;> simp at h1 <;> omega

end Law.Acts.Lei_115_2009.P017
