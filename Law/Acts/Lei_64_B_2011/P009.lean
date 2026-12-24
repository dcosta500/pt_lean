import Law.Common
import Law.Prazos.Auxiliares

/-!
# Lei n.º 64-B/2011 (Orçamento do Estado para 2012), batch 009

## Articles formalized
Art. 3 (cativações: 12,5 % of national investment, 2,5 % of operating budgets, the rubrica table of n.º 3, the
exceptions of n.º 4, descativação, redistribution, project choice, AR/PR); art. 5 (share of the proceeds of sale of
State real estate that may be earmarked, and the remainder); art. 7-A (EUR 803 M ceiling for the MEE capital);
art. 9 (EUR 6 M Polis Litoral); art. 10 (suspension of reorganisations and creation of services until 31 Dec 2012);
art. 12 (budget-change authorisations, EUR 7 M Porta 65); art. 15 (30 % cut of transfers to foundations in 2012);
art. 18 (EUR 12 M of Turismo de Portugal balances); art. 20 (articles of Lei 55-A/2010 kept in force, 6 % cut of the
abono de representação, adaptation deadlines, reporting duty of pensions, CES 25 %/50 %); art. 25 (suspension of
the holiday and Christmas subsidies of pensioners, formula 1320 - 1,2 x pension, subvenções); art. 33 (compensatory
rest); art. 45 (regional recruitment control, 2 % reduction); art. 46 (local-authority recruitment control); art. 47
(15 % cut of local dirigentes); art. 48 (1 %/2 %/3 % staff reduction of local authorities); art. 49 (FCT, 80 hires, EUR
3 571 500). No article is triaged.

## Modelling choices and readings
* Money is `Cents`, percentages are `Rate` in milli-percent, `x * rate` is in units of 10^-5 cent (`scaled`).
  Nothing is rounded unless said. Amounts of the statute in euros are converted (EUR 803 000 000 = 80 300 000 000 cents).
* A period for an act that ends on a Sunday or holiday passes to the next working day (Código
  Civil, art. 279 e), `passaFim`): art. 20 n.º 11, art. 46 n.os 3 and 7, art. 47 n.º 1 and the
  information of art. 48. A failure to act only exists after the last day (`emFalta`).
* Art. 3: the amounts passed to the functions are the amounts to which the rate applies; the n.º 4 exceptions are `Bool`
  flags on the item (the whole item is exempt). The n.º 4 exceptions refer to "n.os 1 e 3", so the 2,5 % reserve of n.º 2 is
  never exempt. Exception c) can only matter for rubrica 020220 (n.º 3 b)/c)).
* Art. 3 n.º 4 a): own revenue is exempt only in the budgets of the bodies listed (autonomous
  services and funds of education and science, State laboratories, other public research
  institutions). Another reading exempts all own revenue and lets the list qualify only the FCT
  transfers; it leaves b), which exempts the FRI's own revenue, with little to do.
* Art. 5: the caps (50 %, 75 %, 100 %) are caps on the share allocated; purposes are `Bool` inputs. n.º 7 lets the finance
  member fix higher percentages in exceptional cases for n.º 1, 2 and 4, with no upper figure in the text; it is modelled as
  lifting the cap to 100 % of the proceeds. The remainder is State revenue (n.º 5).
* Art. 15: 30 % of the amount budgeted "ao abrigo da Lei n.º 3-B/2010"; "mais de 50 %" is strict; exact results in `scaled` units.
* Art. 18: "por conta do seu saldo de gerência e até ao montante de" is read as a ceiling of EUR 12 M; the text does not
  say the use cannot exceed the balance, so that is not required.
* Art. 20: n.º 15 CES is applied to one amount compared with 12 and 18 times the IAS (both given in the same period unit);
  n.º 2: 6 % cut applied to the amount that remains (the interaction with art. 19 of Lei 55-A/2010 is not in the text);
  n.º 4 and 8 forbid effects before the cut-off date; n.º 4 literally says "data anterior àquela" (31 Dec 2012), so
  31 Dec 2012 itself is allowed. The vigência of n.º 7 and 8 is an input. n.º 6, 9, 16 only say how this article relates to
  art. 24 and 35 of Lei 55-A/2010 and to instruments of collective regulation and are not modelled.
* Art. 25 n.º 2: another reading takes «Os aposentados» as everyone of n.º 1 (reformados,
  pré-aposentados and equiparados too), who would then pass `aposentado := true`.
* Art. 25: the formula 1320 - 1,2 x pension is applied in tenths of a cent. Two readings are modelled: `Each` (the formula is
  the value of each of the two subsidies) and `Total` (it is the total of both). `art25_each_continuous_at_600` and
  `art25_total_cliff_at_600` show where they differ; the statute does not decide. n.º 2 speaks of "aposentados" only, n.º 1
  of "aposentados, reformados, pré-aposentados ou equiparados"; the flag `aposentado` therefore leaves other beneficiaries
  between EUR 600 and EUR 1100 with the full subsidies. n.º 3 (subvenções): the reduction percentage is that of a pension of
  the same annual value (given as input), taking 14 payments a year, rounded down to a milli-percent.
* Art. 33: only the entitlement, the 1-to-3 working days window and who sets the day are modelled
  (n.º 6, 8 not: the rest cannot be paid with surcharge instead, except the n.º 4 choice; the regime
  is imperative). Of the exceptions of RCTFP art. 138 (`Art138Exception`), n.os 2 and 3 take away
  the rest of n.º 2; n.os 4 and 5 only hold if a collective instrument secures «os correspondentes
  descansos compensatórios», and it is that rest that is due.
  "Num dos três dias úteis seguintes" means 1 to 3 working days after. When n.º 5 applies (at most
  two hours, unforeseen absence) it is read as the specific rule that wins over the full day of
  n.º 3. Outside the PAEF, for persons not covered by n.º 1 and for health careers (n.º 9) the
  article does not apply (`none`): their general or special regime, not modelled, stays.
* Art. 45 n.º 3 e), 46 n.º 2 e): the 2 % reduction is on the staff at the end of the previous year
  (art. 45).
* Art. 48: the three groups a), b), c) are tested in the order a), c), b). A staff of zero in 2008 falls in c) (kept). n.º 3: the cut equals the saving of the full reduction required by n.º 1, not just of the shortfall (the other
  reading); the saving per worker is an input. n.º 5 education staff is deducted from the three headcounts.
* Art. 48 n.º 1 is a headcount at the close of the 3rd quarter, 30 September 2012, a Sunday, and
  does not move. The information of n.os 2 and 4 is a duty to report, and its limit passes to 1
  October. Another reading keeps 30 September for it too.
* Art. 49: "desde que devidamente cabimentado" is a flag; the opinion of the finance member is never required.

## Findings
None.

## Observations that are not findings
* Art. 45 n.º 4 refers to «alínea e) do n.º 2» and n.º 5 to «alínea d) do mesmo número» (n.º 2),
  but n.º 2 has no alíneas: both are in n.º 3. Read as n.º 3.

## Left out
Art. 3 n.º 5 is only a flag; art. 5 n.º 6 (rights preserved); art. 10 n.º 4, art. 12 n.º 1 and 3 are authorisations without
a figure and are reduced to their conditions; art. 20 n.º 1 is a table of article numbers only; art. 45 n.º 1, 2 (memoranda);
art. 46 n.º 5, 6, 8, 9 (relationship to other laws).
-/

namespace Law.Acts.Lei_64_B_2011.P009

open Law
open Law.Prazos (addMonths emFalta passaFim)

/-! ## Article 3 -/

/-- Funding flags of an item subject to cativação (art. 3 n.º 4). -/
structure Art3Funding where
  /-- n.º 4 a): financed with own revenue (incl. FCT transfers). -/
  ownRevenue : Bool
  /-- n.º 4 a): inscribed in the budget of an autonomous service or fund of education or science,
  of a State laboratory or of another public research institution. -/
  listedBody : Bool
  /-- n.º 4 b): financed with own revenue of the FRI transferred to the Ministry of Foreign Affairs. -/
  friRevenue : Bool
  /-- n.º 4 c): the dotação of rubrica 020220 is allocated to legal aid (apoio judiciário). -/
  judicialAid : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 4 a) e b) (vigor 2012-05-15). Exempt revenue: own
revenue in the budget of a listed body, or own revenue of the FRI. -/
def art3n4RevenueExempt (f : Art3Funding) : Bool :=
  (f.ownRevenue && f.listedBody) || f.friRevenue

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 4 (vigor 2012-05-15). Exception from the cativação of
n.º 1 and 3: the revenue of a) or b), or legal aid in rubrica 020220. -/
def art3n4Exempt (code : Nat) (f : Art3Funding) : Bool :=
  art3n4RevenueExempt f || (code == 20220 && f.judicialAid)

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 1 (vigor 2012-05-15). 12,5 % of national-financed
investment spending is cativo, unless the n.º 4 a) or b) exception applies. -/
def art3n1Cativo (nationalInvestment : Cents) (f : Art3Funding) : Int :=
  if art3n4RevenueExempt f then 0 else scaled nationalInvestment 12500

/-- Own revenue of a body that is not listed stays cativo. -/
example : art3n1Cativo 1000 ⟨true, false, false, false⟩ = 1000 * 12500 ∧
    art3n1Cativo 1000 ⟨true, true, false, false⟩ = 0 := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 2 (vigor 2012-05-15). The reserve rubrica equals 2,5 % of the operating funds of central administration services; the n.º 4 exceptions do not refer to n.º 2. -/
def art3n2Cativo (operatingTotal : Cents) : Int := scaled operatingTotal 2500

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 3 (vigor 2012-05-15). Cativação rate by rubrica code (020201 is written 20201): a) 10 %, b) 20 %, c) 30 %, d) 60 %; none for other rubricas. -/
def art3n3Rate (code : Nat) : Option Rate :=
  if [20201, 20202, 20203, 20209].contains code then some 10000
  else if [20102, 20108, 20112, 20113, 20114, 20121, 20216, 20217].contains code then some 20000
  else if [20213, 20220, 20225].contains code then some 30000
  else if code == 20214 then some 60000
  else none

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 3 (vigor 2012-05-15). Amount cativo on the initial dotação of a rubrica of the operating budget of a serviço integrado or serviço e fundo autónomo, after the n.º 4 exceptions. -/
def art3n3Cativo (code : Nat) (initialDotation : Cents) (f : Art3Funding) : Int :=
  match art3n3Rate code with
  | none => 0
  | some r => if art3n4Exempt code f then 0 else scaled initialDotation r

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 5 (vigor 2012-05-15). Transfers from the Assembleia da República budget to entities with financial or administrative autonomy are covered by the cativações. -/
def art3n5Covered (fromAssembly toAutonomousEntity : Bool) : Bool := fromAssembly && toAutonomousEntity

/-- Entities for n.º 6 and 9. -/
inductive Art3Entity
  | assembly
  | presidency
  | other
  deriving DecidableEq

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 6 e n.º 9 (vigor 2012-05-15). Descativação (or reallocation to rubricas under cativação): only for exceptional reasons with authorisation of the finance member; for the Assembleia and the Presidência it is for their own organs. -/
def art3n6Descativation (e : Art3Entity) (exceptionalReason financeAuthorised ownOrganDecides : Bool) : Bool :=
  match e with
  | .other => exceptionalReason && financeAuthorised
  | _ => ownOrganDecides

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 7 (vigor 2012-05-15). Redistribution of the cativação among serviços integrados and autonomous services requires staying within the ministry and a despacho of its member of Government. -/
def art3n7Redistribution (sameMinistry despachoOfMinister : Bool) : Bool := sameMinistry && despachoOfMinister

/-- Project kinds for n.º 8. -/
inductive ProjectKind
  | nonCofinanced
  | cofinancedNotSubmitted
  | cofinancedSubmitted

/-- Source: Lei 64-B/2011 [decreto] art. 3 n.º 8 (vigor 2012-05-15). Cativo on projects falls on non-cofinanced projects or, if that is not possible, on the national counterpart of cofinanced projects not yet submitted to tender. -/
def art3n8Eligible (k : ProjectKind) (nonCofinancedPossible : Bool) : Bool :=
  match k with
  | .nonCofinanced => true
  | .cofinancedNotSubmitted => !nonCofinancedPossible
  | .cofinancedSubmitted => false

theorem art3n3Rate_le (code : Nat) (r : Rate) (h : art3n3Rate code = some r) : r ≤ 60000 := by
  unfold art3n3Rate at h
  repeat' split at h
  all_goals (first | (simp at h; done) | (simp at h; subst h; decide))

/-- Every rubrica of the n.º 3 table is cativo for at most 60 % of the dotação. -/
theorem art3n3_cativo_le_60 (code : Nat) (d : Int) (f : Art3Funding) (hd : 0 ≤ d) :
    art3n3Cativo code d f ≤ d * 60000 := by
  unfold art3n3Cativo
  cases h : art3n3Rate code with
  | none => simp; omega
  | some r =>
    have hr := art3n3Rate_le code r h
    simp only [scaled]
    split
    · omega
    · exact Int.mul_le_mul_of_nonneg_left hr hd |> fun h => by simpa [Int.mul_comm] using h

/-- Legal-aid money in rubrica 020220 is never cativo. -/
theorem art3n3_judicial_aid_exempt (d : Cents) (own listed fri : Bool) :
    art3n3Cativo 20220 d ⟨own, listed, fri, true⟩ = 0 := by
  simp [art3n3Cativo, art3n3Rate, art3n4Exempt]

/-- The n.º 4 exceptions cannot reduce the 2,5 % reserve of n.º 2: it has no exception input. -/
theorem art3n2_is_exact (t : Cents) : art3n2Cativo t = t * 2500 := rfl

/-! ## Article 5 -/

/-- The paragraph of art. 5 under which the proceeds are earmarked. -/
inductive Art5Regime
  | n1General
  | n2Ministry
  | n3TurismoDePortugal
  | n4InteriorSecurity
  deriving DecidableEq

/-- Source: Lei 64-B/2011 [decreto] art. 5 n.º 1, 2, 3 e 4 (vigor 1900-01-01). Maximum share of the proceeds that can be earmarked: 50 %, 75 %, 100 %, 75 %. -/
def art5MaxShare : Art5Regime → Rate
  | .n1General => 50000
  | .n2Ministry => 75000
  | .n3TurismoDePortugal => 100000
  | .n4InteriorSecurity => 75000

/-- Inputs for an earmarking decision. -/
structure Art5Case where
  regime : Art5Regime
  /-- Proceeds of sale or encumbrance. -/
  proceeds : Int
  /-- Amount earmarked. -/
  allocated : Int
  /-- The purpose is one listed in the paragraph (n.º 1: investment or a) to d); n.º 2 a) to e); n.º 3; n.º 4). -/
  purposeOk : Bool
  /-- n.º 2 and 4 require a despacho of the finance member. -/
  financeDespacho : Bool
  /-- n.º 7: exceptional, duly justified case in which the finance member fixes a higher percentage. -/
  exceptional : Bool
  /-- n.º 7: the proceeds go to investment, acquisition, rehabilitation or construction of premises of the services. -/
  investmentPurposeN7 : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 5 n.º 7 (vigor 1900-01-01). Higher percentage in exceptional cases for n.º 1, 2 and 4 (not n.º 3, already 100 %); read as lifting the cap to 100 %. -/
def art5n7Applies (c : Art5Case) : Bool :=
  c.regime != .n3TurismoDePortugal && c.exceptional && c.investmentPurposeN7 && c.financeDespacho

/-- Source: Lei 64-B/2011 [decreto] art. 5 n.º 1 a 4 e 7 (vigor 1900-01-01). The earmarking is valid if it respects the purpose, the despacho where required, and the percentage cap (or the n.º 7 exception). -/
def art5Valid (c : Art5Case) : Bool :=
  let despachoOk := match c.regime with
    | .n1General => true
    | .n3TurismoDePortugal => true
    | _ => c.financeDespacho
  let cap := if art5n7Applies c then 100000 else art5MaxShare c.regime
  decide (0 ≤ c.allocated) && decide (c.allocated ≤ c.proceeds) &&
    decide (c.allocated * 100000 ≤ c.proceeds * cap) &&
    despachoOk && (c.purposeOk || art5n7Applies c)

/-- Source: Lei 64-B/2011 [decreto] art. 5 n.º 5 (vigor 1900-01-01). What is not earmarked is State revenue. -/
def art5StateRevenue (c : Art5Case) : Int := c.proceeds - c.allocated

/-- Under n.º 1 without the n.º 7 exception, at least half of the proceeds goes to the State. -/
theorem art5_n1_state_gets_half (c : Art5Case) (hr : c.regime = .n1General) (hn : art5n7Applies c = false)
    (h : art5Valid c = true) : c.proceeds ≤ 2 * art5StateRevenue c := by
  have : c.allocated * 100000 ≤ c.proceeds * 50000 := by
    unfold art5Valid at h
    simp [hr, hn, art5MaxShare] at h
    omega
  unfold art5StateRevenue
  omega

/-- Under n.º 3 the whole proceeds can be earmarked (nothing is left for the State). -/
theorem art5_n3_can_take_all (p : Int) (hp : 0 ≤ p) :
    art5Valid ⟨.n3TurismoDePortugal, p, p, true, false, false, false⟩ = true := by
  simp [art5Valid, art5n7Applies, art5MaxShare]
  omega

/-! ## Articles 7-A, 9, 12, 18 (authorisation ceilings) -/

/-- Source: Lei 64-B/2011 [decreto] art. 7-A (vigor 2012-05-15). Ceiling of the Government authorisation to subscribe capital of the European Stability Mechanism: EUR 803 000 000. -/
def art7ACeiling : Cents := 80300000000

/-- Source: Lei 64-B/2011 [decreto] art. 7-A (vigor 2012-05-15). A subscription is authorised if it does not exceed the ceiling. -/
def art7AAuthorised (quota : Cents) : Bool := decide (quota ≤ art7ACeiling)

/-- Source: Lei 64-B/2011 [decreto] art. 9 (vigor 1900-01-01). MAMAOT may allocate parts of the share capital of the Polis Litoral companies to pay debts of the Polis programmes, with authorisation of the finance member, up to EUR 6 000 000. -/
def art9Allowed (amount : Cents) (financeAuthorisation : Bool) : Bool :=
  financeAuthorisation && decide (amount ≤ 600000000)

/-- Reason of a budget change under art. 12 n.º 1 to 3. -/
inductive Art12Cause
  | organicChange
  | fundsExecution
  | qcaIIIClosure
  deriving DecidableEq

/-- Source: Lei 64-B/2011 [decreto] art. 12 n.º 1 a 3 (vigor 2012-05-15). Budget changes across programmes are authorised when needed for the cause; for QREN, PROMAR, PRODER and PRRN (n.º 2) a proposal of the finance member is required. -/
def art12n1to3Allowed (cause : Art12Cause) (necessary financeProposal : Bool) : Bool :=
  necessary && (cause != .fundsExecution || financeProposal)

/-- Source: Lei 64-B/2011 [decreto] art. 12 n.º 4 (vigor 2012-05-15). Change between programme P003 (Porta 65 Jovem) and P010, by despacho of the finance member, up to EUR 7 000 000. -/
def art12n4Allowed (amount : Cents) (despachoFinance betweenP003AndP010 : Bool) : Bool :=
  despachoFinance && betweenP003AndP010 && decide (amount ≤ 700000000)

/-- Source: Lei 64-B/2011 [decreto] art. 18 (vigor 1900-01-01). Turismo de Portugal may use gaming revenue, on account of its balance, up to EUR 12 000 000. -/
def art18Allowed (amount : Cents) (fromGamingRevenue : Bool) : Bool :=
  fromGamingRevenue && decide (amount ≤ 1200000000)

/-! ## Article 10 -/

/-- Last day of the suspension and of the creation restriction: 31 December 2012. -/
def art10End : Date := ⟨2012, 12, 31⟩

/-- Source: Lei 64-B/2011 [decreto] art. 10 n.º 1 (vigor 1900-01-01). A reorganisation of public services on date `d` is suspended up to 31 Dec 2012 unless it is part of the transversal reduction of dirigentes/structures, reduces spending, or improves the operational efficacy of security forces. -/
def art10n1Suspended (d : Date) (transversalReduction reducesSpending improvesSecurityForces : Bool) : Bool :=
  decide (d ≤ art10End) && !(transversalReduction || reducesSpending || improvesSecurityForces)

/-- Source: Lei 64-B/2011 [decreto] art. 10 n.º 2 (vigor 1900-01-01). Creation of services up to 31 Dec 2012 only if compensated by extinction or rationalisation in the same ministry with lower spending. -/
def art10n2CreationAllowed (d : Date) (compensated sameMinistry spendingFalls : Bool) : Bool :=
  decide (art10End < d) || (compensated && sameMinistry && spendingFalls)

/-- Source: Lei 64-B/2011 [decreto] art. 10 n.º 3 (vigor 1900-01-01). No increase in the number of dirigentes during the period unless spending falls. -/
def art10n3DirigentesAllowed (d : Date) (before after : Nat) (spendingFalls : Bool) : Bool :=
  decide (art10End < d) || decide (after ≤ before) || spendingFalls

/-- Source: Lei 64-B/2011 [decreto] art. 10 n.º 4 (vigor 1900-01-01). Budget changes needed to apply n.º 1 to 3 are authorised whatever the organic and functional classification. -/
def art10n4Authorised (neededForN1to3 : Bool) : Bool := neededForN1to3

/-- Areas whose members sign the despacho of art. 10 n.º 5. -/
inductive Art10Area
  | finance | economy | employment | agriculture | sea | environment | landPlanning

/-- Source: Lei 64-B/2011 [decreto] art. 10 n.º 5 (vigor 1900-01-01). CCDR to MAMAOT budget changes need a despacho of the members responsible for all seven areas. -/
def art10n5Authorised (signed : Art10Area → Bool) (betweenCcdrAndMamaot : Bool) : Bool :=
  betweenCcdrAndMamaot &&
    [Art10Area.finance, .economy, .employment, .agriculture, .sea, .environment, .landPlanning].all signed

/-- After 31 Dec 2012 the creation restriction is lifted. -/
theorem art10n2_free_after_2012 (d : Date) (h : art10End < d) (a b c : Bool) :
    art10n2CreationAllowed d a b c = true := by
  simp [art10n2CreationAllowed, h]

/-! ## Article 15 -/

/-- Foundations of art. 15 n.º 2. -/
inductive Foundation
  | iscteFoundation
  | portoUniversity
  | aveiroUniversity
  | other
  deriving DecidableEq

/-- Source: Lei 64-B/2011 [decreto] art. 15 n.º 2 (vigor 1900-01-01). The three exempt foundations. -/
def art15Exempt : Foundation → Bool
  | .other => false
  | _ => true

/-- Source: Lei 64-B/2011 [decreto] art. 15 n.º 1 (vigor 1900-01-01). In 2012 transfers to foundations financed by more than 50 % from the State budget are cut by 30 % of the budgeted value (result in `scaled` units, so a transfer unchanged is `budgeted * 100000`). -/
def art15Transfer (year : Nat) (f : Foundation) (stateShare : Rate) (budgeted : Cents) : Int :=
  if year = 2012 && decide (50000 < stateShare) && !art15Exempt f then scaled budgeted 70000
  else scaled budgeted 100000

/-- Exactly 50 % of State financing is not enough for the cut, 50,001 % is. -/
theorem art15_threshold_strict (b : Cents) :
    art15Transfer 2012 .other 50000 b = b * 100000 ∧ art15Transfer 2012 .other 50001 b = b * 70000 := by
  simp [art15Transfer, art15Exempt, scaled]

/-- The exempt foundations never lose anything. -/
theorem art15_exempt_unchanged (y : Nat) (f : Foundation) (s : Rate) (b : Cents) (h : art15Exempt f = true) :
    art15Transfer y f s b = b * 100000 := by
  simp [art15Transfer, h, scaled]

/-! ## Article 20 -/

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 1 (vigor 1900-01-01). Lei 55-A/2010 provisions that
this n.º keeps in force, only «durante o ano de 2012»: arts 19, 23, 25, 26, 28, 35, 40, 43, 45,
art. 24 n.º 1 to 7 and 11 to 16, art. 162 n.º 2 and 3. -/
def art20n1KeptInForce (year article number : Nat) : Bool :=
  year == 2012 &&
    ([19, 23, 25, 26, 28, 35, 40, 43, 45].contains article ||
    (article == 24 && ((1 ≤ number && number ≤ 7) || (11 ≤ number && number ≤ 16))) ||
    (article == 162 && (number == 2 || number == 3)))

example : art20n1KeptInForce 2012 19 1 = true ∧ art20n1KeptInForce 2013 19 1 = false := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 2 (vigor 1900-01-01). The monthly abono de representação is reduced by 6 % (in `scaled` units), without prejudice to the art. 19 reductions. -/
def art20n2Abono (abono : Cents) : Int := scaled abono 94000

/-- Entities that adapt the pay reductions in public enterprises (n.º 3). -/
inductive Art20Adapter
  | financeMember
  | regionalExecutive
  | localExecutive
  deriving DecidableEq

/-- Kinds of public enterprise sector. -/
inductive EnterpriseSector
  | state
  | regional
  | local

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 3 (vigor 1900-01-01). Who makes the adaptations of the pay reductions: finance member for State enterprises, the executive bodies for regional and local ones. -/
def art20n3Adapter : EnterpriseSector → Art20Adapter
  | .state => .financeMember
  | .regional => .regionalExecutive
  | .local => .localExecutive

/-- Pay-position changes: effect date after the cut-off (used by n.º 4 and 8). A change occurring after `cutoff` cannot take effect before it. -/
def noEarlierEffect (cutoff occurs retro : Date) : Date :=
  if cutoff < occurs && retro < cutoff then cutoff else retro

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 4 (vigor 1900-01-01). Changes of pay position occurring after 31 Dec 2012 cannot take effect before that date. -/
def art20n4Effect (occurs retro : Date) : Date := noEarlierEffect art10End occurs retro

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 5 (vigor 1900-01-01). Service time rendered under art. 24 of Lei 55-A/2010 does not count for promotion, progression or pay-position changes. -/
def art20n5Counts (servedUnderArt24 : Bool) : Bool := !servedUnderArt24

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 7 (vigor 1900-01-01). A pay change caused by degrees, titles or training required by career rules is suspended while the article is in force. -/
def art20n7Suspended (articleInForce changesPay : Bool) : Bool := articleInForce && changesPay

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 8 (vigor 1900-01-01). The suspended changes cannot take effect before the end of the article's vigência once it ceases. -/
def art20n8Effect (cessation occurs retro : Date) : Date := noEarlierEffect cessation occurs retro

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 10 (vigor 1900-01-01). The adaptation procedure covers all public-law bodies of regulation, supervision or control, if compatible with EU independence guarantees; deadline 31 Dec 2012. -/
def art20n10Covered (regulatoryBody compatibleWithEUIndependence : Bool) : Bool :=
  regulatoryBody && compatibleWithEUIndependence

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 10 (vigor 1900-01-01). The adaptation must be concluded by 31 Dec 2012. -/
def art20n10OnTime (concluded : Date) : Bool := decide (concluded ≤ art10End)

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 11 (vigor 1900-01-01). Dirigentes present a proposal
of amendment of the statutes within 180 days of the entry into force; an end on a Sunday or holiday
passes to the next working day. -/
def art20n11Deadline (entryIntoForce : Date) : Date := passaFim (entryIntoForce.addDays 180)

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 11 e 12 (vigor 1900-01-01). On `today`, the last
day has passed without a proposal: disciplinary liability and ground to end the comissão de
serviço. -/
def art20n12Liable (entryIntoForce today : Date) (submitted : Option Date) : Bool :=
  emFalta (art20n11Deadline entryIntoForce) today submitted

/-- The 180th day after 3 January 2012 is Sunday, 1 July: the last day is the 2nd. -/
example : art20n12Liable ⟨2012, 1, 3⟩ ⟨2012, 7, 3⟩ (some ⟨2012, 7, 2⟩) = false ∧
    art20n12Liable ⟨2012, 1, 3⟩ ⟨2012, 7, 2⟩ none = false ∧
    art20n12Liable ⟨2012, 1, 3⟩ ⟨2012, 7, 3⟩ none = true := by
  decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 13 (vigor 1900-01-01). Any public entity paying pensions or similar benefits must report monthly the amounts paid per beneficiary to the CGA. -/
def art20n13Complies (paysPensions reportedThisMonth : Bool) : Bool := !paysPensions || reportedThisMonth

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 14 (vigor 1900-01-01). Failure to report makes the head of the entity jointly liable with the beneficiary for the amounts wrongly paid by the CGA. -/
def art20n14JointLiability (reportedOnTime : Bool) (wronglyPaid : Cents) : Cents :=
  if reportedOnTime then 0 else wronglyPaid

/-- Source: Lei 64-B/2011 [decreto] art. 20 n.º 15 (vigor 1900-01-01). Contribuição extraordinária de solidariedade (in `scaled` units): 25 % on the part above 12 IAS up to 18 IAS, 50 % on the part above 18 IAS. -/
def art20n15Ces (amount ias : Int) : Int :=
  scaled (max 0 (min amount (18 * ias) - 12 * ias)) 25000 + scaled (max 0 (amount - 18 * ias)) 50000

/-- The CES is zero up to 12 IAS. -/
theorem art20n15_zero_up_to_12ias (a ias : Int) (h : a ≤ 12 * ias) (hi : 0 ≤ ias) :
    art20n15Ces a ias = 0 := by
  unfold art20n15Ces scaled; omega

/-- The CES is monotone in the amount. -/
theorem art20n15_monotone (a b ias : Int) (hab : a ≤ b) (hi : 0 ≤ ias) :
    art20n15Ces a ias ≤ art20n15Ces b ias := by
  unfold art20n15Ces scaled
  omega

/-- No cliff: the amount after the CES never decreases when the gross amount grows (marginal rates are 25 % and 50 %). -/
theorem art20n15_net_monotone (a b ias : Int) (hab : a ≤ b) (hi : 0 ≤ ias) :
    a * 100000 - art20n15Ces a ias ≤ b * 100000 - art20n15Ces b ias := by
  unfold art20n15Ces scaled
  omega

/-- The two brackets meet at 18 IAS: the CES there is 25 % of 6 IAS. -/
theorem art20n15_at_18ias (ias : Int) (hi : 0 ≤ ias) :
    art20n15Ces (18 * ias) ias = 6 * ias * 25000 := by
  unfold art20n15Ces scaled; omega

/-! ## Article 25 -/

/-- Reading of the formula `1320 - 1,2 x pensão` of n.º 2. -/
inductive Art25Reading
  | each
  | total
  deriving DecidableEq

/-- Source: Lei 64-B/2011 [decreto] art. 25 n.º 1 e 2 (vigor 2012-05-15). Amount (tenths of a cent) of the two subsidies together for a monthly pension in cents: above EUR 1100 nothing, from EUR 600 to EUR 1100 (aposentados) the formula, otherwise the full 2 months; art. 25 n.º 6: the indemnity benefits of the disabled military are not touched. -/
def art25Paid (r : Art25Reading) (paefInForce aposentado militaryDisabilityIndemnity : Bool) (pension : Cents) : Int :=
  let full := 20 * pension
  let formula := 1320000 - 12 * pension
  if !paefInForce || militaryDisabilityIndemnity then full
  else if 110000 < pension then 0
  else if aposentado && 60000 ≤ pension then
    (match r with
     | .each => 2 * formula
     | .total => formula)
  else full

/-- Source: Lei 64-B/2011 [decreto] art. 25 n.º 5 (vigor 2012-05-15). The suspended amount paid by public pension payers must be handed to the CGA in full, with no deduction or tax. -/
def art25n5Handover (suspended : Cents) (publicPayer : Bool) : Cents := if publicPayer then suspended else 0

/-- Source: Lei 64-B/2011 [decreto] art. 25 n.º 3 (vigor 2012-05-15). Reduction (milli-percent, rounded down) of the monthly subvenção: the one that the pension of equal annual value (input, cents) suffers from n.º 1 and 2, with 14 payments a year. -/
def art25n3Reduction (r : Art25Reading) (equivalentPension : Cents) : Rate :=
  if 0 < equivalentPension then
    100000 * (20 * equivalentPension - art25Paid r true true false equivalentPension) / (140 * equivalentPension)
  else 0

/-- Per-subsidy reading: at EUR 600 the formula gives exactly the full pay, so there is no jump at the lower threshold. -/
theorem art25_each_continuous_at_600 :
    art25Paid .each true true false 60000 = art25Paid .each true true false 59999 + 20 := by
  decide

/-- Total reading: at EUR 600 the two subsidies fall from EUR 1199,98 (pension EUR 599,99) to EUR 600,00. -/
theorem art25_total_cliff_at_600 :
    art25Paid .total true true false 59999 = 1199980 ∧ art25Paid .total true true false 60000 = 600000 := by
  decide

/-- Both readings reach zero at EUR 1100 and there is no jump at the upper threshold. -/
theorem art25_zero_at_1100 (r : Art25Reading) :
    art25Paid r true true false 110000 = 0 ∧ art25Paid r true true false 110001 = 0 := by
  cases r <;> decide

/-- In the band, the reduced amount never exceeds the full amount (either reading, aposentado). -/
theorem art25_band_not_above_full (r : Art25Reading) (p : Int) (h1 : 60000 ≤ p) (h2 : p ≤ 110000) :
    art25Paid r true true false p ≤ 20 * p := by
  cases r <;> simp [art25Paid, h1] <;> omega

/-! ## Article 33 -/

/-- Compensation due for overtime or work on rest days. -/
inductive Compensation
  | restHours (hours : Nat)
  | restDay
  | holidayRestOrSurcharge (hours : Nat)
  /-- The rest secured by the collective instrument (RCTFP art. 138 n.os 4 and 5). -/
  | collectiveInstrumentRest
  deriving DecidableEq

/-- Source: Lei 59/2008 [anexo] art. 138 n.os 2 a 5 (vigor 2014-08-01). The cases in which the daily
rest of 11 hours does not apply. An activity of n.º 4 or 5 without rest secured by a collective
instrument is `none`. -/
inductive Art138Exception
  | none
  /-- n.os 2 and 3: force majeure or serious harm, or a working period split over the day. -/
  | forcaMaiorOuFraccionado
  /-- n.os 4 and 5: continuous service or tourism, with rest secured by a collective instrument. -/
  | descansoPorInstrumentoColectivo
  deriving DecidableEq

/-- Facts of a work episode (art. 33). -/
structure Art33Facts where
  paefInForce : Bool
  /-- The worker is one of the persons of art. 19 n.º 9 of Lei 55-A/2010. -/
  coveredPerson : Bool
  /-- Health career (n.º 9). -/
  healthCareer : Bool
  /-- Overtime that prevents the daily rest: hours of rest missing (0 if none). -/
  missingDailyRestHours : Nat
  /-- The exception of RCTFP art. 138 that applies («salvaguardadas as excepções» of n.º 2). -/
  art138Exception : Art138Exception
  /-- Work on the mandatory weekly rest day. -/
  weeklyRestDayWork : Bool
  /-- Overtime on the weekly rest day of at most two hours because of an unforeseen absence in the next shift (hours). -/
  unforeseenAbsenceHours : Nat
  /-- Work on a holiday in a body legally exempt from suspending work (hours). -/
  holidayHours : Nat

/-- Source: Lei 64-B/2011 [decreto] art. 33 n.º 2 (vigor 1900-01-01). The rest for the daily rest
missed: the hours missing, save the exceptions of RCTFP art. 138. -/
def art33n2Rest (f : Art33Facts) : List Compensation :=
  if f.missingDailyRestHours = 0 then []
  else match f.art138Exception with
    | .none => [.restHours f.missingDailyRestHours]
    | .forcaMaiorOuFraccionado => []
    | .descansoPorInstrumentoColectivo => [.collectiveInstrumentRest]

/-- Source: Lei 64-B/2011 [decreto] art. 33 n.º 1 a 5 (vigor 1900-01-01). The rest the article
keeps: that of n.º 2, n.º 3 a day, n.º 5 the hours (at most 2)
instead of the day, n.º 4 equal duration or 50 % more. -/
def art33Rest (f : Art33Facts) : List Compensation :=
  art33n2Rest f ++
  (if f.weeklyRestDayWork then
     (if 0 < f.unforeseenAbsenceHours ∧ f.unforeseenAbsenceHours ≤ 2
      then [Compensation.restHours f.unforeseenAbsenceHours] else [Compensation.restDay])
   else []) ++
  (if 0 < f.holidayHours then [Compensation.holidayRestOrSurcharge f.holidayHours] else [])

/-- Source: Lei 64-B/2011 [decreto] art. 33 n.º 1 e 9 (vigor 1900-01-01). `none`: the article does
not apply (no PAEF, person not covered, health career) and the worker's own regime stays; `some []`:
no right to rest. -/
def art33Entitlement (f : Art33Facts) : Option (List Compensation) :=
  if !f.paefInForce || !f.coveredPerson || f.healthCareer then none else some (art33Rest f)

/-- A nurse who worked on the weekly rest day keeps the health regime; a covered worker has the
day. -/
example : art33Entitlement ⟨true, true, true, 0, .none, true, 0, 0⟩ = none ∧
    art33Entitlement ⟨true, true, false, 0, .none, true, 0, 0⟩ = some [.restDay] := by decide

/-- Three hours of daily rest missing: three hours of rest; nothing in case of force majeure; in a
continuous service, the rest of the collective instrument. -/
example : [Art138Exception.none, .forcaMaiorOuFraccionado, .descansoPorInstrumentoColectivo].map
      (fun e => art33Entitlement ⟨true, true, false, 3, e, false, 0, 0⟩) =
    [some [.restHours 3], some [], some [.collectiveInstrumentRest]] := by decide

/-- Source: Lei 64-B/2011 [decreto] art. 33 n.º 2 a 5 (vigor 1900-01-01). The rest must be taken in
one of the three working days after (1 to 3). -/
def art33RestInTime (workingDaysAfter : Nat) : Bool := decide (1 ≤ workingDaysAfter) && decide (workingDaysAfter ≤ 3)

/-- Source: Lei 64-B/2011 [decreto] art. 33 n.º 7 (vigor 1900-01-01). Who sets the day: the agreed day, or else the employer. -/
def art33n7Day (agreed : Option Nat) (employerDay : Nat) : Nat := agreed.getD employerDay

/-- n.º 9: the article does not apply to the health careers. -/
theorem art33_health_not_applicable (f : Art33Facts) (h : f.healthCareer = true) :
    art33Entitlement f = none := by
  simp [art33Entitlement, h]

/-- A short unforeseen-absence overtime on the weekly rest day yields hours, never the full day. -/
theorem art33_short_weekly_no_day (h : Nat) (hh : 0 < h) (h2 : h ≤ 2) :
    art33Entitlement ⟨true, true, false, 0, .none, true, h, 0⟩ = some [.restHours h] := by
  simp [art33Entitlement, art33Rest, art33n2Rest, hh, h2]

/-! ## Article 45 -/

/-- Evidence required before regional recruitment authorisation (art. 45 n.º 3 a) to d)). -/
structure Art45Evidence where
  publicInterest : Bool
  noInternalFilling : Bool
  chargesBudgeted : Bool
  informationDutiesMet : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 45 n.º 3 e) (vigor 1900-01-01). Staff reduction of at least 2 % of the staff at the end of the previous year. -/
def art45ReductionMet (staffEndPrevYear reduced : Nat) : Bool := decide (2 * staffEndPrevYear ≤ 100 * reduced)

/-- Source: Lei 64-B/2011 [decreto] art. 45 n.º 3 (vigor 1900-01-01). The requirements are cumulative: a) to d) plus the 2 % reduction. -/
def art45n3Verified (e : Art45Evidence) (staffEndPrevYear reduced : Nat) : Bool :=
  e.publicInterest && e.noInternalFilling && e.chargesBudgeted && e.informationDutiesMet &&
    art45ReductionMet staffEndPrevYear reduced

/-- Source: Lei 64-B/2011 [decreto] art. 45 n.º 4 a 6 (vigor 1900-01-01). Failure to present the semester plans or the quarterly information triggers art. 16 n.º 2 to 4 of Lei Orgânica 1/2007. -/
def art45n6Sanction (semesterPlansPresented quarterlyInfoSent : Bool) : Bool :=
  !(semesterPlansPresented && quarterlyInfoSent)

/-- Source: Lei 64-B/2011 [decreto] art. 45 n.º 7 (vigor 1900-01-01). Maximum cut of the transfers to the region if the reduction targets or the plans are not met: the saving the reduction would have produced. -/
def art45n7MaxCut (targetsMet plansMet : Bool) (saving : Cents) : Cents :=
  if targetsMet && plansMet then 0 else saving

/-- A recruitment authorisation requires the staff reduction. -/
theorem art45_needs_reduction (e : Art45Evidence) (s r : Nat) (h : art45n3Verified e s r = true) :
    2 * s ≤ 100 * r := by
  simp [art45n3Verified, art45ReductionMet] at h
  omega

/-! ## Article 46 -/

/-- Cumulative requirements of art. 46 n.º 2 a) to e). -/
structure Art46Requirements where
  indispensable : Bool
  noAlternative : Bool
  chargesBudgeted : Bool
  informationDutiesMet : Bool
  reductionOfArt48Met : Bool

/-- Source: Lei 64-B/2011 [decreto] art. 46 n.º 1 e 2 (vigor 1900-01-01). A local authority may open a procedure for candidates without a permanent public employment relationship only with the authorisation of the deliberative body, on exceptional grounds, with all five requirements, and fixing the maximum number. -/
def art46Opening (restrictedToPermanentStaff authorised : Bool) (r : Art46Requirements)
    (maxFixed recruited : Nat) (exceptionalGrounds : Bool) : Bool :=
  restrictedToPermanentStaff ||
    (authorised && exceptionalGrounds && r.indispensable && r.noAlternative && r.chargesBudgeted &&
      r.informationDutiesMet && r.reductionOfArt48Met && decide (recruited ≤ maxFixed))

/-- Source: Lei 64-B/2011 [decreto] art. 46 n.º 3 (vigor 1900-01-01). The final classification list
is approved within six months of the authorisation (renewable with grounds); an end on a Sunday or
holiday passes to the next working day. -/
def art46n3Deadline (authorisation : Date) : Date := passaFim (addMonths authorisation 6)

/-- Six months from 30 June 2012 end on Sunday, 30 December. -/
example : art46n3Deadline ⟨2012, 6, 30⟩ = ⟨2012, 12, 31⟩ := by decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Hirings or appointments in breach are void, and the State transfers are cut by the amount spent. -/
def art46n4Nullity (inBreach : Bool) : Bool := inBreach

/-- Source: Lei 64-B/2011 [decreto] art. 46 n.º 4 (vigor 1900-01-01). Cut of the transfers equals the amount spent on the void hirings. -/
def art46n4Cut (inBreach : Bool) (spent : Cents) : Cents := if inBreach then spent else 0

/-- Source: Lei 64-B/2011 [decreto] art. 46 n.º 7 (vigor 1900-01-01). Deadline to inform the DGAL of
the number recruited: the last day of the month after the quarter ends, or the next working day. -/
def art46n7Deadline (year quarter : Nat) : Date :=
  let m0 := 3 * quarter + 1
  let y := if 12 < m0 then year + 1 else year
  let m := if 12 < m0 then m0 - 12 else m0
  passaFim ⟨y, m, Date.daysInMonth y m⟩

/-- 31 January 2016 is a Sunday. -/
example : art46n7Deadline 2015 4 = ⟨2016, 2, 1⟩ := by decide +kernel

/-- The fourth-quarter report of 2012 is due on 31 Jan 2013 and the first on 30 April. -/
theorem art46n7_examples :
    art46n7Deadline 2012 4 = ⟨2013, 1, 31⟩ ∧ art46n7Deadline 2012 1 = ⟨2012, 4, 30⟩ ∧
      art46n7Deadline 2012 2 = ⟨2012, 7, 31⟩ ∧ art46n7Deadline 2012 3 = ⟨2012, 10, 31⟩ := by
  decide +kernel

/-- Six months from 31 Aug lands on the last day of February. -/
theorem art46n3_clamps_day : art46n3Deadline ⟨2012, 8, 31⟩ = ⟨2013, 2, 28⟩ := by decide +kernel

/-! ## Article 47 -/

/-- Source: Lei 64-B/2011 [decreto] art. 47 n.º 1 (vigor 2012-05-15). The Government approves within
30 days of the entry into force (input) the rules reducing local dirigentes; an end on a Sunday or
holiday passes to the next working day. -/
def art47n1Deadline (start : Date) : Date := passaFim (start.addDays 30)

/-- The 30th day after 18 May 2012 is Sunday, 17 June. -/
example : art47n1Deadline ⟨2012, 5, 18⟩ = ⟨2012, 6, 18⟩ := by decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 47 n.º 2 (vigor 2012-05-15). The reduction must be at least 15 % of the dirigentes in office. -/
def art47n2Met (total reduced : Nat) : Bool := decide (15 * total ≤ 100 * reduced)

/-- A reduction meeting art. 47 leaves at most 85 % of the dirigentes. -/
theorem art47_leaves_at_most_85 (total reduced : Nat) (hr : reduced ≤ total) (h : art47n2Met total reduced = true) :
    100 * (total - reduced) ≤ 85 * total := by
  simp [art47n2Met] at h
  omega

/-! ## Article 48 -/

/-- Group of a local authority by its staff change between 31 Dec 2008 and 31 Dec 2011. -/
inductive Art48Group
  | a
  | b
  | c
  deriving DecidableEq

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 1 (vigor 1900-01-01). a) cut of 10 % or more since 2008; c) staff kept or increased; b) otherwise (cut below 10 %). -/
def art48Group (staff2008 staff2011 : Nat) : Art48Group :=
  if staff2008 ≤ staff2011 then .c
  else if staff2008 ≤ 10 * (staff2008 - staff2011) then .a
  else .b

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 1 (vigor 1900-01-01). Required minimum reduction of the staff of 31 Dec 2011, in percent: group a) 1, b) 2, c) 3. -/
def art48RequiredPercent : Art48Group → Nat
  | .a => 1
  | .b => 2
  | .c => 3

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 5 (vigor 1900-01-01). Staff needed for competences transferred from central government in education is not counted. -/
def art48n5Net (total educationStaff : Nat) : Nat := total - educationStaff

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 1 (vigor 1900-01-01). By the end of Q3 2012 the staff of 31 Dec 2011 must be cut by the percentage of the group (headcounts net of education staff). -/
def art48n1Met (staff2008 staff2011 staffNow : Nat) : Bool :=
  decide (art48RequiredPercent (art48Group staff2008 staff2011) * staff2011 ≤ 100 * (staff2011 - staffNow))

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 1 (vigor 1900-01-01). The day of the
headcount of the reduction: the end of the 3rd quarter of 2012, a state that does not move from a
Sunday. -/
def art48Deadline : Date := ⟨2012, 9, 30⟩

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 2 e 4 (vigor 1900-01-01). Last day to give the DGAL
the information due up to the end of the 3rd quarter: 30 September, a Sunday, passes. -/
def art48InfoDeadline : Date := passaFim art48Deadline

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 4 (vigor 1900-01-01). On `today`, the targets count
as met if the reduction was made and the information is not missing after its last day. -/
def art48TargetsTreatedAsMet (reductionMet : Bool) (informedOn : Option Date)
    (today : Date) : Bool :=
  reductionMet && !emFalta art48InfoDeadline today informedOn

/-- Information of 1 October is in time, of the 2nd is not; on 1 October nothing is missing yet. -/
example : art48TargetsTreatedAsMet true (some ⟨2012, 10, 1⟩) ⟨2012, 10, 2⟩ = true ∧
    art48TargetsTreatedAsMet true (some ⟨2012, 10, 2⟩) ⟨2012, 10, 2⟩ = false ∧
    art48TargetsTreatedAsMet true none ⟨2012, 10, 1⟩ = true ∧
    art48TargetsTreatedAsMet true none ⟨2012, 10, 2⟩ = false := by
  decide +kernel

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 3 (vigor 1900-01-01). Cut of the State transfers on failure: the saving of the full reduction required by n.º 1 (workers required times cost per worker). -/
def art48n3Cut (targetsMet : Bool) (required : Nat) (costPerWorker : Cents) : Cents :=
  if targetsMet then 0 else required * costPerWorker

/-- Source: Lei 64-B/2011 [decreto] art. 48 n.º 1, 4 e 5 (vigor 1900-01-01). Compliance, with
education staff deducted from the three headcounts and the duty to inform. -/
def art48Complies (staff2008 edu2008 staff2011 edu2011 staffNow eduNow : Nat)
    (informedOn : Option Date) (today : Date) : Bool :=
  art48TargetsTreatedAsMet
    (art48n1Met (art48n5Net staff2008 edu2008) (art48n5Net staff2011 edu2011)
      (art48n5Net staffNow eduNow))
    informedOn today

/-- The groups follow the statute: c) staff kept or grown, a) cut of 10 % or more, b) cut below 10 %. -/
theorem art48_groups_cover (s8 s11 : Nat) :
    (art48Group s8 s11 = .c ↔ s8 ≤ s11) ∧
    (art48Group s8 s11 = .a ↔ s11 < s8 ∧ s8 ≤ 10 * (s8 - s11)) ∧
    (art48Group s8 s11 = .b ↔ s11 < s8 ∧ 10 * (s8 - s11) < s8) := by
  unfold art48Group
  by_cases h1 : s8 ≤ s11
  · simp [h1]; omega
  · by_cases h2 : s8 ≤ 10 * (s8 - s11)
    · simp [h1, h2]; omega
    · simp [h1, h2]; omega

/-- A larger cut in 2009-2011 never imposes a bigger percentage (3 % >= 2 % >= 1 %). -/
theorem art48_percent_monotone : art48RequiredPercent .a ≤ art48RequiredPercent .b ∧
    art48RequiredPercent .b ≤ art48RequiredPercent .c := by decide

/-! ## Article 49 -/

/-- Source: Lei 64-B/2011 [decreto] art. 49 (vigor 1900-01-01). In 2012 the FCT may sign fixed-term public-function contracts for researchers: at most 80 new hires, total spending up to EUR 3 571 500, with budget cover, and without an opinion of the finance and public administration member. -/
def art49Allowed (year : Nat) (hires : Nat) (totalSpend : Int) (budgetCover : Bool) : Bool :=
  decide (year = 2012) && decide (hires ≤ 80) && decide (totalSpend ≤ 357150000) && budgetCover

/-- Source: Lei 64-B/2011 [decreto] art. 49 (vigor 1900-01-01). No opinion of the finance member is required. -/
def art49OpinionRequired : Bool := false

/-- With the maximum 80 hires, the average spend is at most EUR 44 643,75 per contract. -/
theorem art49_avg_bound (spend : Int) (h : art49Allowed 2012 80 spend true = true) :
    80 * spend ≤ 357150000 * 80 := by
  simp [art49Allowed] at h
  omega

end Law.Acts.Lei_64_B_2011.P009
