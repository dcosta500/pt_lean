import Law.Common
import Law.Prazos.Counting
import Law.Majorias.Votes

/-!
# Varios — batch 2070

Articles formalized:
* Portaria 261/1995 [corpo] art. 20 (comissão de farmácia e terapêutica: four members, 2 doctors + 2 pharmacy
  graduates, chaired by the clinical director; ordinary meetings every six months).
* Portaria 119/1999 [anexo] (Estatuto da Liga dos Combatentes) arts. 5 (member categories and admission
  conditions), 10 (three-year renewable mandates, conselho supremo excepted), 11 (conselho supremo: 10 to 19
  life members, meetings, quorum, absolute majority, casting vote), 12 (assembleia geral: weighted votes, 2/3 and
  4/5 majorities of all members' votes, extraordinary convocation), 14 (direcção central: eleven members, meetings,
  immovable-property contracts).
* Portaria 533-F/2000 [anexo] arts. 4 (excluded investments), 5 (beneficiaries), 6 (access conditions:
  75 % / 50 % nursery production shares, 15-year management plan), 8 (225 000 € / 450 000 € eligible ceilings),
  15 (five-year nursery activity), 16 (start within six months), 18 (transitional regime, deadline 2000-10-31,
  expenses after 1999-11-19).
* Portaria 84/2001 [anexo] arts. 4 (grant up to 100 % for farms and collective infrastructure, or interest
  subsidy), 9 (contract within 45 days of approval), 10 (start within six months, completion within two years).
* Portaria 53/2001 [anexo] arts. 6 (access conditions; 10 or 5 associates; action plan of 2 to 5 years),
  7 (eligible-expense ceilings and eligibility dates), 8 (50 % rate, human resources 100 % minus 20 pp per year),
  12 (decision by 30 November; lapse after three consecutive budget refusals), 14 (contract within 30 days),
  16 (start within three months).
* Portaria 51/2001 [anexo] arts. 3 (definition of forest producer organisations and espaços florestais),
  6 (non-eligible interventions).

Triaged: none (empty triage file).

## Modelling choices and readings
* Money in cents, shares in milli-percent (`Law.Common`). Month periods use `Law.Prazos.addMonths`, day periods
  `Date.addDays` (start day excluded). Statute judgments ("adequada", "viável", "excepcionais e devidamente
  justificados") are `Bool` inputs.
* Portaria 261/1995 art. 20: "presidida pelo director clínico, é constituída por quatro membros" can count the
  director among the four or on top of them; the alíneas list four members (2 doctors + "os outros"), so we read
  the director as chairing in addition to the four (the text gives no rule deciding it; left as a note).
  "de seis em seis meses" is read as consecutive ordinary meetings at most six months apart.
* Portaria 119/1999 art. 5: admission facts are `Bool` inputs; n.º 3 excludes those meeting n.º 2, so the
  combatente and efectivo categories are disjoint (`combatente_efectivo_disjoint`). Extraordinary members are
  relatives of combatentes or efectivos up to the 2nd degree (degree as a number).
* Art. 10/11: the conselho supremo members are "vitalícios" (art. 11 n.º 3), which is why art. 10 excepts them;
  `mandateYears .conselhoSupremo = none`.
* Art. 11 n.º 7 "maioria absoluta de votos" has two readings: of the votes cast (abstentions ignored) or of the
  members present; `cs_readings_differ` gives the exact case. Quorum: majority of the effective members.
  The casting vote (n.º 8) applies on an exact tie of yes/no votes.
* Art. 12 n.º 6: a núcleo president casts ⌈sócios / 1000⌉ votes ("por cada grupo de 1000 sócios ou fracção").
  The 2/3 and 4/5 majorities are "dos votos dos seus membros", i.e. of the total votes of all members, not of
  those present. `nucleoVotes_split` shows that splitting a núcleo never lowers (and can raise) its weight.
  A núcleo with no sócios gets no vote under the literal formula (edge case; note only).
* Portaria 533-F/2000 art. 5 g)/h): state-held companies are listed only if the State holds under 50 %; a company
  with ≥ 50 % State holding is not covered by g), and we read "outras pessoas … de direito privado" in h) as not
  re-admitting it. Art. 4 b) excludes forest areas of such companies anyway.
* Art. 6 n.º 1 c) / n.º 2 d): forest species "superior a 75 % da produção total" (strict) and of that forest
  production "pelo menos, 50 %" certified species (non-strict); one full cycle is a `Bool`.
* Art. 8: the grant rates of anexo II are not in the article: they are a parameter; the article fixes the base.
* Art. 15 b): the start of the five-year period is not stated; the input is the number of whole years of activity.
* Art. 18: "até 31 de Outubro do corrente ano" is read as 2000, the year of publication shown in the DB header
  (DR 2000-08-01). The rule is spent since 2000-10-31 but formalized as it states a dated rule.
* Portaria 84/2001 art. 10: "estar concluído no prazo máximo de dois anos" — read as two years from the contract.
* Portaria 53/2001 art. 6 n.º 1 f): art. 5 d) (read from the DB) is "sociedades de agricultura de grupo … apenas
  no caso de serviços produtivos comuns"; it is a `Bool` input here.
* Art. 7 n.º 2 c): "até 2 % do total das despesas elegíveis" is circular if the total includes the guarantees;
  we compute 2 % of the other eligible expenses (rounded down to the cent).
* Art. 7 n.º 3: the 60 000 € ceiling is raised by the amount spent on specific agricultural equipment, up to
  150 000 €, for serviços produtivos comuns only.
* Art. 7 n.º 4: vehicles count only with leasing and when they do not exceed 50 % "do conjunto das despesas
  referidas na alínea a) do n.º 2 sem consideração do acréscimo": read (C) as 50 % of the 60 000 € ceiling
  (30 000 €) or (S) as 50 % of the actual a) expenses; `vehicle_readings_differ`. Literally, vehicles over the
  limit are not considered at all (no partial capping): `vehicle_cliff`. Note only.
* Art. 8 n.º 1 b): human-resources rate in year k (1-based) is 100 − 20 (k − 1) %, which reaches zero in year 6,
  matching the five-year eligibility period of art. 7 n.º 2 (`hrRate_zero_after_five`). The annual ceiling of
  n.º 2 is in a table in the annex (not in this article): parameter.
* Art. 14: the 30 days run from the later of the two communications (as in batch 2071 for Portaria 51/2001).
* Art. 12 n.º 4: lapse after three consecutive decision periods with refusal for budget insufficiency; any other
  outcome resets the run.

## Findings
None.

## Left out
Pure competence lists (art. 11 n.º 5, art. 12 n.º 3 a), b), e)–i), art. 14 n.º 3 except e)), the anexo II grant
rates of Portaria 533-F/2000 and the annex table of Portaria 53/2001 art. 8 n.º 2 (parameters).
-/

namespace Law.Acts.Varios.P2070

open Law
open Law.Majorias.Votes

/-! ## Portaria 261/1995 — comissão de farmácia e terapêutica -/

/-- Source: Portaria 261/1995 [corpo] art. 20 n.º 1 (vigor 1900-01-01). Composition: chaired by the clinical
director; four members, two doctors designated by the comissão médica and two senior pharmacy technicians
designated by their professional sector. -/
structure CFTComposition where
  chairIsClinicalDirector : Bool
  doctors : Nat
  pharmacists : Nat

def CFTComposition.valid (c : CFTComposition) : Prop :=
  c.chairIsClinicalDirector = true ∧ c.doctors + c.pharmacists = 4 ∧ c.doctors = 2

/-- Source: Portaria 261/1995 [corpo] art. 20 n.º 2 (vigor 1900-01-01). Ordinary meetings every six months
(given as month indices, consecutive meetings at most six months apart); extraordinary on the president's call. -/
def cftOrdinaryOk : List Nat → Prop
  | a :: b :: rest => b ≤ a + 6 ∧ cftOrdinaryOk (b :: rest)
  | _ => True

theorem cft_two_pharmacists (c : CFTComposition) (h : c.valid) : c.pharmacists = 2 := by
  obtain ⟨_, h2, h3⟩ := h; omega

/-! ## Portaria 119/1999 — Estatuto da Liga dos Combatentes -/

/-- Facts about a candidate relevant to art. 5. -/
structure Candidate where
  servedArmedForces : Bool
  servedSecurityForces : Bool
  /-- took part in a defence, security, sovereignty, humanitarian, peace or cooperation mission -/
  missionArmedForces : Bool
  /-- security-force member in an equivalent mission -/
  missionSecurityForces : Bool
  /-- served in such a mission in Portugal's interest, even within a civil organisation -/
  missionCivil : Bool
  /-- security mission in national territory during a state of siege or emergency -/
  missionSiegeEmergency : Bool

/-- Source: Portaria 119/1999 [anexo] art. 5 n.º 2 (vigor 2023-12-20). Admission as sócio combatente
(alíneas a)–d); e) extends them to foreigners, so nationality plays no role). -/
def isCombatente (c : Candidate) : Bool :=
  (c.servedArmedForces && c.missionArmedForces) || c.missionSecurityForces || c.missionCivil ||
    c.missionSiegeEmergency

/-- Source: Portaria 119/1999 [anexo] art. 5 n.º 3 (vigor 2023-12-20). Sócio efectivo: served in the Armed
Forces or Security Forces and does not meet n.º 2. -/
def isEfectivo (c : Candidate) : Bool :=
  (c.servedArmedForces || c.servedSecurityForces) && !isCombatente c

/-- Kinship to a member. -/
inductive Kinship | spouse | survivingSpouse | ascendant (degree : Nat) | descendant (degree : Nat)

/-- Source: Portaria 119/1999 [anexo] art. 5 n.º 4 (vigor 2023-12-20). Sócio extraordinário: spouse, surviving
spouse, ascendant or descendant up to the 2nd degree of a combatente or efectivo member. -/
def isExtraordinario (k : Kinship) (relativeIsCombatenteOrEfectivo : Bool) : Bool :=
  relativeIsCombatenteOrEfectivo &&
    match k with
    | .spouse | .survivingSpouse => true
    | .ascendant d | .descendant d => decide (1 ≤ d ∧ d ≤ 2)

/-- Source: Portaria 119/1999 [anexo] art. 5 n.ºs 5–7 (vigor 2023-12-20). Honorário: title conferred by the
assembleia geral; benemérito: quality attributed by the direcção central; apoiante: regular donations or dues
to the núcleo. -/
inductive Conferral | assembleiaGeral | direccaoCentral | none

def isHonorario (by_ : Conferral) (meritOrServices : Bool) : Bool :=
  meritOrServices && (match by_ with | .assembleiaGeral => true | _ => false)

def isBenemerito (by_ : Conferral) (actsForLiga : Bool) : Bool :=
  actsForLiga && (match by_ with | .direccaoCentral => true | _ => false)

def isApoiante (regularSupport : Bool) : Bool := regularSupport

theorem combatente_efectivo_disjoint (c : Candidate) : ¬ (isCombatente c = true ∧ isEfectivo c = true) := by
  simp only [isEfectivo]; cases isCombatente c <;> simp

theorem grandchild_extraordinario_greatgrandchild_not :
    isExtraordinario (.descendant 2) true = true ∧ isExtraordinario (.descendant 3) true = false := by decide

/-- Organs whose members are elected. -/
inductive Organ | conselhoSupremo | mesaAssembleia | direccaoCentral | conselhoFiscal
  deriving DecidableEq

/-- Source: Portaria 119/1999 [anexo] art. 10 (vigor 1900-01-01). Three-year renewable mandates, except the
conselho supremo, whose effective members are elected for life (art. 11 n.º 3). -/
def mandateYears : Organ → Option Nat
  | .conselhoSupremo => none
  | _ => some 3

/-- Source: Portaria 119/1999 [anexo] art. 10 (vigor 1900-01-01). End of a mandate started on `s`; re-election
is allowed, so a new mandate may start at that date. -/
def mandateEnd (o : Organ) (s : Date) : Option Date :=
  (mandateYears o).map (fun n => Law.Prazos.addMonths s (12 * n))

/-- Source: Portaria 119/1999 [anexo] art. 11 n.º 3 (vigor 1900-01-01). Number of effective life members:
at least 10 and fewer than 20. -/
def csSizeOk (n : Nat) : Prop := 10 ≤ n ∧ n < 20

/-- Source: Portaria 119/1999 [anexo] art. 11 n.º 6 (vigor 1900-01-01). Extraordinary meeting: on the
president's call, at the request of the president of the assembleia geral or of the direcção central, or of more
than two thirds of its members. Ordinary meeting once a year. -/
def csExtraordinary (members requesters : Nat) (president agPresident direccao : Bool) : Prop :=
  president = true ∨ agPresident = true ∨ direccao = true ∨ 3 * requesters > 2 * members

def csOrdinaryPerYear : Nat := 1

inductive AbsReading | ofVotesCast | ofPresent

/-- Source: Portaria 119/1999 [anexo] art. 11 n.ºs 7–8 (vigor 1900-01-01). With a majority of the effective
members present, a motion passes by absolute majority of votes; on a tie the president's casting vote decides.
`E` effective members, `p` present, `f` for, `a` against. -/
def csPasses (r : AbsReading) (E p f a : Nat) (presidentFor : Bool) : Prop :=
  quorumReg E p ∧
    ((match r with
      | .ofVotesCast => 2 * f > f + a
      | .ofPresent => absPresent p f) ∨ (f = a ∧ presidentFor = true))

theorem cs_readings_differ :
    csPasses .ofVotesCast 10 6 2 1 false ∧ ¬ csPasses .ofPresent 10 6 2 1 false := by
  simp [csPasses, quorumReg, absPresent]

/-- With the smallest permitted council (10), an extraordinary meeting needs 7 requesting members; with the
largest (19), 13. -/
theorem cs_request_thresholds :
    csExtraordinary 10 7 false false false ∧ ¬ csExtraordinary 10 6 false false false ∧
    csExtraordinary 19 13 false false false ∧ ¬ csExtraordinary 19 12 false false false := by
  simp [csExtraordinary]

/-- Source: Portaria 119/1999 [anexo] art. 12 n.º 6 (vigor 1900-01-01). Votes of a núcleo president: one per
group of 1000 sócios or fraction. -/
def nucleoVotes (socios : Nat) : Nat := (socios + 999) / 1000

/-- Source: Portaria 119/1999 [anexo] art. 12 n.ºs 2, 6 (vigor 1900-01-01). Total votes in the assembleia
geral: one each for the effective members of the conselho supremo and the honorary members, plus the weighted
votes of the núcleo presidents (sócios per núcleo). -/
def agTotalVotes (csMembers honorarios : Nat) (nucleos : List Nat) : Nat :=
  csMembers + honorarios + (nucleos.map nucleoVotes).foldr (· + ·) 0

/-- Matters with a qualified majority in art. 12 n.º 3. -/
inductive AGMatter | statuteAmendment | generalRegulation | dissolution | ordinary

/-- Source: Portaria 119/1999 [anexo] art. 12 n.º 3 c), d), j) (vigor 1900-01-01). Statute amendments and the
general regulation need two thirds of the votes of its members; dissolution four fifths. `T` is the total of all
members' votes (`agTotalVotes`), `yes` the votes in favour. Ordinary matters are not regulated here. -/
def agQualifiedOk : AGMatter → Nat → Nat → Prop
  | .statuteAmendment, T, yes => twoThirdsEff T yes
  | .generalRegulation, T, yes => twoThirdsEff T yes
  | .dissolution, T, yes => fourFifthsEff T yes
  | .ordinary, _, _ => True

/-- Source: Portaria 119/1999 [anexo] art. 12 n.º 5 (vigor 1900-01-01). Extraordinary meeting: on its
president's initiative, at the request of the president of the direcção central or of the conselho fiscal, or of
more than one third of its members (heads, not weighted votes). Ordinary meeting yearly. -/
def agExtraordinary (members requesters : Nat) (president dcPresident cfPresident : Bool) : Prop :=
  president = true ∨ dcPresident = true ∨ cfPresident = true ∨ 3 * requesters > members

/-- Splitting a núcleo never lowers the presidents' combined weight. -/
theorem nucleoVotes_split (a b : Nat) : nucleoVotes (a + b) ≤ nucleoVotes a + nucleoVotes b := by
  unfold nucleoVotes; omega

/-- ... and can raise it: two núcleos of 500 sócios weigh 2, one of 1000 weighs 1. -/
theorem nucleoVotes_split_strict : nucleoVotes 1000 < nucleoVotes 500 + nucleoVotes 500 := by decide

theorem nucleoVotes_cliff : nucleoVotes 1000 = 1 ∧ nucleoVotes 1001 = 2 := by decide

/-- A dissolution vote always satisfies the 2/3 threshold. -/
theorem dissolution_implies_amendment (T yes : Nat) :
    agQualifiedOk .dissolution T yes → agQualifiedOk .statuteAmendment T yes := by
  simp only [agQualifiedOk, fourFifthsEff, twoThirdsEff]; omega

/-- Source: Portaria 119/1999 [anexo] art. 14 n.º 2 (vigor 1900-01-01). Direcção central: president,
vice-president, secretary-general, seven vogais, secretary. -/
def dcSize : Nat := 1 + 1 + 1 + 7 + 1

/-- Source: Portaria 119/1999 [anexo] art. 14 n.º 4 (vigor 1900-01-01). Ordinary meetings twice a month;
extraordinary on the president's call or of more than one third of its members. -/
def dcOrdinaryPerMonth : Nat := 2

def dcExtraordinary (requesters : Nat) (president : Bool) : Prop :=
  president = true ∨ 3 * requesters > dcSize

theorem dc_extraordinary_needs_four : dcExtraordinary 4 false ∧ ¬ dcExtraordinary 3 false := by
  simp [dcExtraordinary, dcSize]

/-- Source: Portaria 119/1999 [anexo] art. 14 n.º 3 b), e) (vigor 1900-01-01); also art. 12 n.º 3 g). A
contract acquiring, alienating or encumbering immovable property needs the prior legality check of the conselho
fiscal and the approval of the assembleia geral; other acts of administration are for the direcção alone. -/
def dcContractAllowed (touchesImmovables cfLegalityCheck agApproval : Bool) : Bool :=
  !touchesImmovables || (cfLegalityCheck && agApproval)

/-! ## Portaria 533-F/2000 — forest aid -/

/-- Owner of the forest area where the investment is made. -/
inductive AreaOwner | state | otherPublicPerson | company (stateShare : Rate) | privateOwner

/-- Source: Portaria 533-F/2000 [anexo] art. 4 (vigor 1900-01-01). Excluded: retail investments; investments in
forest areas of the State, other public legal persons or public companies held 50 % or more by the State. -/
def f533Excluded (retail : Bool) (owner : AreaOwner) : Bool :=
  retail ||
    match owner with
    | .state | .otherPublicPerson => true
    | .company s => decide (s ≥ 50000)
    | .privateOwner => false

/-- Kinds of applicant in art. 5. -/
inductive F533Applicant
  | producersAssociation | forestCooperative | baldioBody | centralAdminBaldios | localAdmin
  | forestFundManager | stateHeldCompany (stateShare : Rate) | otherPrivate

/-- Source: Portaria 533-F/2000 [anexo] art. 5 (vigor 2001-05-08). Who may benefit; State-held companies only
when the State holds less than 50 %. -/
def f533Beneficiary : F533Applicant → Bool
  | .stateHeldCompany s => decide (s < 50000)
  | _ => true

theorem f533_state_company_threshold :
    f533Beneficiary (.stateHeldCompany 49999) = true ∧ f533Beneficiary (.stateHeldCompany 50000) = false ∧
    f533Excluded false (.company 50000) = true ∧ f533Excluded false (.company 49999) = false := by decide

/-- Production figures of a nursery (any common unit). -/
structure NurseryProduction where
  total : Nat
  forest : Nat
  certified : Nat
  completesCycle : Bool

/-- Source: Portaria 533-F/2000 [anexo] art. 6 n.º 1 c), n.º 2 d) (vigor 1900-01-01). Forest species more than
75 % of total production, of which at least 50 % certified-obligatory species completing at least one cycle in
the nursery. -/
def nurseryProductionOk (p : NurseryProduction) : Prop :=
  4 * p.forest > 3 * p.total ∧ 2 * p.certified ≥ p.forest ∧ p.completesCycle = true

instance (p : NurseryProduction) : Decidable (nurseryProductionOk p) := by
  unfold nurseryProductionOk; infer_instance

inductive F533Action | baseMaterial | orchard | nurseryInstall | nurseryModernise | seeds
  deriving DecidableEq

/-- Inputs for art. 6 access. -/
structure F533Access where
  action : F533Action
  inNationalCatalogue : Bool      -- n.º 1 a) (registered or to be registered)
  requestedNurseryRegistration : Bool  -- n.º 1 b)
  registeredNursery : Bool        -- n.º 1 c)
  production : NurseryProduction  -- n.º 1 c), n.º 2 d)
  skilledStaffOrFacilities : Bool -- n.º 1 d)
  startsAfterContract : Bool      -- n.º 2 a)
  managementPlanYears : Nat       -- n.º 2 b)
  economicallyViable : Bool       -- n.º 2 c)

/-- Source: Portaria 533-F/2000 [anexo] art. 6 (vigor 1900-01-01). Access conditions per action ("nomeadamente":
these are necessary, not exhaustive). -/
def f533AccessOk (x : F533Access) : Prop :=
  x.startsAfterContract = true ∧
  match x.action with
  | .baseMaterial => x.inNationalCatalogue = true ∧ x.managementPlanYears ≥ 15
  | .orchard => x.managementPlanYears ≥ 15
  | .nurseryInstall => x.requestedNurseryRegistration = true ∧ x.economicallyViable = true ∧
      nurseryProductionOk x.production
  | .nurseryModernise => x.registeredNursery = true ∧ nurseryProductionOk x.production ∧
      x.economicallyViable = true
  | .seeds => x.skilledStaffOrFacilities = true

/-- Exactly 75 % forest species is not enough (strict "superior"). -/
theorem nursery_75_strict :
    ¬ nurseryProductionOk ⟨100, 75, 75, true⟩ ∧ nurseryProductionOk ⟨100, 76, 38, true⟩ := by decide

inductive F533Form | grant | interestSubsidy

/-- Source: Portaria 533-F/2000 [anexo] art. 8 n.ºs 2–3 (vigor 1900-01-01). Ceiling of eligible investment per
beneficiary: 225 000 € for the grant, 450 000 € when the beneficiary opts for interest subsidy only. -/
def f533Ceiling : F533Form → Cents
  | .grant => 22500000
  | .interestSubsidy => 45000000

def f533Base (f : F533Form) (investment : Cents) : Cents := min investment (f533Ceiling f)

/-- Source: Portaria 533-F/2000 [anexo] art. 8 n.º 1 (vigor 1900-01-01). Non-refundable grant at the anexo II
rate (parameter, milli-percent) on the capped base; exact, in 10⁻⁵ cent. -/
def f533Grant (anexoIIRate : Rate) (investment : Cents) : Int :=
  scaled (f533Base .grant investment) anexoIIRate

theorem f533_ceiling_double : f533Ceiling .interestSubsidy = 2 * f533Ceiling .grant := by decide

theorem f533_grant_bounded (r : Rate) (hr : 0 ≤ r) (i : Cents) :
    f533Grant r i ≤ 22500000 * r := by
  unfold f533Grant scaled f533Base f533Ceiling
  exact Int.mul_le_mul_of_nonneg_right (Int.min_le_right _ _) hr

/-- Source: Portaria 533-F/2000 [anexo] art. 15 (vigor 2001-05-08). Obligations: respect the project objectives,
keep installed or modernised nurseries active at least five years, follow the management plan when required and
the good forest practices of anexo III. -/
def f533ObligationsMet (objectives : Bool) (isNursery : Bool) (yearsActive : Nat) (planRequired planKept
    goodPractices : Bool) : Prop :=
  objectives = true ∧ (isNursery = true → yearsActive ≥ 5) ∧ (planRequired = true → planKept = true) ∧
    goodPractices = true

/-- Source: Portaria 533-F/2000 [anexo] art. 16 (vigor 1900-01-01). Material execution must start within six
months of the contract and end by the contract deadline, unless IFADAP authorised an extension (then the
extended dates apply). -/
def f533ExecutionOk (contract start finish contractEnd : Date) (extendedStart extendedEnd : Option Date) : Prop :=
  start ≤ (extendedStart.getD (Law.Prazos.addMonths contract 6)) ∧ finish ≤ extendedEnd.getD contractEnd

/-- Source: Portaria 533-F/2000 [anexo] art. 18 n.ºs 1, 3 (vigor 1900-01-01). Transitional deadline: 31 October
of the year of publication (2000). -/
def f533TransitionDeadline : Date := ⟨2000, 10, 31⟩

/-- Source: Portaria 533-F/2000 [anexo] art. 18 n.ºs 1–2 (vigor 1900-01-01). An undecided application from the
previous QCA benefits if it meets this Regulation and is reformulated by the deadline; expenses after the
original application date are eligible. -/
def f533OldApplicationExpenseOk (meetsRegulation : Bool) (reformulated applicationDate expense : Date) : Prop :=
  meetsRegulation = true ∧ reformulated ≤ f533TransitionDeadline ∧ applicationDate < expense

/-- Source: Portaria 533-F/2000 [anexo] art. 18 n.º 3 (vigor 1900-01-01). For new projects, expenses after
1999-11-19 count if the application is submitted by the deadline. -/
def f533NewProjectExpenseOk (submitted expense : Date) : Prop :=
  submitted ≤ f533TransitionDeadline ∧ (⟨1999, 11, 19⟩ : Date) < expense

/-! ## Portaria 84/2001 -/

inductive F84Beneficiary | farm | collectiveInfrastructure | other

/-- Source: Portaria 84/2001 [anexo] art. 4 n.º 1 (vigor 2003-09-05). The grant form is available up to 100 %
of eligible investment, for farms and collective infrastructure; the other form is interest subsidy. The rate is
set by ministerial despacho (parameter, milli-percent). -/
def f84GrantOk (b : F84Beneficiary) (despachoRate : Rate) : Prop :=
  (match b with | .other => False | _ => True) ∧ 0 ≤ despachoRate ∧ despachoRate ≤ 100000

def f84Grant (b : F84Beneficiary) (despachoRate : Rate) (eligible : Cents) : Option Int :=
  match b with
  | .other => none
  | _ => some (scaled eligible (min despachoRate 100000))

theorem f84_grant_le_investment (b : F84Beneficiary) (r : Rate) (e : Cents) (he : 0 ≤ e) (g : Int)
    (h : f84Grant b r e = some g) : g ≤ e * 100000 := by
  cases b <;> simp [f84Grant, scaled] at h <;> subst h <;>
    exact Int.mul_le_mul_of_nonneg_left (Int.min_le_right _ _) he

/-- Source: Portaria 84/2001 [anexo] art. 9 n.º 1 (vigor 1900-01-01). Contract between IFADAP and the
beneficiary within 45 days of approval. -/
def f84ContractDeadline (approval : Date) : Date := Date.addDays approval 45

/-- Source: Portaria 84/2001 [anexo] art. 10 (vigor 1900-01-01). Start within six months of the contract,
completion within two years (read from the contract); IFADAP may extend in justified exceptional cases. -/
def f84ExecutionOk (contract start finish : Date) (extended : Bool) : Prop :=
  extended = true ∨ (start ≤ Law.Prazos.addMonths contract 6 ∧ finish ≤ Law.Prazos.addMonths contract 24)

/-! ## Portaria 53/2001 — management and common productive services -/

/-- Inputs for art. 6. -/
structure F53Access where
  legallyConstituted : Bool
  adequateCapacity : Bool
  recognisedByDGDR : Bool
  previousEquivalentAid : Bool
  reinforcingManagementServices : Bool
  organisedAccountsWithCostCentre : Bool
  associates : Nat
  art5dEntity : Bool
  fullTimeQualifiedAgents : Nat
  actionPlanYears : Nat
  actionPlanJustified : Bool
  committedToPlan : Bool

/-- Source: Portaria 53/2001 [anexo] art. 6 (vigor 2001-09-20). All of a)–i), with d) waived for reinforcement
of management services (n.º 3), at least 10 associates (5 for art. 5 d) entities) and a plan of 2 to 5 years
(n.º 5). -/
def f53AccessOk (x : F53Access) : Prop :=
  x.legallyConstituted = true ∧ x.adequateCapacity = true ∧ x.recognisedByDGDR = true ∧
  (x.previousEquivalentAid = false ∨ x.reinforcingManagementServices = true) ∧
  x.organisedAccountsWithCostCentre = true ∧
  x.associates ≥ (if x.art5dEntity then 5 else 10) ∧
  x.fullTimeQualifiedAgents ≥ 1 ∧
  x.actionPlanJustified = true ∧ 2 ≤ x.actionPlanYears ∧ x.actionPlanYears ≤ 5 ∧
  x.committedToPlan = true

inductive VehicleReading | ofCeiling | ofSpending

/-- Source: Portaria 53/2001 [anexo] art. 7 n.º 4 (vigor 2001-09-20). Vehicles count only under a leasing contract
and when not exceeding 50 % of the a) expenses without the n.º 3 increase (reading C: of the 60 000 € ceiling;
reading S: of the actual a) spending, here installations + equipment + vehicles). -/
def vehiclesCount (r : VehicleReading) (leasing : Bool) (installations vehicles : Cents) : Bool :=
  leasing &&
    match r with
    | .ofCeiling => decide (2 * vehicles ≤ 6000000)
    | .ofSpending => decide (2 * vehicles ≤ installations + vehicles)

/-- Source: Portaria 53/2001 [anexo] art. 7 n.ºs 2 a), 3 (vigor 2001-09-20). Eligible installations, equipment
and vehicles: ceiling 60 000 €, raised (serviços produtivos comuns only) by the specific agricultural equipment
bought, up to 150 000 €. `installations` includes `specificEquipment`. -/
def f53EligibleA (r : VehicleReading) (leasing spc : Bool) (installations specificEquipment vehicles : Cents) :
    Cents :=
  let v := if vehiclesCount r leasing installations vehicles then vehicles else 0
  min (installations + v) (6000000 + (if spc then min specificEquipment 15000000 else 0))

/-- Source: Portaria 53/2001 [anexo] art. 7 n.º 2 b) (vigor 2001-09-20). Other operating expenses: 5 000 € per
year. -/
def f53EligibleOther (yearAmount : Cents) : Cents := min yearAmount 500000

/-- Source: Portaria 53/2001 [anexo] art. 7 n.º 2 c) (vigor 2001-09-20). Guarantees: up to 2 % of the (other)
eligible expenses, rounded down to the cent. -/
def f53EligibleGuarantees (guarantees otherEligible : Cents) : Cents := min guarantees (otherEligible * 2 / 100)

/-- Source: Portaria 53/2001 [anexo] art. 7 n.º 2 (vigor 2001-09-20). Eligibility period: at most five years
(year index 1-based). -/
def f53YearEligible (k : Nat) : Bool := decide (1 ≤ k ∧ k ≤ 5)

/-- Source: Portaria 53/2001 [anexo] art. 7 n.º 5 (vigor 2001-09-20). Expenses count from 1 January of the year
after the application; constitution expenses also when made at most one year before the application. -/
def f53ExpenseDateOk (application expense : Date) (isConstitution : Bool) : Prop :=
  (⟨application.y + 1, 1, 1⟩ : Date) ≤ expense ∨
    (isConstitution = true ∧ (⟨application.y - 1, application.m, application.d⟩ : Date) ≤ expense)

theorem vehicle_readings_differ :
    vehiclesCount .ofCeiling true 1000000 2500000 = true ∧
    vehiclesCount .ofSpending true 1000000 2500000 = false := by decide

/-- Literal reading: one cent over the limit loses the whole vehicle expense. -/
theorem vehicle_cliff :
    f53EligibleA .ofCeiling true false 0 0 3000000 = 3000000 ∧
    f53EligibleA .ofCeiling true false 0 0 3000001 = 0 := by decide

/-- Source: Portaria 53/2001 [anexo] art. 8 n.º 1 a) (vigor 2001-09-20). 50 % for constitution, installations,
equipment, vehicles, other operating expenses and guarantees. -/
def f53GeneralRate : Rate := 50000

/-- Source: Portaria 53/2001 [anexo] art. 8 n.º 1 b) (vigor 2001-09-20). Human resources: 100 % in the first
year, 20 percentage points less each year: 100 − 20 (k − 1) = 20 (6 − k) % for k = 1…5, zero from year 6
(k is 1-based; Nat subtraction floors at zero; k = 0 is not a year). -/
def hrRate (k : Nat) : Rate := ((20000 * (6 - k) - (if k = 0 then 120000 else 0) : Nat) : Int)

/-- Source: Portaria 53/2001 [anexo] art. 8 n.ºs 1–2 (vigor 2001-09-20). Aid for year k, exact in 10⁻⁵ cent:
50 % of the general expenses plus the HR rate of the HR expenses, capped by the annual maximum of the annex table
(parameter, cents), the n.º 3 specific-equipment increase being outside the cap. -/
def f53YearAid (annualCap : Cents) (k : Nat) (general hr specificExtra : Cents) : Int :=
  if f53YearEligible k then
    min (scaled general f53GeneralRate + scaled hr (hrRate k)) (annualCap * 100000) +
      scaled specificExtra f53GeneralRate
  else 0

theorem hrRate_schedule :
    hrRate 1 = 100000 ∧ hrRate 2 = 80000 ∧ hrRate 3 = 60000 ∧ hrRate 4 = 40000 ∧ hrRate 5 = 20000 := by decide

/-- The 20-point reduction exhausts the HR rate exactly when the five-year period of art. 7 n.º 2 ends. -/
theorem hrRate_zero_after_five (k : Nat) : (hrRate k = (0 : Int) ↔ (k = 0 ∨ k ≥ 6)) := by
  unfold hrRate
  by_cases h : k = 0
  · subst h; decide
  · simp only [h, if_false, Int.natCast_eq_zero, false_or]; omega

/-- Source: Portaria 53/2001 [anexo] art. 8 n.º 3 (vigor 2001-09-20). Only one application per beneficiary. -/
def f53MayApply (previousApplications : Nat) : Bool := previousApplications == 0

/-- Outcome of an application in a decision period. -/
inductive F53Outcome | approved | refusedBudget | refusedOther | pending

/-- Source: Portaria 53/2001 [anexo] art. 12 n.ºs 2, 4 (vigor 1900-01-01). Decision by 30 November each year;
an application lapses after three consecutive periods refused for budget insufficiency. Returns the length of
the current run of budget refusals. -/
def budgetRun : List F53Outcome → Nat
  | [] => 0
  | o :: rest => match o with
    | .refusedBudget => budgetRun rest + 1
    | _ => 0

/-- Outcomes listed latest first. -/
def f53Lapsed (history : List F53Outcome) : Prop := ∃ k ≤ history.length, budgetRun (history.drop k) ≥ 3

def f53DecisionDeadline (y : Nat) : Date := ⟨y, 11, 30⟩

theorem f53_lapse_three : f53Lapsed [.refusedBudget, .refusedBudget, .refusedBudget] :=
  ⟨0, by decide, by decide⟩

/-- Source: Portaria 53/2001 [anexo] art. 14 n.º 1 (vigor 1900-01-01). Contract within 30 days of the
communication of approval to the applicant and to IFADAP (the later of the two). -/
def f53ContractDeadline (toApplicant toIFADAP : Date) : Date :=
  Date.addDays (if toApplicant ≤ toIFADAP then toIFADAP else toApplicant) 30

/-- Source: Portaria 53/2001 [anexo] art. 16 (vigor 1900-01-01). Start within three months of the contract, end
by the contract deadline; the AGRIS coordinator may extend in exceptional cases. -/
def f53ExecutionOk (contract start finish contractEnd : Date) (extended : Bool) : Prop :=
  extended = true ∨ (start ≤ Law.Prazos.addMonths contract 3 ∧ finish ≤ contractEnd)

/-! ## Portaria 51/2001 — forest stands -/

inductive F51Org | producersAssociation | producersCooperative | agriCoopWithForestSection | regieCooperative
  | other

/-- Source: Portaria 51/2001 [anexo] art. 3 a) (vigor 1900-01-01). Forest producer organisations. -/
def isForestProducerOrg : F51Org → Bool
  | .other => false
  | _ => true

/-- Source: Portaria 51/2001 [anexo] art. 3 b) (vigor 1900-01-01). Espaços florestais: land with forest trees,
silvo-pastoral use, or uncultivated for more than six years. -/
def isForestSpace (forestTrees silvoPastoral : Bool) (yearsUncultivated : Nat) : Bool :=
  forestTrees || silvoPastoral || decide (yearsUncultivated > 6)

/-- Inputs for art. 6. -/
structure F51Intervention where
  stateShareOfOwner : Rate          -- 100 % for the State itself
  agriEnvEligible : Bool
  yearsToCommercialCut : Option Nat -- none: not exploitable commercially
  yearsSincePublicAid : Option Nat  -- none: never aided
  eligibleRestoration : Bool
  primarilyFirePrevention : Bool
  appliedElsewhere : Bool           -- arborisation/beneficiation, AGRIS risk prevention, Reg. 2158/92

/-- Source: Portaria 51/2001 [anexo] art. 6 (vigor 2001-09-20). The intervention is not eligible. -/
def f51NotEligible (x : F51Intervention) : Bool :=
  decide (x.stateShareOfOwner ≥ 50000) || x.agriEnvEligible ||
  (match x.yearsToCommercialCut with | some n => decide (n ≤ 10) | none => false) ||
  (match x.yearsSincePublicAid with | some n => decide (n < 5) | none => false) ||
  x.eligibleRestoration || x.primarilyFirePrevention || x.appliedElsewhere

theorem forest_space_six_years : isForestSpace false false 6 = false ∧ isForestSpace false false 7 = true := by
  decide

end Law.Acts.Varios.P2070
