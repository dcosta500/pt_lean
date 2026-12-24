import Law.Common

/-!
# Lei n.º 55-A/2010 (Orçamento do Estado para 2011), batch 011

## Articles formalized
Art. 2 (cativações: 12,5 %, 2,5 %, rubrica table, descativação, redistribution, projects); art. 4 (share of the
proceeds of State real estate that may be earmarked: 50 % / 100 % / 75 %, remainder is State revenue, higher
percentages); art. 8 (suspension of reorganisations and creation of services until 31 Dec 2011, dirigentes); art. 12
(retention of transfers, 5 % cap for the autonomous regions, retention for late information, plan before budget
reinforcement); art. 13 (15 % cut of transfers to foundations); art. 15 (Lei de Programação Militar minus 40 %); art. 16
(EUR 12 M Turismo de Portugal); art. 19 (remuneration cut: 3,5 % / 3,5 % + 16 % / 10 %, EUR 1500 floor, 10 % flat for
aggregated pay above EUR 4165, contribution base, percentage supplements, CGA exception); art. 35 (n.º 2 and 4 only);
art. 41 (extension of mobility to 31 Dec 2011); art. 43 (hiring ban in municipalities under financial imbalance, 2011
extension, authorisation, nullity); art. 48 (2011 authorisations, prazo of Lei 159/99 art. 4 extended); art. 52
(0,1 % of the FEF); art. 53 (municipal debt in 2011); art. 66 (three-year cession to the SCML); art. 67 (IAS EUR 419,22
and pension updates suspended in 2011); art. 72 (loan ceilings EUR 5 543 221 764 + EUR 500 M); art. 75 (EUR 96 838 000
leasing); art. 76 (advance of EU funds, EUR 1,5 bn / 430 M / 200 M, regularisation by end of 2012); art. 79
(exoneration as shareholder); art. 80 (guarantee ceilings); art. 81 (balances of chapter 60); art. 84 (net debt
EUR 22 479 000 000); art. 85 (IHRU EUR 20 M). No article is triaged.

## Modelling choices and readings
* Money is `Cents` (EUR 1 = 100), percentages are `Rate` in milli-percent, `x * rate` is in units of 10^-5 cent
  (`scaled`). Nothing is rounded unless said.
* Judgment facts ("por razões excepcionais", "devidamente fundamentadas", "reduzida liquidez") are `Bool` inputs.
* Art. 2: the amounts passed in are those to which the rate applies. The rubrica codes are written without the leading
  zero (020201 is `20201`). Unlike Lei 64-B/2011 art. 3, there is no n.º 4 list of exceptions here.
* Art. 4: the caps are caps on the share of the proceeds allocated; the purposes are `Bool` inputs. n.º 7 (higher
  percentages than n.º 1 and 4, fixed by the finance member in justified cases) gives no figure and is read as lifting the
  cap to 100 %. n.º 2 and 3 are already 100 %.
* Art. 8: "até 31 de Dezembro de 2011" is read as inclusive of that day.
* Art. 12: a retention is allowed only up to the overdue and enforceable debt (n.º 1 "para satisfazer débitos, vencidos e
  exigíveis"). "Não pode ultrapassar 5 %" is non-strict.
* Art. 13: "mais de 50 %" is strict; the cut is 15 % of the amount budgeted under Lei 3-B/2010 (given as input).
* Art. 19: the thresholds are in cents; the n.º 1 schedule is applied to the aggregated monthly total remuneration.
  Reductions are in units of 10^-5 cent. The formula of n.º 1 b) is applied literally: 3,5 % of EUR 2000 plus 16 % of the
  excess over EUR 2000. n.º 2: the 10 % flat reduction for aggregated pay above EUR 4165 coincides with n.º 1 c);
  the amounts at or below EUR 4165 follow n.º 1 even for the n.º 2 persons. n.º 5 caps the reduction so that pay is not
  taken below EUR 1500. n.º 4 c): the holiday and Christmas subsidies are separate months. n.º 6: the contribution base
  is the part subject to contributions times (1 - global reduction rate), rounded down.
* Art. 19 n.º 6: "a taxa de redução prevista no n.º 1" is read as the reduction after the limit of
  n.º 5, so the contribution base follows what is really paid. The other reading is to the letter,
  the rate of n.º 1 without that limit. They differ only between EUR 1500 and about EUR 1554: for a
  total of EUR 1510, of which EUR 1400 are subject to contributions, the base is EUR 1390,73 here
  and EUR 1351 to the letter.
* Art. 41: only n.º 1 asks for a mobility that exists at the entry into force, 1 January 2011 (art.
  187). One that ended on 31 December 2010 (n.º 2) no longer exists on that day.
* Later law: Lei 64-B/2011 art. 20 n.º 1 kept arts. 19, 35 and 43 in force in 2012. The definitions
  follow the text of 2010, so `art43Banned` applies art. 43 n.º 2 only in 2011.
* Art. 53: the amortisations of 2009 "corrigido ... pelos valores das amortizações efectuadas em 2010" is taken as an
  input (the global amount after correction): the text does not say whether 2010 replaces or is added to 2009. The n.º 4
  exceptions (other loans and amortisations authorised by despacho) are read as removed from the n.º 1 comparison
  (loans subtracted, amortisations added back). The rateio is proportional to available borrowing capacity, rounded down.
* Art. 53 n.º 1 cites Lei "66-A/2007, de 31 de Dezembro", where the other articles cite Lei
  67-A/2007. It is a slip of the text, without effect.
* Art. 66: the term of three years is counted from the effective start; the end date is the same day three years later
  (or the last day of the month if that day does not exist); the n.º 4 interval is `[1 Jan 2011, start)`; the n.º 3
  succession holds from start to end inclusive.
* Art. 72: "acresce" is modelled as two separate ceilings (State, autonomous services) and as a pooled ceiling; separate
  implies pooled. The amounts passed in are net of restructuring/consolidation.
* Art. 76 n.º 3: compensation between the two ceilings needs authorisation; with it, the sum of both applies.
* Art. 79: the participation test "igual ou inferior a 10 %" and value "não exceda EUR 2500" are non-strict. The grounds
  of CSC art. 240 n.º 1 are an alternative (a `Bool` input).
* Art. 80: n.º 1 and n.º 3 and n.º 4 are three separate ceilings (n.º 3 and 4 "acresce"). Art. 91 is not modelled.
* Art. 81: payment "até 15 de Fevereiro de 2012" and obligation "até 31 de Dezembro de 2011" are inclusive.
* Art. 85 n.º 2: the IHRU loans count towards the art. 84 ceiling.

## Findings
* `art19n1_net_drops_at_4165`: depends on the reading. Art. 19 n.º 1 b) gives «3,5 % sobre o valor
  de (euro) 2000 acrescido de 16 % sobre o valor da remuneração total que exceda os (euro) 2000,
  perfazendo uma taxa global que varia entre 3,5 % e 10 %», up to EUR 4165, and c) gives 10 % above
  it. The norm no longer has effects.
  - the formula is applied to the letter: at EUR 4165 the reduction is EUR 416,40 and not the 10 %
    of c), EUR 416,50, so one cent more of gross pay reduces the net pay by about 9 cents;
  - the «taxa global» rules the whole interval and reaches 10 % at EUR 4165, as «perfazendo uma taxa
    global que varia entre 3,5 % e 10 %» says, although the law writes «16 %»: the coefficient would
    have to be 16,0046 % ((416,50 - 70) / 2165). The rate then reaches 10 % without a jump and the
    net pay does not drop. No defect. To take 10 % only at EUR 4165,00 exactly is not enough: the
    drop moves to the cent before (at EUR 4164,99 the net pay is EUR 3748,59, and at EUR 4165,01 it
    is EUR 3748,51).

## Left out
Art. 4 n.º 6 (rules that the article does not affect); art. 8 n.º 4 and 5 (budget-change
authorisations); art. 12 n.º 3 (refers to Lei 2/2007 for local authorities; a flag); art. 19 n.º 3
(information duty), n.º 4 a) b) (which payments make up the total: the caller passes the total), n.º
9 (the list of persons is a flag), n.º 11 (imperative character); art. 35 n.º 1 and 3 (maintenance
of careers, cross-references); art. 43 n.º 4, 5, 8, 9; art. 48 n.º 1, 3, 4 (authorisations,
publication); art. 53 n.º 3 (correction mechanism); art. 66 n.º 2 and 5; art. 72 n.º 3 to 5; art. 76
n.º 5; art. 79 n.º 2 and 3; art. 80 n.º 2 (EU operations: the caller excludes them from the
amounts), n.º 6; art. 81 n.º 2 is only the closing deadline. -/

namespace Law.Acts.Lei_55_A_2010.P011

open Law

/-! ## Article 2 -/

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 1 (vigor 1900-01-01). 12,5 % of the national-financed expenses of chapter 50 are cativo. -/
def art2n1Cativo (chapter50National : Int) : Int := scaled chapter50National 12500

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 2 (vigor 1900-01-01). The reserve rubrica corresponds to 2,5 % of the operating funds of central administration services. -/
def art2n2Cativo (operatingTotal : Int) : Int := scaled operatingTotal 2500

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 3 a) b) c) d) (vigor 1900-01-01). Cativação rate of the rubrica table (020201 is written 20201): 10 %, 20 %, 30 %, 60 %; none for other rubricas. -/
def art2n3Rate (code : Nat) : Option Rate :=
  if [20201, 20202, 20203, 20209].contains code then some 10000
  else if [20102, 20108, 20112, 20113, 20114, 20121, 20216, 20217].contains code then some 20000
  else if [20213, 20220, 20225].contains code then some 30000
  else if code == 20214 then some 60000
  else none

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 3 (vigor 1900-01-01). Amount cativo on the initial dotação of a rubrica of the operating budgets of serviços integrados and serviços e fundos autónomos. -/
def art2n3Cativo (code : Nat) (initialDotation : Int) : Int :=
  match art2n3Rate code with
  | none => 0
  | some r => scaled initialDotation r

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 4 (vigor 1900-01-01). Transfers from the Assembleia da República budget to entities with financial or administrative autonomy are covered by the cativações. -/
def art2n4Covered (fromAssembly toAutonomousEntity : Bool) : Bool := fromAssembly && toAutonomousEntity

/-- Entity deciding a descativação (n.º 5 and 8). -/
inductive Art2Entity
  | assembly
  | presidency
  | other
  deriving DecidableEq

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 5 e n.º 8 (vigor 1900-01-01). Descativação (or reallocation to rubricas under cativação) only for exceptional reasons and with authorisation of the finance member; for the Assembleia and the Presidência it is for their own organs. -/
def art2n5Descativation (e : Art2Entity) (exceptionalReason financeAuthorised ownOrganDecides : Bool) : Bool :=
  match e with
  | .other => exceptionalReason && financeAuthorised
  | _ => ownOrganDecides

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 6 (vigor 1900-01-01). Redistribution of the cativação among serviços integrados and autonomous services must stay within each ministry and needs a despacho of its member of Government. -/
def art2n6Redistribution (sameMinistry despachoOfMinister : Bool) : Bool := sameMinistry && despachoOfMinister

/-- Kinds of project for n.º 7. -/
inductive Art2ProjectKind
  | nonCofinanced
  | cofinancedNotSubmitted
  | cofinancedSubmitted

/-- Source: Lei 55-A/2010 [decreto] art. 2 n.º 7 (vigor 1900-01-01). Cativo on projects falls on non-cofinanced projects or, if that is not possible, on the national counterpart of cofinanced projects not yet submitted to tender. -/
def art2n7Eligible (k : Art2ProjectKind) (nonCofinancedPossible : Bool) : Bool :=
  match k with
  | .nonCofinanced => true
  | .cofinancedNotSubmitted => !nonCofinancedPossible
  | .cofinancedSubmitted => false

theorem art2n3Rate_le (code : Nat) (r : Int) (h : art2n3Rate code = some r) : r ≤ 60000 := by
  unfold art2n3Rate at h
  repeat' split at h
  all_goals (first | (simp at h; done) | (simp at h; subst h; decide))

/-- No rubrica of the n.º 3 table is cativo for more than 60 % of its initial dotação. -/
theorem art2n3_cativo_le_60 (code : Nat) (d : Int) (hd : 0 ≤ d) :
    art2n3Cativo code d ≤ d * 60000 := by
  unfold art2n3Cativo
  cases h : art2n3Rate code with
  | none => simp; omega
  | some r =>
    have hr := art2n3Rate_le code r h
    simp only [scaled]
    exact Int.mul_le_mul_of_nonneg_left hr hd |> fun h => by simpa [Int.mul_comm] using h

/-! ## Article 4 -/

/-- Paragraph of art. 4 under which the proceeds are earmarked. -/
inductive Art4Regime
  | n1General
  | n2Ministry
  | n3TurismoDePortugal
  | n4InteriorSecurity
  deriving DecidableEq

/-- Source: Lei 55-A/2010 [decreto] art. 4 n.º 1, 2, 3 e 4 (vigor 1900-01-01). Maximum share of the proceeds that can be earmarked: 50 %, 100 %, 100 %, 75 %. -/
def art4MaxShare : Art4Regime → Rate
  | .n1General => 50000
  | .n2Ministry => 100000
  | .n3TurismoDePortugal => 100000
  | .n4InteriorSecurity => 75000

/-- Inputs for an earmarking decision. -/
structure Art4Case where
  regime : Art4Regime
  /-- Proceeds of the sale or encumbrance. -/
  proceeds : Int
  /-- Amount earmarked. -/
  allocated : Int
  /-- The purpose is one listed in the paragraph (n.º 1: investment expenses, or a) or b); n.º 2 a) to c); n.º 3; n.º 4). -/
  purposeOk : Bool
  /-- n.º 7: exceptional, justified case in which the finance member fixes a higher percentage. -/
  exceptional : Bool
  /-- n.º 7: the proceeds go to investment, acquisition, rehabilitation or construction of premises of the services. -/
  investmentPurposeN7 : Bool

/-- Source: Lei 55-A/2010 [decreto] art. 4 n.º 7 (vigor 1900-01-01). The higher percentage of n.º 7 applies to n.º 1 and 4 only; read as lifting the cap to 100 %. -/
def art4n7Applies (c : Art4Case) : Bool :=
  (c.regime == .n1General || c.regime == .n4InteriorSecurity) && c.exceptional && c.investmentPurposeN7

/-- Source: Lei 55-A/2010 [decreto] art. 4 n.º 1 a 4 e 7 (vigor 1900-01-01). The earmarking is valid if the purpose is listed and the share respects the cap (or the n.º 7 exception). -/
def art4Valid (c : Art4Case) : Bool :=
  let cap : Rate := if art4n7Applies c then 100000 else art4MaxShare c.regime
  c.purposeOk && decide (0 ≤ c.allocated) && decide (c.allocated ≤ c.proceeds) &&
    decide (c.allocated * 100000 ≤ c.proceeds * cap)

/-- Source: Lei 55-A/2010 [decreto] art. 4 n.º 5 (vigor 1900-01-01). The remainder of the proceeds is State revenue. -/
def art4n5Remainder (c : Art4Case) : Int := c.proceeds - c.allocated

/-- Allocation and State revenue add up to the proceeds. -/
theorem art4_split (c : Art4Case) : c.allocated + art4n5Remainder c = c.proceeds := by
  unfold art4n5Remainder; omega

/-- With the n.º 1 regime and no n.º 7 decision, more than half the proceeds can never be earmarked. -/
theorem art4_n1_half (c : Art4Case) (hr : c.regime = .n1General) (hn : c.exceptional = false)
    (hv : art4Valid c = true) : c.allocated * 2 ≤ c.proceeds := by
  simp [art4Valid, art4n7Applies, art4MaxShare, hr, hn] at hv
  omega

/-- The 75 % ceiling of the interior-security regime is lifted only by n.º 7. -/
theorem art4_n4_three_quarters (c : Art4Case) (hr : c.regime = .n4InteriorSecurity) (hn : c.exceptional = false)
    (hv : art4Valid c = true) : c.allocated * 4 ≤ c.proceeds * 3 := by
  simp [art4Valid, art4n7Applies, art4MaxShare, hr, hn] at hv
  omega

/-! ## Article 8 -/

/-- Last day of the suspension of reorganisations and the restriction on creating services (art. 8 n.º 1, 2). -/
def art8End : Date := ⟨2011, 12, 31⟩

/-- Source: Lei 55-A/2010 [decreto] art. 8 n.º 1 (vigor 1900-01-01). Until 31 Dec 2011 reorganisations are suspended, except those within the transversal cut of dirigente posts and structures, and those that reduce expenditure. -/
def art8n1ReorgAllowed (on : Date) (transversalCut reducesExpenditure : Bool) : Bool :=
  if on ≤ art8End then transversalCut || reducesExpenditure else true

/-- Source: Lei 55-A/2010 [decreto] art. 8 n.º 2 (vigor 1900-01-01). Until 31 Dec 2011 a service or structure may be created only if offset by the extinction or rationalisation of existing ones in the same ministry, with a reduction of expenditure. -/
def art8n2CreationAllowed (on : Date) (offsetInSameMinistry expenditureReduced : Bool) : Bool :=
  if on ≤ art8End then offsetInSameMinistry && expenditureReduced else true

/-- Source: Lei 55-A/2010 [decreto] art. 8 n.º 3 (vigor 1900-01-01). The measures of n.º 1 and 2 cannot increase the number of dirigente posts, unless expenditure falls. -/
def art8n3DirigentesOk (before after : Nat) (expenditureReduced : Bool) : Bool :=
  decide (after ≤ before) || expenditureReduced

/-- The day after 31 Dec 2011 is free of the restrictions. -/
theorem art8_free_after (d : Date) (h : art8End < d) (a b : Bool) :
    art8n1ReorgAllowed d a b = true ∧ art8n2CreationAllowed d a b = true := by
  have : ¬ d ≤ art8End := by
    intro hle
    exact absurd (Nat.lt_of_lt_of_le h hle) (Nat.lt_irrefl _)
  simp [art8n1ReorgAllowed, art8n2CreationAllowed, this]

/-! ## Article 12 -/

/-- Recipient of a retained transfer (n.º 1). -/
inductive Art12Recipient
  | autonomousBody
  | region
  | localAuthority
  deriving DecidableEq

/-- Source: Lei 55-A/2010 [decreto] art. 12 n.º 1, 2 e 3 (vigor 1900-01-01). Retention of State transfers to satisfy overdue and enforceable debts: at most the debt; for regions at most 5 % of the annual transfer; for local authorities only as provided in Lei 2/2007 (flag). -/
def art12RetentionAllowed (r : Art12Recipient) (retained overdueDebt annualTransfer : Int)
    (lei2_2007Terms : Bool) : Bool :=
  decide (0 ≤ retained) && decide (retained ≤ overdueDebt) &&
    match r with
    | .autonomousBody => true
    | .region => decide (retained * 100000 ≤ scaled annualTransfer 5000)
    | .localAuthority => lei2_2007Terms

/-- Source: Lei 55-A/2010 [decreto] art. 12 n.º 4 (vigor 1900-01-01). Transfers may be retained and advances of duodécimos refused when the required information was not provided on time for a reason attributable to the competent organs, until the situation is cured. -/
def art12n4MayRetain (informationOnTime reasonAttributable : Bool) : Bool :=
  !informationOnTime && reasonAttributable

/-- Source: Lei 55-A/2010 [decreto] art. 12 n.º 5 (vigor 1900-01-01). A request for budget reinforcement caused by new expenditure commitments or a fall in own revenue may be authorised only after the responsible member of Government presents a plan reducing the expenditure sustainably. -/
def art12n5Authorisable (newCommitmentOrRevenueDrop planPresented : Bool) : Bool :=
  !newCommitmentOrRevenueDrop || planPresented

/-- For a region, a retention of the whole of a debt larger than 5 % of the annual transfer is not allowed. -/
theorem art12_region_cap (retained debt annual : Int)
    (h : art12RetentionAllowed .region retained debt annual false = true) :
    retained * 20 ≤ annual := by
  simp [art12RetentionAllowed, scaled] at h
  omega

/-! ## Article 13 and 15 -/

/-- Source: Lei 55-A/2010 [decreto] art. 13 (vigor 1900-01-01). In 2011, transfers to private-law foundations funded more than 50 % by the State budget are reduced by 15 % of the amount budgeted under Lei 3-B/2010; result in units of 10^-5 cent. -/
def art13Reduction (year : Nat) (privateFoundation : Bool) (stateFundingShare : Rate) (budgeted : Int) : Int :=
  if year == 2011 && privateFoundation && decide (50000 < stateFundingShare) then scaled budgeted 15000 else 0

/-- Source: Lei 55-A/2010 [decreto] art. 15 (vigor 1900-01-01). In 2011 the dotação of mapa xvi equals the amount of the Lei de Programação Militar minus 40 %; units of 10^-5 cent. -/
def art15Dotation (year : Nat) (lpmAmount : Int) : Int :=
  if year == 2011 then scaled lpmAmount 60000 else lpmAmount * 100000

/-- A foundation funded exactly 50 % by the State budget is not cut. -/
theorem art13_threshold_strict (budgeted : Int) : art13Reduction 2011 true 50000 budgeted = 0 := by
  simp [art13Reduction]

/-- The military programming dotation in 2011 is below the programmed amount whenever that is positive. -/
theorem art15_below (lpm : Int) (h : 0 < lpm) : art15Dotation 2011 lpm < lpm * 100000 := by
  simp [art15Dotation, scaled]
  omega

/-! ## Article 16 -/

/-- Source: Lei 55-A/2010 [decreto] art. 16 (vigor 1900-01-01). Turismo de Portugal may use, from its gerência balance, up to EUR 12 000 000 of gaming revenue, applied as in Decreto-Lei 15/2003. -/
def art16Allowed (amount : Int) (fromGamingRevenue appliedUnderDL15_2003 : Bool) : Bool :=
  fromGamingRevenue && appliedUnderDL15_2003 && decide (0 ≤ amount) && decide (amount ≤ 1200000000)

/-! ## Article 19 -/

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 1 a), b), c) (vigor 1900-01-01). Reduction, in units of 10^-5 cent, of the aggregated monthly gross remuneration `r` (cents): none up to EUR 1500; 3,5 % of the total below EUR 2000; 3,5 % of EUR 2000 plus 16 % of the excess up to EUR 4165; 10 % above EUR 4165. -/
def art19n1Schedule (r : Int) : Int :=
  if r ≤ 150000 then 0
  else if r < 200000 then scaled r 3500
  else if r ≤ 416500 then scaled 200000 3500 + scaled (r - 200000) 16000
  else scaled r 10000

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 1 e 5 (vigor 1900-01-01). Applicable reduction (10^-5 cent): the schedule of n.º 1, limited by n.º 5 so that the remuneration does not fall below EUR 1500. -/
def art19Reduction (r : Int) : Int :=
  if r ≤ 150000 then 0 else min (art19n1Schedule r) ((r - 150000) * 100000)

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 1 e 5 (vigor 1900-01-01). Remuneration after the reduction, in units of 10^-5 cent. -/
def art19Net (r : Int) : Int := r * 100000 - art19Reduction r

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 2 (vigor 1900-01-01). Flat 10 % reduction of each payment (10^-5 cent) of a person without employment relationship working in a n.º 9 entity, or in more than one of them, when the aggregated pay exceeds EUR 4165. -/
def art19n2Reduction (aggregated payment : Int) : Int :=
  if 416500 < aggregated then scaled payment 10000 else 0

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 1, 2 e 9 (vigor 1900-01-01). Reduction for a person: only persons of n.º 9 or n.º 2 a) are covered; at or below EUR 4165 aggregated, n.º 1; above, n.º 1 c) equals the 10 % of n.º 2. -/
def art19PersonReduction (inN9OrN2a : Bool) (aggregated : Int) : Int :=
  if inN9OrN2a then art19Reduction aggregated else 0

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 4 c) (vigor 1900-01-01). Holiday and Christmas subsidies are autonomous months: each gets its own reduction rate. -/
def art19n4cTotalReduction (monthly holiday christmas : Int) : Int :=
  art19Reduction monthly + art19Reduction holiday + art19Reduction christmas

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 4 d) e n.º 6 (vigor 1900-01-01). Contribution base (10^-5 cent) when only `part` of the remuneration is subject to CGA/social-security contributions: the part times the net-to-gross ratio of the whole, rounded down. -/
def art19n6ContributionBase (part r : Int) : Int :=
  if r ≤ 0 then part * 100000 else part * art19Net r / r

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 7 (vigor 1900-01-01). A supplement fixed as a percentage of the base remuneration is reduced on its value computed from the base remuneration before the reduction. -/
def art19n7SupplementBeforeReduction (baseBeforeReduction : Int) (supplementPercent : Rate) : Int :=
  scaled baseBeforeReduction supplementPercent

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 8 (vigor 1900-01-01). The remuneration to which the reduction applies is the gross total after the earlier reductions (Lei 12-A/2010 art. 11 and 12, Lei 47/2010). -/
def art19n8Base (gross earlierReductions : Int) : Int := gross - earlierReductions

/-- Source: Lei 55-A/2010 [decreto] art. 19 n.º 10 (vigor 1900-01-01). CGA subscriber who by 31 Dec 2010 met the retirement conditions, with the pension computed on the remuneration of the office at retirement: the remuneration in force on 31 Dec 2010 is used, not the reduced one. -/
def art19n10PensionRemuneration (meetsConditionsBy2010 pensionOnOfficePay : Bool)
    (remunerationAt20101231 reducedRemuneration : Int) : Int :=
  if meetsConditionsBy2010 && pensionOnOfficePay then remunerationAt20101231 else reducedRemuneration

/-- Nothing is reduced at or below EUR 1500. -/
theorem art19_no_cut_at_1500 (r : Int) (h : r ≤ 150000) : art19Reduction r = 0 := by
  simp [art19Reduction, h]

/-- n.º 5: whoever earns at least EUR 1500 keeps at least EUR 1500 net. -/
theorem art19_floor (r : Int) (h : 150000 ≤ r) : 150000 * 100000 ≤ art19Net r := by
  unfold art19Net art19Reduction
  split
  · omega
  · have := Int.min_le_right (art19n1Schedule r) ((r - 150000) * 100000)
    omega

/-- The reduction never exceeds 10 % of the total (so the net is at least 90 %). -/
theorem art19_at_most_10pct (r : Int) (h : 0 ≤ r) : art19Reduction r ≤ r * 10000 := by
  have hs : art19n1Schedule r ≤ r * 10000 := by
    unfold art19n1Schedule
    simp only [scaled]
    repeat' split
    all_goals omega
  unfold art19Reduction
  split
  · omega
  · have := Int.min_le_left (art19n1Schedule r) ((r - 150000) * 100000)
    omega

/-- Above EUR 4165 the schedule of n.º 1 c) and the flat rate of n.º 2 are the same 10 %. -/
theorem art19_n1c_eq_n2 (r : Int) (h : 416500 < r) : art19n1Schedule r = art19n2Reduction r r := by
  simp [art19n1Schedule, art19n2Reduction, h, Int.not_le.mpr h]
  omega

/-- n.º 1 b): the reduction stays strictly below 10 % of the total up to and including EUR 4165. -/
theorem art19n1b_below_10pct (r : Int) (h1 : 200000 ≤ r) (h2 : r ≤ 416500) :
    art19n1Schedule r < r * 10000 := by
  unfold art19n1Schedule
  simp only [scaled]
  repeat' split
  all_goals omega

/-- Finding that depends on the reading (the formula of n.º 1 b) applied to the letter): at EUR
4165,00 the net pay is 374 860 cents; at EUR 4165,01 it is lower (374 850,9 cents, in 10^-5 cent
units: 37 485 090 000 < 37 486 000 000). One more cent of gross pay costs about 9 cents. No defect
if the «taxa global» rules the whole interval and reaches 10 % at EUR 4165. -/
theorem art19n1_net_drops_at_4165 : art19Net 416501 < art19Net 416500 := by
  decide

/-- At the exact boundary EUR 2000 the schedules a) and b) agree (no cliff there). -/
theorem art19_continuous_at_2000 :
    scaled (199999 : Int) 3500 < art19n1Schedule 200000 ∧ art19n1Schedule 200000 = scaled 200000 3500 := by
  decide

/-! ## Article 35 -/

/-- Last day for concluding the adaptation of the statutes of independent regulators (art. 35 n.º 4). -/
def art35n4Deadline : Date := ⟨2011, 12, 31⟩

/-- Source: Lei 55-A/2010 [decreto] art. 35 n.º 4 (vigor 1900-01-01). The adaptation of the statutes of independent regulators started under art. 23 of Lei 64-A/2008 must be concluded by 31 Dec 2011. -/
def art35n4InTime (concluded : Date) : Bool := decide (concluded ≤ art35n4Deadline)

/-- Source: Lei 55-A/2010 [decreto] art. 35 n.º 2 (vigor 1900-01-01). The revision of careers must ensure all four requirements a) to d) (organisation rules, repositioning without increase, quota-based repositioning, sustainable evolution). -/
def art35n2RevisionCompliant (organisationRules repositioningNoIncrease quotaBasedRepositioning sustainableEvolution : Bool) : Bool :=
  organisationRules && repositioningNoIncrease && quotaBasedRepositioning && sustainableEvolution

/-! ## Article 41 -/

/-- Last day of the exceptional extension of mobility (art. 41). -/
def art41End : Date := ⟨2011, 12, 31⟩

/-- Source: Lei 55-A/2010 [decreto] art. 41 n.º 1 e 2 (vigor 1900-01-01). By agreement, a mobility
may be extended until 31 Dec 2011 if it exists at the entry into force of the law and its maximum
duration ends during 2011 (n.º 1), or if its term is 31 Dec 2010 (n.º 2). -/
def art41CanExtend (existedAtEntryIntoForce : Bool) (maxDurationEnds : Date) (agreement : Bool)
    (newEnd : Date) : Bool :=
  agreement &&
    ((existedAtEntryIntoForce && decide (maxDurationEnds.y = 2011)) ||
      decide (maxDurationEnds = ⟨2010, 12, 31⟩)) &&
    decide (newEnd ≤ art41End)

/-- A mobility that ended on 31 Dec 2010 no longer exists on 1 Jan 2011 and may still be
extended. -/
theorem art41_end_2010_covered (newEnd : Date) (h : newEnd ≤ art41End) :
    art41CanExtend false ⟨2010, 12, 31⟩ true newEnd = true := by
  simp [art41CanExtend, h]

/-- A mobility with its limit in 2011 is covered only if it exists at the entry into force. -/
theorem art41_limit_2011_iff (existed : Bool) (d newEnd : Date) (hd : d.y = 2011)
    (h : newEnd ≤ art41End) : art41CanExtend existed d true newEnd = existed := by
  have hne : d ≠ ⟨2010, 12, 31⟩ := by
    rintro rfl
    simp at hd
  simp [art41CanExtend, h, hd, hne]

/-! ## Article 43 -/

/-- Municipality situation for art. 43. -/
structure Art43Municipality where
  /-- Structural financial imbalance or financial rupture (Lei 2/2007 art. 41). -/
  imbalanceOrRupture : Bool
  /-- Net debt in 2010 above the legal debt limit. -/
  debtAboveLimit2010 : Bool

/-- Source: Lei 55-A/2010 [decreto] art. 43 n.º 1 e 2 (vigor 1900-01-01). A municipality in financial imbalance or rupture (n.º 1), or in 2011 with net debt above the legal limit in 2010 (n.º 2), may not open recruitment procedures for candidates without a previously constituted permanent public employment relationship. -/
def art43Banned (m : Art43Municipality) (year : Nat) (candidateHasPermanentRelation : Bool) : Bool :=
  (m.imbalanceOrRupture || (year == 2011 && m.debtAboveLimit2010)) && !candidateHasPermanentRelation

/-- Source: Lei 55-A/2010 [decreto] art. 43 n.º 3 e 7 (vigor 1900-01-01). Authorisation by the finance and local-administration members, in justified cases, with a maximum number of workers fixed case by case, if a) recruitment is indispensable and b) posts cannot be filled otherwise (b is not required for education competences, n.º 7). -/
def art43Authorised (financeMember localAdminMember justified indispensable cannotFillOtherwise educationTransfer : Bool)
    (workers maxFixed : Nat) : Bool :=
  financeMember && localAdminMember && justified && indispensable &&
    (cannotFillOtherwise || educationTransfer) && decide (workers ≤ maxFixed)

/-- Source: Lei 55-A/2010 [decreto] art. 43 n.º 6 e 7 (vigor 1900-01-01). Hirings and appointments made against n.º 1, 2 and 3 are null; recruitments for education competences are outside the nullity rule. -/
def art43Null (banned authorised educationTransfer : Bool) : Bool :=
  banned && !authorised && !educationTransfer

/-- A candidate who already has a permanent public employment relationship is never blocked by n.º 1 and 2. -/
theorem art43_tenured_free (m : Art43Municipality) (y : Nat) : art43Banned m y true = false := by
  simp [art43Banned]

/-- A hiring without authorisation in a banned case is null, except for the education transfer. -/
theorem art43_null_unless_education (b a : Bool) : art43Null b a true = false := by
  simp [art43Null]

/-! ## Article 48 -/

/-- Last day of the extended prazo of Lei 159/99 art. 4 n.º 1 (art. 48 n.º 2). -/
def art48n2Deadline : Date := ⟨2011, 12, 31⟩

/-- Source: Lei 55-A/2010 [decreto] art. 48 n.º 2 (vigor 1900-01-01). The prazo for transferring competences to municipalities is extended to 31 Dec 2011. -/
def art48n2WithinDeadline (transferred : Date) : Bool := decide (transferred ≤ art48n2Deadline)

/-- Source: Lei 55-A/2010 [decreto] art. 48 n.º 1 e 3 (vigor 1900-01-01). The authorisations to legislate on municipal tax powers and to transfer the needed funds are for the year 2011. -/
def art48Authorised (year : Nat) : Bool := year == 2011

/-! ## Article 52 -/

/-- Source: Lei 55-A/2010 [decreto] art. 52 (vigor 1900-01-01). 0,1 % of the FEF of each mainland municipality is retained as own revenue of the DGAL (units of 10^-5 cent). -/
def art52Retention (mainlandMunicipality : Bool) (fef : Int) : Int :=
  if mainlandMunicipality then scaled fef 100 else 0

/-! ## Article 53 -/

/-- Source: Lei 55-A/2010 [decreto] art. 53 n.º 1 e 4 (vigor 2011-12-01). Net debt at 31 Dec 2011 may not exceed that at 31 Dec 2010; loans excepted by despacho are not counted and excepted amortisations are added back (a reading). -/
def art53n1Complies (debt2011 debt2010 exceptedLoans exceptedAmortisations : Int) : Bool :=
  decide (debt2011 - exceptedLoans + exceptedAmortisations ≤ debt2010)

/-- Source: Lei 55-A/2010 [decreto] art. 53 n.º 2 (vigor 2011-12-01). Ceiling on new medium and long-term loans of a municipality in 2011: the global amortisations (n.º 3, after correction) shared in proportion to available borrowing capacity, rounded down. -/
def art53n2Cap (globalAmortisations capacity totalCapacity : Int) : Int :=
  if totalCapacity ≤ 0 then 0 else globalAmortisations * capacity / totalCapacity

/-- Source: Lei 55-A/2010 [decreto] art. 53 n.º 2 (vigor 2011-12-01). New loans respect the ceiling,
not counting the loans that art. 39 n.º 5 to 7 of Lei 2/2007 takes out of the general limit. Art. 53
n.º 2 also leaves art. 39 n.º 1 untouched, but that is the ceiling of the short-term loans. -/
def art53n2Allowed (newLoans allowedByLei2_2007Art39 cap : Int) : Bool :=
  decide (newLoans - allowedByLei2_2007Art39 ≤ cap)

/-- A municipality's share never exceeds the global amount when its capacity is within the total. -/
theorem art53n2_cap_le (g c t : Int) (hg : 0 ≤ g) (hct : c ≤ t) : art53n2Cap g c t ≤ g := by
  unfold art53n2Cap
  split
  · omega
  · have ht : 0 < t := by omega
    exact Int.ediv_le_of_le_mul ht (Int.mul_le_mul_of_nonneg_left hct hg)

/-! ## Article 66 -/

/-- Source: Lei 55-A/2010 [decreto] art. 66 n.º 1 (vigor 1900-01-01). The establishments are ceded to the SCML for three years; end date = same day three years later (last day of the month if that day does not exist). -/
def art66CessionEnd (start : Date) : Date :=
  ⟨start.y + 3, start.m, min start.d (Date.daysInMonth (start.y + 3) start.m)⟩

/-- Source: Lei 55-A/2010 [decreto] art. 66 n.º 3 (vigor 1900-01-01). Within the three-year term the SCML succeeds the ISS in the leases and in the positions on social equipment in State or local-authority buildings. -/
def art66n3SCMLSucceeds (on start : Date) : Bool := decide (start ≤ on) && decide (on ≤ art66CessionEnd start)

/-- Source: Lei 55-A/2010 [decreto] art. 66 n.º 4 (vigor 1900-01-01). From 1 Jan 2011 until the effective start of the cession the ISS advances the running costs of the establishments (the SCML remaining responsible for them). -/
def art66n4IssAdvances (on start : Date) : Bool := decide (⟨2011, 1, 1⟩ ≤ on) && decide (on < start)

/-- A cession starting on 29 Feb 2012 ends on 28 Feb 2015. -/
theorem art66_leap_start : art66CessionEnd ⟨2012, 2, 29⟩ = ⟨2015, 2, 28⟩ := by decide

/-! ## Article 67 -/

/-- Source: Lei 55-A/2010 [decreto] art. 67 a) (vigor 1900-01-01). In 2011 the annual update of the IAS is suspended and the value stays EUR 419,22 (41922 cents); otherwise the updated value applies. -/
def art67aIAS (year : Nat) (updatedValue : Int) : Int := if year == 2011 then 41922 else updatedValue

/-- Source: Lei 55-A/2010 [decreto] art. 67 b) e c) (vigor 1900-01-01). In 2011 the annual update of pensions and social benefits is suspended: the amount is unchanged; otherwise the updated amount applies. -/
def art67bcPension (year : Nat) (current updated : Int) : Int := if year == 2011 then current else updated

/-- In 2011 no update of the IAS or of pensions can change the amount. -/
theorem art67_2011_frozen (u v c : Int) : art67aIAS 2011 u = 41922 ∧ art67bcPension 2011 c v = c := by
  simp [art67aIAS, art67bcPension]

/-! ## Article 72 -/

/-- Source: Lei 55-A/2010 [decreto] art. 72 n.º 1 (vigor 2011-12-01). Ceiling of loans and other active credit operations: EUR 5 543 221 764, net of restructuring or consolidation amounts. -/
def art72n1Limit : Int := 554322176400

/-- Source: Lei 55-A/2010 [decreto] art. 72 n.º 2 (vigor 2011-12-01). Additional ceiling for loans of the serviços e fundos autónomos: EUR 500 000 000, net of restructuring. -/
def art72n2Limit : Int := 50000000000

/-- Source: Lei 55-A/2010 [decreto] art. 72 n.º 1 e 2 (vigor 2011-12-01). Separate reading: each ceiling applies to its own group of operations (amounts net of restructuring). -/
def art72Separate (stateOps autonomousOps : Int) : Bool :=
  decide (stateOps ≤ art72n1Limit) && decide (autonomousOps ≤ art72n2Limit)

/-- Source: Lei 55-A/2010 [decreto] art. 72 n.º 2 (vigor 2011-12-01). Pooled reading of "acresce": one ceiling equal to the sum of both. -/
def art72Pooled (stateOps autonomousOps : Int) : Bool :=
  decide (stateOps + autonomousOps ≤ art72n1Limit + art72n2Limit)

/-- The separate reading implies the pooled one; the converse fails (State operations above its own ceiling). -/
theorem art72_separate_implies_pooled (s a : Int) (h : art72Separate s a = true) : art72Pooled s a = true := by
  simp only [art72Separate, art72Pooled, art72n1Limit, art72n2Limit, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-- The two readings differ when the State uses EUR 1 above its ceiling and the autonomous services use nothing. -/
theorem art72_readings_differ : art72Separate (art72n1Limit + 100) 0 = false ∧ art72Pooled (art72n1Limit + 100) 0 = true := by
  decide

/-! ## Article 75 -/

/-- Source: Lei 55-A/2010 [decreto] art. 75 (vigor 1900-01-01). The Government may meet the instalments of public-investment leasing contracts up to EUR 96 838 000. -/
def art75Within (instalments : Int) : Bool := decide (instalments ≤ 9683800000)

/-! ## Article 76 -/

/-- Last day for regularising the Treasury operations of n.º 1 and 7 (end of the 2012 budget year). -/
def art76Deadline : Date := ⟨2012, 12, 31⟩

/-- Source: Lei 55-A/2010 [decreto] art. 76 n.º 1 e 7 (vigor 1900-01-01). The Treasury operations for QCA III and QREN, and the social-security advances, must be regularised by the end of the 2012 budget year. -/
def art76Regularised (on : Date) : Bool := decide (on ≤ art76Deadline)

/-- Source: Lei 55-A/2010 [decreto] art. 76 n.º 2, 3 e 4 (vigor 1900-01-01). At each moment the advances (including those made up to 2010) may not exceed EUR 1 500 000 000 (FEDER, initiatives, Cohesion Fund) and EUR 430 000 000 (FEOGA, FEADER, IFOP, FEP); with the n.º 3 authorisation the two ceilings may be offset, so only the sum is bounded. -/
def art76n2Within (a b : Int) (compensationAuthorised : Bool) : Bool :=
  if compensationAuthorised then decide (a + b ≤ 150000000000 + 43000000000)
  else decide (a ≤ 150000000000) && decide (b ≤ 43000000000)

/-- Source: Lei 55-A/2010 [decreto] art. 76 n.º 6 (vigor 1900-01-01). Advance payments on account of EU transfers for the FSE programmes may not exceed EUR 200 000 000 at any moment, counting the advances since 2007. -/
def art76n6Within (advancesSince2007 : Int) : Bool := decide (advancesSince2007 ≤ 20000000000)

/-- Authorised compensation only widens what is allowed. -/
theorem art76_compensation_widens (a b : Int) (h : art76n2Within a b false = true) :
    art76n2Within a b true = true := by
  simp only [art76n2Within, if_true, Bool.false_eq_true, if_false, Bool.and_eq_true, decide_eq_true_eq] at *
  omega

/-! ## Article 79 -/

/-- Source: Lei 55-A/2010 [decreto] art. 79 n.º 1 (vigor 1900-01-01). The State may leave a company as a shareholder besides the CSC art. 240 n.º 1 grounds if its holding is at most 10 % of the capital, worth at most EUR 2500, with low liquidity, the company had negative results or paid no dividends in the last five years, and the holding came from forfeiture, succession, prescription or extinction of a shareholder (a), or from conversion of credits in a recovery or insolvency process (b). -/
def art79Exoneration (cscGround : Bool) (holding : Rate) (value : Int) (lowLiquidity negativeOrNoDividends5y : Bool)
    (originA originB : Bool) : Bool :=
  cscGround ||
    (decide (holding ≤ 10000) && decide (value ≤ 250000) && lowLiquidity && negativeOrNoDividends5y &&
      (originA || originB))

/-- A holding of exactly 10 % and exactly EUR 2500 is still within the n.º 1 limits. -/
theorem art79_limits_inclusive : art79Exoneration false 10000 250000 true true true false = true := by decide

/-- A holding above 10 % is not covered by n.º 1 (it needs a CSC ground). -/
theorem art79_above_10pct (h : Rate) (hh : 10000 < h) (v : Int) (l n a b : Bool) :
    art79Exoneration false h v l n a b = false := by
  simp [art79Exoneration, Int.not_le.mpr hh]

/-! ## Article 80 -/

/-- Net annual flows of guarantees in 2011, by group (cents). -/
structure Art80Flows where
  /-- State guarantees under n.º 1 (EU operations of n.º 2 excluded). -/
  state : Int
  /-- State credit-insurance, financial-credit, bond and investment-insurance guarantees (n.º 3). -/
  creditInsurance : Int
  /-- State guarantees to the Fundo de Contragarantia Mútuo (n.º 4). -/
  fcm : Int
  /-- Guarantees granted by other public-law entities (n.º 5). -/
  otherPublic : Int

/-- Source: Lei 55-A/2010 [decreto] art. 80 n.º 1, 3, 4 e 5 (vigor 1900-01-01). Ceilings of the net annual flows of guarantees in 2011: EUR 5 500 000 000 (State), plus EUR 1 600 000 000 (credit insurance), plus EUR 215 000 000 (Fundo de Contragarantia Mútuo), and EUR 10 000 000 for other public-law entities; each group checked separately. -/
def art80Within (f : Art80Flows) : Bool :=
  decide (f.state ≤ 550000000000) && decide (f.creditInsurance ≤ 160000000000) &&
    decide (f.fcm ≤ 21500000000) && decide (f.otherPublic ≤ 1000000000)

/-- Total State guarantee capacity in 2011 (n.º 1 + 3 + 4): EUR 7 315 000 000. -/
theorem art80_state_total_max (f : Art80Flows) (h : art80Within f = true) :
    f.state + f.creditInsurance + f.fcm ≤ 731500000000 := by
  simp only [art80Within, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ## Article 81 -/

/-- Economic classifications whose balances may be used (n.º 1). -/
inductive Art81Rubric
  | currentTransfers
  | subsidies
  | financialAssets
  | otherCurrentExpenses
  | other
  deriving DecidableEq

/-- Last day for paying expenses with balances (and closing the special account), art. 81 n.º 1 e 2. -/
def art81PayDeadline : Date := ⟨2012, 2, 15⟩

/-- Source: Lei 55-A/2010 [decreto] art. 81 n.º 1 (vigor 1900-01-01). Balances of chapter 60 of the Ministry of Finance (four listed classifications) may be used for expenses payable by 15 Feb 2012 if the obligation arose by 31 Dec 2011 and the amount was then known or estimable. -/
def art81n1CanUse (rubric : Art81Rubric) (chapter60Finance : Bool) (payable obligationArose : Date)
    (amountKnownOrEstimable : Bool) : Bool :=
  decide (rubric ≠ .other) && chapter60Finance && decide (payable ≤ art81PayDeadline) &&
    decide (obligationArose ≤ ⟨2011, 12, 31⟩) && amountKnownOrEstimable

/-- Source: Lei 55-A/2010 [decreto] art. 81 n.º 2 (vigor 1900-01-01). The special account holding the amounts must be closed by 15 Feb 2012. -/
def art81n2AccountClosedInTime (closed : Date) : Bool := decide (closed ≤ art81PayDeadline)

/-! ## Articles 84 and 85 -/

/-- Source: Lei 55-A/2010 [decreto] art. 84 (vigor 2011-12-01). The Government may increase the overall direct net debt by at most EUR 22 479 000 000. -/
def art84Within (increase : Int) : Bool := decide (increase ≤ 2247900000000)

/-- Source: Lei 55-A/2010 [decreto] art. 85 n.º 1 a) (vigor 1900-01-01). The IHRU may borrow up to EUR 20 000 000 to finance its active operations. -/
def art85n1aWithin (loans : Int) : Bool := decide (loans ≤ 2000000000)

/-- Source: Lei 55-A/2010 [decreto] art. 85 n.º 2 (vigor 1900-01-01). The IHRU loans of n.º 1 a) count towards the global ceiling of art. 84: the increase of net debt counted is the other increase plus those loans. -/
def art85n2CountedIncrease (otherIncrease ihruLoans : Int) : Int := otherIncrease + ihruLoans

/-- Source: Lei 55-A/2010 [decreto] art. 85 n.º 1 b) (vigor 1900-01-01). The IHRU may use the loans taken under art. 110 n.º 1 a) of Lei 67-A/2007 for urban rehabilitation by municipalities and rehabilitation companies and for recovering degraded housing. -/
def art85n1bPurposeOk (forMunicipalRehabilitation forDegradedHousing : Bool) : Bool :=
  forMunicipalRehabilitation || forDegradedHousing

/-- Every euro the IHRU borrows under art. 85 reduces the room left under art. 84. -/
theorem art85_reduces_room (o i : Int) (hi : 0 ≤ i) (h : art84Within (art85n2CountedIncrease o i) = true) :
    o ≤ 2247900000000 := by
  simp only [art84Within, art85n2CountedIncrease, decide_eq_true_eq] at h
  omega

end Law.Acts.Lei_55_A_2010.P011
