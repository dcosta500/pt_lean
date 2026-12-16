import Law.Common

/-!
# DLR 9/2015/M batch 007 — Madeira statute of private social-solidarity institutions (IPSS-RAM):
transitional rules (decreto art. 2) and the statute (anexo arts. 19, 22–24, 27, 30, 33, 34, 42, 44,
61, 62, 64–67, 69, 71, 73, 74, 76, 77, 86)

## Articles formalized (text read from `data/dre.sqlite3`)
* `[decreto] art. 2`: the three-consecutive-mandate limit counts only mandates begun after entry
  into force (n.os 1–2, `countedPresidentialMandates`); 12-month adaptation deadline with loss of
  IPSS status (n.º 4); adaptation by simple majority without abstentions (n.º 5); the statute
  prevails over unrevised statutes (n.º 6); voluntary social-action associations become social
  solidarity associations (n.º 7).
* `[anexo] art. 19`: accounts published by 31 May of the following year; programme and judicial
  removal on failure to present them (n.os 3, 5, 6).
* `[anexo] arts. 22, 23`: majority of members present with casting vote of the president; quorum
  of a majority of titulares; one-month deadline to fill a majority vacancy; vacancy fillers only
  complete the mandate; nullity of an interested member's vote (with spouse/relatives).
* `[anexo] art. 24`: unpaid office; remuneration only if the statutes allow and the workload
  requires, capped at 4 × IAS; barred when an audit finds two of four financial ratios.
* `[anexo] arts. 27, 73`: eligibility (full rights, majority age, ≥ 1 year membership or more).
* `[anexo] art. 30`: 4-year mandates, posse by the 30th day after election, automatic entry into
  office afterwards unless the election was suspended, three consecutive presidential mandates.
* `[anexo] art. 33`: public-procurement duty (only for institutions receiving public support) with
  the direct-administration exemption up to 25 000 € × coefficient; direct sale/lease grounds and
  the market-price floor; residential leases excluded.
* `[anexo] art. 34`: reduction of charges exceeding a bequest (two readings), 1-year reversion.
* `[anexo] arts. 42, 44, 71`: grounds for judicial removal; provisional management committee for
  1 year, extendable up to 3.
* `[anexo] art. 61`: one vote per member, 1-year active capacity, at most one proxy per member.
* `[anexo] arts. 62, 69`: matters needing a 2/3 majority of votes cast; majority of each organ
  elected by the general assembly; off-agenda deliberations; the dissolution veto of n.º 4.
* `[anexo] arts. 64–67`: ordinary-session deadlines, 10 % requisition, 30-day meeting deadline,
  15 days' notice, quorum rule, 3/4 of requisitioners present.
* `[anexo] art. 74`: representatives' 4-year mandate, at most 12 consecutive years.
* `[anexo] arts. 76, 77`: causes of extinction; 30-day windows of art. 77 n.os 1–2.
* `[anexo] art. 86`: unions/federations/confederations need at least 3 member institutions.

## Modelling choices and readings
* Entry into force: decreto art. 4 ("no dia seguinte ao da sua publicação"), publication
  2015-12-02 (DR header shown by `show`), hence 2015-12-03 (`entryIntoForce`).
* "12 meses após" (decreto art. 2 n.º 4) is taken to end on the corresponding day, 2016-12-03.
* Day periods are calendar days via `Date.addDays`; the act gives no counting rule.
* The minimum number of members "referido no artigo 58.º" (arts. 69 n.º 4, 76 n.º 2 d)) is the
  art. 58 n.º 4 rule, read from the DB: twice the number of members of the organs (`minMembers`).
* The coefficient of DLR 34/2008/M art. 4 n.º 1 (art. 33 n.º 1) and the IAS are parameters.
* Judgment facts ("vantagens para a instituição", "motivo de urgência", "graves
  irregularidades", "volume do movimento financeiro ... exijam") are `Bool` inputs.
* "Maioria de votos dos titulares presentes" (art. 22 n.º 1) is read as more yes than no votes,
  the president breaking ties; art. 69 n.º 2 explicitly excludes abstentions.

## Notes (not findings)
* Decreto art. 2 n.º 5 lets the statutes be adapted by simple majority, whereas art. 69 n.º 3
  requires 2/3 for amending the statutes (art. 62 n.º 1 e)). This is a special transitional rule;
  the two thresholds differ (`adaptation_easier_than_amendment`).
* Art. 30 n.º 2 keeps the outgoing titulares "até à posse dos novos titulares" without the
  "sem prejuízo do n.º 5" proviso that n.º 3 carries; read literally, when posse is never given,
  outgoing and newly elected titulares are in office at the same time from day 31
  (`art30_literal_overlap`). The natural reading (exercise under n.º 5 ends the old mandate)
  removes it; kept as a note.
* Art. 42 n.º 2 e) cites "n.os 4 e 5 do artigo 19.º" for the programme, which is in art. 19
  n.os 5–6; the rule remains identifiable (the programme), so no change of rule.
* Art. 34 n.º 2 reduces excessive charges "até ao limite dos respetivos rendimentos ou até à terça
  parte do capital" without saying which limit governs; the readings differ
  (`art34_readings_differ`).
* Art. 30 n.º 6 (3 consecutive 4-year mandates) and art. 74 n.º 1 (12 consecutive years) give the
  same span (`president_and_representatives_same_span`). Whether a completed vacancy mandate
  (art. 23 n.º 4) counts as one of the three is not said; the count is an input.
* Art. 69 n.º 4: a group of `minMembers` members willing to continue blocks dissolution whatever
  the vote, even a 2/3 majority (`dissolution_veto_beats_supermajority`).
* Arts. 71 and 76 n.º 2 speak of a "Tribunal Arbitral" while art. 70 and art. 77 n.º 3 speak of
  the competent court / "em juízo"; recorded only.

## Findings
None.

## Left out
The content of the RNC accounting regime (art. 19 n.º 1), the Lei-quadro das Fundações expense
limit (art. 24 n.º 2, an input), the regime of arts. 31–32, 43, 54, 57, 58, 70 beyond the
references above, and the publicity channels of art. 66 n.os 2–3, 5–6 (kept as Booleans).
-/

namespace Law.Acts.DLR_9_2015_M.P007

open Law

/-! ## Decreto art. 2 — transitional rules -/

/-- Source: DLR 9/2015/M [decreto] art. 4 (vigor 1900-01-01). Entry into force the day after
publication (DR 236/2015 of 2015-12-02). -/
def entryIntoForce : Date := ⟨2015, 12, 3⟩

/-- Source: DLR 9/2015/M [decreto] art. 2 n.os 1–2 (vigor 1900-01-01). Only presidential mandates
begun after entry into force count toward the art. 30 n.º 6 limit; mandates already exercised or
in course are excluded. -/
def countedPresidentialMandates (starts : List Date) : Nat :=
  (starts.filter (fun s => decide (entryIntoForce ≤ s))).length

/-- Source: DLR 9/2015/M [anexo] art. 30 n.º 6 (vigor 1900-01-01) with [decreto] art. 2 n.os 1–2
(vigor 1900-01-01). The president may be elected only if fewer than three counted consecutive
mandates precede the new one; `consecutiveStarts` are the start dates of the unbroken run of
mandates just held. -/
def presidentEligible (consecutiveStarts : List Date) : Bool :=
  countedPresidentialMandates consecutiveStarts < 3

/-- A president with any number of pre-2015-12-03 mandates is still eligible. -/
theorem old_mandates_ignored (l : List Date) (h : ∀ s ∈ l, ¬ entryIntoForce ≤ s) :
    presidentEligible l = true := by
  have : countedPresidentialMandates l = 0 := by
    unfold countedPresidentialMandates
    rw [List.length_eq_zero_iff, List.filter_eq_nil_iff]
    intro a ha; simpa using h a ha
  simp [presidentEligible, this]

/-- Source: DLR 9/2015/M [decreto] art. 2 n.º 4 (vigor 1900-01-01). Last day for IPSS to adapt
their statutes (12 months after entry into force, ending on the corresponding day). -/
def adaptationDeadline : Date := ⟨2016, 12, 3⟩

/-- Outcome of the adaptation duty for an IPSS. -/
inductive AdaptOutcome
  | keepsStatus
  | losesQualificationAndRegistration
  deriving DecidableEq, Repr

/-- Source: DLR 9/2015/M [decreto] art. 2 n.º 4 (vigor 1900-01-01). Sanction for not adapting the
statutes within 12 months. -/
def adaptOutcome (adaptedOn : Option Date) : AdaptOutcome :=
  match adaptedOn with
  | some d => if d ≤ adaptationDeadline then .keepsStatus else .losesQualificationAndRegistration
  | none => .losesQualificationAndRegistration

/-- Source: DLR 9/2015/M [decreto] art. 2 n.º 6 (vigor 1900-01-01). After the deadline the statute
prevails over an institution's own unrevised statutes. -/
def statutePrevailsOverOwn (today : Date) (revised : Bool) : Bool :=
  decide (adaptationDeadline < today) && !revised

/-- Source: DLR 9/2015/M [decreto] art. 2 n.º 5 (vigor 1900-01-01). Adaptation of statutes by simple
majority of votes, abstentions not counted. -/
def adaptationPasses (yes no : Nat) : Bool := decide (yes > no)

/-- Source: DLR 9/2015/M [decreto] art. 2 n.º 5 (vigor 1900-01-01). Among several proposals, the one
with most votes wins (index of a maximum; ties to the first). -/
def winningProposal : List Nat → Option Nat
  | [] => none
  | v :: vs =>
    some ((vs.zipIdx 1).foldl (fun (best : Nat × Nat) (p : Nat × Nat) =>
      if p.1 > best.1 then (p.1, p.2) else best) (v, 0)).2

/-- Old qualification (arts. 72–75 of the statute applied by DRR 3/84/M). -/
inductive OldKind | voluntarySocialAction | other
  deriving DecidableEq, Repr

inductive NewKind | socialSolidarityAssociation | unchanged
  deriving DecidableEq, Repr

/-- Source: DLR 9/2015/M [decreto] art. 2 n.º 7 (vigor 1900-01-01). Existing registered voluntary
social-action associations become social solidarity associations (art. 57). -/
def requalify (k : OldKind) (registered : Bool) : NewKind :=
  if k = .voluntarySocialAction ∧ registered then .socialSolidarityAssociation else .unchanged

/-! ## Anexo art. 19 — accounts -/

/-- Source: DLR 9/2015/M [anexo] art. 19 n.º 2 (vigor 2020-03-26). Accounts of year `y` must be
published on the institution's website by 31 May of year `y + 1`. -/
def accountsPublicationDeadline (y : Nat) : Date := ⟨y + 1, 5, 31⟩

def accountsPublishedOnTime (y : Nat) (published : Date) : Bool :=
  decide (published ≤ accountsPublicationDeadline y)

/-- Step available to the competent member of Government under art. 19. -/
inductive AccountsStep
  | none
  | mayOrderProgramme
  | mayRequestJudicialRemoval
  deriving DecidableEq, Repr

/-- Source: DLR 9/2015/M [anexo] art. 19 n.os 3, 5, 6 (vigor 2020-03-26). If accounts were not
presented, the authority may order a programme; if the programme is not presented or not approved,
it may request judicial removal of the board (arts. 42–43). -/
def accountsStep (accountsPresented : Bool) (programmeOrdered : Bool)
    (programmePresented programmeApproved : Bool) : AccountsStep :=
  if accountsPresented then .none
  else if !programmeOrdered then .mayOrderProgramme
  else if programmePresented && programmeApproved then .none
  else .mayRequestJudicialRemoval

/-- The annual-session deadline for approving accounts (art. 64 b), 31 March) precedes the
publication deadline (31 May). -/
theorem approval_before_publication (y : Nat) :
    (⟨y + 1, 3, 31⟩ : Date) < accountsPublicationDeadline y := by
  show Date.key _ < Date.key _
  simp only [accountsPublicationDeadline, Date.key]; omega

/-! ## Anexo arts. 22–23 — functioning of organs -/

/-- Source: DLR 9/2015/M [anexo] art. 22 n.º 1 (vigor 1900-01-01). Default rule: majority of votes
of members present, the president having a casting vote on a tie. -/
def organResolutionPasses (yes no : Nat) (presidentVotesYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && presidentVotesYes)

/-- Source: DLR 9/2015/M [anexo] art. 22 n.º 2 (vigor 1900-01-01). Secret ballot compulsory for
elections, matters concerning members personally, and cases set by the statutes. -/
def secretBallotRequired (election personal statutoryCase : Bool) : Bool :=
  election || personal || statutoryCase

/-- Source: DLR 9/2015/M [anexo] art. 23 n.º 2 (vigor 1900-01-01). Board and supervisory organs
deliberate only with a majority of their titulares present. -/
def quorumOk (titulares present : Nat) : Bool := decide (2 * present > titulares)

/-- Source: DLR 9/2015/M [anexo] art. 23 n.º 1 (vigor 1900-01-01). Convocation by the president, on
own initiative or at the request of a majority of the titulares. -/
def mustConvene (titulares requesting : Nat) : Bool := decide (2 * requesting > titulares)

/-- Source: DLR 9/2015/M [anexo] art. 23 n.º 3 (vigor 1900-01-01). When a majority of seats is
vacant, the vacancies must be filled within one month; returns the deadline (corresponding day of
next month, clamped to month length) or `none` if no majority vacancy. -/
def vacancyFillDeadline (seats vacant : Nat) (vacatedOn : Date) : Option Date :=
  if 2 * vacant > seats then
    let (y, m) := if vacatedOn.m = 12 then (vacatedOn.y + 1, 1) else (vacatedOn.y, vacatedOn.m + 1)
    some ⟨y, m, min vacatedOn.d (Date.daysInMonth y m)⟩
  else none

/-- Source: DLR 9/2015/M [anexo] art. 23 n.º 4 (vigor 1900-01-01). A member filling a vacancy only
completes the mandate: their term ends when the original one does. -/
def fillerMandateEnd (originalEnd : Date) (_filledOn : Date) : Date := originalEnd

/-- Relation of a person to the subject matter of a vote (art. 23 n.º 5). -/
inductive Interest
  | self | spouse | defactoPartner | ascendant | descendant
  | directLineKinOrAffine | collateral (degree : Nat) | none
  deriving DecidableEq, Repr

/-- Source: DLR 9/2015/M [anexo] art. 23 n.º 5 (vigor 1900-01-01). A member's vote is null on a
matter directly concerning them in which they, their spouse or partner, ascendants, descendants,
or kin/affines in the direct line or up to the 2nd collateral degree are interested. -/
def voteNull (directlyConcerns : Bool) (i : Interest) : Bool :=
  directlyConcerns &&
  match i with
  | .self | .spouse | .defactoPartner | .ascendant | .descendant | .directLineKinOrAffine => true
  | .collateral d => decide (d ≤ 2)
  | .none => false

/-- With an even, full board split evenly, the president's vote decides. -/
theorem tie_decided_by_president (k : Nat) :
    organResolutionPasses k k true = true ∧ organResolutionPasses k k false = false := by
  simp [organResolutionPasses]

/-- The smallest quorum of a board of `2n+1` is `n+1`, of `2n` is `n+1`. -/
theorem quorum_threshold (t p : Nat) : quorumOk t p = true ↔ t / 2 + 1 ≤ p := by
  simp [quorumOk]; omega

/-! ## Anexo art. 24 — remuneration -/

/-- Source: DLR 9/2015/M [anexo] art. 24 n.º 3 (vigor 2020-03-26). Audit ratios (milli-percent);
`netReturnNegative3y` = net return negative in each of the last three years. -/
structure Ratios where
  solvency : Rate
  globalDebt : Rate
  financialAutonomy : Rate
  netReturnNegative3y : Bool

/-- Source: DLR 9/2015/M [anexo] art. 24 n.º 3 a)–d) (vigor 2020-03-26). Number of adverse ratios:
solvency < 50 %, global debt > 150 %, financial autonomy < 25 %, negative net return 3 years. -/
def adverseCount (r : Ratios) : Nat :=
  (if r.solvency < 50000 then 1 else 0) + (if r.globalDebt > 150000 then 1 else 0) +
  (if r.financialAutonomy < 25000 then 1 else 0) + (if r.netReturnNegative3y then 1 else 0)

/-- Source: DLR 9/2015/M [anexo] art. 24 n.os 1–3 (vigor 2020-03-26). Board members may be paid only
if the workload requires prolonged presence, the statutes allow it, (for foundations) the
Lei-quadro expense limit is respected, and no audit found two of the four adverse ratios. -/
def remunerationAllowed (workloadRequires statutesAllow foundationLimitOk : Bool)
    (audit : Option Ratios) : Bool :=
  workloadRequires && statutesAllow && foundationLimitOk &&
  match audit with
  | some r => decide (adverseCount r < 2)
  | none => true

/-- Source: DLR 9/2015/M [anexo] art. 24 n.º 2 (vigor 2020-03-26). Monthly remuneration cap:
4 × IAS (IAS a parameter). -/
def remunerationCap (ias : Cents) : Cents := 4 * ias

def remunerationLawful (workloadRequires statutesAllow foundationLimitOk : Bool)
    (audit : Option Ratios) (ias pay : Cents) : Bool :=
  if pay = 0 then true
  else remunerationAllowed workloadRequires statutesAllow foundationLimitOk audit &&
    decide (pay ≤ remunerationCap ias)

/-- One adverse ratio does not bar pay; two do, whichever two. -/
theorem two_ratios_bar_pay (w s f : Bool) (r : Ratios) (h : 2 ≤ adverseCount r) :
    remunerationAllowed w s f (some r) = false := by
  simp [remunerationAllowed]; omega

/-! ## Anexo arts. 27, 73, 61 — eligibility and voting capacity -/

/-- Source: DLR 9/2015/M [anexo] art. 27 n.os 1–2 (vigor 1900-01-01). Eligibility for the organs:
full associative rights, adult, at least one year of membership or the longer statutory period;
otherwise the election is null. -/
def eligibleForOrgans (fullRights adult : Bool) (monthsMember statutoryMonths : Nat) : Bool :=
  fullRights && adult && decide (max 12 statutoryMonths ≤ monthsMember)

/-- Source: DLR 9/2015/M [anexo] art. 73 n.os 1–2 (vigor 1900-01-01). Eligibility for the assembly of
representatives: effective member, same three conditions as art. 27. -/
def eligibleRepresentative (effective fullRights adult : Bool) (monthsMember statutoryMonths : Nat) :
    Bool :=
  effective && eligibleForOrgans fullRights adult monthsMember statutoryMonths

/-- Source: DLR 9/2015/M [anexo] art. 61 n.os 1–2 (vigor 1900-01-01). One vote per member; active
electoral capacity after at least one year of membership or a longer statutory period. -/
def activeElectoralCapacity (monthsMember statutoryMonths : Nat) : Bool :=
  decide (max 12 statutoryMonths ≤ monthsMember)

/-- Source: DLR 9/2015/M [anexo] art. 61 n.º 3 (vigor 1900-01-01). A member may represent at most
one other member: votes cast by one present member ≤ 2. -/
def proxyOk (represented : Nat) : Bool := decide (represented ≤ 1)

def votesCastBy (represented : Nat) : Nat := 1 + represented

/-- Source: DLR 9/2015/M [anexo] art. 61 n.º 4 (vigor 1900-01-01). A postal vote counts only if the
statutes admit it and it states its direction on the agenda items. -/
def postalVoteValid (statutesAdmit directionStated signatureRecognised : Bool) : Bool :=
  statutesAdmit && directionStated && signatureRecognised

/-- Whoever may be elected to an organ may also vote (organ eligibility implies voting capacity). -/
theorem eligible_implies_capacity (f a : Bool) (m s : Nat)
    (h : eligibleForOrgans f a m s = true) : activeElectoralCapacity m s = true := by
  simp [eligibleForOrgans, activeElectoralCapacity] at *; omega

/-- A present member carries at most two votes. -/
theorem max_two_votes (r : Nat) (h : proxyOk r = true) : votesCastBy r ≤ 2 := by
  simp [proxyOk, votesCastBy] at *; omega

/-! ## Anexo art. 30 — mandates -/

/-- Source: DLR 9/2015/M [anexo] art. 30 n.º 1 (vigor 1900-01-01). Mandates last four years. -/
def mandateYears : Nat := 4

/-- Source: DLR 9/2015/M [anexo] art. 30 n.º 4 (vigor 1900-01-01). Posse is due by the 30th day after
the election. -/
def posseDeadline (election : Date) : Date := election.addDays 30

/-- Source: DLR 9/2015/M [anexo] art. 30 n.os 3, 5 (vigor 1900-01-01). Date from which the elected
titulares exercise their mandate: the posse date if given by the 30th day; otherwise, the day after
the 30th day, unless the election was suspended by an interim injunction (then not yet). -/
def exerciseStart (election : Date) (posse : Option Date) (suspended : Bool) : Option Date :=
  match posse with
  | some p => if p ≤ posseDeadline election then some p
              else if suspended then some p else some (election.addDays 31)
  | none => if suspended then none else some (election.addDays 31)

/-- Source: DLR 9/2015/M [anexo] art. 30 n.º 2 (vigor 1900-01-01). Outgoing titulares remain in
office until the new titulares take posse (literal reading, no proviso for n.º 5). -/
def outgoingInOffice (posse : Option Date) (today : Date) : Bool :=
  match posse with
  | some p => decide (today < p)
  | none => true

/-- Read literally, art. 30 n.os 2 and 5 put both teams in office when posse is never given. -/
theorem art30_literal_overlap (e : Date) :
    outgoingInOffice none (e.addDays 31) = true ∧ exerciseStart e none false = some (e.addDays 31) :=
  ⟨rfl, rfl⟩

/-- Source: DLR 9/2015/M [anexo] art. 74 n.º 1 (vigor 1900-01-01). Representatives: four-year
renewable mandate, not exceeding 12 consecutive years. -/
def representativeMayRenew (consecutiveYearsServed : Nat) : Bool :=
  decide (consecutiveYearsServed + 4 ≤ 12)

/-- Three consecutive presidential mandates (art. 30 n.os 1, 6) span 12 years, the same ceiling as
art. 74 n.º 1 for representatives (who can thus also renew only twice). -/
theorem president_and_representatives_same_span :
    3 * mandateYears = 12 ∧ representativeMayRenew 8 = true ∧ representativeMayRenew 12 = false := by
  decide

/-! ## Anexo art. 33 — works and real estate -/

/-- Source: DLR 9/2015/M [anexo] art. 33 n.os 1–2 (vigor 1900-01-01). Building or major-repair works
must follow the CCP, unless the institution receives no public financial support, or the works are
done by direct administration up to 25 000 € × coefficient (DLR 34/2008/M art. 4 n.º 1,
`coefMilli` in thousandths, a parameter). -/
def ccpApplies (receivesPublicSupport directAdministration : Bool) (amount : Cents)
    (coefMilli : Nat) : Bool :=
  receivesPublicSupport &&
    !(directAdministration && decide (amount * 1000 ≤ 2500000 * (coefMilli : Int)))

/-- Source: DLR 9/2015/M [anexo] art. 33 n.os 3–5 (vigor 1900-01-01). Direct-negotiation sale or
lease: allowed if advantages are foreseeable or for urgency recorded in the minutes, and the price
or rent is not below the official appraisal; residential leases follow the general regime. -/
def directDealOk (residentialLease advantage urgencyInMinutes : Bool) (price appraisal : Cents) :
    Bool :=
  residentialLease || ((advantage || urgencyInMinutes) && decide (appraisal ≤ price))

/-- Source: DLR 9/2015/M [anexo] art. 33 n.º 4 (vigor 1900-01-01). The market floor applies "em
qualquer caso": to every non-residential sale or lease, negotiated directly or not. -/
def priceAboveFloor (residentialLease : Bool) (price appraisal : Cents) : Bool :=
  residentialLease || decide (appraisal ≤ price)

/-! ## Anexo art. 34 — inheritances, legacies and donations -/

/-- Source: DLR 9/2015/M [anexo] art. 34 n.os 1–2 (vigor 1900-01-01), reading A: excessive charges are
reduced to the income of the property received. -/
def reducedChargeIncome (charge income : Cents) : Cents := min charge income

/-- Source: DLR 9/2015/M [anexo] art. 34 n.os 1–2 (vigor 1900-01-01), reading B: reduced to one
third of the capital (exact, in thirds of a cent: returns 3 × amount). -/
def reducedChargeThirdX3 (charge capital : Cents) : Int := min (3 * charge) capital

theorem art34_readings_differ :
    3 * reducedChargeIncome 100000 10000 ≠ reducedChargeThirdX3 100000 300000 := by decide

/-- Source: DLR 9/2015/M [anexo] art. 34 n.º 3 (vigor 1900-01-01). Belongings left in an
establishment revert to the institution unless claimed within one year of death. -/
def revertsToInstitution (death : Date) (claimed : Option Date) : Date → Bool := fun today =>
  let deadline : Date := ⟨death.y + 1, death.m, death.d⟩
  match claimed with
  | some c => decide (deadline < c) && decide (deadline < today)
  | none => decide (deadline < today)

/-! ## Anexo arts. 42, 44, 71 — removal and provisional management -/

/-- Grounds of art. 42 n.º 2 (judgment facts as Booleans). -/
structure RemovalGrounds where
  inadequateForRecovery : Bool          -- a)
  objectivesMissedByBoardFault : Bool   -- b)
  seriousIrregularities : Bool          -- c)
  accountsMissingYears : Nat            -- d) consecutive years without accounts
  programmeNotPresentedOrApproved : Bool -- e)
  seriouslyHarmfulActs : Bool           -- f)

/-- Source: DLR 9/2015/M [anexo] art. 42 n.º 2 (vigor 2020-03-26). The member of the Regional
Government may request judicial removal of the board on any of grounds a)–f); d) needs two
consecutive years without accounts. -/
def governmentMayRequestRemoval (g : RemovalGrounds) : Bool :=
  g.inadequateForRecovery || g.objectivesMissedByBoardFault || g.seriousIrregularities ||
  decide (2 ≤ g.accountsMissingYears) || g.programmeNotPresentedOrApproved || g.seriouslyHarmfulActs

/-- Source: DLR 9/2015/M [anexo] art. 42 n.º 3 (vigor 2020-03-26). Unions, federations and
confederations may ask the regional secretariat to act only on ground f). -/
def federationMayPetition (g : RemovalGrounds) : Bool := g.seriouslyHarmfulActs

/-- Source: DLR 9/2015/M [anexo] art. 42 n.º 1 (vigor 2020-03-26). General ground: repeated acts or
systematic omissions harmful to the institution or its beneficiaries. -/
def removableInGeneral (repeatedHarmfulActs systematicOmission harmful : Bool) : Bool :=
  (repeatedHarmfulActs || systematicOmission) && harmful

/-- Source: DLR 9/2015/M [anexo] art. 44 n.os 2–3 (vigor 1900-01-01) and art. 71 n.º 2 (vigor
1900-01-01). A provisional management committee serves one year, extendable up to three years
in total (art. 44: an administrator if there are no members). -/
def committeeTermOk (years : Nat) (extended : Bool) : Bool :=
  if extended then decide (1 ≤ years ∧ years ≤ 3) else decide (years = 1)

/-- Source: DLR 9/2015/M [anexo] art. 44 n.º 2 (vigor 1900-01-01). Composition: members preferably;
a judicial administrator when the institution has no members. -/
inductive CommitteeComposition | preferablyMembers | judicialAdministrator
  deriving DecidableEq, Repr

def committeeComposition (hasMembers : Bool) : CommitteeComposition :=
  if hasMembers then .preferablyMembers else .judicialAdministrator

/-- Source: DLR 9/2015/M [anexo] art. 44 n.º 4 (vigor 1900-01-01). During the committee's term the
other compulsory organs are suspended. -/
def otherOrgansSuspended (committeeInOffice : Bool) : Bool := committeeInOffice

/-- Source: DLR 9/2015/M [anexo] art. 71 n.º 1 (vigor 1900-01-01). If an assembly convened for
elections under art. 70 does not hold them on the date or within the period set, recourse to the
Arbitral Tribunal, which appoints a provisional management committee, is open. -/
def arbitralCommitteeAvailable (convenedUnderArt70 electionsHeldInTime : Bool) : Bool :=
  convenedUnderArt70 && !electionsHeldInTime

/-! ## Anexo arts. 62, 69 — general assembly deliberations -/

/-- Matters of art. 62 n.º 1 (others = any other matter). -/
inductive Matter
  | guidelines | elections | budgetAccounts | realEstate
  | statutesOrExtinction | sueOfficers | joinFederation | other
  deriving DecidableEq, Repr

/-- Source: DLR 9/2015/M [anexo] art. 69 n.os 2–3 (vigor 1900-01-01). Simple majority of votes, no
abstentions; at least 2/3 of votes cast for art. 62 n.º 1 e), f), g), or a stricter statutory
fraction `num/den` (pass `2 3` for none). -/
def assemblyPasses (m : Matter) (yes no num den : Nat) : Bool :=
  match m with
  | .statutesOrExtinction | .sueOfficers | .joinFederation =>
      decide (3 * yes ≥ 2 * (yes + no)) && decide (den * yes ≥ num * (yes + no))
  | _ => decide (yes > no)

/-- Source: DLR 9/2015/M [anexo] art. 69 n.os 2–3 (vigor 1900-01-01). Default thresholds (no stricter
statutory rule). -/
def assemblyPassesDefault (m : Matter) (yes no : Nat) : Bool :=
  match m with
  | .statutesOrExtinction | .sueOfficers | .joinFederation => decide (3 * yes ≥ 2 * (yes + no))
  | _ => decide (yes > no)

/-- Source: DLR 9/2015/M [anexo] art. 69 n.º 1 (vigor 1900-01-01). An off-agenda deliberation is
voidable unless every member in full rights is present or represented and all agree. -/
def offAgendaVoidable (onAgenda allPresentOrRepresented allAgree : Bool) : Bool :=
  !onAgenda && !(allPresentOrRepresented && allAgree)

/-- Source: DLR 9/2015/M [anexo] art. 58 n.º 4 (vigor 1900-01-01). Minimum number of members of a
social solidarity association: twice the number of members of its organs. -/
def minMembers (organSeats : Nat) : Nat := 2 * organSeats

/-- Source: DLR 9/2015/M [anexo] art. 69 n.º 4 (vigor 1900-01-01). A dissolution resolution takes no
effect if at least the art. 58 minimum number of members declare themselves willing to keep the
association, whatever the number of votes against. -/
def dissolutionTakesEffect (yes no willingToContinue organSeats : Nat) : Bool :=
  assemblyPassesDefault .statutesOrExtinction yes no &&
    decide (willingToContinue < minMembers organSeats)

/-- Source: DLR 9/2015/M [anexo] art. 62 n.º 2 (vigor 1900-01-01). Statutes may provide other ways of
designating board/supervisory members if a majority of each organ is elected by the assembly. -/
def designationOk (seats electedByAssembly : Nat) : Bool := decide (2 * electedByAssembly > seats)

/-- Decreto art. 2 n.º 5 (simple majority) is easier than art. 69 n.º 3 (2/3) for statute changes. -/
theorem adaptation_easier_than_amendment :
    adaptationPasses 6 5 = true ∧ assemblyPassesDefault .statutesOrExtinction 6 5 = false := by
  decide

/-- Even a unanimous dissolution vote of all other members is defeated by `minMembers` willing
members. -/
theorem dissolution_veto_beats_supermajority (yes no seats w : Nat)
    (h : minMembers seats ≤ w) : dissolutionTakesEffect yes no w seats = false := by
  simp [dissolutionTakesEffect]; omega

/-! ## Anexo arts. 64–67 — sessions, convocation, quorum -/

/-- Source: DLR 9/2015/M [anexo] art. 64 (vigor 1900-01-01). Ordinary sessions: elections by
31 December of the mandate's last year; accounts by 31 March; programme and budget by
30 November. -/
inductive OrdinarySession | elections | accounts | budget
  deriving DecidableEq, Repr

def ordinaryDeadline (s : OrdinarySession) (y : Nat) : Date :=
  match s with
  | .elections => ⟨y, 12, 31⟩
  | .accounts => ⟨y, 3, 31⟩
  | .budget => ⟨y, 11, 30⟩

/-- Source: DLR 9/2015/M [anexo] art. 65 n.º 1 (vigor 1900-01-01). Extraordinary meeting on
requisition of at least 10 % of members in full rights (default rule). -/
def requisitionValid (membersFullRights requisitioners : Nat) : Bool :=
  decide (10 * requisitioners ≥ membersFullRights)

/-- Source: DLR 9/2015/M [anexo] art. 65 n.º 2 (vigor 1900-01-01). The meeting must take place within
30 days of receipt of the request. -/
def extraordinaryMeetingDeadline (received : Date) : Date := received.addDays 30

/-- Source: DLR 9/2015/M [anexo] art. 66 n.º 1 (vigor 1900-01-01). Notice of at least 15 days. -/
def noticeOk (convened meeting : Date) : Bool := decide (convened.toDays + 15 ≤ meeting.toDays)

/-- Source: DLR 9/2015/M [anexo] art. 66 n.º 4 (vigor 1900-01-01). The notice must state day, hour,
place and agenda. -/
def noticeContentOk (day hour place agenda : Bool) : Bool := day && hour && place && agenda

/-- Source: DLR 9/2015/M [anexo] art. 67 n.os 1–2 (vigor 1900-01-01). The assembly sits at the set
time with more than half of voting members present, or 30 minutes later with any number; an
extraordinary assembly requisitioned by members needs 3/4 of the requisitioners present. -/
def assemblyMaySit (voters present minutesLate : Nat) (requisitioned : Bool)
    (requisitioners requisitionersPresent : Nat) : Bool :=
  (decide (2 * present > voters) || decide (30 ≤ minutesLate)) &&
  (!requisitioned || decide (4 * requisitionersPresent ≥ 3 * requisitioners))

/-- To hold a requisitioned meeting within 30 days with 15 days' notice, the president must convene
it no later than day 15 after receipt. -/
theorem convene_by_day_15 (r c : Date)
    (h1 : noticeOk c (extraordinaryMeetingDeadline r) = true)
    (hr : (r.addDays 30).toDays = r.toDays + 30) :
    c.toDays ≤ r.toDays + 15 := by
  simp [noticeOk, extraordinaryMeetingDeadline, hr] at h1; omega

/-- A requisitioned meeting cannot sit if more than a quarter of the requisitioners stay away, even
after 30 minutes. -/
theorem requisitioners_block (v p m q : Nat) (hq : 4 * q < 3 * 20) :
    assemblyMaySit v p m true 20 q = false := by
  simp [assemblyMaySit]; omega

/-! ## Anexo arts. 76–77 — extinction -/

/-- Causes of art. 76 n.º 1. -/
inductive ExtinctionCause
  | assemblyResolution | termExpired | statutoryCause | allMembersGone | insolvency
  deriving DecidableEq, Repr

/-- Source: DLR 9/2015/M [anexo] art. 76 n.º 2 (vigor 1900-01-01). Grounds on which the Arbitral
Tribunal may extinguish; d) needs one year below the art. 58 minimum. -/
def tribunalMayExtinguish (purposeExhausted purposeMismatch illicitMeans noMeansNoHope : Bool)
    (monthsBelowMinimum : Nat) : Bool :=
  purposeExhausted || purposeMismatch || illicitMeans || noMeansNoHope ||
  decide (12 ≤ monthsBelowMinimum)

/-- Source: DLR 9/2015/M [anexo] art. 77 n.os 1, 2, 4 (vigor 1900-01-01) with art. 76 n.º 1 (vigor
1900-01-01). Date on which extinction is produced (or `none` if it is prevented): term/statutory
cause → only if the assembly does not extend or amend within 30 days of the due date; all members
gone → 30 days after publication of the notice if no obstacle is communicated; insolvency → the
declaration itself; assembly resolution → the resolution date. -/
def extinctionDate (c : ExtinctionCause) (event : Date) (rescued : Bool) : Option Date :=
  match c with
  | .termExpired | .statutoryCause => if rescued then none else some (event.addDays 30)
  | .allMembersGone => if rescued then none else some (event.addDays 30)
  | .insolvency => some event
  | .assemblyResolution => some event

/-- Insolvency and assembly resolution cannot be rescued by later action under art. 77. -/
theorem insolvency_unrescuable (e : Date) (r : Bool) :
    extinctionDate .insolvency e r = some e := rfl

/-! ## Anexo art. 86 — unions, federations, confederations -/

/-- Source: DLR 9/2015/M [anexo] art. 86 n.os 1–2 (vigor 2020-03-26). A union, federation or
confederation is an IPSS (under the association regime) only if it represents at least 3
institutions. -/
def federationIsIpss (institutionsRepresented : Nat) : Bool := decide (3 ≤ institutionsRepresented)

/-- Source: DLR 9/2015/M [anexo] art. 86 n.º 3 (vigor 2020-03-26). Annual duty to send the previous
year's report and accounts to the competent member of the Regional Government. -/
def federationReportDue (lastSentForYear currentYear : Nat) : Bool :=
  decide (lastSentForYear + 1 < currentYear)

end Law.Acts.DLR_9_2015_M.P007
