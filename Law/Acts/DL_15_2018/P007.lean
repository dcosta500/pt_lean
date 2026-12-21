import Law.Common

/-!
# DL 15/2018 (recruitment in the public specialised-arts schools), batch 007

## Articles formalized
* Decreto arts. 9 (career integration and initial index of arts teachers) and 10 (professionalisation,
  consolidation of the bond, index transitions).
* Anexo arts. 3 (who may apply, priorities), 5 (jury composition, certificate deadline), 6 (jury quorum and
  majority), 7 (selection criteria 40/30/30), 9 (application), 10 (provisional / definitive lists, claims),
  11 (hierarchical appeal), 12 (acceptance), 15 (school-hiring contest, 60/40), 16 (fixed-term contract: duration,
  succession limit, renewal, substitution, opening of a vacancy).

## Modelling choices and readings
* Business days ("dias úteis") use a calendar parameter `cal : Date → Bool` (true = business day); holidays are
  not modelled in the library, so the concrete checks use the weekday-only calendar `weekdaysOnly`.
  `nthBizFrom cal n d` is the n-th business day counting `d` itself as the first candidate.
* Where a deadline gives no start ("no prazo de três dias úteis", anexo art. 9 n.º 1, art. 15 n.os 3 and 10), the
  start event is a parameter and counting begins the day after it. Anexo art. 5 n.º 6 d) ("contados da data da
  entrada") is read the same way (the day of entry is not counted).
* Anexo art. 10 n.º 4 counts "a contar do dia imediato" to the publication; art. 11 and 12 count "a partir do
  primeiro dia útil seguinte". Since only business days are counted, both give the same day
  (`claims_vs_appeal_same_deadline`, checked over two weeks of publication dates on the weekday calendar).
* Anexo art. 10 n.º 6: the seven business days of n.º 4 have no start; read as counted from the end of the claim
  period, so the lists become definitive on one date for all candidates.
* Decreto art. 9 n.º 1 / art. 10 n.º 1: "um ano a contar da abertura" = same day and month of the next year
  (29 February clamped to 28 February).
* Decreto art. 9 n.º 3: the 126 → 167 move happens on 1 September of the year of qualification, whatever the
  month of qualification. A teacher who qualifies in October is at 167 from the previous 1 September
  (`art9_3_retroactive`); one who qualifies in January stays at 126 until 31 August (`art9_3_waits`). Literal
  reading; note only.
* Decreto art. 10 n.º 3 (non-licenciados at 112) requires "avaliação mínima de Bom" for 167; art. 9 n.º 3
  (licenciados at 126) does not. Art. 10 n.º 3 does not say what index applies to a professionalised teacher
  without Bom: `none` (`art10_3_silent_without_bom`). Note: the ECD rules it refers to are outside this batch.
* Anexo art. 3 n.º 3 "cumpram o disposto nos n.os 2, 10 e 11 do artigo 16.º" is read disjunctively: the candidate
  is in a situation that opens a vacancy under art. 16 n.º 10 (the n.º 2 limit reached) or n.º 11.
* Anexo art. 3: priorities are nested (every 1st- and 2nd-priority candidate also meets the 3rd-priority conditions,
  `priority_nested`); the candidate gets the best one met.
* Anexo art. 3 n.º 5 (service counted for the 2nd priority) omits private/cooperative schools with contrato de
  associação, which art. 16 n.º 13 f) counts for the 1095 days (`art16_13_strictly_wider`). Different lists for
  different purposes; note only.
* Anexo art. 5 n.º 3: "pelo menos um docente ... sendo o outro vogal uma personalidade" read as one group teacher
  plus one personality for each pair (effective and substitute); n.º 4 allows two personalities when the school
  staff has no teacher of the group, even if a teacher of the group from another school could be found.
* Anexo art. 6: all three members (director + two effective vogais) must be present; majority of 3 = at least 2
  votes. With nominal yes/no votes a tie is impossible (`art6_no_tie`).
* Anexo art. 7 n.º 5 interview: how it is weighted is in art. 8, not in this batch; not modelled.
* Anexo art. 16 n.º 2: "três anos ou duas renovações" read as both limits (whichever comes first).
* Anexo art. 16 n.º 9: read as an extension of the n.º 8 end (`max`), not as a possible shortening.
* Anexo art. 16 n.º 11 b): neither alternative implies the other (180+180 = 360 < 365, `art16_11_alts_independent`).

## Findings
* Anexo art. 16 n.º 1: «tem a duração mínima de 30 dias e máxima até ao final do ano escolar».
  Depends on the reading. If the contract starts fewer than 30 days before the end of the school
  year, no end date meets both bounds (`art16_1_bounds_conflict`).
  - The 30 days only fix the duration of a contract that may start at any time (the article does not
    bar placements in the last month of the school year): that contract has no valid duration.
  - The 30 days are also a condition to hire: no contract is made when they no longer fit before the
    end of the school year, and both bounds hold for every contract. No defect.
  N.º 8 has its own rule for substitution contracts.

## Left out
Decreto art. 10 n.º 5 (approval of conditions by despacho); anexo art. 3 n.º 2 (reciprocity with the Regions),
art. 5 n.os 5 to 8 except n.º 6 d), art. 6 n.os 2 to 4, art. 7 n.º 3, art. 10 n.os 1 to 3 and 7, art. 15 n.os 1,
2, 4, 6, 7, 9, art. 16 n.os 6, 7, 14, 15 (procedure, publicity, forms).
-/

namespace Law.Acts.DL_15_2018.P007

open Law

/-! ## Calendar helpers -/

/-- n-th business day counting `d` as the first candidate (`n ≥ 1`), with fuel. -/
def nthBizFromF (cal : Date → Bool) : Nat → Nat → Date → Date
  | 0, _, d => d
  | fuel + 1, n, d =>
    if cal d then (if n ≤ 1 then d else nthBizFromF cal fuel (n - 1) (d.addDays 1))
    else nthBizFromF cal fuel n (d.addDays 1)

/-- n-th business day counting `d` as the first candidate; fuel enough for long holiday runs. -/
def nthBizFrom (cal : Date → Bool) (n : Nat) (d : Date) : Date :=
  nthBizFromF cal (7 * n + 60) n d

/-- Last day of a period of `n` business days counted from the day after `event`. -/
def bizDeadlineDayAfter (cal : Date → Bool) (n : Nat) (event : Date) : Date :=
  nthBizFrom cal n (event.addDays 1)

/-- Weekday-only calendar (no holidays), for concrete checks. -/
def weekdaysOnly (d : Date) : Bool := d.weekday < 5

/-- Same day/month one year later (29 February clamped). -/
def plusOneYear (d : Date) : Date :=
  ⟨d.y + 1, d.m, min d.d (Date.daysInMonth (d.y + 1) d.m)⟩

/-! ## Decreto art. 9 — integration in the career -/

/-- Source: DL 15/2018 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Integration of the 2018 recruits takes effect
within one year from the opening of the first professionalisation courses; they are exempt from probation. -/
def art9_1_integrationDeadline (firstCoursesOpen : Date) : Date := plusOneYear firstCoursesOpen

/-- Source: DL 15/2018 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Probation (ECD art. 31) is waived for staff
recruited in the 2018 procedures of art. 1 n.º 1 and n.º 2 a). -/
def art9_1_probationWaived (recruitedIn2018Procedures : Bool) : Bool := recruitedIn2018Procedures

/-- Initial career placement of an arts teacher. -/
inductive Placement
  | ecdArt36          -- n.º 2: integrated under ECD art. 36
  | index126Then167   -- n.º 3: index 126 until qualification, then 167
  | index112          -- n.º 4: index 112
  deriving DecidableEq, Repr

/-- Source: DL 15/2018 [decreto] art. 9 n.os 2, 3, 4 (vigor 1900-01-01). Placement by degree and professional
qualification held at the date of placement. -/
def art9_placement (licenciatura qualified : Bool) : Placement :=
  if !licenciatura then .index112
  else if qualified then .ecdArt36 else .index126Then167

/-- Source: DL 15/2018 [decreto] art. 9 n.º 3 (vigor 1900-01-01). Index of a licenciado without professional
qualification on date `t`: 126 until 31 August of the year of qualification, 167 from 1 September of that year. -/
def art9_3_index (qualification : Option Date) (t : Date) : Nat :=
  match qualification with
  | none => 126
  | some c => if (⟨c.y, 9, 1⟩ : Date) ≤ t then 167 else 126

theorem art9_3_retroactive :
    art9_3_index (some ⟨2019, 10, 15⟩) ⟨2019, 9, 1⟩ = 167 ∧ (⟨2019, 9, 1⟩ : Date) < ⟨2019, 10, 15⟩ := by decide

theorem art9_3_waits :
    art9_3_index (some ⟨2019, 1, 10⟩) ⟨2019, 8, 31⟩ = 126 ∧ (⟨2019, 1, 10⟩ : Date) < ⟨2019, 8, 31⟩ := by decide

/-! ## Decreto art. 10 — professionalisation -/

/-- Source: DL 15/2018 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A non-professionalised teacher enters
provisionally and consolidates the bond if qualified by one year after the opening of the first courses. -/
def art10_1_consolidates (firstCoursesOpen : Date) (qualifiedOn : Option Date) : Bool :=
  match qualifiedOn with
  | none => false
  | some q => q ≤ art9_1_integrationDeadline firstCoursesOpen

/-- Outcome for a provisional teacher. -/
inductive BondOutcome
  | consolidated
  | art18_1a_DL132_2012   -- n.º 2: consequence of DL 132/2012 art. 18 n.º 1 a)
  | keptNotImputable      -- n.º 2 "salvo se ... não lhe é imputável"
  deriving DecidableEq, Repr

/-- Source: DL 15/2018 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Failure to qualify in time triggers DL 132/2012
art. 18 n.º 1 a), unless the teacher shows the failure is not attributable to him. -/
def art10_2_outcome (firstCoursesOpen : Date) (qualifiedOn : Option Date) (notImputable : Bool) : BondOutcome :=
  if art10_1_consolidates firstCoursesOpen qualifiedOn then .consolidated
  else if notImputable then .keptNotImputable else .art18_1a_DL132_2012

/-- Source: DL 15/2018 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Non-licenciados stay at 112 until they finish
professionalisation, then go to 167 if assessed at least Bom; otherwise the article is silent (`none`). -/
def art10_3_index (completion : Option Date) (bomOrBetter : Bool) (t : Date) : Option Nat :=
  match completion with
  | none => some 112
  | some c => if t < c then some 112 else if bomOrBetter then some 167 else none

theorem art10_3_silent_without_bom (c t : Date) (h : ¬ t < c) :
    art10_3_index (some c) false t = none := by
  simp [art10_3_index, h]

/-- On the same day after qualification, a licenciado without Bom is at 167 while a non-licenciado without Bom
has no index fixed by art. 10 n.º 3. -/
theorem art9_vs_art10_bom :
    art9_3_index (some ⟨2019, 7, 15⟩) ⟨2019, 9, 1⟩ = 167 ∧
    art10_3_index (some ⟨2019, 7, 15⟩) false ⟨2019, 9, 1⟩ = none := by decide

/-- Source: DL 15/2018 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Career teachers of the listed groups placed at
index 151 or 156 move to index 167. -/
def art10_4_newIndex (idx : Nat) : Nat := if idx = 151 ∨ idx = 156 then 167 else idx

/-! ## Anexo art. 3 — who may apply -/

structure Candidate where
  careerTeacher : Bool
  opensVacancyArt16 : Bool     -- n.º 3: situation of art. 16 n.os 2, 10, 11 (disjunctive reading)
  profQualification : Bool
  ecdArt22 : Bool              -- other requirements of ECD art. 22
  serviceDaysLast6Years : Nat  -- in the establishments of n.º 5
  meetsSchoolParams : Bool     -- n.º 7: school-specific admission parameters
  deriving Repr

/-- Source: DL 15/2018 [anexo] art. 3 n.º 1 (vigor 2023-10-18). Internal contest: career teachers only. -/
def art3_1_internal (c : Candidate) : Bool := c.careerTeacher

/-- Source: DL 15/2018 [anexo] art. 3 n.os 3, 4, 6 (vigor 2023-10-18). External-contest priority (1, 2, 3), or
`none` if not admissible; 2nd priority needs 365 days in the last six school years. -/
def art3_externalPriority (c : Candidate) : Option Nat :=
  if !(c.profQualification && c.ecdArt22) then none
  else if c.opensVacancyArt16 then some 1
  else if c.serviceDaysLast6Years ≥ 365 then some 2
  else some 3

theorem priority_nested (c : Candidate) (h : art3_externalPriority c ≠ none) :
    c.profQualification = true ∧ c.ecdArt22 = true := by
  unfold art3_externalPriority at h
  cases hq : c.profQualification <;> cases he : c.ecdArt22 <;> simp_all

/-- Source: DL 15/2018 [anexo] art. 3 n.os 7, 8 (vigor 2023-10-18). Temporary-needs contest: qualification, ECD
art. 22 and school parameters; once qualified candidates are exhausted, DL 32-A/2023 art. 40 n.º 9 applies. -/
def art3_7_temporary (c : Candidate) : Bool := c.profQualification && c.ecdArt22 && c.meetsSchoolParams

/-- Source: DL 15/2018 [anexo] art. 3 n.º 8 (vigor 2023-10-18). Fallback to DL 32-A/2023 art. 40 n.º 9 once
placement of professionalised teachers is exhausted. -/
def art3_8_fallback (qualifiedCandidatesExhausted : Bool) : Bool := qualifiedCandidatesExhausted

/-- Kinds of establishment where service is counted. -/
inductive Estab
  | redePublicaME | redePublicaRA | superiorPublico | outrosMinisteriosProtocolo | ensinoPortEstrangeiro
  | particularContratoAssociacao | outro
  deriving DecidableEq, Repr

/-- Source: DL 15/2018 [anexo] art. 3 n.º 5 (vigor 2023-10-18). Establishments whose service counts for the
2nd priority. -/
def art3_5_counts : Estab → Bool
  | .redePublicaME | .redePublicaRA | .superiorPublico | .outrosMinisteriosProtocolo | .ensinoPortEstrangeiro => true
  | _ => false

/-- Source: DL 15/2018 [anexo] art. 16 n.º 13 (vigor 2023-10-18). Establishments whose service counts for the
1095 days of n.º 11 a). -/
def art16_13_counts : Estab → Bool
  | .outro => false
  | _ => true

theorem art16_13_strictly_wider :
    (∀ e, art3_5_counts e = true → art16_13_counts e = true) ∧
    art3_5_counts .particularContratoAssociacao = false ∧ art16_13_counts .particularContratoAssociacao = true := by
  refine ⟨?_, rfl, rfl⟩
  intro e; cases e <;> decide

/-! ## Anexo arts. 5, 6 — jury -/

inductive Chair | director | subdirector | adjunto
  deriving DecidableEq, Repr

inductive Vogal | groupTeacher (inSchoolStaff : Bool) | personality
  deriving DecidableEq, Repr

/-- Source: DL 15/2018 [anexo] art. 5 n.º 2 (vigor 2023-10-18). The director chairs; if absent or impeded, the
subdirector or an adjunct designated by him. -/
def art5_chairOk (directorAvailable : Bool) : Chair → Bool
  | .director => directorAvailable
  | _ => !directorAvailable

/-- Source: DL 15/2018 [anexo] art. 5 n.os 3, 4 (vigor 2023-10-18). A pair of vogais (effective or substitute):
one teacher of the group (from the school staff when possible) and one personality; two personalities only when the
school staff has no teacher of the group. -/
def art5_pairOk (staffHasGroupTeacher : Bool) (a b : Vogal) : Bool :=
  let mixed := match a, b with
    | .groupTeacher _, .personality | .personality, .groupTeacher _ => true
    | _, _ => false
  mixed || (!staffHasGroupTeacher && a == .personality && b == .personality)

/-- Source: DL 15/2018 [anexo] art. 5 n.º 6 d) (vigor 2023-10-18). Certificates and copies within three business
days from the entry of the request. -/
def art5_6d_certificateDeadline (cal : Date → Bool) (requestEntry : Date) : Date :=
  bizDeadlineDayAfter cal 3 requestEntry

/-- Source: DL 15/2018 [anexo] art. 6 n.º 1 (vigor 2023-10-18). Deliberation valid only with all three members
present, by majority in nominal vote. -/
def art6_valid (present votesFor : Nat) : Bool := present == 3 && 2 * votesFor > 3

theorem art6_no_tie (votesFor : Nat) (h : votesFor ≤ 3) :
    art6_valid 3 votesFor = true ∨ art6_valid 3 (3 - votesFor) = true := by
  unfold art6_valid
  rcases (show votesFor = 0 ∨ votesFor = 1 ∨ votesFor = 2 ∨ votesFor = 3 by omega) with h | h | h | h <;>
    subst h <;> decide

theorem art6_absence_blocks (p v : Nat) (h : p < 3) : art6_valid p v = false := by
  unfold art6_valid; simp; omega

/-! ## Anexo art. 7 — selection criteria -/

/-- Source: DL 15/2018 [anexo] art. 7 n.os 1, 2 (vigor 2023-10-18). Final score (0–100) = sum of competence
profile (≤ 40), professional experience (≤ 30) and training (≤ 30); `none` if a cap is exceeded. -/
def art7_final (profile experience training : Nat) : Option Nat :=
  if profile ≤ 40 ∧ experience ≤ 30 ∧ training ≤ 30 then some (profile + experience + training) else none

theorem art7_final_le_100 (a b c s : Nat) (h : art7_final a b c = some s) : s ≤ 100 := by
  unfold art7_final at h
  split at h
  · cases h; omega
  · cases h

/-! ## Anexo arts. 9–12 — application, lists, appeal, acceptance -/

/-- Source: DL 15/2018 [anexo] art. 9 n.os 1, 5 (vigor 2023-10-18). Applications and proofs within three business
days from the opening (start not stated: counted from the day after `opening`). -/
def art9_applicationDeadline (cal : Date → Bool) (opening : Date) : Date := bizDeadlineDayAfter cal 3 opening

/-- Source: DL 15/2018 [anexo] art. 9 n.os 3, 4 (vigor 2023-10-18). Application admissible: must rank the vacancy
that it originated (art. 16 n.os 10, 11) if any, and must always include the criminal record (or authorisation). -/
def art9_applicationOk (originatedVacancy listsOwnVacancy criminalRecord : Bool) : Bool :=
  (!originatedVacancy || listsOwnVacancy) && criminalRecord

/-- Source: DL 15/2018 [anexo] art. 10 n.º 4 (vigor 2023-10-18). Claims against provisional exclusion within five
business days from the day after publication. -/
def art10_4_claimDeadline (cal : Date → Bool) (publication : Date) : Date :=
  bizDeadlineDayAfter cal 5 publication

/-- Source: DL 15/2018 [anexo] art. 10 n.os 4, 6 (vigor 2023-10-18). Decision on claims within seven business days;
then the provisional lists become definitive (seven days read as counted after the claim deadline). -/
def art10_6_definitiveFrom (cal : Date → Bool) (publication : Date) : Date :=
  (bizDeadlineDayAfter cal 7 (art10_4_claimDeadline cal publication)).addDays 1

/-- Source: DL 15/2018 [anexo] art. 10 n.º 5 (vigor 2023-10-18). Documents not of official knowledge that were due
in the application period cannot be added at the claim stage. -/
def art10_5_docAdmissible (officialKnowledge dueInApplicationPeriod : Bool) : Bool :=
  officialKnowledge || !dueInApplicationPeriod

/-- Source: DL 15/2018 [anexo] art. 11 (vigor 2023-10-18). Hierarchical appeal (no suspensive effect) within five
business days counted from the first business day after publication. -/
def art11_appealDeadline (cal : Date → Bool) (publication : Date) : Date :=
  nthBizFrom cal 5 (nthBizFrom cal 1 (publication.addDays 1))

/-- Source: DL 15/2018 [anexo] art. 11 (vigor 2023-10-18). The appeal never suspends the lists. -/
def art11_suspensive : Bool := false

theorem claims_vs_appeal_same_deadline :
    (List.range 14).all (fun k =>
      let p := Date.addDays ⟨2027, 1, 4⟩ k
      art10_4_claimDeadline weekdaysOnly p == art11_appealDeadline weekdaysOnly p) = true := by
  decide +kernel

/-- Source: DL 15/2018 [anexo] art. 12 n.º 1 (vigor 2023-10-18). Acceptance within two business days counted from
the first business day after publication of the definitive placement lists. -/
def art12_acceptanceDeadline (cal : Date → Bool) (publication : Date) : Date :=
  nthBizFrom cal 2 (nthBizFrom cal 1 (publication.addDays 1))

/-- Source: DL 15/2018 [anexo] art. 12 n.os 1, 2 (vigor 2023-10-18). Placement kept iff accepted by the deadline;
otherwise annulled and the place in the school staff extinguished for that contest. -/
def art12_placementKept (cal : Date → Bool) (publication : Date) (accepted : Option Date) : Bool :=
  match accepted with
  | none => false
  | some a => a ≤ art12_acceptanceDeadline cal publication

example : art12_acceptanceDeadline weekdaysOnly ⟨2027, 1, 8⟩ = ⟨2027, 1, 12⟩ := by decide +kernel

/-! ## Anexo art. 15 — school-hiring contest -/

/-- Source: DL 15/2018 [anexo] art. 15 n.º 3 (vigor 2023-10-18). The selection procedure is open for three business
days (counted from the day after opening). -/
def art15_3_closes (cal : Date → Bool) (opening : Date) : Date := bizDeadlineDayAfter cal 3 opening

/-- Source: DL 15/2018 [anexo] art. 15 n.º 5 (vigor 2023-10-18). Score in hundredths of a point (scale 0–100):
curricular evaluation 60 %, interview 40 %. -/
def art15_5_score (curricular interview : Nat) : Nat := 60 * curricular + 40 * interview

theorem art15_5_bounded (c i : Nat) (hc : c ≤ 100) (hi : i ≤ 100) : art15_5_score c i ≤ 10000 := by
  unfold art15_5_score; omega

/-- Source: DL 15/2018 [anexo] art. 15 n.º 8 (vigor 2023-10-18). Application complete: CV, criminal record (or
authorisation), fitness declaration, compulsory vaccination. -/
def art15_8_complete (cv criminalRecord fitness vaccination : Bool) : Bool :=
  cv && criminalRecord && fitness && vaccination

/-- Source: DL 15/2018 [anexo] art. 15 n.os 10, 11 (vigor 2023-10-18). Recruitment goes down the ordered final list
to the first candidate who accepts and reports within two business days. -/
def art15_11_recruit {α : Type} (finalList : List α) (acceptsAndReports : α → Bool) : Option α :=
  finalList.find? acceptsAndReports

/-- Source: DL 15/2018 [anexo] art. 15 n.º 10 (vigor 2023-10-18). Two business days to accept and report, from the
placement (start not stated). -/
def art15_10_reportDeadline (cal : Date → Bool) (placement : Date) : Date := bizDeadlineDayAfter cal 2 placement

/-! ## Anexo art. 16 — fixed-term contract -/

/-- Source: DL 15/2018 [anexo] art. 16 n.º 1 (vigor 2023-10-18). Effects from the first business day after
acceptance. -/
def art16_1_start (cal : Date → Bool) (acceptance : Date) : Date := bizDeadlineDayAfter cal 1 acceptance

/-- Source: DL 15/2018 [anexo] art. 16 n.º 1 (vigor 2023-10-18). Duration at least 30 days (start and end
inclusive) and at most to the end of the school year. -/
def art16_1_durationOk (start finish yearEnd : Date) : Prop :=
  finish.toDays + 1 ≥ start.toDays + 30 ∧ finish.toDays ≤ yearEnd.toDays

/-- Finding that depends on the reading: a contract that starts fewer than 30 days before the end of
the school year has no valid duration. If the 30 days are also a condition to hire, no such contract
is made and there is no defect. -/
theorem art16_1_bounds_conflict (start yearEnd : Date) (h : yearEnd.toDays < start.toDays + 29) :
    ∀ finish, ¬ art16_1_durationOk start finish yearEnd := by
  intro finish ⟨h1, h2⟩; omega

/-- Source: DL 15/2018 [anexo] art. 16 n.os 2, 4, 12 (vigor 2023-10-18). Succession of annual complete contracts
within the limit: at most three years and at most two renewals (completions of schedule not counted). -/
def art16_2_withinLimit (years renewals : Nat) : Bool := years ≤ 3 && renewals ≤ 2

/-- Source: DL 15/2018 [anexo] art. 16 n.º 3 (vigor 2023-10-18). Annual schedule: placement by the last day for the
start of the school year, running to its end. -/
def art16_3_annual (placement startLimit : Date) (runsToYearEnd : Bool) : Bool :=
  placement ≤ startLimit && runsToYearEnd

/-- Source: DL 15/2018 [anexo] art. 16 n.os 2, 5 (vigor 2023-10-18). Renewal requires: annual complete schedule
maintained in the same group, assessment at least Bom, express agreement, and the n.º 2 limit not exceeded. -/
def art16_5_mayRenew (scheduleMaintained bomOrBetter agreement : Bool) (yearsAfter renewalsAfter : Nat) : Bool :=
  scheduleMaintained && bomOrBetter && agreement && art16_2_withinLimit yearsAfter renewalsAfter

/-- Source: DL 15/2018 [anexo] art. 16 n.os 8, 9 (vigor 2023-10-18). End of a substitution contract: the third
business day from the day after the substituted teacher reports, extended to the end of assessment work if he
reports during that period. -/
def art16_8_substitutionEnd (cal : Date → Bool) (reportBack evalStart evalEnd : Date) : Date :=
  let third := bizDeadlineDayAfter cal 3 reportBack
  if evalStart ≤ reportBack ∧ reportBack ≤ evalEnd then (if third < evalEnd then evalEnd else third) else third

/-- Service in the two previous school years (with qualification, in the ME arts network). -/
structure TwoYears where
  daysY1 : Nat
  daysY2 : Nat
  contractsBothYears : Bool
  deriving Repr

/-- Source: DL 15/2018 [anexo] art. 16 n.º 11 b) (vigor 2023-10-18). (i) ≥ 180 days in each year, or (ii) ≥ 365
in the two together with ≥ 120 in each. -/
def art16_11b (t : TwoYears) : Bool :=
  t.contractsBothYears &&
    ((t.daysY1 ≥ 180 && t.daysY2 ≥ 180) || (t.daysY1 + t.daysY2 ≥ 365 && t.daysY1 ≥ 120 && t.daysY2 ≥ 120))

theorem art16_11_alts_independent :
    (180 ≥ 180 ∧ ¬ (180 + 180 ≥ 365)) ∧ (245 + 120 ≥ 365 ∧ ¬ (120 ≥ 180)) := by decide

/-- Source: DL 15/2018 [anexo] art. 16 n.os 10, 11 (vigor 2023-10-18). A vacancy opens in the school where the
teacher teaches when the n.º 2 limit is reached, or with ≥ 1095 days of service (n.º 13) and the n.º 11 b)
service in the two previous years. -/
def art16_opensVacancy (limitReached : Bool) (serviceDays : Nat) (t : TwoYears) : Bool :=
  limitReached || (serviceDays ≥ 1095 && art16_11b t)

end Law.Acts.DL_15_2018.P007
