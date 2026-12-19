import Law.Common

/-!
# DLR 36/2021/A — Azores Legislative Assembly: services, budget and staff, batch 007

Decreto Legislativo Regional n.º 36/2021/A (DR I série n.º 232/2021, 2021-11-30), organic statute of the
services of the Assembleia Legislativa da Região Autónoma dos Açores.

## Articles formalized ([corpo])
15 (Conselho Administrativo: quorum, casting vote, substitution, ordinary/extraordinary meetings),
17 (attendance fee 10 % of the secretary-general's salary), 21 (secretary-general: appointment, dismissal,
incompatibilities), 24 (≤ 2 coordinators, 10 % complement), 33 (parliamentary group offices: individual pay
cap, annual staff budget in RMMG), 36 (budget approval calendar), 41 (expenditure authorisation tiers),
46 (account calendar), 47 (exceptional integration of staff), 48 (integration of dismissed group staff),
49 (90-day deadline for the organic structure).

## Modelling choices and readings
* Money in cents, rates in milli-percent (`Law.Common`). Percentages are kept exact with `Law.scaled`.
* Art. 13 (read from the DB, outside the batch) gives the Conselho three members: secretary-general,
  finance head, and a member designated by the President. Art. 15 n.º 1 casting vote is read as belonging
  to whoever presides (the substitute of n.º 2 included).
* Votes: each present member votes for, against, or abstains; a motion passes on more for than against,
  ties are broken by the presiding member's vote (if he voted for/against), otherwise it fails.
* Art. 15 n.º 3: the 24-hour notice and the agenda are required for extraordinary meetings ("neste caso").
* Art. 33 n.º 6: annual ceiling computed exactly in half-RMMG units (`capTwice`), since 13,5 and 17,5 are
  not integers; `cap` floors to cents. The RMMG na RAA is a parameter.
* Art. 36 n.º 2 / art. 46 n.º 1: "até 15 dias antes" read as `date + 15 ≤ deadline` in calendar days.
  Art. 46 n.º 2 "após o parecer": the opinion date must not be later than the approval date.
* Art. 41: each "até" limit inclusive; a body is competent for any amount up to its own ceiling (the lowest
  competent body is also given).
* Art. 47: entry into force 2021-12-01 (art. 51: "no dia seguinte ao da sua publicação", publication
  2021-11-30). "Há mais de dois anos" strict; the end date of the XIII Legislature is a parameter.
* Art. 48: years of service counted in days (full- and part-time alike, n.º 2), threshold 4 × 365 + 1 days;
  "de forma continuada" and the qualifications/no-permanent-job conditions are Bool inputs.
* Art. 49: the 90-day period has no stated trigger; read as running from the entry into force.

## Notes (not findings)
* Art. 15: with two members present the presiding member's vote always decides (`two_present_president_decides`);
  with all three present and no abstentions a tie is impossible (`full_no_abstention_no_tie`).
* Art. 17 and art. 24 n.º 3 both fix 10 % of the secretary-general's monthly salary (per meeting / per month).
* Art. 33 n.º 4 and n.º 9 overlap (compulsory enrolment in the general social-security scheme); n.º 7 cites
  "números anterior" (drafting slip). The ceiling jumps by 14 × 14 RMMG between 16 and 17 deputies
  (`cap_jump_16_17`) but stays monotone in the number of deputies within groups (`groupCap_mono`).
* Art. 47: the first branch (> 2 years at entry into force) is subsumed by the second whenever the XIII
  Legislature ends after the entry into force (`integration_first_branch_subsumed`).
* Art. 49 says the structure is approved "pela Assembleia Legislativa"; art. 23 (read from the DB) says by
  decreto legislativo regional — consistent.

## Findings
None.

## Left out
Art. 21 n.º 1 / 7 (equivalence to regional director, delegation under Lei 2/2004: reference only),
art. 33 n.º 2, 8, 10, 11 (procedure and payroll processing), art. 47 / 48 selection procedure details.
-/

namespace Law.Acts.DLR_36_2021_A.P007

open Law

/-! ## Art. 15 — Conselho Administrativo -/

/-- Members of the Conselho Administrativo (art. 13 a)–c)). -/
inductive Member | secGeral | finance | designee
  deriving DecidableEq, Repr

inductive Vote | yes | no | abstain
  deriving DecidableEq, Repr

/-- Source: DLR 36/2021/A [corpo] art. 13 (vigor 1900-01-01). The Conselho has three members (a)–c)). -/
def allMembers : List Member := [.secGeral, .finance, .designee]

/-- A meeting: the vote of each member, `none` if absent. -/
structure Meeting where
  sg : Option Vote
  fin : Option Vote
  des : Option Vote
  deriving DecidableEq, Repr

def Meeting.votes (m : Meeting) : List Vote := [m.sg, m.fin, m.des].filterMap id

/-- Source: DLR 36/2021/A [corpo] art. 15 n.º 4 (vigor 1900-01-01). Deliberations valid with two members present. -/
def quorate (m : Meeting) : Bool := m.votes.length ≥ 2

/-- Source: DLR 36/2021/A [corpo] art. 15 n.º 1 (vigor 1900-01-01). Presiding member: the secretary-general,
replaced in absence by the art. 13 c) designee (n.º 2). -/
def presiding (m : Meeting) : Option Member :=
  if m.sg.isSome then some .secGeral else if m.des.isSome then some .designee else none

/-- Vote of the presiding member. -/
def presidingVote (m : Meeting) : Option Vote :=
  match presiding m with
  | some .secGeral => m.sg
  | some .designee => m.des
  | _ => none

def countV (v : Vote) (m : Meeting) : Nat := (m.votes.filter (· == v)).length

/-- Source: DLR 36/2021/A [corpo] art. 15 n.º 1, n.º 4 (vigor 1900-01-01). Outcome: requires quorum; majority of
votes cast; casting vote of the presiding member on a tie. -/
def approved (m : Meeting) : Bool :=
  quorate m &&
    (countV .yes m > countV .no m ||
      (countV .yes m == countV .no m && presidingVote m == some .yes))

/-- Source: DLR 36/2021/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). Extraordinary meeting: convened by the
President (own initiative or at the request of two members), with ≥ 24 hours' notice and agenda. -/
def extraordinaryValid (convenedByPresident ownInitiative : Bool) (requestingMembers noticeHours : Nat)
    (agendaGiven : Bool) : Bool :=
  convenedByPresident && (ownInitiative || requestingMembers ≥ 2) && noticeHours ≥ 24 && agendaGiven

/-- Source: DLR 36/2021/A [corpo] art. 15 n.º 3 (vigor 1900-01-01). At least one ordinary meeting per month. -/
def ordinaryDutyMet (meetingsInMonth : Nat) : Bool := meetingsInMonth ≥ 1

/-- With exactly two members present who both vote, the presiding member's vote decides. -/
theorem two_present_president_decides (a b : Vote) (ha : a ≠ .abstain) (hb : b ≠ .abstain) :
    approved ⟨some a, some b, none⟩ = (a == .yes) ∧
    approved ⟨some a, none, some b⟩ = (a == .yes) ∧
    approved ⟨none, some b, some a⟩ = (a == .yes) := by
  cases a <;> cases b <;> simp_all <;> decide

/-- All three present and none abstains: no tie, so the casting vote never matters. -/
theorem full_no_abstention_no_tie (a b c : Vote) (ha : a ≠ .abstain) (hb : b ≠ .abstain)
    (hc : c ≠ .abstain) : countV .yes ⟨some a, some b, some c⟩ ≠ countV .no ⟨some a, some b, some c⟩ := by
  cases a <;> cases b <;> cases c <;> simp_all <;> decide

/-- A single member never forms a quorum. -/
theorem single_member_no_quorum (v : Vote) :
    approved ⟨some v, none, none⟩ = false ∧ approved ⟨none, some v, none⟩ = false ∧
    approved ⟨none, none, some v⟩ = false := by
  cases v <;> decide

/-! ## Art. 17 and art. 24 — 10 % of the secretary-general's salary -/

/-- 10 % in milli-percent. -/
def tenPct : Rate := 10000

/-- Source: DLR 36/2021/A [corpo] art. 17 (vigor 1900-01-01). Attendance fees of the art. 13 c) member not paid
by the Assembly: 10 % of the secretary-general's gross monthly salary per meeting (exact, 10⁻⁵ cent). -/
def attendanceFees (paidByAssembly : Bool) (sgSalary : Cents) (meetings : Nat) : Int :=
  if paidByAssembly then 0 else meetings * scaled sgSalary tenPct

/-- Source: DLR 36/2021/A [corpo] art. 24 n.º 1 (vigor 1900-01-01). At most two coordinators; n.º 2: chosen from
the Assembly's staff, on proposal of the secretary-general after favourable opinion of the Conselho. -/
def coordinatorAppointmentValid (current : Nat) (fromStaff sgProposal caFavourable byPresident : Bool) : Bool :=
  current + 1 ≤ 2 && fromStaff && sgProposal && caFavourable && byPresident

/-- Source: DLR 36/2021/A [corpo] art. 24 n.º 3 (vigor 1900-01-01). Coordinator complement: 10 % of the
secretary-general's gross monthly salary (exact, 10⁻⁵ cent). -/
def coordinatorComplement (sgSalary : Cents) : Int := scaled sgSalary tenPct

/-! ## Art. 21 — secretary-general -/

/-- Source: DLR 36/2021/A [corpo] art. 21 n.º 2, n.º 4 (vigor 2025-05-08). Appointment or dismissal: by the
President's despacho, with favourable opinion of the Mesa (dismissal possible at any time, n.º 3). -/
def sgActValid (byPresident mesaFavourable : Bool) : Bool := byPresident && mesaFavourable

/-- Source: DLR 36/2021/A [corpo] art. 21 n.º 2 (vigor 2025-05-08). The secretary-general stays in office until
the next one is appointed (term = legislature), unless dismissed. -/
def sgInOffice (appointed dismissed successorAppointed : Bool) : Bool :=
  appointed && !dismissed && !successorAppointed

/-- Source: DLR 36/2021/A [corpo] art. 21 n.º 5 (vigor 2025-05-08). Other activity allowed only if ex officio, or of
recognised public interest and authorised by the President; private professional activity never. -/
def sgOtherActivityAllowed (isPrivateProfessional exOfficio publicInterest authorised : Bool) : Bool :=
  !isPrivateProfessional && (exOfficio || (publicInterest && authorised))

/-! ## Art. 33 — parliamentary group offices -/

/-- Source: DLR 36/2021/A [corpo] art. 33 n.º 3 (vigor 2025-05-08). Base pay plus supplements of office staff may not
exceed a sitting deputy's gross monthly pay. -/
def staffPayAllowed (base supplements deputyPay : Cents) : Bool := base + supplements ≤ deputyPay

inductive Body | representation | group
  deriving DecidableEq, Repr

/-- Twice the base multiplier of n.º 6 (13,5 → 27). -/
def baseTwice : Body → Nat → Nat
  | .representation, _ => 22
  | .group, n => if n ≤ 3 then 27 else if n ≤ 16 then 36 else if n ≤ 28 then 64 else 70

/-- Source: DLR 36/2021/A [corpo] art. 33 n.º 6 (vigor 2025-05-08). Annual staff budget, doubled to stay exact:
2 × (k × 14 × RMMG + 17,5 × RMMG × deputies), k = 11 / 13,5 / 18 / 32 / 35 by tier. -/
def capTwice (b : Body) (deputies : Nat) (rmmg : Cents) : Int :=
  ((baseTwice b deputies * 14 + 35 * deputies : Nat) : Int) * rmmg

/-- Source: DLR 36/2021/A [corpo] art. 33 n.º 6 (vigor 2025-05-08). Annual ceiling in cents (floor). -/
def cap (b : Body) (deputies : Nat) (rmmg : Cents) : Int := capTwice b deputies rmmg / 2

/-- Source: DLR 36/2021/A [corpo] art. 33 n.º 6, n.º 7 (vigor 2025-05-08). Annual personnel spending within the ceiling. -/
def spendingAllowed (b : Body) (deputies : Nat) (rmmg spending : Cents) : Bool :=
  2 * spending ≤ capTwice b deputies rmmg

/-- Within groups the ceiling never decreases with the number of deputies. -/
theorem groupCap_mono (n : Nat) (rmmg : Cents) (h : 0 ≤ rmmg) :
    capTwice .group n rmmg ≤ capTwice .group (n + 1) rmmg := by
  unfold capTwice baseTwice
  apply Int.mul_le_mul_of_nonneg_right _ h
  apply Int.ofNat_le.mpr
  repeat' (first | omega | split)

/-- Cliff between 16 and 17 deputies: (32 − 18) × 14 RMMG extra, plus 17,5 RMMG for the extra deputy. -/
theorem cap_jump_16_17 (rmmg : Cents) :
    capTwice .group 17 rmmg - capTwice .group 16 rmmg = 2 * (14 * 14) * rmmg + 35 * rmmg := by
  simp only [capTwice, baseTwice]
  simp (config := { decide := true })
  omega

/-! ## Art. 36 and art. 46 — budget and account calendar -/

/-- Source: DLR 36/2021/A [corpo] art. 36 n.º 2 (vigor 1900-01-01). Budget approved by the Plenário in September;
in the last year of the legislature, at least 15 days before the regional budget proposal is presented. -/
def budgetApprovalOnTime (lastYear : Bool) (approval regionalBudgetPresentation : Date) : Bool :=
  if lastYear then approval.toDays + 15 ≤ regionalBudgetPresentation.toDays
  else approval.m == 9

/-- Source: DLR 36/2021/A [corpo] art. 36 n.º 1 (vigor 1900-01-01). Draft by the Conselho, submitted to the Mesa,
proposed by the Mesa to the Plenário. -/
def budgetProcedureValid (draftByCA mesaProposal plenaryApproval : Bool) : Bool :=
  draftByCA && mesaProposal && plenaryApproval

/-- Source: DLR 36/2021/A [corpo] art. 46 n.º 1 (vigor 2025-05-08). Account organised at least 15 days before the
legal deadline for submission to the Tribunal de Contas. -/
def accountOrganisedOnTime (organised tcDeadline : Date) : Bool :=
  organised.toDays + 15 ≤ tcDeadline.toDays

/-- Source: DLR 36/2021/A [corpo] art. 46 n.º 2 (vigor 2025-05-08). Account approved by the Plenário after the
Tribunal de Contas opinion. -/
def accountApprovalValid (opinion : Option Date) (approval : Date) : Bool :=
  match opinion with
  | some o => o.toDays ≤ approval.toDays
  | none => false

/-! ## Art. 41 — expenditure authorisation -/

inductive Authority | secGeral | conselho | presidente | mesa
  deriving DecidableEq, Repr

/-- Source: DLR 36/2021/A [corpo] art. 41 (vigor 1900-01-01). Ceilings: 25 000 € / 50 000 € / 100 000 € / unlimited. -/
def ceiling : Authority → Option Cents
  | .secGeral => some 2500000
  | .conselho => some 5000000
  | .presidente => some 10000000
  | .mesa => none

/-- Source: DLR 36/2021/A [corpo] art. 41 (vigor 1900-01-01). Competence to authorise an expense of `amount`. -/
def competent (a : Authority) (amount : Cents) : Bool :=
  match ceiling a with
  | some c => amount ≤ c
  | none => true

/-- Source: DLR 36/2021/A [corpo] art. 41 (vigor 1900-01-01). Lowest body competent for the amount. -/
def lowestCompetent (amount : Cents) : Authority :=
  if amount ≤ 2500000 then .secGeral else if amount ≤ 5000000 then .conselho
  else if amount ≤ 10000000 then .presidente else .mesa

/-- Every expense has a competent body (the Mesa), and the lowest one is indeed competent. -/
theorem always_competent (amount : Cents) :
    competent .mesa amount = true ∧ competent (lowestCompetent amount) amount = true := by
  unfold lowestCompetent competent ceiling
  refine ⟨rfl, ?_⟩
  by_cases h1 : amount ≤ 2500000 <;> by_cases h2 : amount ≤ 5000000 <;>
    by_cases h3 : amount ≤ 10000000 <;> simp [h1, h2, h3] <;> omega

/-! ## Art. 47 — exceptional integration -/

def addYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- Source: DLR 36/2021/A [corpo] art. 51 (vigor 1900-01-01). Entry into force: day after publication (2021-11-30). -/
def entryIntoForce : Date := ⟨2021, 12, 1⟩

/-- Source: DLR 36/2021/A [corpo] art. 47 (vigor 2025-05-08). Integration of fixed-term / service / assignment /
mobility staff in permanent full-time functions on the entry into force, with more than two years of such service
then, or completing two years by the end of the XIII Legislature; upon request and a summary selection. -/
def integrationEligible (qualifyingRegime permanentNeeds fullTime inFunctionsAtEntry : Bool)
    (start xiiiEnd : Date) (requested passedSelection hasQualifications : Bool) : Bool :=
  qualifyingRegime && permanentNeeds && fullTime && inFunctionsAtEntry &&
    (decide (addYears start 2 < entryIntoForce) || decide (addYears start 2 ≤ xiiiEnd)) &&
    requested && passedSelection && hasQualifications

/-- The "more than two years at entry into force" branch adds nothing once the XIII Legislature ends after it. -/
theorem integration_first_branch_subsumed (start xiiiEnd : Date) (h : entryIntoForce ≤ xiiiEnd)
    (h1 : addYears start 2 < entryIntoForce) : addYears start 2 ≤ xiiiEnd := by
  show (addYears start 2).key ≤ xiiiEnd.key
  have : (addYears start 2).key < entryIntoForce.key := h1
  have : entryIntoForce.key ≤ xiiiEnd.key := h
  omega

/-! ## Art. 48 — integration of dismissed group staff -/

/-- A service period up to the end of the IX Legislature; part-time counts like full-time (n.º 2). -/
structure Period where
  start : Date
  stop : Date
  partTime : Bool

def serviceDays (ps : List Period) : Nat := (ps.map fun p => p.stop.toDays - p.start.toDays).sum

/-- Source: DLR 36/2021/A [corpo] art. 48 n.º 1, n.º 2 (vigor 1900-01-01). Secretaries / assistant secretaries
dismissed for fewer deputies: ≥ 4 years of service summed (full or part time), continuous, qualifications, no
permanent job. -/
def supernumeraryEligible (isSecretaryRole dismissedForFewerDeputies continuous qualified noPermanentJob : Bool)
    (ps : List Period) : Bool :=
  isSecretaryRole && dismissedForFewerDeputies && continuous && serviceDays ps ≥ 4 * 365 + 1 &&
    qualified && noPermanentJob

/-- Source: DLR 36/2021/A [corpo] art. 48 n.º 3, n.º 4 (vigor 1900-01-01). Request to the President within 30 days
of the requirements being met, with the party/group declaration confirming the dismissal. -/
def supernumeraryRequestValid (requirementsMet request : Date) (declaration : Bool) : Bool :=
  requirementsMet.toDays ≤ request.toDays && request.toDays ≤ requirementsMet.toDays + 30 && declaration

/-- Part-time periods count in full (n.º 2): flipping the flag never changes eligibility. -/
theorem partTime_irrelevant (ps : List Period) :
    serviceDays (ps.map fun p => { p with partTime := !p.partTime }) = serviceDays ps := by
  simp [serviceDays, Function.comp_def]

/-! ## Art. 49 — organic structure -/

/-- Source: DLR 36/2021/A [corpo] art. 49 (vigor 1900-01-01). Organic structure approved within 90 days
(read: from the entry into force). -/
def structureDeadline : Date := entryIntoForce.addDays 90

example : structureDeadline = ⟨2022, 3, 1⟩ := by decide +kernel

end Law.Acts.DLR_36_2021_A.P007
