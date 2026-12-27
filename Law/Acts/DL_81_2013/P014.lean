import Law.Common
import Law.Coimas.Ambiente
import Law.Prazos.Auxiliares

/-!
# DL 81/2013 (NREAP — regime do exercício da atividade pecuária), batch 014

## Articles formalized ([decreto])
41 (reexame: 7 years; PCIP 6-month window; 90-day notice of the vistoria; 60-day report),
43 (30-day communication; caducidade after ≥ 3 years of inactivity; reinício request between 1 and 3 years),
44 (medidas cautelares: ≤ 6 months; corrective deadline ≤ 30 days; seizure; destination of animals),
46 (contraordenações económicas: grave / leve classification; n.º 3 highest coima; n.º 4 negligence),
47 (sanções acessórias: ≤ 2 years for b)–f); restart authorisation; publicity for class 1),
51 n.º 2 (publicity of the art. 50 n.º 1 grave environmental offences above half the maximum),
53 (30-day payment; distribution of the fees, n.ºs 4–7; transfer by day 10 of the following month).
Triaged: 48 (competence).

## Modelling choices and readings
* Dates are `Law.Date`; "anos" are calendar anniversaries, computed with `Law.Prazos.addMonths`
  (CC art. 279 c)): the anniversary of 29 February in a common year is 28 February.
* Arts. 43 n.º 1, 44 n.º 3 and 53 n.º 1: consecutive days, and an end on a Sunday or holiday
  passes to the next working day (CC art. 279 e), `fimDoPrazo`). The transfer date of art. 53
  n.º 8 passes too (`passaFim`). A deadline of 8 or 15 days set under art. 44 n.º 3 is read as one
  or two weeks (CC art. 279 d)); the other reading counts the days to the letter.
* Art. 44 n.º 3: the seizure is only possible once the last day of the deadline has passed without
  compliance, seen from the day `hoje`; a compliance dated after `hoje` does not exist yet.
* Art. 41 n.º 4: the 60 days are a step of the reexame procedure and are counted in working days
  (CPA art. 87 c), `fimDiasUteis`). Other reading: consecutive days, with the end passed from a
  Sunday or holiday (for a communication of 14 January 2026, Monday 16 March instead of 9 April).
* Art. 41 n.º 3: the 90 days are an advance notice, in consecutive days that do not move.
* Art. 41 n.º 2: a reexame on the last day of validity of the licence is read as not preceding its
  end; the other reading, that the period ends at the close of that day, accepts it.
* Art. 41 n.º 1: the 7 years run from the latest of issue / last update of the licence or title (input).
  Art. 41 n.º 5 applies art. 21 "com as devidas adaptações": art. 21 n.º 2's 10-day notice is displaced by
  the special 90 days of n.º 3 (not modelled separately). Art. 41 n.º 4 says "o requerente"; read as the titular.
* Art. 43 n.º 4 applies only to classes 1 and 2 with inactivity "superior a um e inferior a três anos";
  n.º 2 (≥ 3 years) applies to all classes. Exactly one year: no request (`restartRegime`).
* Art. 44 n.º 4: "condições técnicas ou sanitárias", "fiel depositário adequado", approval for consumption are
  Bool inputs.
* Art. 46: the RJCE amounts are not restated (the article only classifies); n.º 3 is the max of the two
  maxima (parameters). Revoked alíneas e), f), g), j), k) are not modelled.
* Art. 51 n.º 2: "montante máximo da coima abstratamente aplicável" taken from Lei 50/2006 art. 22
  (`Law.Coimas.Ambiente.t15`, grave row, per person/culpa; art. 50 n.º 2 makes negligence punishable).
  Art. 51 cites Lei 50/2006 "alterada pela Lei n.º 89/2009"; read as a static reference the 2009 table
  (`t09`) applies. `pub51_static_wider` / `pub51_readings_differ`: the 2009 reading publishes strictly
  more (every 2009 maximum is lower). Interpretive note, not a finding.
* Art. 53 n.º 4: "entidades intervenientes" counted excluding the coordinating entity and the SI REAP
  manager (they get separate shares in a)). b) is read as: coordinating entity 50 %, DGAV 20 %, SI REAP 10 %
  (the floors), the remaining 20 % split equally among the other `k` entities (DGAV assumed among the
  interveners). Shares are milli-percent; equal splits are kept as (pool, count).
  Notes (not findings, policy design): the coordinating entity gets 90 / 65 / 40 % with 0 / 1 / 2 interveners
  under a) but at least 50 % with three or more under b) (`coord_share_nonmonotone`); a DGAV intervener gets
  25 % under a) but the 20 % floor under b). Under n.º 5 (PCIP) and b), the remainder is "rateado" among the
  other entities; if there are none the text names no recipient (`pcip_remainder_unassigned`).
* A window of some months before a date is counted back from that date (`Law.Prazos.mesesAntes`): it
  starts on the corresponding day, or at the end of a shorter month.

## Findings
* `art46_2c_unreachable`: art. 46 n.º 2 c) punishes «a ausência de comunicação da alteração do titular da
  atividade pecuária prevista no artigo 35.º», but art. 35 (start of class-1 activity) contains no such
  communication duty; its only communication duty is the start date (n.º 4). No article of the act imposes a
  duty to communicate a change of holder (art. 33 only registers a cession "a requerimento do interessado"
  during the procedures). The finding is the cross-reference to an article that has no such duty.
  Whether the offence then has no object depends on the reading: if c) is read as creating the duty
  itself, the reference is only a wrong address and the offence stands; art. 33 may also give it a
  partial object.

## Left out
Art. 43 n.º 5, art. 44 n.ºs 1 and 5, art. 47 n.º 1 criteria, art. 53 n.ºs 2–3 (organisational).
-/

namespace Law.Acts.DL_81_2013.P014

open Law
open Law.Prazos (addMonths calendario cpaEnd cpa_weekend_floor emFalta fimDiasUteis fimDoPrazo
    mesesAntes passaFim)

/-- Livestock activity classes (art. 3, not restated beyond the label). -/
inductive Cls | c1 | c2 | c3 deriving DecidableEq, Repr

/-! ## Art. 41 — Reexame -/

/-- Source: DL 81/2013 [decreto] art. 41 n.º 1 (vigor 1900-01-01). Classes 1 and 2 are due for global
reexame once 7 years have elapsed since the issue or last update of the licence/title (`base`). -/
def reexameDue (cls : Cls) (base today : Date) : Bool :=
  (cls == .c1 || cls == .c2) && decide (addMonths base 84 ≤ today)

/-- Source: DL 81/2013 [decreto] art. 41 n.º 2 (vigor 1900-01-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01), counted back. PCIP activities: the reexame must take place within the 6
months preceding the end of validity of the environmental licence (`laEnd`). -/
def pcipWindowOk (laEnd d : Date) : Bool :=
  decide (mesesAntes laEnd 6 ≤ d) && decide (d < laEnd)

/-- The window for a licence that ends on 31 August opens on 28 February. -/
example :
    pcipWindowOk ⟨2026, 8, 31⟩ ⟨2026, 2, 28⟩ = true ∧
    pcipWindowOk ⟨2026, 8, 31⟩ ⟨2026, 2, 27⟩ = false := by decide

/-- Source: DL 81/2013 [decreto] art. 41 n.º 3 (vigor 1900-01-01). The vistoria agenda is
communicated at least 90 consecutive days before the planned vistoria. -/
def vistoriaNoticeOk (commDay vistoriaDay : Date) : Bool :=
  decide (commDay.toDays + 90 ≤ vistoriaDay.toDays)

/-- Source: DL 81/2013 [decreto] art. 41 n.º 4 (vigor 1900-01-01). Last day for the holder's report
on modifications: 60 working days from the communication of n.º 3. -/
def reexameReportDeadline (commDay : Date) : Date := fimDiasUteis commDay 60

/-- The 60 working days of n.º 4 take at least 82 consecutive days, so they leave at most 8 of the
90 days of the minimum notice. `cpaEnd` gives the day number of `reexameReportDeadline`. -/
theorem report_takes_82_days (c : Date) :
    c.toDays + 82 ≤ cpaEnd calendario false c.toDays 60 := by
  have := cpa_weekend_floor calendario c.toDays 60 (by decide)
  omega

/-- A communication of 14 January 2026 for a vistoria 90 days later, on 14 April: the report is due
on 9 April, five days before it. -/
example :
    vistoriaNoticeOk ⟨2026, 1, 14⟩ ⟨2026, 4, 14⟩ = true ∧
    reexameReportDeadline ⟨2026, 1, 14⟩ = ⟨2026, 4, 9⟩ := by
  decide +kernel

/-- Class 3 activities are never subject to the periodic reexame of n.º 1. -/
theorem reexame_never_c3 (b t : Date) : reexameDue .c3 b t = false := rfl

/-! ## Art. 43 — Suspension, cessation, caducidade -/

/-- Source: DL 81/2013 [decreto] art. 43 n.º 1 (vigor 1900-01-01). Suspension/cessation must be
communicated by the holder within 30 days after the end of activity. -/
def suspensionCommOk (endDay commDay : Date) : Bool := decide (commDay ≤ fimDoPrazo endDay 30)

/-- An activity that ends on 6 February 2026: the 30th day is Sunday, 8 March, so Monday the 9th is
in time. -/
example :
    suspensionCommOk ⟨2026, 2, 6⟩ ⟨2026, 3, 9⟩ = true ∧
    suspensionCommOk ⟨2026, 2, 6⟩ ⟨2026, 3, 10⟩ = false := by
  decide +kernel

inductive Restart | free | request | newInstallation deriving DecidableEq, Repr

/-- Source: DL 81/2013 [decreto] art. 43 n.ºs 2–4 (vigor 1900-01-01). Inactivity ≥ 3 years: licence/title
lapses and restart follows the regime for new installations (n.ºs 2–3); classes 1/2 inactive more than one
and less than three years: a restart request under chapter II (n.º 4); otherwise nothing. -/
def restartRegime (cls : Cls) (inactiveSince today : Date) : Restart :=
  if addMonths inactiveSince 36 ≤ today then .newInstallation
  else if (cls == .c1 || cls == .c2) && decide (addMonths inactiveSince 12 < today) then .request
  else .free

/-- Caducidade is monotone in time: once lapsed, a later date is lapsed too. -/
theorem caducidade_mono (cls : Cls) (s t t' : Date) (h : t ≤ t')
    (hc : restartRegime cls s t = .newInstallation) : restartRegime cls s t' = .newInstallation := by
  unfold restartRegime at *
  by_cases h1 : addMonths s 36 ≤ t
  · have : addMonths s 36 ≤ t' := Nat.le_trans h1 h
    simp [this]
  · simp only [h1, if_false] at hc; split at hc <;> cases hc

/-- Inactive since 29 February 2024: the three years are complete on 28 February 2027. -/
example :
    restartRegime .c1 ⟨2024, 2, 29⟩ ⟨2027, 2, 27⟩ = .request ∧
    restartRegime .c1 ⟨2024, 2, 29⟩ ⟨2027, 2, 28⟩ = .newInstallation := by
  decide

/-- Class 3 never needs a restart request: before 3 years nothing, after 3 years a new procedure. -/
theorem c3_no_request (s t : Date) : restartRegime .c3 s t ≠ .request := by
  unfold restartRegime; split
  · simp
  · simp

/-! ## Art. 44 — Medidas cautelares -/

/-- Source: DL 81/2013 [decreto] art. 44 n.º 2 (vigor 1900-01-01). Suspension / preventive closure /
sealing may be ordered for at most 6 months. -/
def cautelarDurationOk (months : Nat) : Bool := decide (months ≤ 6)

/-- Source: DL 81/2013 [decreto] art. 44 n.º 3 (vigor 1900-01-01). The deadline for corrective measures
cannot exceed 30 days after notification; seizure of the animals and sealing may be ordered when the producer
fails to comply within the deadline set. -/
def correctiveDeadlineOk (days : Nat) : Bool := decide (days ≤ 30)

/-- Source: DL 81/2013 [decreto] art. 44 n.º 3 (vigor 1900-01-01). Seizure once the deadline set,
of at most 30 days from the notification, has passed without the measures being complied with. -/
def seizureAllowed (deadlineDays : Nat) (hoje : Date) (notifDay complianceDay : Option Date) :
    Bool :=
  correctiveDeadlineOk deadlineDays &&
    match notifDay with
    | some n => emFalta (fimDoPrazo n deadlineDays) hoje complianceDay
    | none => false

/-- Notified on 6 February 2026 with 30 days: compliance on Monday, 9 March, is in time, and without
it the animals may only be seized from the 10th. -/
example :
    seizureAllowed 30 ⟨2026, 3, 20⟩ (some ⟨2026, 2, 6⟩) (some ⟨2026, 3, 9⟩) = false ∧
    seizureAllowed 30 ⟨2026, 2, 6⟩ (some ⟨2026, 2, 6⟩) none = false ∧
    [9, 10].map (fun d => seizureAllowed 30 ⟨2026, 3, d⟩ (some ⟨2026, 2, 6⟩) none) =
      [false, true] := by
  decide +kernel

inductive AnimalFate | keep | slaughter | destroy deriving DecidableEq, Repr

/-- Source: DL 81/2013 [decreto] art. 44 n.º 4 (vigor 1900-01-01). Seized animals, when there are no
technical/sanitary conditions to keep them or no suitable depositary: slaughtered if approved for consumption
(sale value deposited), otherwise destroyed. -/
def animalFate (conditionsToKeep depositaryFound approvedForConsumption : Bool) : AnimalFate :=
  if conditionsToKeep && depositaryFound then .keep
  else if approvedForConsumption then .slaughter else .destroy

/-! ## Art. 46 — Contraordenações económicas -/

inductive EGrav | leve | grave deriving DecidableEq, Repr

/-- Conducts typified in art. 46 (in force alíneas only). -/
inductive Conduct
  | n1a | n1b | n1c | n1d | n1h | n1i | n1l | n1m | n1n
  | n2a | n2b | n2c | n2d | n2e
  deriving DecidableEq, Repr

/-- Source: DL 81/2013 [decreto] art. 46 n.ºs 1–2 (vigor 2021-07-28). Grave: n.º 1 a)–d), h), i), l)–n);
leve: n.º 2 a)–e); both punishable under the RJCE. -/
def classify : Conduct → EGrav
  | .n1a | .n1b | .n1c | .n1d | .n1h | .n1i | .n1l | .n1m | .n1n => .grave
  | .n2a | .n2b | .n2c | .n2d | .n2e => .leve

/-- Source: DL 81/2013 [decreto] art. 46 n.º 3 (vigor 2021-07-28). If the conduct is also an offence under
specific legislation, the agent is punished for the one with the higher coima (maxima as parameters, cents). -/
def appliedMax (rjceMax specificMax : Option Nat) : Option Nat :=
  match rjceMax, specificMax with
  | some a, some b => some (max a b)
  | some a, none => some a
  | none, b => b

/-- Source: DL 81/2013 [decreto] art. 46 n.º 4 (vigor 2021-07-28). Negligence is punishable (under the RJCE). -/
def negligencePunishable (_ : Conduct) : Bool := true

/-- Communication duties actually contained in art. 35 (start of class-1 activity): only n.º 4, the start
date within 5 days. Source: DL 81/2013 [decreto] art. 35 n.º 4 (vigor 1900-01-01). -/
inductive Art35Duty | startDateWithin5Days deriving DecidableEq, Repr

/-- The duty art. 46 n.º 2 c) refers to: communication of a change of holder "prevista no artigo 35.º". -/
def art46_2c_target : Art35Duty → Bool
  | .startDateWithin5Days => false   -- the start date is not a change of holder

/-- Literal reading of art. 46 n.º 2 c): committed iff some art. 35 duty to communicate a change of holder
was breached. -/
def commits46_2c (breached : Art35Duty → Bool) : Bool :=
  (breached .startDateWithin5Days && art46_2c_target .startDateWithin5Days)

/-- **Finding.** Read literally, art. 46 n.º 2 c) can never be committed: art. 35 has no change-of-holder
communication duty. Only the reference is shown; c) read as creating the duty itself is not
modelled. -/
theorem art46_2c_unreachable (b : Art35Duty → Bool) : commits46_2c b = false := by
  simp [commits46_2c, art46_2c_target]

/-! ## Art. 47 — Sanções acessórias -/

inductive Acc | a | b | c | d | e | f deriving DecidableEq, Repr

/-- Source: DL 81/2013 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Accessory sanctions b)–f) last at most
two years from the final decision; a) (forfeiture) has no duration. -/
def accMaxYears : Acc → Option Nat
  | .a => none
  | _ => some 2

/-- Source: DL 81/2013 [decreto] art. 47 n.º 2 (vigor 1900-01-01). Restart after an accessory sanction needs
express authorisation, which cannot be granted unless all requirements are met. -/
def restartAuthorisable (requirementsMet authorised : Bool) : Bool := requirementsMet && authorised

/-- Source: DL 81/2013 [decreto] art. 47 n.º 3 (vigor 1900-01-01). Sanctions a), c), e) applied to class 1
activities are publicised by the authority, at the offender's expense. -/
def accPublicised (cls : Cls) (s : Acc) : Bool :=
  cls == .c1 && (s == .a || s == .c || s == .e)

/-! ## Art. 51 — publicity of environmental grave offences -/

open Law.Coimas.Ambiente in
/-- Source: DL 81/2013 [decreto] art. 51 n.º 2 (vigor 1900-01-01). Conviction for a grave offence of art. 50
n.º 1 may be publicised when the concrete coima (cents) exceeds half the abstract maximum (Lei 50/2006
art. 22, current table `t15`). -/
def pub51 (w : Who) (c : Cul) (coima : Nat) : Bool := decide ((t15 .grave w c).hi < 2 * coima)

open Law.Coimas.Ambiente in
/-- Static-reference reading: the table as republished by Lei 89/2009 (`t09`). -/
def pub51static (w : Who) (c : Cul) (coima : Nat) : Bool := decide ((t09 .grave w c).hi < 2 * coima)

open Law.Coimas.Ambiente in
/-- Every coima publishable under the current table is publishable under the 2009 one. -/
theorem pub51_static_wider (w : Who) (c : Cul) (x : Nat) (h : pub51 w c x = true) :
    pub51static w c x = true := by
  have := reform2015_max_up .grave w c
  simp [pub51, pub51static] at *; omega

open Law.Coimas.Ambiente in
/-- The readings differ: 7 500 € for a negligent natural person lies within both grave frames, is
publishable under the 2009 table and not under the current one. -/
theorem pub51_readings_differ :
    (t09 .grave .sing .neg).lo ≤ 750000 ∧ 750000 ≤ (t09 .grave .sing .neg).hi ∧
    (t15 .grave .sing .neg).lo ≤ 750000 ∧ 750000 ≤ (t15 .grave .sing .neg).hi ∧
    pub51static .sing .neg 750000 = true ∧ pub51 .sing .neg 750000 = false := by decide

/-! ## Art. 53 — Payment and distribution of fees -/

/-- Source: DL 81/2013 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Fees and chargeable expenses are
paid within 30 days, by guia issued by the coordinating entity (date of issue → last day). -/
def feePaymentDeadline (guiaDay : Date) : Date := fimDoPrazo guiaDay 30

/-- Source: DL 81/2013 [decreto] art. 53 n.º 8 (vigor 1900-01-01). Transfers of the other entities'
shares are due by day 10 of the month following collection. -/
def transferDeadline (collected : Date) : Date :=
  passaFim (if collected.m = 12 then ⟨collected.y + 1, 1, 10⟩
    else ⟨collected.y, collected.m + 1, 10⟩)

/-- A guia of 6 February 2026 is payable until 9 March; the shares collected in April and May 2026
are due on 11 May and 11 June (10 May is a Sunday, 10 June a holiday). -/
example :
    feePaymentDeadline ⟨2026, 2, 6⟩ = ⟨2026, 3, 9⟩ ∧
    transferDeadline ⟨2026, 4, 15⟩ = ⟨2026, 5, 11⟩ ∧
    transferDeadline ⟨2026, 5, 15⟩ = ⟨2026, 6, 11⟩ := by
  decide +kernel

/-- Distribution in milli-percent (100 % = 100000). `othersPool` is split equally among `othersCount`. -/
structure Split where
  coord : Rate
  dgav : Rate
  sireap : Rate
  apa : Rate
  each25 : Rate        -- total paid to interveners at a fixed 25 % each (n.º 4 a))
  othersPool : Rate
  othersCount : Nat
  deriving DecidableEq, Repr

def Split.total (s : Split) : Rate := s.coord + s.dgav + s.sireap + s.apa + s.each25 + s.othersPool

/-- Source: DL 81/2013 [decreto] art. 53 n.º 4 a) (vigor 1900-01-01). Up to two intervening entities: 25 %
each, 10 % to the SI REAP manager, remainder to the coordinating entity (`n ≤ 2` interveners). -/
def split4a (n : Nat) : Split :=
  ⟨100000 - 10000 - 25000 * n, 0, 10000, 0, 25000 * n, 0, 0⟩

/-- Source: DL 81/2013 [decreto] art. 53 n.º 4 b) (vigor 1900-01-01). Three or more interveners: coordinating
entity, DGAV and SI REAP manager not below 50 %, 20 %, 10 %; the rest split equally among the `k` other
entities (floor allocation). -/
def split4b (k : Nat) : Split := ⟨50000, 20000, 10000, 0, 0, 20000, k⟩

/-- Source: DL 81/2013 [decreto] art. 53 n.º 5 (vigor 1900-01-01). Class 1 under PCIP: APA 40 %, coordinating
entity 25 %, SI REAP 10 %, remainder split equally among the `r` remaining interveners. -/
def split5 (r : Nat) : Split := ⟨25000, 0, 10000, 40000, 0, 25000, r⟩

inductive FeeRegime | n4 | n5 | n7 deriving DecidableEq, Repr

/-- Source: DL 81/2013 [decreto] art. 53 n.ºs 4–7 (vigor 1900-01-01). Which distribution rule applies:
classes 1/2 → n.º 4; class 1 under PCIP → n.º 5, unless the producer requested exclusion from PCIP, in which
case installation/vistoria fees follow n.º 4 (n.º 6); class 3 registration fees go wholly to the entity that
ran the procedure (n.º 7). -/
def feeRegime (cls : Cls) (pcip excludedFromPcip : Bool) : FeeRegime :=
  match cls with
  | .c3 => .n7
  | .c1 => if pcip && !excludedFromPcip then .n5 else .n4
  | .c2 => .n4

def split4 (n : Nat) : Split := if n ≤ 2 then split4a n else split4b (n - 1)

/-- Every distribution adds up to 100 %. -/
theorem split_totals (n r : Nat) (hn : n ≤ 2) :
    (split4a n).total = 100000 ∧ (split4b r).total = 100000 ∧ (split5 r).total = 100000 := by
  simp only [split4a, split4b, split5, Split.total]
  have : n = 0 ∨ n = 1 ∨ n = 2 := by omega
  rcases this with h | h | h <;> subst h <;> decide

/-- Under b) (reading: DGAV plus at least two others), each other entity gets at most 10 %, below DGAV's floor. -/
theorem split4b_others_le (k : Nat) (hk : 2 ≤ k) : (split4b k).othersPool ≤ 10000 * (k : Int) := by
  show (20000 : Int) ≤ 10000 * (k : Int); omega

/-- Note: the coordinating entity's share is 90 / 65 / 40 % for 0 / 1 / 2 interveners and jumps back to
50 % with three. -/
theorem coord_share_nonmonotone :
    (split4 0).coord = 90000 ∧ (split4 1).coord = 65000 ∧ (split4 2).coord = 40000 ∧
    (split4 3).coord = 50000 := by decide

/-- Note: under n.º 5 with no remaining interveners, 25 % is left without a named recipient. -/
theorem pcip_remainder_unassigned :
    (split5 0).othersCount = 0 ∧ (split5 0).othersPool = 25000 := by decide

/-- Every PCIP class-1 activity that requested exclusion is back under n.º 4 (n.º 6). -/
theorem excluded_uses_n4 (cls : Cls) (p : Bool) (h : cls ≠ .c3) : feeRegime cls p true = .n4 := by
  cases cls <;> cases p <;> simp_all [feeRegime]

end Law.Acts.DL_81_2013.P014
