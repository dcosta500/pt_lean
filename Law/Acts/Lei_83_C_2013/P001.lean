import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei 83-C/2013 (Orçamento do Estado para 2014), Capítulos II and III: arts. 3, 9 to 11, 15, 16, 19 to 22, 33, 38

## Articles formalized (Lei 83-C/2013 [decreto])
* art. 3: cativações (12,5 % of national-financing project spend, the reserve rubric, 15 % of agrupamento 02), the
  exemptions of n.º 4, descativação and reinforcement (n.º 6, 13), redistribution (n.º 8, 9), choice of projects (n.º 10),
  who decides for the Presidência and the Assembleia (n.º 11), exclusion of the CFP (n.º 12).
* art. 9: report to the DGTF on property revenue by 31 March 2014.
* art. 10: payment of the onerosidade counterpart within 90 days of the communication; exemption of the MNE for the CPLP rent.
* art. 11: DGTF opinion on renewal of leases made between 1990 and 2005, and sending the contract 60 days ahead.
* art. 15: allocation of Polis capital up to 6 000 000 euro, with authorisation.
* art. 16: which reorganisations are admitted in 2014, creation of services, no increase of dirigente posts.
* art. 19: retention of State transfers (who, for which debts, 5 % cap for regions, local authorities, missing information,
  budget reinforcement plan).
* art. 20: transfers to foundations in 2014 (50 % heavier reduction, caps, prohibitions, prior binding opinion, liability).
* art. 21: Lei de Programação Militar appropriation reduced by 48,55 %.
* art. 22: transfer of up to 40 000 000 euro to the Fundo de Pensões dos Militares das Forças Armadas, its restitution, and
  the transfer to the CGA after the fund is extinguished.
* art. 33: pay reduction of 2014 (scope, thresholds, interpolation, floor of 675 euro, contributions, supplements,
  exclusions).
* art. 38: monthly subvenção of workers in licença extraordinária (50 % cut of the percentages, cap of 2 IAS, ban on remunerated
  activity in public bodies).

Art. 17 is triaged (organisational authorisations).

## Modelling choices and readings
* Money is in cents. Percentages are milli-percent `Int`; results of `Law.scaled` are in 10⁻⁵ cent and are only turned
  into cents (rounded down) where the statute speaks of a cash amount (art. 33, art. 38).
* Facts left to judgment ("razões excecionais", "necessárias para o processo de reorganização judiciária") are `Bool` inputs.
* Art. 3: the percentages are applied to the whole base (n.º 7). Rubric codes are written without the leading zero
  (`020220` is `20220`). Art. 3 n.º 4 d) does not exempt anything from cativação (it only says where a revenue reverts) and is
  not encoded. n.º 4 b) is a single flag (revenue of the FRI transferred to the MNE). The exemptions apply to n.º 1 and 3 only,
  not to the reserve of n.º 2. N.º 4 a) exempts the own revenue in the budgets of the bodies it
  lists; the other reading takes "inscritas nos orçamentos ..." as said of the FCT transfers only
  and exempts all expenditure financed with own revenue, which leaves b) with nothing to do. In
  n.º 4 e) the rubric 010201, «Encargos das instalações», stands among rubrics of agrupamento 02 and
  looks like a slip for 020201; the text is followed.
  In n.º 6 and 13 the reinforcement of a cativated rubric is decided by the tutelary member when the
  counterpart is in the same economic grouping, otherwise the n.º 6 regime (exceptional reasons plus the finance member) is used.
* Art. 9: the 31 March 2014 deadline is inclusive.
* Arts. 10 n.º 1 and 20 n.º 8: the days are counted from the day after the communication or the
  transfer, and an end on a Sunday or holiday passes to the next working day (DL 47344/1966 [anexo]
  arts. 279 e) and 296; `Law.Prazos.fimDoPrazo`). Regional and municipal holidays are not in the
  calendar.
* Art. 11: "entre 1990 e 2005" is read as the years 1990 to 2005 inclusive; "com 60 dias de antecedência" is read as: sent at
  least 60 days before the start of the period for opposition.
* Art. 15: the 6 000 000 euro is read as a cap on the total allocated.
* Art. 16 n.º 1: a reorganisation outside 2014 is not touched by the article. n.º 3 is read as applying to both reorganisations and
  creations.
* Art. 19 n.º 2: the 5 % cap is read as applying to everything retained from a region in the year (the amount retained is the
  total). n.º 3: the Lei 73/2013 requirement is read as also governing the n.º 6 retention (n.º 6 says "nos termos do n.º 1").
  The special regime of the Código das Expropriações, which n.º 3 keeps, lifts that requirement
  only: the debt must still meet n.º 1. The other reading leaves that regime wholly apart, with its
  own creditors and conditions.
* Art. 20 n.º 1: "agravamento em 50 % das reduções" is read as multiplying the reduction of the RCM by 1,5; n.º 16 lets an
  exceptional despacho choose a smaller aggravation (never larger). n.º 4 and 5 and the caps of n.º 2 and 3 are read as binding
  only State direct and indirect administration (they name "serviços e organismos da administração direta e indireta do
  Estado"); n.º 7 binds every entity of art. 33, regions and local authorities excepted by n.º 8. The 30 days of n.º 8 run from the
  transfer (the text does not say from when). n.º 11 reduces the State transfers to central autonomous bodies, regions and
  local authorities that breach the article.
* Art. 33: the table of reference rates of n.º 4 c) is "(ver documento original)" in the DB, so it is an input (`refTable`, with
  the shape checked by `refTableOk`). The statute fixes the rates between 2,5 % and 12 %, 675 euro and 2000 euro. At exactly
  2000 euro n.º 1 a) ("inferiores") and b) ("superiores") both stop short; n.º 2 and n.º 4 c) include 2000, and here 2000 is
  taken with the 12 % of b). Amounts at or below 675 euro are not reduced. The statute does not say how to round the interpolation;
  we round the reduction down to the cent. n.º 14 is read as: the reduction is dropped altogether when the result would be below
  the minimum wage of the country. Art. 33 n.º 2 gives the same 12 % that n.º 1 b) already gives above 2000 euro; its role is
  to bring in people outside n.º 9, which is modelled in the scope.
* Art. 33 n.º 6: `partReduction` shares out the reduction already limited by n.º 5. The text
  applies "a taxa de redução prevista no n.º 1" to the payments subject to the discount; the two
  differ only when the floor of 675 euro cuts the reduction.
* Art. 38: the percentages of art. 32 of Lei 53/2006 are not in these articles and are inputs; the subvenção is rounded down to the
  cent.

## Findings
None.

## Left out
Art. 3 n.º 4 d), n.º 5 (transfers of the Assembleia are covered, which only repeats the scope), art. 9 n.º 2 and 3 (competence of the
DGTF), art. 16 n.º 4 and 5 (authorisations to the Government), art. 20 n.º 6 (the long definition of "transferência"), n.º 17 (prevalence),
art. 33 n.º 3 (monthly information duty), n.º 15 (imperative nature), the list of persons of n.º 9 (a single Bool `inListN9`), art. 38 n.º 3
beyond the choice of the remuneration, and the content of art. 32 n.º 8 to 10 of Lei 53/2006.
-/

namespace Law.Acts.Lei_83_C_2013.P001

open Law
open Law.Prazos (fimDoPrazo)

/-! ## Article 3: cativações -/

/-- The facts that can exempt an expenditure from the cativações of art. 3 n.º 1 and 3. -/
structure Exemption where
  /-- a) the expenditure is financed with own revenue, FCT transfers included -/
  ownRevenueFinanced : Bool
  /-- a) it is in the budget of an autonomous service or fund of the education or science areas,
  of a State laboratory or of another public research institution -/
  listedBody : Bool
  /-- b) own revenue of the FRI transferred to the budgets of the Ministry of Foreign Affairs -/
  friRevenueToMNE : Bool
  /-- the rubric code (020220 is written 20220) -/
  rubric : Nat
  /-- c) the rubric 020220 is applied to legal aid and the fees of public mediation -/
  paysJudicialAidOrMediation : Bool
  /-- e) the appropriation is needed for the judicial reorganisation and the Plano de Ação para a Justiça na Sociedade de Informação -/
  neededForJusticeReorganisation : Bool

/-- The rubrics listed in art. 3 n.º 4 e) (leading zero dropped). -/
def justiceRubrics : List Nat :=
  [20104, 20108, 10201, 20202, 20203, 20204, 20205, 20209, 20210, 20214, 20215, 20216, 20219, 20220,
   70103, 70104, 70107, 70108, 70109, 70110, 70206]

/-- Exemption from the cativações of n.º 1 and 3: own revenue of a listed body (a), FRI revenue
(b), rubric 020220 for legal aid and mediation (c), the rubrics of e) when needed for the judicial
reorganisation, and rubrics 020222 and 020223 (f).

Source: Lei 83-C/2013 [decreto] art. 3 n.º 4 (vigor 1900-01-01). -/
def exceptedFromCativacao (e : Exemption) : Bool :=
  (e.ownRevenueFinanced && e.listedBody) || e.friRevenueToMNE ||
  (e.rubric == 20220 && e.paysJudicialAidOrMediation) ||
  (justiceRubrics.contains e.rubric && e.neededForJusticeReorganisation) ||
  e.rubric == 20222 || e.rubric == 20223

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 1, 4 e 12 (vigor 1900-01-01). Amount cativated (in 10⁻⁵ cent) on the expenditure of
projects with national financing: 12,5 %, nothing when exempted (n.º 4) or when the entity is the Conselho das Finanças Públicas
(n.º 12). The base is the total of the projects (n.º 7). -/
def cativoProjects (isCFP : Bool) (e : Exemption) (nationalProjectSpend : Int) : Int :=
  if isCFP || exceptedFromCativacao e then 0 else scaled nationalProjectSpend 12500

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 2 e 12 (vigor 1900-01-01). The whole value of the rubric «Outras despesas correntes -
Diversas - Outras - Reserva» is cativated (in 10⁻⁵ cent), except for the Conselho das Finanças Públicas; the exemptions of n.º 4 do
not reach it. -/
def cativoReserve (isCFP : Bool) (reserve : Int) : Int :=
  if isCFP then 0 else scaled reserve 100000

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 3, 4 e 12 (vigor 1900-01-01). Amount cativated (in 10⁻⁵ cent): 15 % of the initial
appropriations of agrupamento 02 in the activity budgets of the serviços integrados and the serviços e fundos autónomos, for
national-financing expenditure; nothing when exempted or for the CFP. -/
def cativoServices (isCFP integratedOrAutonomousService : Bool) (e : Exemption) (initialAgrupamento02 : Int) : Int :=
  if isCFP || !integratedOrAutonomousService || exceptedFromCativacao e then 0 else scaled initialAgrupamento02 15000

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 6 (vigor 1900-01-01). Descativação of the verbas of n.º 1 to 3 (and reinforcement of
agrupamento 02) only for exceptional reasons and with the authorisation of the finance member. -/
def descativacaoAllowed (exceptionalReasons authorizedByFinanceMember : Bool) : Prop :=
  exceptionalReasons = true ∧ authorizedByFinanceMember = true

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 6 e 13 (vigor 1900-01-01). Reinforcement of a cativated rubric: the member of the
Government of the tutela decides, within the programme, if the counterpart comes from the same economic grouping (n.º 13);
otherwise the n.º 6 regime applies (exceptional reasons and the finance member). -/
def reinforcementAllowed (counterpartInSameEconomicGrouping : Bool)
    (authorizedByTutela exceptionalReasons authorizedByFinanceMember : Bool) : Prop :=
  if counterpartInSameEconomicGrouping then authorizedByTutela = true
  else descativacaoAllowed exceptionalReasons authorizedByFinanceMember

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 8 (vigor 1900-01-01). An entity may redistribute the cativações among its projects
(or among the rubrics of agrupamento 02) as long as the total cativated is kept. -/
def redistributionAllowed (before after : List Int) : Prop := after.sum = before.sum

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 9 (vigor 1900-01-01). The cativação may be moved between serviços integrados and
serviços e fundos autónomos, in any direction, within each ministry, by despacho of its member of the Government. -/
def crossServiceRedistributionAllowed (sameMinistry despachoOfMinister : Bool) : Prop :=
  sameMinistry = true ∧ despachoOfMinister = true

/-- The kinds of project a cativação can fall on (n.º 10). -/
inductive ProjectKind
  | notCofinanced
  /-- the national counterpart of a cofinanced project; `applicationSubmitted` says that its candidature was already submitted -/
  | nationalCounterpart (applicationSubmitted : Bool)

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 10 (vigor 1900-01-01). Cativated project verbas must fall on non-cofinanced projects or,
when that is not possible, on the national counterpart of cofinanced projects whose candidatures have not yet been submitted. -/
def cativoTargetAllowed (notCofinancedPossible : Bool) : ProjectKind → Bool
  | .notCofinanced => true
  | .nationalCounterpart submitted => !notCofinancedPossible && !submitted

/-- Who lifts the cativação. -/
inductive Decider
  | financeMember
  | ownOrgan
  deriving DecidableEq

/-- Source: Lei 83-C/2013 [decreto] art. 3 n.º 11 (vigor 1900-01-01). For the Presidência da República and the Assembleia da República
the descativação belongs to their own organs; otherwise to the finance member (n.º 6). -/
def descativacaoDecider (presidencyOrAssembly : Bool) : Decider :=
  if presidencyOrAssembly then .ownOrgan else .financeMember

/-- Every cativação is at most the base it falls on, when the base is not negative. -/
theorem cativoProjects_le_base (isCFP : Bool) (e : Exemption) (x : Int) (h : 0 ≤ x) :
    cativoProjects isCFP e x ≤ scaled x 100000 := by
  unfold cativoProjects scaled
  split <;> omega

/-- Services cativação is also never above the base. -/
theorem cativoServices_le_base (isCFP s : Bool) (e : Exemption) (x : Int) (h : 0 ≤ x) :
    cativoServices isCFP s e x ≤ scaled x 100000 := by
  unfold cativoServices scaled
  split <;> omega

/-- The rubrics 020222 and 020223 (health services) are never cativated, whatever else holds. -/
theorem health_rubrics_not_cativated (isCFP s : Bool) (e : Exemption) (x : Int)
    (h : e.rubric = 20222 ∨ e.rubric = 20223) : cativoServices isCFP s e x = 0 ∧ cativoProjects isCFP e x = 0 := by
  have : exceptedFromCativacao e = true := by
    unfold exceptedFromCativacao
    rcases h with h | h <;> simp [h]
  simp [cativoServices, cativoProjects, this]

/-- Own revenue of a body that is not listed stays cativated. -/
example : cativoProjects false ⟨true, false, false, 20101, false, false⟩ 1000 = 1000 * 12500 ∧
    cativoProjects false ⟨true, true, false, 20101, false, false⟩ 1000 = 0 := by
  decide

/-- The reserve is cativated entirely, whatever the exemption flags say (the exemptions of n.º 4 are for n.º 1 and 3 only). -/
theorem reserve_not_exemptable (reserve : Int) : cativoReserve false reserve = scaled reserve 100000 := by
  simp [cativoReserve]

/-- A cativação on a cofinanced project can never fall on a project whose candidature was already submitted. -/
theorem cativo_never_on_submitted (p : Bool) : cativoTargetAllowed p (.nationalCounterpart true) = false := by
  simp [cativoTargetAllowed]

/-- Neither the finance member nor anyone else can use a tutelary authorisation alone to lift a cativação (n.º 6), while the
same authorisation suffices for a reinforcement within the same economic grouping (n.º 13). -/
theorem tutela_enough_only_for_reinforcement :
    reinforcementAllowed true true false false ∧ ¬ descativacaoAllowed false false := by
  unfold reinforcementAllowed descativacaoAllowed
  simp

/-! ## Article 9 -/

/-- The content that the information of art. 9 n.º 1 must identify. -/
structure PropertyIncomeReport where
  matricialInscription : Bool
  registry : Bool
  location : Bool
  legalTitleOfOccupation : Bool

/-- All four items of art. 9 n.º 1 are identified. -/
def PropertyIncomeReport.complete (r : PropertyIncomeReport) : Bool :=
  r.matricialInscription && r.registry && r.location && r.legalTitleOfOccupation

/-- The last day to send the information to the DGTF. -/
def reportDeadline : Date := ⟨2014, 3, 31⟩

/-- Source: Lei 83-C/2013 [decreto] art. 9 n.º 1 (vigor 1900-01-01). Services of the State and public bodies with legal personality,
with or without financial autonomy, that are not an empresa, fundação or associação pública, must send to the DGTF by 31 March 2014
detailed information on the revenue from leases and other lasting use of own or State property. -/
def mustReportToDGTF (stateServiceOrPublicBody isEmpresaFundacaoOrAssociacaoPublica : Bool) : Bool :=
  stateServiceOrPublicBody && !isEmpresaFundacaoOrAssociacaoPublica

/-- Source: Lei 83-C/2013 [decreto] art. 9 n.º 1 (vigor 1900-01-01). An obligated body complies if it sent a complete report (not
later than 31 March 2014). `sent = none` means nothing was sent. -/
def reportCompliant (obligated : Bool) (sent : Option Date) (r : PropertyIncomeReport) : Prop :=
  obligated = true → ∃ d, sent = some d ∧ d ≤ reportDeadline ∧ r.complete = true

/-- An empresa, fundação or associação pública is never obliged. -/
theorem enterprises_not_obliged (s : Bool) : mustReportToDGTF s true = false := by
  simp [mustReportToDGTF]

/-- A report sent on 1 April 2014 is late. -/
theorem report_on_1_april_late (r : PropertyIncomeReport) :
    ¬ reportCompliant true (some ⟨2014, 4, 1⟩) r := by
  unfold reportCompliant reportDeadline
  intro h
  obtain ⟨d, hd, hle, _⟩ := h rfl
  cases hd
  revert hle
  decide

/-! ## Article 10 -/

/-- Source: Lei 83-C/2013 [decreto] art. 10 n.º 1 (vigor 1900-01-01). The occupying entities pay the onerosidade counterpart for 2014,
through the secretarias-gerais, within 90 days of the DGTF communication: the last day of payment. -/
def onerosidadeDueDate (communicated : Date) : Date := fimDoPrazo communicated 90

/-- The payment is on time when made by the last day of payment.

Source: Lei 83-C/2013 [decreto] art. 10 n.º 1 (vigor 1900-01-01). -/
def onerosidadePaidInTime (communicated paid : Date) : Prop :=
  paid ≤ onerosidadeDueDate communicated

/-- Communicated on 3 March 2014, the 90th day is Sunday, 1 June: Monday the 2nd is in time. -/
example : onerosidadePaidInTime ⟨2014, 3, 3⟩ ⟨2014, 6, 2⟩ ∧
    ¬ onerosidadePaidInTime ⟨2014, 3, 3⟩ ⟨2014, 6, 3⟩ := by
  unfold onerosidadePaidInTime
  decide +kernel

/-- Source: Lei 83-C/2013 [decreto] art. 10 n.º 2 (vigor 1900-01-01). The Ministry of Foreign Affairs is exempt from the onerosidade
principle only for the rent of the property ceded for the seat of the CPLP. -/
def onerosidadeExempt (isMNE rentUnderCPLPCession : Bool) : Bool := isMNE && rentUnderCPLPCession

/-! ## Article 11 -/

/-- Source: Lei 83-C/2013 [decreto] art. 11 n.º 1 (vigor 1900-01-01). The renewal of leases for installing public services, made in the
name of the State or by public institutes between 1990 and 2005, needs the opinion of the DGTF. -/
def renewalNeedsDGTFOpinion (contractYear : Nat) (inNameOfStateOrByPublicInstitute : Bool) : Bool :=
  inNameOfStateOrByPublicInstitute && decide (1990 ≤ contractYear) && decide (contractYear ≤ 2005)

/-- Source: Lei 83-C/2013 [decreto] art. 11 n.º 2 (vigor 1900-01-01). The contract is sent to the DGTF at least 60 days before the start of
the (legal or contractual) period for opposing the renewal. -/
def contractSentInTime (sent oppositionPeriodStart : Date) : Prop := sent.toDays + 60 ≤ oppositionPeriodStart.toDays

/-- Sent exactly 60 days before the start of the opposition period (2014-01-01 and 2014-03-02) is in time; 59 days is late. -/
theorem sixty_day_boundary :
    contractSentInTime ⟨2014, 1, 1⟩ ⟨2014, 3, 2⟩ ∧ ¬ contractSentInTime ⟨2014, 1, 2⟩ ⟨2014, 3, 2⟩ := by
  unfold contractSentInTime
  decide

/-! ## Article 15 -/

/-- Source: Lei 83-C/2013 [decreto] art. 15 (vigor 1900-01-01). Cap of 6 000 000 euro, in cents. -/
def polisCap : Int := 600000000

/-- Source: Lei 83-C/2013 [decreto] art. 15 (vigor 1900-01-01). The Ministry of the Environment may allocate verbas from the share
capital of the Polis companies, with the authorisation of the finance member, up to a total of 6 000 000 euro. -/
def polisAllocationAllowed (alreadyAllocated amount : Int) (authorizedByFinanceMember : Bool) : Prop :=
  authorizedByFinanceMember = true ∧ 0 ≤ amount ∧ alreadyAllocated + amount ≤ polisCap

/-- Without the authorisation of the finance member nothing can be allocated. -/
theorem polis_needs_authorization (a x : Int) : ¬ polisAllocationAllowed a x false := by
  simp [polisAllocationAllowed]

/-! ## Article 16 -/

/-- A reorganisation of public services. -/
structure Reorganisation where
  year : Nat
  /-- it is part of the transversal reduction of dirigente posts and organic structures in all ministerial areas -/
  inTransversalReduction : Bool
  /-- it results in a reduction of expenditure -/
  reducesExpenditure : Bool
  /-- it aims to improve the operational efficacy of the security forces and the SIRP -/
  improvesSecurityOrSIRP : Bool

/-- Source: Lei 83-C/2013 [decreto] art. 16 n.º 1 (vigor 1900-01-01). During 2014 only reorganisations in the context of the transversal
reduction, or reducing expenditure, or improving the efficacy of the security forces and the SIRP are admitted. -/
def reorganisationAdmitted (r : Reorganisation) : Bool :=
  r.year != 2014 || r.inTransversalReduction || r.reducesExpenditure || r.improvesSecurityOrSIRP

/-- Source: Lei 83-C/2013 [decreto] art. 16 n.º 2 (vigor 1900-01-01). A new service or structure, even temporary, only if the Council of
Ministers expressly decides with reasons, or if it is offset by the extinction or rationalisation of structures of the same ministry
resulting in lower expenditure. -/
def creationAllowed (councilOfMinistersReasonedResolution offsetInSameMinistry offsetReducesExpenditure : Bool) : Bool :=
  councilOfMinistersReasonedResolution || (offsetInSameMinistry && offsetReducesExpenditure)

/-- Source: Lei 83-C/2013 [decreto] art. 16 n.º 3 (vigor 1900-01-01). The number of dirigente posts (those effectively filled) may not
increase, unless the situation implies a reduction of expenditure. -/
def dirigentesChangeAllowed (filledBefore filledAfter : Nat) (reducesExpenditure : Bool) : Bool :=
  decide (filledAfter ≤ filledBefore) || reducesExpenditure

/-- A reorganisation admitted in 2014 only for the efficacy of the security forces or the SIRP (no transversal reduction, no saving)
can never raise the number of dirigentes: n.º 3 narrows n.º 1 c). -/
theorem efficacy_only_reorganisation_cannot_add_dirigentes (r : Reorganisation) (b a : Nat)
    (_h1 : r.inTransversalReduction = false) (h2 : r.reducesExpenditure = false) (h3 : b < a) :
    dirigentesChangeAllowed b a r.reducesExpenditure = false := by
  have : ¬ a ≤ b := by omega
  simp [dirigentesChangeAllowed, h2, this]

/-! ## Article 19 -/

/-- Entities whose transfers may be retained. -/
inductive Recipient
  | autonomousBody
  | region
  | localAuthority
  deriving DecidableEq

/-- Creditors for whose debts a retention may be made. -/
inductive Creditor
  | cga | adse | sns | socialSecurity | dgtf | taxOrContribution
  /-- debts from EU funds not used or wrongly used -/
  | misusedEuFunds
  /-- n.º 6: debts to the State from sale, charge or lease of the properties of art. 12 n.º 1 -/
  | stateRealEstate

/-- A debt of the recipient. -/
structure Debt where
  creditor : Creditor
  overdue : Bool
  enforceable : Bool

/-- Which creditors can be satisfied from which recipient: the real-estate debts of n.º 6 only from local authorities. -/
def creditorReaches : Recipient → Creditor → Bool
  | .localAuthority, .stateRealEstate => true
  | _, .stateRealEstate => false
  | _, _ => true

/-- A current or capital transfer of the State budget may be retained to satisfy an overdue and
enforceable debt to the creditors listed; for regions the amount retained cannot exceed 5 % of the
annual transfer; for local authorities only under Lei 73/2013 (`underLei73`) or the special regime
of the Código das Expropriações (`underExpropriationCode`).

Source: Lei 83-C/2013 [decreto] art. 19 n.º 1, 2, 3 e 6 (vigor 1900-01-01). -/
def retentionAllowed (r : Recipient) (d : Debt) (retained annualTransfer : Int)
    (underLei73 underExpropriationCode : Bool) : Prop :=
  creditorReaches r d.creditor = true ∧ d.overdue = true ∧ d.enforceable = true ∧ 0 ≤ retained ∧
  (r = .region → 100 * retained ≤ 5 * annualTransfer) ∧
  (r = .localAuthority → underLei73 = true ∨ underExpropriationCode = true)

/-- Source: Lei 83-C/2013 [decreto] art. 19 n.º 4 (vigor 1900-01-01). When the information required by the Lei de Enquadramento Orçamental
and the budget execution decree-law is not given in time, for a reason attributable to the competent organs, transfers may be retained
and advances refused until the situation is cured. -/
def retentionForMissingInformation (notInTime attributableToOrgans cured : Bool) : Bool :=
  notInTime && attributableToOrgans && !cured

/-- Source: Lei 83-C/2013 [decreto] art. 19 n.º 5 (vigor 1900-01-01). A request for budget reinforcement caused by new expenditure
commitments or a fall of own revenue requires a plan, presented by the member of the Government of the tutela, that reduces the
corresponding expenditure in the programme in a sustainable way. -/
def reinforcementRequestAdmissible (newCommitmentsOrLowerOwnRevenue planPresented byTutelaMember sustainable : Bool) : Prop :=
  newCommitmentsOrLowerOwnRevenue = true → planPresented = true ∧ byTutelaMember = true ∧ sustainable = true

/-- Retentions from a region never exceed 5 % of its annual transfer, whichever creditor. -/
theorem region_retention_cap (d : Debt) (x t : Int) (u c : Bool)
    (h : retentionAllowed .region d x t u c) : 100 * x ≤ 5 * t := h.2.2.2.2.1 rfl

/-- A debt for State real estate (n.º 6) can only be retained from local authorities, and then still
only under Lei 73/2013 or the expropriations regime (the reading in the header that n.º 3 also
governs n.º 6). -/
theorem real_estate_retention_only_local (r : Recipient) (o e : Bool) (x t : Int) (u c : Bool)
    (h : retentionAllowed r ⟨.stateRealEstate, o, e⟩ x t u c) :
    r = .localAuthority ∧ (u = true ∨ c = true) := by
  obtain ⟨h1, -, -, -, -, h6⟩ := h
  cases r <;> simp [creditorReaches] at h1 ⊢
  exact h6 rfl

/-- A local authority can be retained from under the expropriations regime, outside Lei 73/2013,
and not outside both. -/
example : retentionAllowed .localAuthority ⟨.dgtf, true, true⟩ 100 1000 false true ∧
    ¬ retentionAllowed .localAuthority ⟨.dgtf, true, true⟩ 100 1000 false false := by
  unfold retentionAllowed
  simp [creditorReaches]

/-! ## Article 20 -/

/-- The kind of entity that makes a transfer to a foundation. -/
inductive Transferor
  | stateDirect
  | stateIndirectAutonomousBody
  | stateIndirectOther
  | autonomousRegion
  | localAuthority
  | otherPublicEntity
  deriving DecidableEq

/-- Services and bodies of the direct and indirect administration of the State (including public higher education), the ones that
art. 20 n.º 1 to 5 binds. -/
def Transferor.inStateAdministration : Transferor → Bool
  | .stateDirect | .stateIndirectAutonomousBody | .stateIndirectOther => true
  | _ => false

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 1 e 16 (vigor 1900-01-01). Aggravation, in milli-percent, of the reductions of
transfers to foundations: 50 % unless a despacho of the finance member and the tutela grants an exceptional, smaller limit. -/
def aggravationRate (exceptionalLimit : Option Int) : Int :=
  match exceptionalLimit with
  | none => 50000
  | some l => min l 50000

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 1 (vigor 1900-01-01). The reduction of the transfer in 2014, in 10⁻⁵ cent: the reduction
of the RCM 13-A/2013 aggravated by the aggravation rate (50 %: a reduction of 100 becomes 150). -/
def aggravatedReduction (rcmReduction : Int) (aggravation : Int) : Int := scaled rcmReduction (100000 + aggravation)

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 2 (vigor 1900-01-01). For a transferor with no transfers in 2008 to 2010 to the foundation:
the maximum global transfer of 2014 is the lowest annual global amount transferred in 2011 to 2013, less the reduction under the RCM and
n.º 1 (`reduction`, in cents). -/
def noHistoryCap (t2011 t2012 t2013 reduction : Int) : Int := min (min t2011 t2012) t2013 - reduction

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 3 (vigor 1900-01-01). The global amount transferred in 2014 to a foundation by the services
and bodies of the State administration cannot exceed what the foundation received from them in 2013. -/
def withinTotalOf2013 (total2014 received2013 : Int) : Prop := total2014 ≤ received2013

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 15 (vigor 1900-01-01). The 2013 despachos under art. 14 n.º 13 of Lei 66-B/2012 lapse in
2014: the transfer is reduced by the amount they had excepted, on top of the reduction. -/
def reductionAfterLapseOf2013Despachos (reduction exceptedBy2013Despacho : Int) : Int := reduction + exceptedBy2013Despacho

/-- A transfer to a foundation and the facts that decide how art. 20 applies. -/
structure FoundationTransfer where
  year : Nat
  transferor : Transferor
  /-- the transferor is one of the entities to which art. 33 applies (n.º 7) -/
  isArt33Entity : Bool
  /-- n.º 12: the recipient is one of the three public foundations listed -/
  recipientExemptN12 : Bool
  /-- n.º 13: the transfer is one of the excepted ones (a, social solidarity; b, competitive scientific funding) -/
  exceptedN13 : Bool
  /-- n.º 4: the foundation took part in the census of Lei 1/2012 -/
  foundationAccessedCensus : Bool
  /-- n.º 4: its information was complete and correct so that it could be evaluated -/
  foundationInfoUsable : Bool
  /-- n.º 5: the transferor met its obligations under art. 4 of Lei 1/2012 -/
  transferorMetLei1Duties : Bool
  /-- n.º 5: in 2013 the transferor met art. 14 n.º 4 of Lei 66-B/2012 -/
  transferorMetArt14n4 : Bool
  /-- the prior binding opinion of the finance member: `none` if none was given, `some true` favourable, `some false` unfavourable -/
  opinion : Option Bool
  /-- n.º 1 to 3: the transfer exceeds the reduced amount or the caps -/
  exceedsAmountCap : Bool
  /-- n.º 8: the regional or local transfer was reported to the IGF in time -/
  notifiedIGFInTime : Bool

/-- The transfer is outside the article (n.º 12 and 13). -/
def FoundationTransfer.outsideArticle (t : FoundationTransfer) : Bool := t.recipientExemptN12 || t.exceptedN13

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 4, 5, 12 e 13 (vigor 1900-01-01). During 2014 transfers by State services and bodies are
prohibited to foundations that did not take part in the census or whose information was incomplete or wrong, and from transferors
that did not meet their obligations under Lei 1/2012 art. 4 or art. 14 n.º 4 of Lei 66-B/2012; not for the recipients of n.º 12 and the
transfers of n.º 13. -/
def transferProhibited (t : FoundationTransfer) : Bool :=
  t.year == 2014 && !t.outsideArticle && t.transferor.inStateAdministration &&
  !(t.foundationAccessedCensus && t.foundationInfoUsable && t.transferorMetLei1Duties && t.transferorMetArt14n4)

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 7 e 8 (vigor 1900-01-01). The transfer needs the prior binding opinion of the finance
member when made by an entity of art. 33, except for regions and local authorities (n.º 8) and outside the article (n.º 12, 13). -/
def opinionRequired (t : FoundationTransfer) : Bool :=
  !t.outsideArticle && t.isArt33Entity && t.transferor != .autonomousRegion && t.transferor != .localAuthority

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 9 (vigor 1900-01-01). The opinion can only be issued if a), b) and c) hold: compliance with
the RCM 13-A/2013 and art. 14 of Lei 66-B/2012, compliance of the transferor with Lei 1/2012, and the foundation's situation under the
Lei-Quadro das Fundações. -/
def opinionMayBeIssued (rcmAndArt14Met transferorMetLei1 foundationValidated : Bool) : Bool :=
  rcmAndArt14Met && transferorMetLei1 && foundationValidated

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 10 (vigor 1900-01-01). A transfer made without the required prior opinion, or against its
sense, gives rise to civil, financial and disciplinary liability. -/
def liabilityFromOpinion (t : FoundationTransfer) : Bool := opinionRequired t && !(t.opinion == some true)

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 8 (vigor 1900-01-01). Transfers of regions and local authorities must be reported to the
IGF within 30 days (counted from the transfer). -/
def igfReportInTime (transfer reported : Date) : Prop := reported ≤ fimDoPrazo transfer 30

/-- A transfer of 4 April 2014: the 30th day is Sunday, 4 May, and the report of the 5th is in
time. -/
example : igfReportInTime ⟨2014, 4, 4⟩ ⟨2014, 5, 5⟩ ∧
    ¬ igfReportInTime ⟨2014, 4, 4⟩ ⟨2014, 5, 6⟩ := by
  unfold igfReportInTime
  decide +kernel

/-- The transfer breaks art. 20: prohibited, without or against the opinion, over a cap (State administration only), or, for regions and
local authorities, not reported to the IGF. -/
def violatesArticle20 (t : FoundationTransfer) : Bool :=
  transferProhibited t || liabilityFromOpinion t ||
  (t.transferor.inStateAdministration && !t.outsideArticle && t.exceedsAmountCap) ||
  ((t.transferor == .autonomousRegion || t.transferor == .localAuthority) && !t.outsideArticle && !t.notifiedIGFInTime)

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 11 (vigor 1900-01-01). A breach by a central autonomous body, a region or a local
authority also reduces the State budget transfers to that entity. -/
def stateTransfersReduced (t : FoundationTransfer) : Bool :=
  violatesArticle20 t &&
    (t.transferor == .stateIndirectAutonomousBody || t.transferor == .autonomousRegion || t.transferor == .localAuthority)

/-- Source: Lei 83-C/2013 [decreto] art. 20 n.º 14 (vigor 1900-01-01). The dirigentes of the services are civilly, financially and
disciplinarily liable for the charges incurred from non-compliance or unjustified delay in carrying out the article, when it is
attributable to them. -/
def dirigenteLiable (nonComplianceOrUnjustifiedDelay attributable : Bool) : Bool := nonComplianceOrUnjustifiedDelay && attributable

/-- The aggravation never exceeds 50 %. -/
theorem aggravation_le_50 (l : Option Int) : aggravationRate l ≤ 50000 := by
  cases l <;> simp [aggravationRate] <;> omega

/-- The cap of n.º 2 is not above any of the three annual amounts when the reduction is not negative. -/
theorem noHistoryCap_le_each (a b c r : Int) (h : 0 ≤ r) :
    noHistoryCap a b c r ≤ a ∧ noHistoryCap a b c r ≤ b ∧ noHistoryCap a b c r ≤ c := by
  unfold noHistoryCap
  omega

/-- Regions and local authorities are never caught by the prohibitions of n.º 4 and 5 (they bind only the State administration, the
reading in the header). Their breach of art. 20 can only come from the IGF report (n.º 8), since they need no opinion either. -/
theorem region_local_only_notification (t : FoundationTransfer)
    (h : t.transferor = .autonomousRegion ∨ t.transferor = .localAuthority) :
    transferProhibited t = false ∧ liabilityFromOpinion t = false ∧
    (violatesArticle20 t = true → t.notifiedIGFInTime = false ∧ t.outsideArticle = false) := by
  rcases h with h | h <;>
  · have hs : t.transferor.inStateAdministration = false := by simp [h, Transferor.inStateAdministration]
    refine ⟨?_, ?_, ?_⟩
    · simp [transferProhibited, hs]
    · simp [liabilityFromOpinion, opinionRequired, h]
    · simp [violatesArticle20, transferProhibited, liabilityFromOpinion, opinionRequired, Transferor.inStateAdministration, h]
      intro h1 h2; exact ⟨h2, h1⟩

/-! ## Article 21 -/

/-- Source: Lei 83-C/2013 [decreto] art. 21 (vigor 1900-01-01). In 2014 the appropriation of mapa xv (Lei de Programação Militar) is the
amount of Lei Orgânica 4/2006 reduced by 48,55 %; result in 10⁻⁵ cent. -/
def lpmAppropriation2014 (amountInLeiOrganica4_2006 : Int) : Int := scaled amountInLeiOrganica4_2006 (100000 - 48550)

/-- The 2014 appropriation is below the amount of the Lei Orgânica when that amount is positive. -/
theorem lpm_reduced (x : Int) (h : 0 < x) : lpmAppropriation2014 x < scaled x 100000 := by
  unfold lpmAppropriation2014 scaled
  omega

/-! ## Article 22 -/

/-- Source: Lei 83-C/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). Cap of 40 000 000 euro, in cents. -/
def pensionFundTransferCap : Int := 4000000000

/-- Source: Lei 83-C/2013 [decreto] art. 22 n.º 1 (vigor 1900-01-01). The Government may transfer from the budget of the Ministry of National
Defence to the Fundo de Pensões dos Militares das Forças Armadas at most 40 000 000 euro, to pay the pension supplements. -/
def pensionFundTransferAllowed (alreadyTransferred amount : Int) : Prop :=
  0 ≤ amount ∧ alreadyTransferred + amount ≤ pensionFundTransferCap

/-- Source: Lei 83-C/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). What the fund still has to give back to the Ministry: everything
transferred less what was already restituted. -/
def restitutionOutstanding (transferred restituted : Int) : Int := transferred - restituted

/-- Source: Lei 83-C/2013 [decreto] art. 22 n.º 2 (vigor 1900-01-01). The restitution is made by the Ministry retaining the proceeds of
the use of the properties assigned to it, up to what is still owed. -/
def restitutionRetained (proceeds outstanding : Int) : Int := min proceeds outstanding

/-- Source: Lei 83-C/2013 [decreto] art. 22 n.º 3 (vigor 1900-01-01). After the fund is extinguished the Government, through the finance
and defence members, may transfer to the CGA the appropriations needed for the same pension supplements. -/
def transferToCGAAllowed (fundExtinguished authorizedByFinanceAndDefenceMembers : Bool) : Prop :=
  fundExtinguished = true ∧ authorizedByFinanceAndDefenceMembers = true

/-- The retention never exceeds what is owed nor what was collected, and when the proceeds are enough the debt is cleared. -/
theorem restitution_retention_bounds (p o : Int) :
    restitutionRetained p o ≤ o ∧ restitutionRetained p o ≤ p ∧ (o ≤ p → restitutionRetained p o = o) := by
  unfold restitutionRetained
  omega

/-! ## Article 33 -/

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Remunerations of 675 euro or less are not reduced (cents). -/
def reductionFloor : Int := 67500

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 1 b) (vigor 1900-01-01). From 2000 euro (cents) the reduction is flat. -/
def flatThreshold : Int := 200000

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 1 b) (vigor 1900-01-01). The flat rate: 12 % (milli-percent). -/
def flatRate : Int := 12000

/-- Shape of the table of reference remunerations of n.º 4 c), which the DB gives only as "(ver documento original)": remunerations
strictly increasing from 675 euro to 2000 euro, every rate between 2,5 % and 12 % (n.º 1 a)). -/
def refTableOk (t : List (Int × Int)) : Bool :=
  let rec incr : List (Int × Int) → Bool
    | a :: b :: rest => decide (a.1 < b.1) && incr (b :: rest)
    | _ => true
  incr t && t.all (fun p => decide (2500 ≤ p.2 ∧ p.2 ≤ 12000)) &&
    (t.head?.map (·.1) == some reductionFloor) && (t.getLast?.map (·.1) == some flatThreshold)

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 4 c) (vigor 1900-01-01). Linear interpolation between the reference rates immediately
below (`lo`) and above (`hi`), applied to the whole remuneration `total`; reduction in cents, rounded down. -/
def interpolatedReduction (lo hi : Int × Int) (total : Int) : Int :=
  (total * (lo.2 * (hi.1 - lo.1) + (hi.2 - lo.2) * (total - lo.1))) / ((hi.1 - lo.1) * 100000)

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 4 c) (vigor 1900-01-01). The reduction for a remuneration found between two consecutive
reference points of the table; `none` if the table does not bracket it. -/
def tableReduction : List (Int × Int) → Int → Option Int
  | lo :: hi :: rest, total =>
      if total ≤ hi.1 then
        (if lo.1 ≤ total then some (interpolatedReduction lo hi total) else none)
      else tableReduction (hi :: rest) total
  | _, _ => none

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 1 (vigor 1900-01-01). Reduction of the total gross monthly remuneration before the floor
of n.º 5: nothing up to 675 euro, interpolated from the table above 675 and below 2000, 12 % of the total from 2000 euro. -/
def rawReduction (refTable : List (Int × Int)) (total : Int) : Option Int :=
  if total ≤ reductionFloor then some 0
  else if total < flatThreshold then tableReduction refTable total
  else some (total * flatRate / 100000)

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 9, 2 e 11 (vigor 1900-01-01). Who is reduced: the persons of the list of n.º 9
(`inListN9`), persons without a legal employment relationship with an entity of n.º 9 who work there in another capacity, other than
service acquisitions of art. 73 (n.º 2 a)), and the private-law teaching or research contracts publicly financed under n.º 11. -/
def coveredByArticle33 (inListN9 noEmploymentRelationButOtherCapacity serviceAcquisitionArt73 privateResearchContractN11 : Bool) : Bool :=
  inListN9 || (noEmploymentRelationButOtherCapacity && !serviceAcquisitionArt73) || privateResearchContractN11

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 5 (vigor 1900-01-01). Where the reduction would leave less than 675 euro, only the reduction
needed to keep 675 euro is applied: `r` limited to `total - 675`; nothing is reduced from a remuneration of 675 euro or less. -/
def capAtFloor (total r : Int) : Int := if reductionFloor < total then min r (total - reductionFloor) else 0

/-- The facts of one person's monthly total remuneration. -/
structure Case33 where
  /-- the total gross monthly remuneration, after the reductions of Lei 12-A/2010 and Lei 47/2010 (n.º 8), in cents -/
  total : Int
  covered : Bool
  /-- n.º 13: public business sector staff for whom an international regulation would directly lower revenue -/
  publicBusinessInternationalRegulation : Bool
  /-- n.º 14: `some w` for staff serving abroad in the peripheral services of the MNE, `w` the minimum wage there (cents) -/
  foreignMinimumWage : Option Int

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 1, 5, 13 e 14 (vigor 1900-01-01). The monthly reduction (cents): zero outside the scope or
under n.º 13; the interpolated or flat reduction limited so that the remuneration does not drop below 675 euro (n.º 5); zero if the
result would be below the minimum wage abroad (n.º 14). `none` if the reference table does not cover the amount. -/
def reduction33 (refTable : List (Int × Int)) (c : Case33) : Option Int :=
  if !c.covered || c.publicBusinessInternationalRegulation then some 0
  else
    match rawReduction refTable c.total with
    | none => none
    | some r =>
      match c.foreignMinimumWage with
      | some w => if c.total - capAtFloor c.total r < w then some 0 else some (capAtFloor c.total r)
      | none => some (capAtFloor c.total r)

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 4 b) (vigor 1900-01-01). The kinds of pecuniary payment. -/
inductive Component
  | baseSalary | subsidy | supplement | emolument | gratuity | subvention | attendanceFee | allowance | representationExpense
  | overtime | otherPecuniary
  | mealSubsidy | perDiem | transportSubsidy | expenseReimbursement | socialBenefit

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 4 a) e b) (vigor 1900-01-01). Whether a payment counts in the total remuneration: base pay,
subsidies, supplements, emoluments, gratuities, subventions, attendance fees, allowances, representation expenses and overtime do; meal
subsidy, per diem, transport subsidy, reimbursements and social benefits (including the annual uniform contribution) do not. -/
def Component.counts : Component → Bool
  | .mealSubsidy | .perDiem | .transportSubsidy | .expenseReimbursement | .socialBenefit => false
  | _ => true

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 4 a) (vigor 1900-01-01). The total gross monthly remuneration: the sum of the payments
that count. -/
def totalRemuneration (payments : List (Component × Int)) : Int :=
  (payments.filter (fun p => p.1.counts)).foldr (fun p acc => p.2 + acc) 0

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 4 d) (vigor 1900-01-01). Holiday and Christmas subsidies are autonomous monthly
amounts: the reduction of the year is the sum of the reductions of the monthly amount and of each subsidy taken on its own. -/
def yearlyReductionOfSubsidies (reductionOf : Int → Int) (monthly holiday christmas : Int) : Int :=
  reductionOf monthly + reductionOf holiday + reductionOf christmas

/-- The part of a payment that is reduced when the reduction `capped` was computed on the aggregate
`total`: the same proportion. For n.º 6 this is a reading (see the header).

Source: Lei 83-C/2013 [decreto] art. 33 n.º 2 e 6 (vigor 1900-01-01). -/
def partReduction (capped total part : Int) : Int := if total = 0 then 0 else capped * part / total

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 4 e) e 6 (vigor 1900-01-01). The base for contributions to the CGA or the social security is
the reduced value of the payments that are subject to them. -/
def contributionBase (capped total contributoryPart : Int) : Int := contributoryPart - partReduction capped total contributoryPart

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 7 (vigor 1900-01-01). A supplement fixed as a percentage of the base pay is computed on the
base pay before the reduction (milli-percent; result in 10⁻⁵ cent). -/
def percentSupplementBeforeReduction (baseSalaryBeforeReduction : Int) (pct : Int) : Int := scaled baseSalaryBeforeReduction pct

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 12 (vigor 1900-01-01). The monthly representation allowance of art. 61 n.º 1 a) of
DL 40-A/98 is reduced by 4 % (result in 10⁻⁵ cent), in addition to the other reductions. -/
def representationAllowanceReduction (allowance : Int) : Int := scaled allowance 4000

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 10 (vigor 1900-01-01). The processing entities pay into the State coffers the amounts
reduced, unless the pay was already budgeted with the reduction. -/
def remittedToState (budgetedWithReduction : Bool) (reduced : Int) : Int := if budgetedWithReduction then 0 else reduced

/-- Source: Lei 83-C/2013 [decreto] art. 33 n.º 11 (vigor 1900-01-01). The article applies to the new private-law teaching or research
contracts that are expressly supported by public SCTN financing. -/
def appliesToPrivateResearchContract (newContract expresslyPublicFinanced : Bool) : Bool := newContract && expresslyPublicFinanced

/-- The floor of n.º 5: when the remuneration is above 675 euro the reduction never takes it below 675 euro. -/
theorem net_at_least_floor (tbl : List (Int × Int)) (c : Case33) (r : Int) (h : reduction33 tbl c = some r)
    (hge : reductionFloor ≤ c.total) : reductionFloor ≤ c.total - r := by
  have key : ∀ x, reductionFloor ≤ c.total - capAtFloor c.total x := by
    intro x; unfold capAtFloor; split <;> omega
  unfold reduction33 at h
  split at h
  · injection h with h; subst h; omega
  · split at h
    · exact absurd h (by simp)
    · split at h
      · split at h
        · injection h with h; subst h; omega
        · injection h with h; subst h; exact key _
      · injection h with h; subst h; exact key _

/-- The reduction for the minimum wage abroad (n.º 14) never changes anything when that minimum is at most 675 euro: n.º 5 already
keeps the remuneration at 675 euro or more. -/
theorem n14_inert_when_minimum_at_most_floor (tbl : List (Int × Int)) (c : Case33) (w : Int)
    (hw : w ≤ reductionFloor) (hc : c.foreignMinimumWage = some w) :
    reduction33 tbl c = reduction33 tbl { c with foreignMinimumWage := none } := by
  have key : ∀ x, w ≤ c.total - capAtFloor c.total x ∨ c.total ≤ reductionFloor := by
    intro x; unfold capAtFloor; split <;> omega
  unfold reduction33
  simp only [hc]
  split
  · rfl
  · split
    · rfl
    · rename_i r0 _
      by_cases hl : c.total - capAtFloor c.total r0 < w
      · have : c.total ≤ reductionFloor := by
          rcases key r0 with k | k <;> omega
        have h0 : capAtFloor c.total r0 = 0 := by unfold capAtFloor; split <;> omega
        simp [hl, h0]
      · simp [hl]

/-- A payment is never reduced by more than the aggregate reduction when parts are not negative and add up to at most the total. -/
theorem partReduction_le (capped total part : Int) (h0 : 0 ≤ capped) (_h1 : 0 ≤ part) (h2 : part ≤ total) (h3 : 0 < total) :
    partReduction capped total part ≤ capped := by
  unfold partReduction
  have : ¬ total = 0 := by omega
  simp only [this, if_false]
  exact Int.ediv_le_of_le_mul h3 (Int.mul_le_mul_of_nonneg_left h2 h0)

/-! ## Article 38 -/

/-- Source: Lei 83-C/2013 [decreto] art. 38 n.º 1 (vigor 1900-01-01). The percentage of art. 32 n.º 5 and 12 of Lei 53/2006 is reduced by 50 %. -/
def licencaPercentage (originalPct : Int) : Int := originalPct / 2

/-- Source: Lei 83-C/2013 [decreto] art. 38 n.º 1 a 3 (vigor 1900-01-01). The monthly subvenção (cents, rounded down): the remuneration the
worker had in mobilidade especial, without the limit of art. 31 n.º 3 of Lei 53/2006, times the halved percentage, and never above twice
the IAS (`ias`, cents). -/
def subvencaoMensal (uncappedMobilityRemuneration : Int) (originalPct : Int) (ias : Int) : Int :=
  min ((uncappedMobilityRemuneration * originalPct / 2) / 100000) (2 * ias)

/-- Source: Lei 83-C/2013 [decreto] art. 38 n.º 4 (vigor 1900-01-01). The subvenção still suffers the reduction of art. 33 (if the
beneficiary is covered), given as the amount of that reduction. -/
def subvencaoAfterArt33 (subvencao reduction : Int) : Int := subvencao - reduction

/-- Counterparties with whom a worker in licença extraordinária cannot have a remunerated activity. -/
inductive Counterparty
  | publicAdministrationBody
  | publicAssociation
  | publicBusinessEntity
  | other

/-- Source: Lei 83-C/2013 [decreto] art. 38 n.º 5 e 6 (vigor 1900-01-01). Forbidden: any remunerated professional activity in bodies,
services and organisms of the public administrations, public associations and public business entities, whatever its duration, regularity,
remuneration, nature of contract (public or private, labour or services), whether the worker binds himself personally or acts under a contract
of the public body with a one-person company or legal person with which he has a relationship (`bindsPersonallyOrViaRelatedEntity`). -/
def activityForbidden (remunerated : Bool) (c : Counterparty) (bindsPersonallyOrViaRelatedEntity : Bool) : Bool :=
  remunerated && bindsPersonallyOrViaRelatedEntity &&
    match c with
    | .publicAdministrationBody | .publicAssociation | .publicBusinessEntity => true
    | .other => false

/-- The subvenção never exceeds twice the IAS. -/
theorem subvencao_le_two_ias (r : Int) (p : Int) (ias : Int) : subvencaoMensal r p ias ≤ 2 * ias := by
  unfold subvencaoMensal
  omega

/-- The halved percentage never exceeds the original one when that is not negative. -/
theorem licencaPercentage_le (p : Int) (h : 0 ≤ p) : licencaPercentage p ≤ p := by
  unfold licencaPercentage
  omega

end Law.Acts.Lei_83_C_2013.P001
