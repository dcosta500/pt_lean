import Law.Common

/-!
# Lei 166/1999 (Lei Tutelar Educativa), batch 026

## Articles formalized (all in the anexo)
* art. 60 (duration of medidas cautelares: guarda em centro educativo 3 months + at most 3; the others 6 months to
  the 1st-instance decision, 1 year to trânsito em julgado).
* art. 61 (substitution when the measure fails its purpose; review every two months; who is heard).
* art. 66 (parents not sworn; offended party and witnesses under 16 questioned by the judicial authority; offended
  party heard when convenient).
* art. 67 (participants under 18 summoned in person and through parents / guardian; sanctions may fall on them).
* art. 68 (expert reports within 2 months unless their nature requires otherwise; in-patient examination only by
  judge's order, at most 2 months + 1 for special complexity).
* art. 71 (informação in 15 days, relatório social in at most 30; mandatory psychological evaluation for internment
  in open or semi-open regime); with art. 69 (read in this session) for the closed regime.
* art. 72 (anyone may report a fact qualified as crime committed by a minor aged 12–16; transmission to the MP).
* art. 73 (mandatory reporting by police and officials; background information within 8 days at most).
* art. 75 n.º 4 (inquérito: 3 months, extendable by 3 for special complexity by reasoned order).
* art. 78 (arquivamento liminar: max penalty ≤ 1 year and measure unnecessary; drug consumption; communication).
* art. 83 (sessão conjunta de prova: 5 days' notice; adjourned if the minor is absent; only one adjournment;
  second absence → represented by defender).
* art. 84 (suspensão do processo: max penalty ≤ 5 years, three cumulative conditions, at most 1 year,
  interrupts the inquérito period).
* art. 87 (arquivamento by the MP: three grounds, ≤ 3 years for c); n.º 2 opposition of the offended party).
* art. 88 (hierarchical superior may order continuation within 30 days of notification).
* art. 93 (despacho inicial: archive on MP proposal if max penalty > 3 years; audiência prévia; otherwise 10 days).
* art. 94 (audiência prévia designated within 10 days of receipt; priority when a medida cautelar is in force).
* art. 95 (8 days' notice of the audiência prévia).
* art. 100 (continuity; interruption to the next working day; closed list of grounds for adjournment; 30-day rule).
* art. 104 (consensus procedure: no consensus on internment; mediation suspension ≤ 30 days; reading in 5 days).
* art. 116 (audiência designated within 10 days after the diligências; 5 days to indicate evidence).
* art. 119 (mixed court: majority, facts first, social judges vote in ascending age, the president last).
* art. 122 (appeal in 5 days; motivation 5 days after an appeal declared in the minutes).
* art. 125 (appeals on medidas cautelares decided in 15 days, on internment in 60; devolutive effect).
* art. 127-A (default 10 days; 2 days for mere expediente / urgent; 3-month overrun record and report).

## Modelling choices and readings
* Day periods are day numbers (`Nat`), counted from the trigger; "no prazo de N dias" is `t ≤ trigger + N`.
  The counting rules (business days, férias, art. 44) are not formalized. Months are whole months (`Nat`).
* "Antecedência mínima de N dias" (arts. 83, 95) is `notice + N ≤ session`.
* Maximum penalties are in months (`maxPenaltyMonths`): "máximo não superior a um ano" is `≤ 12`, "três anos" `≤ 36`,
  "cinco anos" `≤ 60`.
* Judgment calls ("especial complexidade devidamente fundamentados", "desnecessária", "conveniente", "fundamento
  especialmente relevante", "não realiza as finalidades", "justificarem tratamento abreviado") are `Bool` inputs.
* Art. 84 n.º 6 "interrompe o prazo do inquérito" is read as the classical interruption (the period restarts after
  the suspension); a suspension reading (the elapsed time is kept) is also modelled, and
  `inquiry_span_readings_differ` gives the gap (6 months); not a finding, the word "interrompe" is the text.

## Notes (not findings)
* Art. 71 n.º 5 requires a psychological evaluation only for internment in open or semi-open regime; the closed
  regime is covered by art. 69 (perícia sobre a personalidade), so every internment regime has a mandatory
  personality assessment (`internment_always_assessed`).
* Art. 78 n.º 1 (≤ 1 year) is contained in the art. 87 n.º 1 c) range (≤ 3 years) (`liminar_within_art87c`).
* Arts. 87 n.º 1 c) and 93 n.º 1 b) split the archiving for "desnecessidade" exactly at 3 years: MP alone up to
  3 years, judge's agreement above (`archive_competence_partition`).
* Art. 100 n.º 1 allows only suspensions for food and rest, but art. 104 n.º 3 b) allows a mediation suspension of up
  to 30 days in the same audiência prévia: the special rule governs; harmless.
* Art. 104 n.º 3 a) (no consensus on internment) matches art. 93 n.º 1 c) (audiência prévia only for a non-institutional
  measure).
* Art. 60 n.º 1: guarda em centro educativo never exceeds 6 months, i.e. never more than the other cautelar measures'
  first-instance limit (`guarda_le_other_cautelares`); every guarda lasts long enough for at least one two-monthly
  review under art. 61 n.º 2 (`guarda_gets_review`).

## Findings
None.

## Left out
Art. 61 n.º 3 list of persons heard (encoded only as who is heard), art. 66 n.º 2 (scope of questioning), art. 71
n.ºs 1–2, art. 75 n.ºs 1–3, art. 84 n.ºs 2–5, 7 (content of the plan; the limits of arts. 11 and 12 are not read),
art. 94 n.ºs 3–6 (content of the order), art. 100 n.ºs 4, 5, 7–9 (art. 44 not read), art. 104 n.ºs 1, 2, 6,
art. 116 n.ºs 2–4, art. 125 n.º 1.
-/

namespace Law.Acts.Lei_166_1999.P026

/-! ## Medidas cautelares: duration and review (arts. 60, 61) -/

inductive CautelarKind where
  | guardaCentroEducativo
  | other
  deriving DecidableEq, Repr

inductive Phase where
  | beforeFirstInstance
  | untilFinal
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 60 n.º 1 (vigor 1900-01-01). Guarda em centro educativo: 3 months, extendable
by at most 3 more in duly reasoned cases of special complexity; n.º 2: other measures 6 months to the 1st-instance
decision, 12 months to trânsito em julgado. Result in months. -/
def cautelarMaxMonths (k : CautelarKind) (ph : Phase) (specialComplexityReasoned : Bool) : Nat :=
  match k with
  | .guardaCentroEducativo => if specialComplexityReasoned then 3 + 3 else 3
  | .other => match ph with
    | .beforeFirstInstance => 6
    | .untilFinal => 12

/-- Guarda em centro educativo never exceeds the first-instance limit of the other measures. -/
theorem guarda_le_other_cautelares (ph ph' : Phase) (c c' : Bool) :
    cautelarMaxMonths .guardaCentroEducativo ph c ≤ cautelarMaxMonths .other ph' c' := by
  cases ph <;> cases ph' <;> cases c <;> simp [cautelarMaxMonths]

/-- Source: Lei 166/1999 [anexo] art. 61 n.º 2 (vigor 2015-02-14). Ex officio review every two months: the review
months within a measure of `m` months are 2, 4, …; this counts them. -/
def reviewsWithin (m : Nat) : Nat := m / 2

theorem guarda_gets_review (ph : Phase) (c : Bool) :
    1 ≤ reviewsWithin (cautelarMaxMonths .guardaCentroEducativo ph c) := by
  cases c <;> simp [reviewsWithin, cautelarMaxMonths]

/-- Source: Lei 166/1999 [anexo] art. 61 n.º 1 (vigor 2015-02-14). Substitution, ex officio or on request, when the
judge concludes the measure does not achieve its purposes. -/
def mustSubstitute (failsPurpose : Bool) : Bool := failsPurpose

inductive Party where
  | mp | defensor | parentsOrGuardian
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 61 n.º 3 (vigor 2015-02-14). MP and defender heard unless they are the
applicants; parents / legal representative / guardian always heard. -/
def heardOnSubstitution (applicant : Option Party) : Party → Bool
  | .mp => applicant != some .mp
  | .defensor => applicant != some .defensor
  | .parentsOrGuardian => true

/-! ## Evidence (arts. 66, 67, 68, 69, 71) -/

/-- Source: Lei 166/1999 [anexo] art. 66 n.º 3 (vigor 1900-01-01). Offended party and witnesses under 16 are questioned
by the judicial authority. -/
def questionedByJudicialAuthority (ageYears : Nat) : Bool := ageYears < 16

/-- Source: Lei 166/1999 [anexo] art. 66 n.º 1 (vigor 1900-01-01). Parents / legal representative / guardian give
statements without oath; n.º 4: the offended party is heard when the judicial authority finds it convenient. -/
structure DeclarationRules where
  parentsSworn : Bool := false
  offendedHeard : (convenient : Bool) → Bool := fun c => c

/-- Source: Lei 166/1999 [anexo] art. 67 (vigor 1900-01-01). Witnesses or other participants under 18 are summoned in
person and through parents / legal representative / guardian (who may bear the sanctions for unjustified absence). -/
def summonParentsToo (ageYears : Nat) : Bool := ageYears < 18

theorem judicial_questioning_implies_parent_summons (a : Nat) :
    questionedByJudicialAuthority a = true → summonParentsToo a = true := by
  simp [questionedByJudicialAuthority, summonParentsToo]; omega

/-- Source: Lei 166/1999 [anexo] art. 68 n.º 1 (vigor 1900-01-01). Expert reports due within 2 months unless their
nature requires another period (`natureDeadline`). -/
def examDeadlineMonths (natureDeadline : Option Nat) : Nat := natureDeadline.getD 2

/-- Source: Lei 166/1999 [anexo] art. 68 n.ºs 2–3 (vigor 1900-01-01). In-patient examination allowed only by judge's
order; at most 2 months, plus 1 by judge's order in a reasoned case of special complexity. `none` = not allowed. -/
def inpatientExamMaxMonths (judgeOrder : Bool) (complexityExtension : Bool) : Option Nat :=
  if judgeOrder then some (if complexityExtension then 2 + 1 else 2) else none

inductive Regime where
  | aberto | semiaberto | fechado
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 71 n.ºs 3–4 (vigor 1900-01-01). Informação due in 15 days; relatório social in
at most 30 days (days from the request). -/
def informacaoDays : Nat := 15

/-- Source: Lei 166/1999 [anexo] art. 71 n.º 4 (vigor 1900-01-01). Relatório social due in at most 30 days. -/
def relatorioSocialDays : Nat := 30

/-- Source: Lei 166/1999 [anexo] art. 71 n.º 5 (vigor 1900-01-01). Relatório social with psychological evaluation
mandatory when internment in open or semi-open regime is to be applied. -/
def psychReportRequired (r : Regime) : Bool := r == .aberto || r == .semiaberto

/-- Source: Lei 166/1999 [anexo] art. 69 (vigor 1900-01-01). Perícia sobre a personalidade ordered when internment in
closed regime is to be applied. -/
def personalityExpertiseRequired (r : Regime) : Bool := r == .fechado

theorem internment_always_assessed (r : Regime) :
    (psychReportRequired r || personalityExpertiseRequired r) = true := by
  cases r <;> decide

/-! ## Denúncia (arts. 72, 73) -/

/-- Source: Lei 166/1999 [anexo] art. 72 n.º 1 (vigor 2015-02-14). Anyone may report a fact qualified as crime of any
nature committed by a minor aged between 12 and 16 (read as `[12, 16)`, cf. `Law.Idades.Ages`). -/
def reportable (factIsCrime : Bool) (ageAtFact : Nat) : Bool :=
  factIsCrime && 12 ≤ ageAtFact && ageAtFact < 16

inductive Reporter where
  | policia | funcionarioInFunctions | funcionarioOutside | anyone
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 73 n.º 1 (vigor 2015-02-14). Reporting is mandatory for police bodies and for
officials as to facts learned in and because of their functions. -/
def reportMandatory : Reporter → Bool
  | .policia | .funcionarioInFunctions => true
  | _ => false

/-- Source: Lei 166/1999 [anexo] art. 73 n.º 2 (vigor 2015-02-14). Background information on the minor accompanies the
police report when possible; otherwise it is due within 8 days at most (`t` days after the report). -/
def backgroundInfoInTime (attached : Bool) (t : Nat) : Bool := attached || t ≤ 8

/-! ## Inquérito: deadline, archiving, suspension (arts. 75, 78, 84, 87, 88) -/

/-- Source: Lei 166/1999 [anexo] art. 75 n.º 4 (vigor 1900-01-01). Inquérito concluded in 3 months, extendable by
3 more by reasoned order on special complexity. -/
def inquiryMaxMonths (extended : Bool) : Nat := if extended then 3 + 3 else 3

/-- Source: Lei 166/1999 [anexo] art. 84 n.º 6 (vigor 2015-02-14). Suspension for at most 12 months; it interrupts the
inquérito period. Longest span (months) from opening to the end of the inquérito when a suspension of `s` months
starts after `e` months: interruption restarts the full period. -/
def inquirySpanInterruption (extended : Bool) (e s : Nat) : Nat :=
  e + min s 12 + inquiryMaxMonths extended

/-- Alternative (suspension) reading of art. 84 n.º 6: the elapsed time is kept. -/
def inquirySpanSuspension (extended : Bool) (e s : Nat) : Nat :=
  max e (inquiryMaxMonths extended) + min s 12

theorem inquiry_span_readings_differ :
    inquirySpanInterruption true 6 12 = 24 ∧ inquirySpanSuspension true 6 12 = 18 := by decide

/-- Source: Lei 166/1999 [anexo] art. 78 n.º 1 (vigor 2015-02-14). Arquivamento liminar: max prison ≤ 1 year and,
given the art. 73 n.º 2 information, the measure is unnecessary; n.º 2: drug consumption, unless there is news of a
crime of a different kind (committed or in danger of being committed). -/
def liminarArchive (maxPenaltyMonths : Nat) (unnecessary : Bool)
    (drugConsumption : Bool) (otherCrimeNews : Bool) : Bool :=
  (maxPenaltyMonths ≤ 12 && unnecessary) || (drugConsumption && !otherCrimeNews)

/-- Source: Lei 166/1999 [anexo] art. 87 n.º 1 (vigor 2015-02-14). MP archives for non-existence of the fact,
insufficient evidence, or unnecessary measure when max prison ≤ 3 years; n.º 2: may archive a semi-public / private
crime on the offended party's opposition with especially relevant ground. -/
structure Art87 where
  factNonexistent : Bool
  insufficientEvidence : Bool
  unnecessary : Bool
  maxPenaltyMonths : Nat
  semiPublicOrPrivate : Bool
  offendedOpposesRelevant : Bool

def mpMustArchive (x : Art87) : Bool :=
  x.factNonexistent || x.insufficientEvidence || (x.unnecessary && x.maxPenaltyMonths ≤ 36)

def mpMayArchive (x : Art87) : Bool :=
  mpMustArchive x || (x.semiPublicOrPrivate && x.offendedOpposesRelevant)

theorem liminar_within_art87c (p : Nat) (h : p ≤ 12) :
    liminarArchive p true false false = true ∧ p ≤ 36 := by
  simp [liminarArchive]; omega

/-- Source: Lei 166/1999 [anexo] art. 84 n.º 1 (vigor 2015-02-14). Suspensão do processo possible when a measure is
needed, max prison ≤ 5 years, and the minor agrees, had no prior measure and shows willingness. -/
def suspensionAllowed (measureNeeded : Bool) (maxPenaltyMonths : Nat)
    (agrees noPriorMeasure willing : Bool) : Bool :=
  measureNeeded && maxPenaltyMonths ≤ 60 && agrees && noPriorMeasure && willing

/-- Source: Lei 166/1999 [anexo] art. 84 n.º 6 (vigor 2015-02-14). The suspension lasts at most 12 months. -/
def suspensionMaxMonths : Nat := 12

/-- Source: Lei 166/1999 [anexo] art. 88 (vigor 1900-01-01). Within 30 days of the notification of the archiving order
(`t` days after it), the MP's immediate superior may order the proceedings to continue. -/
def superiorMayReopen (t : Nat) : Bool := t ≤ 30

/-! ## Fase jurisdicional (arts. 93, 94, 95, 83, 100, 104, 116, 119) -/

inductive InitialOrder where
  | archive | audienciaPrevia | proceed
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 93 n.ºs 1–2 (vigor 2015-02-14). The judge archives when max prison > 3 years and
he agrees with the MP's proposal that no measure is needed; schedules an audiência prévia when a non-institutional
measure was requested and the case justifies abbreviated treatment; otherwise orders the process to continue
(parties then have 10 days, `initialOrderPartyDays`). -/
def initialOrder (maxPenaltyMonths : Nat) (mpProposesNoMeasure judgeAgrees : Bool)
    (nonInstitutionalRequested abbreviatedJustified : Bool) : InitialOrder :=
  if maxPenaltyMonths > 36 && mpProposesNoMeasure && judgeAgrees then .archive
  else if nonInstitutionalRequested && abbreviatedJustified then .audienciaPrevia
  else .proceed

/-- Source: Lei 166/1999 [anexo] art. 93 n.º 2 a)–c) (vigor 2015-02-14). 10 days to request diligências, allege or
indicate evidence. -/
def initialOrderPartyDays : Nat := 10

/-- Archiving for lack of need: by the MP alone up to 3 years (art. 87 n.º 1 c)), by the judge on the MP's proposal
above 3 years (art. 93 n.º 1 b)); exactly one route applies to every penalty. -/
theorem archive_competence_partition (p : Nat) (b : Bool) :
    (mpMustArchive ⟨false, false, true, p, b, false⟩ = true) ≠
      (initialOrder p true true false false = .archive) := by
  by_cases h : p ≤ 36
  · have : ¬ p > 36 := by omega
    simp [mpMustArchive, initialOrder, h, this]
  · have : p > 36 := by omega
    simp [mpMustArchive, initialOrder, h, this]

/-- Source: Lei 166/1999 [anexo] art. 94 n.ºs 1–2 (vigor 2015-02-14). Audiência prévia designated within 10 days of
receipt of the request for the jurisdictional phase; with priority over any other case when the minor is under a
medida cautelar. -/
def designationInTime (receipt order : Nat) : Bool := receipt ≤ order && order ≤ receipt + 10

/-- Source: Lei 166/1999 [anexo] art. 94 n.º 2 (vigor 2015-02-14). Scheduling priority. -/
def hasPriority (underCautelar : Bool) : Bool := underCautelar

/-- Source: Lei 166/1999 [anexo] art. 95 (vigor 2015-02-14). Notice of the audiência prévia at least 8 days before. -/
def audienciaPreviaNoticeOk (notice session : Nat) : Bool := notice + 8 ≤ session

/-- Source: Lei 166/1999 [anexo] art. 83 n.º 1 (vigor 1900-01-01). Notice of the sessão conjunta de prova at least 5
days before (with a second date). -/
def sessaoProvaNoticeOk (notice session : Nat) : Bool := notice + 5 ≤ session

inductive SessionOutcome where
  | held | adjourned | heldWithDefender
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 83 n.ºs 2–5 (vigor 1900-01-01). Sessão conjunta de prova: adjourned if the minor is
absent; if others are absent the MP decides; only one adjournment; a minor absent on the second date is represented by
the defender. -/
def sessaoProva (alreadyAdjourned minorAbsent othersAbsent mpAdjourns : Bool) : SessionOutcome :=
  if alreadyAdjourned then (if minorAbsent then .heldWithDefender else .held)
  else if minorAbsent then .adjourned
  else if othersAbsent && mpAdjourns then .adjourned
  else .held

theorem sessaoProva_at_most_one_adjournment (m o d : Bool) :
    sessaoProva true m o d ≠ .adjourned := by
  cases m <;> simp [sessaoProva]

/-- Source: Lei 166/1999 [anexo] art. 100 n.º 3 (vigor 2015-02-14). Adjournment only when interruption is not enough
and: a) an indispensable, non-replaceable person is missing (unless others present can be heard), b) indispensable
supervening evidence, c) an essential prejudicial / prior / incidental question, d) updating of the social report. -/
def adjournmentAdmissible (interruptionSuffices : Bool)
    (indispensableMissing othersPresent supervening prejudicial reportUpdate : Bool) : Bool :=
  !interruptionSuffices &&
    ((indispensableMissing && !othersPresent) || supervening || prejudicial || reportUpdate)

/-- Source: Lei 166/1999 [anexo] art. 100 n.º 6 (vigor 2015-02-14). If continuation cannot occur within 30 days of the
adjournment because of the court's or the defender's other scheduled service, the reason must be recorded in the
minutes (`gap` days, already excluding férias and evidence waits under n.º 7). -/
def mustRecordReason (gap : Nat) (courtOrDefenderImpediment : Bool) : Bool :=
  gap > 30 && courtOrDefenderImpediment

inductive ConsensusResult where
  | homologate | otherMeasure | mediation | proofAndDecide
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 104 n.ºs 3–5 (vigor 2015-02-14). Without consensus the judge may seek consensus
on another measure (never internment) or suspend for mediation for at most 30 days; with everyone's agreement he
homologates; if the proposal is disproportionate or there is no consensus, evidence is taken. -/
def otherMeasureConsensusAllowed (isInternment : Bool) : Bool := !isInternment

/-- Source: Lei 166/1999 [anexo] art. 104 n.º 3 b) (vigor 2015-02-14). Mediation suspension of at most 30 days. -/
def mediationSuspensionOk (days : Nat) : Bool := days ≤ 30

/-- Source: Lei 166/1999 [anexo] art. 104 n.º 7 (vigor 2015-02-14). In complex cases the decision is read within 5
days. -/
def readingInTime (hearing reading : Nat) : Bool := reading ≤ hearing + 5

/-- Source: Lei 166/1999 [anexo] art. 116 n.º 1 (vigor 2015-02-14). Hearing designated within 10 days after the end of
the diligências. -/
def hearingDesignationInTime (endDiligencias order : Nat) : Bool := order ≤ endDiligencias + 10

/-- Source: Lei 166/1999 [anexo] art. 116 n.º 5 (vigor 2015-02-14). Witnesses and other evidence indicated within 5
days of the notification of the designation order. -/
def evidenceIndicationInTime (notification t : Nat) : Bool := t ≤ notification + 5

/-- Insertion into an ascending list of ages. -/
def insertAsc (a : Nat) : List Nat → List Nat
  | [] => [a]
  | b :: bs => if a ≤ b then a :: b :: bs else b :: insertAsc a bs

def sortAsc : List Nat → List Nat
  | [] => []
  | a :: as => insertAsc a (sortAsc as)

inductive Voter where
  | social (age : Nat)
  | president
  deriving DecidableEq, Repr

/-- Source: Lei 166/1999 [anexo] art. 119 n.º 1 (vigor 1900-01-01). Voting order in the mixed court: social judges by
ascending age, then the presiding judge. -/
def votingOrder (socialAges : List Nat) : List Voter :=
  (sortAsc socialAges).map Voter.social ++ [Voter.president]

/-- Source: Lei 166/1999 [anexo] art. 119 n.ºs 1–2 (vigor 1900-01-01). Majority of the votes cast; facts first; if the
facts are not proven, or no measure is needed, the case is archived. -/
def majority (yes total : Nat) : Bool := 2 * yes > total

def mixedCourtArchives (factsProvenVotes needVotes total : Nat) : Bool :=
  !majority factsProvenVotes total || !majority needVotes total

theorem president_votes_last (ages : List Nat) :
    (votingOrder ages).getLast? = some .president := by
  simp [votingOrder]

/-! ## Appeals and general periods (arts. 122, 125, 127-A) -/

/-- Source: Lei 166/1999 [anexo] art. 122 (vigor 1900-01-01). Appeal within 5 days; if declared in the minutes, the
motivation may follow within 5 days of the interposition. -/
def appealInTime (decision t : Nat) : Bool := t ≤ decision + 5

def motivationInTime (declaredInMinutes : Bool) (interposition t : Nat) : Bool :=
  if declaredInMinutes then t ≤ interposition + 5 else t ≤ interposition

/-- Source: Lei 166/1999 [anexo] art. 125 n.ºs 2–4 (vigor 2015-02-14). Appeals on decisions applying or keeping a
medida cautelar decided within 15 days, on internment within 60 days, from receipt by the higher court; appeals against
internment have devolutive effect (the minor waits in the educational centre). -/
def appealDecisionDays (onCautelar onInternment : Bool) : Option Nat :=
  if onCautelar then some 15 else if onInternment then some 60 else none

def internmentAppealSuspensive : Bool := false

/-- Source: Lei 166/1999 [anexo] art. 127-A n.ºs 1–2 (vigor 2015-02-14). Default period 10 days unless the law
provides otherwise; mere expediente or urgent orders within 2 days. -/
def actDeadlineDays (special : Option Nat) (expedienteOrUrgent : Bool) : Nat :=
  match special with
  | some d => d
  | none => if expedienteOrUrgent then 2 else 10

/-- Source: Lei 166/1999 [anexo] art. 127-A n.ºs 3–4 (vigor 2015-02-14). Three months after the end of the period for
an act of the judge: the judge records the reason (if still not done) and the registry reports the case to the court
president in its monthly report even if the act was done meanwhile; the president forwards it within 10 days. -/
def judgeMustRecordReason (monthsOverdue : Nat) (actDone : Bool) : Bool := 3 ≤ monthsOverdue && !actDone

def registryMustReport (monthsOverdue : Nat) : Bool := 3 ≤ monthsOverdue

def presidentForwardDays : Nat := 10

theorem record_implies_report (m : Nat) (d : Bool) :
    judgeMustRecordReason m d = true → registryMustReport m = true := by
  simp [judgeMustRecordReason, registryMustReport]; intro h _; exact h

end Law.Acts.Lei_166_1999.P026
