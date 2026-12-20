import Law.Common
import Law.Prazos.Counting
import Law.Profissoes.Ordens

/-!
# Decreto-Lei n.º 104/98 — Estatuto da Ordem dos Enfermeiros (anexo) — batch 013

## Articles formalized
Context `anexo`: 10, 12, 15, 17-A, 19, 20, 22, 23, 28, 30-A, 32, 33, 38, 45, 46,
51, 52, 53, 56, 60, 61, 62, 64, 66. Triaged: none.

## Modelling choices and readings
* Days are `Date.toDays` numbers. "Dias úteis" are counted with `Law.Prazos.addC biz s k` (the day of
  the `k`-th business day after `s`, `s` excluded); the business-day calendar `biz` is an input.
  Plain "dias" are calendar days, the triggering day excluded, the last day included.
* Art. 10 n.º 2: the 30 business days run from the day the missing condition is first missing (the
  text gives no trigger). Exercise is lawful while all four conditions of n.º 1 hold or inside that grace.
  N.º 3 (revalidation "nos termos regulamentares") and n.º 4 (reference to Lei 2/2013 art. 38) are
  encoded only as the Bool "pressupostos mantidos".
* Art. 12 n.º 3: the 60 days run from the occurrence of the fact to be communicated.
* Art. 15: "maioritariamente" = strictly more than half.
* Art. 17-A: the hours credit is counted in half-days (24 days = 48 half-days per year).
  "Logo que as mesmas sejam convocadas" (n.º 4) is a Bool judgment input.
* Art. 19 n.º 2: the 40 % participation is measured against the members on the electoral rolls (the text
  says only "participação"). With that reading the rule is exactly the Lei 2/2013 art. 21 n.º 5 rule
  (`referendum_eq_lei2_2013`, against `Law.Profissoes.Ordens.binding`).
  The statute requires a favourable opinion of the conselho jurisdicional on legal admissibility; Lei
  2/2013 art. 21 n.º 4 gives the prior check to the supervisory organ. Both are kept as separate
  inputs (cumulative): not a contradiction.
* Art. 20 n.º 2 cites alínea e) of art. 19 n.º 1, which is revoked: harmless dead reference (note).
  The "terceiro ano do quadriénio" is year `q + 2` for a quadrennium starting 1 January of year `q`
  (art. 62 n.º 1).
* Art. 20 n.º 5 + n.º 3 d): `extraordinary_requests_bound` — n members can force at most 3n/20
  member-initiated extraordinary sessions a year.
* Art. 22: n.º 3 (extraordinary sessions: within the 15 days after the request, ≥ 48 hours' notice) is
  read as the special rule displacing the 30-day notice of n.º 1. Read literally, n.º 1 ("As reuniões")
  also covers extraordinary sessions and no extraordinary session can then ever be validly convened
  (`literal_extraordinary_impossible`). The 48 hours are counted in hours (`Instant` = absolute hour).
  Note, not a finding: n.º 3 plainly fixes its own notice period.
* Art. 23 n.º 1: "estejam presentes 50 %" = at least half. N.º 2: second call 30 minutes later with
  any number. N.º 5 "dois terços dos respetivos membros efetivos, presentes na reunião" has two readings:
  2/3 of all effective members (who must be present) or 2/3 of those present; they differ, and under
  the second a statute amendment can pass at a second-call session with 2 votes out of 3 present
  (`statute_amendment_readings`). N.º 7: barred until the later of the end of the mandate and two years
  after the failure.
* Art. 28: n.º 2 counts one third of the "membros", n.º 3 one third of the "vogais" (the conselho
  diretivo is the bastonário and 10 vogais, art. 26 n.º 1): different bases, both kept (note).
* Art. 30-A: composition 6 + 6 + 3 voting members; "maioria absoluta" of the 12 elected members for
  cooptation (7 votes); the composition satisfies the 40/40/20 split of Lei 2/2013 art. 15-A n.º 3
  (`supervisory_split_ok`, via `Ordens.splitOk`).
* Art. 32: only n.º 6 b) (honorary member: ≥ 25 years with merit, on proposal of the conselho diretivo,
  plenary session) is computable; the rest is competence.
* Art. 33 / 38: "maioria" = more votes for than against among those voting, the president's casting vote
  breaking a tie. Art. 33 n.º 8: sections deliberate with ≥ 3/5 of their members (3 of 4, 4 of 6).
* Art. 45 n.º 2 sends regional extraordinary sessions to "alínea d) do n.º 3 do artigo 20.º" (20 members
  "do próprio órgão"): read as 20 members of the regional assembly (note).
* Art. 46 e)/f): the plan/budget of year y and the accounts of year y − 1 are due by 1 March of y.
* Art. 51 n.º 5: the gender rule applies per list; by art. 53 n.º 2 all regional organs are on one
  single list, so the three-person mesa (art. 45 n.º 3), which alone could never meet 40 %
  (`Ordens.gender_feasible_iff`), raises no problem (note).
* Art. 52 n.º 1 "metade dos votos mais um" is read literally: 2w ≥ V + 2 with V the valid non-blank votes.
  N.º 3: a tie in the run-off elects nobody and nothing resolves it (`runoff_tie_elects_nobody`, note).
* Art. 61 n.º 2 "maioria dos votos" = strictly more votes than every other list (relative majority);
  proportional elections (arts. 30-A n.º 2, 31 n.º 2) are special rules and are not modelled here.
  The 10 business days run from the day no appeal is pending.
* Art. 62: months; ordinary mandate 48 months from 1 January; interim mandates end with the others
  (n.º 3); n.º 4 (mandate ends when the new organs take office) can extend a mandate past 31 December —
  a holdover, noted, not modelled as a violation of Lei 2/2013 art. 15 n.º 5.
* Art. 66: the qualitative elements ("pouco intensa", "séria", harm, prestige, serious injury, public
  health danger) are Bool inputs; the crime branches use the maximum prison term in months
  (≤ 36 → grave, > 36 → muito grave). Classes are checked from the most serious down. A "serious"
  violation with no harm, no prestige damage and no crime is in no class (`classification_gap`); a
  "pouco intensa" one that is a crime up to 3 years satisfies both leve and grave (`leve_grave_overlap`).
  Notes: the classes turn on judgment.

## Findings
* `bastonario_half_plus_one_stricter`, `half_plus_one_gap_iff`: depends on the reading. Art. 52
  n.º 1 elects whoever gets «metade dos votos mais um, validamente expressos». Lei 2/2013 art. 15
  n.º 9, which prevails over the statutes (art. 52 n.º 1 of that law), asks for «o regime previsto
  na Constituição para a eleição do Presidente da República, com as necessárias adaptações», and CRP
  art. 126 n.º 1 says «mais de metade dos votos validamente expressos».
  - «metade dos votos mais um» is arithmetic (V/2 + 1): it is stricter than the CRP rule. The two
    differ exactly when the number of valid votes V is odd and the leader has (V + 1)/2 votes, an
    absolute majority that does not elect and forces a second ballot (2 of 3, 501 of 1001);
  - it is the usual way to say absolute majority: the rule is the one of the CRP. No defect.
* `cdr_president_bypasses_seniority`, `cenf_regional_president_bypasses_seniority`: depends on the
  reading. Art. 51 n.º 4 (wording in force since 2024-04-01) asks five years of practice and a clean
  disciplinary record of whoever is elected «para vogais do conselho diretivo, do conselho de
  enfermagem, do conselho diretivo regional e do conselho de enfermagem regional». The presidents of
  the two regional councils (arts. 46 n.º 1, 49 n.º 1) are named neither there nor in n.º 3, and sit
  «por inerência» as vogais of the national conselho diretivo (art. 26 n.º 1) and conselho de
  enfermagem (art. 36 n.º 3).
  - «vogais» does not include the president: a nurse with no practice time, or with a past sanction,
    can be elected president of the regional council and so hold a national seat that n.º 4 denies
    to an elected vogal;
  - «vogais» means every elected member of those councils, the president included, or n.º 4 also
    binds whoever holds the seat «por inerência»: the five years are required. No defect.

## Left out
Art. 10 n.º 1 c) / n.º 5 minimum insurance conditions (portaria); art. 12 n.º 1 (reference to Lei 9/2009);
competences in arts. 19 n.º 1, 32 n.ºs 1–5 and 6 except b), 38 n.ºs 1–7, 46 n.º 2 except e), f);
art. 51 n.º 1 (voting methods); art. 56 n.ºs 1–2; art. 60 n.º 2 (appeal route). Lei 2/2013 art. 16 n.º 2
allows seniority conditions only for executive, disciplinary and supervisory organs and the president:
whether the conselho de enfermagem (art. 37: proposals, standards, opinions) is "executive" is left open.
The lifelong "nenhuma sanção disciplinar" condition of art. 51 n.ºs 3–4 is encoded as written.
-/

namespace Law.Acts.DL_104_1998.P013

open Law
open Law.Prazos (addC)

/-! ## Art. 10 — conditions for practice -/

/-- Source: DL 104/1998 [anexo] art. 10 n.º 1 (vigor 2024-04-01). The four conditions of practice. -/
structure PracticeConditions where
  cedulaValida : Bool
  inscritoSeccaoDomicilio : Bool
  seguroResponsabilidade : Bool
  quotasRegularizadas : Bool

/-- Source: DL 104/1998 [anexo] art. 10 n.º 1 (vigor 2024-04-01). All four conditions hold. -/
def conditionsMet (c : PracticeConditions) : Bool :=
  c.cedulaValida && c.inscritoSeccaoDomicilio && c.seguroResponsabilidade && c.quotasRegularizadas

/-- Source: DL 104/1998 [anexo] art. 10 n.º 2 (vigor 2024-04-01). Last day to regularize: 30 business
days after the day `failDay` on which a condition stopped holding. -/
def regularizationDeadline (biz : Nat → Bool) (failDay : Nat) : Nat := addC biz failDay 30

/-- Source: DL 104/1998 [anexo] art. 10 n.ºs 1–2 (vigor 2024-04-01). Practice on day `d` is lawful when
all conditions hold, or a condition is missing since `failDay` and the 30 business days have not run out. -/
def practiceLawful (biz : Nat → Bool) (c : PracticeConditions) (failDay d : Nat) : Bool :=
  conditionsMet c || (failDay ≤ d && d ≤ regularizationDeadline biz failDay)

/-- Source: DL 104/1998 [anexo] art. 10 n.º 3 (vigor 2024-04-01). The cédula is revalidated only while
the conditions that justified it still hold. -/
def cedulaRevalidated (periodDue pressupostosMantidos : Bool) : Bool := periodDue && pressupostosMantidos

/-- Source: DL 104/1998 [anexo] art. 10 n.º 5 (vigor 2024-04-01). Professional and multidisciplinary
societies must hold professional civil liability insurance. -/
def societyInsuranceOk (isProfOrMultiSociety hasInsurance : Bool) : Bool :=
  !isProfOrMultiSociety || hasInsurance

/-- The grace period always lasts at least 30 calendar days. -/
theorem grace_at_least_30_days (biz : Nat → Bool) (f : Nat) : f + 30 ≤ regularizationDeadline biz f :=
  Law.Prazos.addC_ge biz f 30

/-! ## Art. 12 — establishment -/

/-- Source: DL 104/1998 [anexo] art. 12 n.ºs 2–3 (vigor 1900-01-01). A professional acting within an
associative organisation in the home State identifies it in the recognition request; if the fact occurs
after the request (on `factDay`), the organisation is identified to the Ordem within 60 days. -/
def establishmentDisclosureOk (inOrganisation identifiedInRequest factAfterRequest : Bool)
    (factDay identDay : Option Nat) : Bool :=
  if !inOrganisation then true
  else if !factAfterRequest then identifiedInRequest
  else match factDay, identDay with
    | some f, some i => f ≤ i && i ≤ f + 60
    | _, _ => false

/-! ## Art. 15 — associative organisations of other Member States -/

/-- Source: DL 104/1998 [anexo] art. 15 n.ºs 1–2 (vigor 2024-04-01). A permanent representation of an
EU/EEA organisation is equated to a society of nurses when the voting capital belongs mostly to the
professionals (directly or through qualifying organisations); without share capital, when they hold the
majority of voting rights. -/
def equatedToNurseSociety (euOrEea hasCapital : Bool)
    (votingCapitalProf votingCapitalTotal votesProf votesTotal : Nat) : Bool :=
  euOrEea &&
    (if hasCapital then decide (2 * votingCapitalProf > votingCapitalTotal)
     else decide (2 * votesProf > votesTotal))

/-- Exactly half is not enough. -/
theorem half_capital_not_enough (t : Nat) (vp vt : Nat) :
    equatedToNurseSociety true true t (2 * t) vp vt = false := by
  simp [equatedToNurseSociety]

/-! ## Art. 17-A — members of organs who are employees -/

/-- Source: DL 104/1998 [anexo] art. 17-A n.º 1 a) (vigor 1900-01-01). Unpaid leave of an employed
member of an executive organ lasts at most the mandate. -/
def leaveOk (executive employed : Bool) (leaveDays mandateDays : Nat) : Bool :=
  executive && employed && leaveDays ≤ mandateDays

/-- Source: DL 104/1998 [anexo] art. 17-A n.º 1 b) (vigor 1900-01-01). Credit of 24 working days a
year, usable in half-days: at most 48 half-days, counted as effective service. -/
def creditOk (executive employed : Bool) (halfDaysUsedInYear : Nat) : Bool :=
  executive && employed && halfDaysUsedInYear ≤ 48

/-- Source: DL 104/1998 [anexo] art. 17-A n.º 2 (vigor 1900-01-01). Members of non-executive organs:
up to 24 justified absences a year; effective service except for pay. Returns (justified, paid). -/
def nonExecAbsence (absencesInYear : Nat) : Bool × Bool := (absencesInYear ≤ 24, false)

/-- Source: DL 104/1998 [anexo] art. 17-A n.ºs 3–4 (vigor 1900-01-01). The Ordem's notice to the employer:
at least five days ahead, or for extraordinary meetings as soon as convened (judgment input). -/
def employerNoticeOk (extraordinary sentPromptly : Bool) (noticeDay absenceDay : Nat) : Bool :=
  if extraordinary then sentPromptly else noticeDay + 5 ≤ absenceDay

/-! ## Art. 19 — conselho nacional de enfermeiros: binding referendum -/

/-- Source: DL 104/1998 [anexo] art. 19 n.º 1 m) and n.º 2 (vigor 2024-04-01). A referendum may be
called on proposal of the conselho diretivo after a favourable opinion of the conselho jurisdicional;
it binds if voters exceed half the members on the rolls, or if the proposal gets more than 66 % of
the votes with participation above 40 %. `m` members, `v` voters, `y` yes votes. -/
def referendumBinding (m v y : Nat) : Prop := 2 * v > m ∨ (100 * y > 66 * v ∧ 100 * v > 40 * m)

/-- Source: DL 104/1998 [anexo] art. 19 n.º 1 m) (vigor 2024-04-01). Preconditions to call it. -/
def referendumMayBeCalled (proposalByCD favourableCJ : Bool) : Bool := proposalByCD && favourableCJ

/-- Same rule as Lei 2/2013 art. 21 n.º 5 (as encoded in `Ordens.binding`). -/
theorem referendum_eq_lei2_2013 (m v y : Nat) :
    referendumBinding m v y ↔ Law.Profissoes.Ordens.binding m v y := Iff.rfl

/-! ## Art. 20 — sessions of the conselho nacional -/

/-- Source: DL 104/1998 [anexo] art. 20 n.º 1 (vigor 2024-04-01). Annual ordinary session by 31 March. -/
def annualSessionOk (y : Nat) (session : Date) : Bool :=
  session.y == y && decide (session ≤ ⟨y, 3, 31⟩)

/-- Source: DL 104/1998 [anexo] art. 20 n.º 2 (vigor 2024-04-01). Ordinary session by 30 May of the
third year of the quadrennium beginning on 1 January of year `q`. -/
def thirdYearSessionOk (q : Nat) (session : Date) : Bool :=
  session.y == q + 2 && decide (session ≤ ⟨q + 2, 5, 30⟩)

/-- Initiators of an extraordinary session. -/
inductive Initiator
  | mesaPresident
  | conselhoDiretivo
  | conselhoFiscal
  | members (signatories : Nat)

/-- Source: DL 104/1998 [anexo] art. 20 n.º 3 (vigor 2024-04-01). Valid initiative of an extraordinary
session: one of the three organs, or 20 effective members; plus the judgment "superiores interesses". -/
def extraordinaryInitiativeOk (superioresInteresses : Bool) : Initiator → Bool
  | .members k => superioresInteresses && 20 ≤ k
  | _ => superioresInteresses

/-- Source: DL 104/1998 [anexo] art. 20 n.º 5 (vigor 2024-04-01). Each member signs at most three
requests per calendar year. -/
def signaturesOk (requestsSignedInYear : Nat) : Bool := requestsSignedInYear ≤ 3

theorem sumL_ge_of_all (k : Nat) : ∀ l : List Nat, (∀ x ∈ l, k ≤ x) →
    k * l.length ≤ Law.Profissoes.Ordens.sumL l
  | [], _ => by simp [Law.Profissoes.Ordens.sumL]
  | x :: xs, h => by
    have hx := h x (by simp)
    have ih := sumL_ge_of_all k xs (fun y hy => h y (by simp [hy]))
    simp only [List.length_cons, Law.Profissoes.Ordens.sumL]
    rw [Nat.mul_succ]; omega

/-- With `n` members each signing ≤ 3 requests a year (total signatures ≤ 3n), and every valid member
request carrying ≥ 20 signatures, at most 3n/20 member-initiated sessions can be forced per year. -/
theorem extraordinary_requests_bound (n : Nat) (reqs : List Nat)
    (hvalid : ∀ k ∈ reqs, 20 ≤ k) (hsig : Law.Profissoes.Ordens.sumL reqs ≤ 3 * n) :
    20 * reqs.length ≤ 3 * n :=
  Nat.le_trans (sumL_ge_of_all 20 reqs hvalid) hsig

/-! ## Art. 22 — convocation -/

/-- Days and absolute hours of a convocation. -/
structure Convocation where
  requestDay : Nat
  convDay : Nat
  docsDay : Nat
  meetingDay : Nat
  convHour : Nat
  meetingHour : Nat

/-- Source: DL 104/1998 [anexo] art. 22 n.ºs 1–2 (vigor 2024-04-01). Ordinary sessions: ≥ 30 days'
notice, documents ≥ 8 days before. -/
def ordinaryConvocationOk (c : Convocation) : Prop :=
  c.convDay + 30 ≤ c.meetingDay ∧ c.docsDay + 8 ≤ c.meetingDay

/-- Source: DL 104/1998 [anexo] art. 22 n.ºs 2–3 (vigor 2024-04-01). Extraordinary sessions: convened
(after the request) for one of the 15 days after the request, ≥ 48 hours' notice, documents ≥ 8 days before. -/
def extraordinaryConvocationOk (c : Convocation) : Prop :=
  c.requestDay ≤ c.convDay ∧ c.requestDay < c.meetingDay ∧ c.meetingDay ≤ c.requestDay + 15 ∧
    c.convHour + 48 ≤ c.meetingHour ∧ c.docsDay + 8 ≤ c.meetingDay

/-- Read literally, n.º 1 also binds extraordinary sessions: then none can be validly convened. -/
theorem literal_extraordinary_impossible (c : Convocation) :
    ¬ (extraordinaryConvocationOk c ∧ ordinaryConvocationOk c) := by
  unfold extraordinaryConvocationOk ordinaryConvocationOk; omega

/-! ## Art. 23 — quorum and majorities of the conselho nacional -/

/-- Source: DL 104/1998 [anexo] art. 23 n.ºs 1–2 (vigor 2024-04-01). The session opens with half of the
`E` effective members present, or 30 minutes later with any number. -/
def sessionOpens (E present minutesAfter : Nat) : Bool :=
  decide (2 * present ≥ E) || decide (30 ≤ minutesAfter)

/-- Source: DL 104/1998 [anexo] art. 23 n.º 3 (vigor 2024-04-01). Validity of a deliberation. -/
def deliberationValid (formalities competence onAgenda : Bool) : Bool := formalities && competence && onAgenda

/-- Source: DL 104/1998 [anexo] art. 23 n.º 4 (vigor 2024-04-01). Change of agenda: ≥ 2/3 of effective
members present and approval by a majority of those present. -/
def agendaChangeOk (E present yes : Nat) : Prop := 3 * present ≥ 2 * E ∧ 2 * yes > present

/-- Source: DL 104/1998 [anexo] art. 23 n.º 5 (vigor 2024-04-01), reading A: 2/3 of all effective members. -/
def statuteAmendA (E _present yes : Nat) : Prop := 3 * yes ≥ 2 * E

/-- Source: DL 104/1998 [anexo] art. 23 n.º 5 (vigor 2024-04-01), reading B: 2/3 of the members present. -/
def statuteAmendB (_E present yes : Nat) : Prop := 3 * yes ≥ 2 * present

/-- Reading A implies reading B; under reading B, at a second-call session, 2 of 3 present members of
a 100-member council amend the Statute. -/
theorem statute_amendment_readings :
    (∀ E p y, p ≤ E → y ≤ p → statuteAmendA E p y → statuteAmendB E p y) ∧
    (sessionOpens 100 3 30 = true ∧ statuteAmendB 100 3 2 ∧ ¬ statuteAmendA 100 3 2) := by
  refine ⟨fun E p y h1 h2 h => by unfold statuteAmendA statuteAmendB at *; omega, by decide,
    by unfold statuteAmendB; omega, by unfold statuteAmendA; omega⟩

/-- Source: DL 104/1998 [anexo] art. 23 n.º 6 (vigor 2024-04-01). A session convened by members
(art. 20 n.º 3 d)) only takes place with ≥ 2/3 of the requesters present. -/
def memberSessionTakesPlace (requesters presentRequesters : Nat) : Prop :=
  3 * presentRequesters ≥ 2 * requesters

/-- Same day/month `n` years later, 29 February clamped. -/
def plusYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Source: DL 104/1998 [anexo] art. 23 n.º 7 (vigor 2024-04-01). A requester who failed to attend is
barred on day `d` until the end of the mandate and for at least two years. -/
def requesterBarred (failDay mandateEnd d : Date) : Bool :=
  decide (failDay ≤ d) && (decide (d ≤ mandateEnd) || decide (d < plusYears failDay 2))

/-- 20 requesters: 14 must attend. -/
theorem twenty_requesters_need_14 :
    memberSessionTakesPlace 20 14 ∧ ¬ memberSessionTakesPlace 20 13 := by
  unfold memberSessionTakesPlace; omega

/-! ## Art. 28 — conselho diretivo -/

/-- Source: DL 104/1998 [anexo] art. 28 n.º 1 (vigor 1900-01-01). At least one ordinary meeting a month. -/
def monthlyMeetingOk (meetingsInMonth : Nat) : Bool := 1 ≤ meetingsInMonth

/-- Source: DL 104/1998 [anexo] art. 28 n.ºs 2–3 (vigor 1900-01-01). Extraordinary meeting: president's
initiative or written request of one third of the `M` members (n.º 2); the president must convene when
one third of the `V` vogais ask in writing, stating the subject (n.º 3). -/
def cdExtraordinaryMayBeHeld (presidentInitiative : Bool) (M writtenRequesters : Nat) : Bool :=
  presidentInitiative || decide (3 * writtenRequesters ≥ M)

def cdPresidentMustConvene (V vogaisRequesting : Nat) (subjectStated : Bool) : Bool :=
  subjectStated && decide (3 * vogaisRequesting ≥ V)

/-! ## Art. 30-A — conselho de supervisão -/

/-- Source: DL 104/1998 [anexo] art. 30-A n.ºs 1, 3–4 (vigor 1900-01-01). Voting members: `a` elected
inscribed nurses, `b` elected non-inscribed academics, `c` co-opted non-inscribed; the provedor sits
without vote. -/
structure Supervisory where
  a : Nat
  b : Nat
  c : Nat

/-- Source: DL 104/1998 [anexo] art. 30-A n.º 1 (vigor 1900-01-01). 15 voting members: 6 + 6 + 3. -/
def Supervisory.valid (s : Supervisory) : Bool := s.a == 6 && s.b == 6 && s.c == 3

/-- Source: DL 104/1998 [anexo] art. 30-A n.º 1 c) (vigor 1900-01-01). Co-optation by absolute majority
of the members of a) and b). -/
def cooptationOk (s : Supervisory) (votes : Nat) : Prop := 2 * votes > s.a + s.b

/-- Source: DL 104/1998 [anexo] art. 30-A n.º 3 (vigor 1900-01-01). The president is chosen among the
non-inscribed members (b or c). -/
def presidentEligible (inscribed : Bool) : Bool := !inscribed

/-- The 6/6/3 composition meets Lei 2/2013 art. 15-A n.º 3 (odd size, 40/40/20); co-optation needs 7 of 12. -/
theorem supervisory_split_ok :
    Law.Profissoes.Ordens.splitOk 15 6 6 3 ∧ 15 % 2 = 1 ∧
    cooptationOk ⟨6, 6, 3⟩ 7 ∧ ¬ cooptationOk ⟨6, 6, 3⟩ 6 := by
  unfold Law.Profissoes.Ordens.splitOk cooptationOk; decide

/-! ## Art. 32 — conselho jurisdicional: honorary members -/

/-- Source: DL 104/1998 [anexo] art. 32 n.º 6 b) (vigor 2024-04-01). The plenary may confer the title of
honorary member, on proposal of the conselho diretivo, on nurses with ≥ 25 years of practice with merit. -/
def honoraryMemberOk (nurse proposalCD plenary assinalavelMerito : Bool) (yearsPractice : Nat) : Bool :=
  nurse && proposalCD && plenary && assinalavelMerito && 25 ≤ yearsPractice

/-! ## Arts. 33 and 38 — voting with casting vote -/

/-- Source: DL 104/1998 [anexo] art. 33 n.º 9 (vigor 1900-01-01) and art. 38 n.º 9 (vigor 2024-04-01).
Majority, the president having a casting vote. -/
def passesWithCasting (yes no : Nat) (presidentForYes : Bool) : Bool :=
  decide (yes > no) || (decide (yes = no) && presidentForYes)

/-- Source: DL 104/1998 [anexo] art. 33 n.ºs 6, 8 (vigor 1900-01-01). Sections of 4 and 6 vogais;
quorum three fifths of the members. -/
def sectionSize : Fin 2 → Nat
  | 0 => 4
  | 1 => 6

def sectionQuorum (size present : Nat) : Prop := 5 * present ≥ 3 * size

theorem section_quorums :
    sectionQuorum (sectionSize 0) 3 ∧ ¬ sectionQuorum (sectionSize 0) 2 ∧
    sectionQuorum (sectionSize 1) 4 ∧ ¬ sectionQuorum (sectionSize 1) 3 := by
  unfold sectionQuorum sectionSize; decide

/-- Source: DL 104/1998 [anexo] art. 38 n.º 8 (vigor 2024-04-01). On transversal matters the presidents
of the colleges of the specialties concerned join the conselho de enfermagem with a vote. -/
def cenfVoters (members collegePresidents : Nat) (transversal : Bool) : Nat :=
  members + if transversal then collegePresidents else 0

/-- With a casting vote, a tie never blocks a decision. -/
theorem casting_decides (y n : Nat) :
    passesWithCasting y n true = true ∨ passesWithCasting n y false = true ∨ y ≠ n := by
  by_cases h : y = n
  · subst h; left; simp [passesWithCasting]
  · exact Or.inr (Or.inr h)

/-! ## Art. 45 — regional assemblies -/

/-- Source: DL 104/1998 [anexo] art. 45 n.º 1 (vigor 2024-04-01). Annual ordinary meeting by 1 March of
year `y`, before the ordinary session of the conselho nacional. -/
def regionalAssemblyOk (y : Nat) (meeting cneSession : Date) : Bool :=
  meeting.y == y && decide (meeting ≤ ⟨y, 3, 1⟩) && decide (meeting < cneSession)

/-- Initiators of a regional extraordinary meeting. -/
inductive RegionalInitiator
  | assemblyPresident
  | cdrPresident
  | cfrPresident
  | members (signatories : Nat)

/-- Source: DL 104/1998 [anexo] art. 45 n.º 2 (vigor 2024-04-01). Valid initiative (the members route
via art. 20 n.º 3 d): 20 members). -/
def regionalExtraordinaryOk (interesses : Bool) : RegionalInitiator → Bool
  | .members k => interesses && 20 ≤ k
  | _ => interesses

/-- Source: DL 104/1998 [anexo] art. 45 n.ºs 3–5 (vigor 2024-04-01). Mesa of 1 president + 2
secretaries; deliberations valid only within competence and aims, and only recommendations. -/
def regionalMesaSize : Nat := 1 + 2

def regionalDeliberation (withinCompetence withinAims : Bool) : Bool × Bool :=
  (withinCompetence && withinAims, false)  -- (valid, binding on the Ordem)

/-- Every compliant regional assembly meeting precedes the latest admissible CNE annual session. -/
theorem regional_before_cne (y : Nat) (m : Date) (h : regionalAssemblyOk y m ⟨y, 3, 31⟩ = true) :
    annualSessionOk y ⟨y, 3, 31⟩ = true ∧ m < ⟨y, 3, 31⟩ := by
  simp [regionalAssemblyOk] at h
  refine ⟨?_, h.2⟩
  simp only [annualSessionOk, beq_self_eq_true, Bool.true_and, decide_eq_true_eq]
  exact Nat.le_refl _

/-! ## Art. 46 — conselho diretivo regional -/

/-- Source: DL 104/1998 [anexo] art. 46 n.º 1 (vigor 1900-01-01). Composition: president, secretary,
treasurer and two vogais. -/
inductive CdrRole | president | secretary | treasurer | vogal
  deriving DecidableEq

def cdrComposition : List CdrRole := [.president, .secretary, .treasurer, .vogal, .vogal]

/-- Source: DL 104/1998 [anexo] art. 46 n.º 2 e)–f) (vigor 1900-01-01). Plan and budget of year `y` and
accounts of year `y − 1` submitted to the regional assembly by 1 March of `y`. -/
def cdrDocumentsOk (y : Nat) (planSubmitted accountsSubmitted : Date) : Bool :=
  decide (planSubmitted ≤ ⟨y, 3, 1⟩) && decide (accountsSubmitted ≤ ⟨y, 3, 1⟩)

/-! ## Art. 51 — eligibility -/

/-- Seats in organs, as they matter for art. 51 n.ºs 3–4. -/
inductive Seat
  | bastonario | cjMember | supervisoryMember | cjrMember
  | cdVogal | cenfVogal | cdrVogal | cenfRegVogal
  | cdrPresident | cdrSecretary | cdrTreasurer | cenfRegPresident | other
  deriving DecidableEq

/-- Source: DL 104/1998 [anexo] art. 51 n.ºs 3–4 (vigor 2024-04-01). Minimum years of practice and
whether a clean disciplinary record is required, per elected seat. -/
def seniority : Seat → Nat × Bool
  | .bastonario | .cjMember | .supervisoryMember | .cjrMember => (10, true)
  | .cdVogal | .cenfVogal | .cdrVogal | .cenfRegVogal => (5, true)
  | _ => (0, false)

/-- Source: DL 104/1998 [anexo] art. 51 n.ºs 2–4 (vigor 2024-04-01). Eligibility to be elected to a seat:
effective member, valid cédula, full rights, plus the seniority and clean-record conditions. -/
def eligible (s : Seat) (effective cedula fullRights everSanctioned : Bool) (years : Nat) : Bool :=
  effective && cedula && fullRights && (seniority s).1 ≤ years && !((seniority s).2 && everSanctioned)

/-- Source: DL 104/1998 [anexo] art. 51 n.º 5 (vigor 2024-04-01). Each sex ≥ 40 % of a list of `n`
names with `w` women, unless the less-represented sex is below 20 % of the electorate. -/
def listGenderOk (n w : Nat) (minorityBelow20 : Bool) : Prop :=
  minorityBelow20 = true ∨ Law.Profissoes.Ordens.genderOk n w

/-- Source: DL 104/1998 [anexo] art. 26 n.º 1 (vigor 1900-01-01) and art. 36 n.º 3 (vigor 1900-01-01).
Ex officio seat in a national organ held by the holder of a regional seat. -/
def exOfficio : Seat → Option Seat
  | .cdrPresident => some .cdVogal
  | .cenfRegPresident => some .cenfVogal
  | _ => none

/-- Finding that depends on the reading: if «vogais» in art. 51 n.º 4 does not include the
president, a nurse with no years of practice and a past sanction can be elected president of a
regional conselho diretivo, and so sits as vogal of the national one, a seat to which that nurse
could not be elected. No defect if n.º 4 covers the president too. -/
theorem cdr_president_bypasses_seniority :
    eligible .cdrPresident true true true true 0 = true ∧ exOfficio .cdrPresident = some .cdVogal ∧
    eligible .cdVogal true true true true 0 = false ∧ eligible .cdVogal true true true false 4 = false := by
  decide

/-- Finding that depends on the same reading of «vogais»: the president of a regional conselho de
enfermagem, who is vogal of the national conselho de enfermagem «por inerência». -/
theorem cenf_regional_president_bypasses_seniority :
    eligible .cenfRegPresident true true true true 0 = true ∧
    exOfficio .cenfRegPresident = some .cenfVogal ∧
    eligible .cenfVogal true true true true 0 = false := by
  decide

/-- Within a regional conselho diretivo, the vogal needs 5 years; president, secretary and treasurer none. -/
theorem cdr_vogal_stricter_than_president (y : Nat) (sanc : Bool) :
    eligible .cdrVogal true true true sanc y = true → eligible .cdrPresident true true true sanc y = true := by
  cases sanc <;> simp [eligible, seniority]

/-! ## Art. 52 — election of the bastonário -/

/-- Source: DL 104/1998 [anexo] art. 52 n.º 1 (vigor 1900-01-01). Elected with half the valid
(non-blank) votes plus one, read literally: `w ≥ V/2 + 1`. -/
def bastonarioElected (w V : Nat) : Prop := 2 * w ≥ V + 2

/-- Source: Decreto de aprovação da Constituição - Diário da República 86/1976 [corpo] art. 126 n.º 1
(vigor 1997-10-05) «mais de metade dos votos validamente expressos, não se considerando como tal os votos
em branco», applied to direct elections of a bastonário by Lei 2/2013 [corpo] art. 15 n.º 9
(vigor 2023-04-27). -/
def crpMajority (w V : Nat) : Prop := 2 * w > V

/-- Source: DL 104/1998 [anexo] art. 52 n.ºs 2–3 (vigor 1900-01-01). Second ballot within 21 days of
the first, between the two most-voted candidates still running. -/
def runoffDateOk (firstBallot secondBallot : Nat) : Bool :=
  firstBallot < secondBallot && secondBallot ≤ firstBallot + 21

/-- Elected under art. 52, read arithmetically, implies elected under the CRP rule. -/
theorem bastonario_half_plus_one_stricter (w V : Nat) : bastonarioElected w V → crpMajority w V := by
  unfold bastonarioElected crpMajority; omega

/-- Finding that depends on the reading: if «metade dos votos mais um» is V/2 + 1, the two rules
differ exactly when V is odd and the leader has (V + 1)/2 votes. No defect if it means absolute
majority. -/
theorem half_plus_one_gap_iff (w V : Nat) :
    (crpMajority w V ∧ ¬ bastonarioElected w V) ↔ (V % 2 = 1 ∧ 2 * w = V + 1) := by
  unfold bastonarioElected crpMajority; omega

theorem half_plus_one_examples :
    crpMajority 2 3 ∧ ¬ bastonarioElected 2 3 ∧ crpMajority 501 1001 ∧ ¬ bastonarioElected 501 1001 := by
  unfold crpMajority bastonarioElected; omega

/-- Consistent with `Ordens.crp126` (the leader against the other candidates). -/
theorem crpMajority_eq_crp126 (w : Nat) (others : List Nat) :
    crpMajority w (w + Law.Profissoes.Ordens.sumL others) ↔ Law.Profissoes.Ordens.crp126 w others :=
  Iff.rfl

/-- In the two-candidate run-off a tie elects nobody (no tie-break rule exists). -/
theorem runoff_tie_elects_nobody (k : Nat) : ¬ bastonarioElected k (k + k) := by
  unfold bastonarioElected; omega

/-! ## Art. 53 — candidacies -/

/-- Source: DL 104/1998 [anexo] art. 53 n.ºs 4–5 (vigor 2024-04-01). Candidacies by 1 October of the last
year of the mandate begun on 1 January of `q` (year `q + 3`); at least 250 subscribers for national and 100
for regional organs. -/
def candidacyOk (national : Bool) (q : Nat) (submitted : Date) (subscribers : Nat) : Bool :=
  decide (submitted ≤ ⟨q + 3, 10, 1⟩) && (if national then 250 ≤ subscribers else 100 ≤ subscribers)

/-! ## Art. 56 — electoral assembly -/

/-- Source: DL 104/1998 [anexo] art. 56 n.º 3 (vigor 1900-01-01). Polling stations open ≥ 12 hours. -/
def pollingHoursOk (hoursOpen : Nat) : Bool := 12 ≤ hoursOpen

/-! ## Arts. 60–61 — complaints and proclamation -/

/-- Source: DL 104/1998 [anexo] art. 60 n.ºs 1, 3 (vigor 1900-01-01). Complaint within 5 business days
of the election, decided within 5 business days of its presentation. -/
def complaintInTime (biz : Nat → Bool) (electionDay filedDay : Nat) : Bool :=
  electionDay < filedDay && filedDay ≤ addC biz electionDay 5

def decisionDeadline (biz : Nat → Bool) (filedDay : Nat) : Nat := addC biz filedDay 5

/-- Source: DL 104/1998 [anexo] art. 61 n.º 1 (vigor 2024-04-01). Proclamation within 10 business days
of the day no appeal is pending. -/
def proclamationDeadline (biz : Nat → Bool) (noAppealsDay : Nat) : Nat := addC biz noAppealsDay 10

/-- Source: DL 104/1998 [anexo] art. 61 n.º 2 (vigor 2024-04-01). List `i` wins with more votes than every
other list. -/
def listWins (votes : List Nat) (i : Nat) : Prop :=
  i < votes.length ∧ ∀ j, j < votes.length → j ≠ i → votes.getD j 0 < votes.getD i 0

/-! ## Art. 62 — mandates -/

/-- Source: DL 104/1998 [anexo] art. 62 n.º 1 (vigor 1900-01-01). Four-year mandate from 1 January of
`q` to 31 December of `q + 3`. -/
def mandateStart (q : Nat) : Date := ⟨q, 1, 1⟩
def mandateEnd (q : Nat) : Date := ⟨q + 3, 12, 31⟩

/-- Source: DL 104/1998 [anexo] art. 62 n.ºs 2–3 (vigor 1900-01-01). A chain of consecutive mandates
(in months) is lawful when there are at most two and none exceeds the 48 months of the quadrennium;
an interim mandate starting in month `s` of the quadrennium lasts `48 − s`. -/
def mandatesOk (chain : List Nat) : Prop := chain.length ≤ 2 ∧ ∀ d ∈ chain, d ≤ 48

def interimLength (startMonth : Nat) : Nat := 48 - startMonth

/-- Every lawful chain satisfies Lei 2/2013 art. 15 n.º 5 (≤ 4 years, renewable once). -/
theorem mandates_meet_lei2_2013 (c : List Nat) (h : mandatesOk c) :
    Law.Profissoes.Ordens.lappMandateOk c := h

theorem interim_within_quadrennium (s : Nat) : interimLength s ≤ 48 := by
  unfold interimLength; omega

/-! ## Art. 64 — resignation and suspension -/

/-- Source: DL 104/1998 [anexo] art. 64 (vigor 1900-01-01). Suspension of functions on duly reasoned
grounds, requested to the president of the conselho jurisdicional, for at most six months. -/
def suspensionOk (requestedToCJPresident reasoned : Bool) (months : Nat) : Bool :=
  requestedToCJPresident && reasoned && months ≤ 6

/-! ## Art. 66 — disciplinary infractions -/

/-- Judgment inputs of art. 66 n.º 2. -/
structure InfractionFacts where
  violatesDuty : Bool
  slight : Bool            -- "de forma pouco intensa"
  serious : Bool           -- "de forma séria"
  harm : Bool              -- prejudice to the recipient of care or a third party
  prestige : Bool          -- puts the prestige of the profession at stake
  lifeOrSeriousInjury : Bool
  publicHealthDanger : Bool
  crimeMaxPrisonMonths : Option Nat   -- maximum prison term if the conduct is a crime punishable with prison

inductive Gravity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

/-- Source: DL 104/1998 [anexo] art. 66 n.º 2 c) (vigor 2024-04-01). -/
def isMuitoGrave (f : InfractionFacts) : Bool :=
  f.violatesDuty && (f.lifeOrSeriousInjury || f.publicHealthDanger ||
    match f.crimeMaxPrisonMonths with | some m => decide (36 < m) | none => false)

/-- Source: DL 104/1998 [anexo] art. 66 n.º 2 b) (vigor 2024-04-01). -/
def isGrave (f : InfractionFacts) : Bool :=
  f.violatesDuty && ((f.serious && (f.harm || f.prestige)) ||
    match f.crimeMaxPrisonMonths with | some m => decide (m ≤ 36) | none => false)

/-- Source: DL 104/1998 [anexo] art. 66 n.º 2 a) (vigor 2024-04-01). -/
def isLeve (f : InfractionFacts) : Bool :=
  f.violatesDuty && f.slight && !f.harm && !f.prestige

/-- Source: DL 104/1998 [anexo] art. 66 n.ºs 1–2 (vigor 2024-04-01). Classification, most serious first. -/
def classify (f : InfractionFacts) : Option Gravity :=
  if isMuitoGrave f then some .muitoGrave
  else if isGrave f then some .grave
  else if isLeve f then some .leve
  else none

/-- Source: DL 104/1998 [anexo] art. 66 n.º 3 (vigor 2024-04-01). Punishable for intent or negligence. -/
def punishable (f : InfractionFacts) (dolo negligencia : Bool) : Bool :=
  (classify f).isSome && (dolo || negligencia)

/-- A serious violation without harm, prestige damage or crime falls in no class. -/
theorem classification_gap :
    classify ⟨true, false, true, false, false, false, false, none⟩ = none := by decide

/-- A slight violation that is a crime punishable up to 3 years meets the leve and grave descriptions. -/
theorem leve_grave_overlap :
    let f : InfractionFacts := ⟨true, true, false, false, false, false, false, some 36⟩
    isLeve f = true ∧ isGrave f = true ∧ classify f = some .grave := by decide

/-- The crime branches split exactly at 3 years. -/
theorem crime_threshold (m : Nat) (b : Bool) :
    classify ⟨true, b, false, false, false, false, false, some m⟩ =
      if 36 < m then some .muitoGrave else some .grave := by
  by_cases h : 36 < m
  · simp [classify, isMuitoGrave, h]
  · simp [classify, isMuitoGrave, isGrave, h, Nat.le_of_not_lt h]

end Law.Acts.DL_104_1998.P013
