import Law.Common
import Law.Prazos.Counting
import Law.Civil.GeralObrigacoes

/-!
# Varios batch 1968 — DLR 13/2021/M (non-teaching school staff, Madeira), DLR 26/2021/A (Azores
master's grants for teachers), DLR 6/2022/A (IVV Açores), DL 625/71 (petroleum taxation),
DL 287/83 (temporary registration of bareboat-chartered ships)

## Articles formalized (text read from `data/dre.sqlite3`)
* DLR 13/2021/M art. 13-A (coordinator of school administrative services: exclusion of 1.º ciclo
  schools, one-school-year renewable term, 60-day notice, 45 % BRAP supplement × 12, one per school,
  substitute paid), art. 15 (yearly June–July assignment, lexicographic priority, 30 working days for
  the list, extraordinary assignment), art. 19 (substitution when absence > 30 days; vacancy),
  art. 28 (disciplinary effects on fixed-term staff), art. 30 (career transition, 49 € minimum first
  increment), art. 32 (5-year transitional recruitment window).
* DLR 26/2021/A art. 3 (application window), art. 4 (30 June deadline for the yearly cap),
  art. 6 (65 % of the regional minimum wage, Oct–Jul), art. 7 (obligations, 3-year cap),
  art. 10 (reimbursement triggers, illness exception), art. 11 (90 days, extension up to 3 years).
* DLR 6/2022/A art. 7 (appointment ban, 3-year mandate, 3-month renunciation notice), art. 8
  (composition and pay of the conselho diretivo), art. 11 (CD meetings, no abstentions), art. 18
  (conselho consultivo meetings, one-third request), art. 21-E (internal competition: eligibility,
  method, 30-day opening deadline), art. 26 (60-day regulation deadline).
* DL 625/1971 art. 2 (surface rent band per km² or fraction), art. 3 (royalty rates), art. 4 (45 %
  petroleum income tax, cap on the depreciation of the cost of the concession, PRJ cap, loss
  carry-forward, credit), art. 7 (customs exemption and 6-month temporary import).
* DL 287/1983 art. 1 (temporary registration, ≤ 5 years, extendable).

## Modelling choices
* Months/years are counted with `Law.Civil.GeralObrigacoes.addMonths/addYears` (corresponding day,
  clamped to month end); days with `Date.addDays`. Working days (art. 15 n.º 6) are an input count:
  no holiday calendar.
  Notices are counted back from the act (`mesesAntes`, in `renunciationValid`): the last day is the
  corresponding one, or the end of that month.
* DLR 13/2021/M entry into force: art. 37 "no dia seguinte ao da sua publicação", publication
  2021-06-09 (DB header) → 2021-06-10.
* DLR 6/2022/A art. 26: publication 2022-03-22 (DB header); 60 calendar days → 2022-05-21.
* DLR 6/2022/A art. 21-E was added by DLR 5/2025/A (in force 2025-01-21, per the DB `amended_by`
  field); "presente diploma" in n.º 5 is left as a parameter `entry` (it may mean either act).
* Percentages are exact: `Law.scaled` (milli-percent, units of 10⁻⁵ cent). DL 625/71 royalty rates
  (12,5 %, 16 2/3 %, 24 %) are exact fractions (1/8, 1/6, 6/25).
* Escudo amounts (DL 625/71 art. 2) in centavos.
* Judgment inputs ("decisão fundamentada", "casos devidamente fundamentados", "doença clinicamente
  comprovada", "situação económica não lhe permite") are named `Bool` inputs.

## Theorems
* `coordinator_and_substitute_both_paid`: during the coordinator's absence n.º 2 and n.º 4 together
  give two supplements for one post (n.º 3 caps coordinators, not supplements). See notes.
* `priority_age_last`: age decides only when SIADAP, career time and distance all tie.
* `art30_gap_below_first`: with a monotone level→amount table, a worker paid below the first position
  of the new category has no position satisfying both constraints of art. 30 n.º 2, 2.º segmento.
* `art32_window_closed_at_snapshot`: the 5-year window (until 2026-06-10) is closed at the snapshot.
* `grant_months_ten`: art. 6 pays exactly 10 monthly instalments a year.
* `failures_illness_excused`, `one_failure_no_refund`: art. 10.
* `art11_readings_differ`: art. 11 n.º 2 "até ao limite de três anos" read from the fact or from the
  end of the 90 days differs by 90 days.
* `art26_deadline_value`, `art7_mandate_example`.
* `royalty_after_approval_lower`, `gasoline_ge_crude`: art. 3 rates fall after plan approval and
  natural gasoline is never below crude.
* `prj_keeps_60pct`: a PRJ within the cap leaves at least 60 % of the pre-PRJ taxable income;
  `tax_nonneg`: the n.º 9 credit never makes the tax negative; `loss_expires_after_five`.
* `rent_fraction_cliff`: 1 m² over a whole km² costs a full extra km² of rent.

## Notes (not findings)
* DLR 13/2021/M art. 13-A n.º 4 refers to "o suplemento remuneratório previsto no número anterior"
  but the supplement is in n.º 2 (n.º 3 is the staffing cap): the label identifies it unambiguously,
  so the slip changes nothing.
* Art. 13-A n.º 2/n.º 4: nothing says the absent coordinator loses the supplement, so two are payable
  during an absence (`coordinator_and_substitute_both_paid`). This may well be intended; not claimed
  as a finding.
* Art. 15 n.º 4 d) requires the aviso to state "critérios de desempate", while n.º 5 already fixes the
  priority order; the aviso's criteria can only matter after all four n.º 5 criteria tie.
* Art. 30 n.º 2: if the current pay is below the first position of the Técnico de Apoio à Infância
  category, the "falta de identidade" branch is unsatisfiable (`art30_gap_below_first`). Whether this
  case arises depends on Anexo II, which is "ver documento original" in the DB, so it is not claimed.
* DLR 26/2021/A art. 12 (2021-2022 only) is triaged `superseded`.
* DL 625/71 amounts are in escudos (pre-euro); art. 2 n.º 2 allows a 3-yearly update, not modelled.

## Findings
None.

## Left out
Numbers that no definition encodes: appointments, procedure and references to other acts.
* DLR 13/2021/M: 13-A n.º 5; 15 n.ºs 2 to 4 and 7; 19 n.º 2; 30 n.ºs 1, 4 and 5.
* DLR 6/2022/A: 7 n.ºs 1, 2, 5 to 7, 9 and 10; 8 n.ºs 4, 6 and 7; 11 n.ºs 3 and 4; 18 n.ºs 2 and 3;
  21-E n.º 2.
* DL 625/1971: 2 n.º 2 (update of the rent every three years); 4 n.ºs 2 to 5, 6 except g), and 7
  (what counts as income and as cost; n.º 6-A is encoded). The taxable income is an input here. 7
  n.ºs 1 and 2 (agreement of the Secretary of State and jurisdiction over the installations).
-/

namespace Law.Acts.Varios.P1968

open Law
open Law.Prazos (mesesAntes)
open Law.Civil.GeralObrigacoes (addMonths addYears)

/-! ## DLR 13/2021/M art. 13-A — coordenador dos serviços administrativos escolares -/

inductive SchoolKind
  | primeiroCiclo     -- 1.º ciclo, with or without pre-school / creche
  | other
  deriving DecidableEq, Repr

inductive Career
  | assistenteTecnico
  | tecnicoSuperior
  | assistenteOperacional
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 13/2021/M [decreto] art. 13-A n.º 1 (vigor 2023-07-27). Schools that have a coordinator (all but 1.º ciclo) and who may be appointed (assistente técnico or técnico superior). -/
def hasCoordinator (s : SchoolKind) : Bool := s != .primeiroCiclo

def coordinatorEligible (c : Career) : Bool :=
  c == .assistenteTecnico || c == .tecnicoSuperior

/-- Source: DLR 13/2021/M [decreto] art. 13-A n.º 1 (vigor 2023-07-27). Termination of the commission: by the director with a reasoned decision, or at the worker's request, in both cases with at least 60 days' notice. -/
def terminationValid (byDirector reasoned : Bool) (notice cessation : Date) : Bool :=
  (!byDirector || reasoned) && decide (notice.addDays 60 ≤ cessation)

/-- Source: DLR 13/2021/M [decreto] art. 13-A n.º 2 (vigor 2023-07-27). Monthly supplement = 45 % of the BRAP (result in 10⁻⁵ cent), paid 12 months a year. -/
def supplementMonthly (brap : Cents) : Int := scaled brap 45000

def supplementAnnual (brap : Cents) : Int := 12 * supplementMonthly brap

/-- Source: DLR 13/2021/M [decreto] art. 13-A n.º 3 (vigor 2023-07-27). At most one coordinator per school organisation. -/
def staffingOk (coordinators : Nat) : Bool := coordinators ≤ 1

/-- Source: DLR 13/2021/M [decreto] art. 13-A n.º 4 (vigor 2023-07-27). Supplements payable in a month: the coordinator's (n.º 2, 12 months a year, no loss on absence stated) plus the substitute's while the coordinator is absent. -/
def supplementsPayable (coordinatorAbsent : Bool) : Nat :=
  1 + (if coordinatorAbsent then 1 else 0)

theorem coordinator_and_substitute_both_paid :
    staffingOk 1 = true ∧ supplementsPayable true = 2 := by decide

/-! ## DLR 13/2021/M art. 15 — afetação -/

/-- Source: DLR 13/2021/M [decreto] art. 15 n.º 1 (vigor 1900-01-01). Ordinary assignment takes place in June–July. -/
def ordinaryWindow (d : Date) : Bool := d.m == 6 || d.m == 7

/-- Source: DLR 13/2021/M [decreto] art. 15 n.º 8 (vigor 1900-01-01). Assignment is lawful in the June–July window, or outside it as extraordinary assignment if reasoned, requested by the worker or proposed by the Delegado Escolar, and authorised by the Diretor Regional. -/
def assignmentAllowed (d : Date) (reasoned workerRequest delegateProposal authorised : Bool) : Bool :=
  ordinaryWindow d || (reasoned && (workerRequest || delegateProposal) && authorised)

structure Candidate where
  siadap : Nat          -- last SIADAP grade, scaled (higher is better)
  careerDays : Nat      -- service time in the career
  distance : Nat        -- distance from residence to the school
  birth : Date          -- earlier birth = older
  deriving Repr

/-- Source: DLR 13/2021/M [decreto] art. 15 n.º 5 (vigor 1900-01-01). Lexicographic priority: a) higher SIADAP, b) more career time, c) closer residence, d) older. -/
def ranksAbove (a b : Candidate) : Bool :=
  if a.siadap != b.siadap then a.siadap > b.siadap
  else if a.careerDays != b.careerDays then a.careerDays > b.careerDays
  else if a.distance != b.distance then a.distance < b.distance
  else decide (a.birth < b.birth)

theorem priority_age_last (a b : Candidate) (h : ranksAbove a b = true)
    (hb : b.birth ≤ a.birth) :
    a.siadap > b.siadap ∨ (a.siadap = b.siadap ∧ (a.careerDays > b.careerDays ∨
      (a.careerDays = b.careerDays ∧ a.distance < b.distance))) := by
  unfold ranksAbove at h
  by_cases h1 : a.siadap = b.siadap
  · by_cases h2 : a.careerDays = b.careerDays
    · by_cases h3 : a.distance = b.distance
      · simp [h1, h2, h3] at h
        have k1 : a.birth.key < b.birth.key := h
        have k2 : b.birth.key ≤ a.birth.key := hb
        omega
      · simp [h1, h2, h3] at h; omega
    · simp [h1, h2] at h; omega
  · simp [h1] at h; omega

/-- Source: DLR 13/2021/M [decreto] art. 15 n.º 6 (vigor 1900-01-01). The jury's final list is due within 30 working days after the application deadline (input: working days elapsed). -/
def listOnTime (workingDaysElapsed : Nat) : Bool := workingDaysElapsed ≤ 30

/-! ## DLR 13/2021/M art. 19 — suplência e vacatura -/

/-- Source: DLR 13/2021/M [decreto] art. 19 n.º 1 (vigor 1900-01-01). A substitute from the assistente técnico career is designated when the head's absence is foreseen to exceed 30 days, or (n.º 2) the post is vacant (until it is filled). -/
def substituteRequired (foreseenAbsenceDays : Nat) (vacant : Bool) : Bool :=
  foreseenAbsenceDays > 30 || vacant

def substituteEligible (vacant : Bool) (c : Career) : Bool :=
  vacant || c == .assistenteTecnico

/-! ## DLR 13/2021/M art. 28 — sanções a contratados a termo -/

inductive Sanction
  | suspension
  | dismissal          -- despedimento ou demissão
  | other
  deriving DecidableEq, Repr

/-- Source: DLR 13/2021/M [decreto] art. 28 n.º 1 (vigor 1900-01-01). A suspension sanction on a fixed-term non-teaching worker prevents renewal of the contract. -/
def renewalBarred (s : Sanction) : Bool := s == .suspension

/-- Source: DLR 13/2021/M [decreto] art. 28 n.º 2 (vigor 1900-01-01). Dismissal makes the worker ineligible for school posts for 10 years from the sanction. -/
def ineligibleAt (s : Sanction) (sanctionDate d : Date) : Bool :=
  s == .dismissal && decide (sanctionDate ≤ d) && decide (d < addYears sanctionDate 10)

/-! ## DLR 13/2021/M art. 30 — transição de carreira -/

/-- Source: DLR 13/2021/M [decreto] art. 30 n.º 2 (vigor 1900-01-01). Transition: to the existing position whose amount equals the current base pay if there is one; otherwise to an automatically created intermediate position with that same amount (`none` = intermediate). -/
def transitionPosition (positions : List Cents) (pay : Cents) : Option Nat :=
  positions.findIdx? (· == pay)

/-- Source: DLR 13/2021/M [decreto] art. 30 n.º 3 (vigor 1900-01-01). First increment after transition from an intermediate position: at least 49 €. -/
def firstIncrement (intermediate : Bool) (current nextPosition : Cents) : Cents :=
  if intermediate then max (nextPosition - current) 4900 else nextPosition - current

/-- Art. 30 n.º 2, 2.º segmento requires level ≥ first position AND identical amount; under any
monotone level→amount table this is impossible when the current pay is below the first position. -/
theorem art30_gap_below_first (amount : Nat → Int) (mono : ∀ a b, a ≤ b → amount a ≤ amount b)
    (first : Nat) (pay : Int) (hlow : pay < amount first) :
    ¬ ∃ lvl, first ≤ lvl ∧ amount lvl = pay := by
  rintro ⟨l, hl, he⟩
  have := mono first l hl
  omega

/-! ## DLR 13/2021/M art. 32 — regime transitório de recrutamento -/

/-- Source: DLR 13/2021/M [decreto] art. 37 (vigor 1900-01-01). Entry into force: day after publication (2021-06-09). -/
def dlr13EntryIntoForce : Date := (⟨2021, 6, 9⟩ : Date).addDays 1

/-- Source: DLR 13/2021/M [decreto] art. 32 (vigor 1900-01-01). For 5 years from entry into force, candidates with compulsory schooling plus a listed specific course may apply (instead of the 12.º ano of art. 12 n.º 3). -/
def transitionalEligible (d : Date) (compulsorySchooling specificCourse : Bool) : Bool :=
  compulsorySchooling && specificCourse &&
    decide (dlr13EntryIntoForce ≤ d) && decide (d < addYears dlr13EntryIntoForce 5)

theorem art32_window_closed_at_snapshot (a b : Bool) :
    transitionalEligible snapshot a b = false := by
  unfold transitionalEligible; cases a <;> cases b <;> decide +kernel

/-! ## DLR 26/2021/A — bolsas para mestrado em ensino -/

/-- Source: DLR 26/2021/A [corpo] art. 3 (vigor 1900-01-01). Applications only between 1 Sep and 30 Nov, or up to 30 days after the deadline for first enrolment in the master's course. -/
def applicationOpen (d enrolmentDeadline : Date) : Bool :=
  (d.m ≥ 9 && d.m ≤ 11) || decide (d ≤ enrolmentDeadline.addDays 30)

/-- Source: DLR 26/2021/A [corpo] art. 4 (vigor 1900-01-01). The yearly cap per recruitment group is set by joint despacho by 30 June of that year. -/
def capDespachoOnTime (year : Nat) (d : Date) : Bool := decide (d ≤ ⟨year, 6, 30⟩)

/-- Source: DLR 26/2021/A [corpo] art. 6 (vigor 1900-01-01). Monthly grant = 65 % of the regional minimum monthly wage (10⁻⁵ cent), paid October to July inclusive. -/
def grantMonthly (rmmr : Cents) : Int := scaled rmmr 65000

def grantPaidIn (month : Nat) : Bool := month ≥ 10 || (1 ≤ month && month ≤ 7)

theorem grant_months_ten : ((List.range 12).map (· + 1)).countP grantPaidIn = 10 := by decide

/-- Source: DLR 26/2021/A [corpo] art. 7 (vigor 2024-12-31). Obligations: enrolment certificate each year; apply to the external competition right after the degree until entering the staff, for at most 3 years; accept the post obtained. -/
structure GrantHolder where
  certificatesDelivered : Bool
  appliedEachYearUntilStaffOr3y : Bool
  acceptedPost : Bool        -- true if no post offered

def obligationsMet (g : GrantHolder) : Bool :=
  g.certificatesDelivered && g.appliedEachYearUntilStaffOr3y && g.acceptedPost

/-- The duty to apply runs from the degree for at most 3 years. -/
def mustApplyAt (degree d : Date) (enteredStaff : Bool) : Bool :=
  !enteredStaff && decide (degree ≤ d) && decide (d < addYears degree 3)

structure Failure where
  illness : Bool              -- doença clinicamente comprovada
  repeatedAndPassed : Bool

/-- Source: DLR 26/2021/A [corpo] art. 10 (vigor 1900-01-01). Refund + compensation when an art. 7 obligation fails, the holder drops out, or fails more than one year; a failure for proven illness, repeated and passed, does not count (n.º 2). -/
def countedFailures (fs : List Failure) : Nat :=
  fs.countP (fun f => !(f.illness && f.repeatedAndPassed))

def refundDue (g : GrantHolder) (droppedOut : Bool) (fs : List Failure) : Bool :=
  !obligationsMet g || droppedOut || countedFailures fs > 1

theorem one_failure_no_refund (f : Failure) :
    refundDue ⟨true, true, true⟩ false [f] = false := by
  cases f with | mk i r => cases i <;> cases r <;> decide

theorem failures_illness_excused (n : Nat) :
    refundDue ⟨true, true, true⟩ false (List.replicate n ⟨true, true⟩) = false := by
  simp [refundDue, obligationsMet, countedFailures, List.countP_replicate]

/-- Source: DLR 26/2021/A [corpo] art. 11 n.º 1 (vigor 1900-01-01). Payment in full within 90 days after the triggering fact. -/
def paymentDeadline (fact : Date) : Date := fact.addDays 90

/-- Source: DLR 26/2021/A [corpo] art. 11 n.º 2 (vigor 1900-01-01). Extension (and instalments) on a proven economic-hardship request, "até ao limite de três anos": reading A counts the 3 years from the fact, reading B from the end of the 90 days. -/
def extendedLimitA (fact : Date) : Date := addYears fact 3
def extendedLimitB (fact : Date) : Date := addYears (paymentDeadline fact) 3

def extensionOk (hardshipProven : Bool) (fact newDeadline : Date) (readingB : Bool) : Bool :=
  hardshipProven &&
    decide (newDeadline ≤ (if readingB then extendedLimitB fact else extendedLimitA fact))

theorem art11_readings_differ :
    extendedLimitA ⟨2025, 1, 15⟩ = ⟨2028, 1, 15⟩ ∧
    extendedLimitB ⟨2025, 1, 15⟩ = ⟨2028, 4, 15⟩ := by decide

/-! ## DLR 6/2022/A — IVV Açores, IPRA -/

inductive GovPhase
  | inOffice                -- government in full functions
  | dismissedOrElections    -- after dismissal or calling of elections
  | newUnconfirmed          -- newly appointed, before parliamentary confirmation
  deriving DecidableEq, Repr

/-- Source: DLR 6/2022/A [corpo] art. 7 n.º 3 (vigor 1900-01-01). No appointment of board members after the government's dismissal or the calling of elections, nor before parliamentary confirmation of the new government. -/
def canAppoint (p : GovPhase) : Bool := p == .inOffice

/-- Source: DLR 6/2022/A [corpo] art. 7 n.º 4 (vigor 1900-01-01). Mandate of 3 years, renewable; n.º 8 renunciation with at least 3 months' notice. -/
def mandateEnd (start : Date) : Date := addYears start 3

/-- Source: DLR 6/2022/A [corpo] art. 7 n.º 8 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279 c)
(vigor 1900-01-01), counted back. Renunciation with at least three months' notice of the date of
cessation. -/
def renunciationValid (notice cessation : Date) : Bool :=
  decide (notice ≤ mesesAntes cessation 3)

/-- Notice on 30 November for 28 February: the last day was 28 November. -/
example : renunciationValid ⟨2025, 11, 30⟩ ⟨2026, 2, 28⟩ = false := by decide

theorem art7_mandate_example : mandateEnd ⟨2024, 2, 29⟩ = ⟨2027, 2, 28⟩ := by decide

structure Board where
  presidentFullTime : Bool
  presidentByCompetitionFromPublicWorkers : Bool
  vogais : Nat
  vogaisPartTime : Bool
  vogaisFromRegionalAdmin : Bool

/-- Source: DLR 6/2022/A [corpo] art. 8 (vigor 2025-01-21). Board = president (full time, recruited by competition among public workers) + two part-time vogais from the regional administration, who are paid one attendance fee per meeting attended. -/
def boardValid (b : Board) : Bool :=
  b.presidentFullTime && b.presidentByCompetitionFromPublicWorkers && b.vogais == 2 &&
    b.vogaisPartTime && b.vogaisFromRegionalAdmin

def vogalPay (fee : Cents) (meetingsAttended : Nat) : Cents := fee * meetingsAttended

inductive Ballot | yes | no | abstain
  deriving DecidableEq, Repr

/-- Source: DLR 6/2022/A [corpo] art. 11 (vigor 1900-01-01). CD meets monthly; extraordinary meeting on the president's initiative or at the request of a majority of members; abstention is not admitted. -/
def cdExtraordinary (presidentInitiative : Bool) (members requesters : Nat) : Bool :=
  presidentInitiative || 2 * requesters > members

def ballotAdmissible (b : Ballot) : Bool := b != .abstain

/-- Source: DLR 6/2022/A [corpo] art. 18 n.º 1 (vigor 1900-01-01). Conselho consultivo meets yearly; extraordinarily when called by its president on own initiative, at the CD's request, or at the request of at least one third of its members. -/
def ccExtraordinary (presidentInitiative cdRequest : Bool) (members requesters : Nat) : Bool :=
  presidentInitiative || cdRequest || 3 * requesters ≥ members

/-- Source: DLR 6/2022/A [corpo] art. 21-E (vigor 2025-01-21). Internal competition: only CVR Açores workers may apply; method is curricular evaluation; audiência prévia before the final decision; must open within 30 days of the entry into force of "o presente diploma" (`entry`, a parameter). -/
def competitionApplicant (cvrWorker : Bool) : Bool := cvrWorker

def competitionLawful (entry opening : Date) (curricularOnly priorHearingHeld : Bool) : Bool :=
  decide (opening ≤ entry.addDays 30) && curricularOnly && priorHearingHeld

/-- Source: DLR 6/2022/A [corpo] art. 26 (vigor 1900-01-01). Regulation within 60 days after publication (2022-03-22). -/
def regulationDeadline : Date := (⟨2022, 3, 22⟩ : Date).addDays 60

theorem art26_deadline_value : regulationDeadline = ⟨2022, 5, 21⟩ := by decide

/-! ## DL 625/1971 — petroleum -/

/-- Source: DL 625/1971 [corpo] art. 2 (vigor 1981-09-06). Annual surface rent, paid in advance, fixed per km² or fraction between 1 000$00 and 40 000$00 (centavos). -/
def rentRateLawful (ratePerKm2 : Nat) : Bool := 100000 ≤ ratePerKm2 && ratePerKm2 ≤ 4000000

def billedKm2 (areaM2 : Nat) : Nat := (areaM2 + 999999) / 1000000

def annualRent (ratePerKm2 areaM2 : Nat) : Nat := ratePerKm2 * billedKm2 areaM2

theorem rent_fraction_cliff (r k : Nat) :
    annualRent r (k * 1000000 + 1) = annualRent r (k * 1000000) + r := by
  unfold annualRent billedKm2
  have h1 : (k * 1000000 + 1 + 999999) / 1000000 = k + 1 := by omega
  have h2 : (k * 1000000 + 999999) / 1000000 = k := by omega
  rw [h1, h2, Nat.mul_succ]

inductive Product | crude | commercialGas | naturalGasoline | other
  deriving DecidableEq, Repr

/-- Source: DL 625/1971 [corpo] art. 3 (vigor 1900-01-01). Royalty rate as an exact fraction (num, den): 12,5 % in general; 16 2/3 % for crude and commercial gas and 24 % for natural gasoline before the field's exploitation plan is approved; 16 2/3 % for natural gasoline after. -/
def royaltyRate (p : Product) (afterApproval : Bool) : Nat × Nat :=
  match p, afterApproval with
  | .crude, false | .commercialGas, false => (1, 6)
  | .naturalGasoline, false => (6, 25)
  | .naturalGasoline, true => (1, 6)
  | _, _ => (1, 8)

/-- Royalty on produced quantity net of quantities consumed in natura in operations (floor). -/
def royalty (p : Product) (afterApproval : Bool) (produced consumed : Nat) : Nat :=
  let r := royaltyRate p afterApproval
  (produced - consumed) * r.1 / r.2

/-- `a/b ≤ c/d` for the fractions above. -/
def fracLe (x y : Nat × Nat) : Bool := x.1 * y.2 ≤ y.1 * x.2

theorem royalty_after_approval_lower :
    ∀ p : Product, fracLe (royaltyRate p true) (royaltyRate p false) = true := by
  intro p; cases p <;> decide

theorem gasoline_ge_crude :
    ∀ a : Bool, fracLe (royaltyRate .crude a) (royaltyRate .naturalGasoline a) = true := by
  intro a; cases a <;> decide

/-- Source: DL 625/1971 [corpo] art. 4 n.º 1 (vigor 1981-09-06). Petroleum income tax: 45 % of taxable income (10⁻⁵ cent; zero if income ≤ 0). -/
def grossTax (taxable : Cents) : Int := max 0 (scaled taxable 45000)

/-- Source: DL 625/1971 [corpo] art. 4 n.º 6 g) (vigor 1981-09-06). The depreciation of a year is at
most 25 % of the part of the cost of the concession that falls to the areas definitively demarcated
for production and the areas abandoned, in proportion to the whole. Areas in one unit; the two parts
cannot add up to more than the whole. -/
def amortizacaoConcessaoOk (amortizacao custo : Cents)
    (areaTotal areaDemarcada areaAbandonada : Nat) : Bool :=
  decide (0 < areaTotal) && decide (areaDemarcada + areaAbandonada ≤ areaTotal) &&
    decide (0 ≤ amortizacao) &&
    decide (amortizacao * 4 * areaTotal ≤ custo * (areaDemarcada + areaAbandonada))

/-- With 200 of 1000 km² demarcated and 300 abandoned, half the cost counts: 12.5 % a year. -/
example :
    amortizacaoConcessaoOk 125000 1000000 1000 200 300 = true ∧
    amortizacaoConcessaoOk 125001 1000000 1000 200 300 = false ∧
    amortizacaoConcessaoOk 250001 1000000 1000 700 400 = false := by decide

/-- Source: DL 625/1971 [corpo] art. 4 n.º 6-A a) (vigor 1981-09-06). The PRJ may not exceed the lower of 25 % of gross petroleum sales and 40 % of declared taxable income computed without the PRJ. -/
def prjAllowed (prj sales taxableBeforePrj : Cents) : Bool :=
  0 ≤ prj && prj * 100000 ≤ scaled sales 25000 && prj * 100000 ≤ scaled taxableBeforePrj 40000

/-- Source: DL 625/1971 [corpo] art. 4 n.º 6-A b) (vigor 1981-09-06). PRJ not invested in prospecting/research within the three following years (or used otherwise) becomes income (c)). -/
def prjReversed (constitutionYear investedYear : Nat) (investedInResearch : Bool) : Bool :=
  !investedInResearch || investedYear > constitutionYear + 3

/-- Source: DL 625/1971 [corpo] art. 4 n.º 8 (vigor 1981-09-06). A loss of year `y` is deductible in years y+1 … y+5. -/
def lossUsable (lossYear year : Nat) : Bool := lossYear < year && year ≤ lossYear + 5

/-- Source: DL 625/1971 [corpo] art. 4 n.º 9 (vigor 1981-09-06). Net tax: the State's share of income taxes of the same year is credited up to the amount of the tax. -/
def netTax (taxable stateShare : Cents) : Int :=
  grossTax taxable - min (max 0 (stateShare * 100000)) (grossTax taxable)

theorem prj_keeps_60pct (prj sales ti : Cents) (h : prjAllowed prj sales ti = true) :
    (ti - prj) * 100 ≥ ti * 60 := by
  simp [prjAllowed, scaled] at h
  unfold Cents at *
  omega

theorem tax_nonneg (ti s : Cents) : 0 ≤ netTax ti s := by
  unfold netTax; omega

theorem loss_expires_after_five (y : Nat) : lossUsable y (y + 6) = false := by
  simp [lossUsable]

/-- Source: DL 625/1971 [corpo] art. 7 n.º 3 (vigor 1981-09-06). Definitive import of material exclusively for prospecting, research, development or exploitation is duty-free, except goods for consumption or use of the staff (n.º 4). -/
def importExempt (exclusivelyForWorks forStaffUse : Bool) : Bool := exclusivelyForWorks && !forStaffUse

/-- Source: DL 625/1971 [corpo] art. 7 n.º 5 (vigor 1981-09-06). Temporary import for 6 months, renewable: end of the current period after `renewals`. -/
def temporaryImportEnd (start : Date) (renewals : Nat) : Date := addMonths start (6 * (renewals + 1))

/-! ## DL 287/1983 art. 1 -/

/-- Source: DL 287/1983 [corpo] art. 1 (vigor 1900-01-01). Temporary registration of a commercial ship under bareboat charter with purchase option by a registered national shipowner, with ministerial authorisation; validity should not exceed 5 years, extendable. -/
def temporaryRegistrationAllowed (commercial bareboatWithOption nationalOwner authorised : Bool) :
    Bool :=
  commercial && bareboatWithOption && nationalOwner && authorised

def validityWithinLimit (start expiry : Date) (extended : Bool) : Bool :=
  extended || decide (expiry ≤ addYears start 5)

end Law.Acts.Varios.P1968
