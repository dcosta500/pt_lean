import Law.Common

/-!
# Lei n.º 9/2007 (orgânica do SG-SIRP, SIED e SIS) — batch 007

## Articles formalized
Context `corpo`: 29, 37, 41 (n.º 2, 4, 5), 45 (n.º 1, 2, 3, 6), 49 (n.º 1, 3, 5), 50 (n.º 1 to 6),
52 (n.º 1, 2, 4), 53 (n.º 1, 2, 5), 60 (n.º 1 to 7), 61 (n.º 1 to 7), 62 (n.º 1, 2), 63 (n.º 1, 3), 69, 71 n.º 4.
Nothing triaged.

## Modelling choices and readings
* Periods in years: same month and day N years later (last day of the month if that day does not exist); day
  arithmetic through `Date.toDays`. The statute does not say how periods are counted; this is a reading.
* Comissão de serviço (art. 41 n.º 4, 45 n.º 2, 60 n.º 5): three-year term from the start date; it renews automatically
  unless the competent entity or the person gives express notice "até 30 dias antes do seu termo", read as
  `notice.toDays + 30 ≤ term.toDays`. A late notice does not stop renewal. Early termination by "conveniência de
  serviço" (art. 41 n.º 5, 60 n.º 6, 49 n.º 3) is always open, with no notice and no indemnity.
* Art. 49 n.º 5: (a) "antes de decorridos cinco anos" = cessation strictly before the fifth anniversary; (b) "período
  superior a cinco anos" = cessation strictly after it. "Excepto pessoal dirigente" is read as excluding dirigentes
  from the option, who are then integrated in the origin category (the text is ambiguous on this point).
* Art. 50: the n.º 6 suspension/loss is read as acting on the right before it is acquired (accusation before the
  six-year mark). "Pena de prisão cujo limite máximo seja superior a três anos" = maximum > 36 months.
  N.º 2: the aptitude opinion is an input that by law has no effect on acquisition (theorem
  `art50_opinion_irrelevant`).
* Art. 52 n.º 2 a): moves inside one Autonomous Region (e.g. between islands) fall in none of the subsidy cases and get
  only the 8 days of leave; this is a literal reading, recorded as a note, not a finding.
* Art. 53 n.º 5: the 20 % ceiling uses `Rate` in milli-percent (20 % = 20000).
* Art. 60 n.º 1/2 require licenciatura AND experience; n.º 3/4 read "habilitados com licenciatura ou que possuam
  experiência" disjunctively, and the career-membership branch ("da carreira técnica superior ... ou de reconhecida
  idoneidade ...") as an alternative to the whole remaining list (reading).
* Art. 61 n.º 3: "desde que possuam a categoria de técnico-adjunto, nível 5 ... e, pelo menos, 18 anos de carreira" is
  read as qualifying only the curriculum branch. Equivalences ("ou equivalente") are Bool inputs.
* Art. 69 n.º 2 "punível com pena de repreensão ou multa" is a Bool input (the penalty scale is in the disciplinary
  statute, not here).

## Notes (not findings)
* Art. 41 n.º 4 says "os dirigentes referidos no número anterior", but n.º 3 names the directors of SIED and SIS; the
  intended reference is n.º 2 (data-centre directors). Read literally it gives SIED/SIS directors the same 3-year
  auto-renewing comissão that art. 60 n.º 5 already gives them, and data-centre directors (dirigentes of the services)
  are covered by art. 60 n.º 5 anyway; the rules coincide (`art41_rule_eq_art60_rule`), so the slip changes nothing.
* Art. 41 n.º 2 makes the data-centre director an intermediate 1st-grade dirigente appointed by the Prime Minister,
  while art. 60 n.º 3 gives other dirigentes to the Secretário-Geral; art. 41 is the special rule.
* Art. 61 n.º 3 curriculum path combined with the art. 62 n.º 1 b) age ceiling (40, not waived for non-dirigente
  posts): 18 years of career at age ≤ 40 means the career started at age ≤ 22 (`art61_62_career_start_bound`); with the
  21-year entry floor this leaves only entrants aged 21 or 22. Narrow, but not empty, so not reported as a finding.
* Art. 60 n.º 5/6: the entity's 30-day notice duty is practically idle, since n.º 6 lets it end the comissão at any
  time without notice; the notice window matters only for the person.

## Findings
* `art49_exactly_five_years_gap`: depends on the reading. Art. 49 n.º 5 integrates the official by
  a) if the comissão ends «antes de decorridos cinco anos» and by b) if it lasts «por período
  superior a cinco anos».
  - both limits are strict and the period is complete on the fifth anniversary: a comissão that ends
    on that day is under neither a) nor b), and the text does not say in which category the official
    is integrated;
  - the answer depends on how the last day is counted, and b) covers the five complete years: the
    official has the option of b). No defect. No theorem encodes this reading.

## Left out
Art. 41 n.º 1, 3, 6; 45 n.º 4, 5; 49 n.º 2, 4, 6, 7; 50 n.º 7, 8; 52 n.º 2 c), 3; 53 n.º 3, 4, 6; 60 n.º 8; 61 n.º 8, 9
(optional, "pode ser exigido"); 62 n.º 3, 4; 63 n.º 2 (discretionary dispensation, modelled only as a Bool);
71 n.º 1 to 3, 5, 6 (transitional, organisational).
-/

namespace Law.Acts.Lei_9_2007.P007

open Law

/-! ## Calendar helpers -/

/-- Same month and day `n` years later; if that day does not exist, the last day of that month. -/
def addYears (t : Date) (n : Nat) : Date :=
  ⟨t.y + n, t.m, min t.d (Date.daysInMonth (t.y + n) t.m)⟩

/-- `a` is strictly before `b`. -/
def before (a b : Date) : Bool := decide (a.toDays < b.toDays)

/-- `a` is on or after `b`. -/
def onOrAfter (a b : Date) : Bool := decide (b.toDays ≤ a.toDays)

/-! ## Arts. 29 and 37 — dirigente categories of SIED and SIS -/

inductive Service | sied | sis | comum
  deriving DecidableEq, Repr

inductive DirCategory | director | directorAdjunto | directorDepartamento | directorArea
  deriving DecidableEq, Repr

inductive DirLevel | superior | intermedia
  deriving DecidableEq, Repr

/-- Level and grade of a dirigente category. -/
structure DirGrade where
  level : DirLevel
  grade : Nat
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 29 (vigor 1900-01-01). SIED dirigente categories and their level/grade. -/
def art29_siedGrade : DirCategory → DirGrade
  | .director => ⟨.superior, 1⟩
  | .directorAdjunto => ⟨.superior, 2⟩
  | .directorDepartamento => ⟨.intermedia, 1⟩
  | .directorArea => ⟨.intermedia, 2⟩

/-- Source: Lei 9/2007 [corpo] art. 37 (vigor 1900-01-01). SIS dirigente categories and their level/grade. -/
def art37_sisGrade : DirCategory → DirGrade
  | .director => ⟨.superior, 1⟩
  | .directorAdjunto => ⟨.superior, 2⟩
  | .directorDepartamento => ⟨.intermedia, 1⟩
  | .directorArea => ⟨.intermedia, 2⟩

/-- SIED and SIS have the same dirigente structure. -/
theorem art29_eq_art37 (c : DirCategory) : art29_siedGrade c = art37_sisGrade c := by
  cases c <;> rfl

/-- Each category has its own grade (the map is injective). -/
theorem art29_injective (a b : DirCategory) (h : art29_siedGrade a = art29_siedGrade b) : a = b := by
  cases a <;> cases b <;> first | rfl | (simp [art29_siedGrade] at h)

/-! ## Comissão de serviço: shared three-year auto-renewal rule -/

/-- Term of a three-year comissão started on `start`. -/
def comissaoTerm (start : Date) : Date := addYears start 3

/-- Express notice is timely if given at least 30 days before the term. -/
def noticeTimely (term notice : Date) : Bool := decide (notice.toDays + 30 ≤ term.toDays)

/-- Shared rule: renewal at the term unless timely express notice (by entity or person). -/
def renewsAtTerm (start : Date) (notice : Option Date) : Bool :=
  match notice with
  | none => true
  | some n => !noticeTimely (comissaoTerm start) n

/-- Source: Lei 9/2007 [corpo] art. 41 n.º 4 (vigor 1900-01-01). Comissão of the data-centre directors: three years,
auto-renewed unless express notice at least 30 days before the term; no indemnity. -/
def art41_renews (start : Date) (notice : Option Date) : Bool := renewsAtTerm start notice

/-- Source: Lei 9/2007 [corpo] art. 45 n.º 2 (vigor 1900-01-01). Staff comissões: three years, auto-renewed unless
express notice at least 30 days before the term; no indemnity. -/
def art45_renews (start : Date) (notice : Option Date) : Bool := renewsAtTerm start notice

/-- Source: Lei 9/2007 [corpo] art. 60 n.º 5 (vigor 2014-09-12). Dirigente comissões: three years, auto-renewed unless
express notice at least 30 days before the term; no indemnity. -/
def art60_renews (start : Date) (notice : Option Date) : Bool := renewsAtTerm start notice

/-- Outcome of an early termination by "conveniência de serviço". -/
structure EarlyEnd where
  allowed : Bool
  noticeRequired : Bool
  indemnity : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 41 n.º 5 (vigor 1900-01-01). Data-centre comissões may end at any time for
service convenience, without notice or indemnity. -/
def art41_earlyEnd (convenience : Bool) : EarlyEnd := ⟨convenience, false, false⟩

/-- Source: Lei 9/2007 [corpo] art. 60 n.º 6 (vigor 2014-09-12). Dirigente comissões may end at any time for service
convenience, without notice or indemnity. -/
def art60_earlyEnd (convenience : Bool) : EarlyEnd := ⟨convenience, false, false⟩

/-- The art. 41 n.º 4 rule (whichever paragraph it refers to) is the art. 60 n.º 5 rule. -/
theorem art41_rule_eq_art60_rule (s : Date) (n : Option Date) : art41_renews s n = art60_renews s n := rfl

/-- No notice at all: always renewed. -/
theorem renews_without_notice (s : Date) : art60_renews s none = true := rfl

/-- A notice given less than 30 days before the term does not stop renewal. -/
theorem late_notice_renews (s n : Date) (h : (comissaoTerm s).toDays < n.toDays + 30) :
    art60_renews s (some n) = true := by
  simp [art60_renews, renewsAtTerm, noticeTimely]
  omega

/-! ## Art. 41 n.º 2 — data-centre director -/

inductive Authority | primeMinister | secretarioGeral
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 41 n.º 2 (vigor 1900-01-01). Data-centre director: intermediate dirigente of
1st grade, appointed and dismissed by the Prime Minister on proposal of the Secretário-Geral. -/
def art41_dataCentreDirector : DirGrade × Authority := (⟨.intermedia, 1⟩, .primeMinister)

/-- Same grade as a director de departamento. -/
theorem art41_grade_eq_departamento : art41_dataCentreDirector.1 = art29_siedGrade .directorDepartamento := rfl

/-! ## Art. 45 — provision regime -/

inductive Background
  | publicServant | magistrate | diplomat | military | requisitionedPublicCompany | external
  deriving DecidableEq, Repr

inductive Regime | contrato | comissao
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 45 n.º 1 (vigor 1900-01-01). Posts are filled only by administrative contract,
or by comissão de serviço for public servants, magistrates, diplomats, military or staff requisitioned from public,
participated or concession companies. -/
def art45_regime : Background → Regime
  | .external => .contrato
  | _ => .comissao

/-- Source: Lei 9/2007 [corpo] art. 45 n.º 3 (vigor 1900-01-01). A public servant's appointment in comissão is made
by the Secretário-Geral after the consent of the top body of the origin service. -/
def art45_appointmentValid (bySecretarioGeral originConsent : Bool) : Bool := bySecretarioGeral && originConsent

/-- Source: Lei 9/2007 [corpo] art. 45 n.º 6 (vigor 1900-01-01). Contracts last two years and renew tacitly and
successively: end of the `k`-th period (k = 0 for the first). -/
def art45_contractPeriodEnd (start : Date) (k : Nat) : Date := addYears start (2 * (k + 1))

/-! ## Art. 49 — termination and reintegration -/

/-- Source: Lei 9/2007 [corpo] art. 49 n.º 1 (vigor 1900-01-01). The Secretário-Geral may end a comissão on proposal
of the SIED/SIS director, or rescind/alter a contract on the director's request, at any time for service
convenience. -/
def art49_terminationValid (bySecretarioGeral directorInitiative convenienceInvoked : Bool) : Bool :=
  bySecretarioGeral && directorInitiative && convenienceInvoked

/-- Source: Lei 9/2007 [corpo] art. 49 n.º 3 (vigor 1900-01-01). No notice in either case; no indemnity for a
comissão, indemnity "nos termos gerais" for a contract. -/
def art49_termination : Regime → EarlyEnd
  | .comissao => ⟨true, false, false⟩
  | .contrato => ⟨true, false, true⟩

inductive Integration | originCategory | choiceOriginOrEquivalent | notDetermined
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 49 n.º 5 (vigor 1900-01-01). Reintegration on end of comissão: before five years,
origin category; more than five years, option for the equivalent SIED/SIS category (not for dirigentes). -/
def art49_integration (start cessation : Date) (dirigente : Bool) : Integration :=
  if before cessation (addYears start 5) then .originCategory
  else if before (addYears start 5) cessation then
    (if dirigente then .originCategory else .choiceOriginOrEquivalent)
  else .notDetermined

/-- Finding that depends on the reading: if both limits are strict, a comissão ending exactly on its
fifth anniversary is covered by neither alínea. No defect if b) covers the five complete years. -/
theorem art49_exactly_five_years_gap (start : Date) (dirigente : Bool) :
    art49_integration start (addYears start 5) dirigente = .notDetermined := by
  simp [art49_integration, before]

/-- With both limits strict, the gap is only that day: any other cessation date gets a determined
outcome. -/
theorem art49_gap_only_on_anniversary (start c : Date) (d : Bool)
    (h : c.toDays ≠ (addYears start 5).toDays) : art49_integration start c d ≠ .notDetermined := by
  unfold art49_integration before
  by_cases h1 : c.toDays < (addYears start 5).toDays
  · simp [h1]
  · have h2 : (addYears start 5).toDays < c.toDays := by omega
    cases d <;> simp [h1, h2]

/-! ## Art. 50 — acquisition of a permanent link to the State -/

inductive Accusation | none | pending | convicted | acquitted
  deriving DecidableEq, Repr

structure Art50Case where
  start : Date
  today : Date
  uninterrupted : Bool
  /-- left to exercise the profession at another entity, public or private -/
  leftForOtherEntity : Bool
  intentionalCrime : Bool
  maxPrisonMonths : Nat
  /-- definitive accusation brought before the six years were completed, and its outcome -/
  accusation : Accusation
  /-- n.º 2 opinion on aptitude and suitability -/
  aptitudeOpinionGiven : Bool
  deriving Repr

inductive VinculoStatus | notYet | acquired | suspended | lost | excluded
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 50 n.º 6 (vigor 2014-09-12). Crimes that suspend the right: intentional, with
maximum prison penalty above three years. -/
def art50_qualifyingCrime (c : Art50Case) : Bool := c.intentionalCrime && decide (36 < c.maxPrisonMonths)

/-- Source: Lei 9/2007 [corpo] art. 50 n.º 1 (vigor 2014-09-12). Six uninterrupted years give a permanent link to the
State automatically, unless the person left to work elsewhere.
Source: Lei 9/2007 [corpo] art. 50 n.º 2 (vigor 2014-09-12). The missing aptitude opinion does not block it.
Source: Lei 9/2007 [corpo] art. 50 n.º 6 (vigor 2014-09-12). Definitive accusation suspends; final conviction ends
the right. -/
def art50_status (c : Art50Case) : VinculoStatus :=
  if art50_qualifyingCrime c && c.accusation == .convicted then .lost
  else if art50_qualifyingCrime c && c.accusation == .pending then .suspended
  else if c.leftForOtherEntity then .excluded
  else if c.uninterrupted && onOrAfter c.today (addYears c.start 6) then .acquired
  else .notYet

/-- N.º 2: the aptitude opinion never changes the outcome. -/
theorem art50_opinion_irrelevant (c : Art50Case) (b : Bool) :
    art50_status { c with aptitudeOpinionGiven := b } = art50_status c := rfl

/-- Acquisition needs six completed uninterrupted years. -/
theorem art50_acquired_needs_six_years (c : Art50Case) (h : art50_status c = .acquired) :
    c.uninterrupted = true ∧ (addYears c.start 6).toDays ≤ c.today.toDays := by
  unfold art50_status onOrAfter at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  split at h <;> try contradiction
  split at h
  · rename_i hh
    simp at hh
    exact hh
  · contradiction

/-- A crime with a three-year maximum exactly does not suspend the right. -/
theorem art50_three_years_max_no_suspension (c : Art50Case) (h : c.maxPrisonMonths = 36) :
    art50_qualifyingCrime c = false := by
  simp [art50_qualifyingCrime, h]

inductive ExitEvent | dirigenteComissaoEnds | removedForConvenience | voluntaryExit
  deriving DecidableEq, Repr

inductive Destination
  | serviceCareerByServiceTime | sgPcmEquivalentCategory | noSpecialRule
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 50 n.º 4 (vigor 2014-09-12). After acquisition, end of a dirigente comissão:
integration in the career of the service by service time.
Source: Lei 9/2007 [corpo] art. 50 n.º 5 (vigor 2014-09-12). After acquisition, removal under art. 49 n.º 1 or
voluntary exit: integration in the SG-PCM staff map in the equivalent category and escalão. -/
def art50_destination (acquired : Bool) : ExitEvent → Destination
  | .dirigenteComissaoEnds => if acquired then .serviceCareerByServiceTime else .noSpecialRule
  | .removedForConvenience => if acquired then .sgPcmEquivalentCategory else .noSpecialRule
  | .voluntaryExit => if acquired then .sgPcmEquivalentCategory else .noSpecialRule

inductive StaffUnit | agentSied | agentSis | agentComum | directorSiedOrSis
  deriving DecidableEq, Repr

inductive OpinionAuthority | directorSied | directorSis | secretarioGeral
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 50 n.º 2 (vigor 2014-09-12). Who gives the aptitude opinion.
Source: Lei 9/2007 [corpo] art. 50 n.º 3 (vigor 2014-09-12). For the SIED and SIS directors, the Secretário-Geral. -/
def art50_opinionAuthority : StaffUnit → OpinionAuthority
  | .agentSied => .directorSied
  | .agentSis => .directorSis
  | .agentComum => .secretarioGeral
  | .directorSiedOrSis => .secretarioGeral

/-! ## Art. 52 — residence and relocation -/

/-- Source: Lei 9/2007 [corpo] art. 52 n.º 1 (vigor 1900-01-01). Residence within 50 km of the workplace, or elsewhere
with the Secretário-Geral's authorization and no loss of permanent availability. -/
def art52_residenceOk (distanceKm : Nat) (authorized permanentAvailability : Bool) : Bool :=
  decide (distanceKm ≤ 50) || (authorized && permanentAvailability)

inductive Move
  | withinContinent (kmFromSeat : Nat)
  | continentToRegion
  | betweenRegions
  | regionToContinent
  | withinRegion
  | abroad
  deriving DecidableEq, Repr

/-- Leave days for installation and subsidy in days of ajudas de custo. -/
structure Relocation where
  leaveDays : Nat
  subsidyDays : Nat
  complementAllowed : Bool
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 52 n.º 2 a) b) (vigor 1900-01-01). Relocation for service needs: national 8 days'
leave plus 30 days of allowance (continent, > 50 km) or 60 days (continent/Regions); abroad 15 days plus 90 days.
Source: Lei 9/2007 [corpo] art. 52 n.º 4 (vigor 1900-01-01). A capped complement may be set only for moves abroad. -/
def art52_relocation : Move → Relocation
  | .withinContinent km => ⟨8, if 50 < km then 30 else 0, false⟩
  | .continentToRegion => ⟨8, 60, false⟩
  | .betweenRegions => ⟨8, 60, false⟩
  | .regionToContinent => ⟨8, 60, false⟩
  | .withinRegion => ⟨8, 0, false⟩
  | .abroad => ⟨15, 90, true⟩

/-- Cliff at 50 km: nothing at 50 km, 30 days' allowance at 51 km. -/
theorem art52_cliff_50km :
    (art52_relocation (.withinContinent 50)).subsidyDays = 0 ∧
    (art52_relocation (.withinContinent 51)).subsidyDays = 30 := by decide

/-- The subsidy is largest abroad. -/
theorem art52_abroad_max (m : Move) : (art52_relocation m).subsidyDays ≤ 90 := by
  cases m <;> simp [art52_relocation] <;> split <;> omega

/-! ## Art. 53 — remuneration -/

/-- Source: Lei 9/2007 [corpo] art. 53 n.º 1 (vigor 2024-01-01). Pay starts with the start of functions.
Source: Lei 9/2007 [corpo] art. 53 n.º 2 (vigor 2024-01-01). Or with the start of a preceding training/stage. -/
def art53_payStart (functionsStart : Date) (stageStart : Option Date) : Date :=
  match stageStart with
  | some s => s
  | none => functionsStart

/-- Source: Lei 9/2007 [corpo] art. 53 n.º 5 (vigor 2024-01-01). Representation allowance only for directors and
deputy directors of SIED/SIS, at most 20 % of base pay. -/
def art53_allowanceValid (cat : DirCategory) (service : Service) (base allowance : Cents) : Bool :=
  (cat == .director || cat == .directorAdjunto) && (service == .sied || service == .sis) &&
    decide (0 ≤ allowance) && decide (allowance * 100000 ≤ scaled base 20000)

theorem art53_allowance_bound (c : DirCategory) (s : Service) (b a : Cents)
    (h : art53_allowanceValid c s b a = true) : a * 5 ≤ b := by
  simp [art53_allowanceValid, scaled] at h
  unfold Cents at *
  omega

/-! ## Art. 60 — dirigentes: appointment, requirements, rotation -/

inductive Post | director | directorAdjunto | otherDirigente
  deriving DecidableEq, Repr

inductive Proposal | none | hearingOfSecretarioGeral | proposalOfDirector | proposalOfDirectors
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 60 n.º 1 to 4 (vigor 2014-09-12). Appointing authority and required
proposal/hearing for each dirigente post. -/
def art60_appointment : Service → Post → Authority × Proposal
  | .comum, _ => (.secretarioGeral, .none)
  | _, .director => (.primeMinister, .hearingOfSecretarioGeral)
  | _, .directorAdjunto => (.secretarioGeral, .proposalOfDirector)
  | _, .otherDirigente => (.secretarioGeral, .proposalOfDirectors)

structure Candidate where
  suitability : Bool       -- reconhecida idoneidade (cívica)
  competence : Bool        -- elevada competência profissional
  licenciatura : Bool
  experience : Bool        -- experiência válida
  civilPoliticalRights : Bool
  profileGuarantees : Bool -- independência, imparcialidade, discrição
  specialRequirements : Bool
  inSeniorCareer : Bool    -- carreira técnica superior (de informações / de apoio)
  deriving Repr

/-- Source: Lei 9/2007 [corpo] art. 60 n.º 1 to 4 (vigor 2014-09-12). Eligibility for a dirigente post. -/
def art60_eligible (s : Service) (p : Post) (c : Candidate) : Bool :=
  match s, p with
  | .comum, _ => c.inSeniorCareer || (c.suitability && c.competence && (c.licenciatura || c.experience))
  | _, .director => c.suitability && c.civilPoliticalRights && c.competence && c.licenciatura &&
      c.experience && c.profileGuarantees && c.specialRequirements
  | _, .directorAdjunto => c.suitability && c.competence && c.licenciatura && c.experience
  | _, .otherDirigente => c.inSeniorCareer || (c.suitability && c.competence && (c.licenciatura || c.experience))

/-- A SIED/SIS director must hold a licenciatura; a director de departamento/área need not. -/
theorem art60_licenciatura_director_only :
    (∀ c, art60_eligible .sis .director c = true → c.licenciatura = true) ∧
    (∃ c, art60_eligible .sis .otherDirigente c = true ∧ c.licenciatura = false) := by
  refine ⟨fun c h => ?_, ⟨⟨true, true, false, true, false, false, false, false⟩, rfl, rfl⟩⟩
  simp [art60_eligible] at h
  exact h.1.1.1.2

/-- Source: Lei 9/2007 [corpo] art. 60 n.º 7 (vigor 2014-09-12). After three years of continued functions in a
department or area, directors of department/area may be rotated by the Secretário-Geral. -/
def art60_rotationAllowed (cat : DirCategory) (since today : Date) : Bool :=
  (cat == .directorDepartamento || cat == .directorArea) && onOrAfter today (addYears since 3)

/-! ## Arts. 61 and 62 — recruitment -/

inductive Career | tecSupInformacoes | tecProfInformacoes | tecSupApoio | tecProfApoio | auxiliarOperario
  deriving DecidableEq, Repr

structure Applicant where
  age : Nat
  portuguese : Bool
  sirpIncapacity : Bool
  suitability : Bool
  competence : Bool
  experience : Bool
  licenciaturaAdequada : Bool
  ano12OrEquivalent : Bool
  cursoTecnologicoOrEquivalent : Bool
  escolaridadeObrigatoria : Bool
  curriculumAttested : Bool  -- currículo atestado por despacho do Secretário-Geral
  tecnicoAdjuntoN5 : Bool
  careerYears : Nat
  acceptsConditions : Bool   -- n.º 1 e) and f)
  assetsDeclaration : Bool   -- n.º 1 g)
  interestsRegister : Bool   -- n.º 1 h)
  deriving Repr

/-- Source: Lei 9/2007 [corpo] art. 61 n.º 1 (vigor 1900-01-01). Indispensable conditions for any post.
Source: Lei 9/2007 [corpo] art. 61 n.º 3 to 7 (vigor 1900-01-01). Academic qualifications per career. -/
def art61_qualified (k : Career) (a : Applicant) : Bool :=
  a.suitability && a.competence && a.experience &&
  match k with
  | .tecSupInformacoes => a.licenciaturaAdequada ||
      (a.curriculumAttested && a.tecnicoAdjuntoN5 && decide (18 ≤ a.careerYears))
  | .tecProfInformacoes => a.ano12OrEquivalent
  | .tecSupApoio => a.licenciaturaAdequada
  | .tecProfApoio => a.cursoTecnologicoOrEquivalent
  | .auxiliarOperario => a.escolaridadeObrigatoria

/-- Source: Lei 9/2007 [corpo] art. 62 n.º 1 (vigor 2014-09-12). Special selection requirements for any post.
Source: Lei 9/2007 [corpo] art. 62 n.º 2 (vigor 2014-09-12). The 21–40 age band does not apply to dirigente posts. -/
def art62_eligible (k : Career) (dirigentePost : Bool) (a : Applicant) : Bool :=
  a.portuguese &&
  (dirigentePost || decide (21 ≤ a.age ∧ a.age ≤ 40)) &&
  !a.sirpIncapacity &&
  art61_qualified k a &&
  a.acceptsConditions && a.assetsDeclaration && a.interestsRegister

/-- For non-dirigente posts an eligible applicant is aged 21 to 40 inclusive. -/
theorem art62_age_band (k : Career) (a : Applicant) (h : art62_eligible k false a = true) :
    21 ≤ a.age ∧ a.age ≤ 40 := by
  simp [art62_eligible] at h
  exact ⟨h.1.1.1.1.1.2.1, h.1.1.1.1.1.2.2⟩

/-- Curriculum path of art. 61 n.º 3 under the art. 62 age ceiling: the career began at age ≤ 22. -/
theorem art61_62_career_start_bound (a : Applicant)
    (h : art62_eligible .tecSupInformacoes false a = true) (hl : a.licenciaturaAdequada = false) :
    a.age - a.careerYears ≤ 22 := by
  simp [art62_eligible, art61_qualified, hl] at h
  omega

/-! ## Art. 63 — stage -/

inductive StageOutcome | approved | excludedOrFailed
  deriving DecidableEq, Repr

inductive StageResult | providedInEntryCategory | returnsToOriginPost | dispensed
  deriving DecidableEq, Repr

/-- Source: Lei 9/2007 [corpo] art. 63 n.º 1 (vigor 1900-01-01). One-year stage (unless dispensed under n.º 2):
approved trainees enter the entry category; excluded or failed ones return to origin if linked to the State, else are
dispensed, with no indemnity. -/
def art63_stage (outcome : StageOutcome) (linkedToState : Bool) : StageResult :=
  match outcome with
  | .approved => .providedInEntryCategory
  | .excludedOrFailed => if linkedToState then .returnsToOriginPost else .dispensed

/-- Source: Lei 9/2007 [corpo] art. 63 n.º 1 (vigor 1900-01-01). Stage length: one year from its start. -/
def art63_stageEnd (start : Date) : Date := addYears start 1

/-- Source: Lei 9/2007 [corpo] art. 63 n.º 3 (vigor 1900-01-01). Unjustified request to leave within two years of the
entry appointment: the person must reimburse the stage costs. -/
def art63_mustReimburse (provimento request : Date) (justified : Bool) : Bool :=
  !justified && before request (addYears provimento 2)

/-! ## Art. 69 — preventive suspension -/

/-- Source: Lei 9/2007 [corpo] art. 69 n.º 1 (vigor 1900-01-01). Suspension when presence is inconvenient, by the
Secretário-Geral on proposal of the instructor or the entity that opened the case.
Source: Lei 9/2007 [corpo] art. 69 n.º 2 (vigor 1900-01-01). Excluded if only repreensão or multa is applicable. -/
def art69_suspensionAllowed (inconvenient proposed bySecretarioGeral onlyReprimandOrFine : Bool) : Bool :=
  inconvenient && proposed && bySecretarioGeral && !onlyReprimandOrFine

/-- Source: Lei 9/2007 [corpo] art. 69 n.º 1 (vigor 1900-01-01). Duration: 90 days, extendable once by an equal period,
ending earlier at the decision of the case (days from the start). -/
def art69_suspensionDays (extended : Bool) (decisionAfterDays : Option Nat) : Nat :=
  let cap := if extended then 180 else 90
  match decisionAfterDays with
  | some d => min d cap
  | none => cap

theorem art69_max_180 (e : Bool) (d : Option Nat) : art69_suspensionDays e d ≤ 180 := by
  unfold art69_suspensionDays
  cases e <;> cases d <;> simp <;> omega

/-! ## Art. 71 n.º 4 — career option -/

/-- Source: Lei 9/2007 [corpo] art. 71 n.º 4 (vigor 1900-01-01). Senior and technical-professional intelligence staff
may opt for a career within one year of the entry into force of the careers diploma (an input date). -/
def art71_optionTimely (careersDiplomaInForce option : Date) : Bool :=
  onOrAfter option careersDiplomaInForce && onOrAfter (addYears careersDiplomaInForce 1) option

end Law.Acts.Lei_9_2007.P007
