import Law.Common

/-!
# Regimento da Assembleia da República 1/2023 [anexo], arts. 229, 237 – 239, 250, 251, 256

## Articles formalized
* 229 (questions and requests to the Government / Administration): addressee identified, 30-day reply ceiling,
  written communication with written grounds when the deadline cannot be met.
* 237 (Plenary debate on an inquiry committee report): scheduling within 30 days of publication, speaking times
  for declarations of vote (3 min per group, 1 min per single-party Deputy), the report itself is not voted.
* 238 – 239 (annual report of the Provedor de Justiça): committee exam within 60 days of receipt, Plenary
  scheduling by the 30th day after receipt of the committee opinion.
* 250 (renunciation of the President of the Republic): sitting within 48 hours of receipt of the message, no debate.
* 251 (accusation of the President): sitting within 48 hours of a proposal signed by one fifth of the Deputies
  em efetividade de funções.
* 256 (candidacies in elections held by the Assembly): 10 to 30 proposing Deputies; filing up to 7 days before
  the election, with CV and acceptance, save a different statutory rule.

## Modelling choices and readings
* Time is a natural number of days (or hours, for arts. 250 – 251) elapsed since the triggering event; "até N dias
  após" and "não devendo exceder os N dias" are read as `≤ N`; "até ao 30.º dia posterior" likewise as `≤ 30`.
* Art. 256 n.º 2: "até sete dias antes" read as: the filing day is at least 7 days before the election day
  (`daysBefore ≥ 7`). The "salvo disposição em contrário da lei" proviso is an input (`lawOverride`).
* Art. 229 n.º 3 "com a urgência que a questão justificar" is judgment and is not modelled; only the 30-day
  ceiling is. Art. 229 n.º 4 is modelled as an alternative compliance path (`Bool` inputs for the written
  communication and written grounds); the article sets no deadline for that communication and no new reply
  deadline, so a reply after 30 days with the communication counts as compliant (`late_reply_unbounded`).
  This is a note, not a finding: the article frames the 30 days as a "não devendo" target.
* Art. 239: the committee opinion (n.º 1) has no own deadline; art. 238 n.º 2 bounds only the *exam* at 60 days.
  If the opinion is read as issued within that exam period, the Plenary appreciation falls by day 90 after receipt
  (`provedor_end_to_end`); otherwise it is unbounded from receipt. Recorded as a reading, not a finding.
* Art. 251: "um quinto dos Deputados em efetividade de funções" read as `5 · s ≥ E`.
* Left out: publication / numbering duties of art. 229 n.ºs 1 and 5, art. 237 n.ºs 2, 3 and 5 (procedure,
  time grid fixed by the PAR), art. 238 n.º 3, art. 239 n.º 3 (cross-reference to art. 145 n.º 2), art. 256 n.º 3
  (hearings) — organisational, no decidable condition.

## Findings
None.
-/

namespace Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P028

/-! ### Art. 229 — questions and requests -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 229 n.º 3 (vigor 1900-01-01). Reply ceiling, in days. -/
def replyCeilingDays : Nat := 30

/-- A question or request and the Government's handling of it. -/
structure Pergunta where
  /-- n.º 2: the competent addressee is clearly identified. -/
  addresseeIdentified : Bool
  /-- Day of the reply counted from receipt (`none` = no reply yet). -/
  replyDay : Option Nat
  /-- n.º 4: written communication to the PAR that the deadline cannot be met. -/
  communicatedInWriting : Bool
  /-- n.º 4: the reasons were also given in writing. -/
  groundsInWriting : Bool

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 229 n.º 2 (vigor 1900-01-01). Admissibility: the addressee must be identified. -/
def wellFormed (q : Pergunta) : Bool := q.addresseeIdentified

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 229 n.ºs 3 – 4 (vigor 1900-01-01). Respondent in compliance on day `today`: replied (or still waiting) within 30 days, or gave written notice with written grounds. -/
def respondentCompliant (q : Pergunta) (today : Nat) : Bool :=
  let excused := q.communicatedInWriting && q.groundsInWriting
  match q.replyDay with
  | some d => decide (d ≤ replyCeilingDays) || excused
  | none   => decide (today ≤ replyCeilingDays) || excused

/-- Without the n.º 4 notice, any reply after day 30 is non-compliant. -/
theorem late_reply_without_notice (q : Pergunta) (d today : Nat)
    (hr : q.replyDay = some d) (hd : d > replyCeilingDays) (hc : q.communicatedInWriting = false) :
    respondentCompliant q today = false := by
  simp [respondentCompliant, hr, hc]; unfold replyCeilingDays at *; omega

/-- With the n.º 4 notice (and written grounds) no later day is ever non-compliant: n.º 4 sets no new deadline. -/
theorem late_reply_unbounded (q : Pergunta) (today : Nat)
    (hc : q.communicatedInWriting = true) (hg : q.groundsInWriting = true) :
    respondentCompliant q today = true := by
  cases h : q.replyDay <;> simp [respondentCompliant, h, hc, hg]

/-- Notice without written grounds does not excuse the delay. -/
theorem notice_needs_grounds :
    respondentCompliant ⟨true, some 31, true, false⟩ 31 = false := by decide

/-! ### Art. 237 — debate on an inquiry committee report -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 237 n.º 1 (vigor 1900-01-01). The PAR must schedule the appreciation within 30 days after publication of the report and declarations of vote. -/
def inquiryReportScheduledInTime (daysAfterPublication : Nat) : Bool := daysAfterPublication ≤ 30

/-- Kind of speaker for declarations of vote. -/
inductive Speaker where
  | grupoParlamentar
  | deputadoUnico
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 237 n.º 4 (vigor 1900-01-01). Minutes for presenting declarations of vote (on top of the global discussion times). -/
def declarationMinutes : Speaker → Nat
  | .grupoParlamentar => 3
  | .deputadoUnico    => 1

/-- Total declaration-of-vote time for `g` groups and `u` single-party Deputies. -/
def totalDeclarationMinutes (g u : Nat) : Nat :=
  g * declarationMinutes .grupoParlamentar + u * declarationMinutes .deputadoUnico

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 237 n.ºs 5 – 6 (vigor 1900-01-01). What the Plenary votes on: only a draft resolution (if presented), never the report. -/
def plenaryVotesOn (isReport : Bool) (isDraftResolutionPresented : Bool) : Bool :=
  !isReport && isDraftResolutionPresented

theorem report_never_voted (r : Bool) : plenaryVotesOn true r = false := by cases r <;> rfl

/-! ### Arts. 238 – 239 — annual report of the Provedor de Justiça -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 238 n.º 2 (vigor 1900-01-01). The committee examines the report within 60 days of receipt. -/
def provedorExamInTime (examDay : Nat) : Bool := examDay ≤ 60

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 239 n.º 2 (vigor 1900-01-01). The PAR schedules the Plenary appreciation by the 30th day after receipt of the committee opinion. -/
def provedorPlenaryInTime (daysAfterOpinion : Nat) : Bool := daysAfterOpinion ≤ 30

/-- Reading: if the opinion is issued no later than the exam deadline, the Plenary appreciation falls within
90 days of receipt of the report; each bound is attained. -/
theorem provedor_end_to_end (opinionDay plenaryDay : Nat) (h₁ : opinionDay ≤ plenaryDay)
    (hE : provedorExamInTime opinionDay = true)
    (hP : provedorPlenaryInTime (plenaryDay - opinionDay) = true) : plenaryDay ≤ 90 := by
  simp [provedorExamInTime, provedorPlenaryInTime] at hE hP; omega

/-! ### Arts. 250 – 251 — sittings concerning the President of the Republic -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 250 n.ºs 1 – 2 (vigor 1900-01-01). On renunciation, the Assembly meets within 48 hours of receipt of the message; there is no debate. -/
def renunciationSittingOk (hoursAfterReceipt : Nat) (debateHeld : Bool) : Bool :=
  hoursAfterReceipt ≤ 48 && !debateHeld

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 251 (vigor 1900-01-01). A proposal of accusation must be signed by at least one fifth of the Deputies em efetividade de funções (`5·s ≥ E`). -/
def accusationProposalAdmissible (E signatories : Nat) : Bool := 5 * signatories ≥ E

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 251 (vigor 1900-01-01). The Assembly meets within 48 hours after an admissible proposal is presented. -/
def accusationSittingOk (E signatories hoursAfterProposal : Nat) : Bool :=
  accusationProposalAdmissible E signatories && hoursAfterProposal ≤ 48

/-- With 230 Deputies em efetividade, 46 signatures are the minimum. -/
theorem accusation_min_230 :
    accusationProposalAdmissible 230 46 = true ∧ accusationProposalAdmissible 230 45 = false := by decide

/-- Monotone: more signatures never make a proposal inadmissible. -/
theorem accusation_monotone (E s t : Nat) (h : s ≤ t) :
    accusationProposalAdmissible E s = true → accusationProposalAdmissible E t = true := by
  simp [accusationProposalAdmissible]; omega

/-! ### Art. 256 — candidacies for elections by the Assembly -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 256 n.º 1 (vigor 1900-01-01). Number of proposing Deputies: between 10 and 30. -/
def proposersOk (n : Nat) : Bool := 10 ≤ n && n ≤ 30

/-- A candidacy as filed. -/
structure Candidatura where
  proposers : Nat
  /-- Days between filing before the PAR and the election day. -/
  daysBefore : Nat
  hasCV : Bool
  hasAcceptance : Bool

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 256 n.ºs 1 – 2 (vigor 1900-01-01). Admissible candidacy; `lawOverride` = a statute provides otherwise for the filing rule of n.º 2. -/
def candidaturaAdmissible (lawOverride : Bool) (c : Candidatura) : Bool :=
  proposersOk c.proposers &&
    (lawOverride || (decide (c.daysBefore ≥ 7) && c.hasCV && c.hasAcceptance))

/-- More than 30 proposers is inadmissible even under a statutory override, which covers only n.º 2. -/
theorem cap_not_overridden (c : Candidatura) (h : c.proposers > 30) (o : Bool) :
    candidaturaAdmissible o c = false := by
  simp [candidaturaAdmissible, proposersOk]; omega

/-- Filing 6 days before the election is late absent a statutory override. -/
theorem six_days_late :
    candidaturaAdmissible false ⟨10, 6, true, true⟩ = false ∧
    candidaturaAdmissible false ⟨10, 7, true, true⟩ = true := by decide

end Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P028
