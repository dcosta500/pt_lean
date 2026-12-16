import Law.Common

/-!
# Portaria 345-A/2026 — Regulation of DGARTES arts-funding programmes, batch 014

Annex articles 52 (sanctioning resolution of the support contract), 53 (selection of committee members),
54 (pool of consultants and experts), 57 (composition of appraisal and renewal committees),
58 (designation procedure), 59 (appraisal committees: quorum), 61 (monitoring committees),
62 (consultative municipal representatives).

## Articles formalized (all, [anexo])
52, 53, 54, 57, 58, 59, 61, 62.

## Modelling choices and readings
* Periods in "dias úteis" are counted on a working-day ordinal axis (`WD := Nat`): day `n + k` is the
  `k`-th working day after day `n`. The calendar of holidays is outside the text.
* Art. 52 n.º 1: "imputável" is a judgment (`Bool` input); the amount to repay ("quantia recebida
  correspondente ao plano de atividades não cumprido") is an input, not computed.
* Art. 52 n.º 4: after a pronúncia, the time at which DGARTES decides to maintain the draft is an input; the
  resolution takes effect 10 working days after the expedition of the declaration.
* Art. 52 n.º 5 a): "para além do prazo de seis meses nos termos contratualmente definidos" is ambiguous
  (six months beyond the contractual deadline, or a six-month contractual deadline); it is a `Bool` input.
  "três anos civis subsequentes" is read as the three calendar years after the year of the resolution.
  Both bars in n.º 5 apply only to an entity whose contract was resolved ("A resolução ... determina ainda").
* Art. 53 n.º 3–4: membership bars encoded on entity identifiers; the DGARTES exception applies to both.
  The n.º 4 bar on the subsequent appraisal committee is whole-committee (not per entity), whereas the
  renewal-committee bar is per entity followed (`monitor_bar_asymmetric`).
* Art. 54: categories A–C need ≥ 5 years of active career (C also higher education); D needs only a
  "percurso profissional relevante" (judgment), with no year minimum (`catD_no_year_floor`). Qualitative
  requirements ("experiência qualificada", "documentada") are `Bool` inputs.
  N.º 4 "60 dias" is kept as a plain day count (the text does not say working days).
  N.º 11 four-year validity computed on the calendar date (year + 4; a 29 February start is not normalised).
* Art. 57 / 61: commission compositions as counts; the DGARTES worker is required in addition to (and may be
  outside) the pool, per art. 53 n.º 1.
* Art. 59 n.º 3: quorum = strict majority of the effective members, counting substitutes only when they
  replace an absent effective member.
* Art. 61 n.º 8: the number of NUTS II regions is not in the text; it is a parameter (a list of regions).

## Notes (not findings)
* Art. 58: the five-working-day window for suggestions (n.º 3) closes before the fifteen-day deadline for the
  proposal (n.º 5), so the proposal can always carry the suggestions required by n.º 6 (`suggestions_before_proposal`).
* Art. 57 n.º 3/4 and 61 n.º 1: the minimum sizes always admit a quorum under art. 59 n.º 3 (≥ 2 present).
* Art. 54 n.º 12 (90 working days' notice before expiry) and n.º 11 (renewal on new request) are consistent.

## Findings
None.

## Left out
Art. 53 n.º 2 principles, art. 54 n.º 3 / 5 / 7 / 10 / 15 (procedural and publicity duties without a
decidable condition beyond what is encoded), art. 59 n.º 1 / 2 / 4 / 5 (competences, tie-breaking rules
fixed in each aviso), art. 62 n.º 1 / 4 (articulation, non-binding contributions), the content of art. 55.
-/

namespace Law.Acts.Portaria_345_A_2026.P014

open Law

/-- Working-day ordinal: `n + k` is the `k`-th working day after `n`. -/
abbrev WD := Nat

/-! ## Art. 52 — Sanctioning resolution -/

/-- Source: Portaria 345-A/2026 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Integral or partial non-performance
imputable to the beneficiary triggers sanctioning resolution. -/
def resolutionGround (nonPerformance imputableToBeneficiary : Bool) : Bool :=
  nonPerformance && imputableToBeneficiary

/-- Source: Portaria 345-A/2026 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Amount to repay on resolution: the sum
received corresponding to the unperformed activity plan (input), zero if there is no ground. -/
def repayment (nonPerformance imputable : Bool) (receivedForUnperformed : Cents) : Cents :=
  if resolutionGround nonPerformance imputable then receivedForUnperformed else 0

/-- Source: Portaria 345-A/2026 [anexo] art. 52 n.º 2 (vigor 1900-01-01). Prior hearing: 10 working days
from notification. -/
def hearingEnd (notified : WD) : WD := notified + 10

/-- Source: Portaria 345-A/2026 [anexo] art. 52 n.º 4 (vigor 1900-01-01). DGARTES may declare the resolution on
day `t` if the hearing period elapsed without a pronúncia, or a pronúncia was filed and DGARTES maintained the draft. -/
def mayDeclare (notified t : WD) (pronunciaFiled draftMaintained : Bool) : Bool :=
  (!pronunciaFiled && decide (hearingEnd notified ≤ t)) || (pronunciaFiled && draftMaintained)

/-- Source: Portaria 345-A/2026 [anexo] art. 52 n.º 4 (vigor 1900-01-01). The resolution takes effect 10 working
days after the expedition of the declaration. -/
def resolutionEffective (expedition : WD) : WD := expedition + 10

/-- Source: Portaria 345-A/2026 [anexo] art. 52 n.º 5 (vigor 1900-01-01). After a resolution in year `r`, the
entity is barred from applying in year `y` (a) during the three following calendar years if the report and accounts
were not delivered beyond the six-month contractual period, (b) while the sum due is not repaid. -/
def barredFromApplying (resolved : Bool) (r y : Nat) (reportLateBeyondSixMonths repaid : Bool) : Bool :=
  resolved &&
    ((reportLateBeyondSixMonths && decide (r < y ∧ y ≤ r + 3)) || !repaid)

/-- Without a resolution there is no bar, however late the report or the repayment. -/
theorem no_bar_without_resolution (r y : Nat) (late repaid : Bool) :
    barredFromApplying false r y late repaid = false := rfl

/-- The time bar (a) ends after the third civil year; only bar (b) can last longer. -/
theorem bar_a_ends (r y : Nat) (late : Bool) (h : r + 3 < y) :
    barredFromApplying true r y late true = false := by
  simp [barredFromApplying]; omega

/-- A resolved entity that repaid and delivered its report on time is not barred at all. -/
theorem repaid_and_reported_not_barred (r y : Nat) :
    barredFromApplying true r y false true = false := by
  simp [barredFromApplying]

/-- The earliest effective date of a resolution without pronúncia is 20 working days after notification. -/
theorem earliest_effect_no_pronuncia (n t : WD) (h : mayDeclare n t false false = true) :
    n + 20 ≤ resolutionEffective t := by
  simp [mayDeclare, hearingEnd] at h; simp [resolutionEffective]; omega

/-! ## Art. 53 — Selection of committee members -/

/-- A committee member, with the entities whose application/renewal they appraised and those they monitored. -/
structure Member where
  isDGARTES : Bool
  appraised : List Nat
  monitored : List Nat

/-- Source: Portaria 345-A/2026 [anexo] art. 53 n.º 1 (vigor 1900-01-01). Members other than DGARTES technicians
are selected from the pool of art. 54. -/
def selectionOk (isDGARTES inPool : Bool) : Bool := isDGARTES || inPool

/-- Source: Portaria 345-A/2026 [anexo] art. 53 n.º 3 (vigor 1900-01-01). An appraisal/renewal member may not sit
on a monitoring committee concerning an entity they appraised, unless a DGARTES member. -/
def mayMonitor (m : Member) (entity : Nat) : Bool :=
  m.isDGARTES || !(m.appraised.contains entity)

/-- Source: Portaria 345-A/2026 [anexo] art. 53 n.º 4 (vigor 1900-01-01). A monitoring member may not sit on the
appraisal committee of the subsequent competition (whole committee) unless a DGARTES member. -/
def maySitNextAppraisal (m : Member) : Bool :=
  m.isDGARTES || m.monitored.isEmpty

/-- Source: Portaria 345-A/2026 [anexo] art. 53 n.º 4 (vigor 1900-01-01). A monitoring member may not sit on the
renewal committee concerning entities they monitored, unless a DGARTES member. -/
def mayRenewFor (m : Member) (entity : Nat) : Bool :=
  m.isDGARTES || !(m.monitored.contains entity)

/-- Source: Portaria 345-A/2026 [anexo] art. 53 n.º 5 (vigor 1900-01-01). Names, area and profile published within
10 working days of the committee's constitution. -/
def publicationDeadline (constituted : WD) : WD := constituted + 10

/-- The appraisal bar is whole-committee, the renewal bar is per entity: a non-DGARTES member who monitored
entity 1 may sit on the renewal committee for entity 2 but not on the next appraisal committee at all. -/
theorem monitor_bar_asymmetric :
    let m : Member := ⟨false, [], [1]⟩
    mayRenewFor m 2 = true ∧ maySitNextAppraisal m = false := by decide

/-! ## Art. 54 — Pool of consultants and experts -/

inductive Category | A | B | C | D
  deriving DecidableEq, Repr

/-- Candidate facts relevant to the pool categories (qualitative ones as judgment inputs). -/
structure Candidate where
  activeYears : Nat
  qualifiedExperience : Bool   -- "experiência qualificada (e documentada / reconhecida)"
  higherEducation : Bool
  relevantCareer : Bool        -- cat. D "percurso profissional relevante"

/-- Source: Portaria 345-A/2026 [anexo] art. 54 n.º 2 (vigor 1900-01-01). Eligibility per category: A, B, C need at
least five years of active career (C also higher education); D needs a relevant career in the domain. -/
def eligible : Category → Candidate → Bool
  | .A, c => c.qualifiedExperience && decide (5 ≤ c.activeYears)
  | .B, c => c.qualifiedExperience && decide (5 ≤ c.activeYears)
  | .C, c => c.higherEducation && c.qualifiedExperience && decide (5 ≤ c.activeYears)
  | .D, c => c.qualifiedExperience && c.relevantCareer

/-- Category D carries no year floor: a candidate with no active years can qualify for D but for no other category. -/
theorem catD_no_year_floor :
    let c : Candidate := ⟨0, true, true, true⟩
    eligible .D c = true ∧ eligible .A c = false ∧ eligible .B c = false ∧ eligible .C c = false := by decide

/-- Source: Portaria 345-A/2026 [anexo] art. 54 n.º 4 (vigor 1900-01-01). The ordinary annual opening is in the
third quarter, with an application period of at least 60 days. -/
def ordinaryOpeningOk (month periodDays : Nat) : Bool :=
  decide (7 ≤ month ∧ month ≤ 9 ∧ 60 ≤ periodDays)

/-- Source: Portaria 345-A/2026 [anexo] art. 54 n.º 11 (vigor 1900-01-01). Registration valid for four years. -/
def registrationExpiry (registered : Date) : Date := ⟨registered.y + 4, registered.m, registered.d⟩

/-- Source: Portaria 345-A/2026 [anexo] art. 54 n.º 12 (vigor 1900-01-01). DGARTES notifies at least 90 working
days before expiry (`expiry` and `notice` on the working-day axis). -/
def expiryNoticeOk (notice expiry : WD) : Bool := decide (notice + 90 ≤ expiry)

/-- Source: Portaria 345-A/2026 [anexo] art. 54 n.º 9 (vigor 1900-01-01). An expert proposed under n.º 8 and
designated to a committee is integrated in the pool if they accept, prove the requirements and DGARTES verifies them. -/
def automaticIntegration (proposedUnderN8 designated accepts provesRequirements verified : Bool) : Bool :=
  proposedUnderN8 && designated && accepts && provesRequirements && verified

/-- Grounds of exclusion of art. 54 n.º 13. -/
structure ExclusionFacts where
  falseStatements : Bool
  confidentialityBreach : Bool
  supervenientIncompatibility : Bool
  refusalUnjustified : Bool
  refusalRepeated : Bool

/-- Source: Portaria 345-A/2026 [anexo] art. 54 n.º 13 (vigor 1900-01-01). A ground of exclusion exists; refusal
counts only if both unjustified and repeated (d). -/
def exclusionGround (e : ExclusionFacts) : Bool :=
  e.falseStatements || e.confidentialityBreach || e.supervenientIncompatibility ||
    (e.refusalUnjustified && e.refusalRepeated)

/-- Source: Portaria 345-A/2026 [anexo] art. 54 n.º 14 (vigor 1900-01-01). Exclusion requires a ground, a reasoned
decision of the director-general and a prior hearing. -/
def exclusionValid (e : ExclusionFacts) (reasonedDGDecision priorHearing : Bool) : Bool :=
  exclusionGround e && reasonedDGDecision && priorHearing

/-- A single unjustified refusal is not a ground. -/
theorem single_refusal_not_ground :
    exclusionGround ⟨false, false, false, true, false⟩ = false := rfl

/-! ## Art. 57 / 59 / 61 — Committee composition and quorum -/

/-- A committee composition as counts. -/
structure Composition where
  effective : Nat
  substitutes : Nat
  dgartesWorkers : Nat     -- DGARTES workers among the effective members
  nonPoolNonDGARTES : Nat  -- effective members neither in the pool nor DGARTES workers

/-- Source: Portaria 345-A/2026 [anexo] art. 57 n.º 2 (vigor 1900-01-01). Pool members plus at least one DGARTES worker. -/
def baseComposition (c : Composition) : Bool :=
  decide (1 ≤ c.dgartesWorkers ∧ c.dgartesWorkers ≤ c.effective ∧ c.nonPoolNonDGARTES = 0)

/-- Source: Portaria 345-A/2026 [anexo] art. 57 n.º 3 (vigor 1900-01-01). Appraisal committee: 3 to 15 effective
members and up to 4 substitutes. -/
def appraisalOk (c : Composition) : Bool :=
  baseComposition c && decide (3 ≤ c.effective ∧ c.effective ≤ 15 ∧ c.substitutes ≤ 4)

/-- Source: Portaria 345-A/2026 [anexo] art. 57 n.º 4 (vigor 1900-01-01). Renewal committee: 5 to 15 effective
members and up to 3 substitutes. -/
def renewalOk (c : Composition) : Bool :=
  baseComposition c && decide (5 ≤ c.effective ∧ c.effective ≤ 15 ∧ c.substitutes ≤ 3)

/-- Source: Portaria 345-A/2026 [anexo] art. 61 n.º 1 (vigor 1900-01-01). Monitoring committee: 3 to 15 effective
members, with art. 61 n.º 3 (pool members plus at least one DGARTES worker). -/
def monitoringOk (c : Composition) : Bool :=
  baseComposition c && decide (3 ≤ c.effective ∧ c.effective ≤ 15)

/-- Source: Portaria 345-A/2026 [anexo] art. 61 n.º 8 (vigor 1900-01-01). At least one monitoring committee per
NUTS II region (`committeeRegions`: the region of each committee; specialised extra committees are allowed). -/
def nutsCoverageOk (regions committeeRegions : List Nat) : Bool :=
  regions.all (fun r => committeeRegions.contains r)

/-- Source: Portaria 345-A/2026 [anexo] art. 59 n.º 3 (vigor 1900-01-01). Quorum: majority of the effective members
present, substitutes counting only when replacing an absent effective member. -/
def quorum (effective presentEffective presentSubstitutes : Nat) : Bool :=
  let replacing := min presentSubstitutes (effective - presentEffective)
  decide (effective < 2 * (presentEffective + replacing))

/-- Substitutes cannot inflate the count beyond the number of effective seats. -/
theorem substitutes_capped (e p s : Nat) (h : p ≤ e) :
    p + min s (e - p) ≤ e := by omega

/-- Every valid renewal-committee composition also satisfies the appraisal-committee bounds (the renewal
bounds are strictly tighter: floor 5 vs 3, up to 3 vs 4 substitutes). -/
theorem renewal_sizes_within_appraisal (c : Composition) (h : renewalOk c = true) : appraisalOk c = true := by
  simp [renewalOk, appraisalOk, baseComposition] at *; omega

/-- With the smallest appraisal committee (3), two present effective members make quorum and one does not. -/
theorem quorum_min_appraisal : quorum 3 2 0 = true ∧ quorum 3 1 0 = false := by decide

/-! ## Art. 58 — Designation procedure -/

/-- Source: Portaria 345-A/2026 [anexo] art. 58 n.º 3 (vigor 1900-01-01). Members of the Secção Especializada das
Artes may suggest names within five working days of the meeting. -/
def suggestionDeadline (meeting : WD) : WD := meeting + 5

/-- Source: Portaria 345-A/2026 [anexo] art. 58 n.º 5 (vigor 1900-01-01). DGARTES submits the composition proposal
to the Government within 15 working days of the meeting, with the suggestions (n.º 6). -/
def proposalDeadline (meeting : WD) : WD := meeting + 15

/-- The suggestion window always closes 10 working days before the proposal deadline. -/
theorem suggestions_before_proposal (m : WD) : suggestionDeadline m + 10 = proposalDeadline m := by
  simp [suggestionDeadline, proposalDeadline]

/-! ## Art. 61 n.º 7 / Art. 62 — Regional and municipal indications -/

/-- Source: Portaria 345-A/2026 [anexo] art. 61 n.º 7 (vigor 1900-01-01). The committee may be constituted whether
or not the Regions/CCDR indicated anyone: constitution depends only on the composition rules. -/
def monitoringMayBeConstituted (c : Composition) (_regionsIndicated : Bool) : Bool := monitoringOk c

/-- Source: Portaria 345-A/2026 [anexo] art. 62 n.º 2 (vigor 1900-01-01). The invitation to municipalities where the
activities mainly take place must allow at least 10 working days. -/
def municipalInvitationOk (majorityOfActivitiesInMunicipality : Bool) (periodWD : Nat) : Bool :=
  majorityOfActivitiesInMunicipality && decide (10 ≤ periodWD)

/-- Source: Portaria 345-A/2026 [anexo] art. 62 n.º 3 (vigor 1900-01-01). Failure to indicate a representative does
not block monitoring nor invalidate acts: validity is independent of the indication. -/
def monitoringActsValid (otherwiseValid _representativeIndicated : Bool) : Bool := otherwiseValid

theorem regional_silence_irrelevant (c : Composition) :
    monitoringMayBeConstituted c false = monitoringMayBeConstituted c true := rfl

end Law.Acts.Portaria_345_A_2026.P014
