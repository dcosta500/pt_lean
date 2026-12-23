import Law.Common

/-!
# Decreto 494-A/1975, batch 007: Serviço Nacional de Ambulâncias (SNA)

management committee, staff, finance

## Articles formalized
* art. 6 (comissão de gestão): composition (president, directors, staff representative, secretary
  without vote), eligibility of the staff representative (elected in plenary, not a vogal nato),
  guests (invited by the president with the agreement of the majority of the members present, no
  vote).
* art. 7 n.º 1 n) (dispensing with tender / written contract when the charges are below 50 % of the
  limit of alínea m)) and n.º 2 (at least one meeting a week).
* art. 8 (agenda): 72 h notice for the Conselho Coordenador, 24 h for the comissão de gestão; items
  outside the agenda only if urgent or of minor importance and accepted by the president.
* art. 10 (voting): absolute majority with the president's casting vote; the quorum of n.º 3.
* art. 24 (appointment): nomination vs contract by pay letter (S and below by contract), 2-year
  provisional period and its outcome, president's 3-year renewable commission, directors in
  commission or definitive (n.º 5), counting contract time on ascending to letter R or above.
* art. 25 (public servants): 1-year commission tacitly renewed; conversion to definitive after one
  year of good service, on request; supranumerary status on return without vacancy.
* art. 27 (filling the remaining posts): the eligibility routes of n.º 1 a)–s), the n.º 2 ceiling
  for terceiros-oficiais without the liceu course, the n.º 3 internship, the career-transfer rules
  of n.ºs 4–6.
* art. 31 (revenue): 1 % on premiums of the listed insurance branches, collected with the premium;
  deposit during the second month after collection; documents within the following 10 days; Finance
  communication by 31 March / 30 September.
* art. 33 n.ºs 1, 2, 4 (budget by 30 November for the next year; report and accounts by 30 April for
  the previous year).
* art. 35 n.º 2 (payments above 5000$00, and all staff pay, by cheque or payment order).

## Modelling choices and readings
* Pay letters: the annex with the staff table is "(ver documento original)" in the DB, so the letter
  of each category is a parameter. Letters are uppercase `Char`s; A is the top of the scale, so
  "igual ou inferior à letra S" means a letter at or after S in the alphabet, "igual ou superior à
  letra R" a letter at or before R, and "até à letra L, inclusive" a letter at or after L.
* Art. 6/15: the number of directors is an input (art. 15 n.º 2 lets one director head several
  directorates, so 1–4). Vogais natos are read as the president and the directors.
* Art. 10 n.º 1 "maioria absoluta" is read as more votes for than against among votes cast (reading
  A); the tie rule then makes the outcome total. Reading B (more than half of the voting members
  present) is also given; they differ only when there are abstentions (`art10_readings_differ`).
  Art. 10 n.º 3 "maioria simples dos membros" is read as a quorum (more than half of the voting
  members present); the secretary does not count (art. 6 n.º 1).
* Money: escudos in centavos (`Cents`), so 5000$00 = 500 000. The 1 % of art. 31 is exact in 10⁻⁵
  centavo (`Law.scaled`, 1 % = 1000).
* Art. 31 n.ºs 3–4: collection in month m ⇒ deposit at the latest on the last day of month m+2; the
  duplicate and list at the latest on day 10 of month m+3 ("nos dez dias seguintes ao termo").
* Art. 27: judgment terms ("adequado", "reconhecidas condições", "bom e efectivo serviço",
  "conhecimentos adequados") are `Bool` inputs. "De preferência" clauses are preferences among
  eligible candidates, not eligibility conditions, and are not modelled. Years in the category are
  whole years of good and effective service.

## Findings
None.

## Notes (not findings)
* With four directors the committee has six voting members, so ties are reachable and the casting
  vote of art. 10 n.º 1 is not dead (`art10_tie_reachable`).
* Art. 24 n.ºs 1 and 6 fit together: every post filled by nomination is at letter R or above
  (`art24_nomination_iff_at_or_above_R`), so n.º 6 covers exactly the contract-to-nomination
  ascents.
* Art. 31: for every collection month the insurers' document deadline (n.º 4) falls on or before the
  Finance communication deadline for that semester (n.º 5) (`art31_docs_before_mf_h1`,
  `art31_docs_before_mf_h2`).
* Art. 27 n.º 2: a terceiro-oficial who entered from escriturário-dactilógrafo without the liceu
  course can never be eligible for primeiro-oficial through f) (`art27_n2_blocks_primeiro`).
* Art. 7 n.º 1 n) refers to "o valor limite referido na alínea anterior"; alínea m) only refers to
  the legal limits for autonomous services, so the limit is a parameter.

## Left out
art. 6 n.º 2 (legal substitutes), art. 7 n.º 1 a)–m), o), p) (competences, no decidable condition),
art. 8 n.ºs 2–3 (rights to documents and discretionary agenda insertion), art. 10 n.º 2 (dissent in
the minutes), art. 31 n.º 1 b)–e) (other revenue, no amount), art. 33 n.º 3 (supplementary budgets),
art. 35 n.º 1 (permanent fund).
-/

namespace Law.Acts.Decreto_494_A_1975.P007

open Law

/-! ## Art. 6 — comissão de gestão -/

/-- Source: Decreto 494-A/1975 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Voting members of the
comissão de gestão: president + directors + staff representative (the secretary has no vote). -/
def votingMembers (directors : Nat) : Nat := 1 + directors + 1

/-- Source: Decreto 494-A/1975 [decreto] art. 6 n.º 1 (vigor 1900-01-01). Total membership including
the secretary (who has no vote). -/
def totalMembers (directors : Nat) : Nat := votingMembers directors + 1

/-- Source: Decreto 494-A/1975 [decreto] art. 6 n.º 3 (vigor 1900-01-01). The staff representative
(and substitute) must be elected in plenary and may not be a vogal nato (the president or a
director). -/
def staffRepEligible (electedInPlenary isVogalNato : Bool) : Bool :=
  electedInPlenary && !isVogalNato

/-- Source: Decreto 494-A/1975 [decreto] art. 6 n.º 4 (vigor 1900-01-01). A guest may attend
(without vote) if invited by the president after agreement of the majority of the members
present. -/
def guestMayAttend (invitedByPresident : Bool) (agreeing present : Nat) : Bool :=
  invitedByPresident && decide (2 * agreeing > present)

/-- Source: Decreto 494-A/1975 [decreto] art. 6 n.º 4 (vigor 1900-01-01). Guests never vote. -/
def guestVotes : Bool := false

/-! ## Art. 7 -/

/-- Source: Decreto 494-A/1975 [decreto] art. 7 n.º 1 n) (vigor 1900-01-01). The committee may
dispense with public/limited tender and the written contract only when the charges are below 50 % of
the alínea m) limit (`limit` is a parameter). Exact: `charges < limit / 2` ⇔
`2 * charges < limit`. -/
def mayDispenseFormalities (charges limit : Cents) : Bool := decide (2 * charges < limit)

/-- Source: Decreto 494-A/1975 [decreto] art. 7 n.º 2 (vigor 1900-01-01). The committee meets at
least once a week. -/
def weeklyMeetingCompliant (meetingsInWeek : Nat) : Bool := decide (meetingsInWeek ≥ 1)

/-- Exactly at half the limit the dispensation is no longer available (strict "inferior"). -/
theorem art7_half_limit_excluded (l : Cents) : mayDispenseFormalities l (2 * l) = false := by
  simp [mayDispenseFormalities]

/-! ## Art. 8 — agenda -/

inductive Organ | conselhoCoordenador | comissaoGestao
  deriving DecidableEq, Repr

/-- Source: Decreto 494-A/1975 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Minimum notice (hours) for
distributing the agenda: 72 h for the Conselho Coordenador, 24 h for the comissão de gestão. -/
def agendaNoticeHours : Organ → Nat
  | .conselhoCoordenador => 72
  | .comissaoGestao => 24

/-- Source: Decreto 494-A/1975 [decreto] art. 8 n.º 1 (vigor 1900-01-01). The agenda was distributed
in time. -/
def agendaInTime (o : Organ) (hoursBefore : Nat) : Bool :=
  decide (hoursBefore ≥ agendaNoticeHours o)

/-- Source: Decreto 494-A/1975 [decreto] art. 8 n.º 4 (vigor 1900-01-01). An item outside the agenda
may be dealt with before the order of the day if urgent or of minor importance and the president
accepts. -/
def offAgendaAllowed (urgent minor presidentAccepts : Bool) : Bool :=
  (urgent || minor) && presidentAccepts

/-- Notice valid for the Conselho Coordenador is always valid for the comissão de gestão. -/
theorem art8_cc_notice_suffices (h : Nat) (hc : agendaInTime .conselhoCoordenador h = true) :
    agendaInTime .comissaoGestao h = true := by
  simp [agendaInTime, agendaNoticeHours] at *; omega

/-! ## Art. 10 — voting -/

/-- Source: Decreto 494-A/1975 [decreto] art. 10 n.º 3 (vigor 1900-01-01). Quorum (reading: more
than half of the voting members present). -/
def quorum (votingMembersTotal present : Nat) : Bool := decide (2 * present > votingMembersTotal)

/-- Source: Decreto 494-A/1975 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Reading A: passes with
more votes for than against; on a tie the president's casting vote decides. Requires the n.º 3
quorum. -/
def passesA (members present yes no : Nat) (presidentYes : Bool) : Bool :=
  quorum members present &&
    (if yes > no then true else if yes = no then presidentYes else false)

/-- Source: Decreto 494-A/1975 [decreto] art. 10 n.º 1 (vigor 1900-01-01). Reading B: absolute
majority of the voting members present; on a tie (for = against) the casting vote decides. -/
def passesB (members present yes no : Nat) (presidentYes : Bool) : Bool :=
  quorum members present &&
    (if 2 * yes > present then true else if yes = no then presidentYes else false)

/-- With four directors (six voting members, all present) a 3–3 tie is possible, so the casting vote
matters. -/
theorem art10_tie_reachable :
    passesA (votingMembers 4) 6 3 3 true = true ∧
    passesA (votingMembers 4) 6 3 3 false = false := by decide

/-- The readings differ when abstentions exist: 6 present, 2 for, 1 against, 3 abstain. -/
theorem art10_readings_differ :
    passesA (votingMembers 4) 6 2 1 false = true ∧
    passesB (votingMembers 4) 6 2 1 false = false := by decide

/-- Without abstentions (yes + no = present) the two readings coincide. -/
theorem art10_readings_agree_no_abstention (m p y n : Nat) (b : Bool) (h : y + n = p) :
    passesA m p y n b = passesB m p y n b := by
  unfold passesA passesB
  by_cases h1 : y > n
  · have : 2 * y > p := by omega
    simp [h1, this]
  · have : ¬ (2 * y > p) := by omega
    simp [h1, this]

/-! ## Art. 24 — appointment -/

/-- Pay letter of a category (A = top). The staff table is not in the DB, so letters are
parameters. -/
abbrev Letter := Char

inductive Provision | nomination | contract
  deriving DecidableEq, Repr

/-- Source: Decreto 494-A/1975 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Posts at letter S or
below are filled by contract, all others by nomination. -/
def provisionMode (l : Letter) : Provision :=
  if l.toNat ≥ 'S'.toNat then .contract else .nomination

/-- Source: Decreto 494-A/1975 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Months of provisional
nomination. -/
def provisionalMonths : Nat := 24

/-- Source: Decreto 494-A/1975 [decreto] art. 24 n.º 6 (vigor 1900-01-01). Contract time counts
towards the definitive nomination when the official ascends to a post at letter R or above. -/
def countsContractTime (newLetter : Letter) : Bool := decide (newLetter.toNat ≤ 'R'.toNat)

inductive ProvisionalOutcome | pending | definitive | dismissed
  deriving DecidableEq, Repr

/-- Source: Decreto 494-A/1975 [decreto] art. 24 n.ºs 2, 3, 6 (vigor 1900-01-01). Outcome of the
provisional nomination after `monthsServed`: once the 2 years (plus counted contract time, n.º 6)
are complete, definitive if aptitude was shown, otherwise dismissal (exoneração). -/
def provisionalOutcome (newLetter : Letter) (monthsServed contractMonths : Nat) (aptitude : Bool) :
    ProvisionalOutcome :=
  let counted := monthsServed + (if countsContractTime newLetter then contractMonths else 0)
  if counted < provisionalMonths then .pending
  else if aptitude then .definitive else .dismissed

/-- Source: Decreto 494-A/1975 [decreto] art. 24 n.º 4 (vigor 1900-01-01). The president serves in
commission for three years, renewable for equal periods: end (in months) after `renewals`
renewals. -/
def presidentTermEnd (renewals : Nat) : Nat := 36 * (renewals + 1)

inductive DirectorMode | commission | definitive
  deriving DecidableEq, Repr

/-- Source: Decreto 494-A/1975 [decreto] art. 24 n.º 5 (vigor 1900-01-01). A director may be
appointed in commission or definitively; the definitive route goes through the n.ºs 2–3 provisional
period (or art. 25 for public servants). -/
def directorNeedsProvisional (m : DirectorMode) (publicServant : Bool) : Bool :=
  m == .definitive && !publicServant

/-- For uppercase letters, nomination posts are exactly those at R or above, so n.º 6 covers exactly
the ascent from a contract post to a nomination post. -/
theorem art24_nomination_iff_at_or_above_R (l : Letter) :
    provisionMode l = .nomination ↔ countsContractTime l = true := by
  unfold provisionMode countsContractTime
  have hS : 'S'.toNat = 83 := rfl
  have hR : 'R'.toNat = 82 := rfl
  by_cases h : l.toNat ≥ 83
  · simp [hS, hR, h]; omega
  · simp [hS, hR, h]; omega

/-- With all contract time counted, an official with 24 months as contratado and aptitude is
definitive at once. -/
theorem art24_contract_time_counts :
    provisionalOutcome 'R' 0 24 true = .definitive ∧
    provisionalOutcome 'S' 0 24 true = .pending := by decide

/-! ## Art. 25 — public servants -/

/-- Source: Decreto 494-A/1975 [decreto] art. 25 n.º 1 (vigor 1900-01-01). Commission of one year,
tacitly renewed for equal periods: the commission is current at any month `t` (no lapse); the
current period ends at the next multiple of 12 months. -/
def commissionPeriodEnd (t : Nat) : Nat := 12 * (t / 12 + 1)

/-- Source: Decreto 494-A/1975 [decreto] art. 25 n.º 2 (vigor 1900-01-01). Conversion to definitive:
on request and after one year of good and effective service. -/
def mayConvertToDefinitive (requested goodService : Bool) (monthsService : Nat) : Bool :=
  requested && goodService && decide (monthsService ≥ 12)

/-- Source: Decreto 494-A/1975 [decreto] art. 25 n.º 3 (vigor 1900-01-01). On return to the original
service without a vacancy there, the official is supranumerary in relation to the SNA staff
table. -/
def supranumerary (returnsToOrigin vacancyAtOrigin : Bool) : Bool :=
  returnsToOrigin && !vacancyAtOrigin

/-! ## Art. 27 — filling the remaining posts -/

inductive Category
  | tec1 | tec2 | chefeSecretaria | chefeContabilidade | tesoureiro1 | tesoureiro2
  | tecAuxPrincipal | tecAux1 | tecAux2 | tecAux3 | adjuntoChefeSecretaria
  | primeiroOficial | segundoOficial | terceiroOficial | contabilista1 | contabilista2
  | montador1 | montador2 | montador3 | desenhador2 | mecElectricista1 | mecElectricista2
  | mecanicoAuto | motorista | escriturarioDactilografo | telefonista | continuo
  deriving DecidableEq, Repr

/-- Profile of a candidate for art. 27. Judgment terms are inputs. -/
structure Candidate where
  current : Option Category := none     -- current SNA category (none = outside candidate)
  yearsInCategory : Nat := 0            -- years of good and effective service in `current`
  superiorDegree : Bool := false        -- adequate higher-education course
  commercialInstitute : Bool := false   -- diploma of the institutos comerciais (adequate)
  industrialInstitute : Bool := false   -- diploma of the institutos industriais (adequate)
  internship : Bool := false            -- n.º 3 internship completed
  liceuGeral : Bool := false            -- curso geral dos liceus or equivalent
  recognizedConditions : Bool := false  -- "reconhecidas condições para o desempenho das funções"
  diplomaQualifications : Bool := false -- "as habilitações referidas neste diploma" (e)
  technicalSchool : Bool := false       -- adequate technical-school course (i)
  comercioOrLiceu : Bool := false       -- curso geral do comércio / liceus / equivalent (k)
  radioCourse : Bool := false           -- radiomontador / electricidade + radiotécnico courses (l)
  cicloPreparatorio : Bool := false     -- (p)
  compulsorySchooling : Bool := false   -- (q, s)
  licenceYears : Nat := 0               -- years since the driving licence was issued (q)
  professionalCategory : Bool := false  -- "indivíduos com categoria profissional" (o)
  mechanicsKnowledge : Bool := false    -- (o)
  professionalQualif : Bool := false    -- (r)
  enteredTerceiroWithoutLiceu : Bool := false -- n.º 2

/-- In one of `cats` now, with at least `yrs` years of good and effective service there. -/
def Candidate.servedIn (c : Candidate) (cats : List Category) (yrs : Nat) : Bool :=
  match c.current with
  | some k => cats.contains k && decide (c.yearsInCategory ≥ yrs)
  | none => false

open Law.Acts.Decreto_494_A_1975.P007.Category in
/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.º 1 a)–e) (vigor 1980-09-24). Eligibility for
the posts of these alíneas; `false` for the others, which `eligibleN1` decides. -/
def eligibleN1AtoE (target : Category) (c : Candidate) : Bool :=
  match target with
  -- a)
  | tec1 => c.superiorDegree ||
      (c.servedIn [tec2, chefeSecretaria, chefeContabilidade, tesoureiro1] 5 &&
        c.recognizedConditions)
  -- b)
  | tec2 => c.superiorDegree ||
      (c.servedIn [tecAuxPrincipal, adjuntoChefeSecretaria] 5 && c.recognizedConditions)
  -- c)
  | chefeSecretaria => c.superiorDegree || c.servedIn [primeiroOficial] 3
  -- d)
  | chefeContabilidade | tesoureiro1 =>
      c.superiorDegree || c.commercialInstitute || c.servedIn [contabilista1, tesoureiro2] 3
  -- e) "respectivamente"
  | tecAuxPrincipal | tecAux1 | tecAux2 =>
      let lower := match target with
        | tecAuxPrincipal => tecAux1 | tecAux1 => tecAux2 | _ => tecAux3
      c.superiorDegree || c.commercialInstitute || c.industrialInstitute || c.internship ||
        (c.servedIn [lower] 3 && c.diplomaQualifications)
  | _ => false

open Law.Acts.Decreto_494_A_1975.P007.Category in
/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.º 1 (vigor 1980-09-24). Eligibility for
appointment to a post (alíneas a)–s)); for n.º 2 see `eligible`. -/
def eligibleN1 (target : Category) (c : Candidate) : Bool :=
  match target with
  | tec1 | tec2 | chefeSecretaria | chefeContabilidade | tesoureiro1 | tecAuxPrincipal | tecAux1
  | tecAux2 => eligibleN1AtoE target c
  -- f)
  | primeiroOficial => c.servedIn [segundoOficial] 3
  | segundoOficial => c.servedIn [terceiroOficial] 3
  -- g)
  | contabilista1 | tesoureiro2 => c.servedIn [contabilista2] 3
  -- h)
  | montador1 => c.servedIn [montador2] 3
  | montador2 => c.servedIn [montador3] 3
  -- i)
  | desenhador2 => c.technicalSchool
  -- j)
  | tecAux3 => c.liceuGeral && c.internship
  -- k)
  | contabilista2 => c.comercioOrLiceu
  -- l)
  | montador3 => c.radioCourse || c.servedIn [mecElectricista1] 3
  -- m)
  | terceiroOficial => c.liceuGeral || c.servedIn [escriturarioDactilografo] 3
  -- n)
  | mecElectricista1 => c.servedIn [mecElectricista2] 3
  -- o)
  | mecanicoAuto => c.professionalCategory || (c.servedIn [motorista] 3 && c.mechanicsKnowledge)
  -- p)
  | escriturarioDactilografo | telefonista => c.cicloPreparatorio
  -- q) "há mais de cinco anos"
  | motorista => c.compulsorySchooling && decide (c.licenceYears > 5)
  -- r)
  | mecElectricista2 => c.professionalQualif
  -- s)
  | continuo => c.compulsorySchooling
  -- the adjunto do chefe de secretaria is not listed in n.º 1
  | adjuntoChefeSecretaria => false

open Law.Acts.Decreto_494_A_1975.P007.Category in
/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.º 2 (vigor 1980-09-24). Those who entered
terceiro-oficial from escriturário-dactilógrafo/telefonista without the liceu course cannot rise
above segundo-oficial until they have it. -/
def blockedByN2 (target : Category) (c : Candidate) : Bool :=
  c.enteredTerceiroWithoutLiceu && !c.liceuGeral &&
    [primeiroOficial, chefeSecretaria].contains target

/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.ºs 1–2 (vigor 1980-09-24). Overall
eligibility. -/
def eligible (target : Category) (c : Candidate) : Bool :=
  eligibleN1 target c && !blockedByN2 target c

/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.º 1 a) (vigor 1980-09-24). Among the técnicos de
1.ª classe one must be an electrical engineer. -/
def tec1CompositionOk (isElectricalEngineer : List Bool) : Bool := isElectricalEngineer.any id

/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.º 3 (vigor 1980-09-24). Entry into técnico
auxiliar de 1.ª, 2.ª and 3.ª classes is preceded by a paid internship. -/
def requiresInternship : Category → Bool
  | .tecAux1 | .tecAux2 | .tecAux3 => true
  | _ => false

inductive Career | administrative | technical | other
  deriving DecidableEq, Repr

/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.ºs 4–5 (vigor 1980-09-24).

Transfer between the administrative and technical careers: letter L or below, at least six months in
the category, on request, favourable opinion of the committee, to a post of equal category (equal
letter) in the other career; terceiros-oficiais only to técnico auxiliar de 3.ª; administrative →
technical requires the n.º 3 internship. Careers and letters are parameters. -/
def mayTransfer (careerOf : Category → Career) (letterOf : Category → Letter)
    (fromCat toCat : Category) (monthsInCategory : Nat)
    (requested favourable internshipDone : Bool) : Bool :=
  let cf := careerOf fromCat
  let ct := careerOf toCat
  let careersOk := (cf == .administrative && ct == .technical) ||
    (cf == .technical && ct == .administrative)
  let letterOk := decide ((letterOf fromCat).toNat ≥ 'L'.toNat)
  let sameCategory := letterOf fromCat == letterOf toCat
  let terceiroOk := fromCat != .terceiroOficial || toCat == .tecAux3
  let internshipOk := !(cf == .administrative && ct == .technical) || internshipDone
  careersOk && letterOk && decide (monthsInCategory ≥ 6) && requested && favourable &&
    (if fromCat == .terceiroOficial then terceiroOk else sameCategory) && internshipOk

/-- Source: Decreto 494-A/1975 [decreto] art. 27 n.º 6 (vigor 1980-09-24). A montador de 1.ª may
move to técnico auxiliar de 1.ª classe with six months in the category, qualifications equivalent to
técnico auxiliar de 3.ª (including the internship) and a favourable opinion of the committee. -/
def montadorMayTransfer (monthsInCategory : Nat)
    (equivQualifWithInternship favourable : Bool) : Bool :=
  decide (monthsInCategory ≥ 6) && equivQualifWithInternship && favourable

/-- n.º 2 is effective: an escriturário-route terceiro-oficial without the liceu course is never
eligible for primeiro-oficial, whatever his seniority. -/
theorem art27_n2_blocks_primeiro (c : Candidate) (h1 : c.enteredTerceiroWithoutLiceu = true)
    (h2 : c.liceuGeral = false) : eligible .primeiroOficial c = false := by
  simp [eligible, blockedByN2, h1, h2]

/-- Non-graduates need five years in the feeder category for técnico de 1.ª; four are not enough. -/
theorem art27_a_five_years :
    eligible .tec1
      { current := some .tec2, yearsInCategory := 4, recognizedConditions := true } = false ∧
    eligible .tec1
      { current := some .tec2, yearsInCategory := 5, recognizedConditions := true } = true := by
  decide

/-! ## Art. 31 — revenue -/

inductive Branch
  | vida | acidentesTrabalho | automovel | responsabilidadeCivil | acidentesPessoais | other
  deriving DecidableEq, Repr

/-- Source: Decreto 494-A/1975 [decreto] art. 31 n.º 1 a) (vigor 1900-01-01). Rate of the SNA levy
on collected premiums, in milli-percent: 1 % for the listed branches, none otherwise. -/
def levyRate : Branch → Rate
  | .other => 0
  | _ => 1000

/-- Source: Decreto 494-A/1975 [decreto] art. 31 n.ºs 1 a), 2 (vigor 1900-01-01). Levy on a
collected premium, exact in 10⁻⁵ centavo; collected together with the premium by the insurer. -/
def levy (b : Branch) (premium : Cents) : Int := scaled premium (levyRate b)

/-- Source: Decreto 494-A/1975 [decreto] art. 31 n.º 2 (vigor 1900-01-01). Total charged to the
policyholder, in 10⁻⁵ centavo: premium plus levy. -/
def totalCharged (b : Branch) (premium : Cents) : Int := premium * 100000 + levy b premium

/-- Year-month shifted by `k` months. -/
def addMonths (y m k : Nat) : Nat × Nat :=
  let t := y * 12 + (m - 1) + k
  (t / 12, t % 12 + 1)

/-- Source: Decreto 494-A/1975 [decreto] art. 31 n.º 3 (vigor 1900-01-01). Deposit deadline for
collections made in month (y, m): the last day of the second month after. -/
def depositDeadline (y m : Nat) : Date :=
  let p := addMonths y m 2
  ⟨p.1, p.2, Date.daysInMonth p.1 p.2⟩

/-- Source: Decreto 494-A/1975 [decreto] art. 31 n.º 3 (vigor 1900-01-01). The deposit is made
during the second month after collection (not earlier, not later), without deduction. -/
def depositTimely (y m : Nat) (d : Date) : Bool :=
  let p := addMonths y m 2
  d.y == p.1 && d.m == p.2

/-- Source: Decreto 494-A/1975 [decreto] art. 31 n.º 4 (vigor 1900-01-01). Deadline for sending the
duplicate deposit slip and the list of collections: 10 days after the end of the deposit month, i.e.
day 10 of the next month. -/
def docsDeadline (y m : Nat) : Date :=
  let p := addMonths y m 3
  ⟨p.1, p.2, 10⟩

/-- Source: Decreto 494-A/1975 [decreto] art. 31 n.º 5 (vigor 1900-01-01). Finance's communication
of premiums: for the semester ending 30 June of year y, by 30 September of y; for the semester
ending 31 December of y, by 31 March of y+1. -/
def mfDeadline (y : Nat) (firstSemester : Bool) : Date :=
  if firstSemester then ⟨y, 9, 30⟩ else ⟨y + 1, 3, 31⟩

example : docsDeadline 2024 12 = Date.addDays (depositDeadline 2024 12) 10 := by decide +kernel
example : docsDeadline 2023 12 = Date.addDays (depositDeadline 2023 12) 10 := by decide +kernel

theorem art31_docs_before_mf_h1 (y m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 6) :
    docsDeadline y m ≤ mfDeadline y true := by
  show (docsDeadline y m).key ≤ (mfDeadline y true).key
  simp only [docsDeadline, mfDeadline, addMonths, Date.key, if_true]
  omega

theorem art31_docs_before_mf_h2 (y m : Nat) (h1 : 7 ≤ m) (h2 : m ≤ 12) :
    docsDeadline y m ≤ mfDeadline y false := by
  show (docsDeadline y m).key ≤ (mfDeadline y false).key
  simp only [docsDeadline, mfDeadline, addMonths, Date.key]
  simp
  omega

/-! ## Art. 33 — budget and accounts -/

/-- Source: Decreto 494-A/1975 [decreto] art. 33 n.º 1 (vigor 1900-01-01). The year's management
balance carries over to the next year: opening balance of year y+1. -/
def openingBalance (previousOpening revenue expenditure : Cents) : Cents :=
  previousOpening + revenue - expenditure

/-- Source: Decreto 494-A/1975 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The budget for year `y`
is presented to the Ministers by 30 November of the previous year. -/
def budgetDeadline (y : Nat) : Date := ⟨y - 1, 11, 30⟩

/-- Source: Decreto 494-A/1975 [decreto] art. 33 n.º 4 (vigor 1900-01-01). The activity report and
accounts for year `y` are presented by 30 April of year y+1. -/
def reportDeadline (y : Nat) : Date := ⟨y + 1, 4, 30⟩

/-! ## Art. 35 — payments -/

/-- Source: Decreto 494-A/1975 [decreto] art. 35 n.º 2 (vigor 1900-01-01). Payments above 5000$00
(500 000 centavos) and all staff pay must be made by cheque or payment order. -/
def requiresCheque (amount : Cents) (isRemuneration : Bool) : Bool :=
  isRemuneration || decide (amount > 500000)

end Law.Acts.Decreto_494_A_1975.P007
