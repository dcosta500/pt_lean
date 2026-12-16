import Law.Common
import Law.Majorias.Votes

/-!
# Lei 15-A/1998 (Lei Orgânica do Regime do Referendo), batch 020: polling stations, mesas, delegates, voting day

## Articles formalized
Arts. 77, 79, 80, 81, 86, 87, 88, 89, 92, 94, 96, 98, 104, 113, 115, 116, 117, 119, 121, 129, 130, 130-A, 131,
133 (all articles of the batch).

## Modelling choices and readings
* Days are `Int` offsets from the referendum day (`0`). "Até ao N.º dia anterior" / "até N dias antes" is met iff
  the act happens on day `≤ -N`; "entre o A.º e o B.º dias anteriores" is the closed interval `[-A, -B]`.
  Periods of days counted from an act ("no prazo de dois dias após") end on `act + n`.
* Times of day are hours or minutes after midnight of the referendum day.
* Art. 89 n.º 2 a): "idade superior a 65 anos" is strict (`age > 65`, ages in completed years). Proof of the
  other causes (health officer, junta, superior) is a `Bool` input.
* Art. 94: the mesa has five members (presidente, vice-presidente, secretário, dois escrutinadores), read from
  art. 82 n.º 2 and defined locally (`mesaSize`).
* Art. 98 n.º 1: both conditions (prison above three years *and* flagrante delito) are needed; n.º 2 grants the
  art. 90 right (dispensa on the referendum day and the next), defined locally from art. 90.
* Art. 104 n.º 2: "número igual ao dos correspondentes eleitores mais 10 %" rounded up to whole ballots.
* Art. 113 n.º 2 / 133 n.º 1: "até à distância de 500 m" is inclusive.
* Art. 119 n.º 3: "por período superior a três horas" strict; n.º 4 normal closing taken as 19:00 (art. 121 n.º 1).
* Art. 121 n.º 3: "depois das 19 horas" strict; admission stays open at 19:00.
* Art. 131 n.º 4: "maioria absoluta dos membros presentes" is `Votes.absPresent`; two readings of the casting
  vote (counts double / decides any tie) are compared, as for Lei 14/1979 art. 99.

## Notes (not findings)
* Art. 86 n.º 3: "Não tendo sido apresentadas propostas nos termos do n.º 1" — the proposals are those of n.º 2
  (n.º 1 is the meeting). Read as n.º 2 the three numbers form a clean cascade (`designationRoute`); the slip
  does not create a rule of its own, so it is recorded here only.
* Art. 77: if the mayor's decision (and edital) is given on the last allowed day (-30), the full appeal chain of
  n.ºs 3–4 (2 + 2 + 1 + 1 days) may end on day -24, after the art. 79 n.º 1 deadline (-25) for fixing the
  polling places (`desdobramento_chain_fits_iff`). The text does not forbid an earlier decision, so this is a
  timing tension, not claimed as a finding. The art. 86/87 designation chain always ends before the art. 88
  alvará (`designation_chain_before_alvara`).
* Art. 92 n.º 1 requires "acordo da maioria dos delegados presentes"; with no delegate present the condition is
  read as vacuously satisfied (`noDelegates_agree`) — a reading, not a finding.
* Early-vote calendars of arts. 129, 130, 130-A are mutually consistent (`art130_steps_ordered`,
  `art130A_delegates_before_vote`, `art129_dispatch_after_window`).

## Findings
None.

## Left out
Form contents (credential of art. 96 n.º 2, receipt and acta of art. 129 n.ºs 7–8), the envelope mechanics of
art. 129 n.ºs 3–6, art. 115 n.º 2 ceremony, art. 113 n.º 1 (no computable element beyond the prohibition).
-/

namespace Law.Acts.Lei_15_A_1998.P020

/-- "Até ao N.º dia anterior ao do referendo". -/
def byDay (n : Nat) (d : Int) : Prop := d ≤ -(n : Int)

instance (n : Nat) (d : Int) : Decidable (byDay n d) := by unfold byDay; infer_instance

/-! ## Art. 77 — splitting of polling stations (desdobramentos) and appeals -/

/-- Source: Lei 15-A/1998 [decreto] art. 77 n.º 1 (vigor 2020-11-12). The mayor decides the splitting requests at
the latest on the 30th day before the referendum. -/
def art77DecisionOnTime (d : Int) : Prop := byDay 30 d

/-- Who may appeal to the comarca court (art. 77 n.º 3). -/
inductive Art77Appellant
  | presidenteJunta
  | electors (n : Nat) (allOfThatAssembly : Bool)

/-- Source: Lei 15-A/1998 [decreto] art. 77 n.º 3 (vigor 2020-11-12). Standing: the president of the junta de
freguesia, or 10 electors belonging to the polling assembly concerned. -/
def art77Standing : Art77Appellant → Bool
  | .presidenteJunta => true
  | .electors n same => same && 10 ≤ n

/-- Source: Lei 15-A/1998 [decreto] art. 77 n.º 3 (vigor 2020-11-12). Appeal to the comarca court within two days
of the edital; decided within the same period counted from the appeal. -/
def art77AppealOnTime (edital appeal : Int) : Prop := edital ≤ appeal ∧ appeal ≤ edital + 2

/-- Source: Lei 15-A/1998 [decreto] art. 77 n.ºs 3–4 (vigor 2020-11-12). Latest day on which the full appeal chain
ends: appeal (2 days), comarca decision (2), appeal to the TC (1), TC plenary decision (1). -/
def art77ChainEnd (edital : Int) : Int := edital + 2 + 2 + 1 + 1

/-- Source: Lei 15-A/1998 [decreto] art. 79 n.º 1 (vigor 2005-09-09). The mayor fixes the places of the assemblies
and sections and communicates them to the juntas by the 25th day before the referendum. -/
def art79PlacesOnTime (d : Int) : Prop := byDay 25 d

/-- Source: Lei 15-A/1998 [decreto] art. 79 n.º 2 (vigor 2005-09-09). The juntas announce the places by edital by the
23rd day before the referendum. -/
def art79EditalOnTime (d : Int) : Prop := byDay 23 d

/-- The desdobramento appeal chain is guaranteed to end before the art. 79 n.º 1 deadline iff the edital is posted
by day -31; at the latest lawful decision day (-30) it may end on day -24. -/
theorem desdobramento_chain_fits_iff (e : Int) : art79PlacesOnTime (art77ChainEnd e) ↔ e ≤ -31 := by
  simp [art79PlacesOnTime, art77ChainEnd, byDay]; omega

theorem desdobramento_chain_at_minus30 : art77ChainEnd (-30) = -24 := by decide

/-- …but it always ends before the junta's edital deadline of art. 79 n.º 2 when the decision is on time. -/
theorem desdobramento_chain_before_art79_edital (e : Int) (h : art77DecisionOnTime e) :
    art77ChainEnd e < -23 := by
  simp [art77DecisionOnTime, art77ChainEnd, byDay] at *; omega

/-! ## Art. 80 — announcement of day, hour and place -/

/-- Source: Lei 15-A/1998 [decreto] art. 80 n.º 1 (vigor 1900-01-01). The mayor's edital with day, hour and places
is posted by the 15th day before the referendum. -/
def art80OnTime (d : Int) : Prop := byDay 15 d

/-! ## Art. 81 — working materials of the mesa -/

/-- Source: Lei 15-A/1998 [decreto] art. 81 n.º 1 (vigor 1900-01-01). Two authenticated copies of the registers
handed to the junta at the latest three days before. -/
def art81CopiesOnTime (d : Int) : Prop := byDay 3 d

/-- Source: Lei 15-A/1998 [decreto] art. 81 n.º 2 (vigor 1900-01-01). Ballots, minutes book and forms sent by the
mayor to the junta president at the latest two days before. -/
def art81BallotsOnTime (d : Int) : Prop := byDay 2 d

/-- Source: Lei 15-A/1998 [decreto] art. 81 n.º 3 (vigor 1900-01-01). Delivery to the mesa president at the latest
one hour before opening (minutes after midnight on polling day, `opening` from art. 115). -/
def art81DeliveryOnTime (opening deliveryMinute : Nat) : Prop := deliveryMinute + 60 ≤ opening

/-! ## Arts. 86–88 — designation of mesa members -/

/-- Source: Lei 15-A/1998 [decreto] art. 86 n.º 1 (vigor 1900-01-01). Meeting of the representatives on the 18th day
before the referendum, at 21:00. -/
def art86MeetingDay : Int := -18

/-- Source: Lei 15-A/1998 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Failing agreement, each representative
proposes two electors per unfilled place by the 15th day before. -/
def art86ProposalOnTime (d : Int) : Prop := byDay 15 d

/-- Source: Lei 15-A/1998 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Number of electors each representative
proposes: two per unfilled place. -/
def art86ProposalSize (unfilled : Nat) : Nat := 2 * unfilled

/-- Source: Lei 15-A/1998 [decreto] art. 86 n.º 2 (vigor 1900-01-01). Lots drawn within 24 hours of the proposals. -/
def art86LotsOnTime (hoursAfterProposal : Nat) : Prop := hoursAfterProposal ≤ 24

/-- How the members are designated. -/
inductive Route | agreement | lotsAmongProposed | lotsAmongElectors
  deriving DecidableEq, Repr

/-- Source: Lei 15-A/1998 [decreto] art. 86 n.ºs 1–3 (vigor 1900-01-01); art. 83. Agreement at the meeting;
otherwise lots among the proposed electors; with no proposals, lots by the mayor among the assembly's electors
(n.º 3 read as referring to the proposals of n.º 2). -/
def designationRoute (agreed proposalsMade : Bool) : Route :=
  if agreed then .agreement else if proposalsMade then .lotsAmongProposed else .lotsAmongElectors

/-- Source: Lei 15-A/1998 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Names posted by edital within two days of the
designation; any elector may complain to the judge within the same period, only on breach of legal requirements. -/
def art87ComplaintAdmissible (edital complaint : Int) (breachOfRequirements : Bool) : Prop :=
  edital ≤ complaint ∧ complaint ≤ edital + 2 ∧ breachOfRequirements = true

/-- Source: Lei 15-A/1998 [decreto] art. 87 n.ºs 1–2 (vigor 1900-01-01). Latest day the designation is settled:
edital (2 days after designation), complaint (2), judge's decision (1). -/
def art87SettledBy (designation : Int) : Int := designation + 2 + 2 + 1

/-- Source: Lei 15-A/1998 [decreto] art. 88 (vigor 2011-12-01). Alvará of designation issued at the latest five
days before the referendum. -/
def art88OnTime (d : Int) : Prop := byDay 5 d

/-- Even on the slowest path (proposals on day -15, lots 24 hours later), complaints are settled by day -9, before
the art. 88 alvará deadline. -/
theorem designation_chain_before_alvara (p : Int) (h : art86ProposalOnTime p) :
    art88OnTime (art87SettledBy (p + 1)) := by
  simp [art86ProposalOnTime, art88OnTime, art87SettledBy, byDay] at *; omega

/-! ## Art. 89 — compulsory function -/

/-- Grounds of impediment (art. 89 n.º 2). Proof requirements are folded into the `proven` flag. -/
inductive Impediment
  | age (years : Nat)
  | illness (provenByHealthOfficer : Bool)
  | movedToOtherMunicipality (provenByNewJunta : Bool)
  | abroad (proven : Bool)
  | urgentWork (provenBySuperior : Bool)

/-- Source: Lei 15-A/1998 [decreto] art. 89 n.º 2 (vigor 1900-01-01). Whether the ground is a valid justification:
age above 65, or the other grounds when proven as stated. -/
def justifies : Impediment → Bool
  | .age y => decide (65 < y)
  | .illness p | .movedToOtherMunicipality p | .abroad p | .urgentWork p => p

/-- Source: Lei 15-A/1998 [decreto] art. 89 n.ºs 1, 3 (vigor 1900-01-01). The function is compulsory: the member is
excused iff a valid ground is invoked before the mayor, by three days before the referendum whenever the elector
can do so. -/
def excused (g : Impediment) (invoked : Int) (couldInvokeEarlier : Bool) : Prop :=
  justifies g = true ∧ (couldInvokeEarlier = true → byDay 3 invoked)

/-- Source: Lei 15-A/1998 [decreto] art. 89 n.º 1 (vigor 1900-01-01). The function is unpaid. -/
def remuneration : Nat := 0

theorem age_65_not_enough : justifies (.age 65) = false ∧ justifies (.age 66) = true := by decide

/-! ## Art. 92 — substitutions -/

/-- Source: Lei 15-A/1998 [decreto] art. 92 n.º 1 (vigor 1900-01-01). If one hour after the scheduled opening the
mesa cannot be constituted, the junta president designates substitutes with the agreement of the majority of the
delegates present (vacuous when none present — a reading). -/
def art92Substitution1 (minutesAfterOpening delegatesPresent agreeing : Nat) : Prop :=
  60 ≤ minutesAfterOpening ∧ (delegatesPresent = 0 ∨ 2 * agreeing > delegatesPresent)

theorem noDelegates_agree (t : Nat) (h : 60 ≤ t) : art92Substitution1 t 0 0 := ⟨h, Or.inl rfl⟩

/-- Source: Lei 15-A/1998 [decreto] art. 92 n.º 2 (vigor 1900-01-01). After constitution, a missing member is
replaced by the president with the agreement of the majority of the remaining members and delegates present. -/
def art92Substitution2 (othersPresent agreeing : Nat) : Prop := 2 * agreeing > othersPresent

/-! ## Art. 94 — quorum -/

/-- Source: Lei 15-A/1998 [decreto] art. 82 n.º 2 (vigor 1900-01-01). The mesa has five members. -/
def mesaSize : Nat := 5

/-- Source: Lei 15-A/1998 [decreto] art. 94 (vigor 1900-01-01). During voting a majority of the mesa members must be
present, including the president or the vice-president. -/
def quorum (present : Nat) (presOrVicePresent : Bool) : Prop := 2 * present > mesaSize ∧ presOrVicePresent = true

instance (n : Nat) (b : Bool) : Decidable (quorum n b) := by unfold quorum; infer_instance

/-- Three members suffice, but not the secretary and the two scrutineers alone. -/
theorem quorum_min : quorum 3 true ∧ ¬ quorum 2 true ∧ ¬ quorum 3 false := by decide

/-! ## Art. 96 — delegates -/

/-- Source: Lei 15-A/1998 [decreto] art. 96 n.º 1 (vigor 1900-01-01). Parties and groups indicate their delegates
and present the credentials to the mayor by the 5th day before the referendum. -/
def art96OnTime (d : Int) : Prop := byDay 5 d

/-! ## Art. 98 — immunities and rights of delegates -/

/-- Source: Lei 15-A/1998 [decreto] art. 98 n.º 1 (vigor 1900-01-01). During the functioning of the assembly a
delegate may be detained only for a crime punishable with more than three years' prison and in flagrante delicto
(maximum penalty in months). -/
def detentionAllowed (assemblyFunctioning : Bool) (maxPrisonMonths : Nat) (flagrante : Bool) : Prop :=
  assemblyFunctioning = false ∨ (36 < maxPrisonMonths ∧ flagrante = true)

/-- Source: Lei 15-A/1998 [decreto] art. 98 n.º 2 (vigor 1900-01-01); art. 90 (vigor 1900-01-01). Delegates have the
right to be excused from work on the referendum day and on the next day. -/
def dispensaDay (d : Int) : Prop := d = 0 ∨ d = 1

/-- Exactly three years (36 months) is not enough, even in flagrante. -/
theorem three_years_not_enough : ¬ detentionAllowed true 36 true ∧ detentionAllowed true 37 true := by
  simp [detentionAllowed]

/-! ## Art. 104 — ballots -/

/-- Source: Lei 15-A/1998 [decreto] art. 104 n.º 2 (vigor 2011-12-01). Ballots sent to each assembly: the number of
its electors plus 10 %, rounded up. -/
def ballotsSent (electors : Nat) : Nat := electors + (electors + 9) / 10

theorem ballots_bounds (e : Nat) : 10 * e + e ≤ 10 * ballotsSent e ∧ 10 * ballotsSent e < 10 * e + e + 10 := by
  simp [ballotsSent]; omega

/-! ## Arts. 113, 133 — secrecy and propaganda zone -/

/-- Source: Lei 15-A/1998 [decreto] art. 113 n.º 2 (vigor 1900-01-01). No one may reveal how they voted or will vote
inside the assembly or within 500 m of it. -/
def revealForbidden (inside : Bool) (metres : Nat) : Prop := inside = true ∨ metres ≤ 500

/-- Source: Lei 15-A/1998 [decreto] art. 133 n.ºs 1–2 (vigor 1900-01-01). Propaganda (including display of symbols of
parties, groups or positions on the referendum) is forbidden inside the assembly and within 500 m. -/
def propagandaForbidden (inside : Bool) (metres : Nat) : Prop := inside = true ∨ metres ≤ 500

theorem same_zone (i : Bool) (m : Nat) : revealForbidden i m ↔ propagandaForbidden i m := Iff.rfl

/-! ## Arts. 115–121 — opening, interruption, closing -/

/-- Source: Lei 15-A/1998 [decreto] art. 115 n.º 1 (vigor 1900-01-01). Opening at 08:00 (minutes after midnight). -/
def openingMinute : Nat := 8 * 60

/-- Source: Lei 15-A/1998 [decreto] art. 116 (vigor 1900-01-01). The assembly cannot open if the mesa cannot be
constituted, or on serious public disorder in the freguesia on polling day, or on serious calamity on polling day
or the three previous days (`calamityDay` offsets). -/
def cannotOpen (mesaImpossible disorderOnDay : Bool) (calamityDays : List Int) : Prop :=
  mesaImpossible = true ∨ disorderOnDay = true ∨ ∃ d ∈ calamityDays, -3 ≤ d ∧ d ≤ 0

/-- Source: Lei 15-A/1998 [decreto] art. 117 n.º 2 (vigor 1900-01-01). Surmountable irregularities not remedied within
two hours of opening close the assembly. -/
def closedForIrregularity (remedied : Bool) (minutesAfterOpening : Nat) : Prop :=
  remedied = false ∧ 120 < minutesAfterOpening

/-- Source: Lei 15-A/1998 [decreto] art. 121 n.º 1 (vigor 1900-01-01). Admission of electors until 19:00. -/
def admissionEnd : Nat := 19 * 60

/-- Source: Lei 15-A/1998 [decreto] art. 119 n.º 1 (vigor 1900-01-01). Grounds that require interrupting the
operations (on pain of nullity): disorder affecting genuineness, the art. 134 n.ºs 2–3 disturbances, calamity. -/
def mustInterrupt (disorderAffectingGenuineness art134Disturbance calamity : Bool) : Bool :=
  disorderAffectingGenuineness || art134Disturbance || calamity

/-- Source: Lei 15-A/1998 [decreto] art. 119 n.ºs 3–4 (vigor 1900-01-01). The vote is null if interrupted for more
than three hours, or if not resumed by the normal closing time (19:00) unless all registered electors have voted.
`resume = none` means never resumed. -/
def interruptionNullifies (start : Nat) (resume : Option Nat) (allVoted : Bool) : Prop :=
  match resume with
  | none => allVoted = false ∨ start + 180 < admissionEnd
  | some r => start + 180 < r ∨ (admissionEnd < r ∧ allVoted = false)

/-- An interruption from 17:00 never resumed nullifies the vote although it lasts only two hours before 19:00
(n.º 4 bites before n.º 3). -/
theorem late_interruption_nullifies : interruptionNullifies (17 * 60) none false := by
  simp [interruptionNullifies]

/-- Source: Lei 15-A/1998 [decreto] art. 121 n.ºs 2–3 (vigor 1900-01-01). Who may still vote, and when the vote is
closed: as soon as all registered electors voted, or after 19:00 once all present have voted. -/
def mayVote (minute : Nat) (present : Bool) : Prop := minute ≤ admissionEnd ∨ present = true

/-- Source: Lei 15-A/1998 [decreto] art. 121 n.º 3 (vigor 1900-01-01). Closing condition. -/
def votingClosed (minute : Nat) (allRegisteredVoted allPresentVoted : Bool) : Prop :=
  allRegisteredVoted = true ∨ (admissionEnd < minute ∧ allPresentVoted = true)

/-! ## Arts. 129, 130, 130-A — early voting calendars -/

/-- Source: Lei 15-A/1998 [decreto] art. 129 n.º 1 (vigor 2010-12-20). Professional early voters (art. 128 n.º 1 a),
b), c), f), g)) go to the mayor between the 10th and the 5th day before. -/
def art129Window (d : Int) : Prop := -10 ≤ d ∧ d ≤ -5

/-- Source: Lei 15-A/1998 [decreto] art. 129 n.º 9 (vigor 2010-12-20). The blue envelope is posted to the junta by the
4th day before. -/
def art129DispatchOnTime (d : Int) : Prop := byDay 4 d

theorem art129_dispatch_after_window : ∀ d, art129Window d → art129DispatchOnTime (d + 1) := by
  intro d h; simp [art129Window, art129DispatchOnTime, byDay] at *; omega

/-- Source: Lei 15-A/1998 [decreto] art. 130 n.ºs 1–5 (vigor 2010-12-20). Latest days (as days before the
referendum) of the sick/prisoner procedure: request 20, documents sent 17, notification of parties 16, delegates 14,
visit between 13 and 10. -/
def art130Deadlines : List Nat := [20, 17, 16, 14]

/-- Source: Lei 15-A/1998 [decreto] art. 130 n.º 5 (vigor 2010-12-20). The visit to the hospital or prison takes place
between the 13th and the 10th day before. -/
def art130Visit (d : Int) : Prop := -13 ≤ d ∧ d ≤ -10

/-- The art. 130 deadlines are strictly decreasing and the last one (delegates, day -14) precedes every visit day. -/
theorem art130_steps_ordered :
    art130Deadlines.Pairwise (· > ·) ∧ (∀ d, art130Visit d → -((14 : Nat) : Int) < d) := by
  refine ⟨by decide, fun d h => ?_⟩; simp [art130Visit] at *; omega

/-- Source: Lei 15-A/1998 [decreto] art. 130-A n.º 1 (vigor 2010-12-20). Electors abroad vote between the 12th and the
10th day before at the diplomatic/consular posts. -/
def art130AWindow (d : Int) : Prop := -12 ≤ d ∧ d ≤ -10

/-- Source: Lei 15-A/1998 [decreto] art. 130-A n.º 3 (vigor 2010-12-20). Delegates to oversee it named by the 16th day
before. -/
def art130ADelegatesOnTime (d : Int) : Prop := byDay 16 d

theorem art130A_delegates_before_vote (d v : Int) (h1 : art130ADelegatesOnTime d) (h2 : art130AWindow v) : d < v := by
  simp [art130ADelegatesOnTime, art130AWindow, byDay] at *; omega

/-! ## Art. 131 — deliberations of the mesa -/

open Law.Majorias.Votes in
/-- Source: Lei 15-A/1998 [decreto] art. 131 n.º 4 (vigor 1900-01-01). Reading A: absolute majority of members
present, the president's casting vote adding one vote on a for/against tie. -/
def art131PassesDouble (p f a : Nat) (presidentFor : Bool) : Prop :=
  absPresent p f ∨ (f = a ∧ presidentFor = true ∧ 2 * (f + 1) > p)

open Law.Majorias.Votes in
/-- Source: Lei 15-A/1998 [decreto] art. 131 n.º 4 (vigor 1900-01-01). Reading B: absolute majority of members
present, any for/against tie decided by the president's vote. -/
def art131PassesTie (p f a : Nat) (presidentFor : Bool) : Prop :=
  absPresent p f ∨ (f = a ∧ presidentFor = true)

/-- Source: Lei 15-A/1998 [decreto] art. 131 n.º 3 (vigor 1900-01-01). Complaints must be deliberated; at the end only
if the mesa judges it does not disturb the vote (judgment input). -/
def deliberateAtEnd (doesNotDisturb : Bool) : Bool := doesNotDisturb

/-- The readings differ exactly on ties with two or more abstentions. With the five-member mesa (≤ 5 present) this
means a 0–0 tie with 2 to 5 present, or a 1–1 tie with 4 or 5 present. -/
theorem art131_readings_differ (p f : Nat) :
    (art131PassesTie p f f true ∧ ¬ art131PassesDouble p f f true) ↔ p ≥ 2 * f + 2 := by
  simp [art131PassesTie, art131PassesDouble, Law.Majorias.Votes.absPresent]; omega

end Law.Acts.Lei_15_A_1998.P020
