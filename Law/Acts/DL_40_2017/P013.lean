import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Frames

/-!
# DL 40/2017 — regime of aquaculture establishments (TAA) (batch 013)

Source: `DL 40/2017 [decreto]` in `data/dre.sqlite3`.

## Articles formalized
* art. 4 (vigor 2023-09-26): coordinating entity by type of water (transition waters go with marine
  waters), 5-day designation of the gestor (n.º 3 a)).
* art. 6 (vigor 2023-09-26): which entities must give an opinion, binding vs non-binding (n.º 2:
  more than 10 years of continuous, unchanged, validly titled operation), 15-day opinion period,
  5-day period of the mayor, interoperability platform and its fallback.
* art. 8 (vigor 2023-09-26): comunicação prévia com prazo: 20-day period, start of count (n.ºs 1, 9),
  2-day dispatch, habilitation on silence, no new TAQ on re-submission, validity 25 / 10 years.
* art. 11 (vigor 2023-09-26): opening of blue-licensing candidatures (10 days, at least 30 days).
* art. 12 (vigor 2023-09-26): blue licensing timeline, competition on 2+ candidatures, licence
  ≤ 25 years and ≤ 50 years with renewals.
* art. 13 (vigor 1900-01-01): general licensing timeline, renotification and discontinuance (n.º 5),
  unfavourable-opinion loop, competition, validity ≤ 25 / ≤ 10 years.
* arts. 13-A (vigor 1900-01-01), 13-B, 13-C, 13-D (vigor 2023-09-26): competitive procedure:
  deadlines, survival of the old title, extinction on unfavourable opinion, admission of proposals,
  weighted scoring, hearing ≥ 5 days, right of preference.
* art. 19 (vigor 2023-09-26): transfer of the TAA (30 days in advance; 90 days after habilitação).
* art. 20 (vigor 2023-09-26): renewal (private vs public domain), request 6 months ahead, 10-day decision.
* art. 21 (vigor 2023-09-26): the 14 grounds of extinction and discretionary cassação.
* art. 22 (vigor 2017-04-05): caução, its dispensations, forms, release within 10 days.
* art. 25-A (vigor 1900-01-01): support facilities in REN/RAN: ≤ 2 % of the area and ≤ 1000 m².
* art. 26 (vigor 1900-01-01): installation start ≤ 12 months, conclusion ≤ 2 years, +1 year, exploration
  ≤ 1 year after conclusion.
* art. 27 (vigor 1900-01-01): harvest of wild specimens ≤ 30 % of annual production.
* art. 28-A (vigor 1900-01-01): restocking sources, bivalve capture, 30-day tacit approval.
* art. 32 (vigor 1900-01-01): production register by 15 March of the following year.
* art. 33 (vigor 1900-01-01): inspection grounds, 5 days' notice.
* art. 36 (vigor 1900-01-01): coima frames (3 classes × natural/legal), attempt, negligence.
* art. 37 (vigor 1900-01-01): accessory sanctions, 2-year cap for b)–e).
* art. 39 (vigor 1900-01-01): competence to instruct and to apply coimas.
* art. 40 (vigor 1900-01-01): destination of coimas (60/10/10/10/10; 60 to the region, 40 to the entities).

## Modelling choices
* Periods in days are counted as elapsed days between day indices (`Nat`); the statute does not say
  here whether they are working days (the CPA rules are outside the batch). A period of `k` days from
  a trigger on day `t` ends on day `t + k` (the trigger day is not counted). Months/years are counted
  in whole months, except in art. 21 n.º 1 e).
* Art. 21 n.º 1 e): «interrupção ... por período superior a dois anos» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): from the day after the one on which the two years end.
* Judgments ("devidamente fundamentados", "pode dispensar", n.º 1 renewal criteria of art. 20) are `Bool`
  inputs. Money in cents, shares in milli-percent (`Rate`).
* Art. 36 n.º 4 (attempt «especialmente atenuada») reuses `Law.Coimas.attenAllows` (RGCO art. 18 n.º 3).

## Findings
* `art13_n11_readings_differ`: depends on the reading. Art. 13 n.º 11 says «No prazo de 10 dias
  contados do termo dos prazos referidos no n.º 3 do artigo 6.º ou no n.º 9, consoante o caso, a
  entidade coordenadora profere decisão no prazo de dois dias». The three deadlines that it may give
  have different last days for every trigger. Art. 12 n.º 4, on blue licensing, only says «no prazo
  de 10 dias».
  - the two periods are for the same decision: it is due in 10 days or in 2, and the text does not
    choose;
  - the two periods follow each other, 10 days to prepare the decision and two to give it: it is due
    in 12 days. No defect.

## Notes (not findings)
* art. 8 n.º 5 habilitates «estabelecimento de culturas em águas marinhas e em águas interiores», omitting
  the estabelecimentos conexos that n.º 1 covers; n.º 1 already lets the declaration start them. Its
  wording «a entidade coordenadora e nenhuma das entidades … se pronunciem desfavoravelmente» is read
  as "neither the coordinator nor any entity".
* art. 12 n.º 6 and art. 13 n.º 13 refer to «a decisão prevista no número anterior», but the decision is
  in art. 12 n.º 4 / art. 13 n.º 11 (the previous numbers deal with competition). Harmless.
* art. 13-A n.ºs 3 and 5 refer to «os n.os 10 e seguintes do artigo 13.º», whereas the unfavourable-opinion
  loop is in art. 13 n.ºs 8–9; n.º 11 (decision) does cite n.º 9, so the loop is reached anyway.
* art. 20 n.º 1 (private domain) renews «por iguais períodos», n.º 2 (public domain) «por igual período»
  (singular); modelled as unlimited vs one renewal (`renewal_public_once_private_unbounded`), noted only.
* art. 37 n.º 2 caps the duration of sanction d) (extinction of
  the TAA) at two years, although extinction has no duration. Noted.
* art. 25-A n.º 2 has no main verb («as instalações de apoio, consideradas como …, sendo preferencialmente
  …, com uma área máxima …»); read as imposing the 2 % / 1000 m² limit.
* art. 27 n.º 2: grammatically «a área … não ultrapasse 30 %»; read as the harvested wild specimens. Whether
  «produção total anual» includes the wild harvest changes the cap (`wild_readings`): 30 % of the total
  is 3/7 of the farmed production.
* art. 39 n.ºs 3–4: a marine establishment in a protected area (or with protected/exotic species) gives
  coima competence to both DGRM and ICNF (`competence_overlap`); «compete ainda» suggests a concurrent
  competence, no priority rule given.
* art. 6 n.º 1 e) (DGAV) is read as applying to every procedure («em qualquer procedimento»).

## Left out
* The portarias (instruction elements, blue areas, caução amount), the CPA art. 119 renotification
  regime (art. 13 n.º 5 is an input), the cited EU and national regimes (arts. 6, 27 n.º 1, 28-A n.º 3),
  art. 17 n.º 4 (proof for releasing the caução, an input), art. 23 (an input of art. 21 f)), and the
  classification of offences (art. 35, outside the batch).
-/

namespace Law.Acts.DL_40_2017.P013

open Law

/-! ### Art. 4 — coordinating entity -/

inductive Waters | marine | transitional | inland
  deriving DecidableEq, Repr

inductive Coordinator | DGRM | ICNF
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 4 n.º 1 (vigor 2023-09-26). Coordinating entity: DGRM for marine
waters including transition waters (n.º 1), ICNF for inland waters (n.º 2); conexos follow. -/
def coordinator : Waters → Coordinator
  | .marine => .DGRM
  | .transitional => .DGRM
  | .inland => .ICNF

/-- Source: DL 40/2017 [decreto] art. 4 n.º 3 a) (vigor 2023-09-26). The gestor must be designated
within 5 days of the start of the procedure. -/
def gestorDesignatedInTime (startDay designationDay : Nat) : Bool :=
  startDay ≤ designationDay && designationDay ≤ startDay + 5

/-! ### Art. 6 — consultations -/

inductive Consulted | APA | portAuthority | IPMA | AMN | DGAV | ICNF | servitudeBodies
  deriving DecidableEq, Repr

structure Site where
  waters : Waters
  inPortJurisdiction : Bool
  inAMNJurisdictionOrNavigationImpact : Bool
  inClassifiedAreaOrListedSpecies : Bool
  hasServitudes : Bool

/-- Source: DL 40/2017 [decreto] art. 6 n.º 1 (vigor 2023-09-26). Entities whose opinion is required:
APA and DGAV always (a, e); port authority in its area (b); IPMA in marine waters (c, transition waters
counted as marine as in art. 4 n.º 1); AMN (d); ICNF in classified areas / listed species (f); bodies
of servitudes (g). -/
def consulted (s : Site) : List Consulted :=
  [Consulted.APA, Consulted.DGAV]
  ++ (if s.inPortJurisdiction then [Consulted.portAuthority] else [])
  ++ (if s.waters != .inland then [Consulted.IPMA] else [])
  ++ (if s.inAMNJurisdictionOrNavigationImpact then [Consulted.AMN] else [])
  ++ (if s.inClassifiedAreaOrListedSpecies then [Consulted.ICNF] else [])
  ++ (if s.hasServitudes then [Consulted.servitudeBodies] else [])

/-- Strictly more than 10 years between `since` and `now` (calendar comparison). -/
def moreThan10Years (since now : Date) : Bool :=
  decide (Date.key ⟨since.y + 10, since.m, since.d⟩ < now.key)

/-- Source: DL 40/2017 [decreto] art. 6 n.º 2 (vigor 2023-09-26). Opinions are binding (n.º 1) unless the
establishment has been installed and operated for more than 10 years continuously, without change of
physical or operating conditions, validly titled; then mandatory but non-binding. -/
def opinionBinding (operatingSince now : Date) (continuous unchanged validlyTitled : Bool) : Bool :=
  !(moreThan10Years operatingSince now && continuous && unchanged && validlyTitled)

/-- Source: DL 40/2017 [decreto] art. 6 n.º 3 (vigor 2023-09-26). Opinions are issued within 15 days. -/
def opinionDeadline (dispatchDay : Nat) : Nat := dispatchDay + 15

/-- Source: DL 40/2017 [decreto] art. 6 n.º 4 (vigor 2023-09-26). The mayor provides the condicionantes
plan (or informs on servitudes) within 5 days. -/
def mayorDeadline (requestDay : Nat) : Nat := requestDay + 5

/-- Source: DL 40/2017 [decreto] art. 6 n.º 6 (vigor 2023-09-26) and n.º 7: exchanges go through the
Plataforma de Interoperabilidade, except when it is unavailable or the systems fail. -/
def mayBypassPlatform (platformUnavailable systemsFailure : Bool) : Bool :=
  platformUnavailable || systemsFailure

theorem binding_if_young (since now : Date) (c u v : Bool)
    (h : moreThan10Years since now = false) : opinionBinding since now c u v = true := by
  simp [opinionBinding, h]

/-! ### Art. 8 — comunicação prévia com prazo -/

/-- Source: DL 40/2017 [decreto] art. 8 n.º 9 (vigor 2023-09-26) with n.º 1. The 20-day period runs
from the submission in BMar, or, when AIA / urban prior control applies, from the day following the
DIA / conformity / urban-control decision. Returns the last day of the period. -/
def cppPeriodEnd (submissionDay : Nat) (aiaOrUrbanDecisionDay : Option Nat) : Nat :=
  match aiaOrUrbanDecisionDay with
  | none => submissionDay + 20
  | some d => d + 20

/-- Source: DL 40/2017 [decreto] art. 8 n.º 5 (vigor 2023-09-26) with n.º 1. The CPP habilitates
installation and operation of an establishment on private property / State private domain once the
20-day period has run with no unfavourable pronouncement by the coordinator or any competent entity. -/
def cppHabilitates (privateLand : Bool) (submissionDay : Nat) (aiaDecision : Option Nat)
    (today : Nat) (anyUnfavourable : Bool) : Bool :=
  privateLand && !anyUnfavourable && decide (cppPeriodEnd submissionDay aiaDecision ≤ today)

/-- Source: DL 40/2017 [decreto] art. 8 n.º 4 (vigor 2023-09-26). The coordinator makes the process
available to the competent entities within 2 days of receipt (with the AIA/urban elements, n.º 8). -/
def cppDispatchDeadline (receiptDay : Nat) : Nat := receiptDay + 2

/-- Source: DL 40/2017 [decreto] art. 8 n.º 6 (vigor 2023-09-26). After an unfavourable pronouncement a
new CPP may be submitted without paying a new TAQ. -/
def newTaqDue (resubmissionAfterUnfavourable : Bool) : Bool := !resubmissionAfterUnfavourable

/-- Source: DL 40/2017 [decreto] art. 8 n.º 10 (vigor 2023-09-26). Validity of the CPP permission:
25 years, 10 if there is discharge of waste water into the water domain. -/
def cppValidityYears (wasteWaterDischarge : Bool) : Nat := if wasteWaterDischarge then 10 else 25

theorem cpp_unfavourable_blocks (p : Bool) (s : Nat) (a : Option Nat) (t : Nat) :
    cppHabilitates p s a t true = false := by simp [cppHabilitates]

theorem cpp_never_on_public_land (s : Nat) (a : Option Nat) (t : Nat) (u : Bool) :
    cppHabilitates false s a t u = false := by simp [cppHabilitates]

/-! ### Art. 11 — blue licensing: opening of candidatures -/

/-- Source: DL 40/2017 [decreto] art. 11 n.º 4 (vigor 2023-09-26). After the portaria is published the
coordinator opens candidatures within 10 days, for at least 30 days. -/
def blueCallOk (publicationDay openingDay closingDay : Nat) : Bool :=
  publicationDay ≤ openingDay && openingDay ≤ publicationDay + 10 && openingDay + 30 ≤ closingDay

/-! ### Art. 12 — blue licensing procedure -/

/-- Source: DL 40/2017 [decreto] art. 12 n.º 2 (vigor 2023-09-26) and n.º 4: completeness check within 5 days
of receipt; decision within 10 days of the end of that period. Returns the last day for the decision. -/
def blueDecisionDeadline (receiptDay : Nat) : Nat := (receiptDay + 5) + 10

/-- Source: DL 40/2017 [decreto] art. 12 n.º 5 (vigor 2023-09-26). Two or more candidatures to the same
lot open a competitive procedure (arts. 13-A to 13-C). -/
def blueCompetition (candidatures : Nat) : Bool := decide (2 ≤ candidatures)

/-- Source: DL 40/2017 [decreto] art. 12 n.º 6 (vigor 2023-09-26). Notification of the TAA within 10 days
of the decision; the installation period starts with it. -/
def blueNotificationDeadline (decisionDay : Nat) : Nat := decisionDay + 10

/-- Source: DL 40/2017 [decreto] art. 12 n.º 7 (vigor 2023-09-26). Licence of at most 25 years, renewable up
to a total of 50 years (initial period and renewals). -/
def blueLicenceOk (initialYears totalYears : Nat) : Bool :=
  decide (initialYears ≤ 25 ∧ initialYears ≤ totalYears ∧ totalYears ≤ 50)

theorem blue_max_one_full_renewal (i t : Nat) (h : blueLicenceOk i t = true) (hi : i = 25) :
    t ≤ 2 * i := by simp [blueLicenceOk] at h; omega

/-! ### Art. 13 — general licensing -/

/-- Source: DL 40/2017 [decreto] art. 13 n.º 1 (vigor 1900-01-01). General licensing applies where blue
licensing is not possible. -/
def generalLicensingApplies (blueAreaAvailable : Bool) : Bool := !blueAreaAvailable

/-- Source: DL 40/2017 [decreto] art. 13 n.º 3 (vigor 1900-01-01) and n.º 4: the gestor checks
completeness within 5 days; no request for documents already held by the Administration. -/
def mayRequestDocument (heldByAdministration : Bool) (receiptDay requestDay : Nat) : Bool :=
  !heldByAdministration && decide (requestDay ≤ receiptDay + 5)

/-- Source: DL 40/2017 [decreto] art. 13 n.º 5 (vigor 1900-01-01). If the missing elements are not supplied
within 5 days nor obtainable, a new notification is made (CPA art. 119 n.º 1); on further failure the
procedure is discontinued. -/
def generalProcedureContinues (suppliedWithin5 obtainableFromAdmin suppliedAfterRenotification : Bool) :
    Bool :=
  suppliedWithin5 || obtainableFromAdmin || suppliedAfterRenotification

/-- Source: DL 40/2017 [decreto] art. 13 n.º 6 (vigor 1900-01-01). Dispatch to the entities within 2 days
of complete instruction. -/
def generalDispatchDeadline (completeDay : Nat) : Nat := completeDay + 2

/-- Source: DL 40/2017 [decreto] art. 13 n.º 7 (vigor 1900-01-01) and n.º 12: others may apply for the same
title or object within 15 days of the last publication; a competing application opens competition. -/
def generalCompetition (lastPublicationDay : Nat) (competingApplicationDays : List Nat) : Bool :=
  competingApplicationDays.any (fun d => lastPublicationDay ≤ d && d ≤ lastPublicationDay + 15)

/-- Source: DL 40/2017 [decreto] art. 13 n.º 8 (vigor 1900-01-01) and n.º 9: after an unfavourable opinion,
notification within 2 days, 10 days to reformulate, then 5 days for the final pronouncement. Returns
the last day of the final pronouncement when the applicant is notified on the last allowed day. -/
def unfavourableLoopEnd (opinionDay : Nat) : Nat := opinionDay + 2 + 10 + 5

/-- Readings of the decision deadline of art. 13 n.º 11. -/
inductive N11Reading | tenDays | twoDays | tenPlusTwo
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 13 n.º 11 (vigor 1900-01-01). Last day of the decision, counted from
the end `t` of the art. 6 n.º 3 or art. 13 n.º 9 period, under each reading of «No prazo de 10 dias …
profere decisão no prazo de dois dias». -/
def generalDecisionDeadline (r : N11Reading) (t : Nat) : Nat :=
  match r with
  | .tenDays => t + 10
  | .twoDays => t + 2
  | .tenPlusTwo => t + 12

/-- Source: DL 40/2017 [decreto] art. 13 n.º 13 (vigor 1900-01-01). TAA notified within 10 days of the
decision; installation period starts. -/
def generalNotificationDeadline (decisionDay : Nat) : Nat := decisionDay + 10

/-- Source: DL 40/2017 [decreto] art. 13 n.º 15 (vigor 1900-01-01) and n.º 16: licence valid at most 25
years (a shorter period only by reasoned decision), at most 10 with waste-water discharge. -/
def generalLicenceOk (years : Nat) (reasonedShorter wasteWater : Bool) : Bool :=
  let cap := if wasteWater then 10 else 25
  decide (years ≤ cap) && (years == cap || reasonedShorter)

/-- Finding that depends on the reading: the three deadlines that art. 13 n.º 11 may give are
pairwise different, for every trigger. If both periods are for the same decision, the text does not
choose between 10 and 2 days. No defect if they follow each other (12 days). -/
theorem art13_n11_readings_differ (t : Nat) :
    generalDecisionDeadline .twoDays t < generalDecisionDeadline .tenDays t ∧
    generalDecisionDeadline .tenDays t < generalDecisionDeadline .tenPlusTwo t := by
  simp [generalDecisionDeadline]

/-- Without an unfavourable opinion, the latest decision day counted from complete instruction. -/
theorem general_no_unfavourable_deadline (c : Nat) (r : N11Reading) :
    generalDecisionDeadline r (opinionDeadline (generalDispatchDeadline c)) ≤ c + 29 := by
  cases r <;> simp [generalDecisionDeadline, opinionDeadline, generalDispatchDeadline] <;> omega

theorem general_wastewater_le_cpp (y : Nat) (r : Bool) (h : generalLicenceOk y r true = true) :
    y ≤ cppValidityYears true := by
  simp [generalLicenceOk, cppValidityYears] at h ⊢; omega

/-! ### Arts. 13-A to 13-D — competitive procedure -/

/-- Source: DL 40/2017 [decreto] art. 13-A n.º 1 (vigor 1900-01-01) and n.º 4: missing elements requested and
sent for opinion within 15 days; proposals within 10 days of the notification. -/
def competitionDeadlines (editalDay notificationDay : Nat) : Nat × Nat :=
  (editalDay + 15, notificationDay + 10)

/-- Source: DL 40/2017 [decreto] art. 13-A n.º 2 (vigor 1900-01-01). The previous licence or TAA stays valid
until the competitive procedure ends. -/
def previousTitleValid (ownTermPassed competitionConcluded : Bool) : Bool :=
  !ownTermPassed || !competitionConcluded

/-- Source: DL 40/2017 [decreto] art. 13-A n.º 5 (vigor 1900-01-01) and n.º 6: requests with an unfavourable
opinion are extinguished; competition continues iff more than one request survives. -/
def surviving (unfavourable : List Bool) : Nat := (unfavourable.filter (· = false)).length

/-- Source: DL 40/2017 [decreto] art. 13-A n.º 6 (vigor 1900-01-01). -/
def competitionContinues (unfavourable : List Bool) : Bool := decide (1 < surviving unfavourable)

/-- Source: DL 40/2017 [decreto] art. 13-B n.º 3 (vigor 2023-09-26). A proposal is admitted iff received in
time and containing the required elements. -/
def proposalAdmitted (deadlineDay receivedDay : Nat) (hasRequiredElements : Bool) : Bool :=
  decide (receivedDay ≤ deadlineDay) && hasRequiredElements

/-- Source: DL 40/2017 [decreto] art. 13-B n.º 2 (vigor 2023-09-26) and n.º 1: each of the five qualitative
criteria a)–e) is graded on the coordinator's grid and weighted; the score is the weighted sum. -/
def proposalScore (weights grades : List Nat) : Nat :=
  ((weights.zip grades).map (fun p => p.1 * p.2)).foldl (· + ·) 0

/-- Source: DL 40/2017 [decreto] art. 13-B n.º 4 (vigor 2023-09-26) and n.º 5: preliminary report
within 10 days of the end of the proposal period, and not before it, because the report ranks the
proposals («propõe a respetiva ordenação») and they may come in until then; hearing period of at
least 5 days. -/
def evaluationOk (proposalEnd reportDay hearingDays : Nat) : Bool :=
  decide (proposalEnd ≤ reportDay ∧ reportDay ≤ proposalEnd + 10 ∧ 5 ≤ hearingDays)

/-- Proposals until day 30: a report of day 30 is in time, one of day 29 is not. -/
example : evaluationOk 30 30 5 = true ∧ evaluationOk 30 29 5 = false := by decide

/-- Source: DL 40/2017 [decreto] art. 13-C n.º 2 (vigor 2023-09-26). After the final report, all
competitors are notified simultaneously within 5 days; installation period starts. -/
def finalNotificationDeadline (finalReportDay : Nat) : Nat := finalReportDay + 5

/-- Source: DL 40/2017 [decreto] art. 13-D (vigor 2023-09-26). The first applicant has a right of
preference iff he was the previous holder, communicates within 10 days of the notification of the
choice, and accepts the selected proposal's conditions. -/
def preferenceApplies (previousHolder : Bool) (notificationDay communicationDay : Nat)
    (acceptsConditions : Bool) : Bool :=
  previousHolder && acceptsConditions && decide (communicationDay ≤ notificationDay + 10)

theorem competition_stops_on_single (u : List Bool) (h : surviving u ≤ 1) :
    competitionContinues u = false := by simp [competitionContinues]; omega

/-! ### Art. 19 — transfer of the TAA -/

/-- Source: DL 40/2017 [decreto] art. 19 n.º 1 (vigor 2023-09-26) with n.ºs 2–3: if the original requirements
hold, the transfer is communicated by CPP at least 30 days before the planned transfer (reading «no prazo
de 30 dias em relação à data prevista» as an advance notice) and registered unless the coordinator
objects; otherwise the acquirer needs a new TAA. -/
def transferRegistered (requirementsHold : Bool) (communicationDay plannedDay : Nat)
    (coordinatorUnfavourable : Bool) : Bool :=
  requirementsHold && decide (communicationDay + 30 ≤ plannedDay) && !coordinatorUnfavourable

/-- Source: DL 40/2017 [decreto] art. 19 n.º 4 (vigor 2023-09-26). On transfer the old holder's caução is
returned and the new holder provides one (art. 22). Pair: (returned to old, owed by new). -/
def transferCaucao (transferred : Bool) : Bool × Bool := (transferred, transferred)

/-- Source: DL 40/2017 [decreto] art. 19 n.º 5 (vigor 2023-09-26). On death, the cabeça de casal communicates
within 90 days of the habilitação de herdeiros. -/
def deathCommunicationInTime (habilitacaoDay communicationDay : Nat) : Bool :=
  decide (habilitacaoDay ≤ communicationDay ∧ communicationDay ≤ habilitacaoDay + 90)

/-! ### Art. 20 — renewal -/

inductive Domain | privateDom | publicDom
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 20 n.º 1 (vigor 2023-09-26) and n.º 2: TAA renewal for an equal period,
repeatedly for the private domain («por iguais períodos»), once for the public domain («por igual
período»), subject to the n.º 1 criteria (an input) and compliance. `none` = no limit on renewals. -/
def renewalsAllowed : Domain → Option Nat
  | .privateDom => none
  | .publicDom => some 1

/-- Source: DL 40/2017 [decreto] art. 20 n.º 1 (vigor 2023-09-26). Renewal may be granted when the
investment/relevance assessment is positive and the operating conditions have been complied with,
within the renewal count of `renewalsAllowed`. -/
def renewalGrantable (d : Domain) (renewalsSoFar : Nat) (assessmentPositive compliant : Bool) : Bool :=
  assessmentPositive && compliant &&
    match renewalsAllowed d with
    | none => true
    | some k => decide (renewalsSoFar < k)

/-- `months` months before `t` (day kept; used only for ordering). -/
def monthsBefore (t : Date) (months : Nat) : Date :=
  let idx := t.y * 12 + (t.m - 1) - months
  ⟨idx / 12, idx % 12 + 1, t.d⟩

/-- Source: DL 40/2017 [decreto] art. 20 n.º 3 (vigor 2023-09-26). The renewal request is filed in BMar at
least 6 months before the TAA expires. -/
def renewalRequestInTime (request expiry : Date) : Bool :=
  decide (request ≤ monthsBefore expiry 6)

/-- Source: DL 40/2017 [decreto] art. 20 n.º 4 (vigor 2023-09-26). Decision within 10 days, after
consulting the water-resources authority, APA and ICNF. -/
def renewalDecisionDeadline (requestDay : Nat) : Nat := requestDay + 10

theorem renewal_public_once_private_unbounded (n : Nat) :
    renewalGrantable .privateDom n true true = true ∧
    renewalGrantable .publicDom 1 true true = false := by
  simp [renewalGrantable, renewalsAllowed]

example : renewalRequestInTime ⟨2030, 6, 30⟩ ⟨2031, 1, 1⟩ = true := by decide
example : renewalRequestInTime ⟨2030, 7, 2⟩ ⟨2031, 1, 1⟩ = false := by decide

/-! ### Art. 21 — extinction and cassação -/

structure ExtinctionFacts where
  validityExpired : Bool                  -- a)
  holderRenounces : Bool                  -- b)
  art26DeadlineMissed : Bool              -- c)
  transferNotCommunicated : Bool          -- d)
  interruptedSince : Option Date          -- e) unjustified interruption; `none`: none
  today : Date                            -- e) the day it ended, or the current day
  art23Violation : Bool                   -- f)
  caucaoRequired : Bool                   -- g)
  caucaoProvided : Bool                   -- g)
  consecutiveYearsWithoutRegister : Nat   -- h)
  bivalveMovementViolation : Bool         -- i)
  legalPersonExtinctWithoutTransfer : Bool -- j)
  holderDied : Bool                       -- k)
  heirsCommunicated : Bool                -- k)
  inheritanceAcceptedByNonState : Bool    -- k)
  feeUnpaid : Bool                        -- l)
  operatedByOther : Bool                  -- m)
  transferRequirementsFail : Bool         -- n)

/-- Source: DL 40/2017 [decreto] art. 21 n.º 1 (vigor 2023-09-26). The TAA is extinguished on any of the
grounds a)–n); e) interruption of more than two years; h) no register for two consecutive years. -/
def extinguished (f : ExtinctionFacts) : Bool :=
  f.validityExpired || f.holderRenounces || f.art26DeadlineMissed || f.transferNotCommunicated
  || f.interruptedSince.any (fun d => decide (Law.Prazos.addMonths d 24 < f.today))
  || f.art23Violation
  || (f.caucaoRequired && !f.caucaoProvided)
  || decide (2 ≤ f.consecutiveYearsWithoutRegister) || f.bivalveMovementViolation
  || f.legalPersonExtinctWithoutTransfer
  || (f.holderDied && (!f.heirsCommunicated || !f.inheritanceAcceptedByNonState))
  || f.feeUnpaid || f.operatedByOther || f.transferRequirementsFail

/-- Interrupted since 10 January 2024: the TAA is extinguished on 11 January 2026. -/
example : [10, 11].map (fun d => extinguished ⟨false, false, false, false, some ⟨2024, 1, 10⟩,
    ⟨2026, 1, d⟩, false, false, false, 0, false, false, false, false, false, false, false,
    false⟩) = [false, true] := by
  decide

/-- Source: DL 40/2017 [decreto] art. 21 n.º 2 (vigor 2023-09-26). Cassação is discretionary and available
when the activity violates at least one element of the TAA. -/
def cassacaoAvailable (violatedElements : Nat) : Bool := decide (1 ≤ violatedElements)

/-! ### Art. 22 — caução -/

/-- Source: DL 40/2017 [decreto] art. 22 n.º 2 (vigor 2017-04-05) and n.ºs 1, 3: caução is required unless
dispensed by the coordinator, which is possible when the use causes no physico-chemical/biological
change and involves no works or mobile structures (n.º 2), or when equivalent guarantees are imposed
by specific legislation (n.º 3). -/
def caucaoRequired (noAlteration noWorks equivalentGuarantee coordinatorDispenses : Bool) : Bool :=
  !(coordinatorDispenses && ((noAlteration && noWorks) || equivalentGuarantee))

inductive CaucaoForm | cash | bankGuarantee | suretyInsurance | financialGuarantee | equivalentInstrument
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 22 n.º 5 (vigor 2017-04-05). If the holder proves compliance with
art. 17 n.º 4, the caução is released at most 10 days after the TAA lapses. -/
def caucaoReleaseDeadline (provedCompliance : Bool) (lapseDay : Nat) : Option Nat :=
  if provedCompliance then some (lapseDay + 10) else none

theorem caucao_no_dispensation_without_decision (a w g : Bool) :
    caucaoRequired a w g false = true := by simp [caucaoRequired]

/-! ### Art. 25-A — support facilities -/

/-- Source: DL 40/2017 [decreto] art. 25-A n.º 2 (vigor 1900-01-01). In REN/RAN, support facilities may
occupy at most 2 % of the establishment area, and at most 1000 m² (areas in m²). -/
def supportAreaOk (inRENorRAN : Bool) (establishmentArea supportArea : Nat) : Bool :=
  !inRENorRAN || decide (100 * supportArea ≤ 2 * establishmentArea ∧ supportArea ≤ 1000)

theorem support_cap_binds_above_50000 (e s : Nat) (he : 50000 ≤ e) :
    supportAreaOk true e s = true ↔ s ≤ 1000 := by
  simp [supportAreaOk]; omega

theorem support_pct_binds_below_50000 (e s : Nat) (he : e ≤ 50000) :
    supportAreaOk true e s = true ↔ 50 * s ≤ e := by
  simp [supportAreaOk]; omega

/-! ### Art. 26 — installation and operation periods -/

/-- Source: DL 40/2017 [decreto] art. 26 n.º 1 (vigor 1900-01-01) and n.º 2: installation must start within
12 months and be completed within 2 years (months from the start of the count); in exceptional,
reasoned cases the period is extended by one year (read as extending both limits). -/
def installationOk (extended : Bool) (startMonth completionMonth : Nat) : Bool :=
  let ext := if extended then 12 else 0
  decide (startMonth ≤ 12 + ext ∧ startMonth ≤ completionMonth ∧ completionMonth ≤ 24 + ext)

/-- Source: DL 40/2017 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Operation must start within one year
of completion of the installation. -/
def operationStartOk (completionMonth operationMonth : Nat) : Bool :=
  decide (completionMonth ≤ operationMonth ∧ operationMonth ≤ completionMonth + 12)

/-- Latest start of operation after the TAA: 36 months, 48 with the extension. -/
theorem latest_operation (e : Bool) (s c o : Nat)
    (h1 : installationOk e s c = true) (h2 : operationStartOk c o = true) :
    o ≤ (if e then 48 else 36) := by
  cases e <;> simp [installationOk, operationStartOk] at h1 h2 ⊢ <;> omega

/-- Art. 21 n.º 1 c): missing the art. 26 periods extinguishes the TAA. -/
theorem art26_miss_extinguishes (f : ExtinctionFacts) (h : f.art26DeadlineMissed = true) :
    extinguished f = true := by simp [extinguished, h]

/-! ### Art. 27 — wild specimens -/

/-- Source: DL 40/2017 [decreto] art. 27 n.º 2 (vigor 1900-01-01). An authorised producer may harvest and
sell wild specimens growing inside a delimited/occupied establishment up to 30 % of the total annual
production. `totalIncludesWild` selects whether that total counts the wild harvest (quantities in kg). -/
def wildHarvestOk (authorised delimited totalIncludesWild : Bool) (farmed wild : Nat) : Bool :=
  let total := if totalIncludesWild then farmed + wild else farmed
  authorised && delimited && decide (100 * wild ≤ 30 * total)

theorem wild_readings (f w : Nat) :
    (wildHarvestOk true true true f w = true ↔ 7 * w ≤ 3 * f) ∧
    (wildHarvestOk true true false f w = true ↔ 10 * w ≤ 3 * f) := by
  simp [wildHarvestOk]; omega

/-! ### Art. 28-A — restocking -/

/-- Source: DL 40/2017 [decreto] art. 28-A n.º 1 (vigor 1900-01-01) and n.º 2: restocking uses own or
authorised-establishment specimens, unless the species cannot be artificially reproduced, capture in the
wild is indispensable, or (bivalves) they are available from reproduction units and exist in natural banks. -/
def restockingOk (fromOwnOrAuthorised noArtificialReproduction captureIndispensable bivalveException :
    Bool) : Bool :=
  fromOwnOrAuthorised || noArtificialReproduction || captureIndispensable || bivalveException

/-- Source: DL 40/2017 [decreto] art. 28-A n.º 3 (vigor 1900-01-01). Bivalve capture in natural banks may be
requested only by a TAA holder with a harvester card and licence. -/
def mayRequestBivalveCapture (taaHolder hasCard hasLicence : Bool) : Bool := taaHolder && hasCard && hasLicence

/-- Source: DL 40/2017 [decreto] art. 28-A n.º 4 (vigor 1900-01-01). DGRM decides within 30 days of the
request; silence after that is tacit approval. -/
def bivalveCaptureAuthorised (requestDay today : Nat) (decision : Option Bool) : Bool :=
  match decision with
  | some b => b
  | none => decide (requestDay + 30 ≤ today)

/-! ### Art. 32 — production register -/

/-- Source: DL 40/2017 [decreto] art. 32 n.º 1 (vigor 1900-01-01) and n.º 4: holders of culture establishments
(not conexos) register, by 15 March, the production of the previous calendar year — also when there was
none (with reasons). Returns whether a register made on `filed` complies for production year `year`. -/
def registerOk (isConexo : Bool) (year : Nat) (filed : Option Date) : Bool :=
  isConexo ||
    match filed with
    | none => false
    | some d => decide (d ≤ (⟨year + 1, 3, 15⟩ : Date))

/-! ### Art. 33 — inspections -/

inductive InspectionGround | compliance | alterations | complaints | complaintMeasures | deactivation | onRequest
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 33 n.º 2 (vigor 1900-01-01) with n.º 1: the gestor notifies the
holder of an inspection (on one of the grounds a)–f)) 5 days in advance. -/
def inspectionNoticeOk (_g : InspectionGround) (noticeDay inspectionDay : Nat) : Bool :=
  decide (noticeDay + 5 ≤ inspectionDay)

/-! ### Art. 36 — coimas -/

inductive OffenceClass | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 36 n.º 1 (vigor 1900-01-01) and n.ºs 2–3: frames (min, max) in cents for
intentional offences, natural (`legal = false`) and legal persons. -/
def frameDolo : OffenceClass → Bool → Nat × Nat
  | .leve, false => (50000, 500000)
  | .leve, true => (500000, 5000000)
  | .grave, false => (150000, 1500000)
  | .grave, true => (1500000, 15000000)
  | .muitoGrave, false => (600000, 6000000)
  | .muitoGrave, true => (6000000, 60000000)

/-- Source: DL 40/2017 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Negligence halves both limits. -/
def frame (c : OffenceClass) (legal negligent : Bool) : Nat × Nat :=
  let f := frameDolo c legal
  if negligent then (f.1 / 2, f.2 / 2) else f

/-- Source: DL 40/2017 [decreto] art. 36 n.º 4 (vigor 1900-01-01). Attempt: coima of the consummated
offence, specially attenuated (RGCO art. 18 n.º 3: both limits halved). -/
def attemptAllows (c : OffenceClass) (legal negligent : Bool) (coima : Nat) : Prop :=
  Law.Coimas.attenAllows (frame c legal negligent).1 (frame c legal negligent).2 coima

theorem legal_is_ten_times (c : OffenceClass) (n : Bool) :
    (frame c true n).1 = 10 * (frame c false n).1 ∧ (frame c true n).2 = 10 * (frame c false n).2 := by
  cases c <;> cases n <;> decide

theorem frames_nonempty (c : OffenceClass) (l n : Bool) : (frame c l n).1 ≤ (frame c l n).2 := by
  cases c <;> cases l <;> cases n <;> decide

/-- Adjacent class frames overlap (e.g. a leve maximum exceeds the grave minimum). -/
theorem class_frames_overlap (l n : Bool) :
    (frame .grave l n).1 ≤ (frame .leve l n).2 ∧ (frame .muitoGrave l n).1 ≤ (frame .grave l n).2 := by
  cases l <;> cases n <;> decide

/-! ### Art. 37 — accessory sanctions -/

inductive Accessory | forfeiture | ban | closure | taaExtinction | noPublicSupport
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 37 n.º 2 (vigor 1900-01-01) with n.º 1: sanctions b)–e) last at most
two years (24 months) from the final administrative decision; a) (forfeiture) has no duration. -/
def accessoryMaxMonths : Accessory → Option Nat
  | .forfeiture => none
  | _ => some 24

/-! ### Art. 39 — competence -/

inductive Authority | DGRM | AMN | APA | GNR | ICNF | otherInspector
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 39 n.º 1 (vigor 1900-01-01) and n.º 2: DGRM, AMN, APA, GNR, ICNF
instruct; other inspectors (art. 34) forward their autos. -/
def mayInstruct : Authority → Bool
  | .otherInspector => false
  | _ => true

/-- Source: DL 40/2017 [decreto] art. 39 n.º 3 (vigor 1900-01-01) and n.º 4: coimas and accessory sanctions
are applied by DGRM (marine waters) or ICNF (inland waters), and also by ICNF for establishments in
protected areas or offences on protected or exotic species. -/
def mayApplyCoima (a : Authority) (w : Waters) (protectedAreaOrSpecies : Bool) : Bool :=
  match a with
  | .DGRM => w != .inland
  | .ICNF => w == .inland || protectedAreaOrSpecies
  | _ => false

theorem competence_overlap :
    mayApplyCoima .DGRM .marine true = true ∧ mayApplyCoima .ICNF .marine true = true := by decide

/-! ### Art. 40 — destination of coimas -/

inductive Recipient | state | region | autoEntity | instructingEntity | decidingEntity | fundoAzul
  deriving DecidableEq, Repr

/-- Source: DL 40/2017 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Shares (milli-percent): State 60 %,
auto 10 %, instruction 10 %, decision 10 %, Fundo Azul 10 %. -/
def sharesMainland : List (Recipient × Rate) :=
  [(.state, 60000), (.autoEntity, 10000), (.instructingEntity, 10000), (.decidingEntity, 10000),
   (.fundoAzul, 10000)]

/-- Source: DL 40/2017 [decreto] art. 40 n.º 2 (vigor 1900-01-01). Offences in an autonomous region (or its
adjacent maritime zones) with cooperation of regional services: the 60 % goes to the region, the 40 % to
the entities of n.º 1 in its terms. -/
def shares (regionalCooperation : Bool) : List (Recipient × Rate) :=
  if regionalCooperation then
    sharesMainland.map (fun p => if p.1 = .state then (.region, p.2) else p)
  else sharesMainland

theorem shares_sum_100 (r : Bool) : ((shares r).map Prod.snd).foldl (· + ·) 0 = 100000 := by
  cases r <;> decide

end Law.Acts.DL_40_2017.P013
