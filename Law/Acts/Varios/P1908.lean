import Law.Common

/-!
# Varios batch 1908: Leis 25/2012, 10/2017, 73/2021, 8/2022; Portarias 635/1979, 794/2007, 202/2011

## Articles formalized
* Lei 25/2012 arts. 7, 19, 20: five-year efficacy of the advance-directive document (DAV), renewal by confirmation,
  survival when incapacity occurs during the term, the RENTEV caducity notice (at least 60 days before), the
  180-day regulation deadline and entry into force 30 days after publication.
* Lei 10/2017 arts. 3, 4: the consigned revenues (20 %, one third, 20 %, 90 % and whole items) and the 31 January
  list of contracts to be sent to the Assembleia (art. 4 n.º 3 b)).
* Lei 73/2021 arts. 11, 15: the no-reduction guarantee on transition of SEF staff (category, seniority, index, full
  service count), the three-year window for functional content, entry into force 180 days after publication.
* Lei 8/2022 arts. 9, 12: entry into force (90 days; next day for the Código Civil art. 1437 amendment) and the
  90-day transitional deadline to comply with art. 3 of the republished DL 268/94.
* Portaria 635/1979 [anexo] arts. 11, 16, 17, 18, 27, 30, 31: 2.ª categoria classification, minimum training,
  return-to-diving rule, 40 m pressure-chamber limit, who directs dives below 40 m, the mergulhador-vigia limits,
  when reserve divers are required.
* Portaria 794/2007 arts. 2, 4, 14: general access requirements (one listed exam >= 9,5), specific requirements by
  variant, the general-music-knowledge test (rounded average >= 8, no part < 5, dispensations) and selection.
* Portaria 202/2011 arts. 3, 5, 7, 8: the fees (1/2 UC; 1/5 or 1/10 UC), when they are paid, the quarterly split
  (25/50/25) and the per-entity formulas, payment on the last business day of the quarter's third month.

## Modelling choices and readings
* Money in integer cents, rates in milli-percent; the UC is a parameter. Divisions floor (texts do not say how).
* Day periods are counted with `Date.addDays` from the publication/entry date (the DB vigor of Lei 8/2022 art. 9,
  2022-04-10, equals publication + 90 days, `lei8_2022_entry_matches_vigor`).
* Lei 25/2012 art. 7: "cinco anos a contar da sua assinatura" is the same calendar day five years later; the
  document is effective on days `start <= t < expiry`. A confirmation (n.º 2) is read as starting a new five-year
  term from the confirmation date (the text does not say whether the new term runs from the confirmation or from
  the end of the old term). N.º 3 is read as: incapacity during the term stops caducity altogether.
* Lei 73/2021 art. 11: whether a category in the receiving force is "not lower" is a judgment across different
  careers, kept as a `Bool`; seniority and index are numeric.
* Portaria 635/1979: categories are numbered 1-4 with 1 the highest (arts. 9-12, read from the DB: 4.ª on entry,
  1.ª on promotion conditions), so "3.ª categoria ou superior" (art. 30 n.º 2) means category number <= 3.
  "Não devem / não deverão" are encoded as prohibitions. Art. 16 b) "dois treinos mensais, que consistem num
  mergulho ... e um exercício" is read as one hull dive of >= 90 min plus one search-and-rescue exercise per month.
* Portaria 794/2007: exam grades on the 0-20 scale in tenths (9,5 = 95); "arredondada às unidades" rounds half up.
  Art. 4 n.º 7 candidates (formação auditiva dispensed) have one part; their classification is read as that part.

## Findings
* Portaria 794/2007 art. 4 n.º 10 vs art. 14 n.º 1 b) (depends on the reading): art. 4 n.º 10
  approves the candidates with no part of the general test «inferior a 5 valores»; art. 14 n.º 1 b)
  selects candidates with each part «igual ou superior a 4». A candidate with parts 4 and 16 meets
  art. 14 but is not approved under art. 4 (`selection_vs_approval_conflict`). If the two rules
  apply together, because the test has «carácter eliminatório» (art. 4 n.º 11), the floor of 4 never
  binds (`art14_part_floor_dead`). If art. 14 is the special rule for the selection, it lowers the
  floor to 4 and the defect disappears; no definition encodes that precedence, and the portaria does
  not say which rule prevails.

## Notes (not findings)
* Portaria 794/2007: the rounding makes an average of 7,5 pass (`approved_iff`, `cliff_7_5`). Art. 4 n.º 7 speaks of
  a "ramo de Direção Coral e Formação Musical", a name that does not match the variants of arts. 2 and 14
  ("Composição, Direção e Formação Musical", "Execução", "Jazz"): kept as a separate `Bool`. Art. 14 n.º 1 b) does
  not carve out dispensed candidates (art. 4 n.º 5-7); encoded as satisfied when the part is dispensed.
* Portaria 202/2011 art. 7 heading says "identificação e localização do exequente"; the body (art. 3) is about the
  executado. Heading slip, no effect. Revoked alíneas d) leave the shares at 100 % (`shares_exhaust_art7/8`).
* Portaria 635/1979: a mergulhador-vigia can never reach the depths of arts. 18, 27 or 31 b)
  (`vigia_outside_deep_rules`); art. 11's "sargentos e praças ... sapador submarino" already hold 3.ª categoria by
  art. 10 (read from the DB); no conflict.
* Lei 8/2022 art. 9 in the DB carries the whole annex (republication of DL 268/94) as trailing text; the annex is
  not formalized here (it is the text of another act). Art. 12's object, art. 3 of DL 268/94, is only cited.
* Lei 25/2012 art. 7 n.º 2 refers to art. 3 n.º 1 for the form of the confirmation: kept as a `Bool` input.

## Left out
Lei 10/2017 art. 4 n.º 1, 2, 3 a) (competence and report contents) and the destination of revenues; Lei 73/2021
art. 11 n.º 2's weighting of functions (a `Bool`); Portaria 202/2011 electronic payment mechanics (art. 3 n.º 3-6,
art. 5 n.º 3-4) beyond who receives the money; Portaria 635/1979 art. 16 opening "com a maior continuidade possível".
-/

namespace Law.Acts.Varios.P1908

open Law

/-- Same calendar day `k` years later (29 Feb kept as 29 Feb; `Date` order still places it correctly). -/
def plusYears (t : Date) (k : Nat) : Date := ⟨t.y + k, t.m, t.d⟩

/-- `k` days before `t`. -/
def minusDays (t : Date) (k : Nat) : Date := Date.ofDays (t.toDays - k)

/-! ## Lei 25/2012 -/

/-- Source: Lei 25/2012 [corpo] art. 20 (vigor 1900-01-01). Publication date (DR 136/2012, 2012-07-16). -/
def lei25_2012_publication : Date := ⟨2012, 7, 16⟩

/-- Source: Lei 25/2012 [corpo] art. 20 (vigor 1900-01-01). Entry into force 30 days after publication. -/
def lei25_2012_entry : Date := Date.addDays lei25_2012_publication 30

/-- Source: Lei 25/2012 [corpo] art. 19 (vigor 1900-01-01). The Government regulates within 180 days of entry. -/
def lei25_2012_regulationDeadline : Date := Date.addDays lei25_2012_entry 180

example : lei25_2012_entry = ⟨2012, 8, 15⟩ := by decide +kernel
example : lei25_2012_regulationDeadline = ⟨2013, 2, 11⟩ := by decide +kernel

/-- Source: Lei 25/2012 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Efficacy term: five years. -/
def davTermYears : Nat := 5

/-- Source: Lei 25/2012 [corpo] art. 7 n.º 1 (vigor 1900-01-01). Caducity date of a term starting at `start`
(signature, or a confirmation under n.º 2). -/
def davExpiry (start : Date) : Date := plusYears start davTermYears

/-- History of a DAV: signature, the confirmations made (n.º 2, valid when they follow art. 3 n.º 1), and the date
the outorgante became incapable, if any. -/
structure Dav where
  signature : Date
  /-- Confirmations (date, made in the form of art. 3 n.º 1). -/
  confirmations : List (Date × Bool)
  incapacity : Option Date

/-- Source: Lei 25/2012 [corpo] art. 7 n.º 2 (vigor 1900-01-01). Start of the term current at `t`: the latest valid
confirmation made while the previous term was running and not after `t`, else the signature. -/
def currentStart (v : Dav) (t : Date) : Date :=
  v.confirmations.foldl
    (fun s c => if c.2 && decide (s ≤ c.1) && decide (c.1 < davExpiry s) && decide (c.1 ≤ t) then c.1 else s)
    v.signature

/-- Source: Lei 25/2012 [corpo] art. 7 n.º 1, 3 (vigor 1900-01-01). The DAV is effective at `t` if `t` is within the
current term, or if incapacity occurred during a term (then it stays in force). -/
def davEffective (v : Dav) (t : Date) : Bool :=
  let s := currentStart v t
  decide (v.signature ≤ t) &&
    (decide (t < davExpiry s) ||
      match v.incapacity with
      | some i => decide (i ≤ t) && decide (currentStart v i ≤ i) && decide (i < davExpiry (currentStart v i))
      | none => false)

/-- Source: Lei 25/2012 [corpo] art. 7 n.º 4 (vigor 1900-01-01). Latest day for RENTEV's written notice of the
caducity date (to the outorgante and the procurador, if any): 60 days before the end of the term. -/
def rentevNoticeDeadline (start : Date) : Date := minusDays (davExpiry start) 60

/-- Source: Lei 25/2012 [corpo] art. 7 n.º 4 (vigor 1900-01-01). RENTEV complied if both required persons were
informed in writing on or before the deadline. -/
def rentevNoticeOk (start : Date) (noticeOutorgante : Date) (hasProcurador : Bool) (noticeProcurador : Option Date) :
    Bool :=
  decide (noticeOutorgante ≤ rentevNoticeDeadline start) &&
    (!hasProcurador || match noticeProcurador with
      | some d => decide (d ≤ rentevNoticeDeadline start)
      | none => false)

/-- A DAV signed on 2020-03-01, never confirmed, with no incapacity, lapses on 2025-03-01. -/
example : davEffective ⟨⟨2020, 3, 1⟩, [], none⟩ ⟨2025, 2, 28⟩ = true ∧
    davEffective ⟨⟨2020, 3, 1⟩, [], none⟩ ⟨2025, 3, 1⟩ = false := by decide +kernel

/-- N.º 3: incapacity in the fourth year keeps the same DAV effective decades later. -/
example : davEffective ⟨⟨2020, 3, 1⟩, [], some ⟨2023, 6, 1⟩⟩ ⟨2050, 1, 1⟩ = true := by decide +kernel

/-- Incapacity after the term ran out does not revive it. -/
example : davEffective ⟨⟨2020, 3, 1⟩, [], some ⟨2026, 6, 1⟩⟩ ⟨2026, 7, 1⟩ = false := by decide +kernel

/-- N.º 2: a confirmation in 2024 carries the DAV to 2029. -/
example : davEffective ⟨⟨2020, 3, 1⟩, [(⟨2024, 5, 1⟩, true)], none⟩ ⟨2028, 1, 1⟩ = true := by decide +kernel

/-- The notice deadline for a term starting 2020-03-01 is 2024-12-31 (60 days before 2025-03-01). -/
example : rentevNoticeDeadline ⟨2020, 3, 1⟩ = ⟨2024, 12, 31⟩ := by decide +kernel

/-! ## Lei 10/2017 -/

/-- Revenue bases referred to in art. 3 (cents). -/
structure RevenueBases where
  /-- a) general State Budget revenue allocated. -/
  budget : Nat
  /-- b) security forces' road-fine revenue under DL 369/99 art. 1 n.º 1 b). -/
  roadFinesForces : Nat
  /-- c) road-fine revenue under DL 369/99 art. 1 n.º 1 c). -/
  roadFinesOther : Nat
  /-- d) forces' and services' share of the airport security fee (DL 254/2012). -/
  airportFee : Nat
  /-- e) amounts from the Fundo de Garantia Automóvel for the forces. -/
  fga : Nat
  /-- f) proceeds from the sale or other use of the buildings. -/
  propertyProceeds : Nat
  /-- g) other revenue (municipal, EU funding). -/
  other : Nat

/-- Source: Lei 10/2017 [decreto] art. 3 (vigor 1900-01-01). Revenue consigned to the law: a), e), g) whole;
20 % of b) and d); one third of c); 90 % of f). Each fraction floored to the cent. -/
def consignedRevenue (r : RevenueBases) : Nat :=
  r.budget + r.roadFinesForces * 20 / 100 + r.roadFinesOther / 3 + r.airportFee * 20 / 100 + r.fga +
    r.propertyProceeds * 90 / 100 + r.other

/-- The consigned amount never exceeds the sum of the bases. -/
theorem consigned_le_bases (r : RevenueBases) :
    consignedRevenue r ≤ r.budget + r.roadFinesForces + r.roadFinesOther + r.airportFee + r.fga +
      r.propertyProceeds + r.other := by
  unfold consignedRevenue
  have := Nat.div_le_self r.roadFinesOther 3
  omega

/-- Source: Lei 10/2017 [decreto] art. 4 n.º 3 b) (vigor 2021-01-01). The list of works and supplies to be contracted
in year `y` (with award prices) must reach the Assembleia da República by 31 January of that year. -/
def contractListDeadline (y : Nat) : Date := ⟨y, 1, 31⟩

/-- Source: Lei 10/2017 [decreto] art. 4 n.º 3 b) (vigor 2021-01-01). On time if presented by the deadline. -/
def contractListOnTime (y : Nat) (presented : Date) : Bool := decide (presented ≤ contractListDeadline y)

/-! ## Lei 73/2021 -/

/-- Source: Lei 73/2021 [corpo] art. 15 (vigor 1900-01-01). Publication date (DR 220/2021, 2021-11-12). -/
def lei73_2021_publication : Date := ⟨2021, 11, 12⟩

/-- Source: Lei 73/2021 [corpo] art. 15 (vigor 1900-01-01). Entry into force 180 days after publication. -/
def lei73_2021_entry : Date := Date.addDays lei73_2021_publication 180

example : lei73_2021_entry = ⟨2022, 5, 11⟩ := by decide +kernel

/-- A worker's situation before and after the transition. -/
structure Situation where
  seniorityDays : Nat
  remunerationIndex : Nat
  /-- Service time counted for promotion, availability and retirement. -/
  countedServiceDays : Nat

/-- Source: Lei 73/2021 [corpo] art. 11 n.º 1 (vigor 1900-01-01). A transition (CIF career to other forces/services,
or general career) is lawful only if category, seniority and index are not reduced and all service at the SEF
(`sefServiceDays`) is counted. -/
def transitionLawful (before after : Situation) (categoryNotReduced : Bool) (sefServiceDays : Nat) : Bool :=
  categoryNotReduced && decide (before.seniorityDays ≤ after.seniorityDays) &&
    decide (before.remunerationIndex ≤ after.remunerationIndex) && decide (sefServiceDays ≤ after.countedServiceDays)

/-- Source: Lei 73/2021 [corpo] art. 11 n.º 2 (vigor 1900-01-01). The functional content to weigh is that of the
last three years before the transition. -/
def functionsWindowYears : Nat := 3

/-- Source: Lei 73/2021 [corpo] art. 11 n.º 2 (vigor 1900-01-01). Start of the window of functions to be weighed for
a CIF worker transitioning on `t`. -/
def functionsWindowStart (t : Date) : Date := ⟨t.y - functionsWindowYears, t.m, t.d⟩

/-! ## Lei 8/2022 -/

/-- Source: Lei 8/2022 [decreto] art. 9 (vigor 2022-04-10). Publication date (DR 6/2022, 2022-01-10). -/
def lei8_2022_publication : Date := ⟨2022, 1, 10⟩

/-- Source: Lei 8/2022 [decreto] art. 9 (vigor 2022-04-10). Entry into force: 90 days after publication, except the
amendment to Código Civil art. 1437 (`cc1437 = true`), in force the day after publication. -/
def lei8_2022_entry (cc1437 : Bool) : Date :=
  if cc1437 then Date.addDays lei8_2022_publication 1 else Date.addDays lei8_2022_publication 90

theorem lei8_2022_entry_matches_vigor :
    lei8_2022_entry false = ⟨2022, 4, 10⟩ ∧ lei8_2022_entry true = ⟨2022, 1, 11⟩ := by decide +kernel

/-- Source: Lei 8/2022 [decreto] art. 12 (vigor 1900-01-01). Buildings already under horizontal property on entry
into force must comply with art. 3 (of the republished DL 268/94) within 90 days. -/
def art3ComplianceDeadline : Date := Date.addDays (lei8_2022_entry false) 90

/-- Source: Lei 8/2022 [decreto] art. 12 (vigor 1900-01-01). The transitional deadline applies only to buildings
already under horizontal property on entry into force; compliance is timely if made by the deadline. -/
def art3ComplianceTimely (horizontalSince complied : Date) : Bool :=
  !decide (horizontalSince ≤ lei8_2022_entry false) || decide (complied ≤ art3ComplianceDeadline)

example : art3ComplianceDeadline = ⟨2022, 7, 9⟩ := by decide +kernel

/-! ## Portaria 635/1979 (regulation of Navy divers) -/

/-- Diver classes referred to in the regulation. -/
inductive DiverClass
  | sapador        -- mergulhador-sapador
  | nadadorCombate -- mergulhador-nadador de combate
  | vigia          -- mergulhador-vigia
  | other
  deriving DecidableEq, Repr

/-- Rank group. -/
inductive Rank | praca | sargento | oficial
  deriving DecidableEq, Repr

/-- Source: Portaria 635/1979 [anexo] art. 11 (vigor 2026-05-30). 2.ª categoria: (i) praças of the divers' class, two
years after entering the permanent cadre, with the technical-diver course; or (ii) sargentos and praças two years
after qualifying in the sapador submarino specialisation course. -/
def secondCategory (rank : Rank) (diversClass : Bool) (yearsInCadre : Nat) (technicalCourse : Bool)
    (yearsSinceSapadorSubmarino : Option Nat) : Bool :=
  (rank == .praca && diversClass && decide (2 ≤ yearsInCadre) && technicalCourse) ||
    ((rank == .praca || rank == .sargento) &&
      match yearsSinceSapadorSubmarino with
      | some n => decide (2 ≤ n)
      | none => false)

/-- Training done by a diver in a period. -/
structure Training where
  /-- a) minutes at maximum practicable depth in the quarter, with all qualified apparatus. -/
  quarterMinutesMaxDepth : Nat
  allApparatus : Bool
  /-- b) longest hull dive of the month (minutes); 0 if none. -/
  monthHullDiveMinutes : Nat
  /-- b) search-and-rescue exercises in the month. -/
  monthSarExercises : Nat

/-- Source: Portaria 635/1979 [anexo] art. 16 (vigor 2026-05-30). Minimum periodic training: sapadores and
nadadores de combate 270 min per quarter at maximum practicable depth with all qualified apparatus; vigias, per
month, one hull dive of at least 90 min and one search-and-rescue exercise. -/
def trainingMinimumMet (c : DiverClass) (tr : Training) : Bool :=
  match c with
  | .sapador | .nadadorCombate => decide (270 ≤ tr.quarterMinutesMaxDepth) && tr.allApparatus
  | .vigia => decide (90 ≤ tr.monthHullDiveMinutes) && decide (1 ≤ tr.monthSarExercises)
  | .other => true

/-- A diver about to dive. -/
structure Diver where
  cls : DiverClass
  rank : Rank
  /-- 1 (highest) to 4. -/
  category : Nat
  /-- Months since last dive. -/
  monthsWithoutDiving : Nat
  /-- Shallower (<= 20 m) dives on separate days since returning. -/
  requalificationDives : Nat

/-- Source: Portaria 635/1979 [anexo] art. 17 (vigor 1985-07-25). A diver idle for more than 3 months may not go
below 20 m before 3 dives on separate days at lesser depths. -/
def returnRuleOk (d : Diver) (depthM : Nat) : Bool :=
  !(decide (3 < d.monthsWithoutDiving) && decide (20 < depthM)) || decide (3 ≤ d.requalificationDives)

/-- Source: Portaria 635/1979 [anexo] art. 18 (vigor 1900-01-01). No dive deeper than 40 m without a pressure
chamber on site. -/
def chamberRuleOk (depthM : Nat) (chamberOnSite : Bool) : Bool := !decide (40 < depthM) || chamberOnSite

/-- Who directs a dive. -/
structure Director where
  rank : Rank
  /-- Officer specialised as mergulhador-sapador, or officer coming from the divers' class. -/
  qualifiedOfficer : Bool
  /-- Sargento of the divers' class. -/
  diversClassSargento : Bool
  /-- Category (1-4) as diver, if any. -/
  category : Option Nat

/-- Source: Portaria 635/1979 [anexo] art. 27 (vigor 1985-07-25). Dives below 40 m are directed by a qualified officer;
in special cases with no such officer available, a sargento of the divers' class may. -/
def deepDirectionOk (depthM : Nat) (dir : Director) (specialCase noOfficerAvailable : Bool) : Bool :=
  !decide (40 < depthM) || (dir.rank == .oficial && dir.qualifiedOfficer) ||
    (specialCase && noOfficerAvailable && dir.rank == .sargento && dir.diversClassSargento)

/-- Source: Portaria 635/1979 [anexo] art. 30 (vigor 1900-01-01). Mergulhadores-vigias: never below 20 m; below 10 m
the dive is directed by a diver of 3.ª categoria or higher (category number <= 3). -/
def vigiaRuleOk (d : Diver) (depthM : Nat) (dir : Director) : Bool :=
  d.cls != .vigia ||
    (decide (depthM ≤ 20) &&
      (!decide (10 < depthM) || match dir.category with
        | some k => decide (1 ≤ k) && decide (k ≤ 3)
        | none => false))

/-- Source: Portaria 635/1979 [anexo] art. 31 (vigor 1900-01-01). Reserve divers (fully equipped, ready) are required
in sapador exercises, below 20 m, with autonomous apparatus where entanglement is a risk, and in sea instruction. -/
def reserveRequired (sapadorExercise : Bool) (depthM : Nat) (autonomousWithEntanglementRisk seaInstruction : Bool) :
    Bool :=
  sapadorExercise || decide (20 < depthM) || autonomousWithEntanglementRisk || seaInstruction

/-- Any dive permitted for a vigia (art. 30 n.º 1) is outside the 40 m rules of arts. 18 and 27 and the depth trigger
of art. 31 b). -/
theorem vigia_outside_deep_rules (d : Diver) (depth : Nat) (dir : Director) (h : d.cls = .vigia)
    (ok : vigiaRuleOk d depth dir = true) (chamber special none : Bool) :
    chamberRuleOk depth chamber = true ∧ deepDirectionOk depth dir special none = true ∧
      reserveRequired false depth false false = false := by
  unfold vigiaRuleOk at ok
  rw [h] at ok
  simp at ok
  have : depth ≤ 20 := ok.1
  unfold chamberRuleOk deepDirectionOk reserveRequired
  simp
  omega

/-! ## Portaria 794/2007 (access to the licenciatura in Music, ESML) -/

/-- Variants of the licenciatura. -/
inductive Variant | composicaoDirecaoFormacao | execucao | jazz
  deriving DecidableEq, Repr

/-- National exams listed in art. 2 n.º 1 a). -/
inductive Exam | filosofia | geometriaDescritiva | historiaCulturaArtes | ingles | matematica | portugues | otherExam
  deriving DecidableEq, Repr

/-- Source: Portaria 794/2007 [corpo] art. 2 n.º 1 a) (vigor 2022-06-07). Minimum exam grade: 9,5 (tenths). -/
def minExamTenths : Nat := 95

/-- Source: Portaria 794/2007 [corpo] art. 2 n.º 1 (vigor 2022-06-07). General requirement: secondary course (or
finishing it by the end of the previous school year, conditionally, c)) and approval with >= 9,5 in one of the listed
exams; for foreign secondary courses (b)) the exams may be replaced under DL 296-A/98 art. 20.º-A. -/
def generalRequirementsMet (secondary conditional foreign foreignSubstitutionOk : Bool) (exams : List (Exam × Nat)) :
    Bool :=
  (secondary || conditional || foreign) &&
    ((foreign && foreignSubstitutionOk) ||
      exams.any (fun e => e.1 != .otherExam && decide (minExamTenths ≤ e.2)))

/-- Source: Portaria 794/2007 [corpo] art. 2 n.º 2 (vigor 2022-06-07). The general-music-knowledge test is required
only in the Composição/Direção/Formação Musical and Execução variants (the specific test in all). -/
def generalMusicTestRequired (v : Variant) : Bool := v != .jazz

/-- Source: Portaria 794/2007 [corpo] art. 4 n.º 5, 6 (vigor 2022-06-07). Dispensed (if they wish) from the whole
test: completed secondary or professional Music course by the end of the school year, or attending / having attended
a higher Music course. -/
def dispensedWholeTest (secondaryMusic professionalMusic higherMusic : Bool) : Bool :=
  secondaryMusic || professionalMusic || higherMusic

/-- Source: Portaria 794/2007 [corpo] art. 4 n.º 9 (vigor 2022-06-07). Classification: simple average of the two
parts (0-20 integers), rounded to units (half up). -/
def testClassification (aural analysis : Nat) : Nat := (aural + analysis + 1) / 2

/-- Source: Portaria 794/2007 [corpo] art. 4 n.º 7, 9, 10 (vigor 2022-06-07). Approval: classification >= 8 and no
part < 5. Candidates of the "ramo de Direção Coral e Formação Musical" sit only the analysis part (`aural = none`);
their classification is read as that part. -/
def testApproved (aural : Option Nat) (analysis : Nat) : Bool :=
  match aural with
  | some a => decide (8 ≤ testClassification a analysis) && decide (5 ≤ a) && decide (5 ≤ analysis)
  | none => decide (8 ≤ analysis)

/-- Rounding half up means a 7,5 average passes: approval iff the parts add to at least 15, each at least 5. -/
theorem approved_iff (a b : Nat) : testApproved (some a) b = true ↔ 15 ≤ a + b ∧ 5 ≤ a ∧ 5 ≤ b := by
  unfold testApproved testClassification
  simp
  omega

theorem cliff_7_5 : testApproved (some 5) 10 = true ∧ testApproved (some 5) 9 = false := by decide +kernel

/-- Source: Portaria 794/2007 [corpo] art. 14 (vigor 2022-06-07). Selection: specific test >= 10; in the
Composição/Direção/Formação and Execução variants also each part of the general test >= 4 (dispensed parts are
`none` and treated as satisfied). -/
def selected (v : Variant) (specific : Nat) (aural analysis : Option Nat) : Bool :=
  decide (10 ≤ specific) &&
    (v == .jazz ||
      ((match aural with | some a => decide (4 ≤ a) | none => true) &&
        (match analysis with | some b => decide (4 ≤ b) | none => true)))

/-- Finding (depends on the reading): parts 4 and 16 satisfy art. 14 n.º 1 (with specific 10) but
fail art. 4 n.º 10. If art. 14 is the special rule for the selection, it prevails and there is no
conflict. -/
theorem selection_vs_approval_conflict :
    selected .execucao 10 (some 4) (some 16) = true ∧ testApproved (some 4) 16 = false := by decide +kernel

/-- If arts. 4 and 14 apply together, the part floor of art. 14 n.º 1 b) never binds: approval under
art. 4 already gives each part >= 5. -/
theorem art14_part_floor_dead (v : Variant) (s a b : Nat) (h : testApproved (some a) b = true) (hs : 10 ≤ s) :
    selected v s (some a) (some b) = true := by
  rw [approved_iff] at h
  unfold selected
  cases v <;> simp <;> omega

/-! ## Portaria 202/2011 (fees for collaboration in enforcement proceedings) -/

/-- Source: Portaria 202/2011 [corpo] art. 3 n.º 1 (vigor 2013-09-01). Fee for identifying the executado and his
assets (all searches together): half a UC (cents, floored). -/
def identificationFee (uc : Nat) : Nat := uc / 2

/-- Source: Portaria 202/2011 [corpo] art. 3 n.º 2 (vigor 2013-09-01). The fee is paid before the requerimento
executivo is filed. -/
def identificationFeePaidInTime (paid filed : Date) : Bool := decide (paid ≤ filed)

/-- Source: Portaria 202/2011 [corpo] art. 5 n.º 1 (vigor 2013-09-01). Bank fee: 1/5 UC when balances are seized;
1/10 UC when there is no account or balance, or the balances are unblocked after blocking. -/
def bankSeizureFee (uc : Nat) (balancesSeized : Bool) : Nat := if balancesSeized then uc / 5 else uc / 10

/-- Source: Portaria 202/2011 [corpo] art. 5 n.º 2 (vigor 2013-09-01). The exequente pays once one of the triggering
events has occurred (communication of no account/balance, unblocking, or seizure). -/
def bankFeeDue (noAccountCommunicated unblocked seized : Bool) : Bool := noAccountCommunicated || unblocked || seized

/-- With a UC that is a multiple of 10 cents, the seizure fee is exactly twice the other. -/
theorem seizure_fee_double (k : Nat) : bankSeizureFee (10 * k) true = 2 * bankSeizureFee (10 * k) false := by
  unfold bankSeizureFee
  simp
  omega

/-- Source: Portaria 202/2011 [corpo] art. 7 n.º 2 (vigor 2013-09-01). Shares of art. 3 collections: 25 % database
managers, 50 % IGFEJ, 25 % Câmara dos Solicitadores (d) revoked). -/
def art7Shares : Rate × Rate × Rate := (25000, 50000, 25000)

/-- Source: Portaria 202/2011 [corpo] art. 8 n.º 2 (vigor 2013-09-01). Shares of art. 5 seizure collections: 25 %
banks, 50 % IGFEJ, 25 % Câmara dos Solicitadores (d) revoked). -/
def art8Shares : Rate × Rate × Rate := (25000, 50000, 25000)

theorem shares_exhaust_art7_8 :
    art7Shares.1 + art7Shares.2.1 + art7Shares.2.2 = 100000 ∧
      art8Shares.1 + art8Shares.2.1 + art8Shares.2.2 = 100000 := by decide +kernel

/-- Source: Portaria 202/2011 [corpo] art. 7 n.º 3 (vigor 2013-09-01). Payment to one database manager:
`(VC x 25 %) x CD/TC` (floored; nothing if TC = 0). -/
def databasePayment (vc cd tc : Nat) : Nat := if tc = 0 then 0 else vc * 25 * cd / (100 * tc)

/-- Source: Portaria 202/2011 [corpo] art. 8 n.º 3 (vigor 2013-09-01). Payment to one bank: `(VC x 25 %) x PF/TP`
(floored; nothing if TP = 0). -/
def seizureBankPayment (vc pf tp : Nat) : Nat := if tp = 0 then 0 else vc * 25 * pf / (100 * tp)

/-- No single entity is paid more than the 25 % pool, however its share of consultations is reported. -/
theorem databasePayment_le_pool (vc cd tc : Nat) (h : cd ≤ tc) : databasePayment vc cd tc ≤ vc * 25 / 100 := by
  unfold databasePayment
  split
  · exact Nat.zero_le _
  · rename_i htc
    rw [Nat.mul_comm 100 tc, ← Nat.div_div_eq_div_mul]
    apply Nat.div_le_div_right
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm tc]
    exact Nat.mul_le_mul_left _ h

/-- Source: Portaria 202/2011 [corpo] art. 7 n.º 1 (vigor 2013-09-01). Payment day (same for art. 8 n.º 1): last
business day of the third month of quarter `q` (1-4) of year `y`, given a business-day calendar. -/
def paymentDay (isBusinessDay : Date → Bool) (y q : Nat) : Option Date :=
  ((List.range (Date.daysInMonth y (3 * q))).reverse.map (fun i => (⟨y, 3 * q, i + 1⟩ : Date))).find? isBusinessDay

/-- Source: Portaria 202/2011 [corpo] art. 8 n.º 1 (vigor 2013-09-01). Seizure collections are paid on the same day. -/
def seizurePaymentDay (isBusinessDay : Date → Bool) (y q : Nat) : Option Date := paymentDay isBusinessDay y q

example : paymentDay (fun t => decide (t.weekday < 5)) 2025 2 = some ⟨2025, 6, 30⟩ := by decide +kernel

end Law.Acts.Varios.P1908
