import Law.Common
import Law.Profissoes.Ordens

/-!
# Lei 112/2015 (Ordem dos Despachantes Oficiais), batch 013: transition, organs, elections, finances, inscription

## Articles formalized
* `[decreto]` art. 4 (elections within six months of entry into force; interim holders; transitional
  inscription of candidates already approved, within five years and subject to Estatuto art. 60.º of
  anexo I), art. 7 (entry into force 30 days after publication).
* `[anexo2]` (the Estatuto as republished by decreto art. 6, current text): art. 7 (organs elected by
  universal suffrage; four-year mandates renewable once), 9 (congress every four years, convened 90 days
  ahead), 12 (assembleia representativa convened at least 30 days ahead, content of the notice),
  14 (quorum, one-hour fallback, exception for member-requested meetings, at most three proxies),
  18 (extraordinary meetings: who may request), 19 (majorities), 20 (bastonário: eligibility, PR-style
  election), 24 (conselho diretivo meetings, quorum, casting vote), 25 (conselho deontológico composition),
  27 (conselho deontológico meetings, casting vote, delegation), 30-B (conselho de supervisão 2/2/1,
  co-option, president), 30-C (competences of the conselho de supervisão with their procedural
  conditions, A3ES 120-day opinion), 32 (lists: 60 days, 30 subscribers, suplentes, gender rule with the
  20 % exception), 34 (current management; possession within 30 days), 35 (interim elections), 49 and 50
  (internal referendum), 57–59 (budget, accounts, publication deadlines), 60 (inscription).
* Triaged: `[anexo2]` art. 2 (transitional provision of DL 173/98 itself, spent).
* Out-of-batch facts, each read from the DB in this session and carrying its own `Source:` line:
  publication date 2015-08-27 (DR header of the act); Estatuto anexo I (2015 text) art. 60.º n.º 2;
  Estatuto art. 16.º (matters d) regulations and f) referendum proposals), art. 17.º (ordinary assembleias in
  March and October), art. 22.º (conselho diretivo of five);
  CRP art. 126.º n.º 1 is reused through `Ordens.crp126`; Lei 2/2013 art. 15-A n.º 3 through
  `Ordens.splitOk`; Lei 2/2013 art. 21.º n.º 5 through `Ordens.binding`.

## Modelling choices and readings
* Days are calendar days (`Date.toDays`/`addDays`). "N dias após/a contar de X" ends on `X.addDays N`.
  "Até N dias antes de E" / "antecedência mínima de N dias" means `toDays E - toDays x ≥ N`.
  Months/years are calendar months (`addMonths`, day clamped to the month's length).
* Art. 19 n.º 1 "maioria de votos dos membros presentes e representados" is read literally as more than half
  of present + represented members (abstentions count against); n.º 2 "dois terços dos votos validamente
  expressos" excludes abstentions. `reinforced_weaker_than_ordinary` shows the consequence; under the
  alternative reading of n.º 1 (majority of votes cast) the reinforced rule always implies the ordinary one
  (`reinforced_implies_ordinary_votes_cast`). Kept as a note: the text admits both readings.
* Art. 14 n.º 3: two readings of "só se considera constituída validamente com a presença mínima de dois terços
  dos subscritores": (A) it only replaces the one-hour fallback of n.º 2 ("Excetua-se do disposto no número
  anterior"), (B) it is a necessary condition at any time. `ext_quorum_readings_differ` gives the cases.
  Quorum counts physically present members; proxies (n.º 4) count only for voting (art. 19 n.º 1).
* Art. 24 n.º 3 / 27 n.º 2 "votos favoráveis da maioria simples dos membros presentes, tendo o presidente voto
  de qualidade": more than half of those present vote yes, or an exact yes/no split with no abstentions
  decided by the chair's vote.
* Art. 20 n.º 2 "regime ... do Presidente da República": first round only (`Ordens.crp126`); the runoff
  (CRP art. 126.º n.ºs 2–3) is not modelled.
* Art. 32 n.º 5 is applied to a list as a whole (n.º 3: one list names candidates for several organs).
* Judgment facts (reconhecido mérito, falta grave, conformity checks, convictions) are `Bool` inputs.

## Findings
None.

## Notes (not findings)
* `transitional_route_void_if_stage_literal`: decreto art. 4 n.º 2 makes transitional inscription depend on
  "os requisitos previstos no artigo 60.º do Estatuto que consta do anexo I", whose n.º 2 b) requires
  attending the new "estágio de formação" and passing its exams. Read literally, the transitional route adds
  nobody beyond the ordinary one; read as referring to the academic requirement (n.º 2 a)) it grandfathers
  the old course. The purpose clearly favours the second reading. The route is in any case spent since
  2020-09-26 (`transitional_inscription_deadline`).
* `march_assembly_not_before_20th`: if the conselho diretivo and the conselho fiscal use their full deadlines
  (arts. 58.º n.ºs 1–2), the accounts with the fiscal council's report (an annex, art. 58.º n.º 5 b)) can be
  online 10 days ahead (art. 59.º) only for a March assembleia (art. 17.º) held on or after 20 March.
  October budget meeting: earliest 5 October (`october_assembly_not_before_5th`). Both windows are non-empty.
* `cooptation_blockable`: art. 30-B n.º 1 c) co-option by absolute majority of the four elected members can be
  blocked by either pair (2 against 2); the statute has no deadlock rule.
* `ar_suffrage_four_cs_members`: art. 7 n.º 1 ("quatro membros do conselho de supervisão") agrees with
  art. 30-B n.ºs 1–2 (2 + 2 elected).
* `congress_cycle_eq_mandate`: art. 9 n.º 1 (every four years) matches art. 7 n.º 2 (four-year mandates).
* Art. 35 n.º 2: whether a shortened interim mandate counts toward art. 7 n.º 2's single renewal is open;
  `interim_mandate_shorter` only bounds it by the running term.
* The conselho deontológico (art. 27) has no quorum rule, unlike the conselho diretivo (art. 24 n.º 2).

## Left out
Art. 12/18/49 formal requirements beyond those encoded (writing, agenda) are `Bool` inputs; art. 57 n.º 2 and
art. 58 n.º 3 (content of budget/accounts) are document-content rules encoded as `Bool` checklist inputs.
-/

namespace Law.Acts.Lei_112_2015.P013

open Law Law.Date Law.Profissoes

/-! ## 0. Calendar helpers and key dates -/

/-- Calendar months added to a date; the day is clamped to the target month's length. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let mm := t.m - 1 + k
  let y := t.y + mm / 12
  let m := mm % 12 + 1
  ⟨y, m, min t.d (daysInMonth y m)⟩

/-- Calendar years added to a date (29 February clamps to 28). -/
def addYears (t : Date) (k : Nat) : Date := addMonths t (12 * k)

/-- `x` is at least `n` days before `e`. -/
def atLeastBefore (x e : Date) (n : Nat) : Prop := x.toDays + n ≤ e.toDays

instance (x e : Date) (n : Nat) : Decidable (atLeastBefore x e n) := by
  unfold atLeastBefore; infer_instance

/-- Source: Lei 112/2015 [decreto] Diploma header (Diário da República n.º 167/2015, Série I de 2015-08-27):
publication date. -/
def publication : Date := ⟨2015, 8, 27⟩

/-- Source: Lei 112/2015 [decreto] art. 7 (vigor 1900-01-01). "A presente lei entra em vigor 30 dias após
a sua publicação." -/
def entryIntoForce : Date := publication.addDays 30

theorem entry_into_force_date : entryIntoForce = ⟨2015, 9, 26⟩ := by decide +kernel

/-! ## 1. Transitional provision (decreto art. 4) -/

/-- Source: Lei 112/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Elections of the organs of the Ordem
"deve obrigatoriamente ocorrer no prazo de seis meses após a entrada em vigor da presente lei". -/
def firstElectionDeadline : Date := addMonths entryIntoForce 6

/-- Source: Lei 112/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). The first elections are timely. -/
def firstElectionTimely (election : Date) : Prop :=
  entryIntoForce ≤ election ∧ election ≤ firstElectionDeadline

theorem first_election_deadline : firstElectionDeadline = ⟨2016, 3, 26⟩ := by decide +kernel

/-- New functions exercised in the interim period. -/
inductive InterimFunction | bastonario | conselhoFiscal | otherOrgan
  deriving DecidableEq, Repr

/-- Interim holders (old organs of the Câmara). -/
inductive InterimHolder
  | presidenteConselhoDiretivo
  | conselhoDeontologicoFiscalizadorWithROC   -- jointly with the ROC appointed by the conselho diretivo
  | currentHolders
  deriving DecidableEq, Repr

/-- Source: Lei 112/2015 [decreto] art. 4 n.º 1 (vigor 1900-01-01). Until the elections, functions are
"asseguradas interinamente pelos atuais titulares", the presidente do conselho diretivo acting as bastonário
and the conselho deontológico e fiscalizador with the ROC appointed by the conselho diretivo as conselho fiscal. -/
def interimHolder : InterimFunction → InterimHolder
  | .bastonario => .presidenteConselhoDiretivo
  | .conselhoFiscal => .conselhoDeontologicoFiscalizadorWithROC
  | .otherOrgan => .currentHolders

/-- Fields of higher education listed in the 2015 Estatuto. -/
inductive Field | economia | gestao | direito | relacoesInternacionais | comercioInternacional
  | logisticaAduaneira | other
  deriving DecidableEq, Repr

/-- Source: Lei 112/2015 [anexo] art. 60 n.º 2 (2015 Estatuto, anexo I, read from the DB block "Anexo I"):
licenciatura in Economia, Gestão/Administração de Empresas, Direito, Relações Internacionais, Comércio
Internacional, Logística e Aduaneira (or recognised foreign equivalent) and stage of six months with final exams. -/
def anexo1Art60 (licenciaturaField : Option Field) (newStageApproved : Bool) : Prop :=
  (match licenciaturaField with
   | some f => f ≠ .other
   | none => False) ∧ newStageApproved = true

instance (o : Option Field) (b : Bool) : Decidable (anexo1Art60 o b) := by
  unfold anexo1Art60; cases o <;> infer_instance

/-- Source: Lei 112/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Five-year window from entry into force. -/
def transitionalInscriptionDeadline : Date := addYears entryIntoForce 5

theorem transitional_inscription_deadline : transitionalInscriptionDeadline = ⟨2020, 9, 26⟩ := by decide +kernel

/-- Source: Lei 112/2015 [decreto] art. 4 n.º 2 (vigor 1900-01-01). Candidates approved in the old course
or equivalence test, not yet inscribed in the Câmara, may inscribe within five years if they meet art. 60.º
of anexo I. `literalStage` selects the reading of the cross-reference: `true` = the whole art. 60.º n.º 2
(including the new stage), `false` = only its academic requirement. -/
def transitionalInscription (literalStage : Bool) (approvedOldCourseOrEquiv alreadyInscribedCamara : Bool)
    (request : Date) (field : Option Field) (newStageApproved : Bool) : Prop :=
  approvedOldCourseOrEquiv = true ∧ alreadyInscribedCamara = false ∧
  entryIntoForce ≤ request ∧ request ≤ transitionalInscriptionDeadline ∧
  anexo1Art60 field (if literalStage then newStageApproved else true)

/-- Under the literal reading every transitional candidate already satisfies the ordinary route. -/
theorem transitional_route_void_if_stage_literal (a c : Bool) (r : Date) (f : Option Field) (s : Bool) :
    transitionalInscription true a c r f s → anexo1Art60 f s := by
  intro h; simpa using h.2.2.2.2

/-- Under the purposive reading it admits someone the ordinary route rejects. -/
theorem transitional_route_effective_purposive :
    transitionalInscription false true false ⟨2016, 1, 1⟩ (some .direito) false ∧
    ¬ anexo1Art60 (some .direito) false := by
  unfold transitionalInscription; decide +kernel

/-! ## 2. Elections and mandates (arts. 7, 9, 20, 32, 34, 35) -/

/-- Seats of the Ordem's organs. -/
inductive Seat
  | assembleiaRepresentativa | bastonario | conselhoDiretivo | conselhoDeontologico
  | conselhoFiscalElected | conselhoFiscalROC
  | supervisaoProfessional | supervisaoAcademic | supervisaoCoopted | provedor
  deriving DecidableEq, Repr

/-- Source: Lei 112/2015 [anexo2] art. 7 n.º 1 (vigor 2024-03-01). Elected by universal, direct, secret
suffrage: assembleia representativa, bastonário, conselho diretivo, conselho deontológico, conselho fiscal
except the ROC, and four members of the conselho de supervisão. -/
def electedBySuffrage : Seat → Bool
  | .assembleiaRepresentativa | .bastonario | .conselhoDiretivo | .conselhoDeontologico
  | .conselhoFiscalElected | .supervisaoProfessional | .supervisaoAcademic => true
  | .conselhoFiscalROC | .supervisaoCoopted | .provedor => false

/-- Source: Lei 112/2015 [anexo2] art. 7 n.º 2 (vigor 2024-03-01). Mandates of four years, "renovável
apenas por uma vez, para as mesmas funções": a candidacy is allowed if at most one earlier mandate was held
in the same functions. -/
def mandateYears : Nat := 4

def mayRunAgain (earlierMandatesSameFunctions : Nat) : Prop := earlierMandatesSameFunctions ≤ 1

/-- Source: Lei 112/2015 [anexo2] art. 30-B n.ºs 1–2 (vigor 2024-03-01). Seats of the voting conselho de
supervisão: 2 professional, 2 academic, 1 co-opted. -/
def supervisaoSeats : List Seat :=
  [.supervisaoProfessional, .supervisaoProfessional, .supervisaoAcademic, .supervisaoAcademic,
   .supervisaoCoopted]

/-- Art. 7 n.º 1 ("quatro membros do conselho de supervisão") agrees with art. 30-B. -/
theorem ar_suffrage_four_cs_members : (supervisaoSeats.filter electedBySuffrage).length = 4 := by decide

/-- Source: Lei 112/2015 [anexo2] art. 9 n.ºs 1 and 3 (vigor 1900-01-01). The congress (electoral assembly)
meets every four years and is convened by the presidente da mesa with 90 days' notice. -/
def congressCycleYears : Nat := 4

def congressConvocationOk (convocation congress : Date) (byPresidenteMesa : Bool) : Prop :=
  byPresidenteMesa = true ∧ convocation.toDays + 90 = congress.toDays

/-- Variant reading "com 90 dias de antecedência" as a minimum. -/
def congressConvocationAtLeast (convocation congress : Date) : Prop := atLeastBefore convocation congress 90

theorem congress_cycle_eq_mandate : congressCycleYears = mandateYears := rfl

/-- Source: Lei 112/2015 [anexo2] art. 32 n.º 1 (vigor 2024-03-01). Lists are admitted only if presented
to the presidente da mesa at least 60 days before the election and signed by at least 30 despachantes. -/
def listAdmissible (submitted election : Date) (subscribers : Nat) : Prop :=
  atLeastBefore submitted election 60 ∧ 30 ≤ subscribers

/-- With a 90-day convocation (art. 9 n.º 3), there are 30 days between convocation and the list deadline. -/
theorem list_window_after_convocation (c s e : Date) (h : c.toDays + 90 = e.toDays)
    (hs : atLeastBefore s e 60) (hcs : c.toDays ≤ s.toDays) : s.toDays ≤ c.toDays + 30 := by
  unfold atLeastBefore at hs; omega

/-- Source: Lei 112/2015 [anexo2] art. 32 n.º 4 (vigor 2024-03-01). Suplentes each admitted list must
present: 5 assembleia representativa, 2 conselho diretivo, 2 conselho deontológico (one independent, art. 25
n.º 4), 2 conselho de supervisão (one non-inscribed academic, art. 30-B n.º 1 b)), 1 conselho fiscal. -/
structure Suplentes where
  ar : Nat
  cd : Nat
  cdeont : Nat
  cdeontIndependent : Nat
  cs : Nat
  csAcademicNonMember : Nat
  cf : Nat

def suplentesOk (s : Suplentes) : Prop :=
  s.ar = 5 ∧ s.cd = 2 ∧ s.cdeont = 2 ∧ 1 ≤ s.cdeontIndependent ∧ s.cdeontIndependent ≤ s.cdeont ∧
  s.cs = 2 ∧ 1 ≤ s.csAcademicNonMember ∧ s.csAcademicNonMember ≤ s.cs ∧ s.cf = 1

/-- Source: Lei 112/2015 [anexo2] art. 32 n.º 5 (vigor 2024-03-01). Each sex at least 40 % of the list
(`n` candidates, `w` of one sex), unless the less represented sex is below 20 % of the electorate
(`e` electors, `minority` of them of that sex). -/
def genderOk (n w e minority : Nat) : Prop :=
  100 * minority < 20 * e ∨ Ordens.genderOk n w

/-- Without the exception the rule is exactly the shared Lei 2/2013 rule of `Ordens`. -/
theorem genderOk_no_exception (n w e m : Nat) (h : 20 * e ≤ 100 * m) :
    genderOk n w e m ↔ Ordens.genderOk n w := by
  unfold genderOk; constructor
  · rintro (h' | h')
    · omega
    · exact h'
  · exact Or.inr

/-- Read per organ, the conselho fiscal's two elected members plus its one suplente (3 names) can never meet
the rule outside the exception; hence the whole-list reading. -/
theorem cf_per_organ_gender_infeasible (w e m : Nat) (h : 20 * e ≤ 100 * m) : ¬ genderOk 3 w e m := by
  unfold genderOk Ordens.genderOk; omega

/-- Source: Lei 112/2015 [anexo2] art. 34 (vigor 1900-01-01). Outgoing holders stay in current management
until the new holders take office, which must happen within 30 days of the apuramento. -/
def possessionDeadline (apuramento : Date) : Date := apuramento.addDays 30

def possessionTimely (apuramento posse : Date) : Prop :=
  apuramento ≤ posse ∧ posse.toDays ≤ apuramento.toDays + 30

/-- Source: Lei 112/2015 [anexo2] art. 35 n.º 1 (vigor 1900-01-01). Interim elections are triggered when
the majority of the holders of an organ cease functions. -/
def interimElectionTriggered (organSize ceased : Nat) : Prop := 2 * ceased > organSize

/-- Source: Lei 112/2015 [anexo2] art. 35 n.º 2 (vigor 1900-01-01). Interim mandates end with the running
mandate of the other organs (term end in days). -/
def interimMandateEnd (runningTermEnd : Nat) (_interimStart : Nat) : Nat := runningTermEnd

theorem interim_mandate_shorter (termStart termEnd s : Nat) (h1 : termStart < s) (h2 : s ≤ termEnd) :
    interimMandateEnd termEnd s - s < termEnd - termStart := by
  unfold interimMandateEnd; omega

/-- Source: Lei 112/2015 [anexo2] art. 20 n.º 2 (vigor 1900-01-01). Only a member in full exercise of his
rights with at least eight years of practice may run for bastonário. -/
def bastonarioEligible (member fullRights : Bool) (yearsPractice : Nat) : Prop :=
  member = true ∧ fullRights = true ∧ 8 ≤ yearsPractice

/-- Source: Lei 112/2015 [anexo2] art. 20 n.º 2 (vigor 1900-01-01), applying "o regime previsto na
Constituição para a eleição do Presidente da República" = CRP art. 126.º n.º 1 (read): elected in the first
round with more than half of the valid votes, blanks excluded. -/
def bastonarioElectedFirstRound (w : Nat) (others : List Nat) : Prop := Ordens.crp126 w others

/-! ## 3. Assembleia representativa (arts. 12, 14, 18, 19) -/

/-- Source: Lei 112/2015 [anexo2] art. 12 (vigor 1900-01-01). Convened by the presidente da mesa at least
30 days ahead; the notice, sent to all members, contains the agenda, day, hour and place. -/
def arNoticeOk (byPresidente : Bool) (notice meeting : Date) (sentToAll hasAgenda hasDayHourPlace : Bool) :
    Prop :=
  byPresidente = true ∧ atLeastBefore notice meeting 30 ∧ sentToAll = true ∧ hasAgenda = true ∧
  hasDayHourPlace = true

/-- State of an assembleia representativa at a given moment. -/
structure ARSitting where
  members : Nat                 -- members of the assembleia representativa
  present : Nat                 -- physically present
  minutesAfterCall : Nat        -- minutes since the hour in the notice
  memberRequested : Bool        -- convened under art. 18 n.º 1 c)
  subscribers : Nat             -- signatories of the request
  subscribersPresent : Nat

/-- Source: Lei 112/2015 [anexo2] art. 14 n.ºs 1–3 (vigor 1900-01-01), reading (A): n.º 3 replaces only
the one-hour fallback of n.º 2. -/
def arConstitutedA (s : ARSitting) : Prop :=
  2 * s.present > s.members ∨
  (60 ≤ s.minutesAfterCall ∧
    (s.memberRequested = false ∨ 3 * s.subscribersPresent ≥ 2 * s.subscribers))

/-- Source: Lei 112/2015 [anexo2] art. 14 n.ºs 1–3 (vigor 1900-01-01), reading (B): for a member-requested
assembly two thirds of the subscribers is necessary in every case. -/
def arConstitutedB (s : ARSitting) : Prop :=
  (2 * s.present > s.members ∨ 60 ≤ s.minutesAfterCall) ∧
  (s.memberRequested = true → 3 * s.subscribersPresent ≥ 2 * s.subscribers)

/-- The readings coincide on ordinary assemblies. -/
theorem ext_quorum_readings_agree_ordinary (s : ARSitting) (h : s.memberRequested = false) :
    arConstitutedA s ↔ arConstitutedB s := by
  unfold arConstitutedA arConstitutedB; simp [h]

/-- They differ exactly when a majority is present at the hour but fewer than two thirds of the subscribers. -/
theorem ext_quorum_readings_differ :
    arConstitutedA ⟨100, 51, 0, true, 20, 5⟩ ∧ ¬ arConstitutedB ⟨100, 51, 0, true, 20, 5⟩ := by
  unfold arConstitutedA arConstitutedB; decide

/-- Reading (B) is the stricter one. -/
theorem ext_quorum_B_implies_A (s : ARSitting) : arConstitutedB s → arConstitutedA s := by
  unfold arConstitutedA arConstitutedB
  cases s.memberRequested <;> simp <;> omega

/-- Source: Lei 112/2015 [anexo2] art. 14 n.º 4 (vigor 1900-01-01). Each despachante present may represent
at most three members, credentials shown to the presidente da mesa before the meeting. -/
def proxiesOk (representedByEachPresent : List Nat) (credentialsShownBefore : Bool) : Prop :=
  credentialsShownBefore = true ∧ ∀ k ∈ representedByEachPresent, k ≤ 3

theorem proxies_at_most_four_votes_each (l : List Nat) (b : Bool) (h : proxiesOk l b) :
    Ordens.sumL l ≤ 3 * l.length := by
  obtain ⟨_, h⟩ := h
  induction l with
  | nil => simp [Ordens.sumL]
  | cons x xs ih =>
    simp only [Ordens.sumL, List.length_cons]
    have hx := h x (by simp)
    have := ih (fun k hk => h k (by simp [hk]))
    omega

/-- Who may request an extraordinary assembleia representativa. -/
inductive ExtraRequester
  | bastonario
  | council (membersPresent votesFor : Nat)     -- CD, CDeont, CS or CF after an express deliberation
  | members (signatories arMembers : Nat)

/-- Source: Lei 112/2015 [anexo2] art. 18 n.ºs 1–2 (vigor 2024-03-01). Request by the bastonário, by a
council deliberating expressly by simple majority, or by at least 20 % of the members; in writing with an
agenda. -/
def extraRequestValid (r : ExtraRequester) (inWriting hasAgenda : Bool) : Prop :=
  inWriting = true ∧ hasAgenda = true ∧
  match r with
  | .bastonario => True
  | .council p f => 2 * f > p
  | .members k n => 5 * k ≥ n

/-- Matters for art. 19 (from Estatuto art. 16). -/
inductive ARMatter | ordinary | regulation | referendumProposal
  deriving DecidableEq, Repr

/-- Source: Lei 112/2015 [anexo2] art. 19 n.ºs 1–2 (vigor 1900-01-01), with art. 16 d) "Votar os
regulamentos da Ordem" and f) "Votar as propostas de referendo interno" (art. 16, vigor 2024-03-01, read).
`base` = members present and represented; `yes`/`no` = valid votes. -/
def arPasses (m : ARMatter) (base yes no : Nat) : Prop :=
  match m with
  | .ordinary => 2 * yes > base
  | .regulation | .referendumProposal => 3 * yes ≥ 2 * (yes + no)

/-- With heavy abstention the "reinforced" majority passes where the ordinary one fails. -/
theorem reinforced_weaker_than_ordinary :
    arPasses .regulation 100 40 10 ∧ ¬ arPasses .ordinary 100 40 10 := by
  simp only [arPasses]; decide

/-- Under the alternative reading of n.º 1 (majority of votes cast), two thirds implies majority. -/
theorem reinforced_implies_ordinary_votes_cast (yes no : Nat) (h : 0 < yes + no)
    (h2 : 3 * yes ≥ 2 * (yes + no)) : 2 * yes > yes + no := by omega

/-! ## 4. Conselho diretivo and conselho deontológico (arts. 24, 25, 27) -/

/-- Source: Lei 112/2015 [anexo2] art. 22 n.º 1 (vigor 1900-01-01): bastonário, two vice-presidents, two
vogais. -/
def cdSize : Nat := 5

/-- Source: Lei 112/2015 [anexo2] art. 24 n.º 3 (vigor 1900-01-01) and art. 27 n.º 2 (vigor 1900-01-01).
Favourable votes of more than half of those present; on an exact split (no abstentions) the chair decides. -/
def chairCastingPasses (present yes no : Nat) (chairYes : Bool) : Prop :=
  2 * yes > present ∨ (yes = no ∧ yes + no = present ∧ chairYes = true)

/-- Source: Lei 112/2015 [anexo2] art. 24 n.º 1 (vigor 1900-01-01). Meets on the initiative of the
bastonário or of three members. -/
def cdConvened (byBastonario : Bool) (initiators : Nat) : Prop := byBastonario = true ∨ 3 ≤ initiators

/-- Source: Lei 112/2015 [anexo2] art. 24 n.º 2 (vigor 1900-01-01). Quorum: the bastonário (or substitute)
and a simple majority of the members. -/
def cdConstituted (bastonarioOrSubstitutePresent : Bool) (present : Nat) : Prop :=
  bastonarioOrSubstitutePresent = true ∧ 2 * present > cdSize

theorem cd_quorum_three : ∀ p, cdConstituted true p ↔ 3 ≤ p := by
  intro p; unfold cdConstituted cdSize
  exact ⟨fun h => by have := h.2; omega, fun h => ⟨rfl, by omega⟩⟩

/-- On a quorate CD, a tied vote is resolved by the bastonário. -/
theorem cd_tie_bastonario_decides :
    chairCastingPasses 4 2 2 true ∧ ¬ chairCastingPasses 4 2 2 false := by
  unfold chairCastingPasses; decide

/-- Source: Lei 112/2015 [anexo2] art. 25 n.ºs 1, 3, 4 (vigor 2024-03-01). Conselho deontológico of five
(president, two VPs, two vogais); president a member in full rights with ≥ 8 years; at least two
non-member personalities of recognised merit. -/
def cdeontSize : Nat := 5

def cdeontCompositionOk (presidentMember presidentFullRights : Bool) (presidentYears externals : Nat)
    (externalsMerit : Bool) : Prop :=
  presidentMember = true ∧ presidentFullRights = true ∧ 8 ≤ presidentYears ∧
  2 ≤ externals ∧ externals + 1 ≤ cdeontSize ∧ externalsMerit = true

theorem cdeont_externals_range (a b : Bool) (y e : Nat) (m : Bool) (h : cdeontCompositionOk a b y e m) :
    2 ≤ e ∧ e ≤ 4 := by
  unfold cdeontCompositionOk cdeontSize at h; omega

/-- Source: Lei 112/2015 [anexo2] art. 27 n.º 1 (vigor 1900-01-01). At least one meeting in each quarter. -/
def cdeontQuarterlyOk (meetingsPerQuarter : List Nat) : Prop :=
  meetingsPerQuarter.length = 4 ∧ ∀ k ∈ meetingsPerQuarter, 1 ≤ k

/-- Powers of the conselho deontológico for delegation purposes. -/
inductive DeontPower | disciplinaryOverOrganHolders | other
  deriving DecidableEq, Repr

/-- Source: Lei 112/2015 [anexo2] art. 27 n.º 3 (vigor 1900-01-01). Case-by-case delegation to any member,
except the disciplinary power over holders of the Ordem's organs. -/
def cdeontMayDelegate (caseByCase : Bool) : DeontPower → Prop
  | .disciplinaryOverOrganHolders => False
  | .other => caseByCase = true

/-! ## 5. Conselho de supervisão (arts. 30-B, 30-C) -/

/-- Source: Lei 112/2015 [anexo2] art. 30-B n.ºs 1, 3, 4 (vigor 2024-03-01). Five voting members: two
inscribed professionals with ≥ 8 years, two non-inscribed academics, one non-inscribed personality co-opted
by absolute majority of the four; the provedor sits ex officio without vote; the president is chosen among
the non-inscribed. -/
structure Supervisao where
  profYears : List Nat           -- years of practice of the professional representatives (inscribed)
  academicsNonInscribed : Nat
  cooptedNonInscribed : Bool
  cooptedMerit : Bool
  cooptationVotes : Nat          -- of the four elected members
  presidentInscribed : Bool

def supervisaoOk (s : Supervisao) : Prop :=
  s.profYears.length = 2 ∧ (∀ y ∈ s.profYears, 8 ≤ y) ∧ s.academicsNonInscribed = 2 ∧
  s.cooptedNonInscribed = true ∧ s.cooptedMerit = true ∧ 2 * s.cooptationVotes > 4 ∧
  s.cooptationVotes ≤ 4 ∧ s.presidentInscribed = false

/-- Matches the 40/40/20 split required by Lei 2/2013 art. 15-A n.º 3 (via `Ordens.splitOk`). -/
theorem supervisao_split : Ordens.splitOk 5 2 2 1 := by
  unfold Ordens.splitOk; decide

/-- Co-option needs three of the four: either pair can block it. -/
theorem cooptation_blockable (s : Supervisao) (h : s.cooptationVotes ≤ 2) : ¬ supervisaoOk s := by
  unfold supervisaoOk; omega

/-- Source: Lei 112/2015 [anexo2] art. 30-C d) (vigor 2024-03-01). Binding opinion of the A3ES "a emitir no
prazo de 120 dias a contar do pedido". -/
def a3esOpinionDue (request : Date) : Date := request.addDays 120

/-- Competences of art. 30-C with a procedural condition. -/
inductive CSAct
  | provedorProposal                         -- f)
  | provedorDismissal (faltaGrave heardCD : Bool)   -- g)
  | remunerationRegulation (proposedByAR : Bool)    -- j)
  | nonOverlapCheck (a3esOpinionGiven : Bool)       -- d)
  | otherCompetence                          -- a)–c), e), h), i), k)

/-- Source: Lei 112/2015 [anexo2] art. 30-C (vigor 2024-03-01). Conditions attached to the competences:
g) dismissal of the provedor only for "falta grave", after hearing the conselho diretivo; j) remuneration by
regulation "sob proposta da assembleia representativa"; d) after the A3ES binding opinion. -/
def csActValid : CSAct → Prop
  | .provedorProposal => True
  | .provedorDismissal fg h => fg = true ∧ h = true
  | .remunerationRegulation p => p = true
  | .nonOverlapCheck o => o = true
  | .otherCompetence => True

/-! ## 6. Internal referendum (arts. 49, 50) -/

inductive ReferendumProposer
  | conselhoDiretivo | conselhoDeontologico
  | arMembers (signatories arMembers : Nat)

/-- Source: Lei 112/2015 [anexo2] art. 49 n.ºs 1–3 (vigor 2024-03-01). Proposed by the conselho diretivo,
the conselho deontológico or 25 % of the members of the assembleia representativa; date fixed by the
conselho diretivo after the conselho de supervisão's conformity check; yes/no questions. -/
def referendumValid (p : ReferendumProposer) (csConformity yesNoQuestions : Bool) : Prop :=
  csConformity = true ∧ yesNoQuestions = true ∧
  match p with
  | .conselhoDiretivo | .conselhoDeontologico => True
  | .arMembers k n => 4 * k ≥ n

/-- Source: Lei 112/2015 [anexo2] art. 50 n.º 1 (vigor 2024-03-01). Binding if more than half of the
members vote, or the proposal gets more than 66 % with participation above 40 % (`m` members, `v` voters,
`y` yes votes). Identical to the Lei 2/2013 rule in `Ordens.binding`. -/
def referendumBinding (m v y : Nat) : Prop := 2 * v > m ∨ (100 * y > 66 * v ∧ 100 * v > 40 * m)

theorem referendumBinding_eq_framework : referendumBinding = Ordens.binding := rfl

/-- The member threshold to propose a referendum (25 %) is higher than to call an extraordinary assembly
(20 %, art. 18 n.º 1 c)). -/
theorem referendum_threshold_above_extra (k n : Nat) :
    referendumValid (.arMembers k n) true true → extraRequestValid (.members k n) true true := by
  simp [referendumValid, extraRequestValid]; omega

/-! ## 7. Budget, accounts, publication (arts. 57–59) -/

/-- Source: Lei 112/2015 [anexo2] art. 57 n.º 1 (vigor 1900-01-01). Budget project for year `y + 1` by
15 September of year `y`. -/
def budgetProjectDeadline (y : Nat) : Date := ⟨y, 9, 15⟩

/-- Source: Lei 112/2015 [anexo2] art. 57 n.º 3 (vigor 1900-01-01). Fiscal council opinion within 10 days
of presentation. -/
def budgetOpinionDeadline (presented : Date) : Date := presented.addDays 10

/-- Source: Lei 112/2015 [anexo2] art. 57 n.º 4 (vigor 1900-01-01). Annexes: justification, annual
financial execution regulation, fiscal council opinion. -/
def budgetAnnexesOk (justification execRegulation cfOpinion : Bool) : Prop :=
  justification = true ∧ execRegulation = true ∧ cfOpinion = true

/-- Source: Lei 112/2015 [anexo2] art. 58 n.º 1 (vigor 1900-01-01). Accounts of year `y` to the conselho
fiscal by the end of February of `y + 1`. -/
def accountsToCFDeadline (y : Nat) : Date := ⟨y + 1, 2, daysInMonth (y + 1) 2⟩

/-- Source: Lei 112/2015 [anexo2] art. 58 n.º 2 (vigor 1900-01-01). Fiscal council report within 10 days of
receipt. -/
def accountsReportDeadline (received : Date) : Date := received.addDays 10

/-- Source: Lei 112/2015 [anexo2] art. 58 n.ºs 3–5 (vigor 1900-01-01). Content of the accounts: budgeted vs
realised and deviations; negative deviations justified; annexes include the fiscal council's report. -/
def accountsContentOk (budgetVsActual negDeviationsJustified justifyingDocs cfReport : Bool) : Prop :=
  budgetVsActual = true ∧ negDeviationsJustified = true ∧ justifyingDocs = true ∧ cfReport = true

/-- Source: Lei 112/2015 [anexo2] art. 59 n.º 1 (vigor 1900-01-01). Budget proposal, accounts and annexes
online at least 10 days before the assembleia representativa. -/
def publishedInTime (online assembly : Date) : Prop := atLeastBefore online assembly 10

/-- Earliest assembly date compatible with art. 59 when every deadline of art. 58 is used in full. -/
def earliestAccountsAssembly (y : Nat) : Date :=
  (accountsReportDeadline (accountsToCFDeadline y)).addDays 10

/-- Source: Lei 112/2015 [anexo2] art. 17 n.ºs 1–2 (vigor 1900-01-01, read): accounts are approved in the
March assembly. With full use of the deadlines that assembly cannot be held before 20 March. -/
theorem march_assembly_not_before_20th :
    earliestAccountsAssembly 2023 = ⟨2024, 3, 20⟩ ∧ earliestAccountsAssembly 2024 = ⟨2025, 3, 20⟩ := by
  decide +kernel

/-- Source: Lei 112/2015 [anexo2] art. 17 n.º 3 (vigor 1900-01-01, read): budget in the October assembly;
earliest 5 October with full deadlines. -/
theorem october_assembly_not_before_5th :
    ((budgetOpinionDeadline (budgetProjectDeadline 2025)).addDays 10) = ⟨2025, 10, 5⟩ := by decide +kernel

/-! ## 8. Inscription (art. 60) -/

/-- Grounds for an application. -/
inductive InscriptionRoute
  | academic (degree : Bool) (courseApproved : Bool)              -- n.º 2
  | customsRepresentative (registeredAT : Bool) (yearsPractice : Nat)
      (qualityCertified : Bool) (customsMasterOrPhD : Bool)       -- n.º 3
  | authorisedEconomicOperator                                   -- n.º 4 a)
  | euEstablished                                                -- n.º 4 b)

/-- Bars of n.º 5, measured in days. -/
structure InscriptionBars where
  convictedRelevantCrime : Bool
  daysSinceFinalConviction : Nat
  interdictedOrSuspended : Bool

/-- Source: Lei 112/2015 [anexo2] art. 60 n.ºs 2–5 (vigor 2024-03-01). A natural person may apply under
n.º 2 (degree + six-month access course with final exams), n.º 3 (AT-registered customs representative with
three years' practice, or quality certification, or customs master/doctorate), n.º 4 (AEO for simplifications
or EU-established representative); in every case not within two years of a final conviction for the listed
crimes, nor while interdicted or suspended. Two years read as 730 days. -/
def inscriptionAdmissible (naturalPerson : Bool) (r : InscriptionRoute) (b : InscriptionBars) : Prop :=
  naturalPerson = true ∧
  (match r with
   | .academic d c => d = true ∧ c = true
   | .customsRepresentative reg y q m => reg = true ∧ (3 ≤ y ∨ q = true ∨ m = true)
   | .authorisedEconomicOperator => True
   | .euEstablished => True) ∧
  (b.convictedRelevantCrime = true → 730 ≤ b.daysSinceFinalConviction) ∧
  b.interdictedOrSuspended = false

/-- Source: Lei 112/2015 [anexo2] art. 60 n.ºs 1 and 6 (vigor 2024-03-01). Only inscribed natural persons
use the title; once inscribed, the global guarantee may be used whatever the form of practice. -/
def mayUseTitle (naturalPerson inscribed : Bool) : Prop := naturalPerson = true ∧ inscribed = true

def mayUseGlobalGuarantee (inscribed : Bool) : Prop := inscribed = true

/-- The n.º 5 bar overrides every route ("Em qualquer caso"). -/
theorem interdiction_bars_all_routes (np : Bool) (r : InscriptionRoute) (b : InscriptionBars)
    (h : b.interdictedOrSuspended = true) : ¬ inscriptionAdmissible np r b := by
  unfold inscriptionAdmissible; simp [h]

/-- The n.º 4 routes require neither a degree nor the access course. -/
theorem aeo_route_no_degree :
    inscriptionAdmissible true .authorisedEconomicOperator ⟨false, 0, false⟩ ∧
    ¬ inscriptionAdmissible true (.academic false true) ⟨false, 0, false⟩ := by
  unfold inscriptionAdmissible; decide

end Law.Acts.Lei_112_2015.P013
