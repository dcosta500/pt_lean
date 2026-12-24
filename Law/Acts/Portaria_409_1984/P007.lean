import Law.Common

/-!
# Portaria 409/1984: departmental regulation (Anexo I), articles 4, 6, 7, 8, 10, 16, 26, 27 (batch 007)

## Articles formalized
* 4 n.º 1: each section must include at least one professor.
* 6: composition of the conselho de departamento (permanent categories of n.º 2, cap of n.º 3 on non-permanent
  members), eligibility and 2-year term of the president (n.º 4), substitute president (n.º 5), convocation (n.º 6).
* 7: election of the non-permanent members: November (n.º 1), convener (n.º 2), 8 days' notice (n.º 3), ballot
  limited to the number of vacancies (n.º 4), re-vote on ties at the cut-off (n.º 5), term start/end (n.º 6).
* 8: election of the president: December, after the non-permanent members take office (n.º 1), 8 days' notice
  (n.º 2), absolute majority of members in office (n.º 3), run-off between the 2 most voted (n.º 4), taking office
  within the 8 following days (n.º 5), new election within 10 days of a vacancy or of 3 months of absence (n.º 6),
  incompatibility (n.º 7).
* 10: comissão coordenadora allowed only above 8 members (n.º 1), composition and one-third cap (n.º 2),
  non-delegable powers of art. 9 a), b), f), s) (n.º 3).
* 16: conselho de secção (optional, plenary decides, composition covering all disciplines, ratified by the
  conselho de departamento) and coordinator (professor elected by the plenary for 2 years).
* 26: quorum (majority of members), simple majority, secret ballot for elections/dismissals of individuals.
* 27: transitional deadlines (30 days after publication; 15 days after the election of the conselho).

## Modelling choices and readings
* Seniority, categories, full-time service, presence and votes are inputs. "Professor" = catedrático, associado
  or auxiliar (convidados included, as art. 6 n.º 2 says). Higher category rank: catedrático > associado > auxiliar.
* "Antecedência mínima de 8 dias" (arts. 7 n.º 3, 8 n.º 2): at least 8 calendar days between notice and election.
  "Nos 8 dias imediatos" (art. 8 n.º 5): from the day after the election to election + 8.
* Art. 6 n.º 3 "não poderá ser superior a um terço": exact rational comparison `3·np ≤ p`; same in art. 10 n.º 2 c).
* Art. 6 n.º 6 "metade dos seus membros": at least half (`2·r ≥ n`).
* Art. 26 n.º 1 "maioria dos seus membros": strictly more than half of all members; n.º 2 "maioria simples":
  more votes for than against. Art. 8 n.º 3 is a special rule (majority of members in office, not of votes cast);
  `art8_abs_majority_implies_simple` shows it is always at least as demanding, `art8_unique_abs_majority` that at
  most one candidate can reach it.
* Art. 8 n.º 6 "termo de um período de 3 meses de ausência": calendar months, day clamped to month end.
* Art. 27: publication date 1984-06-26 (DR n.º 146/1984, from the DB header). The rule is spent (1984) but is a
  deadline with a trigger, so it is formalized.
* Art. 10 n.º 3 cites art. 9 alíneas; art. 9 (read from the DB) lists a)–t) (no k)); only the letters are encoded.

## Findings
* Art. 7 n.º 2: the fallback convener is «o membro permanente mais antigo na categoria mais elevada
  do Departamento não incluído nas categorias definidas no n.º 2 do artigo 6.º». Art. 6 n.º 2 (as
  rectified by the Declaração of 1984-08-31, which the DB shows for art. 6; the pre-rectification
  text is not in the DB) defines the permanent members exactly by those categories, so no permanent
  member lies outside them: the cross-reference leaves the group of substitutes always empty, and
  art. 7 n.º 2 names nobody when the president is missing or impeded (`art7_n2_fallback_empty`,
  `art7_n2_no_convener_without_president`). Two other rules limit the effect. When the president
  is absent or temporarily impeded, art. 6 n.º 5 says that «o conselho será presidido pelo
  professor mais antigo da categoria mais elevada do Departamento», in full-time service: it gives
  who presides, not who convenes. A vacancy and a long absence have their own rule, art. 8 n.º 6
  («Nos casos de vacatura do cargo de presidente do conselho de departamento, bem como no termo de
  um período de 3 meses de ausência»): a new president is elected within 10 days.

## Notes (not findings)
* Art. 8 n.º 4: a tie in the run-off is not resolved (no rule like art. 7 n.º 5); `art8_n4_runoff`
  returns `none` (`art8_runoff_tie_undecided`). General administrative law may fill this; left as
  a note.
* Art. 8 n.º 6 requires the new election within 10 days "nos termos do presente artigo", while n.º 1 places the
  election in December; n.º 6 is read as the special timing rule for vacancies and for the end of 3
  months of absence.

## Left out
* Art. 4 n.º 2 (team placement "mais adequados") is judgment and not encoded beyond the section rule.
* Art. 27 n.º 3 has no deadline: only the ordering (after the comissão executiva is elected) is encoded.
-/

namespace Law.Acts.Portaria_409_1984.P007
open Law

/-! ## Shared vocabulary -/

/-- Staff category in the department. -/
inductive Category
  | catedratico
  | associado
  | auxiliar
  | investigadorDoutorado
  | outroDocente              -- other teaching staff (assistants, etc.)
  | investigadorNaoDoutorado
  deriving DecidableEq, Repr

/-- Professor categories (convidados included). -/
def Category.isProfessor : Category → Bool
  | .catedratico | .associado | .auxiliar => true
  | _ => false

/-- Rank for "categoria mais elevada" among professors. -/
def Category.rank : Category → Nat
  | .catedratico => 3
  | .associado => 2
  | .auxiliar => 1
  | _ => 0

/-- A member of the department. -/
structure Member where
  cat : Category
  /-- Seniority in the category (larger = older). -/
  seniority : Nat
  fullTime : Bool
  deriving DecidableEq, Repr

/-! ## Art. 4 -/

/-- Source: Portaria 409/1984 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Each section includes at least 1 professor. -/
def art4_sectionValid (sectionMembers : List Member) : Bool :=
  sectionMembers.any (fun m => m.cat.isProfessor)

/-! ## Art. 6 -/

/-- Source: Portaria 409/1984 [anexo] art. 6 n.º 2 (vigor 1984-08-31). Categories that make a permanent member. -/
def art6_n2_permanentCategory : Category → Bool
  | .catedratico | .associado | .auxiliar | .investigadorDoutorado => true
  | _ => false

/-- Permanent member per art. 6 n.º 2. -/
def Member.isPermanent (m : Member) : Bool := art6_n2_permanentCategory m.cat

/-- Source: Portaria 409/1984 [anexo] art. 6 n.º 3 (vigor 1984-08-31). Non-permanent members ≤ one third of
the permanent ones. -/
def art6_n3_capOk (permanent nonPermanent : Nat) : Bool := 3 * nonPermanent ≤ permanent

/-- Source: Portaria 409/1984 [anexo] art. 6 n.º 3 (vigor 1984-08-31). Term of the non-permanent members (years). -/
def art6_n3_nonPermanentTermYears : Nat := 2

/-- Source: Portaria 409/1984 [anexo] art. 6 n.º 4 (vigor 1984-08-31). President: catedrático or associado in
service in the Department. -/
def art6_n4_presidentEligible (m : Member) (inServiceInDept : Bool) : Bool :=
  (m.cat == .catedratico || m.cat == .associado) && inServiceInDept

/-- Source: Portaria 409/1984 [anexo] art. 6 n.º 4 (vigor 1984-08-31). Term of the president (years). -/
def art6_n4_presidentTermYears : Nat := 2

/-- `a` outranks-or-equals `b`: higher category, or same category and at least as senior. -/
def Member.atLeast (a b : Member) : Bool :=
  b.cat.rank < a.cat.rank || (b.cat.rank == a.cat.rank && b.seniority ≤ a.seniority)

/-- Source: Portaria 409/1984 [anexo] art. 6 n.º 5 (vigor 1984-08-31). Acting president in the president's
absence: the most senior professor of the highest category in full-time service. -/
def art6_n5_isSubstitute (ms : List Member) (m : Member) : Bool :=
  let pool := ms.filter (fun x => x.cat.isProfessor && x.fullTime)
  pool.contains m && pool.all (fun x => m.atLeast x)

/-- Source: Portaria 409/1984 [anexo] art. 6 n.º 6 (vigor 1984-08-31). Valid convocation: initiative of the
president or of half of the members, signed by the president, with agenda, date, time and place. -/
def art6_n6_meetingValid (members requesters : Nat) (presidentInitiative signedByPresident
    agendaDateTimePlace : Bool) : Bool :=
  (presidentInitiative || decide (2 * requesters ≥ members)) && signedByPresident && agendaDateTimePlace

/-! ## Art. 7 -/

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Election of non-permanent members in November. -/
def art7_n1_monthOk (election : Date) : Bool := election.m == 11

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Fallback convener pool, read literally:
permanent members not included in the categories of art. 6 n.º 2. -/
def art7_n2_fallbackPool (ms : List Member) : List Member :=
  ms.filter (fun m => m.isPermanent && !art6_n2_permanentCategory m.cat)

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Convener: the president, or if missing or
impeded, the most senior member of the highest category of the fallback pool. -/
def art7_n2_convener (president : Option Member) (ms : List Member) : Option Member :=
  match president with
  | some p => some p
  | none =>
    let pool := art7_n2_fallbackPool ms
    pool.find? (fun m => pool.all (fun x => m.atLeast x))

/-- Finding: the cross-reference of art. 7 n.º 2 to art. 6 n.º 2 leaves the group of substitutes
always empty. -/
theorem art7_n2_fallback_empty (ms : List Member) : art7_n2_fallbackPool ms = [] := by
  unfold art7_n2_fallbackPool
  induction ms with
  | nil => rfl
  | cons m t ih =>
    simp only [List.filter, Member.isPermanent]
    cases art6_n2_permanentCategory m.cat <;> simp

/-- Finding: without a president, art. 7 n.º 2 names nobody to convene the election of the
non-permanent members. The substitute of art. 6 n.º 5 is not part of this definition. -/
theorem art7_n2_no_convener_without_president (ms : List Member) :
    art7_n2_convener none ms = none := by
  simp [art7_n2_convener, art7_n2_fallback_empty]

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 3 (vigor 1900-01-01). Announcement at least 8 days before. -/
def art7_n3_noticeOk (announced election : Date) : Bool :=
  announced.toDays + 8 ≤ election.toDays

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 4 (vigor 1900-01-01). Secret ballot; at most as many choices as
vacancies. -/
def art7_n4_ballotValid (secret : Bool) (choices vacancies : Nat) : Bool :=
  secret && decide (choices ≤ vacancies)

/-- A candidate with `x` votes is tied at the cut-off: fewer than `v` candidates beat it, but more than `v` have at
least its votes. -/
def tiedAtCutoff (votes : List Nat) (v x : Nat) : Bool :=
  decide ((votes.filter (· > x)).length < v) && decide (v < (votes.filter (· ≥ x)).length)

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 5 (vigor 1900-01-01). A new vote among the tied candidates is
needed when a tie straddles the last vacancy. -/
def art7_n5_revoteNeeded (votes : List Nat) (vacancies : Nat) : Bool :=
  votes.any (tiedAtCutoff votes vacancies)

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 5 (vigor 1900-01-01). Candidates in the re-vote: those tied at
the cut-off (by vote count). -/
def art7_n5_revoteCandidates (votes : List Nat) (vacancies : Nat) : List Nat :=
  votes.filter (tiedAtCutoff votes vacancies)

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Elected members take office the day after
the election. -/
def art7_n6_termStart (election : Date) : Date := election.addDays 1

/-- Source: Portaria 409/1984 [anexo] art. 7 n.º 6 (vigor 1900-01-01). Members are in office from the day after
their election until the day new non-permanent members are elected (exclusive). -/
def art7_n6_inOffice (election : Date) (nextElection : Option Date) (t : Date) : Bool :=
  decide ((art7_n6_termStart election).toDays ≤ t.toDays) &&
    (match nextElection with
     | none => true
     | some e => decide (t.toDays < e.toDays))

/-! ## Art. 8 -/

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 1 (vigor 1900-01-01). President elected in December, after the
non-permanent members took office. -/
def art8_n1_dateOk (nonPermanentStart election : Date) : Bool :=
  election.m == 12 && decide (nonPermanentStart.toDays ≤ election.toDays)

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 2 (vigor 1900-01-01). Convocation sent at least 8 days before,
stating date, time and place. -/
def art8_n2_noticeOk (sent session : Date) (dateTimePlace : Bool) : Bool :=
  decide (sent.toDays + 8 ≤ session.toDays) && dateTimePlace

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 3 (vigor 1900-01-01). First round: elected with the absolute
majority of the members in effective office. -/
def art8_n3_electedFirstRound (votes membersInOffice : Nat) : Bool :=
  decide (2 * votes > membersInOffice)

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 4 (vigor 1900-01-01). Run-off between the 2 most voted: more
votes wins; `none` on a tie (not regulated). Returns `true` for the first candidate. -/
def art8_n4_runoff (votesA votesB : Nat) : Option Bool :=
  if votesA > votesB then some true else if votesB > votesA then some false else none

/-- Note: a run-off tie is left undecided by art. 8 n.º 4. -/
theorem art8_runoff_tie_undecided (n : Nat) : art8_n4_runoff n n = none := by
  simp [art8_n4_runoff]

/-- At most one candidate can reach the absolute majority of art. 8 n.º 3 (each member votes once). -/
theorem art8_unique_abs_majority (a b n : Nat) (hab : a + b ≤ n)
    (ha : art8_n3_electedFirstRound a n = true) : art8_n3_electedFirstRound b n = false := by
  simp [art8_n3_electedFirstRound] at *
  omega

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 5 (vigor 1900-01-01). Taking office before the presidente do
conselho directivo in the 8 days following the election. -/
def art8_n5_possessionOk (election possession : Date) : Bool :=
  decide (election.toDays + 1 ≤ possession.toDays) && decide (possession.toDays ≤ election.toDays + 8)

/-- Add calendar months, clamping the day to the month's end. -/
def addMonths (t : Date) (k : Nat) : Date :=
  let z := t.m - 1 + k
  let y := t.y + z / 12
  let m := z % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 6 (vigor 1900-01-01). Trigger of a new election: the vacancy
date, or the end of 3 months of absence. -/
def art8_n6_trigger (vacancy : Option Date) (absenceStart : Option Date) : Option Date :=
  match vacancy with
  | some v => some v
  | none => absenceStart.map (fun a => addMonths a 3)

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 6 (vigor 1900-01-01). The new election is held in the 10 days
following the trigger; the new president only completes the predecessor's mandate. -/
def art8_n6_electionInTime (trigger election : Date) : Bool :=
  decide (trigger.toDays + 1 ≤ election.toDays) && decide (election.toDays ≤ trigger.toDays + 10)

/-- Source: Portaria 409/1984 [anexo] art. 8 n.º 7 (vigor 1900-01-01). Incompatible with presiding over other
university management bodies. -/
def art8_n7_compatible (presidesOtherBody : Bool) : Bool := !presidesOtherBody

/-! ## Art. 10 -/

/-- Source: Portaria 409/1984 [anexo] art. 10 n.º 1 (vigor 1900-01-01). The coordinating committee may be used only
when the conselho has more than 8 members. -/
def art10_n1_committeeAllowed (members : Nat) : Bool := decide (members > 8)

/-- Source: Portaria 409/1984 [anexo] art. 10 n.º 2 (vigor 1900-01-01). Composition: the president, one full-time
professor elected per section, and elected non-permanent docentes not exceeding one third of the other members. -/
def art10_n2_compositionOk (sections sectionProfsFullTime docentes : Nat) : Bool :=
  decide (sectionProfsFullTime = sections) && decide (3 * docentes ≤ 1 + sections)

/-- With `s` sections, the number of elected docentes is at most `(1 + s) / 3` (so none with one section). -/
theorem art10_n2_docentes_bound (s p d : Nat) (h : art10_n2_compositionOk s p d = true) :
    d ≤ (1 + s) / 3 := by
  simp [art10_n2_compositionOk] at h
  omega

/-- Source: Portaria 409/1984 [anexo] art. 9 (vigor 1900-01-01). The alíneas a)–t) of the powers of the conselho
de departamento (letters only). -/
inductive Art9Item
  | a | b | c | d | e | f | g | h | i | j | l | m | n | o | p | q | r | s | t
  deriving DecidableEq, Repr

/-- Source: Portaria 409/1984 [anexo] art. 10 n.º 3 (vigor 1900-01-01). Powers delegable to the committee: all the
conselho decides to delegate, except art. 9 a), b), f), s). -/
def art10_n3_delegable (item : Art9Item) (conselhoDelegates : Bool) : Bool :=
  conselhoDelegates && match item with
    | .a | .b | .f | .s => false
    | _ => true

/-! ## Art. 16 -/

/-- Source: Portaria 409/1984 [anexo] art. 16 n.º 2 e n.º 3 (vigor 1900-01-01). The conselho de secção is
constituted only if the plenary so decides, its composition covers every discipline of the section, and the
conselho de departamento ratifies it. -/
def art16_sectionCouncilConstituted (plenaryDecides : Bool) (sectionDisciplines covered : List Nat)
    (ratified : Bool) : Bool :=
  plenaryDecides && sectionDisciplines.all (fun d => covered.contains d) && ratified

/-- Source: Portaria 409/1984 [anexo] art. 16 n.º 4 (vigor 1900-01-01). Coordinator: a professor elected by the
plenary of the section's members. -/
def art16_n4_coordinatorEligible (m : Member) (electedByPlenary : Bool) : Bool :=
  m.cat.isProfessor && electedByPlenary

/-- Source: Portaria 409/1984 [anexo] art. 16 n.º 4 (vigor 1900-01-01). Coordinator term (years). -/
def art16_n4_termYears : Nat := 2

/-! ## Art. 26 -/

/-- Source: Portaria 409/1984 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Quorum: majority of the members present. -/
def art26_n1_quorum (members present : Nat) : Bool := decide (2 * present > members)

/-- Source: Portaria 409/1984 [anexo] art. 26 n.º 2 (vigor 1900-01-01). Approval by simple majority. -/
def art26_n2_approved (favour against : Nat) : Bool := decide (favour > against)

/-- Source: Portaria 409/1984 [anexo] art. 26 n.º 1 a n.º 3 (vigor 1900-01-01). A deliberation is valid with
quorum and simple majority; elections and dismissals of individuals also need a secret ballot. -/
def art26_valid (members present favour against : Nat) (aboutIndividual secretBallot : Bool) : Bool :=
  art26_n1_quorum members present && art26_n2_approved favour against &&
    (!aboutIndividual || secretBallot)

/-- The absolute majority of art. 8 n.º 3 always implies the simple majority of art. 26 n.º 2. -/
theorem art8_abs_majority_implies_simple (a b n : Nat) (hab : a + b ≤ n)
    (h : art8_n3_electedFirstRound a n = true) : art26_n2_approved a b = true := by
  simp [art8_n3_electedFirstRound, art26_n2_approved] at *
  omega

/-- The converse fails: e.g. 9 members, 5 present, 3 for and 2 against passes art. 26 but not art. 8 n.º 3. -/
theorem art8_stricter_than_art26 :
    art26_valid 9 5 3 2 false false = true ∧ art8_n3_electedFirstRound 3 9 = false := by
  decide

/-! ## Art. 27 -/

/-- Publication of the Portaria (DR n.º 146/1984, Série I, 1984-06-26). -/
def publication : Date := ⟨1984, 6, 26⟩

/-- Source: Portaria 409/1984 [anexo] art. 27 n.º 1 (vigor 1900-01-01). The conselho directivo starts the
non-permanent elections within 30 days of publication. -/
def art27_n1_deadline : Date := publication.addDays 30

/-- Source: Portaria 409/1984 [anexo] art. 27 n.º 2 (vigor 1900-01-01). Within 15 days of the conselho's election,
the senior professor convenes the elections of the coordinating committee (if any) and executive committee. -/
def art27_n2_deadline (conselhoElected : Date) : Date := conselhoElected.addDays 15

/-- Source: Portaria 409/1984 [anexo] art. 27 n.º 3 (vigor 1900-01-01). The section council elections are started
by the executive committee only once it is elected. -/
def art27_n3_mayStartSectionElections (executiveElected : Bool) : Bool := executiveElected

/-- The transitional deadline of art. 27 n.º 1 fell on 1984-07-26. -/
theorem art27_n1_deadline_value : art27_n1_deadline = ⟨1984, 7, 26⟩ := by decide +kernel

end Law.Acts.Portaria_409_1984.P007
