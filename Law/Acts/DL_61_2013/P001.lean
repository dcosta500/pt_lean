import Law.Common
import Law.Prazos.Counting

/-!
# DL 61/2013, batch 001: reporting financial institutions, non-reporting institutions, excluded accounts and reportable
# accounts (automatic exchange of financial-account information)

## Articles formalized (source: `DL 61/2013 [decreto]`, consolidated text in `data/dre.sqlite3`)
Art. 4.º-A (n.ºs 1-17), 4.º-B (n.ºs 1-9), 4.º-E (n.ºs 1-2), 4.º-G (n.ºs 1-11).

## File layout
Art. 4.º-A n.º 5 refers to the "ENF ativa" criteria of art. 4.º-G n.º 10, which in turn use the passive-income notion of
n.º 11; those two numbers are therefore defined first (namespace `Art4G`, part 1), then art. 4.º-A, 4.º-B and 4.º-E, and
then the rest of art. 4.º-G (namespace `Art4G`, part 2). Nothing is imported from `Law/Acts/`.

## Modelling choices and readings
* All the notions are definitional ("entende-se por"). Each is a `Bool` function of the facts that the text makes
  relevant. Facts that the text leaves to judgment or to another act (whether an entity is a "instituição de crédito",
  whether a fund is "regulado", whether a person is resident in another Member State under that State's law, what the
  FATF Recommendations require, the list of art. 4.º-F, the lists of participating jurisdictions) are `Bool` inputs.
* Amounts expressed in the statute in USD (50 000, 1 000 000, 10 000) are in whole USD (`Nat`). The aggregation rules of
  arts. 25.º-27.º of the annex are outside this batch: the aggregated amounts are inputs.
* Percentages: "iguais ou superiores a 20 % / 50 %" is `num * 100 ≥ pct * den` (`incomeShareAtLeast`); "menos de 50 %"
  is the strict opposite. With zero gross income the "at least" test is therefore met (0 ≥ 0) and the "less than" test
  is not; this is the literal reading and is not corrected.
* The period "no mais curto dos seguintes períodos" (three years ending 31 December of the previous year, or the life of
  the entity) is `periodMonths`; the incomes passed to the percentage tests are incomes over that period.
* Art. 4.º-A n.º 1 a): the exceptions ("com exceção de qualquer sucursal ... fora deste território, bem como qualquer
  sucursal situada em território português de uma instituição financeira com sede fora") are read as: a Portuguese-seated
  institution counts except through its branches abroad; a branch in Portugal of a foreign-seated institution counts.
* Art. 4.º-A n.º 2 c) with n.º 4: "sempre que os rendimentos ... sejam iguais ou superiores a 50 %" is a sufficient test of
  "principal atividade"; the input `principalActivityOtherwise` covers a principal activity shown by other means.
* Art. 4.º-A n.º 6: services consisting only of exchange transactions do not count under n.º 2 c) iii).
* Art. 4.º-A n.º 9 ("designadamente"): the listed kinds of vehicle are treated as investment entities; art. 4.º-A n.º 5
  (active ENF exclusion) is applied to every route.
* Art. 4.º-A n.º 12: the 60 days run from the instructions if there were any, otherwise from the receipt of the funds
  (`heldDays`); "superior a 60 dias" is `> 60`.
* Art. 4.º-A n.º 16: the issuer's determination that the cryptoasset cannot be used for payment or investment is an input.
* Art. 4.º-B n.º 1 a) i)/ii): the exceptions are inputs saying that the matter under consideration is that payment or that
  activity; for ii) the holders must not be financial institutions, public entities, international organisations or
  central banks.
* Art. 4.º-B n.º 3: (a) and (b) are applied with (b) prevailing when both facts hold (income from commercial banking-like
  activity serving individuals is income that inures to individuals).
* Art. 4.º-B n.º 6 is a non-exhaustive list ("nomeadamente") of entities that are "qualificáveis"; it is encoded as
  `isListedNationalEntity`, not as a rule that settles non-reporting status (the other numbers still apply).
* Art. 4.º-B n.º 4 (`isInternationalOrganisation`, read as in batch 002, art. 4.º-Q n.º 1 h)): an
  agency wholly owned by an organisation that meets the conditions needs no headquarters agreement
  of its own. In the other reading "que tenha um acordo de sede" binds the agency too.
* Art. 4.º-B n.º 7 d): the qualified credit card issuer conditions i) or ii) are alternatives; "pelo menos a partir de
  1 de janeiro de 2016" means the policies are in place on or before that date. n.º 7 d) iii) only points to the
  aggregation rules. In this reading an issuer set up after 1 January 2016 can never qualify.
* Art. 4.º-B n.º 8-9: bearer shares do not disqualify an exempt collective investment vehicle if all of n.º 9 a)-d) hold;
  the holdings test is evaluated ignoring the bearer shares themselves (`holdingsAllNonReportable` is the input).
* Art. 4.º-B n.º 8: in "exceto se essa entidade for qualificável como ENF" the entity is read as
  the vehicle. It can also be read as the entity that holds the participation.
* Art. 4.º-E n.º 1 c) i): premiums are at least annual when each falls due no later than twelve
  months after the one before, and the period ends no later than twelve months after the last.
* Art. 4.º-E n.º 1 e) v) 5): "há mais de 12 meses" is counted between the two dates. It is a
  duration, so the end does not move off a Sunday or holiday.
* Art. 4.º-E n.º 1 a) v) / b) iv): the "limite" of contributions is an `Option` (no limit = `none`); transfers from other
  excluded accounts are already left out of the figure supplied.
* Art. 4.º-E n.º 1 f): moving 90-day average of the end-of-day balance (`sum90 ≤ 90 * 10 000`) on every day of the calendar
  year (days are numbered in a continuous epoch so that the window of the first days of the year looks at the end of the
  previous year).
* The DB text of art. 4.º-E n.º 1 has, after alínea f), two lines "i) Evitar que os clientes
  efetuem pagamentos em excesso ... / ii) Garantir ...". They are what is left of the former
  alínea f) of the same article, the account for credit-card overpayments (DL 64/2016 [decreto]
  art. 5), in whose place today's alínea f) stands. They are ignored.
* Art. 4.º-E n.º 2 e) still refers to "a alínea f) do número anterior", which was that card account
  and is today the electronic-money account. The module follows the current text.
* Art. 4.º-G n.º 1: the status of excluded account (art. 4.º-E) is not stated in art. 4.º-G; the two are therefore separate
  predicates and the caller combines them.
* Art. 4.º-G n.º 9: "ENF passiva" is read as two classes: (a) an ENF that is not an ENF ativa; (b) an investment entity of
  art. 4.º-A n.º 3 that is not a financial institution of a participating jurisdiction (that second class is by its nature
  a financial institution, so it cannot be read as a subset of ENF; the text's "ou" is read as a union).
* Art. 4.º-G n.º 10 a): the "ativos detidos" are the assets held during the previous year (a figure supplied).
* Art. 4.º-G n.º 11: the exception for a dealer in financial assets takes off only the part of its
  ordinary-course income that is in the items a) to j); what is in none of them was never counted.
* Art. 4.º-G n.º 11 i): "rendimento líquido de swaps" keeps its sign, so a net loss on swaps
  reduces the other items, while the three "excedente" items f) to h) are floored at zero. The
  other reading floors the swaps too.

## Findings
* `depositoryN2b_implies_N1b`, `depositoryN1b_not_N2b`: art. 4.º-A defines "Instituição de depósito" twice, in n.º 1 b)
  (includes an entity that "detenha moeda eletrónica ou moedas digitais de banco central em benefício dos clientes") and in
  n.º 2 b) (without that limb), and n.º 2 says it is "para efeitos da alínea a) do número anterior", which is where the
  term is used. An entity whose only deposit-like activity is holding electronic money for clients is a depository
  institution under n.º 1 b) and not under n.º 2 b). It depends on reading n.º 2 b) as a definition that applies to n.º 1 a) ii)
  rather than as a leftover of the pre-amendment text, which the statute does not say.

## Left out
Art. 4.º-A n.º 15 (what a "criptoativo" is under Regulamento (UE) 2023/1114) is a cross-reference: the status is an input.
Art. 4.º-F (lists) and the annex (due diligence, aggregation) are other articles.
-/

namespace Law.Acts.DL_61_2013.P001

open Law
open Law.Prazos (addMonths)

/-! ## Shared helpers -/

/-- "iguais ou superiores a `pct` %": `num` is at least `pct` percent of `den` (exact integer test). -/
def incomeShareAtLeast (num den : Cents) (pct : Nat) : Bool :=
  decide (num * 100 ≥ (pct : Int) * den)

/-- Length in months of "o mais curto dos seguintes períodos": three years ending on 31 December of the previous
year, or the period of existence of the entity (given in months). -/
def periodMonths (existenceMonths : Nat) : Nat := min 36 existenceMonths

/-! ## Part 1 of art. 4.º-G: n.º 10 (ENF ativa) and n.º 11 (rendimento passivo), needed by art. 4.º-A n.º 5 -/

namespace Art4G

/-- The items of income listed in art. 4.º-G n.º 11 (amounts in cents; the three "excedente" items are net gains minus losses
and may be negative). -/
structure PassiveIncomeItems where
  dividends : Cents
  interest : Cents
  interestEquivalent : Cents
  rentsAndRoyalties : Cents
  rentsAndRoyaltiesFromActiveBusinessWithEmployees : Cents
  annuities : Cents
  netGainsOnFinancialAssetSales : Cents
  netGainsOnFuturesForwardsOptionsEtc : Cents
  netForeignExchangeGains : Cents
  netSwapIncome : Cents
  monetizableInsurancePayments : Cents
  /-- The ENF regularly acts as a dealer in financial assets. -/
  actsRegularlyAsDealer : Bool
  /-- Of the income from the ordinary course of that dealing, the part that is already in the
  items a) to j) above. Only this part is taken off: what is in no item, such as brokerage
  commissions, was never counted. -/
  dealerIncomeInItems : Cents

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 11 (vigor 2026-06-08). Passive income: the items a)
to j), less the part of a regular dealer's ordinary-course income that is in them; never below
zero. -/
def passiveIncome (i : PassiveIncomeItems) : Cents :=
  let rents := max 0 (i.rentsAndRoyalties - i.rentsAndRoyaltiesFromActiveBusinessWithEmployees)
  let total := i.dividends + i.interest + i.interestEquivalent + rents + i.annuities
    + max 0 i.netGainsOnFinancialAssetSales + max 0 i.netGainsOnFuturesForwardsOptionsEtc
    + max 0 i.netForeignExchangeGains + i.netSwapIncome + i.monetizableInsurancePayments
  max 0 (total - (if i.actsRegularlyAsDealer then i.dealerIncomeInItems else 0))

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 h) (vigor 2026-06-08). Facts of the
non-profit criterion. -/
structure NonProfitFacts where
  /-- h) i) Established and operates exclusively for religious, charitable, artistic, cultural, sporting or educational
  purposes, or as a professional / business / civic / social-welfare organisation. -/
  nonProfitPurposeOnly : Bool
  /-- h) ii) Exempt from income tax in its State of residence. -/
  incomeTaxExempt : Bool
  /-- h) iii) No shareholders or members with a proprietary or beneficial interest in income or assets. -/
  noOwnersWithInterest : Bool
  /-- h) iv) Law or constitutive documents do not permit distribution or use for the benefit of non-charities, except for
  charitable activity, reasonable remuneration or fair market value payments. -/
  noPrivateDistribution : Bool
  /-- h) v) On liquidation all assets go to a public entity or non-profit organisation or revert to the State. -/
  assetsOnDissolutionGoToPublicOrNonProfit : Bool

/-- The facts relevant to the criteria of art. 4.º-G n.º 10. -/
structure ActiveNFEFacts extends NonProfitFacts where
  /-- Gross income of the previous calendar year. -/
  grossIncomePrevYear : Cents
  /-- Passive income (n.º 11) of the previous calendar year. -/
  passiveIncomePrevYear : Cents
  /-- Assets held during the previous calendar year. -/
  assetsPrevYear : Cents
  /-- Of these, assets that generate or are held to generate passive income. -/
  passiveAssetsPrevYear : Cents
  /-- b) Shares regularly traded on a regulated market, or related entity of such an entity. -/
  tradedOrRelatedToTraded : Bool
  /-- c) Public entity, international organisation, central bank or entity wholly owned by them. -/
  publicBodyOrWhollyOwnedByOne : Bool
  /-- d) Essentially holds shares of / finances and serves subsidiaries whose business is not that of a financial institution. -/
  holdsOrServesNonFinancialSubsidiaries : Bool
  /-- d) ... but the entity operates or presents itself as an investment fund, private equity, venture capital, leveraged
  buyout fund or similar vehicle. -/
  operatesAsInvestmentVehicle : Bool
  /-- e) Months since initial constitution. -/
  monthsSinceConstitution : Nat
  /-- e) Not yet carrying on, nor ever having carried on, any activity. -/
  neverCarriedOnActivity : Bool
  /-- e) Investing capital in assets in order to carry on a business other than that of a financial institution. -/
  investingToStartNonFinancialBusiness : Bool
  /-- f) In the last five years the entity was not a financial institution. -/
  notFinancialInstitutionLastFiveYears : Bool
  /-- f) In the process of liquidating assets or restructuring to continue or resume a non-financial business. -/
  liquidatingOrRestructuringForNonFinancialBusiness : Bool
  /-- g) Main activity is financing and hedging with or for related entities that are not financial institutions. -/
  mainActivityIsGroupFinancingAndHedging : Bool
  /-- g) The ENF provides financing or hedging to an entity that is not a related entity. -/
  servesNonRelatedEntities : Bool
  /-- g) The main activity of the group is not that of a financial institution. -/
  groupMainActivityNotFinancial : Bool

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 a) (vigor 2026-06-08). Active ENF by income and asset test: less than 50 % of the previous
year's gross income is passive income AND less than 50 % of the assets held are passive assets. -/
def activeByIncomeAssets (f : ActiveNFEFacts) : Bool :=
  decide (f.passiveIncomePrevYear * 100 < 50 * f.grossIncomePrevYear)
    && decide (f.passiveAssetsPrevYear * 100 < 50 * f.assetsPrevYear)

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 d) (vigor 2026-06-08). Holding or financing of non-financial subsidiaries, unless the entity
operates or presents itself as an investment fund, private equity, venture capital or leveraged buyout vehicle. -/
def activeHoldingCompany (f : ActiveNFEFacts) : Bool :=
  f.holdsOrServesNonFinancialSubsidiaries && !f.operatesAsInvestmentVehicle

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 e) (vigor 2026-06-08). Start-up: fewer than 24 months since constitution, no activity yet or
before, investing capital to carry on a non-financial business. -/
def activeStartUp (f : ActiveNFEFacts) : Bool :=
  decide (f.monthsSinceConstitution < 24) && f.neverCarriedOnActivity && f.investingToStartNonFinancialBusiness

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 f) (vigor 2026-06-08). Not a financial institution in the last five years and liquidating
or restructuring in order to continue or resume a non-financial business. -/
def activeLiquidating (f : ActiveNFEFacts) : Bool :=
  f.notFinancialInstitutionLastFiveYears && f.liquidatingOrRestructuringForNonFinancialBusiness

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 g) (vigor 2026-06-08). Group financing and hedging entity: main activity is financing/hedging
with related non-financial entities, serves no unrelated entity, and the group's main activity is non-financial. -/
def activeGroupTreasury (f : ActiveNFEFacts) : Bool :=
  f.mainActivityIsGroupFinancingAndHedging && !f.servesNonRelatedEntities && f.groupMainActivityNotFinancial

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 h) (vigor 2026-06-08). Non-profit entity: all five requirements i) to v), cumulatively. -/
def activeNonProfit (f : ActiveNFEFacts) : Bool :=
  f.nonProfitPurposeOnly && f.incomeTaxExempt && f.noOwnersWithInterest && f.noPrivateDistribution
    && f.assetsOnDissolutionGoToPublicOrNonProfit

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 10 (vigor 2026-06-08). An ENF ativa is an ENF that meets any one of the criteria a) to h)
(a: income and assets, b: traded or related to traded, c: public body, d: holding company, e: start-up, f: liquidating,
g: group treasury, h: non-profit). -/
def meetsAnyActiveCriterion (f : ActiveNFEFacts) : Bool :=
  activeByIncomeAssets f || f.tradedOrRelatedToTraded || f.publicBodyOrWhollyOwnedByOne || activeHoldingCompany f
    || activeStartUp f || activeLiquidating f || activeGroupTreasury f || activeNonProfit f

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 9 (vigor 2026-06-08). Passive ENF: (a) an ENF (not a financial institution) that is not an
active ENF; or (b) an investment entity of art. 4-A n.º 3 that is not a financial institution of a participating
jurisdiction. -/
def isPassiveNFE (isNFE meetsActive isInvestmentEntityOfArt4A3 isParticipatingJurisdictionFI : Bool) : Bool :=
  (isNFE && !meetsActive) || (isInvestmentEntityOfArt4A3 && !isParticipatingJurisdictionFI)

end Art4G

/-! ## Art. 4.º-A: reporting financial institutions -/

namespace Art4A

/-- Facts about a financial institution for art. 4.º-A n.º 1 a). -/
structure ReportingFIFacts where
  isFinancialInstitution : Bool
  /-- It is an "Instituição financeira não reportante" (art. 4.º-B). -/
  isNonReporting : Bool
  seatOrEffectiveManagementInPortugal : Bool
  /-- A branch of the institution located outside Portuguese territory. -/
  isBranchOutsidePortugal : Bool
  /-- A branch located in Portugal of an institution whose seat is outside Portugal. -/
  isBranchInPortugalOfForeignSeatedInstitution : Bool
  isCustodial : Bool
  isDepository : Bool
  isInvestmentEntity : Bool
  isSpecifiedInsurer : Bool

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 1 a) (vigor 2026-06-08). Reporting financial institution: a financial institution that is not
non-reporting, with seat or effective management in Portugal (but not its branches abroad), or a branch in Portugal of a
foreign-seated one, and that falls in at least one of the four categories i) to iv). -/
def isReportingFI (f : ReportingFIFacts) : Bool :=
  f.isFinancialInstitution && !f.isNonReporting
    && ((f.seatOrEffectiveManagementInPortugal && !f.isBranchOutsidePortugal)
        || f.isBranchInPortugalOfForeignSeatedInstitution)
    && (f.isCustodial || f.isDepository || f.isInvestmentEntity || f.isSpecifiedInsurer)

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 1 b) (vigor 2026-06-08). Depository institution (n.º 1 b version): a credit institution or other
entity legally authorised to take deposits or other repayable funds in banking or similar business, or one that holds
electronic money or central-bank digital currency for the benefit of clients. -/
def isDepositoryN1b (creditInstitution authorisedToTakeDeposits holdsEMoneyForClients holdsCBDCForClients : Bool) : Bool :=
  creditInstitution || authorisedToTakeDeposits || holdsEMoneyForClients || holdsCBDCForClients

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 2 b) (vigor 2026-06-08). Depository institution (n.º 2 b version, "para efeitos da alínea a) do
número anterior"): a credit institution or other entity legally authorised to take deposits or other repayable funds
in banking or similar business (no electronic-money or CBDC limb). -/
def isDepositoryN2b (creditInstitution authorisedToTakeDeposits : Bool) : Bool :=
  creditInstitution || authorisedToTakeDeposits

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 1 c) (vigor 2026-06-08). Financial institution of a participating jurisdiction: a financial
institution resident there (except its branches outside that jurisdiction) or a branch situated there of a non-resident
institution. -/
def isParticipatingJurisdictionFI (isFI residentInJurisdiction isBranchOutsideJurisdiction
    isBranchInJurisdictionOfNonResident : Bool) : Bool :=
  isFI && ((residentInJurisdiction && !isBranchOutsideJurisdiction) || isBranchInJurisdictionOfNonResident)

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 4 (vigor 2026-06-08). Gross income earned over the relevant period (n.º 4 a) or b), see
`periodMonths`) by an activity is at least `pct` % of the entity's gross income over the same period. -/
def activityShareAtLeast (activityIncome grossIncome : Cents) (pct : Nat) : Bool :=
  incomeShareAtLeast activityIncome grossIncome pct

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 2 a) (vigor 2026-06-08). Custodial institution: a financial intermediary or an entity whose
activity is holding financial assets for third parties, provided that the gross income from holding financial assets
for third parties and related financial services is at least 20 % of its gross income over the relevant period. -/
def isCustodialInstitution (financialIntermediary businessIsCustody : Bool) (custodyIncome grossIncome : Cents) : Bool :=
  (financialIntermediary || businessIsCustody) && incomeShareAtLeast custodyIncome grossIncome 20

/-- The activities of art. 4.º-A n.º 2 c) i) to iii). -/
structure InvestmentActivities where
  /-- i) Transactions in money-market instruments, foreign exchange, interest-rate and index instruments, transferable
  securities or commodity futures trading. -/
  moneyMarketAndSimilarTransactions : Bool
  /-- ii) Individual and collective portfolio management. -/
  portfolioManagement : Bool
  /-- iii) Other investing, administering or managing of financial assets, money or reportable cryptoassets. -/
  otherInvestmentAdministrationManagement : Bool
  /-- n.º 6: the iii) services consist of exchange transactions in the name or on behalf of a client. -/
  iiiConsistsOnlyOfExchangeTransactions : Bool
  /-- The activities are carried out in the name or on behalf of a client. -/
  forAClient : Bool

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 2 c) (vigor 2026-06-08). The activities that count for an investment entity: i) or ii), or iii)
unless (n.º 6) the iii) service consists of exchange transactions, in each case in the name or on behalf of a client. -/
def InvestmentActivities.counts (a : InvestmentActivities) : Bool :=
  a.forAClient && (a.moneyMarketAndSimilarTransactions || a.portfolioManagement
    || (a.otherInvestmentAdministrationManagement && !a.iiiConsistsOnlyOfExchangeTransactions))

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 2 c) (vigor 2026-06-08). Investment entity by principal activity: a counting activity is
the principal one, which n.º 4 presumes whenever its gross income is at least 50 % of the gross income over the relevant
period (`principalActivityOtherwise` for a principal activity shown otherwise). -/
def isInvestmentEntityByActivity (a : InvestmentActivities) (activityIncome grossIncome : Cents)
    (principalActivityOtherwise : Bool) : Bool :=
  a.counts && (incomeShareAtLeast activityIncome grossIncome 50 || principalActivityOtherwise)

/-- The kinds of manager relevant to art. 4.º-A n.º 3 a). -/
inductive ManagerKind
  | depositoryInstitution
  | custodialInstitution
  | specifiedInsurer
  | investmentEntity
  | other
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 3 a) (vigor 2026-06-08). A manager qualifies if it is a depository institution, custodial
institution, specified insurance company or investment entity. -/
def ManagerKind.qualifies : ManagerKind → Bool
  | .other => false
  | _ => true

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 3 (vigor 2026-06-08). Investment entity by gross income: gross income arises mainly
(n.º 4: at least 50 %) from investing, reinvesting or trading in financial assets or reportable cryptoassets, AND the
entity is managed by an entity (or set of entities including at least one) that qualifies, AND the manager carries out,
directly or through a service provider, one of the n.º 2 c) activities on behalf of the managed entity and has discretionary
power over all or part of its assets. -/
def isInvestmentEntityByIncome (investmentIncome grossIncome : Cents) (managers : List ManagerKind)
    (managerCarriesOutActivitiesForManaged managerHasDiscretion : Bool) : Bool :=
  incomeShareAtLeast investmentIncome grossIncome 50 && managers.any ManagerKind.qualifies
    && managerCarriesOutActivitiesForManaged && managerHasDiscretion

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 5 (vigor 2026-06-08). An entity that meets one of the investment-entity routes (n.º 2 c), n.º 3, or
one of the kinds listed in n.º 9) is an investment entity unless it meets any criterion of art. 4-G n.º 10 (active ENF). -/
def isInvestmentEntity (byActivity byIncome ofListedKindN9 : Bool) (nfe : Art4G.ActiveNFEFacts) : Bool :=
  (byActivity || byIncome || ofListedKindN9) && !Art4G.meetsAnyActiveCriterion nfe

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 2 d) (vigor 2026-06-08). Specified insurance company: an insurance company or insurance holding
company legally authorised to carry on life insurance in Portugal that issues, or is obliged to make payments in respect of,
a cash value insurance contract or an annuity contract. -/
def isSpecifiedInsurer (insuranceOrHoldingCompany authorisedForLifeInPortugal issuesOrPaysCashValueOrAnnuity : Bool) : Bool :=
  insuranceOrHoldingCompany && authorisedForLifeInPortugal && issuesOrPaysCashValueOrAnnuity

/-- The kinds of item of art. 4.º-A n.º 7. -/
inductive AssetItem
  /-- a) shares, partnership interests, notes, bonds or other debt securities. -/
  | securityOrDebtInstrument
  /-- b) partnership interests, commodities, swaps and similar instruments. -/
  | partnershipCommodityOrSwap
  /-- c) insurance or annuity contracts. -/
  | insuranceOrAnnuityContract
  /-- d) any interest (including futures, forwards, options) in the above. -/
  | interestInAbove
  /-- n.º 8: a direct interest in real estate, not linked to a debt. -/
  | directRealEstateNotLinkedToDebt
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 8 (vigor 2026-06-08). Financial asset: the items of n.º 7 a) to d) are financial assets; a
direct, non-debt-linked interest in real estate is not. -/
def AssetItem.isFinancialAsset : AssetItem → Bool
  | .directRealEstateNotLinkedToDebt => false
  | _ => true

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 9 (vigor 2026-06-08). Kinds of entity "designadamente" covered by the concept of investment entity:
credit institutions and investment firms authorised to intermediate in Portugal; collective investment institutions and
their managers authorised in Portugal (UCITS, alternative investment, real-estate, venture-capital / social
entrepreneurship / specialised alternative, pension funds, securitisation funds). -/
inductive ListedInvestmentKind
  | creditInstitutionOrInvestmentFirmAuthorisedInPT
  | ucits
  | alternativeInvestmentOrNonFinancialAssets
  | realEstateInvestment
  | ventureCapitalSocialEntrepreneurshipSpecialisedAlternative
  | pensionFund
  | securitisationFund
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 9 (vigor 2026-06-08). Every listed kind is covered, provided it is authorised to carry on the
activity in Portugal (the manager entities, and the credit institutions and investment firms, the same). -/
def ListedInvestmentKind.covered (_ : ListedInvestmentKind) (authorisedInPortugal : Bool) : Bool :=
  authorisedInPortugal

/-- Facts for "moeda eletrónica" (n.º 10). -/
structure EMoneyFacts where
  /-- a) Digital representation of a single fiat currency. -/
  digitalRepresentationOfSingleFiat : Bool
  /-- b) Issued on receipt of funds for the purpose of payment transactions. -/
  issuedOnReceiptOfFundsForPayments : Bool
  /-- c) Represented by a claim on the issuer denominated in the same fiat currency. -/
  claimOnIssuerInSameCurrency : Bool
  /-- d) Accepted as payment by a person other than the issuer. -/
  acceptedByPersonOtherThanIssuer : Bool
  /-- e) Redeemable at any time at face value on the holder's request, by the issuer's regulatory requirements. -/
  redeemableAtParOnRequest : Bool
  /-- n.º 11: created for the sole purpose of facilitating transfer of funds from a client to another person on the client's
  instructions. -/
  createdSolelyToFacilitateTransfer : Bool

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 12 (vigor 2026-06-08). Days funds were held: from the instructions to facilitate the transfer
if there were any, otherwise from the receipt of the funds, until release (day numbers). -/
def heldDays (instructionsDay : Option Nat) (fundsReceivedDay releaseDay : Nat) : Nat :=
  releaseDay - instructionsDay.getD fundsReceivedDay

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 12 (vigor 2026-06-08). A product is not regarded as created for the sole purpose of
facilitating the transfer when the funds are held for more than 60 days. -/
def notSolelyForTransfer (f : EMoneyFacts) (heldDaysCount : Nat) : Bool :=
  !f.createdSolelyToFacilitateTransfer || decide (heldDaysCount > 60)

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 10 (vigor 2026-06-08). Electronic money: all of a) to e), subject to the exclusion of n.º 11
(products created solely to facilitate a transfer of funds), which does not apply when n.º 12 holds (funds held more than
60 days). -/
def isElectronicMoney (f : EMoneyFacts) (heldDaysCount : Nat) : Bool :=
  f.digitalRepresentationOfSingleFiat && f.issuedOnReceiptOfFundsForPayments && f.claimOnIssuerInSameCurrency
    && f.acceptedByPersonOtherThanIssuer && f.redeemableAtParOnRequest && notSolelyForTransfer f heldDaysCount

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 13 (vigor 2026-06-08). Fiat currency: the official currency of a jurisdiction, issued by it or by
its central bank or designated monetary authority, in physical coins or notes or in digital forms (bank reserves, central
bank digital currency, commercial bank money, electronic money products). -/
def isFiatCurrency (officialCurrencyOfJurisdiction issuedByJurisdictionOrItsCentralBank inPhysicalOrDigitalForm : Bool) : Bool :=
  officialCurrencyOfJurisdiction && issuedByJurisdictionOrItsCentralBank && inPhysicalOrDigitalForm

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 14 (vigor 2026-06-08). Central bank digital currency: digital fiat currency issued by a central
bank or other monetary authority. -/
def isCentralBankDigitalCurrency (isDigitalFiat issuedByCentralBankOrMonetaryAuthority : Bool) : Bool :=
  isDigitalFiat && issuedByCentralBankOrMonetaryAuthority

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 16 (vigor 2026-06-08). Reportable cryptoasset: a cryptoasset (n.º 15, point 5) of art. 3.º n.º 1
of Regulation (EU) 2023/1114, an input) that is not a central bank digital currency, not electronic money and not one
that the reporting crypto-asset service provider has adequately determined cannot be used for payment or investment. -/
def isReportableCryptoasset (isCryptoasset isCBDC isEMoney determinedNotUsableForPaymentOrInvestment : Bool) : Bool :=
  isCryptoasset && !isCBDC && !isEMoney && !determinedNotUsableForPaymentOrInvestment

/-- What one leg of an exchange is. -/
inductive Leg
  | reportableCrypto
  | fiat
  | other
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 4-A n.º 17 (vigor 2026-06-08). Exchange transaction: an exchange a) between reportable cryptoassets and
fiat currencies, or b) between one or more forms of reportable cryptoassets. -/
def isExchangeTransaction (a b : Leg) : Bool :=
  (a == .reportableCrypto && b == .fiat) || (a == .fiat && b == .reportableCrypto)
    || (a == .reportableCrypto && b == .reportableCrypto)

end Art4A

/-! ## Art. 4.º-B: non-reporting financial institutions -/

namespace Art4B

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 3 (vigor 2026-06-08). Whether income inures to individuals: (b) it does when it results from using
a public entity to conduct a commercial activity such as commercial banking, providing financial services to individuals; (a) it
does not when the individuals are beneficiaries of a public programme carried out for the common welfare or related to
public administration; otherwise `otherwise` (the facts of the case). -/
def incomeInuresToIndividuals (resultsFromCommercialActivityServingIndividuals publicProgrammeForCommonWelfare
    otherwise : Bool) : Bool :=
  if resultsFromCommercialActivityServingIndividuals then true
  else if publicProgrammeForCommonWelfare then false
  else otherwise

/-- Facts for "Entidade pública" (n.º 2). -/
structure PublicEntityFacts where
  /-- The government of a Member State or other jurisdiction, or a political subdivision (state, autonomous region,
  province, district, municipality). -/
  isGovernmentOrPoliticalSubdivision : Bool
  /-- An agency or instrument wholly owned by a Member State or jurisdiction or by one or more public entities. -/
  isAgencyWhollyOwnedByPublicEntities : Bool
  /-- a) A governing authority ("parte integrante"). -/
  isGoverningAuthority : Bool
  /-- a) Its net income is credited to its own account or other accounts of the State or jurisdiction. -/
  integralNetIncomeCreditedToStateAccounts : Bool
  /-- a) Income inures to individuals (n.º 3 applied). -/
  integralIncomeInuresToIndividuals : Bool
  /-- a) The person is a member of the government, an official or an administrator acting in a private or personal capacity. -/
  actsInPrivateCapacity : Bool
  /-- b) Formally distinct from the State or jurisdiction. -/
  isFormallyDistinct : Bool
  /-- b) Wholly owned and controlled by one or more public entities, directly or through controlled entities. -/
  whollyOwnedAndControlledByPublicEntities : Bool
  /-- b) Net income credited to its own account or the accounts of public entities. -/
  controlledNetIncomeCreditedToPublicEntities : Bool
  /-- b) Income inures to individuals (n.º 3 applied). -/
  controlledIncomeInuresToIndividuals : Bool
  /-- b) On dissolution its assets revert to one or more public entities. -/
  assetsRevertToPublicEntitiesOnDissolution : Bool

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 2 a) (vigor 2026-06-08). Integral part of a State: a governing authority whose net income is credited
to State accounts, none of which inures to individuals, and not a person acting in a private or personal capacity. -/
def isIntegralPart (f : PublicEntityFacts) : Bool :=
  f.isGoverningAuthority && f.integralNetIncomeCreditedToStateAccounts && !f.integralIncomeInuresToIndividuals
    && !f.actsInPrivateCapacity

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 2 b) (vigor 2026-06-08). Controlled entity: formally distinct, wholly owned and controlled by public
entities, net income credited to its own or public entities' accounts with none inuring to individuals, and assets
reverting to public entities on dissolution. -/
def isControlledEntity (f : PublicEntityFacts) : Bool :=
  f.isFormallyDistinct && f.whollyOwnedAndControlledByPublicEntities && f.controlledNetIncomeCreditedToPublicEntities
    && !f.controlledIncomeInuresToIndividuals && f.assetsRevertToPublicEntitiesOnDissolution

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 2 (vigor 2026-06-08). Public entity: the government or a political subdivision, an agency wholly
owned by public entities, or (extension) an integral part or a controlled entity. -/
def isPublicEntity (f : PublicEntityFacts) : Bool :=
  f.isGovernmentOrPoliticalSubdivision || f.isAgencyWhollyOwnedByPublicEntities || isIntegralPart f || isControlledEntity f

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 4 (vigor 2026-06-08). International organisation: an
intergovernmental or supranational organisation of governments with a headquarters agreement, or an
agency wholly owned by such an organisation; no income may inure to individuals. -/
def isInternationalOrganisation (orgOfGovernments headquartersAgreement incomeToNaturalPersons
    agencyOfSuchOrg : Bool) : Bool :=
  (orgOfGovernments && headquartersAgreement || agencyOfSuchOrg) && !incomeToNaturalPersons

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 5 (vigor 2026-06-08). Central bank: an institution that by law or government decision is the
principal authority, distinct from the government of the Member State, issuing instruments intended to circulate as
currency; it may include an independent instrument whether or not wholly or partly State-owned. -/
def isCentralBank (principalAuthorityByLawOrDecision distinctFromGovernment issuesCirculatingInstruments
    independentInstrument : Bool) : Bool :=
  (principalAuthorityByLawOrDecision && distinctFromGovernment && issuesCirculatingInstruments) || independentInstrument

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 1 a) (vigor 2026-06-08). Non-reporting by being a public entity, international organisation or
central bank, except for i) a payment arising from an obligation held in connection with a commercial financial activity of
a specified insurer, custodial or depository institution, and ii) the activity of holding central-bank digital currency
for account holders that are not financial institutions, public entities, international organisations or central banks. -/
def isNonReportingPublicBody (isPublicEntityOrIntlOrgOrCentralBank : Bool)
    (matterIsCommercialFinancialPayment matterIsCBDCForOrdinaryAccountHolders : Bool) : Bool :=
  isPublicEntityOrIntlOrgOrCentralBank && !matterIsCommercialFinancialPayment && !matterIsCBDCForOrdinaryAccountHolders

/-- Facts for the wide-participation pension fund (n.º 7 a)). -/
structure WidePensionFundFacts where
  /-- Set up to provide retirement, disability or death benefits to (or designated by) employees of one or more employers
  for services rendered. -/
  isEmployeeBenefitFund : Bool
  /-- Largest share of the fund's assets of one single beneficiary, in milli-percent. -/
  largestBeneficiaryShareMilliPercent : Rate
  isSubjectToPublicRegulation : Bool
  reportsToTaxAuthorities : Bool
  /-- i) Tax exempt, deferred or reduced rate because of its status as a retirement or pension plan. -/
  taxFavoured : Bool
  /-- ii) Share of total contributions received from funding employers (milli-percent), excluding transfers from other
  qualified funds or excluded accounts. -/
  employerContributionShareMilliPercent : Rate
  /-- iii) Distributions only on retirement, disability or death events, with penalties for earlier ones (transfers aside). -/
  distributionsOnlyOnEventsWithPenalties : Bool
  /-- iv) Employee contributions limited by reference to earned income. -/
  contributionsLimitedByEarnedIncome : Bool
  /-- iv) Annual (aggregated) contributions, in whole USD. -/
  annualContributionUsd : Nat

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 7 a) (vigor 2026-06-08). Wide-participation pension fund: no single beneficiary with more than 5 % of the
assets, publicly regulated, reporting to the tax authorities, and at least one of i) tax favoured, ii) at least 50 % of
contributions from employers, iii) distributions only on events, iv) contributions limited by earned income or not above USD 50 000
a year. -/
def isWideParticipationPensionFund (f : WidePensionFundFacts) : Bool :=
  f.isEmployeeBenefitFund && decide (f.largestBeneficiaryShareMilliPercent ≤ 5000) && f.isSubjectToPublicRegulation
    && f.reportsToTaxAuthorities
    && (f.taxFavoured || decide (f.employerContributionShareMilliPercent ≥ 50000)
        || f.distributionsOnlyOnEventsWithPenalties
        || f.contributionsLimitedByEarnedIncome || decide (f.annualContributionUsd ≤ 50000))

/-- Facts for the limited-participation pension fund (n.º 7 b)). -/
structure LimitedPensionFundFacts where
  isEmployeeBenefitFund : Bool
  participants : Nat
  /-- ii) Funded by one or more employers that are neither investment entities nor passive ENFs. -/
  fundedByEmployersNotInvestmentOrPassive : Bool
  /-- iii) Contributions of employees and employers limited by earned income and remuneration respectively. -/
  contributionsLimitedByIncomeAndRemuneration : Bool
  /-- iv) Share of the fund's assets to which non-resident participants are entitled, in milli-percent. -/
  nonResidentShareMilliPercent : Rate
  /-- v) Constituted and operating under national law, supervised, and obliged to report to the Autoridade Tributária. -/
  nationalLawSupervisedAndReports : Bool

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 7 b) (vigor 2026-06-08). Limited-participation pension fund: fewer than 50 participants; funded by employers that
are not investment entities or passive ENFs; contributions limited by income / remuneration; non-resident participants not entitled
to more than 20 % of the assets; constituted under national law, supervised and reporting to the AT. -/
def isLimitedParticipationPensionFund (f : LimitedPensionFundFacts) : Bool :=
  f.isEmployeeBenefitFund && decide (f.participants < 50) && f.fundedByEmployersNotInvestmentOrPassive
    && f.contributionsLimitedByIncomeAndRemuneration && decide (f.nonResidentShareMilliPercent ≤ 20000)
    && f.nationalLawSupervisedAndReports

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 7 c) (vigor 2026-06-08). Pension fund of a public entity, international organisation or central
bank: set up by one of them to provide retirement, disability or death benefits to beneficiaries who are or were its employees (or
persons they designate), or to non-employees if the benefits are for personal services rendered to it. -/
def isPublicBodyPensionFund (setUpByPublicEntityIntlOrgOrCentralBank beneficiariesAreOrWereEmployeesOrDesignated
    nonEmployeeBeneficiariesForPersonalServices : Bool) : Bool :=
  setUpByPublicEntityIntlOrgOrCentralBank && (beneficiariesAreOrWereEmployeesOrDesignated || nonEmployeeBeneficiariesForPersonalServices)

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 7 d) (vigor 2026-06-08). Qualified credit card issuer: a financial institution only because as a card
issuer it accepts deposits exclusively when a customer pays more than the balance due and the excess is not immediately returned,
provided that from 1 January 2016 at the latest (`policiesInPlaceSince`) it has policies either i) preventing customer
overpayments above USD 50 000 or ii) ensuring that any overpayment above that amount is refunded within 60 days. -/
def isQualifiedCreditCardIssuer (onlyBecauseOfOverpaymentDeposits : Bool) (policiesInPlaceSince : Date)
    (policyPreventsOverpaymentAbove50k policyRefundsExcessWithin60Days : Bool) : Bool :=
  onlyBecauseOfOverpaymentDeposits && decide (policiesInPlaceSince ≤ ⟨2016, 1, 1⟩)
    && (policyPreventsOverpaymentAbove50k || policyRefundsExcessWithin60Days)

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 9 (vigor 2026-06-08). The bearer-share condition: no physical bearer shares issued after 31 December
2015, shares withdrawn on redemption, full due diligence and reporting on presentation, and policies ensuring redemption or
immobilisation as soon as possible and in any case before 1 January 2018. -/
def bearerSharesConditions (lastPhysicalBearerIssue : Option Date) (withdrawsOnRedemption appliesDueDiligenceAndReports : Bool)
    (hasPolicyToRedeemOrImmobilise : Bool) (policyDeadline : Date) : Bool :=
  (lastPhysicalBearerIssue.all fun d => decide (d ≤ ⟨2015, 12, 31⟩)) && withdrawsOnRedemption
    && appliesDueDiligenceAndReports && hasPolicyToRedeemOrImmobilise && decide (policyDeadline < ⟨2018, 1, 1⟩)

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 8 (vigor 2026-06-08). Exempt collective investment vehicle: an investment entity regulated as such,
all of whose interests are held by (or through) persons or entities that are not reportable persons, unless it qualifies as an ENF
with controlling persons who are reportable persons; having issued physical bearer shares does not by itself defeat this (n.º 9) if
`bearerSharesConditions` holds. -/
def isExemptCollectiveInvestmentVehicle (regulatedInvestmentEntity holdingsAllNonReportable
    isNFEWithReportableControllers hasIssuedPhysicalBearerShares bearerConditionsMet : Bool) : Bool :=
  regulatedInvestmentEntity && holdingsAllNonReportable && !isNFEWithReportableControllers
    && (!hasIssuedPhysicalBearerShares || bearerConditionsMet)

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 1 e) (vigor 2026-06-08). Trust as non-reporting: the trustee is a reporting financial institution and
reports all the information required by art. 1.º of the annex for all reportable accounts of the trust. -/
def isNonReportingTrust (isTrust trusteeIsReportingFI trusteeReportsAllReportableAccounts : Bool) : Bool :=
  isTrust && trusteeIsReportingFI && trusteeReportsAllReportableAccounts

/-- The entities of art. 4.º-B n.º 6 that are "qualificáveis" as non-reporting. -/
inductive NationalEntity
  /-- a) The Portuguese State, the autonomous regions and local authorities, or any institution or body wholly owned by them. -/
  | stateRegionsLocalAuthoritiesOrWhollyOwned
  /-- b) Social security and welfare institutions and the capitalisation funds they manage. -/
  | socialSecurityAndCapitalisationFunds
  /-- c) Banco de Portugal. -/
  | bancoDePortugal
  /-- d) Fundo de Garantia de Depósitos, Fundo de Garantia do Crédito Agrícola Mútuo, Fundo de Resolução. -/
  | depositGuaranteeAndResolutionFunds
  /-- e) Sistema de Indemnização aos Investidores. -/
  | investorCompensationScheme
  /-- f) Fundo de Acidentes de Trabalho and Fundo de Garantia Automóvel. -/
  | workAccidentAndMotorGuaranteeFunds
  /-- g) IGCP, E. P. E. -/
  | igcp
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 6 (vigor 2026-06-08). The listed national entities are qualifiable as non-reporting for the purposes of n.º 1 a);
for the first group financial institutions are excluded. -/
def isListedNationalEntity (e : NationalEntity) (isFinancialInstitution : Bool) : Bool :=
  match e with
  | .stateRegionsLocalAuthoritiesOrWhollyOwned => !isFinancialInstitution
  | _ => true

/-- Source: DL 61/2013 [decreto] art. 4-B n.º 1 (vigor 2026-06-08). A financial institution is non-reporting if it is (a) a public body (n.º 1 a)),
(b) a pension fund or qualified credit card issuer, (c) another low-risk entity on the art. 4-F list whose status does not undermine the
objectives of the decree-law, (d) an exempt collective investment vehicle, or (e) a trust whose trustee is a reporting financial institution
that reports all. -/
def isNonReportingFI (isFinancialInstitution publicBody pensionFundOrCardIssuer onArt4FListAndNotUndermining
    exemptCIV nonReportingTrust : Bool) : Bool :=
  isFinancialInstitution && (publicBody || pensionFundOrCardIssuer || onArt4FListAndNotUndermining || exemptCIV || nonReportingTrust)

end Art4B

/-! ## Art. 4.º-E: excluded accounts -/

namespace Art4E

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 a) (vigor 2026-06-08). Retirement or pension account: regulated as a personal retirement account or part of a
registered or regulated plan; tax favoured; annual reporting to the AT; withdrawals only at retirement age, disability or death with penalties
for earlier withdrawals; and annual contributions limited to at most USD 50 000, or a lifetime cap of at most USD 1 000 000 (`none` = no limit). -/
def isRetirementAccount (regulatedPersonalRetirementOrRegisteredPlan taxFavoured reportsAnnuallyToAT
    withdrawalsOnlyOnEventsWithPenalties : Bool) (annualContributionLimitUsd lifetimeContributionLimitUsd : Option Nat) : Bool :=
  regulatedPersonalRetirementOrRegisteredPlan && taxFavoured && reportsAnnuallyToAT && withdrawalsOnlyOnEventsWithPenalties
    && (annualContributionLimitUsd.any (fun x => decide (x ≤ 50000))
        || lifetimeContributionLimitUsd.any (fun x => decide (x ≤ 1000000)))

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 b) (vigor 2026-06-08). Investment or savings account for purposes other than retirement: i) regulated as such an
investment vehicle and regularly traded on a regulated securities market, or regulated as a savings vehicle; ii) tax favoured; iii) withdrawals only on
criteria linked to the account's purpose, with penalties for earlier ones; iv) annual contributions limited to at most USD 50 000. -/
def isNonRetirementSavingsAccount (regulatedAsInvestmentVehicleAndTradedOrSavingsVehicle taxFavoured
    withdrawalsOnPurposeCriteriaWithPenalties : Bool) (annualContributionLimitUsd : Option Nat) : Bool :=
  regulatedAsInvestmentVehicleAndTradedOrSavingsVehicle && taxFavoured && withdrawalsOnPurposeCriteriaWithPenalties
    && annualContributionLimitUsd.any (fun x => decide (x ≤ 50000))

/-- Facts for the term life insurance contract of n.º 1 c). -/
structure TermLifeFacts where
  /-- Age of the insured, in months, when coverage ends. -/
  insuredAgeAtEndOfCoverageMonths : Nat
  /-- Periodic premiums in order of payment. -/
  premiums : List Nat
  /-- Dates on which the periodic premiums fall due, in order. -/
  premiumDates : List Date
  /-- The earlier of the end of the contract and the day the insured turns 90. -/
  premiumPeriodEnd : Date
  /-- ii) There is a contract value that anyone can access (by withdrawal, loan or otherwise) without terminating the contract. -/
  hasAccessibleContractValue : Bool
  /-- iii) Amount payable (other than death benefit) on cancellation or termination, in cents. -/
  amountPayableOnTermination : Cents
  /-- iii) Accumulated premiums paid, in cents. -/
  accumulatedPremiumsPaid : Cents
  /-- iii) Mortality, illness and cost charges for the period(s) of the contract, whether or not applied, in cents. -/
  chargesForMortalityIllnessAndCosts : Cents
  /-- iii) Amounts paid before cancellation or termination, in cents. -/
  amountsPaidBefore : Cents
  /-- iv) The contract is held by an assignee for consideration. -/
  heldByAssigneeForConsideration : Bool

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 c) i) (vigor 2026-06-08). Premiums at least annual:
each next date, and at last the end of the period, is at most twelve months after the one before. -/
def premiumsAtLeastAnnual (dates : List Date) (periodEnd : Date) : Bool :=
  (dates.zip (dates.drop 1 ++ [periodEnd])).all fun p => decide (p.2 ≤ addMonths p.1 12)

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 c) (vigor 2026-06-08). Term life insurance: coverage ends before the insured reaches 90; i) premiums do not decrease and are
at least annual; ii) no accessible contract value; iii) payable amount on termination does not exceed accumulated premiums less mortality, illness and cost
charges and less amounts already paid; iv) not held by an assignee for consideration. -/
def isExcludedTermLife (f : TermLifeFacts) : Bool :=
  decide (f.insuredAgeAtEndOfCoverageMonths < 90 * 12)
    && decide (f.premiums.Pairwise (· ≤ ·))
    && premiumsAtLeastAnnual f.premiumDates f.premiumPeriodEnd
    && !f.hasAccessibleContractValue
    && decide (f.amountPayableOnTermination ≤ f.accumulatedPremiumsPaid - f.chargesForMortalityIllnessAndCosts - f.amountsPaidBefore)
    && !f.heldByAssigneeForConsideration

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 d) (vigor 2026-06-08). Estate account: held solely by an estate whose documentation includes a copy of the will or death
certificate of the deceased. -/
def isEstateAccount (heldSolelyByEstate documentationIncludesWillOrDeathCertificate : Bool) : Bool :=
  heldSolelyByEstate && documentationIncludesWillOrDeathCertificate

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 2 (vigor 2026-06-08). Requirements for an account opened in connection with a sale, exchange or lease of property: a) funded only by a down payment, deposit
or similar, or a financial asset deposited on the sale, exchange or lease; b) opened and used only to secure the buyer's payment obligation, the seller's contingent liability or the
lessor's/lessee's damages; c) assets and income paid out for the benefit of the parties at sale, exchange, transfer or end of lease; d) not a margin or similar account; e) not
associated with an account of n.º 1 f). -/
def meetsSaleLeaseAccountRequirements (fundedOnlyByDepositOrSimilar usedOnlyToSecureObligation assetsPaidOutAtCompletion
    isMarginOrSimilar associatedWithEMoneyAccount : Bool) : Bool :=
  fundedOnlyByDepositOrSimilar && usedOnlyToSecureObligation && assetsPaidOutAtCompletion && !isMarginOrSimilar
    && !associatedWithEMoneyAccount

/-- Facts for the capital-formation account of n.º 1 e) v). -/
structure CapitalAccountFacts where
  /-- 1) Used only to deposit capital for the formation or increase of capital of a company, as required by law. -/
  usedOnlyForCapitalDeposit : Bool
  /-- 2) Amounts blocked until the reporting financial institution obtains independent confirmation of the formation or increase. -/
  blockedUntilIndependentConfirmation : Bool
  /-- 3) Closed, or converted into an account in the company's name, after the formation or increase. -/
  closedOrConvertedAfterwards : Bool
  /-- 4) Refunds of a failed formation or increase, net of fees, are paid only to the persons who contributed. -/
  refundsPaidOnlyToContributors : Bool
  /-- 5) The day the account was set up. -/
  openedOn : Date

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 e) v) (vigor 2026-06-08). Capital-formation account:
requirements 1) to 5); the last fails once the twelve months from opening ended before `hoje`. -/
def isCapitalFormationAccount (f : CapitalAccountFacts) (hoje : Date) : Bool :=
  f.usedOnlyForCapitalDeposit && f.blockedUntilIndependentConfirmation && f.closedOrConvertedAfterwards
    && f.refundsPaidOnlyToContributors && decide (hoje ≤ addMonths f.openedOn 12)

/-- The occasions of art. 4.º-E n.º 1 e) i) to v). -/
inductive Occasion
  /-- i) A court order or judgment. -/
  | courtOrderOrJudgment
  /-- ii) Sale, exchange or lease of real or personal property. -/
  | saleExchangeOrLease
  /-- iii) The lender's obligation to set aside part of a payment solely to pay taxes or insurance on real property later. -/
  | loanEscrowForTaxesOrInsurance
  /-- iv) A financial institution's obligation solely to facilitate payment of taxes later. -/
  | escrowForTaxesOnly
  /-- v) Formation or increase of a company's capital. -/
  | capitalFormation
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 e) (vigor 2026-06-08). Account opened in connection with an occasion: i), iii) and iv) require nothing more; ii) requires the n.º 2 requirements
(`meetsSaleLeaseAccountRequirements`); v) requires the capital-formation requirements. -/
def isOccasionAccount (o : Occasion) (saleLeaseRequirementsMet capitalRequirementsMet : Bool) : Bool :=
  match o with
  | .courtOrderOrJudgment => true
  | .saleExchangeOrLease => saleLeaseRequirementsMet
  | .loanEscrowForTaxesOrInsurance => true
  | .escrowForTaxesOnly => true
  | .capitalFormation => capitalRequirementsMet

/-- Sum of the end-of-day balances (whole USD) over the 90 days ending on day `d` (day numbers in a continuous epoch, `d ≥ 89`). -/
def sum90 (balance : Nat → Nat) (d : Nat) : Nat :=
  (List.range 90).foldl (fun acc i => acc + balance (d + i - 89)) 0

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 f) (vigor 2026-06-08). Deposit account representing all electronic money held for a customer: the 90-day moving average of the end-of-day
balance never exceeded USD 10 000 on any day of the calendar year (days `firstDay` to `lastDay`). -/
def isEMoneyDepositAccount (balance : Nat → Nat) (firstDay lastDay : Nat) : Bool :=
  (List.range (lastDay + 1 - firstDay)).all fun k => decide (sum90 balance (firstDay + k) ≤ 90 * 10000)

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 g) (vigor 2026-06-08). Any other low-risk account substantially identical to those above and included in the art. 4-F list, provided its status does not
undermine the objectives of the decree-law. -/
def isOtherListedExcludedAccount (lowRisk substantiallyIdentical onArt4FList notUndermining : Bool) : Bool :=
  lowRisk && substantiallyIdentical && onArt4FList && notUndermining

/-- Source: DL 61/2013 [decreto] art. 4-E n.º 1 (vigor 2026-06-08). An account is excluded if it is one of the kinds a) to g). -/
def isExcludedAccount (a b c d e f g : Bool) : Bool := a || b || c || d || e || f || g

end Art4E

/-! ## Part 2 of art. 4.º-G: reportable accounts and persons -/

namespace Art4G

/-- Facts for "Pessoa sujeita a comunicação" (n.º 2-3). -/
structure PersonFacts where
  /-- n.º 3: a natural person or entity resident in another Member State under that State's tax law. -/
  residentInOtherMemberState : Bool
  /-- n.º 3: the estate of a deceased person who was resident in another Member State. -/
  isEstateOfResidentOfOtherMemberState : Bool
  /-- a) Securities regularly traded on one or more regulated securities markets. -/
  securitiesRegularlyTraded : Bool
  /-- b) Related entity of an entity described in a). -/
  relatedEntityOfTraded : Bool
  isPublicEntity : Bool
  isInternationalOrganisation : Bool
  isCentralBank : Bool
  isFinancialInstitution : Bool

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 3 (vigor 2026-06-08). Person of a Member State: a natural person or entity resident in another Member State under that State's tax law, or the estate of a deceased
person who was resident in another Member State. -/
def isPersonOfMemberState (p : PersonFacts) : Bool :=
  p.residentInOtherMemberState || p.isEstateOfResidentOfOtherMemberState

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 2 (vigor 2026-06-08). Reportable person: a person of a Member State that is not a) a listed entity, b) its related entity, c) a public
entity, d) an international organisation, e) a central bank or f) a financial institution. -/
def isReportablePerson (p : PersonFacts) : Bool :=
  isPersonOfMemberState p && !p.securitiesRegularlyTraded && !p.relatedEntityOfTraded && !p.isPublicEntity
    && !p.isInternationalOrganisation && !p.isCentralBank && !p.isFinancialInstitution

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 4 (vigor 2026-06-08). Residence of an entity such as a partnership, limited liability company or similar legal arrangement without tax residence: the
jurisdiction of its effective management, where the principal commercial and management decisions needed to carry on the business as a whole are taken. -/
def residenceOfEntity {J : Type} (taxResidence : Option J) (effectiveManagement : J) : J :=
  taxResidence.getD effectiveManagement

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 5 (vigor 2026-06-08). Equated to a similar legal arrangement: any legal person or entity without legal personality that is not taxable in Portugal because of the
tax transparency regime, except trusts that are passive ENFs. -/
def isEquatedToSimilarLegalArrangement (notTaxableInPortugalByTransparency isTrust isPassiveNFE : Bool) : Bool :=
  notTaxableInPortugalByTransparency && !(isTrust && isPassiveNFE)

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 6 (vigor 2026-06-08). Participating jurisdiction: a) any other Member State; b) a jurisdiction with which Portugal has an agreement to supply the
information of art. 1.º of the annex and that is on the list approved by portaria and notified as stated; c) a jurisdiction with which the Union has such an agreement and that is on the list published by
the European Commission. -/
def isParticipatingJurisdiction (otherMemberState onPortariaListWithPortugueseAgreement onCommissionListWithUnionAgreement : Bool) : Bool :=
  otherMemberState || onPortariaListWithPortugueseAgreement || onCommissionListWithUnionAgreement

/-- The kinds of entity for n.º 7. -/
inductive EntityKind
  | trust
  /-- Foundations, collective interest centres without legal personality or other arrangement that is not a trust. -/
  | foundationOrSimilarNotTrust
  | otherEntity
  deriving DecidableEq, Repr

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 7 (vigor 2026-06-08). Controlling persons: natural persons who exercise control over an entity, interpreted compatibly with the FATF Recommendations
(February 2012). For a trust: the settlor(s), trustee(s), protector(s), beneficiary(ies) or classes of beneficiaries and any other natural person with ultimate effective control; for foundations and
other arrangements that are not trusts, persons in equivalent or similar positions. -/
def isControllingPerson (kind : EntityKind) (isNaturalPerson : Bool) (holdsTrustRoleOrUltimateControl
    holdsEquivalentRole exercisesControlPerFATF : Bool) : Bool :=
  isNaturalPerson &&
    match kind with
    | .trust => holdsTrustRoleOrUltimateControl
    | .foundationOrSimilarNotTrust => holdsEquivalentRole
    | .otherEntity => exercisesControlPerFATF

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 8 (vigor 2026-06-08). ENF: any entity that is not a financial institution. -/
def isNFE (isFinancialInstitution : Bool) : Bool := !isFinancialInstitution

/-- Source: DL 61/2013 [decreto] art. 4-G n.º 1 (vigor 2026-06-08). Reportable account: a financial account maintained by a reporting financial institution in national territory, held by one or more reportable persons or by a passive ENF
with one or more controlling persons who are reportable persons, and identified as such under the due diligence procedures of the annex. -/
def isReportableAccount (isFinancialAccount maintainedByReportingFIInPortugal heldByReportablePerson heldByPassiveNFE
    hasControllingPersonWhoIsReportable identifiedByDueDiligence : Bool) : Bool :=
  isFinancialAccount && maintainedByReportingFIInPortugal
    && (heldByReportablePerson || (heldByPassiveNFE && hasControllingPersonWhoIsReportable)) && identifiedByDueDiligence

end Art4G

/-! ## Theorems -/

/-- FINDING (see header): an entity whose only deposit-like activity is holding electronic money for clients is a depository institution under
art. 4.º-A n.º 1 b) but not under n.º 2 b), so the two definitions of the same term disagree; everything that satisfies n.º 2 b) satisfies n.º 1 b). -/
theorem depositoryN2b_implies_N1b (ci au : Bool) (em cb : Bool) :
    Art4A.isDepositoryN2b ci au = true → Art4A.isDepositoryN1b ci au em cb = true := by
  cases ci <;> cases au <;> simp [Art4A.isDepositoryN2b, Art4A.isDepositoryN1b]

theorem depositoryN1b_not_N2b :
    Art4A.isDepositoryN1b false false true false = true ∧ Art4A.isDepositoryN2b false false = false := by
  decide

/-- The relevant period is never longer than three years. -/
theorem periodMonths_le_36 (n : Nat) : periodMonths n ≤ 36 := by
  unfold periodMonths; omega

/-- The 50 % test of art. 4.º-A n.º 4 ("iguais ou superiores") and the passive-income test of art. 4.º-G n.º 10 a) ("menos de") are exact
complements, so an entity with income exactly 50 % passive/investment is on the investment side and cannot be an active ENF by criterion a)'s income limb. -/
theorem thresholds_complementary (passive gross : Int) :
    incomeShareAtLeast passive gross 50 = !decide (passive * 100 < 50 * gross) := by
  unfold incomeShareAtLeast
  have e : ((50 : Nat) : Int) = 50 := rfl
  rw [e]
  by_cases h : passive * 100 < 50 * gross
  · have : ¬ (passive * 100 ≥ 50 * gross) := by omega
    simp [h, this]
  · have : passive * 100 ≥ 50 * gross := by omega
    simp [h, this]

/-- With zero gross income the "iguais ou superiores" test is met, whatever the numerator is (literal reading). -/
theorem zero_gross_income_meets_at_least_test (pct : Nat) : incomeShareAtLeast 0 0 pct = true := by
  simp [incomeShareAtLeast]

/-- Funds held more than 60 days are never "created solely to facilitate the transfer" (n.º 12): a product meeting a) to e) is electronic money. -/
theorem eMoney_when_held_over_60 (f : Art4A.EMoneyFacts) (n : Nat) (h : n > 60)
    (a : f.digitalRepresentationOfSingleFiat = true) (b : f.issuedOnReceiptOfFundsForPayments = true)
    (c : f.claimOnIssuerInSameCurrency = true) (d : f.acceptedByPersonOtherThanIssuer = true)
    (e : f.redeemableAtParOnRequest = true) : Art4A.isElectronicMoney f n = true := by
  simp [Art4A.isElectronicMoney, Art4A.notSolelyForTransfer, a, b, c, d, e, h]

/-- At exactly 60 days a product created solely to facilitate a transfer is not electronic money ("superior a 60 dias"). -/
theorem not_eMoney_at_60_days (f : Art4A.EMoneyFacts) (s : f.createdSolelyToFacilitateTransfer = true) :
    Art4A.isElectronicMoney f 60 = false := by
  simp [Art4A.isElectronicMoney, Art4A.notSolelyForTransfer, s]

/-- Instructions received after the funds shorten the counted holding time: the n.º 12 clock starts at the instructions when there are any. -/
theorem heldDays_with_later_instructions (i r e : Nat) (h : r ≤ i) :
    Art4A.heldDays (some i) r e ≤ Art4A.heldDays none r e := by
  simp [Art4A.heldDays]; omega

/-- A reportable cryptoasset is never central bank digital currency or electronic money. -/
theorem reportable_crypto_not_cbdc_not_emoney (c cb em d : Bool) (h : Art4A.isReportableCryptoasset c cb em d = true) :
    cb = false ∧ em = false := by
  cases cb <;> cases em <;> simp_all [Art4A.isReportableCryptoasset]

/-- The definition of exchange transaction is symmetric and excludes a fiat-for-fiat exchange. -/
theorem exchange_symmetric (a b : Art4A.Leg) : Art4A.isExchangeTransaction a b = Art4A.isExchangeTransaction b a := by
  cases a <;> cases b <;> decide

theorem fiat_for_fiat_is_not_exchange : Art4A.isExchangeTransaction .fiat .fiat = false := by decide

/-- Art. 4.º-B n.º 7 d): policies put in place on 2 January 2016 are one day too late; on 1 January 2016 they are in time. -/
theorem cardIssuer_cliff :
    Art4B.isQualifiedCreditCardIssuer true ⟨2016, 1, 1⟩ true false = true
    ∧ Art4B.isQualifiedCreditCardIssuer true ⟨2016, 1, 2⟩ true false = false := by
  decide

/-- Art. 4.º-B n.º 9: the immobilisation deadline is "antes de 1 de janeiro de 2018": 31 December 2017 meets it, 1 January 2018 does not. -/
theorem bearer_deadline_cliff :
    Art4B.bearerSharesConditions none true true true ⟨2017, 12, 31⟩ = true
    ∧ Art4B.bearerSharesConditions none true true true ⟨2018, 1, 1⟩ = false := by
  decide

/-- Art. 4.º-B n.º 3: when both facts hold, income resulting from commercial banking-like activity counts as inuring to individuals. -/
theorem commercial_activity_prevails (p o : Bool) : Art4B.incomeInuresToIndividuals true p o = true := by
  simp [Art4B.incomeInuresToIndividuals]

/-- Art. 4.º-B n.º 7 a): exactly 5 % passes the single-beneficiary limit, 5,001 % does not (the other requirements being met). -/
theorem widePensionFund_5pct_cliff :
    let base : Art4B.WidePensionFundFacts :=
      { isEmployeeBenefitFund := true, largestBeneficiaryShareMilliPercent := 5000, isSubjectToPublicRegulation := true,
        reportsToTaxAuthorities := true, taxFavoured := true, employerContributionShareMilliPercent := 0,
        distributionsOnlyOnEventsWithPenalties := false, contributionsLimitedByEarnedIncome := false,
        annualContributionUsd := 0 }
    Art4B.isWideParticipationPensionFund base = true
    ∧ Art4B.isWideParticipationPensionFund { base with largestBeneficiaryShareMilliPercent := 5001 } = false := by
  decide

/-- Art. 4.º-E n.º 1 f): a constant end-of-day balance of USD 10 000 qualifies for a whole year, USD 10 001 does not (any 90-day window). -/
theorem eMoneyAccount_10000_cliff :
    Art4E.isEMoneyDepositAccount (fun _ => 10000) 100 464 = true
    ∧ Art4E.isEMoneyDepositAccount (fun _ => 10001) 100 464 = false := by
  decide +kernel

/-- Art. 4.º-E n.º 1 a) v): a lifetime cap above USD 1 000 000 does not rescue an annual limit above USD 50 000. -/
theorem retirement_limits_cliff :
    Art4E.isRetirementAccount true true true true (some 50000) none = true
    ∧ Art4E.isRetirementAccount true true true true (some 50001) (some 1000000) = true
    ∧ Art4E.isRetirementAccount true true true true (some 50001) (some 1000001) = false
    ∧ Art4E.isRetirementAccount true true true true none none = false := by
  decide

/-- Art. 4.º-E n.º 1 c): a premium that falls (2nd premium lower than the 1st) defeats the exclusion; insured age 90 at the end of coverage is too late. -/
theorem termLife_conditions :
    let base : Art4E.TermLifeFacts :=
      { insuredAgeAtEndOfCoverageMonths := 89 * 12, premiums := [100, 100, 120],
        premiumDates := [⟨2025, 1, 10⟩, ⟨2026, 1, 10⟩, ⟨2027, 1, 10⟩],
        premiumPeriodEnd := ⟨2028, 1, 10⟩,
        hasAccessibleContractValue := false, amountPayableOnTermination := 0, accumulatedPremiumsPaid := 0,
        chargesForMortalityIllnessAndCosts := 0, amountsPaidBefore := 0, heldByAssigneeForConsideration := false }
    Art4E.isExcludedTermLife base = true
    ∧ Art4E.isExcludedTermLife { base with premiums := [100, 90] } = false
    ∧ Art4E.isExcludedTermLife { base with insuredAgeAtEndOfCoverageMonths := 90 * 12 } = false := by
  decide

/-- Art. 4.º-G n.º 10 a): a passive-income share of exactly 50 % is not "menos de 50 %", so the entity does not qualify as active under criterion a). -/
theorem activeNFE_a_exactly_half_fails (f : Art4G.ActiveNFEFacts) (h : f.passiveIncomePrevYear * 2 = f.grossIncomePrevYear) :
    Art4G.activeByIncomeAssets f = false := by
  unfold Art4G.activeByIncomeAssets
  have h' : (f.passiveIncomePrevYear : Int) * 2 = (f.grossIncomePrevYear : Int) := h
  have : ¬ ((f.passiveIncomePrevYear : Int) * 100 < 50 * (f.grossIncomePrevYear : Int)) := by
    have key : ∀ p g : Int, p * 2 = g → ¬ (p * 100 < 50 * g) := by
      intro p g hpg; omega
    exact key _ _ h'
  simp [this]

/-- Twelve months and ten days between two premiums is not annual, and neither is a last premium
that leaves more than twelve months of the period. -/
example : Art4E.premiumsAtLeastAnnual [⟨2025, 1, 10⟩, ⟨2026, 1, 20⟩] ⟨2027, 1, 20⟩ = false ∧
    Art4E.premiumsAtLeastAnnual [⟨2025, 1, 10⟩, ⟨2026, 1, 10⟩] ⟨2027, 1, 11⟩ = false := by
  decide

/-- Art. 4.º-E n.º 1 e) v) 5): for an account opened on 10 January 2025 the twelve months end on
10 January 2026. On 5 February 2026 only twelve whole months have passed, and it is too old. -/
example : [⟨2026, 1, 10⟩, ⟨2026, 1, 11⟩, ⟨2026, 2, 5⟩].map
    (Art4E.isCapitalFormationAccount ⟨true, true, true, true, ⟨2025, 1, 10⟩⟩)
      = [true, false, false] := by
  decide

/-- Art. 4.º-G n.º 11: a dealer with 60 000 € of dividends from its own
portfolio and 50 000 € of brokerage commissions, out of 110 000 €. The commissions are in no item,
so the passive income stays at 60 000 € and criterion a) of n.º 10 is not met. -/
example :
    let items : Art4G.PassiveIncomeItems :=
      ⟨6000000, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, true, 0⟩
    Art4G.passiveIncome items = 6000000 ∧
    decide (Art4G.passiveIncome items * 100 < 50 * 11000000) = false := by
  decide

/-- Art. 4.º-B n.º 4: a wholly owned agency of such an organisation needs no headquarters
agreement of its own; the organisation does. -/
example : Art4B.isInternationalOrganisation false false false true = true ∧
    Art4B.isInternationalOrganisation true false false false = false := by
  decide

end Law.Acts.DL_61_2013.P001
