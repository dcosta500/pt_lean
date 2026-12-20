import Law.Common

/-!
# Lei 32-B/2002 (Orçamento do Estado para 2003): cativações, property sales, budget changes, SNS payments,
# retention of transfers, local finance, social-security financing, privatization dividends, medical-device fee,
# liabilities, EU-fund advances, chapter-60 balances and borrowing

## Articles formalized
* 2: captive shares (up to 20 % of the LPM, 15 % of chapter 50, 5 % of goods/services and variable allowances,
  excluding the first two), redistribution within the ministry, release by the Minister of Finance.
* 4: sale of State property (prior Finance authorization, preferential auction, direct sale only after a deserted
  auction or to SAGESTAMO subsidiaries, n.º 5 exclusions, at most 25 % of Defence proceeds to the State, all
  Justice proceeds to the IGFPJ, half-yearly report within 30 days).
* 5: the 66 budget-change authorizations as a table of limits.
* 6: transfer to the Azores Regional Government, at most 17 500 000 €.
* 8: SNS credit assignments (interest below the legal rate only by joint despacho), IGIF loan up to 300 000 000 €.
* 10: retention of transfers (5 % cap for the regions, municipalities only under Lei 42/98 art. 8).
* 11: municipal share in State taxes, FFF, 2003 reinforcements and the 2,5 % rate for 2003.
* 15: metropolitan areas (split of 1 995 191 €, quarterly processing by the 15th of the first month).
* 18: 0,2 % retention of the three municipal funds, one tenth to the DGAL, the rest to the CCR or metro area.
* 19: 2003 municipal debt-service ceiling (greater of 1/8 of the funds and 10 % of the previous year's investment),
  borrowing ban for those already above it, pro-rata access, net-debt freeze, EURO 2004 exception.
* 21, 22, 24: social-security financing (25 % State share of social complements; IVA consignment topped up to 30 %
  of the charges; up to 2 of the 11 points of the workers' contribution to the FEFSS, balances transferred in full).
* 39: privatization dividends taxed on 50 % at 25 %, payment by the end of the following month, top-up.
* 47: fee of 0,4 % on active medical devices, quarterly hand-over within 60 days, coima frames.
* 51, 52, 61: assumption of liabilities and settlements, sub-ceilings of art. 52, joint ceiling of 400 000 000 €.
* 53: EU-fund advances (900 M€ / 300 M€ ceilings, compensation, prior-year advances, 240 M€ FSE, deadline 2004).
* 57: use of chapter-60 balances in Q1 2004 and closure of the special account by 31-3-2004.
* 60, 62: net borrowing ceiling of 5 959 138 134 €, gross issuance ceiling, 30-year maximum term.

## Modelling choices and readings
* Money in cents, rates in milli-percent; percentage caps compared exactly by cross-multiplication. Rounding is
  never stated, so amounts are kept exact (units of 10⁻⁵ cent where a rate is applied).
* 2 n.º 1 "até 20%" is a ceiling chosen by the executive (`lpmRate` input, checked ≤ 20 %); n.º 2 and 3 are fixed.
* 5: "até ao montante de" / "montante máximo" is ≤; "montante global de" (item 34) is an exact amount; items 57-59
  are bounded by what is strictly necessary / effectively transferred (input); item 5 by 10 % of the amount
  available in 2003 for the purpose of Lei Orgânica 5/2001 art. 1 (input, that act was not read).
* 10 n.º 2: the annual transfer under Lei 13/98 art. 30 is a parameter (that act was not read).
* 11: the 2003 reinforcements of n.º 3 are read as included in the global amounts of n.º 1 and 2: subtracting them
  leaves round amounts (`base_amounts_round`); this is an observation, not a rule.
* 19 n.º 6 exempts EURO 2004 loans from n.º 2-4 but not from n.º 1: such a loan is still subject to the
  debt-service ceiling (`euro2004_still_capped`). Not a finding: a loan contracted in 2003 need not add 2003
  charges.
* 22 n.º 2 "acrescida do montante necessário à cobertura de 30%" is read as topping the IVA revenue up to 30 % of
  the charges (no top-up when the IVA revenue already covers it).
* 39 n.º 1 d): the top-up is read as 25 % on 50 % of the excess of the dividends actually distributed over the
  base used in c), consistently with "tributados por apenas 50%"; the alternative (25 % of the full actual
  dividends minus the advance) would double the tax on the excess and is not adopted.
* 47 n.º 5: "de 997,60 a 3740,98 ou a 44981,81, consoante o agente seja pessoa singular ou colectiva" is read as
  a common minimum of 997,60 € and maxima of 3 740,98 € / 44 981,81 €.
* 53 n.º 5 "Os limites referidos no n.º 2" — n.º 2 sets no limit; see Findings.
* 57: the obligation must be constituted by 31-12-2003 and the amount known or estimable then (input).
* Dates are counted in calendar days; 4 n.º 9 "nos 30 dias seguintes ao fim de cada semestre", 47 n.º 4
  "até 60 dias após o final de cada trimestre".

## Findings
* 53 n.º 5 says «Os limites referidos no n.º 2 incluem as antecipações já efectuadas em anos
  anteriores», but n.º 2 has no limits: it only has the FEOGA - Garantia operations regularized. The
  limits are in n.º 3 («não podem […] exceder em cada momento»). Only the wrong reference is claimed
  (n.º 2 for n.º 3). That the FEDER and Cohesion advances of earlier years stay outside the 900 M€
  ceiling is the literal result of the wrong number, which nobody would defend; `readings53_differ`
  gives a case where the two numbers lead to different answers.

## Left out
2 n.º 4-6 beyond the minister's despacho (redistribution and degree of release are discretionary), 4 n.º 2-4
procedure (Despacho Normativo 27-A/2001, DGP valuation), 5 items' purposes, 8 n.º 2-3 (information and
Treasury advances without amounts), 11 per-municipality amounts (mapas XIX, XX), 19 n.º 5 (SEC95 concept),
39 n.º 1 a) (judgment) and n.º 2 (remission to CIRC), 47 n.º 1 b) split (left to the authorized decree-law)
and n.º 2-3, 52 a)-f), j), l) beyond the date conditions, 62 n.º 1 b) valuation method (input amounts).
-/

namespace Law.Acts.Lei_32_B_2002.P013

open Law

/-- Last day of the month after month `m` of year `y`. -/
def endOfNextMonth (y m : Nat) : Date :=
  if m ≥ 12 then ⟨y + 1, 1, 31⟩ else ⟨y, m + 1, Date.daysInMonth y (m + 1)⟩

/-- Last day of quarter `q` (1-4) of year `y`. -/
def quarterEnd (y q : Nat) : Date :=
  match q with
  | 1 => ⟨y, 3, 31⟩ | 2 => ⟨y, 6, 30⟩ | 3 => ⟨y, 9, 30⟩ | _ => ⟨y, 12, 31⟩

/-! ## Article 2 — cativações -/

/-- Source: Lei 32-B/2002 [decreto] art. 2 n.º 1 (vigor 1900-01-01). Ceiling of the captive share of the Lei de
Programação Militar appropriations: 20 % (milli-percent). -/
def lpmCaptiveMax : Rate := 20000

/-- Source: Lei 32-B/2002 [decreto] art. 2 n.º 1-3 (vigor 1900-01-01). Captive amount (units of 10⁻⁵ cent):
`lpmRate` (≤ 20 %, chosen by the executive) of the LPM appropriations, 15 % of chapter 50, 5 % of goods and services
and variable allowances of the services in mapas II and VII, the latter excluding the LPM and chapter-50 amounts
(`gsOther` is that remainder). `none` when the LPM rate exceeds the ceiling. -/
def captive (lpmRate : Rate) (lpm cap50 gsOther : Cents) : Option Int :=
  if 0 ≤ lpmRate ∧ lpmRate ≤ lpmCaptiveMax then
    some (scaled lpm lpmRate + scaled cap50 15000 + scaled gsOther 5000)
  else none

/-- Source: Lei 32-B/2002 [decreto] art. 2 n.º 4 e 6 (vigor 1900-01-01). A redistribution of captive amounts is
lawful when it stays within one ministry and is made by despacho of that minister; a release (descativação) needs a
decision of the Minister of Finance and cannot exceed the captive amount. -/
def redistributionOk (sameMinistry ministerDespacho : Bool) : Bool := sameMinistry && ministerDespacho

def releaseOk (financeDecision : Bool) (released captiveAmt : Int) : Bool :=
  financeDecision && decide (0 ≤ released ∧ released ≤ captiveAmt)

/-- Source: Lei 32-B/2002 [decreto] art. 2 n.º 5 (vigor 1900-01-01). Budget changes increasing expenditure of the
n.º 3 services require authorization of the supervising minister and of the Minister of Finance. -/
def changeOk (increasesExpenditure supervisingAuth financeAuth : Bool) : Bool :=
  !increasesExpenditure || (supervisingAuth && financeAuth)

/-- The captive amount never exceeds 20 % of the three bases together. -/
theorem captive_le_fifth (r : Rate) (a b c x : Int) (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (h : captive r a b c = some x) : x ≤ scaled (a + b + c) 20000 := by
  unfold captive at h
  split at h
  · rename_i hr
    simp only [Option.some.injEq] at h
    subst h
    simp only [scaled, lpmCaptiveMax] at *
    have h1 : a * r ≤ a * 20000 := Int.mul_le_mul_of_nonneg_left hr.2 ha
    have h2 : b * 15000 ≤ b * 20000 := Int.mul_le_mul_of_nonneg_left (by decide) hb
    have h3 : c * 5000 ≤ c * 20000 := Int.mul_le_mul_of_nonneg_left (by decide) hc
    rw [Int.add_mul, Int.add_mul]
    omega
  · simp at h

/-! ## Article 4 — sale of State property -/

/-- Source: Lei 32-B/2002 [decreto] art. 4 n.º 5 (vigor 1900-01-01). Cases excluded from n.º 1-4. -/
inductive Excluded4 | ssPropertyArt24 | igfcssFEFSS | securitization
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 4 n.º 1, 3, 5 e 8 (vigor 1900-01-01). Whether a sale by the chosen
procedure is lawful: excluded assets (n.º 5) are outside n.º 1-4; sales to SAGESTAMO subsidiaries are by direct award
without the formalities (n.º 8); otherwise prior authorization of the Minister of Finance is needed, and direct award
only after a deserted public auction and by authorizing despacho (n.º 3). -/
def saleLawful (excluded : Option Excluded4) (toSagestamoSubsidiary financeAuthorized directAward
    auctionDeserted : Bool) : Bool :=
  excluded.isSome || toSagestamoSubsidiary ||
    (financeAuthorized && (!directAward || auctionDeserted))

/-- Source: Lei 32-B/2002 [decreto] art. 4 n.º 6 (vigor 1900-01-01). Distribution of the proceeds of Defence
property: at most 25 % State revenue, the rest to the FPMFA / Defence infrastructure / equipment. -/
def defenceSplitOk (proceeds toState toDefence : Cents) : Bool :=
  decide (0 ≤ toState ∧ toState * 100000 ≤ scaled proceeds 25000 ∧ toState + toDefence = proceeds)

/-- Source: Lei 32-B/2002 [decreto] art. 4 n.º 7 (vigor 1900-01-01). Proceeds of Justice property: all to the
IGFPJ (Fundo de Garantia Financeira da Justiça). -/
def justiceSplitOk (proceeds toIGFPJ : Cents) : Bool := decide (toIGFPJ = proceeds)

/-- Defence keeps at least 75 % of the proceeds. -/
theorem defence_keeps_three_quarters (p s d : Int) (h : defenceSplitOk p s d = true) :
    d * 100000 ≥ p * 75000 := by
  simp only [defenceSplitOk, scaled, decide_eq_true_eq, Cents] at h
  omega

/-- Source: Lei 32-B/2002 [decreto] art. 4 n.º 9 (vigor 1900-01-01). Deadline of the half-yearly report to the
Assembleia da República: 30 days after the end of semester `s` (1 or 2) of year `y`. -/
def reportDeadline (y s : Nat) : Date :=
  (if s = 1 then (⟨y, 6, 30⟩ : Date) else ⟨y, 12, 31⟩).addDays 30

example : reportDeadline 2003 1 = ⟨2003, 7, 30⟩ := by decide +kernel
example : reportDeadline 2003 2 = ⟨2004, 1, 30⟩ := by decide +kernel

/-! ## Article 5 — budget-change authorizations (2003) -/

/-- Kind of amount limit attached to an authorization. -/
inductive Limit
  | exact (c : Cents)          -- "montante global de"
  | upTo (c : Cents)           -- "até ao montante de", "uma verba até", "montante máximo"
  | pctOfAvailable (r : Rate)  -- item 5: 10 % of the amount available in 2003
  | bounded                    -- items 57-59: strictly necessary / effectively transferred
  | none
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 5 (vigor 1900-01-01). Amount limit of each of the 66 authorizations
(euros in cents). -/
def limit5 : Nat → Limit
  | 5 => .pctOfAvailable 10000 | 6 => .upTo 13694900 | 7 => .upTo 500000000 | 8 => .upTo 25000000
  | 9 => .upTo 175518800 | 10 => .upTo 40000000 | 12 => .upTo 375000000
  | 22 => .upTo 145860000 | 23 => .upTo 105990000 | 24 => .upTo 84690000 | 25 => .upTo 490640000
  | 26 => .upTo 338670000 | 27 => .upTo 102620000 | 28 => .upTo 1507900000 | 29 => .upTo 3338620000
  | 30 => .upTo 190790000 | 31 => .upTo 6571050000 | 32 => .upTo 180000000 | 33 => .upTo 2707670400
  | 34 => .exact 121828000 | 35 => .upTo 797820000 | 36 => .upTo 402780000 | 37 => .upTo 60000000
  | 38 => .upTo 200000000 | 39 => .upTo 200000000 | 40 => .upTo 10625000
  | 43 => .upTo 471991800 | 44 => .upTo 423625300 | 45 => .upTo 74819700 | 46 => .upTo 80000000
  | 47 => .upTo 40000000 | 49 => .upTo 14964000 | 50 => .upTo 877000000 | 51 => .upTo 22291300
  | 52 => .upTo 90984700 | 54 => .upTo 65000000 | 55 => .upTo 1263682300
  | 57 => .bounded | 58 => .bounded | 59 => .bounded
  | 60 => .upTo 280177300 | 61 => .upTo 1000000000 | 62 => .upTo 300000000 | 63 => .upTo 37409800
  | 64 => .upTo 25000000 | 65 => .upTo 36000000 | 66 => .upTo 20000000
  | _ => .none

/-- Source: Lei 32-B/2002 [decreto] art. 5 (vigor 1900-01-01). Whether a change of `amount` under item `n`
(1-66) respects its limit; `available` is the 2003 amount for the purpose of Lei Orgânica 5/2001 art. 1 (item 5),
`bound` the strictly necessary / effectively transferred amount (items 57-59). Item 5 also needs a joint despacho
of the Ministers of Defence and Finance. -/
def changeAuthorized (n : Nat) (amount available bound : Cents) (jointDespacho : Bool) : Bool :=
  decide (1 ≤ n ∧ n ≤ 66) && decide (0 ≤ amount) &&
  match limit5 n with
  | .exact c => decide (amount = c)
  | .upTo c => decide (amount ≤ c)
  | .pctOfAvailable r => jointDespacho && decide (amount * 100000 ≤ scaled available r)
  | .bounded => decide (amount ≤ bound)
  | .none => true

/-- Sum of the fixed ceilings over a list of items. -/
def sumCaps (l : List Nat) : Int :=
  l.foldl (fun s n => match limit5 n with | .upTo c => s + c | .exact c => s + c | _ => s) 0

/-- Ports (items 22-26): 11 658 500 €; oceanic patrols (7-8): 5 250 000 €; zoo (63-65): 984 098 €;
Casa da Música (44, 52): 5 146 100 €. -/
theorem item_groups :
    sumCaps [22, 23, 24, 25, 26] = 1165850000 ∧ sumCaps [7, 8] = 525000000 ∧
    sumCaps [63, 64, 65] = 98409800 ∧ sumCaps [44, 52] = 514610000 := by decide

/-! ## Article 6 — Azores reconstruction -/

/-- Source: Lei 32-B/2002 [decreto] art. 6 (vigor 1900-01-01). Transfer to the Azores Regional Government from
the INH Programa Realojamento: at most 17 500 000 €. -/
def azoresTransferOk (x : Cents) : Bool := decide (0 ≤ x ∧ x ≤ 1750000000)

/-! ## Article 8 — SNS payments -/

/-- Source: Lei 32-B/2002 [decreto] art. 8 n.º 1 e 2 (vigor 1900-01-01). A credit assignment may agree default
interest below the legal rate only by joint despacho of the Ministers of Finance and Health; assignments already
made must respect the same rule. -/
def cessionOk (agreedRate legalRate : Rate) (jointDespacho : Bool) : Bool :=
  decide (agreedRate ≥ legalRate) || jointDespacho

/-- Source: Lei 32-B/2002 [decreto] art. 8 n.º 4 (vigor 1900-01-01). IGIF loan to regularize the Treasury
advances of n.º 3: allowed when the conditions of Lei 91/2001 art. 22 n.º 3 and 23 n.º 3 hold (input), up to
300 000 000 €. -/
def igifLoanOk (leoConditions : Bool) (x : Cents) : Bool :=
  leoConditions && decide (0 ≤ x ∧ x ≤ 30000000000)

/-! ## Article 10 — retention of transfers -/

inductive Creditor | cga | adse | sns | socialSecurity | dgt | taxes | euFunds | other
  deriving DecidableEq, Repr

inductive Debtor | autonomousBody | region | municipality
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 10 n.º 1-3 (vigor 1900-01-01). Whether a retention of `retained` is
allowed: the debt must be vencido and exigível and owed to a listed creditor; for the regions at most 5 % of the
annual transfer under Lei 13/98 art. 30 (`annualTransfer`, parameter); for municipalities only on the terms of
Lei 42/98 art. 8 (`lfl8Satisfied`), without prejudice to the expropriations regime. -/
def retentionOk (d : Debtor) (c : Creditor) (dueAndExigible lfl8Satisfied : Bool)
    (retained annualTransfer : Cents) : Bool :=
  dueAndExigible && c != .other && decide (0 ≤ retained) &&
  match d with
  | .autonomousBody => true
  | .region => decide (retained * 100000 ≤ scaled annualTransfer 5000)
  | .municipality => lfl8Satisfied

/-! ## Article 11 — local authorities' share in State taxes -/

/-- Source: Lei 32-B/2002 [decreto] art. 11 n.º 1 (vigor 1900-01-01). Global municipal share in State taxes. -/
def municipalShare : Cents := 214775364300

/-- Source: Lei 32-B/2002 [decreto] art. 11 n.º 2 (vigor 1900-01-01). Global amount of the FFF. -/
def fff : Cents := 17604538100

/-- Source: Lei 32-B/2002 [decreto] art. 11 n.º 3 (vigor 1900-01-01). 2003 reinforcement guaranteeing the minimum
growth: municipalities, parishes. -/
def reinforcementMun : Cents := 4471764300
def reinforcementFreg : Cents := 366538100

/-- Source: Lei 32-B/2002 [decreto] art. 11 n.º 4 (vigor 1900-01-01). Rate of Lei 42/98 arts. 14.º-A n.º 1 and
15 n.º 4 for 2003 (milli-percent), applied only in that year. -/
def rate2003 (year : Nat) : Option Rate := if year = 2003 then some 2500 else none

/-- Without the reinforcements the global amounts are round thousands of euros. -/
theorem base_amounts_round :
    municipalShare - reinforcementMun = 210303600000 ∧ fff - reinforcementFreg = 17238000000 := by decide

/-! ## Article 15 — metropolitan areas -/

/-- Source: Lei 32-B/2002 [decreto] art. 15 n.º 1 (vigor 1900-01-01). Appropriation for the Juntas
Metropolitanas: total, Lisboa, Porto. -/
def amTotal : Cents := 199519100
def amLisboa : Cents := 109735500
def amPorto : Cents := 89783600

theorem am_split_consistent : amLisboa + amPorto = amTotal := by decide

/-- Source: Lei 32-B/2002 [decreto] art. 15 n.º 2 (vigor 1900-01-01). Processing deadline of quarter `q`
(1-4): the 15th of the first month of the quarter. -/
def amProcessingDeadline (y q : Nat) : Date := ⟨y, 3 * (q - 1) + 1, 15⟩

/-! ## Article 18 — retention on municipal funds -/

/-- Source: Lei 32-B/2002 [decreto] art. 18 (vigor 1900-01-01). Retention of 0,2 % of FBM + FGM + FCM of each
mainland municipality (units of 10⁻⁵ cent); none for island municipalities. -/
def retention18 (mainland : Bool) (fbm fgm fcm : Cents) : Int :=
  if mainland then scaled (fbm + fgm + fcm) 200 else 0

/-- Source: Lei 32-B/2002 [decreto] art. 18 (vigor 1900-01-01). One tenth of the retention is DGAL revenue. -/
def dgalShare (mainland : Bool) (fbm fgm fcm : Cents) : Int := retention18 mainland fbm fgm fcm / 10

inductive Recipient18 | ccr | metroArea | none
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 18 (vigor 1900-01-01). Destination of the other nine tenths (technical
support offices): the regional coordination commission, or the metropolitan area for AML/AMP municipalities. -/
def recipient18 (mainland inAmlOrAmp : Bool) : Recipient18 :=
  if !mainland then .none else if inAmlOrAmp then .metroArea else .ccr

/-- The DGAL receives exactly 0,02 % of the funds (the retention is always divisible by 10). -/
theorem dgal_share_rate (f g c : Int) : dgalShare true f g c = scaled (f + g + c) 20 := by
  simp only [dgalShare, retention18, scaled, if_true]
  have : (f + g + c) * 200 = (f + g + c) * 20 * 10 := by omega
  rw [this, Int.mul_ediv_cancel _ (by decide)]

/-! ## Article 19 — municipal borrowing in 2003 -/

/-- Source: Lei 32-B/2002 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Debt-service ceiling (units of 10⁻⁵ cent):
the greater of one eighth of FBM + FGM + FCM and 10 % of the previous year's investment expenditure. -/
def debtServiceCap (funds prevInvestment : Cents) : Int :=
  max (funds * 100000 / 8) (scaled prevInvestment 10000)

/-- Source: Lei 32-B/2002 [decreto] art. 19 n.º 1 (vigor 1900-01-01). Annual charges (amortizations and interest
of medium/long-term loans, including bonds and those of municipal companies and associations) within the ceiling. -/
def chargesOk (charges funds prevInvestment : Cents) : Bool :=
  decide (charges * 100000 ≤ debtServiceCap funds prevInvestment)

/-- Source: Lei 32-B/2002 [decreto] art. 19 n.º 1, 2 e 6 (vigor 1900-01-01). A new medium/long-term loan: the
resulting 2003 charges must respect n.º 1; a municipality already above the ceiling through earlier loans may not
borrow (n.º 2), except for EURO 2004 infrastructure (n.º 6). -/
def newLoanOk (euro2004 : Bool) (chargesBefore chargesAfter funds prevInvestment : Cents) : Bool :=
  chargesOk chargesAfter funds prevInvestment &&
    (euro2004 || chargesOk chargesBefore funds prevInvestment)

/-- Source: Lei 32-B/2002 [decreto] art. 19 n.º 3 e 7 (vigor 1900-01-01). Pro-rata share of the 2001
amortizations (corrected by the 2002 amortizations by 30 June) for access to new loans, proportional to the
municipality's FGM + FCM + FBM over the sum for the eligible municipalities (exact: `share * totalFunds =
pool * funds`); municipalities under n.º 2 get none. -/
def rateioShareOk (eligible : Bool) (pool funds totalFunds share : Int) : Bool :=
  if eligible then decide (share * totalFunds = pool * funds) else decide (share = 0)

/-- Source: Lei 32-B/2002 [decreto] art. 19 n.º 4 e 6 (vigor 1900-01-01). Aggregate net debt of the
municipalities on 31-12-2003 (excluding EURO 2004 loans) may not exceed that on 31-12-2002. -/
def netDebtOk (netDebt2002 netDebt2003ExclEuro : Cents) : Bool := decide (netDebt2003ExclEuro ≤ netDebt2002)

/-- EURO 2004 loans escape n.º 2 but not the n.º 1 ceiling. -/
theorem euro2004_still_capped (b a f i : Int) :
    newLoanOk true b a f i = true → chargesOk a f i = true := by
  simp only [newLoanOk, Bool.and_eq_true]; exact fun h => h.1

/-- Without EURO 2004, a municipality already above the ceiling cannot borrow whatever the new charges. -/
theorem over_cap_blocked (b a f i : Int) (h : chargesOk b f i = false) : newLoanOk false b a f i = false := by
  simp [newLoanOk, h]

/-! ## Articles 21, 22, 24 — social-security financing -/

/-- Source: Lei 32-B/2002 [decreto] art. 21 (vigor 1900-01-01). State-budget share (units of 10⁻⁵ cent) of the
charges with social complements ensuring the minimum pensions, when those charges exceed the amount of the social
invalidity/old-age pension (`exceedsSocialPension`): 25 %; the rest is financed by the family-protection
subsystem. -/
def stateShare21 (exceedsSocialPension : Bool) (charges : Cents) : Int :=
  if exceedsSocialPension then scaled charges 25000 else 0

/-- Source: Lei 32-B/2002 [decreto] art. 22 n.º 1 e 2 (vigor 1900-01-01). Consigned revenue for the
family-protection subsystem: the IVA revenue from the rate increase of Lei 39-B/94 art. 32 n.º 6 (2003 operations),
topped up to cover 30 % of the subsystem's charges (units of 10⁻⁵ cent). -/
def consignment22 (ivaRevenue charges : Cents) : Int :=
  max (ivaRevenue * 100000) (scaled charges 30000)

theorem consignment_covers_30 (v c : Int) : consignment22 v c ≥ scaled c 30000 := by
  simp only [consignment22]; omega

/-- Source: Lei 32-B/2002 [decreto] art. 24 n.º 1 (vigor 1900-01-01). Allocation to the FEFSS: up to 2 of the
11 percentage points of the workers' contribution, i.e. at most 2/11 of that contribution revenue. -/
def fefssAllocationOk (allocation workersContribution : Cents) : Bool :=
  decide (0 ≤ allocation ∧ allocation * 11 ≤ workersContribution * 2)

/-- Source: Lei 32-B/2002 [decreto] art. 24 n.º 2 (vigor 1900-01-01). Amount transferred to the IGFCSS: the
annual balances of the previous subsystem plus the property-sale revenue, even above the budgeted amount. -/
def igfcssTransfer (balances propertyRevenue _budgeted : Cents) : Cents := balances + propertyRevenue

/-! ## Article 39 — dividends of privatized companies -/

/-- Source: Lei 32-B/2002 [decreto] art. 39 n.º 1 a) e b) (vigor 1900-01-01). Conditions of the special regime:
despacho of the Minister of Finance on request, demonstrated advantages (judgment), and payment by the end of the
month following the communication of the despacho. -/
def regime39Applies (request despacho advantagesShown : Bool) (communicated paid : Date) : Bool :=
  request && despacho && advantagesShown && decide (paid ≤ endOfNextMonth communicated.y communicated.m)

/-- Source: Lei 32-B/2002 [decreto] art. 39 n.º 1 b) e c) (vigor 1900-01-01). Advance tax (units of 10⁻⁵ cent):
25 % on 50 % of the dividends of the last distribution. -/
def advanceTax39 (lastDistribution : Cents) : Int := scaled lastDistribution 25000 / 2

/-- Source: Lei 32-B/2002 [decreto] art. 39 n.º 1 d) (vigor 1900-01-01). Top-up when the dividends actually
distributed exceed the base: 25 % on 50 % of the excess (reading in the header). -/
def topUp39 (lastDistribution actual : Cents) : Int :=
  scaled (max 0 (actual - lastDistribution)) 25000 / 2

/-- The regime amounts to an effective 12,5 % on the dividends when they do not fall. -/
theorem effective_rate_39 (b a : Int) (h : b ≤ a) :
    advanceTax39 b + topUp39 b a = scaled a 12500 := by
  simp only [advanceTax39, topUp39, scaled]
  have hm : max 0 (a - b) = a - b := by omega
  rw [hm]
  have e1 : b * 25000 = b * 12500 * 2 := by omega
  have e2 : (a - b) * 25000 = (a - b) * 12500 * 2 := by omega
  rw [e1, e2, Int.mul_ediv_cancel _ (by decide), Int.mul_ediv_cancel _ (by decide), Int.sub_mul]
  omega

example : endOfNextMonth 2003 1 = ⟨2003, 2, 28⟩ := by decide
example : endOfNextMonth 2003 12 = ⟨2004, 1, 31⟩ := by decide

/-! ## Article 47 — fee on active medical devices -/

/-- Source: Lei 32-B/2002 [decreto] art. 47 n.º 1 (vigor 1900-01-01). Fee of 0,4 % on the sales volume of active
implantable and other active medical devices (units of 10⁻⁵ cent). -/
def fee47 (salesVolume : Cents) : Int := scaled salesVolume 400

inductive Device | activeImplantable | otherActive
  deriving DecidableEq, Repr

inductive FeeOwner | insaOnly | insaAndInfarmed
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 47 n.º 1 a) e b) (vigor 1900-01-01). Revenue owner: implantable → INSA;
other active devices → INFARMED and INSA in a proportion left to the authorized decree-law. -/
def feeOwner : Device → FeeOwner
  | .activeImplantable => .insaOnly
  | .otherActive => .insaAndInfarmed

/-- Source: Lei 32-B/2002 [decreto] art. 47 n.º 4 (vigor 1900-01-01). INSA hands the INFARMED share over within
60 days after the end of each quarter. -/
def handOverDeadline (y q : Nat) : Date := (quarterEnd y q).addDays 60

example : handOverDeadline 2003 1 = ⟨2003, 5, 30⟩ := by decide +kernel

/-- Source: Lei 32-B/2002 [decreto] art. 47 n.º 5 (vigor 1900-01-01). Coima frame (cents): 997,60 € to
3 740,98 € for natural persons, to 44 981,81 € for legal persons. -/
def coimaFrame47 (legalPerson : Bool) : Cents × Cents :=
  (99760, if legalPerson then 4498181 else 374098)

/-- Source: Lei 32-B/2002 [decreto] art. 47 n.º 5 (vigor 1900-01-01). Whether a coima is within the frame. -/
def coimaOk (legalPerson : Bool) (c : Cents) : Bool :=
  decide ((coimaFrame47 legalPerson).1 ≤ c ∧ c ≤ (coimaFrame47 legalPerson).2)

theorem coima_frames_nonempty (lp : Bool) : (coimaFrame47 lp).1 < (coimaFrame47 lp).2 := by
  cases lp <;> decide

/-! ## Articles 51, 52, 61 — liabilities and settlements -/

/-- Source: Lei 32-B/2002 [decreto] art. 61 (vigor 1900-01-01). Additional net direct borrowing to finance the
operations of arts. 51 and 52: at most 400 000 000 €. -/
def cap61 : Cents := 40000000000

/-- Settlement heads of art. 52. -/
inductive Head52 | a | b | c | d | e | f | g | h | i | j | l
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 52 g), h), i) (vigor 1900-01-01). Sub-ceilings: 1 500 000 € (Acórdão
TC 867/96), 11 500 000 € (porte pago), 25 000 000 € (CP military fares). -/
def cap52 : Head52 → Option Cents
  | .g => some 150000000
  | .h => some 1150000000
  | .i => some 2500000000
  | _ => none

/-- Source: Lei 32-B/2002 [decreto] art. 52 f), h), i), j) (vigor 1900-01-01). Date condition: responsibilities
contracted / commitments assumed / differential determined until 31-12-2001. -/
def needsBy2001 : Head52 → Bool
  | .f | .h | .i | .j => true
  | _ => false

/-- Source: Lei 32-B/2002 [decreto] art. 52 (vigor 1900-01-01). Whether a settlement of `amount` under head `k`
respects its sub-ceiling and date condition. -/
def settlementOk (k : Head52) (amount : Cents) (contracted : Date) : Bool :=
  decide (0 ≤ amount) &&
  (match cap52 k with | some c => decide (amount ≤ c) | none => true) &&
  (!needsBy2001 k || decide (contracted ≤ ⟨2001, 12, 31⟩))

/-- Source: Lei 32-B/2002 [decreto] art. 51 (vigor 1900-01-01). Acquisitions of credits / assumptions of
liabilities (art. 51) and art. 52 settlements financed by borrowing stay within the art. 61 ceiling. -/
def jointCeilingOk (art51 art52 : Cents) : Bool := decide (0 ≤ art51 ∧ 0 ≤ art52 ∧ art51 + art52 ≤ cap61)

/-- The explicit art. 52 sub-ceilings (38 000 000 €) leave 362 000 000 € of the art. 61 ceiling. -/
theorem subcaps_within_61 :
    (150000000 + 1150000000 + 2500000000 : Int) = 3800000000 ∧ cap61 - 3800000000 = 36200000000 := by decide

/-! ## Article 53 — advances of EU funds -/

/-- Source: Lei 32-B/2002 [decreto] art. 53 n.º 1 (vigor 1900-01-01). Treasury operations made in 2003 for QCA II
/ III must be regularized by the end of the 2004 budget year. -/
def regularizationDeadline53 : Date := ⟨2004, 12, 31⟩

/-- Source: Lei 32-B/2002 [decreto] art. 53 n.º 3 (vigor 1900-01-01). Ceilings at each moment: FEDER /
community initiatives / Cohesion Fund 900 000 000 €; FEOGA, IFOP and the FEOGA-Garantia advances 300 000 000 €. -/
def capFeder : Cents := 90000000000
def capFeoga : Cents := 30000000000

/-- How n.º 5 ("Os limites referidos no n.º 2") is read. -/
inductive Reading53
  | literal   -- only the limit concerning the n.º 2 advances (n.º 3 b)) includes prior-year advances
  | intended  -- both limits of n.º 3 include prior-year advances
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 53 n.º 3, 4 e 5 (vigor 1900-01-01). Outstanding advances of the year
(`a` FEDER group, `b` FEOGA group) plus prior-year advances (`pa`, `pb`) within the ceilings, according to the
reading of n.º 5; with the compensation authorized by the member of Government managing the compensating fund
(n.º 4) the two ceilings are pooled. -/
def advancesOk (rd : Reading53) (a b pa pb : Cents) (compensationAuthorized : Bool) : Bool :=
  let a' := if rd = .intended then a + pa else a
  let b' := b + pb
  decide (0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ pa ∧ 0 ≤ pb) &&
    (if compensationAuthorized then decide (a' + b' ≤ capFeder + capFeoga)
     else decide (a' ≤ capFeder ∧ b' ≤ capFeoga))

/-- Finding: 53 n.º 5 cites n.º 2 where the limits are in n.º 3. 800 M€ of FEDER advances this year
with 200 M€ from earlier years pass with the number as printed and exceed the 900 M€ ceiling with
the corrected one. Only the wrong reference is claimed, not that the advances stay outside the
ceiling. -/
theorem readings53_differ :
    advancesOk .literal 80000000000 0 20000000000 0 false = true ∧
    advancesOk .intended 80000000000 0 20000000000 0 false = false := by decide

/-- The literal reading is never stricter than the intended one. -/
theorem literal_weaker (a b pa pb : Int) (c : Bool) :
    advancesOk .intended a b pa pb c = true → advancesOk .literal a b pa pb c = true := by
  cases c <;> simp [advancesOk, capFeder, capFeoga, Cents] at * <;> omega

/-- Source: Lei 32-B/2002 [decreto] art. 53 n.º 6 (vigor 1900-01-01). FSE advances under QCA II/III borne by the
social-security budget: at most 240 000 000 €. -/
def fseAdvanceOk (x : Cents) : Bool := decide (0 ≤ x ∧ x ≤ 24000000000)

/-! ## Article 57 — chapter-60 balances -/

/-- Rubrics of chapter 60 whose balances may be carried. -/
inductive Rubric57 | currentTransfers | subsidies | financialAssets | otherCurrent | other
  deriving DecidableEq, Repr

/-- Source: Lei 32-B/2002 [decreto] art. 57 n.º 1 (vigor 1900-01-01). A 2003 chapter-60 balance may pay an
expense when the rubric is listed, payment falls in Q1 2004, the obligation was constituted by 31-12-2003 and the
amount was known or estimable on that date. -/
def balanceUseOk (r : Rubric57) (payment constituted : Date) (amountKnownOrEstimable : Bool) : Bool :=
  r != .other && decide (⟨2004, 1, 1⟩ ≤ payment ∧ payment ≤ (⟨2004, 3, 31⟩ : Date)) &&
    decide (constituted ≤ (⟨2003, 12, 31⟩ : Date)) && amountKnownOrEstimable

/-- Source: Lei 32-B/2002 [decreto] art. 57 n.º 2 (vigor 1900-01-01). The special account must be closed by
31-3-2004. -/
def specialAccountClosedBy : Date := ⟨2004, 3, 31⟩

/-! ## Articles 60 and 62 — borrowing -/

/-- Source: Lei 32-B/2002 [decreto] art. 60 (vigor 1900-01-01). Maximum increase of global direct net debt
to finance the budget, including autonomous services and funds. -/
def cap60 : Cents := 595913813400

/-- Source: Lei 32-B/2002 [decreto] art. 62 n.º 1 e 2 (vigor 1900-01-01). Ceiling on the net proceeds of loans:
limits of arts. 60 and 61 + amortizations of the year (excluding those by the FRDP from privatization revenue) +
other debt-reducing operations at market cost. -/
def grossIssuanceCap (amortizations frdpPrivatizationAmortizations otherReductions : Cents) : Cents :=
  cap60 + cap61 + (amortizations - frdpPrivatizationAmortizations) + otherReductions

/-- Source: Lei 32-B/2002 [decreto] art. 62 n.º 1 e 3 (vigor 1900-01-01). A loan programme is lawful when the net
proceeds stay within the ceiling and no loan has a term above 30 years. -/
def borrowingOk (netProceeds amortizations frdp otherReductions : Cents) (maxTermYears : Nat) : Bool :=
  decide (netProceeds ≤ grossIssuanceCap amortizations frdp otherReductions) && decide (maxTermYears ≤ 30)

/-- The net-debt limits of arts. 60 and 61 total 6 359 138 134 €. -/
theorem net_debt_total : cap60 + cap61 = 635913813400 := by decide

/-- FRDP amortizations from privatizations do not enlarge the ceiling. -/
theorem frdp_neutral (am o : Int) : grossIssuanceCap am am o = cap60 + cap61 + o := by
  simp only [grossIssuanceCap, cap60, cap61, Cents]; omega

end Law.Acts.Lei_32_B_2002.P013
