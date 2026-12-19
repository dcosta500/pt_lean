import Law.Common

/-!
# Lei 77/1988 (Lei Orgânica da Assembleia da República), batch 007

## Articles formalized
art. 14 (Conselho de Administração: chaired by the representative of the largest group; at least one ordinary meeting a
month; extraordinary convocation by the chair, on his own initiative or at the request of one third of the members,
with 24 hours' notice and the agenda; mandatory members of the executive committee), 15 (weighted vote, each deputy
carrying the size of his group, chair's casting vote; quorum of three members plus representation of the absolute
majority of deputies in office; second meeting under urgency with representation only), 54-A (internship contracts up
to six months, not renewable, recent graduates, authorized by the PAR), 55 (recruitment of directors and heads of
division; three-year comissão de serviço; 12-month bar after the second comissão for staff not from the AR quadro),
59 (requisition and secondment: periods up to one year, extendable to the end of the legislature, which ends them;
12-month bar; conditions for technicians of companies), 60 (fixed-term contracts up to one year; exceptional; no new
contract of the same nature and object with the same worker within one year of the end of the last one), 62 (minimum
cabinet staff by group size; annual ceiling on staff costs in units of 14 SMN; single-party and independent deputies;
composition changes without higher cost; transition supplement), 63-A (requisitions may be ended at any time on a
reasoned proposal; meeting of committee chairs at least every two months), 64 (budget draft by 15 October; approval
within 30 days after the State Budget), 73 (report and account to the Conselho de Administração by 15 March of the
following year), 80 (integration of group-cabinet staff as supranumerários: requisites, 30-day request, acquiescence,
category), 81 n.º 2 (90 days after publication to ask for pension revision, effects from 1986-12-31).

Triaged: none.

## Modelling choices and readings
* Art. 14 n.º 2: the 24-hour notice and the agenda are read as attached to the extraordinary convocation ("neste
  caso"). "Um terço dos seus membros" is read as at least one third (`3 * requesters ≥ members`).
* Art. 15 n.º 1 "por maioria": weighted votes for exceed weighted votes against (abstentions not counted); on a tie the
  chair's vote decides. Weights are the sizes of the groups (inputs).
* Art. 15 n.º 2 / n.º 3 "representação da maioria absoluta dos deputados em funções": the sum of the sizes of the
  groups whose members are present is more than half of the deputies in office.
* Art. 59 n.º 3: each period (initial or extension) is at most one year; whatever the period, the requisition lapses at
  the end of the legislature (`effectiveEnd`). Art. 59 n.º 4 bar is 12 months from the effective end.
* Art. 62 n.º 1 e) "por cada conjunto de 25 Deputados ou resto superior a 10": adopted reading counts the deputies
  above 30 (the base 3/3/3 already covers 30); the reading on the total number differs, e.g. at 31 deputies
  (`n62_1e_leituras_diferem`).
* Art. 62 n.º 4 c): "6 x 14 SMN por Deputado, para 15 Deputados" is read as the rate for the first 15 deputies, then
  3, 2,25 and 1,8 for the bands 16–40, 41–80, above 80. Factors are kept in hundredths of 14 SMN (`capUnits`), money
  exact in hundredths of a cent (`capHundredthCents`); SMN is a parameter.
* Day-counted periods (arts. 64 n.º 2, 80 n.º 2, 81 n.º 2) are continuous calendar days; month/year periods use
  `addMonths`, clamping the day to the end of the month. Neither rule is stated in these articles.
* Art. 81 n.º 2: the publication date 1988-07-01 is the date of the Diário da República shown in the DB header.

## Notes (not findings)
* Art. 62 n.º 4 has deliberate cliffs where the base changes: from 2 to 3 deputies the ceiling rises by 27 × 14 SMN
  and from 15 to 16 by 18 × 14 SMN, against 6 per deputy inside the band (`n62_cliff_2_3`, `n62_cliff_15_16`). The
  ceiling is still monotone in the number of deputies (`capUnits_mono`).
* Art. 62 n.º 1 and n.º 4 use different bands (2 / 3–8 / 9–20 / 21–30 / >30 vs 2 / 3–15 / 16–40 / 41–80 / >80).
* Art. 80 n.º 1 c) lists the qualifications as a requisite of the right, but n.º 5 still allows entry in the career
  for which the person is qualified; modelled as a fallback category (`integrationCategory`).
* Art. 15 n.º 3: at the second meeting a single member can deliberate if his group alone is an absolute majority of
  the deputies in office (`n15_3_single_member`). This is what the text says.
* Art. 14 n.º 1 and n.º 4 do not say what happens on a tie for "maior grupo" or with fewer than four groups.
* The vigor date 1900-01-01 shown for arts. 14, 15, 64, 81 is a DB artefact.

## Findings
None.

## Left out
Art. 54-A n.os 2, 4 (regulation and conditions fixed by others), art. 55 n.º 4 (referral to the general law),
art. 59 n.º 2 b) (amount of compensations fixed by despacho), art. 60 n.os 1 a) b), 2, 4, art. 62 n.os 2, 3, 6 to 8
(communications, appointment, referral to art. 10 n.º 3, social charges), art. 63-A n.os 1 to 4, 7, 8, art. 73
n.os 2, 3, art. 81 n.º 1 (referral to art. 52 n.º 3 and Lei 32/77).
-/

namespace Law.Acts.Lei_77_1988.P007

open Law

/-- Add `k` months to a date, clamping the day to the last day of the resulting month. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 14 — functioning of the Conselho de Administração -/

/-- Source: Lei 77/1988 [decreto] art. 14 n.º 1 (vigor 1900-01-01). The chair is the representative of the largest
group (or his substitute): group `i` is at least as large as every group. -/
def validChairGroup (sizes : List Nat) (i : Nat) : Prop :=
  i < sizes.length ∧ ∀ s ∈ sizes, s ≤ sizes.getD i 0

/-- Source: Lei 77/1988 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Ordinary meetings: at least one per month. -/
def ordinaryDutyMet (meetingsInMonth : Nat) : Bool := meetingsInMonth ≥ 1

/-- Source: Lei 77/1988 [decreto] art. 14 n.º 2 (vigor 1900-01-01). Extraordinary convocation: by the chair, on his
own initiative or at the request of at least one third of the members, with at least 24 hours' notice and the agenda. -/
def extraordinaryConvocationValid (chairInitiative : Bool) (requesters members noticeHours : Nat)
    (agendaGiven : Bool) : Bool :=
  (chairInitiative || decide (3 * requesters ≥ members)) && decide (noticeHours ≥ 24) && agendaGiven

/-- Source: Lei 77/1988 [decreto] art. 14 n.º 4 (vigor 1900-01-01). The executive committee (optional, n.º 3) must
include the representatives of the four largest groups (ranks 0–3) and the secretary-general. -/
def executiveCommitteeValid (includesRank : Nat → Bool) (includesSG : Bool) : Bool :=
  includesRank 0 && includesRank 1 && includesRank 2 && includesRank 3 && includesSG

/-! ## Art. 15 — voting -/

/-- Source: Lei 77/1988 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Weighted majority (each deputy votes with the size
of his group); on a tie the chair's casting vote decides. `yes`/`no` are weighted totals. -/
def approved (yes no : Nat) (chairVotesYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && chairVotesYes)

/-- Weighted total of a list of group sizes. -/
def weight (groups : List Nat) : Nat := groups.foldr (· + ·) 0

/-- Source: Lei 77/1988 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Quorum: three members present and representation
of the absolute majority of deputies in office. -/
def quorumFirst (membersPresent represented inOffice : Nat) : Bool :=
  decide (membersPresent ≥ 3) && decide (2 * represented > inOffice)

/-- Source: Lei 77/1988 [decreto] art. 15 n.º 3 (vigor 1900-01-01). New meeting after failed quorum: may deliberate
under urgency with representation of the absolute majority of deputies in office only. -/
def quorumSecond (urgency : Bool) (represented inOffice : Nat) : Bool :=
  urgency && decide (2 * represented > inOffice)

/-- Source: Lei 77/1988 [decreto] art. 15 n.os 2-3 (vigor 1900-01-01). Valid deliberation at the first or at the
convened new meeting. -/
def validDeliberation (secondMeeting urgency : Bool) (membersPresent represented inOffice : Nat) : Bool :=
  if secondMeeting then quorumSecond urgency represented inOffice
  else quorumFirst membersPresent represented inOffice

/-- The casting vote matters only on a tie. -/
theorem n15_casting_only_on_tie (yes no : Nat) (h : yes ≠ no) :
    approved yes no true = approved yes no false := by
  simp [approved, h]

/-- Under urgency the second-meeting test is implied by the first-meeting one. -/
theorem n15_second_weaker (m r n : Nat) (h : quorumFirst m r n = true) : quorumSecond true r n = true := by
  simp [quorumFirst, quorumSecond] at *; omega

/-- At the second meeting one member suffices if his group alone is an absolute majority (here 116 of 230). -/
theorem n15_3_single_member :
    validDeliberation true true 1 116 230 = true ∧ validDeliberation false true 1 116 230 = false := by decide

/-! ## Art. 54-A — internships -/

/-- Source: Lei 77/1988 [decreto] art. 54-A n.os 1, 3 (vigor 1993-09-01). Internship contract: authorized by the PAR,
with a recent graduate, at most six months, not renewable; it creates no legal bond with the AR. -/
def internshipValid (authorizedByPAR recentGraduate isRenewal : Bool) (months : Nat) : Bool :=
  authorizedByPAR && recentGraduate && !isRenewal && decide (months ≤ 6)

/-! ## Art. 55 — appointment of directors and heads of division -/

/-- Source: Lei 77/1988 [decreto] art. 55 n.os 1-2 (vigor 1993-09-01). Eligibility (with CA favourable opinion and
the legal requirements): a graduate; or, exceptionally, a non-graduate of the AR quadro with recognized competence. -/
def directorEligible (caFavourable legalRequirements graduate inARQuadro recognizedCompetence exceptional : Bool) :
    Bool :=
  caFavourable && legalRequirements && (graduate || (inARQuadro && recognizedCompetence && exceptional))

/-- Source: Lei 77/1988 [decreto] art. 55 n.º 3 (vigor 1993-09-01). Comissão de serviço for three years. -/
def commissionEnd (start : Date) : Date := addMonths start 36

/-- Source: Lei 77/1988 [decreto] art. 55 n.º 5 (vigor 1993-09-01). Staff not from the AR quadro cannot be appointed to
any director post in the 12 months after the end of their second comissão (if there was one). -/
def canBeReappointed (fromARQuadro : Bool) (secondCommissionEnd : Option Date) (appointment : Date) : Bool :=
  match secondCommissionEnd with
  | none => true
  | some e => fromARQuadro || decide (addMonths e 12 ≤ appointment)

/-! ## Art. 59 — requisition and secondment -/

/-- Source: Lei 77/1988 [decreto] art. 59 n.º 3 (vigor 1993-09-01). Each period (initial or extension) lasts at most
one year. -/
def periodValid (start periodEnd : Date) : Bool := decide (periodEnd ≤ addMonths start 12)

/-- Source: Lei 77/1988 [decreto] art. 59 n.º 3 (vigor 1993-09-01). The end of the legislature makes the requisition
lapse: effective end is the earlier of the period end and the end of the legislature. -/
def effectiveEnd (periodEnd legislatureEnd : Date) : Date :=
  if periodEnd ≤ legislatureEnd then periodEnd else legislatureEnd

/-- Source: Lei 77/1988 [decreto] art. 59 n.º 4 (vigor 1993-09-01). No new requisition or secondment in the 12 months
after the effective end. -/
def newRequisitionAllowed (prevEffectiveEnd newStart : Date) : Bool :=
  decide (addMonths prevEffectiveEnd 12 ≤ newStart)

/-- Source: Lei 77/1988 [decreto] art. 59 n.os 1, 2 c), 5 (vigor 1993-09-01). Conditions of a requisition: CA
favourable opinion, required qualifications, and, for technicians of companies or other bodies, consent of the
person and of the service. -/
def requisitionAllowed (caFavourable qualified fromCompany workerConsents serviceConsents : Bool) : Bool :=
  caFavourable && qualified && (!fromCompany || (workerConsents && serviceConsents))

theorem n59_never_beyond_legislature (e L : Date) : effectiveEnd e L ≤ L := by
  unfold effectiveEnd
  split
  · assumption
  · exact Nat.le_refl _

/-! ## Art. 60 — fixed-term and service contracts -/

/-- Source: Lei 77/1988 [decreto] art. 60 n.os 1 c), 3 (vigor 1993-09-01). Fixed-term contract: CA favourable
opinion, at most one year, exceptional (task not covered by permanent staff), and no earlier contract of the same
nature and object with the same worker ended less than one year before. -/
def fixedTermValid (caFavourable taskNotCoveredByPermanent : Bool) (months : Nat)
    (lastSameContractEnd : Option Date) (start : Date) : Bool :=
  caFavourable && taskNotCoveredByPermanent && decide (months ≤ 12) &&
    (match lastSameContractEnd with
     | none => true
     | some e => decide (addMonths e 12 ≤ start))

/-! ## Art. 62 — parliamentary group cabinets -/

/-- Minimum cabinet staff: chief of cabinet, adjuntos, secretaries, auxiliary secretaries. -/
structure Staff where
  chief : Nat
  adjuntos : Nat
  secretarios : Nat
  auxiliares : Nat
  deriving DecidableEq, Repr

/-- Extra adjunto/secretary/auxiliary in tier e): per 25 deputies above 30, or remainder above 10 (adopted). -/
def extraAbove30 (n : Nat) : Nat :=
  let x := n - 30
  x / 25 + (if x % 25 > 10 then 1 else 0)

/-- Alternative reading of tier e): counting on the total number of deputies. -/
def extraAbove30Total (n : Nat) : Nat := n / 25 + (if n % 25 > 10 then 1 else 0)

/-- Source: Lei 77/1988 [decreto] art. 62 n.º 1 (vigor 1993-09-01). Minimum staff of a group of `n` deputies (groups
have at least 2); further staff within the ceiling of n.º 4. -/
def minStaff (n : Nat) : Option Staff :=
  if n < 2 then none
  else if n = 2 then some ⟨0, 1, 1, 1⟩
  else if n ≤ 8 then some ⟨1, 1, 1, 2⟩
  else if n ≤ 20 then some ⟨1, 2, 2, 3⟩
  else if n ≤ 30 then some ⟨1, 3, 3, 3⟩
  else some ⟨1, 3 + extraAbove30 n, 3 + extraAbove30 n, 3 + extraAbove30 n⟩

theorem n62_1e_leituras_diferem : extraAbove30 31 = 0 ∧ extraAbove30Total 31 = 1 := by decide

/-- Source: Lei 77/1988 [decreto] art. 62 n.º 4 (vigor 1993-09-01). Annual ceiling on staff costs of a group of `n`
deputies, in hundredths of 14 SMN. -/
def capUnits (n : Nat) : Nat :=
  if n < 2 then 0
  else if n = 2 then 2400 + 600 * 2
  else if n ≤ 15 then 4500 + 600 * n
  else if n ≤ 40 then 6000 + 600 * 15 + 300 * (n - 15)
  else if n ≤ 80 then 6000 + 600 * 15 + 300 * 25 + 225 * (n - 40)
  else 6000 + 600 * 15 + 300 * 25 + 225 * 40 + 180 * (n - 80)

/-- Source: Lei 77/1988 [decreto] art. 62 n.º 9 (vigor 1993-09-01). Ceilings for a deputy who is the sole
representative of a party (14 × 14 SMN) and for an independent deputy (5 × 14 SMN), in hundredths of 14 SMN. -/
def capUnitsSingle (soleRepresentativeOfParty : Bool) : Nat :=
  if soleRepresentativeOfParty then 1400 else 500

/-- Source: Lei 77/1988 [decreto] art. 62 n.os 4, 9 (vigor 1993-09-01). Ceiling in hundredths of a cent, given the
monthly SMN in cents. -/
def capHundredthCents (smn : Cents) (units : Nat) : Int := smn * 14 * units

/-- Source: Lei 77/1988 [decreto] art. 62 n.º 5 (vigor 1993-09-01). The staff composition may change only without
increasing the global expense. -/
def compositionChangeAllowed (oldCost newCost : Cents) : Bool := decide (newCost ≤ oldCost)

/-- Source: Lei 77/1988 [decreto] art. 62 n.º 10 (vigor 1993-09-01). Supplement for staff in service at entry into
force: the difference between the former global pay and the pay fixed under n.º 2, if the latter is lower. -/
def transitionSupplement (formerPay newPay : Cents) : Cents :=
  if newPay < formerPay then formerPay - newPay else 0

theorem n62_supplement_keeps_pay (old new : Cents) : new + transitionSupplement old new ≥ old := by
  unfold transitionSupplement Cents at *; split <;> omega

theorem capUnits_step (n : Nat) (h : 2 ≤ n) : capUnits n ≤ capUnits (n + 1) := by
  unfold capUnits
  repeat' split
  all_goals omega

theorem capUnits_mono (a b : Nat) (ha : 2 ≤ a) (hab : a ≤ b) : capUnits a ≤ capUnits b := by
  induction b with
  | zero => omega
  | succ k ih =>
    rcases Nat.lt_or_ge a (k + 1) with h | h
    · exact Nat.le_trans (ih (by omega)) (capUnits_step k (by omega))
    · have : a = k + 1 := by omega
      subst this; exact Nat.le_refl _

theorem n62_cliff_2_3 : capUnits 3 - capUnits 2 = 2700 := by decide
theorem n62_cliff_15_16 : capUnits 16 - capUnits 15 = 1800 ∧ capUnits 15 - capUnits 14 = 600 := by decide

/-- Two single-party deputies together get less than one group of two (28 vs 36 × 14 SMN). -/
theorem n62_9_two_singles_lt_group : 2 * capUnitsSingle true < capUnits 2 := by decide

/-! ## Art. 63-A — support to parliamentary committees -/

/-- Source: Lei 77/1988 [decreto] art. 63-A n.º 5 (vigor 1993-09-01). A requisition under n.º 2 may be ended at any time
by the PAR on a reasoned proposal of the committee chair, with notice to the Conselho de Administração. -/
def requisitionTerminationValid (reasonedProposalByChair caInformed : Bool) : Bool :=
  reasonedProposalByChair && caInformed

/-- Source: Lei 77/1988 [decreto] art. 63-A n.º 6 (vigor 1993-09-01). The PAR convenes the committee chairs at least
every two months: the next meeting is no later than two months after the previous one. -/
def chairsMeetingOnTime (prev next : Date) : Bool := decide (next ≤ addMonths prev 2)

/-! ## Art. 64 and 73 — budget and account -/

/-- Source: Lei 77/1988 [decreto] art. 64 n.º 1 (vigor 1900-01-01). The budget draft is prepared by 15 October of
each year. -/
def draftDeadline (y : Nat) : Date := ⟨y, 10, 15⟩

/-- Source: Lei 77/1988 [decreto] art. 64 n.º 2 (vigor 1900-01-01). The Plenário approves the AR budget within the 30
days after the approval of the State Budget. -/
def budgetApprovalOnTime (stateBudgetApproval approval : Date) : Bool :=
  decide (stateBudgetApproval ≤ approval) && decide (approval ≤ stateBudgetApproval.addDays 30)

/-- Source: Lei 77/1988 [decreto] art. 73 n.º 1 (vigor 1993-09-01). Report and account of year `y` are submitted to
the Conselho de Administração by 15 March of year `y + 1`. -/
def accountDeadline (y : Nat) : Date := ⟨y + 1, 3, 15⟩

/-! ## Art. 80 — integration of group-cabinet staff -/

/-- Outcome of an integration request. -/
inductive Integration
  | none
  | startOfCareer           -- n.º 4
  | entryOfQualifiedCareer  -- n.º 5
  deriving DecidableEq, Repr

/-- Source: Lei 77/1988 [decreto] art. 80 n.os 1-5 (vigor 1993-09-01). Staff dismissed because the group lost deputies:
continuous service since the 1st session of the VI Legislature, no permanent job, request within 30 days of the
facts with the group's or party's acquiescence. With the qualifications of the category: start of that career; without
them: entry category of the career for which they are qualified. -/
def integrationCategory (dismissedForFewerDeputies continuousSinceVI noPermanentJob acquiescence qualified : Bool)
    (factsDate requestDate : Date) : Integration :=
  if dismissedForFewerDeputies && continuousSinceVI && noPermanentJob && acquiescence &&
      decide (requestDate ≤ factsDate.addDays 30) then
    if qualified then .startOfCareer else .entryOfQualifiedCareer
  else .none

/-! ## Art. 81 — pension revision -/

/-- Publication of Lei 77/1988 (DR n.º 150/1988, 1.º Suplemento, Série I, 1988-07-01). -/
def publication : Date := ⟨1988, 7, 1⟩

/-- Source: Lei 77/1988 [decreto] art. 81 n.º 2 (vigor 1900-01-01). Retired AR staff who paid contributions on the
supplementary pay may ask the CGA for revision within 90 days after publication; effects from 1986-12-31. -/
def revisionRequestOnTime (retiredARStaff paidOnSupplement : Bool) (request : Date) : Bool :=
  retiredARStaff && paidOnSupplement && decide (request ≤ publication.addDays 90)

/-- Source: Lei 77/1988 [decreto] art. 81 n.º 2 (vigor 1900-01-01). Retroactive effect date of the revision. -/
def revisionEffect : Date := ⟨1986, 12, 31⟩

theorem n81_deadline : publication.addDays 90 = ⟨1988, 9, 29⟩ := by decide +kernel

end Law.Acts.Lei_77_1988.P007
