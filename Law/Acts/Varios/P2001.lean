import Law.Common

/-!
# Varios batch 2001 — Portaria 126/2021, 62/2022, 61/2022, 167-B/2022, 198/2022, 10/2023, 318-B/2023

## Articles formalized (text read from `data/dre.sqlite3`)
* `Portaria 126/2021 [corpo] art. 2`: the purpose limit (n.º 1, "estritamente necessário", a named
  input), the time window of the consultation by process type (n.º 2 a)/b), with the extension for
  pending incidents/apensos), the channel (Citius, or any legal means when it is unavailable,
  n.º 3/6) and the 10-day reply deadline of the database holder (n.º 7).
* `Portaria 126/2021 [corpo] art. 5`: search keys (n.º 1) and the look-back window of n.º 7 (insolvency
  only; predial, comercial, automóvel registers: from 2 years before the start of the process to the
  date of the consultation).
* `Portaria 62/2022 [decreto] art. 2` (target public and priorities), `art. 3 n.º 2` (who may also run
  Portaria 183/2020 training) and `n.º 5` (Carta de Qualidade within 15 days of entry into force),
  `art. 7` (team composition, 80 % preferential allocation, school-promoter rules: coordinator ≠
  director, ≥ 28 weekly hours with 16 of teaching component), `art. 9` (3-year renewable
  authorisation, report ≥ 60 days before term, no fees), `art. 11` (grounds for extinction,
  90 consecutive days duties, archive custody), `art. 16` (entry into force 30 days after publication).
* `Portaria 61/2022 [decreto] art. 2` (RVCC eligibility), `art. 5` (positioning order), `art. 6 n.º 3`
  (partial certification must be complemented), `art. 11` (total certification needs a jury exam;
  evaluation by other trainers only below 50 % of the UC), `art. 13` (≥ 50 h complementary training,
  ≤ 25 h exam preparation), `art. 20` (entry into force; art. 17 on the next day).
* `Portaria 167-B/2022 [decreto] art. 2` (scope; contract within 3 months of designation), `art. 3`
  (objective weightings), `art. 4` (65 % / 35 % split of the annual prize), `art. 5` (EGP ceiling as a
  parameter, collective ceiling of half of the increase of the operating result, pro-rata reduction,
  25 % cumulative reductions), `art. 6` (bars on the annual prize and on the mandate component).
* `Portaria 198/2022 [decreto] art. 7` (135 % / 100 % uplift for children with disability), `art. 8`
  (12 months a year), `art. 9 n.º 3–6` (≥ 30 % of free places reserved, continuity to age 3,
  compulsory admission under protection measures, up to 2 extra children per room, 2 m² in berçário).
* `Portaria 10/2023 [corpo] art. 6` (7,68 € per pupil in 2023; IPC update possible from 2024-01-01).
* `Portaria 318-B/2023 [decreto] art. 4 n.º 1 f), g)` (time limits on what the BASE portal shows).

## Modelling choices
* Money in cents, rates in milli-percent (`Law.Common`). Products `Cents × Rate` are exact
  (units of 10⁻⁵ cent); no rounding is applied where the text gives none.
* "N dias" are calendar days via `Date.addDays`. "N meses/anos" use `addMonths` (same day of the
  target month, clamped to its last day); this is a modelling choice, no general counting rule is
  cited.
* Entry into force "30 dias após a sua publicação" (Portarias 62/2022 and 61/2022, both published
  2022-01-31 per the DB header) is publication + 30 days = 2022-03-02. Lei 74/98 art. 2 n.º 4 (read)
  only governs the default 5-day period of its n.º 2, so it is not applied here.
* Judgment-laden conditions ("estritamente necessário", "força maior", "situação de vulnerabilidade",
  ANQEP authorisation, ...) are named `Bool` inputs.
* Portaria 61/2022 art. 2: QNQ levels as `Nat`; «inferior» and «superior ao nível 5» are `<` and
  `>`.
* Portaria 62/2022 art. 7 n.º 8 b): "no mínimo, 28 horas ... das quais 16 horas são da componente
  letiva" read as ≥ 28 h in total and ≥ 16 h of teaching component (an "exactly 16" reading is
  possible; `teacherAllocationOk` is the permissive one).
* Portaria 167-B/2022 art. 5 n.º 7: "reduzido em 25 %, cumulativamente" has two readings — additive
  (25 % per situation off the original) and multiplicative (×0,75 per situation). Both are encoded;
  `reduction_readings_differ` shows they coincide for 0–1 situations and differ for 2–3
  (50 % vs 56,25 %, 25 % vs 42,1875 % of the prize kept). Order assumed: n.º 5/6 collective ceiling
  first, then n.º 7.

## Theorems
* `insolvency_window_closed_iff`: insolvency window closes exactly when the main decision is final
  and no incident is pending, or the pending incidents are also final.
* `lookback_only_insolvency`: n.º 7 gives a window only in insolvency for the three registers.
* `rvcc_level5_excluded`, `rvcc_level6_eligible`: see Findings.
* `basic_never_if_secondary_possible`: art. 5 n.º 3 ordering.
* `other_trainers_threshold_strict`: exactly 50 % of the UC already requires the jury.
* `weights_residual_bounds`: under art. 3 n.º 9, satisfaction and assistencial weights are each
  between 20 % and 30 %; `weights_feasible` gives a valid weighting.
* `components_sum`: 65 % + 35 % = the whole annual prize.
* `no_collective_prize_without_increase`: with no increase of the operating result, the art. 5 n.º 5
  ceiling is 0 even where art. 6 n.º 1 c) (only a *decrease* bars) does not apply.
* `reduction_readings_differ`.
* `uplift_creche_gt_ama`: creche uplift exceeds the ama one for any positive base.
* `extra_children_bounded`; examples check the n.º 6 report boundary (2025-04-02 ok, 04-03 late).

## Notes (not findings)
* Portaria 62/2022 art. 2 n.º 3 adds "ativos" with no age condition; whether an under-18 worker
  (excluded by n.º 1) is covered is not resolved by the text; encoded literally as an extra
  disjunct.
* Portaria 167-B/2022 art. 6 n.º 2 e) repeats n.º 1 d) with "nesse ano" in the mandate context; read
  as any year of the mandate is not stated, so it is a named input.
* Portaria 167-B/2022 art. 6 n.º 1 c) bars the prize when the operating result falls; equal result is
  not barred but art. 5 n.º 5 then caps the total at 0 — consistent, no gap.
* Portaria 198/2022 art. 9 n.º 2: admission criteria are in the annex, not in this article.
* Portaria 10/2023 art. 6 a) is limited by its own words to 2023; b) remains operative.

## Findings
* `rvcc_level5_excluded`, `rvcc_level6_eligible`: Portaria 61/2022 art. 2 leaves out the adult who
  holds exactly level 5 of the QNQ. N.º 1 admits those «com nível de qualificação do QNQ inferior ao
  nível 5», and n.º 2 those with a level «superior ao nível 5 que procurem obter uma qualificação
  profissional». Both words exclude level 5 itself, and arts. 1, 3, 4 and 5 admit nobody by another
  way. So the holder of level 6 who seeks a professional qualification can be a candidate, and the
  holder of level 5 who seeks the same cannot.

## Left out
* Portaria 126/2021 art. 2 the purposes of n.º 1 a)-d) and n.ºs 4-5 (correction of data, access by
  registration); art. 5 n.ºs 2-6 and 8-9 (what each database discloses, protocols).
* Portaria 62/2022 art. 3 n.ºs 1, 3 and 4 (tasks, quality); art. 7 n.ºs 3-6 (tasks of each member;
  n.º 2 is revoked); art. 9 n.ºs 1-4 (who can promote a centre, competence, tender); art. 11 n.º 3
  (competence) and n.º 4 (upkeep of the archive).
* Portaria 61/2022 art. 2 the relevant learning of n.º 1; art. 5 n.ºs 1 and 4 (path of the
  candidate, incentive to go on); art. 6 n.ºs 1, 2 and 4 (guidance, flexible use); art. 11 n.ºs 1-3,
  5-7 and 10 (kinds of certificate, content of the exams, videoconference); art. 13 n.ºs 1 and 4-6
  (who trains and how, follow-up).
* Portaria 167-B/2022 art. 2 n.º 3 (model contract); art. 3 n.ºs 1-5, 7 and 10-13 (content, review
  and approval of the objectives); art. 4 n.º 1 and art. 5 n.ºs 1-3 (the prize follows the degree of
  achievement, by the annex; procedure).
* Portaria 198/2022 art. 9 n.ºs 1-2 (social assessment, criteria of the annex).
* Portaria 318-B/2023 art. 4 n.º 1 a)-e), h) and i) and n.ºs 2-5 (contents of the portal).
-/

namespace Law.Acts.Varios.P2001

open Law

/-! ## Date helpers (local) -/

/-- Add `k` months: same day in the target month, clamped to its last day. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) + k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` months (same clamping). -/
def subMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.y * 12 + (t.m - 1) - k
  let y := m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Subtract `k` calendar days. -/
def subDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## Portaria 126/2021 art. 2 -/

inductive ProcKind
  | per            -- processo especial de revitalização
  | peap           -- processo especial para acordo de pagamento
  | insolvencia
  deriving DecidableEq, Repr

structure ConsultState where
  kind : ProcKind
  /-- PER/PEAP: the process has been closed ("encerramento"). -/
  closed : Bool
  /-- Insolvency: the decision ending the main process is final (trânsito em julgado). -/
  mainFinal : Bool
  /-- Incidents or apensos not yet closed at the date the main decision became final. -/
  pendingIncidents : Bool
  /-- The decisions ending those incidents/apensos are final. -/
  incidentsFinal : Bool
  deriving Repr

/-- Source: Portaria 126/2021 [corpo] art. 2 n.º 2 (vigor 1900-01-01). The consultation may take place
only until closure (PER/PEAP, a)) or until the final decision of the main process, extended to the
final decision of incidents/apensos still pending (insolvency, b)). -/
def windowOpen (s : ConsultState) : Bool :=
  match s.kind with
  | .per | .peap => !s.closed
  | .insolvencia => !s.mainFinal || (s.pendingIncidents && !s.incidentsFinal)

/-- Source: Portaria 126/2021 [corpo] art. 2 n.º 1 (vigor 1900-01-01). Direct consultation by the
administrador judicial is limited to what is strictly necessary for his legal competences (named
judgment input), and must be within the n.º 2 window. -/
def consultAllowed (strictlyNecessary : Bool) (s : ConsultState) : Bool :=
  strictlyNecessary && windowOpen s

inductive Channel | citius | otherLegalMeans
  deriving DecidableEq, Repr

/-- Source: Portaria 126/2021 [corpo] art. 2 n.º 3 (vigor 1900-01-01). The consultation is made through
Citius; n.º 6: any legally admissible means only when the system is unavailable. -/
def channelAllowed (systemUnavailable : Bool) : Channel → Bool
  | .citius => true
  | .otherLegalMeans => systemUnavailable

/-- Source: Portaria 126/2021 [corpo] art. 2 n.º 7 (vigor 1900-01-01). The database holder supplies the
elements within at most 10 days (calendar days, modelling choice). -/
def replyOnTime (requested supplied : Date) : Bool :=
  decide (supplied ≤ Date.addDays requested 10)

theorem insolvency_window_closed_iff (s : ConsultState) (h : s.kind = .insolvencia) :
    windowOpen s = false ↔ s.mainFinal = true ∧ (s.pendingIncidents = false ∨ s.incidentsFinal = true) := by
  unfold windowOpen; rw [h]
  cases s.mainFinal <;> cases s.pendingIncidents <;> cases s.incidentsFinal <;> simp

/-! ## Portaria 126/2021 art. 5 -/

inductive Register | civil | predial | comercial | automovel | rnpc
  deriving DecidableEq, Repr

inductive SearchKey | name | civilId | nif | plate
  deriving DecidableEq, Repr

/-- Source: Portaria 126/2021 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Direct consultation of the
registers is made by name, civil identification number, tax number or registration plate. -/
def searchKeyAllowed (_ : Register) (_ : SearchKey) : Bool := true

/-- Source: Portaria 126/2021 [corpo] art. 5 n.º 7 (vigor 1900-01-01). In insolvency, consultation of the
predial, comercial and automóvel registers covers the period from 2 years before the start of the
process to the date of the consultation. Outside that case n.º 7 sets no window (`none`). -/
def lookback (kind : ProcKind) (r : Register) (start consult : Date) : Option (Date × Date) :=
  if kind = .insolvencia ∧ (r = .predial ∨ r = .comercial ∨ r = .automovel) then
    some (subMonths start 24, consult)
  else none

theorem lookback_only_insolvency (k : ProcKind) (r : Register) (s c : Date)
    (h : (lookback k r s c).isSome) : k = .insolvencia := by
  unfold lookback at h
  split at h
  · rename_i hc; exact hc.1
  · simp at h

example : lookback .insolvencia .predial ⟨2024, 3, 15⟩ ⟨2024, 6, 1⟩ =
    some (⟨2022, 3, 15⟩, ⟨2024, 6, 1⟩) := by decide

/-! ## Portaria 62/2022 art. 2 -/

structure QualifCandidate where
  age : Nat
  studying : Bool
  working : Bool
  /-- "excecionalmente" — the exceptional admission of a young person (judgment). -/
  exceptionalYoung : Bool
  /-- n.º 3: active with needs of professional updating/reconversion. -/
  activeNeedingUpdate : Bool
  secondaryComplete : Bool
  basicComplete : Bool
  lowLiteracy : Bool
  incompletePath : Bool
  deriving Repr

/-- Source: Portaria 62/2022 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Targets: adults aged ≥ 18 and,
exceptionally, young people neither in education/training nor working; n.º 3 adds active persons
needing updating or reconversion. -/
def qualificaTarget (c : QualifCandidate) : Bool :=
  decide (18 ≤ c.age) || (c.exceptionalYoung && !c.studying && !c.working) || c.activeNeedingUpdate

/-- Source: Portaria 62/2022 [decreto] art. 2 n.º 2 (vigor 1900-01-01). Priority targets: without
complete secondary, with low schooling (no complete basic), illiterate/very low literacy, or with
incomplete qualification paths. -/
def qualificaPriority (c : QualifCandidate) : Bool :=
  qualificaTarget c &&
    (!c.secondaryComplete || !c.basicComplete || c.lowLiteracy || c.incompletePath)

/-! ## Portaria 62/2022 art. 3 -/

/-- Source: Portaria 62/2022 [decreto] art. 3 n.º 2 (vigor 1900-01-01). Centres may also run Portaria
183/2020 training if the promoter is DGERT-certified, or by its nature needs no certification and its
founding act contemplates training activity. -/
def mayRunP183Training (dgertCertified exemptByNature charterCoversTraining : Bool) : Bool :=
  dgertCertified || (exemptByNature && charterCoversTraining)

/-- Source: Portaria 62/2022 [decreto] art. 16 (vigor 1900-01-01). Entry into force 30 days after
publication (2022-01-31). -/
def p62EntryIntoForce : Date := Date.addDays ⟨2022, 1, 31⟩ 30

example : p62EntryIntoForce = ⟨2022, 3, 2⟩ := by decide

/-- Source: Portaria 62/2022 [decreto] art. 3 n.º 5 (vigor 1900-01-01). ANQEP publishes the Carta de
Qualidade within 15 days of the portaria's entry into force. -/
def cartaOnTime (published : Date) : Bool :=
  decide (published ≤ Date.addDays p62EntryIntoForce 15)

/-! ## Portaria 62/2022 art. 7 -/

structure Team where
  coordinators : Nat
  technicians : Nat
  trainers : Nat
  administrative : Nat
  deriving Repr

/-- Source: Portaria 62/2022 [decreto] art. 7 n.º 1 (vigor 2023-01-10). One coordinator, technicians
(≥ 1), trainers/teachers (≥ 1) and one administrative technician. -/
def teamComplete (t : Team) : Bool :=
  t.coordinators == 1 && 1 ≤ t.technicians && 1 ≤ t.trainers && t.administrative == 1

/-- Source: Portaria 62/2022 [decreto] art. 7 n.º 7 (vigor 2023-01-10). Preferential (not binding)
allocation of promoter staff: not less than 80 % of normal working time (milli-percent). -/
def preferredAllocation (share : Rate) : Bool := decide (80000 ≤ share)

/-- Source: Portaria 62/2022 [decreto] art. 7 n.º 8 a) (vigor 2023-01-10). With a school promoter, the
coordinator cannot also be the school (cluster) director. -/
def schoolCoordinatorOk (schoolPromoter isDirector : Bool) : Bool :=
  !schoolPromoter || !isDirector

/-- Source: Portaria 62/2022 [decreto] art. 7 n.º 8 b) (vigor 2023-01-10). Teachers with crédito horário
in a school-promoted centre: at least 28 weekly hours to the centre, 16 of them teaching component. -/
def teacherAllocationOk (weeklyHours teachingHours : Nat) : Bool :=
  decide (28 ≤ weeklyHours ∧ 16 ≤ teachingHours ∧ teachingHours ≤ weeklyHours)

/-! ## Portaria 62/2022 art. 9 -/

/-- Source: Portaria 62/2022 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Authorisation for three years,
renewable for equal periods (`renewals` already granted). -/
def authorisationEnd (start : Date) (renewals : Nat) : Date := addMonths start (36 * (renewals + 1))

/-- Source: Portaria 62/2022 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Renewal requires an activity
report sent up to 60 days before the end of the authorisation. -/
def renewalReportOnTime (authEnd sent : Date) : Bool :=
  decide (sent ≤ subDays authEnd 60)

/-- Source: Portaria 62/2022 [decreto] art. 9 n.º 7 (vigor 1900-01-01). No price may be charged to the
targets for enrolment or any service. -/
def feeLawful (fee : Cents) : Bool := fee == 0

example : authorisationEnd ⟨2022, 6, 1⟩ 0 = ⟨2025, 6, 1⟩ := by decide
example : renewalReportOnTime ⟨2025, 6, 1⟩ ⟨2025, 4, 2⟩ = true := by decide
example : renewalReportOnTime ⟨2025, 6, 1⟩ ⟨2025, 4, 3⟩ = false := by decide

/-! ## Portaria 62/2022 art. 11 -/

inductive ExtinctionGround | breach | inefficiency | nonRenewal | promoterRequest
  deriving DecidableEq, Repr

/-- Source: Portaria 62/2022 [decreto] art. 11 n.º 1 (vigor 1900-01-01). ANQEP may extinguish a centre
only on one of the listed grounds (`none` = no ground). -/
def mayExtinguish : Option ExtinctionGround → Bool
  | some _ => true
  | none => false

/-- Source: Portaria 62/2022 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Within 90 consecutive days from
publication of the extinction decision the promoter transfers candidates and secures SIGO records. -/
def transferDeadline (published : Date) : Date := Date.addDays published 90

inductive Custodian | successor | anqep
  deriving DecidableEq, Repr

/-- Source: Portaria 62/2022 [decreto] art. 11 n.º 5 (vigor 1900-01-01). If the promoter is
extinguished, the archive goes to its successor or, if none, to ANQEP, within 90 days of cessation. -/
def archiveCustodian (hasSuccessor : Bool) : Custodian :=
  if hasSuccessor then .successor else .anqep

/-- Source: Portaria 62/2022 [decreto] art. 11 n.º 5 (vigor 1900-01-01). The 90-day handover deadline
counted from cessation of activity. -/
def archiveDeadline (cessation : Date) : Date := Date.addDays cessation 90

/-! ## Portaria 61/2022 art. 2 -/

structure RvccCandidate where
  age : Nat
  /-- QNQ level held. -/
  level : Nat
  seeksProfessionalQual : Bool
  yearsExperience : Nat
  /-- ANQEP authorisation (specific publics, social vulnerability). -/
  anqepAuthorised : Bool
  deriving Repr

/-- Source: Portaria 61/2022 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Adults ≥ 18 with QNQ level
below 5; n.º 2: adults ≥ 18 with level above 5 seeking a professional qualification; n.º 3: up to 23
inclusive only with ≥ 3 years of professional experience unless authorised by ANQEP. -/
def rvccEligible (c : RvccCandidate) : Bool :=
  decide (18 ≤ c.age) &&
  (decide (c.level < 5) || (decide (5 < c.level) && c.seeksProfessionalQual)) &&
  (decide (23 < c.age) || decide (3 ≤ c.yearsExperience) || c.anqepAuthorised)

/-- Finding: neither n.º 1 («inferior ao nível 5») nor n.º 2 («superior ao nível 5») admits the
holder of exactly level 5. -/
theorem rvcc_level5_excluded (c : RvccCandidate) (h : c.level = 5) : rvccEligible c = false := by
  simp [rvccEligible, h]

/-- Finding: with the same aim, level 6 is admitted and level 5 is not, even with experience and the
authorisation of ANQEP. -/
theorem rvcc_level6_eligible :
    rvccEligible ⟨30, 6, true, 0, false⟩ = true ∧ rvccEligible ⟨30, 5, true, 10, true⟩ = false := by
  decide

/-! ## Portaria 61/2022 art. 5 -/

/-- Source: Portaria 61/2022 [decreto] art. 5 n.º 2 (vigor 1900-01-01). Without secondary schooling, the
secondary-level (or level-4 double certification) RVCC must be assessed. -/
def mustAssessSecondary (hasSecondary : Bool) : Bool := !hasSecondary

/-- Source: Portaria 61/2022 [decreto] art. 5 n.º 3 (vigor 1900-01-01). Basic-level (or level-2 double
certification) RVCC only when the candidate cannot access the secondary one. -/
def mayPositionBasic (hasSecondary canAccessSecondary : Bool) : Bool :=
  !hasSecondary && !canAccessSecondary

/-- Source: Portaria 61/2022 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Level-5 RVCC certification is
conditional on the candidate obtaining the secondary level. -/
def level5CertAllowed (hasSecondary : Bool) : Bool := hasSecondary

/-- Source: Portaria 61/2022 [decreto] art. 5 n.º 6 (vigor 1900-01-01). Professional experience matching
a CNQ qualification without the corresponding school qualification → double-certification RVCC. -/
def orientToDouble (profMatch hasSchoolQual : Bool) : Bool := profMatch && !hasSchoolQual

theorem basic_never_if_secondary_possible (hs : Bool) :
    mayPositionBasic hs true = false := by cases hs <;> rfl

/-! ## Portaria 61/2022 art. 6 -/

/-- Source: Portaria 61/2022 [decreto] art. 6 n.º 3 (vigor 1900-01-01). A partial certification must be
complemented by an adult education/training modality to complete the qualification. -/
def qualificationCompleted (partialCert complemented : Bool) : Bool :=
  !partialCert || complemented

/-! ## Portaria 61/2022 art. 11 -/

inductive CertMethod | juryExam | otherTrainers
  deriving DecidableEq, Repr

/-- Source: Portaria 61/2022 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Total certification requires a
jury exam; n.º 8–9: partial certification by jury exam, or by different trainers only when the UC to
certify are less than 50 % of the referential's UC. -/
def certMethodAllowed (total : Bool) (ucToCertify ucTotal : Nat) : CertMethod → Bool
  | .juryExam => true
  | .otherTrainers => !total && decide (2 * ucToCertify < ucTotal)

theorem other_trainers_threshold_strict (n : Nat) :
    certMethodAllowed false n (2 * n) .otherTrainers = false := by
  simp [certMethodAllowed]

/-! ## Portaria 61/2022 art. 13 -/

/-- Source: Portaria 61/2022 [decreto] art. 13 n.º 2 (vigor 1900-01-01). At least 50 hours of
complementary training; n.º 3: at most 25 hours of exam preparation by the centre team. -/
def trainingHoursOk (complementary examPrep : Nat) : Bool :=
  decide (50 ≤ complementary ∧ examPrep ≤ 25)

/-- Source: Portaria 61/2022 [decreto] art. 20 (vigor 1900-01-01). Entry into force 30 days after
publication (2022-01-31); art. 17 on the day after publication. -/
def p61EntryIntoForce (isArt17 : Bool) : Date :=
  if isArt17 then Date.addDays ⟨2022, 1, 31⟩ 1 else Date.addDays ⟨2022, 1, 31⟩ 30

example : p61EntryIntoForce false = ⟨2022, 3, 2⟩ ∧ p61EntryIntoForce true = ⟨2022, 2, 1⟩ := by decide

/-! ## Portaria 167-B/2022 art. 2 -/

/-- Source: Portaria 167-B/2022 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Applies to executive public
managers of SNS E.P.E. without a management contract at entry into force, and to all later
appointees. -/
def p167Applies (executiveInSnsEpe hadContract appointedLater : Bool) : Bool :=
  executiveInSnsEpe && (!hadContract || appointedLater)

/-- Source: Portaria 167-B/2022 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The management contract is
concluded within three months of designation. -/
def contractDeadline (designation : Date) : Date := addMonths designation 3

example : contractDeadline ⟨2023, 11, 30⟩ = ⟨2024, 2, 29⟩ := by decide

/-! ## Portaria 167-B/2022 art. 3 -/

structure Weights where
  strategic : Rate
  sectoral : Rate
  managerSpecific : Rate
  econFin : Rate
  operatingResult : Rate
  satisfaction : Rate
  assistencial : Rate
  deriving Repr

/-- Source: Portaria 167-B/2022 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Strategic, sectoral and
manager-specific objectives each weigh at least 25 % (groups may overlap, n.º 8); n.º 9: economic-
financial objectives jointly 50 %, of which the operating result ≥ 20 %; users' satisfaction ≥ 20 %;
assistencial activity within TMRG ≥ 20 % (the three n.º 9 groups within 100 %). -/
def weightsValid (w : Weights) : Prop :=
  25000 ≤ w.strategic ∧ 25000 ≤ w.sectoral ∧ 25000 ≤ w.managerSpecific ∧
  w.econFin = 50000 ∧ 20000 ≤ w.operatingResult ∧ w.operatingResult ≤ w.econFin ∧
  20000 ≤ w.satisfaction ∧ 20000 ≤ w.assistencial ∧
  w.econFin + w.satisfaction + w.assistencial ≤ 100000

theorem weights_residual_bounds (w : Weights) (h : weightsValid w) :
    w.satisfaction ≤ 30000 ∧ w.assistencial ≤ 30000 := by
  unfold weightsValid at h; unfold Rate at *; omega

theorem weights_feasible : weightsValid ⟨25000, 25000, 50000, 50000, 20000, 25000, 25000⟩ := by
  unfold weightsValid; decide

/-! ## Portaria 167-B/2022 art. 4 -/

/-- Source: Portaria 167-B/2022 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Exercise component: 65 % of
the annual prize, after approval of the year's accounts (exact, 10⁻⁵ cent). -/
def exerciseComponent (prize : Cents) : Int := scaled prize 65000

/-- Source: Portaria 167-B/2022 [decreto] art. 4 n.º 3 (vigor 1900-01-01). Mandate component: 35 % of the
annual prize of each year, after approval of the accounts of the third and last full year. -/
def mandateComponent (prize : Cents) : Int := scaled prize 35000

theorem components_sum (p : Cents) :
    exerciseComponent p + mandateComponent p = p * 100000 := by
  unfold exerciseComponent mandateComponent scaled; unfold Cents at *; omega

/-! ## Portaria 167-B/2022 art. 5 -/

/-- Source: Portaria 167-B/2022 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Individual prize may not
exceed the EGP art. 30 n.º 1 b) ceiling (parameter `egpCap`). -/
def individualCapped (prize egpCap : Cents) : Cents := min prize egpCap

/-- Source: Portaria 167-B/2022 [decreto] art. 5 n.º 5 (vigor 1900-01-01). The sum of the prizes may not
exceed half of the increase over the previous year of the operating result (net of impairments,
provisions, fair value). Stated as `2 · total ≤ increase` to stay exact. -/
def withinCollectiveCap (total opPrev opCur : Cents) : Prop :=
  2 * total ≤ opCur - opPrev

/-- Source: Portaria 167-B/2022 [decreto] art. 5 n.º 6 (vigor 1900-01-01). If exceeded, the total is
cut to the ceiling by the same percentage for every manager: prize × ceiling / total (integer
division; the text gives no rounding rule). -/
def proRata (prize total opPrev opCur : Cents) : Cents :=
  if 2 * total ≤ opCur - opPrev then prize
  else if opCur - opPrev ≤ 0 then 0
  else prize * (opCur - opPrev) / (2 * total)

theorem no_collective_prize_without_increase (total opPrev opCur : Cents)
    (hle : opCur ≤ opPrev) (hcap : withinCollectiveCap total opPrev opCur) : total ≤ 0 := by
  unfold withinCollectiveCap at hcap; unfold Cents at *; omega

/-- Source: Portaria 167-B/2022 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Share of the prize kept (ppm)
after `k` of the three 25 % reductions, additive reading of "cumulativamente". -/
def keptAdditive (k : Nat) : Int := 1000000 - 250000 * (min k 3 : Nat)

/-- Source: Portaria 167-B/2022 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Share of the prize kept (ppm)
after `k` of the three 25 % reductions, multiplicative reading (×0,75 each). -/
def keptMultiplicative : Nat → Int
  | 0 => 1000000
  | 1 => 750000
  | 2 => 562500
  | _ => 421875

/-- Number of n.º 7 situations a)–c) verified. -/
def reductionCount (perWorkerFell perAssetFell debtAbovePlan : Bool) : Nat :=
  (if perWorkerFell then 1 else 0) + (if perAssetFell then 1 else 0) + (if debtAbovePlan then 1 else 0)

theorem reduction_readings_differ :
    keptAdditive 0 = keptMultiplicative 0 ∧ keptAdditive 1 = keptMultiplicative 1 ∧
    keptAdditive 2 = 500000 ∧ keptMultiplicative 2 = 562500 ∧
    keptAdditive 3 = 250000 ∧ keptMultiplicative 3 = 421875 := by decide

/-! ## Portaria 167-B/2022 art. 6 -/

structure AnnualFacts where
  year : Nat
  entry : Date
  renewal : Bool
  papSubmittedOnTime : Bool
  opPrev : Cents
  opCur : Cents
  extraStateFunding : Bool
  fundingExempt : Bool   -- refinancing or previously authorised investment
  arrearsWorsened : Bool
  deriving Repr

/-- Source: Portaria 167-B/2022 [decreto] art. 6 n.º 1 (vigor 1900-01-01). The annual prize is not due
if: a) entry after the first four-month period (save renewal); b) PAO proposal not submitted on time;
c) operating result below the previous year's; d) extra State-budget funding (save refinancing /
authorised investment); e) arrears worsened. -/
def annualPrizeDue (f : AnnualFacts) : Prop :=
  ¬ (f.entry > (⟨f.year, 4, 30⟩ : Date) ∧ f.renewal = false) ∧
  f.papSubmittedOnTime = true ∧
  ¬ f.opCur < f.opPrev ∧
  ¬ (f.extraStateFunding = true ∧ f.fundingExempt = false) ∧
  f.arrearsWorsened = false

structure MandateFacts where
  fullMandate : Bool
  forceMajeureOrConvenience : Bool
  /-- Degree of achievement for the last year's objectives (milli-percent). -/
  grade : Rate
  opStart : Cents
  opLast : Cents
  equityStart : Int
  assetsStart : Int
  equityLast : Int
  assetsLast : Int
  extraStateFundingNotExempt : Bool
  tmrgImproved : Bool
  deriving Repr

/-- Source: Portaria 167-B/2022 [decreto] art. 6 n.º 2 (vigor 1900-01-01). The mandate component is not
due if: a) the mandate is not served in full (save force majeure / convenience); b) grade < 70 %;
c) last operating result below the start; d) equity/assets ratio decreased (adjusted values, assets
positive; compared by cross-multiplication); e) extra State funding; f) no improvement of TMRG. -/
def mandateComponentDue (m : MandateFacts) : Prop :=
  (m.fullMandate = true ∨ m.forceMajeureOrConvenience = true) ∧
  70000 ≤ m.grade ∧
  m.opStart ≤ m.opLast ∧
  m.equityStart * m.assetsLast ≤ m.equityLast * m.assetsStart ∧
  m.extraStateFundingNotExempt = false ∧
  m.tmrgImproved = true

/-! ## Portaria 198/2022 -/

/-- Source: Portaria 198/2022 [decreto] art. 7 n.º 1 (vigor 2022-07-28). Creche: value per child/month
for a child with disability is increased by 135 % of the value for children without (exact,
10⁻⁵ cent). -/
def crecheDisabilityValue (base : Cents) : Int := base * (100000 + 135000)

/-- Source: Portaria 198/2022 [decreto] art. 7 n.º 2 (vigor 2022-07-28). Creche familiar / ama: increase
of 100 %. -/
def amaDisabilityValue (base : Cents) : Int := base * (100000 + 100000)

theorem uplift_creche_gt_ama (b : Cents) (h : 0 < b) :
    amaDisabilityValue b < crecheDisabilityValue b := by
  unfold amaDisabilityValue crecheDisabilityValue; unfold Cents at *; omega

/-- Source: Portaria 198/2022 [decreto] art. 8 (vigor 1900-01-01). Financing up to 12 months a year. -/
def financedMonths (months : Nat) : Nat := min months 12

/-- Source: Portaria 198/2022 [decreto] art. 9 n.º 3 (vigor 1900-01-01). At least 30 % of the free places
go to children covered by Garantia para a Infância or abono up to the 3rd bracket. -/
def reservedShareOk (reserved freePlaces : Nat) : Bool := decide (3 * freePlaces ≤ 10 * reserved)

/-- Source: Portaria 198/2022 [decreto] art. 9 n.º 4 (vigor 1900-01-01). Continuity of attendance is
assured until 3 years of age (age in months). -/
def continuityAssured (ageMonths : Nat) : Bool := decide (ageMonths < 36)

/-- Source: Portaria 198/2022 [decreto] art. 9 n.º 5 (vigor 1900-01-01). Children under a CPCJ/court
protection measure indicating creche have compulsory admission, even with an extra place. -/
def admissionCompulsory (protectionMeasure indicatesCreche : Bool) : Bool :=
  protectionMeasure && indicatesCreche

inductive AgeGroup | bercario | walkingTo24 | from24To36
  deriving DecidableEq, Repr

/-- Source: Portaria 198/2022 [decreto] art. 9 n.º 6 (vigor 1900-01-01). Up to two extra children per
room, only to comply with n.º 5 and with no offer in another creche of the area; in berçário a
minimum of 2 m² per child (area in 1/100 m²). -/
def extraChildrenAllowed (extra : Nat) (forN5 noOtherOffer : Bool) (g : AgeGroup)
    (areaCm2x100 children : Nat) : Bool :=
  decide (extra ≤ 2) && forN5 && noOtherOffer &&
    (g != .bercario || decide (200 * children ≤ areaCm2x100))

theorem extra_children_bounded (e : Nat) (a b : Bool) (g : AgeGroup) (ar c : Nat)
    (h : extraChildrenAllowed e a b g ar c = true) : e ≤ 2 := by
  unfold extraChildrenAllowed at h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.1.1

/-! ## Portaria 10/2023 art. 6 -/

/-- Source: Portaria 10/2023 [corpo] art. 6 a) (vigor 2023-08-18). During 2023 the equipment transfer is
7,68 € per pupil (cents); otherwise `none` (amount from the preceding articles / update). -/
def equipmentPerPupil2023 (year : Nat) : Option Cents :=
  if year = 2023 then some 768 else none

/-- Source: Portaria 10/2023 [corpo] art. 6 b) (vigor 2023-08-18). From 2024-01-01 the transfer may be
updated by the previous year's average annual CPI change (milli-percent); returns the maximum updated
amount (exact, 10⁻⁵ cent), or `none` before 2024. -/
def equipmentUpdated (year : Nat) (prev : Cents) (cpi : Rate) : Option Int :=
  if 2024 ≤ year then some (prev * (100000 + cpi)) else none

/-! ## Portaria 318-B/2023 art. 4 -/

/-- Source: Portaria 318-B/2023 [decreto] art. 4 n.º 1 f) (vigor 1900-01-01). Final decisions imposing
the prohibition of participation are shown during the prohibition period. -/
def sanctionShown (banStart banEnd today : Date) : Bool :=
  decide (banStart ≤ today ∧ today ≤ banEnd)

/-- Source: Portaria 318-B/2023 [decreto] art. 4 n.º 1 g) (vigor 1900-01-01). Objective contract
modifications stay available until six months after extinction of the contract. -/
def modificationShown (extinction : Option Date) (today : Date) : Bool :=
  match extinction with
  | none => true
  | some e => decide (today ≤ addMonths e 6)

end Law.Acts.Varios.P2001
