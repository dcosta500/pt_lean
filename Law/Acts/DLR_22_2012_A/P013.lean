import Law.Common
import Law.Prazos.Counting

/-!
# DLR 22/2012/A batch 013 — Azores teacher recruitment regulation (anexo): school and island
staff establishments, fixed-term-contract vacancies, concurso types, opening, priority criteria,
professional and academic graduation, lists, placements, contracts, external and internal
procedures

## Articles formalized (text read from `data/dre.sqlite3`)
* `[anexo] art. 4`: vacancies from three years of consecutive fixed-term contracts beyond the
  existing establishment (n.º 4), reduction hours only if no surplus (n.º 5), joint vs single
  portaria and its 2-working-day publication deadline (n.º 2), one-year redeployment of surplus
  teachers and its selection order (n.º 8, two readings of b)), 1 August deadline (n.º 9),
  renewal up to four years (n.º 10), return (n.º 11), art. 96 ECD mobility (n.º 13).
* `[anexo] art. 4-B`: vacancies opened by three-year series of annual complete contracts, school vs
  island establishment (n.os 1, 2, 4), deductions (n.º 6), the personal 1095-day right (n.os 5, 7).
* `[anexo] art. 5`: the four procedure types and who may apply to each (n.os 2–5, 8, 9).
* `[anexo] art. 6`: opening windows (March / May–June / first week of July) and application
  periods (8 / 5 / 5 working days); mandatory notice contents.
* `[anexo] art. 9`: priority tiers of the internal (n.º 4), external school (n.º 5), external island
  (n.º 7) and fixed-term (n.º 8) procedures, with "prevalecendo ... vínculo definitivo".
* `[anexo] art. 10`: graduação profissional = classificação + N + n/2 with N, n rounded up to the
  thousandth (n.º 1), ordering and tie-breaks (n.os 2–3), annual schedule (n.º 9), the first-move
  bonus of 0,5 per year up to 3 valores (n.º 11).
* `[anexo] art. 11`: graduação académica = classificação + N (n.º 1), M = (Mc + Ma)/2, mean of
  several courses, weighted mean 2/1 (n.º 3 a), b), d)), exclusion of qualifying service (n.º 3 e)),
  tie-breaks (n.º 4).
* `[anexo] art. 14`: reclamação (5 working days), withdrawal until the working day before the
  placements, recurso (3 working days, decided in 10), tacit acceptance.
* `[anexo] art. 15`: acceptance in 3 working days, silence = non-acceptance, its sanctions and the
  "motivo atendível" and school-offer exceptions, first year compulsory.
* `[anexo] art. 16`: contract on 1 September, presentation on the first working day, remote
  communication + 5-day proof, consequences of absence, probation limit of four (+2) years,
  end of probation on day 1 of the next month, written form.
* `[anexo] art. 17`: 30 (+30) days to deliver documents, dispensation after ≤ 180 days of
  interruption (never for the criminal record), sanction for imputable breach, indemnity for
  missing notice.
* `[anexo] art. 20`: admission to the external procedure, master's students, the Portuguese test
  (mandatory / may be demanded / waived), its jury, island condition.
* `[anexo] art. 21`: compulsory application of island-establishment teachers, priority tiers a)–k)
  with the 20 km conditions, fallback placement, destacamento por condições específicas.

## Modelling choices
* Working days use `Law.Prazos` (`addC C.biz`, `roll C.biz`) for an arbitrary calendar `C`;
  days are `Date.toDays` numbers. Continuous "dias" use `Date.addDays`. The two working days of
  `[anexo] art. 4` n.º 2 are counted back from the opening: there are at least two from the day of
  the publication, which counts, to the eve.
* Graduations are kept exactly in thousandths of a valor (half-thousandths where n × 0,5 needs
  it); classifications in tenths. "aproximação às décimas" is round-half-up.
* Judgement facts (permanent needs, motivo atendível, carência, despachos) are `Bool` inputs.
* Priority tiers return the index of the first satisfied criterion (0 = highest); the
  "vínculo definitivo" sub-priority is a second key.
* "até ao fim da primeira semana de julho" (art. 6 n.º 3) is read as 7 July; the alternative
  (end of the first calendar week) would only change the bound date.
* "por cada ano escolar" (art. 10 n.º 11) counts every year in the same quadro once the "mais de
  um ano escolar" condition holds.

## Theorems
* `vacancies_net_le`: art. 4-B n.º 6 deductions never increase the vacancies.
* `window_at_candidacy_short`, `annual_contracts_late_start_miss_1095`, `window_max_1096`
  (FINDING, depends on the reading; see below).
* `qzp_change_group_to_school_no_tier` (FINDING, depends on the reading).
* `bonus_le_3`, `bonus_cliff`: art. 10 n.º 11 bonus is capped at 3 valores and jumps from 0 to
  1 valor between one and two years.
* `grad_mono_N`, `ceilMilli_ge`: graduation is monotone in service days and N rounds up.
* `redeploy_readings_differ`: art. 4 n.º 8 b) read as "volunteers first" vs "pure ascending order".
* `criminal_record_never_dispensed`: art. 17 n.º 4 never dispenses d).
* `language_test_waiver_dominates`: art. 20 n.º 8 overrides the n.º 6 obligation.
* `distance_cliff_21`: art. 21 n.º 4 d) at exactly 20 km vs 21 km.
* `fixedTerm_preschool_only_prof`: art. 5 n.º 9.

## Findings
* DLR 22/2012/A [anexo] art. 4-B n.os 5 and 7 (and art. 9 n.º 5 e), n.º 7 a)), depends on the
  reading: «correspondendo a um total de 1095 dias de serviço efetivo» counted in «ano escolar em
  curso e aos dois anos escolares imediatamente anteriores, desde que prestados em horário anual e
  completo». The concurso is opened in March (art. 6 n.º 1), and no number says up to which day the
  current school year counts.
  - If only the days actually served up to the candidacy count, the window holds at most 944 days,
    so the right can never arise (`window_at_candidacy_short`).
  - If the whole current school year counts, three school years hold 1095 or 1096 days
    (`window_max_1096`), so the right can arise and that defect disappears. One remains only if the
    days are calendar days of contract: art. 10 n.º 9 calls "anual" a contract starting as late as
    the start of lessons, and three annual complete contracts starting together ≥ 2 days after 1
    September miss 1095 (`annual_contracts_late_start_miss_1095`). If each annual contract counts as
    a full year, it disappears too.
* DLR 22/2012/A [anexo] art. 9 n.º 4 k) (depends on the reading): «Ser titular de quadro de ilha e
  candidatar-se a provimento em quadro de escola, noutro grupo de recrutamento». Alíneas j), l), m)
  extend the tier to titulars of a «quadro de zona pedagógica de Portugal continental ou da Região
  Autónoma da Madeira», k) does not. If the list is exhaustive and that extension does not reach k),
  such a teacher, admitted by art. 5 n.º 3 (reciprocity, «pretendam mudar de grupo de
  recrutamento»), who applies to a quadro de escola in another group fits no criterion of n.º 4
  (`qzp_change_group_to_school_no_tier`). If the extension reaches k), or if whoever fits no
  criterion ranks after those who fit one, the defect disappears. `art9InternalKey` encodes the
  first reading; no definition encodes the second.

## Notes (not findings)
* Art. 4 n.º 8 b) does not say whether interested teachers are taken first when they are too few;
  the two readings differ (`redeploy_readings_differ`).
* Art. 4-B n.º 4 identifies schools "com carência" by reference to art. 4 n.º 12, which lists the
  quadro places with stability incentives; read as that list.
* Art. 10 n.º 1 b) cuts n at the last day of the month of the course and repeats «até ao termo do
  ano escolar imediatamente anterior»; the first limit is the operative one.
* Art. 10 n.º 1 and art. 11 n.º 1 use the same cut-off (31 August before the opening year) since
  the concurso opens in March.
* Art. 11 is shown with vigor 2017-04-12 (no later amendment in the DB).
* Art. 21 n.º 4 a) (incapacitating disease) is a special case of b), so a) only ranks first.

## Left out
* Art. 4 n.º 1 (every school unit has an establishment), n.os 6 and 7 (numbers of pupils that are
  «tido em consideração», with no measure) and n.º 12 (list of places, set by resolution).
* Art. 5 n.os 1, 6 and 7 (aims of the procedures) and n.º 10 (a candidate may apply to every group
  for which they are qualified).
* Art. 9 n.os 1–3: they send to the graduations of arts. 10 and 11.
* Art. 10 n.os 4–7 (service-counting rules from other diplomas), n.º 8 (which course counts for the
  Educação Especial groups, «consoante opção» of the candidate) and n.º 10 (years of a running
  appraisal period, also for art. 11 by its n.º 5); art. 11 n.º 3 c) (which course counts).
* Art. 14 n.os 1, 3, 5 and 6 and art. 15 n.os 1 and 2: drafting, homologation and notice of the
  lists; art. 15 n.º 7 sending to art. 25 n.os 6–7 (not in this batch).
* Art. 16 n.º 1 (urgency of the contract), art. 17 n.º 1 (printed form) and the LTFP notice period
  of art. 17 n.º 6 (a parameter).
* Art. 20 n.º 4 (quotas set by portaria), art. 21 n.º 1 (an application is needed) and n.º 9
  (portaria).
* The revoked numbers: art. 4 n.º 3, art. 4-B n.º 3, art. 9 n.os 6 and 9, art. 15 n.º 3 and art. 21
  n.os 3 and 5–8.
-/

namespace Law.Acts.DLR_22_2012_A.P013

open Law Law.Prazos

/-! ## Common notions -/

/-- Kind of staff establishment. -/
inductive Quadro | escola | ilha
  deriving DecidableEq, Repr

/-- Working-day deadline: the day of the `k`-th working day after `s` (day numbers). -/
def wdEnd (C : Cal) (s k : Nat) : Nat := addC C.biz s k

/-! ## Art. 4 — quadros de escola -/

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 4 (vigor 2026-01-22). Places to add to a school
establishment in a recruitment group: the consecutive fixed-term contracts of the last three
school years in so far as they exceed the existing establishment, only for permanent needs. -/
def art4PlacesToAdd (consecutiveContracts existing : Nat) (permanentNeeds : Bool) : Nat :=
  if permanentNeeds then consecutiveContracts - existing else 0

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 5 (vigor 2026-01-22). Reduction hours (age and
service) may also be counted only if the new places create no surplus teachers. -/
def art4MayCountReductionHours (createsSurplus : Bool) : Bool := !createsSurplus

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 2 (vigor 2026-01-22). Joint finance+education portaria
when the global totals increase, education portaria otherwise. -/
inductive Portaria | conjunta | educacao
  deriving DecidableEq, Repr

def art4Portaria (increasesTotals : Bool) : Portaria :=
  if increasesTotals then .conjunta else .educacao

/-- The portaria is published at least two working days before the opening of the procedure, counted
back from it: «até dois dias úteis antes da abertura do procedimento concursal».

Source: DLR 22/2012/A [anexo] art. 4 n.º 2 (vigor 2026-01-22); DL 4/2015 [anexo] art. 87 b), c)
(vigor 1900-01-01), counted back. -/
def art4PortariaInTime (C : Cal) (published opening : Nat) : Bool :=
  decide (wdEnd C (published - 1) 2 < opening)

/-- For an opening on Tuesday 17 March 2026, Sunday the 15th is too late and Friday the 13th is in
time. -/
example :
    let publishedOn := fun day : Date =>
      art4PortariaInTime pt day.toDays (Date.toDays ⟨2026, 3, 17⟩)
    publishedOn ⟨2026, 3, 15⟩ = false ∧ publishedOn ⟨2026, 3, 13⟩ = true := by decide +kernel

/-- A school-establishment teacher in surplus. -/
structure Surplus where
  grad : Nat
  interested : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 8 a) (vigor 2026-01-22). More interested teachers than
needed (`k` places): the interested are taken by decreasing graduation. -/
def redeployA (pool : List Surplus) (k : Nat) (t : Surplus) : Bool :=
  t.interested && decide ((pool.filter (fun u => u.interested && decide (t.grad < u.grad))).length < k)

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 8 b) (vigor 2026-01-22). Too few interested: reading 1,
all interested go, the rest are taken by increasing graduation. -/
def redeployB1 (pool : List Surplus) (k : Nat) (t : Surplus) : Bool :=
  let nInt := (pool.filter (·.interested)).length
  t.interested ||
    decide ((pool.filter (fun u => !u.interested && decide (u.grad < t.grad))).length < k - nInt)

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 8 b) (vigor 2026-01-22). Reading 2: the `k` teachers
are taken by increasing graduation, regardless of interest. -/
def redeployB2 (pool : List Surplus) (k : Nat) (t : Surplus) : Bool :=
  decide ((pool.filter (fun u => decide (u.grad < t.grad))).length < k)

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 8 (vigor 2026-01-22). Which rule applies. -/
def redeploy (pool : List Surplus) (k : Nat) (t : Surplus) : Bool :=
  if k < (pool.filter (·.interested)).length then redeployA pool k t else redeployB1 pool k t

theorem redeploy_readings_differ :
    let p : List Surplus := [⟨10, true⟩, ⟨20, false⟩, ⟨5, false⟩]
    redeployB1 p 2 ⟨10, true⟩ = true ∧ redeployB1 p 2 ⟨5, false⟩ = true ∧
    redeployB2 p 2 ⟨10, true⟩ = true ∧ redeployB2 p 2 ⟨5, false⟩ = true ∧
    redeployB1 p 1 ⟨10, true⟩ = true ∧ redeployB2 p 1 ⟨10, true⟩ = false := by decide

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 9 (vigor 2026-01-22). Preference lists due by 1 August
of the year. -/
def art4PrefsInTime (year : Nat) (sent : Date) : Bool := decide (sent ≤ ⟨year, 8, 1⟩)

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 10 (vigor 2026-01-22). Renewal of the redeployment
while the teaching schedule subsists, up to four years in total. -/
def art4Renewable (yearsSoFar : Nat) (scheduleSubsists : Bool) : Bool :=
  scheduleSubsists && decide (yearsSoFar < 4)

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 11 (vigor 2026-01-22). Return to the origin unit when
it has a teaching schedule for the next year. -/
def art4MayReturn (originHasSchedule : Bool) : Bool := originHasSchedule

/-- Source: DLR 22/2012/A [anexo] art. 4 n.º 13 (vigor 2026-01-22). Access to the one-year mobility
of ECD art. 96 only with a definitive bond. -/
def art4MobilityArt96 (definitiveBond : Bool) : Bool := definitiveBond

/-! ## Art. 4-B — vacancies from fixed-term contracts -/

/-- Source: DLR 22/2012/A [anexo] art. 4-B n.os 1 e 4 (vigor 2026-01-22). The vacancy opens in the
island establishment, or in the school establishment where there is carência (art. 4 n.º 12). -/
def art4BVacancyQuadro (carencia : Bool) : Quadro := if carencia then .escola else .ilha

/-- Source: DLR 22/2012/A [anexo] art. 4-B n.os 1, 2 e 6 (vigor 2026-01-22). Island-establishment
vacancies: annual complete contract series over the concurso year and the two before, minus the
vacancies opened in the island's school establishments and those opened under n.º 5. -/
def art4BNetVacancies (series schoolVacancies n5Vacancies : Nat) : Nat :=
  series - schoolVacancies - n5Vacancies

theorem vacancies_net_le (s a b : Nat) : art4BNetVacancies s a b ≤ s := by
  unfold art4BNetVacancies; omega

/-- Source: DLR 22/2012/A [anexo] art. 4-B n.os 5 e 7 (vigor 2026-01-22). Personal right to an
island-establishment vacancy (in the group of the last annual contract): uninterrupted fixed-term
contracts with professional qualification totalling 1095 days of effective service, counted in
the current and two previous school years, annual complete schedules only. -/
def art4BRight1095 (annualCompleteDays : Nat) (uninterrupted qualified : Bool) : Bool :=
  uninterrupted && qualified && decide (1095 ≤ annualCompleteDays)

/-- Length of the school year 1 Sept `y` – 31 Aug `y+1` (art. 10 n.º 9 places its end on 31 August). -/
def schoolYearLen (y : Nat) : Nat := (Date.toDays ⟨y + 1, 9, 1⟩) - (Date.toDays ⟨y, 9, 1⟩)

/-- Days from 1 Sept `y-2` to `cutoff` inclusive: the art. 4-B n.º 7 window for a candidacy in the
school year starting in `y`. -/
def windowDaysTo (y : Nat) (cutoff : Date) : Nat :=
  cutoff.toDays + 1 - (Date.toDays ⟨y - 2, 9, 1⟩)

/-- FINDING (depends on the reading). Concurso opened in March (art. 6 n.º 1) of the school year
that started in `y`: if the days count only up to the candidacy, taken as 31 March, the window never
reaches 1095 days (checked for 2012–2100). If the whole current school year counts, it can
(`window_max_1096`). -/
theorem window_at_candidacy_short_aux :
    ∀ i, i < 89 → windowDaysTo (2012 + i) ⟨2012 + i + 1, 3, 31⟩ ≤ 944 := by decide

theorem window_at_candidacy_short :
    ∀ y, 2012 ≤ y → y ≤ 2100 → windowDaysTo y ⟨y + 1, 3, 31⟩ ≤ 944 := by
  intro y h1 h2
  have := window_at_candidacy_short_aux (y - 2012) (by omega)
  rwa [show 2012 + (y - 2012) = y by omega] at this

/-- Three consecutive school years hold at most 1096 days (2012–2100). -/
theorem window_max_1096_aux :
    ∀ i, i < 89 → schoolYearLen (2012 + i - 2) + schoolYearLen (2012 + i - 1)
      + schoolYearLen (2012 + i) ≤ 1096 := by decide

theorem window_max_1096 :
    ∀ y, 2012 ≤ y → y ≤ 2100 →
      schoolYearLen (y - 2) + schoolYearLen (y - 1) + schoolYearLen y ≤ 1096 := by
  intro y h1 h2
  have := window_max_1096_aux (y - 2012) (by omega)
  rwa [show 2012 + (y - 2012) = y by omega] at this

/-- FINDING (depends on the reading). If the days of art. 4-B n.º 5 are calendar days of contract,
three annual complete contracts each starting `k ≥ 2` days after 1 September (allowed by art. 10 n.º
9) never reach 1095 days. If each annual contract counts as a full year, they do. -/
theorem annual_contracts_late_start_miss_1095 :
    ∀ y, 2012 ≤ y → y ≤ 2100 → ∀ k, 2 ≤ k → k ≤ 30 →
      art4BRight1095 ((schoolYearLen (y - 2) - k) + (schoolYearLen (y - 1) - k)
        + (schoolYearLen y - k)) true true = false := by
  intro y h1 h2 k hk1 hk2
  have := window_max_1096 y h1 h2
  unfold art4BRight1095
  simp only [Bool.true_and, decide_eq_false_iff_not]
  omega

/-! ## Art. 5 — procedure types and admission -/

/-- Source: DLR 22/2012/A [anexo] art. 5 n.º 2 (vigor 2026-01-22). -/
inductive Proc | internoProvimento | externoProvimento | internoAfetacao | contratacao
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 5 n.º 3 (vigor 2026-01-22). Internal provision: regional
quadro teachers, or national public quadro teachers under reciprocity. -/
def art5InternoAdmitted (regionalQuadro nationalQuadro reciprocity : Bool) : Bool :=
  regionalQuadro || (nationalQuadro && reciprocity)

/-- Source: DLR 22/2012/A [anexo] art. 5 n.º 4 (vigor 2026-01-22). External provision in school
establishments: professionalised teachers outside the school quadros, or habilitação própria. -/
def art5ExternoEscolaAdmitted (professionalised inSchoolQuadro habPropria : Bool) : Bool :=
  (professionalised && !inSchoolQuadro) || habPropria

/-- Source: DLR 22/2012/A [anexo] art. 5 n.º 5 (vigor 2026-01-22); also art. 20 n.º 9. External
provision in island establishments: both conditions cumulatively. -/
def art5ExternoIlhaAdmitted (opposedSchoolNotPlaced stillFixedTermOpponent : Bool) : Bool :=
  opposedSchoolNotPlaced && stillFixedTermOpponent

/-- Level taught, for art. 5 n.º 9. -/
inductive Level | preEscolar | primeiroCiclo | outro
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 5 n.os 8 e 9 (vigor 2026-01-22). Fixed-term hiring: professional
or own habilitation (incl. long unpaid leave), but only professionalised for pre-school and 1.º ciclo. -/
def art5ContratacaoAdmitted (lvl : Level) (habProfissional habPropria : Bool) : Bool :=
  match lvl with
  | .preEscolar | .primeiroCiclo => habProfissional
  | .outro => habProfissional || habPropria

theorem fixedTerm_preschool_only_prof (p : Bool) :
    art5ContratacaoAdmitted .preEscolar false p = false ∧
    art5ContratacaoAdmitted .outro false true = true := by cases p <;> decide

/-! ## Art. 6 — opening -/

/-- Source: DLR 22/2012/A [anexo] art. 6 n.os 1, 2 e 3 (vigor 2026-01-22). Opening window in year
`y`: provision procedures in March; afetação in May or June; fixed-term hiring by the end of the
first week of July (read as 7 July), possibly together with the external procedure. -/
def art6OpeningOk (p : Proc) (y : Nat) (d : Date) : Bool :=
  match p with
  | .internoProvimento | .externoProvimento => d.y == y && d.m == 3
  | .internoAfetacao => d.y == y && (d.m == 5 || d.m == 6)
  | .contratacao => d.y == y && decide (d ≤ ⟨y, 7, 7⟩)

/-- Source: DLR 22/2012/A [anexo] art. 6 n.os 1, 2 e 3 (vigor 2026-01-22). Application period in
working days. -/
def art6Period : Proc → Nat
  | .internoProvimento | .externoProvimento => 8
  | .internoAfetacao | .contratacao => 5

def art6ApplicationEnd (C : Cal) (p : Proc) (published : Nat) : Nat :=
  wdEnd C published (art6Period p)

/-- Contents of an opening notice. -/
structure Notice where
  nature : Bool
  requirements : Bool
  placesNumberAndLocation : Bool
  entityAndDocs : Bool
  listsLocation : Bool
  appealAddress : Bool
  electronicForm : Bool

/-- Source: DLR 22/2012/A [anexo] art. 6 n.os 4 e 5 (vigor 2026-01-22). Mandatory contents; the
number and place of posts only for the provision procedures. -/
def art6NoticeOk (p : Proc) (n : Notice) : Bool :=
  n.nature && n.requirements && n.entityAndDocs && n.listsLocation && n.appealAddress &&
    n.electronicForm &&
    (match p with
     | .internoProvimento | .externoProvimento => n.placesNumberAndLocation
     | _ => true)

/-! ## Art. 9 — priority criteria -/

/-- Index of the first satisfied criterion (0 = highest priority). -/
def firstTier (cs : List Bool) : Option Nat := cs.findIdx? id

/-- Quadro held by an internal candidate. -/
inductive Origin | escola | ilha | qzp | none
  deriving DecidableEq, Repr

structure InternalCand where
  origin : Origin
  target : Quadro
  sameGroup : Bool
  /-- accepts ≥ 5 years in a quadro de escola with stability incentives (art. 4 n.º 12) -/
  incentive5 : Bool
  definitive : Bool
  longUnpaidLeave : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 9 n.º 4 (vigor 2026-01-22). Internal-provision tiers a)–n)
(e) revoked), in decreasing order. -/
def art9InternalTiers (c : InternalCand) : List Bool :=
  let esc := c.origin == .escola
  let ilha := c.origin == .ilha
  let ilhaQzp := c.origin == .ilha || c.origin == .qzp
  let toEsc := c.target == .escola
  let toIlha := c.target == .ilha
  [ esc && toEsc && c.sameGroup && c.incentive5          -- a)
  , esc && toEsc && !c.sameGroup && c.incentive5         -- b)
  , ilha && toEsc && c.sameGroup && c.incentive5         -- c)
  , ilha && toEsc && !c.sameGroup && c.incentive5        -- d)
  , esc && toEsc && c.sameGroup                          -- f)
  , esc && toIlha && c.sameGroup                         -- g)
  , esc && toEsc && !c.sameGroup                         -- h)
  , esc && toIlha && !c.sameGroup                        -- i)
  , ilhaQzp && toEsc && c.sameGroup                      -- j)
  , ilha && toEsc && !c.sameGroup                        -- k)
  , ilhaQzp && toIlha && c.sameGroup                     -- l)
  , ilhaQzp && toIlha && !c.sameGroup                    -- m)
  , c.longUnpaidLeave ]                                  -- n)

/-- Source: DLR 22/2012/A [anexo] art. 9 n.º 4 (vigor 2026-01-22). Sort key: tier, then definitive
bond first ("prevalecendo os docentes com vínculo definitivo"). -/
def art9InternalKey (c : InternalCand) : Option (Nat × Nat) :=
  (firstTier (art9InternalTiers c)).map (fun t => (t, if c.definitive then 0 else 1))

/-- FINDING (depends on the reading). If the list of art. 9 n.º 4 is exhaustive and the extension of
j), l), m) to the QZP does not reach k), a continental/Madeira QZP titular moving to a quadro de
escola in another group (admitted by art. 5 n.º 3) fits no tier, while a quadro-de-ilha titular in
the same situation gets k). Otherwise there is no such gap. -/
theorem qzp_change_group_to_school_no_tier (d : Bool) :
    art9InternalKey ⟨.qzp, .escola, false, false, d, false⟩ = none ∧
    art9InternalKey ⟨.ilha, .escola, false, false, d, false⟩ = some (9, if d then 0 else 1) ∧
    art9InternalKey ⟨.qzp, .escola, true, false, d, false⟩ = some (8, if d then 0 else 1) ∧
    art9InternalKey ⟨.qzp, .ilha, false, false, d, false⟩ = some (11, if d then 0 else 1) ∧
    art5InternoAdmitted false true true = true := by
  cases d <;> decide

structure ExternalCand where
  habProf : Bool
  habPropria : Bool
  /-- n.º 5 a): 3 complete consecutive years contracted in the same school/group with incentives,
  vacancy apurada under art. 4-B n.º 4, accepts 5 years there -/
  sameSchool3yIncentive : Bool
  accepts5Incentive : Bool
  /-- Azores bursary, ≥ 3 years professionalised in Azores schools, or Azores internship -/
  azoresLink : Bool
  /-- 1095 days (annual complete) in this and the two previous years, same group, opposing all -/
  days1095AllQuadros : Bool
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 9 n.º 5 (vigor 2026-01-22). External school-provision tiers
a), c)–h) (b) revoked). -/
def art9ExternalSchoolTiers (c : ExternalCand) : List Bool :=
  [ c.habProf && c.sameSchool3yIncentive                 -- a)
  , c.habProf && c.accepts5Incentive && c.azoresLink     -- c)
  , c.habProf && c.accepts5Incentive                     -- d)
  , c.habProf && c.days1095AllQuadros                    -- e)
  , c.habProf && c.azoresLink                            -- f)
  , c.habProf                                            -- g)
  , c.habPropria ]                                       -- h)

/-- Source: DLR 22/2012/A [anexo] art. 9 n.º 7 (vigor 2026-01-22). External island-provision tiers:
a) as n.º 5 e); b) ≥ 1095 days in the four previous school years; c) ≥ 1460 days; d) habProf. -/
def art9ExternalIslandTiers (c : ExternalCand) (days4y daysTotal : Nat) (qualified : Bool) : List Bool :=
  [ c.habProf && c.days1095AllQuadros
  , qualified && decide (1095 ≤ days4y)
  , qualified && decide (1460 ≤ daysTotal)
  , c.habProf ]

/-- Tier obtained in the preceding external procedure (indices of `art9ExternalSchoolTiers`). -/
def tierA : Nat := 0
def tierC : Nat := 1
def tierE : Nat := 3
def tierF : Nat := 4
def tierG : Nat := 5

/-- Source: DLR 22/2012/A [anexo] art. 9 n.º 8 (vigor 2026-01-22). Fixed-term hiring tiers c)–i)
(a), b) revoked): c)/d) staying in the same school/group with incentives after being ranked in
n.º 5 a)/c); e)–g) ranked in n.º 5 e)/f)/g) of the preceding external procedure. -/
def art9FixedTermTiers (habProf habPropria staysSameSchoolIncentive : Bool)
    (prevTier : Option Nat) : List Bool :=
  [ habProf && staysSameSchoolIncentive && prevTier == some tierA
  , habProf && staysSameSchoolIncentive && prevTier == some tierC
  , habProf && prevTier == some tierE
  , habProf && prevTier == some tierF
  , habProf && prevTier == some tierG
  , habProf
  , habPropria ]

/-! ## Art. 10 — graduação profissional -/

/-- Days / 365 rounded up to the thousandth, in thousandths ("arredondado por excesso"). -/
def ceilMilli (days : Nat) : Nat := (days * 1000 + 364) / 365

theorem ceilMilli_ge (days : Nat) : days * 1000 ≤ ceilMilli days * 365 := by
  unfold ceilMilli; omega

/-- Source: DLR 22/2012/A [anexo] art. 10 n.º 1 (vigor 2026-01-22). Professional graduation in
half-thousandths of a valor: classification (thousandths) + N × 1 + n × 0,5. -/
def gradProfHalfMilli (clsMilli daysAfter daysBefore : Nat) : Nat :=
  2 * clsMilli + 2 * ceilMilli daysAfter + ceilMilli daysBefore

theorem grad_mono_N (c a a' b : Nat) (h : a ≤ a') :
    gradProfHalfMilli c a b ≤ gradProfHalfMilli c a' b := by
  unfold gradProfHalfMilli ceilMilli
  have : (a * 1000 + 364) / 365 ≤ (a' * 1000 + 364) / 365 := Nat.div_le_div_right (by omega)
  omega

/-- Source: DLR 22/2012/A [anexo] art. 10 n.º 11 (vigor 2026-01-22). First internal-provision
candidacy after more than one school year in the same quadro de escola: +0,5 per year, max 3 valores
(thousandths). -/
def bonusMilli (yearsSameQuadro : Nat) (firstInternal : Bool) : Nat :=
  if firstInternal && decide (1 < yearsSameQuadro) then min (500 * yearsSameQuadro) 3000 else 0

theorem bonus_le_3 (y : Nat) (f : Bool) : bonusMilli y f ≤ 3000 := by
  unfold bonusMilli; split <;> omega

theorem bonus_cliff : bonusMilli 1 true = 0 ∧ bonusMilli 2 true = 1000 ∧
    ∀ y, 6 ≤ y → bonusMilli y true = 3000 := by
  refine ⟨by decide, by decide, fun y hy => ?_⟩
  unfold bonusMilli
  simp only [Bool.true_and]
  rw [if_pos (by simp; omega)]; omega

/-- Ranking data. -/
structure ProfRank where
  grad : Nat
  totalService : Nat
  cls : Nat
  age : Nat

/-- Source: DLR 22/2012/A [anexo] art. 10 n.os 2 e 3 (vigor 2026-01-22). Within a tier, decreasing
graduation; ties: more total service, higher classification, older. -/
def art10Above (a b : ProfRank) : Bool :=
  decide (b.grad < a.grad) ||
  (a.grad == b.grad && (decide (b.totalService < a.totalService) ||
    (a.totalService == b.totalService && (decide (b.cls < a.cls) ||
      (a.cls == b.cls && decide (b.age < a.age))))))

/-- Source: DLR 22/2012/A [anexo] art. 10 n.º 9 (vigor 2026-01-22). Annual schedule (for fixed-term
placement, not pay): from at latest the last lesson-start day to 31 August of the same school year. -/
def art10Annual (start finish lastLessonStart : Date) (schoolYearEndYear : Nat) : Bool :=
  decide (start ≤ lastLessonStart) && finish == ⟨schoolYearEndYear, 8, 31⟩

/-! ## Art. 11 — graduação académica -/

/-- Source: DLR 22/2012/A [anexo] art. 11 n.os 1 e 3 e) (vigor 2017-04-12). Academic graduation
(thousandths): academic classification (tenths, 0–20) + N, without the service required for the
habilitação própria. -/
def gradAcadMilli (clsTenths serviceDays requiredDays : Nat) : Nat :=
  clsTenths * 100 + ceilMilli (serviceDays - requiredDays)

/-- Round half up of `a / b` (b > 0). -/
def roundDiv (a b : Nat) : Nat := (2 * a + b) / (2 * b)

/-- Source: DLR 22/2012/A [anexo] art. 11 n.º 3 a) (vigor 2017-04-12). M = (Mc + Ma)/2 to the
tenth (inputs in tenths). -/
def art11M (mcTenths maTenths : Nat) : Nat := roundDiv (mcTenths + maTenths) 2

/-- Source: DLR 22/2012/A [anexo] art. 11 n.º 3 b) (vigor 2017-04-12). Several courses: arithmetic
mean to the tenth. -/
def art11MeanCourses (cls : List Nat) : Nat := roundDiv cls.sum cls.length

/-- Source: DLR 22/2012/A [anexo] art. 11 n.º 3 d) (vigor 2017-04-12). No degree: weighted mean of
the passed higher-education subjects, weight 2 annual, 1 semestral, to the tenth. -/
def art11Weighted (subjects : List (Nat × Bool)) : Nat :=
  let w := fun (p : Nat × Bool) => if p.2 then 2 else 1
  roundDiv (subjects.map (fun p => w p * p.1)).sum (subjects.map w).sum

example : art11M 145 132 = 139 := by decide
example : art11Weighted [(140, true), (110, false)] = 130 := by decide

structure AcadRank where
  grad : Nat
  nMilli : Nat
  cls : Nat
  age : Nat

/-- Source: DLR 22/2012/A [anexo] art. 11 n.os 2 e 4 (vigor 2017-04-12). Within each habilitação
própria escalão: decreasing graduation; ties: larger N, higher classification, older. -/
def art11Above (a b : AcadRank) : Bool :=
  decide (b.grad < a.grad) ||
  (a.grad == b.grad && (decide (b.nMilli < a.nMilli) ||
    (a.nMilli == b.nMilli && (decide (b.cls < a.cls) ||
      (a.cls == b.cls && decide (b.age < a.age))))))

/-! ## Art. 14 — lists -/

/-- Source: DLR 22/2012/A [anexo] art. 14 n.º 2 (vigor 2026-01-22). Reclamação within 5 working
days of the BEP notice of the draft list. -/
def art14ReclamacaoEnd (C : Cal) (notice : Nat) : Nat := wdEnd C notice 5

/-- Source: DLR 22/2012/A [anexo] art. 14 n.os 4 e 10 (vigor 2026-01-22). Withdrawal (total or of
options; no other change) until the working day before the placements. -/
def art14WithdrawalOk (C : Cal) (day placements : Nat) (otherChange : Bool) : Bool :=
  !otherChange && decide (roll C.biz day < placements)

/-- Source: DLR 22/2012/A [anexo] art. 14 n.os 7 e 8 (vigor 2026-01-22). Recurso (no suspensive
effect) within 3 working days of the homologation notice; decided within 10 working days. -/
def art14RecursoEnd (C : Cal) (notice : Nat) : Nat := wdEnd C notice 3
def art14DecisionEnd (C : Cal) (filed : Nat) : Nat := wdEnd C filed 10

/-- Source: DLR 22/2012/A [anexo] art. 14 n.º 9 (vigor 2026-01-22). No reclamação = tacit acceptance. -/
def art14TacitAcceptance (reclaimed : Bool) : Bool := !reclaimed

/-! ## Art. 15 — placements -/

/-- Source: DLR 22/2012/A [anexo] art. 15 n.os 4 e 5 (vigor 2026-01-22). Acceptance in the
application within 3 working days of the BEP notice; otherwise non-acceptance. -/
def art15Accepted (C : Cal) (notice : Nat) (communicated : Option Nat) : Bool :=
  match communicated with
  | some d => decide (d ≤ wdEnd C notice 3)
  | none => false

structure Sanction where
  barredThisAndNextYear : Bool
  cannotApplyThoseYears : Bool
  bondCeases : Bool
  deriving DecidableEq, Repr

def noSanction : Sanction := ⟨false, false, false⟩

/-- Source: DLR 22/2012/A [anexo] art. 15 n.º 6 (vigor 2026-01-22). Non-acceptance: barred this and
the next school year, cannot apply, bond ceases for quadro titulars; none if the director regional
deems the motive atendível. -/
def art15Sanction (accepted quadroTitular atendivel : Bool) : Sanction :=
  if accepted || atendivel then noSanction else ⟨true, true, quadroTitular⟩

/-- Source: DLR 22/2012/A [anexo] art. 15 n.º 7 (vigor 2026-01-22). A barred teacher may still be
hired through a school offer if no other legally qualified candidate exists and it is authorised. -/
def art15SchoolOfferOk (noOtherQualified authorised : Bool) : Bool := noOtherQualified && authorised

/-- Source: DLR 22/2012/A [anexo] art. 15 n.º 8 (vigor 2026-01-22). Provision placements: at least
the first year where placed. -/
def art15MinYears : Nat := 1

/-! ## Art. 16 — open-ended contract -/

/-- Source: DLR 22/2012/A [anexo] art. 16 n.º 4 (vigor 2026-01-22). Contract from 1 September after
the placement; presentation on the first working day of September. -/
def art16ContractStart (y : Nat) : Date := ⟨y, 9, 1⟩
def art16Presentation (C : Cal) (y : Nat) : Nat := roll C.biz (art16ContractStart y).toDays

/-- Source: DLR 22/2012/A [anexo] art. 16 n.os 4, 5, 6 e 7 (vigor 2026-01-22). Compliance: present
in person on the first working day, or (holidays, parental leave, illness or other legal motive)
communicate that day and prove within 5 days. Absence annuls the placement, bars the contract and
the next two school years, unless excused by despacho. -/
def art16Complied (C : Cal) (y : Nat) (presentedOn : Option Nat) (legalMotive : Bool)
    (communicatedOn proofOn : Option Nat) : Bool :=
  let p := art16Presentation C y
  (presentedOn == some p) ||
  (legalMotive && communicatedOn == some p &&
    match proofOn with
    | some d => decide (d ≤ p + 5)
    | none => false)

def art16Sanction (complied excused : Bool) : Sanction :=
  if complied || excused then noSanction else ⟨true, true, true⟩

/-- Source: DLR 22/2012/A [anexo] art. 16 n.º 2 (vigor 2026-01-22). Teachers placed without
professional habilitation: probation until professionalisation, within four years of the first
courses' opening, extendable by up to two more if the delay is not imputable. Years as day counts. -/
def art16ProbationLimitYears (notImputable : Bool) : Nat := if notImputable then 6 else 4

def art16ProbationOk (openingYear completionYear : Nat) (notImputable : Bool) : Bool :=
  decide (completionYear ≤ openingYear + art16ProbationLimitYears notImputable)

/-- Source: DLR 22/2012/A [anexo] art. 16 n.º 3 (vigor 2026-01-22). Probation ends on day 1 of the
month after professionalisation. -/
def art16ProbationEnd (t : Date) : Date :=
  if t.m = 12 then ⟨t.y + 1, 1, 1⟩ else ⟨t.y, t.m + 1, 1⟩

/-- Source: DLR 22/2012/A [anexo] art. 16 n.os 8 e 9 (vigor 2026-01-22). Written form with both
signatures, otherwise void. -/
def art16ContractValid (written teacherSigned directorSigned : Bool) : Bool :=
  written && teacherSigned && directorSigned

/-! ## Art. 17 — formalisation -/

/-- Source: DLR 22/2012/A [anexo] art. 17 n.os 2 e 3 (vigor 2026-01-22). Documents within 30 days of
signature, +30 on request for motivos atendíveis. -/
def art17DocsDeadline (signed : Date) (extended : Bool) : Date :=
  signed.addDays (if extended then 60 else 30)

/-- Required documents of n.º 2. -/
inductive Doc | identificacao | habilitacoes | robustez | registoCriminal | militar
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 17 n.º 4 (vigor 2026-01-22). Documents a), b), c), e) are
dispensed for teachers who served the previous school year, whose file holds them, with an
interruption ≤ 180 days since the last base pay. -/
def art17Required (servedPrevYear inFile : Bool) (interruptionDays : Nat) (d : Doc) : Bool :=
  let dispensed := servedPrevYear && inFile && decide (interruptionDays ≤ 180)
  match d with
  | .registoCriminal => true
  | _ => !dispensed

theorem criminal_record_never_dispensed (s f : Bool) (i : Nat) :
    art17Required s f i .registoCriminal = true := rfl

/-- Source: DLR 22/2012/A [anexo] art. 17 n.º 5 (vigor 2026-01-22). Imputable breach: cessation,
barred this and the next school year and from those procedures. -/
def art17Sanction (imputableBreach : Bool) : Sanction :=
  if imputableBreach then ⟨true, true, true⟩ else noSanction

/-- Source: DLR 22/2012/A [anexo] art. 17 n.º 6 (vigor 2026-01-22). Indemnity: base pay for the
missing part of the LTFP notice (parameter), unless the motive could not be known earlier. -/
def art17Indemnity (dailyBase : Cents) (requiredNotice givenNotice : Nat) (unforeseeable : Bool) : Cents :=
  if unforeseeable then 0 else dailyBase * ((requiredNotice - givenNotice : Nat) : Int)

/-! ## Art. 20 — external provision -/

/-- Source: DLR 22/2012/A [anexo] art. 20 n.os 1, 2, 3 e 5 (vigor 2026-01-22). Admission: professional
habilitation, or master's student completing by the day before the list publication, or habilitação
própria; plus ECD art. 35 requirements (an input). -/
def art20Admitted (habProf habPropria ecdReqs : Bool) (mastersCompletion : Option Nat)
    (listPublication : Nat) : Bool :=
  ecdReqs && (habProf || habPropria ||
    match mastersCompletion with
    | some d => decide (d + 1 ≤ listPublication)
    | none => false)

inductive LangTest | mandatory | mayBeDemanded | waived
  deriving DecidableEq, Repr

/-- Source: DLR 22/2012/A [anexo] art. 20 n.os 6 e 8 (vigor 2026-01-22). Portuguese test: waived with
≥ 5 years in Portuguese public education; else mandatory for non-Portuguese non-Lusophone nationals
whose qualifications were not obtained in a Lusophone country; else may be demanded. -/
def art20LangTest (portuguese lusophoneNational lusophoneQualification : Bool)
    (yearsPublicPT : Nat) : LangTest :=
  if 5 ≤ yearsPublicPT then .waived
  else if !portuguese && !lusophoneNational && !lusophoneQualification then .mandatory
  else .mayBeDemanded

theorem language_test_waiver_dominates (a b c : Bool) (y : Nat) (h : 5 ≤ y) :
    art20LangTest a b c y = .waived := by
  unfold art20LangTest; simp [h]

/-- Source: DLR 22/2012/A [anexo] art. 20 n.º 7 (vigor 2026-01-22). Jury: three Portuguese-language
teachers with a definitive school-establishment bond and ≥ 5 years of service. -/
structure JuryMember where
  portugueseTeacher : Bool
  definitiveSchool : Bool
  yearsService : Nat

def art20JuryOk (j : List JuryMember) : Bool :=
  j.length == 3 && j.all (fun m => m.portugueseTeacher && m.definitiveSchool && decide (5 ≤ m.yearsService))

/-! ## Art. 21 — internal afetação -/

/-- Source: DLR 22/2012/A [anexo] art. 21 n.º 2 (vigor 2026-01-22). Island-establishment teachers who
do not apply for all schools of an island may be allocated to any unit of their island with a vacancy. -/
def art21FreeAllocation (appliedAllSchools : Bool) : Bool := !appliedAllSchools

structure AfetCand where
  /-- incapacitating disease (by despacho) needing treatment away / mobility aid -/
  incapacitating : Bool
  disease : Bool
  dependantDisease : Bool
  pregnant : Bool
  childUnder12m : Bool
  /-- distance (km) from own quadro's school to the place of care / target school -/
  distanceKm : Nat
  otherIsland : Bool
  origin : Quadro
  definitive : Bool
  sameGroup : Bool
  targetOtherIsland : Bool
  newIslandPlacement : Bool

/-- Source: DLR 22/2012/A [anexo] art. 21 n.º 4 (vigor 2026-01-22). Tiers a)–k), applied successively;
a)–e) need more than 20 km or another island. -/
def art21Tiers (c : AfetCand) : List Bool :=
  let far := decide (20 < c.distanceKm) || c.otherIsland
  let esc := c.origin == .escola
  let ilha := c.origin == .ilha
  [ c.incapacitating && far                                   -- a)
  , c.disease && far                                          -- b)
  , c.dependantDisease && far                                 -- c)
  , c.pregnant && far                                         -- d)
  , c.childUnder12m && far                                    -- e)
  , esc && c.definitive && c.sameGroup                        -- f)
  , ilha && c.sameGroup && !c.targetOtherIsland               -- g)
  , ilha && c.sameGroup && c.targetOtherIsland                -- h)
  , c.newIslandPlacement && c.sameGroup                       -- i)
  , esc && !c.sameGroup                                       -- j)
  , ilha && !c.sameGroup ]                                    -- k)

/-- Source: DLR 22/2012/A [anexo] art. 21 n.º 11 (vigor 2026-01-22). Placements under a)–e) are
destacamento por condições específicas. -/
def art21SpecificConditions (c : AfetCand) : Bool :=
  match firstTier (art21Tiers c) with
  | some t => decide (t < 5)
  | none => false

theorem distance_cliff_21 :
    let c : AfetCand := ⟨false, false, false, true, false, 20, false, .ilha, false, true, false, false⟩
    firstTier (art21Tiers c) = some 6 ∧
    firstTier (art21Tiers { c with distanceKm := 21 }) = some 3 := by decide

/-- Source: DLR 22/2012/A [anexo] art. 21 n.º 10 (vigor 2026-01-22). Island-establishment teachers
not placed by preference: a) any unit of own island with a vacancy, b) of the other islands applied
for in the preceding provision procedure, c) the last unit where they taught. -/
inductive Fallback | ownIsland | otherIslandApplied | lastUnit
  deriving DecidableEq, Repr

def art21Fallback (ownIslandVacancy appliedIslandVacancy : Bool) : Fallback :=
  if ownIslandVacancy then .ownIsland
  else if appliedIslandVacancy then .otherIslandApplied
  else .lastUnit

/-- Source: DLR 22/2012/A [anexo] art. 21 n.º 12 (vigor 2026-01-22). Unproven declarations in a)–e):
not admitted to the tier (before placement) or placement annulled (after). -/
inductive Unproven | notAdmitted | annulled
  deriving DecidableEq, Repr

def art21Unproven (alreadyPlaced : Bool) : Unproven :=
  if alreadyPlaced then .annulled else .notAdmitted

end Law.Acts.DLR_22_2012_A.P013
