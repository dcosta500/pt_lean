import Law.Common
import Law.Prazos.Counting
import Law.Prazos.Auxiliares

/-!
# Portaria 84/2024 — Comité de Cogestão da pesca do polvo no Algarve (batch 007)

Text: `data/dre.sqlite3`, Portaria n.º 84/2024/1, DR n.º 47/2024, Série I de 2024-03-06; entry into
force "no dia seguinte ao da sua publicação" ([decreto] art. 4), i.e. 2024-03-07.

## Articles formalized
* [decreto] art. 3 — 180-day deadline for submitting the management plan, and its minimum content
  (≥ 1 measure of DL 73/2020 art. 17 n.º 1, kept as a count input) (`planOnTime`, `planValid`).
* [anexo] art. 3 — permanent members, their group, the head count, the 15-day designation deadline.
* [anexo] art. 4 — 5 working-day information right; no remuneration nor expenses (n.º 2).
* [anexo] art. 10 — group vote shares (n.º 3), licence-weighted vote inside the fishing group
  (n.º 5), the annual list deadlines and fallback (n.º 5 c)–d)), suspension ≤ 1 year (n.º 6),
  representation (n.ºs 7–8), 5-year archive (n.º 9), ban on representation at elections (n.º 10).
* [anexo] art. 13 — two ordinary sessions (one per semester); extraordinary trigger (≥ ⅓ of members).
* [anexo] art. 14 — notice of ≥ 15 days (ordinary) / ≥ 48 hours (extraordinary), read receipt.
* [anexo] art. 15 — quorum (one per group), consensus, else 75 % weighted majority.
* [anexo] art. 16 — executive commission seats (6 + 2 + 2 + 1 + 1), mandates.
* [anexo] art. 18 — executive meetings (one month before each GA; ≥ 2 coletivos), notice via art. 14.
* [anexo] art. 19 — executive quorum, consensus, else ¾ of members present, one vote each.
* [anexo] art. 20 — causes of cessation of executive mandates.

## Modelling choices and readings
* Anexo art. 22 applies the Código do Procedimento Administrativo to what the statutes do not
  provide for. So the periods of 180 days (decreto art. 3, read as part of the same procedure) and
  15 days (anexo art. 3 n.º 2) run in working days (art. 87 c): 180 days are not more than six
  months), and the dates of art. 10 n.º 5 c) pass from a Saturday too (art. 87 f)). Other reading:
  calendar days, the end passed from a Sunday or holiday (Código Civil, art. 279 e)). The 5 "dias
  úteis" use `Law.Prazos.addC (Cal.biz C)` for any calendar `C`. The notices of anexo arts. 14
  and 18 are antecedências and do not pass.
* "Publicação dos presentes estatutos" (anexo art. 3 n.º 2) is read as the publication of the
  portaria (the statutes are its Anexo I), 2024-03-06.
* Weighted vote (art. 15 n.º 3 with art. 10 n.º 3): each group contributes its share times the
  fraction of its (present) voting weight voting yes; in the fishing group weight = licences
  represented (art. 10 n.º 5 b)), elsewhere one per member (art. 10 n.º 2). Approval iff the
  weighted yes ≥ 75 % of 100 %. The comparison is exact (cross-multiplied).
* Judgment calls are `Bool` inputs (`idoneidadeAffected`, "incumpram as regras de cogestão", …).

## Findings
* `election_ban_readings`: anexo art. 10 n.º 10 bans «a representação constante do n.º 4» in the
  meetings that elect the executive commission, but n.º 4 only says which representatives make up
  each group. Voting through another is in n.º 7 («podem fazer-se representar na assembleia geral
  por outro membro»), so the number cited is wrong in either reading. The ban does have an object:
  the representation of n.º 7, the `.intended` reading. The `.literal` one, in which the ban forbids
  nothing, is there for comparison only; the two differ exactly on represented votes at election
  meetings.

## Notes (not findings)
* `pesca_veto`, `pesca_alone_insufficient`, `bloc_minimal`: with 51 % the fishing group can block any
  vote and can never pass one alone; every winning coalition of whole groups contains it.
* Art. 16 n.º 1 b) puts the municipalities (art. 3 n.º 1 i)) in the administration group of the
  executive commission, whereas art. 3 n.º 1 i) places them in the "grupo dos municípios"; the
  executive has no municipal group. Read as a deliberate composition rule, not a finding.
* Art. 16 n.º 1 a): "seis representantes" = 4 area seats (1 + 2 + 1) + 2 rotating seats given only
  "com a possibilidade"; the six is reached only if both rotating seats are filled (`pescaSeats_six`).
* "Coletivo" (arts. 18 n.º 1 b), 19 n.º 1) is undefined; read as the groups of art. 16 n.º 1.
* Art. 10 n.º 2 (one vote per member) is displaced in the fishing group by n.º 5 b) (licence weight).
* `vigor 1900-01-01` is the DB date; the operative date is 2024-03-07.

## Left out
Rights in art. 4 n.º 1 a), c)–g) (no decidable condition beyond membership); the content of the
measures of DL 73/2020 art. 17 n.º 1 and the reservation of DL 73/2020 art. 14 (not read here).
-/

namespace Law.Acts.Portaria_84_2024.P007

open Law
open Law.Prazos (calendario cpaEnd)

/-- Publication of Portaria 84/2024 (DB header: DR n.º 47/2024, Série I de 2024-03-06). -/
def publication : Date := ⟨2024, 3, 6⟩

/-- Entry into force: the day after publication ([decreto] art. 4). -/
def entryIntoForce : Date := publication.addDays 1

/-! ## [decreto] art. 3 — management plan -/

/-- Source: Portaria 84/2024 [decreto] art. 3 (vigor 1900-01-01). Last day for the Comité de Cogestão
to submit the octopus management plan: 180 days after entry into force. -/
def planDeadline : Date := Date.ofDays (cpaEnd calendario false entryIntoForce.toDays 180)

/-- Source: Portaria 84/2024 [decreto] art. 3 (vigor 1900-01-01). Submission on `d` is timely. -/
def planOnTime (d : Date) : Bool := d.toDays ≤ planDeadline.toDays

/-- Source: Portaria 84/2024 [decreto] art. 3 (vigor 1900-01-01). The proposal is submitted by the
Comité to the fisheries minister and contains at least one measure of DL 73/2020 art. 17 n.º 1
(other adequate measures are allowed in addition). -/
def planValid (byComite toFisheriesMinister : Bool) (art17Measures : Nat) (d : Date) : Bool :=
  byComite && toFisheriesMinister && decide (1 ≤ art17Measures) && planOnTime d

/-- 180 calendar days would end on 3 September. -/
theorem planDeadline_eq : planDeadline = ⟨2024, 11, 25⟩ := by decide +kernel

/-- Other measures alone never satisfy art. 3. -/
theorem plan_needs_art17 (b t : Bool) (d : Date) : planValid b t 0 d = false := by
  simp [planValid]

/-! ## [anexo] art. 3 — permanent members -/

/-- Voting groups of the assembly (anexo art. 3 n.º 1, art. 10 n.º 3). -/
inductive Group | pesca | administracao | ciencia | municipios | ambiente | fiscalizacao
  deriving DecidableEq, Repr

/-- Lines a)–m) of anexo art. 3 n.º 1. -/
inductive Line | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- Source: Portaria 84/2024 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Group each line integrates. -/
def Line.group : Line → Group
  | .a | .d | .f | .h => .administracao
  | .b => .pesca
  | .c | .e | .g => .fiscalizacao
  | .i => .municipios
  | .j | .k => .ambiente
  | .l | .m => .ciencia

/-- Source: Portaria 84/2024 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Representatives per line:
one per association/PO in line b) (`nAssoc`), six harbour masters (c), thirteen municipalities (i),
one otherwise. -/
def Line.seats (nAssoc : Nat) : Line → Nat
  | .b => nAssoc
  | .c => 6
  | .i => 13
  | _ => 1

def allLines : List Line := [.a, .b, .c, .d, .e, .f, .g, .h, .i, .j, .k, .l, .m]

/-- Sum of a list of naturals. -/
def sumN : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumN xs

/-- Source: Portaria 84/2024 [anexo] art. 3 n.º 1 (vigor 1900-01-01). Statutory members of a group. -/
def groupSize (nAssoc : Nat) (g : Group) : Nat :=
  sumN ((allLines.filter (fun x => x.group == g)).map (Line.seats nAssoc))

/-- Source: Portaria 84/2024 [anexo] art. 3 n.ºs 1 e 3 (vigor 1900-01-01). Permanent members:
the statutory ones plus `extra` members admitted by the general assembly. -/
def permanentMembers (nAssoc extra : Nat) : Nat :=
  sumN (allLines.map (Line.seats nAssoc)) + extra

theorem permanentMembers_eq (n e : Nat) : permanentMembers n e = 29 + n + e := by
  simp [permanentMembers, allLines, Line.seats, sumN]; omega

theorem groupSizes (n : Nat) :
    groupSize n .administracao = 4 ∧ groupSize n .fiscalizacao = 8 ∧ groupSize n .municipios = 13 ∧
    groupSize n .ambiente = 2 ∧ groupSize n .ciencia = 2 ∧ groupSize n .pesca = n := by
  refine ⟨rfl, rfl, rfl, rfl, rfl, ?_⟩
  simp [groupSize, allLines, Line.group, Line.seats, sumN]

/-- Source: Portaria 84/2024 [anexo] art. 3 n.º 2 (vigor 1900-01-01). Representatives are designated
within 15 days of publication of the statutes. -/
def designationDeadline : Date := Date.ofDays (cpaEnd calendario false publication.toDays 15)

/-- 15 calendar days would end on 21 March. -/
theorem designationDeadline_eq : designationDeadline = ⟨2024, 3, 27⟩ := by decide +kernel

/-! ## [anexo] art. 4 — rights -/

/-- Source: Portaria 84/2024 [anexo] art. 4 n.º 1 b) (vigor 1900-01-01). Day (as `Date.toDays`) by
which a member must be informed of an activity occurring on day `s`: 5 working days. -/
def infoDeadline (C : Law.Prazos.Cal) (s : Nat) : Nat := Law.Prazos.addC C.biz s 5

/-- Source: Portaria 84/2024 [anexo] art. 4 n.º 1 b) (vigor 1900-01-01). In writing only if the
member so requested; electronic means always. -/
def infoInWriting (requested : Bool) : Bool := requested

/-- Source: Portaria 84/2024 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Remuneration and expense
reimbursement owed to a member for any functions and expenses: none. -/
def memberPay (_functions : Nat) (_expenses : Cents) : Cents := 0

theorem infoDeadline_ge (C : Law.Prazos.Cal) (s : Nat) : s + 5 ≤ infoDeadline C s :=
  Law.Prazos.addC_ge _ _ _

/-! ## [anexo] art. 10 — general assembly, voting weights -/

/-- Source: Portaria 84/2024 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Share of voting rights (%). -/
def share : Group → Nat
  | .pesca => 51
  | .administracao => 13
  | .ciencia => 13
  | .municipios => 10
  | .ambiente => 10
  | .fiscalizacao => 3

def allGroups : List Group := [.pesca, .administracao, .ciencia, .municipios, .ambiente, .fiscalizacao]

theorem share_total : sumN (allGroups.map share) = 100 := by decide

/-- Source: Portaria 84/2024 [anexo] art. 10 n.ºs 2 e 5 a)-b) (vigor 1900-01-01). Voting weight of a
member inside its group: licences represented in the fishing group, one elsewhere. -/
def memberWeight (g : Group) (licences : Nat) : Nat := if g = .pesca then licences else 1

/-- Source: Portaria 84/2024 [anexo] art. 10 n.º 5 c) (vigor 1900-01-01). Deadline (31 Dec of year
`y`) for associations/POs to send DGRM the list of represented holders for year `y+1`. -/
def assocListDeadline (y : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true (⟨y, 12, 31⟩ : Date).toDays 0)

/-- 31 December 2022 is a Saturday, and 31 December 2028 a Sunday. -/
example : [2022, 2028].map assocListDeadline = [⟨2023, 1, 2⟩, ⟨2029, 1, 2⟩] := by decide +kernel

/-- Source: Portaria 84/2024 [anexo] art. 10 n.º 5 c) (vigor 1900-01-01). Deadline (31 Jan of year
`y`) for DGRM to send members the updated list of licensed vessels and their representatives. -/
def dgrmListDeadline (y : Nat) : Date :=
  Date.ofDays (cpaEnd calendario true (⟨y, 1, 31⟩ : Date).toDays 0)

/-- 31 January 2026 is a Saturday, and 31 January 2027 a Sunday. -/
example : [2026, 2027].map dgrmListDeadline = [⟨2026, 2, 2⟩, ⟨2027, 2, 1⟩] := by decide +kernel

/-- Which representativeness governs the fishing-group weights in a year. -/
inductive Representativeness | annualList | constitutionConsultation
  deriving DecidableEq, Repr

/-- Source: Portaria 84/2024 [anexo] art. 10 n.º 5 c)-d) (vigor 1900-01-01). For year `y+1`: the list
sent by 31 Dec of `y`, else the indication given in the consultation held to constitute the Comité. -/
def representativeness (y : Nat) (sentOn : Option Date) : Representativeness :=
  match sentOn with
  | some d => if d ≤ assocListDeadline y then .annualList else .constitutionConsultation
  | none => .constitutionConsultation

/-- Source: Portaria 84/2024 [anexo] art. 10 n.º 6 (vigor 1900-01-01). A suspension, decided by the
commission, of the vote of representatives of licence holders breaching the co-management rules,
from `start` to `stop`, is within the one-year maximum. -/
def suspensionLawful (breach decidedByCommission : Bool) (start stop : Date) : Bool :=
  breach && decidedByCommission && decide (stop ≤ ⟨start.y + 1, start.m, start.d⟩)

/-- How a member is represented at the general assembly (art. 10 n.ºs 7-8). -/
inductive Proxy | none | otherMember | credentialedAgent
  deriving DecidableEq, Repr

/-- Source: Portaria 84/2024 [anexo] art. 10 n.ºs 7-8 (vigor 1900-01-01). Representation instrument
sufficient: by another member, a signed written declaration to the facilitator suffices; by another
representative, a power of attorney with certified signature. -/
def proxyInstrumentOk (p : Proxy) (signedDeclaration powerOfAttorney signatureCertified : Bool) :
    Bool :=
  match p with
  | .none => true
  | .otherMember => signedDeclaration || (powerOfAttorney && signatureCertified)
  | .credentialedAgent => powerOfAttorney && signatureCertified

/-- Source: Portaria 84/2024 [anexo] art. 10 n.º 9 (vigor 1900-01-01). Declarations and powers of
attorney are kept in the Comité for five years (in years). -/
def archiveYears : Nat := 5

/-- Readings of the cross-reference in art. 10 n.º 10. -/
inductive Reading | literal | intended
  deriving DecidableEq, Repr

/-- Source: Portaria 84/2024 [anexo] art. 10 n.ºs 4, 7 e 10 (vigor 1900-01-01). Whether a represented
vote is admitted at a meeting. At meetings electing the executive commission the representation
"constante do n.º 4" is banned: literally n.º 4 contains no representation (ban empty); intended
reading: the representation of n.º 7. -/
def representedVoteAdmitted (r : Reading) (electionMeeting : Bool) (p : Proxy) : Bool :=
  match r with
  | .literal => true
  | .intended => !(electionMeeting && p != .none)

/-- Finding: the reference of art. 10 n.º 10 to n.º 4 is wrong. Read with n.º 7, the ban forbids
represented votes at elections; to the letter it would forbid nothing, and the two differ exactly on
those votes. -/
theorem election_ban_readings (e : Bool) (p : Proxy) :
    representedVoteAdmitted .literal e p ≠ representedVoteAdmitted .intended e p ↔
      (e = true ∧ p ≠ .none) := by
  cases e <;> cases p <;> decide

/-! ## [anexo] art. 15 — quorum and majority -/

/-- Per-group tally: voting weight voting yes, and present voting weight. -/
structure Tally where
  yes : Nat
  present : Nat

/-- Source: Portaria 84/2024 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Quorum: at least one
representative of each group present or represented (by head count per group). -/
def gaQuorum (present : Group → Nat) : Bool := allGroups.all (fun g => decide (1 ≤ present g))

/-- Source: Portaria 84/2024 [anexo] art. 15 n.º 3 with art. 10 n.º 3 (vigor 1900-01-01). Weighted
approval by 75 %: Σ share g · yes g / present g ≥ 75, exactly, cross-multiplied by Π present. -/
def gaWeightedApproved (p a c m e f : Tally) : Bool :=
  let P := p.present * a.present * c.present * m.present * e.present * f.present
  let lhs := 51 * p.yes * (a.present * c.present * m.present * e.present * f.present)
    + 13 * a.yes * (p.present * c.present * m.present * e.present * f.present)
    + 13 * c.yes * (p.present * a.present * m.present * e.present * f.present)
    + 10 * m.yes * (p.present * a.present * c.present * e.present * f.present)
    + 10 * e.yes * (p.present * a.present * c.present * m.present * f.present)
    + 3 * f.yes * (p.present * a.present * c.present * m.present * e.present)
  decide (100 * lhs ≥ 75 * 100 * P)

/-- Source: Portaria 84/2024 [anexo] art. 15 n.ºs 1-3 (vigor 1900-01-01). Outcome: valid only with
quorum; consensus approves; otherwise, once the facilitator records consensus impossible, the
75 % weighted vote decides. -/
def gaApproved (quorum consensus impossibilityRecorded : Bool) (p a c m e f : Tally) : Bool :=
  quorum && (consensus || (impossibilityRecorded && gaWeightedApproved p a c m e f))

private theorem le_prod (y c q : Nat) (h : y ≤ c) : y * q ≤ c * q := Nat.mul_le_mul_right q h

/-- With the fishing group voting no, no vote can pass (51 % veto), whatever the other groups do. -/
theorem pesca_veto (p a c m e f : Tally) (hp : p.yes = 0) (ha : a.yes ≤ a.present)
    (hc : c.yes ≤ c.present) (hm : m.yes ≤ m.present) (he : e.yes ≤ e.present)
    (hf : f.yes ≤ f.present) (hP : 0 < p.present * a.present * c.present * m.present * e.present * f.present) :
    gaWeightedApproved p a c m e f = false := by
  simp only [gaWeightedApproved, hp, Nat.mul_zero, Nat.zero_mul, Nat.zero_add, decide_eq_false_iff_not]
  have h1 := le_prod a.yes a.present (p.present * c.present * m.present * e.present * f.present) ha
  have h2 := le_prod c.yes c.present (p.present * a.present * m.present * e.present * f.present) hc
  have h3 := le_prod m.yes m.present (p.present * a.present * c.present * e.present * f.present) hm
  have h4 := le_prod e.yes e.present (p.present * a.present * c.present * m.present * f.present) he
  have h5 := le_prod f.yes f.present (p.present * a.present * c.present * m.present * e.present) hf
  generalize hX : p.present * a.present * c.present * m.present * e.present * f.present = X at *
  have q1 : a.present * (p.present * c.present * m.present * e.present * f.present) = X := by
    rw [← hX]; simp only [Nat.mul_comm, Nat.mul_left_comm]
  have q2 : c.present * (p.present * a.present * m.present * e.present * f.present) = X := by
    rw [← hX]; simp only [Nat.mul_comm, Nat.mul_left_comm]
  have q3 : m.present * (p.present * a.present * c.present * e.present * f.present) = X := by
    rw [← hX]; simp only [Nat.mul_comm, Nat.mul_left_comm]
  have q4 : e.present * (p.present * a.present * c.present * m.present * f.present) = X := by
    rw [← hX]; simp only [Nat.mul_comm, Nat.mul_left_comm]
  have q5 : f.present * (p.present * a.present * c.present * m.present * e.present) = X := by
    rw [← hX]; simp only [Nat.mul_comm, Nat.mul_left_comm]
  rw [q1] at h1; rw [q2] at h2; rw [q3] at h3; rw [q4] at h4; rw [q5] at h5
  simp only [Nat.mul_assoc] at *
  omega

/-- Bloc voting (each group voting as one): weighted yes in %. -/
def blocYes (v : Group → Bool) : Nat :=
  sumN ((allGroups.filter v).map share)

/-- Source: Portaria 84/2024 [anexo] art. 15 n.º 3 (vigor 1900-01-01). Bloc approval at 75 %. -/
def blocApproved (v : Group → Bool) : Bool := decide (75 ≤ blocYes v)

def ofBits (p a c m e f : Bool) : Group → Bool
  | .pesca => p | .administracao => a | .ciencia => c
  | .municipios => m | .ambiente => e | .fiscalizacao => f

/-- The fishing group can never pass a vote alone, nor with any single other group. -/
theorem pesca_alone_insufficient (a c m e f : Bool)
    (h : [a, c, m, e, f].count true ≤ 1) : blocApproved (ofBits true a c m e f) = false := by
  revert h; cases a <;> cases c <;> cases m <;> cases e <;> cases f <;> decide

/-- Every winning bloc coalition contains the fishing group; fishing + municipalities + environment +
fiscalização (74 %) or + administration + municipalities (74 %) still fail. -/
theorem bloc_minimal (p a c m e f : Bool) :
    blocApproved (ofBits p a c m e f) = true → p = true := by
  cases p <;> cases a <;> cases c <;> cases m <;> cases e <;> cases f <;> decide

theorem bloc_74 : blocApproved (ofBits true false false true true true) = false ∧
    blocApproved (ofBits true true false true false false) = false ∧
    blocApproved (ofBits true true true false false false) = true := by decide

/-! ## [anexo] arts. 13-14 — sessions and notice -/

/-- Source: Portaria 84/2024 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Ordinary sessions in a year
(given their months) comply: exactly two, one per semester, in person. -/
def ordinarySessionsOk (months : List Nat) (inPerson : Bool) : Bool :=
  inPerson && months.length == 2 && (months.filter (· ≤ 6)).length == 1
    && (months.filter (fun x => 7 ≤ x && x ≤ 12)).length == 1

/-- Source: Portaria 84/2024 [anexo] art. 13 n.º 2 (vigor 1900-01-01). The facilitator must convene
an extraordinary session when the executive commission, or at least one third of the permanent
members in full enjoyment of their rights, so request, indicating the subject. -/
def extraordinaryDue (byExecutive : Bool) (requesters membersInFullRights : Nat) (subjectGiven : Bool) :
    Bool :=
  subjectGiven && (byExecutive || decide (3 * requesters ≥ membersInFullRights))

/-- Source: Portaria 84/2024 [anexo] art. 14 n.ºs 2-3 (vigor 1900-01-01). Minimum notice in hours:
15 days for ordinary sessions, 48 hours for extraordinary ones. -/
def minNoticeHours (extraordinary : Bool) : Nat := if extraordinary then 48 else 15 * 24

/-- Source: Portaria 84/2024 [anexo] art. 14 n.ºs 1-3 (vigor 1900-01-01). A convocation is regular:
e-mail with read receipt, published on the Comité's website, given with the minimum notice, stating
place, day, hour and agenda. -/
def convocationOk (extraordinary emailSent readReceipt published : Bool) (noticeHours : Nat)
    (placeDayHourAgenda : Bool) : Bool :=
  emailSent && readReceipt && published && decide (minNoticeHours extraordinary ≤ noticeHours)
    && placeDayHourAgenda

/-- Ordinary notice is 7.5 times the extraordinary one. -/
theorem notice_ratio : 2 * minNoticeHours false = 15 * minNoticeHours true := by decide

/-! ## [anexo] arts. 16, 18-20 — executive commission -/

/-- Source: Portaria 84/2024 [anexo] art. 16 n.º 1 a) (vigor 1900-01-01). Fishing seats: 1 Sudoeste,
2 Recife Central, 1 Ria Formosa/Este, plus the optional rotating seats (non-associates; on request). -/
def pescaSeats (nonAssocSeat requestSeat : Bool) : Nat :=
  1 + 2 + 1 + (if nonAssocSeat then 1 else 0) + (if requestSeat then 1 else 0)

/-- Source: Portaria 84/2024 [anexo] art. 16 n.º 1 b)-e) (vigor 1900-01-01). Seats of the other
groups: administration 2 (lines a, d, f, h, i), science 2, environment 1, fiscalização 1. -/
def execSeats : Group → Nat
  | .administracao => 2
  | .ciencia => 2
  | .ambiente => 1
  | .fiscalizacao => 1
  | .municipios => 0
  | .pesca => 6

/-- Source: Portaria 84/2024 [anexo] art. 16 n.º 1 b) (vigor 1900-01-01). Lines of art. 3 n.º 1
eligible for each executive group (municipalities, line i, sit in the administration group). -/
def execEligible : Group → Line → Bool
  | .pesca, x => x == .b
  | .administracao, x => [Line.a, .d, .f, .h, .i].contains x
  | .ciencia, x => [Line.l, .m].contains x
  | .ambiente, x => [Line.j, .k].contains x
  | .fiscalizacao, x => [Line.c, .e, .g].contains x
  | .municipios, _ => false

/-- Source: Portaria 84/2024 [anexo] art. 16 n.º 2 (vigor 1900-01-01). Mandate length of a fishing
representative: one year if elected by peers, one meeting if rotating (`none` = one meeting). -/
def pescaMandateYears (rotating : Bool) : Option Nat := if rotating then none else some 1

theorem pescaSeats_six (x y : Bool) : pescaSeats x y = 6 ↔ x = true ∧ y = true := by
  cases x <;> cases y <;> decide

theorem execTotal : sumN (allGroups.map execSeats) = 12 := by decide

/-- Executive and assembly classify the municipalities differently. -/
theorem municipalities_reclassified :
    Line.i.group = .municipios ∧ execEligible .administracao .i = true := by decide

/-- Source: Portaria 84/2024 [anexo] art. 18 n.º 1 a) (vigor 1900-01-01). Day of the ordinary
executive meeting for a general assembly on `ga`: one month before. -/
def execOrdinaryDate (ga : Date) : Date :=
  if ga.m = 1 then ⟨ga.y - 1, 12, min ga.d 31⟩
  else ⟨ga.y, ga.m - 1, min ga.d (Date.daysInMonth ga.y (ga.m - 1))⟩

/-- Source: Portaria 84/2024 [anexo] art. 18 n.ºs 1 b) e 2 (vigor 1900-01-01). An extraordinary
executive meeting is due when convened by at least two coletivos; notice per art. 14 (48 hours). -/
def execExtraordinaryOk (convokingColetivos noticeHours : Nat) : Bool :=
  decide (2 ≤ convokingColetivos) && decide (minNoticeHours true ≤ noticeHours)

/-- Source: Portaria 84/2024 [anexo] art. 19 n.ºs 1-4 (vigor 1900-01-01). Executive decision: quorum
of one member per coletivo, consensus, else (impossibility recorded) ¾ of members present, one vote
each. -/
def execApproved (coletivosPresent coletivosTotal : Nat) (consensus impossibilityRecorded : Bool)
    (yes present : Nat) : Bool :=
  decide (coletivosTotal ≤ coletivosPresent) &&
    (consensus || (impossibilityRecorded && decide (4 * yes ≥ 3 * present)))

/-- At full attendance (12) a vote needs 9 yes: the six fishing members cannot pass it alone, and
four members voting no block it. -/
theorem exec_full_house (y : Nat) :
    (execApproved 5 5 false true y 12 = true ↔ 9 ≤ y) := by
  simp [execApproved]; omega

/-- Causes of cessation (art. 20). -/
structure CessationFacts where
  termExpired : Bool
  permanentIncapacity : Bool
  incapacityBeyondTerm : Bool
  writtenResignationToFacilitator : Bool
  finalConviction : Bool
  intentionalCrime : Bool
  idoneidadeAffected : Bool
  servingPrison : Bool

/-- Source: Portaria 84/2024 [anexo] art. 20 a)-e) (vigor 1900-01-01). The executive mandate ceases. -/
def mandateCeases (x : CessationFacts) : Bool :=
  x.termExpired || x.permanentIncapacity || x.incapacityBeyondTerm
    || x.writtenResignationToFacilitator
    || (x.finalConviction && x.intentionalCrime && x.idoneidadeAffected)
    || x.servingPrison

end Law.Acts.Portaria_84_2024.P007
