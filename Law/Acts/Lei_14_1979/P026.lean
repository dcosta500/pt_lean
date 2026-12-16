import Law.Common
import Law.Majorias.Votes

/-!
# Lei 14/1979 (election of the Assembleia da República), batch 026: campaign, voting day, counting

## Articles formalized
Art. 52, 53, 59 g) h), 62, 63, 65, 66, 69, 73, 74, 79-C, 82, 89, 90, 92, 93, 95, 99, 106, 106-B, 106-E, 106-I,
107, 108 (all articles of the batch).

## Modelling choices and readings
* Days are `Int` offsets from the election day (`0`); `-3` is "três dias antes", `+2` the "2.º dia posterior".
  A deadline "até N dias antes" is met iff the act happens on day `≤ -N`. A deadline counted from the opening of
  the campaign is counted from the opening day `campaignOpen = -14` (art. 53).
* Art. 53: the campaign runs from day `-14` to the end of day `-2` (antevéspera), both included: 13 days.
* Times of day are minutes after midnight; 2 h of the following night is `24*60 + 120`.
* Art. 59 g): the general closing limit of DL 406/74 art. 11 is not in this text and is a parameter; "alargado até
  às 2 horas" is read as: during the campaign the limit is the later of the general limit and 02:00.
* Art. 62: weekday 0 = Monday … 6 = Sunday (`Law.Date.weekday`). The election weekday is an input (the article does
  not fix it); the campaign total of television time is computed from it.
* Art. 63 n.º 1: "mínimo de 25 %" is `≥ 25 %` of candidates and of circles. The weight of the proportional split is
  not stated; it is an input, zero for parties below the threshold.
* Art. 69 n.º 6: the price cap is the net receipt of a normal show sold to one quarter of capacity, given as the
  net receipt of a full house (`4 * price ≤ fullHouseNet`).
* Art. 89 n.º 3: "depois das 19 horas" is read strictly (admission is still open at 19:00, n.º 2).
* Art. 95 n.º 7: "número igual ao dos eleitores inscritos ... mais 20 %" is rounded up to whole ballots.
* Art. 99 n.º 4: "maioria absoluta dos membros presentes" is `Votes.absPresent`; two readings of the casting vote
  are compared (`casting vote counts double` vs `casting vote decides any tie between for and against`).
* Distances "até à distância de 500 m" are inclusive.
* Art. 74: the window runs from the publication of the decree setting the election day to 20 days after the
  election, both included (calendar days with `Law.Date`).

## Findings
None. `art99_readings_differ` shows that the two readings of the casting vote differ exactly when a tie between
for and against comes with two or more abstentions; the text does not say which applies (not claimed as a finding).

## Left out
Purely organisational parts (who delivers what, content of the forms of art. 79-C n.º 3, composition of the
arbitral commissions beyond the member count, joint liability of art. 74 n.º 2, steps of art. 106-I n.ºs 2 to 8).
-/

namespace Law.Acts.Lei_14_1979.P026

/-- Day offset relative to the election day (negative = before). -/
abbrev Day := Int

/-! ## Art. 53 — campaign period -/

/-- Source: Lei 14/1979 [decreto] art. 53 (vigor 1995-04-12). Campaign opens on the 14th day before the election. -/
def campaignOpen : Day := -14

/-- Source: Lei 14/1979 [decreto] art. 53 (vigor 1995-04-12). Campaign ends at 24 h of the antevéspera (day -2). -/
def campaignClose : Day := -2

/-- Source: Lei 14/1979 [decreto] art. 53 (vigor 1995-04-12). Day `d` lies within the campaign period. -/
def inCampaign (d : Day) : Prop := campaignOpen ≤ d ∧ d ≤ campaignClose

instance (d : Day) : Decidable (inCampaign d) := by unfold inCampaign; infer_instance

theorem campaign_length : campaignClose - campaignOpen + 1 = 13 := by decide

/-- The day before the election (reflection day) and the election day are outside the campaign. -/
theorem eve_and_election_day_outside : ¬ inCampaign (-1) ∧ ¬ inCampaign 0 := by decide

/-- "Até N dias antes da abertura da campanha": latest day allowed. -/
def beforeOpening (n : Nat) : Day := campaignOpen - n

/-! ## Art. 52 — working materials of the polling stations -/

/-- Source: Lei 14/1979 [decreto] art. 52 n.º 1 (vigor 2018-08-18). Minutes book, forms and maps delivered by the
mayor to each polling-station president at the latest three days before the election (also n.º 2: ballots and
braille matrices). -/
def art52OnTime (deliveryDay : Day) : Prop := deliveryDay ≤ -3

/-! ## Art. 59 — freedom of assembly during the campaign -/

/-- Source: Lei 14/1979 [decreto] art. 59 g) (vigor 1995-04-12). Latest end time (minutes after midnight of the
meeting day) of a meeting: the general limit of DL 406/74 art. 11 (parameter), extended to 02:00 during the
campaign. -/
def meetingEndLimit (generalLimit : Nat) (duringCampaign : Bool) : Nat :=
  if duringCampaign then max generalLimit (24 * 60 + 120) else generalLimit

theorem campaign_limit_never_earlier (g : Nat) (c : Bool) : g ≤ meetingEndLimit g c := by
  cases c <;> simp [meetingEndLimit] <;> omega

/-- Source: Lei 14/1979 [decreto] art. 59 h) (vigor 1995-04-12). The appeal of DL 406/74 art. 14 n.º 1 goes to
the Tribunal Constitucional within 48 hours. -/
def art59AppealOnTime (hoursElapsed : Nat) : Prop := hoursElapsed ≤ 48

/-! ## Art. 62 — broadcasting time -/

inductive Station
  | rtpOrPrivateTV        -- a) RTP (all channels) and private television
  | rdp                   -- b) RDP, OM and FM, all regional transmitters and international
  | privateNationalRadio  -- c)
  | privateRegionalRadio  -- d)
  | privateLocalRadio     -- e)
  deriving DecidableEq, Repr

/-- A block: (start hour, end hour, minutes). -/
abbrev Block := Nat × Nat × Nat

/-- Source: Lei 14/1979 [decreto] art. 62 n.º 2 (vigor 2026-07-24). Daily reserved blocks by station and weekday
(0 = Monday … 6 = Sunday): TV 15 min Mon-Fri, 30 min Sat-Sun, 19-22 h; RDP 3 × 20 min; private national radio
20 + 40 min; regional and local radio 2 × 15 min. -/
def blocks : Station → Nat → List Block
  | .rtpOrPrivateTV, w => if w ≤ 4 then [(19, 22, 15)] else [(19, 22, 30)]
  | .rdp, _ => [(7, 12, 20), (12, 19, 20), (19, 24, 20)]
  | .privateNationalRadio, _ => [(7, 12, 20), (19, 24, 40)]
  | .privateRegionalRadio, _ => [(7, 12, 15), (19, 24, 15)]
  | .privateLocalRadio, _ => [(7, 12, 15), (19, 24, 15)]

/-- Source: Lei 14/1979 [decreto] art. 62 n.º 2 (vigor 2026-07-24). Total daily minutes reserved. -/
def dailyMinutes (s : Station) (w : Nat) : Nat := ((blocks s w).map (fun b => b.2.2)).foldl (· + ·) 0

/-- The radio blocks add up to the stated daily totals (60, 60, 30, 30 minutes). -/
theorem radio_totals (w : Nat) :
    dailyMinutes .rdp w = 60 ∧ dailyMinutes .privateNationalRadio w = 60 ∧
    dailyMinutes .privateRegionalRadio w = 30 ∧ dailyMinutes .privateLocalRadio w = 30 := by
  simp [dailyMinutes, blocks]

/-- Every block fits in its stated time window. -/
theorem blocks_fit (s : Station) (w : Nat) (h : w < 7) :
    ∀ b ∈ blocks s w, b.2.2 ≤ (b.2.1 - b.1) * 60 := by
  cases s <;> revert w <;> decide

/-- Source: Lei 14/1979 [decreto] art. 62 n.º 2 a) (vigor 2026-07-24). Television minutes over the whole campaign
(days -14 … -2) when the election falls on weekday `ew`. -/
def tvCampaignMinutes (ew : Nat) : Nat :=
  ((List.range 13).map (fun k => dailyMinutes .rtpOrPrivateTV ((ew + 7 * 2 - (k + 2)) % 7))).foldl (· + ·) 0

/-- The campaign always holds 3 or 4 weekend days, so total TV time is 240 or 255 minutes depending on the
election weekday; for a Sunday election it is 240. -/
theorem tv_total_range : ∀ ew < 7, tvCampaignMinutes ew = 240 ∨ tvCampaignMinutes ew = 255 := by decide

theorem tv_total_sunday : tvCampaignMinutes 6 = 240 := by decide

/-- Source: Lei 14/1979 [decreto] art. 62 n.º 3 (vigor 2026-07-24). Stations indicate their schedule to the CNE at
the latest 10 days before the campaign opens. -/
def art62ScheduleOnTime (d : Day) : Prop := d ≤ beforeOpening 10

theorem art62_schedule_day : beforeOpening 10 = -24 := by decide

/-- Source: Lei 14/1979 [decreto] art. 62 n.º 4 (vigor 2026-07-24). Records of the emissions must be kept for one
year: they may be discarded only from the anniversary of the emission. -/
def art62MayDiscard (emission today : Law.Date) : Prop :=
  (⟨emission.y + 1, emission.m, emission.d⟩ : Law.Date) ≤ today

/-! ## Art. 63 — distribution of the reserved times -/

/-- Source: Lei 14/1979 [decreto] art. 63 n.º 1 (vigor 2026-07-24). Eligibility for the proportional share of
national stations (RTP, private TV, RDP on all transmitters, private national radio): at least 25 % of all
candidates and of all circles. -/
def nationalEligible (cands totalCands circles totalCircles : Nat) : Prop :=
  4 * cands ≥ totalCands ∧ 4 * circles ≥ totalCircles

instance (a b c d : Nat) : Decidable (nationalEligible a b c d) := by unfold nationalEligible; infer_instance

/-- Source: Lei 14/1979 [decreto] art. 63 n.º 1 (vigor 2026-07-24). Weight in the proportional split (criterion of
proportionality not stated, so an input); zero below the threshold. -/
def nationalWeight (cands totalCands circles totalCircles weight : Nat) : Nat :=
  if nationalEligible cands totalCands circles totalCircles then weight else 0

/-- Both thresholds are needed: running everywhere with too few candidates gives no national time. -/
theorem both_thresholds_needed :
    ¬ nationalEligible 10 100 22 22 ∧ ¬ nationalEligible 50 100 1 22 := by decide

/-- Source: Lei 14/1979 [decreto] art. 63 n.º 2 (vigor 2026-07-24). International and regional RDP and private
regional/local radio: equal shares among those with candidates in a covered circle. -/
def regionalEligible (hasCandidatesInCoveredCircle : Bool) : Bool := hasCandidatesInCoveredCircle

/-- Source: Lei 14/1979 [decreto] art. 63 n.º 3 (vigor 2026-07-24). CNE organises the series of emissions at the
latest three days before the campaign opens. -/
def art63SeriesOnTime (d : Day) : Prop := d ≤ beforeOpening 3

/-! ## Art. 65 — theatres and venues -/

/-- Source: Lei 14/1979 [decreto] art. 65 n.º 1 (vigor 2011-12-01). Owners declare usable venues at the latest
10 days before the campaign opens. -/
def art65DeclarationOnTime (d : Day) : Prop := d ≤ beforeOpening 10

/-- Source: Lei 14/1979 [decreto] art. 65 n.º 1 (vigor 2011-12-01). The mayor may requisition venues when there is
no declaration or a proven shortage (judgment input). -/
def mayRequisition (declared provenShortage : Bool) : Bool := !declared || provenShortage

/-- Source: Lei 14/1979 [decreto] art. 65 n.º 2 (vigor 2011-12-01). The time is shared equally among the parties
and coalitions that want it and have candidates in the circle where the venue is. -/
def venueEntitled (wants hasCandidatesInCircle : Bool) : Bool := wants && hasCandidatesInCircle

/-- Source: Lei 14/1979 [decreto] art. 65 n.º 3 (vigor 2011-12-01). The mayor allocates days and hours at the
latest three days before the campaign opens. -/
def art65AllocationOnTime (d : Day) : Prop := d ≤ beforeOpening 3

/-- The venue declaration deadline (art. 65 n.º 1) and the stations' schedule deadline (art. 62 n.º 3) fall on the
same day, and the venue allocation (art. 65 n.º 3) on the same day as the CNE series (art. 63 n.º 3): day -17. -/
theorem deadlines_coincide : beforeOpening 10 = -24 ∧ beforeOpening 3 = -17 := by decide

/-! ## Art. 66 — posters and sound propaganda -/

/-- Source: Lei 14/1979 [decreto] art. 66 n.º 1 (vigor 1900-01-01). Parish councils set up poster spaces at the
latest three days before the campaign starts. -/
def art66SpacesOnTime (d : Day) : Prop := d ≤ beforeOpening 3

/-- Source: Lei 14/1979 [decreto] art. 66 n.º 2 (vigor 1900-01-01). As many reserved spaces as lists in the circle. -/
def spacesRequired (listsInCircle : Nat) : Nat := listsInCircle

inductive Place
  | nationalMonument | religiousBuilding | sovereignOrRegionalOrLocalSeat | trafficSign
  | insidePublicBuilding | insideBuildingOpenToPublic | other
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 66 n.ºs 3 e 4 (vigor 1900-01-01). Posting is allowed without authorization
or notice (n.º 3) except at the places listed in n.º 4 (shops included in "franqueados ao público"). -/
def postingAllowed : Place → Bool
  | .other => true
  | _ => false

/-! ## Art. 69 — cost of use -/

/-- Source: Lei 14/1979 [decreto] art. 69 n.ºs 2 e 5 (vigor 2026-07-24). Compensation by the State under the
homologated tables covers alíneas a) to d) of art. 62 n.º 2; local radio (e) is compensated under LO 1/2001
art. 61. -/
def compensatedByTables : Station → Bool
  | .privateLocalRadio => false
  | _ => true

/-- Source: Lei 14/1979 [decreto] art. 69 n.º 2 (vigor 2026-07-24). Tables homologated at the latest on the sixth
day before the campaign opens. -/
def art69TablesOnTime (d : Day) : Prop := d ≤ beforeOpening 6

/-- Source: Lei 14/1979 [decreto] art. 69 n.ºs 3 e 4 (vigor 2026-07-24). Members of the arbitral commission:
national (n.º 3) = SGMAI + IGF + one per station; regional radio (n.º 4) = 5. -/
def arbitralMembers (national : Bool) (stations : Nat) : Nat := if national then 2 + stations else 5

/-- Source: Lei 14/1979 [decreto] art. 69 n.ºs 6 e 7 (vigor 2026-07-24). Venue price: at most the net receipt of a
normal show with a quarter of the capacity (`fullHouseNet / 4`), uniform for all candidacies. -/
def venuePriceOk (fullHouseNet : Cents) (prices : List Cents) : Prop :=
  (∀ p ∈ prices, 4 * p ≤ fullHouseNet) ∧ (∀ p ∈ prices, ∀ q ∈ prices, p = q)

/-- Source: Lei 14/1979 [decreto] art. 69 n.º 1 (vigor 2026-07-24). Use of broadcasts, press and public buildings
under the preceding articles is free of charge to the candidacies. -/
def chargeToCandidacy (_station : Station) : Cents := 0

/-! ## Art. 73 and 74 — telephone, leases -/

/-- Source: Lei 14/1979 [decreto] art. 73 n.º 1 (vigor 1900-01-01). One telephone per circle with candidates. -/
def phonesEntitled (circlesWithCandidates : Nat) : Nat := circlesWithCandidates

/-- Source: Lei 14/1979 [decreto] art. 73 n.º 2 (vigor 1900-01-01). Request lawful from the presentation of the
candidacies; installation within 8 days of the request. -/
def art73Ok (candidacyDay requestDay installDay : Int) : Prop :=
  candidacyDay ≤ requestDay ∧ installDay - requestDay ≤ 8

/-- Source: Lei 14/1979 [decreto] art. 74 n.º 1 (vigor 1900-01-01). Tenants may assign leased urban premises to
the campaign from the publication of the decree setting the election until 20 days after it, including by
sublease at no more than the rent. -/
def art74Allowed (decreePub election t : Law.Date) (subleaseValue rent : Cents) : Prop :=
  decreePub.toDays ≤ t.toDays ∧ t.toDays ≤ election.toDays + 20 ∧ subleaseValue ≤ rent

/-! ## Art. 79-C — early voting in mobility -/

/-- Source: Lei 14/1979 [decreto] art. 79-C n.º 2 (vigor 2020-11-12). Intention expressed between the 14th and the
10th day before the election. -/
def intentionOnTime (d : Day) : Prop := -14 ≤ d ∧ d ≤ -10

/-- Source: Lei 14/1979 [decreto] art. 79-C n.º 7 (vigor 2020-11-12). Mobility vote on the 7th day before. -/
def mobilityVoteDay : Day := -7

/-- Source: Lei 14/1979 [decreto] art. 79-C n.º 4 (vigor 2020-11-12). Data mismatch: voter contacted within 24 h. -/
def mismatchContactOnTime (hours : Nat) : Prop := hours ≤ 24

/-- Source: Lei 14/1979 [decreto] art. 79-C n.º 15 (vigor 2020-11-12). Collection of the material on the day after
the vote. -/
def collectionDay : Day := mobilityVoteDay + 1

/-- Source: Lei 14/1979 [decreto] art. 79-C n.ºs 8 a 11 (vigor 2020-11-12). Envelopes: the white one holds the
ballot, the blue one holds the white one and bears the voter's data and security seal. -/
inductive Envelope | white | blue deriving DecidableEq, Repr

def envelopeContains : Envelope → String
  | .white => "boletim de voto"
  | .blue => "sobrescrito branco"

/-- The intention window opens with the campaign and the mobility vote falls inside the campaign. -/
theorem mobility_inside_campaign :
    (∀ d, intentionOnTime d → inCampaign d) ∧ inCampaign mobilityVoteDay ∧ inCampaign collectionDay := by
  refine ⟨fun d h => ?_, by decide, by decide⟩
  exact ⟨h.1, Int.le_trans h.2 (by decide)⟩

/-! ## Art. 82, 92, 93 — secrecy, propaganda, presence -/

/-- Source: Lei 14/1979 [decreto] art. 82 n.º 2 (vigor 1900-01-01). Revealing one's vote is forbidden inside the
polling station and up to 500 m from it (also art. 92 n.º 1 for propaganda, art. 93 n.º 3 c) for reporting). -/
def within500 (insideStation : Bool) (distanceM : Nat) : Prop := insideStation = true ∨ distanceM ≤ 500

/-- Source: Lei 14/1979 [decreto] art. 92 n.º 1 (vigor 1995-04-12). Propaganda (incl. symbols, n.º 2) forbidden
inside and up to 500 m from the polling station. -/
def propagandaForbidden (insideStation : Bool) (distanceM : Nat) : Prop := within500 insideStation distanceM

/-- Source: Lei 14/1979 [decreto] art. 82 n.º 1 (vigor 1900-01-01). An authority may ask about one's vote only for
non-identifiable statistics; no one can be compelled to reveal it. -/
def authorityMayAsk (nonIdentifiableStatistics : Bool) : Bool := nonIdentifiableStatistics

/-- Source: Lei 14/1979 [decreto] art. 93 n.ºs 1 e 2 (vigor 1900-01-01). Who may stay in the polling station. -/
def mayStay (canVoteHere candidate mandatario delegate media : Bool) : Bool :=
  canVoteHere || candidate || mandatario || delegate || media

/-- Source: Lei 14/1979 [decreto] art. 93 n.º 4 (vigor 1900-01-01). Images and reports may be broadcast only after
the polling stations close. -/
def mayBroadcast (stationsClosed : Bool) : Bool := stationsClosed

/-! ## Art. 89 — closing of the vote -/

/-- Source: Lei 14/1979 [decreto] art. 89 n.º 2 (vigor 1900-01-01). Admission until 19:00; afterwards only voters
present may vote. -/
def mayVote (arrivalMin : Nat) (presentAt19 : Bool) : Bool := arrivalMin ≤ 19 * 60 || presentAt19

/-- Source: Lei 14/1979 [decreto] art. 89 n.º 3 (vigor 1900-01-01). Voting is declared closed when all registered
voted, or after 19:00 when all present voted. -/
def mayClose (nowMin : Nat) (allRegisteredVoted allPresentVoted : Bool) : Bool :=
  allRegisteredVoted || (decide (nowMin > 19 * 60) && allPresentVoted)

theorem no_early_close_unless_all (t : Nat) (h : t ≤ 19 * 60) (p : Bool) :
    mayClose t false p = false := by
  simp [mayClose, Nat.not_lt.mpr h]

/-! ## Art. 90 — vote not held -/

/-- Source: Lei 14/1979 [decreto] art. 90 n.º 1 (vigor 2011-12-01). The vote cannot take place if the board cannot
be constituted, a riot interrupts operations for more than three hours, or a calamity hits the parish on the
election day or in the three preceding days (`calamityDay` = offset of the calamity, if any). -/
def voteCannotTakePlace (boardConstituted : Bool) (interruptionMin : Nat) (calamityDay : Option Day) : Bool :=
  !boardConstituted || decide (interruptionMin > 180) ||
    (match calamityDay with
     | some d => decide (-3 ≤ d ∧ d ≤ 0)
     | none => false)

inductive Art90Outcome
  | noNewVote                 -- a)
  | newVote (day : Day)       -- b)
  | finalCountWithout         -- c)
  deriving DecidableEq, Repr

/-- Source: Lei 14/1979 [decreto] art. 90 n.º 2 (vigor 2011-12-01). Rules applied in order: no new vote if the
result does not affect the seats; otherwise a new vote on the same weekday of the following week (+7); if that
proves impossible, final count without the missing vote. -/
def art90Outcome (indifferent newVotePossible : Bool) : Art90Outcome :=
  if indifferent then .noNewVote else if newVotePossible then .newVote 7 else .finalCountWithout

theorem calamity_four_days_before_irrelevant :
    voteCannotTakePlace true 0 (some (-4)) = false ∧ voteCannotTakePlace true 0 (some (-3)) = true := by decide

/-! ## Art. 95 — ballots -/

/-- Source: Lei 14/1979 [decreto] art. 95 n.º 7 (vigor 2018-08-18). Ballots sent: registered voters plus 20 %,
rounded up to whole ballots. -/
def ballotsSent (registered : Nat) : Nat := (6 * registered + 4) / 5

/-- Source: Lei 14/1979 [decreto] art. 95 n.º 7 (vigor 2018-08-18). At least two braille matrices per station. -/
def brailleOk (matrices : Nat) : Prop := matrices ≥ 2

/-- Source: Lei 14/1979 [decreto] art. 95 n.º 8 (vigor 2018-08-18). Unused and spoiled ballots and matrices are
returned on the day after the election. -/
def art95ReturnDay : Day := 1

theorem ballots_cover_registered (n : Nat) : n ≤ ballotsSent n ∧ 5 * ballotsSent n ≥ 6 * n := by
  unfold ballotsSent; omega

/-! ## Art. 99 — board deliberations -/

open Law.Majorias.Votes in
/-- Source: Lei 14/1979 [decreto] art. 99 n.º 4 (vigor 1900-01-01). Reading A: absolute majority of members present,
the president's casting vote adding one vote on a tie between for and against. -/
def art99PassesDouble (p f a : Nat) (presidentFor : Bool) : Prop :=
  absPresent p f ∨ (f = a ∧ presidentFor = true ∧ 2 * (f + 1) > p)

open Law.Majorias.Votes in
/-- Source: Lei 14/1979 [decreto] art. 99 n.º 4 (vigor 1900-01-01). Reading B: absolute majority of members present,
any tie between for and against decided by the president's vote. -/
def art99PassesTie (p f a : Nat) (presidentFor : Bool) : Prop :=
  absPresent p f ∨ (f = a ∧ presidentFor = true)

/-- Source: Lei 14/1979 [decreto] art. 99 n.º 3 (vigor 1900-01-01). Complaints must be deliberated, at the end if
the board judges it does not disturb the vote (judgment input). -/
def deliberateAtEnd (doesNotDisturb : Bool) : Bool := doesNotDisturb

/-- The readings differ exactly on ties with two or more abstentions (for = against, `p ≥ 2f + 2`). -/
theorem art99_readings_differ (p f : Nat) :
    (art99PassesTie p f f true ∧ ¬ art99PassesDouble p f f true) ↔ p ≥ 2 * f + 2 := by
  simp [art99PassesTie, art99PassesDouble, Law.Majorias.Votes.absPresent]; omega

/-! ## Art. 106 to 108 — counting -/

/-- Source: Lei 14/1979 [decreto] art. 106 (vigor 1900-01-01). Minutes and documents delivered or posted within
24 hours after the vote. -/
def art106OnTime (hoursAfterVote : Nat) : Prop := hoursAfterVote ≤ 24

/-- Source: Lei 14/1979 [decreto] art. 106-B (vigor 2018-08-18). CNE notice of the foreign counting assemblies at
the latest 15 days before the election. -/
def art106BOnTime (d : Day) : Prop := d ≤ -15

/-- Source: Lei 14/1979 [decreto] art. 106-E n.ºs 1 a 6 (vigor 2018-08-18). Latest day of each step of the
designation of the foreign counting boards: delegates meet (day -12), proposals next day, CNE choice in 24 h,
notice in 24 h, complaints in 2 days, decision in 24 h; alvarás at the latest 5 days before (n.º 6). -/
def designationSteps : List Day :=
  let meet : Day := -12
  let propose := meet + 1
  let cneChoice := propose + 1
  let notice := cneChoice + 1
  let complaints := notice + 2
  let decision := complaints + 1
  [meet, propose, cneChoice, notice, complaints, decision]

/-- Source: Lei 14/1979 [decreto] art. 106-E n.º 6 (vigor 2018-08-18). Deadline for the appointment alvarás. -/
def alvaraDeadline : Day := -5

/-- The longest path of art. 106-E n.ºs 1 to 5 ends on day -6, one day before the alvarás deadline. -/
theorem designation_fits : designationSteps.getLast? = some (-6) ∧ (-6 : Day) < alvaraDeadline := by decide

/-- Source: Lei 14/1979 [decreto] art. 106-I n.º 1 (vigor 2018-08-18). Foreign counting assemblies start at 9 h of
the 10th day after the election. -/
def foreignCountStart : Day × Nat := (10, 9 * 60)

/-- Source: Lei 14/1979 [decreto] art. 107 (vigor 2011-12-01). The general counting assembly of each circle starts
at 9 h of the 2nd day after the election. -/
def generalCountStart : Day × Nat := (2, 9 * 60)

/-- Source: Lei 14/1979 [decreto] art. 108 n.º 1 (vigor 2015-08-15). Members of the general counting assembly:
judge, 2 jurists, 2 mathematics teachers, 6 polling-station presidents, 1 court secretary (as secretary). -/
def generalAssemblyMembers : Nat := 1 + 2 + 2 + 6 + 1

/-- Source: Lei 14/1979 [decreto] art. 108 n.º 2 (vigor 2015-08-15). Constituted by the antevéspera (day -2);
designations of alíneas c) and d) communicated to the president at the latest three days before. -/
def art108OnTime (constitutedDay designationsDay : Day) : Prop :=
  constitutedDay ≤ -2 ∧ designationsDay ≤ -3

/-- Source: Lei 14/1979 [decreto] art. 108 n.º 4 (vigor 2015-08-15). Members are excused from work with full pay
while the assembly sits, if they prove it by a document signed by the president. -/
def excusedWithPay (sitting documentSigned : Bool) : Bool := sitting && documentSigned

end Law.Acts.Lei_14_1979.P026
