import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 309/2021 — Comité de Cogestão da apanha de percebe na Reserva Natural das Berlengas (batch 007)

Text: `data/dre.sqlite3`, Portaria n.º 309/2021, DR n.º 243/2021, Série I de 2021-12-17; entry into
force "no dia seguinte ao da sua publicação" ([decreto] art. 4), i.e. 2021-12-18.

## Articles formalized
* [decreto] art. 3 — 180-day deadline for the management-plan proposal and its minimum content
  (≥ 1 measure of DL 73/2020 art. 17 n.º 1, kept as a count input) (`planValid`).
* [anexo] art. 2 — competences; the decidable one is d): annual execution report by 30 March
  (`reportOnTime`); the others are tasks without a condition (kept as a list, `Competence`).
* [anexo] art. 3 — permanent members (all licensed mariscadores + 13 representatives), 10-day
  designation deadline, loss of permanent membership by the facilitator, members added by the GA.
* [anexo] art. 4 — 5 working-day information right; no remuneration nor expenses (n.º 2).
* [anexo] art. 10 — one vote per member, suspension ≤ 1 year, proxy (max. one represented, signed
  declaration), 5-year archive, no proxy at elections of the executive commission.
* [anexo] art. 13 — one ordinary session a year in September or October; extraordinary trigger.
* [anexo] art. 14 — notice ≥ 15 days (ordinary) / ≥ 48 hours (extraordinary), e-mail, contents.
* [anexo] art. 15 — quorum (majority of voting members), consensus, else ¾ of present with the
  licence-holder condition.
* [anexo] art. 16 — the four coletivos and the art. 3 lines in each; fishing seats; mandates and the
  rotation by ANI/APE number.
* [anexo] art. 18 — executive meetings every two months in the season; extraordinary by ≥ 2 coletivos.
* [anexo] art. 19 — executive quorum (one per coletivo), consensus, else ¾ of coletivo votes, 2 each.

## Modelling choices
* "180 dias" / "10 dias" are calendar days, start day excluded (`Date.addDays`); "cinco dias úteis"
  uses `Law.Prazos.addC (Cal.biz C)` for any calendar `C`.
* "Publicação dos presentes estatutos" (anexo art. 3 n.º 2) is read as the publication of the
  portaria (the statutes are its anexo), 2021-12-17.
* "Maioria de três quartos" is read as ≥ ¾ (cross-multiplied, exact).
* Art. 15 n.º 2 "desde que a votação dos titulares de licenças represente metade do total da
  votação": main reading — licence holders cast at least half of the votes cast (`atLeastHalf`);
  alternative — exactly half (`exactlyHalf`). `half_readings_differ` gives the exact cases.
* Judgment calls are `Bool` inputs ("incumpram as regras de cogestão", consensus impossibility, …).
* The apanha season is defined by Portaria 378/2000 (not read here): its length is a parameter.

## Findings
* `suspension_literal_gap`: depends on the reading. Anexo art. 10 n.º 3 suspends «O direito de voto
  dos representantes dos titulares de licenças de pesca que incumpram as regras de cogestão». In
  this Comité the licence holders are themselves members of the assembly (art. 3 n.º 1 a), «Todos os
  mariscadores devidamente licenciados») and have a vote (art. 10 n.º 2); a holder has a
  representative there only under n.º 4. The readings differ exactly on breaching holders voting in
  person.
  - If «que incumpram» refers to the «representantes», a holder who breaches the co-management rules
    and votes in person is left out of the suspension (`.literal`).
  - If it refers to the «titulares», and whoever votes for themself counts, the breaching holder
    loses the vote (`.purposive`). No defect.

## Notes (not findings)
* `half_readings_differ`, `exactly_half_blocks`: under the "exactly half" reading of art. 15 n.º 2
  the ¾ vote is impossible whenever the licence holders present are not exactly as many as the other
  voters present; under the "at least half" reading the holders present, if they are at least as
  many as the others, always satisfy it. Ambiguity of wording, not claimed as a finding.
* `exec_one_coletivo_cannot_block`, `exec_two_coletivos_block`: with the four coletivos (8 votes)
  ¾ means 6 votes; one coletivo voting no cannot block, two can. Since the quorum (art. 19 n.º 1)
  requires every coletivo, "coletivos presentes" (n.º 2) are always all of them.
* `coletivo_partition`: art. 16 n.º 1 b)–d) with a) assigns every line a)–n) of art. 3 n.º 1 to
  exactly one coletivo (drafting check, holds).
* Art. 18 n.º 2 applies art. 14 (convocation by the facilitator) to the executive commission, while
  n.º 1 b) has extraordinary meetings "convocada por" two coletivos: read as a request that the
  facilitator then convenes under art. 14.
* `vigor 1900-01-01` is the DB date; the operative date is 2021-12-18.

## Left out
Competences a)–c), e)–g) of anexo art. 2 and rights a), c)–f) of art. 4 n.º 1 (no condition beyond
membership); the content of the measures of DL 73/2020 art. 17 n.º 1, the reservation of DL 73/2020
art. 14 and the apanha season of Portaria 378/2000 (not read here); the certification of the proxy's
quality (left to the first GA, art. 10 n.º 5).
-/

namespace Law.Acts.Portaria_309_2021.P007

open Law

/-- Publication of Portaria 309/2021 (DB header: DR n.º 243/2021, Série I de 2021-12-17). -/
def publication : Date := ⟨2021, 12, 17⟩

/-- Entry into force: the day after publication ([decreto] art. 4). -/
def entryIntoForce : Date := publication.addDays 1

/-! ## [decreto] art. 3 — management plan -/

/-- Source: Portaria 309/2021 [decreto] art. 3 (vigor 1900-01-01). Last day for the Comité de
Cogestão to submit the goose-barnacle management-plan proposal: 180 days after entry into force. -/
def planDeadline : Date := entryIntoForce.addDays 180

/-- Source: Portaria 309/2021 [decreto] art. 3 (vigor 1900-01-01). The proposal is submitted by the
Comité to the sea minister within the deadline and contains one or more measures of DL 73/2020
art. 17 n.º 1 (other adequate measures allowed in addition). -/
def planValid (byComite toSeaMinister : Bool) (art17Measures _otherMeasures : Nat) (d : Date) : Bool :=
  byComite && toSeaMinister && decide (1 ≤ art17Measures) && decide (d.toDays ≤ planDeadline.toDays)

theorem planDeadline_eq : planDeadline = ⟨2022, 6, 16⟩ := by decide +kernel

/-- Other measures alone, however many, never satisfy art. 3. -/
theorem plan_needs_art17 (b t : Bool) (o : Nat) (d : Date) : planValid b t 0 o d = false := by
  simp [planValid]

/-! ## [anexo] art. 2 — competences -/

/-- Competences listed in anexo art. 2 a)–g). -/
inductive Competence
  | promoteStock | sustainability | approvePlanProposals | monitorAndReport
  | proposeRegulationChanges | reportBreaches | enforceCFP
  deriving DecidableEq, Repr

/-- Source: Portaria 309/2021 [anexo] art. 2 d) (vigor 1900-01-01). Deadline for the yearly
execution report of the management plans in year `y`: 30 March. -/
def reportDeadline (y : Nat) : Date := ⟨y, 3, 30⟩

/-- Source: Portaria 309/2021 [anexo] art. 2 d) (vigor 1900-01-01). A report for year `y`
delivered on `d` is timely, and takes effect only once approved by the sea minister. -/
def reportOnTime (y : Nat) (d : Date) : Bool := decide (d ≤ reportDeadline y)

/-- Source: Portaria 309/2021 [anexo] art. 2 c)-e) (vigor 1900-01-01). Competences whose output goes
to the sea minister for approval (plan proposals, reports, regulation changes). -/
def needsMinister : Competence → Bool
  | .approvePlanProposals | .monitorAndReport | .proposeRegulationChanges => true
  | _ => false

/-! ## [anexo] art. 3 — permanent members -/

/-- Lines a)–n) of anexo art. 3 n.º 1. -/
inductive Line | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving DecidableEq, Repr

def allLines : List Line := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m, .n]

/-- Sum of a list of naturals. -/
def sumN : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumN xs

/-- Source: Portaria 309/2021 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Members per line: every
licensed mariscador in a) (`nLicensed`), one representative otherwise. -/
def Line.seats (nLicensed : Nat) : Line → Nat
  | .a => nLicensed
  | _ => 1

/-- Source: Portaria 309/2021 [anexo] art. 3 n.ºs 1, 3 e 4 (vigor 1900-01-01). Number of permanent
members: statutory members, minus those designated facilitator (who lose the quality), plus members
added by the general assembly. -/
def permanentMembers (nLicensed facilitators added : Nat) : Nat :=
  sumN (allLines.map (Line.seats nLicensed)) - facilitators + added

theorem permanentMembers_eq (n f e : Nat) : permanentMembers n f e = n + 13 - f + e := by
  simp [permanentMembers, allLines, Line.seats, sumN]

/-- Source: Portaria 309/2021 [anexo] art. 3 n.ºs 1, 3 e 4 (vigor 1900-01-01). A person is a permanent
member: statutory (art. 3 n.º 1) or admitted by the GA (n.º 4), and not designated facilitator (n.º 3). -/
def isPermanent (statutory admittedByGA designatedFacilitator : Bool) : Bool :=
  (statutory || admittedByGA) && !designatedFacilitator

/-- Source: Portaria 309/2021 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Representatives are designated
within 10 days of publication of the statutes. -/
def designationDeadline : Date := publication.addDays 10

theorem designationDeadline_eq : designationDeadline = ⟨2021, 12, 27⟩ := by decide +kernel

/-! ## [anexo] art. 4 — rights -/

/-- Source: Portaria 309/2021 [anexo] art. 4 n.º 1 b) (vigor 1900-01-01). Day (as `Date.toDays`) by
which a permanent member must be informed of an activity of the Comité on day `s`: 5 working days. -/
def infoDeadline (C : Law.Prazos.Cal) (s : Nat) : Nat := Law.Prazos.addC C.biz s 5

/-- Source: Portaria 309/2021 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Remuneration and expense
reimbursement owed to a member for any functions and expenses: none. -/
def memberPay (_functions : Nat) (_expenses : Cents) : Cents := 0

/-- Five working days never end before five calendar days, for every holiday calendar. -/
theorem infoDeadline_ge (C : Law.Prazos.Cal) (s : Nat) : s + 5 ≤ infoDeadline C s :=
  Law.Prazos.addC_ge _ _ _

/-! ## [anexo] art. 10 — general assembly -/

/-- Source: Portaria 309/2021 [anexo] art. 10 n.ºs 1-2 (vigor 1900-01-01). Votes of a permanent
member: one if in full enjoyment of rights (and not suspended), else none. -/
def votes (fullRights suspended : Bool) : Nat := if fullRights && !suspended then 1 else 0

/-- Source: Portaria 309/2021 [anexo] art. 10 n.º 3 (vigor 1900-01-01). A suspension, decided by the
executive commission, from `start` to `stop`, is within the one-year maximum. -/
def suspensionLawful (breach decidedByExecutive : Bool) (start stop : Date) : Bool :=
  breach && decidedByExecutive && decide (stop ≤ ⟨start.y + 1, start.m, start.d⟩)

/-- Readings of the target of art. 10 n.º 3. -/
inductive Reading | literal | purposive
  deriving DecidableEq, Repr

/-- How a licence holder's vote is cast in the assembly. -/
inductive Casting | inPerson | byProxy
  deriving DecidableEq, Repr

/-- Source: Portaria 309/2021 [anexo] art. 10 n.ºs 2-4 e 3 (vigor 1900-01-01). Whether a licence
holder who breached the co-management rules can have the vote suspended. Literal: only the vote of
"representantes dos titulares" (a proxy under n.º 4) is reached; purposive: the holder's own vote. -/
def suspendable (r : Reading) (holderBreached : Bool) (c : Casting) : Bool :=
  match r with
  | .literal => holderBreached && c == .byProxy
  | .purposive => holderBreached

/-- Finding that depends on the reading: if art. 10 n.º 3 reaches only representatives, a breaching
holder who votes in person is left out. If it reaches the holders, there is no defect. The two
readings differ exactly on that case. -/
theorem suspension_literal_gap (b : Bool) (c : Casting) :
    suspendable .literal b c ≠ suspendable .purposive b c ↔ (b = true ∧ c = .inPerson) := by
  cases b <;> cases c <;> decide

/-- Source: Portaria 309/2021 [anexo] art. 10 n.ºs 4, 5 e 7 (vigor 1900-01-01). A represented vote is
admitted: the proxy is another permanent member, represents no more than one member, holds a signed
written declaration addressed to the facilitator, and the meeting does not elect the executive
commission. -/
def proxyAdmitted (proxyIsMember : Bool) (representedByProxy : Nat) (signedDeclaration : Bool)
    (electionMeeting : Bool) : Bool :=
  proxyIsMember && decide (representedByProxy ≤ 1) && signedDeclaration && !electionMeeting

/-- Source: Portaria 309/2021 [anexo] art. 10 n.º 6 (vigor 1900-01-01). Years the original proxy
declarations are archived in the Comité. -/
def archiveYears : Nat := 5

/-- Source: Portaria 309/2021 [anexo] art. 10 n.ºs 2 e 4 (vigor 1900-01-01). Maximum votes a single
member can cast at a GA: own vote plus at most one represented (never at elections). -/
def maxVotesCast (electionMeeting : Bool) : Nat := if electionMeeting then 1 else 2

/-! ## [anexo] arts. 13-14 — sessions and notice -/

/-- Source: Portaria 309/2021 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Ordinary sessions in a year
(given their months) comply: exactly one, in September or October (in person or online). -/
def ordinarySessionsOk (months : List Nat) : Bool :=
  match months with
  | [mo] => mo == 9 || mo == 10
  | _ => false

/-- Source: Portaria 309/2021 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The facilitator convenes an
extraordinary session when the executive commission, or at least one third of the members in full
enjoyment of their rights, so request, indicating the subject. -/
def extraordinaryDue (byExecutive : Bool) (requesters membersInFullRights : Nat) (subjectGiven : Bool) :
    Bool :=
  subjectGiven && (byExecutive || decide (3 * requesters ≥ membersInFullRights))

/-- Source: Portaria 309/2021 [anexo] art. 14 n.ºs 2-3 (vigor 1900-01-01). Minimum notice in hours:
15 days for ordinary sessions, 48 hours for extraordinary ones. -/
def minNoticeHours (extraordinary : Bool) : Nat := if extraordinary then 48 else 15 * 24

/-- Source: Portaria 309/2021 [anexo] art. 14 n.ºs 1-3 (vigor 1900-01-01). A convocation is regular:
by the facilitator, by e-mail to the address each member indicated, with the minimum notice, stating
place, day, hour and agenda (n.º 3 applies n.ºs 1-2 to extraordinary sessions too). -/
def convocationOk (extraordinary byFacilitator emailToIndicatedAddress : Bool) (noticeHours : Nat)
    (placeDayHourAgenda : Bool) : Bool :=
  byFacilitator && emailToIndicatedAddress && decide (minNoticeHours extraordinary ≤ noticeHours)
    && placeDayHourAgenda

/-! ## [anexo] art. 15 — GA quorum and majority -/

/-- Source: Portaria 309/2021 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Quorum: a majority of the
members with voting rights present. -/
def gaQuorum (present voting : Nat) : Bool := decide (2 * present > voting)

/-- Source: Portaria 309/2021 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Three-quarters of the
members present vote yes. -/
def threeQuarters (yes present : Nat) : Bool := decide (4 * yes ≥ 3 * present)

/-- Source: Portaria 309/2021 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Licence-holder condition,
main reading: holders cast at least half of the votes cast. -/
def atLeastHalf (holderVotes totalVotes : Nat) : Bool := decide (2 * holderVotes ≥ totalVotes)

/-- Source: Portaria 309/2021 [anexo] art. 15 n.º 2 (vigor 1900-01-01). Licence-holder condition,
alternative reading: holders cast exactly half of the votes cast. -/
def exactlyHalf (holderVotes totalVotes : Nat) : Bool := decide (2 * holderVotes = totalVotes)

/-- Source: Portaria 309/2021 [anexo] art. 15 n.ºs 1-2 (vigor 1900-01-01). Outcome of a GA
deliberation: valid only with quorum; consensus approves; otherwise, once the facilitator finds
consensus impossible, ¾ of the present with the licence-holder condition (`half`) decides. -/
def gaApproved (half : Nat → Nat → Bool) (presentVoting votingMembers yes holderVotes : Nat)
    (consensus impossibilityFound : Bool) : Bool :=
  gaQuorum presentVoting votingMembers &&
    (consensus || (impossibilityFound && threeQuarters yes presentVoting &&
      half holderVotes presentVoting))

/-- The readings differ exactly when holders cast more than half of the votes. -/
theorem half_readings_differ (h t : Nat) :
    atLeastHalf h t ≠ exactlyHalf h t ↔ 2 * h > t := by
  simp [atLeastHalf, exactlyHalf]; omega

/-- Under "exactly half", with all 13 representatives present, a ¾ vote needs exactly 13 holders
present: any other number of holders blocks the vote. -/
theorem exactly_half_blocks (holders yes : Nat) (h : holders ≠ 13) :
    gaApproved exactlyHalf (holders + 13) (holders + 13) yes holders false true = false := by
  simp [gaApproved, exactlyHalf]; omega

/-! ## [anexo] art. 16 — executive commission -/

/-- Coletivos of the executive commission (art. 16 n.º 1). -/
inductive Coletivo | pesca | administracao | cientifico | ambiental
  deriving DecidableEq, Repr

def allColetivos : List Coletivo := [.pesca, .administracao, .cientifico, .ambiental]

/-- Source: Portaria 309/2021 [anexo] art. 16 n.º 1 a)-d) (vigor 1900-01-01). Lines of art. 3 n.º 1
in each coletivo, as listed: a); b) and d) to i); j) to l); c), m) and n). -/
def coletivoLines : Coletivo → List Line
  | .pesca => [.a]
  | .administracao => [.b, .d, .e, .f, .g, .h, .i]
  | .cientifico => [.j, .k, .l]
  | .ambiental => [.c, .m, .n]

/-- Every line of art. 3 n.º 1 is in exactly one coletivo. -/
theorem coletivo_partition :
    allLines.all (fun x => (allColetivos.filter (fun c => (coletivoLines c).contains x)).length == 1)
      = true := by decide

/-- Source: Portaria 309/2021 [anexo] art. 16 n.º 1 a) (vigor 1900-01-01). Fishing-coletivo seats at
a meeting: three effective (each with an alternate) and two rotating. -/
def pescaSeats : Nat := 3 + 2

/-- Source: Portaria 309/2021 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Mandate of a fishing
representative: one year if fixed (elected by peers), one meeting if rotating (`none`). -/
def pescaMandateYears (rotating : Bool) : Option Nat := if rotating then none else some 1

/-- Source: Portaria 309/2021 [anexo] art. 16 n.º 1 a) e n.º 2 b) (vigor 1900-01-01). The two rotating
representatives at the `k`-th meeting: holders taken in order of their ANI/APE number (`sorted`),
two per meeting, cycling. -/
def rotatingPair (sorted : List Nat) (k : Nat) : List Nat :=
  if sorted.length = 0 then []
  else [sorted[(2 * k) % sorted.length]!, sorted[(2 * k + 1) % sorted.length]!]

/-- Source: Portaria 309/2021 [anexo] art. 16 n.º 3 (vigor 1900-01-01). New coletivos or new
members in coletivos: proposed by the executive commission and approved by the GA. -/
def newColetivoOk (proposedByExecutive approvedByGA : Bool) : Bool :=
  proposedByExecutive && approvedByGA

/-! ## [anexo] arts. 18-19 — executive meetings and deliberations -/

/-- Source: Portaria 309/2021 [anexo] art. 18 n.º 1 a) (vigor 1900-01-01). Ordinary schedule within an
apanha season of `seasonMonths` months: meetings (month offsets from the season start, in order)
every two months, starting within the first two months and covering the season. -/
def ordinaryScheduleOk (seasonMonths : Nat) : List Nat → Bool
  | [] => seasonMonths < 2
  | x :: xs =>
    let rec go (prev : Nat) : List Nat → Bool
      | [] => decide (seasonMonths ≤ prev + 2) && decide (prev < seasonMonths)
      | y :: ys => y == prev + 2 && go y ys
    decide (x < 2) && go x xs

/-- Source: Portaria 309/2021 [anexo] art. 18 n.º 1 b) (vigor 1900-01-01). An extraordinary executive
meeting is due when at least two coletivos call for it. -/
def execExtraordinaryDue (callingColetivos : Nat) : Bool := decide (2 ≤ callingColetivos)

/-- Source: Portaria 309/2021 [anexo] art. 18 n.º 2 (vigor 1900-01-01). Executive meetings are
convened under art. 14 (same notice rules). -/
def execConvocationOk := convocationOk

/-- Source: Portaria 309/2021 [anexo] art. 19 n.º 1 (vigor 1900-01-01). Quorum: at least one voting
member of each coletivo present (`present c` = voting members of `c` present). -/
def execQuorum (cols : List Coletivo) (present : Coletivo → Nat) : Bool :=
  cols.all (fun c => decide (1 ≤ present c))

/-- Source: Portaria 309/2021 [anexo] art. 19 n.ºs 2-3 (vigor 1900-01-01). Each coletivo has two
votes; ¾ of the votes of the coletivos present. -/
def execVoteApproved (presentColetivos yesVotes : Nat) : Bool :=
  decide (4 * yesVotes ≥ 3 * (2 * presentColetivos))

/-- Source: Portaria 309/2021 [anexo] art. 19 n.ºs 1-3 (vigor 1900-01-01). Outcome: quorum, then
consensus, else (impossibility found by the facilitator) ¾ of coletivo votes. -/
def execApproved (cols : List Coletivo) (present : Coletivo → Nat) (yesVotes : Nat)
    (consensus impossibilityFound : Bool) : Bool :=
  execQuorum cols present &&
    (consensus || (impossibilityFound && execVoteApproved cols.length yesVotes))

/-- With the four coletivos, one coletivo voting no (6 of 8 votes yes) cannot block. -/
theorem exec_one_coletivo_cannot_block : execVoteApproved 4 6 = true := by decide

/-- With the four coletivos, two coletivos voting no (4 of 8 yes) block; 5 votes also fail. -/
theorem exec_two_coletivos_block (y : Nat) (h : y ≤ 5) : execVoteApproved 4 y = false := by
  simp [execVoteApproved]; omega

/-- Quorum forces every coletivo to be present, so "coletivos presentes" are all of them. -/
theorem exec_quorum_all (present : Coletivo → Nat) (h : execQuorum allColetivos present = true)
    (c : Coletivo) : 1 ≤ present c := by
  cases c <;> simp_all [execQuorum, allColetivos]

end Law.Acts.Portaria_309_2021.P007
