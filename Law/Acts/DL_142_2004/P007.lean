import Law.Common

/-!
# DL 142/2004: regime of thermal establishments, articles 3 to 41 (batch 007)

## Articles formalized
* 3: 90-day deadline for the municipal proposal on the thermal resort area (n.º 1); exclusive use of the
  designations «termas», «estabelecimento termal», «SPA» inside the area (n.º 3).
* 8: obligations of the establishment holder, with the 31 March deadline for the clinical report (al. d)).
* 9: clinical direction: operation only under a recognised medical hydrologist (n.º 1); substitution in absences,
  notice to DGS beyond 30 days (n.º 3), one-year cap on the substitution (n.º 4), mandatory replacement after death,
  permanent incapacity or an impediment over one year (n.º 6), within 90 days of knowledge (n.º 7).
* 17: retention of documents for at least 10 years, or a longer legal period.
* 19: licensing application contents (n.º 1-2), one request for clarifications unless reasoned (n.º 3), 90 days to
  conclude (n.º 4).
* 20: conditions of the licence (n.º 3-5), conditions of efficacy (n.º 6, 9), lapse after two years without the
  utilisation licence, extendable once by six months (n.º 7-8).
* 21: 15 days' notice of the municipal inspection to the delegado concelhio de saúde.
* 22: relevant alterations under the licensing regime (n.º 1), memória descritiva for non-structural works (n.º 2),
  licence amendment for new services (n.º 3), prior communication of a change of holder and 30-day authorisation
  (n.º 4), suspension on breach (n.º 5).
* 24: corrective measures, deadline not above 180 days.
* 29: technical committee: seven members, three-year renewable mandate, majority of members present with the
  president's casting vote, 60 consecutive days for the opinion on the final report.
* 31: coima frames (singular 1 250-3 700 EUR, collective 4 000-40 000 EUR), negligence halving both bounds.
* 32: allocation of coima proceeds 60 / 20 / 20 %.
* 33, 34: suspension of the licence and closure as accessory sanctions, max two years from the final decision,
  with their triggers.
* 36: transitional rules: standing grandfather rule for therapeutic indications (n.º 3-4), five-year (n.º 2) and
  one-year (n.º 5) adaptation deadlines from entry into force.
* 37: pending procedures: one month to regularise, else rejection (n.º 5); conditions for provisional new
  indications (n.º 6-8).
* 41: entry into force 30 days after publication (published 2004-06-11, so 2004-07-11).

## Modelling choices and readings
* Money in cents; rates in milli-percent. Judgments ("motivo fundamentado", "adequação do corpo clínico",
  "risco significativo", "manifesta degradação") are `Bool` inputs.
* Day periods are counted as calendar days with `Date.addDays`; year and month periods with a local
  `addMonths` that clamps to the last day of the target month. The general rules on counting administrative
  deadlines are not modelled.
* 9: the absence of the director is modelled on a day axis starting at day 0; "um ano" is a parameter `yearDays`
  (365 or 366). n.º 6 "impedimento ... superior ao prazo de um ano" is read literally: it is established (and so
  known) only once the year has elapsed, unless death or permanent incapacity, which are known when they occur.
* 31: the frame is chosen by the legal nature of the holder; n.º 2 (graduation under the general law) is left to
  the caller.

## Findings
* `art9_gap_after_substitution_cap`: depends on the reading. Art. 9 n.º 4 says that the substitution
  of the clinical director «é improrrogável, não podendo ultrapassar o período de um ano»; n.º 7
  gives, for an impediment «superior ao prazo de um ano» (n.º 6), a «prazo máximo de 90 dias
  contados do conhecimento dos factos». No rule was found in the article that extends the
  substitution during those 90 days.
  - the impediment is known to exceed one year only once that year has run: the substitution has
    expired while the 90 days still run, so the establishment has neither its director nor a lawful
    substitute, although n.º 1 forbids operating without clinical direction;
  - it is known as soon as the impediment is expected to exceed one year: the 90 days can run while
    the substitute is still in place. No defect.

## Notes (not findings)
* 31: the singular frame tops at 3 700 EUR and the collective one starts at 4 000 EUR, so the frames do not
  overlap (`art31_frames_disjoint`); with negligence the collective minimum (2 000 EUR) falls inside the
  intentional singular frame.
* 32: the three shares sum to the whole coima exactly (`art32_shares_sum`).
* 33 and 34 share the two-year cap counted from the final conviction (`art33_34_same_cap`).
* 36 n.º 2 and n.º 5 deadlines expired on 2009-07-11 and 2005-07-11 (`art36_deadlines_spent`); n.º 1, 3, 4 remain
  standing transitional rules.
* 20 n.º 7-8: the licence lapses at two years, or two years and six months if extended once
  (`art20_extension_postpones_lapse`).

## Left out
23 (competences of the health authorities: organisational, triaged), 9 n.º 2, 5 and 8 (private-law contract,
multiple directorships, content of duties), 19 n.º 5 and 20 n.º 1-2 (competence and content of portaria/licence),
29 n.º 3, 5-7, 9-10 (competences, secretariat, costs), 32 n.º 1-2 (competence), 37 n.º 1-4 (committee procedure).
-/

namespace Law.Acts.DL_142_2004.P007

open Law

/-- Add `k` calendar months, clamping the day to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := (t.m - 1) + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 41 — entry into force -/

/-- Publication date of DL 142/2004 in the Diário da República (DB header: Série I-A de 2004-06-11). -/
def publication : Date := ⟨2004, 6, 11⟩

/-- Source: DL 142/2004 [corpo] art. 41 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def entryIntoForce : Date := publication.addDays 30

theorem entryIntoForce_eq : entryIntoForce = ⟨2004, 7, 11⟩ := by decide +kernel

/-! ## Art. 3 — thermal resort area -/

/-- Source: DL 142/2004 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Last day for the municipal proposal: 90 days
from receipt of the applicant's request. -/
def art3ProposalDeadline (receipt : Date) : Date := receipt.addDays 90

/-- Source: DL 142/2004 [corpo] art. 3 n.º 1 (vigor 1900-01-01). The municipal proposal is timely. -/
def art3ProposalTimely (receipt proposal : Date) : Bool := decide (proposal ≤ art3ProposalDeadline receipt)

/-- Source: DL 142/2004 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Inside the resort area, «termas»,
«estabelecimento termal», «SPA» or similar designations may be used only by the establishment holder. -/
def art3MayUseDesignation (insideResortArea isSimilarDesignation isEstablishmentHolder : Bool) : Bool :=
  !(insideResortArea && isSimilarDesignation) || isEstablishmentHolder

theorem art3_outside_area_free (s h : Bool) : art3MayUseDesignation false s h = true := by
  cases s <;> cases h <;> rfl

/-! ## Art. 8 — holder's obligations -/

/-- Compliance facts for the holder's obligations of art. 8. -/
structure HolderDuties where
  hiredClinicalStaff : Bool          -- a)
  internalRulesAfterHearingDirector : Bool  -- b)
  answeredComplaints : Bool          -- c) (art. 15)
  reportSent : Option Date           -- d) date the clinical report was sent, if any
  informedContraindications : Bool   -- e)
  waterQualityAndSafety : Bool       -- f)

/-- Source: DL 142/2004 [corpo] art. 8 d) (vigor 1900-01-01). The clinical report for year `y` is sent to the
regional health delegate by 31 March of `y`. -/
def art8ReportOnTime (y : Nat) (sent : Option Date) : Bool :=
  match sent with
  | some d => decide (d ≤ ⟨y, 3, 31⟩)
  | none => false

/-- Source: DL 142/2004 [corpo] art. 8 (vigor 1900-01-01). All obligations of the holder are met for year `y`
(any failure is a contra-ordenação under art. 31 n.º 1 d)). -/
def art8Compliant (y : Nat) (h : HolderDuties) : Bool :=
  h.hiredClinicalStaff && h.internalRulesAfterHearingDirector && h.answeredComplaints &&
  art8ReportOnTime y h.reportSent && h.informedContraindications && h.waterQualityAndSafety

/-! ## Art. 9 — clinical direction -/

/-- Source: DL 142/2004 [corpo] art. 9 n.º 1 (vigor 1900-01-01). The establishment may operate only under the
clinical direction of a medical hydrologist recognised by the Ordem dos Médicos. -/
def art9MayOperate (hasDirector directorIsHydrologist recognisedByOrdem : Bool) : Bool :=
  hasDirector && directorIsHydrologist && recognisedByOrdem

/-- Source: DL 142/2004 [corpo] art. 9 n.º 3 (vigor 1900-01-01). DGS must be told of a substitution that lasts
more than 30 days. -/
def art9MustNotifySubstitution (substitutionDays : Nat) : Bool := decide (30 < substitutionDays)

/-- Source: DL 142/2004 [corpo] art. 9 n.º 3 e 4 (vigor 1900-01-01). On day `t` of the director's absence a
substitute (a recognised hydrologist serving in the establishment) may lawfully act: the substitution cannot
exceed one year (`yearDays`). -/
def art9SubstituteLawful (yearDays t : Nat) (substituteIsHydrologistInHouse : Bool) : Bool :=
  substituteIsHydrologistInHouse && decide (t ≤ yearDays)

/-- Cause of the director's unavailability. -/
inductive Absence | death | permanentIncapacity | otherImpediment
  deriving DecidableEq, Repr

/-- Source: DL 142/2004 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Replacement is mandatory after death, permanent
incapacity, or another impediment longer than one year (`impedimentDays` its expected/actual length). -/
def art9ReplacementRequired (yearDays : Nat) (c : Absence) (impedimentDays : Nat) : Bool :=
  match c with
  | .death | .permanentIncapacity => true
  | .otherImpediment => decide (yearDays < impedimentDays)

/-- Source: DL 142/2004 [corpo] art. 9 n.º 7 (vigor 1900-01-01). Last day (on the absence axis) for replacing the
director: 90 days from knowledge of the facts of n.º 6. -/
def art9ReplacementDeadline (knowledgeDay : Nat) : Nat := knowledgeDay + 90

/-- Day `knowledgeDay` on which, under the literal reading, an "impedimento superior a um ano" becomes known:
when the year has elapsed (the day after the last day of the year). -/
def art9LiteralKnowledge (yearDays : Nat) : Nat := yearDays + 1

/-- Finding that depends on the reading: if the knowledge of n.º 7 arises only once the year has
run, on every day after the one-year cap and up to the n.º 7 deadline no substitute may lawfully
act, yet replacing the director is not yet overdue, and n.º 1 forbids operation without a director.
No defect if it arises earlier, when the impediment is expected to exceed the year. -/
theorem art9_gap_after_substitution_cap (yearDays t : Nat) (s : Bool)
    (h1 : yearDays < t) (h2 : t ≤ art9ReplacementDeadline (art9LiteralKnowledge yearDays)) :
    art9SubstituteLawful yearDays t s = false ∧ art9ReplacementRequired yearDays .otherImpediment t = true ∧
    decide (t ≤ art9ReplacementDeadline (art9LiteralKnowledge yearDays)) = true ∧
    art9MayOperate false true true = false := by
  unfold art9SubstituteLawful art9ReplacementRequired art9MayOperate
  refine ⟨?_, ?_, by simp [h2], rfl⟩
  · simp [show ¬ t ≤ yearDays by omega]
  · simp [h1]

/-- The gap spans the knowledge day plus the 90 days of n.º 7. -/
theorem art9_gap_length (yearDays : Nat) :
    art9ReplacementDeadline (art9LiteralKnowledge yearDays) - yearDays = 91 := by
  unfold art9ReplacementDeadline art9LiteralKnowledge; omega

/-! ## Art. 17 — retention -/

/-- Source: DL 142/2004 [corpo] art. 17 (vigor 1900-01-01). Minimum retention period in years: 10, or a longer
period imposed by another law (`otherLegalYears`, 0 if none). -/
def art17RetentionYears (otherLegalYears : Nat) : Nat := max 10 otherLegalYears

/-- Source: DL 142/2004 [corpo] art. 17 (vigor 1900-01-01). Earliest date a document of process `closed` may be
destroyed. -/
def art17EarliestDisposal (closed : Date) (otherLegalYears : Nat) : Date :=
  addMonths closed (12 * art17RetentionYears otherLegalYears)

theorem art17_at_least_ten (n : Nat) : 10 ≤ art17RetentionYears n := Nat.le_max_left _ _

/-! ## Art. 19 — licensing application -/

/-- Elements of art. 19 n.º 1 (a-f) and documents of n.º 2 (a-h), as presence flags. -/
structure Application where
  identification : Bool   -- n.º 1 a)
  seat : Bool             -- b)
  taxNumber : Bool        -- c)
  directorIdentified : Bool  -- d)
  servicesType : Bool     -- e)
  location : Bool         -- f)
  explorationRight : Bool -- n.º 2 a)
  therapeuticIndications : Bool -- b)
  idCopies : Bool         -- c)
  commercialRegistry : Bool -- d)
  criminalRecord : Bool   -- e)
  clinicalStaffProject : Bool -- f)
  installationProject : Bool  -- g)
  internalRulesProject : Bool -- h)

/-- Source: DL 142/2004 [corpo] art. 19 n.º 1 e 2 (vigor 1900-01-01). The application carries every required
element and document. -/
def art19Complete (a : Application) : Bool :=
  a.identification && a.seat && a.taxNumber && a.directorIdentified && a.servicesType && a.location &&
  a.explorationRight && a.therapeuticIndications && a.idCopies && a.commercialRegistry && a.criminalRecord &&
  a.clinicalStaffProject && a.installationProject && a.internalRulesProject

/-- Source: DL 142/2004 [corpo] art. 19 n.º 3 (vigor 1900-01-01). A request for clarifications is allowed: the
first one always, further ones only with a reasoned motive. -/
def art19ClarificationAllowed (previousRequests : Nat) (reasonedMotive : Bool) : Bool :=
  previousRequests == 0 || reasonedMotive

/-- Source: DL 142/2004 [corpo] art. 19 n.º 4 (vigor 1900-01-01). The licensing procedure must be concluded
within 90 days of the application's entry at DGS. -/
def art19Deadline (entry : Date) : Date := entry.addDays 90

/-! ## Art. 20 — licence -/

/-- Source: DL 142/2004 [corpo] art. 20 n.º 3, 4 e 5 (vigor 1900-01-01). Conditions for granting the licence:
cumulative requirements, adequate clinical staff, and no trade ban / professional interdiction of the applicant
(or the managing directors) or the clinical director, unless rehabilitated or the interdiction period has run. -/
def art20MayGrant (requirementsMet staffAdequate : Bool)
    (applicantBanned applicantRehabOrExpired : Bool)
    (directorBanned directorRehabOrExpired : Bool) : Bool :=
  requirementsMet && staffAdequate && (!applicantBanned || applicantRehabOrExpired) &&
  (!directorBanned || directorRehabOrExpired)

/-- Source: DL 142/2004 [corpo] art. 20 n.º 6 e 9 (vigor 1900-01-01). The licence is effective once the
utilisation licence is presented and the conformity declaration (after the art. 21 inspection and the clinical
staff list with certificates) is issued. -/
def art20Effective (utilisationLicencePresented inspected staffListWithCertificates : Bool) : Bool :=
  utilisationLicencePresented && inspected && staffListWithCertificates

/-- Source: DL 142/2004 [corpo] art. 20 n.º 7 e 8 (vigor 1900-01-01). Last day to present the utilisation
licence: two years from the ministerial despacho, plus six months if extended once on reasoned request. -/
def art20PresentationDeadline (despacho : Date) (extended : Bool) : Date :=
  addMonths despacho (24 + if extended then 6 else 0)

/-- Source: DL 142/2004 [corpo] art. 20 n.º 7 (vigor 1900-01-01). The licence has lapsed on `today` if the
utilisation licence was not presented by the deadline. -/
def art20Lapsed (despacho : Date) (extended : Bool) (presented : Option Date) (today : Date) : Bool :=
  let dl := art20PresentationDeadline despacho extended
  match presented with
  | some p => decide (dl < p) && decide (dl < today)
  | none => decide (dl < today)

theorem art20_extension_postpones_lapse :
    art20Lapsed ⟨2024, 1, 15⟩ false none ⟨2026, 3, 1⟩ = true ∧
    art20Lapsed ⟨2024, 1, 15⟩ true none ⟨2026, 3, 1⟩ = false := by decide +kernel

/-! ## Art. 21 — inspection notice -/

/-- Source: DL 142/2004 [corpo] art. 21 n.º 2 (vigor 1900-01-01). The municipality notified the delegado concelhio
de saúde at least 15 days before the inspection. -/
def art21NoticeTimely (notice inspection : Date) : Bool := decide (notice.addDays 15 ≤ inspection)

/-! ## Art. 22 — alterations -/

/-- Kinds of change under art. 22. -/
inductive Change | structural | nonStructural | newServices | holderChange
  deriving DecidableEq, Repr

/-- What art. 22 requires before the change. -/
inductive Requirement | fullLicensing | sendDescriptiveMemo | licenceAmendment | priorCommunicationAndAuthorisation
  deriving DecidableEq, Repr

/-- Source: DL 142/2004 [corpo] art. 22 n.º 1 a 4 (vigor 1900-01-01). Procedure required for each kind of change. -/
def art22Requirement : Change → Requirement
  | .structural => .fullLicensing
  | .nonStructural => .sendDescriptiveMemo
  | .newServices => .licenceAmendment
  | .holderChange => .priorCommunicationAndAuthorisation

/-- Source: DL 142/2004 [corpo] art. 22 n.º 4 (vigor 1900-01-01). Deadline for submitting the change of holder
to ministerial authorisation: 30 days from the prior communication. -/
def art22AuthorisationDeadline (communication : Date) : Date := communication.addDays 30

/-- Source: DL 142/2004 [corpo] art. 22 n.º 5 (vigor 1900-01-01). Breach of n.º 1-4 leads to suspension of the
licence (besides the contra-ordenação of art. 31 n.º 1 e)). -/
def art22Suspension (requirementMet : Bool) : Bool := !requirementMet

/-! ## Art. 24 — corrective measures -/

/-- Source: DL 142/2004 [corpo] art. 24 n.º 1 (vigor 1900-01-01). Corrective measures are proposed when the
inspection finds missing director or means that can be remedied. -/
def art24CorrectiveMeasures (missingDirectorOrMeans remediable : Bool) : Bool :=
  missingDirectorOrMeans && remediable

/-- Source: DL 142/2004 [corpo] art. 24 n.º 2 (vigor 1900-01-01). The period fixed by the despacho is valid only
if not above 180 days. -/
def art24PeriodValid (days : Nat) : Bool := decide (days ≤ 180)

/-- Source: DL 142/2004 [corpo] art. 24 n.º 2 (vigor 1900-01-01). Last day to start works / remedy. -/
def art24Deadline (despacho : Date) (days : Nat) : Date := despacho.addDays (min days 180)

/-! ## Art. 29 — technical evaluation committee -/

/-- Source: DL 142/2004 [corpo] art. 29 n.º 2 (vigor 1900-01-01). Number of entity representatives (a-g),
before any invited members under n.º 3. -/
def art29BaseMembers : Nat := 7

/-- Source: DL 142/2004 [corpo] art. 29 n.º 4 (vigor 1900-01-01). End of a member's three-year mandate (renewable). -/
def art29MandateEnd (start : Date) : Date := addMonths start 36

/-- Source: DL 142/2004 [corpo] art. 29 n.º 8 (vigor 1900-01-01). A deliberation passes by majority of the votes
of members present; on a tie the president's vote decides. -/
def art29Passes (yes no : Nat) (presidentVotesYes : Bool) : Bool :=
  decide (no < yes) || (yes == no && presidentVotesYes)

theorem art29_tie_president (n : Nat) (p : Bool) : art29Passes n n p = p := by
  cases p <;> simp [art29Passes]

/-- Source: DL 142/2004 [corpo] art. 29 n.º 5 f) (vigor 1900-01-01). Opinion on the final report within 60
consecutive days of its presentation. -/
def art29OpinionDeadline (presented : Date) : Date := presented.addDays 60

/-! ## Art. 31 — contra-ordenações -/

/-- Infractions of art. 31 n.º 1. -/
inductive Infraction
  | degradedCare          -- a)
  | breachArt20Or24n2     -- b)
  | publicHealthRisk      -- c)
  | breachArt8Or9         -- d)
  | breachArts12to17Or22  -- e)
  | breachArt25           -- f)
  deriving DecidableEq, Repr

/-- Legal nature of the establishment holder. -/
inductive Holder | singular | collective
  deriving DecidableEq, Repr

/-- Source: DL 142/2004 [corpo] art. 31 n.º 1 e 3 (vigor 1900-01-01). Coima frame (min, max) in cents for any
infraction of n.º 1; negligence halves both bounds. -/
def art31Frame (_i : Infraction) (h : Holder) (negligent : Bool) : Cents × Cents :=
  let (lo, hi) : Cents × Cents := match h with
    | .singular => (125000, 370000)
    | .collective => (400000, 4000000)
  if negligent then (lo / 2, hi / 2) else (lo, hi)

theorem art31_frames_disjoint (i j : Infraction) :
    (art31Frame i .singular false).2 < (art31Frame j .collective false).1 := by
  cases i <;> cases j <;> decide

theorem art31_negligent_collective_min_inside_singular (i : Infraction) :
    (art31Frame i .singular false).1 ≤ (art31Frame i .collective true).1 ∧
    (art31Frame i .collective true).1 ≤ (art31Frame i .singular false).2 := by
  cases i <;> decide

/-! ## Art. 32 — allocation of proceeds -/

/-- Source: DL 142/2004 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Shares (State, DGS, instructing entity) in
milli-percent. -/
def art32Shares : Rate × Rate × Rate := (60000, 20000, 20000)

/-- Source: DL 142/2004 [corpo] art. 32 n.º 3 (vigor 1900-01-01). Exact allocation of a coima `x`, in units of
`scaled` (10⁻⁵ cent). -/
def art32Allocation (x : Cents) : Int × Int × Int :=
  (scaled x art32Shares.1, scaled x art32Shares.2.1, scaled x art32Shares.2.2)

theorem art32_shares_sum (x : Cents) :
    (art32Allocation x).1 + (art32Allocation x).2.1 + (art32Allocation x).2.2 = scaled x 100000 := by
  simp only [art32Allocation, art32Shares, scaled]; omega

/-! ## Art. 33, 34 — accessory sanctions -/

/-- Source: DL 142/2004 [corpo] art. 33 n.º 1 (vigor 1900-01-01). Significant public-health risk from defects:
the delegate must open proceedings and propose suspension. -/
def art33SuspensionProposed (significantPublicHealthRisk : Bool) : Bool := significantPublicHealthRisk

/-- Source: DL 142/2004 [corpo] art. 33 n.º 3 (vigor 1900-01-01). Latest end of a licence suspension: two years
from the final conviction. -/
def art33MaxEnd (finalDecision : Date) : Date := addMonths finalDecision 24

/-- Source: DL 142/2004 [corpo] art. 34 n.º 1 (vigor 1900-01-01). Closure may be ordered for degraded care, grave
breach of medical practice/deontology, or failure to meet the art. 24 n.º 2 deadline. -/
def art34ClosureAvailable (degradedCare graveBreach missedArt24Deadline : Bool) : Bool :=
  degradedCare || graveBreach || missedArt24Deadline

/-- Source: DL 142/2004 [corpo] art. 34 n.º 3 (vigor 1900-01-01). Latest end of a closure: two years from the
final conviction. -/
def art34MaxEnd (finalDecision : Date) : Date := addMonths finalDecision 24

theorem art33_34_same_cap (d : Date) : art33MaxEnd d = art34MaxEnd d := rfl

/-! ## Art. 36 — transitional -/

/-- Source: DL 142/2004 [corpo] art. 36 n.º 2 (vigor 1900-01-01). Deadline (five years from entry into force)
for clinical directors with the hydrology course to seek the competence. -/
def art36DirectorDeadline : Date := addMonths entryIntoForce 60

/-- Source: DL 142/2004 [corpo] art. 36 n.º 5 (vigor 1900-01-01). Deadline (one year from entry into force) for
existing establishments to adapt to chapters II and IV. -/
def art36AdaptationDeadline : Date := addMonths entryIntoForce 12

/-- Source: DL 142/2004 [corpo] art. 36 n.º 3 e 4 (vigor 1900-01-01). An establishment operating at entry into
force may pursue an indication listed in the 1989 joint despacho (and later acts), or in the medical-hydrological
yearbooks / DGS inspection / other official Ministry of Health documents. -/
def art36IndicationAllowed (operatingAtEntry in1989Despacho inOfficialDocs : Bool) : Bool :=
  operatingAtEntry && (in1989Despacho || inOfficialDocs)

theorem art36_deadlines_spent :
    art36DirectorDeadline = ⟨2009, 7, 11⟩ ∧ art36AdaptationDeadline = ⟨2005, 7, 11⟩ ∧
    art36DirectorDeadline < snapshot := by decide +kernel

/-! ## Art. 37 — pending procedures -/

/-- Source: DL 142/2004 [corpo] art. 37 n.º 5 (vigor 1900-01-01). A pending application is rejected if not
regularised within one month of notification of the measures. -/
def art37Rejected (notified : Date) (regularised : Option Date) (today : Date) : Bool :=
  let dl := addMonths notified 1
  match regularised with
  | some r => decide (dl < r) && decide (dl < today)
  | none => decide (dl < today)

/-- Source: DL 142/2004 [corpo] art. 37 n.º 6 a 8 (vigor 1900-01-01). Provisional attribution of new indications
in pending cases: the resource is a natural mineral water and has proven traditional use, verified by a doctor
with recognised hydrology competence, after the committee's opinion. -/
def art37ProvisionalIndication (isNaturalMineralWater provenTradition verifiedByHydrologist committeeOpinion : Bool) :
    Bool :=
  isNaturalMineralWater && provenTradition && verifiedByHydrologist && committeeOpinion

end Law.Acts.DL_142_2004.P007
