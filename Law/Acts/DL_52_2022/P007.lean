import Law.Prazos.Auxiliares

/-!
# DL 52/2022 (Estatuto do SNS): exceptional hiring (art. 17), user ombudsman (art. 26), health-centre
  hours (art. 37), ACES coordinators, executive director and councils (arts. 41-51), E.P.E./S.P.A. boards,
  supervision and audit (arts. 67-86), legal reserve (art. 95) and the implementation deadline (art. 103)

## Articles formalized
* 17 (six-month non-renewable fixed-term contracts, selection principles, recruitment reserves),
  26 n.º 4-5 (three-year unpaid ombudsman), 37 n.º 2 (opening hours), 41 (three-year renewable term,
  90-day mission letter, incompatibilities, signers for a municipal UCC), 42 (cessation, 90-day holdover cap,
  30-day effect of resignation), 47 n.º 2-3 (90-day triennial plan, annual revision), 48 (terms, at most three
  consecutive renewals, incompatibilities), 49 (cessation, holdover, resignation), 50 (composition and term of
  the community council), 51 n.º 2-3 (meetings, two-thirds request, simple majority), 67 n.º 2 d)
  (investment authorisation thresholds), 69 and 70 (board composition and mandates), 71 (delegation
  exceptions, end-of-March accounts), 77 n.º 3-6 (pay ceiling of clinical activity of physician managers),
  81 (fiscal único: one renewal, cooling-off periods), 83 (consultative council composition), 85 (meetings,
  casting vote, five working days' notice), 86 (auditor term, staff ceiling, cooling-off, 85 % pay ceiling,
  15 December / 15 March deadlines), 95 n.º 2 (≥ 20 % of results to legal reserve), 103 (180-day deadline).

## Modelling choices and readings
* The diploma has no rule on counting; only art. 85 n.º 2 says «dias úteis». The other terms in days
  are consecutive. The terms for an act (art. 41 n.º 2, art. 47 n.º 2, art. 103 n.º 1) and the
  fixed dates (art. 71 n.º 1 d), art. 86 n.º 13) pass from a Sunday or holiday to the next working
  day (CC arts. 279 e), 296). The other reading for the terms is working days (CPA art. 87).
* Durations do not pass: the 90 days a coordinator stays in office (art. 42 n.º 2), the 30 days of a
  resignation (arts. 42 n.º 3, 49 n.º 3), the terms in years and the cooling-off periods. Years are
  counted with `addMonths` (29 February ends on 28 February).
* The calendar is the national one (`Law.Prazos.calendario`). Regional and municipal holidays and
  tolerância de ponto are not in it.
* Art. 85 n.º 2: the notice is counted back from the meeting, without its day: five working days
  from the day of the convocation to the eve, over a holiday predicate given as input. The other
  reading asks for five whole working days between the convocation and the meeting, one day more.
* Art. 47 n.º 3 «anualmente»: read as at most 12 months after the last revision. It is a
  periodicity, so its last day does not pass. The other reading is one revision in each calendar
  year.
* "Renovável até ao limite máximo de três renovações consecutivas" (arts. 48, 69, 70, 86) is read as at most
  four consecutive mandates; art. 81 n.º 4 "renovável apenas uma vez" as at most two; art. 41 n.º 1 and art. 50
  n.º 2 ("renovável por iguais períodos") put no limit on renewals.
* Art. 37 n.º 2: hours are one-hour slots `h` (0-23). Normal hours are working days 8-20. The extension is a
  needs-based decision (`Bool` input) and is read as allowing operation until 24 on working days and, on
  Saturdays, Sundays and holidays, in the same 8-24 window (the text gives no hours for those days).
* Art. 42 n.º 2 / 49 n.º 2: the holdover starts when the term ends, so a successor designated before
  does not end the mandate early.
* Art. 42 n.º 3 / 49 n.º 3: the resignation takes effect 30 days after receipt, or on the
  designation of a successor made from the receipt to the end of those days.
* Art. 67 n.º 2 d): "superior a 5 %" is strict; for capital above 50 M€ the investment must exceed 2 % of
  capital and be at least 2,5 M€ ("com um valor mínimo de"), read as inclusive.
* Art. 77: the hourly-proportional amount uses floor division (the text gives no rounding); n.º 6 is
  read as raising the 50 % ceiling of n.º 4-5 to at most 100 % of management pay (only for clinical
  directors of a ULS, with despacho). The other reading raises to 100 % the percentage of the
  category pay, the first part of n.º 4, and keeps the 50 % ceiling.
* Art. 85 n.º 1: "maioria simples" with casting vote = more votes for than against, or a tie with the president
  voting for. Art. 51 n.º 3 has no casting vote.
* Art. 95 n.º 2: the 20 % floor applies only when the year's result is positive (a loss leaves nothing to
  allocate). Exact comparison, no rounding.
* Facts left to judgment ("devidamente fundamentada", "situações excecionais", "conveniência de serviço",
  "interesse público") are `Bool` inputs.

## Findings
* Art. 17 n.º 7: depends on the reading. The «prazo de validade» of the reserves «não pode ser
  inferior a um ano, prorrogável, por uma única vez, até ao limite de seis meses».
  - The number is meant to bound the total validity: it sets only a minimum for the term, so the
    single six-month extension bounds nothing, and any total is lawful
    (`reserve_validity_unbounded`).
  - The term is the one fixed for each reserve, of one year or more, and the six months limit only
    its extension: each reserve has a known end, and the law just sets no maximum. No defect. No
    theorem encodes this reading.

## Notes (not findings)
* Chapter III (arts. 37-53) produced effects only with the Lei do Orçamento do Estado para 2023
  (art. 106 n.º 2).
* DL 102/2023 integrated the ACES of its art. 1 n.º 1 into unidades locais de saúde and extinguished
  them (art. 7 n.º 2), with effect from 1 January 2024 (art. 20). For their internal regulations,
  its art. 10 n.º 2 still has chapter III observed in primary care, with adaptations.
* Art. 67 n.º 2 d): the two branches meet at 50 M€ (5 % of 50 M€ = 2,5 M€ = the minimum), but "superior a"
  (strict) vs "valor mínimo" (inclusive) leaves a one-point cliff: a 2,5 M€ investment needs authorisation at
  capital 50 000 000,01 € but not at 50 000 000 € (`investment_threshold_boundary_cliff`). Elsewhere the
  rule is monotone in capital (`investment_auth_monotone`). Too small to change any real outcome.
* Art. 42 n.º 2 caps the holdover of coordinators at 90 days; art. 49 n.º 2 sets no cap for the executive
  director and the clinical council (`holdover_cap_differs`). A design choice, not a conflict.
* Art. 49 n.º 3 speaks of "receção da carta" although n.º 1 c) does not mention a letter; harmless.
* Art. 50 n.º 1 l) ends with "." although m) follows (added by amendment): DB/drafting artefact.
* Art. 41 n.º 4 and art. 48 n.º 3 state the same incompatibility from both sides; they agree
  (`incompatibility_symmetric`). Art. 103 n.º 1 c) correctly points to art. 48 n.º 5.
* Art. 103: entry into force read from art. 106 n.º 1 (day after publication on 2022-08-04); the 180-day
  deadline ended 2023-02-01 and is spent; n.º 2 (transitional) is encoded as a predicate.

## Left out
Competence lists without decidable conditions: art. 26 n.º 1-3, art. 37 n.º 1, 3, art. 47 n.º 1, art. 51 n.º 1, 4,
art. 67 n.º 1, 3-5 and n.º 2 other than d), art. 71 n.º 1 other than d), art. 81 n.º 1-2, 7, art. 86 n.º 1-3,
5-6, 8-11, 14-16, art. 95 n.º 1, 3-5. Arts. 53, 72 and 94 are triaged (organisational).
-/

open Law
open Law.Prazos (addMonths calendario passaFim fimDoPrazo uteisEntre semFeriados)

namespace Law.Acts.DL_52_2022.P007

/-! ## Calendar helpers -/

/-- A done on or before a deadline. -/
def onTime (done deadline : Date) : Bool := decide (done ≤ deadline)

/-! ## Art. 17: exceptional hiring regime -/

/-- Source: DL 52/2022 [decreto] art. 17 n.º 1 (vigor 2024-01-01). A fixed-term (certain) contract
by the SNS management body is valid only on a justified shortage of professionals that may
compromise care, for at most six months, and is not renewable. -/
def certainTermContractOk (justifiedShortageCompromisingCare : Bool) (termMonths renewals : Nat) : Bool :=
  justifiedShortageCompromisingCare && termMonths ≤ 6 && renewals == 0

/-- Source: DL 52/2022 [decreto] art. 17 n.º 2 (vigor 2024-01-01). An uncertain-term contract is
allowed only to replace temporarily absent health professionals. -/
def uncertainTermContractOk (replacesTemporarilyAbsent : Bool) : Bool := replacesTemporarilyAbsent

/-- Source: DL 52/2022 [decreto] art. 17 n.º 3 (vigor 2024-01-01). Open-ended contracts (Código do
Trabalho) by SEE health entities, to fill posts in the approved staff map and organisational
development plan. -/
def openEndedContractOk (isSEE postInApprovedMapAndPlan : Bool) : Bool := isSEE && postInApprovedMapAndPlan

/-- Source: DL 52/2022 [decreto] art. 17 n.º 4 (vigor 2024-01-01). The initial pay position may be
negotiated only in n.º 3 hirings, exceptional and justified cases, for direct care providers, with
ministerial authorisation. -/
def negotiatedPayOk (n3Hiring exceptionalJustified directCareProvider ministerAuthorised : Bool) : Bool :=
  n3Hiring && exceptionalJustified && directCareProvider && ministerAuthorised

/-- Selection procedure features for n.º 5-6. -/
structure Selection where
  publishedInNewspaperExtract : Bool
  publishedInFullOnWebsite : Bool
  equalConditions : Bool
  objectiveCriteria : Bool
  includesCurricularAssessment : Bool
  deriving DecidableEq, Repr

/-- Source: DL 52/2022 [decreto] art. 17 n.º 5 (vigor 2024-01-01). Hirings under n.º 1-2 need a
selection procedure with publicity, equal opportunities and an objective decision including at least
curricular assessment. -/
def selectionOk (s : Selection) : Bool :=
  s.publishedInNewspaperExtract && s.publishedInFullOnWebsite && s.equalConditions &&
    s.objectiveCriteria && s.includesCurricularAssessment

/-- Source: DL 52/2022 [decreto] art. 17 n.º 6 (vigor 2024-01-01). Publicity means an extract in a
newspaper plus full publication on the employer's website. -/
def publicityOk (s : Selection) : Bool := s.publishedInNewspaperExtract && s.publishedInFullOnWebsite

/-- Source: DL 52/2022 [decreto] art. 17 n.º 7 (vigor 2024-01-01). Recruitment reserve: validity of
at least 12 months, at most one extension of at most 6 months. -/
def reserveOk (validityMonths : Nat) (extensions : List Nat) : Bool :=
  12 ≤ validityMonths && extensions.length ≤ 1 && extensions.all (· ≤ 6)

/-- Total life of a reserve. -/
def reserveTotal (validityMonths : Nat) (extensions : List Nat) : Nat := validityMonths + extensions.sum

/-- Finding that depends on the reading: if art. 17 n.º 7 is meant to bound the total validity of a
reserve, it does not, as any length is lawful. If the six months limit only the extension of the
term fixed for each reserve, there is no defect. -/
theorem reserve_validity_unbounded (N : Nat) :
    ∃ v e, reserveOk v e = true ∧ N < reserveTotal v e :=
  ⟨N + 12, [6], by simp [reserveOk], by simp [reserveTotal]; omega⟩

theorem certainTerm_max_six (j : Bool) (t r : Nat) (h : certainTermContractOk j t r = true) :
    t ≤ 6 ∧ r = 0 := by
  simp [certainTermContractOk] at h; omega

/-! ## Art. 26: user ombudsman -/

/-- Source: DL 52/2022 [decreto] art. 26 n.º 4 (vigor 1900-01-01). The ombudsman is designated by
the management body on proposal of user associations, for three years. -/
def ombudsmanValid (proposedByUserAssociations : Bool) : Bool := proposedByUserAssociations

/-- Source: DL 52/2022 [decreto] art. 26 n.º 4 (vigor 1900-01-01). End of the ombudsman's three-year
period. -/
def ombudsmanTermEnd (designation : Date) : Date := addMonths designation 36

/-- Source: DL 52/2022 [decreto] art. 26 n.º 5 (vigor 1900-01-01). The designation carries no
remuneration. -/
def ombudsmanPay : Cents := 0

/-! ## Art. 37: health-centre opening hours -/

inductive DayKind | workday | saturday | sunday | holiday
  deriving DecidableEq, Repr

/-- Source: DL 52/2022 [decreto] art. 37 n.º 2 (vigor 1900-01-01). Normal operation: working days, 8
to 20 h. -/
def normalHours (k : DayKind) (h : Nat) : Bool := k == .workday && 8 ≤ h && h < 20

/-- Source: DL 52/2022 [decreto] art. 37 n.º 2 (vigor 1900-01-01). With a needs-based extension,
until 24 h on working days and on Saturdays, Sundays and holidays (read as the same 8-24 window). -/
def mayOperate (extended : Bool) (k : DayKind) (h : Nat) : Bool :=
  normalHours k h || (extended && 8 ≤ h && h < 24)

theorem normal_within_allowed (e : Bool) (k : DayKind) (h : Nat) (hn : normalHours k h = true) :
    mayOperate e k h = true := by simp [mayOperate, hn]

/-- In this reading no health centre operates before 8 h. The text gives no hours for Saturdays,
Sundays and holidays. -/
theorem never_before_eight (e : Bool) (k : DayKind) (h : Nat) (hh : h < 8) : mayOperate e k h = false := by
  cases e <;> cases k <;> simp [mayOperate, normalHours] <;> omega

theorem weekend_needs_extension (k : DayKind) (h : Nat) (hk : k ≠ .workday) : mayOperate false k h = false := by
  cases k <;> simp_all [mayOperate, normalHours]

/-! ## Arts. 41-42: coordinators of functional units -/

inductive Role | coordinator | executiveDirector | clinicalCouncilMember
  deriving DecidableEq, Repr

/-- Source: DL 52/2022 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Coordinators serve three-year
terms renewable for equal periods, without limit; end of the `k`-th consecutive term. -/
def coordinatorTermEnd (designation : Date) (k : Nat) : Date := addMonths designation (36 * k)

/-- Source: DL 52/2022 [decreto] art. 41 n.º 2 (vigor 1900-01-01). Mission letter within 90 days
after designation. -/
def missionLetterDeadline (designation : Date) : Date := fimDoPrazo designation 90

/-- Ninety days after 5 January 2026 is Easter Sunday, 5 April. -/
example : missionLetterDeadline ⟨2026, 1, 5⟩ = ⟨2026, 4, 6⟩ := by decide +kernel

/-- Source: DL 52/2022 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Coordinator is incompatible with
executive director and clinical council member. -/
def incompatible41 (a b : Role) : Bool :=
  (a == .coordinator && b != .coordinator) || (b == .coordinator && a != .coordinator)

inductive Signer | executiveDirector | mayor | coordinator
  deriving DecidableEq, Repr

/-- Source: DL 52/2022 [decreto] art. 41 n.º 5 (vigor 1900-01-01). Signers of the mission letter;
for a UCC created under art. 38 n.º 7 the mayor also signs. -/
def missionLetterSigners (uccUnderArt38n7 : Bool) : List Signer :=
  if uccUnderArt38n7 then [.executiveDirector, .mayor, .coordinator] else [.executiveDirector, .coordinator]

inductive CoordCessation
  | termEnd | incompatiblePost | resignation | agreement | objectivesNotMet | serviceConvenience
  deriving DecidableEq, Repr

/-- Source: DL 52/2022 [decreto] art. 42 n.º 1 (vigor 1900-01-01). Grounds e) and f) require a
decision of the executive director (on unmet objectives or service convenience); c) a letter to the
director; d) agreement. -/
def coordCessationNeedsDirectorDecision : CoordCessation → Bool
  | .objectivesNotMet | .serviceConvenience => true
  | _ => false

/-- Source: DL 52/2022 [decreto] art. 42 n.º 2 (vigor 1900-01-01). After the term ends the
coordinator stays until a new designation, for at most 90 days. -/
def coordinatorHoldoverEnd (termEnd : Date) (newDesignation : Option Date) : Date :=
  let cap := termEnd.addDays 90
  match newDesignation with
  | some d => if d ≤ termEnd then termEnd else if d ≤ cap then d else cap
  | none => cap

/-- Source: DL 52/2022 [decreto] art. 42 n.º 3 (vigor 1900-01-01). Resignation takes effect 30 days
after receipt of the letter, or earlier on the designation of another coordinator within that
period. -/
def resignationEffect (receipt : Date) (successor : Option Date) : Date :=
  let d30 := receipt.addDays 30
  match successor with
  | some s => if receipt ≤ s ∧ s ≤ d30 then s else d30
  | none => d30

theorem resignation_at_most_30 (r : Date) (s : Option Date) :
    resignationEffect r s ≤ r.addDays 30 := by
  unfold resignationEffect
  cases s with
  | none => show (r.addDays 30).key ≤ (r.addDays 30).key; omega
  | some s =>
    simp only
    split
    · rename_i h
      exact h.2
    · show (r.addDays 30).key ≤ (r.addDays 30).key; omega

/-- A successor designated on 15 May does not end a term that runs to 1 June, and a designation of
March does not date a resignation received in June. -/
example : coordinatorHoldoverEnd ⟨2026, 6, 1⟩ (some ⟨2026, 5, 15⟩) = ⟨2026, 6, 1⟩ ∧
    resignationEffect ⟨2026, 6, 1⟩ (some ⟨2026, 3, 1⟩) = ⟨2026, 7, 1⟩ ∧
    resignationEffect ⟨2026, 6, 1⟩ (some ⟨2026, 6, 15⟩) = ⟨2026, 6, 15⟩ := by
  decide +kernel

/-! ## Art. 47: clinical council activity plan -/

/-- Source: DL 52/2022 [decreto] art. 47 n.º 2 (vigor 1900-01-01). The triennial activity plan is
due within 90 days of the designation or renewal of the members. -/
def ccsPlanDeadline (designationOrRenewal : Date) : Date := fimDoPrazo designationOrRenewal 90

/-- Source: DL 52/2022 [decreto] art. 47 n.º 3 (vigor 1900-01-01). The plan is revised every year:
compliant up to 12 months after the last revision. -/
def ccsPlanRevisionCurrent (lastRevision today : Date) : Bool :=
  decide (today ≤ addMonths lastRevision 12)

/-- Both ends fall on Easter Sunday, 5 April 2026: the period for the plan passes to Monday, and the
year of the revision does not. -/
example : ccsPlanDeadline ⟨2026, 1, 5⟩ = ⟨2026, 4, 6⟩ ∧
    [5, 6].map (fun d => ccsPlanRevisionCurrent ⟨2025, 4, 5⟩ ⟨2026, 4, d⟩) = [true, false] := by
  decide +kernel

/-! ## Arts. 48-49: executive director and clinical council -/

/-- Source: DL 52/2022 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Executive director: three-year
mandate, at most three consecutive renewals (renewal index 0..3). It applies to designations made
after the entry into force (art. 104 n.º 2). -/
def directorRenewalAllowed (consecutiveRenewalsSoFar : Nat) : Bool := consecutiveRenewalsSoFar < 3

/-- Source: DL 52/2022 [decreto] art. 48 n.º 2 (vigor 1900-01-01). Clinical council members: mandate
of up to three years, at most three consecutive renewals. It applies to designations made after the
entry into force (art. 104 n.º 2). -/
def ccsMandateOk (years consecutiveRenewals : Nat) : Bool := 0 < years && years ≤ 3 && consecutiveRenewals ≤ 3

/-- Maximum consecutive years for a three-year mandate with at most `r` renewals. -/
def maxConsecutiveYears (r : Nat) : Nat := 3 * (r + 1)

/-- Source: DL 52/2022 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Clinical council member is
incompatible with executive director (save the substitution of n.º 1) and with coordinator. -/
def incompatible48 (a b : Role) (substitutingUnderN1 : Bool) : Bool :=
  let pair (x y : Role) := (a == x && b == y) || (a == y && b == x)
  (pair .clinicalCouncilMember .executiveDirector && !substitutingUnderN1) ||
    pair .clinicalCouncilMember .coordinator

/-- Arts. 41 n.º 4 and 48 n.º 3 agree on the coordinator/clinical council incompatibility. -/
theorem incompatibility_symmetric (s : Bool) :
    incompatible41 .coordinator .clinicalCouncilMember = incompatible48 .coordinator .clinicalCouncilMember s ∧
    incompatible41 .clinicalCouncilMember .coordinator = incompatible48 .clinicalCouncilMember .coordinator s := by
  cases s <;> decide

/-- Source: DL 52/2022 [decreto] art. 48 n.º 4 (vigor 1900-01-01). The executive director is paid as
a 2nd-degree senior management post (pay is a parameter). -/
def directorPay (secondDegreeSeniorPay : Cents) : Cents := secondDegreeSeniorPay

/-- Source: DL 52/2022 [decreto] art. 49 n.º 2 (vigor 1900-01-01). Director and clinical council
members stay in office after the term until a new designation, with no cap. -/
def directorHoldoverEnd (termEnd newDesignation : Date) : Date :=
  if newDesignation ≤ termEnd then termEnd else newDesignation

example : directorHoldoverEnd ⟨2026, 6, 1⟩ ⟨2026, 5, 15⟩ = ⟨2026, 6, 1⟩ := by decide

/-- Source: DL 52/2022 [decreto] art. 49 n.º 3 (vigor 1900-01-01). Resignation takes effect 30 days
after receipt, or earlier on the designation of a successor. -/
def directorResignationEffect (receipt : Date) (successor : Option Date) : Date :=
  resignationEffect receipt successor

/-- Art. 42 n.º 2 caps the coordinator's holdover at 90 days; art. 49 n.º 2 has no cap. -/
theorem holdover_cap_differs :
    let t : Date := ⟨2025, 1, 1⟩
    let nd : Date := ⟨2026, 1, 1⟩
    coordinatorHoldoverEnd t (some nd) = ⟨2025, 4, 1⟩ ∧ directorHoldoverEnd t nd = nd := by
  decide

/-! ## Arts. 50-51: community council -/

/-- Source: DL 52/2022 [decreto] art. 50 n.º 1 (vigor 2023-11-08). Members: 11 single seats (a, c-k,
m), one per municipality (b), plus l) when a homelessness planning nucleus exists. -/
def communityCouncilSize (municipalities : Nat) (npisaExists : Bool) : Nat :=
  11 + municipalities + (if npisaExists then 1 else 0)

/-- Source: DL 52/2022 [decreto] art. 50 n.º 2 (vigor 2023-11-08). Three-year mandate, renewable
without limit; end of the `k`-th term. -/
def communityTermEnd (designation : Date) (k : Nat) : Date := addMonths designation (36 * k)

/-- Source: DL 52/2022 [decreto] art. 51 n.º 2 (vigor 1900-01-01). An extraordinary meeting is due
when the president calls it, of own motion or on request of at least two thirds of the members. -/
def extraordinaryRequestValid (requesters members : Nat) : Bool := 2 * members ≤ 3 * requesters

/-- Source: DL 52/2022 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Ordinary meetings once per
quarter: a year is compliant with at least one meeting in each quarter. -/
def quarterlyMeetingsOk (meetingsPerQuarter : List Nat) : Bool :=
  meetingsPerQuarter.length == 4 && meetingsPerQuarter.all (1 ≤ ·)

/-- Source: DL 52/2022 [decreto] art. 51 n.º 3 (vigor 1900-01-01). Simple majority, no casting vote.
-/
def communityResolutionPasses (forV against : Nat) : Bool := against < forV

/-- With two municipalities and no NPISA, 9 of the 13 members are needed for a request. -/
example : extraordinaryRequestValid 9 (communityCouncilSize 2 false) = true ∧
    extraordinaryRequestValid 8 (communityCouncilSize 2 false) = false := by decide

/-! ## Art. 67 n.º 2 d): investment authorisation -/

/-- 50 000 000,00 € in cents. -/
def capitalBranch : Cents := 5000000000
/-- 2 500 000,00 € in cents. -/
def investmentFloor : Cents := 250000000

/-- Source: DL 52/2022 [decreto] art. 67 n.º 2 d) (vigor 2024-01-01). Finance-minister authorisation
is needed for investments not in the approved budgets above 5 % of capital (capital ≤ 50 M€) or,
above 50 M€, exceeding 2 % of capital with a minimum of 2,5 M€. -/
def investmentNeedsAuth (inApprovedBudget : Bool) (capital value : Cents) : Bool :=
  !inApprovedBudget &&
    (if capital ≤ capitalBranch then decide (5 * capital < 100 * value)
     else decide (2 * capital < 100 * value) && decide (investmentFloor ≤ value))

theorem investment_threshold_boundary_cliff :
    investmentNeedsAuth false capitalBranch investmentFloor = false ∧
    investmentNeedsAuth false (capitalBranch + 1) investmentFloor = true := by decide

theorem investment_auth_monotone (c1 c2 v : Cents) (hc : c1 ≤ c2) (hv : v ≠ investmentFloor)
    (h : investmentNeedsAuth false c2 v = true) : investmentNeedsAuth false c1 v = true := by
  unfold investmentNeedsAuth capitalBranch investmentFloor Cents at *
  simp only [Bool.not_false, Bool.true_and] at *
  by_cases h2 : c2 ≤ 5000000000
  · have h1 : c1 ≤ 5000000000 := by omega
    simp only [h2, h1, if_true, decide_eq_true_eq] at *; omega
  · simp only [h2, if_false, Bool.and_eq_true, decide_eq_true_eq] at h
    by_cases h1 : c1 ≤ 5000000000
    · simp only [h1, if_true, decide_eq_true_eq]; omega
    · simp only [h1, if_false, Bool.and_eq_true, decide_eq_true_eq]; omega

/-! ## Arts. 69-70: boards -/

/-- Source: DL 52/2022 [decreto] art. 69 n.º 1 (vigor 2023-11-08). E.P.E. board: a president and at
most four executive members, including a clinical director, a nurse director and a finance nominee.
-/
def epeBoardOk (members : Nat) (clinical nurse finance : Bool) : Bool :=
  members ≤ 4 && clinical && nurse && finance && 3 ≤ members

/-- Source: DL 52/2022 [decreto] art. 69 n.º 2 (vigor 2023-11-08). ULS board: a president and at
most six executive members, including up to two clinical directors, a nurse director, a finance
nominee and a municipal nominee. -/
def ulsBoardOk (members clinicalDirectors : Nat) (nurse finance municipal : Bool) : Bool :=
  members ≤ 6 && clinicalDirectors ≤ 2 && nurse && finance && municipal &&
    clinicalDirectors + 3 ≤ members

/-- Source: DL 52/2022 [decreto] art. 69 n.º 5 (vigor 2023-11-08). Three-year mandate, at most three
consecutive renewals. The count includes the mandates served before the entry into force (art. 104
n.º 3). -/
def boardRenewalAllowed (consecutiveRenewalsSoFar : Nat) : Bool := consecutiveRenewalsSoFar < 3

/-- Source: DL 52/2022 [decreto] art. 69 n.º 6 (vigor 2023-11-08). Accumulated executive functions
carry no additional pay. -/
def accumulationExtraPay : Cents := 0

/-- Source: DL 52/2022 [decreto] art. 70 n.º 1 (vigor 1900-01-01). S.P.A. directive council: a
president and at most three executive members, including a clinical director and a nurse director.
-/
def spaBoardOk (members : Nat) (clinical nurse : Bool) : Bool := members ≤ 3 && clinical && nurse && 2 ≤ members

/-- Source: DL 52/2022 [decreto] art. 70 n.º 3 (vigor 1900-01-01). Three-year mandate, at most three
consecutive renewals. The count includes the mandates served before the entry into force (art. 104
n.º 3). -/
def spaRenewalAllowed (consecutiveRenewalsSoFar : Nat) : Bool := consecutiveRenewalsSoFar < 3

/-- A ULS board may have one more clinical director than the plain E.P.E. maximum, but the smallest
lawful ULS board (no clinical director, read literally "até dois") is as small as the smallest
E.P.E. board. -/
theorem uls_min_board : ulsBoardOk 3 0 true true true = true ∧ epeBoardOk 3 true true true = true := by decide

/-! ## Art. 71: competences of the boards -/

/-- The competences of art. 71 n.º 1 a)-m). -/
inductive Competence | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- Source: DL 52/2022 [decreto] art. 71 n.º 2 (vigor 1900-01-01). All competences may be delegated
except a)-e), g) and l). -/
def delegable : Competence → Bool
  | .a | .b | .c | .d | .e | .g | .l => false
  | _ => true

/-- Source: DL 52/2022 [decreto] art. 71 n.º 1 d) (vigor 1900-01-01). An E.P.E. submits its accounts
to the finance and health ministers by the end of March of each year. -/
def accountsDeadline (year : Nat) : Date := passaFim ⟨year, 3, 31⟩

/-- 31 March 2024 was Easter Sunday. -/
example : accountsDeadline 2024 = ⟨2024, 4, 1⟩ := by decide +kernel

theorem six_delegable : ([Competence.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m].filter delegable).length = 6 := by
  decide

/-! ## Art. 77: clinical activity of physician managers -/

/-- Source: DL 52/2022 [decreto] art. 77 n.º 3 (vigor 2025-03-11). Clinical work by a physician
manager needs exceptional public interest, no harm to management, the same establishment and a
ministerial despacho. -/
def clinicalActivityAllowed (publicInterest noHarm sameEstablishment despacho : Bool) : Bool :=
  publicInterest && noHarm && sameEstablishment && despacho

/-- Source: DL 52/2022 [decreto] art. 77 n.º 6 (vigor 2025-03-11). The ceiling (percent of
management pay) is 50 %, raisable up to 100 % for clinical directors in ULS by despacho of the
finance and health ministers. -/
def clinicalCeilingPct (clinicalDirectorInULS : Bool) (raisedPct : Option Nat) : Nat :=
  match clinicalDirectorInULS, raisedPct with
  | true, some p => max 50 (min p 100)
  | _, _ => 50

/-- Source: DL 52/2022 [decreto] art. 77 n.º 4 (vigor 2025-03-11). Pay for clinical activity:
reference pay (origin category, or under n.º 5 the first position of assistente graduado) pro rata
of weekly hours actually worked, capped at the ceiling percentage of management pay. -/
def clinicalPay (referencePay : Cents) (hours fullHours : Nat) (mgmtPay : Cents) (ceilPct : Nat) : Cents :=
  let prop := if fullHours = 0 then 0 else referencePay * hours / fullHours
  min prop (mgmtPay * ceilPct / 100)

/-- Source: DL 52/2022 [decreto] art. 77 n.º 5 (vigor 2025-03-11). Physicians outside the medical
career are paid by reference to the first position of assistente graduado (a parameter). -/
def referencePay (inMedicalCareer : Bool) (originPay assistenteGraduadoFirst : Cents) : Cents :=
  if inMedicalCareer then originPay else assistenteGraduadoFirst

theorem clinicalPay_le_ceiling (r m : Cents) (h f p : Nat) :
    clinicalPay r h f m p ≤ m * p / 100 := by
  unfold clinicalPay; exact Int.min_le_right _ _

theorem ceiling_at_most_100 (u : Bool) (p : Option Nat) : clinicalCeilingPct u p ≤ 100 := by
  unfold clinicalCeilingPct; split <;> omega

/-! ## Art. 81: fiscal único -/

/-- Source: DL 52/2022 [decreto] art. 81 n.º 3 (vigor 2025-04-02). No paid activity in the
establishment (or its participated private entities) in the three years before taking office, nor
during the mandate and three years after. `paidActivity` gives the start and end of such an
activity. -/
def fiscalIncompatible (start finish : Date) (paidStart paidEnd : Date) : Bool :=
  -- the activity overlaps [start - 3y, finish + 3y]
  decide (paidStart ≤ addMonths finish 36) && decide (addMonths paidEnd 36 ≥ start)

/-- Source: DL 52/2022 [decreto] art. 81 n.º 4 (vigor 2025-04-02). Three-year mandate renewable only
once. -/
def fiscalRenewalAllowed (renewalsSoFar : Nat) : Bool := renewalsSoFar < 1

/-- Source: DL 52/2022 [decreto] art. 81 n.º 6 (vigor 2025-04-02). After the mandate the fiscal
único stays until a new holder is designated or the minister declares cessation, whichever first. -/
def fiscalHoldoverEnd (newHolder ministerialDeclaration : Date) : Date :=
  if newHolder ≤ ministerialDeclaration then newHolder else ministerialDeclaration

/-- Consecutive-tenure ceilings: 12 years for arts. 48, 69, 70, 86; 6 years for the fiscal único. -/
theorem tenure_ceilings : maxConsecutiveYears 3 = 12 ∧ maxConsecutiveYears 1 = 6 := by decide

/-! ## Arts. 83, 85: consultative council -/

/-- Source: DL 52/2022 [decreto] art. 83 n.º 1 (vigor 1900-01-01). Voting members: a, b, c (not in
ULS), d, e, f (if volunteers exist), two under g); a ULS adds the four of n.º 2. -/
def consultativeVotingMembers (isULS volunteersExist : Bool) : Nat :=
  let base := 1 + 1 + (if isULS then 0 else 1) + 1 + 1 + (if volunteersExist then 1 else 0) + 2
  base + (if isULS then 4 else 0)

/-- Source: DL 52/2022 [decreto] art. 83 n.º 5 (vigor 1900-01-01). Three-year mandate. -/
def consultativeTermEnd (designation : Date) : Date := addMonths designation 36

theorem uls_three_more (v : Bool) :
    consultativeVotingMembers true v = consultativeVotingMembers false v + 3 := by cases v <;> decide

/-- Source: DL 52/2022 [decreto] art. 85 n.º 1 (vigor 1900-01-01). Simple majority with the
president's casting vote. -/
def consultativePasses (forV against : Nat) (presidentFor : Bool) : Bool :=
  against < forV || (forV == against && presidentFor)

/-- Source: DL 52/2022 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Convocation at least five working
days before the meeting, with date, hour, place and agenda. The working days are counted from the
day of the convocation to the eve of the meeting. -/
def convocationOk (holiday : Date → Bool) (sent meeting : Date) (hasDateHourPlaceAgenda : Bool) :
    Bool :=
  hasDateHourPlaceAgenda &&
    decide (5 ≤ uteisEntre (semFeriados holiday) (sent.toDays - 1) (meeting.toDays - 1))

/-- For Monday, 14 December 2026, with the holiday of the 8th, the last day to convene is the 4th.
-/
example : [4, 5].map (fun d => convocationOk (fun t => calendario.hol t.toDays)
    ⟨2026, 12, d⟩ ⟨2026, 12, 14⟩ true) = [true, false] := by
  decide +kernel

/-! ## Art. 86: internal audit -/

/-- Source: DL 52/2022 [decreto] art. 86 n.º 4 (vigor 1900-01-01). The auditor serves three-year
terms, at most three renewals, supported by at most three technical auditors. -/
def auditServiceOk (renewals technicians : Nat) : Bool := renewals ≤ 3 && technicians ≤ 3

/-- Source: DL 52/2022 [decreto] art. 86 n.º 7 (vigor 1900-01-01). Excluded: anyone who held
administration functions in the establishment in the last three years, or another legal
incompatibility. -/
def auditorEligible (lastAdminEnd : Option Date) (recruitment : Date) (otherIncompatibility : Bool) : Bool :=
  !otherIncompatibility &&
    match lastAdminEnd with
    | none => true
    | some e => decide (addMonths e 36 < recruitment)

/-- Source: DL 52/2022 [decreto] art. 86 n.º 12 (vigor 1900-01-01). Monthly gross pay including
supplements at most 85 % of the board member's monthly salary. -/
def auditorPayOk (pay vogalSalary : Cents) : Bool := decide (100 * pay ≤ 85 * vogalSalary)

/-- Source: DL 52/2022 [decreto] art. 86 n.º 13 (vigor 1900-01-01). Annual audit plan due by 15
December and annual report by 15 March. -/
def auditPlanDeadline (year : Nat) : Date := passaFim ⟨year, 12, 15⟩

/-- Source: DL 52/2022 [decreto] art. 86 n.º 13 (vigor 1900-01-01). Annual audit report due by 15
March. -/
def auditReportDeadline (year : Nat) : Date := passaFim ⟨year, 3, 15⟩

/-- Both 15 December 2024 and 15 March 2026 are Sundays. -/
example : auditPlanDeadline 2024 = ⟨2024, 12, 16⟩ ∧ auditReportDeadline 2026 = ⟨2026, 3, 16⟩ := by
  decide +kernel

/-! ## Art. 95: legal reserve -/

/-- Source: DL 52/2022 [decreto] art. 95 n.º 2 (vigor 1900-01-01). At least 20 % of each year's
(positive) result goes to the legal reserve. -/
def legalReserveOk (result allocated : Cents) : Bool :=
  if result ≤ 0 then decide (0 ≤ allocated) else decide (20 * result ≤ 100 * allocated) && decide (allocated ≤ result)

theorem legalReserve_whole_result_ok (r : Cents) (h : 0 < r) : legalReserveOk r r = true := by
  unfold legalReserveOk Cents at *
  have : ¬ r ≤ 0 := by omega
  simp only [this, if_false, Bool.and_eq_true, decide_eq_true_eq]; omega

/-! ## Art. 103: implementation deadline -/

/-- Source: DL 52/2022 [decreto] art. 106 n.º 1 (vigor 1900-01-01). Entry into force the day after
publication (2022-08-04). -/
def entryIntoForce : Date := Date.addDays ⟨2022, 8, 4⟩ 1

/-- Source: DL 52/2022 [decreto] art. 103 n.º 1 (vigor 1900-01-01). Implementing legislation due
within 180 days of entry into force. -/
def implementationDeadline : Date := fimDoPrazo entryIntoForce 180

/-- Source: DL 52/2022 [decreto] art. 103 n.º 2 (vigor 1900-01-01). Until the implementing acts are
approved, current diplomas stay in force insofar as they do not contradict this decree-law. -/
def oldDiplomaApplies (implementingActApproved contradictsDecree : Bool) : Bool :=
  !implementingActApproved && !contradictsDecree

theorem deadline_spent : implementationDeadline = ⟨2023, 2, 1⟩ ∧ implementationDeadline < snapshot := by
  decide +kernel

end Law.Acts.DL_52_2022.P007
