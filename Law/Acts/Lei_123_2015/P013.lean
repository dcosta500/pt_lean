import Law.Common
import Law.Profissoes.Ordens
import Law.Majorias.Votes

/-!
# Lei n.º 123/2015 (Estatuto da Ordem dos Engenheiros, OE) — batch 013

Articles formalized:
* `decreto` art. 4 (180-day deadline to amend incompatible regulations, caducidade; old compatible
  regulations survive) and art. 8 (entry into force 120 days after publication).
* `anexo` (Estatuto da OE): arts. 8, 12, 16, 17, 27-A, 38, 39, 40, 40-A, 41, 42, 43, 47, 48, 49, 50,
  52, 57, 59, 62.
Triaged: none.

## Modelling choices and readings
* Publication 2015-09-02 is taken from the DB header of the act (DR n.º 171/2015). Art. 8: entry into
  force = publication + 120 days = 2015-12-31; art. 4 n.º 1 deadline = entry into force + 180 days
  = 2016-06-28.
* Periods in days via `Law.Date.toDays`. Meeting frequencies ("pelo menos uma vez por mês / trimestre /
  bimestre") are modelled on the months (1–12) of a year in which the organ met: every block of
  `p` months must contain a meeting (`meetsEvery`).
* Convening: "mediante solicitação da maioria absoluta dos seus membros" = 2·requesters > members.
* Quorum "maioria absoluta dos membros" = 2·present > members; "um terço" = 3·present ≥ members;
  "maioria dos membros presentes" = 2·for > present; "maioria simples" = for > against
  (`Votes.plurality`); casting vote (arts. 38 n.º 2 n), 43 n.º 7, 48 n.º 8, 52 n.º 7) breaks ties only.
* Arts. 16–17 (qualification levels): `Eng` records the degree held, whether a prior engineering
  licenciatura exists, and years of proven experience. Art. 17 n.º 2 b) "Não sendo titulares da
  qualificação académica mencionada na alínea anterior" is read as the whole qualification of a)
  (master *with* prior licenciatura, or recognised foreign degree) — `seniorEligible`. The other
  reading (b) excludes every master holder) is `seniorEligibleNarrow`.
* Art. 59 n.º 3 is compared with Lei 2/2013 art. 16 n.º 2 through `Ordens.lappCap`: the president of a
  regional conselho diretivo is a member of an executive organ (5 years).
* Art. 62 is combined with art. 63 (outside this batch, read from the DB: no more than two
  consecutive mandates in the same office) and compared with Lei 2/2013 art. 15 n.º 5 through
  `Ordens.lappMandateOk`.
* Art. 57 n.º 1 "com frequência não inferior a três anos" is read as at least one congress every three
  years (gap between consecutive congress years ≤ 3).

## Findings
None.

## Notes (not findings)
* `oe_seniority_within_lapp`: art. 59 n.º 3 respects the caps of Lei 2/2013 art. 16 n.º 2 under both
  readings of "presidente". `oe_mandates_within_lapp`: arts. 62–63 respect Lei 2/2013 art. 15 n.º 5
  (at most 72 consecutive months, `oe_max_tenure`).
* `cs_split_matches_lapp`: the conselho de supervisão (2 / 2 / 1) meets the 40/40/20 rule of
  Lei 2/2013 art. 15-A n.º 3. `cs_request_readings_differ`: whether the non-voting provedor
  (art. 40-A n.º 8) counts among "seus membros" for n.º 6 changes the request threshold from 3 to 4.
* Art. 16 n.ºs 1–2: a pre-Bologna licenciado admitted through art. 3 of the decreto satisfies art. 15
  n.º 1 a) (so n.º 1, level 1) and is named in n.º 2 (level 2); resolved by specialty in favour of
  n.º 2 (`preBologna_overlap`).
* Art. 17 n.º 2: under the narrow reading of b), a Portuguese master without a prior engineering
  licenciatura could never be senior nor conselheiro (`narrow_reading_excludes_forever`); the
  ordinary reading avoids this, so it is not reported as a finding.
* Art. 40 n.º 5 delegates "a subalínea ee) do n.º 3" — ee) is an alínea; harmless slip. Art. 48 n.º 2
  has two alíneas «s)» (the second follows t)), so the delegation of "s)" in n.º 4 is ambiguous
  between approving regional agreements and approving the regimento. Art. 50 shows two n.º 1 (old and
  new wording): DB artefact, the second (with the non-inscribed personality) is modelled. Art. 52
  n.ºs 1 and 6 repeat the bimonthly meeting rule. Art. 42 n.ºs 1–2 repeat the composition.
* `ar_min_winning`: at second call the assembleia de representantes (77 members) deliberates with
  26 present and 14 votes (18 % of the assembly). `caq_full_no_tie`: the conselho de admissão e
  qualificação (1 + 2 per speciality) is odd, so its casting vote matters only with absences or
  abstentions.

## Left out
Pure competence lists (art. 38 n.º 2 except j), n), p); art. 39 n.º 5; art. 40 n.º 3; art. 40-A n.º 10;
arts. 41 n.º 3, 42 n.º 5, 43 n.º 3, 47 n.º 2, 48 n.º 2, 49 n.º 2, 50 n.º 3, 52 n.º 4 except c)), places
of meetings (art. 39 n.ºs 3–4), art. 8 n.º 1 (reference to Lei 9/2009), art. 27-A n.ºs 1–2 (content
of the limited competences, left to regulation), art. 57 n.º 3.
-/

namespace Law.Acts.Lei_123_2015.P013

open Law
open Law.Profissoes
open Law.Majorias

/-! ## Generic helpers -/

/-- `act` happens on or after `trigger` and at most `k` calendar days later. -/
def withinDays (trigger act : Date) (k : Nat) : Prop :=
  trigger.toDays ≤ act.toDays ∧ act.toDays ≤ trigger.toDays + k

/-- Every block of `p` months of the year (months 1–12) contains a meeting month. -/
def meetsEvery (p : Nat) (months : List Nat) : Bool :=
  (List.range (12 / p)).all fun k => months.any fun m => k * p < m && m ≤ (k + 1) * p

/-- Convened by the president on his own initiative, or at the request of the absolute majority of the
members. -/
def convokable (members requesters : Nat) (presidentInitiative : Bool) : Prop :=
  presidentInitiative = true ∨ 2 * requesters > members

/-- Outcome of a vote with a casting vote for the president: passes on more votes for than against,
or on a tie when the president voted in favour and holds the casting vote. -/
def passesWithCasting (forV against : Nat) (casting presidentFor : Bool) : Prop :=
  Votes.plurality forV against ∨ (forV = against ∧ casting = true ∧ presidentFor = true)

/-! ## Decreto: entry into force and transitional regulations -/

/-- Publication of Lei 123/2015 (DR n.º 171/2015, Série I, 2015-09-02), from the DB header. -/
def publication : Date := ⟨2015, 9, 2⟩

/-- Source: Lei 123/2015 [decreto] art. 8 (vigor 1900-01-01). Entry into force 120 days after
publication. -/
def entryIntoForce : Date := Date.addDays publication 120

example : entryIntoForce = ⟨2015, 12, 31⟩ := by decide +kernel

/-- Source: Lei 123/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Last day to amend regulations of the
Order that contravene Lei 2/2013 or the Estatuto: 180 days after entry into force. -/
def amendmentDeadline : Date := Date.addDays entryIntoForce 180

example : amendmentDeadline = ⟨2016, 6, 28⟩ := by decide +kernel

/-- Status of a provision of a regulation of the Order. -/
inductive ProvStatus
  | inForce | lapsed
  deriving DecidableEq, Repr

/-- Source: Lei 123/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). A provision affected by
incompatibility that was not amended by the deadline lapses ("caducidade") once the deadline has
passed. -/
def provisionStatus (incompatible : Bool) (amendedOn : Option Date) (today : Date) : ProvStatus :=
  if incompatible then
    match amendedOn with
    | some a => if a.toDays ≤ amendmentDeadline.toDays then .inForce
                else if today.toDays ≤ amendmentDeadline.toDays then .inForce else .lapsed
    | none => if today.toDays ≤ amendmentDeadline.toDays then .inForce else .lapsed
  else .inForce

/-- Source: Lei 123/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Regulations approved under the
former Estatuto (DL 119/92) that do not contravene Lei 2/2013 or the new Estatuto stay in force until
the new regulations are published. -/
def oldRegulationInForce (compatible : Bool) (newPublished : Option Date) (today : Date) : Prop :=
  compatible = true ∧ match newPublished with
    | some p => today.toDays < p.toDays
    | none => True

/-- An incompatible provision never amended lapses exactly from 2016-06-29. -/
theorem unamended_lapses_iff (today : Date) :
    provisionStatus true none today = .lapsed ↔ amendmentDeadline.toDays < today.toDays := by
  unfold provisionStatus
  by_cases h : today.toDays ≤ amendmentDeadline.toDays <;> simp [h] <;> omega

/-! ## Anexo art. 8 — right of establishment -/

/-- Source: Lei 123/2015 [anexo] art. 8 n.ºs 2-3 (vigor 2024-04-01). A professional acting within an
associative organisation must identify it in the recognition request; if the fact occurs after the
request, the identification is due within 60 days (counted from the fact). -/
def organisationIdentifiedOk (request fact : Date) (identifiedInRequest : Bool)
    (identification : Option Date) : Prop :=
  if fact.toDays ≤ request.toDays then identifiedInRequest = true
  else ∃ d, identification = some d ∧ withinDays fact d 60

/-- Source: Lei 123/2015 [anexo] art. 8 n.º 4 (vigor 2024-04-01). Exceptional, transitional
attribution of the engineer title to third-country graduates: needs recognition by an EU Member State,
the hearing of the Order and a ministerial despacho (discretionary). -/
def thirdCountryTitle (recognisedByMemberState orderHeard despacho : Bool) : Bool :=
  recognisedByMemberState && orderHeard && despacho

/-! ## Anexo art. 12 — associative organisations of other Member States -/

/-- Source: Lei 123/2015 [anexo] art. 12 n.ºs 1-2 (vigor 2024-04-01). A permanent representation of an
EU/EEA organisation of professionals equated to engineers is equated to a sociedade de engenheiros
when its manager is a professional and the voting capital (or, without share capital, the voting
rights) belongs mostly to the professionals and/or qualifying organisations. -/
def equatedToSociety (euEea managerIsProfessional hasCapital : Bool)
    (votingCapitalQualified votingCapitalTotal votesQualified votesTotal : Nat) : Prop :=
  euEea = true ∧ managerIsProfessional = true ∧
    (if hasCapital then 2 * votingCapitalQualified > votingCapitalTotal
     else 2 * votesQualified > votesTotal)

/-! ## Anexo arts. 16–17 — qualification levels -/

inductive Degree
  | licenciatura   -- art. 15 n.º 1 a) (or art. 3 of the decreto)
  | mestrado       -- Portuguese master in engineering
  | foreignHigher  -- foreign higher degree with equivalence / recognition at master level
  deriving DecidableEq, Repr

structure Eng where
  degree : Degree
  /-- previous licenciatura in engineering or related sciences (art. 17 n.º 2 a)) -/
  priorLic : Bool
  /-- years of proven experience in engineering -/
  years : Nat
  /-- the 10 years include the engineering works of art. 7 n.º 1 (art. 16 n.º 3 a)) -/
  qualifyingWorks : Bool
  deriving DecidableEq, Repr

/-- Master-level qualification (art. 16 n.º 3 b), art. 17 n.º 3 a)). -/
def Eng.masterLevel (e : Eng) : Bool := e.degree != .licenciatura

/-- Source: Lei 123/2015 [anexo] art. 16 n.ºs 1-3 (vigor 2024-04-01). Level 2 if admitted with a master
(art. 15 n.º 2) or under art. 3 of the decreto; a level-1 engineer becomes level 2 with 10 years of
effective experience including the works of art. 7 n.º 1, or with a master. -/
def level2 (e : Eng) (admittedUnderDecreto3 : Bool) : Bool :=
  e.masterLevel || admittedUnderDecreto3 || (decide (10 ≤ e.years) && e.qualifyingWorks)

/-- Qualification of art. 17 n.º 2 a): Portuguese master with prior licenciatura, or recognised foreign
higher degree. -/
def Eng.seniorQualA (e : Eng) : Bool :=
  (e.degree == .mestrado && e.priorLic) || e.degree == .foreignHigher

/-- Source: Lei 123/2015 [anexo] art. 17 n.º 2 (vigor 2024-04-01). Engenheiro sénior: qualification a)
and 5 years, or (without it) 10 years of proven experience. -/
def seniorEligible (e : Eng) : Bool :=
  (e.seniorQualA && decide (5 ≤ e.years)) || (!e.seniorQualA && decide (10 ≤ e.years))

/-- Narrow reading of art. 17 n.º 2 b): "a qualificação académica" = the master degree itself. -/
def seniorEligibleNarrow (e : Eng) : Bool :=
  (e.seniorQualA && decide (5 ≤ e.years)) || (!e.masterLevel && decide (10 ≤ e.years))

/-- Source: Lei 123/2015 [anexo] art. 17 n.º 3 (vigor 2024-04-01). Engenheiro conselheiro: a senior
with a master-level degree and 15 years, or (without it) 20 years. -/
def conselheiroEligible (e : Eng) : Bool :=
  seniorEligible e &&
    ((e.masterLevel && decide (15 ≤ e.years)) || (!e.masterLevel && decide (20 ≤ e.years)))

/-- Seniority levels are monotone in experience. -/
theorem senior_monotone (e : Eng) (k : Nat) (h : seniorEligible e = true) :
    seniorEligible { e with years := e.years + k } = true := by
  cases e with
  | mk d p y w =>
    simp only [seniorEligible, Eng.seniorQualA] at *
    cases d <;> cases p <;> simp_all <;> omega

/-- Nobody needs more than 10 years to be senior, nor more than 20 to be conselheiro. -/
theorem senior_by_ten (e : Eng) (h : 10 ≤ e.years) : seniorEligible e = true := by
  cases e with
  | mk d p y w =>
    simp only [seniorEligible, Eng.seniorQualA] at *
    cases d <;> cases p <;> simp_all <;> omega

theorem conselheiro_by_twenty (e : Eng) (h : 20 ≤ e.years) : conselheiroEligible e = true := by
  have hs := senior_by_ten e (by omega)
  cases e with
  | mk d p y w =>
    simp only [conselheiroEligible, Eng.masterLevel] at *
    rw [hs]; cases d <;> simp_all <;> omega

/-- A Portuguese master without a prior engineering licenciatura is never senior under the narrow
reading of art. 17 n.º 2 b), whatever the experience; under the ordinary reading, at 10 years. -/
theorem narrow_reading_excludes_forever (y : Nat) (b : Bool) :
    seniorEligibleNarrow ⟨.mestrado, false, y, b⟩ = false ∧
    (10 ≤ y → seniorEligible ⟨.mestrado, false, y, b⟩ = true) := by
  constructor
  · simp [seniorEligibleNarrow, Eng.seniorQualA, Eng.masterLevel]
  · intro h; simp [seniorEligible, Eng.seniorQualA]; omega

/-- Art. 16 n.ºs 1–2 overlap: a pre-Bologna licenciado admitted via art. 3 holds a degree counted under
art. 15 n.º 1 a) (level-1 route) and is still level 2. -/
theorem preBologna_overlap (y : Nat) (w : Bool) :
    (⟨.licenciatura, false, y, w⟩ : Eng).masterLevel = false ∧ level2 ⟨.licenciatura, false, y, w⟩ true = true := by
  simp [Eng.masterLevel, level2]

/-! ## Anexo art. 27-A — first year as effective member -/

/-- Source: Lei 123/2015 [anexo] art. 27-A n.ºs 1, 3, 4 (vigor 1900-01-01). During the first year (12
months) as effective member the engineer has limited competences (remunerated, n.º 3), unless the
conselho de supervisão grants a reasoned request of a member with 5 years of proven experience and the
degrees of art. 15 n.º 1 or 2. -/
def limitedCompetences (monthsAsMember yearsExperience : Nat) (art15Degree requestGranted : Bool) :
    Bool :=
  decide (monthsAsMember < 12) &&
    !(decide (5 ≤ yearsExperience) && art15Degree && requestGranted)

/-! ## Anexo art. 38 — bastonário -/

/-- Source: Lei 123/2015 [anexo] art. 38 n.º 2 j) e n) (vigor 2024-04-01). The bastonário votes only in
the organs where the Estatuto gives him a vote, and has a casting vote where he votes and presides. -/
def bastonarioDecides (hasVote presides : Bool) (forV against : Nat) (bastonarioFor : Bool) : Prop :=
  passesWithCasting forV against (hasVote && presides) (hasVote && bastonarioFor)

/-- Source: Lei 123/2015 [anexo] art. 38 n.º 2 p) (vigor 2024-04-01). In urgent cases the bastonário may
exercise the powers of the conselho diretivo nacional; ratification may be required by the majority of
its members (11, art. 40 n.º 1). -/
def urgentActRatificationRequired (urgent : Bool) (requesters : Nat) : Prop :=
  urgent = true ∧ 2 * requesters > 11

/-! ## Anexo art. 39 — assembleia de representantes -/

/-- Source: Lei 123/2015 [anexo] art. 39 n.º 1 (vigor 2024-04-01). 72 elected members plus the five
presidents of the regional assembly mesas. -/
def arMembers : Nat := 72 + 5

/-- Source: Lei 123/2015 [anexo] art. 39 n.º 9 (vigor 2024-04-01). Quorum: absolute majority of the
members; half an hour after the scheduled time, at least one third. -/
def arQuorum (present : Nat) (halfHourLater : Bool) : Prop :=
  2 * present > arMembers ∨ (halfHourLater = true ∧ 3 * present ≥ arMembers)

/-- Source: Lei 123/2015 [anexo] art. 39 n.ºs 9-10 (vigor 2024-04-01). A deliberation needs quorum and
the favourable vote of the majority of the members present. -/
def arPasses (present forV : Nat) (halfHourLater : Bool) : Prop :=
  arQuorum present halfHourLater ∧ Votes.absPresent present forV ∧ forV ≤ present

/-- Source: Lei 123/2015 [anexo] art. 39 n.º 6 a) (vigor 2024-04-01). Ordinary sessions: by 25 March
(report and accounts) and by 20 December (plan and budget) of each year. -/
def arOrdinaryOk (y : Nat) (accounts budget : Date) : Prop :=
  accounts.y = y ∧ accounts ≤ ⟨y, 3, 25⟩ ∧ budget.y = y ∧ budget ≤ ⟨y, 12, 20⟩

/-- Source: Lei 123/2015 [anexo] art. 39 n.ºs 6 b) e 7 (vigor 2024-04-01). Extraordinary meeting: at
the president's decision, or at the request of the bastonário, the CDN, the conselho fiscal nacional,
the conselho jurisdicional, a regional assembly or one third of the members; convened within 60 days
of the decision or request. -/
def arExtraordinaryOk (presidentDecision organRequest : Bool) (memberRequesters : Nat)
    (trigger convocation : Date) : Prop :=
  (presidentDecision = true ∨ organRequest = true ∨ 3 * memberRequesters ≥ arMembers) ∧
    withinDays trigger convocation 60

theorem ar_quorum_thresholds (p : Nat) :
    (arQuorum p false ↔ 39 ≤ p) ∧ (arQuorum p true ↔ 26 ≤ p) := by
  unfold arQuorum arMembers; constructor <;> constructor <;> intro h <;> simp_all <;> omega

/-- The smallest winning coalition: 14 of 77 votes at second call. -/
theorem ar_min_winning :
    (∀ p f, arPasses p f true → 14 ≤ f) ∧ arPasses 26 14 true := by
  unfold arPasses arQuorum Votes.absPresent arMembers
  constructor
  · intro p f h; omega
  · decide

/-! ## Anexo art. 40 — conselho diretivo nacional -/

/-- Source: Lei 123/2015 [anexo] art. 40 n.º 1 (vigor 2024-04-01). Bastonário, two vice-presidents,
president and secretary of the Norte, Centro and Sul boards, presidents of the Açores and Madeira
boards. -/
def cdnMembers : Nat := 1 + 2 + 2 * 3 + 2

/-- Source: Lei 123/2015 [anexo] art. 40 n.º 2 a) e c) (vigor 2024-04-01), with art. 38 n.º 2 n). Quorum
of the majority of members, simple majority, bastonário's casting vote. -/
def cdnPasses (present forV against : Nat) (bastonarioFor : Bool) : Prop :=
  2 * present > cdnMembers ∧ forV + against ≤ present ∧
    passesWithCasting forV against true bastonarioFor

/-- Source: Lei 123/2015 [anexo] art. 40 n.º 7 (vigor 2024-04-01). Convened by the bastonário (own
initiative or request of the absolute majority of members); meets at least once a month. -/
def cdnMeetingsOk (meetingMonths : List Nat) : Prop := meetsEvery 1 meetingMonths = true

def cdnConvokable (requesters : Nat) (init : Bool) : Prop := convokable cdnMembers requesters init

theorem cdn_size_quorum (p : Nat) : cdnMembers = 11 ∧ (2 * p > cdnMembers ↔ 6 ≤ p) := by
  unfold cdnMembers; omega

/-- With quorum, one favourable vote and five abstentions suffice ("maioria simples"). -/
theorem cdn_one_vote_suffices : cdnPasses 6 1 0 false := by
  unfold cdnPasses passesWithCasting Votes.plurality cdnMembers; decide

/-! ## Anexo art. 40-A — conselho de supervisão -/

/-- Source: Lei 123/2015 [anexo] art. 40-A n.ºs 2, 5, 8 (vigor 1900-01-01). Five voting members (two
inscribed, two from higher education, one co-opted personality), plus the provedor without vote. -/
def csInscribed : Nat := 2
def csAcademic : Nat := 2
def csCoopted : Nat := 1
def csVoting : Nat := csInscribed + csAcademic + csCoopted

/-- Source: Lei 123/2015 [anexo] art. 40-A n.º 2 c) (vigor 1900-01-01). The personality is co-opted by
the absolute majority of the remaining (four) voting members. -/
def csCooptionOk (votes : Nat) : Prop := 2 * votes > csInscribed + csAcademic

/-- Source: Lei 123/2015 [anexo] art. 40-A n.º 5 (vigor 1900-01-01). The president is chosen among the
non-inscribed members by simple majority at the first meeting. -/
def csPresidentOk (candidateInscribed : Bool) (forV against : Nat) : Prop :=
  candidateInscribed = false ∧ Votes.plurality forV against

/-- Source: Lei 123/2015 [anexo] art. 40-A n.º 6 (vigor 1900-01-01). Convened by the president, or at
the request of the absolute majority of its members; `withProvedor` selects whether the non-voting
provedor (n.º 8) counts as a member. -/
def csConvokable (withProvedor : Bool) (requesters : Nat) (init : Bool) : Prop :=
  convokable (csVoting + if withProvedor then 1 else 0) requesters init

/-- Source: Lei 123/2015 [anexo] art. 40-A n.º 9 (vigor 1900-01-01). Advising jurists need more than
five years of professional experience. -/
def csJuristOk (years : Nat) : Prop := 5 < years

theorem cs_split_matches_lapp : Ordens.splitOk csVoting csInscribed csAcademic csCoopted := by
  unfold Ordens.splitOk csVoting csInscribed csAcademic csCoopted; decide

theorem cs_coopt_three : ∀ v, csCooptionOk v ↔ 3 ≤ v := by
  intro v; unfold csCooptionOk csInscribed csAcademic; omega

theorem cs_request_readings_differ :
    csConvokable false 3 false ∧ ¬ csConvokable true 3 false ∧ csConvokable true 4 false := by
  unfold csConvokable convokable csVoting csInscribed csAcademic csCoopted; decide

/-! ## Anexo arts. 41–43 — national councils -/

/-- Source: Lei 123/2015 [anexo] art. 41 n.ºs 1-2, 4 (vigor 2024-04-01). Conselho fiscal nacional:
president and one elected vogal plus a statutory auditor; meets at least once a quarter. -/
def cfnMembers : Nat := 2 + 1

def cfnMeetingsOk (meetingMonths : List Nat) : Prop := meetsEvery 3 meetingMonths = true

/-- Source: Lei 123/2015 [anexo] art. 42 n.ºs 1-2 (vigor 2024-04-01). Conselho jurisdicional: seven
members (president, vice-president, five vogais), at least two non-inscribed personalities. -/
def cjCompositionOk (members nonInscribed : Nat) : Prop := members = 1 + 1 + 5 ∧ 2 ≤ nonInscribed ∧
  nonInscribed ≤ members

/-- Source: Lei 123/2015 [anexo] art. 42 n.º 6 (vigor 2024-04-01). Advising jurists need more than five
years of professional experience. -/
def cjJuristOk (years : Nat) : Prop := 5 < years

theorem cj_at_most_five_inscribed (m n : Nat) (h : cjCompositionOk m n) : m - n ≤ 5 := by
  unfold cjCompositionOk at h; omega

/-- Source: Lei 123/2015 [anexo] art. 43 n.º 1 (vigor 2024-04-01). Conselho de admissão e
qualificação: the bastonário plus two elected members per recognised speciality. -/
def caqMembers (specialities : Nat) : Nat := 1 + 2 * specialities

/-- Source: Lei 123/2015 [anexo] art. 43 n.ºs 6-7 (vigor 2024-04-01). Meets at least once a quarter;
the president has a casting vote. -/
def caqPasses (forV against : Nat) (presidentFor : Bool) : Prop :=
  passesWithCasting forV against true presidentFor

def caqMeetingsOk (meetingMonths : List Nat) : Prop := meetsEvery 3 meetingMonths = true

/-- With every member present and voting for or against, no tie can arise. -/
theorem caq_full_no_tie (k f a : Nat) (h : f + a = caqMembers k) : f ≠ a := by
  unfold caqMembers at h; omega

/-! ## Anexo arts. 47–50 — regions -/

/-- Source: Lei 123/2015 [anexo] art. 47 n.ºs 4-5 (vigor 2024-04-01). Electoral sessions every three
years in February; yearly sessions by 10 March (accounts) and by 30 November (budget). -/
def raElectionOk (lastElectionYear d : Date) : Prop := d.m = 2 ∧ d.y = lastElectionYear.y + 3

def raOrdinaryOk (y : Nat) (accounts budget : Date) : Prop :=
  accounts.y = y ∧ accounts ≤ ⟨y, 3, 10⟩ ∧ budget.y = y ∧ budget ≤ ⟨y, 11, 30⟩

/-- Source: Lei 123/2015 [anexo] art. 47 n.º 6 (vigor 2024-04-01). Extraordinary meeting when the
regional conselho diretivo or conselho fiscal deems it necessary, or at the request of at least 5 %
or 100 effective members in full rights. -/
def raExtraordinary (councilInitiative : Bool) (members requesters : Nat) : Prop :=
  councilInitiative = true ∨ 20 * requesters ≥ members ∨ 100 ≤ requesters

/-- In regions above 2 000 members the 100-member route is the binding one. -/
theorem ra_hundred_suffices (n : Nat) (h : 2000 < n) :
    raExtraordinary false n 100 ∧ ¬ 20 * 100 ≥ n := by
  unfold raExtraordinary; omega

/-- Source: Lei 123/2015 [anexo] art. 48 n.ºs 1, 8-9 (vigor 2024-04-01). Regional conselho diretivo:
president, vice-president, secretary, treasurer and three vogais of different specialities; casting
vote of the president; meets at least monthly. -/
def rcdCompositionOk (vogalSpecialities : List Nat) : Prop :=
  vogalSpecialities.length = 3 ∧ vogalSpecialities.Nodup

def rcdPasses (forV against : Nat) (presidentFor : Bool) : Prop :=
  passesWithCasting forV against true presidentFor

def rcdMeetingsOk (meetingMonths : List Nat) : Prop := meetsEvery 1 meetingMonths = true

/-- Source: Lei 123/2015 [anexo] art. 48 n.º 2 d) (vigor 2024-04-01). Accounts, report, budget and
plan go to the regional conselho fiscal at least 15 days before the regional assembly. -/
def rcdPresentationOk (presentation assembly : Date) : Prop :=
  presentation.toDays + 15 ≤ assembly.toDays

/-- With art. 47 n.º 5, the accounts of year `y - 1` reach the regional conselho fiscal by 23 February
of 2027 (a common year) at the latest. -/
theorem rcd_accounts_latest (pres acc budget : Date)
    (h1 : raOrdinaryOk 2027 acc budget) (h2 : rcdPresentationOk pres acc) (hv : acc.valid = true) :
    pres.toDays ≤ (⟨2027, 2, 23⟩ : Date).toDays := by
  obtain ⟨hy, hle, -, -⟩ := h1
  have hd : ∀ t : Date, t.y = 2027 → t.valid = true → t ≤ ⟨2027, 3, 10⟩ →
      t.toDays ≤ (⟨2027, 3, 10⟩ : Date).toDays := by
    intro t hty htv htle
    obtain ⟨ty, tm, td⟩ := t
    simp only at hty; subst hty
    simp only [Date.valid, Date.daysInMonth, Date.isLeap, Bool.and_eq_true, decide_eq_true_eq] at htv
    change Date.key _ ≤ Date.key _ at htle
    simp only [Date.key] at htle
    simp only [Date.toDays]
    have : tm ≤ 3 := by omega
    rcases (by omega : tm = 1 ∨ tm = 2 ∨ tm = 3) with h | h | h <;> subst h <;> simp_all <;> omega
  have := hd acc hy hv hle
  unfold rcdPresentationOk at h2
  have e : (⟨2027, 3, 10⟩ : Date).toDays = (⟨2027, 2, 23⟩ : Date).toDays + 15 := by decide
  omega

/-- Source: Lei 123/2015 [anexo] art. 49 n.ºs 1, 3 (vigor 1900-01-01). Regional conselho fiscal:
president and two vogais; meets at least once a quarter. -/
def rcfMembers : Nat := 1 + 2

def rcfMeetingsOk (meetingMonths : List Nat) : Prop := meetsEvery 3 meetingMonths = true

/-- Source: Lei 123/2015 [anexo] art. 50 n.ºs 1, 5 (vigor 2024-04-01). Regional conselho disciplinar:
president and four vogais including at least one non-inscribed personality; jurists with more than
five years. -/
def rdisCompositionOk (members nonInscribed : Nat) : Prop :=
  members = 1 + 4 ∧ 1 ≤ nonInscribed ∧ nonInscribed ≤ members

def rdisJuristOk (years : Nat) : Prop := 5 < years

/-! ## Anexo art. 52 — district and island delegations -/

/-- Source: Lei 123/2015 [anexo] art. 52 n.ºs 1, 6-7 (vigor 2024-04-01). Executive organ of a
delegate and two adjuncts; meets at least every two months; casting vote of the delegate. -/
def delegationMeetingsOk (meetingMonths : List Nat) : Prop := meetsEvery 2 meetingMonths = true

def delegationPasses (forV against : Nat) (delegateFor : Bool) : Prop :=
  passesWithCasting forV against true delegateFor

/-- Source: Lei 123/2015 [anexo] art. 52 n.º 4 c) (vigor 2024-04-01). Quarterly accounts to the
regional board; those of the last quarter of year `y` by 20 January of `y + 1`. -/
def q4AccountsOk (y : Nat) (d : Date) : Prop := d.y = y + 1 ∧ d ≤ ⟨y + 1, 1, 20⟩

/-- Source: Lei 123/2015 [anexo] art. 52 n.º 5 (vigor 2024-04-01). At least one convention of delegates
every two years (gap between consecutive convention years ≤ 2). -/
def conventionsOk : List Nat → Prop
  | a :: b :: rest => b ≤ a + 2 ∧ conventionsOk (b :: rest)
  | _ => True

/-- Monthly meetings satisfy the quarterly and bimonthly rules; a meeting every second month is not
enough for the monthly one. -/
theorem meeting_rules_nested :
    meetsEvery 1 (List.range' 1 12) = true ∧ meetsEvery 3 (List.range' 1 12) = true ∧
    meetsEvery 2 [2, 4, 6, 8, 10, 12] = true ∧ meetsEvery 1 [2, 4, 6, 8, 10, 12] = false := by
  decide

/-! ## Anexo art. 57 — congress -/

inductive Region
  | norte | centro | sul | madeira | acores
  deriving DecidableEq, Repr

def Region.mainland : Region → Bool
  | .norte | .centro | .sul => true
  | _ => false

/-- Consecutive mainland congresses rotate among the three regions (no region repeats within any three
consecutive mainland congresses). -/
def rotates : List Region → Prop
  | a :: b :: c :: rest => a ≠ b ∧ b ≠ c ∧ a ≠ c ∧ rotates (b :: c :: rest)
  | [a, b] => a ≠ b
  | _ => True

/-- Source: Lei 123/2015 [anexo] art. 57 n.ºs 1-2 (vigor 1900-01-01). Congresses at least every three
years, rotating among Norte, Centro and Sul; in the Açores or Madeira only by CDN deliberation. -/
def congressesOk (cs : List (Nat × Region × Bool)) : Prop :=
  (let ys := cs.map (·.1)
   ∀ i, i + 1 < ys.length → ys[i]! < ys[i + 1]! ∧ ys[i + 1]! ≤ ys[i]! + 3) ∧
  rotates ((cs.map (·.2.1)).filter Region.mainland) ∧
  ∀ c ∈ cs, c.2.1.mainland = false → c.2.2 = true

/-! ## Anexo art. 59 — eligibility -/

/-- Source: Lei 123/2015 [anexo] art. 59 n.º 3 (vigor 2024-04-01). Ten years of practice for bastonário,
supervisory and disciplinary organs; five for members of executive organs (including the presidents of
the regional boards). -/
def oeReq : Ordens.Office → Nat
  | .bastonario => 10
  | .supervision => 10
  | .disciplinary => 10
  | .execMember => 5
  | .regionalPresident => 5
  | _ => 0

/-- Source: Lei 123/2015 [anexo] art. 59 n.ºs 1-3 (vigor 2024-04-01). Eligibility of an inscribed
member: effective member in full rights, not on an electoral oversight commission, with the years of
practice required for the office. -/
def eligible (effective fullRights onElectoralCommission : Bool) (yearsPractice : Nat)
    (o : Ordens.Office) : Prop :=
  effective = true ∧ fullRights = true ∧ onElectoralCommission = false ∧ oeReq o ≤ yearsPractice

theorem oe_seniority_within_lapp (r : Bool) : Ordens.violations oeReq r = [] := by
  cases r <;> decide

/-! ## Anexo art. 62 — mandates -/

/-- Source: Lei 123/2015 [anexo] art. 62 n.º 1 (vigor 2024-04-01). Three-year mandates (36 months). -/
def mandateMonths : Nat := 36

/-- Source: Lei 123/2015 [anexo] art. 63 (vigor 1900-01-01). Re-election allowed, but the same office
cannot be held for more than two consecutive mandates. Combined with art. 62 n.º 1: a career of
consecutive mandates (months) in one office. -/
def oeMandateOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ mandateMonths

/-- Source: Lei 123/2015 [anexo] art. 62 n.º 2 (vigor 2024-04-01). A mandate from extraordinary
elections ends no later than the mandate of the other organs. -/
def extraordinaryMandateOk (termEnd mandateEnd : Date) : Prop := mandateEnd.toDays ≤ termEnd.toDays

/-- Source: Lei 123/2015 [anexo] art. 62 n.º 3 (vigor 2024-04-01). Executive offices may be paid only
when held regularly and permanently, under a regulation of the assembleia de representantes. -/
def mayBePaid (executive regularPermanent regulation : Bool) : Bool :=
  executive && regularPermanent && regulation

theorem oe_mandates_within_lapp (c : List Nat) (h : oeMandateOk c) : Ordens.lappMandateOk c := by
  unfold oeMandateOk mandateMonths at h; unfold Ordens.lappMandateOk
  exact ⟨h.1, fun d hd => by have := h.2 d hd; omega⟩

theorem oe_max_tenure (c : List Nat) (h : oeMandateOk c) : Ordens.sumL c ≤ 72 := by
  have := Ordens.sumL_le_len_mul c mandateMonths h.2
  unfold mandateMonths at this; have := h.1
  have : c.length * 36 ≤ 2 * 36 := Nat.mul_le_mul_right 36 h.1
  omega

end Law.Acts.Lei_123_2015.P013
