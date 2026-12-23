import Law.Common
import Law.Prazos.Counting

/-!
# Portaria 198/98 (Regulamento da acção «Transformação e comercialização de produtos agrícolas e silvícolas»), part 7

## Articles formalized (all [anexo])
3 (eligibility of promoters and projects), 4 (aid rates), 5 n.ºs 2–4 (priority classification, aid cap),
7 (strategic projects), 9 n.ºs 4–6 (deadlines for opinions and replies), 11 (contract deadline, licensing,
three-year bar), 12 (obligations of beneficiaries: non-alienation, IRC filings, final report), 13 (execution periods),
16 (payment of aid), 17 (transitional regime).

## Modelling choices and readings
* Money is in **contos** (`Contos := Int`, 1 conto = 1 000 escudos), the unit of the text. Ratios and percentages are
  compared by cross-multiplication, so no rounding is introduced.
* Dates are `Law.Date`; day numbers are `Date.toDays`. Periods in years are `Law.Prazos.addMonths` (12 k months).
  Periods in *dias úteis* use `Law.Prazos.addC (C.biz)` for a calendar `C`. Periods in plain days are continuous
  day counts (start day excluded); the regulation does not say which counting regime applies, and the transfer of an end
  that falls on a closed day is not modelled.
* Everything the statute leaves to judgment (technical capacity, "adequados", viability, "relevante interesse") is a
  `Bool` input.
* 3 n.º 1 b): the autonomia financeira (AF) is equity / total assets; AF ≥ 0,2 is `5·equity ≥ assets`. For the
  promoters of b) ii) (no prior activity, or empresário em nome individual without organised accounts) the test of b) is
  read as replaced by own capital ≥ 20 % of the total cost. b) i) (more recent certified accounts) only changes which
  balance supplies the figures, so it is not a separate input.
* 3 n.º 2 c): the reduced minima apply when the project "respeite exclusivamente" to hygiene/normalisation (5 000) or to
  environmental standards (3 000); the sector exceptions (silvícolas, mel, postos de recepção afectos ao lagar) give
  5 000. When several apply, the lowest minimum is taken.
* 3 n.º 5: "exclusivamente ao cumprimento da legislação ambiental e à criação de bolsas sem transacções" is read as:
  every eligible fixed-asset cost falls in one of these two kinds.
* 3 n.º 8: the 60 dias úteis are counted back «a contar da data de apresentação da candidatura»,
  which is excluded: the study is too old if there are more than 60 from the day of its conclusion,
  which counts, to the eve of the application. Whether the 120 days of the strategic analysis are
  business or calendar days is the `strategic120Business` flag.
* 5 n.º 3: "sem prejuízo do disposto no artigo 7.º" is read as lifting the 650 000-contos cap for projects sent to the
  contractual regime of art. 7 n.º 1.
* 9 n.º 6: the suspension of the 30 dias úteis lasts the days the promoter actually takes, at most the 15 dias úteis
  of n.º 5.
* 12 e): "respectivamente" is read on both members: equipment 6 years from acquisition, installations 10 years from the
  end of the works. 12 g): the five filings are due on the first five 30 June on or after the signature of the
  contract.
* 16 n.º 6: "interrupção da contagem" is given both readings (`PayReading.interrupt`: a new 30 days from the reply;
  `PayReading.suspend`: the count pauses), see `pay_interrupt_vs_suspend`.

## Findings
* 11 n.º 4 (`bar_literal_never`, `bar_n1_applies`): «A não celebração do contrato no prazo previsto
  no número anterior» refers to n.º 3, which sets no time limit; the 90-day / 31-12-1999 limit is in
  n.º 1. Only the reference is wrong: the three-year bar applies to the period of n.º 1, the only
  one in the article, and 15 c) speaks of «a não celebração do contrato previsto no n.º 1 do artigo
  11.º por causa imputável ao promotor». `bar_literal_never` shows what the letter alone would give.
  The DB does not show how the slip arose: Portaria 1127/99, which amended art. 11, is not there.
  The rule is spent, since no contract could be made after 31-12-1999.

## Notes (not findings)
* `min_env_plus_hygiene_cliff`: a 4 000-contos purely environmental project meets 3 n.º 2 c), but adding 1 000 contos
  of hygiene works (each kind alone has a minimum ≤ 5 000) raises the minimum to 20 000, because neither "exclusivamente"
  exception applies any more.
* `ratio_iff`: the 3 n.º 2 i) ratio Ie/(Ie+C) ≥ 0,6 is the same as C ≤ (2/3)·Ie.
* `cap_binds_iff`, `cap_binds_below_strategic`: at the maximum rates of art. 4 (15 % + 50 %) the 650 000-contos cap of
  5 n.º 3 binds exactly above 1 000 000 contos of eligible cost, well below the 2 500 000-contos threshold of art. 7.
* `last20_iff`: under strict proportionality (16 n.º 4) the last instalment is ≥ 20 % of the community aid iff at
  most 80 % of the eligible investment was realised before the last claim; so n.º 4 implies a retention when more has
  been claimed earlier.
* `contract_cap_binds_iff`: the 31-12-1999 limit of 11 n.º 1 cuts the 90 days for every homologation after
  2 October 1999. Arts. 11 and 17 are spent (contracts after 1999, reformulations in 1998) but are formalized as rules.
* 16 n.º 2 b) (final investment below the approved one) is drafted as an exception to the 25 % threshold but is in
  substance a rule of adjustment of the national aid; encoded as such (`nationalAdjusted`).
* 16 n.º 8 b) refers to the environmental document of 3 n.º 2 g), which does list proof of compliance with
  environmental legislation: consistent.

## Left out
The content of anexo I (eligible and excluded investments, priority types, sector conditions); the technical content of
the diagnostics of 3 n.º 2 d); arts. 9 n.ºs 1–3 (competence to analyse and ask opinions) beyond the deadlines; the
mechanics of advances (16 n.º 5) and of the bank guarantee of 16 n.º 2 a).
-/

namespace Law.Acts.Portaria_198_1998.P007

open Law Law.Prazos

/-- Money in contos (1 conto = 1 000 escudos). -/
abbrev Contos := Int

/-! ## Art. 3 — beneficiaries and eligibility -/

/-- Kinds of promoter relevant to 3 n.º 1 b) ii). -/
inductive PromoterKind where
  | established                 -- has a prior exercise with accounts
  | noPriorActivity             -- no activity up to the application
  | soleTraderNoAccounts        -- empresário em nome individual sem contabilidade organizada
  deriving DecidableEq, Repr

/-- Data of a promoter for 3 n.º 1. -/
structure Promoter where
  kind : PromoterKind
  legallyConstituted : Bool       -- a)
  equityPre : Contos              -- b) AF pré-projecto
  assetsPre : Contos
  equityPost : Contos             -- b) AF pós-projecto
  assetsPost : Contos
  ownCapitalInvested : Contos     -- b) ii)
  totalCost : Contos
  undertakesLoanConversion : Bool -- c)
  technicalAndManagement : Bool   -- d)
  humanResources : Bool           -- e) (or commits to training)
  organisedAccounts : Bool        -- f) (now, or by contract signature)
  controlSystems : Bool           -- g)
  cadastre : Bool                 -- h)
  noDebtsStateSS : Bool           -- i)
  noExclusion5y : Bool            -- j)
  constitution : Date
  ministerialDispensationB : Bool -- n.º 9: relevante interesse regional e social

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 1 b) (vigor 1999-10-25). AF pre and post ≥ 0,2, or, for promoters
without activity or sole traders without organised accounts, own capital ≥ 20 % of the total cost. -/
def balancedFinance (p : Promoter) : Bool :=
  match p.kind with
  | .established =>
      decide (0 < p.assetsPre ∧ p.assetsPre ≤ 5 * p.equityPre ∧ 0 < p.assetsPost ∧ p.assetsPost ≤ 5 * p.equityPost)
  | _ => decide (p.totalCost ≤ 5 * p.ownCapitalInvested)

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 4 (vigor 1999-10-25). Promoters constituted in the 90 days before
the application are exempt from n.º 1 i). -/
def recentlyConstituted (p : Promoter) (submission : Date) : Bool :=
  decide (p.constitution.toDays ≤ submission.toDays ∧ submission.toDays ≤ p.constitution.toDays + 90)

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 1, n.º 4 and n.º 9 (vigor 1999-10-25). Eligibility of a promoter:
alíneas a)–j), with i) waived for recent constitution (n.º 4) and b) waivable by ministerial despacho (n.º 9). -/
def promoterEligible (p : Promoter) (submission : Date) : Bool :=
  p.legallyConstituted
  && (balancedFinance p || p.ministerialDispensationB)
  && p.undertakesLoanConversion && p.technicalAndManagement && p.humanResources && p.organisedAccounts
  && p.controlSystems && p.cadastre
  && (p.noDebtsStateSS || recentlyConstituted p submission)
  && p.noExclusion5y

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 3 (vigor 1999-10-25). Joint application: a leader designated among
the applicants, and every applicant meets all the conditions of eligibility. -/
def jointEligible (ps : List Promoter) (leader : Nat) (submission : Date) : Bool :=
  decide (leader < ps.length) && ps.all (promoterEligible · submission)

/-- Sector of the project, for the exceptions of 3 n.º 2 c) and n.º 7. -/
inductive Sector where
  | silvicolas | mel | postosRecepcaoLagar | vinho | other
  deriving DecidableEq, Repr

/-- Eligible fixed-asset investment broken down by purpose (contos). -/
structure FixedAssets where
  environment : Contos     -- cumprimento de normativos / legislação ambiental
  hygiene : Contos         -- condições hígio-sanitárias ou normalização/classificação
  bolsas : Contos          -- criação de bolsas sem transacções
  other : Contos

def FixedAssets.total (f : FixedAssets) : Contos := f.environment + f.hygiene + f.bolsas + f.other

def FixedAssets.onlyEnvironment (f : FixedAssets) : Bool :=
  decide (0 < f.environment ∧ f.hygiene = 0 ∧ f.bolsas = 0 ∧ f.other = 0)
def FixedAssets.onlyHygiene (f : FixedAssets) : Bool :=
  decide (0 < f.hygiene ∧ f.environment = 0 ∧ f.bolsas = 0 ∧ f.other = 0)
/-- Every eligible fixed-asset cost is environmental compliance or bolsas sem transacções (3 n.º 5). -/
def FixedAssets.onlyEnvOrBolsas (f : FixedAssets) : Bool :=
  decide (0 < f.environment + f.bolsas ∧ f.hygiene = 0 ∧ f.other = 0)

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 2 c) (vigor 1999-10-25). Minimum eligible fixed-asset investment:
20 000 contos; 5 000 for silvícolas, mel, postos de recepção afectos ao lagar or projects exclusively on hygiene /
normalisation; 3 000 for projects exclusively on environmental standards. -/
def minInvestment (s : Sector) (f : FixedAssets) : Contos :=
  if f.onlyEnvironment then 3000
  else if f.onlyHygiene || s == .silvicolas || s == .mel || s == .postosRecepcaoLagar then 5000
  else 20000

/-- Diagnostic required by 3 n.º 2 d). -/
inductive Diagnostic where
  | necessity          -- i) < 100 000
  | investment         -- ii) [100 000, 250 000)
  | development        -- iii) [250 000, 750 000)
  | strategic          -- iv) ≥ 750 000
  deriving DecidableEq, Repr

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 2 d) i)–iv) (vigor 1999-10-25). Type of diagnostic by amount of
fixed-asset investment. -/
def requiredDiagnostic (fixed : Contos) : Diagnostic :=
  if fixed < 100000 then .necessity
  else if fixed < 250000 then .investment
  else if fixed < 750000 then .development
  else .strategic

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 5 and n.º 6 (vigor 1999-10-25). The diagnostic of n.º 2 d) is not
required when the fixed-asset costs are exclusively environmental / bolsas (n.º 5) or exclusively hygiene /
normalisation (n.º 6). -/
def diagnosticRequired (f : FixedAssets) : Bool := !(f.onlyEnvOrBolsas || f.onlyHygiene)

/-- The diagnostic was not concluded more than 60 dias úteis before the application (120 days for
the strategic analysis; business or calendar days per the flag), counted back from it. There are
more than 60 when the 61st, from the day of the conclusion on, falls before the application. Days
are `toDays` numbers.

Source: Portaria 198/1998 [anexo] art. 3 n.º 8 (vigor 1999-10-25); DL 47344/1966 [anexo] art. 279
b) (vigor 1900-01-01), counted back. -/
def diagnosticFresh (C : Cal) (strategic120Business : Bool) (d : Diagnostic)
    (concluded submission : Nat) : Bool :=
  decide (concluded ≤ submission) &&
  (match d with
   | .strategic =>
       if strategic120Business then decide (submission ≤ addC C.biz (concluded - 1) 121)
       else decide (submission ≤ concluded + 120)
   | _ => decide (submission ≤ addC C.biz (concluded - 1) 61))

/-- Application on Monday 3 April 2000. A study concluded on Sunday 9 January has 60 dias úteis,
from the 10th on, and is not too old. One concluded on Friday the 7th has 61. -/
example :
    let concludedOn := fun day : Date =>
      diagnosticFresh pt false .necessity day.toDays (Date.toDays ⟨2000, 4, 3⟩)
    concludedOn ⟨2000, 1, 9⟩ = true ∧ concludedOn ⟨2000, 1, 7⟩ = false := by decide +kernel

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 2 e) (vigor 1999-10-25). Loan-equivalent of the aid for the viability
test: 8 years, 2 of grace, constant annual amortisations (principal repaid in years 3–8). Returns 6 × the principal
due in year `k` (exact, no rounding). -/
def principalDue6 (aid : Contos) (k : Nat) : Contos := if 3 ≤ k ∧ k ≤ 8 then aid else 0

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 2 e) (vigor 1999-10-25). Interest rate of the loan-equivalent: 70 %
of the Banco de Portugal discount rate, both in milli-percent; exact as 10 × the rate. -/
def loanRate10 (tdbp : Rate) : Rate := 7 * tdbp

/-- The loan-equivalent repays exactly the aid over the 8 years. -/
theorem principal_total (aid : Contos) :
    (List.range 9).foldl (fun s k => s + principalDue6 aid k) 0 = 6 * aid := by
  simp only [principalDue6, List.range, List.range.loop, List.foldl]
  unfold Contos at *; simp; omega

/-- Data of an investment project for 3 n.º 2. -/
structure Project where
  sector : Sector
  fixed : FixedAssets
  withinPlanAndAnnexI : Bool        -- a)
  oldestInvoice : Date              -- b) start date
  startCommunicated : Bool          -- b)
  diagnostic : Option (Diagnostic × Date)   -- d), with its conclusion date
  technicallyViable : Bool          -- e)
  economicallyFinanciallyViable : Bool -- e), on the loan-equivalent test
  licensingOk : Bool                -- f) / g)
  rawMaterialTotal : Int            -- h)
  maxFromOneProducer : Int          -- h)
  existingBottlerOwnProduction3y : Bool -- n.º 7
  eligibleIe : Contos               -- i) I_e
  nonEligibleC : Contos             -- i) C

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 2 i) (vigor 1999-10-25). I_e / (I_e + C) ≥ 0,6, else the project is
excluded in full. -/
def ratioOk (ie c : Contos) : Bool := decide (3 * (ie + c) ≤ 5 * ie)

theorem ratio_iff (ie c : Int) : ratioOk ie c = true ↔ 3 * c ≤ 2 * ie := by
  simp only [ratioOk, decide_eq_true_eq]
  change ((3:Int) * (ie + c) ≤ 5 * ie) ↔ _; omega

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 2 h) and n.º 7 (vigor 1999-10-25). At most 50 % of the raw material
from a single producer, except existing producer-bottlers in the Vinho sector using only their own production. -/
def supplyOk (p : Project) : Bool :=
  decide (2 * p.maxFromOneProducer ≤ p.rawMaterialTotal)
  || (p.sector == .vinho && p.existingBottlerOwnProduction3y)

/-- Source: Portaria 198/1998 [anexo] art. 3 n.º 2 a)–i), n.ºs 5, 6, 7, 8 (vigor 1999-10-25). Eligibility of the
project. -/
def projectEligible (C : Cal) (strategic120Business : Bool) (p : Project) (submission : Date) : Bool :=
  p.withinPlanAndAnnexI
  && decide (submission.toDays < p.oldestInvoice.toDays) && p.startCommunicated
  && decide (minInvestment p.sector p.fixed ≤ p.fixed.total)
  && (!diagnosticRequired p.fixed ||
      match p.diagnostic with
      | some (d, concl) => decide (d = requiredDiagnostic p.fixed.total)
          && diagnosticFresh C strategic120Business d concl.toDays submission.toDays
      | none => false)
  && p.technicallyViable
  && (p.economicallyFinanciallyViable || p.fixed.onlyEnvOrBolsas)
  && p.licensingOk
  && supplyOk p
  && ratioOk p.eligibleIe p.nonEligibleC

/-- Adding hygiene works to a purely environmental project raises the minimum from 3 000 to 20 000 contos. -/
theorem min_env_plus_hygiene_cliff :
    let a : FixedAssets := ⟨4000, 0, 0, 0⟩
    let b : FixedAssets := ⟨4000, 1000, 0, 0⟩
    minInvestment .other a ≤ a.total ∧ ¬ minInvestment .other b ≤ b.total ∧
    minInvestment .other ⟨0, 1000, 0, 0⟩ = 5000 := by
  decide

/-! ## Art. 4 and art. 5 — aid rates, priority, cap -/

/-- Source: Portaria 198/1998 [anexo] art. 4 n.º 1 (vigor 1900-01-01). Non-repayable grant of at most 15 % (national)
and 50 % (community) of the eligible costs. -/
def aidWithinRates (national community eligible : Contos) : Bool :=
  decide (0 ≤ national ∧ 0 ≤ community ∧ 100 * national ≤ 15 * eligible ∧ 100 * community ≤ 50 * eligible)

/-- Source: Portaria 198/1998 [anexo] art. 4 n.º 2 (vigor 1900-01-01). Cost basis: the declared costs, or the costs
corrected to average market prices when the authority corrects them. -/
def costBasis (declared : Contos) (corrected : Option Contos) : Contos := corrected.getD declared

/-- Source: Portaria 198/1998 [anexo] art. 5 n.º 2 (vigor 1900-01-01). The whole investment is priority if at least
80 % of the eligible components (without general expenses and contingencies) are of priority types. -/
def classifiedPriority (priorityPart eligibleComponents : Contos) : Bool :=
  decide (80 * eligibleComponents ≤ 100 * priorityPart)

/-- Source: Portaria 198/1998 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Projects of 2,5 milhões de contos or more go to
the contractual regime (DL 246/93, Portaria 663/95); with foreign investment also to DR 2/96. -/
def strategic (investment : Contos) : Bool := decide (2500000 ≤ investment)

/-- Source: Portaria 198/1998 [anexo] art. 7 n.º 1 (vigor 1900-01-01). Whether DR 2/96 also applies. -/
def foreignRegime (investment : Contos) (foreignInvestment : Bool) : Bool := strategic investment && foreignInvestment

/-- Source: Portaria 198/1998 [anexo] art. 7 n.º 2 (vigor 1900-01-01). Structuring nature: special interest for the
national economy, and also relevant reinforcement of processing units and acceleration of modernisation. -/
def structuring (specialInterest reinforcement modernisation : Bool) : Bool :=
  specialInterest && reinforcement && modernisation

/-- Source: Portaria 198/1998 [anexo] art. 5 n.º 3 and n.º 4 (vigor 1900-01-01). Aid per investment ≤ 650 000 contos,
unless raised by ministerial despacho (n.º 4) or the project falls under art. 7. -/
def aidWithinCap (aid investment : Contos) (ministerialRaise : Bool) : Bool :=
  decide (aid ≤ 650000) || ministerialRaise || strategic investment

/-- At the maximum 65 % (exact, `aid = 65·e/100`, compared as `100·aid`) the cap binds exactly for eligible costs
above 1 000 000 contos, and art. 7 lifts it only from 2 500 000. -/
theorem cap_binds_iff (e : Contos) :
    (100 * 650000 < (15 + 50) * e ∧ strategic e = false) ↔ (1000000 < e ∧ e < 2500000) := by
  unfold Contos at *; simp [strategic]; omega

theorem cap_binds_below_strategic : aidWithinCap (65 * 2000000 / 100) 2000000 false = false := by decide

/-! ## Art. 9 — deadlines in the analysis -/

/-- Source: Portaria 198/1998 [anexo] art. 9 n.ºs 4, 5, 6 (vigor 1900-01-01). Last day for an opinion asked on day
`asked`: 30 dias úteis, suspended while the promoter answers a request (at most 15 dias úteis). -/
def opinionDeadline (C : Cal) (asked promoterDays : Nat) : Nat := addC C.biz asked (30 + min promoterDays 15)

/-- Source: Portaria 198/1998 [anexo] art. 9 n.º 5 (vigor 1900-01-01). The promoter's reply to a request for further
elements is due within 15 dias úteis. -/
def promoterReplyTimely (C : Cal) (requested replied : Nat) : Bool := decide (replied ≤ addC C.biz requested 15)

theorem opinion_le_45 (C : Cal) (asked r : Nat) :
    opinionDeadline C asked r ≤ addC C.biz asked 45 :=
  addC_mono_k _ _ (by omega)

/-! ## Art. 11 — contract -/

/-- Source: Portaria 198/1998 [anexo] art. 11 n.º 1 (vigor 2000-01-04). The contract must be signed within 90 days of
the homologation of the approval and never after 31 December 1999. -/
def contractTimely (homologation signature : Date) : Bool :=
  decide (homologation.toDays ≤ signature.toDays ∧ signature.toDays ≤ homologation.toDays + 90
    ∧ signature.toDays ≤ (Date.mk 1999 12 31).toDays)

theorem contract_cap_binds_iff (h : Nat) :
    (Date.mk 1999 12 31).toDays < h + 90 ↔ (Date.mk 1999 10 2).toDays < h := by
  have : (Date.mk 1999 12 31).toDays = (Date.mk 1999 10 2).toDays + 90 := by decide
  omega

/-- Source: Portaria 198/1998 [anexo] art. 11 n.ºs 2 and 3 (vigor 2000-01-04). IFADAP may contract only if licensing
was approved, or, for environmental-adaptation contracts, while it is still being approved. -/
def mayContract (licensingApproved envAdaptationContract : Bool) : Bool :=
  licensingApproved || envAdaptationContract

/-- Source: Portaria 198/1998 [anexo] art. 11 n.º 3 (vigor 2000-01-04). Payment may start only after licensing is
approved. -/
def paymentMayStart (licensingApproved : Bool) : Bool := licensingApproved

/-- Which period 11 n.º 4 refers to. -/
inductive BarRef where
  | literal   -- "número anterior" = n.º 3, which sets no period
  | n1        -- the 90-day / 31-12-1999 period of n.º 1
  deriving DecidableEq, Repr

/-- Source: Portaria 198/1998 [anexo] art. 11 n.º 4 (vigor 2000-01-04). A new application on `newApp` is barred if the
contract was not signed within the period by the promoter's fault, for the three years after the end of the period
(`periodEnd`). Under the literal reference there is no period to miss. -/
def newApplicationBarred (r : BarRef) (signedInPeriod imputable : Bool) (periodEnd newApp : Date) : Bool :=
  match r with
  | .literal => false
  | .n1 => !signedInPeriod && imputable
      && decide (periodEnd.toDays < newApp.toDays ∧ newApp.toDays ≤ (addMonths periodEnd 36).toDays)

theorem bar_literal_never (s i : Bool) (e n : Date) : newApplicationBarred .literal s i e n = false := rfl

theorem bar_n1_applies :
    newApplicationBarred .n1 false true ⟨1999, 12, 31⟩ ⟨2001, 6, 1⟩ = true := by decide

/-! ## Arts. 12 and 13 — obligations and execution -/

/-- Co-financed asset kind for 12 e). -/
inductive AssetKind where
  | equipment | installation
  deriving DecidableEq, Repr

/-- Source: Portaria 198/1998 [anexo] art. 12 e) (vigor 1900-01-01). Alienation is allowed without IFADAP authorisation
only after 6 years from acquisition (equipment) or 10 years from the end of the works (installations). -/
def alienationAllowed (k : AssetKind) (start sale : Date) (authorised : Bool) : Bool :=
  authorised ||
  decide ((addMonths start (12 * (match k with | .equipment => 6 | .installation => 10))).toDays ≤ sale.toDays)

/-- Source: Portaria 198/1998 [anexo] art. 12 g) (vigor 1900-01-01). The five 30 June deadlines for sending the IRC
modelo 22: the first five 30 June on or after the signature of the contract. -/
def ircDeadlines (signature : Date) : List Date :=
  let y0 := if signature.toDays ≤ (Date.mk signature.y 6 30).toDays then signature.y else signature.y + 1
  (List.range 5).map fun i => ⟨y0 + i, 6, 30⟩

/-- Source: Portaria 198/1998 [anexo] art. 12 h) (vigor 1900-01-01). Final report due within two years of the full
receipt of the aid. -/
def reportTimely (fullReceipt report : Date) : Bool :=
  decide (report.toDays ≤ (addMonths fullReceipt 24).toDays)

/-- Source: Portaria 198/1998 [anexo] art. 12 a)–d), f) (vigor 1900-01-01). The remaining obligations, as judged
facts, together with e), g), h). -/
def obligationsMet (useOnProject otherFinancing keepRequirements onSchedule publicity : Bool)
    (alienationOk ircSent reportOk : Bool) : Bool :=
  useOnProject && otherFinancing && keepRequirements && onSchedule && publicity && alienationOk && ircSent && reportOk

/-- Source: Portaria 198/1998 [anexo] art. 13 n.º 1 (vigor 1900-01-01). Physical execution must start within one year
of the signature of the contract. -/
def startDeadline (signature : Date) : Date := addMonths signature 12

/-- Source: Portaria 198/1998 [anexo] art. 13 n.ºs 1 and 2 (vigor 1900-01-01). Conclusion within three years of the
signature, extendable by IFADAP by up to one year (`extMonths`) if justified and the delay is not directly imputable to
the beneficiary. -/
def concludeDeadline (signature : Date) (justified notImputable : Bool) (extMonths : Nat) : Date :=
  addMonths signature (36 + (if justified && notImputable then min extMonths 12 else 0))

/-! ## Art. 16 — payment -/

/-- Source: Portaria 198/1998 [anexo] art. 16 n.º 2 and a) (vigor 1900-01-01). The first instalment needs 25 % of the
eligible investment realised, or 12,5 % with a bank guarantee. -/
def firstPaymentAllowed (realised eligible : Contos) (bankGuarantee : Bool) : Bool :=
  decide (25 * eligible ≤ 100 * realised) || (decide (125 * eligible ≤ 1000 * realised) && bankGuarantee)

/-- Source: Portaria 198/1998 [anexo] art. 16 n.º 3 (vigor 1900-01-01). National aid due in proportion to the
beneficiary's share of financing done; returns `due × ownTotal` (exact). -/
def nationalDueScaled (national ownDone : Contos) : Contos := national * ownDone

/-- Source: Portaria 198/1998 [anexo] art. 16 n.º 2 b) (vigor 1900-01-01). When the final eligible investment is lower
than approved, the national aid keeps the approved rate on the final amount: `national × final / approved`, given
scaled by `approved`. -/
def nationalAdjusted (national finalE approvedE : Contos) : Contos :=
  if finalE < approvedE then national * finalE else national * approvedE

/-- Source: Portaria 198/1998 [anexo] art. 16 n.º 4 (vigor 1900-01-01). Community aid paid in proportion to the
eligible investment realised; the last instalment is at least 20 % of the total. -/
def lastInstalmentOk (total last : Contos) : Bool := decide (total ≤ 5 * last)

/-- Under strict proportionality (last instalment = total·(E − R)/E for realisation `R` before the last claim), the
20 % floor holds iff `R ≤ 80 %` of `E`. -/
theorem last20_iff (T E R : Nat) (hT : 0 < T) (hR : R ≤ E) :
    T * E ≤ 5 * (T * (E - R)) ↔ 5 * R ≤ 4 * E := by
  have h1 : 5 * (T * (E - R)) = T * (5 * (E - R)) := by rw [Nat.mul_left_comm]
  rw [h1, Nat.mul_le_mul_left_iff hT]; omega

/-- Readings of "interrupção da contagem" in 16 n.º 6. -/
inductive PayReading where
  | interrupt  -- a new 30 days from the reply
  | suspend    -- the count pauses between the request for information and the reply
  deriving DecidableEq, Repr

/-- Source: Portaria 198/1998 [anexo] art. 16 n.º 6 (vigor 1900-01-01). Payment due within 30 days of receipt of the
request (`received`); `info` is `some (asked, replied)` when information was requested. Day numbers. -/
def paymentDeadline (r : PayReading) (received : Nat) (info : Option (Nat × Nat)) : Nat :=
  match info with
  | none => received + 30
  | some (asked, replied) =>
      match r with
      | .interrupt => replied + 30
      | .suspend => received + 30 + (replied - asked)

theorem pay_interrupt_vs_suspend (q a rep : Nat) (h1 : q ≤ a) (h2 : a ≤ rep) :
    paymentDeadline .interrupt q (some (a, rep)) = paymentDeadline .suspend q (some (a, rep)) + (a - q) := by
  simp [paymentDeadline]; omega

/-- Source: Portaria 198/1998 [anexo] art. 16 n.º 7 (vigor 1900-01-01). IFADAP may cancel the payment request if the
beneficiary does not answer within 15 dias úteis. -/
def mayCancelPayment (C : Cal) (asked : Nat) (replied : Option Nat) : Bool :=
  match replied with
  | none => true
  | some d => decide (addC C.biz asked 15 < d)

/-- Source: Portaria 198/1998 [anexo] art. 16 n.º 8 (vigor 1900-01-01). Conditions for the last payment: definitive
operating licence for industrially licensed activities; otherwise occupation licence, sanitary licence if needed, and
proof of environmental compliance when the project includes or was imposed environmental investments. -/
def lastPaymentAllowed (industrialLicensing definitiveLicence occupationLicence sanitaryNeeded sanitaryLicence
    envRelevant envCompliance : Bool) : Bool :=
  if industrialLicensing then definitiveLicence
  else occupationLicence && (!sanitaryNeeded || sanitaryLicence) && (!envRelevant || envCompliance)

/-! ## Art. 17 — transitional regime -/

/-- Regime applicable to an application. -/
inductive Regime where
  | portaria31_95 | portaria198_98
  deriving DecidableEq, Repr

/-- Publication date of Portaria 198/98 (DR n.º 71/1998, 1998-03-25). -/
def publication : Date := ⟨1998, 3, 25⟩

/-- Source: Portaria 198/1998 [anexo] art. 17 n.ºs 1 and 2 (vigor 1900-01-01). Applications pending at publication
keep the Portaria 31/95 regime, unless the promoter opts for the new one and reformulates within 30 days of
publication. `reformulated` is the day number of the reformulation, if any. -/
def regimeFor (pendingAtPublication : Bool) (reformulated : Option Nat) : Regime :=
  if !pendingAtPublication then .portaria198_98
  else match reformulated with
    | some d => if d ≤ publication.toDays + 30 then .portaria198_98 else .portaria31_95
    | none => .portaria31_95

end Law.Acts.Portaria_198_1998.P007
