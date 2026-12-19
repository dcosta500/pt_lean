import Law.Common

/-!
# Decreto-Lei n.º 270/2009 (teaching career; access to professor titular), batch 003

## Formalized
* ctx `decreto`: arts. 7 (transitional provisions), 8 (final provisions).
* ctx `anexo` (regime of the prova pública and of the concurso de acesso a professor titular): arts. 3, 4, 9, 10, 14,
  18, 19, 20, 21, 22, 23, 26, 28, 29, 30.

## Modelling choices and readings
* Performance mentions: only the mentions named in this batch are distinguished (`Bom`, `Muito bom`, `Excelente`);
  every lower mention is collapsed into `belowBom`. The old "Satisfaz" mention of Decreto Regulamentar 11/98
  (decreto art. 7 n.º 6 a)) is a `Bool` input. Requirements of other acts (ECD art. 37, ECD art. 38 n.º 2, the
  posts of ECD art. 35 n.º 4 a)-d), DL 200/2007 art. 22 n.º 1, the limit of ECD art. 69 n.º 2) are `Bool`/`Nat`
  inputs; their content is not stated here.
* Deadlines in "dias úteis" are checked on the number of working days elapsed (an input): the statute's working-day
  calendar is not modelled. Deadlines in months/years are checked on whole months elapsed.
* Decreto art. 7 n.º 2: "um dos quais nos quatro anos escolares anteriores" is read as: at least one of the counted
  years of service lies in the four school years before the first prova (`Bool` input).
* Decreto art. 7 n.º 6/7: years are calendar years. N.º 7 a) "até ao final do ano civil de 2012" covers every year
  ≤ 2012; b) 2013 and 2014; c) every year ≥ 2015. "há pelo menos seis anos" is ≥ 6 whole years.
* Decreto art. 7 n.º 8 vs anexo art. 18 a): the transitional rule fixes 17 years for 2009-2010 and 16 for 2010-2011;
  art. 18 a) of the anexo says 16. The transitional rule is read as prevailing for 2009-2010 (lex specialis); for
  2010-2011 it repeats 16 (`requiredService_ge_art18`, `requiredService_2009_stricter`). Note, not a finding.
* Anexo art. 9 n.º 2: classification is in whole valores (14..20); with whole numbers the three bands partition
  14..20 without gap or overlap (`grade_partition`). If decimal classifications were allowed, 16 < x < 17 and
  18 < x < 19 would fall in no band; the text does not say whether decimals are used, so this is a note.
* Anexo art. 21: CF = (3PP + 2GA + 3EP + 2AD)/10 is kept exact as `10·CF` (inputs in hundredths of a valor);
  "inferior a 14 valores" is strict. Inputs ≤ 20 valores give CF ≤ 20 (`cf_bounded`). A candidate approved in the
  prova (PP ≥ 14) can still fail the concurso through the other factors (`approved_prova_can_fail_concurso`).
* Anexo art. 26: "número suficiente" (n.º 1) is an input; n.º 4 needs zero titulares. Zero titulares is also an
  insufficient number, so when no titular exists both destacamento (n.º 1) and comissão de serviço (n.º 4) are
  available (`no_titulares_both_regimes`). Duration: one school year, renewable once (at most 2 years).
* Anexo art. 30 n.º 5/6: provision by conversion is read as requiring ≥ 95 points (the threshold named in n.º 6);
  comissão de serviço requires 75 ≤ points < 95 and at most 15 nominees (`commission_band`).
* Anexo art. 14 n.º 2: "um ano a contar da data da publicação" is read as: valid up to the same day/month of the next
  year (29 February is not special-cased).

## Findings
None.

## Notes
* Decreto art. 8 n.º 1 (quadros of the Azores/Madeira at entry into force: exempt from the prova) overlaps with
  art. 7 n.º 3 (which extends the n.º 2 exception to them, under conditions): n.º 8 n.º 1 is wider for those in the
  quadros. Harmless overlap.
* Anexo art. 10 n.º 4 is revoked in the DB text.

## Left out
Decreto art. 7 n.º 1 (zone boards kept until extinguished: no decidable condition), art. 8 n.º 2 (training
programme); anexo art. 3 n.º 2-4, art. 9 n.º 3-5 and 8, art. 10 n.º 3, art. 14 n.º 1, 3, art. 19 n.º 1-2,
art. 20 n.º 1, 3, 5, art. 22 n.º 2-3, art. 26 n.º 3, 7, art. 28 n.º 3-4, art. 29 n.º 1-2, 5-7, art. 30 n.º 2 c)-e),
3, 4 (procedure, publicity, competence, references to DL 200/2007).
-/

namespace Law.Acts.DL_270_2009.P003

/-! ## Performance mentions -/

/-- Performance mentions named in this batch; every mention below Bom is collapsed. -/
inductive Mencao
  | belowBom | bom | muitoBom | excelente
  deriving DecidableEq, Repr

/-- Order rank of a mention (higher is better). -/
def Mencao.rank : Mencao → Nat
  | .belowBom => 0 | .bom => 1 | .muitoBom => 2 | .excelente => 3

def Mencao.atLeast (m t : Mencao) : Bool := t.rank ≤ m.rank

/-! ## Decreto, art. 7.º — Disposições transitórias -/

/-- Source: DL 270/2009 [decreto] art. 7 n.º 2 e 3 (vigor 1900-01-01). Exception to the prova (ECD art. 22 n.º 7) in
its first year of application: at least 4 complete years of teaching service, evaluation ≥ Bom, and one of those years in
the four school years before the first prova; n.º 3 extends it to teachers in public schools of the Azores/Madeira and in
private/cooperative schools with pedagogical autonomy or parallelism who apply to contests on the mainland. -/
structure ProvaExceptionCase where
  firstYearOfProva : Bool
  completeYearsService : Nat
  evaluation : Mencao
  oneYearInLastFour : Bool
  /-- mainland teacher, or one of the n.º 3 groups applying to a mainland contest -/
  inScope : Bool

def provaExceptionN2 (c : ProvaExceptionCase) : Bool :=
  c.firstYearOfProva && c.inScope && 4 ≤ c.completeYearsService && c.evaluation.atLeast .bom && c.oneYearInLastFour

/-- Source: DL 270/2009 [decreto] art. 7 n.º 4 (vigor 1900-01-01). Independently of n.º 2: exempt from the prova if
the teacher served in public teaching and obtained, under DL 15/2007, a mention ≥ Muito bom before the first prova. -/
def provaExemptionN4 (publicTeaching : Bool) (mencaoDL15 : Mencao) (beforeFirstProva : Bool) : Bool :=
  publicTeaching && mencaoDL15.atLeast .muitoBom && beforeFirstProva

/-- Source: DL 270/2009 [decreto] art. 7 n.º 5 (vigor 1900-01-01). Exemption from the probationary period: at entry into
force, at least 5 complete years of teaching, at least 3 of them with a full timetable for a whole school year. -/
def probationExempt (completeYears fullTimetableYears : Nat) : Bool :=
  5 ≤ completeYears && 3 ≤ fullTimetableYears

/-- Source: DL 270/2009 [decreto] art. 7 n.º 6 (vigor 1900-01-01). Progression to the next escalão until the end of the
2nd evaluation cycle (2009-2011), by the calendar year in which the service-time requirement is met. Not for the
titulares of n.º 7. `none` = year outside the transitional rule. -/
structure ProgressionCase where
  yearServiceMet : Nat
  eval2007_2009 : Mencao
  lastDR11_98AtLeastSatisfaz : Bool
  interimRequestedIn2010 : Bool
  interimMencao : Mencao
  ecdArt37Met : Bool

def mayProgress (c : ProgressionCase) : Option Bool :=
  if c.yearServiceMet = 2009 then
    some (c.eval2007_2009.atLeast .bom && c.lastDR11_98AtLeastSatisfaz)
  else if c.yearServiceMet = 2010 then
    some (c.eval2007_2009.atLeast .bom && c.interimRequestedIn2010 && c.interimMencao.atLeast .bom)
  else if c.yearServiceMet = 2011 then
    some c.ecdArt37Met
  else none

/-- In 2010 a teacher who did not request the interim appraisal cannot progress, whatever the 2007-2009 mention. -/
theorem no_interim_no_progress_2010 (c : ProgressionCase) (h : c.yearServiceMet = 2010)
    (hn : c.interimRequestedIn2010 = false) : mayProgress c = some false := by
  simp [mayProgress, h, hn]

/-- Source: DL 270/2009 [decreto] art. 7 n.º 7 (vigor 1900-01-01). Professores titulares in the 3rd escalão at entry
into force: access to the 4th escalão by calendar year. -/
structure TitularCase where
  year : Nat
  yearsIn3rd : Nat
  /-- number of mentions Muito bom or Excelente obtained (n.º 7 a)) -/
  mbOrExcCount : Nat
  /-- the mentions of the three evaluation cycles (n.º 7 b)) -/
  threeCycles : List Mencao
  ecdArt37Met : Bool

def mayAccess4th (c : TitularCase) : Bool :=
  6 ≤ c.yearsIn3rd &&
  (if c.year ≤ 2012 then 2 ≤ c.mbOrExcCount
   else if c.year ≤ 2014 then
     c.threeCycles.length == 3 && c.threeCycles.any (·.atLeast .muitoBom) && c.threeCycles.all (·.atLeast .bom)
   else c.ecdArt37Met)

/-- Cliff between 2012 and 2013: a titular with two Muito bom mentions but a mention below Bom in one of the three
cycles may access in 2012 and not in 2013. -/
theorem titular_cliff_2012_2013 :
    let c : TitularCase := ⟨2012, 6, 2, [.muitoBom, .muitoBom, .belowBom], false⟩
    mayAccess4th c = true ∧ mayAccess4th { c with year := 2013 } = false := by decide

/-- Source: DL 270/2009 [decreto] art. 7 n.º 8 (vigor 1900-01-01). Effective teaching service required to apply to the
access contest to professor titular: 17 years in 2009-2010, 16 in 2010-2011; otherwise anexo art. 18 a) (16).
`schoolYearStart` is the first calendar year of the school year. -/
def requiredService (schoolYearStart : Nat) : Nat :=
  if schoolYearStart = 2009 then 17 else 16

/-- Source: DL 270/2009 [decreto] art. 7 n.º 9 (vigor 1900-01-01). For teachers in the European schools at entry into
force, service already rendered there counts towards the limit of ECD art. 69 n.º 2. -/
def europeanSchoolTimeCounted (inFunctionAtEntry : Bool) (priorYears newYears : Nat) : Nat :=
  if inFunctionAtEntry then priorYears + newYears else newYears

/-! ## Decreto, art. 8.º — Disposições finais -/

/-- Source: DL 270/2009 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Teachers of the quadros of public schools of the
Azores/Madeira, belonging to them at entry into force, are exempt from the prova for mainland contests. -/
def regionalQuadroExempt (inRegionalQuadroAtEntry appliesToMainlandContest : Bool) : Bool :=
  inRegionalQuadroAtEntry && appliesToMainlandContest

/-- Source: DL 270/2009 [decreto] art. 8 n.º 3 (vigor 1900-01-01). An evaluation attributed up to the end of 2009
counts as the 2007-2009 cycle (for ECD art. 37 n.º 2 and DL 15/2007 art. 16 n.º 1). -/
def countsAsCycle2007_2009 (yearAttributed : Nat) : Bool := yearAttributed ≤ 2009

/-! ## Anexo, art. 3.º, 4.º — Prova pública -/

/-- Source: DL 270/2009 [anexo] art. 3 n.º 1 (vigor 1900-01-01). May request the prova pública: quadro teachers of the
Ministry network with 14 years of teaching service evaluated ≥ Bom. -/
def mayRequestProva (inMinistryQuadro : Bool) (yearsService : Nat) (evaluation : Mencao) : Bool :=
  inMinistryQuadro && 14 ≤ yearsService && evaluation.atLeast .bom

/-- Source: DL 270/2009 [anexo] art. 4 n.º 1 (vigor 1900-01-01). The prova is scheduled at most 3 months after the
minimum of 5 teachers of the same departmental area (area of the training centre) is reached. Returns `true` when no
obligation has arisen yet. -/
def schedulingOnTime (teachersInArea monthsSinceMinimumReached : Nat) : Bool :=
  if 5 ≤ teachersInArea then monthsSinceMinimumReached ≤ 3 else true

/-- Source: DL 270/2009 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Regardless of the number of teachers, the prova takes
place at most 6 months after the request. -/
def realisationOnTime (monthsSinceRequest : Nat) : Bool := monthsSinceRequest ≤ 6

/-! ## Anexo, art. 9.º, 10.º — Classificação e garantias -/

inductive ProvaResult
  | aprovado (grau : Mencao)
  | naoAprovado
  deriving DecidableEq, Repr

/-- Source: DL 270/2009 [anexo] art. 9 n.º 1 e 2 (vigor 1900-01-01). Aprovado comes with 14..20 valores: Bom 14-16,
Muito bom 17-18, Excelente 19-20. Returns the grade for a classification, `none` outside 14..20. -/
def gradeOf (valores : Nat) : Option Mencao :=
  if 14 ≤ valores ∧ valores ≤ 16 then some .bom
  else if 17 ≤ valores ∧ valores ≤ 18 then some .muitoBom
  else if 19 ≤ valores ∧ valores ≤ 20 then some .excelente
  else none

/-- With whole valores the bands cover 14..20 exactly, and the grade is monotone in the classification. -/
theorem grade_partition :
    (∀ v : Fin 21, (gradeOf v.val).isSome ↔ 14 ≤ v.val) ∧
    (∀ v w : Fin 21, 14 ≤ v.val → v.val ≤ w.val →
      ((gradeOf v.val).map Mencao.rank).getD 0 ≤ ((gradeOf w.val).map Mencao.rank).getD 0) := by
  decide

/-- Source: DL 270/2009 [anexo] art. 9 n.º 7 (vigor 1900-01-01). After Não aprovado the prova may be repeated twice
more: at most 3 attempts in total. -/
def mayAttempt (previousFailures : Nat) : Bool := previousFailures ≤ 2

/-- Source: DL 270/2009 [anexo] art. 10 n.º 1 e 2 (vigor 1900-01-01). Complaint to the jury president within 8 working
days of the publication on the DRE website; the jury decides within 8 working days. -/
def complaintOnTime (workingDaysSincePublication : Nat) : Bool := workingDaysSincePublication ≤ 8
def complaintDecisionOnTime (workingDaysSinceComplaint : Nat) : Bool := workingDaysSinceComplaint ≤ 8

/-! ## Anexo, arts. 14.º, 18.º–23.º — Concurso de acesso -/

/-- Source: DL 270/2009 [anexo] art. 14 n.º 2 e 4 (vigor 1900-01-01). The contest is valid for one year from the
publication of the final classification list; during validity the posts stay reserved until filled. -/
def contestValid (published today : Law.Date) : Bool :=
  decide (published ≤ today) && decide (today ≤ ⟨published.y + 1, published.m, published.d⟩)

/-- Source: DL 270/2009 [anexo] art. 18 (vigor 1900-01-01). Admission: at least 16 years of effective teaching service,
evaluated ≥ Bom throughout (subject to ECD arts. 48 and 54, an input), and approval in the prova pública. -/
def admissible (yearsService : Nat) (evaluatedBomThroughout ecd48_54Saving : Bool) (prova : ProvaResult) : Bool :=
  16 ≤ yearsService && (evaluatedBomThroughout || ecd48_54Saving) &&
  (match prova with | .aprovado _ => true | .naoAprovado => false)

/-- The prova (art. 3: 14 years) can be requested two years before the service needed for the contest (art. 18: 16),
and in 2009-2010 (decreto art. 7 n.º 8: 17) three years before. -/
theorem requiredService_ge_art18 (y : Nat) : 16 ≤ requiredService y ∧ 14 < requiredService y := by
  unfold requiredService; split <;> omega

theorem requiredService_2009_stricter :
    requiredService 2009 = 17 ∧ ∀ y, y ≠ 2009 → requiredService y = 16 := by
  refine ⟨rfl, fun y h => ?_⟩; simp [requiredService, h]

/-- Source: DL 270/2009 [anexo] art. 19 n.º 3 (vigor 1900-01-01). Another school asked to certify a candidate's data
must answer within 5 working days. -/
def certificationOnTime (workingDays : Nat) : Bool := workingDays ≤ 5

/-- Source: DL 270/2009 [anexo] art. 20 n.º 2 e 4 (vigor 1900-01-01). Candidates to be excluded have 10 working days to
reply in writing; the jury then decides within 8 working days. -/
def hearingReplyOnTime (workingDays : Nat) : Bool := workingDays ≤ 10
def exclusionDecisionOnTime (workingDays : Nat) : Bool := workingDays ≤ 8

/-- Source: DL 270/2009 [anexo] art. 21 n.º 1 (vigor 1900-01-01). Final classification, as `10·CF`:
CF = (3PP + 2GA + 3EP + 2AD)/10, inputs in hundredths of a valor. -/
def cfTimes10 (pp ga ep ad : Nat) : Nat := 3 * pp + 2 * ga + 3 * ep + 2 * ad

/-- Source: DL 270/2009 [anexo] art. 21 n.º 2 (vigor 1900-01-01). Not approved when CF < 14 valores. -/
def concursoApproved (pp ga ep ad : Nat) : Bool := 14 * 100 * 10 ≤ cfTimes10 pp ga ep ad

/-- Inputs within 0..20 valores give a CF within 0..20 valores. -/
theorem cf_bounded (pp ga ep ad : Nat) (h1 : pp ≤ 2000) (h2 : ga ≤ 2000) (h3 : ep ≤ 2000) (h4 : ad ≤ 2000) :
    cfTimes10 pp ga ep ad ≤ 20 * 100 * 10 := by
  unfold cfTimes10; omega

/-- Equal factors give CF equal to that factor (weights sum to 10). -/
theorem cf_weights_sum (x : Nat) : cfTimes10 x x x x = 10 * x := by unfold cfTimes10; omega

/-- A candidate with an Excelente prova (20) is not approved in the contest if the other factors are low. -/
theorem approved_prova_can_fail_concurso : concursoApproved 2000 1000 1000 1000 = false := by decide

/-- Source: DL 270/2009 [anexo] art. 21 n.º 3 (vigor 1900-01-01). Ordering: higher CF first; ties broken by a) the
higher academic degree in a recognised specialty, then b) holding specialised training in the listed areas. -/
structure Candidate where
  cf10 : Nat
  degreeRank : Nat
  specialisedTraining : Bool

def ranksBefore (a b : Candidate) : Bool :=
  if a.cf10 ≠ b.cf10 then b.cf10 < a.cf10
  else if a.degreeRank ≠ b.degreeRank then b.degreeRank < a.degreeRank
  else a.specialisedTraining && !b.specialisedTraining

theorem ranksBefore_asymm (a b : Candidate) : ranksBefore a b = true → ranksBefore b a = false := by
  unfold ranksBefore
  cases a; cases b
  simp only
  split <;> split <;> (try split) <;> (try split) <;> simp_all <;> omega

/-- Source: DL 270/2009 [anexo] art. 22 n.º 1 (vigor 1900-01-01). The selection method is concluded within 6 months of
the end of applications; the jury then decides within 5 working days. -/
def selectionOnTime (monthsSinceApplicationsClosed : Nat) : Bool := monthsSinceApplicationsClosed ≤ 6
def finalDecisionOnTime (workingDays : Nat) : Bool := workingDays ≤ 5

/-- Source: DL 270/2009 [anexo] art. 23 (vigor 1900-01-01). No reclamação in the contest; appeal (no suspensive effect)
to the regional director within 15 working days of notification of the posting of the final list. -/
inductive Remedy | reclamacao | recurso deriving DecidableEq

def remedyAdmissible : Remedy → (workingDaysSinceNotification : Nat) → Bool
  | .reclamacao, _ => false
  | .recurso, n => n ≤ 15

/-! ## Anexo, art. 26.º — Provimento transitório -/

/-- Source: DL 270/2009 [anexo] art. 26 n.º 1 (vigor 1900-01-01). Destacamento of a titular: contest deserted, not
enough titulares in the department, and the titular does not hold a post of ECD art. 35 n.º 4 a)-d). -/
def destacamentoAllowed (deserted enoughTitulares holdsExcludedPost : Bool) : Bool :=
  deserted && !enoughTitulares && !holdsExcludedPost

/-- Source: DL 270/2009 [anexo] art. 26 n.º 4 (vigor 1900-01-01). Comissão de serviço: contest deserted and no titulares
in the department. -/
def comissaoAllowed (deserted : Bool) (titularesInDept : Nat) : Bool := deserted && titularesInDept == 0

/-- Source: DL 270/2009 [anexo] art. 26 n.º 2 e 4 (vigor 1900-01-01). Destacamento and comissão: one school year,
renewable once for the same period, so at most 2 school years. -/
def transitionalYearsAllowed (schoolYears : Nat) : Bool := 1 ≤ schoolYears && schoolYears ≤ 2

theorem no_titulares_both_regimes (holdsExcludedPost : Bool) (h : holdsExcludedPost = false) :
    destacamentoAllowed true false holdsExcludedPost = true ∧ comissaoAllowed true 0 = true := by
  subst h; decide

/-- Source: DL 270/2009 [anexo] art. 26 n.º 6 (vigor 1900-01-01). Pay in comissão de serviço: the index of the 1st
escalão of professor titular, unless the teacher already has an equal or higher index, which is kept. -/
def comissaoIndex (firstEscalaoTitularIndex currentIndex : Nat) : Nat :=
  if currentIndex ≥ firstEscalaoTitularIndex then currentIndex else firstEscalaoTitularIndex

theorem comissaoIndex_no_loss (f c : Nat) : c ≤ comissaoIndex f c ∧ f ≤ comissaoIndex f c := by
  unfold comissaoIndex; split <;> omega

/-- Source: DL 270/2009 [anexo] art. 26 n.º 8 (vigor 1900-01-01). A deserted contest obliges a new contest in the next
school year. -/
def newContestCompliant (deserted openedNextYear : Bool) : Bool := !deserted || openedNextYear

/-! ## Anexo, art. 28.º — Direito de acesso na carreira -/

/-- Source: DL 270/2009 [anexo] art. 28 n.º 1 e 2 (vigor 1900-01-01). Right to be appointed professor titular after
protected posts: held for at least 4 consecutive years, and ECD art. 38 n.º 2 met within one year (months ≤ 12) after
leaving the post. -/
def accessRight (protectedPost : Bool) (consecutiveYears : Nat) (ecd38n2Met : Bool) (monthsAfterCessation : Nat) :
    Bool :=
  protectedPost && 4 ≤ consecutiveYears && ecd38n2Met && monthsAfterCessation ≤ 12

/-! ## Anexo, arts. 29.º, 30.º — Concursos especial e extraordinário -/

/-- Source: DL 270/2009 [anexo] art. 29 n.º 3 (vigor 1900-01-01). Teachers (definitive appointment, category professor)
at indices 245 or 299 whose result would have earned a post are appointed to a post added to the quadro. -/
def specialAddedPost (definitive : Bool) (index : Nat) (wouldHaveWonPost : Bool) : Bool :=
  definitive && (index == 245 || index == 299) && wouldHaveWonPost

/-- Source: DL 270/2009 [anexo] art. 29 n.º 4 (vigor 1900-01-01). At index 340 with at least 95 points, DL 200/2007
art. 22 n.º 1 applies. -/
def specialArt22Applies (definitive : Bool) (index points : Nat) : Bool :=
  definitive && index == 340 && 95 ≤ points

/-- Source: DL 270/2009 [anexo] art. 30 n.º 1 (vigor 1900-01-01). Eligible for the extraordinary contest: definitive
appointment, category professor, index 340. -/
def extraordinaryEligible (definitive : Bool) (index : Nat) : Bool := definitive && index == 340

/-- Source: DL 270/2009 [anexo] art. 30 n.º 2 a) e b) (vigor 1900-01-01). Experience is weighted over school years
1999-2000 to 2006-2007 inclusive (by start year); assiduity counts the 6 years with fewest absences of that period. -/
def inExperiencePeriod (schoolYearStart : Nat) : Bool := 1999 ≤ schoolYearStart && schoolYearStart ≤ 2006

def assiduityYearsCounted : Nat := 6

theorem assiduity_years_fit :
    ((List.range' 1990 30).filter inExperiencePeriod).length = 8 ∧ assiduityYearsCounted ≤ 8 := by decide

/-- Source: DL 270/2009 [anexo] art. 30 n.º 2 d) (vigor 1900-01-01). Exercising titular functions in comissão de serviço
(DL 200/2007 art. 24) adds 5 points, without requiring it in the 1999-2007 period. -/
def comissaoBonus (exercisedInComissao : Bool) : Nat := if exercisedInComissao then 5 else 0

/-- Source: DL 270/2009 [anexo] art. 30 n.º 5 e 6 (vigor 1900-01-01). Outcome of the extraordinary contest: appointment
by conversion with ≥ 95 points; otherwise, with ≥ 75 points, possible comissão de serviço (no post, no renewal limit),
at most 15 nominees in total. -/
inductive ExtraOutcome | converted | comissaoPossible | none deriving DecidableEq, Repr

def extraOutcome (points : Nat) : ExtraOutcome :=
  if 95 ≤ points then .converted else if 75 ≤ points then .comissaoPossible else .none

def nomineesWithinCap (nominees : Nat) : Bool := nominees ≤ 15

theorem commission_band (p : Nat) : extraOutcome p = .comissaoPossible ↔ 75 ≤ p ∧ p < 95 := by
  unfold extraOutcome; split <;> (try split) <;> simp_all <;> omega

end Law.Acts.DL_270_2009.P003
