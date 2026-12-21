import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 122/2019 (Ordem dos Fisioterapeutas), batch 013: installation regime and organs

## Articles formalized
* `[decreto]` art. 3 (installation: 5-member comissão instaladora, nominated within 60 days of entry into
  force, mandate of at most one year from nomination ending with the investiture of the national organs,
  extension only if the organs are not elected and together with setting the election date), art. 4 (first
  elections convened at the latest 30 days before the end of the commission's mandate; first conselho geral
  meeting within 15 days of the results or of the decision on appeals), art. 5 (mandatory inscription twelve
  months after entry into force; inscription decisions by two thirds of the commission's members), art. 7
  (entry into force 30 days after publication).
* `[anexo]` (Estatuto): art. 2 (seat change by absolute majority), 12 (time credit / justified absences,
  5-day notice), 17 (absolute majorities for e) and j); direção proposals for d) and g)), 18 (ordinary and
  extraordinary sessions, quorum, accounts by end of March), 19 (convocation 15 / 3 days), 20 (mesa elected
  individually by absolute majority), 21 (default majority with the ¼-of-present floor), 23 (bastonário: 10
  years, runoff two weeks later), 25 (direção composition, rejection, censure), 27 (direção quorum, casting
  vote), 28 (conselho jurisdicional: 5 members, 10 years, at least 2 external), 30 (CJ voting), 31 (conselho
  fiscal by three fifths on the direção's proposal), 32-A (conselho de supervisão 2/2/1, co-option, president
  not inscribed), 41 (four-year mandate, start of functions, term limits 3rd same organ / 4th any organs), 42
  (suspension ≤ 6 months, not the bastonário), 43 (vacancy, substitution of the bastonário, loss of mandate,
  interim elections), 46 (election window: last quarter and ≥ two weeks before the end; interim ≤ 60 days),
  48 (subscribers 50 / 30 / 100, 60-day lead, gender rule), 50 (roll complaints: 15 days, 48 hours).
* Out-of-batch facts: none taken. Reused from `Law.Profissoes.Ordens`: `sumL` (list sum) and `genderOk` (the
  "não seja inferior a 40 %" check, which art. 48 n.º 6 states itself).

## Modelling choices and readings
* Publication 2019-09-30 (DR header shown by the DB). Days are calendar days via `Law.Date.toDays`.
  "30 dias após a sua publicação" is `addDays publication 30` (2019-10-30). Months ("doze meses", "um ano",
  "quatro anos", "último trimestre") use `addMonths`, which keeps the day of month (no end-of-month clipping;
  all dates used here are valid). "Duas semanas" = 14 days, "uma semana" = 7 days.
* "Maioria absoluta" of a council (arts. 2, 17 e) and j), 20, 25) is more than half of its members; "maioria
  de três quintos" (art. 31) and "dois terços dos membros" (decreto art. 5 n.º 2) likewise of the members.
  Art. 32-A n.º 2 c) "por maioria absoluta" is of the four members of a) and b).
* Art. 25 n.º 1 "um número par de vogais, no máximo de quatro": 0, 2 or 4 (zero is read as allowed; the
  direção then has 3, 5 or 7 members). Art. 41 n.º 5 is modelled on the list of the holder's immediately
  preceding consecutive mandates (organ per mandate, most recent first). Art. 42 n.º 2's six months are read
  per suspension. The mandate's start (art. 41 n.º 2) is an input: the Estatuto articles in this batch do not
  fix it.
* Judgment facts ("motivos devidamente fundamentados", urgency, "circunstâncias o aconselhem", art. 63
  grounds) are `Bool` inputs.

## FINDINGS
* `interim_candidacy_before_fact`, `interim_no_candidacy_after_fact`: depends on the reading.
  Art. 46 n.º 2 has the interim elections «até ao sexagésimo dia posterior à verificação do facto
  que lhes deu origem», while art. 48 n.º 5 has the candidacies «com a antecedência mínima de 60
  dias em relação à data marcada para as eleições». Arts. 44, 45, 47 and 49 add no exception;
  art. 44 n.º 1 leaves the rest to an electoral regulation, which is not in the DB.
  - Art. 48 n.º 5 applies to all elections: a timely candidacy for an interim election (art. 43
    n.ºs 2 and 4) must be filed on or before the day of the triggering fact, so after it none is
    timely.
  - Art. 46 n.º 2 is the special rule for interim elections and displaces the 60 days of art. 48
    n.º 5. No defect. No theorem encodes this reading.

## Notes (not findings)
* `deadline_convocation_forces_extension`: if the commission convenes the first elections on the last day
  allowed by decreto art. 4 e) (30 days before the end of its mandate), and candidacies (filed after the
  convocation) need the 60-day lead of art. 48 n.º 5 (applied "com as necessárias adaptações", art. 4 n.º 2),
  the election falls at least 30 days after the commission's one-year maximum: the art. 3 n.º 6 extension is
  then needed. Not a gap, since n.º 6 provides for it.
* `inscription_needs_four_of_five`: two thirds of the 5-member commission is 4 votes.
* `term_limit_streak_three`: art. 41 n.º 5 caps any consecutive streak at three mandates, and at two in the
  same organ.
* Art. 28 n.º 5 has the external CJ members elected "nos termos do n.º 2", whose text requires members of
  the Ordem with 10 years; n.º 4 has them not be members. Read as a reference to the mode of election only.
  Art. 32-A n.º 4 refers to "nos termos do n.º 3" for inscribed / non-inscribed members, which are defined in
  n.º 2: the same kind of slip. Art. 43 n.º 2 "pelos vice-presidentes … e, na falta deste" mixes plural and
  singular (art. 25 n.º 1 has two vice-presidents). Art. 42 n.º 4 speaks of "demissão" of the bastonário
  where n.ºs 1 and 3 speak of "renúncia". Art. 48 n.º 6 cannot be met by the 3-member conselho fiscal
  (`Ordens.gender_feasible_iff`); it is read as applying to lists in direct elections.
* Art. 43 n.º 5: when under a year remains but fewer than ⅓ of the members subsist, the exception fails and
  interim elections apply (`vacancy_outcome_total`).

## Left out
Lists of competences without a decidable condition (decreto art. 4 n.º 1 a)–d), g), n.º 3; Estatuto art. 17
a)–c), f), h), i)), seat in Lisbon and regional structures (art. 2 n.ºs 1 and 3), voting secrecy (art. 21
n.º 2), substitutes (art. 43 n.º 1), communication channels.
-/

namespace Law.Acts.Lei_122_2019.P013

open Law
open Law.Profissoes

/-- Add `k` calendar months, keeping the day of month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  ⟨t.y + mm / 12, mm % 12 + 1, t.d⟩

/-! ## Entry into force and installation (`[decreto]`) -/

/-- Source: Lei 122/2019 [decreto] art. 7 (vigor 1900-01-01). Publication date (DR 187/2019, 2019-09-30). -/
def publication : Date := ⟨2019, 9, 30⟩

/-- Source: Lei 122/2019 [decreto] art. 7 (vigor 1900-01-01). "entra em vigor 30 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2019, 10, 30⟩ := by decide +kernel

/-- Source: Lei 122/2019 [decreto] art. 3 n.ºs 3–4 (vigor 1900-01-01). Five members including the president,
nominated by the health minister within 60 days of entry into force, after hearing the professional
associations. -/
def commissionMembers : Nat := 5

def nominationOk (heardAssociations : Bool) (nomination : Date) : Prop :=
  heardAssociations = true ∧ entryIntoForce ≤ nomination ∧
    nomination.toDays ≤ entryIntoForce.toDays + 60

/-- Source: Lei 122/2019 [decreto] art. 3 n.º 5 (vigor 1900-01-01). The mandate lasts at most one year from
nomination and ends earlier with the investiture of the national organs. -/
def commissionMaxEnd (nomination : Date) : Date := addMonths nomination 12

def commissionInOffice (nomination today : Date) (organsInvested : Bool) : Prop :=
  organsInvested = false ∧ nomination ≤ today ∧ today < commissionMaxEnd nomination

/-- Source: Lei 122/2019 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Extension is possible only if the organs
have not been elected within the period, and only together with setting the election date. -/
def extensionAllowed (organsElected electionDateSetSimultaneously : Bool) : Bool :=
  !organsElected && electionDateSetSimultaneously

/-- Source: Lei 122/2019 [decreto] art. 3 n.ºs 1–2 (vigor 1900-01-01); Lei 122/2019 [anexo] art. 23 n.º 4
(vigor 2024-03-01). The Ordem is installed with the first conselho geral meeting and the concurrent taking of
office of the first elected bastonário; until then the commission manages it. -/
def ordemInstalled (firstCgMeeting bastonarioSworn : Bool) : Bool := firstCgMeeting && bastonarioSworn

/-- Source: Lei 122/2019 [decreto] art. 4 n.º 1 e) (vigor 1900-01-01). The first elections are convened at the
latest 30 days before the end of the commission's mandate. -/
def firstElectionsConvenedOk (convocation commissionEnd : Date) : Prop :=
  convocation.toDays + 30 ≤ commissionEnd.toDays

/-- Source: Lei 122/2019 [decreto] art. 4 n.º 1 f) (vigor 1900-01-01). The first conselho geral meeting (with
the bastonário taking office) is convened within 15 days after the results, or after the decision on appeals
if there are any. -/
def firstCgMeetingOk (results : Date) (appealsDecided : Option Date) (convened : Date) : Prop :=
  let base := appealsDecided.getD results
  base.toDays ≤ convened.toDays ∧ convened.toDays ≤ base.toDays + 15

/-- Source: Lei 122/2019 [anexo] art. 48 n.º 5 (vigor 2024-03-01). Candidacies filed at least 60 days before
the election date. -/
def candidacyTimely (filed election : Date) : Prop := filed.toDays + 60 ≤ election.toDays

/-- Convening at the art. 4 e) deadline with the 60-day candidacy lead puts the election at least 30 days
after the end of the commission's mandate. -/
theorem deadline_convocation_forces_extension (conv filed election commissionEnd : Date)
    (hconv : conv.toDays + 30 = commissionEnd.toDays) (hf : conv.toDays ≤ filed.toDays)
    (hc : candidacyTimely filed election) : commissionEnd.toDays + 30 ≤ election.toDays := by
  unfold candidacyTimely at hc; omega

/-- Source: Lei 122/2019 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Twelve months after entry into force,
practising as fisioterapeuta requires inscription as membro efetivo. -/
def mandatoryInscriptionFrom : Date := addMonths entryIntoForce 12

def mayPractise (d : Date) (effectiveMember : Bool) : Prop :=
  d < mandatoryInscriptionFrom ∨ effectiveMember = true

theorem mandatoryInscriptionFrom_eq : mandatoryInscriptionFrom = ⟨2020, 10, 30⟩ := by decide +kernel

/-- Source: Lei 122/2019 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Acceptance or rejection needs two thirds
of the commission's members; refusal only on the grounds of art. 63 of the Estatuto (an input). -/
def inscriptionDecisionValid (votesForDecision : Nat) (refusal art63Ground : Bool) : Prop :=
  3 * votesForDecision ≥ 2 * commissionMembers ∧ (refusal = true → art63Ground = true)

theorem inscription_needs_four_of_five (v : Nat) (r g : Bool) (h : r = true → g = true) :
    inscriptionDecisionValid v r g ↔ 4 ≤ v := by
  unfold inscriptionDecisionValid commissionMembers
  constructor
  · intro ⟨h1, _⟩; omega
  · intro h1; exact ⟨by omega, h⟩

/-! ## Conselho geral (`[anexo]` arts. 2, 17–21) -/

/-- Absolute majority of a body of `n` members: more than half of them.
Source: Lei 122/2019 [anexo] art. 2 n.º 2 (vigor 1900-01-01) (change of seat). -/
def absMaj (n f : Nat) : Prop := 2 * f > n

inductive CgMatter | seatChange | estatutoAmendment | referendum | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Default rule: simple majority, abstentions
discounted, provided the yes votes are at least a quarter of those present (`p` present, `f` for, `a`
against). -/
def cgDefault (p f a : Nat) : Prop := f > a ∧ 4 * f ≥ p

/-- Source: Lei 122/2019 [anexo] art. 17 e), j) (vigor 2024-03-01); Lei 122/2019 [anexo] art. 2 n.º 2
(vigor 1900-01-01); Lei 122/2019 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Approval of a conselho geral
deliberation: Estatuto amendment, referendum convocation (on the bastonário's proposal) and seat change need an
absolute majority of members; the rest the default rule. -/
def cgApproved (n p f a : Nat) (bastonarioProposal : Bool) : CgMatter → Prop
  | .ordinary => cgDefault p f a
  | .referendum => bastonarioProposal = true ∧ absMaj n f ∧ f > a
  | _ => absMaj n f ∧ f > a

/-- Source: Lei 122/2019 [anexo] art. 17 d), g) (vigor 2024-03-01). Budget, plan, report and accounts, and the
fee regulations, are approved only on a proposal of the direção. -/
def budgetOrFeesApproved (direcaoProposal : Bool) (p f a : Nat) : Prop :=
  direcaoProposal = true ∧ cgDefault p f a

/-- The ¼ floor binds only when more than half of those present abstain. -/
theorem quarter_floor_needs_abstentions (p f a : Nat) (h : f > a) (hv : 2 * (f + a) ≥ p) :
    4 * f ≥ p := by omega

theorem quarter_floor_bites : cgDefault 12 3 1 ∧ ¬ cgDefault 13 3 1 := by
  unfold cgDefault; omega

/-- Source: Lei 122/2019 [anexo] art. 18 n.º 3 (vigor 1900-01-01). The meeting opens at the set hour with at
least half of the effective members, otherwise 30 minutes later with at least a third. -/
def cgQuorum (n presentAtHour presentAfter30 : Nat) : Prop :=
  2 * presentAtHour ≥ n ∨ 3 * presentAfter30 ≥ n

/-- Source: Lei 122/2019 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Extraordinary session convened by the
president on his initiative, or at the request of the direção, of any regional direção, or of at least a
third of the members. -/
def extraordinaryConvened (circumstances presidentInitiative direcaoRequest regionalRequest : Bool)
    (n requesters : Nat) : Prop :=
  circumstances = true ∧
    (presidentInitiative = true ∨ direcaoRequest = true ∨ regionalRequest = true ∨ 3 * requesters ≥ n)

/-- Source: Lei 122/2019 [anexo] art. 18 n.º 4 (vigor 1900-01-01). The accounts meeting for year `y` takes
place by the end of March of the following year. -/
def accountsMeetingOk (y : Nat) (d : Date) : Prop :=
  (⟨y, 12, 31⟩ : Date) < d ∧ d ≤ (⟨y + 1, 3, 31⟩ : Date)

/-- An ordinary deliberation can carry with yes votes of a twelfth of the members. -/
theorem cg_min_support (n p f a : Nat) (hq : 3 * p ≥ n) (h : cgDefault p f a) : 12 * f ≥ n := by
  unfold cgDefault at h; omega

/-- Source: Lei 122/2019 [anexo] art. 19 (vigor 1900-01-01). Convocation sent at least 15 days ahead (3 in
urgency), stating agenda, time and place. -/
def convocationOk (urgent : Bool) (sent meeting : Date) (agenda time place : Bool) : Prop :=
  sent.toDays + (if urgent then 3 else 15) ≤ meeting.toDays ∧ agenda = true ∧ time = true ∧ place = true

/-- Source: Lei 122/2019 [anexo] art. 20 (vigor 1900-01-01). President and two secretaries, each elected
individually by absolute majority. -/
def mesaElected (n : Nat) (votes : Nat × Nat × Nat) : Prop :=
  absMaj n votes.1 ∧ absMaj n votes.2.1 ∧ absMaj n votes.2.2

/-! ## Bastonário and direção (arts. 23, 25, 27) -/

/-- Source: Lei 122/2019 [anexo] art. 23 n.º 2 (vigor 2024-03-01). At least 10 years of practice. -/
def bastonarioEligible (yearsPractice : Nat) : Prop := 10 ≤ yearsPractice

/-- Source: Lei 122/2019 [anexo] art. 23 n.º 3 (vigor 2024-03-01). Elected in the first round with an absolute
majority of valid votes; otherwise a runoff two weeks later between the two most voted that do not
withdraw. -/
def firstRoundElected (w : Nat) (others : List Nat) : Prop := 2 * w > w + Ordens.sumL others

def runoffDate (firstRound : Date) : Date := firstRound.addDays 14

theorem runoff_decisive (x y : Nat) (h : x ≠ y) :
    firstRoundElected x [y] ∨ firstRoundElected y [x] := by
  unfold firstRoundElected; simp only [Ordens.sumL]; omega

/-- Source: Lei 122/2019 [anexo] art. 25 n.º 1 (vigor 1900-01-01). Bastonário, two vice-presidents and an even
number of vogais, at most four. -/
def direcaoVogaisOk (v : Nat) : Prop := v % 2 = 0 ∧ v ≤ 4

def direcaoSize (v : Nat) : Nat := v + 3

theorem direcao_sizes_odd (v : Nat) (h : direcaoVogaisOk v) :
    direcaoSize v = 3 ∨ direcaoSize v = 5 ∨ direcaoSize v = 7 := by
  unfold direcaoVogaisOk at h; unfold direcaoSize; omega

/-- Source: Lei 122/2019 [anexo] art. 25 n.ºs 2–4 (vigor 1900-01-01). The direção is rejected iff a rejection
proposal by a quarter of the conselho geral members is approved by absolute majority; otherwise ratified. -/
def direcaoRejected (n proposers f : Nat) : Prop := 4 * proposers ≥ n ∧ absMaj n f

/-- Source: Lei 122/2019 [anexo] art. 25 n.ºs 5–6 (vigor 1900-01-01). After rejection or a censure (absolute
majority) the new team is presented within two weeks; a censure motion is debated and voted no earlier than a
week after presentation to the president of the mesa. -/
def newTeamDeadline (rejectionOrCensure : Date) : Date := rejectionOrCensure.addDays 14

def censureVoteOk (n f : Nat) (presented voted : Date) : Prop :=
  presented.toDays + 7 ≤ voted.toDays ∧ absMaj n f

/-- Source: Lei 122/2019 [anexo] art. 27 n.ºs 1–3 (vigor 1900-01-01). Monthly ordinary meetings; quorum of more
than half; simple majority of those present with the president's casting vote. -/
def direcaoQuorum (m p : Nat) : Prop := 2 * p > m

def direcaoDecides (f a : Nat) (presidentFor : Bool) : Prop :=
  f > a ∨ (f = a ∧ presidentFor = true)

theorem direcao_quorum_min (v p : Nat) (h : direcaoVogaisOk v) :
    direcaoQuorum (direcaoSize v) p ↔ v / 2 + 2 ≤ p := by
  unfold direcaoVogaisOk at h; unfold direcaoQuorum direcaoSize; omega

/-! ## Conselho jurisdicional (arts. 28, 30) -/

/-- Source: Lei 122/2019 [anexo] art. 28 n.ºs 1, 2 and 4 (vigor 2024-03-01). Five members; inscribed members
need at least 10 years of practice; at least two external personalities not members of the Ordem. -/
def cjMembers : Nat := 5

def cjInscribedEligible (yearsPractice : Nat) : Prop := 10 ≤ yearsPractice

def cjCompositionOk (external : Nat) : Prop := 2 ≤ external ∧ external ≤ cjMembers

/-- Source: Lei 122/2019 [anexo] art. 30 n.º 2 (vigor 1900-01-01). Majority, no abstention (every present
member votes), casting vote of the president. -/
def cjDecides (present f a : Nat) (presidentFor : Bool) : Prop :=
  f + a = present ∧ (f > a ∨ (f = a ∧ presidentFor = true))

/-- With all five members present the casting vote is never used. -/
theorem cj_full_no_casting (f a : Nat) (b : Bool) (h : cjDecides cjMembers f a b) : f > a ∨ a > f := by
  unfold cjDecides cjMembers at h; omega

/-! ## Conselho fiscal and conselho de supervisão (arts. 31, 32-A) -/

/-- Source: Lei 122/2019 [anexo] art. 31 n.ºs 1–2 (vigor 1900-01-01). President, vogal and ROC, elected by the
conselho geral by three fifths, on the direção's proposal. -/
def cfMembers : Nat := 3

def cfElected (n f : Nat) (direcaoProposal : Bool) : Prop :=
  direcaoProposal = true ∧ 5 * f ≥ 3 * n

theorem cf_stricter_than_absMaj (n f : Nat) (hn : 0 < n) (h : cfElected n f true) : absMaj n f := by
  obtain ⟨_, h⟩ := h; unfold absMaj; omega

theorem cf_gap_30 : absMaj 30 16 ∧ ¬ cfElected 30 17 true ∧ cfElected 30 18 true := by
  unfold absMaj cfElected; decide

/-- Source: Lei 122/2019 [anexo] art. 32-A n.ºs 2, 5 and 6 (vigor 2024-03-01). Five voting members: 2
inscribed, 2 from higher education not inscribed, 1 co-opted personality not inscribed; the provedor sits
without vote; the president is elected among the non-inscribed members. -/
def supervisionSplit : Nat × Nat × Nat := (2, 2, 1)

def supervisionVoting : Nat := supervisionSplit.1 + supervisionSplit.2.1 + supervisionSplit.2.2

def supervisionPresidentEligible (inscribed : Bool) : Bool := !inscribed

/-- Source: Lei 122/2019 [anexo] art. 32-A n.º 2 c) (vigor 2024-03-01). Co-option by absolute majority of the
four members of a) and b). -/
def cooptionApproved (f : Nat) : Prop := absMaj (supervisionSplit.1 + supervisionSplit.2.1) f

theorem cooption_needs_three (f : Nat) : cooptionApproved f ↔ 3 ≤ f := by
  unfold cooptionApproved absMaj supervisionSplit; simp only; omega

theorem non_inscribed_majority : supervisionSplit.2.1 + supervisionSplit.2.2 > supervisionSplit.1 ∧
    supervisionVoting = 5 := by decide

/-! ## Exercise conditions (art. 12) -/

/-- Source: Lei 122/2019 [anexo] art. 12 n.º 1 (vigor 1900-01-01). Executive members who are employees: unpaid
leave up to the mandate's length, and a credit of 24 working days a year usable in half-days (48 half-days). -/
def executiveCreditOk (halfDaysUsedInYear : Nat) : Prop := halfDaysUsedInYear ≤ 2 * 24

def leaveOk (leaveMonths mandateMonths : Nat) : Prop := leaveMonths ≤ mandateMonths

/-- Source: Lei 122/2019 [anexo] art. 12 n.º 2 (vigor 1900-01-01). Non-executive members: 24 justified
absences, counted as service except for pay. -/
def nonExecutiveAbsencesOk (absences : Nat) : Prop := absences ≤ 24

/-- Source: Lei 122/2019 [anexo] art. 12 n.ºs 3–4 (vigor 1900-01-01). Notice to the employer at least five days
ahead, or, for extraordinary meetings or activities, as soon as they are convened. -/
def employerNoticeOk (extraordinary : Bool) (noticeDays : Nat) (sentOnConvocation : Bool) : Prop :=
  if extraordinary then sentOnConvocation = true else 5 ≤ noticeDays

/-! ## Mandates (arts. 41–43) -/

/-- Source: Lei 122/2019 [anexo] art. 41 n.º 1 (vigor 1900-01-01). Four-year mandate from its start. -/
def mandateEnd (start : Date) : Date := addMonths start 48

/-- Source: Lei 122/2019 [anexo] art. 41 n.ºs 2–3 (vigor 1900-01-01). Functions start on the day the mandate
starts; if the organs were not elected in time, on the 8th day after the election (the outgoing holders
staying in office until then). -/
def functionsStart (mandateStart electedOn : Date) (timely : Bool) : Date :=
  if timely then mandateStart else electedOn.addDays 8

inductive Organ | bastonario | conselhoGeral | direcao | conselhoJurisdicional | conselhoFiscal
  | conselhoSupervisao | regional
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 41 n.º 5 (vigor 1900-01-01). Given the organs of the holder's
immediately preceding consecutive mandates (most recent first), election to organ `o` is barred if it would be
a third consecutive mandate in `o` or a fourth consecutive mandate overall. -/
def mayBeElected (o : Organ) (prior : List Organ) : Prop :=
  (prior.takeWhile (· == o)).length < 2 ∧ prior.length < 3

theorem term_limit_streak_three :
    mayBeElected .direcao [.conselhoGeral, .conselhoGeral] ∧
    ¬ mayBeElected .conselhoGeral [.conselhoGeral, .conselhoGeral] ∧
    ¬ mayBeElected .conselhoFiscal [.direcao, .conselhoGeral, .conselhoJurisdicional] := by
  unfold mayBeElected; decide

theorem streak_le_three (o : Organ) (prior : List Organ) (h : mayBeElected o prior) :
    (o :: prior).length ≤ 3 := by
  unfold mayBeElected at h; simp; omega

/-- Source: Lei 122/2019 [anexo] art. 42 n.ºs 1–2 (vigor 1900-01-01). Any member other than the bastonário may
request a reasoned suspension of at most six months (resignation is always open). -/
def suspensionOk (isBastonario fundamentado : Bool) (monthsRequested : Nat) : Prop :=
  isBastonario = false ∧ fundamentado = true ∧ monthsRequested ≤ 6

inductive VacancyOutcome | normal | interimElection | continueWithRemaining
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 43 n.ºs 4–5 (vigor 1900-01-01). Vacancy of more than half of an elected
collegial organ with no substitutes forces interim elections, unless less than a year of mandate remains and
the remaining members are at least a third. -/
def vacancyOutcome (total vacant daysLeft daysInYear : Nat) : VacancyOutcome :=
  if 2 * vacant > total then
    if daysLeft < daysInYear ∧ 3 * (total - vacant) ≥ total then .continueWithRemaining
    else .interimElection
  else .normal

theorem vacancy_outcome_total (t v d y : Nat) (hv : 2 * v > t) :
    vacancyOutcome t v d y ≠ .normal := by
  unfold vacancyOutcome; simp only [hv, if_true]; split <;> simp

theorem vacancy_continue_band :
    vacancyOutcome 5 3 100 365 = .continueWithRemaining ∧
    vacancyOutcome 5 4 100 365 = .interimElection ∧
    vacancyOutcome 5 3 400 365 = .interimElection := by decide

inductive Substitute | vicePresidents | cgPresident
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 43 n.ºs 2–3 (vigor 1900-01-01). The bastonário is replaced by the
vice-presidents, failing them by the president of the conselho geral, with a new election; loss of mandate for
excess absences, an ineligibility sanction or incompatibility. -/
def bastonarioSubstitute (vicePresidentsAvailable : Bool) : Substitute :=
  if vicePresidentsAvailable then .vicePresidents else .cgPresident

def bastonarioVacancyOutcome : VacancyOutcome := .interimElection

def losesMandate (excessAbsences ineligibilitySanction incompatibility : Bool) : Bool :=
  excessAbsences || ineligibilitySanction || incompatibility

/-! ## Elections (arts. 46, 48, 50) -/

/-- Source: Lei 122/2019 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Regular elections, simultaneous for all
organs, in the last quarter of the mandate and at the latest two weeks before its end. -/
def regularElectionOk (mandateStart election : Date) : Prop :=
  addMonths mandateStart 45 ≤ election ∧ election.toDays + 14 ≤ (mandateEnd mandateStart).toDays

/-- Source: Lei 122/2019 [anexo] art. 46 n.º 2 (vigor 1900-01-01). Interim elections by the 60th day after the
fact that caused them. -/
def interimElectionOk (fact election : Date) : Prop :=
  fact.toDays < election.toDays ∧ election.toDays ≤ fact.toDays + 60

/-- Finding that depends on the reading: if art. 48 n.º 5 applies to interim elections, a timely
candidacy is filed no later than the triggering fact. If art. 46 n.º 2 displaces that lead, there is
no defect. -/
theorem interim_candidacy_before_fact (fact election filed : Date)
    (hi : interimElectionOk fact election) (hc : candidacyTimely filed election) :
    filed.toDays ≤ fact.toDays := by
  unfold interimElectionOk at hi; unfold candidacyTimely at hc; omega

theorem interim_no_candidacy_after_fact (fact election filed : Date)
    (hi : interimElectionOk fact election) (hafter : fact.toDays < filed.toDays) :
    ¬ candidacyTimely filed election := by
  intro hc
  have h1 := interim_candidacy_before_fact fact election filed hi hc
  omega

/-- Regular elections: a candidacy must be in at least 74 days before the end of the mandate. -/
theorem regular_candidacy_lead (start filed election : Date)
    (he : regularElectionOk start election) (hc : candidacyTimely filed election) :
    filed.toDays + 74 ≤ (mandateEnd start).toDays := by
  obtain ⟨_, he⟩ := he; unfold candidacyTimely at hc; omega

inductive Candidacy | nationalList | regionalList | bastonario | conselhoJurisdicional
  deriving DecidableEq, Repr

/-- Source: Lei 122/2019 [anexo] art. 48 n.ºs 2–3 (vigor 2024-03-01). Lists need 50 subscribers (national
organs) or 30 (regional organs); candidacies for bastonário and the conselho jurisdicional need 100. -/
def minSubscribers : Candidacy → Nat
  | .nationalList => 50
  | .regionalList => 30
  | .bastonario => 100
  | .conselhoJurisdicional => 100

/-- Source: Lei 122/2019 [anexo] art. 48 n.º 6 (vigor 2024-03-01). Each sex at least 40 % of the list, unless
the less represented sex is under 20 % of the electorate (`lessRep` of `electorate`). -/
def listGenderOk (n w lessRep electorate : Nat) : Prop :=
  100 * lessRep < 20 * electorate ∨ Ordens.genderOk n w

/-- Source: Lei 122/2019 [anexo] art. 50 n.º 2 (vigor 1900-01-01). A complaint about the electoral roll is
lodged within the 15 days following posting; the commission decides within 48 hours. -/
def rollComplaintTimely (posted lodged : Date) : Prop :=
  posted.toDays < lodged.toDays ∧ lodged.toDays ≤ posted.toDays + 15

def rollDecisionTimely (hoursAfterComplaint : Nat) : Prop := hoursAfterComplaint ≤ 48

end Law.Acts.Lei_122_2019.P013
