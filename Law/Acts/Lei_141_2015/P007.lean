import Law.Common

/-!
# Lei n.º 141/2015 (Regime Geral do Processo Tutelar Cível, RGPTC) — batch 007

## Articles formalized
[decreto] art. 7; [anexo] arts. 14, 17, 21, 31, 32, 34, 35, 38, 39, 41, 42, 44-A, 46, 48, 49, 50,
55, 63. Nothing triaged.

## Modelling choices and readings
* Periods are numbers of days (or months / hours where the text says so); `elapsed` is the number of
  days already counted from the trigger the article names. How days are counted (suspension in
  judicial holidays, transfer of the end day) is not stated in these articles and is left to the
  caller; an act is on time when `elapsed ≤ period`.
* Art. 7: "30 dias após a data da sua publicação"; the publication date 2015-09-08 is the one in the DB
  header of the act. Reading: the publication day is excluded, so the 30th day is 2015-10-08.
* "Criança com idade superior a 12 anos" (arts. 17 n.º 1, 35 n.º 3): age in completed years `> 12`.
* Art. 14 n.º 2: the two-day limit for despachos de mero expediente / urgentes is read as a cap that
  also applies against a longer special period ("prazo máximo").
* Art. 14 n.ºs 3–4: "decorridos três meses sobre o termo do prazo" is an input count of whole months.
* Art. 31 n.º 3: the excluded periods (férias judiciais, waiting for evidence for reasons foreign to the
  court) are subtracted from the calendar gap before comparing with 30 days.
* Art. 41 n.º 1: the multa is a ceiling of 20 UC; the UC value is a parameter. Money in cents.
* Discretionary judgments ("motivos de força maior", "manifestamente improcedentes", "infundado",
  "superior interesse", "de todo indispensável") are `Bool` inputs.
* "Salvo disposição expressa" (arts. 17, 32) is an optional override `Option Bool`.

## Findings
* Art. 50 n.ºs 3–4 (`art50_mixed_case_unregulated`): depends on the reading. n.º 3 applies «Se não
  apresentar alegações e não oferecer provas», n.º 4 «No caso de o requerente apresentar alegações e
  oferecer provas».
  - Both "e" are conjunctive: a requerente who files allegations without evidence, or evidence
    without allegations, falls under neither paragraph. Contrast art. 39 n.ºs 6–7 («não haja
    alegações nem sejam indicadas provas» / «alegações ou apresentadas provas»), which are
    complementary (`art39_branches_complete`). Only this omission is claimed, not that the case has
    no rule of decision: these proceedings are of jurisdição voluntária (art. 12), the rules of
    civil procedure are subsidiary (art. 33 n.º 1), and the court adopts «a solução que julgue mais
    conveniente e oportuna» (CPC, Lei 41/2013, art. 987).
  - The "e" of n.º 4 means "ou", as in art. 39 n.º 7: n.º 3 is the case of no answer at all and
    n.º 4 covers every other. No defect. No theorem encodes this reading.

## Notes (not findings)
* Art. 21 n.º 1 e) asks for the report "nos termos previstos no n.º 4", but the report rules are in
  n.ºs 5–6 (n.º 4 is the duty of entities to collaborate with the teams). The report conditions of
  n.º 5 are encoded anyway; the slip changes nothing.
* Art. 41 n.º 1 says the court may "requerer, ao tribunal que no momento for territorialmente competente"
  — an odd formulation (a court petitioning a court) with no effect on the encoded rule.
* Art. 44-A n.º 3 extends the art. 38 provisional regime to the case where a parent is absent, which art.
  38 alone does not cover (`art44A_extends_art38`); this is deliberate ("ou qualquer deles faltar").
* Art. 39 n.º 1 has no fallback to the two-month limit of art. 38 b) (unlike n.º 3 for mediation); since
  art. 38 b) already caps the intervention, nothing is lost.
* Art. 41 n.º 6 sanctions non-delivery with a multa, art. 49 n.º 6 with desobediência; different
  procedures, no conflict.

## Left out
Art. 17 n.º 2 (MP's functions), art. 21 n.ºs 3–4, 6 (duties to collaborate, scope of the despacho),
art. 34 n.ºs 2, 4, art. 35 n.º 2, art. 41 n.ºs 2, 4, art. 42 n.ºs 2, 6, art. 46 n.ºs 2–3, art. 49 n.ºs 1–2,
4, art. 50 n.º 5: organisational or procedural with no decidable condition.
-/

namespace Law.Acts.Lei_141_2015.P007

open Law

/-- Generic deadline check: an act after `elapsed` counted days meets a period of `period` days. -/
def onTime (period elapsed : Nat) : Bool := decide (elapsed ≤ period)

/-! ## Art. 7 — entry into force -/

/-- Publication date of Lei 141/2015 (DB header: Diário da República n.º 175/2015, 2015-09-08). -/
def publication : Date := ⟨2015, 9, 8⟩

/-- Source: Lei 141/2015 [decreto] art. 7 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 10, 8⟩ := by decide +kernel

/-! ## Art. 14 — periods and their excess -/

inductive ActKind
  | ordinary
  | meroExpediente   -- despacho or promoção de mero expediente
  | urgente
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 14 n.º 1 n.º 2 (vigor 1900-01-01). Period for a procedural act:
10 days unless a special provision; despachos de mero expediente or urgent: at most 2 days. -/
def actPeriod (k : ActKind) (special : Option Nat) : Nat :=
  match k with
  | .ordinary => special.getD 10
  | _ => min (special.getD 2) 2

/-- Source: Lei 141/2015 [anexo] art. 14 n.º 3 (vigor 1900-01-01). The judge must record the concrete
reason when 3 months have passed since the end of the period for his act and it is still not done. -/
def judgeMustRecordReason (monthsSinceEnd : Nat) (practiced : Bool) : Bool :=
  decide (3 ≤ monthsSinceEnd) && !practiced

/-- Source: Lei 141/2015 [anexo] art. 14 n.º 4 (vigor 1900-01-01). The case goes in the monthly report to
the court president when 3 months have passed since the end of the period, even if the act was since done. -/
def inMonthlyReport (monthsSinceEnd : Nat) (_practiced : Bool) : Bool :=
  decide (3 ≤ monthsSinceEnd)

/-- Source: Lei 141/2015 [anexo] art. 14 n.º 4 (vigor 1900-01-01). The president sends the file to the
disciplinary authority within 10 days of receiving the report. -/
def presidentForwardPeriod : Nat := 10

/-- Expedient or urgent despachos never get more than 2 days, whatever the special provision. -/
theorem expedient_le_two (k : ActKind) (h : k ≠ .ordinary) (s : Option Nat) : actPeriod k s ≤ 2 := by
  cases k <;> simp [actPeriod] at * <;> omega

/-- Every case where the judge must record a reason is reported; the report also covers late acts done. -/
theorem record_implies_report (m : Nat) (p : Bool) :
    judgeMustRecordReason m p = true → inMonthlyReport m p = true := by
  simp [judgeMustRecordReason, inMonthlyReport]; intro h _; exact h

theorem report_strictly_wider : inMonthlyReport 3 true = true ∧ judgeMustRecordReason 3 true = false := by
  decide

/-! ## Art. 17 — procedural initiative -/

inductive Initiator
  | ministerioPublico
  | child (ageYears : Nat)
  | ascendant
  | sibling
  | legalRepresentative
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 17 n.º 1 (vigor 1900-01-01). Who may start the process, save an
express provision (`express`), without prejudice to arts. 52 and 58 (not encoded). -/
def mayInitiate (express : Option Bool) (who : Initiator) : Bool :=
  match express with
  | some b => b
  | none =>
    match who with
    | .ministerioPublico | .ascendant | .sibling | .legalRepresentative => true
    | .child a => decide (12 < a)
    | .other => false

/-- Source: Lei 141/2015 [anexo] art. 17 n.º 3 (vigor 1900-01-01). The MP is present at every act presided
by the judge. -/
def mpPresenceRequired (presidedByJudge : Bool) : Bool := presidedByJudge

theorem child_initiative_cliff : mayInitiate none (.child 12) = false ∧ mayInitiate none (.child 13) = true := by
  decide

/-! ## Art. 21 — instruction -/

/-- Source: Lei 141/2015 [anexo] art. 21 n.º 1 d) (vigor 1900-01-01). Information requested from the teams
or external entities: within 30 days. -/
def infoPeriod : Nat := 30

/-- Source: Lei 141/2015 [anexo] art. 21 n.º 1 e) (vigor 1900-01-01). Report by the advisory team: within 60 days. -/
def reportPeriod : Nat := 60

/-- Source: Lei 141/2015 [anexo] art. 21 n.º 2 (vigor 1900-01-01). The technician called to testify must be
notified at least 10 days in advance. -/
def technicianNoticeOk (noticeDays : Nat) : Bool := decide (10 ≤ noticeDays)

/-- Source: Lei 141/2015 [anexo] art. 21 n.º 5 (vigor 1900-01-01). A report only in processes and cases
expressly provided, when wholly indispensable after the simplified forms of instruction are exhausted. -/
def reportAllowed (expresslyProvided indispensable simplifiedExhausted : Bool) : Bool :=
  expresslyProvided && indispensable && simplifiedExhausted

/-! ## Art. 31 — continuity of the hearing -/

/-- Source: Lei 141/2015 [anexo] art. 31 n.º 1 (vigor 1900-01-01). The hearing may be interrupted only for
force majeure, absolute necessity, or the cases of art. 30 n.º 2. -/
def interruptionAllowed (forceMajeure absoluteNecessity art30n2 : Bool) : Bool :=
  forceMajeure || absoluteNecessity || art30n2

inductive DelayCause
  | courtImpediment
  | counselOtherJudicialService
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 31 n.º 3 (vigor 1900-01-01). Days counted towards the 30-day limit:
the calendar gap minus judicial holidays and time waiting for evidence for reasons foreign to the court. -/
def countedGap (gap feriasDays waitingDays : Nat) : Nat := gap - feriasDays - waitingDays

/-- Source: Lei 141/2015 [anexo] art. 31 n.º 2 (vigor 1900-01-01). If the continuation is not within 30 days
because of a court impediment or counsel's other judicial service, the reason must be recorded in the minutes. -/
def mustRecordContinuationDelay (gap feriasDays waitingDays : Nat) (c : DelayCause) : Bool :=
  decide (30 < countedGap gap feriasDays waitingDays) && c != .other

/-- Source: Lei 141/2015 [anexo] art. 31 n.º 4 (vigor 1900-01-01). A heard person may leave only with the
judge's authorisation, refused when any party opposes. -/
def mayLeave (judgeAuthorises anyPartyOpposes : Bool) : Bool := judgeAuthorises && !anyPartyOpposes

theorem holidays_can_hide_delay :
    mustRecordContinuationDelay 45 15 0 .courtImpediment = false ∧
    mustRecordContinuationDelay 45 0 0 .courtImpediment = true := by decide

/-! ## Art. 32 — appeals -/

inductive DecisionKind
  | onMeasure (definitive : Bool)   -- application, alteration or cessation of a measure, final or provisional
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Appealable: decisions on the application,
alteration or cessation of tutelary civil measures, definitive or provisional, save an express provision. -/
def appealable (express : Option Bool) (d : DecisionKind) : Bool :=
  match express with
  | some b => b
  | none => match d with
    | .onMeasure _ => true
    | .other => false

inductive Appellant
  | ministerioPublico | party | parent | legalRepresentative | deFactoGuardian | other
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Who may appeal (art. 63 reserved). -/
def mayAppeal : Appellant → Bool
  | .other => false
  | _ => true

/-- Source: Lei 141/2015 [anexo] art. 32 n.º 3 (vigor 1900-01-01). Period for allegations and reply: 15 days. -/
def appealAllegationPeriod : Nat := 15

inductive AppealEffect | devolutive | suspensive
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 32 n.º 4 (vigor 1900-01-01). Merely devolutive effect, unless the court
fixes another. -/
def appealEffect (fixedByCourt : Option AppealEffect) : AppealEffect := fixedByCourt.getD .devolutive

/-! ## Art. 34 — homologation of the agreement -/

/-- Source: Lei 141/2015 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Homologation is requested by either parent
within 10 days after the judgment in the divorce/separation/annulment case becomes final. -/
def homologationRequestOnTime (daysAfterFinal : Nat) : Bool := onTime 10 daysAfterFinal

/-- Source: Lei 141/2015 [anexo] art. 34 n.º 3 (vigor 1900-01-01). If homologation was not requested or was
refused, the MP is notified and must request the regulation within 10 days. -/
def mpMustRequestRegulation (requested homologated : Bool) : Bool := !requested || !homologated

/-- Source: Lei 141/2015 [anexo] art. 34 n.º 3 (vigor 1900-01-01). The MP's period: 10 days. -/
def mpRegulationPeriod : Nat := 10

/-- The MP intervenes exactly when no homologated agreement exists. -/
theorem mp_iff_no_homologation (r h : Bool) (hh : h = true → r = true) :
    mpMustRequestRegulation r h = !(r && h) := by
  cases r <;> cases h <;> simp_all [mpMustRequestRegulation]

/-! ## Art. 35 — conference -/

/-- Source: Lei 141/2015 [anexo] art. 35 n.º 1 (vigor 1900-01-01). Conference within 15 days. -/
def conferencePeriod : Nat := 15

/-- Source: Lei 141/2015 [anexo] art. 35 n.º 3 (vigor 1900-01-01). The child is heard if older than 12, or
younger but able to understand, unless the defence of its best interest advises against. -/
def childHeard (ageYears : Nat) (understands interestAgainst : Bool) : Bool :=
  (decide (12 < ageYears) || understands) && !interestAgainst

inductive Representative | mandatario | ascendant | sibling | other
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 35 n.º 4 (vigor 1900-01-01). Parents must appear in person; they may be
represented (by counsel, ascendants or siblings with special powers) only if unable to appear or resident outside
the municipality of the court. -/
def representationAllowed (unable residesOutside specialPowers : Bool) (r : Representative) : Bool :=
  (unable || residesOutside) && specialPowers && r != .other

/-- A child who may start the process (art. 17) is also heard at the conference, save its best interest. -/
theorem initiator_child_heard (a : Nat) (u : Bool) (h : mayInitiate none (.child a) = true) :
    childHeard a u false = true := by
  simp [mayInitiate, childHeard] at *; omega

/-! ## Art. 38 — no agreement at the conference -/

inductive Referral | mediation | specialisedHearing
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 38 (vigor 1900-01-01). Provisional decision and referral when both parents
are present or represented but no homologated agreement is reached. -/
def art38Applies (bothPresentOrRepresented homologatedAgreement : Bool) : Bool :=
  bothPresentOrRepresented && !homologatedAgreement

/-- Source: Lei 141/2015 [anexo] art. 38 a) b) (vigor 1900-01-01). Maximum duration in months: mediation 3,
specialised technical hearing 2. -/
def referralMaxMonths : Referral → Nat
  | .mediation => 3
  | .specialisedHearing => 2

/-! ## Art. 39 — after the specialised hearing and mediation -/

/-- Source: Lei 141/2015 [anexo] art. 39 n.º 1 n.º 3 (vigor 1900-01-01). Continuation of the conference within
5 days after the end of the specialised hearing, the end of mediation or the art. 38 a) period. -/
def continuationPeriod : Nat := 5

/-- Source: Lei 141/2015 [anexo] art. 39 n.º 4 (vigor 1900-01-01). Allegations within 15 days. -/
def allegationPeriod : Nat := 15

/-- Source: Lei 141/2015 [anexo] art. 39 n.º 4 n.º 9 (vigor 1900-01-01). Up to 10 witnesses, more only by
unappealable decision of the judge. -/
def witnessesAdmissible (n : Nat) (judgeAdmitsMore : Bool) : Bool := decide (n ≤ 10) || judgeAdmitsMore

/-- Instruction steps of art. 21 n.º 1 a)–e). -/
inductive Step21 | a | b | c | d | e
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 39 n.º 5 (vigor 1900-01-01). Steps the judge may order after allegations:
art. 21 n.º 1 a), c), d), e) (not b), the referral already exhausted). -/
def step39Allowed : Step21 → Bool
  | .b => false
  | _ => true

inductive Next39 | sentence | hearingWithin30
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 39 n.º 6 n.º 7 (vigor 1900-01-01). No allegations and no evidence:
sentence after hearing the MP; allegations or evidence: trial hearing within at most 30 days. -/
def next39 (allegations evidence : Bool) : Next39 :=
  if allegations || evidence then .hearingWithin30 else .sentence

/-- Art. 39 n.º 6 ("não haja alegações nem ... provas") and n.º 7 ("alegações ou ... provas") cover every case
exactly once. -/
theorem art39_branches_complete (al ev : Bool) :
    (next39 al ev = .sentence ↔ (al = false ∧ ev = false)) ∧
    (next39 al ev = .hearingWithin30 ↔ (al = true ∨ ev = true)) := by
  cases al <;> cases ev <;> decide

/-! ## Art. 41 — non-compliance -/

/-- Source: Lei 141/2015 [anexo] art. 41 n.º 1 (vigor 1900-01-01). The defaulting party may be fined up to
twenty UC (`uc` in cents). -/
def finePermitted (uc fine : Cents) : Prop := 0 ≤ fine ∧ fine ≤ 20 * uc

/-- Source: Lei 141/2015 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Who may set the incident in motion. -/
inductive Prompt41 | courtOfficio | ministerioPublico | otherParent
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 41 n.º 3 (vigor 1900-01-01). When notified instead of convened, the
respondent has 5 days to answer. -/
def respondentPeriod41 : Nat := 5

/-- Source: Lei 141/2015 [anexo] art. 41 n.º 5 (vigor 1900-01-01). Delivery of the child may be ordered, for
non-compliance with the visiting regime, when the respondent neither appears nor answers or the answer is
manifestly unfounded. -/
def deliveryMayBeOrdered (visitingRegime appeared answered manifestlyUnfounded : Bool) : Bool :=
  visitingRegime && ((!appeared && !answered) || (answered && manifestlyUnfounded))

/-- Source: Lei 141/2015 [anexo] art. 41 n.º 8 (vigor 1900-01-01). An unpaid fine is executed after 10 days. -/
def fineEnforced (daysSinceConviction : Nat) (paid : Bool) : Bool :=
  !paid && decide (10 < daysSinceConviction)

/-! ## Art. 42 — change of regime -/

inductive Requester42 | parent | thirdPersonCustodian | ministerioPublico | other
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 42 n.º 1 (vigor 1900-01-01). New regulation may be requested by either
parent, the third custodian or the MP, when both fail to comply or supervening circumstances require it. -/
def newRegulationAdmissible (r : Requester42) (bothNonCompliant supervening : Bool) : Bool :=
  r != .other && (bothNonCompliant || supervening)

/-- Source: Lei 141/2015 [anexo] art. 42 n.º 3 (vigor 1900-01-01). The respondent answers within 10 days. -/
def respondentPeriod42 : Nat := 10

inductive Outcome42 | archivedCostsToRequester | proceedArts35to40
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 42 n.º 4 n.º 5 (vigor 1900-01-01). Unfounded or unnecessary: archived,
costs on the requester; otherwise the case proceeds under arts. 35 to 40. -/
def outcome42 (unfounded unnecessary : Bool) : Outcome42 :=
  if unfounded || unnecessary then .archivedCostsToRequester else .proceedArts35to40

/-! ## Art. 44-A — urgent regulation -/

/-- Source: Lei 141/2015 [anexo] art. 44-A n.º 1 (vigor 2017-06-23). Triggers for the urgent regulation
request by the MP. -/
def urgentTrigger (coercionOrNoContactPenalty graveRiskDomesticViolence : Bool) : Bool :=
  coercionOrNoContactPenalty || graveRiskDomesticViolence

/-- Source: Lei 141/2015 [anexo] art. 44-A n.º 1 (vigor 2017-06-23). The MP requests within at most 48 hours
of becoming aware. -/
def mpUrgentRequestOnTime (hoursSinceAware : Nat) : Bool := decide (hoursSinceAware ≤ 48)

/-- Source: Lei 141/2015 [anexo] art. 44-A n.º 2 (vigor 2017-06-23). Conference within 5 days. -/
def urgentConferencePeriod : Nat := 5

/-- Source: Lei 141/2015 [anexo] art. 44-A n.º 3 (vigor 2017-06-23). Provisional regime under art. 38 when
the parents do not agree or either is absent. -/
def urgentProvisionalRegime (agreement anyAbsent : Bool) : Bool := !agreement || anyAbsent

/-- Art. 44-A n.º 3 reaches the case of an absent parent, which art. 38 alone does not. -/
theorem art44A_extends_art38 :
    urgentProvisionalRegime false true = true ∧ art38Applies false false = false := by decide

/-! ## Art. 46 — conference (alimentos) -/

/-- Source: Lei 141/2015 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Conference within 15 days. -/
def alimentosConferencePeriod : Nat := 15

/-! ## Art. 48 — enforcing maintenance -/

inductive IncomeSource
  | publicEmployee | employee | rentsPensionsEtc | none
  deriving DecidableEq, Repr

inductive Deduction
  | fromSalaryByRequisitionToPublicEmployer
  | fromWagesEmployerAsDepositary
  | fromPaymentsPayerAsDepositary
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 48 n.º 1 (vigor 1900-01-01). If sums due are unpaid 10 days after
falling due, they are deducted at source according to the debtor's income type. -/
def deduction (daysAfterDue : Nat) (paid : Bool) (s : IncomeSource) : Option Deduction :=
  if paid || daysAfterDue ≤ 10 then none else
  match s with
  | .publicEmployee => some .fromSalaryByRequisitionToPublicEmployer
  | .employee => some .fromWagesEmployerAsDepositary
  | .rentsPensionsEtc => some .fromPaymentsPayerAsDepositary
  | .none => none

/-! ## Art. 49 — delivery of the child -/

/-- Source: Lei 141/2015 [anexo] art. 49 n.º 3 (vigor 1900-01-01). Contestation within 10 days. -/
def contestPeriod49 : Nat := 10

/-- Source: Lei 141/2015 [anexo] art. 49 n.º 5 (vigor 1900-01-01). Immediate delivery order when there is no
contestation or it is manifestly unfounded. -/
def immediateDelivery (contested manifestlyUnfounded : Bool) : Bool := !contested || manifestlyUnfounded

/-! ## Art. 50 — diligences before delivery -/

/-- Source: Lei 141/2015 [anexo] art. 50 n.º 2 (vigor 1900-01-01). A requerente found unsuitable has 10 days to
answer and offer evidence. -/
def unsuitabilityAnswerPeriod : Nat := 10

inductive Outcome50 | entrustedOrInstitution | decideAfterEvidence
  deriving DecidableEq, Repr

/-- Source: Lei 141/2015 [anexo] art. 50 n.º 3 n.º 4 (vigor 1900-01-01). No allegations and no evidence: the
child is entrusted to a suitable person/family or an institution; allegations and evidence: decision after the
evidence. Literal reading: any other combination is not regulated (`none`). -/
def outcome50 (allegations evidence : Bool) : Option Outcome50 :=
  if !allegations && !evidence then some .entrustedOrInstitution
  else if allegations && evidence then some .decideAfterEvidence
  else none

/-- Finding that depends on the reading: if both "e" are conjunctive, allegations without evidence,
or evidence without allegations, fall under neither n.º 3 nor n.º 4. If the "e" of n.º 4 means "ou",
as in art. 39 n.º 7, there is no defect. -/
theorem art50_mixed_case_unregulated :
    outcome50 true false = none ∧ outcome50 false true = none := by decide

/-! ## Art. 55 and 63 -/

/-- Source: Lei 141/2015 [anexo] art. 55 n.º 2 (vigor 1900-01-01). Trial hearing within at most 10 days after
the diligences. -/
def trialPeriod55 : Nat := 10

/-- Source: Lei 141/2015 [anexo] art. 63 (vigor 1900-01-01). Hierarchical review of the decision of
non-viability, requested within 10 days from the immediate superior. -/
def reviewOnTime (daysSinceDecision : Nat) : Bool := onTime 10 daysSinceDecision

end Law.Acts.Lei_141_2015.P007
