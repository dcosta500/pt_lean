import Law.Common
import Law.Majorias.Votes

/-!
# DL 319-A/1976 (Presidential election law), batch 022: campaign premises, voting, counting timetable

## Articles formalized (text from `data/dre.sqlite3`)
* art. 65 (tenants may use urban premises for the campaign: window, sublease cap, joint liability);
* art. 70.º-C (early mobile voting: intention window 14th–10th day before, vote on the 7th day before,
  24 h contact, collection the next day, required data);
* art. 72 (non-voting without justification: ineligibility; 60-day request for justification);
* art. 73, art. 83, art. 84 (500 m radius for vote secrecy, propaganda ban and reportage limits; who may
  stay in the polling place; broadcast only after closing);
* art. 80 (admission until 19 h, closing rule);
* art. 81 (vote not held: causes, repeat on the 2nd or 7th day, who decides, fallback to definitive count);
* art. 86 (ballots: number = registered + 20 %, at least two braille matrices per assembly, return of unused
  ballots on the day after the election, competences abroad);
* art. 89 n.º 4 (mesa decides by absolute majority of members present, president's casting vote);
* art. 96, 99, 103, 110 (24 h / 2-day transmission deadlines; 24 h reconvening);
* art. 97, 97.º-A, 98 (district / intermediate counting assemblies: start, splitting, composition, deadlines);
* art. 102, 105, 111 (district edital by the 6th day, general count from the 8th day at 9 h, national map
  within 8 days of receiving the minutes).

## Modelling choices and readings
* Days are `Nat` day numbers; `e` is the election (voting) day. "o N.º dia posterior" is `e + N`,
  "o N.º dia anterior" is `e - N`. "Antevéspera" is `e - 2`. Instants are hours since day 0
  (`day * 24 + hour`).
* Judgment facts ("motivo justificado", "por qualquer meio", "não perturbar o acto eleitoral") are `Bool` inputs.
* art. 65: "até vinte dias após o acto eleitoral" is inclusive of `e + 20`; the start is the publication day
  of the decree fixing the election.
* art. 72 n.º 2: the length of the presidential mandate is not in this article; it is the parameter
  `mandateYears`. n.º 3: "no prazo de sessenta dias após a eleição" is read as up to `e + 60`.
* art. 86 n.º 7: "em número igual ao dos eleitores inscritos ... mais 20 %" states no rounding; the exact
  requirement is `5 * ballots = 6 * registered`, satisfiable only when 5 divides the number of registered
  electors (`exact_ballots_iff`). The rounding-up reading `ballotsUp` is given as an alternative.
  This is a drafting imprecision, recorded as a note, not a finding.
* art. 89 n.º 4: absolute majority of members present (`Law.Majorias.Votes.absPresent`); the president's
  casting vote is used only on an exact tie between for and against.
* art. 97.º-A n.º 1: "um presidente de assembleia de voto por cada conjunto até 100 000 eleitores" is read
  as `ceil(electors / 100000)` (each started block of 100 000 counts).
* art. 102 "até ao 6.º dia posterior ao da votação", art. 105 "oitavo dia posterior ao da eleição",
  art. 109 (read, not in this batch) "décimo dia posterior ao da votação": "votação" / "eleição" read as the
  scheduled election day `e` (first reading of the finding below).

## Findings
* Arts. 81 n.º 3, 102 and 105: depends on the reading. A vote prevented by a calamity (or, in the
  second round, by any cause) is held «no sétimo dia posterior». The district edital is due «até ao
  6.º dia posterior ao da votação», and the general count opens «às 9 horas do oitavo dia posterior
  ao da eleição».
  - «votação» and «eleição» are those of the scheduled day: the edital is due the day before the
    repeated vote (`repeat_after_district_edital`), and its minutes (arts. 96 and 103 n.º 2, 24 h
    each) can arrive after the general count opens (`repeat_district_chain_after_general_start`).
    Art. 99 n.º 2 only allows a new meeting within 24 hours, and art. 81 n.º 7 is only for a
    repetition that proved impossible.
  - «votação» and «eleição» are those of the repeated vote, which art. 81 n.º 3 itself calls
    «eleição», and n.º 4 leaves without effect the earlier acts in that assembly: the periods run
    from the seventh day. No defect. No theorem encodes this reading.

## Notes
* art. 103 n.º 1 refers to reclamações "apresentados de harmonia com o disposto no n.º 3 do artigo 98.º", but
  art. 98 n.º 3 concerns communicating designations; the right of reclamação is in art. 98 n.º 4. The intended
  reference is obvious (art. 110 n.º 1 correctly cites art. 106 n.º 3); recorded here, not as a finding.
* art. 84 n.º 2 still refers to accreditation by the "Ministério da Comunicação Social"; the accreditation is a
  `Bool` input.

## Left out
Pure competence / composition rules without a decidable condition beyond what is encoded (art. 86 n.ºs 1–5 ballot
format, art. 99 n.º 3 telegraphic basis, art. 111 content list) are encoded only as far as they carry a condition.
-/

namespace Law.Acts.DL_319_A_1976.P022

open Law

/-! ## Art. 65 — use of rented premises -/

/-- Source: DL 319-A/1976 [decreto] art. 65 n.º 1 (vigor 1900-01-01). Tenants of urban buildings may use them
(including by sublease at no more than the rent) for the campaign, whatever the lease says, from the
publication of the decree fixing the election until 20 days after the vote. -/
def art65UseAllowed (decreePub e day : Nat) (urbanTenant isSublease : Bool) (subleaseRent rent : Nat) : Bool :=
  urbanTenant && decreePub ≤ day && day ≤ e + 20 && (!isSublease || decide (subleaseRent ≤ rent))

/-- Source: DL 319-A/1976 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Tenants, candidates and subscribers of the
candidacy are jointly and severally liable for all damage caused by that use. -/
inductive Art65Party | tenant | candidate | subscriber | other
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Jointly liable parties. -/
def art65JointlyLiable : Art65Party → Bool
  | .other => false
  | _ => true

/-- A sublease above the rent is never covered, whatever the dates. -/
theorem art65_sublease_cap (p e d sr r : Nat) (h : r < sr) :
    art65UseAllowed p e d true true sr r = false := by
  simp [art65UseAllowed]; omega

/-! ## Art. 70.º-C — early mobile voting -/

/-- Source: DL 319-A/1976 [decreto] art. 70-C n.º 2 (vigor 2020-11-12). The intention to vote early in mobility
is expressed between the 14th and the 10th day before the election. -/
def intentionOnTime (e day : Nat) : Prop := e - 14 ≤ day ∧ day ≤ e - 10

instance (e d : Nat) : Decidable (intentionOnTime e d) := by unfold intentionOnTime; infer_instance

/-- Source: DL 319-A/1976 [decreto] art. 70-C n.º 3 (vigor 2020-11-12). Data required in the intention. -/
structure Intention where
  fullName : Bool
  birthDate : Bool
  civilId : Bool
  address : Bool
  municipality : Bool
  phone : Bool

/-- Source: DL 319-A/1976 [decreto] art. 70-C n.º 3 (vigor 2020-11-12). All items a)–f) present
(the e-mail address is only "sempre que possível"). -/
def Intention.complete (i : Intention) : Bool :=
  i.fullName && i.birthDate && i.civilId && i.address && i.municipality && i.phone

/-- Source: DL 319-A/1976 [decreto] art. 70-C n.º 4 (vigor 2020-11-12). On a data mismatch the elector is
contacted within 24 hours (instants in hours). -/
def contactDeadline (detectedAt : Nat) : Nat := detectedAt + 24

/-- Source: DL 319-A/1976 [decreto] art. 70-C n.º 7 (vigor 2020-11-12). The mobile vote is cast on the 7th day
before the election, at the chosen municipality, upon identification. -/
def mobileVoteDay (e : Nat) : Nat := e - 7

/-- Source: DL 319-A/1976 [decreto] art. 70-C n.º 1 e n.º 7 (vigor 2020-11-12). A mobile early vote is valid
when the elector expressed a complete intention in time and votes on the 7th day before, identified. -/
def mobileVoteOk (e intentionDay voteDay : Nat) (i : Intention) (identified : Bool) : Prop :=
  intentionOnTime e intentionDay ∧ i.complete = true ∧ voteDay = mobileVoteDay e ∧ identified = true

/-- Source: DL 319-A/1976 [decreto] art. 70-C n.º 15 (vigor 2020-11-12). The security forces collect the
mobile-vote material on the day after the early vote. -/
def collectionDay (e : Nat) : Nat := mobileVoteDay e + 1

/-- With the election at least 14 days away, the intention window is 5 days long and closes 3 days before the
mobile vote, which itself precedes the election by a week. -/
theorem mobile_timeline (e : Nat) (h : 14 ≤ e) :
    (e - 10) - (e - 14) + 1 = 5 ∧ (e - 10) + 3 = mobileVoteDay e ∧ collectionDay e + 6 = e := by
  simp [mobileVoteDay, collectionDay]; omega

/-! ## Art. 72 — right and duty to vote -/

/-- Source: DL 319-A/1976 [decreto] art. 72 n.º 2 (vigor 1900-01-01). Not voting without justified reason makes
the citizen ineligible for organs of sovereignty and local bodies for a period equal to the presidential
mandate (`mandateYears`, a parameter). Returns the ineligibility length in years. -/
def art72Ineligibility (voted justified : Bool) (mandateYears : Nat) : Nat :=
  if voted || justified then 0 else mandateYears

/-- Source: DL 319-A/1976 [decreto] art. 72 n.º 3 (vigor 1900-01-01). The judge declares non-voting justified
if requested by the interested party within 60 days after the election. -/
def justificationRequestOnTime (e requestDay : Nat) : Prop := e ≤ requestDay ∧ requestDay ≤ e + 60

instance (e r : Nat) : Decidable (justificationRequestOnTime e r) := by
  unfold justificationRequestOnTime; infer_instance

/-- A late request cannot produce justification: whatever the judge's view, ineligibility follows. -/
def art72Outcome (e requestDay : Nat) (voted judgeAccepts : Bool) (mandateYears : Nat) : Nat :=
  art72Ineligibility voted (judgeAccepts && decide (justificationRequestOnTime e requestDay)) mandateYears

theorem art72_late_request (e r m : Nat) (hr : e + 60 < r) (b : Bool) :
    art72Outcome e r false b m = m := by
  simp [art72Outcome, art72Ineligibility, justificationRequestOnTime]; omega

/-! ## Arts. 73, 83, 84 — the 500 m zone -/

/-- Source: DL 319-A/1976 [decreto] art. 73 n.º 2 (vigor 1900-01-01). Inside the polling place or within 500 m
nobody may reveal for whom they will vote or voted (distance in metres; 0 = inside). -/
def mayRevealVote (distance : Nat) : Bool := decide (500 < distance)

/-- Source: DL 319-A/1976 [decreto] art. 83 n.º 1 e n.º 2 (vigor 1995-04-27). Propaganda (including showing
symbols, acronyms, badges or stickers of candidacies, parties or coalitions) is banned inside polling places
and within 500 m. -/
def propagandaAllowed (distance : Nat) (isPropagandaOrSymbol : Bool) : Bool :=
  !isPropagandaOrSymbol || decide (500 < distance)

/-- Source: DL 319-A/1976 [decreto] art. 84 n.º 2 c) (vigor 1900-01-01). Reporters may not gather material that
could breach vote secrecy inside the assembly or within 500 m. -/
def reportageAllowed (distance : Nat) (mayBreachSecrecy : Bool) : Bool :=
  !mayBreachSecrecy || decide (500 < distance)

/-- The three zones coincide: at every distance, the secrecy, propaganda and reportage bans apply together. -/
theorem zones_coincide (d : Nat) :
    mayRevealVote d = propagandaAllowed d true ∧ propagandaAllowed d true = reportageAllowed d true := by
  simp [mayRevealVote, propagandaAllowed, reportageAllowed]

/-- Who is in the polling place. -/
inductive Presence | electorHere | candidate | mandatary | districtRep | delegate | accreditedReporter | other
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 84 n.º 1 e n.º 2 (vigor 1900-01-01). The president orders out anyone
who cannot vote there, except candidates, their mandataries and district representatives, candidacy delegates,
and accredited media agents who identified themselves and do not disturb the act. -/
def mayStay (p : Presence) (identifiedToMesa disturbs : Bool) : Bool :=
  match p with
  | .other => false
  | .accreditedReporter => identifiedToMesa && !disturbs
  | _ => true

/-- Source: DL 319-A/1976 [decreto] art. 84 n.º 3 (vigor 1900-01-01). Images and reportage may be broadcast
only after the assemblies close (instants in hours). -/
def broadcastAllowed (closingAt t : Nat) : Bool := decide (closingAt ≤ t)

/-! ## Art. 80 — closing the vote -/

/-- Source: DL 319-A/1976 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Electors are admitted until 19 h; after
that only those already present may vote. `arrivalMin`: minutes after midnight on election day. -/
def admitted (arrivalMin : Nat) : Bool := decide (arrivalMin ≤ 19 * 60)

/-- Source: DL 319-A/1976 [decreto] art. 80 n.º 2 (vigor 1900-01-01). The president closes the vote once all
registered electors have voted or, after 19 h, once all present electors have voted. -/
def mayClose (nowMin registered voted presentNotVoted : Nat) : Bool :=
  decide (registered ≤ voted) || (decide (19 * 60 < nowMin) && presentNotVoted == 0)

/-- Before 19 h the vote can close only if everyone registered has voted. -/
theorem no_early_close (t r v p : Nat) (ht : t ≤ 19 * 60) (hv : v < r) : mayClose t r v p = false := by
  simp [mayClose]; omega

/-! ## Art. 81 — vote not held -/

/-- Causes of non-realisation. -/
inductive Cause | mesaNotFormed | tumult | calamity
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 81 n.º 1 (vigor 2011-12-01). The vote cannot take place if the mesa
cannot be formed, a tumult interrupts operations for more than three hours, or a calamity strikes the parish on
election day or the three days before (`calamityDaysBefore`: 0 = election day). -/
def voteImpeded (mesaNotFormed : Bool) (tumultHours : Nat) (calamityDaysBefore : Option Nat) : Bool :=
  mesaNotFormed || decide (3 < tumultHours) ||
    (match calamityDaysBefore with | some k => decide (k ≤ 3) | none => false)

/-- Source: DL 319-A/1976 [decreto] art. 81 n.º 2 e n.º 3 (vigor 2011-12-01). Day of the new vote: second day
after for mesa / tumult in the first round; seventh day after for a calamity in the first round or any cause in
the second round. -/
def repeatDay (e : Nat) (secondRound : Bool) (c : Cause) : Nat :=
  if !secondRound && c != .calamity then e + 2 else e + 7

/-- Source: DL 319-A/1976 [decreto] art. 81 n.º 5 (vigor 2011-12-01). Who recognises the impossibility and
postpones: the mayor, or in the autonomous regions the Representative of the Republic. -/
inductive Decider | presidenteCamara | representanteRepublica
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 81 n.º 5 e n.º 6 (vigor 2011-12-01). -/
def art81Decider (autonomousRegion : Bool) : Decider :=
  if autonomousRegion then .representanteRepublica else .presidenteCamara

/-- Source: DL 319-A/1976 [decreto] art. 81 n.º 7 (vigor 2011-12-01). If the repetition proved impossible for a
cause of n.º 1, the definitive count proceeds without the missing vote. -/
def countWithoutMissing (repeatImpeded : Bool) : Bool := repeatImpeded

/-! ## Art. 86 — ballots and braille matrices -/

/-- Source: DL 319-A/1976 [decreto] art. 86 n.º 7 (vigor 2018-08-18). Ballots sent equal registered electors
plus 20 % (exact reading), and at least two braille matrices per assembly or section. -/
def shipmentOkExact (registered ballots matrices : Nat) : Prop :=
  5 * ballots = 6 * registered ∧ 2 ≤ matrices

/-- Source: DL 319-A/1976 [decreto] art. 86 n.º 7 (vigor 2018-08-18). Rounding-up reading of "mais 20 %". -/
def ballotsUp (registered : Nat) : Nat := registered + (registered + 4) / 5

/-- The exact reading of art. 86 n.º 7 can be met only when 5 divides the number of registered electors. -/
theorem exact_ballots_iff (r : Nat) : (∃ b, 5 * b = 6 * r) ↔ r % 5 = 0 := by
  constructor
  · rintro ⟨b, hb⟩; omega
  · intro h; exact ⟨6 * (r / 5), by omega⟩

theorem ballotsUp_covers (r : Nat) : 6 * r ≤ 5 * ballotsUp r ∧ 5 * ballotsUp r < 6 * r + 5 := by
  unfold ballotsUp; omega

/-- Source: DL 319-A/1976 [decreto] art. 86 n.º 8 (vigor 2018-08-18). Polling presidents return unused and
spoiled ballots and the braille matrices on the day after the election. -/
def ballotReturnDay (e : Nat) : Nat := e + 1

/-- Source: DL 319-A/1976 [decreto] art. 86 n.º 9 (vigor 2018-08-18). Abroad, the mayor's competences pass to
the president of the registration committee. -/
def ballotAuthorityAbroad (abroad : Bool) : String :=
  if abroad then "presidente da comissão recenseadora" else "presidente da câmara municipal"

/-! ## Art. 89 — mesa deliberations -/

/-- Source: DL 319-A/1976 [decreto] art. 89 n.º 4 (vigor 1900-01-01). Mesa deliberations: absolute majority of
members present; on a tie the president's vote decides. `presidentFor`: the president voted in favour. -/
def mesaApproves (present inFavour against : Nat) (presidentFor : Bool) : Prop :=
  Law.Majorias.Votes.absPresent present inFavour ∨ (inFavour = against ∧ presidentFor = true)

/-- With abstentions, a measure can fail although nobody voted against: 2 for, 0 against, 3 abstaining. -/
theorem abstentions_block : ¬ mesaApproves 5 2 0 false ∧ ¬ mesaApproves 5 2 0 true := by
  simp [mesaApproves, Law.Majorias.Votes.absPresent]

/-! ## Arts. 96, 99, 103, 110 — transmission deadlines (instants in hours, or day numbers) -/

/-- Source: DL 319-A/1976 [decreto] art. 96 (vigor 1900-01-01). Polling presidents deliver minutes, registers and
documents to the district counting assembly within 24 hours after the local count. -/
def pollingDocsDeadline (localCountEnd : Nat) : Nat := localCountEnd + 24

/-- Source: DL 319-A/1976 [decreto] art. 99 n.º 2 (vigor 1900-01-01). If some polling assembly's elements are
missing, the count starts with the rest and the president fixes a new meeting within the next 24 hours. -/
def reconveneOk (startAt reconveneAt : Nat) : Prop := startAt < reconveneAt ∧ reconveneAt ≤ startAt + 24

/-- Source: DL 319-A/1976 [decreto] art. 103 n.º 2 (vigor 2011-12-01). Two copies of the district minutes are sent
to the general counting assembly within 24 hours after the district count ends. -/
def districtMinutesDeadline (districtEnd : Nat) : Nat := districtEnd + 24

/-- Source: DL 319-A/1976 [decreto] art. 110 n.º 2 (vigor 1900-01-01). Two copies of the general minutes go to the
CNE within the two days after the general count ends (day numbers). -/
def generalMinutesDeadline (generalEndDay : Nat) : Nat := generalEndDay + 2

/-! ## Arts. 97, 97.º-A, 98 — counting assemblies -/

/-- Source: DL 319-A/1976 [decreto] art. 97 n.º 1 (vigor 2018-08-18). The district counting assembly starts at
9 h on the day after the election (instant in hours). -/
def districtStart (e : Nat) : Nat := (e + 1) * 24 + 9

inductive District | lisboa | porto | aveiro | braga | setubal | otherDistrict
  deriving DecidableEq, Repr

/-- Source: DL 319-A/1976 [decreto] art. 97 n.º 2 e n.º 3 (vigor 2018-08-18). Maximum number of counting
assemblies a district may be split into: four in Lisbon and Porto, two in Aveiro, Braga and Setúbal, no split
elsewhere. -/
def maxAssemblies : District → Nat
  | .lisboa | .porto => 4
  | .aveiro | .braga | .setubal => 2
  | .otherDistrict => 1

/-- Source: DL 319-A/1976 [decreto] art. 97 n.º 2 e n.º 3 (vigor 2018-08-18). A split is valid if decided by
the 14th day before the election, respects municipal unity and stays within the district's maximum. -/
def splitOk (e decisionDay : Nat) (d : District) (n : Nat) (keepsMunicipalities : Bool) : Prop :=
  1 ≤ n ∧ n ≤ maxAssemblies d ∧ (n = 1 ∨ (decisionDay ≤ e - 14 ∧ keepsMunicipalities = true))

/-- Source: DL 319-A/1976 [decreto] art. 97-A n.º 1 (vigor 2018-08-18). Members of an intermediate counting
assembly: the consular head, one jurist and one polling-assembly president per (started) block of 100 000
electors. -/
def intermediateMembers (electors : Nat) : Nat := 2 + (electors + 99999) / 100000

/-- Source: DL 319-A/1976 [decreto] art. 97-A n.º 1 e n.º 2 (vigor 2018-08-18). Constituted by the day before
the eve of the start of voting; starts at 9 h the day after the last voting day. -/
def intermediateConstitutedBy (firstVotingDay : Nat) : Nat := firstVotingDay - 2

/-- Source: DL 319-A/1976 [decreto] art. 97-A n.º 2 (vigor 2018-08-18). Start instant (hours). -/
def intermediateStart (lastVotingDay : Nat) : Nat := (lastVotingDay + 1) * 24 + 9

/-- Source: DL 319-A/1976 [decreto] art. 97-A n.º 3 (vigor 2018-08-18). Results counted by the 4th day after the
last voting day; minutes sent at once to the general counting assembly. -/
def intermediateResultsBy (lastVotingDay : Nat) : Nat := lastVotingDay + 4

/-- Source: DL 319-A/1976 [decreto] art. 98 n.º 1 (vigor 2011-12-01). Voting members of the district assembly:
1 magistrate + 2 jurists + 2 teachers + 6 polling presidents (the secretary has no vote). -/
def districtVotingMembers : Nat := 1 + 2 + 2 + 6

/-- An 11-member body with the president's casting vote: ties are possible only with abstentions or absences. -/
theorem district_members_odd : districtVotingMembers % 2 = 1 := by decide

/-- Source: DL 319-A/1976 [decreto] art. 98 n.º 2 e n.º 3 (vigor 2011-12-01). The assembly is constituted by the
eve's eve of the election; designations c) and d) reach the president at least 3 days before the election. -/
def art98Timely (e constitutedDay designationsDay : Nat) : Prop :=
  constitutedDay ≤ e - 2 ∧ designationsDay ≤ e - 3

/-- Source: DL 319-A/1976 [decreto] art. 98 n.º 5 (vigor 2011-12-01). Members are excused from work with full pay
while the assembly works, if they prove it with a document signed by the president. -/
def excusedWithPay (member duringAssembly hasSignedProof : Bool) : Bool :=
  member && duringAssembly && hasSignedProof

/-! ## Arts. 102, 105, 111 — results timetable -/

/-- Source: DL 319-A/1976 [decreto] art. 102 (vigor 2011-12-01). District results published by edital by the 6th
day after the vote. -/
def districtEditalBy (e : Nat) : Nat := e + 6

/-- Source: DL 319-A/1976 [decreto] art. 105 (vigor 1985-11-27). The general counting assembly starts at 9 h on
the 8th day after the election, at the Tribunal Constitucional (instant in hours). -/
def generalStart (e : Nat) : Nat := (e + 8) * 24 + 9

/-- Source: DL 319-A/1976 [decreto] art. 111 (vigor 1985-11-27). The CNE publishes the national map within
8 days of receiving the general minutes. -/
def nationalMapBy (minutesReceivedDay : Nat) : Nat := minutesReceivedDay + 8

/-- Source: DL 319-A/1976 [decreto] art. 111 (vigor 1985-11-27). Required contents of the national map. -/
structure NationalMap where
  registered : Bool
  voters : Bool
  blankAndNull : Bool
  votesAndPctPerCandidate : Bool
  electedOrRunoffNames : Bool

/-- Source: DL 319-A/1976 [decreto] art. 111 a) a e) (vigor 1985-11-27). -/
def NationalMap.complete (m : NationalMap) : Bool :=
  m.registered && m.voters && m.blankAndNull && m.votesAndPctPerCandidate && m.electedOrRunoffNames

/-- Ordinary case: if voting abroad ends no later than the election day, intermediate results (day +4) and the
district edital (day +6) both precede the general count (day +8). -/
theorem ordinary_timeline (e last : Nat) (h : last ≤ e) :
    intermediateResultsBy last < districtEditalBy e ∧ districtEditalBy e * 24 < generalStart e ∧
    districtStart e < generalStart e := by
  simp [intermediateResultsBy, districtEditalBy, generalStart, districtStart]; omega

/-! ### Repeated vote on the 7th day (depends on the reading, see Findings) -/

/-- Finding that depends on the reading: if «votação» in art. 102 is that of the scheduled day, a
repeated vote under art. 81 n.º 3 (calamity in the first round, or any cause in the second) takes
place after the deadline for the district edital. If it is the repeated one, there is no defect. -/
theorem repeat_after_district_edital (e : Nat) (c : Cause) (second : Bool)
    (h : second = true ∨ c = .calamity) : districtEditalBy e < repeatDay e second c := by
  unfold repeatDay districtEditalBy
  cases c <;> cases second <;> simp_all

/-- The same finding, under the same reading of «eleição» in art. 105: a repeated vote on day +7
whose local count ends at 21 h: the art. 96 delivery deadline (21 h on day +8) and a fortiori the
art. 103 n.º 2 deadline for the district minutes both fall after the general count opens at 9 h on
day +8 (art. 105). -/
theorem repeat_district_chain_after_general_start (e : Nat) :
    generalStart e < pollingDocsDeadline (repeatDay e true .calamity * 24 + 21) ∧
    generalStart e < districtMinutesDeadline (pollingDocsDeadline (repeatDay e true .calamity * 24 + 21)) := by
  simp [generalStart, pollingDocsDeadline, districtMinutesDeadline, repeatDay]; omega

/-- By contrast, the 2nd-day repetition (art. 81 n.º 2) fits before the district edital deadline. -/
theorem early_repeat_fits (e : Nat) (c : Cause) (hc : c ≠ .calamity) :
    repeatDay e false c + 4 = districtEditalBy e := by
  cases c <;> simp_all [repeatDay, districtEditalBy] <;> omega

end Law.Acts.DL_319_A_1976.P022
