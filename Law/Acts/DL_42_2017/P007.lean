import Law.Common

/-!
# DL 42/2017 — seed marketing, varieties catalogue (CNV) and certification, batch 007

## Articles formalized (all [decreto])
2 (definitions: what counts as «comercialização», recognition of excluded supplies, generation limit of semente
base, parent categories of certified seed), 11 (10-year admission to the CNV, 5-year renewals, 2-year request
deadline, effect pending decision), 12 (exclusion grounds, deferral of up to 3 years except d) / e)),
20 (record and sample retention for standard horticultural seed), 21 (licence application deadlines, renewal
window, campaign validity, grant and cancellation), 26 (field registration deadlines), 28 (who inspects which
fields, 5 % supervisory inspections), 30 (30 % reserve of pre-base seed), 33 (sampling: who, 5 % supervision,
automatic-sampling exception, subsamples, closed packaging), 34 (laboratory qualifications, in-house labs,
5 % supervision, annulment), 40 (lots fall into reserve after 12 / 18 / 36 / 24 months, re-test of germination),
43 (seed mixtures), 53 (allocation of contraordenação competence), 56 (60 % of VAU fees to the services).

## Modelling choices and readings
* Percentages in milli-percent (`Law.Rate`, 5 % = 5000); "pelo menos 5 %" of a count is the ceiling of 5 % of it.
  Quantities of seed are a natural number in an unstated unit (only ratios matter).
* Judgment facts ("meios adequados", "casos devidamente justificados", RT conditions met, germination minimum of
  the RT) are inputs.
* Art. 11 n.º 1: term = 31 December of the 10th calendar year after the year of inscription. Renewals add
  5 calendar years to the current term.
* Art. 11 n.º 3 says the request must be made "até dois anos antes do termo do prazo a que se refere o número
  anterior"; n.º 2 only speaks of the 5-year renewal periods. Read literally, the first renewal (end of the
  n.º 1 period) would have no deadline. We read it as the term of the admission currently running (initial or
  renewed); since n.º 5 keeps the inscription effective until the decision, the literal gap removes nothing
  enforceable, so it is a note, not a finding. The deadline is 31 December two years before the term's year.
* Art. 11 n.º 4: conservation varieties "dispensadas do disposto no n.º 2". Main reading: dispensed from the
  request condition, i.e. renewed without a request (`renewable`). The alternative literal reading (no renewal
  at all, so the admission would lapse after the n.º 1 period) is `renewableNoRenewalReading`;
  `conservation_readings_differ` shows where they part.
* Art. 12 n.º 2: "exceto nos casos em que a exclusão se fundamente nas alíneas d) e e)": read as "d) or e)";
  an exclusion that rests on several grounds, one of them d) or e), cannot be deferred.
* Art. 21 n.º 2: "60 dias antes da data prevista" read as start date − application date ≥ 60 days.
* Art. 40 n.º 1: the period counts from the closing of the packages or the sampling (one reference date, input).
  A lot is in reserve once the reference date plus the months is reached (`addMonths`, end-of-month clamp).
  Overlaps: a mixture in small EU packages falls under both a) "misturas" (12) and c) (24); we apply the
  specific c). A horticultural mixture falls under a) "misturas" (12) and b) (18 / 36); the text does not settle
  it; we apply b) and `horticultural_mixture_readings_differ` shows the gap (note, not a finding: art. 43 /
  the RT may settle it, and a shorter period only triggers an earlier re-test).
* Art. 53: only the allocation the text gives (by the alínea of art. 51 and by whether the lots were placed on
  the market); the contents of art. 51 are not modelled. Both n.º 1 and n.º 2 can apply to the same case
  (`competence_overlap`); n.º 2 is read as the special rule (note).
* Art. 56: only the 60 % share in n.º 3 a) is computed; amounts of fees and subsidy are left to portarias.

## Findings
None.

## Left out
Art. 2 definitions with no decidable content (they are used as enumerations here); art. 28 n.º 1 / 5 / 6 and
art. 33 n.º 1 / 5 (methods by reference to OCDE / ISTA / RT); art. 34 n.º 2 / 7; art. 56 n.º 2 / 4 / 5.
-/

namespace Law.Acts.DL_42_2017.P007

open Law

/-! ## Art. 2 — definitions -/

/-- Kinds of transfer of seed to third parties (art. 2 n.º 1 f)). -/
inductive Supply where
  /-- f) i) supply to official institutions for tests and experimentation -/
  | officialTrials
  /-- f) ii) supply to seed conditioners for processing -/
  | toConditioner
  /-- f) iii) supply to farmers for industrial production or to agricultor-multiplicadores -/
  | toFarmerOrMultiplier
  /-- any other sale, offer, cession or transfer -/
  | other
  deriving DecidableEq, Repr

/-- Source: DL 42/2017 [decreto] art. 2 n.º 1 f) (vigor 1900-01-01). A transfer is «comercialização» unless it is
one of the excluded non-commercial supplies; ii) and iii) only if the recipient acquires no rights (on the seed,
and for iii) also on the harvest) and the supply is recognised by despacho (n.º 2). -/
def isComercializacao (s : Supply) (forCommercialExploitation recipientAcquiresRights
    recognisedByDespacho : Bool) : Bool :=
  match s with
  | .officialTrials => false
  | .toConditioner | .toFarmerOrMultiplier =>
      forCommercialExploitation && (recipientAcquiresRights || !recognisedByDespacho)
  | .other => forCommercialExploitation

/-- Source: DL 42/2017 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Without the director-general's despacho a
supply under f) ii) / iii) for commercial exploitation stays «comercialização». -/
theorem unrecognised_supply_is_marketing (s : Supply) (h : s = .toConditioner ∨ s = .toFarmerOrMultiplier)
    (r : Bool) : isComercializacao s true r false = true := by
  rcases h with h | h <;> subst h <;> cases r <;> rfl

/-- Source: DL 42/2017 [decreto] art. 2 n.º 1 q) (vigor 1900-01-01). Semente base comes at most from the 3rd
generation of pre-base seed, unless the obtentor defined another generation in the approved maintenance method. -/
def baseGenerationOk (preBaseGeneration : Nat) (obtentorDefined : Option Nat) : Bool :=
  match obtentorDefined with
  | some g => preBaseGeneration ≤ g
  | none => preBaseGeneration ≤ 3

/-- Seed categories (art. 2 n.º 1 o)–x)). -/
inductive Category where
  | breeder | preBase | base | certified | certified1 | certified2 | commercial | standard
  deriving DecidableEq, Repr

/-- Source: DL 42/2017 [decreto] art. 2 n.º 1 s) t) u) (vigor 1900-01-01). Admissible parent category of
certified seed: certified / C1 from base or pre-base; C2 from C1, base or pre-base. -/
def admissibleParent : Category → Category → Bool
  | .certified, p | .certified1, p => p == .base || p == .preBase
  | .certified2, p => p == .certified1 || p == .base || p == .preBase
  | _, _ => true

theorem c2_not_from_c2 : admissibleParent .certified2 .certified2 = false := rfl

/-! ## Art. 11 — duration and renewal of the admission -/

/-- Source: DL 42/2017 [decreto] art. 11 n.º 1 (vigor 1900-01-01). End of the initial admission: 31 December of the
10th calendar year after the year of inscription. -/
def initialTerm (inscription : Date) : Date := ⟨inscription.y + 10, 12, 31⟩

/-- Source: DL 42/2017 [decreto] art. 11 n.º 2 (vigor 1900-01-01). A renewal extends the term by five years. -/
def renewedTerm (term : Date) : Date := ⟨term.y + 5, 12, 31⟩

/-- Source: DL 42/2017 [decreto] art. 11 n.º 3 (vigor 1900-01-01). Last day to request renewal: 31 December two
years before the current term (reading: term of the admission running, initial or renewed). -/
def renewalDeadline (term : Date) : Date := ⟨term.y - 2, 12, 31⟩

/-- Source: DL 42/2017 [decreto] art. 11 n.º 2, n.º 3, n.º 4 (vigor 1900-01-01). Renewal is available if the
proposing entity requested it in time; conservation varieties are dispensed from the request (main reading). -/
def renewable (conservation requested : Bool) (requestDate : Date) (term : Date) : Bool :=
  conservation || (requested && decide (requestDate ≤ renewalDeadline term))

/-- Source: DL 42/2017 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Alternative literal reading: conservation
varieties are excluded from renewal altogether. -/
def renewableNoRenewalReading (conservation requested : Bool) (requestDate term : Date) : Bool :=
  !conservation && requested && decide (requestDate ≤ renewalDeadline term)

theorem conservation_readings_differ (r : Bool) (d t : Date) :
    renewable true r d t ≠ renewableNoRenewalReading true r d t := by
  simp [renewable, renewableNoRenewalReading]

/-- Source: DL 42/2017 [decreto] art. 11 n.º 1, n.º 5 (vigor 1900-01-01). The inscription is effective on `t` if the
term has not passed, or a renewal request is pending decision. -/
def effective (term t : Date) (renewalPending : Bool) : Bool :=
  decide (t ≤ term) || renewalPending

/-- Inscription in 2017: initial term 2027-12-31, request by 2025-12-31. -/
example : initialTerm ⟨2017, 6, 1⟩ = ⟨2027, 12, 31⟩ ∧ renewalDeadline ⟨2027, 12, 31⟩ = ⟨2025, 12, 31⟩ :=
  ⟨rfl, rfl⟩

/-- The renewal deadline always precedes the term it refers to (for terms after year 2). -/
theorem deadline_before_term (y : Nat) (h : 2 ≤ y) : renewalDeadline ⟨y, 12, 31⟩ < ⟨y, 12, 31⟩ := by
  show (y - 2) * 10000 + 12 * 100 + 31 < y * 10000 + 12 * 100 + 31
  omega

/-! ## Art. 12 — exclusion of varieties -/

/-- Grounds of exclusion, art. 12 n.º 1 a)–g). -/
structure ExclusionGrounds where
  notDUS : Bool            -- a) no longer distinct, sufficiently homogeneous and stable
  noMaintenance : Bool     -- b)
  falseInformation : Bool  -- c)
  phytosanitaryHarm : Bool -- d)
  healthEnvRisk : Bool     -- e) (incl. public interest)
  applicantRequest : Bool  -- f) written request
  feesUnpaid : Bool        -- g) fees of art. 56 n.º 1

/-- Source: DL 42/2017 [decreto] art. 12 n.º 1 (vigor 1900-01-01). A variety is excluded when any ground holds. -/
def excluded (g : ExclusionGrounds) : Bool :=
  g.notDUS || g.noMaintenance || g.falseInformation || g.phytosanitaryHarm || g.healthEnvRisk ||
  g.applicantRequest || g.feesUnpaid

/-- Source: DL 42/2017 [decreto] art. 12 n.º 2 (vigor 1900-01-01). DGAV may defer the exclusion's effect for at most
three years to exhaust seed produced and certified nationally, except when it rests on d) or e). -/
def deferralAllowed (g : ExclusionGrounds) (deferralMonths : Nat) : Bool :=
  excluded g && deferralMonths ≤ 36 && !(g.phytosanitaryHarm || g.healthEnvRisk)

theorem no_deferral_on_health (g : ExclusionGrounds) (m : Nat)
    (h : g.phytosanitaryHarm = true ∨ g.healthEnvRisk = true) : deferralAllowed g m = false := by
  rcases h with h | h <;> simp [deferralAllowed, h]

/-! ## Art. 20 — standard horticultural seed -/

/-- Source: DL 42/2017 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Duties of the producer / conditioner responsible
for labelling standard horticultural seed: inform DGAV of start and end; keep the lot register ≥ 3 years; if the
labeller is the producer, keep reference samples of varieties without maintenance selection ≥ 2 years; keep
samples of each lot for marketing ≥ 2 years. Periods in months. -/
def art20Compliant (informedDGAV : Bool) (registerMonths : Nat) (labellerIsProducer : Bool)
    (refSampleMonths lotSampleMonths : Nat) : Bool :=
  informedDGAV && registerMonths ≥ 36 && (!labellerIsProducer || refSampleMonths ≥ 24) && lotSampleMonths ≥ 24

/-! ## Art. 21 — producer and conditioner licences -/

/-- Source: DL 42/2017 [decreto] art. 21 n.º 2 (vigor 1900-01-01). A new licence request must reach DGAV 60 days
before the planned start; a renewal request between 1 May and 30 June. -/
def applicationInTime (renewal : Bool) (filed plannedStart : Date) : Bool :=
  if renewal then decide (⟨filed.y, 5, 1⟩ ≤ filed) && decide (filed ≤ ⟨filed.y, 6, 30⟩)
  else decide (filed.toDays + 60 ≤ plannedStart.toDays)

/-- Source: DL 42/2017 [decreto] art. 21 n.º 5 (vigor 1900-01-01). A licence is valid for the agricultural campaign
from 1 July to 30 June of the following year; `campaignStartYear` is the year of the 1 July. -/
def licenceValidOn (campaignStartYear : Nat) (t : Date) : Bool :=
  decide (⟨campaignStartYear, 7, 1⟩ ≤ t) && decide (t ≤ ⟨campaignStartYear + 1, 6, 30⟩)

/-- Source: DL 42/2017 [decreto] art. 21 n.º 3, n.º 6 (vigor 1900-01-01). Licence granted / kept only if the
requirements of arts. 19 and 20 and the formalities are met and the fee paid; cancelled otherwise. -/
def licenceGranted (meetsArts19_20 formalitiesOk feePaid : Bool) : Bool :=
  meetsArts19_20 && formalitiesOk && feePaid

/-- Source: DL 42/2017 [decreto] art. 21 n.º 7 (vigor 1900-01-01). After cancellation, seed from fields registered
before the cancellation can still be certified if it meets all requirements. -/
def certifiableAfterCancellation (fieldRegistered cancellation : Date) (meetsRequirements : Bool) : Bool :=
  decide (fieldRegistered < cancellation) && meetsRequirements

/-- Every timely renewal request falls inside the campaign of the licence being renewed (no gap). -/
theorem renewal_window_inside_expiring_campaign (filed d : Date) (hy : 1 ≤ filed.y)
    (h : applicationInTime true filed d = true) : licenceValidOn (filed.y - 1) filed = true := by
  obtain ⟨y, m, dd⟩ := filed
  simp only [applicationInTime, licenceValidOn, if_true, Bool.and_eq_true, decide_eq_true_eq] at *
  obtain ⟨h1, h2⟩ := h
  have e1 : (y * 10000 + 5 * 100 + 1 ≤ y * 10000 + m * 100 + dd) := h1
  have e2 : (y * 10000 + m * 100 + dd ≤ y * 10000 + 6 * 100 + 30) := h2
  refine ⟨?_, ?_⟩
  · show (y - 1) * 10000 + 7 * 100 + 1 ≤ y * 10000 + m * 100 + dd
    omega
  · show y * 10000 + m * 100 + dd ≤ (y - 1 + 1) * 10000 + 6 * 100 + 30
    omega

/-! ## Art. 26 — registration of multiplication fields -/

inductive Season where | autumnWinter | springSummer deriving DecidableEq, Repr

/-- Source: DL 42/2017 [decreto] art. 26 n.º 1, n.º 4 (vigor 1900-01-01). Fields are registered by 31 January
(autumn-winter crops) or 15 May (spring-summer crops) of the year; non-conforming registrations are refused. -/
def fieldRegistrationAccepted (s : Season) (filed : Date) (formOk : Bool) : Bool :=
  formOk && match s with
    | .autumnWinter => decide (filed ≤ ⟨filed.y, 1, 31⟩)
    | .springSummer => decide (filed ≤ ⟨filed.y, 5, 15⟩)

/-- Source: DL 42/2017 [decreto] art. 26 n.º 3 (vigor 1900-01-01). Changes must be communicated before field
inspections start. -/
def changeInTime (communicated inspectionsStart : Date) : Bool := decide (communicated < inspectionsStart)

/-! ## Arts. 28, 33, 34 — supervision quotas -/

/-- "pelo menos 5 %" of `n` items: the ceiling of `n × 5 %` (5 % = 5000 milli-percent). -/
def supervisionRate : Rate := 5000

def minSupervised (n : Nat) : Nat := (n * supervisionRate.toNat + 99999) / 100000

/-- Source: DL 42/2017 [decreto] art. 28 n.º 4 (vigor 1900-01-01). At least 5 % of the fields registered by each
producer get a control inspection by seed-quality inspectors. -/
def fieldSupervisionOk (fieldsRegistered fieldsControlled : Nat) : Bool :=
  minSupervised fieldsRegistered ≤ fieldsControlled

/-- Source: DL 42/2017 [decreto] art. 33 n.º 3, n.º 4 (vigor 1900-01-01). At least 5 % of each producer's lots for
certification get official control sampling, unless sampling is automatic with a device authorised and
controlled by DGAV. -/
def samplingSupervisionOk (lots sampled : Nat) (automaticAuthorised : Bool) : Bool :=
  automaticAuthorised || minSupervised lots ≤ sampled

/-- Source: DL 42/2017 [decreto] art. 34 n.º 6 (vigor 1900-01-01). At least 5 % of each producer's lots are
analysed by DGAV itself. -/
def labSupervisionOk (lots analysedByDGAV : Nat) : Bool := minSupervised lots ≤ analysedByDGAV

/-- Any producer with at least one field or lot must have at least one supervised. -/
theorem supervision_at_least_one (n : Nat) (h : 1 ≤ n) : 1 ≤ minSupervised n := by
  unfold minSupervised supervisionRate
  simp only [Int.toNat]
  omega

/-- The quota never exceeds the population. -/
theorem supervision_le (n : Nat) : minSupervised n ≤ n := by
  unfold minSupervised supervisionRate
  simp only [Int.toNat]
  omega

/-! ## Art. 28 — who inspects -/

inductive Inspector where | quality | authorisedField deriving DecidableEq, Repr

/-- Source: DL 42/2017 [decreto] art. 28 n.º 2, n.º 3 (vigor 1900-01-01). Pre-base / base fields: seed-quality
inspectors only; certified fields: also authorised field inspectors, if the crop comes from certified seed with
satisfactory official control tests. -/
def mayInspect (i : Inspector) (c : Category) (fromControlledCertifiedSeed : Bool) : Bool :=
  match i with
  | .quality => true
  | .authorisedField =>
      (c == .certified || c == .certified1 || c == .certified2) && fromControlledCertifiedSeed

theorem base_only_quality (b : Bool) : mayInspect .authorisedField .base b = false := rfl

/-! ## Art. 30 — reserve of pre-base seed -/

/-- Source: DL 42/2017 [decreto] art. 30 n.º 1 (vigor 1900-01-01). A base-seed producer responsible for maintenance
keeps at least 30 % of the pre-base seed produced in the year, unless justified to DGAV. -/
def reserveOk (responsibleForMaintenance justified : Bool) (produced reserved : Nat) : Bool :=
  !responsibleForMaintenance || justified || 30 * produced ≤ 100 * reserved

/-! ## Art. 33 — sampling -/

inductive Sampler where | quality | authorisedTechnician deriving DecidableEq, Repr

/-- Source: DL 42/2017 [decreto] art. 33 n.º 2 (vigor 1900-01-01). Pre-base, base and ISTA-certificate lots:
seed-quality inspectors; certified lots: also authorised sampling technicians under official supervision. -/
def maySample (s : Sampler) (c : Category) (forISTA underSupervision : Bool) : Bool :=
  match s with
  | .quality => true
  | .authorisedTechnician =>
      !forISTA && (c == .certified || c == .certified1 || c == .certified2) && underSupervision

/-- Source: DL 42/2017 [decreto] art. 33 n.º 6, n.º 7 (vigor 1900-01-01). Manual sampling needs closed, identified,
untampered packages (except certified seed in bulk) and accessible storage; otherwise it may be refused. -/
def manualSamplingAdmissible (certifiedBulk closedIdentifiedIntact accessible : Bool) : Bool :=
  (certifiedBulk || closedIdentifiedIntact) && accessible

/-- Source: DL 42/2017 [decreto] art. 33 n.º 8, n.º 9 (vigor 1900-01-01). Subsamples: one to the laboratory, two to
DGAV (analysis and counter-sample), plus a fourth for the producer on request. -/
def subsampleCount (producerRequestsFourth : Bool) : Nat := if producerRequestsFourth then 4 else 3

/-- Source: DL 42/2017 [decreto] art. 33 n.º 8 b) (vigor 1900-01-01). The DGAV counter-sample is kept at least one
year (months). -/
def counterSampleKeptOk (monthsKept : Nat) : Bool := 12 ≤ monthsKept

/-! ## Art. 34 — laboratories -/

/-- Source: DL 42/2017 [decreto] art. 34 n.º 3 (vigor 1900-01-01). A lab may be recognised if its analysts and its
responsible analyst hold one of the qualifications in i) / ii) and it has adequate premises and equipment. -/
def labRecognisable (analystsQualified headQualified adequateFacilities : Bool) : Bool :=
  analystsQualified && headQualified && adequateFacilities

/-- Source: DL 42/2017 [decreto] art. 34 n.º 4, n.º 5 (vigor 1900-01-01). A lab belonging to a producer or
conditioner may test only lots produced for its employer, unless employer, requester and DGAV agree. -/
def labMayTest (inHouse lotOfEmployer tripartiteAgreement : Bool) : Bool :=
  !inHouse || lotOfEmployer || tripartiteAgreement

/-- Source: DL 42/2017 [decreto] art. 34 n.º 8, n.º 9 (vigor 1900-01-01). Annulment of certifications of lots tested
by an infringing lab is possible (discretionary) only after a breach, and not if the seed still meets all
requirements. -/
def annulmentPossible (labBreach seedStillCompliant : Bool) : Bool := labBreach && !seedStillCompliant

/-! ## Art. 40 — lots falling into reserve -/

/-- Add calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

inductive Packaging where | paper | tinOrHeatSealed | other deriving DecidableEq, Repr

/-- Lot description for art. 40. -/
structure Lot where
  horticultural : Bool
  mixture : Bool
  smallEUPackage : Bool
  packaging : Packaging

/-- Source: DL 42/2017 [decreto] art. 40 n.º 1 (vigor 1900-01-01). Months after which a lot is in reserve:
small EU packages of mixtures 24 (c), specific rule); horticultural species 18 in paper, 36 in tins or
heat-sealed packages (b)); agricultural species and mixtures 12 (a)). Horticultural seed in other packaging is
not covered by b); we fall back on 12. -/
def reserveMonths (l : Lot) : Nat :=
  if l.mixture && l.smallEUPackage then 24
  else if l.horticultural then
    match l.packaging with
    | .paper => 18
    | .tinOrHeatSealed => 36
    | .other => 12
  else 12

/-- Alternative reading for horticultural mixtures: a) "misturas" (12 months) governs. -/
def reserveMonthsMixtureFirst (l : Lot) : Nat :=
  if l.mixture && l.smallEUPackage then 24 else if l.mixture then 12 else reserveMonths l

theorem horticultural_mixture_readings_differ :
    reserveMonths ⟨true, true, false, .paper⟩ = 18 ∧ reserveMonthsMixtureFirst ⟨true, true, false, .paper⟩ = 12 :=
  ⟨rfl, rfl⟩

/-- Source: DL 42/2017 [decreto] art. 40 n.º 1, n.º 2, n.º 3 (vigor 1900-01-01). A lot may be marketed on `t` if
the reserve period from the closing / sampling date has not elapsed, or DGAV authorised otherwise, or a new
germination test gave at least the RT minimum (per mille). -/
def marketable (l : Lot) (reference t : Date) (dgavAuthorised : Bool) (retestGermination : Option Nat)
    (rtMinimum : Nat) : Bool :=
  decide (t < addMonths reference (reserveMonths l)) || dgavAuthorised ||
    match retestGermination with
    | some g => rtMinimum ≤ g
    | none => false

/-- Source: DL 42/2017 [decreto] art. 40 n.º 3 (vigor 1900-01-01). Certification labels must be destroyed when the
re-test falls below the RT minimum. -/
def labelsMustBeDestroyed (retestGermination rtMinimum : Nat) : Bool := retestGermination < rtMinimum

/-- Agricultural lot closed 2024-03-15: in reserve from 2025-03-15. -/
example : marketable ⟨false, false, false, .other⟩ ⟨2024, 3, 15⟩ ⟨2025, 3, 14⟩ false none 850 = true ∧
    marketable ⟨false, false, false, .other⟩ ⟨2024, 3, 15⟩ ⟨2025, 3, 15⟩ false none 850 = false :=
  ⟨by decide +kernel, by decide +kernel⟩

/-- Horticultural seed in tins keeps twice as long as in paper. -/
theorem tin_twice_paper (m s : Bool) (hs : ¬(m = true ∧ s = true)) :
    reserveMonths ⟨true, m, s, .tinOrHeatSealed⟩ = 2 * reserveMonths ⟨true, m, s, .paper⟩ := by
  cases m <;> cases s <;> simp_all [reserveMonths]

/-! ## Art. 43 — mixtures -/

/-- Source: DL 42/2017 [decreto] art. 43 n.º 1–5 (vigor 1900-01-01). A mixture may be marketed if the RT conditions
are met, each component met its standards beforehand, it is not for multiplication, DGAV was informed in writing
beforehand, and, for special-use mixtures, it stays out of the normal circuit and bears «Mistura para uso
especial». -/
def mixtureAllowed (rtConditions componentsCompliant forMultiplication priorInfo specialUse outsideNormalCircuit
    labelled : Bool) : Bool :=
  rtConditions && componentsCompliant && !forMultiplication && priorInfo &&
    (!specialUse || (outsideNormalCircuit && labelled))

/-- Source: DL 42/2017 [decreto] art. 43 n.º 6 (vigor 1900-01-01). Certification documents of the components are
archived at least five years (months). -/
def mixtureArchiveOk (monthsKept : Nat) : Bool := 60 ≤ monthsKept

theorem no_mixture_for_multiplication (a b c d e f : Bool) : mixtureAllowed a b true c d e f = false := by
  simp [mixtureAllowed]

/-! ## Art. 53 — competence for contraordenações -/

inductive Authority where | asae | drapDgav | none deriving DecidableEq, Repr

/-- Source: DL 42/2017 [decreto] art. 53 n.º 1–4 (vigor 1900-01-01). Lots placed on the market: ASAE instructs and
its inspector-general decides; infractions of art. 51 n.º 1 a), b), c), d), w): the DRAP of the area instructs and
the director-general of DGAV decides. `art51Letter` is the alínea (a = 1, …, w = 23). When both apply, n.º 2 is
taken as the special rule. -/
def competentAuthority (lotsOnMarket : Bool) (art51Letter : Nat) : Authority :=
  if art51Letter ∈ [1, 2, 3, 4, 23] then .drapDgav
  else if lotsOnMarket then .asae
  else .none

/-- A market case under alínea a) is sent to DRAP/DGAV (n.º 2 read as special over n.º 1); a non-market case
outside the five alíneas has no allocation in art. 53. -/
theorem competence_overlap : competentAuthority true 1 = .drapDgav ∧ competentAuthority false 5 = .none :=
  ⟨rfl, rfl⟩

/-! ## Art. 56 — fees -/

/-- Source: DL 42/2017 [decreto] art. 56 n.º 3 a) (vigor 1900-01-01). Share of VAU test fees DGAV passes each year
to the ministry and regional services: 60 % (60000 milli-percent), in cents (floor). -/
def vauServicesShare (vauFeesCollected : Cents) : Cents := vauFeesCollected * 60000 / 100000

theorem vau_share_le (x : Cents) (h : 0 ≤ x) : vauServicesShare x ≤ x := by
  unfold vauServicesShare
  unfold Cents at *
  omega

end Law.Acts.DL_42_2017.P007
