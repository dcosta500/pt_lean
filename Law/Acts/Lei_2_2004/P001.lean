import Law.Common
import Law.Prazos.Counting

/-!
# Lei 2/2004 — Estatuto do pessoal dirigente (scope, kinds of post, recruitment, commission, cessation, substitution)

## Articles formalized (`Lei 2/2004 [decreto]`)
1, 2, 9, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 26-A, 27, 33.
Triaged (see `results/triage/Lei_2_2004_001.jsonl`): 7 (competences listed, no decidable condition).

## Modelling choices and readings
* Counting of periods. The law has no rule of its own.
  - Steps of a procedure (arts. 18 n.º 5, 19 n.ºs 1, 10 and 12, 21 n.º 1, 25 n.º 1 i) for the
    refusal, and 27 n.º 4): working days, `cpaEnd C false`, by CPA (DL 4/2015) arts. 2 n.º 5 and
    87 b), c) and f). The other reading counts them in continuous days.
  - Durations (arts. 17 n.º 4, 19 n.º 14, 24 n.º 4, 26-A and 27 n.ºs 1 and 3) and minimum notices
    (arts. 22 to 25): continuous days, or date to date, and the end never moves. The last day
    belongs to the period: a period in years ends «às 24 horas do dia que corresponda» (CC art.
    279 c)).
    This departs from the letter of CC art. 279 e), which art. 296 extends to the periods fixed by
    law: «O prazo que termine em domingo ou dia feriado transfere-se para o primeiro dia útil». In
    that reading, the substitution of `substituicao_exemplos` without a procedure, whose 90th day
    (2026-05-17) is a Sunday, still holds on Monday the 18th.
* Judgment matters ("competência técnica, aptidão, experiência", "fundamentação", the grounds of 25 n.º 1 e)) are `Bool`
  inputs.
* A "grau" is a `Nat`; superior posts have grau 1 or 2 (art. 2 n.º 2), intermediate ones any grau ≥ 1.
* 18 n.º 5/6: an alteration of the competence profile without express reasons is neither a) nor b); it is read as
  falling under n.º 6 (tacit homologation of the Commission's proposal).
* 19 n.º 13: the ban runs from the convocation/demission until the parliamentary investiture, the investiture day
  itself being free.
* 19 n.º 14: the wait of five years is read as applying only once the 10 consecutive years, of
  which the first part of the sentence speaks, are used up (`mayReappoint`). In the other reading
  it follows every commission (`mayReappointAfterAny`); `reappointment_readings_differ` shows a
  case.
* 20 n.ºs 3 and 4: the two extensions are read as lifting only the licenciatura; the bond, the
  years of experience and the competence of n.º 1 are still asked for. In the other reading the
  workers of those careers need no experience, because n.º 1 counts it in functions that require
  the degree that they do not have.
* 26 n.º 2/3: the indemnity is the monthly difference between base remuneration of the post and of
  the category of origin, times the months left of the commission, capped at the annual difference
  including the holiday and Christmas subsidies, read as 14 monthly payments. The months left are
  whole months, and a fraction of a month is not paid; «em função do tempo que faltar» also admits
  paying it in proportion.
* 26 n.º 5: when the cap acts, the indemnity received is read as covering 14 months, one for each
  monthly difference paid (`repayment`). If it covers all the months left, the repayment has to be
  limited to what was received (`repaymentByMonthsLeft`). A third reading takes the annual
  difference as covering 12 months.
* 27 n.º 4: applies whenever a procedure is under way («em qualquer caso»), also before the 90
  days of n.º 3. The proposal is that of art. 19 n.º 8, so the rule is only for superior posts.
* 27 n.º 5: «interrompido […] retomando-se» is read as a suspension, so that only the days that
  are left run after the investiture. In the other reading the 45 days start again (`recomeca`).
  The day of the convocation and the day of the investiture do not count.

## Findings
None.

## Left out
Art. 1 n.ºs 1-4, 6, 7 (who designates, adaptation by regional or local act), 2 n.º 5-6, 9 n.º 4, 17 n.º 2-3, 18 n.º 2-4 and 7
(who conducts the procedure and what the Commission defines), 19 n.º 2, 3, 6 b) to d) (who the other
members of the jury are), 7, 16-21 (publication in the DR, non-suspensive effect, no hearing), 21
n.º 2, 5, 8, 11-16, 24 n.º 3 (who ensures the functions after a non-renewal), 26 n.º 6, 26-A n.º 3
and 27 n.º 7 (the time counts as service), 27 n.º 8 (pay of the substitute), 33 n.ºs 1, 5 and 6.
Art. 17 n.º 6 only gives a ground of cessation: it is in `Cessation.referredCases`.
-/

namespace Law.Acts.Lei_2_2004.P001

open Law Law.Prazos

/-! ## Art. 1 — scope -/

/-- The categories of post of art. 1 n.º 5 to which the statute does not apply. -/
structure ExcludedPost where
  /-- a) bodies and services supporting the President of the Republic, the Assembleia da República and the courts -/
  apoioOrgaosSoberania : Bool
  /-- b) armed forces, security forces and services, internal security bodies, SIRP, GNS, the prison-system service -/
  seguranca : Bool
  /-- c) management bodies of schools -/
  escolas : Bool
  /-- d) management bodies of public administrative health establishments -/
  saude : Bool
  /-- e) Ministry of Foreign Affairs post that must be filled by (or was filled by) diplomatic-career staff, or is in
  the external services -/
  negociosEstrangeiros : Bool
  /-- f) posts integrated in careers -/
  integradosEmCarreiras : Bool

/-- Source: Lei 2/2004 [decreto] art. 1 n.º 5 (vigor 2013-08-30). The statute does not apply to a post in any of the
categories a) to f). -/
def ExcludedPost.excluded (p : ExcludedPost) : Bool :=
  p.apoioOrgaosSoberania || p.seguranca || p.escolas || p.saude || p.negociosEstrangeiros || p.integradosEmCarreiras

/-- Source: Lei 2/2004 [decreto] art. 1 n.º 5 (vigor 2013-08-30). The statute applies to a post of the central, local or
regional administration unless it falls in n.º 5. -/
def applies (isAdministrationPost : Bool) (p : ExcludedPost) : Bool :=
  isAdministrationPost && !p.excluded

/-- Years of the commission of a post filled by designation without concurso under art. 1 n.º 6 and n.º 7. -/
def designatedCommissionYears : Nat := 3

/-- Source: Lei 2/2004 [decreto] art. 1 n.º 8 (vigor 2013-08-30). Designation under n.º 6 or n.º 7: no concurso, a
commission of three years, renewable for an equal period (one renewal of three years; arts. 18-19 apply with
adaptations). Returns the total years if renewed. -/
def designatedTotalYears (renewed : Bool) : Nat :=
  if renewed then designatedCommissionYears + designatedCommissionYears else designatedCommissionYears

/-! ## Art. 2 — kinds of post -/

/-- The titles named in art. 2 n.º 3 and n.º 4. -/
inductive Title
  | directorGeral | secretarioGeral | inspectorGeral | presidente
  | subdirectorGeral | secretarioGeralAdjunto | subinspectorGeral | vicePresidente
  | directorServicos | chefeDivisao
  deriving DecidableEq, Repr

/-- Superior or intermediate direction. -/
inductive Level | superior | intermedia
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 2 n.º 3 and n.º 4 (vigor 2011-12-23). The level and grau of the titles the law
names ("designadamente": other titles may also qualify, these are the ones it fixes). -/
def Title.qualification : Title → Level × Nat
  | .directorGeral | .secretarioGeral | .inspectorGeral | .presidente => (.superior, 1)
  | .subdirectorGeral | .secretarioGeralAdjunto | .subinspectorGeral | .vicePresidente => (.superior, 2)
  | .directorServicos => (.intermedia, 1)
  | .chefeDivisao => (.intermedia, 2)

/-- Source: Lei 2/2004 [decreto] art. 2 n.º 2 (vigor 2011-12-23). A valid classification: superior posts have two grau
(1 or 2), intermediate posts any grau from 1. -/
def validQualification (l : Level) (g : Nat) : Bool :=
  match l with
  | .superior => g == 1 || g == 2
  | .intermedia => 1 ≤ g

/-- Every title named in art. 2 n.º 3-4 has a valid classification under n.º 2. -/
theorem named_titles_valid (t : Title) : validQualification t.qualification.1 t.qualification.2 = true := by
  cases t <;> decide

/-! ## Art. 9 — delegation -/

/-- Who delegates or receives. -/
inductive Holder | membroGoverno | superior1 | superior2 | intermedia | outroTrabalhador
  deriving DecidableEq, Repr

/-- What is delegated. -/
inductive Delegated
  /-- competences relating to the attributions of the service -/
  | atribuicoes
  /-- the delegator's own competences -/
  | propria
  /-- signature of correspondence or of paperwork merely for instruction of files -/
  | assinatura
  deriving DecidableEq, Repr

/-- Whether a holder is a dirigente (any level and grau). -/
def Holder.isDirigente : Holder → Bool
  | .superior1 | .superior2 | .intermedia => true
  | _ => false

/-- Source: Lei 2/2004 [decreto] art. 9 n.º 1, 2 and 3 (vigor 2011-12-23). Delegation that this
article allows: Government to grau-1 superior holders (attributions); grau-1 superior holders to
all dirigentes (own competences); signature to any public employee, whoever delegates.

A member of the Government is not a «trabalhador em funções públicas» and receives no signature.
Delegations allowed by other laws are outside this predicate. -/
def mayDelegate (from_ to : Holder) (what : Delegated) : Bool :=
  match what with
  | .atribuicoes => from_ == .membroGoverno && to == .superior1
  | .propria => from_ == .superior1 && to.isDirigente
  | .assinatura => to != .membroGoverno

/-- A grau-2 superior holder cannot receive a delegation of the Government's attributions under art. 9 n.º 1. -/
theorem no_government_delegation_below_grau1 :
    mayDelegate .membroGoverno .superior2 .atribuicoes = false ∧
    mayDelegate .membroGoverno .intermedia .atribuicoes = false := by decide

/-! ## Art. 17 — incompatibilities -/

/-- Source: Lei 2/2004 [decreto] art. 17 n.º 1 (vigor 2011-12-23). A holder of a superior post may take part in the
governing bodies of a legal person only if it is non-profit (and the law otherwise permits). -/
def mayJoinCorporateBody (nonProfit permittedByLaw : Bool) : Bool := nonProfit && permittedByLaw

/-- Source: Lei 2/2004 [decreto] art. 17 n.º 4 and n.º 5 (vigor 2011-12-23); DL 47344/1966 [anexo]
art. 279 c) (vigor 1900-01-01). Who held a superior post, or was in a government cabinet, may not
be inspector-geral or subinspector-geral (or equivalent) in the same sector for three years.

The bar does not stop a return to the activity held when they took office. `appointment` is a day
after the cessation on which the person would hold the new post. -/
def barredFromInspection (ceased appointment : Date) (sameSector returnsToPriorActivity : Bool) : Bool :=
  sameSector && !returnsToPriorActivity &&
    decide (appointment.toDays ≤ (addMonths ceased 36).toDays)

/-- A return to the prior activity is never barred by n.º 4. -/
theorem return_to_prior_not_barred (c a : Date) (s : Bool) : barredFromInspection c a s true = false := by
  simp [barredFromInspection]

/-- The third anniversary of the cessation is still barred; the days after it are free. -/
theorem bar_lasts_through_third_anniversary (c a : Date) (h : (addMonths c 36).toDays < a.toDays) :
    barredFromInspection c (addMonths c 36) true false = true ∧
      barredFromInspection c a true false = false := by
  simp [barredFromInspection, h]

/-! ## Art. 18 — recruitment for superior posts -/

/-- Source: Lei 2/2004 [decreto] art. 18 n.º 1 (vigor 2015-10-01). Years since the licenciatura was concluded, counted at
the opening of the concurso, required for a superior post: 10 for grau 1, 8 for grau 2. -/
def degreeYearsRequired (grau : Nat) : Nat := if grau == 1 then 10 else 8

/-- Source: Lei 2/2004 [decreto] art. 18 n.º 1 (vigor 2015-10-01). A candidate to a superior post of the given grau: a
licenciatura concluded at least `degreeYearsRequired` years before the opening, and (judgment inputs) technical
competence, aptitude, experience and adequate training. -/
def eligibleSuperior (grau : Nat) (yearsSinceDegree : Nat) (competent : Bool) : Bool :=
  decide (degreeYearsRequired grau ≤ yearsSinceDegree) && competent

/-- The grau-1 requirement is longer than the grau-2 one. -/
theorem grau1_stricter : degreeYearsRequired 1 = 10 ∧ degreeYearsRequired 2 = 8 := by decide

/-- What the member of the Government did with the proposed competence profile. -/
inductive ProfileAction
  /-- a) homologates -/
  | homologates
  /-- b) alters, with express reasons -/
  | altersFundamented
  /-- an alteration without express reasons (neither a) nor b)) -/
  | altersUnfundamented
  deriving DecidableEq, Repr

/-- Outcome for the profile. -/
inductive ProfileOutcome | homologated | altered | tacitlyHomologated
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 18 n.º 5 and n.º 6 (vigor 2015-10-01); DL 4/2015 [anexo]
art. 87 b), c) and f) (vigor 1900-01-01). Within 20 working days of the presentation of the
proposal, the member of the Government homologates it or alters it with express reasons; otherwise
it is tacitly homologated.

`response` is the action and its date. The outcome is the one after the 20 days. -/
def profileOutcome (C : Cal) (apresentacao : Date) (response : Option (Date × ProfileAction)) :
    ProfileOutcome :=
  match response with
  | some (d, a) =>
    if d.toDays ≤ cpaEnd C false apresentacao.toDays 20 then
      match a with
      | .homologates => .homologated
      | .altersFundamented => .altered
      | .altersUnfundamented => .tacitlyHomologated
    else .tacitlyHomologated
  | none => .tacitlyHomologated

/-- The profile is altered only by a reasoned alteration within the 20 working days. -/
theorem altered_iff (C : Cal) (p : Date) (r : Option (Date × ProfileAction)) :
    profileOutcome C p r = .altered ↔
      ∃ d, r = some (d, .altersFundamented) ∧ d.toDays ≤ cpaEnd C false p.toDays 20 := by
  rcases r with _ | ⟨d, a⟩
  · simp [profileOutcome]
  · cases a <;> by_cases h : d.toDays ≤ cpaEnd C false p.toDays 20 <;> simp [profileOutcome, h]

/-! ## Art. 19 — selection and appointment for superior posts -/

/-- Working days of publicity of the concurso (art. 19 n.º 1). -/
def superiorPublicityDays : Nat := 10

/-- The publicity given to a concurso for a superior post. -/
structure SuperiorPublicity where
  bep : Bool
  governmentPlatform : Bool
  otherPlatforms : Nat
  /-- first and last day on which the notice is on all of them -/
  primeiroDia : Date
  ultimoDia : Date
  indicatesRequirementsProfileMethods : Bool
  avaliacaoCurricular : Bool
  entrevista : Bool

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 1 (vigor 2015-10-01); DL 4/2015 [anexo] art. 87 b)
and c) (vigor 1900-01-01). The concurso is published on the BEP, the government's electronic
platform and at least two other platforms for 10 working days, with the requirements, profile and
methods, and always uses curriculum evaluation and an evaluation interview. -/
def SuperiorPublicity.valid (C : Cal) (p : SuperiorPublicity) : Bool :=
  p.bep && p.governmentPlatform && decide (2 ≤ p.otherPlatforms) &&
    decide (cpaEnd C false p.primeiroDia.toDays superiorPublicityDays ≤ p.ultimoDia.toDays) &&
    p.indicatesRequirementsProfileMethods && p.avaliacaoCurricular && p.entrevista

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 4 and n.º 5 (vigor 2015-10-01). A holder of the post immediately below, in
office in the service at the publication date and meeting art. 18, is automatically on the list of candidates, unless
they asked the jury, before the interview, to be excluded. -/
def automaticCandidate (inOfficeAtPublication meetsArt18 askedExclusionBeforeInterview : Bool) : Bool :=
  inOfficeAtPublication && meetsArt18 && !askedExclusionBeforeInterview

/-- Members of the jury of art. 19 n.º 6: the President of the Commission (or designee), a permanent member, a
non-permanent member and a co-opted expert. -/
def superiorJurySize : Nat := 4

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 6 a) (vigor 2015-10-01). The jury is chaired by the president of the
Commission, who has the casting vote: `yes` and `no` count the votes; on a tie the chair's vote decides. -/
def juryDecides (yes no : Nat) (chairYes : Bool) : Bool :=
  if yes = no then chairYes else decide (no < yes)

/-- With the four members, the casting vote matters exactly on a 2-2 tie. -/
theorem casting_vote_matters_iff (yes no : Nat) (h : yes + no = superiorJurySize) :
    juryDecides yes no true ≠ juryDecides yes no false ↔ yes = 2 ∧ no = 2 := by
  unfold superiorJurySize at h
  by_cases e : yes = no
  · simp [juryDecides, e]
    omega
  · simp [juryDecides, e]
    omega

/-- Number of candidates in the jury's proposal of designation (art. 19 n.º 8). -/
def proposalSize : Nat := 3

/-- What the member of the Government may do when the concurso does not give three candidates (n.º 9). -/
inductive Next | designateFromProposal | repeatNotice | recruitByChoice
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 8, n.º 9 and n.º 11 (vigor 2015-10-01). The jury proposes three candidates.
If there are not enough candidates, or the concurso is deserted, the notice is repeated; if the same happens again the
member of the Government may recruit by choice among those who meet the profile (after a non-binding evaluation by the
Commission). `repeated` says whether the notice was already repeated. -/
def nextStep (candidates : Nat) (repeated : Bool) : Next :=
  if proposalSize ≤ candidates then .designateFromProposal
  else if repeated then .recruitByChoice else .repeatNotice

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 10 and n.º 11 (vigor 2015-10-01); DL 4/2015 [anexo]
art. 87 b), c) and f) (vigor 1900-01-01). Candidates of the proposal who drop out in the 20
working days after its presentation.

`none`: n.º 10 does not apply (nobody dropped out in that
time); `some true`: the member of the Government may ask the jury for other candidates, and the
jury can indicate them; `some false`: it cannot, and n.º 9 applies (`nextStep`). -/
def withdrawalReplacement (C : Cal) (apresentacao : Date) (desistencia : Option Date)
    (juryCanReplace : Bool) : Option Bool :=
  match desistencia with
  | some d =>
    if apresentacao.toDays ≤ d.toDays ∧ d.toDays ≤ cpaEnd C false apresentacao.toDays 20 then
      some juryCanReplace
    else none
  | none => none

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 12 (vigor 2015-10-01); DL 4/2015 [anexo] art. 87 b), c)
and f) (vigor 1900-01-01). The post is filled by despacho within 45 working days of receiving the
proposal of n.º 8 or n.º 10, by commission of 5 years, renewable once by an equal period without
concurso. -/
def superiorDespachoInTime (C : Cal) (rececao despacho : Date) : Bool :=
  decide (despacho.toDays ≤ cpaEnd C false rececao.toDays 45)

/-- Proposal received on 2 March 2026: the 45 working days end on 6 May, 65 days later. -/
theorem despacho_em_dias_uteis :
    superiorDespachoInTime pt ⟨2026, 3, 2⟩ ⟨2026, 5, 6⟩ = true ∧
    superiorDespachoInTime pt ⟨2026, 3, 2⟩ ⟨2026, 5, 7⟩ = false := by decide +kernel

/-- Years of the commission for superior posts. -/
def superiorCommissionYears : Nat := 5

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 14 (vigor 2015-10-01); DL 47344/1966 [anexo] art. 279
c) (vigor 1900-01-01). The commission that began at `inicio`, with its renewals, may not exceed 10
consecutive years in total: its last day is at most the 10th anniversary. -/
def commissionWithinCap (inicio fim : Date) : Bool := decide (fim ≤ addMonths inicio 120)

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 14 (vigor 2015-10-01). Appointment to the same post
of the same service after the end (`fim`) of the last commission: once the 10 consecutive years
are used up (`dezAnosEsgotados`), only when five years have passed. -/
def mayReappoint (dezAnosEsgotados : Bool) (fim designacao : Date) : Bool :=
  !dezAnosEsgotados || decide (addMonths fim 60 < designacao)

/-- The other reading of art. 19 n.º 14: the five years follow the end of any commission. -/
def mayReappointAfterAny (fim designacao : Date) : Bool := decide (addMonths fim 60 < designacao)

/-- One commission of five years that ended on 2 March 2026: the holder may win the concurso of the
following year in the first reading and not in the second. After 10 years the two agree. -/
theorem reappointment_readings_differ :
    mayReappoint false ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ = true ∧
    mayReappointAfterAny ⟨2026, 3, 2⟩ ⟨2027, 3, 2⟩ = false ∧
    ∀ fim d, mayReappoint true fim d = mayReappointAfterAny fim d := by
  refine ⟨by decide, by decide, fun fim d => ?_⟩
  simp [mayReappoint, mayReappointAfterAny]

/-- Five-year terms fit the ten-year cap exactly twice: the first appointment and one renewal. -/
theorem at_most_two_terms (t : Date) (hv : t.valid = true) (n : Nat) :
    commissionWithinCap t (addMonths t (n * (12 * superiorCommissionYears))) = true ↔ n ≤ 2 := by
  have hm : 1 ≤ t.m ∧ t.m ≤ 12 := by
    simp only [Date.valid, Bool.and_eq_true, decide_eq_true_eq] at hv
    omega
  have hd (y m : Nat) : Date.daysInMonth y m ≤ 31 := by
    unfold Date.daysInMonth
    split <;> (try split) <;> omega
  have ano (k : Nat) : (t.m - 1 + k * 60) / 12 = 5 * k ∧ (t.m - 1 + k * 60) % 12 = t.m - 1 := by
    omega
  have h1 := hd (t.y + 5 * n) (t.m - 1 + 1)
  have h2 := hd (t.y + 5 * 2) (t.m - 1 + 1)
  have chave (a b : Date) : a ≤ b ↔ a.key ≤ b.key := Iff.rfl
  simp only [commissionWithinCap, superiorCommissionYears, decide_eq_true_eq, chave]
  simp only [addMonths, Date.key, ano n, show 12 * 5 = 60 from rfl, show 120 = 2 * 60 from rfl,
    ano 2]
  constructor
  · intro h
    omega
  · intro h
    rcases Nat.lt_or_eq_of_le h with h | h
    · omega
    · subst h
      exact Nat.le_refl _

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 13 (vigor 2015-10-01). No designation to a superior post between the
convocation of elections to the Assembleia da República (or the Government's demission) and the investiture of the new
Government. `investiture = none` means not yet invested. -/
def designationBarred (designation start : Date) (investiture : Option Date) : Bool :=
  decide (start.toDays ≤ designation.toDays) &&
    match investiture with
    | none => true
    | some i => decide (designation.toDays < i.toDays)

/-- Source: Lei 2/2004 [decreto] art. 19 n.º 15 (vigor 2015-10-01). The appointment takes effect on the date of the
despacho unless another date is expressly fixed. -/
def effectiveDate (despacho : Date) (fixed : Option Date) : Date := fixed.getD despacho

/-! ## Art. 20 — intermediate posts: recruitment area -/

/-- Source: Lei 2/2004 [decreto] art. 20 n.º 1 and n.º 2 (vigor 2011-12-23). Years of experience in
functions needing a licenciatura: 6 for grau 1 and 4 for grau 2. `none` from grau 3 on, where the
organic act of the service sets the requirements. -/
def intermediateExperienceYears : Nat → Option Nat
  | 1 => some 6
  | 2 => some 4
  | _ => none

/-- What makes a candidate to an intermediate post qualified (art. 20 n.ºs 1, 3 and 4). -/
inductive Habilitacao
  /-- n.º 1 -/
  | licenciatura
  /-- n.º 3: a higher course that does not give the licenciatura -/
  | cursoSuperiorSemLicenciatura
  /-- n.º 4: no higher course -/
  | semCursoSuperior
  deriving DecidableEq, Repr

/-- The extensions of the area of recruitment of art. 20 n.ºs 3 and 4 that cover the candidate. -/
structure Alargamento where
  /-- n.º 3: the unit's competences are essentially ensured by careers of grau 3 of functional
  complexity with a specific activity, and the candidate is in one of them -/
  carreiraDaUnidade : Bool
  /-- n.º 4: the organic law expressly provides for it, and the candidate is in a specific career of
  the service -/
  carreiraEspecifica : Bool

/-- Source: Lei 2/2004 [decreto] art. 20 n.ºs 1, 3 and 4 (vigor 2011-12-23). The licenciatura, or an
extension that does without it: n.º 3 still asks for a higher course, n.º 4 («ainda que não
possuidores de curso superior») does not. -/
def habilitacaoSuficiente (a : Alargamento) : Habilitacao → Bool
  | .licenciatura => true
  | .cursoSuperiorSemLicenciatura => a.carreiraDaUnidade || a.carreiraEspecifica
  | .semCursoSuperior => a.carreiraEspecifica

/-- Source: Lei 2/2004 [decreto] art. 20 n.ºs 1 to 4 (vigor 2011-12-23). A candidate to an
intermediate post. Grau 1 or 2: a public employee under a contract or designation of indefinite
term, qualified, with the years of experience of the grau, and (judgment input) technical
competence and aptitude. Grau 3 or below: whoever meets the requirements of the organic act
(`cumpreDiplomaOrganico`). -/
def eligibleIntermediate (grau : Nat) (publicEmployeeIndefinite : Bool) (h : Habilitacao)
    (a : Alargamento) (experienceYears : Nat) (competent cumpreDiplomaOrganico : Bool) : Bool :=
  match intermediateExperienceYears grau with
  | some anos => publicEmployeeIndefinite && habilitacaoSuficiente a h &&
      decide (anos ≤ experienceYears) && competent
  | none => cumpreDiplomaOrganico

/-- Without the licenciatura, a candidate to a post of grau 1 or 2 is only admitted by one of the
two extensions. -/
theorem sem_licenciatura_so_por_alargamento (g : Nat) (p : Bool) (h : Habilitacao) (e : Nat)
    (c o : Bool) (hg : g = 1 ∨ g = 2) (hl : h ≠ .licenciatura) :
    eligibleIntermediate g p h ⟨false, false⟩ e c o = false := by
  rcases hg with rfl | rfl <;> cases h <;>
    simp_all [eligibleIntermediate, intermediateExperienceYears, habilitacaoSuficiente]

/-- A higher course without licenciatura in a career of the unit (n.º 3), and a post of grau 3 whose
organic act asks for less than four years (n.º 2). -/
example :
    eligibleIntermediate 2 true .cursoSuperiorSemLicenciatura ⟨true, false⟩ 10 true false = true ∧
    eligibleIntermediate 3 true .licenciatura ⟨false, false⟩ 2 true true = true := by decide

/-- Source: Lei 2/2004 [decreto] art. 20 n.º 5 (vigor 2011-12-23). A person without a public bond may be recruited, in a
subsequent concurso, only if the first was deserted or no candidate could be designated (art. 21 n.º 7), the candidate is a
licenciado meeting the n.º 1 requirements, and a) the service asked with reasons, b) the annual quota allows it, c) the
member of the Government responsible for public administration authorised. -/
def externalIntermediateRecruitment (firstDesertedOrNoneDesignable licenciadoMeetsN1 requestedWithReasons withinQuota
    authorised : Bool) : Bool :=
  firstDesertedOrNoneDesignable && licenciadoMeetsN1 && requestedWithReasons && withinQuota && authorised

/-! ## Art. 21 — intermediate posts: selection and appointment -/

/-- Working days of publicity of a concurso for an intermediate post (art. 21 n.º 1). -/
def intermediatePublicityDays : Nat := 10

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 1 (vigor 2011-12-23); DL 4/2015 [anexo] art. 87 b)
and c) (vigor 1900-01-01). The concurso is published on the BEP for 10 working days (from
`primeiroDia` to `ultimoDia`) with the requirements, the profile, the jury and the methods, which
necessarily include a final phase of public interviews. -/
def intermediatePublicityValid (C : Cal) (onBep : Bool) (primeiroDia ultimoDia : Date)
    (indications publicInterviews : Bool) : Bool :=
  onBep && indications && publicInterviews &&
    decide (cpaEnd C false primeiroDia.toDays intermediatePublicityDays ≤ ultimoDia.toDays)

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 3 and n.º 4 (vigor 2011-12-23). Composition of the jury. For grau 1 and 2
(n.º 3): the superior-1 holder (or designee) presiding, a dirigente of equal or higher level and grau from another
service, and an expert designated by a higher-education establishment or a public professional association. For grau 3
and below (n.º 4): the superior-1 holder (or designee) presiding and two dirigentes of equal or higher level and grau,
one from the service and one from another. The booleans say whether each member requirement is met. -/
def juryValid (grau : Nat) (presidedBySuperior1 externalDirigenteOk expertOk internalDirigenteOk : Bool) : Bool :=
  if grau ≤ 2 then presidedBySuperior1 && externalDirigenteOk && expertOk
  else presidedBySuperior1 && internalDirigenteOk && externalDirigenteOk

/-- Number of members of the jury (art. 21 n.º 3 and n.º 4): three in both cases. -/
def intermediateJurySize : Nat := 3

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 6 and n.º 7 (vigor 2011-12-23). The jury proposes one candidate, with reasons,
without ranking the others; it may also find that no candidate qualifies. -/
def juryProposalValid (proposed : Nat) (reasons : Bool) (ranksOthers : Bool) : Bool :=
  decide (proposed ≤ 1) && (decide (proposed = 0) || reasons) && !ranksOthers

/-- Years of the commission of an intermediate post (art. 21 n.º 9). -/
def intermediateCommissionYears : Nat := 3

/-- Source: Lei 2/2004 [decreto] art. 21 n.º 9 and n.º 10 (vigor 2011-12-23). Intermediate posts are filled by despacho of
the head of the service, for three years, renewable for equal periods (no cap in this article); effect from the despacho
date unless another is fixed. -/
def intermediateEffectiveDate (despacho : Date) (fixed : Option Date) : Date := fixed.getD despacho

/-! ## Arts. 22, 23, 24 — renewal -/

/-- Source: Lei 2/2004 [decreto] art. 22 n.º 1 and art. 23 n.º 1 (vigor 2011-12-23 and 2009-01-01). The holder informs the
competent member of the Government (superior posts) or the head of service (intermediate posts) of the end of the
commission at least 90 days before it ends, `advance` days. -/
def renewalNoticeOk (advance : Nat) : Bool := decide (90 ≤ advance)

/-- Source: Lei 2/2004 [decreto] art. 22 n.º 3 (vigor 2011-12-23). Renewal of a superior commission depends on the results
shown; with the report required by n.º 2. -/
def superiorRenewalAllowed (resultsSatisfactory reportDelivered : Bool) : Bool := resultsSatisfactory && reportDelivered

/-- Source: Lei 2/2004 [decreto] art. 23 n.º 2 and n.º 3 (vigor 2009-01-01). Renewal of an intermediate commission depends
on analysis of performance and results, with an activity report; for grau 2 or below the information is confirmed by the
hierarchical superior. -/
def intermediateRenewalAllowed (grau : Nat) (analysisFavourable reportDelivered confirmedBySuperior : Bool) : Bool :=
  analysisFavourable && reportDelivered && (decide (grau < 2) || confirmedBySuperior)

/-- Source: Lei 2/2004 [decreto] art. 24 n.º 1 (vigor 2011-12-23). The decision on renewal is communicated in writing at
least 60 days before the end of the commission; when it is not renewed the communication comes with the order to open the
concurso. -/
def renewalDecisionOk (advance : Nat) (renewed orderToOpenConcurso : Bool) : Bool :=
  decide (60 ≤ advance) && (renewed || orderToOpenConcurso)

/-- Source: Lei 2/2004 [decreto] art. 24 n.º 4 (vigor 2011-12-23). Gestão corrente after a non-renewal lasts at most 90
days. -/
def gestaoCorrenteOk (days : Nat) : Bool := decide (days ≤ 90)

/-! ## Art. 25 — cessation -/

/-- A request to end the commission (art. 25 n.º 1 i)). -/
structure Requerimento where
  /-- entry in the service -/
  entrada : Date
  /-- the day on which the holder asks to leave -/
  saida : Date
  indeferimento : Option Date

/-- Source: Lei 2/2004 [decreto] art. 25 n.º 1 i) (vigor 2011-12-23); DL 4/2015 [anexo] art. 87
b), c) and f) (vigor 1900-01-01). At day `hoje`, a request filed at least 60 days ahead is deemed
granted if the 30 working days from its entry have passed without a refusal. -/
def requestDeemedGranted (C : Cal) (r : Requerimento) (hoje : Date) : Bool :=
  let limite := cpaEnd C false r.entrada.toDays 30
  decide (r.entrada.toDays + 60 ≤ r.saida.toDays) && decide (limite < hoje.toDays) &&
    (match r.indeferimento with
      | some d => decide (limite < d.toDays)
      | none => true)

/-- Request of 2 March 2026: the 30 working days end on 14 April. Before that nothing is granted,
and a refusal of that day is still in time. -/
theorem deferimento_so_depois_dos_30_dias :
    let pedido (i : Option Date) : Requerimento := ⟨⟨2026, 3, 2⟩, ⟨2026, 5, 4⟩, i⟩
    requestDeemedGranted pt (pedido none) ⟨2026, 4, 14⟩ = false ∧
    requestDeemedGranted pt (pedido none) ⟨2026, 4, 15⟩ = true ∧
    requestDeemedGranted pt (pedido (some ⟨2026, 4, 14⟩)) ⟨2026, 4, 15⟩ = false := by decide +kernel

/-- Facts that may end a commission. -/
structure Cessation where
  /-- a) the commission has ended (decision of art. 24 n.º 1 taken) -/
  termReached : Bool
  /-- b) taking office and exercising another post, outside suspension or permitted accumulation -/
  otherPost : Bool
  suspensionOrAccumulation : Bool
  /-- c) extinction or reorganisation of the unit, unless the commission is expressly kept in the successor -/
  unitReorganised : Bool
  keptInSuccessor : Bool
  /-- d) cases of art. 16 n.º 7, art. 17 n.º 6 and art. 29 n.º 3 of Lei 12-A/2008 -/
  referredCases : Bool
  /-- e) despacho with reasons on one of the grounds i) to iv) -/
  despachoGround : Bool
  despachoFundamented : Bool
  /-- n.º 2: the dirigente was heard on the reasons -/
  heard : Bool
  /-- f) disciplinary sanction applied -/
  disciplinary : Bool
  /-- g) non-attendance for an imputable cause, or failure, in the course of art. 12 n.º 1 -/
  courseFailure : Bool
  /-- i) request of the holder -/
  requerimento : Option Requerimento

/-- Source: Lei 2/2004 [decreto] art. 25 n.º 1 and n.º 2 (vigor 2011-12-23). At day `hoje` the
commission has ended, by any of the facts of n.º 1.

The despacho of e) requires the dirigente's prior hearing (n.º 2). A request (i)) ends the
commission from the day asked for, once it is deemed granted. -/
def Cessation.ends (C : Cal) (hoje : Date) (c : Cessation) : Bool :=
  c.termReached
  || (c.otherPost && !c.suspensionOrAccumulation)
  || (c.unitReorganised && !c.keptInSuccessor)
  || c.referredCases
  || (c.despachoGround && c.despachoFundamented && c.heard)
  || c.disciplinary
  || c.courseFailure
  || (match c.requerimento with
      | some r => requestDeemedGranted C r hoje && decide (r.saida.toDays ≤ hoje.toDays)
      | none => false)

/-- A despacho without the prior hearing never ends the commission by itself. -/
theorem despacho_needs_hearing (C : Cal) (hoje : Date) (c : Cessation) (h : c.heard = false)
    (a : c.termReached = false) (b : c.otherPost = false) (d : c.unitReorganised = false)
    (e : c.referredCases = false) (f : c.disciplinary = false) (g : c.courseFailure = false)
    (i : c.requerimento = none) : c.ends C hoje = false := by
  simp [Cessation.ends, h, a, b, d, e, f, g, i]

/-! ## Art. 26 — indemnity -/

/-- Why the commission ended. -/
inductive EndReason | reorganisation | newManagementOrientation | other
  deriving DecidableEq, Repr

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 1 and n.º 4 (vigor 2011-12-23). The right to an indemnity exists when the
commission ended by extinction or reorganisation of the unit, or by the need for a new management orientation, the
dirigente has at least 12 consecutive months in office, and the end is not immediately followed by a new post of direction
of equal or higher level, or another public post of equal or higher remuneration level. -/
def indemnityRight (reason : EndReason) (monthsInOffice : Nat) (followedImmediatelyByEquivalent : Bool) : Bool :=
  (reason == .reorganisation || reason == .newManagementOrientation) && decide (12 ≤ monthsInOffice) &&
    !followedImmediatelyByEquivalent

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 2 and n.º 3 (vigor 2011-12-23). Indemnity in cents:
the monthly difference between the base remuneration of the post and that of the category of
origin (never negative), times the months left to the end of the commission, capped at the annual
difference including the holiday and Christmas subsidies (14 payments). `monthsLeft` are whole
months. -/
def indemnity (basePost baseOrigin : Cents) (monthsLeft : Nat) : Cents :=
  let diff := max 0 (basePost - baseOrigin)
  min (diff * monthsLeft) (diff * 14)

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 1 to n.º 4 (vigor 2011-12-23). Amount owed: zero unless the right exists. -/
def indemnityDue (reason : EndReason) (monthsInOffice : Nat) (followedImmediatelyByEquivalent : Bool)
    (basePost baseOrigin : Cents) (monthsLeft : Nat) : Cents :=
  if indemnityRight reason monthsInOffice followedImmediatelyByEquivalent then indemnity basePost baseOrigin monthsLeft else 0

/-- Source: Lei 2/2004 [decreto] art. 26 n.º 5 (vigor 2011-12-23). If, within the period the
indemnity covers, a function of n.º 4 is taken up, the dirigente repays the difference between the
months compensated and the months up to the new designation, at the monthly difference. The
indemnity received covers the months left, at most 14 (the cap of n.º 3). -/
def repayment (basePost baseOrigin : Cents) (monthsLeft monthsUntilNew : Nat) : Cents :=
  max 0 (basePost - baseOrigin) * ((min monthsLeft 14 - monthsUntilNew : Nat) : Int)

/-- The other reading of art. 26 n.º 5: the indemnity covers all the months left, even if the cap
acts, and nobody repays more than was received. -/
def repaymentByMonthsLeft (basePost baseOrigin : Cents) (monthsLeft monthsUntilNew : Nat) : Cents :=
  min (max 0 (basePost - baseOrigin) * ((monthsLeft - monthsUntilNew : Nat) : Int))
    (indemnity basePost baseOrigin monthsLeft)

/-- The indemnity never exceeds the annual difference (14 monthly differences). -/
theorem indemnity_le_annual (a b : Cents) (m : Nat) : indemnity a b m ≤ max 0 (a - b) * 14 := by
  unfold indemnity; simp only; exact Int.min_le_right _ _

/-- The cap binds exactly when at least 14 months are left (with a positive difference). -/
theorem cap_binds_iff (a b : Int) (m : Nat) (h : 0 < a - b) :
    indemnity a b m = (a - b) * 14 ↔ 14 ≤ m := by
  have hm : max 0 (a - b) = a - b := Int.max_eq_right (by omega)
  have key : ∀ k : Int, 0 < k → (min (k * m) (k * 14) = k * 14 ↔ 14 ≤ m) := by
    intro k hk
    rw [Int.min_def]
    constructor
    · intro e
      refine Classical.byContradiction fun hc => ?_
      have h14 : (m : Int) < 14 := by omega
      have := Int.mul_lt_mul_of_pos_left h14 hk
      split at e <;> omega
    · intro hc
      have h14 : (14 : Int) ≤ m := by omega
      have := Int.mul_le_mul_of_nonneg_left h14 (Int.le_of_lt hk)
      split <;> omega
  unfold indemnity
  simp only [hm]
  exact key _ h

/-- The indemnity as a number of monthly differences: the months left, at most 14. -/
theorem indemnity_eq_months (a b : Cents) (m : Nat) :
    indemnity a b m = max 0 (a - b) * ((min m 14 : Nat) : Int) := by
  have hk : 0 ≤ max 0 (a - b) := Int.le_max_left _ _
  simp only [indemnity]
  rcases Nat.le_total m 14 with h | h
  · rw [Nat.min_eq_left h]
    exact Int.min_eq_left (Int.mul_le_mul_of_nonneg_left (by omega) hk)
  · rw [Nat.min_eq_right h]
    exact Int.min_eq_right (Int.mul_le_mul_of_nonneg_left (by omega) hk)

/-- If the new function starts at once, exactly what was received is repaid, also when the cap
acts. -/
theorem repayment_full (a b : Cents) (m : Nat) : repayment a b m 0 = indemnity a b m := by
  rw [indemnity_eq_months, repayment, Nat.sub_zero]

/-- Nobody repays more than was received, and the other reading never asks for less. -/
theorem repayment_le (a b : Cents) (m n : Nat) :
    repayment a b m n ≤ repaymentByMonthsLeft a b m n ∧
      repaymentByMonthsLeft a b m n ≤ indemnity a b m := by
  have hk : 0 ≤ max 0 (a - b) := Int.le_max_left _ _
  refine ⟨Int.le_min.mpr ⟨?_, ?_⟩, Int.min_le_right _ _⟩
  · exact Int.mul_le_mul_of_nonneg_left (by omega) hk
  · rw [indemnity_eq_months]
    exact Int.mul_le_mul_of_nonneg_left (by omega) hk

/-- A difference of 1 000 € and 24 months left give 14 000 €. With a new post after two months, 12
000 € are repaid, or all the 14 000 € in the other reading. -/
example : indemnity 400000 300000 24 = 1400000 ∧ repayment 400000 300000 24 2 = 1200000 ∧
    repaymentByMonthsLeft 400000 300000 24 2 = 1400000 := by decide

/-! ## Art. 26-A — suspension -/

/-- Source: Lei 2/2004 [decreto] art. 26-A n.º 1 (vigor 2011-12-23). The commission of a grau-2 superior holder or of an
intermediate holder is suspended when designated for a cabinet of a member of the Government (or equivalent) or in
substitution. -/
def suspends (level : Level) (grau : Nat) (cabinetOrEquivalent inSubstitution : Bool) : Bool :=
  ((level == .superior && grau == 2) || level == .intermedia) && (cabinetOrEquivalent || inSubstitution)

/-- Source: Lei 2/2004 [decreto] art. 26-A n.º 2 (vigor 2011-12-23). The suspension lasts four years (48 months) or as
long as the other post or function lasts, if shorter. -/
def suspensionMonths (otherFunctionMonths : Nat) : Nat := min 48 otherFunctionMonths

/-- The suspension never exceeds four years. -/
theorem suspension_le_four_years (n : Nat) : suspensionMonths n ≤ 48 := Nat.min_le_left _ _

/-- A grau-1 superior holder is never suspended by this article. -/
theorem grau1_superior_not_suspended (a b : Bool) : suspends .superior 1 a b = false := by simp [suspends]

/-! ## Art. 27 — designation in substitution -/

/-- Source: Lei 2/2004 [decreto] art. 27 n.º 1 and n.º 2 (vigor 2015-10-01). A post may be held in substitution when the
holder's absence or impediment is expected to last more than 60 days, or when the post is vacant; the substitute must meet
all the legal requirements of the post except the concurso. -/
def mayDesignateSubstitute (vacant : Bool) (absentOrImpeded : Bool) (expectedDays : Nat) (meetsRequirementsExceptConcurso : Bool) :
    Bool :=
  (vacant || (absentOrImpeded && decide (60 < expectedDays))) && meetsRequirementsExceptConcurso

/-- The time between the convocation of elections (or the Government's demission) and the
investiture of the new Government, `none` if there is none yet. -/
structure PausaEleitoral where
  inicio : Date
  investidura : Option Date

/-- Working days after `s` and before `e`. -/
def diasUteisEntre (C : Cal) (s e : Nat) : Nat :=
  ((List.range (e - s - 1)).filter fun i => C.biz (s + 1 + i)).length

/-- Source: Lei 2/2004 [decreto] art. 27 n.ºs 4 and 5 (vigor 2015-10-01); DL 4/2015 [anexo] art.
87 b), c) and f) (vigor 1900-01-01). Last day of the 45 working days after the jury's proposal;
`none` while the pause goes on. After the investiture run the days that were left or, with
`recomeca`, all 45. -/
def fimPrazoDesignacao (C : Cal) (recomeca : Bool) (proposta : Date)
    (pausa : Option PausaEleitoral) : Option Nat :=
  let semPausa := cpaEnd C false proposta.toDays 45
  match pausa with
  | none => some semPausa
  | some p =>
    if semPausa < p.inicio.toDays then some semPausa
    else p.investidura.map fun i =>
      cpaEnd C false (max proposta.toDays i.toDays)
        (45 - if recomeca then 0 else diasUteisEntre C proposta.toDays p.inicio.toDays)

/-- The facts of a designation in substitution. -/
structure Substituicao where
  titularRetomou : Bool
  /-- the date of the vacancy; `none` if the holder is only absent or impeded -/
  vacatura : Option Date
  procedimentoEmCurso : Bool
  /-- delivery of the jury's proposal of art. 19 n.º 8 -/
  proposta : Option Date
  designacao : Option Date
  pausa : Option PausaEleitoral
  /-- decision of the competent entity, or request of the substitute already granted -/
  decisaoOuPedidoDeferido : Bool

/-- Source: Lei 2/2004 [decreto] art. 27 n.ºs 4 and 5 (vigor 2015-10-01). At day `hoje` the 45
working days after the proposal have passed and nobody was designated within them. -/
def Substituicao.semDesignacaoEmPrazo (C : Cal) (recomeca : Bool) (s : Substituicao) (hoje : Date) :
    Bool :=
  match s.proposta.bind (fimPrazoDesignacao C recomeca · s.pausa) with
  | some fim => decide (fim < hoje.toDays) && s.designacao.all fun d => decide (fim < d.toDays)
  | none => false

/-- Source: Lei 2/2004 [decreto] art. 27 n.º 3, n.º 4 and n.º 6 (vigor 2015-10-01). At day `hoje`
the substitution has ended: the holder resumed; or 90 days have passed since the vacancy with no
procedure to name a new holder under way; or there is one, and nobody was designated in time after
the jury's proposal, whatever the age of the vacancy; or by decision or granted request. -/
def substitutionEnds (C : Cal) (recomeca : Bool) (s : Substituicao) (hoje : Date) : Bool :=
  s.titularRetomou
  || (!s.procedimentoEmCurso && s.vacatura.any fun v => decide (v.toDays + 90 < hoje.toDays))
  || (s.procedimentoEmCurso && s.semDesignacaoEmPrazo C recomeca hoje)
  || s.decisaoOuPedidoDeferido

/-- While a procedure is under way and the jury has not yet proposed, a substitution in a vacancy does not end merely by
passing 90 days. -/
theorem substitution_vs_gestao_corrente (C : Cal) (r : Bool) (v hoje : Date)
    (p : Option PausaEleitoral) :
    substitutionEnds C r ⟨false, some v, true, none, none, p, false⟩ hoje = false := by
  simp [substitutionEnds, Substituicao.semDesignacaoEmPrazo]

/-- Once the 45 working days have run after the proposal and no designation was made, the
substitution ends, whatever the date of the vacancy. -/
theorem substitution_ends_after_45 (C : Cal) (r : Bool) (v : Option Date) (proposta hoje : Date)
    (h : cpaEnd C false proposta.toDays 45 < hoje.toDays) :
    substitutionEnds C r ⟨false, v, true, some proposta, none, none, false⟩ hoje = true := by
  simp [substitutionEnds, Substituicao.semDesignacaoEmPrazo, fimPrazoDesignacao, h]

/-- Vacancy of 16 February 2026 and proposal of 2 March: the substitution ends on 7 May, after 80
days. Without a procedure it goes on to the 90th day, 17 May. -/
theorem substituicao_exemplos :
    let s (emCurso : Bool) (proposta : Option Date) : Substituicao :=
      ⟨false, some ⟨2026, 2, 16⟩, emCurso, proposta, none, none, false⟩
    substitutionEnds pt false (s true (some ⟨2026, 3, 2⟩)) ⟨2026, 5, 6⟩ = false ∧
    substitutionEnds pt false (s true (some ⟨2026, 3, 2⟩)) ⟨2026, 5, 7⟩ = true ∧
    substitutionEnds pt false (s false none) ⟨2026, 5, 17⟩ = false ∧
    substitutionEnds pt false (s false none) ⟨2026, 5, 18⟩ = true := by decide +kernel

/-- Proposal of 2 March 2026, elections called on the 16th and investiture on 1 June: nine working
days had run. The other 36 end on 23 July, and all 45 on 5 August. -/
theorem pausa_leituras_diferem :
    let fim (recomeca : Bool) := fimPrazoDesignacao pt recomeca ⟨2026, 3, 2⟩
      (some ⟨⟨2026, 3, 16⟩, some ⟨2026, 6, 1⟩⟩)
    fim false = some (Date.toDays ⟨2026, 7, 23⟩) ∧ fim true = some (Date.toDays ⟨2026, 8, 5⟩) := by
  decide +kernel

/-! ## Art. 33 — secretariat -/

/-- The secretariat staff of a holder. -/
structure Secretariado where
  nivel : Level
  grau : Nat
  /-- designation by despacho of the holder -/
  designacao : Date
  /-- «com o seu acordo»: the employee agrees with the designation -/
  acordoTrabalhador : Bool
  /-- cessation or suspension of the functions of the holder who designated -/
  fimDoTitular : Option Date
  /-- end on the initiative of the holder or of the employee -/
  iniciativa : Option Date

/-- Source: Lei 2/2004 [decreto] art. 33 n.ºs 2 to 4 (vigor 2011-12-23). At day `hoje` the
employee is in secretariat functions: only for a grau-1 superior holder, with the employee's
agreement, and until the date on which the holder ceases or is suspended, or on which either of them
puts an end to it. -/
def Secretariado.emFuncoes (s : Secretariado) (hoje : Date) : Bool :=
  s.nivel == .superior && s.grau == 1 && s.acordoTrabalhador && decide (s.designacao ≤ hoje) &&
    s.fimDoTitular.all (fun d => decide (hoje < d)) && s.iniciativa.all fun d => decide (hoje < d)

/-- The functions never outlast those of the holder who designated the employee. -/
theorem secretariado_cessa_com_titular (s : Secretariado) (fim hoje : Date)
    (h : s.fimDoTitular = some fim) (hf : fim ≤ hoje) : s.emFuncoes hoje = false := by
  have : ¬ hoje < fim := Nat.not_lt.mpr hf
  simp [Secretariado.emFuncoes, h, this]

end Law.Acts.Lei_2_2004.P001
