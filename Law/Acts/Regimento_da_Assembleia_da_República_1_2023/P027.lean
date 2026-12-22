import Law.Common
import Law.Majorias.Votes

/-!
# Regimento da Assembleia da República 1/2023 [anexo], arts. 169 – 225 (regional agenda right, states of
# exception and war debates, apreciação of decretos-leis, treaties, budget procedure, programme of the
# Government, confidence and censure motions, debates with the Government)

## Articles formalized
* 169 (regional assemblies: two propostas per session, communication by day 15 for the following month,
  same-day vote request precluding art. 146, 30-day especialidade / final vote deadline).
* 170 (regional representatives in committee: 8-day minimum notice).
* 179, 183 (debates on the confirmation / application of a state of exception: one day; 15 days after the end
  of the state; art. 175 n.º 3 early closure applied "com as necessárias adaptações").
* 185, 188 (war and peace debates: one day, PM opening / closing ≤ 1 hour each, one Deputy per group, early
  closure once one Deputy of each party has spoken).
* 189 (apreciação of decretos-leis: 10 Deputies, 30 days after publication not counting suspension periods,
  contents of the request).
* 199 (treaty opinion in committee: 30 days unless another period is set).
* 203 (reapreciação of a treaty norm: 2/3 of present > absolute majority em efetividade, imported from
  `Law.Majorias.Votes.qualified`; meeting from the 15th day after the PR's message; initiative of the PAR or
  1/10 of the Deputies; speakers).
* 206 (budget / GOP / Conta Geral deadlines table, triggers of n.º 4, joint meeting of n.º 6).
* 210, 211, 211-A, 212 (State Budget: 2–3 days generalidade debate; ≤ 30 days especialidade with the
  minister-hearing time grid; ≤ 5 days Plenary especialidade debate; avocação exemption up to the anexo ii
  limit; 15 days for the final text).
* 214, 216, 217 (programme of the Government: ≤ 3 consecutive days; 48-hour start on request; rejection by
  absolute majority em efetividade, ≤ 1 hour interval, communication to the PR).
* 219, 220 (confidence motion: ≤ 3 days, withdrawal until end of debate, vote after a one-hour interval if
  requested, communication if not approved).
* 221, 222 (censure motion: 1/4 of Deputies em efetividade or a group; debate from the 3rd parliamentary day,
  ≤ 3 days; a withdrawn motion's debate counts as one of the group's CRP art. 180 n.º 2 d) debates).
* 224-A, 224-B, 225 (fortnightly debate with the PM, monthly sectoral debates with ministers, European
  debates: initial speech ≤ 10 minutes, intervention splitting by global time, order rules, reply-time
  equality, 24-hour notice, exclusions, minister calendar constraints).

## Modelling choices and readings
* Days are `Nat` day numbers, hours `Nat` hour numbers, speaking times `Nat` seconds. "nos N dias
  subsequentes" / "no prazo de N dias" = `≤ start + N`; "com a antecedência mínima de N dias" =
  `notice + N ≤ meeting`; "a partir do décimo quinto dia posterior" = `≥ reception + 15`.
* Art. 169 n.º 2: a communication after day 15 is read as taking effect in the month after next. The
  phrase "em conformidade com o artigo 59.º" subordinates this to art. 59 n.º 1 (agenda fixed ≥ 15 days ahead,
  read in this session): `feb15_misses_march1` shows that a communication on 15 February (non-leap year) cannot
  reach 1 March under art. 59 n.º 1. Note, not a finding: the article itself defers to art. 59.
* Art. 189 n.º 1: suspension periods are a `Nat → Bool` predicate; the 30 days count only non-suspended days
  after publication. Filing on the publication day is accepted (`p ≤ d`).
* Art. 185 n.º 2 "tem direito a intervir um Deputado de cada grupo parlamentar" is read as the whole
  speaking entitlement of Deputies in that debate (one per group, none for a party without a group,
  art. 10 n.º 1 a) aside); see the finding below.
* Art. 206 n.º 6 "no prazo previsto nos n.ºs 1 e 3": the joint meeting must fall within both periods for the
  OE, i.e. by delivery + 8 (n.º 1 b) is the shorter one).
* Art. 210 n.º 1 "Terminado o prazo de apreciação pelas comissões parlamentares permanentes": the end of that
  period is an input (the article does not say whether it is the 8 days of art. 206 n.º 1 b) or the 10 days
  of n.º 2 b)). Art. 212 n.º 2 gives no trigger for its 15 days: the start is an input.
* Art. 211 n.º 7: the per-Deputy allocation in the third round is the Mesa's; it is modelled as constraints
  (≤ 2 minutes each, total ≤ 80 minutes). With n.º 9 (minister's time = Deputies' time) the round fits exactly
  in the 160 minutes of n.º 3 d) (`third_round_within_160`, `third_round_full_is_160`).
* Art. 211-A n.º 5: the anexo ii grid is not in this batch; the per-party limit is an input.
* Art. 217 n.º 2 says "após o intervalo máximo de uma hora", art. 220 n.º 1 "após intervalo de uma hora".
  Read literally, 217 allows any time up to one hour, 220 requires the full hour; the readings meet only at
  exactly one hour (`interval_217_220_meet_only_at_60`). Note, not a finding (different motions).
* Confidence-motion approval is an input (the majority rule is not in these articles).
* Art. 222 n.º 5 (with CRP art. 180 n.º 2 d), read in this session: two interpellation debates per group per
  session): a withdrawn censure motion's debate is charged to the group's two debates
  (`two_withdrawn_censures_exhaust`). A motion presented by 1/4 of the Deputies (art. 221) without a group has
  no group to charge; left as a note.
* Art. 224-B n.º 9 "não podendo o mesmo ministro ser indicado para comparecer na mesma sessão legislativa" is
  read as "more than once in the same session" (the literal reading would bar every minister). Under that
  reading the clause "nem em dois debates consecutivos" bites only across a session boundary
  (`consecutive_clause_bites_across_sessions`).
* Art. 224-A n.º 10 d) (fortnight after confidence / censure debates) has no counterpart in 224-B n.º 10
  (`censure_fortnight_pm_no_minister_yes`); every minister-debate exclusion is a PM-debate exclusion
  (`minister_exclusions_subset`). Note, not a finding.

## Findings
* `art185_no_closure_if_ungrouped_party_counts_but_cannot_speak` (depends on the reading): art.
  185 n.º 3 allows early closure «logo que um Deputado de cada partido tenha intervindo», but n.º 2
  gives the right to speak to «um Deputado de cada grupo parlamentar». Art. 175, whose n.º 3 has the
  same wording, avoids the question because its n.º 2 grid assures «a intervenção de todos os
  partidos»; art. 185 has no such clause. Art. 188 applies art. 185 to the confirmation debate.
  - If «cada partido» is every party that sits and n.º 2 is the full list of the Deputies who may
    speak, a party with a single Deputy (no group) never has a speaker, and the condition of n.º 3
    cannot be met while such a party sits.
  - If «cada partido» is only the parties that may speak under n.º 2, the condition is met once each
    group has spoken (`art185_closure_reachable_groups_only` shows it when only groups count).
  - If n.º 2 is not the full list, art. 10 n.º 1 a) gives the single Deputy of a party the right to
    speak «Nos debates das matérias de prioridade absoluta referidas no n.º 2 do artigo 60.º», and
    a) of that n.º 2 is the «Autorização ao Presidente da República para declarar a guerra e fazer a
    paz». The condition can then be met too. Paragraph a) names the authorization, not the
    confirmation of art. 188. No definition encodes this reading.

## Left out
Purely procedural parts with no decidable condition: art. 170 n.º 3 (PAR informs the regional assembly),
art. 199 n.º 2 (closed-door request), art. 203 n.ºs 2, 5, 6, art. 206 n.º 5, art. 210 n.º 2, art. 211 n.ºs 1
(organisation), 2, 4, 8, art. 211-A n.ºs 2 – 4, art. 214 n.ºs 1 – 2, art. 216 n.ºs 2, 4, art. 219 n.ºs 2 – 3,
art. 222 n.ºs 2 – 4, art. 224-B n.ºs 2, 8, art. 225 n.º 1 (beyond the encoded flags).
-/

namespace Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P027

open Law

/-! ## Generic helpers -/

/-- Number of days `x` with `p < x ≤ d` for which `P x` holds. -/
def countIn (P : Nat → Bool) (p d : Nat) : Nat :=
  ((List.range (d - p)).map (fun i => p + 1 + i)).countP P

theorem countIn_all (p d : Nat) : countIn (fun _ => true) p d = d - p := by
  simp [countIn]

theorem countIn_mono (P Q : Nat → Bool) (h : ∀ x, P x = true → Q x = true) (p d : Nat) :
    countIn P p d ≤ countIn Q p d :=
  List.countP_mono_left (fun x _ hx => h x hx)

def nonincreasing : List Nat → Bool
  | a :: b :: t => b ≤ a && nonincreasing (b :: t)
  | _ => true

def nondecreasing : List Nat → Bool
  | a :: b :: t => a ≤ b && nondecreasing (b :: t)
  | _ => true

/-- A party in the Assembly: seats (representativeness), whether it is represented in the Government,
whether it forms a parliamentary group (otherwise a Deputado único representante de um partido). -/
structure Party where
  seats : Nat
  inGov : Bool
  isGroup : Bool
  deriving DecidableEq, Repr

/-! ## Art. 169 — regional assemblies' agenda right -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 169 n.º 1 (vigor 1900-01-01). Each
regional legislative assembly may have two of its propostas de lei included in the agenda per session. -/
def regionalSchedulingsPerSession : Nat := 2

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 169 n.º 1 (vigor 1900-01-01). A new
exercise is available while fewer than two were used in the current session. -/
def regionalSchedulingAvailable (usedThisSession : Nat) : Bool :=
  usedThisSession < regionalSchedulingsPerSession

/-- Month index of a date (`12·y + m − 1`). -/
def monthIndex (t : Date) : Nat := t.y * 12 + (t.m - 1)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 169 n.º 2 (vigor 1900-01-01). Earliest
month in which the scheduling takes effect: the following month if communicated "até ao dia 15", else
(reading) the month after next. -/
def effectMonth169 (communicated : Date) : Nat :=
  if communicated.d ≤ 15 then monthIndex communicated + 1 else monthIndex communicated + 2

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 59 n.º 1 (vigor 1900-01-01). "A ordem do
dia é fixada pelo Presidente da Assembleia da República com a antecedência mínima de 15 dias". -/
def agendaNoticeOk59 (fixedOn sitting : Date) : Prop := fixedOn.toDays + 15 ≤ sitting.toDays

instance (a b : Date) : Decidable (agendaNoticeOk59 a b) := by unfold agendaNoticeOk59; infer_instance

/-- One day late is a whole month late. -/
theorem effect169_cliff (y m : Nat) :
    effectMonth169 ⟨y, m, 16⟩ = effectMonth169 ⟨y, m, 15⟩ + 1 := by
  simp [effectMonth169, monthIndex]

/-- A communication on 15 Feb 2023 (agenda fixed that same day at best) cannot reach 1 March under art. 59 n.º 1;
the "following month" of art. 169 n.º 2 is then reached only from 2 March. -/
theorem feb15_misses_march1 :
    ¬ agendaNoticeOk59 ⟨2023, 2, 15⟩ ⟨2023, 3, 1⟩ ∧ agendaNoticeOk59 ⟨2023, 2, 15⟩ ⟨2023, 3, 2⟩ := by
  decide

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 169 n.ºs 3 – 4 (vigor 1900-01-01). The
same-day general vote request is valid only if sent to the PAR by the President of the regional assembly. -/
def sameDayVoteRequestValid (requested sentByRegionalPresident : Bool) : Bool :=
  requested && sentByRegionalPresident

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 169 n.º 4 (vigor 1900-01-01). Such a
request "preclude o exercício do direito consagrado no artigo 146.º" (new committee appraisal). -/
def art146Available (sameDayRequestMade : Bool) : Bool := !sameDayRequestMade

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 169 n.º 5 (vigor 1900-01-01). After
approval na generalidade, especialidade and final global votes must take place within 30 days. -/
def finalVotesTimely169 (approvedGeneralidade lastVoteDay : Nat) : Prop :=
  approvedGeneralidade ≤ lastVoteDay ∧ lastVoteDay ≤ approvedGeneralidade + 30

/-! ## Art. 170 — regional representatives in committee -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 170 n.ºs 1 – 2 (vigor 1900-01-01). The
committee must notify the PAR at least 8 days before the especialidade meeting on a regional proposal. -/
def committeeNoticeOk170 (noticeDay meetingDay : Nat) : Prop := noticeDay + 8 ≤ meetingDay

/-! ## Arts. 175 (as applied), 179, 183, 185, 188 — exception and war debates -/

/-- Early-closure rule shared by art. 175 n.º 3 (read in this session) and art. 185 n.º 3: on request of the
Government or of a group, once one Deputy of each party has spoken.
Source: Regimento da Assembleia da República 1/2023 [anexo] art. 185 n.º 3 (vigor 1900-01-01). -/
def earlyClosureAllowed (requestedByGovOrGroup : Bool) (parties : List Party) (spoke : Party → Bool) : Bool :=
  requestedByGovOrGroup && parties.all spoke

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 179 (vigor 1900-01-01). Confirmation
debate on a state of exception: at most one day; art. 175 (early closure) applies with adaptations. -/
def confirmationDebateOk179 (days : Nat) : Prop := days ≤ 1

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 183 n.º 1 (vigor 1900-01-01). The Plenary
appraises the application of the state of siege / emergency "nos 15 dias subsequentes ao termo destes". -/
def applicationAppraisalTimely183 (endOfState appraisalDay : Nat) : Prop :=
  endOfState < appraisalDay ∧ appraisalDay ≤ endOfState + 15

/-- A war / peace authorization debate. -/
structure WarDebate where
  days : Nat
  pmOpeningMin : Nat
  pmClosingMin : Nat
  /-- Number of Deputies of each party who spoke. -/
  speakers : Party → Nat

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 185 n.ºs 1 – 2, 4 (vigor 1900-01-01).
At most one day; opened and closed by the PM, each speech ≤ 1 hour; one Deputy of each parliamentary group has
the right to speak (read as the speaking entitlement; no right for parties without a group). Same in the
Comissão Permanente. Art. 188 (vigor 1900-01-01) applies the same rule to the confirmation debate. -/
def warDebateOk (d : WarDebate) (parties : List Party) : Bool :=
  d.days ≤ 1 && d.pmOpeningMin ≤ 60 && d.pmClosingMin ≤ 60 &&
    parties.all (fun p => if p.isGroup then d.speakers p ≤ 1 else d.speakers p = 0)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 185 n.º 3 (vigor 1900-01-01), art. 188
(vigor 1900-01-01). Early closure in the war debate, "um Deputado de cada partido" having spoken. -/
def warEarlyClosure (requested : Bool) (d : WarDebate) (parties : List Party) : Bool :=
  earlyClosureAllowed requested parties (fun p => decide (1 ≤ d.speakers p))

/-- Finding that depends on the reading: if «cada partido» (art. 185 n.º 3) is every party that sits
and n.º 2 is the full list of the Deputies who may speak, no debate can meet the early-closure
condition while a party without a group sits. If «cada partido» is only who may speak, or if art. 10
n.º 1 a) lets the single Deputy of a party speak, the condition can be met. -/
theorem art185_no_closure_if_ungrouped_party_counts_but_cannot_speak (d : WarDebate)
    (parties : List Party) (p : Party) (hp : p ∈ parties) (hng : p.isGroup = false)
    (requested : Bool)
    (hok : warDebateOk d parties = true) : warEarlyClosure requested d parties = false := by
  simp only [warDebateOk, Bool.and_eq_true, List.all_eq_true] at hok
  have h := hok.2 p hp
  simp [hng] at h
  simp only [warEarlyClosure, earlyClosureAllowed, Bool.and_eq_false_iff, List.all_eq_false]
  exact Or.inr ⟨p, hp, by simp [h]⟩

/-- With only groups, closure becomes possible once each has spoken. -/
theorem art185_closure_reachable_groups_only :
    let g : Party := ⟨100, false, true⟩
    let d : WarDebate := ⟨1, 60, 60, fun _ => 1⟩
    warDebateOk d [g] = true ∧ warEarlyClosure true d [g] = true := by
  decide

/-! ## Art. 189 — apreciação of decretos-leis -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 189 n.º 1 (vigor 1900-01-01). Request
signed by 10 Deputies, filed within the 30 days after publication, not counting the days on which the Assembly's
functioning is suspended. -/
def request189Timely (suspended : Nat → Bool) (signatories publication filing : Nat) : Prop :=
  10 ≤ signatories ∧ publication ≤ filing ∧ countIn (fun x => !suspended x) publication filing ≤ 30

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 189 n.º 2 (vigor 1900-01-01). Required
contents: the decree and its publication date, the enabling law where the decree uses a legislative
authorization, and a brief statement of reasons. -/
def request189ContentOk (identifiesDecree givesPublicationDate underAuthorization citesEnablingLaw
    hasJustification : Bool) : Bool :=
  identifiesDecree && givesPublicationDate && (!underAuthorization || citesEnablingLaw) && hasJustification

theorem request189_no_suspension (s p d : Nat) :
    request189Timely (fun _ => false) s p d ↔ 10 ≤ s ∧ p ≤ d ∧ d ≤ p + 30 := by
  simp only [request189Timely, Bool.not_false]
  rw [countIn_all]; omega

/-- Suspension periods can only extend the filing window. -/
theorem request189_suspension_extends (susp : Nat → Bool) (s p d : Nat)
    (h : request189Timely (fun _ => false) s p d) : request189Timely susp s p d := by
  refine ⟨h.1, h.2.1, Nat.le_trans ?_ h.2.2⟩
  exact countIn_mono _ _ (fun _ _ => rfl) p d

/-! ## Art. 199 — treaties in committee -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 199 n.º 1 (vigor 1900-01-01). Opinion within
30 days unless another period is requested by the Government or set by the PAR. -/
def treatyOpinionDays199 (otherPeriod : Option Nat) : Nat := otherPeriod.getD 30

/-! ## Art. 203 — reapreciação of a treaty norm -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 203 n.º 1 (vigor 1900-01-01). Confirmation
of the resolution by 2/3 of the Deputies present, provided more than the absolute majority em efetividade
(`Law.Majorias.Votes.qualified`). -/
def treatyConfirmed203 (E p f : Nat) : Prop := Law.Majorias.Votes.qualified E p f

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 203 n.º 3 (vigor 1900-01-01). The new
sitting is called by the PAR on his own initiative or on that of one tenth of the Deputies em efetividade, and
takes place "a partir do décimo quinto dia posterior" to the reception of the PR's message. -/
def reappraisalSittingOk203 (E : Nat) (parInitiative : Bool) (signatories reception sitting : Nat) : Prop :=
  (parInitiative = true ∨ 10 * signatories ≥ E) ∧ reception + 15 ≤ sitting

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 203 n.º 4 (vigor 1900-01-01). Only one
member of the Government and one Deputy per group, once each, unless the Conferência de Líderes decides
otherwise. -/
def reappraisalSpeakersOk203 (govSpeeches : Nat) (perGroup : List Nat) (leadersDeliberation : Bool) : Bool :=
  leadersDeliberation || (govSpeeches ≤ 1 && perGroup.all (· ≤ 1))

/-- A confirmed treaty always has an absolute majority em efetividade (so 116 votes with 230 seats). -/
theorem treaty_confirmed_min_votes (p f : Nat) (h : treatyConfirmed203 230 p f) : 116 ≤ f := by
  have := h.2; unfold Law.Majorias.Votes.absEff at this; omega

/-! ## Art. 206 — budget, GOP and Conta Geral deadlines -/

inductive Doc206 | gop | oe | cge
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 206 n.º 1 a) – c) (vigor 1900-01-01).
Sectoral opinions of the permanent committees: 8 / 8 / 15 days. -/
def sectoralDays : Doc206 → Nat | .gop => 8 | .oe => 8 | .cge => 15

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 206 n.º 2 a) – c) (vigor 1900-01-01).
Final opinion of the competent committee to the PAR: 10 / 10 / 20 days. -/
def finalDays : Doc206 → Nat | .gop => 10 | .oe => 10 | .cge => 20

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 206 n.º 3 a) – b) (vigor 1900-01-01).
Technical analysis by the services: OE 10 days, CGE 90 days, none for the GOP. -/
def technicalDays : Doc206 → Option Nat | .gop => none | .oe => some 10 | .cge => some 90

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 206 n.º 4 (vigor 1900-01-01). Periods run
from delivery of the document, except n.ºs 1 c) and 2 c), which run from delivery of the Tribunal de Contas
opinion. -/
def sectoralDeadline (k : Doc206) (delivery tdc : Nat) : Nat :=
  (if k = .cge then tdc else delivery) + sectoralDays k

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 206 n.ºs 2, 4 (vigor 1900-01-01). -/
def finalDeadline (k : Doc206) (delivery tdc : Nat) : Nat :=
  (if k = .cge then tdc else delivery) + finalDays k

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 206 n.ºs 3, 4 (vigor 1900-01-01). -/
def technicalDeadline (k : Doc206) (delivery : Nat) : Option Nat :=
  (technicalDays k).map (delivery + ·)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 206 n.º 6 (vigor 1900-01-01). Joint
meeting on the OE, ministers of finance and social security present, within the periods of n.ºs 1 and 3. -/
def jointMeetingOk206 (delivery meeting : Nat) (financeMinisterPresent socialSecurityMinisterPresent : Bool) :
    Prop :=
  delivery ≤ meeting ∧ meeting ≤ delivery + sectoralDays .oe ∧ meeting ≤ delivery + 10 ∧
    financeMinisterPresent = true ∧ socialSecurityMinisterPresent = true

/-- The sectoral opinions always come before the final opinion (same trigger). -/
theorem sectoral_before_final (k : Doc206) (delivery tdc : Nat) :
    sectoralDeadline k delivery tdc < finalDeadline k delivery tdc := by
  cases k <;> simp [sectoralDeadline, finalDeadline, sectoralDays, finalDays]

/-- For the OE the services' technical analysis is due on the same day as the committee's final opinion. -/
theorem oe_technical_same_day_as_final (delivery tdc : Nat) :
    technicalDeadline .oe delivery = some (finalDeadline .oe delivery tdc) := by
  simp [technicalDeadline, technicalDays, finalDeadline, finalDays]

/-- For the CGE, the technical analysis (90 days from the account) falls after the final opinion (20 days
from the TdC opinion) exactly when the TdC opinion arrives less than 70 days after the account. -/
theorem cge_technical_after_final_iff (delivery tdc : Nat) :
    (technicalDeadline .cge delivery).getD 0 > finalDeadline .cge delivery tdc ↔ tdc < delivery + 70 := by
  simp [technicalDeadline, technicalDays, finalDeadline, finalDays]

/-! ## Arts. 210 – 212 — State Budget -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 210 n.ºs 1, 3 – 6 (vigor 1900-01-01).
Generalidade debate after the committee period ends, lasting 2 to 3 days, opened and closed by the Government,
with each group's declaration before the close, followed by the vote. -/
def oeGeneralidadeOk (committeePeriodEnd firstDay days : Nat) (openedByGov closedByGov
    allGroupsMayDeclare votedAtEnd : Bool) : Prop :=
  committeePeriodEnd ≤ firstDay ∧ 2 ≤ days ∧ days ≤ 3 ∧
    openedByGov = true ∧ closedByGov = true ∧ allGroupsMayDeclare = true ∧ votedAtEnd = true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 211 n.º 1 (vigor 1900-01-01).
Especialidade appraisal lasts at most 30 days. -/
def oeEspecialidadeOk (days : Nat) : Prop := days ≤ 30

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 211 n.º 3 a), d) (vigor 1900-01-01).
Minister's opening ≤ 15 minutes; third round ≤ 160 minutes (seconds). -/
def ministerOpeningMax211 : Nat := 15 * 60
def thirdRoundMax211 : Nat := 160 * 60

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 211 n.º 6 (vigor 1900-01-01). Second
round: 3 minutes per group, 1 minute per Deputado único representante de um partido (seconds). -/
def secondRoundTime211 (p : Party) : Nat := if p.isGroup then 3 * 60 else 60

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 211 n.ºs 7, 9 (vigor 1900-01-01). Third
round: each Deputy's allocation ≤ 2 minutes, all Deputies together ≤ 80 minutes; the minister's global reply
time equals the time spent by the Deputies. -/
def thirdRoundOk211 (alloc : List Nat) (ministerTime : Nat) : Prop :=
  (∀ a ∈ alloc, a ≤ 2 * 60) ∧ alloc.sum ≤ 80 * 60 ∧ ministerTime = alloc.sum

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 211 n.º 5 (vigor 1900-01-01). The first
round starts with the largest opposition party and continues in decreasing order. -/
def firstRoundOrderOk211 : List Party → Bool
  | [] => true
  | p :: rest => !p.inGov && rest.all (fun q => q.inGov || decide (q.seats ≤ p.seats)) &&
      nonincreasing (rest.map (·.seats))

/-- n.ºs 7 and 9 together fit within the 160 minutes of n.º 3 d). -/
theorem third_round_within_160 (alloc : List Nat) (m : Nat) (h : thirdRoundOk211 alloc m) :
    alloc.sum + m ≤ thirdRoundMax211 := by
  obtain ⟨_, h2, h3⟩ := h; unfold thirdRoundMax211; omega

/-- … and exactly fill them when the Deputies use all 80 minutes (40 Deputies × 2 minutes). -/
theorem third_round_full_is_160 :
    thirdRoundOk211 (List.replicate 40 120) 4800 ∧ (List.replicate 40 120).sum + 4800 = thirdRoundMax211 := by
  refine ⟨⟨?_, by decide, by decide⟩, by decide⟩
  intro a ha; rw [List.eq_of_mem_replicate ha]; decide

/-- With more than 40 Deputies inscribed, not all of them can get the full 2 minutes. -/
theorem third_round_cap_binds (n : Nat) (hn : 40 < n) (m : Nat) :
    ¬ thirdRoundOk211 (List.replicate n 120) m := by
  intro ⟨_, h, _⟩
  simp at h; omega

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 211-A n.º 1 (vigor 1900-01-01). The
Plenary especialidade debate on the articles lasts at most five days. -/
def oePlenaryEspecialidadeOk (days : Nat) : Prop := days ≤ 5

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 211-A n.º 5 (vigor 1900-01-01). A party's
avocação is exempt from art. 151 up to the limit of the anexo ii grid (input); beyond it, art. 151 applies
(`meets151`: art. 151 requirements, e.g. 10 Deputies or a group, read in this session). -/
def oeAvocacaoAdmissible (alreadyUsed annexLimit : Nat) (meets151 : Bool) : Bool :=
  decide (alreadyUsed < annexLimit) || meets151

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 212 n.º 2 (vigor 1900-01-01). The
competent committee has 15 days for the final text (start of the period: input). -/
def oeFinalTextTimely (start done : Nat) : Prop := start ≤ done ∧ done ≤ start + 15

/-! ## Arts. 214, 216, 217 — programme of the Government -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 214 n.ºs 2 – 3 (vigor 1900-01-01). The
debate lasts at most three consecutive meeting days; if the Assembly is not in effective functioning, it must
be convened. -/
def programmeDebateOk214 (meetingDays : Nat) (consecutive : Bool) : Prop :=
  meetingDays ≤ 3 ∧ consecutive = true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 214 n.º 2 (vigor 1900-01-01). -/
def mustConvene214 (inEffectiveFunctioning : Bool) : Bool := !inEffectiveFunctioning

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 216 n.º 1 (vigor 1900-01-01). The debate
starts when the clarifications end or, at the request of any Deputy, within 48 hours of the distribution of the
programme (hours). -/
def programmeDebateStartOk216 (requestedByDeputy : Bool) (clarifEnd distribution start : Nat) : Prop :=
  if requestedByDeputy then distribution ≤ start ∧ start ≤ distribution + 48 else clarifEnd ≤ start

inductive Closer | durp | groupDeputy | gov
  deriving DecidableEq, Repr

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 216 n.º 3 (vigor 1900-01-01). The debate
ends with the single-party Deputies, one Deputy of each group, and the Government, which closes it. -/
def programmeClosingOk216 (seq : List Closer) : Bool := seq.getLast? == some .gov

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 217 n.ºs 1, 3 (vigor 1900-01-01).
Rejection motions by any group, confidence motion by the Government, filed until the end of the debate and
withdrawable until the vote. -/
def motion217Admissible (filedAt debateEnd : Nat) (withdrawnBeforeVote : Bool) : Bool :=
  decide (filedAt ≤ debateEnd) && !withdrawnBeforeVote

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 217 n.º 2 (vigor 1900-01-01). Vote in the
same meeting, after an interval of at most one hour if a group requests it (minutes); else immediately. -/
def vote217TimeOk (requested : Bool) (debateClose voteAt : Nat) : Prop :=
  if requested then debateClose ≤ voteAt ∧ voteAt ≤ debateClose + 60 else voteAt = debateClose

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 217 n.ºs 4 – 6 (vigor 1900-01-01).
Rejection motions are voted in order of presentation (`yesVotes`), each needing the absolute majority of the
Deputies em efetividade; the PAR informs the PR if any rejection passes or the confidence motion fails. -/
def programmeRejected217 (E : Nat) (yesVotes : List Nat) : Bool :=
  yesVotes.any (fun f => decide (Law.Majorias.Votes.absEff E f))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 217 n.º 6 (vigor 1900-01-01). -/
def communicateToPR217 (E : Nat) (rejectionYes : List Nat) (confidenceApproved : Option Bool) : Bool :=
  programmeRejected217 E rejectionYes || confidenceApproved == some false

/-! ## Arts. 219, 220 — confidence motion -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 219 n.ºs 1, 4 (vigor 1900-01-01). At most
three days, single item; the Government may withdraw the motion (wholly or partly) until the end of the debate. -/
def confidenceDebateOk219 (days : Nat) (singleItem : Bool) : Prop := days ≤ 3 ∧ singleItem = true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 219 n.º 4 (vigor 1900-01-01). -/
def confidenceWithdrawalOk219 (withdrawnAt debateEnd : Nat) : Bool := decide (withdrawnAt ≤ debateEnd)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 220 n.º 1 (vigor 1900-01-01). Vote in
the same meeting, after an interval of one hour if a group requests it (minutes); else immediately. -/
def vote220TimeOk (requested : Bool) (debateClose voteAt : Nat) : Prop :=
  if requested then voteAt = debateClose + 60 else voteAt = debateClose

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 220 n.º 2 (vigor 1900-01-01). -/
def communicateToPR220 (approved : Bool) : Bool := !approved

theorem interval_217_220_meet_only_at_60 (c v : Nat) :
    (vote217TimeOk true c v ∧ vote220TimeOk true c v) ↔ v = c + 60 := by
  simp [vote217TimeOk, vote220TimeOk]; omega

/-! ## Arts. 221, 222 — censure motion -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 221 (vigor 1900-01-01). One quarter of the
Deputies em efetividade, or any parliamentary group. -/
def censureInitiativeOk221 (E signatories : Nat) (byGroup : Bool) : Prop :=
  byGroup = true ∨ 4 * signatories ≥ E

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 222 n.º 1 (vigor 1900-01-01). Debate
starts on the third parliamentary day after presentation (`parl`: parliamentary days) and lasts ≤ 3 days. -/
def censureDebateOk222 (parl : Nat → Bool) (presented start days : Nat) : Prop :=
  presented < start ∧ parl start = true ∧ countIn parl presented start = 3 ∧ days ≤ 3

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 180 n.º 2 d)
(vigor 1997-10-05). Each group may provoke, by interpellation, two debates per legislative session. -/
def crpInterpellationsPerSession : Nat := 2

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 222 n.º 5 (vigor 1900-01-01). A censure
motion withdrawn before the end of the debate is charged to the group's CRP art. 180 n.º 2 d) debates. -/
def interpellationsLeft (interpellations withdrawnCensures : Nat) : Nat :=
  crpInterpellationsPerSession - (interpellations + withdrawnCensures)

theorem censure_start_all_parliamentary (p s d : Nat) :
    censureDebateOk222 (fun _ => true) p s d ↔ s = p + 3 ∧ d ≤ 3 := by
  simp only [censureDebateOk222, countIn_all, true_and]
  omega

theorem two_withdrawn_censures_exhaust : interpellationsLeft 0 2 = 0 := rfl

/-! ## Arts. 224-A, 224-B, 225 — debates with the Government -/

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-A n.º 2 a) (vigor 1900-01-01), art.
224-B n.º 3, art. 225 n.º 3 (vigor 1900-01-01). Initial speech of the PM / minister / Government ≤ 10 minutes. -/
def initialSpeechOk (seconds : Nat) : Prop := seconds ≤ 10 * 60

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-A n.º 3 (vigor 1900-01-01), applied by
art. 224-B n.º 4. Maximum number of interventions into which a party may split its global time: groups with
≥ 10 minutes 7, groups with < 10 minutes 5, single-party Deputies 2. -/
def maxInterventions (p : Party) (globalSeconds : Nat) : Nat :=
  if p.isGroup then (if 10 * 60 ≤ globalSeconds then 7 else 5) else 2

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-A n.º 5 (vigor 1900-01-01), art.
224-B n.º 6. The PM's (minister's) reply time equals the questioning party's global time. -/
def replyTime (partyGlobalSeconds : Nat) : Nat := partyGlobalSeconds

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-A n.º 6 (vigor 1900-01-01). In the
format with an opening speech: parties outside the Government by decreasing representativeness, then those in
the Government by increasing representativeness. -/
def formatAOrderOk (l : List Party) : Bool :=
  let opp := l.filter (fun p => !p.inGov)
  let gov := l.filter (·.inGov)
  l == opp ++ gov && nonincreasing (opp.map (·.seats)) && nondecreasing (gov.map (·.seats))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-A n.º 9 (vigor 1900-01-01). Topics
communicated at least 24 hours in advance (hours). -/
def topicNoticeOk (communicated debate : Nat) : Prop := communicated + 24 ≤ debate

/-- Exclusion flags for a fortnight / month. -/
structure DebatePeriod where
  programmeMonth : Bool
  stateOfNationMonth : Bool
  budgetDiscussion : Bool
  fortnightAfterConfidenceOrCensure : Bool

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-A n.ºs 1, 10 (vigor 1900-01-01).
Fortnightly PM debate, not held in the cases a) – d). -/
def pmDebateHeld (t : DebatePeriod) : Bool :=
  !(t.programmeMonth || t.stateOfNationMonth || t.budgetDiscussion || t.fortnightAfterConfidenceOrCensure)

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-B n.ºs 1, 10 (vigor 1900-01-01).
Monthly sectoral debate, not held in the cases a) – c). -/
def ministerDebateHeld (t : DebatePeriod) : Bool :=
  !(t.programmeMonth || t.stateOfNationMonth || t.budgetDiscussion)

theorem censure_fortnight_pm_no_minister_yes :
    pmDebateHeld ⟨false, false, false, true⟩ = false ∧ ministerDebateHeld ⟨false, false, false, true⟩ = true :=
  ⟨rfl, rfl⟩

/-- Every exclusion of the minister debates is also one of the PM debate. -/
theorem minister_exclusions_subset (t : DebatePeriod) (h : pmDebateHeld t = true) :
    ministerDebateHeld t = true := by
  cases t with
  | mk a b c d => cases a <;> cases b <;> cases c <;> cases d <;> simp_all [pmDebateHeld, ministerDebateHeld]

theorem split_cliff_at_10_minutes :
    maxInterventions ⟨10, false, true⟩ 599 = 5 ∧ maxInterventions ⟨10, false, true⟩ 600 = 7 := ⟨rfl, rfl⟩

/-- A sectoral debate in the calendar: legislative session, thematic area, minister. -/
structure SectoralDebate where
  session : Nat
  area : Nat
  minister : Nat
  deriving DecidableEq, Repr

/-- No two debates of the same session share an area or a minister (per-pair check). -/
def noRepeatInSession : List SectoralDebate → Bool
  | [] => true
  | d :: rest => rest.all (fun e => e.session != d.session || (e.area != d.area && e.minister != d.minister)) &&
      noRepeatInSession rest

def noConsecutiveMinister : List SectoralDebate → Bool
  | a :: b :: t => a.minister != b.minister && noConsecutiveMinister (b :: t)
  | _ => true

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-B n.º 9 (vigor 1900-01-01). Calendar
(in chronological order): no area repeated and no minister appearing twice in the same session (reading), and
no minister in two consecutive debates. -/
def calendarOk224B (cal : List SectoralDebate) : Bool :=
  noRepeatInSession cal && noConsecutiveMinister cal

/-- The "dois debates consecutivos" clause is not redundant: it forbids a minister closing one session and
opening the next, which the per-session rule allows. -/
theorem consecutive_clause_bites_across_sessions :
    let cal := [⟨1, 1, 1⟩, ⟨1, 2, 2⟩, ⟨2, 3, 2⟩]
    noRepeatInSession cal = true ∧ calendarOk224B cal = false := by
  decide

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 224-B n.º 7 (vigor 1900-01-01), art. 225
n.º 3 (vigor 1900-01-01). Parties speak by decreasing representativeness (224-B: subject to the alternating
priority grid of art. 224, modelled by the `priorityFirst` override). -/
def decreasingOrderOk (priorityFirst : Option Party) (l : List Party) : Bool :=
  match priorityFirst, l with
  | some p, q :: rest => q == p && nonincreasing (rest.map (·.seats))
  | _, _ => nonincreasing (l.map (·.seats))

/-- Source: Regimento da Assembleia da República 1/2023 [anexo] art. 225 n.º 2 (vigor 1900-01-01). European
debates with the PM's compulsory presence take place on the same day as the art. 224-A debate whenever the
European Council's agenda allows. -/
def europeanDebateSameDayRequired (pmCompulsory councilAgendaAllows : Bool) : Bool :=
  pmCompulsory && councilAgendaAllows

end Law.Acts.Regimento_da_Assembleia_da_República_1_2023.P027
