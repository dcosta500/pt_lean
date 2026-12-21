import Law.Common

/-!
# DL n.º 185/81 (Estatuto da Carreira do Pessoal Docente do Ensino Superior Politécnico), batch 007

## Formalized (ctx `decreto`)
arts. 8, 9-A, 10, 10-B, 12, 12-A, 19, 23, 24-A, 29-B, 30, 34-A, 35, 35-A, 35-B, 35-C, 36, 36-A, 39, 40.

## Modelling choices and readings
* Contract and service durations are whole months (`Nat`): "um ano" = 12, "cinco anos" = 60, "quatro anos" = 48,
  "seis meses" = 6, "sexénio" = 72, "triénio" = 36. Day periods (90 days) use `Law.Date.toDays`.
* "Maioria dos membros em efectividade de funções": `members < 2 * votes`, the base being the members in office.
  "Maioria de dois terços": `2 * members ≤ 3 * votes`.
* "Há mais de cinco anos" (arts. 9-A n.º 3, 19) is strict: the 5th anniversary of the degree/title must fall strictly
  before the reference date (a 29 February start maps to a non-existent date; ignored).
* Art. 8 n.º 2: whether the invitee is a professor of a foreign HE institution or a researcher of a foreign/international
  scientific institution, and whether the functions fit the coordinator category, are `Bool` inputs. n.º 3: report
  "subscrito por dois professores" read as at least two signers. n.º 5 waives the report for university-career members;
  since the council's approval in n.º 3 is approval *of the report*, it is read as waived too (reading, not a finding).
  The salary floor of n.º 5 is expressed on salary amounts (the old "letra de vencimento" is a parameter).
* Arts. 9-A n.º 7 and 10 n.º 3 use different majorities for the cessation proposal (two thirds of the organ for
  coordenadores principais; majority of higher/equal-category members not in probation for coordenadores):
  `art9A_vs_art10_majorities_differ`. A deliberate stricter rule for the top category: note only.
  Neither article (nor 10-B for its n.º 1 decision) states a consequence of notifying the decision late, except 10-B
  n.º 4 (indemnity); `notifiedOnTime` only records the duty. Note.
* Art. 10-B: notice measured in whole months; indemnity = monthly base pay × months of notice missing (out of six), only
  if the relation ceases. The six supplementary months of n.º 2 are counted from the decision and are waivable.
* Art. 12 n.º 2 caps the DE/TI contracts of invited professors at 48 months but, unlike art. 12-A n.º 3 for invited
  assistants, does not forbid a new contract in those regimes (`art12_vs_art12A_new_contract`). Art. 12 n.º 1 subjects
  these contracts to "nos termos da lei" (general fixed-term rules), so this is a note, not a finding.
* Art. 12-A n.º 2: part-time ≥ 60 % (60000 m%) is restricted like DE/TI: `art12A_cliff_at_60`.
* Art. 23: quorum `2 * vogais ≤ 3 * present` and `present < 2 * externalPresent`; no abstentions (every present vogal
  votes); the president votes when from the area and has the casting vote on a tie (`juryApproves`).
* Art. 24-A: decision date ≤ application deadline + 90 consecutive days.
* Art. 29-B: "30 dias úteis" is an input count of working days (holidays not modelled); the concurso is null (n.º 3)
  unless all four channels are used with ≥ 30 working days of notice.
* Art. 30: shares checked on head counts: n.º 1 career ≥ 70 %, n.º 3 invited ≥ 20 %, n.º 4 coordenadores ≤ 50 % of
  career, n.º 5 principais ≤ 15 % of coordenadores. They are jointly satisfiable (`art30_feasible`) and force the career
  share into [70 %, 80 %] (`art30_career_at_most_80`). n.º 2 and n.º 6 ("progressivamente", "tendencialmente") make them
  targets, which is why `art30Compliant` is a check, not a validity condition.
* Art. 34-A: closed list of compatible remunerations, with the conditions of f), i) (beyond 35 h, ≤ 4 h/week, prior
  authorisation) and j) with n.º 4. The refund of n.º 2 is (DE pay − TI pay) × months received in breach. Art. 34-A i)
  (≤ 4 h) and art. 40 (accumulation ≤ 6 h under Lei 62/2007 art. 51 n.º 1) are separate regimes; not compared.
* Art. 35: n.º 2 (letra A) and n.º 4 (35 % / 15 % of the "letra de vencimento") use the old salary-letter table and the
  "assistentes" category; encoded as written, with the letter salary as a parameter. n.º 4: the subsidy starts on the
  first day of the month after the declaration. n.º 8: part-time pay is exact `Law.scaled` (10⁻⁵ cent).
* Art. 35-A: regulation compliance on the two decidable principles i) (≤ 3 years) and j) (≥ 4 positions); the others
  are `Bool` inputs. Art. 35-B n.º 1 states necessary conditions only.
* Art. 39: minutes after 20:00 weigh 1.5; exact in half-minutes (`2 * day + 3 * night`).
* Art. 36-A: "por período continuado igual ou superior a três anos" is read as qualifying both kinds of functions.

## Findings
* Art. 35-C n.os 2 and 4: depends on the reading. N.º 4 requires «a obrigatoriedade de alteração do
  posicionamento remuneratório» after six consecutive years of the top mention, n.º 2 caps the
  yearly spend on changes of position at a percentage of the payroll fixed by despacho, and n.º 3
  tells the institutions to budget «no limite fixado».
  - The cap covers the mandatory changes and may be fixed below their cost: honouring n.º 4 then
    breaches n.º 2 (`art35C_mandatory_vs_cap`, which takes the higher cost as a hypothesis), and the
    text gives no rule for that case.
  - The despacho, which is yearly, has to count on the mandatory changes, or the cap is only for the
    optional ones: both numbers are met. No defect. No theorem encodes this reading.

## Left out
Art. 8 n.º 1 (competence/need: judgment inputs), n.º 4 (report accompanies proposal), art. 9-A n.º 1, art. 23 n.º 3–7
(procedure, minutes, written appraisal), art. 29-B n.º 2 and 5 (content of publication), art. 30 n.º 7–8 (criteria and
A3ES consideration), art. 35 n.º 1, 5, 6, 7, 9 (references / procedure; n.º 7 list encoded only as an input), art. 35-A
a)–h), l)–o) as inputs, art. 35-B n.º 3 (refers to the general regime), art. 35-C n.º 1, 3, art. 36 n.º 5 (discretionary).
-/

namespace Law.Acts.DL_185_1981.P007

open Law

/-- Absolute majority of a base: more than half. -/
def absMajority (votes base : Nat) : Bool := base < 2 * votes

/-- Two-thirds majority of a base. -/
def twoThirds (votes base : Nat) : Bool := 2 * base ≤ 3 * votes

/-- The `n`-th anniversary of `start` falls strictly before `ref` ("há mais de n anos"). -/
def moreThanYears (start ref : Date) (n : Nat) : Bool :=
  decide ((⟨start.y + n, start.m, start.d⟩ : Date) < ref)

/-! ## Art. 8.º — Pessoal especialmente contratado -/

inductive InvitedTitle
  | coordenadorConvidado
  | adjuntoConvidado
  | visitante
  deriving DecidableEq, Repr

/-- Source: DL 185/1981 [decreto] art. 8 n.º 2 (vigor 2009-09-01). Title of an invited individual: professors of foreign
HE institutions and researchers of foreign/international scientific institutions are "visitantes"; the others are
coordenadores or adjuntos convidados according to the category whose functions fit. -/
def art8Title (foreignAcademic coordinatorFunctions : Bool) : InvitedTitle :=
  if foreignAcademic then .visitante
  else if coordinatorFunctions then .coordenadorConvidado else .adjuntoConvidado

/-- Source: DL 185/1981 [decreto] art. 8 n.º 3 (vigor 2009-09-01). Valid invitation: recognised competence and proven
need (inputs), and either (n.º 5) the invitee belongs to the university teaching career, or a report signed by two
professors of the field approved by a majority of the technical-scientific council members in office. -/
def art8InvitationValid (competence provenNeed universityCareer : Bool)
    (reportSigners councilInOffice votesFor : Nat) : Bool :=
  competence && provenNeed &&
    (universityCareer || (2 ≤ reportSigners && absMajority votesFor councilInOffice))

/-- Source: DL 185/1981 [decreto] art. 8 n.º 5 (vigor 2009-09-01). For a university-career invitee the equiparated
category may not carry a salary below that of the category already held. -/
def art8EquiparationAllowed (universityCareer : Bool) (equiparatedSalary currentSalary : Cents) : Bool :=
  !universityCareer || decide (currentSalary ≤ equiparatedSalary)

/-- Source: DL 185/1981 [decreto] art. 8 n.º 5 (vigor 2009-09-01). Pay of a university-career invitee: may opt for the
pay of the university of origin. -/
def art8Pay (universityCareer optsForOrigin : Bool) (equiparatedPay originPay : Cents) : Cents :=
  if universityCareer && optsForOrigin then originPay else equiparatedPay

inductive Degree
  | none
  | licenciado
  | mestre
  | doutor
  deriving DecidableEq, Repr

/-- Source: DL 185/1981 [decreto] art. 8 n.º 7 a) (vigor 2009-09-01). An assistente convidado holds a master's or a
licenciatura (only the two named degrees are listed) and an adequate curriculum, on an approved reasoned proposal. -/
def art8AssistantEligible (d : Degree) (adequateCV proposalApproved : Bool) : Bool :=
  (d == .mestre || d == .licenciado) && adequateCV && proposalApproved

/-- Source: DL 185/1981 [decreto] art. 8 n.º 7 b) (vigor 2009-09-01). A monitor is a student of a licenciatura or
master's cycle of any HE institution (own or other, public or private), on an approved reasoned proposal. -/
def art8MonitorEligible (enrolledLicOrMaster proposalApproved : Bool) : Bool :=
  enrolledLicOrMaster && proposalApproved

/-- The university-career waiver is the only way an invitation is valid with no report signers. -/
theorem art8_no_report_only_university (c n u : Bool) (m v : Nat)
    (h : art8InvitationValid c n u 0 m v = true) : u = true := by
  cases u <;> simp_all [art8InvitationValid]

/-! ## Art. 9.º-A — Professores coordenadores principais -/

/-- Source: DL 185/1981 [decreto] art. 9-A n.º 2 (vigor 1900-01-01). Recruitment exclusively by documentary concurso;
n.º 3: candidates hold a doctorate for more than five years and the agregado (or equivalent) title. -/
def art9AEligible (doctorate : Option Date) (agregado byDocumentaryConcurso : Bool) (ref : Date) : Bool :=
  byDocumentaryConcurso && agregado &&
    match doctorate with
    | some d => moreThanYears d ref 5
    | none => false

/-- Source: DL 185/1981 [decreto] art. 9-A n.º 4 (vigor 1900-01-01). Jury: 5 to 9 members, all qualified under a) i) or
ii), all from the field, and a majority external to the institution. -/
def art9AJuryValid (size qualified fromField external : Nat) : Bool :=
  5 ≤ size && size ≤ 9 && qualified == size && fromField == size && size < 2 * external

/-- Source: DL 185/1981 [decreto] art. 9-A n.º 6 (vigor 1900-01-01). Probation (months) of the indefinite contract of
n.º 5: one year unless preceded by an indefinite contract as career professor (university/polytechnic) or researcher. -/
def art9AProbationMonths (precededByIndefinite : Bool) : Nat :=
  if precededByIndefinite then 0 else 12

/-- Source: DL 185/1981 [decreto] art. 9-A n.º 7 (vigor 1900-01-01). After probation the contract becomes tenure unless
the top organ decides cessation on a proposal approved by two thirds of the technical-scientific organ. Returns `true`
when tenure follows. -/
def art9ATenure (cessationDecided : Bool) (organMembers votesForProposal : Nat) : Bool :=
  !(cessationDecided && twoThirds votesForProposal organMembers)

/-- Source: DL 185/1981 [decreto] art. 9-A n.º 7 (vigor 1900-01-01). The cessation decision is notified at least 90
days before the end of probation. -/
def art9ANotifiedOnTime (notified probationEnd : Date) : Bool :=
  notified.toDays + 90 ≤ probationEnd.toDays

/-- Source: DL 185/1981 [decreto] art. 9-A n.º 8 (vigor 1900-01-01). On cessation, return to the previous situation only
if it was constituted and consolidated by indefinite term. -/
def art9AReturnsToPrevious (ceased previousIndefiniteConsolidated : Bool) : Bool :=
  ceased && previousIndefiniteConsolidated

/-- Source: DL 185/1981 [decreto] art. 9-A n.º 9 (vigor 1900-01-01). Remuneration of a coordenador principal equals that
of a university professor catedrático (same index/position, a parameter). -/
def art9APay (catedraticoPay : Cents) : Cents := catedraticoPay

/-! ## Art. 10.º — Professores coordenadores -/

/-- Source: DL 185/1981 [decreto] art. 10 n.º 2 (vigor 2010-05-14). Probation: one year unless preceded by an indefinite
career contract (university/polytechnic professor or researcher). -/
def art10ProbationMonths (precededByIndefinite : Bool) : Nat :=
  if precededByIndefinite then 0 else 12

/-- Source: DL 185/1981 [decreto] art. 10 n.º 3 (vigor 2010-05-14). Tenure follows unless the top organ decides cessation
on a proposal approved by majority of the eligible members in office (higher and equal category, not in probation). -/
def art10Tenure (cessationDecided : Bool) (eligibleMembers votesForProposal : Nat) : Bool :=
  !(cessationDecided && absMajority votesForProposal eligibleMembers)

/-- Source: DL 185/1981 [decreto] art. 10 n.º 4 (vigor 2010-05-14). Notice at least 90 days before the end of probation;
n.º 5: return to the previous indefinite situation as in art. 9-A n.º 8. -/
def art10NotifiedOnTime (notified probationEnd : Date) : Bool :=
  notified.toDays + 90 ≤ probationEnd.toDays

/-- With the same organ of 10 members, 6 votes end a coordenador's contract but not a principal's. -/
theorem art9A_vs_art10_majorities_differ :
    art10Tenure true 10 6 = false ∧ art9ATenure true 10 6 = true := by decide

/-- A two-thirds majority is always an absolute majority (for a non-empty organ). -/
theorem twoThirds_implies_absMajority (v b : Nat) (hb : 0 < b) (h : twoThirds v b = true) :
    absMajority v b = true := by
  simp [twoThirds, absMajority] at *; omega

/-! ## Art. 10.º-B — Professores adjuntos -/

/-- Source: DL 185/1981 [decreto] art. 10-B n.º 1 (vigor 2010-05-14). Probation of five years (60 months); the indefinite
contract is kept unless cessation is decided on a majority proposal. Returns `true` when kept. -/
def art10BKept (cessationDecided : Bool) (eligibleMembers votesForProposal : Nat) : Bool :=
  !(cessationDecided && absMajority votesForProposal eligibleMembers)

/-- Source: DL 185/1981 [decreto] art. 10-B n.º 1 (vigor 2010-05-14). Probation length in months. -/
def art10BProbationMonths : Nat := 60

/-- Source: DL 185/1981 [decreto] art. 10-B n.º 2 (vigor 2010-05-14). Month (from the decision) in which the relation
ends: after six supplementary months, unless waived by the teacher. -/
def art10BRelationEndMonth (decisionMonth : Nat) (waived : Bool) : Nat :=
  if waived then decisionMonth else decisionMonth + 6

/-- Source: DL 185/1981 [decreto] art. 10-B n.º 3 (vigor 2010-05-14). Notice of at least six months before the end of
probation. -/
def art10BNoticeOnTime (noticeMonths : Nat) : Bool := 6 ≤ noticeMonths

/-- Source: DL 185/1981 [decreto] art. 10-B n.º 4 (vigor 2010-05-14). Indemnity for late notice: base pay for the months
of notice missing, only when the relation ceases. -/
def art10BIndemnity (monthlyBase : Cents) (noticeMonths : Nat) (ceased : Bool) : Cents :=
  if ceased then monthlyBase * ((6 - noticeMonths : Nat) : Int) else 0

theorem art10B_indemnity_zero_iff_on_time (b : Cents) (hb : 0 < b) (n : Nat) :
    art10BIndemnity b n true = 0 ↔ art10BNoticeOnTime n = true := by
  unfold Cents at *
  simp only [art10BIndemnity, art10BNoticeOnTime, if_true, decide_eq_true_eq]
  constructor
  · intro h
    rcases Int.mul_eq_zero.mp h with h | h
    · omega
    · omega
  · intro h
    have : (6 - n : Nat) = 0 := by omega
    simp [this]

theorem art10B_indemnity_le_six_months (b : Cents) (hb : 0 ≤ b) (n : Nat) (c : Bool) :
    art10BIndemnity b n c ≤ 6 * b := by
  unfold Cents at *
  unfold art10BIndemnity
  split
  · have h1 : ((6 - n : Nat) : Int) ≤ 6 := by omega
    calc b * ((6 - n : Nat) : Int) ≤ b * 6 := Int.mul_le_mul_of_nonneg_left h1 hb
      _ = 6 * b := Int.mul_comm _ _
  · omega

/-! ## Arts. 12.º and 12.º-A — Convidados -/

/-- Contract regime; part-time percentage in milli-percent. -/
inductive Regime
  | exclusive
  | fullTime
  | partTime (pct : Rate)
  deriving DecidableEq

def Regime.isFull : Regime → Bool
  | .exclusive | .fullTime => true
  | .partTime _ => false

/-- Source: DL 185/1981 [decreto] art. 12 n.º 1 (vigor 2009-09-01). Invited professors: fixed-term, part-time as the rule;
n.º 2: exceptionally DE or full time under the regulation, with contract plus renewals ≤ 48 months. -/
def art12ContractValid (r : Regime) (exceptionUnderRegulation : Bool) (totalMonths : Nat) : Bool :=
  if r.isFull then exceptionUnderRegulation && totalMonths ≤ 48 else true

/-- Source: DL 185/1981 [decreto] art. 12-A n.º 2 (vigor 1900-01-01). Regimes that require a deserted or unfilled
concurso for the career category: DE, full time, or part time ≥ 60 %. -/
def art12ARestricted : Regime → Bool
  | .exclusive | .fullTime => true
  | .partTime p => decide (60000 ≤ p)

/-- Source: DL 185/1981 [decreto] art. 12-A n.º 3 (vigor 1900-01-01). Invited assistants: restricted regimes need a
failed concurso (n.º 2); in DE/full time, contract plus renewals ≤ 48 months and no new contract in those regimes between
the same institution and person. -/
def art12AContractValid (r : Regime) (concursoFailed priorFullContractSameInstitution : Bool)
    (totalMonths : Nat) : Bool :=
  (!art12ARestricted r || concursoFailed) &&
    (!r.isFull || (totalMonths ≤ 48 && !priorFullContractSameInstitution))

theorem art12A_cliff_at_60 :
    art12AContractValid (.partTime 59999) false false 0 = true ∧
    art12AContractValid (.partTime 60000) false false 0 = false := by decide

/-- A second full-time contract after a first one is barred for assistants but not for professors. -/
theorem art12_vs_art12A_new_contract :
    art12ContractValid .fullTime true 24 = true ∧ art12AContractValid .fullTime true true 24 = false := by
  decide

/-! ## Art. 19.º — Candidates for coordenador -/

/-- Source: DL 185/1981 [decreto] art. 19 (vigor 2010-05-14). Candidates hold a doctorate or specialist title, obtained
more than five years before, in the field or a related field. -/
def art19Eligible (titleObtained : Option Date) (inFieldOrRelated : Bool) (ref : Date) : Bool :=
  inFieldOrRelated &&
    match titleObtained with
    | some d => moreThanYears d ref 5
    | none => false

example : art19Eligible (some ⟨2020, 3, 1⟩) true ⟨2025, 3, 1⟩ = false := by decide
example : art19Eligible (some ⟨2020, 3, 1⟩) true ⟨2025, 3, 2⟩ = true := by decide

/-! ## Art. 23.º — Funcionamento dos júris -/

/-- Source: DL 185/1981 [decreto] art. 23 n.º 1 c) (vigor 2009-09-01). Quorum: at least two thirds of the vogais present,
and a majority of those present external. -/
def art23Quorum (vogais present externalPresent : Nat) : Bool :=
  2 * vogais ≤ 3 * present && present < 2 * externalPresent && present ≤ vogais

/-- Source: DL 185/1981 [decreto] art. 23 n.º 1 b) (vigor 2009-09-01). Approval by nominal vote with no abstentions
(every present vogal votes); n.º 2: the president votes when from the field, and has the casting vote on a tie. -/
def juryApproves (vogais present votesFor : Nat) (externalPresent : Nat)
    (presidentFromField presidentFor : Bool) : Bool :=
  if !art23Quorum vogais present externalPresent || present < votesFor then false
  else
    let against := present - votesFor
    let pf := if presidentFromField && presidentFor then 1 else 0
    let pa := if presidentFromField && !presidentFor then 1 else 0
    let f := votesFor + pf
    let a := against + pa
    if f == a then presidentFor else decide (a < f)

/-- Without quorum the jury cannot approve, whatever the votes. -/
theorem jury_needs_quorum (v p f e : Nat) (pf pv : Bool) (h : art23Quorum v p e = false) :
    juryApproves v p f e pf pv = false := by
  simp [juryApproves, h]

/-! ## Art. 24.º-A — Prazo -/

/-- Source: DL 185/1981 [decreto] art. 24-A (vigor 1900-01-01). Final decision at most 90 consecutive days after the
application deadline. -/
def art24AOnTime (applicationDeadline decision : Date) : Bool :=
  decision.toDays ≤ applicationDeadline.toDays + 90

example : art24AOnTime ⟨2026, 1, 31⟩ ⟨2026, 5, 1⟩ = true := by decide
example : art24AOnTime ⟨2026, 1, 31⟩ ⟨2026, 5, 2⟩ = false := by decide

/-! ## Art. 29.º-B — Transparência -/

/-- Source: DL 185/1981 [decreto] art. 29-B n.º 1 (vigor 1900-01-01). Publication in DR 2.ª série, BEP, FCT site and
institution site (both sites in PT and EN), at least 30 working days before the deadline; n.º 3: otherwise null. -/
def art29BConcursoValid (dr bep fctPtEn sitePtEn : Bool) (workingDaysNotice : Nat) : Bool :=
  dr && bep && fctPtEn && sitePtEn && 30 ≤ workingDaysNotice

/-- Source: DL 185/1981 [decreto] art. 29-B n.º 4 (vigor 1900-01-01). Every hiring (concurso or invitation) is published
in DR 2.ª série and on the institution's site. -/
def art29BHiringPublished (dr site : Bool) : Bool := dr && site

/-! ## Art. 30.º — Shares of career and invited staff -/

/-- Source: DL 185/1981 [decreto] art. 30 n.º 1 (vigor 2009-09-01). Targets on head counts: career ≥ 70 % of teachers
(n.º 1), invited ≥ 20 % (n.º 3), coordenadores ≤ 50 % of career (n.º 4), principais ≤ 15 % of coordenadores (n.º 5). -/
def art30Compliant (total career invited coord principais : Nat) : Bool :=
  7 * total ≤ 10 * career && total ≤ 5 * invited && 2 * coord ≤ career && 20 * principais ≤ 3 * coord

theorem art30_feasible : art30Compliant 100 75 20 30 4 = true := by decide

/-- Career and invited being disjoint parts of the staff, compliance caps the career share at 80 %. -/
theorem art30_career_at_most_80 (t c i co p : Nat) (hd : c + i ≤ t)
    (h : art30Compliant t c i co p = true) : 10 * c ≤ 8 * t := by
  simp [art30Compliant] at h; omega

/-- Principais can be at most 7.5 % of career professors. -/
theorem art30_principais_of_career (t c i co p : Nat) (h : art30Compliant t c i co p = true) :
    40 * p ≤ 3 * c := by
  simp [art30Compliant] at h; omega

/-! ## Art. 34.º-A — Dedicação exclusiva -/

inductive DEIncome
  | authorsRights
  | conferences
  | perDiem
  | travel
  | ownInstitutionOrgans
  | externalConsultative (priorConsent attendanceFeesOnly : Bool)
  | externalJuries
  | officialStudies
  | teachingOtherPublicHEI (priorAuthorisation : Bool) (beyond35h : Bool) (weeklyHours : Nat)
  | institutionalContracts (ownResponsibility paidFromContract perRegulation recognisedLevel stableRelation : Bool)
  | other

/-- Source: DL 185/1981 [decreto] art. 34-A n.º 3 (vigor 2009-09-01). Remunerations compatible with DE, with the
conditions of f), i) and j), and n.º 4 for j). -/
def art34ACompatible : DEIncome → Bool
  | .authorsRights | .conferences | .perDiem | .travel | .ownInstitutionOrgans
  | .externalJuries | .officialStudies => true
  | .externalConsultative c f => c && f
  | .teachingOtherPublicHEI a b h => a && b && h ≤ 4
  | .institutionalContracts r p g l s => r && p && g && l && !s
  | .other => false

/-- Source: DL 185/1981 [decreto] art. 34-A n.º 2 (vigor 2009-09-01). Refund on breach: the DE/TI pay difference for the
months received. -/
def art34ARefund (dePay tiPay : Cents) (months : Nat) : Cents := (dePay - tiPay) * months

/-! ## Art. 35.º — Vencimentos -/

/-- Source: DL 185/1981 [decreto] art. 35 n.º 2 (vigor 2009-09-01). Coordenadores with the agregado title and ≥ 5 years
(60 months) of effective service as adjunto and/or coordenador are paid by letter A. -/
def art35LetterA (agregado : Bool) (monthsAsAdjuntoOrCoord : Nat) : Bool :=
  agregado && 60 ≤ monthsAsAdjuntoOrCoord

/-- Source: DL 185/1981 [decreto] art. 35 n.º 4 (vigor 2009-09-01). Complementary subsidy: 35 % of the letter salary for
professors, 15 % for assistants, exact (10⁻⁵ cent); due only with a renunciation declaration (n.º 3). -/
def art35Subsidy (isProfessor declared : Bool) (letterSalary : Cents) : Int :=
  if declared then scaled letterSalary (if isProfessor then 35000 else 15000) else 0

/-- Source: DL 185/1981 [decreto] art. 35 n.º 4 (vigor 2009-09-01). The subsidy starts on the 1st of the month after the
declaration. -/
def art35SubsidyStart (declaration : Date) : Date :=
  if declaration.m == 12 then ⟨declaration.y + 1, 1, 1⟩ else ⟨declaration.y, declaration.m + 1, 1⟩

/-- Source: DL 185/1981 [decreto] art. 35 n.º 8 (vigor 2009-09-01). Part-time pay = full-time pay × contracted
percentage (exact, 10⁻⁵ cent). -/
def art35PartTimePay (fullTimePay : Cents) (pct : Rate) : Int := scaled fullTimePay pct

theorem art35_subsidy_prof_ge_assistant (s : Cents) (hs : 0 ≤ s) :
    art35Subsidy false true s ≤ art35Subsidy true true s := by
  unfold Cents at *
  simp [art35Subsidy, scaled]; omega

/-! ## Arts. 35.º-A to 35.º-C — Avaliação -/

/-- Source: DL 185/1981 [decreto] art. 35-A n.º 2 (vigor 2010-05-14). Regulation compliance: evaluation at least every
three years (i), scale of at least four positions (j), and the other principles (inputs). -/
def art35ARegulationOk (periodYears scalePositions : Nat) (otherPrinciples : Bool) : Bool :=
  1 ≤ periodYears && periodYears ≤ 3 && 4 ≤ scalePositions && otherPrinciples

/-- Source: DL 185/1981 [decreto] art. 35-B n.º 1 a) (vigor 2009-09-01). Positive evaluation is a necessary condition
for the indefinite contract of adjuntos and (b) for renewal of fixed-term non-career contracts. -/
def art35BMayProceed (positiveEvaluation otherConditions : Bool) : Bool :=
  positiveEvaluation && otherConditions

/-- Source: DL 185/1981 [decreto] art. 35-C n.º 4 (vigor 2009-09-01). Change of position is mandatory after six
consecutive years with the top mention. -/
def art35CMandatory (consecutiveTopYears : Nat) : Bool := 6 ≤ consecutiveTopYears

/-- Source: DL 185/1981 [decreto] art. 35-C n.º 2 (vigor 2009-09-01). Yearly spend on position changes within the cap:
a percentage (milli-percent) of the teaching payroll, compared exactly. -/
def art35CWithinCap (spend payroll : Cents) (capPct : Rate) : Bool :=
  decide (spend * 100000 ≤ scaled payroll capPct)

/-- Finding that depends on the reading: if the cap covers the mandatory changes and they cost more
than it (`hcost`), honouring n.º 4 breaches n.º 2. There is no conflict if the despacho has to count
on them, or if the cap is only for the optional changes. -/
theorem art35C_mandatory_vs_cap (payroll : Cents) (capPct : Rate) (mandatoryCost spend : Cents)
    (hcost : scaled payroll capPct < mandatoryCost * 100000) (hspend : mandatoryCost ≤ spend) :
    art35CWithinCap spend payroll capPct = false := by
  unfold Cents Rate at *
  unfold art35CWithinCap
  generalize scaled payroll capPct = cap at *
  simp only [decide_eq_false_iff_not]
  intro h
  have h2 : mandatoryCost * 100000 ≤ spend * 100000 :=
    Int.mul_le_mul_of_nonneg_right hspend (by decide)
  exact Int.lt_irrefl _ (Int.lt_of_lt_of_le hcost (Int.le_trans h2 h))

/-- A concrete instance: cap 0 % (or any despacho too low) with one mandatory change. -/
example : art35CMandatory 6 = true ∧ art35CWithinCap 100 1000000 0 = false := by decide

/-! ## Arts. 36.º and 36.º-A — Dispensas -/

/-- Source: DL 185/1981 [decreto] art. 36 n.º 1 (vigor 2009-09-01). Full sabbatical (one school year) after each sexénio
(72 months) of effective service; n.º 3: sabbatical time does not count. -/
def art36FullSabbatical (serviceMonths sabbaticalMonths : Nat) : Bool :=
  72 ≤ serviceMonths - sabbaticalMonths

/-- Source: DL 185/1981 [decreto] art. 36 n.º 2 (vigor 2009-09-01). Partial sabbatical of six months after each triénio
(36 months), not cumulative with the full one. -/
def art36PartialSabbatical (serviceMonths sabbaticalMonths : Nat) (takesFull : Bool) : Bool :=
  !takesFull && 36 ≤ serviceMonths - sabbaticalMonths

/-- Source: DL 185/1981 [decreto] art. 36 n.º 4 (vigor 2009-09-01). Refund is due unless the results are presented to
the council within two years of the end of the leave. -/
def art36RefundDue (leaveEnd : Date) (presented : Option Date) : Bool :=
  match presented with
  | some p => !decide (p ≤ ⟨leaveEnd.y + 2, leaveEnd.m, leaveEnd.d⟩)
  | none => true

/-- Source: DL 185/1981 [decreto] art. 36-A (vigor 2009-09-01). After ≥ 3 years (36 months) of continuous direction or
art. 41 n.º 1 functions, a dispensation of 6 to 12 months, counted as effective service. -/
def art36AValid (continuousMonths dispensationMonths : Nat) : Bool :=
  36 ≤ continuousMonths && 6 ≤ dispensationMonths && dispensationMonths ≤ 12

/-! ## Arts. 39.º and 40.º — Horário -/

/-- Source: DL 185/1981 [decreto] art. 39 n.º 1 (vigor 1900-01-01). Night minutes of a class from `start` to `stop`
(minutes of the day): those after 20:00. -/
def nightMinutes (start stop : Nat) : Nat := stop - max start 1200

/-- Source: DL 185/1981 [decreto] art. 39 n.º 2 (vigor 1900-01-01). Weighted class time in half-minutes: each night
minute counts 1.5 day minutes. -/
def weightedHalfMinutes (start stop : Nat) : Nat :=
  let total := stop - start
  let night := nightMinutes start stop
  2 * (total - night) + 3 * night

example : weightedHalfMinutes (19 * 60) (21 * 60) = 300 := by decide

theorem weighted_ge_plain (s e : Nat) : 2 * (e - s) ≤ weightedHalfMinutes s e := by
  simp [weightedHalfMinutes, nightMinutes]; omega

/-- Source: DL 185/1981 [decreto] art. 40 n.º 1 (vigor 2009-09-01). Accumulation under Lei 62/2007 art. 51 n.º 1 is
limited to six lective hours per week. -/
def art40AccumulationOk (weeklyLectiveHours : Nat) : Bool := weeklyLectiveHours ≤ 6

end Law.Acts.DL_185_1981.P007
