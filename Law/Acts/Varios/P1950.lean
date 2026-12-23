import Law.Common

/-!
# Varios batch 1950: DL 68/2012, DL 126-C/2017, DL 30/2018, DL 107/2018, DL 15/2020, DL 81/2020, DL 113/2021

## Articles formalized
* DL 68/2012 (IPMA) art. 7 (conselho de orientação: three members, three-year renewable term, functions until
  substitution, unpaid), art. 8 (membership of the conselho científico, simple-majority election, three-year term),
  art. 9 (unidade de acompanhamento: five to nine external members, two recipients' representatives, at least three
  from foreign institutions "sempre que possível", three-year term), art. 10 (comissão paritária 2 + 2, one-year
  term, simple-majority president).
* DL 126-C/2017 art. 3 (initial capital 100 000 000 € in 10 000 000 000 units; minimum subscription one unit at
  0,01 €), art. 6 (conselho geral: meetings, quorum, absolute majority with casting vote, 10 working days' notice,
  prior ministerial authorisation of n.º 5 a)-d), the 5 000 000 € threshold), art. 7 (comité de investimento:
  3-5 personalities plus up to two representatives, routing of investments, 5 working days' notice, simple
  majority), art. 9 (31 May / 30 June / 30 days report deadlines, EU-funded expense authorisation, carry-over of
  balances, subcontracting with authorisation).
* DL 30/2018 art. 4 (ajuste direto simplificado up to 20 000 € per acquisition, invoice conforming to the CIVA).
* DL 107/2018 art. 2 (municipal competence on parking), art. 5 (30 + 30 days for SCoT), art. 6 (split of coima
  proceeds), art. 12 (effects from 2019-01-01, 60-day opt-out communication for 2019).
* DL 15/2020 art. 13 (running loans continue to the last instalment; one-year rescheduling by tripartite
  agreement).
* DL 81/2020 art. 11 (90 days to revise portarias), art. 13 (application in time, 120-day communication),
  art. 14 (entry into force on the first working day of the following month; DL 68/2019 changes after 90 days).
* DL 113/2021 art. 4 (five-yearly revision of the mental-health plans), art. 7, 9, 11 (size and constraints of
  CNSM, CRSM, CLSM; three-year terms), art. 18 (50 000 - 100 000 inhabitants; 40 teams by 2025, then by despacho),
  art. 31 (30-day designation deadline).

## Modelling choices and readings
* Dates: `Law.Date`; "N dias" are calendar days (`Date.addDays`), "N anos" are `addMonths (12 N)`. Working days skip
  Saturday/Sunday and an input holiday predicate `hol`. The minimum notices of DL 126-C/2017 arts.
  6 n.º 7 and 7 n.º 4 are counted back: at least 10 or 5 from the day of the notice, which counts,
  to the eve of the meeting.
* "maioria simples dos votos expressos" (elections): the winner has strictly more votes than every rival.
  "maioria absoluta de votos expressos" (DL 126-C/2017 art. 6 n.º 9): votes for > votes against (abstentions are not
  votes expressed); on a tie the president's casting vote decides.
* DL 126-C/2017 art. 6 n.º 5 g): the operation goes to the conselho geral when the operation exceeds 5 000 000 € or
  when the fund's cumulative participation in the company "perfaçam esse valor" (read: reaches ≥ 5 000 000 €).
* DL 107/2018 entry into force is not stated in the act (no such article in the DB): parameter `eif`. Publication
  dates (2018-11-29, 2020-10-02, 2021-12-14) are from the DB headers; DL 113/2021 art. 35 (entry into force the day
  after publication) was read from the DB for art. 31.
* DL 107/2018 art. 6: shares in milli-percent (`Rate`). Graves fiscalised by anyone other than municipal services
  are not covered by the article: `none`.
* Judgment calls are inputs: "sempre que possível" (DL 68/2012 art. 9 n.º 3), "quando seja possível a sua
  reformulação", "o IHRU entenda ainda o justificar" (DL 81/2020 art. 13).

## Findings
None.

## Notes
* DL 126-C/2017 art. 3: 100 000 000 € / 10 000 000 000 units = exactly the 0,01 € unit value of n.º 3
  (`capital_consistent`).
* DL 126-C/2017 art. 6 n.º 1 f) is a competence ("Designar ... o revisor oficial de contas e o auditor") misplaced in
  the composition list; n.º 5 f) repeats it without the auditor. Drafting slip; composition modelled from a)-e), g).
* DL 126-C/2017 art. 6 n.º 5 g): because of the cumulative limb, a first operation of exactly 5 000 000 € also goes to
  the conselho geral although it is not "superior a" 5 000 000 € (`exact_threshold_goes_to_conselho`); harmless.
* DL 126-C/2017: art. 9 q) (submission by 30 June) precedes the art. 6 n.º 4 approval meeting (by 15 July) by 15 days,
  and the IGF gets the 30 days between art. 9 p) and q) (`report_calendar_consistent`).
* DL 30/2018 art. 4 n.º 2 (which contracts are "tidos em conta" for the State) has nothing to aggregate under n.º 1,
  which caps each acquisition separately; a dead clause, noted only.
* DL 107/2018 art. 12 n.º 2 lacks a word ("até 60 dias corridos [após a] entrada em vigor"); read as "após". The
  opt-out concerned 2019 only and is spent. Art. 6: every covered case splits exactly 100 % (`split_sums_100`).
* DL 81/2020: the art. 11 deadline and the art. 14 n.º 2 start date coincide (2020-12-31, `art11_eq_art14_2`).

## Left out
DL 68/2012 art. 7 n.º 1-2, 6-7, art. 8 n.º 1, 5, art. 9 n.º 1, 7-8, art. 10 n.º 1, 5-6 (functions, competences, internal
rules); DL 126-C/2017 art. 3 n.º 2 and 4, art. 9 n.º 1 a)-f), j)-o), s)-u) (competences without a decidable condition);
DL 107/2018 art. 5 n.º 3-4 (form of acts, monthly information); DL 113/2021 art. 4 n.º 1, 3-4, art. 7-11 n.º 1
(competences), art. 18 n.º 2-6 (content of activity). DL 103/2012 art. 8 is triaged (reference to annex II).
-/

namespace Law.Acts.Varios.P1950

open Law

/-! ## Calendar helpers -/

/-- Add `k` calendar months, keeping the day number and clamping to the end of the target month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let m0 := t.m - 1 + k
  let y := t.y + m0 / 12
  let m := m0 % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Monday–Friday and not a holiday (`hol` is an input). -/
def isWorkingDay (hol : Date → Bool) (t : Date) : Bool := Date.weekday t < 5 && !hol t

/-- First working day on or after `t` (search bounded at 31 days). -/
def firstWorkingDayFrom (hol : Date → Bool) (t : Date) : Date :=
  let rec go : Nat → Nat → Date
    | 0, k => Date.addDays t k
    | fuel + 1, k => if isWorkingDay hol (Date.addDays t k) then Date.addDays t k else go fuel (k + 1)
  go 31 0

/-- The `k`-th working day after `t`. -/
def addWorkingDays (hol : Date → Bool) (t : Date) : Nat → Date
  | 0 => t
  | k + 1 => firstWorkingDayFrom hol (Date.addDays (addWorkingDays hol t k) 1)

/-- Simple-majority election: the candidate has strictly more votes than every rival. -/
def simpleMajorityWinner (votes : Nat) (rivals : List Nat) : Bool := rivals.all (· < votes)

/-! ## DL 68/2012 (IPMA) -/

/-- Source: DL 68/2012 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Conselho de orientação: one representative each of
the members of Government for the sea (presiding), economy and science. -/
structure CORep where
  sea : Nat
  economy : Nat
  science : Nat
  presidentIsSea : Bool

/-- Source: DL 68/2012 [corpo] art. 7 n.º 3 (vigor 1900-01-01). Valid composition: exactly one of each, the sea
representative presides. -/
def coValid (c : CORep) : Bool := c.sea == 1 && c.economy == 1 && c.science == 1 && c.presidentIsSea

/-- Source: DL 68/2012 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Three-year term, renewable for equal periods: end of
the `k`-th renewal of a term started on `start` (`k = 0` is the first term). -/
def coTermEnd (start : Date) (k : Nat) : Date := addMonths start (36 * (k + 1))

/-- Source: DL 68/2012 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Also n.º 8 (vigor 1900-01-01). A member stays in
office after the term until effective substitution; participation is unpaid (remuneration always 0). -/
def coInOffice (termEnd today : Date) (substituted : Bool) : Bool :=
  decide (today ≤ termEnd) || !substituted

/-- Source: DL 68/2012 [corpo] art. 7 n.º 8 (vigor 1900-01-01). Participation is not remunerated. -/
def coRemuneration : Cents := 0

theorem co_holdover (e t : Date) : coInOffice e t false = true := by simp [coInOffice]

/-- Qualifications relevant to DL 68/2012 art. 8 n.º 2. -/
structure Researcher where
  worksAtIPMA : Bool          -- "exerçam atividade na instituição", any title incl. bolseiro, any nationality
  doctorate : Bool            -- doutor or equivalent
  passedAuxExam : Bool        -- approved in access exams for investigador auxiliar
  researchCareerAtLeastAux : Bool
  teachingCareerAtLeastProfAux : Bool

/-- Source: DL 68/2012 [corpo] art. 8 n.º 2 (vigor 1900-01-01). Membership of the conselho científico. -/
def ccMember (r : Researcher) : Bool :=
  r.worksAtIPMA &&
    (r.doctorate || r.passedAuxExam || r.researchCareerAtLeastAux || r.teachingCareerAtLeastProfAux)

/-- Source: DL 68/2012 [corpo] art. 8 n.º 3 (vigor 1900-01-01). Also n.º 4 (vigor 1900-01-01). President elected by
secret ballot and simple majority of votes expressed, for three renewable years. -/
def ccPresidentElected (secret : Bool) (votes : Nat) (rivals : List Nat) : Bool :=
  secret && simpleMajorityWinner votes rivals

/-- Source: DL 68/2012 [corpo] art. 8 n.º 4 (vigor 1900-01-01). Three-year renewable term of the president. -/
def ccTermEnd (start : Date) (k : Nat) : Date := addMonths start (36 * (k + 1))

theorem ccMember_needs_ipma (r : Researcher) (h : r.worksAtIPMA = false) : ccMember r = false := by
  simp [ccMember, h]

/-- Composition of the unidade de acompanhamento (DL 68/2012 art. 9). -/
structure UAComp where
  members : Nat
  allExternal : Bool
  foreignInstitution : Nat
  recipientsReps : Nat
  proposedByCD : Bool
  homologatedBySea : Bool

/-- Source: DL 68/2012 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Also n.º 3-5 (vigor 1900-01-01). Five to nine
external members; at least three from foreign institutions when possible (`possible` is an input); two represent the
recipients; proposed by the conselho diretivo and homologated by the member of Government for the sea. -/
def uaValid (u : UAComp) (possible : Bool) : Bool :=
  decide (5 ≤ u.members) && decide (u.members ≤ 9) && u.allExternal &&
    (!possible || decide (3 ≤ u.foreignInstitution)) && decide (u.foreignInstitution ≤ u.members) &&
    u.recipientsReps == 2 && u.proposedByCD && u.homologatedBySea

/-- Source: DL 68/2012 [corpo] art. 9 n.º 6 (vigor 1900-01-01). Three-year renewable term. -/
def uaTermEnd (start : Date) (k : Nat) : Date := addMonths start (36 * (k + 1))

theorem ua_size_bounds (u : UAComp) (p : Bool) (h : uaValid u p = true) : 5 ≤ u.members ∧ u.members ≤ 9 := by
  simp [uaValid] at h
  omega

/-- Source: DL 68/2012 [corpo] art. 10 n.º 2 (vigor 1900-01-01). Comissão paritária: two workers' representatives
(elected by them) and two of the conselho diretivo. -/
def cpValid (workers board : Nat) (workersElected : Bool) : Bool :=
  workers == 2 && board == 2 && workersElected

/-- Source: DL 68/2012 [corpo] art. 10 n.º 3 (vigor 1900-01-01). President elected by peers, secret ballot, simple
majority. -/
def cpPresidentElected (secret : Bool) (votes : Nat) (rivals : List Nat) : Bool :=
  secret && simpleMajorityWinner votes rivals

/-- Source: DL 68/2012 [corpo] art. 10 n.º 4 (vigor 1900-01-01). One-year term; members stay until replaced. -/
def cpInOffice (start today : Date) (replaced : Bool) : Bool :=
  decide (today ≤ addMonths start 12) || !replaced

/-- With four members (2 + 2), a 2-2 tie produces no simple-majority winner. -/
theorem cp_tie_no_winner : cpPresidentElected true 2 [2] = false := by decide

/-! ## DL 126-C/2017 -/

/-- Source: DL 126-C/2017 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Initial capital 100 000 000,00 €, in cents. -/
def initialCapital : Cents := 10000000000

/-- Source: DL 126-C/2017 [corpo] art. 3 n.º 1 (vigor 1900-01-01). Represented by 10 mil milhões of units. -/
def initialUnits : Nat := 10000000000

/-- Source: DL 126-C/2017 [corpo] art. 3 n.º 3 (vigor 1900-01-01). Unit value 0,01 €, in cents. -/
def unitValue : Cents := 1

/-- Source: DL 126-C/2017 [corpo] art. 3 n.º 3 (vigor 1900-01-01). A subscription is valid with at least one unit;
its price is units × 0,01 €. -/
def subscriptionPrice (units : Nat) : Option Cents :=
  if 1 ≤ units then some (units * unitValue) else none

theorem capital_consistent : (initialUnits : Int) * unitValue = initialCapital := by decide

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 4 (vigor 2019-08-01). A meeting may be convened by the president or at the
request of at least three members. -/
def cgMeetingConvened (byPresident : Bool) (requestingMembers : Nat) : Bool :=
  byPresident || decide (3 ≤ requestingMembers)

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 4 (vigor 2019-08-01). Annual approval of reports and accounts by 15 July
of each year. -/
def cgApprovalDeadline (year : Nat) : Date := ⟨year, 7, 15⟩

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 4 (vigor 2019-08-01). At least one meeting per quarter: `meetings q` is
the number of meetings in quarter `q` (1-4). -/
def cgQuarterlyOk (meetings : Nat → Nat) : Bool := [1, 2, 3, 4].all (fun q => decide (1 ≤ meetings q))

/-- Competences of the conselho geral (DL 126-C/2017 art. 6 n.º 5). -/
inductive CGAct | plans | budgets | accounts | capital | regulations | roc | bigOperation
  deriving DecidableEq, Repr

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 6 (vigor 2019-08-01). Deliberations under n.º 5 a)-d) need prior
authorisation of the members of Government for development and cohesion and for the economy. -/
def needsMinisterialAuth : CGAct → Bool
  | .plans | .budgets | .accounts | .capital => true
  | _ => false

/-- Written notice with agenda at least 10 working days before the meeting, counted back from it.

Source: DL 126-C/2017 [corpo] art. 6 n.º 7 (vigor 2019-08-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def cgNoticeOk (hol : Date → Bool) (sent meeting : Date) (withAgenda : Bool) : Bool :=
  withAgenda && decide (addWorkingDays hol (Date.ofDays (sent.toDays - 1)) 10 < meeting)

/-- For a meeting on Friday 27 March 2026 (no holidays), Sunday the 15th is too late and Friday the
13th is in time. -/
example :
    let sentOn := fun sent : Date => cgNoticeOk (fun _ => false) sent ⟨2026, 3, 27⟩ true
    sentOn ⟨2026, 3, 15⟩ = false ∧ sentOn ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 9 (vigor 2019-08-01). Also n.º 10 (vigor 2019-08-01). Quorum: majority
of members present or represented (proxies by letter count as represented); absolute majority of votes expressed;
casting vote of the president on a tie. -/
def cgPasses (members presentOrRepresented votesFor votesAgainst : Nat) (presidentFor : Bool) : Bool :=
  decide (members < 2 * presentOrRepresented) &&
    (decide (votesAgainst < votesFor) || (votesFor == votesAgainst && presidentFor && 0 < votesFor))

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 8 (vigor 2019-08-01). Alternatively, unanimous written deliberation. -/
def cgWrittenUnanimous (members signedFor : Nat) : Bool := members == signedFor && 0 < members

theorem cg_no_quorum_no_pass (m p f a : Nat) (b : Bool) (h : 2 * p ≤ m) : cgPasses m p f a b = false := by
  have : ¬ m < 2 * p := by omega
  simp [cgPasses, this]

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 5 g) (vigor 2019-08-01). Threshold 5 000 000,00 €, in cents. -/
def bigOperationThreshold : Cents := 500000000

/-- Source: DL 126-C/2017 [corpo] art. 6 n.º 5 g) (vigor 2019-08-01). Also art. 7 n.º 1 (vigor 1900-01-01). An
operation (amount `op`, prior participation in the same company `prior`) goes to the conselho geral when it exceeds
5 000 000 € or brings the participation per company to that value; otherwise the comité de investimento approves. -/
def goesToConselhoGeral (op prior : Cents) : Bool :=
  decide (bigOperationThreshold < op) || decide (bigOperationThreshold ≤ prior + op)

theorem exact_threshold_goes_to_conselho : goesToConselhoGeral bigOperationThreshold 0 = true := by decide

/-- Source: DL 126-C/2017 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Comité: 3 to 5 personalities designated by the
two members of Government (one presides) plus up to two representatives of the manager. -/
def ciValid (personalities managerReps : Nat) (presidentIsPersonality : Bool) : Bool :=
  decide (3 ≤ personalities) && decide (personalities ≤ 5) && decide (managerReps ≤ 2) && presidentIsPersonality

theorem ci_size (p r : Nat) (b : Bool) (h : ciValid p r b = true) : 3 ≤ p + r ∧ p + r ≤ 7 := by
  simp [ciValid] at h
  omega

/-- Written notice by the manager, with agenda, at least 5 working days before the meeting, counted
back from it.

Source: DL 126-C/2017 [corpo] art. 7 n.º 4 (vigor 1900-01-01); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def ciNoticeOk (hol : Date → Bool) (sent meeting : Date) (withAgenda : Bool) : Bool :=
  withAgenda && decide (addWorkingDays hol (Date.ofDays (sent.toDays - 1)) 5 < meeting)

/-- For a meeting on Friday 20 March 2026 (no holidays), Sunday the 15th is too late and Friday the
13th is in time. -/
example :
    let sentOn := fun sent : Date => ciNoticeOk (fun _ => false) sent ⟨2026, 3, 20⟩ true
    sentOn ⟨2026, 3, 15⟩ = false ∧ sentOn ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- Source: DL 126-C/2017 [corpo] art. 7 n.º 5 (vigor 1900-01-01). Simple majority (for > against), with the written
record of each vote. -/
def ciPasses (votesFor votesAgainst : Nat) (recorded : Bool) : Bool :=
  decide (votesAgainst < votesFor) && recorded

/-- Source: DL 126-C/2017 [corpo] art. 9 n.º 1 p) (vigor 2018-06-21). Reports and accounts of year `y - 1` to the IGF
by 31 May of year `y`, with the ROC report. -/
def igfDeadline (y : Nat) : Date := ⟨y, 5, 31⟩

/-- Source: DL 126-C/2017 [corpo] art. 9 n.º 1 q) (vigor 2018-06-21). Submission to the conselho geral by 30 June,
with the IGF opinion and the ROC report. -/
def cgSubmissionDeadline (y : Nat) : Date := ⟨y, 6, 30⟩

/-- Source: DL 126-C/2017 [corpo] art. 9 n.º 1 r) (vigor 2018-06-21). Approved reports to the members of Government
within 30 days of approval. -/
def ministersDeadline (approval : Date) : Date := Date.addDays approval 30

/-- Source: DL 126-C/2017 [corpo] art. 9 n.º 1 h) (vigor 2018-06-21). Also i) (vigor 2018-06-21). The manager
authorises, regardless of value, expenses of contracts exclusively financed by European funds and the European-funded
part of co-financed contracts (`euPart` of `total`); returns the amount it may authorise. -/
def managerMayAuthorise (exclusivelyEU : Bool) (total euPart : Cents) : Cents :=
  if exclusivelyEU then total else euPart

/-- Source: DL 126-C/2017 [corpo] art. 9 n.º 1 g) (vigor 2018-06-21). Balances carry over automatically when they
come from European-fund revenue and are meant for financial assets. -/
def balanceCarriesOver (fromEUFunds forFinancialAssets : Bool) : Bool := fromEUFunds && forFinancialAssets

/-- Source: DL 126-C/2017 [corpo] art. 9 n.º 2 (vigor 2018-06-21). Subcontracting technical services needs
authorisation of the conselho geral. -/
def maySubcontract (technical authorisedByCG : Bool) : Bool := technical && authorisedByCG

theorem report_calendar_consistent (y : Nat) :
    igfDeadline y < cgSubmissionDeadline y ∧ cgSubmissionDeadline y < cgApprovalDeadline y := by
  constructor <;> (show Date.key _ < Date.key _; simp [igfDeadline, cgSubmissionDeadline, cgApprovalDeadline, Date.key])

example : Date.addDays (igfDeadline 2025) 30 = cgSubmissionDeadline 2025 := by decide +kernel
example : Date.addDays (cgSubmissionDeadline 2025) 15 = cgApprovalDeadline 2025 := by decide +kernel

/-! ## DL 30/2018 -/

/-- Source: DL 30/2018 [corpo] art. 4 n.º 1 (vigor 2024-01-30). Ceiling per acquisition 20 000 €, in cents. -/
def simplifiedCap : Cents := 2000000

/-- Source: DL 30/2018 [corpo] art. 4 n.º 1 (vigor 2024-01-30). Also n.º 3 (vigor 2024-01-30). Ajuste direto
simplificado for travel and accommodation services bought on the Internet by an art. 2 entity, adjudicated on the
invoice, at most 20 000 € per acquisition, the invoice meeting the CIVA requirements. -/
def simplifiedDirectAward (art2Entity travelOrAccommodation viaInternet invoiceCIVA : Bool) (amount : Cents) : Bool :=
  art2Entity && travelOrAccommodation && viaInternet && invoiceCIVA && decide (amount ≤ simplifiedCap)

/-! ## DL 107/2018 -/

/-- Source: DL 107/2018 [corpo] art. 2 n.º 1 a) (vigor 1900-01-01). Municipal competence to regulate and inspect
parking: inside localities, or outside them when under municipal jurisdiction. -/
def municipalParkingCompetence (insideLocality municipalJurisdiction : Bool) : Bool :=
  insideLocality || municipalJurisdiction

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 107/2018 [corpo] art. 2 n.º 1 b) (vigor 1900-01-01). Municipal competence to process and decide road
contraordenações: only leves on prohibited, improper or abusive parking, inside localities or outside under
municipal jurisdiction. -/
def municipalProcessing (s : Severity) (parkingInfraction insideLocality municipalJurisdiction : Bool) : Bool :=
  s == .leve && parkingInfraction && (insideLocality || municipalJurisdiction)

/-- Source: DL 107/2018 [corpo] art. 5 n.º 1 (vigor 1900-01-01). Publication date (DB header) 2018-11-29 plus 30
days: deadline for municipalities to request SCoT access. -/
def scotRequestDeadline : Date := Date.addDays ⟨2018, 11, 29⟩ 30

/-- Source: DL 107/2018 [corpo] art. 5 n.º 2 (vigor 1900-01-01). Connection within 30 days of receipt of the request. -/
def scotConnectionDeadline (received : Date) : Date := Date.addDays received 30

theorem scot_request_deadline : scotRequestDeadline = ⟨2018, 12, 29⟩ := by decide +kernel

inductive Enforcer | municipal | securityForces | localCompany | concessionaire
  deriving DecidableEq, Repr

/-- Shares in milli-percent: (município, fiscalizing entity, Estado, ANSR). -/
structure Split where
  municipio : Rate
  fiscalizador : Rate
  estado : Rate
  ansr : Rate
  deriving DecidableEq, Repr

/-- Source: DL 107/2018 [corpo] art. 6 n.º 1-5 (vigor 1900-01-01). Destination of coima proceeds for parking
contraordenações (n.º 6: also amounts collected in court). Leves: 100 % município, except security forces 30 / 70.
Graves fiscalised by municipal services: 55 % município, 35 % Estado, 10 % ANSR. Other cases: not covered. -/
def coimaSplit : Severity → Enforcer → Option Split
  | .leve, .municipal => some ⟨100000, 0, 0, 0⟩
  | .leve, .securityForces => some ⟨70000, 30000, 0, 0⟩
  | .leve, .localCompany => some ⟨100000, 0, 0, 0⟩
  | .leve, .concessionaire => some ⟨100000, 0, 0, 0⟩
  | .grave, .municipal => some ⟨55000, 0, 35000, 10000⟩
  | _, _ => none

theorem split_sums_100 : ∀ s e sp, coimaSplit s e = some sp →
    sp.municipio + sp.fiscalizador + sp.estado + sp.ansr = 100000 := by
  intro s e sp h
  cases s <;> cases e <;> simp [coimaSplit] at h <;> subst h <;> decide

/-- Source: DL 107/2018 [corpo] art. 12 n.º 1 (vigor 1900-01-01). Effects from 1 January 2019. -/
def effectsDate : Date := ⟨2019, 1, 1⟩

/-- Source: DL 107/2018 [corpo] art. 12 n.º 2 (vigor 1900-01-01). For 2019, a municipality opting out communicates it
to the DGAL, after prior deliberation of its deliberative body, within 60 calendar days of entry into force (`eif`,
not in the DB: parameter). -/
def optOutValid (eif communicated : Date) (priorDeliberation : Bool) : Bool :=
  priorDeliberation && decide (communicated ≤ Date.addDays eif 60)

/-! ## DL 15/2020 -/

/-- Source: DL 15/2020 [corpo] art. 13 n.º 1 (vigor 1900-01-01). Also n.º 2 (vigor 1900-01-01). Loans running at
entry into force last until the last instalment (`lastInstalment`); they may be rescheduled by one more year by
agreement of the beneficiary, IFAP and the lender. Returns the latest admissible end date. -/
def loanLatestEnd (lastInstalment : Date) (beneficiary ifap lender : Bool) : Date :=
  if beneficiary && ifap && lender then addMonths lastInstalment 12 else lastInstalment

theorem no_reschedule_without_ifap (d : Date) (b l : Bool) : loanLatestEnd d b false l = d := by
  simp [loanLatestEnd]

/-! ## DL 81/2020 -/

/-- Publication date of DL 81/2020 (DB header). -/
def dl81Publication : Date := ⟨2020, 10, 2⟩

/-- Source: DL 81/2020 [corpo] art. 11 (vigor 1900-01-01). Portarias revised within 90 days of publication. -/
def portariaRevisionDeadline : Date := Date.addDays dl81Publication 90

/-- Source: DL 81/2020 [corpo] art. 14 n.º 1 (vigor 1900-01-01). Entry into force on the first working day of the
month following publication (holidays `hol` are an input). -/
def dl81EntryIntoForce (hol : Date → Bool) : Date := firstWorkingDayFrom hol ⟨2020, 11, 1⟩

/-- Source: DL 81/2020 [corpo] art. 14 n.º 2 (vigor 1900-01-01). Amendments to DL 68/2019 enter into force 90 days
after publication. -/
def dl68AmendmentsEntry : Date := Date.addDays dl81Publication 90

theorem art11_eq_art14_2 : portariaRevisionDeadline = dl68AmendmentsEntry ∧
    portariaRevisionDeadline = ⟨2020, 12, 31⟩ := by decide +kernel

/-- 2020-11-01 is a Sunday, so without holidays entry into force is Monday 2020-11-02. -/
theorem dl81_eif_no_holidays : dl81EntryIntoForce (fun _ => false) = ⟨2020, 11, 2⟩ := by decide +kernel

/-- Source: DL 81/2020 [corpo] art. 13 n.º 1 (vigor 1900-01-01). The amended regimes (1.º Direito, Porta de Entrada)
apply to applications not yet approved by the IHRU, and may apply to approved ones when reformulation is possible. -/
def newRegimeApplies (approved reformulationPossible : Bool) : Bool :=
  !approved || reformulationPossible

/-- Source: DL 81/2020 [corpo] art. 13 n.º 2 (vigor 1900-01-01). DL 37/2018 art. 18 n.º 4 applies to buildings already
financed under 1.º Direito, and to works in progress when the IHRU judges their execution level justifies it. -/
def art18n4Applies (alreadyFinanced worksInProgress ihruJustifies : Bool) : Bool :=
  alreadyFinanced || (worksInProgress && ihruJustifies)

/-- Source: DL 81/2020 [corpo] art. 13 n.º 3 (vigor 1900-01-01). Communication to direct beneficiaries within 120 days
of entry into force, for Estratégias Locais already approved at that date. -/
def elhCommunicationDeadline (hol : Date → Bool) : Date := Date.addDays (dl81EntryIntoForce hol) 120

/-- Source: DL 81/2020 [corpo] art. 13 n.º 4 (vigor 1900-01-01). New DL 29/2018 art. 14 applies to new temporary
housing situations; its maximum period also applies to existing ones whose permanent solution is not yet available. -/
def newMaxPeriodApplies (newSituation permanentSolutionAvailable : Bool) : Bool :=
  newSituation || !permanentSolutionAvailable

/-! ## DL 113/2021 -/

/-- Source: DL 113/2021 [corpo] art. 4 n.º 2 (vigor 1900-01-01). National and regional mental-health plans revised
every five years: year of the next revision. -/
def nextPlanRevision (lastRevisionYear : Nat) : Nat := lastRevisionYear + 5

/-- Source: DL 113/2021 [corpo] art. 7 n.º 2 (vigor 2023-08-20). Size of the CNSM given the number of regional
coordinators (al. q): a)-p) and r)-aa) are fixed (1,1,1,2,1,1,3,1,1,1,1,1,1,1,1,1; 2,2,2,3,3,4,2,2,4,1). -/
def cnsmSize (regionalCoordinators : Nat) : Nat :=
  [1, 1, 1, 2, 1, 1, 3, 1, 1, 1, 1, 1, 1, 1, 1, 1].sum + regionalCoordinators +
    [2, 2, 2, 3, 3, 4, 2, 2, 4, 1].sum

theorem cnsm_fixed_44 (r : Nat) : cnsmSize r = 44 + r := by simp [cnsmSize]; omega

/-- Source: DL 113/2021 [corpo] art. 7 n.º 2 u) (vigor 2023-08-20). Of the two social workers and one occupational
therapist, at least two belong to child and adolescent services. Also v): one of the three societies from that
sector. -/
def cnsmChildConstraints (uChild vChild : Nat) : Bool :=
  decide (2 ≤ uChild) && decide (uChild ≤ 3) && vChild == 1

/-- Source: DL 113/2021 [corpo] art. 9 n.º 2 (vigor 1900-01-01). Also n.º 3 (vigor 1900-01-01). Size of a CRSM given
the numbers of regional and local service directors and religious institutes, plus one representative when the
region has no regional child and adolescent services. -/
def crsmSize (regionalDirectors localDirectors religious : Nat) (regionalChildServices : Bool) : Nat :=
  1 + regionalDirectors + localDirectors + 2 + 1 + 3 + 4 + 1 + religious + 1 + 4 + 1 + 1 + 1 + 1 + 1 +
    (if regionalChildServices then 0 else 1)

theorem crsm_fixed (a b c : Nat) (s : Bool) :
    crsmSize a b c s = 22 + a + b + c + (if s then 0 else 1) := by simp [crsmSize]; omega

/-- Source: DL 113/2021 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Size of a CLSM given the number of municipalities
covered (al. b); c) has one of the two from child and adolescent mental health. -/
def clsmSize (municipalities : Nat) : Nat := 1 + municipalities + 2 + 1 + 2 + 1 + 1 + 1 + 1 + 1 + 1

theorem clsm_fixed (m : Nat) : clsmSize m = 12 + m := by simp [clsmSize]; omega

/-- Source: DL 113/2021 [corpo] art. 7 n.º 3 (vigor 2023-08-20). Also art. 9 n.º 4 (vigor 1900-01-01) and art. 11
n.º 3 (vigor 1900-01-01). Three-year term of CNSM, CRSM and CLSM members. -/
def councilTermEnd (start : Date) : Date := addMonths start 36

/-- Source: DL 113/2021 [corpo] art. 18 n.º 1 (vigor 1900-01-01). A community team covers 50 000 to 100 000
inhabitants. -/
def teamPopulationOk (inhabitants : Nat) : Bool := decide (50000 ≤ inhabitants) && decide (inhabitants ≤ 100000)

/-- Source: DL 113/2021 [corpo] art. 18 n.º 7 (vigor 1900-01-01). Teams to create: 40 by 2025 (PRR); from 2026 the
annual number is fixed by despacho (`despacho year`, a parameter). Returns the target for `year`: cumulative 40 up to
2025, the despacho number afterwards. -/
def teamsTarget (despacho : Nat → Nat) (year : Nat) : Nat := if year ≤ 2025 then 40 else despacho year

theorem population_band_width : teamPopulationOk 100000 = true ∧ teamPopulationOk 100001 = false ∧
    teamPopulationOk 49999 = false := by decide

/-- Source: DL 113/2021 [corpo] art. 31 n.º 1 (vigor 1900-01-01). Also n.º 2 (vigor 1900-01-01). National and regional
coordination designated within 30 days of entry into force; entry into force is the day after publication
(2021-12-14), per art. 35. -/
def designationDeadline : Date := Date.addDays (Date.addDays ⟨2021, 12, 14⟩ 1) 30

/-- Source: DL 113/2021 [corpo] art. 35 (vigor 1900-01-01). Entry into force the day after publication. -/
def dl113EntryIntoForce : Date := Date.addDays ⟨2021, 12, 14⟩ 1

theorem designation_deadline : dl113EntryIntoForce = ⟨2021, 12, 15⟩ ∧ designationDeadline = ⟨2022, 1, 14⟩ := by
  decide +kernel

end Law.Acts.Varios.P1950
