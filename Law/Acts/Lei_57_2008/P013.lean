import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 57/2008 (Estatuto da Ordem dos Psicólogos Portugueses), batch 013

## Articles formalized
* [decreto] 6: entry into force 30 days after publication (DR 2008-09-04).
* [anexo] 11: rights of members of organs (unpaid leave up to the mandate, 24-day credit in half days,
  24 justified absences unpaid for non-executive members), 5-day notice to employers.
* 13: lists (100 subscribers, complete, acceptance), 60-day / 30-day deadlines, 40 % / 20 % gender rule,
  ineligibilities.
* 14: electoral rolls posted 45 days before, 15-day complaint window, 48-hour decision.
* 15: electoral commission (president + 2 per list), starting 24 hours after the lists.
* 16: 5-day verification, 3 working days to cure, automatic rejection.
* 17: ballots approved by the mesa, sent at least 10 working days before.
* 20: elections in the last quarter of the year before the quadrennium, same date, 90-day convocation.
* 21: 4-year mandates, no third consecutive mandate in the same functions, interim mandates, one office
  at a time (bastonário excepted via art. 32), incompatibilities.
* 23: complaint (3 days), decision (48 hours), appeal to the conselho jurisdicional (8 working days),
  convocation (8 days).
* 25: taking office within one month of the elections.
* 26: renunciation, suspension ≤ 6 months on grounds, communications, new elections when more than half
  of the seats cannot be filled (with art. 92 n.º 7 destitution, read locally).
* 29, 30: assembleia de representantes: ordinary / extraordinary meetings, 1/2 first-call quorum, 1/3
  deliberative quorum, March deadline, 15-day convocation.
* 34: direção: monthly meeting, quorum > 1/2, simple majority with casting vote (composition from art. 32,
  read locally).
* 37, 42: 10 years of practice for bastonário and president of the conselho jurisdicional.
* 40, 43: conselho jurisdicional 5–11 members, external members ≥ 1/3 and ≥ 2; majority, casting vote, no
  abstentions.
* 45-A, 45-B: conselho de supervisão 2 + 2 + 1 voting members, provedor without vote, president among the
  non-inscribed; 120-day A3ES opinion; destitution of the provedor.
* 51: annual report to AR and Government by 31 March.
* 52: hierarchical appeal (8 working days) against regional organs; contentious appeal only after internal
  appeals.
* 54: inscription titles a)–d), exhaustive refusal grounds (5 years after expulsion), occasional
  provision (art. 63 n.º 1), exceptional transitional title.

## Modelling choices and readings
* Calendar days are day numbers (`Date.toDays`); working days exclude Saturday, Sunday and a `holiday`
  parameter. "No prazo de k dias úteis a contar de s": the act on day `d > s` is timely iff fewer than `k`
  working days lie in `(s, d)`. "Até 10 dias úteis antes de e" (17 n.º 2): at least 10 working days in `[d, e)`.
* Hours (48 / 24) are kept as hour counts. "Um mês" (25) is one calendar month, clamped to the month end.
* 13 n.º 3 "com a antecedência de 60 dias" is read as a latest-day deadline (60 days before), like n.º 4.
* 21 n.º 2 "para as mesmas funções": the cap is per function; `art21_functions_chain` shows that four
  consecutive mandates in one organ in different functions are allowed by this reading, while reading Lei
  2/2013 art. 15 n.º 5 per organ would forbid them. Not claimed as a finding (the framework text is itself
  open to both readings).
* 26 n.º 5: "depois de todas as substituições" is read as the seats left vacant after the suplentes are used up.
* 34 n.º 3 "maioria simples dos membros presentes": more yes than no votes; ties go to the president's vote.
* Judgment facts (motivos fundamentados, circunstâncias, conflito de interesses manifesto, falta grave,
  equivalence of degrees) are `Bool` inputs.

## Notes (not findings)
* 26 n.º 4 excepts the bastonário's renunciation "do disposto nos n.os 2 e 3", but n.º 2 concerns suspension,
  not renunciation; the slip changes nothing (n.º 4 itself says to whom the renunciation goes).
* 29 n.º 3 lets the assembly start "com a presença de qualquer número de membros", but n.º 4 still requires
  1/3 to deliberate (`art29_second_call_may_not_deliberate`); the first-call quorum implies the deliberative one.
* 20 n.º 1 + 25: an election held in October or November must lead to taking office before the 1 January
  that starts the quadrennium (`posse_before_quadrennium`); every deadline falls by 31 January
  (`posse_deadline_le_jan31`). Whether mandates run from the posse or from the quadrennium is not stated.
* 23 gives the conselho jurisdicional a convocation deadline but no decision deadline, so an appeal can
  still be pending when art. 25 requires the elected organs to take office; nothing suspends the posse.
* 37 and 42 (10 years) are within the caps of Lei 2/2013 art. 16 n.º 2 under both readings of "presidente"
  (`op_seniority_ok`); 13 n.º 6 b) repeats 16 n.º 4 of that law; 13 n.º 5 repeats its 15 n.º 13.
* 45-A n.º 1 (2/2/1) is the 40/40/20 split of Lei 2/2013 art. 15-A n.º 3 for 5 members (`supervision_split`).

## Findings
None.

## Left out
45-B a), c)–f), h)–j) (competences with no decidable condition); 29 n.º 6 beyond its link to 51 n.º 1;
the legal effects of the labour leave (labour legislation); the contents of art. 63 n.º 1.
-/

namespace Law.Acts.Lei_57_2008.P013

open Law
open Law.Profissoes.Ordens

/-! ## Calendar helpers -/

/-- Working day: Monday–Friday (`Date.weekday` convention on day numbers) and not a holiday. -/
def isWorkday (holiday : Nat → Bool) (n : Nat) : Bool := decide ((n + 2) % 7 < 5) && !holiday n

/-- Number of working days in the half-open interval `(a, b]`. -/
def workdaysIn (holiday : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter (fun i => isWorkday holiday (a + 1 + i))).length

/-- An act on day `d` is within `k` working days counted from `s`. -/
def withinWorkdays (holiday : Nat → Bool) (s k d : Nat) : Bool :=
  decide (s < d) && decide (workdaysIn holiday s (d - 1) < k)

/-- Day `d` is at least `k` working days before `e` (working days in `[d, e)`). -/
def workdaysBefore (holiday : Nat → Bool) (k d e : Nat) : Bool :=
  decide (d < e) && decide (k ≤ workdaysIn holiday (d - 1) (e - 1))

/-- One calendar month later, clamped to the last day of the month. -/
def addOneMonth (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, t.d⟩
  else ⟨t.y, t.m + 1, min t.d (Date.daysInMonth t.y (t.m + 1))⟩

/-! ## [decreto] Article 6 -/

/-- Publication of Lei 57/2008 (DR n.º 171/2008, Série I, 2008-09-04, as shown in the DB header). -/
def publication : Date := ⟨2008, 9, 4⟩

/-- Source: Lei 57/2008 [decreto] art. 6 (vigor 1900-01-01). Entry into force 30 days after publication
(counted from the day after publication). -/
def entryIntoForce : Date := publication.addDays 30

example : entryIntoForce = ⟨2008, 10, 4⟩ := by decide +kernel

/-! ## Article 11 -/

/-- Source: Lei 57/2008 [anexo] art. 11 n.º 1 (vigor 1900-01-01). Executive-organ members who are employees:
unpaid leave of at most the mandate (months) and a credit of 24 working days a year, used in half days
(48 half-day units), counting as effective service. -/
def maxLeaveMonths (mandateMonths : Nat) : Nat := mandateMonths
def creditHalfDaysPerYear : Nat := 2 * 24

/-- Source: Lei 57/2008 [anexo] art. 11 n.º 1 b) (vigor 1900-01-01). A use pattern (half days used this
year) is within the credit. -/
def creditOk (employee executive : Bool) (halfDaysUsed : Nat) : Bool :=
  employee && executive && decide (halfDaysUsed ≤ creditHalfDaysPerYear)

/-- Source: Lei 57/2008 [anexo] art. 11 n.º 2 (vigor 1900-01-01). Non-executive members: 24 justified
absences, effective service except for pay. Returns (justified, paid). -/
def absenceStatus (executive : Bool) (absencesSoFar : Nat) : Bool × Bool :=
  if executive then (false, false) else (decide (absencesSoFar ≤ 24), false)

/-- Source: Lei 57/2008 [anexo] art. 11 n.ºs 3 e 4 (vigor 1900-01-01). The Ordem's notice to the employer:
at least five days ahead, or (extraordinary meetings/activities) as soon as they are convened. -/
def noticeOk (extraordinary : Bool) (convened noticeDay activityDay : Nat) : Bool :=
  if extraordinary then decide (noticeDay ≤ convened)
  else decide (noticeDay + 5 ≤ activityDay)

/-! ## Article 13 -/

/-- Source: Lei 57/2008 [anexo] art. 13 n.º 6 (vigor 1900-01-01). Ineligibility: public-service management
functions; organs of trade unions or employers' associations of the sector; senior management in higher
education establishments of psychology or equivalent. -/
def ineligible (publicManager unionOrEmployerOrgan higherEdDirector : Bool) : Bool :=
  publicManager || unionOrEmployerOrgan || higherEdDirector

/-- Source: Lei 57/2008 [anexo] art. 13 n.º 5 (vigor 1900-01-01). Each sex at least 40 % of the list
(`n` names, `w` women), unless the less-represented sex is below 20 % of the electorate (`e` electors,
`emin` of the less represented sex). -/
def genderRule (n w e emin : Nat) : Prop :=
  (100 * emin < 20 * e) ∨ genderOk n w

/-- Source: Lei 57/2008 [anexo] art. 13 n.ºs 2, 3 e 4 (vigor 1900-01-01). A list is admissible: ≥ 100
membros efetivos subscribe it, it names all candidates (with suplentes) and carries the acceptance, and it is
lodged ≥ 60 days before the election (≥ 30 days when the mandate ceased early). Day numbers. -/
def listAdmissible (subscribers : Nat) (complete accepted earlyCessation : Bool) (lodged election : Nat) :
    Bool :=
  decide (100 ≤ subscribers) && complete && accepted &&
    decide (lodged + (if earlyCessation then 30 else 60) ≤ election)

/-- Source: Lei 57/2008 [anexo] art. 13 n.ºs 5 e 6 (vigor 1900-01-01). A list is valid as to its candidates:
gender rule met and no ineligible candidate. -/
def listCandidatesOk (n w e emin : Nat) (anyIneligible : Bool) : Prop :=
  genderRule n w e emin ∧ anyIneligible = false

/-- When the electorate itself is below 20 % for one sex, even a single-sex list complies. -/
theorem gender_exception_disables (n e emin : Nat) (h : 100 * emin < 20 * e) : genderRule n 0 e emin :=
  Or.inl h

/-- Outside the exception, a list of 3 names can never comply (reusing `gender_feasible_iff`). -/
theorem gender_three_names_fail (w e emin : Nat) (h : ¬ 100 * emin < 20 * e) : ¬ genderRule 3 w e emin := by
  intro hg
  rcases hg with h1 | h1
  · exact h h1
  · have : genderFeasible 3 := ⟨w, h1⟩
    rw [gender_feasible_iff] at this; exact this.2 rfl

/-! ## Article 14 -/

/-- Source: Lei 57/2008 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Rolls posted at the national seat 45 days
before the electoral assembly. -/
def rollsPostingDay (election : Nat) : Nat := election - 45

/-- Source: Lei 57/2008 [anexo] art. 14 n.º 2 (vigor 1900-01-01). A complaint about the rolls is timely within
the 15 days following the posting. -/
def rollsComplaintTimely (posted filed : Nat) : Bool := decide (posted < filed) && decide (filed ≤ posted + 15)

/-- Source: Lei 57/2008 [anexo] art. 14 n.º 2 (vigor 1900-01-01). The mesa decides within 48 hours (hours). -/
def rollsDecisionDeadlineHour (filedHour : Nat) : Nat := filedHour + 48

/-- The last timely complaint falls 30 days before the election. -/
theorem rolls_complaint_window (e f : Nat) (he : 45 ≤ e) (h : rollsComplaintTimely (rollsPostingDay e) f = true) :
    f + 30 ≤ e := by
  simp [rollsComplaintTimely, rollsPostingDay] at h <;> omega

/-! ## Article 15 -/

/-- Source: Lei 57/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). Commission: president of the mesa of the
assembleia de representantes plus two representatives of each competing list. -/
def commissionSize (lists : Nat) : Nat := 1 + 2 * lists

/-- Source: Lei 57/2008 [anexo] art. 15 n.º 1 (vigor 1900-01-01). It starts 24 hours after the lists are
presented (hours). -/
def commissionStartHour (presentedHour : Nat) : Nat := presentedHour + 24

/-- Source: Lei 57/2008 [anexo] art. 15 n.º 2 (vigor 1900-01-01). A list's representatives must be named with the
candidature. -/
def representativesOk (namedWithList : Bool) (count : Nat) : Bool := namedWithList && count == 2

/-- The commission is always odd-sized, so all its members voting cannot tie. -/
theorem commission_odd (l : Nat) : commissionSize l % 2 = 1 := by unfold commissionSize; omega

/-! ## Article 16 -/

/-- Source: Lei 57/2008 [anexo] art. 16 n.º 1 (vigor 1900-01-01). Verification within five days after the
deadline for lodging lists. -/
def verificationDeadline (listsClose : Nat) : Nat := listsClose + 5

/-- Source: Lei 57/2008 [anexo] art. 16 n.ºs 2 e 3 (vigor 1900-01-01). Status of a list with an irregularity
returned on day `r`: cured on day `c` within three working days, else automatically rejected. -/
def listAccepted (holiday : Nat → Bool) (irregular : Bool) (returned : Nat) (cured : Option Nat) : Bool :=
  !irregular || match cured with
    | some c => withinWorkdays holiday returned 3 c
    | none => false

/-! ## Article 17 -/

/-- Source: Lei 57/2008 [anexo] art. 17 (vigor 1900-01-01). Ballots are valid if approved in advance by the
mesa and sent (with the lists) to all members of the electoral assembly at least 10 working days before. -/
def ballotsOk (holiday : Nat → Bool) (approvedByMesa : Bool) (sent election : Nat) : Bool :=
  approvedByMesa && workdaysBefore holiday 10 sent election

/-! ## Article 20 -/

/-- Source: Lei 57/2008 [anexo] art. 20 n.ºs 1 e 2 (vigor 1900-01-01). The election date lies in the last
quarter of the year before the quadrennium starting in year `q`; all organs vote on the same date. -/
def electionDateOk (q : Nat) (d : Date) (organDates : List Date) : Prop :=
  d.y + 1 = q ∧ 10 ≤ d.m ∧ d.m ≤ 12 ∧ ∀ x ∈ organDates, x = d

/-- Source: Lei 57/2008 [anexo] art. 20 n.ºs 3 e 4 (vigor 1900-01-01). Convocation by the president of the mesa
of the assembleia de representantes, at least 90 days before. -/
def convocationOk (byPresidentMesa : Bool) (conv election : Date) : Bool :=
  byPresidentMesa && decide (conv.toDays + 90 ≤ election.toDays)

/-! ## Article 21 -/

/-- Source: Lei 57/2008 [anexo] art. 21 n.ºs 1 e 2 (vigor 1900-01-01). Consecutive mandates of one person in the
same functions (durations in months): each at most 48 (interim mandates, n.º 3, are shorter), and no third. -/
def art21SameFunctionsOk (c : List Nat) : Prop := c.length ≤ 2 ∧ ∀ d ∈ c, d ≤ 48

/-- Per function, art. 21 n.ºs 1–2 coincide with the Lei 2/2013 art. 15 n.º 5 model of `Ordens`. -/
theorem art21_eq_lapp (c : List Nat) : art21SameFunctionsOk c ↔ lappMandateOk c := Iff.rfl

/-- Source: Lei 57/2008 [anexo] art. 21 n.º 2 (vigor 1900-01-01). A run of consecutive mandates in one organ,
each tagged with the function held: the cap applies to each function separately. -/
def art21RunOk (run : List (Nat × Nat)) : Prop :=
  ∀ f, art21SameFunctionsOk ((run.filter (fun p => p.1 == f)).map Prod.snd)

/-- Reading note: two mandates as vogal then two as vice-president (16 years in the same organ) satisfy the
per-function rule, while the per-organ reading of Lei 2/2013 art. 15 n.º 5 would reject the run. -/
theorem art21_functions_chain :
    art21RunOk [(0, 48), (0, 48), (1, 48), (1, 48)] ∧ ¬ lappMandateOk [48, 48, 48, 48] := by
  constructor
  · intro f
    unfold art21SameFunctionsOk
    by_cases h0 : f = 0
    · subst h0; decide
    · by_cases h1 : f = 1
      · subst h1; decide
      · have a : ((0 : Nat) == f) = false := by simp; omega
        have b : ((1 : Nat) == f) = false := by simp; omega
        simp [List.filter, a, b]
  · intro h; have := h.1; simp at this

/-- Source: Lei 57/2008 [anexo] art. 21 n.º 3 (vigor 1900-01-01). An interim mandate ends with the mandates of the
other organs (end date of the running term). -/
def interimEnd (runningTermEnd : Date) : Date := runningTermEnd

/-- Source: Lei 57/2008 [anexo] art. 32 (vigor 2015-10-07). Direção: president (the bastonário), two
vice-presidents and an even number of vogais, at least six. -/
def direcaoSizeOk (vogais : Nat) : Bool := decide (6 ≤ vogais) && vogais % 2 == 0
def direcaoSize (vogais : Nat) : Nat := 1 + 2 + vogais

/-- Source: Lei 57/2008 [anexo] art. 21 n.ºs 4 e 5 (vigor 1900-01-01). A person may hold the offices listed
(`offices` = number of statutory offices) only if at most one — the bastonário's ex-officio presidency of the
direção (art. 32) is not counted — and no incompatible function (public-service management, union / employers'
organ of the sector, senior higher-education management, or another manifest conflict of interest). -/
def holdingOk (offices : Nat) (bastonarioAsDirecaoPresident : Bool)
    (publicManager unionOrEmployerOrgan higherEdDirector manifestConflict : Bool) : Bool :=
  decide ((if bastonarioAsDirecaoPresident then offices - 1 else offices) ≤ 1) &&
    !(publicManager || unionOrEmployerOrgan || higherEdDirector || manifestConflict)

/-! ## Article 23 -/

/-- Source: Lei 57/2008 [anexo] art. 23 n.º 1 (vigor 1900-01-01). Complaint to the mesa within three days after
the close of the vote. -/
def electionComplaintTimely (closed filed : Nat) : Bool := decide (filed ≤ closed + 3)

/-- Source: Lei 57/2008 [anexo] art. 23 n.º 2 (vigor 1900-01-01). The mesa decides within 48 hours (hours). -/
def complaintDecisionDeadlineHour (filedHour : Nat) : Nat := filedHour + 48

/-- Source: Lei 57/2008 [anexo] art. 23 n.ºs 3 e 4 (vigor 1900-01-01). Appeal to the conselho jurisdicional
within eight working days from knowledge of the mesa's decision; the council is convened within eight days. -/
def appealTimely (holiday : Nat → Bool) (knowledge filed : Nat) : Bool :=
  withinWorkdays holiday knowledge 8 filed
def cjConvocationDeadline (appealFiled : Nat) : Nat := appealFiled + 8

/-! ## Article 25 -/

/-- Source: Lei 57/2008 [anexo] art. 25 (vigor 1900-01-01). All elected organs take office within one month of
the election date. -/
def posseDeadline (election : Date) : Date := addOneMonth election

/-- Every lawful election date (art. 20 n.º 1) gives a posse deadline no later than 31 January of the first
year of the quadrennium. -/
theorem posse_deadline_le_jan31 (q : Nat) (d : Date) (l : List Date) (h : electionDateOk q d l)
    (hv : d.valid = true) : (posseDeadline d).key ≤ (Date.mk q 1 31).key := by
  obtain ⟨hy, h1, h2, _⟩ := h
  simp [Date.valid] at hv
  have hm : d.m = 10 ∨ d.m = 11 ∨ d.m = 12 := by omega
  rcases hm with hm | hm | hm <;>
    simp [posseDeadline, addOneMonth, hm, Date.key, Date.daysInMonth] at hv ⊢ <;> omega

/-- Note: an election in October or November forces taking office before 1 January of the quadrennium. -/
theorem posse_before_quadrennium (q : Nat) (d : Date) (l : List Date) (h : electionDateOk q d l)
    (hm : d.m ≤ 11) (hv : d.valid = true) : (posseDeadline d).key < (Date.mk q 1 1).key := by
  obtain ⟨hy, h1, _, _⟩ := h
  simp [Date.valid] at hv
  have hm' : d.m = 10 ∨ d.m = 11 := by omega
  rcases hm' with hm' | hm' <;>
    simp [posseDeadline, addOneMonth, hm', Date.key, Date.daysInMonth] at hv ⊢ <;> omega

/-! ## Article 26 -/

/-- Source: Lei 57/2008 [anexo] art. 26 n.º 2 (vigor 2015-10-07). Temporary suspension on duly reasoned grounds,
requested from the organ's president, for at most six months. -/
def suspensionOk (reasoned : Bool) (months : Nat) : Bool := reasoned && decide (months ≤ 6)

/-- Addressees of a renunciation / suspension notice. -/
inductive Addressee | organPresident | presidentMesaAR
  deriving DecidableEq, Repr

/-- Source: Lei 57/2008 [anexo] art. 26 n.ºs 3 e 4 (vigor 2015-10-07). Who must be told: the organ's president and
the president of the mesa of the assembleia de representantes; the bastonário's renunciation only the latter. -/
def addressees (bastonarioRenouncing : Bool) : List Addressee :=
  if bastonarioRenouncing then [.presidentMesaAR] else [.organPresident, .presidentMesaAR]

/-- Source: Lei 57/2008 [anexo] art. 92 n.ºs 1 e 7 (vigor 2015-10-07). Disciplinary sanctions in increasing
order; a sanction more serious than repreensão registada immediately removes an office-holder. -/
inductive Sanction | advertencia | pratica | repreensao | suspensao | expulsao
  deriving DecidableEq, Repr

def Sanction.rank : Sanction → Nat
  | .advertencia => 0 | .pratica => 1 | .repreensao => 2 | .suspensao => 3 | .expulsao => 4

def removesFromOffice (s : Sanction) : Bool := decide (s.rank > Sanction.rank .repreensao)

/-- Source: Lei 57/2008 [anexo] art. 26 n.º 5 (vigor 2015-10-07). New elections for an organ of `seats` elected
members are required when renunciations and art. 92 n.º 7 removals leave more than half of the seats vacant once
all `suplentes` have been used. -/
def newElectionsRequired (seats suplentes renounced removed : Nat) : Bool :=
  decide (2 * (renounced + removed - suplentes) > seats)

theorem suspension_removes (_ : Unit) :
    removesFromOffice .suspensao = true ∧ removesFromOffice .repreensao = false := by decide

/-- Suplentes absorb departures one for one: with `s` suplentes, `s` more departures never change the outcome. -/
theorem suplentes_shift (n s r m : Nat) :
    newElectionsRequired n s (r + s) m = newElectionsRequired n 0 r m := by
  simp [newElectionsRequired]; omega

/-! ## Articles 29 and 30 -/

/-- Source: Lei 57/2008 [anexo] art. 29 n.º 2 (vigor 1900-01-01). An extraordinary meeting is convened by the
president, on his own initiative or at the request of the direção, a regional direção or at least one third of
the `n` members. -/
def extraordinaryTrigger (ownInitiative direcao regional : Bool) (n requesters : Nat) : Bool :=
  ownInitiative || direcao || regional || decide (3 * requesters ≥ n)

/-- Source: Lei 57/2008 [anexo] art. 29 n.ºs 3 e 4 (vigor 1900-01-01). The assembly starts at the scheduled hour
with at least half of the `n` members present, otherwise half an hour later with any number (`minutesLate`); it
deliberates only with at least one third present. Returns (may start, may deliberate). -/
def arStatus (n present minutesLate : Nat) : Bool × Bool :=
  (decide (2 * present ≥ n) || decide (30 ≤ minutesLate), decide (3 * present ≥ n))

theorem art29_first_call_implies_deliberation (n p : Nat) (h : (arStatus n p 0).1 = true) :
    (arStatus n p 0).2 = true := by
  simp [arStatus] at *; omega

theorem art29_second_call_may_not_deliberate :
    (arStatus 60 10 30).1 = true ∧ (arStatus 60 10 30).2 = false := by decide

/-- Source: Lei 57/2008 [anexo] art. 29 n.º 5 (vigor 1900-01-01). The accounts assembly for exercise `y` meets by
the end of March of `y + 1`. -/
def accountsAssemblyOk (y : Nat) (d : Date) : Bool := decide (d.key ≤ (Date.mk (y + 1) 3 31).key)

/-- Source: Lei 57/2008 [anexo] art. 51 n.º 1 (vigor 1900-01-01). The annual report reaches the Assembleia da
República and the Government by 31 March of each year. -/
def annualReportOk (y : Nat) (d : Date) : Bool := decide (d.y = y) && decide (d.key ≤ (Date.mk y 3 31).key)

/-- Source: Lei 57/2008 [anexo] art. 29 n.º 6 (vigor 1900-01-01). The assembly on the activity report must meet on
a date that allows the art. 51 n.º 1 deadline: no later than the report's delivery date. -/
def activityAssemblyOk (y : Nat) (assembly delivery : Date) : Bool :=
  annualReportOk y delivery && decide (assembly.key ≤ delivery.key)

theorem activity_assembly_by_march (y : Nat) (a d : Date) (h : activityAssemblyOk y a d = true) :
    a.key ≤ (Date.mk y 3 31).key := by
  simp [activityAssemblyOk, annualReportOk, Date.key] at *; omega

/-- Source: Lei 57/2008 [anexo] art. 30 (vigor 2015-10-07). Convocation by the president, by post or e-mail to
each member, at least 15 days before, stating agenda, time and place. -/
def arConvocationOk (byPresident toEach statesAgendaTimePlace : Bool) (sent meeting : Nat) : Bool :=
  byPresident && toEach && statesAgendaTimePlace && decide (sent + 15 ≤ meeting)

/-! ## Article 34 -/

/-- Source: Lei 57/2008 [anexo] art. 34 n.ºs 2 e 3 (vigor 2015-10-07). Direção decision: valid only with more
than half of the `n` members present; adopted by simple majority of those present, the president's vote
deciding a tie. -/
def direcaoAdopts (n present yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (2 * present > n) && decide (yes + no ≤ present) &&
    (decide (yes > no) || (decide (yes = no) && presidentYes))

/-- Source: Lei 57/2008 [anexo] art. 34 n.º 1 (vigor 2015-10-07). Ordinary meetings: one per month. -/
def ordinaryMeetingsOk (meetingsInMonth : Nat) : Bool := decide (1 ≤ meetingsInMonth)

/-- With the art. 32 composition the direção is odd-sized (≥ 9), so if everyone attends and nobody abstains the
casting vote is never used. -/
theorem direcao_full_no_tie (v yes no : Nat) (hv : direcaoSizeOk v = true)
    (h : yes + no = direcaoSize v) : yes ≠ no ∧ 9 ≤ direcaoSize v := by
  simp [direcaoSizeOk, direcaoSize] at *; omega

/-! ## Articles 37 and 42 (with Lei 2/2013 art. 16 n.º 2) -/

/-- Source: Lei 57/2008 [anexo] art. 37 (vigor 2015-10-07) (bastonário, 10 years) and art. 42 (vigor 2015-10-07)
(president of the conselho jurisdicional, the disciplinary organ, 10 years). Minimum years of practice. -/
def opReq : Office → Nat
  | .bastonario => 10
  | .disciplinary => 10
  | _ => 0

/-- Source: Lei 57/2008 [anexo] art. 37 (vigor 2015-10-07). Candidate for bastonário: membro efetivo with at least
10 years of practice. -/
def bastonarioEligible (efetivo : Bool) (years : Nat) : Bool := efetivo && decide (opReq .bastonario ≤ years)

/-- Source: Lei 57/2008 [anexo] art. 42 (vigor 2015-10-07). Candidate for president of the conselho jurisdicional:
membro efetivo with at least 10 years of practice. -/
def cjPresidentEligible (efetivo : Bool) (years : Nat) : Bool :=
  efetivo && decide (opReq .disciplinary ≤ years)

/-- Both requirements respect Lei 2/2013 art. 16 n.º 2 under either reading of "presidente". -/
theorem op_seniority_ok (r : Bool) : violations opReq r = [] := by cases r <;> decide

/-! ## Articles 40 and 43 -/

/-- Source: Lei 57/2008 [anexo] art. 40 n.ºs 1 e 2 (vigor 1900-01-01). Conselho jurisdicional of `n` members with
`ext` non-members of the Ordem: 5 ≤ n ≤ 11, ext ≥ n/3 and ext ≥ 2. -/
def cjCompositionOk (n ext : Nat) : Bool :=
  decide (5 ≤ n) && decide (n ≤ 11) && decide (ext ≤ n) && decide (3 * ext ≥ n) && decide (2 ≤ ext)

/-- Smallest admissible number of external members. -/
def cjMinExternal (n : Nat) : Nat := max 2 ((n + 2) / 3)

/-- The floor of 2 binds exactly for councils of 5 or 6; from 7 up the one-third rule binds. -/
theorem cj_min_external : ∀ n, 5 ≤ n → n ≤ 11 →
    cjCompositionOk n (cjMinExternal n) = true ∧ ∀ e, e < cjMinExternal n → cjCompositionOk n e = false := by
  intro n h1 h2
  constructor
  · simp [cjCompositionOk, cjMinExternal]; omega
  · intro e he; simp [cjCompositionOk, cjMinExternal] at *; omega

/-- Source: Lei 57/2008 [anexo] art. 43 n.º 2 (vigor 1900-01-01). Conselho jurisdicional decision: majority, no
abstentions (every member present votes), president's casting vote on a tie. -/
def cjAdopts (present yes no : Nat) (presidentYes : Bool) : Bool :=
  decide (yes + no = present) && (decide (yes > no) || (decide (yes = no) && presidentYes))

/-! ## Articles 45-A and 45-B -/

/-- Source: Lei 57/2008 [anexo] art. 45-A n.ºs 1, 4 e 5 (vigor 2024-03-01). Supervisory council: two inscribed
members, two non-inscribed members from the higher education establishments, one non-inscribed co-opted member
(5 voting), plus the provedor ex officio without vote; the president is chosen among the non-inscribed. -/
structure Supervision where
  inscribed : Nat
  academics : Nat
  coopted : Nat
  provedorVotes : Bool
  presidentInscribed : Bool

def supervisionOk (s : Supervision) : Bool :=
  s.inscribed == 2 && s.academics == 2 && s.coopted == 1 && !s.provedorVotes && !s.presidentInscribed

/-- Source: Lei 57/2008 [anexo] art. 45-A n.º 1 c) (vigor 2024-03-01). The co-opted member is chosen by absolute
majority of the four members of a) and b). -/
def cooptationOk (votes : Nat) : Bool := decide (2 * votes > 4)

/-- The 2/2/1 composition is the 40/40/20 split of Lei 2/2013 art. 15-A n.º 3; the non-inscribed hold a voting
majority, and co-optation needs three of the four votes. -/
theorem supervision_split :
    splitOk 5 2 2 1 ∧ 2 + 1 > 2 ∧ cooptationOk 3 = true ∧ cooptationOk 2 = false := by
  unfold splitOk; decide

/-- Source: Lei 57/2008 [anexo] art. 45-B n.º 2 b) (vigor 2024-03-01). The A3ES binding opinion on overlap of
training matters is due within 120 days of the request. -/
def a3esOpinionDeadline (request : Nat) : Nat := request + 120

/-- Source: Lei 57/2008 [anexo] art. 45-B n.º 2 g) (vigor 2024-03-01). The council may remove the provedor only for
serious misconduct in office, after hearing the direção. -/
def mayRemoveProvedor (seriousFault direcaoHeard : Bool) : Bool := seriousFault && direcaoHeard

/-! ## Article 52 -/

/-- Source: Lei 57/2008 [anexo] art. 52 n.º 1 (vigor 2015-10-07). Hierarchical appeal against acts of regional
organs within eight working days. -/
def hierarchicalAppealTimely (holiday : Nat → Bool) (regionalAct : Bool) (notified filed : Nat) : Bool :=
  regionalAct && withinWorkdays holiday notified 8 filed

/-- Source: Lei 57/2008 [anexo] art. 52 n.ºs 2 e 3 (vigor 2015-10-07). Administrative litigation against acts in
the exercise of public powers is admissible only once the internal appeals (including to the conselho
jurisdicional) are exhausted. -/
def contentiousAdmissible (publicPowers internalExhausted : Bool) : Bool := publicPowers && internalExhausted

/-! ## Article 54 -/

/-- Academic titles of art. 54 n.º 1. -/
inductive Title
  | licPre2006WithStage      -- a)
  | integratedMasterWithStage -- b)
  | licAndMasterWithStage    -- c)
  | foreignRecognized        -- d)
  | other
  deriving DecidableEq, Repr

/-- Source: Lei 57/2008 [anexo] art. 54 n.º 1 (vigor 1900-01-01). Titles giving access to inscription. -/
def titleQualifies : Title → Bool
  | .other => false
  | _ => true

/-- Source: Lei 57/2008 [anexo] art. 54 n.º 3 (vigor 1900-01-01). Inscription may be refused only for lack of a
title under n.º 1 a)–d), or if the applicant was expelled and five years have not elapsed since the decision
became final (`yearsSinceExpulsion = none`: never expelled). -/
def mayRefuse (t : Title) (yearsSinceExpulsion : Option Nat) : Bool :=
  !titleQualifies t || match yearsSinceExpulsion with
    | some y => decide (y < 5)
    | none => false

/-- Five years after the expulsion became final, a qualified applicant cannot be refused. -/
theorem no_refusal_after_five_years (t : Title) (y : Nat) (ht : titleQualifies t = true) (hy : 5 ≤ y) :
    mayRefuse t (some y) = false := by
  simp [mayRefuse, ht]; omega

/-- Source: Lei 57/2008 [anexo] art. 54 n.ºs 5 e 6 (vigor 1900-01-01). Occasional and sporadic provision by EU /
EEA professionals qualified abroad follows art. 63 n.º 1 (flag); a third-country-trained psychologist may get a
transitional title only exceptionally, by despacho of the health minister, if the training is recognized by an
EU Member State. -/
def occasionalUnder63 (euEea qualifiedAbroad occasional : Bool) : Bool := euEea && qualifiedAbroad && occasional
def transitionalTitle (exceptional despachoHealth recognizedByEU : Bool) : Bool :=
  exceptional && despachoHealth && recognizedByEU

end Law.Acts.Lei_57_2008.P013
