import Law.Common

/-!
# DL 75/2008 — school autonomy, administration and management regime, batch 007

Articles formalized (all `corpo`):
* art. 12 — composition of the conselho geral (odd, ≤ 21; staff ≤ 50 %; mandatory representations;
  student representatives over 16; incompatibilities).
* art. 13 — election of its president (absolute majority of members in office; student representatives
  not eligible).
* art. 16 — mandates (4 years; parents/students 2 school years unless the RI fixes otherwise within 4);
  vacancy filled by the first non-elected candidate of the same list.
* art. 17 — meetings (quarterly; extraordinary convocation triggers).
* art. 21 — admission to the director's procedimento concursal (bond, 5 years, qualification a)–d)),
  priority of profile a), nomination of subdirector/adjuntos.
* art. 22 — 60-day deadline to open the procedure, mandatory notice elements and publicity channels,
  mandatory evaluation elements.
* art. 22-B — exclusion appeal (2 working days, suspensive, 2/3 of members in office, 5 working days),
  oral hearing triggers and 8-working-day notice, no ranking.
* art. 23 — election (absolute majority; second round with one or the two most voted candidates and a
  1/3 floor; referral to art. 66; tacit homologation after 10 working days; refusal only for illegality).
* art. 24 — chain of 30-day periods for taking office.
* art. 25 — director's mandate, renewal and term limits, cessation grounds, interim management.
* art. 32 — conselho pedagógico (≤ 17, director presides, incompatibility with teacher reps on the CG).
* art. 34 — conselho pedagógico meetings.
* art. 35 — dissolution of the organs and 18-month limit for the administrative commission.
* art. 40 — establishment coordinator (when required; mandate).
* art. 43 — department coordinator (qualification and fallback priority; election by most votes).
* art. 50 — ineligibility after disciplinary penalties (staff: 4 years; students: last two school years).
* art. 55 — regimento within the first 30 days of the mandate.
* art. 60 — transitional conselho geral (fixed 21 seats, transfer of student seats, full constitution).
* art. 61 — its powers and the absolute majority for the regulamento interno.
* art. 62 — transitional deadlines (30 working days; end of March; 31 March / 31 May).
* art. 65 — revision of the regulamento interno.
* art. 66 — comissão administrativa provisória (triggers, at most one school year).

Triaged: art. 9 (definitions of the autonomy instruments).

Modelling choices and readings:
* Working-day periods are given as working-day counts (`Nat`); calendar periods use `Law.Date`.
  Months are added on the calendar with the day clamped to the month's length (`addMonths`).
* "um terço", "dois terços" are read as "at least" (`3·x ≥ n`, `3·x ≥ 2·n`); absolute majority as
  strictly more than half (`2·x > n`).
* Art. 12 n.º 6 "maiores de 16 anos" read as having completed 16 years (age in completed years ≥ 16).
* Art. 50 n.º 3 "seja ou tenha sido aplicada nos últimos dois anos escolares" read as the current school
  year plus the two previous ones (`schoolYearsAgo ≤ 2`); the narrower reading (`< 2`) is a one-token change.
* Art. 65: the absolute majority is read as attaching only to the extraordinary revision
  (`riRevisionAllowed` takes the reading as a flag; `ri_revision_readings_differ`).
* Art. 43 n.º 6 is modelled for one post: a fallback tier is usable only if no candidate of a better tier
  exists in the pool (the "número suficiente" case for several departments is left to the caller).

Notes (not findings):
* Art. 23 n.º 2 does not say what happens if the two candidates of the second round tie with at least
  1/3 each (`second_round_tie_unresolved`); n.º 3 does not catch it either. The general tie rule of the
  CPA (DL 4/2015 anexo art. 33, read from the DB, encoded as `cpaTieResolution`) fills the gap, so this
  is a note only.
* Art. 66 n.º 1 lists its triggers (impossible procedure, deserted, all excluded, n.º 4) without the
  failed second round of art. 23 n.º 3 or the art. 25 n.º 10 situation (`art66_list_omits_failed_election`);
  those provisions themselves send the case to art. 66, so no rule is lost.
* Art. 22 n.º 5–6 and art. 22-B n.º 1 and 5 repeat each other (commission; three mandatory elements).
* Art. 34 n.º 2 cites alíneas of "o artigo anterior" (art. 33, not in this batch); left as an input.
* Art. 16 n.º 4 keeps "o disposto no n.º 4 do artigo anterior" (art. 15, not read); not encoded.
* Art. 60 n.º 4 refers to arts. 14.º and 15.º and art. 66 n.º 1 to the composition of art. 19.º (not read).
* Art. 61 n.º 1 c) (CGT elects the director while the CG is not elected) and art. 62 n.º 5 (CGT does it
  if the CG is not constituted by 31 March) overlap but agree on 31 March (`electing_body_cg_if_constituted`).
-/

namespace Law.Acts.DL_75_2008.P007

open Law

/-! ## Shared helpers -/

/-- Absolute majority: strictly more than half of `base`. -/
def absMajority (votes base : Nat) : Bool := 2 * votes > base

/-- At least one third of `base`. -/
def atLeastThird (x base : Nat) : Bool := 3 * x ≥ base

/-- At least two thirds of `base`. -/
def atLeastTwoThirds (x base : Nat) : Bool := 3 * x ≥ 2 * base

/-- Calendar month addition, day clamped to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let idx := t.m - 1 + k
  let y := t.y + idx / 12
  let m := idx % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Conselho geral (arts. 12, 13, 16, 17) -/

/-- Seats on the conselho geral by constituency. -/
structure CGComposition where
  docentes : Nat
  naoDocentes : Nat
  pais : Nat
  alunos : Nat
  municipio : Nat
  comunidade : Nat
  deriving Repr, DecidableEq

def CGComposition.total (c : CGComposition) : Nat :=
  c.docentes + c.naoDocentes + c.pais + c.alunos + c.municipio + c.comunidade

/-- Source: DL 75/2008 [corpo] art. 12 n.º 1 (vigor 2012-07-03). Size: an odd number not above 21. -/
def cgSizeOk (n : Nat) : Bool := n % 2 == 1 && n ≤ 21

/-- Source: DL 75/2008 [corpo] art. 12 n.º 6 (vigor 2012-07-03). Student representatives must be over 16
(read: completed age ≥ 16). -/
def studentRepEligible (ageYears : Nat) : Bool := ageYears ≥ 16

/-- Source: DL 75/2008 [corpo] art. 12 n.º 1, 2, 5, 6, 7, 8 (vigor 2012-07-03). Valid composition: odd ≤ 21;
every constituency represented (students only where there are students over 16 — otherwise n.º 7 allows
only non-voting participation, not counted here); teaching + non-teaching staff ≤ 50 % of the members. -/
def cgCompositionOk (c : CGComposition) (hasStudentsOver16 : Bool) : Bool :=
  cgSizeOk c.total
  && c.docentes ≥ 1 && c.naoDocentes ≥ 1 && c.pais ≥ 1 && c.municipio ≥ 1 && c.comunidade ≥ 1
  && (if hasStudentsOver16 then c.alunos ≥ 1 else c.alunos == 0)
  && 2 * (c.docentes + c.naoDocentes) ≤ c.total

/-- Source: DL 75/2008 [corpo] art. 12 n.º 3, 4, 9 (vigor 2012-07-03). Who may sit on the CG: teaching
representatives must be career teachers bound to the Ministry; members of the direção, school/pre-school
coordinators and assessors of the direção cannot be members (the director attends without a vote). -/
def cgMemberAllowed (isTeachingRep careerTeacherWithMinistry inDirecao isCoordinator isAssessor : Bool) :
    Bool :=
  (!isTeachingRep || careerTeacherWithMinistry) && !inDirecao && !isCoordinator && !isAssessor

/-- With the CG at its maximum of 21, staff can hold at most 10 seats. -/
theorem staff_at_most_ten (c : CGComposition) (b : Bool) (h : cgCompositionOk c b = true) :
    c.docentes + c.naoDocentes ≤ 10 := by
  simp [cgCompositionOk, cgSizeOk, CGComposition.total] at h
  omega

/-- Because the size is odd, the 50 % cap of n.º 5 is never reached exactly: staff are a strict minority. -/
theorem staff_strict_minority (c : CGComposition) (b : Bool) (h : cgCompositionOk c b = true) :
    2 * (c.docentes + c.naoDocentes) < c.total := by
  simp [cgCompositionOk, cgSizeOk, CGComposition.total] at h ⊢
  omega

/-- Smallest lawful CG: 7 members where students over 16 exist, 5 otherwise. -/
theorem cg_min_size (c : CGComposition) (b : Bool) (h : cgCompositionOk c b = true) :
    c.total ≥ (if b then 7 else 5) := by
  cases b <;> simp [cgCompositionOk, cgSizeOk, CGComposition.total] at h ⊢ <;> omega

/-- Source: DL 75/2008 [corpo] art. 13 n.º 1 a), n.º 2 (vigor 2012-07-03). Election of the CG president:
a member who is not a student representative, with an absolute majority of the members in office. -/
def cgPresidentElected (candidateIsStudentRep : Bool) (votes inOffice : Nat) : Bool :=
  !candidateIsStudentRep && absMajority votes inOffice

inductive CGConstituency | docentes | naoDocentes | pais | alunos | municipio | comunidade
  deriving Repr, DecidableEq

/-- Source: DL 75/2008 [corpo] art. 16 n.º 1, 2 (vigor 1900-01-01). Mandate length in years: 4; for parents
and students 2 school years unless the RI fixes otherwise within the 4-year limit (`none` = RI value above
the limit, unlawful). -/
def cgMandateYears (k : CGConstituency) (riValue : Option Nat) : Option Nat :=
  match k with
  | .pais | .alunos =>
    match riValue with
    | none => some 2
    | some v => if v ≤ 4 then some v else none
  | _ => some 4

/-- Source: DL 75/2008 [corpo] art. 16 n.º 3, 4 (vigor 1900-01-01). A member who loses the quality that
grounded the election/designation is replaced; a vacancy of an elected member goes to the first non-elected
candidate of the same list (`list` in order of precedence, the first `elected` of whom were elected). -/
def cgVacancyFill {α : Type} (list : List α) (elected : Nat) : Option α := list[elected]?

def cgMustBeReplaced (lostQuality : Bool) : Bool := lostQuality

/-- Source: DL 75/2008 [corpo] art. 17 n.º 1 (vigor 1900-01-01). Ordinary meetings per year (once per
quarter) and the triggers of an extraordinary meeting. -/
def cgOrdinaryMeetingsPerYear : Nat := 4

/-- Source: DL 75/2008 [corpo] art. 17 n.º 1, 2 (vigor 1900-01-01). Extraordinary meeting: president's
initiative, request of one third of the members in office, or the director's request; the time must allow
all members to attend (judgment input). -/
def cgExtraordinaryMeeting (presidentInitiative : Bool) (requesters inOffice : Nat) (directorRequest : Bool)
    (timeAllowsAll : Bool) : Bool :=
  (presidentInitiative || atLeastThird requesters inOffice || directorRequest) && timeAllowsAll

/-! ## Director: admission, procedure, election (arts. 21, 22, 22-B, 23, 24) -/

inductive Vinculo
  | carreiraPublico                       -- career teacher in public education
  | profissionalizadoPrivadoIndeterminado -- professionalised, open-ended contract, private/cooperative
  | outro
  deriving Repr, DecidableEq

structure Opositor where
  vinculo : Vinculo
  anosServico : Nat
  /-- a) specific qualification (ECD art. 56 n.º 1 b)/c), external; input). -/
  habilitacaoEspecifica : Bool
  /-- b) at least one complete mandate in a listed management post. -/
  mandatoCompletoGestao : Bool
  /-- c) years as director / pedagogical director of a private or cooperative school. -/
  anosDiretorPrivado : Nat
  /-- d) votes, in secret ballot, of the art. 22 n.º 4 commission recognising a relevant CV. -/
  votosCurriculo : Nat
  membrosComissao : Nat
  deriving Repr

/-- Source: DL 75/2008 [corpo] art. 21 n.º 4 (vigor 2012-07-03). Qualified for school management: a), b),
c) ≥ 3 years, or d) relevant CV recognised by the majority of the commission's members. -/
def qualificado (o : Opositor) : Bool :=
  o.habilitacaoEspecifica || o.mandatoCompletoGestao || o.anosDiretorPrivado ≥ 3
  || absMajority o.votosCurriculo o.membrosComissao

/-- Source: DL 75/2008 [corpo] art. 21 n.º 3 (vigor 2012-07-03). Admissible: public career teacher or
professionalised open-ended private teacher, ≥ 5 years of service, qualified (n.º 4). -/
def admissivel (o : Opositor) : Bool :=
  o.vinculo != .outro && o.anosServico ≥ 5 && qualificado o

/-- Source: DL 75/2008 [corpo] art. 21 n.º 5 (vigor 2012-07-03). Profile b)/c)/d) candidacies are
considered only if there is no admissible profile-a) candidacy. -/
def considerada (pool : List Opositor) (o : Opositor) : Bool :=
  admissivel o && (o.habilitacaoEspecifica || !pool.any (fun p => admissivel p && p.habilitacaoEspecifica))

theorem considerada_profile_a (pool : List Opositor) (o : Opositor)
    (hA : pool.any (fun p => admissivel p && p.habilitacaoEspecifica) = true)
    (h : considerada pool o = true) : o.habilitacaoEspecifica = true := by
  simp only [considerada, hA, Bool.not_true, Bool.or_false, Bool.and_eq_true] at h
  exact h.2

/-- Some candidacy is always considered when some admissible candidacy exists in the pool. -/
theorem considerada_nonempty (pool : List Opositor) (o : Opositor) (hm : o ∈ pool)
    (ho : admissivel o = true) : ∃ p ∈ pool, considerada pool p = true := by
  by_cases hA : pool.any (fun p => admissivel p && p.habilitacaoEspecifica) = true
  · obtain ⟨p, hp, hpa⟩ := List.any_eq_true.mp hA
    refine ⟨p, hp, ?_⟩
    simp only [Bool.and_eq_true] at hpa
    simp [considerada, hpa.1, hpa.2]
  · refine ⟨o, hm, ?_⟩
    simp only [Bool.not_eq_true] at hA
    simp [considerada, ho, hA]

/-- Source: DL 75/2008 [corpo] art. 21 n.º 6 (vigor 2012-07-03). Subdirector/adjuntos: career teachers with
≥ 5 years of service serving in the agrupamento/school, nominated by the director. -/
def adjuntoNomeavel (careerTeacher : Bool) (anosServico : Nat) (servingHere : Bool) : Bool :=
  careerTeacher && anosServico ≥ 5 && servingHere

/-- Source: DL 75/2008 [corpo] art. 22 n.º 1 (vigor 2012-07-03); also art. 25 n.º 2 (vigor 2012-07-03).
The CG deliberation (renewal or opening of the procedure) must be taken at least 60 days before the end of
the outgoing director's mandate. -/
def deliberationTimely (decision termEnd : Date) : Bool := decision.toDays + 60 ≤ termEnd.toDays

structure AvisoAbertura where
  escola : Bool
  requisitos : Bool
  entidadePrazoForma : Bool
  metodos : Bool
  afixadoNaEscola : Bool
  paginasEletronicas : Bool
  drEImprensaNacional : Bool
  deriving Repr

/-- Source: DL 75/2008 [corpo] art. 22 n.º 2, 3, 4 (vigor 2012-07-03). The procedure is mandatory; the notice
must contain the four elements of n.º 3 and be published by all three channels of n.º 4. -/
def avisoValido (a : AvisoAbertura) : Bool :=
  a.escola && a.requisitos && a.entidadePrazoForma && a.metodos
  && a.afixadoNaEscola && a.paginasEletronicas && a.drEImprensaNacional

/-- Source: DL 75/2008 [corpo] art. 22 n.º 5, 6 (vigor 2012-07-03); art. 22-B n.º 5 (vigor 2012-07-03).
The evaluation must consider the CV, the intervention project and the individual interview. -/
def avaliacaoCompleta (cv projeto entrevista : Bool) : Bool := cv && projeto && entrevista

/-- Source: DL 75/2008 [corpo] art. 22-B n.º 4 (vigor 2012-07-03). Exclusion appeal to the CG: filed within
2 working days (suspensive), decided within 5 working days by two thirds of the members in office.
Returns whether the exclusion is overturned (`none` = appeal late, exclusion stands). -/
def exclusionAppeal (filedWD : Nat) (votesToAdmit inOffice : Nat) (decidedWD : Nat) : Option Bool :=
  if filedWD ≤ 2 then some (atLeastTwoThirds votesToAdmit inOffice && decidedWD ≤ 5) else none

/-- Source: DL 75/2008 [corpo] art. 22-B n.º 4 (vigor 2012-07-03). While an appeal is pending (timely),
the exclusion has no effect. -/
def exclusionSuspended (appealFiledWD : Option Nat) (decided : Bool) : Bool :=
  match appealFiledWD with
  | some w => w ≤ 2 && !decided
  | none => false

/-- Source: DL 75/2008 [corpo] art. 22-B n.º 7, 8 (vigor 2012-07-03). The commission's report evaluates each
candidate (may find none suitable) but may not rank them. -/
def reportLawful (ranksCandidates : Bool) : Bool := !ranksCandidates

/-- Source: DL 75/2008 [corpo] art. 22-B n.º 9, 10 (vigor 2012-07-03). Oral hearing: decided by majority of
those present or requested by one third of the members in office; notice at least 8 working days. -/
def oralHearingOrdered (votesFor present requesters inOffice : Nat) : Bool :=
  absMajority votesFor present || atLeastThird requesters inOffice

def oralHearingNoticeOk (noticeWD : Nat) : Bool := noticeWD ≥ 8

/-- Source: DL 75/2008 [corpo] art. 22-B n.º 11 (vigor 2012-07-03). Absence does not postpone the hearing. -/
def hearingPostponedForAbsence : Bool := false

/-- Source: DL 75/2008 [corpo] art. 23 n.º 1 (vigor 2012-07-03). First round: the candidate (index) with an
absolute majority of the members in office, if any. -/
def firstRoundWinner (votes : List Nat) (inOffice : Nat) : Option Nat :=
  (List.range votes.length).find? (fun i => absMajority (votes.getD i 0) inOffice)

/-- Two candidates cannot both reach the absolute majority (votes cast never exceed members in office). -/
theorem first_round_unique (a b n : Nat) (hsum : a + b ≤ n)
    (ha : absMajority a n = true) (hb : absMajority b n = true) : False := by
  simp [absMajority] at ha hb; omega

inductive SecondRound | electedA | electedB | toArt66 | tie
  deriving Repr, DecidableEq

/-- Source: DL 75/2008 [corpo] art. 23 n.º 2, 3 (vigor 2012-07-03). Second round with the two most voted:
the one with more votes is elected if those votes are at least one third of the members in office;
otherwise the case goes to art. 66. A tie at or above one third is not settled by the article (`tie`). -/
def secondRoundTwo (a b inOffice : Nat) : SecondRound :=
  if a > b then (if atLeastThird a inOffice then .electedA else .toArt66)
  else if b > a then (if atLeastThird b inOffice then .electedB else .toArt66)
  else if atLeastThird a inOffice then .tie else .toArt66

/-- Source: DL 75/2008 [corpo] art. 23 n.º 2, 3 (vigor 2012-07-03). Second round with a single candidate:
elected with at least one third of the members in office, otherwise art. 66. -/
def secondRoundOne (a inOffice : Nat) : SecondRound :=
  if atLeastThird a inOffice then .electedA else .toArt66

/-- Note: the tie at or above one third falls through n.º 2 and n.º 3 (filled by CPA art. 33). -/
theorem second_round_tie_unresolved (a n : Nat) (h : 3 * a ≥ n) : secondRoundTwo a a n = .tie := by
  simp [secondRoundTwo, atLeastThird, h]

/-- The second round may elect a director backed by only a third of the council (7 of 21). -/
theorem second_round_elects_minority : secondRoundTwo 7 6 21 = .electedA ∧ absMajority 7 21 = false := by
  decide

inductive TieStep | presidentCastingVote | revoteThenAdjournThenRelativeMajority
  deriving Repr, DecidableEq

/-- Source: DL 4/2015 [anexo] art. 33 n.º 1, 2, 3 (vigor 1900-01-01). CPA tie rule: casting vote of the
president, unless the vote was by secret ballot (then immediate re-vote, adjournment, and relative majority
in a nominal vote at the next meeting). -/
def cpaTieResolution (secretBallot : Bool) : TieStep :=
  if secretBallot then .revoteThenAdjournThenRelativeMajority else .presidentCastingVote

inductive Homologacao | homologated | tacitlyHomologated | refused | pending | refusalUnlawful
  deriving Repr, DecidableEq

/-- Source: DL 75/2008 [corpo] art. 23 n.º 4, 5 (vigor 2012-07-03). Homologation by the DGAE within 10
working days of the communication, tacit afterwards; refusal only for breach of law/regulations. -/
def homologacao (express : Option Bool) (wdElapsed : Nat) (illegality : Bool) : Homologacao :=
  match express with
  | some true => .homologated
  | some false => if wdElapsed ≤ 10 then (if illegality then .refused else .refusalUnlawful)
                  else .tacitlyHomologated
  | none => if wdElapsed > 10 then .tacitlyHomologated else .pending

/-- Source: DL 75/2008 [corpo] art. 24 n.º 1, 2, 3 (vigor 2012-07-03). Taking office: director within 30 days
of homologation; designation of subdirector/adjuntos within 30 days of that; their posse within 30 days of
designation. Arguments are day offsets of each step from its predecessor. -/
def possesTimely (dirPosse designacao adjPosse : Nat) : Bool :=
  dirPosse ≤ 30 && designacao ≤ 30 && adjPosse ≤ 30

theorem team_in_office_within_90 (a b c : Nat) (h : possesTimely a b c = true) : a + b + c ≤ 90 := by
  simp [possesTimely] at h; omega

/-! ## Director's mandate (art. 25) -/

/-- Source: DL 75/2008 [corpo] art. 25 n.º 1, 8 (vigor 2012-07-03). Mandates of director, subdirector and
adjuntos: 4 years. -/
def directorMandateYears : Nat := 4

/-- Source: DL 75/2008 [corpo] art. 25 n.º 3 (vigor 2012-07-03). Renewal (recondução) of a director ending
the `k`-th consecutive mandate: absolute majority of members in office, never into a third consecutive
mandate. -/
def reconducaoAllowed (k votes inOffice : Nat) : Bool :=
  k + 1 < 3 && absMajority votes inOffice

/-- Source: DL 75/2008 [corpo] art. 25 n.º 4 (vigor 2012-07-03). Election (via procedure) of a person ending
the `k`-th consecutive mandate: not into a fifth consecutive mandate, nor during the four years after the
end of a fourth consecutive mandate (`yearsSinceFourth`). -/
def eleicaoAllowed (k : Nat) (yearsSinceFourth : Option Nat) : Bool :=
  k + 1 ≤ 4 && (match yearsSinceFourth with | some y => y ≥ 4 | none => true)

theorem reconducao_only_into_second (k v n : Nat) (h : reconducaoAllowed k v n = true) : k ≤ 1 := by
  simp [reconducaoAllowed] at h; omega

/-- Third and fourth consecutive mandates can only come from a new election, which stops at four. -/
theorem third_mandate_needs_election (v n : Nat) :
    reconducaoAllowed 2 v n = false ∧ eleicaoAllowed 2 none = true ∧ eleicaoAllowed 3 none = true
    ∧ eleicaoAllowed 4 none = false := by
  simp [reconducaoAllowed, eleicaoAllowed]

inductive CessacaoGround | requerimento | desadequacao | disciplinar
  deriving Repr, DecidableEq

/-- Source: DL 75/2008 [corpo] art. 25 n.º 6, 7 (vigor 2012-07-03). Early cessation of the mandate:
a) justified request to the DGAE at least 45 days in advance; b) at the end of the school year, two thirds
of the members in office, manifest inadequacy proven by facts; c) disciplinary sanction of cessation of the
comissão de serviço. Cessation opens a new procedure. -/
def cessacaoValida : CessacaoGround → (daysNotice : Nat) → (justified : Bool) → (endOfSchoolYear : Bool) →
    (votes inOffice : Nat) → (manifestInadequacyProven : Bool) → (sanctionApplied : Bool) → Bool
  | .requerimento, d, j, _, _, _, _, _ => d ≥ 45 && j
  | .desadequacao, _, _, e, v, n, m, _ => e && atLeastTwoThirds v n && m
  | .disciplinar, _, _, _, _, _, _, s => s

inductive InterimManagement | subdirectorAndAdjuntos | art35Commission | art66Commission
  deriving Repr, DecidableEq

/-- Source: DL 75/2008 [corpo] art. 25 n.º 9, 10 (vigor 2012-07-03). Early cessation: unless art. 35/66
apply, subdirector and adjuntos manage until the new director takes office (recruitment within 90 days);
if that is impossible and art. 35 does not apply, art. 66. -/
def interimAfterEarlyCessation (art35 art66 teamAvailable : Bool) : InterimManagement :=
  if art35 then .art35Commission
  else if art66 || !teamAvailable then .art66Commission
  else .subdirectorAndAdjuntos

def recruitmentWithinLimit (days : Nat) : Bool := days ≤ 90

/-- Source: DL 75/2008 [corpo] art. 25 n.º 8 (vigor 2012-07-03); art. 40 n.º 4 (vigor 2012-07-03);
art. 43 n.º 9 (vigor 2012-07-03). A 4-year mandate that ends with the director's mandate (years on a common
scale). -/
def dependentMandateEnd (start directorEnd : Nat) : Nat := min (start + 4) directorEnd

theorem dependent_mandate_never_outlives_director (s e : Nat) : dependentMandateEnd s e ≤ e :=
  Nat.min_le_right _ _

/-! ## Conselho pedagógico (arts. 32, 34) -/

/-- Source: DL 75/2008 [corpo] art. 32 n.º 1, 3, 6 (vigor 2012-07-03). At most 17 members, with department
coordinators; the director presides by inherence; teacher representatives on the CG cannot sit on it. -/
def cpCompositionOk (size : Nat) (includesDeptCoordinators directorPresides anyCGTeacherRep : Bool) : Bool :=
  size ≤ 17 && includesDeptCoordinators && directorPresides && !anyCGTeacherRep

/-- Source: DL 75/2008 [corpo] art. 34 n.º 1 (vigor 2012-07-03). Monthly ordinary meetings; extraordinary on
the president's initiative, one third of the members in office, or a request for an opinion from the CG or
the director that justifies it. -/
def cpOrdinaryMeetingsPerYear : Nat := 12

def cpExtraordinaryMeeting (presidentInitiative : Bool) (requesters inOffice : Nat)
    (opinionRequestJustifies : Bool) : Bool :=
  presidentInitiative || atLeastThird requesters inOffice || opinionRequestJustifies

/-- Source: DL 75/2008 [corpo] art. 34 n.º 2 (vigor 2012-07-03). Non-teaching staff, parents and students may
attend only on the president's invitation and never vote. -/
def cpGuestMayAttend (invitedByPresident : Bool) : Bool := invitedByPresident

def cpGuestVotes : Bool := false

/-! ## Dissolution (art. 35) -/

/-- Source: DL 75/2008 [corpo] art. 35 n.º 1 (vigor 1900-01-01). Dissolution by reasoned ministerial order,
following external evaluation or inspection proving manifest prejudice to the public service or manifest
degradation/disturbance of management. -/
def dissolutionLawful (reasonedOrder evaluationOrInspection manifestPrejudiceOrDegradation : Bool) : Bool :=
  reasonedOrder && evaluationOrInspection && manifestPrejudiceOrDegradation

/-- Source: DL 75/2008 [corpo] art. 35 n.º 2, 3 (vigor 1900-01-01). The administrative commission's mandate
ends with the director's election, which must take place within 18 months of its appointment. -/
def commissionElectionTimely (appointed election : Date) : Bool := election ≤ addMonths appointed 18

example : addMonths ⟨2024, 8, 31⟩ 18 = ⟨2026, 2, 28⟩ := by decide

/-! ## Coordinators (arts. 40, 43) -/

/-- Source: DL 75/2008 [corpo] art. 40 n.º 1, 2 (vigor 2012-07-03). A coordinator is designated for each
integrated school/pre-school, except the agrupamento's head school and those with fewer than three teachers
in effective service. -/
def coordinatorRequired (isHeadSchool : Bool) (teachers : Nat) : Bool := !isHeadSchool && teachers ≥ 3

/-- Source: DL 75/2008 [corpo] art. 40 n.º 3, 5 (vigor 2012-07-03). Designated by the director among teachers
serving there; removable at any time by reasoned order. -/
def coordinatorDesignable (servingInThatSchool : Bool) : Bool := servingInThatSchool

structure DeptCandidate where
  careerTeacher : Bool
  specialisedTraining : Bool
  supervisionYears : Nat
  priorCoordMandate : Bool
  deemedCompetent : Bool
  deriving Repr

/-- Source: DL 75/2008 [corpo] art. 43 n.º 5, 6 (vigor 2012-07-03). Qualification tier of a department
coordinator: 0 career teacher with specialised training; fallback 1 ≥ 1 year of pedagogical supervision,
2 a previous coordination mandate, 3 deemed competent; 4 not designable. -/
def deptTier (c : DeptCandidate) : Nat :=
  if c.careerTeacher && c.specialisedTraining then 0
  else if c.supervisionYears ≥ 1 then 1
  else if c.priorCoordMandate then 2
  else if c.deemedCompetent then 3
  else 4

/-- Source: DL 75/2008 [corpo] art. 43 n.º 6 (vigor 2012-07-03). A candidate is designable only if no one in
the pool has a better tier (fallback only when the better tier is unavailable). -/
def deptDesignable (pool : List DeptCandidate) (c : DeptCandidate) : Bool :=
  deptTier c ≤ 3 && pool.all (fun p => deptTier c ≤ deptTier p)

theorem dept_specialised_first (pool : List DeptCandidate) (p c : DeptCandidate) (hp : p ∈ pool)
    (h0 : deptTier p = 0) (h : deptDesignable pool c = true) : deptTier c = 0 := by
  simp only [deptDesignable, Bool.and_eq_true, List.all_eq_true, decide_eq_true_eq] at h
  have := h.2 p hp; omega

/-- Source: DL 75/2008 [corpo] art. 43 n.º 7, 8 (vigor 2012-07-03). Election by the department from a list of
three proposed by the director: the one with the most favourable votes (strictly; ties left to CPA art. 33). -/
def deptElected (votes : List Nat) (i : Nat) : Bool :=
  votes.length == 3 && i < 3 &&
  (List.range 3).all (fun j => j == i || votes.getD j 0 < votes.getD i 0)

/-! ## Ineligibility (art. 50) -/

/-- Source: DL 75/2008 [corpo] art. 50 n.º 1, 2 (vigor 2012-07-03). Staff with a disciplinary penalty above a
fine cannot be elected/designated while serving it and in the four years after completing it, unless
rehabilitated. `completed = none` while the penalty is being served. -/
def staffIneligible (penaltyAboveFine rehabilitated : Bool) (completed : Option Date) (at_ : Date) : Bool :=
  penaltyAboveFine && !rehabilitated &&
  (match completed with
   | none => true
   | some c => at_ < addMonths c 48)

/-- Source: DL 75/2008 [corpo] art. 50 n.º 3 (vigor 2012-07-03). Students with, in the current or last two
school years (read: `schoolYearsAgo ≤ 2`), a sanction above "repreensão registada", an exclusion from a
subject or retention for absences cannot be elected/designated. -/
def studentIneligible (events : List Nat) : Bool := events.any (fun ago => ago ≤ 2)

/-! ## Regimento (art. 55) -/

/-- Source: DL 75/2008 [corpo] art. 55 n.º 2 (vigor 1900-01-01). The regimento is drawn up or revised within
the first 30 days of the organ's mandate (day 0 = start). -/
def regimentoTimely (mandateStart done : Date) : Bool := done.toDays < mandateStart.toDays + 30

/-! ## Transitional conselho geral (arts. 60, 61, 62) -/

/-- Source: DL 75/2008 [corpo] art. 60 n.º 2, 3 (vigor 2012-07-03). Composition 7 / 2 / 4 / 2 / 3 / 3; each
student seat (secondary, adult education) not taught passes to parents. -/
def cgtComposition (teachesSecundario teachesAdultos : Bool) : CGComposition :=
  let alunos := (if teachesSecundario then 1 else 0) + (if teachesAdultos then 1 else 0)
  { docentes := 7, naoDocentes := 2, pais := 4 + (2 - alunos), alunos := alunos,
    municipio := 3, comunidade := 3 }

/-- The transitional council always has 21 seats and respects the art. 12 caps (odd ≤ 21, staff ≤ 50 %). -/
theorem cgt_fits_art12 (s a : Bool) :
    (cgtComposition s a).total = 21 ∧ cgSizeOk (cgtComposition s a).total = true ∧
    2 * ((cgtComposition s a).docentes + (cgtComposition s a).naoDocentes) ≤ (cgtComposition s a).total := by
  cases s <;> cases a <;> decide

/-- Source: DL 75/2008 [corpo] art. 60 n.º 8, 9 (vigor 2012-07-03). The CGT may elect its president and
deliberate only when fully constituted; the president is elected per art. 13 n.º 1 a) and n.º 2. -/
def cgtMayDeliberate (seated : Nat) : Bool := seated == 21

def cgtPresidentElected (seated votes : Nat) (isStudentRep : Bool) : Bool :=
  cgtMayDeliberate seated && cgPresidentElected isStudentRep votes seated

/-- In a fully constituted CGT the president needs 11 votes. -/
theorem cgt_president_needs_11 (v : Nat) (h : cgtPresidentElected 21 v false = true) : v ≥ 11 := by
  simp [cgtPresidentElected, cgtMayDeliberate, cgPresidentElected, absMajority] at h; omega

/-- Source: DL 75/2008 [corpo] art. 60 n.º 6, 7, 10, 11, 12 (vigor 2012-07-03). Teaching lists must include
pre-school/1st cycle teachers where those levels exist; community representatives are indicated within 10
days; extraordinary meetings on request of one third of the members (not "em efectividade") or of the CAP
president. -/
def cgtTeacherListOk (hasPreEscolarOu1Ciclo includesThem : Bool) : Bool := !hasPreEscolarOu1Ciclo || includesThem

def cgtCommunityIndicationTimely (days : Nat) : Bool := days ≤ 10

def cgtExtraordinaryMeeting (requesters members : Nat) (capPresidentRequest : Bool) : Bool :=
  atLeastThird requesters members || capPresidentRequest

/-- Source: DL 75/2008 [corpo] art. 61 n.º 1, 3 (vigor 2012-07-03). The CGT approves the regulamento interno
by an absolute majority of the members in office and elects the director while the CG is not elected. -/
def cgtApprovesRI (votes inOffice : Nat) : Bool := absMajority votes inOffice

inductive ElectingBody | conselhoGeral | conselhoGeralTransitorio
  deriving Repr, DecidableEq

/-- Source: DL 75/2008 [corpo] art. 62 n.º 1, 2 (vigor 2012-07-03). Within 30 working days of the start of the
school year the outgoing CG president starts the CGT elections; after that, the CAP president must. -/
def cgtElectionsInitiator (wdSinceStart : Nat) (outgoingPresidentActed : Bool) : Option String :=
  if outgoingPresidentActed && wdSinceStart ≤ 30 then some "presidente do conselho geral cessante"
  else if wdSinceStart > 30 then some "presidente da comissão administrativa provisória"
  else none

/-- Source: DL 75/2008 [corpo] art. 62 n.º 3, 4 (vigor 2012-07-03). For the school year ending in year `y`:
RI approved by 31 March; recruitment started by 31 March; director elected by 31 May. -/
def transitionalDeadlinesMet (y : Nat) (riApproved recruitmentStart election : Date) : Bool :=
  riApproved ≤ ⟨y, 3, 31⟩ && recruitmentStart ≤ ⟨y, 3, 31⟩ && election ≤ ⟨y, 5, 31⟩

/-- Source: DL 75/2008 [corpo] art. 62 n.º 5 (vigor 2012-07-03); art. 61 n.º 1 c) (vigor 2012-07-03). If the CG
is not constituted by 31 March, the CGT starts the recruitment and elects the director. -/
def electingBody (y : Nat) (cgConstituted : Option Date) : ElectingBody :=
  match cgConstituted with
  | some d => if d ≤ ⟨y, 3, 31⟩ then .conselhoGeral else .conselhoGeralTransitorio
  | none => .conselhoGeralTransitorio

theorem electing_body_cg_if_constituted (y : Nat) (d : Date) (h : d ≤ ⟨y, 3, 31⟩) :
    electingBody y (some d) = .conselhoGeral := by
  simp [electingBody, h]

/-! ## Revision of the regulamento interno (art. 65) -/

/-- Source: DL 75/2008 [corpo] art. 65 (vigor 2012-07-03). Ordinary revision four years after approval;
extraordinary at any time by an absolute majority of the members in office. `majorityForBoth` selects the
reading where the majority also applies to the ordinary revision (the ordinary one then needs only the CG's
usual decision, `ordinaryDecision`). -/
def riRevisionAllowed (approved now : Date) (votes inOffice : Nat) (ordinaryDecision majorityForBoth : Bool) :
    Bool :=
  let ordinaryWindow := addMonths approved 48 ≤ now
  let am := absMajority votes inOffice
  (ordinaryWindow && (if majorityForBoth then am else ordinaryDecision)) || am

theorem ri_revision_readings_differ :
    riRevisionAllowed ⟨2020, 9, 1⟩ ⟨2024, 9, 1⟩ 8 21 true false = true ∧
    riRevisionAllowed ⟨2020, 9, 1⟩ ⟨2024, 9, 1⟩ 8 21 true true = false := by
  decide

/-! ## Comissão administrativa provisória (art. 66) -/

/-- Source: DL 75/2008 [corpo] art. 66 n.º 1, 4 (vigor 2012-07-03). Triggers of the CAP: the procedure cannot
be carried out, it was deserted, all candidates were excluded, or an agrupamento/agregação transition. -/
def capTriggered (impossible deserted allExcluded transition : Bool) : Bool :=
  impossible || deserted || allExcluded || transition

/-- Source: DL 75/2008 [corpo] art. 66 n.º 1, 3, 5 (vigor 2012-07-03). Appointed for at most one school year;
its president exercises the director's powers; the transition CAP is appointed at the end of the school year. -/
def capTermOk (schoolYears : Nat) : Bool := schoolYears ≤ 1

/-- Note: none of art. 66 n.º 1's own triggers describes a completed but failed election; the referral comes
from art. 23 n.º 3 itself. -/
theorem art66_list_omits_failed_election :
    secondRoundTwo 5 4 21 = .toArt66 ∧ capTriggered false false false false = false := by
  decide

end Law.Acts.DL_75_2008.P007
