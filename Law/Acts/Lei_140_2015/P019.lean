import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei n.º 140/2015 (Estatuto da Ordem dos Revisores Oficiais de Contas) — batch 019

Articles formalized:
* `decreto` art. 3 (transitional rules: n.ºs 2, 3, 5, 6, 7).
* `anexo` (Estatuto da OROC): arts. 6-A (n.ºs 1, 3, 4), 13, 16 f), 18 (n.ºs 2, 3), 19, 26 n.º 2 b),
  27 n.º 1, 28 n.º 2, 31 n.º 1 i), 37 n.º 1 c), 38, 39 n.ºs 3–4, 49 n.ºs 2, 3, 5, 50 n.ºs 4–6,
  52 n.ºs 4–5, 53 n.ºs 1–3, 55 n.ºs 1, 2, 4, 57 n.º 1, 60 n.ºs 2–3, 61 n.º 6, 64 n.ºs 2–4,
  65 n.º 2, 71 n.ºs 4, 5, 7, 10.
Triaged: none.

## Modelling choices and readings
* Periods in days are counted in calendar days through `Law.Date.toDays`: an act is on time when
  `act.toDays ≤ trigger.toDays + k` (the trigger day is not counted, the last day is). The statute does
  not say whether the CPA's working-day rule applies to these periods; this is a reading. Art. 6-A
  n.º 3 says "dias úteis" explicitly, so the elapsed number of working days is an input (holidays are
  outside the text).
* Periods in months / years use `addMonths` (same day `n` months later, clamped to the end of the month)
  and a key comparison of dates.
* Entry into force: Lei 140/2015 [decreto] art. 5 n.º 1 — 1 January 2016 (read from the DB).
* Art. 3 n.º 5 (decreto): the time served before and after entry into force until the end of the
  current mandate counts at renewal for the limits of art. 54 of the Estatuto (7 years for the
  responsible partner, n.º 2; 10 years maximum duration in an EIP, n.º 3 — read from the DB). A
  renewal is allowed iff counted time + new mandate stays within the limit (a reading of "limites").
* Art. 13 n.º 1–2: simple majority (more votes for than against) with the president's casting vote in a
  tie. Art. 16 f) "maioria absoluta": read as more than half of the votes cast (abstentions count
  as cast); under this reading the casting vote never decides a tie (`tie_never_absolute`).
* Art. 19 and 27: the assembleia representativa has 45 members (art. 15 n.º 1) and the conselho de
  supervisão 15 voting members (art. 25-A n.º 2), both read from the DB; they are fixed constants here.
* Art. 27 n.º 1 b): the requirement of at least four voting members present is read as attached only to
  meetings requested under b) (the sentence structure); a meeting convened under a) has no quorum here.
* Art. 28 n.º 2: "se faltar menos de um ano" = the end of the mandate is strictly before vacancy + 1
  year. The bastonário's role as president of the conselho diretivo follows art. 30 n.º 2 (vice-president)
  and is not modelled.
* Art. 31 n.º 1 i): times in months; mandate of four years (art. 22 n.º 1, read from the DB).
* Art. 38: OROC's rule is literally Lei 2/2013 art. 21 n.º 5, encoded once as `Ordens.binding`.
* Art. 49 n.º 3: the 3-year window is counted from the first contract under n.º 1 c).
* Art. 52 n.º 4: "falta de resposta no prazo de 30 dias" — direct examination from day 31 after the
  request; an insufficient answer allows it at once.
* Art. 55 n.º 4 a): 5 % in milli-percent (`Law.Rate`, 5000), of voting rights or of capital.
* Art. 65 n.º 2: both notifications must be left unanswered for 20 days (reading of "falta de resposta
  ... a duas notificações"); the ground arises once the 20 days after the second have run out.
* Art. 71 n.º 10: the three months are counted from the effective date of the merger or acquisition
  of n.º 9 (the trigger the article does not name explicitly).

## Theorems (no findings)
* `transition_art77_extra_months`: art. 3 n.º 6 gives six months more than the general n.º 7 period.
* `prior_service_blocks_renewal`: with ≥ 7 years served before 2016 a responsible partner cannot be
  renewed in any EIP at the end of the current mandate.
* `tie_casting_vote_decides`, `tie_never_absolute`, `absolute_imp_simple`.
* `plan_meeting_in_plan_year`: in election years (posse on or after 1 January, art. 20 n.º 4) the plan
  and budget for a year are voted only in that same year.
* `fiscal_opinion_by_march_16`: art. 37 n.º 1 c) + art. 18 n.º 2 — the conselho fiscal opinion is due by
  16 March at the latest.
* `requesters_meet_quorum`, `requested_quorum_below_majority` (art. 27).
* `congress_cadence_implies_once_per_mandate`: art. 31 n.º 1 i) "uma vez no decurso do seu mandato" is
  implied by the three-year cadence for four-year mandates (redundant, not contradictory).
* `oroc_referendum_no_nonmonotone`: the OROC referendum rule inherits the non-monotonicity in "no" votes.
* `acceptance_within_35_days`, `contract_deadline_eq_acceptance` (arts. 50, 53).
* `disciplinary_ground_after_40_days` (art. 65 n.º 2).

## Left out
Art. 3 n.ºs 1 and 4 (decreto: composition of organs and mandates in course unaffected — no condition);
art. 6-A n.ºs 2 and 5 (reasonable period fixed by the Order; annual report); art. 16 other than f)
(competences); art. 18 n.ºs 1 and 4; art. 26 other than n.º 2 b) (competences); art. 31 other than
n.º 1 i); art. 37 other than n.º 1 c); art. 39 n.ºs 1–2; art. 49 n.ºs 1, 4, 6; art. 50 n.ºs 1–3
(designating body, EU conditions, nullity of restrictive clauses — no computable condition); art. 52
n.ºs 2–3; art. 53 n.º 4; art. 55 n.º 3; art. 57 n.º 2; art. 60 n.ºs 1, 4–7; art. 61 n.ºs 1–5
(open-textured duties); art. 64 n.ºs 1, 4 b) and d); art. 65 n.º 1; art. 71 n.ºs 1–3, 6, 8, 9, 11
(independence standards turning on judgment: "terceiro ... objetivo, razoável e informado").
-/

namespace Law.Acts.Lei_140_2015.P019

open Law

/-! ## Calendar helpers -/

/-- `act` is within `k` calendar days after `trigger` (trigger day not counted, last day counted). -/
def withinDays (trigger act : Date) (k : Nat) : Prop := act.toDays ≤ trigger.toDays + k

instance (t a : Date) (k : Nat) : Decidable (withinDays t a k) :=
  inferInstanceAs (Decidable (_ ≤ _))

/-- Same day `n` months later; if that day does not exist, the last day of that month. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let m0 := t.m - 1 + n
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Entry into force of Lei 140/2015 and of the new Estatuto: Lei 140/2015 [decreto] art. 5 n.º 1. -/
def entryIntoForce : Date := ⟨2016, 1, 1⟩

/-! ## Decreto art. 3 — transitional rules -/

/-- Source: Lei 140/2015 [decreto] art. 3 n.º 2 (vigor 1900-01-01). An old OROC regulation still applies
until the new regulation is approved, and only if it does not contradict the new Estatuto. -/
def oldRegulationApplies (newRegulationApproved contradictsEstatuto : Bool) : Bool :=
  !newRegulationApproved && !contradictsEstatuto

/-- Source: Lei 140/2015 [decreto] art. 3 n.º 3 (vigor 1900-01-01). The Order approves its regulations
within 180 days of the entry into force of the law. -/
def regulationsOnTime (approval : Date) : Prop := withinDays entryIntoForce approval 180

theorem regulations_last_day :
    regulationsOnTime ⟨2016, 6, 29⟩ ∧ ¬ regulationsOnTime ⟨2016, 6, 30⟩ := by
  unfold regulationsOnTime; decide

/-- Source: Lei 140/2015 [decreto] art. 3 n.º 6 (vigor 1900-01-01) and n.º 7. Deadline to regularize a
situation contrary to the new Estatuto: 18 months for adapting a mandate in course at entry into force to
art. 77 (non-audit services and fees); otherwise one year (n.º 7, "sem prejuízo" of the previous
numbers). -/
def regularizationDeadline (art77MandateInCourse : Bool) : Date :=
  if art77MandateInCourse then addMonths entryIntoForce 18 else addMonths entryIntoForce 12

/-- Source: Lei 140/2015 [decreto] art. 3 n.º 7 (vigor 1900-01-01). A contrary situation is lawful if
regularized by the deadline (deadline day included). -/
def regularizedOnTime (art77MandateInCourse : Bool) (d : Date) : Prop :=
  d ≤ regularizationDeadline art77MandateInCourse

theorem transition_art77_extra_months :
    regularizationDeadline true = ⟨2017, 7, 1⟩ ∧ regularizationDeadline false = ⟨2017, 1, 1⟩ := by
  decide

/-- Who is subject to the art. 54 limits. -/
inductive Auditor
  | responsiblePartner  -- art. 54 n.º 2: 7 years
  | auditorOrFirm       -- art. 54 n.º 3: maximum duration 10 years
  deriving DecidableEq, Repr

/-- Limits of Lei 140/2015 [anexo] art. 54 n.ºs 2–3 (years), as referred to by decreto art. 3 n.º 5. -/
def art54Limit : Auditor → Nat
  | .responsiblePartner => 7
  | .auditorOrFirm => 10

/-- Source: Lei 140/2015 [decreto] art. 3 n.º 5 (vigor 1900-01-01). At renewal, the time served in the
EIP before entry into force plus the time until the end of the current mandate counts for the art. 54
limits; renewal for `newMandate` years is allowed iff the total stays within the limit. -/
def renewalAllowed (who : Auditor) (yearsBeforeEntry yearsAfterUntilMandateEnd newMandate : Nat) : Prop :=
  yearsBeforeEntry + yearsAfterUntilMandateEnd + newMandate ≤ art54Limit who

theorem prior_service_blocks_renewal (b a n : Nat) (hb : 7 ≤ b) (hn : 1 ≤ n) :
    ¬ renewalAllowed .responsiblePartner b a n := by
  simp only [renewalAllowed, art54Limit]; omega

/-! ## Art. 6-A — recommendations -/

/-- Source: Lei 140/2015 [anexo] art. 6-A n.º 1 (vigor 2022-01-30). Supervision reports may end with
recommendations only when the Order assesses the irregularities as curable. -/
def mayIssueRecommendations (curableInOrdersAssessment : Bool) : Bool := curableInOrdersAssessment

/-- Source: Lei 140/2015 [anexo] art. 6-A n.º 3 (vigor 2022-01-30). The ROC reports how it adopted the
recommendations within 8 working days after the period fixed under n.º 2 has run out. -/
def adoptionReportOnTime (workingDaysAfterPeriod : Nat) : Prop := workingDaysAfterPeriod ≤ 8

/-- Source: Lei 140/2015 [anexo] art. 6-A n.º 4 (vigor 2022-01-30). The Order may decide not to apply
sanctions only if the quality-control recommendations were duly adopted (a power, not a duty). -/
def mayWaiveSanctions (dulyAdopted : Bool) : Bool := dulyAdopted

/-! ## Arts. 13 and 16 f) — deliberations -/

/-- Source: Lei 140/2015 [anexo] art. 13 (vigor 1900-01-01). Simple majority, with the president's casting
vote in a tie (`presidentFor`: the president, or substitute, voted for). -/
def simpleMajority (forV against : Nat) (presidentFor : Bool) : Prop :=
  forV > against ∨ (forV = against ∧ presidentFor = true)

/-- Source: Lei 140/2015 [anexo] art. 16 f) (vigor 2024-03-01). Quotas, fees and emoluments are approved
by the assembleia representativa by absolute majority (read: more than half of the votes cast,
abstentions included). -/
def absoluteMajority (forV against abst : Nat) : Prop := 2 * forV > forV + against + abst

/-- Subject matter of an assembleia representativa vote. -/
inductive ARSubject | quotasFees | other
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 16 f) (vigor 2024-03-01) with art. 13 n.º 1: the express rule of
f) displaces the default simple majority for quotas, fees and emoluments. -/
def arApproves (s : ARSubject) (forV against abst : Nat) (presidentFor : Bool) : Prop :=
  match s with
  | .quotasFees => absoluteMajority forV against abst
  | .other => simpleMajority forV against presidentFor

theorem tie_casting_vote_decides (n : Nat) :
    arApproves .other n n 0 true ∧ ¬ arApproves .other n n 0 false := by
  simp [arApproves, simpleMajority]

theorem tie_never_absolute (n a : Nat) (p : Bool) : ¬ arApproves .quotasFees n n a p := by
  simp [arApproves, absoluteMajority]; omega

theorem absolute_imp_simple (f g a : Nat) (p : Bool) :
    arApproves .quotasFees f g a p → arApproves .other f g a p := by
  simp [arApproves, absoluteMajority, simpleMajority]; omega

/-! ## Art. 18 — ordinary assembleia representativa -/

/-- Source: Lei 140/2015 [anexo] art. 18 n.º 2 (vigor 1900-01-01). The meeting on the report and accounts
of the previous period is held by the end of March of `year`. -/
def accountsMeetingOk (year : Nat) (d : Date) : Prop := d.y = year ∧ d.m ≤ 3

/-- Source: Lei 140/2015 [anexo] art. 18 n.º 3 (vigor 1900-01-01). The plan and budget for `planYear` are
voted in December of the previous year; in case of elections, within the 30 days after taking office. -/
def planMeetingOk (planYear : Nat) (elections : Bool) (posse d : Date) : Prop :=
  if elections then posse ≤ d ∧ withinDays posse d 30
  else d.y + 1 = planYear ∧ d.m = 12

/-- With mandates starting on 1 January of the plan year (art. 20 n.º 4), an election-year plan is voted
in the plan year itself, never before it starts. -/
theorem plan_meeting_in_plan_year (planYear : Nat) (posse d : Date)
    (hp : posse.y = planYear) (hm : d.m ≤ 12) (hd : d.d ≤ 31)
    (h : planMeetingOk planYear true posse d) : planYear ≤ d.y := by
  simp only [planMeetingOk, if_pos] at h
  have h1 : posse.key ≤ d.key := h.1
  simp only [Date.key] at h1
  omega

/-! ## Art. 19 — extraordinary assembleia representativa -/

/-- Members of the assembleia representativa: Lei 140/2015 [anexo] art. 15 n.º 1. -/
def arMembers : Nat := 45

/-- Source: Lei 140/2015 [anexo] art. 19 (vigor 2024-03-01). The president convenes an extraordinary
session: a) when the bastonário or one of the supervision, executive, disciplinary or fiscal councils
deems it necessary; b) at the request of one third of the members or one tenth of the ROCs in full
enjoyment of their rights; c) when the superior interests of the Order so advise (judgment, input). -/
def extraordinarySessionDue (organDeemsNecessary : Bool) (requestingMembers requestingROCs rocsInGoodStanding : Nat)
    (superiorInterests : Bool) : Prop :=
  organDeemsNecessary = true ∨ 3 * requestingMembers ≥ arMembers ∨
    10 * requestingROCs ≥ rocsInGoodStanding ∨ superiorInterests = true

theorem fifteen_members_suffice :
    extraordinarySessionDue false 15 0 1000 false ∧ ¬ extraordinarySessionDue false 14 0 1000 false := by
  simp [extraordinarySessionDue, arMembers]

/-! ## Art. 26 n.º 2 b) — A3ES opinion -/

/-- Source: Lei 140/2015 [anexo] art. 26 n.º 2 b) (vigor 2024-03-01). The binding opinion of the A3ES on
the non-overlap of training matters is issued within 120 days of the request. -/
def a3esOpinionOnTime (request opinion : Date) : Prop := withinDays request opinion 120

/-! ## Art. 27 — meetings of the conselho de supervisão -/

/-- Voting members of the conselho de supervisão: Lei 140/2015 [anexo] art. 25-A n.º 2. -/
def supervisionMembers : Nat := 15

/-- How a meeting of the conselho de supervisão is called. -/
inductive SupervisionCall
  | byPresident (presidentImpeded : Bool) (calledByVicePresident : Bool)
  | onRequest (requesters present : Nat)

/-- Source: Lei 140/2015 [anexo] art. 27 n.º 1 (vigor 2024-03-01). a) convened by the president or, if
impeded, the vice-president; b) at the request of at least one third of the members, held only with at
least four voting members present. -/
def supervisionMeetingValid : SupervisionCall → Prop
  | .byPresident impeded byVP => impeded = byVP
  | .onRequest req present => 3 * req ≥ supervisionMembers ∧ present ≥ 4

theorem requesters_meet_quorum (req : Nat) (h : 3 * req ≥ supervisionMembers) :
    supervisionMeetingValid (.onRequest req req) := by
  simp [supervisionMeetingValid, supervisionMembers] at *; omega

theorem requested_quorum_below_majority :
    supervisionMeetingValid (.onRequest 5 4) ∧ 2 * 4 < supervisionMembers := by
  simp [supervisionMeetingValid, supervisionMembers]

/-! ## Art. 28 — interim bastonário -/

/-- How long the interim exercise lasts. -/
inductive InterimEnd | untilMandateEnd | untilNewElection
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 28 n.º 2 (vigor 1900-01-01). On permanent impediment or vacancy the
president of the mesa acts as bastonário until the end of the mandate if less than one year remains,
otherwise until a new election. -/
def interimEnd (vacancy mandateEnd : Date) : InterimEnd :=
  if mandateEnd < addMonths vacancy 12 then .untilMandateEnd else .untilNewElection

theorem interim_example :
    interimEnd ⟨2027, 1, 2⟩ ⟨2027, 12, 31⟩ = .untilMandateEnd ∧
    interimEnd ⟨2026, 12, 31⟩ ⟨2027, 12, 31⟩ = .untilNewElection := by decide

/-! ## Art. 31 n.º 1 i) — congress -/

/-- Mandate length in months: Lei 140/2015 [anexo] art. 22 n.º 1 (four years). -/
def mandateMonths : Nat := 48

/-- Source: Lei 140/2015 [anexo] art. 31 n.º 1 i) (vigor 2022-01-30). The conselho diretivo holds the
congress at least every three years (`prev`, `next`: consecutive congresses, in months) and once during
its mandate `[start, start + 48)`. -/
def congressOk (prev next start : Nat) : Prop :=
  next ≤ prev + 36 ∧ ∃ c, (c = prev ∨ c = next) ∧ start ≤ c ∧ c < start + mandateMonths

/-- If the last congress before the mandate is followed within 36 months by the next one, that congress
falls inside the four-year mandate: the once-per-mandate clause adds nothing to the cadence. -/
theorem congress_cadence_implies_once_per_mandate (prev next start : Nat)
    (h1 : prev < start) (h2 : start ≤ next) (h3 : next ≤ prev + 36) :
    congressOk prev next start := by
  refine ⟨h3, next, Or.inr rfl, h2, ?_⟩
  simp [mandateMonths]; omega

/-! ## Art. 37 n.º 1 c) — conselho fiscal opinion -/

/-- Source: Lei 140/2015 [anexo] art. 37 n.º 1 c) (vigor 1900-01-01). The report and opinion on the
accounts are presented at least 15 days before the assembleia that approves the accounts. -/
def fiscalOpinionOnTime (opinion assembly : Date) : Prop := opinion.toDays + 15 ≤ assembly.toDays

/-- Combined with art. 18 n.º 2 (accounts meeting by the end of March): the opinion is due by 16 March. -/
theorem fiscal_opinion_by_march_16 (y : Nat) (opinion assembly : Date)
    (ha : assembly.toDays ≤ (⟨y, 3, 31⟩ : Date).toDays) (h : fiscalOpinionOnTime opinion assembly) :
    opinion.toDays ≤ (⟨y, 3, 16⟩ : Date).toDays := by
  have e : (⟨y, 3, 31⟩ : Date).toDays = (⟨y, 3, 16⟩ : Date).toDays + 15 := by
    simp [Date.toDays]
  unfold fiscalOpinionOnTime at h
  omega

/-! ## Arts. 38–39 — internal referendum -/

/-- Source: Lei 140/2015 [anexo] art. 38 n.º 1 (vigor 2024-03-01). A question may go to referendum when
the conselho diretivo deems it sufficiently relevant and the conselho de supervisão gave a favourable
opinion. -/
def referendumAdmissible (directorsDeemRelevant supervisionFavourable : Bool) : Bool :=
  directorsDeemRelevant && supervisionFavourable

/-- Source: Lei 140/2015 [anexo] art. 38 n.º 3 (vigor 2024-03-01). Binding if more than half of the
members take part, or if the proposal obtains more than 66 % with participation above 40 % — the rule of
Lei 2/2013 art. 21 n.º 5 (`Ordens.binding`; `m` members, `v` voters, `y` yes). -/
def orocReferendumBinding (m v y : Nat) : Prop := Law.Profissoes.Ordens.binding m v y

theorem oroc_referendum_no_nonmonotone :
    orocReferendumBinding 100 45 30 ∧ ¬ orocReferendumBinding 100 48 30 :=
  ⟨Law.Profissoes.Ordens.binding_no_nonmonotone.1, Law.Profissoes.Ordens.binding_no_nonmonotone.2.1⟩

/-- Source: Lei 140/2015 [anexo] art. 39 n.ºs 3–4 (vigor 2024-03-01). A proposal to amend a referendum
question is admissible if made in writing to the conselho diretivo during the debate period by identified
subscribers, unless the referendum proposal was subscribed by at least one tenth of the ROCs in good
standing (then it cannot be amended). -/
def amendmentAdmissible (inWriting duringDebate identified : Bool)
    (referendumSubscribers rocsInGoodStanding : Nat) : Prop :=
  inWriting = true ∧ duringDebate = true ∧ identified = true ∧
    ¬ (10 * referendumSubscribers ≥ rocsInGoodStanding)

/-! ## Art. 49 — modes of exercise -/

/-- Modes of art. 49 n.º 1. -/
inductive Mode | individual | partner | underContract
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 49 n.º 2 (vigor 2022-01-30). Exclusive dedication iff not also bound,
by employment or another subordinated link outside the ROC functions, to another entity. -/
def exclusive (subordinatedElsewhere : Bool) : Bool := !subordinatedElsewhere

/-- Source: Lei 140/2015 [anexo] art. 49 n.º 3 (vigor 2022-01-30). Non-exclusive exercise is allowed only
under n.º 1 c), for at most three years from the first contract. -/
def nonExclusiveAllowed (mode : Mode) (firstContract today : Date) : Prop :=
  mode = .underContract ∧ today ≤ addMonths firstContract 36

/-- Source: Lei 140/2015 [anexo] art. 49 n.º 5 (vigor 2022-01-30). Only ROCs in exclusive dedication, and
firms all of whose partners are, may hire ROCs under n.º 1 c). -/
def mayHireUnderContract (isFirm : Bool) (selfExclusive : Bool) (partnersExclusive : List Bool) : Bool :=
  if isFirm then partnersExclusive.all id else selfExclusive

theorem firm_one_nonexclusive_partner_cannot_hire (ps : List Bool) :
    mayHireUnderContract true true (false :: ps) = false := by
  simp [mayHireUnderContract]

/-! ## Arts. 50 and 53 — designation and contract -/

/-- Source: Lei 140/2015 [anexo] art. 50 n.ºs 4–6 (vigor 2022-01-30). The audited entity communicates the
designation within 5 days; the ROC accepts in writing within 30 days of the communication; the
designation produces effects only after express written acceptance. -/
def designationEffective (designation communication acceptance : Date) (writtenExpress : Bool) : Prop :=
  withinDays designation communication 5 ∧ withinDays communication acceptance 30 ∧ writtenExpress = true

theorem acceptance_within_35_days (d c a : Date) (w : Bool) (h : designationEffective d c a w) :
    withinDays d a 35 := by
  unfold designationEffective withinDays at *; omega

/-- Source: Lei 140/2015 [anexo] art. 53 n.º 1 (vigor 2022-01-30). The ROC may audit the accounts only
after a written service contract concluded within the acceptance period of art. 50 n.º 5. -/
def mayAudit (communication contract today : Date) : Prop :=
  withinDays communication contract 30 ∧ contract ≤ today

theorem contract_deadline_eq_acceptance (c k : Date) :
    (∃ t, mayAudit c k t) ↔ withinDays c k 30 := by
  constructor
  · rintro ⟨t, h, _⟩; exact h
  · intro h; exact ⟨k, h, Nat.le_refl _⟩

/-- Source: Lei 140/2015 [anexo] art. 53 n.º 2 (vigor 2022-01-30). Other public-interest functions: written
contract within 15 days of acceptance of the proposal, before any exercise. -/
def otherContractOnTime (proposalAccepted contract : Date) : Prop :=
  withinDays proposalAccepted contract 15

/-- Events of art. 53 n.º 3. -/
inductive AuditEvent | initialDesignation | renewal | changeOfCircumstances | other
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 53 n.º 3 (vigor 2022-01-30). A new audit contract is required at
least at initial designation, renewal and whenever changed circumstances justify new terms. -/
def contractRequired : AuditEvent → Bool
  | .other => false
  | _ => true

/-! ## Art. 52 — information from third parties -/

/-- Source: Lei 140/2015 [anexo] art. 52 n.º 4 (vigor 1900-01-01). With no answer within 30 days, or an
insufficient one, the ROC may examine directly the books of the requested entity, limited to the elements
requested. -/
def directExamAllowed (request today : Date) (answered insufficient onlyRequestedElements : Bool) : Prop :=
  ((answered = false ∧ ¬ withinDays request today 30) ∨ insufficient = true) ∧ onlyRequestedElements = true

/-- Source: Lei 140/2015 [anexo] art. 52 n.º 5 (vigor 1900-01-01). If the direct examination is hindered,
the ROC may ask in writing for the information through the competent entity. -/
def mayAskCompetentEntity (directExamAllowedNow hindered : Bool) : Bool := directExamAllowedNow && hindered

/-! ## Arts. 55, 57 — communications -/

/-- Source: Lei 140/2015 [anexo] art. 55 n.ºs 1–2 (vigor 2022-01-30). The entity communicates a new
public-interest contract to the Order within 30 days of its conclusion; a termination by the entity is
communicated by both to the Order and the CMVM within 30 days, with reasons. -/
def entityCommunicationOnTime (event communication : Date) : Prop := withinDays event communication 30

/-- Who may sue for removal with just cause of the auditor of an EIP. -/
inductive Claimant
  | shareholders (votingRights capital : Rate)
  | supervisoryOrgan
  | cmvm
  | other

/-- Source: Lei 140/2015 [anexo] art. 55 n.º 4 (vigor 2022-01-30). Standing to seek the removal with just
cause of the auditor of an EIP: shareholders with ≥ 5 % of voting rights or capital, the supervisory organ
of the audited entity, the CMVM. -/
def hasStanding (isEIP : Bool) : Claimant → Prop
  | .shareholders v c => isEIP = true ∧ (v ≥ 5000 ∨ c ≥ 5000)
  | .supervisoryOrgan => isEIP = true
  | .cmvm => isEIP = true
  | .other => False

/-- Source: Lei 140/2015 [anexo] art. 57 n.º 1 (vigor 1900-01-01). The ROC communicates to the Order the
start and end of each public-interest contract within 30 days. -/
def rocCommunicationOnTime (event communication : Date) : Prop := withinDays event communication 30

/-! ## Art. 60 — professional card -/

/-- Kind of suspension or cancellation. -/
inductive Cancellation | voluntary | compulsoryByDecision | otherCase
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 60 n.ºs 2–3 (vigor 1900-01-01). Voluntary: the card is returned
before the request is appreciated (deadline = the appreciation itself). Compulsory: within 8 days of the
notification of the final decision; other cases: within 8 days of the notification by registered letter
with acknowledgement of receipt. `trigger` is the relevant notification (or the appreciation date). -/
def cardReturnedOnTime : Cancellation → Date → Date → Prop
  | .voluntary, appreciation, returned => returned.toDays < appreciation.toDays
  | _, notification, returned => withinDays notification returned 8

/-! ## Arts. 61, 64, 65 — duties -/

/-- Source: Lei 140/2015 [anexo] art. 61 n.º 6 (vigor 1900-01-01). Information made available to clients
under n.º 5 is kept for five years. -/
def mustStillKeep (madeAvailable today : Date) : Prop := today ≤ addMonths madeAvailable 60

/-- Kind of address given as professional domicile. -/
inductive Address | physical | poBox | email | other
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 64 n.ºs 2–3 (vigor 1900-01-01). The professional domicile may not be a
PO box, postal box, e-mail address or equivalent; changes are communicated within 30 days. -/
def domicileValid : Address → Bool
  | .physical => true
  | _ => false

def domicileChangeOnTime (change communication : Date) : Prop := withinDays change communication 30

/-- Channels for communications between the Order and the ROC. -/
inductive Channel | electronicOneStop | deliveryPostFaxEmail | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 64 n.º 4 a) and c) (vigor 1900-01-01). Communications go through the
Order's electronic one-stop shop, except in disciplinary procedures; when the platform is unavailable or
the person lacks the means, delivery, registered post, fax or e-mail may be used. -/
def channelAllowed (disciplinary platformUnavailable noMeans : Bool) : Channel → Bool
  | .electronicOneStop => !disciplinary
  | .deliveryPostFaxEmail => !disciplinary && (platformUnavailable || noMeans)
  | .ordinary => disciplinary

/-- Source: Lei 140/2015 [anexo] art. 65 n.º 2 (vigor 1900-01-01). Failure to answer within 20 days two
registered notifications at least 20 days apart is ground to open disciplinary proceedings. -/
def disciplinaryGround (n1 n2 today : Date) (answeredEither : Bool) : Prop :=
  n1.toDays + 20 ≤ n2.toDays ∧ ¬ withinDays n2 today 20 ∧ answeredEither = false

theorem disciplinary_ground_after_40_days (n1 n2 t : Date) (a : Bool)
    (h : disciplinaryGround n1 n2 t a) : t.toDays > n1.toDays + 40 := by
  unfold disciplinaryGround withinDays at h; omega

/-! ## Art. 71 — independence -/

/-- Relations relevant to art. 71 n.º 5. -/
inductive Relation
  | spouseOrPartner
  | dependentDescendant
  | cohabitingRelative (monthsCohabiting : Nat)
  | controlledEntity
  | none

/-- Source: Lei 140/2015 [anexo] art. 71 n.º 5 (vigor 2022-01-30). Closely related persons: spouse or de
facto partner, dependent descendants, relatives cohabiting for more than one year, and entities directly
or indirectly controlled, set up for their benefit or managed by the person. -/
def closelyRelated : Relation → Bool
  | .spouseOrPartner => true
  | .dependentDescendant => true
  | .cohabitingRelative m => decide (m > 12)
  | .controlledEntity => true
  | .none => false

/-- How an interest in instruments of an audited entity is held. -/
inductive Holding | direct | viaDiversifiedCIU | viaOtherIndirect
  deriving DecidableEq, Repr

/-- Source: Lei 140/2015 [anexo] art. 71 n.º 4 (vigor 2022-01-30). The persons covered may not hold a
material and direct economic interest in instruments of an audited entity in their field, except
interests held indirectly through diversified collective investment undertakings. -/
def holdingProhibited (covered materialDirect : Bool) (h : Holding) : Bool :=
  covered && materialDirect && h != .viaDiversifiedCIU

/-- Source: Lei 140/2015 [anexo] art. 71 n.º 7 (vigor 2022-01-30). A covered person may not take part in or
influence the audit if they hold instruments of the audited entity (other than via harmonised CIUs), hold
conflicting instruments of an associated entity, or had a conflicting relationship with it during the
period of n.º 1. -/
def barredFromAudit (holdsAuditedOutsideCIU holdsAssociatedConflicting hadConflictingRelation : Bool) : Bool :=
  holdsAuditedOutsideCIU || holdsAssociatedConflicting || hadConflictingRelation

/-- Source: Lei 140/2015 [anexo] art. 71 n.º 10 (vigor 2022-01-30). Interests or relations that compromise
independence after a merger or acquisition (n.º 9) are terminated within three months (counted from the
effective date of the operation, a reading). -/
def independenceRestoredOnTime (effectiveDate termination : Date) : Prop :=
  termination ≤ addMonths effectiveDate 3

theorem cohabitation_one_year_not_enough :
    closelyRelated (.cohabitingRelative 12) = false ∧ closelyRelated (.cohabitingRelative 13) = true := by
  decide

end Law.Acts.Lei_140_2015.P019
