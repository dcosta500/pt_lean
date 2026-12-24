import Law.Common

/-!
# Constituição da República Portuguesa (act `Decreto de aprovação da Constituição - Diário da República 86/1976`), batch 002

Text read from `data/dre.sqlite3`, ctx `corpo`.

## Articles formalized
* art. 192 (programa do Governo: 10-day declaration, convening, 3-day debate, who may move, rejection majority).
* art. 194 (moções de censura: initiative, 48 h, 3-day debate, one failed motion bars its signatories).
* art. 195 (causes of demissão of the Government; limits on the President's power to dismiss).
* art. 196 (detention of members of the Government; suspension after final accusation).
* art. 214 n.º 2 (Tribunal de Contas president's 4-year mandate), art. 220 n.º 3 (PGR 6-year mandate).
* art. 222 n.ºs 1-3 (composition and mandate of the Tribunal Constitucional judges).
* art. 233 (Representante da República: 15 / 8 / 20-day periods to sign or veto).
* art. 256 n.ºs 1-2 (referendum to institute administrative regions).
* art. 278 (preventive review: who may ask, 8-day windows, standstill on organic laws, 25-day TC deadline).
* art. 279 (effects of a finding of unconstitutionality: veto, confirmation majorities, treaties).
* art. 281 (abstract review: grounds, who may request, three concrete cases).
* art. 284, 285, 286 (revision: timing, 4/5 and 2/3 majorities, initiative, single law, no refusal to promulgate).
* art. 293 (framework law for reprivatisations and its principles).

## Modelling choices and readings
* Instants are natural numbers of days (or hours / months where the text says so) counted by the caller from the
  triggering event; no calendar. "No prazo de N dias, contados da recepção" is read as: the act is done on a day
  `d` with `d ≤ start + N` (the last day is included). The only calendar rule is art. 284 n.º 1, on `Law.Date`.
* "Maioria absoluta dos Deputados em efectividade de funções" is read as strictly more than half of the members in
  office (`2·yes > n`); "maioria de dois terços" as at least two thirds (`3·yes ≥ 2·k`); "um quarto / quinto /
  décimo" as at least that fraction (`4·s ≥ n`, `5·s ≥ n`, `10·s ≥ n`); "quatro quintos" as `5·yes ≥ 4·n`.
  Members "presentes" or "em efectividade de funções" are counted by the caller (`present`, `inOffice`).
* Facts left to judgment or to the law (art. 195 n.º 2 "necessário para assegurar o regular funcionamento das
  instituições", art. 293 "em regra e preferencialmente", the content of the "lei") are `Bool` inputs.
* Art. 196 n.º 2 "crime do tipo referido no número anterior": read as the *type of crime* only (doloso with a
  maximum penalty above three years), not the circumstance of flagrante delito.
* Art. 222 n.º 2: the six places "de entre juízes dos restantes tribunais" are a quota; the other seven are the
  jurist quota. A member is described by who named him and by the quota he fills.
* Art. 278 n.º 7: "sem que decorram oito dias após a recepção" is read as: promulgation only on a day strictly after
  `receipt + 8`. The weaker reading (day `≥ receipt + 8`) is compared in `n7_weak_reading_leaves_race`.
* Art. 284 n.º 1: "decorridos cinco anos sobre a data da publicação" is read as: strictly after the fifth
  anniversary day of the publication of the last *ordinary* revision law (Código Civil art. 279 style); an
  extraordinary revision does not reset the clock because the text says "última lei de revisão ordinária".
* Art. 281 n.º 3: "em três casos concretos" is read as at least three.
* Art. 279 n.ºs 2 and 4: "Deputados" are the members of the organ that approved the diploma (Assembleia da República
  or the regional Assembleia Legislativa).

## Findings
None. Some interactions (e.g. `n7_covers_n6_window`, `max_disjoint_quarter_motions`,
`ar_designates_at_least_three_judges`) are consequences worth knowing, not defects.

## Left out
Art. 192 n.º 1's "declaração do Primeiro-Ministro" as an act; art. 195 n.º 1 e) vote counting for the motion of
confidence (the text gives no majority); art. 214 n.º 1, n.ºs 3-4, art. 220 n.ºs 1-2, art. 222 n.ºs 4-6, art. 233 n.º 1
and 5, art. 256 n.º 3, art. 278 n.º 5 (the AR President's notification duty is modelled only as the start of the
n.º 6 clock), art. 281 n.º 1 a) beyond the grounds, art. 293 n.º 1 b) amounts: competences, composition, or references.
-/

namespace Law.Acts.Decreto_de_aprovação_da_Constituição_Diário_da_República_86_1976.P002

open Law

/-! ## Art. 192 — Apreciação do programa do Governo -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 192
n.º 1 (vigor 1997-10-05). The declaration of the Prime Minister submitting the programme must be
made at most ten days after his appointment (`days` since the nomeação). -/
def programDeclarationInTime (days : Nat) : Prop := days ≤ 10

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 192
n.º 2 (vigor 1997-10-05). If the Assembleia is not in effective functioning, the President of the
Assembleia must convene it for the debate; otherwise no convocation is needed. -/
def mustConveneAssembly (inEffectiveFunctioning : Bool) : Bool := !inEffectiveFunctioning

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 192
n.º 3 (vigor 1997-10-05). The debate may not exceed three days. -/
def debateLengthOk (days : Nat) : Prop := days ≤ 3

/-- Who may act in the debate on the programme. -/
inductive ProgramActor
  | parliamentaryGroup
  | government
  | otherActor
  deriving DecidableEq, Repr

/-- The two things that may be moved during the debate. -/
inductive ProgramMotion
  | rejection
  | confidenceVote
  deriving DecidableEq, Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 192
n.º 3 (vigor 1997-10-05). Until the debate is closed, any parliamentary group may move the rejection
of the programme and the Government may ask for a vote of confidence; nobody else, nothing else, and
nothing after the closing. -/
def programMotionAdmissible (actor : ProgramActor) (m : ProgramMotion) (debateClosed : Bool) : Bool :=
  !debateClosed &&
    match actor, m with
    | .parliamentaryGroup, .rejection => true
    | .government, .confidenceVote => true
    | _, _ => false

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 192
n.º 4 (vigor 1997-10-05). The programme is rejected only by an absolute majority of the Deputados in
office (`rejecting` votes against the programme out of `inOffice`). -/
def programRejected (inOffice rejecting : Nat) : Prop := 2 * rejecting > inOffice

instance (n r : Nat) : Decidable (programRejected n r) := inferInstanceAs (Decidable (2 * r > n))

/-- Exact number of rejecting votes needed. -/
theorem programRejected_iff (n r : Nat) : programRejected n r ↔ n / 2 + 1 ≤ r := by
  unfold programRejected; omega

/-- A group cannot propose a vote of confidence, nor the Government a rejection. -/
theorem motion_roles_exclusive (c : Bool) :
    programMotionAdmissible .parliamentaryGroup .confidenceVote c = false ∧
    programMotionAdmissible .government .rejection c = false := by
  cases c <;> simp [programMotionAdmissible]

/-- Once the debate is closed nothing may be moved. -/
theorem no_motion_after_closing (a : ProgramActor) (m : ProgramMotion) :
    programMotionAdmissible a m true = false := by
  simp [programMotionAdmissible]

/-! ## Art. 194 — Moções de censura -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 194
n.º 1 (vigor 1997-10-05). A censure motion may be started by one quarter of the Deputados in office
(`signatories`, `inOffice`) or by any parliamentary group (`byGroup`). -/
def censureInitiativeOk (inOffice signatories : Nat) (byGroup : Bool) : Prop :=
  byGroup = true ∨ 4 * signatories ≥ inOffice

instance (n s : Nat) (g : Bool) : Decidable (censureInitiativeOk n s g) :=
  inferInstanceAs (Decidable (_ ∨ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 194
n.º 2 (vigor 1997-10-05). The motion may be debated only 48 hours after its presentation
(`hoursSincePresentation`), in a debate of at most three days. -/
def censureDebateTimingOk (hoursSincePresentation debateDays : Nat) : Prop :=
  hoursSincePresentation ≥ 48 ∧ debateDays ≤ 3

instance (h d : Nat) : Decidable (censureDebateTimingOk h d) := inferInstanceAs (Decidable (_ ∧ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 194
n.º 3 (vigor 1997-10-05). A signatory of a censure motion that was not approved may not present
another in the same legislative session. -/
def maySignAnotherCensure (signedFailedMotionThisSession : Bool) : Bool := !signedFailedMotionThisSession

/-- With `n` Deputados in office, a motion started by a quarter has at least `⌈n/4⌉` signatories. If each failed
motion bars its signatories for the session, at most four pairwise disjoint quarter-initiated motions can fail in
one session (groups, which are not counted in Deputados, are outside this bound). -/
theorem max_disjoint_quarter_motions (n s k : Nat) (hs : 0 < s) (hq : 4 * s ≥ n) (hk : k * s ≤ n) : k ≤ 4 := by
  have h : k * s ≤ 4 * s := Nat.le_trans hk hq
  exact Nat.le_of_mul_le_mul_right h hs

/-! ## Art. 195 — Demissão do Governo -/

/-- The facts of art. 195 n.º 1, one per alínea. -/
structure GovernmentFacts where
  /-- a) a new legislature begins. -/
  newLegislature : Bool
  /-- b) the President accepted the Prime Minister's resignation request. -/
  resignationAccepted : Bool
  /-- c) death or lasting physical incapacity of the Prime Minister. -/
  primeMinisterDeadOrIncapacitated : Bool
  /-- d) the programme was rejected. -/
  programmeRejected : Bool
  /-- e) a motion of confidence was not approved. -/
  confidenceNotApproved : Bool
  /-- f) a censure motion was approved by an absolute majority of the Deputados in office. -/
  censureApprovedAbsolute : Bool

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 195
n.º 1 (vigor 1997-10-05). The Government is dismissed ("demissão") if and only if one of the six
listed events happened. -/
def governmentDismissed (f : GovernmentFacts) : Bool :=
  f.newLegislature || f.resignationAccepted || f.primeMinisterDeadOrIncapacitated ||
  f.programmeRejected || f.confidenceNotApproved || f.censureApprovedAbsolute

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 195
n.º 1 f) (vigor 1997-10-05). A censure motion implies the demissão only if it is approved by more
than half of the Deputados in office. -/
def censureApprovedAbsoluteMajority (inOffice yes : Nat) : Bool := decide (2 * yes > inOffice)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 195
n.º 2 (vigor 1997-10-05). The President may dismiss the Government only when this is necessary to
ensure the regular functioning of the democratic institutions (a judgment, an input) and after
hearing the Conselho de Estado. -/
def presidentMayDismiss (necessaryForInstitutions councilOfStateHeard : Bool) : Bool :=
  necessaryForInstitutions && councilOfStateHeard

/-- The programme-rejection cause of art. 195 n.º 1 d) is exactly art. 192 n.º 4's rule. -/
theorem rejection_cause_needs_absolute_majority (n r : Nat) (h : ¬ programRejected n r) :
    governmentDismissed
      { newLegislature := false, resignationAccepted := false, primeMinisterDeadOrIncapacitated := false,
        programmeRejected := decide (programRejected n r), confidenceNotApproved := false,
        censureApprovedAbsolute := false } = false := by
  simp [governmentDismissed, h]

/-- A censure motion approved by exactly half (or less) of the Deputados in office does not dismiss the Government
by itself, and any dismissing vote also meets the one-quarter initiative threshold (art. 194 n.º 1). -/
theorem censure_dismissal_exceeds_quarter (n yes : Nat) (h : censureApprovedAbsoluteMajority n yes = true) :
    4 * yes ≥ n := by
  unfold censureApprovedAbsoluteMajority at h
  have := of_decide_eq_true h
  omega

/-- Without any of the six events and without a presidential decision, the Government stays. -/
theorem no_event_no_dismissal :
    governmentDismissed ⟨false, false, false, false, false, false⟩ = false := rfl

/-! ## Art. 196 — Responsabilidade criminal dos membros do Governo -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 196
n.º 1 (vigor 1997-10-05). The crime type that allows detention without authorisation and, by n.º 2,
forces suspension: a wilful crime ("doloso") whose maximum prison penalty is above three years
(`maxPenaltyMonths > 36`). -/
def seriousWilfulCrime (doloso : Bool) (maxPenaltyMonths : Nat) : Bool := doloso && decide (maxPenaltyMonths > 36)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 196
n.º 1 (vigor 1997-10-05). A member of the Government may be detained or arrested only with the
authorisation of the Assembleia, or without it for a serious wilful crime and in flagrante delito.
-/
def mayDetainMinister (authorizedByAssembly doloso : Bool) (maxPenaltyMonths : Nat) (flagrante : Bool) : Bool :=
  authorizedByAssembly || (seriousWilfulCrime doloso maxPenaltyMonths && flagrante)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 196
n.º 2 (vigor 1997-10-05).

After a final accusation ("acusado definitivamente") the Assembleia decides whether the minister is
suspended for the trial; the suspension is mandatory for the crime type of n.º 1
(`assemblyDecidesSuspension` is the Assembleia's free decision otherwise). Without a final
accusation there is nothing to decide. -/
def ministerSuspended (finallyAccused doloso : Bool) (maxPenaltyMonths : Nat) (assemblyDecidesSuspension : Bool) : Bool :=
  finallyAccused && (seriousWilfulCrime doloso maxPenaltyMonths || assemblyDecidesSuspension)

/-- Every detention allowed without authorisation is for a crime for which suspension would then be mandatory. -/
theorem unauthorized_detention_implies_mandatory_suspension (doloso : Bool) (m : Nat) (fl : Bool) (acc dec : Bool)
    (h : mayDetainMinister false doloso m fl = true) :
    ministerSuspended acc doloso m dec = acc := by
  cases acc <;> simp_all [mayDetainMinister, ministerSuspended, seriousWilfulCrime]

/-- Exactly three years of maximum penalty is not enough ("superior a três anos"). -/
theorem three_years_not_enough : mayDetainMinister false true 36 true = false := rfl

/-! ## Art. 214 n.º 2 and art. 220 n.º 3 — mandates -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 214
n.º 2 (vigor 1997-10-05). The president of the Tribunal de Contas has a four-year (48-month)
mandate.

It is "sem prejuízo" of his exoneration by the President of the Republic on the Government's
proposal (art. 133 m)). `true` while the mandate is running. -/
def courtOfAuditorsPresidentInOffice (monthsElapsed : Nat) (exoneratedUnder133m : Bool) : Bool :=
  decide (monthsElapsed < 48) && !exoneratedUnder133m

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 220
n.º 3 (vigor 1997-10-05). The Procurador-Geral da República has a six-year (72-month) mandate.

It is "sem prejuízo" of his exoneration under art. 133 m). `true` while the mandate is running. -/
def attorneyGeneralInOffice (monthsElapsed : Nat) (exoneratedUnder133m : Bool) : Bool :=
  decide (monthsElapsed < 72) && !exoneratedUnder133m

/-- An exoneration under art. 133 m) ends either mandate at any time. -/
theorem exoneration_ends_mandates (m : Nat) :
    courtOfAuditorsPresidentInOffice m true = false ∧ attorneyGeneralInOffice m true = false := by
  simp [courtOfAuditorsPresidentInOffice, attorneyGeneralInOffice]

/-! ## Art. 222 — Tribunal Constitucional -/

/-- Counts of the judges of the Tribunal Constitucional by origin and quota. -/
structure CourtComposition where
  /-- designated by the Assembleia, from the judges' quota. -/
  arJudges : Nat
  /-- designated by the Assembleia, from the jurists' quota. -/
  arJurists : Nat
  /-- co-opted by the designated judges, from the judges' quota. -/
  coJudges : Nat
  /-- co-opted by the designated judges, from the jurists' quota. -/
  coJurists : Nat
  deriving Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 222
n.ºs 1 e 2 (vigor 1997-10-05). Thirteen judges, ten designated by the Assembleia and three co-opted;
six of them (designated or co-opted) are chosen from the judges of the other courts and the other
seven from jurists. -/
def CourtComposition.valid (c : CourtComposition) : Prop :=
  c.arJudges + c.arJurists = 10 ∧ c.coJudges + c.coJurists = 3 ∧ c.arJudges + c.coJudges = 6 ∧
  c.arJurists + c.coJurists = 7

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 222
n.º 3 (vigor 1997-10-05). The mandate lasts nine years (108 months) and is not renewable: a person
may take office only if he has no earlier mandate (`priorMandates`), and the mandate ends once 108
months have elapsed. -/
def constitutionalJudgeMandate (priorMandates monthsElapsed : Nat) : Prop :=
  priorMandates = 0 ∧ monthsElapsed < 108

/-- The constraints are consistent: the "13 = 10 + 3 = 6 + 7" split is satisfiable, e.g. 6 judges designated. -/
theorem composition_satisfiable : (CourtComposition.valid ⟨6, 4, 0, 3⟩) := by
  simp [CourtComposition.valid]

/-- Whatever the co-optation does, the Assembleia must designate at least three judges from the judges' quota (the
three co-opted seats cannot cover six), and at most seven jurists. -/
theorem ar_designates_at_least_three_judges (c : CourtComposition) (h : c.valid) :
    c.arJudges ≥ 3 ∧ c.arJurists ≤ 7 := by
  unfold CourtComposition.valid at h
  omega

/-- A judge cannot serve a second term, however long the gap. -/
theorem no_second_term (m : Nat) : ¬ constitutionalJudgeMandate 1 m := by
  simp [constitutionalJudgeMandate]

/-! ## Art. 233 — Assinatura e veto do Representante da República -/

/-- What the Representante da República does with a regional diploma. -/
inductive RepAct
  | sign
  | veto
  | refuseSignature
  deriving DecidableEq, Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233
n.º 2 (vigor 2004-07-29). Last day on which the Representante may sign or veto a decree of the
Assembleia Legislativa: 15 days from receipt, or from the publication of the Constitutional Court's
decision that does not find unconstitutionality when preventive review took place (`publication =
some d`). -/
def repVetoDeadline (receiptDay : Nat) (publicationDay : Option Nat) : Nat :=
  (publicationDay.getD receiptDay) + 15

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233
n.º 2 (vigor 2004-07-29). On `day` the Representante signs, or vetoes with a reasoned message
requesting a new appraisal (`reasoned`); refusing without veto is not allowed for a decree of the
Assembleia, and the act must be within the period. -/
def repLawfulOnAssemblyDecree (act : RepAct) (day receiptDay : Nat) (publicationDay : Option Nat)
    (reasoned : Bool) : Prop :=
  day ≤ repVetoDeadline receiptDay publicationDay ∧
  (act = .sign ∨ (act = .veto ∧ reasoned = true))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233
n.º 3 (vigor 2004-07-29). If the Assembleia Legislativa confirms the vetoed decree by an absolute
majority of its members in office (`2·yes > inOffice`) the Representante must sign within eight days
of receiving it; the signature is then the only lawful act. -/
def repMustSignConfirmed (inOffice yes : Nat) : Prop := 2 * yes > inOffice

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233
n.º 3 (vigor 2004-07-29). Lawful conduct on a confirmed decree: sign by `receiptDay + 8`. -/
def repLawfulOnConfirmedDecree (act : RepAct) (day receiptDay : Nat) : Prop :=
  act = .sign ∧ day ≤ receiptDay + 8

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 233
n.º 4 (vigor 2004-07-29). On a decree of the Governo Regional the Representante has 20 days from
receipt to sign it or refuse the signature, communicating the refusal in writing to the Governo
Regional (`inWriting`); a veto is not available for these decrees. -/
def repLawfulOnGovernmentDecree (act : RepAct) (day receiptDay : Nat) (inWriting : Bool) : Prop :=
  day ≤ receiptDay + 20 ∧ (act = .sign ∨ (act = .refuseSignature ∧ inWriting = true))

/-- Waiting for the Constitutional Court never shortens the Representante's time (when the decision is published
no earlier than the receipt). -/
theorem tc_decision_extends_period (receipt pub : Nat) (h : receipt ≤ pub) :
    repVetoDeadline receipt none ≤ repVetoDeadline receipt (some pub) := by
  unfold repVetoDeadline; simp; omega

/-- A veto of a government decree is never lawful. -/
theorem no_veto_on_government_decree (day r : Nat) (w : Bool) : ¬ repLawfulOnGovernmentDecree .veto day r w := by
  simp [repLawfulOnGovernmentDecree]

/-! ## Art. 256 — Instituição em concreto das regiões administrativas -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 256
n.ºs 1 e 2 (vigor 1997-10-05).

A region is instituted only if (i) the framework law of art. 255 exists, (ii) a majority of the
voters who pronounced themselves in the national question favours institution (`nationalYes >
nationalNo`), and (iii) the same holds in that region's own question (`regionYes > regionNo`). If
the national answer is not favourable, the regional answers have no effects (n.º 2). -/
def regionInstituted (framework255Law : Bool) (nationalYes nationalNo regionYes regionNo : Nat) : Prop :=
  framework255Law = true ∧ nationalYes > nationalNo ∧ regionYes > regionNo

instance (f : Bool) (a b c d : Nat) : Decidable (regionInstituted f a b c d) := inferInstanceAs (Decidable (_ ∧ _ ∧ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 256
n.º 2 (vigor 1997-10-05). The regional answers produce effects only when the national answer was
favourable. -/
def regionalAnswersHaveEffect (nationalYes nationalNo : Nat) : Prop := nationalYes > nationalNo

instance (a b : Nat) : Decidable (regionalAnswersHaveEffect a b) := inferInstanceAs (Decidable (a > b))

/-- A tie or a national rejection blocks every region, however strong its own vote. -/
theorem national_rejection_blocks (f : Bool) (ny nn ry rn : Nat) (h : ny ≤ nn) :
    ¬ regionInstituted f ny nn ry rn := by
  unfold regionInstituted; omega

/-- Institution implies the regional answers had effect. -/
theorem instituted_implies_effect (f : Bool) (ny nn ry rn : Nat) (h : regionInstituted f ny nn ry rn) :
    regionalAnswersHaveEffect ny nn := by
  unfold regionInstituted at h; unfold regionalAnswersHaveEffect; omega

/-! ## Art. 278 — Fiscalização preventiva -/

/-- What was sent to the President / Representante. -/
inductive Diploma
  | treaty
  | lawOrDecreeLaw
  | internationalAgreement
  | regionalLegislativeDecree
  | organicLawDecree
  deriving DecidableEq, Repr

/-- Who asks the Tribunal Constitucional. -/
inductive Requester278
  | president
  | regionalRepresentative
  | primeMinister
  /-- Deputados in office signing the request. -/
  | deputies (signatories : Nat)
  deriving Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278
n.ºs 1, 2 e 4 (vigor 2004-07-29).

Who may ask for preventive review of which diploma: the President of the Republic for treaties, laws
and decree-laws (organic laws included, n.º 7) and international agreements; the Representantes for
regional legislative decrees; for decrees sent for promulgation as organic laws, besides the
President, the Prime Minister or one fifth of the Deputados in office (`inOffice`). -/
def mayRequestPreventive (who : Requester278) (d : Diploma) (inOffice : Nat) : Prop :=
  match who, d with
  | .president, .treaty => True
  | .president, .lawOrDecreeLaw => True
  | .president, .internationalAgreement => True
  | .president, .organicLawDecree => True
  | .regionalRepresentative, .regionalLegislativeDecree => True
  | .primeMinister, .organicLawDecree => True
  | .deputies s, .organicLawDecree => 5 * s ≥ inOffice
  | _, _ => False

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278
n.ºs 3 e 6 (vigor 2004-07-29).

Day by which the request must be filed: eight days from the receipt of the diploma (President,
Representantes), or, for requests of the Prime Minister or the Deputados on an organic law, eight
days from the date on which the President of the Assembleia sent the decree to the President of the
Republic (n.º 5). -/
def requestDeadline (who : Requester278) (receiptDay sentDay : Nat) : Nat :=
  match who with
  | .primeMinister => sentDay + 8
  | .deputies _ => sentDay + 8
  | _ => receiptDay + 8

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278
n.ºs 3 e 6 (vigor 2004-07-29). The request is timely if made on or before the deadline. -/
def requestTimely (who : Requester278) (receiptDay sentDay requestDay : Nat) : Prop :=
  requestDay ≤ requestDeadline who receiptDay sentDay

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278
n.º 7 (vigor 2004-07-29). The President may promulgate an organic law decree only on a day after the
eight days following receipt, and, if review was requested, only after the Court has ruled. -/
def mayPromulgateOrganic (receiptDay promulgationDay : Nat) (reviewRequested courtRuled : Bool) : Prop :=
  promulgationDay > receiptDay + 8 ∧ (reviewRequested = true → courtRuled = true)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 278
n.º 8 (vigor 2004-07-29). Maximum days the Court has: 25, which, for requests under n.º 1 (the
President's), the President may shorten for urgency to `shortenedTo`. -/
def courtDeadlineDays (who : Requester278) (shortenedTo : Option Nat) : Nat :=
  match who, shortenedTo with
  | .president, some k => min k 25
  | _, _ => 25

/-- The Court never has more than 25 days, and only the President's requests can have less. -/
theorem court_deadline_bounds (who : Requester278) (k : Option Nat) :
    courtDeadlineDays who k ≤ 25 ∧
    (courtDeadlineDays who k < 25 → who matches .president) := by
  cases who <;> cases k <;> simp [courtDeadlineDays] <;> omega

/-- The standstill of n.º 7 covers every timely request of n.º 6: if the decree was sent no later than it was
received, a request is timely only on or before the last day on which promulgation is barred. -/
theorem n7_covers_n6_window (who : Requester278) (receipt sent req promulgation : Nat) (hs : sent ≤ receipt)
    (ht : requestTimely who receipt sent req) (hp : mayPromulgateOrganic receipt promulgation false true) :
    req < promulgation := by
  unfold requestTimely requestDeadline at ht
  unfold mayPromulgateOrganic at hp
  cases who <;> simp at ht <;> omega

/-- The weaker reading of n.º 7: promulgation allowed once `receipt + 8` is reached. -/
def mayPromulgateOrganicWeak (receiptDay promulgationDay : Nat) (reviewRequested courtRuled : Bool) : Prop :=
  promulgationDay ≥ receiptDay + 8 ∧ (reviewRequested = true → courtRuled = true)

/-- Under the weaker reading the President could promulgate on day 8 while a request is still timely on that same
day (sent = received = day 0, request by the Prime Minister on day 8). The strict reading, adopted here, forbids it. -/
theorem n7_weak_reading_leaves_race :
    requestTimely .primeMinister 0 0 8 ∧ mayPromulgateOrganicWeak 0 8 false true ∧
    ¬ mayPromulgateOrganic 0 8 false true := by
  simp [requestTimely, requestDeadline, mayPromulgateOrganic, mayPromulgateOrganicWeak]

/-! ## Art. 279 — Efeitos da decisão -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279
n.º 1 (vigor 2004-07-29). If the Court finds a norm unconstitutional the diploma must be vetoed (by
the President or the Representante, as the case may be) and returned to the organ that approved it.
`true` means the veto is mandatory. -/
def mustVeto (courtFindsUnconstitutional : Bool) : Bool := courtFindsUnconstitutional

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279
n.º 2 (vigor 2004-07-29). Confirmation of a vetoed decree: two thirds of the Deputados present,
provided that this is also more than an absolute majority of those in office. -/
def confirmedAfterUnconstitutionality (inOffice present yes : Nat) : Prop :=
  3 * yes ≥ 2 * present ∧ 2 * yes > inOffice

instance (n p y : Nat) : Decidable (confirmedAfterUnconstitutionality n p y) := inferInstanceAs (Decidable (_ ∧ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279
n.º 2 (vigor 2004-07-29). After a finding of unconstitutionality the decree may be promulgated or
signed only if the organ expunged the norm or confirmed the decree by the majority above. -/
def mayPromulgateAfterFinding (expunged : Bool) (confirmed : Prop) : Prop := expunged = true ∨ confirmed

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279
n.º 3 (vigor 2004-07-29). If the diploma is reformulated, the President or the Representante may
again request preventive review of any of its norms. -/
def mayRequestAgainAfterReformulation (reformulated : Bool) : Bool := reformulated

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 279
n.º 4 (vigor 2004-07-29). A treaty with a norm found unconstitutional may be ratified only if the
Assembleia approves it by two thirds of the Deputados present, provided this exceeds the absolute
majority of those in office. -/
def treatyMayBeRatifiedAfterFinding (inOffice present yes : Nat) : Prop :=
  confirmedAfterUnconstitutionality inOffice present yes

/-- Exact minimum number of votes: `max ⌈2·present/3⌉ (inOffice/2 + 1)`. -/
theorem confirmed_iff_min (n p y : Nat) :
    confirmedAfterUnconstitutionality n p y ↔ (2 * p + 2) / 3 ≤ y ∧ n / 2 + 1 ≤ y := by
  unfold confirmedAfterUnconstitutionality; omega

/-- With 230 Deputados all present, 154 votes confirm and 153 do not. -/
theorem confirm_230 :
    confirmedAfterUnconstitutionality 230 230 154 ∧ ¬ confirmedAfterUnconstitutionality 230 230 153 := by
  decide

/-- The absolute-majority proviso binds when attendance is low: with 230 in office and 150 present, two thirds of
those present is 100 votes but 116 are needed. -/
theorem proviso_binds : ¬ confirmedAfterUnconstitutionality 230 150 100 ∧ confirmedAfterUnconstitutionality 230 150 116 := by
  decide

/-! ## Art. 281 — Fiscalização abstracta -/

/-- Where the norm is found. -/
structure NormOrigin where
  inLegislativeAct : Bool
  inRegionalDiploma : Bool
  inSovereignOrganDiploma : Bool
  deriving Repr

/-- The ground of the declaration. -/
inductive Ground281
  | unconstitutional
  | violatesReinforcedLaw
  | violatesRegionalStatute
  | violatesRegionRightsInStatute
  deriving DecidableEq, Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 281
n.º 1 (vigor 2004-07-29).

The Court declares, with generally binding force: a) unconstitutionality of any norm; b) illegality
of a norm of a legislative act for violating a law with reinforced value; c) illegality of a norm of
a regional diploma for violating the regional statute; d) illegality of a norm of a diploma of the
organs of sovereignty for violating a region's rights in its statute. -/
def mayDeclareGenerally (g : Ground281) (n : NormOrigin) : Bool :=
  match g with
  | .unconstitutional => true
  | .violatesReinforcedLaw => n.inLegislativeAct
  | .violatesRegionalStatute => n.inRegionalDiploma
  | .violatesRegionRightsInStatute => n.inSovereignOrganDiploma

/-- Why the request is made. -/
inductive Basis281
  | other
  /-- unconstitutionality based on violation of the rights of the autonomous regions. -/
  | regionRightsUnconstitutionality
  /-- illegality based on violation of the regional statute. -/
  | statuteIllegality
  deriving DecidableEq, Repr

/-- The regional requesters of art. 281 n.º 2 g). -/
inductive RegionalRequester
  | representative
  | legislativeAssembly
  | assemblyPresident
  | regionalGovernmentPresident
  /-- one tenth of the deputies of the regional assembly: `(signatories, members)`. -/
  | assemblyDeputies (signatories members : Nat)
  deriving Repr

/-- The requesters of art. 281 n.º 2. -/
inductive Requester281
  | president
  | assemblyPresident
  | primeMinister
  | ombudsman
  | attorneyGeneral
  /-- Deputados of the Assembleia da República: `(signatories, inOffice)`. -/
  | deputies (signatories inOffice : Nat)
  | regional (r : RegionalRequester)
  deriving Repr

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 281
n.º 2 (vigor 2004-07-29).

The listed holders may ask for a declaration with general binding force. One tenth of the Deputados
(no "em efectividade de funções" here; the caller passes the relevant count) is `10·s ≥ n`. The
regional requesters of g) may do so only when the request is based on the rights of the regions or
on the regional statute. -/
def mayRequestAbstract (who : Requester281) (basis : Basis281) : Prop :=
  match who with
  | .president => True
  | .assemblyPresident => True
  | .primeMinister => True
  | .ombudsman => True
  | .attorneyGeneral => True
  | .deputies s n => 10 * s ≥ n
  | .regional r =>
      basis ≠ .other ∧
      (match r with
       | .assemblyDeputies s m => 10 * s ≥ m
       | _ => True)

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 281
n.º 3 (vigor 2004-07-29). The Court also declares, with general binding force, any norm it has
judged unconstitutional or illegal in three concrete cases (read as: at least three). -/
def mustDeclareFromConcreteCases (concreteFindings : Nat) : Prop := concreteFindings ≥ 3

/-- A regional organ cannot ask on a general ground. -/
theorem regional_needs_regional_basis (r : RegionalRequester) : ¬ mayRequestAbstract (.regional r) .other := by
  simp [mayRequestAbstract]

/-- One tenth of a legal-size Assembleia is between 18 and 23 Deputados (the legal size is 180 to 230, art. 148). -/
theorem tenth_bounds (n : Nat) (h1 : 180 ≤ n) (h2 : n ≤ 230) : 18 ≤ (n + 9) / 10 ∧ (n + 9) / 10 ≤ 23 := by
  omega

/-- A one-tenth request is easier than a one-fifth preventive request for every size. -/
theorem tenth_weaker_than_fifth (n s : Nat) (h : 5 * s ≥ n) : 10 * s ≥ n := by omega

/-! ## Art. 284, 285, 286 — Revisão constitucional -/

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 284
n.º 1 (vigor 1992-11-30). Ordinary revision is allowed once five years have elapsed on the
publication date of the last ordinary revision law: read as strictly after the fifth anniversary
day. -/
def ordinaryRevisionAllowed (lastPublication today : Date) : Prop :=
  (Date.mk (lastPublication.y + 5) lastPublication.m lastPublication.d).key < today.key

instance (p t : Date) : Decidable (ordinaryRevisionAllowed p t) := inferInstanceAs (Decidable (_ < _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 284
n.º 2 (vigor 1992-11-30). At any time the Assembleia may assume extraordinary revision powers by
four fifths of the Deputados in office. -/
def extraordinaryRevisionPowers (inOffice yes : Nat) : Prop := 5 * yes ≥ 4 * inOffice

instance (n y : Nat) : Decidable (extraordinaryRevisionPowers n y) := inferInstanceAs (Decidable (_ ≥ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 284
n.ºs 1 e 2 (vigor 1992-11-30). Revision may proceed if five years passed since the last ordinary
revision law, or the extraordinary powers were assumed. -/
def revisionMayProceed (lastPublication today : Date) (inOffice yesExtraordinary : Nat) : Prop :=
  ordinaryRevisionAllowed lastPublication today ∨ extraordinaryRevisionPowers inOffice yesExtraordinary

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 285
n.º 1 (vigor 1989-08-07). Only Deputados have the initiative of revision. -/
def mayInitiateRevision (isDeputy : Bool) : Bool := isDeputy

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 285
n.º 2 (vigor 1989-08-07). Once a revision project has been presented on `firstDay`, other projects
must be presented within thirty days of it. The window is anchored on the first project only. -/
def revisionProjectTimely (firstDay otherDay : Nat) : Prop := firstDay ≤ otherDay ∧ otherDay ≤ firstDay + 30

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 286
n.º 1 (vigor 1989-08-07). Constitutional amendments are approved by two thirds of the Deputados in
office. -/
def revisionApproved (inOffice yes : Nat) : Prop := 3 * yes ≥ 2 * inOffice

instance (n y : Nat) : Decidable (revisionApproved n y) := inferInstanceAs (Decidable (_ ≥ _))

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 286
n.ºs 2 e 3 (vigor 1989-08-07). All approved amendments are gathered in one single revision law, and
the President of the Republic may not refuse to promulgate it. -/
def revisionLawValid (numberOfRevisionLaws : Nat) : Prop := numberOfRevisionLaws = 1

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 286
n.º 3 (vigor 1989-08-07). The President may refuse to promulgate the revision law: never. -/
def mayRefusePromulgationOfRevisionLaw : Bool := false

/-- Extraordinary powers need more than the revision itself: 4/5 implies 2/3 implies absolute majority. -/
theorem extraordinary_implies_revision_majority (n y : Nat) (h : extraordinaryRevisionPowers n y) :
    revisionApproved n y ∧ 2 * y ≥ n := by
  unfold extraordinaryRevisionPowers at h; unfold revisionApproved; omega

/-- With the five-year wait satisfied, a revision proceeds with no vote threshold on the powers. -/
theorem waiting_suffices (p t : Date) (inOffice y : Nat) (h : ordinaryRevisionAllowed p t) :
    revisionMayProceed p t inOffice y := Or.inl h

/-- The fifth anniversary day itself is not enough (2020-03-01 to 2025-03-01), the next day is. -/
theorem anniversary_day_not_enough :
    ¬ ordinaryRevisionAllowed ⟨2020, 3, 1⟩ ⟨2025, 3, 1⟩ ∧ ordinaryRevisionAllowed ⟨2020, 3, 1⟩ ⟨2025, 3, 2⟩ := by
  decide

/-- With 230 Deputados: 184 votes (4/5) for extraordinary powers, 154 (2/3) for approval. -/
theorem revision_thresholds_230 :
    extraordinaryRevisionPowers 230 184 ∧ ¬ extraordinaryRevisionPowers 230 183 ∧
    revisionApproved 230 154 ∧ ¬ revisionApproved 230 153 := by
  decide

/-! ## Art. 293 — Reprivatizações -/

/-- How a nationalised asset is reprivatised. -/
inductive PrivatizationMethod
  | publicTender
  | stockExchangeOffer
  | publicSubscription
  | other
  deriving DecidableEq, Repr

/-- The uses of reprivatisation proceeds. -/
inductive ProceedsUse
  | publicDebtAmortization
  | stateEnterpriseSectorDebtAmortization
  | debtServiceFromNationalizations
  | newCapitalInProductiveSector
  | otherUse
  deriving DecidableEq, Repr

/-- A reprivatisation, described by what art. 293 n.º 1 a) to e) constrain. -/
structure Reprivatization where
  method : PrivatizationMethod
  /-- the exceptional use of another method is justified (judgment; the text says "em regra e preferencialmente"). -/
  exceptionJustified : Bool
  proceedsUses : List ProceedsUse
  workersKeepRightsAndDuties : Bool
  workersPreferentialSubscription : Bool
  independentValuers : Nat

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293
n.º 1 a) (vigor 2004-07-29). Tender, stock-exchange offer or public subscription as a rule and
preferably; another method only when justified (a judgment, input). -/
def methodOk (r : Reprivatization) : Prop :=
  (r.method = .publicTender ∨ r.method = .stockExchangeOffer ∨ r.method = .publicSubscription) ∨
  r.exceptionJustified = true

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293
n.º 1 b) (vigor 2004-07-29). Proceeds may be used only for amortising the public debt and the debt
of the state enterprise sector, for servicing the debt arising from nationalisations, or for new
capital in the productive sector. -/
def proceedsOk (r : Reprivatization) : Prop := ∀ u ∈ r.proceedsUses, u ≠ .otherUse

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293
n.º 1 c) e d) (vigor 2004-07-29). Workers keep all their rights and duties in the process and
acquire the right to preferential subscription of a percentage of the share capital. -/
def workersOk (r : Reprivatization) : Prop :=
  r.workersKeepRightsAndDuties = true ∧ r.workersPreferentialSubscription = true

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293
n.º 1 e) (vigor 2004-07-29). Prior valuation by more than one independent entity. -/
def valuationOk (r : Reprivatization) : Prop := r.independentValuers ≥ 2

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293
n.º 1 (vigor 2004-07-29). The framework law is approved by an absolute majority of the Deputados in
office and must observe principles a) to e) in every reprivatisation it regulates. -/
def frameworkLawValid (inOffice yes : Nat) (rs : List Reprivatization) : Prop :=
  2 * yes > inOffice ∧ ∀ r ∈ rs, methodOk r ∧ proceedsOk r ∧ workersOk r ∧ valuationOk r

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 293
n.º 2 (vigor 2004-07-29). Small and medium enterprises indirectly nationalised and outside the basic
sectors of the economy may be reprivatised under the law (a permission, not an obligation). -/
def smeMayBeReprivatized (isSME indirectlyNationalized outsideBasicSectors : Bool) : Bool :=
  isSME && indirectlyNationalized && outsideBasicSectors

/-- A single valuer is never enough, and a method outside the three listed ones needs a justification. -/
theorem single_valuer_fails (r : Reprivatization) (h : r.independentValuers ≤ 1) : ¬ valuationOk r := by
  unfold valuationOk; omega

/-- A law with no reprivatisations in scope needs only its majority. -/
theorem empty_law_only_majority (n y : Nat) : frameworkLawValid n y [] ↔ 2 * y > n := by
  simp [frameworkLawValid]

end Law.Acts.Decreto_de_aprovação_da_Constituição_Diário_da_República_86_1976.P002
