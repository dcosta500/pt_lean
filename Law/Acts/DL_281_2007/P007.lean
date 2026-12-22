import Law.Common

/-!
# DL 281/2007 — Cruz Vermelha Portuguesa (CVP): transitional regime and Statutes (batch 007)

## Articles formalized (all vigor 1900-01-01 in the DB)
* [decreto] art. 9 — transitional regime for the national organs and for delegations/núcleos, classified by
  the date of their last election.
* [anexo] (Statutes) arts. 3, 7, 8, 12, 21, 23, 24, 25, 26, 29, 32, 34, 37, 38, 39, 48 — member categories and
  quota thresholds, suspension/loss of membership, mandate length and re-appointment cap, quorum and majorities,
  convening thresholds and notice periods, holdover, hearing/communication deadlines, assembly membership.

## Modelling choices and readings
* Head counts are `Nat`; fractions are cleared: "maioria absoluta" of `n` is `2*v > n`; "maioria de dois terços"
  is `3*v ≥ 2*n`; "quatro quintos" is `5*v ≥ 4*n`; "mais de um terço" is `3*k > n`; "pelo menos um terço" is
  `3*k ≥ n`; "dois terços" (art. 48) is `3*k ≥ 2*n`; "mais de dois terços" (art. 29) is `3*k > 2*n`.
* Quotas are in cents; the minimum quota `q` is a parameter fixed by the general assembly every two years (art. 7).
* "Com, pelo menos, N dias de antecedência" is `notice.toDays + N ≤ meeting.toDays`.
* "Há menos de três anos" (decreto art. 9 n.º 2) is counted back from the entry into force `E` of the decree,
  which is a parameter (the DB carries no entry-into-force article for this act; publication is 2007-08-07).
  "Há mais de um ano" (art. 37) compares with the same calendar day one year later.
* Art. 21 n.º 3: the casting vote is read as breaking an exact half/half split of the members present.
  Whether members "representados" (n.º 2, written vote) count among the "membros presentes" for the voting
  majority is ambiguous; both readings are encoded and `dn_readings_differ` shows they diverge.
* Art. 29 n.os 2–3: the honorary president, when present, presides even in the meetings that n.º 2 gives to the
  Minister of National Defence (n.º 3 read as overriding n.º 2).
* Judgment calls ("serviços de carácter excepcional", "desprestigiem", "especial gravidade", force majeure,
  imputability of acts) are `Bool` inputs.

## Findings
* `transitional_none_if_three_years_by_date`: depends on the reading. Decreto art. 9 n.º 2 covers
  the delegations with elections «há menos de três anos» and n.º 3 those whose last elections took
  place «até ao termo do ano de 2003». If the three years are counted back, day by day, from an
  entry into force in or after 2007, a delegation elected in 2004 but three or more years before
  (for example on 2004-01-01) falls under neither number: its local organs not covered by n.º 1 d)
  get no transitional deadline and no duty to start the statutory procedures. If n.º 2 is read as
  the complement of n.º 3, with the cut at the end of 2003, there is no gap; n.º 1 d) supports
  this, since it puts the cut there («eleitas após o ano de 2003»). No other rule of the act deals
  with those delegations.

## Notes (not findings)
* Art. 3: the categories overlap — every grande benemérito also meets the benemérito test, and a benemérito by
  quota also meets the contribuinte test (`grande_implies_benemerito`, `benemerito_quota_implies_contribuinte`);
  `category` returns the highest one.
* Art. 8 n.º 4 i) (loss for non-payment after written notice) cannot bite on active/honorary members, whose quota
  is optional (art. 3 n.º 8) — `optional_quota_no_loss`.
* Convening thresholds differ by organ (≥ 1/3, > 1/3, 2/3, > 2/3); the conselho supremo needs more than two thirds
  of its members (`cs_threshold_stricter`). Drafting choices, not inconsistencies.
* Art. 23 n.º 4 lets the presidente nacional exonerate "qualquer dos membros da direcção nacional" whereas n.º 2
  speaks only of vice-presidents and vogais; left as written.
* Art. 29 n.º 7 speaks only of the nomination case (art. 28 a)); exoneration without consensus is left to art. 14.

## Left out
The purely organisational parts (composition lists, competences of art. 25 n.º 1 a)–f), h) and of
art. 38 n.º 1 a)–c), e)), which carry no decidable condition beyond what is encoded.
-/

namespace Law.Acts.DL_281_2007.P007

open Law

/-! ## Decreto art. 9 — transitional regime -/

/-- Classes of delegations/núcleos by date of the last election. -/
inductive TransitionalClass
  | recentLessThan3Years  -- n.º 2: deadline of 12 months
  | upTo2003               -- n.os 3–4: start procedures at entry into force, stay in office meanwhile
  | none                   -- neither number applies
  deriving DecidableEq, Repr

/-- The date three years before `e` (same calendar day). -/
def threeYearsBefore (e : Date) : Date := ⟨e.y - 3, e.m, e.d⟩

/-- Source: DL 281/2007 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Election «há menos de três anos» before entry into force `e`. -/
def electedLessThan3Years (e election : Date) : Bool :=
  decide (threeYearsBefore e < election) && decide (election ≤ e)

/-- Source: DL 281/2007 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Last election «até ao termo do ano de 2003». -/
def electedUpTo2003 (election : Date) : Bool := decide (election ≤ ⟨2003, 12, 31⟩)

/-- Source: DL 281/2007 [decreto] art. 9 n.º 1 d) (vigor 1900-01-01). Local direction elected after 2003 stays in office until new elections. -/
def localDirectionStays (election : Date) : Bool := decide (⟨2003, 12, 31⟩ < election)

/-- Source: DL 281/2007 [decreto] art. 9 n.os 2-3 (vigor 1900-01-01). Classifies a delegation by its last election. -/
def classify (e election : Date) : TransitionalClass :=
  if electedUpTo2003 election then .upTo2003
  else if electedLessThan3Years e election then .recentLessThan3Years
  else .none

/-- Source: DL 281/2007 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Months allowed (≤ 12 after entry into force) for local organs not in n.º 1 d). -/
def recentDeadlineMonths : Nat := 12

/-- Source: DL 281/2007 [decreto] art. 9 n.º 2 (vigor 1900-01-01). Compliance `m` months after entry into force is timely. -/
def recentCompliantInTime (monthsAfterEntry : Nat) : Bool := monthsAfterEntry ≤ recentDeadlineMonths

/-- Source: DL 281/2007 [decreto] art. 9 n.º 1 (vigor 1900-01-01) and n.º 4. National organs (a)–(c) stay until new
elections; local organs of the ≤ 2003 class stay until the new holders are designated. -/
def nationalOrganStays (newElectionHeld : Bool) : Bool := !newElectionHeld

/-- Source: DL 281/2007 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Organs of the ≤ 2003 class remain until designation concluded. -/
def oldLocalOrganStays (election : Date) (designationConcluded : Bool) : Bool :=
  electedUpTo2003 election && !designationConcluded

private theorem lt_def (a b : Date) : (a < b) = (a.key < b.key) := rfl
private theorem le_def (a b : Date) : (a ≤ b) = (a.key ≤ b.key) := rfl

/-- n.º 1 d) and n.º 3 split the elections exactly at the end of 2003: no date is in both or neither. -/
theorem stays_xor_upTo2003 (d : Date) : localDirectionStays d = !electedUpTo2003 d := by
  unfold localDirectionStays electedUpTo2003
  by_cases h : (⟨2003, 12, 31⟩ : Date) < d
  · have : ¬ d ≤ ⟨2003, 12, 31⟩ := by
      rw [lt_def] at h; rw [le_def]; simp only [Date.key] at *; omega
    simp [h, this]
  · have : d ≤ ⟨2003, 12, 31⟩ := by
      rw [lt_def] at h; rw [le_def]; simp only [Date.key] at *; omega
    simp [h, this]

/-- For any entry into force in 2007 or later, an election on 2004-01-01 falls under neither n.º 2
nor n.º 3, if the three years of n.º 2 are counted back from the entry into force. If n.º 2 covers
every election after 2003, there is no gap. -/
theorem transitional_none_if_three_years_by_date (e : Date) (h : 2007 ≤ e.y)
    (hm : 1 ≤ e.m) (hd : 1 ≤ e.d) :
    classify e ⟨2004, 1, 1⟩ = .none := by
  unfold classify electedUpTo2003 electedLessThan3Years threeYearsBefore
  have h1 : ¬ (⟨2004, 1, 1⟩ : Date) ≤ ⟨2003, 12, 31⟩ := by decide
  have h2 : ¬ (⟨e.y - 3, e.m, e.d⟩ : Date) < ⟨2004, 1, 1⟩ := by
    rw [lt_def]; simp only [Date.key]; omega
  simp [h1, h2]

/-! ## Statutes art. 3 and 7 — member categories and minimum quota -/

inductive Category
  | active | contributor | benefactor | greatBenefactor | honorary | noCategory
  deriving DecidableEq, Repr

/-- Source: DL 281/2007 [anexo] art. 3 n.º 3 (vigor 1900-01-01). Contributor: quota not below the minimum `q`. -/
def isContributor (q quota : Cents) : Bool := decide (q ≤ quota)

/-- Source: DL 281/2007 [anexo] art. 3 n.º 4 (vigor 1900-01-01). Benefactor: quota ≥ 500·q or gift/legacy ≥ 25 000·q. -/
def isBenefactor (q quota gift : Cents) : Bool := decide (500 * q ≤ quota) || decide (25000 * q ≤ gift)

/-- Source: DL 281/2007 [anexo] art. 3 n.º 5 (vigor 1900-01-01). Great benefactor: quota ≥ 1000·q or gift/legacy ≥ 50 000·q. -/
def isGreatBenefactor (q quota gift : Cents) : Bool := decide (1000 * q ≤ quota) || decide (50000 * q ≤ gift)

/-- Source: DL 281/2007 [anexo] art. 3 n.os 1-7 (vigor 1900-01-01). Highest category met. Honorary status needs
exceptional services and attribution by the direcção nacional after hearing the conselho supremo (n.º 7). -/
def category (q quota gift : Cents) (volunteer exceptionalServices dnAttributedAfterCS : Bool) : Category :=
  if exceptionalServices && dnAttributedAfterCS then .honorary
  else if isGreatBenefactor q quota gift then .greatBenefactor
  else if isBenefactor q quota gift then .benefactor
  else if isContributor q quota then .contributor
  else if volunteer then .active
  else .noCategory

/-- Source: DL 281/2007 [anexo] art. 3 n.º 8 (vigor 1900-01-01). Quota is optional for active and honorary members. -/
def quotaDue : Category → Bool
  | .active | .honorary | .noCategory => false
  | _ => true

/-- Source: DL 281/2007 [anexo] art. 7 (vigor 1900-01-01). The minimum quota fixed in year `y` is next fixed in `y + 2`. -/
def nextQuotaFixingYear (y : Nat) : Nat := y + 2

theorem grande_implies_benemerito (q quota gift : Cents) (hq : 0 ≤ q) :
    isGreatBenefactor q quota gift = true → isBenefactor q quota gift = true := by
  unfold isGreatBenefactor isBenefactor
  unfold Cents at *
  simp only [Bool.or_eq_true, decide_eq_true_eq]
  intro h; rcases h with h | h
  · left; omega
  · right; omega

theorem benemerito_quota_implies_contribuinte (q quota : Cents) (hq : 0 ≤ q) :
    500 * q ≤ quota → isContributor q quota = true := by
  unfold isContributor; unfold Cents at *; simp only [decide_eq_true_eq]; intro h; omega

/-! ## Statutes art. 8 — suspension and loss of membership -/

/-- Source: DL 281/2007 [anexo] art. 8 n.os 1-3 (vigor 1900-01-01). Suspension: on written, reasoned request or by
reasoned decision of the direcção nacional after hearing the regional delegate; never longer than one year (12 months). -/
def suspensionValid (writtenReasonedRequest dnReasonedDecision heardRegionalDelegate : Bool)
    (months : Nat) : Bool :=
  (writtenReasonedRequest || (dnReasonedDecision && heardRegionalDelegate)) && decide (months ≤ 12)

inductive LossCause
  | writtenRenunciation | deathOrExtinction | breachOfCommitments | refusalOfDirectives
  | unauthorisedDisclosure | breachOfStatutes | disrespectOfOrgans | discreditingActs
  | nonPaymentAfterWrittenNotice
  deriving DecidableEq, Repr

/-- Source: DL 281/2007 [anexo] art. 8 n.os 4-5 (vigor 1900-01-01). Loss requires a listed cause and a reasoned
deliberation of the direcção nacional; non-payment (i)) counts only if a quota was due (art. 3 n.º 8) and the
member was notified in writing. -/
def lossValid (cat : Category) (cause : LossCause) (writtenNotice dnReasonedDeliberation : Bool) : Bool :=
  dnReasonedDeliberation &&
    match cause with
    | .nonPaymentAfterWrittenNotice => quotaDue cat && writtenNotice
    | _ => true

/-- Source: DL 281/2007 [anexo] art. 8 n.º 6 (vigor 1900-01-01). Members of the appeal committee. -/
def appealCommittee : List String :=
  ["presidente da assembleia geral", "delegado regional respectivo", "responsável pelo departamento jurídico e de contencioso"]

theorem optional_quota_no_loss (n : Bool) (d : Bool) :
    lossValid .active .nonPaymentAfterWrittenNotice n d = false ∧
    lossValid .honorary .nonPaymentAfterWrittenNotice n d = false := by
  cases d <;> simp [lossValid, quotaDue]

/-! ## Statutes arts. 12 and 34 — mandates and holdover -/

/-- Source: DL 281/2007 [anexo] art. 12 n.º 1 (vigor 1900-01-01); also art. 34 n.º 1 for regional and local organs. Mandate in years. -/
def mandateYears : Nat := 4

/-- Source: DL 281/2007 [anexo] art. 34 n.º 1 (vigor 1900-01-01). Regional and local mandate in years. -/
def localMandateYears : Nat := 4

/-- Source: DL 281/2007 [anexo] art. 12 n.º 2 (vigor 1900-01-01). The presidente nacional may be re-appointed while
fewer than three successive mandates have been served. -/
def presidentMayBeReappointed (successiveMandatesServed : Nat) : Bool := successiveMandatesServed < 3

/-- Source: DL 281/2007 [anexo] art. 12 n.º 3 (vigor 1900-01-01); same rule in art. 34 n.º 2. Holdover until a substitute is designated, save force majeure. -/
def remainsInOffice (mandateEndedOrResigned substituteDesignated forceMajeure : Bool) : Bool :=
  !mandateEndedOrResigned || (!substituteDesignated && !forceMajeure)

/-- Source: DL 281/2007 [anexo] art. 34 n.º 2 (vigor 1900-01-01). Holdover of regional and local office-holders. -/
def localRemainsInOffice (ended substitute forceMajeure : Bool) : Bool :=
  remainsInOffice ended substitute forceMajeure

/-- At most three successive mandates, i.e. twelve consecutive years. -/
theorem president_max_years (n : Nat) (h : n ≤ 2) :
    presidentMayBeReappointed n = true ∧ presidentMayBeReappointed (n + 1 + (2 - n)) = false ∧
    3 * mandateYears = 12 := by
  refine ⟨?_, ?_, rfl⟩ <;> simp [presidentMayBeReappointed] <;> omega

/-! ## Statutes art. 21 — direcção nacional meetings -/

/-- Source: DL 281/2007 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Extraordinary meeting: by the presidente nacional or more than a third of members. -/
def dnExtraordinary (members requesters : Nat) (byPresident : Bool) : Bool :=
  byPresident || decide (3 * requesters > members)

/-- Source: DL 281/2007 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Quorum: majority of members present or represented. -/
def dnQuorum (members present represented : Nat) : Bool := decide (2 * (present + represented) > members)

/-- Source: DL 281/2007 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Deliberation: majority of `voters`, casting vote of the president on an exact half split. -/
def dnPasses (voters yes : Nat) (presidentInFavour : Bool) : Bool :=
  decide (2 * yes > voters) || (decide (2 * yes = voters) && presidentInFavour)

/-- Source: DL 281/2007 [anexo] art. 21 n.os 2-3 (vigor 1900-01-01). Literal reading: only physically present members are the base. -/
def dnPassesLiteral (members present represented yesPresent yesRepr : Nat) (pres : Bool) : Bool :=
  dnQuorum members present represented && dnPasses present yesPresent pres && decide (yesRepr ≤ represented)

/-- Source: DL 281/2007 [anexo] art. 21 n.os 2-3 (vigor 1900-01-01). Inclusive reading: represented members vote by their written votes. -/
def dnPassesInclusive (members present represented yesPresent yesRepr : Nat) (pres : Bool) : Bool :=
  dnQuorum members present represented && dnPasses (present + represented) (yesPresent + yesRepr) pres

/-- 9 members, 1 present (in favour), 4 represented (against): passes literally, fails inclusively. -/
theorem dn_readings_differ :
    dnPassesLiteral 9 1 4 1 0 false = true ∧ dnPassesInclusive 9 1 4 1 0 false = false := by decide

/-! ## Statutes art. 23 — suspension and exoneration in the direcção nacional -/

/-- Source: DL 281/2007 [anexo] art. 23 n.º 3 (vigor 1900-01-01). Suspension of a vice-president or vogal: reasoned
decision and one of the listed acts (a)–(g) imputable. -/
def vpSuspensionValid (isVPorVogal reasoned listedActImputable : Bool) : Bool :=
  isVPorVogal && reasoned && listedActImputable

/-- Source: DL 281/2007 [anexo] art. 23 n.º 4 (vigor 1900-01-01). Immediate exoneration: listed act, special gravity,
and damage hard to repair occurred or expected. -/
def immediateExoneration (listedAct specialGravity irreparableDamage : Bool) : Bool :=
  listedAct && specialGravity && irreparableDamage

/-- Source: DL 281/2007 [anexo] art. 23 n.º 5 (vigor 1900-01-01). Hearing of the conselho supremo within 60 days of the suspension (or exoneration). -/
def csHearingTimely (measure hearing : Date) : Bool := decide (hearing.toDays ≤ measure.toDays + 60)

/-! ## Statutes arts. 24-26 — assembleia geral -/

/-- Source: DL 281/2007 [anexo] art. 24 n.º 2 (vigor 1900-01-01). AG president elected/exonerated by absolute majority of all members. -/
def agPresidentElected (members votes : Nat) : Bool := decide (2 * votes > members)

/-- Source: DL 281/2007 [anexo] art. 24 n.os 3-4 (vigor 1900-01-01). A non-member may be elected if natural person, proposed by
an AG member and sworn; the election takes effect on confirmation by the presidente nacional. -/
def agPresidentNonMemberEffective (naturalPerson proposedByAGMember sworn elected confirmed : Bool) : Bool :=
  naturalPerson && proposedByAGMember && sworn && elected && confirmed

inductive AGOfficer | president | firstSecretary | secondSecretary deriving DecidableEq, Repr

/-- Source: DL 281/2007 [anexo] art. 24 n.º 6 (vigor 1900-01-01). Who presides when the president is absent or impeded. -/
def agPresiding (presidentAvailable : Bool) : AGOfficer :=
  if presidentAvailable then .president else .firstSecretary

inductive AGDecision
  | statuteAmendment | censure | dissolutionProposal | other
  deriving DecidableEq, Repr

/-- Source: DL 281/2007 [anexo] art. 25 n.º 2 (vigor 1900-01-01). Statute amendments: two thirds; censure and dissolution: four fifths of all members. -/
def agApproved (d : AGDecision) (members yes present : Nat) : Bool :=
  match d with
  | .statuteAmendment => decide (3 * yes ≥ 2 * members)
  | .censure | .dissolutionProposal => decide (5 * yes ≥ 4 * members)
  | .other => decide (2 * yes > present)

/-- Source: DL 281/2007 [anexo] art. 25 n.º 3 (vigor 1900-01-01). Censure communicated to the conselho supremo within 15 days. -/
def censureCommunicatedInTime (approval comm : Date) : Bool := decide (comm.toDays ≤ approval.toDays + 15)

/-- Source: DL 281/2007 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Extraordinary AG: by its president, the presidente nacional, or at least a third of members. -/
def agExtraordinary (members requesters : Nat) (byAGPresident byNationalPresident : Bool) : Bool :=
  byAGPresident || byNationalPresident || decide (3 * requesters ≥ members)

/-- Source: DL 281/2007 [anexo] art. 26 n.º 2 (vigor 1900-01-01). Notice in two large-circulation newspapers at least 15 days ahead. -/
def agNoticeOk (newspapers : Nat) (notice meeting : Date) : Bool :=
  decide (2 ≤ newspapers) && decide (notice.toDays + 15 ≤ meeting.toDays)

/-! ## Statutes art. 29 — conselho supremo -/

/-- Source: DL 281/2007 [anexo] art. 29 n.º 1 (vigor 1900-01-01). Extraordinary meeting: minister, presidente nacional, or more than two thirds of members. -/
def csExtraordinary (members requesters : Nat) (byMinister byPresident : Bool) : Bool :=
  byMinister || byPresident || decide (3 * requesters > 2 * members)

inductive CSChair | honoraryPresident | defenceMinister | nationalPresident deriving DecidableEq, Repr

/-- Source: DL 281/2007 [anexo] art. 29 n.os 2-3 (vigor 1900-01-01). Chair: honorary president if present; else the
Minister of National Defence for art. 28 a)/b) business; else the presidente nacional. -/
def csChair (honoraryPresent art28ab : Bool) : CSChair :=
  if honoraryPresent then .honoraryPresident
  else if art28ab then .defenceMinister else .nationalPresident

/-- Source: DL 281/2007 [anexo] art. 29 n.º 5 (vigor 1900-01-01). President and vice-presidents have no seat in art. 14 meetings. -/
def csSeat (isPresidentOrVP art14Meeting : Bool) : Bool := !(isPresidentOrVP && art14Meeting)

/-- Source: DL 281/2007 [anexo] art. 29 n.os 6-7 (vigor 1900-01-01). After three consecutive meetings without consensus,
held within five working days, the choice follows art. 14. -/
def csFallbackToArt14 (meetingsWithoutConsensus workingDayOfThird : Nat) : Bool :=
  decide (3 ≤ meetingsWithoutConsensus) && decide (workingDayOfThird ≤ 5)

/-- Source: DL 281/2007 [anexo] art. 29 n.º 8 (vigor 1900-01-01). Registered letter at least 15 days ahead. -/
def csNoticeOk (registeredLetter : Bool) (notice meeting : Date) : Bool :=
  registeredLetter && decide (notice.toDays + 15 ≤ meeting.toDays)

/-- Convening by members: the conselho supremo threshold is strictly stricter than the AG one. -/
theorem cs_threshold_stricter (members k : Nat) :
    csExtraordinary members k false false = true → agExtraordinary members k false false = true := by
  simp [csExtraordinary, agExtraordinary]; omega

/-! ## Statutes art. 32 — conselho fiscal -/

/-- Source: DL 281/2007 [anexo] art. 32 n.º 1 (vigor 1900-01-01). Extraordinary meeting: its president, presidente nacional or direcção nacional. -/
def cfExtraordinary (byCFPresident byNationalPresident byDN : Bool) : Bool :=
  byCFPresident || byNationalPresident || byDN

/-- Source: DL 281/2007 [anexo] art. 32 n.º 2 (vigor 1900-01-01). Written notice at least eight days ahead. -/
def cfNoticeOk (written : Bool) (notice meeting : Date) : Bool :=
  written && decide (notice.toDays + 8 ≤ meeting.toDays)

/-! ## Statutes arts. 37-39 — assembleia da delegação local -/

/-- Source: DL 281/2007 [anexo] art. 37 n.os 1-2 (vigor 1900-01-01). Member of the local assembly: membership for more
than one year, enrolled in the delegation, and (contributors only) quotas up to date. -/
def localAssemblyMember (granted today : Date) (enrolled : Bool) (cat : Category) (quotasUpToDate : Bool) : Bool :=
  decide ((⟨granted.y + 1, granted.m, granted.d⟩ : Date) < today) && enrolled &&
    (cat != .contributor || quotasUpToDate)

/-- Source: DL 281/2007 [anexo] art. 38 n.º 2 (vigor 1900-01-01). Censure of the local direction: four fifths of all members. -/
def localCensureApproved (members yes : Nat) : Bool := decide (5 * yes ≥ 4 * members)

/-- Source: DL 281/2007 [anexo] art. 39 n.º 1 (vigor 1900-01-01). Extraordinary meeting: more than a third of members, delegation president or curators. -/
def localExtraordinary (members requesters : Nat) (byPresident byCurators : Bool) : Bool :=
  byPresident || byCurators || decide (3 * requesters > members)

/-- Source: DL 281/2007 [anexo] art. 39 n.º 3 (vigor 1900-01-01). Notice in two large-circulation newspapers at least 15 days ahead. -/
def localNoticeOk (newspapers : Nat) (notice meeting : Date) : Bool := agNoticeOk newspapers notice meeting

/-! ## Statutes art. 48 — conselho de curadores da delegação local -/

/-- Source: DL 281/2007 [anexo] art. 48 n.º 1 (vigor 1900-01-01). Extraordinary meeting: its president, presidente nacional,
delegation president, or two thirds of members. -/
def curatorsExtraordinary (members requesters : Nat) (byChair byNational byDelegation : Bool) : Bool :=
  byChair || byNational || byDelegation || decide (3 * requesters ≥ 2 * members)

/-- Source: DL 281/2007 [anexo] art. 48 n.º 4 (vigor 1900-01-01). Delegation president has no seat when convened under art. 45 n.os 1 and 3. -/
def curatorsSeat (isDelegationPresident art45n1or3 : Bool) : Bool := !(isDelegationPresident && art45n1or3)

/-- A local assembly member joined on 2020-03-01 qualifies on 2021-03-02 but not on 2021-03-01. -/
example : localAssemblyMember ⟨2020, 3, 1⟩ ⟨2021, 3, 2⟩ true .active false = true ∧
    localAssemblyMember ⟨2020, 3, 1⟩ ⟨2021, 3, 1⟩ true .active false = false := by decide

end Law.Acts.DL_281_2007.P007
