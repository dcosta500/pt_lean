import Law.Common
import Law.Majorias.Votes

/-!
# Lei 39/1980 (Estatuto Político-Administrativo da Região Autónoma dos Açores), batch 007

## Articles formalized
* 8 n.º 4: regional ownership of underwater cultural heritage (no known owner, or not recovered within five years).
* 23: desafectação of State public-domain assets (three years of non-affectation, then two years after the State's
  indication, automatic transfer).
* 26 and 68 n.º 1-2: four-year mandate, legislature of four one-year sessions starting on 1 September.
* 31 n.º 2-3: the five-deputy / parliamentary-group floor for f), j), l) and the one-tenth floor for m).
* 46: citizens' legislative initiative (1 500 signatures, excluded subject matters and contents) and citizens'
  referendum initiative (n.º 4).
* 47 n.º 3-5: two-thirds of effective deputies; two-thirds of present above the absolute majority of effective
  deputies; absolute majority of effective deputies (reusing `Law.Majorias.Votes`).
* 68 n.º 3-4: at least nine plenary periods between 1 September and 31 July; extraordinary plenary meetings.
* 69 n.º 2, 3, 5, 6: six-month and state-of-exception bars on dissolution, elections within 60 days, extended
  legislature after dissolution.
* 71 n.º 4: plenary quorum (majority of the legal number of members).
* 73 n.º 5: compulsory inquiry committees (one fifth of effective deputies, one per deputy per session).
* 83 n.º 2-5: programme delivered within 10 days of the posse, meeting by the 15th day, debate ≤ 3 days, rejection
  motion by a parliamentary group until the end of the debate.
* 85 n.º 2-3: censure motion not debated before 7 days, debate ≤ 2 days, no second motion by the same signatories in
  the same session.
* 93: remuneration (deputies: AR salary less 3,5 %; Vice-President: half of President + secretary; representation
  allowances 25 / 20 / 15 / 10 % of the AL President's salary).
* 94: subsistence allowances (option a) / b) with 50 % or 70 %, the 40 km rule within the island, deputies' days).
* 99 n.º 3: dispensation from professional activities for deputies not permanently assigned.
* 102 n.º 4, 6, 7: authorisation requirement, the n.º 6 bar, and the sanctions (suspension of at least 50 days).
* 103: 30-day deadline to end an impediment or incompatibility.
* 107 n.º 2-4: Representative of the Republic's deadlines (15 days, 8 days after confirmation by absolute majority
  of effective deputies, 20 days for Government decrees).
* 118 n.º 4-5: hearing deadlines (≥ 15 days Government, ≥ 20 days Assembly, shortened to ≥ 5 days except oral).
* 119 n.º 1, 3-5: qualified hearing (cases, ≥ 15 days, 30-day bilateral committee, then free decision).
* 133 n.º 2: at least one first-instance court section per island except Corvo.
* 138 n.º 1-2 and 139 n.º 3: revision initiative by deputies, absolute majority of effective deputies to open the
  revision and to withdraw the project until the general vote.

## Modelling choices and readings
* Day deadlines are Nat offsets from the trigger (day 0 = trigger day); "no prazo de N dias" = day ≤ N.
  Calendar facts ("1 de Setembro", years) use `Law.Date`; "N anos" is the same day and month N years later
  (`addYears`, whose `key` grows by exactly `N * 10000`).
* Judgment facts (compatibility, "assunto de interesse relevante", "natureza orçamental", urgency) are Bool inputs.
* 31 n.º 3 "um décimo dos deputados" and 68 n.º 4 b) "um terço dos deputados" do not say legal or effective
  number: the base is an input `base`.
* 93: money in cents and rates in milli-percent; products kept exact (`Law.scaled`, units of 10⁻⁵ cent), never
  rounded. The ministerial, Secretary-of-State and AR-deputy salaries are parameters (outside the text).
  For a deputy holding two roles of n.º 6-8 the text does not say which allowance applies; the model takes the
  highest applicable one (`allowanceRate`), a reading.
* 94 n.º 1 b): the 50 % / 70 % share is applied to the daily allowance of a); n.º 3 adds two days per week with
  parliamentary work to the days of presence.
* 102 n.º 7 b): "suspensão do mandato enquanto durar o impedimento, por período nunca inferior a 50 dias" is read as
  `max impedimentDays 50`. Whether a), b), c) are cumulative or alternative is not said; only b) is computed.
* 69 n.º 6: the new legislature ends on 1 September after four full sessions following the session in course at the
  election. `post_dissolution_legislature_exceeds_four_years` shows it always exceeds the four years of art. 26;
  read as a special rule for the dissolution case (n.º 6 says "inicialmente acrescida"), so a note, not a finding.
* 118 / 119: 119 n.º 3 sets "nunca pode ser inferior a 15 dias" for the qualified hearing, while 118 n.º 4 sets 20 days
  for the Assembleia Legislativa in the ordinary hearing. Read as replacing 118 n.º 4, a qualified hearing of the
  Assembly may be shorter (15) than an ordinary one (20); read cumulatively (118 still applies, 119 only blocks the
  n.º 5 urgency shortening), it is ≥ 20. `qualified_hearing_readings_differ` gives the exact cases. Kept as a note:
  the cumulative reading is coherent.
* 71 n.º 4 vs 47: the quorum counts the legal number of members, the majorities count effective deputies; with
  vacancies they are independent conditions (cf. `Law.Majorias.Votes.absEff_not_crpQuorum`), and the quorum is a
  precondition of any vote, so no conflict.
* 73 n.º 5 vs 31 n.º 2: `fifth_meets_five_floor` shows that one fifth of the effective deputies always meets the
  five-deputy floor once there are at least 21 effective deputies (the size of the Assembly is not in this batch).

## Findings
None.

## Left out
* 8 n.º 1-3, 71 n.º 1-3, 5, 73 n.º 1-4, 6-7, 83 n.º 1, 85 n.º 1, 102 n.º 1-3, 5, 107 n.º 1, 118 n.º 1-3, 6-7,
  119 n.º 2, 133 n.º 1, 139 n.º 1-2: competence, organisation or open-textured content with nothing to compute.
* 31 n.º 1 and 99 n.º 1-2: lists of powers / the option itself, modelled only through the thresholds that use them.
* 47 n.º 1-2: debate and voting stages (no decidable condition beyond their order).
-/

namespace Law.Acts.Lei_39_1980.P007

open Law Law.Majorias.Votes

/-- Same day and month `n` years later. -/
def addYears (t : Date) (n : Nat) : Date := ⟨t.y + n, t.m, t.d⟩

theorem key_addYears (t : Date) (n : Nat) : (addYears t n).key = t.key + n * 10000 := by
  simp only [addYears, Date.key]; rw [Nat.add_mul]; omega

/-! ## Art. 8 n.º 4 — underwater cultural heritage -/

/-- Facts about a submerged cultural asset. -/
structure SubmergedAsset where
  inRegionalWaters : Bool   -- internal waters or territorial sea belonging to the regional territory
  ownerKnown : Bool
  recoveredByOwner : Bool
  lostOn : Date             -- date the owner lost, abandoned or separated from it

/-- Source: Lei 39/1980 [corpo] art. 8 n.º 4 (vigor 2009-01-13). The asset belongs to the Region at date `now`:
in regional waters and either without known owner or not recovered within five years of the loss. -/
def regionOwns (a : SubmergedAsset) (now : Date) : Bool :=
  a.inRegionalWaters &&
    (!a.ownerKnown || (!a.recoveredByOwner && decide (addYears a.lostOn 5 ≤ now)))

/-- A known owner keeps the asset for at least five years after the loss. -/
theorem known_owner_safe_five_years (a : SubmergedAsset) (now : Date) (hk : a.ownerKnown = true)
    (h : now < addYears a.lostOn 5) : regionOwns a now = false := by
  have : ¬ (addYears a.lostOn 5 ≤ now) := Nat.not_le.mpr h
  simp [regionOwns, hk, this]

/-! ## Art. 23 — desafectação of State public-domain assets -/

/-- Source: Lei 39/1980 [corpo] art. 23 n.º 1 (vigor 2009-01-13). The Region may request desafectação once the
asset has been without effective and direct affectation to non-regionalised services for three years. -/
def mayRequestDesafectacao (ceasedOn now : Date) (stillUnaffected : Bool) : Bool :=
  stillUnaffected && decide (addYears ceasedOn 3 ≤ now)

/-- Source: Lei 39/1980 [corpo] art. 23 n.º 2 (vigor 2009-01-13). Automatic transfer to the Region two years after the
State's indication of purposes, if the assets were still not effectively affected. -/
def automaticTransfer (indicatedOn now : Date) (affectedSince : Bool) : Bool :=
  !affectedSince && decide (addYears indicatedOn 2 ≤ now)

/-- The State's indication answers a request, which needs three years of non-affectation; hence the automatic
transfer can occur no earlier than five years after the cessation of affectation. -/
theorem transfer_not_before_five_years (ceasedOn requestOn indicatedOn now : Date) (affected : Bool)
    (hreq : mayRequestDesafectacao ceasedOn requestOn true = true) (hind : requestOn ≤ indicatedOn)
    (ht : automaticTransfer indicatedOn now affected = true) : addYears ceasedOn 5 ≤ now := by
  simp only [mayRequestDesafectacao, automaticTransfer, Bool.true_and, Bool.and_eq_true,
    decide_eq_true_eq] at hreq ht
  have a1 : (addYears ceasedOn 3).key ≤ requestOn.key := hreq
  have a2 : requestOn.key ≤ indicatedOn.key := hind
  have a3 : (addYears indicatedOn 2).key ≤ now.key := ht.2
  have h1 := key_addYears ceasedOn 3
  have h2 := key_addYears indicatedOn 2
  have h3 := key_addYears ceasedOn 5
  show (addYears ceasedOn 5).key ≤ now.key
  omega

/-! ## Arts. 26, 68, 69 — mandate, legislature, sessions, dissolution -/

/-- Source: Lei 39/1980 [corpo] art. 26 (vigor 2009-01-13). Deputies' mandate: four years. -/
def mandateYears : Nat := 4

/-- Source: Lei 39/1980 [corpo] art. 68 n.º 1 (vigor 2009-01-13). A legislature has four legislative sessions. -/
def sessionsPerLegislature : Nat := 4

/-- Source: Lei 39/1980 [corpo] art. 68 n.º 2 (vigor 2009-01-13). A session lasts one year and starts on 1 September:
the start year of the session in course on date `t`. -/
def sessionStartYear (t : Date) : Nat := if t.m ≥ 9 then t.y else t.y - 1

/-- Art. 26 and art. 68 n.º 1-2 agree: four one-year sessions make the four-year mandate. -/
theorem sessions_match_mandate : sessionsPerLegislature * 1 = mandateYears := rfl

/-- A plenary period, inclusive dates. -/
structure Period where
  start : Date
  stop : Date

/-- Source: Lei 39/1980 [corpo] art. 68 n.º 3 (vigor 2009-01-13). In the session starting in year `s`, at least nine
plenary periods, all between 1 September of `s` and 31 July of `s + 1`. -/
def plenaryCalendarOk (s : Nat) (ps : List Period) : Bool :=
  decide (9 ≤ ps.length) &&
    ps.all (fun p => decide (Date.mk s 9 1 ≤ p.start) && decide (p.start ≤ p.stop) &&
      decide (p.stop ≤ Date.mk (s + 1) 7 31))

/-- Source: Lei 39/1980 [corpo] art. 68 n.º 4 (vigor 2009-01-13). Extraordinary plenary meeting outside the periods:
convened by the President, on the initiative of the Comissão Permanente, of one third of the deputies (`base` is the
count the third is taken of), or at the request of the Regional Government. -/
def extraordinaryMeetingOk (outsidePeriods convenedByPresident byPermanentCommittee byGovernment : Bool)
    (requesters base : Nat) : Bool :=
  outsidePeriods && convenedByPresident &&
    (byPermanentCommittee || decide (3 * requesters ≥ base) || byGovernment)

/-- Source: Lei 39/1980 [corpo] art. 69 n.º 2 (vigor 2009-01-13). Dissolution is barred in the six months after the
election and during a state of siege or emergency in the Region. Source: Lei 39/1980 [corpo] art. 69 n.º 3
(vigor 2009-01-13). Breach makes the decree legally non-existent (`false`). -/
def dissolutionExists (electedOn decreeOn : Date) (stateOfException : Bool) : Bool :=
  let sixMonths : Date :=
    if electedOn.m + 6 ≤ 12 then ⟨electedOn.y, electedOn.m + 6, electedOn.d⟩
    else ⟨electedOn.y + 1, electedOn.m + 6 - 12, electedOn.d⟩
  !stateOfException && decide (sixMonths ≤ decreeOn)

/-- Source: Lei 39/1980 [corpo] art. 69 n.º 5 (vigor 2009-01-13). After dissolution, elections within 60 days
(day offset from the dissolution), else the dissolution is legally non-existent. -/
def dissolutionElectionOk (electionDay : Nat) : Bool := decide (electionDay ≤ 60)

/-- Source: Lei 39/1980 [corpo] art. 69 n.º 6 (vigor 2009-01-13). End of the legislature elected after a dissolution:
the remainder of the session in course at the election plus four full sessions, i.e. 1 September of
(start year of that session + 5). -/
def postDissolutionEnd (election : Date) : Date :=
  ⟨if election.m ≥ 9 then election.y + 5 else election.y + 4, 9, 1⟩

/-- The legislature elected after a dissolution always lasts more than the four years of art. 26. -/
theorem post_dissolution_legislature_exceeds_four_years (e : Date) (hv : e.valid = true) :
    addYears e mandateYears < postDissolutionEnd e := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  have hdm : Date.daysInMonth e.y e.m ≤ 31 := by
    unfold Date.daysInMonth; split <;> (try split) <;> omega
  show (addYears e 4).key < (postDissolutionEnd e).key
  rw [key_addYears]
  simp only [postDissolutionEnd, Date.key]
  split <;> rw [Nat.add_mul] <;> omega

/-! ## Arts. 31, 47, 71, 73, 138, 139 — thresholds and majorities -/

/-- Source: Lei 39/1980 [corpo] art. 31 n.º 2 (vigor 2009-01-13). Censure motions (f), the two debates per session
(j) and requests for inquiry / ad hoc committees (l) need at least five deputies or a parliamentary group. -/
def fjlStanding (signers : Nat) (isParliamentaryGroup : Bool) : Bool :=
  decide (signers ≥ 5) || isParliamentaryGroup

/-- Source: Lei 39/1980 [corpo] art. 31 n.º 3 (vigor 2009-01-13). Requests to the Constitutional Court (m) need one
tenth of the deputies (`base`: legal or effective number, unspecified). -/
def mStanding (signers base : Nat) : Bool := decide (10 * signers ≥ base)

/-- Source: Lei 39/1980 [corpo] art. 47 n.º 3 (vigor 2009-01-13). Statute and electoral-law projects: two thirds of
the deputies in office. -/
def statuteApproved (E f : Nat) : Prop := twoThirdsEff E f

/-- Source: Lei 39/1980 [corpo] art. 47 n.º 4 (vigor 2009-01-13). Regimento, members of regional independent
administrative entities, sectoral ombudsmen: two thirds of the present, above the absolute majority of those in
office. -/
def qualifiedApproved (E p f : Nat) : Prop := qualified E p f

/-- Source: Lei 39/1980 [corpo] art. 47 n.º 5 (vigor 2009-01-13). Rejection of the programme, censure, rejection
of confidence, creation/extinction of municipalities, election of representatives: absolute majority of those in
office. -/
def absoluteApproved (E f : Nat) : Prop := absEff E f

/-- Source: Lei 39/1980 [corpo] art. 71 n.º 4 (vigor 2009-01-13). Plenary quorum: majority of the legal number of
members present. -/
def plenaryQuorum (legal present : Nat) : Prop := 2 * present > legal

/-- Source: Lei 39/1980 [corpo] art. 73 n.º 5 (vigor 2009-01-13). An inquiry committee is compulsory when requested
by one fifth of the deputies in office, each requester not having used this right already in the session. -/
def inquiryCompulsory (E requesters : Nat) (allRequestersUnused : Bool) : Bool :=
  decide (5 * requesters ≥ E) && allRequestersUnused

/-- Source: Lei 39/1980 [corpo] art. 138 n.º 2 (vigor 2009-01-13). Opening the statute revision: initiative of
deputies (n.º 1) and absolute majority of the deputies in office. -/
def revisionOpened (initiativeByDeputies : Bool) (E f : Nat) : Prop :=
  initiativeByDeputies = true ∧ absEff E f

/-- Source: Lei 39/1980 [corpo] art. 139 n.º 3 (vigor 2009-01-13). Withdrawal of the revision project: absolute majority
of deputies in office, before the general vote of the proposal in the Assembleia da República. -/
def withdrawalOk (generalVoteHeld : Bool) (E f : Nat) : Prop :=
  generalVoteHeld = false ∧ absEff E f

/-- A two-thirds-of-office vote (47 n.º 3) always also meets the 47 n.º 4 qualified majority. -/
theorem statute_majority_meets_qualified {L E p f a : Nat} (w : WF L E p f a) (hE : 0 < E) :
    statuteApproved E f → qualifiedApproved E p f := lattice_23eff_qual w hE

/-- One fifth of the deputies in office (73 n.º 5) always meets the five-deputy floor of 31 n.º 2 once there are at
least 21 deputies in office; with 20 it does not. -/
theorem fifth_meets_five_floor :
    (∀ E r, E ≥ 21 → 5 * r ≥ E → fjlStanding r false = true) ∧
    (inquiryCompulsory 20 4 true = true ∧ fjlStanding 4 false = false) := by
  refine ⟨fun E r hE h => ?_, by decide⟩
  simp only [fjlStanding, Bool.or_false, decide_eq_true_eq]; omega

/-! ## Art. 46 — citizens' initiative -/

/-- A citizens' legislative initiative (project of regional legislative decree). -/
structure CitizensBill where
  signatures : Nat               -- electors registered in the Region
  withinAssemblyCompetence : Bool
  budgetaryTaxOrFinancial : Bool -- n.º 2 exclusion
  violatesCRPOrStatute : Bool    -- n.º 3 a)
  concreteDefinition : Bool      -- n.º 3 b)
  raisesSpendingOrCutsRevenueThisYear : Bool -- n.º 3 c)

/-- Source: Lei 39/1980 [corpo] art. 46 n.º 2 (vigor 2009-01-13). Subject within the Assembly's legislative
competence, not budgetary, tax or financial. Source: Lei 39/1980 [corpo] art. 46 n.º 3 (vigor 2009-01-13). The three
barred contents. Source: Lei 39/1980 [corpo] art. 46 n.º 6 (vigor 2009-01-13). At least 1 500 registered electors. -/
def citizensBillAdmissible (b : CitizensBill) : Bool :=
  decide (b.signatures ≥ 1500) && b.withinAssemblyCompetence && !b.budgetaryTaxOrFinancial &&
    !b.violatesCRPOrStatute && b.concreteDefinition && !b.raisesSpendingOrCutsRevenueThisYear

/-- Source: Lei 39/1980 [corpo] art. 46 n.º 4 (vigor 2009-01-13). A citizens' referendum initiative: matter within
art. 43 n.º 3 (an input) and no increase of spending / decrease of revenue in the current economic year. -/
def citizensReferendumAdmissible (matterOf43n3 raisesSpendingOrCutsRevenueThisYear : Bool) : Bool :=
  matterOf43n3 && !raisesSpendingOrCutsRevenueThisYear

/-! ## Arts. 83, 85 — programme and censure -/

/-- Source: Lei 39/1980 [corpo] art. 83 n.º 2 (vigor 2009-01-13). Programme delivered within 10 days of the posse.
Source: Lei 39/1980 [corpo] art. 83 n.º 3 (vigor 2009-01-13). The Assembly meets on it by the 15th day.
Source: Lei 39/1980 [corpo] art. 83 n.º 4 (vigor 2009-01-13). Debate of at most three days.
Days counted from the posse (day 0). -/
def programmeTimelineOk (deliveryDay meetingDay debateDays : Nat) : Bool :=
  decide (deliveryDay ≤ 10) && decide (meetingDay ≤ 15) && decide (debateDays ≤ 3)

/-- Source: Lei 39/1980 [corpo] art. 83 n.º 5 (vigor 2009-01-13). A rejection motion may be tabled by any parliamentary
group, reasoned, until the close of the debate. -/
def rejectionMotionAdmissible (byParliamentaryGroup reasoned debateClosed : Bool) : Bool :=
  byParliamentaryGroup && reasoned && !debateClosed

/-- Source: Lei 39/1980 [corpo] art. 85 n.º 2 (vigor 2009-01-13). A censure motion is not debated before seven days
after its presentation (day offset), and the debate lasts at most two days. -/
def censureTimingOk (debateStartDay debateDays : Nat) : Bool :=
  decide (debateStartDay ≥ 7) && decide (debateDays ≤ 2)

/-- Source: Lei 39/1980 [corpo] art. 85 n.º 3 (vigor 2009-01-13). Signatories of a rejected censure motion cannot
present another in the same session; `priorFailedSameSession` says whether a signatory already did. -/
def censureAdmissible (signers : Nat) (isGroup priorFailedSameSession : Bool) : Bool :=
  fjlStanding signers isGroup && !priorFailedSameSession

/-! ## Arts. 93, 94 — remuneration and allowances -/

/-- Source: Lei 39/1980 [corpo] art. 93 n.º 2 (vigor 2009-01-13). Deputy's monthly salary: the AR deputy's salary less
3,5 % (exact, units of 10⁻⁵ cent). -/
def deputySalary (arDeputySalary : Cents) : Int := scaled arDeputySalary (100000 - 3500)

/-- Source: Lei 39/1980 [corpo] art. 93 n.º 3 (vigor 2009-01-13). Vice-President of the Regional Government: half of
(President's salary + a regional secretary's salary), kept doubled to stay exact. -/
def vicePresidentSalaryTimes2 (presidentSalary secretarySalary : Cents) : Int :=
  presidentSalary + secretarySalary

/-- Representation-allowance roles of art. 93 n.º 6-9. -/
structure AllowanceRoles where
  alVicePresidentOrGroupPresident : Bool  -- n.º 6
  groupVPOrRepresentationOrChair : Bool   -- n.º 7
  mesaSecretaryOrRapporteur : Bool        -- n.º 8
  exclusiveDedication : Bool              -- n.º 9 condition

/-- Source: Lei 39/1980 [corpo] art. 93 n.º 6 (vigor 2009-01-13). 25 %.
Source: Lei 39/1980 [corpo] art. 93 n.º 7 (vigor 2009-01-13). 20 %.
Source: Lei 39/1980 [corpo] art. 93 n.º 8 (vigor 2009-01-13). 15 %.
Source: Lei 39/1980 [corpo] art. 93 n.º 9 (vigor 2009-01-13). 10 % for the other deputies in exclusive dedication.
Rate (milli-percent) of the AL President's salary; highest applicable role if several (a reading). -/
def allowanceRate (r : AllowanceRoles) : Rate :=
  if r.alVicePresidentOrGroupPresident then 25000
  else if r.groupVPOrRepresentationOrChair then 20000
  else if r.mesaSecretaryOrRapporteur then 15000
  else if r.exclusiveDedication then 10000
  else 0

/-- Monthly representation allowance (exact, units of 10⁻⁵ cent). -/
def allowance (alPresidentSalary : Cents) (r : AllowanceRoles) : Int :=
  scaled alPresidentSalary (allowanceRate r)

/-- The Vice-President earns between a secretary and the President whenever the secretary earns no more. -/
theorem vp_between (P S : Cents) (h : S ≤ P) :
    2 * S ≤ vicePresidentSalaryTimes2 P S ∧ vicePresidentSalaryTimes2 P S ≤ 2 * P := by
  unfold vicePresidentSalaryTimes2; unfold Cents at *; omega

/-- A deputy without any n.º 6-8 role and not in exclusive dedication gets no allowance. -/
theorem no_allowance_without_dedication (r : AllowanceRoles)
    (h : r.alVicePresidentOrGroupPresident = false ∧ r.groupVPOrRepresentationOrChair = false ∧
      r.mesaSecretaryOrRapporteur = false ∧ r.exclusiveDedication = false) : allowanceRate r = 0 := by
  simp [allowanceRate, h.1, h.2.1, h.2.2.1, h.2.2.2]

/-- Option chosen under art. 94 n.º 1. -/
inductive TravelOption | dailyAllowance | hotelPlusShare

/-- Source: Lei 39/1980 [corpo] art. 94 n.º 1 (vigor 2009-01-13). Daily amount for official travel off the island of
residence: a) the full daily allowance of members of the Government of the Republic (`daily`), or b) hotel
accommodation plus 50 % (national territory) or 70 % (abroad) of it. Exact, units of 10⁻⁵ cent; hotel cost not
included. Source: Lei 39/1980 [corpo] art. 94 n.º 2 (vigor 2009-01-13). Within the island of residence the same
applies, except that up to 40 km between home and place of work gives one third of a). -/
def travelDaily (daily : Cents) (opt : TravelOption) (abroad offIsland : Bool) (distanceKm : Nat) : Int :=
  if !offIsland && distanceKm ≤ 40 then daily * 100000 / 3
  else match opt with
    | .dailyAllowance => daily * 100000
    | .hotelPlusShare => scaled daily (if abroad then 70000 else 50000)

/-- Source: Lei 39/1980 [corpo] art. 94 n.º 3 (vigor 2009-01-13). Deputies' allowance days: each day of presence in
parliamentary work plus two days for each week with parliamentary work. -/
def deputyAllowanceDays (presenceDays weeksWithWork : Nat) : Nat := presenceDays + 2 * weeksWithWork

/-- Cliff at 40 km within the island: one third of the daily allowance at 40 km, the full one at 41 km. -/
theorem within_island_cliff (daily : Cents) :
    travelDaily daily .dailyAllowance false false 40 * 3 ≤ daily * 100000 ∧
    travelDaily daily .dailyAllowance false false 41 = daily * 100000 := by
  unfold Cents at *
  simp only [travelDaily]
  constructor
  · simp only [Bool.not_false, Nat.le_refl, decide_true, Bool.and_self, if_true]
    have := Int.ediv_mul_le (daily * 100000) (b := 3) (by decide)
    omega
  · simp

/-! ## Art. 99 n.º 3 — dispensation of deputies not permanently assigned -/

/-- Grounds of dispensation, art. 99 n.º 3. -/
inductive DispensaGround
  | plenaryOrCommittee            -- a)
  | beforeAfterPlenary (days : Nat) -- b) days in the constituency before or after the plenary
  | monthlyConstituency (daysInMonth : Nat) -- c)
  | weekendTravel                 -- d)
  | residenceToConstituency (tripsInSession : Nat) (residesInRegion differs : Bool) -- e)
  | islandsTravel (tripsInYear : Nat) -- f)

/-- Source: Lei 39/1980 [corpo] art. 99 n.º 3 (vigor 2009-01-13). Whether a dispensation is covered: b) up to five
days before and five after the plenary, c) up to five days per month, e) up to five trips per session when residence
and constituency differ and the deputy resides in the Region, f) once a year; only for deputies who opted out of
permanent assignment (n.º 1). -/
def dispensaCovered (notPermanentlyAssigned : Bool) : DispensaGround → Bool
  | .plenaryOrCommittee => notPermanentlyAssigned
  | .beforeAfterPlenary d => notPermanentlyAssigned && decide (d ≤ 5)
  | .monthlyConstituency d => notPermanentlyAssigned && decide (d ≤ 5)
  | .weekendTravel => notPermanentlyAssigned
  | .residenceToConstituency n res diff => notPermanentlyAssigned && res && diff && decide (n ≤ 5)
  | .islandsTravel n => notPermanentlyAssigned && decide (n ≤ 1)

/-! ## Arts. 102, 103 — impediments -/

/-- Source: Lei 39/1980 [corpo] art. 102 n.º 4 (vigor 2009-01-13). Acting as arbitrator, juror, expert or witness, or
holding a government-appointed office, without the Assembly's authorisation is an impediment.
Source: Lei 39/1980 [corpo] art. 102 n.º 6 (vigor 2009-01-13). Paid expert or arbitrator work in a case where the
Region, an Azorean local authority or an entity of their indirect administration is a party must not be authorised. -/
def authorisationNeededAndValid (authorised remuneratedExpertOrArbitrator regionalPartyInCase : Bool) : Bool :=
  authorised && !(remuneratedExpertOrArbitrator && regionalPartyInCase)

/-- Source: Lei 39/1980 [corpo] art. 102 n.º 7 (vigor 2009-01-13). Suspension of the mandate for as long as the
impediment lasts, never less than 50 days (b)); and repayment of the whole public remuneration for the period of the
impediment (c)). -/
def suspensionDays (impedimentDays : Nat) : Nat := max impedimentDays 50

def repayment (dailyRemuneration : Cents) (impedimentDays : Nat) : Cents := dailyRemuneration * impedimentDays

/-- The suspension outlasts a short impediment: any impediment under 50 days still costs 50 days. -/
theorem suspension_floor (n : Nat) : suspensionDays n ≥ 50 ∧ suspensionDays n ≥ n ∧
    (n < 50 → suspensionDays n = 50) := by
  unfold suspensionDays; omega

/-- Source: Lei 39/1980 [corpo] art. 103 (vigor 2009-01-13). After the plenary approves the committee's opinion, the
deputy has 30 days from notification to end the situation (day offset of cessation). -/
def impedimentCuredInTime (opinionApproved : Bool) (cessationDay : Nat) : Bool :=
  !opinionApproved || decide (cessationDay ≤ 30)

/-! ## Art. 107 — Representative of the Republic -/

/-- Source: Lei 39/1980 [corpo] art. 107 n.º 2 (vigor 2009-01-13). Sign or veto an Assembly decree within 15 days of
its receipt or of publication of a non-unconstitutionality ruling of the Constitutional Court. -/
def assemblyDecreeActedInTime (actDay : Nat) : Bool := decide (actDay ≤ 15)

/-- Source: Lei 39/1980 [corpo] art. 107 n.º 3 (vigor 2009-01-13). After a veto, confirmation by absolute majority of
the deputies in office obliges signature within eight days of receipt. -/
def mustSignAfterConfirmation (E f : Nat) (signDay : Nat) : Prop :=
  absEff E f → signDay ≤ 8

/-- Source: Lei 39/1980 [corpo] art. 107 n.º 4 (vigor 2009-01-13). Sign or refuse a Government decree within 20 days
of receipt. -/
def governmentDecreeActedInTime (actDay : Nat) : Bool := decide (actDay ≤ 20)

/-! ## Arts. 118, 119 — hearing of the regional organs -/

/-- The organ heard. -/
inductive Organ | government | assembly

/-- Source: Lei 39/1980 [corpo] art. 118 n.º 4 (vigor 2009-01-13). Minimum hearing deadline: 15 days for the Regional
Government, 20 days for the Legislative Assembly. -/
def ordinaryFloor : Organ → Nat
  | .government => 15
  | .assembly => 20

/-- Source: Lei 39/1980 [corpo] art. 118 n.º 5 (vigor 2009-01-13). Shortened in reasoned manifest urgency, never below
five days, except oral hearings under n.º 2 (no floor). -/
def ordinaryDeadlineOk (o : Organ) (urgency oral : Bool) (days : Nat) : Bool :=
  if oral then true
  else if urgency then decide (days ≥ 5)
  else decide (days ≥ ordinaryFloor o)

/-- Source: Lei 39/1980 [corpo] art. 119 n.º 1 (vigor 2009-01-13). Cases requiring a qualified hearing: initiatives
possibly contrary to the Statute (a), suspending/reducing regional rights or powers (b), transferring State powers to
Azorean local authorities (c). -/
def qualifiedHearingRequired (contraryToStatute reducesRegionalPowers transfersToLocal : Bool) : Bool :=
  contraryToStatute || reducesRegionalPowers || transfersToLocal

/-- Source: Lei 39/1980 [corpo] art. 119 n.º 3 (vigor 2009-01-13). Reading A: the qualified-hearing deadline is only
bound by "nunca pode ser inferior a 15 dias". -/
def qualifiedDeadlineOkA (days : Nat) : Bool := decide (days ≥ 15)

/-- Reading B: 118 n.º 4 still applies and 119 n.º 3 only blocks the urgency shortening. -/
def qualifiedDeadlineOkB (o : Organ) (days : Nat) : Bool := decide (days ≥ max 15 (ordinaryFloor o))

/-- Source: Lei 39/1980 [corpo] art. 119 n.º 4 (vigor 2009-01-13). On an unfavourable opinion or rejected amendments a
bilateral committee has 30 days (unless otherwise agreed). Source: Lei 39/1980 [corpo] art. 119 n.º 5
(vigor 2009-01-13). After that the organ of sovereignty decides freely. -/
def sovereignFreeToDecide (unfavourable agreed : Bool) (dayAfterCommittee : Nat) : Bool :=
  !unfavourable || agreed || decide (dayAfterCommittee > 30)

/-- The two readings coincide for the Government; for the Assembly they differ exactly on 15-19 days. Even reading
A is stricter than an urgent ordinary hearing (5 days). -/
theorem qualified_hearing_readings_differ :
    (∀ d, qualifiedDeadlineOkA d = qualifiedDeadlineOkB .government d) ∧
    (∀ d, (qualifiedDeadlineOkA d ≠ qualifiedDeadlineOkB .assembly d) ↔ (15 ≤ d ∧ d < 20)) ∧
    (ordinaryDeadlineOk .assembly true false 5 = true ∧ qualifiedDeadlineOkA 5 = false) := by
  refine ⟨fun d => ?_, fun d => ?_, by decide⟩
  · simp [qualifiedDeadlineOkA, qualifiedDeadlineOkB, ordinaryFloor]
  · simp only [qualifiedDeadlineOkA, qualifiedDeadlineOkB, ordinaryFloor]
    by_cases h1 : d ≥ 15 <;> by_cases h2 : d ≥ 20 <;> simp [h1, h2] <;> omega

/-! ## Art. 133 n.º 2 — courts -/

/-- Source: Lei 39/1980 [corpo] art. 133 n.º 2 (vigor 2009-01-13). Minimum number of first-instance court sections
on an island: one, except Corvo. -/
def minCourtSections (isCorvo : Bool) : Nat := if isCorvo then 0 else 1

def courtMapOk (isCorvo : Bool) (sections : Nat) : Bool := decide (sections ≥ minCourtSections isCorvo)

end Law.Acts.Lei_39_1980.P007
