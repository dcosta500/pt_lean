import Law.Common

/-!
# Resolução ALRAM 17/2007/M batch 021 — Rules of Procedure of the Madeira Legislative Assembly:
Plan and Budget (especialidade), Conta da Região, Government Programme, confidence and censure
motions, questions, requests, petitions, inquiries, constitutional review, regional referendum,
urgency, legal opinions and amendment of the Regimento

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 184: forum of the especialidade vote on the Plan/Budget (Plenário for tax creation,
  extinction and loans; Plenário for fiscal-regime matters on a request of one tenth of the deputies
  in office; Plenário on avocação; otherwise the competent commission) (`especialidadeForum`).
* art. 185: amendments filed up to the generalidade vote; commission vote within the 10 days after
  the generalidade debate closes (`amendmentTimely`, `commissionVoteTimely`).
* art. 188: Conta da Região approved by 30 June of the 2.º subsequent year; debate scheduled within
  30 days of the commission's parecer (`contaDeadline`, `contaDebateScheduledTimely`).
* art. 189: Government Programme debate: mandatory convocation outside effective functioning, at most
  three consecutive meeting days, last one only for closing (`programmeDebateOk`).
* art. 194: confidence-motion debate ≤ 3 days; Government time ≤ the largest group's time.
* art. 198: censure debate starts on the 8.º parliamentary day after presentation, ≤ 3 days; first
  signatory ≤ 30 minutes (`censureDebateOk`).
* art. 199: vote in the same meeting (half-hour interval on request), absolute majority of the
  deputies in office to approve; rejected/withdrawn motion bars its signatories for the session.
* art. 200: questions filed ≥ 8 days before the meeting, sent to the Government ≥ 5 days before,
  meeting within 30 days of the request (`questionsTimeline`).
* art. 205: publication in January, April and July of requests unanswered for more than 3 months.
* art. 212: petition examined within 60 days of receipt.
* art. 218: initiative of inquiries (one fifth of the deputies in office, groups, commissions,
  President of the Government); mandatory constitution on one fifth, limited to one per deputy and
  per session (`inquiryMandatory`).
* art. 219: Assembly decides by the 15.º day after publication / distribution.
* art. 223: report put on the agenda within 30 days of its publication.
* art. 226: debate on a constitutional-review resolution at most two days.
* art. 227: resolution sent to the Tribunal Constitucional within three days.
* art. 233: referendum project: commission report in 60 days, extendable.
* art. 238: supplementary urgency procedure: 5-day commission exam, global time budgets
  (1 min per deputy + 2 per group; 2 min per single-deputy party; Government = largest group),
  half for especialidade, 2 days for final drafting (`urgencyGeneralidadeSeconds`).
* art. 240: initiative of a legal-opinion request (one tenth, groups, commissions, President of the
  Government).
* art. 241: Assembly decides by the 20.º day after distribution.
* art. 246: amendment of the Regimento: debate within 20 days of the parecer, approval by absolute
  majority of the deputies present.

## Modelling choices
* Day periods are counted as natural numbers of days from the trigger the article names; the text
  does not say whether they are calendar or working days (art. 198 says "dia parlamentar"). The
  only absolute date (art. 188) is a `Law.Date`.
* "Um quinto / um décimo dos deputados em efectividade de funções" is read as
  `5 · subscribers ≥ inOffice` / `10 · subscribers ≥ inOffice`; "maioria absoluta" as
  `2 · votes > base`.
* Time budgets in art. 238 are kept in seconds so that "metade" (n.º 5) is exact.
* Judgement calls (avocação, whether the Assembly "nada determinar", whether the Conferência
  "dispuser diversamente", the President's extension in art. 233) are `Bool` inputs.

## Notes (not findings)
* art. 238 n.º 2 appears twice in the DB text ("salvo quanto a" / "salvo quando a"): the 2009
  amendment's corrected wording printed next to the old one. DB artefact; both say the same thing.
* art. 238 n.º 1 has only an alínea a) in the DB text.
* art. 205 publishes in January, April and July but not October, so the gap between publications is
  three months twice and six months once (July → January) (`requestsPublication_gap`). A drafting
  choice, not an inconsistency.
* art. 199 n.º 3 (absolute majority of deputies *in office*) and art. 246 n.º 5 (absolute majority
  of deputies *present*) use different bases; `regimentoMajority_weaker` shows the latter is never
  harder to reach.
* Any group strong enough to start an inquiry (1/5, art. 218) can also request a legal opinion
  (1/10, art. 240) (`inquiry_implies_opinion`).
* Cross-references (arts. 33, 35, 59 and 62 of the Estatuto, 67, 89, 91, 92, 127, 132) are not read;
  they only identify the meeting or exception and are taken as inputs.

## Left out
* arts. 184 n.os 4–5, 188 n.os 2 and 4, 194 n.º 2–3, 219 n.º 2, 223 n.os 2–4, 226 n.º 1 and 3,
  241 n.os 2–4, 246 n.os 1–3 and 6: organisational (who speaks, publication, which commission).
* art. 198 n.º 4 refers to the confidence-motion times, which are not in this batch.
-/

namespace Law.Acts.Resolução_da_Assembleia_Legislativa_da_Região_Autónoma_da_Madeira_17_2007_M.P021

/-! ### Shared fraction / majority helpers -/

/-- At least one fifth of `base`. -/
def atLeastFifth (subs base : Nat) : Bool := base ≤ 5 * subs
/-- At least one tenth of `base`. -/
def atLeastTenth (subs base : Nat) : Bool := base ≤ 10 * subs
/-- Absolute majority of `base`. -/
def absMajority (votes base : Nat) : Bool := base < 2 * votes

/-! ### Art. 184 — especialidade forum -/

/-- Matters of the Plan and Budget proposals for the especialidade stage. -/
inductive Matter
  | taxCreation      -- n.º 1 a): creation, incidence, rates, exemptions, guarantees
  | taxExtinction    -- n.º 1 b)
  | financing        -- n.º 1 c): loans and other financing
  | otherFiscal      -- other matters of the fiscal regime (n.º 2)
  | other            -- everything else
  deriving DecidableEq, Repr

inductive Forum | plenario | comissao
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 184 n.º 1-3 (vigor 1900-01-01). Plenário for n.º 1 matters, fiscal matters requested by 1/10 of deputies in office, and avocated matters; otherwise the competent commission. -/
def especialidadeForum (m : Matter) (requesters inOffice : Nat) (avocated : Bool) : Forum :=
  match m with
  | .taxCreation | .taxExtinction | .financing => .plenario
  | .otherFiscal =>
      if atLeastTenth requesters inOffice || avocated then .plenario else .comissao
  | .other => if avocated then .plenario else .comissao

/-- Tax creation, extinction and financing are always voted in Plenário, whatever the requests. -/
theorem core_matters_plenario (m : Matter) (r n : Nat) (a : Bool)
    (h : m = .taxCreation ∨ m = .taxExtinction ∨ m = .financing) :
    especialidadeForum m r n a = .plenario := by
  rcases h with h | h | h <;> subst h <;> rfl

/-- The one-tenth request only helps fiscal-regime matters: a non-fiscal matter goes to Plenário
only by avocação. -/
theorem other_needs_avocacao (r n : Nat) :
    especialidadeForum .other r n false = .comissao := rfl

/-! ### Art. 185 — especialidade deadlines -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 185 n.º 1 (vigor 1900-01-01). An amendment is timely if filed no later than the generalidade vote (day indices). -/
def amendmentTimely (filedDay generalidadeVoteDay : Nat) : Bool := filedDay ≤ generalidadeVoteDay

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 185 n.º 2 (vigor 1900-01-01). Commission discusses and votes in the 10 days after the generalidade debate closes. -/
def commissionVoteTimely (debateClosedDay voteDay : Nat) : Bool :=
  debateClosedDay < voteDay && voteDay ≤ debateClosedDay + 10

/-! ### Art. 188 — Conta da Região -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 188 n.º 1 (vigor 1900-01-01). The Conta of year `y` is approved by 30 June of the 2.º subsequent year. -/
def contaDeadline (y : Nat) : Date := ⟨y + 2, 6, 30⟩

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 188 n.º 3 (vigor 1900-01-01). The President schedules the debate within 30 days of receiving the parecer. -/
def contaDebateScheduledTimely (parecerReceived scheduledOn : Date) : Bool :=
  decide (scheduledOn ≤ parecerReceived.addDays 30)

/-- The approval deadline always falls in the 2.º year after the account year, mid-year. -/
theorem contaDeadline_valid (y : Nat) : (contaDeadline y).valid = true := by
  simp [contaDeadline, Date.valid, Date.daysInMonth]

/-! ### Art. 189 — Government Programme debate -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 189 n.º 2 (vigor 1900-01-01). Convocation by the President is mandatory when the Assembly is not in effective functioning. -/
def programmeConvocationMandatory (inEffectiveFunctioning : Bool) : Bool := !inEffectiveFunctioning

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 189 n.º 3 (vigor 1900-01-01). Debate days (consecutive), each tagged whether it is closing-only; at most three, the last one exclusively the closing. -/
def programmeDebateOk (closingOnly : List Bool) : Bool :=
  closingOnly.length ≥ 1 && closingOnly.length ≤ 3 && closingOnly.getLast? == some true

/-! ### Art. 194 — confidence-motion debate -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 194 n.º 1, 4 (vigor 1900-01-01). At most three days; Government time ≤ the time of the largest group (group times in minutes). -/
def confidenceDebateOk (days govTime : Nat) (groupTimes : List Nat) : Bool :=
  days ≤ 3 && govTime ≤ groupTimes.foldl max 0

/-! ### Arts. 198–199 — censure motion -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 198 n.º 1-2 (vigor 1900-01-01). Debate starts on the 8.º parliamentary day after presentation, lasts ≤ 3 days; first signatory speaks ≤ 30 minutes (opening and closing). -/
def censureDebateOk (presentationPDay startPDay days openMin closeMin : Nat) : Bool :=
  startPDay == presentationPDay + 8 && days ≤ 3 && openMin ≤ 30 && closeMin ≤ 30

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 199 n.º 1 (vigor 1900-01-01). Minutes of interval before the vote: thirty if any group or party asks, else none (same meeting). -/
def censureVoteInterval (intervalRequested : Bool) : Nat := if intervalRequested then 30 else 0

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 199 n.º 3 (vigor 1900-01-01). Approved by absolute majority of deputies in office; then communicated to the Representante da República. -/
def censureApproved (votesFor inOffice : Nat) : Bool := absMajority votesFor inOffice

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 199 n.º 2 (vigor 1900-01-01). Signatories of a rejected or withdrawn motion may not present another in the same session. -/
def mayPresentCensure (signedFailedThisSession : Bool) : Bool := !signedFailedThisSession

/-! ### Art. 200 — questions to the Government -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 200 n.º 1, 3, 4 (vigor 1900-01-01). Day indices: questions filed ≥ 8 days before the meeting, sent ≥ 5 days before it, meeting within 30 days of the request. -/
def questionsTimeline (requestDay filedDay sentDay meetingDay : Nat) : Bool :=
  filedDay + 8 ≤ meetingDay && sentDay + 5 ≤ meetingDay && filedDay ≤ sentDay &&
  requestDay ≤ meetingDay && meetingDay ≤ requestDay + 30

/-- The Mesa always has at least three days between the filing deadline and the sending deadline:
a question filed on the last allowed day can still be sent on time. -/
theorem questions_window (m : Nat) (h : 8 ≤ m) :
    questionsTimeline (m - 8) (m - 8) (m - 5) m = true := by
  simp [questionsTimeline]; omega

/-! ### Art. 205 — unanswered requests -/

/-- `p` shifted three months, same day (clamping is unnecessary for ordering by `key`). -/
def plusThreeMonths (p : Date) : Date :=
  if p.m ≤ 9 then ⟨p.y, p.m + 3, p.d⟩ else ⟨p.y + 1, p.m - 9, p.d⟩

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 205 (vigor 1900-01-01). In January, April or July, a request presented more than three months ago and not answered is published. -/
def requestPublished (presented pub : Date) (answered : Bool) : Bool :=
  (pub.m == 1 || pub.m == 4 || pub.m == 7) && !answered && decide (plusThreeMonths presented < pub)

/-- Publication months of art. 205. -/
def publicationMonths : List Nat := [1, 4, 7]

/-- Gaps between consecutive publication months (cyclic): 3, 3 and 6 months. -/
theorem requestsPublication_gap :
    (publicationMonths.zip (publicationMonths.tail ++ [13])).map (fun (a, b) => b - a) = [3, 3, 6] := by
  decide

/-! ### Arts. 212, 219, 223, 227, 233, 241 — plain deadlines -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 212 (vigor 1900-01-01). Petition examined within 60 days of receipt. -/
def petitionExamTimely (receivedDay examDay : Nat) : Bool := examDay ≤ receivedDay + 60

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 219 n.º 1 (vigor 1900-01-01). Assembly decides on an inquiry request by the 15.º day after publication or distribution. -/
def inquiryDecisionTimely (publishedDay decisionDay : Nat) : Bool := decisionDay ≤ publishedDay + 15

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 223 n.º 1 (vigor 1900-01-01). Inquiry report placed on the agenda within 30 days of its publication. -/
def inquiryReportAgendaTimely (publishedDay agendaDay : Nat) : Bool := agendaDay ≤ publishedDay + 30

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 226 n.º 2 (vigor 1900-01-01). Plenary debate on a constitutional-review project lasts at most two days. -/
def reviewDebateOk (days : Nat) : Bool := days ≤ 2

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 227 (vigor 1900-01-01). The resolution is sent to the Tribunal Constitucional within three days. -/
def reviewSentTimely (approvedDay sentDay : Nat) : Bool := sentDay ≤ approvedDay + 3

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 233 (vigor 1900-01-01). Commission report on a referendum project within 60 days, extendable (`extension` days granted). -/
def referendumReportDeadline (receivedDay extension : Nat) (extended : Bool) : Nat :=
  receivedDay + 60 + (if extended then extension else 0)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 241 n.º 1 (vigor 2009-01-16). Assembly decides a legal-opinion request by the 20.º day after distribution. -/
def opinionDecisionTimely (distributedDay decisionDay : Nat) : Bool := decisionDay ≤ distributedDay + 20

/-! ### Art. 218 / 240 — initiative -/

inductive Initiator
  | deputies (subscribers : Nat)
  | parliamentaryGroup
  | specializedCommission
  | presidentOfGovernment
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 218 n.º 1 (vigor 1900-01-01). Who may initiate an inquiry. -/
def mayInitiateInquiry (i : Initiator) (inOffice : Nat) : Bool :=
  match i with
  | .deputies s => atLeastFifth s inOffice
  | _ => true

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 218 n.º 2 (vigor 1900-01-01). Constitution is mandatory when one fifth of deputies in office request it, each subscriber having not yet used their one mandatory request this session (list: prior uses per subscriber). -/
def inquiryMandatory (priorUses : List Nat) (inOffice : Nat) : Bool :=
  atLeastFifth priorUses.length inOffice && priorUses.all (· == 0)

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 240 (vigor 1900-01-01). Who may request a legal opinion. -/
def mayRequestOpinion (i : Initiator) (inOffice : Nat) : Bool :=
  match i with
  | .deputies s => atLeastTenth s inOffice
  | _ => true

/-- Anyone who may start an inquiry may also request a legal opinion. -/
theorem inquiry_implies_opinion (i : Initiator) (n : Nat) (h : mayInitiateInquiry i n = true) :
    mayRequestOpinion i n = true := by
  cases i <;> simp_all [mayInitiateInquiry, mayRequestOpinion, atLeastFifth, atLeastTenth] <;> omega

/-- With 47 deputies in office (an example size), 10 subscribers suffice for an inquiry and
5 for a legal opinion, but 9 do not suffice for an inquiry. -/
example : mayInitiateInquiry (.deputies 10) 47 = true ∧ mayInitiateInquiry (.deputies 9) 47 = false ∧
    mayRequestOpinion (.deputies 5) 47 = true := by decide

/-! ### Art. 238 — urgency procedure -/

/-- Speakers in the urgency generalidade debate. -/
inductive Speaker
  | group (deputies : Nat)
  | singleDeputyParty
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 238 n.º 2 a)-b) (vigor 2009-01-16). Global generalidade time in seconds: 1 min per deputy + 2 min per group; 2 min per single-deputy party. -/
def urgencyGeneralidadeSeconds : Speaker → Nat
  | .group k => 60 * k + 120
  | .singleDeputyParty => 120

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 238 n.º 2 c) (vigor 2009-01-16). Government time equals that of the most representative group (group sizes given). -/
def urgencyGovSeconds (groupSizes : List Nat) : Nat :=
  urgencyGeneralidadeSeconds (.group (groupSizes.foldl max 0))

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 238 n.º 5 (vigor 2009-01-16). Especialidade time is half the generalidade time. -/
def urgencyEspecialidadeSeconds (s : Speaker) : Nat := urgencyGeneralidadeSeconds s / 2

/-- Urgency procedure deadlines, applicable when the Assembly determines nothing else. -/
structure UrgencyDeadlines where
  commissionExamDays : Nat
  finalDraftingDays : Nat
  deriving DecidableEq, Repr

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 238 n.º 1 a), 6 (vigor 2009-01-16). Default: 5 days for the commission exam and 2 days for final drafting, unless the Assembly determined otherwise. -/
def urgencyDeadlines (assemblyDetermined : Option UrgencyDeadlines) : UrgencyDeadlines :=
  assemblyDetermined.getD ⟨5, 2⟩

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 238 n.º 3-4 (vigor 2009-01-16). An article is discussed in especialidade only if an amendment to it was filed before the especialidade discussion began. -/
def urgencyArticleDiscussed (amendmentDays : List Nat) (especialidadeStart : Nat) : Bool :=
  amendmentDays.any (· ≤ especialidadeStart)

/-- Halving is exact in seconds: every budget is a whole number of minutes, so its half is a whole
number of half-minutes. -/
theorem urgency_half_exact (s : Speaker) :
    2 * urgencyEspecialidadeSeconds s = urgencyGeneralidadeSeconds s := by
  cases s <;> simp [urgencyEspecialidadeSeconds, urgencyGeneralidadeSeconds] <;> omega

/-- A group always gets strictly more time than a single-deputy party (≥ 3 vs 2 minutes). -/
theorem urgency_group_gt_single (k : Nat) (h : 1 ≤ k) :
    urgencyGeneralidadeSeconds .singleDeputyParty < urgencyGeneralidadeSeconds (.group k) := by
  simp [urgencyGeneralidadeSeconds]; omega

/-! ### Art. 246 — amendment of the Regimento -/

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 246 n.º 4 (vigor 1900-01-01). Discussion scheduled within the 20 days after the parecer is received. -/
def regimentoDiscussionTimely (parecerDay meetingDay : Nat) : Bool :=
  parecerDay < meetingDay && meetingDay ≤ parecerDay + 20

/-- Source: Resolução da Assembleia Legislativa da Região Autónoma da Madeira 17/2007/M [corpo] art. 246 n.º 5 (vigor 1900-01-01). Amendment approved by absolute majority of deputies present. -/
def regimentoAmendmentApproved (votesFor present : Nat) : Bool := absMajority votesFor present

/-- Since the deputies present never exceed those in office, a vote that would carry a censure
motion (art. 199 n.º 3) always carries a Regimento amendment (art. 246 n.º 5); the converse fails. -/
theorem regimentoMajority_weaker (v present inOffice : Nat) (h : present ≤ inOffice)
    (hc : censureApproved v inOffice = true) : regimentoAmendmentApproved v present = true := by
  simp [censureApproved, regimentoAmendmentApproved, absMajority] at *; omega

example : regimentoAmendmentApproved 16 30 = true ∧ censureApproved 16 47 = false := by decide

end Law.Acts.Resolução_da_Assembleia_Legislativa_da_Região_Autónoma_da_Madeira_17_2007_M.P021
