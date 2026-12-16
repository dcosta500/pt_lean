import Law.Common

/-!
# Lei 23-A/1996 — Estatuto Orgânico de Macau (batch 007)

Text read from `data/dre.sqlite3` (Lei 23-A/1996, [anexo] = the republished Statute, [decreto] = the
amending law).

## Articles formalized
* [anexo] art. 15 — ratification of the Governor's decretos-leis by the Assembleia Legislativa
  (request by six Deputies within five sessions; effect of refusal; ratification with amendments and
  suspension by 2/3 of the Deputies em efectividade).
* [anexo] art. 21 — composition of the Assembleia (23 = 7 appointed + 8 direct + 8 indirect);
  election of the President by majority.
* [anexo] art. 22 — four-year mandate; supplementary election within 60 days of a vacancy unless the
  term ends within that period; substitutes serve to the end of the quadriennium.
* [anexo] art. 23 — publication of the court's verification: at the latest 8 days before the opening
  of the legislative session, or within 15 days after a supplementary election.
* [anexo] art. 24 — legislature of four sessions; session of at most eight months "em regra",
  in one to three periods; prorogation limited to the matters listed.
* [anexo] art. 30 — the two dated competences: budget authorisation by 15 December for the following
  year (n.º 1 g)) and the accounts of each year presented by 31 December of the next year
  (n.º 2 b)); the exclusion in n.º 1 e) is wired to art. 15.
* [anexo] art. 33 — ordinary meeting at the request of at least six Deputies; extraordinary
  convocation by the President or the majority of members.
* [anexo] art. 36 — simple majority; 2/3 of the Deputies em efectividade for the listed matters;
  President's casting vote.
* [anexo] art. 40 — promulgation within 15 days; confirmation by the art. 36 n.º 2 majority binds the
  Governor, except a constitutional/statutory objection, which goes to the Tribunal Constitucional.
* [anexo] art. 44 — Conselho Consultivo: 5 elected (2 by the municipalities, 3 by social interests)
  + 5 appointed, four-year mandate.
* [anexo] art. 49 — Conselho quorum (majority of vogais em exercício), majority of those present,
  Governor's tie-breaking vote only, non-binding opinions.
* [anexo] art. 68 — concessionaires and companies in which Macau holds more than 50 % must have their
  seat and central administration in the territory.
* [anexo] art. 70 and [decreto] art. 13 (which renumbers art. 73 as art. 70 with the same text) —
  entry into force five days after publication in the Boletim Oficial, unless special declaration.

## Modelling choices
* Vote counts are naturals; `E` = Deputies em efectividade de funções (23 when all seats are filled).
* "maioria simples dos votos" (art. 36 n.º 1) = more votes for than against; a tie goes to the
  President's casting vote (n.º 3).
* "a requerimento de seis Deputados" (art. 15 n.º 1) and "em número não inferior a seis" (art. 33
  n.º 1) are both read as "at least six".
* "nas cinco sessões posteriores à publicação" (art. 15 n.º 1): sessions are numbered from 1 = the
  first session after publication; the request must fall in sessions 1–5.
* "até 8 dias antes da abertura" (art. 23 n.º 2) = publication day + 8 ≤ opening day; "durante os 15
  dias seguintes" = election day < publication day ≤ election day + 15. Days are day numbers.
* "no prazo de cinco dias contados a partir da publicação" (art. 70) is read as entry into force on
  the fifth day after the publication date.
* Judgment calls are `Bool` inputs: the "em regra" exception of art. 24 n.º 2, the constitutional
  character of the Governor's objection (arts. 15 n.º 2, 40 n.º 3), whether a decree-law falls under
  art. 13 n.º 3, the urgency of art. 49 n.º 3.

## Theorems / notes
* `ratifSuspension_eq_art36`: the 2/3 majority of art. 15 n.º 3 is the same one art. 36 n.º 2 b)
  lists for it; `confirmation_uses_art36` likewise for art. 40 n.º 2 / art. 36 n.º 2 a).
* `twoThirds_min_23`: with all 23 seats filled the 2/3 rule needs 16 votes; `appointed_cannot_block`:
  the 7 Deputies appointed by the Governor (art. 21 n.º 1 a)) cannot alone block a 2/3 deliberation
  (e.g. the confirmation of a law the Governor refused to promulgate) when the 16 elected Deputies all
  vote for it, but one elected Deputy joining them blocks it.
* `castingVote_irrelevant_qualified`: the President's casting vote (art. 36 n.º 3) can never matter
  for an art. 36 n.º 2 deliberation (a tie cannot reach 2/3 of E).
* `conselho_tie_possible`: the Conselho has an even number (10) of vogais, so ties occur and the
  Governor's tie-breaking vote is operative.
* Reading note (art. 49 n.º 2): if "maioria dos vogais presentes" counts abstentions against and
  "empate" means equal votes for and against, `conselho_nonmonotone_reading` shows a 2–2 vote with 2
  abstentions can pass (with the Governor) while a 3–2 vote with 1 abstention fails. Under the
  votes-cast reading the anomaly disappears (`conselho_votesCast_monotone`). Left as a note: the text
  does not settle which reading applies, so this is not reported as a finding.
* `supplementary_proclaimed_within_75`: by arts. 22 n.º 2 and 23 n.º 2 a supplementary election is
  proclaimed at most 75 days after the vacancy.
* Note: art. 15 n.º 1 excludes decrees approved under art. 13 n.º 3 and art. 30 n.º 1 e) excludes those
  "promulgados no exercício da sua competência exclusiva"; art. 13 n.º 3 (read from the DB) is exactly
  the Governor's exclusive competence, so the two exclusions coincide.
* Note: art. 15 n.º 2 sends a constitutionally-grounded refusal to "o disposto no n.º 3 do artigo 40.º",
  a provision written for confirmed laws; it is applied by analogy (TC review, both organs bound).
* No findings.

## Left out
* Pure competences of art. 30 (other alíneas), art. 21 n.º 2 delegation, art. 24 n.º 3 subject
  matter, art. 49 n.º 3 time limits (fixed by the regimento or by the Governor: no number in the text).
* The Statute concerns the Portuguese administration of Macau; its historical end of application is
  not recorded in the DB text and is not modelled.
-/

namespace Law.Acts.Lei_23_A_1996.P007

open Law

/-! ## Majorities of the Assembleia Legislativa -/

/-- Source: Lei 23-A/1996 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Composition: 7 appointed by the
Governor, 8 elected by direct suffrage, 8 by indirect suffrage. -/
structure Composition where
  appointed : Nat := 7
  direct : Nat := 8
  indirect : Nat := 8

/-- Source: Lei 23-A/1996 [anexo] art. 21 n.º 1 (vigor 1900-01-01). The statutory composition. -/
def composition : Composition := {}

/-- Source: Lei 23-A/1996 [anexo] art. 21 n.º 1 (vigor 1900-01-01). "composta por 23 Deputados". -/
def seats : Nat := 23

theorem composition_sums : composition.appointed + composition.direct + composition.indirect = seats := by
  decide

/-- Source: Lei 23-A/1996 [anexo] art. 36 n.º 1 e n.º 3 (vigor 1900-01-01). Simple majority of votes;
on a tie the President's casting vote decides. -/
def simpleMajority (f a : Nat) (presidentFor : Bool) : Bool :=
  f > a || (f == a && presidentFor)

/-- Source: Lei 23-A/1996 [anexo] art. 21 n.º 2 (vigor 1900-01-01). President and Vice-President are
elected by majority, by secret ballot, from among the members (majority of votes cast). -/
def presidentElected (votesFor votesAgainst : Nat) : Bool := votesFor > votesAgainst

/-- Source: Lei 23-A/1996 [anexo] art. 36 n.º 2 (vigor 1900-01-01). Two thirds of the Deputies em
efectividade de funções. -/
def twoThirdsEff (E f : Nat) : Bool := 3 * f ≥ 2 * E

/-- Matters for which art. 36 n.º 2 requires two thirds. -/
inductive Matter
  | confirmNotPromulgated          -- art. 36 n.º 2 a) / art. 40 n.º 2
  | suspendAmendedDecree           -- art. 15 n.º 3
  | suspendDeputy                  -- art. 26 n.º 3
  | censure                        -- art. 30 n.º 2 c)
  | lawArt30_1h                    -- art. 30 n.º 1 h)
  | lawArt31_1ab                   -- art. 31 n.º 1 a), b)
  | lawArt31_2agh                  -- art. 31 n.º 2 a), g), h)
  | lawArt31_3abcj                 -- art. 31 n.º 3 a), b), c), j)
  | other
  deriving DecidableEq

/-- Source: Lei 23-A/1996 [anexo] art. 36 n.ºs 1–3 (vigor 1900-01-01). Outcome of a deliberation:
two thirds of `E` for the listed matters, otherwise simple majority with casting vote. -/
def passes (m : Matter) (E f a : Nat) (presidentFor : Bool) : Bool :=
  match m with
  | .other => simpleMajority f a presidentFor
  | _ => twoThirdsEff E f

/-- With 23 Deputies em efectividade, 16 votes are needed and suffice. -/
theorem twoThirds_min_23 : twoThirdsEff seats 16 = true ∧ twoThirdsEff seats 15 = false := by decide

/-- The seven appointed Deputies cannot alone block a 2/3 deliberation when all 16 elected vote for;
eight opponents (the seven plus one elected) do block it. -/
theorem appointed_cannot_block :
    twoThirdsEff seats (seats - composition.appointed) = true ∧
    twoThirdsEff seats (seats - (composition.appointed + 1)) = false := by decide

/-- The casting vote never matters for a 2/3 deliberation: a tie with `f + a ≤ E` cannot reach it
(for `E > 0`). -/
theorem castingVote_irrelevant_qualified (E f a : Nat) (hE : 0 < E) (hw : f + a ≤ E) (ht : f = a) :
    twoThirdsEff E f = false := by
  unfold twoThirdsEff; simp; omega

/-! ## Art. 15 — ratification of decretos-leis -/

/-- Source: Lei 23-A/1996 [anexo] art. 15 n.º 1 (vigor 1900-01-01). A ratification request is
admissible: the decree was not approved under art. 13 n.º 3, at least six Deputies request it, in one
of the five sessions after publication (session 1 = first session after publication). Also
Source: Lei 23-A/1996 [anexo] art. 30 n.º 1 e) (vigor 1900-01-01) (the Assembleia's competence to
appreciate decrees "nos termos do artigo 15.º", save those of exclusive competence). -/
def ratificationAdmissible (underArt13n3 : Bool) (requesters session : Nat) : Bool :=
  !underArt13n3 && requesters ≥ 6 && 1 ≤ session && session ≤ 5

/-- Effect of refusing ratification. -/
inductive RefusalEffect
  | ceasesFromResolutionPublication
  | constitutionalReviewArt40n3
  deriving DecidableEq

/-- Source: Lei 23-A/1996 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Refused ratification: the decree
ceases from the day the resolution is published in the Boletim Oficial, unless the disagreement rests
on constitutional/statutory grounds or on norms of the organs of sovereignty, then art. 40 n.º 3. -/
def refusalEffect (constitutionalGrounds : Bool) : RefusalEffect :=
  if constitutionalGrounds then .constitutionalReviewArt40n3 else .ceasesFromResolutionPublication

/-- Source: Lei 23-A/1996 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Ratification with amendments: the
decree stays in force until the amending law is published, unless 2/3 of the Deputies em efectividade
resolve to suspend it. -/
def decreeInForceAfterAmendedRatification (E suspendVotes : Nat) (amendingLawPublished : Bool) : Bool :=
  !amendingLawPublished && !twoThirdsEff E suspendVotes

theorem ratifSuspension_eq_art36 (E f a : Nat) (b : Bool) :
    decreeInForceAfterAmendedRatification E f false = !passes .suspendAmendedDecree E f a b := by
  simp [decreeInForceAfterAmendedRatification, passes]

/-! ## Arts. 22–24 — mandate, vacancies, verification, sessions -/

/-- Source: Lei 23-A/1996 [anexo] art. 22 n.º 1 (vigor 1900-01-01). Mandate of four years. -/
def mandateYears : Nat := 4

/-- Source: Lei 23-A/1996 [anexo] art. 22 n.ºs 2–3 (vigor 1900-01-01). A supplementary election is
due iff the term of the mandate does not fall within 60 days of the vacancy; it must be held by day
`vacancy + 60`; the Deputies so elected serve to the end of the quadriennium (`termEnd`). -/
def supplementaryElectionDue (vacancyDay termEndDay : Nat) : Bool := !(termEndDay ≤ vacancyDay + 60)

/-- Source: Lei 23-A/1996 [anexo] art. 22 n.º 2 (vigor 1900-01-01). Timely supplementary election. -/
def supplementaryElectionTimely (vacancyDay electionDay : Nat) : Bool :=
  vacancyDay ≤ electionDay && electionDay ≤ vacancyDay + 60

/-- Source: Lei 23-A/1996 [anexo] art. 23 n.º 2 (vigor 1900-01-01). Timely publication of the court
decision: general elections at least 8 days before the opening of the session; supplementary
elections within the 15 days following. -/
def verificationTimely (supplementary : Bool) (refDay pubDay : Nat) : Bool :=
  if supplementary then refDay < pubDay && pubDay ≤ refDay + 15 else pubDay + 8 ≤ refDay

/-- A supplementary election held and proclaimed on time is proclaimed at most 75 days after the
vacancy. -/
theorem supplementary_proclaimed_within_75 (v e p : Nat)
    (h1 : supplementaryElectionTimely v e = true) (h2 : verificationTimely true e p = true) :
    p ≤ v + 75 := by
  simp [supplementaryElectionTimely, verificationTimely] at h1 h2; omega

/-- Source: Lei 23-A/1996 [anexo] art. 24 n.º 1 (vigor 1900-01-01). Legislature of four sessions. -/
def sessionsPerLegislature : Nat := 4

/-- Source: Lei 23-A/1996 [anexo] art. 24 n.ºs 2–3 (vigor 1900-01-01). A session is regular if it
lasts at most eight months (unless the "em regra" exception or a prorogation for the listed matters
applies) and is held in one, two or three periods. -/
def sessionRegular (months periods : Nat) (exceptionalCase prorogued : Bool) : Bool :=
  (months ≤ 8 || exceptionalCase || prorogued) && 1 ≤ periods && periods ≤ 3

/-! ## Art. 30 — dated competences -/

/-- Source: Lei 23-A/1996 [anexo] art. 30 n.º 1 g) (vigor 1900-01-01). The authorisation to collect
revenue and make expenditure for year `y + 1` is given by 15 December of year `y`. -/
def budgetAuthorisationTimely (y : Nat) (d : Date) : Bool := decide (d ≤ ⟨y, 12, 15⟩)

/-- Source: Lei 23-A/1996 [anexo] art. 30 n.º 2 b) (vigor 1900-01-01). The accounts of year `y` are
presented by 31 December of the following year. -/
def accountsTimely (y : Nat) (d : Date) : Bool := decide (d ≤ ⟨y + 1, 12, 31⟩)

/-! ## Art. 33 — convocation -/

/-- Source: Lei 23-A/1996 [anexo] art. 33 n.º 1 (vigor 1900-01-01). Ordinary meeting convened by the
President or requested by at least six Deputies. -/
def ordinaryMeetingConvened (byPresident : Bool) (requesters : Nat) : Bool :=
  byPresident || requesters ≥ 6

/-- Source: Lei 23-A/1996 [anexo] art. 33 n.º 2 (vigor 1900-01-01). Extraordinary convocation by the
President or by the majority of the members (out of `members`). -/
def extraordinaryConvened (byPresident : Bool) (members requesters : Nat) : Bool :=
  byPresident || 2 * requesters > members

theorem extraordinary_needs_12 :
    extraordinaryConvened false seats 12 = true ∧ extraordinaryConvened false seats 11 = false := by
  decide

/-! ## Art. 40 — promulgation -/

/-- Outcome of the promulgation procedure. -/
inductive PromulgationOutcome
  | promulgated
  | mustPromulgate
  | toTribunalConstitucional
  | notConfirmed
  deriving DecidableEq

/-- Source: Lei 23-A/1996 [anexo] art. 40 n.ºs 1–3 (vigor 1900-01-01). The Governor promulgates within
15 days of receipt; on disagreement the Assembleia may confirm by the art. 36 n.º 2 majority, which
obliges the Governor, unless the disagreement is on constitutional/statutory grounds, in which case the
confirmed diploma goes to the Tribunal Constitucional. -/
def promulgation (governorAgrees constitutionalGrounds : Bool) (E confirmVotes : Nat) :
    PromulgationOutcome :=
  if governorAgrees then .promulgated
  else if !twoThirdsEff E confirmVotes then .notConfirmed
  else if constitutionalGrounds then .toTribunalConstitucional
  else .mustPromulgate

/-- Source: Lei 23-A/1996 [anexo] art. 40 n.º 1 (vigor 1900-01-01). Promulgation within 15 days of
receipt. -/
def promulgationTimely (receiptDay promDay : Nat) : Bool :=
  receiptDay ≤ promDay && promDay ≤ receiptDay + 15

theorem confirmation_uses_art36 (E f a : Nat) (b c : Bool) :
    (promulgation false c E f ≠ .notConfirmed) ↔ passes .confirmNotPromulgated E f a b = true := by
  unfold promulgation passes
  cases h : twoThirdsEff E f <;> cases c <;> simp

/-! ## Arts. 44, 49 — Conselho Consultivo -/

/-- Source: Lei 23-A/1996 [anexo] art. 44 n.ºs 1–3 (vigor 1900-01-01). Five elected vogais (two by
the municipalities, three by the social interests) and five appointed by the Governor; mandate of four
years. -/
structure Conselho where
  electedMunicipal : Nat := 2
  electedSocial : Nat := 3
  appointed : Nat := 5
  mandateYears : Nat := 4

/-- Source: Lei 23-A/1996 [anexo] art. 44 n.º 1 (vigor 1900-01-01). The statutory Conselho. -/
def conselho : Conselho := {}

theorem conselho_size : conselho.electedMunicipal + conselho.electedSocial = 5 ∧
    conselho.electedMunicipal + conselho.electedSocial + conselho.appointed = 10 := by decide

/-- Source: Lei 23-A/1996 [anexo] art. 49 n.º 1 (vigor 1900-01-01). The Conselho only functions with
the majority of the vogais em exercício present. -/
def conselhoQuorum (inOffice present : Nat) : Bool := 2 * present > inOffice

/-- Source: Lei 23-A/1996 [anexo] art. 49 n.ºs 2 e 4 (vigor 1900-01-01). Majority of the vogais present
(abstentions count against); the Governor votes only to break a tie (equal for/against). The opinion
is not binding (only the vote outcome is modelled). -/
def conselhoApproves (present f a : Nat) (governorFor : Bool) : Bool :=
  conselhoQuorum 10 present && (2 * f > present || (f == a && governorFor))

/-- Alternative reading of art. 49 n.º 2: majority of the votes cast by those present. -/
def conselhoApprovesVotesCast (present f a : Nat) (governorFor : Bool) : Bool :=
  conselhoQuorum 10 present && (f > a || (f == a && governorFor))

theorem conselho_tie_possible : conselhoQuorum 10 10 = true ∧
    conselhoApproves 10 5 5 true = true ∧ conselhoApproves 10 5 5 false = false := by decide

/-- Reading note: under the abstentions-against reading, 2–2–2 can pass with the Governor while
3–2–1 fails. -/
theorem conselho_nonmonotone_reading :
    conselhoApproves 6 2 2 true = true ∧ conselhoApproves 6 3 2 true = false := by decide

/-- Under the votes-cast reading, more yes votes never hurt. -/
theorem conselho_votesCast_monotone (p f a : Nat) (g : Bool)
    (h : conselhoApprovesVotesCast p f a g = true) : conselhoApprovesVotesCast p (f + 1) a g = true := by
  unfold conselhoApprovesVotesCast at *
  cases g <;> simp_all <;> omega

/-! ## Art. 68 — seat of companies -/

/-- Source: Lei 23-A/1996 [anexo] art. 68 (vigor 1900-01-01). Concessionaires and companies in whose
capital Macau holds more than 50 % (`share` in milli-percent) must have seat and central
administration in Macau. -/
def mustBeSeatedInMacau (concessionaire : Bool) (share : Rate) : Bool :=
  concessionaire || share > 50000

theorem exactly_half_not_required : mustBeSeatedInMacau false 50000 = false := by decide

/-! ## Art. 70 — entry into force -/

/-- Source: Lei 23-A/1996 [anexo] art. 70 (vigor 1900-01-01). Entry into force in Macau five days
after publication in the Boletim Oficial, unless a special declaration fixes another date. Also
Source: Lei 23-A/1996 [decreto] art. 13 (vigor 1900-01-01) (renumbers art. 73 as art. 70 with this
text). -/
def entryIntoForce (publication : Date) (specialDate : Option Date) : Date :=
  match specialDate with
  | some d => d
  | none => publication.addDays 5

example : entryIntoForce ⟨1996, 12, 30⟩ none = ⟨1997, 1, 4⟩ := by decide

end Law.Acts.Lei_23_A_1996.P007
