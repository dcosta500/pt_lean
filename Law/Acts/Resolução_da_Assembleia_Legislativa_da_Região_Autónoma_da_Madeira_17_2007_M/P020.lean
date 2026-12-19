import Law.Common

/-!
# Resolução ALRAM 17/2007/M (Rules of Procedure of the Madeira Legislative Assembly), batch 020

Articles 95, 100, 104, 106, 133, 134, 139, 142, 147, 148, 150, 157, 159, 160, 165, 166, 167, 170, 171, 172, 174,
177, 180, 182 of the Regimento.

## Articles formalized
* 95: declarações de voto (who may, the five-minute cap on oral declarations on the listed matters, speaking order,
  three-working-day delivery deadline for written ones).
* 100: ordinary deliberation rule (quorum of a majority of the legal number, plurality, abstentions ignored).
* 104: when a nominal vote takes place (one tenth of the deputies; automatic on the listed matters, by deliberation
  otherwise).
* 106: committee meeting notice (24 h by the committee, 48 h by its president) and written agenda distribution.
* 133, 134: formal requirements and admission of projects/proposals of DLR (non-admission vs. 10-day suppression;
  5-working-day decision deadline).
* 139, 142: committee incompetence notice (3 days) and the deadline for the committee's opinion (assigned, or
  30 / 3 days; extensions; what happens on default).
* 147, 148, 150: advance distribution (5 working days, 72 h under urgency, consensual dispensation), duration and
  closure of the debate (with the default times of art. 98, read from the DB), baixa à comissão (10 deputies).
* 157: avocação by the Plenary (10 deputies).
* 159, 160: redacção final (no votes against, 5-day default) and reclamações (3rd plenary meeting, 24 h decision,
  appeal; Comissão Permanente outside the session).
* 165: second deliberation after a veto (absolute majority of deputies in office binds the Representante).
* 166: resolutions — 3 working days of distribution before committee discussion.
* 167, 170, 171, 172: Statute amendment (initiative by 10 to 20 deputies, 30 days for the other projects, amendments
  until the especialidade debate, 3-day sending deadlines, debate of at most 5 days).
* 174, 177: proposals of law and requests for legislative authorisation (3-day sending, lapse of the authorisation).
* 180, 182: Plan and Budget (15 + 5 days of committee examination; general debate of at most 3 days and its time
  allocation).

## Modelling choices and readings
* All periods are `Nat` counts in the unit of the text (days, working days, hours, plenary meetings); the caller
  counts working days. Judgment facts ("razões ponderosas", "urgência", consensus, "requerimento fundamentado") are
  `Bool` inputs.
* "um décimo dos deputados" (104) is read against the number of deputies given by the caller (`total`): requesters
  × 10 ≥ total.
* "maioria dos deputados presentes" (148 n.º 2) is an absolute majority of those present, unlike the plurality of
  art. 100 (`closure_stricter_than_plurality`).
* 159 n.º 2 "deliberação sem votos contra" is read as zero votes against and at least one in favour.
* 182 n.º 3: each party gets one minute per deputy, floored at 3 minutes for a single representative and 5 minutes
  for a parliamentary group.
* 95 n.º 3: order "inversa do quantitativo dos deputados"; ties are not ordered by the text.

## Notes (not findings)
* 95: n.º 1 grants only written declarations; n.º 2 caps oral declarations on certain matters and is silent on oral
  declarations on other matters. Left as written.
* 142 n.º 4: the committee may itself deliberate "nova prorrogação por maioria" of at most 30 days; nothing in the
  text limits how many times this can repeat (each requires "razões ponderosas"). `committeeOpinionDeadline` models
  one round.
* 165 n.º 1 counts deputies "em efectividade de funções", while art. 100 counts the "número legal": the bases differ
  (`confirmation_needs_more_than_plurality`).
* 167 n.º 1 caps the initiative at 20 deputies: an initiative signed by 21 is not within the text
  (`initiative_21_not_valid`).
* 166 n.º 2 cross-refers to "n.º 1 do artigo 112.º" (each committee may make its rules): consistent.

## Left out
* 104 n.º 3 (alphabetical order), 134 n.º 3 (numbering), 159 n.º 4, the publication clauses: no decidable content.
-/

namespace Law.Acts.Resolução_da_Assembleia_Legislativa_da_Região_Autónoma_da_Madeira_17_2007_M.P020

/-! ## Art. 95 — declarações de voto -/

/-- Matters on which an oral vote declaration is capped (art. 95 n.º 2). -/
inductive VoteMatter
  | estatutoAlteracao | rejeicaoPrograma | confianca | censura | gopOrcamentoFinal | other
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 95 n.º 2 (vigor 1900-01-01). Maximum length (minutes) of an oral vote declaration; `none` = no cap in the text. -/
def oralDeclarationCap : VoteMatter → Option Nat
  | .other => none
  | _ => some 5

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 95 n.º 1, 3, 4 (vigor 1900-01-01). A written vote declaration (by a group or a deputy personally) is timely iff delivered by the 3rd working day after the vote. -/
def writtenDeclarationTimely (workingDaysAfterVote : Nat) : Bool := workingDaysAfterVote ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 95 n.º 3 (vigor 1900-01-01). Declarations go in inverse order of size: a smaller group/representation speaks first. -/
def declaresBefore (sizeA sizeB : Nat) : Bool := sizeA < sizeB

/-! ## Art. 100 — requisitos da votação -/

structure Tally where
  favour : Nat
  against : Nat
  abstain : Nat
  deriving Repr

def Tally.present (t : Tally) : Nat := t.favour + t.against + t.abstain

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 100 n.º 1, 2 (vigor 2012-01-22). Ordinary rule: a majority of the legal number present, and more votes for than against (abstentions not counted). -/
def adoptedOrdinary (legalNumber : Nat) (t : Tally) : Bool :=
  2 * t.present > legalNumber && t.favour > t.against

/-- Abstentions never change the outcome once the quorum is met. -/
theorem abstentions_irrelevant (L f a b b' : Nat) (h1 : 2 * (f + a + b) > L) (h2 : 2 * (f + a + b') > L) :
    adoptedOrdinary L ⟨f, a, b⟩ = adoptedOrdinary L ⟨f, a, b'⟩ := by
  simp [adoptedOrdinary, Tally.present, h1, h2]

/-- With a quorum, one vote in favour carries the deliberation if all others abstain (47 deputies, 24 present). -/
theorem one_vote_can_carry : adoptedOrdinary 47 ⟨1, 0, 23⟩ = true := by decide

/-! ## Art. 104 — votação nominal -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 104 n.º 1, 2 (vigor 1900-01-01). Nominal vote: on the listed matters (statute/Regimento/art. 232 opinion, second deliberation after veto, impugnation of sovereign-organ norms) on request of one tenth of the deputies; on others, also needs a plenary deliberation. -/
def nominalVote (listedMatter : Bool) (requesters total : Nat) (plenaryApproves : Bool) : Bool :=
  10 * requesters ≥ total && (listedMatter || plenaryApproves)

/-! ## Art. 106 — committee convocation -/

inductive Convener | committee | president
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 106 n.º 1, 2 (vigor 1900-01-01). A committee meeting is validly convened iff notice is ≥ 24 h (by the committee) or ≥ 48 h (by its president), and the written agenda went to every group / single representative in the committee. -/
def committeeMeetingValid (by_ : Convener) (noticeHours : Nat) (agendaDistributed : Bool) : Bool :=
  agendaDistributed && match by_ with
    | .committee => noticeHours ≥ 24
    | .president => noticeHours ≥ 48

/-! ## Arts. 133–134 — formal requirements and admission -/

structure Initiative where
  written : Bool
  articled : Bool
  title : Bool
  memoria : Bool
  benefits : Bool
  legislationSummary : Bool

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 133 n.º 1 d), n.º 2 (vigor 1900-01-01). The exposição de motivos requirement is met only with the three elements of n.º 2. -/
def Initiative.motivation (i : Initiative) : Bool := i.memoria && i.benefits && i.legislationSummary

inductive AdmissionStatus | rejected | mustSupply (days : Nat) | admissible
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 133 n.º 1, 3, 4 (vigor 1900-01-01). Missing a) or b) → not admitted; missing c) or d) → suppression within 10 days. -/
def admission (i : Initiative) : AdmissionStatus :=
  if !(i.written && i.articled) then .rejected
  else if !(i.title && i.motivation) then .mustSupply 10
  else .admissible

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 134 n.º 2 (vigor 1900-01-01). The President must communicate admission/rejection within 5 working days. -/
def admissionDecisionTimely (workingDays : Nat) : Bool := workingDays ≤ 5

/-- A defect in the motivation alone never leads to rejection. -/
theorem motivation_defect_not_fatal (i : Initiative) (h : i.written && i.articled) :
    admission i ≠ .rejected := by
  unfold admission; simp [h]; split <;> simp

/-! ## Arts. 139, 142 — committee examination -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 139 (vigor 1900-01-01). A committee considering itself incompetent must say so to the President within 3 days. -/
def incompetenceNoticeTimely (days : Nat) : Bool := days ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 142 n.º 1, 2 (vigor 1900-01-01). Opinion deadline (days after the text is sent): the one assigned by the President, else 30 days for a project/proposal of DLR, 3 for an amendment proposal. -/
def initialOpinionDeadline (assigned : Option Nat) (isAmendmentProposal : Bool) : Nat :=
  match assigned with
  | some d => d
  | none => if isAmendmentProposal then 3 else 30

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 142 n.º 3, 4 (vigor 1900-01-01). Final deadline after an extension granted by the President (`presExt`) and a new extension deliberated by the committee by majority for "razões ponderosas", capped at 30 days. -/
def committeeOpinionDeadline (assigned : Option Nat) (isAmendmentProposal : Bool) (presExt : Nat)
    (ponderosas majority : Bool) (newExt : Nat) : Nat :=
  initialOpinionDeadline assigned isAmendmentProposal + presExt +
    (if ponderosas && majority then min newExt 30 else 0)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 142 n.º 4 (vigor 1900-01-01). Without the opinion by the deadline, the text goes to the Plenary regardless. -/
def goesToPlenaryWithoutOpinion (deadline day : Nat) (opinionDelivered : Bool) : Bool :=
  !opinionDelivered && day > deadline

/-- The committee's own extension adds at most 30 days. -/
theorem committee_extension_le_30 (a : Option Nat) (b : Bool) (p : Nat) (r m : Bool) (n : Nat) :
    committeeOpinionDeadline a b p r m n ≤ initialOpinionDeadline a b + p + 30 := by
  unfold committeeOpinionDeadline; split <;> omega

/-! ## Arts. 98, 147, 148, 150 — plenary debate -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 98 n.º 1 a), b), n.º 2 (vigor 2009-01-16). Default global speaking time (minutes) in the general debate: a group gets 2 min per deputy + 2, a single representative 3; halved in the especialidade debate. (Outside this batch; used by art. 148 n.º 1.) -/
def art98Time (isGroup : Bool) (deputies : Nat) (especialidade : Bool) : Nat :=
  let t := if isGroup then 2 * deputies + 2 else 3
  if especialidade then t / 2 else t

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 148 n.º 1 (vigor 1900-01-01). Debate time of a DLR project/proposal: art. 98 unless the Conference of Representatives fixes otherwise. -/
def debateTime (conferenceOverride : Option Nat) (isGroup : Bool) (deputies : Nat) (esp : Bool) : Nat :=
  conferenceOverride.getD (art98Time isGroup deputies esp)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 148 n.º 2 (vigor 1900-01-01). The debate ends when no speakers remain or a closure request is approved by a majority of the deputies present. -/
def debateEnds (speakersLeft : Nat) (closureFavour present : Nat) : Bool :=
  speakersLeft == 0 || 2 * closureFavour > present

/-- Closure (148 n.º 2) is stricter than the ordinary plurality of art. 100: a request can win the plurality and
still fail closure. -/
theorem closure_stricter_than_plurality :
    adoptedOrdinary 47 ⟨10, 5, 15⟩ = true ∧ debateEnds 1 10 30 = false := by decide

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 147 n.º 1, 2, 3 (vigor 2009-01-16). A DLR project/proposal may be discussed in plenary iff distributed ≥ 5 working days before, or (urgency, absolute weighted majority in the Conference) ≥ 72 hours before, or the Conference agreed by consensus to waive the periods. -/
def plenaryDistributionOk (distributed : Bool) (workingDaysBefore hoursBefore : Nat)
    (urgencyMajority consensusWaiver : Bool) : Bool :=
  consensusWaiver || (distributed && (workingDaysBefore ≥ 5 || (urgencyMajority && hoursBefore ≥ 72)))

/-- Without consensus, discussion with less than 72 hours of notice is never possible. -/
theorem below_72h_needs_consensus (d u : Bool) (w h : Nat) (hw : w < 5) (hh : h < 72) :
    plenaryDistributionOk d w h u false = false := by
  unfold plenaryDistributionOk
  cases d <;> cases u <;> simp <;> omega

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 150 (vigor 1900-01-01). Baixa à comissão: requested by ≥ 10 deputies before the vote is announced; on return only distribution (not the periods of art. 147) is required. -/
def baixaRequestValid (requesters : Nat) (voteAnnounced : Bool) : Bool :=
  requesters ≥ 10 && !voteAnnounced

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 150 (vigor 1900-01-01). After a baixa, the only art. 147 requirement left is distribution in loose sheets. -/
def afterBaixaDistributionOk (distributed : Bool) : Bool := distributed

/-! ## Art. 157 — avocação -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 157 n.º 1, 2 (vigor 1900-01-01). The Plenary may at any time avocate the especialidade discussion or the committee's especialidade vote, by deliberation on request of ≥ 10 deputies. -/
def avocacao (requesters : Nat) (plenaryApproves : Bool) : Bool := requesters ≥ 10 && plenaryApproves

/-! ## Arts. 159–160 — redacção final and reclamações -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 159 n.º 2 (vigor 1900-01-01). Final-drafting changes (system and style only) need a committee deliberation with no votes against. -/
def finalDraftingApproved (favour against : Nat) (changesMeaning : Bool) : Bool :=
  !changesMeaning && against == 0 && favour ≥ 1

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 159 n.º 3 (vigor 1900-01-01). Deadline for the final drafting: as fixed by the Assembly or its President, else 5 days. -/
def finalDraftingDeadline (fixed : Option Nat) : Nat := fixed.getD 5

/-- A single vote against blocks the final drafting, whatever the votes in favour. -/
theorem one_against_blocks (f : Nat) : finalDraftingApproved f 1 false = false := by
  simp [finalDraftingApproved]

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 160 n.º 1 (vigor 2009-01-16). A reclamation against inaccuracies is timely up to the 3rd plenary meeting after publication of the final text. -/
def reclamationTimely (plenaryMeetingsSincePublication : Nat) : Bool := plenaryMeetingsSincePublication ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 160 n.º 2 (vigor 2009-01-16). The President decides within 24 hours; the appeal is timely up to the meeting right after the one where the decision was announced. -/
def reclamationDecisionTimely (hours : Nat) : Bool := hours ≤ 24

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 160 n.º 2 (vigor 2009-01-16). Appeal deadline in meetings after the announcement meeting. -/
def reclamationAppealTimely (meetingsAfterAnnouncement : Nat) : Bool := meetingsAfterAnnouncement ≤ 1

inductive Body | plenario | comissaoPermanente
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 160 n.º 3 (vigor 2009-01-16). Who exercises the Plenary's powers over reclamations: the Comissão Permanente if the text can only be published after the session closed or during its suspension. -/
def reclamationBody (publishedOutsideSession : Bool) : Body :=
  if publishedOutsideSession then .comissaoPermanente else .plenario

/-! ## Art. 165 — second deliberation after veto -/

inductive VetoOutcome | mustSign | newDecreeSent | notConfirmed
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 165 n.º 1, 2, 3 (vigor 1900-01-01). Re-approval with changes → new decree sent for signature; unchanged re-approval by an absolute majority of deputies in office → signature cannot be refused; otherwise not confirmed (no renewal in the same session). -/
def vetoOutcome (altered : Bool) (favour inOffice : Nat) : VetoOutcome :=
  if altered then .newDecreeSent
  else if 2 * favour > inOffice then .mustSign
  else .notConfirmed

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 165 n.º 3 (vigor 1900-01-01). After non-confirmation the initiative may be renewed only in a later legislative session. -/
def mayRenew (outcome : VetoOutcome) (sameSession : Bool) : Bool :=
  !(outcome == .notConfirmed && sameSession)

/-- A plurality that suffices under art. 100 may fail to confirm a vetoed decree (47 in office). -/
theorem confirmation_needs_more_than_plurality :
    adoptedOrdinary 47 ⟨20, 10, 0⟩ = true ∧ vetoOutcome false 20 47 = .notConfirmed := by decide

/-! ## Art. 166 — resolutions -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 166 n.º 1 (vigor 1900-01-01). A resolution project/proposal may be discussed in committee only if distributed ≥ 3 working days before. -/
def resolutionDistributionOk (distributed : Bool) (workingDaysBefore : Nat) : Bool :=
  distributed && workingDaysBefore ≥ 3

/-! ## Arts. 167–177 — Statute, proposals of law, legislative authorisation -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 167 n.º 1 (vigor 1900-01-01). Initiative of a Statute amendment: by no fewer than 10 and no more than 20 deputies. -/
def statuteInitiativeValid (signatories : Nat) : Bool := 10 ≤ signatories && signatories ≤ 20

theorem initiative_21_not_valid : statuteInitiativeValid 21 = false := by decide

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 167 n.º 2, 3 (vigor 1900-01-01). Groups / single representatives present their projects within 30 days of the initiative; any deputy may propose amendments until the especialidade debate starts. -/
def competingProjectTimely (daysSinceInitiative : Nat) : Bool := daysSinceInitiative ≤ 30

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 167 n.º 3 (vigor 1900-01-01). An amendment proposal to the Statute project is admissible until the especialidade debate starts. -/
def statuteAmendmentTimely (especialidadeStarted : Bool) : Bool := !especialidadeStarted

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 170 (vigor 1900-01-01). The approved Statute project (as a resolution) is sent to the President of the Assembleia da República within 3 days. -/
def statuteProjectSentTimely (days : Nat) : Bool := days ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 171 n.º 4 (vigor 1900-01-01). The plenary debate on the opinion after rejection/alteration by the AR may not exceed 5 days. -/
def reappraisalDebateOk (days : Nat) : Bool := days ≤ 5

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 172 (vigor 1900-01-01). The approved opinion (as a resolution) is sent to the President of the AR within 3 days. -/
def statuteOpinionSentTimely (days : Nat) : Bool := days ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 174 n.º 1 b) (vigor 1900-01-01). An approved proposal of law (as a resolution) is sent to the President of the AR within 3 days. -/
def lawProposalSentTimely (days : Nat) : Bool := days ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 177 n.º 2 (vigor 1900-01-01). An approved request for legislative authorisation is sent to the President of the AR within 3 days. -/
def authorisationRequestSentTimely (days : Nat) : Bool := days ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 177 n.º 4 (vigor 1900-01-01). The legislative authorisation lapses at the end of the legislature, on dissolution of the regional assembly or the AR, or when its period expired unused without a fixed-term extension approved by the AR. -/
def authorisationLapsed (legislatureEnded alramDissolved arDissolved used : Bool)
    (daysElapsed period : Nat) (extension : Option Nat) : Bool :=
  legislatureEnded || alramDissolved || arDissolved ||
    (!used && daysElapsed > period + extension.getD 0)

/-! ## Arts. 180, 182 — Plan and Budget -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 180 n.º 1, 2 (vigor 1900-01-01). Committee opinions are due within 15 days; the competent committee's final opinion within 5 days after that, i.e. by day 20. -/
def budgetOpinionDeadlines : Nat × Nat := (15, 15 + 5)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 182 n.º 1 (vigor 1900-01-01). The general debate of the Plan and Budget lasts at most 3 days. -/
def budgetDebateOk (days : Nat) : Bool := days ≤ 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 182 n.º 3 (vigor 1900-01-01). Time (minutes) of a party before closure: 1 minute per deputy, at least 3 for a single representative and 5 for a parliamentary group. -/
def budgetPartyTime (isGroup : Bool) (deputies : Nat) : Nat :=
  if isGroup then max deputies 5 else max deputies 3

/-- The floors matter for groups of up to 5 deputies, which all get the same 5 minutes. -/
theorem small_groups_equal (n : Nat) (h : n ≤ 5) : budgetPartyTime true n = 5 := by
  simp [budgetPartyTime]; omega

/-- A single representative always gets 3 minutes, three times the per-deputy rate. -/
theorem single_rep_three : budgetPartyTime false 1 = 3 := by decide

end Law.Acts.Resolução_da_Assembleia_Legislativa_da_Região_Autónoma_da_Madeira_17_2007_M.P020
