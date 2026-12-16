import Law.Common
import Law.Prazos.Counting
import Law.Coimas.Frames
import Law.Majorias.Votes

/-!
# DL 16/2009 — forest planning (PROF, PGF, PEIF): procedure, approval, vigency, coimas — batch 007

## Articles formalized ([corpo])
8 (PROF monitoring commission: composition, final opinion signed by all, 22-day opinions of other
entities with silence = no objection), 9 (State representatives bind their services; their position
replaces the services' own opinions; absent/silent representative deemed not to object unless dissent
within 5 days after communication), 10 (public discussion: notice 5 days in advance, period always
> 30 days, only after the opinions are issued or their periods have run), 14 (who draws up each PGF;
3-year deadline from the PROF publication for public/managed territories; PGF of funded explorations
approved before or with the project), 20 (mandatory public presentation for State, municipal and
baldio territories; prior approval of baldio PGF by simple majority of compartes present),
21 (PGF approval: 30 days, suspended by 15-day opinions of CCDR / ICNB / ARH / others, tacit approval,
tacit favourable opinions, Natura 2000 dispensation, no fees), 22 (same scheme for PEIF with the
phytosanitary authority / ANPC / APA), 23 (PROF at most 25 years, PGF while its PROF is in force,
PEIF at most 10 years), 24 (alteration/revision: competent portaria, 2-year deadline, 3-year survival of
unadapted PGF, declaration of no need to adapt), 24-B (coimas 500–3 700 € / 2 500–44 000 €, negligence
halved, attempt specially attenuated), 24-C (20 % / 20 % / 60 % split of the coimas).

Nothing triaged.

## Data taken from outside the batch (read from the DB in this session)
* Art. 13 n.º 1 (vigor 2014-02-19): the four classes of territory subject to PGF (a) public and
  community, b) private at or above the PROF dimension, c) revoked, d) ZIF) — used by arts. 14, 20, 24-B.
* Art. 17 n.º 1 (vigor 2017-06-13): territories obliged to PEIF — the second offence of art. 24-B.
* RGCO art. 18 n.º 3 special attenuation is reused from `Law.Coimas.attenAllows` (library).

## Modelling choices and readings
* Day periods are Nat day indices, counted in whatever unit the reader adopts (the act does not say
  whether they are business or calendar days; no calendar is modelled). Year periods use
  `Law.Prazos.addMonths` (same day, clamped to the month end).
* Arts. 21–22 suspensions: each opinion suspends the appraisal period from its request until it is
  issued, at most for the 15-day opinion period (after which it is deemed favourable, n.º 7 / n.º 6).
  Overlapping suspensions are not added: a day is suspended iff some opinion is pending on it, and the
  30-day period runs on the remaining days (`elapsed`).
* Art. 21 n.º 7 / art. 22 n.º 6: an opinion issued after its period is "não emitido no prazo" and
  is therefore taken as favourable whatever its content (literal reading, `late_unfavourable_is_favourable`).
* Art. 23 n.º 3 gives no start for the PEIF 10 years: the start date is an input.
* Art. 20 n.º 3 "maioria simples dos compartes presentes": both readings are encoded
  (`baldioMajorityPresent`, more than half of those present; `baldioMajorityCast`, more yes than no).
* Art. 24-C: shares are kept exact in cents × percent (no rounding rule in the text).

## Findings
none.

## Notes (not findings)
* Art. 8 n.º 1 k) and n.º 2 both put "um representante das federações de baldios" in the commission
  under the same condition (baldios in the PROF area). Read as one seat or as an extra seat ("integra
  ainda") the size differs by one (`art8_baldio_readings_differ`); the provision is a duplication.
* Art. 8 n.º 3 requires the final opinion "assinado por todos os seus membros", while art. 9 n.º 3
  contemplates members absent from the meeting that approves it (deemed not to object).
* Art. 9 n.º 3: a representative who votes against at the meeting has not "manifested concordância";
  if only dissent expressed inside the 5 days *after* the communication counts, that meeting vote is
  turned into "nada a opor" (`art9_readings_differ`). Under the reading that any dissent until the
  end of the 5 days counts, it is not. Encoded with a reading flag.
* Art. 21 n.º 4 dispenses forestry operations in Natura 2000 when ICNB "emita parecer favorável";
  whether a tacit favourable opinion (n.º 7) triggers it is not said (`natura_readings_differ`).
* Art. 21 n.ºs 3–4 name "ICNB, I. P." and n.º 5 "ARH", while n.º 1 names ICNF, I. P.: text names kept.
* Art. 14 fixes a deadline (3 years) only for the PGF of n.º 1; private PGF (n.º 4), whose absence is a
  coima under art. 24-B n.º 1 a), get no deadline in these articles: the breach time is an input.
* Art. 24-B: the attempt frame (special attenuation) coincides with the negligence frame
  (`attempt_eq_negligence`).
* Minimal PROF timeline with silent entities (arts. 8 n.º 4 + 10 n.ºs 1–2): the public discussion
  cannot end before day request + 22 + 5 + 31 (`discussion_earliest_end`).
-/

namespace Law.Acts.DL_16_2009.P007

open Law Law.Prazos

/-! ## Day counting with suspensions (arts. 21 and 22) -/

/-- Number of days `d < t` satisfying `p`. -/
def cnt (p : Nat → Bool) : Nat → Nat
  | 0 => 0
  | t + 1 => cnt p t + (if p t then 1 else 0)

theorem cnt_le (p : Nat → Bool) : ∀ t, cnt p t ≤ t
  | 0 => by simp [cnt]
  | t + 1 => by have ih := cnt_le p t; simp only [cnt]; split <;> omega

theorem cnt_compl (p : Nat → Bool) : ∀ t, cnt p t + cnt (fun d => !p d) t = t
  | 0 => by simp [cnt]
  | t + 1 => by
    have ih := cnt_compl p t; simp only [cnt]; by_cases h : p t = true <;> simp [h] <;> omega

theorem cnt_or (p q : Nat → Bool) : ∀ t, cnt (fun d => p d || q d) t ≤ cnt p t + cnt q t
  | 0 => by simp [cnt]
  | t + 1 => by
    have ih := cnt_or p q t; simp only [cnt]; by_cases h : p t = true <;> by_cases h' : q t = true <;> simp [h, h'] <;> omega

theorem cnt_interval (a l : Nat) :
    ∀ t, cnt (fun d => decide (a ≤ d) && decide (d < a + l)) t = min (t - a) l
  | 0 => by simp [cnt]
  | t + 1 => by
    have ih := cnt_interval a l t; simp only [cnt]; rw [ih]
    by_cases h1 : a ≤ t <;> by_cases h2 : t < a + l <;> simp [h1, h2] <;> omega

theorem cnt_false (p : Nat → Bool) (h : ∀ d, p d = false) : ∀ t, cnt p t = 0
  | 0 => rfl
  | t + 1 => by simp [cnt, h, cnt_false p h t]

/-- An opinion requested on day `requested` (day 0 = start of the appraisal period), issued on
`issued` (`none` = never), with content `favourable`. -/
structure Opinion where
  requested : Nat
  issued : Option Nat
  favourable : Bool

/-- Days of suspension caused by one opinion: until it is issued, at most `od` days. -/
def suspLen (od : Nat) (o : Opinion) : Nat :=
  match o.issued with
  | some e => min (e - o.requested) od
  | none => od

theorem suspLen_le (od : Nat) (o : Opinion) : suspLen od o ≤ od := by
  unfold suspLen; split <;> omega

def inSusp (od : Nat) (o : Opinion) (d : Nat) : Bool :=
  decide (o.requested ≤ d) && decide (d < o.requested + suspLen od o)

/-- A day is suspended iff some opinion is pending on it. -/
def suspended (od : Nat) : List Opinion → Nat → Bool
  | [], _ => false
  | o :: os, d => inSusp od o d || suspended od os d

/-- Days of the appraisal period run by day `t`. -/
def elapsed (od : Nat) (os : List Opinion) (t : Nat) : Nat := cnt (fun d => !suspended od os d) t

/-- Tacit approval on day `t`: no decision communicated and `period` unsuspended days have run. -/
def tacitApproval (period od : Nat) (os : List Opinion) (communicated : Bool) (t : Nat) : Bool :=
  !communicated && decide (period ≤ elapsed od os t)

/-- An opinion counts as favourable unless it was issued within its period with unfavourable
content: not issued (or issued late) means favourable. -/
def deemedFavourable (od : Nat) (o : Opinion) : Bool :=
  match o.issued with
  | some e => if e ≤ o.requested + od then o.favourable else true
  | none => true

theorem cnt_suspended_le (od : Nat) : ∀ (os : List Opinion) t, cnt (suspended od os) t ≤ od * os.length
  | [], t => by
    have : cnt (suspended od []) t = 0 := cnt_false _ (fun _ => rfl) t
    omega
  | o :: os, t => by
    have h1 := cnt_or (inSusp od o) (suspended od os) t
    have h2 : cnt (inSusp od o) t = min (t - o.requested) (suspLen od o) :=
      cnt_interval o.requested (suspLen od o) t
    have h3 := suspLen_le od o
    have ih := cnt_suspended_le od os t
    have e : cnt (suspended od (o :: os)) t = cnt (fun d => inSusp od o d || suspended od os d) t := rfl
    simp only [List.length_cons, Nat.mul_succ]
    omega

/-- Tacit approval never happens before day `period`, whatever the opinions. -/
theorem tacit_not_before (period od : Nat) (os : List Opinion) (c : Bool) (t : Nat)
    (h : tacitApproval period od os c t = true) : period ≤ t := by
  unfold tacitApproval elapsed at h
  have := cnt_le (fun d => !suspended od os d) t
  simp at h; omega

/-- Worst case: with `k` opinions, absent a communication the plan is approved by day
`period + od * k` at the latest. -/
theorem tacit_by (period od : Nat) (os : List Opinion) (t : Nat)
    (ht : period + od * os.length ≤ t) : tacitApproval period od os false t = true := by
  unfold tacitApproval elapsed
  have h1 := cnt_compl (suspended od os) t
  have h2 := cnt_suspended_le od os t
  simp; omega

/-- Literal reading of the "deemed favourable" rule: a late unfavourable opinion counts as favourable. -/
theorem late_unfavourable_is_favourable (od r e : Nat) (h : r + od < e) :
    deemedFavourable od ⟨r, some e, false⟩ = true := by
  simp [deemedFavourable, show ¬ e ≤ r + od by omega]

/-! ## Art. 8 — monitoring commission of the PROF -/

/-- Source: DL 16/2009 [corpo] art. 8 n.º 1 a), c)–k), n.º 2 (vigor 2017-06-13). Size of the commission:
eight single seats (a, c, d, e, g, h, i, j; b revoked), one per municipal association (f), and the
baldio federation seat(s) when there are baldios (k and n.º 2); `extraSeat` reads n.º 2 "integra ainda"
as a second seat. -/
def commissionSize (municipalAssociations : Nat) (baldios extraSeat : Bool) : Nat :=
  8 + municipalAssociations + (if baldios then (if extraSeat then 2 else 1) else 0)

theorem art8_baldio_readings_differ (n : Nat) :
    commissionSize n true true = commissionSize n true false + 1 ∧
    commissionSize n false true = commissionSize n false false := by
  simp [commissionSize]

/-- Source: DL 16/2009 [corpo] art. 8 n.º 3 (vigor 2017-06-13). The final opinion is valid only if signed
by every member and states the orientation defended. -/
def finalOpinionValid (signedByAll statesOrientation : Bool) : Bool := signedByAll && statesOrientation

/-- Source: DL 16/2009 [corpo] art. 8 n.º 4 (vigor 2017-06-13). Period for the other entities and
municipalities to give their opinion on the PROF proposal. -/
def art8OpinionDays : Nat := 22

/-- Source: DL 16/2009 [corpo] art. 8 n.º 4 (vigor 2017-06-13). On day `t`, an entity asked on day `r`
is deemed not to oppose iff the 22 days have run with no opinion issued within them. -/
def art8DeemedNoOpposition (r : Nat) (issued : Option Nat) (t : Nat) : Bool :=
  decide (r + art8OpinionDays ≤ t) &&
    (match issued with
     | some e => decide (r + art8OpinionDays < e)
     | none => true)

/-- Source: DL 16/2009 [corpo] art. 8 n.º 5 (vigor 2017-06-13). The opinions of n.º 4 go to a conference
of services only when ICNF so determines. -/
def conferenceOfServices (icnfDetermines : Bool) : Bool := icnfDetermines

/-! ## Art. 9 — functioning of the commission -/

/-- Source: DL 16/2009 [corpo] art. 9 n.º 2 (vigor 2017-06-13). A State service represented in the commission
need not give a separate opinion on the programme: its representative's position in the final opinion
replaces it. -/
def separateOpinionNeeded (stateService representedInCommission : Bool) : Bool :=
  !(stateService && representedInCommission)

/-- Source: DL 16/2009 [corpo] art. 9 n.º 3 (vigor 2017-06-13). Dissent period: 5 days after the
communication of the result of the meeting. -/
def art9DissentDays : Nat := 5

/-- Source: DL 16/2009 [corpo] art. 9 n.º 3 (vigor 2017-06-13). Whether a dissent made on day `x`
counts, the result being communicated on day `comm`: always only up to `comm + 5`; under
`windowReading` only from `comm` on ("no prazo de cinco dias após a comunicação"). -/
def dissentCounts (windowReading : Bool) (comm x : Nat) : Bool :=
  decide (x ≤ comm + art9DissentDays) && (!windowReading || decide (comm ≤ x))

/-- Source: DL 16/2009 [corpo] art. 9 n.º 3 (vigor 2017-06-13). The represented service is taken to have
nothing to oppose unless its representative agreed at the meeting (then it agrees) or a counting dissent
exists; covers both the silent and the absent (regularly convened) representative. -/
def art9NoObjection (windowReading agreedAtMeeting : Bool) (comm : Nat) (dissents : List Nat) : Bool :=
  agreedAtMeeting || !(dissents.any (dissentCounts windowReading comm))

/-- A vote against at the meeting (day `m` before the communication), not repeated afterwards:
"nada a opor" under the window reading, an objection under the deadline reading. -/
theorem art9_readings_differ (m comm : Nat) (h : m < comm) :
    art9NoObjection true false comm [m] = true ∧ art9NoObjection false false comm [m] = false := by
  simp [art9NoObjection, dissentCounts, art9DissentDays]; omega

/-! ## Art. 10 — public discussion of the PROF -/

/-- Source: DL 16/2009 [corpo] art. 10 n.º 1 (vigor 2017-06-13). Notice published at least 5 days ahead. -/
def noticeAdvanceDays : Nat := 5

/-- Source: DL 16/2009 [corpo] art. 10 n.º 2 (vigor 2017-06-13). The discussion lasts "sempre superior a
30 dias". -/
def discussionMinExclusive : Nat := 30

/-- Source: DL 16/2009 [corpo] art. 10 n.º 1 (vigor 2017-06-13). Each opinion (arts. 8–9) is issued, or its
period has run, by day `t`. -/
def opinionSettled (issued : Option Nat) (deadline t : Nat) : Bool :=
  decide (deadline ≤ t) || (match issued with | some e => decide (e ≤ t) | none => false)

/-- Source: DL 16/2009 [corpo] art. 10 n.ºs 1–2 (vigor 2017-06-13). A public discussion with notice on day
`notice`, starting on `start`, lasting `len` days, is regular iff the proposal is concluded, every opinion
`(issued, deadline)` is settled by the notice day, the notice precedes the start by at least 5 days and
`len > 30`. -/
def discussionValid (proposalConcluded : Bool) (ops : List (Option Nat × Nat))
    (notice start len : Nat) : Bool :=
  proposalConcluded && ops.all (fun o => opinionSettled o.1 o.2 notice) &&
    decide (notice + noticeAdvanceDays ≤ start) && decide (discussionMinExclusive < len)

/-- If an entity asked on day `r` stays silent, the discussion cannot end before `r + 22 + 5 + 31`. -/
theorem discussion_earliest_end (c : Bool) (r notice start len : Nat)
    (ops : List (Option Nat × Nat))
    (h : discussionValid c ((none, r + art8OpinionDays) :: ops) notice start len = true) :
    r + 22 + 5 + 31 ≤ start + len := by
  simp [discussionValid, opinionSettled, art8OpinionDays, noticeAdvanceDays,
    discussionMinExclusive] at h
  omega

/-! ## Art. 14 — who draws up the PGF, and when -/

/-- Source: DL 16/2009 [corpo] art. 13 n.º 1 b) (vigor 2014-02-19). A private exploration is subject to a
PGF iff its area is at least the dimension set in the PROF (areas in any common unit). -/
def privatePgfMandatory (area prOFThreshold : Nat) : Bool := decide (prOFThreshold ≤ area)

inductive PublicManager | icnf | autarquia
  deriving DecidableEq, Repr

/-- Territories of art. 13 n.º 1 (c revoked). -/
inductive Territory
  /-- a) public exploration, managed by ICNF or a municipality -/
  | publicManaged (m : PublicManager)
  /-- a) community exploration in association with the State; `protocol` = n.º 1 protocol to baldio bodies -/
  | communityAssoc (m : PublicManager) (protocol : Bool)
  /-- a) other community explorations (n.º 2) -/
  | communityOther
  /-- b) private exploration at or above the PROF dimension -/
  | privateLarge
  /-- d) ZIF -/
  | zif
  deriving DecidableEq, Repr

inductive Author | icnf | autarquia | baldioBodies | owners | zifManager
  deriving DecidableEq, Repr

def managerAuthor : PublicManager → Author
  | .icnf => .icnf
  | .autarquia => .autarquia

/-- Source: DL 16/2009 [corpo] art. 14 n.ºs 1, 2, 4, 5 (vigor 2017-06-13). Who draws up the PGF. -/
def pgfAuthor : Territory → Author
  | .publicManaged m => managerAuthor m
  | .communityAssoc m protocol => if protocol then .baldioBodies else managerAuthor m
  | .communityOther => .baldioBodies
  | .privateLarge => .owners
  | .zif => .zifManager

/-- Source: DL 16/2009 [corpo] art. 14 n.º 1 (vigor 2017-06-13). Deadline: three years from the publication
of the PROF, only for the territories of n.º 1 (none stated for the others). -/
def pgfDeadline (t : Territory) (profPublication : Date) : Option Date :=
  match t with
  | .publicManaged _ | .communityAssoc _ _ => some (addMonths profPublication (3 * 12))
  | _ => none

/-- Source: DL 16/2009 [corpo] art. 14 n.º 6 (vigor 2017-06-13). For an exploration applying for national
or EU funds, the PGF must be drawn up and approved before or at the same time as the project. -/
def fundedPgfTimely (pgfApproval projectStart : Date) : Bool := decide (pgfApproval ≤ projectStart)

/-- The private PGF, sanctioned by art. 24-B n.º 1 a), carries no art. 14 deadline. -/
theorem private_no_deadline (d : Date) : pgfDeadline .privateLarge d = none := rfl

/-! ## Art. 20 — participation in the PGF -/

def isBaldio : Territory → Bool
  | .communityAssoc _ _ | .communityOther => true
  | _ => false

/-- Source: DL 16/2009 [corpo] art. 20 n.º 1 (vigor 2017-06-13). Public presentation is mandatory in
territories managed by the State, by municipalities and in baldios. -/
def publicPresentationMandatory : Territory → Bool
  | .publicManaged _ | .communityAssoc _ _ | .communityOther => true
  | _ => false

/-- Source: DL 16/2009 [corpo] art. 20 n.º 3 (vigor 2017-06-13). Reading "more than half of the compartes
present" of the "maioria simples dos compartes presentes". -/
def baldioMajorityPresent (present yes : Nat) : Prop := Law.Majorias.Votes.absPresent present yes

/-- Source: DL 16/2009 [corpo] art. 20 n.º 3 (vigor 2017-06-13). Reading "more votes for than against". -/
def baldioMajorityCast (yes no : Nat) : Prop := Law.Majorias.Votes.plurality yes no

/-- Source: DL 16/2009 [corpo] art. 20 n.º 3 (vigor 2017-06-13). A baldio PGF may receive final approval
only after the general assembly's prior approval (`assemblyOk`, under either reading). -/
def finalApprovalAllowed (t : Territory) (assemblyOk : Bool) : Bool := !isBaldio t || assemblyOk

/-- The two readings coincide without abstentions and differ with them (e.g. 4 for, 3 against, 2 abstain). -/
theorem baldio_readings (p y n : Nat) (h : y + n = p) :
    (baldioMajorityPresent p y ↔ baldioMajorityCast y n) ∧
    (baldioMajorityCast 4 3 ∧ ¬ baldioMajorityPresent 9 4) := by
  simp only [baldioMajorityPresent, baldioMajorityCast, Law.Majorias.Votes.absPresent,
    Law.Majorias.Votes.plurality]
  omega

/-! ## Art. 21 — approval of the PGF -/

/-- Source: DL 16/2009 [corpo] art. 21 n.º 1 (vigor 2017-06-13). ICNF's appraisal period for a PGF. -/
def pgfAppraisalDays : Nat := 30

/-- Source: DL 16/2009 [corpo] art. 21 n.ºs 2, 3, 5 (vigor 2017-06-13). Period for each opinion
(CCDR and others, ICNB, ARH), counted from the request; it suspends the 30 days. -/
def pgfOpinionDays : Nat := 15

inductive PgfBody | ccdr | icnb | arh
  deriving DecidableEq, Repr

/-- Source: DL 16/2009 [corpo] art. 21 n.ºs 2, 3, 5 (vigor 2017-06-13). Mandatory opinions: CCDR always,
ICNB when the PGF covers classified areas, ARH when it covers protection zones of public reservoirs, lagoons
or lakes *and* implies reconversion or requalification of stands (others at ICNF's discretion). -/
def pgfMandatoryBodies (classified reservoirZone reconversion : Bool) : List PgfBody :=
  [.ccdr] ++ (if classified then [.icnb] else []) ++
    (if reservoirZone && reconversion then [.arh] else [])

/-- Source: DL 16/2009 [corpo] art. 21 n.ºs 1, 2, 3, 5, 6 (vigor 2017-06-13). Tacit approval of the PGF:
30 days, suspended while an opinion is pending (at most 15 days each), no communication. -/
def pgfTacitApproval (os : List Opinion) (communicated : Bool) (t : Nat) : Bool :=
  tacitApproval pgfAppraisalDays pgfOpinionDays os communicated t

/-- Source: DL 16/2009 [corpo] art. 21 n.º 7 (vigor 2017-06-13). Opinions not issued in their 15 days are
favourable. -/
def pgfOpinionFavourable (o : Opinion) : Bool := deemedFavourable pgfOpinionDays o

/-- Source: DL 16/2009 [corpo] art. 21 n.º 4 (vigor 2017-06-13). Forestry operations of DL 140/99 art. 9
n.º 2 b)–d) in Natura 2000 areas are dispensed from opinion when ICNB gave a favourable opinion on the PGF
and they conform with it. `icnbFavourable` is the reader's choice: actual favourable opinion only, or
also a tacit one under n.º 7. -/
def operationDispensed (natura2000 listedOperation conformsWithPgf icnbFavourable : Bool) : Bool :=
  natura2000 && listedOperation && conformsWithPgf && icnbFavourable

/-- Source: DL 16/2009 [corpo] art. 21 n.º 8 (vigor 2017-06-13). No fees or charges for the mandatory opinions. -/
def pgfOpinionFee : Cents := 0

/-- With CCDR, ICNB and ARH consulted, a PGF with no communication is approved by day 75 at the latest. -/
theorem pgf_three_opinions_by_75 (os : List Opinion) (h : os.length = 3) (t : Nat) (ht : 75 ≤ t) :
    pgfTacitApproval os false t = true := by
  apply tacit_by; simp [pgfAppraisalDays, pgfOpinionDays, h]; omega

theorem pgf_not_before_30 (os : List Opinion) (c : Bool) (t : Nat)
    (h : pgfTacitApproval os c t = true) : 30 ≤ t := tacit_not_before _ _ _ _ _ h

/-- Silence of ICNB: literal reading (actual opinion) does not dispense, deeming reading does. -/
theorem natura_readings_differ (r : Nat) :
    operationDispensed true true true (match (⟨r, none, false⟩ : Opinion).issued with
      | some _ => true | none => false) = false ∧
    operationDispensed true true true (pgfOpinionFavourable ⟨r, none, false⟩) = true := by
  simp [operationDispensed, pgfOpinionFavourable, deemedFavourable]

/-! ## Art. 22 — approval of the PEIF -/

/-- Source: DL 16/2009 [corpo] art. 22 n.º 1 (vigor 2017-06-13). ICNF's appraisal period for a PEIF. -/
def peifAppraisalDays : Nat := 30

/-- Source: DL 16/2009 [corpo] art. 22 n.ºs 2, 3, 5 (vigor 2017-06-13). Period for each opinion; it suspends
the 30 days. -/
def peifOpinionDays : Nat := 15

inductive PeifBody | phytosanitary | anpc
  deriving DecidableEq, Repr

/-- Source: DL 16/2009 [corpo] art. 22 n.º 3 (vigor 2017-06-13). Mandatory opinions: national phytosanitary
authority for plans against biotic agents, ANPC for plans against abiotic agents. -/
def peifMandatoryBodies (biotic abiotic : Bool) : List PeifBody :=
  (if biotic then [.phytosanitary] else []) ++ (if abiotic then [.anpc] else [])

/-- Source: DL 16/2009 [corpo] art. 22 n.º 5 (vigor 2017-06-13). APA may be consulted (n.º 2 regime) only
when ICNF considers the actions may affect water resources. -/
def apaMayBeConsulted (icnfSeesWaterImpact : Bool) : Bool := icnfSeesWaterImpact

/-- Source: DL 16/2009 [corpo] art. 22 n.ºs 1–5 (vigor 2017-06-13). Tacit approval of the PEIF. -/
def peifTacitApproval (os : List Opinion) (communicated : Bool) (t : Nat) : Bool :=
  tacitApproval peifAppraisalDays peifOpinionDays os communicated t

/-- Source: DL 16/2009 [corpo] art. 22 n.º 6 (vigor 2017-06-13). Opinions not issued in time are favourable. -/
def peifOpinionFavourable (o : Opinion) : Bool := deemedFavourable peifOpinionDays o

/-- Source: DL 16/2009 [corpo] art. 22 n.º 7 (vigor 2017-06-13). No fees for the mandatory opinions. -/
def peifOpinionFee : Cents := 0

/-- PGF and PEIF run on the same clock. -/
theorem peif_same_as_pgf : peifTacitApproval = pgfTacitApproval := rfl

/-! ## Art. 23 — vigency -/

/-- Source: DL 16/2009 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Latest end of a PROF: 25 years from its
publication. -/
def profMaxEnd (publication : Date) : Date := addMonths publication (25 * 12)

/-- Source: DL 16/2009 [corpo] art. 23 n.ºs 1–2 (vigor 1900-01-01). A PGF is in force while its PROF is; the
PROF cannot be in force on or after the 25-year end. -/
def pgfInForce (profPublication d : Date) (profInForce : Bool) : Bool :=
  profInForce && decide (d < profMaxEnd profPublication)

/-- Source: DL 16/2009 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Latest end of a PEIF: 10 years from its
(input) start. -/
def peifMaxEnd (start : Date) : Date := addMonths start (10 * 12)

/-! ## Art. 24 — alteration and revision -/

/-- Source: DL 16/2009 [corpo] art. 24 n.º 2 (vigor 2017-06-13). Members signing the portaria: forestry, plus
environment when classified areas are included. -/
def portariaSigners (classified : Bool) : List String :=
  if classified then ["florestas", "ambiente"] else ["florestas"]

/-- Source: DL 16/2009 [corpo] art. 24 n.º 3 (vigor 2017-06-13). Deadline for the alteration/revision of the
PROF: two years after the portaria. -/
def revisionDeadline (portaria : Date) : Date := addMonths portaria (2 * 12)

def revisionTimely (portaria approval : Date) : Bool := decide (approval ≤ revisionDeadline portaria)

/-- Source: DL 16/2009 [corpo] art. 24 n.º 6 (vigor 2017-06-13). End of the effects of a PGF not revised:
three years after the approval of the PROF alteration/revision. -/
def unrevisedPgfEnd (profRevision : Date) : Date := addMonths profRevision (3 * 12)

/-- Source: DL 16/2009 [corpo] art. 24 n.ºs 6–7 (vigor 2017-06-13). A PGF still has effect on day `d` after
a PROF revision approved on `rev` iff it was revised, or was declared not to need adaptation, or the 3 years
have not run. -/
def pgfEffectiveAfterRevision (rev d : Date) (revised declaredUnneeded : Bool) : Bool :=
  revised || declaredUnneeded || decide (d ≤ unrevisedPgfEnd rev)

/-- Source: DL 16/2009 [corpo] art. 24 n.º 7 (vigor 2017-06-13). The declaration of no need to adapt may be
requested until the end of the 3-year period. -/
def declarationRequestTimely (rev request : Date) : Bool := decide (request ≤ unrevisedPgfEnd rev)

/-- Every timely request under n.º 7 is filed while the unadapted PGF still has effect. -/
theorem timely_request_while_effective (rev d : Date) (h : declarationRequestTimely rev d = true) :
    pgfEffectiveAfterRevision rev d false false = true := by
  simpa [pgfEffectiveAfterRevision, declarationRequestTimely] using h

/-! ## Art. 24-B — contra-ordenações -/

/-- Source: DL 16/2009 [corpo] art. 24-B n.º 1 a)–b) (vigor 2017-06-13). The two offences: breach of
art. 13 n.º 1 b) (private PGF) and of art. 17 n.º 1 (PEIF). -/
inductive Offence | noPrivatePgf | noPeif
  deriving DecidableEq, Repr

/-- A coima frame in cents. -/
structure Frame where
  lo : Nat
  hi : Nat
  deriving DecidableEq, Repr

/-- Source: DL 16/2009 [corpo] art. 24-B n.ºs 1–2 (vigor 2017-06-13). Coima frame in cents: 500–3 700 €
(natural), 2 500–44 000 € (legal person), same for both offences; negligence halves both limits. -/
def coimaFrame (_o : Offence) (legal negligent : Bool) : Frame :=
  let f : Frame := if legal then ⟨250000, 4400000⟩ else ⟨50000, 370000⟩
  if negligent then ⟨f.lo / 2, f.hi / 2⟩ else f

def Frame.allows (f : Frame) (c : Nat) : Prop := f.lo ≤ c ∧ c ≤ f.hi

/-- Source: DL 16/2009 [corpo] art. 24-B n.º 3 (vigor 2017-06-13). Attempt: the consummated (intentional)
frame, specially attenuated (`Law.Coimas.attenAllows`: both limits halved). -/
def attemptAllows (o : Offence) (legal : Bool) (c : Nat) : Prop :=
  let f := coimaFrame o legal false
  Law.Coimas.attenAllows f.lo f.hi c

theorem attempt_eq_negligence (o : Offence) (legal : Bool) (c : Nat) :
    attemptAllows o legal c ↔ (coimaFrame o legal true).allows c := by
  cases legal <;> simp [attemptAllows, coimaFrame, Frame.allows, Law.Coimas.attenAllows] <;> omega

/-- The natural- and legal-person frames overlap, intentional or negligent. -/
theorem frames_overlap (o : Offence) (neg : Bool) :
    (coimaFrame o true neg).lo ≤ (coimaFrame o false neg).hi := by
  cases o <;> cases neg <;> decide

/-! ## Art. 24-C — allocation of the coimas -/

/-- Source: DL 16/2009 [corpo] art. 24-C a)–c) (vigor 2017-06-13). Shares in percent: entity drawing up the
auto de notícia, ICNF, State. -/
def shares : Nat × Nat × Nat := (20, 20, 60)

/-- Shares of a coima of `c` cents, exact (units: cents × percent). -/
def allocate (c : Nat) : Nat × Nat × Nat := (c * shares.1, c * shares.2.1, c * shares.2.2)

theorem allocate_total (c : Nat) :
    (allocate c).1 + (allocate c).2.1 + (allocate c).2.2 = c * 100 := by
  simp [allocate, shares]; omega

end Law.Acts.DL_16_2009.P007
