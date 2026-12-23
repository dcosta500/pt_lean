import Law.Common

/-!
# DL 387-C/1987 (organisation of medico-legal services), batch 007: secretariat, councils, expert lists,
# staffing, careers, working time, transition

## Validity
* DL 11/1998 art. 91 n.º 1 d) revoked the whole act. That decree was published on 1998-01-24 and
  sets no date for its entry into force, so on the mainland it was in force from 1998-01-29, the 5th
  day after the publication (Lei 6/1983 art. 2 n.ºs 1 and 2). The DB still prints
  the act as in force. This module formalizes the text before the revocation.
* Art. 91 n.º 2 b) kept arts. 54 and 69 to 73 in force until the entry into force of the
  regulation announced in art. 77 of DL 11/1998. DL 96/2001 art. 6 revoked art. 91 from
  2001-03-27.
* DL 229/2005 art. 2 j) also lists art. 81 among the rules that it revokes, from 2006-01-01 (art.
  7). Its art. 6 keeps the 20 % for the service rendered up to 2005-12-31 (n.º 2), and the earlier
  regime for those who met the retirement conditions by that date (n.º 1).

## Articles formalized
DL 387-C/1987 arts. 8 (secretary of the Conselho Superior de Medicina Legal), 11 (meetings of the conselhos
médico-legais), 34 (monthly lists of medical experts; shift pay branch), 36 (annual list of specialists: timetable),
45 (provimento in entry posts), 46 (directors of the institutes), 49 (chefe de repartição), 54 (técnicos ajudantes),
55 n.º 2 (chefe de secção), 56 and 57 (peritos médicos: list and concurso dates), 58 (avença contracts), 60
(internato complementar), 69 and 70 (carreira técnica superior: categories and promotion), 72 and 73 (working time,
overtime threshold), 79 (deadline for internal regulations), 80 (overtime cap), 81 (20 % retirement bonus),
85 (transition rules).

## Modelling choices and readings
* Durations in whole days or months as `Nat`; dates use `Law.Common.Date`. Rates in milli-percent.
* Judgement elements ("reconhecida competência", "revelado aptidão", "curso superior adequado", "licenciatura
  adequada", "conveniência do serviço") are `Bool` inputs.
* Art. 11: "uma vez em cada dois meses" read as: in every two-month window (Jan–Feb, Mar–Apr, ...) at least one
  ordinary meeting; extraordinary meetings do not count.
* Art. 34 n.º 2: the pay formula itself is in art. 28 of DL 110-A/81 (not read); only which branch applies is encoded.
* Art. 36: list for year `Y + 1`: concurso opened by 15 July of `Y` (n.º 3), list organised by 31 October of `Y`
  (n.º 2, "finais de Outubro"), approved and published by 15 December of `Y` (n.º 5). The order is consistent
  (`art36_timetable_ordered`).
* Art. 46 n.º 4: the 40 % supplement is computed on the index-100 remuneration of the medical careers (parameter).
* Art. 58 n.º 2: notice "antecedência mínima de 60 dias" read as term date minus notice date ≥ 60 days.
* Art. 70: "três anos ... classificados de Muito bom, ou cinco anos classificados, no mínimo, de Bom": a rating
  scale with `muitoBom` above `bom`; three years of Muito bom also satisfy the five-year branch only if five years
  are served, so the two branches are encoded separately. Alínea d) "classificados de Bom" read as at least Bom.
* Art. 80 n.º 1: the 100 % cap read as overtime pay not exceeding the monthly base remuneration (parameter).
* Art. 81: "não podendo esta percentagem acrescer a outras de idêntica natureza" read as: the effective bonus is the
  larger of 20 % and any existing identical bonus, never their sum (`art81_not_cumulative`).
* Art. 79: the entry-into-force date of the decree is a parameter (not in the article text).

## Findings
None.

## Notes
* `art85_transition_eq_none_iff` was listed as a finding and is withdrawn, because the act is
  revoked (see `## Validity`). It shows that, by art. 85 n.º 1 a) («consoante tenham menos ou mais
  de três anos naquela categoria»), a técnico auxiliar de 2.ª classe with exactly three years
  falls in neither escalão, if the time is counted in days.
* Art. 45 n.º 1 refers to "artigo anterir" (sic) — DB spelling, harmless.
* Art. 56 (list published by 15 December of the previous year) and art. 36 n.º 5 (specialist list published by
  15 December) share the same date; art. 57 opens the perito concurso by 15 September, after the art. 36 concurso
  (15 July). Different lists, no conflict.
* Art. 58 n.º 3 lets the service rescind at any time while the perito needs 60 days' notice (n.º 2): a deliberate
  asymmetry, not a finding.

## Left out
Art. 8 n.os 1, 2 and 4 (functions, composition, appointing authority), art. 34 n.º 1 a)–c) (list contents, no
decidable condition beyond presence), art. 36 n.os 1 and 4, art. 55 n.º 1 (reference to general law), art. 57 n.os 2
and 3 (diligences, weighing factors without weights), art. 58 n.os 4–6 (pay by art. 42; exceptions by judgement),
art. 60 n.os 2–5, art. 70 n.os 2–3, art. 73 n.os 1–2 (pay in the annex map), art. 80 n.º 2 (subsídio left to a
despacho), art. 85 n.os 3–4.
-/

namespace Law.Acts.DL_387_C_1987.P007

open Law

/-! ### Art. 8 — secretary of the Conselho Superior de Medicina Legal -/

/-- A candidate for secretary. -/
structure SecretaryCandidate where
  lawDegree : Bool                -- licenciado em Direito
  forensicCompetence : Bool       -- "reconhecida competência na área da medicina forense" (judgement)
  publicAdminLink : Bool          -- possuidor de vínculo à Administração Pública
  proposedByCouncil : Bool        -- sob proposta do Conselho

/-- Source: DL 387-C/1987 [decreto] art. 8 n.º 3 (vigor 1900-01-01). Commission of service of the secretary, years. -/
def art8_commissionYears : Nat := 3

/-- Source: DL 387-C/1987 [decreto] art. 8 n.os 3 e 4 (vigor 1900-01-01). Eligibility for appointment as secretary. -/
def art8_eligible (c : SecretaryCandidate) : Bool :=
  c.lawDegree && c.forensicCompetence && c.publicAdminLink && c.proposedByCouncil

/-! ### Art. 11 — meetings -/

/-- Source: DL 387-C/1987 [decreto] art. 11 (vigor 1900-01-01). Ordinary meetings: the months (1–12) of ordinary
meetings in a year cover every two-month window (Jan–Feb, Mar–Apr, ..., Nov–Dec). -/
def art11_ordinaryOk (months : List Nat) : Bool :=
  (List.range 6).all fun k => months.any fun m => m = 2 * k + 1 || m = 2 * k + 2

/-! ### Art. 34 — monthly lists of medical experts -/

/-- Source: DL 387-C/1987 [decreto] art. 34 n.º 1 (vigor 1900-01-01). Last day of the month by which the list is drawn up. -/
def art34_listDay : Nat := 15

/-- Source: DL 387-C/1987 [decreto] art. 34 n.º 1 (vigor 1900-01-01). The monthly list is on time. -/
def art34_listOnTime (dayOfMonth : Nat) : Bool := dayOfMonth ≤ art34_listDay

/-- Kind of expert on shift. -/
inductive Expert | medicoLegista | peritoComarca
  deriving DecidableEq, Repr

/-- How shift time is paid (the formula is art. 28 of DL 110-A/81, outside this act). -/
inductive ShiftPay | art28Formula | art28FormulaSubjectTo3_1b | notUnderArt34
  deriving DecidableEq, Repr

/-- Source: DL 387-C/1987 [decreto] art. 34 n.º 2 (vigor 1900-01-01). Branch of shift pay: médicos legistas only for
shifts outside normal working hours (a); peritos of the comarcas always, subject to art. 3 n.º 1 b) (b). -/
def art34_shiftPay (e : Expert) (shiftCoincidesWithNormalHours : Bool) : ShiftPay :=
  match e with
  | .medicoLegista => if shiftCoincidesWithNormalHours then .notUnderArt34 else .art28Formula
  | .peritoComarca => .art28FormulaSubjectTo3_1b

/-! ### Art. 36 — annual list of specialists -/

/-- Source: DL 387-C/1987 [decreto] art. 36 n.º 3 (vigor 1900-01-01). Concurso opened by 15 July of the year before
the list's year `y`. -/
def art36_concursoDeadline (y : Nat) : Date := ⟨y - 1, 7, 15⟩

/-- Source: DL 387-C/1987 [decreto] art. 36 n.º 2 (vigor 1900-01-01). List organised by the end of October of the
year before (read as 31 October). -/
def art36_organiseDeadline (y : Nat) : Date := ⟨y - 1, 10, 31⟩

/-- Source: DL 387-C/1987 [decreto] art. 36 n.º 5 (vigor 1900-01-01). Final list approved by the Minister and
published in the DR by 15 December, to apply in the following year `y`. -/
def art36_publishDeadline (y : Nat) : Date := ⟨y - 1, 12, 15⟩

/-- The three deadlines come in order, for every list year. -/
theorem art36_timetable_ordered (y : Nat) :
    art36_concursoDeadline y < art36_organiseDeadline y ∧ art36_organiseDeadline y < art36_publishDeadline y := by
  unfold art36_concursoDeadline art36_organiseDeadline art36_publishDeadline
  constructor <;> (show Date.key _ < Date.key _; simp only [Date.key]; omega)

/-! ### Art. 45 — provimento in entry posts -/

/-- Mode of entry appointment. -/
inductive EntryMode | provisional | commission
  deriving DecidableEq, Repr

/-- Outcome at the end of the year. -/
inductive EntryOutcome | definitive | dismissed | returnsToOrigin
  deriving DecidableEq, Repr

/-- Source: DL 387-C/1987 [decreto] art. 45 n.º 1 (vigor 1900-01-01). Length of the provisional/commission period, years. -/
def art45_periodYears : Nat := 1

/-- Source: DL 387-C/1987 [decreto] art. 45 n.º 2 (vigor 1900-01-01). Outcome after the one-year period. -/
def art45_outcome (mode : EntryMode) (showedAptitude : Bool) : EntryOutcome :=
  if showedAptitude then .definitive
  else match mode with
    | .provisional => .dismissed
    | .commission => .returnsToOrigin

/-- Source: DL 387-C/1987 [decreto] art. 45 n.os 3 e 4 (vigor 1900-01-01). Immediate definitive appointment is
allowed for someone already definitive elsewhere meeting arts. 16–17 of DL 248/85 (input), unless the official
opts for, or the Administration prefers, a commission (of at most one year). -/
def art45_immediateDefinitive (definitiveElsewhere meetsDL248Arts16_17 optsOrAdminPrefersCommission : Bool) : Bool :=
  definitiveElsewhere && meetsDL248Arts16_17 && !optsOrAdminPrefersCommission

/-- Where commission service time counts. -/
inductive CountsIn | originPost | medicoLegalPost
  deriving DecidableEq, Repr

/-- Source: DL 387-C/1987 [decreto] art. 45 n.º 5 (vigor 1900-01-01). Commission time counts in the origin post if
no definitive appointment follows, otherwise in the medico-legal post. -/
def art45_commissionTimeCountsIn (definitiveFollows : Bool) : CountsIn :=
  if definitiveFollows then .medicoLegalPost else .originPost

/-! ### Art. 46 — directors -/

/-- A candidate for director of an institute. -/
structure DirectorCandidate where
  catedraticoMLTF : Bool          -- professor catedrático de Medicina Legal e Toxicologia Forense (public univ.)
  directorServicoMedicina : Bool  -- director de serviço licenciado em Medicina dos quadros dos institutos
  doutoradoMLTF : Bool            -- other professor doutorado in that discipline

/-- Source: DL 387-C/1987 [decreto] art. 46 n.º 1 (vigor 1991-11-07). Commission of service, years (renewable). -/
def art46_commissionYears : Nat := 3

/-- Source: DL 387-C/1987 [decreto] art. 46 n.os 1 e 2 (vigor 1991-11-07). Eligibility; the n.º 2 fallback applies
only if no catedrático of the discipline exists. -/
def art46_eligible (c : DirectorCandidate) (anyCatedraticoExists : Bool) : Bool :=
  c.catedraticoMLTF || c.directorServicoMedicina || (!anyCatedraticoExists && c.doutoradoMLTF)

/-- Source: DL 387-C/1987 [decreto] art. 46 n.º 4 (vigor 1991-11-07). Supplement rate: 40 %. -/
def art46_supplementRate : Rate := 40000

/-- Source: DL 387-C/1987 [decreto] art. 46 n.º 4 (vigor 1991-11-07). Pay of a director who opts for the pay of his
own category: that pay plus 40 % of the index-100 remuneration of the medical careers (truncated to the cent). -/
def art46_optedPay (ownCategoryPay index100Pay : Cents) : Cents :=
  ownCategoryPay + index100Pay * art46_supplementRate / 100000

/-! ### Arts. 49, 54, 55 — promotion conditions (administrative and auxiliary staff) -/

/-- Service rating. -/
inductive Rating | insuficiente | regular | bom | muitoBom
  deriving DecidableEq, Repr

/-- Numeric rank of a rating. -/
def Rating.rank : Rating → Nat
  | .insuficiente => 0 | .regular => 1 | .bom => 2 | .muitoBom => 3

/-- At least Bom. -/
def Rating.atLeastBom (r : Rating) : Bool := 2 ≤ r.rank

/-- Source: DL 387-C/1987 [decreto] art. 49 (vigor 1900-01-01). Chefe de repartição, by concurso: chefe de secção
with ≥ 3 years of good and effective service, or holder of an adequate higher course. -/
def art49_eligible (isChefeSeccao : Bool) (yearsGoodService : Nat) (adequateHigherCourse : Bool) : Bool :=
  (isChefeSeccao && 3 ≤ yearsGoodService) || adequateHigherCourse

/-- Categories of técnico ajudante de medicina legal. -/
inductive TecAjudante | segunda | primeira | principal
  deriving DecidableEq, Repr

/-- Source: DL 387-C/1987 [decreto] art. 54 n.os 1 e 2 (vigor 1900-01-01). Eligibility for a técnico ajudante post:
2.ª classe by concurso among holders of compulsory schooling; 1.ª classe and principal from the class below with
5 years in category and rating at least Bom. `current = none` means an outside candidate. -/
def art54_eligible (target : TecAjudante) (current : Option TecAjudante) (years : Nat) (r : Rating)
    (compulsorySchooling : Bool) : Bool :=
  match target, current with
  | .segunda, _ => compulsorySchooling
  | .primeira, some .segunda => 5 ≤ years && r.atLeastBom
  | .principal, some .primeira => 5 ≤ years && r.atLeastBom
  | _, _ => false

/-- Source: DL 387-C/1987 [decreto] art. 55 n.º 2 (vigor 1900-01-01). Chefe de secção: primeiro-oficial with ≥ 3
years in category and rating at least Bom (without prejudice to art. 38 of DL 248/85, an input). -/
def art55_chefeSeccaoEligible (isPrimeiroOficial : Bool) (years : Nat) (r : Rating) (dl248Art38 : Bool) : Bool :=
  (isPrimeiroOficial && 3 ≤ years && r.atLeastBom) || dl248Art38

/-! ### Arts. 56–58 — peritos médicos -/

/-- Source: DL 387-C/1987 [decreto] art. 56 (vigor 1900-01-01). List of peritos for year `y` published by 15 December
of the previous year. -/
def art56_listDeadline (y : Nat) : Date := ⟨y - 1, 12, 15⟩

/-- Source: DL 387-C/1987 [decreto] art. 57 n.º 1 (vigor 1900-01-01). Concurso documental opened by 15 September of
each year (for the list of the following year). -/
def art57_concursoDeadline (y : Nat) : Date := ⟨y - 1, 9, 15⟩

/-- The concurso deadline precedes the publication deadline for every list year. -/
theorem art57_before_art56 (y : Nat) : art57_concursoDeadline y < art56_listDeadline y := by
  unfold art57_concursoDeadline art56_listDeadline
  show Date.key _ < Date.key _; simp only [Date.key]; omega

/-- Source: DL 387-C/1987 [decreto] art. 58 n.º 1 (vigor 1991-11-07). Avença contract term, years; tacitly renewed
for equal periods until denounced. -/
def art58_termYears : Nat := 1

/-- Source: DL 387-C/1987 [decreto] art. 58 n.º 1 (vigor 1991-11-07). Contract year in which day `d` (days since the
start, 365-day years) falls, given it has not been denounced: the contract never lapses by itself. -/
def art58_contractYear (d : Nat) : Nat := d / 365 + 1

/-- Source: DL 387-C/1987 [decreto] art. 58 n.º 2 (vigor 1991-11-07). Minimum notice for denunciation, days. -/
def art58_noticeDays : Nat := 60

/-- Source: DL 387-C/1987 [decreto] art. 58 n.os 2 e 3 (vigor 1991-11-07). Whether ending the contract is free of
civil liability: the perito must denounce at least 60 days before the term; the service may rescind at any time
for convenience of service. -/
def art58_terminationFree (byPerito : Bool) (noticeDate termDate : Date) (serviceConvenience : Bool) : Bool :=
  if byPerito then decide (noticeDate.toDays + art58_noticeDays ≤ termDate.toDays)
  else serviceConvenience

/-! ### Art. 60 — internato complementar -/

/-- Source: DL 387-C/1987 [decreto] art. 60 n.º 1 (vigor 1991-11-07). Length of the internato complementar, years. -/
def art60_internshipYears : Nat := 3

/-- Source: DL 387-C/1987 [decreto] art. 60 n.º 1 (vigor 1991-11-07). May apply to the internato: licenciado em
Medicina with the internato geral. Entry into the career requires completing it with success. -/
def art60_mayApply (medicineDegree internatoGeral : Bool) : Bool := medicineDegree && internatoGeral

/-- Source: DL 387-C/1987 [decreto] art. 60 n.º 1 (vigor 1991-11-07). Career entry condition. -/
def art60_mayEnterCareer (completedInternatoWithSuccess : Bool) : Bool := completedInternatoWithSuccess

/-! ### Arts. 69–70 — carreira técnica superior de medicina legal -/

/-- Source: DL 387-C/1987 [decreto] art. 69 (vigor 1900-01-01). Categories, from the bottom. -/
inductive TecSup | segunda | primeira | principal | assessor | primeiroAssessor | assessorPrincipal
  deriving DecidableEq, Repr

/-- Rank of a category (0 = 2.ª classe). -/
def TecSup.rank : TecSup → Nat
  | .segunda => 0 | .primeira => 1 | .principal => 2 | .assessor => 3 | .primeiroAssessor => 4
  | .assessorPrincipal => 5

/-- Source: DL 387-C/1987 [decreto] art. 70 n.º 1 a)–c) (vigor 1900-01-01). Seniority rule of the three top
categories: 3 years rated Muito bom, or 5 years rated at least Bom. -/
def art70_topSeniority (yearsMuitoBom yearsAtLeastBom : Nat) : Bool :=
  3 ≤ yearsMuitoBom || 5 ≤ yearsAtLeastBom

/-- Source: DL 387-C/1987 [decreto] art. 70 n.º 1 (vigor 1900-01-01). Eligibility for a target category.
`current = none` is an outside candidate. `yearsMuitoBom` and `yearsAtLeastBom` count years in the current category
with those ratings (the first is included in the second). Assessor also needs the public curriculum concurso (c). -/
def art70_eligible (target : TecSup) (current : Option TecSup) (yearsMuitoBom yearsAtLeastBom : Nat)
    (adequateDegree passedCurriculumConcurso : Bool) : Bool :=
  match target, current with
  | .segunda, _ => adequateDegree
  | .primeira, some .segunda => 3 ≤ yearsAtLeastBom
  | .principal, some .primeira => 3 ≤ yearsAtLeastBom
  | .assessor, some .principal => art70_topSeniority yearsMuitoBom yearsAtLeastBom && passedCurriculumConcurso
  | .primeiroAssessor, some .assessor => art70_topSeniority yearsMuitoBom yearsAtLeastBom
  | .assessorPrincipal, some .primeiroAssessor => art70_topSeniority yearsMuitoBom yearsAtLeastBom
  | _, _ => false

/-- Promotion is always to the next category only. -/
theorem art70_one_step (t c : TecSup) (m b : Nat) (d p : Bool)
    (h : art70_eligible t (some c) m b d p = true) (ht : t ≠ .segunda) : t.rank = c.rank + 1 := by
  cases t <;> cases c <;> simp_all [art70_eligible, TecSup.rank]

/-! ### Arts. 72–73 — working time -/

/-- Working regime. -/
inductive Regime | fullTime | partTime
  deriving DecidableEq, Repr

/-- Source: DL 387-C/1987 [decreto] art. 72 n.º 2 (vigor 1900-01-01). Weekly hours of full time. -/
def art72_fullTimeHours : Nat := 36

/-- Source: DL 387-C/1987 [decreto] art. 72 n.os 3 e 4 (vigor 1900-01-01). Full time is the general regime; part time
needs case-by-case exceptional authorisation and bars any chefia post. -/
def art72_regimeOk (r : Regime) (authorised holdsChefia : Bool) : Bool :=
  match r with
  | .fullTime => true
  | .partTime => authorised && !holdsChefia

/-- Source: DL 387-C/1987 [decreto] art. 73 n.º 3 (vigor 1900-01-01). Weekly hours beyond 36 are overtime. -/
def art73_overtimeHours (weeklyHours : Nat) : Nat := weeklyHours - art72_fullTimeHours

/-! ### Art. 79 — internal regulations -/

/-- Source: DL 387-C/1987 [decreto] art. 79 (vigor 1900-01-01). Deadline for the conselhos administrativos to draw up
internal regulations: 90 days from the decree's entry into force (parameter). -/
def art79_deadline (entryIntoForce : Date) : Date := entryIntoForce.addDays 90

/-! ### Arts. 80–81 — overtime cap, retirement bonus -/

/-- Source: DL 387-C/1987 [decreto] art. 80 n.º 1 (vigor 1900-01-01). Overtime pay is exempt from the limits of
arts. 12 n.º 1 and 15 n.º 1 of DL 110-A/81, up to 100 % (read: of the base remuneration). -/
def art80_overtimePayAllowed (computedOvertime base : Cents) : Cents :=
  max 0 (min computedOvertime base)

theorem art80_cap (o b : Cents) : art80_overtimePayAllowed o b ≤ max 0 b := by
  unfold art80_overtimePayAllowed; unfold Cents at *; omega

/-- Source: DL 387-C/1987 [decreto] art. 81 (vigor 1900-01-01). Retirement service-time bonus rate: 20 %. -/
def art81_bonusRate : Rate := 20000

/-- Source: DL 387-C/1987 [decreto] art. 81 (vigor 1900-01-01). Effective bonus rate for technical staff, given any
existing bonus of the same nature: the two do not add up (the larger applies). Non-technical staff: existing only. -/
def art81_effectiveBonus (technicalFunctions : Bool) (existing : Rate) : Rate :=
  if technicalFunctions then max art81_bonusRate existing else existing

/-- Source: DL 387-C/1987 [decreto] art. 81 (vigor 1900-01-01). Service time counted for retirement, in days. -/
def art81_countedDays (days : Nat) (technicalFunctions : Bool) (existing : Rate) : Int :=
  days + days * art81_effectiveBonus technicalFunctions existing / 100000

theorem art81_not_cumulative (e : Rate) (he : 0 < e) :
    art81_effectiveBonus true e < art81_bonusRate + e := by
  unfold art81_effectiveBonus art81_bonusRate; unfold Rate at *; omega

/-! ### Art. 85 — transition -/

/-- Old categories of técnico auxiliar. -/
inductive OldAux | segunda | primeira | principal
  deriving DecidableEq, Repr

/-- New categories of técnico-adjunto (with escalão for 2.ª classe). -/
inductive NewAdj | segundaEsc1 | segundaEsc2 | primeira | principal
  deriving DecidableEq, Repr

/-- Days in three years (365-day years; the reading of "três anos" in days is a modelling choice). -/
def threeYearsDays : Nat := 3 * 365

/-- Source: DL 387-C/1987 [decreto] art. 85 n.º 1 (vigor 1900-01-01). Transition of técnicos auxiliares; for 2.ª classe,
escalão 1 with less than three years in the category, escalão 2 with more; exactly three years is not covered
(`none`). -/
def art85_transition (c : OldAux) (daysInCategory : Nat) : Option NewAdj :=
  match c with
  | .segunda =>
      if daysInCategory < threeYearsDays then some .segundaEsc1
      else if threeYearsDays < daysInCategory then some .segundaEsc2
      else none
  | .primeira => some .primeira
  | .principal => some .principal

/-- Not a finding, because DL 11/98 art. 91 n.º 1 d) revoked the act: exactly three years in the 2.ª
classe gives no escalão, and this is the only uncovered case. -/
theorem art85_transition_eq_none_iff (c : OldAux) (d : Nat) :
    art85_transition c d = none ↔ (c = .segunda ∧ d = threeYearsDays) := by
  cases c <;> simp [art85_transition] <;> (try split <;> try split) <;> simp_all <;> omega

/-- Source: DL 387-C/1987 [decreto] art. 85 n.º 2 (vigor 1900-01-01). Service time in the old category counts in full
in the new category or escalão. -/
def art85_carriedServiceDays (daysInOldCategory : Nat) : Nat := daysInOldCategory

end Law.Acts.DL_387_C_1987.P007
