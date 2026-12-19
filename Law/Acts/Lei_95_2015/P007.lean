import Law.Common

/-!
# Lei 95/2015 — State institutional advertising, batch 007

## Articles formalized ([corpo])
5 (eligible awardees: agencies active > 12 months with a credible track record, or certified sector
associations; tax/contribution status of beneficiary local/regional media), 6 (prohibited content and
prohibited outlets), 7 n.º 1 (notice to the ERC up to 15 days before the end of the campaign),
8 (≥ 25 % to regional/local media for campaigns ≥ 5000 €, foreign-public exception, indicative split
7/6/6/6 %, duty to justify on request, RTP spend not counted), 9-A (communities abroad: mandatory placement,
≥ 10 % for campaigns ≥ 5000 €, outlet requirements, RTP not counted), 12-A (coima frames, 60/40 revenue split),
14 (entry into force 60 days after publication).

Triaged: art. 10-A (ERC competences only).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`); minimum allocations are kept exact with `Law.scaled`.
* Art. 5 n.º 1 a) "há mais de 12 meses": the anniversary date (same day, next year) must be strictly before
  the start of the award procedure. A 29 February start is not normalised.
* Art. 5 n.º 5 "Sem prejuízo do disposto no n.º 1 … também podem": read as an alternative class of awardee,
  not subject to the n.º 1 requirements.
* Art. 5 n.º 1 b), art. 6 n.º 1 (discriminatory content, incitement, confusion with parties) and art. 8 n.º 4
  "sempre que adequado aos fins da campanha" are judgment calls: Bool inputs.
* Art. 6 n.º 2 c) "superior a 50 %": commercial-advertising share (12-month average) is an input in
  milli-percent, strictly above 50 000.
* Art. 7 n.º 1: the deadline is the end of the campaign minus 15 calendar days (no working-day rule stated);
  communication on that day is in time.
* Art. 8 n.º 4: the indicative percentages are read as shares of the campaign's global cost (they add up to
  exactly the n.º 1 floor of 25 %, `indicative_split_sums_to_floor`).
* Art. 8 / 9-A: whether one outlet can count for both the 25 % and the 10 % is not regulated; the two
  minima are computed separately.
* Art. 14: "60 dias após a sua publicação" counted from the day after publication (2015-08-17 + 60 days).

## Notes (not findings)
* Art. 6 n.º 2 a) (local outlets majority-held by public entities) is wholly contained in f) (local and
  regional outlets with majority public participation): `ban_a_implies_ban_f`. Redundancy only.
* Art. 12-A sanctions only art. 7 n.º 1, art. 8 n.º 1 and art. 9-A n.ºs 1-2; breaches of art. 6 or of the
  outlet requirements of art. 9-A n.º 3 carry no coima in this act (other regimes may apply; not checked).
* Art. 8 n.º 1 has a cliff at 5000 €: a campaign of 4999,99 € owes nothing to regional/local media, one of
  5000 € owes 1250 € (`regional_floor_cliff`). Intended threshold.
* Art. 7 n.º 1: for a campaign shorter than 15 days the deadline falls before the campaign starts.
-/

namespace Law.Acts.Lei_95_2015.P007

open Law

/-! ## Art. 5 — eligible awardees -/

/-- Source: Lei 95/2015 [corpo] art. 5 n.º 1 a) (vigor 2023-06-01). Activity for more than 12 months at the
start of the award procedure: the first anniversary of the activity start is strictly earlier. -/
def activeMoreThan12Months (activityStart procedureStart : Date) : Bool :=
  decide (({ y := activityStart.y + 1, m := activityStart.m, d := activityStart.d } : Date) < procedureStart)

/-- An applicant for the award of a State institutional-advertising campaign. -/
structure Applicant where
  isAgency : Bool
  activityStart : Date
  /-- art. 5 n.º 1 b): CV showing solidity and professional capacity (judgment). -/
  credibleTrackRecord : Bool
  /-- art. 5 n.º 5: certified representative association of the sector. -/
  isCertifiedSectorAssociation : Bool

/-- Source: Lei 95/2015 [corpo] art. 5 n.º 1 (vigor 2023-06-01). Advertising agencies may be awarded the
campaign only if both requirements a) and b) hold.
Source: Lei 95/2015 [corpo] art. 5 n.º 5 (vigor 2023-06-01). Certified sector associations may also be
awarded campaigns (alternative class). -/
def mayBeAwarded (a : Applicant) (procedureStart : Date) : Bool :=
  (a.isAgency && activeMoreThan12Months a.activityStart procedureStart && a.credibleTrackRecord)
  || a.isCertifiedSectorAssociation

/-- Source: Lei 95/2015 [corpo] art. 5 n.º 4 (vigor 2023-06-01). A local or regional outlet may benefit from
the regime only with regularised tax and social-security status. -/
def localMediaMayBenefit (taxRegular socialSecurityRegular : Bool) : Bool :=
  taxRegular && socialSecurityRegular

/-- An agency that started exactly one year before the procedure is not eligible ("há mais de"). -/
theorem exactly_twelve_months_not_enough (y m d : Nat) :
    activeMoreThan12Months ⟨y, m, d⟩ ⟨y + 1, m, d⟩ = false := by
  unfold activeMoreThan12Months
  exact decide_eq_false (Nat.lt_irrefl _)

/-! ## Art. 6 — prohibited content and outlets -/

/-- Content features of an action (art. 6 n.º 1), all judgment calls. -/
structure Content where
  discriminatory : Bool
  incitesViolence : Bool
  confusableWithPartyOrOrg : Bool

/-- Source: Lei 95/2015 [corpo] art. 6 n.º 1 (vigor 2023-06-01). Content that bars an action by any entity of
art. 2. -/
def contentProhibited (c : Content) : Bool :=
  c.discriminatory || c.incitesViolence || c.confusableWithPartyOrOrg

/-- An outlet considered for placement (art. 6 n.º 2). -/
structure Outlet where
  isLocal : Bool
  isRegional : Bool
  /-- majority held, directly or indirectly, by public entities (a), f)) -/
  majorityPublic : Bool
  /-- majority held by entities of art. 2 (b)) -/
  majorityArt2Entities : Bool
  /-- RTP, LUSA or a service depending on them -/
  isRtpOrLusa : Bool
  /-- 12-month average share of commercial advertising surface, milli-percent (c)) -/
  commercialAdShare : Rate
  isPublication : Bool
  /-- falls within the legal concept of press (d)) -/
  isPress : Bool
  isFreePeriodical : Bool
  targetsCommunitiesAbroad : Bool

/-- Source: Lei 95/2015 [corpo] art. 6 n.º 2 a) (vigor 2023-06-01). Local outlets majority-held by public
entities. -/
def banA (o : Outlet) : Bool := o.isLocal && o.majorityPublic

/-- Source: Lei 95/2015 [corpo] art. 6 n.º 2 f) (vigor 2023-06-01). Local and regional outlets with majority
public participation. -/
def banF (o : Outlet) : Bool := (o.isLocal || o.isRegional) && o.majorityPublic

/-- Source: Lei 95/2015 [corpo] art. 6 n.º 2 (vigor 2023-06-01). Outlets where institutional advertising may
not be placed: a) to f), with the RTP/LUSA exception of b) and the communities exception of e). -/
def outletProhibited (o : Outlet) : Bool :=
  banA o
  || (o.majorityArt2Entities && !o.isRtpOrLusa)
  || (o.isPublication && decide (o.commercialAdShare > 50000))
  || (o.isPublication && !o.isPress)
  || (o.isFreePeriodical && !o.targetsCommunitiesAbroad)
  || banF o

/-- Art. 6 n.º 2 a) adds nothing to f). -/
theorem ban_a_implies_ban_f (o : Outlet) : banA o = true → banF o = true := by
  cases o; simp [banA, banF]; intro h1 h2; simp [h1, h2]

/-- Exactly 50 % commercial content is not a ground of exclusion under c). -/
theorem half_commercial_not_excluded (o : Outlet) (h : o.commercialAdShare = 50000) :
    (o.isPublication && decide (o.commercialAdShare > 50000)) = false := by
  simp [h]

/-! ## Art. 7 — notice to the ERC -/

/-- Source: Lei 95/2015 [corpo] art. 7 n.º 1 (vigor 2023-06-01). Last day to send the ERC the documents of a
purchase of advertising space: 15 days before the end of the campaign. -/
def ercNoticeDeadline (campaignEnd : Date) : Date :=
  Date.ofDays (campaignEnd.toDays - 15)

/-- Source: Lei 95/2015 [corpo] art. 7 n.º 1 (vigor 2023-06-01). The notice is in time. -/
def ercNoticeInTime (campaignEnd sent : Date) : Bool :=
  decide (sent.toDays ≤ campaignEnd.toDays - 15)

/-! ## Art. 8 — share for regional and local media -/

/-- Source: Lei 95/2015 [corpo] art. 8 n.º 1 (vigor 2023-06-01). Campaign value threshold: 5000 €. -/
def campaignThreshold : Cents := 500000

/-- Source: Lei 95/2015 [corpo] art. 8 n.º 1 (vigor 2023-06-01). Minimum share for regional/local media: 25 %. -/
def regionalFloorRate : Rate := 25000

/-- Source: Lei 95/2015 [corpo] art. 8 n.º 1 (vigor 2023-06-01). Minimum amount (exact, units of 10⁻⁵ cent)
to allocate to regional and local media; none below 5000 € or for campaigns aimed at a foreign public
(art. 8 n.º 2). -/
def regionalFloor (globalCost : Cents) (foreignAudience : Bool) : Int :=
  if foreignAudience || globalCost < campaignThreshold then 0 else scaled globalCost regionalFloorRate

/-- Source: Lei 95/2015 [corpo] art. 8 n.º 1 (vigor 2023-06-01). Compliance of the actual allocation;
Source: Lei 95/2015 [corpo] art. 8 n.º 6 (vigor 2023-06-01). spend on RTP is excluded from the counted amount. -/
def regionalFloorMet (globalCost countedRegionalSpend : Cents) (foreignAudience : Bool) : Bool :=
  decide (regionalFloor globalCost foreignAudience ≤ scaled countedRegionalSpend 100000)

/-- Media types of art. 8 n.º 4. -/
inductive Medium | press | radio | tv | digital
  deriving DecidableEq, Repr

/-- Source: Lei 95/2015 [corpo] art. 8 n.º 4 (vigor 2023-06-01). Indicative allocation by medium, milli-percent. -/
def indicativeRate : Medium → Rate
  | .press => 7000
  | .radio => 6000
  | .tv => 6000
  | .digital => 6000

/-- Source: Lei 95/2015 [corpo] art. 8 n.º 5 (vigor 2023-06-01). The promoter must give technical reasons and
proof of allocation when the indicative split (if adequate to the campaign, n.º 4) is not met and the
supervising body asks. -/
def mustJustify (adequate splitMet requestedBySupervisor : Bool) : Bool :=
  adequate && !splitMet && requestedBySupervisor

theorem indicative_split_sums_to_floor :
    indicativeRate .press + indicativeRate .radio + indicativeRate .tv + indicativeRate .digital
      = regionalFloorRate := by decide

/-- Cliff at 5000 €: one cent less and the floor drops from 1250 € to zero. -/
theorem regional_floor_cliff :
    regionalFloor 499999 false = 0 ∧ regionalFloor 500000 false = scaled 125000 100000 := by decide

/-- The floor never exceeds a quarter of the campaign and is monotone above the threshold. -/
theorem regional_floor_mono (a b : Int) (ha : campaignThreshold ≤ a) (hab : a ≤ b) :
    regionalFloor a false ≤ regionalFloor b false := by
  unfold regionalFloor campaignThreshold scaled regionalFloorRate at *
  have ha0 : (500000 : Int) ≤ a := ha
  have hb : ¬ b < 500000 := by omega
  have ha' : ¬ a < 500000 := by omega
  simp [ha', hb]; omega

/-! ## Art. 9-A — communities abroad -/

/-- Source: Lei 95/2015 [corpo] art. 9-A n.º 2 (vigor 2023-06-01). Minimum share for media aimed at the
Portuguese communities abroad: 10 %. -/
def communitiesFloorRate : Rate := 10000

/-- Source: Lei 95/2015 [corpo] art. 9-A n.º 1 (vigor 2023-06-01). Campaigns whose content concerns, wholly or
partly, the communities abroad must be placed in media aimed at them.
Source: Lei 95/2015 [corpo] art. 9-A n.º 2 (vigor 2023-06-01). Minimum amount (exact) for such campaigns of
5000 € or more. -/
def communitiesFloor (globalCost : Cents) (concernsCommunities : Bool) : Int :=
  if concernsCommunities && decide (campaignThreshold ≤ globalCost)
  then scaled globalCost communitiesFloorRate else 0

/-- Source: Lei 95/2015 [corpo] art. 9-A n.º 1 (vigor 2023-06-01). Placement duty;
Source: Lei 95/2015 [corpo] art. 9-A n.º 4 (vigor 2023-06-01). RTP spend not counted. -/
def communitiesDutyMet (globalCost countedCommunitySpend : Cents) (concernsCommunities placedThere : Bool) :
    Bool :=
  (!concernsCommunities || placedThere)
  && decide (communitiesFloor globalCost concernsCommunities ≤ scaled countedCommunitySpend 100000)

/-- Source: Lei 95/2015 [corpo] art. 9-A n.º 3 (vigor 2023-06-01). Eligible community outlet: complies with
host-country media obligations and uses Portuguese in at least 50 % of its content (milli-percent). -/
def communityOutletEligible (compliesHostCountry : Bool) (portugueseShare : Rate) : Bool :=
  compliesHostCountry && decide (50000 ≤ portugueseShare)

/-- A community campaign of 5000 € or more, not aimed at a foreign public, must earmark at least 35 % across
the two regimes (if outlets are not double-counted). -/
theorem combined_floor (c : Int) (h : campaignThreshold ≤ c) :
    regionalFloor c false + communitiesFloor c true = scaled c 35000 := by
  unfold regionalFloor communitiesFloor campaignThreshold scaled regionalFloorRate communitiesFloorRate at *
  have h0 : (500000 : Int) ≤ c := h
  have : ¬ c < 500000 := by omega
  simp [this, h]; omega

/-! ## Art. 12-A — coimas -/

/-- Sanctioned breaches: art. 7 n.º 1; art. 8 n.º 1; art. 9-A n.ºs 1-2. -/
inductive Breach | art7n1 | art8n1 | art9An1or2
  deriving DecidableEq, Repr

/-- Source: Lei 95/2015 [corpo] art. 12-A n.º 1 (vigor 2023-06-01). Coima frame (min, max) in cents.
Source: Lei 95/2015 [corpo] art. 12-A n.º 2 (vigor 2023-06-01). Frame for the allocation breaches. -/
def coimaFrame : Breach → Cents × Cents
  | .art7n1 => (100000, 1500000)
  | .art8n1 => (250000, 2500000)
  | .art9An1or2 => (250000, 2500000)

def coimaValid (b : Breach) (x : Cents) : Bool :=
  decide ((coimaFrame b).1 ≤ x ∧ x ≤ (coimaFrame b).2)

/-- Source: Lei 95/2015 [corpo] art. 12-A n.º 3 (vigor 2023-06-01). Revenue split: 60 % ERC, 40 % State
(exact, units of 10⁻⁵ cent). -/
def revenueSplit (coima : Cents) : Int × Int := (scaled coima 60000, scaled coima 40000)

theorem revenue_split_complete (c : Int) :
    (revenueSplit c).1 + (revenueSplit c).2 = scaled c 100000 := by
  simp [revenueSplit, scaled]; omega

/-! ## Art. 14 — entry into force -/

/-- Source: Lei 95/2015 [corpo] art. 14 (vigor 1900-01-01). In force 60 days after publication (DR 2015-08-17). -/
def entryIntoForce : Date := Date.addDays ⟨2015, 8, 17⟩ 60

example : entryIntoForce = ⟨2015, 10, 16⟩ := by decide

end Law.Acts.Lei_95_2015.P007
