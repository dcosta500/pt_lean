import Law.Common
import Law.Prazos.Counting

/-!
# Lei 57/2008, Anexo (Estatuto da Ordem dos Psicólogos Portugueses): traineeship, members, discipline (batch 014)

## Articles formalized
* 55 (professional traineeship): who must do it (n.º 1), 12 months from the request (n.º 3), EU trainees (n.º 9),
  minimum pay of RMMG + 25 % with the presumption that the traineeship involves work (n.º 12, 13), fee exemption on
  proven hardship and fee deferral, both on request (n.º 14, 15).
* 56 (trainee's duties and rights): supervisor requirements (n.º 1 c)), on average one hour of supervision a week
  (n.º 2 e)).
* 57 (supervisor): any full member with five years of experience (n.º 2), at most five traineeships a year (n.º 5).
* 58 (suspension of the traineeship): at most six months, consecutive or interpolated, extendable on request with
  demonstrated need.
* 59 (completion): lapse without report or on «Não aprovado» (n.º 5), communication within 15 working days (n.º 4),
  12-month cap from registration to communication, plus the suspension of art. 58 (n.º 6).
* 62 n.º 3 (establishment): 60 days to identify the associative organisation.
* 72 (professional organisations of other Member States): majority of voting capital, or of voting rights when there
  is no share capital.
* 75 n.º 3 (members' rights): impediment after more than six months of unpaid contributions and prior notice.
* 79 n.º 4 (revenue): quotas and fees fixed by the assembleia de representantes, absolute majority, on the direção's
  proposal.
* 86 (limitation of disciplinary proceedings): five years or the longer criminal period, start by kind of infraction,
  one year after knowledge, suspension and interruption.
* 92 (sanctions): the five sanctions and their maxima, the condition of each, removal from office, interdiction form
  for free provision of services.
* 93 (grading): premeditation (24 hours), recidivism (3 years), accumulation, the five-year attenuating circumstance.
* 95 (suspended sanctions): which sanctions, 6–24 months / 12–36 months, termination on a new conviction.
* 99 (limitation of sanctions): 1, 3, 6 and 12 months from the final decision.
* 107 (rehabilitation after expulsion): more than five years after the final decision and good conduct.
* 110 f) (duties to the Order): 30 days to report a change of professional domicile.

## Modelling choices and readings
* The quotas are unpaid since a given day, and «superior a 12 meses» is read from date to date
  (DL 47344/1966 [anexo] art. 279 c)): more than twelve months from the day after the last one of
  them, and not only when one more month is complete. The same for the six months of
  art. 75 n.º 3.
* Judgment facts ("motivos atendíveis", "culpa leve", "boa conduta", "carência económica comprovada") are `Bool` inputs.
  RMMG is a parameter. Month-scale periods are counted in whole months, day-scale periods in counted days (whether
  working days, as in 59 n.º 4, are counted correctly is left to the caller).
* 79 n.º 4: "maioria absoluta" does not say over which base (members, present, votes cast); the base is an input.
* 86: a period has run when the counted time reaches it. The counted time runs from the start fixed by n.º 4 (or
  the last interruption of n.º 8) less the suspension of n.º 6. n.º 3 ("desde o dia em que o facto se tiver
  consumado") is read as the general form of n.º 4.
* 92: "é aplicada" (n.º 2–5) and "é aplicável" (n.º 6) both encoded as "warranted"; overlaps between the conditions are
  left to art. 93 (grading).
* 93 n.º 6–7: an infraction committed after the earlier one was punished and before three years after the end of
  serving it is recidivism; one committed on the same occasion or before the earlier one was punished is accumulation.
* 59 n.º 6 and 55 n.º 3: both "12 meses" are modelled as one length `P` in days (leap-day differences ignored);
  the art. 58 suspension extends both the traineeship and the cap.

## Findings
* 55 n.º 3 + 59 n.º 1, 4, 6 (`stage_cap_needs_registration_lag`, `stage_cap_zero_margin`): depends
  on the reading. The traineeship «tem a duração de 12 meses a contar da data de apresentação do
  pedido»; the trainee presents the final report «Quando o estagiário completar o período de duração
  do estágio profissional» (59 n.º 1); it goes to an independent jury and leads to a classification
  communicated within 15 working days (59 n.º 4); and the period from the registration as trainee to
  that communication «não pode exceder 12 meses, sem prejuízo do disposto no artigo anterior» (59
  n.º 6; the previous article is the suspension).
  - The 12 months of 55 n.º 3 have to be over before the report: the whole report-jury-communication
    phase must fit in the gap between request and registration (`stage_cap_needs_registration_lag`).
    If registration is not later than the request, report, classification and communication must all
    fall on the last day of the traineeship (`stage_cap_zero_margin`).
  - The 12 months already include the assessment, because «A data de conclusão do estágio
    profissional corresponde à data em que é atribuída classificação final» (59 n.º 4): the report
    comes before they end. No defect. No theorem encodes this reading.

## Notes (not findings)
* 99 lists no limitation period for the advertência (`advertencia_no_limitation`), and gives the repreensão registada
  (rank c)) a shorter period than the less severe prática supervisionada (`limitation_not_monotone`). 99 b) repeats
  "até ao máximo de 12 meses" from 92 n.º 1 b). Harmless drafting.
* 95 n.º 2 counts the suspension period "desde a data do início do cumprimento da sanção"; 99 counts limitation from
  the final decision, so a suspended repreensão whose suspension ends (95 n.º 3) after one month cannot be executed
  under 99 a) read literally (`revoked_suspension_reprimand_lapsed`); the statute says nothing on suspending the 99
  period, so this is a note.
* Art. 54 n.º 3 b) (read in this session) lets registration be refused until five years after the expulsion decision;
  107 n.º 1 a) requires more than five years for rehabilitation. On the anniversary itself neither applies
  (`expulsion_anniversary_gap`); one day, harmless.
* 75 n.º 3 (impediment after 6 months unpaid) and 92 n.º 5 (suspension after more than 12 months, culpable) are
  graded consistently (`quota_impediment_before_suspension`).

## Left out
55 n.º 2, 7, 10, 11 (regulation, aims, Lei 9/2009 reference, insurance duty), the other duties and rights in 56, 57 n.º
1, 3, 4, 59 n.º 2–3 (report content, jury composition), 62 n.º 1–2 (references to Lei 9/2009 and Lei 2/2013), 75 n.º
1–2, 79 n.º 1–3, 92 n.º 9, 93 n.º 1–2 (general criteria, excluding circumstances), 107 n.º 2, 110 a)–e).
-/

namespace Law.Acts.Lei_57_2008.P014

open Law

/-! ## Traineeship (arts. 55–59) -/

/-- Source: Lei 57/2008 [anexo] art. 55 n.º 1 (vigor 1900-01-01). To become a full member, a professional trained in
Portugal must do the Order's traineeship, unless it is an integral part of the qualifying degree. -/
def traineeshipRequired (trainedInPortugal stageInDegree : Bool) : Bool :=
  trainedInPortugal && !stageInDegree

/-- Source: Lei 57/2008 [anexo] art. 55 n.º 9 (vigor 1900-01-01). EU/EEA nationals qualified outside Portugal who wish
to do the traineeship in Portugal may register as trainee members. -/
def mayRegisterAsTrainee (euEeaNational qualifiedAbroad wantsStageInPortugal : Bool) : Bool :=
  euEeaNational && qualifiedAbroad && wantsStageInPortugal

/-- Source: Lei 57/2008 [anexo] art. 55 n.º 3 (vigor 1900-01-01). The traineeship lasts 12 months from the request;
`P` is the length of 12 months in days, `susp` the days suspended under art. 58. -/
def stageEnd (request P susp : Nat) : Nat := request + P + susp

/-- Source: Lei 57/2008 [anexo] art. 55 n.º 12 e 13 (vigor 1900-01-01). Where the traineeship involves work (presumed,
unless the presumption is rebutted) the pay must be at least the RMMG plus 25 % of it. -/
def payCompliant (rmmg pay : Cents) (presumptionRebutted : Bool) : Prop :=
  presumptionRebutted = true ∨ 4 * pay ≥ 5 * rmmg

/-- Unless the presumption of work is rebutted, paying exactly the RMMG is below the floor (for a positive RMMG). -/
theorem rmmg_alone_insufficient (r : Cents) (h : 0 < r) : ¬ payCompliant r r false := by
  unfold payCompliant; unfold Cents at *; intro hc
  rcases hc with hc | hc
  · cases hc
  · omega

/-- Source: Lei 57/2008 [anexo] art. 55 n.º 14 (vigor 1900-01-01). On proven economic hardship and on request to the
conselho de supervisão, the trainee is exempt from all access fees. -/
def feeExempt (hardshipProven requested : Bool) : Bool := hardshipProven && requested

/-- Source: Lei 57/2008 [anexo] art. 55 n.º 15 (vigor 1900-01-01). Deferral of access fees may be requested by a duly
grounded request to the conselho de supervisão; it is deferred when so decided. -/
def feeDeferred (groundedRequest supervisionGrants : Bool) : Bool := groundedRequest && supervisionGrants

/-- Source: Lei 57/2008 [anexo] art. 56 n.º 1 c) (vigor 2024-03-01). The supervisor is a full member in full enjoyment
of rights with at least five years of professional experience. -/
def supervisorOk56 (fullMember fullRights : Bool) (yearsExperience : Nat) : Bool :=
  fullMember && fullRights && 5 ≤ yearsExperience

/-- Source: Lei 57/2008 [anexo] art. 57 n.º 2 e 5 (vigor 1900-01-01). Any full member with at least five years of
experience may supervise, but at most five traineeships a year. -/
def supervisorOk57 (fullMember : Bool) (yearsExperience stagesThisYear : Nat) : Bool :=
  fullMember && 5 ≤ yearsExperience && stagesThisYear ≤ 5

/-- 56 n.º 1 c) adds "no pleno gozo dos direitos" to 57 n.º 2: a full member with suspended rights passes 57 n.º 2
but not 56 n.º 1 c). -/
theorem supervisor_rules_differ_on_rights : supervisorOk57 true 5 1 = true ∧ supervisorOk56 true false 5 = false := by
  decide

/-- Source: Lei 57/2008 [anexo] art. 56 n.º 2 e) (vigor 2024-03-01). On average one hour of supervision per week. -/
def supervisionHoursOk (hours weeks : Nat) : Bool := weeks ≤ hours

/-- Source: Lei 57/2008 [anexo] art. 58 n.º 1, 2 e 3 (vigor 1900-01-01). Suspension needs atendível, justified
reasons; the periods (in months, consecutive or interpolated) total at most six, unless extended on the trainee's
request with demonstrated need. -/
def suspensionOk (reasonsJustified : Bool) (periods : List Nat) (extensionRequested needShown : Bool) : Bool :=
  reasonsJustified && (periods.foldl (· + ·) 0 ≤ 6 || (extensionRequested && needShown))

/-- Source: Lei 57/2008 [anexo] art. 59 n.º 5 (vigor 1900-01-01). The trainee registration lapses if no report is
presented or the global classification is «Não aprovado». -/
def traineeRegistrationLapses (reportPresented approved : Bool) : Bool := !reportPresented || !approved

/-- Source: Lei 57/2008 [anexo] art. 59 n.º 4 (vigor 1900-01-01). The final classification is communicated within 15
working days (`workingDaysCounted` from the classification). -/
def communicationTimely (workingDaysCounted : Nat) : Bool := workingDaysCounted ≤ 15

/-- Source: Lei 57/2008 [anexo] art. 59 n.º 6 (vigor 1900-01-01). From registration as trainee to communication of the
final classification at most 12 months (`P` days), without prejudice to the art. 58 suspension (`susp` days). -/
def capOk (inscription comm P susp : Nat) : Prop := comm ≤ inscription + P + susp

/-- Source: Lei 57/2008 [anexo] art. 59 n.º 1, 4 e 6 (vigor 1900-01-01). The full timeline: the report comes after the
12-month traineeship (55 n.º 3), the classification after the report, the communication after the classification and
within 15 working days, and the communication within the cap of n.º 6. -/
def timelineOk (request inscription report classif comm P susp wdCounted : Nat) : Prop :=
  stageEnd request P susp ≤ report ∧ report ≤ classif ∧ classif ≤ comm ∧
  communicationTimely wdCounted = true ∧ capOk inscription comm P susp

/-- Finding that depends on the reading: if the 12 months of 55 n.º 3 have to be over before the
report, the whole report, jury and communication phase must fit in the delay between the request and
the registration. If they already include the assessment (59 n.º 4), there is no defect. -/
theorem stage_cap_needs_registration_lag (r i rep c k P s w : Nat) (h : timelineOk r i rep c k P s w) :
    k - (r + P + s) ≤ i - r ∧ r ≤ i := by
  unfold timelineOk stageEnd capOk at h; omega

/-- Same dependence on the reading as `stage_cap_needs_registration_lag`: if registration is not
later than the request, report, classification and communication all fall on the last day of the
traineeship. -/
theorem stage_cap_zero_margin (r i rep c k P s w : Nat) (hi : i ≤ r) (h : timelineOk r i rep c k P s w) :
    i = r ∧ rep = r + P + s ∧ c = r + P + s ∧ k = r + P + s := by
  unfold timelineOk stageEnd capOk at h; omega

/-- Without an extension, the cap of 59 n.º 6 is at most 18 months. -/
theorem cap_at_most_18_months (periods : List Nat) (r : Bool)
    (h : suspensionOk r periods false false = true) : 12 + periods.foldl (· + ·) 0 ≤ 18 := by
  unfold suspensionOk at h; simp at h; omega

/-! ## Establishment, organisations, members (arts. 62, 72, 75, 79, 110) -/

/-- Source: Lei 57/2008 [anexo] art. 62 n.º 3 (vigor 1900-01-01). A fact arising after the recognition request must be
reported (identifying the associative organisation) within 60 days. -/
def establishmentNoticeTimely (daysSinceFact : Nat) : Bool := daysSinceFact ≤ 60

/-- Source: Lei 57/2008 [anexo] art. 72 n.º 1 e 2 (vigor 1900-01-01). A permanent representation of an EU/EEA
organisation is treated as a society of psychologists when the voting capital (in per mille) belongs mostly to the
professionals or qualifying organisations, or, if it has no share capital, when they hold most voting rights. -/
def equatedToSociety (permanentRep euEea hasCapital : Bool) (votingCapitalShare votingRightsShare : Nat) : Bool :=
  permanentRep && euEea && (if hasCapital then 1000 < 2 * votingCapitalShare else 1000 < 2 * votingRightsShare)

/-- Source: Lei 57/2008 [anexo] art. 75 n.º 3 (vigor 1900-01-01). Non-payment of contributions for more than six months,
after prior notice, bars participation and services while it lasts. -/
def quotaImpediment (unpaidSince today : Date) (priorNotice : Bool) : Bool :=
  decide (Law.Prazos.addMonths unpaidSince 6 < today) && priorNotice

/-- Source: Lei 57/2008 [anexo] art. 79 n.º 4 (vigor 1900-01-01). Quotas and fees are fixed by the assembleia de
representantes by absolute majority (of `base`), on the direção's proposal. -/
def feeDeliberationPasses (directionProposal : Bool) (favor base : Nat) : Bool :=
  directionProposal && base < 2 * favor

/-- Source: Lei 57/2008 [anexo] art. 110 f) (vigor 2015-10-07). A change of professional domicile is reported within
30 days. -/
def domicileNoticeTimely (daysSinceChange : Nat) : Bool := daysSinceChange ≤ 30

/-! ## Limitation of proceedings (art. 86) -/

inductive InfractionKind | instantaneous | continued | permanent
  deriving DecidableEq, Repr

/-- Source: Lei 57/2008 [anexo] art. 86 n.º 1, 3 e 4 (vigor 2015-10-07). Start of the limitation period: the practice
(instantaneous), the last act (continued) or the cessation (permanent). -/
def clockStart (k : InfractionKind) (practice lastAct cessation : Nat) : Nat :=
  match k with
  | .instantaneous => practice
  | .continued => lastAct
  | .permanent => cessation

/-- Source: Lei 57/2008 [anexo] art. 86 n.º 1 e 2 (vigor 2015-10-07). Five years, or the longer criminal limitation
period when the infraction is also a crime. -/
def limitYears (criminalYears : Option Nat) : Nat :=
  match criminalYears with
  | none => 5
  | some c => max 5 c

/-- Source: Lei 57/2008 [anexo] art. 86 n.º 1, 6, 7 e 8 (vigor 2015-10-07). The right to institute proceedings is
time-barred once the months run since the start (or the last interruption by notification of the institution or of
the accusation), less the months suspended awaiting the criminal decision, reach the period. -/
def n1Prescribed (criminalYears : Option Nat) (monthsSinceStartOrInterruption monthsSuspended : Nat) : Bool :=
  12 * limitYears criminalYears ≤ monthsSinceStartOrInterruption - monthsSuspended

/-- Source: Lei 57/2008 [anexo] art. 86 n.º 5 (vigor 2015-10-07). Proceedings are also time-barred if not instituted
within one year of knowledge by the competent organ or of the complaint. -/
def n5Prescribed (instituted : Bool) (monthsSinceKnowledge monthsSuspended : Nat) : Bool :=
  !instituted && 12 ≤ monthsSinceKnowledge - monthsSuspended

/-- The criminal period of n.º 2 can only lengthen the five years. -/
theorem criminal_never_shortens (c : Option Nat) : 5 ≤ limitYears c := by
  cases c <;> simp [limitYears]; omega

/-! ## Sanctions (arts. 92, 93, 95, 99, 107) -/

/-- Source: Lei 57/2008 [anexo] art. 92 n.º 1 (vigor 2015-10-07). The five disciplinary sanctions, in increasing
severity. -/
inductive Sanction | advertencia | praticaSupervisionada | repreensao | suspensao | expulsao
  deriving DecidableEq, Repr

def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .praticaSupervisionada => 1 | .repreensao => 2 | .suspensao => 3 | .expulsao => 4

/-- Source: Lei 57/2008 [anexo] art. 92 n.º 1 b) e d) (vigor 2015-10-07). Supervised practice up to 12 months,
suspension up to 24 months; the other sanctions carry no duration. -/
def durationOk : Sanction → Nat → Bool
  | .praticaSupervisionada, m => 0 < m && m ≤ 12
  | .suspensao, m => 0 < m && m ≤ 24
  | _, m => m == 0

/-- Facts relevant to 92 n.º 2–6 (judgment facts as `Bool`). -/
structure Facts where
  culpaLeve : Bool
  prejuizoGrave : Bool
  deficitFormacao : Bool
  negligenciaGrave : Bool
  consequenciaAssinalavel : Bool
  reincideNasAnteriores : Bool
  afetaDignidade : Bool
  lesaTerceiros : Bool
  quotasUnpaidSince : Date
  today : Date
  nonPaymentCulpable : Bool
  muitoGrave : Bool
  vidaIntegridadeHonraPatrimonio : Bool
  deriving Repr

/-- Source: Lei 57/2008 [anexo] art. 92 n.º 2 a 6 (vigor 2015-10-07). The condition under which each sanction applies. -/
def warranted (f : Facts) : Sanction → Bool
  | .advertencia => f.culpaLeve && !f.prejuizoGrave
  | .praticaSupervisionada => f.deficitFormacao
  | .repreensao => (f.negligenciaGrave && !f.consequenciaAssinalavel) || f.reincideNasAnteriores
  | .suspensao => f.afetaDignidade || f.lesaTerceiros ||
      (f.nonPaymentCulpable && decide (Law.Prazos.addMonths f.quotasUnpaidSince 12 < f.today))
  | .expulsao => f.muitoGrave && f.vidaIntegridadeHonraPatrimonio

/-- Source: Lei 57/2008 [anexo] art. 92 n.º 7 (vigor 2015-10-07). A sanction more severe than repreensão registada
removes an office-holder from office immediately. -/
def removedFromOffice (holdsOffice : Bool) (s : Sanction) : Bool :=
  holdsOffice && Sanction.repreensao.rank < s.rank

/-- Source: Lei 57/2008 [anexo] art. 92 n.º 8 (vigor 2015-10-07). For professionals in free provision of services,
suspension and expulsion take the form of temporary or definitive interdiction in Portugal. -/
inductive Interdiction | temporary | definitive
  deriving DecidableEq, Repr

/-- Source: Lei 57/2008 [anexo] art. 92 n.º 8 (vigor 2015-10-07). The interdiction form of d) and e). -/
def freeProvisionForm : Sanction → Option Interdiction
  | .suspensao => some .temporary
  | .expulsao => some .definitive
  | _ => none

/-- After six months of unpaid quotas and up to the end of the twelfth (after notice) a member is
impeded under 75 n.º 3 but not suspendable on the quota ground of 92 n.º 5. -/
theorem quota_impediment_before_suspension (f : Facts) (h1 : f.afetaDignidade = false)
    (h2 : f.lesaTerceiros = false) (h3 : Law.Prazos.addMonths f.quotasUnpaidSince 6 < f.today)
    (h4 : ¬ Law.Prazos.addMonths f.quotasUnpaidSince 12 < f.today) :
    quotaImpediment f.quotasUnpaidSince f.today true = true ∧ warranted f .suspensao = false := by
  simp [quotaImpediment, warranted, h1, h2, h3, h4]

/-- Unpaid since 10 January 2025: the impediment starts on 11 July 2025 and the suspension on 11
January 2026, when only six and twelve months are complete. -/
example :
    let f : Date → Facts := fun t =>
      ⟨false, false, false, false, false, false, false, false, ⟨2025, 1, 10⟩, t, true, false, false⟩
    [10, 11].map (fun d => quotaImpediment ⟨2025, 1, 10⟩ ⟨2025, 7, d⟩ true) = [false, true] ∧
    [10, 11].map (fun d => warranted (f ⟨2026, 1, d⟩) .suspensao) = [false, true] := by
  decide

/-- Source: Lei 57/2008 [anexo] art. 93 n.º 5 (vigor 2024-03-01). Premeditation: the design formed at least 24 hours
before the infraction. -/
def premeditated (hoursBefore : Nat) : Bool := 24 ≤ hoursBefore

/-- The same calendar day `k` years later. -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-- Source: Lei 57/2008 [anexo] art. 93 n.º 6 (vigor 2024-03-01). Recidivism: same or same-type duty violated, after the
earlier infraction was punished and before three years from the end of serving its sanction. -/
def recidivism (sameDuty : Bool) (punished1 endServing1 t2 : Date) : Bool :=
  sameDuty && decide (punished1.key ≤ t2.key) && decide (t2.key < (plusYears endServing1 3).key)

/-- Source: Lei 57/2008 [anexo] art. 93 n.º 7 (vigor 2024-03-01). Accumulation: same occasion, or the later infraction
committed before the earlier one was punished. -/
def accumulation (sameOccasion : Bool) (punished1 t2 : Date) : Bool :=
  sameOccasion || decide (t2.key < punished1.key)

/-- Source: Lei 57/2008 [anexo] art. 93 n.º 3 a) (vigor 2024-03-01). Attenuating: more than five years of effective
practice without any sanction and with exemplary conduct. -/
def longCleanPractice (yearsPracticeNoSanction : Nat) (exemplary : Bool) : Bool :=
  5 < yearsPracticeNoSanction && exemplary

/-- Recidivism and (non-simultaneous) accumulation never overlap. -/
theorem recidivism_accumulation_disjoint (sd : Bool) (p e t : Date) :
    ¬ (recidivism sd p e t = true ∧ accumulation false p t = true) := by
  unfold recidivism accumulation; simp; omega

/-- Source: Lei 57/2008 [anexo] art. 95 n.º 1 e 2 (vigor 2015-10-07). Suspension of the sanction: only advertência,
repreensão registada and suspensão; 6 to 24 months for the first two, 12 to 36 months for suspension. -/
def suspensionTermOk : Sanction → Nat → Bool
  | .advertencia, m => 6 ≤ m && m ≤ 24
  | .repreensao, m => 6 ≤ m && m ≤ 24
  | .suspensao, m => 12 ≤ m && m ≤ 36
  | _, _ => false

/-- Source: Lei 57/2008 [anexo] art. 95 n.º 3 (vigor 2015-10-07). The suspension ends on a conviction in new
disciplinary proceedings. -/
def suspensionCeases (newConviction : Bool) : Bool := newConviction

/-- Source: Lei 57/2008 [anexo] art. 99 (vigor 2015-10-07). Limitation of sanctions, in months from the final decision;
no period is given for the advertência. -/
def sanctionLimitation : Sanction → Option Nat
  | .repreensao => some 1
  | .praticaSupervisionada => some 3
  | .suspensao => some 6
  | .expulsao => some 12
  | .advertencia => none

/-- Source: Lei 57/2008 [anexo] art. 99 (vigor 2015-10-07). Whether a sanction can no longer be executed after
`months` from the final decision. -/
def sanctionLapsed (s : Sanction) (months : Nat) : Bool :=
  match sanctionLimitation s with
  | some p => p ≤ months
  | none => false

theorem advertencia_no_limitation (m : Nat) : sanctionLapsed .advertencia m = false := rfl

/-- The more severe repreensão lapses before the less severe supervised practice. -/
theorem limitation_not_monotone :
    Sanction.praticaSupervisionada.rank < Sanction.repreensao.rank ∧
    sanctionLapsed .repreensao 1 = true ∧ sanctionLapsed .praticaSupervisionada 1 = false := by decide

/-- A suspended repreensão whose suspension ends more than one month after the final decision is already time-barred
under 99 a), read literally. -/
theorem revoked_suspension_reprimand_lapsed (m : Nat) (h : 1 ≤ m) : sanctionLapsed .repreensao m = true := by
  simp [sanctionLapsed, sanctionLimitation]; omega

/-- Source: Lei 57/2008 [anexo] art. 107 n.º 1 (vigor 2024-03-01). An expelled member may be rehabilitated on request
when more than five years have passed since the final decision and good conduct is shown. -/
def rehabilitationAllowed (requested goodConduct : Bool) (finalDecision today : Date) : Bool :=
  requested && goodConduct && decide ((plusYears finalDecision 5).key < today.key)

/-- Source: Lei 57/2008 [anexo] art. 54 n.º 3 b) (vigor 1900-01-01). Registration may be refused to an expelled
person until five years from the final decision have passed. -/
def registrationRefusableForExpulsion (finalDecision today : Date) : Bool :=
  decide (today.key < (plusYears finalDecision 5).key)

/-- On the fifth anniversary of the expulsion decision, registration can no longer be refused on that ground but
rehabilitation is not yet available. -/
theorem expulsion_anniversary_gap (d : Date) :
    registrationRefusableForExpulsion d (plusYears d 5) = false ∧
    rehabilitationAllowed true true d (plusYears d 5) = false := by
  simp [registrationRefusableForExpulsion, rehabilitationAllowed]

end Law.Acts.Lei_57_2008.P014
