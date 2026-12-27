import Law.Prazos.Auxiliares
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
* Lei 68/1993, arts. 12 n.º 1 and 19 (vigor 2017-08-22, revoked by Lei 75/2017): the act on the
  "baldios" that art. 20 n.º 3 means to cite (see the finding).

## Modelling choices and readings
* The act sets no rule for counting its periods. Those of arts. 8, 9, 21 and 22 belong to an
  administrative procedure and none passes six months, so they count in working days (Código do
  Procedimento Administrativo, art. 87 c)). The other reading counts consecutive days. The notice of
  5 days and the more than 30 days of the public discussion (art. 10) are an advance and a duration:
  they stay in consecutive days. The other reading counts them too in working days.
* Silence counts only once the last day has passed: on that day the opinion, the dissent or the
  decision may still come.
* Arts. 21 n.º 6 and 22 n.º 4, tacit approval: to the letter the plan is approved "uma vez
  decorrido o prazo de 30 dias […] caso não haja qualquer comunicação aos interessados"
  (`tacitApproval`). The general rule of the Código do Procedimento Administrativo, art. 130 n.º
  2, looks at the dispatch of the notice, "até ao primeiro dia útil seguinte ao termo do prazo da
  decisão": `tacitApprovalCpa130` is that reading. The suspension of art. 130 n.º 3 is not
  modelled.
* The periods in years use `Law.Prazos.addMonths`. Those for an act before a service (arts. 14 n.º
  1 and 24 n.os 3 and 7) pass from a Saturday, Sunday or holiday to the next working day (art. 87
  f) of the same Código). Those that measure how long a plan lasts (arts. 23 and 24 n.º 6) do not
  pass, and their last day still counts (Código Civil, art. 279 c)). So a request under art. 24
  n.º 7 may be in time when the plan has just ceased to have effect. Two other readings: arts. 14
  n.º 1 and 24 n.º 3 are duties of the administration itself, so their end does not pass; and the
  "termo do prazo" of art. 24 n.º 7 is the end of the effects, which does not pass either.
* Arts. 21–22 suspensions: each opinion suspends the appraisal period from the day after its request
  to the day it is issued, at most for the 15 working days of the opinion (after which it is deemed
  favourable, n.º 7 / n.º 6). Overlapping suspensions are not added: a day is suspended iff some
  opinion is pending on it, and the 30 days run on the remaining working days (`appraisalRun`).
* Art. 21 n.º 7 / art. 22 n.º 6: an opinion issued after its period is "não emitido no prazo" and
  is therefore taken as favourable whatever its content (literal reading, `late_unfavourable_is_favourable`).
* Art. 23 n.º 3 gives no start for the PEIF 10 years: the start date is an input.
* Art. 20 n.º 3 "maioria simples dos compartes presentes": both readings are encoded
  (`baldioMajorityPresent`, more than half of those present; `baldioMajorityCast`, more yes than no).
* Art. 24-C: shares are kept exact in cents × percent (no rounding rule in the text).
* Art. 20 n.º 3: Lei 68/1993, art. 12 n.º 1, uses the same formula, "maioria simples dos membros
  presentes", and does not decide between the two readings.
* Art. 9 n.º 3: a representative who agreed at the meeting binds the service, so a later dissent has
  no effect here (`art9NoObjection`). The other reading lets that service still object within the
  five days.
* Art. 21 n.º 8 / art. 22 n.º 7: the exemption is only for the mandatory opinions.
* The text still names ICNB, I. P. and the ARH. Their functions passed to ICNF, I. P. and to APA,
  I. P., so today the opinion of art. 21 n.º 3 comes from the body that approves the plan. The names
  of the text are kept.

## Findings
* Art. 20 n.º 3 cites an act with the wrong number: "assembleia geral, prevista no artigo 19.º da
  Lei n.º 63/98, de 4 de Setembro" (`baldios_act_misnumbered`). The act on the "baldios" of 4
  September is Lei n.º 68/93, and its art. 19 is the one on the meetings of the assembly. The DB has
  no Lei n.º 63/98.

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
* Art. 14 fixes a deadline (3 years) only for the PGF of n.º 1; private PGF (n.º 4), whose absence is a
  coima under art. 24-B n.º 1 a), get no deadline in these articles: the breach time is an input.
* Art. 24-B: the attempt frame (special attenuation) coincides with the negligence frame
  (`attempt_eq_negligence`).
* Minimal PROF timeline with silent entities (arts. 8 n.º 4 + 10 n.ºs 1–2): the public discussion
  cannot end before 5 + 31 days after the day that follows the 22 working days
  (`discussion_earliest_end`).

## Left out
Art. 8 n.º 6 (content of the final opinion); art. 9 n.º 1 (delegation of powers); art. 10 n.os 3 and
4 (content and results of the discussion); art. 20 n.º 2 (notice of the presentation); art. 24 n.os
4 and 5 (suspension of the PROF by portaria, and the new guidelines taken up in the PGF).
-/

namespace Law.Acts.DL_16_2009.P007

open Law Law.Prazos

/-- The last day of a period for an act before a service, passed from a Saturday, Sunday or holiday
to the next working day. Source: DL 4/2015 [anexo] art. 87 f) (vigor 1900-01-01). -/
def passaFimNoServico (fim : Date) : Date := Date.ofDays (roll calendario.opn fim.toDays)

/-! ## Day counting with suspensions (arts. 21 and 22) -/

/-- An opinion requested on `requested`, issued on `issued` (`none` = never), with content
`favourable`. -/
structure Opinion where
  requested : Date
  issued : Option Date
  favourable : Bool

/-- The day number `d` is suspended by the opinion: it comes after the request, within its `od`
working days, and the opinion was not issued before it. -/
def inSusp (od : Nat) (o : Opinion) (d : Nat) : Bool :=
  decide (o.requested.toDays < d) && dentroDeUteis calendario.biz o.requested.toDays od d &&
    o.issued.all fun e => decide (d ≤ e.toDays)

/-- A day is suspended iff some opinion is pending on it. -/
def suspended (od : Nat) (os : List Opinion) (d : Nat) : Bool := os.any fun o => inSusp od o d

/-- Working days of the appraisal period run after day `a` and up to day `b`. -/
def elapsed (od : Nat) (os : List Opinion) (a b : Nat) : Nat :=
  uteisEntre (fun d => calendario.biz d && !suspended od os d) a b

/-- On day `t` the `period` working days after the submission have already passed. -/
def appraisalRun (period od : Nat) (os : List Opinion) (submitted t : Date) : Bool :=
  decide (period ≤ elapsed od os submitted.toDays (t.toDays - 1))

/-- Tacit approval on day `t`: the period has passed and no decision was communicated within it. A
later communication does not undo it. -/
def tacitApproval (period od : Nat) (os : List Opinion) (submitted : Date)
    (communicated : Option Date) (t : Date) : Bool :=
  appraisalRun period od os submitted t &&
    communicated.all fun c => appraisalRun period od os submitted c

/-- Before day `t` there was a working day on which the period had already passed: the "primeiro dia
útil seguinte ao termo do prazo" is over. -/
def noticeDayRun (period od : Nat) (os : List Opinion) (submitted t : Date) : Bool :=
  decide (0 < uteisEntre (fun d => calendario.biz d &&
    decide (period ≤ elapsed od os submitted.toDays (d - 1))) submitted.toDays (t.toDays - 1))

/-- Source: DL 4/2015 [anexo] art. 130 n.º 2 (vigor 2023-02-11). Tacit approval on day `t` by the
general rule: the notice was not dispatched up to the first working day after the end of the
period. -/
def tacitApprovalCpa130 (period od : Nat) (os : List Opinion) (submitted : Date)
    (dispatched : Option Date) (t : Date) : Bool :=
  noticeDayRun period od os submitted t &&
    dispatched.all fun c => noticeDayRun period od os submitted c

/-- An opinion counts as favourable unless it was issued within its period with unfavourable
content: not issued (or issued late) means favourable. -/
def deemedFavourable (od : Nat) (o : Opinion) : Bool :=
  match o.issued with
  | some e => if dentroDeDiasUteis calendario.biz o.requested od e then o.favourable else true
  | none => true

theorem uteisEntre_add_one (p : Nat → Bool) (a n : Nat) :
    uteisEntre p a (a + (n + 1)) = uteisEntre p a (a + n) + if p (a + n + 1) then 1 else 0 := by
  unfold uteisEntre
  rw [Nat.add_sub_cancel_left, Nat.add_sub_cancel_left, List.range_succ, List.countP_append]
  simp [List.countP_cons, Nat.add_right_comm]

theorem uteisEntre_le (p : Nat → Bool) (a b : Nat) : uteisEntre p a b ≤ b - a := by
  unfold uteisEntre
  exact Nat.le_trans List.countP_le_length (by simp)

theorem uteisEntre_mono (p : Nat → Bool) (a : Nat) {b c : Nat} (h : b ≤ c) :
    uteisEntre p a b ≤ uteisEntre p a c :=
  (List.range_sublist.mpr (by omega)).countP_le

/-- One opinion suspends at most `od` working days. -/
theorem inSusp_count_le (od : Nat) (o : Opinion) (a n : Nat) :
    uteisEntre (fun d => calendario.biz d && inSusp od o d) a (a + n) ≤
      min od (uteisEntre calendario.biz o.requested.toDays (a + n)) := by
  induction n with
  | zero => simp [uteisEntre]
  | succ n ih =>
    rw [uteisEntre_add_one]
    split
    · rename_i h
      simp only [inSusp, dentroDeUteis, Bool.and_eq_true, decide_eq_true_eq,
        Nat.add_sub_cancel] at h
      obtain ⟨hb, ⟨hr, hlt⟩, -⟩ := h
      obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le (Nat.le_of_lt_succ hr)
      have hs := uteisEntre_add_one calendario.biz o.requested.toDays k
      rw [← Nat.add_assoc, ← hk, if_pos hb] at hs
      rw [← Nat.add_assoc, hs]
      omega
    · have := uteisEntre_mono calendario.biz o.requested.toDays (show a + n ≤ a + (n + 1) by omega)
      omega

theorem suspended_count_le (od : Nat) (os : List Opinion) (a n : Nat) :
    uteisEntre calendario.biz a (a + n) ≤ elapsed od os a (a + n) + od * os.length := by
  induction os with
  | nil => simp [elapsed, suspended]
  | cons o os ih =>
    have h := inSusp_count_le od o a n
    have key : elapsed od os a (a + n) ≤ elapsed od (o :: os) a (a + n) +
        uteisEntre (fun d => calendario.biz d && inSusp od o d) a (a + n) := by
      clear ih h
      unfold elapsed
      induction n with
      | zero => simp [uteisEntre]
      | succ n ih =>
        simp only [uteisEntre_add_one]
        cases calendario.biz (a + n + 1)
        all_goals cases h1 : inSusp od o (a + n + 1)
        all_goals cases h2 : suspended od os (a + n + 1)
        all_goals simp_all [suspended]
        all_goals omega
    rw [List.length_cons, Nat.mul_succ]
    omega

/-- Tacit approval never happens before `period` days have passed after the submission, whatever the
opinions. -/
theorem tacit_not_before (period od : Nat) (os : List Opinion) (s : Date) (c : Option Date)
    (t : Date) (hp : 0 < period) (h : tacitApproval period od os s c t = true) :
    s.toDays + period < t.toDays := by
  simp only [tacitApproval, appraisalRun, elapsed, Bool.and_eq_true, decide_eq_true_eq] at h
  have := uteisEntre_le (fun d => calendario.biz d && !suspended od os d) s.toDays (t.toDays - 1)
  omega

/-- Worst case: with `k` opinions and no communication, the plan is approved once `period + od * k`
working days have passed. -/
theorem tacit_by (period od : Nat) (os : List Opinion) (s t : Date) (hst : s.toDays < t.toDays)
    (ht : period + od * os.length ≤ uteisEntre calendario.biz s.toDays (t.toDays - 1)) :
    tacitApproval period od os s none t = true := by
  obtain ⟨n, hn⟩ := Nat.exists_eq_add_of_le (show s.toDays ≤ t.toDays - 1 by omega)
  have h := suspended_count_le od os s.toDays n
  rw [← hn] at h
  simp only [tacitApproval, appraisalRun, Option.all_none, Bool.and_true, decide_eq_true_eq]
  omega

/-- Literal reading of the "deemed favourable" rule: a late unfavourable opinion counts as favourable. -/
theorem late_unfavourable_is_favourable (od : Nat) (r e : Date)
    (h : dentroDeDiasUteis calendario.biz r od e = false) :
    deemedFavourable od ⟨r, some e, false⟩ = true := by
  simp [deemedFavourable, h]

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

/-- Source: DL 16/2009 [corpo] art. 8 n.º 4 (vigor 2017-06-13). Last day for the opinion of an
entity asked on day `r`. -/
def art8OpinionDeadline (r : Date) : Date := fimDiasUteis r art8OpinionDays

/-- Source: DL 16/2009 [corpo] art. 8 n.º 4 (vigor 2017-06-13). On day `t`, an entity asked on day `r`
is deemed not to oppose iff the 22 days have passed with no opinion issued within them. -/
def art8DeemedNoOpposition (r : Date) (issued : Option Date) (t : Date) : Bool :=
  emFalta (art8OpinionDeadline r) t issued

/-- Asked on 2 March 2026, the entity may answer until 1 April. -/
example : [1, 2].map (fun d => art8DeemedNoOpposition ⟨2026, 3, 2⟩ none ⟨2026, 4, d⟩) =
    [false, true] := by decide +kernel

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

/-- Source: DL 16/2009 [corpo] art. 9 n.º 3 (vigor 2017-06-13). Last day for the dissent, the result
being communicated on day `comm`. -/
def art9DissentDeadline (comm : Date) : Date := fimDiasUteis comm art9DissentDays

/-- Source: DL 16/2009 [corpo] art. 9 n.º 3 (vigor 2017-06-13). Whether a dissent made on day `x`
counts, the result being communicated on day `comm`: always only up to the deadline; under
`windowReading` only from `comm` on ("no prazo de cinco dias após a comunicação"). -/
def dissentCounts (windowReading : Bool) (comm x : Date) : Bool :=
  decide (x ≤ art9DissentDeadline comm) && (!windowReading || decide (comm ≤ x))

/-- Source: DL 16/2009 [corpo] art. 9 n.º 3 (vigor 2017-06-13). On day `hoje`, the represented
service is taken to have nothing to oppose: its representative agreed at the meeting (then it
agrees), or the five days have passed without a counting dissent. Covers both the silent and the
absent (regularly convened) representative. -/
def art9NoObjection (windowReading agreedAtMeeting : Bool) (comm : Date) (dissents : List Date)
    (hoje : Date) : Bool :=
  agreedAtMeeting || (decide (art9DissentDeadline comm < hoje) &&
    !(dissents.any (dissentCounts windowReading comm)))

/-- Result communicated on 2 March 2026: a silent representative may still dissent on 9 March. -/
example : [2, 9, 10].map (fun d =>
    art9NoObjection true false ⟨2026, 3, 2⟩ [] ⟨2026, 3, d⟩) = [false, false, true] := by
  decide +kernel

/-- A vote against at the meeting (on `m`, before the communication), not repeated afterwards:
"nada a opor" under the window reading, an objection under the deadline reading. -/
theorem art9_readings_differ (m comm hoje : Date) (h : m < comm)
    (hm : m ≤ art9DissentDeadline comm) (hh : art9DissentDeadline comm < hoje) :
    art9NoObjection true false comm [m] hoje = true ∧
    art9NoObjection false false comm [m] hoje = false := by
  have h' : ¬ comm ≤ m := Nat.not_le.mpr h
  simp [art9NoObjection, dissentCounts, h', hm, hh]

/-! ## Art. 10 — public discussion of the PROF -/

/-- Source: DL 16/2009 [corpo] art. 10 n.º 1 (vigor 2017-06-13). Notice published at least 5 days ahead. -/
def noticeAdvanceDays : Nat := 5

/-- Source: DL 16/2009 [corpo] art. 10 n.º 2 (vigor 2017-06-13). The discussion lasts "sempre superior a
30 dias". -/
def discussionMinExclusive : Nat := 30

/-- Source: DL 16/2009 [corpo] art. 10 n.º 1 (vigor 2017-06-13). Each opinion (arts. 8–9) is issued
by day `t`, or its period has passed. -/
def opinionSettled (issued : Option Date) (deadline t : Date) : Bool :=
  decide (deadline.toDays < t.toDays) || issued.any fun e => decide (e.toDays ≤ t.toDays)

/-- Source: DL 16/2009 [corpo] art. 10 n.ºs 1–2 (vigor 2017-06-13). A public discussion with notice on day
`notice`, starting on `start`, lasting `len` days, is regular iff the proposal is concluded, every opinion
`(issued, deadline)` is settled by the notice day, the notice precedes the start by at least 5 days and
`len > 30`. -/
def discussionValid (proposalConcluded : Bool) (ops : List (Option Date × Date))
    (notice start : Date) (len : Nat) : Bool :=
  proposalConcluded && ops.all (fun o => opinionSettled o.1 o.2 notice) &&
    decide (notice.toDays + noticeAdvanceDays ≤ start.toDays) &&
    decide (discussionMinExclusive < len)

/-- If an entity asked on day `r` stays silent, the notice comes only after its 22 working days, and
the discussion cannot end before 5 + 31 days more. -/
theorem discussion_earliest_end (c : Bool) (r notice start : Date) (len : Nat)
    (ops : List (Option Date × Date))
    (h : discussionValid c ((none, art8OpinionDeadline r) :: ops) notice start len = true) :
    (art8OpinionDeadline r).toDays + 1 + 5 + 31 ≤ start.toDays + len := by
  simp [discussionValid, opinionSettled, noticeAdvanceDays, discussionMinExclusive] at h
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

/-- Source: DL 16/2009 [corpo] art. 14 n.º 1 (vigor 2017-06-13). Deadline: three years from the
publication of the PROF, only for the territories of n.º 1 (none stated for the others). -/
def pgfDeadline (t : Territory) (profPublication : Date) : Option Date :=
  match t with
  | .publicManaged _ | .communityAssoc _ _ =>
    some (passaFimNoServico (addMonths profPublication (3 * 12)))
  | _ => none

/-- Three years from 3 January 2024 end on a Sunday, and pass to Monday. -/
example : pgfDeadline (.publicManaged .icnf) ⟨2024, 1, 3⟩ = some ⟨2027, 1, 4⟩ := by decide +kernel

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

/-- An act as a reference cites it: number, year, and month and day of its date. -/
structure ActRef where
  number : Nat
  year : Nat
  monthDay : Nat × Nat
  deriving DecidableEq, Repr

/-- Source: DL 16/2009 [corpo] art. 20 n.º 3 (vigor 2017-06-13). The act cited for the general
assembly. -/
def citedBaldiosAct : ActRef := ⟨63, 1998, (9, 4)⟩

/-- Source: Lei 68/1993 [corpo] art. 19 (vigor 2017-08-22, revoked). The act that rules the meetings
of the assembly of compartes. -/
def baldiosAct : ActRef := ⟨68, 1993, (9, 4)⟩

/-- **Finding.** The act cited has the day and month of the act on the baldios, and neither its
number nor its year. -/
theorem baldios_act_misnumbered :
    citedBaldiosAct.monthDay = baldiosAct.monthDay ∧
    citedBaldiosAct.number ≠ baldiosAct.number ∧ citedBaldiosAct.year ≠ baldiosAct.year := by
  decide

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

/-- Source: DL 16/2009 [corpo] art. 21 n.ºs 1, 2, 3, 5, 6 (vigor 2017-06-13). Tacit approval of the
PGF: 30 days, suspended while an opinion is pending (at most 15 days each), no communication. -/
def pgfTacitApproval (os : List Opinion) (submitted : Date) (communicated : Option Date)
    (t : Date) : Bool :=
  tacitApproval pgfAppraisalDays pgfOpinionDays os submitted communicated t

/-- Source: DL 16/2009 [corpo] art. 21 n.º 6 (vigor 2017-06-13). The same with the rule of CPA art.
130 n.º 2 on the notice. -/
def pgfTacitApprovalCpa130 (os : List Opinion) (submitted : Date) (dispatched : Option Date)
    (t : Date) : Bool :=
  tacitApprovalCpa130 pgfAppraisalDays pgfOpinionDays os submitted dispatched t

/-- Submitted on 2 March 2026 without opinions, the plan may still be decided on 14 April, and is
approved on the 15th; to the letter of n.º 6, a decision of that day comes too late
(`tacit_notice_readings_differ` has the other reading). With an opinion asked on 9 March and never
issued, the approval comes 15 working days later. -/
example :
    [14, 15].map (fun d => pgfTacitApproval [] ⟨2026, 3, 2⟩ none ⟨2026, 4, d⟩) = [false, true] ∧
    [14, 15].map (fun d => pgfTacitApproval [] ⟨2026, 3, 2⟩ (some ⟨2026, 4, d⟩) ⟨2026, 5, 4⟩) =
      [false, true] ∧
    [6, 7].map (fun d => pgfTacitApproval [⟨⟨2026, 3, 9⟩, none, true⟩] ⟨2026, 3, 2⟩ none
      ⟨2026, 5, d⟩) = [false, true] := by
  decide +kernel

/-- The two rules on the notice differ: for a plan submitted on 2 March 2026, a decision dispatched
on 15 April is late to the letter of art. 21 n.º 6 and in time under CPA art. 130 n.º 2. Under this
one the approval comes on the 16th, also when an opinion is asked on 14 April, the last day. -/
theorem tacit_notice_readings_differ :
    pgfTacitApproval [] ⟨2026, 3, 2⟩ (some ⟨2026, 4, 15⟩) ⟨2026, 5, 4⟩ = true ∧
    [15, 16].map (fun d => pgfTacitApprovalCpa130 [] ⟨2026, 3, 2⟩ (some ⟨2026, 4, d⟩)
      ⟨2026, 5, 4⟩) = [false, true] ∧
    [15, 16].map (fun d => pgfTacitApprovalCpa130 [⟨⟨2026, 4, 14⟩, none, true⟩] ⟨2026, 3, 2⟩ none
      ⟨2026, 4, d⟩) = [false, true] := by
  decide +kernel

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
def mandatoryPgfOpinionFee : Cents := 0

/-- With CCDR, ICNB and ARH consulted, a PGF with no communication is approved once 75 working days
have passed. -/
theorem pgf_three_opinions_by_75 (os : List Opinion) (h : os.length = 3) (s t : Date)
    (hst : s.toDays < t.toDays)
    (ht : 75 ≤ uteisEntre calendario.biz s.toDays (t.toDays - 1)) :
    pgfTacitApproval os s none t = true := by
  apply tacit_by _ _ _ _ _ hst
  simp only [pgfAppraisalDays, pgfOpinionDays, h]
  omega

theorem pgf_not_within_30 (os : List Opinion) (s : Date) (c : Option Date) (t : Date)
    (h : pgfTacitApproval os s c t = true) : s.toDays + 30 < t.toDays :=
  tacit_not_before _ _ _ _ _ _ (by decide) h

/-- Silence of ICNB: literal reading (actual opinion) does not dispense, deeming reading does. -/
theorem natura_readings_differ (r : Date) :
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
def peifTacitApproval (os : List Opinion) (submitted : Date) (communicated : Option Date)
    (t : Date) : Bool :=
  tacitApproval peifAppraisalDays peifOpinionDays os submitted communicated t

/-- Source: DL 16/2009 [corpo] art. 22 n.º 4 (vigor 2017-06-13). The same with the rule of CPA art.
130 n.º 2 on the notice. -/
def peifTacitApprovalCpa130 (os : List Opinion) (submitted : Date) (dispatched : Option Date)
    (t : Date) : Bool :=
  tacitApprovalCpa130 peifAppraisalDays peifOpinionDays os submitted dispatched t

/-- Source: DL 16/2009 [corpo] art. 22 n.º 6 (vigor 2017-06-13). Opinions not issued in time are favourable. -/
def peifOpinionFavourable (o : Opinion) : Bool := deemedFavourable peifOpinionDays o

/-- Source: DL 16/2009 [corpo] art. 22 n.º 7 (vigor 2017-06-13). No fees for the mandatory opinions. -/
def mandatoryPeifOpinionFee : Cents := 0

/-- PGF and PEIF run on the same clock, in both readings on the notice. -/
theorem peif_same_as_pgf : peifTacitApproval = pgfTacitApproval ∧
    peifTacitApprovalCpa130 = pgfTacitApprovalCpa130 := ⟨rfl, rfl⟩

/-! ## Art. 23 — vigency -/

/-- Source: DL 16/2009 [corpo] art. 23 n.º 1 (vigor 1900-01-01). Last day of a PROF, at the latest:
25 years from its publication. -/
def profMaxEnd (publication : Date) : Date := addMonths publication (25 * 12)

/-- Source: DL 16/2009 [corpo] art. 23 n.ºs 1–2 (vigor 1900-01-01). A PGF is in force while its PROF
is; the PROF cannot be in force after the last day of the 25 years. -/
def pgfInForce (profPublication d : Date) (profInForce : Bool) : Bool :=
  profInForce && decide (d ≤ profMaxEnd profPublication)

example : [11, 12].map (fun d => pgfInForce ⟨2019, 2, 11⟩ ⟨2044, 2, d⟩ true) = [true, false] := by
  decide

/-- Source: DL 16/2009 [corpo] art. 23 n.º 3 (vigor 1900-01-01). Last day of a PEIF, at the latest:
10 years from its (input) start. -/
def peifMaxEnd (start : Date) : Date := addMonths start (10 * 12)

/-! ## Art. 24 — alteration and revision -/

/-- Source: DL 16/2009 [corpo] art. 24 n.º 2 (vigor 2017-06-13). Members signing the portaria: forestry, plus
environment when classified areas are included. -/
def portariaSigners (classified : Bool) : List String :=
  if classified then ["florestas", "ambiente"] else ["florestas"]

/-- Source: DL 16/2009 [corpo] art. 24 n.º 3 (vigor 2017-06-13). Deadline for the alteration/revision of the
PROF: two years after the portaria. -/
def revisionDeadline (portaria : Date) : Date := passaFimNoServico (addMonths portaria (2 * 12))

/-- Two years from 2 January 2026 end on a Sunday, and pass to Monday. -/
example : revisionDeadline ⟨2026, 1, 2⟩ = ⟨2028, 1, 3⟩ := by decide +kernel

def revisionTimely (portaria approval : Date) : Bool := decide (approval ≤ revisionDeadline portaria)

/-- Source: DL 16/2009 [corpo] art. 24 n.º 6 (vigor 2017-06-13). Last day of the effects of a PGF
not revised: three years after the approval of the PROF alteration/revision. -/
def unrevisedPgfEnd (profRevision : Date) : Date := addMonths profRevision (3 * 12)

/-- Source: DL 16/2009 [corpo] art. 24 n.ºs 6–7 (vigor 2017-06-13). A PGF still has effect on day `d` after
a PROF revision approved on `rev` iff it was revised, or was declared not to need adaptation, or the 3 years
have not run. -/
def pgfEffectiveAfterRevision (rev d : Date) (revised declaredUnneeded : Bool) : Bool :=
  revised || declaredUnneeded || decide (d ≤ unrevisedPgfEnd rev)

/-- Source: DL 16/2009 [corpo] art. 24 n.º 7 (vigor 2017-06-13). The declaration of no need to adapt
may be requested until the end of the 3-year period, which passes to the next working day. -/
def declarationRequestTimely (rev request : Date) : Bool :=
  decide (request ≤ passaFimNoServico (unrevisedPgfEnd rev))

/-- Revision approved on 3 January 2024: the effects of the PGF end on Sunday, 3 January 2027, and
the declaration may still be requested on Monday, when the PGF has no effect. -/
example : declarationRequestTimely ⟨2024, 1, 3⟩ ⟨2027, 1, 4⟩ = true ∧
    declarationRequestTimely ⟨2024, 1, 3⟩ ⟨2027, 1, 5⟩ = false ∧
    [3, 4].map (fun d => pgfEffectiveAfterRevision ⟨2024, 1, 3⟩ ⟨2027, 1, d⟩ false false) =
      [true, false] := by
  decide +kernel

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
