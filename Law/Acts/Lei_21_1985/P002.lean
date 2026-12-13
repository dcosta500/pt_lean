import Law.Common
import Law.Justica.Magistrados

/-!
# Lei n.º 21/85 (Estatuto dos Magistrados Judiciais), batch 002

## Formalized (ctx `decreto`)
arts. 71, 73, 77, 83-D, 100, 101, 103, 111, 119, 122, 123, 123-B, 124, 129, 140, 141, 145, 147, 148, 149-A, 156, 157, 162.

## Modelling choices and readings
* Time limits are counted in elapsed whole days (or hours) from the triggering event; "no prazo de n dias" is
  "elapsed ≤ n". The statute's own rule on how the counting starts (CC art. 279) is not in this batch. Where a calendar
  date is needed, `Law.Date` is used; `addMonths` clamps the day to the length of the target month.
* Art. 71 n.º 1 a): "crime doloso praticado no exercício de funções ou punível com pena de prisão superior a três anos"
  is read with "doloso" qualifying both limbs (`Crime.qualifying`). Pronúncia for a doloso crime that is neither in
  functions nor above 3 years has no effect; designation of trial day for such a crime depends on a decision of the
  CSM (n.º 2). `art71_pronuncia_minor_none_but_trial_day_csm` shows the asymmetry; it is not read as a defect.
* Art. 73 f): "faltas por motivo de doença que não excedam 180 dias em cada ano" has two readings: only the days above
  180 are discounted (`discountedDays`, main) or, once the year exceeds 180, all the days are discounted
  (`discountedDaysCliff`). `sick_readings_differ` gives the cases. Art. 73 b) is read as applying to both the
  disciplinary and the criminal suspension, "arquivamento ou absolvição" being a single Bool. Periods not listed
  in art. 73 are discounted (`Period.other`).
* Art. 83-D: the suspension lasts while the cause lasts, up to six months counted from the instauração (n.º 1 caps it;
  n.º 3 says the period resumes when the cause ceases; the cap is read as prevailing: `resumeDate`).
* Art. 100/101: the first limb of art. 101 n.º 1 is read as needing a grave or very grave infraction showing both
  lack of interest and manifest disprestige; the second limb (condenação em pena de prisão) needs no gravity.
* Art. 119 n.º 2: "as cinco primeiras testemunhas indicadas" are the witnesses in positions 1 to 5 of the list.
* Art. 123 n.º 2: an ordinary nullity that occurs before or with the defence is cured unless raised in the defence;
  one occurring later is cured unless raised within 5 days of knowledge.
* Art. 140 n.º 4: "dentro dos trinta dias anteriores à cessação" is read as the 30 days strictly before the cessation
  date; "primeiros sessenta dias posteriores" as the 60 days after the vacancy date (not the vacancy day itself).
* Art. 141: art. 142 (distribution of seats) is not part of this batch; the juízes de direito are only required to be
  placed in one of the four areas that art. 142 lists (Lisboa, Porto/Guimarães, Coimbra, Évora).
* Art. 147 n.º 4 c): "falta não justificada ... por três meses consecutivos" is read as at least 3 consecutive months
  of unjustified absence. n.º 6 is read as referring to the suspension requested under n.º 5 (the "número anterior").
* Art. 147 n.º 1: "não renovável" is read as: no second term at all (`mayServeAgain`), not only no consecutive one.
* Art. 148 n.º 5: three quarters of one UC with floor division in cents; the UC is an input. n.º 4: the salary of the
  vogal magistrado of the highest category is `sal` of that category (an input).
* Art. 156 n.º 2: abstentions are not counted ("pluralidade dos votos"); the casting vote only matters in a tie, and
  only if the president voted. n.º 3: quorum counts members, so the consultive attendees of n.º 4-5 do not count.
* Art. 162 n.º 2: "com mais de 15 anos de serviço e notação de Muito Bom" is read as qualifying both desembargadores
  and juízes de direito (`eligibleCandidate`); the narrow reading (only juízes de direito) is `eligibleCandidateNarrow`.
  n.º 4: "categoria ou antiguidade inferiores" is read disjunctively (lower in either is barred); the weak reading
  (barred only if lower in both) is `inspectorAllowedWeak`.

## Findings
None claimed. `art162_n5_vs_n4` shows that under n.º 5 alone an extraordinary inspector can be less senior than the
inspected conselheiro, which n.º 4 would forbid for an inspection of service and merit; this depends on whether
n.º 4 applies to the inspector designated by n.º 5, which the text does not say, so it is not claimed as a defect.

## Left out
Art. 155 (competence of the juiz secretário) is triaged as organisational. Art. 140 n.º 1-2 (electoral roll,
postal vote), art. 141 n.º 4 (list drawn up by the CSM) beyond the Bool, art. 147 n.º 10, art. 123-B choice among
the three proposals, art. 124 n.º 1-2 beyond the listed recipients, art. 129 n.º 2 (adapted application of arts.
119 to 123), art. 148 n.º 1, n.º 6, n.º 7 and the content of art. 17 rights, art. 156 n.º 1 (monthly meeting), art. 157 n.º 3 (art. 156 applies to the sections "com as necessárias adaptações", so
the adapted quorum is not decidable from the text).
-/

namespace Law.Acts.Lei_21_1985.P002

open Law.Justica.Magistrados (Classif Licenca Gravidade)

/-- First day of the month `k` months after `t`, with the day clamped to the length of that month. -/
def addMonths (t : Law.Date) (k : Nat) : Law.Date :=
  let total := t.y * 12 + (t.m - 1) + k
  let y := total / 12
  let m := total % 12 + 1
  ⟨y, m, min t.d (Law.Date.daysInMonth y m)⟩

/-- Category of a magistrado judicial, in increasing order of rank. -/
inductive Category | juizDeDireito | desembargador | conselheiroSTJ
  deriving DecidableEq, Repr

/-- Rank of a category (higher is more senior). -/
def Category.rank : Category → Nat
  | .juizDeDireito => 0
  | .desembargador => 1
  | .conselheiroSTJ => 2

/-- A crime for the purposes of the suspension rules. -/
structure Crime where
  doloso : Bool
  inFunctions : Bool
  maxPrisonMonths : Nat

/-- "crime doloso praticado no exercício de funções ou punível com pena de prisão superior a três anos". -/
def Crime.qualifying (c : Crime) : Bool := c.doloso && (c.inFunctions || 36 < c.maxPrisonMonths)

/-! ## Art. 71 — Suspensão de funções -/

/-- What the judge is notified of. -/
inductive Notification
  | pronuncia (c : Crime)
  | diaJulgamento (c : Crime)
  | suspensaoPreventiva
  | suspensaoArt66n6
  | deliberacaoInquerito
  deriving Inhabited

/-- Effect on the functions of the judge. -/
inductive Effect | suspendedOnNotificationDay | dependsOnCSM | noEffect
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 71 n.º 1 (vigor 2020-01-01). Suspension of functions on the day of notification
(alíneas a) to d)); n.º 2: designation of trial day for another doloso crime depends on the CSM. -/
def suspensionEffect : Notification → Effect
  | .pronuncia c => if c.qualifying then .suspendedOnNotificationDay else .noEffect
  | .diaJulgamento c =>
      if c.qualifying then .suspendedOnNotificationDay
      else if c.doloso then .dependsOnCSM else .noEffect
  | .suspensaoPreventiva => .suspendedOnNotificationDay
  | .suspensaoArt66n6 => .suspendedOnNotificationDay
  | .deliberacaoInquerito => .suspendedOnNotificationDay

/-- Source: Lei 21/1985 [decreto] art. 71 n.º 2 (vigor 2020-01-01). Whether the judge ends up suspended, given the CSM decision. -/
def suspended (n : Notification) (csmDecidesToSuspend : Bool) : Bool :=
  match suspensionEffect n with
  | .suspendedOnNotificationDay => true
  | .dependsOnCSM => csmDecidesToSuspend
  | .noEffect => false

theorem art71_pronuncia_minor_none_but_trial_day_csm :
    ∃ c : Crime, suspensionEffect (.pronuncia c) = .noEffect ∧
      suspensionEffect (.diaJulgamento c) = .dependsOnCSM :=
  ⟨⟨true, false, 36⟩, by decide⟩

theorem art71_qualifying_immediate (c : Crime) (h : c.qualifying = true) :
    suspensionEffect (.pronuncia c) = .suspendedOnNotificationDay ∧
      suspensionEffect (.diaJulgamento c) = .suspendedOnNotificationDay := by
  simp [suspensionEffect, h]

theorem art71_nondoloso_never (c : Crime) (h : c.doloso = false) (csm : Bool) :
    suspended (.pronuncia c) csm = false ∧ suspended (.diaJulgamento c) csm = false := by
  simp [suspended, suspensionEffect, Crime.qualifying, h]

/-! ## Art. 73 — Tempo de serviço para a antiguidade -/

/-- A period of absence or special status in the career. -/
inductive Period
  | highOffice
  | preventiveSuspension (endedInArquivamentoOuAbsolvicao : Bool)
  | suspensionArt66n6
  | suspensionArt71d (deliberationConfirmed : Bool)
  | prisaoPreventiva (endedInArquivamentoOuAbsolvicao : Bool)
  | sickLeave
  | absenceArt10 (withinLimits : Bool)
  | licenca (l : Licenca)
  | other

/-- Source: Lei 21/1985 [decreto] art. 73 a)-h) (vigor 1900-01-01). Days of the period discounted from antiguidade;
for `sickLeave`, `days` is the total of sick absences in the year and only those above 180 are discounted. -/
def discountedDays (p : Period) (days : Nat) : Nat :=
  match p with
  | .highOffice => 0
  | .preventiveSuspension ok => if ok then 0 else days
  | .suspensionArt66n6 => 0
  | .suspensionArt71d confirmed => if confirmed then days else 0
  | .prisaoPreventiva ok => if ok then 0 else days
  | .sickLeave => days - 180
  | .absenceArt10 within => if within then 0 else days
  | .licenca .formacao => 0
  | .licenca .orgInternacional => 0
  | .licenca _ => days
  | .other => days

/-- Alternative reading of art. 73 f): if the sick absences of the year exceed 180 days all of them are discounted. -/
def discountedDaysCliff (daysInYear : Nat) : Nat := if daysInYear ≤ 180 then 0 else daysInYear

theorem sick_readings_differ :
    discountedDays .sickLeave 200 = 20 ∧ discountedDaysCliff 200 = 200 ∧
    (∀ d, d ≤ 180 → discountedDays .sickLeave d = 0 ∧ discountedDaysCliff d = 0) := by
  refine ⟨by decide, by decide, fun d h => ⟨?_, ?_⟩⟩
  · simp [discountedDays]; omega
  · simp [discountedDaysCliff, h]

theorem art73_never_more_than_period (p : Period) (days : Nat) : discountedDays p days ≤ days := by
  cases p <;> unfold discountedDays <;> (try split) <;> (try split) <;> omega

theorem art73_unconfirmed_71d_not_discounted (days : Nat) :
    discountedDays (.suspensionArt71d false) days = 0 := rfl

/-! ## Art. 77 — Reclamações da lista de antiguidade -/

/-- Source: Lei 21/1985 [decreto] art. 77 n.º 1 (vigor 1900-01-01). The reclamation to the CSM is on time within 15 days
of the divulgação of the list. -/
def reclamationOnTime (daysSinceDivulgacao : Nat) : Bool := daysSinceDivulgacao ≤ 15

/-- Source: Lei 21/1985 [decreto] art. 77 n.º 2 (vigor 1900-01-01). Those who may be prejudiced must be identified in the
request and notified electronically; their response is on time within 15 days of the notification. -/
def responseOnTime (daysSinceNotification : Nat) : Bool := daysSinceNotification ≤ 15

/-- Source: Lei 21/1985 [decreto] art. 77 n.º 3 (vigor 1900-01-01). Day (counted from the notification of the
interested judges) on which the 30 days for the CSM decision start: the day the last response is presented if all
responded, otherwise the end of the 15-day response period. -/
def decisionPeriodStart (notificationDay : Nat) (lastResponseDay : Option Nat) (allResponded : Bool) : Nat :=
  match lastResponseDay with
  | some d => if allResponded then d else notificationDay + 15
  | none => notificationDay + 15

/-- Source: Lei 21/1985 [decreto] art. 77 n.º 3 (vigor 1900-01-01). Last day for the CSM deliberation. -/
def decisionDeadline (notificationDay : Nat) (lastResponseDay : Option Nat) (allResponded : Bool) : Nat :=
  decisionPeriodStart notificationDay lastResponseDay allResponded + 30

theorem art77_decision_start_not_after_period_end (n d : Nat) (h : d ≤ n + 15) :
    decisionPeriodStart n (some d) true ≤ n + 15 := by
  simp [decisionPeriodStart]; omega

/-! ## Art. 83-D — Suspensão da prescrição -/

/-- Source: Lei 21/1985 [decreto] art. 83-D n.º 1-2 (vigor 1900-01-01). The prescription is suspended only if an
infraction of the judge is found and, cumulatively: the proceedings were started within 60 days of the suspicion, the
disciplinary procedure within 60 days of receiving them, and the right to start it had not already lapsed. -/
def prescriptionSuspends (infractionFound : Bool) (daysSuspicionToProceeding daysReceiptToDisciplinary : Nat)
    (alreadyLapsed : Bool) : Bool :=
  infractionFound && daysSuspicionToProceeding ≤ 60 && daysReceiptToDisciplinary ≤ 60 && !alreadyLapsed

/-- Source: Lei 21/1985 [decreto] art. 83-D n.º 1 and n.º 3 (vigor 1900-01-01). Day on which the prescription period
runs again: when the cause ceases, but not later than six months after the suspension began. -/
def resumeDate (start causeEnd : Law.Date) : Law.Date :=
  if causeEnd.toDays ≤ (addMonths start 6).toDays then causeEnd else addMonths start 6

theorem resume_within_cap (start causeEnd : Law.Date) :
    (resumeDate start causeEnd).toDays ≤ (addMonths start 6).toDays := by
  unfold resumeDate; split <;> omega

theorem resume_not_after_cause (start causeEnd : Law.Date) :
    (resumeDate start causeEnd).toDays ≤ causeEnd.toDays ∨
      (addMonths start 6).toDays < causeEnd.toDays := by
  unfold resumeDate; split <;> omega

/-- The suspension is never granted when the right to start disciplinary proceedings had already lapsed. -/
theorem art83D_lapsed_never (a : Bool) (x y : Nat) : prescriptionSuspends a x y true = false := by
  simp [prescriptionSuspends]

/-! ## Art. 100 — Sanção de transferência -/

/-- Source: Lei 21/1985 [decreto] art. 100 n.º 1 (vigor 1900-01-01). Transfer applies to grave or very grave infractions
that affect the prestige required of the judge and call into question his permanence in the social environment or court. -/
def transferApplicable (g : Gravidade) (affectsPrestige callsPermanenceIntoQuestion : Bool) : Bool :=
  g != .leve && affectsPrestige && callsPermanenceIntoQuestion

/-- Source: Lei 21/1985 [decreto] art. 100 n.º 2 (vigor 1900-01-01). The transferred judge may not return to the
comarca or tribunal de competência territorial alargada in the three years after the sanction is applied. -/
def returnBarred (applied candidate : Law.Date) : Bool := candidate.toDays < (addMonths applied 36).toDays

theorem art100_leve_never (a b : Bool) : transferApplicable .leve a b = false := by
  simp [transferApplicable]

/-! ## Art. 101 — Sanção de suspensão de exercício -/

/-- Source: Lei 21/1985 [decreto] art. 101 n.º 1 (vigor 1900-01-01). Suspension applies to grave or very grave infractions
showing lack of interest in the function and manifest disprestige, or when the judge is sentenced to prison. -/
def suspensionApplicable (g : Gravidade) (lackOfInterest manifestDisprestige sentencedToPrison : Bool) : Bool :=
  (g != .leve && lackOfInterest && manifestDisprestige) || sentencedToPrison

/-- Source: Lei 21/1985 [decreto] art. 101 n.º 2 (vigor 1900-01-01). Days of the sanction still to be served after
discounting the prison time served. -/
def remainingSuspension (sanctionDays prisonDaysServed : Nat) : Nat := sanctionDays - prisonDaysServed

theorem art101_prison_regardless_of_gravity (a b : Bool) :
    suspensionApplicable .leve a b true = true := by simp [suspensionApplicable]

theorem art101_remaining_le (s p : Nat) : remainingSuspension s p ≤ s := by
  simp [remainingSuspension]

/-! ## Art. 103 — Efeitos da transferência -/

/-- Source: Lei 21/1985 [decreto] art. 103 n.º 1-2 (vigor 1900-01-01). Days of antiguidade lost by transfer: 60, unless
in exceptional, duly grounded cases the CSM reduces (`csmLoss`) or eliminates (`csmLoss = 0`) the effect. -/
def antiguidadeLoss (exceptionalAndGrounded : Bool) (csmLoss : Nat) : Nat :=
  if exceptionalAndGrounded then min csmLoss 60 else 60

theorem art103_loss_le_60 (e : Bool) (c : Nat) : antiguidadeLoss e c ≤ 60 := by
  unfold antiguidadeLoss; split <;> omega

theorem art103_no_exception_full (c : Nat) : antiguidadeLoss false c = 60 := rfl

/-! ## Art. 111 — Natureza confidencial do procedimento -/

/-- Source: Lei 21/1985 [decreto] art. 111 n.º 1 (vigor 1900-01-01). The procedure is confidential until the final
decision, without prejudice to art. 120.º-A (`publicUnderArt120A`). -/
def confidential (finalDecisionTaken publicUnderArt120A : Bool) : Bool := !finalDecisionTaken && !publicUnderArt120A

/-- Source: Lei 21/1985 [decreto] art. 111 n.º 2 and n.º 4 (vigor 1900-01-01). The arguido (or his defender) may examine
the file and get copies at any time, unless the instrutor, by grounded despacho, considers that access may hinder the
discovery of the truth; after the notification of art. 118 access is always allowed. -/
def mayExamineFile (afterArt118Notification instrutorDeniedByGroundedDespacho : Bool) : Bool :=
  afterArt118Notification || !instrutorDeniedByGroundedDespacho

/-- Source: Lei 21/1985 [decreto] art. 111 n.º 3 (vigor 1900-01-01). The instrutor rules on a request for copies or
certificates within five days. -/
def copiesRuledOnTime (daysSinceRequest : Nat) : Bool := daysSinceRequest ≤ 5

theorem art111_access_after_118 (denied : Bool) : mayExamineFile true denied = true := by
  simp [mayExamineFile]

/-! ## Art. 119 — Defesa do arguido -/

/-- A probative step requested by the arguido. `witness k`: the witness in position `k` (from 1) of his list. -/
inductive Diligence | witness (position : Nat) | document | other

/-- Source: Lei 21/1985 [decreto] art. 119 n.º 1 (vigor 1900-01-01). At most 20 witnesses may be indicated. -/
def witnessListAdmissible (n : Nat) : Bool := n ≤ 20

/-- Source: Lei 21/1985 [decreto] art. 119 n.º 2 (vigor 1900-01-01). The instrutor may refuse, by grounded despacho, a
diligence manifestly dilatory, impertinent or unnecessary, but never the first five witnesses nor the documents. -/
def mayRefuse (d : Diligence) (manifestlyUseless groundedDespacho : Bool) : Bool :=
  groundedDespacho && manifestlyUseless &&
    (match d with
     | .witness k => decide (5 < k)
     | .document => false
     | .other => true)

/-- Source: Lei 21/1985 [decreto] art. 119 n.º 3 (vigor 1900-01-01). The administrative challenge against a refusal is on
time within 10 days. -/
def impugnacaoOnTime (daysSinceRefusal : Nat) : Bool := daysSinceRefusal ≤ 10

theorem art119_first_five_never_refused (k : Nat) (hk : k ≤ 5) (a b : Bool) :
    mayRefuse (.witness k) a b = false := by
  have : ¬ (5 < k) := by omega
  simp [mayRefuse, this]

theorem art119_documents_never_refused (a b : Bool) : mayRefuse .document a b = false := by
  simp [mayRefuse]

/-! ## Art. 122 — Início da produção de efeitos das sanções -/

/-- Source: Lei 21/1985 [decreto] art. 122 (vigor 1900-01-01). The sanction takes effect the day after the notification
of the arguido (art. 121), or 15 days after the edital is posted if his whereabouts are unknown. -/
def sanctionEffectDate (whereaboutsKnown : Bool) (notified editalPosted : Law.Date) : Law.Date :=
  if whereaboutsKnown then Law.Date.addDays notified 1 else Law.Date.addDays editalPosted 15

/-! ## Art. 123 — Nulidades e irregularidades -/

/-- A defect in the disciplinary procedure. -/
inductive Defect
  | missingHearingWithDefence
  | essentialDiligenceOmitted (stillUsefulOrMandatory : Bool)
  | other (occurredAfterDefence : Bool)

/-- Source: Lei 21/1985 [decreto] art. 123 n.º 1 (vigor 1900-01-01). Nulidade insuprível: lack of hearing of the arguido
with possibility of defence, and omission of essential diligences that can still usefully be done or were mandatory. -/
def insuprivel : Defect → Bool
  | .missingHearingWithDefence => true
  | .essentialDiligenceOmitted b => b
  | .other _ => false

/-- Source: Lei 21/1985 [decreto] art. 123 n.º 2 (vigor 1900-01-01). The defect is cured: an ordinary one is cured unless
raised in the defence or, if it occurred later, within 5 days of knowledge (`raisedAfterDays`). An insuprível one is
never cured. -/
def cured (d : Defect) (raisedInDefence : Bool) (raisedAfterDays : Option Nat) : Bool :=
  if insuprivel d then false
  else match d with
    | .other true => match raisedAfterDays with | some k => decide (5 < k) | none => true
    | _ => !raisedInDefence

theorem art123_insuprivel_never_cured (d : Defect) (h : insuprivel d = true) (r : Bool) (k : Option Nat) :
    cured d r k = false := by
  simp [cured, h]

theorem art123_late_defect_five_days (k : Nat) :
    cured (.other true) false (some k) = decide (5 < k) := by
  simp [cured, insuprivel]

/-! ## Art. 123-B — Tramitação do processo de averiguação -/

/-- The three proposals the instrutor may make. -/
inductive Proposal | arquivamento | instauracaoProcedimento | advertenciaNaoRegistada
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 123-B (vigor 1900-01-01). Last day for the instrutor to finish collecting the
elements and propose one of the three outcomes: 30 days after his appointment. -/
def averiguacaoDeadline (nomeacao : Law.Date) : Law.Date := Law.Date.addDays nomeacao 30

/-- Source: Lei 21/1985 [decreto] art. 123-B (vigor 1900-01-01). The report is within time if sent in at most 30 days. -/
def averiguacaoOnTime (daysSinceNomeacao : Nat) : Bool := daysSinceNomeacao ≤ 30

/-! ## Art. 124 — Tramitação inicial do procedimento de sindicância -/

/-- Entities to which the beginning of the sindicância is communicated. -/
inductive Recipient | procuradoriaGeral | ordemAdvogados | ordemSolicitadoresAE | conselhoOficiaisJustica
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 124 n.º 1 (vigor 1900-01-01). Entities that must be notified of the start of the
sindicância (besides the announcement on the CSM website). -/
def sindicanciaRecipients : List Recipient :=
  [.procuradoriaGeral, .ordemAdvogados, .ordemSolicitadoresAE, .conselhoOficiaisJustica]

/-- Source: Lei 21/1985 [decreto] art. 124 n.º 2 (vigor 1900-01-01). The communications and announcement must identify the
services and the period in which anyone with a complaint may come forward. -/
def announcementValid (identifiesServices indicatesPeriod : Bool) : Bool := identifiesServices && indicatesPeriod

/-- Source: Lei 21/1985 [decreto] art. 124 n.º 3 (vigor 1900-01-01). A written complaint must fully identify the complainant. -/
def complaintAdmissible (fullIdentification : Bool) : Bool := fullIdentification

/-- Source: Lei 21/1985 [decreto] art. 124 n.º 4 (vigor 1900-01-01). The sindicante must set the day, hour and place for the
complainant's statement within 48 hours of receiving the complaint. -/
def statementDateSetOnTime (hoursSinceReceipt : Nat) : Bool := hoursSinceReceipt ≤ 48

theorem art124_four_recipients : sindicanciaRecipients.length = 4 := by decide

/-! ## Art. 129 — Sequência do processo de revisão -/

/-- Source: Lei 21/1985 [decreto] art. 129 n.º 1 (vigor 1900-01-01). The CSM decides within 30 days of the request whether
the requirements for revision are met. -/
def revisionDecisionOnTime (daysSinceRequest : Nat) : Bool := daysSinceRequest ≤ 30

/-- Source: Lei 21/1985 [decreto] art. 129 n.º 2 (vigor 1900-01-01). If revision is decided, a new instrutor is appointed
and arts. 119 to 123 apply with adaptations; otherwise the procedure goes no further. -/
def revisionContinues (requirementsMet : Bool) : Option (List Nat) :=
  if requirementsMet then some (List.range' 119 5) else none

theorem art129_includes_art122 : (revisionContinues true).map (fun l => l.contains 122) = some true := by decide

/-! ## Art. 140 — Princípios eleitorais -/

/-- Source: Lei 21/1985 [decreto] art. 140 n.º 3 (vigor 1900-01-01). Electoral college of the judge vogais: judges in
effective judicial service, excluding those in a non-judicial comissão de serviço. -/
def inElectoralCollege (effectiveJudicialService nonJudicialCommission : Bool) : Bool :=
  effectiveJudicialService && !nonJudicialCommission

/-- Source: Lei 21/1985 [decreto] art. 140 n.º 4 (vigor 1900-01-01). The election takes place within the 30 days before the
cessation of the offices or in the first 60 days after a vacancy. -/
def electionDateAllowed (election : Law.Date) (cessation vacancy : Option Law.Date) : Bool :=
  (match cessation with
   | some c => decide (c.toDays - 30 ≤ election.toDays) && decide (election.toDays < c.toDays)
   | none => false) ||
  (match vacancy with
   | some v => decide (v.toDays < election.toDays) && decide (election.toDays ≤ v.toDays + 60)
   | none => false)

/-- Source: Lei 21/1985 [decreto] art. 140 n.º 4 (vigor 1900-01-01). The election is announced by a notice in the Diário da
República at least 45 days in advance. -/
def noticeInTime (noticePublished election : Law.Date) : Bool :=
  decide (noticePublished.toDays + 45 ≤ election.toDays)

/-- After a vacancy, if the notice cannot be published before the vacancy, the election can only be held between 45 and
60 days after it: a window of at most 16 days. -/
theorem art140_vacancy_window (election notice v : Law.Date)
    (h1 : electionDateAllowed election none (some v) = true) (h2 : noticeInTime notice election = true)
    (h3 : v.toDays ≤ notice.toDays) :
    v.toDays + 45 ≤ election.toDays ∧ election.toDays ≤ v.toDays + 60 := by
  simp [electionDateAllowed, noticeInTime] at h1 h2
  omega

/-! ## Art. 141 — Organização de listas -/

/-- Areas of the Relações indicated in art. 142. -/
inductive Area | lisboa | portoGuimaraes | coimbra | evora
  deriving DecidableEq, Repr

/-- A candidate: identity, category and (for juízes de direito) area of placement. -/
structure Candidate where
  id : Nat
  cat : Category
  area : Option Area

/-- A list for the election of the judge vogais. -/
structure Lista where
  proposers : Nat
  efetivos : List Candidate
  suplentes : List Candidate

/-- Number of candidates of a category in a list of candidates. -/
def countCat (l : List Candidate) (c : Category) : Nat := (l.filter (fun x => x.cat == c)).length

/-- Source: Lei 21/1985 [decreto] art. 141 n.º 1-2 (vigor 1900-01-01). A list is valid if proposed by at least 20 electors,
has one suplente per effective candidate, and the effectives are one juiz conselheiro do STJ, two juízes desembargadores
and four juízes de direito placed in the areas of art. 142. -/
def Lista.valid (l : Lista) : Bool :=
  20 ≤ l.proposers && countCat l.efetivos .conselheiroSTJ == 1 && countCat l.efetivos .desembargador == 2 &&
  countCat l.efetivos .juizDeDireito == 4 && l.efetivos.length == 7 &&
  l.suplentes.length == l.efetivos.length &&
  l.efetivos.all (fun c => c.cat != .juizDeDireito || c.area.isSome)

/-- Source: Lei 21/1985 [decreto] art. 141 n.º 3 (vigor 1900-01-01). No candidate (effective or substitute) appears in more
than one list. -/
def listsDisjoint : List Lista → Bool
  | [] => true
  | l :: ls =>
      let ids := (l.efetivos ++ l.suplentes).map (·.id)
      ls.all (fun m => ((m.efetivos ++ m.suplentes).map (·.id)).all (fun i => !ids.contains i)) && listsDisjoint ls

/-- Source: Lei 21/1985 [decreto] art. 141 n.º 4 (vigor 1900-01-01). Without lists, the election is held on a list drawn up by
the CSM with the composition of n.º 2 and n.º 3; otherwise on the submitted lists. -/
def listsToVoteOn (submitted : List Lista) (csmList : Lista) : List Lista :=
  if submitted.isEmpty then [csmList] else submitted

theorem art141_valid_has_seven (l : Lista) (h : l.valid = true) : l.efetivos.length = 7 := by
  simp [Lista.valid] at h
  simp_all

/-! ## Art. 145 — Contencioso eleitoral -/

/-- Source: Lei 21/1985 [decreto] art. 145 n.º 1 (vigor 1900-01-01). The challenge to the STJ is on time within 48 hours. -/
def electoralChallengeOnTime (hoursSinceDecision : Nat) : Bool := hoursSinceDecision ≤ 48

/-- Source: Lei 21/1985 [decreto] art. 145 n.º 1 (vigor 1900-01-01). The STJ section decides within 48 hours of admission. -/
def electoralDecisionOnTime (hoursSinceAdmission : Nat) : Bool := hoursSinceAdmission ≤ 48

/-- Source: Lei 21/1985 [decreto] art. 145 n.º 2 (vigor 1900-01-01). Irregularities in voting or counting annul the election
only if they influenced its result. -/
def electionAnnulled (irregularity influencedResult : Bool) : Bool := irregularity && influencedResult

theorem art145_harmless_irregularity (i : Bool) : electionAnnulled i false = false := by
  simp [electionAnnulled]

/-! ## Art. 147 — Exercício dos cargos -/

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 1 (vigor 1900-01-01). Length of the term of the elected vogais, in months. -/
def termMonths : Nat := 48

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 1 (vigor 1900-01-01). The term is not renewable: a person who completed a
term may not hold it again. -/
def mayServeAgain (completedTerms : Nat) : Bool := completedTerms == 0

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 3 (vigor 1900-01-01). The mandate is suspended by pronúncia or designation of
trial day for a qualifying doloso crime, or by preventive suspension in disciplinary proceedings. -/
def mandateSuspendedByEvent (pronouncedOrTrialDay : Bool) (c : Crime) (preventiveSuspension : Bool) : Bool :=
  (pronouncedOrTrialDay && c.qualifying) || preventiveSuspension

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 5 (vigor 1900-01-01). A vogal may ask for temporary suspension of the mandate
for illness or maternity/paternity leave for at most 180 days. -/
def temporarySuspensionAdmissible (daysRequested : Nat) : Bool := daysRequested ≤ 180

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 4 and n.º 6 (vigor 1900-01-01). The mandate is lost by renúncia, definitive
impediment, three consecutive months of absence not justified by the plenary, a sanction removing him from service, or a
requested suspension lasting more than 180 days (equated to definitive impediment). -/
def mandateLost (renounced definitiveImpediment : Bool) (unjustifiedConsecutiveMonths : Nat)
    (sanctionRemovesFromService : Bool) (requestedSuspensionDays : Nat) : Bool :=
  renounced || definitiveImpediment || decide (3 ≤ unjustifiedConsecutiveMonths) || sanctionRemovesFromService ||
  decide (180 < requestedSuspensionDays)

/-- Result of a vacancy of an elected vogal. -/
inductive Filling | suplenteCalled | vacancyAndNewElection
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 2 (vigor 1900-01-01). When the vogal leaves the category, loses the mandate or
resigns the substitute is called, and without one the vacancy is declared and a new election held. -/
def fillVacancy (hasSuplente : Bool) : Filling := if hasSuplente then .suplenteCalled else .vacancyAndNewElection

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 7 (vigor 1900-01-01). On suspension of the mandate of an elected vogal the
substitute is called (if there is one). -/
def suspensionSubstitute (hasSuplente : Bool) : Bool := hasSuplente

/-- Kind of vogal, by alínea of art. 137 n.º 1. -/
inductive VogalKind | designatedByPresident | electedByAssembly | electedByJudges
  deriving DecidableEq, Repr

/-- Who decides the loss of mandate. -/
inductive LossDecider | designatingEntity | notSpecified
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 8 (vigor 1900-01-01). For the vogals of art. 137 n.º 1 a) and b) the CSM only
verifies the loss and communicates it to the entity that designated them, which decides. -/
def lossDecider : VogalKind → LossDecider
  | .designatedByPresident => .designatingEntity
  | .electedByAssembly => .designatingEntity
  | .electedByJudges => .notSpecified

/-- Source: Lei 21/1985 [decreto] art. 147 n.º 9 (vigor 1900-01-01). The vogal stays in office until effectively replaced,
even after the term ended. -/
def stillInOffice (effectivelyReplaced : Bool) : Bool := !effectivelyReplaced

theorem art147_180_boundary :
    mandateLost false false 0 false 180 = false ∧ mandateLost false false 0 false 181 = true := by decide

theorem art147_request_over_180_inadmissible_and_loss (d : Nat) (h : 180 < d) :
    temporarySuspensionAdmissible d = false ∧ mandateLost false false 0 false d = true := by
  simp [temporarySuspensionAdmissible, mandateLost]; omega

theorem art147_term_not_renewable : mayServeAgain 1 = false := by decide

/-! ## Art. 148 — Estatuto dos membros do CSM -/

/-- Source: Lei 21/1985 [decreto] art. 148 n.º 3 (vigor 1900-01-01). Vogals work full time unless they renounce, in which
case their service in the court of origin is reduced. -/
def fullTime (renouncedFullTime : Bool) : Bool := !renouncedFullTime

/-- Highest category among a list of categories. -/
def highestCategory : List Category → Option Category
  | [] => none
  | c :: cs => match highestCategory cs with
    | none => some c
    | some d => if d.rank < c.rank then some c else some d

/-- Source: Lei 21/1985 [decreto] art. 148 n.º 4 (vigor 1900-01-01). A full-time vogal earns the salary of the vogal magistrado
of the highest category; `sal` is the salary of each category and `vogalMagistrados` their categories. -/
def fullTimeVogalSalary (sal : Category → Cents) (vogalMagistrados : List Category) : Option Cents :=
  (highestCategory vogalMagistrados).map sal

/-- Source: Lei 21/1985 [decreto] art. 148 n.º 5 (vigor 1900-01-01). Senha de presença for each session of the plenary or
conselho permanente: three quarters of the Unidade de Conta (`uc`, in cents; floor division). -/
def senhaDePresenca (uc : Int) : Int := uc * 3 / 4

/-- Source: Lei 21/1985 [decreto] art. 148 n.º 5 (vigor 1900-01-01). Ajudas de custo and transport expenses are due if the
member is domiciled outside the Lisbon metropolitan area. -/
def hasTravelAllowance (domiciledOutsideLisbonArea : Bool) : Bool := domiciledOutsideLisbonArea

/-- Source: Lei 21/1985 [decreto] art. 148 n.º 2 (vigor 1900-01-01). Rights of art. 17 extended to all members: alíneas d),
e), g), h) of n.º 1 (and, as special passport, n.º 3, and n.º 4). -/
def extendedArt17Alineas : List Char := ['d', 'e', 'g', 'h']

theorem art148_senha_le_uc (uc : Int) (h : 0 ≤ uc) : senhaDePresenca uc ≤ uc := by
  unfold senhaDePresenca
  omega

theorem art148_salary_is_top (sal : Category → Cents) :
    fullTimeVogalSalary sal [.juizDeDireito, .conselheiroSTJ, .desembargador] = some (sal .conselheiroSTJ) := by
  simp [fullTimeVogalSalary, highestCategory, Category.rank]

/-! ## Art. 149-A — Relatório de atividade -/

/-- Source: Lei 21/1985 [decreto] art. 149-A (vigor 2020-01-01). The CSM sends to the Assembleia da República, by 31 May of
each year, the activity report of the previous judicial year. -/
def reportDeadline (year : Nat) : Law.Date := ⟨year, 5, 31⟩

/-- Source: Lei 21/1985 [decreto] art. 149-A (vigor 2020-01-01). Whether the report sent on `sent` is on time for the year
in which it is sent. -/
def reportOnTime (sent : Law.Date) : Bool := decide (sent.toDays ≤ (reportDeadline sent.y).toDays)

/-! ## Art. 156 — Funcionamento do plenário -/

/-- Outcome of a vote. -/
inductive Result | approved | rejected | unresolved
  deriving DecidableEq, Repr

/-- Source: Lei 21/1985 [decreto] art. 156 n.º 2 (vigor 2020-01-01). Deliberation by plurality of votes (votes in favour
against votes against), the president's vote deciding a tie (`presidentVote`: `none` if he did not vote). -/
def plenaryResult (inFavour against : Nat) (presidentVote : Option Bool) : Result :=
  if against < inFavour then .approved
  else if inFavour < against then .rejected
  else match presidentVote with
    | some true => .approved
    | some false => .rejected
    | none => .unresolved

/-- Source: Lei 21/1985 [decreto] art. 156 n.º 3 (vigor 2020-01-01). Deliberations are valid only with at least 12 members
present; consultive attendees do not count. -/
def plenaryQuorum (membersPresent : Nat) : Bool := 12 ≤ membersPresent

/-- Source: Lei 21/1985 [decreto] art. 156 n.º 4 (vigor 2020-01-01). The presidents of the Relações who are not members must
be convened (consultive vote) when the agenda is the graduation for access to the STJ, unless impeded. -/
def mustConvokeRelacaoPresidents (graduationForSTJAccess notMember impeded : Bool) : Bool :=
  graduationForSTJAccess && notMember && !impeded

/-- Source: Lei 21/1985 [decreto] art. 156 n.º 5 (vigor 2020-01-01). On the STJ access competition and designation, the
Procurador-Geral da República and the Bastonário attend with consultive vote and cannot be substituted. -/
def consultiveAttendeesSTJ (discussesSTJAccess : Bool) : List String :=
  if discussesSTJAccess then ["Procurador-Geral da República", "Bastonário da Ordem dos Advogados"] else []

theorem art156_tie_with_president_decided (f a : Nat) (h : f = a) (v : Bool) :
    plenaryResult f a (some v) ≠ .unresolved := by
  subst h; cases v <;> simp [plenaryResult]

theorem art156_majority_wins (f a : Nat) (p : Option Bool) (h : a < f) :
    plenaryResult f a p = .approved := by
  simp [plenaryResult, h]

theorem art156_president_cannot_overturn_majority (f a : Nat) (h : f < a) :
    plenaryResult f a (some true) = .rejected := by
  unfold plenaryResult
  rw [if_neg (by omega), if_pos h]

/-- The CSM has 17 members (art. 137: president + 2 + 7 + 7), so the quorum is a majority but not two thirds. -/
theorem art156_quorum_is_majority_of_17 : plenaryQuorum 12 = true ∧ plenaryQuorum 11 = false ∧ 17 / 2 < 12 := by decide

/-! ## Art. 157 — Funcionamento das secções do conselho permanente -/

/-- Source: Lei 21/1985 [decreto] art. 157 n.º 1 (vigor 2020-01-01). The secção de assuntos gerais is convened by the president
or vice-president with at least 24 hours' notice. -/
def assuntosGeraisConvocationValid (hoursNotice : Nat) : Bool := 24 ≤ hoursNotice

/-- Source: Lei 21/1985 [decreto] art. 157 n.º 2 (vigor 2020-01-01). The secção de assuntos inspetivos e disciplinares and the
secção de acompanhamento e ligação aos tribunais meet ordinarily once a month, and extraordinarily whenever convened by
the president or vice-president; an extraordinary meeting is validly called only by one of them. -/
def extraordinarySectionMeetingValid (convenedByPresident convenedByVicePresident : Bool) : Bool :=
  convenedByPresident || convenedByVicePresident

theorem art157_24h_boundary : assuntosGeraisConvocationValid 24 = true ∧ assuntosGeraisConvocationValid 23 = false := by
  decide

/-! ## Art. 162 — Nomeação dos inspetores judiciais -/

/-- Source: Lei 21/1985 [decreto] art. 162 n.º 2 (vigor 1900-01-01). Candidates to inspector: desembargadores or juízes de
direito with more than 15 years of service (`serviceMonths`) and classification Muito Bom. -/
def eligibleCandidate (cat : Category) (serviceMonths : Nat) (classif : Classif) : Bool :=
  (cat == .desembargador || cat == .juizDeDireito) && 180 < serviceMonths && classif == .muitoBom

/-- Narrow reading of n.º 2: the requirements of service and classification apply only to juízes de direito. -/
def eligibleCandidateNarrow (cat : Category) (serviceMonths : Nat) (classif : Classif) : Bool :=
  cat == .desembargador || (cat == .juizDeDireito && 180 < serviceMonths && classif == .muitoBom)

theorem art162_readings_differ :
    eligibleCandidate .desembargador 120 .bom = false ∧ eligibleCandidateNarrow .desembargador 120 .bom = true := by
  decide

/-- Source: Lei 21/1985 [decreto] art. 162 n.º 3 (vigor 1900-01-01). Inspectors earn the salary of a juiz desembargador
(`salDesembargador`, an input). -/
def inspectorSalary (salDesembargador : Cents) : Cents := salDesembargador

/-- Source: Lei 21/1985 [decreto] art. 162 n.º 4 (vigor 1900-01-01). An inspection of service and merit cannot be done by an
inspector of lower category or lower antiguidade than the inspected judge (`antiguidade`: larger is more senior). -/
def inspectorAllowed (inspCat : Category) (inspAntiguidade : Nat) (inspectedCat : Category)
    (inspectedAntiguidade : Nat) : Bool :=
  decide (inspectedCat.rank ≤ inspCat.rank) && decide (inspectedAntiguidade ≤ inspAntiguidade)

/-- Weak reading of n.º 4: barred only if lower in both category and antiguidade. -/
def inspectorAllowedWeak (inspCat : Category) (inspAntiguidade : Nat) (inspectedCat : Category)
    (inspectedAntiguidade : Nat) : Bool :=
  !(decide (inspCat.rank < inspectedCat.rank) && decide (inspAntiguidade < inspectedAntiguidade))

theorem art162_n4_readings_differ :
    inspectorAllowed .desembargador 5 .desembargador 10 = false ∧
    inspectorAllowedWeak .desembargador 5 .desembargador 10 = true := by decide

theorem art162_n4_strict_implies_weak (c1 c2 : Category) (a1 a2 : Nat)
    (h : inspectorAllowed c1 a1 c2 a2 = true) : inspectorAllowedWeak c1 a1 c2 a2 = true := by
  revert h
  cases c1 <;> cases c2 <;> simp [inspectorAllowed, inspectorAllowedWeak, Category.rank] <;> omega

/-- Source: Lei 21/1985 [decreto] art. 162 n.º 5 (vigor 1900-01-01). For an inspection, inquiry or disciplinary proceeding
against judges of a Relação or of the STJ an extraordinary inspector is designated among the juízes conselheiros of the
STJ; a retired (jubilado) conselheiro is not excluded. -/
def extraordinaryInspectorEligible (cat : Category) (jubilado : Bool) : Bool :=
  cat == .conselheiroSTJ && (jubilado || !jubilado)

/-- Source: Lei 21/1985 [decreto] art. 162 n.º 5 (vigor 1900-01-01). An extraordinary inspector is required when the inspected
judge serves in a Relação or in the STJ. -/
def extraordinaryInspectorRequired (inspectedCat : Category) : Bool := inspectedCat != .juizDeDireito

theorem art162_n5_jubilado_irrelevant (cat : Category) (j : Bool) :
    extraordinaryInspectorEligible cat j = extraordinaryInspectorEligible cat false := by
  simp [extraordinaryInspectorEligible]

/-- Under n.º 5 alone an eligible extraordinary inspector may be less senior than the inspected conselheiro, which n.º 4
would forbid if it applies to him. -/
theorem art162_n5_vs_n4 :
    extraordinaryInspectorEligible .conselheiroSTJ true = true ∧
    inspectorAllowed .conselheiroSTJ 5 .conselheiroSTJ 10 = false := by decide

end Law.Acts.Lei_21_1985.P002
