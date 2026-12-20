import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 126/2015 (Estatuto da Ordem dos Nutricionistas), batch 015: transitional rules and organs

## Articles formalized
* `[decreto]` art. 4 (transitional: regulations within 180 days, 120-day inscription window for those
  qualified before 2011-01-01, term limits only for organs elected after entry into force), art. 5
  (convergence dietista → nutricionista), art. 8 (entry into force 30 days after publication).
* `[anexo2]` (Estatuto): art. 6 (seat change by absolute majority), 11 (time credit / justified absences of
  organ members, 5-day notice), 16 (absolute majorities for e) and j)), 17 (conselho geral sessions, quorum,
  extraordinary convocation, accounts by end of March), 18 (convocation 15 / 3 days), 19 (mesa elected by
  absolute majority; eldest chairs first meeting), 20 (default majority with the ¼-of-present floor), 22
  (bastonário: 10 years, runoff two weeks later), 24 (direção composition, rejection, censure), 26 (direção
  quorum and casting vote), 27 (conselho jurisdicional size and external members), 29 (CJ voting), 29-A
  (conselho de supervisão 2/2/1), 29-B (A3ES 120-day opinion, approval chain), 30 (conselho fiscal, 3/5),
  36 (mandate dates, holdover, no third consecutive mandate), 37 (suspension ≤ 6 months), 38 (vacancy and
  interim elections), 41 (election dates), 43 (candidacies, signatures, 60 days, gender rule,
  ineligibility), 45 (electoral roll complaints: 8 days, 48 hours).
* Out-of-batch facts defined locally with their own `Source:` line: Estatuto art. 15 n.º 1 (conselho geral
  has 30 to 50 members). Reused from `Law.Profissoes.Ordens`: `sumL`, `splitOk` (Lei 2/2013 art. 15-A
  n.º 3, read in this session), `genderOk` (40 % rule, Lei 2/2013 art. 15 n.º 13, read in this session).

## Modelling choices and readings
* Days are calendar days via `Law.Date.toDays`. "30 dias após a sua publicação" is `addDays publication 30`
  (2015-10-03); "no prazo de N dias, a contar da entrada em vigor" is: date ≤ entry + N. "Três anos" is the
  same calendar date three years later. "Duas semanas" = 14 days, "uma semana" = 7 days.
* "Maioria absoluta" of a council (arts. 6, 16 e) and j), 24 n.ºs 3 and 5) is read as more than half of its
  members (`absMaj n f`); art. 30's "maioria de três quintos" likewise of the members. "Maioria simples" of
  the direção (art. 26 n.º 3) is yes > no among those present, with the president's casting vote on a tie.
* Judgment facts ("motivos devidamente fundamentados", urgency, "circunstâncias o aconselhem") are `Bool`s.

## FINDINGS
* `interim_candidacy_before_fact`, `interim_no_candidacy_after_fact`: art. 41 n.º 2 requires interim
  elections "até ao 60.º dia posterior à verificação do facto", while art. 43 n.º 5 requires candidacies
  "com a antecedência mínima de 60 dias em relação à data marcada para as eleições", with no exception for
  interim elections. Together, every candidacy for an interim election must be filed on or before the very
  day of the vacancy that triggers it (art. 38 n.ºs 2 and 4): after the fact no candidacy can be timely.
* `supervision_no_common_electorate`: depends on the reading. By art. 29-A n.º 2 the a) and b)
  members of the conselho de supervisão «são eleitos por sufrágio universal, direto, secreto e
  periódico». By art. 16 c) it is for the conselho geral to «Eleger o conselho fiscal e os membros
  eleitos que compõem o conselho de supervisão», and art. 17 n.º 1 a) convenes it for that. Both are
  in the 2024-03-01 text.
  - the two rules of the Statute are applied together: no electorate satisfies both. Lei 2/2013 art.
    15-A n.º 4 leaves the terms of the election to the statutes («nos termos a definir nos
    respetivos estatutos»);
  - Lei 2/2013 decides: by art. 15-A n.º 4 these members «são eleitos pelos inscritos na associação
    pública profissional», and by art. 52 n.º 1 its rules «prevalecem sobre as normas legais ou
    estatutárias que as contrariem». The direct election of art. 29-A n.º 2 stands. No defect.

## Notes (not findings)
* `transitional_four_consecutive`: art. 4 n.º 5 counts only organs elected after entry into force, so a
  holder with two earlier consecutive mandates may serve two more (deliberate transitional choice).
* `late_start_before_mandate`: art. 36 n.º 2 ("não forem eleitos atempadamente" → 8.º dia posterior)
  read with art. 41 n.º 1's two-week deadline as the meaning of "atempadamente" lets a late election on
  20 October give a start (28 October) before the 1 November mandate start; read as "in time for 1 November"
  there is no clash. Art. 36 n.º 3 holdover can make a mandate exceed four years (continuity rule).
* `cj_floor_two_redundant`: art. 27 n.º 4 "não podendo em qualquer caso ser inferior a dois" never binds for
  the allowed sizes 5 and 7. Art. 22 n.º 2 has a stray "respetivamente". Art. 43 n.º 3 (100 signatures for
  the CJ) prevails over n.º 2 (50 for collegial organs) as the special rule. Art. 43 n.º 6 is read as
  applying to lists in the direct elections (art. 43 n.º 1), not to the 3-member conselho fiscal elected by
  the conselho geral (for 3 the 40 % rule is infeasible: `Ordens.gender_feasible_iff`).
* Art. 38 n.º 4: when under a year remains but fewer than ⅓ of the members subsist, the exception's
  condition ("desde que…") fails and the general rule (interim elections) is read to apply
  (`vacancy_outcome_total`).

## Left out
Purely organisational content (lists of competences in arts. 16 and 29-B other than the decidable rules,
who chairs, communication channels), the content of art. 62 (taken as a `Bool`), substitutes (art. 38 n.º 1).
-/

namespace Law.Acts.Lei_126_2015.P015

open Law
open Law.Profissoes

/-! ## Entry into force and transitional rules (`[decreto]`) -/

/-- Source: Lei 126/2015 [decreto] art. 8 (vigor 1900-01-01). Publication date (DR 172/2015, 2015-09-03). -/
def publication : Date := ⟨2015, 9, 3⟩

/-- Source: Lei 126/2015 [decreto] art. 8 (vigor 1900-01-01). "entra em vigor 30 dias após a sua publicação". -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2015, 10, 3⟩ := by decide +kernel

/-- Source: Lei 126/2015 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Regulations approved within 180 days. -/
def regulationsDeadline : Date := entryIntoForce.addDays 180

/-- Source: Lei 126/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). An old regulation of the Ordem stays in
force until the new regulation is approved, if it does not contradict the Estatuto. -/
def oldRegulationInForce (newApproved contradictsEstatuto : Bool) : Bool :=
  !newApproved && !contradictsEstatuto

/-- Source: Lei 126/2015 [decreto] art. 4 n.º 4 (vigor 1900-01-01). Inscription: the ordinary route of art. 62
n.º 1 a)/b) (an input), or, within 120 days of entry into force, being legally qualified as nutricionista or
dietista before 2011-01-01. -/
def mayInscribe (art62Route : Bool) (qualifiedOn applicationDate : Date) : Prop :=
  art62Route = true ∨
    (qualifiedOn < (⟨2011, 1, 1⟩ : Date) ∧
     applicationDate.toDays ≤ entryIntoForce.toDays + 120)

/-- Source: Lei 126/2015 [decreto] art. 4 n.ºs 1 and 5 (vigor 1900-01-01). A mandate counts for the term limit
only if the organ was elected after entry into force (current mandates keep their duration). -/
def countsForLimit (electedOn : Date) : Bool := decide (entryIntoForce < electedOn)

/-- Source: Lei 126/2015 [anexo2] art. 36 n.º 4 (vigor 1900-01-01); Lei 126/2015 [decreto] art. 4 n.º 5
(vigor 1900-01-01). With the election dates of the holder's consecutive prior mandates in the same organ and
function, a new election is allowed iff fewer than two of them count. -/
def mayBeElectedAgain (prior : List Date) : Prop :=
  (prior.filter countsForLimit).length < 2

theorem transitional_four_consecutive :
    mayBeElectedAgain [⟨2011, 10, 15⟩, ⟨2015, 9, 20⟩] ∧
    mayBeElectedAgain [⟨2011, 10, 15⟩, ⟨2015, 9, 20⟩, ⟨2019, 10, 10⟩] ∧
    ¬ mayBeElectedAgain [⟨2011, 10, 15⟩, ⟨2015, 9, 20⟩, ⟨2019, 10, 10⟩, ⟨2023, 10, 10⟩] := by
  unfold mayBeElectedAgain countsForLimit; decide

/-! ## Convergence dietista → nutricionista (`[decreto]` art. 5) -/

inductive Degree | none | bacharelato | licenciatura62
  deriving DecidableEq, Repr

inductive Status | nutricionista | dietistaConverged | dietistaNonConverged
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [decreto] art. 5 n.º 6 (vigor 1900-01-01). End of the three-year window. -/
def convergenceDeadline : Date := ⟨entryIntoForce.y + 3, entryIntoForce.m, entryIntoForce.d⟩

/-- Source: Lei 126/2015 [decreto] art. 5 n.ºs 1, 2 and 6 (vigor 1900-01-01). A convergence request is
admissible iff filed by a membro efetivo dietista, with a licenciatura of art. 62 n.º 1 (a bacharelato does
not suffice), within three years of entry into force. -/
def convergenceAdmissible (effectiveDietista : Bool) (deg : Degree) (requestDate : Date) : Prop :=
  effectiveDietista = true ∧ deg = .licenciatura62 ∧ requestDate ≤ convergenceDeadline

/-- Source: Lei 126/2015 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Opting out is open only to dietistas
(and dietistas estagiários) inscribed as such on the entry-into-force date. -/
def mayOptOut (inscribedAsDietistaOn : Date) : Prop := inscribedAsDietistaOn ≤ entryIntoForce

/-- Source: Lei 126/2015 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Non-converged dietistas may not orient
professional stages. -/
def mayOrientStage : Status → Bool
  | .dietistaNonConverged => false
  | _ => true

/-- Source: Lei 126/2015 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Experience as dietista is kept but not
counted as experience as nutricionista. -/
def nutricionistaExperience (_yearsAsDietista yearsAsNutricionista : Nat) : Nat := yearsAsNutricionista

/-- Source: Lei 126/2015 [decreto] art. 5 n.ºs 7 and 8 (vigor 1900-01-01). Estatuto references to
"nutricionista" reach every status, unless the provision itself provides otherwise. -/
def referenceApplies (provisionExcludes : Bool) : Status → Bool
  | .dietistaNonConverged => !provisionExcludes
  | _ => true

theorem bacharelato_cannot_converge (e : Bool) (d : Date) :
    ¬ convergenceAdmissible e .bacharelato d := by
  intro ⟨_, h, _⟩; cases h

theorem dietista_years_not_counted (a b : Nat) :
    nutricionistaExperience (a + 1) b = nutricionistaExperience 0 b := rfl

/-! ## Conselho geral (`[anexo2]` arts. 6, 15–20) -/

/-- Source: Lei 126/2015 [anexo2] art. 15 n.º 1 (vigor 1900-01-01). The conselho geral has 30 to 50 members. -/
def cgSizeOk (n : Nat) : Prop := 30 ≤ n ∧ n ≤ 50

/-- Absolute majority of a body of `n` members: more than half of them.
Source: Lei 126/2015 [anexo2] art. 6 n.º 2 (vigor 1900-01-01) (change of seat); Lei 126/2015 [anexo2]
art. 16 e), j) (vigor 2024-03-01) (Estatuto amendments, referendum convocation). -/
def absMaj (n f : Nat) : Prop := 2 * f > n

/-- Source: Lei 126/2015 [anexo2] art. 16 e), j) (vigor 2024-03-01). Matters of the conselho geral requiring
an absolute majority. -/
inductive CgMatter | seatChange | estatutoAmendment | referendum | ordinary
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). Default rule: simple majority, abstentions
discounted, provided the yes votes are at least a quarter of those present (`p` present, `f` for, `a`
against). -/
def cgDefault (p f a : Nat) : Prop := f > a ∧ 4 * f ≥ p

/-- Source: Lei 126/2015 [anexo2] art. 16 e), j) (vigor 2024-03-01); Lei 126/2015 [anexo2] art. 6 n.º 2
(vigor 1900-01-01); Lei 126/2015 [anexo2] art. 20 n.º 1 (vigor 1900-01-01). Approval of a CG deliberation. -/
def cgApproved (n p f a : Nat) : CgMatter → Prop
  | .ordinary => cgDefault p f a
  | _ => absMaj n f ∧ f > a

/-- The ¼ floor binds only when abstentions exceed those voting, i.e. more than half abstain. -/
theorem quarter_floor_needs_abstentions (p f a : Nat) (h : f > a) (hv : 2 * (f + a) ≥ p) :
    4 * f ≥ p := by omega

theorem quarter_floor_bites : cgDefault 12 3 1 ∧ ¬ cgDefault 13 3 1 := by
  unfold cgDefault; omega

/-- Absolute majority of the members implies the default rule whenever counts are well formed. -/
theorem absMaj_implies_default (n p f a : Nat) (hp : f + a ≤ p) (hn : p ≤ n) (h : absMaj n f) :
    cgDefault p f a := by unfold absMaj at h; unfold cgDefault; omega

/-- Source: Lei 126/2015 [anexo2] art. 17 n.º 3 (vigor 2024-03-01). The meeting opens at the set hour with at
least half of the effective members, otherwise 30 minutes later with at least a third. -/
def cgQuorum (n presentAtHour presentAfter30 : Nat) : Prop :=
  2 * presentAtHour ≥ n ∨ 3 * presentAfter30 ≥ n

/-- Source: Lei 126/2015 [anexo2] art. 17 n.º 2 (vigor 2024-03-01). Extraordinary session: convened by the
president on his initiative, at the direção's request, or at the request of at least a third of members. -/
def extraordinaryConvened (circumstances presidentInitiative direcaoRequest : Bool)
    (n requesters : Nat) : Prop :=
  circumstances = true ∧ (presidentInitiative = true ∨ direcaoRequest = true ∨ 3 * requesters ≥ n)

/-- Source: Lei 126/2015 [anexo2] art. 17 n.º 4 (vigor 2024-03-01). The accounts meeting for year `y` takes
place after that year and by the end of March of the following year. -/
def accountsMeetingOk (y : Nat) (d : Date) : Prop :=
  (⟨y, 12, 31⟩ : Date) < d ∧ d ≤ (⟨y + 1, 3, 31⟩ : Date)

/-- Smallest attendance and vote that can carry an ordinary deliberation: a twelfth of the members. -/
theorem cg_min_support (n p f a : Nat) (hq : 3 * p ≥ n) (h : cgDefault p f a) : 12 * f ≥ n := by
  unfold cgDefault at h; omega

theorem cg_min_support_witness :
    cgQuorum 30 0 10 ∧ cgDefault 10 3 2 ∧ cgQuorum 50 0 17 ∧ cgDefault 17 5 4 := by
  unfold cgQuorum cgDefault; omega

/-- Source: Lei 126/2015 [anexo2] art. 18 n.ºs 1–2 (vigor 1900-01-01). Convocation sent at least 15 days
ahead (3 in urgency), with agenda, time and place. -/
def convocationOk (urgent : Bool) (sent meeting : Date) (agenda time place : Bool) : Prop :=
  sent.toDays + (if urgent then 3 else 15) ≤ meeting.toDays ∧ agenda = true ∧ time = true ∧ place = true

/-- Source: Lei 126/2015 [anexo2] art. 19 n.º 1 (vigor 1900-01-01). Each member of the mesa (president and two
secretaries) is elected individually by absolute majority of the conselho geral. -/
def mesaElected (n : Nat) (votes : Nat × Nat × Nat) : Prop :=
  absMaj n votes.1 ∧ absMaj n votes.2.1 ∧ absMaj n votes.2.2

/-- Source: Lei 126/2015 [anexo2] art. 19 n.º 2 (vigor 1900-01-01). The first meeting is chaired by the
eldest member (given the members' ages, `chair` is an age of a chair-eligible member). -/
def interimChairOk (ages : List Nat) (chair : Nat) : Prop := chair ∈ ages ∧ ∀ a ∈ ages, a ≤ chair

/-! ## Bastonário and direção (arts. 22, 24, 26) -/

/-- Source: Lei 126/2015 [anexo2] art. 22 n.º 2 (vigor 1900-01-01). At least 10 years of practice. -/
def bastonarioEligible (yearsPractice : Nat) : Prop := 10 ≤ yearsPractice

/-- Source: Lei 126/2015 [anexo2] art. 22 n.º 3 (vigor 1900-01-01). Elected in the first round with an
absolute majority of valid votes; otherwise a runoff two weeks later between the two most voted. -/
def firstRoundElected (w : Nat) (others : List Nat) : Prop := 2 * w > w + Ordens.sumL others

/-- Source: Lei 126/2015 [anexo2] art. 22 n.º 3 (vigor 1900-01-01). Runoff date. -/
def runoffDate (firstRound : Date) : Date := firstRound.addDays 14

theorem runoff_decisive (x y : Nat) (h : x ≠ y) :
    firstRoundElected x [y] ∨ firstRoundElected y [x] := by
  unfold firstRoundElected; simp only [Ordens.sumL]; omega

/-- Source: Lei 126/2015 [anexo2] art. 24 n.º 1 (vigor 1900-01-01). Bastonário, vice-president and an odd
number of vogais, from 3 to 5. -/
def direcaoVogaisOk (v : Nat) : Prop := v % 2 = 1 ∧ 3 ≤ v ∧ v ≤ 5

def direcaoSize (v : Nat) : Nat := v + 2

theorem direcao_sizes (v : Nat) (h : direcaoVogaisOk v) : direcaoSize v = 5 ∨ direcaoSize v = 7 := by
  unfold direcaoVogaisOk at h; unfold direcaoSize; omega

/-- Source: Lei 126/2015 [anexo2] art. 24 n.ºs 3–4 (vigor 1900-01-01). The direção is rejected iff a
rejection proposal by a quarter of the CG members is approved by absolute majority; otherwise ratified. -/
def direcaoRejected (n proposers f : Nat) : Prop := 4 * proposers ≥ n ∧ absMaj n f

/-- Source: Lei 126/2015 [anexo2] art. 24 n.ºs 5–6 (vigor 1900-01-01). After rejection or a censure (absolute
majority) the new team is presented within two weeks; a censure motion is debated no earlier than a week
after presentation. -/
def newTeamDeadline (rejectionOrCensure : Date) : Date := rejectionOrCensure.addDays 14

def censureVoteOk (n f : Nat) (presented voted : Date) : Prop :=
  presented.toDays + 7 ≤ voted.toDays ∧ absMaj n f

/-- Source: Lei 126/2015 [anexo2] art. 26 n.ºs 2–3 (vigor 1900-01-01). Quorum of more than half; simple
majority of those present with the president's casting vote. -/
def direcaoQuorum (m p : Nat) : Prop := 2 * p > m

def direcaoDecides (f a : Nat) (presidentFor : Bool) : Prop :=
  f > a ∨ (f = a ∧ presidentFor = true)

theorem direcao_quorum_min (v : Nat) (h : direcaoVogaisOk v) (p : Nat) :
    direcaoQuorum (direcaoSize v) p ↔ (if v = 3 then 3 else 4) ≤ p := by
  unfold direcaoVogaisOk at h; unfold direcaoQuorum direcaoSize
  have : v = 3 ∨ v = 5 := by omega
  rcases this with rfl | rfl <;> simp <;> omega

/-! ## Conselho jurisdicional (arts. 27, 29) -/

/-- Source: Lei 126/2015 [anexo2] art. 27 n.ºs 1, 4 and 6 (vigor 2024-03-01). Five or seven members; external
members at least a third and never fewer than two; inscribed members need 10 years of practice. -/
def cjSizeOk (n : Nat) : Prop := n = 5 ∨ n = 7

def cjExternalOk (n ext : Nat) : Prop := ext ≤ n ∧ 3 * ext ≥ n ∧ 2 ≤ ext

def cjInscribedEligible (yearsPractice : Nat) : Prop := 10 ≤ yearsPractice

theorem cj_floor_two_redundant (n ext : Nat) (hn : cjSizeOk n) (h : 3 * ext ≥ n) : 2 ≤ ext := by
  unfold cjSizeOk at hn; omega

theorem cj_min_external : cjExternalOk 5 2 ∧ ¬ cjExternalOk 7 2 ∧ cjExternalOk 7 3 := by
  unfold cjExternalOk; omega

/-- Source: Lei 126/2015 [anexo2] art. 29 n.º 2 (vigor 1900-01-01). Majority, no abstention (every present
member votes), casting vote of the president. -/
def cjDecides (present f a : Nat) (presidentFor : Bool) : Prop :=
  f + a = present ∧ (f > a ∨ (f = a ∧ presidentFor = true))

/-! ## Conselho de supervisão (arts. 29-A, 29-B) -/

/-- Source: Lei 126/2015 [anexo2] art. 29-A n.ºs 1, 4 and 5 (vigor 2024-03-01). Five voting members: 2
inscribed, 2 academics not inscribed, 1 co-opted personality; the provedor sits without vote; the president is
elected among non-inscribed members. -/
def supervisionSplit : Nat × Nat × Nat := (2, 2, 1)

def supervisionVoting : Nat := supervisionSplit.1 + supervisionSplit.2.1 + supervisionSplit.2.2

/-- Source: Lei 126/2015 [anexo2] art. 29-A n.º 1 c) (vigor 2024-03-01). Co-option by absolute majority of
the four elected members. -/
def cooptionApproved (f : Nat) : Prop := absMaj 4 f

def supervisionPresidentEligible (inscribed : Bool) : Bool := !inscribed

/-- The 2/2/1 split meets the 40/40/20 % odd-size rule of Lei 2/2013 art. 15-A n.º 3, and co-option needs 3
of the 4 votes. -/
theorem supervision_matches_framework :
    Ordens.splitOk supervisionVoting supervisionSplit.1 supervisionSplit.2.1 supervisionSplit.2.2 ∧
    supervisionVoting % 2 = 1 ∧ (∀ f, cooptionApproved f ↔ 3 ≤ f) := by
  refine ⟨by unfold Ordens.splitOk supervisionVoting supervisionSplit; decide, by decide, ?_⟩
  intro f; unfold cooptionApproved absMaj; omega

inductive Electorate | universalSuffrage | conselhoGeral
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 29-A n.ºs 2–3 (vigor 2024-03-01). The a) and b) members are elected by
universal, direct suffrage. -/
def electorate29A : Electorate := .universalSuffrage

/-- Source: Lei 126/2015 [anexo2] art. 16 c) (vigor 2024-03-01); Lei 126/2015 [anexo2] art. 17 n.º 1 a)
(vigor 2024-03-01). The conselho geral elects "os membros eleitos que compõem o conselho de supervisão". -/
def electorate16c : Electorate := .conselhoGeral

/-- Finding that depends on the reading: if art. 29-A n.º 2 and art. 16 c) are applied together, no
electorate satisfies both. No defect if Lei 2/2013 arts. 15-A n.º 4 and 52 n.º 1 decide for the
direct election. -/
theorem supervision_no_common_electorate : ¬ ∃ e : Electorate, e = electorate29A ∧ e = electorate16c := by
  intro ⟨e, h1, h2⟩; rw [h1] at h2; cases h2

/-- Source: Lei 126/2015 [anexo2] art. 29-B n.º 2 b) (vigor 2024-03-01). The binding A3ES opinion is due
within 120 days of the request. -/
def a3esOpinionDue (request : Date) : Date := request.addDays 120

/-- Source: Lei 126/2015 [anexo2] art. 29-B n.º 2 a), h) (vigor 2024-03-01). Stage rules, access fees and
organ remuneration are set by the supervisory council only on a direção proposal previously approved by the
conselho geral. -/
def supervisionActValid (direcaoProposal cgPriorApproval : Bool) : Bool :=
  direcaoProposal && cgPriorApproval

/-! ## Conselho fiscal (art. 30) -/

/-- Source: Lei 126/2015 [anexo2] art. 30 n.ºs 1–2 (vigor 2024-03-01). President, vogal and ROC, elected by
the conselho geral by three fifths, on the bastonário's proposal. -/
def cfMembers : Nat := 3

def cfElected (n f : Nat) (proposedByBastonario : Bool) : Prop :=
  proposedByBastonario = true ∧ 5 * f ≥ 3 * n

theorem cf_stricter_than_absMaj (n f : Nat) (hn : 0 < n) (h : cfElected n f true) : absMaj n f := by
  obtain ⟨_, h⟩ := h; unfold absMaj; omega

theorem cf_gap_30 : absMaj 30 16 ∧ ¬ cfElected 30 17 true ∧ cfElected 30 18 true := by
  unfold absMaj cfElected; decide

/-! ## Exercise conditions (art. 11) -/

/-- Source: Lei 126/2015 [anexo2] art. 11 n.º 1 b) (vigor 1900-01-01). Executive members who are employees:
credit of 24 working days a year, usable in half-days (48 half-days). -/
def executiveCreditOk (halfDaysUsedInYear : Nat) : Prop := halfDaysUsedInYear ≤ 2 * 24

/-- Source: Lei 126/2015 [anexo2] art. 11 n.º 2 (vigor 1900-01-01). Non-executive members: 24 justified
absences, counted as service except for pay. -/
def nonExecutiveAbsencesOk (absences : Nat) : Prop := absences ≤ 24

/-- Source: Lei 126/2015 [anexo2] art. 11 n.ºs 3–4 (vigor 1900-01-01). Notice to the employer at least five
days ahead, or, for extraordinary meetings, as soon as they are convened. -/
def employerNoticeOk (extraordinary : Bool) (noticeDays : Nat) (sentOnConvocation : Bool) : Prop :=
  if extraordinary then sentOnConvocation = true else 5 ≤ noticeDays

/-! ## Mandates (arts. 36–38) -/

/-- Source: Lei 126/2015 [anexo2] art. 36 n.ºs 1–2 (vigor 1900-01-01). Mandate begins on 1 November of the
election cycle `y`; if the organs are not elected in time, functions start on the 8th day after election. -/
def mandateStart (y : Nat) (electedOn : Date) (timely : Bool) : Date :=
  if timely then ⟨y, 11, 1⟩ else electedOn.addDays 8

/-- Source: Lei 126/2015 [anexo2] art. 36 n.º 1 (vigor 1900-01-01). Four-year mandate: last day 31 October
four years later. -/
def mandateEnd (y : Nat) : Date := ⟨y + 4, 10, 31⟩

/-- Source: Lei 126/2015 [anexo2] art. 41 n.º 1 (vigor 1900-01-01). Regular elections, simultaneous for all
organs, at the latest two weeks before the end of the mandate. -/
def regularElectionOk (election mandateEndDay : Date) : Prop :=
  election.toDays + 14 ≤ mandateEndDay.toDays

/-- With "atempadamente" read as art. 41 n.º 1's deadline, a late election on 20 October 2027 puts the start
of functions (28 October) before the 1 November start of the mandate. -/
theorem late_start_before_mandate :
    ¬ regularElectionOk ⟨2027, 10, 20⟩ (mandateEnd 2023) ∧
    mandateStart 2027 ⟨2027, 10, 20⟩ false = ⟨2027, 10, 28⟩ ∧
    (⟨2027, 10, 28⟩ : Date) < ⟨2027, 11, 1⟩ := by
  unfold regularElectionOk mandateEnd mandateStart; decide

/-- Source: Lei 126/2015 [anexo2] art. 37 n.º 2 (vigor 1900-01-01). Any member other than the bastonário may
request a reasoned suspension; total suspension within one mandate ≤ six months. -/
def suspensionOk (isBastonario fundamentado : Bool) (monthsAlready monthsRequested : Nat) : Prop :=
  isBastonario = false ∧ fundamentado = true ∧ monthsAlready + monthsRequested ≤ 6

inductive VacancyOutcome | normal | interimElection | continueWithRemaining
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 38 n.º 4 (vigor 1900-01-01). Vacancy of more than half of a directly
elected collegial organ (after all substitutions) forces interim elections, unless less than a year of mandate
remains, in which case the organ works with the remaining members if they are at least a third. -/
def vacancyOutcome (total vacant daysLeft daysInYear : Nat) : VacancyOutcome :=
  if 2 * vacant > total then
    if daysLeft < daysInYear ∧ 3 * (total - vacant) ≥ total then .continueWithRemaining
    else .interimElection
  else .normal

/-- Source: Lei 126/2015 [anexo2] art. 38 n.ºs 2–3 (vigor 1900-01-01). Vacancy of the bastonário always leads
to interim elections; loss of mandate for excess absences, an ineligibility sanction or incompatibility. -/
def bastonarioVacancyOutcome : VacancyOutcome := .interimElection

def losesMandate (excessAbsences ineligibilitySanction incompatibility : Bool) : Bool :=
  excessAbsences || ineligibilitySanction || incompatibility

theorem vacancy_outcome_total (t v d y : Nat) (hv : 2 * v > t) :
    vacancyOutcome t v d y ≠ .normal := by
  unfold vacancyOutcome; simp only [hv, if_true]; split <;> simp

theorem vacancy_continue_band :
    vacancyOutcome 7 4 100 365 = .continueWithRemaining ∧
    vacancyOutcome 7 5 100 365 = .interimElection ∧
    vacancyOutcome 7 4 400 365 = .interimElection := by decide

/-! ## Elections (arts. 41, 43, 45) -/

/-- Source: Lei 126/2015 [anexo2] art. 41 n.º 2 (vigor 1900-01-01). Interim elections by the 60th day after the
fact that caused them. -/
def interimElectionOk (fact election : Date) : Prop :=
  fact.toDays < election.toDays ∧ election.toDays ≤ fact.toDays + 60

/-- Source: Lei 126/2015 [anexo2] art. 43 n.º 5 (vigor 2024-03-01). Candidacies filed at least 60 days before
the election date. -/
def candidacyTimely (filed election : Date) : Prop := filed.toDays + 60 ≤ election.toDays

/-- FINDING: for an interim election, a timely candidacy is filed no later than the triggering fact. -/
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

inductive Organ | bastonario | conselhoJurisdicional | otherCollegial
  deriving DecidableEq, Repr

/-- Source: Lei 126/2015 [anexo2] art. 43 n.ºs 2–3 (vigor 2024-03-01). Lists for collegial organs need 50
subscribers; candidacies for bastonário and the conselho jurisdicional need 100. -/
def minSubscribers : Organ → Nat
  | .bastonario => 100
  | .conselhoJurisdicional => 100
  | .otherCollegial => 50

/-- Source: Lei 126/2015 [anexo2] art. 43 n.º 6 (vigor 2024-03-01). Each sex at least 40 % of the list, unless
the less represented sex is under 20 % of the electorate (`lessRep` of `electorate`). -/
def listGenderOk (n w lessRep electorate : Nat) : Prop :=
  100 * lessRep < 20 * electorate ∨ Ordens.genderOk n w

/-- Source: Lei 126/2015 [anexo2] art. 43 n.º 7 (vigor 2024-03-01). Ineligible: public-service managers,
members of the governing bodies of the sector's unions or employers' associations, senior managers. -/
def eligible (publicManager unionOrEmployerBody seniorManager : Bool) : Bool :=
  !(publicManager || unionOrEmployerBody || seniorManager)

/-- Regular elections: a candidacy must be in at least 74 days before the end of the mandate. -/
theorem regular_candidacy_lead (filed election endDay : Date)
    (he : regularElectionOk election endDay) (hc : candidacyTimely filed election) :
    filed.toDays + 74 ≤ endDay.toDays := by
  unfold regularElectionOk at he; unfold candidacyTimely at hc; omega

/-- Source: Lei 126/2015 [anexo2] art. 45 n.º 2 (vigor 1900-01-01). A complaint about the electoral roll is
lodged within the 8 days following posting; the commission decides within 48 hours. -/
def rollComplaintTimely (posted lodged : Date) : Prop :=
  posted.toDays < lodged.toDays ∧ lodged.toDays ≤ posted.toDays + 8

def rollDecisionTimely (hoursAfterComplaint : Nat) : Prop := hoursAfterComplaint ≤ 48

end Law.Acts.Lei_126_2015.P015
