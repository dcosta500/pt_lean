import Law.Common

/-!
# Decreto-Lei n.º 166/2019 (qualificação e certificação dos marítimos) — batch 014

## Articles formalized
Context `decreto`: 84 (classification of contraordenações and joint liability), 85 (coima
frames, negligence, attempt), 87 (allocation of the proceeds of coimas), 89 n.º 2 to 6 (certificate register and
format), 94 n.º 4 and 5 (five-yearly independent evaluation and report), 96 (yearly information to the Commission),
99 (transition of extinct categories).
Triaged: art. 86 (organisational). See `results/triage/DL_166_2019_014.jsonl`.

## Modelling choices and readings
* Art. 84: each listed conduct is a constructor of `Offence`; the cross-referenced duties (arts. 22, 23, 68 to 71, 75,
  76, 81) are not read here, only named. N.º 4: the material author is always punished; the owner, the company, the
  armador and the master are punished too unless the conduct was "contra instruções expressas destes" (Bool per
  person).
* Art. 85: money in cents. N.º 4 halves both limits (all limits are even, so exact). N.º 5 "especialmente atenuada"
  is not computed (the attenuation rule is outside this act); `attemptFrame` returns the consummated frame and a flag.
* Art. 87: shares in milli-percent (`Law.Rate`). N.º 2: the region gets 50 %, the other 50 % is split by the n.º 1
  key, so each n.º 1 share is halved.
* Art. 89 n.º 2: "pelo prazo de 10 anos" does not say from when it counts (issue? lapse?); the start date is an input.
  Years are added with `addYears` (same day and month; last day of the month if it does not exist).
* Art. 94 n.º 5: "no prazo de seis meses após a referida avaliação" is `addMonths eval 6` (same clamping).
* Art. 99 n.º 2 counts 10 years "a partir daquela data" (entry into force). The DB gives only art. 101 (effects on
  2020-01-01); the entry-into-force date is an input (`entry`). `effectsDate` records art. 101.
* Art. 99 n.º 4 c) (mestre do tráfego local) requires 12 months of embarkation with no five-year window, unlike
  4 a) and b); encoded as written (`monthsTotal`).
* Art. 99 n.º 3 b) (mestre do largo pescador) "12 meses no exercício daquelas funções nos últimos cinco anos" uses
  the same `monthsLast5y` field.
* Art. 99 n.º 4 f) also lists categories that n.º 3 g) already makes automatic; redundant, harmless (note).

## Findings
* Art. 99 n.º 3 h) / n.º 4 f): depends on the reading. N.º 3 h) puts the «marinheiro do tráfego
  local» among the categories that transit to marinheiro «desde que cumpram os requisitos de acesso
  estabelecidos no número seguinte», but n.º 4 sets no requirement for it: 4 f) lists it with the
  automatic categories, and 4 g) (12 months + exam) names only the «marinheiro de 2.ª classe do
  tráfego local». So it transits with no embarkation and no exam
  (`marinheiroTrafegoLocal_unconditional`), and it is the only one of the n.º 3 h) group that does
  (`trafegoLocal_split`).
  - n.º 3 h) makes the transition of every category that it lists conditional: n.º 4 f) contradicts
    it, or n.º 4 lacks the requirement;
  - n.º 3 h) only refers to the requirements that n.º 4 sets, and n.º 4 f) sets none for this
    category: the transition is unconditional. No defect.

## Left out
Art. 89 n.º 1 (duty to keep a register), art. 94 n.º 1 to 3 and 6 (quality system, portaria), art. 96 n.º 3
(anonymization duty) — duties with no decidable condition.
-/

namespace Law.Acts.DL_166_2019.P014

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- Same day `n` months later (day clamped to the end of the month). Assumes `1 ≤ t.m ≤ 12`. -/
def addMonths (t : Date) (n : Nat) : Date :=
  let k := (t.m - 1) + n
  let y := t.y + k / 12
  let m := k % 12 + 1
  ⟨y, m, min t.d (Date.daysInMonth y m)⟩

/-! ## Art. 84 — contraordenações -/

inductive Severity | leve | grave | muitoGrave
  deriving DecidableEq, Repr

inductive Offence
  /-- n.º 1 a) -/ | minorUnder16
  /-- n.º 1 b) -/ | nonSeafarerActivity
  /-- n.º 1 c) -/ | breachArt75n1BySeafarer
  /-- n.º 1 d) -/ | breachArt75n5ByCompany
  /-- n.º 1 e) -/ | unapprovedCourses
  /-- n.º 1 f) -/ | uncertifiedTrainer
  /-- n.º 1 g) -/ | breachArt71n5ByMaster
  /-- n.º 2 a) -/ | fraudulentContract
  /-- n.º 2 b) -/ | unauthorisedCategory
  /-- n.º 2 c) -/ | breachArts68_69n2ByCompany
  /-- n.º 2 d) -/ | breachArts69_70_71_76ByMaster
  /-- n.º 2 e) -/ | breachArt81
  /-- n.º 3 a) -/ | noValidDMarOrCertificates
  /-- n.º 3 b) -/ | damagedDMar
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 84 n.º 1 (vigor 1900-01-01). Classification of each listed conduct. -/
def Offence.severity : Offence → Severity
  | .minorUnder16 | .nonSeafarerActivity | .breachArt75n1BySeafarer | .breachArt75n5ByCompany
  | .unapprovedCourses | .uncertifiedTrainer | .breachArt71n5ByMaster => .muitoGrave
  | .fraudulentContract | .unauthorisedCategory | .breachArts68_69n2ByCompany
  | .breachArts69_70_71_76ByMaster | .breachArt81 => .grave
  | .noValidDMarOrCertificates | .damagedDMar => .leve

/-- n.º 1 a): "menores com idade inferior a 16 anos". -/
def minorAgeLimit : Nat := 16

/-- Source: DL 166/2019 [decreto] art. 84 n.º 1 a) (vigor 1900-01-01). Work by a person under 16 is very serious. -/
def underageOffence (age : Nat) (seafarerFunctions : Bool) : Option Offence :=
  if seafarerFunctions && age < minorAgeLimit then some .minorUnder16 else none

inductive Party | materialAuthor | owner | company | armador | master
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 84 n.º 4 (vigor 1900-01-01). Who is punished: the author always; owner,
company, armador and master unless the conduct was against their express instructions. -/
def punished (p : Party) (againstExpressInstructionsOf : Party → Bool) : Bool :=
  match p with
  | .materialAuthor => true
  | q => !againstExpressInstructionsOf q

theorem author_always_punished (f : Party → Bool) : punished .materialAuthor f = true := rfl

/-! ## Art. 85 — coimas -/

inductive Person | singular | coletiva
  deriving DecidableEq, Repr

inductive Culpability | dolo | negligencia
  deriving DecidableEq, Repr

structure Frame where
  min : Cents
  max : Cents
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 85 n.º 1 a) b), n.º 2 a) b), n.º 3 a) b) (vigor 1900-01-01). Frames for
intentional offences, in cents. -/
def doloFrame : Severity → Person → Frame
  | .leve,       .singular => ⟨20000, 150000⟩
  | .leve,       .coletiva => ⟨40000, 1500000⟩
  | .grave,      .singular => ⟨40000, 250000⟩
  | .grave,      .coletiva => ⟨80000, 3000000⟩
  | .muitoGrave, .singular => ⟨220000, 370000⟩
  | .muitoGrave, .coletiva => ⟨440000, 4400000⟩

/-- Source: DL 166/2019 [decreto] art. 85 n.º 4 (vigor 1900-01-01). Negligence: both limits halved. -/
def frame (s : Severity) (p : Person) : Culpability → Frame
  | .dolo => doloFrame s p
  | .negligencia => ⟨(doloFrame s p).min / 2, (doloFrame s p).max / 2⟩

/-- Source: DL 166/2019 [decreto] art. 85 n.º 5 (vigor 1900-01-01). Attempt: the consummated frame, specially
attenuated (flag `true`; the attenuation itself is outside this act). -/
def attemptFrame (s : Severity) (p : Person) (c : Culpability) : Frame × Bool := (frame s p c, true)

def Severity.rank : Severity → Nat | .leve => 0 | .grave => 1 | .muitoGrave => 2

/-- Every frame is non-empty, and halving is exact (all limits even). -/
theorem frames_wellFormed : ∀ s p c, (frame s p c).min ≤ (frame s p c).max ∧
    (doloFrame s p).min % 2 = 0 ∧ (doloFrame s p).max % 2 = 0 := by
  intro s p c; cases s <;> cases p <;> cases c <;> decide

/-- Both limits strictly increase with severity, for both kinds of person and both culpabilities. -/
theorem frames_monotone : ∀ s t p c, s.rank < t.rank →
    (frame s p c).min < (frame t p c).min ∧ (frame s p c).max < (frame t p c).max := by
  intro s t p c h; cases s <;> cases t <;> cases p <;> cases c <;> simp_all [Severity.rank] <;> decide

/-- The collective minimum is always exactly twice the individual minimum. -/
theorem coletiva_min_double : ∀ s, (doloFrame s .coletiva).min = 2 * (doloFrame s .singular).min := by
  intro s; cases s <;> decide

/-- Overlap between severities: for an individual, the top of a negligent very serious frame (1 850 €) is below
the top of an intentional serious one (2 500 €), and the very serious frame for individuals spans only 1 500 €. -/
theorem singular_overlap :
    (frame .muitoGrave .singular .negligencia).max < (frame .grave .singular .dolo).max ∧
    (frame .muitoGrave .singular .dolo).max - (frame .muitoGrave .singular .dolo).min = 150000 := by decide

/-! ## Art. 87 — destination of the proceeds -/

inductive Beneficiary | estado | instructor | dgrm | amn | fundoAzul | gama | regiao
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 87 n.º 1 (vigor 1900-01-01). Base key, milli-percent. -/
def baseShare : Beneficiary → Rate
  | .estado => 60000 | .instructor => 17500 | .dgrm => 5000 | .amn => 5000
  | .fundoAzul => 10000 | .gama => 2500 | .regiao => 0

/-- Source: DL 166/2019 [decreto] art. 87 n.º 2 (vigor 1900-01-01). With a cooperating autonomous region: 50 % to
the region, the other 50 % by the n.º 1 key. -/
def share (regionalCooperation : Bool) (b : Beneficiary) : Rate :=
  if regionalCooperation then (if b = .regiao then 50000 else baseShare b / 2) else baseShare b

def allBeneficiaries : List Beneficiary := [.estado, .instructor, .dgrm, .amn, .fundoAzul, .gama, .regiao]

/-- Both keys distribute exactly 100 %, and the n.º 2 halving is exact. -/
theorem shares_total (r : Bool) : (allBeneficiaries.map (share r)).foldl (· + ·) 0 = 100000 := by
  cases r <;> decide

/-! ## Art. 89 — certificate register and format -/

/-- Source: DL 166/2019 [decreto] art. 89 n.º 2 and 3 (vigor 1900-01-01). A record is available to interested
parties for 10 years from `start` (start event not fixed by the text: an input); afterwards it is archived. -/
def recordAccessible (start today : Date) : Bool := decide (today < addYears start 10)

inductive Medium | electronic | physicalAuthenticated
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 89 n.º 4 and 5 (vigor 1900-01-01). Certificates are electronic; a physical
authenticated copy is issued in addition when the seafarer requests it. -/
def issuedMedia (physicalRequested : Bool) : List Medium :=
  if physicalRequested then [.electronic, .physicalAuthenticated] else [.electronic]

/-- Source: DL 166/2019 [decreto] art. 89 n.º 6 (vigor 1900-01-01). Documents issued under earlier legislation keep
their validity on their own terms. -/
def legacyDocumentValid (validOnOwnTerms : Bool) : Bool := validOnOwnTerms

/-! ## Art. 94 — independent evaluation -/

/-- Source: DL 166/2019 [decreto] art. 94 n.º 4 (vigor 1900-01-01). The next independent evaluation is due five years
after the previous one; evaluators must be qualified and not involved in the activities. -/
def nextEvaluationDue (lastEvaluation : Date) : Date := addYears lastEvaluation 5

def evaluatorEligible (qualified involved : Bool) : Bool := qualified && !involved

/-- Source: DL 166/2019 [decreto] art. 94 n.º 5 (vigor 1900-01-01). The report to the Commission and the IMO is due
within six months after the evaluation. -/
def reportDeadline (evaluation : Date) : Date := addMonths evaluation 6

def reportOnTime (evaluation sent : Date) : Bool := decide (sent ≤ reportDeadline evaluation)

example : reportDeadline ⟨2024, 8, 31⟩ = ⟨2025, 2, 28⟩ := by decide

/-! ## Art. 96 — yearly information -/

/-- Source: DL 166/2019 [decreto] art. 96 n.º 1 (vigor 1900-01-01). The yearly transmission covers information
registered up to 31 December of the previous year. -/
def reportingCutoff (transmissionYear : Nat) : Date := ⟨transmissionYear - 1, 12, 31⟩

def includedInTransmission (transmissionYear : Nat) (registered : Date) : Bool :=
  decide (registered ≤ reportingCutoff transmissionYear)

inductive CertKind | competency | recognitionEndorsement | ratingQualification | other
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 96 n.º 1 a) to c) (vigor 1900-01-01). Certificates covered (issued under
chapters II, III and VII of the STCW annex). -/
def coveredKind (k : CertKind) (stcwChapterIIorIIIorVII : Bool) : Bool :=
  stcwChapterIIorIIIorVII && k != .other

inductive Purpose | statistics | policyMaking | thirdCountryRecognitionReview
  | administrative | legal | verification
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 96 n.º 2 (vigor 1900-01-01). Permitted uses of the information. -/
def permittedUse : Purpose → Bool
  | .statistics | .policyMaking | .thirdCountryRecognitionReview => true
  | .administrative | .legal | .verification => false

/-! ## Art. 99 — transition of categories -/

/-- Source: DL 166/2019 [decreto] art. 101 (vigor 1900-01-01). The decree produces effects on 1 January 2020
(save art. 66 n.º 2). -/
def effectsDate : Date := ⟨2020, 1, 1⟩

/-- Source: DL 166/2019 [decreto] art. 99 n.º 2 (vigor 1900-01-01). Deadline for the transition of an extinct
category held at entry into force: 10 years from that date. -/
def transitionDeadline (entry : Date) : Date := addYears entry 10

/-- Source: DL 166/2019 [decreto] art. 99 n.º 1 and 2 (vigor 1900-01-01). A holder of an extinct category held at
entry into force who has not transited by the deadline is integrated in the category immediately below. -/
def automaticDowngrade (entry today : Date) (heldAtEntry transited : Bool) : Bool :=
  heldAtEntry && !transited && decide (transitionDeadline entry < today)

/-- Source: DL 166/2019 [decreto] art. 99 n.º 1 (vigor 1900-01-01). No new registrations in extinct categories. -/
def newRegistrationAllowed (categoryExtinct : Bool) : Bool := !categoryExtinct

inductive Legacy
  | radiotecnico1 | radiotecnico2 | mestreLargoPescador | mestreCosteiro | mestreCosteiroPescador
  | contramestre | contramestrePescador | mestreTrafegoLocal | arraisPesca
  | eletricista | mecanicoBordo | ajudanteMaquinista
  | marinheiro1 | marinheiroPescador | arraisPescaLocal
  | marinheiro2 | marinheiroTrafegoLocal | marinheiro2TrafegoLocal | pescador
  | ajudanteCozinheiro | empregadoCamaras
  deriving DecidableEq, Repr

inductive NewCat
  | oficialEletrotecnico | mestreAltoMar | mestreCosteiro | mestreLocal | eletrotecnico
  | maquinistaPratico3 | marinheiro | cozinheiro | tecnicoHotelaria
  deriving DecidableEq, Repr

/-- Source: DL 166/2019 [decreto] art. 99 n.º 3 a) to j) (vigor 1900-01-01). Target category of each legacy one. -/
def target : Legacy → NewCat
  | .radiotecnico1 | .radiotecnico2 => .oficialEletrotecnico
  | .mestreLargoPescador => .mestreAltoMar
  | .mestreCosteiro | .mestreCosteiroPescador => .mestreCosteiro
  | .contramestre | .contramestrePescador | .mestreTrafegoLocal | .arraisPesca => .mestreLocal
  | .eletricista => .eletrotecnico
  | .mecanicoBordo | .ajudanteMaquinista => .maquinistaPratico3
  | .marinheiro1 | .marinheiroPescador | .arraisPescaLocal
  | .marinheiro2 | .marinheiroTrafegoLocal | .marinheiro2TrafegoLocal | .pescador => .marinheiro
  | .ajudanteCozinheiro => .cozinheiro
  | .empregadoCamaras => .tecnicoHotelaria

/-- The seafarer's record at entry into force. -/
structure Record where
  /-- months of embarkation (or, for n.º 3 b), of exercise of the functions) in the legacy category, last 5 years -/
  monthsLast5y : Nat
  /-- months of embarkation in the legacy category, without time window -/
  monthsTotal : Nat
  examPassed : Bool
  inscriptionSuspended : Bool

/-- Source: DL 166/2019 [decreto] art. 99 n.º 3 b) and n.º 4 a) to h) (vigor 1900-01-01). Category-specific
requirements (before the n.º 5 suspension bar). -/
def requirementsMet (c : Legacy) (r : Record) : Bool :=
  match c with
  -- n.º 3 a), c), g), j): automatic
  | .radiotecnico1 | .radiotecnico2 | .mestreCosteiro | .mestreCosteiroPescador
  | .marinheiro1 | .marinheiroPescador | .arraisPescaLocal | .empregadoCamaras => true
  -- n.º 3 b)
  | .mestreLargoPescador => decide (12 ≤ r.monthsLast5y)
  -- n.º 4 a)
  | .contramestre | .contramestrePescador => decide (24 ≤ r.monthsLast5y)
  -- n.º 4 b)
  | .arraisPesca => decide (24 ≤ r.monthsLast5y) && r.examPassed
  -- n.º 4 c): no five-year window
  | .mestreTrafegoLocal => decide (12 ≤ r.monthsTotal) && r.examPassed
  -- n.º 4 d)
  | .eletricista => r.examPassed
  -- n.º 4 e)
  | .mecanicoBordo | .ajudanteMaquinista => decide (12 ≤ r.monthsTotal)
  -- n.º 4 f): marinheiro do tráfego local listed with no requirement
  | .marinheiroTrafegoLocal => true
  -- n.º 4 g)
  | .marinheiro2 | .marinheiro2TrafegoLocal | .pescador => decide (12 ≤ r.monthsTotal) && r.examPassed
  -- n.º 4 h)
  | .ajudanteCozinheiro => decide (6 ≤ r.monthsTotal)

/-- Source: DL 166/2019 [decreto] art. 99 n.º 5 (vigor 1900-01-01). No transition while the maritime inscription is
suspended, even for the automatic cases. -/
def transits (c : Legacy) (r : Record) : Bool := !r.inscriptionSuspended && requirementsMet c r

/-- n.º 5 overrides every case, including the "automatic" ones. -/
theorem suspended_never_transits (c : Legacy) (r : Record) (h : r.inscriptionSuspended = true) :
    transits c r = false := by simp [transits, h]

/-- The n.º 3 h) group, for which n.º 3 refers to the n.º 4 requirements. -/
def groupH : List Legacy := [.marinheiro2, .marinheiroTrafegoLocal, .marinheiro2TrafegoLocal, .pescador]

/-- Finding that depends on the reading: a marinheiro do tráfego local transits with no embarkation
and no exam. It is a defect if n.º 3 h) requires a condition for each category that it lists; it is
not if n.º 3 h) only refers to the requirements that n.º 4 sets, because n.º 4 f) sets none. -/
theorem marinheiroTrafegoLocal_unconditional (r : Record) (h : r.inscriptionSuspended = false) :
    transits .marinheiroTrafegoLocal r = true := by simp [transits, requirementsMet, h]

/-- The same finding, which depends on the reading: within the n.º 3 h) group, the same record (no
embarkation, no exam) lets the marinheiro do tráfego local transit but not the marinheiro de 2.ª
classe do tráfego local; it is the only member of the group with no requirement. -/
theorem trafegoLocal_split :
    let r : Record := ⟨0, 0, false, false⟩
    transits .marinheiroTrafegoLocal r = true ∧ transits .marinheiro2TrafegoLocal r = false ∧
    groupH.filter (fun c => transits c r) = [.marinheiroTrafegoLocal] := by decide

/-- Mestre do tráfego local (n.º 4 c)) can count embarkation older than five years, unlike contramestre (n.º 4 a)):
the same 30 months, none in the last five years, suffice for one and not the other. -/
theorem mestreLocal_windows :
    let r : Record := ⟨0, 30, true, false⟩
    transits .mestreTrafegoLocal r = true ∧ transits .contramestre r = false := by decide

end Law.Acts.DL_166_2019.P014
