import Law.Common
import Law.Majorias.Votes

/-!
# LO 1/2006 (election of the Assembleia Legislativa da Madeira), batch 026: campaign, voting, counting

## Articles formalized
Art. 57, 62, 65, 67, 68, 69, 73, 77, 78, 83, 84-A, 86, 96, 97, 99, 100, 102, 105, 112, 113, 114, 115, 118, 120
(all articles of the batch; nothing triaged).

## Modelling choices and readings
* Days are `Int` offsets from the election day (`0`); "até N dias antes" is met iff the act happens on day `≤ -N`;
  "o N.º dia posterior" is day `+N`. Deadlines counted from the opening of the campaign are counted from its
  opening day `campaignOpen = -14` (art. 57). Hours are counted from 0 h of the election day.
* Art. 57: the campaign runs from day `-14` to the end of day `-2` (antevéspera), both included: 13 days.
* Art. 62 g): the general limit of DL 406/74 art. 11 (0 h 30, read from the DB and defined locally) becomes 2 h
  during the campaign; outside the campaign (meetings "para fins eleitorais" before it) the general limit stays.
  Art. 62 h): 48 hours to the Tribunal Constitucional instead of DL 406/74 art. 14 n.º 1 (15 days, ordinary courts).
* Art. 65 n.º 2: weekday 0 = Monday … 6 = Sunday (`Law.Date.weekday`); the election weekday is an input.
* Art. 67: the rule binds only news publications with a periodicity under 15 days (n.º 1) and the state press
  (n.º 3); other publications are outside the article.
* Art. 73 n.º 4: the price cap is the net receipt of a normal show sold to a quarter of the capacity, given as the
  net receipt of a full house (`4 * price ≤ fullHouseNet`).
* Art. 96: "depois das 19 horas" is read strictly (admission is still open at 19:00, n.º 1).
* Art. 102 n.º 7: "número igual ao dos eleitores inscritos ... mais 10 %" does not say how to round; the floor and
  ceiling readings are both given and differ exactly when the number of registered voters is not a multiple of 10
  (`ballots_readings_differ_iff`). The ceiling reading is used for `ballotsSent`.
* Art. 105 n.º 4 and art. 114 n.º 1 a): "maioria absoluta dos membros presentes" is `Votes.absPresent`; two
  readings of the casting vote are compared (`art105_readings_differ`), as for Lei 14/1979.
* Distances "até à distância de 500 m" are inclusive.

## Findings
* `regional_radio_tables_no_body`: depends on the reading. Art. 73 n.º 2 compensates every emission
  of art. 65 n.º 2, including those of the private regional radio stations of alínea c), «mediante o
  pagamento de quantia constante de tabelas a homologar pelo Ministro da Administração Interna».
  n.º 3 says who fixes the tables only «para a televisão e para as rádios de âmbito nacional», and
  the act calls those stations «de âmbito regional» (art. 65 n.º 2 c)). For comparison, Lei 14/1979
  art. 69 n.º 4, read in the DB, has a separate arbitral commission for regional radios. Whether
  RDP-M counts as national (as part of RDP) does not matter here.
  - The regional private radios have no body that fixes their tables, so their compensation has no
    procedure.
  - Their tables are those that the Minister homologates, as n.º 2 orders for all the stations;
    n.º 3 only adds a commission for the television and the national radios. No defect. No theorem
    encodes this reading.

## Notes (not findings)
* Art. 86 n.º 3 sends the notification "para cumprimento dos fins previstos no n.º 4 do artigo 84.º", which is
  revoked; the delegates rule is now art. 84 n.º 6, and art. 86 n.º 4 itself sets the deadline for the nomination of
  delegates, so no rule is lost (`art86_ref_to_revoked_paragraph`).
* Art. 86: a voter hospitalised or imprisoned after the 20th day before the election cannot request the early vote
  (n.º 1); this is a design choice, not modelled further.
* Art. 112 allows documents to be sent "pelo seguro do correio" within 24 h, so they may arrive after the general
  count starts (art. 113); art. 115 n.º 2 covers missing elements.

## Left out
Purely organisational content: who sends copies to whom (art. 62 c), d)), the form content of art. 84-A n.º 3,
the envelope procedure of art. 84-A n.ºs 8 to 14 beyond the deadlines, ballot layout (art. 102 n.ºs 1 to 5), joint
liability of art. 78 n.º 2, destruction of documents (art. 120 n.º 4).
-/

namespace Law.Acts.LO_1_2006.P026

/-- Day offset relative to the election day (negative = before). -/
abbrev Day := Int

/-! ## Art. 57 — campaign period -/

/-- Source: LO 1/2006 [decreto] art. 57 (vigor 1900-01-01). Campaign opens on the 14th day before the election. -/
def campaignOpen : Day := -14

/-- Source: LO 1/2006 [decreto] art. 57 (vigor 1900-01-01). Campaign ends at 24 h of the antevéspera (day -2). -/
def campaignClose : Day := -2

/-- Source: LO 1/2006 [decreto] art. 57 (vigor 1900-01-01). Day `d` lies within the campaign period. -/
def inCampaign (d : Day) : Prop := campaignOpen ≤ d ∧ d ≤ campaignClose

instance (d : Day) : Decidable (inCampaign d) := by unfold inCampaign; infer_instance

theorem campaign_length : campaignClose - campaignOpen + 1 = 13 := by decide

/-- The eve (reflection day) and the election day are outside the campaign. -/
theorem eve_and_election_day_outside : ¬ inCampaign (-1) ∧ ¬ inCampaign 0 := by decide

/-- "Até N dias antes da abertura da campanha": latest day allowed. -/
def beforeOpening (n : Nat) : Day := campaignOpen - n

/-- "Até N dias depois da abertura da campanha": latest day allowed. -/
def afterOpening (n : Nat) : Day := campaignOpen + n

/-! ## Art. 62 — freedom of assembly -/

/-- Source: DL 406/1974 [corpo] art. 11 (vigor 1900-01-01). General closing limit of outdoor meetings: 0 h 30
(minutes after midnight of the meeting day, `24*60 + 30`), unless held indoors or with the residents' consent. -/
def dl406GeneralLimit : Nat := 24 * 60 + 30

/-- Source: DL 406/1974 [corpo] art. 14 n.º 1 (vigor 1900-01-01). General appeal: ordinary courts, 15 days. -/
def dl406AppealDays : Nat := 15

/-- Source: LO 1/2006 [decreto] art. 62 g) (vigor 2025-01-28). Latest end time of a meeting subject to the limit of
DL 406/74 art. 11: extended to 2 h of the following night during the campaign. -/
def meetingEndLimit (duringCampaign : Bool) : Nat :=
  if duringCampaign then 24 * 60 + 120 else dl406GeneralLimit

theorem campaign_extension_90min : meetingEndLimit true = meetingEndLimit false + 90 := by decide

/-- Source: LO 1/2006 [decreto] art. 62 h) (vigor 2025-01-28). The appeal of DL 406/74 art. 14 n.º 1 goes to the
Tribunal Constitucional within 48 hours. -/
def art62AppealOnTime (hoursElapsed : Nat) : Prop := hoursElapsed ≤ 48

/-- The electoral appeal window is 7.5 times shorter than the general one (48 h vs 15 days). -/
theorem appeal_shortened : 48 * 15 = dl406AppealDays * 24 * 2 := by decide

/-- Source: LO 1/2006 [decreto] art. 62 a), b), e), f) (vigor 2025-01-28). Specialities for a party's meeting:
the notice comes from the party's competent organ (a); processions and sound propaganda at any day and hour within
the limits of public order, traffic, work and rest (b, judgment inputs); public places shared equally among the
competitors (e); police presence only if the organising organ requests it, which otherwise answers for order (f). -/
structure Art62Meeting where
  noticeByPartyOrgan : Bool
  withinPublicOrderLimits : Bool
  policeRequestedByOrganiser : Bool

def art62Lawful (m : Art62Meeting) : Bool := m.noticeByPartyOrgan && m.withinPublicOrderLimits

def organiserAnswersForOrder (m : Art62Meeting) : Bool := !m.policeRequestedByOrganiser

/-- Source: LO 1/2006 [decreto] art. 62 e) (vigor 2025-01-28). Equal share of a public place's time. -/
def publicPlaceShare (totalTime competitors : Nat) : Nat := totalTime / competitors

/-! ## Art. 65 — broadcasting time -/

inductive Station
  | rtpM                  -- a) Centro Regional da Madeira da RTP
  | rdpM                  -- b) Centro Regional da Madeira da RDP
  | privateRegionalRadio  -- c) private regional radio, OM and FM
  deriving DecidableEq, Repr

/-- A block: (start hour, end hour, minutes). -/
abbrev Block := Nat × Nat × Nat

/-- Source: LO 1/2006 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Daily reserved blocks by station and weekday
(0 = Monday … 6 = Sunday): RTP-M 15 min Mon–Fri, 30 min Sat–Sun, 19–22 h; RDP-M 3 × 20 min (7–12, 12–19, 19–24);
private regional radio 20 min (7–12) + 40 min (19–24). -/
def blocks : Station → Nat → List Block
  | .rtpM, w => if w ≤ 4 then [(19, 22, 15)] else [(19, 22, 30)]
  | .rdpM, _ => [(7, 12, 20), (12, 19, 20), (19, 24, 20)]
  | .privateRegionalRadio, _ => [(7, 12, 20), (19, 24, 40)]

/-- Source: LO 1/2006 [decreto] art. 65 n.º 2 (vigor 1900-01-01). Total daily minutes reserved. -/
def dailyMinutes (s : Station) (w : Nat) : Nat := ((blocks s w).map (fun b => b.2.2)).foldl (· + ·) 0

/-- The radio blocks add up to the stated "sessenta minutos diários". -/
theorem radio_totals (w : Nat) : dailyMinutes .rdpM w = 60 ∧ dailyMinutes .privateRegionalRadio w = 60 := by
  simp [dailyMinutes, blocks]

/-- Every block fits in its stated time window. -/
theorem blocks_fit (s : Station) (w : Nat) (h : w < 7) :
    ∀ b ∈ blocks s w, b.2.2 ≤ (b.2.1 - b.1) * 60 := by
  cases s <;> revert w <;> decide

/-- Source: LO 1/2006 [decreto] art. 65 n.º 2 a) (vigor 1900-01-01). RTP-M minutes over the whole campaign
(days -14 … -2) when the election falls on weekday `ew`. -/
def tvCampaignMinutes (ew : Nat) : Nat :=
  ((List.range 13).map (fun k => dailyMinutes .rtpM ((ew + 7 * 2 - (k + 2)) % 7))).foldl (· + ·) 0

/-- 240 or 255 RTP-M minutes depending on the election weekday; 240 for a Sunday election. -/
theorem tv_total_range : ∀ ew < 7, tvCampaignMinutes ew = 240 ∨ tvCampaignMinutes ew = 255 := by decide

theorem tv_total_sunday : tvCampaignMinutes 6 = 240 := by decide

/-- Radio: 13 × 60 = 780 minutes per station over the campaign, whatever the weekday. -/
theorem radio_campaign_total (w : Nat) : 13 * dailyMinutes .rdpM w = 780 := by
  simp [dailyMinutes, blocks]

/-- Source: LO 1/2006 [decreto] art. 65 n.º 3 (vigor 1900-01-01). Stations indicate the planned schedule to the CNE
delegate at the latest 10 days before the campaign opens. -/
def art65ScheduleOnTime (d : Day) : Prop := d ≤ beforeOpening 10

/-- Source: LO 1/2006 [decreto] art. 65 n.º 4 (vigor 1900-01-01). Records kept for one year: they may be discarded
only from the anniversary of the emission. -/
def art65MayDiscard (emission today : Law.Date) : Prop :=
  (⟨emission.y + 1, emission.m, emission.d⟩ : Law.Date) ≤ today

/-! ## Art. 67 — journalistic publications -/

/-- Source: LO 1/2006 [decreto] art. 67 n.ºs 1 a 4 (vigor 1900-01-01). Whether a publication may insert electoral
propaganda: state press always (n.º 3); news publications with periodicity under 15 days only if they communicated
to the CNE delegate within three days after the campaign opens (n.ºs 1, 4); others are outside the article.
`commDay = none` means no communication. -/
def mayInsertPropaganda (statePress : Bool) (periodicityDays : Nat) (commDay : Option Day) : Bool :=
  if statePress then true
  else if periodicityDays < 15 then
    match commDay with
    | some d => decide (d ≤ afterOpening 3)
    | none => false
  else true

/-- Source: LO 1/2006 [decreto] art. 67 n.º 3 (vigor 1900-01-01). State press must always carry campaign matter. -/
def mustCarryCampaign (statePress : Bool) : Bool := statePress

theorem art67_comm_deadline : afterOpening 3 = -11 := by decide

/-- A daily that communicates on day -10 is limited to CNE material for the rest of the campaign. -/
theorem late_daily_barred : mayInsertPropaganda false 1 (some (-10)) = false ∧
    mayInsertPropaganda false 1 (some (-11)) = true := by decide

/-! ## Art. 68 — theatres and venues -/

/-- Source: LO 1/2006 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Owners declare usable venues to the
Representante da República at the latest 10 days before the campaign opens. -/
def art68DeclarationOnTime (d : Day) : Prop := d ≤ beforeOpening 10

/-- Source: LO 1/2006 [decreto] art. 68 n.º 1 (vigor 1900-01-01). Requisition allowed when there is no declaration
or a proven shortage (judgment input). -/
def mayRequisition (declared provenShortage : Bool) : Bool := !declared || provenShortage

/-- Source: LO 1/2006 [decreto] art. 68 n.º 2 (vigor 1900-01-01). Time shared equally among the parties and
coalitions that want it and have presented a candidacy. -/
def venueEntitled (wants presentedCandidacy : Bool) : Bool := wants && presentedCandidacy

/-- Source: LO 1/2006 [decreto] art. 68 n.º 3 (vigor 1900-01-01). Allocation of days and hours at the latest three
days before the campaign opens. -/
def art68AllocationOnTime (d : Day) : Prop := d ≤ beforeOpening 3

/-! ## Art. 69 — posters -/

/-- Source: LO 1/2006 [decreto] art. 69 n.º 1 (vigor 1900-01-01). Parish councils set up poster spaces at the
latest three days before the campaign starts. -/
def art69SpacesOnTime (d : Day) : Prop := d ≤ beforeOpening 3

/-- Source: LO 1/2006 [decreto] art. 69 n.º 2 (vigor 1900-01-01). As many spaces as lists in the circle. -/
def spacesRequired (lists : Nat) : Nat := lists

inductive Place
  | nationalMonument | religiousBuilding | sovereignOrRegionalOrLocalSeat | trafficSign
  | insidePublicBuilding | insideBuildingOpenToPublic | other
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 69 n.ºs 3 e 4 (vigor 1900-01-01). Posting needs no authorization or notice
(n.º 3) except at the places of n.º 4 (shops included in "franqueados ao público"). -/
def postingAllowed : Place → Bool
  | .other => true
  | _ => false

/-! ## Art. 73 — cost of use -/

/-- Source: LO 1/2006 [decreto] art. 73 n.º 1 (vigor 2025-01-28). Use of broadcasts, press and public buildings
under the preceding articles is free to the candidacies. -/
def chargeToCandidacy (_s : Station) : Cents := 0

/-- Source: LO 1/2006 [decreto] art. 73 n.º 2 (vigor 2025-01-28). The State compensates the emissions of art. 65
n.º 2 — all three alíneas — through homologated tables. -/
def compensatedByTables : Station → Bool
  | _ => true

/-- Source: LO 1/2006 [decreto] art. 73 n.º 2 (vigor 2025-01-28). Tables homologated by the 6th day before the
campaign opens. -/
def art73TablesOnTime (d : Day) : Prop := d ≤ beforeOpening 6

/-- Source: LO 1/2006 [decreto] art. 73 n.º 3 (vigor 2025-01-28). An arbitral commission (SGMAI + IGF + one per
station) fixes the tables only "para a televisão e para as rádios de âmbito nacional". RDP-M is taken as national
radio (part of RDP); the private stations of art. 65 n.º 2 c) are "de âmbito regional". -/
def tableBodyExists : Station → Bool
  | .rtpM => true
  | .rdpM => true
  | .privateRegionalRadio => false

/-- Source: LO 1/2006 [decreto] art. 73 n.º 3 (vigor 2025-01-28). Commission size. -/
def arbitralMembers (stations : Nat) : Nat := 2 + stations

/-- Finding that depends on the reading: if n.º 3 is the rule on who fixes the tables, a compensated
station has no body to fix its own. If the tables homologated by the Minister (n.º 2) are enough for
the regional radios, there is no defect. -/
theorem regional_radio_tables_no_body :
    compensatedByTables .privateRegionalRadio = true ∧ tableBodyExists .privateRegionalRadio = false := by
  decide

/-- Source: LO 1/2006 [decreto] art. 73 n.ºs 4 e 5 (vigor 2025-01-28). Venue price: at most the net receipt of a
normal show with a quarter of the capacity (`fullHouseNet / 4`), uniform for all candidacies. -/
def venuePriceOk (fullHouseNet : Cents) (prices : List Cents) : Prop :=
  (∀ p ∈ prices, 4 * p ≤ fullHouseNet) ∧ (∀ p ∈ prices, ∀ q ∈ prices, p = q)

/-- Pre-campaign calendar: schedules and venue declarations day -24, tables day -20, venue allocation and poster
spaces day -17, all before the campaign opens; press communication closes on day -11. -/
theorem precampaign_calendar :
    beforeOpening 10 = -24 ∧ beforeOpening 6 = -20 ∧ beforeOpening 3 = -17 ∧
    beforeOpening 10 < beforeOpening 6 ∧ beforeOpening 6 < beforeOpening 3 ∧
    beforeOpening 3 < campaignOpen ∧ campaignOpen < afterOpening 3 := by decide

/-! ## Art. 77 and 78 — telephone, leases -/

/-- Source: LO 1/2006 [decreto] art. 77 n.ºs 1 e 2 (vigor 1900-01-01). One telephone per party; request lawful from
the presentation of the candidacies; installation within 8 days of the request. -/
def art77Ok (candidacyDay requestDay installDay : Day) : Prop :=
  candidacyDay ≤ requestDay ∧ installDay - requestDay ≤ 8

/-- A phone requested by day -22 is guaranteed before the campaign opens; one requested on day -21 may not be. -/
theorem phone_before_campaign (r i : Day) (h : i - r ≤ 8) (hr : r ≤ -22) : i ≤ campaignOpen := by
  unfold campaignOpen; unfold Day at *; omega

/-- Source: LO 1/2006 [decreto] art. 78 n.º 1 (vigor 1900-01-01). Tenants may assign leased urban premises to the
campaign from the publication of the decree setting the election until 20 days after it, including by sublease at
no more than the rent. -/
def art78Allowed (decreePub election t : Law.Date) (subleaseValue rent : Cents) : Prop :=
  decreePub.toDays ≤ t.toDays ∧ t.toDays ≤ election.toDays + 20 ∧ subleaseValue ≤ rent

/-! ## Art. 83, 99, 100 — secrecy, propaganda, presence -/

/-- Source: LO 1/2006 [decreto] art. 83 n.º 2 (vigor 1900-01-01). Zone: inside the polling station or up to 500 m
(also art. 99 n.º 1 for propaganda and art. 100 n.º 3 c) for reporting). -/
def within500 (inside : Bool) (distanceM : Nat) : Prop := inside = true ∨ distanceM ≤ 500

instance (i : Bool) (d : Nat) : Decidable (within500 i d) := by unfold within500; infer_instance

/-- Source: LO 1/2006 [decreto] art. 83 n.ºs 1 e 2 (vigor 1900-01-01). Inside the zone no one may reveal how he
votes; an authority may ask only to collect non-identifiable statistics; no one can be compelled anywhere. -/
def revealForbidden (inside : Bool) (distanceM : Nat) : Prop := within500 inside distanceM

def authorityMayAsk (inside : Bool) (distanceM : Nat) (nonIdentifiableStatistics : Bool) : Prop :=
  ¬ within500 inside distanceM ∨ nonIdentifiableStatistics = true

/-- Source: LO 1/2006 [decreto] art. 99 n.ºs 1 e 2 (vigor 1900-01-01). Propaganda (symbols, badges, stickers of
any list included) forbidden inside and up to 500 m from the polling station. -/
def propagandaForbidden (inside : Bool) (distanceM : Nat) : Prop := within500 inside distanceM

/-- Source: LO 1/2006 [decreto] art. 100 n.ºs 1 a 3 (vigor 1900-01-01). Who may stay: voters of the station,
candidates, mandatários, list delegates, and media agents who identified themselves, keep away from the booths,
gather nothing that breaches secrecy inside or within 500 m, and do not disturb. -/
def mayStay (canVoteHere candidate mandatario delegate : Bool)
    (media identified awayFromBooths noSecrecyBreach noDisturbance : Bool) : Bool :=
  canVoteHere || candidate || mandatario || delegate ||
    (media && identified && awayFromBooths && noSecrecyBreach && noDisturbance)

/-- Source: LO 1/2006 [decreto] art. 100 n.º 4 (vigor 1900-01-01). Images and reports broadcast only after closing. -/
def mayBroadcast (stationsClosed : Bool) : Bool := stationsClosed

/-! ## Art. 84-A — early voting in mobility -/

/-- Source: LO 1/2006 [decreto] art. 84-A n.º 2 (vigor 1900-01-01). Intention expressed between the 14th and the
10th day before the election. -/
def intentionOnTime (d : Day) : Prop := -14 ≤ d ∧ d ≤ -10

/-- Source: LO 1/2006 [decreto] art. 84-A n.º 4 (vigor 1900-01-01). Data mismatch: voter contacted within 24 h. -/
def mismatchContactOnTime (hours : Nat) : Prop := hours ≤ 24

/-- Source: LO 1/2006 [decreto] art. 84-A n.º 7 (vigor 1900-01-01). Mobility vote on the 7th day before. -/
def mobilityVoteDay : Day := -7

/-- Source: LO 1/2006 [decreto] art. 84-A n.º 15 (vigor 1900-01-01). Collection on the day after the vote. -/
def collectionDay : Day := mobilityVoteDay + 1

/-- Source: LO 1/2006 [decreto] art. 44 (vigor 1900-01-01). Polling stations meet at 8 h on election day. -/
def pollOpenMin : Nat := 8 * 60

/-- Source: LO 1/2006 [decreto] art. 84-A n.º 16 (vigor 1900-01-01). Parish councils forward the votes to the
polling-station president by the day and hour of art. 44 (election day, 8 h). `(day, minute)`. -/
def forwardOnTime (day : Day) (minute : Nat) : Prop := day < 0 ∨ (day = 0 ∧ minute ≤ pollOpenMin)

theorem mobility_inside_campaign :
    (∀ d, intentionOnTime d → inCampaign d) ∧ inCampaign mobilityVoteDay ∧ inCampaign collectionDay := by
  refine ⟨fun d h => ?_, by decide, by decide⟩
  exact ⟨h.1, Int.le_trans h.2 (by decide)⟩

/-! ## Art. 86 — hospitalised and imprisoned voters -/

/-- Source: LO 1/2006 [decreto] art. 86 n.ºs 1 a 5 (vigor 2025-01-28). Latest day of each step: request (day -20),
SGMAI sends material to the mayor (-17), mayor notifies the lists (-16), delegates nominated (-14); the vote takes
place between the 13th and the 10th day before. -/
structure Art86Dates where
  request : Day
  sent : Day
  notified : Day
  delegates : Day
  vote : Day

def art86OnTime (t : Art86Dates) : Prop :=
  t.request ≤ -20 ∧ t.sent ≤ -17 ∧ t.notified ≤ -16 ∧ t.delegates ≤ -14 ∧ -13 ≤ t.vote ∧ t.vote ≤ -10

/-- Source: LO 1/2006 [decreto] art. 86 n.º 6 (vigor 2025-01-28). The mayor may exceptionally send an accredited
councillor (judgment input). -/
def mayDelegateToCouncillor (exceptional accredited : Bool) : Bool := exceptional && accredited

/-- The deadlines are in order, leave a day between delegates and vote, and the vote falls inside the campaign. -/
theorem art86_chain_ordered (t : Art86Dates) (h : art86OnTime t) :
    t.delegates < t.vote ∧ inCampaign t.vote := by
  unfold art86OnTime at h; unfold inCampaign campaignOpen campaignClose; unfold Day at *; omega

/-- Source: LO 1/2006 [decreto] art. 84 (vigor 2025-01-28). Status of the paragraphs of art. 84: n.ºs 4 and 5
revoked; n.º 6 is the delegates rule. (`true` = in force.) -/
def art84ParaInForce : Nat → Bool
  | 1 => true | 2 => true | 3 => true | 4 => false | 5 => false | 6 => true | _ => false

/-- Note: art. 86 n.º 3 cites "n.º 4 do artigo 84.º", a revoked paragraph; the delegates rule is n.º 6. -/
theorem art86_ref_to_revoked_paragraph : art84ParaInForce 4 = false ∧ art84ParaInForce 6 = true := by decide

/-! ## Art. 96 — closing of the vote -/

/-- Source: LO 1/2006 [decreto] art. 96 n.º 1 (vigor 1900-01-01). Admission until 19:00; afterwards only voters
present may vote. -/
def mayVote (arrivalMin : Nat) (presentAt19 : Bool) : Bool := arrivalMin ≤ 19 * 60 || presentAt19

/-- Source: LO 1/2006 [decreto] art. 96 n.º 2 (vigor 1900-01-01). Closed when all registered voted, or after 19:00
when all present voted. -/
def mayClose (nowMin : Nat) (allRegisteredVoted allPresentVoted : Bool) : Bool :=
  allRegisteredVoted || (decide (nowMin > 19 * 60) && allPresentVoted)

theorem no_early_close_unless_all (t : Nat) (h : t ≤ 19 * 60) (p : Bool) : mayClose t false p = false := by
  simp [mayClose, Nat.not_lt.mpr h]

/-- Admission window (art. 44 to art. 96 n.º 1): 11 hours. -/
theorem admission_window : 19 * 60 - pollOpenMin = 11 * 60 := by decide

/-! ## Art. 97 — vote not held -/

/-- Source: LO 1/2006 [decreto] art. 97 n.º 1 (vigor 1900-01-01). The vote cannot take place if the board cannot be
constituted, a riot interrupts operations for more than three hours, or a calamity or grave disturbance hits the
parish on the election day or in the three preceding days (`calamityDay` = offset, if any). -/
def voteCannotTakePlace (boardConstituted : Bool) (interruptionMin : Nat) (calamityDay : Option Day) : Bool :=
  !boardConstituted || decide (interruptionMin > 180) ||
    (match calamityDay with
     | some d => decide (-3 ≤ d ∧ d ≤ 0)
     | none => false)

inductive Art97Outcome
  | noNewVote                 -- a)
  | newVote (day : Day)       -- b)
  | finalCountWithout         -- c)
  deriving DecidableEq, Repr

/-- Source: LO 1/2006 [decreto] art. 97 n.º 2 (vigor 1900-01-01). In order: no new vote if the result is
indifferent to the seats; otherwise a new vote on the same weekday of the next week (+7); if that proves
impossible, final count without the missing vote. -/
def art97Outcome (indifferent newVotePossible : Bool) : Art97Outcome :=
  if indifferent then .noNewVote else if newVotePossible then .newVote 7 else .finalCountWithout

theorem calamity_window :
    voteCannotTakePlace true 0 (some (-4)) = false ∧ voteCannotTakePlace true 0 (some (-3)) = true ∧
    voteCannotTakePlace true 180 none = false ∧ voteCannotTakePlace true 181 none = true := by decide

/-! ## Art. 102 — ballots and braille matrices -/

/-- Source: LO 1/2006 [decreto] art. 102 n.º 7 (vigor 2025-01-28). Ballots sent: registered voters plus 10 %, read
as rounded up to whole ballots. -/
def ballotsSent (registered : Nat) : Nat := (11 * registered + 9) / 10

/-- Floor reading of the same text. -/
def ballotsSentFloor (registered : Nat) : Nat := (11 * registered) / 10

theorem ballots_readings_differ_iff (n : Nat) : ballotsSent n ≠ ballotsSentFloor n ↔ n % 10 ≠ 0 := by
  unfold ballotsSent ballotsSentFloor; omega

/-- Source: LO 1/2006 [decreto] art. 102 n.º 7 (vigor 2025-01-28). At least two braille matrices per station. -/
def brailleOk (matrices : Nat) : Prop := matrices ≥ 2

/-- Source: LO 1/2006 [decreto] art. 102 n.º 8 (vigor 2025-01-28). Unused and spoiled ballots and the matrices are
returned on the day after the election. -/
def art102ReturnDay : Day := 1

/-- Source: LO 1/2006 [decreto] art. 56 n.º 2 (vigor 2025-01-28). The mayor delivers ballots and braille matrices
to each station president at the latest three days before the election (art. 102 n.º 6 refers to it). -/
def art56BallotsOnTime (d : Day) : Prop := d ≤ -3

theorem ballots_cover_registered (n : Nat) : n ≤ ballotsSent n ∧ 10 * ballotsSent n ≥ 11 * n := by
  unfold ballotsSent; omega

/-! ## Art. 105 and 114 — deliberations -/

open Law.Majorias.Votes in
/-- Source: LO 1/2006 [decreto] art. 105 n.º 4 (vigor 1900-01-01). Reading A: absolute majority of members present,
the president's tie-breaking vote adding one vote on a tie between for and against. -/
def art105PassesDouble (p f a : Nat) (presidentFor : Bool) : Prop :=
  absPresent p f ∨ (f = a ∧ presidentFor = true ∧ 2 * (f + 1) > p)

open Law.Majorias.Votes in
/-- Source: LO 1/2006 [decreto] art. 105 n.º 4 (vigor 1900-01-01). Reading B: absolute majority of members present,
any tie between for and against decided by the president's vote. -/
def art105PassesTie (p f a : Nat) (presidentFor : Bool) : Prop :=
  absPresent p f ∨ (f = a ∧ presidentFor = true)

/-- Source: LO 1/2006 [decreto] art. 105 n.ºs 1 a 3 (vigor 1900-01-01). Any registered voter or list delegate may
file; the board must receive, initial and attach it, and deliberate, at the end if it judges that this does not
disturb the vote (judgment input). -/
def deliberateAtEnd (doesNotDisturb : Bool) : Bool := doesNotDisturb

def mayFile (registeredHere listDelegate : Bool) : Bool := registeredHere || listDelegate

/-- The readings differ exactly on ties with two or more abstentions. -/
theorem art105_readings_differ (p f : Nat) :
    (art105PassesTie p f f true ∧ ¬ art105PassesDouble p f f true) ↔ p ≥ 2 * f + 2 := by
  simp [art105PassesTie, art105PassesDouble, Law.Majorias.Votes.absPresent]; omega

/-- Source: LO 1/2006 [decreto] art. 114 n.º 1 (vigor 1900-01-01). General counting assembly: judge (president,
casting vote), 2 jurists, 2 mathematics teachers, 9 polling-station presidents, and a court secretary without vote. -/
def generalAssemblyMembers : Nat := 1 + 2 + 2 + 9 + 1

def generalAssemblyVoters : Nat := generalAssemblyMembers - 1

/-- 14 voting members: a full-attendance 7–7 split is possible, hence the casting vote matters. -/
theorem general_assembly_even : generalAssemblyVoters = 14 ∧ generalAssemblyVoters % 2 = 0 := by decide

/-- Source: LO 1/2006 [decreto] art. 114 n.º 2 (vigor 1900-01-01). Constituted by the antevéspera (day -2);
designations of alíneas c) and d) communicated to the president at the latest three days before. -/
def art114OnTime (constitutedDay designationsDay : Day) : Prop :=
  constitutedDay ≤ -2 ∧ designationsDay ≤ -3

/-- Source: LO 1/2006 [decreto] art. 114 n.º 4 (vigor 1900-01-01). Members excused from work with full pay while
the assembly sits, on proof by a document signed by the president. -/
def excusedWithPay (sitting documentSigned : Bool) : Bool := sitting && documentSigned

/-- Source: LO 1/2006 [decreto] art. 114 n.º 3 (vigor 1900-01-01). Candidates and mandatários attend without vote
but may complain, protest and counter-protest. -/
def mayProtestAtCount (candidate mandatario : Bool) : Bool := candidate || mandatario

/-! ## Art. 112, 113, 115, 118, 120 — counting calendar -/

/-- Source: LO 1/2006 [decreto] art. 112 (vigor 1900-01-01). Minutes, registers and documents delivered or posted
within 24 hours after the vote (`closeH`, `actH` = hours from 0 h of the election day). -/
def art112OnTime (closeH actH : Nat) : Prop := actH ≤ closeH + 24

/-- Source: LO 1/2006 [decreto] art. 113 (vigor 1900-01-01). The general counting assembly starts at 9 h of the
2nd day after the election (hour 57 from 0 h of the election day). -/
def generalCountStartH : Nat := 2 * 24 + 9

/-- Documents delivered by hand within the art. 112 period always precede the start of the count, as long as the
vote closes before 9 h of the next day (hour 33). -/
theorem docs_before_count (closeH actH : Nat) (h : art112OnTime closeH actH) (hc : closeH < 33) :
    actH < generalCountStartH := by
  unfold art112OnTime at h; unfold generalCountStartH; omega

/-- Source: LO 1/2006 [decreto] art. 115 n.º 2 (vigor 1900-01-01). With elements missing, a new meeting within the
following 48 hours. -/
def art115NewMeetingOnTime (hoursAfter : Nat) : Prop := hoursAfter ≤ 48

/-- Source: LO 1/2006 [decreto] art. 118 n.ºs 1 e 2 (vigor 1900-01-01). Count concluded by the 10th day after the
election; after a postponed or annulled vote the assembly meets the day after that vote or after the recognition
of its impossibility (art. 97 n.º 3). -/
def art118ConcludedOnTime (d : Day) : Prop := d ≤ 10

def art118Reconvene (voteOrRecognitionDay : Day) : Day := voteOrRecognitionDay + 1

/-- A repeated vote (art. 97 n.º 2 b), day 7) brings the assembly back on day 8, within the 10-day limit; a
48-hour adjournment from the start (art. 115) ends by day 4. -/
theorem repeat_fits : art118Reconvene 7 = 8 ∧ art118ConcludedOnTime (art118Reconvene 7) ∧
    art115NewMeetingOnTime 48 ∧ generalCountStartH + 48 ≤ 4 * 24 + 9 := by
  unfold art118Reconvene art118ConcludedOnTime art115NewMeetingOnTime generalCountStartH; decide

/-- Source: LO 1/2006 [decreto] art. 120 n.ºs 1 a 3 (vigor 1900-01-01). Within two days after the count ends the
president delivers the documents and two copies of the minutes to the Representante da República, and sends the
third copy to the CNE. -/
def art120OnTime (concluded delivered : Day) : Prop := delivered ≤ concluded + 2

def minutesCopies : Nat := 2 + 1

/-- With the count concluded on time (art. 118 n.º 1) the documents reach the Representante by day 12. -/
theorem art120_by_day12 (c d : Day) (hc : art118ConcludedOnTime c) (hd : art120OnTime c d) : d ≤ 12 := by
  unfold art118ConcludedOnTime at hc; unfold art120OnTime at hd; unfold Day at *; omega

end Law.Acts.LO_1_2006.P026
