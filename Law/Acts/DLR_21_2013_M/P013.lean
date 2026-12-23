import Law.Common

/-!
# DLR 21/2013/M (Madeira pupil statute), batch 013 — representation, absences, disciplinary regime

## Articles formalized (text read from `data/dre.sqlite3`)
* art. 8 n.º 5: ineligibility of pupils to represent pupils (`ineligibleRepresentative`).
* art. 16: justified-absence motives, evidence of illness (≤ 5 / > 5 dias úteis), birth of a sibling (day and next
  day), preventive-suspension absences (alínea m), who submits the justification, the prior / 3.º dia útil deadline.
* art. 17: when an absence is unjustified; communication within 5 dias úteis.
* art. 18: absence limits (10 days in the 1.º ciclo, twice the weekly lesson periods per subject otherwise, own
  limits in vocational courses) and the convocation at half the limit.
* art. 20: recovery / integration measures (pupils under 16, once per school year, cessation under n.º 8).
* art. 21: consequences of non-compliance (communication for minors, extension for pupils over 12 repeating the
  year, retention / exclusion when redirection happens after 31 January, exclusion of modules in vocational courses).
* art. 23: who reports to whom, and the 1 dia útil forwarding of grave / very grave behaviour.
* art. 25: attenuating / aggravating circumstances, accumulation, recidivism (one year after the end of the measure).
* art. 26: corrective measures, competence, the 3rd-same-teacher / 5th-overall trigger, one-school-year cap.
* art. 28: sanctions, their day ranges, competence, need of the art. 30 procedure, transfer (age ≥ 10, alternative
  school for compulsory schooling) and expulsion (only outside compulsory schooling).
* art. 30 with art. 34 n.os 1, 4: the disciplinary-procedure timeline (2 + 6 + 3 [+ 2] + 2 / 5 dias úteis).
* art. 31: replacement of the instruction by acknowledgement (pupil over 12, on request, within 2 dias úteis of the
  appointment, not before 24 h after the facts; validity of the auto).
* art. 32: grounds and 10-dia-útil cap of preventive suspension; deduction from the art. 28 n.º 2 c) suspension.
* art. 33: meeting within 2 dias úteis, absolute majority of those present, casting vote of the chair.
* art. 34: suspension of execution (1–6 months, not for transfer / expulsion), notification, CPCJ communication.
* art. 37: prescription (12 months from the infraction, 30 days from knowledge, suspended by instauration).
* art. 38: appeal (5 dias úteis, addressee, suspensive effect, 15 / 5 dias úteis).
* art. 39: transfer of the aggressor to another class (suspension > 8 dias úteis; only two refusal grounds).
* art. 40 n.os 2–3: to whom a possible crime is reported, by age.

## Modelling choices and readings
* Periods in "dias úteis" are counted on a business-day index (`Nat`): day `k + n` is the n-th business day after
  day `k`. Calendar periods (art. 16 d), art. 37) use `Date`.
* Ages are completed years. "Maior de 12 anos" / "superior a 12 anos" is read literally as `age > 12`; art. 40 also
  carries the alternative reading (`≥ 12`) because the two differ there (see notes).
* "Nos últimos dois anos escolares" (art. 8 n.º 5) is read as the current and the preceding school year; school
  years are named by their starting calendar year.
* Art. 16 m): "medida não suspensiva da escola" is read as any measure other than the two school suspensions
  (art. 28 n.º 2 b), c)); the days of the measure are an input.
* Art. 26 n.º 7: "pela terceira vez ... ou pela quinta vez" read as "at least the third / fifth time".
* Art. 33: every member present votes (votação nominal); the opinion passes with more votes for than against,
  and on a tie the chair's vote decides.
* Judgment facts ("atendível", "gravidade especial", "grave constrangimento", "factos notoriamente impeditivos",
  "não haver outra medida") are `Bool` inputs.

## Notes (not findings)
* Art. 40 n.os 2–3: under the literal reading ("maior de 12" = more than 12) a 12-year-old falls in neither
  n.º 2 (> 12 and < 16) nor n.º 3 (< 12) (`art40_gap_at_12_strict`); under the usual reading ("maior de 12" =
  having completed 12) there is no gap (`art40_no_gap_inclusive`). Not claimed as a finding.
* Art. 20 n.º 11 extends n.os 3–9 to "maiores de 16", whereas n.º 10 covers "idade igual ou superior a 16"; the same
  reading question for a pupil aged exactly 16.
* Art. 16 n.º 1 a): the parental / medical evidence thresholds (≤ 5 and > 5 dias úteis) partition all illness
  lengths (`art16_evidence_total`).
* Art. 26 n.º 5 and art. 17 n.º 1 d) agree: an ordem de saída always produces an unjustified absence.
* Art. 39 can only be triggered by the art. 28 n.º 2 c) suspension of 9 to 12 dias úteis (`art39_needs_long_suspension`).
* Art. 38 n.º 1 c) names the "Secretário Regional da Educação e Recursos Humanos" (department name of 2013).

## Findings
* `art32_lighter_measure_more_days_out`: depends on the reading. Art. 32 n.º 4 credits
  preventive-suspension days against the «medida disciplinar sancionatória prevista na alínea c) do
  nº 2 do artigo 28º» (4–12 dias úteis). Art. 16 n.º 1 m) justifies only the preventive days that
  exceed the measure.
  - N.º 4 is exhaustive, and an art. 30 procedure can end in the lighter suspension "até 3 dias
    úteis" (b), because the report proposes any «medida disciplinar sancionatória aplicável» (art.
    30 n.º 9 d)): nothing is credited, and a pupil preventively suspended for p ≥ 4 days spends more
    days out of school with a b) suspension (p + d) than with the minimum c) suspension (p).
  - The deduction covers any suspension that ends the procedure; or the procedure does not end in
    b), because art. 30 n.º 1 opens it for the measures «previstas nas alíneas c), d) e e)» and the
    school head applies b) under art. 28 n.º 4. No defect. No theorem encodes these readings.

## Left out
Art. 8 n.os 1–4, art. 16 n.os 3, 5, 6, art. 18 n.os 4–5, art. 20 n.os 2, 3, 6, 9, art. 21 n.os 6–8,
art. 26 n.os 1, 3, 6, 9, 11, art. 28 n.os 5, 12, art. 30 n.os 7–8, art. 31 n.os 4–5, art. 32 n.os 3, 5–7,
art. 40 n.os 1, 4–5: rights, purposes or school-regulation matters with nothing to decide; kept as prose here.
-/

namespace Law.Acts.DLR_21_2013_M.P013

open Law

/-! ## Measures (arts. 26, 28) -/

/-- Corrective measures (art. 26 n.º 2). -/
inductive Corrective where
  | advertencia | ordemSaida | tarefasIntegracao | inibicaoAtividades | condicionamentoAcesso | mudancaTurma
  deriving DecidableEq, Repr

/-- Disciplinary sanctions (art. 28 n.º 2 a)–e)). -/
inductive Sanction where
  | repreensao | suspCurta | suspLonga | transferencia | expulsao
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 28 n.º 2 (vigor 1900-01-01). Order of the sanctions as listed, from
repreensão registada (0) to expulsão (4). -/
def Sanction.rank : Sanction → Nat
  | .repreensao => 0 | .suspCurta => 1 | .suspLonga => 2 | .transferencia => 3 | .expulsao => 4

/-- Source: DLR 21/2013/M [corpo] art. 28 n.º 2 b), c) (vigor 1900-01-01). Admissible number of dias úteis:
b) up to 3, c) between 4 and 12; the other sanctions carry no day count. -/
def validDays : Sanction → Nat → Bool
  | .suspCurta, d => 1 ≤ d && d ≤ 3
  | .suspLonga, d => 4 ≤ d && d ≤ 12
  | _, d => d == 0

/-- Who applies a measure. -/
inductive Authority where
  | docente | qualquerPessoal | diretorEscola | diretorRegional
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 26 n.os 4, 5, 8 (vigor 1900-01-01). Competence for corrective measures:
the advertência in class and the ordem de saída belong exclusively to the teacher; outside class any member of
staff may warn; c)–f) belong to the school head (after hearing the class director / class teacher). -/
def correctiveAuthority (inClass : Bool) : Corrective → Authority
  | .advertencia => if inClass then .docente else .qualquerPessoal
  | .ordemSaida => .docente
  | _ => .diretorEscola

/-- Source: DLR 21/2013/M [corpo] art. 28 n.os 3, 4, 6, 8, 10 (vigor 1900-01-01). Competence for sanctions:
the school head for a)–c), the diretor regional de educação for transfer and expulsion. -/
def sanctionAuthority : Sanction → Authority
  | .transferencia | .expulsao => .diretorRegional
  | _ => .diretorEscola

/-- Source: DLR 21/2013/M [corpo] art. 28 n.os 6, 8, 10 (vigor 1900-01-01). Sanctions that need the art. 30
disciplinary procedure first (c), d), e)); b) needs only the hearing of art. 28 n.º 4. -/
def needsProcedure : Sanction → Bool
  | .suspLonga | .transferencia | .expulsao => true
  | _ => false

/-- Source: DLR 21/2013/M [corpo] art. 28 n.º 4 (vigor 1900-01-01). The suspension up to 3 dias úteis is
applied only after the pupil's rights of hearing and defence have been exercised. -/
def suspCurtaLawful (hearingAndDefenceGiven reasoned : Bool) : Bool := hearingAndDefenceGiven && reasoned

/-- Source: DLR 21/2013/M [corpo] art. 28 n.º 9 (vigor 1900-01-01). Transfer of school: only for pupils aged
10 or more and, in compulsory schooling, only if attendance at another school in the same or nearest locality,
served by public or school transport, is assured. Also requires the n.º 8 ground (judgment). -/
def transferAllowed (age : Nat) (compulsory alternativeAssured notoriouslyImpeditive : Bool) : Bool :=
  decide (10 ≤ age) && (!compulsory || alternativeAssured) && notoriouslyImpeditive

/-- Source: DLR 21/2013/M [corpo] art. 28 n.º 11 (vigor 1900-01-01). Expulsion: only for pupils outside
compulsory schooling, when notoriously no other measure works. -/
def expulsionAllowed (compulsory noOtherMeasure : Bool) : Bool := !compulsory && noOtherMeasure

/-- Source: DLR 21/2013/M [corpo] art. 28 n.º 10 (vigor 1900-01-01). Expulsion: retention in the current year
and ban from every public and private school until the end of that school year (named by its start year),
possibly extended into the next one. -/
def expulsionBanUntilYear (currentYear : Nat) (extended : Bool) : Nat :=
  if extended then currentYear + 1 else currentYear

/-! ## Art. 8 n.º 5 — eligibility as representative -/

/-- A disciplinary or attendance record of a pupil, with the school year (start year) it belongs to. -/
structure Record where
  year : Nat
  sanction : Option Sanction
  excludedOrRetainedForAbsences : Bool

/-- "Nos últimos dois anos escolares": the current and the preceding school year. -/
def inLastTwoYears (current year : Nat) : Bool := year ≤ current && current < year + 2

/-- Source: DLR 21/2013/M [corpo] art. 8 n.º 5 (vigor 1900-01-01). A pupil cannot be elected or keep
representing pupils if, in the last two school years, a sanction above repreensão registada was applied, or the
pupil was excluded from a subject or retained in a year for serious excess of absences. -/
def ineligibleRepresentative (current : Nat) (rs : List Record) : Bool :=
  rs.any fun r => inLastTwoYears current r.year &&
    ((match r.sanction with
      | some s => decide (s.rank > Sanction.repreensao.rank)
      | none => false) || r.excludedOrRetainedForAbsences)

/-! ## Arts. 16–17 — justification of absences -/

/-- Motives of art. 16 n.º 1 a)–o). -/
inductive Motive where
  | doenca | isolamentoProfilatico | falecimentoFamiliar | nascimentoIrmao | tratamentoAmbulatorio
  | assistenciaFamiliar | preNatalParto | atoReligioso | atividadeInteressePublico | altaCompeticao
  | obrigacaoLegal | outroAtendivel | suspensaoPreventiva | visitaEstudo | regulamentoInterno
  deriving DecidableEq, Repr

/-- Conditions of art. 16 n.º 1 that are facts of the case (judgment or evidence), one per motive. -/
structure MotiveFacts where
  /-- the condition attached to the motive is met (e.g. b) health-authority declaration, e) cannot be done
  outside lesson time, f) nobody else can assist, l) considered atendível by the competent person) -/
  conditionMet : Bool

/-- Source: DLR 21/2013/M [corpo] art. 16 n.º 1 (vigor 1900-01-01). The absence is given for one of the listed
motives and the condition the alínea attaches to it is met. -/
def motiveQualifies (_m : Motive) (f : MotiveFacts) : Bool := f.conditionMet

/-- Who certifies illness. -/
inductive Evidence where
  | encarregadoOuAlunoMaior | medico
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 16 n.º 1 a) (vigor 1900-01-01). Illness up to 5 dias úteis is certified
in writing by the encarregado de educação (or the adult pupil), longer illness by a doctor; a chronic or
recurrent illness may be covered by one declaration for the whole school year. -/
def illnessEvidence (businessDays : Nat) : Evidence :=
  if businessDays ≤ 5 then .encarregadoOuAlunoMaior else .medico

/-- Source: DLR 21/2013/M [corpo] art. 16 n.º 1 a) (vigor 1900-01-01). Is a fresh declaration needed for this
absence? Not when a declaration for a chronic / recurrent illness already covers the year or the condition. -/
def illnessNeedsNewDeclaration (chronicCoveredForYear : Bool) : Bool := !chronicCoveredForYear

/-- Source: DLR 21/2013/M [corpo] art. 16 n.º 1 d) (vigor 1900-01-01). Birth of a sibling justifies the day of
the birth and the following day. -/
def siblingBirthCovers (birth absence : Date) : Bool :=
  absence.toDays == birth.toDays || absence.toDays == birth.toDays + 1

/-- Source: DLR 21/2013/M [corpo] art. 16 n.º 1 m) (vigor 1900-01-01). Preventive-suspension days that are
justified: all of them if no sanction or a non-suspensive measure is applied, otherwise the part exceeding the
days of the suspension actually applied. -/
def justifiedPreventiveDays (applied : Option Sanction) (preventive measureDays : Nat) : Nat :=
  match applied with
  | some .suspCurta | some .suspLonga => preventive - measureDays
  | _ => preventive

/-- Who submits the justification. -/
inductive Submitter where
  | pais | aluno
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 16 n.º 2 (vigor 1900-01-01). The written request comes from the parents
/ encarregado de educação, or from the pupil when of age. -/
def submitterOk (pupilAdult : Bool) (s : Submitter) : Bool :=
  match s with
  | .pais => true
  | .aluno => pupilAdult

/-- Source: DLR 21/2013/M [corpo] art. 16 n.º 4 (vigor 1900-01-01). Deadline: before the absence when the
motive is foreseeable, otherwise up to the 3.º dia útil after it (business-day indices). -/
def justificationInTime (foreseeable : Bool) (absenceDay submittedDay : Nat) : Bool :=
  if foreseeable then decide (submittedDay < absenceDay) else decide (submittedDay ≤ absenceDay + 3)

/-- Source: DLR 21/2013/M [corpo] art. 17 n.º 1 (vigor 1900-01-01). An absence is unjustified when no
justification was submitted, it was late, it was not accepted, or the absence results from an ordem de saída or a
disciplinary sanction. -/
def unjustified (submitted inTime accepted fromOrdemSaidaOrSanction : Bool) : Bool :=
  !submitted || !inTime || !accepted || fromOrdemSaidaOrSanction

/-- Source: DLR 21/2013/M [corpo] art. 26 n.º 5 (vigor 1900-01-01). An ordem de saída always entails an
unjustified absence and the pupil staying at school. -/
def ordemSaidaMarksAbsence : Bool := true

/-- Source: DLR 21/2013/M [corpo] art. 17 n.º 3 (vigor 1900-01-01). Unjustified absences are communicated to
the parents (or adult pupil) within 5 dias úteis. -/
def unjustifiedCommunicatedInTime (absenceDay communicatedDay : Nat) : Bool :=
  decide (communicatedDay ≤ absenceDay + 5)

/-! ## Art. 18 — absence limits -/

/-- Course type for absence limits. -/
inductive Course where
  | ciclo1
  /-- other cycles / levels: limit per subject from the weekly lesson periods -/
  | outros (weeklyPeriods : Nat)
  /-- vocational and similar courses: limit set by their own regulation / internal rules -/
  | qualificante (ownLimit : Nat)
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 18 n.os 1, 2 (vigor 1900-01-01). Maximum absences per school year:
10 days in the 1.º ciclo; twice the weekly lesson periods per subject elsewhere; the own limit in vocational
courses (where justified absences also count). -/
def absenceLimit : Course → Nat
  | .ciclo1 => 10
  | .outros w => 2 * w
  | .qualificante l => l

/-- Absences that count against the limit: unjustified only, except in vocational courses (n.º 2: "justificadas e
ou injustificadas"). -/
def countedAbsences (c : Course) (unjustifiedN justifiedN : Nat) : Nat :=
  match c with
  | .qualificante _ => unjustifiedN + justifiedN
  | _ => unjustifiedN

/-- Source: DLR 21/2013/M [corpo] art. 18 n.os 1, 2 (vigor 1900-01-01). Excess of absences: the counted
absences exceed the limit. -/
def excessAbsences (c : Course) (unjustifiedN justifiedN : Nat) : Bool :=
  decide (countedAbsences c unjustifiedN justifiedN > absenceLimit c)

/-- Source: DLR 21/2013/M [corpo] art. 18 n.º 3 (vigor 1900-01-01). Parents (or adult pupil) are summoned to
the school once half the limit is reached. -/
def halfLimitConvocation (c : Course) (unjustifiedN justifiedN : Nat) : Bool :=
  decide (2 * countedAbsences c unjustifiedN justifiedN ≥ absenceLimit c)

/-- Source: DLR 21/2013/M [corpo] art. 18 n.º 5 (vigor 1900-01-01). The CPCJ must be informed of a minor's
excess of absences when the summons is impracticable for reasons not imputable to the school and the special
gravity of the case justifies it. -/
def informCPCJ (minor excess impracticableNotSchool specialGravity : Bool) : Bool :=
  minor && excess && impracticableNotSchool && specialGravity

/-! ## Arts. 20–21 — recovery measures and their failure -/

/-- Source: DLR 21/2013/M [corpo] art. 20 n.os 1, 5, 10 (vigor 1900-01-01). Recovery / integration activities
may be imposed on a pupil under 16 with excess absences, once per school year; pupils aged 16 or more get the
measures of the internal regulation instead. -/
def recoveryAvailable (age : Nat) (excess : Bool) (alreadyAppliedThisYear : Bool) : Bool :=
  decide (age < 16) && excess && !alreadyAppliedThisYear

/-- Source: DLR 21/2013/M [corpo] art. 20 n.º 10 (vigor 1900-01-01). For pupils aged 16 or more, excess may
also lead to the measures of the internal regulation. -/
def internalRegulationMeasures (age : Nat) (excess : Bool) : Bool := decide (16 ≤ age) && excess

/-- Source: DLR 21/2013/M [corpo] art. 20 n.º 8 (vigor 1900-01-01). The duty to carry out the activities ceases
when the absences following an ordem de saída or a suspension were decisive: without them there would be no excess.
-/
def recoveryDutyCeases (c : Course) (unjustifiedN justifiedN disciplinaryN : Nat) : Bool :=
  excessAbsences c unjustifiedN justifiedN && !excessAbsences c (unjustifiedN - disciplinaryN) justifiedN

/-- Source: DLR 21/2013/M [corpo] art. 21 n.º 1 (vigor 1900-01-01). Failure, ineffectiveness or impossibility
of the art. 20 measures for a minor: mandatory communication to the CPCJ or, where there is none, the Ministério
Público at the family court. -/
inductive Addressee where
  | cpcj | ministerioPublico
  deriving DecidableEq, Repr

def art21Communication (minor failed cpcjExists : Bool) : Option Addressee :=
  if minor && failed then some (if cpcjExists then .cpcj else .ministerioPublico) else none

/-- Source: DLR 21/2013/M [corpo] art. 21 n.º 3 (vigor 1900-01-01). The school head may extend the corrective
measure to the end of the school year for a pupil over 12 who attended the same year of schooling last year. -/
def extensionPossible (age : Nat) (repeatingYear : Bool) : Bool := decide (age > 12) && repeatingYear

/-- Consequence under art. 21 n.os 4–5. -/
inductive Art21Outcome where
  | none
  /-- retention in the year, attendance until the end of the year or redirection -/
  | retencao
  /-- exclusion in the subjects with excess (secundário) -/
  | exclusaoDisciplinas
  /-- exclusion of the modules / units in progress (vocational courses) -/
  | exclusaoModulos
  deriving DecidableEq, Repr

/-- Level attended, for art. 21 n.º 4. -/
inductive Level where
  | ciclo1 | basico2ou3 | secundario
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 21 n.os 4, 5 (vigor 1900-01-01). When the n.os 1–2 measure is not
possible, or the pupil is redirected to another offer after 31 January of the school year (start year `y`), the
failure entails retention (ensino básico) or exclusion in the subjects (secundário); in vocational courses the
failure of the art. 20 measures entails exclusion from the modules in progress, whatever the age. -/
def art21Outcome (y : Nat) (lvl : Level) (vocational failed measurePossible : Bool)
    (redirection : Option Date) : Art21Outcome :=
  if !failed then .none
  else if vocational then .exclusaoModulos
  else
    let late := match redirection with
      | some d => decide (d > (⟨y + 1, 1, 31⟩ : Date))
      | none => false
    if !measurePossible || late then
      match lvl with
      | .ciclo1 | .basico2ou3 => .retencao
      | .secundario => .exclusaoDisciplinas
    else .none

/-- Source: DLR 21/2013/M [corpo] art. 21 n.º 4 b) (vigor 1900-01-01). After retention / exclusion (other than
1.º ciclo) the pupil must attend school until the end of the school year and until turning 18, or until
redirected. -/
def mustKeepAttending (age : Nat) (endOfYear redirected : Bool) : Bool :=
  !redirected && (!endOfYear || age < 18)

/-! ## Art. 23 — reporting -/

/-- Source: DLR 21/2013/M [corpo] art. 23 n.os 1, 2 (vigor 1900-01-01). A pupil's report reaches the school head
through the class teacher / director within 1 dia útil when the teacher considers the behaviour grave or very grave;
staff report immediately (same day). -/
def reportForwardedInTime (byPupil graveOrVeryGrave : Bool) (knownDay forwardedDay : Nat) : Bool :=
  if byPupil then (!graveOrVeryGrave || decide (forwardedDay ≤ knownDay + 1))
  else decide (forwardedDay ≤ knownDay)

/-! ## Art. 25 — circumstances, accumulation, recidivism -/

/-- Source: DLR 21/2013/M [corpo] art. 25 n.º 2 (vigor 1900-01-01). Attenuating circumstances. -/
def attenuating (goodPriorConduct schoolAchievement acknowledgedWithRemorse : Bool) : Nat :=
  [goodPriorConduct, schoolAchievement, acknowledgedWithRemorse].countP id

/-- Source: DLR 21/2013/M [corpo] art. 25 n.º 4 (vigor 1900-01-01). Accumulation: two or more infractions on
the same occasion, or one committed before the previous one was punished. -/
def accumulation (sameOccasion committedBeforePriorPunished : Bool) : Bool :=
  sameOccasion || committedBeforePriorPunished

/-- One year after a date (same day and month). -/
def plusOneYear (d : Date) : Date := ⟨d.y + 1, d.m, d.d⟩

/-- Source: DLR 21/2013/M [corpo] art. 25 n.º 5 (vigor 1900-01-01). Recidivism: the infraction is committed
before one year has elapsed since the day the previous measure finished being served. -/
def recidivism (priorMeasureEnd infraction : Date) : Bool :=
  decide (priorMeasureEnd ≤ infraction) && decide (infraction < plusOneYear priorMeasureEnd)

/-- Source: DLR 21/2013/M [corpo] art. 25 n.º 3 (vigor 1900-01-01). Aggravating circumstances: premeditation,
complicity, grave damage, accumulation, recidivism, persistent refusal of the art. 28 n.º 5 activity plan. -/
def aggravating (premeditation complicity graveDamage accum recid refusesPlan : Bool) : Nat :=
  [premeditation, complicity, graveDamage, accum, recid, refusesPlan].countP id

/-! ## Art. 26 — corrective measures -/

/-- Source: DLR 21/2013/M [corpo] art. 26 n.º 7 (vigor 1900-01-01). In one school year, the third ordem de saída
by the same teacher or the fifth by any teacher sends the case to the conselho escolar (1.º ciclo) or the
conselho de turma disciplinar. -/
def ordemSaidaReview (sameTeacherCount totalCount : Nat) : Bool :=
  decide (sameTeacherCount ≥ 3) || decide (totalCount ≥ 5)

/-- Source: DLR 21/2013/M [corpo] art. 26 n.º 10 (vigor 1900-01-01). The measures d) and e) of n.º 2 cannot last
longer than one school year (durations in school days, `schoolYearDays` a parameter). -/
def correctiveDurationOk (m : Corrective) (days schoolYearDays : Nat) : Bool :=
  match m with
  | .inibicaoAtividades | .condicionamentoAcesso => decide (days ≤ schoolYearDays)
  | _ => true

/-- Source: DLR 21/2013/M [corpo] art. 26 n.º 8 (vigor 1900-01-01). Applying c)–f) requires hearing the class
director / class teacher (and tutor or multidisciplinary team where they exist). -/
def correctiveHearingOk (m : Corrective) (classDirectorHeard tutorHeardOrNone : Bool) : Bool :=
  match correctiveAuthority false m with
  | .diretorEscola => classDirectorHeard && tutorHeardOrNone
  | _ => true

/-! ## Arts. 30, 34 — procedure timeline -/

/-- Business-day indices of the steps of an art. 30 procedure. -/
structure Timeline where
  knowledge : Nat
  instauration : Nat
  instructorNotified : Nat
  instructionEnd : Nat
  report : Nat
  /-- sent to the Direção Regional de Educação (transfer / expulsion proposals) -/
  sentToDRE : Nat
  decision : Nat

/-- Source: DLR 21/2013/M [corpo] art. 30 n.os 2, 4, 5, 9, 10 (vigor 1900-01-01). Deadlines: instauration within
2 dias úteis of knowledge; the instructor notified the same day; instruction within 6 dias úteis of that
notification; report within 3 dias úteis; a transfer / expulsion proposal sent to the DRE within 2 dias úteis. -/
def art30OnTime (t : Timeline) (toDRE : Bool) : Bool :=
  decide (t.knowledge ≤ t.instauration) && decide (t.instauration ≤ t.knowledge + 2) &&
  decide (t.instructorNotified = t.instauration) &&
  decide (t.instructorNotified ≤ t.instructionEnd) && decide (t.instructionEnd ≤ t.instructorNotified + 6) &&
  decide (t.instructionEnd ≤ t.report) && decide (t.report ≤ t.instructionEnd + 3) &&
  (!toDRE || (decide (t.report ≤ t.sentToDRE) && decide (t.sentToDRE ≤ t.report + 2)))

/-- Source: DLR 21/2013/M [corpo] art. 34 n.os 1, 4 (vigor 1900-01-01). Final decision within 2 dias úteis of
receiving the report, or 5 dias úteis from reception at the DRE for transfer / expulsion. -/
def art34OnTime (t : Timeline) (toDRE : Bool) : Bool :=
  if toDRE then decide (t.sentToDRE ≤ t.decision) && decide (t.decision ≤ t.sentToDRE + 5)
  else decide (t.report ≤ t.decision) && decide (t.decision ≤ t.report + 2)

/-- Source: DLR 21/2013/M [corpo] art. 30 n.º 6 (vigor 1900-01-01). Oral hearing: convened at least 1 dia útil
ahead; non-appearance does not postpone it, except one postponement when a justification is presented by the time
set (more only in exceptional reasoned cases). -/
def hearingPostponed (justifiedBeforeHearing alreadyPostponed exceptional : Bool) : Bool :=
  (justifiedBeforeHearing && !alreadyPostponed) || exceptional

/-- Source: DLR 21/2013/M [corpo] art. 30 n.º 6 (vigor 1900-01-01). Minimum notice for the oral hearing. -/
def hearingNoticeOk (convenedDay hearingDay : Nat) : Bool := decide (convenedDay + 1 ≤ hearingDay)

/-- Source: DLR 21/2013/M [corpo] art. 30 n.os 2, 3 (vigor 1900-01-01). The instauration is notified to the
parents of a minor, to the pupil directly when of age. -/
def instaurationNotifiedTo (minor : Bool) : Submitter := if minor then .pais else .aluno

/-! ## Art. 31 — acknowledgement of the facts -/

/-- Source: DLR 21/2013/M [corpo] art. 31 n.º 1 (vigor 1900-01-01). The instruction may be replaced by the
pupil's acknowledgement: pupil over 12, at the pupil's request, in a hearing within the 2 dias úteis after the
instructor's appointment and never before 24 hours after the expected time of the facts. -/
def acknowledgementAllowed (age : Nat) (requested : Bool) (appointmentDay hearingDay hoursSinceFacts : Nat) : Bool :=
  decide (age > 12) && requested && decide (appointmentDay < hearingDay) &&
  decide (hearingDay ≤ appointmentDay + 2) && decide (hoursSinceFacts ≥ 24)

/-- Source: DLR 21/2013/M [corpo] art. 31 n.os 3, 6 (vigor 1900-01-01). The facts are validly acknowledged only
when all those present sign the auto, the pupil first; the absence of a duly convened encarregado does not prevent
the hearing. -/
def acknowledgementValid (allPresentSigned pupilSignedFirst : Bool) : Bool := allPresentSigned && pupilSignedFirst

/-! ## Art. 32 — preventive suspension -/

/-- Source: DLR 21/2013/M [corpo] art. 32 n.º 1 (vigor 1900-01-01). Grounds: seriously disruptive presence,
need for peace and quiet at school, or presence harming the instruction (any one). -/
def preventiveGrounds (disruptive publicPeace harmsInstruction : Bool) : Bool :=
  disruptive || publicPeace || harmsInstruction

/-- Source: DLR 21/2013/M [corpo] art. 32 n.º 2 (vigor 1900-01-01). Preventive suspension never exceeds 10 dias
úteis (even when extended up to the decision). -/
def preventiveDaysOk (days : Nat) : Bool := decide (days ≤ 10)

/-- Source: DLR 21/2013/M [corpo] art. 32 n.º 4 (vigor 1900-01-01). Preventive days served are deducted from the
art. 28 n.º 2 c) suspension only. -/
def creditedPreventiveDays (applied : Sanction) (preventive measureDays : Nat) : Nat :=
  if applied = .suspLonga then min preventive measureDays else 0

/-- Days out of school: preventive days plus the part of the sanction still to serve (art. 32 n.º 4). -/
def daysOutOfSchool (applied : Sanction) (preventive measureDays : Nat) : Nat :=
  preventive + (measureDays - creditedPreventiveDays applied preventive measureDays)

/-! ## Art. 33 — conselho de turma disciplinar -/

/-- Source: DLR 21/2013/M [corpo] art. 33 n.º 1 (vigor 1900-01-01). When convened, the council meets within
2 dias úteis. -/
def councilMeetsInTime (convenedDay meetingDay : Nat) : Bool := decide (meetingDay ≤ convenedDay + 2)

/-- Source: DLR 21/2013/M [corpo] art. 33 n.os 3, 4 (vigor 1900-01-01). Opinion by nominal vote and absolute
majority of those present, one vote each, the chair (class director) deciding a tie. -/
def councilOpinion (votesFor votesAgainst : Nat) (chairFor : Bool) : Bool :=
  if votesFor > votesAgainst then true
  else if votesFor = votesAgainst then chairFor
  else false

/-- Source: DLR 21/2013/M [corpo] art. 33 n.os 5, 6 (vigor 1900-01-01). A member may sit unless an interested
party under the CPA; absent pupil delegates or parents' representative, duly convened, do not stop the meeting. -/
def mayParticipate (interestedParty : Bool) : Bool := !interestedParty

/-! ## Art. 34 — decision, suspension of execution, notification -/

/-- Source: DLR 21/2013/M [corpo] art. 34 n.º 3 (vigor 1900-01-01). Execution may be suspended for 1 to 6 months,
except for transfer and expulsion. -/
def executionSuspensionOk (s : Sanction) (months : Nat) : Bool :=
  match s with
  | .transferencia | .expulsao => false
  | _ => decide (1 ≤ months) && decide (months ≤ 6)

/-- Source: DLR 21/2013/M [corpo] art. 34 n.º 3 (vigor 1900-01-01). The suspension of execution ends as soon as
another sanction is applied during it. -/
def suspensionContinues (anotherSanctionApplied : Bool) : Bool := !anotherSanctionApplied

/-- Source: DLR 21/2013/M [corpo] art. 34 n.º 6 (vigor 1900-01-01). Personal notification: to the pupil on the
next dia útil; to the parents of a minor within the 2 following dias úteis (else registered letter, n.º 7). -/
def decisionNotifiedInTime (minor : Bool) (decisionDay notifiedDay : Nat) : Bool :=
  decide (decisionDay < notifiedDay) && decide (notifiedDay ≤ decisionDay + (if minor then 2 else 1))

/-- Source: DLR 21/2013/M [corpo] art. 34 n.º 8 (vigor 1900-01-01). For a minor, a sanction equal to or above a
suspension of more than 5 dias úteis, whose execution was not suspended, is reported to the CPCJ. -/
def art34ReportCPCJ (minor : Bool) (s : Sanction) (days : Nat) (executionSuspended : Bool) : Bool :=
  minor && !executionSuspended &&
    (match s with
     | .suspLonga => decide (days > 5)
     | .transferencia | .expulsao => true
     | _ => false)

/-! ## Art. 37 — prescription -/

/-- Source: DLR 21/2013/M [corpo] art. 37 (vigor 1900-01-01). The procedure is time-barred once 12
months have passed since the infraction or 30 days since the competent entity learned of it,
unless it was instaurated before (instauration suspends the period). `asOf` is the date checked
(the instauration date if there is one).

Source: DL 47344/1966 [anexo] arts. 279 b) and c) and 296 (vigor 1900-01-01). The day of the event
does not count, and the last day belongs to the period. -/
def prescribed (infraction knowledge asOf : Date) (instauratedBefore : Bool) : Bool :=
  !instauratedBefore &&
    (decide (plusOneYear infraction < asOf) || decide (knowledge.toDays + 30 < asOf.toDays))

/-- The 30 days from 1 October 2024 end on the 31st; the twelve months from 10 March 2024, on 10
March 2025. -/
example :
    prescribed ⟨2024, 9, 20⟩ ⟨2024, 10, 1⟩ ⟨2024, 10, 31⟩ false = false ∧
    prescribed ⟨2024, 9, 20⟩ ⟨2024, 10, 1⟩ ⟨2024, 11, 1⟩ false = true ∧
    prescribed ⟨2024, 3, 10⟩ ⟨2025, 3, 1⟩ ⟨2025, 3, 10⟩ false = false ∧
    prescribed ⟨2024, 3, 10⟩ ⟨2025, 3, 1⟩ ⟨2025, 3, 11⟩ false = true := by
  decide

/-! ## Art. 38 — appeal -/

/-- Kind of school, for art. 38 n.º 1. -/
inductive School where
  | ciclo1 | outras
  deriving DecidableEq, Repr

inductive AppealBody where
  | conselhoComunidadeEducativa | conselhoEscolar | secretarioRegional
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 38 n.º 1 (vigor 1900-01-01). Appeal body: the Secretário Regional for
measures of the diretor regional; otherwise the conselho escolar in 1.º ciclo schools and the conselho da comunidade
educativa in the other schools. -/
def appealBody (school : School) (author : Authority) : AppealBody :=
  match author with
  | .diretorRegional => .secretarioRegional
  | _ => match school with
    | .ciclo1 => .conselhoEscolar
    | .outras => .conselhoComunidadeEducativa

/-- Source: DLR 21/2013/M [corpo] art. 38 n.º 1 (vigor 1900-01-01). Appeal lodged within 5 dias úteis. -/
def appealInTime (decisionDay appealDay : Nat) : Bool := decide (appealDay ≤ decisionDay + 5)

/-- A measure under appeal. -/
inductive Measure where
  | corr (m : Corrective)
  | sanc (s : Sanction)
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 38 n.º 2 (vigor 1900-01-01). Suspensive effect only for corrective
measures c)–f) and sanctions b)–e). -/
def appealSuspensive : Measure → Bool
  | .corr .advertencia | .corr .ordemSaida => false
  | .sanc .repreensao => false
  | _ => true

/-- Source: DLR 21/2013/M [corpo] art. 38 n.os 5, 6 (vigor 1900-01-01). Council decision within 15 dias úteis;
the Secretário's order sent to the school within 5 dias úteis. -/
def appealDecidedInTime (body : AppealBody) (lodgedDay decidedDay : Nat) : Bool :=
  match body with
  | .secretarioRegional => true
  | _ => decide (decidedDay ≤ lodgedDay + 15)

def secretarioOrderSentInTime (orderDay sentDay : Nat) : Bool := decide (sentDay ≤ orderDay + 5)

/-! ## Art. 39 — change of class of the aggressor -/

/-- Source: DLR 21/2013/M [corpo] art. 39 n.º 1 (vigor 1900-01-01). A teacher or pupil of the class who suffered
moral or physical aggression may ask for the aggressor's transfer to another class when the aggressor was
effectively given a school suspension of more than 8 dias úteis and the return may cause grave constraint. -/
def classTransferRequestable (offendedInClass aggression : Bool) (s : Sanction) (days : Nat)
    (effectivelyApplied graveConstraint : Bool) : Bool :=
  offendedInClass && aggression && effectivelyApplied && graveConstraint && validDays s days &&
    (match s with
     | .suspCurta | .suspLonga => decide (days > 8)
     | _ => false)

/-- Source: DLR 21/2013/M [corpo] art. 39 n.os 2, 3 (vigor 1900-01-01). Decision within 5 dias úteis; refusal is
lawful only for lack of another class or grave harm to the aggressor's schooling. -/
def refusalLawful (noOtherClass graveHarmToAggressor : Bool) : Bool := noOtherClass || graveHarmToAggressor

def classTransferDecidedInTime (requestDay decisionDay : Nat) : Bool := decide (decisionDay ≤ requestDay + 5)

/-! ## Art. 40 — possible crime -/

/-- Readings of "maior de 12 anos". -/
inductive AgeReading where
  /-- literal: more than 12 completed years -/
  | strict
  /-- usual: having completed 12 -/
  | inclusive
  deriving DecidableEq, Repr

inductive CrimeReport where
  | ministerioPublico
  /-- CPCJ, or the Ministério Público where there is none -/
  | cpcjOuMP
  | none
  deriving DecidableEq, Repr

/-- Source: DLR 21/2013/M [corpo] art. 40 n.os 2, 3 (vigor 1900-01-01). Behaviour possibly qualifying as a crime:
by a pupil over 12 and under 16, reported to the Ministério Público (family court); under 12, to the CPCJ (or the
Ministério Público). -/
def crimeReport (r : AgeReading) (age : Nat) : CrimeReport :=
  let over12 := match r with | .strict => decide (age > 12) | .inclusive => decide (age ≥ 12)
  if over12 && decide (age < 16) then .ministerioPublico
  else if age < 12 then .cpcjOuMP
  else .none

/-! ## Theorems -/

/-- Art. 16 n.º 1 a): every illness length falls under exactly one evidence rule; doctor iff more than 5 dias
úteis. -/
theorem art16_evidence_total (n : Nat) : illnessEvidence n = .medico ↔ n > 5 := by
  unfold illnessEvidence
  by_cases h : n ≤ 5 <;> simp [h] <;> omega

/-- Art. 8 n.º 5: a repreensão registada alone never makes a pupil ineligible; a suspension does. -/
theorem art8_repreensao_does_not_bar (y : Nat) :
    ineligibleRepresentative y [⟨y, some .repreensao, false⟩] = false ∧
    ineligibleRepresentative y [⟨y, some .suspCurta, false⟩] = true := by
  simp [ineligibleRepresentative, inLastTwoYears, Sanction.rank]

/-- Art. 18: the half-limit convocation is always due when there is an excess (the summons cannot be skipped by
jumping past the limit). -/
theorem art18_excess_implies_convocation (c : Course) (u j : Nat) (h : excessAbsences c u j = true) :
    halfLimitConvocation c u j = true := by
  simp only [excessAbsences, halfLimitConvocation, decide_eq_true_eq] at *
  omega

/-- Art. 20 n.os 1, 10: every pupil with excess absences falls under exactly one of the two regimes by age. -/
theorem art20_age_partition (age : Nat) :
    (recoveryAvailable age true false = true) ≠ (internalRegulationMeasures age true = true) := by
  simp [recoveryAvailable, internalRegulationMeasures]
  omega

/-- Art. 26 competence + art. 38 n.º 2: no measure a teacher can apply has suspensive effect on appeal. -/
theorem art38_teacher_measures_not_suspensive (inClass : Bool) (m : Corrective)
    (h : correctiveAuthority inClass m = .docente) : appealSuspensive (.corr m) = false := by
  cases m <;> cases inClass <;> simp [correctiveAuthority] at h <;> rfl

/-- Art. 30 + art. 34: any procedure that keeps every deadline is decided within 13 dias úteis of knowledge by
the school head, or 18 when the DRE decides. -/
theorem art30_34_max_duration (t : Timeline) (dre : Bool)
    (h1 : art30OnTime t dre = true) (h2 : art34OnTime t dre = true) :
    t.decision ≤ t.knowledge + (if dre then 18 else 13) := by
  cases dre <;> simp [art30OnTime, art34OnTime] at h1 h2 <;> simp <;> omega

/-- Finding that depends on the reading: if art. 32 n.º 4 credits only the art. 28 n.º 2 c)
suspension and an art. 30 procedure can end in b), then with p ≥ 4 preventive days the lighter
suspension "até 3 dias úteis" keeps the pupil out of school longer than the minimum 4-day suspension
of c). If the deduction covers b) too, or the procedure cannot end in b), there is no defect. -/
theorem art32_lighter_measure_more_days_out (p d : Nat) (hp : 4 ≤ p) (hp' : p ≤ 10) (hd : 1 ≤ d) (hd3 : d ≤ 3) :
    daysOutOfSchool .suspLonga p 4 < daysOutOfSchool .suspCurta p d ∧
    preventiveDaysOk p = true ∧ validDays .suspCurta d = true ∧ validDays .suspLonga 4 = true := by
  simp [daysOutOfSchool, creditedPreventiveDays, preventiveDaysOk, validDays]
  omega

/-- Art. 32 n.º 2 vs art. 28 n.º 2 c): the preventive cap (10) is below the c) maximum (12), so under a 12-day
c) suspension every preventive day is credited and none is left over as justified absence. -/
theorem art32_fully_credited_under_max (p : Nat) (hp : preventiveDaysOk p = true) :
    creditedPreventiveDays .suspLonga p 12 = p ∧ justifiedPreventiveDays (some .suspLonga) p 12 = 0 := by
  simp [preventiveDaysOk, creditedPreventiveDays, justifiedPreventiveDays] at *
  omega

/-- Art. 33: with an absolute majority of votes the chair's casting vote is irrelevant. -/
theorem art33_casting_only_on_tie (f a : Nat) (h : f ≠ a) (c : Bool) :
    councilOpinion f a c = councilOpinion f a (!c) := by
  unfold councilOpinion
  by_cases h1 : f > a <;> simp [h1, h]

/-- Art. 34 n.os 3, 8: transfer or expulsion of a minor is always reported to the CPCJ, since its execution cannot
be suspended. -/
theorem art34_transfer_expulsion_always_reported (s : Sanction) (hs : s = .transferencia ∨ s = .expulsao)
    (months days : Nat) :
    executionSuspensionOk s months = false ∧ art34ReportCPCJ true s days false = true := by
  rcases hs with rfl | rfl <;> simp [executionSuspensionOk, art34ReportCPCJ]

/-- Art. 39 + art. 28 n.º 2: only a c) suspension of 9 to 12 dias úteis opens the request. -/
theorem art39_needs_long_suspension (o a e g : Bool) (s : Sanction) (d : Nat)
    (h : classTransferRequestable o a s d e g = true) : s = .suspLonga ∧ 9 ≤ d ∧ d ≤ 12 := by
  cases s <;> simp [classTransferRequestable, validDays] at h <;> simp <;> omega

/-- Art. 40 (note): under the literal reading a 12-year-old is reported to nobody. -/
theorem art40_gap_at_12_strict : crimeReport .strict 12 = .none := by decide

/-- Art. 40 (note): under the inclusive reading every pupil under 16 is covered. -/
theorem art40_no_gap_inclusive (age : Nat) (h : age < 16) : crimeReport .inclusive age ≠ .none := by
  unfold crimeReport
  by_cases h12 : age ≥ 12 <;> simp [h12, h] <;> omega

/-- Art. 25 n.º 5: recidivism is bounded by one year — an infraction on the anniversary of the end of the
previous measure is no longer recidivism. -/
theorem art25_anniversary_not_recidivism (d : Date) : recidivism d (plusOneYear d) = false := by
  unfold recidivism
  have : ¬ (plusOneYear d < plusOneYear d) := Nat.lt_irrefl _
  simp [this]

end Law.Acts.DLR_21_2013_M.P013
