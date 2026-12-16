import Law.Common

/-!
# Varios batch 1969: olive-tree uprooting, signalling pyrotechnics, higher-education management supplements, CES,
# DGREI, criminal-records data retention, PGR support services, maritime coimas, Supreme Court administration

## Articles formalized
* DL 120/1986 art. 2 (grounds for authorising uprooting or clear-cutting olive trees; density < 45 trees/ha),
  art. 3 (contents of the request, documents for i) and e)/f), three-year execution ceiling, 5 ha per year area rule,
  60-day advance filing and 60-day tacit approval, isolated trees exempt), art. 4 (30-day necessary hierarchical
  appeal against refusal), art. 5 (coima frames per hectare, owner / third party / failure to replant).
* DL 303/1990 art. 6 (cumulative conditions for the purchase authorisation, "mais de 18 anos"; annual renewable
  licence), art. 8 (coima ceilings 500 000$00 / 6 000 000$00; 40 % / 60 % split of proceeds).
* DL 388/1990 art. 2 (management supplements: 28 % / 23 % / 17 % of index 100 by post; j) by statutory equivalence),
  art. 4 (cumulation, except posts held by inerência, capped at 40 % of index 100).
* DL 90/1992 art. 2 (two thirds of plenary members for own-initiative proposals), art. 6 (simple majority with
  casting vote; public voting phase by three quarters of members), art. 8 (15-day appeal window; decision at the first
  plenary session after receipt).
* DL 225/1999 art. 7 (quorum of a majority of members; two signatures, one the president or substitute; monthly
  ordinary meeting), art. 23 n.º 1 (secondments stay valid unless an order within 30 days after transition).
* DL 299/1999 art. 8 (retention: 5 years / 3 years from archiving, indefinitely for art. 6 n.º 3 purposes, extension
  up to two years from extinction of the criminal procedure).
* DL 333/1999 art. 7 n.º 2 (advisory unit of at most five jurists, three-year commission), art. 26 (20 % permanent
  availability supplement; magistrates and justice officials excluded; drivers under DL 381/89).
* DL 45/2002 art. 4 (three coima tiers, raised for legal persons), art. 6 (suspension of payment 1 to 3 years, revoked
  by a final conviction for a new offence in the period), art. 8 (bond equal to the maximum abstract coima),
  art. 9 (accessory sanctions and their preconditions; 30 working-day deadlines), art. 11 (10/30/60 split),
  art. 13 (entry into force 30 days after publication on 2002-03-02).
* DL 74/2002 art. 5 (three-year renewable commission; delegation to the administrator or, failing one, the secretary),
  art. 8 (quarterly ordinary meeting; extraordinary on the president's initiative or at the request of a majority).

## Modelling choices and readings
* Escudo amounts (DL 120/1986, DL 303/1990) are kept in escudos; no euro conversion is read here. DL 120/1986 art. 5
  frames are "por cada hectare": the area is given in ares (1/100 ha), so `rate $/ha × ares` is exactly the frame in
  centavos.
* Percentages are milli-percent (`Rate`, 1 % = 1000).
* Day deadlines are calendar days from the trigger excluded (`Date.addDays`); years are added on the calendar label
  (`plusYears`, 29 February not treated). Working-day deadlines (DL 45/2002 art. 9) take the count of working days
  elapsed as an input (no holiday calendar).
* DL 120/1986 art. 4 n.º 2 gives no trigger for the 30 days; read as from the written communication of n.º 1.
* DL 120/1986 art. 5 n.º 1 / n.º 2 do not say "sem autorização"; read together with art. 1 n.º 1 (prohibition only of
  unauthorised uprooting) and art. 3 n.º 6 (isolated trees). The literal reading would punish authorised acts too
  (`literal_punishes_authorised`); this is a systematic-reading note, not a finding.
* DL 388/1990 art. 4: supplements of posts held by inerência are not added; the rest are summed and capped at 40 %.
* DL 303/1990 art. 6 n.º 2 a) "mais de 18 anos" is encoded strictly (age in completed years > 18); the reading
  "18 or older" differs only at 18 completed years (`age_readings_differ_only_at_18`).
* DL 90/1992 art. 2 and art. 6 n.º 4 count members of the organ, not those present.
* Judgment inputs kept as `Bool`: decrepitude/marginality/economic interest grounds of DL 120/1986 art. 2, activity
  justifying pyrotechnics, absence of danger, adequate quantity, "comprovada insuficiência económica" and "baixo grau
  de culpa", gravity of the infraction.

## Findings
None.

## Notes (not findings)
* DL 120/1986 art. 3 n.º 4 reads "5 h por ano" for 5 ha (the same number then says "5 ha"): drafting slip.
* DL 120/1986 art. 3 n.º 5: with the minimum 60-day advance filing, tacit approval falls no later than the planned
  start (`tacit_approval_before_start`).
* DL 388/1990 art. 4: any a)–e) post (28 %) plus any other non-inerência post already exceeds the 40 % cap
  (`top_post_plus_any_capped`); 17 % + 23 % reaches it exactly.
* DL 45/2002 art. 4 n.º 4: for every tier the legal-person minimum is at least the natural-person maximum
  (`collective_min_ge_singular_max`), equal in tiers 2 and 3.
* DL 45/2002 art. 4 n.º 1 l) is "(Revogada)" in the DB; tier 1 is encoded without it.
* DL 388/1990 art. 2 n.º 6 (base pay of non-career unit directors by reference to a career position) is a pure
  reference and is not encoded.

## Left out
DL 333/1999 art. 7 n.º 1 (list of competences); DL 225/1999 art. 23 n.ºs 2–4 (transitional staff situations, no
decidable condition); DL 74/2002 art. 5 n.ºs 1, 3, 5 and art. 8 n.ºs 2–4 (appointment, competences, pay reference,
minutes and attendance); DL 90/1992 art. 6 n.ºs 2, 3, 5 (minutes, publicity, CPCS seat) except the n.º 3 rule encoded.
-/

namespace Law.Acts.Varios.P1969

open Law

/-- Same calendar label `k` years later (29 February not treated). -/
def plusYears (d : Date) (k : Nat) : Date := ⟨d.y + k, d.m, d.d⟩

/-! ## DL 120/1986 — uprooting and clear-cutting of olive trees -/

/-- The grounds of art. 2 a) to l) (no k) in the Portuguese alphabet of the time). -/
inductive OliveGround
  | decrepitude      -- a)
  | marginalLand     -- b)
  | lowDensity       -- c)
  | betterCrop       -- d)
  | newGrove         -- e)
  | regeneration     -- f)
  | vineyard         -- g)
  | farmWorks        -- h)
  | urbanExpansion   -- i)
  | publicWorks      -- j)
  | mining           -- l)
  deriving DecidableEq, Repr

/-- Facts for art. 2. Judgment-based conditions are `Bool` inputs. -/
structure OliveRequest where
  ground : OliveGround
  /-- a) irrecoverable decrepitude or disease making exploitation uneconomic -/
  decrepitUneconomic : Bool := false
  /-- b) marginal zone, excessively onerous; and soil protection by other crops ensured -/
  marginalOnerous : Bool := false
  soilProtected : Bool := false
  /-- c) trees per hectare -/
  treesPerHa : Nat := 0
  /-- d) other crops of higher yield or proven economic and social interest -/
  betterCropProven : Bool := false
  /-- g) the plot lies in an officially demarcated wine region -/
  demarcatedWineRegion : Bool := false
  /-- h) works exclusively agricultural of recognised use, or farmer housing -/
  farmWorksRecognised : Bool := false
  /-- i) zone of urban expansion in a PDM or priority urban development area -/
  inUrbanPlanZone : Bool := false
  /-- j) recognised by the competent ministries -/
  publicWorksRecognised : Bool := false
  /-- l) mining area under the law -/
  inMiningArea : Bool := false

/-- Source: DL 120/1986 [corpo] art. 2 c) (vigor 1900-01-01). Density threshold: "inferiores a 45 árvores por hectare". -/
def lowDensityLimit : Nat := 45

/-- Source: DL 120/1986 [corpo] art. 2 (vigor 1900-01-01). The authorisation "serão concedidas" when any one ground
holds (a bound duty, not discretion). -/
def groundHolds (r : OliveRequest) : Bool :=
  match r.ground with
  | .decrepitude => r.decrepitUneconomic
  | .marginalLand => r.marginalOnerous && r.soilProtected
  | .lowDensity => decide (r.treesPerHa < lowDensityLimit)
  | .betterCrop => r.betterCropProven
  | .newGrove => true
  | .regeneration => true
  | .vineyard => r.demarcatedWineRegion
  | .farmWorks => r.farmWorksRecognised
  | .urbanExpansion => r.inUrbanPlanZone
  | .publicWorks => r.publicWorksRecognised
  | .mining => r.inMiningArea

/-- Source: DL 120/1986 [corpo] art. 3 n.º 2 e n.º 3 (vigor 1900-01-01). Extra documents: an authentic municipal
document for ground i); a commitment declaration (technical indications and execution period) for e) and f). -/
def documentsComplete (g : OliveGround) (municipalDoc commitment : Bool) : Bool :=
  match g with
  | .urbanExpansion => municipalDoc
  | .newGrove | .regeneration => commitment
  | _ => true

/-- Source: DL 120/1986 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Execution period for e)/f) "não deverá exceder três
anos a partir da data do deferimento". -/
def executionWithinLimit (deferment completion : Date) : Bool :=
  decide (completion ≤ plusYears deferment 3)

/-- Source: DL 120/1986 [corpo] art. 3 n.º 4 (vigor 1900-01-01). Minimum area per year (in ares) for e)/f) operations:
5 ha in principle, or a different area fixed by the regional services (`regionalMin`). -/
def minAnnualAres (regionalMin : Option Nat) : Nat := regionalMin.getD 500

/-- Source: DL 120/1986 [corpo] art. 3 n.º 4 (vigor 1900-01-01). A plan of yearly areas (in ares) is admissible: if the
total is below 5 ha it may be spread over at most two years; otherwise each year covers at least the minimum. -/
def annualPlanOk (regionalMin : Option Nat) (plan : List Nat) : Bool :=
  let total := plan.foldl (· + ·) 0
  if total < 500 then plan.length ≤ 2
  else plan.all (fun a => decide (minAnnualAres regionalMin ≤ a))

/-- Source: DL 120/1986 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Filing at least 60 days before the planned start. -/
def filedInTime (filing start : Date) : Bool := decide (filing.addDays 60 ≤ start)

/-- Source: DL 120/1986 [corpo] art. 3 n.º 5 (vigor 1900-01-01). Tacit approval: the request is deemed granted if no
order is given within 60 days of delivery. Returns whether it is granted on `today`. -/
def tacitlyApproved (filing : Date) (orderDate : Option Date) (today : Date) : Bool :=
  match orderDate with
  | some o => decide (filing.addDays 60 < o) && decide (filing.addDays 60 < today)
  | none => decide (filing.addDays 60 < today)

/-- Source: DL 120/1986 [corpo] art. 3 n.º 6 (vigor 1900-01-01). Prior authorisation (art. 1) is needed unless the
trees are isolated. -/
def needsAuthorisation (isolated : Bool) : Bool := !isolated

theorem tacit_approval_before_start (filing start : Date) (h : filedInTime filing start = true) :
    filing.addDays 60 ≤ start := by
  simpa [filedInTime] using h

/-- Source: DL 120/1986 [corpo] art. 4 n.º 2 (vigor 1900-01-01). Necessary hierarchical appeal against a refusal
within 30 days (read: from the written communication of n.º 1). -/
def appealInTime (communicated appeal : Date) : Bool := decide (appeal ≤ communicated.addDays 30)

/-- Offenders under art. 5. -/
inductive OliveOffence
  | ownerDestroys      -- n.º 1
  | thirdPartyDestroys -- n.º 2
  | noReplanting       -- n.º 3 (per year)
  deriving DecidableEq, Repr

/-- Source: DL 120/1986 [corpo] art. 5 n.º 1 a n.º 3 (vigor 1900-01-01). Coima frame in escudos per hectare:
owner 20 000$–200 000$, third party 50 000$–300 000$, failure to carry out authorised e)/f) operations
20 000$–100 000$ per hectare and per year. -/
def oliveFramePerHa : OliveOffence → Nat × Nat
  | .ownerDestroys => (20000, 200000)
  | .thirdPartyDestroys => (50000, 300000)
  | .noReplanting => (20000, 100000)

/-- Source: DL 120/1986 [corpo] art. 5 n.º 1 a n.º 3 (vigor 1900-01-01). Frame in centavos for an area in ares
(rate per ha × ares / 100 escudos = rate × ares centavos), times the years for n.º 3. -/
def oliveFrame (o : OliveOffence) (ares years : Nat) : Nat × Nat :=
  let k := if o = .noReplanting then years else 1
  ((oliveFramePerHa o).1 * ares * k, (oliveFramePerHa o).2 * ares * k)

/-- Source: DL 120/1986 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Systematic reading with art. 1 n.º 1: the destruction
is an offence only when it needed and lacked an authorisation. -/
def destructionPunishable (isolated authorised : Bool) : Bool :=
  needsAuthorisation isolated && !authorised

/-- Literal reading of art. 5 n.º 1: any voluntary destruction by the owner. -/
def destructionPunishableLiteral (_isolated _authorised : Bool) : Bool := true

theorem literal_punishes_authorised :
    destructionPunishableLiteral false true = true ∧ destructionPunishable false true = false := by decide

theorem third_party_frame_dominates (a : Nat) :
    (oliveFrame .ownerDestroys a 1).1 ≤ (oliveFrame .thirdPartyDestroys a 1).1 ∧
    (oliveFrame .ownerDestroys a 1).2 ≤ (oliveFrame .thirdPartyDestroys a 1).2 := by
  simp [oliveFrame, oliveFramePerHa]; omega

/-! ## DL 303/1990 — signalling pyrotechnics -/

/-- Source: DL 303/1990 [decreto] art. 6 n.º 2 (vigor 1900-01-01). Cumulative conditions: "mais de 18 anos",
justifying activity, no danger to third parties, adequate quantity. -/
def pyroAuthorisable (age : Nat) (activity noDanger adequate : Bool) : Bool :=
  decide (18 < age) && activity && noDanger && adequate

/-- Alternative reading of "mais de 18 anos" as "18 or older" (age in completed years). -/
def pyroAuthorisableGe (age : Nat) (activity noDanger adequate : Bool) : Bool :=
  decide (18 ≤ age) && activity && noDanger && adequate

/-- The two readings differ exactly at 18 completed years. -/
theorem age_readings_differ_only_at_18 (age : Nat) (a n q : Bool) :
    pyroAuthorisable age a n q ≠ pyroAuthorisableGe age a n q → age = 18 := by
  intro h
  refine Decidable.byContradiction fun hne => h ?_
  have : (18 < age) ↔ (18 ≤ age) := by omega
  simp [pyroAuthorisable, pyroAuthorisableGe, this]

/-- Source: DL 303/1990 [decreto] art. 6 n.º 3 (vigor 1900-01-01). An annual, renewable purchase licence may be issued
for continued use; valid until one year after issue (or renewal). -/
def annualLicenceValid (issued today : Date) : Bool := decide (today < plusYears issued 1)

/-- Source: DL 303/1990 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Coima ceilings in escudos: 500 000$00 for natural
persons, 6 000 000$00 for legal persons. -/
def pyroCoimaMax (legalPerson : Bool) : Nat := if legalPerson then 6000000 else 500000

/-- Source: DL 303/1990 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Proceeds: 40 % to the inspecting entity, 60 % to the
State (milli-percent). -/
def pyroSplit : Rate × Rate := (40000, 60000)

theorem pyro_split_total : pyroSplit.1 + pyroSplit.2 = 100000 := by decide

/-! ## DL 388/1990 — management supplements in higher education -/

/-- Posts of art. 2 n.º 1. -/
inductive HEPost
  | a | b | c | d | e | f | g | h | i
  /-- j): supplement of the post it is statutorily equated to -/
  | j (equatedTo : HEPost)
  deriving Repr

/-- Source: DL 388/1990 [corpo] art. 2 n.º 2 a n.º 5 (vigor 2021-04-17). Monthly supplement as a share of the base pay
at index 100: a)–e) 28 %, f) 23 %, g)–i) 17 %, j) that of the equated post. -/
def supplementRate : HEPost → Rate
  | .a | .b | .c | .d | .e => 28000
  | .f => 23000
  | .g | .h | .i => 17000
  | .j p => supplementRate p

/-- Source: DL 388/1990 [corpo] art. 4 (vigor 1900-01-01). Cap on the sum: 40 % of index 100. -/
def supplementCap : Rate := 40000

/-- Source: DL 388/1990 [corpo] art. 4 (vigor 1900-01-01). Cumulated supplement: posts held by inerência are not
added; the sum of the others is capped at 40 % of index 100. Each post is `(post, heldByInerencia)`. -/
def cumulatedRate (posts : List (HEPost × Bool)) : Rate :=
  let s := (posts.filter (fun p => !p.2)).foldl (fun acc p => acc + supplementRate p.1) 0
  min s supplementCap

/-- Supplement in cents (×10⁻⁵, exact) for a base pay at index 100. -/
def supplementAmount (index100 : Cents) (posts : List (HEPost × Bool)) : Int :=
  scaled index100 (cumulatedRate posts)

theorem top_post_plus_any_capped (p q : HEPost)
    (hp : supplementRate p = 28000) :
    cumulatedRate [(p, false), (q, false)] = supplementCap := by
  have hq : 17000 ≤ supplementRate q := by
    induction q with
    | j r ih => simpa [supplementRate] using ih
    | _ => decide
  show min (0 + supplementRate p + supplementRate q) 40000 = 40000
  rw [hp]
  have hq' : (17000 : Int) ≤ supplementRate q := hq
  exact Int.min_eq_right (by omega)

theorem single_post_never_capped (p : HEPost) :
    cumulatedRate [(p, false)] = supplementRate p := by
  have : supplementRate p ≤ 28000 := by
    induction p with
    | j r ih => simpa [supplementRate] using ih
    | _ => decide
  show min (0 + supplementRate p) 40000 = supplementRate p
  have h' : supplementRate p ≤ (28000 : Int) := this
  rw [Int.zero_add]
  exact Int.min_eq_left (Int.le_trans h' (by decide))

theorem f_plus_g_reaches_cap_exactly :
    cumulatedRate [(.f, false), (.g, false)] = 40000 := by decide

/-! ## DL 90/1992 — Conselho Económico e Social -/

/-- Source: DL 90/1992 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Own-initiative proposals need approval by two thirds
of the members of the plenary. -/
def initiativeApproved (votesFor members : Nat) : Bool := decide (2 * members ≤ 3 * votesFor)

/-- Source: DL 90/1992 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Simple majority, president with casting vote
(`presidentFor` decides a tie). -/
def simpleMajority (yes no : Nat) (presidentFor : Bool) : Bool :=
  decide (no < yes) || (decide (yes = no) && presidentFor)

/-- Source: DL 90/1992 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The plenary voting phase is public unless the CES
pronounces at the request of the organs of sovereignty. -/
def plenaryVotingPublic (requestedBySovereignty : Bool) : Bool := !requestedBySovereignty

/-- Source: DL 90/1992 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Other organs: public voting phase if so decided by
at least three quarters of their members. -/
def otherOrganPublic (votesFor members : Nat) : Bool := decide (3 * members ≤ 4 * votesFor)

theorem tie_decided_by_president (n : Nat) :
    simpleMajority n n true = true ∧ simpleMajority n n false = false := by
  simp [simpleMajority]

/-- Source: DL 90/1992 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Appeal in writing to the CES president within 15
days of notice of the challenge. -/
def cesAppealInTime (notified filed : Date) : Bool := decide (filed ≤ notified.addDays 15)

/-- Source: DL 90/1992 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The appeal is decided at the first plenary session
after receipt: the first session date strictly after `received` in the list of sessions. -/
def cesDecisionSession (received : Date) (sessions : List Date) : Option Date :=
  sessions.find? (fun s => decide (received < s))

/-! ## DL 225/1999 — DGREI -/

/-- Source: DL 225/1999 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Quorum: a majority of the members present. -/
def councilQuorum (present members : Nat) : Bool := decide (members < 2 * present)

/-- Source: DL 225/1999 [decreto] art. 7 n.º 1 (vigor 1900-01-01). Ordinary meetings: once a month. -/
def ordinaryMeetingsPerYear : Nat := 12

/-- Source: DL 225/1999 [decreto] art. 7 n.º 2 (vigor 1900-01-01). Binding signatures: two members, one of them the
president or his substitute. -/
def councilBound (signatures : Nat) (presidentOrSubstitute : Bool) : Bool :=
  decide (2 ≤ signatures) && presidentOrSubstitute

/-- Source: DL 225/1999 [decreto] art. 23 n.º 1 (vigor 1900-01-01). Secondments stay valid until their term unless a
contrary order is given within 30 days after the transition to the new staff table. -/
def secondmentValid (transition term today : Date) (contraryOrder : Option Date) : Bool :=
  let ended := match contraryOrder with
    | some o => decide (o ≤ transition.addDays 30) && decide (o ≤ today)
    | none => false
  decide (today ≤ term) && !ended

/-! ## DL 299/1999 — retention of personal data -/

/-- Categories of art. 8 n.º 2. -/
inductive RetentionCase
  | domesticViolenceOrSexual  -- a) art. 152.º or chapter V, title I, book II CP, provisional suspension
  | otherCrime                -- b)
  deriving DecidableEq, Repr

/-- Source: DL 299/1999 [corpo] art. 8 n.º 2 a) e b) (vigor 2015-05-14). Retention period in years counted from the
archiving: five for a), three otherwise. -/
def retentionYears : RetentionCase → Nat
  | .domesticViolenceOrSexual => 5
  | .otherCrime => 3

/-- Source: DL 299/1999 [corpo] art. 8 n.º 2 e n.º 3 (vigor 2015-05-14). End of retention: `none` = indefinitely
(c), art. 6 n.º 3 purposes). If proceedings continue and the interest is expressly justified, the period may be
extended up to two years from the extinction of the criminal procedure (`extendedTo`, capped there). -/
def retentionEnd (c : RetentionCase) (archived : Date) (art6n3Needed : Bool)
    (continued : Option (Date × Bool × Date)) : Option Date :=
  if art6n3Needed then none
  else
    let base := plusYears archived (retentionYears c)
    match continued with
    | some (extinction, justified, extendedTo) =>
        if justified then
          let cap := plusYears extinction 2
          some (if extendedTo ≤ cap then (if base ≤ extendedTo then extendedTo else base) else cap)
        else some base
    | none => some base

/-! ## DL 333/1999 — PGR support services -/

/-- Source: DL 333/1999 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Advisory unit: at most five jurists, appointed in
commission of service for three years. -/
def advisoryUnitOk (jurists commissionYears : Nat) : Bool := decide (jurists ≤ 5) && commissionYears == 3

/-- Staff categories for art. 26. -/
inductive PgrStaff
  | general | magistrate | justiceOfficial | pgrDriver
  deriving DecidableEq, Repr

/-- Source: DL 333/1999 [corpo] art. 26 n.º 1, n.º 3 e n.º 4 (vigor 1900-01-01). Permanent availability supplement of
20 % of base pay for staff of the Support Services and DCIAP, except magistrates and justice officials (n.º 3) and the
PGR drivers (DL 381/89 regime, n.º 4). -/
def availabilityRate (s : PgrStaff) (inServices : Bool) : Rate :=
  if inServices && s = .general then 20000 else 0

/-- Source: DL 333/1999 [corpo] art. 26 n.º 2 (vigor 1900-01-01). The supplement counts for holiday and Christmas
allowances and bears the pension contribution. -/
def supplementCountsForAllowances : Bool := true

/-! ## DL 45/2002 — maritime coimas -/

/-- Source: DL 45/2002 [corpo] art. 4 n.º 1 a n.º 4 (vigor 2009-12-27). Coima frames in cents by tier (1, 2, 3), for
natural persons: 2 200–3 700 €, 400–2 500 €, 25–500 €; legal persons: 10 000–44 000 €, 2 500–30 000 €,
500–20 000 €. -/
def maritimeFrame (tier : Fin 3) (legalPerson : Bool) : Cents × Cents :=
  match tier.val, legalPerson with
  | 0, false => (220000, 370000)
  | 0, true => (1000000, 4400000)
  | 1, false => (40000, 250000)
  | 1, true => (250000, 3000000)
  | _, false => (2500, 50000)
  | _, true => (50000, 2000000)

theorem collective_min_ge_singular_max (t : Fin 3) :
    (maritimeFrame t false).2 ≤ (maritimeFrame t true).1 := by
  revert t; decide

theorem tiers_ordered (lp : Bool) :
    (maritimeFrame 2 lp).1 < (maritimeFrame 1 lp).1 ∧ (maritimeFrame 1 lp).1 < (maritimeFrame 0 lp).1 ∧
    (maritimeFrame 2 lp).2 < (maritimeFrame 1 lp).2 ∧ (maritimeFrame 1 lp).2 < (maritimeFrame 0 lp).2 := by
  cases lp <;> decide

/-- Source: DL 45/2002 [corpo] art. 6 n.º 1 (vigor 1900-01-01). Suspension of payment requires proven economic
insufficiency and low culpability; period between one and three years. -/
def suspensionAllowed (insufficiency lowGuilt : Bool) (years : Nat) : Bool :=
  insufficiency && lowGuilt && decide (1 ≤ years) && decide (years ≤ 3)

/-- Source: DL 45/2002 [corpo] art. 6 n.º 2 e n.º 3 (vigor 1900-01-01). The suspension ends (coima payable, with effect
from the new fact) if the agent is finally convicted for a new offence committed within the period; it never covers
accessory sanctions. Returns whether payment stays suspended. -/
def suspensionHolds (start : Date) (years : Nat) (newOffence : Option Date) (finalConviction : Bool) : Bool :=
  match newOffence with
  | some f => !(finalConviction && decide (start ≤ f) && decide (f < plusYears start years))
  | none => true

/-- Source: DL 45/2002 [corpo] art. 8 n.º 1 b) (vigor 1900-01-01). Bond amount: the maximum of the abstractly applicable
coima. -/
def bondAmount (tier : Fin 3) (legalPerson : Bool) : Cents := (maritimeFrame tier legalPerson).2

/-- Accessory sanctions of art. 9 n.º 1. -/
inductive Accessory | forfeiture | licenceSuspension
  deriving DecidableEq, Repr

/-- Source: DL 45/2002 [corpo] art. 9 n.º 1 a n.º 3 (vigor 1900-01-01). Forfeiture only of goods used or meant for the
offence or produced by it; licence suspension only if the offence was committed in or because of the licensed
activity; both subject to the gravity/culpability judgment. -/
def accessoryAllowed (a : Accessory) (grave usedInOffence inLicensedActivity : Bool) : Bool :=
  grave && match a with
    | .forfeiture => usedInOffence
    | .licenceSuspension => inLicensedActivity

/-- Source: DL 45/2002 [corpo] art. 9 n.º 4 e n.º 5 (vigor 1900-01-01). After forfeiture the DG of the Maritime
Authority proposes an allocation within 30 working days; if the DGP opinion is not given within 30 working days of
receipt, the DG decides the allocation as proposed. Inputs: working days elapsed since receipt, opinion given. -/
def dgMayDecideAsProposed (workingDaysSinceReceipt : Nat) (opinionGiven : Bool) : Bool :=
  opinionGiven || decide (30 < workingDaysSinceReceipt)

/-- Source: DL 45/2002 [corpo] art. 11 (vigor 1900-01-01). Proceeds: 10 % to the entity that drew up the report, 30 %
to the instructing and deciding entity, 60 % to the State. -/
def maritimeSplit : Rate × Rate × Rate := (10000, 30000, 60000)

theorem maritime_split_total : maritimeSplit.1 + maritimeSplit.2.1 + maritimeSplit.2.2 = 100000 := by decide

/-- Source: DL 45/2002 [corpo] art. 13 (vigor 1900-01-01). In force 30 days after publication (DR of 2002-03-02). -/
def dl45EntryIntoForce : Date := (⟨2002, 3, 2⟩ : Date).addDays 30

example : dl45EntryIntoForce = ⟨2002, 4, 1⟩ := by decide

/-! ## DL 74/2002 — Supreme Court administration -/

/-- Source: DL 74/2002 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Commission of service of three years, renewable for
equal periods: end of the `k`-th period (k ≥ 1). -/
def commissionEnd (start : Date) (k : Nat) : Date := plusYears start (3 * k)

/-- Source: DL 74/2002 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Delegate for financial management: the administrator
or, failing one, the court secretary. -/
inductive Delegate | administrator | secretary
  deriving DecidableEq, Repr

/-- Source: DL 74/2002 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Who may receive the delegation. -/
def financialDelegate (administratorExists : Bool) : Delegate :=
  if administratorExists then .administrator else .secretary

/-- Source: DL 74/2002 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Ordinary meetings once per quarter; extraordinary
when the president convenes, on own initiative or at the request of a majority of members. -/
def extraordinaryConvened (presidentInitiative : Bool) (requesting members : Nat) : Bool :=
  presidentInitiative || decide (members < 2 * requesting)

/-- Source: DL 74/2002 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Ordinary meetings per year. -/
def consultativeOrdinaryPerYear : Nat := 4

end Law.Acts.Varios.P1969
