import Law.Common

/-!
# Varios batch 2023 — DL 49/2016, DL 40/2020, DL 61/2021, DL 78-A/2022, DL 80/2022, DL 62/2022,
DL 124/2023, DL 95/2025, DL 102/2025, DL 12/2026, DL 78/2026

## Articles formalized (text read from `data/dre.sqlite3`)
* `DL 49/2016 [corpo] arts. 9, 10, 12` (Conselho Nacional de Saúde): at least two ordinary meetings a
  year, extraordinary meetings on request of the Government or one third of the members, 15 working
  days' notice save force majeure, quorum (majority including the president or vice-president),
  simple majority with casting vote, efficacy on approval of the minutes, start of functions with
  ≥ 16 designated members.
* `DL 40/2020 [corpo] arts. 2, 4, 5, 6` (incentives for public workers in the interior): scope
  (art. 98 LTFP mobility, art. 93 mobility after a deserted competition not followed within three
  months by an open competition, telework), the pecuniary compensation and its ajudas-de-custo
  exclusion, the non-pecuniary incentives (≤ 5 working days' dispensation, + 2 holiday days, 11
  consecutive days with the spouse, family support conditioned on abono/subsídio de parentalidade),
  the refund on early departure, the tax/contribution exemption, the three-year review and the
  180-day regulation deadline.
* `DL 61/2021 [corpo] art. 18`: installation regime of at most five academic years.
* `DL 78-A/2022 [corpo] art. 2`: credit line ≤ 120 000 000 €, guarantees ≤ 15 000 000 € (and within
  an external budget limit), loans and exempted guarantees only until 2024-12-31.
* `DL 80/2022 [decreto] arts. 5, 6`: survival of existing legal relations, caducity three months
  after notification (not for residential leases), one-month hearing, possession after the period;
  12-month inventory.
* `DL 62/2022 [decreto] arts. 8, 14` (EAHFMC): works exempt from prior control, non-binding municipal
  opinion with tacit approval after 10 days (not for municipal works), preventive prohibitions with
  their exceptions and two-year duration.
* `DL 124/2023 [corpo] art. 18-A`: public-utility status until 2028-12-31.
* `DL 95/2025 [corpo] art. 4`: 90-day adaptation of school regulations, regime applies regardless.
* `DL 102/2025 [corpo] art. 4`: integration in INCM vs reassignment to the ministry, 60-day proposal,
  option for a private-law contract and its consequences.
* `DL 12/2026 [corpo] art. 8 n.º 2`: 180-day regulation deadline.
* `DL 78/2026 [decreto] arts. 9, 12` (CITE): plan approved in December of the preceding year, report
  by the end of the first quarter of the following year, vice-president substitution, plenary
  convocation (president or one third), quorum and majority with casting vote.

## Modelling choices
* Day periods are consecutive calendar days (`Date.addDays`); month/year periods use `addMonths`
  (same day number k months later, clamped to the month's last day). The statutes in the batch give
  no counting rule; entry-into-force dates were not read and are parameters.
* Working-day notice (DL 49/2016 art. 9 n.º 5) is an input count: the holiday calendar is external.
* "maioria simples dos membros presentes" (DL 49/2016 art. 10 n.º 2) and "maioria dos votos dos
  membros presentes" (DL 78/2026 art. 12 n.º 3) are encoded as more votes for than against, ties
  broken by the president; `cns_readings_differ` shows the alternative reading (more than half of
  those present) differs when there are abstentions.
* DL 49/2016's full composition (32 members) is recomputed locally from art. 5 n.º 1 (read from
  the DB) to relate arts. 10 and 12.
* Judgement inputs are named `Bool`s ("motivo de força maior", "fundadas e atendíveis razões",
  "reafetação considerada necessária", "necessários à implementação de novos projetos").

## Theorems
* `cns_start_below_quorum`: with only the 16 members art. 12 requires designated, the CNS can never
  reach the art. 10 n.º 1 quorum if "maioria dos seus membros" counts the 32-member composition; it
  can if it counts members in office (`cns_start_quorum_in_office`).
* `cns_readings_differ`, `cns_casting_vote_only_on_tie`.
* `mob93_three_months`: a later open competition inside three months takes the art. 93 mobility out.
* `guarantee_share`: the guarantee ceiling is 12,5 % of the line.
* `hearing_before_caducity`: the one-month hearing always ends before the three-month caducity.
* `residential_never_lapses`.
* `eahfmc_exempt_not_prohibited`: an exempt EAHFMC work is never caught by the art. 14 prohibition.
* `cite_plan_before_year`, `cite_report_after_year`.

## Notes (not findings)
* `cns_start_below_quorum` depends on reading art. 10 n.º 1 against the full composition; the
  natural reading for a council still being designated is members in office, so it is not a
  finding.
* DL 62/2022 art. 8 n.º 1 c) lacks its closing semicolon: drafting artefact.
* DL 40/2020 art. 5 and DL 80/2022 art. 6 do not say from when their periods run; entry into force
  is assumed and is a parameter.
* DL 40/2020 art. 4 n.º 5 refers to "o período máximo legalmente previsto" for each art. 2 situation;
  those maxima live in the LTFP / Código do Trabalho and were not read: a parameter.
* DL 78/2026 art. 12: the number of CITE members is set in articles outside the batch: a parameter.

## Left out (triaged)
DL 61/2021 arts. 7, 11, 16 (authorisations/premises), DL 78/2026 art. 4 (attributions), art. 15
(annex of posts).
-/

namespace Law.Acts.Varios.P2023

open Law

/-- Same day number `k` months later, clamped to the end of the month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## DL 49/2016 — Conselho Nacional de Saúde -/

/-- Source: DL 49/2016 [corpo] art. 5 n.º 1 (vigor 2024-08-01). Full composition, a)–k):
2 + 6 + 9 + 2 + 2 + 2 + 1 + 1 + 5 + 1 + 1 members. -/
def cnsComposition : Nat := 2 + 6 + 9 + 2 + 2 + 2 + 1 + 1 + 5 + 1 + 1

/-- Source: DL 49/2016 [corpo] art. 9 n.º 1 (vigor 1900-01-01). At least two ordinary meetings a
year. -/
def ordinaryMeetingsOk (meetingsInYear : Nat) : Bool := 2 ≤ meetingsInYear

/-- Source: DL 49/2016 [corpo] art. 9 n.º 1 (vigor 1900-01-01). An extraordinary meeting is held
when the president convenes it on his own initiative or at the request of the Government or of one
third of the members (`members` = the council's membership). -/
def extraordinaryDue (presidentInitiative governmentRequest : Bool) (requesting members : Nat) :
    Bool :=
  presidentInitiative || governmentRequest || decide (members ≤ 3 * requesting)

/-- Source: DL 49/2016 [corpo] art. 9 n.º 5 (vigor 1900-01-01). Ordinary meetings are convened by
the president at least 15 working days in advance, save force majeure. -/
def ordinaryNoticeOk (workingDaysNotice : Nat) (forceMajeure : Bool) : Bool :=
  forceMajeure || decide (15 ≤ workingDaysNotice)

/-- Source: DL 49/2016 [corpo] art. 9 n.º 9 (vigor 1900-01-01). Minutes of meeting `k` are approved
at meeting `k + 1`. -/
def minutesApprovedAt (meeting : Nat) : Nat := meeting + 1

/-- Source: DL 49/2016 [corpo] art. 10 n.º 1 (vigor 1900-01-01). Quorum: a majority of the members,
among them the president or the vice-president. -/
def cnsQuorum (present members : Nat) (presidentOrVicePresent : Bool) : Bool :=
  decide (members < 2 * present) && presidentOrVicePresent

/-- Source: DL 49/2016 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Simple majority of the members
present, the president (or substitute) having a casting vote. -/
def cnsPasses (forV against : Nat) (chairVotesFor : Bool) : Bool :=
  decide (against < forV) || (forV == against && chairVotesFor)

/-- Alternative reading of art. 10 n.º 2: more than half of those present vote for. -/
def cnsPassesAbs (forV present : Nat) (chairVotesFor : Bool) : Bool :=
  decide (present < 2 * forV) || (2 * forV == present && chairVotesFor)

/-- Source: DL 49/2016 [corpo] art. 10 n.º 3 (vigor 1900-01-01). A deliberation is effective only
once its minutes are approved. -/
def cnsEffective (passed minutesApproved : Bool) : Bool := passed && minutesApproved

/-- Source: DL 49/2016 [corpo] art. 12 (vigor 1900-01-01). The CNS starts functions once the
designation of at least 16 members is communicated to its president. -/
def cnsStarted (designatedCommunicated : Nat) : Bool := 16 ≤ designatedCommunicated

theorem cns_start_below_quorum (present : Nat) (h : present ≤ 16) (p : Bool) :
    cnsStarted 16 = true ∧ cnsQuorum present cnsComposition p = false := by
  refine ⟨by decide, ?_⟩
  unfold cnsQuorum cnsComposition
  have : ¬ (32 < 2 * present) := by omega
  simp [this]

theorem cns_start_quorum_in_office : cnsQuorum 9 16 true = true := by decide

theorem cns_readings_differ : cnsPasses 3 2 false = true ∧ cnsPassesAbs 3 7 false = false := by
  decide

theorem cns_casting_vote_only_on_tie (f a : Nat) (h : f ≠ a) :
    cnsPasses f a true = cnsPasses f a false := by
  unfold cnsPasses
  have : (f == a) = false := by simp [h]
  simp [this]

/-! ## DL 40/2020 — incentives for the interior -/

/-- Situations of DL 40/2020 art. 2. -/
inductive Situation
  | mobility98            -- a) exceptional mobility, art. 98 LTFP
  | mobility93            -- b) mobility, art. 93 LTFP
  | telework              -- c) telework, arts. 165 ss. CT
  | other
  deriving DecidableEq, Repr

/-- Source: DL 40/2020 [corpo] art. 2 (vigor 1900-01-01). Scope. For b): a common competition among
workers with an indefinite public bond had no candidates, and no common competition open to workers
without a bond was opened for the same post within three months after it (`firstEnd` = end of the
deserted competition, `secondOpened` = opening of the later one, if any). -/
def covered (s : Situation) (noCandidates : Bool) (firstEnd : Date) (secondOpened : Option Date) :
    Bool :=
  match s with
  | .mobility98 => true
  | .telework => true
  | .mobility93 =>
      noCandidates &&
        (match secondOpened with
         | none => true
         | some d => decide (addMonths firstEnd 3 < d))
  | .other => false

theorem mob93_three_months (e d : Date) (h : ¬ addMonths e 3 < d) :
    covered .mobility93 true e (some d) = false := by
  simp [covered, h]

/-- Source: DL 40/2020 [corpo] art. 4 n.º 2 (vigor 2022-06-28). Temporary pecuniary compensation
for covered workers moved from outside to inside the interior territories (Portaria 208/2017
annex), unless ajudas de custo are paid. Amount by portaria (parameter). n.º 6: no IRS, no social
security contributions on it. -/
def compensationDue (isCovered fromOutsideInterior toInterior ajudasDeCusto : Bool) : Bool :=
  isCovered && fromOutsideInterior && toInterior && !ajudasDeCusto

/-- Source: DL 40/2020 [corpo] art. 4 n.º 6 (vigor 2022-06-28). Taxable / contributory base of the
compensation: zero. -/
def compensationTaxBase (_amount : Cents) : Cents := 0

/-- Source: DL 40/2020 [corpo] art. 4 n.º 3 b) (vigor 2022-06-28). Service dispensation of up to
five working days immediately before or after starting, counted as effective service. -/
def dispensationOk (placedInInterior : Bool) (days : Nat) : Bool := placedInInterior && days ≤ 5

/-- Source: DL 40/2020 [corpo] art. 4 n.º 3 c) (vigor 2022-06-28). Two extra holiday days while in
functions under an art. 2 figure. -/
def holidayDays (base : Nat) (placedInInterior underArt2 : Bool) : Nat :=
  if placedInInterior && underArt2 then base + 2 else base

/-- Source: DL 40/2020 [corpo] art. 4 n.º 3 d) (vigor 2022-06-28). Right to take 11 consecutive
working days of holidays together with the spouse / unmarried partner. -/
def jointHolidayOk (placedInInterior : Bool) (consecutiveDays : Nat) : Bool :=
  placedInInterior && consecutiveDays ≤ 11

/-- Source: DL 40/2020 [corpo] art. 4 n.º 3 e) (vigor 2022-06-28). Access condition to the young
families support: receiving abono de família or subsídio de parentalidade. -/
def familySupportAccess (placedInInterior abono parentalidade : Bool) : Bool :=
  placedInInterior && (abono || parentalidade)

/-- Source: DL 40/2020 [corpo] art. 4 n.º 5 (vigor 2022-06-28). Incentives must be returned if the
worker does not stay for the legal maximum period of the situation (`maxPeriodMonths`, external),
save well-founded reasons. -/
def mustRefund (monthsStayed maxPeriodMonths : Nat) (justified : Bool) : Bool :=
  decide (monthsStayed < maxPeriodMonths) && !justified

/-- Source: DL 40/2020 [corpo] art. 5 (vigor 1900-01-01). Review of the regime after three years
(counted from entry into force `eif`, a parameter). -/
def reviewDate (eif : Date) : Date := addMonths eif 36

/-- Source: DL 40/2020 [corpo] art. 6 (vigor 1900-01-01). Regulations due within 180 days of entry
into force. -/
def regulationDeadline40 (eif : Date) : Date := eif.addDays 180

/-! ## DL 61/2021 -/

/-- Source: DL 61/2021 [corpo] art. 18 (vigor 1900-01-01). Universidade da Maia: installation
regime for at most five academic years. -/
def installationOk (academicYears : Nat) : Bool := academicYears ≤ 5

/-! ## DL 78-A/2022 art. 2 — credit line for the social sector -/

/-- Source: DL 78-A/2022 [corpo] art. 2 n.º 1 (vigor 2023-11-25). Maximum financing of the line:
120 000 000 €. -/
def lineMax : Cents := 12000000000

/-- Source: DL 78-A/2022 [corpo] art. 2 n.º 2 (vigor 2023-11-25). Global ceiling of IGFSS
guarantees: 15 000 000 €, and within the limit of art. 106 n.º 6 Lei 24-D/2022 (`budgetLimit`,
external). -/
def guaranteeMax : Cents := 1500000000

def guaranteesOk (total budgetLimit : Cents) : Bool := total ≤ guaranteeMax && total ≤ budgetLimit

/-- Source: DL 78-A/2022 [corpo] art. 2 n.º 3 (vigor 2023-11-25). Loans granted until 2024-12-31;
the n.º 4 shareholder exemption covers guarantees granted until the same date. -/
def lineEnd : Date := ⟨2024, 12, 31⟩

def loanOk (granted : Date) (lineTotalAfter : Cents) : Bool :=
  decide (granted ≤ lineEnd) && lineTotalAfter ≤ lineMax

/-- Source: DL 78-A/2022 [corpo] art. 2 n.º 4 (vigor 2023-11-25). Guarantees by mutual guarantee
companies are exempt from the shareholder requirement of DL 211/98 art. 2 if granted by
2024-12-31. -/
def shareholderExempt (granted : Date) : Bool := decide (granted ≤ lineEnd)

theorem guarantee_share : guaranteeMax * 1000 = lineMax * 125 := by decide

/-! ## DL 80/2022 -/

/-- Source: DL 80/2022 [decreto] art. 5 n.º 1 (vigor 1900-01-01). Relations existing at entry into
force survive; n.º 2: if the property is needed for a strategic project IAPMEI may notify their
caducity, which takes effect three months after notification; n.º 3: never for residential leases.
Returns the caducity date, if any. -/
def caducityDate (neededForProject residentialLease : Bool) (notified : Option Date) :
    Option Date :=
  if neededForProject && !residentialLease then notified.map (addMonths · 3) else none

/-- Source: DL 80/2022 [decreto] art. 5 n.º 4 (vigor 1900-01-01). Written hearing within one month
of notification. -/
def hearingEnd (notified : Date) : Date := addMonths notified 1

/-- Source: DL 80/2022 [decreto] art. 5 n.º 5 (vigor 1900-01-01). Administrative possession only
after the three-month period. -/
def possessionAllowed (notified today : Date) : Bool := decide (addMonths notified 3 < today)

theorem hearing_before_caducity (n : Date) (hv : n.valid = true) :
    hearingEnd n < addMonths n 3 := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  obtain ⟨⟨⟨h1, h2⟩, _⟩, _⟩ := hv
  show (addMonths n 1).key < (addMonths n 3).key
  unfold addMonths Date.key
  simp only
  have hd : ∀ y m, 28 ≤ Date.daysInMonth y m := by
    intro y m; unfold Date.daysInMonth; split <;> (try split) <;> omega
  have a := hd (n.y + (n.m - 1 + 1) / 12) ((n.m - 1 + 1) % 12 + 1)
  have b := hd (n.y + (n.m - 1 + 3) / 12) ((n.m - 1 + 3) % 12 + 1)
  have c1 : min n.d (Date.daysInMonth (n.y + (n.m - 1 + 1) / 12) ((n.m - 1 + 1) % 12 + 1)) ≤ 31 := by
    have : Date.daysInMonth (n.y + (n.m - 1 + 1) / 12) ((n.m - 1 + 1) % 12 + 1) ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  have c2 := Nat.min_le_right n.d (Date.daysInMonth (n.y + (n.m - 1 + 3) / 12) ((n.m - 1 + 3) % 12 + 1))
  omega

theorem residential_never_lapses (p : Bool) (n : Option Date) : caducityDate p true n = none := by
  simp [caducityDate]

/-- Source: DL 80/2022 [decreto] art. 6 (vigor 1900-01-01). IAPMEI's inventory of residential or
habitable properties within 12 months (counted from entry into force, a parameter). -/
def inventoryDeadline (eif : Date) : Date := addMonths eif 12

/-! ## DL 62/2022 — EAHFMC -/

inductive Operation
  | edificacao | demolicao | remodelacaoTerrenos | desmontagem | equipamentos
  | loteamento | urbanizacao | other
  deriving DecidableEq, Repr

/-- Source: DL 62/2022 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Operations within the EAHFMC
exempt from RJUE prior control; n.º 2: also on existing irregular works. -/
def exempt (o : Operation) (inEAHFMC : Bool) : Bool :=
  inEAHFMC &&
    match o with
    | .edificacao | .demolicao | .remodelacaoTerrenos | .desmontagem | .equipamentos => true
    | _ => false

/-- Source: DL 62/2022 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Non-binding prior opinion of the
municipality (not for works by municipalities or their associations); tacitly favourable 10 days
after receipt. Returns whether the work may proceed on day `today`. -/
def mayExecute (byMunicipality : Bool) (received today : Date) (opinionIssued : Bool) : Bool :=
  byMunicipality || opinionIssued || decide (received.addDays 10 < today)

/-- Source: DL 62/2022 [decreto] art. 14 n.º 1 (vigor 1900-01-01). Preventive measures in the
EAHFMC area: subdivision, urbanisation works and construction/alteration/demolition are prohibited;
n.º 2: not operations exempt from prior control or needed for the EAHFMC; n.º 3: two years, unless
they cease earlier (`ceasedEarly`). -/
def prohibited (o : Operation) (inArea exemptFromControl neededForEAHFMC : Bool)
    (start today : Date) (ceasedEarly : Bool) : Bool :=
  let caught := match o with
    | .loteamento | .urbanizacao | .edificacao | .demolicao => true
    | _ => false
  inArea && caught && !exemptFromControl && !neededForEAHFMC && !ceasedEarly &&
    decide (today < addMonths start 24)

theorem eahfmc_exempt_not_prohibited (o : Operation) (n c : Bool) (s t : Date) :
    prohibited o true (exempt o true) n s t c = true → exempt o true = false := by
  cases o <;> simp [prohibited, exempt]

/-! ## DL 124/2023 -/

/-- Source: DL 124/2023 [corpo] art. 18-A (vigor 2025-03-28). Public-utility status of the
Associação until 2028-12-31. -/
def publicUtility (today : Date) : Bool := decide (today ≤ ⟨2028, 12, 31⟩)

/-! ## DL 95/2025 -/

/-- Source: DL 95/2025 [corpo] art. 4 n.º 1 (vigor 1900-01-01). School regulations adapted within
90 days of entry into force; n.º 2: the regime (incl. the mobile-device ban) applies regardless. -/
def adaptationDeadline (eif : Date) : Date := eif.addDays 90

def regimeApplies (eif today : Date) (_adapted : Bool) : Bool := decide (eif ≤ today)

/-! ## DL 102/2025 -/

inductive Destination | incm | ministry deriving DecidableEq, Repr

/-- Source: DL 102/2025 [corpo] art. 4 n.º 1 (vigor 2026-01-15). EMEC workers with a public-function
contract are integrated in INCM, keeping their regime; n.º 2: unless their reassignment to the
education ministry is considered necessary. -/
def destination (reassignmentNeeded : Bool) : Destination :=
  if reassignmentNeeded then .ministry else .incm

/-- Source: DL 102/2025 [corpo] art. 4 n.º 3 (vigor 2026-01-15). Joint proposal of the nominal list
within 60 days of entry into force. -/
def proposalDeadline (eif : Date) : Date := eif.addDays 60

inductive SocialRegime | convergent | general deriving DecidableEq, Repr

/-- Source: DL 102/2025 [corpo] art. 4 n.º 6 (vigor 2026-01-15). Workers reassigned to INCM may opt
at any time for a private-law contract (n.º 7: written agreement, ending the public contract and the
transitional post; n.º 9: effective on publication in the 2.ª série); n.º 11: they then fall under
the general social security regime; n.º 10: otherwise INCM pays the employer contributions to CGA
for those keeping the convergent regime. Returns (public contract ended, regime, INCM pays CGA). -/
def afterOption (d : Destination) (optedPrivate published : Bool) (prior : SocialRegime) :
    Bool × SocialRegime × Bool :=
  if d = .incm && optedPrivate && published then (true, .general, false)
  else (false, prior, d = .incm && prior = .convergent)

/-! ## DL 12/2026 -/

/-- Source: DL 12/2026 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Regulatory amendments approved
within 180 days of entry into force. -/
def regulationDeadline12 (eif : Date) : Date := eif.addDays 180

/-! ## DL 78/2026 — CITE -/

/-- Source: DL 78/2026 [decreto] art. 9 n.º 2 b) (vigor 1900-01-01). The annual plan for `year` is
approved in plenary during December of the preceding year. -/
def planApprovalOk (approval : Date) (year : Nat) : Bool := approval.y + 1 == year && approval.m == 12

/-- Source: DL 78/2026 [decreto] art. 9 n.º 2 c) (vigor 1900-01-01). The activity report for `year`
is submitted by the end of the first quarter of the following year. -/
def reportDeadline (year : Nat) : Date := ⟨year + 1, 3, 31⟩

/-- Source: DL 78/2026 [decreto] art. 9 n.º 3 (vigor 1900-01-01). The vice-president substitutes the
president in absences and impediments. -/
def actingChair (presidentAvailable : Bool) : String :=
  if presidentAvailable then "presidente" else "vice-presidente"

theorem cite_plan_before_year (a : Date) (y : Nat) (h : planApprovalOk a y = true) : a.y < y := by
  simp [planApprovalOk] at h; omega

theorem cite_report_after_year (y : Nat) (d : Date) (hd : d.y = y) (hv : d.valid = true) :
    d < reportDeadline y := by
  simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
  show d.key < (reportDeadline y).key
  unfold Date.key reportDeadline
  simp only
  have : d.m * 100 + d.d ≤ 12 * 100 + 31 := by
    have : Date.daysInMonth d.y d.m ≤ 31 := by
      unfold Date.daysInMonth; split <;> (try split) <;> omega
    omega
  rw [hd]; omega

/-- Source: DL 78/2026 [decreto] art. 12 n.º 1 (vigor 1900-01-01). Plenary on initiative of the
president or of one third of the members (`members` external). -/
def citePlenaryConvened (presidentInitiative : Bool) (requesting members : Nat) : Bool :=
  presidentInitiative || decide (members ≤ 3 * requesting)

/-- Source: DL 78/2026 [decreto] art. 12 n.º 2 (vigor 1900-01-01). Valid deliberation needs the
majority of members present in plenary; n.º 3: majority of votes of those present, the president
having a casting vote. -/
def citeDeliberates (present members forV against : Nat) (chairFor : Bool) : Bool :=
  decide (members < 2 * present) &&
    (decide (against < forV) || (forV == against && chairFor))

end Law.Acts.Varios.P2023
